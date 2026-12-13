"""Annotations visuelles extensibles sur la ligne ``Lyrics`` (LilyPond 2.26.0).

Ce module isole la gestion des couches d'annotations graphiques superposées à la
ligne de paroles ``\\lyricmode`` afin de pouvoir activer/désactiver chaque couche
indépendamment et greffer facilement de futurs enrichissements (ex. rythme).

Couche actuellement fournie :
- ``liaisons`` : crochets horizontaux vectoriels (brackets) pour les liaisons
  de tenue (``Tie``), jusqu'à 4 emplacements simultanés (1 bas, 2 haut,
  3 bas +2/3, 4 haut +2/3), accord entier tenu (trait horizontal à retours
  verticaux + crochet partant du centre) et accord partiel tenu (départ calé
  sur la boîte englobante réelle du symbole ciblé).
"""

from __future__ import annotations

from dataclasses import dataclass, field
from fractions import Fraction
import re
from typing import Any, Callable, Sequence

# ---------------------------------------------------------------------------
# Constantes publiques
# ---------------------------------------------------------------------------

MARQUEUR_ANNOTATIONS_DEBUT = "% === LILYCORE_ANNOTATIONS_DEBUT ==="
MARQUEUR_ANNOTATIONS_FIN = "% === LILYCORE_ANNOTATIONS_FIN ==="

MAX_SLOTS_LIAISONS = 4
SLOTS_LIAISONS = (1, 2, 3, 4)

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

    Toute future couche graphique (ex. indications de rythme) s'ajoute ici sous
    forme d'un drapeau booléen et s'enregistre dans :data:`REGISTRE_COUCHES`.
    """

    liaisons: bool = True

    @property
    def actives(self) -> tuple[str, ...]:
        couches: list[str] = []
        if self.liaisons:
            couches.append("liaisons")
        return tuple(couches)


@dataclass(frozen=True)
class ItemGroupe:
    """Élément individuel (hauteur MIDI unique) au sein d'une attaque."""

    midi: int
    principal: str
    suite: str | None
    notes: tuple[Any, ...]


@dataclass(frozen=True)
class LiaisonTenue:
    """Intervalle d'une liaison de tenue (``Tie``) alloué sur un slot ``1..4``."""

    identifiant: int
    slot: int
    debut: Fraction
    fin: Fraction
    mode: str  # "single" | "partial" | "chord"
    prefixe_ly: str
    cible_ly: str


@dataclass(frozen=True)
class ResultatLiaisons:
    """Résultat du calcul et de l'allocation des liaisons de tenue."""

    liaisons: list[LiaisonTenue]
    ignorees: int = 0


@dataclass
class AnnotationColonne:
    """Marqueurs visuels injectés sur une colonne temporelle de ``Lyrics``.

    Structure neutre partagée par toutes les couches d'annotations :
    - ``avant_grace`` : marqueurs devant s'exécuter sur la frontière avant un
      ``\\grace { ... }`` (ex. fermeture de liaison sur barre de mesure).
    - ``apres_grace`` : marqueurs émis au moment principal juste avant la
      syllabe ou le ``\\skip``.
    - ``fin_flux`` : marqueurs de clôture émis après le dernier événement
      (avant l'éventuel ``|`` final).
    """

    avant_grace: list[str] = field(default_factory=list)
    apres_grace: list[str] = field(default_factory=list)
    fin_flux: list[str] = field(default_factory=list)


# ---------------------------------------------------------------------------
# 2. Couche « liaisons » : intervalles, accords entiers/partiels, slots 1..4
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class _CandidatLiaison:
    debut: Fraction
    ordre: int
    fin: Fraction
    mode: str
    prefixe_ly: str
    cible_ly: str


def _note_est_liee_depart(note: Any) -> bool:
    """Vrai si la note attaquée est prolongée par une liaison de tenue (Tie)."""

    if getattr(note, "est_liee_depart", False):
        return True
    # Repli défensif pour des objets Note synthétiques construits sans passer
    # par _analyser_liaisons mais portant explicitement son_duree > duree.
    return bool(note.son_duree > note.duree)


