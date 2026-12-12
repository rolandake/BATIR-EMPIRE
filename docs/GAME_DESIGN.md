# Game Design — BÂTIR EMPIRE

## High concept
A narrative life-and-career simulation in the construction industry. The player embodies one protagonist and shapes their future through meaningful decisions with immediate and delayed advantages, costs and consequences. The player does not directly command employees; other characters act with their own agency.

## Approved pillars
- Narrative-first presentation: cinematic, character-led 3D scenes, expressive dialogue, meaningful choices and persistent consequences.
- The player directs their own path, not individual workers. Employees, clients, partners and institutions have independent motivations and react to the player's decisions.
- Every meaningful choice has a benefit, a trade-off and, where appropriate, delayed consequences. No single route is universally optimal.
- Two modes: guided Career and open-ended Free mode.
- Fictional setting: the Republic of Kandora.
- Android-first, offline-first V1 with local saves.

## Career progression
1. Graduate: diploma, specialty, company creation and financing.
2. Small company: first office, first hires and small contracts.
3. Growing company: concurrent projects, equipment and cash-flow pressure.
4. Structured company: technical, finance, administrative and estimating departments.
5. Construction group: agencies, subsidiaries and major contracts.
6. Construction empire: large projects, diversified assets and market influence.

## Core systems
- Company identity, capital, loans, repayments, income and expenses.
- Candidate profiles and recruitment decisions.
- Tender discovery, eligibility, technical/financial bids and simulated competitors.
- Cost estimation, procurement, workforce, equipment, deadlines and site progress.
- Reputation, quality, client satisfaction, disputes and legal/ethical consequences.
- Progressive offices, engineering departments, equipment yards and regional agencies.
- Random events: material price changes, equipment breakdowns, late payments, staff departures and supplier problems.

## Ethical simulation
Corruption appears only as a fictional decision-and-consequence system. The game does not teach real-world bribery methods. Outcomes may include investigations, cancelled contracts, penalties, debarment and lasting reputation damage.

## V1 acceptance targets
- A playable career opening from graduation through the first tender and first project.
- A functional Free mode with configurable starting resources.
- Persistent consequences for decisions.
- Interactive 3D office and construction-site scenes.
- Reliable local save/load and offline operation.
- Touch-first navigation and an interactive onboarding guide.


## Financial dashboard and cost-accounting rules (prototype)
- The company finance screen summarizes available cash, remaining inventory value, contract value, receipts, outstanding contractual receivables, bank debt, project expenses and a simplified net position.
- Inventory still held is treated as an asset; its purchase reduces cash, while its expense is recognized when consumed on a project.
- Actual weekly payroll, equipment rental and fuel are recorded in operating costs. Phase-level provisional labor and equipment allocations are not charged again; the phase execution currently records actual consumed materials and a simplified transport/logistics allowance.
- Repairs, preventive maintenance and delay penalties are included in project expenses.
- The difference between awarded contract amounts and expenses already incurred is only a provisional indicator, not a finalized accounting profit. Future costs, unpaid receivables and cash collection timing still matter.
- All prices, quantities, allowances, payment milestones and penalties remain fictional game-balance values, not real construction estimates or accounting advice.


## Loan repayment and multi-site cash forecast (prototype)
- A company with outstanding bank principal may make voluntary partial or full principal repayments from the finance screen.
- Each repayment is checked against both available cash and remaining principal, immediately reduces cash and debt, and is recorded with the simulation day.
- Repayment history and cumulative principal repaid are stored in local saves. Legacy saves infer the amount already repaid from initial principal minus remaining debt.
- The four-week operating forecast aggregates weekly payroll, equipment rental and fuel across all active projects, then compares this estimate with current cash.
- The forecast excludes materials, transport/logistics, repairs, penalties and unexpected events. The prototype loan has no interest or scheduled installment yet; this is an explicit simplification, not a bank product model.

