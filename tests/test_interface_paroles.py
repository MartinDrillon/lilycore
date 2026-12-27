"""Tests de l'interface graphique de génération de paroles (@lilypond).

Exécution : ``pytest lilypond/tests/test_interface_paroles.py``

Les tests de fenêtre utilisent des fenêtres Tk cachées (``withdraw()``) et un
exécuteur factice : LilyPond n'est jamais lancé. Chaque fenêtre reçoit
``binaire_lilypond=None`` (ou un ``gp.BinaireLilyPond`` factice) afin de ne
jamais sonder les installations de la machine.
"""

from __future__ import annotations

import ctypes
import os
import sys
import time
from pathlib import Path

import pytest

RACINE_LILY = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(RACINE_LILY))

import generer_paroles as gp  # noqa: E402
import interface_paroles as ip  # noqa: E402


def _ecrire_partition(chemin: Path) -> Path:
    chemin.parent.mkdir(parents=True, exist_ok=True)
    chemin.write_text("\\version \"2.24.4\"\n", encoding="utf-8")
    return chemin


def _dossier_partitions(tmp_path: Path, noms: list[str]) -> Path:
    dossier = tmp_path / "partitions"
    dossier.mkdir(parents=True, exist_ok=True)
    for nom in noms:
        _ecrire_partition(dossier / nom)
    return dossier


def _allouer_hdrop(chemins: list[str]) -> int:
    """Alloue un vrai bloc ``DROPFILES`` UTF-16 (libéré par ``DragFinish``)."""

    from ctypes import wintypes

    class DROPFILES(ctypes.Structure):
        _fields_ = [
            ("pFiles", wintypes.DWORD),
            ("pt", wintypes.POINT),
            ("fNC", wintypes.BOOL),
            ("fWide", wintypes.BOOL),
        ]

    kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
    kernel32.GlobalAlloc.argtypes = [wintypes.UINT, ctypes.c_size_t]
    kernel32.GlobalAlloc.restype = wintypes.HGLOBAL
    kernel32.GlobalLock.argtypes = [wintypes.HGLOBAL]
    kernel32.GlobalLock.restype = wintypes.LPVOID
    kernel32.GlobalUnlock.argtypes = [wintypes.HGLOBAL]
    kernel32.GlobalUnlock.restype = wintypes.BOOL

    donnees = ("\0".join(chemins) + "\0\0").encode("utf-16-le")
    taille_entete = ctypes.sizeof(DROPFILES)
    handle = kernel32.GlobalAlloc(0x0042, taille_entete + len(donnees))
    assert handle, "GlobalAlloc a échoué"
    pointeur = kernel32.GlobalLock(handle)
    assert pointeur
    entete = DROPFILES(
        pFiles=taille_entete,
        pt=wintypes.POINT(0, 0),
        fNC=False,
        fWide=True,
    )
    ctypes.memmove(pointeur, ctypes.byref(entete), taille_entete)
    ctypes.memmove(pointeur + taille_entete, donnees, len(donnees))
    kernel32.GlobalUnlock(handle)
    return int(handle)


def _poster_message(hwnd: int, message: int, wparam: int = 0, lparam: int = 0) -> None:
    from ctypes import wintypes

    user32 = ctypes.WinDLL("user32", use_last_error=True)
    user32.PostMessageW.argtypes = [
        wintypes.HWND,
        wintypes.UINT,
        wintypes.WPARAM,
        wintypes.LPARAM,
    ]
    user32.PostMessageW.restype = wintypes.BOOL
    assert user32.PostMessageW(hwnd, message, wparam, lparam)


class FauxExecuteur:
    """Exécuteur factice (``traiter_fichier``) pour les tests GUI."""

    def __init__(
        self, code: int = 0, erreur: str | None = None, delai: float = 0.0
    ) -> None:
        self.appels: list[tuple[Path, dict]] = []
        self.code = code
        self.erreur = erreur
        self.delai = delai

    def __call__(self, source, **options) -> "gp.ResultatExecution":
        chemin = Path(source)
        self.appels.append((chemin, dict(options)))
        if self.delai:
            time.sleep(self.delai)
        return gp.ResultatExecution(
            source=chemin,
            sortie=chemin.with_name(chemin.stem + "-lilycore.ly"),
            pdf=None,
            code=self.code,
            rapport=(
                f"Rapport pour {chemin.name}" if self.code != 2 else ""
            ),
            erreur=self.erreur,
        )


def _attendre_fin(fenetre: "ip.FenetreLilycore", racine, limite: float = 10.0) -> None:
    echeance = time.monotonic() + limite
    while fenetre._en_cours and time.monotonic() < echeance:
        racine.update()
        time.sleep(0.02)
    racine.update()
    assert not fenetre._en_cours, "le lot ne s'est pas terminé à temps"


@pytest.fixture()
def racine_tk():
    if ip.tk is None:  # pragma: no cover - tkinter toujours présent sous Windows
        pytest.skip("tkinter indisponible")
    try:
        root = _creer_racine()
    except Exception as exc:  # pas d'affichage graphique (headless)
        pytest.skip(f"affichage Tk indisponible : {exc}")
    try:
        yield root
    finally:
        try:
            root.destroy()
        except Exception:  # pragma: no cover
            pass


def _creer_racine():
    """Crée une (nouvelle) racine Tk cachée.

    La création peut échouer transitoirement sur certaines machines Windows
    (lecture de ``init.tcl``/``ttk`` sous antivirus) : une courte reprise évite
    un faux échec sans masquer une erreur réelle et persistante.
    """

    derniere: Exception | None = None
    for _ in range(6):
        try:
            root = ip.tk.Tk()
            root.withdraw()
            root.update_idletasks()
            return root
        except ip.tk.TclError as exc:  # pragma: no cover - aléa machine
            derniere = exc
            time.sleep(0.1)
    assert derniere is not None
    raise derniere


