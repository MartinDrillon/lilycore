#!/usr/bin/env python3
"""Génération de paroles ``\\lyricmode`` à partir d'une partition LilyPond.

Architecture (séparation stricte) :
  1. chargement des règles maison (``regles.txt``) ;
  2. extraction des événements via le mini-extracteur Scheme
     ``extract_events.ly`` (LilyPond) + analyse (attaques, silences, liaisons) ;
  3. rendu : une fonction unique ``formater_groupe`` transforme les hauteurs
     d'un instant d'attaque en texte LilyPond (symbole simple ou markup pour un
     ornement avec suite en exposant bas) ;
  4. rapport bavard, génération d'un unique ``<nom>-lilycore.ly`` (partition
     d'origine intacte + bloc ``parolesAuto`` injecté) et compilation PDF en
     une commande.

Python 3.13, bibliothèque standard uniquement.
"""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unicodedata
from bisect import bisect_right
from collections import defaultdict
from dataclasses import dataclass, field, replace
from fractions import Fraction
from math import ceil
from pathlib import Path
from typing import Iterable, Sequence

try:
    import annotations_paroles as ap
except ImportError:  # pragma: no cover - import en sous-paquet
    from . import annotations_paroles as ap  # type: ignore[no-redef]

AnnotationColonne = ap.AnnotationColonne
BarreRythme = ap.BarreRythme
ElementRythme = ap.ElementRythme
ItemGroupe = ap.ItemGroupe
MARQUEUR_ANNOTATIONS_DEBUT = ap.MARQUEUR_ANNOTATIONS_DEBUT
MARQUEUR_ANNOTATIONS_FIN = ap.MARQUEUR_ANNOTATIONS_FIN
OptionsAnnotations = ap.OptionsAnnotations
ResultatRythme = ap.ResultatRythme
SilenceRythme = ap.SilenceRythme
calculer_rythme = ap.calculer_rythme
formater_attaque_rythme = ap.formater_attaque_rythme
formater_silence_rythme = ap.formater_silence_rythme

# ---------------------------------------------------------------------------
# Constantes
# ---------------------------------------------------------------------------

NOMS_BASES = ["do", "ré", "mi", "fa", "sol", "la", "si"]
# Variante sans accents utilisée pour lire les clés de regles.txt.
BASES_NORM = ["do", "re", "mi", "fa", "sol", "la", "si"]
# Demi-tons des noms de base (do, ré, mi, fa, sol, la, si).
DEMI_TONS_BASES = [0, 2, 4, 5, 7, 9, 11]
# Noms LilyPond (hollandais) des sept degrés.
NOMS_LILYPOND = ["c", "d", "e", "f", "g", "a", "b"]
DURÉES_STANDARD = [1, 2, 4, 8, 16, 32, 64, 128]
NOM_PAR_DEFAUT = "parolesAuto"
REGLE_PAR_DEFAUT = Path(__file__).resolve().with_name("regles.txt")
EXTRACTEUR = Path(__file__).resolve().with_name("extract_events.ly")
# En-tête commenté des blocs générés (absorbé à la réexécution : idempotence).
ENTETE_GENERE = (
    "% Généré automatiquement par lilypond/generer_paroles.py.",
    "% Ne pas éditer à la main : modifier regles.txt puis relancer le script.",
)
# Ordre canonique des altérations pour l'inversion selon l'armure.
ORDRE_DIESES = (3, 0, 4, 1, 5, 2, 6)
ORDRE_BEMOLS = (6, 2, 5, 1, 4, 0, 3)

# ---------------------------------------------------------------------------
# Structures de données
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class RegleOrnement:
    """Règle d'ornement baroque (décalages diatoniques relatifs à la note).

    ``principal`` remplace le symbole de la note ornée ; ``suite`` (facultative)
    est rendue en petit exposant bas après le principal.
    """

    nom: str
    principal: int
    suite: tuple[int, ...] = ()


@dataclass
class Regles:
    """Contenu du fichier de règles (hauteurs + présentation)."""

    symboles: dict[int, str] = field(default_factory=dict)
    noms: dict[int, str] = field(default_factory=dict)
    entrees: list[tuple[int, str]] = field(default_factory=list)
    # Règles spécifiques à une clef (``"fa"``/``"sol"``), prioritaires sur les
    # règles génériques ci-dessus pour les notes de cette clef.
    symboles_clef: dict[str, dict[int, str]] = field(default_factory=dict)
    noms_clef: dict[str, dict[int, str]] = field(default_factory=dict)
    entrees_clef: list[tuple[str, int, str]] = field(default_factory=list)
    groupe_debut: str = "("
    groupe_fin: str = ")"
    ordre_groupe: str = "grave_aigu"
    repli: str = "?{note}"
    silence: str = "⏚"
    collisions: list[tuple[str, list[int]]] = field(default_factory=list)
    doublons_hauteurs: list[str] = field(default_factory=list)
    # Ornements baroques extensibles : ``ornement.<nom> = principal | suite``.
    ornements: dict[str, RegleOrnement] = field(default_factory=dict)


@dataclass
class Note:
    """Une tête de note extraite de LilyPond."""

    moment: Fraction
    grace: Fraction
    bar_num: int
    measure_pos: Fraction
    voice: str
    staff: str
    octave: int
    notename: int
    alteration: Fraction
    midi: int
    duree: Fraction
    tied: bool
    ordre: int = 0
    son_duree: Fraction = Fraction(0)
    # Vrai si cette note attaquée est prolongée par au moins une liaison Tie (~).
    est_liee_depart: bool = False
    # Noms d'articulation reçus pour cette note (ex. ``("prall",)``).
    ornements: tuple[str, ...] = ()
    # Armure active au moment de la note (degré -> altération en tons).
    key_alts: dict[int, Fraction] = field(default_factory=dict)
    # Clef active de la portée, normalisée ``"fa"``/``"sol"`` (``""`` sinon).
    clef: str = ""
    # Index ordinal de la portée Staff dans le \score (0 = portée la plus
    # haute syntaxiquement) ; ``None`` pour les anciens TSV sans 16e colonne.
    staff_index: int | None = None
    # Bande verticale de rendu ``"fa"``/``"sol"`` calculée par portée dans un
    # score multi-portées (``""`` = repli sur ``clef``).
    bande: str = ""

    @property
    def debut(self) -> Fraction:
        return self.moment

    @property
    def fin_sonnante(self) -> Fraction:
        return self.moment + self.son_duree


@dataclass
class Barre:
    moment: Fraction
    numero: int
    longueur: Fraction
    signature: str
    tsig_num: int = 4
    tsig_den: int = 4


@dataclass
class Attaque:
    moment: Fraction
    notes: list[Note]


@dataclass
class Extraction:
    version: str
    end: Fraction
    barres: list[Barre]
    notes: list[Note]
    attaques: list[Attaque]
    cache_utilise: bool = False
    avertissements: list[str] = field(default_factory=list)
    migration: ResultatMigration | None = None
    # Un fichier multi-``\score`` expose ici chaque mouvement isolé ; un
    # fichier mono-``\score`` garde ``scores`` vide (aucune référence
    # circulaire, ``scores`` ne contient jamais l'instance racine).
    scores: list[Extraction] = field(default_factory=list)

    @property
    def moments_barres(self) -> list[Fraction]:
        return [b.moment for b in self.barres]

    @property
    def extractions_scores(self) -> list[Extraction]:
        """Mouvements extraits (``[self]`` en mono-``\\score``)."""

        return list(self.scores) if self.scores else [self]


@dataclass
class Evenement:
    debut: Fraction
    fin: Fraction
    texte: str
    est_attaque: bool
    parole: str | None = None
    notes_attaque: list[Note] = field(default_factory=list)
    items_groupe: list[ItemGroupe] = field(default_factory=list)
    annotations: AnnotationColonne = field(default_factory=AnnotationColonne)
    couches_annotations: tuple[str, ...] = ()
    barres_debut: list[BarreRythme] = field(default_factory=list)
    silences: list[SilenceRythme] = field(default_factory=list)
    pistes_max: int = 0


@dataclass
class Compilation:
    ok: bool
    sortie: str = ""
    barcheck: bool = False
    glyphe_manquant: bool = False
    pdf: Path | None = None
    code_retour: int = 0


@dataclass
class ResultatExecution:
    """Résultat complet d'un traitement de partition (sans effet de bord texte).

    ``code`` suit la convention CLI : ``0`` succès, ``1`` compilation en échec,
    ``2`` erreur (entrée invalide, règles illisibles, ``lilypond`` absent…).
    """

    source: Path
    sortie: Path | None
    pdf: Path | None
    code: int
    rapport: str
    erreur: str | None = None
    compilation: Compilation | None = None


@dataclass
class CollectePartitions:
    """Résultat d'une collecte d'entrées (fichiers, dossiers) pour le mode lot."""

    fichiers: list[Path] = field(default_factory=list)
    ignores: list[tuple[Path, str]] = field(default_factory=list)
    erreurs: list[tuple[str, str]] = field(default_factory=list)


@dataclass(frozen=True)
class BinaireLilyPond:
    """Unique installation LilyPond 2.26.0+ retenue (Guile 3.0).

    ``convert_ly`` est la commande complète (Python embarqué + ``convert-ly.py``
    ou binaire natif) utilisée pour migrer les partitions anciennes.
    """

    lilypond: Path
    convert_ly: tuple[str, ...]
    version: tuple[int, ...]
    version_texte: str


@dataclass
class ResultatMigration:
    """Résultat de la migration ``convert-ly`` vers LilyPond 2.26.0."""

    texte: str
    version_origine: str | None
    version_cible: str
    convertie: bool
    version_estimee: str | None = None
    partielle: bool = False
    fichiers_convertis: list[str] = field(default_factory=list)
    non_convertis: list[str] = field(default_factory=list)
    avertissements: list[str] = field(default_factory=list)


# ---------------------------------------------------------------------------
# 0. Résolution unique de LilyPond 2.26.0+ et migration ``convert-ly``
# ---------------------------------------------------------------------------

VERSION_LILYPOND_MIN = (2, 26)
_SUBPROCESS_FLAGS = getattr(subprocess, "CREATE_NO_WINDOW", 0)
_RE_VERSION = re.compile(r"(\d+\.\d+(?:\.\d+)*)")
# Cache mémoire du binaire unique (réinitialisable pour les tests).
_CACHE_LILYPOND: BinaireLilyPond | None = None
# Cache mémoire des sondages ``--version`` : clé = (chemin résolu, mtime).
_CACHE_SONDAGE: dict[tuple[str, float], BinaireLilyPond | None] = {}


def parser_version_lilypond(texte: str) -> tuple[int, ...] | None:
    """Extrait ``X.Y.Z`` (ou ``X.Y``) d'une sortie ``lilypond --version``."""

    if not texte:
        return None
    correspondance = re.search(
        r"LilyPond\s+(\d+\.\d+(?:\.\d+)*)", texte, re.IGNORECASE
    )
    if correspondance is None:
        correspondance = _RE_VERSION.search(texte)
    if correspondance is None:
        return None
    return tuple(int(partie) for partie in correspondance.group(1).split("."))


def lire_version_partition(source: str | Path) -> tuple[int, ...] | None:
    """Lit ``\\version "X.Y.Z"`` dans une partition (lignes ``%`` ignorées)."""

    try:
        texte = Path(source).read_text(encoding="utf-8", errors="replace")
    except (OSError, ValueError):
        return None
    motif = re.compile(r'\\version\s*"(\d+(?:\.\d+)*)"')
    for ligne in texte.splitlines():
        if ligne.lstrip().startswith("%"):
            continue
        correspondance = motif.search(ligne)
        if correspondance is not None:
            return tuple(
                int(partie) for partie in correspondance.group(1).split(".")
            )
    return None


def _cle_chemin(chemin: str | Path) -> str:
    """Clé de dédoublonnage d'un chemin (résolu, insensible à la casse)."""

    try:
        return str(Path(chemin).resolve()).lower()
    except (OSError, ValueError):  # pragma: no cover - chemin inaccessible
        return str(chemin).lower()


def resoudre_convert_ly(lilypond_exe: str | Path) -> tuple[str, ...]:
    """Commande ``convert-ly`` associée à un ``lilypond`` 2.26.0+.

    Priorité au script Python embarqué (avec le ``python.exe`` du même dossier),
    puis aux lanceurs natifs, puis au ``convert-ly`` du ``PATH``.
    """

    lilypond_exe = Path(lilypond_exe)
    bin_dir = lilypond_exe.parent
    script = bin_dir / "convert-ly.py"
    if script.is_file():
        python: Path | None = None
        for nom in ("python.exe", "python3.exe", "python3", "python"):
            candidat = bin_dir / nom
            if candidat.is_file():
                python = candidat
                break
        if python is None:
            python = Path(sys.executable)
        return (str(python), str(script))
    for nom in ("convert-ly.exe", "convert-ly.bat", "convert-ly.cmd", "convert-ly"):
        candidat = bin_dir / nom
        if candidat.is_file():
            return (str(candidat),)
    trouve = shutil.which("convert-ly")
    if trouve:
        return (trouve,)
    raise RuntimeError(
        "convert-ly introuvable à côté de "
        f"{lilypond_exe} (ni convert-ly.py, ni lanceur natif, ni PATH) : "
        "migration des partitions anciennes impossible"
    )


