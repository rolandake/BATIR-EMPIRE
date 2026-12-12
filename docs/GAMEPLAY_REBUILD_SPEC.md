# BÂTIR EMPIRE — Gameplay Rebuild Specification

Status: implementation reference for the gameplay refactor  
Target engine: Godot 4.4.1  
Target: Android landscape, 1280×720 logical viewport  
Working branch: `feat/prototype-career-setup`

## 1. Player-approved direction

- Game mode: mixed career progression and free simulation.
- Time: continuous, with pause and speed controls.
- Camera: third-person follow and cinematic presentation.
- Actions: both management menus and physical world interactions.
- Movement: no directional buttons or joystick for the director. The player selects an intention; the character walks autonomously to the selected interaction.
- World: fictional modern African city, Kandora, with a construction-company headquarters, active worksites, businesses, residents and competitors.
- The player is the company president. Employees and citizens act autonomously.

## 2. Core gameplay loop

1. Create a director identity and company.
2. Secure premises and equip the first office.
3. Recruit a small team from persistent candidate batches.
4. Review public and private opportunities.
5. Study, price and submit a tender or client proposal.
6. Mobilize staff, equipment and materials after contract award.
7. Monitor work, cash flow, deadlines, quality and unforeseen events.
8. Deliver the project, collect payments and build reputation.
9. Expand the company and the director's personal assets.
10. Continue in free simulation after career milestones.

Career objectives guide the player but never block free play.

## 3. Continuous simulation clock

The central autoload `GameSimulation` owns the authoritative in-game calendar.

- One simulated day lasts 240 real seconds at speed ×1.
- The in-game clock starts at 07:00.
- Available speeds: ×1, ×2 and ×4.
- Pause freezes the 3D worlds while keeping the UI and simulation controls responsive.
- The day number, elapsed fraction of the day and selected speed are saved.
- Loading restores the day and time fraction but always resumes unpaused, preventing a save from reopening in a frozen state.

The main game manager listens to day changes and advances business systems:
- Office expansion progress is decremented once per simulated day.
- Active projects accumulate elapsed days.
- Production, equipment operating costs, equipment wear and delay penalties are processed weekly.
- Payroll, loan interest and rent are processed against the existing monthly schedule.
- Client payments, correspondence deadlines and personal construction deliveries are checked as the calendar advances.
- Career events pause the simulation while awaiting a player decision.

## 4. Camera and physical interaction

The camera system supports two in-game modes, switchable from the HUD in the office, city and worksite:
- Follow: wider, elevated third-person framing for spatial awareness.
- Cinematic: lower trailing camera, look-ahead and adjusted field of view for a more immersive presentation.
- Smooth interpolation between modes; office department focus remains available in follow mode.

Interaction flow:
1. The player selects an interaction from the context button or a management menu.
2. The director walks toward the interaction point.
3. The director faces the target and starts the appropriate action (meeting, discussion, desk work, inspection, etc.).
4. A second interaction can cancel an active walk or end an ongoing activity.

The office prototype routes selected interactions through an autonomous walk state instead of instantly relocating the director. City route steering now probes the next movement segment against building footprints and selects a clear local detour when the direct path is blocked. This is local obstacle avoidance, not full global pathfinding. Obstacle-aware NavigationAgent3D navigation and baked navigation meshes remain a later implementation requirement for office and worksite interiors.

## 5. Company and employee simulation

The company is composed of departments that can be opened progressively:
- General management
- Administration and human resources
- Engineering and studies
- Works and site supervision
- Finance and accounting
- Purchasing and logistics
- Commercial and tenders

Employees have a role, experience, competencies, salary, motivation, fatigue and work availability. Recruitment candidate batches remain stable until explicitly refreshed. Hired employees persist.

The first implementation must keep employee simulation separate from presentation: a staff member's task state and output must not depend on whether the player currently has the office scene open.

## 6. Finance and construction projects

Keep company and personal balances separate.

Company accounting includes:
- Cash balance, debt and loan ledger
- Payroll and CEO compensation
- Rent and office fitout
- Material inventory and inventory value
- Equipment, fuel and maintenance
- Contract revenue, certifications and client receivables
- Project expenses, penalties and realized profit

