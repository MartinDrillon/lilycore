"""Annotations visuelles extensibles sur la ligne ``Lyrics`` (LilyPond 2.26.0).

Ce module isole la gestion des couches d'annotations graphiques superposées à la
ligne de paroles ``\\lyricmode`` afin de pouvoir activer/désactiver chaque couche
indépendamment et greffer facilement de futurs enrichissements.

Couche actuellement fournie :
- ``rythme`` : présentation graphique rythmique unifiée (« mini piano-roll » sur
  la ligne ``Lyrics``). Les notes simultanées d'une attaque sont empilées
  strictement verticalement sur des pistes ``0..N`` (sans parenthèses), chaque
  note tenue au-delà d'une attaque suivante porte une barre horizontale fine
  grise, les silences totaux et les fins de piste dans le vide temporel sont
  signalés par le symbole configurable ``silence`` (``⏚`` par défaut) et les
  barres coupées par un saut de ligne ``\\break`` reçoivent un rappel discret.
"""

from __future__ import annotations

from collections import defaultdict, deque
from dataclasses import dataclass, field, replace
from fractions import Fraction
import re
from typing import Any, Callable, Sequence

# ---------------------------------------------------------------------------
# Constantes publiques
# ---------------------------------------------------------------------------

MARQUEUR_ANNOTATIONS_DEBUT = "% === LILYCORE_ANNOTATIONS_DEBUT ==="
MARQUEUR_ANNOTATIONS_FIN = "% === LILYCORE_ANNOTATIONS_FIN ==="

# Pas vertical entre deux pistes (staff-spaces), partagé Python/Scheme.
DY_RYTHME = 2.4
_DY_RYTHME_FRACTION = Fraction(12, 5)

_RE_BLOC_ANNOTATIONS = re.compile(
    r"(?m)^"
    + re.escape(MARQUEUR_ANNOTATIONS_DEBUT)
    + r"\r?\n.*?^"
    + re.escape(MARQUEUR_ANNOTATIONS_FIN)
    + r"(?:\r?\n)*",
    flags=re.DOTALL,
)


# ---------------------------------------------------------------------------
# 1. Options et modèle de données par colonne / attaque
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class OptionsAnnotations:
    """Options des couches d'annotations visuelles activables indépendamment.

    Toute future couche graphique s'ajoute ici sous forme d'un drapeau booléen
    et s'enregistre dans :data:`REGISTRE_COUCHES`.
    """

    rythme: bool = True

    @property
    def actives(self) -> tuple[str, ...]:
        couches: list[str] = []
        if self.rythme:
            couches.append("rythme")
        return tuple(couches)


@dataclass(frozen=True)
class ItemGroupe:
    """Élément individuel (hauteur MIDI unique) au sein d'une attaque."""

    midi: int
    principal: str
    suite: str | None
    notes: tuple[Any, ...]


@dataclass(frozen=True)
class ElementRythme:
    """Élément d'attaque enrichi de sa géométrie rythmique (piste et barre)."""

    moment: Fraction
    index: int
    midi: int
    principal: str
    suite: str | None
    piste: int
    fin: Fraction
    fin_barre: Fraction
    porte_barre: bool
    item_markup: str
    rappel_markup: str


@dataclass(frozen=True)
class BarreRythme:
    """Barre horizontale fine reliant une attaque à la fin sonnante d'une note."""

    identifiant: int
    piste: int
    debut: Fraction
    fin: Fraction
    item_markup: str
    rappel_markup: str


@dataclass(frozen=True)
class SilenceRythme:
    """Symbole de silence (``⏚``) émis sur une colonne sans attaque.

    ``y_piste`` peut être entier (piste elle-même) ou demi-entier (centrage
    entre deux pistes contiguës).
    """

    moment: Fraction
    y_piste: Fraction
    symbole: str


@dataclass(frozen=True)
class ResultatRythme:
    """Résultat complet du calcul de la couche ``rythme`` pour un mouvement."""

    elements: list[ElementRythme]
    barres: list[BarreRythme]
    silences: list[SilenceRythme]
    frontieres: frozenset[Fraction]
    pistes_max: int = 0


@dataclass
class AnnotationColonne:
    """Marqueurs visuels injectés sur une colonne temporelle de ``Lyrics``.

    Structure neutre partagée par toutes les couches d'annotations :
    - ``avant_grace`` : marqueurs devant s'exécuter sur la frontière avant un
      ``\\grace { ... }`` (ex. arrêt de barre sur barre de mesure).
    - ``apres_grace`` : marqueurs émis au moment principal juste avant la
      syllabe ou le ``\\skip``.
    - ``fin_flux`` : marqueurs de clôture émis après le dernier événement
      (avant l'éventuel ``|`` final).
    """

    avant_grace: list[str] = field(default_factory=list)
    apres_grace: list[str] = field(default_factory=list)
    fin_flux: list[str] = field(default_factory=list)