# ---------------------------------------------------------------------------
# Glisser-déposer : lecture HDROP (faux shell32)
# ---------------------------------------------------------------------------


class FauxShell32:
    """Faux ``shell32`` enregistrant les appels ``DragQueryFileW``/``DragFinish``."""

    def __init__(
        self, chemins: list[str], echouer_index: int | None = None
    ) -> None:
        self.chemins = chemins
        self.echouer_index = echouer_index
        self.requetes: list[tuple[int, int, bool, int]] = []
        self.finishes = 0

    def DragQueryFileW(self, hdrop, index, tampon, taille):
        self.requetes.append((hdrop, index, tampon is None, taille))
        if index == 0xFFFFFFFF:
            return len(self.chemins)
        if tampon is None:
            if index == self.echouer_index:
                raise OSError("lecture HDROP impossible")
            return len(self.chemins[index])
        tampon.value = self.chemins[index]
        return len(self.chemins[index])

    def DragFinish(self, hdrop):
        self.finishes += 1


def test_extraire_chemins_hdrop_unicode_multi() -> None:
    chemins = [
        "C:\\Dossier accentué\\partition.ly",
        "D:\\détours\\bépo-éàü.ly",
    ]
    faux = FauxShell32(chemins)
    assert ip.extraire_chemins_hdrop(42, faux) == chemins
    assert faux.finishes == 1

    assert faux.requetes[0] == (42, 0xFFFFFFFF, True, 0)
    longueurs = [r for r in faux.requetes[1:] if r[2]]
    tampons = [r for r in faux.requetes[1:] if not r[2]]
    assert [r[1] for r in longueurs] == [0, 1]
    assert all(r[3] == 0 for r in longueurs)
    assert [r[1] for r in tampons] == [0, 1]
    assert all(r[3] == len(chemins[r[1]]) + 1 for r in tampons)


def test_extraire_chemins_hdrop_dragfinish_meme_sur_erreur() -> None:
    faux = FauxShell32(["a.ly"], echouer_index=0)
    with pytest.raises(OSError):
        ip.extraire_chemins_hdrop(7, faux)
    assert faux.finishes == 1


@pytest.mark.skipif(sys.platform != "win32", reason="API Win32 seulement")
def test_gestionnaire_drop_activation_et_demontage(racine_tk) -> None:
    gestionnaire = ip.GestionnaireDropWin32(racine_tk, lambda _chemins: None)
    assert gestionnaire.actif, gestionnaire.erreur
    assert gestionnaire.hwnd

    user32 = ctypes.WinDLL("user32")
    style = user32.GetWindowLongW(
        ctypes.c_void_p(gestionnaire.hwnd), ip.GWL_EXSTYLE
    )
    assert style & ip.WS_EX_ACCEPTFILES

    gestionnaire.desactiver()
    assert not gestionnaire.actif
    gestionnaire.desactiver()  # idempotent, aucun crash
    assert not gestionnaire.actif


def test_gestionnaire_drop_hors_windows_degrade(monkeypatch) -> None:
    monkeypatch.setattr(ip.sys, "platform", "linux")
    racine = object()
    gestionnaire = ip.GestionnaireDropWin32(racine, lambda _c: None)  # type: ignore[arg-type]
    assert not gestionnaire.actif
    gestionnaire.desactiver()  # sans effet, sans exception


# ---------------------------------------------------------------------------
# Fenêtre : sources, options, tableau
# ---------------------------------------------------------------------------


def test_fenetre_chemins_initiaux_et_recap(racine_tk, tmp_path: Path) -> None:
    dossier = _dossier_partitions(tmp_path, ["a.ly", "b.ly"])
    _ecrire_partition(dossier / "a-lilycore.ly")

    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[dossier],
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
    )
    racine_tk.update_idletasks()

    assert fenetre.sources == [dossier]
    assert len(fenetre.tableau.get_children()) == 2
    recap = fenetre.recap_var.get()
    assert "2 partition(s) retenue(s)" in recap
    assert "1 ignoré(s)" in recap
    assert "a-lilycore.ly" in recap


def test_fenetre_ajout_manuel_guillemets(racine_tk, tmp_path: Path) -> None:
    fichier = _ecrire_partition(tmp_path / "seule.ly")
    fenetre = ip.FenetreLilycore(
        racine_tk, executer_fichier=FauxExecuteur(), binaire_lilypond=None
    )
    fenetre.chemin_var.set(f'  "{fichier}"  ')
    fenetre.ajouter_saisie()
    racine_tk.update_idletasks()

    assert fenetre.sources == [fichier]
    assert fenetre.chemin_var.get() == ""
    assert len(fenetre.tableau.get_children()) == 1


def test_fenetre_sur_depot_ajoute_sources(racine_tk, tmp_path: Path) -> None:
    fichier = _ecrire_partition(tmp_path / "depot.ly")
    fenetre = ip.FenetreLilycore(
        racine_tk, executer_fichier=FauxExecuteur(), binaire_lilypond=None
    )
    fenetre._sur_depot([str(fichier)])
    racine_tk.update_idletasks()

    assert fenetre.sources == [fichier]
    assert len(fenetre.tableau.get_children()) == 1


