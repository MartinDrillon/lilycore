\version "2.26.0"
\include "italiano.ly"
#(set-global-staff-size 16)

% Preambules
\header {
  title = "Suite VII in E minor"
  subtitle = "(first suite from second book of music edited in 1656)"
  composer = "Johann Jakob Froberger (1616 -- 1667)"
  % Mutopia Stuff
  date = "1656"
  mutopiatitle = "Suite VII in E minor"
  mutopiacomposer = "FrobergerJJ"
  mutopiainstrument = "Harpsichord"
  source = "Schott"
  style = "Baroque"
  copyright = "Public Domain"
  maintainer = "Alexandre BenÃ©teau"
  maintainerEmail = "alexandre-beneteau@fr.st"
  maintainerWeb = "http://www.alexandre-beneteau.fr.st/"

 footer = "Mutopia-2013/02/21-353"
 tagline = \markup { \override #'(box-padding . 1.0) \override #'(baseline-skip . 2.7) \box \center-column { \small \line { Sheet music from \with-url "http://www.MutopiaProject.org" \line { \concat { \teeny www. \normalsize MutopiaProject \teeny .org } \hspace #0.5 } â€¢ \hspace #0.5 \italic Free to download, with the \italic freedom to distribute, modify and perform. } \line { \small \line { Typeset using \with-url "http://www.LilyPond.org" \line { \concat { \teeny www. \normalsize LilyPond \teeny .org }} by \concat { \maintainer . } \hspace #0.5 Reference: \footer } } \line { \teeny \line { This sheet music has been placed in the public domain by the typesetter, for details \concat { see: \hspace #0.3 \with-url "http://creativecommons.org/licenses/publicdomain" http://creativecommons.org/licenses/publicdomain } } } } }
}

% General macros
Up =  { \stemUp \tieUp }
Down =  { \stemDown \tieDown }
gomd =  { \change Staff = md }
gomg =  { \change Staff = mg }

% Allemande
global =  {
  \time 4/4 \key mi \minor \partial 8
}

sop =  \relative do'' {
  \global
  \voiceOne
  sol8
  sol2 r8 si8[ mi,8. fad16]
  sol2 fad ~
  fad4 mi ~ mi8 fad16 dod re4 ~
  re8 mi do4 si16 si[( do re)] mi8 fad
  sol4. la8 si2 ~
  si4 la sol2
  fad4 sol8. la16 r8 mi'[ si8. dod16]
  re8 mi16 re dod8. dod16 re2 ~
  re4. do8 si2 ~
  \barNumberCheck #10
  si4 la sol2
  fad4 ~ fad8 sold32 la si16 r8 dod ~ dod la ~
  la la sol!4 fad2
  mi re8 la' lad8. lad16
  si2 r8 fad'[ dod8. mi16]
  re8 re[ sol,8. la16] si4 la
  sol2 sol4. \bar ":..:"
  % Second part
  \barNumberCheck #16
  si8
  <<
    { <si sol>4 ~ si16 si_([ la sol)] la4~ \once\shiftOn la8 la ~
      la si16 do sold8. sold16 la4. sol8 }
    \\
    { s4 s2 \once\stemUp re'4
      la s2.}
  >>
  fad2 ~ fad16 fad mi8 fa4 ~
  fa8. fa16 mi4 re ~ re
  mi2 fad4 sol
  la ~ la16 si la si do8. do16 si8. sol'16
  dod,8. dod16 re8 mi fa2 ~
  fa4 ~ fa8 mi16 mi <dod mi>4 ~ mi8 re ~
  re4 <la do> si2 ~
  si4 la la ~ la8 sold
  la8 ~ la32[ la_( si do?)] re8. do16 si8 s mi,8. re16
  do4 r16 la'8 si32 do red,8 si' ~ si32 si dod re? mi8
  s sol, la16[ si32 la] sol8 ~ sol sol fad4
  mi2 mi4.\fermata s8
  \bar ":|."
}

alt =  \relative do' {
  \global
  \voiceTwo
  s8
  <si mi>2 s
  r8 mi8[ si8. dod16] red2
  r8 si4. s4 si ~
  si8. si16 si8 la s2
  si2 r8 mi[ si8. dod16]
  re8 dod fad4 ~ fad8 fad mi4
  re do! si'2
  s2 r8 si8[ fad8. sol16]
  \barNumberCheck #9
  <<
    {\once\stemDown la4 la s2
     s2 la,8\rest mi'_[ si8. dod16]}
    \\
    {r8 re4. sol2
     fad2~ \stemUp\once\shiftOn fad8 mi^~ mi4 \stemNeutral }
  >>
  dod4 s mid ~ mid16 fad8. ~
  fad8 fad fad mi re2
  re4 dod re mi
  \barNumberCheck #14
  r8 fad[ re8. mi16] fad2
  << { s2 \once\shiftOn r16 fad sol8 \once\shiftOn sol8. fad16 }
     \\
     { fad4 re ~ re2 }
   >>
  s2 <si re>4.
  % Second part
  s8
  re2 r8 re4.
  \once\shiftOn re4 re r mi
  r8 re8[ \gomg \stemNeutral fad,8. la16] \gomd \stemDown si8. dod16 ~ dod dod re8 ~
  re8. re16 re8 dod re4 si ~
  si16 si la16. sol32 do4 do8 re16 do si8 do16 re
  re4 ~ re la'8. la16 sol4
  la2 la4 r16 la si do
  \Up \shiftOn sib4 ~ sib16 sib8. la4 ~ la16 la8. ~
  la16 sold la si s4 s4. mi,8
  do mi ~ mi4 mi ~ \autoBeamOff mi8. re16
  \autoBeamOn \Down dod8 s8 r16 re8. re8 ~ re32[ si^( do re)] s4
  do8 \gomg \stemNeutral la \gomd \stemDown s4 red s
  r8 mi ~ mi8. mi16 ~ mi8 mi mi8. red16
  s2
}

ten =  \relative do {
  \global
  \voiceOne
  s8
  mi1
  mi2 r8 si'8[ fad8. la16]
  sol4 ~ sol8 la16 mi fad2
  mi4 ~ mi8. fad16 sol4 sol8 la
  s1*2
  s2 si~
  si8[ si~] si[ lad] si2
  s1*2
  lad8 fad si4 ~ si la8. si16
  dod2 s
  r16 mi,16 fad sol la8 sol fad4 dod'
  re2 dod
  si s
  sol4 re8 sol s2
  sol s
  r4 si r8 la4.
  s1
  r4 la8. sol16 fad8. re16 sol4 ~
  sol16 sol fad16. mi32 la4 la si
  r8 re,8 la'4 re re
  la2 r16 la si do re4
  \gomd
  \Down r16 re mi fa sol4 ~ sol16 sol fa mi fa8. re16
  mi4 ~ mi8 mi ~ mi mi re mi16 si
  do4 ~ do do ~ do16 si8.
  \gomg
  \Up la8 s8 s4 s r8 si
  mi,4 <mi la> <fad la> sol
  s2 r4 si
  mi, si8. mi16 <sold si>4.\fermata s8
}

bas =  \relative do, {
  \global
  \voiceTwo
  s8
  r2 mi ~
  mi si' ~
  si si4 ~ si8 do16 la
  sold4 la mi2
  r16 si'[( do re]) mi8 fad sol2
  fad4. fad8 si4 dod8. si32 dod
  r8 si,8[ mi8. fad16] sol2
  fad2 si,
  fad sol8 sol'[si,8. dod16]
  red8 mi fad mi16. red32 mi2
  mi4 re dod2 ~
  dod r8 \stemNeutral re[ fad,8. sol16]
  \stemDown la2 re4 dod
  si2 lad si re4 \stemNeutral re, \stemDown
  r8 sol4. ~ sol
  % Second part
  r8
  r sol4. fad2
  si dod
  re sol,
  la si4 ~ si8. sol16
  do4 ~ do16 do si16. la32 re4 sol,
  fad2 fad4 sol8 sol'
  sol4 fa8 mi re2
  \stemNeutral sol la
  la, sold
  la4 ~ la16 la sol16. fa32 mi8 re mi4
  \stemDown fad2 sold
  la4 do si2
  \stemNeutral la \stemDown si
  r8 mi,4. ~ mi_\fermata s8
}

md =  { \simultaneous { \alt \sop } }
mg =  { \simultaneous { \bas \ten } }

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
parolesAutoA = \lyricmode {
  "z"8 |
  \lcBarStart #1 #1 "o" "o" \markup \overlay { \raise #2.4 "o" \raise #4.8 "b" \raise #7.2 "h" \raise #9.6 "z" }2 \lcBarStart #2 #0 "è" "è" "è"8 \markup \overlay { \raise #4.8 "t" }8 \markup \overlay { \raise #4.8 "h" }8. \markup \overlay { \raise #4.8 "c" }16 |
  \lcBarStop #1 ##f \lcBarStart #3 #1 "o" "o" \lcBarStart #4 #3 "z" "z" \markup \overlay { \raise #2.4 "o" \raise #7.2 "z" }8 \markup \overlay { \raise #4.8 "h" }8 \markup \overlay { \raise #4.8 "b" }8. \markup \overlay { \raise #4.8 "↹" }16 \lcBarStop #2 ##f \lcBarStop #3 ##f \lcBarStop #4 ##f \lcBarStart #5 #0 "i" "i" \lcBarStart #6 #2 "❜" "❜" \lcBarStart #7 #3 "c" "c" \markup \overlay { "i" \raise #4.8 "❜" \raise #7.2 "c" }8 \markup \overlay { \raise #2.4 "b" }8 \markup \overlay { \raise #2.4 "⥘" }8. \markup \overlay { \raise #2.4 "é" }16 |
  \lcBarStop #6 ##f \lcBarStart #8 #1 "." "." \markup \overlay { \raise #2.4 "." }8 \lcBarStart #9 #2 "b" "b" \markup \overlay { \raise #4.8 "b" }8 \lcBarStop #7 ##f \lcBarStart #10 #3 "h" "h" \markup \overlay { \raise #7.2 "h" }8 \lcBarStop #8 ##f \markup \overlay { \raise #2.4 "é" }16 \markup \overlay { \raise #2.4 "o" }16 \lcBarStop #5 ##f \lcBarStop #9 ##f \lcBarStart #11 #0 "i" "i" \lcBarStart #12 #1 "⥘" "⥘" \markup \overlay { "i" \raise #2.4 "⥘" }8 \lcBarStop #10 ##f \markup \overlay { \raise #4.8 "c" }16 \markup \overlay { \raise #4.8 "↹" }16 \lcBarStart #13 #2 "b" "b" \lcBarStart #14 #3 "d" "d" \markup \overlay { \raise #4.8 "b" \raise #7.2 "d" }8 \lcBarStop #11 ##f "a"16 "e"16 |
  \lcBarStop #12 ##f \lcBarStart #15 #0 "w" "w" \lcBarStart #16 #1 "o" "o" \markup \overlay { "w" \raise #2.4 "o" }8 \lcBarStop #14 ##f \lcBarStart #17 #3 "h" "h" \markup \overlay { \raise #7.2 "h" }16 \lcBarStop #13 ##f \markup \overlay { \raise #4.8 "b" }16 \lcBarStop #15 ##f \lcBarStop #17 ##f \lcBarStart #18 #0 "e" "e" \lcBarStart #19 #3 "⥓" "⥓" \markup \overlay { "e" \raise #4.8 "b" \raise #7.2 "⥓" }8 \lcBarStart #20 #2 "é" "é" \markup \overlay { \raise #4.8 "é" }16 \lcBarStop #16 ##f \markup \overlay { \raise #2.4 "⥘" }16 \lcBarStop #18 ##f \lcBarStop #19 ##f \lcBarStop #20 ##f \lcBarStart #21 #0 "è" "è" \lcBarStart #22 #1 "." "." \markup \overlay { "è" \raise #2.4 "." \raise #4.8 "b" }16 \markup \overlay { \raise #4.8 "b" }16 \markup \overlay { \raise #4.8 "⥓" }16 \markup \overlay { \raise #4.8 "d" }16 \lcBarStop #22 ##f \markup \overlay { \raise #2.4 "." \raise #4.8 "h" }8 \markup \overlay { \raise #2.4 "é" \raise #4.8 "c" }8 |
  \lcBarStop #21 ##f \lcBarStart #23 #1 "b" "b" \lcBarStart #24 #2 "z" "z" \markup \overlay { \raise #2.4 "b" \raise #4.8 "z" }16 "i"16 "a"16 "u"16 "o"8 \lcBarStop #24 ##f \markup \overlay { "⥘" \raise #4.8 "⥎" }8 \lcBarStop #23 ##f \lcBarStart #25 #0 "." "." \lcBarStart #26 #2 "t" "t" \markup \overlay { "." \raise #4.8 "t" }8 \markup \overlay { \raise #2.4 "h" }8 \markup \overlay { \raise #2.4 "b" }8. \markup \overlay { \raise #2.4 "↹" }16 |
  \lcBarStop #25 ##f \lcBarStart #27 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #2.4 "d" }8 \markup \overlay { \raise #2.4 "↹" }8 \lcBarStop #26 ##f \lcBarStart #28 #1 "c" "c" \lcBarStart #29 #2 "⥎" "⥎" \markup \overlay { \raise #2.4 "c" \raise #4.8 "⥎" }8 \lcBarStop #27 ##f "⥘"8 \lcBarStop #29 ##f \lcBarStart #30 #0 "b" "b" \lcBarStart #31 #2 "z" "z" \markup \overlay { "b" \raise #4.8 "z" }8 \lcBarStop #28 ##f \markup \overlay { \raise #2.4 "c" }8 \lcBarStop #30 ##f \lcBarStart #32 #1 "h" "h" \markup \overlay { "↹" \raise #2.4 "h" }8. "b"32 "↹"32 |
  \lcBarStop #31 ##f \lcBarStop #32 ##f \lcBarStart #33 #1 "d" "d" \lcBarStart #34 #2 "c" "c" \markup \overlay { \raise #2.4 "d" \raise #4.8 "c" }8 "i"8 \lcBarStop #33 ##f \lcBarStop #34 ##f \lcBarStart #35 #1 "⥓" "⥓" \markup \overlay { "o" \raise #2.4 "⥓" \raise #4.8 "z" }8. \markup \overlay { "⥘" \raise #4.8 "⥎" }16 \lcBarStop #35 ##f \lcBarStart #36 #0 "." "." \lcBarStart #37 #1 "b" "b" \lcBarStart #38 #2 "t" "t" \markup \overlay { "." \raise #2.4 "b" \raise #4.8 "t" }8 \markup \overlay { \raise #7.2 "r" }8 \lcBarStop #38 ##f \markup \overlay { \raise #4.8 "t" }8. \markup \overlay { \raise #4.8 "g" }16 |
  \lcBarStop #36 ##f \lcBarStart #39 #0 "⥘" "⥘" \markup \overlay { "⥘" \raise #4.8 "n" }8 \lcBarStop #37 ##f \lcBarStart #40 #1 "b" "b" \markup \overlay { \raise #2.4 "b" \raise #4.8 "r" }16 \markup \overlay { \raise #4.8 "n" }16 \lcBarStart #41 #2 "g" "g" \markup \overlay { \raise #4.8 "g" }8 \lcBarStop #40 ##f \lcBarStart #42 #1 "4" "4" \markup \overlay { \raise #2.4 "4" }16 \lcBarStop #41 ##f \markup \overlay { \raise #4.8 "g" }16 \lcBarStop #39 ##f \lcBarStop #42 ##f \lcBarStart #43 #0 "i" "i" \lcBarStart #44 #1 "b" "b" \lcBarStart #45 #3 "n" "n" \markup \overlay { "i" \raise #2.4 "b" \raise #7.2 "n" }8 \markup \overlay { \raise #4.8 "t" }8 \markup \overlay { \raise #4.8 "c" }8. \markup \overlay { \raise #4.8 "z" }16 |
  \lcBarStop #43 ##f \lcBarStop #44 ##f \lcBarStop #45 ##f \lcBarStart #46 #0 "y" "y" \lcBarStart #47 #2 "⥎" "⥎" \lcBarStart #48 #3 "n" "n" \markup \overlay { "y" \raise #4.8 "⥎" \raise #7.2 "n" }8 \lcBarStart #49 #1 "d" "d" \markup \overlay { \raise #2.4 "d" }8 \lcBarStop #47 ##f \lcBarStart #50 #2 "⥎" "⥎" \markup \overlay { \raise #4.8 "⥎" }8 \lcBarStop #48 ##f \markup \overlay { \raise #7.2 "s" }8 \lcBarStop #46 ##f \lcBarStop #49 ##f \lcBarStop #50 ##f \lcBarStart #51 #1 "z" "z" \lcBarStart #52 #2 "t" "t" \markup \overlay { "q" \raise #2.4 "z" \raise #4.8 "t" }8 "."8 "i"8. "j"16 |
  \lcBarStop #51 ##f \lcBarStart #53 #1 "c" "c" \markup \overlay { "❟" \raise #2.4 "c" }8 "o"8 \lcBarStop #52 ##f \lcBarStart #54 #2 "⥎" "⥎" \markup \overlay { "⥘" \raise #4.8 "⥎" }8 "o"16. "❟"32 \lcBarStop #54 ##f \lcBarStart #55 #0 "o" "o" \lcBarStart #56 #3 "z" "z" \markup \overlay { "o" \raise #7.2 "z" }8 \lcBarStop #53 ##f \lcBarStart #57 #2 "h" "h" \markup \overlay { \raise #4.8 "h" }8 \markup \overlay { \raise #2.4 "b" }8. \markup \overlay { \raise #2.4 "↹" }16 |
  \lcBarStop #55 ##f \lcBarStop #56 ##f \lcBarStop #57 ##f \lcBarStart #58 #0 "o" "o" \lcBarStart #59 #2 "↹" "↹" \lcBarStart #60 #3 "c" "c" \markup \overlay { "o" \raise #2.4 "4" \raise #4.8 "↹" \raise #7.2 "c" }8 \markup \overlay { \raise #2.4 "⥘" }8 \lcBarStop #58 ##f \lcBarStop #59 ##f \lcBarStart #61 #0 "u" "u" \lcBarStart #62 #1 "b" "b" \markup \overlay { "u" \raise #2.4 "b" }8 \lcBarStop #60 ##f \markup \overlay { \raise #4.8 "Ϟ" }32 \markup \overlay { \raise #4.8 "⥎" }32 \markup \overlay { \raise #4.8 "t" }16 \lcBarStop #61 ##f \lcBarStart #63 #0 "j" "j" \lcBarStart #64 #2 "6" "6" \markup \overlay { "j" \raise #4.8 "6" }8 \lcBarStart #65 #3 "g" "g" \markup \overlay { \raise #7.2 "g" }8 \lcBarStop #62 ##f \lcBarStart #66 #1 "é" "é" \markup \overlay { \raise #2.4 "é" }16 \lcBarStop #64 ##f \lcBarStart #67 #2 "c" "c" \markup \overlay { \raise #4.8 "c" }16 \lcBarStop #65 ##f \lcBarStart #68 #3 "⥎" "⥎" \markup \overlay { \raise #7.2 "⥎" }16 \lcBarStop #66 ##f \markup \overlay { \raise #2.4 "b" }16 |
  \lcBarStart #69 #1 "↹" "↹" \markup \overlay { \raise #2.4 "↹" }8 \lcBarStop #67 ##f \lcBarStop #68 ##f \markup \overlay { \raise #4.8 "c" \raise #7.2 "⥎" }8 \lcBarStart #70 #3 "z" "z" \markup \overlay { \raise #4.8 "c" \raise #7.2 "z" }8 \markup \overlay { \raise #4.8 "h" }8 \lcBarStop #63 ##f \lcBarStop #69 ##f \lcBarStop #70 ##f \lcBarStart #71 #1 "d" "d" \lcBarStart #72 #2 "c" "c" \markup \overlay { \raise #2.4 "d" \raise #4.8 "c" }8 "u"8 "y"8. "q"16 |
  \lcBarStop #71 ##f \lcBarStop #72 ##f \lcBarStart #73 #0 "e" "e" \lcBarStart #74 #2 "d" "d" \lcBarStart #75 #3 "h" "h" \markup \overlay { "e" \raise #4.8 "d" \raise #7.2 "h" }16 \markup \overlay { \raise #2.4 "o" }16 \markup \overlay { \raise #2.4 "⥘" }16 \markup \overlay { \raise #2.4 "." }16 \lcBarStop #74 ##f \lcBarStart #76 #2 "↹" "↹" \markup \overlay { \raise #2.4 "é" \raise #4.8 "↹" }8 \markup \overlay { \raise #2.4 "." }8 \lcBarStop #73 ##f \lcBarStop #75 ##f \lcBarStop #76 ##f \lcBarStart #77 #0 "u" "u" \lcBarStart #78 #1 "⥘" "⥘" \lcBarStart #79 #2 "d" "d" \markup \overlay { "u" \raise #2.4 "⥘" \raise #4.8 "d" }8 \markup \overlay { \raise #7.2 "⥎" }8 \lcBarStop #77 ##f \lcBarStop #78 ##f \lcBarStop #79 ##f \lcBarStart #80 #0 "j" "j" \lcBarStart #81 #1 "↹" "↹" \lcBarStart #82 #2 "h" "h" \markup \overlay { "j" \raise #2.4 "↹" \raise #4.8 "h" \raise #7.2 "⥤" }8. \markup \overlay { \raise #7.2 "⥤" }16 |
  \lcBarStop #80 ##f \lcBarStop #81 ##f \lcBarStop #82 ##f \lcBarStart #83 #0 "i" "i" \lcBarStart #84 #1 "d" "d" \lcBarStart #85 #3 "t" "t" \markup \overlay { "i" \raise #2.4 "d" \raise #7.2 "t" }8 \markup \overlay { \raise #4.8 "c" }8 \lcBarStop #84 ##f \markup \overlay { \raise #2.4 "d" }8. \markup \overlay { \raise #2.4 "h" }16 \lcBarStop #83 ##f \lcBarStop #85 ##f \lcBarStart #86 #0 "⥢" "⥢" \lcBarStart #87 #1 "↹" "↹" \lcBarStart #88 #2 "c" "c" \markup \overlay { "⥢" \raise #2.4 "↹" \raise #4.8 "c" }8 \markup \overlay { \raise #7.2 "⥕" }8 \markup \overlay { \raise #7.2 "g" }8. \markup \overlay { \raise #7.2 "r" }16 |
  \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStop #88 ##f \lcBarStart #89 #0 "i" "i" \lcBarStart #90 #1 "b" "b" \lcBarStart #91 #2 "c" "c" \markup \overlay { "i" \raise #2.4 "b" \raise #4.8 "c" \raise #7.2 "n" }8 \markup \overlay { \raise #7.2 "n" }8 \lcBarStop #91 ##f \lcBarStart #92 #2 "d" "d" \markup \overlay { \raise #4.8 "d" \raise #7.2 "z" }8. \markup \overlay { \raise #7.2 "⥎" }16 \lcBarStop #89 ##f \lcBarStop #90 ##f \lcBarStart #93 #0 "u" "u" \lcBarStart #94 #4 "t" "t" \markup \overlay { "u" \raise #9.6 "t" }16 \markup \overlay { \raise #7.2 "c" }16 \markup \overlay { \raise #7.2 "z" }8 \lcBarStop #93 ##f \lcBarStop #94 ##f \lcBarStart #95 #0 "p" "p" \lcBarStart #96 #4 "⥎" "⥎" \markup \overlay { "p" \raise #7.2 "z" \raise #9.6 "⥎" }8. \markup \overlay { \raise #7.2 "c" }16 |
  \lcBarStop #92 ##f \lcBarStop #95 ##f \lcBarStop #96 ##f \lcBarStart #97 #1 "." "." \lcBarStart #98 #2 "z" "z" \markup \overlay { \raise #2.4 "." \raise #4.8 "z" }8 \lcBarStart #99 #0 "q" "q" "q"8 \lcBarStop #97 ##f \markup \overlay { \raise #2.4 "u" }8 \markup \overlay { \raise #2.4 "." }8 \lcBarStop #98 ##f \markup \overlay { \raise #2.4 "b" \raise #4.8 "d" \raise #7.2 "z" }4. \lcBarStop #99 ##f "t"8 |
  \lcBarStart #100 #1 "." "." \lcBarStart #101 #2 "d" "d" \lcBarStart #102 #3 "z" "z" \lcBarStart #103 #4 "t" "t" \markup \overlay { \raise #2.4 "." \raise #4.8 "d" \raise #7.2 "z" \raise #9.6 "t" }8 \lcBarStart #104 #0 "q" "q" "q"8 \lcBarStop #102 ##f \markup \overlay { \raise #7.2 "⏚" }16 \lcBarStop #103 ##f \markup \overlay { \raise #7.2 "t" }16 \markup \overlay { \raise #7.2 "⥎" }16 \markup \overlay { \raise #7.2 "z" }16 \lcBarStop #100 ##f \lcBarStop #101 ##f \lcBarStop #104 ##f \lcBarStart #105 #0 "y" "y" \lcBarStart #106 #2 "⥎" "⥎" \markup \overlay { "y" \raise #4.8 "⥎" }8 \lcBarStart #107 #1 "d" "d" \markup \overlay { \raise #2.4 "d" }8 \lcBarStart #108 #3 "n" "n" \markup \overlay { \raise #7.2 "n" }8 \lcBarStop #106 ##f \markup \overlay { \raise #4.8 "⥎" }8 |
  \lcBarStop #105 ##f \lcBarStop #107 ##f \lcBarStop #108 ##f \lcBarStart #109 #0 "i" "i" \lcBarStart #110 #1 "d" "d" \lcBarStart #111 #2 "⥎" "⥎" \markup \overlay { "i" \raise #2.4 "d" \raise #4.8 "⥎" }8 \markup \overlay { \raise #7.2 "t" }16 \markup \overlay { \raise #7.2 "s" }16 \lcBarStop #110 ##f \lcBarStop #111 ##f \lcBarStart #112 #1 "b" "b" \lcBarStart #113 #2 "d" "d" \markup \overlay { \raise #2.4 "b" \raise #4.8 "d" \raise #7.2 "Ϟ" }8. \markup \overlay { \raise #7.2 "Ϟ" }16 \lcBarStop #109 ##f \lcBarStop #112 ##f \lcBarStop #113 ##f \lcBarStart #114 #0 "j" "j" \lcBarStart #115 #3 "⥎" "⥎" \markup \overlay { "j" \raise #7.2 "⥎" }8 \lcBarStart #116 #1 "é" "é" \markup \overlay { \raise #2.4 "é" }8 \lcBarStart #117 #2 "h" "h" \markup \overlay { \raise #4.8 "h" }8 \lcBarStop #115 ##f \markup \overlay { \raise #7.2 "z" }8 |
  \lcBarStop #114 ##f \lcBarStop #116 ##f \lcBarStop #117 ##f \lcBarStart #118 #0 "u" "u" \lcBarStart #119 #2 "c" "c" \markup \overlay { "u" \raise #4.8 "c" }8 \markup \overlay { \raise #2.4 "d" }8 \markup \overlay { \raise #2.4 "⥘" }8. \markup \overlay { \raise #2.4 "é" }16 \lcBarStop #118 ##f \lcBarStart #120 #0 "q" "q" \lcBarStart #121 #1 "b" "b" \markup \overlay { "q" \raise #2.4 "b" }16 \lcBarStop #119 ##f \markup \overlay { \raise #4.8 "c" }16 \lcBarStart #122 #2 "h" "h" \markup \overlay { \raise #4.8 "h" }16 \lcBarStop #121 ##f \lcBarStart #123 #1 "↹" "↹" \markup \overlay { \raise #2.4 "↹" }16 \lcBarStop #122 ##f \lcBarStart #124 #2 "6" "6" \markup \overlay { \raise #4.8 "6" }16 \lcBarStop #123 ##f \markup \overlay { \raise #2.4 "↹" }16 \lcBarStart #125 #1 "d" "d" \markup \overlay { \raise #2.4 "d" }8 |
  \lcBarStop #120 ##f \lcBarStart #126 #0 "e" "e" "e"8. \lcBarStop #124 ##f \lcBarStop #125 ##f \markup \overlay { \raise #2.4 "d" \raise #4.8 "6" }16 \lcBarStart #127 #1 "é" "é" \lcBarStart #128 #3 "h" "h" \markup \overlay { \raise #2.4 "é" \raise #4.8 "d" \raise #7.2 "h" }8 \lcBarStart #129 #2 "↹" "↹" \markup \overlay { \raise #4.8 "↹" }16 \lcBarStop #127 ##f \markup \overlay { \raise #2.4 "." }16 \lcBarStop #126 ##f \lcBarStop #128 ##f \lcBarStop #129 ##f \lcBarStart #130 #0 "i" "i" \lcBarStart #131 #3 "d" "d" \markup \overlay { "i" \raise #2.4 "⥘" \raise #7.2 "d" }8. \markup \overlay { \raise #2.4 "u" }16 \lcBarStart #132 #1 "." "." \lcBarStart #133 #2 "b" "b" \markup \overlay { \raise #2.4 "." \raise #4.8 "b" }8. \lcBarStop #130 ##f "q"16 |
  \lcBarStop #131 ##f \lcBarStart #134 #0 "a" "a" \lcBarStart #135 #3 "h" "h" \markup \overlay { "a" \raise #7.2 "h" }16 \lcBarStop #132 ##f \lcBarStop #133 ##f \markup \overlay { \raise #2.4 "." \raise #4.8 "b" }16 \markup \overlay { \raise #2.4 "⥘" \raise #4.8 "é" }16. \markup \overlay { \raise #2.4 "o" \raise #4.8 "." }32 \lcBarStart #136 #1 "é" "é" \lcBarStart #137 #2 "⥓" "⥓" \markup \overlay { \raise #2.4 "é" \raise #4.8 "⥓" }16 \lcBarStop #134 ##f "a"16 "i"16. "e"32 \lcBarStop #135 ##f \lcBarStop #136 ##f \lcBarStop #137 ##f \lcBarStart #138 #0 "u" "u" \lcBarStart #139 #1 "é" "é" \lcBarStart #140 #3 "c" "c" \markup \overlay { "u" \raise #2.4 "é" \raise #4.8 "⥓" \raise #7.2 "c" }8 \markup \overlay { \raise #4.8 "d" }16 \markup \overlay { \raise #4.8 "⥓" }16 \lcBarStop #138 ##f \lcBarStop #139 ##f \lcBarStop #140 ##f \lcBarStart #141 #0 "q" "q" \lcBarStart #142 #1 "b" "b" \lcBarStart #143 #3 "z" "z" \markup \overlay { "q" \raise #2.4 "b" \raise #7.2 "z" }8 \markup \overlay { \raise #4.8 "⥓" }16 \markup \overlay { \raise #4.8 "d" }16 |
  \lcBarStop #141 ##f \lcBarStop #142 ##f \lcBarStop #143 ##f \lcBarStart #144 #0 "y" "y" \lcBarStart #145 #2 "d" "d" \lcBarStart #146 #3 "⥎" "⥎" \markup \overlay { "y" \raise #4.8 "d" \raise #7.2 "⥎" }8 \markup \overlay { \raise #2.4 "u" }8 \lcBarStart #147 #1 "é" "é" \markup \overlay { \raise #2.4 "é" }16 \lcBarStop #146 ##f \markup \overlay { \raise #7.2 "t" }16 \markup \overlay { \raise #7.2 "⥎" }16 \markup \overlay { \raise #7.2 "t" }16 \lcBarStop #144 ##f \lcBarStop #145 ##f \lcBarStop #147 ##f \lcBarStart #148 #0 "y" "y" \lcBarStart #149 #1 "d" "d" \markup \overlay { "y" \raise #2.4 "d" \raise #4.8 "⥎" \raise #7.2 "s" }8. \markup \overlay { \raise #4.8 "⥎" \raise #7.2 "s" }16 \lcBarStop #148 ##f \lcBarStop #149 ##f \lcBarStart #150 #1 "d" "d" \lcBarStart #151 #2 "z" "z" \lcBarStart #152 #3 "t" "t" \markup \overlay { "q" \raise #2.4 "d" \raise #4.8 "z" \raise #7.2 "t" }8 \lcBarStart #153 #0 "." "." "."16 \lcBarStop #152 ##f \markup \overlay { \raise #7.2 "v" }16 |
  \lcBarStop #150 ##f \lcBarStop #151 ##f \lcBarStop #153 ##f \lcBarStart #154 #0 "." "." \lcBarStart #155 #1 "é" "é" \lcBarStart #156 #2 "⥎" "⥎" \markup \overlay { "." \raise #2.4 "é" \raise #4.8 "⥎" \raise #7.2 "g" }8. \markup \overlay { \raise #7.2 "g" }16 \lcBarStop #154 ##f \markup \overlay { "⥣" \raise #7.2 "n" }8 \markup \overlay { "o" \raise #7.2 "r" }8 \lcBarStop #155 ##f \lcBarStop #156 ##f \lcBarStart #157 #0 "u" "u" \lcBarStart #158 #2 "⥎" "⥎" \lcBarStart #159 #3 "⥥" "⥥" \markup \overlay { "u" \raise #4.8 "⥎" \raise #7.2 "⥥" }16 \markup \overlay { \raise #2.4 "é" }16 \markup \overlay { \raise #2.4 "b" }16 \markup \overlay { \raise #2.4 "à" }16 \lcBarStop #158 ##f \lcBarStart #160 #1 "d" "d" \markup \overlay { \raise #2.4 "d" }16 \markup \overlay { \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "t" }16 \markup \overlay { \raise #4.8 "s" }16 |
  \lcBarStop #157 ##f \lcBarStop #160 ##f \lcBarStart #161 #0 "." "." \lcBarStart #162 #2 "⥤" "⥤" \markup \overlay { "." \raise #4.8 "⥤" }16 \markup \overlay { \raise #2.4 "d" }16 \markup \overlay { \raise #2.4 "h" }16 \markup \overlay { \raise #2.4 "6" }16 \lcBarStart #163 #1 "z" "z" \markup \overlay { \raise #2.4 "z" }16 \lcBarStop #162 ##f \lcBarStart #164 #2 "⥤" "⥤" \markup \overlay { \raise #4.8 "⥤" }16 \lcBarStop #159 ##f \markup \overlay { \raise #7.2 "r" }16 \markup \overlay { \raise #7.2 "r" }16 \lcBarStop #161 ##f \lcBarStop #164 ##f \lcBarStart #165 #0 "é" "é" \lcBarStart #166 #2 "⥎" "⥎" \lcBarStart #167 #3 "g" "g" \lcBarStart #168 #4 "r" "r" \markup \overlay { "é" \raise #4.8 "⥎" \raise #7.2 "g" \raise #9.6 "r" }16 \lcBarStop #163 ##f \markup \overlay { \raise #2.4 "z" }16 \markup \overlay { \raise #2.4 "6" }16 \markup \overlay { \raise #2.4 "h" }16 \lcBarStop #167 ##f \lcBarStart #169 #1 "6" "6" \markup \overlay { \raise #2.4 "6" }16 \lcBarStop #166 ##f \lcBarStart #170 #2 "⥎" "⥎" \markup \overlay { \raise #4.8 "⥎" }16 \lcBarStop #168 ##f \lcBarStart #171 #3 "n" "n" \markup \overlay { \raise #7.2 "n" }16 \lcBarStop #169 ##f \markup \overlay { \raise #2.4 "d" }16 |
  \lcBarStop #165 ##f \lcBarStart #172 #0 "e" "e" \lcBarStart #173 #1 "h" "h" \markup \overlay { "e" \raise #2.4 "h" }16 \lcBarStop #170 ##f \markup \overlay { \raise #4.8 "Ϟ" }16 \markup \overlay { \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "t" }16 \lcBarStop #171 ##f \lcBarStart #174 #2 "⥎" "⥎" \lcBarStart #175 #3 "s" "s" \markup \overlay { \raise #4.8 "⥎" \raise #7.2 "s" }8 \lcBarStop #173 ##f \lcBarStart #176 #1 "h" "h" \markup \overlay { \raise #2.4 "h" }8 \lcBarStop #172 ##f \lcBarStop #174 ##f \lcBarStop #175 ##f \lcBarStart #177 #0 "w" "w" \lcBarStart #178 #3 "t" "t" \markup \overlay { "w" \raise #7.2 "t" }8 \lcBarStop #176 ##f \markup \overlay { \raise #2.4 "h" }8 \markup \overlay { \raise #2.4 "d" }8 \lcBarStart #179 #2 "h" "h" \markup \overlay { \raise #4.8 "h" }16 \markup \overlay { \raise #2.4 "b" }16 |
  \lcBarStop #177 ##f \lcBarStop #179 ##f \lcBarStart #180 #0 "e" "e" \lcBarStart #181 #1 "⥓" "⥓" \markup \overlay { "e" \raise #2.4 "⥓" }8 \lcBarStart #182 #2 "h" "h" \markup \overlay { \raise #4.8 "h" }8 \lcBarStop #178 ##f \lcBarStart #183 #3 "⥎" "⥎" \markup \overlay { \raise #7.2 "⥎" }16 \lcBarStop #180 ##f "e"16 "q"16. "3"32 \lcBarStop #181 ##f \lcBarStop #182 ##f \lcBarStop #183 ##f \lcBarStart #184 #1 "⥓" "⥓" \lcBarStart #185 #2 "h" "h" \lcBarStart #186 #3 "⥎" "⥎" \markup \overlay { "è" \raise #2.4 "⥓" \raise #4.8 "h" \raise #7.2 "⥎" }8 "p"8 \lcBarStart #187 #0 "è" "è" "è"16 \lcBarStop #184 ##f \lcBarStart #188 #1 "b" "b" \markup \overlay { \raise #2.4 "b" }16 \lcBarStop #186 ##f \lcBarStart #189 #3 "Ϟ" "Ϟ" \markup \overlay { \raise #7.2 "Ϟ" }16 \lcBarStop #185 ##f \markup \overlay { \raise #4.8 "d" }16 |
  \lcBarStop #187 ##f \lcBarStop #188 ##f \lcBarStop #189 ##f \lcBarStart #190 #0 "y" "y" \markup \overlay { "y" \raise #2.4 "é" \raise #4.8 "↹" \raise #7.2 "⥎" }32*5 \markup \overlay { \raise #2.4 "⥎" }32 \markup \overlay { \raise #2.4 "t" }32 \markup \overlay { \raise #2.4 "s" }32 \lcBarStart #191 #2 "n" "n" \markup \overlay { \raise #4.8 "n" }16 \lcBarStart #192 #1 "d" "d" \markup \overlay { \raise #2.4 "d" }8 \lcBarStop #191 ##f \markup \overlay { \raise #4.8 "s" }16 \lcBarStop #190 ##f \lcBarStop #192 ##f \lcBarStart #193 #0 "w" "w" \markup \overlay { "w" \raise #2.4 "d" \raise #4.8 "t" }32*5 \markup \overlay { \raise #2.4 "b" }32 \markup \overlay { \raise #2.4 "⥓" }32 \markup \overlay { \raise #2.4 "d" }32 \lcBarStart #194 #2 "h" "h" \markup \overlay { \raise #4.8 "h" }8 \lcBarStart #195 #1 "b" "b" \markup \overlay { \raise #2.4 "b" }16 \lcBarStop #194 ##f \markup \overlay { \raise #4.8 "d" }16 |
  \lcBarStop #193 ##f \lcBarStop #195 ##f \lcBarStart #196 #0 "e" "e" \lcBarStart #197 #1 "o" "o" \lcBarStart #198 #3 "⥓" "⥓" \markup \overlay { "e" \raise #2.4 "o" \raise #7.2 "⥓" }8 \markup \overlay { \raise #4.8 "é" }8 \lcBarStop #196 ##f \lcBarStop #197 ##f \lcBarStop #198 ##f \lcBarStart #199 #0 "a" "a" \lcBarStart #200 #1 "o" "o" \lcBarStart #201 #2 "é" "é" \markup \overlay { "a" \raise #2.4 "o" \raise #4.8 "é" }16 \markup \overlay { \raise #7.2 "⥎" }8 \markup \overlay { \raise #7.2 "t" }32 \markup \overlay { \raise #7.2 "s" }32 \lcBarStop #199 ##f \lcBarStop #200 ##f \lcBarStop #201 ##f \lcBarStart #202 #0 "i" "i" \lcBarStart #203 #1 "⥘" "⥘" \lcBarStart #204 #2 "é" "é" \lcBarStart #205 #3 "❜" "❜" \markup \overlay { "i" \raise #2.4 "⥘" \raise #4.8 "é" \raise #7.2 "❜" }8 \lcBarStart #206 #4 "t" "t" \markup \overlay { \raise #9.6 "t" }8 \lcBarStop #203 ##f \lcBarStop #204 ##f \lcBarStop #205 ##f \lcBarStart #207 #1 "." "." \markup \overlay { \raise #2.4 "." }32 \lcBarStop #206 ##f \markup \overlay { \raise #4.8 "t" }32 \markup \overlay { \raise #4.8 "g" }32 \markup \overlay { \raise #4.8 "n" }32 \markup \overlay { \raise #4.8 "r" }8 |
  \lcBarStop #202 ##f \lcBarStop #207 ##f \lcBarStart #208 #0 "e" "e" "e"8 \lcBarStart #209 #1 "h" "h" \markup \overlay { \raise #2.4 "h" \raise #4.8 "z" }8 \markup \overlay { \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "t" }32 \markup \overlay { \raise #4.8 "⥎" }32 \lcBarStart #210 #2 "z" "z" \markup \overlay { \raise #4.8 "z" }16 \lcBarStop #209 ##f \lcBarStart #211 #1 "h" "h" \markup \overlay { \raise #2.4 "h" }16 \lcBarStop #208 ##f \lcBarStart #212 #0 "i" "i" "i"8 \lcBarStop #210 ##f \lcBarStop #211 ##f \markup \overlay { \raise #2.4 "h" \raise #4.8 "z" }8 \lcBarStart #213 #1 "b" "b" \lcBarStart #214 #3 "c" "c" \markup \overlay { \raise #2.4 "b" \raise #4.8 "h" \raise #7.2 "c" }8. \markup \overlay { \raise #4.8 "❜" }16 |
  \lcBarStop #212 ##f \lcBarStop #213 ##f \lcBarStop #214 ##f \lcBarStart #215 #1 "o" "o" \lcBarStart #216 #2 "h" "h" \markup \overlay { \raise #2.4 "o" \raise #4.8 "h" }8 \lcBarStart #217 #0 "è" "è" "è"8 \lcBarStop #215 ##f \markup \overlay { \raise #2.4 "i" }8. \markup \overlay { \raise #2.4 "o" }16 \lcBarStop #216 ##f \markup \overlay { \raise #2.4 "?" \raise #4.8 "b" \raise #7.2 "h" }4. \lcBarStop #217 ##f "⏚"8 |
}

\score {
  \new PianoStaff <<
    \context Staff = "md" { \md }
    \new Lyrics { \parolesAutoA }
    \context Staff = "mg" { \clef bass \mg }
  >>
  \header { piece = "Allemande" }
  \layout { }

  \midi {
    \tempo 4 = 60
  }
}


global =  {
  \time 4/4 \key mi \minor
}

% Gigue
sop =  \relative do' {
  \global
  \voiceOne
  r8 mi sol fad16 mi si'4 mi,8 la
  sol4 fad sol re8. mi16
  re4 do8. re16 si4 la
  si la8. re16 r8 mi sol fad16 mi
  fad4 ~ fad8 re16 sol mi8 fad16 sol la8 ~ la32_([ sol fad mi])
  r8 si'8 re do16 si do4 si
  si4. la8 la si16 la sol8. fad32 sol fad2 si
  \bar ":..:"
  % Second part
  fad8 sol16 mi red4 mi8 fad16 re dod8 re16 mi
  red4 mi8 fa?16 re do2
  do8. si16 la4 si ~ si8. si16
  dod4. la'16 red, mi4 fad
  r8 si16 fad sol4 r8 la16 mi fad4
  r r8 sol16 si, dod8. re16 re8 mi16 dod
  \barNumberCheck #15
  <fad, la re>4 r8 re''16 la si2 % FIXME : chord accros the two staves (fad la on left and re on right)
  si4. la8 fad sol16 mi mi8. red16
  <sold, si mi>4 ~ <sold si mi>8. <la red>16 <si mi>2\fermata
  \bar ":|."
}

