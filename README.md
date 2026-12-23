# Train Your Own AI — UI Version 6.0 + Gameplay Expansion

A Roblox computer-building, AI-training and data-center tycoon simulator built with Luau.

## Version 2.0 foundation
- Server-side DataStore persistence using the `BuildAnAIUltimate_PlayerData_v2` store.
- Validated save schema with bounded numeric values and a 60-second autosave loop.
- Saves cash, research, workers, AI generation, supplies, infrastructure flags and purchased facility IDs.
- Rebuilds worker display models and purchased facility structures when a player rejoins.
- Load/save failures are protected with `pcall` and logged for diagnosis.
- Redesigned plot environment with illuminated floor grid, campus entry apron, structural ribs, entrance signage and lighting.
- UI Version 3.0: mobile-first management dashboard with Home, Build, Research, Workers and Shop navigation.
- Compact live status strip for cash and effective production per second.
- Dedicated power, thermal, cable, cooling, AI training, workforce and network telemetry panels.
- Facility shop with requirement review and purchase confirmation; all purchases remain server-validated.
- Toast notifications, responsive scaling and animated button feedback.
- Facility shop refactored to a single server remote listener instead of one listener per player.
- DataStore access must be enabled in Studio for testing; published experience permissions and runtime testing are still required.

## UI Version 6.0
- Redesigned command-center home overview with model quality, dataset size, server health and live training progress.
- Expanded Build diagnostics for installed hardware, cable links, power, cooling and breaker state.
- Expanded AI Training progress display and Data Center health/dataset monitoring.
- Added a first-session facility tutorial after initial model naming.
- Added a local notification history and achievement-unlock celebrations.
- Added a UI animation toggle and retained responsive mobile scaling.
- Added a daily-rewards preview panel; daily claim rewards are intentionally not active until a server-authoritative claim, cooldown and persistent reward ledger are implemented.
- All displayed progression is read from server-owned player attributes. The UI does not grant currency, items, achievements or progression.

## Power, thermal and workforce simulation
- Server-authoritative power capacity and facility demand calculations.
- Five purchasable generator capacity upgrades; upgrade level persists across sessions.
- Power deficit reduces passive income efficiency.
- Server-side heat simulation, hysteresis-based overheat recovery and cooling-unit heat reduction.
- Generator indicator changes state for normal, power-deficit and overheated conditions.
- Five physical stage-specific facility shells with open-front access, shown according to network stage.
- Workers are assigned Engineer, Researcher, Technician, Security or Manager roles and display their role above their model.
- Server-created worker NPC visuals patrol between their home position and role-specific workstations using TweenService.
- The HUD reports power demand/capacity, heat percentage and overheat status.

## Main progression
1. Begin in a small manual AI laboratory.
2. Earn cash and buy industrial supply crates.
3. Install compute modules, connect the physical power/data cable and activate liquid cooling.
4. Train AI from Generation 1 through Generation 10. Each generation adds a 25% production multiplier over the previous generation.
5. Hire workers to automate the lab and scale production.
6. Reach Generation 9 to unlock the physical Stage 5 AI data center; reach Research Level 10 and Generation 10 to activate the Ultimate AI Core production bonus.

## Five-stage network progression
- Stages 1-3 use one main router with 10 physical network ports.
- Stage 4 expands the network to 4 routers (40 total ports).
- Stage 5 expands the network to 8 routers (80 total ports).
- Network stage follows AI Generation: Gen 1-2 = Stage 1, Gen 3-4 = Stage 2, Gen 5-6 = Stage 3, Gen 7-8 = Stage 4, Gen 9-10 = Stage 5.
- Expansion routers are revealed in the plot as each stage unlocks.

