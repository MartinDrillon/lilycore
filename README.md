# lilypond — paroles automatiques `\lyricmode` (aide au déchiffrage)

Génère automatiquement un bloc `\lyricmode` qui remplace chaque note d'une
partition LilyPond par le symbole court de la touche iteMX2 correspondante,
puis compile le résultat en PDF. Prérequis : **Python 3.13** (bibliothèque
standard seule ; `tkinterdnd2` est un extra **optionnel** pour le
glisser-déposer sous Linux) + **LilyPond 2.26.0+ (Guile 3.0)** — installation **unique**,
résolue automatiquement par `resoudre_lilypond()` : variable d'environnement
optionnelle `LILYPOND_BIN` (binaire `lilypond` ou dossier, voire `bin/`), puis
`PATH` (les versions `< 2.26` qui s'y trouvent sont ignorées au profit des
replis), puis sous Linux `~/tools/lilypond-*/bin/lilypond` (version réelle
sondée, la plus récente `>= 2.26` retenue), puis registre Frescobaldi
(`HKCU\Software\frescobaldi\frescobaldi\lilypondinfo`) et emplacements
d'installation standards Windows. Erreur explicite si aucune installation
`>= 2.26` n'est trouvée. Le format généré n'est pas rétrocompatible 2.24.
Aucun choix manuel multi-versions : plus d'option
CLI `--lilypond`, plus de paramètre `lilypond_path`, plus de sélecteur
**LilyPond** ni bouton « Parcourir… » dédié dans l'interface graphique.
`convert-ly` (fourni avec l'installation 2.26.0) est résolu de pair par
`resoudre_convert_ly()` et sert à la migration automatique des partitions
anciennes (voir « Migration automatique `convert-ly` » ci-dessous).

Validation N1 des symboles de clef au 2026-12-27 : `pytest lilypond/tests/` →
**304 passed, 2 skipped**, avec **3 échecs préexistants** liés à `regles.txt`
(fichier non modifié). Compilation LilyPond 2.26.0 réelle validée en modes
classique et rythme ; avec l’option désactivée, la sortie est identique à HEAD.
Aucun test humain requis.

Validation N1 du correctif des bandes `fa`/`sol` et de la séparatrice au
2026-12-26 : `pytest lilypond/tests/` → **297 passed, 2 skipped**, avec
**3 échecs préexistants hors périmètre** dus à des changements antérieurs de
`regles.txt`. Compilation LilyPond 2.26.0 réussie (`exit=0`) sur `allemande`,
`prelude2`, `prelude8`, `sad paven` et Froberger ; vérifications SVG sur
`prelude2`, `prelude8`, `allemande` et un cas mono-bande. Le correctif couvre
la 16e colonne `staffIndex`, le classement par portée (clefs d'ut comprises et
`\change Staff`), l'absence de séparatrice en mono-bande et le recalcul de la
bande haute après saut de ligne. Reste à valider manuellement par l'humain :
l'interaction réelle à la souris dans l'Explorateur Windows (double-clic sur
`lilycore_gui.bat` + glisser-déposer visuel). Par défaut le
rapport affiche « Ornements : activés (18 note(s) ornée(s)) » et
« Indications rythmiques : activées (N barre(s), P piste(s) max,
S silence(s)) » ; avec `--no-ornements` : « Ornements : désactivés » et
aucun exposant bas d'ornement dans le fichier généré ; avec `--no-rythme` :
« Indications rythmiques : désactivées », aucun symbole de silence ni
marqueur `\lcBarStart` / `\lcBarStop` / `\lcFaMax` / `\lcBand` /
`\lcBiBande` / `\lcSilenceBoth` (donc aucune séparatrice pointillée), et aucun bloc
Scheme d'annotations dans le fichier généré (nettoyage idempotent à la
régénération).

Validé sous **Linux** au 2026-12-20 : `python -m pytest lilypond/tests/ -q` →
**245 passed, 24 skipped** (les skips concernent les tests Win32/GUI non
exécutables hors Windows), génération réelle d'`allemande.ly`
(`-lilycore.ly` + PDF + MIDI) OK avec LilyPond 2.26.0 et `convert-ly`
résolus via `LILYPOND_BIN` ou `PATH` (le registre Frescobaldi et les
emplacements standards sont spécifiques Windows) ; imports de
`generer_paroles.py` / `interface_paroles.py` OK. La GUI `tkinter` n'a pas
été testée (tkinter absent du poste de validation).

## Lancer l'interface graphique (usage simple)

Sous **Windows**, double-cliquer sur **`lilycore_gui.bat`** — unique lanceur
graphique Windows : le `.bat` appelle directement `interface_paroles.py` via
`pythonw` (repli `python`), donc sans fenêtre console au double-clic — ou y
glisser-déposer des fichiers `.ly` / dossiers depuis l'Explorateur Windows (y
compris des chemins avec espaces). Les chemins reçus en arguments de démarrage
(`sys.argv[1:]`) pré-remplissent la fenêtre.

Sous **Linux**, **`lilycore_gui.sh`** — unique lanceur graphique Linux :
```
./lilypond/lilycore_gui.sh
./lilypond/lilycore_gui.sh "lilypond/docs/exemple/allemande.ly"
```
Il résout son propre dossier, vérifie `python3` et `tkinter` (message clair
sur stderr et code de sortie non nul si l'un des deux manque), puis lance
`python3 interface_paroles.py "$@"` en arrière-plan détaché (`nohup`, sortie
redirigée vers `${XDG_STATE_HOME:-$HOME/.local/state}/lilycore_gui.log`, repli
`/tmp/lilycore_gui.log`) afin que le terminal ou l'explorateur de fichiers ne
reste pas bloqué. Les fichiers et dossiers passés en arguments (y compris les
chemins avec espaces) pré-remplissent la fenêtre ; si le processus meurt
quasi immédiatement (par ex. `DISPLAY` absent), le lanceur affiche un message
d'erreur avec le chemin du journal et renvoie un code non nul (les dernières
  lignes du journal sont affichées seulement si l'application y a écrit quelque
  chose ; sinon le message rappelle de vérifier `DISPLAY`/`WAYLAND_DISPLAY` et
  `python3-tk`).

Validation N1 de l'interface et du lanceur Linux au 2026-12-26 :
`.venv/bin/python -m pytest lilypond/tests/test_interface_paroles.py -q -rs`
→ **41 passed, 2 skipped** (tests Win32 ; les tests Tk sont ignorés
proprement sans affichage) ; `bash -n lilypond/lilycore_gui.sh` OK ;
compilation LilyPond test de `lilypond/docs/exemple/allemande-lilycore.ly` OK ;
repli sans `tkinterdnd2` vérifié. Le lancement sans affichage renvoie aussi un
code de sortie **1** avec un message d'erreur cohérent. Cette validation est
limitée à l'interface et au lanceur.

**Glisser-déposer sous Linux (optionnel)** : installer le paquet tiers
`tkinterdnd2` (`pip install tkinterdnd2` ou paquet système équivalent). Au
démarrage, `importer_tkinterdnd2()` / `charger_module_dnd()` détectent le module
(import injectable pour les tests) ; s'il est disponible, la racine est créée via
`TkinterDnD.Tk()` et la fenêtre est enregistrée comme cible de dépôt
(`drop_target_register(DND_FILES)` + `dnd_bind("<<Drop>>", …)`), les chemins
étant découpés par `root.tk.splitlist` (espaces et accolades gérés) avant
d'alimenter le même ajout de sources que les boutons (dossiers déposés
acceptés, y compris le mode récursif). **Limite Wayland** : le protocole de
glisser-déposer X11 de TkinterDnD passe par **XWayland** (sous Wayland, le
dépôt peut donc dépendre de la session XWayland). Sans `tkinterdnd2`, aucune
dépendance n'est requise : le glisser-déposer est désactivé et la barre d'état
l'indique (« glisser-déposer : indisponible hors Windows sans tkinterdnd2
(boutons et sélecteur intégré actifs) »), les boutons et le sélecteur intégré
restant pleinement fonctionnels.