# ---------------------------------------------------------------------------
# 2. Couche « rythme » : formatage des markups, barres, pistes et silences
# ---------------------------------------------------------------------------


def _formater_decimal(valeur: Fraction) -> str:
    """Format décimal exact et compact d'une fraction (dénominateur 2/5/10)."""

    valeur = Fraction(valeur)
    if valeur.denominator == 1:
        return str(valeur.numerator)
    signe = "-" if valeur < 0 else ""
    num, den = abs(valeur.numerator), valeur.denominator
    entier, reste = divmod(num, den)
    chiffres: list[str] = []
    for _ in range(8):
        if reste == 0:
            break
        reste *= 10
        chiffre, reste = divmod(reste, den)
        chiffres.append(str(chiffre))
    partie = "".join(chiffres).rstrip("0")
    return signe + str(entier) + (("." + partie) if partie else "")


def formater_y_piste(y_piste: int | Fraction) -> str:
    """Coordonnée Y (staff-space) d'une piste ou d'un centrage demi-piste."""

    return _formater_decimal(Fraction(y_piste) * _DY_RYTHME_FRACTION)


def _expression_markup_item(
    item: ItemGroupe, citer_parole: Callable[[str], str]
) -> str:
    """Markup de l'item utilisable tel quel dans un bloc ``\\markup``."""

    if item.suite is None:
        return citer_parole(item.principal)
    return (
        "\\concat { "
        + citer_parole(item.principal)
        + " \\lower #0.4 \\fontsize #-3 "
        + citer_parole(item.suite)
        + " }"
    )


def _markup_item_complet(
    item: ItemGroupe, citer_parole: Callable[[str], str]
) -> str:
    """Argument ``markup`` complet transmis à ``\\lcBarStart``."""

    expression = _expression_markup_item(item, citer_parole)
    if item.suite is None:
        return expression
    return "\\markup " + expression


def _markup_rappel(
    item: ItemGroupe, citer_parole: Callable[[str], str]
) -> str:
    """Symbole principal seul (sans exposant d'ornement) pour le rappel."""

    return citer_parole(item.principal)


def formater_attaque_rythme(
    items: Sequence[ItemGroupe],
    pistes: Sequence[int],
    citer_parole: Callable[[str], str],
) -> str:
    """Syllabe ``LyricText`` d'une attaque en empilement vertical strict.

    Une seule note sans ornement sur la piste ``0`` reste une chaîne simple
    citée. Sinon, un ``\\markup \\overlay { ... }`` place chaque item à sa
    piste ``\\raise #(piste * dy)`` ; ``\\overlay`` aligne tous les items sur
    le bord gauche ``X = 0`` de la boîte ``LyricText``.
    """

    if not items:
        return '""'
    if len(items) == 1 and pistes and pistes[0] == 0 and items[0].suite is None:
        return citer_parole(items[0].principal)

    paires = sorted(
        zip(pistes, range(len(items)), items),
        key=lambda trio: (trio[0], trio[1]),
    )
    fragments: list[str] = []
    for piste, _index, item in paires:
        expression = _expression_markup_item(item, citer_parole)
        if piste > 0:
            fragments.append(
                f"\\raise #{formater_y_piste(piste)} {expression}"
            )
        else:
            fragments.append(expression)
    return "\\markup \\overlay { " + " ".join(fragments) + " }"


def formater_silence_rythme(
    y_pistes: Sequence[int | Fraction],
    symbole: str,
    citer_parole: Callable[[str], str],
) -> str:
    """Syllabe ``LyricText`` d'une colonne de silence (un ou plusieurs ``⏚``)."""

    if not symbole:
        return ""
    positions = sorted(set(Fraction(y) for y in y_pistes))
    if not positions:
        positions = [Fraction(0)]
    if len(positions) == 1 and positions[0] == 0:
        return citer_parole(symbole)

    fragments: list[str] = []
    for y in positions:
        cite = citer_parole(symbole)
        if y == 0:
            fragments.append(cite)
        else:
            fragments.append(f"\\raise #{formater_y_piste(y)} {cite}")
    return "\\markup \\overlay { " + " ".join(fragments) + " }"


def _cle_ordre_element(
    element: ElementRythme, ordre_groupe: str
) -> tuple[Any, ...]:
    """Ordre total déterministe du bas vers le haut (garantit un DAG)."""

    midi_cle = element.midi if ordre_groupe == "grave_aigu" else -element.midi
    return (midi_cle, element.principal, element.moment, element.index)


def _chevauche(a: ElementRythme, b: ElementRythme) -> bool:
    """Chevauchement des intervalles ``[debut, fin_barre]`` (règle exacte)."""

    s1, e1 = a.moment, a.fin_barre
    s2, e2 = b.moment, b.fin_barre
    return (
        s1 == s2
        or (s1 < s2 < e1)
        or (s2 < s1 < e2)
        or (max(s1, s2) < min(e1, e2))
    )