## Redeem codes
- Codes are validated and rewarded exclusively by the server.
- Each code can be redeemed once per player; redemption history is stored in the existing player DataStore.
- The Shop tab includes a mobile-friendly redeem-code panel.
- Eight active codes: `BUILD2026`, `AIULTIMATE`, `DATACENTER`, `NEURALBOOST`, `POWERUP`, `WORKFORCE`, `SERVERSTACK`, and `ULTIMATE2026`.
- Edit rewards in `src/server/Services/RedeemCodeService.lua` to add, change or retire codes.

## Facility shop
- A mobile Shop button opens a scrollable facility catalogue.
- Mega Server Hall: Gen 3 + Stage 2.
- Quantum Cooling Tower: Gen 5 + Stage 3.
- Network Campus: Gen 7 + Stage 4.
- Mega Data Center: Gen 9 + Stage 5.
- Each purchase costs in-game cash, creates a large structure on the player's plot and adds production per second.
- Purchases and progression requirements are validated on the server.

## Server-side anti-cheat
- Dedicated module folder: `src/server/AntiCheat`.
- Server-side character movement anomaly checks with spawn/teleport grace windows.
- Server-side WalkSpeed and JumpPower sanity checks.
- Per-player remote-event rate limiting and malformed shop payload validation.
- Suspicion scoring, server warning logs and escalating enforcement after repeated detections.
- Trusted developer exemptions can be configured using Roblox UserIds in `Config.AntiCheatExemptUserIds`.
- Enforcement is conservative and may require tuning for future vehicles, movement abilities or server teleports.
- This is a defence-in-depth layer, not a guarantee against every exploit. All new client remotes and gameplay rewards must be validated server-side.

## Ten AI generations
1. Basic Neural Core
2. Adaptive Neural Network
3. Deep Learning Matrix
4. Computer Vision Engine
5. Conversational Intelligence
6. Autonomous Agent Core
7. Multi-Agent Swarm
8. Quantum-Inspired Processor
9. Superintelligence Matrix
10. Ultimate AI Core

These are fictional game tiers and progression labels.

## Realistic infrastructure loop
- Use the Supply Orders terminal to buy crates containing compute modules, cable spools and cooling units.
- At the cable port, consume a cable spool to connect the power and data link. A visible cable beam appears.
- At the cooling station, install a cooling unit to bring liquid cooling online.
- At the AI Training console, pay the generation research cost and consume a compute module. Training takes 30 seconds.
- Repeat the supply and training loop until Generation 10.
- Stage 5 opens at AI Generation 9. The final Ultimate AI Core bonus requires both Research Level 10 and AI Generation 10.

## Implemented systems
- Four generated player laboratory plots.
- Server-authoritative cash, passive production, research upgrades and worker hiring.
- Ten-stage AI training progression and generation-based production bonuses.
- Supply ordering, inventory attributes, physical cable connection and cooling activation.
- Stage 5 multi-floor data center unlocks at Gen 9; the final AI Core production bonus is gated behind maximum research and Gen 10.
- UI Version 4.0 mobile-first management interface with operations telemetry, worker role distribution, inventory, live progression statistics, milestone achievements and adjustable UI scaling.
- The achievements panel derives unlock status from current server-owned progression attributes; achievements are informational and do not grant unvalidated client-side rewards.
- The statistics panel displays current progression and production values, not lifetime totals. The settings panel currently provides an adjustable interface scale.
- The UI includes no Research Tree in Version 4.0, as requested.
- Rojo-compatible project mapping.



