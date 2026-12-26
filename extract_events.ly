%% extract_events.ly — mini-extracteur d'evenements pour generer_paroles.py
%%
%% Ce fichier est charge par `lilypond -dinclude-settings=...` avant la
%% partition analysee. Il installe trois engravers Scheme :
%%   - extract-score-engraver (contexte Score) : barres de mesure + sortie TSV
%%   - extract-staff-engraver (contexte Staff) : index ordinal de portee
%%   - extract-voice-engraver (contexte Voice) : tetes de note + liaisons
%%
%% Compatible LilyPond 2.26.0+ (Guile 3.0) exclusivement : le fichier de
%% sortie est lu dans la variable d'environnement LILYCORE_EXTRACT_OUT
%% (defaut : extract.tsv). La sortie TSV conserve une forme stable : la clef
%% active et l'index de portee sont ajoutes en fin de ligne NOTE.
%%
%% Format TSV (UTF-8, tabulations) :
%%   VERSION <version lilypond>              (1er score seulement)
%%   SCORE   <index>                         (1, 2, 3... a chaque \score)
%%   END     <main_num>/<main_den>:<grace_num>/<grace_den>
%%   BAR     <mom> <barNum> <measureLength> <tsigNum>/<tsigDen>
%%   NOTE    <mom> <barNum> <measurePos> <voiceId> <staffId>
%%           <octave> <notename> <alteration> <midi> <durMom> <tied01>
%%           <ornements> <key_alts> <clefGlyph> <staffIndex>
%% Les ornements sont les noms d'articulation (prall, trill, mordent, turn…)
%% separes par des virgules, attaches a la note la plus aigue du pas de temps.
%% key_alts liste l'armure active sous la forme notename:alt (ex. 6:-1/2).
%% clefGlyph est le glyphe de clef actif (ex. clefs.G, clefs.F, clefs.C) lu
%% sur le contexte Staff parent ; vide si la propriete est indisponible.
%% staffIndex (16e colonne, index 15) est l'ordinal 0, 1, 2... de la portee
%% Staff dans l'ordre de creation syntaxique du \score courant (suit
%% \change Staff via ly:context-find). Il permet de classer les bandes
%% fa/sol meme quand la clef est d'ut (clefs.C) ou une portee anonyme.
%% Tous les moments sont ecrits sous la forme main_num/main_den:grace_num/grace_den
%% (les barres omettent la partie grace quand elle vaut 0/1).

#(use-modules (ice-9 hash-table))

#(define extract-state #f)
#(define extract-voice-serial 0)
%% Compteur de \score : chaque Score finalise ajoute son bloc au meme TSV.
#(define extract-score-index 0)
%% Suivi par \score des contextes Staff dans leur ordre de creation.
%% Association par identite Scheme (hashq) et jamais par ly:context-id,
%% qui est vide pour les portees anonymes (\new Staff sans nom).
#(define extract-staff-serial 0)
#(define extract-staff-indices #f)

#(define (extract-rational->string r)
   (format #f "~a/~a" (numerator r) (denominator r)))

%% Lecture defensive des proprietes de Timing : `#f` (cadenzaOn, mesure
%% absente) ne doit jamais lever d'exception Guile. LilyPond 2.26 renvoie un
%% rationnel (ex. 3/4) la ou 2.24 renvoyait un moment.
#(define (extract-moment-main-safe m)
   (cond ((ly:moment? m) (ly:moment-main m))
         ((rational? m) m)
         (else 0)))

#(define (extract-moment-grace-safe m)
   (if (ly:moment? m) (ly:moment-grace m) 0))

#(define (extract-moment-full m)
   (string-append (extract-rational->string (extract-moment-main-safe m))
                  ":"
                  (extract-rational->string (extract-moment-grace-safe m))))

#(define (extract-moment-bar m)
   (let ((grace (extract-moment-grace-safe m)))
     (if (= grace 0)
         (extract-rational->string (extract-moment-main-safe m))
         (extract-moment-full m))))

