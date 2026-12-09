# Technical Plan

## Engine
Godot 4.x, GDScript, mobile renderer using GL Compatibility for broad Android device support.

## Architecture principles
- Offline-first: core simulation must not require a network connection.
- Data-driven: candidates, tenders, events, materials and equipment should be represented as resources or structured data.
- Separation of concerns: UI, simulation rules, persistence and 3D presentation remain separate.
- Deterministic simulation where practical, with seeded randomness for reproducible tests.
- Save format versioned to support future migrations.

## Initial project layout
- `scenes/`: menus, office, tender room and construction-site scenes.
- `scripts/`: UI controllers and gameplay logic.
- `data/`: balancing data and game definitions.
- `assets/`: approved visual assets, materials, models, fonts and audio.
- `docs/`: design and technical documentation.
- `tests/`: automated simulation checks and test fixtures.

## Planned core services
- GameState: current company, calendar, progression and active mode.
- EconomyService: cash flow, loans, payroll, expenses and profitability.
- RecruitmentService: candidate profiles, skills, salary and hiring.
- TenderService: eligibility, bid scoring and competitor simulation.
- ProjectService: work packages, resources, progress, delays and quality.
- ReputationService: client confidence, public standing and compliance events.
- SaveService: versioned local persistence.

## Android considerations
- Portrait-first interface, scalable layouts and touch targets.
- GL Compatibility renderer for device reach.
- Local save data; no account or server dependency in V1.
- Android export templates and signing configuration handled separately; never commit signing keys or passwords.

## Quality gates
Every feature branch must open in the target Godot 4 version, pass project parsing/import checks, and receive a build/export check before review. No direct feature work on `main`.