## Client advances, progress certificates and payment delays (prototype)
- Winning a contract triggers a simulated 10% start-up advance, credited immediately to company cash and recorded as both certified and received revenue.
- Each validated work phase issues a progress-payment certificate. The first three phases each certify 20% of the contract; the final phase certifies the remaining balance, so the total certified amount cannot exceed the contract.
- Certificates create client receivables rather than immediate cash. Each has a contractual due date 14 simulation days after certification and a simulated payment date that may be delayed by a further 0–14 days.
- When the simulation reaches the payment date, the amount is transferred to cash and marked paid. Receivables and overdue receivables remain separate from actual receipts.
- Project dashboards show the advance, certified amount, cash collected, outstanding receivables and payment schedule. Company finances aggregate outstanding and overdue client receivables.
- Local save format is version 5. Older projects receive safe default payment fields when loaded; their already recorded cash receipts are preserved.
- These percentages and delays are fictional game-balance rules, not real contract terms or payment guarantees.
- When all projects are completed but client receivables remain, the finance screen allows the calendar to advance in seven-day steps without creating new site operating costs, so delayed receipts can still be collected.

## Client reminders, disputes and retention guarantee (prototype)
- The final work-progress certificate withholds a 5% retention guarantee from the contract value. The withheld amount remains a client receivable and is scheduled for release 30 simulation days after project acceptance.
- The final ordinary certificate is reduced by the retained amount, so the sum of the 10% start-up advance, progress certificates and retention guarantee remains equal to the awarded contract value.
- An overdue ordinary certificate can be followed up twice. Each reminder costs 10 k in simulated administrative expenses and brings the expected payment date forward by up to five simulation days, with a minimum two-day wait.
- After at least one reminder, the player may open a dispute on an overdue ordinary certificate. The payment is then deferred by at least 14 simulation days and remains visible as a disputed receivable until its scheduled automatic payment.
- The project view records reminders and disputes; the company finance view separately displays pending guarantees and disputed receivables.
- The save format is version 6. New payment fields are optional with safe defaults so existing payment histories remain readable.
- These mechanisms are fictional game rules. They do not represent actual legal remedies, contract clauses, guarantee periods or accounting treatment.

## 3D living office — interactive gameplay slice

- The company hub contains a dedicated explorable 3D office scene, entered from the company dashboard.
- The office is assembled from procedural 3D meshes: reception, workstations and monitors, keyboards, chairs, filing cabinets, meeting table, planning board, glass partition and plants.
- The player is a visible articulated third-person character. Four touch controls move the character; the follow camera tracks the player and movement is relative to the camera.
- Contextual interaction zones are available at the director's computer, a second workstation, the meeting table and the planning board. A nearby employee can also be approached for a conversation.
- At either workstation, the player moves to the chair, sits, faces the monitor and performs a subtle typing animation. A second interaction ends the action and returns the player to free movement.
- At the meeting table, the player and the three staff members take seats. Staff remain seated with subtle listening/gesture animation until the meeting is ended.
- At the planning board, the player moves into position to review the schedule. Conversations temporarily engage the nearby employee and stop their patrol until the player ends the exchange.
- Three staff characters continue following office routes when they are not engaged in a conversation or meeting. The overlay explains the mobile movement and interaction controls.
- This remains a gameplay blockout using procedural characters and geometry. It does not yet include production-quality character assets, true skeletal animation, pathfinding, physical collision, voiced dialogue, meeting outcomes linked to company finances, or the construction-site environment. Those are planned follow-up systems.
- Existing financial, recruitment, tender and project management systems remain accessible from the dashboard; this office slice currently provides spatial actions and role-play rather than changing company data.

## 3D construction site — first explorable gameplay slice