def _allouer_pistes_composante(
    composante: Sequence[ElementRythme], ordre_groupe: str
) -> list[int]:
    """Alloue les pistes ``0..`` d'une composante par plus long chemin (Kahn)."""

    n = len(composante)
    if n == 0:
        return []
    cles = [_cle_ordre_element(e, ordre_groupe) for e in composante]
    adj: list[list[int]] = [[] for _ in range(n)]
    indeg = [0] * n
    for i in range(n):
        for j in range(i + 1, n):
            if not _chevauche(composante[i], composante[j]):
                continue
            if cles[i] < cles[j]:
                adj[i].append(j)
                indeg[j] += 1
            elif cles[j] < cles[i]:
                adj[j].append(i)
                indeg[i] += 1
            else:  # pragma: no cover - l'ordre total est strict par construction
                if i < j:
                    adj[i].append(j)
                    indeg[j] += 1
                else:
                    adj[j].append(i)
                    indeg[i] += 1

    pistes = [0] * n
    file = deque(index for index in range(n) if indeg[index] == 0)
    traites = 0
    while file:
        source = file.popleft()
        traites += 1
        for cible in adj[source]:
            if pistes[cible] < pistes[source] + 1:
                pistes[cible] = pistes[source] + 1
            indeg[cible] -= 1
            if indeg[cible] == 0:
                file.append(cible)
    if traites != n:  # pragma: no cover - impossible avec l'ordre total
        raise ValueError("cycle détecté dans l'allocation des pistes rythmiques")
    return pistes


def _intervalles_sonnants(
    notes_sonnantes: Sequence[Any], fin_effective: Fraction
) -> list[tuple[Fraction, Fraction]]:
    """Union fusionnée des plages sonnantes dans ``[0, fin_effective]``."""

    intervalles: list[tuple[Fraction, Fraction]] = []
    for note in notes_sonnantes:
        if getattr(note, "grace", Fraction(0)) != 0:
            continue
        if getattr(note, "son_duree", Fraction(0)) <= 0:
            continue
        debut = max(Fraction(0), note.moment)
        fin = min(fin_effective, note.fin_sonnante)
        if fin > debut:
            intervalles.append((debut, fin))
    intervalles.sort()
    fusion: list[list[Fraction]] = []
    for debut, fin in intervalles:
        if not fusion or debut > fusion[-1][1]:
            fusion.append([debut, fin])
        elif fin > fusion[-1][1]:
            fusion[-1][1] = fin
    return [(debut, fin) for debut, fin in fusion]


