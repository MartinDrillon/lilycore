# TODO — `@lilypond` (prototype paroles automatiques)

Points reportés pour les prochaines itérations, par ordre de priorité.

1. **Raccordement aux sources de vérité MetaClavicore** : lire la table
   géométrique `bridge/` (`0..45 ↔ 1..84`) et le keymap musical
   `clavicore/firmware/clavier/src/keymap.c` au lieu de `regles.txt`
   autonome ; définir la gestion des notes hors des 46 touches.
2. **Règle de doublons de hauteur** : la dernière définition non vide l'emporte
   et le doublon est signalé dans le rapport ; affiner cette règle si un besoin
   d'affichage différencié des enharmoniques se présente (voir aussi le point 7).
3. **Notes tenues longues — RÉALISÉ (N1)** par la couche « rythme » : barre
   horizontale fine grise derrière chaque note enjambant une attaque suivante.
4. **Accords et densité** : accords à 3+ notes, groupes denses, réglage de la
   taille de police `LyricText`, pagination 1 page vs 2 pages. Empilement
   vertical RÉALISÉ (N1) en mode `--rythme` : pas vertical 2.4 staff-spaces.
5. **Rythmes complexes** : validation sur des partitions réelles contenant des
   triolets / sextolets croisés entre les deux mains.
6. **Unisson chevauchant décalé** : une main ré-attaque une hauteur encore
   tenue par l'autre main ; alignement à confirmer avec le comportement réel du
   Clavicore.
7. **Enharmoniques** : distinction éventuelle à l'affichage (les hauteurs sont
   aujourd'hui unifiées par demi-ton MIDI).
8. **Frescobaldi** : intégration éventuelle comme outil externe ou raccourci.
9. **Cosmétique du sélecteur intégré** : en mode dossier, le message d'état
   affiche « N dossier(s), 0 fichier(s). » alors que les fichiers ne sont pas
   listés dans ce mode ; harmoniser le libellé ou le compteur (point non
   bloquant signalé lors de la validation N1 du 2026-12-26).