Fenêtre graphique bureau Python 3.13 (`tkinter` + `ttk`, thème natif Windows ;
bibliothèque standard hors extra optionnel `tkinterdnd2` sous Linux) :

- **glisser-déposer natif Windows** : `GestionnaireDropWin32` —
  `WM_DROPFILES` via `SetWindowSubclass` / `RemoveWindowSubclass` +
  `DragAcceptFiles`, un fichier, plusieurs fichiers ou un dossier ; les
  chemins déposés transitent par un `queue.Queue` lu par `root.after`, avec
  **zéro appel `_tkinter` dans le callback Win32** ; hors Windows,
  glisser-déposer optionnel `GestionnaireDropTkinterDnD` (voir ci-dessus) ;
- **sélecteur intégré** (`DialogueSelection`, `Toplevel` modal, bibliothèque
  standard) pour « Ajouter des fichiers… » et « Ajouter un dossier… » : barre
  de chemin éditable (Entrée ou bouton « Aller »), bouton « Remonter »,
  raccourcis « Accueil » et « Dossier courant » (cwd), liste des sous-dossiers
  (double-clic pour entrer), fichiers `.ly` en mode fichiers avec case « Tous
  les fichiers » pour lever le filtre, choix unique de dossier en mode
  dossier, boutons « Choisir » / « Annuler » (Échap), sélection multiple
  conservée en mode fichiers, mémorisation du dernier dossier validé entre
  deux ouvertures (défaut : cwd, sinon home) ; chemins avec espaces/accents
  gérés, entrées illisibles ignorées proprement et dossier disparu signalé
  sans plantage. Point cosmétique connu : en mode dossier, le message d'état
  affiche « N dossier(s), 0 fichier(s). », les fichiers n'étant pas listés
  dans ce mode (voir `TODO.md`, point 9). La logique pure est isolée dans
  `normaliser_chemin_saisi`, `lister_contenu_dossier` et `dossier_initial` ;
- boutons « Ajouter des fichiers… », « Ajouter un dossier… », « Retirer »,
  « Vider », et champ chemin (guillemets Windows « Copier en tant que chemin
  d'accès » nettoyés) ;
- tableau des partitions avec statut, cases d'options (« Inclure les
  sous-dossiers », « Ornements baroques », « Notes d'agrément »,
  « Inverser selon l'armure » — cochée par défaut, « Indications
  rythmiques (pistes et barres) » — cochée par défaut, « Symboles de clef
  colorés (autre clef en exposant) » — cochée par défaut, « Compiler en PDF »,
  « Utiliser le cache »), sélecteur du fichier de règles avec boutons
  « Parcourir… » / « Ouvrir » ; ce sélecteur de règles conserve
  `filedialog.askopenfilename`, hors du `DialogueSelection` intégré ;
- exécution asynchrone avec barre de progression et arrêt propre entre
  fichiers, rapport détaillé sélectionnable par partition, boutons
  « Ouvrir le PDF » / « Ouvrir le dossier » ;
- **journal avec position de lecture préservée** : `_afficher_texte` conserve,
  à chaque rafraîchissement (rapport de lot ou de sélection, via
  `_afficher_rapport_selection`), la ligne visible en haut si l'utilisateur est
  remonté pour lire ; s'il est collé en bas (`yview()[1] >= 0.999`), le journal
  continue de suivre la génération ;
- barre d'état : « LilyPond 2.26.0 » (ou la version résolue) ou
  « LilyPond 2.26.0 introuvable (compilation impossible) », plus l'état du
  glisser-déposer.

## Lancer en ligne de commande

Depuis la racine du dépôt :

```
python lilypond/generer_paroles.py lilypond/docs/exemple/allemande.ly
```

**Mode lot (rétrocompatible)** : `partition` accepte un ou plusieurs
fichiers `.ly` **ou dossiers** (`nargs="+"`), par ex.
`python lilypond/generer_paroles.py lilypond/docs/exemple --recursif` ;
`--recursif` parcourt les sous-dossiers. `--sortie` reste réservé au mode
fichier unique (refusé en mode lot, code de sortie 2).
`collecter_partitions(entrees, recursif=False)` nettoie les guillemets
Windows, accepte les `.ly` (insensible à la casse), exclut automatiquement
`*-lilycore.ly`, `extract_events.ly` et les sous-dossiers cachés
(`.git`…), dédoublonne en préservant l'ordre et recense ignorés et erreurs ;
en mode lot, le rapport se termine par un résumé du lot (succès / échec de
compilation / erreur par partition, résultat global = pire code). API
programmatique silencieuse : `traiter_fichier(...)` retourne un
`ResultatExecution` (`executer(...)` y délègue à l'identique). Les appels
`subprocess.run` à LilyPond passent `CREATE_NO_WINDOW` (pas de fenêtre
console qui clignote sous `pythonw.exe`).

Produit à côté de la source un **unique fichier mono-fichier**
`<nom>-lilycore.ly` (par défaut ; surchargeable par `--sortie`) : copie de la
source avec `\version "<version de LilyPond utilisée>"` en tête si la source
n'en a pas (un `\version` existant est conservé tel quel) et le bloc
`\lyricmode` des symboles inséré inline (aucun `\include`, aucune variable
externe de paroles), branché sur la portée : `generer_lilycore()` insère
`parolesAuto = \lyricmode { ... }` avant le `\score` **et** injecte
`\new Lyrics { \parolesAuto }` dans le `\score` lorsque la variable n'y est
pas encore référencée — entre les deux portées d'un
`PianoStaff`/`GrandStaff` (juste avant le 2e `Staff`), sinon dans le
premier bloc `<< ... >>` de portées, sinon en enveloppant une portée unique
(`<< \new Staff ... \new Lyrics { \parolesAuto } >>`, en préservant
`\layout`, `\midi`, `\header`). Un scanner lexical LilyPond ignore chaînes
`"..."`, commentaires (`%...`, `%{...%}`), soufflets `\<`/`\>`, accents
`->`/`^>`/`_>`, expressions Scheme `#(...)`, accords `<...>` et blocs
`{...}` imbriqués ; l'opération est **idempotente** (vérifiée octet par octet
au 2e passage : l'en-tête commenté « Généré automatiquement » est absorbé,
aucun doublon de `\lyricmode` ni de `\new Lyrics`). En multi-`\score`, une
variable par mouvement (`parolesAutoA`, `parolesAutoB`…) est générée à la
place — voir « Partitions multi-`\score` » ci-dessous. Le PDF
`<nom>-lilycore.pdf` est compilé en plus (et `.mid` si la source a un bloc
`\midi`).

La source `.ly` d'entrée n'est jamais écrasée (refus explicite). Le rapport
console détaille : statistiques, état de l'inversion selon l'armure
(« Inversion armure : activée/désactivée »), état des ornements
(activés/désactivés,
nombre de notes ornées, hauteurs auxiliaires des ornements), état des
indications rythmiques (« Indications rythmiques : activées (N barre(s),
P piste(s) max, S silence(s)) » / « désactivées », agrégée en
multi-`\score`), hauteurs sans
symbole, collisions de symboles,
entrées de `regles.txt` inutilisées, cas ambigus (unissons, grâces, doublons
de hauteur — redéfinition ou enharmoniques), localisation des événements (`_localiser`, y compris « hors
mesure » en cadence `\cadenzaOn`, sans division par zéro), avertissements
LilyPond et état de la compilation. Les sections « Hauteurs sans symbole » et
« Entrées de `regles.txt` jamais utilisées » tiennent compte de la clef active
de chaque note (règle `ClefFa`/`ClefSol` ou générique) et les collisions de
symboles sont calculées sur tous les espaces confondus.

