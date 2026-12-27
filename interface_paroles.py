#!/usr/bin/env python3
"""Interface graphique de ``generer_paroles.py`` (bibliothèque standard).

Fonctions :
  - glisser-déposer natif Windows (``WM_DROPFILES`` via ``ctypes``) et, hors
    Windows, glisser-déposer optionnel via ``tkinterdnd2`` (paquet tiers non
    obligatoire) ; fichiers ``.ly``, multi-fichiers ou dossiers ;
  - sélecteur intégré de fichiers/dossiers (``DialogueSelection``) avec barre
    de chemin, navigation (remonter, accueil, dossier courant), filtre ``.ly``
    et mémoire du dernier dossier validé ;
  - options cliquables (récursif, ornements, agréments, compilation, cache,
    fichier de règles) ;
  - exécution asynchrone (thread + ``queue``) avec progression, arrêt propre
    entre deux fichiers, rapports détaillés et ouverture du PDF généré ;
  - journal qui préserve la position de lecture de l'utilisateur (sauf s'il
    est collé en bas, où il continue de suivre la génération).

100 % bibliothèque standard (Python 3.13) : ``tkinter``, ``ttk``, ``ctypes``.
Sans ``tkinterdnd2`` hors Windows, le glisser-déposer est simplement désactivé
(les boutons et le sélecteur intégré restent fonctionnels).
"""

from __future__ import annotations

import ctypes
import gc
import inspect
import os
import queue
import sys
import threading
from dataclasses import dataclass
from pathlib import Path
from typing import Callable, Iterable, Sequence

try:  # pragma: no cover - dépend de l'interpréteur
    import tkinter as tk
    from tkinter import filedialog, messagebox, ttk
except ImportError:  # pragma: no cover
    tk = None  # type: ignore[assignment]
    filedialog = messagebox = ttk = None  # type: ignore[assignment]

try:
    import generer_paroles as gp
except ImportError:  # pragma: no cover - dépend du répertoire courant
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import generer_paroles as gp

# ---------------------------------------------------------------------------
# Constantes Win32
# ---------------------------------------------------------------------------

WM_DROPFILES = 0x0233
WM_COPYDATA = 0x004A
WM_NCDESTROY = 0x0082
MSGFLT_ALLOW = 1
GA_ROOT = 2
GWL_EXSTYLE = -20
WS_EX_ACCEPTFILES = 0x00000010

TAILLE_INITIALE = "920x680"
TAILLE_MINIMALE = (760, 540)
# Sentinelle : résoudre l'unique LilyPond 2.26.0+ au démarrage réel.
_AUTO = object()


# ---------------------------------------------------------------------------
# HiDPI
# ---------------------------------------------------------------------------


def activer_dpi() -> None:
    """Active la conscience DPI de la fenêtre (best-effort, Windows seulement)."""

    if sys.platform != "win32":
        return
    try:
        ctypes.windll.shcore.SetProcessDpiAwareness(1)
        return
    except (AttributeError, OSError):
        pass
    try:  # pragma: no cover - repli Vista/7
        ctypes.windll.user32.SetProcessDPIAware()
    except (AttributeError, OSError):  # pragma: no cover
        pass


# ---------------------------------------------------------------------------
# Glisser-déposer natif Windows
# ---------------------------------------------------------------------------


def _shell32_configure() -> object:
    """``shell32`` avec signatures 64-bit sûres (``HANDLE``/``UINT``/``LPWSTR``).

    Sans ``argtypes`` explicites, un appel autonome (hors :meth:`GestionnaireDropWin32._activer`)
    tronquerait le ``HDROP`` en 32 bits sur Windows 64 bits.
    """

    from ctypes import wintypes

    shell32 = ctypes.WinDLL("shell32", use_last_error=True)
    shell32.DragQueryFileW.argtypes = [
        wintypes.HANDLE,
        wintypes.UINT,
        wintypes.LPWSTR,
        wintypes.UINT,
    ]
    shell32.DragQueryFileW.restype = wintypes.UINT
    shell32.DragFinish.argtypes = [wintypes.HANDLE]
    shell32.DragFinish.restype = None
    return shell32


def extraire_chemins_hdrop(
    hdrop: int, shell32: object | None = None
) -> list[str]:
    """Liste des chemins d'un ``HDROP`` (``DragQueryFileW`` UTF-16).

    ``DragFinish`` est appelé dans un ``finally`` : aucune ressource Win32 n'est
    laissée à la fuite, même si la lecture d'un chemin échoue.
    """

    if shell32 is None:
        shell32 = _shell32_configure()
    chemins: list[str] = []
    try:
        nombre = int(shell32.DragQueryFileW(hdrop, 0xFFFFFFFF, None, 0))
        for index in range(nombre):
            longueur = int(shell32.DragQueryFileW(hdrop, index, None, 0))
            tampon = ctypes.create_unicode_buffer(longueur + 1)
            shell32.DragQueryFileW(hdrop, index, tampon, longueur + 1)
            if tampon.value:
                chemins.append(tampon.value)
    finally:
        shell32.DragFinish(hdrop)
    return chemins


# Références fortes des gestionnaires encore actifs : le callback ctypes ne
# doit jamais être libéré tant que la sous-classe est installée sur une fenêtre.
_SUBCLASSES_ACTIVES: set["GestionnaireDropWin32"] = set()