def test_fenetre_recursif_met_a_jour_la_liste(
    racine_tk, tmp_path: Path
) -> None:
    dossier = _dossier_partitions(tmp_path, ["a.ly"])
    _ecrire_partition(dossier / "sous" / "b.ly")

    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[dossier],
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
    )
    assert len(fenetre.tableau.get_children()) == 1

    fenetre.recursif.set(True)
    racine_tk.update_idletasks()
    assert len(fenetre.tableau.get_children()) == 2

    fenetre.recursif.set(False)
    racine_tk.update_idletasks()
    assert len(fenetre.tableau.get_children()) == 1


def test_fenetre_retirer_et_vider(racine_tk, tmp_path: Path) -> None:
    dossier = _dossier_partitions(tmp_path, ["a.ly", "b.ly"])
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[dossier],
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
    )
    enfants = fenetre.tableau.get_children()
    fenetre.tableau.selection_set(enfants[0])
    fenetre.retirer_selection()
    racine_tk.update_idletasks()
    assert len(fenetre.tableau.get_children()) == 1

    fenetre.vider()
    racine_tk.update_idletasks()
    assert fenetre.sources == []
    assert fenetre.tableau.get_children() == ()


# ---------------------------------------------------------------------------
# Fenêtre : exécution asynchrone
# ---------------------------------------------------------------------------


def test_fenetre_execution_succes(racine_tk, tmp_path: Path) -> None:
    fichier = _ecrire_partition(tmp_path / "a.ly")
    faux = FauxExecuteur()
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[fichier],
        executer_fichier=faux,
        binaire_lilypond=None,
    )
    fenetre.compiler_var.set(False)
    fenetre.ornements_var.set(False)
    fenetre.agrements_var.set(True)
    fenetre.cache_var.set(False)

    fenetre.lancer()
    _attendre_fin(fenetre, racine_tk)

    assert len(faux.appels) == 1
    _, options = faux.appels[0]
    assert options["compiler"] is False
    assert options["ornements"] is False
    assert options["agrements"] is True
    assert options["use_cache"] is False
    assert options["rythme"] is True
    assert options["symboles_clef"] is True

    iid = fenetre._iid_pour(fichier)
    assert fenetre.tableau.item(iid, "values")[2] == "OK"
    assert "Rapport pour a.ly" in fenetre.rapport.get("1.0", "end")
    assert "terminé(s)" in fenetre.progression_var.get()


def test_fenetre_execution_erreur(racine_tk, tmp_path: Path) -> None:
    fichier = _ecrire_partition(tmp_path / "a.ly")
    faux = FauxExecuteur(code=2, erreur="panne simulée")
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[fichier],
        executer_fichier=faux,
        binaire_lilypond=None,
    )
    fenetre.lancer()
    _attendre_fin(fenetre, racine_tk)

    iid = fenetre._iid_pour(fichier)
    assert fenetre.tableau.item(iid, "values")[2] == "Erreur"
    assert "panne simulée" in fenetre.rapport.get("1.0", "end")


def test_fenetre_arret_demande_entre_deux_fichiers(
    racine_tk, tmp_path: Path
) -> None:
    dossier = _dossier_partitions(
        tmp_path, ["a.ly", "b.ly", "c.ly"]
    )
    faux = FauxExecuteur(delai=0.25)
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[dossier],
        executer_fichier=faux,
        binaire_lilypond=None,
    )
    fenetre.lancer()

    echeance = time.monotonic() + 5
    while not faux.appels and time.monotonic() < echeance:
        racine_tk.update()
        time.sleep(0.01)
    assert faux.appels, "le premier fichier n'a jamais démarré"

    fenetre.arreter()
    _attendre_fin(fenetre, racine_tk)
    assert len(faux.appels) < 3
    assert "Arrêté" in fenetre.progression_var.get()


def test_fenetre_selection_affiche_le_bon_rapport(
    racine_tk, tmp_path: Path
) -> None:
    dossier = _dossier_partitions(tmp_path, ["a.ly", "b.ly"])
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[dossier],
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
    )
    fenetre.lancer()
    _attendre_fin(fenetre, racine_tk)

    iid_b = fenetre._iid_pour(dossier / "b.ly")
    fenetre.tableau.selection_set(iid_b)
    fenetre._sur_selection()
    texte = fenetre.rapport.get("1.0", "end")
    assert "Rapport pour b.ly" in texte
    assert "Rapport pour a.ly" not in texte


def test_fenetre_destruction_pendant_lot(tmp_path: Path) -> None:
    if ip.tk is None:  # pragma: no cover
        pytest.skip("tkinter indisponible")
    dossier = _dossier_partitions(tmp_path, ["a.ly", "b.ly", "c.ly"])
    racine = _creer_racine()
    fenetre = ip.FenetreLilycore(
        racine,
        chemins_initiaux=[dossier],
        executer_fichier=FauxExecuteur(delai=0.1),
        binaire_lilypond=None,
    )
    fenetre.lancer()
    racine.update()
    racine.destroy()
    if fenetre._thread is not None:
        fenetre._thread.join(timeout=5)

    assert fenetre._ferme
    assert fenetre._after_id is None


def test_fenetre_option_regles_par_defaut(racine_tk) -> None:
    fenetre = ip.FenetreLilycore(
        racine_tk, executer_fichier=FauxExecuteur(), binaire_lilypond=None
    )
    assert fenetre.regles_var.get() == str(gp.REGLE_PAR_DEFAUT)
    assert Path(fenetre.regles_var.get()).exists()
    assert fenetre.inverser_armure_var.get() is True
    assert fenetre.rythme_var.get() is True
    assert fenetre.symboles_clef_var.get() is True
    assert not hasattr(fenetre, "liaisons_var")
    assert "LilyPond" in fenetre.statut_var.get()


