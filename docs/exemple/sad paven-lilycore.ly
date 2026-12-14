\version "2.26.0"
% automatically converted by musicxml2ly from D:/User/a-sad-paven-for-these-distracted-tymes-mb-53-thomas-tomkins.mxl
\pointAndClickOff

%% additional definitions required by the score:
\language "italiano"

D = \tweak Stem.direction #DOWN \etc
U = \tweak Stem.direction #UP \etc


\header {
  title = "A Sad Pavan for These Distracted Times"
  copyright = "Set by Norbert Voßiek"
  composer = "Thomas Tomkins,  14/02/1649"
  "id: software" = "MuseScore 4.0.2"
  "id: encoding-date" = "2023-07-06"
}
\layout {
  \context {
    \Staff
    printKeyCancellation = ##f
  }
  \context {
    \Score
    doubleRepeatBarType = ":|.|:"
    autoBeaming = ##f
  }
}
PartPOneVoiceOne = {
  \repeat volta 2 {
    \clef "treble" \time 8/4 \key fa \major \tweak direction #UP \tempo \markup
    \normal-text \concat {
      \normal-text \smaller {
        \fontsize #-2 \rhythm { 4 }
        \char ##x2009 = \char ##x2009 60
      }
    } \oneVoice r2 \D do''2 \D si'2
    \voiceOne \U do''4 \U re''4 ~ | % 1
    \U re''8 [ \U do''8 ] \U do''4 ~ \U do''4 \U sib'4 \U la'2 \U si'2 \break | % 2
    \U re'4 \U mib'2 \U re'4. ^\prall \oneVoice \U mi'8 ^\mordent \U fad'4
    \voiceOne \U re''2 | % 3
    \U dod''4 \U re''2 \U mi''4. \U re''8 \U re''2 \U dod''4 \break | % 4
    \U re''8 [ \U la'8 ] \U sib'2 \U la'4 \U sib'4 \U do''4. \U sib'8 \U sib'4 ~
    | % 5
    \U sib'4 \U la'4 \U sib'4 \U sol'4 ~ r4 r8 \U re''4 \U mi''16 [ \U fa''16 ]
    \U mib''4 \break | % 6
    \U re''2 \U re''4. \U do''8 ^\mordent si'1
  }
  \repeat volta 2 {
    | % 7
    r4 \U sol'2 ^\prall \U la'4 ^\prall \U sib'2. \U do''4 ^\prall \break | % 8
    \U re''2. \U do''4 ^\prall \U sib'4 \U la'4. \U sol'8 [ \oneVoice \U fad'8
    ^\prall \U mi'8 ] | % 9

    \barNumberCheck #10
    \voiceOne \U fad'4 ^\prall \U fa''2 \U mi''4 \oneVoice \D re''2. \D do''4
    ^\prall \break | % 10
    \D sib'2. \U la'4 ^\prall \voiceOne \U sol''2. \U fa''4 ^\prall | % 11
    \U mib''4 \U re''4 \U do''4 \U mib''4 \U re''2 r2 \pageBreak | % 12
    \oneVoice \D do''8. [ \D re''16 ] \D sib'4 \U la'4 \U sol'4 \U la'4
    \voiceOne \U sib'4 \U do''8. [ \U re''16 ] \U sib'4 | % 13
    \U re''8. [ \U mi''16 ] \U dod''4 \oneVoice <fad' la' re''>1.
  }
  \break \repeat volta 2 {
    | % 14
    \voiceOne \U sib'2 ^\mordent \U do''2 ^\mordent \U re''4. \U do''8 [ \U sib'8
    \U la'8 ] \U sol'4 | % 15
    \U do''4 \U mib''4 \U re''2 \U do''4. \U sib'!16 [ \U la'16 \U sol'8 \U fa'8
    ] \U do''4 ~ \break | % 16
    \U do''4 \U re''2 ^\prall \U mi''4. ^\prall \oneVoice \U re''8 [ \U do''8
    ^\prall \U sib'8 \U la'8 \U si'16 \U do''16 ] \voiceOne \U re''4 ~ | % 17
    \oneVoice \U re''8 [ \U dod''16 \U si'16 ] \D dod''4 \voiceOne \U fa''2 \U
    sol''2 \U la''8. [ \U sol''16 \U fa''8 \U mi''8 ] \break | % 18
    \U re''8 [ \U mi''16 \U fa''16 ] \U sol''2 \U fad''8 ^\prall [ \U mi''8 \U
    fad''8 ] \U sol''4 \U fad''8 [ \U sol''8. \U fa''16 \U mi''8. \U re''16 ] | % 19

    \barNumberCheck #20
    \U do''8. [ \U sib'16 \U la'8. \U sol'16 \U fa'8. \U mib'16 ] \U sib'4 \U
    do''2 \U re''2 \break | % 20
    \U re''2 \U mib''2 \U fa''4. \U mib''8 \U re''4. \U do''16 [ \U sib'16 ] | % 21
    \U la'2 \U si'4 \U do''4 \U re''2 \U mib''4. \U re''8 \break | % 22
    \U do''8 [ \U re''8 ] \U mib''4 \U re''2 re''1
  }
}

PartPOneVoiceTwo = {
  \repeat volta 2 {
    \clef "treble" \time 8/4 \key fa \major s1. \D sol'2 | % 1
    \D fad'8 [ \D sol'8 ] \D la'4 ~ ^\mordent \D la'8 [ \D sol'8 ] \D sol'2 \D
    fad'4 \D <re' sol'>4. \D fa'16 [ \D mi'16 ] \break | % 2
    r1 s2 \D sol'2 | % 3
    \D la'2 \D sol'2. \D fa'4 \D mi'4. \D sol'8 ^\prall \break | % 4
    \D fad'4 r8 \D fa'8 \D sol'4 \D fa'2 \D sol'4 \D fa'2 | % 5
    \D fa'4. \D mib'8 \D re'2 \D sol'4 \D fad'4 \D sol'4 \D la'4 ~ \break | % 6
    \D la'8 [ \D sol'8 ] \D sol'2 \D fad'4 <re' sol'>1
  }
  \repeat volta 2 {
    | % 7
    \D mib'2 r8 \D mib'8 \D fa'4 \D sol'2 \D fa'2 ~ \break | % 8
    \D fa'2 \D re'2. \D do'4. r8 s4 | % 9

    \barNumberCheck #10
    r4 r4 \D fa'!2 s1 \break s1 \D sol'2 \D do''2 ~ | % 11
    \D do''4 \D sib'4 \D la'4 ^\prall \D sol'4 \D fad'4 \D sol'4 \D la'4 \D sib'4
    \pageBreak s4*5 \D sol'4 \D la'4 \D sol'4 | % 13
    \D fa'?4 \D mi'4 s1.
  }
  \break \repeat volta 2 {
    | % 14
    sol'4\rest \D sol'2 \D la'2 \D sib'8 [ \D la'8 ] sol'4\rest \D sol'4 ~ | % 15
    \D sol'4. \D do''8 [ \D do''8 \D si'16 \D la'16 ] \D si'4 ^\mordent \D sol'4
    r2 \D sol'4 \break | % 16
    \D la'2 \D sib'2 s1. \D re''8. [ \D dod''16 \D si'8 \D la'8 \D sol'8 ] \D
    fa'4 \D mi'8 ^\mordent r8 \D do''8 [ \D re''8. \D do''16 ] \break | % 18
    \D sib'8. [ \D la'16 ] \D sol'4 \D la'2 \D la'4 \D si'2 ^\mordent \D do''8.
    [ \D sib'16 ] | % 19

    \barNumberCheck #20
    \D la'8. [ \D sol'16 ] \D fa'4 r4 \D re'4 \D do'4 \D fa'4 r4 \D fa'4 ~
    ^\mordent \break | % 20
    \D fa'4 \D sol'2 ^\mordent \D la'8 ^\mordent [ \D sib'16 \D do''16 ] \D sib'4
    \D la'4. \D sol'8 \D sol'4 ~ | % 21
    \D sol'8 [ \D fad'16 \D sol'16 ] \D fad'4 ^\mordent \D re'4 \D mib'4 \D fa'4
    \D sol'4. \D fa'8 \D mib'4 \break | % 22
    \D sol'2 \D sol'4 \D re'4 <re' sol'>1
  }
}

PartPOneVoiceThree = {
  \repeat volta 2 {
    \clef "treble" \time 8/4 \key fa \major s1*4 \break s1*4 \break s1*4 \break
    s1*2
  }
  \repeat volta 2 {
    s1*2 \break s1*4 \break s1*4 \pageBreak s1*4
  }
  \break \repeat volta 2 {
    s1*4 \break s1*4 \break s1*4 \break s2*5 \U sol'2 s1 \break s1*2
  }
}

PartPOneVoiceFive = {
  \repeat volta 2 {
    \clef "bass" \time 8/4 \key fa \major <mib sol>1 \U sol2 \U mib4 \U re4 ~ | % 1
    \U re4 \U mi4 \U fad4 ^\prall \U sol4 \U <la re'>2 \U sol2 \break | % 2
    \U sib2 \U la2 \U si4 \U do'4 \U sib2 | % 3
    \U la2 \U si2 \U dod'4 \U re'4 \U la2 \break | % 4
    \U la4 \U re'4 \U do'4. \U do'8 \U re'4 \U mib'2 \U <sib re'>4 | % 5
    \U do'2 r4 \U sib2 \U la4 \U si4 \U do'4 ~ \break | % 6
    \U do'4 \U sib4 r4 \U re'4 sol1
  }
  \repeat volta 2 {
    | % 7
    \U sib2 \U sol2. \U la4 ^\prall \U sib2 ~ \break | % 8
    \U sib4 \U do'4 ^\prall \U re2 \U re8 [ \U mi8 \U fa8 \U mi8 ] \U re4 \U sib4
    | % 9

    \barNumberCheck #10
    \U la2 \U do2 r8 \U fa'8 \U mi'4 ^\prall \U re'2 ~ \break | % 10
    \U re'4 \U do'4 ^\prall \U sib2. \U la4 \U sol2 | % 11
    \U do'2. \U sib4 r8 \U do'8 \U <sol sib>4 \U <fad la>4 \U sol4 \pageBreak | % 12
    \U <fad la>4 \U <sol sib>4 \U do'8. [ \U re'16 ] \U <sol sib>4 \U do'8. [ \U
    re'16 ] \U sib4 ^\prall \U fad4 \U sol4 | % 13
    \U la2 <la re'>1.
  }
  \break \repeat volta 2 {
    | % 14
    \oneVoice r4 \U mib'2 \U fa'2 \U sol'4. \U fa'8 [ \U mib'8 \U re'8 ] | % 15
    \U mib'8 [ \U re'8 ] \U do'4 \U fa'4 \U sol'4 \U mi'8 [ \U do'8 ] \voiceOne
    \U fa'2 \U mi'4 ^\prall \break | % 16
    \clef "bass" \U fa'4. \U mi'8 [ \U re'8 \U mi'16 \U fa'16 ] \U sol'4 \U fa'4
    \U mi'4. \U re'8 \change Staff="1" \D fa'4 \change Staff="2" | % 17
    \U mi'2 ^\prall \U re'8 [ \U la8 \U re'8. \U do'16 \U re'8 \U do'8 \U <sib
    re'>8 \U do'8 \U fa'8. \U mi'16 ] \U re'4 ~ \break | % 18
    \U re'8 [ \U do'8 ] \U re'4 \U mi'4 \U re'4. \U do'8 [ \U si8 \U la8 ] \U
    sol4 \U do'4 ~ | % 19

    \barNumberCheck #20
    \U do'8 [ \U la16 \U sib16 ] \U do'4. \U sib8 r8 \U sib4 \U la16 [ \U sol16
    ] \U la4 \U sib2 \break | % 20
    \U sib4. \U la8 ^\mordent [ \U sol8 \U la16 \U sib16 ] \U do'4 \U fa8 \U re'4
    \U do'8 \U sib4. ^\prall \U la16 [ \U sol16 ] | % 21
    \U re'4 \U sol2 r4 \U sol2 \U do'4. \U si8 \break | % 22
    \U do'2. \U si8 ^\prall [ \U la8 ] <sol si>1
  }
}

PartPOneVoiceSix = {
  \repeat volta 2 {
    \clef "bass" \time 8/4 \key fa \major do1 \D <sol, re>2 \D do4 \D si,4 ~ | % 1
    \D si,4 \D do4 re1 \D <sol, re>2 \break | % 2
    \D sol2 \D fad?2 \D sol4 \D la4. \D sol8 \D sol4 ~ | % 3
    \D sol4 \D fad4 \D sol4. \D mi8 \D la2 \D <la, mi>2 \break | % 4
    \D re4. \D re8 \D mib4 \D fa4. \D mib8 \D <mib sol>4 \D fa2 ~ | % 5
    \D fa2 \D sib,4. \D do8 \D re2. \D do4 \break | % 6
    \D re2 \D <re la>2 <sol, re>1
  }
  \repeat volta 2 {
    | % 7
    mib1 \D mib2 \D re2 \break | % 8
    \D sib,2 \D fad,2 \D sol,4 \D la,4 \D sib,4. \D do8 | % 9

    \barNumberCheck #10
    \D re4. \D do16 ^\prall [ \D sib,16 ] \D la,2 \D sib2. \D la4 \break | % 10
    \D sol2. \D fa4 \D mib2. \D re4 | % 11
    do1 \D re2 \D re4 \D mi4 \pageBreak | % 12
    re1 \D re2 \D re2 ~ | % 13
    \D re4 \D la,4 re1.
  }
  \break \repeat volta 2 {
    s4*13 r4 \D do'2 \break | % 16
    \clef "bass" \D fa2 \D sol2 \D la4. \D sol8 [ \D fa8. \D mi16 ] \oneVoice \D
    re4 | % 17
    \voiceTwo \D la2 \D re2 \D sib8 [ \D la8 \D sol8 \D do'8 ] \D fa2 \break | % 18
    \D sol4 \D sib4 \D do'4 \D re'4 \D re2 \D mi2 | % 19

    \barNumberCheck #20
    \D fa4. \D mib8 [ \D re8. \D do16 ] \D sib,4 \D fa2 \D <sib, fa>2 \break | % 20
    \D sib,2 \D do2 \D re2 \D re2 ~ | % 21
    \D re4 \D re4 \D sol,4 \D do2 \D si,4 \D do4. \D re8 \break | % 22
    \D mib4 \D do4 \D sol2 <sol, re>1
  }
}

PartPOneVoiceSeven = {
  \repeat volta 2 {
    \clef "bass" \time 8/4 \key fa \major s1*4 \break s1*4 \break s1. \U la4
    s4*9 \break s1*2
  }
  \repeat volta 2 {
    s1*2 \break s1*4 \break s1*4 \pageBreak s2 \D fad4 s4 \D <fad la>4 \D sol4
    s2*5
  }
  \break \repeat volta 2 {
    s1*4 \break | % 16
    \clef "bass" s1*4 \break s1*4 \break s1*4 \break s1*2
  }
}


% The score definition
% === LILYCORE_ANNOTATIONS_DEBUT ===
#(begin
  ;; Bus d'annotations extensible par contexte Lyrics (table a cles faibles :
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
          (append lc-annotation-layer-factories (list factory))))

  ;; --- Couche d'annotations : liaisons de tenue (Tie) ---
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
      (lc-emit-annotation (list 'tie-stop id at-bar))))

  ;; Engraver Scheme extensible installe dans le contexte Lyrics.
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
           layers)))))))