def _construire_prefixe_accord(
    items_precedents: Sequence[ItemGroupe],
    groupe_debut: str,
    citer_parole: Callable[[str], str],
) -> str:
    """Construit l'expression ``markup?`` LilyPond précédant un symbole cible."""

    if not any(item.suite is not None for item in items_precedents):
        texte = groupe_debut + "".join(item.principal for item in items_precedents)
        return citer_parole(texte)

    fragments: list[str] = [citer_parole(groupe_debut)]
    for item in items_precedents:
        fragments.append(citer_parole(item.principal))
        if item.suite is not None:
            fragments.append(
                f"\\lower #0.4 \\fontsize #-3 {citer_parole(item.suite)}"
            )
    return "\\markup \\concat { " + " ".join(fragments) + " }"


def calculer_liaisons_tenue(
    attaques_items: Sequence[tuple[Fraction, Sequence[ItemGroupe]]],
    fin_effective: Fraction,
    groupe_debut: str,
    citer_parole: Callable[[str], str],
) -> ResultatLiaisons:
    """Calcule les intervalles de tenue (``Tie``) et alloue les slots ``1..4``.

    Règles :
    - Note unique tenue -> mode ``"single"`` (centré sur le symbole principal).
    - Accord ``( ... )`` dont **toutes** les hauteurs distinctes sont tenues
      ensemble sur la **même durée** -> 1 liaison en mode ``"chord"`` (trait
      horizontal fin à retours verticaux couvrant l'accord + crochet principal
      partant du centre).
    - Accord partiellement tenu (ou notes tenues sur des durées différentes) ->
      1 liaison par hauteur tenue en mode ``"partial"``, ancrée sur le symbole
      exact via ``prefixe_ly`` et ``cible_ly``.
    - Allocation dynamique des slots ``1..4`` (1 bas, 2 haut, 3 bas +2/3,
      4 haut +2/3) : libération à ``fin <= debut``, priorité au plus petit slot
      libre. Au-delà de 4 liaisons simultanées, les excédentaires sont ignorées
      sans erreur et comptées dans ``ignorees``.
    """

    candidats: list[_CandidatLiaison] = []
    for debut, items in attaques_items:
        if debut >= fin_effective or not items:
            continue

        tenues: list[tuple[int, ItemGroupe, Fraction]] = []
        for index, item in enumerate(items):
            notes_liees = [n for n in item.notes if _note_est_liee_depart(n)]
            if not notes_liees:
                continue
            fin = min(max(n.fin_sonnante for n in notes_liees), fin_effective)
            if fin > debut:
                tenues.append((index, item, fin))

        if not tenues:
            continue

        if len(items) == 1:
            _idx, item, fin = tenues[0]
            candidats.append(
                _CandidatLiaison(
                    debut=debut,
                    ordre=0,
                    fin=fin,
                    mode="single",
                    prefixe_ly='""',
                    cible_ly=citer_parole(item.principal),
                )
            )
            continue

        fins_distinctes = {fin for _idx, _item, fin in tenues}
        if len(tenues) == len(items) and len(fins_distinctes) == 1:
            fin_commune = next(iter(fins_distinctes))
            candidats.append(
                _CandidatLiaison(
                    debut=debut,
                    ordre=0,
                    fin=fin_commune,
                    mode="chord",
                    prefixe_ly='""',
                    cible_ly='""',
                )
            )
            continue

        for ordre_local, (index, item, fin) in enumerate(tenues):
            prefixe_ly = _construire_prefixe_accord(
                items[:index], groupe_debut, citer_parole
            )
            candidats.append(
                _CandidatLiaison(
                    debut=debut,
                    ordre=ordre_local,
                    fin=fin,
                    mode="partial",
                    prefixe_ly=prefixe_ly,
                    cible_ly=citer_parole(item.principal),
                )
            )

    candidats.sort(key=lambda c: (c.debut, c.ordre))

    actifs: dict[int, Fraction] = {}
    allouees: list[LiaisonTenue] = []
    ignorees = 0
    prochain_id = 1

    for candidat in candidats:
        a_liberer = [slot for slot, fin in actifs.items() if fin <= candidat.debut]
        for slot in a_liberer:
            del actifs[slot]

        slot_libre = next(
            (slot for slot in SLOTS_LIAISONS if slot not in actifs),
            None,
        )
        if slot_libre is None:
            ignorees += 1
            continue

        actifs[slot_libre] = candidat.fin
        allouees.append(
            LiaisonTenue(
                identifiant=prochain_id,
                slot=slot_libre,
                debut=candidat.debut,
                fin=candidat.fin,
                mode=candidat.mode,
                prefixe_ly=candidat.prefixe_ly,
                cible_ly=candidat.cible_ly,
            )
        )
        prochain_id += 1

    return ResultatLiaisons(liaisons=allouees, ignorees=ignorees)


