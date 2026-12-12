# BÂTIR EMPIRE — Studio board v1

## Objectif du prochain vertical slice
Faire vivre une journée complète au siège et dans le quartier : le joueur dirige l'entreprise, les employés suivent leurs routines, et le joueur peut quitter le siège pour se déplacer en ville.

## Références de production
- Bible artistique : `docs/ART_DIRECTION.md`
- Registre des assets : `assets/ASSET_REGISTER.csv`
- Adaptateur d'animations : `scripts/character_animation_driver.gd`
- Moteur : Godot 4.x, rendu GL Compatibility, cible Android paysage.

## Tâches et critères d'acceptation

| ID | Priorité | Tâche | Critère de sortie | État |
|---|---|---|---|---|
| GAME-CHAR-01 | P0 | Adaptateur d'animations humanoïdes | Résout Idle/Walk/Run/Sit/Work/Talk et conserve le fallback procédural | Implémenté; tests automatisés ajoutés |
| GAME-CHAR-02 | P1 | Choisir un modèle humanoïde original | Licence et source documentées; proportions 1,7–1,9 m; pivot au sol; silhouette lisible | À produire/sourcer |
| GAME-CHAR-03 | P1 | Retargeter les clips communs | Idle, Walk, Run, Sit, Work, Talk sans glissement du pivot ni torsion visible | Bloqué par GAME-CHAR-02 |
| GAME-CITY-01 | P1 | Vertical slice quartier | Siège, avenue commerçante, café et concessionnaire cohérents en matériaux et échelle | Procédural actuel; amélioration à venir |
| GAME-MOBILE-01 | P0 | Vérifier le build Android | APK exporté et signature vérifiée en CI; installation réelle sur appareil à confirmer | APK CI exporté; appareil non testé |
| GAME-MOBILE-02 | P1 | Mesurer performances Android | FPS, temps de frame, mémoire et densité PNJ sur téléphone bas/milieu de gamme | À mesurer sur appareil |

## Pipeline obligatoire des personnages
1. Conserver les fichiers sources dans `assets/source/characters/`; placer les GLB optimisés dans `assets/characters/`.
2. Unités en mètres, axe vertical Y, personnage debout, origine au centre des pieds.
3. Squelette humanoïde cohérent; vérifier les noms des os et les orientations avant retargeting.
4. Clips en boucle pour Idle/Walk/Run; clips ponctuels ou boucles propres pour Sit/Work/Talk.
5. Noms de clips compatibles avec les alias de `CharacterAnimationDriver` : Idle, Walk/Walk_Cycle, Run, Sit, Work/Typing, Talk/Conversation.
6. Pas de textures 4K pour les personnages secondaires; viser 1K pour le dirigeant, 512 px pour PNJ, atlas partagés si possible.
7. Vérifier normales, UV, matériaux, poids d'armature, clipping, pieds, mains, transitions et coût GPU.
8. Tester un seul personnage dans le bureau et la ville avant toute duplication.

## Gate de validation
- Import Godot sans erreur de script.
- Test automatisé de résolution des animations et du fallback procédural.
- Lancement de la scène principale en headless.
- Export Android réussi et signature APK vérifiée en CI.
- Revue visuelle et test de performance sur téléphone restent des étapes distinctes; une compilation ne les remplace pas.

## État honnête
Les personnages actuellement visibles restent des modèles procéduraux à primitives. Le code accepte maintenant un AnimationPlayer sur un futur modèle riggé, mais aucun modèle humanoïde externe ou généré n'a encore été intégré.