- The company dashboard opens a dedicated third-person 3D construction site alongside the existing office.
- The procedural site contains a perimeter fence and gate, a partially built concrete frame, columns and beams, partial upper slab, scaffold, rebar, tower crane with a moving hook, site container, concrete mixer with a rotating drum, parked delivery truck and visible cement/sand/gravel storage.
- Four site workers, including a foreman, move along simple work routes. The player is directly controllable with the same touch directional controls and follow-camera approach as the office.
- The site now runs a continuous four-minute day/night cycle: directional sunlight, ambient illumination and background colors transition smoothly from night to daylight and back. The cycle is visual and local to the active 3D scene; it does not yet advance the career calendar or change worker shifts.
- The mason now performs a repeated hand-tool work animation at a masonry bay; individual blocks appear progressively in the wall, then the worker pauses to inspect the completed small section. The labourer visibly carries a cement sack while following the site route. These are local visual work loops, not yet linked to stock consumption, payroll or project phase progress.
- The site scene receives the current cement quantity from the company's saved inventory. When cement is available, the player can speak with the delivery driver and explicitly start an unloading sequence: ten sack meshes move progressively from the truck bed to the storage pallet over six seconds. The completion signal confirms the quantity represented; it does not add stock a second time because the purchase already updated the accounting inventory. This is a visual handling prototype, not yet a full worker-carried, individually animated sack system.
- Contextual interactions allow the player to speak with the foreman or workers and inspect the material storage, progress board, mixer and delivery truck.
- The slice is a visual and spatial gameplay prototype. Inspection dialogue is currently informational; it does not yet change stock, project costs, delivery records or construction progress. The scene still uses procedural primitive meshes, simple patrol movement and no collision/navigation system.
- Next steps: connect site actions to persistent project data, add physical collision and navigation, improve character/vehicle assets and animations, and profile performance on target Android devices.


## Dialogue UI — chantier 3D (prototype)
- Les interactions du chantier ouvrent une fenêtre de dialogue persistante dans l'interface mobile, avec le nom du locuteur, un texte lisible et un bouton CONTINUER.
- Les échanges sont présentés en plusieurs répliques successives pour le chef de chantier, le maçon, le manœuvre, le conducteur d'engin, le magasinier et le chauffeur-livreur.
- Le joueur peut lire à son rythme ; les déplacements ne sont pas requis pendant la lecture et le panneau reste affiché jusqu'à la fin de l'échange.
- Les dialogues de livraison, de stock et de suivi précisent explicitement quand une action n'est pas encore reliée aux données comptables.
- Les choix ramifiés, les conséquences économiques et les doublages restent à développer.


## Choix de dialogue et conséquences (prototype)
- Le dialogue du chef de chantier se déroule d'abord intégralement, réplique par réplique ; les choix ne s'affichent qu'après la dernière réplique.
- Trois décisions sont proposées : renfort exceptionnel de l'équipe, commande de 20 sacs de ciment, ou réorganisation du planning.
- Les décisions s'appliquent au premier projet actif. Sans projet actif, le jeu explique qu'aucune donnée n'a été modifiée.
- Le renfort vérifie la trésorerie, débite 150 000 FCFA, ajoute 7 points à la progression de la phase, inscrit une charge d'exploitation et augmente légèrement la réputation.
- La commande vérifie la trésorerie, débite 110 000 FCFA, ajoute 20 sacs au stock et à sa valeur comptable, et inscrit l'achat dans le journal. La livraison physique reste à organiser.
- La réorganisation ajoute 3 points à la progression de phase et incrémente le compteur d'ajustements, sans coût financier.
- Les changements passent par la sauvegarde locale existante. Valeurs fictives de prototype.


### Siège social comme écran principal de jeu
- Après la création de l'entreprise, le joueur arrive directement dans le siège social 3D ; la reprise d'une sauvegarde ouvre également le siège, sans passer par un écran intermédiaire de tableau de bord.
- Le siège est l'espace central de pilotage. Un HUD compact affiche l'entreprise, la trésorerie, le jour et la réputation, avec des accès directs à l'équipe/recrutement, aux marchés, aux chantiers, au stock, aux finances et à la sauvegarde.
- La synthèse de gestion reste accessible comme écran secondaire. Le siège 3D n'est plus présenté comme une destination à ouvrir via un bouton « visiter le siège ».
- Les pages de gestion reviennent au siège via leur navigation de retour existante. Le chantier 3D reste un espace de travail distinct accessible depuis la gestion des chantiers.

## Identité visuelle du siège et décor urbain moderne (prototype)