def formater_debut_liaison(liaison: LiaisonTenue) -> str:
    """Commande ``\\lyricmode`` ouvrant le crochet d'une liaison de tenue."""

    return (
        f"\\lcTieStart #{liaison.identifiant} #{liaison.slot} "
        f"#'{liaison.mode} {liaison.prefixe_ly} {liaison.cible_ly}"
    )


def formater_fin_liaison(identifiant: int, sur_barre: bool) -> str:
    """Commande ``\\lyricmode`` fermant le crochet d'une liaison de tenue."""

    drapeau = "##t" if sur_barre else "##f"
    return f"\\lcTieStop #{identifiant} {drapeau}"


def injecter_dans_prefixe_grace(
    prefixe_grace: str, marqueurs: Sequence[str]
) -> str:
    """Insère ``marqueurs`` au tout début d'un bloc ``\\grace { ... }``.

    Lorsqu'une liaison se termine exactement sur une barre de mesure suivie
    d'une note d'agrément, placer ``\\lcTieStop #id ##t`` au début du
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

_SCHEME_COUCHE_LIAISONS = r"""  ;; --- Couche d'annotations : liaisons de tenue (Tie) ---
  ;; Finesse : 0.55 * line-thickness (nettement plus fin que le texte).
  (define lc-tie-thickness-factor 0.55)
  ;; Hauteur standard h des pattes verticales (slots 1 et 2).
  (define lc-tie-leg-height 0.72)
  ;; Facteur d'allongement des niveaux exterieurs (slots 3 bas et 4 haut) :
  ;; ecarte nettement les niveaux exterieurs des niveaux interieurs (ecart = h).
  (define lc-tie-outer-factor 2.0)
  ;; Petits retours verticaux de la barre d'accord entier tenu.
  (define lc-chord-tick-height 0.26)
  ;; Ecart vertical entre le texte des paroles et la pointe des pattes.
  (define lc-tie-text-gap 0.20)
  ;; Retrait horizontal avant une barre de mesure ou de reprise de fin.
  (define lc-tie-bar-gap 0.38)
  ;; Separation horizontale minimale entre fin et debut d'un meme cote sur le
  ;; meme symbole (evite tout chevauchement ou fusion visuelle de pattes).
  (define lc-tie-junction-gap 0.36)
  ;; Limites Y de reference autour de la ligne de base des paroles.
  (define lc-base-y-down -0.52)
  (define lc-base-y-up 1.72)

  ;; Mesure la largeur reelle (en staff-space) d'un markup interprete avec la
  ;; police et la taille effectives du grob LyricText.
  (define (lc-markup-width lyric-grob mkup)
    (if (or (not mkup) (and (string? mkup) (string-null? mkup)))
        0.0
        (let* ((stil (grob-interpret-markup lyric-grob mkup))
               (ext (if (ly:stencil? stil) (ly:stencil-extent stil X) '(0 . 0))))
          (if (interval-empty? ext)
              0.0
              (max 0.0 (interval-length ext))))))

  ;; Calcule la position X de depart (dans common-x) :
  ;; - mode 'chord  : centre de la boite du LyricText + intervalle complet.
  ;; - mode 'single / 'partial : centre exact du symbole cible mesure via
  ;;                  grob-interpret-markup sur prefixe et prefixe+cible.
  (define (lc-measure-start lyric-grob common-x mode prefix-mkup target-mkup)
    (let* ((ext (ly:grob-extent lyric-grob common-x X))
           (x0 (if (interval-empty? ext)
                   (ly:grob-relative-coordinate lyric-grob common-x X)
                   (car ext)))
           (x1 (if (interval-empty? ext) x0 (cdr ext)))
           (xc (* 0.5 (+ x0 x1))))
      (cond
       ((eq? mode 'chord)
        (values xc (cons x0 x1)))
       ((and (or (eq? mode 'partial) (eq? mode 'single))
             target-mkup
             (not (and (string? target-mkup) (string-null? target-mkup))))
        (let* ((w-before (lc-markup-width lyric-grob prefix-mkup))
               (w-incl (if (and (string? prefix-mkup) (string-null? prefix-mkup))
                           (lc-markup-width lyric-grob target-mkup)
                           (lc-markup-width
                            lyric-grob
                            (make-concat-markup (list prefix-mkup target-mkup)))))
               (raw-x (+ x0 (* 0.5 (+ w-before w-incl))))
               (clamped (max x0 (min x1 raw-x))))
          (values clamped #f)))
       (else
        (values xc #f)))))

  (define (lc-line thick x1 y1 x2 y2)
    (make-line-stencil thick x1 y1 x2 y2))

  (define (lc-combine-stencils stils)
    (let loop ((rest stils) (acc empty-stencil))
      (if (null? rest)
          acc
          (loop (cdr rest) (ly:stencil-add acc (car rest))))))

  ;; Stencil vectoriel pour un crochet de liaison de tenue (angles droits,
  ;; slots 1..4, accord entier ou partiel, sauts de ligne \break).
  (define (lc-tie-bracket-stencil grob)
    (let* ((details (ly:grob-property grob 'details '()))
           (slot (or (assq-ref details 'slot) 1))
           (mode (or (assq-ref details 'mode) 'single))
           (prefix-mkup (assq-ref details 'prefix))
           (target-mkup (assq-ref details 'target))
           (start-lyric (assq-ref details 'start-lyric))
           (end-lyric (assq-ref details 'end-lyric))
           (end-mus-col (assq-ref details 'end-mus-col))
           (end-is-bar (assq-ref details 'end-is-bar))
           (has-same-dir-stop (assq-ref details 'has-same-dir-stop))
           (same-dir-starts (or (assq-ref details 'same-dir-starts) '()))
           (cluster-box (assq-ref details 'cluster-lyrics))
           (covered (if (pair? cluster-box) (car cluster-box) '()))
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
                                       (not end-is-bar)
                                       (same-sys? end-lyric)
                                       end-lyric))
                 (valid-end-mus (and (not broken-right)
                                     (not end-at-line-break?)
                                     (not end-is-bar)
                                     (same-sys? end-mus-col)
                                     end-mus-col))
                 (dir (if (or (= slot 1) (= slot 3)) DOWN UP))
                 (outer? (or (= slot 3) (= slot 4)))
                 (layout (ly:grob-layout grob))
                 (line-thick (ly:output-def-lookup layout 'line-thickness 0.1))
                 (thick (* line-thick lc-tie-thickness-factor))
                 (leg-h (* lc-tie-leg-height (if outer? lc-tie-outer-factor 1.0)))
                 (x-refs (filter ly:grob?
                                 (list grob left-bound right-bound
                                       valid-start-lyric
                                       valid-end-lyric
                                       valid-end-mus)))
                 (common-x (ly:grob-common-refpoint-of-array
                            grob (ly:grob-list->grob-array x-refs) X))
                 (spanner-x (ly:grob-relative-coordinate grob common-x X))
                 (start-vals
                  (if broken-left
                      (let ((bext (ly:grob-extent left-bound common-x X)))
                        (list (+ (if (interval-empty? bext)
                                     (ly:grob-relative-coordinate left-bound common-x X)
                                     (cdr bext))
                                 0.35)
                              #f))
                      (if (ly:grob? valid-start-lyric)
                          (call-with-values
                              (lambda ()
                                (lc-measure-start valid-start-lyric common-x mode
                                                  prefix-mkup target-mkup))
                            list)
                          (list (ly:grob-relative-coordinate left-bound common-x X) #f))))
                 (x-start-raw (car start-vals))
                 (chord-ext-abs (cadr start-vals))
                 ;; Si une liaison du meme cote finit sur le meme symbole simple,
                 ;; decaler le depart d'un demi-ecart a droite pour une jonction nette.
                 (x-start-abs
                  (if (and (not broken-left)
                           has-same-dir-stop
                           (eq? mode 'single))
                      (+ x-start-raw (* 0.5 lc-tie-junction-gap))
                      x-start-raw))
                 (x-end-abs
                  (cond
                   (broken-right
                    (let ((bext (ly:grob-extent right-bound common-x X)))
                      (if (interval-empty? bext)
                          (ly:grob-relative-coordinate right-bound common-x X)
                          (car bext))))
                   ((or end-is-bar end-at-line-break?)
                    (let ((bext (ly:grob-extent right-bound common-x X)))
                      (- (if (interval-empty? bext)
                             (ly:grob-relative-coordinate right-bound common-x X)
                             (car bext))
                         lc-tie-bar-gap)))
                   ((ly:grob? valid-end-lyric)
                    (let* ((eext (ly:grob-extent valid-end-lyric common-x X))
                           (x-center
                            (if (interval-empty? eext)
                                (ly:grob-relative-coordinate valid-end-lyric common-x X)
                                (* 0.5 (+ (car eext) (cdr eext))))))
                      (if (null? same-dir-starts)
                          x-center
                          (let ((min-start-x
                                 (let loop ((st same-dir-starts) (acc #f))
                                   (if (null? st)
                                       acc
                                       (let* ((si (car st))
                                              (smode (list-ref si 0))
                                              (spref (list-ref si 1))
                                              (starg (list-ref si 2))
                                              (sv (call-with-values
                                                      (lambda ()
                                                        (lc-measure-start valid-end-lyric common-x
                                                                          smode spref starg))
                                                    list))
                                              (sx (cond
                                                   ((eq? smode 'chord)
                                                    (if (pair? (cadr sv))
                                                        (car (cadr sv))
                                                        (car sv)))
                                                   ((eq? smode 'single)
                                                    (+ (car sv) (* 0.5 lc-tie-junction-gap)))
                                                   (else (car sv)))))
                                         (loop (cdr st)
                                               (if acc (min acc sx) sx)))))))
                            (if min-start-x
                                (min x-center (- min-start-x lc-tie-junction-gap))
                                x-center)))))
                   ((ly:grob? valid-end-mus)
                    (ly:grob-relative-coordinate valid-end-mus common-x X))
                   (else
                    (ly:grob-relative-coordinate right-bound common-x X))))
                 (x-start (- x-start-abs spanner-x))
                 (x-end-raw (- x-end-abs spanner-x))
                 (min-end (if (and (not broken-left) (pair? chord-ext-abs))
                              (max (+ x-start 0.35) (- (cdr chord-ext-abs) spanner-x))
                              (+ x-start 0.35)))
                 (x-end (max min-end x-end-raw))
                 ;; Reference verticale Y partagee sur toute la composante connexe
                 ;; de liaisons chevauchantes : degage les exposants d'ornements
                 ;; tout en maintenant un ecart strict 2/3*h entre les etages.
                 (min-lyric-y
                  (let loop ((ls covered) (acc lc-base-y-down))
                    (if (null? ls)
                        acc
                        (let* ((lg (car ls))
                               (ye (if (ly:grob? lg) (ly:grob-extent lg lg Y) '(0 . 0))))
                          (loop (cdr ls)
                                (if (interval-empty? ye) acc (min acc (car ye))))))))
                 (max-lyric-y
                  (let loop ((ls covered) (acc lc-base-y-up))
                    (if (null? ls)
                        acc
                        (let* ((lg (car ls))
                               (ye (if (ly:grob? lg) (ly:grob-extent lg lg Y) '(0 . 0))))
                          (loop (cdr ls)
                                (if (interval-empty? ye) acc (max acc (cdr ye))))))))
                 (y-tip (if (= dir DOWN)
                            (- min-lyric-y lc-tie-text-gap)
                            (+ max-lyric-y lc-tie-text-gap)))
                 (y-bar (+ y-tip (* dir leg-h)))
                 (parts '()))
            ;; 1. Barre horizontale fine a retours verticaux pour accord entier tenu.
            (when (and (not broken-left) (pair? chord-ext-abs))
              (let* ((cx0 (- (car chord-ext-abs) spanner-x))
                     (cx1 (- (cdr chord-ext-abs) spanner-x))
                     (y-chord (+ y-tip (* dir lc-chord-tick-height))))
                (set! parts (cons (lc-line thick cx0 y-chord cx1 y-chord) parts))
                (set! parts (cons (lc-line thick cx0 y-chord cx0 y-tip) parts))
                (set! parts (cons (lc-line thick cx1 y-chord cx1 y-tip) parts))
                (set! parts (cons (lc-line thick x-start y-chord x-start y-bar) parts))))
            ;; 2. Patte verticale gauche d'une liaison simple ou partielle.
            (when (and (not broken-left) (not (pair? chord-ext-abs)))
              (set! parts (cons (lc-line thick x-start y-tip x-start y-bar) parts)))
            ;; 3. Trait horizontal principal.
            (set! parts (cons (lc-line thick x-start y-bar x-end y-bar) parts))
            ;; 4. Patte verticale droite (sauf si casse a droite par \break).
            (when (not broken-right)
              (set! parts (cons (lc-line thick x-end y-bar x-end y-tip) parts)))
            (lc-combine-stencils parts)))))

  (define (lc-make-ties-layer context)
    (let ((active-ties (make-hash-table))
          (new-ties '())
          (step-stops '())
          (cluster-box #f))
      (define (ensure-cluster!)
        (when (not cluster-box)
          (set! cluster-box (list '())))
        cluster-box)
      (define (cluster-add-lyric! lg)
        (when (and cluster-box (ly:grob? lg))
          (set-car! cluster-box (cons lg (car cluster-box)))))
      (define (finish-tie! trans id col mus-col lyric end-is-bar same-dir-starts)
        (let ((entry (hashv-ref active-ties id #f)))
          (when entry
            (let* ((sp (car entry))
                   (det (cdr entry)))
              (set! det (acons 'end-lyric lyric det))
              (set! det (acons 'end-mus-col mus-col det))
              (set! det (acons 'end-is-bar end-is-bar det))
              (set! det (acons 'same-dir-starts same-dir-starts det))
              (ly:grob-set-property! sp 'details det)
              (ly:spanner-set-bound! sp RIGHT col)
              (ly:engraver-announce-end-grob trans sp '())
              (hashv-remove! active-ties id)))))
      (list
       (cons 'on-event
             (lambda (trans ev)
               (case (car ev)
                 ((tie-stop)
                  (set! step-stops (cons (cdr ev) step-stops)))
                 ((tie-start)
                  (let* ((info (cdr ev))
                         (id (list-ref info 0))
                         (slot (list-ref info 1))
                         (mode (list-ref info 2))
                         (prefix (list-ref info 3))
                         (target (list-ref info 4))
                         (sp (ly:engraver-make-spanner trans 'HorizontalBracket '()))
                         (dir (if (or (= slot 1) (= slot 3)) DOWN UP))
                         (det (list (cons 'slot slot)
                                    (cons 'mode mode)
                                    (cons 'prefix prefix)
                                    (cons 'target target)
                                    (cons 'start-lyric #f)
                                    (cons 'cluster-lyrics #f))))
                    (ly:grob-set-property! sp 'outside-staff-priority #f)
                    (ly:grob-set-property! sp 'Y-offset 0)
                    (ly:grob-set-property! sp 'direction dir)
                    (ly:grob-set-property! sp 'bracket-flare '(0 . 0))
                    (ly:grob-set-property! sp 'thickness lc-tie-thickness-factor)
                    (ly:grob-set-property! sp 'stencil lc-tie-bracket-stencil)
                    (ly:grob-set-property! sp 'vertical-skylines
                                           grob::unpure-vertical-skylines-from-stencil)
                    (ly:grob-set-property! sp 'Y-extent ly:grob::stencil-height)
                    (ly:grob-set-property! sp 'details det)
                    (set! new-ties (cons (cons id (cons sp det)) new-ties)))))))
       (cons 'on-timestep
             (lambda (trans mus-col cmd-col step-lyric)
               ;; Recenser les directions (DOWN / UP) des liaisons qui s'achevent
               ;; et de celles qui demarrent sur cette meme colonne, afin d'eviter
               ;; tout chevauchement entre fin et debut d'un meme cote.
               (let ((starts-down '())
                     (starts-up '())
                     (has-stop-down #f)
                     (has-stop-up #f))
                 (for-each
                  (lambda (item)
                    (let* ((det (cdr (cdr item)))
                           (sl (or (assq-ref det 'slot) 1))
                           (info (list (or (assq-ref det 'mode) 'single)
                                       (assq-ref det 'prefix)
                                       (assq-ref det 'target))))
                      (if (or (= sl 1) (= sl 3))
                          (set! starts-down (cons info starts-down))
                          (set! starts-up (cons info starts-up)))))
                  new-ties)
                 ;; 1. Fermer les liaisons qui s'achevent a ce pas de temps.
                 ;; Borne RIGHT systematiquement sur cmd-col (NonMusicalPaperColumn,
                 ;; toujours breakable : evite tout debordement apres un saut de
                 ;; ligne sur barre de reprise et toute colonne finale non breakable).
                 (for-each
                  (lambda (stop-info)
                    (let* ((id (car stop-info))
                           (at-bar (cadr stop-info))
                           (entry (hashv-ref active-ties id #f))
                           (sl (if entry (or (assq-ref (cdr entry) 'slot) 1) 1))
                           (down? (or (= sl 1) (= sl 3)))
                           (same-starts (if at-bar
                                            '()
                                            (if down? starts-down starts-up)))
                           (col (if (ly:grob? cmd-col) cmd-col mus-col)))
                      (when (and entry (not at-bar))
                        (if down?
                            (set! has-stop-down #t)
                            (set! has-stop-up #t)))
                      (finish-tie! trans id col
                                   (if at-bar #f mus-col)
                                   (if at-bar #f step-lyric)
                                   at-bar
                                   same-starts)))
                  (reverse step-stops))
                 ;; 2. Reinitialiser le cluster vertical si plus aucune liaison active.
                 (when (= (hash-count (const #t) active-ties) 0)
                   (set! cluster-box #f))
                 (when (or (> (hash-count (const #t) active-ties) 0)
                           (not (null? new-ties)))
                   (ensure-cluster!)
                   (cluster-add-lyric! step-lyric))
                 ;; 3. Finaliser les nouvelles liaisons demarrees a ce pas de temps.
                 (for-each
                  (lambda (item)
                    (let* ((id (car item))
                           (entry (cdr item))
                           (sp (car entry))
                           (det (cdr entry))
                           (sl (or (assq-ref det 'slot) 1))
                           (same-stop (if (or (= sl 1) (= sl 3))
                                          has-stop-down
                                          has-stop-up)))
                      (set! det (acons 'start-lyric step-lyric
                                       (assq-remove! det 'start-lyric)))
                      (set! det (acons 'cluster-lyrics cluster-box
                                       (assq-remove! det 'cluster-lyrics)))
                      (set! det (acons 'has-same-dir-stop same-stop
                                       (assq-remove! det 'has-same-dir-stop)))
                      (set-cdr! entry det)
                      (ly:grob-set-property! sp 'details det)
                      (ly:spanner-set-bound! sp LEFT (if (ly:grob? mus-col) mus-col cmd-col))
                      (hashv-set! active-ties id entry)))
                  (reverse new-ties)))
               (set! new-ties '())
               (set! step-stops '())))
       (cons 'on-finalize
             (lambda (trans cmd-col)
               (when (ly:grob? cmd-col)
                 (let ((ids '()))
                   (hash-for-each (lambda (id _entry) (set! ids (cons id ids))) active-ties)
                   (for-each (lambda (id) (finish-tie! trans id cmd-col #f #f #t '())) ids))))))))

  (lc-register-annotation-layer! lc-make-ties-layer)

  (define lcTieStart
    (define-music-function (id slot mode prefix target)
      (integer? integer? symbol? markup? markup?)
      (lc-emit-annotation (list 'tie-start id slot mode prefix target))))

  (define lcTieStop
    (define-music-function (id at-bar)
      (integer? boolean?)
      (lc-emit-annotation (list 'tie-stop id at-bar))))"""


@dataclass(frozen=True)
class CoucheAnnotation:
    """Description déclarative d'une couche d'annotations visuelles sur ``Lyrics``."""

    nom: str
    detecteur: Callable[[str], bool]
    code_scheme: str


REGISTRE_COUCHES: dict[str, CoucheAnnotation] = {
    "liaisons": CoucheAnnotation(
        nom="liaisons",
        detecteur=lambda texte: "\\lcTieStart" in texte or "\\lcTieStop" in texte,
        code_scheme=_SCHEME_COUCHE_LIAISONS,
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
