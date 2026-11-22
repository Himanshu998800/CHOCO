# Choco Chaos — ChatGPT Project Notes

## Project

Choco Chaos is a Roblox survival game set in a chocolate-themed town. The active place is `CHOCO_CHAOS.rbxl`; Luau build passes and the queue service are kept in `studio/`. The ten-phase roadmap, current progress, asset inventory, design decisions, and technical notes are in the companion Markdown files at the project root.

## How to work on this project

- Follow `FULL_GAME_PLAN.md` and finish the active phase before starting the next one.
- Work on one requested feature at a time. Keep changes targeted; do not replace whole scripts to fix a small bug.
- The owner wants gameplay testing deferred until requested. Avoid starting a Play session or adding/running tests unless the owner asks.
- Preserve the existing place and use focused Studio passes. Do not run `studio/BuildPhase1.luau` on the current game; it is a blank-place generator that replaces the Phase 1 root.
- Save the Studio place after an explicitly requested save or a completed change; keep `CHOCO_CHAOS.rbxl` synchronized with the latest saved `Downloads/Place1.rbxl` when both are available.
- Keep display-only models clearly separate from gameplay systems. Do not imply that static chocolate, weapon, zombie, or boss displays are functional inventory or combat.

## Current phase and project state

Phase 1, Visual Foundation, is still in progress. The project has a separated town and lobby in one Roblox place. Phase 2 is where separate Roblox places and queue-to-map teleporting are planned.

The lobby is 320 × 280 studs with tiled ground and invisible outer bounds. It has continuous chocolate perimeter walls with no gate, four square game pads, one Choco Bakery, one Character Shop, one Daily Spin pavilion, premium paths, and three floor chocolate displays. All three buildings face into the lobby courtyard. The queue service accepts touch on either a pad or its join plate, tracks up to four players per pad, activates invisible queue walls, updates its status sign, and provides a leave prompt. Queue behavior has not been play-tested.

The town contains 16 furnished NPC homes, three town shops, the Town Heart, and visual creature displays. The 100-design chocolate catalog is stored in `ServerStorage.ChocoChaosChocolateCatalog`; six designs are shown at the bakery counter. The current visual targets are 45 zombie types and 33 boss types. Static lobby display characters are anchored.

The planned match loop has players cooperatively run the Chocolate Shop: process creature drops, mix chocolate, restock the tables, and sell automatically to NPC customers. Players earn points/Choco Coins and can buy healing at the Healing Shop when injured or buy guns from the Gun and Weapons Shop. These game systems are not implemented yet. Use existing Choco Coins as “points” for planning unless the owner asks for a separate score; do not invent prices, healing effects, stock rules, or permanent gun ownership.

## Useful files

- `FULL_GAME_PLAN.md` — 10-phase roadmap and phase exit gates.
- `PROGRESS.md` — completed work, current status, and remaining work.
- `TECHNICAL_ARCHITECTURE.md` — Studio structure, services, and workflow constraints.
- `ASSET_TRACKER.md` — visual assets and completion status.
- `LOBBY_DESIGN_REFERENCES.md` — lobby footprint and layout.
- `studio/ChocoChaosQueueService.server.luau` — touch queues and leave prompt.
- `studio/Phase1LobbyFacingAndQueuePass.luau` — lobby building facing, spin path, and queue touch settings.