class GestionnaireDropWin32:
    """Active ``WM_DROPFILES`` sur la fenêtre Tk et relaie les chemins déposés.

    La sous-classe de fenêtre est installée via ``comctl32.SetWindowSubclass``
    et retirée de façon idempotente (``WM_NCDESTROY`` ou :meth:`desactiver`).
    Hors Windows, ou en cas d'échec d'une API, l'objet reste inactif sans lever
    d'exception.

    Toutes les API de fenêtre sont appelées depuis le thread qui a créé la
    fenêtre Tk (thread propriétaire) : un ramassage de cycle peut libérer cet
    objet dans un thread de travail, et retirer une sous-classe Win32 depuis un
    autre thread corrompt la mémoire du processus.
    """

    _SOUS_CLASSE_ID = 1

    def __init__(
        self,
        root: "tk.Misc",
        callback: Callable[[list[str]], None],
    ) -> None:
        self.root = root
        self.callback = callback
        self.hwnd: int = 0
        self.actif = False
        self.erreur: str | None = None
        self._proprietaire = threading.get_ident()
        self._shell32 = None
        self._user32 = None
        self._comctl32 = None
        self._proc = None
        # File remplie par le callback Win32 (thread Tk via DispatchMessageW) et
        # vidée par un scrutateur `after` dans la boucle Tk normale : aucun
        # ré-entrée `_tkinter` n'est faite depuis `_procedure`.
        self._file_depots: "queue.Queue[list[str]]" = queue.Queue()
        self._after_id: str | None = None
        self._activer()

    # -- API publique -------------------------------------------------------

    def desactiver(self) -> None:
        """Retire la sous-classe de fenêtre (idempotent, jamais d'exception).

        Appelé depuis le thread Tk (fermeture de fenêtre) : annule le
        scrutateur puis retire la sous-classe. Hors du thread propriétaire,
        aucun appel Win32 n'est fait (la fenêtre sera démontée par
        ``WM_NCDESTROY`` sur son thread propriétaire).
        """

        if not self.actif:
            return
        if self._after_id is not None:
            try:
                self.root.after_cancel(self._after_id)
            except Exception:  # pragma: no cover - interpréteur détruit
                pass
            self._after_id = None
        self._retirer_sous_classe()

    def _retirer_sous_classe(self) -> None:
        """Démonte la sous-classe sans jamais toucher à Tk (appelable WndProc)."""

        if not self.actif:
            return
        if threading.get_ident() != self._proprietaire:
            # Appel Win32 interdit hors du thread Tk : on laisse l'objet vivant
            # (donc le callback ctypes référencé).
            return
        self.actif = False
        _SUBCLASSES_ACTIVES.discard(self)
        try:
            if self.hwnd and self._comctl32 is not None and self._proc is not None:
                self._comctl32.RemoveWindowSubclass(
                    self.hwnd, self._proc, self._SOUS_CLASSE_ID
                )
        except Exception:  # pragma: no cover - fenêtre déjà détruite
            pass

    def _scruter_depots(self) -> None:
        """Vide la file de dépôts dans la boucle Tk et replanifie le scrutateur."""

        self._after_id = None
        while True:
            try:
                chemins = self._file_depots.get_nowait()
            except queue.Empty:
                break
            try:
                self.callback(chemins)
            except Exception:  # pragma: no cover - callback applicatif
                pass
        if not self.actif:
            return
        try:
            self._after_id = self.root.after(50, self._scruter_depots)
        except Exception:  # pragma: no cover - fenêtre fermée
            self._after_id = None

    def __del__(self) -> None:  # pragma: no cover - filet de sécurité
        try:
            self.desactiver()
        except Exception:
            pass

    # -- Mise en place ------------------------------------------------------

    def _activer(self) -> None:
        if sys.platform != "win32" or tk is None:
            return
        try:
            from ctypes import wintypes

            user32 = ctypes.WinDLL("user32", use_last_error=True)
            shell32 = ctypes.WinDLL("shell32", use_last_error=True)
            comctl32 = ctypes.WinDLL("comctl32", use_last_error=True)

            sous_classe = ctypes.WINFUNCTYPE(
                ctypes.c_ssize_t,
                wintypes.HWND,
                wintypes.UINT,
                wintypes.WPARAM,
                wintypes.LPARAM,
                ctypes.c_size_t,
                ctypes.c_size_t,
            )

            user32.GetAncestor.argtypes = [wintypes.HWND, wintypes.UINT]
            user32.GetAncestor.restype = wintypes.HWND
            comctl32.DefSubclassProc.argtypes = [
                wintypes.HWND,
                wintypes.UINT,
                wintypes.WPARAM,
                wintypes.LPARAM,
            ]
            comctl32.DefSubclassProc.restype = ctypes.c_ssize_t
            user32.ChangeWindowMessageFilterEx.argtypes = [
                wintypes.HWND,
                wintypes.UINT,
                wintypes.UINT,
                ctypes.c_void_p,
            ]
            user32.ChangeWindowMessageFilterEx.restype = wintypes.BOOL

            shell32.DragAcceptFiles.argtypes = [wintypes.HWND, wintypes.BOOL]
            shell32.DragAcceptFiles.restype = None
            shell32.DragQueryFileW.argtypes = [
                wintypes.HANDLE,
                wintypes.UINT,
                wintypes.LPWSTR,
                wintypes.UINT,
            ]
            shell32.DragQueryFileW.restype = wintypes.UINT
            shell32.DragFinish.argtypes = [wintypes.HANDLE]
            shell32.DragFinish.restype = None

            comctl32.SetWindowSubclass.argtypes = [
                wintypes.HWND,
                sous_classe,
                ctypes.c_size_t,
                ctypes.c_size_t,
            ]
            comctl32.SetWindowSubclass.restype = wintypes.BOOL
            comctl32.RemoveWindowSubclass.argtypes = [
                wintypes.HWND,
                sous_classe,
                ctypes.c_size_t,
            ]
            comctl32.RemoveWindowSubclass.restype = wintypes.BOOL

            self.root.update_idletasks()
            identifiant = self.root.winfo_id()
            ancetre = user32.GetAncestor(identifiant, GA_ROOT)
            self.hwnd = int(ancetre or identifiant or 0)
            if not self.hwnd:
                self.erreur = "fenêtre Tk sans handle Win32 exploitable"
                return

            shell32.DragAcceptFiles(self.hwnd, True)
            for message in (WM_DROPFILES, WM_COPYDATA, 0x0049):
                try:
                    user32.ChangeWindowMessageFilterEx(
                        self.hwnd, message, MSGFLT_ALLOW, None
                    )
                except Exception:  # pragma: no cover - API optionnelle
                    pass

            def _procedure(hwnd, msg, wparam, lparam, _uid, _ref):
                if msg == WM_DROPFILES:
                    # Règle absolue : zéro appel Tk (`root.after`, widgets…) ici.
                    # `DispatchMessageW` exécute ce callback pendant
                    # `root.mainloop()` : ré-entrer dans `_tkinter` provoque
                    # `Fatal Python error: PyEval_RestoreThread`.
                    try:
                        chemins = extraire_chemins_hdrop(wparam, shell32)
                    except Exception:  # pragma: no cover - HDROP invalide
                        chemins = []
                    self._file_depots.put(chemins)
                    return 0
                if msg == WM_NCDESTROY:
                    # Ordre documenté (MSDN) : retirer la sous-classe pendant
                    # WM_NCDESTROY, puis laisser la procédure d'origine finir.
                    # `_retirer_sous_classe` ne touche jamais à Tk.
                    self._retirer_sous_classe()
                    return comctl32.DefSubclassProc(hwnd, msg, wparam, lparam)
                return comctl32.DefSubclassProc(hwnd, msg, wparam, lparam)

            self._user32 = user32
            self._shell32 = shell32
            self._comctl32 = comctl32
            # Référence forte indispensable : sinon ctypes/libffi rappelle un
            # pointeur libéré (crash à la fermeture).
            self._proc = sous_classe(_procedure)

            if not comctl32.SetWindowSubclass(
                self.hwnd, self._proc, self._SOUS_CLASSE_ID, 0
            ):
                self.erreur = "SetWindowSubclass a échoué"
                self._proc = None
                return
            self.actif = True
            _SUBCLASSES_ACTIVES.add(self)
            # Scrutateur côté boucle Tk (thread propriétaire) : les dépôts sont
            # relayés hors du callback Win32.
            self._after_id = self.root.after(50, self._scruter_depots)
        except Exception as exc:  # pragma: no cover - repli hors Windows
            self.erreur = f"{type(exc).__name__} : {exc}"
            self.actif = False


# ---------------------------------------------------------------------------
# Glisser-déposer TkinterDnD (Linux, optionnel)
# ---------------------------------------------------------------------------


def importer_tkinterdnd2() -> object | None:
    """Import isolé de ``tkinterdnd2`` (paquet tiers facultatif)."""

    try:
        import tkinterdnd2  # type: ignore[import-not-found]
    except Exception:
        return None
    return tkinterdnd2


def charger_module_dnd(
    importateur: Callable[[], object | None] | None = None,
) -> object | None:
    """Détection injectable de ``tkinterdnd2`` (``None`` si absent/inexploitable)."""

    if importateur is None:
        importateur = importer_tkinterdnd2
    try:
        module = importateur()
    except Exception:
        return None
    return module


def creer_racine(module_dnd: object | None = None) -> "tk.Tk":
    """Crée la racine Tk, via ``TkinterDnD.Tk()`` si le module est disponible."""

    if tk is None:  # pragma: no cover
        raise RuntimeError("tkinter indisponible")
    if module_dnd is not None:
        wrapper = getattr(module_dnd, "TkinterDnD", None)
        fabrique = getattr(wrapper, "Tk", None)
        if callable(fabrique):
            try:
                return fabrique()
            except Exception:
                pass
    return tk.Tk()


def extraire_chemins_dnd(root: "tk.Misc", data: object) -> list[str]:
    """Découpe ``event.data`` de TkinterDnD (liste Tcl, accolades conservées)."""

    if data is None:
        return []
    texte = str(data)
    if not texte.strip():
        return []
    tk_interp = getattr(root, "tk", None)
    splitlist = getattr(tk_interp, "splitlist", None)
    elements: Iterable[object]
    if callable(splitlist):
        try:
            elements = splitlist(texte)
        except Exception:
            elements = [texte]
    else:
        elements = [texte]
    chemins: list[str] = []
    for element in elements:
        valeur = str(element)
        if not valeur:
            continue
        # Certains fournisseurs renvoient encore une entrée globale entourée
        # d'accolades : ``splitlist`` les retire déjà, ceci couvre le repli.
        if (
            len(valeur) >= 2
            and valeur[0] == "{"
            and valeur[-1] == "}"
        ):
            valeur = valeur[1:-1]
        if valeur:
            chemins.append(valeur)
    return chemins