def _textes_widgets(widget) -> list[str]:
    textes: list[str] = []
    try:
        texte = widget.cget("text")
    except Exception:
        texte = ""
    if texte:
        textes.append(str(texte))
    for enfant in widget.winfo_children():
        textes.extend(_textes_widgets(enfant))
    return textes


def test_fenetre_libelle_option_rythme(racine_tk) -> None:
    fenetre = ip.FenetreLilycore(
        racine_tk, executer_fichier=FauxExecuteur(), binaire_lilypond=None
    )
    textes = _textes_widgets(racine_tk)
    assert "Indications rythmiques (pistes et barres)" in textes
    assert "Symboles de clef colorés (autre clef en exposant)" in textes
    assert "Liaisons de tenue (crochets)" not in textes


def test_fenetre_symboles_clef_option_transmise(
    racine_tk, tmp_path: Path
) -> None:
    fichier = _ecrire_partition(tmp_path / "a.ly")
    faux = FauxExecuteur()
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[fichier],
        executer_fichier=faux,
        binaire_lilypond=None,
    )
    assert fenetre.symboles_clef_var.get() is True

    fenetre.lancer()
    _attendre_fin(fenetre, racine_tk)
    assert faux.appels
    _, options = faux.appels[-1]
    assert options["symboles_clef"] is True

    fenetre.symboles_clef_var.set(False)
    fenetre.lancer()
    _attendre_fin(fenetre, racine_tk)
    assert len(faux.appels) == 2
    _, options = faux.appels[-1]
    assert options["symboles_clef"] is False


def test_fenetre_inverser_armure_option_transmise(
    racine_tk, tmp_path: Path
) -> None:
    fichier = _ecrire_partition(tmp_path / "a.ly")
    faux = FauxExecuteur()
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[fichier],
        executer_fichier=faux,
        binaire_lilypond=None,
    )
    assert fenetre.inverser_armure_var.get() is True

    fenetre.lancer()
    _attendre_fin(fenetre, racine_tk)
    assert faux.appels
    _, options = faux.appels[-1]
    assert options["inverser_armure"] is True

    fenetre.inverser_armure_var.set(False)
    fenetre.lancer()
    _attendre_fin(fenetre, racine_tk)
    assert len(faux.appels) == 2
    _, options = faux.appels[-1]
    assert options["inverser_armure"] is False


def test_fenetre_rythme_option_transmise(
    racine_tk, tmp_path: Path
) -> None:
    fichier = _ecrire_partition(tmp_path / "a.ly")
    faux = FauxExecuteur()
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[fichier],
        executer_fichier=faux,
        binaire_lilypond=None,
    )
    assert fenetre.rythme_var.get() is True

    fenetre.lancer()
    _attendre_fin(fenetre, racine_tk)
    assert faux.appels
    _, options = faux.appels[-1]
    assert options["rythme"] is True
    assert "liaisons" not in options

    fenetre.rythme_var.set(False)
    fenetre.lancer()
    _attendre_fin(fenetre, racine_tk)
    assert len(faux.appels) == 2
    _, options = faux.appels[-1]
    assert options["rythme"] is False


# ---------------------------------------------------------------------------
# Non-régression : retrait / ré-ajout, vider, ajout pendant un lot
# ---------------------------------------------------------------------------


def test_fenetre_reajout_apres_retrait_fichier_direct(
    racine_tk, tmp_path: Path
) -> None:
    fichier = _ecrire_partition(tmp_path / "a.ly")
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[fichier],
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
    )
    assert len(fenetre.tableau.get_children()) == 1

    fenetre.tableau.selection_set(fenetre.tableau.get_children()[0])
    fenetre.retirer_selection()
    racine_tk.update_idletasks()
    assert len(fenetre.tableau.get_children()) == 0

    # Ré-ajout du même fichier : l'exclusion doit être levée avant le test de
    # doublon, sinon la partition reste bloquée hors de la table.
    assert fenetre.ajouter_sources([fichier]) == 1
    racine_tk.update_idletasks()
    assert len(fenetre.tableau.get_children()) == 1


def test_fenetre_reajout_apres_retrait_partition_de_dossier(
    racine_tk, tmp_path: Path
) -> None:
    dossier = _dossier_partitions(tmp_path, ["a.ly"])
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[dossier],
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
    )
    fenetre.tableau.selection_set(fenetre.tableau.get_children()[0])
    fenetre.retirer_selection()
    racine_tk.update_idletasks()
    assert len(fenetre.tableau.get_children()) == 0

    # Ré-intégration explicite du fichier (provenant du dossier) : la ligne
    # revient même si le dossier source est toujours connu.
    assert fenetre.ajouter_sources([dossier / "a.ly"]) == 1
    racine_tk.update_idletasks()
    assert len(fenetre.tableau.get_children()) == 1


def test_fenetre_vider_reinitialise_etat_ouverture(
    racine_tk, tmp_path: Path
) -> None:
    fichier = _ecrire_partition(tmp_path / "a.ly")
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[fichier],
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
    )
    assert str(fenetre.bouton_pdf["state"]) == "disabled"
    assert str(fenetre.bouton_dossier["state"]) == "disabled"

    fenetre._dernier_pdf = tmp_path / "a-lilycore.pdf"
    fenetre._derniere_sortie = tmp_path / "a-lilycore.ly"
    fenetre._maj_boutons_ouverture()
    assert str(fenetre.bouton_pdf["state"]) == "normal"
    assert str(fenetre.bouton_dossier["state"]) == "normal"

    fenetre.vider()
    assert fenetre._dernier_pdf is None
    assert fenetre._derniere_sortie is None
    assert str(fenetre.bouton_pdf["state"]) == "disabled"
    assert str(fenetre.bouton_dossier["state"]) == "disabled"


