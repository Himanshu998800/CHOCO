# Technical Architecture

## Current state
- The current ten-phase roadmap and phase exit gates are documented in `FULL_GAME_PLAN.md`.
- No existing Roblox Studio project was present in the workspace at kickoff.
- `studio/BuildPhase1.luau` is a one-shot Edit-mode base generator for a blank place. It creates geometry under `Workspace/ChocoChaos_Phase1` and replaces that root, so do not rerun it on the current live place.
- Current targeted passes include `studio/Phase1SeparateLobbyMapPass.luau`, `studio/Phase1BakeOrDieLobbyPass.luau`, `studio/Phase1LobbyChocolateBorderPass.luau`, `studio/Phase1LobbyLargeChocolateWallsAndPremiumPaths.luau`, and `studio/Phase1LobbyFacingAndQueuePass.luau` for lobby/map positioning and lobby layout, plus the existing town/home passes. Run the bakery lobby pass, compact border pass, tall chocolate wall/path pass, then the facing/queue pass. `studio/Phase1LobbyReadyPass.luau` is a legacy preparation pass; do not rerun it after the Bake or Die redesign.
- `studio/ChocoChaosQueueService.server.luau` is installed in `ServerScriptService` as `ChocoChaosLobbyQueueService`. Touching either a square pad or its outer join plate queues the player; each queue is capped at four, activates its invisible collision walls, updates its status sign, and can be left through a ProximityPrompt. Match teleporting is not wired. Queue functionality has not been play-tested.
- Current live Studio `Place1.rbxl`, `Downloads/Place1.rbxl`, and project `CHOCO_CHAOS.rbxl` are synchronized. The saved scene has 4,689 workspace descendants (4,355 under `ChocoChaos_Phase1`), an expanded town, and an isolated 320×280 lobby bounded by invisible walls. The lobby has 224 sand tiles, continuous 36-stud chocolate walls with no gate, four square queue pads, exactly three buildings (bakery, Character Shop, Daily Spin), one premium paver network, and three floor chocolate models. Extra recipe/exhibit/quest structures were removed. All 100 chocolate models remain in `ServerStorage`; six are displayed at the bakery counter. Static lobby character display parts are anchored.
- Current player/creature designs are part-based visual concepts and require Studio review/refinement before completion.
- Testing/playtesting is deferred as requested; no test suite was added or run.
- Owner-approved expanded Phase 1 targets are 45 zombie visuals, 33 boss visuals, 100 chocolate designs, and visual forms for the 16 prompted weapons. Deliver them in asset batches, not as gameplay systems.
- The lobby bakery, Character Shop, and Daily Spin face into the shared southern courtyard. The Daily Spin pavilion was rotated to face its paved approach. The lobby and town have separate physical map areas in the current place. Separate Roblox PlaceIds and queue-to-map teleporting remain Phase 2 tasks; the lobby chocolate and equipment displays remain static.
- NPC purchase audio, showcase animations, machine behavior, and functional leaderboards are later-phase systems.
- The owner has requested a player-run Chocolate Shop loop: the team processes and mixes chocolate, restocks the tables, NPCs buy stock, and players earn points. The project already uses individual Choco Coins; use that currency as the planning meaning of “points” until confirmed otherwise. The production, NPC sales, and payout systems are not yet implemented.
- Injured players are intended to buy healing at the separate Healing Shop, and guns at the Gun and Weapons Shop. These purchase systems are planned for Phase 7; prices, item effects, stock, and gun unlock rules remain open. Do not add permanent gun data under the current save rules.
- Use server-authoritative validation for sales, currency awards, healing purchases, gun purchases, stock, and inventory. No such transaction system exists in the current visual-only town shops.

## Conventions
- Organize generated geometry into named Models and folders.
- Prefer a small number of Roblox-native parts and coherent materials/colors.
- Visual-only assets must not imply functional inventory, crafting, or combat. The lobby touch queues are functional staging only and do not start or teleport to a match.
- Later gameplay must use server-authoritative logic and validated remotes as specified in the master prompt.

## Phase 1 generation workflow
1. For a new blank place only, run `studio/BuildPhase1.luau` in Edit mode.
2. For the current project, keep the live `Workspace.ChocoChaos_Phase1` scene and apply only the targeted supplemental passes needed.
3. Review the lobby/town viewport, then save the current place with Studio's Save operation. A local `.rbxl` place saves to its source file.

Studio MCP generated the scene and allowed visual review. The current saved local place is mirrored at `Downloads/Place1.rbxl` and the project root `CHOCO_CHAOS.rbxl`.
