"""Tests du prototype de génération de paroles LilyPond (@lilypond).

Exécution : ``pytest lilypond/tests/test_generer_paroles.py``
"""

from __future__ import annotations

import re
import subprocess
import sys
from fractions import Fraction
from pathlib import Path

import pytest

RACINE_LILY = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(RACINE_LILY))

import generer_paroles as gp  # noqa: E402

ALLEMANDE = RACINE_LILY / "docs" / "exemple" / "allemande.ly"
PRELUDE2 = RACINE_LILY / "docs" / "exemple" / "prelude2.ly"
PRELUDE8 = RACINE_LILY / "docs" / "exemple" / "prelude8.ly"
FROBERGER = (
    RACINE_LILY
    / "docs"
    / "exemple"
    / "Johann-Jakob-Froberger-1616-1667-Suite-VII-in-E-minor.ly"
)
REGLES = RACINE_LILY / "regles.txt"

try:  # Détection réelle de l'unique LilyPond 2.26.0+ (cache module).
    gp.resoudre_lilypond()
    LILYPOND_DISPO = True
except RuntimeError:
    LILYPOND_DISPO = False

besoin_lilypond = pytest.mark.skipif(
    not LILYPOND_DISPO,
    reason="binaire lilypond 2.26.0+ absent : extraction/compilation non exécutées",
)



# ---------------------------------------------------------------------------
# Fabriques
# ---------------------------------------------------------------------------


def note(
    midi: int,
    notename: int,
    octave: int,
    alteration: Fraction = Fraction(0),
    voice: str = "v",
    staff: str = "s",
    moment: Fraction = Fraction(0),
    duree: Fraction = Fraction(1, 16),
    tied: bool = False,
    grace: Fraction = Fraction(0),
    clef: str = "",
) -> gp.Note:
    return gp.Note(
        moment=moment,
        grace=grace,
        bar_num=1,
        measure_pos=moment,
        voice=voice,
        staff=staff,
        octave=octave,
        notename=notename,
        alteration=alteration,
        midi=midi,
        duree=duree,
        tied=tied,
        son_duree=duree,
        clef=clef,
    )


def note_avec_armure(
    midi: int,
    notename: int,
    octave: int,
    alteration: Fraction = Fraction(0),
    key_alts: dict[int, Fraction] | None = None,
) -> gp.Note:
    n = note(midi, notename, octave, alteration)
    n.key_alts = dict(key_alts or {})
    return n


def valeur_lilypond(texte: str) -> Fraction:
    """Reconstruit la valeur d'une durée LilyPond produite par formater_duree."""

    if "*" in texte:
        base, multiplicateur = texte.split("*", 1)
        valeur = Fraction(1, int(base))
        if "/" in multiplicateur:
            num, den = multiplicateur.split("/", 1)
            valeur *= Fraction(int(num), int(den))
        else:
            valeur *= int(multiplicateur)
        return valeur
    base = texte.rstrip(".")
    points = len(texte) - len(base)
    return Fraction(1, int(base)) * (2 - Fraction(1, 2**points))


@pytest.fixture(scope="session")
def regles_reference() -> gp.Regles:
    return gp.charger_regles(REGLES)


@pytest.fixture(scope="session")
def extraction_reference() -> gp.Extraction:
    if not LILYPOND_DISPO:
        pytest.skip("binaire lilypond absent")
    return gp.extraire_evenements(ALLEMANDE, use_cache=True)


# ---------------------------------------------------------------------------
# 1. Parsing de regles.txt
# ---------------------------------------------------------------------------


def test_charger_regles_parametres_et_symboles(tmp_path: Path) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text(
        "\n".join(
            [
                "# commentaire ignoré",
                "",
                "groupe_debut = [",
                "groupe_fin   = ]",
                "ordre_groupe = aigu_grave",
                'repli        = X{note}Y{sci}',
                "do4  = A",
                "ré3  = -",
                "re2  = .",
                "do#3 = #",
                "mi3  = (",
                "fa3  = )",
                'sol3 = "espace littéral"',
                "sib2 = ⮿",
            ]
        ),
        encoding="utf-8",
    )
    regles = gp.charger_regles(fichier)

    assert regles.groupe_debut == "["
    assert regles.groupe_fin == "]"
    assert regles.ordre_groupe == "aigu_grave"
    assert regles.repli == "X{note}Y{sci}"
    assert regles.silence == "⏚"
    assert regles.symboles[60] == "A"
    assert regles.symboles[50] == "-"  # ré3 et re3
    assert regles.symboles[38] == "."  # ré2
    assert regles.symboles[49] == "#"  # # littéral, pas un commentaire
    assert regles.symboles[52] == "("
    assert regles.symboles[53] == ")"
    assert regles.symboles[55] == "espace littéral"
    assert regles.symboles[46] == "⮿"
    assert regles.collisions == []
    assert regles.doublons_hauteurs == []


def test_charger_regles_enharmoniques_derniere_gagne(tmp_path: Path) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text(
        "\n".join(
            [
                "do#3 = j",
                "réb3 = k",
                "sol3 = j",
                "c'   = C",
                "bes, = B",
                "a,,  = A",
            ]
        ),
        encoding="utf-8",
    )
    regles = gp.charger_regles(fichier)

    # La dernière définition enharmonique gagne, la précédente est signalée.
    assert regles.symboles[49] == "k"
    assert len(regles.doublons_hauteurs) == 1
    assert "réb3" in regles.doublons_hauteurs[0]
    assert "'k'" in regles.doublons_hauteurs[0]
    # Collisions calculées sur les valeurs finales uniquement : "j" n'est plus
    # porté que par sol3 (MIDI 55), aucune collision fantôme avec 49.
    assert all(symbole != "j" for symbole, _ in regles.collisions)
    # Notation LilyPond acceptée en bonus.
    assert regles.symboles[60] == "C"
    assert regles.symboles[46] == "B"
    assert regles.symboles[33] == "A"


def test_charger_regles_doublon_direct_derniere_gagne(tmp_path: Path) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text(
        "\n".join(["ré2 = i", "ré#2 = 3", "ré2 = s"]),
        encoding="utf-8",
    )
    regles = gp.charger_regles(fichier)

    # Dernière définition non vide conservée pour chaque hauteur MIDI.
    assert regles.symboles[38] == "s"
    assert regles.symboles[39] == "3"
    # Une seule entrée pour MIDI 38 (aucune entrée fantôme « i »).
    midis = [midi for midi, _ in regles.entrees]
    assert midis.count(38) == 1
    assert [(m, n) for m, n in regles.entrees if m == 38] == [(38, "ré2")]
    # Aucune collision fantôme pour l'ancien symbole "i".
    assert all(symbole != "i" for symbole, _ in regles.collisions)
    # Le remplacement est signalé.
    assert len(regles.doublons_hauteurs) == 1
    assert "ré2" in regles.doublons_hauteurs[0]
    assert "'s'" in regles.doublons_hauteurs[0]
    assert "'i'" in regles.doublons_hauteurs[0]


def test_charger_regles_doublon_ligne_vide_n_ecrase_pas(tmp_path: Path) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text("ré2 = i\nré2 =\n", encoding="utf-8")
    regles = gp.charger_regles(fichier)

    # Une ligne vide après une définition non vide est ignorée.
    assert regles.symboles[38] == "i"
    assert regles.doublons_hauteurs == []


def test_charger_regles_suffixe_mg_rejete(tmp_path: Path) -> None:
    for contenu in ("la4.mg = x\n", "la4.mg =\n"):
        fichier = tmp_path / "regles.txt"
        fichier.write_text(contenu, encoding="utf-8")
        with pytest.raises(ValueError):
            gp.charger_regles(fichier)


@pytest.mark.parametrize(
    "contenu",
    [
        "ceci n'est pas une règle",
        "do4",
        "= x",
        "ordre_groupe = dièse_grave",
        "zorg4 = X",
        "zorg4 =",
        "la4.mg = x",
        "la4.mg =",
    ],
)
def test_charger_regles_erreurs_explicites(tmp_path: Path, contenu: str) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text(contenu + "\n", encoding="utf-8")
    with pytest.raises(ValueError):
        gp.charger_regles(fichier)


def test_charger_regles_valeurs_vides_ignorees(tmp_path: Path) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text("repli = ✕\ndo4 =\n", encoding="utf-8")
    regles = gp.charger_regles(fichier)

    # Aucune entrée fantôme : ni symbole, ni collision.
    assert regles.symboles == {}
    assert regles.collisions == []
    assert regles.entrees == []

    # La hauteur déclenche le repli et apparaît dans le rapport.
    do4 = note(60, 0, 0)
    assert gp.formater_groupe([do4], regles) == gp.citer_parole("✕")
    extraction = gp.Extraction(
        version="2.24.4",
        end=Fraction(1),
        barres=[],
        notes=[do4],
        attaques=[gp.Attaque(moment=Fraction(0), notes=[do4])],
    )
    rapport = gp.construire_rapport(
        extraction,
        regles,
        "vide.ly",
        [],
        None,
        "vide-lilycore.ly",
        Fraction(1),
    )
    assert "Hauteurs sans symbole" in rapport
    assert "do4" in rapport


def test_charger_regles_espace_explicite_conserve(tmp_path: Path) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text('do4 = " "\n', encoding="utf-8")
    regles = gp.charger_regles(fichier)
    assert regles.symboles[60] == " "


def test_charger_regles_silence_personnalise_et_vide(tmp_path: Path) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text("silence = S\n", encoding="utf-8")
    assert gp.charger_regles(fichier).silence == "S"

    fichier.write_text("silence =\n", encoding="utf-8")
    assert gp.charger_regles(fichier).silence == ""

    fichier.write_text('silence = "⏚"\n', encoding="utf-8")
    assert gp.charger_regles(fichier).silence == "⏚"


def test_charger_regles_ornements(tmp_path: Path) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text(
        "\n".join(
            [
                "ornement.trill = +1 | 0 +1 0",
                "ornement.PRALL = -1 | 0 -1",
                "ornement.mordent =",
                "ornement.turn = +2",
            ]
        )
        + "\n",
        encoding="utf-8",
    )
    regles = gp.charger_regles(fichier)

    assert regles.ornements["trill"] == gp.RegleOrnement("trill", 1, (0, 1, 0))
    assert regles.ornements["prall"] == gp.RegleOrnement("prall", -1, (0, -1))
    assert regles.ornements["turn"] == gp.RegleOrnement("turn", 2, ())
    # Valeur vide = ornement désactivé, aucune entrée fantôme.
    assert "mordent" not in regles.ornements


@pytest.mark.parametrize(
    "contenu",
    [
        "ornement.trill = +1 | 0 x 0",
        "ornement.trill = | 0 +1 0",
        "ornement.trill = +1 | 0 +1 x",
        "ornement. = +1",
    ],
)
def test_charger_regles_ornements_erreurs(
    tmp_path: Path, contenu: str
) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text(contenu + "\n", encoding="utf-8")
    with pytest.raises(ValueError):
        gp.charger_regles(fichier)


def test_regles_fichier_reel_hauteurs_affichables() -> None:
    # ``regles.txt`` est librement édité par l'utilisateur : toute hauteur
    # 33..84 doit produire un symbole affichable, défini ou repli ✕, sans
    # jamais lever d'exception.
    regles = gp.charger_regles(REGLES)

    sans_symbole: list[int] = []
    for midi in range(33, 85):
        rendu = gp.formater_groupe([note(midi, 0, 0)], regles)
        attendu = regles.symboles.get(midi, regles.repli)
        assert rendu == gp.citer_parole(attendu)
        if midi not in regles.symboles:
            sans_symbole.append(midi)

    # Trace des hauteurs actuellement sans symbole, sans compléter regles.txt :
    # la1/la#1/si1 commentés (l.55-57) et do4 générique absent (seules les
    # règles ClefFa/ClefSol do4 existent, l.87-88).
    assert sans_symbole == [33, 34, 35, 60]
    assert all(symbole for symbole in regles.symboles.values())
    assert regles.doublons_hauteurs == []
    assert regles.repli == "✕"
    assert regles.silence == "⏚"
    assert {"trill", "prall"} <= set(regles.ornements)
    assert regles.ornements["trill"] == gp.RegleOrnement("trill", 1, (0, 1, 0))
    assert regles.ornements["prall"] == gp.RegleOrnement("prall", 1, (0, 1, 0))


def test_regles_reelles_repli_croix() -> None:
    # Le repli du fichier réel est la chaîne littérale ✕, sans placeholder ;
    # une hauteur absente des règles l'affiche tel quel.
    regles = gp.charger_regles(REGLES)
    assert regles.repli == "✕"
    absente = note(90, 1, 2)  # hors plage 33..84 couverte par regles.txt
    assert gp._symbole(absente, regles) == "✕"
    assert gp.formater_groupe([absente], regles) == gp.citer_parole("✕")


def test_regles_reelles_nouveaux_symboles() -> None:
    # Trois glyphes imposés par la fiche, lus depuis lilypond/regles.txt réel.
    # Convention du projet (regles.txt l.13) : les hauteurs sont désignées par
    # leur nom, sans MIDI codé en dur dans le test.
    regles = gp.charger_regles(REGLES)
    for nom, attendu in (("ré#3", "❟"), ("sol3", "."), ("ré#4", "❜")):
        midi = gp.normaliser_hauteur(nom)
        assert midi is not None
        assert regles.symboles[midi] == attendu


def test_noms_alterations_lyp_ton_vers_demitons() -> None:
    # (ly:pitch-alteration) est en tons : 1/2 = #, 1 = ##, -1/2 = b, -1 = bb.
    diese = note(61, 0, 0, Fraction(1, 2))  # do#4
    assert gp._nom_francais(diese) == "do#4"
    assert gp._nom_lilypond(diese) == "cis'"

    bemol = note(61, 1, 0, Fraction(-1, 2))  # réb4
    assert gp._nom_francais(bemol) == "réb4"
    assert gp._nom_lilypond(bemol) == "des'"

    double_diese = note(62, 0, 0, Fraction(1))  # do##4
    assert gp._nom_francais(double_diese) == "do##4"
    assert gp._nom_lilypond(double_diese) == "cisis'"

    double_bemol = note(62, 1, 0, Fraction(-1))  # rébb4
    assert gp._nom_francais(double_bemol) == "rébb4"
    assert gp._nom_lilypond(double_bemol) == "deses'"


# ---------------------------------------------------------------------------
# 2. Fonction unique formater_groupe
# ---------------------------------------------------------------------------


def test_formater_groupe_ordre_et_delimiteurs() -> None:
    la3 = note(57, 5, -1)  # a = la3
    do4 = note(60, 0, 0)  # c' = do4
    regles = gp.Regles(symboles={57: "é", 60: "L"})

    assert gp.formater_groupe([la3, do4], regles) == '"(éL)"'
    assert (
        gp.formater_groupe(
            [la3, do4],
            gp.Regles(symboles={57: "é", 60: "L"}, ordre_groupe="aigu_grave"),
        )
        == '"(Lé)"'
    )
    assert (
        gp.formater_groupe(
            [la3, do4],
            gp.Regles(
                symboles={57: "é", 60: "L"}, groupe_debut="[", groupe_fin="]"
            ),
        )
        == '"[éL]"'
    )
    # Une seule hauteur : pas de délimiteurs.
    assert gp.formater_groupe([do4], regles) == '"L"'


def test_formater_groupe_repli_et_echappement() -> None:
    re6 = note(86, 1, 2)  # d''' = ré6
    assert gp.formater_groupe([re6], gp.Regles(repli="?{note}")) == gp.citer_parole(
        "?d'''"
    )
    assert gp.formater_groupe([re6], gp.Regles(repli="X{note}Y{sci}")) == (
        gp.citer_parole("Xd'''Yré6")
    )
    assert gp.formater_groupe(
        [note(60, 0, 0)],
        gp.Regles(symboles={60: 'a\\b"c'}),
    ) == gp.citer_parole('a\\b"c')
    assert gp.citer_parole('a\\b"c') == '"a\\\\b\\"c"'


def test_formater_groupe_ornement_sans_suite_chaine_simple() -> None:
    do4 = note(60, 0, 0)
    do4.ornements = ("turn",)
    regles = gp.Regles(
        symboles={60: "L", 64: "M"},
        ornements={"turn": gp.RegleOrnement("turn", 2, ())},
    )

    # Ornement sans suite : seul le principal est remplacé, aucune markup
    # inutile (chaîne simple citée).
    rendu = gp.formater_groupe([do4], regles)
    assert rendu == gp.citer_parole("M")
    assert "\\markup" not in rendu
    assert "\\lower" not in rendu


def test_formater_groupe_ornement_avec_suite_markup() -> None:
    do4 = note(60, 0, 0)
    do4.ornements = ("trill",)
    regles = gp.Regles(
        symboles={60: "L", 62: "d", 64: "M"},
        ornements={"trill": gp.RegleOrnement("trill", 1, (0, 1, 0))},
    )

    # Suite non vide : markup concat avec exposant bas.
    rendu = gp.formater_groupe([do4], regles)
    assert (
        rendu
        == '\\markup \\concat { "d" \\lower #0.4 \\fontsize #-3 "LdL" }'
    )


# ---------------------------------------------------------------------------
# 2b. Résolution diatonique des ornements
# ---------------------------------------------------------------------------


def test_note_decalee_armure_do_majeur() -> None:
    do4 = note_avec_armure(60, 0, 0)
    re4 = gp.note_decalee(do4, 1)
    assert (re4.octave, re4.notename, re4.midi) == (0, 1, 62)
    assert gp._nom_francais(re4) == "ré4"

    mi4 = note_avec_armure(64, 2, 0)
    fa4 = gp.note_decalee(mi4, 1)
    assert (fa4.notename, fa4.midi) == (3, 65)
    assert gp._nom_francais(fa4) == "fa4"

    si4 = note_avec_armure(71, 6, 0)
    do5 = gp.note_decalee(si4, 1)
    assert (do5.octave, do5.notename, do5.midi) == (1, 0, 72)
    assert gp._nom_francais(do5) == "do5"

    # Descente : do4 -> si3.
    si3 = gp.note_decalee(do4, -1)
    assert (si3.octave, si3.notename, si3.midi) == (-1, 6, 59)


def test_note_decalee_armure_re_mineur() -> None:
    # \key d \minor : si bémol à l'armure, donc la4 -> sib4 (et non si4).
    la4 = note_avec_armure(69, 5, 0, key_alts={6: Fraction(-1, 2)})
    sib4 = gp.note_decalee(la4, 1)
    assert (sib4.notename, sib4.alteration, sib4.midi) == (
        6,
        Fraction(-1, 2),
        70,
    )
    assert gp._nom_francais(sib4) == "sib4"


def test_note_decalee_alteration_accidentelle_meme_mesure() -> None:
    # Un ré# déjà vu dans la mesure impose ré# pour la note supérieure du do.
    do4 = note_avec_armure(60, 0, 0)
    accidentelles = {("s", 1, 0, 1): Fraction(1, 2)}
    re_diese4 = gp.note_decalee(do4, 1, accidentelles)
    assert (re_diese4.alteration, re_diese4.midi) == (Fraction(1, 2), 63)
    assert gp._nom_lilypond(re_diese4) == "dis'"


def test_note_decalee_garde_fou_unisson() -> None:
    # Unisson diminué : montée -> demi-ton ajouté, descente -> demi-ton retiré.
    montee = gp.note_decalee(note_avec_armure(72, 6, 0, Fraction(1, 2)), 1)
    assert montee.midi == 73
    descente = gp.note_decalee(
        note_avec_armure(60, 0, 0),
        -1,
        {("s", 1, -1, 6): Fraction(1, 2)},
    )
    assert (descente.alteration, descente.midi) == (Fraction(0), 59)


# ---------------------------------------------------------------------------
# 2c. Ornement pincé (\mordent) : ``0 | -1 0``
# ---------------------------------------------------------------------------


def _regles_mordent(symboles: dict[int, str]) -> gp.Regles:
    """Règles minimales dédiées au pincé, indépendantes de ``regles.txt``."""

    return gp.Regles(
        symboles=symboles,
        ornements={"mordent": gp.RegleOrnement("mordent", 0, (-1, 0))},
    )


def test_ornement_mordent_do_majeur() -> None:
    # do avec pincé : do principal, si-do en exposant bas.
    do4 = note_avec_armure(60, 0, 0)
    do4.ornements = ("mordent",)
    regles = _regles_mordent({60: "L", 59: "b"})

    assert gp.formater_groupe([do4], regles) == (
        '\\markup \\concat { "L" \\lower #0.4 \\fontsize #-3 "bL" }'
    )


def test_ornement_mordent_respecte_armure() -> None:
    # Fa majeur / Ré mineur : sib à l'armure -> si3 devient sib3.
    do4 = note_avec_armure(60, 0, 0, key_alts={6: Fraction(-1, 2)})
    do4.ornements = ("mordent",)
    regles = _regles_mordent({60: "L", 58: "B"})
    assert gp.formater_groupe([do4], regles, inverser_armure=False) == (
        '\\markup \\concat { "L" \\lower #0.4 \\fontsize #-3 "BL" }'
    )

    # Sol majeur : fa# à l'armure -> la note inférieure du sol est fa#4.
    sol4 = note_avec_armure(67, 4, 0, key_alts={3: Fraction(1, 2)})
    sol4.ornements = ("mordent",)
    regles_sol = _regles_mordent({67: "S", 66: "F"})
    assert gp.formater_groupe([sol4], regles_sol, inverser_armure=False) == (
        '\\markup \\concat { "S" \\lower #0.4 \\fontsize #-3 "FS" }'
    )

    # Inversion active (défaut) : sib3 (58) lit le symbole de si3 (59).
    do4_inv = note_avec_armure(60, 0, 0, key_alts={6: Fraction(-1, 2)})
    do4_inv.ornements = ("mordent",)
    regles_inv = _regles_mordent({60: "L", 59: "b", 58: "B"})
    assert gp.formater_groupe([do4_inv], regles_inv) == (
        '\\markup \\concat { "L" \\lower #0.4 \\fontsize #-3 "bL" }'
    )

    sol4_inv = note_avec_armure(67, 4, 0, key_alts={3: Fraction(1, 2)})
    sol4_inv.ornements = ("mordent",)
    regles_sol_inv = _regles_mordent({67: "S", 65: "f", 66: "F"})
    assert gp.formater_groupe([sol4_inv], regles_sol_inv) == (
        '\\markup \\concat { "S" \\lower #0.4 \\fontsize #-3 "fS" }'
    )


def test_ornement_mordent_alteration_accidentelle_meme_mesure() -> None:
    regles = _regles_mordent({60: "L", 59: "b", 58: "B"})

    # Non-régression (inversion désactivée) : l'accidentelle de la mesure gagne.
    do4 = note_avec_armure(60, 0, 0, key_alts={6: Fraction(-1, 2)})
    do4.ornements = ("mordent",)
    assert gp.formater_groupe(
        [do4],
        regles,
        accidentelles={("s", 1, -1, 6): Fraction(0)},
        inverser_armure=False,
    ) == '\\markup \\concat { "L" \\lower #0.4 \\fontsize #-3 "bL" }'

    do4_b = note_avec_armure(60, 0, 0)
    do4_b.ornements = ("mordent",)
    assert gp.formater_groupe(
        [do4_b],
        regles,
        accidentelles={("s", 1, -1, 6): Fraction(-1, 2)},
        inverser_armure=False,
    ) == '\\markup \\concat { "L" \\lower #0.4 \\fontsize #-3 "BL" }'

    # Inversion active : le si3 bécarre accidentel de Fa majeur lit le sib3 (58).
    do4_nat = note_avec_armure(60, 0, 0, key_alts={6: Fraction(-1, 2)})
    do4_nat.ornements = ("mordent",)
    assert gp.formater_groupe(
        [do4_nat],
        regles,
        accidentelles={("s", 1, -1, 6): Fraction(0)},
    ) == '\\markup \\concat { "L" \\lower #0.4 \\fontsize #-3 "BL" }'

    # Do majeur (armure vide) : le sib3 accidentel reste sib3.
    do4_sib = note_avec_armure(60, 0, 0)
    do4_sib.ornements = ("mordent",)
    assert gp.formater_groupe(
        [do4_sib],
        regles,
        accidentelles={("s", 1, -1, 6): Fraction(-1, 2)},
    ) == '\\markup \\concat { "L" \\lower #0.4 \\fontsize #-3 "BL" }'


def test_ornement_mordent_dans_groupe_multi_notes() -> None:
    # Deux mains/voix simultanées : délimiteurs de groupe, exposant bas sur la
    # seule note ornée.
    do4 = note_avec_armure(60, 0, 0)
    do4.ornements = ("mordent",)
    mi4 = note_avec_armure(64, 2, 0)
    regles = _regles_mordent({60: "L", 59: "b", 64: "M"})

    assert gp.formater_groupe([do4, mi4], regles) == (
        '\\markup \\concat { "(" "L" '
        '\\lower #0.4 \\fontsize #-3 "bL" "M" ")" }'
    )


# ---------------------------------------------------------------------------
# 3. Formatage des durées
# ---------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("duree", "attendu"),
    [
        (Fraction(1), "1"),
        (Fraction(1, 2), "2"),
        (Fraction(1, 4), "4"),
        (Fraction(1, 8), "8"),
        (Fraction(1, 16), "16"),
        (Fraction(1, 32), "32"),
        (Fraction(1, 128), "128"),
        (Fraction(3, 16), "8."),
        (Fraction(3, 8), "4."),
        (Fraction(7, 16), "4.."),
        (Fraction(5, 16), "16*5"),
        (Fraction(1, 12), "8*2/3"),
        (Fraction(1, 3), "2*2/3"),
        (Fraction(1, 6), "4*2/3"),
    ],
)
def test_formater_duree(duree: Fraction, attendu: str) -> None:
    texte = gp.formater_duree(duree)
    assert texte == attendu
    assert valeur_lilypond(texte) == duree


def test_formater_duree_erreur() -> None:
    with pytest.raises(ValueError):
        gp.formater_duree(Fraction(0))


# ---------------------------------------------------------------------------
# 4. Référence allemande et fichier unique -lilycore.ly
# ---------------------------------------------------------------------------


@besoin_lilypond
def test_reference_extraction(extraction_reference: gp.Extraction) -> None:
    extraction = extraction_reference
    assert extraction.version and extraction.version[0].isdigit()
    assert extraction.end == Fraction(13)
    assert len(extraction.barres) == 13
    attendues = [
        Fraction(11, 16),
        Fraction(27, 16),
        Fraction(43, 16),
        Fraction(59, 16),
        Fraction(75, 16),
        Fraction(91, 16),
        Fraction(107, 16),
        Fraction(123, 16),
        Fraction(139, 16),
        Fraction(155, 16),
        Fraction(171, 16),
        Fraction(187, 16),
        Fraction(203, 16),
    ]
    assert extraction.moments_barres == attendues
    assert Fraction(96, 16) not in extraction.moments_barres
    assert len(extraction.attaques) == 210

    liees = [(n.moment, n.midi) for n in extraction.notes if n.tied]
    assert liees == [(Fraction(95, 16), 45), (Fraction(207, 16), 50)]

    attaque_95 = next(a for a in extraction.attaques if a.moment == Fraction(95, 16))
    attaque_207 = next(a for a in extraction.attaques if a.moment == Fraction(207, 16))
    assert 45 not in {n.midi for n in attaque_95.notes}
    assert 33 in {n.midi for n in attaque_95.notes}
    assert 50 not in {n.midi for n in attaque_207.notes}
    assert 38 in {n.midi for n in attaque_207.notes}

    # Triples croches : quatre notes de durée 1/32 (deux groupes de deux).
    assert sum(1 for n in extraction.notes if n.duree == Fraction(1, 32)) == 4


def _symbole_affiche(regles: gp.Regles, midi: int, clef: str = "") -> str:
    """Symbole attendu pour ``midi`` : clef, générique, puis repli (sans KeyError)."""

    if clef in ("fa", "sol"):
        specifiques = regles.symboles_clef.get(clef, {})
        if midi in specifiques:
            return specifiques[midi]
    return regles.symboles.get(midi, regles.repli)


def _parole_attendue(regles: gp.Regles, midis: tuple[int, ...]) -> str:
    """Syllabe attendue, construite depuis les règles (repli compris)."""

    ordre = sorted(midis, reverse=regles.ordre_groupe != "grave_aigu")
    symboles = [_symbole_affiche(regles, midi) for midi in ordre]
    if len(symboles) == 1:
        return gp.citer_parole(symboles[0])
    return gp.citer_parole(
        f"{regles.groupe_debut}{''.join(symboles)}{regles.groupe_fin}"
    )