alt =  \relative do' {
  \global
  \voiceTwo
  s1
  s4 mi8. red16 mi4 si8. do16
  do8. si16 si8 la la sol sol8. fad16
  sol8 s s4 re' dod
  re8. \gomg \stemNeutral la16 \gomd \stemDown s2.
  re4 s r8 mi sol8. red16
  mi2 red4 mi
  red2 <red fad>
  % Second part
  s1
  s4 si si la
  la8 s s2.
  s1
  s4 r8 mi'16 si dod4 r8 re16 la
  si2 la4 s4
  s2 r4 r8 mi'16 si
  do4 ~ do8. dod16 si4 s
  s1
}

ten =  \relative do' {
  \global
  \voiceOne
  s1*4
  s4 si4 ~ si la ~
  la << si \\ sold >> la s
  r8 mi sol fad16 mi fad4 sol8 la
  si4 fad8. si16 ~ si2
  % Second part
  r4 \stemNeutral si8 do16 la sold4 la8. sol16
  \Up fad4 s4 r16 mi16_( fad sol) la8. mi16
  fad8. sol16 sol8. fad16 sol4 re8 sol
  \barNumberCheck #12
  la2 sol4 la8. fad16 ~
  <fad si>4 ~ si la s
  r8 re, sol4 sol8. fad16 << sol4 \\ mi >>
  re2 re4 mi
  mi4 ~ mi8. la16 la8. sol16 <fad la>4
  mi si8 mi16 fad sold2\fermata
}