## Manual assembly, AI evaluation and physical expansion (new gameplay systems)
- Buy an industrial supply crate to receive manual hardware parts and four patch cables in addition to the existing supplies.
- Pick up the Neural CPU, Memory Modules, AI Accelerator GPU, Power Supply and Cooling Fan at the parts depot, carry each to its matching physical socket and install it individually.
- Route four separate patch cables: CPU power, GPU power, data bus and cooling control. AI generation training is gated until all four hardware components and all four patch links are installed, in addition to the existing power/data cable and cooling requirements.
- Main circuit breaker trips under sustained overload; reset it at the physical breaker panel after its safety delay. A tripped breaker limits power efficiency to 10%.
- Run AI benchmarks at the physical test bench after Generation 2 and complete assembly. Results award D, C, B, A or S grades; best scores are saved to a global OrderedDataStore Top Models leaderboard.
- Physical location labels progress from Startup Garage to City Loft, Brick Warehouse, Network Campus and Ultimate Data Center while preserving the existing five-stage progression.
- New profile fields are normalized and saved in the existing player DataStore. Global leaderboard writes require Roblox DataStore access in a published/test-enabled experience.
- All new interactions are server-authoritative ProximityPrompts and use the existing anti-cheat prompt validation. These systems have not yet been tested in Roblox runtime.

## Ultimate AI Data Center (Stage 5)
- Stage 5 is a large, multi-floor computer data center; the endgame is entirely digital AI development, not physical robot construction.
- The final facility contains 30 server racks across three levels, eight GPU compute clusters, model-storage infrastructure, cooling equipment, power distribution and a central operations control room.
- The multi-floor data-center interior activates at Stage 5 (AI Generation 9). Reaching AI Generation 10 and Research Level 10 activates the final Ultimate AI Core bonus.
- AI training runs as a server-authoritative timed process. The mobile Data Center page reports rack availability, GPU clusters, storage, compute load, throughput and live training progress.
- Server and GPU counts are configuration-driven. These are in-game simulation metrics, not real-world hardware benchmarks.

## Project layout
- src/server: authoritative gameplay systems.
- src/server/Services: economy, plots, upgrades, workers, infrastructure and AI training.
- src/client: mobile dashboard.
- src/shared: shared configuration and AI catalog.
- default.project.json: Rojo mapping.

## Setup
Sync this repository with Rojo or create matching Script, LocalScript and ModuleScript instances in a compatible Roblox editor. The src/shared folder maps to ReplicatedStorage.Shared; src/server/Services maps to ServerScriptService.Services.

## Testing and future work
The code is committed but has not yet been synced into Modern Studio or tested in Roblox runtime. Physical delivery vehicles, detailed cable routing, animated worker NPC routines, machine animations, deeper role-specific worker productivity, interactive work tasks, physical cable routing and full multiplayer QA remain future tasks. The current cable system creates a visible beam after the player uses a cable spool; it is a first infrastructure milestone, not a freeform cable-placement simulator.


## UX Version 7.0

- Context-aware next-step recommendations based on server-owned progression, infrastructure, training and inventory attributes.
- One-tap shortcuts from the command center to Build, Research and Shop.
- Recommended-action routing to the relevant management page.
- Mobile navigation automatically reveals the selected tab in the horizontal tab strip.
- Reopening a management page returns its scroll position to the top for predictable navigation.
- Existing purchase confirmation and server-authoritative validation remain in place.
- Guidance is informational only: it does not award currency, items, upgrades or progression.


## UX Version 8.0

- Facility Assistant prioritizes actionable blockers using server-owned power, thermal, training, server-health, inventory and progression state.
- Shop search and rotating filters for all items, currently affordable items, and generation/stage-unlocked facilities.
- Facility cards display production gain and a simple estimated payback period (purchase price divided by added production per second); this is a comparison aid, not a guarantee of actual profit or time-to-break-even.
- Compare mode lets players select two facilities and review their costs, production gains and estimated payback side by side.
- Research page records generation advancements and benchmark score changes during the current client session only. This history is not persistent across rejoins.
- Worker management displays the assigned role distribution for Engineer, Researcher, Technician, Security and Manager roles.
- Data Center operations alerts surface critical server-health, overheating, breaker and paused-training conditions.
- Generation advancement triggers a milestone notification.
- All UX 8.0 features are informational and navigation-focused. Purchases, training, currency, worker hiring and progression remain server-authoritative.
- Roblox Studio runtime, mobile-device interaction and Luau runtime testing are still required after Rojo sync.