def calculer_rythme(
    attaques_items: Sequence[tuple[Fraction, Sequence[ItemGroupe]]],
    notes_sonnantes: Sequence[Any],
    fin_effective: Fraction,
    ordre_groupe: str,
    silence: str,
    citer_parole: Callable[[str], str],
) -> ResultatRythme:
    """Calcule barres, pistes verticales et symboles de silence d'un mouvement.

    Règles principales :
    - ``fin`` d'un item = ``min(max(fin_sonnante des notes), fin_effective)``,
      tronquée sur ré-attaque d'unisson (même MIDI + même symbole principal) ;
    - une barre n'existe que si ``fin > moment_de_l_attaque_suivante`` ;
    - composantes connexes dès que ``t_i >= max(fin des barres précédentes)`` ;
    - pistes par plus long chemin d'un DAG orienté du grave vers l'aigu ;
    - silences totaux (intervalle sans aucune note sonnante) et silences
      partiels (fins de barres pendant qu'une autre note sonne encore).
    """

    nb_attaques = len(attaques_items)
    elements_par_attaque: list[list[ElementRythme]] = []
    moments_attaques = [moment for moment, _items in attaques_items]

    for index_attaque, (debut, items) in enumerate(attaques_items):
        elements: list[ElementRythme] = []
        attaque_suivante = (
            moments_attaques[index_attaque + 1]
            if index_attaque + 1 < nb_attaques
            else None
        )
        for index_item, item in enumerate(items):
            fin = min(
                max(
                    (note.fin_sonnante for note in item.notes),
                    default=debut,
                ),
                fin_effective,
            )
            # Troncature sur ré-attaque d'unisson (même MIDI + même principal).
            for suivant in range(index_attaque + 1, nb_attaques):
                moment_suivant = moments_attaques[suivant]
                if moment_suivant >= fin:
                    break
                if moment_suivant <= debut:
                    continue
                items_suivants = attaques_items[suivant][1]
                if any(
                    autre.midi == item.midi
                    and autre.principal == item.principal
                    for autre in items_suivants
                ):
                    fin = moment_suivant
                    break
            porte_barre = (
                attaque_suivante is not None and fin > attaque_suivante
            )
            fin_barre = fin if porte_barre else debut
            elements.append(
                ElementRythme(
                    moment=debut,
                    index=index_item,
                    midi=item.midi,
                    principal=item.principal,
                    suite=item.suite,
                    piste=0,
                    fin=fin,
                    fin_barre=fin_barre,
                    porte_barre=porte_barre,
                    item_markup=_markup_item_complet(item, citer_parole),
                    rappel_markup=_markup_rappel(item, citer_parole),
                )
            )
        elements_par_attaque.append(elements)

    # Composantes connexes et allocation des pistes.
    composantes: list[list[ElementRythme]] = []
    courante: list[ElementRythme] = []
    max_fin: Fraction | None = None
    for elements in elements_par_attaque:
        if not elements:
            continue
        moment = elements[0].moment
        if max_fin is None or moment >= max_fin:
            if courante:
                composantes.append(courante)
            courante = []
            max_fin = moment
        courante.extend(elements)
        fins_barres = [e.fin_barre for e in elements if e.porte_barre]
        if fins_barres:
            max_fin = max(max_fin, max(fins_barres))
    if courante:
        composantes.append(courante)

    pistes_par_cle: dict[tuple[Fraction, int], int] = {}
    for composante in composantes:
        pistes = _allouer_pistes_composante(composante, ordre_groupe)
        for element, piste in zip(composante, pistes):
            pistes_par_cle[(element.moment, element.index)] = piste

    elements_finaux: list[ElementRythme] = []
    for elements in elements_par_attaque:
        for element in elements:
            elements_finaux.append(
                replace(
                    element,
                    piste=pistes_par_cle[(element.moment, element.index)],
                )
            )
    elements_finaux.sort(key=lambda e: (e.moment, e.index))

    elements_barres = [e for e in elements_finaux if e.porte_barre]
    elements_barres.sort(key=lambda e: (e.moment, e.piste, e.index))
    barres: list[BarreRythme] = []
    for identifiant, element in enumerate(elements_barres, start=1):
        barres.append(
            BarreRythme(
                identifiant=identifiant,
                piste=element.piste,
                debut=element.moment,
                fin=element.fin,
                item_markup=element.item_markup,
                rappel_markup=element.rappel_markup,
            )
        )

    frontieres: set[Fraction] = set()
    for barre in barres:
        if Fraction(0) < barre.fin < fin_effective:
            frontieres.add(barre.fin)

    # Plages sonnantes et intervalles de silence total.
    fusion = _intervalles_sonnants(notes_sonnantes, fin_effective)
    silences: list[SilenceRythme] = []
    fins_par_piste: dict[Fraction, set[int]] = defaultdict(set)
    for barre in barres:
        fins_par_piste[barre.fin].add(barre.piste)

    curseur = Fraction(0)
    trous: list[tuple[Fraction, Fraction]] = []
    for debut_son, fin_son in fusion:
        if curseur < debut_son:
            trous.append((curseur, debut_son))
        if fin_son > curseur:
            curseur = fin_son
    if curseur < fin_effective:
        trous.append((curseur, fin_effective))

    moments_attaques_set = set(moments_attaques)
    for debut_trou, fin_trou in trous:
        if debut_trou >= fin_trou:
            continue
        frontieres.add(debut_trou)
        if not silence:
            continue
        pistes_fin = sorted(fins_par_piste.get(debut_trou, set()))
        if pistes_fin:
            y_piste = Fraction(pistes_fin[0] + pistes_fin[-1], 2)
        else:
            y_piste = Fraction(0)
        silences.append(
            SilenceRythme(
                moment=debut_trou,
                y_piste=y_piste,
                symbole=silence,
            )
        )

    def sonne_apres(moment: Fraction) -> bool:
        """Vrai si au moins une note sonne immédiatement après ``moment``."""

        for debut, fin in fusion:
            if debut > moment:
                break
            if debut <= moment < fin:
                return True
        return False

    # Silences partiels : une ou plusieurs barres finissent pendant qu'une
    # autre note continue de sonner, sur une colonne sans attaque.
    for moment, pistes_set in sorted(fins_par_piste.items()):
        if not (Fraction(0) < moment < fin_effective):
            continue
        if moment in moments_attaques_set:
            continue
        if not sonne_apres(moment):
            continue
        frontieres.add(moment)
        if not silence:
            continue
        pistes = sorted(pistes_set)
        blocs: list[tuple[int, int]] = []
        if pistes:
            debut_bloc = precedent = pistes[0]
            for piste in pistes[1:]:
                if piste == precedent + 1:
                    precedent = piste
                else:
                    blocs.append((debut_bloc, precedent))
                    debut_bloc = precedent = piste
            blocs.append((debut_bloc, precedent))
        for l_min, l_max in blocs:
            silences.append(
                SilenceRythme(
                    moment=moment,
                    y_piste=Fraction(l_min + l_max, 2),
                    symbole=silence,
                )
            )

    silences.sort(key=lambda s: (s.moment, s.y_piste))
    pistes_max = (
        max((element.piste for element in elements_finaux), default=-1) + 1
        if elements_finaux
        else 0
    )
    return ResultatRythme(
        elements=elements_finaux,
        barres=barres,
        silences=silences,
        frontieres=frozenset(frontieres),
        pistes_max=pistes_max,
    )