bas =  \relative do' {
  \global
  \voiceTwo
  r2 r8 si do si16 la
  si8 mi,16 mi' s4 r8 mi, sol fad16 mi
  fad8 re16 sol mi8 fad sol8. si,16 do8 la16 re
  \stemUp sol,8 re'16 sol^~ \stemDown sol8 sol16 fad mi2
  re4~ re8 si do2
  si la4 si
  do2 si
  r8 si4. ~ si2
  % Second part
  s1
  si8 do16 la sold4 la2
  r8 re ~ re4 r8 sol,4.
  sol'4 fad sol8. mi16 ~ mi8. red16 ~
  red4 mi la, re
  sol,2 la
  r8 re,8 fad4 sol sold
  la2 red8. mi16 si4
  r8 mi,4. ~ mi2_\fermata
}

md =  { \simultaneous { \alt \sop } }
mg =  {
  \mergeDifferentlyDottedOn
  \simultaneous { \bas \ten }
}

% Généré automatiquement par lilypond/generer_paroles.py.
% Ne pas éditer à la main : modifier regles.txt puis relancer le script.
parolesAutoB = \lyricmode {
  "⏚"8 "h"8 "z"8 "c"16 "h"16 \lcBarStart #1 #1 "t" "t" \markup \overlay { \raise #2.4 "t" }8 "b"8 \lcBarStop #1 ##f \markup \overlay { "à" \raise #2.4 "h" }8 \lcBarStart #2 #1 "⥎" "⥎" \markup \overlay { "b" \raise #2.4 "⥎" }16 "é"16 |
  \lcBarStop #2 ##f \lcBarStart #3 #1 "z" "z" \markup \overlay { "b" \raise #2.4 "z" }8 "o"16 "h"16 \lcBarStop #3 ##f \lcBarStart #4 #1 "c" "c" \markup \overlay { "h" \raise #2.4 "c" }8. "❜"16 \lcBarStop #4 ##f \lcBarStart #5 #1 "h" "h" \lcBarStart #6 #2 "z" "z" \markup \overlay { \raise #2.4 "h" \raise #4.8 "z" }8 "o"8 \lcBarStop #5 ##f \lcBarStop #6 ##f \lcBarStart #7 #1 "b" "b" \lcBarStart #8 #2 "d" "d" \markup \overlay { "." \raise #2.4 "b" \raise #4.8 "d" }8 "⥘"16 \lcBarStop #7 ##f \lcBarStop #8 ##f \markup \overlay { "o" \raise #2.4 "⥓" \raise #4.8 "h" }16 |
  \lcBarStart #9 #1 "⥓" "⥓" \lcBarStart #10 #2 "d" "d" \markup \overlay { "⥘" \raise #2.4 "⥓" \raise #4.8 "d" }8 "u"16 \lcBarStop #9 ##f \markup \overlay { "." \raise #2.4 "b" }16 \lcBarStop #10 ##f \lcBarStart #11 #2 "⥓" "⥓" \markup \overlay { "o" \raise #2.4 "b" \raise #4.8 "⥓" }8 \lcBarStart #12 #0 "⥘" "⥘" \lcBarStart #13 #1 "é" "é" \markup \overlay { "⥘" \raise #2.4 "é" }16 \lcBarStop #11 ##f \markup \overlay { \raise #4.8 "d" }16 \lcBarStop #12 ##f \lcBarStop #13 ##f \lcBarStart #14 #2 "b" "b" \markup \overlay { "." \raise #2.4 "é" \raise #4.8 "b" }8 \lcBarStart #15 #1 "." "." \markup \overlay { \raise #2.4 "." }16 "i"16 \lcBarStop #14 ##f \lcBarStop #15 ##f \lcBarStart #16 #1 "." "." \lcBarStart #17 #2 "é" "é" \markup \overlay { "a" \raise #2.4 "." \raise #4.8 "é" }8 "e"16 \lcBarStop #16 ##f \markup \overlay { "u" \raise #2.4 "⥘" }16 |
  \lcBarStop #17 ##f \lcBarStart #18 #2 "b" "b" \markup \overlay { "q" \raise #2.4 "." \raise #4.8 "b" }8 "u"16 \lcBarStart #19 #0 "." "." "."16 \lcBarStop #18 ##f \lcBarStart #20 #1 "é" "é" \markup \overlay { \raise #2.4 "é" }8 \lcBarStop #19 ##f "."16 \lcBarStop #20 ##f \markup \overlay { "⥘" \raise #2.4 "d" }16 \lcBarStart #21 #0 "o" "o" \lcBarStart #22 #1 "d" "d" \markup \overlay { "o" \raise #2.4 "d" }8 \markup \overlay { \raise #4.8 "h" }8 \lcBarStop #22 ##f \lcBarStart #23 #1 "↹" "↹" \markup \overlay { \raise #2.4 "↹" \raise #4.8 "z" }8 \markup \overlay { \raise #4.8 "c" }16 \markup \overlay { \raise #4.8 "h" }16 |
  \lcBarStop #21 ##f \lcBarStop #23 ##f \lcBarStart #24 #0 "u" "u" \lcBarStart #25 #2 "c" "c" \markup \overlay { "u" \raise #2.4 "d" \raise #4.8 "c" }8. \markup \overlay { \raise #2.4 "é" }16 \lcBarStart #26 #1 "b" "b" \markup \overlay { \raise #2.4 "b" }8 \lcBarStop #24 ##f \lcBarStop #25 ##f \lcBarStart #27 #0 "i" "i" \markup \overlay { "i" \raise #4.8 "d" }16 \markup \overlay { \raise #4.8 "z" }16 \lcBarStop #27 ##f \lcBarStart #28 #0 "a" "a" \markup \overlay { "a" \raise #4.8 "h" }8 \markup \overlay { \raise #4.8 "c" }16 \markup \overlay { \raise #4.8 "z" }16 \lcBarStop #26 ##f \lcBarStart #29 #1 "é" "é" \markup \overlay { \raise #2.4 "é" \raise #4.8 "⥎" }32*5 \markup \overlay { \raise #4.8 "z" }32 \markup \overlay { \raise #4.8 "c" }32 \markup \overlay { \raise #4.8 "h" }32 |
  \lcBarStop #28 ##f \lcBarStart #30 #0 "i" "i" \lcBarStart #31 #2 "d" "d" \markup \overlay { "i" \raise #4.8 "d" }8 \markup \overlay { \raise #7.2 "t" }8 \lcBarStop #29 ##f \lcBarStop #31 ##f \lcBarStart #32 #1 "?" "?" \lcBarStart #33 #2 "b" "b" \markup \overlay { \raise #2.4 "?" \raise #4.8 "b" \raise #7.2 "n" }8 \markup \overlay { \raise #7.2 "s" }16 \markup \overlay { \raise #7.2 "t" }16 \lcBarStop #30 ##f \lcBarStop #32 ##f \lcBarStop #33 ##f \lcBarStart #34 #0 "e" "e" \lcBarStart #35 #1 "é" "é" \lcBarStart #36 #3 "s" "s" \markup \overlay { "e" \raise #2.4 "é" \raise #7.2 "s" }8 \markup \overlay { \raise #4.8 "h" }8 \lcBarStop #34 ##f \lcBarStop #35 ##f \lcBarStop #36 ##f \lcBarStart #37 #0 "i" "i" \lcBarStart #38 #2 "t" "t" \markup \overlay { "i" \raise #2.4 "z" \raise #4.8 "t" }8. \markup \overlay { \raise #2.4 "❜" }16 |
  \lcBarStop #37 ##f \lcBarStop #38 ##f \lcBarStart #39 #0 "a" "a" \lcBarStart #40 #2 "h" "h" \lcBarStart #41 #3 "t" "t" \markup \overlay { "a" \raise #4.8 "h" \raise #7.2 "t" }8 \markup \overlay { \raise #2.4 "o" }8 \markup \overlay { \raise #2.4 "." }8 \lcBarStop #41 ##f \lcBarStart #42 #3 "⥎" "⥎" \markup \overlay { \raise #2.4 "⥘" \raise #7.2 "⥎" }16 \markup \overlay { \raise #2.4 "o" }16 \lcBarStop #39 ##f \lcBarStop #40 ##f \lcBarStop #42 ##f \lcBarStart #43 #0 "i" "i" \lcBarStart #44 #1 "⥘" "⥘" \lcBarStart #45 #2 "❜" "❜" \markup \overlay { "i" \raise #2.4 "⥘" \raise #4.8 "❜" \raise #7.2 "⥎" }8 \markup \overlay { \raise #7.2 "t" }16 \markup \overlay { \raise #7.2 "⥎" }16 \lcBarStop #44 ##f \lcBarStop #45 ##f \lcBarStart #46 #2 "h" "h" \lcBarStart #47 #3 "z" "z" \markup \overlay { \raise #2.4 "." \raise #4.8 "h" \raise #7.2 "z" }8 \lcBarStart #48 #1 "é" "é" \markup \overlay { \raise #2.4 "é" }16 \lcBarStop #47 ##f \markup \overlay { \raise #7.2 "c" }32 \markup \overlay { \raise #7.2 "z" }32 |
  \lcBarStop #43 ##f \lcBarStop #46 ##f \lcBarStop #48 ##f \lcBarStart #49 #1 "b" "b" \lcBarStart #50 #2 "❜" "❜" \lcBarStart #51 #3 "c" "c" \markup \overlay { \raise #2.4 "b" \raise #4.8 "❜" \raise #7.2 "c" }8 \lcBarStart #52 #0 "i" "i" "i"8 \lcBarStop #49 ##f \markup \overlay { \raise #2.4 "⥘" }8. \lcBarStart #53 #1 "b" "b" \markup \overlay { \raise #2.4 "b" }16 \lcBarStop #50 ##f \lcBarStop #51 ##f \markup \overlay { \raise #4.8 "❜" \raise #7.2 "c" \raise #9.6 "t" }2 |
  \lcBarStop #52 ##f \lcBarStop #53 ##f "c"8 "z"16 "h"16 \lcBarStart #54 #1 "❜" "❜" \markup \overlay { "b" \raise #2.4 "❜" }8 "à"16 "é"16 \lcBarStop #54 ##f \lcBarStart #55 #0 "?" "?" \markup \overlay { "?" \raise #2.4 "h" }8 \markup \overlay { \raise #2.4 "c" }16 \markup \overlay { \raise #2.4 "d" }16 \lcBarStop #55 ##f \lcBarStart #56 #0 "é" "é" \markup \overlay { "é" \raise #2.4 "↹" }8 \markup \overlay { \raise #2.4 "d" }16 \lcBarStop #56 ##f \markup \overlay { "." \raise #2.4 "h" }16 |
  \lcBarStart #57 #1 "⥘" "⥘" \lcBarStart #58 #2 "❜" "❜" \markup \overlay { "i" \raise #2.4 "⥘" \raise #4.8 "❜" }8 "a"16 "e"16 \lcBarStop #57 ##f \lcBarStop #58 ##f \lcBarStart #59 #0 "w" "w" \lcBarStart #60 #1 "b" "b" \markup \overlay { "w" \raise #2.4 "b" \raise #4.8 "h" }8 \markup \overlay { \raise #4.8 "6" }16 \markup \overlay { \raise #4.8 "d" }16 \lcBarStop #59 ##f \lcBarStop #60 ##f \lcBarStart #61 #0 "e" "e" \lcBarStart #62 #2 "b" "b" \lcBarStart #63 #3 "⥓" "⥓" \markup \overlay { "e" \raise #4.8 "b" \raise #7.2 "⥓" }16 \markup \overlay { \raise #2.4 "o" }16 \markup \overlay { \raise #2.4 "⥘" }16 \markup \overlay { \raise #2.4 "." }16 \lcBarStop #62 ##f \lcBarStart #64 #2 "é" "é" \markup \overlay { \raise #4.8 "é" }8. \markup \overlay { \raise #2.4 "o" }16 |
  \lcBarStop #61 ##f \lcBarStop #63 ##f \lcBarStop #64 ##f \lcBarStart #65 #1 "⥘" "⥘" \lcBarStart #66 #3 "⥓" "⥓" \markup \overlay { \raise #2.4 "⥘" \raise #4.8 "é" \raise #7.2 "⥓" }8 \lcBarStart #67 #0 "u" "u" "u"16 \lcBarStop #65 ##f \lcBarStop #66 ##f \markup \overlay { \raise #2.4 "." \raise #4.8 "b" }16 \lcBarStart #68 #2 "é" "é" \markup \overlay { \raise #2.4 "." \raise #4.8 "é" }8. \markup \overlay { \raise #2.4 "⥘" }16 \lcBarStop #67 ##f \lcBarStop #68 ##f \lcBarStart #69 #1 "." "." \lcBarStart #70 #2 "b" "b" \markup \overlay { \raise #2.4 "." \raise #4.8 "b" }8 \lcBarStart #71 #0 "q" "q" "q"8 \lcBarStop #69 ##f \markup \overlay { \raise #2.4 "u" }8 \lcBarStart #72 #1 "." "." \markup \overlay { \raise #2.4 "." }16 \lcBarStop #70 ##f \markup \overlay { \raise #4.8 "b" }16 |
  \lcBarStop #71 ##f \lcBarStop #72 ##f \lcBarStart #73 #1 "é" "é" \lcBarStart #74 #2 "↹" "↹" \markup \overlay { "." \raise #2.4 "é" \raise #4.8 "↹" }4 \lcBarStart #75 #0 "⥘" "⥘" "⥘"8 \lcBarStop #74 ##f \markup \overlay { \raise #4.8 "⥎" }16 \markup \overlay { \raise #4.8 "❜" }16 \lcBarStop #73 ##f \lcBarStop #75 ##f \lcBarStart #76 #1 "." "." \lcBarStart #77 #2 "h" "h" \markup \overlay { \raise #2.4 "." \raise #4.8 "h" }8. \lcBarStart #78 #0 "o" "o" "o"16 \lcBarStop #76 ##f \lcBarStop #77 ##f \lcBarStart #79 #2 "c" "c" \markup \overlay { \raise #2.4 "é" \raise #4.8 "c" }8. \lcBarStop #78 ##f \lcBarStart #80 #0 "❟" "❟" \lcBarStart #81 #1 "⥘" "⥘" \markup \overlay { "❟" \raise #2.4 "⥘" }16 |
  \lcBarStop #79 ##f \lcBarStart #82 #2 "b" "b" \markup \overlay { \raise #4.8 "b" }8 \markup \overlay { \raise #7.2 "t" }16 \markup \overlay { \raise #7.2 "c" }16 \lcBarStop #80 ##f \lcBarStop #81 ##f \lcBarStart #83 #0 "o" "o" \lcBarStart #84 #4 "z" "z" \markup \overlay { "o" \raise #9.6 "z" }8 \markup \overlay { \raise #7.2 "h" }16 \lcBarStop #82 ##f \markup \overlay { \raise #2.4 "b" }16 \lcBarStop #83 ##f \lcBarStop #84 ##f \lcBarStart #85 #0 "e" "e" \lcBarStart #86 #1 "é" "é" \lcBarStart #87 #2 "↹" "↹" \markup \overlay { "e" \raise #2.4 "é" \raise #4.8 "↹" }8 \markup \overlay { \raise #7.2 "⥎" }16 \markup \overlay { \raise #7.2 "h" }16 \lcBarStop #85 ##f \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStart #88 #0 "u" "u" \lcBarStart #89 #2 "c" "c" \markup \overlay { "u" \raise #4.8 "c" }8 \markup \overlay { \raise #2.4 "d" }16 \markup \overlay { \raise #2.4 "é" }16 |
  \lcBarStop #88 ##f \lcBarStop #89 ##f \lcBarStart #90 #0 "q" "q" \lcBarStart #91 #2 "b" "b" \markup \overlay { "q" \raise #4.8 "b" }8 \markup \overlay { \raise #2.4 "u" }8 \lcBarStart #92 #1 "." "." \markup \overlay { \raise #2.4 "." }8 \markup \overlay { \raise #7.2 "z" }16 \lcBarStop #91 ##f \markup \overlay { \raise #4.8 "b" }16 \lcBarStop #90 ##f \lcBarStop #92 ##f \lcBarStart #93 #0 "e" "e" \lcBarStart #94 #2 "é" "é" \markup \overlay { "e" \raise #2.4 "." \raise #4.8 "é" \raise #7.2 "↹" }8. \markup \overlay { \raise #2.4 "⥘" \raise #7.2 "d" }16 \lcBarStop #94 ##f \lcBarStart #95 #1 "o" "o" \lcBarStart #96 #2 "." "." \markup \overlay { \raise #2.4 "o" \raise #4.8 "." \raise #7.2 "d" }8 \markup \overlay { \raise #7.2 "h" }16 \markup \overlay { \raise #7.2 "↹" }16 |
  \lcBarStop #93 ##f \lcBarStop #95 ##f \lcBarStop #96 ##f \lcBarStart #97 #1 "u" "u" \lcBarStart #98 #2 "⥘" "⥘" \lcBarStart #99 #3 "é" "é" \lcBarStart #100 #4 "d" "d" \markup \overlay { \raise #2.4 "u" \raise #4.8 "⥘" \raise #7.2 "é" \raise #9.6 "d" }8 "p"8 \lcBarStop #98 ##f \lcBarStop #99 ##f \lcBarStop #100 ##f \lcBarStart #101 #0 "y" "y" "y"8 \markup \overlay { \raise #4.8 "n" }16 \markup \overlay { \raise #4.8 "⥎" }16 \lcBarStop #97 ##f \lcBarStop #101 ##f \lcBarStart #102 #3 "t" "t" \markup \overlay { "q" \raise #2.4 "u" \raise #7.2 "t" }4 \lcBarStart #103 #0 "w" "w" \lcBarStart #104 #1 "o" "o" \markup \overlay { "w" \raise #2.4 "o" }8 \markup \overlay { \raise #4.8 "h" }16 \markup \overlay { \raise #4.8 "b" }16 |
  \lcBarStop #102 ##f \lcBarStop #103 ##f \lcBarStop #104 ##f \lcBarStart #105 #0 "e" "e" \lcBarStart #106 #1 "o" "o" \lcBarStart #107 #2 "⥓" "⥓" \markup \overlay { "e" \raise #2.4 "o" \raise #4.8 "⥓" \raise #7.2 "t" }4. \lcBarStart #108 #3 "⥎" "⥎" \markup \overlay { \raise #7.2 "⥎" }16 \lcBarStop #106 ##f \lcBarStop #107 ##f \markup \overlay { \raise #2.4 "é" \raise #4.8 "↹" }16 \lcBarStop #105 ##f \lcBarStop #108 ##f \lcBarStart #109 #0 "❟" "❟" \lcBarStart #110 #1 "é" "é" \lcBarStart #111 #2 "b" "b" \markup \overlay { "❟" \raise #2.4 "é" \raise #4.8 "b" \raise #7.2 "c" }8 \markup \overlay { \raise #7.2 "z" }16 \lcBarStop #109 ##f \lcBarStop #110 ##f \markup \overlay { "o" \raise #2.4 "." \raise #7.2 "h" }16 \lcBarStop #111 ##f \lcBarStart #112 #0 "i" "i" \lcBarStart #113 #1 "⥘" "⥘" \lcBarStart #114 #2 "é" "é" \markup \overlay { "i" \raise #2.4 "⥘" \raise #4.8 "é" \raise #7.2 "h" }8. \markup \overlay { \raise #7.2 "❜" }16 |
  \lcBarStop #112 ##f \lcBarStop #113 ##f \lcBarStop #114 ##f \lcBarStart #115 #1 "o" "o" \lcBarStart #116 #2 "?" "?" \lcBarStart #117 #3 "b" "b" \lcBarStart #118 #4 "h" "h" \markup \overlay { \raise #2.4 "o" \raise #4.8 "?" \raise #7.2 "b" \raise #9.6 "h" }8 \lcBarStart #119 #0 "è" "è" "è"8 \lcBarStop #115 ##f \markup \overlay { \raise #2.4 "i" }8 \markup \overlay { \raise #2.4 "o" }16 \lcBarStop #116 ##f \lcBarStop #117 ##f \lcBarStop #118 ##f \markup \overlay { \raise #2.4 "⥘" \raise #4.8 "é" \raise #7.2 "❜" }16 \markup \overlay { \raise #2.4 "?" \raise #4.8 "b" \raise #7.2 "h" }2 \lcBarStop #119 ##f |
}