- Le nom saisi à la création de l'entreprise est transmis à la scène 3D du siège et affiché en lettres sur une enseigne physique fixée à la façade extérieure. Le nom est rendu en majuscules et reste lié à l'identité sauvegardée de l'entreprise.
- Un premier décor urbain moderne de Kandora est généré autour du siège et visible depuis la grande baie vitrée : avenue, chaussées et marquage, trottoirs, immeubles contemporains de plusieurs hauteurs, vitrages répétitifs, lampadaires et arbres d'alignement. Deux véhicules circulent en boucle sur l'avenue et deux passants suivent des trajectoires piétonnes visibles depuis le siège.
- Les personnages du siège reçoivent des détails visuels supplémentaires (cou, oreilles, sourcils, chemise, cravate et revers de veste) pour donner une silhouette professionnelle contemporaine.
- Limite actuelle : la ville reste un décor de fond non explorable : les véhicules et passants sont des boucles visuelles simples, sans circulation intelligente, évitement ni interactions. Les personnages restent des modèles procéduraux à base de primitives, sans visages haute fidélité, vêtements simulés, capture de mouvement ni animation squelettique. Les collisions et déplacements libres entre les bâtiments restent à développer. Un test visuel sur téléphone Android est encore nécessaire pour juger le rendu et les performances.


## Direction artistique 2027 — objectif de production

- Cible visuelle : simulation urbaine moderne avec identité africaine contemporaine, architecture crédible, matériaux PBR, lumière cohérente, personnages détaillés et animations naturelles.
- Le premier passage graphique du siège ajoute un ciel procédural, une lumière solaire plus cinématographique avec ombres découpées, une correction colorimétrique filmique et un léger bloom.
- Les façades urbaines reçoivent désormais un rythme architectural plus riche : socles, bandes de planchers, vitrages semi-transparents, montants, ailettes verticales, locaux techniques et acrotères.
- La chaussée gagne des marquages discontinus et des lignes de rive. Les véhicules reçoivent vitrages, pare-chocs, calandre, phares, feux arrière et rétroviseurs.
- Ces améliorations restent construites avec des maillages procéduraux légers pour préserver la compatibilité Android. Elles constituent une montée en qualité du prototype, pas encore un rendu AAA ni des assets humains photoréalistes.
- La suite de production doit remplacer progressivement les personnages primitifs et les bâtiments répétitifs par des modèles 3D optimisés, textures PBR/normal maps, LOD, animations squelettiques, collisions, navigation et scènes urbaines explorable. Chaque palier doit être testé sur appareils Android modestes avant généralisation.

- Première passe graphique du chantier : éclairage solaire plus chaud, ombres directionnelles, tonemapping filmique et bloom discret ; détails de dalle (joints et rives), contreventements d'échafaudage, bornes de sécurité, pare-brise, phares, pare-chocs et rétroviseurs du camion. Les personnages de chantier portent désormais un bord de casque, un gilet haute visibilité et une bande réfléchissante. Les géométries restent procédurales et simplifiées.


## Détails supplémentaires des personnages du siège

- Les personnages du siège reçoivent un second passage de finition sur les vêtements et le visage : cols de chemise, nœud de cravate, bouton de veste, bouche, favoris, plis de pantalon et semelles distinctes.
- Cette amélioration enrichit les silhouettes procédurales sans prétendre remplacer des modèles humains réalistes. Les prochaines étapes restent l'intégration de modèles GLB optimisés, de matériaux PBR et d'animations squelettiques.

- Variation des silhouettes en ville : les passants utilisent désormais une tenue décontractée avec détails de poche et de couture, tandis que les membres du siège conservent une tenue professionnelle. Les détails communs du visage et des chaussures restent partagés.

- Deuxième passe du mobilier urbain : passage piéton zébré, abribus vitré avec banc et panneau d'arrêt, corbeilles de rue et jardinières. Ces éléments enrichissent la lecture de l'avenue autour du siège ; ils restent des objets de décor sans système de transport public ni interaction dédiée.

- Deuxième passe architecturale des immeubles : vitrines et portes de commerces au rez-de-chaussée, bandeaux d'enseignes, balcons vitrés sur certains bâtiments, unités extérieures de climatisation et grilles de ventilation. Ces éléments sont des détails de façade procéduraux ; les commerces ne sont pas encore accessibles et leurs enseignes ne correspondent pas à des boutiques simulées.