def formater_debut_barre(barre: BarreRythme) -> str:
    """Commande ``\\lyricmode`` ouvrant une barre horizontale de tenue."""

    return (
        f"\\lcBarStart #{barre.identifiant} #{barre.piste} "
        f"{barre.item_markup} {barre.rappel_markup}"
    )


def formater_fin_barre(identifiant: int, sur_barre: bool) -> str:
    """Commande ``\\lyricmode`` fermant une barre horizontale de tenue."""

    drapeau = "##t" if sur_barre else "##f"
    return f"\\lcBarStop #{identifiant} {drapeau}"


def injecter_dans_prefixe_grace(
    prefixe_grace: str, marqueurs: Sequence[str]
) -> str:
    """Insère ``marqueurs`` au tout début d'un bloc ``\\grace { ... }``.

    Lorsqu'une barre se termine exactement sur une barre de mesure suivie
    d'une note d'agrément, placer ``\\lcBarStop #id ##t`` au début du
    ``\\grace`` garantit sa résolution au moment ``t:-grace`` (colonne de la
    barre de mesure, avant la grâce et avant un éventuel ``\\break``).
    """

    if not marqueurs:
        return prefixe_grace
    entete = "\\grace { "
    if prefixe_grace.startswith(entete):
        return entete + " ".join(marqueurs) + " " + prefixe_grace[len(entete) :]
    return " ".join(marqueurs) + " " + prefixe_grace


# ---------------------------------------------------------------------------
# 3. Couche de rendu Scheme LilyPond 2.26.0 (bus commun + couches modulaires)
# ---------------------------------------------------------------------------


_SCHEME_BUS_COMMUN = r"""  ;; Bus d'annotations extensible par contexte Lyrics (table a cles faibles :
  ;; aucune fuite memoire, aucune mutation des tables globales LilyPond).
  (define lc-annotation-queues (make-weak-key-hash-table))

  (define (lc-push-annotation! ctx payload)
    (hashq-set! lc-annotation-queues ctx
                (cons payload (hashq-ref lc-annotation-queues ctx '()))))

  (define (lc-pop-annotations! ctx)
    (let ((evs (reverse (hashq-ref lc-annotation-queues ctx '()))))
      (hashq-remove! lc-annotation-queues ctx)
      evs))

  (define (lc-emit-annotation payload)
    (make-music 'ApplyContext
                'procedure
                (lambda (ctx)
                  (lc-push-annotation! ctx payload))))

  ;; Registre de fabriques de couches d'annotations pour l'engraver Lyrics.
  ;; Chaque fabrique recoit le contexte Lyrics et renvoie une alist optionnelle
  ;; de callbacks ('on-event, 'on-timestep, 'on-finalize).
  (define lc-annotation-layer-factories '())

  (define (lc-register-annotation-layer! factory)
    (set! lc-annotation-layer-factories
          (append lc-annotation-layer-factories (list factory))))"""

_SCHEME_ENGRAVER_COMMUN = r"""  ;; Engraver Scheme extensible installe dans le contexte Lyrics.
  ;; Les spanners sont crees dans process-music (via 'on-event) afin que
  ;; Axis_group_engraver du contexte Lyrics les adopte dans son
  ;; VerticalAxisGroup (alignement Y sur Lyrics + skylines entre portees).
  (define (lc-lyric-annotations-engraver context)
    (let ((layers (map (lambda (f) (f context)) lc-annotation-layer-factories))
          (step-lyric #f)
          (last-command-col #f))
      (make-engraver
       (acknowledgers
        ((lyric-syllable-interface engraver grob source-engraver)
         (set! step-lyric grob)))
       ((process-music trans)
        (let ((evs (lc-pop-annotations! context)))
          (for-each
           (lambda (ev)
             (for-each
              (lambda (layer)
                (let ((cb (assq-ref layer 'on-event)))
                  (when cb (cb trans ev))))
              layers))
           evs)))
       ((stop-translation-timestep trans)
        (let* ((mus-col (ly:context-property context 'currentMusicalColumn))
               (cmd-col (ly:context-property context 'currentCommandColumn)))
          (when (ly:grob? cmd-col)
            (set! last-command-col cmd-col))
          (for-each
           (lambda (layer)
             (let ((cb (assq-ref layer 'on-timestep)))
               (when cb (cb trans mus-col cmd-col step-lyric))))
           layers)
          (set! step-lyric #f)))
       ((finalize trans)
        (let ((cmd-col (or (let ((c (ly:context-property context 'currentCommandColumn)))
                             (and (ly:grob? c) c))
                           last-command-col)))
          (for-each
           (lambda (layer)
             (let ((cb (assq-ref layer 'on-finalize)))
               (when cb (cb trans cmd-col))))
           layers))))))"""

