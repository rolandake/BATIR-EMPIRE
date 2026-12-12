# Architecture de collaboration IA — BÂTIR EMPIRE (mode 0 FCFA)

## Objectif

Organiser le développement, la revue et les tests de BÂTIR EMPIRE avec des offres gratuites uniquement. Aucun appel à une API IA payante, aucune carte bancaire, aucun achat de crédits et aucune recharge automatique.

## Décision technique

Ne pas déployer de runtime multi-agent payant (API OpenAI/Anthropic, AI Gateway ou autre). Vercel n'est pas requis pour le premier jalon : le dépôt GitHub et les outils gratuits suffisent pour organiser le travail. Vercel peut rester une option ultérieure pour un tableau de bord statique, après vérification des limites gratuites et sans activer de service facturable.

## Rôles

- Propriétaire du jeu : décide des fonctionnalités, priorités et validations finales.
- ChatGPT (interface gratuite) : clarifie les exigences, prépare les tâches, examine les diffs fournis, contrôle la cohérence produit et rédige les scénarios QA. Pas d'accès API payant.
- Autres assistants gratuits (ex. Claude via interface web gratuite, si disponible) : seconde analyse ou proposition de patch. Aucun accès autonome garanti, aucune API payante.
- GitHub : source de vérité, issues, branches, pull requests, historique et contrôles.
- Godot 4 : moteur de jeu et tests locaux/headless.

## Flux de travail

1. Le propriétaire transmet un ZIP ou une demande.
2. Les fichiers sont inventoriés et comparés à l'état GitHub avant toute intégration.
3. Une tâche atomique est créée avec objectif, fichiers concernés, critères d'acceptation et risques.
4. Chaque assistant travaille séparément sur la même spécification ; ses propositions restent des suggestions jusqu'à revue.
5. Les changements sont appliqués sur une branche dédiée, jamais directement sur `main`.
6. Revue du diff : architecture, gameplay, performance mobile, lisibilité UI, sécurité des sauvegardes et respect des décisions produit.
7. Tests Godot : ouverture/import du projet, vérification headless, tests automatisés disponibles et export Android lorsque l'environnement le permet.
8. Publication d'une PR avec résultats et limites de test.
9. Fusion uniquement après autorisation explicite du propriétaire.

## Branches et protection

- `main` : version stable ; aucune écriture directe ni fusion automatique.
- `develop` : intégration de travail, après mise en place et validation.
- `feature/*`, `fix/*`, `infra/*` : tâches isolées.
- Une PR doit décrire les changements, les tests exécutés, les tests non exécutés et les risques.
- Aucun agent ou automatisme n'est autorisé à fusionner dans `main`.

## Automatisation gratuite envisagée

- GitHub Actions pour lancer les contrôles Godot sur les changements, si les quotas du dépôt et les runners disponibles le permettent.
- Tests Android/export uniquement si les SDK et dépendances peuvent être installés sans licence ou service payant ; sinon test local guidé.
- GitHub Issues/Projects pour le backlog et le suivi.
- Aucun bot IA exécuté en continu : les interfaces IA gratuites sont utilisées manuellement, car leur accès automatisé/API n'est pas garanti gratuitement.

## Garde-fous financiers

- Ne pas ajouter de clé API OpenAI, Anthropic ou autre fournisseur de modèle.
- Ne pas activer Vercel AI Gateway, crédits, facturation ou auto-recharge.
- Ne pas ajouter de dépendance qui déclenche un service payant sans accord préalable.
- Avant tout hébergement ou service externe, vérifier le plan, les quotas, la carte bancaire requise et les risques de dépassement.
- En cas de doute sur un coût, arrêter et demander l'accord du propriétaire.

## Limites connues

- Le mode gratuit ne garantit pas deux agents autonomes qui se parlent et exécutent des tâches en arrière-plan.
- La coordination entre assistants se fait par documents de tâche, patches/diffs et PR GitHub.
- Les quotas gratuits et les fonctionnalités des fournisseurs peuvent évoluer ; ils doivent être vérifiés avant activation.
- Les ZIP reçus doivent être examinés un par un. Aucun contenu n'est considéré intégré tant qu'il n'a pas été comparé, validé, appliqué sur une branche et testé.

## État initial observé

Au 12 décembre 2026, le dépôt `rolandake/BATIR-EMPIRE` est public et sa branche par défaut est `main`. L'historique visible contient le commit d'initialisation avec le README ; le socle Godot et le gameplay doivent être vérifiés à partir des ZIP fournis avant de planifier leur intégration. Cette architecture est un document de préparation, pas une déclaration d'installation d'un orchestrateur.
