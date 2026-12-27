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
  \lcBiBande \lcBarStart #1 #"fa" #1 "⥘" "⥘" \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcBarStart #2 #"fa" #0 "✕" "✕" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 "j" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcBarStop #1 ##f \lcBarStart #3 #"fa" #1 "⥘" "⥘" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "è" \raise #3.2 "⥘" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcBarStop #2 ##f \lcBarStop #3 ##f \lcBarStart #4 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \concat { "è" \lower #0.4 \fontsize #-3 "✕è✕" } \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16 \lcBarStart #5 #"fa" #0 "⥣" "⥣" \lcFaMax #1 \markup \overlay { "⥣" \lcBand #"sol" #0 "è" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16 \lcBarStop #4 ##f \lcBarStart #6 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "✕" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16 |
  \lcBarStop #5 ##f \lcBarStop #6 ##f \lcBarStart #7 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStart #8 #"fa" #0 "b" "b" \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStop #7 ##f \lcBarStart #9 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "è" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStop #8 ##f \lcBarStop #9 ##f \lcBarStart #10 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #0 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStop #10 ##f \lcBarStart #11 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "⥢" \raise #3.2 "." }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcBarStart #12 #"fa" #0 "❟" "❟" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16 |
  \lcBarStop #11 ##f \lcBarStop #12 ##f \lcBarStart #13 #"sol" #0 "?" "?" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "?" }16 \lcFaMax #1 "è"16 \lcBarStop #13 ##f \lcFaMax #1 "o"16 \lcFaMax #1 "è"16 \lcBarStart #14 #"sol" #0 "v" "v" \lcBarStart #15 #"sol" #1 "c" "c" \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #0 "v" \lcBand #"sol" #1 "c" }16 \lcFaMax #1 "o"16 \lcBarStop #14 ##f \lcBarStop #15 ##f \lcBarStart #16 #"sol" #0 "v" "v" \lcBarStart #17 #"sol" #1 "c" "c" \lcFaMax #1 \markup \overlay { \concat { "o" \lower #0.4 \fontsize #-3 "qoq" } \lcBand #"sol" #0 "v" \lcBand #"sol" #1 "c" }16 \lcFaMax #1 "j"16 \lcBarStop #16 ##f \lcBarStop #17 ##f \lcFaMax #1 "è"16 \lcFaMax #1 "j"16 \lcBarStart #18 #"sol" #0 "⥢" "⥢" \lcBarStart #19 #"sol" #1 "z" "z" \lcFaMax #1 \markup \overlay { "q" \lcBand #"sol" #0 "⥢" \lcBand #"sol" #1 "z" }16 \lcFaMax #1 "è"16 |
  \lcBarStop #18 ##f \lcBarStop #19 ##f \lcBarStart #20 #"sol" #0 "⥢" "⥢" \lcBarStart #21 #"sol" #1 "z" "z" \lcFaMax #1 \markup \overlay { \concat { "è" \lower #0.4 \fontsize #-3 "✕è✕" } \lcBand #"sol" #0 "⥢" \lcBand #"sol" #1 "z" }16 \lcFaMax #1 "."16 \lcBarStop #20 ##f \lcBarStop #21 ##f \lcFaMax #1 "q"16 \lcFaMax #1 "✕"16 \lcBarStart #22 #"fa" #0 "è" "è" \lcFaMax #1 "è"16 \lcBarStart #23 #"sol" #0 "?" "?" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcBarStop #22 ##f \lcBarStart #24 #"fa" #0 "o" "o" \lcBarStart #25 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { "o" \lcBand #"sol" #1 "v" }16 \lcBarStop #23 ##f \lcBarStart #26 #"sol" #0 "j" "j" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16 \lcBarStop #24 ##f \lcBarStart #27 #"fa" #0 \markup \concat { "o" \lower #0.4 \fontsize #-3 "qoq" } "o" \lcFaMax #1 \markup \overlay { \concat { "o" \lower #0.4 \fontsize #-3 "qoq" } }8 \lcBarStop #25 ##f \lcBarStop #26 ##f \lcBarStart #28 #"sol" #0 "è" "è" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" \lcBand #"sol" #1 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "⥢" }16 |
  \lcBarStop #27 ##f \lcBarStop #28 ##f \lcBarStart #29 #"fa" #0 "." "." \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #0 "✕" \lcBand #"sol" #1 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #29 ##f \lcBarStart #30 #"fa" #0 "❟" "❟" \lcBarStart #31 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { "❟" \lcBand #"sol" #0 "j" \raise #3.2 "." }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 \lcBarStop #30 ##f \lcBarStop #31 ##f \lcBarStart #32 #"sol" #0 \markup \concat { "⥢" \lower #0.4 \fontsize #-3 "⥥⥢⥥" } "⥢" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \concat { "⥢" \lower #0.4 \fontsize #-3 "⥥⥢⥥" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }16 \lcBarStart #33 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #1 "v" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }16 |
  \lcBarStop #32 ##f \lcBarStop #33 ##f \lcBarStart #34 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "⥢" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 \lcBarStart #35 #"fa" #0 "é" "é" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 "è" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcBarStop #34 ##f \lcBarStop #35 ##f \lcBarStart #36 #"sol" #0 \markup \concat { "?" \lower #0.4 \fontsize #-3 "j?j" } "?" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \concat { "?" \lower #0.4 \fontsize #-3 "j?j" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "à" \super "f" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcBarStart #37 #"sol" #1 "⥢" "⥢" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #1 "⥢" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 |
  \lcBarStop #36 ##f \lcBarStop #37 ##f \lcBarStart #38 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "?" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "c" }16 \lcBarStart #39 #"fa" #0 "❟" "❟" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 "z" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "c" }16 \lcBarStop #39 ##f \lcBarStart #40 #"fa" #0 "b" "b" \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 "r" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥕" }16 \lcBarStop #40 ##f \lcBarStart #41 #"fa" #0 "p" "p" \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #38 ##f \lcBarStop #41 ##f \lcBarStart #42 #"fa" #0 "a" "a" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStop #42 ##f \lcBarStart #43 #"fa" #0 "⥘" "⥘" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 |
  \lcBarStop #43 ##f \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 \concat { "?" \lower #0.4 \fontsize #-3 "j?j" } }16 \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "è" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 "o" }16 \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 "à" }16 \lcBarStart #44 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #45 #"sol" #0 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "." \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStart #46 #"sol" #1 "o" "o" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "o" }16 \lcBarStart #47 #"fa" #0 "p" "p" \lcBarStart #48 #"sol" #2 "?" "?" \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #2 "?" }16 \lcBarStop #45 ##f \lcBarStart #49 #"sol" #0 "." "." \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }16 \lcBarStop #44 ##f \lcBarStop #47 ##f \lcBarStart #50 #"fa" #1 "a" "a" \lcFaMax #2 \markup \overlay { \raise #3.2 "a" }16 \lcBarStop #49 ##f \lcBarStart #51 #"sol" #0 "." "." \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "." }16 \lcBarStop #46 ##f \lcBarStop #48 ##f \lcBarStart #52 #"fa" #0 "↹" "↹" \lcFaMax #1 \markup \overlay { "↹" \lcBand #"sol" #1 "?" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "j" }16 |
  \lcBarStop #50 ##f \lcBarStop #51 ##f \lcBarStop #52 ##f \lcBarStart #53 #"fa" #0 "b" "b" \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 "." \lcBand #"sol" #1 "?" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #53 ##f \lcBarStart #54 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStart #55 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "v" \raise #3.2 "." }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #54 ##f \lcBarStop #55 ##f \lcBarStart #56 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStart #57 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "x" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #57 ##f \lcBarStart #58 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "⥢" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 |
  \lcBarStop #56 ##f \lcBarStop #58 ##f \lcBarStart #59 #"fa" #0 "⥘" "⥘" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "?" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #59 ##f \lcBarStart #60 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } \lcBand #"sol" #0 "x" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 \lcBarStop #60 ##f \lcBarStart #61 #"fa" #0 "q" "q" \lcFaMax #1 \markup \overlay { "q" \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcBarStop #61 ##f \lcBarStart #62 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBarStart #63 #"sol" #0 "j" "j" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } \lcBand #"sol" #0 "j" }16 \lcBarStart #64 #"sol" #1 "r" "r" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "r" }16 \lcBarStop #62 ##f \lcBarStart #65 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #63 ##f \lcBarStart #66 #"sol" #0 "è" "è" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }16 \lcBarStop #64 ##f \lcBarStart #67 #"fa" #0 "é" "é" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #1 "r" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "x" }16 |
  \lcBarStop #65 ##f \lcBarStop #66 ##f \lcBarStop #67 ##f \lcBarStart #68 #"sol" #0 "j" "j" \lcBarStart #69 #"sol" #1 "r" "r" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 "j" \lcBand #"sol" #1 "r" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcBarStop #68 ##f \lcBarStop #69 ##f \lcFaMax #1 "q"16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcBarStart #70 #"sol" #0 "⥢" "⥢" \lcBarStart #71 #"sol" #1 "z" "z" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 "⥢" \lcBand #"sol" #1 "z" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "o" \super "h" } }16 \lcBarStop #70 ##f \lcBarStop #71 ##f \lcBarStart #72 #"sol" #0 "⥥" "⥥" \lcBarStart #73 #"sol" #1 "z" "z" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "⥥" \lcBand #"sol" #1 "z" }16 \lcFaMax #1 "q"16 \lcBarStop #72 ##f \lcBarStop #73 ##f \lcFaMax #1 "."16 \lcFaMax #1 "q"16 \lcBarStart #74 #"sol" #0 "⥥" "⥥" \lcBarStart #75 #"sol" #1 "l" "l" \lcFaMax #1 \markup \overlay { "y" \lcBand #"sol" #0 "⥥" \lcBand #"sol" #1 "l" }16 \lcFaMax #1 "."16 |
  \lcBarStop #74 ##f \lcBarStop #75 ##f \lcBarStart #76 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBarStart #77 #"fa" #1 "⥒" "⥒" \lcFaMax #2 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 "j" \raise #3.2 "⥒" \lcBand #"sol" #1 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStart #78 #"fa" #2 "q" "q" \lcFaMax #3 \markup \overlay { \lcBand #"sol" #0 "x" \raise #6.4 "q" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 \lcBarStop #76 ##f \lcBarStop #77 ##f \lcBarStop #78 ##f \lcBarStart #79 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \concat { "l" \lower #0.4 \fontsize #-3 "rlr" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 \lcBarStop #79 ##f \lcBarStart #80 #"fa" #0 "." "." \lcBarStart #81 #"sol" #1 "r" "r" \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #1 "r" }16 \lcBarStart #82 #"sol" #0 "j" "j" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16 \lcBarStop #80 ##f \lcBarStop #81 ##f \lcBarStart #83 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #84 #"sol" #1 "x" "x" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "x" }16 \lcBarStop #82 ##f \lcBarStart #85 #"sol" #0 "j" "j" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "j" }16 \lcBarStop #83 ##f \lcBarStop #84 ##f \lcBarStart #86 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBarStart #87 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #1 "v" }16 \lcBarStop #85 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "è" }16 |
  \lcBarStop #86 ##f \lcBarStop #87 ##f \lcBarStart #88 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 "j" \lcBand #"sol" #1 "d" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcBarStop #88 ##f \lcBarStart #89 #"fa" #0 "o" "o" \lcFaMax #1 \markup \overlay { "o" \lcBand #"sol" #0 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcBarStop #89 ##f \lcBarStart #90 #"fa" #0 "." "." \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcBarStop #90 ##f \lcBarStart #91 #"fa" #0 "⥘" "⥘" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "✕" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 \lcBarStop #91 ##f \lcBarStart #92 #"fa" #0 "è" "è" \lcFaMax #1 \markup \overlay { "è" \lcBand #"sol" #0 "z" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 \lcBarStop #92 ##f \lcBarStart #93 #"fa" #0 "q" "q" \lcFaMax #1 \markup \overlay { "q" \lcBand #"sol" #0 "x" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 |
  \lcBarStop #93 ##f \lcBarStart #94 #"fa" #0 "i" "i" \lcFaMax #1 \markup \overlay { "i" \lcBand #"sol" #0 "❜" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcBarStop #94 ##f \lcBarStart #95 #"fa" #0 "j" "j" \lcFaMax #1 \markup \overlay { "j" \lcBand #"sol" #0 "✕" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "❜" }16 \lcBarStop #95 ##f \lcBarStart #96 #"fa" #0 "o" "o" \lcFaMax #1 \markup \overlay { "o" \lcBand #"sol" #0 "✕" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcBarStop #96 ##f \lcBarStart #97 #"fa" #0 "è" "è" \lcFaMax #1 \markup \overlay { "è" \lcBand #"sol" #0 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #97 ##f \lcBarStart #98 #"fa" #1 "j" "j" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "r" \raise #3.2 "j" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 \lcBarStart #99 #"fa" #0 "i" "i" \lcFaMax #1 \markup \overlay { "i" \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "d" }16 |
  \grace { \lcBarStop #98 ##t \lcBarStop #99 ##t \skip 8 } \lcBarStart #100 #"sol" #0 "v" "v" \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #0 "v" }16 \lcFaMax #1 "."16 \lcBarStop #100 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #1 "."16 \lcBarStart #101 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBarStart #102 #"sol" #1 "r" "r" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcBand #"sol" #1 "r" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #101 ##f \lcBarStop #102 ##f \lcBarStart #103 #"fa" #0 "y" "y" \lcFaMax #1 \markup \overlay { "y" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 "r" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStop #103 ##f \lcBarStart #104 #"fa" #1 "⥘" "⥘" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "⥥" \raise #3.2 "⥘" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStart #105 #"fa" #0 "✕" "✕" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 |
  \lcBarStop #104 ##f \lcBarStop #105 ##f \lcBarStart #106 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #107 #"sol" #1 "t" "t" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 "t" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #106 ##f \lcBarStop #107 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStart #108 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBarStart #109 #"sol" #1 "t" "t" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcBand #"sol" #1 "t" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #108 ##f \lcBarStop #109 ##f \lcBarStart #110 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } \lcBand #"sol" #1 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #110 ##f \lcBarStart #111 #"fa" #1 "a" "a" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 "a" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStart #112 #"fa" #0 "↹" "↹" \lcFaMax #1 \markup \overlay { "↹" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "h" \super "o" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 |
  \lcBarStop #111 ##f \lcBarStop #112 ##f \lcBarStart #113 #"sol" #0 \markup \concat { "t" \lower #0.4 \fontsize #-3 "vtv" } "t" \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 \concat { "t" \lower #0.4 \fontsize #-3 "vtv" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #113 ##f \lcBarStart #114 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #114 ##f \lcBarStart #115 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 \lcFaMax #1 "⥘"16 \lcBarStop #115 ##f \lcBarStart #116 #"sol" #0 "x" "x" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 "x" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #116 ##f \lcBarStart #117 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #117 ##f \lcBarStart #118 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 |
  \lcBarStop #118 ##f \lcBarStart #119 #"sol" #0 "✕" "✕" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 "✕" }16 \lcFaMax #1 "."16 \lcBarStop #119 ##f \lcBarStart #120 #"sol" #0 "v" "v" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "v" }16 \lcFaMax #1 "."16 \lcBarStop #120 ##f \lcBarStart #121 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #121 ##f \lcBarStart #122 #"fa" #0 "p" "p" \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 \lcBarStop #122 ##f \lcBarStart #123 #"fa" #0 "⥘" "⥘" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "c" }16 \lcBarStart #124 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "z" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 |
  \lcBarStop #123 ##f \lcBarStop #124 ##f \lcBarStart #125 #"fa" #0 "❟" "❟" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 \concat { "l" \lower #0.4 \fontsize #-3 "✕l✕" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcBarStop #125 ##f \lcBarStart #126 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "l" \raise #3.2 "." }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcBarStart #127 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #0 "✕" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcBarStop #127 ##f \lcBarStart #128 #"fa" #0 "y" "y" \lcFaMax #1 \markup \overlay { "y" \lcBand #"sol" #0 "✕" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStop #126 ##f \lcBarStart #129 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "l" \raise #3.2 "." }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 \lcBarStop #128 ##f \lcBarStart #130 #"fa" #0 "⥘" "⥘" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 |
  \lcBarStop #129 ##f \lcBarStop #130 ##f \lcBarStart #131 #"fa" #0 "é" "é" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \concat { "r" \lower #0.4 \fontsize #-3 "xrx" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 \lcBarStop #131 ##f \lcBarStart #132 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "r" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 \lcBarStart #133 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 "x" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 \lcBarStop #133 ##f \lcBarStart #134 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 "g" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #132 ##f \lcBarStart #135 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "r" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 \lcBarStop #134 ##f \lcBarStart #136 #"fa" #0 "a" "a" \lcFaMax #1 \markup \overlay { "a" \lcBand #"sol" #0 "r" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 |
  \lcBarStop #135 ##f \lcBarStop #136 ##f \lcBarStart #137 #"fa" #0 "b" "b" \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 \concat { "t" \lower #0.4 \fontsize #-3 "vtv" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #137 ##f \lcBarStart #138 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "x" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStart #139 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #139 ##f \lcBarStart #140 #"fa" #0 "⥘" "⥘" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "c" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #138 ##f \lcBarStart #141 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "t" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStop #140 ##f \lcBarStart #142 #"fa" #0 "p" "p" \lcFaMax #1 \markup \overlay { "p" \lcBand #"sol" #0 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 |
  \lcBarStop #141 ##f \lcBarStop #142 ##f \lcBarStart #143 #"fa" #0 "⥣" "⥣" \lcFaMax #1 \markup \overlay { "⥣" \lcBand #"sol" #0 \concat { "v" \lower #0.4 \fontsize #-3 "⥎v⥎" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 \lcBarStop #143 ##f \lcBarStart #144 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "v" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 \lcBarStart #145 #"fa" #0 "⥘" "⥘" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "x" }16 \lcBarStop #145 ##f \lcBarStart #146 #"fa" #0 "✕" "✕" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 "z" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 \lcBarStop #144 ##f \lcBarStart #147 #"fa" #1 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "v" \raise #3.2 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } }16 \lcBarStop #146 ##f \lcBarStart #148 #"fa" #0 "❟" "❟" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lower #0.4 \fontsize #-3 "⥓⥎⥓" } }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 |
  \lcBarStop #147 ##f \lcBarStop #148 ##f \lcBarStart #149 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }16 \lcBarStop #149 ##f \lcFaMax #1 "✕"16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }16 \lcBarStart #150 #"sol" #0 "v" "v" \lcBarStart #151 #"sol" #1 "c" "c" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "v" \lcBand #"sol" #1 "c" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "è" \super "s" } }16 \lcBarStop #150 ##f \lcBarStop #151 ##f \lcBarStart #152 #"sol" #0 "v" "v" \lcBarStart #153 #"sol" #1 "c" "c" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 "v" \lcBand #"sol" #1 "c" }16 \lcFaMax #1 "✕"16 \lcBarStop #152 ##f \lcBarStop #153 ##f \lcFaMax #1 "q"16 \lcFaMax #1 "✕"16 \lcBarStart #154 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBarStart #155 #"sol" #1 "z" "z" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #1 "z" }16 \lcFaMax #1 "✕"16 |
  \lcBarStop #154 ##f \lcBarStop #155 ##f \lcBarStart #156 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \lcBand #"sol" #1 "z" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 \lcBarStop #156 ##f \lcBarStart #157 #"fa" #1 "?" "?" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "✕" \raise #3.2 "?" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "z" }16 \lcBarStart #158 #"fa" #0 "e" "e" \lcFaMax #1 \markup \overlay { "e" \lcBand #"sol" #0 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStop #157 ##f \lcBarStop #158 ##f \lcBarStart #159 #"fa" #0 "u" "u" \lcFaMax #1 \markup \overlay { "u" \lcBand #"sol" #0 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "v" }16 \lcBarStart #160 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥎" \super "⥢" } \raise #3.2 "." }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #160 ##f \lcBarStart #161 #"fa" #1 "à" "à" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \raise #3.2 "à" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } }16 |
  \lcBarStop #159 ##f \lcBarStop #161 ##f \lcBarStart #162 #"sol" #0 \markup \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lower #0.4 \fontsize #-3 "✕s✕" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #0 \concat { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "s" \super "è" } \lower #0.4 \fontsize #-3 "✕s✕" } }16 \lcFaMax #1 "."16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #1 "."16 \lcBarStop #162 ##f \lcBarStart #163 #"sol" #0 "✕" "✕" \lcBarStart #164 #"sol" #1 "j" "j" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 "✕" \lcBand #"sol" #1 "j" }16 \lcFaMax #1 "."16 \lcBarStop #163 ##f \lcBarStop #164 ##f \lcBarStart #165 #"fa" #1 "⥘" "⥘" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "è" \raise #3.2 "⥘" \lcBand #"sol" #1 "?" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "l" }16 \lcBarStart #166 #"fa" #0 "✕" "✕" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #0 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 |
  \lcBarStop #165 ##f \lcBarStop #166 ##f \lcBarStart #167 #"sol" #0 \markup \concat { "r" \lower #0.4 \fontsize #-3 "xrx" } "r" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 \concat { "r" \lower #0.4 \fontsize #-3 "xrx" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #167 ##f \lcBarStart #168 #"sol" #0 "q" "q" \lcBarStart #169 #"sol" #1 "è" "è" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 "q" \lcBand #"sol" #1 "è" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } }16 \lcBarStop #168 ##f \lcBarStop #169 ##f \lcBarStart #170 #"fa" #1 "a" "a" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "o" \raise #3.2 "a" \lcBand #"sol" #1 "j" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "r" }16 \lcBarStart #171 #"fa" #0 "↹" "↹" \lcFaMax #1 \markup \overlay { "↹" \lcBand #"sol" #0 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "t" }16 |
  \lcBarStop #170 ##f \lcBarStop #171 ##f \lcBarStart #172 #"sol" #0 \markup \concat { "t" \lower #0.4 \fontsize #-3 "vtv" } "t" \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 \concat { "t" \lower #0.4 \fontsize #-3 "vtv" } }16 \lcFaMax #1 "?"16 \lcBarStop #172 ##f \lcFaMax #1 "j"16 \lcFaMax #1 "?"16 \lcBarStart #173 #"sol" #0 "v" "v" \lcBarStart #174 #"sol" #1 "✕" "✕" \lcFaMax #1 \markup \overlay { "e" \lcBand #"sol" #0 "v" \lcBand #"sol" #1 "✕" }16 \lcFaMax #1 "?"16 \lcBarStop #173 ##f \lcBarStop #174 ##f \lcBarStart #175 #"sol" #0 "t" "t" \lcBarStart #176 #"sol" #1 "✕" "✕" \lcFaMax #1 \markup \overlay { "u" \lcBand #"sol" #0 "t" \lcBand #"sol" #1 "✕" }16 \lcFaMax #1 "j"16 \lcBarStop #175 ##f \lcBarStop #176 ##f \lcFaMax #1 "è"16 \lcFaMax #1 "j"16 \lcBarStart #177 #"sol" #0 "x" "x" \lcBarStart #178 #"sol" #1 "g" "g" \lcFaMax #1 \markup \overlay { "u" \lcBand #"sol" #0 "x" \lcBand #"sol" #1 "g" }16 \lcFaMax #1 "j"16 |
  \lcBarStop #177 ##f \lcBarStop #178 ##f \lcBarStart #179 #"fa" #0 "." "." \lcFaMax #1 \markup \overlay { "." \lcBand #"sol" #0 "✕" \lcBand #"sol" #1 "g" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "c" }16 \lcBarStart #180 #"fa" #1 "v" "v" \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "z" \raise #3.2 "v" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "g" }16 \lcBarStop #179 ##f \lcBarStop #180 ##f \lcBarStart #181 #"fa" #0 "è" "è" \lcFaMax #1 \markup \overlay { "è" \lcBand #"sol" #0 "c" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 \lcBarStop #181 ##f \lcBarStart #182 #"fa" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBarStart #183 #"sol" #1 "l" "l" \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" } \lcBand #"sol" #1 "l" }16 \lcBarStart #184 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } }16 \lcBarStop #182 ##f \lcBarStart #185 #"fa" #0 "." "." \lcFaMax #1 "."16 \lcBarStop #184 ##f \lcBarStart #186 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "n" \super "j" } }16 \lcBarStop #183 ##f \lcBarStop #185 ##f \lcBarStart #187 #"fa" #0 "❟" "❟" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #1 "l" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "✕" }16 |
  \lcBarStop #186 ##f \lcBarStop #187 ##f \lcBarStart #188 #"sol" #0 \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBarStart #189 #"sol" #1 "l" "l" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 \with-color #(rgb-color 0.42 0.06 0.10) \concat { "⥓" \super "?" } \lcBand #"sol" #1 "l" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #188 ##f \lcBarStop #189 ##f \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStart #190 #"sol" #0 "." "." \lcBarStart #191 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { "b" \lcBand #"sol" #0 "." \lcBand #"sol" #1 "v" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "e" \super "⥤" } }16 \lcBarStop #190 ##f \lcBarStop #191 ##f \lcBarStart #192 #"sol" #0 "à" "à" \lcBarStart #193 #"sol" #1 "v" "v" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 "à" \lcBand #"sol" #1 "v" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcBarStop #192 ##f \lcBarStop #193 ##f \lcFaMax #1 "⥘"16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 \lcBarStart #194 #"sol" #0 "q" "q" \lcBarStart #195 #"sol" #1 "⥢" "⥢" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #0 "q" \lcBand #"sol" #1 "⥢" }16 \lcFaMax #1 \markup \overlay { \with-color #(rgb-color 0.42 0.06 0.10) \concat { "i" \super "Ϟ" } }16 |
  \lcBarStop #194 ##f \lcBarStop #195 ##f \lcBarStart #196 #"fa" #0 "❟" "❟" \lcFaMax #1 \markup \overlay { "❟" \lcBand #"sol" #0 "✕" \lcBand #"sol" #1 "⥢" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "?" }16 \lcBarStart #197 #"fa" #1 "." "." \lcFaMax #2 \markup \overlay { \lcBand #"sol" #0 "j" \raise #3.2 "." }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⥢" }16 \lcBarStop #196 ##f \lcBarStop #197 ##f \lcBarStart #198 #"fa" #0 "⥘" "⥘" \lcFaMax #1 \markup \overlay { "⥘" \lcBand #"sol" #0 "?" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "✕" }16 \lcBarStop #198 ##f \lcBarStart #199 #"fa" #0 "é" "é" \lcBarStart #200 #"sol" #1 "è" "è" \lcFaMax #1 \markup \overlay { "é" \lcBand #"sol" #1 "è" }16 \lcBarStart #201 #"sol" #0 "e" "e" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "e" }16 \lcBarStop #199 ##f \lcBarStart #202 #"fa" #1 "❟" "❟" \lcFaMax #2 \markup \overlay { \raise #3.2 "❟" }16 \lcBarStop #201 ##f \lcBarStart #203 #"sol" #0 "i" "i" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "i" }16 \lcBarStop #200 ##f \lcBarStart #204 #"fa" #0 "✕" "✕" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #1 "è" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "✕" }16 |
  \lcBarStop #202 ##f \lcBarStop #203 ##f \lcBarStop #204 ##f \lcBarStart #205 #"fa" #0 "✕" "✕" \lcBarStart #206 #"sol" #2 "è" "è" \lcFaMax #1 \markup \overlay { "✕" \lcBand #"sol" #2 "è" }16 \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "u" }16 \lcBarStart #207 #"sol" #0 "e" "e" \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "e" }16 \lcBarStart #208 #"sol" #1 "." "." \lcFaMax #0 \markup \overlay { \lcBand #"sol" #1 "." }16 \lcFaMax #2 \markup \overlay { \raise #3.2 "❟" }8 \lcBarStop #206 ##f \lcFaMax #2 \markup \overlay { \raise #3.2 "⥘" \lcBand #"sol" #2 "è" }16*5 \lcBarStop #207 ##f \lcFaMax #0 \markup \overlay { \lcBand #"sol" #0 "⏚" }16 \lcBarStop #205 ##f \lcBarStop #208 ##f |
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
  