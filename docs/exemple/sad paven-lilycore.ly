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
  (define lc-rhythm-dy 3.2)
  ;; Encombrement d'encre d'un LyricText autour de sa ligne de base.
  (define lc-rhythm-ink-above 2.0)
  (define lc-rhythm-ink-below 0.85)
  ;; Espace vertical supplementaire entre les bandes fa et sol.
  (define lc-rhythm-sep-gap 1.4)
  ;; Separatrice pointillee fine grise, sur toute la largeur du systeme.
  (define lc-rhythm-sep-thickness-factor 0.7)
  (define lc-rhythm-sep-dash 0.10)
  (define lc-rhythm-sep-step 0.45)
  ;; Centre vertical des barres, aligne sur le milieu de l'encre des paroles.
  (define lc-rhythm-bar-mid-y 0.58)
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

  ;; Registres des grobs rythmiques pour calculer m par systeme au layout.
  (define lc-rhythm-current-fa-max 0)
  (define lc-rhythm-lyric-fa-max '())
  (define lc-rhythm-bar-spanners '())
  (define lc-rhythm-system-fa-cache '())

  (define (lc-rhythm-effective-fa-max fa-max)
    ;; m = 0 garde la piste de base fa pour la separatrice et les silences.
    (max 1 fa-max))

  (define (lc-rhythm-known-fa-max)
    ;; Maximum fa connu toutes pistes confondues : repli conservateur quand
    ;; le systeme n'est pas encore disponible (avant line-breaking).
    (let ((m (let loop ((entries lc-rhythm-lyric-fa-max) (max-fa 0))
               (if (null? entries)
                   max-fa
                   (loop (cdr entries) (max max-fa (cdar entries)))))))
      (for-each
       (lambda (sp)
         (when (ly:grob? sp)
           (let* ((details (ly:grob-property sp 'details '()))
                  (band (or (assq-ref details 'band) "fa"))
                  (lane (or (assq-ref details 'lane) 0)))
             (when (string=? band "fa")
               (set! m (max m (+ lane 1)))))))
       lc-rhythm-bar-spanners)
      m))

  (define (lc-rhythm-fa-max-local grob)
    ;; Pistes fa memorisees pour cette syllabe lors de l'engraving.
    (let ((entry (assq grob lc-rhythm-lyric-fa-max)))
      (if entry
          (cdr entry)
          (lc-rhythm-known-fa-max))))

  (define (lc-rhythm-band-y band lane fa-max)
    (let* ((m (lc-rhythm-effective-fa-max fa-max))
           (dy lc-rhythm-dy))
      (if (string=? band "sol")
          (+ (* m dy) lc-rhythm-sep-gap (* lane dy))
          (* lane dy))))

  (define (lc-rhythm-separator-y fa-max)
    ;; Centre la separatrices entre l'encre haute de la derniere piste fa et
    ;; l'encre basse de la premiere piste sol (metriques reelles + garde).
    (let* ((m (lc-rhythm-effective-fa-max fa-max))
           (dy lc-rhythm-dy)
           (fa-top (+ (* (- m 1) dy) lc-rhythm-ink-above))
           (sol-bottom (- (+ (* m dy) lc-rhythm-sep-gap)
                          lc-rhythm-ink-below)))
      (/ (+ fa-top sol-bottom) 2.0)))

  (define (lc-rhythm-bar-pieces sp)
    (let* ((orig (and (ly:grob? sp) (or (ly:grob-original sp) sp)))
           (broken (and (ly:grob? orig) (ly:spanner-broken-into orig))))
      (cond
       ((and (pair? broken) (any ly:grob? broken))
        (filter ly:grob? broken))
       ((ly:grob? orig) (list orig))
       ((ly:grob? sp) (list sp))
       (else '()))))

  (define (lc-rhythm-system-fa-max sys)
    (if (not (ly:grob? sys))
        (lc-rhythm-known-fa-max)
        (let ((cached (assq sys lc-rhythm-system-fa-cache)))
          (if cached
              (cdr cached)
              (let ((m 0))
                ;; Pistes fa des colonnes de symboles (events lcFaMax).
                (for-each
                 (lambda (entry)
                   (let ((g (car entry)))
                     (when (and (ly:grob? g)
                                (eq? (ly:grob-system g) sys))
                       (set! m (max m (cdr entry))))))
                 lc-rhythm-lyric-fa-max)
                ;; Pistes fa des barres presentes sur ce systeme, y compris
                ;; les barres et rappels casses par un saut de ligne.
                (for-each
                 (lambda (sp)
                   (when (ly:grob? sp)
                     (let* ((details (ly:grob-property sp 'details '()))
                            (band (or (assq-ref details 'band) "fa"))
                            (lane (or (assq-ref details 'lane) 0)))
                       (when (string=? band "fa")
                         (for-each
                          (lambda (piece)
                            (when (and (ly:grob? piece)
                                       (eq? (ly:grob-system piece) sys))
                              (set! m (max m (+ lane 1)))))
                          (lc-rhythm-bar-pieces sp))))))
                 lc-rhythm-bar-spanners)
                (set! lc-rhythm-system-fa-cache
                      (acons sys m lc-rhythm-system-fa-cache))
                m)))))

  ;; Commandes de markup : placement vertical d'un symbole selon sa bande,
  ;; la bande sol etant decalee selon le m du systeme en cours de rendu.
  (define-markup-command (lcBand layout props band lane mkup)
    (string? number? markup?)
    (let* ((stil (interpret-markup layout props mkup))
           (y (lc-rhythm-band-y band lane lc-rhythm-current-fa-max)))
      (if (ly:stencil? stil)
          (ly:stencil-translate stil (cons 0 y))
          empty-stencil)))

  (define-markup-command (lcSilenceBoth layout props min-fa max-sol mkup)
    (number? number? markup?)
    (let* ((stil (interpret-markup layout props mkup))
           (m (lc-rhythm-effective-fa-max lc-rhythm-current-fa-max))
           (dy lc-rhythm-dy)
           (y-sol-base (+ (* m dy) lc-rhythm-sep-gap))
           (y-low (* min-fa dy))
           (y-high (+ y-sol-base (* max-sol dy)))
           (center (/ (+ y-low y-high) 2.0))
           (last-fa (* (- m 1) dy))
           (y (if (and (> center last-fa) (< center y-sol-base))
                  last-fa
                  center)))
      (if (ly:stencil? stil)
          (ly:stencil-translate stil (cons 0 y))
          empty-stencil)))

  (define (lc-rhythm-lyric-stencil grob)
    (let* ((sys (ly:grob-system grob))
           (prev lc-rhythm-current-fa-max)
           ;; Avant line-breaking, ly:grob-system est vide : on reserve les
           ;; pistes fa memorisees pour la syllabe (ou le max connu).
           (fa-max (if (ly:grob? sys)
                       (max (lc-rhythm-system-fa-max sys)
                            (lc-rhythm-fa-max-local grob))
                       (lc-rhythm-fa-max-local grob))))
      (set! lc-rhythm-current-fa-max fa-max)
      (let ((stil (ly:text-interface::print grob)))
        (set! lc-rhythm-current-fa-max prev)
        stil)))

  ;; Le stencil ci-dessus est evalue avant le line-breaking (necessaire pour
  ;; mesurer la largeur horizontale) : ly:grob-system est encore vide et la
  ;; bande sol utilisait alors les pistes fa locales de la colonne, ce qui la
  ;; desalignait des autres colonnes du meme systeme. Une fois les systemes
  ;; connus, on recalcule le stencil avec le maximum fa reel du systeme.
  (define (lc-rhythm-lyric-after-line-breaking grob)
    (let* ((sys (ly:grob-system grob))
           (prev lc-rhythm-current-fa-max)
           (fa-max (if (ly:grob? sys)
                       (max (lc-rhythm-system-fa-max sys)
                            (lc-rhythm-fa-max-local grob))
                       (lc-rhythm-fa-max-local grob))))
      (set! lc-rhythm-current-fa-max fa-max)
      (let ((stil (ly:text-interface::print grob)))
        (set! lc-rhythm-current-fa-max prev)
        (ly:grob-set-property! grob 'stencil stil))))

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

  ;; Trait pointille vectoriel : petits tirets gris reguliers, sans glyphes.
  (define (lc-rhythm-dotted-line thick x1 x2 y)
    (let loop ((x x1) (stil empty-stencil))
      (if (> (+ x lc-rhythm-sep-dash) x2)
          (lc-gray-stencil stil)
          (loop (+ x lc-rhythm-sep-step)
                (ly:stencil-add
                 stil
                 (make-line-stencil
                  thick x y (+ x lc-rhythm-sep-dash) y))))))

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
           (band (or (assq-ref details 'band) "fa"))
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
                 (fa-max (lc-rhythm-system-fa-max my-sys))
                 (band-y (lc-rhythm-band-y band lane fa-max))
                 (y-bar (+ band-y lc-rhythm-bar-mid-y))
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
                             band-y))
                      empty-stencil)))
            (ly:stencil-add bar-stil rem-placed)))))

  ;; Stencil de la separatrices pointillee horizontale, tracee une fois par
  ;; systeme (spanner coupe automatiquement par LilyPond aux sauts de ligne).
  (define (lc-rhythm-separator-stencil grob)
    (let* ((left-bound (ly:spanner-bound grob LEFT))
           (right-bound (ly:spanner-bound grob RIGHT))
           (my-sys (ly:grob-system grob)))
      (if (or (not (ly:grob? left-bound)) (not (ly:grob? right-bound)))
          empty-stencil
          (let* ((fa-max (lc-rhythm-system-fa-max my-sys))
                 (layout (ly:grob-layout grob))
                 (line-thick (ly:output-def-lookup layout 'line-thickness 0.1))
                 (thick (* line-thick lc-rhythm-sep-thickness-factor))
                 (x-refs (filter ly:grob?
                                 (list grob left-bound right-bound)))
                 (common-x (ly:grob-common-refpoint-of-array
                            grob (ly:grob-list->grob-array x-refs) X))
                 (spanner-x (ly:grob-relative-coordinate grob common-x X))
                 (x1 (- (lc-grob-left-x left-bound common-x) spanner-x))
                 (x2 (- (lc-grob-right-x right-bound common-x) spanner-x))
                 (y-sep (lc-rhythm-separator-y fa-max)))
            (lc-rhythm-dotted-line thick x1 x2 y-sep)))))

  ;; Fabrique de la couche « rythme » pour l'engraver Lyrics.
  (define (lc-make-rhythm-layer context)
    (let ((active-bars (make-hash-table))
          (new-bars '())
          (step-stops '())
          (separator #f)
          (separator-pending #f)
          (separator-enabled #f)
          (pending-fa-max #f))
      (define (ensure-separator! trans)
        ;; Le spanner n'est cree que si le score bi-bande a emis lcBiBande :
        ;; en mono-bande aucune separateur n'est tracee.
        (when (and separator-enabled (not (ly:grob? separator)))
          (let ((sp (ly:engraver-make-spanner trans 'HorizontalBracket '())))
            (ly:grob-set-property! sp 'outside-staff-priority #f)
            (ly:grob-set-property! sp 'Y-offset 0)
            (ly:grob-set-property! sp 'direction CENTER)
            (ly:grob-set-property! sp 'bracket-flare '(0 . 0))
            (ly:grob-set-property! sp 'thickness lc-rhythm-sep-thickness-factor)
            (ly:grob-set-property! sp 'stencil lc-rhythm-separator-stencil)
            (ly:grob-set-property! sp 'vertical-skylines
                                   grob::unpure-vertical-skylines-from-stencil)
            (ly:grob-set-property! sp 'Y-extent ly:grob::stencil-height)
            (set! separator sp)
            (set! separator-pending #t))))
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
               (when (eq? (car ev) 'separator-on)
                 (set! separator-enabled #t))
               (ensure-separator! trans)
               (case (car ev)
                 ((fa-max)
                  (let ((m (cadr ev)))
                    (set! pending-fa-max
                          (if pending-fa-max
                              (max pending-fa-max m)
                              m))))
                 ((bar-stop)
                  (set! step-stops (cons (cdr ev) step-stops)))
                 ((bar-start)
                  (let* ((info (cdr ev))
                         (id (list-ref info 0))
                         (band (list-ref info 1))
                         (lane (list-ref info 2))
                         (item (list-ref info 3))
                         (reminder (list-ref info 4))
                         (sp (ly:engraver-make-spanner trans 'HorizontalBracket '()))
                         (det (list (cons 'band band)
                                    (cons 'lane lane)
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
                    (set! lc-rhythm-bar-spanners
                          (cons sp lc-rhythm-bar-spanners))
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
               ;; 3. Memoriser le maximum de pistes fa de la colonne sur la
               ;;    syllabe courante (pour le calcul de m par systeme).
               (when (and (ly:grob? step-lyric) pending-fa-max)
                 (set! lc-rhythm-lyric-fa-max
                       (acons step-lyric pending-fa-max
                              lc-rhythm-lyric-fa-max)))
               (set! pending-fa-max #f)
               ;; 4. Ancrer la separatrices sur la premiere colonne musicale.
               (when (and separator-pending
                          (ly:grob? separator)
                          (ly:grob? mus-col))
                 (ly:spanner-set-bound! separator LEFT mus-col)
                 (set! separator-pending #f))
               (set! new-bars '())
               (set! step-stops '())))
       (cons 'on-finalize
             (lambda (trans cmd-col)
               (when (and separator (ly:grob? cmd-col))
                 (ly:spanner-set-bound! separator RIGHT cmd-col)
                 (ly:engraver-announce-end-grob trans separator '()))
               (when (ly:grob? cmd-col)
                 (let ((ids '()))
                   (hash-for-each (lambda (id _entry) (set! ids (cons id ids))) active-bars)
                   (for-each (lambda (id)
                               (finish-bar! trans id cmd-col #f #t))
                             (sort ids <)))))))))

  (lc-register-annotation-layer! lc-make-rhythm-layer)

  (define lcBarStart
    (define-music-function (id band lane item reminder)
      (integer? string? integer? markup? markup?)
      (lc-emit-annotation (list 'bar-start id band lane item reminder))))

  (define lcBarStop
    (define-music-function (id at-bar)
      (integer? boolean?)
      (lc-emit-annotation (list 'bar-stop id at-bar))))

  (define lcFaMax
    (define-music-function (m)
      (integer?)
      (lc-emit-annotation (list 'fa-max m))))

  ;; Active la separateur horizontale fa/sol : emis une fois par score
  ;; uniquement quand les deux bandes coexistent reellement.
  (define lcBiBande
    (define-music-function ()
      ()
      (lc-emit-annotation (list 'separator-on))))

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
    \override LyricText.stencil = #lc-rhythm-lyric-stencil
    \override LyricText.after-line-breaking = #lc-rhythm-lyric-after-line-breaking
  }
}
% === LILYCORE_ANNOTATIONS_FIN ===

% Généré automatiquement par lilypond/generer_paroles.py.
% Ne pas éditer à la main : modifier regles.txt puis relancer le script.
parolesAuto = \lyricmode {
  \lcBiBande \lcBarStart #1 #"fa" #0 "p" "p" \lcBarStart #2 #"fa" #1 "✕" "✕" \lcBarStart #3 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #3 \markup \overlay { "p" \raise #3.2 "✕" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }2 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }2 \lcBarStop #1 ##f \lcBarStop #2 ##f \lcBarStop #3 ##f \lcFaMax #3 \markup \overlay { "b" \lcBand #"sol" #0 "d" \raise #3.2 "a" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }2 \lcBarStart #4 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { "p" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 "✕" \lcBand #"sol" #1 "t" }4 \lcBarStart #5 #"fa" #0 "ê" "ê" \lcBarStart #6 #"fa" #1 "a" "a" \lcBarStart #7 #"sol" #1 "r" "r" \lcFaMax #2 \markup \overlay { "ê" \raise #3.2 "a" \lcBand #"sol" #1 "r" }4 |
  \lcBarStop #4 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "m" }8 \lcBarStop #7 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "t" }8 \lcBarStop #5 ##f \lcBarStop #6 ##f \lcBarStart #8 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBarStart #9 #"sol" #1 "t" "t" \lcFaMax #2 \markup \overlay { "p" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 "⥘" \lcBand #"sol" #1 "t" }4 \lcBarStart #10 #"fa" #0 "a" "a" \lcBarStart #11 #"fa" #1 \markup \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lower #0.4 \fontsize #-3 "✕e✕" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { "a" \raise #3.2 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lower #0.4 \fontsize #-3 "✕e✕" } }8 \lcBarStop #8 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStop #9 ##f \lcBarStop #11 ##f \lcBarStart #12 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "v" }4 \lcBarStart #13 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #14 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBarStart #15 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #3 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }4 \lcBarStop #12 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "m" }4 \lcBarStop #10 ##f \lcBarStop #13 ##f \lcBarStop #14 ##f \lcBarStop #15 ##f \lcBarStart #16 #"fa" #0 "b" "b" \lcBarStart #17 #"fa" #1 "a" "a" \lcBarStart #18 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #19 #"sol" #2 "d" "d" \lcFaMax #3 \markup \overlay { "b" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 "a" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #2 "d" }4. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 |
  \lcBarStop #16 ##f \lcBarStop #17 ##f \lcBarStop #18 ##f \lcBarStop #19 ##f \lcBarStart #20 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #21 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 "." }4 \lcBarStart #22 #"sol" #0 "✕" "✕" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }4 \lcBarStop #20 ##f \lcBarStop #21 ##f \lcBarStart #23 #"fa" #0 "✕" "✕" \lcBarStart #24 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { "✕" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }4 \lcBarStop #22 ##f \lcBarStart #25 #"sol" #0 \markup \concat { "✕" \lower #0.4 \fontsize #-3 "h✕h" } "✕" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \concat { "✕" \lower #0.4 \fontsize #-3 "h✕h" } }4 \lcBarStop #23 ##f \lcBarStop #24 ##f \lcBarStart #26 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #27 #"fa" #1 "⥒" "⥒" \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \raise #3.2 "⥒" }8 \lcBarStop #25 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStop #26 ##f \lcBarStop #27 ##f \lcBarStart #28 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #0 "m" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }4 \lcBarStart #29 #"fa" #1 "." "." \lcBarStart #30 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #31 #"sol" #1 "r" "r" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 "." \lcBand #"sol" #1 "r" }8 \lcBarStop #28 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcBarStart #32 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }4 |
  \lcBarStop #29 ##f \lcBarStop #30 ##f \lcBarStop #31 ##f \lcBarStart #33 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #34 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "x" }4 \lcBarStop #32 ##f \lcBarStart #35 #"sol" #1 "r" "r" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #1 "r" }4 \lcBarStop #33 ##f \lcBarStop #34 ##f \lcBarStart #36 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #37 #"fa" #1 "⥒" "⥒" \lcBarStart #38 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 "⥒" }4 \lcBarStop #35 ##f \lcBarStart #39 #"sol" #1 "l" "l" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }8 \lcBarStop #36 ##f \lcFaMax #1 "⥘"8 \lcBarStop #37 ##f \lcBarStart #40 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #41 #"fa" #1 "q" "q" \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \raise #3.2 "q" }8 \lcBarStop #39 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }8 \lcBarStop #38 ##f \lcBarStop #41 ##f \lcBarStart #42 #"sol" #1 "r" "r" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 "r" }4 \lcBarStop #40 ##f \lcBarStart #43 #"fa" #0 "é" "é" \lcBarStart #44 #"fa" #1 "⥘" "⥘" \lcBarStart #45 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #46 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #3 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "⥘" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }4 \lcBarStop #42 ##f \lcBarStart #47 #"sol" #1 "x" "x" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "x" }8 \lcBarStop #46 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lower #0.4 \fontsize #-3 "⥓⥎⥓" } }8 |
  \lcBarStop #43 ##f \lcBarStop #44 ##f \lcBarStop #45 ##f \lcBarStop #47 ##f \lcBarStart #48 #"fa" #0 "a" "a" \lcBarStart #49 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #50 #"sol" #0 "m" "m" \lcFaMax #2 \markup \overlay { "a" \lcBand #"sol" #0 "m" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "r" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #49 ##f \lcBarStop #50 ##f \lcBarStart #51 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBarStart #52 #"sol" #1 "v" "v" \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 "v" }8 \lcBarStop #48 ##f \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcBarStop #51 ##f \lcBarStart #53 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcFaMax #2 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }4 \lcBarStop #52 ##f \lcBarStart #54 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #55 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBarStart #56 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #53 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }8 \lcBarStop #56 ##f \lcBarStart #57 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBarStart #58 #"sol" #1 "v" "v" \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 "v" }8 \lcBarStop #54 ##f \lcFaMax #1 "✕"8 \lcBarStop #55 ##f \lcBarStop #57 ##f \lcBarStop #58 ##f \lcBarStart #59 #"fa" #2 "✕" "✕" \lcBarStart #60 #"sol" #1 "t" "t" \lcFaMax #3 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "t" \raise #6.4 "✕" }4 \lcBarStart #61 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #62 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #63 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcBarStop #60 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }8 \lcBarStop #59 ##f \lcBarStop #62 ##f \lcBarStart #64 #"sol" #1 "v" "v" \lcFaMax #3 \markup \overlay { \raise #3.2 "." \lcBand #"sol" #1 "v" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }4 |
  \lcBarStop #63 ##f \lcBarStart #65 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBarStart #66 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }4 \lcBarStop #64 ##f \lcBarStart #67 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #66 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }8 \lcBarStop #61 ##f \lcBarStop #65 ##f \lcBarStop #67 ##f \lcBarStart #68 #"fa" #0 "❟" "❟" \lcBarStart #69 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 "v" }4 \lcBarStart #70 #"fa" #1 "." "." \lcBarStart #71 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \raise #3.2 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStop #68 ##f \lcFaMax #1 "p"8 \lcBarStop #69 ##f \lcBarStop #71 ##f \lcBarStart #72 #"fa" #0 "a" "a" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStop #70 ##f \lcBarStart #73 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #74 #"sol" #0 "m" "m" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "m" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcBarStart #75 #"sol" #1 "r" "r" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }8 \lcBarStop #73 ##f \lcBarStop #74 ##f \lcBarStart #76 #"fa" #1 "⥒" "⥒" \lcBarStart #77 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 "⥒" }8 \lcBarStop #75 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "z" }16 \lcBarStop #72 ##f \lcBarStop #76 ##f \lcBarStop #77 ##f \lcBarStart #78 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBarStart #79 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { "p" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #1 "✕" }4 |
  \lcBarStart #80 #"fa" #0 "a" "a" \lcBarStart #81 #"sol" #1 "r" "r" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #1 "r" }8 \lcBarStop #79 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStop #78 ##f \lcBarStart #82 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 "." }4 \lcBarStop #80 ##f \lcBarStop #81 ##f \lcBarStart #83 #"fa" #0 "a" "a" \lcBarStart #84 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #85 #"sol" #1 "r" "r" \lcFaMax #2 \markup \overlay { "a" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "r" }4 \lcBarStop #82 ##f \lcBarStart #86 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBarStart #87 #"sol" #0 "m" "m" \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 "m" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }8 \lcBarStop #85 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "t" }8 \lcBarStop #83 ##f \lcBarStop #84 ##f \lcBarStop #86 ##f \lcBarStop #87 ##f \lcFaMax #3 \markup \overlay { "b" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 "a" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #2 "d" }1 |
  \lcBarStart #88 #"fa" #0 "✕" "✕" \lcBarStart #89 #"fa" #1 "." "." \lcBarStart #90 #"sol" #0 "✕" "✕" \lcFaMax #2 \markup \overlay { "✕" \lcBand #"sol" #0 "✕" \raise #3.2 "." }4 \lcBarStart #91 #"sol" #1 \markup \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lower #0.4 \fontsize #-3 "⥓⥎⥓" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lower #0.4 \fontsize #-3 "⥓⥎⥓" } }4 \lcBarStop #89 ##f \lcBarStop #90 ##f \lcBarStart #92 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }8 \lcBarStop #91 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #1 \concat { "v" \lower #0.4 \fontsize #-3 "⥎v⥎" } }4 \lcBarStop #88 ##f \lcBarStart #93 #"fa" #0 "✕" "✕" \lcBarStart #94 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #95 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "v" }4 \lcBarStop #92 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \concat { "." \lower #0.4 \fontsize #-3 "u.u" } }4 \lcBarStop #93 ##f \lcBarStop #94 ##f \lcBarStart #96 #"fa" #0 "a" "a" \lcBarStart #97 #"fa" #1 "." "." \lcBarStart #98 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 "." }4 \lcBarStop #95 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \concat { "r" \lower #0.4 \fontsize #-3 "trt" } }4 |
  \lcBarStop #96 ##f \lcBarStart #99 #"fa" #0 "❟" "❟" \lcBarStart #100 #"sol" #1 "r" "r" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #1 "r" }4 \lcBarStop #97 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lower #0.4 \fontsize #-3 "àoà" } }4 \lcBarStop #98 ##f \lcBarStop #99 ##f \lcBarStart #101 #"fa" #0 "✕" "✕" \lcBarStart #102 #"fa" #1 "a" "a" \lcBarStart #103 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #2 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 "a" }4 \lcBarStop #100 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \concat { "r" \lower #0.4 \fontsize #-3 "trt" } }4 \lcBarStop #101 ##f \lcBarStop #102 ##f \lcBarStart #104 #"fa" #0 "b" "b" \lcBarStart #105 #"sol" #1 "v" "v" \lcFaMax #2 \markup \overlay { "b" \raise #3.2 "a" \lcBand #"sol" #1 "v" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }8 \lcBarStop #103 ##f \lcBarStop #104 ##f \lcBarStop #105 ##f \lcBarStart #106 #"fa" #0 "é" "é" \lcBarStart #107 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBarStart #108 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }8 \lcBarStop #106 ##f \lcBarStart #109 #"fa" #0 "❟" "❟" \lcBarStart #110 #"fa" #1 "a" "a" \lcFaMax #2 \markup \overlay { "❟" \raise #3.2 "a" }8 \lcBarStop #107 ##f \lcBarStop #108 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStop #110 ##f \lcBarStart #111 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lower #0.4 \fontsize #-3 "m⥓m" } \raise #3.2 "." }8 \lcBarStop #109 ##f \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 |
  \lcBarStop #111 ##f \lcBarStart #112 #"fa" #0 "a" "a" \lcBarStart #113 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { "a" \lcBand #"sol" #0 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lower #0.4 \fontsize #-3 "m⥓m" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }4 \lcBarStart #114 #"sol" #1 "z" "z" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "z" }8 \lcBarStop #112 ##f \lcFaMax #1 \markup \overlay { \concat { "a" \lower #0.4 \fontsize #-3 "pap" } }16 \lcFaMax #1 "❟"16 \lcBarStop #113 ##f \lcBarStart #115 #"fa" #0 "é" "é" \lcBarStart #116 #"fa" #1 "p" "p" \lcBarStart #117 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 "p" }4 \lcBarStop #114 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }4 \lcBarStop #115 ##f \lcBarStop #116 ##f \lcBarStop #117 ##f \lcBarStart #118 #"fa" #0 "." "." \lcBarStart #119 #"sol" #0 "r" "r" \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #0 "r" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lower #0.4 \fontsize #-3 "èjè" } }4 \lcBarStart #120 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }4 \lcBarStop #118 ##f \lcBarStop #119 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #0 \concat { "r" \lower #0.4 \fontsize #-3 "trt" } }4 |
  \lcBarStart #121 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #122 #"sol" #0 "v" "v" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "v" }4 \lcBarStop #120 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lower #0.4 \fontsize #-3 "àoà" } }4 \lcBarStart #123 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \raise #3.2 "." }4 \lcBarStop #121 ##f \lcBarStop #122 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \concat { "v" \lower #0.4 \fontsize #-3 "⥎v⥎" } }4 \lcBarStart #124 #"fa" #0 "✕" "✕" \lcBarStart #125 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #126 #"sol" #1 "c" "c" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "c" }4 \lcBarStop #123 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }4 \lcBarStop #125 ##f \lcBarStart #127 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #128 #"sol" #0 "t" "t" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "t" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }4 \lcBarStop #124 ##f \lcBarStop #126 ##f \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #1 \concat { "c" \lower #0.4 \fontsize #-3 "zcz" } }4 |
  \lcBarStop #127 ##f \lcBarStart #129 #"fa" #0 "p" "p" \lcBarStart #130 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcFaMax #2 \markup \overlay { "p" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #1 "✕" }4 \lcBarStop #128 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" \lcBand #"sol" #1 "r" }4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \concat { "v" \lower #0.4 \fontsize #-3 "⥎v⥎" } \lcBand #"sol" #1 "t" }4 \lcBarStop #130 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 "." \lcBand #"sol" #1 "✕" }4 \lcBarStop #129 ##f \lcBarStart #131 #"fa" #0 "a" "a" \lcBarStart #132 #"sol" #0 "m" "m" \lcBarStart #133 #"sol" #1 "r" "r" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 "m" \lcBand #"sol" #1 "r" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }8 \lcBarStop #132 ##f \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \raise #6.4 "." }4 \lcBarStop #131 ##f \lcBarStop #133 ##f \lcFaMax #3 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 "✕" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }4 \lcFaMax #2 \markup \overlay { "⥘" \lcBand #"sol" #0 "v" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }4 |
  \lcBarStart #134 #"fa" #0 "a" "a" \lcBarStart #135 #"fa" #1 "✕" "✕" \lcBarStart #136 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #3 \markup \overlay { "a" \lcBand #"sol" #0 "t" \raise #3.2 "✕" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #135 ##f \lcBarStop #136 ##f \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 "v" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \raise #6.4 "." }4 \lcBarStart #137 #"fa" #1 "✕" "✕" \lcBarStart #138 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 "✕" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }8. \lcFaMax #3 \markup \overlay { \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcBarStop #137 ##f \lcBarStop #138 ##f \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \raise #6.4 "." }4 \lcBarStop #134 ##f \lcBarStart #139 #"fa" #0 "a" "a" \lcBarStart #140 #"fa" #1 "✕" "✕" \lcBarStart #141 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #142 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #4 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 "✕" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \raise #9.6 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }8. \lcFaMax #4 \markup \overlay { \raise #9.6 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcBarStop #140 ##f \lcBarStop #141 ##f \lcBarStop #142 ##f \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "v" \raise #6.4 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lower #0.4 \fontsize #-3 ".à." } }4 \lcBarStop #139 ##f \lcBarStart #143 #"fa" #0 "a" "a" \lcBarStart #144 #"fa" #1 "✕" "✕" \lcBarStart #145 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 "✕" \lcBand #"sol" #1 "t" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }16 \lcBarStop #144 ##f \lcBarStop #145 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "v" }4 |
  \lcBarStart #146 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #147 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "r" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }16 \lcBarStop #143 ##f \lcBarStop #147 ##f \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 "x" }4 \lcBarStop #146 ##f \lcFaMax #3 \markup \overlay { "a" \lcBand #"sol" #0 "m" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #2 "r" }1. |
  \lcBarStart #148 #"sol" #1 "v" "v" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }4 \lcBarStart #149 #"fa" #0 "✕" "✕" \lcBarStart #150 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStop #148 ##f \lcBarStart #151 #"sol" #1 "t" "t" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "t" }4 \lcBarStop #149 ##f \lcBarStop #150 ##f \lcBarStart #152 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcBarStart #153 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }4 \lcBarStop #151 ##f \lcBarStart #154 #"sol" #1 "r" "r" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }4 \lcBarStop #152 ##f \lcBarStop #153 ##f \lcBarStart #155 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "?" \super "⥓" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "?" \super "⥓" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "?" \super "⥓" } \lcBand #"sol" #0 "v" }8 \lcBarStop #154 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #1 "t" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }8 \lcBarStop #155 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStart #156 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }8 |
  \lcBarStart #157 #"sol" #1 "t" "t" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #1 "t" }8 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }8 \lcBarStop #157 ##f \lcBarStart #158 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBarStart #159 #"sol" #1 "✕" "✕" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #1 "✕" }8 \lcBarStop #156 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }8 \lcBarStop #158 ##f \lcBarStop #159 ##f \lcBarStart #160 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcBarStart #161 #"sol" #1 "r" "r" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcBand #"sol" #0 "t" \lcBand #"sol" #1 "r" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "d" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #160 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "?" \super "⥓" } \lcBand #"sol" #0 "d" }4 \lcBarStop #161 ##f \lcBarStart #162 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #163 #"sol" #1 "t" "t" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "t" }8 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }8 \lcBarStop #162 ##f \lcBarStart #164 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } }8 \lcBarStop #163 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStart #165 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcBarStop #164 ##f \lcBarStart #166 #"sol" #1 "t" "t" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lower #0.4 \fontsize #-3 "èjè" } \lcBand #"sol" #1 "t" }4 |
  \lcBarStop #165 ##f \lcBarStart #167 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #168 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcBarStart #169 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } }4 \lcBarStop #166 ##f \lcBarStart #170 #"sol" #1 \markup \concat { "l" \lower #0.4 \fontsize #-3 "rlr" } "l" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \concat { "l" \lower #0.4 \fontsize #-3 "rlr" } }8 \lcBarStop #168 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }8 \lcBarStop #167 ##f \lcBarStop #169 ##f \lcBarStart #171 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #172 #"sol" #0 "v" "v" \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "v" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } }16 \lcBarStop #170 ##f \lcBarStart #173 #"sol" #1 \markup \concat { "z" \lower #0.4 \fontsize #-3 "lzl" } "z" \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "?" \super "⥓" } \lcBand #"sol" #1 \concat { "z" \lower #0.4 \fontsize #-3 "lzl" } }4 \lcBarStop #171 ##f \lcBarStop #172 ##f \lcBarStart #174 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #175 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } }8 \lcBarStop #173 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }8 \lcBarStop #175 ##f \lcBarStart #176 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \concat { "r" \lower #0.4 \fontsize #-3 "trt" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }8 \lcBarStop #174 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "v" }8 \lcBarStart #177 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #176 ##f \lcBarStart #178 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "d" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcBarStop #177 ##f \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "t" }16 \lcBarStop #178 ##f \lcBarStart #179 #"sol" #1 "r" "r" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #1 "r" }4 |
  \lcBarStart #180 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #181 #"fa" #1 \markup \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lower #0.4 \fontsize #-3 "èjè" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \raise #3.2 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lower #0.4 \fontsize #-3 "èjè" } }8 \lcBarStop #179 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "d" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }4 \lcBarStop #180 ##f \lcBarStop #181 ##f \lcBarStart #182 #"fa" #0 "a" "a" \lcBarStart #183 #"sol" #0 "r" "r" \lcBarStart #184 #"sol" #1 "z" "z" \lcFaMax #2 \markup \overlay { "a" \lcBand #"sol" #0 "r" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 "z" }8 \lcBarStart #185 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #183 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 \lcBarStop #185 ##f \lcBarStart #186 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "d" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }8 \lcBarStart #187 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #186 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }16 \lcBarStop #182 ##f \lcBarStop #184 ##f \lcBarStop #187 ##f \lcBarStart #188 #"sol" #1 "c" "c" \lcFaMax #2 \markup \overlay { "." \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 "c" }8 \lcBarStart #189 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }8 \lcFaMax #3 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \raise #3.2 "." \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }8 \lcBarStop #189 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStop #188 ##f \lcBarStart #190 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #191 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcBarStart #192 #"sol" #1 "g" "g" \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcBand #"sol" #1 "g" }8 \lcBarStart #193 #"sol" #0 "t" "t" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 \lcBarStop #191 ##f \lcBarStop #192 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } \lcBand #"sol" #1 "c" }16 \lcBarStop #193 ##f \lcBarStart #194 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBarStart #195 #"sol" #0 "r" "r" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "r" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 "z" }8 \lcBarStart #196 #"sol" #1 "l" "l" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }16 \lcBarStop #195 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 |
  \lcBarStop #190 ##f \lcBarStop #196 ##f \lcBarStart #197 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #198 #"sol" #0 "v" "v" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "v" \lcBand #"sol" #1 "r" }8 \lcBarStop #194 ##f \lcBarStart #199 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #1 "l" }16 \lcBarStop #198 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #1 "z" }16 \lcBarStop #197 ##f \lcBarStop #199 ##f \lcBarStart #200 #"sol" #1 "c" "c" \lcFaMax #2 \markup \overlay { "." \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 "c" }4 \lcBarStart #201 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }4 \lcBarStop #200 ##f \lcBarStart #202 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 \concat { "c" \lower #0.4 \fontsize #-3 "⥕c⥕" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }8 \lcBarStop #201 ##f \lcBarStart #203 #"fa" #0 "a" "a" \lcBarStart #204 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #1 "⥕" }8 \lcBarStop #202 ##f \lcBarStart #205 #"sol" #1 "c" "c" \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #1 "c" }8 \lcBarStop #204 ##f \lcBarStart #206 #"sol" #0 "d" "d" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "d" \raise #3.2 "⥒" }8 \lcBarStop #205 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "⥕" }8 \lcBarStop #203 ##f \lcBarStart #207 #"fa" #0 "⥘" "⥘" \lcBarStart #208 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { "⥘" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "c" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "z" }16 \lcBarStop #206 ##f \lcBarStop #208 ##f \lcBarStart #209 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "t" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #1 "l" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" \lcBand #"sol" #1 "r" }16 |
  \lcBarStop #207 ##f \lcBarStart #210 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #211 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBarStart #212 #"sol" #1 "t" "t" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #1 "t" }8 \lcBarStop #209 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #211 ##f \lcBarStop #212 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 "." \lcBand #"sol" #1 "v" }16 \lcBarStart #213 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBarStart #214 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBarStart #215 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #210 ##f \lcBarStart #216 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"16 \lcBarStop #215 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #214 ##f \lcBarStop #216 ##f \lcBarStart #217 #"fa" #0 "a" "a" \lcBarStart #218 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcBarStop #213 ##f \lcBarStart #219 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \raise #3.2 "." }16 \lcBarStop #217 ##f \lcBarStop #218 ##f \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 "✕" }16 \lcBarStop #219 ##f \lcBarStart #220 #"fa" #0 "❟" "❟" \lcBarStart #221 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBarStart #222 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 "v" }8 \lcBarStart #223 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \raise #3.2 "." }8 \lcBarStop #220 ##f \lcBarStop #221 ##f \lcBarStop #222 ##f \lcBarStart #224 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #225 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBarStart #226 #"sol" #1 "t" "t" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBand #"sol" #1 "t" }8 \lcBarStop #223 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #225 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }4 \lcBarStop #224 ##f \lcBarStop #226 ##f \lcBarStart #227 #"fa" #0 "❟" "❟" \lcBarStart #228 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #229 #"fa" #2 "." "." \lcBarStart #230 #"sol" #1 "r" "r" \lcFaMax #3 \markup \overlay { "❟" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 "r" \raise #6.4 "." }4 \lcBarStart #231 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }4 |
  \lcBarStop #227 ##f \lcBarStop #228 ##f \lcBarStop #229 ##f \lcBarStop #230 ##f \lcBarStart #232 #"fa" #0 "❟" "❟" \lcBarStart #233 #"fa" #1 "." "." \lcBarStart #234 #"sol" #1 "r" "r" \lcFaMax #2 \markup \overlay { "❟" \raise #3.2 "." \lcBand #"sol" #1 "r" }4 \lcBarStop #231 ##f \lcBarStart #235 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStop #233 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcBarStop #232 ##f \lcBarStop #234 ##f \lcBarStart #236 #"fa" #0 "p" "p" \lcBarStart #237 #"sol" #1 "✕" "✕" \lcFaMax #2 \markup \overlay { "p" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "✕" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 "." }16 \lcBarStop #235 ##f \lcBarStart #238 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 \lcBarStop #236 ##f \lcBarStop #237 ##f \lcBarStop #238 ##f \lcBarStart #239 #"fa" #0 "a" "a" \lcBarStart #240 #"sol" #0 "v" "v" \lcBarStart #241 #"sol" #1 "z" "z" \lcFaMax #2 \markup \overlay { "a" \lcBand #"sol" #0 "v" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 "z" }8 \lcBarStart #242 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }8 \lcBarStop #240 ##f \lcBarStart #243 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #241 ##f \lcBarStop #242 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #1 "✕" }8 \lcBarStop #239 ##f \lcBarStart #244 #"fa" #0 "a" "a" \lcBarStart #245 #"fa" #1 \markup \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lower #0.4 \fontsize #-3 ".à." } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBarStart #246 #"sol" #1 "r" "r" \lcFaMax #2 \markup \overlay { "a" \raise #3.2 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lower #0.4 \fontsize #-3 ".à." } \lcBand #"sol" #1 "r" }8 \lcBarStop #243 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStart #247 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStop #245 ##f \lcBarStop #246 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "t" }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "v" }16 |
  \lcBarStart #248 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBarStart #249 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #247 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "m" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #244 ##f \lcBarStop #248 ##f \lcBarStart #250 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { "a" \lcBand #"sol" #0 "m" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }4 \lcBarStop #249 ##f \lcBarStart #251 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #2 "d" }4 \lcBarStop #250 ##f \lcBarStart #252 #"fa" #0 "p" "p" \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 "✕" \lcBand #"sol" #2 "t" }4 \lcBarStop #251 ##f \lcBarStart #253 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #254 #"sol" #1 "r" "r" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "r" }4 \lcBarStop #252 ##f \lcBarStart #255 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "ê" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStop #253 ##f \lcBarStop #254 ##f \lcBarStart #256 #"fa" #0 "p" "p" \lcBarStart #257 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBarStart #258 #"sol" #1 "✕" "✕" \lcFaMax #2 \markup \overlay { "p" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #1 "✕" }8 \lcBarStop #255 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcBarStart #259 #"sol" #0 "✕" "✕" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }8 \lcBarStop #256 ##f \lcBarStop #257 ##f \lcBarStop #258 ##f \lcFaMax #2 \markup \overlay { "a" \raise #3.2 "⥒" \lcBand #"sol" #1 "r" }8 |
  \lcBarStop #259 ##f \lcBarStart #260 #"fa" #0 "✕" "✕" \lcBarStart #261 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBarStart #262 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #1 "t" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }8 \lcBarStop #260 ##f \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #1 "✕" }4 \lcBarStop #262 ##f \lcBarStart #263 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #264 #"sol" #1 "r" "r" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "r" }4 \lcBarStop #261 ##f \lcBarStart #265 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lower #0.4 \fontsize #-3 "⥒à⥒" } }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcBarStop #263 ##f \lcBarStop #264 ##f \lcBarStop #265 ##f \lcFaMax #4 \markup \overlay { "b" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 "a" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #2 "r" \raise #9.6 "⥒" }1 |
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

