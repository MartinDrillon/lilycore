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
  "⥎"16 "t"16 "g"16 "n"16 "⥎"16 "c"16 "⥎"16 "d"16 "(u⥙)"16 "(⥔r)"16 "(.n)"16 |
  \markup \concat { "(" "é" "n" \lower #0.4 \fontsize #-3 "gng" ")" }16 "o"16 "(j⥎)"16 "o"16 "e"16 "r"16 "(él)"16 "g"16 "(bn)"16 "v"16 "(d⥙)"16 "v"16 \markup \concat { "(" "d" \lower #0.4 \fontsize #-3 "↹d↹" "r" ")" }16 "l"16 "(év)"16 "l"16 |
  \markup \concat { "(" "d" "v" \lower #0.4 \fontsize #-3 "⥙v⥙" ")" }16 "é"16 "(⥔n)"16 "é"16 "u"16 "⥎"16 "(d⥤)"16 "⥎"16 "(hz)"16 "⥤"16 "(dc)"16 "⥤"16 "(àh)"16 "n"16 "(as)"16 "⥤"16 |
  \markup \concat { "(" "⥔" "t" \lower #0.4 \fontsize #-3 "⥎t⥎" ")" }16 "."16 "(éc)"16 "."16 "⥔"16 "(ég)"16 "(on)"16 "(ér)"16 "(u⥙)"16 "r"16 "(on)"16 "⥙"16 "(⥔t)"16 "⥙"16 "(u⥎)"16 "⥙"16 |
  \markup \concat { "(" "o" "⥎" \lower #0.4 \fontsize #-3 "ƒ⥎ƒ" ")" }16 "(⥔t)"16 "(os)"16 "(un)"16 "(jr)"16 "o"16 "(éz)"16 "j"16 \markup \concat { "(" "u" "z" \lower #0.4 \fontsize #-3 "6z6" ")" }16 "(o⥎)"16 "(ut)"16 "(as)"16 "(in)"16 "a"16 "(ic)"16 "e"16 |
  \markup \concat { "(" "e" \lower #0.4 \fontsize #-3 "wew" "h" ")" }16 "s"16 "(ot)"16 "n"16 "(es)"16 "t"16 "(i⥎)"16 "ƒ"16 "(a⥎)"16 "r"16 "(ul)"16 "s"16 "(ot)"16 "l"16 "(èn)"16 "k"16 |
  \lcTieStart #1 #1 #'partial "(" "i" \markup \concat { "(" "i" \lower #0.4 \fontsize #-3 "eie" "l" ")" }16 "r"16 "g"16 "r"16 "(✕⥎)"16 \lcTieStop #1 ##f "l"16 "v"16 "l"16 \markup \concat { "v" \lower #0.4 \fontsize #-3 "⥥v⥥" }16 "d"16 "(àn)"16 "d"16 \markup \concat { "(" "à" \lower #0.4 \fontsize #-3 "bàb" "v" ")" }16 "n"16 "(.t)"16 "⥙"16 |
  \markup \concat { "(" "à" "⥙" \lower #0.4 \fontsize #-3 "r⥙r" ")" }16 "."16 "(os)"16 "4"16 "é"16 "x"16 "(ov)"16 "ç"16 "(⥔l)"16 "r"16 "(e⥙)"16 "⥎"16 "(⥢z)"16 "⥙"16 "(a⥤)"16 "r"16 |
  \markup \concat { "(" "." \lower #0.4 \fontsize #-3 "⥔.⥔" "⥙" ")" }16 "r"16 "⥙"16 "v"16 "(⥣l)"16 "é"16 "(d⥎)"16 "u"16 "(.⥤)"16 "(én)"16 "(.⥤)"16 "(⥣n)"16 "(ov)"16 "(.z)"16 "(àv)"16 "(az)"16 |
  "(⥔⥎)"16 "(.s)"16 "(⥔⥎)"16 "(os)"16 "(u⥙)"16 "⥔"16 "(4c)"16 "⥢"16 "(oz)"16 "(⥔t)"16 "(oz)"16 "(ut)"16 "(jr)"16 "(oh)"16 "(ér)"16 "(eh)"16 |
  "(uc)"16 "⥎"16 "(ac)"16 "⥎"16 "(⥢n)"16 "⥙"16 "(qr)"16 "n"16 \markup \concat { "(" "e" "n" \lower #0.4 \fontsize #-3 "gng" ")" }16 "é"16 "."16 "(én)"16 \markup \concat { "(" "⥔" "r" \lower #0.4 \fontsize #-3 "nrn" ")" }16 "é"16 "⥔"16 "(ég)"32 "n"32 |
  "(jr)"16 "o"16 "(é⥎)"16 "o"16 "a"16 "r"16 "(é⥥)"16 "n"16 \markup \concat { "(" "⥢" "l" \lower #0.4 \fontsize #-3 "vlv" ")" }16 "u"16 "."16 "(il)"16 \markup \concat { "(" "e" "m" \lower #0.4 \fontsize #-3 "lml" ")" }16 "."16 "⥣"16 "(uv)"32 "l"32 |
  "(qç)"16 "u"16 "."16 "(⥔l)"16 "(ov)"16 "(u⥙)"16 "(jr)"16 "(in)"16 \markup \concat { "(" "e" "n" \lower #0.4 \fontsize #-3 "gng" ")" }16 "⥎"16 "(yn)"16 "c"16 "(qh)"16 "n"16 "(ez)"16 "g"16 |
  \lcTieStart #2 #1 #'partial "(" "o" \markup \concat { "(" "o" \lower #0.4 \fontsize #-3 "uou" "n" ")" }16 "⥎"16 "c"16 "⥎"16 "(pd)"16 \lcTieStop #2 ##t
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