def test_fenetre_ajout_bloque_pendant_lot(
    racine_tk, tmp_path: Path
) -> None:
    dossier = _dossier_partitions(tmp_path, ["a.ly"])
    faux = FauxExecuteur(delai=0.25)
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[dossier],
        executer_fichier=faux,
        binaire_lilypond=None,
    )
    fenetre.lancer()

    echeance = time.monotonic() + 5
    while not faux.appels and time.monotonic() < echeance:
        racine_tk.update()
        time.sleep(0.01)
    assert faux.appels, "le premier fichier n'a jamais démarré"

    nouveau = _ecrire_partition(tmp_path / "nouveau.ly")
    assert fenetre.ajouter_sources([nouveau]) == 0
    assert nouveau not in fenetre.sources
    assert "ajout ignoré" in fenetre.statut_var.get()

    fenetre.arreter()
    _attendre_fin(fenetre, racine_tk)
    assert len(fenetre.sources) == 1
    assert "ajout ignoré" not in fenetre.statut_var.get()


# ---------------------------------------------------------------------------
# Lanceur unique .bat (plus de .pyw)
# ---------------------------------------------------------------------------


def test_lanceur_unique_bat_sans_pyw() -> None:
    assert not (RACINE_LILY / "lilycore_gui.pyw").exists()
    contenu = (RACINE_LILY / "lilycore_gui.bat").read_text(
        encoding="utf-8", errors="replace"
    )
    assert "interface_paroles.py" in contenu
    assert "lilycore_gui.pyw" not in contenu
    assert "pythonw" in contenu


def test_lanceur_linux_sh() -> None:
    lanceur = RACINE_LILY / "lilycore_gui.sh"
    assert lanceur.exists()
    assert os.access(lanceur, os.X_OK), "lilycore_gui.sh doit être exécutable"
    assert (RACINE_LILY / "interface_paroles.py").exists()
    contenu = lanceur.read_text(encoding="utf-8", errors="replace")
    assert contenu.startswith("#!/usr/bin/env bash")
    assert "interface_paroles.py" in contenu
    assert '"$@"' in contenu
    assert "python3" in contenu
    assert "tkinter" in contenu
    assert "BASH_SOURCE[0]" in contenu


# ---------------------------------------------------------------------------
# LilyPond 2.26.0 unique : statut, absence de sélecteur, options d'exécution
# ---------------------------------------------------------------------------


def _binaire_lilypond(chemin: Path) -> "gp.BinaireLilyPond":
    return gp.BinaireLilyPond(
        lilypond=chemin,
        convert_ly=("convert-ly",),
        version=(2, 26, 0),
        version_texte="2.26.0",
    )


def test_fenetre_sans_selecteur_multi_versions(racine_tk) -> None:
    fenetre = ip.FenetreLilycore(
        racine_tk, executer_fichier=FauxExecuteur(), binaire_lilypond=None
    )
    assert not hasattr(fenetre, "lilypond_combo")
    assert not hasattr(fenetre, "lilypond_var")


def test_fenetre_barre_etat_binaire_2_26(racine_tk, tmp_path: Path) -> None:
    fenetre = ip.FenetreLilycore(
        racine_tk,
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=_binaire_lilypond(tmp_path / "lilypond.exe"),
    )
    statut = fenetre.statut_var.get()
    assert "LilyPond 2.26.0" in statut
    assert "introuvable" not in statut


def test_fenetre_barre_etat_binaire_introuvable(racine_tk) -> None:
    fenetre = ip.FenetreLilycore(
        racine_tk, executer_fichier=FauxExecuteur(), binaire_lilypond=None
    )
    assert "LilyPond 2.26.0 introuvable" in fenetre.statut_var.get()


def test_fenetre_execution_sans_lilypond_path(racine_tk, tmp_path: Path) -> None:
    fichier = _ecrire_partition(tmp_path / "seule.ly")
    faux = FauxExecuteur()
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[fichier],
        executer_fichier=faux,
        binaire_lilypond=None,
    )
    fenetre.lancer()
    _attendre_fin(fenetre, racine_tk)

    assert len(faux.appels) == 1
    _, options = faux.appels[0]
    assert "lilypond_path" not in options
    assert set(options) == {
        "regles_path",
        "compiler",
        "use_cache",
        "agrements",
        "ornements",
        "inverser_armure",
        "rythme",
        "symboles_clef",
    }


# ---------------------------------------------------------------------------
# Non-régression critique : vrai glisser-déposer Win32 pendant mainloop()
# ---------------------------------------------------------------------------


@pytest.mark.skipif(sys.platform != "win32", reason="API Win32 seulement")
def test_glisser_deposer_reel_pendant_mainloop(tmp_path: Path) -> None:
    une = _ecrire_partition(tmp_path / "une.ly")
    deux = _ecrire_partition(tmp_path / "deux.ly")
    dossier = _dossier_partitions(tmp_path, ["trois.ly", "quatre.ly"])

    racine = _creer_racine()
    fenetre = ip.FenetreLilycore(
        racine,
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
    )
    racine.update()
    gestionnaire = fenetre._gestionnaire_drop
    if gestionnaire is None or not gestionnaire.actif:
        racine.destroy()
        pytest.skip("sous-classe Win32 indisponible sur cette machine")
    hwnd = gestionnaire.hwnd

    def deposer(chemins: list[str]) -> None:
        _poster_message(hwnd, ip.WM_DROPFILES, _allouer_hdrop(chemins))

    instantane: dict[str, set[str]] = {}

    def capturer_table() -> None:
        instantane["table"] = {
            fenetre.tableau.item(iid, "values")[0]
            for iid in fenetre.tableau.get_children()
        }

    # Plusieurs dépôts réels pendant que la boucle Tk tourne, puis
    # redimensionnement et fermeture par WM_CLOSE.
    racine.after(50, lambda: deposer([str(une)]))
    racine.after(150, lambda: deposer([str(deux)]))
    racine.after(250, lambda: deposer([str(dossier)]))
    racine.after(400, lambda: racine.geometry("880x600"))
    racine.after(550, capturer_table)
    racine.after(700, lambda: _poster_message(hwnd, 0x0010))  # WM_CLOSE
    racine.after(4000, racine.destroy)  # filet de sécurité
    racine.mainloop()

    noms_sources = {chemin.name for chemin in fenetre.sources}
    assert {"une.ly", "deux.ly"} <= noms_sources
    assert dossier in fenetre.sources
    assert {"une.ly", "deux.ly", "trois.ly", "quatre.ly"} <= instantane["table"]


