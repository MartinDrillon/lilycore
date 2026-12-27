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
parolesAutoA = \lyricmode {
  \lcBiBande \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 |
  \lcBarStart #1 #"fa" #1 "⥘" "⥘" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 "⥘" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }2 \lcBarStart #2 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 |
  \lcBarStop #1 ##f \lcBarStart #3 #"fa" #1 "⥘" "⥘" \lcBarStart #4 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 \lcBarStop #2 ##f \lcBarStop #3 ##f \lcBarStop #4 ##f \lcBarStart #5 #"fa" #0 "❟" "❟" \lcBarStart #6 #"sol" #0 "✕" "✕" \lcBarStart #7 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 "✕" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "." }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8. \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 |
  \lcBarStop #6 ##f \lcBarStart #8 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcBarStart #9 #"sol" #0 "." "." \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }8 \lcBarStop #7 ##f \lcBarStart #10 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStop #8 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }16 \lcBarStop #5 ##f \lcBarStop #9 ##f \lcBarStart #11 #"fa" #0 "❟" "❟" \lcBarStart #12 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #2 \markup \overlay { "❟" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8 \lcBarStop #10 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 \lcBarStart #13 #"sol" #0 "." "." \lcBarStart #14 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcBarStop #11 ##f \lcFaMax #1 "p"16 \lcFaMax #1 "é"16 |
  \lcBarStop #12 ##f \lcBarStart #15 #"fa" #0 "w" "w" \lcBarStart #16 #"fa" #1 "⥘" "⥘" \lcFaMax #2 \markup \overlay { "w" \raise #3.2 "⥘" }8 \lcBarStop #14 ##f \lcBarStart #17 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStop #13 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }16 \lcBarStop #15 ##f \lcBarStop #17 ##f \lcBarStart #18 #"fa" #0 "é" "é" \lcBarStart #19 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }8 \lcBarStart #20 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } }16 \lcBarStop #16 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcBarStop #18 ##f \lcBarStop #19 ##f \lcBarStop #20 ##f \lcBarStart #21 #"fa" #0 "✕" "✕" \lcBarStart #22 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { "✕" \lcBand #"sol" #0 "." \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcBarStop #22 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 |
  \lcBarStop #21 ##f \lcBarStart #23 #"sol" #0 "." "." \lcBarStart #24 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcFaMax #1 "❟"16 \lcFaMax #1 "p"16 \lcFaMax #1 "a"16 \lcFaMax #1 "⥘"8 \lcBarStop #24 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #23 ##f \lcBarStart #25 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #26 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "v" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 |
  \lcBarStop #25 ##f \lcBarStart #27 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }8 \lcBarStop #26 ##f \lcBarStart #28 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBarStart #29 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #27 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8 \lcBarStop #29 ##f \lcBarStart #30 #"fa" #0 "." "." \lcBarStart #31 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStop #28 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcBarStop #30 ##f \lcBarStart #32 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #1 \markup \overlay { "q" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8. \lcFaMax #1 "."32 \lcFaMax #1 "q"32 |
  \lcBarStop #31 ##f \lcBarStop #32 ##f \lcBarStart #33 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBarStart #34 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #1 "❟"8 \lcBarStop #33 ##f \lcBarStop #34 ##f \lcBarStart #35 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8. \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #35 ##f \lcBarStart #36 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #37 #"fa" #1 "." "." \lcBarStart #38 #"sol" #0 "v" "v" \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "v" \raise #3.2 "." }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }8 \lcBarStop #38 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 |
  \lcBarStop #36 ##f \lcBarStart #39 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 "r" }8 \lcBarStop #37 ##f \lcBarStart #40 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "l" \raise #3.2 "." }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStart #41 #"sol" #0 "x" "x" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }8 \lcBarStop #40 ##f \lcBarStart #42 #"fa" #1 "⥒" "⥒" \lcFaMax #2 \markup \overlay { \raise #3.2 "⥒" }16 \lcBarStop #41 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 \lcBarStop #39 ##f \lcBarStop #42 ##f \lcBarStart #43 #"fa" #0 "❟" "❟" \lcBarStart #44 #"fa" #1 "." "." \lcBarStart #45 #"sol" #1 "r" "r" \lcFaMax #2 \markup \overlay { "❟" \raise #3.2 "." \lcBand #"sol" #1 "r" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 |
  \lcBarStop #43 ##f \lcBarStop #44 ##f \lcBarStop #45 ##f \lcBarStart #46 #"fa" #0 "⥣" "⥣" \lcBarStart #47 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBarStart #48 #"sol" #2 "r" "r" \lcFaMax #1 \markup \overlay { "⥣" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "r" }8 \lcBarStart #49 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcBarStop #47 ##f \lcBarStart #50 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #48 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "t" }8 \lcBarStop #46 ##f \lcBarStop #49 ##f \lcBarStop #50 ##f \lcBarStart #51 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #52 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "v" }8 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcFaMax #1 "❟"8. \lcFaMax #1 "✕"16 |
  \lcBarStop #51 ##f \lcBarStart #53 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #1 "⥘"8 \lcBarStop #52 ##f \lcBarStart #54 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcFaMax #1 "⥘"16. \lcFaMax #1 "✕"32 \lcBarStop #54 ##f \lcBarStart #55 #"fa" #0 "⥘" "⥘" \lcBarStart #56 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStop #53 ##f \lcBarStart #57 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 |
  \lcBarStop #55 ##f \lcBarStop #56 ##f \lcBarStop #57 ##f \lcBarStart #58 #"fa" #0 "⥘" "⥘" \lcBarStart #59 #"sol" #0 "q" "q" \lcBarStart #60 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { "⥘" \lcBand #"sol" #0 "q" \raise #3.2 "⥒" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8 \lcBarStop #58 ##f \lcBarStop #59 ##f \lcBarStart #61 #"fa" #0 "a" "a" \lcBarStart #62 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { "a" \raise #3.2 "." }8 \lcBarStop #60 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥥" }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStop #61 ##f \lcBarStart #63 #"fa" #0 "✕" "✕" \lcBarStart #64 #"sol" #0 "m" "m" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 "m" }8 \lcBarStart #65 #"sol" #1 "x" "x" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "x" }8 \lcBarStop #62 ##f \lcBarStart #66 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #64 ##f \lcBarStart #67 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcBarStop #65 ##f \lcBarStart #68 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #66 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "." }16 |
  \lcBarStart #69 #"fa" #1 "q" "q" \lcFaMax #2 \markup \overlay { \raise #3.2 "q" }8 \lcBarStop #67 ##f \lcBarStop #68 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStart #70 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStop #63 ##f \lcBarStop #69 ##f \lcBarStop #70 ##f \lcBarStart #71 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBarStart #72 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #1 "a"8 \lcFaMax #1 "⥣"8. \lcFaMax #1 "b"16 |
  \lcBarStop #71 ##f \lcBarStop #72 ##f \lcBarStart #73 #"fa" #0 "é" "é" \lcBarStart #74 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBarStart #75 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #74 ##f \lcBarStart #76 #"sol" #0 "q" "q" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "q" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcBarStop #73 ##f \lcBarStop #75 ##f \lcBarStop #76 ##f \lcBarStart #77 #"fa" #0 "a" "a" \lcBarStart #78 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #79 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #2 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #77 ##f \lcBarStop #78 ##f \lcBarStop #79 ##f \lcBarStart #80 #"fa" #0 "✕" "✕" \lcBarStart #81 #"fa" #1 "q" "q" \lcBarStart #82 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #2 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "q" \lcBand #"sol" #1 "d" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "d" }16 |
  \lcBarStop #80 ##f \lcBarStop #81 ##f \lcBarStop #82 ##f \lcBarStart #83 #"fa" #0 "❟" "❟" \lcBarStart #84 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBarStart #85 #"sol" #1 "v" "v" \lcFaMax #2 \markup \overlay { "❟" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 "v" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStop #83 ##f \lcBarStop #84 ##f \lcBarStop #85 ##f \lcBarStart #86 #"fa" #0 "ê" "ê" \lcBarStart #87 #"fa" #1 "q" "q" \lcBarStart #88 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { "ê" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 "q" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "z" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "x" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }16 |
  \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStop #88 ##f \lcBarStart #89 #"fa" #0 "❟" "❟" \lcBarStart #90 #"fa" #1 "." "." \lcBarStart #91 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 "." \lcBand #"sol" #1 "r" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }8 \lcBarStop #91 ##f \lcBarStart #92 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #89 ##f \lcBarStop #90 ##f \lcBarStart #93 #"fa" #0 "a" "a" \lcBarStart #94 #"sol" #2 "v" "v" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #2 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStop #93 ##f \lcBarStop #94 ##f \lcBarStart #95 #"fa" #0 "↹" "↹" \lcBarStart #96 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "↹" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 |
  \lcBarStop #92 ##f \lcBarStop #95 ##f \lcBarStop #96 ##f \lcBarStart #97 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #98 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcBarStart #99 #"fa" #0 "b" "b" \lcFaMax #1 "b"8 \lcBarStop #97 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcBarStop #98 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4. \lcBarStop #99 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }8 |
  \lcBarStart #100 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #101 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBarStart #102 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #103 #"sol" #2 "v" "v" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #2 "v" }8 \lcBarStart #104 #"fa" #0 "b" "b" \lcFaMax #1 "b"8 \lcBarStop #102 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "⏚" }16 \lcBarStop #103 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #100 ##f \lcBarStop #101 ##f \lcBarStop #104 ##f \lcBarStart #105 #"fa" #0 "⥣" "⥣" \lcBarStart #106 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "⥣" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStart #107 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcBarStart #108 #"sol" #2 "r" "r" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "r" }8 \lcBarStop #106 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 |
  \lcBarStop #105 ##f \lcBarStop #107 ##f \lcBarStop #108 ##f \lcBarStart #109 #"fa" #0 "❟" "❟" \lcBarStart #110 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBarStart #111 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "t" }16 \lcBarStop #110 ##f \lcBarStop #111 ##f \lcBarStart #112 #"fa" #1 "." "." \lcBarStart #113 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 "." \lcBand #"sol" #1 "⥥" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "⥥" }16 \lcBarStop #109 ##f \lcBarStop #112 ##f \lcBarStop #113 ##f \lcBarStart #114 #"fa" #0 "✕" "✕" \lcBarStart #115 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStart #116 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcBarStart #117 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStop #115 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 |
  \lcBarStop #114 ##f \lcBarStop #116 ##f \lcBarStop #117 ##f \lcBarStart #118 #"fa" #0 "a" "a" \lcBarStart #119 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8. \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #118 ##f \lcBarStart #120 #"fa" #0 "b" "b" \lcBarStart #121 #"sol" #0 "." "." \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 "." }16 \lcBarStop #119 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcBarStart #122 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStop #121 ##f \lcBarStart #123 #"sol" #0 "q" "q" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 \lcBarStop #122 ##f \lcBarStart #124 #"sol" #1 "m" "m" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "m" }16 \lcBarStop #123 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 \lcBarStart #125 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 |
  \lcBarStop #120 ##f \lcBarStart #126 #"fa" #0 "é" "é" \lcFaMax #1 "é"8. \lcBarStop #124 ##f \lcBarStop #125 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 "m" }16 \lcBarStart #127 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #128 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStart #129 #"sol" #0 "q" "q" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 \lcBarStop #127 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #126 ##f \lcBarStop #128 ##f \lcBarStop #129 ##f \lcBarStart #130 #"fa" #0 "❟" "❟" \lcBarStart #131 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #2 \markup \overlay { "❟" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8. \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }16 \lcBarStart #132 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #133 #"sol" #0 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8. \lcBarStop #130 ##f \lcFaMax #1 "b"16 |
  \lcBarStop #131 ##f \lcBarStart #134 #"fa" #0 "p" "p" \lcBarStart #135 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStop #132 ##f \lcBarStop #133 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16. \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥤" \super "e" } \raise #3.2 "⥘" }32 \lcBarStart #136 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #137 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #134 ##f \lcFaMax #1 "p"16 \lcFaMax #1 "❟"16. \lcFaMax #1 "é"32 \lcBarStop #135 ##f \lcBarStop #136 ##f \lcBarStop #137 ##f \lcBarStart #138 #"fa" #0 "a" "a" \lcBarStart #139 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #140 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }16 \lcBarStop #138 ##f \lcBarStop #139 ##f \lcBarStop #140 ##f \lcBarStart #141 #"fa" #0 "b" "b" \lcBarStart #142 #"sol" #0 "." "." \lcBarStart #143 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 "." \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 |
  \lcBarStop #141 ##f \lcBarStop #142 ##f \lcBarStop #143 ##f \lcBarStart #144 #"fa" #0 "⥣" "⥣" \lcBarStart #145 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBarStart #146 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "⥣" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }8 \lcBarStart #147 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #146 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }16 \lcBarStop #144 ##f \lcBarStop #145 ##f \lcBarStop #147 ##f \lcBarStart #148 #"fa" #0 "⥣" "⥣" \lcBarStart #149 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcFaMax #2 \markup \overlay { "⥣" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 "t" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #1 "t" }16 \lcBarStop #148 ##f \lcBarStop #149 ##f \lcBarStart #150 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBarStart #151 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #152 #"sol" #1 "v" "v" \lcFaMax #2 \markup \overlay { "b" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #1 "v" }8 \lcBarStart #153 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #152 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "c" }16 |
  \lcBarStop #150 ##f \lcBarStop #151 ##f \lcBarStop #153 ##f \lcBarStart #154 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #155 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #156 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "x" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "x" }16 \lcBarStop #154 ##f \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #1 "r" }8 \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #1 "l" }8 \lcBarStop #155 ##f \lcBarStop #156 ##f \lcBarStart #157 #"fa" #0 "a" "a" \lcBarStart #158 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBarStart #159 #"sol" #2 "⥕" "⥕" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "⥕" }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 "." }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }16 \lcBarStop #158 ##f \lcBarStart #160 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 |
  \lcBarStop #157 ##f \lcBarStop #160 ##f \lcBarStart #161 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #162 #"sol" #1 "d" "d" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "d" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "m" }16 \lcBarStart #163 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #162 ##f \lcBarStart #164 #"sol" #1 "d" "d" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "d" }16 \lcBarStop #159 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "l" }16 \lcBarStop #161 ##f \lcBarStop #164 ##f \lcBarStart #165 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #166 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBarStart #167 #"sol" #2 "x" "x" \lcBarStart #168 #"sol" #3 "l" "l" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "x" \lcBand #"sol" #3 "l" }16 \lcBarStop #163 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "m" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStop #167 ##f \lcBarStart #169 #"sol" #0 "m" "m" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "m" }16 \lcBarStop #166 ##f \lcBarStart #170 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #168 ##f \lcBarStart #171 #"sol" #2 "r" "r" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "r" }16 \lcBarStop #169 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 |
  \lcBarStop #165 ##f \lcBarStart #172 #"fa" #0 "é" "é" \lcBarStart #173 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStop #170 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "⥥" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }16 \lcBarStop #171 ##f \lcBarStart #174 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBarStart #175 #"sol" #2 "t" "t" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "t" }8 \lcBarStop #173 ##f \lcBarStart #176 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStop #172 ##f \lcBarStop #174 ##f \lcBarStop #175 ##f \lcBarStart #177 #"fa" #0 "w" "w" \lcBarStart #178 #"sol" #2 "v" "v" \lcFaMax #1 \markup \overlay { "w" \lcBand #"sol" #2 "v" }8 \lcBarStop #176 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcBarStart #179 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }16 |
  \lcBarStop #177 ##f \lcBarStop #179 ##f \lcBarStart #180 #"fa" #0 "é" "é" \lcBarStart #181 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }8 \lcBarStart #182 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStop #178 ##f \lcBarStart #183 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #180 ##f \lcFaMax #1 "é"16 \lcFaMax #1 "b"16. \lcFaMax #1 "✕"32 \lcBarStop #181 ##f \lcBarStop #182 ##f \lcBarStop #183 ##f \lcBarStart #184 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBarStart #185 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #186 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcFaMax #1 "↹"8 \lcBarStart #187 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"16 \lcBarStop #184 ##f \lcBarStart #188 #"sol" #0 "." "." \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }16 \lcBarStop #186 ##f \lcBarStart #189 #"sol" #2 "⥥" "⥥" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "⥥" }16 \lcBarStop #185 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 |
  \lcBarStop #187 ##f \lcBarStop #188 ##f \lcBarStop #189 ##f \lcBarStart #190 #"fa" #0 "⥣" "⥣" \lcFaMax #2 \markup \overlay { "⥣" \lcBand #"sol" #0 "q" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }32*5 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }32 \lcBarStart #191 #"sol" #1 "r" "r" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }16 \lcBarStart #192 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcBarStop #191 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "t" }16 \lcBarStop #190 ##f \lcBarStop #192 ##f \lcBarStart #193 #"fa" #0 "w" "w" \lcFaMax #1 \markup \overlay { "w" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 "v" }32*5 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }32 \lcBarStart #194 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStart #195 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \raise #3.2 "." }16 \lcBarStop #194 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 |
  \lcBarStop #193 ##f \lcBarStop #195 ##f \lcBarStart #196 #"fa" #0 "é" "é" \lcBarStart #197 #"fa" #1 "⥘" "⥘" \lcBarStart #198 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #2 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \raise #3.2 "⥘" }8 \lcFaMax #3 \markup \overlay { \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcBarStop #196 ##f \lcBarStop #197 ##f \lcBarStop #198 ##f \lcBarStart #199 #"fa" #0 "p" "p" \lcBarStart #200 #"fa" #1 "⥘" "⥘" \lcBarStart #201 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #3 \markup \overlay { "p" \raise #3.2 "⥘" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }32 \lcBarStop #199 ##f \lcBarStop #200 ##f \lcBarStop #201 ##f \lcBarStart #202 #"fa" #0 "❟" "❟" \lcBarStart #203 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #204 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #205 #"sol" #0 "✕" "✕" \lcFaMax #3 \markup \overlay { "❟" \lcBand #"sol" #0 "✕" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcBarStart #206 #"sol" #1 "v" "v" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }8 \lcBarStop #203 ##f \lcBarStop #204 ##f \lcBarStop #205 ##f \lcBarStart #207 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }32 \lcBarStop #206 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }8 |
  \lcBarStop #202 ##f \lcBarStop #207 ##f \lcBarStart #208 #"fa" #0 "é" "é" \lcFaMax #1 "é"8 \lcBarStart #209 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }32 \lcBarStart #210 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #209 ##f \lcBarStart #211 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStop #208 ##f \lcBarStart #212 #"fa" #0 "❟" "❟" \lcFaMax #1 "❟"8 \lcBarStop #210 ##f \lcBarStop #211 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStart #213 #"fa" #1 "." "." \lcBarStart #214 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 |
  \lcBarStop #212 ##f \lcBarStop #213 ##f \lcBarStop #214 ##f \lcBarStart #215 #"fa" #1 "⥘" "⥘" \lcBarStart #216 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "⥘" }8 \lcBarStart #217 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"8 \lcBarStop #215 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "❟" }8. \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }16 \lcBarStop #216 ##f \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "y" \raise #6.4 "." }4. \lcBarStop #217 ##f \lcFaMax #1 "⏚"8 |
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
  \lcBiBande \lcFaMax #1 "⏚"8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStart #1 #"sol" #0 "v" "v" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }8 \lcFaMax #1 "."8 \lcBarStop #1 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStart #2 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 |
  \lcBarStop #2 ##f \lcBarStart #3 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #1 "⥘"16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }16 \lcBarStop #3 ##f \lcBarStart #4 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 \lcBarStop #4 ##f \lcBarStart #5 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #6 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #1 "⥘"8 \lcBarStop #5 ##f \lcBarStop #6 ##f \lcBarStart #7 #"sol" #0 "." "." \lcBarStart #8 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcBarStop #7 ##f \lcBarStop #8 ##f \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 |
  \lcBarStart #9 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBarStart #10 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcFaMax #1 "a"16 \lcBarStop #9 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "." }16 \lcBarStop #10 ##f \lcBarStart #11 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }8 \lcBarStart #12 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #13 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } }16 \lcBarStop #11 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcBarStop #12 ##f \lcBarStop #13 ##f \lcBarStart #14 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #15 #"sol" #1 "." "." \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \lcBand #"sol" #1 "." }8 \lcBarStart #16 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥤" \super "e" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥤" \super "e" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥤" \super "e" } }16 \lcBarStop #14 ##f \lcFaMax #1 "❟"16 \lcBarStop #15 ##f \lcBarStop #16 ##f \lcBarStart #17 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥤" \super "e" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥤" \super "e" } \lcBarStart #18 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥤" \super "e" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } }8 \lcFaMax #1 "é"16 \lcBarStop #17 ##f \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "Ϟ" \super "i" } }16 |
  \lcBarStop #18 ##f \lcBarStart #19 #"sol" #1 "." "." \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥤" \super "e" } \lcBand #"sol" #1 "." }8 \lcFaMax #1 "a"16 \lcBarStart #20 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #19 ##f \lcBarStart #21 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } }8 \lcBarStop #20 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #21 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcBarStart #22 #"fa" #0 "⥘" "⥘" \lcBarStart #23 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStop #23 ##f \lcBarStart #24 #"sol" #0 "q" "q" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 |
  \lcBarStop #22 ##f \lcBarStop #24 ##f \lcBarStart #25 #"fa" #0 "a" "a" \lcBarStart #26 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8. \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStart #27 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \raise #3.2 "." }8 \lcBarStop #25 ##f \lcBarStop #26 ##f \lcBarStart #28 #"fa" #0 "❟" "❟" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #28 ##f \lcBarStart #29 #"fa" #0 "p" "p" \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #27 ##f \lcBarStart #30 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }32*5 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }32 |
  \lcBarStop #29 ##f \lcBarStart #31 #"fa" #0 "❟" "❟" \lcBarStart #32 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }8 \lcBarStop #30 ##f \lcBarStop #32 ##f \lcBarStart #33 #"fa" #1 "y" "y" \lcBarStart #34 #"fa" #2 "." "." \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 "r" \raise #3.2 "y" \raise #6.4 "." }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStop #31 ##f \lcBarStop #33 ##f \lcBarStop #34 ##f \lcBarStart #35 #"fa" #0 "é" "é" \lcBarStart #36 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #37 #"sol" #1 "t" "t" \lcFaMax #2 \markup \overlay { "é" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "t" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStop #35 ##f \lcBarStop #36 ##f \lcBarStop #37 ##f \lcBarStart #38 #"fa" #0 "❟" "❟" \lcBarStart #39 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "v" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 |
  \lcBarStop #38 ##f \lcBarStop #39 ##f \lcBarStart #40 #"fa" #0 "p" "p" \lcBarStart #41 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #42 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 "v" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcBarStop #42 ##f \lcBarStart #43 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }16 \lcBarStop #40 ##f \lcBarStop #41 ##f \lcBarStop #43 ##f \lcBarStart #44 #"fa" #0 "❟" "❟" \lcBarStart #45 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #46 #"sol" #0 "✕" "✕" \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 "✕" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #45 ##f \lcBarStop #46 ##f \lcBarStart #47 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #48 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStart #49 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #48 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }32 |
  \lcBarStop #44 ##f \lcBarStop #47 ##f \lcBarStop #49 ##f \lcBarStart #50 #"fa" #1 "." "." \lcBarStart #51 #"sol" #0 "✕" "✕" \lcBarStart #52 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "✕" \raise #3.2 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcBarStart #53 #"fa" #0 "❟" "❟" \lcFaMax #1 "❟"8 \lcBarStop #50 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8. \lcBarStart #54 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \raise #3.2 "." }16 \lcBarStop #51 ##f \lcBarStop #52 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #2 "v" }2 |
  \lcBarStop #53 ##f \lcBarStop #54 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStart #55 #"sol" #0 "✕" "✕" \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #0 "✕" }8 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #55 ##f \lcBarStart #56 #"fa" #0 "y" "y" \lcFaMax #1 \markup \overlay { "y" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcBarStop #56 ##f \lcBarStart #57 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #0 "q" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcBarStop #57 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 |
  \lcBarStart #58 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #59 #"sol" #0 "✕" "✕" \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 "✕" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8 \lcFaMax #1 "p"16 \lcFaMax #1 "é"16 \lcBarStop #58 ##f \lcBarStop #59 ##f \lcBarStart #60 #"fa" #0 "w" "w" \lcBarStart #61 #"sol" #0 "." "." \lcFaMax #1 \markup \overlay { "w" \lcBand #"sol" #0 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "m" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcBarStop #60 ##f \lcBarStop #61 ##f \lcBarStart #62 #"fa" #0 "é" "é" \lcBarStart #63 #"sol" #0 "." "." \lcBarStart #64 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #63 ##f \lcBarStart #65 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } }8. \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }16 |
  \lcBarStop #62 ##f \lcBarStop #64 ##f \lcBarStop #65 ##f \lcBarStart #66 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #67 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }8 \lcBarStart #68 #"fa" #0 "a" "a" \lcFaMax #1 "a"16 \lcBarStop #66 ##f \lcBarStop #67 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStart #69 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8. \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcBarStop #68 ##f \lcBarStop #69 ##f \lcBarStart #70 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #71 #"sol" #0 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcBarStart #72 #"fa" #0 "b" "b" \lcFaMax #1 "b"8 \lcBarStop #70 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }8 \lcBarStart #73 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #71 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }16 |
  \lcBarStop #72 ##f \lcBarStop #73 ##f \lcBarStart #74 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #75 #"sol" #0 "q" "q" \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "q" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }4 \lcBarStart #76 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8 \lcBarStop #75 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 \lcBarStop #74 ##f \lcBarStop #76 ##f \lcBarStart #77 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #78 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8. \lcBarStart #79 #"fa" #0 "⥘" "⥘" \lcFaMax #1 "⥘"16 \lcBarStop #77 ##f \lcBarStop #78 ##f \lcBarStart #80 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8. \lcBarStop #79 ##f \lcBarStart #81 #"fa" #0 "✕" "✕" \lcBarStart #82 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #2 \markup \overlay { "✕" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 |
  \lcBarStop #80 ##f \lcBarStart #83 #"fa" #2 "." "." \lcFaMax #3 \markup \overlay { \raise #6.4 "." }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcBarStop #81 ##f \lcBarStop #82 ##f \lcBarStart #84 #"fa" #0 "⥘" "⥘" \lcBarStart #85 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStop #83 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }16 \lcBarStop #84 ##f \lcBarStop #85 ##f \lcBarStart #86 #"fa" #0 "é" "é" \lcBarStart #87 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #88 #"sol" #0 "q" "q" \lcFaMax #2 \markup \overlay { "é" \lcBand #"sol" #0 "q" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStop #88 ##f \lcBarStart #89 #"fa" #0 "a" "a" \lcBarStart #90 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } }16 |
  \lcBarStop #89 ##f \lcBarStop #90 ##f \lcBarStart #91 #"fa" #0 "b" "b" \lcBarStart #92 #"sol" #0 "." "." \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 "." }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }8 \lcBarStart #93 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #92 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }16 \lcBarStop #91 ##f \lcBarStop #93 ##f \lcBarStart #94 #"fa" #0 "é" "é" \lcBarStart #95 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \lcFaMax #2 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "q" }8. \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcBarStop #95 ##f \lcBarStart #96 #"fa" #1 "⥘" "⥘" \lcBarStart #97 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 "⥘" \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 |
  \lcBarStop #94 ##f \lcBarStop #96 ##f \lcBarStop #97 ##f \lcBarStart #98 #"fa" #1 "a" "a" \lcBarStart #99 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "Ϟ" \super "i" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "Ϟ" \super "i" } \lcBarStart #100 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \lcBarStart #101 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "Ϟ" \super "i" } \raise #3.2 "a" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }8 \lcFaMax #1 "↹"8 \lcBarStop #99 ##f \lcBarStop #100 ##f \lcBarStop #101 ##f \lcBarStart #102 #"fa" #0 "⥣" "⥣" \lcFaMax #1 "⥣"8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #98 ##f \lcBarStop #102 ##f \lcBarStart #103 #"sol" #1 "v" "v" \lcFaMax #2 \markup \overlay { "b" \raise #3.2 "a" \lcBand #"sol" #1 "v" }4 \lcBarStart #104 #"fa" #0 "w" "w" \lcBarStart #105 #"fa" #1 "⥘" "⥘" \lcFaMax #2 \markup \overlay { "w" \raise #3.2 "⥘" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }16 |
  \lcBarStop #103 ##f \lcBarStop #104 ##f \lcBarStop #105 ##f \lcBarStart #106 #"fa" #0 "é" "é" \lcBarStart #107 #"fa" #1 "⥘" "⥘" \lcBarStart #108 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #2 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \raise #3.2 "⥘" \lcBand #"sol" #1 "v" }4. \lcBarStart #109 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #107 ##f \lcBarStop #108 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "q" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #106 ##f \lcBarStop #109 ##f \lcBarStart #110 #"fa" #0 "✕" "✕" \lcBarStart #111 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #112 #"sol" #0 "." "." \lcFaMax #2 \markup \overlay { "✕" \lcBand #"sol" #0 "." \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #110 ##f \lcBarStop #111 ##f \lcFaMax #2 \markup \overlay { "⥘" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcBarStop #112 ##f \lcBarStart #113 #"fa" #0 "❟" "❟" \lcBarStart #114 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #115 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #3 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 |
  \lcBarStop #113 ##f \lcBarStop #114 ##f \lcBarStop #115 ##f \lcBarStart #116 #"fa" #1 "⥘" "⥘" \lcBarStart #117 #"sol" #0 "y" "y" \lcBarStart #118 #"sol" #1 "." "." \lcBarStart #119 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "y" \raise #3.2 "⥘" \lcBand #"sol" #1 "." \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStart #120 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"8 \lcBarStop #116 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "❟" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }16 \lcBarStop #117 ##f \lcBarStop #118 ##f \lcBarStop #119 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 "✕" }16 \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 "y" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }2 \lcBarStop #120 ##f |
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
  \lcBiBande \lcFaMax #1 "⏚"8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 |
  \lcBarStart #1 #"fa" #1 "⥘" "⥘" \lcBarStart #2 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 "⥘" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStart #3 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"8 \lcBarStop #2 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcBarStop #3 ##f \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }4 \lcBarStop #1 ##f \lcBarStart #4 #"fa" #0 "❟" "❟" \lcBarStart #5 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #6 #"sol" #0 "✕" "✕" \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 "✕" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 "v" }4. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }8 |
  \lcBarStop #4 ##f \lcBarStop #5 ##f \lcBarStop #6 ##f \lcBarStart #7 #"fa" #1 "⥘" "⥘" \lcBarStart #8 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #9 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #10 #"sol" #2 "v" "v" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "⥘" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #2 "v" }4 \lcBarStart #11 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"2 \lcBarStop #8 ##f \lcBarStop #9 ##f \lcBarStop #10 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "l" }4 \lcBarStop #7 ##f \lcBarStop #11 ##f \lcBarStart #12 #"fa" #0 "⥣" "⥣" \lcBarStart #13 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "⥣" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #1 "l" }4. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "✕" }8 |
  \lcBarStop #12 ##f \lcBarStop #13 ##f \lcBarStart #14 #"fa" #0 "w" "w" \lcFaMax #1 \markup \overlay { "w" \lcBand #"sol" #0 "l" }4 \lcBarStart #15 #"sol" #1 "v" "v" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }4 \lcBarStart #16 #"fa" #1 "⥘" "⥘" \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }8 \lcBarStart #17 #"sol" #2 "r" "r" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "r" }8 \lcBarStop #14 ##f \lcBarStart #18 #"fa" #0 "é" "é" \lcBarStart #19 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }8 \lcBarStop #15 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "⏚" }8 \lcBarStop #16 ##f \lcBarStop #17 ##f \lcBarStart #20 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "t" }4. \lcBarStop #19 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "v" }8 |
  \lcBarStop #18 ##f \lcBarStart #21 #"fa" #0 "a" "a" \lcBarStart #22 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBarStart #23 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }4 \lcBarStop #20 ##f \lcBarStart #24 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcBarStop #23 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #21 ##f \lcBarStart #25 #"fa" #0 "✕" "✕" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #1 "v" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "x" }8 \lcBarStop #22 ##f \lcBarStop #24 ##f \lcBarStop #25 ##f \lcBarStart #26 #"fa" #1 "." "." \lcBarStart #27 #"sol" #1 "r" "r" \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 "." \lcBand #"sol" #1 "r" }4 \lcBarStart #28 #"fa" #0 "⥘" "⥘" \lcBarStart #29 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStop #26 ##f \lcBarStart #30 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }8 \lcBarStop #27 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "x" }8 |
  \lcBarStop #28 ##f \lcBarStart #31 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #32 #"sol" #1 "x" "x" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 "x" }16 \lcBarStop #30 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 "q" }16 \lcBarStop #29 ##f \lcBarStart #33 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBarStart #34 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16*5 \lcBarStop #32 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "x" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "d" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }4 \lcBarStop #31 ##f \lcBarStop #33 ##f \lcBarStop #34 ##f \lcBarStart #35 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #36 #"fa" #1 "q" "q" \lcBarStart #37 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "q" \lcBand #"sol" #1 "v" }4. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "d" }8 |
  \lcBarStop #35 ##f \lcBarStop #36 ##f \lcBarStop #37 ##f \lcBarStart #38 #"fa" #1 "." "." \lcBarStart #39 #"sol" #0 "v" "v" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "v" \raise #3.2 "." }4 \lcBarStart #40 #"fa" #0 "❟" "❟" \lcFaMax #1 "❟"4 \lcBarStop #38 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }4 \lcBarStop #39 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "✕" \raise #3.2 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #2 "v" }2 \lcBarStop #40 ##f \lcFaMax #1 "⏚"8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 |
  \lcBarStart #41 #"fa" #1 "." "." \lcBarStart #42 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 "." }4 \lcBarStart #43 #"fa" #0 "❟" "❟" \lcFaMax #1 "❟"8 \lcBarStop #42 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcBarStop #41 ##f \lcBarStop #43 ##f \lcBarStart #44 #"fa" #1 "." "." \lcBarStart #45 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 "." }8 \lcFaMax #1 "a"8 \lcBarStop #44 ##f \lcBarStop #45 ##f \lcBarStart #46 #"fa" #0 "p" "p" \lcBarStart #47 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBarStart #48 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcBarStop #46 ##f \lcBarStop #47 ##f \lcBarStop #48 ##f \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 "⥥" \lcBand #"sol" #2 "v" }4 \lcBarStart #49 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #50 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBarStart #51 #"sol" #2 "t" "t" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "t" }8 \lcFaMax #1 "❟"16 \lcFaMax #1 "p"16 |
  \lcBarStop #49 ##f \lcBarStop #50 ##f \lcBarStop #51 ##f \lcBarStart #52 #"fa" #0 "⥣" "⥣" \lcBarStart #53 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBarStart #54 #"sol" #2 "t" "t" \lcFaMax #1 \markup \overlay { "⥣" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "t" }4 \lcBarStart #55 #"fa" #1 "a" "a" \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }8 \lcBarStop #54 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "t" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "v" }8 \lcBarStop #53 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcBarStop #52 ##f \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "v" }4 \lcBarStop #55 ##f \lcBarStart #56 #"fa" #0 "↹" "↹" \lcBarStart #57 #"fa" #1 "a" "a" \lcBarStart #58 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { "↹" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 "a" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }4. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 |
  \lcBarStop #56 ##f \lcBarStop #57 ##f \lcBarStop #58 ##f \lcBarStart #59 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStart #60 #"fa" #0 "⥘" "⥘" \lcFaMax #1 "⥘"8 \lcBarStart #61 #"sol" #1 "t" "t" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "t" }8 \lcBarStop #59 ##f \lcBarStart #62 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcBarStop #61 ##f \lcBarStart #63 #"sol" #1 "v" "v" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }8 \lcBarStop #60 ##f \lcBarStop #62 ##f \lcBarStart #64 #"fa" #0 "a" "a" \lcBarStart #65 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcBarStop #63 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }8 \lcBarStop #64 ##f \lcBarStop #65 ##f \lcBarStart #66 #"fa" #0 "p" "p" \lcBarStart #67 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #68 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 "v" }4 \lcBarStart #69 #"fa" #1 "⥘" "⥘" \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }8 \lcBarStop #68 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 |
  \lcBarStop #66 ##f \lcBarStop #67 ##f \lcBarStop #69 ##f \lcBarStart #70 #"fa" #0 "❟" "❟" \lcBarStart #71 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 "✕" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 "v" }4. \lcBarStart #72 #"sol" #0 "v" "v" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" \lcBand #"sol" #1 "✕" }8 \lcBarStop #70 ##f \lcBarStop #71 ##f \lcBarStart #73 #"fa" #0 "w" "w" \lcBarStart #74 #"fa" #1 "⥘" "⥘" \lcBarStart #75 #"sol" #1 "l" "l" \lcFaMax #2 \markup \overlay { "w" \raise #3.2 "⥘" \lcBand #"sol" #1 "l" }4. \lcBarStop #72 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }8 \lcBarStop #73 ##f \lcBarStop #75 ##f \lcBarStart #76 #"fa" #0 "é" "é" \lcBarStart #77 #"sol" #1 "t" "t" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 "v" \lcBand #"sol" #1 "t" }4 \lcBarStop #74 ##f \lcBarStart #78 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #79 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8 \lcBarStop #77 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "t" }8 |
  \lcBarStop #76 ##f \lcBarStop #78 ##f \lcBarStop #79 ##f \lcBarStart #80 #"fa" #0 "❟" "❟" \lcBarStart #81 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #82 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBarStart #83 #"sol" #2 "v" "v" \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 "✕" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "v" }4. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }8 \lcBarStop #81 ##f \lcBarStop #82 ##f \lcBarStop #83 ##f \lcBarStart #84 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #85 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4. \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcBarStop #84 ##f \lcBarStop #85 ##f \lcBarStart #86 #"fa" #1 "." "." \lcBarStart #87 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }4. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }8 |
  \lcBarStop #80 ##f \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStart #88 #"fa" #1 "⥘" "⥘" \lcBarStart #89 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "⥘" }4 \lcBarStart #90 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"4 \lcBarStop #88 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "❟" }4 \lcBarStop #89 ##f \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "y" \raise #3.2 "⥘" \lcBand #"sol" #1 "." \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }2 \lcBarStop #90 ##f \lcFaMax #1 "⏚"4 |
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
  \lcBiBande \lcBarStart #1 #"fa" #0 "✕" "✕" \lcBarStart #2 #"fa" #1 "⥘" "⥘" \lcBarStart #3 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \raise #3.2 "⥘" \lcBand #"sol" #1 "v" \lcBand #"sol" #2 "l" }16*5 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "t" }16 \lcBarStart #4 #"sol" #1 "v" "v" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }2 \lcBarStop #3 ##f \lcBarStart #5 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStop #4 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "x" }4 |
  \lcBarStop #1 ##f \lcBarStop #2 ##f \lcBarStop #5 ##f \lcBarStart #6 #"fa" #0 "❟" "❟" \lcBarStart #7 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 "r" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }4. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }8 \lcBarStop #7 ##f \lcBarStart #8 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #9 #"sol" #0 "v" "v" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "v" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "r" }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }8 |
  \lcBarStop #6 ##f \lcBarStop #8 ##f \lcBarStop #9 ##f \lcBarStart #10 #"fa" #0 "é" "é" \lcBarStart #11 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #12 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #2 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "t" }4. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "t" }8 \lcBarStop #10 ##f \lcBarStop #11 ##f \lcBarStop #12 ##f \lcBarStart #13 #"fa" #0 "a" "a" \lcBarStart #14 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #15 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcFaMax #2 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 "t" }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }4 |
  \lcBarStop #13 ##f \lcBarStop #14 ##f \lcBarStop #15 ##f \lcBarStart #16 #"fa" #0 "b" "b" \lcBarStart #17 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #18 #"sol" #1 "v" "v" \lcFaMax #2 \markup \overlay { "b" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "v" }4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }4 \lcBarStop #17 ##f \lcBarStart #19 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStop #16 ##f \lcFaMax #1 "é"4 \lcFaMax #1 "❟"4 \lcFaMax #1 "✕"4 |
  \lcBarStop #18 ##f \lcBarStop #19 ##f \lcBarStart #20 #"fa" #0 "a" "a" \lcFaMax #1 "a"4 \lcBarStart #21 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }4 \lcBarStart #22 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }4 \lcBarStop #21 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }4 \lcBarStop #20 ##f \lcBarStart #23 #"fa" #0 "✕" "✕" \lcBarStart #24 #"sol" #2 "v" "v" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #2 "v" }4 \lcBarStop #22 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }4 |
  \lcBarStop #23 ##f \lcBarStart #25 #"fa" #0 "⥘" "⥘" \lcBarStart #26 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }4 \lcBarStart #27 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }4 \lcBarStop #26 ##f \lcBarStart #28 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStop #24 ##f \lcBarStart #29 #"sol" #2 "t" "t" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "t" }4 \lcBarStop #25 ##f \lcFaMax #1 "⥘"4 |
  \lcBarStop #27 ##f \lcBarStop #28 ##f \lcBarStart #30 #"fa" #0 "a" "a" \lcBarStart #31 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }4 \lcBarStop #29 ##f \lcBarStart #32 #"sol" #1 "v" "v" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "v" }4 \lcBarStop #30 ##f \lcBarStop #31 ##f \lcBarStart #33 #"fa" #0 "p" "p" \lcBarStart #34 #"sol" #2 "l" "l" \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #2 "l" }4 \lcBarStop #32 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }4 \lcBarStart #35 #"fa" #1 "⥘" "⥘" \lcBarStart #36 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 "⥘" }4 \lcBarStop #34 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "z" }4 |
  \lcBarStop #33 ##f \lcBarStop #35 ##f \lcBarStop #36 ##f \lcFaMax #3 \markup \overlay { "❟" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 "v" \raise #6.4 "." \lcBand #"sol" #2 "✕" }1. |
  \lcBarStart #37 #"fa" #0 "❟" "❟" \lcFaMax #1 "❟"4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }4 \lcBarStart #38 #"fa" #1 "." "." \lcBarStart #39 #"sol" #0 "v" "v" \lcBarStart #40 #"sol" #1 "✕" "✕" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "v" \raise #3.2 "." \lcBand #"sol" #1 "✕" \lcBand #"sol" #2 "z" }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "z" }4 |
  \lcBarStop #37 ##f \lcBarStop #39 ##f \lcBarStop #40 ##f \lcBarStart #41 #"fa" #0 "⥘" "⥘" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "c" }4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }4 \lcBarStop #38 ##f \lcBarStop #41 ##f \lcBarStart #42 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #43 #"sol" #0 "q" "q" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #0 "q" \lcBand #"sol" #1 "l" }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }4 |
  \lcBarStop #42 ##f \lcBarStop #43 ##f \lcBarStart #44 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBarStart #45 #"sol" #1 "z" "z" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 "z" }4 \lcFaMax #1 "⥘"4 \lcBarStop #44 ##f \lcBarStop #45 ##f \lcBarStart #46 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #47 #"sol" #0 "q" "q" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 "q" \lcBand #"sol" #1 "d" }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "d" }4 |
  \lcBarStop #46 ##f \lcBarStop #47 ##f \lcBarStart #48 #"fa" #0 "✕" "✕" \lcBarStart #49 #"sol" #0 "v" "v" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 "v" }4 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }4 \lcBarStart #50 #"fa" #2 "." "." \lcFaMax #3 \markup \overlay { \raise #6.4 "." }4 \lcBarStop #49 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }4 |
  \lcBarStop #48 ##f \lcBarStart #51 #"fa" #1 "⥘" "⥘" \lcBarStart #52 #"sol" #1 "⥥" "⥥" \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" \lcBand #"sol" #1 "⥥" }4 \lcBarStop #50 ##f \lcBarStart #53 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }4 \lcBarStart #54 #"sol" #2 "t" "t" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "t" }4 \lcBarStop #52 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "⥥" }4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }2 |
  \lcBarStop #53 ##f \lcBarStop #54 ##f \lcBarStart #55 #"fa" #0 "✕" "✕" \lcBarStart #56 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #1 "t" }4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "l" }8 \lcBarStop #51 ##f \lcBarStop #56 ##f \lcBarStart #57 #"fa" #1 "⥘" "⥘" \lcBarStart #58 #"sol" #1 "v" "v" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 "⥘" \lcBand #"sol" #1 "v" }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥥" }4 |
  \lcBarStop #55 ##f \lcBarStop #58 ##f \lcBarStart #59 #"fa" #0 "é" "é" \lcBarStart #60 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }4 \lcBarStop #57 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }4 \lcBarStop #60 ##f \lcBarStart #61 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #62 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #63 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "t" }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "t" }4 |
  \lcBarStop #59 ##f \lcBarStop #61 ##f \lcBarStop #62 ##f \lcBarStop #63 ##f \lcBarStart #64 #"fa" #1 "a" "a" \lcFaMax #2 \markup \overlay { "⥣" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \raise #3.2 "a" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "t" }2 \lcBarStart #65 #"fa" #0 "b" "b" \lcBarStart #66 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBarStart #67 #"sol" #2 "v" "v" \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "v" }2 \lcBarStart #68 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStop #67 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "r" }4 |
  \lcBarStop #64 ##f \lcBarStop #65 ##f \lcBarStop #66 ##f \lcBarStop #68 ##f \lcFaMax #1 \markup \overlay { "w" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 "v" \lcBand #"sol" #2 "r" }2 \lcBarStart #69 #"fa" #0 "é" "é" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 "v" \lcBand #"sol" #2 "t" }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "t" }4 |
  \lcBarStop #69 ##f \lcBarStart #70 #"fa" #0 "❟" "❟" \lcBarStart #71 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #72 #"sol" #2 "v" "v" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #2 "v" }4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }4 \lcBarStop #70 ##f \lcBarStop #71 ##f \lcBarStop #72 ##f \lcBarStart #73 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #74 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #75 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }2. \lcFaMax #1 "✕"4 |
  \lcBarStop #73 ##f \lcBarStop #74 ##f \lcBarStop #75 ##f \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }2 \lcBarStart #76 #"fa" #1 "⥘" "⥘" \lcBarStart #77 #"sol" #0 "." "." \lcBarStart #78 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #79 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 "⥘" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }2 \lcBarStart #80 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"8 \lcBarStop #76 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "p" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "❟" }8 |
  \lcBarStop #77 ##f \lcBarStop #80 ##f \lcBarStart #81 #"fa" #0 "é" "é" \lcBarStart #82 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }4 \lcBarStop #79 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStop #78 ##f \lcBarStop #82 ##f \lcBarStart #83 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #84 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }4 |
  \lcBarStop #81 ##f \lcBarStop #83 ##f \lcBarStop #84 ##f \lcBarStart #85 #"fa" #0 "❟" "❟" \lcBarStart #86 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #87 #"sol" #0 "." "." \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 "." \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }4. \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStart #88 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #89 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }4 |
  \lcBarStop #85 ##f \lcBarStop #88 ##f \lcBarStop #89 ##f \lcBarStart #90 #"fa" #1 "⥘" "⥘" \lcBarStart #91 #"fa" #2 "y" "y" \lcBarStart #92 #"fa" #3 "." "." \lcBarStart #93 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #4 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "⥘" \raise #6.4 "y" \raise #9.6 "." }2 \lcFaMax #1 "✕"2 \lcBarStop #91 ##f \lcBarStop #92 ##f \lcBarStop #93 ##f \lcBarStart #94 #"fa" #0 "w" "w" \lcFaMax #1 "w"4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }4 |
  \lcBarStop #90 ##f \lcBarStop #94 ##f \lcBarStart #95 #"fa" #1 "⥘" "⥘" \lcFaMax #2 \markup \overlay { "w" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 "⥘" \lcBand #"sol" #1 "v" \lcBand #"sol" #2 "r" }2 \lcBarStart #96 #"fa" #0 "é" "é" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 "v" \lcBand #"sol" #2 "t" }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #2 "t" }4 |
  \lcBarStop #95 ##f \lcBarStop #96 ##f \lcBarStart #97 #"fa" #0 "❟" "❟" \lcBarStart #98 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #99 #"sol" #2 "v" "v" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #2 "v" }4 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }4 \lcBarStop #97 ##f \lcBarStop #98 ##f \lcBarStop #99 ##f \lcBarStart #100 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #101 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #102 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }2. \lcFaMax #1 "✕"4 |
  \lcBarStop #100 ##f \lcBarStop #101 ##f \lcBarStop #102 ##f \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 "." \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }2 \lcBarStart #103 #"fa" #1 "⥘" "⥘" \lcBarStart #104 #"sol" #0 "." "." \lcBarStart #105 #"sol" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #106 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 "⥘" \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }2 \lcBarStart #107 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"8 \lcBarStop #103 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "p" }8 \lcFaMax #2 \markup \overlay { \raise #3.2 "❟" }8 |
  \lcBarStop #104 ##f \lcBarStop #107 ##f \lcBarStart #108 #"fa" #0 "é" "é" \lcBarStart #109 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } }4 \lcBarStop #106 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }4 \lcBarStop #105 ##f \lcBarStop #109 ##f \lcBarStart #110 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #111 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "f" \super "à" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }4 |
  \lcBarStop #108 ##f \lcBarStop #110 ##f \lcBarStop #111 ##f \lcBarStart #112 #"fa" #0 "❟" "❟" \lcBarStart #113 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #114 #"sol" #0 "." "." \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 "." \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }4. \lcBarStop #113 ##f \lcBarStop #114 ##f \lcBarStart #115 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #116 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }2. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }4 |
  \lcBarStop #112 ##f \lcBarStop #115 ##f \lcBarStop #116 ##f \lcBarStart #117 #"fa" #1 "⥘" "⥘" \lcBarStart #118 #"sol" #0 "y" "y" \lcBarStart #119 #"sol" #1 "." "." \lcBarStart #120 #"sol" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "y" \raise #3.2 "⥘" \lcBand #"sol" #1 "." \lcBand #"sol" #2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }2 \lcFaMax #1 "✕"1 \lcBarStop #117 ##f \lcBarStop #118 ##f \lcBarStop #119 ##f \lcBarStop #120 ##f |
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