Project lifecycle:
- Tender review and technical/financial study
- Bid submission and award
- Mobilization
- Work phases and material availability
- Weekly progress, operating costs and equipment condition
- Phase acceptance and payment certification
- Client collection, handover and retention release

A project phase can be validated only when its productive work, material quantities and financial prerequisites are satisfied. A lack of funds or materials must slow or stop progress rather than silently create resources.

## 7. City and personal life

Kandora is a functional environment, not a static backdrop:
- Pedestrians, vehicles, shops, banks and public spaces
- Competitor companies and market activity
- Residential and commercial districts
- Personal housing, vehicles, land and construction
- Separate personal spending and company spending

The director's city and vehicle movement is autonomous. There are no directional driving controls in the current design.

## 8. Technical ownership

- `GameSimulation`: authoritative clock, pause, speed and calendar signals.
- `main_menu.gd`: current company save state, business-day orchestration and presentation navigation.
- `office_world.gd`, `city_world.gd`, `site_world.gd`: 3D world presentation and context interactions.
- Future extraction targets: `CompanyManager`, `FinanceManager`, `EmployeeManager`, `ProjectManager`, `InteractionManager`, `CareerManager`, `CityManager` and `SaveManager`.

Do not duplicate authoritative finance or calendar state in individual world scenes. World scenes receive snapshots and emit player intentions; the company/game manager validates and commits economic changes.

## 9. Acceptance gates

A refactor milestone is not complete until:
- Godot project import and script parsing pass.
- Existing character animation tests pass.
- New simulation clock tests pass.
- Main-scene headless smoke test passes.
- Android debug APK exports and its package/signature are verified.
- A real device test confirms landscape layout, touch readability, pause, speed changes and save/restore.
- No change is merged to `main` without explicit owner approval.

## 10. Current implementation boundary

Implemented in the current milestone:
- Central continuous clock, pause, speed and save/restore state.
- Time controls in the 3D office, city and construction-site overlays.
- Day-driven updates for office expansion, active project duration, weekly production and equipment operating costs, monthly payroll/interest/rent, client payments, incoming cases and personal construction delivery.
- Automatic vehicle travel in the city rather than manual directional driving, with local detours around blocked building footprints.
- Automatic private-car circuit in the headquarters compound; entering the vehicle no longer implies joystick steering.
- Follow/cinematic camera selection in the office, city and worksite.
- Office, city and worksite interaction requests can initiate an autonomous walk toward the selected nearby target; office workstation actions no longer teleport the director.

Still outstanding:
- NavigationAgent3D with global pathfinding and baked navigation meshes in office and worksite interiors; current city steering only performs local obstacle avoidance.
- Rigged humanoid assets with licensed animation sets.
- Full employee task scheduler independent of scene visibility.
- Daily/weekly simulation coverage for all economic events, with dedicated automated tests.
- Broader performance and playability tests on physical Android devices.


## Navigation autonome par recherche de chemin globale (prototype)

- Ajout de `scripts/autonomous_pathfinder.gd`, un planificateur A* sur grille `AStarGrid2D` construit à partir des `BoxMesh` présents dans les scènes procédurales.
- Résolution de grille : 0,5 m ; marge de sécurité autour des obstacles : 0,35 m ; les sols et éléments hors hauteur de marche sont ignorés.
- Le dirigeant utilise ce planificateur pour ses trajets automatiques et ses déplacements vers les interactions dans le siège, sur le chantier et dans la ville.
- Les obstacles sont échantillonnés au démarrage de chaque scène. Les personnages, véhicules mobiles et autres acteurs marqués dynamiques sont ignorés ; les obstacles dynamiques et les changements de décor après initialisation ne sont pas encore recalculés.
- Test automatisé : trajet autour d'un mur, contrôle des points intermédiaires et des extrémités (`tests/test_autonomous_pathfinder.gd`).
- La ville combine maintenant ce trajet A* avec le contrôle local de collision existant pour éviter les obstacles au dernier moment.
- Limite technique explicite : cette passe utilise A* sur grille, pas encore `NavigationAgent3D` ni une `NavigationRegion3D` avec navmesh cuite. Le recalcul dynamique des obstacles, les comportements de foule et la validation visuelle sur appareil Android restent à faire.