# ---------------------------------------------------------------------------
# Sélecteur intégré : logique pure de navigation/listage
# ---------------------------------------------------------------------------


def test_normaliser_chemin_saisi_guillemets_accents_et_relatif(tmp_path: Path) -> None:
    dossier = tmp_path / "Dossier accentué" / "sous dossier"
    dossier.mkdir(parents=True)
    assert ip.normaliser_chemin_saisi("") is None
    assert ip.normaliser_chemin_saisi("   ") is None
    saisi = f'  "{dossier}"  '
    assert ip.normaliser_chemin_saisi(saisi) == dossier
    relatif = ip.normaliser_chemin_saisi("sous dossier", tmp_path / "Dossier accentué")
    assert relatif == dossier
    assert ip.normaliser_chemin_saisi(".", dossier) == dossier
    assert ip.normaliser_chemin_saisi("~") == Path(os.path.expanduser("~"))

    assert ip.dossier_initial(tmp_path) == tmp_path
    assert ip.dossier_initial(tmp_path / "disparu") == Path.cwd()
    assert ip.dossier_initial(None) == Path.cwd()


def test_lister_contenu_dossier_filtre_tri_et_tous_fichiers(tmp_path: Path) -> None:
    dossier = tmp_path / "Partitions été"
    dossier.mkdir()
    (dossier / "Zeta").mkdir()
    (dossier / "alpha").mkdir()
    _ecrire_partition(dossier / "bépo.ly")
    _ecrire_partition(dossier / "Autre.LY")
    (dossier / "notes.txt").write_text("x", encoding="utf-8")

    filtre = ip.lister_contenu_dossier(dossier)
    assert filtre.erreur is None
    assert [p.name for p in filtre.dossiers] == ["alpha", "Zeta"]
    assert [p.name for p in filtre.fichiers] == ["Autre.LY", "bépo.ly"]

    tous = ip.lister_contenu_dossier(dossier, tous_fichiers=True)
    assert [p.name for p in tous.fichiers] == ["Autre.LY", "bépo.ly", "notes.txt"]


def test_lister_contenu_dossier_chemins_invalides_sans_exception(
    tmp_path: Path,
) -> None:
    absent = ip.lister_contenu_dossier(tmp_path / "disparu")
    assert absent.dossiers == () and absent.fichiers == ()
    assert absent.erreur and "introuvable" in absent.erreur

    fichier = tmp_path / "fichier.txt"
    fichier.write_text("x", encoding="utf-8")
    pas_dossier = ip.lister_contenu_dossier(fichier)
    assert pas_dossier.erreur and "pas un dossier" in pas_dossier.erreur


def test_lister_contenu_dossier_ignore_entrees_illisibles(monkeypatch, tmp_path: Path) -> None:
    class FausseEntree:
        def __init__(self, name: str, genre: str, erreur: OSError | None = None) -> None:
            self.name = name
            self.genre = genre
            self.erreur = erreur

        def is_dir(self) -> bool:
            if self.erreur is not None:
                raise self.erreur
            return self.genre == "dossier"

        def is_file(self) -> bool:
            if self.erreur is not None:
                raise self.erreur
            return self.genre == "fichier"

    class FauxScandir:
        def __init__(self, entrees) -> None:
            self.entrees = entrees

        def __enter__(self):
            return iter(self.entrees)

        def __exit__(self, *_args) -> bool:
            return False

    monkeypatch.setattr(
        ip.os,
        "scandir",
        lambda _base: FauxScandir(
            [
                FausseEntree("illisible", "dossier", PermissionError("refus")),
                FausseEntree("bon", "dossier"),
                FausseEntree("ok.ly", "fichier"),
            ]
        ),
    )
    contenu = ip.lister_contenu_dossier(tmp_path)
    assert contenu.erreur is None
    assert [p.name for p in contenu.dossiers] == ["bon"]
    assert [p.name for p in contenu.fichiers] == ["ok.ly"]


def test_lister_contenu_dossier_permission_refusee(monkeypatch, tmp_path: Path) -> None:
    def refuser(_base):
        raise PermissionError("accès refusé")

    monkeypatch.setattr(ip.os, "scandir", refuser)
    contenu = ip.lister_contenu_dossier(tmp_path)
    assert contenu.dossiers == () and contenu.fichiers == ()
    assert contenu.erreur and "illisible" in contenu.erreur


# ---------------------------------------------------------------------------
# Glisser-déposer TkinterDnD optionnel : détection et découpage injectables
# ---------------------------------------------------------------------------


def test_charger_module_dnd_injectable(monkeypatch) -> None:
    assert ip.charger_module_dnd(lambda: None) is None

    factice = object()
    assert ip.charger_module_dnd(lambda: factice) is factice

    def absent():
        raise ImportError("tkinterdnd2 absent")

    assert ip.charger_module_dnd(absent) is None
    monkeypatch.setattr(ip, "importer_tkinterdnd2", lambda: factice)
    assert ip.charger_module_dnd() is factice


