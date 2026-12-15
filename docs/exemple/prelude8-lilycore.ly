\version "2.26.0"

global = {
  \time 6/8
  \key e \minor
  \override Staff.NoteCollision.merge-differently-dotted = ##t
  s2.*2 \break
  s2.*3 \break
  s2.*3 \break
  s2.*3 \break
  s2.*2 s4. \bar "" \break
  s4. s2.*2 \pageBreak
  s2.*3 \break
  s2.*3 \break
  s2.*3 \break
  s2.*3 \break
  s2.*3 \bar "|."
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
  \lcBarStart #1 #1 "o" "o" \markup \overlay { \raise #2.4 "o" }16 \markup \overlay { \raise #4.8 "z" }16 \lcBarStart #2 #0 "è" "è" \markup \overlay { "è" \raise #4.8 "c" }16 \markup \overlay { \raise #4.8 "z" }16 \lcBarStop #1 ##f \lcBarStart #3 #1 "o" "o" \markup \overlay { \raise #2.4 "o" \raise #4.8 "h" }16 \markup \overlay { \raise #4.8 "z" }16 \lcBarStop #2 ##f \lcBarStop #3 ##f \lcBarStart #4 #1 "⥘" "⥘" \markup \overlay { \raise #2.4 "⥘" \raise #4.8 \concat { "h" \lower #0.4 \fontsize #-3 "❜h❜" } }16 \markup \overlay { \raise #4.8 "c" }16 \lcBarStart #5 #0 "y" "y" \markup \overlay { "y" \raise #4.8 "h" }16 \markup \overlay { \raise #4.8 "c" }16 \lcBarStop #4 ##f \lcBarStart #6 #1 "⥘" "⥘" \markup \overlay { \raise #2.4 "⥘" \raise #4.8 "❜" }16 \markup \overlay { \raise #4.8 "c" }16 |
  \lcBarStop #5 ##f \lcBarStop #6 ##f \lcBarStart #7 #1 "." "." \markup \overlay { \raise #2.4 "." \raise #4.8 "b" }16 \markup \overlay { \raise #4.8 "t" }16 \lcBarStart #8 #0 "q" "q" \markup \overlay { "q" \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "t" }16 \lcBarStop #7 ##f \lcBarStart #9 #1 "." "." \markup \overlay { \raise #2.4 "." \raise #4.8 "h" }16 \markup \overlay { \raise #4.8 "t" }16 \lcBarStop #8 ##f \lcBarStop #9 ##f \lcBarStart #10 #0 "é" "é" \markup \overlay { "é" \raise #2.4 "s" }16 \markup \overlay { \raise #2.4 "t" }16 \lcBarStop #10 ##f \lcBarStart #11 #1 "b" "b" \markup \overlay { \raise #2.4 "b" \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "z" }16 \lcBarStart #12 #0 "i" "i" \markup \overlay { "i" \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "c" }16 |
  \lcBarStop #11 ##f \lcBarStop #12 ##f \lcBarStart #13 #1 "z" "z" \markup \overlay { "o" \raise #2.4 "z" }16 "h"16 \lcBarStop #13 ##f "d"16 "h"16 \lcBarStart #14 #1 "t" "t" \lcBarStart #15 #2 "v" "v" \markup \overlay { "b" \raise #2.4 "t" \raise #4.8 "v" }16 "d"16 \lcBarStop #14 ##f \lcBarStop #15 ##f \lcBarStart #16 #1 "t" "t" \lcBarStart #17 #2 "v" "v" \markup \overlay { \concat { "d" \lower #0.4 \fontsize #-3 "↹d↹" } \raise #2.4 "t" \raise #4.8 "v" }16 "c"16 \lcBarStop #16 ##f \lcBarStop #17 ##f "h"16 "c"16 \lcBarStart #18 #1 "⥎" "⥎" \lcBarStart #19 #2 "⥕" "⥕" \markup \overlay { "↹" \raise #2.4 "⥎" \raise #4.8 "⥕" }16 "h"16 |
  \lcBarStop #18 ##f \lcBarStop #19 ##f \lcBarStart #20 #1 "⥎" "⥎" \lcBarStart #21 #2 "⥕" "⥕" \markup \overlay { \concat { "h" \lower #0.4 \fontsize #-3 "❜h❜" } \raise #2.4 "⥎" \raise #4.8 "⥕" }16 "b"16 \lcBarStop #20 ##f \lcBarStop #21 ##f "↹"16 "❜"16 \lcBarStart #22 #0 "h" "h" "h"16 \lcBarStart #23 #1 "z" "z" \markup \overlay { \raise #2.4 "z" }16 \lcBarStop #22 ##f \lcBarStart #24 #0 "d" "d" \lcBarStart #25 #2 "t" "t" \markup \overlay { "d" \raise #4.8 "t" }16 \lcBarStop #23 ##f \lcBarStart #26 #1 "c" "c" \markup \overlay { \raise #2.4 "c" }16 \lcBarStop #24 ##f \lcBarStart #27 #0 \markup \concat { "d" \lower #0.4 \fontsize #-3 "↹d↹" } "d" \markup \overlay { \concat { "d" \lower #0.4 \fontsize #-3 "↹d↹" } }8 \lcBarStop #25 ##f \lcBarStop #26 ##f \lcBarStart #28 #1 "h" "h" \markup \overlay { \raise #2.4 "h" \raise #4.8 "t" }16 \markup \overlay { \raise #4.8 "⥎" }16 |
  \lcBarStop #27 ##f \lcBarStop #28 ##f \lcBarStart #29 #0 "b" "b" \markup \overlay { "b" \raise #2.4 "❜" \raise #4.8 "t" }16 \markup \overlay { \raise #2.4 "n" }16 \markup \overlay { \raise #2.4 "s" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #29 ##f \lcBarStart #30 #0 "i" "i" \lcBarStart #31 #1 "b" "b" \markup \overlay { "i" \raise #2.4 "b" \raise #4.8 "c" }16 \markup \overlay { \raise #4.8 "⥎" }16 \lcBarStop #30 ##f \lcBarStop #31 ##f \lcBarStart #32 #1 \markup \concat { "⥎" \lower #0.4 \fontsize #-3 "Ϟ⥎Ϟ" } "⥎" \markup \overlay { "o" \raise #2.4 \concat { "⥎" \lower #0.4 \fontsize #-3 "Ϟ⥎Ϟ" } }16 "h"16 "d"16 "h"16 \lcBarStart #33 #2 "t" "t" \markup \overlay { "o" \raise #4.8 "t" }16 "h"16 |
  \lcBarStop #32 ##f \lcBarStop #33 ##f \lcBarStart #34 #1 "é" "é" \markup \overlay { \raise #2.4 "é" \raise #4.8 "⥎" \raise #7.2 "s" }16 \markup \overlay { \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "z" }16 \markup \overlay { \raise #4.8 "⥎" }16 \lcBarStart #35 #0 "e" "e" \markup \overlay { "e" \raise #4.8 "h" }16 \markup \overlay { \raise #4.8 "z" }16 \lcBarStop #34 ##f \lcBarStop #35 ##f \lcBarStart #36 #1 \markup \concat { "z" \lower #0.4 \fontsize #-3 "czc" } "z" \markup \overlay { "u" \raise #2.4 \concat { "z" \lower #0.4 \fontsize #-3 "czc" } }16 "d"16 "à"16 "d"16 \lcBarStart #37 #2 "⥎" "⥎" \markup \overlay { "u" \raise #4.8 "⥎" }16 "d"16 |
  \lcBarStop #36 ##f \lcBarStop #37 ##f \lcBarStart #38 #1 "." "." \markup \overlay { \raise #2.4 "." \raise #4.8 "z" \raise #7.2 "t" }16 \markup \overlay { \raise #4.8 "v" }16 \lcBarStart #39 #0 "i" "i" \markup \overlay { "i" \raise #4.8 "⥕" }16 \markup \overlay { \raise #4.8 "v" }16 \lcBarStop #39 ##f \lcBarStart #40 #0 "q" "q" \markup \overlay { "q" \raise #4.8 "n" }16 \markup \overlay { \raise #4.8 "⥥" }16 \lcBarStop #40 ##f \lcBarStart #41 #0 "a" "a" \markup \overlay { "a" \raise #4.8 "r" }16 \markup \overlay { \raise #4.8 "n" }16 \lcBarStop #38 ##f \lcBarStop #41 ##f \lcBarStart #42 #0 "u" "u" \markup \overlay { "u" \raise #2.4 "s" }16 \markup \overlay { \raise #2.4 "t" }16 \lcBarStop #42 ##f \lcBarStart #43 #0 "o" "o" \markup \overlay { "o" \raise #2.4 "⥎" }16 \markup \overlay { \raise #2.4 "z" }16 |
  \lcBarStop #43 ##f \markup \overlay { "u" \raise #2.4 \concat { "z" \lower #0.4 \fontsize #-3 "czc" } }16 \markup \overlay { "o" \raise #2.4 "h" }16 \markup \overlay { "⥘" \raise #2.4 "d" }16 \markup \overlay { "u" \raise #2.4 "✕" }16 \lcBarStart #44 #1 "." "." \lcBarStart #45 #2 "b" "b" \markup \overlay { \raise #2.4 "." \raise #4.8 "b" }16 \lcBarStart #46 #3 "d" "d" \markup \overlay { \raise #7.2 "d" }16 \lcBarStart #47 #0 "a" "a" \lcBarStart #48 #4 "z" "z" \markup \overlay { "a" \raise #9.6 "z" }16 \lcBarStop #45 ##f \lcBarStart #49 #2 "b" "b" \markup \overlay { \raise #4.8 "b" }16 \lcBarStop #44 ##f \lcBarStop #47 ##f \lcBarStart #50 #1 "u" "u" \markup \overlay { \raise #2.4 "u" }16 \lcBarStop #49 ##f \lcBarStart #51 #2 "b" "b" \markup \overlay { \raise #4.8 "b" }16 \lcBarStop #46 ##f \lcBarStop #48 ##f \lcBarStart #52 #0 "p" "p" \markup \overlay { "p" \raise #7.2 "z" }16 \markup \overlay { \raise #7.2 "c" }16 |
  \lcBarStop #50 ##f \lcBarStop #51 ##f \lcBarStop #52 ##f \lcBarStart #53 #0 "q" "q" \markup \overlay { "q" \raise #2.4 "b" \raise #4.8 "z" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #53 ##f \lcBarStart #54 #0 "." "." \markup \overlay { "." \raise #2.4 "s" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStart #55 #1 "b" "b" \markup \overlay { \raise #2.4 "b" \raise #4.8 "t" }16 \markup \overlay { \raise #4.8 "n" }16 \lcBarStop #54 ##f \lcBarStop #55 ##f \lcBarStart #56 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #2.4 "⥎" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStart #57 #1 "é" "é" \markup \overlay { \raise #2.4 "é" \raise #4.8 "g" }16 \markup \overlay { \raise #4.8 "n" }16 \lcBarStop #57 ##f \lcBarStart #58 #1 "d" "d" \markup \overlay { \raise #2.4 "d" \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "n" }16 |
  \lcBarStop #56 ##f \lcBarStop #58 ##f \lcBarStart #59 #0 "o" "o" \markup \overlay { "o" \raise #2.4 "z" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #59 ##f \lcBarStart #60 #0 "h" "h" \markup \overlay { "h" \raise #2.4 "g" }16 \markup \overlay { \raise #2.4 "r" }16 \lcBarStop #60 ##f \lcBarStart #61 #0 "↹" "↹" \markup \overlay { "↹" \raise #2.4 "⥎" }16 \markup \overlay { \raise #2.4 "z" }16 \lcBarStop #61 ##f \lcBarStart #62 #0 "d" "d" \lcBarStart #63 #2 "c" "c" \markup \overlay { "d" \raise #4.8 "c" }16 \lcBarStart #64 #3 "n" "n" \markup \overlay { \raise #7.2 "n" }16 \lcBarStop #62 ##f \lcBarStart #65 #1 "é" "é" \markup \overlay { \raise #2.4 "é" }16 \lcBarStop #63 ##f \lcBarStart #66 #2 "h" "h" \markup \overlay { \raise #4.8 "h" }16 \lcBarStop #64 ##f \lcBarStart #67 #0 "e" "e" \markup \overlay { "e" \raise #7.2 "n" }16 \markup \overlay { \raise #7.2 "g" }16 |
  \lcBarStop #65 ##f \lcBarStop #66 ##f \lcBarStop #67 ##f \lcBarStart #68 #1 "c" "c" \lcBarStart #69 #2 "n" "n" \markup \overlay { "u" \raise #2.4 "c" \raise #4.8 "n" }16 "d"16 \lcBarStop #68 ##f \lcBarStop #69 ##f "↹"16 "d"16 \lcBarStart #70 #1 "⥎" "⥎" \lcBarStart #71 #2 "⥕" "⥕" \markup \overlay { "u" \raise #2.4 "⥎" \raise #4.8 "⥕" }16 "d"16 \lcBarStop #70 ##f \lcBarStop #71 ##f \lcBarStart #72 #1 "Ϟ" "Ϟ" \lcBarStart #73 #2 "⥕" "⥕" \markup \overlay { "o" \raise #2.4 "Ϟ" \raise #4.8 "⥕" }16 "↹"16 \lcBarStop #72 ##f \lcBarStop #73 ##f "b"16 "↹"16 \lcBarStart #74 #1 "Ϟ" "Ϟ" \lcBarStart #75 #2 "r" "r" \markup \overlay { "?" \raise #2.4 "Ϟ" \raise #4.8 "r" }16 "b"16 |
  \lcBarStop #74 ##f \lcBarStop #75 ##f \lcBarStart #76 #0 "⥘" "⥘" \lcBarStart #77 #1 "4" "4" \markup \overlay { "⥘" \raise #2.4 "4" \raise #4.8 "c" \raise #7.2 "r" }16 \markup \overlay { \raise #4.8 "n" }16 \lcBarStart #78 #2 "↹" "↹" \markup \overlay { \raise #4.8 "↹" \raise #7.2 "g" }16 \markup \overlay { \raise #7.2 "r" }16 \lcBarStop #76 ##f \lcBarStop #77 ##f \lcBarStop #78 ##f \lcBarStart #79 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #2.4 \concat { "r" \lower #0.4 \fontsize #-3 "nrn" } }16 \markup \overlay { \raise #2.4 "g" }16 \lcBarStop #79 ##f \lcBarStart #80 #0 "b" "b" \lcBarStart #81 #2 "n" "n" \markup \overlay { "b" \raise #4.8 "n" }16 \lcBarStart #82 #1 "c" "c" \markup \overlay { \raise #2.4 "c" }16 \lcBarStop #80 ##f \lcBarStop #81 ##f \lcBarStart #83 #0 "é" "é" \lcBarStart #84 #2 "g" "g" \markup \overlay { "é" \raise #4.8 "g" }16 \lcBarStop #82 ##f \lcBarStart #85 #1 "c" "c" \markup \overlay { \raise #2.4 "c" }16 \lcBarStop #83 ##f \lcBarStop #84 ##f \lcBarStart #86 #0 "." "." \lcBarStart #87 #2 "t" "t" \markup \overlay { "." \raise #4.8 "t" }16 \lcBarStop #85 ##f \markup \overlay { \raise #2.4 "h" }16 |
  \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStart #88 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #2.4 "c" \raise #4.8 "⥤" }16 \markup \overlay { \raise #2.4 "⥕" }16 \lcBarStop #88 ##f \lcBarStart #89 #0 "d" "d" \markup \overlay { "d" \raise #2.4 "r" }16 \markup \overlay { \raise #2.4 "⥕" }16 \lcBarStop #89 ##f \lcBarStart #90 #0 "b" "b" \markup \overlay { "b" \raise #2.4 "t" }16 \markup \overlay { \raise #2.4 "⥕" }16 \lcBarStop #90 ##f \lcBarStart #91 #0 "o" "o" \markup \overlay { "o" \raise #2.4 "k" }16 \markup \overlay { \raise #2.4 "k" }16 \lcBarStop #91 ##f \lcBarStart #92 #0 "h" "h" \markup \overlay { "h" \raise #2.4 "⥕" }16 \markup \overlay { \raise #2.4 "k" }16 \lcBarStop #92 ##f \lcBarStart #93 #0 "↹" "↹" \markup \overlay { "↹" \raise #2.4 "g" }16 \markup \overlay { \raise #2.4 "k" }16 |
  \lcBarStop #93 ##f \lcBarStart #94 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #2.4 "ç" }16 \markup \overlay { \raise #2.4 "⥕" }16 \lcBarStop #94 ##f \lcBarStart #95 #0 "c" "c" \markup \overlay { "c" \raise #2.4 "k" }16 \markup \overlay { \raise #2.4 "ç" }16 \lcBarStop #95 ##f \lcBarStart #96 #0 "d" "d" \markup \overlay { "d" \raise #2.4 "m" }16 \markup \overlay { \raise #2.4 "⥕" }16 \lcBarStop #96 ##f \lcBarStart #97 #0 "h" "h" \markup \overlay { "h" \raise #2.4 "r" }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #97 ##f \lcBarStart #98 #1 "c" "c" \markup \overlay { \raise #2.4 "c" \raise #4.8 "n" }16 \markup \overlay { \raise #4.8 "g" }16 \lcBarStart #99 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #4.8 "t" }16 \markup \overlay { \raise #4.8 "⥤" }16 |
  \grace { \lcBarStop #98 ##t \lcBarStop #99 ##t \skip 8 } \lcBarStart #100 #1 "t" "t" \markup \overlay { "b" \raise #2.4 "t" }16 "b"16 \lcBarStop #100 ##f "é"16 "b"16 \lcBarStart #101 #1 "c" "c" \lcBarStart #102 #2 "n" "n" \markup \overlay { "⥘" \raise #2.4 "c" \raise #4.8 "n" }16 "é"16 \lcBarStop #101 ##f \lcBarStop #102 ##f \lcBarStart #103 #0 "?" "?" \markup \overlay { "?" \raise #2.4 "h" \raise #4.8 "n" }16 \markup \overlay { \raise #2.4 "t" }16 \lcBarStop #103 ##f \lcBarStart #104 #1 "o" "o" \markup \overlay { \raise #2.4 "o" \raise #4.8 "Ϟ" }16 \markup \overlay { \raise #4.8 "t" }16 \lcBarStart #105 #0 "è" "è" \markup \overlay { "è" \raise #4.8 "h" }16 \markup \overlay { \raise #4.8 "t" }16 |
  \lcBarStop #104 ##f \lcBarStop #105 ##f \lcBarStart #106 #1 "h" "h" \lcBarStart #107 #2 "s" "s" \markup \overlay { "e" \raise #2.4 "h" \raise #4.8 "s" }16 "é"16 \lcBarStop #106 ##f \lcBarStop #107 ##f "."16 "é"16 \lcBarStart #108 #1 "h" "h" \lcBarStart #109 #2 "s" "s" \markup \overlay { "o" \raise #2.4 "h" \raise #4.8 "s" }16 "."16 \lcBarStop #108 ##f \lcBarStop #109 ##f \lcBarStart #110 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #2.4 "d" \raise #4.8 "s" }16 \markup \overlay { \raise #2.4 "⥎" }16 \lcBarStop #110 ##f \lcBarStart #111 #1 "u" "u" \markup \overlay { \raise #2.4 "u" \raise #4.8 "c" }16 \markup \overlay { \raise #4.8 "⥎" }16 \lcBarStart #112 #0 "p" "p" \markup \overlay { "p" \raise #4.8 "d" }16 \markup \overlay { \raise #4.8 "n" }16 |
  \lcBarStop #111 ##f \lcBarStop #112 ##f \lcBarStart #113 #1 \markup \concat { "s" \lower #0.4 \fontsize #-3 "tst" } "s" \markup \overlay { "q" \raise #2.4 \concat { "s" \lower #0.4 \fontsize #-3 "tst" } }16 "."16 \lcBarStop #113 ##f \lcBarStart #114 #1 "z" "z" \markup \overlay { "o" \raise #2.4 "z" }16 "."16 \lcBarStop #114 ##f \lcBarStart #115 #1 "h" "h" \markup \overlay { "j" \raise #2.4 "h" }16 "o"16 \lcBarStop #115 ##f \lcBarStart #116 #1 "g" "g" \markup \overlay { "e" \raise #2.4 "g" }16 "é"16 \lcBarStop #116 ##f \lcBarStart #117 #1 "⥎" "⥎" \markup \overlay { "⥘" \raise #2.4 "⥎" }16 "é"16 \lcBarStop #117 ##f \lcBarStart #118 #1 "c" "c" \markup \overlay { "❟" \raise #2.4 "c" }16 "⥘"16 |
  \lcBarStop #118 ##f \lcBarStart #119 #1 "f" "f" \markup \overlay { "i" \raise #2.4 "f" }16 "b"16 \lcBarStop #119 ##f \lcBarStart #120 #1 "t" "t" \markup \overlay { "." \raise #2.4 "t" }16 "b"16 \lcBarStop #120 ##f \lcBarStart #121 #1 "z" "z" \markup \overlay { "o" \raise #2.4 "z" }16 "."16 \lcBarStop #121 ##f \lcBarStart #122 #0 "a" "a" \markup \overlay { "a" \raise #2.4 "r" }16 \markup \overlay { \raise #2.4 "f" }16 \lcBarStop #122 ##f \lcBarStart #123 #0 "o" "o" \markup \overlay { "o" \raise #2.4 "r" }16 \markup \overlay { \raise #2.4 "v" }16 \lcBarStart #124 #1 "é" "é" \markup \overlay { \raise #2.4 "é" \raise #4.8 "⥕" }16 \markup \overlay { \raise #4.8 "r" }16 |
  \lcBarStop #123 ##f \lcBarStop #124 ##f \lcBarStart #125 #0 "i" "i" \markup \overlay { "i" \raise #2.4 \concat { "r" \lower #0.4 \fontsize #-3 "frf" } }16 \markup \overlay { \raise #2.4 "⥕" }16 \lcBarStop #125 ##f \lcBarStart #126 #1 "b" "b" \markup \overlay { \raise #2.4 "b" \raise #4.8 "r" }16 \markup \overlay { \raise #4.8 "⥕" }16 \lcBarStart #127 #0 "é" "é" \markup \overlay { "é" \raise #4.8 "f" }16 \markup \overlay { \raise #4.8 "⥕" }16 \lcBarStop #127 ##f \lcBarStart #128 #0 "?" "?" \markup \overlay { "?" \raise #4.8 "m" }16 \markup \overlay { \raise #4.8 "t" }16 \lcBarStop #126 ##f \lcBarStart #129 #1 "b" "b" \markup \overlay { \raise #2.4 "b" \raise #4.8 "r" }16 \markup \overlay { \raise #4.8 "f" }16 \lcBarStop #128 ##f \lcBarStart #130 #0 "o" "o" \markup \overlay { "o" \raise #4.8 "r" }16 \markup \overlay { \raise #4.8 "f" }16 |
  \lcBarStop #129 ##f \lcBarStop #130 ##f \lcBarStart #131 #0 "e" "e" \markup \overlay { "e" \raise #2.4 \concat { "n" \lower #0.4 \fontsize #-3 "gng" } }16 \markup \overlay { \raise #2.4 "r" }16 \lcBarStop #131 ##f \lcBarStart #132 #1 "é" "é" \markup \overlay { \raise #2.4 "é" \raise #4.8 "n" }16 \markup \overlay { \raise #4.8 "r" }16 \lcBarStart #133 #0 "." "." \markup \overlay { "." \raise #4.8 "g" }16 \markup \overlay { \raise #4.8 "r" }16 \lcBarStop #133 ##f \lcBarStart #134 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #4.8 "l" }16 \markup \overlay { \raise #4.8 "⥎" }16 \lcBarStop #132 ##f \lcBarStart #135 #1 "é" "é" \markup \overlay { \raise #2.4 "é" \raise #4.8 "n" }16 \markup \overlay { \raise #4.8 "g" }16 \lcBarStop #134 ##f \lcBarStart #136 #0 "u" "u" \markup \overlay { "u" \raise #4.8 "n" }16 \markup \overlay { \raise #4.8 "g" }16 |
  \lcBarStop #135 ##f \lcBarStop #136 ##f \lcBarStart #137 #0 "q" "q" \markup \overlay { "q" \raise #2.4 \concat { "s" \lower #0.4 \fontsize #-3 "tst" } }16 \markup \overlay { \raise #2.4 "n" }16 \lcBarStop #137 ##f \lcBarStart #138 #1 "." "." \markup \overlay { \raise #2.4 "." \raise #4.8 "g" }16 \markup \overlay { \raise #4.8 "n" }16 \lcBarStart #139 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #4.8 "t" }16 \markup \overlay { \raise #4.8 "n" }16 \lcBarStop #139 ##f \lcBarStart #140 #0 "o" "o" \markup \overlay { "o" \raise #4.8 "v" }16 \markup \overlay { \raise #4.8 "z" }16 \lcBarStop #138 ##f \lcBarStart #141 #1 "." "." \markup \overlay { \raise #2.4 "." \raise #4.8 "s" }16 \markup \overlay { \raise #4.8 "t" }16 \lcBarStop #140 ##f \lcBarStart #142 #0 "a" "a" \markup \overlay { "a" \raise #4.8 "s" }16 \markup \overlay { \raise #4.8 "t" }16 |
  \lcBarStop #141 ##f \lcBarStop #142 ##f \lcBarStart #143 #0 "y" "y" \markup \overlay { "y" \raise #2.4 \concat { "t" \lower #0.4 \fontsize #-3 "⥎t⥎" } }16 \markup \overlay { \raise #2.4 "g" }16 \lcBarStop #143 ##f \lcBarStart #144 #1 "⥘" "⥘" \markup \overlay { \raise #2.4 "⥘" \raise #4.8 "t" }16 \markup \overlay { \raise #4.8 "g" }16 \lcBarStart #145 #0 "o" "o" \markup \overlay { "o" \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "g" }16 \lcBarStop #145 ##f \lcBarStart #146 #0 "❟" "❟" \markup \overlay { "❟" \raise #4.8 "⥕" }16 \markup \overlay { \raise #4.8 "s" }16 \lcBarStop #144 ##f \lcBarStart #147 #1 "⥘" "⥘" \markup \overlay { \raise #2.4 "⥘" \raise #4.8 "t" }16 \markup \overlay { \raise #4.8 "⥎" }16 \lcBarStop #146 ##f \lcBarStart #148 #0 "i" "i" \markup \overlay { "i" \raise #4.8 \concat { "⥎" \lower #0.4 \fontsize #-3 "z⥎z" } }16 \markup \overlay { \raise #4.8 "c" }16 |
  \lcBarStop #147 ##f \lcBarStop #148 ##f \lcBarStart #149 #1 "z" "z" \markup \overlay { "o" \raise #2.4 "z" }16 "h"16 \lcBarStop #149 ##f "❜"16 "h"16 \lcBarStart #150 #1 "t" "t" \lcBarStart #151 #2 "v" "v" \markup \overlay { "o" \raise #2.4 "t" \raise #4.8 "v" }16 "h"16 \lcBarStop #150 ##f \lcBarStop #151 ##f \lcBarStart #152 #1 "t" "t" \lcBarStart #153 #2 "v" "v" \markup \overlay { "⥘" \raise #2.4 "t" \raise #4.8 "v" }16 "❜"16 \lcBarStop #152 ##f \lcBarStop #153 ##f "↹"16 "❜"16 \lcBarStart #154 #1 "⥎" "⥎" \lcBarStart #155 #2 "⥕" "⥕" \markup \overlay { "⥘" \raise #2.4 "⥎" \raise #4.8 "⥕" }16 "❜"16 |
  \lcBarStop #154 ##f \lcBarStop #155 ##f \lcBarStart #156 #0 "." "." \markup \overlay { "." \raise #2.4 "⥎" \raise #4.8 "⥕" }16 \markup \overlay { \raise #2.4 "r" }16 \lcBarStop #156 ##f \lcBarStart #157 #1 "z" "z" \markup \overlay { \raise #2.4 "z" \raise #4.8 "f" }16 \markup \overlay { \raise #4.8 "⥕" }16 \lcBarStart #158 #0 "." "." \markup \overlay { "." \raise #4.8 "r" }16 \markup \overlay { \raise #4.8 "n" }16 \lcBarStop #157 ##f \lcBarStop #158 ##f \lcBarStart #159 #0 "é" "é" \markup \overlay { "é" \raise #2.4 "s" }16 \markup \overlay { \raise #2.4 "t" }16 \lcBarStart #160 #1 "b" "b" \markup \overlay { \raise #2.4 "b" \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "z" }16 \lcBarStop #160 ##f \lcBarStart #161 #1 "✕" "✕" \markup \overlay { \raise #2.4 "✕" \raise #4.8 "c" }16 \markup \overlay { \raise #4.8 "h" }16 |
  \lcBarStop #159 ##f \lcBarStop #161 ##f \lcBarStart #162 #1 \markup \concat { "h" \lower #0.4 \fontsize #-3 "❜h❜" } "h" \markup \overlay { "b" \raise #2.4 \concat { "h" \lower #0.4 \fontsize #-3 "❜h❜" } }16 "b"16 "é"16 "b"16 \lcBarStop #162 ##f \lcBarStart #163 #1 "❜" "❜" \lcBarStart #164 #2 "c" "c" \markup \overlay { "i" \raise #2.4 "❜" \raise #4.8 "c" }16 "b"16 \lcBarStop #163 ##f \lcBarStop #164 ##f \lcBarStart #165 #1 "o" "o" \markup \overlay { \raise #2.4 "o" \raise #4.8 "h" \raise #7.2 "z" }16 \markup \overlay { \raise #4.8 "r" }16 \markup \overlay { \raise #4.8 "n" }16 \markup \overlay { \raise #4.8 "r" }16 \lcBarStart #166 #0 "è" "è" \markup \overlay { "è" \raise #4.8 "t" }16 \markup \overlay { \raise #4.8 "n" }16 |
  \lcBarStop #165 ##f \lcBarStop #166 ##f \lcBarStart #167 #1 \markup \concat { "n" \lower #0.4 \fontsize #-3 "gng" } "n" \markup \overlay { "e" \raise #2.4 \concat { "n" \lower #0.4 \fontsize #-3 "gng" } }16 "é"16 "."16 "é"16 \lcBarStop #167 ##f \lcBarStart #168 #1 "↹" "↹" \lcBarStart #169 #2 "h" "h" \markup \overlay { "e" \raise #2.4 "↹" \raise #4.8 "h" }16 "é"16 \lcBarStop #168 ##f \lcBarStop #169 ##f \lcBarStart #170 #1 "u" "u" \markup \overlay { \raise #2.4 "u" \raise #4.8 "d" \raise #7.2 "c" }16 \markup \overlay { \raise #4.8 "n" }16 \markup \overlay { \raise #4.8 "s" }16 \markup \overlay { \raise #4.8 "n" }16 \lcBarStart #171 #0 "p" "p" \markup \overlay { "p" \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "s" }16 |
  \lcBarStop #170 ##f \lcBarStop #171 ##f \lcBarStart #172 #1 \markup \concat { "s" \lower #0.4 \fontsize #-3 "tst" } "s" \markup \overlay { "q" \raise #2.4 \concat { "s" \lower #0.4 \fontsize #-3 "tst" } }16 "z"16 \lcBarStop #172 ##f "c"16 "z"16 \lcBarStart #173 #1 "t" "t" \lcBarStart #174 #2 "m" "m" \markup \overlay { "." \raise #2.4 "t" \raise #4.8 "m" }16 "z"16 \lcBarStop #173 ##f \lcBarStop #174 ##f \lcBarStart #175 #1 "s" "s" \lcBarStart #176 #2 "m" "m" \markup \overlay { "é" \raise #2.4 "s" \raise #4.8 "m" }16 "c"16 \lcBarStop #175 ##f \lcBarStop #176 ##f "h"16 "c"16 \lcBarStart #177 #1 "g" "g" \lcBarStart #178 #2 "l" "l" \markup \overlay { "é" \raise #2.4 "g" \raise #4.8 "l" }16 "c"16 |
  \lcBarStop #177 ##f \lcBarStop #178 ##f \lcBarStart #179 #0 "b" "b" \markup \overlay { "b" \raise #2.4 "f" \raise #4.8 "l" }16 \markup \overlay { \raise #2.4 "v" }16 \lcBarStart #180 #1 "t" "t" \markup \overlay { \raise #2.4 "t" \raise #4.8 "⥕" }16 \markup \overlay { \raise #4.8 "l" }16 \lcBarStop #179 ##f \lcBarStop #180 ##f \lcBarStart #181 #0 "h" "h" \markup \overlay { "h" \raise #2.4 "v" }16 \markup \overlay { \raise #2.4 "f" }16 \lcBarStop #181 ##f \lcBarStart #182 #0 "é" "é" \lcBarStart #183 #2 "r" "r" \markup \overlay { "é" \raise #4.8 "r" }16 \lcBarStart #184 #1 "z" "z" \markup \overlay { \raise #2.4 "z" }16 \lcBarStop #182 ##f \lcBarStart #185 #0 "b" "b" "b"16 \lcBarStop #184 ##f \lcBarStart #186 #1 "c" "c" \markup \overlay { \raise #2.4 "c" }16 \lcBarStop #183 ##f \lcBarStop #185 ##f \lcBarStart #187 #0 "i" "i" \markup \overlay { "i" \raise #4.8 "r" }16 \markup \overlay { \raise #4.8 "f" }16 |
  \lcBarStop #186 ##f \lcBarStop #187 ##f \lcBarStart #188 #1 "z" "z" \lcBarStart #189 #2 "r" "r" \markup \overlay { "o" \raise #2.4 "z" \raise #4.8 "r" }16 "."16 \lcBarStop #188 ##f \lcBarStop #189 ##f "⥘"16 "."16 \lcBarStart #190 #1 "b" "b" \lcBarStart #191 #2 "t" "t" \markup \overlay { "q" \raise #2.4 "b" \raise #4.8 "t" }16 "."16 \lcBarStop #190 ##f \lcBarStop #191 ##f \lcBarStart #192 #1 "✕" "✕" \lcBarStart #193 #2 "t" "t" \markup \overlay { "e" \raise #2.4 "✕" \raise #4.8 "t" }16 "⥘"16 \lcBarStop #192 ##f \lcBarStop #193 ##f "o"16 "⥘"16 \lcBarStart #194 #1 "↹" "↹" \lcBarStart #195 #2 "⥎" "⥎" \markup \overlay { "e" \raise #2.4 "↹" \raise #4.8 "⥎" }16 "⥘"16 |
  \lcBarStop #194 ##f \lcBarStop #195 ##f \lcBarStart #196 #0 "i" "i" \markup \overlay { "i" \raise #2.4 "❜" \raise #4.8 "⥎" }16 \markup \overlay { \raise #2.4 "z" }16 \lcBarStart #197 #1 "b" "b" \markup \overlay { \raise #2.4 "b" \raise #4.8 "c" }16 \markup \overlay { \raise #4.8 "⥎" }16 \lcBarStop #196 ##f \lcBarStop #197 ##f \lcBarStart #198 #0 "o" "o" \markup \overlay { "o" \raise #2.4 "z" }16 \markup \overlay { \raise #2.4 "❜" }16 \lcBarStop #198 ##f \lcBarStart #199 #0 "e" "e" \lcBarStart #200 #3 "h" "h" \markup \overlay { "e" \raise #7.2 "h" }16 \lcBarStart #201 #2 "." "." \markup \overlay { \raise #4.8 "." }16 \lcBarStop #199 ##f \lcBarStart #202 #1 "i" "i" \markup \overlay { \raise #2.4 "i" }16 \lcBarStop #201 ##f \lcBarStart #203 #2 "⥘" "⥘" \markup \overlay { \raise #4.8 "⥘" }16 \lcBarStop #200 ##f \lcBarStart #204 #0 "✕" "✕" \markup \overlay { "✕" \raise #7.2 "h" }16 \markup \overlay { \raise #7.2 "❜" }16 |
  \lcBarStop #202 ##f \lcBarStop #203 ##f \lcBarStop #204 ##f \lcBarStart #205 #0 "è" "è" \lcBarStart #206 #4 "h" "h" \markup \overlay { "è" \raise #9.6 "h" }16 \markup \overlay { \raise #2.4 "é" }16 \lcBarStart #207 #2 "." "." \markup \overlay { \raise #4.8 "." }16 \lcBarStart #208 #3 "b" "b" \markup \overlay { \raise #7.2 "b" }16 \markup \overlay { \raise #2.4 "i" }8 \lcBarStop #206 ##f \markup \overlay { \raise #2.4 "o" \raise #9.6 "h" }16*5 \lcBarStop #207 ##f \markup \overlay { \raise #4.8 "⏚" }16 \lcBarStop #205 ##f \lcBarStop #208 ##f |
}

\score {
  \context PianoStaff <<
    \new Staff <<
      \clef "soprano"
      \global
      \new Voice {
        \override Score.RehearsalMark.X-offset = #0.0
        \mark "Inspiré et léger"
        r16 g'16 fis'16 g'16 e'16 g'16 dis'16-\prall fis'16 e'16 fis'16 dis'16 fis'16 |
        b16 b'16 a'16 b'16 e'16 b'16 c''16 b'16 a'16 g'16 a'16 fis'16 |
        %% 3
        g'8 -\mordent \voiceOne r8 g''8 g''8 r8 fis''8 |
        fis''8 r8 r8 b'8 ~ b'8 b'16 a'16 | %% ais'16 ??
        b'16 d''16 c''16 d''16 fis'16 a'16 ( \oneVoice gis'4)-\prall ~ \voiceTwo gis'8 |
        %% 6
        \voiceOne c''16 a'16 g'16 a'16 e'16 g'16 ( \oneVoice fis'4 )-\prall ~ \voiceTwo fis'8 |
        \voiceOne b'16 g''16 fis''16 g''16 d''16 f''16 \oneVoice e''16 d''16 c''16 b'16 a'16 g'16 |
        fis'16 -\prall e'16 d'16 c'16 \voiceOne b16 d'16 ~ <d' g'>4 g'16 fis'16 |
        %% 9
        g'16 d''16 c''16 d''16 b'16 d''16 \oneVoice a'16 d''16 cis''16 d''16 a'16 d''16 |
        g'16 d''16 cis''16 e''16 a'16 g'16 \voiceOne fis'16 d''16 ~ d''8 d''16 cis''16 |
        d''8 r8 fis''8 fis''8 r8 e''8 |
        %% 12
        \slurDown e''16 d''16 cis''16 e''16 ( d''16 )-\prall cis''16 d''8 cis''8 b'8 |
        ais'16 \clef treble fis''16 e''16 fis''16 b'16 fis''16 ( \oneVoice gis''16 ) gis''16 fis''16 gis''16 cis''16 gis''16 (|
        ais''16 ) fis''16 gis''16 -\mordent ais''16 b''16 fis''16 
        %%
        e''16 ( d''16 ) d''16 ( cis''16 ) b'16 ( ais'16 )|
        \appoggiatura ais'8 b'8 r8 \voiceOne d''8 d''16 b'16 gis'16 b'16 e'16 b'16 |
        c''8 r8 c''8 c''16 a'16 fis'16 a'16 d'16 d''16 |
        %%
        %% 17
        \oneVoice b'8( -\prall g'8 e'8) cis''8 ( a'8 fis'8 )|
        dis''8 ( b'8 g'8 ) e''16 dis''16 e''16 g''16 fis''16 e''16 |
        dis''16 -\prall fis''16 e''16 fis''16 dis''16 fis''16 b''16 b'16 e''16 dis''16 e''16 dis''16 |
        %% 20
        cis''16 -\prall e''16 d''16 e''16 cis''16 e''16 a''16 a'16 d''16 cis''16 d''16 cis''16 |
        b'16 -\prall d''16 cis''16 d''16 b'16 d''16 g''16 g'16 c''16 b'16 c''16 b'16 |
        a'16 -\prall cis''16 b'16 cis''16 a'16 cis''16 fis''16 c''16 b'16 a'16 g'16 -\prall fis'16 |
        %% 23
        g'8 -\mordent \voiceOne r8 g''8 g''8 r8 fis''8 |
        fis''16 e''16 dis''16 fis''16 e''16 d''16 \oneVoice c''16 b'16 a'16 g'16 fis'16 e'16 |
        dis'4 -\prall \voiceOne \clef soprano fis'8 g'16 e''16 d''16 e''16 b'16 d''16 |
        %% 26
        \oneVoice cis''4 -\prall \voiceOne e'8 fis'16 d''16 c''16 d''16 a'16 c''16 |
        \oneVoice b'8 -\prall \clef treble r8 \voiceOne b''8 b''8 r8 a''8 |
        a''16 g''16 fis''16 a''16 g''16 dis''16 e''4 e''16 dis''16 |
        %% 29
        e''8 \clef alto r8 b'8 b'8 r8 a'8 |
        a'16 g'16 fis'16 a'16 g'16 dis'16 e'4 e'16 dis'16 |
        e'4.( % TODO: ~
        e'4.) |
      }
      \new Voice {
        s2.*2
        %% 3
        s8 \voiceTwo r b' b' r a' |
        a' r r16 g'8 fis'16 ~ fis'8 e' |
        dis'16 s16*5 s4 \voiceOne b'8 |
        %% 6
        \voiceTwo a'16 s16*5 s4 \voiceOne a'8 |
        \voiceTwo g'16 s16*5 s4. |
        s4 b8 ~ b16 b8 b16 ~ b8 |
        %% 9
        b16 s16*5 s4. |
        s4. fis'8. e'16 ~ e'8 |
        fis'8 r a' gis' r gis' |
        %% 12
        fis'16 s16*5 d''16 fis'8 fis' e'16 |
        fis' s16*5 s4. |
        s4.
        %%
        s4. |
        s4 fis'8 e'16 s16*5 |
        e'8 r e' d'16 s16*5 |
        %%
        %% 17
        s2.*3 |
        %% 20
        s2.*3 |
        %% 23
        s8 r b' b' r a' |
        a'16 s16*5 s4. |
        s4 dis'8 e'16 s16*5 |
        %% 26
        s4 cis'8 d'16 s16*5 |
        s4 b'8 c'' r cis'' |
        dis''16 s16*5 r16 g'8 fis'16 ~ fis'8 |
        %% 29
        g'8 r b c' r cis' |
        dis'16 s16*5 r16 g8 fis16 ~ fis8 |
        << \new Voice { s8 \voiceOne g16[ b16] ~ b8 ~ b4. }
           { r16 a g8 ~ g ~ g4. } >>
      }
    >>
    \new Lyrics { \parolesAuto }
    \new Staff <<
      \clef "bass"
      \global
      \new Voice {
        \voiceOne e4-\mordent e8 fis4 fis8 |
        g4-\mordent g8 s8 b4 |
        %% 3
        \oneVoice e16 \clef alto e'16 d'16 e'16 b16 d'16 cis'16-\prall fis'16 e'16 fis'16 cis'16 e'16 |
        dis'16 -\prall b16 cis'16 dis'16 e'8 d'8 ( cis'4 )-\prall |
        \voiceOne b4( \clef bass b8) \oneVoice e16 e'16 d'16 e'16 e16 e'16 |
        %% 6
        \voiceOne a4. \oneVoice d16 d'16 c'16 d'16 d16 d'16 |
        \voiceOne g4. ~ g4. |
        \oneVoice d16 e16 fis16 d16 g8 ~ \voiceOne g8 d4 |
        %% 9
        g,8 g8[ b8] fis8 a8 d'8 |
        \oneVoice e8 e'8 cis'8 \voiceTwo d'8 a8 a,8 |
        \oneVoice d16 d'16 cis'16 d'16 d16 d'16 e16 cis'16 b16 cis'16 gis16 b16 |
        %% 12
        \set tieWaitForNote = ##t
        \voiceOne \tieDown ais8~ cis'4*1/2 ais8 \oneVoice b8 ( a8 ) g8 |
        fis8 \clef alto d'8 b8 e8 e'8 cis'8 |
        fis8 fis'8 d'8
        %%
        \voiceTwo e'8 fis'8 fis8 |
        \oneVoice b16 \clef bass b16 a16 b16 fis16 a16 \voiceTwo gis8 e8 e,8 |
        \oneVoice a,16 a16 g16 a16 e16 g16 \voiceTwo fis8 d8 d,8 |
        %%
        %% 17
        \oneVoice g,16 g16 e16 g16 cis16 e16 a,16 a16 fis16 a16 dis16 fis16 |
        b,16 b16 g16 b16 e16 g16 \voiceOne c8 e8 a8 |
        b,8 \voiceTwo b8 a8 gis4 e8 |
        %% 20
        a,8 a g fis4 d8 |
        g,8 g8 fis8 e4 c8 |
        fis,8 fis8 e8 dis4 b,8 |
        %% 23
        \oneVoice e16 e'16 dis'16 e'16 e16 e'16 fis16 dis'16 cis'16 dis'16 fis16 dis'16 |
        g8 \clef alto \voiceOne g'4 a8 b8 c'8 |
        \oneVoice b16 \clef bass b16 a16 b16 b,16 b16 \voiceOne e4. |
        %% 26
        \oneVoice a,16 a16 g16 a16 a,16 a16 \voiceOne d4. |
        \oneVoice g,16  \clef alto g'16 fis'16 g'16 g16 g'16 a16 fis'16 e'16 fis'16 a16 fis'16 |
        \voiceOne b8 b'8 e'8 \clef bass \oneVoice a8 b8 b,8 |
        %% 29
        e16 g16 fis16 g16 g,16 g16 a,16 fis16 e16 fis16 a,16 fis16 |
        \voiceOne b,8 b8 e8 a,8 b,4 |
        r8 r8 b,8 e4. -\mordent |
      }
      \new Voice {
        \voiceTwo e8 e,4 fis8 fis,4 |
        g8 g,4 a8 b b, |
        %% 3
        s2.*2 |
        b4 b,8 s4. |
        %% 6
        a4 a,8 s4. |
        g8 b, g, c d e |
        s4. c8 d d, |
        %% 9
        s8 g4 fis4. |
        s4. \voiceOne s8 a4 |
        s2. |
        %% 12
        fis4 fis8 s4. |
        s2. |
        s4.
        %%
        \voiceOne s8 fis'4 |
        s4. s8 e4 |
        s4. s8 d4 |
        %%
        %% 17
        s2. |
        \voiceTwo s4. c4.*1/3 e4 |
        \voiceOne s8 b4 ~ b8 b4 |
        %% 20
        s8 a4 ~ a8 a4 |
        s8 g4 ~ g8 g4 |
        s8 fis4 ~ fis8 fis4 |
        %% 23
        s2. |
        \voiceTwo s8 g' g a4. |
        s4. e4 e,8 |
        %% 26
        s4. d4 d,8 |
        s2. |
        b4 s8 s4. |
        %% 29
        s2. |
        b,4 s8 s8 b, b,, |
        e,4. ~ e, |
      }
    >>
  >>
  \header {
    piece = "Huitième prélude"
    titre = "Huitième prélude"
    breakbefore = ##t
  }
  \layout { indent = 1.0\cm }
  \midi { \tempo 4 = 52 }
}
  