def _sonder_binaire(chemin: str | Path) -> BinaireLilyPond | None:
    """Sonde ``lilypond --version`` et sa commande ``convert-ly`` (cache)."""

    try:
        candidat = Path(chemin).expanduser()
        if not candidat.is_file():
            return None
        resolu = candidat.resolve()
        mtime = resolu.stat().st_mtime
    except (OSError, ValueError):
        return None

    cle = (str(resolu).lower(), mtime)
    if cle in _CACHE_SONDAGE:
        return _CACHE_SONDAGE[cle]

    resultat: BinaireLilyPond | None = None
    try:
        processus = subprocess.run(
            [str(resolu), "--version"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=5,
            creationflags=_SUBPROCESS_FLAGS,
        )
        sortie = (processus.stdout or "") + (processus.stderr or "")
        version = parser_version_lilypond(sortie)
        if version is not None:
            correspondance = re.search(
                r"LilyPond\s+(\d+\.\d+(?:\.\d+)*)",
                sortie,
                re.IGNORECASE,
            ) or _RE_VERSION.search(sortie)
            version_texte = (
                correspondance.group(1) if correspondance is not None else ""
            )
            try:
                convert_ly = resoudre_convert_ly(resolu)
            except RuntimeError:
                convert_ly = ()
            if convert_ly:
                resultat = BinaireLilyPond(
                    lilypond=resolu,
                    convert_ly=convert_ly,
                    version=version,
                    version_texte=version_texte,
                )
    except (OSError, subprocess.SubprocessError, ValueError):
        resultat = None

    _CACHE_SONDAGE[cle] = resultat
    return resultat


def _chemin_depuis_lilypond_bin(valeur: str) -> Path | None:
    """Résout ``LILYPOND_BIN`` (fichier, dossier ou ``bin/``)."""

    texte = nettoyer_entree(valeur)
    if not texte:
        return None
    candidat = Path(texte).expanduser()
    if candidat.is_file():
        return candidat
    if candidat.is_dir():
        for relatif in ("lilypond.exe", "lilypond", "bin/lilypond.exe", "bin/lilypond"):
            fichier = candidat / relatif
            if fichier.is_file():
                return fichier
    trouve = shutil.which(texte)
    return Path(trouve) if trouve else None


def reinitialiser_cache_lilypond() -> None:
    """Vide le cache de résolution (tests, changement d'environnement)."""

    global _CACHE_LILYPOND
    _CACHE_LILYPOND = None
    _CACHE_SONDAGE.clear()


def resoudre_lilypond(*, ignorer_cache: bool = False) -> BinaireLilyPond:
    """Résout l'unique installation LilyPond 2.26.0+ utilisable.

    Ordre : ``LILYPOND_BIN`` (strict), ``PATH`` (2.26.0+ seulement), puis
    sous Linux ``~/tools/lilypond-*/bin/lilypond`` (version réelle sondée,
    la plus récente ``>= 2.26`` retenue), puis registre Frescobaldi et
    emplacements Windows standards. Une version ``PATH`` trop ancienne
    (2.24.4) est ignorée au profit des replis, puis signalée si aucune
    installation récente n'existe.
    """

    global _CACHE_LILYPOND
    if not ignorer_cache and _CACHE_LILYPOND is not None:
        return _CACHE_LILYPOND

    trop_anciennes: list[str] = []

    valeur_env = os.environ.get("LILYPOND_BIN")
    if valeur_env:
        chemin = _chemin_depuis_lilypond_bin(valeur_env)
        if chemin is None:
            raise RuntimeError(
                f"LILYPOND_BIN introuvable : {valeur_env!r} "
                "(attendu un lilypond[.exe], un dossier ou un dossier bin/)"
            )
        binaire = _sonder_binaire(chemin)
        if binaire is None:
            raise RuntimeError(
                "LILYPOND_BIN inutilisable (échec de « --version » ou "
                f"convert-ly introuvable) : {chemin}"
            )
        if binaire.version < VERSION_LILYPOND_MIN:
            raise RuntimeError(
                "LILYPOND_BIN pointe une version trop ancienne "
                f"({binaire.version_texte}) : LilyPond "
                f"{VERSION_LILYPOND_MIN[0]}.{VERSION_LILYPOND_MIN[1]}.0+ requis"
            )
        _CACHE_LILYPOND = binaire
        return binaire

    chemin_path = shutil.which("lilypond")
    if chemin_path:
        binaire = _sonder_binaire(chemin_path)
        if binaire is not None:
            if binaire.version >= VERSION_LILYPOND_MIN:
                _CACHE_LILYPOND = binaire
                return binaire
            trop_anciennes.append(f"{binaire.version_texte} ({chemin_path})")

    candidats: list[Path] = []
    candidats.extend(_chemins_tools_linux())
    candidats.extend(_chemins_registre_frescobaldi())
    candidats.extend(_chemins_standards_windows())
    valides: list[BinaireLilyPond] = []
    vus: set[str] = set()
    for candidat in candidats:
        cle = _cle_chemin(candidat)
        if cle in vus:
            continue
        vus.add(cle)
        binaire = _sonder_binaire(candidat)
        if binaire is None:
            continue
        if binaire.version >= VERSION_LILYPOND_MIN:
            valides.append(binaire)
        else:
            trop_anciennes.append(f"{binaire.version_texte} ({candidat})")

    if valides:
        retenu = max(valides, key=lambda b: b.version)
        _CACHE_LILYPOND = retenu
        return retenu

    detail = ""
    if trop_anciennes:
        detail = " ; versions trop anciennes trouvées : " + ", ".join(
            dict.fromkeys(trop_anciennes)
        )
    raise RuntimeError(
        "LilyPond "
        f"{VERSION_LILYPOND_MIN[0]}.{VERSION_LILYPOND_MIN[1]}.0 ou supérieur "
        "introuvable (PATH, ~/tools/lilypond-* sous Linux, registre "
        "Frescobaldi, dossiers standards Windows)"
        + detail
        + " : installez LilyPond 2.26.0+, ajoutez-le au PATH ou définissez "
        "la variable d'environnement LILYPOND_BIN"
    )


# ---------------------------------------------------------------------------
# 0b. Migration automatique ``convert-ly`` (copie de travail uniquement)
# ---------------------------------------------------------------------------

_RE_INCLUDE = re.compile(r'\\include[ \t]+"([^"\n]+)"')


def _lire_texte_ly(chemin: str | Path) -> str:
    """Lit un ``.ly``/``.ily`` en ``utf-8-sig`` (BOM retiré), repli ``latin-1``."""

    donnees = Path(chemin).read_bytes()
    try:
        return donnees.decode("utf-8-sig")
    except UnicodeDecodeError:
        return donnees.decode("latin-1")


def _tuple_version(version: str | tuple[int, ...] | None) -> tuple[int, ...] | None:
    if version is None:
        return None
    if isinstance(version, tuple):
        return version
    try:
        return tuple(int(partie) for partie in str(version).split("."))
    except ValueError:
        return None


def _version_texte(version: tuple[int, ...] | None) -> str:
    return ".".join(str(partie) for partie in version) if version else ""


def _version_pour_convert_ly(version: str | tuple[int, ...]) -> str:
    """Normalise une version pour ``--from`` (mineur impair -> patch 0)."""

    parties = list(_tuple_version(version) or ())
    if len(parties) == 2 and parties[1] % 2 == 1:
        parties.append(0)
    return ".".join(str(partie) for partie in parties)


def _version_dans_texte(texte: str) -> str | None:
    """Valeur de ``\\version`` réellement en code (hors commentaires/chaînes)."""

    masque = _masque_code(texte)
    for correspondance in re.finditer(
        r'\\version\s*"(\d+(?:\.\d+)*)"', texte
    ):
        if masque[correspondance.start()]:
            return correspondance.group(1)
    return None


def _motif_code_present(motif: str, texte: str, masque: list[bool]) -> bool:
    """Vrai si ``motif`` apparaît en code (début de correspondance non masqué)."""

    for correspondance in re.finditer(motif, texte):
        if masque[correspondance.start()]:
            return True
    return False


_MOTIFS_PRE_218 = (
    r"tempoWholesPerMinute\s*=\s*#\(ly:make-moment\b",
    r"\\(?:override|revert|tweak|overrideProperty)\b[^\n%]*#'",
    r"\(ly:make-moment\s+\d+\s+\d+\s*\)",
    r"\\times\s+\d+/\d+",
    r'\\bar\s*"(?:\|:|:\||:\|:|\|\|:)"',
    r"\\markuplines\b",
)
_MOTIFS_PRE_226 = (
    r"\\(?:compress|expand)FullBarRests\b",
    r"\\fermataMarkup\b",
    r"\\partcombine\w*\b",
    r"\\autochange\b",
    r"\b(?:defaultBarType|automaticBars|barAlways|keySignature|"
    r"timeSignatureFraction|ly:duration-length|ly:context-now|"
    r"set-global-fonts|make-pango-font-tree)\b",
    r"\\compoundMeter\b",
    r"\\roman\b",
    r"(?:tempoWholesPerMinute|measureLength|baseMoment|"
    r"tupletSpannerDuration|voltaSpannerDuration)\s*=\s*"
    r"(?:#\(ly:make-moment|\\musicLength)",
)
_RE_RELATIVE_NU = re.compile(r"\\relative\s*(?:\{|<<|<)")


def _estimer_version_sans_entete(texte: str) -> str | None:
    """Estime prudemment la version d'un fichier sans ``\\version``.

    Un seul cas renvoie ``2.14.0`` (motif pré-2.18 sans ``\\relative`` nu, dont
    la règle 2.17.15 insérerait un ``c'`` destructeur). Les autres motifs
    renvoient ``2.18.0`` ; un extrait moderne non reconnu renvoie ``None`` pour
    ne jamais appliquer de règle destructive par défaut.
    """

    masque = _masque_code(texte)
    relative_nu = _motif_code_present(_RE_RELATIVE_NU.pattern, texte, masque)
    pre_218 = any(
        _motif_code_present(motif, texte, masque) for motif in _MOTIFS_PRE_218
    )
    pre_226 = any(
        _motif_code_present(motif, texte, masque) for motif in _MOTIFS_PRE_226
    )
    if pre_218 and not relative_nu:
        return "2.14.0"
    if pre_218 or pre_226:
        return "2.18.0"
    return None


def _normaliser_versions_convert_ly(texte: str) -> str:
    """Ajoute ``.0`` aux ``\\version`` à deux composantes de mineur impair."""

    def remplacer(correspondance: re.Match[str]) -> str:
        prefixe, majeur, mineur, fermeture = correspondance.groups()
        if int(mineur) % 2 == 1:
            return f"{prefixe}{majeur}.{mineur}.0{fermeture}"
        return correspondance.group(0)

    return re.sub(r'(\\version\s*")(\d+)\.(\d+)(")', remplacer, texte)


# Préfixe optionnel ``convert-ly`` / ``convert-ly.py`` suivi de « : » que
# certains lanceurs ajoutent devant les lignes de progression.
_PREFIXE_CONVERT_LY = r"(?:convert-ly(?:\.py)?\s*:\s*)?"
_RE_PROGRESSION_CONVERT_LY = re.compile(
    r"^\s*(?:"
    r"convert-ly(?:\.py)?\b.*\(GNU LilyPond\)"
    r"|" + _PREFIXE_CONVERT_LY + r"Processing\b.*"
    r"|" + _PREFIXE_CONVERT_LY + r"Applying conversion:.*"
    r"|" + _PREFIXE_CONVERT_LY + r"Attempting conversion from\b.*"
    r"|" + _PREFIXE_CONVERT_LY + r"There (?:was|were) \d+ errors?\.?$"
    r")"
)
_RE_LISTE_VERSIONS = re.compile(
    r"^\s*\d+\.\d+(?:\.\d+)?(?:\s*,\s*\d+\.\d+(?:\.\d+)?)*\s*,?\s*$"
)
_RE_NOT_SMART = re.compile(r"Not smart enough to convert (.+?)\.\s*$")


def _consigner(sequence: list[str], valeur: str) -> None:
    if valeur and valeur not in sequence:
        sequence.append(valeur)


def _parser_diagnostics_convert_ly(
    stderr: str,
) -> tuple[list[str], list[str], bool]:
    """Extrait les constructions non converties, les avertissements et l'état."""

    non_convertis: list[str] = []
    avertissements: list[str] = []
    partielle = False
    for brute in stderr.splitlines():
        ligne = brute.strip()
        if not ligne:
            continue
        correspondance = _RE_NOT_SMART.search(ligne)
        if correspondance is not None:
            _consigner(non_convertis, correspondance.group(1).strip())
            continue
        if (
            "Error while converting" in ligne
            or "Stopping at last successful rule" in ligne
        ):
            partielle = True
            continue
        if re.search(r"There (?:was|were) \d+ error", ligne):
            continue
        if _RE_PROGRESSION_CONVERT_LY.match(ligne):
            continue
        if _RE_LISTE_VERSIONS.match(ligne):
            continue
        _consigner(avertissements, ligne)
    return non_convertis, avertissements, partielle


def _executer_convert_ly(
    chemin_ou_texte: str | Path,
    *,
    binaire: BinaireLilyPond,
    version_from: str | tuple[int, ...] | None = None,
) -> tuple[str, list[str], list[str], bool]:
    """Applique ``convert-ly`` sur une copie temporaire (jamais la source)."""

    if isinstance(chemin_ou_texte, Path):
        original = _lire_texte_ly(chemin_ou_texte)
    else:
        original = str(chemin_ou_texte)
    normalise = _normaliser_versions_convert_ly(original)

    with tempfile.TemporaryDirectory(prefix="lilycore_convert_") as dossier:
        copie = Path(dossier) / "piece.ly"
        copie.write_text(normalise, encoding="utf-8", newline="\n")
        commande = list(binaire.convert_ly)
        if version_from:
            commande.append(
                f"--from={_version_pour_convert_ly(version_from)}"
            )
        commande.append(f"--to={binaire.version_texte}")
        commande.append(str(copie))
        env = os.environ.copy()
        env["PYTHONUTF8"] = "1"
        env["PYTHONIOENCODING"] = "utf-8"
        try:
            processus = subprocess.run(
                commande,
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                env=env,
                timeout=120,
                creationflags=_SUBPROCESS_FLAGS,
            )
        except (OSError, subprocess.SubprocessError) as exc:
            return original, [], [f"convert-ly inutilisable : {exc}"], True

    stdout = processus.stdout or ""
    non_convertis, avertissements, partielle = _parser_diagnostics_convert_ly(
        processus.stderr or ""
    )
    if processus.returncode != 0:
        if stdout.strip():
            return stdout, non_convertis, avertissements, True
        return original, non_convertis, avertissements, True
    return (stdout if stdout.strip() else original), non_convertis, avertissements, partielle


def _sans_versions(texte: str) -> str:
    """Supprime toutes les lignes ``\\version`` d'un fragment à inliner."""

    lignes = [
        ligne
        for ligne in texte.replace("\r\n", "\n").replace("\r", "\n").split("\n")
        if not re.match(r"^\s*\\version\b", ligne)
    ]
    return "\n".join(lignes)


def _corps_normalise(texte: str) -> str:
    """Comparaison de corps en ignorant les lignes ``\\version`` et les CRLF."""

    return _sans_versions(texte).strip()


def _resoudre_include(
    fichier_courant: Path, racine: Path, cible: str
) -> Path | None:
    """Chemin local d'un ``\\include`` (fichier courant puis racine)."""

    for base in (Path(fichier_courant).parent, Path(racine).parent):
        candidat = base / cible
        try:
            if candidat.is_file():
                return candidat.resolve()
        except OSError:  # pragma: no cover - chemin inaccessible
            continue
    return None


def _reecrire_includes(fragment: str, fichier_inclus: Path, racine: Path) -> str:
    """Réécrit les ``\\include`` restants en chemins résolubles depuis la racine."""

    masque = _masque_code(fragment)
    morceaux: list[str] = []
    dernier = 0
    base_racine = Path(racine).parent
    for correspondance in _RE_INCLUDE.finditer(fragment):
        if not masque[correspondance.start()]:
            continue
        cible = correspondance.group(1)
        candidat = Path(fichier_inclus).parent / cible
        try:
            if not candidat.is_file():
                continue
            resolu = candidat.resolve()
        except OSError:  # pragma: no cover - chemin inaccessible
            continue
        try:
            nouveau = resolu.relative_to(base_racine).as_posix()
        except ValueError:
            nouveau = resolu.as_posix()
        if nouveau == cible:
            continue
        morceaux.append(fragment[dernier:correspondance.start(1)])
        morceaux.append(nouveau)
        dernier = correspondance.end(1)
    morceaux.append(fragment[dernier:])
    return "".join(morceaux)


def _migrer_texte(
    chemin: Path,
    texte: str,
    *,
    binaire: BinaireLilyPond,
    version_heritee: tuple[int, ...] | None,
    racine: Path,
    pile: tuple[str, ...],
    cache: dict[tuple[str, tuple[int, ...] | None], ResultatMigration],
) -> ResultatMigration:
    """Migre un fichier et ses ``\\include`` locaux (récursif, sans cycle)."""

    cle_cache = (_cle_chemin(chemin), version_heritee)
    if cle_cache in cache:
        return cache[cle_cache]

    version_origine = _version_dans_texte(texte)
    vtuple = _tuple_version(version_origine)
    version_depart = vtuple if vtuple is not None else version_heritee

    convertie = False
    partielle = False
    non_convertis: list[str] = []
    avertissements: list[str] = []
    fichiers_convertis: list[str] = []
    texte_courant = texte

    if version_depart is not None and version_depart < VERSION_LILYPOND_MIN:
        converti, nc, av, part = _executer_convert_ly(
            texte,
            binaire=binaire,
            version_from=_version_texte(version_depart),
        )
        convertie = True
        partielle = part
        for sujet in nc:
            _consigner(non_convertis, sujet)
        for message in av:
            _consigner(avertissements, message)
        _consigner(fichiers_convertis, str(Path(chemin)))
        if converti.strip():
            texte_courant = converti

    masque = _masque_code(texte_courant)
    morceaux: list[str] = []
    dernier = 0
    for correspondance in _RE_INCLUDE.finditer(texte_courant):
        if not masque[correspondance.start()]:
            continue
        cible = correspondance.group(1)
        resolu = _resoudre_include(Path(chemin), racine, cible)
        if resolu is None:
            continue
        cle_incluse = _cle_chemin(resolu)
        if cle_incluse in pile:
            _consigner(
                avertissements,
                f"cycle d'inclusion ignoré : {cible}",
            )
            continue
        texte_inclus = _lire_texte_ly(resolu)
        sous = _migrer_texte(
            resolu,
            texte_inclus,
            binaire=binaire,
            version_heritee=(
                version_depart if version_depart is not None else version_heritee
            ),
            racine=racine,
            pile=pile + (cle_incluse,),
            cache=cache,
        )
        convertie = convertie or sous.convertie
        partielle = partielle or sous.partielle
        for sujet in sous.non_convertis:
            _consigner(non_convertis, sujet)
        for message in sous.avertissements:
            _consigner(avertissements, message)
        for fichier in sous.fichiers_convertis:
            _consigner(fichiers_convertis, fichier)

        if _corps_normalise(sous.texte) != _corps_normalise(texte_inclus):
            fragment = _reecrire_includes(
                _sans_versions(sous.texte), resolu, racine
            ).strip("\n")
            morceaux.append(texte_courant[dernier:correspondance.start()])
            morceaux.append(
                f"\n% --- Début inclusion convertie : {cible} ---\n"
                f"{fragment}\n"
                f"% --- Fin inclusion convertie : {cible} ---\n"
            )
            dernier = correspondance.end()
            _consigner(fichiers_convertis, str(resolu))
    morceaux.append(texte_courant[dernier:])
    texte_final = "".join(morceaux)

    resultat = ResultatMigration(
        texte=texte_final,
        version_origine=version_origine,
        version_cible=binaire.version_texte,
        convertie=convertie,
        partielle=partielle,
        fichiers_convertis=fichiers_convertis,
        non_convertis=non_convertis,
        avertissements=avertissements,
    )
    cache[cle_cache] = resultat
    return resultat


def migrer_partition(
    source: str | Path,
    *,
    binaire: BinaireLilyPond | None = None,
    version_defaut: str | tuple[int, ...] | None = None,
) -> ResultatMigration:
    """Prépare une partition pour LilyPond 2.26.0 sans modifier la source."""

    binaire = binaire or resoudre_lilypond()
    source = Path(source).resolve()
    if not source.is_file():
        raise FileNotFoundError(f"partition introuvable : {source}")

    texte = _lire_texte_ly(source)
    version_origine = _version_dans_texte(texte)
    vtuple = _tuple_version(version_origine)
    version_estimee: str | None = None
    if vtuple is not None:
        version_depart = vtuple
    elif version_defaut is not None:
        version_depart = _tuple_version(version_defaut)
        version_estimee = _version_texte(version_depart)
    else:
        version_estimee = _estimer_version_sans_entete(texte)
        version_depart = _tuple_version(version_estimee)

    resultat = _migrer_texte(
        source,
        texte,
        binaire=binaire,
        version_heritee=version_depart,
        racine=source,
        pile=(_cle_chemin(source),),
        cache={},
    )
    resultat.version_origine = version_origine
    resultat.version_estimee = version_estimee
    resultat.version_cible = binaire.version_texte
    return resultat


def _chemin_depuis_commande(commande: str) -> Path | None:
    """Extrait un chemin exécutable d'une valeur registre (guillemets/args)."""

    texte = nettoyer_entree(commande)
    if not texte:
        return None
    if texte.startswith('"'):
        fin = texte.find('"', 1)
        if fin > 0:
            texte = texte[1:fin]
    else:
        for separateur in (" --", " -"):
            if separateur in texte:
                texte = texte.split(separateur, 1)[0]
                break
        texte = texte.strip()
    return Path(texte) if texte else None


def _chemins_registre_frescobaldi() -> list[Path]:
    """Chemins déclarés par Frescobaldi dans le registre (lecture seule)."""

    if sys.platform != "win32":
        return []
    try:
        import winreg
    except ImportError:  # pragma: no cover - Windows sans winreg
        return []

    chemins: list[Path] = []
    emplacements = (
        r"Software\frescobaldi\frescobaldi\lilypondinfo",
        r"Software\Frescobaldi\Frescobaldi\lilypondinfo",
        r"Software\Frescobaldi\frescobaldi\lilypondinfo",
        r"Software\frescobaldi\Frescobaldi\lilypondinfo",
    )
    for emplacement in emplacements:
        try:
            cle = winreg.OpenKey(winreg.HKEY_CURRENT_USER, emplacement)
        except OSError:
            continue
        try:
            valeurs: list[str] = []
            try:
                commande, _ = winreg.QueryValueEx(cle, "command")
                if isinstance(commande, str):
                    valeurs.append(commande)
            except OSError:
                pass
            try:
                nombre = winreg.QueryInfoKey(cle)[0]
            except OSError:  # pragma: no cover - clé disparue
                nombre = 0
            for index in range(nombre):
                try:
                    nom = winreg.EnumKey(cle, index)
                    sous_cle = winreg.OpenKey(cle, nom)
                except OSError:  # pragma: no cover - accès refusé
                    continue
                try:
                    commande, _ = winreg.QueryValueEx(sous_cle, "command")
                    if isinstance(commande, str):
                        valeurs.append(commande)
                except OSError:
                    pass
                finally:
                    winreg.CloseKey(sous_cle)
            for valeur in valeurs:
                chemin = _chemin_depuis_commande(valeur)
                if chemin is not None:
                    chemins.append(chemin)
        finally:
            winreg.CloseKey(cle)
    return chemins


def _chemins_tools_linux() -> list[Path]:
    """Installations sous ``~/tools/lilypond-*/bin/lilypond`` (Linux).

    La version réelle de chaque binaire est ensuite sondée par
    ``_sonder_binaire`` : seule la plus récente ``>= 2.26`` est retenue.
    """

    if not sys.platform.startswith("linux"):
        return []
    try:
        base = Path.home() / "tools"
        if not base.is_dir():
            return []
        candidats = [
            chemin
            for chemin in base.glob("lilypond-*/bin/lilypond")
            if chemin.is_file()
        ]
    except (OSError, RuntimeError, ValueError):
        return []
    return sorted(candidats, key=lambda chemin: str(chemin).lower(), reverse=True)


def _chemins_standards_windows() -> list[Path]:
    """Installations usuelles (Frescobaldi, WinGet, Program Files), best-effort."""

    chemins: list[Path] = []
    local = os.environ.get("LOCALAPPDATA")
    if local:
        base = Path(local)
        for motif in (
            "frescobaldi/frescobaldi/lilypond-binaries/**/lilypond.exe",
            "Microsoft/WinGet/Packages/LilyPond*/**/lilypond.exe",
        ):
            try:
                chemins.extend(base.glob(motif))
            except (OSError, ValueError):  # pragma: no cover - motif invalide
                pass
    for base in (Path("C:/Program Files"), Path("C:/Program Files (x86)")):
        try:
            if base.is_dir():
                chemins.extend(base.glob("LilyPond*/**/lilypond.exe"))
        except (OSError, ValueError):  # pragma: no cover - accès refusé
            pass
    return chemins



# ---------------------------------------------------------------------------
# 1. Chargement des règles
# ---------------------------------------------------------------------------


def _sans_accents(texte: str) -> str:
    decompose = unicodedata.normalize("NFD", texte)
    return "".join(c for c in decompose if unicodedata.category(c) != "Mn")


_RE_FR = re.compile(
    r"^(do|re|mi|fa|sol|la|si)(#{1,2}|b{1,2})?\s*(-?\d+)$", re.IGNORECASE
)
# Préfixe de règle par clef : ``ClefFa <hauteur>`` / ``ClefSol <hauteur>``.
_RE_CLEF_HAUTEUR = re.compile(r"^(cleffa|clefsol)\s+(.+)$", re.IGNORECASE)
# Glyphes de clef LilyPond normalisés (sol puis fa) ; suffixe ``.g``/``.g1``/``.g2``.
_CLEFS_SOL = frozenset(
    {
        "sol",
        "clefsol",
        "clefs.g",
        "clefs.gg",
        "clefs.tenorg",
        "clefs.mensural.g",
        "clefs.petrucci.g",
    }
)
_CLEFS_FA = frozenset(
    {
        "fa",
        "cleffa",
        "clefs.f",
        "clefs.mensural.f",
        "clefs.petrucci.f",
        "clefs.hufnagel.fa",
        "clefs.medicaea.fa",
        "clefs.vaticana.fa",
    }
)
_RE_SUFFIXE_CLEF_SOL = re.compile(r"\.g(?:1|2)?$", re.IGNORECASE)
_RE_LILYPOND = re.compile(r"^([a-g])(isis|eses|is|es)?('+|,*)?$", re.IGNORECASE)
# Ornement baroque extensible : ``ornement.<nom> = <principal> | <suite>``.
_RE_ORNEMENT = re.compile(
    r"^ornement\.(?P<nom>[A-Za-z][A-Za-z0-9_]*)$", re.IGNORECASE
)
_RE_ENTIER_SIGNE = re.compile(r"^[+-]?\d+$")


def normaliser_clef_glyph(glyph: str) -> str:
    """Normalise un glyphe de clef LilyPond en ``"sol"``, ``"fa"`` ou ``""``.

    Seules les clefs de sol (``clefs.G``, ``clefs.GG``, ``clefs.tenorG``,
    variantes ``.g``/``.g1``/``.g2``…) et de fa (``clefs.F``,
    ``clefs.mensural.f``…) sont reconnues ; les clefs d'ut, percussion et
    tablature renvoient ``""``.
    """

    texte = (glyph or "").strip().lower()
    if not texte:
        return ""
    if texte in _CLEFS_SOL or _RE_SUFFIXE_CLEF_SOL.search(texte):
        return "sol"
    if texte in _CLEFS_FA:
        return "fa"
    return ""


def normaliser_hauteur(cle: str) -> int | None:
    """Convertit une clé de hauteur en demi-ton MIDI absolu (ou ``None``).

    Accepte la notation scientifique française (``do4``, ``ré#3``, ``sib2``,
    ``re`` sans accent…) et, en bonus, la notation LilyPond (``c'``, ``cis''``,
    ``bes,``, ``a,,``).
    """

    brut = cle.strip()
    if not brut:
        return None
    bas = _sans_accents(brut).lower()

    m = _RE_FR.match(bas)
    if m:
        base, alteration, octave = m.group(1), m.group(2) or "", int(m.group(3))
        demi = DEMI_TONS_BASES[BASES_NORM.index(base)]
        if alteration.startswith("#"):
            demi += len(alteration)
        elif alteration.startswith("b"):
            demi -= len(alteration)
        return 12 * (octave + 1) + demi

    m = _RE_LILYPOND.match(brut)
    if m:
        nom, alteration, octaves = m.group(1).lower(), m.group(2) or "", m.group(3) or ""
        demi = DEMI_TONS_BASES[NOMS_LILYPOND.index(nom)]
        if alteration == "is":
            demi += 1
        elif alteration == "isis":
            demi += 2
        elif alteration == "es":
            demi -= 1
        elif alteration == "eses":
            demi -= 2
        # c' = do4 = MIDI 60 ; c'' monte d'une octave, c, descend d'une octave.
        return 60 + demi + 12 * (octaves.count("'") - octaves.count(",") - 1)

    return None


def _entier_ornement(
    texte: str, chemin: Path, numero: int, cle: str
) -> int:
    """Lit un décalage diatonique entier signé (``0``, ``+1``, ``-2``…)."""

    brut = texte.strip()
    if not _RE_ENTIER_SIGNE.match(brut):
        raise ValueError(
            f"{chemin}:{numero}: {cle} : décalage diatonique illisible "
            f"{brut!r} (attendu un entier signé, ex. +1)"
        )
    return int(brut)


def _parser_regle_ornement(
    nom: str, valeur: str, chemin: Path, numero: int
) -> RegleOrnement | None:
    """Parse ``<principal> | <suite>`` ; ``None`` si l'ornement est désactivé."""

    if not valeur.strip():
        return None
    principal_texte, barre, suite_texte = valeur.partition("|")
    principal_texte = principal_texte.strip()
    if not principal_texte:
        raise ValueError(
            f"{chemin}:{numero}: ornement.{nom} : décalage principal vide"
        )
    principal = _entier_ornement(
        principal_texte, chemin, numero, f"ornement.{nom}"
    )
    suite: tuple[int, ...] = ()
    if barre and suite_texte.strip():
        suite = tuple(
            _entier_ornement(morceau, chemin, numero, f"ornement.{nom}")
            for morceau in suite_texte.split()
        )
    return RegleOrnement(nom=nom, principal=principal, suite=suite)


def charger_regles(chemin: str | Path) -> Regles:
    """Charge ``regles.txt`` (UTF-8) et renvoie des :class:`Regles` propres.

    Les erreurs de syntaxe sont explicites (numéro de ligne). Le séparateur est
    le premier ``=`` ; ``#`` n'est un commentaire qu'en début de ligne (après
    espaces), ce qui permet d'utiliser ``#`` comme symbole littéral.
    """

    chemin = Path(chemin)
    if not chemin.exists():
        raise FileNotFoundError(f"fichier de règles introuvable : {chemin}")

    regles = Regles()
    vus: dict[int, str] = {}
    vus_par_clef: dict[str, dict[int, str]] = {}

    for numero, brute in enumerate(
        chemin.read_text(encoding="utf-8-sig").splitlines(), start=1
    ):
        ligne = brute.strip()
        if not ligne or ligne.startswith("#"):
            continue
        if "=" not in ligne:
            raise ValueError(
                f"{chemin}:{numero}: ligne invalide (attendu « clé = valeur ») : {brute!r}"
            )
        cle, valeur = ligne.split("=", 1)
        cle = cle.strip()
        valeur_brute = valeur.strip()
        valeur = valeur_brute
        if len(valeur) >= 2 and valeur.startswith('"') and valeur.endswith('"'):
            valeur = valeur[1:-1]
        if not cle:
            raise ValueError(f"{chemin}:{numero}: clé vide : {brute!r}")

        if cle == "groupe_debut":
            regles.groupe_debut = valeur
        elif cle == "groupe_fin":
            regles.groupe_fin = valeur
        elif cle == "ordre_groupe":
            if valeur not in ("grave_aigu", "aigu_grave"):
                raise ValueError(
                    f"{chemin}:{numero}: ordre_groupe doit valoir "
                    f"« grave_aigu » ou « aigu_grave » (reçu {valeur!r})"
                )
            regles.ordre_groupe = valeur
        elif cle == "repli":
            regles.repli = valeur
        elif cle == "silence":
            regles.silence = valeur
        else:
            # Règle d'ornement baroque : ``ornement.<nom> = principal | suite``.
            suffixe_ornement = _RE_ORNEMENT.match(cle)
            if suffixe_ornement is not None:
                nom = suffixe_ornement.group("nom").lower()
                regle = _parser_regle_ornement(
                    nom, valeur_brute, chemin, numero
                )
                if regle is not None and nom not in regles.ornements:
                    regles.ornements[nom] = regle
                continue

            if cle[:4].lower() == "clef":
                # Règle spécifique à une clef : ``ClefFa <hauteur> = valeur``
                # ou ``ClefSol <hauteur> = valeur`` (préfixe insensible à la
                # casse, espaces/tabulations avant la hauteur).
                correspondance = _RE_CLEF_HAUTEUR.match(cle)
                if correspondance is None:
                    raise ValueError(
                        f"{chemin}:{numero}: règle de clef illisible {cle!r} "
                        "(attendu « ClefFa <hauteur> » ou "
                        "« ClefSol <hauteur> »)"
                    )
                prefixe = correspondance.group(1)
                hauteur_texte = correspondance.group(2).strip()
                nom_clef = "fa" if prefixe.lower().endswith("fa") else "sol"
                etiquette = "ClefFa" if nom_clef == "fa" else "ClefSol"
                midi = normaliser_hauteur(hauteur_texte)
                if midi is None:
                    raise ValueError(
                        f"{chemin}:{numero}: hauteur illisible "
                        f"{hauteur_texte!r} pour {etiquette} "
                        "(attendu do4, ré#3, sib2, c', bes,, …)"
                    )
                if not valeur_brute:
                    # Ligne vide : clé validée, définition précédente intacte.
                    continue
                symboles_clef = regles.symboles_clef.setdefault(nom_clef, {})
                noms_clef = regles.noms_clef.setdefault(nom_clef, {})
                vus_clef = vus_par_clef.setdefault(nom_clef, {})
                if midi in symboles_clef:
                    precedent = vus_clef[midi]
                    ancienne = symboles_clef[midi]
                    if cle == precedent:
                        nature = "redéfinition de la même clé"
                    else:
                        nature = f"enharmonique de {precedent}"
                    regles.doublons_hauteurs.append(
                        f"[{etiquette}] {cle} (MIDI {midi}, {nature}) : la "
                        f"dernière valeur {valeur!r} remplace {ancienne!r} et "
                        "est conservée"
                    )
                symboles_clef[midi] = valeur
                noms_clef[midi] = cle
                vus_clef[midi] = cle
                continue

            midi = normaliser_hauteur(cle)
            if midi is None:
                raise ValueError(
                    f"{chemin}:{numero}: hauteur illisible {cle!r} "
                    "(attendu do4, ré#3, sib2, c', bes,, …)"
                )
            if not valeur_brute:
                # Ligne laissée vide : ignorée jusqu'à ce qu'elle soit
                # complétée. La clé reste validée ci-dessus (typo détectée),
                # et la hauteur déclenchera le repli ?{note} dans le rapport.
                continue
            if midi in regles.symboles:
                precedent = vus[midi]
                ancienne = regles.symboles[midi]
                if cle == precedent:
                    nature = "redéfinition de la même clé"
                else:
                    nature = f"enharmonique de {precedent}"
                regles.doublons_hauteurs.append(
                    f"{cle} (MIDI {midi}, {nature}) : la dernière valeur "
                    f"{valeur!r} remplace {ancienne!r} et est conservée"
                )
            regles.symboles[midi] = valeur
            regles.noms[midi] = cle
            vus[midi] = cle

    # Une seule entrée par hauteur MIDI (dictionnaire Python, la dernière
    # définition non vide l'emporte) : aucun doublon dans les entrées.
    regles.entrees = list(regles.noms.items())
    regles.entrees_clef = [
        (nom_clef, midi, nom)
        for nom_clef, noms in regles.noms_clef.items()
        for midi, nom in noms.items()
    ]

    par_symbole: dict[str, set[int]] = defaultdict(set)
    for midi, symbole in regles.symboles.items():
        par_symbole[symbole].add(midi)
    for symboles in regles.symboles_clef.values():
        for midi, symbole in symboles.items():
            par_symbole[symbole].add(midi)
    for symbole, midis in par_symbole.items():
        if len(midis) > 1:
            regles.collisions.append((symbole, sorted(midis)))

    return regles


# ---------------------------------------------------------------------------
# 2. Extraction / analyse
# ---------------------------------------------------------------------------


def _fraction(texte: str) -> Fraction:
    try:
        return Fraction(texte)
    except (ValueError, ZeroDivisionError) as exc:  # pragma: no cover - défensif
        raise ValueError(f"fraction LilyPond illisible : {texte!r}") from exc


def _moment(texte: str) -> tuple[Fraction, Fraction]:
    """Décompose ``main/den:grace_num/grace_den`` (partie grâce optionnelle)."""

    principal, _, grace = texte.partition(":")
    main = _fraction(principal)
    gr = _fraction(grace) if grace else Fraction(0)
    return main, gr


def _nom_francais(note: Note) -> str:
    nom = NOMS_BASES[note.notename]
    # (ly:pitch-alteration) est exprimée en tons : 1/2 = un demi-ton.
    alt = note.alteration * 2
    if alt == 1:
        nom += "#"
    elif alt == 2:
        nom += "##"
    elif alt == -1:
        nom += "b"
    elif alt == -2:
        nom += "bb"
    octave = note.octave + 4  # LilyPond c' = octave 4 (notation scientifique)
    return f"{nom}{octave}"


def _nom_lilypond(note: Note) -> str:
    nom = NOMS_LILYPOND[note.notename]
    # (ly:pitch-alteration) est exprimée en tons : 1/2 = un demi-ton.
    alt = note.alteration * 2
    if alt == 1:
        nom += "is"
    elif alt == 2:
        nom += "isis"
    elif alt == -1:
        nom += "es"
    elif alt == -2:
        nom += "eses"
    # LilyPond : octave 0 = c' (une apostrophe), -1 = c, -2 = c,.
    marques = note.octave + 1
    if marques >= 0:
        return nom + "'" * marques
    return nom + "," * (-marques)


def note_decalee(
    note: Note,
    delta: int,
    accidentelles: dict[tuple[str, int, int, int], Fraction] | None = None,
) -> Note:
    """Note située ``delta`` degrés diatoniques au-dessus/en dessous.

    ``delta == 0`` renvoie la note elle-même. L'altération vient d'abord d'une
    altération accidentelle déjà vue dans la même ``(staff, bar_num)`` (clé
    ``(staff, bar_num, octave, degré)``), sinon de l'armure active de la note.
    Un garde-fou garantit qu'un décalage positif monte réellement le MIDI (et
    inversement), par ajustement enharmonique d'un demi-ton si nécessaire.
    """

    if delta == 0:
        return note

    total = note.octave * 7 + note.notename + delta
    nouvelle_octave, nouveau_degre = divmod(total, 7)

    accidentelle = None
    if accidentelles is not None:
        accidentelle = accidentelles.get(
            (note.staff, note.bar_num, nouvelle_octave, nouveau_degre)
        )
    if accidentelle is None:
        nouvelle_alteration = note.key_alts.get(nouveau_degre, Fraction(0))
    else:
        nouvelle_alteration = accidentelle

    nouveau_midi = (
        60
        + 12 * nouvelle_octave
        + DEMI_TONS_BASES[nouveau_degre]
        + int(nouvelle_alteration * 2)
    )
    if delta > 0 and nouveau_midi <= note.midi:
        nouvelle_alteration += Fraction(1, 2)
        nouveau_midi += 1
    elif delta < 0 and nouveau_midi >= note.midi:
        nouvelle_alteration -= Fraction(1, 2)
        nouveau_midi -= 1

    return replace(
        note,
        octave=nouvelle_octave,
        notename=nouveau_degre,
        alteration=nouvelle_alteration,
        midi=nouveau_midi,
    )


def _regle_ornement(note: Note, regles: Regles) -> RegleOrnement | None:
    """Premier ornement de la note présent dans ``regles.ornements``."""

    for nom in note.ornements:
        regle = regles.ornements.get(nom.lower())
        if regle is not None:
            return regle
    return None


def _analyser_liaisons(notes: list[Note]) -> None:
    """Calcule les plages sonnantes et neutralise les notes liées (non attaquées)."""

    ouverts: dict[tuple[str, str, int], Note] = {}
    ouverts_voix: dict[tuple[str, int], Note] = {}
    for note in sorted(notes, key=lambda n: (n.moment, n.grace, n.ordre)):
        note.son_duree = note.duree
        note.est_liee_depart = False
        if note.grace != 0:
            continue
        cle = (note.staff, note.voice, note.midi)
        cle_voix = (note.voice, note.midi)
        if note.tied:
            origine = ouverts.get(cle)
            if origine is None:
                # Repli inter-portées (\change Staff au sein de la même voix).
                candidat = ouverts_voix.get(cle_voix)
                if candidat is not None and candidat.fin_sonnante == note.moment:
                    origine = candidat
            if origine is not None:
                origine.son_duree += note.duree
                origine.est_liee_depart = True
                note.son_duree = Fraction(0)
            else:
                # Liaison orpheline : on la traite comme une attaque défensive.
                note.tied = False
                ouverts[cle] = note
                ouverts_voix[cle_voix] = note
        else:
            ouverts[cle] = note
            ouverts_voix[cle_voix] = note


def _parser_signature(texte: str) -> tuple[int, int]:
    """Décompose ``num/den`` ; repli sûr ``4/4`` si absent ou invalide."""

    num, _, den = (texte or "").partition("/")
    try:
        n = int(num)
        d = int(den)
    except (TypeError, ValueError):
        return 4, 4
    if d <= 0:
        return 4, 4
    return n, d


def _parser_tsv_score(lignes: list[str]) -> Extraction:
    """Parse le TSV d'un seul ``\\score`` (liaisons et attaques isolées)."""

    version = ""
    end = Fraction(0)
    barres: list[Barre] = []
    notes: list[Note] = []

    for numero, ligne in enumerate(lignes, start=1):
        if not ligne.strip():
            continue
        champs = ligne.split("\t")
        type_ = champs[0]
        if type_ == "VERSION":
            version = champs[1] if len(champs) > 1 else ""
        elif type_ in ("SCORE", "END"):
            if type_ == "END":
                end, _ = _moment(champs[1])
        elif type_ == "BAR":
            if len(champs) < 5:
                raise ValueError(f"ligne BAR incomplète ({numero}) : {ligne!r}")
            moment, grace = _moment(champs[1])
            if grace != 0:
                raise ValueError(f"ligne BAR avec grâce ({numero}) : {ligne!r}")
            signature = champs[4]
            tsig_num, tsig_den = _parser_signature(signature)
            barres.append(
                Barre(
                    moment=moment,
                    numero=int(champs[2]),
                    longueur=_fraction(champs[3]),
                    signature=signature,
                    tsig_num=tsig_num,
                    tsig_den=tsig_den,
                )
            )
        elif type_ == "NOTE":
            if len(champs) < 12:
                raise ValueError(f"ligne NOTE incomplète ({numero}) : {ligne!r}")
            moment, grace = _moment(champs[1])
            mesure_pos, _ = _moment(champs[3])
            ornements = (
                tuple(nom for nom in champs[12].split(",") if nom)
                if len(champs) > 12
                else ()
            )
            key_alts: dict[int, Fraction] = {}
            if len(champs) > 13 and champs[13]:
                for paire in champs[13].split(","):
                    if not paire:
                        continue
                    pas_texte, _, alter_texte = paire.partition(":")
                    key_alts[int(pas_texte)] = _fraction(alter_texte)
            # 15e colonne (index 14) : glyphe de clef actif, optionnel pour
            # rester rétrocompatible avec les TSV à 12, 13 ou 14 colonnes.
            clef = (
                normaliser_clef_glyph(champs[14])
                if len(champs) > 14
                else ""
            )
            # 16e colonne (index 15) : index ordinal de portée dans le \score,
            # optionnel pour rester rétrocompatible avec les TSV à 12..15 col.
            staff_index: int | None = None
            if len(champs) > 15 and champs[15].strip():
                staff_index = int(champs[15])
            notes.append(
                Note(
                    moment=moment,
                    grace=grace,
                    bar_num=int(champs[2]),
                    measure_pos=mesure_pos,
                    voice=champs[4],
                    staff=champs[5],
                    octave=int(champs[6]),
                    notename=int(champs[7]),
                    alteration=_fraction(champs[8]),
                    midi=int(champs[9]),
                    duree=_fraction(champs[10]),
                    tied=champs[11] == "1",
                    ordre=len(notes),
                    ornements=ornements,
                    key_alts=key_alts,
                    clef=clef,
                    staff_index=staff_index,
                )
            )
        # Les lignes inconnues sont ignorées silencieusement (extensibilité).

    notes.sort(key=lambda n: (n.moment, n.grace, n.ordre))
    for index, note in enumerate(notes):
        note.ordre = index
    _analyser_liaisons(notes)

    par_moment: dict[Fraction, list[Note]] = defaultdict(list)
    for note in notes:
        if note.grace == 0 and not note.tied:
            par_moment[note.moment].append(note)
    attaques = [
        Attaque(moment=m, notes=sorted(par_moment[m], key=lambda n: (n.midi, n.voice)))
        for m in sorted(par_moment)
    ]

    return Extraction(
        version=version,
        end=end,
        barres=barres,
        notes=notes,
        attaques=attaques,
    )


def _parser_tsv(texte: str) -> Extraction:
    """Parse le TSV, éventuellement multi-``\\score`` (marqueurs ``SCORE``).

    Sans marqueur ``SCORE`` (ou avec un seul), renvoie directement l'unique
    :class:`Extraction`, ce qui conserve le comportement historique. Avec
    plusieurs marqueurs, la racine reprend les champs du premier mouvement et
    expose tous les mouvements dans ``scores`` (sans référence circulaire).
    """

    segments: list[list[str]] = []
    courant: list[str] = []
    for ligne in texte.splitlines():
        champs = ligne.split("\t")
        if champs[0] == "SCORE":
            # Le premier marqueur suit VERSION : ne pas isoler l'en-tête dans
            # un faux mouvement vide (il reste en tête du premier segment).
            if courant and any(
                ligne_interne.split("\t")[0] in ("END", "BAR", "NOTE")
                for ligne_interne in courant
            ):
                segments.append(courant)
                courant = []
            continue
        courant.append(ligne)
    if courant or not segments:
        segments.append(courant)

    extractions = [_parser_tsv_score(segment) for segment in segments]
    if len(extractions) == 1:
        return extractions[0]

    # ``VERSION`` n'apparaît parfois que dans le premier segment : propager la
    # version sur chaque mouvement (sans quoi les suivants seraient « inconnus »).
    version = next((ext.version for ext in extractions if ext.version), "")
    for ext in extractions:
        if not ext.version and version:
            ext.version = version

    # Racine distincte de ``extractions[0]`` : ``scores`` ne contient jamais
    # l'instance racine (aucune référence circulaire pour ``repr()``/``==``).
    premier = extractions[0]
    return Extraction(
        version=version or premier.version,
        end=premier.end,
        barres=premier.barres,
        notes=premier.notes,
        attaques=premier.attaques,
        scores=extractions,
    )


def _avertissements(sortie: str) -> list[str]:
    motifs = re.compile(
        r"avertissement|warning|barcheck|contr[oô]le de mesure|glyph|glyphe|font|caract",
        re.IGNORECASE,
    )
    resultat: list[str] = []
    for ligne in sortie.splitlines():
        ligne = ligne.strip()
        if not ligne:
            continue
        if motifs.search(ligne) and ligne not in resultat:
            resultat.append(ligne)
    return resultat


def _empreinte_includes(
    h: "hashlib._Hash", texte: str, base: Path, vus: set[str]
) -> None:
    """Ajoute au hachage le contenu des ``\\include`` locaux non inlinés."""

    masque = _masque_code(texte)
    for correspondance in _RE_INCLUDE.finditer(texte):
        if not masque[correspondance.start()]:
            continue
        candidat = Path(base) / correspondance.group(1)
        try:
            if not candidat.is_file():
                continue
            resolu = candidat.resolve()
        except OSError:  # pragma: no cover - chemin inaccessible
            continue
        cle = _cle_chemin(resolu)
        if cle in vus:
            continue
        vus.add(cle)
        h.update(b"\0")
        h.update(str(resolu).encode("utf-8"))
        h.update(b"\0")
        h.update(resolu.read_bytes())
        _empreinte_includes(h, _lire_texte_ly(resolu), resolu.parent, vus)


def _cle_cache(texte: str, version_texte: str, base: Path) -> str:
    """Empreinte SHA-256 (texte migré + extracteur + version + includes)."""

    h = hashlib.sha256()
    h.update(texte.encode("utf-8"))
    h.update(b"\0")
    h.update(EXTRACTEUR.read_bytes())
    h.update(b"\0")
    h.update(version_texte.encode("utf-8"))
    _empreinte_includes(h, texte, base, set())
    return h.hexdigest()


def _diagnostic_version_obsolete(
    version_requise: str | None, binaire: BinaireLilyPond, sortie: str
) -> str | None:
    """Diagnostic lisible si LilyPond 2.26.0 refuse une partition future."""

    if (
        "Programme plus qu'obsolète" not in sortie
        and "Program too old" not in sortie
    ):
        return None
    return (
        "partition trop récente pour la version de LilyPond installée.\n"
        f"Version installée : {binaire.version_texte}\n"
        f"Version requise par la partition : {version_requise or 'inconnue'}\n"
        "Installez une version de LilyPond au moins aussi récente, ou "
        "ramenez le \\version de la partition à 2.26.0."
    )


def _suffixe_migration(migration: ResultatMigration) -> str:
    """Rappel lisible des limites de conversion (préfixe d'erreur/rapport)."""

    morceaux: list[str] = []
    if migration.non_convertis:
        morceaux.append(
            "convert-ly n'a pas pu convertir : "
            + ", ".join(migration.non_convertis)
        )
    if migration.partielle:
        morceaux.append(
            "conversion convert-ly partielle (FatalConversionError)"
        )
    if not morceaux:
        return ""
    return "Diagnostic de migration (convert-ly) :\n" + "\n".join(morceaux)


def _executer_extraction(
    source: Path,
    migration: ResultatMigration,
    binaire: BinaireLilyPond,
    use_cache: bool,
) -> Extraction:
    """Écrit la copie migrée et lance l'extracteur LilyPond 2.26.0."""

    extracteur = EXTRACTEUR.resolve()
    cache_dir = Path(tempfile.gettempdir()) / "lilycore_paroles_cache"
    cache_dir.mkdir(parents=True, exist_ok=True)
    cle = _cle_cache(migration.texte, binaire.version_texte, source.parent)
    cache_file = cache_dir / f"{cle}.tsv"

    avertissements: list[str] = []
    cache_utilise = False

    if use_cache and cache_file.exists():
        texte = cache_file.read_text(encoding="utf-8")
        cache_utilise = True
    else:
        with tempfile.TemporaryDirectory(prefix="lilycore_extract_") as dossier:
            dossier = Path(dossier)
            copie = dossier / source.name
            copie.write_text(migration.texte, encoding="utf-8", newline="\n")
            sortie_tsv = dossier / "extract.tsv"
            prefixe = dossier / "sortie"
            env = os.environ.copy()
            env["LILYCORE_EXTRACT_OUT"] = str(sortie_tsv).replace("\\", "/")
            reglages = str(extracteur).replace("\\", "/")
            commande = [
                str(binaire.lilypond),
                "-dno-print-pages",
                f"-dinclude-settings={reglages}",
                "-I",
                str(source.parent).replace("\\", "/"),
                "-o",
                str(prefixe),
                str(copie).replace("\\", "/"),
            ]
            processus = subprocess.run(
                commande,
                cwd=str(source.parent),
                env=env,
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                # Sous ``pythonw.exe`` (interface graphique), aucune console ne
                # doit clignoter pour le sous-processus LilyPond.
                creationflags=_SUBPROCESS_FLAGS,
            )
            sortie = (processus.stdout or "") + (processus.stderr or "")
            avertissements = _avertissements(sortie)
            if processus.returncode != 0 or not sortie_tsv.exists():
                diagnostic = _diagnostic_version_obsolete(
                    migration.version_origine, binaire, sortie
                )
                message = (
                    "échec de l'extraction LilyPond (code "
                    f"{processus.returncode}) :\n"
                    + "\n".join(sortie.splitlines()[-30:])
                )
                if diagnostic is not None:
                    message = diagnostic + "\n\n" + message
                suffixe = _suffixe_migration(migration)
                if suffixe:
                    message = suffixe + "\n\n" + message
                raise RuntimeError(message)
            texte = sortie_tsv.read_text(encoding="utf-8")
            temporaire = cache_file.with_suffix(".tsv.tmp")
            temporaire.write_text(texte, encoding="utf-8")
            os.replace(temporaire, cache_file)

    extraction = _parser_tsv(texte)
    extraction.cache_utilise = cache_utilise
    extraction.avertissements = avertissements
    return extraction


def _extraire_brut(source: Path, use_cache: bool = True) -> Extraction:
    """Extrait les événements après migration automatique vers 2.26.0."""

    binaire = resoudre_lilypond()
    source = Path(source).resolve()
    if not source.is_file():
        raise FileNotFoundError(f"partition introuvable : {source}")

    migration = migrer_partition(source, binaire=binaire)
    try:
        extraction = _executer_extraction(
            source, migration, binaire, use_cache
        )
    except RuntimeError as exc:
        # Repli unique : syntaxe ancienne sans \version non reconnue par
        # l'heuristique. On retente avec une version de départ conservatrice.
        if migration.version_origine is None and not migration.convertie:
            masque = _masque_code(migration.texte)
            relative_nu = _motif_code_present(
                _RE_RELATIVE_NU.pattern, migration.texte, masque
            )
            version_defaut = "2.18.0" if relative_nu else "2.14.0"
            migration = migrer_partition(
                source, binaire=binaire, version_defaut=version_defaut
            )
            try:
                extraction = _executer_extraction(
                    source, migration, binaire, use_cache
                )
            except RuntimeError as exc2:
                suffixe = _suffixe_migration(migration)
                message = str(exc2)
                if suffixe:
                    message = suffixe + "\n\n" + message
                raise RuntimeError(message) from None
        else:
            raise
    extraction.migration = migration
    return extraction


def extraire_evenements(
    chemin_ly: str | Path,
    use_cache: bool = True,
) -> Extraction:
    """Extrait les événements d'une partition via LilyPond 2.26.0 (avec cache)."""

    return _extraire_brut(Path(chemin_ly), use_cache)


# ---------------------------------------------------------------------------
# 3. Rendu des durées et des groupes (fonction unique)
# ---------------------------------------------------------------------------


def formater_duree(frac: Fraction) -> str:
    """Formate une durée exacte en syntaxe LilyPond.

    Durées standard (1..128, 0 à 2 points) puis multiplicateur exact
    (``5/16`` -> ``16*5``, ``1/12`` -> ``8*2/3``). La valeur produite est
    toujours exactement ``frac``.
    """

    frac = Fraction(frac)
    if frac <= 0:
        raise ValueError(f"durée non positive : {frac}")

    for base in DURÉES_STANDARD:
        valeur = Fraction(1, base)
        for points in range(3):
            total = valeur * (2 - Fraction(1, 2**points))
            if total == frac:
                return f"{base}" + "." * points

    # Multiplicateur entier exact : plus petite base possible.
    for base in DURÉES_STANDARD:
        mult = frac * base
        if mult.denominator == 1:
            return f"{base}*{mult.numerator}"

    # Multiplicateur rationnel « conventionnel » (typiquement un triolet).
    for base in DURÉES_STANDARD:
        mult = frac * base
        if Fraction(1, 2) <= mult <= 2:
            return f"{base}*{mult.numerator}/{mult.denominator}"

    # Repli : la base qui minimise numérateur + dénominateur.
    meilleur = min(
        DURÉES_STANDARD,
        key=lambda b: (frac * b).numerator + (frac * b).denominator,
    )
    mult = frac * meilleur
    if mult.denominator == 1:
        return f"{meilleur}*{mult.numerator}"
    return f"{meilleur}*{mult.numerator}/{mult.denominator}"


def citer_parole(texte: str) -> str:
    """Échappe ``\\`` et ``"`` puis entoure toujours le texte de guillemets."""

    echappe = texte.replace("\\", "\\\\").replace('"', '\\"')
    return f'"{echappe}"'


def _symbole_manquant(note: Note, regles: Regles) -> str:
    repli = regles.repli
    repli = repli.replace("{note}", _nom_lilypond(note))
    repli = repli.replace("{sci}", _nom_francais(note))
    return repli


def midi_symbole_armure(
    midi: int, key_alts: dict[int, Fraction]
) -> int:
    """MIDI source à lire dans ``regles.symboles`` selon l'armure.

    Pour chaque degré altéré à la clé (``alt_cle != 0``), inverse le symbole
    attribué à la hauteur altérée (``midi_nat + int(alt_cle * 2)``) et celui de
    la hauteur naturelle/bécarre du même degré. L'échange est appliqué dans un
    voisinage d'octaves ``(oct_cible - 1, oct_cible, oct_cible + 1)`` et dans
    l'ordre canonique des dièses ou des bémols : les armures de 1 à 5
    altérations sont disjointes, celles de 6 à 7 forment une permutation exacte
    (les collisions enharmoniques, ex. Mi#/Fa, Si#/Do, sont chaînées).

    Sans altération non nulle, renvoie ``midi`` inchangé.
    """

    if not key_alts:
        return midi
    degres = {degre: alt for degre, alt in key_alts.items() if alt != 0}
    if not degres:
        return midi

    ordre: list[int] = []
    for degre in ORDRE_DIESES:
        if degres.get(degre, 0) > 0:
            ordre.append(degre)
    for degre in ORDRE_BEMOLS:
        if degres.get(degre, 0) < 0:
            ordre.append(degre)
    for degre in sorted(degres):
        if degre not in ordre:
            ordre.append(degre)

    oct_cible = (midi - 60) // 12
    permutation: dict[int, int] = {}
    for degre in ordre:
        alteration = degres[degre]
        demi_tons = int(alteration * 2)
        if demi_tons == 0:
            continue
        for octave in (oct_cible - 1, oct_cible, oct_cible + 1):
            midi_nat = 60 + 12 * octave + DEMI_TONS_BASES[degre]
            midi_alt = midi_nat + demi_tons
            if midi_alt == midi_nat:
                continue
            valeur_nat = permutation.get(midi_nat, midi_nat)
            valeur_alt = permutation.get(midi_alt, midi_alt)
            permutation[midi_nat] = valeur_alt
            permutation[midi_alt] = valeur_nat

    return permutation.get(midi, midi)


def _midi_effectif(note: Note, inverser_armure: bool) -> int:
    """MIDI lu dans ``regles.symboles`` (inversion d'armure éventuelle)."""

    if not inverser_armure:
        return note.midi
    return midi_symbole_armure(note.midi, note.key_alts)


def _resoudre_symbole(
    note: Note, regles: Regles, inverser_armure: bool = True
) -> tuple[str | None, tuple[str | None, int] | None]:
    """Résout le symbole d'une note et sa source.

    Priorité à la règle spécifique de la clef active (``fa``/``sol``), puis à
    la règle générique. Renvoie ``(symbole, (clef_ou_None, midi))`` ou
    ``(None, None)`` si aucune règle ne couvre la hauteur effective.
    """

    midi = _midi_effectif(note, inverser_armure)
    if note.clef in ("fa", "sol"):
        symboles_clef = regles.symboles_clef.get(note.clef, {})
        if midi in symboles_clef:
            return symboles_clef[midi], (note.clef, midi)
    if midi in regles.symboles:
        return regles.symboles[midi], (None, midi)
    return None, None


def _symbole(
    note: Note, regles: Regles, inverser_armure: bool = True
) -> str:
    """Symbole de la note (ou repli ``regles.repli`` si la hauteur est absente)."""

    symbole, _ = _resoudre_symbole(note, regles, inverser_armure)
    return symbole or _symbole_manquant(note, regles)


def _symbole_clef_opposee(
    source: tuple[str | None, int] | None, regles: Regles
) -> str | None:
    """Symbole de la clef opposée (``fa``↔``sol``) pour la même hauteur.

    Renvoie ``None`` si le symbole courant ne provient pas d'une règle
    ``ClefFa``/``ClefSol`` ou si l'autre clef ne définit aucun symbole.
    """

    if source is None:
        return None
    clef, midi = source
    if clef not in ("fa", "sol"):
        return None
    autre = "sol" if clef == "fa" else "fa"
    return regles.symboles_clef.get(autre, {}).get(midi)


def _composer_groupe(
    notes: list[Note],
    regles: Regles,
    ornements: bool = True,
    accidentelles: dict[tuple[str, int, int, int], Fraction] | None = None,
    inverser_armure: bool = True,
    symboles_clef: bool = True,
) -> tuple[str, list[ItemGroupe]]:
    """Compose la syllabe LilyPond d'un instant d'attaque et ses éléments ordonnés.

    Chaque élément :class:`ItemGroupe` représente une hauteur MIDI distincte
    dans l'ordre exact d'affichage, avec toutes les notes de cette hauteur
    (unissons simultanés regroupés) pour permettre aux couches d'annotations
    (ex. liaisons de tenue) d'ancrer précisément chaque symbole.

    ``symboles_clef`` ajoute en exposant coloré le symbole de la clef opposée
    lorsque la note suit une règle ``ClefFa``/``ClefSol`` et que cette autre
    clef possède aussi un symbole.
    """

    if not notes:
        return "", []

    ordre = sorted(
        notes,
        key=lambda n: (
            n.midi if regles.ordre_groupe == "grave_aigu" else -n.midi,
            n.voice,
            n.staff,
        ),
    )
    notes_par_midi: dict[int, list[Note]] = {}
    ordre_midis: list[int] = []
    for note in ordre:
        if note.midi not in notes_par_midi:
            notes_par_midi[note.midi] = []
            ordre_midis.append(note.midi)
        notes_par_midi[note.midi].append(note)

    items: list[ItemGroupe] = []
    for midi in ordre_midis:
        groupe_notes = notes_par_midi[midi]
        note = groupe_notes[0]
        regle = _regle_ornement(note, regles) if ornements else None
        if regle is not None:
            cible = note_decalee(note, regle.principal, accidentelles)
            principal, source = _resoudre_symbole(
                cible, regles, inverser_armure
            )
            if principal is None:
                principal = _symbole_manquant(cible, regles)
            suite_symboles = [
                _symbole(
                    note_decalee(note, delta, accidentelles),
                    regles,
                    inverser_armure,
                )
                for delta in regle.suite
            ]
            suite = "".join(suite_symboles) if suite_symboles else None
        else:
            principal, source = _resoudre_symbole(note, regles, inverser_armure)
            if principal is None:
                principal = _symbole_manquant(note, regles)
            suite = None
        autre_clef = (
            _symbole_clef_opposee(source, regles) if symboles_clef else None
        )
        items.append(
            ItemGroupe(
                midi=midi,
                principal=principal,
                suite=suite,
                notes=tuple(groupe_notes),
                autre_clef=autre_clef,
            )
        )

    if not any(
        item.suite is not None or item.autre_clef is not None for item in items
    ):
        symboles = [item.principal for item in items]
        if len(symboles) == 1:
            return citer_parole(symboles[0]), items
        return (
            citer_parole(
                f"{regles.groupe_debut}{''.join(symboles)}{regles.groupe_fin}"
            ),
            items,
        )

    if len(items) == 1 and items[0].suite is None and items[0].autre_clef:
        return (
            "\\markup "
            + ap.expression_symbole_autre_clef(
                items[0].principal, items[0].autre_clef, citer_parole
            ),
            items,
        )

    fragments: list[str] = []
    with_delimiteurs = len(items) > 1
    if with_delimiteurs:
        fragments.append(citer_parole(regles.groupe_debut))
    for item in items:
        if item.autre_clef is None:
            fragments.append(citer_parole(item.principal))
        else:
            fragments.append(
                ap.expression_symbole_autre_clef(
                    item.principal, item.autre_clef, citer_parole
                )
            )
        if item.suite is not None:
            fragments.append(
                f"\\lower #0.4 \\fontsize #-3 {citer_parole(item.suite)}"
            )
    if with_delimiteurs:
        fragments.append(citer_parole(regles.groupe_fin))
    return "\\markup \\concat { " + " ".join(fragments) + " }", items


def formater_groupe(
    notes: list[Note],
    regles: Regles,
    ornements: bool = True,
    accidentelles: dict[tuple[str, int, int, int], Fraction] | None = None,
    inverser_armure: bool = True,
    symboles_clef: bool = True,
) -> str:
    """Transforme les hauteurs d'un instant d'attaque en syllabe LilyPond.

    **Fonction unique** de rendu : tri selon ``regles.ordre_groupe``, symbole
    issu de ``regles.symboles`` (ou de ``regles.repli`` si absent), délimiteurs
    ``groupe_debut``/``groupe_fin`` seulement pour plus d'une hauteur.

    - Aucun ornement du groupe n'a de ``suite`` : renvoie une chaîne simple déjà
      citée (ex. ``"(j-)"``, ``"-"``).
    - Sinon : renvoie un markup LilyPond. Une note ornée dont la règle a une
      ``suite`` ajoute cette suite en petit exposant bas après son symbole, ex.
      ``\\markup \\concat { "(" "é" "n" \\lower #0.4 \\fontsize #-3 "gng" ")" }``.
    - ``symboles_clef`` (défaut activé) rend en bordeaux le symbole issu d'une
      règle ``ClefFa``/``ClefSol`` avec le symbole de l'autre clef en exposant
      (``\\super``) quand les deux clefs définissent cette hauteur.

    Les unissons (même MIDI) sont dédoublonnés ici par sécurité ; l'analyse les
    signale par ailleurs.
    """

    parole, _items = _composer_groupe(
        notes,
        regles,
        ornements=ornements,
        accidentelles=accidentelles,
        inverser_armure=inverser_armure,
        symboles_clef=symboles_clef,
    )
    return parole


# ---------------------------------------------------------------------------
# 4. Construction des événements (attaques, silences, tenues, grâces)
# ---------------------------------------------------------------------------


def _fin_continue(
    debut: Fraction, limite: Fraction, notes_sonnantes: list[Note], fin_partition: Fraction
) -> Fraction:
    """Fin de la plage sonore continue à partir de ``debut`` (coupée à ``limite``).

    Un unisson simultané (même hauteur dans deux voix/mains) est tenu jusqu'au
    relâchement de la note la plus longue : ``fin`` est le maximum des
    ``fin_sonnante`` des notes qui recouvrent la plage, et ne redescend jamais.
    """

    fin = debut
    garde = True
    while garde:
        garde = False
        for note in notes_sonnantes:
            if note.duree <= 0:
                continue
            if note.debut <= fin and note.fin_sonnante > fin:
                fin = max(fin, note.fin_sonnante)
                garde = True
                if fin >= limite:
                    return limite
    return min(fin, limite, fin_partition)


def _graces(extraction: Extraction) -> dict[Fraction, list[tuple[Fraction, list[Note]]]]:
    """Regroupe les notes d'agrément par moment principal et par moment de grâce."""

    par_moment: dict[Fraction, dict[Fraction, list[Note]]] = defaultdict(
        lambda: defaultdict(list)
    )
    for note in extraction.notes:
        if note.grace < 0:
            par_moment[note.moment][note.grace].append(note)
    resultat: dict[Fraction, list[tuple[Fraction, list[Note]]]] = {}
    for principal, groupes in par_moment.items():
        resultat[principal] = [
            (grace, sorted(notes, key=lambda n: n.midi))
            for grace, notes in sorted(groupes.items())
        ]
    return resultat


def _syllabe_agrement(
    notes: list[Note],
    regles: Regles,
    inverser_armure: bool = True,
    symboles_clef: bool = True,
) -> str:
    """Syllabe d'agrément en petit exposant bas (markup LilyPond 2.24)."""

    texte = formater_groupe(
        notes,
        regles,
        inverser_armure=inverser_armure,
        symboles_clef=symboles_clef,
    )
    corps = texte[len("\\markup "):] if texte.startswith("\\markup ") else texte
    return f"\\markup {{ \\lower #0.4 \\fontsize #-3 {corps} }}"


def _accidentelles_avant(
    notes: list[Note], moment: Fraction
) -> dict[tuple[str, int, int, int], Fraction]:
    """Altérations vues dans la même ``(staff, bar_num)`` avant ``moment``.

    La clé est ``(staff, bar_num, octave, degré)`` ; les grâces sont ignorées
    (elles ne fixent pas l'altération de la mesure).
    """

    table: dict[tuple[str, int, int, int], Fraction] = {}
    for note in notes:
        if note.grace != 0 or note.moment > moment:
            continue
        table[(note.staff, note.bar_num, note.octave, note.notename)] = (
            note.alteration
        )
    return table


def _formater_graces(
    groupes_grace: list[tuple[Fraction, list[Note]]],
    regles: Regles,
    agrements: bool,
    inverser_armure: bool,
    symboles_clef: bool = True,
) -> str | None:
    """Préfixe ``\\grace { ... }`` d'un instant, aligné sur la durée réelle.

    ``groupes_grace`` contient des couples ``(décalage, notes)`` triés par
    décalage croissant (``g_0 < g_1 < ... < 0``). Sans affichage, un unique
    ``\\skip`` couvre la durée totale ``-g_0`` (jamais la somme des durées
    individuelles, qui double les grâces polyphoniques chevauchantes). Avec
    affichage, chaque groupe reçoit exactement l'écart au groupe suivant, si
    bien que la somme vaut encore ``-g_0``.
    """

    groupes = [(g, notes) for g, notes in groupes_grace if notes]
    if not groupes:
        return None
    duree_totale = -groupes[0][0]
    if duree_totale <= 0:
        return None
    if not agrements:
        return f"\\grace {{ \\skip {formater_duree(duree_totale)} }}"

    tokens: list[str] = []
    for index, (decalage, notes) in enumerate(groupes):
        suivant = groupes[index + 1][0] if index + 1 < len(groupes) else Fraction(0)
        duree = suivant - decalage
        if duree <= 0:
            continue
        syllabe = _syllabe_agrement(
            notes, regles, inverser_armure, symboles_clef
        )
        tokens.append(f"{syllabe}{formater_duree(duree)}")
    if not tokens:
        return None
    return "\\grace { " + " ".join(tokens) + " }"


def _classer_bandes_score(notes: Sequence[Note]) -> None:
    """Classe chaque note en bande de rendu ``"fa"``/``"sol"`` par portée.

    Dans un score multi-portées (au moins deux ``staff_index`` distincts),
    la portée d'index minimal (la plus haute, normalement ``0``) alimente la
    bande ``"sol"`` et les autres la bande ``"fa"``, quelle que soit la clef
    (clefs d'ut incluses). Sinon (TSV anciens sans index, partition mono-
    portée, tests synthétiques), la bande reste vide et :class:`ItemGroupe`
    retombe exactement sur la règle historique ``clef == "sol"``.
    """

    indices = {
        note.staff_index
        for note in notes
        if note.staff_index is not None
    }
    if len(indices) < 2:
        for note in notes:
            note.bande = ""
        return
    index_haut = min(indices)
    for note in notes:
        if note.staff_index is None:
            note.bande = ""
        elif note.staff_index == index_haut:
            note.bande = "sol"
        else:
            note.bande = "fa"


def construire_evenements(
    extraction: Extraction,
    regles: Regles,
    max_attaques: int | None = None,
    agrements: bool = False,
    ornements: bool = True,
    inverser_armure: bool = True,
    rythme: bool = True,
    options_annotations: OptionsAnnotations | None = None,
    symboles_clef: bool = True,
) -> tuple[list[Evenement], Fraction]:
    """Construit la séquence temporelle des paroles et des silences.

    Renvoie les événements et la fin effective. Chaque barre de mesure et
    chaque début/fin de silence est une frontière, ce qui garantit un ``|``
    exactement sur les barres.

    ``agrements`` active l'affichage des notes d'agrément en petit exposant bas
    (``\\lower #0.4 \\fontsize #-3``). Désactivé, chaque grâce est remplacée par
    ``\\grace { \\skip <durée> }`` pour conserver la synchronisation sans texte.

    ``ornements`` active les règles ``ornement.<nom>`` de ``regles.txt`` ; les
    altérations accidentelles déjà vues dans la mesure sont transmises à la
    résolution diatonique.

    ``rythme`` (ou ``options_annotations``) active la présentation graphique
    rythmique unifiée (empilement vertical sur pistes, barres horizontales de
    tenue et symboles de silence). Désactivé (``--no-rythme``), le rendu
    classique en ligne horizontale unique avec parenthèses est conservé et
    aucun marqueur d'annotation n'est ajouté.

    ``symboles_clef`` (défaut activé) colore en bordeaux le symbole issu d'une
    règle ``ClefFa``/``ClefSol`` et affiche en exposant le symbole de l'autre
    clef lorsque celle-ci en définit aussi un.
    """

    opts = (
        options_annotations
        if options_annotations is not None
        else OptionsAnnotations(rythme=rythme)
    )
    rythme_actif = opts.rythme

    _classer_bandes_score(extraction.notes)

    attaques_completes = extraction.attaques
    if max_attaques is not None and 0 <= max_attaques < len(attaques_completes):
        attaques = attaques_completes[:max_attaques]
        fin_effective = attaques_completes[max_attaques].moment
    else:
        attaques = list(attaques_completes)
        fin_effective = extraction.end

    graces = _graces(extraction)
    notes_sonnantes = [
        n for n in extraction.notes if n.grace == 0 and n.son_duree > 0
    ]

    # Pré-composition des attaques (syllabe classique + éléments ordonnés).
    compositions_par_moment: dict[Fraction, tuple[str, list[ItemGroupe]]] = {}
    attaques_items: list[tuple[Fraction, list[ItemGroupe]]] = []
    for attaque in attaques:
        parole, items = _composer_groupe(
            attaque.notes,
            regles,
            ornements=ornements,
            accidentelles=_accidentelles_avant(
                extraction.notes, attaque.moment
            ),
            inverser_armure=inverser_armure,
            symboles_clef=symboles_clef,
        )
        compositions_par_moment[attaque.moment] = (parole, items)
        attaques_items.append((attaque.moment, items))

    # La séparatrice horizontale fa/sol n'a de sens que si les deux bandes
    # coexistent réellement dans le score ; un marqueur unique l'active côté
    # Scheme, sinon aucun spanner n'est créé.
    bandes_presentes = {
        item.bande for _moment, items in attaques_items for item in items
    }
    marqueur_separateur: str | None = (
        "\\lcBiBande"
        if rythme_actif
        and "fa" in bandes_presentes
        and "sol" in bandes_presentes
        else None
    )

    # Couche « rythme » : barres, pistes verticales et silences.
    resultat_rythme = ResultatRythme(
        elements=[], barres=[], silences=[], frontieres=frozenset()
    )
    departs_barres: dict[Fraction, list[BarreRythme]] = defaultdict(list)
    fins_barres: dict[Fraction, list[BarreRythme]] = defaultdict(list)
    silences_par_moment: dict[Fraction, list[SilenceRythme]] = defaultdict(list)
    pistes_par_moment: dict[Fraction, list[int]] = {}
    fa_max_par_moment: dict[Fraction, int] = {}
    if rythme_actif:
        resultat_rythme = ap.calculer_rythme(
            attaques_items,
            notes_sonnantes,
            fin_effective,
            regles.ordre_groupe,
            regles.silence,
            citer_parole,
        )
        for barre in resultat_rythme.barres:
            departs_barres[barre.debut].append(barre)
            fins_barres[barre.fin].append(barre)
        for silence in resultat_rythme.silences:
            silences_par_moment[silence.moment].append(silence)
        pistes_brutes: dict[Fraction, dict[int, int]] = defaultdict(dict)
        for element in resultat_rythme.elements:
            pistes_brutes[element.moment][element.index] = element.piste
        for moment, items in attaques_items:
            mapping = pistes_brutes.get(moment, {})
            pistes_par_moment[moment] = [
                mapping.get(index, 0) for index in range(len(items))
            ]
            fa_max_par_moment[moment] = max(
                (
                    pistes_par_moment[moment][index] + 1
                    for index, item in enumerate(items)
                    if item.bande == "fa"
                ),
                default=0,
            )

    def _fa_max_silences_colonne(
        silences_col: Sequence[SilenceRythme],
    ) -> int:
        m_fa = 0
        for silence in silences_col:
            if silence.bande == "fa":
                m_fa = max(m_fa, ceil(silence.y_piste) + 1)
            elif silence.bande == "mixte" and silence.max_fa is not None:
                m_fa = max(m_fa, int(silence.max_fa) + 1)
        return m_fa

    frontieres: set[Fraction] = {Fraction(0), fin_effective}
    for attaque in attaques:
        frontieres.add(attaque.moment)
    # Un \grace ou \afterGrace peut précéder un silence ou une note liée :
    # sans frontière à son moment principal, son préfixe serait perdu.
    for moment_grace in graces:
        if Fraction(0) <= moment_grace < fin_effective:
            frontieres.add(moment_grace)
    for barre in extraction.barres:
        if Fraction(0) < barre.moment < fin_effective:
            frontieres.add(barre.moment)
    for index, attaque in enumerate(attaques):
        limite = (
            attaques[index + 1].moment if index + 1 < len(attaques) else fin_effective
        )
        fin_son = _fin_continue(
            attaque.moment, limite, notes_sonnantes, extraction.end
        )
        if attaque.moment < fin_son < fin_effective:
            frontieres.add(fin_son)
    if rythme_actif:
        for moment in resultat_rythme.frontieres:
            if Fraction(0) <= moment <= fin_effective:
                frontieres.add(moment)
        for barre in resultat_rythme.barres:
            if Fraction(0) < barre.fin < fin_effective:
                frontieres.add(barre.fin)

    moments_barres = set(extraction.moments_barres)
    couches_emises = (
        ("rythme",)
        if rythme_actif
        and (resultat_rythme.barres or resultat_rythme.silences)
        else ()
    )

    ordonnees = sorted(frontieres)
    attaques_par_moment = {attaque.moment: attaque for attaque in attaques}
    evenements: list[Evenement] = []
    for debut, fin in zip(ordonnees, ordonnees[1:]):
        if fin <= debut:
            continue
        prefixe_grace = _formater_graces(
            graces.get(debut, []),
            regles,
            agrements,
            inverser_armure,
            symboles_clef,
        )
        ann = AnnotationColonne()
        for barre in fins_barres.get(debut, ()):
            sur_barre = debut in moments_barres and prefixe_grace is not None
            cmd_stop = ap.formater_fin_barre(barre.identifiant, sur_barre)
            if sur_barre:
                ann.avant_grace.append(cmd_stop)
            else:
                ann.apres_grace.append(cmd_stop)
        departs_col = list(departs_barres.get(debut, ()))
        for barre in departs_col:
            ann.apres_grace.append(ap.formater_debut_barre(barre))

        if prefixe_grace is not None and ann.avant_grace:
            prefixe_grace = ap.injecter_dans_prefixe_grace(
                prefixe_grace, ann.avant_grace
            )

        attaque = attaques_par_moment.get(debut)
        if attaque is None:
            morceaux = []
            if prefixe_grace is not None:
                morceaux.append(prefixe_grace)
            if marqueur_separateur is not None:
                morceaux.append(marqueur_separateur)
                marqueur_separateur = None
            morceaux.extend(ann.apres_grace)
            silences_col = list(silences_par_moment.get(debut, ()))
            if rythme_actif:
                morceaux.append(
                    f"\\lcFaMax #{_fa_max_silences_colonne(silences_col)}"
                )
            if rythme_actif and silences_col and regles.silence:
                syllabe_silence = ap.formater_silences_rythme(
                    silences_col,
                    regles.silence,
                    citer_parole,
                )
                morceaux.append(
                    f"{syllabe_silence}{formater_duree(fin - debut)}"
                )
            else:
                morceaux.append(f"\\skip {formater_duree(fin - debut)}")
            evenements.append(
                Evenement(
                    debut=debut,
                    fin=fin,
                    texte=" ".join(morceaux),
                    est_attaque=False,
                    annotations=ann,
                    couches_annotations=couches_emises,
                    silences=silences_col if rythme_actif else [],
                )
            )
            continue

        parole_classique, items = compositions_par_moment[debut]
        pistes = pistes_par_moment.get(debut, [0] * len(items))
        if rythme_actif:
            parole = ap.formater_attaque_rythme(items, pistes, citer_parole)
        else:
            parole = parole_classique
        morceaux = []
        if prefixe_grace is not None:
            morceaux.append(prefixe_grace)
        if marqueur_separateur is not None:
            morceaux.append(marqueur_separateur)
            marqueur_separateur = None
        morceaux.extend(ann.apres_grace)
        if rythme_actif:
            morceaux.append(f"\\lcFaMax #{fa_max_par_moment.get(debut, 0)}")
        morceaux.append(f"{parole}{formater_duree(fin - debut)}")
        evenements.append(
            Evenement(
                debut=debut,
                fin=fin,
                texte=" ".join(morceaux),
                est_attaque=True,
                parole=parole,
                notes_attaque=attaque.notes,
                items_groupe=items,
                annotations=ann,
                couches_annotations=couches_emises,
                barres_debut=departs_col,
                pistes_max=(max(pistes) + 1) if (rythme_actif and pistes) else 0,
            )
        )

    if evenements:
        for barre in fins_barres.get(fin_effective, ()):
            evenements[-1].annotations.fin_flux.append(
                ap.formater_fin_barre(barre.identifiant, False)
            )

    return evenements, fin_effective


def rendre_lignes(evenements: list[Evenement], extraction: Extraction) -> list[str]:
    """Une mesure par ligne, terminée par ``|`` (barres exactes de LilyPond)."""

    barres = set(extraction.moments_barres)
    lignes: list[str] = []
    morceaux: list[str] = []
    for evenement in evenements:
        morceaux.append(evenement.texte)
        if evenement.annotations.fin_flux:
            morceaux.extend(evenement.annotations.fin_flux)
        if evenement.fin in barres:
            lignes.append("  " + " ".join(morceaux) + " |")
            morceaux = []
    if morceaux:
        # Dernière mesure éventuellement incomplète (anacrouse finale) : pas de
        # « | » final, qui déclencherait un barcheck contre une mesure pleine.
        lignes.append("  " + " ".join(morceaux))
    return lignes


def _suffixe_alphabetique(index: int) -> str:
    """Suffixe bijectif ``0->A, 25->Z, 26->AA`` (lettres ASCII uniquement).

    Un identifiant LilyPond sans guillemets n'accepte ni chiffre ni ``_`` :
    ``parolesAuto1`` échoue, ``parolesAutoA`` compile proprement.
    """

    if index < 0:
        raise ValueError(f"index de score négatif : {index}")
    lettres: list[str] = []
    nombre = index + 1
    while nombre > 0:
        nombre, reste = divmod(nombre - 1, 26)
        lettres.append(chr(ord("A") + reste))
    return "".join(reversed(lettres))


def nom_variable_score(nom_base: str, index: int, total: int) -> str:
    """Nom LilyPond d'un mouvement (suffixe alphabétique si plusieurs scores)."""

    if total <= 1:
        return nom_base
    return f"{nom_base}{_suffixe_alphabetique(index)}"


def rendre_paroles(
    evenements: list[Evenement],
    extraction: Extraction,
    nom_variable: str = NOM_PAR_DEFAUT,
) -> str:
    """Bloc ``<nom> = \\lyricmode { ... }`` injecté dans ``-lilycore.ly``.

    Le ``\\version`` est ajouté en tête du fichier généré par
    :func:`generer_lilycore` ; il n'est donc pas répété ici.
    """

    if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", nom_variable):
        raise ValueError(f"nom de variable LilyPond invalide : {nom_variable!r}")
    lignes = rendre_lignes(evenements, extraction)
    entete = (
        f"{ENTETE_GENERE[0]}\n"
        f"{ENTETE_GENERE[1]}\n"
        f"{nom_variable} = \\lyricmode {{\n"
    )
    return entete + "\n".join(lignes) + "\n}\n"


# ---------------------------------------------------------------------------
# 5. Génération du fichier auto et compilation
# ---------------------------------------------------------------------------


def _fin_definition(texte: str, depart: int) -> tuple[int, int]:
    """Trouve ``{...}`` équilibré à partir de ``depart``.

    Renvoie ``(debut_accolade, fin_apres_accolade)``. Les commentaires ``%`` et
    les chaînes ``"..."`` sont ignorés pour le comptage.
    """

    i = texte.find("{", depart)
    if i < 0:
        return -1, -1
    profondeur = 0
    dans_chaine = False
    j = i
    while j < len(texte):
        c = texte[j]
        if dans_chaine:
            if c == "\\":
                j += 2
                continue
            if c == '"':
                dans_chaine = False
        elif c == '"':
            dans_chaine = True
        elif c == "%":
            nl = texte.find("\n", j)
            if nl < 0:
                return i, len(texte)
            j = nl
        elif c == "{":
            profondeur += 1
        elif c == "}":
            profondeur -= 1
            if profondeur == 0:
                return i, j + 1
        j += 1
    return i, len(texte)


def _contenu_non_vide(bloc: str) -> bool:
    sans_commentaires = re.sub(r"%[^\n]*", "", bloc)
    return bool(sans_commentaires.replace("{", "").replace("}", "").strip())


# Motifs de structure LilyPond (analyse sur le texte « code » masqué).
_RE_SCORE = re.compile(r"\\score\b")
_RE_BOOK = re.compile(r"\\book(?:part)?\b")
_RE_MARKUP = re.compile(r"\\markup(?:list)?\b")
_RE_STAFF = re.compile(r"\\(?:new|context)\s+Staff\b")
_RE_PIANOSTAFF = re.compile(r"\\(?:new|context)\s+(?:PianoStaff|GrandStaff)\b")


@dataclass(frozen=True)
class ScoreSpan:
    """Position d'un ``\\score`` imprimable et de sa future définition.

    ``debut`` pointe le ``\\`` de ``\\score``, ``ouvrante``/``fermante`` les
    accolades de son corps, et ``insertion_variable`` le début de ligne où
    définir la variable ``\\lyricmode`` (top-level, avant un ``\\book``).
    """

    debut: int
    ouvrante: int
    fermante: int
    insertion_variable: int



def _masquer_expression_scheme(
    texte: str, masque: list[bool], debut: int
) -> int:
    """Masque une expression Scheme ``#(...)`` équilibrée depuis ``debut``.

    ``debut`` pointe sur le ``#`` d'une forme ``#(...)``, ``#'(...)``,
    ``#`(...)`` ou ``#,(...)``. Gère à l'intérieur les chaînes Scheme
    ``"..."`` (échappement ``\\``), les caractères ``#\\x`` et les commentaires
    ``;...\\n``. Renvoie l'index juste après la parenthèse fermante (ou
    ``len(texte)`` si l'expression n'est pas équilibrée).
    """

    n = len(texte)
    i = debut + 1
    if i < n and texte[i] in "'`,":
        i += 1
    if i >= n or texte[i] != "(":
        return debut + 1
    # Masquer depuis ``#`` jusqu'à la parenthèse ouvrante incluse.
    for k in range(debut, i + 1):
        masque[k] = False
    profondeur = 1
    i += 1
    while i < n:
        caractere = texte[i]
        if caractere == '"':
            masque[i] = False
            i += 1
            while i < n:
                masque[i] = False
                if texte[i] == "\\":
                    if i + 1 < n:
                        masque[i + 1] = False
                        i += 2
                        continue
                    i += 1
                    break
                if texte[i] == '"':
                    i += 1
                    break
                i += 1
            continue
        if caractere == ";":
            while i < n and texte[i] != "\n":
                masque[i] = False
                i += 1
            continue
        if caractere == "#" and i + 1 < n and texte[i + 1] == "\\":
            masque[i] = False
            masque[i + 1] = False
            if i + 2 < n:
                masque[i + 2] = False
                i += 3
            else:
                i += 2
            continue
        masque[i] = False
        if caractere == "(":
            profondeur += 1
        elif caractere == ")":
            profondeur -= 1
            i += 1
            if profondeur == 0:
                return i
            continue
        i += 1
    return n


def _masque_code(texte: str) -> list[bool]:
    """Vrai pour chaque caractère hors chaîne, commentaire et littéral Scheme.

    Gère les chaînes ``"..."`` (échappements ``\\"`` et ``\\\\``), les
    commentaires de ligne ``%...`` et de bloc ``%{ ... %}``. Masque aussi les
    soufflets ``\\<``/``\\>``, les accents ``->``/``^>``/``_>`` et les
    constructions Scheme (``#\\c``, ``#(...)``, ``#'(...)``, ``#`(...)``,
    ``#,(...)``) : aucun ``<``/``>`` interne ne doit perturber la lecture des
    blocs ``<< ... >>``.
    """

    masque = [True] * len(texte)
    i = 0
    n = len(texte)
    while i < n:
        caractere = texte[i]
        if caractere == '"':
            masque[i] = False
            i += 1
            while i < n:
                masque[i] = False
                if texte[i] == "\\":
                    if i + 1 < n:
                        masque[i + 1] = False
                        i += 2
                        continue
                    i += 1
                    break
                if texte[i] == '"':
                    i += 1
                    break
                i += 1
        elif caractere == "%" and i + 1 < n and texte[i + 1] == "{":
            masque[i] = False
            masque[i + 1] = False
            i += 2
            while i < n:
                masque[i] = False
                if texte[i] == "%" and i + 1 < n and texte[i + 1] == "}":
                    masque[i + 1] = False
                    i += 2
                    break
                i += 1
        elif caractere == "%":
            while i < n and texte[i] != "\n":
                masque[i] = False
                i += 1
        elif caractere == "\\" and i + 1 < n and texte[i + 1] in "<>":
            # Soufflets \< et \> : ne jamais les voir comme chevrons.
            masque[i] = False
            masque[i + 1] = False
            i += 2
        elif caractere == "#":
            if i + 1 < n and texte[i + 1] == "\\":
                # Caractère Scheme #\< ou #\( : trois caractères.
                masque[i] = False
                masque[i + 1] = False
                if i + 2 < n:
                    masque[i + 2] = False
                    i += 3
                else:
                    i += 2
            else:
                suivant = i + 1
                if suivant < n and texte[suivant] in "'`,":
                    suivant += 1
                if suivant < n and texte[suivant] == "(":
                    i = _masquer_expression_scheme(texte, masque, i)
                else:
                    # Littéraux courts (``#f``, ``#t``, ``#0.4``) : intacts.
                    i += 1
        elif caractere in "-^_" and i + 1 < n and texte[i + 1] == ">":
            # Accents ->, ^>, _> : le ``>`` ne ferme pas un <<...>>.
            masque[i] = False
            masque[i + 1] = False
            i += 2
        else:
            i += 1
    return masque


def _texte_code(texte: str, masque: list[bool]) -> str:
    """Copie de même longueur où chaînes/commentaires deviennent ``\\x00``."""

    return "".join(
        caractere if masque[i] else "\x00"
        for i, caractere in enumerate(texte)
    )


def _profondeur_accolades(code: str, position: int) -> int:
    """Profondeur d'accolades ``{``/``}`` en code avant ``position``."""

    profondeur = 0
    for index in range(min(position, len(code))):
        caractere = code[index]
        if caractere == "{":
            profondeur += 1
        elif caractere == "}":
            if profondeur > 0:
                profondeur -= 1
    return profondeur


def _dans_markup(code: str, position: int) -> bool:
    """Vrai si ``position`` tombe dans un bloc ``\\markup``/``\\markuplist``."""

    n = len(code)
    for correspondance in _RE_MARKUP.finditer(code):
        if correspondance.start() >= position:
            break
        # Ne consommer après ``\markup`` que des espaces et des commandes
        # simples : ``\markup \italic "Reprise"`` n'a pas de bloc ``{ ... }``
        # et ne doit pas capter un ``{`` ultérieur (``\book { \score ... }``).
        curseur = correspondance.end()
        while curseur < n:
            while curseur < n and code[curseur].isspace():
                curseur += 1
            commande = re.match(r"\\[A-Za-z][A-Za-z0-9-]*", code[curseur:])
            if commande is None:
                break
            if curseur == position and commande.group(0) == "\\score":
                return True
            curseur += commande.end()
        if curseur >= n or code[curseur] != "{":
            continue
        # Fermeture équilibrée du bloc ``\markup { ... }`` (les accolades
        # masquées valent ``\x00``).
        ouvrante = curseur
        profondeur = 0
        index = ouvrante
        while index < n:
            caractere = code[index]
            if caractere == "{":
                profondeur += 1
            elif caractere == "}":
                profondeur -= 1
                if profondeur == 0:
                    break
            index += 1
        if ouvrante < position < index:
            return True
    return False


def _layout_et_midi_directs(
    texte: str, masque: list[bool], ouvrante: int, fermante: int
) -> tuple[bool, bool]:
    """Détecte ``\\layout``/``\\midi`` directement dans le corps d'un score."""

    has_layout = False
    has_midi = False
    code = _texte_code(texte, masque)
    index = ouvrante + 1
    while index < fermante:
        caractere = code[index]
        if caractere == "{":
            fin = _apparier_accolades(texte, masque, index)
            index = fin + 1 if fin >= 0 else index + 1
            continue
        if caractere == "<" and index + 1 < fermante and code[index + 1] == "<":
            fin = _apparier_chevrons(texte, masque, index)
            index = fin + 2 if fin >= 0 else index + 2
            continue
        if caractere == "\\":
            commande = re.match(r"\\[A-Za-z][A-Za-z0-9-]*", code[index:])
            if commande is not None:
                nom = commande.group(0)
                if nom == "\\layout":
                    has_layout = True
                elif nom == "\\midi":
                    has_midi = True
                index += commande.end()
                continue
        index += 1
    return has_layout, has_midi


def _racine_top_level(
    texte: str, masque: list[bool], code: str, position: int
) -> int | None:
    """Début du bloc ``\\book``/``\\bookpart`` top-level englobant ``position``."""

    candidat: int | None = None
    for correspondance in _RE_BOOK.finditer(code):
        if correspondance.start() >= position:
            break
        if _profondeur_accolades(code, correspondance.start()) != 0:
            continue
        ouvrante = code.find("{", correspondance.end())
        if ouvrante < 0:
            continue
        fermante = _apparier_accolades(texte, masque, ouvrante)
        if ouvrante < position < fermante:
            candidat = correspondance.start()
    return candidat


def _debut_ligne_si_vide(texte: str, cible: int) -> int:
    """Recule ``cible`` au début de sa ligne si tout l'espace est vide."""

    debut = texte.rfind("\n", 0, cible) + 1
    return debut if texte[debut:cible].strip() == "" else cible


def _trouver_scores_imprimables(
    texte: str, masque: list[bool], code: str
) -> list[ScoreSpan]:
    """``\\score`` réellement imprimables (hors MIDI seul et ``\\markup``)."""

    scores: list[ScoreSpan] = []
    for correspondance in _RE_SCORE.finditer(code):
        position = correspondance.start()
        if _dans_markup(code, position):
            continue
        ouvrante = code.find("{", correspondance.end())
        if ouvrante < 0:
            continue
        fermante = _apparier_accolades(texte, masque, ouvrante)
        if fermante < 0:
            continue
        has_layout, has_midi = _layout_et_midi_directs(
            texte, masque, ouvrante, fermante
        )
        # Un \score { ... \midi {} } sans \layout n'invoque pas l'engraver
        # d'extraction et ne peut pas recevoir de \new Lyrics imprimable.
        if not (has_layout or not has_midi):
            continue
        if _profondeur_accolades(code, position) == 0:
            insertion = _debut_ligne_si_vide(texte, position)
        else:
            racine = _racine_top_level(texte, masque, code, position)
            insertion = _debut_ligne_si_vide(
                texte, racine if racine is not None else position
            )
        scores.append(
            ScoreSpan(
                debut=position,
                ouvrante=ouvrante,
                fermante=fermante,
                insertion_variable=insertion,
            )
        )
    return scores


def _apparier_accolades(texte: str, masque: list[bool], ouvrante: int) -> int:
    """Index de la ``}`` appariée à la ``{`` en ``ouvrante`` (ou ``-1``)."""

    profondeur = 0
    i = ouvrante
    while i < len(texte):
        if masque[i]:
            caractere = texte[i]
            if caractere == "{":
                profondeur += 1
            elif caractere == "}":
                profondeur -= 1
                if profondeur == 0:
                    return i
        i += 1
    return -1


def _apparier_chevrons(texte: str, masque: list[bool], ouvrante: int) -> int:
    """Index du premier ``>`` fermant le ``<<`` en ``ouvrante`` (ou ``-1``).

    Les accords ``<...>`` sont suivis : dans ``<c e>>`` le premier ``>`` ferme
    l'accord et le second est un accent (il ne ferme pas un ``<<``).
    """

    pile: list[str] = []
    i = ouvrante
    n = len(texte)
    while i < n:
        if not masque[i]:
            i += 1
            continue
        caractere = texte[i]
        if caractere == "<":
            if i + 1 < n and masque[i + 1] and texte[i + 1] == "<":
                pile.append("double")
                i += 2
            else:
                pile.append("simple")
                i += 1
            continue
        if caractere == ">":
            if not pile:
                return -1
            if pile[-1] == "double":
                if i + 1 < n and masque[i + 1] and texte[i + 1] == ">":
                    pile.pop()
                    if not pile:
                        return i
                    i += 2
                    continue
                # Accent isolé : ne ferme pas le bloc simultané.
                i += 1
                continue
            pile.pop()
            if not pile:
                return i
            i += 1
            continue
        i += 1
    return -1


def _staffs_directs(
    texte: str, masque: list[bool], ouverture: int, fermeture: int
) -> list[int]:
    """Positions des ``\\new|\\context Staff`` directement dans un ``<<...>>``."""

    positions: list[int] = []
    pile: list[str] = []
    i = ouverture
    while i < fermeture:
        if not masque[i]:
            i += 1
            continue
        caractere = texte[i]
        if caractere == "{":
            # Sauter le bloc ``{ ... }`` entier : un Staff imbriqué dans une
            # expression séquentielle n'est pas direct dans la simultanéité.
            fin_bloc = _apparier_accolades(texte, masque, i)
            if fin_bloc >= 0:
                i = fin_bloc + 1
            else:
                i += 1
            continue
        if caractere == "<":
            if i + 1 < fermeture and masque[i + 1] and texte[i + 1] == "<":
                pile.append("double")
                i += 2
            else:
                pile.append("simple")
                i += 1
            continue
        if caractere == ">":
            if pile:
                if pile[-1] == "double":
                    if i + 1 < fermeture and masque[i + 1] and texte[i + 1] == ">":
                        pile.pop()
                        i += 2
                        continue
                    i += 1
                    continue
                pile.pop()
            i += 1
            continue
        if len(pile) == 1:
            correspondance = _RE_STAFF.match(texte, i)
            if correspondance is not None:
                positions.append(i)
                i = correspondance.end()
                continue
        i += 1
    return positions


def _sauter_espaces(texte: str, masque: list[bool], i: int) -> int:
    while i < len(texte) and masque[i] and texte[i].isspace():
        i += 1
    return i


def _sauter_chaine(texte: str, i: int) -> int:
    j = i + 1
    while j < len(texte):
        if texte[j] == "\\":
            j += 2
            continue
        if texte[j] == '"':
            return j + 1
        j += 1
    return len(texte)


def _sauter_valeur_nom(texte: str, masque: list[bool], i: int) -> int:
    if i >= len(texte):
        return i
    if texte[i] == '"':
        return _sauter_chaine(texte, i)
    correspondance = re.match(r"[^\s{}<>]+", texte[i:])
    if correspondance is not None:
        return i + correspondance.end()
    return i


def _trouver_bloc_simultane(
    texte: str, masque: list[bool], i: int
) -> tuple[int, int] | None:
    """Bloc ``<<...>>`` d'un contexte (après ``= nom`` et ``\\with { ... }``)."""

    i = _sauter_espaces(texte, masque, i)
    if i < len(texte) and masque[i] and texte[i] == "=":
        i = _sauter_espaces(texte, masque, i + 1)
        i = _sauter_valeur_nom(texte, masque, i)
    i = _sauter_espaces(texte, masque, i)
    if i < len(texte) and masque[i] and texte.startswith("\\with", i):
        i += len("\\with")
        i = _sauter_espaces(texte, masque, i)
        if i < len(texte) and masque[i] and texte[i] == "{":
            fin = _apparier_accolades(texte, masque, i)
            if fin < 0:
                return None
            i = fin + 1
        i = _sauter_espaces(texte, masque, i)
    if i < len(texte) and masque[i] and texte[i] == "{":
        fin = _apparier_accolades(texte, masque, i)
        if fin < 0:
            return None
        j = i + 1
        while j < fin:
            if masque[j] and texte.startswith("<<", j):
                return j, _apparier_chevrons(texte, masque, j)
            j += 1
        return None
    if i + 1 < len(texte) and masque[i] and texte.startswith("<<", i):
        return i, _apparier_chevrons(texte, masque, i)
    return None


def _premier_staff_direct(
    texte: str, masque: list[bool], debut: int, fin: int
) -> int | None:
    """Premier ``\\new|\\context Staff`` hors de tout bloc ``<<...>>``."""

    pile: list[str] = []
    i = debut
    while i < fin:
        if not masque[i]:
            i += 1
            continue
        caractere = texte[i]
        if caractere == "{":
            # Sauter le bloc ``{ ... }`` entier : un Staff imbriqué dans une
            # expression séquentielle n'est pas direct.
            bloc_fin = _apparier_accolades(texte, masque, i)
            if bloc_fin >= 0:
                i = bloc_fin + 1
            else:
                i += 1
            continue
        if caractere == "<":
            if i + 1 < fin and masque[i + 1] and texte[i + 1] == "<":
                pile.append("double")
                i += 2
            else:
                pile.append("simple")
                i += 1
            continue
        if caractere == ">":
            if pile:
                if pile[-1] == "double":
                    if i + 1 < fin and masque[i + 1] and texte[i + 1] == ">":
                        pile.pop()
                        i += 2
                        continue
                    i += 1
                    continue
                pile.pop()
            i += 1
            continue
        if not pile:
            correspondance = _RE_STAFF.match(texte, i)
            if correspondance is not None:
                return i
        i += 1
    return None


def _fin_expression_staff(texte: str, masque: list[bool], position: int) -> int:
    """Fin de l'expression complète d'un ``\\new|\\context Staff ...``."""

    correspondance = _RE_STAFF.match(texte, position)
    if correspondance is None:
        return position
    i = _sauter_espaces(texte, masque, correspondance.end())
    if i < len(texte) and masque[i] and texte[i] == "=":
        i = _sauter_espaces(texte, masque, i + 1)
        i = _sauter_valeur_nom(texte, masque, i)
    i = _sauter_espaces(texte, masque, i)
    if i < len(texte) and masque[i] and texte.startswith("\\with", i):
        i += len("\\with")
        i = _sauter_espaces(texte, masque, i)
        if i < len(texte) and masque[i] and texte[i] == "{":
            fin = _apparier_accolades(texte, masque, i)
            if fin < 0:
                return position
            i = fin + 1
        i = _sauter_espaces(texte, masque, i)
    if i < len(texte) and masque[i]:
        if texte[i] == "{":
            fin = _apparier_accolades(texte, masque, i)
            return fin + 1 if fin >= 0 else position
        if texte.startswith("<<", i):
            fin = _apparier_chevrons(texte, masque, i)
            return fin + 2 if fin >= 0 else position
        if texte[i] == "\\":
            commande = re.match(r"\\[A-Za-z][A-Za-z0-9-]*", texte[i:])
            if commande is not None:
                return i + commande.end()
    return i


def _inserer_ligne_avant(texte: str, position: int, contenu: str) -> str:
    debut = texte.rfind("\n", 0, position) + 1
    i = debut
    while i < len(texte) and texte[i] in " \t":
        i += 1
    indentation = texte[debut:i]
    return texte[:debut] + indentation + contenu + "\n" + texte[debut:]


def _inserer_avant_fermeture(texte: str, position: int, contenu: str) -> str:
    debut = texte.rfind("\n", 0, position) + 1
    prefixe = texte[debut:position]
    if not prefixe.strip():
        return texte[:debut] + prefixe + "  " + contenu + "\n" + texte[debut:]
    return texte[:position] + contenu + " " + texte[position:]


def _inserer_paroles(
    texte: str, staffs: list[int], fermeture: int, contenu: str
) -> str:
    if len(staffs) >= 2:
        return _inserer_ligne_avant(texte, staffs[1], contenu)
    return _inserer_avant_fermeture(texte, fermeture, contenu)


def _injecter_new_lyrics_dans_score(
    texte: str, score: ScoreSpan, nom_variable: str
) -> str:
    """Injecte ``\\new Lyrics { \\<nom> }`` dans le ``\\score`` indiqué.

    Idempotent : si ``\\<nom>`` est déjà référencé dans le corps du ``\\score``
    (hors commentaires et chaînes), le texte est renvoyé inchangé.

    Ordre de priorité : contexte ``PianoStaff``/``GrandStaff`` (paroles entre
    les deux portées), bloc ``<<...>>`` de portées, puis portée unique directe
    (expression enveloppée dans ``<< ... \\new Lyrics { ... } >>``).
    """

    masque = _masque_code(texte)
    code = _texte_code(texte, masque)
    corps_debut, corps_fin = score.ouvrante + 1, score.fermante
    reference = re.compile(r"\\" + re.escape(nom_variable) + r"\b")
    if reference.search(code, corps_debut, corps_fin):
        return texte
    contenu = f"\\new Lyrics {{ \\{nom_variable} }}"

    # Priorité A : PianoStaff / GrandStaff (entre les deux portées).
    piano = _RE_PIANOSTAFF.search(code, corps_debut, corps_fin)
    if piano is not None:
        bloc = _trouver_bloc_simultane(texte, masque, piano.end())
        if bloc is not None:
            ouverture, fermeture = bloc
            if fermeture >= 0:
                staffs = _staffs_directs(texte, masque, ouverture, fermeture)
                if staffs:
                    return _inserer_paroles(texte, staffs, fermeture, contenu)

    # Priorité B : premier <<...>> contenant des Staff directs.
    i = corps_debut
    while True:
        ouverture = code.find("<<", i, corps_fin)
        if ouverture < 0:
            break
        fermeture = _apparier_chevrons(texte, masque, ouverture)
        if fermeture < 0:
            break
        staffs = _staffs_directs(texte, masque, ouverture, fermeture)
        if staffs:
            return _inserer_paroles(texte, staffs, fermeture, contenu)
        i = ouverture + 2

    # Priorité C : portée unique directe.
    staff = _premier_staff_direct(texte, masque, corps_debut, corps_fin)
    if staff is not None:
        fin = _fin_expression_staff(texte, masque, staff)
        if fin > staff:
            return (
                texte[:staff]
                + "<< "
                + texte[staff:fin]
                + " "
                + contenu
                + " >>"
                + texte[fin:]
            )
    return texte


def _injecter_new_lyrics(texte: str, nom_variable: str) -> str:
    """Injecte ``\\new Lyrics { \\<nom> }`` dans le premier score imprimable."""

    masque = _masque_code(texte)
    code = _texte_code(texte, masque)
    scores = _trouver_scores_imprimables(texte, masque, code)
    if not scores:
        return texte
    return _injecter_new_lyrics_dans_score(texte, scores[0], nom_variable)


def _absorber_entete(texte: str, debut: int) -> int:
    """Recule ``debut`` au-dessus de l'en-tête commenté d'un bloc généré."""

    prefixe = texte[:debut]
    lignes = prefixe.splitlines(keepends=True)
    if (
        len(lignes) >= 2
        and lignes[-1].strip() == ENTETE_GENERE[1]
        and lignes[-2].strip() == ENTETE_GENERE[0]
    ):
        return debut - len(lignes[-1]) - len(lignes[-2])
    return debut


def _definitions_lyricmode(
    texte: str, masque: list[bool]
) -> list[tuple[int, int, str]]:
    """Définitions ``nom = \\lyricmode { ... }`` : ``(début, fin, nom)``."""

    motif = re.compile(
        r"(?m)^[ \t]*([A-Za-z_][A-Za-z0-9_]*)[ \t]*=[ \t]*\\lyricmode\b"
    )
    definitions: list[tuple[int, int, str]] = []
    for correspondance in motif.finditer(texte):
        if not masque[correspondance.start()]:
            continue
        debut_bloc, fin_bloc = _fin_definition(texte, correspondance.start())
        if debut_bloc < 0:
            continue
        definitions.append(
            (correspondance.start(), fin_bloc, correspondance.group(1))
        )
    return definitions


def _renommer_variable(texte: str, ancien: str, nouveau: str) -> str:
    """Renomme une définition ``\\lyricmode`` et toutes ses références."""

    masque = _masque_code(texte)
    code = _texte_code(texte, masque)
    edits: list[tuple[int, int, str]] = []
    for debut, _fin, nom in _definitions_lyricmode(texte, masque):
        if nom != ancien:
            continue
        ligne = texte.rfind("\n", 0, debut) + 1
        index = ligne
        while index < len(texte) and texte[index] in " \t":
            index += 1
        edits.append((index, index + len(ancien), nouveau))
    motif = re.compile(r"\\" + re.escape(ancien) + r"\b")
    for correspondance in motif.finditer(code):
        edits.append(
            (correspondance.start(), correspondance.end(), "\\" + nouveau)
        )
    for debut, fin, remplacement in sorted(edits, reverse=True):
        texte = texte[:debut] + remplacement + texte[fin:]
    return texte


def _inserer_preambule_annotations(
    texte: str,
    noms_variables: Sequence[str],
    couches: Sequence[str],
) -> str:
    """Insère le préambule Scheme/\\layout avant la première variable générée."""

    preambule = ap.construire_preambule_annotations(couches)
    if not preambule:
        return texte
    cibles = set(noms_variables)
    masque = _masque_code(texte)
    positions = [
        _absorber_entete(texte, debut)
        for debut, _fin, nom in _definitions_lyricmode(texte, masque)
        if nom in cibles
    ]
    if positions:
        position = min(positions)
    else:
        motif_version = re.compile(r"(?m)^[ \t]*\\version[^\n]*(?:\n|$)")
        correspondance = motif_version.search(texte)
        position = correspondance.end() if correspondance is not None else 0
    return texte[:position] + preambule.rstrip("\n") + "\n\n" + texte[position:]


def _generer_lilycore_multi(
    texte: str,
    blocs: Sequence[tuple[str, str]],
    version: str,
) -> str:
    """Injecte une variable ``\\lyricmode`` par ``\\score`` imprimable.

    Phase 1 : garantir que chaque score référence sa variable (réutilisation
    d'une définition déjà exclusive à ce score, sinon ``\\new Lyrics``).
    Phase 2 : remplacer ou insérer les définitions au top-level, puis appliquer
    toutes les éditions par offset décroissant (idempotence octet par octet).
    """

    # 0) Retirer un éventuel préambule d'annotations généré précédemment.
    texte = ap.retirer_preambule_annotations(texte)

    # 1) \\version en tête si absent (identique au chemin mono-score).
    motif_version = re.compile(r"(?m)^[ \t]*\\version[^\n]*(?:\n|$)")
    correspondance = motif_version.search(texte)
    if correspondance is None:
        texte = f'\\version "{version}"\n' + texte

    masque = _masque_code(texte)
    code = _texte_code(texte, masque)
    scores = _trouver_scores_imprimables(texte, masque, code)
    if len(scores) != len(blocs):
        raise ValueError(
            f"{len(blocs)} mouvement(s) extrait(s) mais {len(scores)} "
            "\\score imprimable(s) trouvé(s) : génération multi-score impossible"
        )

    # Noms de variables déjà réservés par les mouvements extraits : ne jamais
    # les réutiliser comme source de renommage (collision entre mouvements).
    noms_blocs = {nom_bloc for nom_bloc, _ in blocs}

    # Phase 1 (du dernier au premier score : les éditions tardives ne
    # décalent jamais les positions antérieures encore stockées).
    for index in range(len(blocs) - 1, -1, -1):
        nom = blocs[index][0]
        masque = _masque_code(texte)
        code = _texte_code(texte, masque)
        scores = _trouver_scores_imprimables(texte, masque, code)
        score = scores[index]
        reference = re.compile(r"\\" + re.escape(nom) + r"\b")
        if reference.search(code, score.ouvrante + 1, score.fermante):
            continue
        definitions = _definitions_lyricmode(texte, masque)
        autres = [
            autre
            for position, autre in enumerate(scores)
            if position != index
        ]
        candidat: str | None = None
        for _debut, _fin, nom_existant in definitions:
            if nom_existant in noms_blocs:
                continue
            motif = re.compile(r"\\" + re.escape(nom_existant) + r"\b")
            if not motif.search(code, score.ouvrante + 1, score.fermante):
                continue
            exclusif = not any(
                motif.search(code, autre.ouvrante + 1, autre.fermante)
                for autre in autres
            )
            if exclusif:
                candidat = nom_existant
                break
        if candidat is not None:
            texte = _renommer_variable(texte, candidat, nom)
        else:
            texte = _injecter_new_lyrics_dans_score(texte, score, nom)

    # Phase 2 : re-scanner puis éditer par offset décroissant.
    masque = _masque_code(texte)
    code = _texte_code(texte, masque)
    scores = _trouver_scores_imprimables(texte, masque, code)
    if len(scores) != len(blocs):
        raise ValueError(
            f"{len(blocs)} mouvement(s) extrait(s) mais {len(scores)} "
            "\\score imprimable(s) après injection : incohérence interne"
        )
    definitions = {
        nom: (debut, fin)
        for debut, fin, nom in _definitions_lyricmode(texte, masque)
    }

    remplacements: list[tuple[int, int, str]] = []
    insertions: dict[int, list[tuple[int, str]]] = defaultdict(list)
    for index, (nom, bloc) in enumerate(blocs):
        contenu = bloc.rstrip("\n")
        if nom in definitions:
            debut, fin = definitions[nom]
            remplacements.append((_absorber_entete(texte, debut), fin, contenu))
        else:
            insertions[scores[index].insertion_variable].append((index, contenu))

    editions: list[tuple[int, int, str]] = list(remplacements)
    for position, groupes in insertions.items():
        contenu = (
            "\n\n".join(bloc for _index, bloc in sorted(groupes))
            + "\n\n"
        )
        editions.append((position, position, contenu))
    for debut, fin, contenu in sorted(editions, reverse=True):
        texte = texte[:debut] + contenu + texte[fin:]
    couches = ap.couches_requises_pour_blocs([bloc for _nom, bloc in blocs])
    texte = _inserer_preambule_annotations(
        texte, [nom for nom, _bloc in blocs], couches
    )
    return texte


def generer_lilycore(
    source: str | Path,
    sortie: str | Path,
    bloc_paroles: str | Sequence[tuple[str, str]],
    version: str,
    nom_variable: str = NOM_PAR_DEFAUT,
    *,
    texte_source: str | None = None,
) -> Path:
    """Crée ``<nom>-lilycore.ly`` : source (ou texte migré) + bloc(s) injecté(s).

    ``bloc_paroles`` accepte une chaîne (comportement mono-``\\score``
    historique) ou une séquence ``(nom_variable, bloc)`` pour un fichier
    multi-``\\score``. ``texte_source`` permet d'utiliser la copie migrée par
    ``convert-ly`` au lieu de relire la source. La partition source n'est
    jamais écrasée : refus explicite si ``sortie`` et ``source`` désignent le
    même fichier.
    """

    source = Path(source)
    sortie = Path(sortie)
    if sortie.resolve() == source.resolve():
        raise ValueError(
            f"refus d'écraser la partition source avec la sortie lilycore : {sortie}"
        )

    texte = texte_source if texte_source is not None else _lire_texte_ly(source)
    texte = ap.retirer_preambule_annotations(texte)

    if isinstance(bloc_paroles, str):
        blocs = None
    else:
        blocs = list(bloc_paroles)
        if len(blocs) == 1:
            nom_variable, bloc_paroles = blocs[0]
            blocs = None
        elif not blocs:
            raise ValueError("aucun bloc de paroles fourni")

    if blocs is not None:
        texte = _generer_lilycore_multi(texte, blocs, version)
        sortie.parent.mkdir(parents=True, exist_ok=True)
        with sortie.open("w", encoding="utf-8", newline="\n") as flux:
            flux.write(texte)
        return sortie

    # 1) \\version en tête si absent.
    motif_version = re.compile(r"(?m)^[ \t]*\\version[^\n]*(?:\n|$)")
    correspondance = motif_version.search(texte)
    if correspondance is None:
        texte = f'\\version "{version}"\n' + texte
        insertion_version = len(f'\\version "{version}"\n')
    else:
        insertion_version = correspondance.end()

    # Analyse lexicale de référence : chaînes, commentaires et constructions
    # Scheme deviennent transparents pour détecter ``\lyricmode`` et ``\score``.
    masque = _masque_code(texte)
    code = _texte_code(texte, masque)

    # 2) Choisir le bloc \\lyricmode à remplacer : de préférence non vide et
    #    utilisé plus loin dans le fichier.
    motif_lyricmode = re.compile(
        r"(?m)^[ \t]*([A-Za-z_][A-Za-z0-9_]*)[ \t]*=[ \t]*\\lyricmode\b"
    )
    candidats: list[tuple[int, int, str, bool]] = []
    for m in motif_lyricmode.finditer(texte):
        if not masque[m.start()]:
            # Définition entièrement commentée (dans un bloc ``%{ ... %}``).
            continue
        debut_bloc, fin_bloc = _fin_definition(texte, m.start())
        if debut_bloc < 0:
            continue
        bloc = texte[debut_bloc:fin_bloc]
        candidats.append((m.start(), fin_bloc, m.group(1), _contenu_non_vide(bloc)))

    choisi: tuple[int, int, str, bool] | None = None
    if candidats:
        avec_contenu = [c for c in candidats if c[3]]
        pool = avec_contenu or candidats
        for candidat in pool:
            _, fin_bloc, nom, _ = candidat
            reste = texte[fin_bloc:]
            if re.search(r"\\" + re.escape(nom) + r"\b", reste):
                choisi = candidat
                break
        if choisi is None:
            choisi = pool[0]

    bloc = bloc_paroles.rstrip("\n")
    if choisi is not None:
        debut, fin_bloc, nom, _ = choisi
        # Absorber l'en-tête commenté d'un fichier déjà généré : relancer le
        # script sur sa propre sortie doit produire un fichier identique.
        prefixe = texte[:debut]
        lignes = prefixe.splitlines(keepends=True)
        if (
            len(lignes) >= 2
            and lignes[-1].strip() == ENTETE_GENERE[1]
            and lignes[-2].strip() == ENTETE_GENERE[0]
        ):
            debut -= len(lignes[-1]) + len(lignes[-2])
        texte = texte[:debut] + bloc + texte[fin_bloc:]
        if nom != nom_variable:
            texte = re.sub(
                r"\\" + re.escape(nom) + r"\b",
                "\\\\" + nom_variable,
                texte,
            )
    else:
        # Aucun bloc existant : insérer avant le premier ``\score`` imprimable
        # (au top-level, donc avant un éventuel ``\book``), ou après le
        # ``\version`` s'il n'y a aucun score imprimable.
        imprimables = _trouver_scores_imprimables(texte, masque, code)
        if imprimables:
            position = imprimables[0].insertion_variable
        else:
            position = insertion_version
        texte = texte[:position] + bloc + "\n\n" + texte[position:]

    # 3) Utiliser les paroles dans le \\score (idempotent).
    texte = _injecter_new_lyrics(texte, nom_variable)

    # 4) Injecter le préambule d'annotations uniquement si au moins une couche
    #    est effectivement utilisée dans le bloc généré.
    couches = ap.couches_requises_pour_blocs([bloc_paroles])
    texte = _inserer_preambule_annotations(texte, [nom_variable], couches)

    sortie.parent.mkdir(parents=True, exist_ok=True)
    with sortie.open("w", encoding="utf-8", newline="\n") as flux:
        flux.write(texte)
    return sortie


def compiler_partition(chemin_auto: str | Path) -> Compilation:
    """Compile ``<nom>-lilycore.ly`` en PDF (dans son dossier) et contrôle les erreurs."""

    chemin_auto = Path(chemin_auto).resolve()
    try:
        binaire = resoudre_lilypond()
    except RuntimeError as exc:
        return Compilation(ok=False, sortie=str(exc), code_retour=2)

    processus = subprocess.run(
        [
            str(binaire.lilypond),
            "-o",
            str(chemin_auto.with_suffix("")),
            chemin_auto.name,
        ],
        cwd=str(chemin_auto.parent),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        # Sous ``pythonw.exe`` (interface graphique), aucune console ne doit
        # clignoter pour le sous-processus LilyPond.
        creationflags=_SUBPROCESS_FLAGS,
    )
    sortie = (processus.stdout or "") + (processus.stderr or "")
    barcheck = bool(re.search(r"barcheck|contr[oô]le de mesure", sortie, re.IGNORECASE))
    glyphe = bool(
        re.search(
            r"(glyph|glyphe|caract[èe]re|font).*(manqu|absent|introuvable|not found)"
            r"|missing.*(glyph|character|font)",
            sortie,
            re.IGNORECASE,
        )
    )
    pdf = chemin_auto.with_suffix(".pdf")
    return Compilation(
        ok=processus.returncode == 0 and not barcheck and not glyphe and pdf.exists(),
        sortie=sortie,
        barcheck=barcheck,
        glyphe_manquant=glyphe,
        pdf=pdf if pdf.exists() else None,
        code_retour=processus.returncode,
    )


# ---------------------------------------------------------------------------
# 6. Rapport
# ---------------------------------------------------------------------------


def _localiser(moment: Fraction, barres: list[Barre]) -> str:
    """Localise un moment (mesure + temps) avec la vraie signature rythmique.

    Utilise le dénominateur de la signature active (``3/8``, ``6/8``, ``2/2``,
    ``3/2``, ``4/4``, ``5/4``…). Sans aucune barre (prélude non mesuré /
    ``\\cadenzaOn`` intégral), renvoie ``hors mesure`` sans jamais diviser par
    zéro.
    """

    if not barres:
        return f"hors mesure (moment {moment})"

    index = bisect_right(barres, moment, key=lambda b: b.moment)
    mesure = index + 1
    # La mesure qui contient ``moment`` s'étend de la barre précédente à la
    # barre suivante. L'extracteur enregistre sur chaque ligne BAR la signature
    # et la longueur de la mesure qui s'achève à cette barre : la signature
    # active est donc celle de la barre suivante (ou de la dernière barre).
    if index > 0:
        debut = barres[index - 1].moment
    else:
        debut = Fraction(0)
    reference = barres[index] if index < len(barres) else barres[-1]

    offset = moment - debut
    den = reference.tsig_den if reference.tsig_den > 0 else 4
    temps = 1 + float(offset) * den
    temps_txt = f"{temps:.6g}"
    return f"mesure {mesure}, temps {temps_txt} (offset {offset})"


def _unissons(extraction: Extraction) -> list[tuple[Fraction, int, int]]:
    par_instant: dict[tuple[Fraction, Fraction, int], list[Note]] = defaultdict(list)
    for note in extraction.notes:
        par_instant[(note.moment, note.grace, note.midi)].append(note)
    resultat = []
    for (moment, _grace, midi), notes in sorted(par_instant.items()):
        if len(notes) > 1:
            resultat.append((moment, midi, len(notes)))
    return resultat


def _notes_et_hauteurs_ornements(
    extraction: Extraction, regles: Regles
) -> tuple[int, list[Note]]:
    """Nombre de notes ornées et hauteurs auxiliaires réellement utilisées."""

    notes_ornees = 0
    hauteurs: list[Note] = []
    for attaque in extraction.attaques:
        accidentelles = _accidentelles_avant(extraction.notes, attaque.moment)
        for note in attaque.notes:
            regle = _regle_ornement(note, regles)
            if regle is None:
                continue
            notes_ornees += 1
            for delta in (regle.principal, *regle.suite):
                hauteurs.append(
                    note_decalee(note, delta, accidentelles)
                )
    return notes_ornees, hauteurs


def _statistiques_rythme(
    evenements: Sequence[Evenement],
) -> tuple[int, int, int]:
    """Compteurs ``(barres, pistes max, silences)`` agrégés sur des événements."""

    barres = sum(len(e.barres_debut) for e in evenements)
    pistes = max((e.pistes_max for e in evenements), default=0)
    silences = sum(len(e.silences) for e in evenements)
    return barres, pistes, silences


def _ligne_rapport_rythme(
    evenements: Sequence[Evenement], rythme: bool
) -> str:
    """Ligne de synthèse de la couche « rythme » pour le rapport texte."""

    if not rythme:
        return "Indications rythmiques : désactivées"
    barres, pistes, silences = _statistiques_rythme(evenements)
    return (
        f"Indications rythmiques : activées ({barres} barre(s), "
        f"{pistes} piste(s) max, {silences} silence(s))"
    )


def _construire_rapport_multi(
    extraction: Extraction,
    regles: Regles,
    source: str | Path,
    compilation: Compilation | None,
    sortie: str | Path,
    details: Sequence[tuple[str, Extraction, list[Evenement], Fraction]],
    *,
    agrements: bool,
    ornements: bool,
    inverser_armure: bool,
    rythme: bool = True,
) -> str:
    """Rapport d'un fichier multi-``\\score`` (totaux + résumé par mouvement)."""

    lignes: list[str] = []
    lignes.append("=== Génération de paroles LilyPond ===")
    lignes.append(f"Source            : {source}")
    lignes.append(f"Sortie            : {sortie}")
    lignes.append(f"Version LilyPond  : {extraction.version or 'inconnue'}")
    migration = extraction.migration
    if migration is not None:
        vorigine = _tuple_version(migration.version_origine)
        if vorigine is not None and vorigine >= VERSION_LILYPOND_MIN:
            etat_migration = (
                f"déjà {migration.version_origine} (aucune conversion)"
            )
        elif migration.convertie:
            depart = migration.version_origine or migration.version_estimee
            if migration.version_origine:
                etat_migration = (
                    f"convert-ly {migration.version_origine} → "
                    f"{migration.version_cible}"
                )
            elif migration.version_estimee:
                etat_migration = (
                    "\\version absent (convert-ly depuis "
                    f"{migration.version_estimee}) → {migration.version_cible}"
                )
            else:
                etat_migration = f"convert-ly → {migration.version_cible}"
        elif migration.version_estimee:
            etat_migration = (
                "\\version absent (estimée "
                f"{migration.version_estimee}, aucune conversion)"
            )
        else:
            etat_migration = "\\version absent (aucune conversion)"
        inclusions = [
            fichier
            for fichier in migration.fichiers_convertis
            if _cle_chemin(fichier) != _cle_chemin(source)
        ]
        if inclusions:
            etat_migration += (
                f", {len(inclusions)} inclusion(s) convertie(s)"
            )
        if migration.partielle:
            etat_migration += " [PARTIELLE]"
        lignes.append(f"Migration         : {etat_migration}")
    lignes.append(
        "Extraction        : "
        + ("cache utilisée" if extraction.cache_utilise else "extraction fraîche")
    )
    lignes.append(
        "Agréments         : "
        + ("affichés (petit exposant bas)" if agrements else "masqués (\\grace skip)")
    )
    total_ornees = 0
    hauteurs_par_mouvement: list[list[Note]] = []
    for _nom, mouvement, _evs, _fin in details:
        if ornements:
            notes_ornees, hauteurs = _notes_et_hauteurs_ornements(
                mouvement, regles
            )
            total_ornees += notes_ornees
            hauteurs_par_mouvement.append(hauteurs)
        else:
            hauteurs_par_mouvement.append([])
    if ornements:
        if total_ornees:
            lignes.append(
                f"Ornements         : activés ({total_ornees} note(s) ornée(s))"
            )
        else:
            lignes.append("Ornements         : activés (aucune note ornée)")
    else:
        lignes.append("Ornements         : désactivés")
    lignes.append(
        "Inversion armure  : "
        + ("activée" if inverser_armure else "désactivée")
    )
    tous_evenements = [ev for _, _, evs, _ in details for ev in evs]
    lignes.append(_ligne_rapport_rythme(tous_evenements, rythme))
    lignes.append(f"Mouvements (\\score): {len(details)}")
    lignes.append(
        f"Notes (têtes)     : {sum(len(m.notes) for _, m, _, _ in details)}"
    )
    lignes.append(
        f"Attaques          : {sum(len(m.attaques) for _, m, _, _ in details)}"
    )
    lignes.append(
        f"Barres |          : {sum(len(m.barres) for _, m, _, _ in details)}"
    )
    lignes.append(
        "Événements paroles: "
        f"{sum(len(evs) for _, _, evs, _ in details)}"
    )
    lignes.append("")
    lignes.append("--- Mouvements ---")
    for nom, mouvement, evs, fin in details:
        lignes.append(
            f"  {nom} : {len(mouvement.notes)} notes, "
            f"{len(mouvement.attaques)} attaques, "
            f"{len(mouvement.barres)} barres, "
            f"{len(evs)} événements, fin {fin}"
        )

    # Hauteurs sans symbole sur l'ensemble des mouvements.
    occurrences: dict[int, tuple[int, Note, int, list[Barre]]] = {}
    for index, (_nom, mouvement, _evs, _fin) in enumerate(details):
        for note in list(mouvement.notes) + hauteurs_par_mouvement[index]:
            midi = _midi_effectif(note, inverser_armure)
            if _resoudre_symbole(note, regles, inverser_armure)[0] is not None:
                continue
            if midi in occurrences:
                nombre, premiere, mouvement_premier, barres_premier = (
                    occurrences[midi]
                )
                if (index, note.moment) < (mouvement_premier, premiere.moment):
                    premiere = note
                    mouvement_premier = index
                    barres_premier = mouvement.barres
                occurrences[midi] = (
                    nombre + 1,
                    premiere,
                    mouvement_premier,
                    barres_premier,
                )
            else:
                occurrences[midi] = (1, note, index, mouvement.barres)
    lignes.append("")
    lignes.append("--- Hauteurs sans symbole ---")
    if not occurrences:
        lignes.append("Aucune.")
    else:
        for midi, (nombre, premiere, index, barres) in sorted(occurrences.items()):
            lignes.append(
                f"  {_nom_francais(premiere)} (MIDI {midi}, "
                f"{_nom_lilypond(premiere)}) : {nombre} occurrence(s), "
                f"première à mouvement {index + 1}, "
                f"{_localiser(premiere.moment, barres)}"
            )

    # Collisions de symboles.
    lignes.append("")
    lignes.append("--- Collisions de symboles ---")
    if not regles.collisions:
        lignes.append("Aucune.")
    else:
        for symbole, midis in regles.collisions:
            lignes.append(f"  {symbole!r} utilisé par MIDI {midis}")

    # Entrées jamais utilisées (union des sources résolues des mouvements).
    utilisees: set[tuple[str | None, int]] = set()
    for index, (_nom, mouvement, _evs, _fin) in enumerate(details):
        for note in list(mouvement.notes) + hauteurs_par_mouvement[index]:
            symbole, source_resolue = _resoudre_symbole(
                note, regles, inverser_armure
            )
            if symbole is not None and source_resolue is not None:
                utilisees.add(source_resolue)
    inutilisees = [
        f"{nom} (MIDI {midi})"
        for midi, nom in regles.entrees
        if (None, midi) not in utilisees
    ]
    inutilisees.extend(
        f"Clef{clef.capitalize()} {nom} (MIDI {midi})"
        for clef, midi, nom in regles.entrees_clef
        if (clef, midi) not in utilisees
    )
    lignes.append("")
    lignes.append("--- Entrées de regles.txt jamais utilisées ---")
    if not inutilisees:
        lignes.append("Aucune.")
    else:
        lignes.append(", ".join(inutilisees))

    # Cas ambigus (unissons et notes d'agrément, mouvement par mouvement).
    lignes.append("")
    lignes.append("--- Cas ambigus ---")
    unissons: list[tuple[int, Fraction, int, int, list[Barre]]] = []
    total_graces = 0
    for index, (_nom, mouvement, _evs, _fin) in enumerate(details):
        for moment, midi, nombre in _unissons(mouvement):
            unissons.append(
                (index, moment, midi, nombre, mouvement.barres)
            )
        total_graces += sum(1 for n in mouvement.notes if n.grace < 0)
    if not unissons and not total_graces and not regles.doublons_hauteurs:
        lignes.append("Aucun.")
    for index, moment, midi, nombre, barres in unissons:
        lignes.append(
            f"  mouvement {index + 1} : unisson simultané MIDI {midi} ×{nombre} "
            f"à {_localiser(moment, barres)} : dédoublonné dans le groupe, "
            "tenu jusqu'au relâchement de la plus longue main"
        )
    if total_graces:
        etat = (
            "affichées en exposant bas"
            if agrements
            else "masquées (\\grace skip)"
        )
        lignes.append(
            f"  notes d'agrément : {total_graces} tête(s), {etat}"
        )
    for message in regles.doublons_hauteurs:
        lignes.append(f"  doublon de hauteur : {message}")

    # Avertissements LilyPond (tous les mouvements + compilation).
    avertissements: list[str] = []
    for _nom, mouvement, _evs, _fin in details:
        avertissements.extend(mouvement.avertissements)
    if compilation is not None:
        avertissements.extend(_avertissements(compilation.sortie))
    vus: list[str] = []
    for message in avertissements:
        if message not in vus:
            vus.append(message)
    lignes.append("")
    lignes.append("--- Avertissements LilyPond ---")
    if not vus:
        lignes.append("Aucun.")
    else:
        for message in vus[:25]:
            lignes.append(f"  {message}")
        if len(vus) > 25:
            lignes.append(f"  … {len(vus) - 25} autre(s)")

    if migration is not None and (
        migration.non_convertis or migration.avertissements
    ):
        lignes.append("")
        lignes.append("--- Avertissements convert-ly ---")
        if migration.non_convertis:
            for sujet in migration.non_convertis:
                lignes.append(f"  Not smart enough to convert {sujet}")
        for message in migration.avertissements[:25]:
            lignes.append(f"  {message}")
        if len(migration.avertissements) > 25:
            lignes.append(
                f"  … {len(migration.avertissements) - 25} autre(s)"
            )

    if compilation is None:
        lignes.append("")
        lignes.append("Compilation       : désactivée (--no-compile)")
    else:
        lignes.append("")
        etat = "SUCCÈS" if compilation.ok else "ÉCHEC"
        lignes.append(f"Compilation       : {etat}")
        if compilation.pdf is not None:
            lignes.append(f"PDF               : {compilation.pdf}")
        if compilation.barcheck:
            lignes.append("  ERREUR : contrôle de mesure (barcheck) en échec")
        if compilation.glyphe_manquant:
            lignes.append("  ERREUR : glyphe/police manquant")
        if not compilation.ok and not (
            compilation.barcheck or compilation.glyphe_manquant
        ):
            lignes.append("  Voir la sortie LilyPond ci-dessus.")
        if not compilation.ok and migration is not None:
            if migration.non_convertis:
                lignes.append(
                    "  convert-ly n'a pas pu convertir : "
                    + ", ".join(migration.non_convertis)
                )
            if migration.partielle:
                lignes.append("  conversion convert-ly partielle")

    return "\n".join(lignes)


def construire_rapport(
    extraction: Extraction,
    regles: Regles,
    source: str | Path,
    evenements: list[Evenement],
    compilation: Compilation | None,
    sortie: str | Path,
    fin_effective: Fraction,
    agrements: bool = False,
    ornements: bool = True,
    inverser_armure: bool = True,
    rythme: bool = True,
    details_scores: (
        Sequence[tuple[str, Extraction, list[Evenement], Fraction]] | None
    ) = None,
) -> str:
    """Rapport bavard, lisible en UTF-8 (Windows inclus)."""

    if details_scores is not None and len(details_scores) > 1:
        return _construire_rapport_multi(
            extraction,
            regles,
            source,
            compilation,
            sortie,
            details_scores,
            agrements=agrements,
            ornements=ornements,
            inverser_armure=inverser_armure,
            rythme=rythme,
        )

    barres = extraction.barres
    notes_ornees, hauteurs_ornements = (0, [])
    if ornements:
        notes_ornees, hauteurs_ornements = _notes_et_hauteurs_ornements(
            extraction, regles
        )
    lignes: list[str] = []
    lignes.append("=== Génération de paroles LilyPond ===")
    lignes.append(f"Source            : {source}")
    lignes.append(f"Sortie            : {sortie}")
    lignes.append(f"Version LilyPond  : {extraction.version or 'inconnue'}")
    migration = extraction.migration
    if migration is not None:
        vorigine = _tuple_version(migration.version_origine)
        if vorigine is not None and vorigine >= VERSION_LILYPOND_MIN:
            etat_migration = (
                f"déjà {migration.version_origine} (aucune conversion)"
            )
        elif migration.convertie:
            depart = migration.version_origine or migration.version_estimee
            if migration.version_origine:
                etat_migration = (
                    f"convert-ly {migration.version_origine} → "
                    f"{migration.version_cible}"
                )
            elif migration.version_estimee:
                etat_migration = (
                    "\\version absent (convert-ly depuis "
                    f"{migration.version_estimee}) → {migration.version_cible}"
                )
            else:
                etat_migration = f"convert-ly → {migration.version_cible}"
        elif migration.version_estimee:
            etat_migration = (
                "\\version absent (estimée "
                f"{migration.version_estimee}, aucune conversion)"
            )
        else:
            etat_migration = "\\version absent (aucune conversion)"
        inclusions = [
            fichier
            for fichier in migration.fichiers_convertis
            if _cle_chemin(fichier) != _cle_chemin(source)
        ]
        if inclusions:
            etat_migration += (
                f", {len(inclusions)} inclusion(s) convertie(s)"
            )
        if migration.partielle:
            etat_migration += " [PARTIELLE]"
        lignes.append(f"Migration         : {etat_migration}")
    lignes.append(
        "Extraction        : "
        + ("cache utilisée" if extraction.cache_utilise else "extraction fraîche")
    )
    lignes.append(
        "Agréments         : "
        + ("affichés (petit exposant bas)" if agrements else "masqués (\\grace skip)")
    )
    if ornements:
        if notes_ornees:
            lignes.append(
                f"Ornements         : activés ({notes_ornees} note(s) ornée(s))"
            )
        else:
            lignes.append("Ornements         : activés (aucune note ornée)")
    else:
        lignes.append("Ornements         : désactivés")
    lignes.append(
        "Inversion armure  : "
        + ("activée" if inverser_armure else "désactivée")
    )
    lignes.append(_ligne_rapport_rythme(evenements, rythme))
    lignes.append(f"Notes (têtes)     : {len(extraction.notes)}")
    lignes.append(f"Attaques          : {len(extraction.attaques)}")
    lignes.append(f"Barres |          : {len(extraction.barres)}")
    lignes.append(f"Événements paroles: {len(evenements)} (fin {fin_effective})")

    # Hauteurs sans symbole (notes écrites + hauteurs auxiliaires d'ornements).
    # La résolution est celle du rendu : règle spécifique de la clef active
    # prioritaire, puis règle générique, inversion d'armure comprise.
    occurrences: dict[int, tuple[int, Note]] = {}
    for note in extraction.notes:
        midi = _midi_effectif(note, inverser_armure)
        if _resoudre_symbole(note, regles, inverser_armure)[0] is not None:
            continue
        if midi in occurrences:
            nombre, premiere = occurrences[midi]
            occurrences[midi] = (nombre + 1, premiere)
        else:
            occurrences[midi] = (1, note)
    for note in hauteurs_ornements:
        midi = _midi_effectif(note, inverser_armure)
        if _resoudre_symbole(note, regles, inverser_armure)[0] is not None:
            continue
        if midi in occurrences:
            nombre, premiere = occurrences[midi]
            if note.moment < premiere.moment:
                premiere = note
            occurrences[midi] = (nombre + 1, premiere)
        else:
            occurrences[midi] = (1, note)
    lignes.append("")
    lignes.append("--- Hauteurs sans symbole ---")
    if not occurrences:
        lignes.append("Aucune.")
    else:
        for midi, (nombre, premiere) in sorted(occurrences.items()):
            lignes.append(
                f"  {_nom_francais(premiere)} (MIDI {midi}, {_nom_lilypond(premiere)}) : "
                f"{nombre} occurrence(s), première à {_localiser(premiere.moment, barres)}"
            )

    # Collisions de symboles.
    lignes.append("")
    lignes.append("--- Collisions de symboles ---")
    if not regles.collisions:
        lignes.append("Aucune.")
    else:
        for symbole, midis in regles.collisions:
            lignes.append(f"  {symbole!r} utilisé par MIDI {midis}")

    # Entrées jamais utilisées (une hauteur utilisée par un ornement compte).
    # Les sources réellement résolues (clef spécifique ou générique) sont
    # collectées sur les notes et les hauteurs d'ornements, cohérentes avec les
    # symboles effectivement rendus (inversion d'armure comprise).
    utilisees: set[tuple[str | None, int]] = set()
    for note in extraction.notes:
        symbole, source = _resoudre_symbole(note, regles, inverser_armure)
        if symbole is not None and source is not None:
            utilisees.add(source)
    for note in hauteurs_ornements:
        symbole, source = _resoudre_symbole(note, regles, inverser_armure)
        if symbole is not None and source is not None:
            utilisees.add(source)
    inutilisees = [
        f"{nom} (MIDI {midi})"
        for midi, nom in regles.entrees
        if (None, midi) not in utilisees
    ]
    inutilisees.extend(
        f"Clef{clef.capitalize()} {nom} (MIDI {midi})"
        for clef, midi, nom in regles.entrees_clef
        if (clef, midi) not in utilisees
    )
    lignes.append("")
    lignes.append("--- Entrées de regles.txt jamais utilisées ---")
    if not inutilisees:
        lignes.append("Aucune.")
    else:
        lignes.append(", ".join(inutilisees))

    # Cas ambigus.
    lignes.append("")
    lignes.append("--- Cas ambigus ---")
    unissons = _unissons(extraction)
    graces = sum(1 for n in extraction.notes if n.grace < 0)
    if (
        not unissons
        and not graces
        and not regles.doublons_hauteurs
    ):
        lignes.append("Aucun.")
    if unissons:
        for moment, midi, nombre in unissons:
            lignes.append(
                f"  unisson simultané MIDI {midi} ×{nombre} à "
                f"{_localiser(moment, barres)} : dédoublonné dans le groupe, "
                "tenu jusqu'au relâchement de la plus longue main"
            )
    if graces:
        etat = "affichées en exposant bas" if agrements else "masquées (\\grace skip)"
        lignes.append(f"  notes d'agrément : {graces} tête(s), {etat}")
    for message in regles.doublons_hauteurs:
        lignes.append(f"  doublon de hauteur : {message}")

    # Avertissements LilyPond.
    avertissements = list(extraction.avertissements)
    if compilation is not None:
        avertissements.extend(_avertissements(compilation.sortie))
    vus: list[str] = []
    for message in avertissements:
        if message not in vus:
            vus.append(message)
    lignes.append("")
    lignes.append("--- Avertissements LilyPond ---")
    if not vus:
        lignes.append("Aucun.")
    else:
        for message in vus[:25]:
            lignes.append(f"  {message}")
        if len(vus) > 25:
            lignes.append(f"  … {len(vus) - 25} autre(s)")

    if migration is not None and (
        migration.non_convertis or migration.avertissements
    ):
        lignes.append("")
        lignes.append("--- Avertissements convert-ly ---")
        if migration.non_convertis:
            for sujet in migration.non_convertis:
                lignes.append(f"  Not smart enough to convert {sujet}")
        for message in migration.avertissements[:25]:
            lignes.append(f"  {message}")
        if len(migration.avertissements) > 25:
            lignes.append(
                f"  … {len(migration.avertissements) - 25} autre(s)"
            )

    if compilation is None:
        lignes.append("")
        lignes.append("Compilation       : désactivée (--no-compile)")
    else:
        lignes.append("")
        etat = "SUCCÈS" if compilation.ok else "ÉCHEC"
        lignes.append(f"Compilation       : {etat}")
        if compilation.pdf is not None:
            lignes.append(f"PDF               : {compilation.pdf}")
        if compilation.barcheck:
            lignes.append("  ERREUR : contrôle de mesure (barcheck) en échec")
        if compilation.glyphe_manquant:
            lignes.append("  ERREUR : glyphe/police manquant")
        if not compilation.ok and not (compilation.barcheck or compilation.glyphe_manquant):
            lignes.append("  Voir la sortie LilyPond ci-dessus.")
        if not compilation.ok and migration is not None:
            if migration.non_convertis:
                lignes.append(
                    "  convert-ly n'a pas pu convertir : "
                    + ", ".join(migration.non_convertis)
                )
            if migration.partielle:
                lignes.append("  conversion convert-ly partielle")

    return "\n".join(lignes)


# ---------------------------------------------------------------------------
# 7. CLI
# ---------------------------------------------------------------------------


def _configurer_stdout() -> None:
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
        sys.stderr.reconfigure(encoding="utf-8", errors="replace")
    except (AttributeError, ValueError):  # pragma: no cover - flux capturé
        pass


def traiter_fichier(
    source: str | Path,
    regles_path: str | Path = REGLE_PAR_DEFAUT,
    sortie_path: str | Path | None = None,
    nom_variable: str = NOM_PAR_DEFAUT,
    compiler: bool = True,
    use_cache: bool = True,
    max_attaques: int | None = None,
    agrements: bool = False,
    ornements: bool = True,
    inverser_armure: bool = True,
    rythme: bool = True,
    options_annotations: OptionsAnnotations | None = None,
    symboles_clef: bool = True,
) -> ResultatExecution:
    """Pipeline complet d'une partition, sans imprimer sur stdout/stderr.

    Variante programmatique de :func:`executer` (utilisée par l'interface
    graphique et le mode lot) : renvoie un :class:`ResultatExecution` au lieu
    d'un code de sortie, capture les erreurs attendues et le refus d'écraser la
    source. L'unique installation LilyPond 2.26.0+ est résolue automatiquement
    et réutilisée (cache) pour l'extraction et la compilation.
    """

    opts_ann = (
        options_annotations
        if options_annotations is not None
        else OptionsAnnotations(rythme=rythme)
    )
    rythme_effectif = opts_ann.rythme

    source = Path(source)
    if sortie_path is None:
        sortie_path = source.with_name(source.stem + "-lilycore.ly")
    sortie_path = Path(sortie_path)
    if sortie_path.resolve() == source.resolve():
        return ResultatExecution(
            source=source,
            sortie=sortie_path,
            pdf=None,
            code=2,
            rapport="",
            erreur=(
                "refus d'écraser la partition source avec la sortie lilycore : "
                f"{sortie_path}"
            ),
        )

    try:
        regles = charger_regles(regles_path)
        extraction = extraire_evenements(source, use_cache=use_cache)
        mouvements = extraction.extractions_scores
        details: list[tuple[str, Extraction, list[Evenement], Fraction]] = []
        blocs: list[tuple[str, str]] = []
        for index, mouvement in enumerate(mouvements):
            nom = nom_variable_score(nom_variable, index, len(mouvements))
            evenements_m, fin_m = construire_evenements(
                mouvement,
                regles,
                max_attaques=max_attaques,
                agrements=agrements,
                ornements=ornements,
                inverser_armure=inverser_armure,
                options_annotations=opts_ann,
                symboles_clef=symboles_clef,
            )
            details.append((nom, mouvement, evenements_m, fin_m))
            blocs.append((nom, rendre_paroles(evenements_m, mouvement, nom)))
        evenements = details[0][2]
        fin_effective = details[0][3]
        generer_lilycore(
            source,
            sortie_path,
            blocs[0][1] if len(blocs) == 1 else blocs,
            extraction.version,
            nom_variable,
            texte_source=(
                extraction.migration.texte
                if extraction.migration is not None
                else None
            ),
        )
        compilation = compiler_partition(sortie_path) if compiler else None
        rapport = construire_rapport(
            extraction,
            regles,
            source,
            evenements,
            compilation,
            sortie_path,
            fin_effective,
            agrements=agrements,
            ornements=ornements,
            inverser_armure=inverser_armure,
            rythme=rythme_effectif,
            details_scores=details if len(details) > 1 else None,
        )
        code = 1 if compilation is not None and not compilation.ok else 0
        return ResultatExecution(
            source=source,
            sortie=sortie_path,
            pdf=compilation.pdf if compilation is not None else None,
            code=code,
            rapport=rapport,
            compilation=compilation,
        )
    except (ValueError, FileNotFoundError, RuntimeError, OSError) as exc:
        return ResultatExecution(
            source=source,
            sortie=sortie_path,
            pdf=None,
            code=2,
            rapport="",
            erreur=str(exc),
        )


def executer(
    source: str | Path,
    regles_path: str | Path = REGLE_PAR_DEFAUT,
    sortie_path: str | Path | None = None,
    nom_variable: str = NOM_PAR_DEFAUT,
    compiler: bool = True,
    use_cache: bool = True,
    max_attaques: int | None = None,
    agrements: bool = False,
    ornements: bool = True,
    inverser_armure: bool = True,
    rythme: bool = True,
    options_annotations: OptionsAnnotations | None = None,
    symboles_clef: bool = True,
) -> int:
    """Pipeline complet ; renvoie le code de sortie (0 succès, 1 compilation, 2 erreur)."""

    resultat = traiter_fichier(
        source=source,
        regles_path=regles_path,
        sortie_path=sortie_path,
        nom_variable=nom_variable,
        compiler=compiler,
        use_cache=use_cache,
        max_attaques=max_attaques,
        agrements=agrements,
        ornements=ornements,
        inverser_armure=inverser_armure,
        rythme=rythme,
        options_annotations=options_annotations,
        symboles_clef=symboles_clef,
    )
    if resultat.rapport:
        print(resultat.rapport)
    if resultat.erreur:
        print(f"ERREUR : {resultat.erreur}", file=sys.stderr)
    return resultat.code


# ---------------------------------------------------------------------------
# 8. Collecte multi-fichiers / dossiers (mode lot et interface graphique)
# ---------------------------------------------------------------------------


def nettoyer_entree(entree: str | Path) -> str:
    """Nettoie une entrée texte (espaces + guillemets Windows encadrants).

    Sous Windows, « Copier en tant que chemin d'accès » produit
    ``"C:\\\\dossier\\\\fichier.ly"`` : les guillemets doubles ou simples
    encadrants sont retirés.
    """

    texte = str(entree).strip()
    while (
        len(texte) >= 2
        and texte[0] == texte[-1]
        and texte[0] in ('"', "'")
    ):
        texte = texte[1:-1].strip()
    return texte


def _motif_ignore(chemin: Path) -> str | None:
    """Motif explicite si la partition ne doit pas être traitée, sinon ``None``."""

    try:
        if chemin.resolve() == EXTRACTEUR.resolve():
            return "extracteur extract_events.ly"
    except OSError:  # pragma: no cover - défensif (chemin inaccessible)
        pass
    if chemin.name.lower().endswith("-lilycore.ly"):
        return "fichier généré *-lilycore.ly"
    return None


def _dans_sous_dossier_cache(dossier: Path, fichier: Path) -> bool:
    """Vrai si ``fichier`` est sous un sous-dossier caché (ex. ``.git``)."""

    try:
        relatif = fichier.relative_to(dossier)
    except ValueError:  # pragma: no cover - défensif
        return False
    return any(partie.startswith(".") for partie in relatif.parts[:-1])


def collecter_partitions(
    entrees: Iterable[str | Path], recursif: bool = False
) -> CollectePartitions:
    """Résout des entrées (fichiers, dossiers, texte collé) en partitions ``.ly``.

    Les fichiers ``*-lilycore.ly`` (déjà générés) et l'extracteur
    ``extract_events.ly`` sont ignorés avec un motif explicite, ainsi que les
    sous-dossiers cachés en mode récursif. Les doublons sont éliminés sur
    ``resolve()`` en conservant l'ordre d'apparition.
    """

    collecte = CollectePartitions()
    vus: set[Path] = set()

    def ajouter(chemin: Path) -> None:
        cle = chemin.resolve()
        if cle in vus:
            return
        vus.add(cle)
        collecte.fichiers.append(chemin)

    for brute in entrees:
        texte = nettoyer_entree(brute)
        if not texte:
            collecte.erreurs.append((texte, "chemin vide"))
            continue
        chemin = Path(texte)
        if not chemin.exists():
            collecte.erreurs.append((texte, "chemin introuvable"))
            continue
        if chemin.is_file():
            if chemin.suffix.lower() != ".ly":
                collecte.ignores.append((chemin, "extension non .ly"))
                continue
            motif = _motif_ignore(chemin)
            if motif is not None:
                collecte.ignores.append((chemin, motif))
                continue
            ajouter(chemin)
            continue
        if chemin.is_dir():
            candidats = sorted(
                chemin.rglob("*.ly") if recursif else chemin.glob("*.ly")
            )
            eligibles = 0
            for candidat in candidats:
                if not candidat.is_file():
                    continue
                if recursif and _dans_sous_dossier_cache(chemin, candidat):
                    continue
                eligibles += 1
                motif = _motif_ignore(candidat)
                if motif is not None:
                    collecte.ignores.append((candidat, motif))
                    continue
                ajouter(candidat)
            if eligibles == 0:
                collecte.ignores.append(
                    (chemin, "aucun fichier .ly éligible")
                )
            continue
        collecte.erreurs.append((texte, "ni fichier ni dossier"))

    return collecte


def _afficher_collecte(collecte: CollectePartitions) -> None:
    """Affiche erreurs et ignorés de la collecte (mode lot, flux console)."""

    for texte, motif in collecte.erreurs:
        print(f"ERREUR : entrée invalide {texte!r} : {motif}", file=sys.stderr)
    for chemin, motif in collecte.ignores:
        print(f"IGNORÉ : {chemin} ({motif})", file=sys.stderr)


def main(argv: list[str] | None = None) -> int:
    _configurer_stdout()
    parseur = argparse.ArgumentParser(
        description="Génère les paroles \\lyricmode d'une ou plusieurs partitions LilyPond."
    )
    parseur.add_argument(
        "partition",
        nargs="+",
        help="partition(s) LilyPond source (.ly) ou dossier(s)",
    )
    parseur.add_argument(
        "--regles",
        default=str(REGLE_PAR_DEFAUT),
        help="fichier de règles maison (défaut : regles.txt)",
    )
    parseur.add_argument(
        "--sortie",
        default=None,
        help="fichier généré (défaut : <nom>-lilycore.ly à côté de la source ; "
        "interdit en mode lot)",
    )
    parseur.add_argument(
        "--nom-variable",
        default=NOM_PAR_DEFAUT,
        help="nom de la variable \\lyricmode générée",
    )
    parseur.add_argument("--no-compile", action="store_true", help="ne pas compiler")
    parseur.add_argument("--no-cache", action="store_true", help="ignorer le cache")
    parseur.add_argument(
        "--max-attaques",
        type=int,
        default=None,
        metavar="N",
        help="ne générer que les N premières attaques (débogage)",
    )
    parseur.add_argument(
        "--agrements",
        action=argparse.BooleanOptionalAction,
        default=False,
        help="afficher les notes d'agrément en petit exposant bas (défaut : masquées)",
    )
    parseur.add_argument(
        "--ornements",
        action=argparse.BooleanOptionalAction,
        default=True,
        help="appliquer les règles ornement.<nom> de regles.txt (défaut : activé)",
    )
    parseur.add_argument(
        "--inverser-armure",
        action=argparse.BooleanOptionalAction,
        default=True,
        help="inverser les symboles selon l'armure (défaut : activé)",
    )
    parseur.add_argument(
        "--rythme",
        action=argparse.BooleanOptionalAction,
        default=True,
        help="afficher les indications rythmiques (pistes et barres) sur la ligne de paroles (défaut : activé)",
    )
    parseur.add_argument(
        "--symboles-clef",
        action=argparse.BooleanOptionalAction,
        default=True,
        help="colorer les symboles issus de ClefFa/ClefSol et afficher en exposant le symbole de l'autre clef (défaut : activé)",
    )
    parseur.add_argument(
        "--recursif",
        action="store_true",
        help="pour un dossier : inclure les sous-dossiers",
    )
    args = parseur.parse_args(argv)

    # Cas mono-fichier strict : comportement historique inchangé (dont --sortie).
    unique = len(args.partition) == 1
    if unique and not Path(nettoyer_entree(args.partition[0])).is_dir():
        return executer(
            source=args.partition[0],
            regles_path=args.regles,
            sortie_path=args.sortie,
            nom_variable=args.nom_variable,
            compiler=not args.no_compile,
            use_cache=not args.no_cache,
            max_attaques=args.max_attaques,
            agrements=args.agrements,
            ornements=args.ornements,
            inverser_armure=args.inverser_armure,
            rythme=args.rythme,
            symboles_clef=args.symboles_clef,
        )

    if args.sortie is not None:
        print(
            "ERREUR : --sortie n'est pas autorisé en mode lot (plusieurs "
            "entrées ou dossier) : chaque partition génère son propre "
            "<nom>-lilycore.ly.",
            file=sys.stderr,
        )
        return 2

    collecte = collecter_partitions(args.partition, recursif=args.recursif)
    _afficher_collecte(collecte)
    if not collecte.fichiers:
        print(
            "ERREUR : aucune partition .ly éligible à traiter.",
            file=sys.stderr,
        )
        return 2

    comptes = {0: 0, 1: 0, 2: 0}
    pire = 0
    for index, source in enumerate(collecte.fichiers, start=1):
        print("")
        print(
            f"=== [{index}/{len(collecte.fichiers)}] {source.name} "
            f"({source.parent}) ==="
        )
        resultat = traiter_fichier(
            source,
            regles_path=args.regles,
            nom_variable=args.nom_variable,
            compiler=not args.no_compile,
            use_cache=not args.no_cache,
            max_attaques=args.max_attaques,
            agrements=args.agrements,
            ornements=args.ornements,
            inverser_armure=args.inverser_armure,
            rythme=args.rythme,
            symboles_clef=args.symboles_clef,
        )
        if resultat.rapport:
            print(resultat.rapport)
        if resultat.erreur:
            print(f"ERREUR : {source.name} : {resultat.erreur}", file=sys.stderr)
        comptes[resultat.code] = comptes.get(resultat.code, 0) + 1
        pire = max(pire, resultat.code)

    etats = {0: "SUCCÈS", 1: "ÉCHEC DE COMPILATION", 2: "ERREUR"}
    print("")
    print("=== Résumé du lot ===")
    print(f"Partitions traitées : {len(collecte.fichiers)}")
    print(
        f"Succès : {comptes.get(0, 0)} | Échec compilation : "
        f"{comptes.get(1, 0)} | Erreurs : {comptes.get(2, 0)}"
    )
    print(f"Résultat global : {etats.get(pire, 'ERREUR')}")
    return pire


if __name__ == "__main__":
    raise SystemExit(main())
