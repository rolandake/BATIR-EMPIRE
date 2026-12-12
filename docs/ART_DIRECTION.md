# BÂTIR EMPIRE — Bible artistique v1

## Direction retenue

Simulation de gestion entrepreneuriale et de vie quotidienne dans une ville africaine contemporaine fictive (2027). Le joueur incarne le dirigeant : il prend les décisions, tandis que les personnages exécutent leurs routines de façon autonome.

### Trois piliers visuels
1. **Ville contemporaine crédible** — architecture urbaine moderne, commerces de proximité, voirie lisible, végétation et espaces publics cohérents.
2. **Personnages expressifs et identifiables** — silhouettes variées, tenues adaptées aux métiers, regards et gestes lisibles, animations différenciées.
3. **Lisibilité de simulation** — caméra trois-quarts, interactions clairement repérables, interface sobre et contrastée, aucun décor qui masque les actions.

## Palette et matériaux
- Architecture : béton clair, pierre minérale, aluminium anthracite et verre bleu-gris.
- Espace public : asphalte gris profond, trottoirs minéraux, végétation vert olive.
- Entreprise : anthracite, bronze/or doux et accents orange sécurité sur les chantiers.
- Personnages : vêtements aux teintes distinctes; EPI haute visibilité et casques sur les métiers de chantier.
- Matériaux 3D : PBR lorsque des assets externes seront intégrés; roughness réaliste, métal réservé aux surfaces métalliques, transparence limitée au vitrage.

## Règles de production 3D
- Moteur : Godot 4.x, rendu mobile GL Compatibility.
- Format d'échange privilégié : GLB/glTF.
- Échelle : 1 unité Godot = 1 mètre; personnages autour de 1,7–1,9 m.
- Origines/pivots : au sol, centrés sous les personnages; pivots aux charnières pour portes et articulations.
- Personnages : squelette humanoïde réutilisable, animations Idle/Walk/Run/Sit/Work/Talk; transitions douces; pas de clips propriétaires à un seul personnage.
- Textures : viser 1K pour personnages principaux, 512 px pour personnages secondaires et éléments urbains répétés; réduire davantage sur appareils modestes.
- LOD : variantes simplifiées pour les bâtiments et PNJ éloignés; limiter les matériaux uniques et les lumières avec ombres.
- Collisions : capsules simples pour personnages; collisions primitives pour bâtiments et mobilier.
- Caméra : conserver la lecture du personnage et de l'objectif; éviter les mouvements brusques et les zooms excessifs.

## Plan de production par priorité

### P0 — Prototype actuel (procédural)
- Personnages, mobilier, véhicules et bâtiments procéduraux.
- Déplacements automatiques par points de passage.
- Gestes de travail, marche, assise et interactions.
- Optimisations mobiles déjà appliquées : cache matériaux, réduction de fréquence pour certaines animations secondaires et ombres moins coûteuses en ville.

### P1 — Vertical slice personnages
- Remplacer progressivement le dirigeant par un modèle humanoïde original riggé.
- Ajouter un squelette humanoïde commun et retargetable.
- Produire au minimum Idle, Walk, Sit, Talk et Work.
- Conserver une variante basse consommation pour Android.
- Vérifier silhouette, proportions, animations et lisibilité dans le bureau et la ville avant de remplacer les personnages procéduraux.

### P2 — Environnements
- Remplacer par étapes les blocs urbains les plus visibles : siège, avenue commerçante, café et concessionnaire.
- Ajouter des façades modulaires, enseignes, mobilier urbain et végétation avec atlas de textures.
- Préserver les zones fonctionnelles et les repères de navigation existants.

### P3 — Qualité et optimisation
- Profiler sur un téléphone Android réel bas/milieu de gamme.
- Mesurer FPS, temps de frame, mémoire GPU et temps de chargement.
- Définir les niveaux de qualité (Bas/Équilibré/Élevé) et la densité PNJ adaptative.
- Capturer des preuves visuelles avant/après dans les mêmes scènes et à la même résolution.

## Garde-fous
- Ne pas reproduire les personnages, véhicules, bâtiments, interfaces, musiques ou éléments identifiables d'une franchise commerciale.
- Pour chaque asset externe, vérifier la licence de cet asset précis et conserver URL, auteur, licence et attribution.
- Pour chaque asset généré, noter l'outil, la date, les paramètres essentiels et les fichiers source.
- Ne pas déclarer un rendu « réaliste » ou « niveau Sims » avant intégration, inspection en scène et tests sur appareil cible.
- Les plans 2D/3D du jeu restent conceptuels et ne remplacent pas des plans d'exécution ou des études techniques.