## Partitions multi-`\score` (plusieurs mouvements, validé N1)

- `extract_events.ly` produit un TSV étendu : marqueur `SCORE\t<index>`
  (1, 2, 3…) pour chaque `\score` imprimable (`\layout` actif) ; le premier
  score écrit aussi `VERSION\t<version>` en mode `"w"`, les suivants
  s'ajoutent en mode `"a"` dans le même TSV, avec remise à zéro complète de
  l'état (y compris `extract-voice-serial` et le suivi par identité Scheme
  `hashq` des contextes `Staff`) et résolution des liaisons isolée par mouvement.
- `_parser_tsv` lit les marqueurs `SCORE` (rétrocompatible avec un TSV sans
  marqueur), isole les liaisons par mouvement et expose
  `Extraction.scores` / `Extraction.extractions_scores`.
- Mono-`\score` : la variable générée reste `parolesAuto` (rétrocompatible,
  `--nom-variable` inchangé). Multi-`\score` (N ≥ 2) : une variable
  `\lyricmode` distincte par mouvement, nommée par `nom_variable_score` avec
  un suffixe purement alphabétique valide en LilyPond : `parolesAutoA`,
  `parolesAutoB`…, `parolesAutoZ`, puis `parolesAutoAA`…
- `\score` imprimables (`_trouver_scores_imprimables`) : les
  `\score { … \midi {} }` sans `\layout` et les `\score` situés dans un
  `\markup`/`\markuplist` sont exclus.
- Placement top-level : chaque variable est insérée avant son `\score` quand
  celui-ci est top-level, ou toutes groupées avant le `\book`/`\bookpart`
  englobant quand les `\score` sont imbriqués ; l'opération reste
  **idempotente octet par octet** au second passage. Un désaccord entre le
  nombre de mouvements extraits et le nombre de `\score` imprimables trouvés
  lève un `ValueError` explicite.
- Rapport multi-mouvements : ligne `Mouvements (\score): N`, totaux agrégés,
  section `--- Mouvements ---` (par variable : notes, attaques, barres,
  événements, fin) et localisation préfixée du numéro de mouvement
  (`mouvement k, mesure …`).
- Validé N1 par compilation réelle sous LilyPond 2.26.0 de
  `docs/exemple/Johann-Jakob-Froberger-1616-1667-Suite-VII-in-E-minor-lilycore.ly`
  (EXIT 0, 0 barcheck, 0 avertissement) : 4 mouvements, `parolesAutoA..D`,
  idempotence octet par octet vérifiée.

Options CLI réelles :

| Option | Effet |
|---|---|
| `--regles FICHIER` | fichier de règles (défaut : `regles.txt` à côté du script) |
| `--sortie F` | nom du fichier généré (défaut : `<nom>-lilycore.ly` à côté de la source) — **mode fichier unique uniquement** (refusé en mode lot, code 2) |
| `--nom-variable NOM` | nom de la variable `\lyricmode` générée (défaut `parolesAuto`) |
| `--agrements` / `--no-agrements` | notes d'agrément affichées en petit exposant bas (`\markup { \lower #0.4 \fontsize #-3 ... }`) vs masquées (`\grace { \skip <durée> }`, synchronisation conservée) — défaut : masquées. Synchronisation exacte dans les deux modes : durée totale `-g_0` en mode masqué (jamais la somme des durées individuelles, qui double les grâces polyphoniques chevauchantes), durées exactes par écart entre décalages en mode affiché ; `\grace`/`\acciaccatura`/`\appoggiatura` devant un silence, une note liée ou dans un `\afterGrace` pris en charge |
| `--ornements` / `--no-ornements` | applique les règles `ornement.<nom>` de `regles.txt` (voir ci-dessous) — défaut : activés |
| `--inverser-armure` / `--no-inverser-armure` | échange, si l'armure comporte des altérations, le symbole de chaque hauteur altérée par l'armure avec celui de la hauteur naturelle/bécarre du même degré (voir « Inversion selon l'armure » ci-dessous) — défaut : activé |
| `--rythme` / `--no-rythme` | présentation graphique rythmique unifiée (« mini piano-roll ») sur la ligne `Lyrics` : empilement vertical des notes simultanées, bandes haute `sol` / basse `fa` classées par portée en multi-portées (repli sur la clef en mono-portée), séparatrice pointillée uniquement lorsque les deux bandes coexistent, barres de tenue horizontales et symboles de silence (voir « Annotations visuelles sur la ligne `Lyrics` » ci-dessous) — défaut : activé. `--no-rythme` : repli sur l'affichage classique en ligne horizontale unique avec `groupe_debut`/`groupe_fin`, sans symbole de silence, sans séparatrice ni bloc Scheme d'annotations |
| `--symboles-clef` / `--no-symboles-clef` | colore en bordeaux foncé le symbole issu d'une règle `ClefFa`/`ClefSol` et ajoute en exposant `\super` le symbole de l'autre clef lorsque les deux clefs définissent la même hauteur — défaut : activé, en modes classique et rythme. `--no-symboles-clef` rétablit le rendu historique identique (voir « Règles par clef » ci-dessous) |
| `--no-compile` | génère le `.ly` sans compiler le PDF |
| `--no-cache` | ignore le cache d'extraction (voir ci-dessous) |
| `--recursif` | en mode lot sur un dossier : parcourir aussi les sous-dossiers (hors sous-dossiers cachés) |
| `--max-attaques N` | ne génère que les N premières attaques (débogage) |

Codes de sortie : `0` succès, `1` échec de compilation, `2` erreur (fichier
introuvable, règles invalides, aucune installation **LilyPond 2.26.0+**
détectée (`LILYPOND_BIN`, `PATH`, Frescobaldi, emplacements standards
Windows), `--sortie` en mode lot, aucune partition éligible…). En mode
lot, le code renvoyé est le pire des codes individuels.

## Modifier `regles.txt` (format maison)

Fichier texte UTF-8, une règle par ligne :

- lignes vides ignorées ; commentaire = ligne commençant par `#` (après
  espaces) — `#` **n'est pas** un commentaire en milieu de ligne, il peut donc
  être un symbole ;
- syntaxe `clé = valeur` (séparation sur le premier `=`) ; la valeur peut être
  entourée de guillemets doubles pour préserver un espace littéral
  (`do4 = " "` est conservée telle quelle) ;
  - **valeur laissée vide après `=`** (`note =`) : la ligne est ignorée
    proprement jusqu'à ce qu'elle soit complétée — la hauteur retombe
    sur `repli` (`✕` dans le `regles.txt` réel) et est signalée dans le
    rapport (« Hauteurs sans symbole ») ; la clé reste validée
    (`zorg4 =` → `ValueError` explicite avec numéro de ligne) ;
 - erreur de syntaxe explicite avec numéro de ligne ; toute clé qui n'est ni un
   paramètre, ni un `ornement.<nom>`, ni une hauteur reconnue est rejetée comme
   « hauteur illisible » (`ValueError` avec numéro de ligne).

**Clés de hauteur** (une par hauteur chromatique) : notation scientifique
française `do4`, `ré#3`, `sib2`, `fa#4`… (`do4` = MIDI 60 = `c'` LilyPond) ou,
en notation LilyPond, `c'`, `cis''`, `bes,`, `a,,` ; un **espace optionnel**
est accepté entre le nom (et son altération) et l'octave (`do 4`, `sib 3`
valent `do4`, `sib3`). `regles.txt` embarque une
**liste chromatique continue `la1` (MIDI 33) → `do6` (MIDI 84), soit 52
demi-tons** ; dans le fichier réel, 48 d'entre eux portent un symbole —
`la1` / `la#1` / `si1` (MIDI 33, 34, 35) sont commentés et `do4` (MIDI 60)
n'existe qu'en `ClefFa` / `ClefSol`, pas en générique — et ces quatre
hauteurs rendent le repli `✕` (aucun symbole n'a été inventé pour elles).
**Doublons de hauteur** (clé identique redéfinie, ou deux clés
enharmoniques désignant le même demi-ton MIDI, ex. `do#3` / `réb3`) : une
seule notation est conservée par hauteur MIDI — la **dernière définition non
vide** l'emporte (comportement standard d'un dictionnaire Python) — et le
doublon est signalé dans le rapport (« Cas ambigus » : « doublon de hauteur :
… »). Une ligne laissée vide après `=` (`ré2 =`) est ignorée **sans écraser**
une définition précédente. Les collisions de symboles sont calculées sur les
valeurs finales. Une hauteur absente de `regles.txt` —
ou laissée vide — apparaît dans le rapport (« Hauteurs sans symbole ») et est
rendue via `repli` : **`✕`** dans le `regles.txt` réel (chaîne littérale, sans
placeholder), affichée telle quelle dans les paroles et dans le rapport. Les
placeholders `{note}` (nom LilyPond) et `{sci}` (nom scientifique) restent
supportés par le code si la valeur de `repli` les contient (ex.
`repli = ?{note}`) ; ils affichent alors les **vraies
altérations** (`?bes'`, `?fis`…) : l'altération
`ly:pitch-alteration` (exprimée en tons) est convertie en demi-tons
(`alt * 2`) avant rendu. Le rapport liste de son côté les noms réels
(`sib4`, `fa#3`, `sol#4`…).