\score {
  \context PianoStaff <<
    \context Staff = "md" { \md }
    \new Lyrics { \parolesAutoB }
    \context Staff = "mg" { \clef bass \mg }
  >>
  \header { piece = "Gigue" }
  \layout { }

  \midi {
    \tempo 4 = 69
  }
}

% Courante
global =  {
  \time 6/4 \key mi \minor \partial 4
}

sop =  \relative do'' {
  \global
  \voiceOne
  r8 sol8
  sol4. la8[ sol fad] mi4 si'4. si8
  <sol si>2. mi'4 mi4. red8
  mi4 si4. re8 ~ re4 do4. si8
  la4. la8 si[ dod] re2 ~ re8 dod
  dod2 ~ dod16 dod si lad? si4 si4. lad8
  si2. si2
  \bar ":..:"
  % Second part
  r8 fad8
  fad4. fad8 sol4 la <sold si> <la do>
  do4. do8[ si la] si4 la2
  sol4. do8~ do[ si~] si si si4. la8
  si4. red8 mi2 do4. do8
  si2 sol fad
  mi2. mi2\fermata s4
  \bar ":|."
}

alt =  \relative do' {
  \global
  \voiceTwo
  s4
  <si mi>4 s2. red2 |
  mi2. sol4 la2
  s4 si ~ si mi,2 ~ mi8 sol
  fad2. fad4 sol2 ~
  sol4 fad2 ~ fad4 mi2
  s2. <red fad>2
  % Second part
  s4
  s2. \shiftOn \stemUp mi8 fad s2
  la2. \stemDown sol4 sol4. fad8
  sol4 ~ sol sol fad mi2
  red4. si'8 ~ si4. si8 si4 la
    <<
    {\shiftOn la2 s1}
    \\
    {red,4. red8 mi2 mi4. red8}
    >>
  s2. <sold, si>2 s4
}