#(define (extract-output-path)
   (let ((p (getenv "LILYCORE_EXTRACT_OUT")))
     (if (and p (> (string-length p) 0)) p "extract.tsv")))

%% LilyPond 2.26.0 renvoie directement un rationnel exact depuis
%% `ly:duration->number` : aucune resolution dynamique inter-versions n'est
%% necessaire. La duree principale reste identique octet par octet.
#(define (extract-duration-main dur)
   (let ((nombre (ly:duration->number dur)))
     (if (rational? nombre) nombre 0)))

%% LilyPond 2.26.0 expose `timeSignature` : paire (num . den), ou mesure
%% composee ((2 3) . 8). Aucun repli sur l'ancienne propriete d'armure.
#(define (extract-time-signature-string context)
   (let ((ts (ly:context-property context 'timeSignature '())))
     (if (and (pair? ts) (number? (cdr ts)))
         (let ((num (car ts)) (den (cdr ts)))
           (if (pair? num)
               (format #f "~a/~a" (apply + num) den)
               (format #f "~a/~a" num den)))
         "0/0")))

%% Jointure simple (evite toute dependance a srfi-13 / ice-9 string-fun).
#(define (extract-join elements separateur)
   (if (null? elements)
       ""
       (let boucle ((acc (car elements)) (reste (cdr elements)))
         (if (null? reste)
             acc
             (boucle (string-append acc separateur (car reste))
                     (cdr reste))))))

%% Dedoublonnage en conservant l'ordre de rencontre.
#(define (extract-unique elements)
   (let boucle ((reste elements) (vus '()) (sortie '()))
     (cond ((null? reste) (reverse sortie))
           ((member (car reste) vus)
            (boucle (cdr reste) vus sortie))
           (else
            (boucle (cdr reste)
                    (cons (car reste) vus)
                    (cons (car reste) sortie))))))

%% Convertit l'alist d'armure `keyAlterations` en « notename:alt » joints.
%% Les cles peuvent etre un nombre (notename) ou une paire (octave . notename).
#(define (extract-key-alts-string alts)
   (if (not (pair? alts))
       ""
       (extract-join
        (map (lambda (entree)
               (let* ((cle (car entree))
                      (pas (if (pair? cle) (cdr cle) cle))
                      (alteration (cdr entree)))
                 (format #f "~a:~a" pas alteration)))
             alts)
        ",")))

#(define (extract-key-alts context)
   (let* ((staff (ly:context-find context 'Staff))
          (ctx (if staff staff context))
          (alts (ly:context-property ctx 'keyAlterations '())))
     (extract-key-alts-string alts)))

%% Glyphe de clef actif (``clefs.G``, ``clefs.F``, ``clefs.C``…) lu sur le
%% meme contexte Staff parent que l'armure. Renvoie "" si la propriete est
%% absente ou n'est pas une chaine, afin de ne jamais casser l'extraction.
#(define (extract-clef-glyph context)
   (let* ((staff (ly:context-find context 'Staff))
          (ctx (if staff staff context))
          (glyph (ly:context-property ctx 'clefGlyph "")))
     (if (string? glyph) glyph "")))

#(define (extract-reset-state!)
   ;; Chaque \score repart d'un etat vierge : notes, barres et placements des
   ;; voix ne doivent jamais fuir d'un mouvement au suivant.
   (set! extract-score-index (+ extract-score-index 1))
   (set! extract-voice-serial 0)
   (set! extract-staff-serial 0)
   (set! extract-staff-indices (make-hash-table))
   ;; vecteur : 0 notes, 1 barres, 2 tete-de-note liees (droite),
   ;;           3 dernier numero de mesure, 4 dernier moment, 5 ties,
   ;;           6 mesure en cours (measurePosition a avance dans un temps mesure).
   ;; Les notes/articulations du pas de temps courant sont propres a chaque
   ;; engraver de Voice (variables de fermeture) : deux voix simultanees ne
   ;; doivent jamais melanger leurs ornements.
   (set! extract-state (vector '() '() (make-hash-table) -1 #f '() #f)))

%% Attribue (ou relit) l'index ordinal d'un contexte Staff. Replie sur un
%% enregistrement a la volee si l'engraver de Staff n'a pas encore vu ce
%% contexte, afin de ne jamais perdre la colonne staffIndex.
#(define (extract-register-staff! context)
   (if (not extract-staff-indices)
       (set! extract-staff-indices (make-hash-table)))
   (let ((existant (hashq-ref extract-staff-indices context #f)))
     (if existant
         existant
         (let ((index extract-staff-serial))
           (set! extract-staff-serial (+ index 1))
           (hashq-set! extract-staff-indices context index)
           index))))

#(define (extract-staff-index context)
   (if context
       (extract-register-staff! context)
       0))

#(define (extract-staff-engraver context)
   (make-engraver
    ((initialize trans)
     (extract-register-staff! context))))

#(define (extract-notes) (vector-ref extract-state 0))
#(define (extract-bars) (vector-ref extract-state 1))
#(define (extract-ties) (vector-ref extract-state 2))
#(define (extract-tie-grobs) (vector-ref extract-state 5))
#(define (extract-mesure-en-cours) (vector-ref extract-state 6))

%% Resolution unique des bornes droites des liaisons, au niveau Score, une
%% fois toutes les voix finalisees et juste avant l'ecriture du TSV. Marquer
%% les bornes dans chaque Voice finalize lancait la boucle une fois par voix
%% (et pouvait manquer des liaisons inter-voix).
#(define (extract-resolve-ties!)
   (for-each
    (lambda (tie)
      (let ((right (ly:spanner-bound tie RIGHT)))
        (when (ly:grob? right)
          (hashq-set! (extract-ties) right #t))))
    (extract-tie-grobs)))

#(define (extract-write! end-moment)
   (let* ((path (extract-output-path))
          ;; Le 1er score cree le TSV, les suivants l'ouvrent en ajout : tous
          ;; les mouvements d'un fichier multi-\score restent disponibles.
          (premier (= extract-score-index 1))
          (port (open-file path (if premier "w" "a"))))
     (set-port-encoding! port "UTF-8")
     (when premier
       (format port "VERSION\t~a~%" (lilypond-version)))
     (format port "SCORE\t~a~%" extract-score-index)
     (format port "END\t~a~%" (extract-moment-full end-moment))
     (for-each
      (lambda (b)
        (format port "BAR\t~a\t~a\t~a\t~a~%"
                (list-ref b 0) (list-ref b 1) (list-ref b 2) (list-ref b 3)))
      (reverse (extract-bars)))
     (for-each
      (lambda (n)
        ;; n = (mom barNum measurePos voiceId staffId octave notename
        ;;      alteration midi durMom grob ornements keyAlts clefGlyph
        ;;      staffIndex)
        (format port "NOTE\t~a\t~a\t~a\t~a\t~a\t~a\t~a\t~a\t~a\t~a\t~a\t~a\t~a\t~a\t~a~%"
                (list-ref n 0)  ; mom
                (list-ref n 1)  ; barNum
                (list-ref n 2)  ; measurePos
                (list-ref n 3)  ; voiceId
                (list-ref n 4)  ; staffId
                (list-ref n 5)  ; octave
                (list-ref n 6)  ; notename
                (list-ref n 7)  ; alteration
                (list-ref n 8)  ; midi
                (list-ref n 9)  ; durMom
                (if (hashq-ref (extract-ties) (list-ref n 10) #f) 1 0)
                (extract-join (extract-unique (list-ref n 11)) ",")
                (list-ref n 12) ; keyAlts
                (list-ref n 13) ; clefGlyph
                (list-ref n 14))) ; staffIndex
      (reverse (extract-notes)))
     (close-port port)
     (format (current-error-port)
             "extract: score ~a : ~a notes, ~a barres -> ~a~%"
             extract-score-index
             (length (extract-notes)) (length (extract-bars)) path)))

#(define (extract-score-engraver context)
   (make-engraver
    ((initialize trans)
     (extract-reset-state!))
    ((start-translation-timestep trans)
     (let* ((mom (ly:context-current-moment context))
            (mp (ly:context-property context 'measurePosition))
            (timing (ly:context-property context 'timing #t))
            (bar (ly:context-property context 'currentBarNumber))
            (last-bar (vector-ref extract-state 3)))
       (when (ly:moment? mom)
         (vector-set! extract-state 4 mom))
       ;; Initialise le numero de mesure courant sans emettre de barre :
       ;; au tout debut (moment 0) et tant que l'etat n'a pas encore de
       ;; reference. Evite une fausse barre apres un `\cadenzaOff` dans un
       ;; prelude entierement non mesure (numero de mesure inchange).
       (when (or (< last-bar 0)
                 (and (ly:moment? mom)
                      (= (extract-moment-main-safe mom) 0)
                      (= (extract-moment-grace-safe mom) 0)))
         (when (integer? bar)
           (vector-set! extract-state 3 bar)))
       ;; Marque qu'une mesure reelle a avance : une anacrouse (premiere
       ;; mesure partielle, numero inchange a la premiere barre) doit tout de
       ;; meme produire sa barre. `\cadenzaOn` (timing faux) ne marque rien.
       (when (and (eq? #t timing)
                  (ly:moment? mp)
                  (or (not (= (extract-moment-main-safe mp) 0))
                      (not (= (extract-moment-grace-safe mp) 0))))
         (vector-set! extract-state 6 #t))
       ;; Une barre ne commence que si le temps est mesure (`timing` vrai),
       ;; que measurePosition vaut 0 (main et grace), que le moment n'est pas
       ;; en decalage de grace, que l'on n'est pas au tout debut (moment 0), et
       ;; qu'une mesure a change de numero OU qu'une mesure mesuree etait en
       ;; cours (anacrouse). `\cadenzaOn` ne produit donc jamais de fausse
       ;; barre `|`.
       (when (and (eq? #t timing)
                  (ly:moment? mp)
                  (ly:moment? mom)
                  (= (extract-moment-main-safe mp) 0)
                  (= (extract-moment-grace-safe mp) 0)
                  (= (extract-moment-grace-safe mom) 0)
                  (> (extract-moment-main-safe mom) 0)
                  (integer? bar)
                  (or (not (= bar last-bar))
                      (eq? #t (extract-mesure-en-cours))))
         (vector-set! extract-state 3 bar)
         (vector-set! extract-state 6 #f)
          (let* ((ml (ly:context-property context 'measureLength))
                  (ts-str (extract-time-signature-string context))
                  ;; LilyPond 2.26.0 : `measureLength` est un rationnel exact.
                  (ml-main (if (rational? ml) ml 0)))
            (vector-set! extract-state 1
                         (cons (list (extract-moment-bar mom)
                                     bar
                                     (extract-rational->string ml-main)
                                     ts-str)
                               (vector-ref extract-state 1)))))))
     ((finalize trans)
      (extract-resolve-ties!)
      (let* ((courant (ly:context-current-moment context))
             (dernier (vector-ref extract-state 4))
             (end-mom (cond ((ly:moment? courant) courant)
                            ((ly:moment? dernier) dernier)
                            (else (ly:make-moment 0)))))
        (extract-write! end-mom)))))

#(define (extract-voice-engraver context)
   ;; `step-notes` / `step-arts` sont propres a cette instance de Voice : deux
   ;; voix simultanees ne doivent jamais melanger leurs notes et ornements.
   (let ((step-notes '())
         (step-arts '()))
     (define (add-step-art! type)
       ;; Selon le chemin (listener d'articulation ou articulations portees par
       ;; un evenement de note d'accord), `articulation-type` est une chaine ou
       ;; un symbole Guile : on normalise toujours en chaine.
       (let ((nom (cond ((string? type) type)
                        ((symbol? type) (symbol->string type))
                        (else #f))))
         (when nom
           (set! step-arts (cons nom step-arts)))))
     (define (add-step-note! record)
       (set! step-notes (cons record step-notes)))
     (define (attach-step-arts!)
       ;; Les articulations recues pendant le pas de temps (evenements
       ;; d'articulation, debut de trille etendue, ou articulations portees par
       ;; l'evenement de note d'un accord) sont attachees a la note la plus
       ;; aigue de cette voix, puis l'etat du pas de temps est vide.
       (when (and (pair? step-arts) (pair? step-notes))
         (let boucle ((reste step-notes) (meilleure (car step-notes)))
           (cond ((null? reste)
                  (set-car! (list-tail meilleure 11)
                            (extract-unique step-arts)))
                 (else
                  (boucle (cdr reste)
                          (if (> (list-ref (car reste) 8)
                                 (list-ref meilleure 8))
                              (car reste)
                              meilleure))))))
       (set! step-notes '())
       (set! step-arts '()))
     (make-engraver
      ((initialize trans)
       (set! extract-voice-serial (+ extract-voice-serial 1)))
      ((finalize trans)
       (attach-step-arts!))
      ((stop-translation-timestep trans)
       (attach-step-arts!))
      (listeners
       ((articulation-event engraver event)
        (add-step-art! (ly:event-property event 'articulation-type)))
       ((trill-span-event engraver event)
        (when (eqv? (ly:event-property event 'span-direction) START)
          (add-step-art! "trill"))))
      (acknowledgers
       ((note-head-interface engraver grob source-engraver)
        (let* ((cause (ly:grob-property grob 'cause))
               (pitch (and (ly:stream-event? cause)
                           (ly:event-property cause 'pitch)))
               (dur (and (ly:stream-event? cause)
                         (ly:event-property cause 'duration)))
               (arts (and (ly:stream-event? cause)
                          (ly:event-property cause 'articulations '()))))
          (when (and (ly:pitch? pitch) dur)
            (for-each
             (lambda (ev)
               (add-step-art! (ly:event-property ev 'articulation-type)))
             (if (list? arts) arts '()))
            (let* ((mom (ly:context-current-moment context))
                   (mp-raw (ly:context-property context 'measurePosition))
                   (mp (if (ly:moment? mp-raw) mp-raw (ly:make-moment 0)))
                   (bar-raw (ly:context-property context 'currentBarNumber))
                   (bar (if (integer? bar-raw) bar-raw 0))
                   (staff-ctx (ly:context-find context 'Staff))
                   (voice-id (ly:context-id context))
                   (staff-id (if staff-ctx (ly:context-id staff-ctx) ""))
                   (staff-index (extract-staff-index staff-ctx))
                   (key-alts (extract-key-alts context))
                   (clef-glyph (extract-clef-glyph context)))
              (when (or (not (string? voice-id)) (= 0 (string-length voice-id)))
                (set! voice-id (format #f "_voice~a" extract-voice-serial)))
              (when (not (string? staff-id))
                (set! staff-id ""))
              (let ((record (list (extract-moment-full mom)
                                  bar
                                  (extract-moment-full mp)
                                  voice-id
                                  staff-id
                                  (ly:pitch-octave pitch)
                                  (ly:pitch-notename pitch)
                                  (extract-rational->string
                                   (ly:pitch-alteration pitch))
                                  (+ 60 (ly:pitch-semitones pitch))
                                  (extract-rational->string
                                   (extract-duration-main dur))
                                   grob
                                   '()
                                   key-alts
                                   clef-glyph
                                   staff-index)))
                (vector-set! extract-state 0 (cons record (extract-notes)))
                (add-step-note! record))))))
       ((tie-interface engraver grob source-engraver)
        (vector-set! extract-state 5
                     (cons grob (extract-tie-grobs))))))))

\layout {
  \context { \Score \consists #extract-score-engraver }
  \context { \Staff \consists #extract-staff-engraver }
  \context { \Voice \consists #extract-voice-engraver }
}