**Règles par clef** (facultatives) : syntaxe `ClefFa <hauteur> = <valeur>` et
`ClefSol <hauteur> = <valeur>` — préfixe insensible à la casse, espace
optionnel avant l'octave accepté comme pour les hauteurs génériques
(`ClefFa do 4 = x`). La clef active de chaque note est extraite de LilyPond
(glyphe `clefGlyph`, 15e colonne du TSV de `extract_events.ly` : `clefs.G` et
variantes → `sol`, `clefs.F` → `fa`, toute autre clef — clef d'ut, percussion,
tablature — ou clef absente → `""`). À la résolution, la règle de la clef
active est **prioritaire** sur la règle générique de même hauteur ; une note
en clef d'ut ou indéterminée n'utilise que la règle générique. Les espaces
générique / `ClefFa` / `ClefSol` sont **indépendants** : une même hauteur
peut y porter des symboles distincts sans conflit, et un doublon n'est
signalé qu'à l'intérieur d'un même espace (dernière valeur non vide
conservée). Dans un accord, les symboles de tous les espaces confondus
s'affichent du grave vers l'aigu selon la **hauteur MIDI absolue**, quel que
soit l'espace de clef de chaque note (voir `ordre_groupe`). Une valeur vide après `=` est validée puis ignorée sans écraser
la définition précédente ; un préfixe de clef inconnu ou incomplet est rejeté
par `ValueError` avec numéro de ligne. Compatible avec
`--inverser-armure`, les ornements baroques (`note_decalee` conserve la
clef) et les notes d'agrément.