ten =  \relative do {
  \global
  \voiceOne
  r4
  mi2. ~ mi4 fad2
  mi1 s2
  r4 r mi ~ mi la2 ~
  la4 la2 si mi4 ~
  mi16 mi re dod re2 ~ re4 dod2
  si fad4 si2
  % Second part
  r4
  si2  si4 \gomd \stemDown do re mi
  re \gomg \stemUp re,2 ~ re4 re2
  s1 s4 mi4
  fad2 mi ~ mi4 fad
  fad2 sol4. la8 si2
  mi,2 si4 mi2 s4
}

bas =  \relative do {
  \global
  \voiceTwo
  s4
  r mi,2 do'4 si2
  r4 mi,2. fad2
  sold2. la
  re2 dod4 si mi2
  fad1 fad2
  r4 si,2 ~ si
  % Second part
  s4
  r4 si4 mi8 re do4 si la8 si16 do
  fad,2. sol4 re2
  \stemNeutral mi4 mi'2 re4 \stemDown do2
  si sold la
  si1 ~ si2
  r4 mi,2 ~ mi_\fermata s4
}

md =  {
  % merge quarter head of quarter dotted and non-dotted
  % (more readable in this piece....)
  \mergeDifferentlyDottedOn
  \simultaneous { \alt \sop } }
