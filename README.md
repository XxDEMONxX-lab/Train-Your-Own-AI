# Build an AI: Ultimate

A futuristic Roblox AI-factory simulator built with Luau.

## Core progression
1. **Manual laboratory:** Operate the AI fabricator and earn starting production.
2. **Research upgrades:** Invest cash to improve production through ten research tiers.
3. **Workforce automation:** Hire workers at the workforce station. Each worker adds automatic production.
4. **Ultimate AI Data Center:** Reach research tier 10 to unlock the data-center facility and a 3x production multiplier.

## Current systems
- Four generated laboratory plots with server-owned player assignment.
- Server-authoritative cash, production, research upgrades, and worker hiring.
- Worker hiring station with escalating costs and a configurable workforce cap.
- Ten research levels and a final data-center unlock.
- Mobile-friendly dashboard showing cash, output, worker count, and facility tier.
- Shared configuration and AI rarity catalog.
- Rojo-compatible project mapping.

## Project layout
- `src/server`: authoritative gameplay systems.
- `src/client`: player interface.
- `src/shared`: shared configuration and AI catalog.
- `default.project.json`: Rojo mapping.

## Import
This repository uses a Rojo-compatible layout. Sync it with Rojo or create the matching Roblox Script, LocalScript, and ModuleScript instances in a compatible editor.

## Not yet implemented
Persistent DataStore saves, full AI inventory/collection, trading, rebirth, worker pathfinding/animations, machine animation, and comprehensive multiplayer testing remain future milestones. The current worker system provides server-authoritative hiring and automated production, but workers are not yet animated NPCs.