class GestionnaireDropTkinterDnD:
    """Active ``drop_target_register(DND_FILES)`` sur la racine/zone Tk.

    Utilisé hors Windows quand ``tkinterdnd2`` est installé et que la racine a
    été créée par ``TkinterDnD.Tk()``. Sans module ou sans méthode DnD, l'objet
    reste inactif sans lever d'exception.
    """

    def __init__(
        self,
        root: "tk.Misc",
        callback: Callable[[list[str]], None],
        module: object | None,
        zone: "tk.Misc | None" = None,
    ) -> None:
        self.root = root
        self.callback = callback
        self.module = module
        self.zone = zone if zone is not None else root
        self.actif = False
        self.erreur: str | None = None
        self._dnd_files: object | None = None
        self._lie_id: object | None = None

        if module is None or tk is None:
            self.erreur = "module tkinterdnd2 indisponible"
            return
        if not (
            hasattr(self.zone, "drop_target_register")
            and hasattr(self.zone, "dnd_bind")
        ):
            self.erreur = "racine Tk non créée via TkinterDnD.Tk()"
            return
        try:
            dnd_files = getattr(module, "DND_FILES", None)
            if dnd_files is None:
                wrapper = getattr(module, "TkinterDnD", None)
                dnd_files = getattr(wrapper, "DND_FILES", None)
            self._dnd_files = dnd_files if dnd_files is not None else "DND_Files"
            self.zone.drop_target_register(self._dnd_files)
            self._lie_id = self.zone.dnd_bind("<<Drop>>", self._sur_drop)
            self.actif = True
        except Exception as exc:
            self.erreur = f"{type(exc).__name__} : {exc}"
            self.actif = False

    def _sur_drop(self, event: object) -> str:
        donnees = getattr(event, "data", event)
        chemins = extraire_chemins_dnd(self.root, donnees)
        if chemins:
            try:
                self.callback(chemins)
            except Exception:  # pragma: no cover - callback applicatif
                pass
        action = getattr(event, "action", None)
        return str(action) if action else "copy"

    def desactiver(self) -> None:
        """Retire la cible de dépôt (idempotent, jamais d'exception)."""

        if not self.actif:
            return
        self.actif = False
        try:
            desinscrire = getattr(self.zone, "drop_target_unregister", None)
            if callable(desinscrire):
                desinscrire()
        except Exception:  # pragma: no cover - racine déjà détruite
            pass
        if self._lie_id is not None:
            try:
                delier = getattr(self.zone, "dnd_unbind", None)
                if callable(delier):
                    delier("<<Drop>>", self._lie_id)
            except Exception:  # pragma: no cover - API facultative
                pass
            self._lie_id = None


# ---------------------------------------------------------------------------
# Sélecteur intégré de fichiers/dossiers (bibliothèque standard)
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class ContenuDossier:
    """Résultat pur du listage d'un dossier pour le sélecteur intégré."""

    dossiers: tuple[Path, ...] = ()
    fichiers: tuple[Path, ...] = ()
    erreur: str | None = None


def normaliser_chemin_saisi(
    texte: str | Path, dossier_courant: Path | None = None
) -> Path | None:
    """Nettoie un chemin saisi (guillemets, espaces, ``~``) et le rend absolu.

    Un chemin relatif est résolu par rapport à ``dossier_courant`` (ou au
    dossier de travail courant à défaut). Renvoie ``None`` si la saisie est
    vide ou inexploitable.
    """

    brut = gp.nettoyer_entree(texte)
    if not brut:
        return None
    try:
        chemin = Path(os.path.expanduser(brut))
        if not chemin.is_absolute():
            base = Path(dossier_courant) if dossier_courant is not None else Path.cwd()
            chemin = base / chemin
        return Path(os.path.normpath(str(chemin)))
    except (OSError, RuntimeError, ValueError):
        return None


def lister_contenu_dossier(
    dossier: str | Path, tous_fichiers: bool = False
) -> ContenuDossier:
    """Liste les sous-dossiers et fichiers d'un dossier, sans exception.

    Les sous-dossiers sont toujours retournés ; en mode filtré seuls les
    fichiers ``.ly`` (insensible à la casse) sont retournés. Les entrées
    illisibles (permissions) sont ignorées et un dossier disparu ou illisible
    produit ``ContenuDossier(erreur=...)``.
    """

    base = Path(dossier)
    try:
        if not base.exists():
            return ContenuDossier(erreur=f"Dossier introuvable : {base}")
        if not base.is_dir():
            return ContenuDossier(erreur=f"N'est pas un dossier : {base}")
    except OSError as exc:
        return ContenuDossier(erreur=f"Dossier illisible : {base} ({exc})")

    dossiers: list[Path] = []
    fichiers: list[Path] = []
    try:
        with os.scandir(base) as entrees:
            for entree in entrees:
                try:
                    chemin = base / entree.name
                    if entree.is_dir():
                        dossiers.append(chemin)
                    elif entree.is_file():
                        if tous_fichiers or chemin.suffix.lower() == ".ly":
                            fichiers.append(chemin)
                except OSError:
                    # Nom ou attribut illisible : on l'ignore proprement.
                    continue
    except OSError as exc:
        return ContenuDossier(erreur=f"Dossier illisible : {base} ({exc})")

    dossiers.sort(key=lambda p: (p.name.casefold(), p.name))
    fichiers.sort(key=lambda p: (p.name.casefold(), p.name))
    return ContenuDossier(tuple(dossiers), tuple(fichiers))


def dossier_initial(dossier_prefere: str | Path | None = None) -> Path:
    """Dossier de départ : préférence valide, sinon cwd, sinon home."""

    candidats: list[Path] = []
    if dossier_prefere is not None:
        prefere = normaliser_chemin_saisi(str(dossier_prefere))
        if prefere is not None:
            candidats.append(prefere)
    try:
        candidats.append(Path.cwd())
    except OSError:
        pass
    try:
        candidats.append(Path.home())
    except RuntimeError:
        pass
    for candidat in candidats:
        try:
            if candidat.is_dir():
                return candidat
        except OSError:
            continue
    return Path(os.path.abspath(os.sep))