**Ornements baroques** (extensibles : une ligne par ornement) : syntaxe
`ornement.<nom> = <principal> | <suite>` (casse insensible). `<nom>` est le
nom de l'articulation LilyPond remontée par l'extracteur (`trill` pour un
`\trill` ou un début de trille étendue, `prall`, `mordent`, `turn`… ;
articulations portées par les accords comprises). `<principal>` et chaque
élément de `<suite>` sont des **degrés diatoniques relatifs signés** par
rapport à la note écrite (`0` = la note elle-même, `+1` = degré supérieur,
`-1` = degré inférieur, `+2`, `-2`…). La note ornée voit son symbole remplacé
par celui de la hauteur `principal` et la `suite` est rendue en petit exposant
bas (`\lower #0.4 \fontsize #-3 ...`). Le rendu (`formater_groupe`) n'émet un
`\markup \concat { ... }` que lorsqu'au moins un ornement du groupe porte une
`suite` en exposant bas ; sinon la syllabe reste une chaîne simple citée
(ex. `"(j-)"`, `"-"`). La résolution est diatonique selon
l'**armure active** (`keyAlterations`, extraite par voix) et les
**accidentelles déjà vues dans la même mesure** (prioritaires sur l'armure),
avec un garde-fou qui ajuste d'un demi-ton si le décalage ne monte/descend
pas réellement (pas d'unisson). Une **valeur vide après `=` ignore
l'ornement** (`ornement.turn =`). Testé dans `regles.txt` avec
`ornement.trill = +1 | 0 +1 0`, `ornement.prall = +1 | 0 +1 0` et
**`ornement.mordent = 0 | -1 0`** (pincé baroque : la note écrite reste en
principal, puis la note inférieure diatonique — résolue selon l'armure
active et les accidentelles déjà vues dans la même mesure — et le retour
à la note écrite sont rendus en exposant bas). Le rapport
compte les notes ornées, et les hauteurs auxiliaires des ornements entrent
dans « Hauteurs sans symbole » et « Entrées de `regles.txt` jamais utilisées ».

**Paramètres de présentation** (jamais codés en dur dans le script) :

| Clé | Valeurs | Rôle |
|---|---|---|
| `groupe_debut` / `groupe_fin` | ex. `(` / `)` | délimiteurs d'un accord (plus d'une hauteur à l'attaque) en mode `--no-rythme` (affichage horizontal unique) ; **ignorés en mode `--rythme`** (empilement vertical sans parenthèses) |
| `silence` | `⏚` dans le `regles.txt` réel | symbole de silence émis sur les colonnes sans attaque en mode `--rythme` ; valeur vide (`silence =`) pour désactiver l'émission du symbole |
| `ordre_groupe` | `grave_aigu` ou `aigu_grave` (fichier réel : `grave_aigu`) | ordre des symboles dans l'attaque, triés sur la **hauteur MIDI absolue** quel que soit l'espace de clef d'origine (générique / `ClefFa` / `ClefSol`) — en mode `--rythme`, ordre vertical de bas en haut des pistes empilées ; verrouillé par le test de régression `test_groupe_multi_clefs_ordre_global_grave_aigu` |
| `repli` | `✕` dans le `regles.txt` réel | rendu d'une hauteur sans symbole (paroles et rapport « Hauteurs sans symbole ») ; `{note}` = nom LilyPond, `{sci}` = nom scientifique restent des placeholders supportés s'ils figurent dans la valeur |

Exemple : `la3 = é`, `fa3 = ⥣`, `fa5 = ⥥`. Ne pas éditer à la main le fichier
généré : modifier `regles.txt` puis relancer le script.

**Boucle courte avec cache** : l'extraction LilyPond (lente, via
`extract_events.ly`) est mise en cache dans
`%TEMP%\lilycore_paroles_cache\<sha256>.tsv`, clé = contenu de la source
migrée + contenu de `extract_events.ly` + version LilyPond utilisée (et
contenu des `\include` locaux non inlinés). Modifier la partition, l'extracteur
ou la version de LilyPond invalide le cache automatiquement ; `--no-cache`
force une ré-extraction.

## Inversion des symboles selon l'armure (activée par défaut)

Dès que l'armure comporte au moins une altération (`key_alts` non vide), pour
chaque degré altéré à la clé, le symbole de la hauteur altérée par l'armure
et celui de la hauteur naturelle/bécarre du même degré sont échangés, toutes
octaves confondues (ex. en Ré mineur `6:-1/2` : `la#3`/`sib3` → `b` et
`si3` bécarre → `⥤` ; en Do majeur, c'est l'inverse). L'adaptation est
dynamique en cas de changement d'armure en cours de morceau et s'applique
aussi aux ornements et notes d'agrément ; pour les armures à 6–7 altérations,
la composition dans l'ordre canonique des dièses/bémols reste une bijection
sans collision. Activée par défaut partout : API Python
(`inverser_armure: bool = True` dans `formater_groupe`,
`construire_evenements`, `construire_rapport`, `traiter_fichier`,
`executer` ; helper `midi_symbole_armure(midi, key_alts)`), CLI
(`--inverser-armure` / `--no-inverser-armure`, transmis en mode mono-fichier
et en mode lot) et GUI (case « Inverser selon l'armure » cochée par défaut).
Le rapport affiche « Inversion armure : activée/désactivée » et les sections
« Hauteurs sans symbole » / « Entrées de `regles.txt` jamais utilisées »
suivent le MIDI effectif.

## Règles par clef (`ClefFa` / `ClefSol`)

L'extracteur `extract_events.ly` ajoute en **15e colonne** du TSV `NOTE` le
**glyphe de clef actif** (`extract-clef-glyph` : propriété `clefGlyph` lue
sur le contexte `Staff` parent, repli sur le contexte courant ; chaîne vide si
indisponible), puis en **16e colonne (index 15)** l'index optionnel
`staffIndex` (`0`, `1`, …). `extract-staff-engraver` suit les portées par
`\score`, avec association par identité Scheme `hashq` sur l'objet contexte
`Staff` — y compris les `\new Staff` anonymes et les `\change Staff` — et
réinitialisation dans `extract-reset-state!`. Le parseur Python renseigne
`Note.staff_index` et reste **rétrocompatible avec les TSV à 12, 13, 14 ou
15 colonnes** ; le contenu de l'extracteur entre dans la clé SHA-256 du cache
d'extraction (invalidation automatique en cas de modification).

La clef est suivie **en cours de portée** : changements de clef en milieu de
mesure et passages `\change Staff`. `generer_paroles.py` normalise le glyphe
(`normaliser_clef_glyph`) en `Note.clef` : `"sol"` pour `clefs.G` et variantes
(`clefs.GG`, `clefs.tenorG`, suffixes `.g`/`.g1`/`.g2`…), `"fa"` pour
`clefs.F`, `""` pour toute autre clef (clef d'ut `clefs.C`, percussion,
tablature) ou clef absente. La résolution du symbole (`_resoudre_symbole`)
donne toujours la priorité à la règle `ClefFa`/`ClefSol` de la clef active sur
la règle générique ; `staffIndex` ne modifie pas cette résolution, mais sert au
classement visuel des bandes décrit ci-dessous.

### Symboles de clef colorés (option `symboles_clef`, activée par défaut)

Lorsque le symbole principal provient d'une règle `ClefFa`/`ClefSol` et que
l'autre clef définit aussi un symbole pour la même hauteur, le rendu
`\lyricmode` colore le symbole courant et son exposant en bordeaux foncé avec
`\with-color #(rgb-color 0.42 0.06 0.10)` ; le symbole de l'autre clef est placé
après `\super` dans `\concat`. Par exemple, avec :

```
la3 = g
ClefFa la3 = u
ClefSol la3 = k
```

un `la3` en clef de fa produit
`\markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "u" \super "k" }`,
et en clef de sol
`\markup \with-color #(rgb-color 0.42 0.06 0.10) \concat { "k" \super "u" }`.
Le `la3` générique reste `"g"`. Si l'autre clef ne définit pas cette hauteur,
ni couleur ni exposant ne sont ajoutés.

L'option s'applique en affichage classique (`--no-rythme`) comme en mode rythme
(`--rythme`), ainsi qu'aux groupes, ornements et notes d'agrément. Elle est
disponible par l'API Python `symboles_clef: bool = True` sur `formater_groupe`,
`construire_evenements`, `traiter_fichier` et `executer`, par les options CLI
`--symboles-clef` / `--no-symboles-clef`, et par la case GUI « Symboles de clef
colorés (autre clef en exposant) », cochée par défaut. La désactivation supprime
uniquement la couleur et l'exposant : le rendu historique est identique. La
priorité des règles par clef, la résolution de la clef active, l'inversion selon
l'armure et le classement des bandes rythmiques restent inchangés.

## Installation unique LilyPond 2.26.0+ (Guile 3.0)

- **Résolution automatique unique** (`resoudre_lilypond()`, mise en cache) :
  1. variable d'environnement `LILYPOND_BIN` (chemin vers le binaire
     `lilypond[.exe]`, un dossier, ou un dossier `bin/`) — erreur explicite si
     introuvable, inutilisable ou version `< 2.26` ;
  2. `PATH` — seules les versions `>= 2.26.0` sont retenues, une version
     ancienne (ex. 2.24.4) est ignorée au profit des replis ;
  3. sous Linux, `~/tools/lilypond-*/bin/lilypond` — version réelle de chaque
     binaire sondée, la plus récente `>= 2.26` est retenue ; son `convert-ly`
     du même répertoire `bin/` est associé ;
  4. registre Frescobaldi
     (`HKCU\Software\frescobaldi\frescobaldi\lilypondinfo`) et emplacements
     d'installation standards Windows (Frescobaldi, WinGet, Program Files).
  Erreur explicite si aucune installation `>= 2.26` n'est trouvée, avec le
  détail des versions trop anciennes rencontrées.
- **Compilation manuelle sous Linux** : si `/usr/bin/lilypond` reste 2.24.4,
  utilisez explicitement le binaire 2.26+ installé sous `~/tools` (par ex.
  `~/tools/lilypond-2.26.0/bin/lilypond -o /tmp/prelude2
  docs/exemple/prelude2-lilycore.ly`) ; la 2.24 refuse le format généré
  (`vertical-skylines`).
- **`convert-ly` associé** (`resoudre_convert_ly()`) : priorité au script
  Python embarqué (`convert-ly.py` avec le `python.exe` du même dossier), puis
  aux lanceurs natifs (`convert-ly.exe/.bat/.cmd`), puis au `convert-ly` du
  `PATH` ; erreur explicite si introuvable.
- **Interface graphique** : plus de sélecteur LilyPond ; la barre d'état
  affiche « LilyPond 2.26.0 » (ou la version résolue) ou « LilyPond 2.26.0
  introuvable (compilation impossible) ».
- **CLI** : plus d'option `--lilypond` ; si LilyPond 2.26.0 refuse la partition
  comme trop récente, le diagnostic est explicite (« Programme plus qu'obsolète
  » / « Program too old », version utilisée, version requise) et invite à
  ramener le `\version` de la partition à 2.26.0.

## Migration automatique `convert-ly` (en amont, copie de travail uniquement)

Toute partition est migrée vers LilyPond 2.26.0 **en copie de travail** :
la source `.ly` et les fichiers `.ily` inclus sur disque ne sont jamais
modifiés.

- Partitions déjà `>= 2.26.0` : aucune conversion lancée (le rapport affiche
  « Migration : déjà 2.26.0 (aucune conversion) »).
- Partitions `< 2.26.0` avec `\version` : migrées automatiquement par
  `convert-ly --from=<version>` avant l'extraction et la génération du
  `-lilycore.ly`.
- Partitions sans `\version` : heuristique prudente de détection de syntaxe
  pré-2.18 / pré-2.26 (en particulier, un `\relative { ... }` nu de 2.18+ est
  préservé sans insertion destructive de `c'`) ; si l'extraction initiale
  échoue malgré tout, un **repli automatique unique** relance la migration
  via `convert-ly` avec une version de départ conservatrice (2.14.0, ou 2.18.0
  si `\relative` nu détecté).
- Partitions multi-fichiers `\include` : résolution **récursive** des
  inclusions locales (fichier courant puis racine ; commentaires ignorés ;
  inclusions natives LilyPond type `italiano.ly` non résolues localement =
  ignorées ; garde contre les cycles). Les fichiers inclus sans `\version`
  héritent de la version du parent. Les inclusions modifiées par `convert-ly`
  sont **inlinées** dans le `-lilycore.ly` (les `.ily` d'origine restent
  intacts) afin que le résultat compile tel quel sous 2.26.0 / Frescobaldi.
- Avertissements `Not smart enough to convert` et conversions partielles
  (`FatalConversionError`, `[PARTIELLE]`) : **non bloquants** tant que
  LilyPond 2.26.0 compile ; ils sont filtrés du bruit de progression, rapportés
  dans la ligne `Migration : …` du rapport et dans une section
  `--- Avertissements convert-ly ---`, et préfixés au message d'erreur si
  LilyPond échoue ensuite (« Diagnostic de migration (convert-ly) : … »).

## Robustesse musique baroque (validée N2)

- Signatures variées gérées : `3/8`, `6/8`, `2/2`, `3/2`, `5/4` ; mesures
  irrégulières ; `\cadenzaOn` / `\cadenzaOff` (la localisation retombe sur
  « hors mesure » sans division par zéro).
- Unissons simultanés entre les deux mains : une seule attaque, tenue
  jusqu'au relâchement de la plus longue des deux mains.
- Notes d'agrément synchronisées exactement (`\grace`, `\acciaccatura`,
  `\appoggiatura`, `\afterGrace`) : en mode masqué (défaut), durée totale
  exacte `-g_0` couverte par `\grace { \skip … }` — jamais la somme des durées
  individuelles, qui double compterait les grâces polyphoniques chevauchantes ;
  en mode affiché (`--agrements`), durées exactes obtenues par écart entre
  décalages de grâces. Une grace précédant un silence, une note liée ou
  placée dans un `\afterGrace` est prise en charge.