\layout {
  \context {
    \Lyrics
    \consists #lc-lyric-annotations-engraver
  }
}
% === LILYCORE_ANNOTATIONS_FIN ===

% Généré automatiquement par lilypond/generer_paroles.py.
% Ne pas éditer à la main : modifier regles.txt puis relancer le script.
parolesAuto = \lyricmode {
  "(a❟.)"2 "s"2 "(qu.⥤)"2 "(a❟zs)"4 \lcTieStart #1 #1 #'partial "(" "⥢" \lcTieStart #2 #2 #'partial "(⥢" "u" \lcTieStart #3 #3 #'partial "(⥢u" "n" "(⥢un)"4 |
  "6"8 \lcTieStop #3 ##f "(zs)"8 \lcTieStop #1 ##f \lcTieStop #2 ##f \lcTieStart #4 #1 #'partial "(ao" "⥎" \lcTieStart #5 #2 #'partial "(ao⥎" "s" "(ao⥎s)"4 \markup \concat { "(" "u" "." \lower #0.4 \fontsize #-3 "⥣.⥣" ")" }8 \lcTieStop #4 ##f "z"8 \lcTieStop #5 ##f "(.zt)"4 "(éd⥎)"4 "6"4 "(qu.dz⥤)"4. "c"16 "h"16 |
  "(.bd)"4 "❜"4 "(⥣é)"4 \markup \concat { "❜" \lower #0.4 \fontsize #-3 "d❜d" }4 "(.4)"8 "h"8 "(éà6)"4 "(bzn)"8 "."8 \lcTieStart #6 #1 #'single "" "." "."4 |
  "(é⥎g)"4 \lcTieStop #6 ##f "(⥣n)"4 "(.4z)"4 "r"8 "o"8 "(é↹)"8 "n"8 "(dcn)"4 "(eoéh)"4 "g"8 \markup \concat { "⥎" \lower #0.4 \fontsize #-3 "z⥎z" }8 |
  "(ué6n)"8 "⥎"8 "(dt)"8 "(uc)"8 "(❟àz)"4 "(⥘c⥎)"8 "à"8 "(dt)"8 "❟"8 "(❟.❜zs)"4 \lcTieStart #7 #1 #'partial "(" "⥘" "(⥘éc)"8 "t"8 \lcTieStart #8 #2 #'partial "(bd" "t" "(bdt)"4 |
  "(àc)"4 \lcTieStop #8 ##f "⥎"8 "❜"8 \lcTieStop #7 ##f "(idt)"4 "(bz)"8 "a"8 "(uz)"4 "(é6)"8 "n"8 "(4z)"8 "r"16 "⥕"16 \lcTieStart #9 #1 #'partial "(a" "à" \lcTieStart #10 #2 #'partial "(aà" "⥎" "(aà⥎f)"4 |
  "(un)"8 \lcTieStop #10 ##f "z"8 \lcTieStop #9 ##f "(bz)"4 "(uén)"4 "(d6)"8 "s"8 "(qu.dz⥤)"1 |
  "(❟b❜)"4 \markup \concat { "⥎" \lower #0.4 \fontsize #-3 "z⥎z" }4 "."8 "❜"8 \markup \concat { "(" "c" "t" \lower #0.4 \fontsize #-3 "⥎t⥎" ")" }4 "(❟zt)"4 \markup \concat { "b" \lower #0.4 \fontsize #-3 "ébé" }4 \lcTieStart #11 #1 #'partial "(u" "b" \lcTieStart #12 #2 #'partial "(ub" "c" "(ubc)"4 \markup \concat { "n" \lower #0.4 \fontsize #-3 "sns" }4 |
  "(in)"4 \lcTieStop #11 ##f \markup \concat { "d" \lower #0.4 \fontsize #-3 "àdà" }4 \lcTieStop #12 ##f "(3ud)"4 \markup \concat { "n" \lower #0.4 \fontsize #-3 "sns" }4 "(qut)"8 "o"8 "(e⥘⥓⥎)"8 "o"8 "(iu)"8 "z"8 \markup \concat { "(" "b" "z" \lower #0.4 \fontsize #-3 "6z6" ")" }8 "(ah)"8 |
  \markup \concat { "(" "u" "é" "z" \lower #0.4 \fontsize #-3 "6z6" ")" }4 "⥕"8 \markup \concat { "u" \lower #0.4 \fontsize #-3 "aua" }16 "i"16 "(eac)"4 "r"4 "(bn)"8 "c"8 \markup \concat { "c" \lower #0.4 \fontsize #-3 "hch" }4 \lcTieStart #13 #1 #'single "" "d" "d"4 \markup \concat { "(" "é" "n" \lower #0.4 \fontsize #-3 "sns" ")" }4 |
  "(.t)"4 \lcTieStop #13 ##f \markup \concat { "d" \lower #0.4 \fontsize #-3 "àdà" }4 "b"4 \markup \concat { "(" "⥘" "t" \lower #0.4 \fontsize #-3 "⥎t⥎" ")" }4 "(❟zv)"4 "é"4 \lcTieStart #14 #1 #'partial "(." "s" "(.s)"4 \markup \concat { "(" "u" "v" \lower #0.4 \fontsize #-3 "⥕v⥕" ")" }4 |
  "(aàf)"4 \lcTieStop #14 ##f "(tn)"4 \markup \concat { "(" "t" \lower #0.4 \fontsize #-3 "⥎t⥎" "s" ")" }4 "(bzf)"4 "(u6n)"8 "à"8 "(.bz)"4 "(u⥣é⥎)"4 "(o.t)"4 |
  "(u⥣és)"8. "n"16 "(.bt)"4 "(⥣à⥎)"8. "d"16 "(.bz)"4 "(u⥣éà⥎)"8. "d"16 \markup \concat { "(" "." "à" \lower #0.4 \fontsize #-3 "bàb" "z" "t" ")" }4 \lcTieStart #15 #1 #'partial "(" "u" "(u⥣⥎s)"8. "n"16 "(.zt)"4 |
  "(écn)"8. "r"16 \lcTieStop #15 ##f "(ehg)"4 "(uéd6⥎n)"1. |
  "t"4 "(❜z)"4 "s"4 "(c⥎)"4 "n"4 "(zt)"8 "(⥎s)"8 "t"8 "(c⥎)"8 \lcTieStart #16 #1 #'partial "(❜" "z" "(❜z)"8 "d"8 |
  "(❜s)"8 "d"8 "(àf)"8 \lcTieStop #16 ##f "s"8 "(csn)"8 "⥤"16 "⥎"16 "(z⥤)"4 "(hzs)"8 "à"8 "c"8 "t"16 "⥎"16 "(àz)"8 "c"8 \lcTieStart #17 #1 #'partial \markup \concat { "(" "c" \lower #0.4 \fontsize #-3 "hch" "z" } "s" \markup \concat { "(" "c" \lower #0.4 \fontsize #-3 "hch" "z" "s" ")" }4 |
  "(⥘c⥎)"4 \lcTieStop #17 ##f \markup \concat { "r" \lower #0.4 \fontsize #-3 "nrn" }8 "h"8 "(.dt)"8 "h"16 "c"16 \markup \concat { "(" "z" "⥕" \lower #0.4 \fontsize #-3 "r⥕r" ")" }4 "(éc)"8 "n"8 \markup \concat { "(" "h" "n" \lower #0.4 \fontsize #-3 "sns" ")" }8 "(.t)"8 "(⥘⥎)"8 "(d⥤)"16 "(os)"16 \lcTieStart #18 #1 #'partial "(uc" "n" "(ucn)"4 |
  \markup \concat { "(" "é" "c" \lower #0.4 \fontsize #-3 "hch" ")" }8 \lcTieStop #18 ##f "g"16 "⥤"16 "g"4 "(udn⥕)"8 "é"16 "g"16 "(d⥤)"8 "⥎"16 "à"16 "(bdzv)"8 "(éàc)"8 "(.bd)"8 "(àh)"8 "(⥘cl)"8 "s"16 "(hv)"16 \lcTieStart #19 #1 #'partial "(" "d" "(dn⥕)"8 "r"16 "s"16 |
  "(.tn)"8 \lcTieStop #19 ##f "(àr)"16 "(⥎⥕)"16 "(bdzv)"4 "(àh⥎)"4 \markup \concat { "(" "d" "v" \lower #0.4 \fontsize #-3 "⥥v⥥" ")" }8 "r"8 "(u⥎⥥)"8 "(àv)"8 "(4⥤)"8 "(é⥥)"8 "(o.v)"8. "⥕"16 \lcTieStart #20 #1 #'partial "(" "à" "(àsr)"8. "(tn)"16 |
  "(⥘⥎s)"8 \lcTieStop #20 ##f "é"16 "(bzt)"16 "(àc⥎)"8 "❟"16 "z"16 "(uc)"8 "b"16 "(a❜)"16 "(idt)"8 "b"8 "(⥘⥓s)"8 "é"16 "."16 "(éc)"4 "(i⥘bn)"4 \lcTieStart #21 #1 #'single "" "c" "c"4 |
  "(ibn)"4 \lcTieStop #21 ##f "z"8 "é"8 "(a.f)"8 "é"16 "b"16 "(à⥎)"8 "t"16 "s"16 "(u⥘t⥕)"8 "d"8 "⥎"8 "(àf)"8 \lcTieStart #22 #1 #'partial "(" "u" \markup \concat { "(" "u" "à" \lower #0.4 \fontsize #-3 "bàb" "n" ")" }8 "z"8 \lcTieStart #23 #2 #'single "" "z" "z"8 "(és)"16 "(.t)"16 |
  "(d⥎)"8 \lcTieStop #23 ##f "6"16 "z"16 \lcTieStop #22 ##f "(u.6)"4 "(qdz⥤)"4 "(a❜s)"4 "(.cn)"4 "(⥢z)"4 "(aàf)"8 "c"8 "❜"8 "(u4n)"8 |
  "(❟àzs)"8 "n"8 "(af)"4 "(.zn)"4 \markup \concat { "(" "à" \lower #0.4 \fontsize #-3 "4à4" "d" ")" }8 "é"8 "(qu.4dzn)"1 |
}

\score {
  <<
    \new PianoStaff <<
      \set PianoStaff.instrumentName = "Cembalo"
      \set PianoStaff.shortInstrumentName = "Cbl."
      \context Staff = "1" <<
        \mergeDifferentlyDottedOn
        \mergeDifferentlyHeadedOn
        \context Voice = "PartPOneVoiceOne" {
          \voiceOne \PartPOneVoiceOne
        }
        \context Voice = "PartPOneVoiceTwo" {
          \voiceTwo \PartPOneVoiceTwo
        }
        \context Voice = "PartPOneVoiceThree" {
          \voiceThree \PartPOneVoiceThree
        }
      >>
      \new Lyrics { \parolesAuto }
      \context Staff = "2" <<
        \override Staff.BarLine.allow-span-bar = ##f
        \mergeDifferentlyDottedOn
        \mergeDifferentlyHeadedOn
        \context Voice = "PartPOneVoiceFive" {
          \voiceOne \PartPOneVoiceFive
        }
        \context Voice = "PartPOneVoiceSix" {
          \voiceTwo \PartPOneVoiceSix
        }
        \context Voice = "PartPOneVoiceSeven" {
          \voiceThree \PartPOneVoiceSeven
        }
      >>
    >>
  >>
  \layout {}
  % To create MIDI output, uncomment the following line:
  % \midi { \tempo 4 = 60 }
}

