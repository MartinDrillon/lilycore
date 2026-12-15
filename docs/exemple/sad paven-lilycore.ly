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

  ;; --- Couche d'annotations : indications rythmiques (mini piano-roll) ---
  ;; Pas vertical entre pistes (staff-spaces), partage Python/Scheme.
  (define lc-rhythm-dy 2.4)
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
      (lc-emit-annotation (list 'bar-stop id at-bar))))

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
  \lcBarStart #1 #0 "a" "a" \lcBarStart #2 #1 "❟" "❟" \lcBarStart #3 #2 "." "." \markup \overlay { "a" \raise #2.4 "❟" \raise #4.8 "." }2 \markup \overlay { \raise #7.2 "s" }2 \lcBarStop #1 ##f \lcBarStop #2 ##f \lcBarStop #3 ##f \markup \overlay { "q" \raise #2.4 "u" \raise #4.8 "." \raise #7.2 "⥤" }2 \lcBarStart #4 #2 "z" "z" \markup \overlay { "a" \raise #2.4 "❟" \raise #4.8 "z" \raise #7.2 "s" }4 \lcBarStart #5 #0 "⥢" "⥢" \lcBarStart #6 #1 "u" "u" \lcBarStart #7 #3 "n" "n" \markup \overlay { "⥢" \raise #2.4 "u" \raise #7.2 "n" }4 |
  \lcBarStop #4 ##f \markup \overlay { \raise #4.8 "6" }8 \lcBarStop #7 ##f \markup \overlay { \raise #4.8 "z" \raise #7.2 "s" }8 \lcBarStop #5 ##f \lcBarStop #6 ##f \lcBarStart #8 #2 "⥎" "⥎" \lcBarStart #9 #3 "s" "s" \markup \overlay { "a" \raise #2.4 "o" \raise #4.8 "⥎" \raise #7.2 "s" }4 \lcBarStart #10 #0 "u" "u" \lcBarStart #11 #1 \markup \concat { "." \lower #0.4 \fontsize #-3 "⥣.⥣" } "." \markup \overlay { "u" \raise #2.4 \concat { "." \lower #0.4 \fontsize #-3 "⥣.⥣" } }8 \lcBarStop #8 ##f \markup \overlay { \raise #4.8 "z" }8 \lcBarStop #9 ##f \lcBarStop #11 ##f \lcBarStart #12 #3 "z" "z" \markup \overlay { \raise #2.4 "." \raise #7.2 "z" \raise #9.6 "t" }4 \lcBarStart #13 #1 "é" "é" \lcBarStart #14 #2 "d" "d" \lcBarStart #15 #4 "⥎" "⥎" \markup \overlay { \raise #2.4 "é" \raise #4.8 "d" \raise #9.6 "⥎" }4 \lcBarStop #12 ##f \markup \overlay { \raise #7.2 "6" }4 \lcBarStop #10 ##f \lcBarStop #13 ##f \lcBarStop #14 ##f \lcBarStop #15 ##f \lcBarStart #16 #0 "q" "q" \lcBarStart #17 #1 "u" "u" \lcBarStart #18 #2 "." "." \lcBarStart #19 #5 "⥤" "⥤" \markup \overlay { "q" \raise #2.4 "u" \raise #4.8 "." \raise #7.2 "d" \raise #9.6 "z" \raise #12 "⥤" }4. \markup \overlay { \raise #7.2 "c" }16 \markup \overlay { \raise #7.2 "h" }16 |
  \lcBarStop #16 ##f \lcBarStop #17 ##f \lcBarStop #18 ##f \lcBarStop #19 ##f \lcBarStart #20 #0 "." "." \lcBarStart #21 #1 "b" "b" \markup \overlay { "." \raise #2.4 "b" \raise #4.8 "d" }4 \lcBarStart #22 #2 "❜" "❜" \markup \overlay { \raise #4.8 "❜" }4 \lcBarStop #20 ##f \lcBarStop #21 ##f \lcBarStart #23 #0 "⥣" "⥣" \lcBarStart #24 #1 "é" "é" \markup \overlay { "⥣" \raise #2.4 "é" }4 \lcBarStop #22 ##f \lcBarStart #25 #2 \markup \concat { "❜" \lower #0.4 \fontsize #-3 "d❜d" } "❜" \markup \overlay { \raise #4.8 \concat { "❜" \lower #0.4 \fontsize #-3 "d❜d" } }4 \lcBarStop #23 ##f \lcBarStop #24 ##f \lcBarStart #26 #0 "." "." \lcBarStart #27 #1 "4" "4" \markup \overlay { "." \raise #2.4 "4" }8 \lcBarStop #25 ##f \markup \overlay { \raise #4.8 "h" }8 \lcBarStop #26 ##f \lcBarStop #27 ##f \lcBarStart #28 #0 "é" "é" \markup \overlay { "é" \raise #2.4 "à" \raise #4.8 "6" }4 \lcBarStart #29 #1 "b" "b" \lcBarStart #30 #2 "z" "z" \lcBarStart #31 #3 "n" "n" \markup \overlay { \raise #2.4 "b" \raise #4.8 "z" \raise #7.2 "n" }8 \lcBarStop #28 ##f "."8 \lcBarStart #32 #0 "." "." "."4 |
  \lcBarStop #29 ##f \lcBarStop #30 ##f \lcBarStop #31 ##f \lcBarStart #33 #1 "é" "é" \lcBarStart #34 #2 "⥎" "⥎" \markup \overlay { \raise #2.4 "é" \raise #4.8 "⥎" \raise #7.2 "g" }4 \lcBarStop #32 ##f \lcBarStart #35 #3 "n" "n" \markup \overlay { "⥣" \raise #7.2 "n" }4 \lcBarStop #33 ##f \lcBarStop #34 ##f \lcBarStart #36 #0 "." "." \lcBarStart #37 #1 "4" "4" \lcBarStart #38 #2 "z" "z" \markup \overlay { "." \raise #2.4 "4" \raise #4.8 "z" }4 \lcBarStop #35 ##f \lcBarStart #39 #3 "r" "r" \markup \overlay { \raise #7.2 "r" }8 \lcBarStop #36 ##f "o"8 \lcBarStop #37 ##f \lcBarStart #40 #0 "é" "é" \lcBarStart #41 #1 "↹" "↹" \markup \overlay { "é" \raise #2.4 "↹" }8 \lcBarStop #39 ##f \markup \overlay { \raise #7.2 "n" }8 \lcBarStop #38 ##f \lcBarStop #41 ##f \lcBarStart #42 #4 "n" "n" \markup \overlay { \raise #2.4 "d" \raise #4.8 "c" \raise #9.6 "n" }4 \lcBarStop #40 ##f \lcBarStart #43 #0 "e" "e" \lcBarStart #44 #1 "o" "o" \lcBarStart #45 #2 "é" "é" \lcBarStart #46 #3 "h" "h" \markup \overlay { "e" \raise #2.4 "o" \raise #4.8 "é" \raise #7.2 "h" }4 \lcBarStop #42 ##f \lcBarStart #47 #4 "g" "g" \markup \overlay { \raise #9.6 "g" }8 \lcBarStop #46 ##f \markup \overlay { \raise #7.2 \concat { "⥎" \lower #0.4 \fontsize #-3 "z⥎z" } }8 |
  \lcBarStop #43 ##f \lcBarStop #44 ##f \lcBarStop #45 ##f \lcBarStop #47 ##f \lcBarStart #48 #0 "u" "u" \lcBarStart #49 #1 "é" "é" \lcBarStart #50 #2 "6" "6" \markup \overlay { "u" \raise #2.4 "é" \raise #4.8 "6" \raise #7.2 "n" }8 \markup \overlay { \raise #7.2 "⥎" }8 \lcBarStop #49 ##f \lcBarStop #50 ##f \lcBarStart #51 #1 "d" "d" \lcBarStart #52 #3 "t" "t" \markup \overlay { \raise #2.4 "d" \raise #7.2 "t" }8 \lcBarStop #48 ##f \markup \overlay { "u" \raise #4.8 "c" }8 \lcBarStop #51 ##f \lcBarStart #53 #1 "à" "à" \markup \overlay { "❟" \raise #2.4 "à" \raise #4.8 "z" }4 \lcBarStop #52 ##f \lcBarStart #54 #0 "⥘" "⥘" \lcBarStart #55 #2 "c" "c" \lcBarStart #56 #3 "⥎" "⥎" \markup \overlay { "⥘" \raise #4.8 "c" \raise #7.2 "⥎" }8 \lcBarStop #53 ##f \markup \overlay { \raise #2.4 "à" }8 \lcBarStop #56 ##f \lcBarStart #57 #1 "d" "d" \lcBarStart #58 #3 "t" "t" \markup \overlay { \raise #2.4 "d" \raise #7.2 "t" }8 \lcBarStop #54 ##f "❟"8 \lcBarStop #55 ##f \lcBarStop #57 ##f \lcBarStop #58 ##f \lcBarStart #59 #2 "❜" "❜" \lcBarStart #60 #4 "s" "s" \markup \overlay { "❟" \raise #2.4 "." \raise #4.8 "❜" \raise #7.2 "z" \raise #9.6 "s" }4 \lcBarStart #61 #0 "⥘" "⥘" \lcBarStart #62 #1 "é" "é" \lcBarStart #63 #3 "c" "c" \markup \overlay { "⥘" \raise #2.4 "é" \raise #7.2 "c" }8 \lcBarStop #60 ##f \markup \overlay { \raise #9.6 "t" }8 \lcBarStop #59 ##f \lcBarStop #62 ##f \lcBarStart #64 #4 "t" "t" \markup \overlay { \raise #2.4 "b" \raise #4.8 "d" \raise #9.6 "t" }4 |
  \lcBarStop #63 ##f \lcBarStart #65 #1 "à" "à" \lcBarStart #66 #2 "c" "c" \markup \overlay { \raise #2.4 "à" \raise #4.8 "c" }4 \lcBarStop #64 ##f \lcBarStart #67 #3 "⥎" "⥎" \markup \overlay { \raise #7.2 "⥎" }8 \lcBarStop #66 ##f \markup \overlay { \raise #4.8 "❜" }8 \lcBarStop #61 ##f \lcBarStop #65 ##f \lcBarStop #67 ##f \lcBarStart #68 #0 "i" "i" \lcBarStart #69 #2 "d" "d" \markup \overlay { "i" \raise #4.8 "d" \raise #7.2 "t" }4 \lcBarStart #70 #1 "b" "b" \lcBarStart #71 #3 "z" "z" \markup \overlay { \raise #2.4 "b" \raise #7.2 "z" }8 \lcBarStop #68 ##f "a"8 \lcBarStop #69 ##f \lcBarStop #71 ##f \lcBarStart #72 #0 "u" "u" \markup \overlay { "u" \raise #4.8 "z" }4 \lcBarStop #70 ##f \lcBarStart #73 #1 "é" "é" \lcBarStart #74 #2 "6" "6" \markup \overlay { \raise #2.4 "é" \raise #4.8 "6" }8 \lcBarStart #75 #3 "n" "n" \markup \overlay { \raise #7.2 "n" }8 \lcBarStop #73 ##f \lcBarStop #74 ##f \lcBarStart #76 #1 "4" "4" \lcBarStart #77 #2 "z" "z" \markup \overlay { \raise #2.4 "4" \raise #4.8 "z" }8 \lcBarStop #75 ##f \markup \overlay { \raise #7.2 "r" }16 \markup \overlay { \raise #7.2 "⥕" }16 \lcBarStop #72 ##f \lcBarStop #76 ##f \lcBarStop #77 ##f \lcBarStart #78 #1 "à" "à" \lcBarStart #79 #2 "⥎" "⥎" \markup \overlay { "a" \raise #2.4 "à" \raise #4.8 "⥎" \raise #7.2 "f" }4 |
  \lcBarStart #80 #0 "u" "u" \lcBarStart #81 #3 "n" "n" \markup \overlay { "u" \raise #7.2 "n" }8 \lcBarStop #79 ##f \markup \overlay { \raise #4.8 "z" }8 \lcBarStop #78 ##f \lcBarStart #82 #2 "z" "z" \markup \overlay { \raise #2.4 "b" \raise #4.8 "z" }4 \lcBarStop #80 ##f \lcBarStop #81 ##f \lcBarStart #83 #0 "u" "u" \lcBarStart #84 #1 "é" "é" \lcBarStart #85 #4 "n" "n" \markup \overlay { "u" \raise #2.4 "é" \raise #9.6 "n" }4 \lcBarStop #82 ##f \lcBarStart #86 #2 "d" "d" \lcBarStart #87 #3 "6" "6" \markup \overlay { \raise #4.8 "d" \raise #7.2 "6" }8 \lcBarStop #85 ##f \markup \overlay { \raise #9.6 "s" }8 \lcBarStop #83 ##f \lcBarStop #84 ##f \lcBarStop #86 ##f \lcBarStop #87 ##f \markup \overlay { "q" \raise #2.4 "u" \raise #4.8 "." \raise #7.2 "d" \raise #9.6 "z" \raise #12 "⥤" }1 |
  \lcBarStart #88 #0 "❟" "❟" \lcBarStart #89 #1 "b" "b" \lcBarStart #90 #2 "❜" "❜" \markup \overlay { "❟" \raise #2.4 "b" \raise #4.8 "❜" }4 \lcBarStart #91 #3 \markup \concat { "⥎" \lower #0.4 \fontsize #-3 "z⥎z" } "⥎" \markup \overlay { \raise #7.2 \concat { "⥎" \lower #0.4 \fontsize #-3 "z⥎z" } }4 \lcBarStop #89 ##f \lcBarStop #90 ##f \lcBarStart #92 #1 "." "." \markup \overlay { \raise #2.4 "." }8 \markup \overlay { \raise #4.8 "❜" }8 \lcBarStop #91 ##f \markup \overlay { \raise #4.8 "c" \raise #7.2 \concat { "t" \lower #0.4 \fontsize #-3 "⥎t⥎" } }4 \lcBarStop #88 ##f \lcBarStart #93 #0 "❟" "❟" \lcBarStart #94 #2 "z" "z" \lcBarStart #95 #3 "t" "t" \markup \overlay { "❟" \raise #4.8 "z" \raise #7.2 "t" }4 \lcBarStop #92 ##f \markup \overlay { \raise #2.4 \concat { "b" \lower #0.4 \fontsize #-3 "ébé" } }4 \lcBarStop #93 ##f \lcBarStop #94 ##f \lcBarStart #96 #0 "u" "u" \lcBarStart #97 #1 "b" "b" \lcBarStart #98 #2 "c" "c" \markup \overlay { "u" \raise #2.4 "b" \raise #4.8 "c" }4 \lcBarStop #95 ##f \markup \overlay { \raise #7.2 \concat { "n" \lower #0.4 \fontsize #-3 "sns" } }4 |
  \lcBarStop #96 ##f \lcBarStart #99 #0 "i" "i" \lcBarStart #100 #3 "n" "n" \markup \overlay { "i" \raise #7.2 "n" }4 \lcBarStop #97 ##f \markup \overlay { \raise #2.4 \concat { "d" \lower #0.4 \fontsize #-3 "àdà" } }4 \lcBarStop #98 ##f \lcBarStop #99 ##f \lcBarStart #101 #0 "3" "3" \lcBarStart #102 #1 "u" "u" \lcBarStart #103 #2 "d" "d" \markup \overlay { "3" \raise #2.4 "u" \raise #4.8 "d" }4 \lcBarStop #100 ##f \markup \overlay { \raise #7.2 \concat { "n" \lower #0.4 \fontsize #-3 "sns" } }4 \lcBarStop #101 ##f \lcBarStop #102 ##f \lcBarStart #104 #0 "q" "q" \lcBarStart #105 #3 "t" "t" \markup \overlay { "q" \raise #2.4 "u" \raise #7.2 "t" }8 \markup \overlay { \raise #2.4 "o" }8 \lcBarStop #103 ##f \lcBarStop #104 ##f \lcBarStop #105 ##f \lcBarStart #106 #0 "e" "e" \lcBarStart #107 #2 "⥓" "⥓" \lcBarStart #108 #3 "⥎" "⥎" \markup \overlay { "e" \raise #2.4 "⥘" \raise #4.8 "⥓" \raise #7.2 "⥎" }8 \markup \overlay { \raise #2.4 "o" }8 \lcBarStop #106 ##f \lcBarStart #109 #0 "i" "i" \lcBarStart #110 #1 "u" "u" \markup \overlay { "i" \raise #2.4 "u" }8 \lcBarStop #107 ##f \lcBarStop #108 ##f \markup \overlay { \raise #4.8 "z" }8 \lcBarStop #110 ##f \lcBarStart #111 #1 "b" "b" \markup \overlay { \raise #2.4 "b" \raise #4.8 \concat { "z" \lower #0.4 \fontsize #-3 "6z6" } }8 \lcBarStop #109 ##f \markup \overlay { "a" \raise #4.8 "h" }8 |
  \lcBarStop #111 ##f \lcBarStart #112 #0 "u" "u" \lcBarStart #113 #1 "é" "é" \markup \overlay { "u" \raise #2.4 "é" \raise #4.8 \concat { "z" \lower #0.4 \fontsize #-3 "6z6" } }4 \lcBarStart #114 #3 "⥕" "⥕" \markup \overlay { \raise #7.2 "⥕" }8 \lcBarStop #112 ##f \markup \overlay { \concat { "u" \lower #0.4 \fontsize #-3 "aua" } }16 "i"16 \lcBarStop #113 ##f \lcBarStart #115 #0 "e" "e" \lcBarStart #116 #1 "a" "a" \lcBarStart #117 #2 "c" "c" \markup \overlay { "e" \raise #2.4 "a" \raise #4.8 "c" }4 \lcBarStop #114 ##f \markup \overlay { \raise #7.2 "r" }4 \lcBarStop #115 ##f \lcBarStop #116 ##f \lcBarStop #117 ##f \lcBarStart #118 #0 "b" "b" \lcBarStart #119 #2 "n" "n" \markup \overlay { "b" \raise #4.8 "n" }8 \markup \overlay { \raise #2.4 "c" }8 \markup \overlay { \raise #2.4 \concat { "c" \lower #0.4 \fontsize #-3 "hch" } }4 \lcBarStart #120 #1 "d" "d" \markup \overlay { \raise #2.4 "d" }4 \lcBarStop #118 ##f \lcBarStop #119 ##f \markup \overlay { "é" \raise #4.8 \concat { "n" \lower #0.4 \fontsize #-3 "sns" } }4 |
  \lcBarStart #121 #0 "." "." \lcBarStart #122 #2 "t" "t" \markup \overlay { "." \raise #4.8 "t" }4 \lcBarStop #120 ##f \markup \overlay { \raise #2.4 \concat { "d" \lower #0.4 \fontsize #-3 "àdà" } }4 \lcBarStart #123 #1 "b" "b" \markup \overlay { \raise #2.4 "b" }4 \lcBarStop #121 ##f \lcBarStop #122 ##f \markup \overlay { "⥘" \raise #4.8 \concat { "t" \lower #0.4 \fontsize #-3 "⥎t⥎" } }4 \lcBarStart #124 #0 "❟" "❟" \lcBarStart #125 #2 "z" "z" \lcBarStart #126 #3 "v" "v" \markup \overlay { "❟" \raise #4.8 "z" \raise #7.2 "v" }4 \lcBarStop #123 ##f \markup \overlay { \raise #2.4 "é" }4 \lcBarStop #125 ##f \lcBarStart #127 #1 "." "." \lcBarStart #128 #2 "s" "s" \markup \overlay { \raise #2.4 "." \raise #4.8 "s" }4 \lcBarStop #124 ##f \lcBarStop #126 ##f \markup \overlay { "u" \raise #7.2 \concat { "v" \lower #0.4 \fontsize #-3 "⥕v⥕" } }4 |
  \lcBarStop #127 ##f \lcBarStart #129 #0 "a" "a" \lcBarStart #130 #1 "à" "à" \markup \overlay { "a" \raise #2.4 "à" \raise #7.2 "f" }4 \lcBarStop #128 ##f \markup \overlay { \raise #4.8 "t" \raise #7.2 "n" }4 \markup \overlay { \raise #4.8 \concat { "t" \lower #0.4 \fontsize #-3 "⥎t⥎" } \raise #7.2 "s" }4 \lcBarStop #130 ##f \markup \overlay { \raise #2.4 "b" \raise #4.8 "z" \raise #7.2 "f" }4 \lcBarStop #129 ##f \lcBarStart #131 #0 "u" "u" \lcBarStart #132 #2 "6" "6" \lcBarStart #133 #4 "n" "n" \markup \overlay { "u" \raise #4.8 "6" \raise #9.6 "n" }8 \markup \overlay { \raise #2.4 "à" }8 \lcBarStop #132 ##f \markup \overlay { \raise #2.4 "." \raise #4.8 "b" \raise #7.2 "z" }4 \lcBarStop #131 ##f \lcBarStop #133 ##f \markup \overlay { "u" \raise #2.4 "⥣" \raise #4.8 "é" \raise #7.2 "⥎" }4 \markup \overlay { "o" \raise #2.4 "." \raise #4.8 "t" }4 |
  \lcBarStart #134 #0 "u" "u" \lcBarStart #135 #1 "⥣" "⥣" \lcBarStart #136 #2 "é" "é" \markup \overlay { "u" \raise #2.4 "⥣" \raise #4.8 "é" \raise #7.2 "s" }8. \markup \overlay { \raise #7.2 "n" }16 \lcBarStop #135 ##f \lcBarStop #136 ##f \markup \overlay { \raise #2.4 "." \raise #4.8 "b" \raise #7.2 "t" }4 \lcBarStart #137 #1 "⥣" "⥣" \lcBarStart #138 #3 "⥎" "⥎" \markup \overlay { \raise #2.4 "⥣" \raise #4.8 "à" \raise #7.2 "⥎" }8. \markup \overlay { \raise #4.8 "d" }16 \lcBarStop #137 ##f \lcBarStop #138 ##f \markup \overlay { \raise #2.4 "." \raise #4.8 "b" \raise #7.2 "z" }4 \lcBarStop #134 ##f \lcBarStart #139 #0 "u" "u" \lcBarStart #140 #1 "⥣" "⥣" \lcBarStart #141 #2 "é" "é" \lcBarStart #142 #4 "⥎" "⥎" \markup \overlay { "u" \raise #2.4 "⥣" \raise #4.8 "é" \raise #7.2 "à" \raise #9.6 "⥎" }8. \markup \overlay { \raise #7.2 "d" }16 \lcBarStop #140 ##f \lcBarStop #141 ##f \lcBarStop #142 ##f \markup \overlay { \raise #2.4 "." \raise #4.8 \concat { "à" \lower #0.4 \fontsize #-3 "bàb" } \raise #7.2 "z" \raise #9.6 "t" }4 \lcBarStop #139 ##f \lcBarStart #143 #0 "u" "u" \lcBarStart #144 #1 "⥣" "⥣" \lcBarStart #145 #2 "⥎" "⥎" \markup \overlay { "u" \raise #2.4 "⥣" \raise #4.8 "⥎" \raise #7.2 "s" }8. \markup \overlay { \raise #7.2 "n" }16 \lcBarStop #144 ##f \lcBarStop #145 ##f \markup \overlay { \raise #2.4 "." \raise #4.8 "z" \raise #7.2 "t" }4 |
  \lcBarStart #146 #1 "é" "é" \lcBarStart #147 #2 "c" "c" \markup \overlay { \raise #2.4 "é" \raise #4.8 "c" \raise #7.2 "n" }8. \markup \overlay { \raise #7.2 "r" }16 \lcBarStop #143 ##f \lcBarStop #147 ##f \markup \overlay { "e" \raise #4.8 "h" \raise #7.2 "g" }4 \lcBarStop #146 ##f \markup \overlay { "u" \raise #2.4 "é" \raise #4.8 "d" \raise #7.2 "6" \raise #9.6 "⥎" \raise #12 "n" }1. |
  \lcBarStart #148 #2 "t" "t" \markup \overlay { \raise #4.8 "t" }4 \lcBarStart #149 #0 "❜" "❜" \lcBarStart #150 #1 "z" "z" \markup \overlay { "❜" \raise #2.4 "z" }4 \lcBarStop #148 ##f \lcBarStart #151 #2 "s" "s" \markup \overlay { \raise #4.8 "s" }4 \lcBarStop #149 ##f \lcBarStop #150 ##f \lcBarStart #152 #0 "c" "c" \lcBarStart #153 #1 "⥎" "⥎" \markup \overlay { "c" \raise #2.4 "⥎" }4 \lcBarStop #151 ##f \lcBarStart #154 #2 "n" "n" \markup \overlay { \raise #4.8 "n" }4 \lcBarStop #152 ##f \lcBarStop #153 ##f \lcBarStart #155 #0 "z" "z" \markup \overlay { "z" \raise #2.4 "t" }8 \lcBarStop #154 ##f \markup \overlay { \raise #2.4 "⥎" \raise #4.8 "s" }8 \markup \overlay { \raise #2.4 "t" }8 \lcBarStop #155 ##f \markup \overlay { "c" \raise #2.4 "⥎" }8 \lcBarStart #156 #1 "z" "z" \markup \overlay { "❜" \raise #2.4 "z" }8 "d"8 |
  \lcBarStart #157 #2 "s" "s" \markup \overlay { "❜" \raise #4.8 "s" }8 "d"8 \lcBarStop #157 ##f \lcBarStart #158 #0 "à" "à" \lcBarStart #159 #2 "f" "f" \markup \overlay { "à" \raise #4.8 "f" }8 \lcBarStop #156 ##f \markup \overlay { \raise #2.4 "s" }8 \lcBarStop #158 ##f \lcBarStop #159 ##f \lcBarStart #160 #0 "c" "c" \lcBarStart #161 #2 "n" "n" \markup \overlay { "c" \raise #2.4 "s" \raise #4.8 "n" }8 \markup \overlay { \raise #2.4 "⥤" }16 \markup \overlay { \raise #2.4 "⥎" }16 \lcBarStop #160 ##f \markup \overlay { "z" \raise #2.4 "⥤" }4 \lcBarStop #161 ##f \lcBarStart #162 #1 "z" "z" \lcBarStart #163 #2 "s" "s" \markup \overlay { "h" \raise #2.4 "z" \raise #4.8 "s" }8 "à"8 \lcBarStop #162 ##f \lcBarStart #164 #1 "c" "c" \markup \overlay { \raise #2.4 "c" }8 \lcBarStop #163 ##f \markup \overlay { \raise #4.8 "t" }16 \markup \overlay { \raise #4.8 "⥎" }16 \lcBarStart #165 #0 "à" "à" \markup \overlay { "à" \raise #4.8 "z" }8 \lcBarStop #164 ##f \markup \overlay { \raise #2.4 "c" }8 \lcBarStart #166 #3 "s" "s" \markup \overlay { \raise #2.4 \concat { "c" \lower #0.4 \fontsize #-3 "hch" } \raise #4.8 "z" \raise #7.2 "s" }4 |
  \lcBarStop #165 ##f \lcBarStart #167 #0 "⥘" "⥘" \lcBarStart #168 #1 "c" "c" \lcBarStart #169 #2 "⥎" "⥎" \markup \overlay { "⥘" \raise #2.4 "c" \raise #4.8 "⥎" }4 \lcBarStop #166 ##f \lcBarStart #170 #3 \markup \concat { "r" \lower #0.4 \fontsize #-3 "nrn" } "r" \markup \overlay { \raise #7.2 \concat { "r" \lower #0.4 \fontsize #-3 "nrn" } }8 \lcBarStop #168 ##f \markup \overlay { \raise #2.4 "h" }8 \lcBarStop #167 ##f \lcBarStop #169 ##f \lcBarStart #171 #0 "." "." \lcBarStart #172 #2 "t" "t" \markup \overlay { "." \raise #2.4 "d" \raise #4.8 "t" }8 \markup \overlay { \raise #2.4 "h" }16 \markup \overlay { \raise #2.4 "c" }16 \lcBarStop #170 ##f \lcBarStart #173 #3 \markup \concat { "⥕" \lower #0.4 \fontsize #-3 "r⥕r" } "⥕" \markup \overlay { \raise #2.4 "z" \raise #7.2 \concat { "⥕" \lower #0.4 \fontsize #-3 "r⥕r" } }4 \lcBarStop #171 ##f \lcBarStop #172 ##f \lcBarStart #174 #0 "é" "é" \lcBarStart #175 #1 "c" "c" \markup \overlay { "é" \raise #2.4 "c" }8 \lcBarStop #173 ##f \markup \overlay { \raise #4.8 "n" }8 \lcBarStop #175 ##f \lcBarStart #176 #1 "h" "h" \markup \overlay { \raise #2.4 "h" \raise #4.8 \concat { "n" \lower #0.4 \fontsize #-3 "sns" } }8 \lcBarStop #174 ##f \markup \overlay { "." \raise #4.8 "t" }8 \lcBarStart #177 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #4.8 "⥎" }8 \lcBarStop #176 ##f \lcBarStart #178 #1 "d" "d" \markup \overlay { \raise #2.4 "d" \raise #4.8 "⥤" }16 \lcBarStop #177 ##f \markup \overlay { "o" \raise #4.8 "s" }16 \lcBarStop #178 ##f \lcBarStart #179 #2 "n" "n" \markup \overlay { "u" \raise #2.4 "c" \raise #4.8 "n" }4 |
  \lcBarStart #180 #0 "é" "é" \lcBarStart #181 #1 \markup \concat { "c" \lower #0.4 \fontsize #-3 "hch" } "c" \markup \overlay { "é" \raise #2.4 \concat { "c" \lower #0.4 \fontsize #-3 "hch" } }8 \lcBarStop #179 ##f \markup \overlay { \raise #4.8 "g" }16 \markup \overlay { \raise #4.8 "⥤" }16 \markup \overlay { \raise #4.8 "g" }4 \lcBarStop #180 ##f \lcBarStop #181 ##f \lcBarStart #182 #0 "u" "u" \lcBarStart #183 #2 "n" "n" \lcBarStart #184 #3 "⥕" "⥕" \markup \overlay { "u" \raise #2.4 "d" \raise #4.8 "n" \raise #7.2 "⥕" }8 \lcBarStart #185 #1 "é" "é" \markup \overlay { \raise #2.4 "é" }16 \lcBarStop #183 ##f \markup \overlay { \raise #4.8 "g" }16 \lcBarStop #185 ##f \lcBarStart #186 #1 "d" "d" \markup \overlay { \raise #2.4 "d" \raise #4.8 "⥤" }8 \lcBarStart #187 #2 "⥎" "⥎" \markup \overlay { \raise #4.8 "⥎" }16 \lcBarStop #186 ##f \markup \overlay { \raise #2.4 "à" }16 \lcBarStop #182 ##f \lcBarStop #184 ##f \lcBarStop #187 ##f \lcBarStart #188 #4 "v" "v" \markup \overlay { "b" \raise #2.4 "d" \raise #4.8 "z" \raise #9.6 "v" }8 \lcBarStart #189 #3 "c" "c" \markup \overlay { "é" \raise #2.4 "à" \raise #7.2 "c" }8 \markup \overlay { "." \raise #2.4 "b" \raise #4.8 "d" }8 \lcBarStop #189 ##f \markup \overlay { "à" \raise #2.4 "h" }8 \lcBarStop #188 ##f \lcBarStart #190 #0 "⥘" "⥘" \lcBarStart #191 #1 "c" "c" \lcBarStart #192 #3 "l" "l" \markup \overlay { "⥘" \raise #2.4 "c" \raise #7.2 "l" }8 \lcBarStart #193 #2 "s" "s" \markup \overlay { \raise #4.8 "s" }16 \lcBarStop #191 ##f \lcBarStop #192 ##f \markup \overlay { \raise #2.4 "h" \raise #7.2 "v" }16 \lcBarStop #193 ##f \lcBarStart #194 #1 "d" "d" \lcBarStart #195 #2 "n" "n" \markup \overlay { \raise #2.4 "d" \raise #4.8 "n" \raise #7.2 "⥕" }8 \lcBarStart #196 #3 "r" "r" \markup \overlay { \raise #7.2 "r" }16 \lcBarStop #195 ##f \markup \overlay { \raise #4.8 "s" }16 |
  \lcBarStop #190 ##f \lcBarStop #196 ##f \lcBarStart #197 #0 "." "." \lcBarStart #198 #2 "t" "t" \markup \overlay { "." \raise #4.8 "t" \raise #7.2 "n" }8 \lcBarStop #194 ##f \lcBarStart #199 #1 "à" "à" \markup \overlay { \raise #2.4 "à" \raise #7.2 "r" }16 \lcBarStop #198 ##f \markup \overlay { \raise #4.8 "⥎" \raise #7.2 "⥕" }16 \lcBarStop #197 ##f \lcBarStop #199 ##f \lcBarStart #200 #3 "v" "v" \markup \overlay { "b" \raise #2.4 "d" \raise #4.8 "z" \raise #7.2 "v" }4 \lcBarStart #201 #2 "⥎" "⥎" \markup \overlay { "à" \raise #2.4 "h" \raise #4.8 "⥎" }4 \lcBarStop #200 ##f \lcBarStart #202 #1 "d" "d" \markup \overlay { \raise #2.4 "d" \raise #7.2 \concat { "v" \lower #0.4 \fontsize #-3 "⥥v⥥" } }8 \markup \overlay { \raise #7.2 "r" }8 \lcBarStop #201 ##f \lcBarStart #203 #0 "u" "u" \lcBarStart #204 #2 "⥎" "⥎" \markup \overlay { "u" \raise #4.8 "⥎" \raise #7.2 "⥥" }8 \lcBarStop #202 ##f \lcBarStart #205 #3 "v" "v" \markup \overlay { \raise #2.4 "à" \raise #7.2 "v" }8 \lcBarStop #204 ##f \lcBarStart #206 #2 "⥤" "⥤" \markup \overlay { \raise #2.4 "4" \raise #4.8 "⥤" }8 \lcBarStop #205 ##f \markup \overlay { \raise #2.4 "é" \raise #7.2 "⥥" }8 \lcBarStop #203 ##f \lcBarStart #207 #0 "o" "o" \lcBarStart #208 #1 "." "." \markup \overlay { "o" \raise #2.4 "." \raise #7.2 "v" }8. \markup \overlay { \raise #7.2 "⥕" }16 \lcBarStop #206 ##f \lcBarStop #208 ##f \lcBarStart #209 #1 "à" "à" \markup \overlay { \raise #2.4 "à" \raise #4.8 "s" \raise #7.2 "r" }8. \markup \overlay { \raise #4.8 "t" \raise #7.2 "n" }16 |
  \lcBarStop #207 ##f \lcBarStart #210 #0 "⥘" "⥘" \lcBarStart #211 #2 "⥎" "⥎" \lcBarStart #212 #3 "s" "s" \markup \overlay { "⥘" \raise #4.8 "⥎" \raise #7.2 "s" }8 \lcBarStop #209 ##f \markup \overlay { \raise #2.4 "é" }16 \lcBarStop #211 ##f \lcBarStop #212 ##f \markup \overlay { \raise #2.4 "b" \raise #4.8 "z" \raise #7.2 "t" }16 \lcBarStart #213 #1 "à" "à" \lcBarStart #214 #2 "c" "c" \lcBarStart #215 #3 "⥎" "⥎" \markup \overlay { \raise #2.4 "à" \raise #4.8 "c" \raise #7.2 "⥎" }8 \lcBarStop #210 ##f \lcBarStart #216 #0 "❟" "❟" "❟"16 \lcBarStop #215 ##f \markup \overlay { \raise #7.2 "z" }16 \lcBarStop #214 ##f \lcBarStop #216 ##f \lcBarStart #217 #0 "u" "u" \lcBarStart #218 #2 "c" "c" \markup \overlay { "u" \raise #4.8 "c" }8 \lcBarStop #213 ##f \lcBarStart #219 #1 "b" "b" \markup \overlay { \raise #2.4 "b" }16 \lcBarStop #217 ##f \lcBarStop #218 ##f \markup \overlay { "a" \raise #4.8 "❜" }16 \lcBarStop #219 ##f \lcBarStart #220 #0 "i" "i" \lcBarStart #221 #2 "d" "d" \lcBarStart #222 #3 "t" "t" \markup \overlay { "i" \raise #4.8 "d" \raise #7.2 "t" }8 \lcBarStart #223 #1 "b" "b" \markup \overlay { \raise #2.4 "b" }8 \lcBarStop #220 ##f \lcBarStop #221 ##f \lcBarStop #222 ##f \lcBarStart #224 #0 "⥘" "⥘" \lcBarStart #225 #2 "⥓" "⥓" \lcBarStart #226 #3 "s" "s" \markup \overlay { "⥘" \raise #4.8 "⥓" \raise #7.2 "s" }8 \lcBarStop #223 ##f \markup \overlay { \raise #2.4 "é" }16 \markup \overlay { \raise #2.4 "." }16 \lcBarStop #225 ##f \markup \overlay { \raise #2.4 "é" \raise #4.8 "c" }4 \lcBarStop #224 ##f \lcBarStop #226 ##f \lcBarStart #227 #0 "i" "i" \lcBarStart #228 #1 "⥘" "⥘" \lcBarStart #229 #2 "b" "b" \lcBarStart #230 #4 "n" "n" \markup \overlay { "i" \raise #2.4 "⥘" \raise #4.8 "b" \raise #9.6 "n" }4 \lcBarStart #231 #3 "c" "c" \markup \overlay { \raise #7.2 "c" }4 |
  \lcBarStop #227 ##f \lcBarStop #228 ##f \lcBarStop #229 ##f \lcBarStop #230 ##f \lcBarStart #232 #0 "i" "i" \lcBarStart #233 #1 "b" "b" \lcBarStart #234 #4 "n" "n" \markup \overlay { "i" \raise #2.4 "b" \raise #9.6 "n" }4 \lcBarStop #231 ##f \lcBarStart #235 #2 "z" "z" \markup \overlay { \raise #4.8 "z" }8 \lcBarStop #233 ##f \markup \overlay { \raise #2.4 "é" }8 \lcBarStop #232 ##f \lcBarStop #234 ##f \lcBarStart #236 #0 "a" "a" \lcBarStart #237 #3 "f" "f" \markup \overlay { "a" \raise #2.4 "." \raise #7.2 "f" }8 \markup \overlay { \raise #2.4 "é" }16 \markup \overlay { \raise #2.4 "b" }16 \lcBarStop #235 ##f \lcBarStart #238 #1 "à" "à" \markup \overlay { \raise #2.4 "à" \raise #4.8 "⥎" }8 \markup \overlay { \raise #4.8 "t" }16 \markup \overlay { \raise #4.8 "s" }16 \lcBarStop #236 ##f \lcBarStop #237 ##f \lcBarStop #238 ##f \lcBarStart #239 #0 "u" "u" \lcBarStart #240 #2 "t" "t" \lcBarStart #241 #3 "⥕" "⥕" \markup \overlay { "u" \raise #2.4 "⥘" \raise #4.8 "t" \raise #7.2 "⥕" }8 \lcBarStart #242 #1 "d" "d" \markup \overlay { \raise #2.4 "d" }8 \lcBarStop #240 ##f \lcBarStart #243 #2 "⥎" "⥎" \markup \overlay { \raise #4.8 "⥎" }8 \lcBarStop #241 ##f \lcBarStop #242 ##f \markup \overlay { \raise #2.4 "à" \raise #7.2 "f" }8 \lcBarStop #239 ##f \lcBarStart #244 #0 "u" "u" \lcBarStart #245 #1 \markup \concat { "à" \lower #0.4 \fontsize #-3 "bàb" } "à" \lcBarStart #246 #3 "n" "n" \markup \overlay { "u" \raise #2.4 \concat { "à" \lower #0.4 \fontsize #-3 "bàb" } \raise #7.2 "n" }8 \lcBarStop #243 ##f \markup \overlay { \raise #4.8 "z" }8 \lcBarStart #247 #2 "z" "z" \markup \overlay { \raise #4.8 "z" }8 \lcBarStop #245 ##f \lcBarStop #246 ##f \markup \overlay { \raise #2.4 "é" \raise #7.2 "s" }16 \markup \overlay { \raise #2.4 "." \raise #7.2 "t" }16 |
  \lcBarStart #248 #1 "d" "d" \lcBarStart #249 #3 "⥎" "⥎" \markup \overlay { \raise #2.4 "d" \raise #7.2 "⥎" }8 \lcBarStop #247 ##f \markup \overlay { \raise #4.8 "6" }16 \markup \overlay { \raise #4.8 "z" }16 \lcBarStop #244 ##f \lcBarStop #248 ##f \lcBarStart #250 #1 "." "." \markup \overlay { "u" \raise #2.4 "." \raise #4.8 "6" }4 \lcBarStop #249 ##f \lcBarStart #251 #3 "z" "z" \markup \overlay { "q" \raise #4.8 "d" \raise #7.2 "z" \raise #9.6 "⥤" }4 \lcBarStop #250 ##f \lcBarStart #252 #0 "a" "a" \markup \overlay { "a" \raise #2.4 "❜" \raise #9.6 "s" }4 \lcBarStop #251 ##f \lcBarStart #253 #1 "." "." \lcBarStart #254 #3 "n" "n" \markup \overlay { \raise #2.4 "." \raise #4.8 "c" \raise #7.2 "n" }4 \lcBarStop #252 ##f \lcBarStart #255 #2 "z" "z" \markup \overlay { "⥢" \raise #4.8 "z" }4 \lcBarStop #253 ##f \lcBarStop #254 ##f \lcBarStart #256 #0 "a" "a" \lcBarStart #257 #1 "à" "à" \lcBarStart #258 #3 "f" "f" \markup \overlay { "a" \raise #2.4 "à" \raise #7.2 "f" }8 \lcBarStop #255 ##f \markup \overlay { \raise #4.8 "c" }8 \lcBarStart #259 #2 "❜" "❜" \markup \overlay { \raise #4.8 "❜" }8 \lcBarStop #256 ##f \lcBarStop #257 ##f \lcBarStop #258 ##f \markup \overlay { "u" \raise #2.4 "4" \raise #7.2 "n" }8 |
  \lcBarStop #259 ##f \lcBarStart #260 #0 "❟" "❟" \lcBarStart #261 #1 "à" "à" \lcBarStart #262 #2 "z" "z" \markup \overlay { "❟" \raise #2.4 "à" \raise #4.8 "z" \raise #7.2 "s" }8 \markup \overlay { \raise #7.2 "n" }8 \lcBarStop #260 ##f \markup \overlay { "a" \raise #7.2 "f" }4 \lcBarStop #262 ##f \lcBarStart #263 #0 "." "." \lcBarStart #264 #3 "n" "n" \markup \overlay { "." \raise #4.8 "z" \raise #7.2 "n" }4 \lcBarStop #261 ##f \lcBarStart #265 #2 "d" "d" \markup \overlay { \raise #2.4 \concat { "à" \lower #0.4 \fontsize #-3 "4à4" } \raise #4.8 "d" }8 \markup \overlay { \raise #2.4 "é" }8 \lcBarStop #263 ##f \lcBarStop #264 ##f \lcBarStop #265 ##f \markup \overlay { "q" \raise #2.4 "u" \raise #4.8 "." \raise #7.2 "4" \raise #9.6 "d" \raise #12 "z" \raise #14.4 "n" }1 |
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

