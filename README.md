# Build an AI: Ultimate

A futuristic Roblox AI-factory simulator built with Luau.

## Project layout

- `src/server`: authoritative gameplay systems.
- `src/client`: mobile-friendly player interface.
- `src/shared`: configuration and AI catalog shared by server/client.
- `default.project.json`: Rojo project mapping.

## Current foundation

- Four automatically generated futuristic laboratory plots.
- Server-owned plot assignment and cash economy.
- Passive cash production and production upgrades.
- AI machine interaction prompt.
- Responsive client HUD for cash and production.

## Import into Roblox Studio / compatible editors

This repository uses a Rojo-compatible layout. Build/sync it with Rojo to create the Roblox instances, or copy each Luau file into the matching Roblox Script, LocalScript, and ModuleScript shown in the project mapping.

The game logic is server-authoritative. Never trust client-side cash or upgrade requests.

## Important

DataStore persistence, inventory, AI collection, trading, rebirth, and production animations are planned milestones and are not claimed to be implemented in this initial foundation.
