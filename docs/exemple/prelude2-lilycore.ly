\version "2.26.0"
global = {
    \time 2/2
    \partial 4*2 s2
    s1*18
    \bar "|."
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
  \skip 8. "↹"16 "d"8. \lcTieStart #1 #1 #'single "" "h" "h"16 |
  "u"8 \lcTieStop #1 ##f "h"8 \lcTieStart #2 #1 #'single "" "c" "c"8 \lcTieStart #3 #2 #'single "" "d" "d"8 "(pé)"16 \lcTieStop #2 ##f \skip 8 \lcTieStop #3 ##f "c"16 "z"8. \lcTieStart #4 #1 #'single "" "⥎" "⥎"16 |
  \lcTieStart #5 #2 #'single "" "o" "o"8. \lcTieStop #4 ##f "⥎"16 "d"8 \lcTieStart #6 #1 #'single "" "↹" "↹"16 "."32*2/3 "é"32*2/3 "4"32*2/3 \lcTieStart #7 #3 #'partial "(." "é" "(.é)"8. \lcTieStop #6 ##f "↹"16 "d"8. \lcTieStart #8 #1 #'single "" "h" "h"16 |
  \lcTieStop #5 ##t "⥔"8 \lcTieStop #8 ##f "h"8 \lcTieStop #7 ##f \lcTieStart #9 #1 #'single "" "d" "d"8 \lcTieStart #10 #2 #'single "" "é" "é"8 \grace { \markup { \lower #0.4 \fontsize #-3 "." }8 } "⥣"16 \lcTieStop #9 ##f \skip 8 \lcTieStop #10 ##f "⥎"16 "(é⥤)"8. "s"16 |
  \grace { \markup { \lower #0.4 \fontsize #-3 "s" }8 } \lcTieStart #11 #1 #'partial "(." "⥤" "(.⥤)"8. "d"16 "h"8. \lcTieStop #11 ##f \lcTieStart #12 #1 #'partial "(" "c" "(c⥎)"16 "⥎"8. \lcTieStop #12 ##f "c"16 \markup \concat { "(" "c" \lower #0.4 \fontsize #-3 "hch" "⥎" \lower #0.4 \fontsize #-3 "z⥎z" ")" }8 \lcTieStart #13 #1 #'single "" "d" "d"16 \lcTieStart #14 #2 #'single "" "c" "c"16 |
  \lcTieStart #15 #3 #'single "" "é" "é"8 \lcTieStop #14 ##f "c"8 \lcTieStart #16 #2 #'single "" "h" "h"8. \lcTieStop #13 ##f "d"16 \grace { \markup { \lower #0.4 \fontsize #-3 "d" }8 } \lcTieStart #17 #1 #'partial "(e" "✕" "(e✕)"8. \lcTieStop #16 ##f "h"16 "c"8. \lcTieStart #18 #2 #'single "" "z" "z"16 |
  "u"8 \lcTieStop #18 ##f "z"8 \lcTieStop #15 ##f "6"16 \lcTieStop #17 ##f "✕"16 "d"16 "é"16 \grace { \markup { \lower #0.4 \fontsize #-3 "é" }8 } \lcTieStart #19 #1 #'partial "(q" "." \lcTieStart #20 #2 #'partial "(q." "4" "(q.4)"8. "d"16 "h"8. \lcTieStart #21 #3 #'single "" "c" "c"16 |
  "a"8 \lcTieStop #21 ##f "c"8 \lcTieStop #19 ##f "h"16 \lcTieStop #20 ##f "4"16 "✕"16 "."16 \grace { \markup { \lower #0.4 \fontsize #-3 "." }8 } \lcTieStart #22 #1 #'partial "(y" "⥔" \lcTieStart #23 #2 #'partial "(y⥔" "é" "(y⥔é)"8. "✕"16 "d"8. "❜"16 |
  \grace { \markup { \lower #0.4 \fontsize #-3 "❜" }8 } "(⥢d)"4 \lcTieStop #22 ##f \lcTieStop #23 ##f "(.h)"8 \lcTieStart #24 #1 #'partial "(y" "é" "(yé)"16 \lcTieStart #25 #2 #'single "" "c" "c"16 "a"8 \lcTieStop #24 ##f \lcTieStart #26 #1 #'single "" "." "."8 "(↼4)"8 \lcTieStop #25 ##f "c"16 "h"16 |
  \grace { \lcTieStop #26 ##t \markup { \lower #0.4 \fontsize #-3 "h" }8 } \lcTieStart #27 #1 #'partial "(" "y" "(yé✕c)"8. "a"16 "u"8. "o"16 "⥔"8. "⥎"16 "⥤"8. \lcTieStart #28 #2 #'single "" "s" "s"16 |
  \lcTieStop #27 ##t "(⥣éd)"8. \lcTieStop #28 ##f "⥎"16 "⥤"8. "s"16 \grace { \markup { \lower #0.4 \fontsize #-3 "z" }8 } "(uéà6)"8 "z"16 "6"16 \grace { \markup { \lower #0.4 \fontsize #-3 "6" }8 } "(4z)"8 "é"16 "⥎"16 |
  \grace { \markup { \lower #0.4 \fontsize #-3 "⥎" }8 } \lcTieStart #29 #1 #'partial "(" "." "(.⥤)"4 \grace { \markup { \lower #0.4 \fontsize #-3 "⥎" }8 } "z"8 "u"8 "q"8. "t"16 "s"8 \lcTieStop #29 ##f \skip 16 \lcTieStart #30 #1 #'single "" "n" "n"16 |
  "(?bc)"8. \lcTieStop #30 ##f "t"16 "s"8. "n"16 \grace { \markup { \lower #0.4 \fontsize #-3 "⥎" }8 } "(obdƒ)"8. \grace { \markup { \lower #0.4 \fontsize #-3 "n" }16 \markup { \lower #0.4 \fontsize #-3 "r" }16 } "⥙"16 \markup \concat { "(" "à" "⥙" \lower #0.4 \fontsize #-3 "r⥙r" ")" }8 "b"16 "n"16 |
  \lcTieStart #31 #1 #'partial "(" "é" \markup \concat { "(" "é" "n" \lower #0.4 \fontsize #-3 "gng" ")" }8. "t"16 "⥎"8 "t"32 "g"32 "n"32 "r"32 \grace { \markup { \lower #0.4 \fontsize #-3 "r" }8 } \lcTieStart #32 #2 #'partial "(n" "⥙" "(n⥙)"8. \lcTieStop #31 ##f "u"16 "o"8. \lcTieStop #32 ##f "(⥔⥙)"16 |
  \lcTieStart #33 #1 #'partial "(" "q" \lcTieStart #34 #2 #'partial "(qz⥤n" "⥙" "(qz⥤n⥙)"4 \lcTieStart #35 #3 #'single "" "." "."8. \lcTieStop #34 ##f "r"16 \lcTieStart #36 #2 #'partial "(z⥤" "r" "(z⥤r)"8 \lcTieStop #35 ##f \skip 16 \lcTieStop #33 ##f "j"16 "u"8. \lcTieStop #36 ##f "(or)"16 |
  \lcTieStart #37 #1 #'partial "(" "y" "(yz⥎gr)"8 \lcTieStart #38 #2 #'single "" "⥔" "⥔"16 "v"16 "⥙"16 "r"16 "n"16 "g"16 "(dc⥎n)"8. "s"16 "⥤"16*2/3 "⥎"16*2/3 "z"16*2/3 "c"16*2/3 "h"16*2/3 \lcTieStart #39 #3 #'single "" "d" "d"16*2/3 |
  \lcTieStop #37 ##t \lcTieStop #38 ##t "(.h⥤)"8 \lcTieStart #40 #1 #'single "" "q" "q"16 \lcTieStop #39 ##f "⥎"16 "z"16 "c"16 "h"16 \lcTieStart #41 #2 #'single "" "d" "d"16 \lcTieStop #40 ##f \lcTieStart #42 #1 #'partial "(é" "c" "(éc)"8. "."32 "⥔"32 "o"16 "u"16 "a"16 "⥢"16 |
  \lcTieStart #43 #3 #'single "" "e" "e"4. \lcTieStop #41 ##f \lcTieStop #42 ##f "h"16*2/3 "d"16*2/3 "h"16*2/3 \markup \concat { "(" "✕" "↹" "c" \lower #0.4 \fontsize #-3 "hch" ")" }4. "d"16*2/3 "h"16*2/3 "↹"16*2/3 |
  \grace { \lcTieStop #43 ##t \markup { \lower #0.4 \fontsize #-3 "↹" }8 } \lcTieStart #44 #1 #'partial "(p" "d" "(pd)"8 "."8 "⥔"8 \lcTieStart #45 #2 #'single "" "é" "é"8 "(u⥔)"2 \lcTieStop #44 ##t \lcTieStop #45 ##t |
}

\score {
  \new PianoStaff <<
    \context Staff = dessus <<
      \global
      \clef soprano
      \new Voice {
        \oneVoice r8 r16 cis'16 d'8.^\mordent e'16 ~ 
        \voiceOne e'8 e'( f'4) ~ f'8. f'16 g'8.^\mordent a'16^\markup { \finger "5-3"} ~
        a'8. a'16( d'8 cis') ~ cis'8. cis'16 d'8.^\mordent e'16 ~
        e'8 e' d'4 ~ d'8. a'16 bes'8.^\mordent c''16 
        \appoggiatura c''8 bes'4^\markup { \finger "3-4"} ~ bes'8. a'16^3 a'4^4( g'8.^\prall) f'16 ~
        f'8 f'^4( e'4^\markup { \finger "3-4"}) ~ e'8. e'16^3 f'8.^\mordent g'16 ~
        g'8 g'^5( fis'4^\markup { \finger "4-5"}) r8 r16 d'16^3 e'8.^\mordent f'16 ~
        f'8 f'^5( e'4^\markup { \finger "4-5"}) r8 r16 c'16 d'8.^\mordent es'16 
        \appoggiatura es'8 d'4 e'8. f'16 ~ f'4. f'16 e' 
        \appoggiatura e'8 f'2 r8 r16 a'16 bes'8.^\mordent c''16 ~
        c''8. a'16 bes'8.^\mordent c''16 \appoggiatura g'8 fis'8[ g'16 fis'] \appoggiatura fis'8 g'8.^\mordent [ a'16] 
        \appoggiatura a'8 bes'4^\mordent \appoggiatura a'8 g'4 r8 r16 b'16 c''8.^\mordent d''16 ~
        d''8. b'16 c''8.^\mordent d''16 \appoggiatura a'8 gis'8. \appoggiatura { d''16[ e'']} f''16 e''8.^\prall d''16 
        cis''8.^\prall b'16( a'8_1 b'32_2 cis''_3 d''_3 e''_4) \appoggiatura e''8 f''4 ~ f''8. f''16 
        f''4 ~ f''8.^5 e''16^4 e''4^5 ~ e''8. e''16 
        e''8. g''16^5[ f''^4( e''^3) d''^3( cis''^2)] d''8.( c''16 bes'32*4/3 a' g' f' e' d') ~  \voiceTwo
        <d' e'>8. r16 s4 \voiceOne f'2^\mordent ~
        f'4. e'32*4/3( d' e' e'4.^\prall d'32*4/3 e' cis')
        \appoggiatura cis'8 d'2^\markup { \finger "3-5"} ~ d' 
      }
       \new Voice {
         \voiceTwo s2 
         s4 f'8 d' ~ <d' a>8. r16 r4
         s1
         s4 d'8 a ~ a8. s16 s4 \change Staff = basse \voiceOne
         f'8\rest f'16\rest d' e'8.^\mordent f'16 ~ f'8. f'16 e'8^\prall d'^\markup { \finger "3-4"} ~
         d'4 ~ d'8. \change Staff = dessus \voiceTwo d'16 \grace { d'8 } c'2 ~
         c'4 ~ c'16 c' d' a \appoggiatura { a8 } bes2 ~
         bes4 ~ bes16 bes c' g \appoggiatura { g8 } a2 ~
         a4 g8 a ~ a g ~ <g bes>4
         <a c'>2 s2
         d'8. r16 r4 s2
         s1
         f'8. r16 r4 s2 
         s2 d''2
         <g' bes' d''>4. r8 <g' bes'>2
         <g' a' cis''>8. s16 s4 <d' f' a'>8. s16 s4 \voiceOne
         bes'8. a'16 g' f' e' d' ~ \voiceTwo d'2 ~
         d'4. s8 cis'4. r8
         r8 g8 f a ~ <a f>2
       }
    >>
    \new Lyrics { \parolesAuto }
    \context Staff = basse <<
      \global
      \clef bass
      \new Voice {
        r2 \voiceOne
        d1^\mordent
        c'4\rest c'8\rest c'16\rest g64*4/3 a bes <a g>2 ~
        a4 c'4\rest c'4\rest a4
        g1_5 \voiceTwo
        a2_4 ~ a^1 ~ \voiceOne
        a4 g4\rest g2 ~
        g4 g4\rest f2 ~
        f4 g4\rest c^\mordent c,
        r8 r16 c^2 d8.^1 e16^2 f2^\mordent
        a <a c'>4( bes8^\mordent) a
        g2 ~ g
        b <b d'>4( c'8^\mordent) b \oneVoice
        a2 ~ a8. d16_3 e8.^\mordent_2 f16_1 \voiceOne
        r4 g^\mordent ~ g8 b8\rest b4\rest
        b8\rest f^\mordent ~ f4 ~ f2
        g^\markup { \finger "2-1"} a8.^\markup { \finger "2-1"} g16*1/2 f e32*2/1 d c bes,
        a,2^\markup { \finger "4-1"} ~ <a, a,,>
        r2 d_\mordent
      }
      \new Voice {
        s2 \voiceTwo
        r2 d,
        e2_\markup { \finger "3-5"} ~ e
        f \appoggiatura { g8 } fis2
        s1
        s2 a, 
        d g,
        c f,
        bes,4. f,8 c2
        f,2_\markup { \finger "3-5" } ~ f,
        fis2 d
        g4. d8 g,2
        gis2 e
        s1
        g,2 ~ g,8. cis16 d8._\mordent e16
        f,2 ~ f,
        r8 g, ~ g,4 s2
        a, a,,
        d,1_\markup { \finger "4-5" }
      }
    >>
  >>
  \header {
    piece = "Second prélude"
    titre = "Second prélude"
    breakbefore = ##t
  }
  \layout { indent = 1.0\cm }
  \midi { \tempo 4 = 80 }
}