def _markup_attendu(
    regles: gp.Regles,
    items: list[tuple[int, int, tuple[int, ...] | None]],
) -> str:
    """Markup attendu d'un groupe, construit depuis ``regles.symboles``.

    ``items`` : ``(hauteur écrite, hauteur principale, suite ou None)`` pour
    chaque note de l'attaque ; l'ordre de groupe suit ``regles.ordre_groupe``.
    """

    ordre = sorted(
        items,
        key=lambda item: (
            item[0] if regles.ordre_groupe == "grave_aigu" else -item[0]
        ),
    )
    fragments: list[str] = []
    if len(ordre) > 1:
        fragments.append(gp.citer_parole(regles.groupe_debut))
    for _, principal, suite in ordre:
        fragments.append(gp.citer_parole(_symbole_affiche(regles, principal)))
        if suite is not None:
            fragments.append(
                "\\lower #0.4 \\fontsize #-3 "
                + gp.citer_parole(
                    "".join(_symbole_affiche(regles, midi) for midi in suite)
                )
            )
    if len(ordre) > 1:
        fragments.append(gp.citer_parole(regles.groupe_fin))
    return "\\markup \\concat { " + " ".join(fragments) + " }"


# Hauteurs MIDI exactes des 32 premières attaques d'``allemande.ly`` (structure
# musicale figée, indépendante du contenu éditable de ``regles.txt``).
MIDIS_32_PREMIERES_ATTAQUES: tuple[tuple[int, ...], ...] = (
    (69,),
    (71,),
    (73,),
    (74,),
    (69,),
    (65,),
    (69,),
    (62,),
    (50, 77),
    (53, 76),
    (55, 74),
    (57, 73),
    (52,),
    (49, 69),
    (52,),
    (45,),
    (76,),
    (57, 81),
    (73,),
    (59, 74),
    (79,),
    (62, 77),
    (79,),
    (61, 76),
    (81,),
    (57, 79),
    (81,),
    (62, 77),
    (57,),
    (53, 74),
    (57,),
    (50,),
)


@besoin_lilypond
def test_reference_premieres_32_attaques(
    extraction_reference: gp.Extraction, regles_reference: gp.Regles
) -> None:
    # Structure musicale : hauteurs MIDI exactes et ordre ``grave_aigu``.
    extraites = [
        tuple(n.midi for n in sorted(attaque.notes, key=lambda n: n.midi))
        for attaque in extraction_reference.attaques[:32]
    ]
    assert extraites == list(MIDIS_32_PREMIERES_ATTAQUES)

    evenements, fin = gp.construire_evenements(
        extraction_reference,
        regles_reference,
        ornements=False,
        rythme=False,
        symboles_clef=False,
    )
    attaques = [e.parole for e in evenements if e.est_attaque]
    attendu = [
        _parole_attendue(regles_reference, midis)
        for midis in MIDIS_32_PREMIERES_ATTAQUES
    ]
    assert attaques[:32] == attendu
    assert len(attaques) == 210
    assert fin == Fraction(13)


@besoin_lilypond
def test_reference_allemande_trilles(
    extraction_reference: gp.Extraction, regles_reference: gp.Regles
) -> None:
    evenements, _ = gp.construire_evenements(
        extraction_reference,
        regles_reference,
        ornements=True,
        rythme=False,
        symboles_clef=False,
    )
    paroles = [e.parole for e in evenements if e.est_attaque]

    # Mesure 1 pos 1 : la3 (57) + do#5 (73) \prall -> principal ré5 (74),
    # suite do#5-ré5-do#5.
    assert (
        _markup_attendu(regles_reference, [(57, 57, None), (73, 74, (73, 74, 73))])
        in paroles
    )
    # Mesure 1 pos 13 : do#4 (61) \prall + mi5 (76) -> principal ré4 (62),
    # suite do#4-ré4-do#4.
    assert (
        _markup_attendu(regles_reference, [(61, 62, (61, 62, 61)), (76, 76, None)])
        in paroles
    )
    # Mesure 2 pos 1 : ré4 (62) + fa5 (77) \prall -> principal sol5 (79),
    # suite fa5-sol5-fa5.
    assert (
        _markup_attendu(regles_reference, [(62, 62, None), (77, 79, (77, 79, 77))])
        in paroles
    )


@besoin_lilypond
def test_replis_alterations_manquantes_allemande(
    extraction_reference: gp.Extraction,
) -> None:
    # Règles volontairement vides : le repli doit nommer la vraie hauteur, sans
    # dépendre du contenu (librement éditable) de ``regles.txt``.
    regles_vides = gp.Regles(repli="?{note}")
    attendus = {
        70: "?bes'",  # sib4 (MIDI 70)
        54: "?fis",  # fa#3 (MIDI 54)
        68: "?gis'",  # sol#4 (MIDI 68)
    }
    for midi, attendu in attendus.items():
        premiere = next(n for n in extraction_reference.notes if n.midi == midi)
        assert gp._symbole_manquant(premiere, regles_vides) == attendu

    evenements, _ = gp.construire_evenements(
        extraction_reference, regles_vides, ornements=False
    )
    paroles = " ".join(e.parole or "" for e in evenements if e.est_attaque)
    assert "?bes'" in paroles
    assert "?fis" in paroles
    assert "?gis'" in paroles

    rapport = gp.construire_rapport(
        extraction_reference,
        regles_vides,
        ALLEMANDE,
        evenements,
        None,
        "allemande-lilycore.ly",
        extraction_reference.end,
        ornements=False,
    )
    assert "sib4" in rapport
    assert "fa#3" in rapport
    assert "sol#4" in rapport


@besoin_lilypond
def test_reference_lilycore_single_file(tmp_path: Path) -> None:
    regles = gp.charger_regles(REGLES)
    extraction = gp.extraire_evenements(ALLEMANDE, use_cache=True)
    evenements, fin = gp.construire_evenements(extraction, regles)

    avant = ALLEMANDE.read_text(encoding="utf-8")
    bloc = gp.rendre_paroles(evenements, extraction, "parolesAuto")
    sortie = gp.generer_lilycore(
        ALLEMANDE,
        tmp_path / "allemande-lilycore.ly",
        bloc,
        extraction.version,
        "parolesAuto",
        texte_source=(
            extraction.migration.texte
            if extraction.migration is not None
            else None
        ),
    )

    texte = sortie.read_text(encoding="utf-8")

    # Un unique fichier : aucun -paroles.ly ni -auto.ly, source intacte.
    assert not (tmp_path / "allemande-paroles.ly").exists()
    assert not (tmp_path / "allemande-auto.ly").exists()
    assert ALLEMANDE.read_text(encoding="utf-8") == avant

    assert bloc.count("|") == 13  # une barre par mesure interne
    assert "parolesAuto = \\lyricmode" in texte
    assert f'\\version "{extraction.version}"' in texte
    assert "\\parolesAuto" in texte
    assert "parolesHaut" not in texte
    assert "\\include" not in texte
    assert "parolesBas" in texte
    for intact in ("global =", "mainDroite", "mainGauche", "\\header", "\\layout", "\\midi"):
        assert intact in texte
    assert fin == Fraction(13)

    compilation = gp.compiler_partition(sortie)
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert not compilation.glyphe_manquant
    assert compilation.pdf is not None and compilation.pdf.exists()


def test_generer_lilycore_refuse_ecraser_source(tmp_path: Path) -> None:
    source = tmp_path / "source.ly"
    source.write_text(
        '\\version "2.24.4"\nv = \\lyricmode { "a" }\n\\score { \\new Staff { c\'1 } }\n',
        encoding="utf-8",
    )
    avant = source.read_text(encoding="utf-8")
    bloc = 'parolesAuto = \\lyricmode { "a"1 }\n'
    with pytest.raises(ValueError):
        gp.generer_lilycore(source, source, bloc, "2.24.4")
    assert source.read_text(encoding="utf-8") == avant


def test_executer_refuse_sortie_sur_source(tmp_path: Path) -> None:
    source = tmp_path / "source.ly"
    source.write_text('\\version "2.24.4"\n\\score { \\new Staff { c\'1 } }\n')
    code = gp.executer(
        source,
        regles_path=REGLES,
        sortie_path=source,
        compiler=False,
        use_cache=False,
    )
    assert code == 2
    assert source.read_text(encoding="utf-8").endswith("}\n")


# ---------------------------------------------------------------------------
# 5. Cas limites réellement compilés
# ---------------------------------------------------------------------------


def _ecrire_regles_synthetiques(tmp_path: Path) -> Path:
    """Fichier de règles dédié aux cas limites, indépendant de ``regles.txt``.

    Les tests synthétiques ne doivent pas dépendre des symboles réels (que
    l'utilisateur complète ou modifie librement dans ``lilypond/regles.txt``).
    """

    fichier = tmp_path / "_regles_synthetiques.txt"
    if not fichier.exists():
        fichier.write_text(
            "\n".join(
                [
                    "# Règles synthétiques pour les cas limites.",
                    "groupe_debut = (",
                    "groupe_fin   = )",
                    "ordre_groupe = grave_aigu",
                    "repli        = ?{note}",
                    "do4  = L",
                    "ré4  = d",
                    "mi4  = M",
                    "fa4  = F",
                    "sol4 = S",
                    "la4  = -",
                    "si4  = t",
                    "do5  = R",
                ]
            )
            + "\n",
            encoding="utf-8",
        )
    return fichier


def _generer_et_compiler(
    tmp_path: Path,
    nom: str,
    source_texte: str,
    regles_path: Path | None = None,
    agrements: bool = False,
    inverser_armure: bool = True,
    rythme: bool = True,
    symboles_clef: bool = True,
) -> tuple[gp.Extraction, list[gp.Evenement], gp.Compilation, str, str]:
    source = tmp_path / f"{nom}.ly"
    source.write_text(source_texte, encoding="utf-8")
    if regles_path is None:
        regles_path = _ecrire_regles_synthetiques(tmp_path)
    regles = gp.charger_regles(regles_path)
    extraction = gp.extraire_evenements(source, use_cache=True)
    evenements, _ = gp.construire_evenements(
        extraction,
        regles,
        agrements=agrements,
        inverser_armure=inverser_armure,
        rythme=rythme,
        symboles_clef=symboles_clef,
    )
    bloc = gp.rendre_paroles(evenements, extraction, "parolesAuto")
    sortie = gp.generer_lilycore(
        source,
        tmp_path / f"{nom}-lilycore.ly",
        bloc,
        extraction.version,
        texte_source=(
            extraction.migration.texte
            if extraction.migration is not None
            else None
        ),
    )

    compilation = gp.compiler_partition(sortie)
    return (
        extraction,
        evenements,
        compilation,
        bloc,
        sortie.read_text(encoding="utf-8"),
    )


@besoin_lilypond
def test_cas_silences_initiaux_et_medians(tmp_path: Path) -> None:
    source = r"""\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    r1 |
    r4 c'4 d'4 e'4 |
    f'2. r4 |
    <c' e' g'>1 |
  }
}
"""
    _, evenements, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "silences", source
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    # Les silences totaux reçoivent le symbole configurable (⏚ par défaut).
    assert '"⏚"1' in bloc
    assert '"⏚"4' in bloc
    assert evenements[0].texte == '\\lcFaMax #1 "⏚"1'
    assert any(not e.est_attaque for e in evenements)


@besoin_lilypond
def test_cas_tenue_traversant_une_barre(tmp_path: Path) -> None:
    source = r"""\version "2.24.4"
\score {
  \new Staff {
    \time 2/4
    c'4 c'4 ~ |
    c'4 r4 |
    d'2 |
  }
}
"""
    extraction, evenements, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "tenue", source
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert "|" in bloc
    assert '"⏚"4' in bloc
    assert "\\lcBarStart" not in bloc  # liaison sans attaque intermédiaire
    # La note liée ne ré-attaque pas : une seule attaque sur le do.
    attaques = [e for e in evenements if e.est_attaque]
    assert [str(a.debut) for a in attaques] == ["0", "1/4", "1"]
    assert len([n for n in extraction.notes if n.tied]) == 1


@besoin_lilypond
@pytest.mark.parametrize("agrements", [False, True])
def test_cas_ornements_et_notes_dagrement(
    tmp_path: Path, agrements: bool
) -> None:
    source = r"""\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    \partial 4 c'4 |
    \grace { d'16 e'16 } f'4-\prall ( g'8 ) a'4 b'4 c'8 |
    c'1 |
  }
}
"""
    _, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, f"grace_{agrements}", source, agrements=agrements
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert "\\prall" not in bloc

    if agrements:
        assert '\\markup { \\lower #0.4 \\fontsize #-3 "d" }16' in bloc
        assert '\\markup { \\lower #0.4 \\fontsize #-3 "M" }16' in bloc
        assert "\\grace { \\skip" not in bloc
    else:
        # Deux doubles croches d'agrément = une noire de \skip (aucun texte).
        assert "\\grace { \\skip 8 }" in bloc
        assert "\\lower #0.4" not in bloc
        assert '"d"16' not in bloc
        assert '"M"16' not in bloc


@besoin_lilypond
def test_cas_voix_multiples_mesures_et_accords(tmp_path: Path) -> None:
    source = r"""\version "2.24.4"
\score {
  <<
    \new Staff = "h" <<
      \new Voice = "a" {
        \voiceOne
        \time 3/4 \partial 4 c'4 |
        <c' e'>2 g'4 |
        \time 4/4 <d' f'>1 |
      }
      \new Voice = "b" {
        \voiceTwo
        \partial 4 c'4 |
        c'2. |
        d'2 a'2 |
      }
    >>
  >>
}
"""
    _, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "voix", source
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert "|" in bloc
    # Unisson c' dédoublonné ; accords empilés verticalement sans parenthèses.
    assert '\\lcBand #"sol" #0 "L"' in bloc
    assert "\\markup \\overlay {" in bloc
    assert '"(LM)"' not in bloc
    assert '\\lcBand #"sol" #1' in bloc
    unissons = gp._unissons(
        gp.extraire_evenements(tmp_path / "voix.ly", use_cache=True)
    )
    assert len(unissons) >= 3


@besoin_lilypond
def test_cas_unisson_deux_mains_tenu_jusqu_a_la_plus_longue(
    tmp_path: Path,
) -> None:
    # La main gauche relâche à 1/2, la main droite tient jusqu'à 1 : une seule
    # attaque, aucune coupure/skip prématuré à 1/2.
    source = r"""\version "2.24.4"
\score {
  \new PianoStaff <<
    \new Staff = "haut" { \time 4/4 c'1 }
    \new Staff = "bas"  { c'2 r2 }
  >>
}
"""
    extraction, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "unisson", source
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert bloc.count('"L"') == 1  # unisson dédoublonné une seule fois
    assert '\\lcBand #"sol" #0 "L"' in bloc
    assert "\\skip" not in bloc  # pas de \skip avant le relâchement long

    regles = gp.charger_regles(_ecrire_regles_synthetiques(tmp_path))
    rapport = gp.construire_rapport(
        extraction,
        regles,
        tmp_path / "unisson.ly",
        [],
        compilation,
        tmp_path / "unisson-lilycore.ly",
        extraction.end,
    )
    assert "unisson simultané" in rapport
    assert "plus longue main" in rapport


@besoin_lilypond
def test_cas_hauteur_manquante_collision_et_inutilisee(tmp_path: Path) -> None:
    regles = tmp_path / "regles_test.txt"
    regles.write_text(
        "\n".join(
            [
                "groupe_debut = (",
                "groupe_fin   = )",
                "ordre_groupe = grave_aigu",
                "repli        = ?{note}",
                "do4 = L",
                "ré4 = d",
                "mi4 = M",
                "do5 = L",  # collision avec do4
                "do6 = V",  # jamais utilisée
            ]
        ),
        encoding="utf-8",
    )
    source = r"""\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    d'''4 c'4 d'4 e'4 |
  }
}
"""
    extraction, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "manque", source, regles_path=regles
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert gp.citer_parole("?d'''") in bloc

    regles_chargees = gp.charger_regles(regles)
    rapport = gp.construire_rapport(
        extraction,
        regles_chargees,
        tmp_path / "manque.ly",
        [],
        compilation,
        tmp_path / "manque-lilycore.ly",
        extraction.end,
    )
    assert "Hauteurs sans symbole" in rapport
    assert "ré6" in rapport
    assert "Collisions de symboles" in rapport
    assert "jamais utilisées" in rapport
    assert "do6" in rapport
    assert "unisson" not in rapport.lower()


def test_rapport_signale_doublon_de_hauteur(tmp_path: Path) -> None:
    fichier = tmp_path / "regles.txt"
    fichier.write_text("ré2 = i\nré#2 = 3\nré2 = s\n", encoding="utf-8")
    regles = gp.charger_regles(fichier)

    re2 = note(38, 1, -1)  # d, = ré2
    extraction = gp.Extraction(
        version="2.24.4",
        end=Fraction(1),
        barres=[],
        notes=[re2],
        attaques=[gp.Attaque(moment=Fraction(0), notes=[re2])],
    )
    rapport = gp.construire_rapport(
        extraction,
        regles,
        "x.ly",
        [],
        None,
        "x-lilycore.ly",
        Fraction(1),
    )
    assert "Cas ambigus" in rapport
    assert "doublon de hauteur" in rapport
    assert "ré2" in rapport


@besoin_lilypond
def test_cas_ornements_trille_compile(tmp_path: Path) -> None:
    regles = tmp_path / "regles_orn.txt"
    regles.write_text(
        "\n".join(
            [
                "groupe_debut = (",
                "groupe_fin   = )",
                "ordre_groupe = grave_aigu",
                "repli        = ?{note}",
                "do4  = L",
                "ré4  = d",
                "mi4  = M",
                "fa4  = F",
                "sol4 = S",
                "la4  = -",
                "si4  = t",
                "do5  = R",
                "ornement.trill = +1 | 0 +1 0",
            ]
        )
        + "\n",
        encoding="utf-8",
    )
    source = r"""\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    c'4\trill e'4\startTrillSpan f'4\stopTrillSpan <c'\trill e'>4 |
    d'4 r2 r4 |
  }
}
"""
    extraction, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "orn", source, regles_path=regles
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert not compilation.glyphe_manquant

    # Trille isolé c'4\trill : principal ré4 (d), suite do-ré-do (LdL).
    assert (
        '\\markup \\overlay { \\lcBand #"sol" #0 \\concat { "d" '
        '\\lower #0.4 \\fontsize #-3 "LdL" } }'
    ) in bloc
    # Accord <c'\trill e'> : empilement vertical strict, sans parenthèses.
    assert (
        '\\markup \\overlay { \\lcBand #"sol" #0 "L" \\lcBand #"sol" #1 '
        '\\concat { "F" \\lower #0.4 \\fontsize #-3 "MFM" } }'
    ) in bloc

    # --no-ornements : plus aucun exposant d'ornement.
    regles_chargees = gp.charger_regles(regles)
    sans, _ = gp.construire_evenements(
        extraction, regles_chargees, ornements=False
    )
    paroles = [e.parole or "" for e in sans if e.est_attaque]
    assert "\\lower #0.4" not in " ".join(paroles)
    assert '\\lcBand #"sol" #0 "L"' in " ".join(paroles)


@besoin_lilypond
def test_cas_ornement_hauteur_superieure_manquante(tmp_path: Path) -> None:
    regles = tmp_path / "regles_orn_manque.txt"
    regles.write_text(
        "\n".join(
            [
                "groupe_debut = (",
                "groupe_fin   = )",
                "ordre_groupe = grave_aigu",
                "repli        = ?{note}",
                "do4  = L",
                "ré4  = d",
                "do5  = R",
                "ornement.trill = +1 | 0 +1 0",
            ]
        )
        + "\n",
        encoding="utf-8",
    )
    source = tmp_path / "orn_manque.ly"
    source.write_text(
        r"""\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    c''4\trill r2. |
  }
}
""",
        encoding="utf-8",
    )
    regles_chargees = gp.charger_regles(regles)
    extraction = gp.extraire_evenements(source, use_cache=True)
    evenements, _ = gp.construire_evenements(
        extraction, regles_chargees, ornements=True
    )
    bloc = gp.rendre_paroles(evenements, extraction, "parolesAuto")
    sortie = gp.generer_lilycore(
        source, tmp_path / "orn_manque-lilycore.ly", bloc, extraction.version
    )
    compilation = gp.compiler_partition(sortie)
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck

    # Principal ré5 et suite do5-ré5-do5 : repli tolérant pour ré5.
    assert gp.citer_parole("?d''") in bloc
    assert gp.citer_parole("R?d''R") in bloc

    rapport = gp.construire_rapport(
        extraction,
        regles_chargees,
        source,
        evenements,
        compilation,
        sortie,
        extraction.end,
        ornements=True,
    )
    assert "ré5" in rapport
    section = rapport.split("--- Entrées de regles.txt jamais utilisées ---")[1]
    section = section.split("---")[0]
    assert "do5" not in section


def _ecrire_regles_mordent(tmp_path: Path) -> Path:
    """Règles synthétiques avec le pincé ``0 | -1 0`` (fa majeur inclus)."""

    regles = tmp_path / "regles_mordent.txt"
    regles.write_text(
        "\n".join(
            [
                "groupe_debut = (",
                "groupe_fin   = )",
                "ordre_groupe = grave_aigu",
                "repli        = ?{note}",
                "do4  = L",
                "ré4  = d",
                "mi4  = M",
                "fa4  = F",
                "sol4 = S",
                "la4  = -",
                "si4  = t",
                "do5  = R",
                "si3  = b",
                "sib3 = B",
                "sib4 = T",
                "fa#4 = X",
                "ornement.mordent = 0 | -1 0",
            ]
        )
        + "\n",
        encoding="utf-8",
    )
    return regles


@besoin_lilypond
def test_cas_ornements_mordent_compile(tmp_path: Path) -> None:
    regles = _ecrire_regles_mordent(tmp_path)
    source = r"""\version "2.24.4"
\score {
  \new PianoStaff <<
    \new Staff = "haut" {
      \time 4/4
      \key c \major
      c'4\mordent d'4 e'4 f'4 |
      \key f \major
      b'!4 c''4-\mordent d''4 e''4 |
      \key g \major
      d''4^\mordent e''4 fis''4 g''4 |
      g''4_\mordent a''4 b''4 c'''4 |
    }
    \new Staff = "bas" {
      \time 4/4
      r2 r2 |
      f2 c2 |
      g2 d2 |
      g2 d2 |
    }
  >>
}
"""
    extraction, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "mordent", source, regles_path=regles
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert not compilation.glyphe_manquant

    # do4\mordent en Do majeur : do principal, si-do en exposant bas.
    assert (
        '\\markup \\overlay { \\lcBand #"sol" #0 \\concat { "L" '
        '\\lower #0.4 \\fontsize #-3 "bL" } }'
    ) in bloc
    # do5-\mordent en Fa majeur : le si4 bécarre accidentel de la mesure, lu
    # via l'inversion d'armure (si4 -> sib4), donne « TR » (sinon repli ?bes').
    # La note peut être surélevée sur une piste > 0 si une barre la chevauche.
    assert (
        '\\concat { "R" \\lower #0.4 \\fontsize #-3 "TR" }'
    ) in bloc
    assert gp.citer_parole("?bes'") not in bloc

    # --no-inverser-armure : correspondance brute, suite « tR ».
    _, _, compilation_brute, bloc_brut, _ = _generer_et_compiler(
        tmp_path,
        "mordent_brut",
        source,
        regles_path=regles,
        inverser_armure=False,
    )
    assert compilation_brute.ok, compilation_brute.sortie
    assert not compilation_brute.barcheck
    assert not compilation_brute.glyphe_manquant
    assert (
        '\\concat { "R" \\lower #0.4 \\fontsize #-3 "tR" }'
    ) in bloc_brut
    assert (
        '\\concat { "R" \\lower #0.4 \\fontsize #-3 "TR" }'
    ) not in bloc_brut

    # --no-ornements : plus aucun exposant de pincé, symboles simples conservés.
    regles_chargees = gp.charger_regles(regles)
    sans, _ = gp.construire_evenements(
        extraction, regles_chargees, ornements=False
    )
    paroles = " ".join(e.parole or "" for e in sans if e.est_attaque)
    assert "\\lower #0.4" not in paroles
    assert '"bL"' not in paroles
    assert '"tR"' not in paroles
    assert '"L"' in paroles


@besoin_lilypond
def test_cas_ornement_mordent_hauteur_inferieure_manquante(
    tmp_path: Path,
) -> None:
    regles = tmp_path / "regles_mordent_manque.txt"
    regles.write_text(
        "\n".join(
            [
                "groupe_debut = (",
                "groupe_fin   = )",
                "ordre_groupe = grave_aigu",
                "repli        = ?{note}",
                "do4  = L",
                "ornement.mordent = 0 | -1 0",
            ]
        )
        + "\n",
        encoding="utf-8",
    )
    source = tmp_path / "mordent_manque.ly"
    source.write_text(
        r"""\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    c'4\mordent r2. |
  }
}
""",
        encoding="utf-8",
    )
    regles_chargees = gp.charger_regles(regles)
    extraction = gp.extraire_evenements(source, use_cache=True)
    evenements, _ = gp.construire_evenements(
        extraction, regles_chargees, ornements=True
    )
    bloc = gp.rendre_paroles(evenements, extraction, "parolesAuto")
    sortie = gp.generer_lilycore(
        source, tmp_path / "mordent_manque-lilycore.ly", bloc, extraction.version
    )
    compilation = gp.compiler_partition(sortie)
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck

    # Principal do4 (L) et suite si3-do4 : si3 absent -> repli ?b.
    assert gp.citer_parole("L") in bloc
    assert gp.citer_parole("?bL") in bloc

    rapport = gp.construire_rapport(
        extraction,
        regles_chargees,
        source,
        evenements,
        compilation,
        sortie,
        extraction.end,
        ornements=True,
    )
    assert "Hauteurs sans symbole" in rapport
    section = rapport.split("--- Hauteurs sans symbole ---")[1].split("---")[0]
    assert "si3" in section


# ---------------------------------------------------------------------------
# 6. Robustesse baroque : signatures, mesures irrégulières, cadences
# ---------------------------------------------------------------------------


