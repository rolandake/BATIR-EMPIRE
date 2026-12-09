# Prototype jouable — création, recrutement et appels d'offres

## Inclus
- Choix entre les modes Carrière et Libre.
- Création du dirigeant, choix d'une spécialité BTP et nom de l'entreprise.
- En Carrière : capital initial de 2,5 M et choix d'un prêt de 0, 2 M ou 5 M.
- En Libre : capital initial de 25 M, sans dette initiale.
- Tableau de bord : trésorerie, dette, effectif, masse salariale prévisionnelle et réputation.
- Quatre CV fictifs consultables ; recrutement sans doublon et sauvegarde de l'équipe.
- Trois marchés fictifs : rénovation scolaire (18 M), voie urbaine (42 M) et centre de santé (65 M).
- Consultation des dossiers, choix d'un prix de 85 % à 105 % du budget estimatif, aperçu actualisé du montant, puis comparaison d'une note technique et financière avec un concurrent simulé.
- Résultats des appels d'offres, montants soumis, scores et réputation sauvegardés localement.
- Reprise de partie avec restauration du profil, de l'équipe et de l'historique des offres.

## Convention monétaire
- k = milliers ; M = millions ; Md = milliards.
- Exemples : 280 000 = 280 k ; 2 500 000 = 2,5 M ; 1 000 000 000 = 1 Md.
- Les données restent stockées en unités FCFA ; seule la présentation est abrégée.

## Limites connues
- Les salaires sont des charges mensuelles prévisionnelles ; aucun cycle de paie ni débit automatique n'est simulé.
- Les CV et appels d'offres sont des données fixes de prototype.
- Le score technique dépend pour l'instant de l'effectif recruté ; les compétences détaillées, le matériel, les références et la capacité financière seront intégrés dans l'évaluation avancée.
- Un marché gagné n'est pas crédité immédiatement à la trésorerie. L'exécution, les dépenses de chantier, les situations de travaux et les encaissements restent à développer.
- Les événements de concurrence sont simulés ; il ne s'agit pas de véritables marchés ni de données économiques réelles.

## Vérifications manuelles à réaliser
1. Créer une carrière avec chacun des trois choix de prêt et contrôler la trésorerie et la dette.
2. Créer une partie Libre et vérifier le capital de 25 M sans dette.
3. Recruter un candidat, revenir au siège et contrôler l'effectif et la masse salariale.
4. Fermer puis reprendre la partie ; vérifier la restauration du profil et de l'équipe.
5. Ouvrir un marché, changer le positionnement tarifaire et vérifier que le montant proposé évolue.
6. Soumettre une offre, vérifier le résultat, la réputation en cas de victoire et l'impossibilité de soumettre une seconde fois le même marché.
7. Reprendre la partie et vérifier que l'historique des appels d'offres est conservé.

## Vérification automatisée
Le workflow GitHub Actions `.github/workflows/godot-validation.yml` lance un import Godot 4 en mode headless, puis démarre brièvement la scène principale. La validation ne sera considérée comme réussie qu'après réception d'une exécution Actions verte. Aucun export APK Android n'est encore réalisé.