class _FausseZoneDnD:
    def __init__(self) -> None:
        self.types: list[object] = []
        self.liens: dict[str, object] = {}
        self.desinscriptions = 0
        self.deliages: list[tuple[str, object]] = []

    def drop_target_register(self, type_dnd) -> None:
        self.types.append(type_dnd)

    def dnd_bind(self, sequence, callback):
        self.liens[sequence] = callback
        return "cb1"

    def drop_target_unregister(self) -> None:
        self.desinscriptions += 1

    def dnd_unbind(self, sequence, identifiant) -> None:
        self.deliages.append((sequence, identifiant))


class _FausseRacineDnD(_FausseZoneDnD):
    def __init__(self, elements: list[str]) -> None:
        super().__init__()
        self._elements = elements
        self.tk = type(
            "FauxTK",
            (),
            {"splitlist": lambda _self, _data: list(self._elements)},
        )()


class _FauxModuleDnD:
    DND_FILES = "DND_Files"


def test_gestionnaire_dnd_tkinterdnd2_decoupe_et_relaie() -> None:
    recus: list[list[str]] = []
    zone = _FausseZoneDnD()
    racine = _FausseRacineDnD(["/tmp/mon dossier/a b.ly", "/tmp/c.ly"])
    gestionnaire = ip.GestionnaireDropTkinterDnD(
        racine, lambda chemins: recus.append(chemins), _FauxModuleDnD, zone=zone
    )
    assert gestionnaire.actif, gestionnaire.erreur
    assert zone.types == ["DND_Files"]
    callback = zone.liens["<<Drop>>"]
    event = type(
        "Event", (), {"data": "{/tmp/mon dossier/a b.ly} /tmp/c.ly", "action": "copy"}
    )()
    assert callback(event) == "copy"  # type: ignore[operator]
    assert recus == [["/tmp/mon dossier/a b.ly", "/tmp/c.ly"]]

    gestionnaire.desactiver()
    assert not gestionnaire.actif
    assert zone.desinscriptions == 1
    assert zone.deliages == [("<<Drop>>", "cb1")]
    gestionnaire.desactiver()  # idempotent
    assert zone.desinscriptions == 1


def test_gestionnaire_dnd_tkinterdnd2_sans_module_ou_racine_incompatible() -> None:
    gestionnaire = ip.GestionnaireDropTkinterDnD(object(), lambda _c: None, None)
    assert not gestionnaire.actif
    gestionnaire.desactiver()

    incompatible = ip.GestionnaireDropTkinterDnD(
        object(), lambda _c: None, _FauxModuleDnD
    )
    assert not incompatible.actif
    assert incompatible.erreur
    incompatible.desactiver()


def test_fenetre_barre_etat_dnd_absent_message_libellé(racine_tk, monkeypatch) -> None:
    monkeypatch.setattr(ip.sys, "platform", "linux")
    fenetre = ip.FenetreLilycore(
        racine_tk,
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
        module_dnd=None,
    )
    statut = fenetre.statut_var.get()
    assert "glisser-déposer : indisponible hors Windows sans tkinterdnd2" in statut


# ---------------------------------------------------------------------------
# Sélecteur intégré Tk : navigation, filtre et mémorisation
# ---------------------------------------------------------------------------


def test_dialogue_selection_navigation_fichiers_et_dossier(
    racine_tk, tmp_path: Path
) -> None:
    dossier = tmp_path / "Partitions accentuées"
    sous = dossier / "sous dossier"
    sous.mkdir(parents=True)
    f1 = _ecrire_partition(dossier / "a.ly")
    f2 = _ecrire_partition(dossier / "b.ly")
    txt = dossier / "notes.txt"
    txt.write_text("x", encoding="utf-8")

    dlg = ip.DialogueSelection(
        racine_tk, mode=ip.DialogueSelection.MODE_FICHIERS, dossier_depart=dossier
    )
    try:
        dlg.fenetre.withdraw()
        noms = {
            dlg.tableau.item(iid, "values")[0]
            for iid in dlg.tableau.get_children()
        }
        assert noms == {"sous dossier", "a.ly", "b.ly"}

        dlg.tous_fichiers.set(True)
        dlg._rafraichir()
        noms = {
            dlg.tableau.item(iid, "values")[0]
            for iid in dlg.tableau.get_children()
        }
        assert "notes.txt" in noms
        dlg.tous_fichiers.set(False)
        dlg._rafraichir()

        dlg.chemin_var.set(f'  "{sous}"  ')
        dlg._sur_aller()
        assert dlg.dossier_courant == sous
        dlg._remonter()
        assert dlg.dossier_courant == dossier

        dlg.chemin_var.set(str(dossier / "disparu"))
        dlg._sur_aller()
        assert dlg.dossier_courant == dossier
        assert "introuvable" in dlg.message_var.get()

        dlg._aller_courant()
        assert dlg.dossier_courant == Path.cwd()
        dlg._aller_accueil()
        assert dlg.dossier_courant == Path.home()

        assert dlg._naviguer(dossier)
        iids_fichiers = [
            iid
            for iid, chemin in dlg._elements.items()
            if chemin in (f1, f2)
        ]
        dlg.tableau.selection_set(iids_fichiers)
        dlg._valider()
        assert set(dlg.resultat or []) == {f1, f2}
    finally:
        try:
            dlg.fenetre.destroy()
        except Exception:
            pass

    dlg_dossier = ip.DialogueSelection(
        racine_tk, mode=ip.DialogueSelection.MODE_DOSSIER, dossier_depart=dossier
    )
    try:
        dlg_dossier.fenetre.withdraw()
        noms = {
            dlg_dossier.tableau.item(iid, "values")[0]
            for iid in dlg_dossier.tableau.get_children()
        }
        assert noms == {"sous dossier"}
        iid_sous = next(
            iid for iid, chemin in dlg_dossier._elements.items() if chemin == sous
        )
        dlg_dossier.tableau.selection_set(iid_sous)
        dlg_dossier._valider()
        assert dlg_dossier.resultat == [sous]
    finally:
        try:
            dlg_dossier.fenetre.destroy()
        except Exception:
            pass

    dlg_courant = ip.DialogueSelection(
        racine_tk, mode=ip.DialogueSelection.MODE_DOSSIER, dossier_depart=dossier
    )
    try:
        dlg_courant.fenetre.withdraw()
        dlg_courant._valider()
        assert dlg_courant.resultat == [dossier]
    finally:
        try:
            dlg_courant.fenetre.destroy()
        except Exception:
            pass