_SCHEME_COUCHE_RYTHME = (
    r"""  ;; --- Couche d'annotations : indications rythmiques (mini piano-roll) ---
  ;; Pas vertical entre pistes (staff-spaces), partage Python/Scheme.
  (define lc-rhythm-dy @DY_RYTHME@)
  ;; Demi-hauteur du texte des paroles : centre vertical des barres.
  (define lc-rhythm-bar-mid-y 0.48)
  ;; Finesse de la barre : 0.8 * line-thickness.
  (define lc-rhythm-thickness-factor 0.8)
  ;; Gris moyen des barres et du rappel apres saut de ligne.
  (define lc-rhythm-gray 0.45)
  ;; Ecarts horizontaux (staff-spaces).
  (define lc-rhythm-start-gap 0.28)
  (define lc-rhythm-break-gap 0.35)
  (define lc-rhythm-after-rem-gap 0.22)
  (define lc-rhythm-end-lyric-gap 0.32)
  (define lc-rhythm-end-bar-gap 0.35)
  (define lc-rhythm-min-length 0.12)

  ;; Interprete un markup avec la police et la taille effectives d'un grob.
  (define (lc-markup-stencil lyric-grob mkup)
    (if (or (not mkup) (and (string? mkup) (string-null? mkup)))
        #f
        (let ((stil (grob-interpret-markup lyric-grob mkup)))
          (if (ly:stencil? stil) stil #f))))

  ;; Mesure la largeur reelle (en staff-space) d'un markup.
  (define (lc-markup-width lyric-grob mkup)
    (let ((stil (lc-markup-stencil lyric-grob mkup)))
      (if (not stil)
          0.0
          (let ((ext (ly:stencil-extent stil X)))
            (if (interval-empty? ext)
                0.0
                (max 0.0 (interval-length ext)))))))

  (define (lc-gray-stencil stil)
    (if (ly:stencil? stil)
        (ly:stencil-in-color stil
                             lc-rhythm-gray lc-rhythm-gray lc-rhythm-gray)
        stil))

  (define (lc-rhythm-line thick x1 y1 x2 y2)
    (lc-gray-stencil (make-line-stencil thick x1 y1 x2 y2)))

  (define (lc-grob-left-x grob common-x)
    (let* ((ext (ly:grob-extent grob common-x X)))
      (if (interval-empty? ext)
          (ly:grob-relative-coordinate grob common-x X)
          (car ext))))

  (define (lc-grob-right-x grob common-x)
    (let* ((ext (ly:grob-extent grob common-x X)))
      (if (interval-empty? ext)
          (ly:grob-relative-coordinate grob common-x X)
          (cdr ext))))

  ;; Stencil vectoriel d'une barre horizontale fine grise + rappel apres \break.
  (define (lc-rhythm-bar-stencil grob)
    (let* ((details (ly:grob-property grob 'details '()))
           (lane (or (assq-ref details 'lane) 0))
           (item-mkup (assq-ref details 'item))
           (reminder-mkup (assq-ref details 'reminder))
           (start-lyric (assq-ref details 'start-lyric))
           (end-lyric (assq-ref details 'end-lyric))
           (left-bound (ly:spanner-bound grob LEFT))
           (right-bound (ly:spanner-bound grob RIGHT)))
      (if (or (not (ly:grob? left-bound)) (not (ly:grob? right-bound)))
          empty-stencil
          (let* ((orig (ly:grob-original grob))
                 (siblings (if (ly:grob? orig) (ly:spanner-broken-into orig) '()))
                 (continued-from-prev?
                  (and (pair? siblings) (not (eq? grob (car siblings)))))
                 (continues-to-next?
                  (and (pair? siblings) (not (eq? grob (last siblings)))))
                 (broken-left (or continued-from-prev?
                                  (= (ly:item-break-dir left-bound) RIGHT)))
                 (broken-right continues-to-next?)
                 (end-at-line-break? (= (ly:item-break-dir right-bound) LEFT))
                 (my-sys (ly:grob-system grob))
                 (same-sys? (lambda (g)
                              (and (ly:grob? g)
                                   (eq? my-sys (ly:grob-system g)))))
                 (valid-start-lyric (and (not broken-left)
                                         (same-sys? start-lyric)
                                         start-lyric))
                 (valid-end-lyric (and (not broken-right)
                                       (not end-at-line-break?)
                                       (same-sys? end-lyric)
                                       end-lyric))
                 (layout (ly:grob-layout grob))
                 (line-thick (ly:output-def-lookup layout 'line-thickness 0.1))
                 (thick (* line-thick lc-rhythm-thickness-factor))
                 (y-bar (+ (* lane lc-rhythm-dy) lc-rhythm-bar-mid-y))
                 (x-refs (filter ly:grob?
                                 (list grob left-bound right-bound
                                       valid-start-lyric valid-end-lyric)))
                 (common-x (ly:grob-common-refpoint-of-array
                            grob (ly:grob-list->grob-array x-refs) X))
                 (spanner-x (ly:grob-relative-coordinate grob common-x X))
                 ;; Rappel discret en gris apres un saut de ligne \break.
                 (rem-base-stil
                  (and broken-left
                       reminder-mkup
                       (lc-markup-stencil
                        grob (make-fontsize-markup -2 reminder-mkup))))
                 (rem-stil (and rem-base-stil (lc-gray-stencil rem-base-stil)))
                 (rem-width
                  (if rem-stil
                      (let ((ext (ly:stencil-extent rem-stil X)))
                        (if (interval-empty? ext)
                            0.0
                            (max 0.0 (interval-length ext))))
                      0.0))
                 (x-rem-abs (+ (lc-grob-right-x left-bound common-x)
                               lc-rhythm-break-gap))
                 (x-start-abs
                  (if broken-left
                      (+ x-rem-abs rem-width lc-rhythm-after-rem-gap)
                      (let* ((base (if (ly:grob? valid-start-lyric)
                                       valid-start-lyric
                                       left-bound))
                             (x0 (lc-grob-left-x base common-x))
                             (ref-grob (if (ly:grob? valid-start-lyric)
                                           valid-start-lyric
                                           grob))
                             (w-item (lc-markup-width ref-grob item-mkup)))
                        (+ x0 w-item lc-rhythm-start-gap))))
                 (x-end-abs
                  (cond
                   (broken-right
                    (lc-grob-left-x right-bound common-x))
                   ((ly:grob? valid-end-lyric)
                    (- (lc-grob-left-x valid-end-lyric common-x)
                       lc-rhythm-end-lyric-gap))
                   (else
                    (- (lc-grob-left-x right-bound common-x)
                       lc-rhythm-end-bar-gap))))
                 (x-start (- x-start-abs spanner-x))
                 (x-end (- x-end-abs spanner-x))
                 (bar-stil
                  (if (> x-end (+ x-start lc-rhythm-min-length))
                      (lc-rhythm-line thick x-start y-bar x-end y-bar)
                      empty-stencil))
                 (rem-placed
                  (if rem-stil
                      (ly:stencil-translate
                       rem-stil
                       (cons (- x-rem-abs spanner-x)
                             (* lane lc-rhythm-dy)))
                      empty-stencil)))
            (ly:stencil-add bar-stil rem-placed)))))

  ;; Fabrique de la couche « rythme » pour l'engraver Lyrics.
  (define (lc-make-rhythm-layer context)
    (let ((active-bars (make-hash-table))
          (new-bars '())
          (step-stops '()))
      (define (finish-bar! trans id col lyric at-bar)
        (let ((entry (hashv-ref active-bars id #f)))
          (when entry
            (let* ((sp (car entry))
                   (det (cdr entry)))
              (set! det (acons 'end-lyric (if at-bar #f lyric) det))
              (ly:grob-set-property! sp 'details det)
              (ly:spanner-set-bound! sp RIGHT col)
              (ly:engraver-announce-end-grob trans sp '())
              (hashv-remove! active-bars id)))))
      (list
       (cons 'on-event
             (lambda (trans ev)
               (case (car ev)
                 ((bar-stop)
                  (set! step-stops (cons (cdr ev) step-stops)))
                 ((bar-start)
                  (let* ((info (cdr ev))
                         (id (list-ref info 0))
                         (lane (list-ref info 1))
                         (item (list-ref info 2))
                         (reminder (list-ref info 3))
                         (sp (ly:engraver-make-spanner trans 'HorizontalBracket '()))
                         (det (list (cons 'lane lane)
                                    (cons 'item item)
                                    (cons 'reminder reminder)
                                    (cons 'start-lyric #f)
                                    (cons 'end-lyric #f))))
                    (ly:grob-set-property! sp 'outside-staff-priority #f)
                    (ly:grob-set-property! sp 'Y-offset 0)
                    (ly:grob-set-property! sp 'direction CENTER)
                    (ly:grob-set-property! sp 'bracket-flare '(0 . 0))
                    (ly:grob-set-property! sp 'thickness lc-rhythm-thickness-factor)
                    (ly:grob-set-property! sp 'stencil lc-rhythm-bar-stencil)
                    (ly:grob-set-property! sp 'vertical-skylines
                                           grob::unpure-vertical-skylines-from-stencil)
                    (ly:grob-set-property! sp 'Y-extent ly:grob::stencil-height)
                    (ly:grob-set-property! sp 'details det)
                    (set! new-bars (cons (cons id (cons sp det)) new-bars)))))))
       (cons 'on-timestep
             (lambda (trans mus-col cmd-col step-lyric)
               ;; 1. Fermer les barres qui s'achevent a ce pas de temps.
               (for-each
                (lambda (stop-info)
                  (let* ((id (car stop-info))
                         (at-bar (cadr stop-info))
                         (entry (hashv-ref active-bars id #f))
                         (col (if (ly:grob? cmd-col) cmd-col mus-col)))
                    (when entry
                      (finish-bar! trans id col
                                   (if at-bar #f step-lyric)
                                   at-bar))))
                (reverse step-stops))
               ;; 2. Finaliser les nouvelles barres demarrees a ce pas de temps.
               (for-each
                (lambda (item)
                  (let* ((id (car item))
                         (entry (cdr item))
                         (sp (car entry))
                         (det (cdr entry))
                         (det (acons 'start-lyric step-lyric
                                     (assq-remove! det 'start-lyric))))
                    (set-cdr! entry det)
                    (ly:grob-set-property! sp 'details det)
                    (ly:spanner-set-bound! sp LEFT (if (ly:grob? mus-col) mus-col cmd-col))
                    (hashv-set! active-bars id entry)))
                (reverse new-bars))
               (set! new-bars '())
               (set! step-stops '())))
       (cons 'on-finalize
             (lambda (trans cmd-col)
               (when (ly:grob? cmd-col)
                 (let ((ids '()))
                   (hash-for-each (lambda (id _entry) (set! ids (cons id ids))) active-bars)
                   (for-each (lambda (id)
                               (finish-bar! trans id cmd-col #f #t))
                             (sort ids <)))))))))

  (lc-register-annotation-layer! lc-make-rhythm-layer)

  (define lcBarStart
    (define-music-function (id lane item reminder)
      (integer? integer? markup? markup?)
      (lc-emit-annotation (list 'bar-start id lane item reminder))))

  (define lcBarStop
    (define-music-function (id at-bar)
      (integer? boolean?)
      (lc-emit-annotation (list 'bar-stop id at-bar))))"""
).replace("@DY_RYTHME@", str(DY_RYTHME))