@besoin_lilypond
def test_cas_signatures_rythmiques_variees(tmp_path: Path) -> None:
    source = r"""\version "2.24.4"
\score {
  \new Staff {
    \time 3/8 c'8 d'8 e'8 |
    \time 6/8 f'8 g'8 a'8 b'8 c''8 d''8 |
    \time 2/2 e''2 f''2 |
    \time 3/2 g''2 a''2 b''2 |
    \time 5/4 c'''4 d'''4 e'''4 f'''4 g'''4 |
  }
}
"""
    extraction, _, compilation, _, _ = _generer_et_compiler(
        tmp_path, "signatures", source
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck

    signatures = [b.signature for b in extraction.barres]
    assert signatures == ["3/8", "6/8", "2/2", "3/2", "5/4"]

    assert gp._localiser(Fraction(1, 8), extraction.barres) == (
        "mesure 1, temps 2 (offset 1/8)"
    )
    assert gp._localiser(Fraction(1, 2), extraction.barres) == (
        "mesure 2, temps 2 (offset 1/8)"
    )
    assert gp._localiser(Fraction(13, 8), extraction.barres) == (
        "mesure 3, temps 2 (offset 1/2)"
    )
    assert gp._localiser(Fraction(21, 8), extraction.barres) == (
        "mesure 4, temps 2 (offset 1/2)"
    )
    assert gp._localiser(Fraction(31, 8), extraction.barres) == (
        "mesure 5, temps 2 (offset 1/4)"
    )


@besoin_lilypond
def test_cas_mesure_irreguliere(tmp_path: Path) -> None:
    source = r"""\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    c'4 d'4 e'4 f'4 |
    \set Timing.measureLength = #(ly:make-moment 5/8)
    g'8 a'8 b'8 c''8 d''8 |
    \set Timing.measureLength = #(ly:make-moment 4/4)
    e''4 f''4 g''4 a''4 |
  }
}
"""
    extraction, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "irreguliere", source
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert any(b.longueur == Fraction(5, 8) for b in extraction.barres)
    # Aucune division par zéro et localisation exploitable.
    for note in extraction.notes:
        assert gp._localiser(note.moment, extraction.barres)


@besoin_lilypond
def test_cas_cadence_libre(tmp_path: Path) -> None:
    source = r"""\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    c'4 d'4 e'4 f'4 |
    \cadenzaOn
    g'4 a'4 b'4 c''4
    \cadenzaOff \bar "|."
  }
}
"""
    extraction, _, compilation, _, _ = _generer_et_compiler(
        tmp_path, "cadence", source
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    # Une seule vraie barre (fin de la première mesure), aucune fausse barre
    # pendant la cadence.
    assert [b.moment for b in extraction.barres] == [Fraction(1)]
    for moment in (Fraction(5, 4), Fraction(3, 2), Fraction(7, 4)):
        assert gp._localiser(moment, extraction.barres).startswith("mesure 2,")


@besoin_lilypond
def test_cas_prelude_entierement_non_mesure(tmp_path: Path) -> None:
    source = r"""\version "2.24.4"
\score {
  \new Staff {
    \cadenzaOn
    c'4 d'4 e'4 f'4 g'4
    \cadenzaOff \bar "|."
  }
}
"""
    extraction, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "prelude", source
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert extraction.barres == []
    assert "|" not in bloc
    assert gp._localiser(Fraction(1, 4), extraction.barres) == (
        "hors mesure (moment 1/4)"
    )


def test_localiser_sans_barres() -> None:
    assert gp._localiser(Fraction(1, 4), []) == "hors mesure (moment 1/4)"


# ---------------------------------------------------------------------------
# 7. Cache et bout en bout
# ---------------------------------------------------------------------------


@besoin_lilypond
def test_cache_et_no_cache() -> None:
    premier = gp.extraire_evenements(ALLEMANDE, use_cache=True)
    second = gp.extraire_evenements(ALLEMANDE, use_cache=True)
    assert second.cache_utilise is True
    assert premier.end == second.end
    assert len(premier.attaques) == len(second.attaques)

    sans_cache = gp.extraire_evenements(ALLEMANDE, use_cache=False)
    assert sans_cache.cache_utilise is False
    assert sans_cache.end == premier.end


@besoin_lilypond
def test_bout_en_bout_allemande(tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    sortie = tmp_path / "allemande-lilycore.ly"
    code = gp.executer(
        ALLEMANDE, sortie_path=sortie, compiler=True, ornements=True
    )
    assert code == 0
    assert sortie.exists()
    assert (tmp_path / "allemande-lilycore.pdf").exists()
    assert "\\lower #0.4 \\fontsize #-3" in sortie.read_text(encoding="utf-8")
    rapport = capsys.readouterr().out
    assert "Compilation       : SUCCÈS" in rapport
    assert "barcheck" not in rapport.lower()
    assert "glyphe" not in rapport.lower()


# ---------------------------------------------------------------------------
# 8. API programmatique (traiter_fichier), collecte et mode lot
# ---------------------------------------------------------------------------


def _ecrire_source(chemin: Path, notes: str) -> Path:
    """Écrit une partition LilyPond minimale valide."""

    chemin.parent.mkdir(parents=True, exist_ok=True)
    chemin.write_text(
        '\\version "2.24.4"\n\\score { \\new Staff { \\time 4/4 '
        + notes
        + " | } }\n",
        encoding="utf-8",
    )
    return chemin


def test_nettoyer_entree_guillemets_windows(tmp_path: Path) -> None:
    chemin = tmp_path / "fichier.ly"
    assert gp.nettoyer_entree(f'  "{chemin}"  ') == str(chemin)
    assert gp.nettoyer_entree(f"'{chemin}'") == str(chemin)
    assert gp.nettoyer_entree(f"\"'{chemin}'\"") == str(chemin)
    assert gp.nettoyer_entree("   ") == ""


def test_traiter_fichier_refus_ecraser_source(tmp_path: Path) -> None:
    source = _ecrire_source(tmp_path / "source.ly", "c'1")
    avant = source.read_text(encoding="utf-8")
    resultat = gp.traiter_fichier(
        source, regles_path=REGLES, sortie_path=source, compiler=False
    )
    assert resultat.code == 2
    assert resultat.erreur is not None and "refus" in resultat.erreur
    assert resultat.rapport == ""
    assert resultat.sortie == source
    assert source.read_text(encoding="utf-8") == avant


def test_traiter_fichier_regles_introuvables(tmp_path: Path) -> None:
    source = _ecrire_source(tmp_path / "source.ly", "c'1")
    resultat = gp.traiter_fichier(
        source,
        regles_path=tmp_path / "regles_absents.txt",
        compiler=False,
    )
    assert resultat.code == 2
    assert "règles introuvable" in (resultat.erreur or "")


def test_traiter_fichier_capture_erreur_partition_absente(
    tmp_path: Path,
) -> None:
    resultat = gp.traiter_fichier(
        tmp_path / "absente.ly", regles_path=REGLES, compiler=False
    )
    assert resultat.code == 2
    assert resultat.erreur
    assert resultat.sortie == tmp_path / "absente-lilycore.ly"


def test_traiter_fichier_silencieux(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    source = _ecrire_source(tmp_path / "source.ly", "c'1")
    gp.traiter_fichier(source, regles_path=REGLES, sortie_path=source)
    capture = capsys.readouterr()
    assert capture.out == ""
    assert capture.err == ""


@besoin_lilypond
def test_traiter_fichier_succes_sans_compilation(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    sortie = tmp_path / "allemande-lilycore.ly"
    resultat = gp.traiter_fichier(
        ALLEMANDE, sortie_path=sortie, compiler=False
    )
    assert resultat.code == 0
    assert resultat.erreur is None
    assert resultat.sortie == sortie
    assert resultat.pdf is None
    assert resultat.compilation is None
    assert resultat.rapport
    assert "Compilation       : désactivée" in resultat.rapport
    assert sortie.exists()
    assert capsys.readouterr().out == ""


@besoin_lilypond
def test_main_mono_fichier_retrocompatible(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    sortie = tmp_path / "unique-lilycore.ly"
    code = gp.main([str(ALLEMANDE), "--sortie", str(sortie), "--no-compile"])
    assert code == 0
    assert sortie.exists()
    assert "Compilation       : désactivée" in capsys.readouterr().out


# -- collecter_partitions --------------------------------------------------


def test_collecter_partitions_fichier_unique(tmp_path: Path) -> None:
    fichier = _ecrire_source(tmp_path / "a.ly", "c'1")
    collecte = gp.collecter_partitions([fichier])
    assert collecte.fichiers == [fichier]
    assert collecte.ignores == []
    assert collecte.erreurs == []


def test_collecter_partitions_multi_et_dedoublonnage(
    tmp_path: Path,
) -> None:
    a = _ecrire_source(tmp_path / "a.ly", "c'1")
    b = _ecrire_source(tmp_path / "b.ly", "d'1")
    collecte = gp.collecter_partitions(
        [a, f'"{b}"', str(a), f"  '{b}'  "]
    )
    assert collecte.fichiers == [a, b]


def test_collecter_partitions_erreurs_et_ignores(tmp_path: Path) -> None:
    texte = tmp_path / "notes.txt"
    texte.write_text("pas une partition", encoding="utf-8")
    generee = _ecrire_source(tmp_path / "x-lilycore.ly", "c'1")
    collecte = gp.collecter_partitions(
        [tmp_path / "absent.ly", "   ", texte, generee, gp.EXTRACTEUR]
    )
    assert collecte.fichiers == []
    assert [texte_ for texte_, _ in collecte.erreurs] == [
        str(tmp_path / "absent.ly"),
        "",
    ]
    motifs = {chemin.name: motif for chemin, motif in collecte.ignores}
    assert "extension non .ly" in motifs["notes.txt"]
    assert "lilycore" in motifs["x-lilycore.ly"]
    assert "extracteur" in motifs["extract_events.ly"]


def test_collecter_partitions_dossier_simple_et_recursif(
    tmp_path: Path,
) -> None:
    dossier = tmp_path / "lot"
    a = _ecrire_source(dossier / "a.ly", "c'1")
    generee = _ecrire_source(dossier / "a-lilycore.ly", "c'1")
    sous = _ecrire_source(dossier / "sous" / "b.ly", "d'1")
    _ecrire_source(dossier / ".git" / "c.ly", "e'1")

    simple = gp.collecter_partitions([dossier])
    assert simple.fichiers == [a]
    assert any(chemin == generee for chemin, _ in simple.ignores)

    recursif = gp.collecter_partitions([dossier], recursif=True)
    assert recursif.fichiers == [a, sous]
    assert all(chemin.name != "c.ly" for chemin in recursif.fichiers)


def test_collecter_partitions_dossier_sans_partition(tmp_path: Path) -> None:
    dossier = tmp_path / "vide"
    dossier.mkdir()
    collecte = gp.collecter_partitions([dossier])
    assert collecte.fichiers == []
    assert collecte.ignores == [(dossier, "aucun fichier .ly éligible")]


def test_collecter_partitions_extension_majuscule(tmp_path: Path) -> None:
    fichier = _ecrire_source(tmp_path / "MAJUSCULE.LY", "c'1")
    collecte = gp.collecter_partitions([fichier])
    assert collecte.fichiers == [fichier]


# -- mode lot CLI ----------------------------------------------------------


def test_main_refuse_sortie_en_mode_lot(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    a = _ecrire_source(tmp_path / "a.ly", "c'1")
    b = _ecrire_source(tmp_path / "b.ly", "d'1")
    code = gp.main(
        [str(a), str(b), "--sortie", str(tmp_path / "out-lilycore.ly")]
    )
    assert code == 2
    err = capsys.readouterr().err
    assert "--sortie" in err
    assert not (tmp_path / "out-lilycore.ly").exists()


def test_main_dossier_sans_partition(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    dossier = tmp_path / "vide"
    dossier.mkdir()
    code = gp.main([str(dossier)])
    assert code == 2
    err = capsys.readouterr().err
    assert "aucun fichier .ly éligible" in err
    assert "aucune partition" in err.lower()


@besoin_lilypond
def test_main_mode_lot_dossier_recursif(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    dossier = tmp_path / "lot"
    sous = dossier / "sous"
    a = _ecrire_source(dossier / "a.ly", "c'4 d'4 e'4 f'4")
    b = _ecrire_source(sous / "b.ly", "g'4 a'4 b'4 c''4")
    regles = _ecrire_regles_synthetiques(tmp_path)

    code = gp.main(
        [
            str(dossier),
            "--recursif",
            "--regles",
            str(regles),
            "--no-compile",
        ]
    )
    assert code == 0
    sortie = capsys.readouterr().out
    assert "Résumé du lot" in sortie
    assert "Partitions traitées : 2" in sortie
    assert "Résultat global : SUCCÈS" in sortie
    assert (a.parent / "a-lilycore.ly").exists()
    assert (b.parent / "b-lilycore.ly").exists()


@besoin_lilypond
def test_main_mode_lot_multi_fichiers(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    a = _ecrire_source(tmp_path / "a.ly", "c'4 d'4 e'4 f'4")
    b = _ecrire_source(tmp_path / "b.ly", "g'4 a'4 b'4 c''4")
    regles = _ecrire_regles_synthetiques(tmp_path)
    code = gp.main(
        [str(a), str(b), "--regles", str(regles), "--no-compile"]
    )
    assert code == 0
    sortie = capsys.readouterr().out
    assert "=== [1/2] a.ly" in sortie
    assert "=== [2/2] b.ly" in sortie
    assert "Partitions traitées : 2" in sortie
    assert (tmp_path / "a-lilycore.ly").exists()
    assert (tmp_path / "b-lilycore.ly").exists()


# ---------------------------------------------------------------------------
# 9. Résolution unique de LilyPond 2.26.0+ et migration convert-ly
# ---------------------------------------------------------------------------


def _binaire(
    chemin: str | Path,
    version: tuple[int, ...] = (2, 26, 0),
    texte: str = "2.26.0",
    convert_ly: tuple[str, ...] = ("convert-ly",),
) -> gp.BinaireLilyPond:
    return gp.BinaireLilyPond(
        lilypond=Path(chemin),
        convert_ly=convert_ly,
        version=version,
        version_texte=texte,
    )


@pytest.fixture()
def cache_lilypond_isole():
    """Restaure le cache de résolution réel après un test qui le simule."""

    binaire = gp._CACHE_LILYPOND
    sondage = dict(gp._CACHE_SONDAGE)
    yield
    gp._CACHE_LILYPOND = binaire
    gp._CACHE_SONDAGE.clear()
    gp._CACHE_SONDAGE.update(sondage)


def test_resoudre_lilypond_lilypond_bin_fichier(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    binaire = tmp_path / "lilypond.exe"
    binaire.write_bytes(b"fake")
    attendu = _binaire(binaire)
    monkeypatch.setenv("LILYPOND_BIN", str(binaire))
    monkeypatch.setattr(
        gp,
        "_sonder_binaire",
        lambda chemin: attendu if Path(chemin) == binaire else None,
    )
    assert gp.resoudre_lilypond() == attendu


def test_resoudre_lilypond_lilypond_bin_dossier(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    dossier = tmp_path / "LilyPond"
    dossier.mkdir()
    binaire = dossier / "lilypond.exe"
    binaire.write_bytes(b"fake")
    attendu = _binaire(binaire)
    monkeypatch.setenv("LILYPOND_BIN", str(dossier))
    monkeypatch.setattr(
        gp,
        "_sonder_binaire",
        lambda chemin: attendu if Path(chemin) == binaire else None,
    )
    assert gp.resoudre_lilypond() == attendu


def test_resoudre_lilypond_lilypond_bin_introuvable(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    monkeypatch.setenv("LILYPOND_BIN", str(tmp_path / "absent" / "lilypond.exe"))
    with pytest.raises(RuntimeError, match="LILYPOND_BIN introuvable"):
        gp.resoudre_lilypond()


def test_resoudre_lilypond_lilypond_bin_trop_ancien(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    binaire = tmp_path / "lilypond.exe"
    binaire.write_bytes(b"fake")
    monkeypatch.setenv("LILYPOND_BIN", str(binaire))
    monkeypatch.setattr(
        gp,
        "_sonder_binaire",
        lambda _chemin: _binaire(binaire, (2, 24, 4), "2.24.4"),
    )
    with pytest.raises(RuntimeError) as info:
        gp.resoudre_lilypond()
    message = str(info.value)
    assert "2.24.4" in message
    assert "2.26.0" in message
    assert "trop ancienne" in message


def test_resoudre_lilypond_ignore_path_224_au_profit_du_repli(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    monkeypatch.delenv("LILYPOND_BIN", raising=False)
    ancien = tmp_path / "path-224" / "lilypond.exe"
    recent = tmp_path / "repli-226" / "lilypond.exe"
    b_ancien = _binaire(ancien, (2, 24, 4), "2.24.4")
    b_recent = _binaire(recent)
    monkeypatch.setattr(
        gp.shutil,
        "which",
        lambda nom: str(ancien) if nom == "lilypond" else None,
    )
    mapping = {str(Path(ancien)): b_ancien, str(Path(recent)): b_recent}
    monkeypatch.setattr(
        gp, "_sonder_binaire", lambda chemin: mapping.get(str(Path(chemin)))
    )
    monkeypatch.setattr(gp, "_chemins_tools_linux", lambda: [])
    monkeypatch.setattr(gp, "_chemins_registre_frescobaldi", lambda: [recent])
    monkeypatch.setattr(gp, "_chemins_standards_windows", lambda: [])
    assert gp.resoudre_lilypond() == b_recent


def test_resoudre_lilypond_seule_version_ancienne_erreur_explicite(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    monkeypatch.delenv("LILYPOND_BIN", raising=False)
    ancien = tmp_path / "path-224" / "lilypond.exe"
    monkeypatch.setattr(
        gp.shutil,
        "which",
        lambda nom: str(ancien) if nom == "lilypond" else None,
    )
    monkeypatch.setattr(
        gp,
        "_sonder_binaire",
        lambda chemin: (
            _binaire(ancien, (2, 24, 4), "2.24.4")
            if str(Path(chemin)) == str(Path(ancien))
            else None
        ),
    )
    monkeypatch.setattr(gp, "_chemins_tools_linux", lambda: [])
    monkeypatch.setattr(gp, "_chemins_registre_frescobaldi", lambda: [])
    monkeypatch.setattr(gp, "_chemins_standards_windows", lambda: [])
    with pytest.raises(RuntimeError) as info:
        gp.resoudre_lilypond()
    message = str(info.value)
    assert "2.24.4" in message
    assert "2.26.0" in message


def test_resoudre_lilypond_aucune_installation(
    monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    monkeypatch.delenv("LILYPOND_BIN", raising=False)
    monkeypatch.setattr(gp.shutil, "which", lambda _nom: None)
    monkeypatch.setattr(gp, "_sonder_binaire", lambda _chemin: None)
    monkeypatch.setattr(gp, "_chemins_tools_linux", lambda: [])
    monkeypatch.setattr(gp, "_chemins_registre_frescobaldi", lambda: [])
    monkeypatch.setattr(gp, "_chemins_standards_windows", lambda: [])
    with pytest.raises(RuntimeError) as info:
        gp.resoudre_lilypond()
    message = str(info.value)
    assert "introuvable" in message
    assert "2.26.0" in message


def _creer_tools_simules(
    tmp_path: Path, monkeypatch, versions: tuple[str, ...]
) -> tuple[Path, dict[str, Path]]:
    """Crée un ``HOME`` temporaire avec ``tools/lilypond-*/bin/lilypond``."""

    home = tmp_path / "home"
    chemins: dict[str, Path] = {}
    for version in versions:
        binaire = home / "tools" / f"lilypond-{version}" / "bin" / "lilypond"
        binaire.parent.mkdir(parents=True, exist_ok=True)
        binaire.write_bytes(b"fake")
        chemins[version] = binaire
    monkeypatch.setenv("HOME", str(home))
    return home, chemins


def test_resoudre_lilypond_path_224_et_tools_linux_226(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    monkeypatch.delenv("LILYPOND_BIN", raising=False)
    _, chemins = _creer_tools_simules(tmp_path, monkeypatch, ("2.26.0",))
    tools = chemins["2.26.0"]
    ancien = tmp_path / "usr-bin" / "lilypond"
    b_ancien = _binaire(ancien, (2, 24, 4), "2.24.4")
    b_tools = _binaire(tools, (2, 26, 0), "2.26.0", ("/tools/convert-ly",))
    monkeypatch.setattr(
        gp.shutil,
        "which",
        lambda nom: str(ancien) if nom == "lilypond" else None,
    )
    mapping = {
        str(ancien.resolve()): b_ancien,
        str(tools.resolve()): b_tools,
    }
    monkeypatch.setattr(
        gp,
        "_sonder_binaire",
        lambda chemin: mapping.get(str(Path(chemin).resolve())),
    )
    monkeypatch.setattr(gp, "_chemins_registre_frescobaldi", lambda: [])
    monkeypatch.setattr(gp, "_chemins_standards_windows", lambda: [])
    assert gp.resoudre_lilypond() == b_tools


def test_resoudre_lilypond_tools_linux_plus_recente_compatible(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    monkeypatch.delenv("LILYPOND_BIN", raising=False)
    _, chemins = _creer_tools_simules(
        tmp_path, monkeypatch, ("2.24.4", "2.26.0", "2.27.1")
    )
    binaires = {
        "2.24.4": _binaire(chemins["2.24.4"], (2, 24, 4), "2.24.4"),
        "2.26.0": _binaire(chemins["2.26.0"], (2, 26, 0), "2.26.0"),
        "2.27.1": _binaire(chemins["2.27.1"], (2, 27, 1), "2.27.1"),
    }
    mapping = {
        str(chemin.resolve()): binaires[version]
        for version, chemin in chemins.items()
    }
    monkeypatch.setattr(gp.shutil, "which", lambda _nom: None)
    monkeypatch.setattr(
        gp,
        "_sonder_binaire",
        lambda chemin: mapping.get(str(Path(chemin).resolve())),
    )
    monkeypatch.setattr(gp, "_chemins_registre_frescobaldi", lambda: [])
    monkeypatch.setattr(gp, "_chemins_standards_windows", lambda: [])
    assert gp.resoudre_lilypond() == binaires["2.27.1"]


def test_resoudre_lilypond_lilypond_bin_prioritaire_sur_tools(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    _, chemins = _creer_tools_simules(tmp_path, monkeypatch, ("2.27.1",))
    explicite = tmp_path / "explicite" / "lilypond"
    explicite.parent.mkdir()
    explicite.write_bytes(b"fake")
    b_explicite = _binaire(explicite, (2, 26, 1), "2.26.1")
    b_tools = _binaire(chemins["2.27.1"], (2, 27, 1), "2.27.1")
    mapping = {
        str(explicite.resolve()): b_explicite,
        str(chemins["2.27.1"].resolve()): b_tools,
    }
    monkeypatch.setenv("LILYPOND_BIN", str(explicite))
    monkeypatch.setattr(gp.shutil, "which", lambda _nom: None)
    monkeypatch.setattr(
        gp,
        "_sonder_binaire",
        lambda chemin: mapping.get(str(Path(chemin).resolve())),
    )
    monkeypatch.setattr(gp, "_chemins_registre_frescobaldi", lambda: [])
    monkeypatch.setattr(gp, "_chemins_standards_windows", lambda: [])
    assert gp.resoudre_lilypond() == b_explicite


def test_resoudre_lilypond_tools_linux_seulement_ancienne_erreur(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    monkeypatch.delenv("LILYPOND_BIN", raising=False)
    _, chemins = _creer_tools_simules(tmp_path, monkeypatch, ("2.24.4",))
    ancien = chemins["2.24.4"]
    b_ancien = _binaire(ancien, (2, 24, 4), "2.24.4")
    monkeypatch.setattr(gp.shutil, "which", lambda _nom: None)
    monkeypatch.setattr(
        gp,
        "_sonder_binaire",
        lambda chemin: (
            b_ancien if Path(chemin).resolve() == ancien.resolve() else None
        ),
    )
    monkeypatch.setattr(gp, "_chemins_registre_frescobaldi", lambda: [])
    monkeypatch.setattr(gp, "_chemins_standards_windows", lambda: [])
    with pytest.raises(RuntimeError) as info:
        gp.resoudre_lilypond()
    message = str(info.value)
    assert "2.24.4" in message
    assert "2.26.0" in message
    assert "~/tools" in message


@pytest.mark.skipif(
    not sys.platform.startswith("linux"), reason="repli ~/tools spécifique Linux"
)
def test_resoudre_lilypond_tools_linux_binaire_reel_et_convert_ly(
    tmp_path: Path, monkeypatch, cache_lilypond_isole
) -> None:
    gp.reinitialiser_cache_lilypond()
    monkeypatch.delenv("LILYPOND_BIN", raising=False)
    home = tmp_path / "home"
    bin_dir = home / "tools" / "lilypond-2.26.1" / "bin"
    bin_dir.mkdir(parents=True)
    lilypond = bin_dir / "lilypond"
    lilypond.write_text(
        "#!/bin/sh\necho 'GNU LilyPond 2.26.1 (running Guile 3.0)'\n",
        encoding="utf-8",
    )
    lilypond.chmod(0o755)
    convert_ly = bin_dir / "convert-ly"
    convert_ly.write_bytes(b"fake")
    monkeypatch.setenv("HOME", str(home))
    monkeypatch.setattr(gp.shutil, "which", lambda _nom: None)
    monkeypatch.setattr(gp, "_chemins_registre_frescobaldi", lambda: [])
    monkeypatch.setattr(gp, "_chemins_standards_windows", lambda: [])
    binaire = gp.resoudre_lilypond()
    assert binaire.lilypond == lilypond.resolve()
    assert binaire.version == (2, 26, 1)
    assert binaire.convert_ly == (str(convert_ly.resolve()),)


def test_resoudre_convert_ly_script_python_voisin(tmp_path: Path) -> None:
    binaire = tmp_path / "lilypond.exe"
    script = tmp_path / "convert-ly.py"
    python = tmp_path / "python.exe"
    for fichier in (binaire, script, python):
        fichier.write_bytes(b"fake")
    assert gp.resoudre_convert_ly(binaire) == (str(python), str(script))


def test_resoudre_convert_ly_binaire_natif(tmp_path: Path) -> None:
    binaire = tmp_path / "lilypond.exe"
    natif = tmp_path / "convert-ly.exe"
    for fichier in (binaire, natif):
        fichier.write_bytes(b"fake")
    assert gp.resoudre_convert_ly(binaire) == (str(natif),)



@pytest.mark.parametrize(
    ("texte", "attendu"),
    [
        ("GNU LilyPond 2.24.4 (running Guile 2.2)", (2, 24, 4)),
        ("LilyPond 2.26.0 (running Guile 3.0)", (2, 26, 0)),
        ("2.25", (2, 25)),
        ("aucune version ici", None),
        ("", None),
    ],
)
def test_parser_version_lilypond(
    texte: str, attendu: tuple[int, ...] | None
) -> None:
    assert gp.parser_version_lilypond(texte) == attendu


def test_lire_version_partition(tmp_path: Path) -> None:
    normale = tmp_path / "normale.ly"
    normale.write_text('\\version "2.24.4"\n{ c1 }\n', encoding="utf-8")
    assert gp.lire_version_partition(normale) == (2, 24, 4)

    courte = tmp_path / "courte.ly"
    courte.write_text('\\version "2.26"\n{ c1 }\n', encoding="utf-8")
    assert gp.lire_version_partition(courte) == (2, 26)

    commentee = tmp_path / "commentee.ly"
    commentee.write_text(
        '% \\version "9.9.9"\n\\version "2.26.0"\n{ c1 }\n',
        encoding="utf-8",
    )
    assert gp.lire_version_partition(commentee) == (2, 26, 0)

    assert gp.lire_version_partition(tmp_path / "absente.ly") is None


def test_migration_partition_deja_226_sans_convert_ly(
    tmp_path: Path, monkeypatch
) -> None:
    source = tmp_path / "moderne.ly"
    source.write_text(
        '\\version "2.26.0"\n\\score { \\new Staff { c\'1 } }\n',
        encoding="utf-8",
    )
    monkeypatch.setattr(
        gp,
        "_executer_convert_ly",
        lambda *_a, **_k: pytest.fail("convert-ly ne doit pas être invoqué"),
    )
    migration = gp.migrer_partition(
        source, binaire=_binaire(tmp_path / "lilypond.exe")
    )
    assert migration.convertie is False
    assert migration.version_origine == "2.26.0"
    assert migration.version_cible == "2.26.0"


@besoin_lilypond
def test_migration_froberger_216_reelle(tmp_path: Path) -> None:
    avant = FROBERGER.read_bytes()
    extraction = gp.extraire_evenements(FROBERGER, use_cache=True)
    migration = extraction.migration
    assert migration is not None
    assert migration.convertie is True
    assert migration.version_origine == "2.16.1"
    assert migration.non_convertis == []
    assert migration.avertissements == []
    assert '\\bar ":..:"' in migration.texte
    assert '\\bar ":|."' in migration.texte
    assert '\\include "italiano.ly"' in migration.texte
    assert FROBERGER.read_bytes() == avant
    assert extraction.notes
    assert extraction.avertissements == []

    # Multi-``\score`` : quatre mouvements isolés, sans référence circulaire.
    mouvements = extraction.extractions_scores
    assert len(mouvements) == 4
    assert repr(extraction)  # aucun ``RecursionError``
    assert extraction == extraction
    assert all(mouvement is not extraction for mouvement in mouvements)
    comptes = [(len(m.barres), len(m.notes)) for m in mouvements]
    assert [barres for barres, _ in comptes] == [31, 17, 13, 28]
    assert len(set(comptes)) == 4

    sortie = tmp_path / "froberger-lilycore.ly"
    resultat = gp.traiter_fichier(
        FROBERGER,
        sortie_path=sortie,
        compiler=True,
        use_cache=False,
    )
    assert resultat.code == 0, resultat.erreur
    assert resultat.compilation is not None
    assert resultat.compilation.ok, resultat.compilation.sortie
    assert not resultat.compilation.barcheck
    assert not resultat.compilation.glyphe_manquant
    assert resultat.pdf is not None and resultat.pdf.exists()

    texte1 = sortie.read_text(encoding="utf-8")
    for suffixe in "ABCD":
        nom = f"parolesAuto{suffixe}"
        assert f"{nom} = \\lyricmode" in texte1
        assert f"\\new Lyrics {{ \\{nom} }}" in texte1

    # Idempotence octet par octet au second passage.
    sortie2 = tmp_path / "froberger-lilycore-2.ly"
    resultat2 = gp.traiter_fichier(
        sortie,
        sortie_path=sortie2,
        compiler=False,
        use_cache=False,
    )
    assert resultat2.code == 0, resultat2.erreur
    assert sortie2.read_text(encoding="utf-8") == texte1


SOURCES_ANCIENNES = {
    "2.14": r"""\version "2.14.0"
\score {
  \new Staff {
    \time 4/4
    \times 2/3 { c'4 d' e' }
    f'4 g'4 |
    \override Staff.NoteCollision #'merge-differently-dotted = ##t
    c''1 |
  }
  \layout { }
}
""",
    "2.18": r"""\version "2.18.0"
\score {
  \new Staff {
    \time 4/4
    \set Score.tempoWholesPerMinute = #(ly:make-moment 80 4)
    c'4 d' e' f' |
    g'1 |
  }
  \layout { }
}
""",
    "2.24": r"""\version "2.24.0"
\score {
  \new Staff {
    \time 4/4
    \set Timing.measureLength = #(ly:make-moment 5/8)
    c'8 d' e' f' g' |
    \set Timing.measureLength = #(ly:make-moment 4/4)
    a'4 b' c'' d'' |
  }
  \layout { }
}
""",
}


@besoin_lilypond
@pytest.mark.parametrize("version", sorted(SOURCES_ANCIENNES))
def test_migration_partitions_anciennes_synthetiques(
    tmp_path: Path, version: str
) -> None:
    texte = SOURCES_ANCIENNES[version]
    source = tmp_path / f"ancienne-{version}.ly"
    source.write_text(texte, encoding="utf-8")

    migration = gp.migrer_partition(source)
    assert migration.convertie is True
    assert migration.version_origine == f"{version}.0"
    assert source.read_text(encoding="utf-8") == texte

    extraction = gp._executer_extraction(
        source, migration, gp.resoudre_lilypond(), False
    )
    assert extraction.notes
    regles = gp.charger_regles(_ecrire_regles_synthetiques(tmp_path))
    evenements, _ = gp.construire_evenements(extraction, regles)
    bloc = gp.rendre_paroles(evenements, extraction)
    sortie = gp.generer_lilycore(
        source,
        tmp_path / f"ancienne-{version}-lilycore.ly",
        bloc,
        extraction.version,
        texte_source=migration.texte,
    )
    compilation = gp.compiler_partition(sortie)
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert compilation.pdf is not None and compilation.pdf.exists()


@besoin_lilypond
@pytest.mark.parametrize("exemple", [ALLEMANDE, PRELUDE8], ids=["allemande", "prelude8"])
def test_migration_sans_version_exemples_anciens(
    tmp_path: Path, exemple: Path
) -> None:
    avant = exemple.read_bytes()
    migration = gp.migrer_partition(exemple)
    assert migration.version_origine is None
    assert migration.version_estimee == "2.14.0"
    assert migration.convertie is True
    assert migration.avertissements == []
    assert migration.non_convertis == []
    assert exemple.read_bytes() == avant

    extraction = gp._executer_extraction(
        exemple, migration, gp.resoudre_lilypond(), True
    )
    assert extraction.notes
    regles = gp.charger_regles(REGLES)
    evenements, _ = gp.construire_evenements(extraction, regles)
    bloc = gp.rendre_paroles(evenements, extraction)
    sortie = gp.generer_lilycore(
        exemple,
        tmp_path / f"{exemple.stem}-sans-version-lilycore.ly",
        bloc,
        extraction.version,
        texte_source=migration.texte,
    )
    compilation = gp.compiler_partition(sortie)
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck


@besoin_lilypond
def test_migration_sans_version_synthetique_ancienne(tmp_path: Path) -> None:
    texte = r"""\score {
  \new Staff {
    \time 4/4
    \times 2/3 { c'4 d' e' }
    f'4 g'4 |
  }
}
"""
    source = tmp_path / "sans-version-ancienne.ly"
    source.write_text(texte, encoding="utf-8")
    migration = gp.migrer_partition(source)
    assert migration.version_origine is None
    assert migration.version_estimee == "2.14.0"
    assert migration.convertie is True
    assert migration.avertissements == []
    assert source.read_text(encoding="utf-8") == texte

    resultat = gp.traiter_fichier(
        source,
        sortie_path=tmp_path / "sans-version-ancienne-lilycore.ly",
        compiler=True,
        use_cache=False,
    )
    assert resultat.code == 0, resultat.erreur
    assert resultat.compilation is not None
    assert resultat.compilation.ok
    assert resultat.compilation.pdf is not None


@besoin_lilypond
def test_partition_moderne_sans_version_relative_hauteurs_exactes(
    tmp_path: Path,
) -> None:
    source = tmp_path / "moderne-relative.ly"
    source.write_text(
        "\\score { \\new Staff { \\relative { c''4 d e f } } }\n",
        encoding="utf-8",
    )
    migration = gp.migrer_partition(source)
    assert migration.version_origine is None
    assert migration.convertie is False

    extraction = gp.extraire_evenements(source, use_cache=False)
    assert [note.midi for note in extraction.notes] == [72, 74, 76, 77]


@besoin_lilypond
def test_repli_auto_sans_version_apres_echec_extraction(
    tmp_path: Path, monkeypatch
) -> None:
    source = tmp_path / "repli.ly"
    source.write_text(
        "\\score { \\new Staff { \\relative { c''4 d e f } } }\n",
        encoding="utf-8",
    )
    appels: list[str | None] = []
    original = gp._executer_extraction

    def faux(chemin, migration, binaire, use_cache):
        appels.append(migration.version_estimee)
        if len(appels) == 1:
            raise RuntimeError("échec simulé de l'extraction initiale")
        return original(chemin, migration, binaire, use_cache)

    monkeypatch.setattr(gp, "_executer_extraction", faux)
    extraction = gp.extraire_evenements(source, use_cache=False)

    assert appels == [None, "2.18.0"]
    assert extraction.migration is not None
    assert extraction.migration.convertie is True
    assert [note.midi for note in extraction.notes] == [72, 74, 76, 77]


@besoin_lilypond
def test_includes_imbriques_convertis_et_fichiers_intacts(
    tmp_path: Path,
) -> None:
    (tmp_path / "parts" / "sub").mkdir(parents=True)
    parent = tmp_path / "parent.ly"
    part = tmp_path / "parts" / "part.ily"
    leaf = tmp_path / "parts" / "sub" / "leaf.ily"
    parent.write_text(
        r"""\version "2.16.1"
\include "parts/part.ily"
\score {
  \new Staff { \musicA \musicB }
  \layout { }
}
""",
        encoding="utf-8",
    )
    part.write_text(
        r"""\include "sub/leaf.ily"
musicA = { \time 4/4 c'4 d' e' f' | }
""",
        encoding="utf-8",
    )
    leaf.write_text(
        r"""musicB = { \override Staff.NoteCollision #'merge-differently-dotted = ##t g'4 a' b' c'' | }
""",
        encoding="utf-8",
    )
    avant = {chemin: chemin.read_bytes() for chemin in (part, leaf)}

    extraction = gp.extraire_evenements(parent, use_cache=False)
    migration = extraction.migration
    assert migration is not None and migration.convertie is True
    assert migration.non_convertis == []
    assert migration.avertissements == []
    assert "Début inclusion convertie" in migration.texte
    assert "Staff.NoteCollision.merge-differently-dotted" in migration.texte
    convertis = {Path(chemin).name for chemin in migration.fichiers_convertis}
    assert {"part.ily", "leaf.ily"} <= convertis
    for chemin, contenu in avant.items():
        assert chemin.read_bytes() == contenu

    regles = gp.charger_regles(_ecrire_regles_synthetiques(tmp_path))
    evenements, _ = gp.construire_evenements(extraction, regles)
    bloc = gp.rendre_paroles(evenements, extraction)
    sortie = gp.generer_lilycore(
        parent,
        tmp_path / "parent-lilycore.ly",
        bloc,
        extraction.version,
        texte_source=migration.texte,
    )
    compilation = gp.compiler_partition(sortie)
    assert compilation.ok, compilation.sortie
    assert compilation.pdf is not None and compilation.pdf.exists()


def test_include_natif_conserve_et_include_commente_ignore(
    tmp_path: Path,
) -> None:
    source = tmp_path / "native.ly"
    source.write_text(
        '\\version "2.26.0"\n'
        '\\include "italiano.ly"\n'
        '% \\include "absent.ily"\n'
        "\\score { }\n",
        encoding="utf-8",
    )
    migration = gp.migrer_partition(
        source, binaire=_binaire(tmp_path / "lilypond.exe")
    )
    assert '\\include "italiano.ly"' in migration.texte
    assert '% \\include "absent.ily"' in migration.texte
    assert migration.avertissements == []


def test_cycle_inclusions_borne_et_signale(tmp_path: Path) -> None:
    a = tmp_path / "a.ily"
    b = tmp_path / "b.ily"
    parent = tmp_path / "cycle.ly"
    a.write_text('\\include "b.ily"\n', encoding="utf-8")
    b.write_text('\\include "a.ily"\n', encoding="utf-8")
    parent.write_text(
        '\\version "2.26.0"\n\\include "a.ily"\n\\score { }\n',
        encoding="utf-8",
    )
    migration = gp.migrer_partition(
        parent, binaire=_binaire(tmp_path / "lilypond.exe")
    )
    assert any(
        "cycle d'inclusion" in message for message in migration.avertissements
    )


@besoin_lilypond
def test_cache_invalide_quand_include_local_change(tmp_path: Path) -> None:
    parent = tmp_path / "cache-parent.ly"
    part = tmp_path / "cache-part.ily"
    parent.write_text(
        '\\version "2.26.0"\n'
        '\\include "cache-part.ily"\n'
        "\\score { \\new Staff { \\music } }\n",
        encoding="utf-8",
    )
    part.write_text(
        "music = { \\time 4/4 c'4 d' e' f' | }\n",
        encoding="utf-8",
    )

    premiere = gp.extraire_evenements(parent, use_cache=False)
    assert premiere.cache_utilise is False
    assert len(premiere.notes) == 4

    seconde = gp.extraire_evenements(parent, use_cache=True)
    assert seconde.cache_utilise is True

    part.write_text(
        "music = { \\time 4/4 c'4 d' e' f' | g'1 | }\n",
        encoding="utf-8",
    )
    troisieme = gp.extraire_evenements(parent, use_cache=True)
    assert troisieme.cache_utilise is False
    assert len(troisieme.notes) == 5


@besoin_lilypond
def test_conversion_not_smart_non_bloquante_et_rapport(tmp_path: Path) -> None:
    source = tmp_path / "subdivide.ly"
    source.write_text(
        r"""\version "2.18.0"
\score { \new Staff { \time 4/4 \set subdivideBeams = ##t c'8 d' e' f' g' a' b' c'' | } }
""",
        encoding="utf-8",
    )
    extraction = gp.extraire_evenements(source, use_cache=False)
    migration = extraction.migration
    assert migration is not None and migration.convertie is True
    assert migration.non_convertis == ["subdivideBeams"]
    assert not any(
        message and all(caractere in "0123456789., " for caractere in message)
        for message in migration.avertissements
    )

    regles = gp.charger_regles(REGLES)
    evenements, fin = gp.construire_evenements(extraction, regles)
    rapport = gp.construire_rapport(
        extraction,
        regles,
        source,
        evenements,
        None,
        tmp_path / "subdivide-lilycore.ly",
        fin,
    )
    assert "Not smart enough to convert subdivideBeams" in rapport

    bloc = gp.rendre_paroles(evenements, extraction)
    sortie = gp.generer_lilycore(
        source,
        tmp_path / "subdivide-lilycore.ly",
        bloc,
        extraction.version,
        texte_source=migration.texte,
    )
    compilation = gp.compiler_partition(sortie)
    assert compilation.ok, compilation.sortie


@besoin_lilypond
def test_erreur_extraction_prefixee_par_diagnostic_migration(
    tmp_path: Path,
) -> None:
    source = tmp_path / "fatal.ly"
    source.write_text(
        r"""\version "2.18.0"
\score { \new Staff { \set subdivideBeams = ##t c'4 \commandeInexistante } }
""",
        encoding="utf-8",
    )
    with pytest.raises(RuntimeError) as info:
        gp.extraire_evenements(source, use_cache=False)
    message = str(info.value)
    assert message.startswith("Diagnostic de migration (convert-ly) :")
    assert "subdivideBeams" in message



def test_parser_diagnostics_convert_ly_filtre_progression() -> None:
    stderr = "\n".join(
        [
            "convert-ly.py (GNU LilyPond) 2.26.0",
            "convert-ly.py: Processing `C:\\tmp\\piece.ly'...",
            "2.16.1, 2.18.2, 2.20.0, 2.22.0, 2.24.0",
            "convert-ly.py: Applying conversion: 2.16.1, 2.18.2",
            "convert-ly.py: Attempting conversion from 2.16.1 to 2.26.0",
            "Not smart enough to convert subdivideBeams.",
            "warning: construction douteuse",
            "convert-ly.py: There were 2 errors.",
            "Error while converting to 2.20.0",
        ]
    )
    non_convertis, avertissements, partielle = (
        gp._parser_diagnostics_convert_ly(stderr)
    )
    assert non_convertis == ["subdivideBeams"]
    assert avertissements == ["warning: construction douteuse"]
    assert partielle is True


def test_parser_diagnostics_convert_ly_conversion_propre() -> None:
    stderr = "\n".join(
        [
            "convert-ly.py (GNU LilyPond) 2.26.0",
            "convert-ly.py: Processing `piece.ly'...",
            "2.16.1, 2.18.2",
            "convert-ly.py: Applying conversion: 2.16.1, 2.18.2",
        ]
    )
    assert gp._parser_diagnostics_convert_ly(stderr) == ([], [], False)


@besoin_lilypond
def test_version_future_diagnostic_sans_lilypond_cli(tmp_path: Path) -> None:
    source = tmp_path / "future.ly"
    source.write_text(
        '\\version "2.30.0"\n\\score { \\new Staff { c\'1 } }\n',
        encoding="utf-8",
    )
    with pytest.raises(RuntimeError) as info:
        gp.extraire_evenements(source, use_cache=False)
    message = str(info.value)
    assert "Version requise par la partition : 2.30.0" in message
    assert "--lilypond" not in message


def test_cli_refuse_option_lilypond(capsys: pytest.CaptureFixture[str]) -> None:
    with pytest.raises(SystemExit):
        gp.main([str(ALLEMANDE), "--lilypond", "x"])
    assert "--lilypond" in capsys.readouterr().err


# ---------------------------------------------------------------------------
# 10. Injection \new Lyrics dans \score et idempotence
# ---------------------------------------------------------------------------

EXTRACTEUR_LY = RACINE_LILY / "extract_events.ly"
SAD_PAVEN = RACINE_LILY / "docs" / "exemple" / "sad paven.ly"

BLOC_SIMPLE = (
    gp.ENTETE_GENERE[0]
    + "\n"
    + gp.ENTETE_GENERE[1]
    + "\n"
    + "parolesAuto = \\lyricmode {\n"
    + '  "L"1\n'
    + "}\n"
)

SOURCE_MUSICXML = r"""\version "2.24.4"
\score {
  <<
    \new PianoStaff <<
      \context Staff = "1" <<
        \time 4/4
        c'4\< d'4 e'4\! f'4 |
        g'4\> a'4 b'4 c''4\! |
        c''4-> d''4 <c' e'>->2 |
        #(< 1 2)
        r1 |
      >>
      \context Staff = "2" <<
        \clef bass
        \time 4/4
        c4 d e f |
        g, a, b, c |
        c1 |
        r1 |
      >>
    >>
  >>
  \layout {}
}
"""


def _positions_ordonnees(texte: str, *motifs: str) -> list[int]:
    positions: list[int] = []
    for motif in motifs:
        position = texte.find(motif)
        assert position >= 0, f"motif absent : {motif!r}"
        positions.append(position)
    return positions


@besoin_lilypond
def test_injection_new_lyrics_pianostaff_musicxml(tmp_path: Path) -> None:
    source = tmp_path / "musicxml.ly"
    source.write_text(SOURCE_MUSICXML, encoding="utf-8")
    regles = gp.charger_regles(REGLES)
    extraction = gp.extraire_evenements(source, use_cache=False)
    evenements, _ = gp.construire_evenements(extraction, regles)
    bloc = gp.rendre_paroles(evenements, extraction, "parolesAuto")
    sortie = gp.generer_lilycore(
        source,
        tmp_path / "musicxml-lilycore.ly",
        bloc,
        extraction.version,
        texte_source=(
            extraction.migration.texte
            if extraction.migration is not None
            else None
        ),
    )

    texte = sortie.read_text(encoding="utf-8")

    positions = _positions_ordonnees(
        texte,
        'Staff = "1"',
        "\\new Lyrics { \\parolesAuto }",
        'Staff = "2"',
    )
    assert positions == sorted(positions), texte
    assert texte.count("\\new Lyrics { \\parolesAuto }") == 1

    compilation = gp.compiler_partition(sortie)
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck


def test_injection_new_lyrics_structures_variees(tmp_path: Path) -> None:
    # GrandStaff : paroles entre les deux portées.
    grand = tmp_path / "grand.ly"
    grand.write_text(
        '\\version "2.24.4"\n'
        "\\score {\n  \\new GrandStaff <<\n"
        '    \\new Staff = "up" { c\'1 }\n'
        '    \\new Staff = "down" { c1 }\n'
        "  >>\n}\n",
        encoding="utf-8",
    )
    sortie_grand = gp.generer_lilycore(
        grand, tmp_path / "grand-lilycore.ly", BLOC_SIMPLE, "2.24.4"
    )
    texte_grand = sortie_grand.read_text(encoding="utf-8")
    positions = _positions_ordonnees(
        texte_grand,
        '\\new Staff = "up"',
        "\\new Lyrics { \\parolesAuto }",
        '\\new Staff = "down"',
    )
    assert positions == sorted(positions), texte_grand

    # Deux portées dans un <<...>> sans PianoStaff : même insertion centrale.
    deux = tmp_path / "deux.ly"
    deux.write_text(
        '\\version "2.24.4"\n'
        "\\score {\n  <<\n"
        '    \\new Staff = "a" { c\'1 }\n'
        '    \\new Staff = "b" { c1 }\n'
        "  >>\n}\n",
        encoding="utf-8",
    )
    texte_deux = gp.generer_lilycore(
        deux, tmp_path / "deux-lilycore.ly", BLOC_SIMPLE, "2.24.4"
    ).read_text(encoding="utf-8")
    positions = _positions_ordonnees(
        texte_deux,
        '\\new Staff = "a"',
        "\\new Lyrics { \\parolesAuto }",
        '\\new Staff = "b"',
    )
    assert positions == sorted(positions), texte_deux

    # Portée unique : expression enveloppée dans << ... >>, \layout préservé.
    unique = tmp_path / "unique.ly"
    unique.write_text(
        '\\version "2.24.4"\n'
        "\\score {\n  \\new Staff { c'1 }\n  \\layout {}\n}\n",
        encoding="utf-8",
    )
    texte_unique = gp.generer_lilycore(
        unique, tmp_path / "unique-lilycore.ly", BLOC_SIMPLE, "2.24.4"
    ).read_text(encoding="utf-8")
    assert "<< \\new Staff { c'1 } \\new Lyrics { \\parolesAuto } >>" in texte_unique
    assert texte_unique.count("\\layout {}") == 1

    # \score commenté : ignoré, aucun \new Lyrics injecté.
    commente = tmp_path / "commente.ly"
    commente.write_text(
        '\\version "2.24.4"\n% \\score { \\new Staff { c\'1 } }\n',
        encoding="utf-8",
    )
    texte_commente = gp.generer_lilycore(
        commente, tmp_path / "commente-lilycore.ly", BLOC_SIMPLE, "2.24.4"
    ).read_text(encoding="utf-8")
    assert "\\new Lyrics" not in texte_commente
    assert "% \\score {" in texte_commente
    assert "parolesAuto = \\lyricmode" in texte_commente


def _idempotence(source_texte: str, tmp_path: Path, nom: str) -> str:
    source = tmp_path / f"{nom}.ly"
    source.write_text(source_texte, encoding="utf-8")
    sortie1 = gp.generer_lilycore(
        source, tmp_path / f"{nom}-lilycore.ly", BLOC_SIMPLE, "2.24.4"
    )
    texte1 = sortie1.read_text(encoding="utf-8")
    sortie2 = gp.generer_lilycore(
        sortie1, tmp_path / f"{nom}-lilycore-2.ly", BLOC_SIMPLE, "2.24.4"
    )
    texte2 = sortie2.read_text(encoding="utf-8")

    assert texte2 == texte1
    assert texte2.count("parolesAuto = \\lyricmode") == 1
    assert texte2.count("\\new Lyrics { \\parolesAuto }") == 1
    assert texte2.count("% Généré automatiquement") == 1
    return texte2


def test_idempotence_pianostaff_et_portee_unique(tmp_path: Path) -> None:
    piano = (
        '\\version "2.24.4"\n'
        "\\score {\n  <<\n    \\new PianoStaff <<\n"
        '      \\context Staff = "1" { c\'1 }\n'
        '      \\context Staff = "2" { c1 }\n'
        "    >>\n  >>\n}\n"
    )
    _idempotence(piano, tmp_path, "piano")

    unique = (
        '\\version "2.24.4"\n'
        "\\score {\n  \\new Staff { c'1 }\n  \\layout {}\n}\n"
    )
    texte = _idempotence(unique, tmp_path, "portee-unique")
    assert "\\layout {}" in texte


@besoin_lilypond
def test_idempotence_allemande(
    tmp_path: Path,
    extraction_reference: gp.Extraction,
    regles_reference: gp.Regles,
) -> None:
    evenements, _ = gp.construire_evenements(
        extraction_reference, regles_reference
    )
    bloc = gp.rendre_paroles(evenements, extraction_reference, "parolesAuto")
    sortie1 = gp.generer_lilycore(
        ALLEMANDE,
        tmp_path / "allemande-lilycore.ly",
        bloc,
        extraction_reference.version,
        texte_source=(
            extraction_reference.migration.texte
            if extraction_reference.migration is not None
            else None
        ),
    )

    texte1 = sortie1.read_text(encoding="utf-8")
    sortie2 = gp.generer_lilycore(
        sortie1,
        tmp_path / "allemande-lilycore-2.ly",
        bloc,
        extraction_reference.version,
    )
    texte2 = sortie2.read_text(encoding="utf-8")

    assert texte2 == texte1
    assert texte1.count("parolesAuto = \\lyricmode") == 1
    assert texte1.count("\\new Lyrics { \\parolesAuto }") == 1
    assert texte1.count("% Généré automatiquement") == 1
    assert "parolesHaut" not in texte1


@besoin_lilypond
def test_injection_sad_paven_226(tmp_path: Path) -> None:
    sortie = tmp_path / "sad-paven-lilycore.ly"
    resultat = gp.traiter_fichier(
        SAD_PAVEN,
        sortie_path=sortie,
        compiler=True,
        use_cache=False,
    )

    assert resultat.code == 0, resultat.erreur
    assert resultat.compilation is not None and resultat.compilation.ok
    assert not resultat.compilation.barcheck
    assert resultat.pdf is not None and resultat.pdf.exists()

    texte = sortie.read_text(encoding="utf-8")
    assert texte.count("\\new Lyrics { \\parolesAuto }") == 1
    positions = _positions_ordonnees(
        texte,
        'Staff = "1"',
        "\\new Lyrics { \\parolesAuto }",
        'Staff = "2"',
    )
    assert positions == sorted(positions), texte


# ---------------------------------------------------------------------------
# 11. extract_events.ly : résolution (lily) et liaisons multiples
# ---------------------------------------------------------------------------


def test_extract_events_resolution_et_liaisons() -> None:
    texte = EXTRACTEUR_LY.read_text(encoding="utf-8")

    # Résolution de durée statique 2.26.0 : plus aucune introspection
    # dynamique inter-versions ni ancienne propriété d'armure.
    assert "ly:duration->number" in texte
    assert "resolve-module" not in texte
    assert "(module-defined? (current-module)" not in texte
    assert "ly:duration-length" not in texte
    assert "ly:length" not in texte
    assert "timeSignatureFraction" not in texte

    debut_score = texte.index("(define (extract-score-engraver")
    debut_voice = texte.index("(define (extract-voice-engraver")
    score = texte[debut_score:debut_voice]
    voice = texte[debut_voice:]

    assert "extract-resolve-ties!" in score
    assert "extract-resolve-ties!" not in voice

    finalize = score[score.index("((finalize trans)"):]
    assert "ly:moment?" in finalize



SOURCE_LIAISONS_MULTI_VOIX = r"""\version "2.24.4"
\score {
  <<
    \new Staff <<
      \time 4/4
      \new Voice = "a" {
        \voiceOne
        c''4 ~ c''4 d''2 |
      }
      \new Voice = "b" {
        \voiceTwo
        e'4 ~ e'4 f'2 |
      }
    >>
  >>
  \layout {}
}
"""


def _verifier_liaisons_multi_voix(extraction: gp.Extraction) -> None:
    liees = [note for note in extraction.notes if note.tied]
    assert len(liees) == 2
    assert sorted(note.midi for note in liees) == [64, 72]
    assert not any("ly:length" in message for message in extraction.avertissements)
    assert not any(
        "deprecat" in message.lower() for message in extraction.avertissements
    )


@besoin_lilypond
def test_extraction_liaisons_multi_voix(tmp_path: Path) -> None:
    source = tmp_path / "liaisons.ly"
    source.write_text(SOURCE_LIAISONS_MULTI_VOIX, encoding="utf-8")
    extraction = gp.extraire_evenements(source, use_cache=False)
    _verifier_liaisons_multi_voix(extraction)



# ---------------------------------------------------------------------------
# 12. Inversion des symboles selon l'armure
# ---------------------------------------------------------------------------

ARMURE_RE_MINEUR = {6: Fraction(-1, 2)}
GAMME_NATURELLE = {60, 62, 64, 65, 67, 69, 71}


def test_inversion_symboles_c_majeur_et_re_mineur(
    regles_reference: gp.Regles,
) -> None:
    symboles = regles_reference.symboles
    la_diese = note_avec_armure(58, 5, -1, Fraction(1, 2))
    si_bemol = note_avec_armure(58, 6, -1, Fraction(-1, 2))
    si_naturel = note_avec_armure(59, 6, -1)

    # Do majeur : aucune altération, correspondance brute.
    assert gp._midi_effectif(la_diese, True) == 58
    assert gp._symbole(la_diese, regles_reference) == symboles[58]
    assert gp._symbole(si_bemol, regles_reference) == symboles[58]
    assert gp._symbole(si_naturel, regles_reference) == symboles[59]

    # Ré mineur (inversion par défaut) : sib3 (58) <-> si3 (59).
    for une_note in (la_diese, si_bemol, si_naturel):
        une_note.key_alts = dict(ARMURE_RE_MINEUR)
    assert gp._midi_effectif(la_diese, True) == 59
    assert gp._midi_effectif(si_bemol, True) == 59
    assert gp._midi_effectif(si_naturel, True) == 58
    assert gp._symbole(la_diese, regles_reference) == symboles[59]
    assert gp._symbole(si_bemol, regles_reference) == symboles[59]
    assert gp._symbole(si_naturel, regles_reference) == symboles[58]

    # Les autres degrés conservent leur symbole brut.
    for une_note in (
        note_avec_armure(57, 5, -1, key_alts=ARMURE_RE_MINEUR),
        note_avec_armure(60, 0, 0, key_alts=ARMURE_RE_MINEUR),
        note_avec_armure(62, 1, 0, key_alts=ARMURE_RE_MINEUR),
    ):
        assert gp._midi_effectif(une_note, True) == une_note.midi

    # Inversion désactivée : correspondance brute.
    assert gp._symbole(si_bemol, regles_reference, inverser_armure=False) == (
        symboles[58]
    )
    assert gp._symbole(si_naturel, regles_reference, inverser_armure=False) == (
        symboles[59]
    )


def test_inversion_toutes_octaves_re_mineur(regles_reference: gp.Regles) -> None:
    for octave in (1, 2, 3, 4, 5):
        si_bemol = 12 * (octave + 1) + 10
        si_naturel = si_bemol + 1
        assert gp.midi_symbole_armure(si_bemol, ARMURE_RE_MINEUR) == si_naturel
        assert gp.midi_symbole_armure(si_naturel, ARMURE_RE_MINEUR) == si_bemol

        note_bemol = note_avec_armure(
            si_bemol,
            6,
            octave - 4,
            Fraction(-1, 2),
            key_alts=ARMURE_RE_MINEUR,
        )
        note_naturelle = note_avec_armure(
            si_naturel, 6, octave - 4, Fraction(0), key_alts=ARMURE_RE_MINEUR
        )
        assert gp._symbole(note_bemol, regles_reference) == _symbole_affiche(
            regles_reference, si_naturel
        )
        assert gp._symbole(note_naturelle, regles_reference) == _symbole_affiche(
            regles_reference, si_bemol
        )


def test_inversion_armures_dieses() -> None:
    sol_majeur = {3: Fraction(1, 2)}
    assert gp.midi_symbole_armure(66, sol_majeur) == 65
    assert gp.midi_symbole_armure(65, sol_majeur) == 66

    re_majeur = {3: Fraction(1, 2), 0: Fraction(1, 2)}
    assert gp.midi_symbole_armure(66, re_majeur) == 65
    assert gp.midi_symbole_armure(65, re_majeur) == 66
    assert gp.midi_symbole_armure(61, re_majeur) == 60
    assert gp.midi_symbole_armure(60, re_majeur) == 61


ARMURES_6_7_ALTERATIONS: dict[str, tuple[dict[int, Fraction], tuple[int, ...]]] = {
    "Fa# majeur": (
        {
            3: Fraction(1, 2),
            0: Fraction(1, 2),
            4: Fraction(1, 2),
            1: Fraction(1, 2),
            5: Fraction(1, 2),
            2: Fraction(1, 2),
        },
        (66, 68, 70, 71, 61, 63, 65),
    ),
    "Do# majeur": (
        {
            3: Fraction(1, 2),
            0: Fraction(1, 2),
            4: Fraction(1, 2),
            1: Fraction(1, 2),
            5: Fraction(1, 2),
            2: Fraction(1, 2),
            6: Fraction(1, 2),
        },
        (61, 63, 65, 66, 68, 70, 72),
    ),
    "Solb majeur": (
        {
            6: Fraction(-1, 2),
            2: Fraction(-1, 2),
            5: Fraction(-1, 2),
            1: Fraction(-1, 2),
            4: Fraction(-1, 2),
            0: Fraction(-1, 2),
        },
        (66, 68, 70, 59, 61, 63, 65),
    ),
    "Dob majeur": (
        {
            6: Fraction(-1, 2),
            2: Fraction(-1, 2),
            5: Fraction(-1, 2),
            1: Fraction(-1, 2),
            4: Fraction(-1, 2),
            0: Fraction(-1, 2),
            3: Fraction(-1, 2),
        },
        (59, 61, 63, 64, 66, 68, 70),
    ),
}


def test_inversion_armures_6_et_7_alterations() -> None:
    for nom, (armure, gamme) in ARMURES_6_7_ALTERATIONS.items():
        valeurs = [gp.midi_symbole_armure(midi, armure) for midi in range(60, 72)]
        assert len(set(valeurs)) == 12, nom
        assert {
            gp.midi_symbole_armure(midi, armure) for midi in gamme
        } == GAMME_NATURELLE, nom

    # Exemples explicites du degré altéré (Fa# majeur / Solb majeur).
    fa_diese = ARMURES_6_7_ALTERATIONS["Fa# majeur"][0]
    assert gp.midi_symbole_armure(66, fa_diese) == 65  # fa# -> fa
    assert gp.midi_symbole_armure(65, fa_diese) == 64  # mi# -> mi
    assert gp.midi_symbole_armure(64, fa_diese) == 66  # mi  -> fa#

    sol_bemol = ARMURES_6_7_ALTERATIONS["Solb majeur"][0]
    assert gp.midi_symbole_armure(70, sol_bemol) == 71  # sib -> si
    assert gp.midi_symbole_armure(59, sol_bemol) == 60  # dob -> do
    assert gp.midi_symbole_armure(60, sol_bemol) == 58  # do  -> sib (sib3)


SOURCE_CHANGEMENT_ARMURE = r"""\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    \key c \major
    c'4 d'4 e'4 f'4 |
    \key d \minor
    b4 bes4 a4 g4 |
    \key g \major
    f'4 fis'4 g'4 a'4 |
  }
}
"""


@besoin_lilypond
def test_inversion_changement_armure_en_cours(tmp_path: Path) -> None:
    regles = gp.charger_regles(REGLES)

    _, _, compilation, bloc_inverse, _ = _generer_et_compiler(
        tmp_path,
        "armure_inversee",
        SOURCE_CHANGEMENT_ARMURE,
        regles_path=REGLES,
        inverser_armure=True,
        symboles_clef=False,
    )
    _, _, compilation_brute, bloc_brut, _ = _generer_et_compiler(
        tmp_path,
        "armure_brute",
        SOURCE_CHANGEMENT_ARMURE,
        regles_path=REGLES,
        inverser_armure=False,
        symboles_clef=False,
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert compilation_brute.ok, compilation_brute.sortie
    assert not compilation_brute.barcheck

    def jeton_sol(midi: int) -> str:
        symbole = _symbole_affiche(regles, midi, "sol")
        return (
            f'\\lcFaMax #0 \\markup \\overlay {{ '
            f'\\lcBand #"sol" #0 "{symbole}" }}4'
        )

    # Do majeur : aucune altération, identique dans les deux modes.
    # La portée est en clef de sol : do4 suit la règle ClefSol du fichier réel.
    do_majeur = " ".join(jeton_sol(midi) for midi in (60, 62, 64, 65))
    assert do_majeur in bloc_inverse
    assert do_majeur in bloc_brut

    # Ré mineur : sib3 (58) <-> si3 (59) sous inversion.
    assert (
        f"{jeton_sol(58)} {jeton_sol(59)}" in bloc_inverse
    )
    assert (
        f"{jeton_sol(59)} {jeton_sol(58)}" in bloc_brut
    )

    # Sol majeur : fa <-> fa# sous inversion.
    assert (
        f"{jeton_sol(66)} {jeton_sol(65)}" in bloc_inverse
    )
    assert (
        f"{jeton_sol(65)} {jeton_sol(66)}" in bloc_brut
    )


SOURCE_CLI_RE_MINEUR = r"""\version "2.24.4"
\score {
  \new Staff {
    \key d \minor
    \time 4/4
    b4 bes4 r2 |
  }
}
"""


@besoin_lilypond
def test_cli_inversion_armure(tmp_path: Path) -> None:
    source = tmp_path / "re-mineur.ly"
    source.write_text(SOURCE_CLI_RE_MINEUR, encoding="utf-8")
    symboles = gp.charger_regles(REGLES).symboles

    defaut = tmp_path / "defaut-lilycore.ly"
    brut = tmp_path / "brut-lilycore.ly"
    assert (
        gp.main(
            [
                str(source),
                "--regles",
                str(REGLES),
                "--sortie",
                str(defaut),
                "--no-compile",
            ]
        )
        == 0
    )
    assert (
        gp.main(
            [
                str(source),
                "--regles",
                str(REGLES),
                "--sortie",
                str(brut),
                "--no-compile",
                "--no-inverser-armure",
            ]
        )
        == 0
    )

    texte_defaut = defaut.read_text(encoding="utf-8")
    texte_brut = brut.read_text(encoding="utf-8")

    def jeton_sol(symbole: str) -> str:
        return (
            f'\\lcFaMax #0 \\markup \\overlay {{ '
            f'\\lcBand #"sol" #0 "{symbole}" }}4'
        )

    assert (
        f"{jeton_sol(symboles[58])} {jeton_sol(symboles[59])}"
        in texte_defaut
    )
    assert (
        f"{jeton_sol(symboles[59])} {jeton_sol(symboles[58])}"
        in texte_brut
    )


SOURCE_GRACE_RE_MINEUR = r"""\version "2.24.4"
\score {
  \new Staff {
    \key d \minor
    \time 4/4
    \grace bes16 c'4 r2 |
  }
}
"""


@besoin_lilypond
def test_inversion_agrements_re_mineur(
    tmp_path: Path, regles_reference: gp.Regles
) -> None:
    source = tmp_path / "grace_armure.ly"
    source.write_text(SOURCE_GRACE_RE_MINEUR, encoding="utf-8")
    extraction = gp.extraire_evenements(source, use_cache=False)
    evenements, _ = gp.construire_evenements(
        extraction, regles_reference, agrements=True
    )
    bloc = gp.rendre_paroles(evenements, extraction)
    symboles = regles_reference.symboles

    # La grâce sib3 (58) est lue si3 (59) sous l'armure de Ré mineur.
    assert (
        "\\markup { \\lower #0.4 \\fontsize #-3 "
        + gp.citer_parole(symboles[59])
        + " }"
    ) in bloc
    assert (
        "\\markup { \\lower #0.4 \\fontsize #-3 "
        + gp.citer_parole(symboles[58])
        + " }"
    ) not in bloc


def test_rapport_inversion_effective() -> None:
    regles = gp.Regles(
        symboles={59: "b"},
        noms={59: "si3"},
        entrees=[(59, "si3")],
        repli="?{note}",
    )
    si_bemol = note_avec_armure(
        58, 6, -1, Fraction(-1, 2), key_alts=ARMURE_RE_MINEUR
    )
    extraction = gp.Extraction(
        version="2.24.4",
        end=Fraction(1),
        barres=[],
        notes=[si_bemol],
        attaques=[gp.Attaque(moment=Fraction(0), notes=[si_bemol])],
    )

    actif = gp.construire_rapport(
        extraction,
        regles,
        "re-mineur.ly",
        [],
        None,
        "re-mineur-lilycore.ly",
        Fraction(1),
        inverser_armure=True,
    )
    assert "Inversion armure  : activée" in actif
    sans_symbole = actif.split("--- Hauteurs sans symbole ---")[1].split("---")[0]
    jamais_utilisees = actif.split(
        "--- Entrées de regles.txt jamais utilisées ---"
    )[1].split("---")[0]
    assert "sib3" not in sans_symbole
    assert "si3" not in jamais_utilisees

    inactif = gp.construire_rapport(
        extraction,
        regles,
        "re-mineur.ly",
        [],
        None,
        "re-mineur-lilycore.ly",
        Fraction(1),
        inverser_armure=False,
    )
    assert "Inversion armure  : désactivée" in inactif
    sans_symbole = inactif.split("--- Hauteurs sans symbole ---")[1].split("---")[0]
    jamais_utilisees = inactif.split(
        "--- Entrées de regles.txt jamais utilisées ---"
    )[1].split("---")[0]
    assert "sib3" in sans_symbole
    assert "si3" in jamais_utilisees


# ---------------------------------------------------------------------------
# 13. Règles spécifiques à la clef active (ClefFa / ClefSol)
# ---------------------------------------------------------------------------


def _ecrire_regles_clefs(tmp_path: Path, lignes: list[str]) -> Path:
    fichier = tmp_path / "regles_clefs.txt"
    fichier.write_text("\n".join(lignes) + "\n", encoding="utf-8")
    return fichier


@pytest.mark.parametrize(
    ("glyphe", "attendu"),
    [
        ("sol", "sol"),
        ("clefsol", "sol"),
        ("clefs.G", "sol"),
        ("clefs.GG", "sol"),
        ("clefs.tenorG", "sol"),
        ("clefs.mensural.g", "sol"),
        ("clefs.petrucci.g", "sol"),
        ("clefs.G1", "sol"),
        ("clefs.mensural.g2", "sol"),
        ("fa", "fa"),
        ("cleffa", "fa"),
        ("clefs.F", "fa"),
        ("clefs.mensural.f", "fa"),
        ("clefs.petrucci.f", "fa"),
        ("clefs.hufnagel.fa", "fa"),
        ("clefs.medicaea.fa", "fa"),
        ("clefs.vaticana.fa", "fa"),
        ("clefs.C", ""),
        ("clefs.varC", ""),
        ("clefs.percussion", ""),
        ("clefs.tab", ""),
        ("", ""),
    ],
)
def test_normaliser_clef_glyph(glyphe: str, attendu: str) -> None:
    assert gp.normaliser_clef_glyph(glyphe) == attendu


def test_charger_regles_clefs_parse_casse_et_espace(tmp_path: Path) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path,
        [
            "ClefFa do4 = à",
            "clefsol do 4 = ⥎",
            "ClefFa\tré#3 = d",
            "CLEFSOL sib 2 = b",
            "ClefFa c'' = C",
        ],
    )
    regles = gp.charger_regles(fichier)

    # Les règles par clef ne polluent jamais l'espace générique.
    assert regles.symboles == {}
    assert regles.noms == {}
    assert regles.symboles_clef["fa"] == {60: "à", 51: "d", 72: "C"}
    assert regles.symboles_clef["sol"] == {60: "⥎", 46: "b"}
    assert regles.noms_clef["fa"][60] == "ClefFa do4"
    assert regles.noms_clef["sol"][60] == "clefsol do 4"
    assert regles.doublons_hauteurs == []
    assert regles.entrees == []
    assert regles.entrees_clef == [
        ("fa", 60, "ClefFa do4"),
        ("fa", 51, "ClefFa\tré#3"),
        ("fa", 72, "ClefFa c''"),
        ("sol", 60, "clefsol do 4"),
        ("sol", 46, "CLEFSOL sib 2"),
    ]


def test_charger_regles_clefs_espaces_independants(tmp_path: Path) -> None:
    # Les trois espaces (générique, ClefFa, ClefSol) sont distincts : aucune
    # redéfinition ni collision entre eux, même pour la même hauteur.
    fichier = _ecrire_regles_clefs(
        tmp_path,
        ["ClefFa do4 = à", "do4 = ⥎", "ClefSol do4 = s"],
    )
    regles = gp.charger_regles(fichier)

    assert regles.symboles[60] == "⥎"
    assert regles.symboles_clef["fa"][60] == "à"
    assert regles.symboles_clef["sol"][60] == "s"
    assert regles.doublons_hauteurs == []
    assert regles.collisions == []


def test_charger_regles_clefs_doublon_interne(tmp_path: Path) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path,
        [
            "ClefFa do4 = à",
            "ClefFa do 4 = b",
            "ClefFa do#3 = d",
            "ClefFa réb3 = e",
        ],
    )
    regles = gp.charger_regles(fichier)

    # Dernière valeur non vide gagnante dans l'espace ClefFa uniquement.
    assert regles.symboles_clef["fa"][60] == "b"
    assert regles.symboles_clef["fa"][49] == "e"
    assert len(regles.doublons_hauteurs) == 2
    assert all("[ClefFa]" in message for message in regles.doublons_hauteurs)
    assert any("enharmonique" in message for message in regles.doublons_hauteurs)


def test_charger_regles_do_espace_conflit_generique(tmp_path: Path) -> None:
    # Comportement inchangé dans l'espace générique : do4 et « do 4 » désignent
    # la même hauteur, la dernière valeur gagne et le doublon est signalé.
    fichier = _ecrire_regles_clefs(tmp_path, ["do4 = à", "do 4 = b"])
    regles = gp.charger_regles(fichier)

    assert regles.symboles[60] == "b"
    assert len(regles.doublons_hauteurs) == 1
    assert "[Clef" not in regles.doublons_hauteurs[0]


def test_charger_regles_clefs_valeur_vide_ignoree(tmp_path: Path) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path, ["ClefFa do4 = à", "ClefFa do4 ="]
    )
    regles = gp.charger_regles(fichier)

    # Clé validée, mais la valeur vide n'écrase pas la définition précédente.
    assert regles.symboles_clef["fa"][60] == "à"
    assert regles.doublons_hauteurs == []
    assert regles.entrees_clef == [("fa", 60, "ClefFa do4")]


@pytest.mark.parametrize(
    "contenu",
    [
        "ClefUt do4 = x",
        "ClefInconnue do4 = x",
        "ClefFa = x",
        "ClefFa ",
        "ClefSol",
        "ClefFa zorg4 = x",
        "ClefFa zorg4 =",
        "ClefSol do4.mg = x",
    ],
)
def test_charger_regles_clefs_erreurs_explicites(
    tmp_path: Path, contenu: str
) -> None:
    fichier = tmp_path / "regles_clefs_erreurs.txt"
    fichier.write_text(contenu + "\n", encoding="utf-8")
    with pytest.raises(ValueError):
        gp.charger_regles(fichier)


def test_resolution_cleffa_prioritaire_sur_generique(tmp_path: Path) -> None:
    # Cas exact : ClefFa do4 = à + do4 = ⥎.
    fichier = _ecrire_regles_clefs(
        tmp_path, ["ClefFa do4 = à", "do4 = ⥎"]
    )
    regles = gp.charger_regles(fichier)

    en_fa = note(60, 0, 0, clef="fa")
    en_sol = note(60, 0, 0, clef="sol")
    en_ut = note(60, 0, 0, clef="")

    assert gp._resoudre_symbole(en_fa, regles) == ("à", ("fa", 60))
    assert gp._resoudre_symbole(en_sol, regles) == ("⥎", (None, 60))
    assert gp._resoudre_symbole(en_ut, regles) == ("⥎", (None, 60))
    assert gp._symbole(en_fa, regles) == "à"
    assert gp._symbole(en_sol, regles) == "⥎"


def test_resolution_clefsol_prioritaire_sur_generique(tmp_path: Path) -> None:
    # Cas exact : do4 = à + ClefSol do4 = ⥎.
    fichier = _ecrire_regles_clefs(
        tmp_path, ["do4 = à", "ClefSol do4 = ⥎"]
    )
    regles = gp.charger_regles(fichier)

    en_sol = note(60, 0, 0, clef="sol")
    en_fa = note(60, 0, 0, clef="fa")
    en_ut = note(60, 0, 0, clef="")

    assert gp._resoudre_symbole(en_sol, regles) == ("⥎", ("sol", 60))
    assert gp._resoudre_symbole(en_fa, regles) == ("à", (None, 60))
    assert gp._resoudre_symbole(en_ut, regles) == ("à", (None, 60))


def test_resolution_clefs_sans_generique_et_clef_dut(tmp_path: Path) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path, ["repli = ✕", "ClefFa do4 = f", "ClefSol do4 = s"]
    )
    regles = gp.charger_regles(fichier)

    assert gp._resoudre_symbole(note(60, 0, 0, clef="fa"), regles) == (
        "f",
        ("fa", 60),
    )
    assert gp._resoudre_symbole(note(60, 0, 0, clef="sol"), regles) == (
        "s",
        ("sol", 60),
    )
    # Clef d'ut (ou indéterminée) : aucune règle spécifique, repli générique.
    en_ut = note(60, 0, 0, clef="")
    assert gp._resoudre_symbole(en_ut, regles) == (None, None)
    assert gp._symbole(en_ut, regles) == "✕"


def test_resolution_clef_avec_inversion_armure(tmp_path: Path) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path,
        ["ClefFa si3 = S", "ClefFa sib3 = s", "si3 = G"],
    )
    regles = gp.charger_regles(fichier)

    # Sib3 écrit sous l'armure de Ré mineur : inversion -> si3 (59) effective.
    sib = note(58, 6, -1, Fraction(-1, 2), clef="fa")
    sib.key_alts = dict(ARMURE_RE_MINEUR)
    assert gp._resoudre_symbole(sib, regles, True) == ("S", ("fa", 59))
    assert gp._resoudre_symbole(sib, regles, False) == ("s", ("fa", 58))
    assert gp._symbole(sib, regles, True) == "S"
    assert gp._symbole(sib, regles, False) == "s"


def test_ornement_trill_preserve_clef(tmp_path: Path) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path,
        [
            "ornement.trill = +1 | 0 +1 0",
            "ClefFa do4 = L",
            "ClefFa ré4 = U",
            "do4 = g",
            "ré4 = u",
        ],
    )
    regles = gp.charger_regles(fichier)

    do4 = note(60, 0, 0, clef="fa")
    do4.ornements = ("trill",)
    # Principal +1 (ré4) et suite 0 +1 0 lus dans l'espace ClefFa.
    assert gp.formater_groupe([do4], regles) == (
        '\\markup \\concat { "U" \\lower #0.4 \\fontsize #-3 "LUL" }'
    )


def test_ornement_mordent_preserve_clef(tmp_path: Path) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path,
        [
            "ornement.mordent = 0 | -1 0",
            "ClefSol do5 = D",
            "ClefSol si4 = B",
            "do5 = d",
            "si4 = b",
        ],
    )
    regles = gp.charger_regles(fichier)

    do5 = note(72, 0, 1, clef="sol")
    do5.ornements = ("mordent",)
    assert gp.formater_groupe([do5], regles) == (
        '\\markup \\concat { "D" \\lower #0.4 \\fontsize #-3 "BD" }'
    )


def test_agrement_preserve_clef(tmp_path: Path) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path, ["ClefFa do4 = F", "do4 = G"]
    )
    regles = gp.charger_regles(fichier)

    grace = note(60, 0, 0, clef="fa", grace=Fraction(-1, 8))
    assert gp._syllabe_agrement([grace], regles) == (
        '\\markup { \\lower #0.4 \\fontsize #-3 "F" }'
    )


def test_groupe_accord_multi_clefs(tmp_path: Path) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path,
        ["ClefFa do4 = F", "ClefSol sol4 = S", "do4 = g", "sol4 = s"],
    )
    regles = gp.charger_regles(fichier)

    do_fa = note(60, 0, 0, clef="fa")
    sol_sol = note(67, 4, 0, clef="sol")
    assert gp.formater_groupe([do_fa, sol_sol], regles) == gp.citer_parole(
        "(FS)"
    )


def test_groupe_multi_clefs_ordre_global_grave_aigu() -> None:
    # Le tri porte sur le MIDI absolu, jamais sur l'espace de clef : les
    # symboles générique / ClefFa / ClefSol s'intercalent strictement du grave
    # vers l'aigu, quelle que soit la clef de chaque note.
    regles = gp.Regles(
        symboles={60: "g", 62: "f"},
        symboles_clef={
            "fa": {61: "F", 62: "F2"},
            "sol": {63: "S", 64: "S2"},
        },
    )
    notes = [
        note(64, 2, 0, clef="sol"),
        note(60, 0, 0, clef=""),
        note(63, 1, 0, alteration=Fraction(1, 2), clef="sol"),
        note(62, 1, 0, clef="fa"),
        note(61, 0, 0, alteration=Fraction(1, 2), clef="fa"),
    ]
    assert gp.formater_groupe(notes, regles) == gp.citer_parole("(gFF2SS2)")


def test_symboles_clef_couleur_et_exposant_dans_les_deux_sens(
    tmp_path: Path,
) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path,
        [
            "groupe_debut = (",
            "groupe_fin   = )",
            "ordre_groupe = grave_aigu",
            "repli        = ✕",
            "la3     = g",
            "ClefFa la3 = u",
            "ClefSol la3 = k",
        ],
    )
    regles = gp.charger_regles(fichier)
    la3_fa = note(57, 5, -1, clef="fa")
    la3_sol = note(57, 5, -1, clef="sol")
    la3_generique = note(57, 5, -1, clef="")

    couleur = "rgb-color 0.42 0.06 0.10"
    assert gp.formater_groupe([la3_fa], regles) == (
        f'\\markup \\with-color #({couleur}) \\concat {{ "u" \\super "k" }}'
    )
    assert gp.formater_groupe([la3_sol], regles) == (
        f'\\markup \\with-color #({couleur}) \\concat {{ "k" \\super "u" }}'
    )
    # Symbole générique (aucune règle de clef) : rendu inchangé.
    assert gp.formater_groupe([la3_generique], regles) == gp.citer_parole("g")
    # Option désactivée : sortie strictement identique au rendu historique.
    assert gp.formater_groupe([la3_fa], regles, symboles_clef=False) == '"u"'
    assert gp.formater_groupe([la3_sol], regles, symboles_clef=False) == '"k"'
    assert (
        gp.formater_groupe([la3_generique], regles, symboles_clef=False)
        == gp.citer_parole("g")
    )
    # Note d'agrément colorée : markup coloré conservé dans l'exposant bas.
    grace_fa = note(57, 5, -1, clef="fa", grace=Fraction(-1, 8))
    assert gp._syllabe_agrement([grace_fa], regles) == (
        f"\\markup {{ \\lower #0.4 \\fontsize #-3 "
        f'\\with-color #({couleur}) \\concat {{ "u" \\super "k" }} }}'
    )
    assert gp._syllabe_agrement([grace_fa], regles, symboles_clef=False) == (
        '\\markup { \\lower #0.4 \\fontsize #-3 "u" }'
    )


def test_symboles_clef_autre_clef_absente_reste_inchangee(
    tmp_path: Path,
) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path,
        ["repli = ✕", "ClefFa do4 = F", "do4 = G"],
    )
    regles = gp.charger_regles(fichier)
    do4 = note(60, 0, 0, clef="fa")
    # ClefSol ne définit pas do4 : ni couleur ni exposant.
    assert gp.formater_groupe([do4], regles) == '"F"'
    # Clef d'ut : règle générique uniquement, jamais colorée.
    assert gp.formater_groupe([note(60, 0, 0, clef="")], regles) == '"G"'


def test_symboles_clef_groupe_et_ornement(tmp_path: Path) -> None:
    fichier = _ecrire_regles_clefs(
        tmp_path,
        [
            "groupe_debut = (",
            "groupe_fin   = )",
            "ordre_groupe = grave_aigu",
            "repli        = ✕",
            "ornement.trill = +1 | 0 +1 0",
            "la3     = g",
            "ClefFa la3 = u",
            "ClefSol la3 = k",
            "ClefFa do4 = à",
            "ClefSol do4 = f",
            "ClefFa ré4 = U",
            "ClefSol ré4 = H",
        ],
    )
    regles = gp.charger_regles(fichier)
    do4_fa = note(60, 0, 0, clef="fa")
    do4_fa.ornements = ("trill",)
    la3_fa = note(57, 5, -1, clef="fa")
    do4_sol = note(60, 0, 0, clef="sol")
    couleur = "rgb-color 0.42 0.06 0.10"
    expr_la = (
        f'\\with-color #({couleur}) \\concat {{ "u" \\super "k" }}'
    )
    expr_do = (
        f'\\with-color #({couleur}) \\concat {{ "f" \\super "à" }}'
    )
    assert gp.formater_groupe([la3_fa, do4_sol], regles) == (
        '\\markup \\concat { "(" ' + expr_la + " " + expr_do + ' ")" }'
    )
    # Ornement : le principal coloré/exposant reste suivi de la suite abaissée.
    assert gp.formater_groupe([do4_fa], regles) == (
        f'\\markup \\concat {{ \\with-color #({couleur}) '
        '\\concat { "U" \\super "H" } '
        '\\lower #0.4 \\fontsize #-3 "àUà" }'
    )
    assert gp.formater_groupe(
        [la3_fa, do4_sol], regles, symboles_clef=False
    ) == gp.citer_parole("(uf)")


def test_symboles_clef_mode_rythme_et_evenements(tmp_path: Path) -> None:
    import annotations_paroles as ap

    fichier = _ecrire_regles_clefs(
        tmp_path,
        [
            "groupe_debut = (",
            "groupe_fin   = )",
            "ordre_groupe = grave_aigu",
            "repli        = ✕",
            "la3     = g",
            "ClefFa la3 = u",
            "ClefSol la3 = k",
        ],
    )
    regles = gp.charger_regles(fichier)
    couleur = "rgb-color 0.42 0.06 0.10"
    la3_fa = note(57, 5, -1, clef="fa")
    item = gp.ItemGroupe(57, "u", None, (la3_fa,), autre_clef="k")
    assert ap.formater_attaque_rythme([item], [0], gp.citer_parole) == (
        f'\\markup \\overlay {{ \\with-color #({couleur}) '
        '\\concat { "u" \\super "k" } }'
    )
    assert ap.formater_attaque_rythme(
        [gp.ItemGroupe(57, "u", None, (la3_fa,))], [0], gp.citer_parole
    ) == '"u"'

    extraction = gp.Extraction(
        version="2.26.0",
        end=Fraction(1),
        barres=[],
        notes=[la3_fa],
        attaques=[gp.Attaque(moment=Fraction(0), notes=[la3_fa])],
    )
    actifs, _ = gp.construire_evenements(
        extraction, regles, rythme=True, symboles_clef=True
    )
    inactifs, _ = gp.construire_evenements(
        extraction, regles, rythme=True, symboles_clef=False
    )
    parole_active = next(e.parole for e in actifs if e.est_attaque)
    parole_inactive = next(e.parole for e in inactifs if e.est_attaque)
    assert "\\super" in parole_active and couleur in parole_active
    assert parole_inactive == '"u"'
    assert "\\super" not in next(e.texte for e in inactifs if e.est_attaque)


def test_cli_option_symboles_clef_defaut_et_desactivation(
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    partition = tmp_path / "demo.ly"
    partition.write_text('\\version "2.26.0"\n', encoding="utf-8")
    appels: list[dict] = []

    def faux_executer(**kwargs):
        appels.append(kwargs)
        return 0

    monkeypatch.setattr(gp, "executer", faux_executer)
    assert gp.main([str(partition)]) == 0
    assert appels[-1]["symboles_clef"] is True
    assert gp.main([str(partition), "--no-symboles-clef"]) == 0
    assert appels[-1]["symboles_clef"] is False
    assert gp.main([str(partition), "--symboles-clef"]) == 0
    assert appels[-1]["symboles_clef"] is True


SOURCE_SYMBOLES_CLEF = r"""\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff { \clef treble \time 4/4 c'1 | }
    \new Staff { \clef bass \time 4/4 c2 c4 c4 | }
  >>
  \layout {}
}
"""


@besoin_lilypond
def test_symboles_clef_compilation_classique_et_rythme(
    tmp_path: Path,
) -> None:
    regles = _ecrire_regles_clefs(
        tmp_path,
        [
            "groupe_debut = (",
            "groupe_fin   = )",
            "ordre_groupe = grave_aigu",
            "repli        = ?{note}",
            "ornement.trill = +1 | 0 +1 0",
            "ClefFa do3 = l",
            "ClefSol do3 = k",
            "ClefFa do4 = f",
            "ClefSol do4 = s",
        ],
    )
    for nom, rythme in (("classique", False), ("rythme", True)):
        _, _, compilation, bloc, _ = _generer_et_compiler(
            tmp_path,
            f"symboles_{nom}",
            SOURCE_SYMBOLES_CLEF,
            regles_path=regles,
            rythme=rythme,
        )
        assert compilation.ok, compilation.sortie
        assert not compilation.barcheck
        assert "\\super" in bloc
        assert "rgb-color 0.42 0.06 0.10" in bloc
    _, _, compilation_off, bloc_off, _ = _generer_et_compiler(
        tmp_path,
        "symboles_desactives",
        SOURCE_SYMBOLES_CLEF,
        regles_path=regles,
        rythme=True,
        symboles_clef=False,
    )
    assert compilation_off.ok, compilation_off.sortie
    assert "\\super" not in bloc_off
    assert "rgb-color" not in bloc_off


def test_parser_tsv_colonne_clef_et_retrocompatibilite() -> None:
    champ_clef = ["clefs.F", "clefs.G", "clefs.C", ""]
    for glyphe, attendu in zip(champ_clef, ["fa", "sol", "", ""]):
        ligne = "\t".join(
            [
                "NOTE",
                "0/1:0/1",
                "1",
                "0/1:0/1",
                "v",
                "s",
                "0",
                "0",
                "0",
                "60",
                "1/4",
                "0",
                "",
                "",
                glyphe,
            ]
        )
        extraction = gp._parser_tsv(ligne + "\n")
        assert extraction.notes[0].clef == attendu

    # Rétrocompatibilité : absence des colonnes clef (14) et armure (13).
    ligne_sans_clef = "\t".join(
        [
            "NOTE",
            "0/1:0/1",
            "1",
            "0/1:0/1",
            "v",
            "s",
            "0",
            "0",
            "0",
            "60",
            "1/4",
            "0",
            "",
            "",
        ]
    )
    extraction = gp._parser_tsv(ligne_sans_clef + "\n")
    assert extraction.notes[0].clef == ""

    ligne_courte = "\t".join(
        [
            "NOTE",
            "0/1:0/1",
            "1",
            "0/1:0/1",
            "v",
            "s",
            "0",
            "0",
            "0",
            "60",
            "1/4",
            "0",
        ]
    )
    extraction = gp._parser_tsv(ligne_courte + "\n")
    assert extraction.notes[0].clef == ""


def test_rapport_clefs_utilisees_et_inutilisees() -> None:
    regles = gp.Regles(
        symboles={67: "g"},
        noms={67: "sol4"},
        entrees=[(67, "sol4")],
        symboles_clef={"fa": {60: "f"}, "sol": {60: "s", 64: "m"}},
        noms_clef={
            "fa": {60: "ClefFa do4"},
            "sol": {60: "ClefSol do4", 64: "ClefSol mi4"},
        },
        entrees_clef=[
            ("fa", 60, "ClefFa do4"),
            ("sol", 60, "ClefSol do4"),
            ("sol", 64, "ClefSol mi4"),
        ],
        repli="?{note}",
    )
    do_fa = note(60, 0, 0, clef="fa")
    do_sol = note(60, 0, 0, clef="sol")
    mi_sol = note(64, 2, 0, clef="sol")
    mi_fa = note(64, 2, 0, clef="fa")  # aucune règle ClefFa pour mi4
    sol_generique = note(67, 4, 0, clef="")
    notes = [do_fa, do_sol, mi_sol, mi_fa, sol_generique]
    extraction = gp.Extraction(
        version="2.26.0",
        end=Fraction(1),
        barres=[],
        notes=notes,
        attaques=[
            gp.Attaque(moment=Fraction(0), notes=[do_fa]),
            gp.Attaque(moment=Fraction(1, 4), notes=[do_sol]),
            gp.Attaque(moment=Fraction(1, 2), notes=[mi_sol, mi_fa]),
            gp.Attaque(moment=Fraction(3, 4), notes=[sol_generique]),
        ],
    )
    rapport = gp.construire_rapport(
        extraction,
        regles,
        "clefs.ly",
        [],
        None,
        "clefs-lilycore.ly",
        Fraction(1),
    )
    sans_symbole = rapport.split("--- Hauteurs sans symbole ---")[1].split(
        "---"
    )[0]
    inutilisees = rapport.split(
        "--- Entrées de regles.txt jamais utilisées ---"
    )[1].split("---")[0]
    # La note mi4 en clef de fa reste sans symbole, bien que mi4 existe en sol.
    assert "mi4" in sans_symbole
    # Toutes les entrées utilisées (générique + clefs) sont retirées.
    assert "sol4" not in inutilisees
    assert "ClefFa do4" not in inutilisees
    assert "ClefSol do4" not in inutilisees
    assert "ClefSol mi4" not in inutilisees


def test_rapport_hauteur_ornement_clef_utilisee() -> None:
    regles = gp.Regles(
        symboles_clef={"fa": {60: "L", 62: "U"}},
        noms_clef={"fa": {60: "ClefFa do4", 62: "ClefFa ré4"}},
        entrees_clef=[
            ("fa", 60, "ClefFa do4"),
            ("fa", 62, "ClefFa ré4"),
        ],
        ornements={"trill": gp.RegleOrnement("trill", 1, (0,))},
        repli="?{note}",
    )
    do4 = note(60, 0, 0, clef="fa")
    do4.ornements = ("trill",)
    extraction = gp.Extraction(
        version="2.26.0",
        end=Fraction(1),
        barres=[],
        notes=[do4],
        attaques=[gp.Attaque(moment=Fraction(0), notes=[do4])],
    )
    rapport = gp.construire_rapport(
        extraction,
        regles,
        "ornement-clef.ly",
        [],
        None,
        "ornement-clef-lilycore.ly",
        Fraction(1),
    )
    sans_symbole = rapport.split("--- Hauteurs sans symbole ---")[1].split(
        "---"
    )[0]
    inutilisees = rapport.split(
        "--- Entrées de regles.txt jamais utilisées ---"
    )[1].split("---")[0]
    assert "Aucune" in sans_symbole
    # La hauteur ré4 (principale du trille) compte comme utilisée.
    assert "ClefFa do4" not in inutilisees
    assert "ClefFa ré4" not in inutilisees


def test_extract_events_clef_glyph() -> None:
    texte = EXTRACTEUR_LY.read_text(encoding="utf-8")
    assert "extract-clef-glyph" in texte
    assert "clefGlyph" in texte
    assert "clef-glyph" in texte


SOURCE_CLEFS_INTEGRATION = r"""\version "2.24.4"
\score {
  \new PianoStaff <<
    \new Staff = "haut" {
      \clef treble
      \time 4/4
      c'4 d'4 e'4 f'4 |
      \clef bass
      g4 a4 b4 c'4 |
      \clef alto
      c'4 d'4 e'4 f'4 |
    }
    \new Staff = "bas" {
      \clef bass
      \time 4/4
      c4 c4 c4 \change Staff = "haut" c'4 |
      \change Staff = "bas"
      c4 c4 c4 c4 |
      c4 c4 c4 c4 |
    }
  >>
}
"""


@besoin_lilypond
def test_integration_clefs_pianostaff_et_change_staff(tmp_path: Path) -> None:
    regles = _ecrire_regles_clefs(
        tmp_path,
        [
            "groupe_debut = (",
            "groupe_fin   = )",
            "ordre_groupe = grave_aigu",
            "repli        = ?{note}",
            "do4 = G",
            "ClefFa do4 = F",
            "ClefSol do4 = S",
        ],
    )
    extraction, _, compilation, bloc, sortie = _generer_et_compiler(
        tmp_path,
        "clefs",
        SOURCE_CLEFS_INTEGRATION,
        regles_path=regles,
        symboles_clef=False,
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert compilation.pdf is not None and compilation.pdf.exists()
    assert "parolesAuto = \\lyricmode" in sortie

    # Extraction : clefs sol (début), fa (changement de clef), ut -> "" (alto),
    # et \change Staff : la note passe sur la portée « haut », clef sol active.
    notes = extraction.notes
    assert any(
        n.staff == "haut" and n.moment == Fraction(0) and n.clef == "sol"
        for n in notes
    )
    assert any(
        n.staff == "haut" and n.moment == Fraction(1) and n.clef == "fa"
        for n in notes
    )
    assert any(
        n.staff == "haut" and n.moment == Fraction(2) and n.clef == ""
        for n in notes
    )
    croisee = [
        n
        for n in notes
        if n.staff == "haut"
        and n.moment == Fraction(3, 4)
        and n.midi == 60
    ]
    assert croisee and croisee[0].clef == "sol"
    assert any(n.staff == "bas" and n.clef == "fa" for n in notes)

    # Paroles : chaque clef active utilise son propre symbole (prioritaire),
    # vérifié dans le rendu classique (rythme désactivé) pour les groupes.
    evenements_classique, _ = gp.construire_evenements(
        extraction,
        gp.charger_regles(regles),
        rythme=False,
        symboles_clef=False,
    )
    bloc_classique = gp.rendre_paroles(evenements_classique, extraction)
    assert gp.citer_parole("(?cS)") in bloc_classique  # do4 en clef de sol
    assert gp.citer_parole("(?cF)") in bloc_classique  # do4 en clef de fa
    assert gp.citer_parole("(?cG)") in bloc_classique  # do4 en clef d'ut
    assert gp.citer_parole("(S?f')") in bloc_classique  # accord inter-portées


# ---------------------------------------------------------------------------
# 13. Multi-\score : parser, injection, rapports, anacrouses et agréments
# ---------------------------------------------------------------------------


def _ligne_tsv_note(
    midi: int = 60,
    moment: str = "0/1:0/1",
    duree: str = "1/4",
    tied: str = "0",
    staff: str = "s",
    voice: str = "v",
    bar: str = "1",
) -> str:
    """Ligne ``NOTE`` minimale (12 colonnes historiques)."""

    return "\t".join(
        [
            "NOTE",
            moment,
            bar,
            moment,
            voice,
            staff,
            "0",
            "0",
            "0",
            str(midi),
            duree,
            tied,
        ]
    )


def test_parser_tsv_sans_marqueur_score_retrocompatible() -> None:
    tsv = "\n".join(
        [
            "VERSION\t2.26.0",
            "END\t1/4",
            "BAR\t0\t1\t1/4\t4/4",
            _ligne_tsv_note(),
        ]
    )
    extraction = gp._parser_tsv(tsv + "\n")
    assert extraction.scores == []
    assert extraction.extractions_scores == [extraction]
    assert extraction.extractions_scores[0] is extraction
    assert extraction.version == "2.26.0"


def test_parser_tsv_un_seul_marqueur_score() -> None:
    tsv = "\n".join(
        [
            "VERSION\t2.26.0",
            "SCORE\t1",
            "END\t1/4",
            "BAR\t0\t1\t1/4\t4/4",
            _ligne_tsv_note(),
        ]
    )
    extraction = gp._parser_tsv(tsv + "\n")
    assert extraction.scores == []
    assert len(extraction.extractions_scores) == 1
    assert extraction.extractions_scores[0] is extraction


def test_parser_tsv_multi_score_version_et_liaisons_isolees() -> None:
    tsv = "\n".join(
        [
            "VERSION\t2.26.0",
            "SCORE\t1",
            "END\t1/4",
            "BAR\t0\t1\t1/4\t4/4",
            _ligne_tsv_note(midi=60, tied="0"),
            "SCORE\t2",
            "END\t1/4",
            "BAR\t0\t1\t1/4\t4/4",
            _ligne_tsv_note(midi=60, tied="1"),
        ]
    )
    extraction = gp._parser_tsv(tsv + "\n")
    mouvements = extraction.extractions_scores
    assert len(mouvements) == 2
    # Version propagée sur chaque mouvement (VERSION n'est que dans le 1er).
    assert [m.version for m in mouvements] == ["2.26.0", "2.26.0"]
    # Aucune référence circulaire : repr et égalité sans RecursionError.
    assert repr(extraction)
    assert extraction == extraction
    assert all(m is not extraction for m in mouvements)
    assert [len(m.barres) for m in mouvements] == [1, 1]
    # Liaisons isolées par score : la note liée du score 2 est orpheline.
    assert mouvements[0].notes[0].tied is False
    assert mouvements[1].notes[0].tied is False
    assert mouvements[1].notes[0].son_duree == Fraction(1, 4)


@pytest.mark.parametrize(
    ("index", "total", "attendu"),
    [
        (0, 1, "parolesAuto"),
        (0, 2, "parolesAutoA"),
        (1, 2, "parolesAutoB"),
        (25, 27, "parolesAutoZ"),
        (26, 27, "parolesAutoAA"),
    ],
)
def test_nom_variable_score_suffixes(index: int, total: int, attendu: str) -> None:
    assert gp.nom_variable_score("parolesAuto", index, total) == attendu


SOURCE_MULTI_MIDI_ONLY = r'''\version "2.24.4"
\markup \italic "Reprise"
\book {
  \score { \new Staff { \time 4/4 c'1 | } \layout { } }
  \score { \new Staff { \time 4/4 d'1 | } \layout { } }
  \score { \new Staff { \time 4/4 e'1 | } \midi { } }
}
'''


@besoin_lilypond
def test_multi_score_midi_only_et_markup_sans_accolades(tmp_path: Path) -> None:
    source = tmp_path / "multi-midi.ly"
    source.write_text(SOURCE_MULTI_MIDI_ONLY, encoding="utf-8")
    sortie = tmp_path / "multi-midi-lilycore.ly"
    resultat = gp.traiter_fichier(
        source,
        regles_path=_ecrire_regles_synthetiques(tmp_path),
        sortie_path=sortie,
        compiler=True,
        use_cache=False,
    )
    assert resultat.code == 0, resultat.erreur
    compilation = resultat.compilation
    assert compilation is not None and compilation.ok, compilation and compilation.sortie
    assert not compilation.barcheck

    texte = sortie.read_text(encoding="utf-8")
    assert '\\markup \\italic "Reprise"' in texte
    assert "parolesAutoA = \\lyricmode" in texte
    assert "parolesAutoB = \\lyricmode" in texte
    assert "\\new Lyrics { \\parolesAutoA }" in texte
    assert "\\new Lyrics { \\parolesAutoB }" in texte
    assert texte.count("\\new Lyrics") == 2
    # Le \score MIDI-only ne reçoit aucune ligne de paroles.
    midi = texte.find("\\midi")
    debut_score = texte.rfind("\\score", 0, midi)
    assert "\\new Lyrics" not in texte[debut_score:midi]


SOURCE_MULTI_BOOK = r'''\version "2.24.4"
\book {
  \bookpart {
    \score { \new Staff { \time 4/4 c'1 | } \layout { } }
  }
  \bookpart {
    \score { \new Staff { \time 4/4 d'1 | } \layout { } }
  }
}
'''


@besoin_lilypond
def test_multi_score_book_bookpart_et_idempotence(tmp_path: Path) -> None:
    source = tmp_path / "multi-book.ly"
    source.write_text(SOURCE_MULTI_BOOK, encoding="utf-8")
    sortie = tmp_path / "multi-book-lilycore.ly"
    resultat = gp.traiter_fichier(
        source,
        regles_path=_ecrire_regles_synthetiques(tmp_path),
        sortie_path=sortie,
        compiler=True,
        use_cache=False,
    )
    assert resultat.code == 0, resultat.erreur
    compilation = resultat.compilation
    assert compilation is not None and compilation.ok, compilation and compilation.sortie
    assert not compilation.barcheck

    texte1 = sortie.read_text(encoding="utf-8")
    assert texte1.count("\\new Lyrics") == 2
    assert "\\new Lyrics { \\parolesAutoA }" in texte1
    assert "\\new Lyrics { \\parolesAutoB }" in texte1
    # Variables définies au top-level, avant le \book.
    assert texte1.index("parolesAutoA = \\lyricmode") < texte1.index("\\book")
    assert texte1.index("parolesAutoB = \\lyricmode") < texte1.index("\\book")

    sortie2 = tmp_path / "multi-book-lilycore-2.ly"
    resultat2 = gp.traiter_fichier(
        sortie,
        regles_path=_ecrire_regles_synthetiques(tmp_path),
        sortie_path=sortie2,
        compiler=False,
        use_cache=False,
    )
    assert resultat2.code == 0, resultat2.erreur
    assert sortie2.read_text(encoding="utf-8") == texte1


def test_multi_score_desaccord_leve_valueerror(tmp_path: Path) -> None:
    source = tmp_path / "mono.ly"
    source.write_text(
        '\\version "2.24.4"\n'
        "\\score { \\new Staff { \\time 4/4 c'1 | } \\layout { } }\n",
        encoding="utf-8",
    )
    with pytest.raises(ValueError, match="génération multi-score impossible"):
        gp.generer_lilycore(
            source,
            tmp_path / "mono-lilycore.ly",
            [
                ("parolesAutoA", BLOC_SIMPLE),
                ("parolesAutoB", BLOC_SIMPLE),
            ],
            "2.24.4",
        )


SOURCE_RAPPORT_MULTI = r'''\version "2.24.4"
\score { \new Staff { \time 4/4 r2 d''2 | } \layout { } }
\score { \new Staff { \time 4/4 d''1 | } \layout { } }
'''


@besoin_lilypond
def test_rapport_multi_score_ordre_mouvements(tmp_path: Path) -> None:
    source = tmp_path / "rapport-multi.ly"
    source.write_text(SOURCE_RAPPORT_MULTI, encoding="utf-8")
    resultat = gp.traiter_fichier(
        source,
        regles_path=_ecrire_regles_synthetiques(tmp_path),
        sortie_path=tmp_path / "rapport-multi-lilycore.ly",
        compiler=False,
        use_cache=False,
    )
    assert resultat.code == 0, resultat.erreur
    rapport = resultat.rapport
    assert "Mouvements (\\score): 2" in rapport
    assert "--- Mouvements ---" in rapport
    assert "Notes (têtes)     : 2" in rapport
    assert "Attaques          : 2" in rapport
    assert "Barres |          : 2" in rapport
    lignes = [ligne for ligne in rapport.splitlines() if "MIDI 74" in ligne]
    assert len(lignes) == 1
    # Mvt 1 à t=1/2 contre mvt 2 à t=0 : la première occurrence reste le mvt 1.
    assert "première à mouvement 1" in lignes[0]
    assert "mouvement 2" not in lignes[0]


SOURCES_ANACROUSES = {
    "partial_silence_reprise": r'''\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    \partial 4
    r8 g'8
    \bar ":..:"
    c'4 d'4 e'4 f'4 |
    g'2 r2 |
  }
  \layout { }
}
''',
    "repeat_volta_alternative": r'''\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    \partial 4
    c'8 d'8
    e'4 f'4 g'4 a'4 |
    \repeat volta 2 {
      b'4 c''4 d''4 e''4 |
    }
    \alternative {
      { f''2 r2 | }
      { \partial 4 g''8 a''8 | }
    }
  }
  \layout { }
}
''',
    "changement_time_partial": r'''\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    c'1 |
    \time 3/4
    \partial 4
    d'4
    e'2. |
    f'2. |
  }
  \layout { }
}
''',
}


@besoin_lilypond
@pytest.mark.parametrize("nom", sorted(SOURCES_ANACROUSES))
def test_anacrouses_et_reprises_compilent(tmp_path: Path, nom: str) -> None:
    _, _, compilation, _, texte = _generer_et_compiler(
        tmp_path, nom, SOURCES_ANACROUSES[nom]
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert "\\partial" in texte
    if nom == "partial_silence_reprise":
        assert '\\bar ":..:"' in texte
    elif nom == "repeat_volta_alternative":
        assert "\\repeat volta 2" in texte
        assert "\\alternative" in texte
    else:
        assert "\\time 3/4" in texte


SOURCE_GRACES_POLY = r'''\version "2.24.4"
\score {
  \new PianoStaff <<
    \new Staff = "md" { \time 4/4 \grace { d'8 e'8 } c'1 | }
    \new Staff = "mg" { \clef bass \time 4/4 \grace { s8. g16 } c1 | }
  >>
  \layout { }
}
'''


@besoin_lilypond
@pytest.mark.parametrize("agrements", [False, True])
def test_agrements_graces_polyphoniques_chevauchees(
    tmp_path: Path, agrements: bool
) -> None:
    _, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, f"graces-poly-{agrements}", SOURCE_GRACES_POLY, agrements=agrements
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    if agrements:
        assert "\\lower #0.4" in bloc
        # Durées exactes 8, 16, 16 (écarts entre groupes de grâces).
        assert "}8" in bloc
        assert bloc.count("}16") == 2
    else:
        # Une seule durée totale (jamais la somme des grâces chevauchantes).
        assert "\\grace { \\skip 4 }" in bloc
        assert "\\skip 16*5" not in bloc


SOURCES_GRACE_CIBLE = {
    "grace_avant_silence": r'''\version "2.24.4"
\score {
  \new Staff { \time 2/4 \grace { d'16 } r2 | c'2 | }
  \layout { }
}
''',
    "grace_avant_note_liee": r'''\version "2.24.4"
\score {
  \new Staff { \time 4/4 c'1~ | \grace { d'16 } c'1 | }
  \layout { }
}
''',
}


@besoin_lilypond
@pytest.mark.parametrize("nom", sorted(SOURCES_GRACE_CIBLE))
@pytest.mark.parametrize("agrements", [False, True])
def test_agrements_grace_avant_silence_et_note_liee(
    tmp_path: Path, nom: str, agrements: bool
) -> None:
    _, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path,
        f"{nom}-{agrements}",
        SOURCES_GRACE_CIBLE[nom],
        agrements=agrements,
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    if agrements:
        assert "\\lower #0.4" in bloc
    else:
        assert "\\grace { \\skip 16 }" in bloc


SOURCE_AFTERGRACE = r'''\version "2.24.4"
\score {
  \new Staff {
    \time 4/4
    \afterGrace c'1 { d'16 e'16 } |
    f'1 |
  }
  \layout { }
}
'''


@besoin_lilypond
@pytest.mark.parametrize("agrements", [False, True])
def test_agrements_aftergrace(tmp_path: Path, agrements: bool) -> None:
    _, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, f"aftergrace-{agrements}", SOURCE_AFTERGRACE, agrements=agrements
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    # La grâce suit la note principale de 3/4 : 2. (3/4) + \skip 4 (1/4) = 1.
    note_sol = '\\markup \\overlay { \\lcBand #"sol" #0 "L" }2.'
    assert note_sol in bloc
    assert bloc.index(note_sol) < bloc.index("\\grace")
    assert valeur_lilypond("2.") + valeur_lilypond("4") == Fraction(1)
    if agrements:
        assert "\\lower #0.4" in bloc
    else:
        assert "\\grace { \\skip 8 }" in bloc


# ---------------------------------------------------------------------------
# 14. Annotations visuelles : liaisons de tenue (crochets vectoriels)
# ---------------------------------------------------------------------------


def _note_liee(
    moment: Fraction,
    duree: Fraction,
    son_duree: Fraction,
    midi: int,
    *,
    voice: str = "v1",
    staff: str = "s1",
    est_liee_depart: bool = True,
) -> gp.Note:
    n = note(
        midi,
        0,
        0,
        moment=moment,
        duree=duree,
        voice=voice,
        staff=staff,
    )
    n.son_duree = son_duree
    n.est_liee_depart = est_liee_depart
    return n


def _item_rythme(
    midi: int,
    principal: str,
    moment: Fraction,
    son_duree: Fraction,
    *,
    suite: str | None = None,
    voice: str = "v1",
    staff: str = "s1",
    clef: str = "",
) -> gp.ItemGroupe:
    """Élément d'attaque synthétique pour la couche ``rythme``."""

    n = _note_liee(
        moment,
        son_duree,
        son_duree,
        midi,
        voice=voice,
        staff=staff,
        est_liee_depart=False,
    )
    n.clef = clef
    return gp.ItemGroupe(midi, principal, suite, (n,))


def _calculer_rythme_synthetique(
    attaques: list[tuple[Fraction, list[gp.ItemGroupe]]],
    fin: Fraction,
    *,
    ordre: str = "grave_aigu",
    silence: str = "⏚",
) -> gp.ResultatRythme:
    notes = [n for _, items in attaques for item in items for n in item.notes]
    return gp.calculer_rythme(
        attaques, notes, fin, ordre, silence, gp.citer_parole
    )


def _pistes_par_midi(res: gp.ResultatRythme) -> dict[int, int]:
    return {element.midi: element.piste for element in res.elements}


def test_options_annotations_et_preambule_modulaire() -> None:
    import annotations_paroles as ap

    assert gp.OptionsAnnotations().rythme is True
    assert gp.OptionsAnnotations().actives == ("rythme",)
    assert gp.OptionsAnnotations(rythme=False).actives == ()

    # Aucune couche active -> préambule strictement vide (aucun code résiduel).
    assert ap.construire_preambule_annotations(()) == ""
    assert ap.couches_requises_pour_blocs(['parolesAuto = \\lyricmode { "a"4 "b"4 }']) == ()
    assert ap.couches_requises_pour_blocs(
        ['parolesAuto = \\lyricmode { \\lcBarStart #1 #0 "a" "a" "a"2 }']
    ) == ("rythme",)
    assert ap.couches_requises_pour_blocs(
        ['parolesAuto = \\lyricmode { \\lcBarStop #1 ##f }']
    ) == ("rythme",)
    assert ap.couches_requises_pour_blocs(
        ['parolesAuto = \\lyricmode { \\lcFaMax #0 "a"4 }']
    ) == ("rythme",)

    preambule = ap.construire_preambule_annotations(("rythme",))
    assert gp.MARQUEUR_ANNOTATIONS_DEBUT in preambule
    assert gp.MARQUEUR_ANNOTATIONS_FIN in preambule
    assert "lc-lyric-annotations-engraver" in preambule
    assert "lc-register-annotation-layer!" in preambule
    assert "lc-rhythm-dy 3.2" in preambule
    assert "lc-rhythm-ink-above 2.0" in preambule
    assert "lc-rhythm-ink-below 0.85" in preambule
    assert "lc-rhythm-bar-mid-y 0.58" in preambule
    assert "lc-rhythm-thickness-factor 0.8" in preambule
    assert "lc-rhythm-end-lyric-gap 0.32" in preambule
    assert "lc-rhythm-end-bar-gap 0.35" in preambule
    assert "lc-rhythm-min-length 0.12" in preambule
    assert "lc-rhythm-gray 0.45" in preambule
    assert "lc-rhythm-sep-gap 1.4" in preambule
    assert "lc-rhythm-sep-thickness-factor 0.7" in preambule
    assert "lc-rhythm-sep-dash 0.10" in preambule
    assert "lc-rhythm-sep-step 0.45" in preambule
    assert "lcBarStart" in preambule and "lcBarStop" in preambule
    assert "lcFaMax" in preambule
    assert "lcBand" in preambule and "lcSilenceBoth" in preambule
    assert "lc-rhythm-separator-stencil" in preambule
    assert "lc-rhythm-system-fa-max" in preambule
    assert "lc-rhythm-fa-max-local" in preambule
    assert "lc-rhythm-known-fa-max" in preambule
    assert "lc-rhythm-separator-y" in preambule
    assert "LyricText.stencil = #lc-rhythm-lyric-stencil" in preambule
    assert "lcTieStart" not in preambule
    assert "lcTieStop" not in preambule

    # Suppression idempotente du préambule (LF et CRLF).
    source = '\\version "2.26.0"\n\nparolesAuto = \\lyricmode { "a"1 }\n'
    avec = '\\version "2.26.0"\n\n' + preambule.rstrip("\n") + '\n\nparolesAuto = \\lyricmode { "a"1 }\n'
    assert ap.retirer_preambule_annotations(avec) == source
    assert ap.retirer_preambule_annotations(avec.replace("\n", "\r\n")) == source.replace(
        "\n", "\r\n"
    )
    assert ap.retirer_preambule_annotations(source) == source

    with pytest.raises(ValueError, match="couche d'annotations inconnue"):
        ap.construire_preambule_annotations(("inconnue",))


def test_formater_attaque_rythme_empilement_et_silences() -> None:
    import annotations_paroles as ap

    assert ap.formater_y_piste(0) == "0"
    assert ap.formater_y_piste(1) == "3.2"
    assert ap.formater_y_piste(Fraction(1, 2)) == "1.6"
    assert ap.formater_y_piste(2) == "6.4"

    la = gp.ItemGroupe(57, "é", None, ())
    do = gp.ItemGroupe(60, "L", None, ())
    orne = gp.ItemGroupe(62, "d", "gng", ())

    # Une seule note sans ornement sur la piste 0 : chaîne simple.
    assert ap.formater_attaque_rythme([do], [0], gp.citer_parole) == '"L"'
    # Ornement sur piste 0 : overlay (sans parenthèses de groupe).
    assert ap.formater_attaque_rythme([orne], [0], gp.citer_parole) == (
        '\\markup \\overlay { \\concat { "d" '
        '\\lower #0.4 \\fontsize #-3 "gng" } }'
    )
    # Accord empilé verticalement, aligné à gauche, jamais côte à côte.
    assert ap.formater_attaque_rythme(
        [la, do, orne], [0, 1, 2], gp.citer_parole
    ) == (
        '\\markup \\overlay { "é" \\raise #3.2 "L" '
        '\\raise #6.4 \\concat { "d" \\lower #0.4 \\fontsize #-3 "gng" } }'
    )
    # Note seule décalée sur une piste > 0 (barre tenue sur la piste 0).
    assert ap.formater_attaque_rythme([do], [1], gp.citer_parole) == (
        '\\markup \\overlay { \\raise #3.2 "L" }'
    )
    # Aucune parenthèse de groupe n'est utilisée.
    assert "(" not in ap.formater_attaque_rythme([la, do], [0, 1], gp.citer_parole)

    # Silences : symbol simple, centrage demi-piste, plusieurs blocs empilés.
    assert ap.formater_silence_rythme([Fraction(0)], "⏚", gp.citer_parole) == '"⏚"'
    assert ap.formater_silence_rythme(
        [Fraction(1, 2)], "⏚", gp.citer_parole
    ) == '\\markup \\overlay { \\raise #1.6 "⏚" }'
    assert ap.formater_silence_rythme(
        [Fraction(0), Fraction(2)], "⏚", gp.citer_parole
    ) == '\\markup \\overlay { "⏚" \\raise #6.4 "⏚" }'
    assert ap.formater_silence_rythme([Fraction(0)], "", gp.citer_parole) == ""


def test_bandes_fa_sol_classification_et_markup() -> None:
    import annotations_paroles as ap

    fa = _item_rythme(60, "L", Fraction(0), Fraction(1, 2), clef="fa")
    generic_fa = _item_rythme(60, "L", Fraction(0), Fraction(1, 2), clef="")
    sol = _item_rythme(72, "⥎", Fraction(0), Fraction(1, 2), clef="sol")
    generic_sol = _item_rythme(60, "L", Fraction(0), Fraction(1, 2), clef="sol")
    assert (fa.bande, generic_fa.bande, sol.bande, generic_sol.bande) == (
        "fa",
        "fa",
        "sol",
        "sol",
    )
    # Unisson simultané mêlant les deux clefs : la bande sol l'emporte.
    uni_fa = _item_rythme(60, "L", Fraction(0), Fraction(1, 2), clef="fa")
    uni_sol = _item_rythme(60, "L", Fraction(0), Fraction(1, 2), clef="sol")
    unison = gp.ItemGroupe(
        60, "L", None, uni_fa.notes + uni_sol.notes
    )
    assert unison.bande == "sol"

    # Une note sol seule est décalée par \lcBand (décalage système dynamique).
    assert ap.formater_attaque_rythme([sol], [0], gp.citer_parole) == (
        '\\markup \\overlay { \\lcBand #"sol" #0 "⥎" }'
    )
    # Empilement mixte : fa statique sur sa piste, sol via \lcBand.
    sol_aigu = _item_rythme(76, "r", Fraction(0), Fraction(1, 2), clef="sol")
    assert ap.formater_attaque_rythme(
        [fa, sol, sol_aigu], [0, 0, 1], gp.citer_parole
    ) == (
        '\\markup \\overlay { "L" \\lcBand #"sol" #0 "⥎" '
        '\\lcBand #"sol" #1 "r" }'
    )
    assert ap.formater_attaque_rythme(
        [fa], [1], gp.citer_parole
    ) == '\\markup \\overlay { \\raise #3.2 "L" }'

    # Silences par bande et silence mixte (centrage dynamique dans l'intervalle).
    assert ap.formater_silence_rythme(
        [Fraction(0)], "⏚", gp.citer_parole, bandes=["sol"]
    ) == '\\markup \\overlay { \\lcBand #"sol" #0 "⏚" }'
    assert ap.formater_silence_rythme(
        [Fraction(1, 2)], "⏚", gp.citer_parole, bandes=["sol"]
    ) == '\\markup \\overlay { \\lcBand #"sol" #0.5 "⏚" }'
    silence_sol = gp.SilenceRythme(
        Fraction(1), Fraction(1, 2), "⏚", bande="sol"
    )
    assert ap.formater_silences_rythme(
        [silence_sol], "⏚", gp.citer_parole
    ) == '\\markup \\overlay { \\lcBand #"sol" #0.5 "⏚" }'
    silence_mixte = gp.SilenceRythme(
        Fraction(1),
        Fraction(0),
        "⏚",
        bande="mixte",
        min_fa=Fraction(0),
        max_fa=Fraction(1),
        max_sol=Fraction(2),
    )
    assert ap.formater_silences_rythme(
        [silence_mixte], "⏚", gp.citer_parole
    ) == '\\markup \\overlay { \\lcSilenceBoth #0 #2 "⏚" }'
    assert ap.formater_silences_rythme(
        [silence_mixte], "", gp.citer_parole
    ) == ""

    barre_sol = gp.BarreRythme(
        7,
        1,
        Fraction(0),
        Fraction(1),
        '"⥎"',
        '"⥎"',
        bande="sol",
    )
    assert ap.formater_debut_barre(barre_sol) == (
        '\\lcBarStart #7 #"sol" #1 "⥎" "⥎"'
    )


def test_calculer_rythme_pistes_independantes_et_silences_par_bande() -> None:
    # La barre sol encore active ne contraint pas la nouvelle composante fa :
    # les pistes repartent de 0 dans chaque bande.
    attaques = [
        (
            Fraction(0),
            [
                _item_rythme(60, "L", Fraction(0), Fraction(1), clef="fa"),
                _item_rythme(67, "S", Fraction(0), Fraction(2), clef="sol"),
            ],
        ),
        (
            Fraction(1, 2),
            [_item_rythme(64, "N", Fraction(1, 2), Fraction(1, 2), clef="fa")],
        ),
        (
            Fraction(1),
            [_item_rythme(62, "M", Fraction(1), Fraction(1, 2), clef="fa")],
        ),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(3))
    pistes = {
        (e.moment, e.midi): (e.bande, e.piste) for e in res.elements
    }
    assert pistes[(Fraction(0), 60)] == ("fa", 0)
    assert pistes[(Fraction(1, 2), 64)] == ("fa", 1)
    assert pistes[(Fraction(1), 62)] == ("fa", 0)
    assert pistes[(Fraction(0), 67)] == ("sol", 0)
    assert (res.pistes_max_fa, res.pistes_max_sol, res.pistes_max) == (2, 1, 2)

    barre_fa = next(
        b for b in res.barres if b.debut == 0 and b.bande == "fa"
    )
    barre_sol = next(b for b in res.barres if b.debut == 0 and b.bande == "sol")
    assert (barre_fa.piste, barre_fa.fin) == (0, Fraction(1))
    assert (barre_sol.piste, barre_sol.fin) == (0, Fraction(2))

    # Silence total final alimenté uniquement par la barre sol.
    silences_fin = [s for s in res.silences if s.moment == Fraction(2)]
    assert len(silences_fin) == 1
    assert silences_fin[0].bande == "sol"
    assert silences_fin[0].y_piste == Fraction(0)


def test_calculer_rythme_silences_partiels_et_mixtes() -> None:
    # Silences partiels simultanés dans les deux bandes.
    attaques = [
        (
            Fraction(0),
            [
                _item_rythme(60, "L", Fraction(0), Fraction(1), clef="fa"),
                _item_rythme(67, "S", Fraction(0), Fraction(1), clef="sol"),
                _item_rythme(72, "A", Fraction(0), Fraction(2), clef="sol"),
            ],
        ),
        (
            Fraction(1, 2),
            [
                _item_rythme(64, "N", Fraction(1, 2), Fraction(1, 2), clef="fa"),
                _item_rythme(74, "B", Fraction(1, 2), Fraction(1, 2), clef="sol"),
            ],
        ),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(2))
    partiels = sorted(
        (s.moment, s.bande, s.y_piste)
        for s in res.silences
        if s.moment == Fraction(1)
    )
    assert partiels == [
        (Fraction(1), "fa", Fraction(0)),
        (Fraction(1), "sol", Fraction(0)),
    ]

    # Silence général alimenté par des barres entrantes des deux bandes.
    attaques_mixte = [
        (
            Fraction(0),
            [
                _item_rythme(60, "L", Fraction(0), Fraction(1), clef="fa"),
                _item_rythme(67, "S", Fraction(0), Fraction(1), clef="sol"),
            ],
        ),
        (
            Fraction(1, 2),
            [_item_rythme(64, "N", Fraction(1, 2), Fraction(1, 2), clef="fa")],
        ),
    ]
    res_mixte = _calculer_rythme_synthetique(attaques_mixte, Fraction(3, 2))
    silences_mixtes = [s for s in res_mixte.silences if s.moment == Fraction(1)]
    assert len(silences_mixtes) == 1
    silence = silences_mixtes[0]
    assert silence.bande == "mixte"
    assert (silence.min_fa, silence.max_fa, silence.max_sol) == (
        Fraction(0),
        Fraction(0),
        Fraction(0),
    )
    assert silence.symbole == "⏚"


def test_calculer_rythme_barres_condition_et_troncature_unisson() -> None:
    # Relâchée exactement à l'attaque suivante : aucune barre.
    attaques = [
        (Fraction(0), [_item_rythme(60, "L", Fraction(0), Fraction(1, 2))]),
        (Fraction(1, 2), [_item_rythme(62, "d", Fraction(1, 2), Fraction(1, 2))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(1))
    assert res.barres == []
    assert all(not e.porte_barre for e in res.elements)

    # Dernière attaque sans attaque suivante : aucune barre, même si tenue.
    res = _calculer_rythme_synthetique(
        [(Fraction(0), [_item_rythme(60, "L", Fraction(0), Fraction(1))])],
        Fraction(2),
    )
    assert res.barres == []
    assert res.elements[0].porte_barre is False

    # Enjambe au moins une attaque suivante : une barre jusqu'à fin sonnante.
    attaques = [
        (Fraction(0), [_item_rythme(60, "L", Fraction(0), Fraction(3, 4))]),
        (Fraction(1, 2), [_item_rythme(62, "d", Fraction(1, 2), Fraction(1, 4))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(1))
    assert len(res.barres) == 1
    barre = res.barres[0]
    assert (barre.debut, barre.fin, barre.piste) == (
        Fraction(0),
        Fraction(3, 4),
        0,
    )
    element0 = next(e for e in res.elements if e.moment == 0)
    assert element0.porte_barre is True

    # Ré-attaque d'unisson (même MIDI + même symbole principal) : tronquée au
    # moment de la ré-attaque, qui reste postérieur à l'attaque suivante.
    attaques = [
        (Fraction(0), [_item_rythme(60, "L", Fraction(0), Fraction(1))]),
        (Fraction(1, 2), [_item_rythme(67, "S", Fraction(1, 2), Fraction(1))]),
        (Fraction(3, 4), [_item_rythme(60, "L", Fraction(3, 4), Fraction(1, 4))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(2))
    element0 = next(
        e for e in res.elements if e.moment == 0 and e.midi == 60
    )
    assert element0.fin == Fraction(3, 4)
    assert element0.porte_barre is True
    barre0 = next(b for b in res.barres if b.piste == element0.piste and b.debut == 0)
    assert barre0.fin == Fraction(3, 4)

    # Même MIDI mais symbole principal distinct (ClefFa/ClefSol sur deux
    # touches physiques) : pas de troncature.
    attaques = [
        (Fraction(0), [_item_rythme(60, "à", Fraction(0), Fraction(1))]),
        (Fraction(1, 2), [_item_rythme(67, "S", Fraction(1, 2), Fraction(1, 2))]),
        (Fraction(3, 4), [_item_rythme(60, "⥓", Fraction(3, 4), Fraction(1, 4))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(2))
    element0 = next(
        e for e in res.elements if e.moment == 0 and e.midi == 60
    )
    assert element0.fin == Fraction(1)
    assert element0.porte_barre is True
    barre0 = next(b for b in res.barres if b.piste == element0.piste and b.debut == 0)
    assert barre0.fin == Fraction(1)


def test_calculer_rythme_pistes_dag_ordre_et_composantes() -> None:
    items = [
        _item_rythme(60, "L", Fraction(0), Fraction(1, 4)),
        _item_rythme(64, "M", Fraction(0), Fraction(1, 4)),
        _item_rythme(67, "S", Fraction(0), Fraction(1, 4)),
    ]
    res = _calculer_rythme_synthetique([(Fraction(0), items)], Fraction(1, 4))
    assert _pistes_par_midi(res) == {60: 0, 64: 1, 67: 2}
    assert res.pistes_max == 3

    res = _calculer_rythme_synthetique(
        [(Fraction(0), items)], Fraction(1, 4), ordre="aigu_grave"
    )
    assert _pistes_par_midi(res) == {67: 0, 64: 1, 60: 2}

    # Chevauchement d'une barre tenue et d'une attaque intermédiaire : la note
    # attaquée pendant la tenue occupe une piste au-dessus.
    attaques = [
        (Fraction(0), [_item_rythme(60, "L", Fraction(0), Fraction(1))]),
        (Fraction(1, 2), [_item_rythme(64, "M", Fraction(1, 2), Fraction(1, 2))]),
        (Fraction(1), [_item_rythme(67, "S", Fraction(1), Fraction(1, 2))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(3, 2))
    pistes = {(e.moment, e.midi): e.piste for e in res.elements}
    assert pistes[(Fraction(0), 60)] == 0
    assert pistes[(Fraction(1, 2), 64)] == 1
    # À t = 1, la barre précédente est terminée (t >= max_fin) : nouvelle
    # composante, la piste repart immédiatement à 0.
    assert pistes[(Fraction(1), 67)] == 0

    # Plus long chemin dans un DAG de trois éléments qui se chevauchent.
    attaques = [
        (Fraction(0), [_item_rythme(60, "L", Fraction(0), Fraction(2))]),
        (Fraction(1, 2), [_item_rythme(64, "M", Fraction(1, 2), Fraction(2))]),
        (Fraction(1), [_item_rythme(67, "S", Fraction(1), Fraction(2))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(3))
    pistes = {(e.moment, e.midi): e.piste for e in res.elements}
    assert pistes[(Fraction(0), 60)] == 0
    assert pistes[(Fraction(1, 2), 64)] == 1
    assert pistes[(Fraction(1), 67)] == 2

    # Même MIDI avec symboles différents par clef : départage déterministe,
    # DAG acyclique et pistes distinctes.
    attaques = [
        (Fraction(0), [_item_rythme(60, "à", Fraction(0), Fraction(2))]),
        (Fraction(1, 2), [_item_rythme(60, "⥓", Fraction(1, 2), Fraction(1))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(2))
    assert sorted(e.piste for e in res.elements) == [0, 1]


def test_calculer_rythme_silences_totaux_et_centrage() -> None:
    # Aucune note : un unique silence total au tout début.
    res = _calculer_rythme_synthetique([], Fraction(1))
    assert [(s.moment, s.y_piste) for s in res.silences] == [
        (Fraction(0), Fraction(0))
    ]

    # Silence total initial et final autour d'une note.
    attaques = [
        (Fraction(1, 2), [_item_rythme(60, "L", Fraction(1, 2), Fraction(1, 2))])
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(3, 2))
    assert [(s.moment, s.y_piste) for s in res.silences] == [
        (Fraction(0), Fraction(0)),
        (Fraction(1), Fraction(0)),
    ]

    # Centrage sur les pistes des barres qui se terminent au début du silence.
    attaques = [
        (
            Fraction(0),
            [
                _item_rythme(60, "A", Fraction(0), Fraction(1)),
                _item_rythme(67, "C", Fraction(0), Fraction(1)),
            ],
        ),
        (Fraction(1, 2), [_item_rythme(62, "B", Fraction(1, 2), Fraction(1, 2))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(3, 2))
    # Pistes : 60 -> 0, 62 -> 1, 67 -> 2 ; les barres 60 et 67 finissent à 1.
    assert res.pistes_max == 3
    assert [(s.moment, s.y_piste) for s in res.silences] == [
        (Fraction(1), Fraction(1))
    ]


def test_calculer_rythme_silences_partiels_blocs_contigus() -> None:
    # Pistes 0 et 2 se terminent à t=1 pendant que la piste 1 continue :
    # deux blocs contigus distincts [0] et [2] => deux ⏚.
    attaques = [
        (
            Fraction(0),
            [
                _item_rythme(60, "A", Fraction(0), Fraction(1)),
                _item_rythme(64, "B", Fraction(0), Fraction(2)),
                _item_rythme(67, "C", Fraction(0), Fraction(1)),
            ],
        ),
        (Fraction(1, 2), [_item_rythme(72, "D", Fraction(1, 2), Fraction(1, 2))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(2))
    silences = [(s.moment, s.y_piste) for s in res.silences]
    assert silences == [(Fraction(1), Fraction(0)), (Fraction(1), Fraction(2))]
    assert Fraction(1) in res.frontieres

    # Pistes 0 et 1 contiguës se terminent pendant que la piste 2 continue :
    # un seul bloc [0, 1] => un unique ⏚ centré à y = 1/2.
    attaques = [
        (
            Fraction(0),
            [
                _item_rythme(60, "A", Fraction(0), Fraction(1)),
                _item_rythme(64, "B", Fraction(0), Fraction(1)),
                _item_rythme(67, "C", Fraction(0), Fraction(2)),
            ],
        ),
        (Fraction(1, 2), [_item_rythme(72, "D", Fraction(1, 2), Fraction(1, 2))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(2))
    assert [(s.moment, s.y_piste) for s in res.silences] == [
        (Fraction(1), Fraction(1, 2))
    ]

    # Aucun symbole sur une colonne portant une attaque.
    attaques = [
        (
            Fraction(0),
            [
                _item_rythme(60, "A", Fraction(0), Fraction(1)),
                _item_rythme(67, "C", Fraction(0), Fraction(2)),
            ],
        ),
        (Fraction(1), [_item_rythme(72, "D", Fraction(1), Fraction(1))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(2))
    assert res.silences == []


def test_calculer_rythme_silence_vide_aucun_symbole() -> None:
    attaques = [
        (
            Fraction(0),
            [
                _item_rythme(60, "A", Fraction(0), Fraction(1)),
                _item_rythme(64, "B", Fraction(0), Fraction(2)),
            ],
        ),
        (Fraction(1, 2), [_item_rythme(72, "D", Fraction(1, 2), Fraction(1, 2))]),
    ]
    res = _calculer_rythme_synthetique(attaques, Fraction(2), silence="")
    assert res.silences == []
    assert Fraction(1) in res.frontieres  # la barre s'arrête encore au bon instant


def test_cli_option_rythme_defaut_et_no_rythme(
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    partition = tmp_path / "demo.ly"
    partition.write_text('\\version "2.26.0"\n', encoding="utf-8")
    appels: list[dict] = []

    def faux_executer(**kwargs):
        appels.append(kwargs)
        return 0

    monkeypatch.setattr(gp, "executer", faux_executer)
    assert gp.main([str(partition)]) == 0
    assert appels[-1]["rythme"] is True

    assert gp.main([str(partition), "--no-rythme"]) == 0
    assert appels[-1]["rythme"] is False

    assert gp.main([str(partition), "--rythme"]) == 0
    assert appels[-1]["rythme"] is True

    with pytest.raises(SystemExit):
        gp.main([str(partition), "--liaisons"])
    assert "--liaisons" in capsys.readouterr().err


@besoin_lilypond
def test_rythme_desactive_propre_nettoyage_et_idempotence(
    tmp_path: Path,
) -> None:
    source = r'''\version "2.26.0"
\score {
  \new Staff <<
    \time 4/4
    \new Voice = "a" { c'1 | r1 | }
    \new Voice = "b" { e'4 e'4 r2 | r1 | }
  >>
  \layout { }
}
'''
    regles = _ecrire_regles_synthetiques(tmp_path)
    fichier_src = tmp_path / "propre.ly"
    fichier_src.write_text(source, encoding="utf-8")

    sortie_off = tmp_path / "propre-off-lilycore.ly"
    res_off = gp.traiter_fichier(
        fichier_src,
        regles_path=regles,
        sortie_path=sortie_off,
        compiler=True,
        rythme=False,
    )
    assert res_off.code == 0, res_off.erreur or res_off.rapport
    assert res_off.compilation is not None and res_off.compilation.ok
    assert not res_off.compilation.barcheck
    texte_off = sortie_off.read_text(encoding="utf-8")
    for interdit in (
        "\\lcBarStart",
        "\\lcBarStop",
        "\\lcFaMax",
        "lcBand",
        "lc-rhythm-sep",
        "lc-rhythm-lyric-stencil",
        "⏚",
        gp.MARQUEUR_ANNOTATIONS_DEBUT,
        gp.MARQUEUR_ANNOTATIONS_FIN,
        "lc-lyric-annotations-engraver",
    ):
        assert interdit not in texte_off
    assert "Indications rythmiques : désactivées" in res_off.rapport

    sortie_on = tmp_path / "propre-on-lilycore.ly"
    res_on = gp.traiter_fichier(
        fichier_src,
        regles_path=regles,
        sortie_path=sortie_on,
        compiler=True,
    )
    assert res_on.code == 0, res_on.erreur or res_on.rapport
    assert res_on.compilation is not None and res_on.compilation.ok
    assert not res_on.compilation.barcheck
    texte_on = sortie_on.read_text(encoding="utf-8")
    assert '\\lcBarStart #1 #"sol" #0' in texte_on
    assert "\\lcBarStop #1 ##f" in texte_on
    assert "\\lcFaMax #0" in texte_on
    assert gp.MARQUEUR_ANNOTATIONS_DEBUT in texte_on
    assert "Indications rythmiques : activées (" in res_on.rapport
    assert "silence(s))" in res_on.rapport

    # Retour ON -> OFF sur le fichier déjà généré : nettoyage complet,
    # identique octet par octet à une génération directe avec rythme=False.
    sortie_nettoyee = tmp_path / "propre-nettoyee-lilycore.ly"
    res_net = gp.traiter_fichier(
        sortie_on,
        regles_path=regles,
        sortie_path=sortie_nettoyee,
        compiler=True,
        rythme=False,
    )
    assert res_net.code == 0, res_net.erreur or res_net.rapport
    assert sortie_nettoyee.read_text(encoding="utf-8") == texte_off

    # Idempotence stricte ON -> ON octet par octet.
    sortie_on_2 = tmp_path / "propre-on-2-lilycore.ly"
    res_on_2 = gp.traiter_fichier(
        sortie_on,
        regles_path=regles,
        sortie_path=sortie_on_2,
        compiler=True,
        rythme=True,
    )
    assert res_on_2.code == 0, res_on_2.erreur or res_on_2.rapport
    assert sortie_on_2.read_text(encoding="utf-8") == texte_on


@besoin_lilypond
def test_rythme_bi_bande_nettoyage_lcBiBande_et_idempotence(
    tmp_path: Path,
) -> None:
    source = r'''\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff = "haut" {
      \clef treble
      \time 4/4
      c'4 d'4 e'4 f'4 |
    }
    \new Staff = "bas" {
      \clef bass
      \time 4/4
      c4 d4 e4 f4 |
    }
  >>
  \layout { }
}
'''
    regles = _ecrire_regles_synthetiques(tmp_path)
    fichier_src = tmp_path / "bi_bande.ly"
    fichier_src.write_text(source, encoding="utf-8")

    sortie_off = tmp_path / "bi_bande-off-lilycore.ly"
    res_off = gp.traiter_fichier(
        fichier_src,
        regles_path=regles,
        sortie_path=sortie_off,
        compiler=True,
        rythme=False,
    )
    assert res_off.code == 0, res_off.erreur or res_off.rapport
    assert res_off.compilation is not None and res_off.compilation.ok
    texte_off = sortie_off.read_text(encoding="utf-8")
    for interdit in (
        "\\lcBiBande",
        "lcBiBande",
        "\\lcFaMax",
        "lcBand",
        "lc-rhythm-sep",
        "lc-rhythm-lyric-stencil",
        "lc-rhythm-lyric-after-line-breaking",
        "lc-lyric-annotations-engraver",
        gp.MARQUEUR_ANNOTATIONS_DEBUT,
        gp.MARQUEUR_ANNOTATIONS_FIN,
    ):
        assert interdit not in texte_off

    sortie_on = tmp_path / "bi_bande-on-lilycore.ly"
    res_on = gp.traiter_fichier(
        fichier_src,
        regles_path=regles,
        sortie_path=sortie_on,
        compiler=True,
        rythme=True,
    )
    assert res_on.code == 0, res_on.erreur or res_on.rapport
    assert res_on.compilation is not None and res_on.compilation.ok
    texte_on = sortie_on.read_text(encoding="utf-8")
    assert texte_on.count("\\lcBiBande") == 1
    assert "\\lcFaMax #" in texte_on
    assert '\\lcBand #"sol"' in texte_on
    assert "lc-rhythm-lyric-after-line-breaking" in texte_on

    # Retour ON -> OFF : nettoyage complet, y compris \lcBiBande, et sortie
    # identique octet par octet à une génération OFF directe.
    sortie_nettoyee = tmp_path / "bi_bande-nettoyee-lilycore.ly"
    res_net = gp.traiter_fichier(
        sortie_on,
        regles_path=regles,
        sortie_path=sortie_nettoyee,
        compiler=True,
        rythme=False,
    )
    assert res_net.code == 0, res_net.erreur or res_net.rapport
    assert sortie_nettoyee.read_text(encoding="utf-8") == texte_off

    # Idempotence stricte ON -> ON octet par octet.
    sortie_on_2 = tmp_path / "bi_bande-on-2-lilycore.ly"
    res_on_2 = gp.traiter_fichier(
        sortie_on,
        regles_path=regles,
        sortie_path=sortie_on_2,
        compiler=True,
        rythme=True,
    )
    assert res_on_2.code == 0, res_on_2.erreur or res_on_2.rapport
    assert sortie_on_2.read_text(encoding="utf-8") == texte_on


@besoin_lilypond
def test_rythme_compile_polyphonie_et_attaques_intermediaires(
    tmp_path: Path,
) -> None:
    source = r'''\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff <<
      \time 4/4
      \new Voice = "v1" { \voiceOne c''1 ~ | \break c''2 d''2 | }
      \new Voice = "v2" { \voiceTwo r4 a'2. ~ | a'4 g'2. | }
    >>
    \new Staff <<
      \clef bass
      \new Voice = "v3" { \voiceOne r2 f'2 ~ | f'2. e'4 | }
      \new Voice = "v4" { \voiceTwo r2. d'4 ~ | d'1 | }
      \new Voice = "v5" { c4 d4 e4 f4 | g4 a4 b4 c'4 | }
    >>
  >>
  \layout { }
}
'''
    _, evenements, compilation, bloc, texte = _generer_et_compiler(
        tmp_path, "poly4", source, rythme=True
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert "erreur de programmation" not in compilation.sortie.lower()
    assert "programming error" not in compilation.sortie.lower()
    attaques = [e for e in evenements if e.est_attaque]
    assert len(attaques) == 8
    assert "\\lcBarStart" in bloc
    assert "\\lcBarStop" in bloc
    assert "\\raise #3.2" in bloc
    assert "lc-rhythm-dy 3.2" in texte
    assert max(e.pistes_max for e in evenements) >= 2


@besoin_lilypond
def test_rythme_arret_sur_barre_avant_grace_compile(tmp_path: Path) -> None:
    source = r'''\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff <<
      \time 4/4
      \new Voice = "a" { \voiceOne c''1 | }
      \new Voice = "b" { \voiceTwo e'4 e'4 e'4 e'4 | }
    >>
    \new Staff {
      \clef bass
      \time 4/4
      r1 |
      \grace { d8 } c4 r4 r2 |
    }
  >>
  \layout { }
}
'''
    _, evenements, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "grace_barre", source, rythme=True
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert "erreur de programmation" not in compilation.sortie.lower()
    assert "programming error" not in compilation.sortie.lower()
    assert "\\grace { \\lcBarStop #" in bloc
    assert "\\lcBarStop #1 ##t" in bloc
    assert any(
        "\\lcBarStop #1 ##t" in " ".join(e.annotations.avant_grace)
        for e in evenements
    )


@besoin_lilypond
def test_rythme_mesure_finale_incomplete_compile(tmp_path: Path) -> None:
    source = r'''\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff {
      \time 4/4
      c'4 ~ c'16
    }
    \new Staff {
      \clef bass
      r4 c16
    }
  >>
  \layout { }
}
'''
    _, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "anacrouse_fin", source, rythme=True
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    assert "erreur de programmation" not in compilation.sortie.lower()
    assert "programming error" not in compilation.sortie.lower()
    assert "\\lcBarStart #1" in bloc
    assert "\\lcBarStop #1" in bloc


@besoin_lilypond
def test_rythme_multi_score_preambule_unique_et_idempotence(
    tmp_path: Path,
) -> None:
    source = r'''\version "2.26.0"
\score {
  \new Staff <<
    \time 4/4
    \new Voice = "a" { c'1 | r1 | }
    \new Voice = "b" { e'4 e'4 r2 | r1 | }
  >>
  \layout { }
}
\score {
  \new Staff {
    \time 4/4
    r1 |
    c'4 c'4 c'4 r4 |
  }
  \layout { }
}
'''
    regles = _ecrire_regles_synthetiques(tmp_path)
    fichier_src = tmp_path / "multi_rythme.ly"
    fichier_src.write_text(source, encoding="utf-8")
    sortie1 = tmp_path / "multi_rythme-lilycore.ly"
    res1 = gp.traiter_fichier(
        fichier_src,
        regles_path=regles,
        sortie_path=sortie1,
        compiler=True,
        rythme=True,
    )
    assert res1.code == 0, res1.erreur or res1.rapport
    assert res1.compilation is not None and res1.compilation.ok
    assert not res1.compilation.barcheck
    texte1 = sortie1.read_text(encoding="utf-8")
    assert texte1.count(gp.MARQUEUR_ANNOTATIONS_DEBUT) == 1
    assert texte1.count(gp.MARQUEUR_ANNOTATIONS_FIN) == 1
    assert texte1.index(gp.MARQUEUR_ANNOTATIONS_DEBUT) < texte1.index("parolesAutoA")
    assert "Indications rythmiques : activées (" in res1.rapport

    sortie2 = tmp_path / "multi_rythme-2-lilycore.ly"
    res2 = gp.traiter_fichier(
        sortie1,
        regles_path=regles,
        sortie_path=sortie2,
        compiler=True,
        rythme=True,
    )
    assert res2.code == 0, res2.erreur or res2.rapport
    assert sortie2.read_text(encoding="utf-8") == texte1


@besoin_lilypond
def test_rythme_reste_unique_dans_silence_multi_mesures(
    tmp_path: Path,
) -> None:
    source = r'''\version "2.26.0"
\score {
  \new Staff {
    \time 4/4
    r1 |
    r1 |
    c'1 |
  }
  \layout { }
}
'''
    _, evenements, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "silence_multi", source, rythme=True
    )
    assert compilation.ok, compilation.sortie
    assert not compilation.barcheck
    # Un seul ⏚ pour le silence total initial, puis \skip sur la mesure
    # interne (barre de mesure) au sein du silence.
    assert bloc.count("⏚") == 1
    assert '"⏚"1' in bloc
    assert "\\skip 1" in bloc
    assert sum(1 for e in evenements if e.silences) == 1
    assert sum(len(e.silences) for e in evenements) == 1


@besoin_lilypond
def test_rythme_silence_personnalise_et_vide_compile(tmp_path: Path) -> None:
    source = r'''\version "2.26.0"
\score {
  \new Staff {
    \time 4/4
    r1 |
    c'1 |
  }
  \layout { }
}
'''
    regles_custom = tmp_path / "regles_silence.txt"
    regles_custom.write_text(
        "\n".join(
            [
                "ordre_groupe = grave_aigu",
                "repli = ?{note}",
                "silence = S",
                "do4 = L",
            ]
        )
        + "\n",
        encoding="utf-8",
    )
    _, _, compilation, bloc, _ = _generer_et_compiler(
        tmp_path, "silence_custom", source, regles_path=regles_custom, rythme=True
    )
    assert compilation.ok, compilation.sortie
    assert '"S"1' in bloc
    assert "⏚" not in bloc

    regles_vides = tmp_path / "regles_silence_vide.txt"
    regles_vides.write_text(
        "\n".join(
            [
                "ordre_groupe = grave_aigu",
                "repli = ?{note}",
                "silence =",
                "do4 = L",
            ]
        )
        + "\n",
        encoding="utf-8",
    )
    _, _, compilation_vide, bloc_vide, _ = _generer_et_compiler(
        tmp_path, "silence_vide", source, regles_path=regles_vides, rythme=True
    )
    assert compilation_vide.ok, compilation_vide.sortie
    assert "⏚" not in bloc_vide
    assert '"S"' not in bloc_vide
    assert "\\skip 1" in bloc_vide


@besoin_lilypond
@pytest.mark.parametrize(
    ("exemple", "nom"),
    [
        (ALLEMANDE, "allemande"),
        (RACINE_LILY / "docs" / "exemple" / "prelude2.ly", "prelude2"),
        (PRELUDE8, "prelude8"),
        (SAD_PAVEN, "sad_paven"),
        (FROBERGER, "froberger"),
    ],
)
def test_rythme_exemples_reels_compilent(
    tmp_path: Path, exemple: Path, nom: str
) -> None:
    sortie = tmp_path / f"{nom}-lilycore.ly"
    resultat = gp.traiter_fichier(
        exemple,
        regles_path=REGLES,
        sortie_path=sortie,
        compiler=True,
        use_cache=True,
        rythme=True,
    )
    assert resultat.code == 0, resultat.erreur or resultat.rapport
    assert resultat.compilation is not None
    assert resultat.compilation.ok, resultat.compilation.sortie
    assert not resultat.compilation.barcheck
    assert not resultat.compilation.glyphe_manquant
    assert "programming error" not in resultat.compilation.sortie.lower()
    assert "erreur de programmation" not in resultat.compilation.sortie.lower()
    assert resultat.pdf is not None and resultat.pdf.exists()
    texte = sortie.read_text(encoding="utf-8")
    assert "parolesAuto" in texte
    assert gp.MARQUEUR_ANNOTATIONS_DEBUT in texte
    assert "lcBarStart" in texte


@besoin_lilypond
def test_rythme_separatrice_par_systeme_et_break_svg(tmp_path: Path) -> None:
    source = r'''\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff = "haut" {
      \time 4/4
      c'1 |
      \break
      d'1 |
    }
    \new Staff = "bas" \with { \clef bass } {
      <c, g,>1 |
      g,1 |
    }
  >>
  \layout { }
}
'''
    regles = _ecrire_regles_synthetiques(tmp_path)
    fichier_src = tmp_path / "sep_sys.ly"
    fichier_src.write_text(source, encoding="utf-8")
    sortie = tmp_path / "sep_sys-lilycore.ly"
    resultat = gp.traiter_fichier(
        fichier_src,
        regles_path=regles,
        sortie_path=sortie,
        compiler=False,
        rythme=True,
    )
    assert resultat.code == 0, resultat.erreur or resultat.rapport
    texte = sortie.read_text(encoding="utf-8")
    assert "\\lcFaMax #" in texte

    binaire = gp.resoudre_lilypond()
    base_svg = tmp_path / "sep_sys-svg"
    processus = subprocess.run(
        [
            str(binaire.lilypond),
            "-dbackend=svg",
            "-dno-point-and-click",
            "-o",
            str(base_svg),
            sortie.name,
        ],
        cwd=str(tmp_path),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=120,
    )
    assert processus.returncode == 0, processus.stdout + processus.stderr
    contenu_svg = (tmp_path / "sep_sys-svg.svg").read_text(encoding="utf-8")

    # Lignes des quatre portées (deux systèmes) pour contrôler l'absence de
    # morsure sur les portées/notes.
    lignes_portee = sorted(
        float(y)
        for y in re.findall(
            r'<g transform="translate\([-0-9.]+, ([-0-9.]+)\)">\s*'
            r'<line[^>]*stroke-width="0\.1000"[^>]*x1="0\.0500"',
            contenu_svg,
        )
    )
    portees: list[list[float]] = []
    for y in lignes_portee:
        if portees and y - portees[-1][-1] <= 1.5:
            portees[-1].append(y)
        else:
            portees.append([y])
    assert len(portees) == 4

    # Chaque tiret de la séparatrice est un trait gris fin (0.7 * 0.1).
    motifs = re.findall(
        r'<g transform="translate\(([^)]+)\)">\s*'
        r'<line[^>]*stroke-width="0\.0700"[^>]*'
        r'x1="([-0-9.]+)" y1="([-0-9.]+)" x2="([-0-9.]+)" y2="([-0-9.]+)"',
        contenu_svg,
    )
    assert motifs, "aucune séparatrice vectorielle détectée dans le SVG"
    groupes: dict[tuple[str, str], list[tuple[float, float]]] = {}
    for transform, x1, y1, x2, y2 in motifs:
        assert y1 == y2  # trait strictement horizontal
        assert 0.0 < float(x2) - float(x1) <= 0.1101
        groupes.setdefault((transform, y1), []).append(
            (float(x1), float(x2))
        )
    # Une seule ligne horizontale par système, coupée au \break.
    assert len(groupes) == 2
    separateurs_abs: list[float] = []
    for (transform, y1), segments in groupes.items():
        tx_str, ty_str = transform.split(",")
        tx_abs, ty_abs = float(tx_str), float(ty_str)
        assert tx_abs >= 0.0
        separateurs_abs.append(ty_abs + float(y1))  # translation absolue
        segments.sort()
        assert len(segments) >= 20
        # Motif de points réguliers : pas constant de 0.45 staff-space.
        pas = [
            round(segments[i + 1][0] - segments[i][0], 3)
            for i in range(len(segments) - 1)
        ]
        assert set(pas) == {0.45}
        assert segments[0][1] - segments[0][0] == pytest.approx(0.10, abs=1e-3)
    separateurs_abs.sort()

    # Textes de paroles effectivement rendus (lignes de base absolues en SVG).
    textes_lyric = re.findall(
        r'<g transform="translate\(([-0-9.]+), ([-0-9.]+)\)">\s*'
        r'<text[^>]*font-size="([0-9.]+)"[^>]*>\s*'
        r'<tspan>([^<]*)</tspan>',
        contenu_svg,
    )
    symboles_test = {"?c,", "?g,", "L", "d"}
    paroles = [
        (float(y), float(taille), texte)
        for _x, y, taille, texte in textes_lyric
        if texte in symboles_test
    ]
    assert len(paroles) == 5
    paroles.sort()
    # Sépare les deux systèmes par le grand saut vertical de mise en page.
    systemes: list[list[tuple[float, float, str]]] = []
    for entree in paroles:
        if systemes and entree[0] - systemes[-1][-1][0] < 10.0:
            systemes[-1].append(entree)
        else:
            systemes.append([entree])
    assert len(systemes) == 2
    attendus = [
        {"?c,", "?g,", "L"},
        {"?g,", "d"},
    ]
    assert [set(t for _y, _s, t in sys_textes) for sys_textes in systemes] == attendus

    import annotations_paroles as ap

    dy = ap.DY_RYTHME
    sep_gap = ap.SEP_RYTHME_GAP
    # Encre réelle d'un LyricText font-size=1 : ratios conservateurs mesurés
    # sur les glyphes/ornements (au-dessus et au-dessous de la ligne de base).
    ratio_haut, ratio_bas = 0.81, 0.34
    for index_sys, sys_textes in enumerate(systemes):
        lignes = {t: y for y, _taille, t in sys_textes}
        tailles = {t: taille for _y, taille, t in sys_textes}
        if index_sys == 0:
            fa0, fa1, sol = lignes["?c,"], lignes["?g,"], lignes["L"]
            # m=2 : la bande sol doit être décalée de 2 pistes fa, même sans
            # système disponible au moment du calcul du stencil LyricText.
            assert fa0 - fa1 == pytest.approx(dy, abs=1e-3)
            assert fa0 - sol == pytest.approx(2 * dy + sep_gap, abs=1e-3)
            fa_symboles = ("?c,", "?g,")
            sol_symbole = "L"
        else:
            fa0, sol = lignes["?g,"], lignes["d"]
            assert fa0 - sol == pytest.approx(dy + sep_gap, abs=1e-3)
            fa_symboles = ("?g,",)
            sol_symbole = "d"
        sep_y = next(
            y
            for y in separateurs_abs
            if min(lignes.values()) - 1.0 < y < max(lignes.values()) + 1.0
        )
        # La séparatrice reste hors des portées, entre les deux staffs.
        assert all(abs(sep_y - y) > 0.5 for y in lignes_portee)
        assert any(max(p) < sep_y - 0.5 for p in portees)
        assert any(min(p) > sep_y + 0.5 for p in portees)
        # Chaque encre de parole reste hors des portées (marge >= 0.5).
        for y_texte, taille_texte, _symbole in sys_textes:
            haut_texte = y_texte - taille_texte * ratio_haut - 0.5
            bas_texte = y_texte + taille_texte * ratio_bas + 0.5
            assert all(
                not (haut_texte <= y_portee <= bas_texte)
                for y_portee in lignes_portee
            )
        # Encres réelles (page vers le bas) : haut fa = min(y - asc),
        # bas sol = max(y + desc).
        fa_haut = min(
            lignes[t] - tailles[t] * ratio_haut for t in fa_symboles
        )
        sol_bas = lignes[sol_symbole] + tailles[sol_symbole] * ratio_bas
        # La séparatrice reste hors des encres avec une marge confortable.
        assert sep_y - sol_bas >= 0.5
        assert fa_haut - sep_y >= 0.5
        # Elle est centrée entre les boîtes d'encre réservées des bandes.
        fa_haut_reserve = min(lignes[t] for t in fa_symboles) - ap.LC_INK_ABOVE
        sol_bas_reserve = lignes[sol_symbole] + ap.LC_INK_BELOW
        assert sep_y == pytest.approx(
            (fa_haut_reserve + sol_bas_reserve) / 2.0, abs=1e-3
        )
        # Pistes adjacentes disjointes avec marge (encre réelle).
        entrees = sorted(sys_textes)
        for (y_haut, taille_haut, _t_haut), (
            y_bas,
            taille_bas,
            _t_bas,
        ) in zip(entrees, entrees[1:]):
            marge = (y_bas - taille_bas * ratio_haut) - (
                y_haut + taille_haut * ratio_bas
            )
            assert marge >= 0.3


# ---------------------------------------------------------------------------
# 15. Index de portée Staff, bandes fa/sol par portée et séparatrice
# ---------------------------------------------------------------------------


def _compiler_svg_sortie(tmp_path: Path, sortie: Path, nom: str) -> list[str]:
    """Compile ``sortie`` en SVG et renvoie le contenu de chaque page."""

    binaire = gp.resoudre_lilypond()
    base = tmp_path / nom
    processus = subprocess.run(
        [
            str(binaire.lilypond),
            "-dbackend=svg",
            "-dno-point-and-click",
            "-o",
            str(base),
            sortie.name,
        ],
        cwd=str(tmp_path),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=120,
    )
    assert processus.returncode == 0, processus.stdout + processus.stderr
    fichiers = sorted(tmp_path.glob(f"{nom}*.svg"))
    assert fichiers, "aucun SVG produit"
    return [fichier.read_text(encoding="utf-8") for fichier in fichiers]


def _compiler_svg_depuis_source(
    tmp_path: Path, nom: str, source_texte: str, *, rythme: bool = True
) -> tuple[gp.Extraction, str, list[str]]:
    """Génère puis compile un petit score synthétique en SVG."""

    source = tmp_path / f"{nom}.ly"
    source.write_text(source_texte, encoding="utf-8")
    regles_path = _ecrire_regles_synthetiques(tmp_path)
    regles = gp.charger_regles(regles_path)
    extraction = gp.extraire_evenements(source, use_cache=False)
    evenements, _ = gp.construire_evenements(
        extraction, regles, rythme=rythme
    )
    bloc = gp.rendre_paroles(evenements, extraction, "parolesAuto")
    sortie = gp.generer_lilycore(
        source,
        tmp_path / f"{nom}-lilycore.ly",
        bloc,
        extraction.version,
        texte_source=(
            extraction.migration.texte
            if extraction.migration is not None
            else None
        ),
    )
    contenu_source = sortie.read_text(encoding="utf-8")
    pages = _compiler_svg_sortie(tmp_path, sortie, f"{nom}-svg")
    return extraction, contenu_source, pages


def _separateurs_svg(contenu_svg: str) -> tuple[list[float], list[int]]:
    """Renvoie les Y absolus des séparatrices et le nombre de tirets associés."""

    motifs = re.findall(
        r'<g transform="translate\(([^)]+)\)">\s*'
        r'<line[^>]*stroke-width="0\.0700"[^>]*'
        r'x1="([-0-9.]+)" y1="([-0-9.]+)" x2="([-0-9.]+)" y2="([-0-9.]+)"',
        contenu_svg,
    )
    par_y: dict[float, int] = {}
    for transform, x1, y1, x2, y2 in motifs:
        assert y1 == y2
        assert 0.0 < float(x2) - float(x1) <= 0.1101
        _tx, ty = (float(v) for v in transform.split(","))
        y_abs = round(ty + float(y1), 3)
        par_y[y_abs] = par_y.get(y_abs, 0) + 1
    return sorted(par_y), [par_y[y] for y in sorted(par_y)]


def _textes_lyric_svg(
    contenu_svg: str,
) -> list[tuple[float, float, str]]:
    """Positions Y, tailles et contenus des textes rendus en SVG."""

    return [
        (float(y), float(taille), texte)
        for _x, y, taille, texte in re.findall(
            r'<g transform="translate\(([-0-9.]+), ([-0-9.]+)\)">\s*'
            r'<text[^>]*font-size="([0-9.]+)"[^>]*>\s*'
            r'<tspan>([^<]*)</tspan>',
            contenu_svg,
        )
    ]


@besoin_lilypond
def test_extraction_staff_index_portees_nommees(tmp_path: Path) -> None:
    source = tmp_path / "staff_nommees.ly"
    source.write_text(
        r'''\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff = "haut" { \clef soprano \time 4/4 c'4 d'4 e'4 f'4 | }
    \new Staff = "bas" { \clef bass \time 4/4 c4 d4 e4 f4 | }
  >>
  \layout { }
}
''',
        encoding="utf-8",
    )
    extraction = gp.extraire_evenements(source, use_cache=False)
    assert {n.staff_index for n in extraction.notes} == {0, 1}
    assert all(
        n.staff_index == 0
        for n in extraction.notes
        if n.staff == "haut" and n.moment < Fraction(1)
    )
    assert all(
        n.staff_index == 1 for n in extraction.notes if n.staff == "bas"
    )
    # La clef d'ut (soprano) reste normalisée "" : seule la portée distingue
    # les bandes dans ce score.
    assert all(
        n.clef == "" for n in extraction.notes if n.staff == "haut"
    )


@besoin_lilypond
def test_extraction_staff_index_portees_anonymes_attaque_basse_avant_haute(
    tmp_path: Path,
) -> None:
    source = tmp_path / "staff_anonymes.ly"
    source.write_text(
        r'''\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff { \clef soprano \time 4/4 r2 c'4 d'4 | }
    \new Staff { \clef bass \time 4/4 c2 d4 e4 | }
  >>
  \layout { }
}
''',
        encoding="utf-8",
    )
    extraction = gp.extraire_evenements(source, use_cache=False)
    notes_staff = [n for n in extraction.notes if n.staff == ""]
    assert notes_staff
    assert {n.staff_index for n in notes_staff} == {0, 1}
    # La portée du bas attaque dès le moment 0 mais garde l'index 1 : l'ordre
    # est syntaxique (haut=0, bas=1), pas l'ordre d'attaque.
    attaque_basse = [
        n for n in notes_staff if n.moment == Fraction(0) and n.midi < 60
    ]
    assert attaque_basse and attaque_basse[0].staff_index == 1
    premiere_haute = min(
        (n for n in notes_staff if n.midi >= 60), key=lambda n: n.moment
    )
    assert premiere_haute.staff_index == 0
    assert premiere_haute.moment > Fraction(0)


@besoin_lilypond
def test_extraction_staff_index_change_staff(tmp_path: Path) -> None:
    source = tmp_path / "change_staff.ly"
    source.write_text(
        r'''\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff = "haut" { \clef treble \time 4/4 r2 g'2 | }
    \new Staff = "bas" {
      \clef bass \time 4/4
      c4 \change Staff = "haut" b'4 \change Staff = "bas" c4 d4 |
    }
  >>
  \layout { }
}
''',
        encoding="utf-8",
    )
    extraction = gp.extraire_evenements(source, use_cache=False)
    bas = [n for n in extraction.notes if n.staff_index == 1]
    haut = [n for n in extraction.notes if n.staff_index == 0]
    assert bas and haut
    croisee = [
        n for n in extraction.notes
        if n.moment == Fraction(1, 4) and n.midi == 71
    ]
    assert croisee and croisee[0].staff_index == 0
    assert croisee[0].staff == "haut"
    reprise = [
        n for n in extraction.notes
        if n.moment == Fraction(1, 2) and n.midi == 48
    ]
    assert reprise and reprise[0].staff_index == 1
    assert reprise[0].staff == "bas"


@besoin_lilypond
def test_extraction_staff_index_multi_score_reinitialise(tmp_path: Path) -> None:
    source = tmp_path / "multi_staff.ly"
    source.write_text(
        r'''\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff { \clef treble \time 4/4 c'4 d'4 e'4 f'4 | }
    \new Staff { \clef bass \time 4/4 c4 d4 e4 f4 | }
  >>
  \layout { }
}
\score {
  \new PianoStaff <<
    \new Staff { \clef treble \time 4/4 g'4 a'4 b'4 c''4 | }
    \new Staff { \clef bass \time 4/4 g4 a4 b4 c'4 | }
  >>
  \layout { }
}
''',
        encoding="utf-8",
    )
    extraction = gp.extraire_evenements(source, use_cache=False)
    mouvements = extraction.extractions_scores
    assert len(mouvements) == 2
    for mouvement in mouvements:
        assert {n.staff_index for n in mouvement.notes} == {0, 1}


@besoin_lilypond
def test_parser_tsv_staff_index_et_retrocompatibilite() -> None:
    def ligne(colonne_staff: str | None) -> str:
        champs = [
            "NOTE",
            "0/1:0/1",
            "1",
            "0/1:0/1",
            "v",
            "s",
            "0",
            "0",
            "0",
            "60",
            "1/4",
            "0",
            "",
            "",
            "clefs.G",
        ]
        if colonne_staff is not None:
            champs.append(colonne_staff)
        return "\t".join(champs)

    assert gp._parser_tsv(ligne("1") + "\n").notes[0].staff_index == 1
    assert gp._parser_tsv(ligne("0") + "\n").notes[0].staff_index == 0
    assert gp._parser_tsv(ligne("") + "\n").notes[0].staff_index is None
    assert gp._parser_tsv(ligne(None) + "\n").notes[0].staff_index is None


@besoin_lilypond
def test_classification_bandes_multi_portees_clefs_ut_et_unisson(
    tmp_path: Path,
) -> None:
    source = tmp_path / "bandes_ut.ly"
    source.write_text(
        r'''\version "2.26.0"
\score {
  \new PianoStaff <<
    \new Staff { \clef soprano \time 4/4 c'4 d'4 e'4 f'4 | }
    \new Staff { \clef alto \time 4/4 c'4 g4 e4 d4 | }
  >>
  \layout { }
}
''',
        encoding="utf-8",
    )
    extraction = gp.extraire_evenements(source, use_cache=False)
    assert all(n.clef == "" for n in extraction.notes)
    regles = gp.charger_regles(_ecrire_regles_synthetiques(tmp_path))
    evenements, _ = gp.construire_evenements(extraction, regles, rythme=True)
    attaque_0 = next(
        e for e in evenements if e.est_attaque and e.debut == Fraction(0)
    )
    # Unisson do4 inter-portées : une seule hauteur, classée sol car au moins
    # une note appartient à la portée supérieure.
    assert len(attaque_0.items_groupe) == 1
    unisson = attaque_0.items_groupe[0]
    assert unisson.bande == "sol"
    assert {n.staff_index for n in unisson.notes} == {0, 1}

    attaque_1 = next(
        e for e in evenements if e.est_attaque and e.debut == Fraction(1, 4)
    )
    bandes_par_staff = {
        item.notes[0].staff_index: item.bande
        for item in attaque_1.items_groupe
    }
    assert bandes_par_staff == {0: "sol", 1: "fa"}


def test_classification_bandes_repli_mono_portee_par_clef() -> None:
    import annotations_paroles as ap

    do_sol = note(60, 0, 0, clef="sol")
    do_sol.staff_index = 0
    do_fa = note(60, 0, 0, clef="fa")
    do_fa.staff_index = 0
    do_ut = note(60, 0, 0, clef="")
    do_ut.staff_index = 0
    gp._classer_bandes_score([do_sol, do_fa, do_ut])
    assert (do_sol.bande, do_fa.bande, do_ut.bande) == ("", "", "")
    assert ap.ItemGroupe(60, "L", None, (do_sol,)).bande == "sol"
    assert ap.ItemGroupe(60, "L", None, (do_fa,)).bande == "fa"
    assert ap.ItemGroupe(60, "L", None, (do_ut,)).bande == "fa"
    assert ap.ItemGroupe(60, "L", None, (do_fa, do_sol)).bande == "sol"
    # Anciens TSV sans index : repli identique par clef.
    ancien = note(60, 0, 0, clef="sol")
    gp._classer_bandes_score([ancien])
    assert ancien.bande == ""
    assert ap.ItemGroupe(60, "L", None, (ancien,)).bande == "sol"


@besoin_lilypond
def test_prelude2_bandes_et_separatrice_svg(tmp_path: Path) -> None:
    regles_path = REGLES
    sortie = tmp_path / "prelude2-lilycore.ly"
    resultat = gp.traiter_fichier(
        PRELUDE2,
        regles_path=regles_path,
        sortie_path=sortie,
        compiler=False,
        use_cache=False,
        rythme=True,
    )
    assert resultat.code == 0, resultat.erreur or resultat.rapport
    texte = sortie.read_text(encoding="utf-8")
    assert '\\lcBand #"sol"' in texte
    assert "\\lcBiBande" in texte
    assert "\\lcFaMax #" in texte
    assert "lc-rhythm-lyric-after-line-breaking" in texte

    regles = gp.charger_regles(regles_path)
    extraction = gp.extraire_evenements(PRELUDE2, use_cache=True)
    evenements, _ = gp.construire_evenements(extraction, regles, rythme=True)
    bandes = {
        item.bande for e in evenements for item in e.items_groupe
    }
    assert {"fa", "sol"} <= bandes

    pages = _compiler_svg_sortie(tmp_path, sortie, "prelude2-svg")
    assert len(pages) >= 2
    ratio_haut, ratio_bas = 0.81, 0.34
    for contenu in pages:
        separateurs, nombres = _separateurs_svg(contenu)
        assert separateurs
        assert all(nombre >= 20 for nombre in nombres)
        textes = _textes_lyric_svg(contenu)
        for sep_y in separateurs:
            au_dessus = [(y, taille) for y, taille, _t in textes if y < sep_y]
            en_dessous = [(y, taille) for y, taille, _t in textes if y > sep_y]
            assert au_dessus and en_dessous
            y_haut, taille_haut = max(au_dessus)
            y_bas, taille_bas = min(en_dessous)
            # En SVG, y croît vers le bas : la bande sol est au-dessus, la
            # bande fa en dessous ; la séparatrice reste hors des deux encres.
            # Les exposants \super des symboles de clef colorés étendent un peu
            # l'encre vers la séparatrice : marge résiduelle conservée >= 0,25.
            assert sep_y - (y_haut + taille_haut * ratio_bas) >= 0.25
            assert (y_bas - taille_bas * ratio_haut) - sep_y >= 0.25


@besoin_lilypond
@pytest.mark.parametrize(
    ("exemple", "nom", "clefs_attendues"),
    [
        (PRELUDE8, "prelude8", {"", "fa", "sol"}),
        (ALLEMANDE, "allemande", {"fa", "sol"}),
    ],
)
def test_exemples_multi_portees_indices_clefs_et_bandes(
    tmp_path: Path,
    exemple: Path,
    nom: str,
    clefs_attendues: set[str],
) -> None:
    extraction = gp.extraire_evenements(exemple, use_cache=False)
    indices = {n.staff_index for n in extraction.notes}
    assert indices == {0, 1}
    assert {n.clef for n in extraction.notes} == clefs_attendues
    regles = gp.charger_regles(REGLES)
    evenements, _ = gp.construire_evenements(extraction, regles, rythme=True)
    bandes = {
        item.bande for e in evenements for item in e.items_groupe
    }
    assert bandes == {"fa", "sol"}
    bloc = gp.rendre_paroles(evenements, extraction, "parolesAuto")
    assert "\\lcBiBande" in bloc
    assert '\\lcBand #"sol"' in bloc
    if nom == "prelude8":
        # Portées anonymes : staff_id vide dans le TSV, mais la bande suit
        # bien staff_index (les clefs d'ut normalisent en "").
        assert all(n.staff == "" for n in extraction.notes)
        ut_haut = [
            n for n in extraction.notes
            if n.clef == "" and n.staff_index == 0
        ]
        ut_bas = [
            n for n in extraction.notes
            if n.clef == "" and n.staff_index == 1
        ]
        assert ut_haut and ut_bas
        assert all(n.bande == "sol" for n in ut_haut)
        assert all(n.bande == "fa" for n in ut_bas)


@besoin_lilypond
@pytest.mark.parametrize("clef", ["treble", "bass"])
def test_separatrice_absente_score_mono_bande_svg(
    tmp_path: Path, clef: str
) -> None:
    source = rf'''\version "2.26.0"
\score {{
  \new Staff {{
    \clef {clef}
    \time 4/4
    c'4 d'4 e'4 f'4 |
    g'4 a'4 b'4 c''4 |
  }}
  \layout {{ }}
}}
'''
    _extraction, texte, pages = _compiler_svg_depuis_source(
        tmp_path, f"mono_{clef}", source, rythme=True
    )
    assert "\\lcFaMax #" in texte
    assert "\\lcBiBande" not in texte
    assert len(pages) == 1
    separateurs, _nombres = _separateurs_svg(pages[0])
    assert separateurs == []