- Ornements baroques extraits par voix (`step-notes`/`step-arts` isolés par
  contexte `Voice`, jamais mélangés entre voix) : `articulation-event`,
  début de trille étendue (`trill-span-event` START → `trill`), articulations
  portées par les notes d'accord, et armure active (`keyAlterations`)
  transmise pour la résolution diatonique (`note_decalee`).
- Un `|` exactement sur chaque barre de mesure de la source.
- Partitions sans bloc `\lyricmode` (ex. `sad paven.ly` issu de
  `musicxml2ly`, `prelude2.ly`, `prelude8.ly`, `GrandStaff`, portée unique) :
  `\new Lyrics { \parolesAuto }` injecté dans le `\score` selon les règles de
  placement décrites plus haut ; idempotence vérifiée octet par octet
  (SHA-256 identique au 2e passage, `allemande.ly` conserve son `\new Lyrics`
  unique).

## Annotations visuelles sur la ligne `Lyrics` — présentation rythmique « mini piano-roll » (validée N1, LilyPond 2.26.0 — bandes `fa`/`sol`, séparatrice uniquement en bi-bande)

Le module **`annotations_paroles.py`** est le socle modulaire d'annotations
visuelles sur la ligne `Lyrics` :
`OptionsAnnotations`, `ItemGroupe`, `ElementRythme`, `BarreRythme`,
`SilenceRythme`, `ResultatRythme`, registre `REGISTRE_COUCHES` et préambule
Scheme `lc-lyric-annotations-engraver` encadré par
`% === LILYCORE_ANNOTATIONS_DEBUT ===` /
`% === LILYCORE_ANNOTATIONS_FIN ===`.

- Couche **`rythme`** (activée par défaut) : présentation graphique rythmique
  unifiée (« mini piano-roll ») tracée directement sur la ligne `Lyrics` :
  - **Empilement vertical strict** de toutes les notes simultanées d'une
    attaque (Option 2A), **sans aucune parenthèse**, dans l'ordre
    `ordre_groupe` (`grave_aigu` de bas en haut par défaut) ; pas vertical
    `DY_RYTHME = 3.2` staff-spaces, rendu par
    `\markup \overlay { \raise #<y-piste> <symbole> ... }`.
  - **Pistes dynamiques** calculées par composante connexe via un DAG
    d'intervalles chevauchants (plus long chemin, algorithme de Kahn) :
    zéro collision, ordre vertical grave→aigu strict.
  - **Deux bandes `fa`/`sol`, classées par `\score`** : `_classer_bandes_score`
    calcule `Note.bande` à partir de `Note.staff_index`. Si le score contient
    au moins deux index distincts, la portée la plus haute dans l'ordre
    syntaxique (`min(staff_index)`, généralement `0`) alimente la bande haute
    `"sol"` et les portées inférieures la bande basse `"fa"`, **indépendamment
    de la clef** (clefs soprano, alto ou d'ut comprises) et en suivant
    `\change Staff`. Pour un unisson inter-portées, `"sol"` prévaut si au moins
    une note appartient à la bande haute. Avec zéro ou un index distinct
    (mono-portée, ancien TSV ou appel direct sans `staff_index`), le repli est
    `note.clef == "sol"` → `"sol"`, sinon `"fa"`. Cette classification ne
    change ni `normaliser_clef_glyph` ni la résolution `ClefFa`/`ClefSol`, qui
    restent basées sur la clef active. L'allocation DAG des pistes par
    composante connexe est calculée **indépendamment dans chaque bande** (les
    pistes repartent de 0 dans chacune) ; `DY_RYTHME = 3.2` et `ordre_groupe`
    sont inchangés à l'intérieur des bandes.
  - **Séparatrice pointillée vectorielle, uniquement en bi-bande** :
    `generer_paroles.py` émet une seule fois `\lcBiBande` dans `parolesAuto`
    lorsque les bandes `"fa"` et `"sol"` coexistent dans le score. Côté Scheme,
    `separator-enabled` conditionne la création du spanner : **aucune barre
    séparatrice n'est tracée sur un score mono-bande**. Lorsqu'elle est active,
    la séparatrice est un trait horizontal pointillé fin **vectoriel** (segments
    `make-line-stencil`, pas de glyphes), gris moyen `0.45`, d'épaisseur
    `0.7 × line-thickness`, avec tirets de `0.10` staff-space espacés de `0.45`.
    Elle est continue sur la largeur de chaque système, cassée aux sauts de
    ligne/page et reprise sur le système suivant (`HorizontalBracket`), à
    hauteur fixe par système mais variable selon ses pistes `fa`. Elle est
    **centrée entre l'encre haute réservée de la piste `fa` la plus haute et
    l'encre basse réservée de la piste `sol` la plus basse**. Les hauteurs
    réservées sont `LC_INK_ABOVE = 2.0` et `LC_INK_BELOW = 0.85` staff-spaces.
    Chaque colonne émet `\lcFaMax #<m>` ; `lc-rhythm-system-fa-max` déduit après
    découpage le maximum de pistes `fa` du système (`m = max(1, fa-max)` via
    `lc-rhythm-effective-fa-max`) et `lc-rhythm-separator-stencil` trace la
    ligne. `SEP_RYTHME_GAP = 1.4` décale la bande `sol`, appliquée par
    `LyricText.stencil` aux symboles `sol`, rappels après `\break`, silences et
    barres de tenue. Avant découpage, la hauteur utilise les pistes `fa`
    mémorisées pour le symbole, avec repli sur le maximum connu. Après le saut
    de ligne, `LyricText.after-line-breaking` =
    `#lc-rhythm-lyric-after-line-breaking` **recalcule le stencil de la bande
    haute avec le `fa-max` réel du système**, évitant les chevauchements avec la
    séparatrice sur les systèmes polyphoniques à nombre de pistes `fa` variable.
  - **Barre horizontale fine grise** (`\lcBarStart` / `\lcBarStop`, couche
    Scheme de `lc-lyric-annotations-engraver`) derrière chaque note
    enjambant au moins une attaque suivante — toutes tenues confondues
    (liaisons `~` et durées longues ; **sans** barre sur une liaison `~`
    sans attaque intermédiaire) ; tronquée en cas de ré-attaque d'unisson
    sur le même symbole, démarrant après un éventuel exposant bas
    d'ornement, et s'arrêtant juste avant la colonne d'attaque suivante ou
    le symbole de silence de fin.
  - **Symbole de silence** (`silence = ⏚` dans `regles.txt`) émis uniquement
    sur les colonnes sans attaque : silence général (y compris début
    `t = 0` et fin de partition — un seul `⏚` par intervalle continu, centré
    sur la hauteur des barres entrantes, ou sur la dernière piste fa si le
    centre tombe dans l'interstice de séparation, à `y = 0` sans barre
    entrante ; émis via `\lcSilenceBoth` quand il alimente les deux bandes)
    et fin de piste(s) dans le vide temporel (silence partiel évalué
    **indépendamment par bande** : `⏚` sur la piste qui se termine, ou un
    unique `⏚` centré entre pistes contiguës de la même bande terminant
    ensemble).
  - **Saut de ligne `\break`** : reprise de la barre en marge gauche
    précédée d'un rappel discret grisé (`\fontsize #-2`) du symbole
    principal ; une barre finissant sur une barre de mesure au `\break` ne
    déborde pas sur la ligne suivante.
- Mode **`--no-rythme`** : repli sur l'affichage classique en ligne
  horizontale unique avec `groupe_debut`/`groupe_fin` ; aucun symbole de
  silence, aucun marqueur `\lcBarStart`/`\lcBarStop`/`\lcFaMax`/`\lcBand`/
  `\lcBiBande` / `\lcSilenceBoth` (donc aucune séparatrice pointillée), aucun bloc Scheme
  d'annotations dans le fichier généré (nettoyage idempotent à la
  régénération).
