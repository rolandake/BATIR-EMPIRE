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
- Chaque marché remporté ouvre un chantier dans le portefeuille de l'entreprise.
- Gestion en quatre phases : installation/terrassements, gros œuvre, second œuvre/réseaux, finitions/réception.
- Chaque phase débite les dépenses simulées de la trésorerie, augmente les dépenses cumulées et déclenche un encaissement de situation de travaux ; le solde du marché est encaissé à la réception.
- Le budget de chaque phase est ventilé en matériaux (45 %), main-d’œuvre (30 %), matériel/engins (15 %) et transport/logistique (10 %). La ventilation est indicative et le dernier poste absorbe les éventuels écarts d’arrondi.
- Un journal des dépenses conserve, pour chaque phase validée, le montant total et le détail par poste ; il est sauvegardé avec le chantier et consultable dans sa fiche.
- Un espace Fournisseurs & Stock propose sept matériaux avec fournisseurs fictifs, unités et prix indicatifs ; l’achat débite la trésorerie et augmente le stock.
- L’historique des achats est sauvegardé et consultable ; chaque phase affiche les quantités de matériaux requises et disponibles.
- Le lancement d’une phase est bloqué si le stock requis est insuffisant ; les quantités consommées sont déduites du stock. Les achats de matériaux débitent la trésorerie au moment de l’approvisionnement, tandis que les coûts hors matériaux sont débités au lancement de la phase.
- Le tableau de bord affiche désormais la trésorerie réelle après dépenses et encaissements ; les chantiers et leurs flux sont sauvegardés.
- Chaque chantier dispose d’une durée contractuelle simulée de 120 jours et d’un compteur de temps écoulé ; le joueur peut faire avancer le calendrier par tranches de sept jours.
- Les salariés recrutés peuvent être affectés individuellement à un chantier ; les affectations sont conservées dans la sauvegarde.
- En cas de retard, une pénalité fictive de 0,5 % du marché par semaine entamée est appliquée, plafonnée à 10 % du marché ; la réputation baisse également. Le compteur global de jours est sauvegardé.
- Reprise de partie avec restauration du profil, de l'équipe et de l'historique des offres.

## Convention monétaire
- k = milliers ; M = millions ; mm = milliards.
- Exemples : 280 000 = 280 k ; 2 500 000 = 2,5 M ; 1 000 000 000 = 1 mm.
- Les données restent stockées en unités FCFA ; seule la présentation est abrégée.

## Limites connues
- Les salaires sont des charges mensuelles prévisionnelles ; aucun cycle de paie ni débit automatique n'est simulé.
- Les CV et appels d'offres sont des données fixes de prototype.
- Le score technique dépend pour l'instant de l'effectif recruté ; les compétences détaillées, le matériel, les références et la capacité financière seront intégrés dans l'évaluation avancée.
- Les coûts de chantier et paiements sont encore des ratios simplifiés du montant du contrat ; ils ne constituent pas un DQE détaillé ni un échéancier contractuel réel.
- Les fournisseurs, prix et quantités de matériaux sont fictifs et indicatifs. Les besoins sont des hypothèses fixes par phase, non calculées à partir d’un DQE ou d’un métré réel. Les prix d’achat réels peuvent différer de la ventilation comptable forfaitaire.
- Le planning est volontairement simplifié : durée forfaitaire de 120 jours pour chaque chantier, progression du calendrier par pas de sept jours et pénalité illustrative de 0,5 % par semaine de retard, plafonnée à 10 %. Il ne s’agit pas d’une clause contractuelle réelle.
- Les salariés affectés génèrent désormais une charge hebdomadaire calculée au prorata de leur salaire mensuel (base de 30 jours). Un salarié ne peut pas être affecté simultanément à deux chantiers actifs.
- Quatre équipements fictifs peuvent être loués et affectés à un chantier : pelle hydraulique, camion benne, bétonnière et groupe électrogène. Le coût de location est débité chaque semaine simulée ; un engin ne peut pas être affecté à deux chantiers actifs.
- Les charges hebdomadaires (salaires et locations) sont enregistrées dans un journal d’exploitation et ajoutées aux dépenses du chantier. La simulation d’une semaine est bloquée si la trésorerie ne couvre pas ces charges.
- Les événements de concurrence sont simulés ; il ne s'agit pas de véritables marchés ni de données économiques réelles.

## Vérifications manuelles à réaliser
1. Créer une carrière avec chacun des trois choix de prêt et contrôler la trésorerie et la dette.
2. Créer une partie Libre et vérifier le capital de 25 M sans dette.
3. Recruter un candidat, revenir au siège et contrôler l'effectif et la masse salariale.
4. Fermer puis reprendre la partie ; vérifier la restauration du profil et de l'équipe.
5. Ouvrir un marché, changer le positionnement tarifaire et vérifier que le montant proposé évolue.
6. Soumettre une offre, vérifier le résultat, la réputation en cas de victoire et l'impossibilité de soumettre une seconde fois le même marché.
7. Si un marché est gagné, ouvrir le portefeuille de chantiers et lancer les quatre phases ; vérifier les dépenses, encaissements, avancement et réception.
8. Vérifier que la trésorerie ne peut pas devenir négative par une phase non finançable et que la partie restaurée conserve les chantiers et leurs flux.
9. Reprendre la partie et vérifier que l'historique des appels d'offres est conservé.
10. Affecter un salarié à un chantier, simuler plusieurs semaines et vérifier les charges de paie.
11. Vérifier qu’un salarié ne peut pas être affecté à deux chantiers actifs.
12. Affecter un engin, simuler une semaine et vérifier le débit du loyer ainsi que le journal d’exploitation.
13. Vérifier qu’un engin ne peut pas être affecté à deux chantiers actifs et que la simulation s’arrête si la trésorerie est insuffisante.

## Vérification automatisée
Le workflow GitHub Actions `.github/workflows/godot-validation.yml` lance un import Godot 4 en mode headless, puis démarre brièvement la scène principale. La validation ne sera considérée comme réussie qu'après réception d'une exécution Actions verte. Aucun export APK Android n'est encore réalisé.