class DialogueSelection:
    """Fenêtre modale de sélection de fichiers ``.ly`` ou de dossier.

    Mode ``"fichiers"`` : sélection multiple (dossiers navigables, fichiers
    ``.ly`` listés, case « Tous les fichiers » pour lever le filtre).
    Mode ``"dossier"`` : un seul dossier (sélection du sous-dossier choisi ou
    du dossier courant).
    """

    MODE_FICHIERS = "fichiers"
    MODE_DOSSIER = "dossier"

    def __init__(
        self,
        parent: "tk.Misc",
        mode: str = MODE_FICHIERS,
        dossier_depart: str | Path | None = None,
    ) -> None:
        if tk is None:  # pragma: no cover
            raise RuntimeError("tkinter indisponible")
        if mode not in (self.MODE_FICHIERS, self.MODE_DOSSIER):
            raise ValueError(f"mode inconnu : {mode!r}")
        self.parent = parent
        self.mode = mode
        self.resultat: list[Path] | None = None
        self.dossier_courant = dossier_initial(dossier_depart)
        self._elements: dict[str, Path] = {}

        self.fenetre = tk.Toplevel(parent)
        self.fenetre.title(
            "Choisir une ou plusieurs partitions"
            if mode == self.MODE_FICHIERS
            else "Choisir un dossier de partitions"
        )
        self.fenetre.geometry("760x500")
        self.fenetre.minsize(560, 360)
        try:
            self.fenetre.transient(parent)
        except Exception:  # pragma: no cover - parent particulier
            pass
        self.chemin_var = tk.StringVar(
            master=self.fenetre, value=str(self.dossier_courant)
        )
        self.message_var = tk.StringVar(master=self.fenetre, value="")
        self.tous_fichiers = tk.BooleanVar(master=self.fenetre, value=False)
        self._construire()
        self._rafraichir()
        self.fenetre.protocol("WM_DELETE_WINDOW", self._annuler)
        self.fenetre.bind("<Escape>", lambda _e: self._annuler())

    def _construire(self) -> None:
        principal = ttk.Frame(self.fenetre, padding=10)
        principal.pack(fill="both", expand=True)

        ligne_chemin = ttk.Frame(principal)
        ligne_chemin.pack(fill="x")
        ttk.Label(ligne_chemin, text="Chemin").pack(side="left")
        self.entree_chemin = ttk.Entry(
            ligne_chemin, textvariable=self.chemin_var
        )
        self.entree_chemin.pack(side="left", fill="x", expand=True, padx=6)
        self.entree_chemin.bind("<Return>", self._sur_aller)
        ttk.Button(ligne_chemin, text="Aller", command=self._sur_aller).pack(
            side="left"
        )

        ligne_nav = ttk.Frame(principal)
        ligne_nav.pack(fill="x", pady=(6, 0))
        ttk.Button(
            ligne_nav, text="Remonter", command=self._remonter
        ).pack(side="left")
        ttk.Button(
            ligne_nav, text="Accueil", command=self._aller_accueil
        ).pack(side="left", padx=(4, 0))
        ttk.Button(
            ligne_nav, text="Dossier courant", command=self._aller_courant
        ).pack(side="left", padx=(4, 0))
        if self.mode == self.MODE_FICHIERS:
            ttk.Checkbutton(
                ligne_nav,
                text="Tous les fichiers",
                variable=self.tous_fichiers,
                command=self._rafraichir,
            ).pack(side="right")

        cadre_liste = ttk.Frame(principal)
        cadre_liste.pack(fill="both", expand=True, pady=(8, 0))
        self.tableau = ttk.Treeview(
            cadre_liste,
            columns=("nom", "genre"),
            show="headings",
            selectmode=(
                "extended"
                if self.mode == self.MODE_FICHIERS
                else "browse"
            ),
            height=14,
        )
        self.tableau.heading("nom", text="Nom")
        self.tableau.heading("genre", text="Type")
        self.tableau.column("nom", width=520, anchor="w")
        self.tableau.column("genre", width=140, anchor="w")
        defilement = ttk.Scrollbar(
            cadre_liste, orient="vertical", command=self.tableau.yview
        )
        self.tableau.configure(yscrollcommand=defilement.set)
        self.tableau.pack(side="left", fill="both", expand=True)
        defilement.pack(side="right", fill="y")
        self.tableau.bind("<Double-1>", self._sur_double_clic)

        ttk.Label(
            principal, textvariable=self.message_var, anchor="w"
        ).pack(fill="x", pady=(6, 0))

        actions = ttk.Frame(principal)
        actions.pack(fill="x", pady=(8, 0))
        ttk.Button(actions, text="Choisir", command=self._valider).pack(
            side="right"
        )
        ttk.Button(actions, text="Annuler", command=self._annuler).pack(
            side="right", padx=(0, 6)
        )

    def afficher(self) -> list[Path] | None:
        """Affiche la fenêtre en modal et renvoie les chemins validés."""

        try:
            self.fenetre.grab_set()
        except Exception:  # pragma: no cover - pas de gestionnaire de fenêtre
            pass
        try:
            self.entree_chemin.focus_set()
        except Exception:  # pragma: no cover
            pass
        try:
            self.fenetre.wait_window()
        finally:
            try:
                self.fenetre.grab_release()
            except Exception:  # pragma: no cover
                pass
        return self.resultat

    # -- Navigation ---------------------------------------------------------

    def _naviguer(self, dossier: str | Path) -> bool:
        cible = Path(dossier)
        try:
            if not cible.is_dir():
                self.message_var.set(f"Dossier introuvable : {cible}")
                return False
        except OSError:
            self.message_var.set(f"Dossier illisible : {cible}")
            return False
        self.dossier_courant = cible
        self.chemin_var.set(str(cible))
        self._rafraichir()
        return True

    def _remonter(self) -> None:
        parent = self.dossier_courant.parent
        if parent == self.dossier_courant:
            self.message_var.set("Dossier racine atteint.")
            return
        self._naviguer(parent)

    def _aller_accueil(self) -> None:
        try:
            accueil = Path.home()
        except RuntimeError:
            self.message_var.set("Dossier personnel introuvable.")
            return
        self._naviguer(accueil)

    def _aller_courant(self) -> None:
        try:
            courant = Path.cwd()
        except OSError:
            self.message_var.set("Dossier de travail courant introuvable.")
            return
        self._naviguer(courant)

    def _sur_aller(self, _event: object = None) -> str:
        cible = normaliser_chemin_saisi(
            self.chemin_var.get(), self.dossier_courant
        )
        if cible is None:
            self.message_var.set("Chemin vide.")
            return "break"
        try:
            est_dossier = cible.is_dir()
            est_fichier = cible.is_file()
        except OSError:
            est_dossier = est_fichier = False
        if est_dossier:
            self._naviguer(cible)
        elif self.mode == self.MODE_FICHIERS and est_fichier:
            if self._fichier_accepte(cible):
                self.resultat = [cible]
                self.fenetre.destroy()
            else:
                self.message_var.set(
                    "Seuls les fichiers .ly sont acceptés "
                    "(cochez « Tous les fichiers »)."
                )
        else:
            self.message_var.set(f"Chemin introuvable : {cible}")
        return "break"

    # -- Contenu ------------------------------------------------------------

    def _rafraichir(self) -> None:
        contenu = lister_contenu_dossier(
            self.dossier_courant,
            tous_fichiers=bool(self.tous_fichiers.get())
            and self.mode == self.MODE_FICHIERS,
        )
        self.tableau.delete(*self.tableau.get_children())
        self._elements.clear()
        dossiers = contenu.dossiers
        fichiers = (
            contenu.fichiers if self.mode == self.MODE_FICHIERS else ()
        )
        for index, dossier in enumerate(dossiers):
            iid = f"d{index}"
            self._elements[iid] = dossier
            self.tableau.insert(
                "", "end", iid=iid, values=(dossier.name, "Dossier")
            )
        for index, fichier in enumerate(fichiers):
            iid = f"f{index}"
            self._elements[iid] = fichier
            self.tableau.insert(
                "", "end", iid=iid, values=(fichier.name, "Fichier")
            )
        if contenu.erreur:
            self.message_var.set(contenu.erreur)
        elif not self._elements:
            self.message_var.set("Dossier vide.")
        else:
            self.message_var.set(
                f"{len(dossiers)} dossier(s), {len(fichiers)} fichier(s)."
            )

    def _fichier_accepte(self, chemin: Path) -> bool:
        if self.mode != self.MODE_FICHIERS:
            return False
        try:
            if not chemin.is_file():
                return False
        except OSError:
            return False
        return (
            bool(self.tous_fichiers.get())
            or chemin.suffix.lower() == ".ly"
        )

    def _chemins_selectionnes(self) -> list[Path]:
        chemins: list[Path] = []
        for iid in self.tableau.selection():
            chemin = self._elements.get(iid)
            if chemin is not None:
                chemins.append(chemin)
        return chemins

    def _sur_double_clic(self, event: object) -> None:
        iid = self.tableau.identify_row(getattr(event, "y", 0))
        chemin = self._elements.get(iid)
        if chemin is None:
            return
        try:
            est_dossier = chemin.is_dir()
        except OSError:
            est_dossier = False
        if est_dossier:
            self._naviguer(chemin)
        elif self._fichier_accepte(chemin):
            self.tableau.selection_set(iid)
            self._valider()

    # -- Validation ---------------------------------------------------------

    def _valider(self) -> None:
        selection = self._chemins_selectionnes()
        if self.mode == self.MODE_DOSSIER:
            if not selection:
                try:
                    valide = self.dossier_courant.is_dir()
                except OSError:
                    valide = False
                if not valide:
                    self.message_var.set(
                        f"Dossier introuvable : {self.dossier_courant}"
                    )
                    return
                self.resultat = [self.dossier_courant]
                self.fenetre.destroy()
                return
            cible = selection[0]
            try:
                if cible.is_dir():
                    self.resultat = [cible]
                    self.fenetre.destroy()
                    return
            except OSError:
                pass
            self.message_var.set("Choisissez un dossier.")
            return

        if not selection:
            self.message_var.set("Sélectionnez au moins un fichier.")
            return
        if len(selection) == 1:
            try:
                if selection[0].is_dir():
                    self._naviguer(selection[0])
                    return
            except OSError:
                pass
        fichiers = [p for p in selection if self._fichier_accepte(p)]
        if not fichiers:
            self.message_var.set(
                "Sélectionnez au moins un fichier .ly "
                "(ou cochez « Tous les fichiers »)."
            )
            return
        if len(fichiers) != len(selection):
            self.message_var.set("Sélectionnez uniquement des fichiers.")
            return
        self.resultat = fichiers
        self.fenetre.destroy()

    def _annuler(self) -> None:
        self.resultat = None
        try:
            self.fenetre.destroy()
        except Exception:  # pragma: no cover - déjà détruite
            pass


# ---------------------------------------------------------------------------
# Ouverture de fichiers
# ---------------------------------------------------------------------------


def ouvrir_chemin(chemin: str | Path) -> bool:
    """Ouvre un fichier/dossier avec l'application associée, sans exception."""

    chemin = Path(chemin)
    try:
        if sys.platform == "win32":
            os.startfile(str(chemin))  # type: ignore[attr-defined]
            return True
        import webbrowser

        return webbrowser.open(chemin.as_uri())
    except (OSError, ValueError):
        return False