- Points d'entrée : CLI `--rythme` / `--no-rythme` (défaut : activé) ;
  GUI case « Indications rythmiques (pistes et barres) » (`rythme_var`,
  cochée par défaut) ; API Python `rythme: bool = True` et
  `options_annotations: OptionsAnnotations | None = None` sur
  `construire_evenements`, `traiter_fichier`, `executer` ;
  `rythme: bool = True` sur `construire_rapport`.
- Rapport console : ligne `Indications rythmiques : activées (N barre(s),
  P piste(s) max, S silence(s))` ou `Indications rythmiques : désactivées`
  (agrégée en multi-`\score`).
- Validation N1 du correctif fa/sol : `pytest lilypond/tests/` →
  **297 passed, 2 skipped**, avec **3 échecs préexistants hors périmètre** dus
  à des changements antérieurs de `regles.txt`. Compilation LilyPond 2.26.0
  réussie (`exit=0`) sur `allemande`, `prelude2`, `prelude8`, `sad paven` et
  Froberger ; vérifications SVG sur `prelude2`, `prelude8`, `allemande` et un
  cas mono-bande.

## Utiliser le résultat dans Frescobaldi

Ouvrir `lilypond/docs/exemple/allemande-lilycore.ly` dans Frescobaldi et lancer
la compilation usuelle (le PDF `allemande-lilycore.pdf` est aussi produit
directement par le script) : les symboles apparaissent entre les deux portées
du `PianoStaff`, alignés sur les attaques de la main droite. Pour une autre
partition, lancer le script sur son `.ly` puis ouvrir le `<nom>-lilycore.ly`
généré.

## Fichiers du scope

   - `annotations_paroles.py` : socle modulaire d'annotations visuelles sur la
     ligne `Lyrics` (`OptionsAnnotations`, `ItemGroupe`, `ElementRythme`,
     `BarreRythme`, `SilenceRythme`, `ResultatRythme`, registre
     `REGISTRE_COUCHES`, préambule Scheme `lc-lyric-annotations-engraver`
     entre marqueurs `% === LILYCORE_ANNOTATIONS_DEBUT/FIN ===`) ;
     `ItemGroupe.autre_clef` et `expression_symbole_autre_clef` portent le
     markup bordeaux foncé `rgb-color 0.42 0.06 0.10` avec l'autre clef en
     `\super`, utilisé en modes classique et rythme ; couche
     « rythme » activée par défaut : mini piano-roll (empilement vertical
     strict sans parenthèses, pas `DY_RYTHME = 3.2`, pistes par DAG de
     composantes connexes calculées indépendamment par bande — `fa` en
     bas, `sol` en haut —, séparatrice vectorielle par système uniquement
     lorsque `\lcBiBande` signale la coexistence des deux bandes, via
     `\lcFaMax` / `\lcBand` / `\lcSilenceBoth` /
     `lc-rhythm-separator-stencil` / `SEP_RYTHME_GAP = 1.4`, avec recalcul
     `LyricText.after-line-breaking` selon le `fa-max` réel du système,
     barres `\lcBarStart`/`\lcBarStop` portant leur
     bande, symboles de silence `⏚`, rappel grisé `\fontsize #-2` après
     `\break`) ; en mode
     `--no-rythme`, aucun marqueur ni bloc Scheme injecté, ancien bloc
     retiré à la régénération — voir « Annotations visuelles sur la ligne
     `Lyrics` ».
 - `generer_paroles.py` : outil CLI (extraction, règles, génération, compile ;
  mono-fichier et lot, `collecter_partitions`, `traiter_fichier`) + résolution
  unique de LilyPond 2.26.0+ (`BinaireLilyPond`, `resoudre_lilypond`,
  `resoudre_convert_ly`, variable `LILYPOND_BIN` ; plus d'option
  `--lilypond`) + migration automatique `convert-ly` en copie de travail
  (`migrer_partition`, `ResultatMigration`, inclusions `\include` récursives,
  heuristique de version sans `\version`, repli unique) +
  injection idempotente de `\new Lyrics { \parolesAuto }` dans le `\score`
  (placement : entre les portées d'un `PianoStaff`/`GrandStaff`, premier
  bloc `<< ... >>`, ou enveloppement d'une portée unique) + option
  `inverser_armure` (défaut activé ; `--inverser-armure` /
   `--no-inverser-armure`, `midi_symbole_armure`) + support multi-`\score`
   (marqueurs `SCORE` du TSV, `Extraction.scores` /
   `Extraction.extractions_scores`, `nom_variable_score` → `parolesAutoA`,
   `parolesAutoB`…, `_trouver_scores_imprimables` excluant les `\score`
   MIDI seuls et ceux des `\markup`, placement top-level avant le `\score`
   ou groupé avant le `\book`/`\bookpart`, idempotent octet par octet,
   rapport multi-mouvements avec `mouvement k, mesure …`) + synchronisation
    exacte des notes d'agrément (`\grace`/`\acciaccatura`/`\appoggiatura`/
    `\afterGrace` : `-g_0` total en mode masqué, durées exactes par écart de
      décalages en mode `--agrements`) + option `rythme` (défaut activé ;
     `--rythme` / `--no-rythme`, `options_annotations` — couche
     « rythme » d'`annotations_paroles.py`, lecture de `Note.staff_index`,
     classement `Note.bande` par `_classer_bandes_score`, émission de
     `\lcFaMax #<m>` sur chaque colonne et de `\lcBiBande` une seule fois
     si les deux bandes coexistent, voir section dédiée) + option
     `symboles_clef` (défaut activé ; `--symboles-clef` /
     `--no-symboles-clef`, symbole courant bordeaux foncé et autre clef en
     `\super` lorsque les deux règles existent, modes classique et rythme,
     désactivation au rendu historique identique).