mg =  { \simultaneous { \bas \ten } }

% Généré automatiquement par lilypond/generer_paroles.py.
% Ne pas éditer à la main : modifier regles.txt puis relancer le script.
parolesAutoC = \lyricmode {
  "⏚"8 "z"8 |
  \lcBarStart #1 #1 "o" "o" \lcBarStart #2 #4 "z" "z" \markup \overlay { \raise #2.4 "o" \raise #4.8 "b" \raise #7.2 "h" \raise #9.6 "z" }4 \lcBarStart #3 #0 "è" "è" "è"8 \lcBarStop #2 ##f \markup \overlay { \raise #4.8 "⥎" }8 \markup \overlay { \raise #4.8 "z" }8 \markup \overlay { \raise #4.8 "c" }8 \lcBarStop #3 ##f \markup \overlay { "a" \raise #4.8 "h" }4 \lcBarStop #1 ##f \lcBarStart #4 #0 "i" "i" \lcBarStart #5 #1 "⥘" "⥘" \lcBarStart #6 #2 "❜" "❜" \markup \overlay { "i" \raise #2.4 "⥘" \raise #4.8 "❜" \raise #7.2 "t" }4. \markup \overlay { \raise #7.2 "t" }8 |
  \lcBarStop #4 ##f \lcBarStop #5 ##f \lcBarStop #6 ##f \lcBarStart #7 #1 "o" "o" \lcBarStart #8 #2 "h" "h" \lcBarStart #9 #3 "z" "z" \lcBarStart #10 #4 "t" "t" \markup \overlay { \raise #2.4 "o" \raise #4.8 "h" \raise #7.2 "z" \raise #9.6 "t" }4 \lcBarStart #11 #0 "è" "è" "è"2 \lcBarStop #8 ##f \lcBarStop #9 ##f \lcBarStop #10 ##f \markup \overlay { \raise #4.8 "z" \raise #7.2 "r" }4 \lcBarStop #7 ##f \lcBarStop #11 ##f \lcBarStart #12 #0 "y" "y" \lcBarStart #13 #1 "⥎" "⥎" \markup \overlay { "y" \raise #2.4 "⥎" \raise #4.8 "r" }4. \markup \overlay { \raise #4.8 "f" }8 |
  \lcBarStop #12 ##f \lcBarStop #13 ##f \lcBarStart #14 #0 "w" "w" \markup \overlay { "w" \raise #2.4 "r" }4 \lcBarStart #15 #3 "t" "t" \markup \overlay { \raise #7.2 "t" }4 \lcBarStart #16 #1 "o" "o" \markup \overlay { \raise #2.4 "o" }8 \lcBarStart #17 #4 "n" "n" \markup \overlay { \raise #9.6 "n" }8 \lcBarStop #14 ##f \lcBarStart #18 #0 "e" "e" \lcBarStart #19 #2 "h" "h" \markup \overlay { "e" \raise #4.8 "h" }8 \lcBarStop #15 ##f \markup \overlay { \raise #7.2 "⏚" }8 \lcBarStop #16 ##f \lcBarStop #17 ##f \lcBarStart #20 #1 "é" "é" \markup \overlay { \raise #2.4 "é" \raise #7.2 "s" }4. \lcBarStop #19 ##f \markup \overlay { \raise #4.8 "z" \raise #7.2 "t" }8 |
  \lcBarStop #18 ##f \lcBarStart #21 #0 "u" "u" \lcBarStart #22 #2 "c" "c" \lcBarStart #23 #3 "⥎" "⥎" \markup \overlay { "u" \raise #4.8 "c" \raise #7.2 "⥎" }4 \lcBarStop #20 ##f \lcBarStart #24 #1 "é" "é" \markup \overlay { \raise #2.4 "é" }8 \lcBarStop #23 ##f \markup \overlay { \raise #7.2 "⥎" }8 \lcBarStop #21 ##f \lcBarStart #25 #0 "j" "j" \markup \overlay { "j" \raise #7.2 "t" }8 \markup \overlay { \raise #7.2 "g" }8 \lcBarStop #22 ##f \lcBarStop #24 ##f \lcBarStop #25 ##f \lcBarStart #26 #1 "b" "b" \lcBarStart #27 #3 "n" "n" \markup \overlay { "i" \raise #2.4 "b" \raise #4.8 "c" \raise #7.2 "n" }4 \lcBarStart #28 #0 "o" "o" \lcBarStart #29 #2 "z" "z" \markup \overlay { "o" \raise #4.8 "z" }4 \lcBarStop #26 ##f \lcBarStart #30 #1 "h" "h" \markup \overlay { \raise #2.4 "h" }8 \lcBarStop #27 ##f \markup \overlay { \raise #7.2 "g" }8 |
  \lcBarStop #28 ##f \lcBarStart #31 #0 "⥘" "⥘" \lcBarStart #32 #3 "g" "g" \markup \overlay { "⥘" \raise #7.2 "g" }16 \lcBarStop #30 ##f \markup \overlay { \raise #2.4 "h" }16 \markup \overlay { \raise #2.4 "d" }16 \markup \overlay { \raise #2.4 "↹" }16 \lcBarStop #29 ##f \lcBarStart #33 #1 "d" "d" \lcBarStart #34 #2 "c" "c" \markup \overlay { \raise #2.4 "d" \raise #4.8 "c" }16*5 \lcBarStop #32 ##f \markup \overlay { \raise #7.2 "g" }16 \markup \overlay { \raise #7.2 "t" }16 \markup \overlay { \raise #7.2 "⥤" }16 \markup \overlay { \raise #7.2 "t" }4 \lcBarStop #31 ##f \lcBarStop #33 ##f \lcBarStop #34 ##f \lcBarStart #35 #0 "⥘" "⥘" \lcBarStart #36 #1 "↹" "↹" \lcBarStart #37 #2 "h" "h" \markup \overlay { "⥘" \raise #2.4 "↹" \raise #4.8 "h" \raise #7.2 "t" }4. \markup \overlay { \raise #7.2 "⥤" }8 |
  \lcBarStop #35 ##f \lcBarStop #36 ##f \lcBarStop #37 ##f \lcBarStart #38 #1 "b" "b" \lcBarStart #39 #2 "t" "t" \markup \overlay { \raise #2.4 "b" \raise #4.8 "t" }4 \lcBarStart #40 #0 "i" "i" "i"4 \lcBarStop #38 ##f \markup \overlay { \raise #2.4 "⥘" }4 \lcBarStop #39 ##f \markup \overlay { \raise #2.4 "b" \raise #4.8 "❜" \raise #7.2 "c" \raise #9.6 "t" }2 \lcBarStop #40 ##f "⏚"8 "c"8 |
  \lcBarStart #41 #1 "b" "b" \lcBarStart #42 #2 "c" "c" \markup \overlay { \raise #2.4 "b" \raise #4.8 "c" }4 \lcBarStart #43 #0 "i" "i" "i"8 \lcBarStop #42 ##f \markup \overlay { \raise #4.8 "c" }8 \lcBarStop #41 ##f \lcBarStop #43 ##f \lcBarStart #44 #1 "b" "b" \lcBarStart #45 #2 "z" "z" \markup \overlay { "o" \raise #2.4 "b" \raise #4.8 "z" }8 "u"8 \lcBarStop #44 ##f \lcBarStop #45 ##f \lcBarStart #46 #0 "a" "a" \lcBarStart #47 #1 "⥓" "⥓" \lcBarStart #48 #3 "⥎" "⥎" \markup \overlay { "a" \raise #2.4 "⥓" \raise #4.8 "h" \raise #7.2 "⥎" }8 \markup \overlay { \raise #4.8 "c" }8 \lcBarStop #46 ##f \lcBarStop #47 ##f \lcBarStop #48 ##f \markup \overlay { "i" \raise #2.4 "d" \raise #4.8 "Ϟ" \raise #7.2 "t" }4 \lcBarStart #49 #1 "h" "h" \lcBarStart #50 #2 "⥎" "⥎" \lcBarStart #51 #3 "s" "s" \markup \overlay { "e" \raise #2.4 "h" \raise #4.8 "⥎" \raise #7.2 "s" }8 "i"16 "a"16 |
  \lcBarStop #49 ##f \lcBarStop #50 ##f \lcBarStop #51 ##f \lcBarStart #52 #0 "y" "y" \lcBarStart #53 #2 "⥎" "⥎" \lcBarStart #54 #3 "s" "s" \markup \overlay { "y" \raise #2.4 "d" \raise #4.8 "⥎" \raise #7.2 "s" }4 \lcBarStart #55 #1 "u" "u" \markup \overlay { \raise #2.4 "u" }8 \lcBarStop #54 ##f \markup \overlay { \raise #7.2 "s" }8 \markup \overlay { \raise #7.2 "t" }8 \lcBarStop #53 ##f \markup \overlay { \raise #4.8 "⥎" }8 \lcBarStop #52 ##f \markup \overlay { "q" \raise #4.8 "z" \raise #7.2 "t" }4 \lcBarStop #55 ##f \lcBarStart #56 #0 "p" "p" \lcBarStart #57 #1 "u" "u" \lcBarStart #58 #3 "⥎" "⥎" \markup \overlay { "p" \raise #2.4 "u" \raise #4.8 "z" \raise #7.2 "⥎" }4. \markup \overlay { \raise #4.8 "c" }8 |
  \lcBarStop #56 ##f \lcBarStop #57 ##f \lcBarStop #58 ##f \lcBarStart #59 #1 "z" "z" \markup \overlay { "è" \raise #2.4 "z" }4 \lcBarStart #60 #0 "o" "o" "o"8 \lcBarStart #61 #2 "s" "s" \markup \overlay { \raise #4.8 "s" }8 \lcBarStop #59 ##f \lcBarStart #62 #1 "z" "z" \markup \overlay { \raise #2.4 "z" }8 \lcBarStop #61 ##f \lcBarStart #63 #2 "t" "t" \markup \overlay { \raise #4.8 "t" }8 \lcBarStop #60 ##f \lcBarStop #62 ##f \lcBarStart #64 #0 "u" "u" \lcBarStart #65 #1 "c" "c" \markup \overlay { "u" \raise #2.4 "c" }8 \lcBarStop #63 ##f \markup \overlay { \raise #4.8 "t" }8 \lcBarStop #64 ##f \lcBarStop #65 ##f \lcBarStart #66 #0 "a" "a" \lcBarStart #67 #2 "h" "h" \lcBarStart #68 #3 "t" "t" \markup \overlay { "a" \raise #4.8 "h" \raise #7.2 "t" }4 \lcBarStart #69 #1 "o" "o" \markup \overlay { \raise #2.4 "o" }8 \lcBarStop #68 ##f \markup \overlay { \raise #7.2 "⥎" }8 |
  \lcBarStop #66 ##f \lcBarStop #67 ##f \lcBarStop #69 ##f \lcBarStart #70 #0 "i" "i" \lcBarStart #71 #1 "⥘" "⥘" \markup \overlay { "i" \raise #2.4 "⥘" \raise #4.8 "❜" \raise #7.2 "t" }4. \lcBarStart #72 #2 "t" "t" \markup \overlay { \raise #4.8 "t" \raise #7.2 "f" }8 \lcBarStop #70 ##f \lcBarStop #71 ##f \lcBarStart #73 #0 "w" "w" \lcBarStart #74 #1 "o" "o" \lcBarStart #75 #3 "r" "r" \markup \overlay { "w" \raise #2.4 "o" \raise #7.2 "r" }4. \lcBarStop #72 ##f \markup \overlay { \raise #4.8 "t" }8 \lcBarStop #73 ##f \lcBarStop #75 ##f \lcBarStart #76 #0 "e" "e" \lcBarStart #77 #3 "s" "s" \markup \overlay { "e" \raise #4.8 "t" \raise #7.2 "s" }4 \lcBarStop #74 ##f \lcBarStart #78 #1 "⥘" "⥘" \lcBarStart #79 #2 "⥎" "⥎" \markup \overlay { \raise #2.4 "⥘" \raise #4.8 "⥎" }8 \lcBarStop #77 ##f \markup \overlay { \raise #7.2 "s" }8 |
  \lcBarStop #76 ##f \lcBarStop #78 ##f \lcBarStop #79 ##f \lcBarStart #80 #0 "i" "i" \lcBarStart #81 #1 "⥘" "⥘" \lcBarStart #82 #3 "⥎" "⥎" \lcBarStart #83 #4 "t" "t" \markup \overlay { "i" \raise #2.4 "⥘" \raise #4.8 "❜" \raise #7.2 "⥎" \raise #9.6 "t" }4. \markup \overlay { \raise #4.8 "❜" }8 \lcBarStop #81 ##f \lcBarStop #82 ##f \lcBarStop #83 ##f \lcBarStart #84 #2 "h" "h" \lcBarStart #85 #3 "z" "z" \markup \overlay { \raise #2.4 "." \raise #4.8 "h" \raise #7.2 "z" }4. \markup \overlay { \raise #2.4 "é" }8 \lcBarStop #84 ##f \lcBarStop #85 ##f \lcBarStart #86 #1 "b" "b" \lcBarStart #87 #3 "c" "c" \markup \overlay { \raise #2.4 "b" \raise #4.8 "h" \raise #7.2 "c" }4. \markup \overlay { \raise #4.8 "❜" }8 |
  \lcBarStop #80 ##f \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStart #88 #1 "o" "o" \lcBarStart #89 #2 "h" "h" \markup \overlay { \raise #2.4 "o" \raise #4.8 "h" }4 \lcBarStart #90 #0 "è" "è" "è"4 \lcBarStop #88 ##f \markup \overlay { \raise #2.4 "i" }4 \lcBarStop #89 ##f \markup \overlay { \raise #2.4 "o" \raise #4.8 "?" \raise #7.2 "b" \raise #9.6 "h" }2 \lcBarStop #90 ##f "⏚"4 |
}

