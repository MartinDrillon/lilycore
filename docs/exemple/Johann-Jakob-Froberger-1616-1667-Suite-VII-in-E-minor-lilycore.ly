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
parolesAutoA = \lyricmode {
  "z"8 |
  "(obhz)"2 \lcTieStart #1 #1 #'single "" "è" "è"8 "t"8 "h"8. "c"16 |
  "(oz)"8 "h"8 "b"8. "↹"16 \lcTieStop #1 ##f \lcTieStart #2 #1 #'partial "(" "i" \lcTieStart #3 #2 #'partial "(i❜" "c" "(i❜c)"8 "b"8 "⥘"8. "é"16 |
  \lcTieStart #4 #3 #'single "" "." "."8 "b"8 \lcTieStop #3 ##f \lcTieStart #5 #2 #'single "" "h" "h"8 \lcTieStop #4 ##f "é"16 "o"16 \lcTieStop #2 ##f \lcTieStart #6 #1 #'partial "(" "i" "(i⥘)"8 \lcTieStop #5 ##f "c"16 "↹"16 \lcTieStart #7 #2 #'partial "(" "b" \lcTieStart #8 #3 #'partial "(b" "d" "(bd)"8 \lcTieStop #6 ##f "a"16 "e"16 |
  \lcTieStart #9 #1 #'partial "(w" "o" "(wo)"8 \lcTieStop #8 ##f "h"16 \lcTieStop #7 ##f "b"16 "(eb⥓)"8 "é"16 \lcTieStop #9 ##f "⥘"16 "(è.b)"16 "b"16 "⥓"16 "d"16 "(.h)"8 "(éc)"8 |
  "(bz)"16 "i"16 "a"16 "u"16 "o"8 "(⥘⥎)"8 \lcTieStart #10 #1 #'partial "(." "t" "(.t)"8 "h"8 "b"8. "↹"16 |
  "(⥘d)"8 "↹"8 \lcTieStop #10 ##f \lcTieStart #11 #1 #'partial "(" "c" "(c⥎)"8 "⥘"8 "(bz)"8 \lcTieStop #11 ##f "c"8 "(↹h)"8. "b"32 "↹"32 |
  "(dc)"8 "i"8 "(o⥓z)"8. "(⥘⥎)"16 \lcTieStart #12 #1 #'partial "(." "b" "(.bt)"8 "r"8 "t"8. "g"16 |
  "(⥘n)"8 \lcTieStop #12 ##f \lcTieStart #13 #1 #'partial "(" "b" "(br)"16 "n"16 "g"8 \lcTieStop #13 ##f "4"16 "g"16 "(ibn)"8 "t"8 "c"8. "z"16 |
  "(y⥎n)"8 "d"8 "⥎"8 "s"8 \lcTieStart #14 #1 #'partial "(qz" "t" "(qzt)"8 "."8 "i"8. "j"16 |
  \lcTieStart #15 #2 #'partial "(❟" "c" "(❟c)"8 "o"8 \lcTieStop #14 ##f "(⥘⥎)"8 "o"16. "❟"32 "(oz)"8 \lcTieStop #15 ##f \lcTieStart #16 #1 #'single "" "h" "h"8 "b"8. "↹"16 |
  \lcTieStop #16 ##t \lcTieStart #17 #1 #'partial "(o4↹" "c" "(o4↹c)"8 "⥘"8 \lcTieStart #18 #2 #'partial "(u" "b" "(ub)"8 \lcTieStop #17 ##f "ƒ"32 "⥎"32 "t"16 \lcTieStart #19 #1 #'partial "(" "j" \lcTieStart #20 #3 #'partial "(j" "6" "(j6)"8 \lcTieStart #21 #4 #'single "" "g" "g"8 \lcTieStop #18 ##f "é"16 \lcTieStop #20 ##f \lcTieStart #22 #2 #'single "" "c" "c"16 \lcTieStop #21 ##f \lcTieStart #23 #3 #'single "" "⥎" "⥎"16 "b"16 |
  "↹"8 \lcTieStop #22 ##f \lcTieStop #23 ##f "(c⥎)"8 "(cz)"8 "h"8 \lcTieStop #19 ##f "(dc)"8 "u"8 "y"8. "q"16 |
  "(edh)"16 "o"16 "⥘"16 "."16 "(é↹)"8 "."8 "(u⥘d)"8 "⥎"8 "(j↹h⥤)"8. "⥤"16 |
  "(idt)"8 "c"8 "d"8. "h"16 "(⥢↹c)"8 "⥕"8 "g"8. "r"16 |
  "(ibcn)"8 "n"8 \lcTieStart #24 #1 #'partial "(" "d" "(dz)"8. "⥎"16 "(ut)"16 "c"16 "z"8 "(pz⥎)"8. "c"16 |
  \lcTieStop #24 ##t "(.z)"8 \lcTieStart #25 #1 #'single "" "q" "q"8 "u"8 "."8 "(bdz)"4. \lcTieStop #25 ##f "t"8 |
  \lcTieStart #26 #1 #'partial "(.dz" "t" "(.dzt)"8 "q"8. \lcTieStop #26 ##f "t"16 "⥎"16 "z"16 \lcTieStart #27 #1 #'partial "(y" "⥎" "(y⥎)"8 "d"8 "n"8 \lcTieStop #27 ##f \lcTieStart #28 #1 #'single "" "⥎" "⥎"8 |
  "(id⥎)"8 \lcTieStop #28 ##f "t"16 "s"16 "(bdƒ)"8. "ƒ"16 "(j⥎)"8 "é"8 "h"8 "z"8 |
  \lcTieStart #29 #1 #'partial "(u" "c" "(uc)"8 "d"8 "⥘"8. "é"16 "(qb)"16 \lcTieStop #29 ##f "c"16 "h"16 \lcTieStart #30 #1 #'single "" "↹" "↹"16 \lcTieStart #31 #2 #'single "" "6" "6"16 \lcTieStop #30 ##f "↹"16 \lcTieStart #32 #1 #'single "" "d" "d"8 |
  "e"8. \lcTieStop #31 ##f \lcTieStop #32 ##f "(d6)"16 "(édh)"8 "↹"16 "."16 \lcTieStart #33 #1 #'partial "(" "i" \lcTieStart #34 #2 #'partial "(i⥘" "d" "(i⥘d)"8. "u"16 \lcTieStart #35 #3 #'chord "" "" "(.b)"8. \lcTieStop #33 ##f "q"16 |
  \lcTieStop #34 ##t \lcTieStart #36 #1 #'partial "(" "a" "(ah)"16 \lcTieStop #35 ##f "(.b)"16 "(⥘é)"16. "(o.)"32 "(é⥓)"16 \lcTieStop #36 ##f "a"16 "i"16. "e"32 "(ué⥓c)"8 "d"16 "⥓"16 "(qbz)"8 "⥓"16 "d"16 |
  \lcTieStart #37 #1 #'partial "(y" "d" \lcTieStart #38 #2 #'partial "(yd" "⥎" "(yd⥎)"8 "u"8 "é"16 \lcTieStop #38 ##f "t"16 "⥎"16 "t"16 \lcTieStop #37 ##f "(yd⥎s)"8. "(⥎s)"16 "(qdzt)"8 "."16 "v"16 |
  "(.é⥎g)"8. "g"16 "(⥣n)"8 "(or)"8 \lcTieStart #39 #1 #'partial "(u⥎" "⥥" "(u⥎⥥)"16 "é"16 "b"16 "à"16 "d"16 "⥎"16 "t"16 "s"16 |
  \lcTieStart #40 #2 #'partial "(." "⥤" "(.⥤)"16 "d"16 "h"16 "6"16 \lcTieStart #41 #3 #'single "" "z" "z"16 \lcTieStop #40 ##f "⥤"16 \lcTieStop #39 ##f "r"16 "r"16 \lcTieStart #42 #1 #'partial "(é" "⥎" \lcTieStart #43 #2 #'partial "(é⥎g" "r" "(é⥎gr)"16 \lcTieStop #41 ##f "z"16 "6"16 "h"16 "6"16 \lcTieStop #42 ##f \lcTieStart #44 #1 #'single "" "⥎" "⥎"16 \lcTieStop #43 ##f \lcTieStart #45 #2 #'single "" "n" "n"16 "d"16 |
  \lcTieStart #46 #3 #'partial "(e" "h" "(eh)"16 \lcTieStop #44 ##f "ƒ"16 "⥎"16 "t"16 \lcTieStop #45 ##f "(⥎s)"8 \lcTieStop #46 ##f \lcTieStart #47 #1 #'single "" "h" "h"8 \lcTieStart #48 #2 #'partial "(w" "t" "(wt)"8 \lcTieStop #47 ##f "h"8 "d"8 "h"16 "b"16 |
  \lcTieStart #49 #1 #'partial "(" "e" \lcTieStart #50 #3 #'partial "(e" "⥓" "(e⥓)"8 \lcTieStart #51 #4 #'single "" "h" "h"8 \lcTieStop #48 ##f "⥎"16 \lcTieStop #49 ##f "e"16 "q"16. "3"32 \lcTieStop #50 ##f \lcTieStop #51 ##f \lcTieStart #52 #1 #'partial "(è" "⥓" \lcTieStart #53 #2 #'partial "(è⥓" "h" \lcTieStart #54 #3 #'partial "(è⥓h" "⥎" "(è⥓h⥎)"8 "p"8 "è"16 \lcTieStop #52 ##f "b"16 \lcTieStop #54 ##f "ƒ"16 \lcTieStop #53 ##f "d"16 |
  \lcTieStart #55 #1 #'partial "(yé↹" "⥎" "(yé↹⥎)"32*5 \lcTieStop #55 ##f "⥎"32 "t"32 "s"32 "n"16 "d"8 "s"16 \lcTieStart #56 #1 #'partial "(w" "d" "(wdt)"32*5 \lcTieStop #56 ##f "b"32 "⥓"32 "d"32 "h"8 "b"16 "d"16 |
  "(eo⥓)"8 "é"8 "(aoé)"16 "⥎"8 "t"32 "s"32 "(i⥘é❜)"8 \lcTieStart #57 #1 #'single "" "t" "t"8 "."32 \lcTieStop #57 ##f "t"32 "g"32 "n"32 "r"8 |
  "e"8 \lcTieStart #58 #1 #'partial "(" "h" "(hz)"8 "⥎"16 "t"32 "⥎"32 \lcTieStart #59 #2 #'single "" "z" "z"16 \lcTieStop #58 ##f \lcTieStart #60 #1 #'single "" "h" "h"16 "i"8 \lcTieStop #59 ##f \lcTieStop #60 ##f "(hz)"8 "(bhc)"8. "❜"16 |
  "(oh)"8 \lcTieStart #61 #1 #'single "" "è" "è"8 "i"8. "o"16 "(?bh)"4. \lcTieStop #61 ##f \skip 8 |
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
  \skip 8 "h"8 "z"8 "c"16 "h"16 "t"8 "b"8 "(àh)"8 "(b⥎)"16 "é"16 |
  "(bz)"8 "o"16 "h"16 "(hc)"8. "❜"16 "(hz)"8 "o"8 "(.bd)"8 "⥘"16 "(o⥓h)"16 |
  "(⥘⥓d)"8 "u"16 "(.b)"16 "(ob⥓)"8 "(⥘é)"16 "d"16 "(.éb)"8 "."16 "i"16 "(a.é)"8 "e"16 "(u⥘)"16 |
  "(q.b)"8 "u"16 \lcTieStart #1 #1 #'single "" "." "."16 "é"8 \lcTieStop #1 ##f "."16 "(⥘d)"16 "(od)"8 "h"8 "(↹z)"8 "c"16 "h"16 |
  \lcTieStart #2 #1 #'partial "(" "u" \lcTieStart #3 #2 #'partial "(ud" "c" "(udc)"8. "é"16 \lcTieStart #4 #3 #'single "" "b" "b"8 \lcTieStop #2 ##f \lcTieStop #3 ##f "(id)"16 "z"16 "(ah)"8 "c"16 "z"16 \lcTieStop #4 ##f \lcTieStart #5 #1 #'partial "(" "é" \lcTieStart #6 #2 #'partial "(é" "⥎" "(é⥎)"32*5 \lcTieStop #6 ##f "z"32 "c"32 "h"32 |
  "(id)"8 "t"8 \lcTieStop #5 ##f "(?bn)"8 "s"16 "t"16 "(eés)"8 "h"8 "(izt)"8. "❜"16 |
  "(aht)"8 "o"8 "."8 "(⥘⥎)"16 "o"16 "(i⥘❜⥎)"8 "t"16 "⥎"16 "(.hz)"8 "é"16 "c"32 "z"32 |
  "(b❜c)"8 \lcTieStart #7 #1 #'single "" "i" "i"8 "⥘"8. \lcTieStart #8 #2 #'single "" "b" "b"16 "(❜ct)"2 |
  \lcTieStop #7 ##t \lcTieStop #8 ##t "c"8 "z"16 "h"16 "(b❜)"8 "à"16 "é"16 "(?h)"8 "c"16 "d"16 "(é↹)"8 "d"16 "(.h)"16 |
  "(i⥘❜)"8 "a"16 "e"16 "(wbh)"8 "6"16 "d"16 "(eb⥓)"16 "o"16 "⥘"16 "."16 "é"8. "o"16 |
  "(⥘é⥓)"8 \lcTieStart #9 #1 #'single "" "u" "u"16 "(.b)"16 "(.é)"8. "⥘"16 \lcTieStop #9 ##f \lcTieStart #10 #1 #'partial "(." "b" "(.b)"8 "q"8 "u"8 "."16 \lcTieStop #10 ##f "b"16 |
  "(.é↹)"4 "⥘"8 "⥎"16 "❜"16 "(.h)"8. \lcTieStart #11 #1 #'single "" "o" "o"16 "(éc)"8. \lcTieStop #11 ##f \lcTieStart #12 #1 #'chord "" "" "(❟⥘)"16 |
  \lcTieStart #13 #2 #'single "" "b" "b"8 "t"16 "c"16 \lcTieStop #12 ##f "(oz)"8 "h"16 "b"16 \lcTieStop #13 ##f "(eé↹)"8 "⥎"16 "h"16 "(uc)"8 "d"16 "é"16 |
  "(qb)"8 "u"8 "."8 "z"16 "b"16 "(e.é↹)"8. "(⥘d)"16 "(o.d)"8 "h"16 "↹"16 |
  "(u⥘éd)"8 "p"8 "y"8 "n"16 "⥎"16 "(qut)"4 "(wo)"8 "h"16 "b"16 |
  \lcTieStart #14 #1 #'partial "(e" "o" \lcTieStart #15 #2 #'partial "(eo" "⥓" "(eo⥓t)"4. "⥎"16 \lcTieStop #14 ##f \lcTieStop #15 ##f "(é↹)"16 "(❟ébc)"8 "z"16 "(o.h)"16 "(i⥘éh)"8. "❜"16 |
  \lcTieStart #16 #1 #'partial "(o" "?" \lcTieStart #17 #2 #'partial "(o?" "b" \lcTieStart #18 #3 #'partial "(o?b" "h" "(o?bh)"8 \lcTieStart #19 #4 #'single "" "è" "è"8 "i"8 "o"16 \lcTieStop #16 ##f \lcTieStop #17 ##f \lcTieStop #18 ##f "(⥘é❜)"16 "(?bh)"2 \lcTieStop #19 ##t |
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
  \skip 8 "z"8 |
  \lcTieStart #1 #1 #'partial "(" "o" "(obhz)"4 "è"8 "⥎"8 "z"8 "c"8 "(ah)"4 \lcTieStop #1 ##f "(i⥘❜t)"4. "t"8 |
  "(ohzt)"4 "è"2 "(zr)"4 "(y⥎r)"4. "f"8 |
  "(wr)"4 \lcTieStart #2 #1 #'single "" "t" "t"4 \lcTieStart #3 #2 #'single "" "o" "o"8 \lcTieStart #4 #3 #'single "" "n" "n"8 \lcTieStart #5 #4 #'partial "(e" "h" "(eh)"8 \lcTieStop #2 ##f \skip 8 \lcTieStop #3 ##f \lcTieStop #4 ##f \lcTieStart #6 #1 #'partial "(" "é" "(és)"4. \lcTieStop #5 ##f "(zt)"8 |
  "(uc⥎)"4 \lcTieStop #6 ##f "é"8 "⥎"8 "(jt)"8 "g"8 \lcTieStart #7 #1 #'partial "(ibc" "n" "(ibcn)"4 \lcTieStart #8 #2 #'partial "(o" "z" "(oz)"4 \lcTieStart #9 #3 #'single "" "h" "h"8 \lcTieStop #7 ##f "g"8 |
  \lcTieStart #10 #1 #'partial "(⥘" "g" "(⥘g)"16 \lcTieStop #9 ##f "h"16 "d"16 "↹"16 \lcTieStop #8 ##f \lcTieStart #11 #2 #'chord "" "" "(dc)"16*5 \lcTieStop #10 ##f "g"16 "t"16 "⥤"16 "t"4 \lcTieStop #11 ##f "(⥘↹ht)"4. "⥤"8 |
  "(bt)"4 \lcTieStart #12 #1 #'single "" "i" "i"4 "⥘"4 "(b❜ct)"2 \lcTieStop #12 ##f \skip 8 "c"8 |
  "(bc)"4 "i"8 "c"8 "(obz)"8 "u"8 "(a⥓h⥎)"8 "c"8 "(idƒt)"4 "(eh⥎s)"8 "i"16 "a"16 |
  "(yd⥎s)"4 \lcTieStart #13 #1 #'single "" "u" "u"8 "s"8 "t"8 "⥎"8 "(qzt)"4 \lcTieStop #13 ##f "(puz⥎)"4. "c"8 |
  \lcTieStart #14 #1 #'partial "(è" "z" "(èz)"4 "o"8 \lcTieStart #15 #2 #'single "" "s" "s"8 "z"8 \lcTieStop #14 ##f \lcTieStop #15 ##f \lcTieStart #16 #1 #'single "" "t" "t"8 "(uc)"8 \lcTieStop #16 ##f "t"8 "(aht)"4 "o"8 "⥎"8 |
  "(i⥘❜t)"4. \lcTieStart #17 #1 #'partial "(" "t" "(tf)"8 \lcTieStart #18 #2 #'partial "(w" "o" "(wor)"4. \lcTieStop #17 ##f "t"8 "(ets)"4 \lcTieStop #18 ##f "(⥘⥎)"8 "s"8 |
  \lcTieStart #19 #1 #'partial "(" "i" "(i⥘❜⥎t)"4. "❜"8 "(.hz)"4. "é"8 "(bhc)"4. "❜"8 |
  \lcTieStop #19 ##t "(oh)"4 \lcTieStart #20 #1 #'single "" "è" "è"4 "i"4 "(o?bh)"2 \lcTieStop #20 ##f \skip 4 |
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
  \lcTieStart #1 #1 #'partial "(èo" "z" \lcTieStart #2 #2 #'partial "(èozt" "r" "(èoztr)"16*5 \lcTieStop #2 ##f "r"16 "n"16 "s"16 "t"2 \lcTieStop #1 ##f "z"4 "g"4 |
  "(i⥘n)"4. "n"8 "(.tn)"2. "r"8 "n"8 |
  "(e.hs)"4. "s"8 "(u⥘ds)"2. "t"4 |
  \lcTieStart #3 #1 #'partial "(" "q" "(q.dt)"4 "d"4 "z"4 \lcTieStop #3 ##f "e"4 "i"4 "j"4 |
  "u"4 \lcTieStart #4 #1 #'single "" "⥎" "⥎"4 \lcTieStart #5 #2 #'single "" "c" "c"4 \lcTieStop #4 ##f "⥎"4 \lcTieStart #6 #1 #'partial "(❟" "t" "(❟t)"4 \lcTieStop #5 ##f "c"4 |
  \lcTieStart #7 #2 #'partial "(" "o" "(oz)"4 "b"4 "h"4 \lcTieStart #8 #3 #'single "" "z" "z"4 \lcTieStop #6 ##f \lcTieStart #9 #1 #'single "" "s" "s"4 \lcTieStop #7 ##f "o"4 |
  \lcTieStop #8 ##t "(uc)"4 \lcTieStop #9 ##f \lcTieStart #10 #1 #'single "" "t" "t"4 "(ar)"4 \lcTieStop #10 ##f "t"4 "(o⥎)"4 "⥕"4 |
  "(i⥘bctf)"1. |
  "i"4 "⥕"4 \lcTieStart #11 #1 #'partial "(" "b" "(btf⥕)"2. "⥕"4 |
  "(ov)"4 "⥕"4 \lcTieStop #11 ##f "(é↹r)"2. "r"4 |
  "(ud⥕)"4 "o"4 "(⥘↹⥤)"2. "⥤"4 |
  "(❟t)"4 "⥘"4 \lcTieStart #12 #1 #'single "" "b" "b"4 "⥎"8 "z"8 "c"4 "⥎"4 |
  \lcTieStart #13 #2 #'partial "(" "o" "(oƒ)"4 \lcTieStop #12 ##f \lcTieStart #14 #1 #'single "" "h" "h"4 "s"4 "ƒ"4 "⥎"2 |
  \lcTieStop #14 ##t "(è⥎s)"4 "n"8 "r"8 \lcTieStop #13 ##f \lcTieStart #15 #1 #'partial "(" "o" "(o⥎t)"2. "ƒ"4 |
  "(e⥎)"4 \lcTieStop #15 ##f "o"4 "(éh⥎s)"2. "s"4 |
  "(yud⥎s)"2 "(qd⥎t)"2 "z"4 "n"4 |
  "(whtn)"2 "(ehts)"2. "(h⥎s)"4 |
  "(izt)"4 "❜"4 "(jhz⥎)"2. "j"4 |
  "(❟bc⥎)"2 \lcTieStart #16 #1 #'partial "(" "o" \lcTieStart #17 #2 #'partial "(ob" "h" \lcTieStart #18 #3 #'partial "(obh" "z" "(obhz)"2 "è"8 \lcTieStop #16 ##f "u"8 "a"8 "i"8 |
  "(e⥓)"4 \lcTieStop #18 ##f "z"4 \lcTieStop #17 ##f "(é⥓c)"2. "c"4 |
  "(i.bc)"8 "h"4. "(⥘éh)"2. "❜"4 |
  "(o?bh)"2 "è"2 "w"4 "n"4 |
  "(wohtn)"2 "(ehts)"2. "(h⥎s)"4 |
  "(izt)"4 "❜"4 "(jhz⥎)"2. "j"4 |
  "(❟bc⥎)"2 \lcTieStart #19 #1 #'partial "(" "o" \lcTieStart #20 #2 #'partial "(ob" "h" \lcTieStart #21 #3 #'partial "(obh" "z" "(obhz)"2 "è"8 \lcTieStop #19 ##f "u"8 "a"8 "i"8 |
  "(e⥓)"4 \lcTieStop #21 ##f "z"4 \lcTieStop #20 ##f "(é⥓c)"2. "c"4 |
  "(i.bc)"8 "h"4. "(⥘éh)"2. "❜"4 |
  "(o?bh)"2 "è"1 |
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