# ---------------------------------------------------------------------------
# Fenêtre principale
# ---------------------------------------------------------------------------


class FenetreLilycore:
    """Fenêtre Tk de génération de paroles, testable sans LilyPond réel."""

    COLONNES = ("partition", "dossier", "statut")

    def __init__(
        self,
        root: "tk.Tk",
        chemins_initiaux: Sequence[str | Path] | None = None,
        executer_fichier: Callable[..., "gp.ResultatExecution"] | None = None,
        regles_path: str | Path | None = None,
        binaire_lilypond: "gp.BinaireLilyPond | None | object" = _AUTO,
        module_dnd: object = _AUTO,
    ) -> None:
        if tk is None:  # pragma: no cover
            raise RuntimeError("tkinter indisponible")

        self.root = root
        self.executer_fichier = executer_fichier or gp.traiter_fichier

        self.sources: list[Path] = []
        self._cles_sources: set[str] = set()
        self._exclus: set[str] = set()
        self._resultats: dict[str, "gp.ResultatExecution"] = {}
        self._iids: dict[str, str] = {}
        self._chemins_par_iid: dict[str, Path] = {}
        self._fichiers_lot: list[Path] = []
        self._file: "queue.Queue[tuple]" = queue.Queue()
        self._thread: threading.Thread | None = None
        self._after_id: str | None = None
        self._arret = False
        self._en_cours = False
        self._ferme = False
        self._gc_actif = False
        self._dernier_pdf: Path | None = None
        self._derniere_sortie: Path | None = None
        self._journal = ""
        self._gestionnaire_drop: (
            GestionnaireDropWin32 | GestionnaireDropTkinterDnD | None
        ) = None
        self._dernier_dossier_selection: Path | None = None
        self._module_dnd_charge = False
        self._binaire_lilypond: "gp.BinaireLilyPond | None" = None
        self._erreur_lilypond: str | None = None

        root.title("Lilycore — paroles automatiques (LilyPond)")
        root.geometry(TAILLE_INITIALE)
        root.minsize(*TAILLE_MINIMALE)
        try:
            style = ttk.Style(root)
            if "vista" in style.theme_names():
                style.theme_use("vista")
        except Exception:  # pragma: no cover - thème indisponible
            pass

        self.recursif = tk.BooleanVar(master=root, value=False)
        self.ornements_var = tk.BooleanVar(master=root, value=True)
        self.agrements_var = tk.BooleanVar(master=root, value=False)
        self.inverser_armure_var = tk.BooleanVar(master=root, value=True)
        self.rythme_var = tk.BooleanVar(master=root, value=True)
        self.symboles_clef_var = tk.BooleanVar(master=root, value=True)
        self.compiler_var = tk.BooleanVar(master=root, value=True)
        self.cache_var = tk.BooleanVar(master=root, value=True)
        self.regles_var = tk.StringVar(
            master=root, value=str(regles_path or gp.REGLE_PAR_DEFAUT)
        )
        self.chemin_var = tk.StringVar(master=root, value="")
        self.recap_var = tk.StringVar(master=root, value="")
        self.progression_var = tk.StringVar(master=root, value="")
        self.statut_var = tk.StringVar(master=root, value="")

        self._construire()
        if binaire_lilypond is _AUTO:
            try:
                self._binaire_lilypond = gp.resoudre_lilypond()
            except RuntimeError as exc:
                self._binaire_lilypond = None
                self._erreur_lilypond = str(exc)
        elif binaire_lilypond is None:
            self._binaire_lilypond = None
        else:
            self._binaire_lilypond = binaire_lilypond  # type: ignore[assignment]
        if sys.platform == "win32":
            self._gestionnaire_drop = GestionnaireDropWin32(root, self._sur_depot)
        else:
            module_dnd = (
                charger_module_dnd() if module_dnd is _AUTO else module_dnd
            )
            self._module_dnd_charge = module_dnd is not None
            if module_dnd is not None:
                self._gestionnaire_drop = GestionnaireDropTkinterDnD(
                    root, self._sur_depot, module_dnd
                )
        self._maj_barre_etat()
        root.bind("<Destroy>", self._sur_destroy, add="+")
        self.recursif.trace_add("write", lambda *_: self._rafraichir_partitions())

        if chemins_initiaux:
            self.ajouter_sources(chemins_initiaux)
        else:
            self._rafraichir_partitions()

    # -- Construction de l'interface ---------------------------------------

    def _construire(self) -> None:
        self.statut_barre = ttk.Label(
            self.root,
            textvariable=self.statut_var,
            relief="sunken",
            anchor="w",
            padding=(6, 3),
        )
        self.statut_barre.pack(side="bottom", fill="x")

        principal = ttk.Frame(self.root, padding=12)
        principal.pack(fill="both", expand=True)

        self.zone_depot = tk.Label(
            principal,
            text=(
                "Glissez-déposez ici 1 ou plusieurs fichiers .ly\n"
                "ou un dossier — ou cliquez pour parcourir"
            ),
            justify="center",
            anchor="center",
            relief="groove",
            borderwidth=2,
            padx=12,
            pady=18,
            bg="#eef3fa",
            fg="#243b53",
            font=("Segoe UI", 11),
            cursor="hand2",
        )
        self.zone_depot.pack(fill="x")
        self.zone_depot.bind("<Button-1>", lambda _e: self.ajouter_fichiers())

        barre = ttk.Frame(principal)
        barre.pack(fill="x", pady=(8, 0))
        ttk.Button(
            barre, text="Ajouter des fichiers…", command=self.ajouter_fichiers
        ).pack(side="left")
        ttk.Button(
            barre, text="Ajouter un dossier…", command=self.ajouter_dossier
        ).pack(side="left", padx=(4, 0))
        ttk.Button(barre, text="Retirer", command=self.retirer_selection).pack(
            side="left", padx=(4, 0)
        )
        ttk.Button(barre, text="Vider", command=self.vider).pack(
            side="left", padx=(4, 0)
        )

        ligne_chemin = ttk.Frame(principal)
        ligne_chemin.pack(fill="x", pady=(6, 0))
        ttk.Label(ligne_chemin, text="Chemin (fichier ou dossier)").pack(
            side="left"
        )
        self.entree_chemin = ttk.Entry(
            ligne_chemin, textvariable=self.chemin_var
        )
        self.entree_chemin.pack(side="left", fill="x", expand=True, padx=6)
        self.entree_chemin.bind("<Return>", self._sur_retour_chemin)
        ttk.Button(ligne_chemin, text="Ajouter", command=self.ajouter_saisie).pack(
            side="left"
        )

        ttk.Label(
            principal, textvariable=self.recap_var, justify="left"
        ).pack(fill="x", pady=(6, 0))

        cadre_tableau = ttk.Frame(principal)
        cadre_tableau.pack(fill="both", expand=True, pady=(8, 0))
        self.tableau = ttk.Treeview(
            cadre_tableau,
            columns=self.COLONNES,
            show="headings",
            height=6,
            selectmode="browse",
        )
        self.tableau.heading("partition", text="Partition")
        self.tableau.heading("dossier", text="Dossier")
        self.tableau.heading("statut", text="Statut")
        self.tableau.column("partition", width=240, anchor="w")
        self.tableau.column("dossier", width=380, anchor="w")
        self.tableau.column("statut", width=150, anchor="w")
        defilement = ttk.Scrollbar(
            cadre_tableau, orient="vertical", command=self.tableau.yview
        )
        self.tableau.configure(yscrollcommand=defilement.set)
        self.tableau.pack(side="left", fill="both", expand=True)
        defilement.pack(side="right", fill="y")
        self.tableau.bind("<<TreeviewSelect>>", self._sur_selection)
        self.tableau.bind("<Double-1>", self._sur_double_clic)

        options = ttk.LabelFrame(principal, text="Options", padding=8)
        options.pack(fill="x", pady=(8, 0))
        for colonne, (texte, variable) in enumerate(
            [
                ("Inclure les sous-dossiers", self.recursif),
                ("Ornements baroques", self.ornements_var),
                ("Notes d'agrément", self.agrements_var),
            ]
        ):
            ttk.Checkbutton(
                options, text=texte, variable=variable
            ).grid(row=0, column=colonne, sticky="w", padx=(0, 16))
        for colonne, (texte, variable) in enumerate(
            [
                ("Compiler en PDF", self.compiler_var),
                ("Utiliser le cache", self.cache_var),
                ("Inverser selon l'armure", self.inverser_armure_var),
            ]
        ):
            ttk.Checkbutton(
                options, text=texte, variable=variable
            ).grid(row=1, column=colonne, sticky="w", padx=(0, 16), pady=(4, 0))
        for colonne, (texte, variable) in enumerate(
            [
                ("Indications rythmiques (pistes et barres)", self.rythme_var),
                (
                    "Symboles de clef colorés (autre clef en exposant)",
                    self.symboles_clef_var,
                ),
            ]
        ):
            ttk.Checkbutton(
                options, text=texte, variable=variable
            ).grid(row=2, column=colonne, sticky="w", padx=(0, 16), pady=(4, 0))

        ligne_regles = ttk.Frame(options)
        ligne_regles.grid(row=3, column=0, columnspan=3, sticky="ew", pady=(8, 0))
        options.columnconfigure(2, weight=1)
        ttk.Label(ligne_regles, text="Fichier de règles").pack(side="left")
        ttk.Entry(
            ligne_regles, textvariable=self.regles_var
        ).pack(side="left", fill="x", expand=True, padx=6)
        ttk.Button(
            ligne_regles, text="Parcourir…", command=self.choisir_regles
        ).pack(side="left")
        ttk.Button(
            ligne_regles, text="Ouvrir", command=self.ouvrir_regles
        ).pack(side="left", padx=(4, 0))

        actions = ttk.Frame(principal)
        actions.pack(fill="x", pady=(8, 0))
        self.bouton_lancer = ttk.Button(
            actions, text="Lancer la génération", command=self.lancer
        )
        self.bouton_lancer.pack(side="left")
        self.bouton_arreter = ttk.Button(
            actions, text="Arrêter", command=self.arreter, state="disabled"
        )
        self.bouton_arreter.pack(side="left", padx=(4, 0))
        self.bouton_pdf = ttk.Button(
            actions,
            text="Ouvrir le PDF",
            command=self.ouvrir_pdf,
            state="disabled",
        )
        self.bouton_pdf.pack(side="left", padx=(4, 0))
        self.bouton_dossier = ttk.Button(
            actions,
            text="Ouvrir le dossier",
            command=self.ouvrir_dossier,
            state="disabled",
        )
        self.bouton_dossier.pack(side="left", padx=(4, 0))

        ligne_progression = ttk.Frame(principal)
        ligne_progression.pack(fill="x", pady=(6, 0))
        self.barre_progression = ttk.Progressbar(
            ligne_progression, mode="determinate"
        )
        self.barre_progression.pack(side="left", fill="x", expand=True)
        ttk.Label(
            ligne_progression, textvariable=self.progression_var
        ).pack(side="left", padx=(8, 0))

        cadre_rapport = ttk.LabelFrame(principal, text="Rapport", padding=4)
        cadre_rapport.pack(fill="both", expand=True, pady=(8, 0))
        self.rapport = tk.Text(
            cadre_rapport,
            height=8,
            wrap="none",
            state="disabled",
            font=("Consolas", 9),
        )
        defilement_rapport = ttk.Scrollbar(
            cadre_rapport, orient="vertical", command=self.rapport.yview
        )
        self.rapport.configure(yscrollcommand=defilement_rapport.set)
        self.rapport.pack(side="left", fill="both", expand=True)
        defilement_rapport.pack(side="right", fill="y")
        self.rapport.tag_configure("erreur", foreground="#a40000")
        self.rapport.tag_configure("succes", foreground="#0a6b0a")
        self._maj_boutons_ouverture()

    # -- Sources ------------------------------------------------------------

    def ajouter_sources(self, entrees: Iterable[str | Path]) -> int:
        """Ajoute des fichiers/dossiers (textes nettoyés, doublons écartés)."""

        if self._en_cours:
            self._maj_barre_etat()
            self.statut_var.set(
                self.statut_var.get()
                + "   ·   ajout ignoré : génération en cours"
            )
            return 0

        ajoutes = 0
        for entree in entrees:
            texte = gp.nettoyer_entree(entree)
            if not texte:
                continue
            chemin = Path(texte)
            try:
                cle = str(chemin.resolve()).lower()
            except OSError:  # pragma: no cover - défensif
                cle = texte.lower()
            # Un fichier retiré (exclusion) redevient ajoutable : lever
            # l'exclusion AVANT le test de doublon, qui sinon court-circuite
            # le ré-ajout et laisse la partition bloquée hors de la table.
            reintegre = False
            if cle in self._exclus:
                self._exclus.discard(cle)
                reintegre = True
            if cle in self._cles_sources:
                if reintegre:
                    ajoutes += 1
                continue
            self._cles_sources.add(cle)
            self.sources.append(chemin)
            ajoutes += 1
        if ajoutes:
            self._rafraichir_partitions()
        return ajoutes

    def _dossier_depart_selection(self) -> Path:
        return dossier_initial(self._dernier_dossier_selection)

    def ajouter_fichiers(self) -> None:
        dialogue = DialogueSelection(
            self.root,
            mode="fichiers",
            dossier_depart=self._dossier_depart_selection(),
        )
        chemins = dialogue.afficher() or []
        if chemins:
            self._dernier_dossier_selection = Path(chemins[0]).parent
            self.ajouter_sources(chemins)

    def ajouter_dossier(self) -> None:
        dialogue = DialogueSelection(
            self.root,
            mode="dossier",
            dossier_depart=self._dossier_depart_selection(),
        )
        chemins = dialogue.afficher() or []
        if chemins:
            self._dernier_dossier_selection = Path(chemins[0])
            self.ajouter_sources(chemins)

    def ajouter_saisie(self) -> None:
        texte = gp.nettoyer_entree(self.chemin_var.get())
        if not texte:
            return
        self.ajouter_sources([texte])
        self.chemin_var.set("")

    def _sur_retour_chemin(self, _event: object) -> str:
        self.ajouter_saisie()
        return "break"

    def retirer_selection(self) -> None:
        if self._en_cours:
            return
        for iid in self.tableau.selection():
            chemin = self._chemins_par_iid.get(iid)
            if chemin is not None:
                try:
                    self._exclus.add(str(chemin.resolve()).lower())
                except OSError:  # pragma: no cover
                    pass
        self._rafraichir_partitions()

    def vider(self) -> None:
        if self._en_cours:
            return
        self.sources.clear()
        self._cles_sources.clear()
        self._exclus.clear()
        self._resultats.clear()
        self._fichiers_lot.clear()
        self._iids.clear()
        self._chemins_par_iid.clear()
        self._dernier_pdf = None
        self._derniere_sortie = None
        self.tableau.delete(*self.tableau.get_children())
        self.recap_var.set("Aucune partition sélectionnée.")
        self.progression_var.set("")
        self.barre_progression.configure(maximum=1, value=0)
        self._maj_boutons_ouverture()
        self._afficher_texte("")

    def _rafraichir_partitions(self) -> None:
        if self._en_cours:
            return
        collecte = gp.collecter_partitions(
            self.sources, recursif=bool(self.recursif.get())
        )
        self.tableau.delete(*self.tableau.get_children())
        self._iids.clear()
        self._chemins_par_iid.clear()
        self._fichiers_lot = []
        for index, chemin in enumerate(collecte.fichiers):
            try:
                cle = str(chemin.resolve())
            except OSError:  # pragma: no cover
                cle = str(chemin)
            if cle.lower() in self._exclus:
                continue
            iid = f"p{index}"
            self._chemins_par_iid[iid] = chemin
            self._iids[cle] = iid
            self._fichiers_lot.append(chemin)
            self.tableau.insert(
                "",
                "end",
                iid=iid,
                values=(
                    chemin.name,
                    str(chemin.parent),
                    self._libelle_resultat(self._resultats.get(cle)),
                ),
            )
        self._maj_recap(collecte)
        if not self._fichiers_lot and not self.sources:
            self.recap_var.set("Aucune partition sélectionnée.")
        self.barre_progression.configure(
            maximum=max(1, len(self._fichiers_lot)),
            value=min(len(self._resultats), len(self._fichiers_lot)),
        )
        self._maj_boutons_ouverture()

    def _maj_recap(self, collecte: "gp.CollectePartitions") -> None:
        morceaux = [f"{len(self._fichiers_lot)} partition(s) retenue(s)"]
        if collecte.ignores:
            morceaux.append(f"{len(collecte.ignores)} ignoré(s)")
        if collecte.erreurs:
            morceaux.append(f"{len(collecte.erreurs)} chemin(s) invalide(s)")
        details: list[str] = []
        for chemin, motif in collecte.ignores[:4]:
            details.append(f"{chemin.name} ({motif})")
        if len(collecte.ignores) > 4:
            details.append(f"… {len(collecte.ignores) - 4} autre(s)")
        for texte, motif in collecte.erreurs[:4]:
            details.append(f"{texte or '(vide)'} ({motif})")
        if len(collecte.erreurs) > 4:
            details.append(f"… {len(collecte.erreurs) - 4} autre(s)")
        resume = " · ".join(morceaux)
        if details:
            resume += " — " + " ; ".join(details)
        self.recap_var.set(resume)

    # -- État, rapports -----------------------------------------------------

    @staticmethod
    def _libelle_resultat(
        resultat: "gp.ResultatExecution | None",
    ) -> str:
        if resultat is None:
            return "En attente"
        if resultat.code == 0:
            return "OK"
        if resultat.code == 1:
            return "Échec compilation"
        return "Erreur"

    def _resultat_pour_iid(self, iid: str | None) -> "gp.ResultatExecution | None":
        if not iid:
            return None
        chemin = self._chemins_par_iid.get(iid)
        if chemin is None:
            return None
        try:
            cle = str(chemin.resolve())
        except OSError:  # pragma: no cover
            cle = str(chemin)
        return self._resultats.get(cle)

    def _statut_iid(self, iid: str | None, statut: str) -> None:
        if not iid:
            return
        valeurs = list(self.tableau.item(iid, "values"))
        if len(valeurs) >= 3:
            valeurs[2] = statut
            self.tableau.item(iid, values=valeurs)

    def _afficher_texte(self, texte: str) -> None:
        en_bas = True
        ligne_haut = "1.0"
        try:
            en_bas = self.rapport.yview()[1] >= 0.999
            ligne_haut = self.rapport.index("@0,0")
        except Exception:  # pragma: no cover - widget non encore mappé
            pass
        self.rapport.configure(state="normal")
        self.rapport.delete("1.0", "end")
        for ligne in texte.splitlines():
            etiquette = ()
            if "ERREUR" in ligne or "ÉCHEC" in ligne or "Traceback" in ligne:
                etiquette = ("erreur",)
            elif "SUCCÈS" in ligne:
                etiquette = ("succes",)
            self.rapport.insert("end", ligne + "\n", etiquette)
        self.rapport.configure(state="disabled")
        try:
            if en_bas:
                self.rapport.see("end")
                self.rapport.yview_moveto(1.0)
            else:
                # Restaure la ligne visible en haut : un lecteur qui remonte
                # dans le journal pendant la génération n'est pas ramené.
                self.rapport.yview(ligne_haut)
        except Exception:  # pragma: no cover - widget détruit
            pass

    def _afficher_rapport_selection(self) -> None:
        selection = self.tableau.selection()
        resultat = self._resultat_pour_iid(selection[0] if selection else None)
        if resultat is None:
            return
        texte = resultat.rapport
        if not texte and resultat.erreur:
            texte = f"ERREUR : {resultat.erreur}"
        self._afficher_texte(texte or "Aucun rapport disponible.")

    def _maj_boutons_ouverture(self) -> None:
        resultat = self._choix_resultat_selection()
        pdf = (resultat.pdf if resultat is not None else None) or self._dernier_pdf
        sortie = (
            resultat.sortie if resultat is not None else None
        ) or self._derniere_sortie
        self.bouton_pdf.configure(
            state="normal" if pdf is not None else "disabled"
        )
        self.bouton_dossier.configure(
            state="normal" if (pdf is not None or sortie is not None) else "disabled"
        )

    def _sur_selection(self, _event: object = None) -> None:
        self._afficher_rapport_selection()
        self._maj_boutons_ouverture()

    def _sur_double_clic(self, _event: object = None) -> None:
        selection = self.tableau.selection()
        resultat = self._resultat_pour_iid(selection[0] if selection else None)
        if resultat is None:
            return
        if resultat.pdf is not None:
            self._ouvrir_ou_signaler(resultat.pdf, "PDF")
        elif resultat.sortie is not None:
            self._ouvrir_ou_signaler(resultat.sortie, "fichier généré")

    def _ouvrir_ou_signaler(self, chemin: Path, nature: str) -> None:
        if not Path(chemin).exists():
            messagebox.showinfo(
                "Lilycore", f"{nature} introuvable :\n{chemin}"
            )
            return
        if not ouvrir_chemin(chemin):
            messagebox.showerror(
                "Lilycore", f"Impossible d'ouvrir {nature} :\n{chemin}"
            )

    # -- Règles -------------------------------------------------------------

    def choisir_regles(self) -> None:
        depart = Path(self.regles_var.get() or gp.REGLE_PAR_DEFAUT)
        chemin = filedialog.askopenfilename(
            parent=self.root,
            title="Fichier de règles",
            initialdir=str(depart.parent),
            filetypes=[("Règles", "*.txt"), ("Tous les fichiers", "*.*")],
        )
        if chemin:
            self.regles_var.set(chemin)

    def ouvrir_regles(self) -> None:
        chemin = Path(self.regles_var.get() or gp.REGLE_PAR_DEFAUT)
        self._ouvrir_ou_signaler(chemin, "fichier de règles")

    # -- Exécution asynchrone ----------------------------------------------

    def _executeur_accepte_parametre(self, nom: str) -> bool:
        """Vrai si l'exécuteur injecté accepte le paramètre ``nom`` (ou ``**``)."""

        try:
            parametres = inspect.signature(self.executer_fichier).parameters
        except (TypeError, ValueError):  # pragma: no cover - signature opaque
            return True
        if nom in parametres:
            return True
        return any(
            p.kind == inspect.Parameter.VAR_KEYWORD
            for p in parametres.values()
        )

    def lancer(self) -> None:
        if self._en_cours:
            return
        self._rafraichir_partitions()
        fichiers = list(self._fichiers_lot)
        if not fichiers:
            messagebox.showinfo(
                "Lilycore",
                "Aucune partition à traiter.\n"
                "Glissez-déposez un fichier .ly ou un dossier, ou utilisez "
                "« Ajouter des fichiers… ».",
            )
            return

        regles = gp.nettoyer_entree(self.regles_var.get())
        if not regles or not Path(regles).exists():
            messagebox.showerror(
                "Lilycore", f"Fichier de règles introuvable :\n{regles}"
            )
            return

        self._en_cours = True
        self._arret = False
        self._resultats.clear()
        self._journal = ""
        self._dernier_pdf = None
        self._derniere_sortie = None
        self.bouton_lancer.configure(state="disabled")
        self.bouton_arreter.configure(state="normal")
        self.barre_progression.configure(maximum=len(fichiers), value=0)
        for iid in self.tableau.get_children():
            self._statut_iid(iid, "En attente")
        self.progression_var.set(f"0 / {len(fichiers)}")
        self._afficher_texte("Génération en cours…")

        options = {
            "regles_path": regles,
            "compiler": bool(self.compiler_var.get()),
            "use_cache": bool(self.cache_var.get()),
            "agrements": bool(self.agrements_var.get()),
            "ornements": bool(self.ornements_var.get()),
        }
        if self._executeur_accepte_parametre("inverser_armure"):
            options["inverser_armure"] = bool(
                self.inverser_armure_var.get()
            )
        if self._executeur_accepte_parametre("rythme"):
            options["rythme"] = bool(self.rythme_var.get())
        if self._executeur_accepte_parametre("symboles_clef"):
            options["symboles_clef"] = bool(self.symboles_clef_var.get())
        # Les objets tkinter (Variables, widgets) ne doivent être finalisés que
        # sur le thread Tk : un ramassage de cycles déclenché par le thread de
        # travail appellerait Tcl hors thread et peut corrompre le processus.
        # La collecte automatique est suspendue pendant le lot, puis restaurée
        # (et forcée) sur le thread Tk à la fin.
        self._gc_actif = gc.isenabled()
        gc.disable()
        self._thread = threading.Thread(
            target=self._worker, args=(fichiers, options), daemon=True
        )
        self._thread.start()
        self._planifier_lecture()

    def arreter(self) -> None:
        if not self._en_cours:
            return
        self._arret = True
        self.progression_var.set("Arrêt demandé…")
        self.bouton_arreter.configure(state="disabled")

    def _worker(
        self, fichiers: list[Path], options: dict[str, object]
    ) -> None:
        total = len(fichiers)
        try:
            for index, chemin in enumerate(fichiers, start=1):
                if self._arret:
                    break
                self._file.put(("debut", chemin, index, total))
                try:
                    resultat = self.executer_fichier(chemin, **options)
                except Exception as exc:  # défensif : l'interface ne meurt pas
                    resultat = gp.ResultatExecution(
                        source=Path(chemin),
                        sortie=None,
                        pdf=None,
                        code=2,
                        rapport="",
                        erreur=f"{type(exc).__name__} : {exc}",
                    )
                self._file.put(("resultat", chemin, resultat))
        finally:
            self._file.put(("fin",))

    def _planifier_lecture(self) -> None:
        if self._ferme:
            return
        self._after_id = self.root.after(80, self._lire_file)

    def _lire_file(self) -> None:
        self._after_id = None
        if self._ferme:
            return
        termine = False
        try:
            while True:
                message = self._file.get_nowait()
                genre = message[0]
                if genre == "debut":
                    _, chemin, index, total = message
                    self._statut_iid(
                        self._iid_pour(chemin), "En cours…"
                    )
                    self.progression_var.set(
                        f"{index} / {total} — {Path(chemin).name}"
                    )
                elif genre == "resultat":
                    _, chemin, resultat = message
                    self._enregistrer_resultat(chemin, resultat)
                elif genre == "fin":
                    termine = True
        except queue.Empty:
            pass
        if termine:
            self._terminer_lot()
        else:
            self._planifier_lecture()

    def _iid_pour(self, chemin: str | Path) -> str | None:
        try:
            cle = str(Path(chemin).resolve())
        except OSError:  # pragma: no cover
            cle = str(chemin)
        return self._iids.get(cle)

    def _enregistrer_resultat(
        self, chemin: Path, resultat: "gp.ResultatExecution"
    ) -> None:
        try:
            cle = str(Path(chemin).resolve())
        except OSError:  # pragma: no cover
            cle = str(chemin)
        self._resultats[cle] = resultat
        libelle = self._libelle_resultat(resultat)
        self._statut_iid(self._iid_pour(chemin), libelle)
        self._journal += f"=== {Path(chemin).name} — {libelle} ===\n"
        if resultat.rapport:
            self._journal += resultat.rapport
        if resultat.erreur:
            self._journal += f"\nERREUR : {resultat.erreur}"
        self._journal += "\n\n"
        if resultat.pdf is not None:
            self._dernier_pdf = resultat.pdf
        if resultat.sortie is not None:
            self._derniere_sortie = resultat.sortie
        self.barre_progression.step(1)
        self._maj_boutons_ouverture()
        selection = self.tableau.selection()
        if selection and self._iid_pour(chemin) == selection[0]:
            self._afficher_rapport_selection()
        elif not selection:
            self._afficher_texte(self._journal)

    def _terminer_lot(self) -> None:
        self._en_cours = False
        self._thread = None
        self._restaurer_gc()
        self.bouton_lancer.configure(state="normal")
        self.bouton_arreter.configure(state="disabled")
        total = len(self._fichiers_lot)
        traites = sum(
            1
            for chemin in self._fichiers_lot
            if self._resultat_pour_iid(self._iid_pour(chemin)) is not None
        )
        if self._arret:
            self.progression_var.set(f"Arrêté — {traites} / {total} traité(s)")
        else:
            self.progression_var.set(f"{traites} / {total} terminé(s)")
        self._maj_barre_etat()
        self._maj_boutons_ouverture()
        self._afficher_texte(self._journal or "Aucune partition traitée.")

    # -- PDF / dossier ------------------------------------------------------

    def _choix_resultat_selection(self) -> "gp.ResultatExecution | None":
        selection = self.tableau.selection()
        return self._resultat_pour_iid(selection[0] if selection else None)

    def ouvrir_pdf(self) -> None:
        resultat = self._choix_resultat_selection()
        chemin = None
        if resultat is not None and resultat.pdf is not None:
            chemin = resultat.pdf
        elif self._dernier_pdf is not None:
            chemin = self._dernier_pdf
        if chemin is None:
            messagebox.showinfo(
                "Lilycore",
                "Aucun PDF disponible : lancez une génération avec "
                "« Compiler en PDF » cochée.",
            )
            return
        self._ouvrir_ou_signaler(chemin, "PDF")

    def ouvrir_dossier(self) -> None:
        resultat = self._choix_resultat_selection()
        chemin = None
        if resultat is not None:
            chemin = resultat.pdf or resultat.sortie
        if chemin is None:
            chemin = self._dernier_pdf or self._derniere_sortie
        if chemin is None and self._fichiers_lot:
            chemin = self._fichiers_lot[0]
        if chemin is None:
            messagebox.showinfo("Lilycore", "Aucun dossier à ouvrir.")
            return
        dossier = Path(chemin).parent
        self._ouvrir_ou_signaler(dossier, "dossier")

    # -- Glisser-déposer / état / fermeture ---------------------------------

    def _sur_depot(self, chemins: list[str]) -> None:
        if not chemins:
            return
        self.ajouter_sources(chemins)

    def _maj_barre_etat(self) -> None:
        if self._binaire_lilypond is not None:
            etat_lily = f"LilyPond {self._binaire_lilypond.version_texte}"
        else:
            etat_lily = "LilyPond 2.26.0 introuvable (compilation impossible)"
        if self._gestionnaire_drop is not None and self._gestionnaire_drop.actif:
            etat_drop = "glisser-déposer : actif"
        elif sys.platform != "win32" and not self._module_dnd_charge:
            etat_drop = (
                "glisser-déposer : indisponible hors Windows sans "
                "tkinterdnd2 (boutons et sélecteur intégré actifs)"
            )
        else:
            etat_drop = (
                "glisser-déposer : indisponible (boutons et sélecteur "
                "intégré actifs)"
            )
        self.statut_var.set(f"{etat_lily}   ·   {etat_drop}")

    def _restaurer_gc(self, collecter: bool = True) -> None:
        """Réactive la collecte suspendue, toujours sur le thread Tk."""

        if not self._gc_actif:
            return
        self._gc_actif = False
        gc.enable()
        if collecter:
            gc.collect()

    def _sur_destroy(self, event: object) -> None:
        if getattr(event, "widget", None) is not self.root:
            return
        self._ferme = True
        if self._after_id is not None:
            try:
                self.root.after_cancel(self._after_id)
            except Exception:  # pragma: no cover - interpréteur détruit
                pass
            self._after_id = None
        # Pas de collecte pendant la destruction de la fenêtre : on réactive
        # seulement (le thread de travail en cours garde la fenêtre vivante).
        self._restaurer_gc(collecter=False)
        if self._gestionnaire_drop is not None:
            self._gestionnaire_drop.desactiver()


