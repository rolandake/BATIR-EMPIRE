# Prototype jouable — création d'entreprise

## Inclus dans cette tranche
- Choix entre mode Carrière et mode Libre depuis le menu.
- Création du profil du dirigeant et choix d'une spécialité BTP.
- Saisie du nom de l'entreprise.
- En mode Carrière : capital initial de 2,5 M et choix d'un prêt de 0, 2 ou 5 millions k / M / Md selon l'ordre de grandeur.
- En mode Libre : capital initial de 25 M, sans dette initiale.
- Tableau de bord affichant le profil, la trésorerie et la dette.
- Sauvegarde locale versionnée (format ConfigFile, version 1) et reprise de partie.

## Limites connues
- Les remboursements, intérêts, salaires et charges ne sont pas encore simulés.
- Le tableau de bord annonce la prochaine étape (recrutement et premier appel d'offres) ; ces systèmes ne sont pas encore intégrés.
- Les montants sont des paramètres provisoires de gameplay, pas des conseils bancaires ni des données économiques réelles.
- Les contrôles Android, l'import Godot et l'export APK restent à vérifier sur une installation Godot 4.

## Scénarios de vérification manuelle
1. Ouvrir le projet et lancer la scène principale.
2. Démarrer une Carrière ; vérifier que les deux champs obligatoires bloquent une création vide.
3. Créer une entreprise avec chacun des trois choix de prêt ; contrôler la trésorerie et la dette affichées.
4. Revenir au menu puis reprendre la partie ; vérifier la restauration des données.
5. Démarrer le Mode Libre ; vérifier les 25 M et l'absence de dette.
6. Fermer puis relancer l'application ; vérifier que la sauvegarde locale est toujours disponible.

## Recrutement — tranche ajoutée
- Consultation de quatre CV fictifs avec poste, expérience/compétence et prétention salariale.
- Recrutement d'un candidat depuis sa fiche.
- Prévention du double recrutement d'un même candidat.
- Affichage de l'effectif et de la masse salariale mensuelle au siège.
- Recrutements conservés dans la sauvegarde locale.

## Limites du recrutement
- Les profils sont fixes dans ce prototype ; la génération de candidatures et les entretiens viendront plus tard.
- Les salaires sont affichés comme charges mensuelles prévisionnelles ; aucun cycle de paie ni débit automatique n'est encore simulé.


## Convention d'affichage monétaire
- Les valeurs sont affichées en k (milliers), M (millions) et Md (milliards).
- Exemples : 280 000 = 280 k ; 2 500 000 = 2,5 M ; 1 000 000 000 = 1 Md.
- Les montants de simulation restent stockés en unités FCFA pour préserver la précision des calculs.