def test_fenetre_memorise_dernier_dossier_selectionne(
    racine_tk, tmp_path: Path, monkeypatch
) -> None:
    dossier = _dossier_partitions(tmp_path, ["a.ly"])
    sous = dossier / "sous"
    sous.mkdir()
    fichiers = [dossier / "a.ly"]
    appels: list[tuple[str, Path]] = []

    class FauxDialogue:
        def __init__(self, _parent, mode, dossier_depart) -> None:
            self.mode = mode
            appels.append((mode, dossier_depart))

        def afficher(self):
            if self.mode == "fichiers":
                return fichiers
            return [sous]

    monkeypatch.setattr(ip, "DialogueSelection", FauxDialogue)
    fenetre = ip.FenetreLilycore(
        racine_tk,
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
        module_dnd=None,
    )
    fenetre.ajouter_fichiers()
    assert appels[-1][0] == "fichiers"
    assert fenetre._dernier_dossier_selection == dossier
    fenetre.ajouter_fichiers()
    assert appels[-1][1] == dossier

    fenetre.ajouter_dossier()
    assert appels[-1][0] == "dossier"
    assert appels[-1][1] == dossier
    assert fenetre._dernier_dossier_selection == sous
    fenetre.ajouter_dossier()
    assert appels[-1][1] == sous


# ---------------------------------------------------------------------------
# Journal : conservation de la position de lecture
# ---------------------------------------------------------------------------


def _long_texte(prefixe: str, debut: int, fin: int) -> str:
    return "\n".join(f"{prefixe} {i:03d}" for i in range(debut, fin))


def _ligne_haut(rapport) -> int:
    return int(str(rapport.index("@0,0")).split(".")[0])


def test_journal_conserve_position_quand_utilisateur_est_remonte(racine_tk) -> None:
    fenetre = ip.FenetreLilycore(
        racine_tk,
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
        module_dnd=None,
    )
    fenetre._afficher_texte(_long_texte("ligne", 1, 201))
    racine_tk.update()
    fenetre.rapport.yview("40.0")
    racine_tk.update()
    assert fenetre.rapport.yview()[1] < 0.999
    ligne_avant = _ligne_haut(fenetre.rapport)
    assert ligne_avant > 1

    fenetre._afficher_texte(_long_texte("ligne", 1, 321))
    racine_tk.update()
    assert _ligne_haut(fenetre.rapport) == ligne_avant
    assert fenetre.rapport.yview()[1] < 0.999


def test_journal_reste_en_bas_quand_utilisateur_est_en_bas(racine_tk) -> None:
    fenetre = ip.FenetreLilycore(
        racine_tk,
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
        module_dnd=None,
    )
    fenetre._afficher_texte(_long_texte("ligne", 1, 201))
    racine_tk.update()
    fenetre.rapport.yview_moveto(1.0)
    racine_tk.update()
    assert fenetre.rapport.yview()[1] >= 0.999

    fenetre._afficher_texte(_long_texte("ligne", 1, 321))
    racine_tk.update()
    assert fenetre.rapport.yview()[1] >= 0.999
    assert "ligne 320" in fenetre.rapport.get("1.0", "end")


def test_rapport_selection_conserve_position_remontee(
    racine_tk, tmp_path: Path
) -> None:
    fichier = _ecrire_partition(tmp_path / "a.ly")
    fenetre = ip.FenetreLilycore(
        racine_tk,
        chemins_initiaux=[fichier],
        executer_fichier=FauxExecuteur(),
        binaire_lilypond=None,
        module_dnd=None,
    )
    iid = fenetre._iid_pour(fichier)
    cle = str(fichier.resolve())
    fenetre._resultats[cle] = gp.ResultatExecution(
        source=fichier,
        sortie=None,
        pdf=None,
        code=0,
        rapport=_long_texte("rapport", 1, 201),
        erreur=None,
    )
    fenetre.tableau.selection_set(iid)
    fenetre._afficher_rapport_selection()
    racine_tk.update()
    fenetre.rapport.yview("30.0")
    racine_tk.update()
    ligne_avant = _ligne_haut(fenetre.rapport)
    assert ligne_avant > 1
    assert fenetre.rapport.yview()[1] < 0.999

    fenetre._resultats[cle] = gp.ResultatExecution(
        source=fichier,
        sortie=None,
        pdf=None,
        code=0,
        rapport=_long_texte("rapport", 1, 321),
        erreur=None,
    )
    fenetre._afficher_rapport_selection()
    racine_tk.update()
    assert _ligne_haut(fenetre.rapport) == ligne_avant
    assert fenetre.rapport.yview()[1] < 0.999