\score {
  \new PianoStaff <<
    \context Staff = "md" { \md }
    \new Lyrics { \parolesAutoC }
    \context Staff = "mg" { \clef bass \mg }
  >>
  \header { piece = "Courante" }
  \layout { }

  \midi {
    \tempo 4 = 80
  }
}

% Sarabande

global =  {
  \time 6/4 \key mi \minor
}

sop =  \relative do'' {
  \global
  \voiceOne
  <si mi>4 ~ mi16_( mi re do) si2. dod4
  re4. re8 re2. mi8 re
  do4. do8 do2. si4
  << { si1. } \\ { s2 sol1 } >>
  fa'4\rest la,4 ~ la la si2 ~
  si1 s2
  fad2 mi'2. fad4
  <fad, si red>1.
  \bar ":..:"
  % Second part
  r4 fad' fad2. fad4
  sol fad mi2. mi4
  fad2 lad,2. lad4
  si2. la8 sol fad4 la
  sold2. sold4 la2
  do4 re8 mi si1
  la2 do2. do4
    <<
    { do2 si2. re4 re2 do2. } \\
    { \stemUp \shiftOn la2 la sol si si2. }
    >>
    <la do>4
  <sol si>2 <mi sol la>1
  <fad la>2 sol1~ | sol4 sol fad2. fad4 |
  fad8_( mi4.) mi2. red4
  mi1 r4 re'
    << { re2 do 2. } \\ { \stemUp \shiftOn si2 si2. } >> <la do>4
  <sol si>2 <mi sol la>1
  <fad la>2  sol1~ | sol4 sol fad2. fad4
  fad8_( mi4.) mi2. red4
  <sold, si mi>1.\fermata
  \bar ":|."
}

alt =  \relative do'' {
  \global
  \voiceTwo
  sol2 ~ sol sol
  s2 si1
  mi,2 re1 ~
  re4 re s1
  mi2\rest fad ~ fad4 fad
  \stemUp \shiftOn sol2. sol4 ~ <sol do>2 ~
  do4 si ~ \stemDown \shiftOff si4 si la2
  s1.
  % Second part
  s2 <si red>1
  s2 dod,1
  re2 dod1
  s1.
  s4 mi ~ <mi do'>1
  la2 la2. sold4
  la2 <mi la>1
  re2 re1
  mi2 mi2. mi4
  r red s1
  si2 <si mi~>1
  <mi do>2 do1
  si2 s1
  \gomg <sold si>1 s2 \gomd
  mi'2 mi2. mi4
  r red s1
  si2 <si mi~>1
  <mi do>2 do1 si2 s1
  s1.
}

ten =  \relative do {
  \global
  \voiceOne
  mi1.
  fad2 sol1
  sol2 fad1
  sol2 s1
  s1.
  r4 \gomd \stemDown si4 mi1
  fad2 \gomg \stemUp r mi,
  s1.
  % Second part
  r2 si'1 ~
  si2 la1
  s1.
    <<
    { r4 fad4 si1 ~
    \once\shiftOn si4 s s1
    s2 }
    \\
    { \stemUp s1.
    mi,1. ~
    mi2 }
    >>
  mi1 ~
  mi4 mi la1
  re,1.
  \stemNeutral sold,2 la1
  si2 dod2. dod4
  red2 mi ~
  \stemUp mi8_([ re do si)]
  s2 la'1
  sol2 <fad la>1
  mi1.
  mi
  \stemNeutral si2 dod2. dod4
  red2 mi ~
  \stemUp mi8_([ re do si)]
  s2 la'1
  sol2 <fad la>1
  mi1.
}

bas =  \relative do {
  \global
  \voiceTwo
  mi,1. si' la2 re1
  sol,2 ~ \stemNeutral sol4 la si dod
  re1 red2
  mi1 ~ \stemDown mi4 mi
  re2 do1
  <si fad' si>1.
  % Second part
  si
  mi2 s1
  re4 mi fad1
  red1.
  s
  mi, la fad2 sol1
  s1.*2
  s1 mi2
  la1. si
  r2 mi, sold ~
  sold la1
  s1.
  s1 mi2
  la1. si
  r2 mi,1_\fermata
}

md =  { \simultaneous { \alt \sop } }
mg =  { \simultaneous { \bas \ten } }