# ---------------------------------------------------------------------------
# Point d'entrée
# ---------------------------------------------------------------------------


def _signaler_erreur_fatale(exc: BaseException) -> None:
    """Affiche une boîte de dialogue si Tk est utilisable, sinon se taît."""

    try:
        if tk is None or messagebox is None:  # pragma: no cover
            return
        racine = tk.Tk()
        racine.withdraw()
        messagebox.showerror(
            "Lilycore",
            "Erreur fatale au démarrage :\n"
            f"{type(exc).__name__} : {exc}",
        )
        racine.destroy()
    except Exception:  # pragma: no cover - aucune interface disponible
        pass


def main(argv: Sequence[str] | None = None) -> int:
    """Lance l'interface ; ``argv`` = chemins initiaux (``sys.argv[1:]``)."""

    activer_dpi()
    if tk is None:  # pragma: no cover
        print("ERREUR : tkinter est indisponible.", file=sys.stderr)
        return 2
    try:
        module_dnd = (
            None if sys.platform == "win32" else charger_module_dnd()
        )
        root = creer_racine(module_dnd)
        root.protocol("WM_DELETE_WINDOW", root.destroy)
        FenetreLilycore(
            root,
            chemins_initiaux=list(argv or []),
            module_dnd=module_dnd,
        )
        root.mainloop()
        return 0
    except SystemExit:
        raise
    except BaseException as exc:  # pragma: no cover - garde-fou ultime
        # Reprend la protection du lanceur ``.pyw`` supprimé : sous
        # ``pythonw.exe`` aucune console n'est visible, une boîte de dialogue
        # évite un échec silencieux.
        _signaler_erreur_fatale(exc)
        return 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
