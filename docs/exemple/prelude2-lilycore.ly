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
  \lcBiBande \lcFaMax #1 "⏚"8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "o" }8. \lcBarStart #1 #"sol" #0 "è" "è" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }16 |
  \lcBarStart #2 #"fa" #1 "a" "a" \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }8 \lcBarStop #1 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }8 \lcBarStart #3 #"sol" #2 "j" "j" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "j" }8 \lcBarStart #4 #"sol" #1 "o" "o" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "o" }8 \lcBarStart #5 #"fa" #0 "↹" "↹" \lcFaMax #1 \markup \overlay { "↹" \lcBand #"sol" #0 "u" }16 \lcBarStop #3 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "⏚" }8 \lcBarStop #4 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }8. \lcBarStart #6 #"sol" #0 "⥢" "⥢" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 |
  \lcBarStop #2 ##f \lcBarStop #5 ##f \lcBarStart #7 #"fa" #0 "⥘" "⥘" \lcFaMax #1 "⥘"8. \lcBarStop #6 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "o" }8 \lcBarStart #8 #"sol" #0 "q" "q" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }32*2/3 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }32*2/3 \lcFaMax #2 \markup \overlay { \raise #3.2 "⥒" }32*2/3 \lcBarStart #9 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #10 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #3 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8. \lcBarStop #8 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "o" }8. \lcBarStart #11 #"sol" #0 "è" "è" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }16 |
  \lcBarStop #7 ##f \lcBarStop #9 ##f \lcBarStart #12 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8 \lcBarStop #11 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }8 \lcBarStop #10 ##f \lcBarStart #13 #"sol" #1 "o" "o" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "o" }8 \lcBarStart #14 #"sol" #0 "u" "u" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "u" }8 \grace { \skip 8 } \lcBarStop #12 ##f \lcBarStart #15 #"fa" #0 "✕" "✕" \lcFaMax #1 "✕"16 \lcBarStop #13 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "⏚" }8 \lcBarStop #14 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 \lcBarStart #16 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "d" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 |
  \grace { \lcBarStop #15 ##t \lcBarStop #16 ##t \skip 8 } \lcBarStart #17 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #18 #"sol" #0 "d" "d" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "d" }8. \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }8. \lcBarStop #18 ##f \lcBarStart #19 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "⥢" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } }16 \lcBarStart #20 #"sol" #0 "⥢" "⥢" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }8. \lcBarStop #19 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } }16 \lcBarStop #20 ##f \lcBarStart #21 #"sol" #0 \markup \concat { "⥢" \lower #0.4 \fontsize #-3 "?⥢?" } "⥢" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \concat { "⥢" \lower #0.4 \fontsize #-3 "?⥢?" } \raise #3.2 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "j" \super "n" } \lower #0.4 \fontsize #-3 "èjè" } }8 \lcBarStart #22 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcFaMax #3 \markup \overlay { \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcBarStop #21 ##f \lcBarStart #23 #"sol" #0 "j" "j" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16 |
  \lcBarStop #17 ##f \lcBarStart #24 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8 \lcBarStop #23 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }8 \lcBarStart #25 #"sol" #1 "è" "è" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "è" }8. \lcBarStop #22 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "o" }16 \grace { \skip 8 } \lcBarStart #26 #"fa" #0 "é" "é" \lcBarStart #27 #"sol" #0 "à" "à" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 "à" }8. \lcBarStop #25 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "è" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "j" }8. \lcBarStart #28 #"sol" #1 "?" "?" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "?" }16 |
  \lcBarStop #26 ##f \lcBarStart #29 #"fa" #0 "a" "a" \lcFaMax #1 "a"8 \lcBarStop #28 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "?" }8 \lcBarStop #24 ##f \lcBarStart #30 #"sol" #1 "m" "m" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "m" }16 \lcBarStop #27 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "à" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "o" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "u" }16 \grace { \skip 8 } \lcBarStop #29 ##f \lcBarStop #30 ##f \lcBarStart #31 #"fa" #0 "b" "b" \lcBarStart #32 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #33 #"sol" #0 "⥒" "⥒" \lcFaMax #2 \markup \overlay { "b" \lcBand #"sol" #0 "⥒" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "o" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "è" }8. \lcBarStart #34 #"sol" #1 "j" "j" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "j" }16 |
  \lcBarStop #31 ##f \lcBarStart #35 #"fa" #0 "p" "p" \lcFaMax #1 "p"8 \lcBarStop #34 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "j" }8 \lcBarStop #32 ##f \lcBarStart #36 #"sol" #1 "è" "è" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "è" }16 \lcBarStop #33 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥒" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "à" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "e" }16 \grace { \skip 8 } \lcBarStop #35 ##f \lcBarStop #36 ##f \lcBarStart #37 #"fa" #0 "⥣" "⥣" \lcBarStart #38 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #39 #"sol" #0 "u" "u" \lcFaMax #2 \markup \overlay { "⥣" \lcBand #"sol" #0 "u" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "à" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "o" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "✕" }16 |
  \grace { \lcBarStop #37 ##t \skip 8 } \lcBarStart #40 #"fa" #0 "ê" "ê" \lcFaMax #1 \markup \overlay { "ê" \lcBand #"sol" #1 "o" }4 \lcBarStop #38 ##f \lcBarStop #39 ##f \lcBarStart #41 #"sol" #1 "è" "è" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "e" \lcBand #"sol" #1 "è" }8 \lcBarStop #40 ##f \lcBarStart #42 #"fa" #0 "⥣" "⥣" \lcBarStart #43 #"sol" #0 "u" "u" \lcFaMax #1 \markup \overlay { "⥣" \lcBand #"sol" #0 "u" }16 \lcBarStop #41 ##f \lcBarStart #44 #"sol" #2 "j" "j" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "j" }16 \lcBarStop #42 ##f \lcBarStart #45 #"fa" #1 "p" "p" \lcFaMax #2 \markup \overlay { \raise #3.2 "p" }8 \lcBarStop #43 ##f \lcBarStart #46 #"sol" #0 "e" "e" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "e" }8 \lcBarStart #47 #"fa" #0 "✕" "✕" \lcBarStart #48 #"sol" #1 "⥒" "⥒" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #1 "⥒" }8 \lcBarStop #44 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "j" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #2 "è" }16 |
  \grace { \lcBarStop #45 ##t \lcBarStop #46 ##t \lcBarStop #47 ##t \lcBarStop #48 ##t \skip 8 } \lcBarStart #49 #"fa" #0 "⥣" "⥣" \lcBarStart #50 #"sol" #0 "u" "u" \lcBarStart #51 #"sol" #1 "à" "à" \lcBarStart #52 #"sol" #2 "j" "j" \lcFaMax #1 \markup \overlay { "⥣" \lcBand #"sol" #0 "u" \lcBand #"sol" #1 "à" \lcBand #"sol" #2 "j" }8. \lcFaMax #2 \markup \overlay { \raise #3.2 "p" }16 \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }8. \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }16 \lcBarStop #50 ##f \lcBarStop #51 ##f \lcBarStop #52 ##f \lcBarStart #53 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "d" }8. \lcBarStart #54 #"sol" #1 "t" "t" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "t" }16 |
  \lcBarStop #49 ##f \lcBarStop #53 ##f \lcBarStart #55 #"fa" #0 "✕" "✕" \lcBarStart #56 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { "✕" \lcBand #"sol" #0 "o" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }8. \lcBarStop #54 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "d" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 \grace { \skip 8 } \lcBarStop #55 ##f \lcBarStop #56 ##f \lcBarStart #57 #"fa" #0 "a" "a" \lcBarStart #58 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #59 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } \lcFaMax #3 \markup \overlay { "a" \lcBand #"sol" #0 "m" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "m" }16 \grace { \skip 8 } \lcBarStop #58 ##f \lcBarStop #59 ##f \lcBarStart #60 #"sol" #0 "?" "?" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "?" \raise #3.2 "⥒" }8 \lcBarStart #61 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #60 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 |
  \grace { \lcBarStop #57 ##t \lcBarStop #61 ##t \skip 8 } \lcBarStart #62 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "d" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }4 \grace { \skip 8 } \lcBarStart #63 #"sol" #0 "?" "?" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }8 \lcFaMax #1 "a"8 \lcBarStop #63 ##f \lcBarStart #64 #"fa" #0 "b" "b" \lcFaMax #1 "b"8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }8 \lcBarStop #62 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "⏚" }16 \lcBarStart #65 #"sol" #1 "r" "r" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }16 |
  \lcBarStop #64 ##f \lcBarStart #66 #"fa" #0 "y" "y" \lcBarStart #67 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { "y" \lcBand #"sol" #0 "j" \raise #3.2 "." }8. \lcBarStop #65 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \grace { \skip 8 } \lcBarStop #66 ##f \lcBarStop #67 ##f \lcBarStart #68 #"fa" #0 "⥘" "⥘" \lcBarStart #69 #"fa" #1 "." "." \lcBarStart #70 #"fa" #2 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcFaMax #3 \markup \overlay { "⥘" \lcBand #"sol" #0 "⥥" \raise #3.2 "." \raise #6.4 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }8. \grace { \skip 8 } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcBarStop #69 ##f \lcBarStop #70 ##f \lcBarStart #71 #"sol" #0 \markup \concat { "z" \lower #0.4 \fontsize #-3 "lzl" } "z" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \concat { "z" \lower #0.4 \fontsize #-3 "lzl" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }8 \lcBarStart #72 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \raise #3.2 "." }16 \lcBarStop #71 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 |
  \lcBarStop #68 ##f \lcBarStop #72 ##f \lcBarStart #73 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #0 \concat { "r" \lower #0.4 \fontsize #-3 "xrx" } }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }32 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }32 \grace { \skip 8 } \lcBarStart #74 #"sol" #0 "r" "r" \lcBarStart #75 #"sol" #1 "z" "z" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" \lcBand #"sol" #1 "z" }8. \lcBarStop #73 ##f \lcFaMax #1 "a"16 \lcFaMax #1 "⥘"8. \lcBarStop #75 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #1 "z" }16 |
  \lcBarStop #74 ##f \lcBarStart #76 #"fa" #0 "b" "b" \lcBarStart #77 #"sol" #0 "?" "?" \lcBarStart #78 #"sol" #1 "d" "d" \lcBarStart #79 #"sol" #2 "r" "r" \lcBarStart #80 #"sol" #3 "z" "z" \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 "?" \lcBand #"sol" #1 "d" \lcBand #"sol" #2 "r" \lcBand #"sol" #3 "z" }4 \lcBarStart #81 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }8 \lcBarStop #77 ##f \lcBarStop #78 ##f \lcBarStop #79 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "⏚" }16 \lcBarStop #80 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 \lcBarStart #82 #"sol" #0 "?" "?" \lcBarStart #83 #"sol" #1 "d" "d" \lcBarStart #84 #"sol" #2 "l" "l" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" \lcBand #"sol" #1 "d" \lcBand #"sol" #2 "l" }8 \lcBarStop #81 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "⏚" }16 \lcBarStop #76 ##f \lcFaMax #1 "✕"16 \lcFaMax #1 "a"8. \lcBarStop #84 ##f \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #2 "l" }16 |
  \lcBarStop #82 ##f \lcBarStop #83 ##f \lcBarStart #85 #"fa" #0 "⥣" "⥣" \lcBarStart #86 #"sol" #0 "?" "?" \lcBarStart #87 #"sol" #1 "⥢" "⥢" \lcBarStart #88 #"sol" #2 "x" "x" \lcBarStart #89 #"sol" #3 "l" "l" \lcFaMax #1 \markup \overlay { "⥣" \lcBand #"sol" #0 "?" \lcBand #"sol" #1 "⥢" \lcBand #"sol" #2 "x" \lcBand #"sol" #3 "l" }8 \lcBarStart #90 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStop #88 ##f \lcBarStop #89 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "c" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "o" \lcBand #"sol" #1 "j" \lcBand #"sol" #2 "⥢" \lcBand #"sol" #3 "r" }8. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "d" }16*2/3 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16*2/3 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16*2/3 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16*2/3 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }16*2/3 \lcBarStart #91 #"sol" #0 "o" "o" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "o" }16*2/3 |
  \lcBarStop #85 ##f \lcBarStop #90 ##f \lcBarStart #92 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #93 #"sol" #1 "è" "è" \lcBarStart #94 #"sol" #2 "d" "d" \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "è" \lcBand #"sol" #2 "d" }8 \lcBarStart #95 #"fa" #0 "b" "b" \lcFaMax #1 "b"16 \lcBarStop #91 ##f \lcBarStop #93 ##f \lcBarStop #94 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }16 \lcBarStart #96 #"sol" #0 "o" "o" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "o" }16 \lcBarStop #92 ##f \lcBarStop #95 ##f \lcBarStart #97 #"sol" #1 "j" "j" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "j" }8. \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }32 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }32 \lcFaMax #1 "⥘"16 \lcFaMax #1 "a"16 \lcFaMax #1 "p"16 \lcFaMax #1 "ê"16 |
  \lcBarStart #98 #"fa" #1 "é" "é" \lcFaMax #2 \markup \overlay { \raise #3.2 "é" }4. \lcBarStop #96 ##f \lcBarStop #97 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }16*2/3 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "o" }16*2/3 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }16*2/3 \lcBarStart #99 #"fa" #0 "✕" "✕" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 "q" \lcBand #"sol" #1 \concat { "j" \lower #0.4 \fontsize #-3 "èjè" } }4. \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "o" }16*2/3 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }16*2/3 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "q" }16*2/3 |
  \grace { \lcBarStop #98 ##t \lcBarStop #99 ##t \skip 8 } \lcBarStart #100 #"fa" #0 "↹" "↹" \lcBarStart #101 #"sol" #2 "o" "o" \lcFaMax #1 \markup \overlay { "↹" \lcBand #"sol" #2 "o" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "e" }8 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "i" }8 \lcBarStart #102 #"sol" #1 "u" "u" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "u" }8 \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "i" \raise #3.2 "a" }2 \lcBarStop #100 ##f \lcBarStop #101 ##f \lcBarStop #102 ##f |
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