% Généré automatiquement par lilypond/generer_paroles.py.
% Ne pas éditer à la main : modifier regles.txt puis relancer le script.
parolesAutoD = \lyricmode {
  \lcBarStart #1 #0 "è" "è" \lcBarStart #2 #1 "o" "o" \lcBarStart #3 #2 "z" "z" \markup \overlay { "è" \raise #2.4 "o" \raise #4.8 "z" \raise #7.2 "t" \raise #9.6 "r" }16*5 \markup \overlay { \raise #7.2 "r" }16 \markup \overlay { \raise #7.2 "n" }16 \markup \overlay { \raise #7.2 "s" }16 \lcBarStart #4 #3 "t" "t" \markup \overlay { \raise #7.2 "t" }2 \lcBarStop #3 ##f \lcBarStart #5 #2 "z" "z" \markup \overlay { \raise #4.8 "z" }4 \lcBarStop #4 ##f \markup \overlay { \raise #7.2 "g" }4 |
  \lcBarStop #1 ##f \lcBarStop #2 ##f \lcBarStop #5 ##f \lcBarStart #6 #0 "i" "i" \lcBarStart #7 #1 "⥘" "⥘" \markup \overlay { "i" \raise #2.4 "⥘" \raise #4.8 "n" }4. \markup \overlay { \raise #4.8 "n" }8 \lcBarStop #7 ##f \lcBarStart #8 #1 "." "." \lcBarStart #9 #2 "t" "t" \markup \overlay { \raise #2.4 "." \raise #4.8 "t" \raise #7.2 "n" }2. \markup \overlay { \raise #7.2 "r" }8 \markup \overlay { \raise #7.2 "n" }8 |
  \lcBarStop #6 ##f \lcBarStop #8 ##f \lcBarStop #9 ##f \lcBarStart #10 #0 "e" "e" \lcBarStart #11 #1 "." "." \lcBarStart #12 #2 "h" "h" \markup \overlay { "e" \raise #2.4 "." \raise #4.8 "h" \raise #7.2 "s" }4. \markup \overlay { \raise #7.2 "s" }8 \lcBarStop #10 ##f \lcBarStop #11 ##f \lcBarStop #12 ##f \lcBarStart #13 #0 "u" "u" \lcBarStart #14 #1 "⥘" "⥘" \lcBarStart #15 #2 "d" "d" \markup \overlay { "u" \raise #2.4 "⥘" \raise #4.8 "d" \raise #7.2 "s" }2. \markup \overlay { \raise #7.2 "t" }4 |
  \lcBarStop #13 ##f \lcBarStop #14 ##f \lcBarStop #15 ##f \lcBarStart #16 #0 "q" "q" \lcBarStart #17 #1 "." "." \lcBarStart #18 #3 "t" "t" \markup \overlay { "q" \raise #2.4 "." \raise #4.8 "d" \raise #7.2 "t" }4 \markup \overlay { \raise #4.8 "d" }4 \lcBarStop #17 ##f \lcBarStart #19 #1 "z" "z" \markup \overlay { \raise #2.4 "z" }4 \lcBarStop #16 ##f "e"4 "i"4 "j"4 |
  \lcBarStop #18 ##f \lcBarStop #19 ##f \lcBarStart #20 #0 "u" "u" "u"4 \lcBarStart #21 #2 "⥎" "⥎" \markup \overlay { \raise #4.8 "⥎" }4 \lcBarStart #22 #1 "c" "c" \markup \overlay { \raise #2.4 "c" }4 \lcBarStop #21 ##f \markup \overlay { \raise #4.8 "⥎" }4 \lcBarStop #20 ##f \lcBarStart #23 #0 "❟" "❟" \lcBarStart #24 #3 "t" "t" \markup \overlay { "❟" \raise #7.2 "t" }4 \lcBarStop #22 ##f \markup \overlay { \raise #2.4 "c" }4 |
  \lcBarStop #23 ##f \lcBarStart #25 #0 "o" "o" \lcBarStart #26 #2 "z" "z" \markup \overlay { "o" \raise #4.8 "z" }4 \markup \overlay { \raise #2.4 "b" }4 \lcBarStart #27 #1 "h" "h" \markup \overlay { \raise #2.4 "h" }4 \lcBarStop #26 ##f \lcBarStart #28 #2 "z" "z" \markup \overlay { \raise #4.8 "z" }4 \lcBarStop #24 ##f \lcBarStart #29 #3 "s" "s" \markup \overlay { \raise #7.2 "s" }4 \lcBarStop #25 ##f "o"4 |
  \lcBarStop #27 ##f \lcBarStop #28 ##f \lcBarStart #30 #0 "u" "u" \lcBarStart #31 #1 "c" "c" \markup \overlay { "u" \raise #2.4 "c" }4 \lcBarStop #29 ##f \lcBarStart #32 #2 "t" "t" \markup \overlay { \raise #4.8 "t" }4 \lcBarStop #30 ##f \lcBarStop #31 ##f \lcBarStart #33 #0 "a" "a" \lcBarStart #34 #3 "r" "r" \markup \overlay { "a" \raise #7.2 "r" }4 \lcBarStop #32 ##f \markup \overlay { \raise #2.4 "t" }4 \lcBarStart #35 #1 "o" "o" \lcBarStart #36 #2 "⥎" "⥎" \markup \overlay { \raise #2.4 "o" \raise #4.8 "⥎" }4 \lcBarStop #34 ##f \markup \overlay { \raise #7.2 "⥕" }4 |
  \lcBarStop #33 ##f \lcBarStop #35 ##f \lcBarStop #36 ##f \markup \overlay { "i" \raise #2.4 "⥘" \raise #4.8 "b" \raise #7.2 "c" \raise #9.6 "t" \raise #12 "f" }1. |
  \lcBarStart #37 #0 "i" "i" "i"4 \markup \overlay { \raise #2.4 "⥕" }4 \lcBarStart #38 #1 "b" "b" \lcBarStart #39 #2 "t" "t" \lcBarStart #40 #3 "f" "f" \markup \overlay { \raise #2.4 "b" \raise #4.8 "t" \raise #7.2 "f" \raise #9.6 "⥕" }2. \markup \overlay { \raise #9.6 "⥕" }4 |
  \lcBarStop #37 ##f \lcBarStop #39 ##f \lcBarStop #40 ##f \lcBarStart #41 #0 "o" "o" \markup \overlay { "o" \raise #4.8 "v" }4 \markup \overlay { \raise #4.8 "⥕" }4 \lcBarStop #38 ##f \lcBarStop #41 ##f \lcBarStart #42 #0 "é" "é" \lcBarStart #43 #1 "↹" "↹" \markup \overlay { "é" \raise #2.4 "↹" \raise #4.8 "r" }2. \markup \overlay { \raise #4.8 "r" }4 |
  \lcBarStop #42 ##f \lcBarStop #43 ##f \lcBarStart #44 #1 "d" "d" \lcBarStart #45 #2 "⥕" "⥕" \markup \overlay { "u" \raise #2.4 "d" \raise #4.8 "⥕" }4 "o"4 \lcBarStop #44 ##f \lcBarStop #45 ##f \lcBarStart #46 #0 "⥘" "⥘" \lcBarStart #47 #1 "↹" "↹" \markup \overlay { "⥘" \raise #2.4 "↹" \raise #4.8 "⥤" }2. \markup \overlay { \raise #4.8 "⥤" }4 |
  \lcBarStop #46 ##f \lcBarStop #47 ##f \lcBarStart #48 #0 "❟" "❟" \lcBarStart #49 #3 "t" "t" \markup \overlay { "❟" \raise #7.2 "t" }4 \markup \overlay { \raise #2.4 "⥘" }4 \lcBarStart #50 #2 "b" "b" \markup \overlay { \raise #4.8 "b" }4 \lcBarStop #49 ##f \markup \overlay { \raise #7.2 "⥎" }8 \markup \overlay { \raise #7.2 "z" }8 \markup \overlay { \raise #7.2 "c" }4 \markup \overlay { \raise #7.2 "⥎" }4 |
  \lcBarStop #48 ##f \lcBarStart #51 #1 "o" "o" \lcBarStart #52 #3 "Ϟ" "Ϟ" \markup \overlay { \raise #2.4 "o" \raise #7.2 "Ϟ" }4 \lcBarStop #50 ##f \lcBarStart #53 #2 "h" "h" \markup \overlay { \raise #4.8 "h" }4 \lcBarStart #54 #4 "s" "s" \markup \overlay { \raise #9.6 "s" }4 \lcBarStop #52 ##f \markup \overlay { \raise #7.2 "Ϟ" }4 \markup \overlay { \raise #7.2 "⥎" }2 |
  \lcBarStop #53 ##f \lcBarStop #54 ##f \lcBarStart #55 #0 "è" "è" \lcBarStart #56 #2 "⥎" "⥎" \markup \overlay { "è" \raise #4.8 "⥎" \raise #7.2 "s" }4 \markup \overlay { \raise #7.2 "n" }8 \markup \overlay { \raise #7.2 "r" }8 \lcBarStop #51 ##f \lcBarStop #56 ##f \lcBarStart #57 #1 "o" "o" \lcBarStart #58 #3 "t" "t" \markup \overlay { \raise #2.4 "o" \raise #4.8 "⥎" \raise #7.2 "t" }2. \markup \overlay { \raise #4.8 "Ϟ" }4 |
  \lcBarStop #55 ##f \lcBarStop #58 ##f \lcBarStart #59 #0 "e" "e" \lcBarStart #60 #2 "⥎" "⥎" \markup \overlay { "e" \raise #4.8 "⥎" }4 \lcBarStop #57 ##f \markup \overlay { \raise #2.4 "o" }4 \lcBarStop #60 ##f \lcBarStart #61 #1 "é" "é" \lcBarStart #62 #2 "h" "h" \lcBarStart #63 #3 "⥎" "⥎" \markup \overlay { \raise #2.4 "é" \raise #4.8 "h" \raise #7.2 "⥎" \raise #9.6 "s" }2. \markup \overlay { \raise #9.6 "s" }4 |
  \lcBarStop #59 ##f \lcBarStop #61 ##f \lcBarStop #62 ##f \lcBarStop #63 ##f \lcBarStart #64 #1 "u" "u" \markup \overlay { "y" \raise #2.4 "u" \raise #4.8 "d" \raise #7.2 "⥎" \raise #9.6 "s" }2 \lcBarStart #65 #0 "q" "q" \lcBarStart #66 #2 "d" "d" \lcBarStart #67 #4 "t" "t" \markup \overlay { "q" \raise #4.8 "d" \raise #7.2 "⥎" \raise #9.6 "t" }2 \lcBarStart #68 #3 "z" "z" \markup \overlay { \raise #7.2 "z" }4 \lcBarStop #67 ##f \markup \overlay { \raise #9.6 "n" }4 |
  \lcBarStop #64 ##f \lcBarStop #65 ##f \lcBarStop #66 ##f \lcBarStop #68 ##f \markup \overlay { "w" \raise #2.4 "h" \raise #4.8 "t" \raise #7.2 "n" }2 \lcBarStart #69 #0 "e" "e" \markup \overlay { "e" \raise #2.4 "h" \raise #4.8 "t" \raise #7.2 "s" }2. \markup \overlay { \raise #2.4 "h" \raise #4.8 "⥎" \raise #7.2 "s" }4 |
  \lcBarStop #69 ##f \lcBarStart #70 #0 "i" "i" \lcBarStart #71 #2 "z" "z" \lcBarStart #72 #3 "t" "t" \markup \overlay { "i" \raise #4.8 "z" \raise #7.2 "t" }4 \markup \overlay { \raise #2.4 "❜" }4 \lcBarStop #70 ##f \lcBarStop #71 ##f \lcBarStop #72 ##f \lcBarStart #73 #1 "h" "h" \lcBarStart #74 #2 "z" "z" \lcBarStart #75 #3 "⥎" "⥎" \markup \overlay { "j" \raise #2.4 "h" \raise #4.8 "z" \raise #7.2 "⥎" }2. "j"4 |
  \lcBarStop #73 ##f \lcBarStop #74 ##f \lcBarStop #75 ##f \markup \overlay { "❟" \raise #2.4 "b" \raise #4.8 "c" \raise #7.2 "⥎" }2 \lcBarStart #76 #1 "o" "o" \lcBarStart #77 #2 "b" "b" \lcBarStart #78 #3 "h" "h" \lcBarStart #79 #4 "z" "z" \markup \overlay { \raise #2.4 "o" \raise #4.8 "b" \raise #7.2 "h" \raise #9.6 "z" }2 \lcBarStart #80 #0 "è" "è" "è"8 \lcBarStop #76 ##f \markup \overlay { \raise #2.4 "u" }8 \markup \overlay { \raise #2.4 "a" }8 \markup \overlay { \raise #2.4 "i" }8 |
  \lcBarStop #77 ##f \lcBarStop #80 ##f \lcBarStart #81 #0 "e" "e" \lcBarStart #82 #1 "⥓" "⥓" \markup \overlay { "e" \raise #2.4 "⥓" }4 \lcBarStop #79 ##f \markup \overlay { \raise #9.6 "z" }4 \lcBarStop #78 ##f \lcBarStop #82 ##f \lcBarStart #83 #1 "é" "é" \lcBarStart #84 #2 "⥓" "⥓" \markup \overlay { \raise #2.4 "é" \raise #4.8 "⥓" \raise #7.2 "c" }2. \markup \overlay { \raise #7.2 "c" }4 |
  \lcBarStop #81 ##f \lcBarStop #83 ##f \lcBarStop #84 ##f \lcBarStart #85 #0 "i" "i" \lcBarStart #86 #1 "." "." \lcBarStart #87 #2 "b" "b" \markup \overlay { "i" \raise #2.4 "." \raise #4.8 "b" \raise #7.2 "c" }8 \markup \overlay { \raise #7.2 "h" }4. \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStart #88 #1 "⥘" "⥘" \lcBarStart #89 #2 "é" "é" \markup \overlay { \raise #2.4 "⥘" \raise #4.8 "é" \raise #7.2 "h" }2. \markup \overlay { \raise #7.2 "❜" }4 |
  \lcBarStop #85 ##f \lcBarStop #88 ##f \lcBarStop #89 ##f \lcBarStart #90 #1 "o" "o" \lcBarStart #91 #2 "?" "?" \lcBarStart #92 #3 "b" "b" \lcBarStart #93 #4 "h" "h" \markup \overlay { \raise #2.4 "o" \raise #4.8 "?" \raise #7.2 "b" \raise #9.6 "h" }2 "è"2 \lcBarStop #91 ##f \lcBarStop #92 ##f \lcBarStop #93 ##f \lcBarStart #94 #0 "w" "w" "w"4 \markup \overlay { \raise #4.8 "n" }4 |
  \lcBarStop #90 ##f \lcBarStop #94 ##f \lcBarStart #95 #1 "o" "o" \markup \overlay { "w" \raise #2.4 "o" \raise #4.8 "h" \raise #7.2 "t" \raise #9.6 "n" }2 \lcBarStart #96 #0 "e" "e" \markup \overlay { "e" \raise #4.8 "h" \raise #7.2 "t" \raise #9.6 "s" }2. \markup \overlay { \raise #4.8 "h" \raise #7.2 "⥎" \raise #9.6 "s" }4 |
  \lcBarStop #95 ##f \lcBarStop #96 ##f \lcBarStart #97 #0 "i" "i" \lcBarStart #98 #2 "z" "z" \lcBarStart #99 #3 "t" "t" \markup \overlay { "i" \raise #4.8 "z" \raise #7.2 "t" }4 \markup \overlay { \raise #2.4 "❜" }4 \lcBarStop #97 ##f \lcBarStop #98 ##f \lcBarStop #99 ##f \lcBarStart #100 #1 "h" "h" \lcBarStart #101 #2 "z" "z" \lcBarStart #102 #3 "⥎" "⥎" \markup \overlay { "j" \raise #2.4 "h" \raise #4.8 "z" \raise #7.2 "⥎" }2. "j"4 |
  \lcBarStop #100 ##f \lcBarStop #101 ##f \lcBarStop #102 ##f \markup \overlay { "❟" \raise #2.4 "b" \raise #4.8 "c" \raise #7.2 "⥎" }2 \lcBarStart #103 #1 "o" "o" \lcBarStart #104 #2 "b" "b" \lcBarStart #105 #3 "h" "h" \lcBarStart #106 #4 "z" "z" \markup \overlay { \raise #2.4 "o" \raise #4.8 "b" \raise #7.2 "h" \raise #9.6 "z" }2 \lcBarStart #107 #0 "è" "è" "è"8 \lcBarStop #103 ##f \markup \overlay { \raise #2.4 "u" }8 \markup \overlay { \raise #2.4 "a" }8 \markup \overlay { \raise #2.4 "i" }8 |
  \lcBarStop #104 ##f \lcBarStop #107 ##f \lcBarStart #108 #0 "e" "e" \lcBarStart #109 #1 "⥓" "⥓" \markup \overlay { "e" \raise #2.4 "⥓" }4 \lcBarStop #106 ##f \markup \overlay { \raise #9.6 "z" }4 \lcBarStop #105 ##f \lcBarStop #109 ##f \lcBarStart #110 #1 "é" "é" \lcBarStart #111 #2 "⥓" "⥓" \markup \overlay { \raise #2.4 "é" \raise #4.8 "⥓" \raise #7.2 "c" }2. \markup \overlay { \raise #7.2 "c" }4 |
  \lcBarStop #108 ##f \lcBarStop #110 ##f \lcBarStop #111 ##f \lcBarStart #112 #0 "i" "i" \lcBarStart #113 #1 "." "." \lcBarStart #114 #2 "b" "b" \markup \overlay { "i" \raise #2.4 "." \raise #4.8 "b" \raise #7.2 "c" }8 \markup \overlay { \raise #7.2 "h" }4. \lcBarStop #113 ##f \lcBarStop #114 ##f \lcBarStart #115 #1 "⥘" "⥘" \lcBarStart #116 #2 "é" "é" \markup \overlay { \raise #2.4 "⥘" \raise #4.8 "é" \raise #7.2 "h" }2. \markup \overlay { \raise #7.2 "❜" }4 |
  \lcBarStop #112 ##f \lcBarStop #115 ##f \lcBarStop #116 ##f \lcBarStart #117 #1 "o" "o" \lcBarStart #118 #2 "?" "?" \lcBarStart #119 #3 "b" "b" \lcBarStart #120 #4 "h" "h" \markup \overlay { \raise #2.4 "o" \raise #4.8 "?" \raise #7.2 "b" \raise #9.6 "h" }2 "è"1 \lcBarStop #117 ##f \lcBarStop #118 ##f \lcBarStop #119 ##f \lcBarStop #120 ##f |
}

\score {
  \new PianoStaff <<
  \context Staff = "md" { \md }
  \new Lyrics { \parolesAutoD }
  \context Staff = "mg" { \clef bass \mg }
  >>
  \header { piece = "Sarabande" }
  \layout { }

  \midi {
    \tempo 4 = 88
    }
}