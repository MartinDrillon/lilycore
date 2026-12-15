\version "2.26.0"
global = {
  \time 4/4
  \repeat volta 2 {
    \partial 16*11
    s16*11 s1*2 \noPageBreak
    s1*3 \noPageBreak
    s16*5
  }
  \repeat volta 2 {
    s16*11 s1*2 \noPageBreak
    s1*2 \noPageBreak
    s1*2 s16*5 
  }
}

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
  "⥎"16 "t"16 "g"16 "n"16 "⥎"16 "c"16 "⥎"16 "d"16 \markup \overlay { "u" \raise #2.4 "⥕" }16 \markup \overlay { "⥘" \raise #2.4 "r" }16 \markup \overlay { "." \raise #2.4 "n" }16 |
  \lcBarStart #1 #1 \markup \concat { "n" \lower #0.4 \fontsize #-3 "gng" } "n" \markup \overlay { "é" \raise #2.4 \concat { "n" \lower #0.4 \fontsize #-3 "gng" } }16 "o"16 \lcBarStop #1 ##f \lcBarStart #2 #1 "⥎" "⥎" \markup \overlay { "j" \raise #2.4 "⥎" }16 "o"16 \lcBarStop #2 ##f \lcBarStart #3 #0 "e" "e" "e"16 \markup \overlay { \raise #2.4 "r" }16 \lcBarStop #3 ##f \lcBarStart #4 #0 "é" "é" \markup \overlay { "é" \raise #2.4 "l" }16 \markup \overlay { \raise #2.4 "g" }16 \lcBarStop #4 ##f \lcBarStart #5 #0 "b" "b" \markup \overlay { "b" \raise #2.4 "n" }16 \markup \overlay { \raise #2.4 "v" }16 \lcBarStop #5 ##f \lcBarStart #6 #0 "d" "d" \markup \overlay { "d" \raise #2.4 "⥕" }16 \markup \overlay { \raise #2.4 "v" }16 \lcBarStop #6 ##f \lcBarStart #7 #0 \markup \concat { "d" \lower #0.4 \fontsize #-3 "↹d↹" } "d" \markup \overlay { \concat { "d" \lower #0.4 \fontsize #-3 "↹d↹" } \raise #2.4 "r" }16 \markup \overlay { \raise #2.4 "l" }16 \lcBarStop #7 ##f \lcBarStart #8 #0 "é" "é" \markup \overlay { "é" \raise #2.4 "v" }16 \markup \overlay { \raise #2.4 "l" }16 |
  \lcBarStop #8 ##f \lcBarStart #9 #1 \markup \concat { "v" \lower #0.4 \fontsize #-3 "⥕v⥕" } "v" \markup \overlay { "d" \raise #2.4 \concat { "v" \lower #0.4 \fontsize #-3 "⥕v⥕" } }16 "é"16 \lcBarStop #9 ##f \lcBarStart #10 #1 "n" "n" \markup \overlay { "⥘" \raise #2.4 "n" }16 "é"16 \lcBarStop #10 ##f \lcBarStart #11 #0 "u" "u" "u"16 \markup \overlay { \raise #2.4 "⥎" }16 \lcBarStop #11 ##f \lcBarStart #12 #0 "d" "d" \markup \overlay { "d" \raise #2.4 "⥤" }16 \markup \overlay { \raise #2.4 "⥎" }16 \lcBarStop #12 ##f \lcBarStart #13 #0 "h" "h" \markup \overlay { "h" \raise #2.4 "z" }16 \markup \overlay { \raise #2.4 "⥤" }16 \lcBarStop #13 ##f \lcBarStart #14 #0 "d" "d" \markup \overlay { "d" \raise #2.4 "c" }16 \markup \overlay { \raise #2.4 "⥤" }16 \lcBarStop #14 ##f \lcBarStart #15 #0 "à" "à" \markup \overlay { "à" \raise #2.4 "h" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #15 ##f \lcBarStart #16 #0 "a" "a" \markup \overlay { "a" \raise #2.4 "s" }16 \markup \overlay { \raise #2.4 "⥤" }16 |
  \lcBarStop #16 ##f \lcBarStart #17 #1 \markup \concat { "t" \lower #0.4 \fontsize #-3 "⥎t⥎" } "t" \markup \overlay { "⥘" \raise #2.4 \concat { "t" \lower #0.4 \fontsize #-3 "⥎t⥎" } }16 "."16 \lcBarStop #17 ##f \lcBarStart #18 #1 "c" "c" \markup \overlay { "é" \raise #2.4 "c" }16 "."16 \lcBarStop #18 ##f "⥘"16 \markup \overlay { "é" \raise #2.4 "g" }16 \markup \overlay { "o" \raise #2.4 "n" }16 \markup \overlay { "é" \raise #2.4 "r" }16 \lcBarStart #19 #0 "u" "u" \markup \overlay { "u" \raise #2.4 "⥕" }16 \markup \overlay { \raise #2.4 "r" }16 \lcBarStop #19 ##f \lcBarStart #20 #0 "o" "o" \markup \overlay { "o" \raise #2.4 "n" }16 \markup \overlay { \raise #2.4 "⥕" }16 \lcBarStop #20 ##f \lcBarStart #21 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #2.4 "t" }16 \markup \overlay { \raise #2.4 "⥕" }16 \lcBarStop #21 ##f \lcBarStart #22 #0 "u" "u" \markup \overlay { "u" \raise #2.4 "⥎" }16 \markup \overlay { \raise #2.4 "⥕" }16 |
  \lcBarStop #22 ##f \markup \overlay { "o" \raise #2.4 \concat { "⥎" \lower #0.4 \fontsize #-3 "Ϟ⥎Ϟ" } }16 \markup \overlay { "⥘" \raise #2.4 "t" }16 \markup \overlay { "o" \raise #2.4 "s" }16 \markup \overlay { "u" \raise #2.4 "n" }16 \lcBarStart #23 #1 "r" "r" \markup \overlay { "j" \raise #2.4 "r" }16 "o"16 \lcBarStop #23 ##f \lcBarStart #24 #1 "z" "z" \markup \overlay { "é" \raise #2.4 "z" }16 "j"16 \lcBarStop #24 ##f \markup \overlay { "u" \raise #2.4 \concat { "z" \lower #0.4 \fontsize #-3 "6z6" } }16 \markup \overlay { "o" \raise #2.4 "⥎" }16 \markup \overlay { "u" \raise #2.4 "t" }16 \markup \overlay { "a" \raise #2.4 "s" }16 \lcBarStart #25 #1 "n" "n" \markup \overlay { "i" \raise #2.4 "n" }16 "a"16 \lcBarStop #25 ##f \lcBarStart #26 #1 "c" "c" \markup \overlay { "i" \raise #2.4 "c" }16 "e"16 |
  \lcBarStop #26 ##f \lcBarStart #27 #0 \markup \concat { "e" \lower #0.4 \fontsize #-3 "wew" } "e" \markup \overlay { \concat { "e" \lower #0.4 \fontsize #-3 "wew" } \raise #2.4 "h" }16 \markup \overlay { \raise #2.4 "s" }16 \lcBarStop #27 ##f \lcBarStart #28 #0 "o" "o" \markup \overlay { "o" \raise #2.4 "t" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #28 ##f \lcBarStart #29 #0 "e" "e" \markup \overlay { "e" \raise #2.4 "s" }16 \markup \overlay { \raise #2.4 "t" }16 \lcBarStop #29 ##f \lcBarStart #30 #0 "i" "i" \markup \overlay { "i" \raise #2.4 "⥎" }16 \markup \overlay { \raise #2.4 "Ϟ" }16 \lcBarStop #30 ##f \lcBarStart #31 #0 "a" "a" \markup \overlay { "a" \raise #2.4 "⥎" }16 \markup \overlay { \raise #2.4 "r" }16 \lcBarStop #31 ##f \lcBarStart #32 #0 "u" "u" \markup \overlay { "u" \raise #2.4 "l" }16 \markup \overlay { \raise #2.4 "s" }16 \lcBarStop #32 ##f \lcBarStart #33 #0 "o" "o" \markup \overlay { "o" \raise #2.4 "t" }16 \markup \overlay { \raise #2.4 "l" }16 \lcBarStop #33 ##f \lcBarStart #34 #0 "è" "è" \markup \overlay { "è" \raise #2.4 "n" }16 \markup \overlay { \raise #2.4 "k" }16 |
  \lcBarStop #34 ##f \lcBarStart #35 #1 \markup \concat { "i" \lower #0.4 \fontsize #-3 "eie" } "i" \markup \overlay { \raise #2.4 \concat { "i" \lower #0.4 \fontsize #-3 "eie" } \raise #4.8 "l" }16 \markup \overlay { \raise #4.8 "r" }16 \markup \overlay { \raise #4.8 "g" }16 \markup \overlay { \raise #4.8 "r" }16 \markup \overlay { "✕" \raise #4.8 "⥎" }16 \lcBarStop #35 ##f "l"16 "v"16 "l"16 \lcBarStart #36 #1 \markup \concat { "v" \lower #0.4 \fontsize #-3 "⥥v⥥" } "v" \markup \overlay { \raise #2.4 \concat { "v" \lower #0.4 \fontsize #-3 "⥥v⥥" } }16 "d"16 \lcBarStop #36 ##f \lcBarStart #37 #1 "n" "n" \markup \overlay { "à" \raise #2.4 "n" }16 "d"16 \lcBarStop #37 ##f \lcBarStart #38 #0 \markup \concat { "à" \lower #0.4 \fontsize #-3 "bàb" } "à" \markup \overlay { \concat { "à" \lower #0.4 \fontsize #-3 "bàb" } \raise #2.4 "v" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #38 ##f \lcBarStart #39 #0 "." "." \markup \overlay { "." \raise #2.4 "t" }16 \markup \overlay { \raise #2.4 "⥕" }16 |
  \lcBarStop #39 ##f \lcBarStart #40 #1 \markup \concat { "⥕" \lower #0.4 \fontsize #-3 "r⥕r" } "⥕" \markup \overlay { "à" \raise #2.4 \concat { "⥕" \lower #0.4 \fontsize #-3 "r⥕r" } }16 "."16 \lcBarStop #40 ##f \lcBarStart #41 #1 "s" "s" \markup \overlay { "o" \raise #2.4 "s" }16 "4"16 \lcBarStop #41 ##f \lcBarStart #42 #0 "é" "é" "é"16 \markup \overlay { \raise #2.4 "x" }16 \lcBarStop #42 ##f \lcBarStart #43 #0 "o" "o" \markup \overlay { "o" \raise #2.4 "v" }16 \markup \overlay { \raise #2.4 "ç" }16 \lcBarStop #43 ##f \lcBarStart #44 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #2.4 "l" }16 \markup \overlay { \raise #2.4 "r" }16 \lcBarStop #44 ##f \lcBarStart #45 #0 "e" "e" \markup \overlay { "e" \raise #2.4 "⥕" }16 \markup \overlay { \raise #2.4 "⥎" }16 \lcBarStop #45 ##f \lcBarStart #46 #0 "⥢" "⥢" \markup \overlay { "⥢" \raise #2.4 "z" }16 \markup \overlay { \raise #2.4 "⥕" }16 \lcBarStop #46 ##f \lcBarStart #47 #0 "a" "a" \markup \overlay { "a" \raise #2.4 "⥤" }16 \markup \overlay { \raise #2.4 "r" }16 |
  \lcBarStop #47 ##f \lcBarStart #48 #0 \markup \concat { "." \lower #0.4 \fontsize #-3 "⥘.⥘" } "." \markup \overlay { \concat { "." \lower #0.4 \fontsize #-3 "⥘.⥘" } \raise #2.4 "⥕" }16 \markup \overlay { \raise #2.4 "r" }16 \lcBarStop #48 ##f "⥕"16 "v"16 \lcBarStart #49 #1 "l" "l" \markup \overlay { "⥣" \raise #2.4 "l" }16 "é"16 \lcBarStop #49 ##f \lcBarStart #50 #1 "⥎" "⥎" \markup \overlay { "d" \raise #2.4 "⥎" }16 "u"16 \lcBarStop #50 ##f \markup \overlay { "." \raise #2.4 "⥤" }16 \markup \overlay { "é" \raise #2.4 "n" }16 \markup \overlay { "." \raise #2.4 "⥤" }16 \markup \overlay { "⥣" \raise #2.4 "n" }16 \markup \overlay { "o" \raise #2.4 "v" }16 \markup \overlay { "." \raise #2.4 "z" }16 \markup \overlay { "à" \raise #2.4 "v" }16 \markup \overlay { "a" \raise #2.4 "z" }16 |
  \markup \overlay { "⥘" \raise #2.4 "⥎" }16 \markup \overlay { "." \raise #2.4 "s" }16 \markup \overlay { "⥘" \raise #2.4 "⥎" }16 \markup \overlay { "o" \raise #2.4 "s" }16 \lcBarStart #51 #1 "⥕" "⥕" \markup \overlay { "u" \raise #2.4 "⥕" }16 "⥘"16 \lcBarStop #51 ##f \lcBarStart #52 #1 "c" "c" \markup \overlay { "4" \raise #2.4 "c" }16 "⥢"16 \lcBarStop #52 ##f \markup \overlay { "o" \raise #2.4 "z" }16 \markup \overlay { "⥘" \raise #2.4 "t" }16 \markup \overlay { "o" \raise #2.4 "z" }16 \markup \overlay { "u" \raise #2.4 "t" }16 \markup \overlay { "j" \raise #2.4 "r" }16 \markup \overlay { "o" \raise #2.4 "h" }16 \markup \overlay { "é" \raise #2.4 "r" }16 \markup \overlay { "e" \raise #2.4 "h" }16 |
  \lcBarStart #53 #0 "u" "u" \markup \overlay { "u" \raise #2.4 "c" }16 \markup \overlay { \raise #2.4 "⥎" }16 \lcBarStop #53 ##f \lcBarStart #54 #0 "a" "a" \markup \overlay { "a" \raise #2.4 "c" }16 \markup \overlay { \raise #2.4 "⥎" }16 \lcBarStop #54 ##f \lcBarStart #55 #0 "⥢" "⥢" \markup \overlay { "⥢" \raise #2.4 "n" }16 \markup \overlay { \raise #2.4 "⥕" }16 \lcBarStop #55 ##f \lcBarStart #56 #0 "q" "q" \markup \overlay { "q" \raise #2.4 "r" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #56 ##f \lcBarStart #57 #1 \markup \concat { "n" \lower #0.4 \fontsize #-3 "gng" } "n" \markup \overlay { "e" \raise #2.4 \concat { "n" \lower #0.4 \fontsize #-3 "gng" } }16 "é"16 "."16 \lcBarStop #57 ##f \markup \overlay { "é" \raise #2.4 "n" }16 \lcBarStart #58 #1 \markup \concat { "r" \lower #0.4 \fontsize #-3 "nrn" } "r" \markup \overlay { "⥘" \raise #2.4 \concat { "r" \lower #0.4 \fontsize #-3 "nrn" } }16 "é"16 "⥘"16 \lcBarStop #58 ##f \lcBarStart #59 #0 "é" "é" \markup \overlay { "é" \raise #2.4 "g" }32 \markup \overlay { \raise #2.4 "n" }32 |
  \lcBarStop #59 ##f \lcBarStart #60 #1 "r" "r" \markup \overlay { "j" \raise #2.4 "r" }16 "o"16 \lcBarStop #60 ##f \lcBarStart #61 #1 "⥎" "⥎" \markup \overlay { "é" \raise #2.4 "⥎" }16 "o"16 \lcBarStop #61 ##f \lcBarStart #62 #0 "a" "a" "a"16 \markup \overlay { \raise #2.4 "r" }16 \lcBarStop #62 ##f \lcBarStart #63 #0 "é" "é" \markup \overlay { "é" \raise #2.4 "⥥" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #63 ##f \lcBarStart #64 #1 \markup \concat { "l" \lower #0.4 \fontsize #-3 "vlv" } "l" \markup \overlay { "⥢" \raise #2.4 \concat { "l" \lower #0.4 \fontsize #-3 "vlv" } }16 "u"16 "."16 \lcBarStop #64 ##f \markup \overlay { "i" \raise #2.4 "l" }16 \lcBarStart #65 #1 \markup \concat { "m" \lower #0.4 \fontsize #-3 "lml" } "m" \markup \overlay { "e" \raise #2.4 \concat { "m" \lower #0.4 \fontsize #-3 "lml" } }16 "."16 "⥣"16 \lcBarStop #65 ##f \lcBarStart #66 #0 "u" "u" \markup \overlay { "u" \raise #2.4 "v" }32 \markup \overlay { \raise #2.4 "l" }32 |
  \lcBarStop #66 ##f \lcBarStart #67 #1 "ç" "ç" \markup \overlay { "q" \raise #2.4 "ç" }16 "u"16 "."16 \lcBarStop #67 ##f \markup \overlay { "⥘" \raise #2.4 "l" }16 \markup \overlay { "o" \raise #2.4 "v" }16 \markup \overlay { "u" \raise #2.4 "⥕" }16 \markup \overlay { "j" \raise #2.4 "r" }16 \markup \overlay { "i" \raise #2.4 "n" }16 \lcBarStart #68 #0 "e" "e" \markup \overlay { "e" \raise #2.4 \concat { "n" \lower #0.4 \fontsize #-3 "gng" } }16 \markup \overlay { \raise #2.4 "⥎" }16 \lcBarStop #68 ##f \lcBarStart #69 #0 "y" "y" \markup \overlay { "y" \raise #2.4 "n" }16 \markup \overlay { \raise #2.4 "c" }16 \lcBarStop #69 ##f \lcBarStart #70 #0 "q" "q" \markup \overlay { "q" \raise #2.4 "h" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #70 ##f \lcBarStart #71 #0 "e" "e" \markup \overlay { "e" \raise #2.4 "z" }16 \markup \overlay { \raise #2.4 "g" }16 |
  \lcBarStop #71 ##f \lcBarStart #72 #1 \markup \concat { "o" \lower #0.4 \fontsize #-3 "uou" } "o" \markup \overlay { \raise #2.4 \concat { "o" \lower #0.4 \fontsize #-3 "uou" } \raise #4.8 "n" }16 \markup \overlay { \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "c" }16 \markup \overlay { \raise #4.8 "⥎" }16 \markup \overlay { "p" \raise #4.8 "d" }16 \lcBarStop #72 ##f
}

parolesBas = \lyricmode {
  % Remplis ici les paroles alignées sur la main gauche (clef de fa)
}

\score {
  \context PianoStaff <<
    \new Staff = "haut" <<
      \global
      { s16*11^\markup { \null \translate #'(-4 . 2) \italic Légèrement }
        s1*5 s16*5 s4_\markup \italic \large "Reprise" }
      \new Voice = "mainDroite" {
        \clef treble
        a'16 b' cis'' d'' a' f' a' d' f'' e'' d'' |
        cis''8-\prall a' r16 e'' a'' cis'' d'' g'' f'' g'' e'' a'' g'' a'' |
        f''8-\prall d'' r16 a' bes' a' g' bes' f' bes' e' d'' c'' bes' |
        a'8-\prall f' r16 cis'' d'' e'' f'' e'' d'' f'' b' f'' a' f'' |
        gis'-\prall b' c'' d'' e''8 g'8 ( fis'16 )-\prall a'16 b' c'' d''8 f'8 |
        e'16 c'' b' d'' c'' b' a' gis' a' e'' a'' c'' b' a'' d'' gis'' |
        a'' e'' cis'' e'' a' a'' g'' a'' fis''8-\prall d'' g''16 d'' b' f''16 |
        e''8-\prall c'' r16 c''' g'' bes'' a'' e'' f'' a' g' f'' bes' e'' |
        f'' e'' f'' g'' a''8 a' bes'16 d'' bes' d'' g'' g' g'' g' |
        a' c'' a' c'' f''8 f' g'16 b' g' b' e'' e' e'' e' |
        f' a' f' a' d'' f'' e'' d'' cis''8.(-\prall d''16 d''8.-\prall cis''32 d'') |
        e''8 a' r16 e'' fis'' d'' g''8.(-\prall a''16 a''8.-\prall g''32 a'') |
        bes''8. a''16 g'' f'' e'' d'' cis''-\prall a' d'' f' e' d'' g' cis'' |
        d'' a' f' a' d'
      }
    >>
    \new Lyrics { \parolesAuto }

    \new Staff = "bas" <<
      \global
      \new Voice = "mainGauche" {
        \clef bass
        r16 r8 r4 r16 d f g |
        a e cis e a,8 a b d'( cis')-\prall a |
        d'16 a f a d8 d' e' d' c' c |
        f16 g a g f a e a d8 e f d |
        e16 f e d cis e a cis d e d c b, c b, a, |
        gis,8-\prall e a, b, c d e e, |
        a,4-\prall ~ <a, a,,>16 r16 r8 r16 d' c' d' b8-\prall g |
        c'16 g e bes a8 e f a, bes, c |
        f-\prall r8 fis16 a d' d g a g fis e g c' c |
        f g f e d f bes bes, e f e d cis e a a, |
        d8 c bes, g, a,16 a g a f a f a |
        cis e a e c8 a bes,16 d g b, a, g fis d |
        g, d g f e d cis b, a,8 f, g, a, |
        d4-\prall ~ <d d,>16 
      }
    >>
    \new Lyrics \lyricsto "mainGauche" { \parolesBas }
  >>
  \header {
    piece = "Allemande"
    titre = "Allemande"
    breakbefore = ##t
  }
  \layout {
  %%  indent = 3.0\cm 
  }
  \midi { \tempo 4 = 80 }
}