- `interface_paroles.py` : interface graphique bureau (`tkinter`/`ttk` +
  `GestionnaireDropWin32` sous Windows : `WM_DROPFILES` via
  `SetWindowSubclass` + file `queue.Queue` lue par `root.after`, zéro appel
  `_tkinter` dans le callback Win32 ; `GestionnaireDropTkinterDnD` optionnel
  hors Windows via `tkinterdnd2`, repli sans dépendance) : sélecteur intégré
  `DialogueSelection` (navigation, filtre `.ly`, dernier dossier mémorisé),
  glisser-déposer de fichiers/dossiers, mode lot, options dont « Symboles de
  clef colorés (autre clef en exposant) » (cochée par défaut, transmise comme
  `symboles_clef`), rapport détaillé avec position de lecture conservée,
  ouverture du PDF/dossier ; barre d'état
  « LilyPond 2.26.0 » / « introuvable (compilation impossible) » — aucun
  sélecteur LilyPond.
- `lilycore_gui.bat` : unique lanceur graphique Windows (double-clic sans
  console, ou glisser-déposer de fichiers/dossiers sur l'icône, chemins avec
  espaces acceptés) : appelle `interface_paroles.py` via `pythonw`, repli
  `python`.
- `lilycore_gui.sh` : unique lanceur graphique Linux (exécutable `chmod +x`,
  équivalent du `.bat`) : vérifie `python3` et `tkinter`, puis lance
  `python3 interface_paroles.py "$@"` détaché (`nohup`, journal
  `${XDG_STATE_HOME:-$HOME/.local/state}/lilycore_gui.log` ou
  `/tmp/lilycore_gui.log`) et transmet les fichiers/dossiers en arguments
  (chemins avec espaces acceptés).
 - `extract_events.ly` : extracteur LilyPond des événements musicaux,
   cible exclusive LilyPond 2.26.0+ / Guile 3.0 (plus de compatibilité
   2.24 / Guile 2.2 : `ly:duration->number` renvoie un rationnel exact,
   `timeSignature` lu comme paire (num . den), `measureLength` rationnel ;
   lecture défensive des propriétés de Timing avec gardes `ly:moment?`,
   résolution unique des liaisons au `finalize` de `extract-score-engraver`) ;
   par voix : `step-notes`/`step-arts` isolés par
   `Voice`, `articulation-event`, `trill-span-event` START → `trill`,
    articulations d'accords, `keyAlterations`, glyphe de clef actif
    (`clefGlyph` en 15e colonne TSV de `NOTE`) et index de portée
    (`staffIndex` en 16e colonne, index 15). `extract-staff-engraver` associe
    les index aux objets contexte `Staff` par identité Scheme `hashq` (portées
    anonymes et `\change Staff` compris), avec réinitialisation par score dans
    `extract-reset-state!` ; rétrocompatibilité des TSV à 12/13/14/15 colonnes.
    Format TSV étendu multi-`\score` : `VERSION\t<ver>` écrit par le 1er score
    (mode `"w"`) puis `SCORE\t<index>` par `\score` imprimable (ajout mode `"a"`),
    remise à zéro complète de l'état par score (`extract-voice-serial` et suivi
    des `Staff` inclus) et liaisons résolues isolément par mouvement.
  - `regles.txt` : liste chromatique `la1..do6` (52 demi-tons ; 48 symboles
    définis — `la1`/`la#1`/`si1` commentés, `do4` uniquement en
     `ClefFa`/`ClefSol`, ces hauteurs rendent le repli `✕`) + paramètres de
     présentation (`repli = ✕`, `ordre_groupe = grave_aigu`,
     `silence = ⏚` — symbole de silence du mode `--rythme`, vide pour
     désactiver ; `groupe_debut = (` / `groupe_fin = )` utilisés uniquement
     en mode `--no-rythme`) + règles
    `ornement.<nom>`
    (`ornement.trill = +1 | 0 +1 0`, `ornement.prall = +1 | 0 +1 0`,
    `ornement.mordent = 0 | -1 0`) + règles par clef optionnelles
    `ClefFa <hauteur> = …` / `ClefSol <hauteur> = …` (espace avant l'octave
    accepté : `do 4`).
      - `tests/test_generer_paroles.py` + `tests/test_interface_paroles.py` :
        validation N1 du 2026-12-27 via `pytest lilypond/tests/` :
        **304 passed, 2 skipped**, avec **3 échecs préexistants** liés à
        `regles.txt` (non modifié). Les tests couvrent notamment le rendu
        `la3` dans les deux sens fa/sol, la couleur et `\super`, l'absence de
        l'autre clef, les groupes, ornements et notes d'agrément, les modes
        classique et rythme, ainsi que la transmission CLI/GUI. Compilations
        LilyPond 2.26.0 réelles (`exit=0`) dans les deux modes ; sortie avec
        l'option désactivée identique à HEAD.
- `docs/exemple/allemande.ly` + `allemande-lilycore.ly` (+ PDF) : exemple de
  référence. `docs/exemple/allemande.pdf` reste suivi malgré le `.gitignore`.
- `.gitignore` : ignore `*.pdf`, `*.mid`, `*.midi`, `*.ps`, `__pycache__/`,
  `*.py[cod]`, `.pytest_cache/` (avec `!docs/exemple/allemande.pdf` conservé).
- `TODO.md` : évolutions reportées pour les prochaines itérations.

## Limites connues (contournement exploratoire validé par l'humain)

- `regles.txt` est **autonome par hauteur** : contournement exploratoire
  validé par l'humain de la lecture du contrat cible `bridge/` (table
  `0..45 ↔ 1..84`) + `clavicore/firmware/clavier/src/keymap.c` ; la table
  géométrique et le keymap musical ne sont pas encore lus automatiquement
  (point 1 de `TODO.md`).
- Le rapport console localise les événements en supposant 4 temps par ronde
  (affichage du 1er emplacement uniquement ; sans impact sur les paroles ni
  les durées).
 - Une source sans `\version` est migrée par une heuristique prudente
   (motifs pré-2.18 / pré-2.26 → version de départ estimée 2.14.0 ou
   2.18.0, sans jamais appliquer de règle destructive par défaut ; un
   `\relative { ... }` nu est préservée) ; si l'extraction échoue, un repli
   unique re-tente `convert-ly` avec une version de départ conservatrice
   (2.18.0 si `\relative` nu, 2.14.0 sinon). Les blocs Scheme anciens non
   convertibles automatiquement (`Not smart enough to convert …`, conversion
   marquée `[PARTIELLE]`) sont signalés dans le rapport et dans les
   diagnostics d'erreur, sans bloquer le traitement.
- Le PDF généré peut occuper plus de pages que la source à cause de la densité
  horizontale des paroles sur toute la pièce.