@dataclass(frozen=True)
class CoucheAnnotation:
    """Description déclarative d'une couche d'annotations visuelles sur ``Lyrics``."""

    nom: str
    detecteur: Callable[[str], bool]
    code_scheme: str


REGISTRE_COUCHES: dict[str, CoucheAnnotation] = {
    "rythme": CoucheAnnotation(
        nom="rythme",
        detecteur=lambda texte: "\\lcBarStart" in texte or "\\lcBarStop" in texte,
        code_scheme=_SCHEME_COUCHE_RYTHME,
    ),
}


def couches_requises_pour_blocs(blocs: Sequence[str]) -> tuple[str, ...]:
    """Détermine les couches d'annotations réellement utilisées dans ``blocs``."""

    requises: list[str] = []
    for nom, couche in REGISTRE_COUCHES.items():
        if any(couche.detecteur(bloc) for bloc in blocs):
            requises.append(nom)
    return tuple(requises)


def construire_preambule_annotations(couches: Sequence[str]) -> str:
    """Assemble le bloc Scheme + ``\\layout`` pour les couches demandées.

    Renvoie ``""`` lorsqu'aucune couche n'est active : aucun code résiduel
    n'est injecté dans la partition générée.
    """

    selection: list[CoucheAnnotation] = []
    vus: set[str] = set()
    for nom in couches:
        if nom in vus:
            continue
        if nom not in REGISTRE_COUCHES:
            raise ValueError(f"couche d'annotations inconnue : {nom!r}")
        vus.add(nom)
        selection.append(REGISTRE_COUCHES[nom])

    if not selection:
        return ""

    sections_scheme = [_SCHEME_BUS_COMMUN]
    for couche in selection:
        sections_scheme.append(couche.code_scheme)
    sections_scheme.append(_SCHEME_ENGRAVER_COMMUN)

    corps_scheme = "\n\n".join(sections_scheme)
    return (
        f"{MARQUEUR_ANNOTATIONS_DEBUT}\n"
        f"#(begin\n{corps_scheme})\n\n"
        "\\layout {\n"
        "  \\context {\n"
        "    \\Lyrics\n"
        "    \\consists #lc-lyric-annotations-engraver\n"
        "  }\n"
        "}\n"
        f"{MARQUEUR_ANNOTATIONS_FIN}\n"
    )


def retirer_preambule_annotations(texte: str) -> str:
    """Supprime tout bloc d'annotations généré précédemment (idempotence)."""

    return _RE_BLOC_ANNOTATIONS.sub("", texte)
