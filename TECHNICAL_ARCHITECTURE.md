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


## Repository-first full-game source architecture — 2026-11-22

The owner requested completing the source implementation before generating the final .rbxl. The repository now has a Rojo mapping:
- src/shared -> ReplicatedStorage/ChocoChaosShared
- src/server -> ServerScriptService/ChocoChaosServer
- src/client -> StarterPlayer/StarterPlayerScripts/ChocoChaosClient

Codex should merge these source instances into the existing place and preserve Workspace geometry/assets. A direct code-only Rojo build does not include the existing map and must not overwrite the known-good binary checkpoint.

Current source services include PlayerDataService (approved persistent profile fields with a session lease), LeaderboardService (OrderedDataStore rankings), MatchStateService (validated match teleport payload and temporary team/player state), DayNightService (approved five-minute day/night cadence and milestone flags), and MatchmakingService (four touch pads, capacity four each, 30-second countdown, host-selected difficulty, reserved-server teleport and failure recovery).

The separate match PlaceId is not yet configured. Matchmaking must remain disabled until that ID exists. The old Studio queue script is deprecated; do not install it in parallel with the source service. Source code has not been runtime-tested. Gameplay testing remains deferred until the owner asks.


### Survival AI and Town Heart contracts

ZombieService subscribes to DayNightService.NightStarted and Sunrise. It reads explicit per-day/per-difficulty entries from shared ZombieWaveConfig, clones ServerStorage.ChocoChaosZombieTemplates, uses PathfindingService, and targets only living participants, configured defense models, and the Town Heart. Sunrise removes remaining active zombies. TownHeartService uses the Town Heart folder's Health attribute and ends the match when it reaches zero.

WaveConfig is deliberately empty pending approved spawn counts, rare unlock days, and boss order. Each combat template must provide a Humanoid, root part, MaxHealth, MoveSpeed, AttackDamage, AttackRange, and AttackCooldown attributes. The Town Heart and defense models need Health attributes. Display-only gallery models are not combat rigs. No values or schedules are invented, and this AI source has not been runtime-tested.


### Rejoin, chocolate production and shop services

RejoinService uses MemoryStore HashMaps for match sessions and player-to-match mappings. Lobby matchmaking generates a server-side GUID with HttpService:GenerateGUID(false), stores it as the session PrivateServerId, and sets TeleportOptions.ReservedServerId for the first TeleportAsync. Rejoin reuses that same ReservedServerId. MatchStateService validates the destination game.PrivateServerId, PlaceId, JobId, mode, difficulty, exact party capacity and registered user membership. It tracks active participants, stamps the local empty-server deadline synchronously on final departure, and closes the session after the five-minute window. Rejoin is allowed only while the original server heartbeat is fresh; a restarted server is rejected because the full match state is not persisted/restored yet. The legacy ReserveServerAsync / ReservedServerAccessCode path is no longer used.

ChocolateProductionService exposes server-validated remotes for processing creature drops, mixing any non-empty combination of processed creature materials into a selected chocolate catalog item, and restocking finished items. There is no recipe finding or unlock state. Zombie templates contribute team-shared creature drops through DropItemId and DropCount attributes. NPC purchases require configured chocolate SaleMatchCash, CustomerConfig, and a rigged customer template. PayoutBaseMode is GrossPerPlayer with party percentages of 100%, 75%, 60%, and 50%.

ShopService validates match membership, proximity to the correct shop, item configuration, match-wallet balance, and weapon template availability. Healing effects and weapon tools are configured through ShopCatalog; it is currently empty. Weapon grants are match-only and marked UnlimitedAmmo.

Matchmaking, rejoin, production, shop purchases, profile persistence, and combat AI remain untested. MatchPlaceId is not configured.


### Combat and defense contracts

CombatService accepts aim direction only; origin is taken from the server-observed character head/root. It requires active match membership, an equipped Tool marked UnlimitedAmmo, and positive Damage/Range/FireRate attributes. Server raycasts exclude the shooter and only damage models parented to Town.Active Zombies. Weapon input is client-side, but hit validation and damage are server-side.

DefenseService exposes server-authoritative craft/place/move/repair/load APIs. Crafting requires proximity to Town.Crafting Table. Placement is restricted to parts under Town.DefensePlacementZones. Templates are loaded from ServerStorage.ChocoChaosDefenseTemplates. Defense recipes, health, costs, repair prices, and tool attributes are data-driven and remain unconfigured. TurretService targets line-of-sight active zombies and consumes one ammo box per shot; loading a turret consumes exactly 200 shared AmmoBoxes. These modules have not been runtime-tested.


### Loot service contract

LootService attaches ProximityPrompts to NPC home models and, when present, models under Town.Rare Chests. The server validates match membership and proximity, selects from a weighted LootConfig table, marks the location as searched once per match, and grants one configured reward. Supported reward types are Resource, ChocoCoins, Chocolate, Healing, and Weapon. LootedLocations is temporary match state and survives same-server rejoin.

LootConfig is empty pending approved reward quantities, odds/weights, healing amounts, weapon rewards, and rare-chest schedules. The Rare Chests folder and its placement/spawn system have not been authored. This service has not been runtime-tested.


### Character and Daily Spin services

CharacterShopService uses PlayerDataService for persistent Choco Coins and PurchasedCharacters. It validates shop proximity, price, approval, and rig template availability before purchase. CharacterAppearanceService applies a rigged model from ServerStorage.ChocoChaosCharacterTemplates on spawn. SelectedCharacter is session-only; first owned character is the fallback on a new session, preserving the approved persistence boundary.

DailySpinService uses MemoryStoreHashMap with an atomic 24-hour cooldown and weighted rewards. Supported reward types are ChocoCoins and approved characters. DailySpinConfig is empty pending approved reward entries. Character rig replacement and MemoryStore cooldown have not been runtime-tested.


### Queue modes and station map

Matchmaking PadModes are Solo=1, Duo=2, Trio=3, Squad=4. The countdown is 20 seconds. Mode is included in reserved-session records and teleport data, validated by MatchStateService, and surfaced in the queue/rejoin UI.

ChocolateProductionService resolves Creature Scrapper Bowl, Chocolate Mixer Bowl, and Chocolate Stock Tables Top under Town.Chocolate Shop.Chocolate Shop Phase1 Upgrade.Interior Fixtures. The incremental Studio shop pass creates these parts. DefenseService resolves a Town model named Crafting Table; the town visual pass creates it and a resource meter. Placement requires zone parts under Town.DefensePlacementZones, which is currently an empty folder.


### Physical leaderboard rendering

LeaderboardBoardService runs in the lobby Place, reads the configured OrderedDataStore top five through LeaderboardService.GetTop, and updates each physical row SurfaceGui every 60 seconds. The three board model names must match LeaderboardConfig titles and are generated by Phase1LobbyCollectionsPass. DataStore API availability and name resolution require published-experience verification.


### Persistent currency contract

PlayerDataService.AddChocoCoins is the persistent award path used by match-end settlement only: exactly one permanent Choco Coin per full completed in-game day survived, on defeat or Day 333 victory. It asynchronously records lifetime earned totals through PlayerStatsService. Refund calls pass recordEarned=false. NPC chocolate sales mint temporary Match Shop Cash through MatchStateService; zombie kills, loot, and Daily Spin never grant currency.

Character Shop purchases spend persistent Choco Coins. Match Healing/Weapon shops, Town Heart upgrades, and defense repairs spend temporary Match Shop Cash. The HUD exposes the corresponding wallet attributes. This flow depends on profile locks/DataStore availability and is untested.


### NPC shopper service

NPCShopperService reads CustomerConfig, requires a rigged model under ServerStorage.ChocoChaosCustomerTemplates, and uses the named Customer Spawn Point and Customer Checkout Point inside the main Chocolate Shop. It pathfinds customers to checkout and calls ChocolateProductionService.TryCustomerPurchase for stocked items. The old timer-only purchase loop was removed. CustomerConfig, customer rig, chocolate sale prices and customer spawn settings are still unconfigured; payout mode is GrossPerPlayer; service fails closed.


### Boss encounter contract

BossService subscribes to DayNightService.NightStarted. It resolves BossConfig.BossesByDay for scheduled boss nights and BossConfig.FinalBossId on MaximumDay, then calls ZombieService.SpawnBoss. Boss rigs are loaded from ServerStorage.ChocoChaosBossTemplates and use the shared zombie AI. Required rig attributes are HumanoidRootPart, Humanoid, MaxHealth, MoveSpeed, AttackDamage, AttackRange, and AttackCooldown. BossConfig and templates remain empty pending approved content.


### Creature roster data

ZombieRosterConfig and BossRosterConfig contain the 45 and 33 candidate identities from PROJECT_BIBLE.md. They are intentionally separate from ZombieWaveConfig and BossConfig: identity catalogs do not authorize stats, abilities, spawn schedules, boss-day order, or difficulty balance.


### Weapon catalog contract

WeaponRosterConfig stores the 16 exact master-prompt display names: Knife; Sword; Desert Eagle; Revolver; Semi-Automatic Pistol; Pump Shotgun; Barrel Shotgun; sk12; ump; m416; akm; p90; minimum; laser gun; rocket launcher; grenade laucher. ShopCatalog.Weapons remains empty until each weapon has an approved ToolTemplate, price, and server-read Damage/Range/FireRate attributes. CombatService already supports the generic Tool contract.

Chocolate sale payout uses GrossPerPlayer: perPlayer Match Shop Cash = SaleMatchCash × PartySalePayoutPercent[partySize] / 100. The approved percentages are 100/75/60/50 for party sizes 1/2/3/4. SaleMatchCash remain unconfigured; sales cannot pay until approved prices are supplied.


## Full-game source content pipeline — 2026-11-22

- TownHeartConfig records the approved baseline of 100 starting HP and 1,000 maximum HP. UpgradeAmount and UpgradeCost are deliberately nil until owner approval. TownHeartService creates the world health bar and a server-validated ProximityPrompt upgrade path that stays disabled until both values are configured.
- studio/GenerateCreatureRigTemplates.luau reads ZombieRosterConfig, BossRosterConfig, and CharacterCatalog after the Rojo shared tree is merged. It creates original R6 rig templates in ServerStorage for 45 zombies, 33 bosses, Chocoman, Chocogolem, and one Chocolate Customer. It preserves non-generated custom rigs and does not assign gameplay balance/drop/schedule attributes.
- ZombieService and NPCShopperService apply root-height offsets based on generated rig scale.
- CustomerConfig now references the generated template name, but spawn pacing remains owner-configured.
- The Settings/Recipes/Inventory client panel is source-mapped under src/client.
- The source-mapped MatchmakingService and ChocolateShopDoor scripts are the only active queue/door controllers. Do not manually install the legacy studio scripts with similar responsibilities.


## Weapon and defense visual template generation — 2026-11-22

- studio/GenerateWeaponDefenseTemplates.luau reads WeaponRosterConfig and generates 16 stylized chocolate/candy Tool templates under ServerStorage.ChocoChaosWeaponTools. Tool names use the stable roster IDs.
- The same pass creates five defense Models under ServerStorage.ChocoChaosDefenseTemplates: Wooden Fence, Metal Fence, Spikes, Turret, and Advanced Turret.
- Templates are original, non-realistic game props. The generator does not assign Damage, Range, FireRate, MaxHealth, prices, material costs, repair costs, or turret attributes. Runtime purchase/crafting remains fail-closed until the matching catalogs are approved and configured.


## Match-end and return-to-lobby flow — 2026-11-22

- MatchResultService subscribes to MatchState.MatchEnded, sends a structured result payload to all still-present match participants, and only authorizes players recorded in that ended session to request a return.
- ChocoChaosMatchResult.client.luau displays the Day 333 victory, Town Heart defeat, or generic match-end result and exposes a return action.
- GameConfig.Matchmaking.LobbyPlaceId defaults to 0. ReturnToLobby remains fail-closed until a real Lobby PlaceId is configured. No match settlement amounts or revive costs are assumed.


## Static readiness audit

- studio/ValidateChocoChaosReadiness.luau performs a read-only inspection after Rojo source and Studio content passes are merged. It checks map landmarks, queue pads, shop stations, leaderboards, ServerStorage rig/tool/defense templates, gameplay configs, and separate PlaceIds.
- It reports blockers and warnings only. It does not write to the place, generate the RBXL, or start a Play session.


## Currency boundaries

`PlayerDataService.ChocoCoins` is the permanent profile wallet. `MatchStateService.MatchCash` is a per-match wallet that resets at match start. `ChocolateProductionService.TryCustomerPurchase` is the sole Match Cash minting path and pays only from an NPC chocolate sale. ShopService, TownHeartService, and DefenseService spend Match Cash. Zombie death records kill stats and creature crafting drops only; it never grants currency. Loot and Daily Spin do not grant permanent Choco Coins. DayNightService records each completed survival day once per participant. MatchResultService grants one permanent Choco Coin per completed day on both defeat and victory. PlayerDataService persists the lifetime best completed survival day for the global overhead badge.


## Currency decision clarification — 2026-11-27

This section supersedes older planning text in this document that described chocolate sales, loot, kills, Daily Spin, or match shop purchases as persistent Choco Coin activity. NPC chocolate sales pay temporary Match Shop Cash only; the only permanent Choco Coin award is 1 per full completed in-game day survived at match end, on defeat or Day 333 victory. Character Shop spends persistent Choco Coins. Match Healing/Weapon shops, Town Heart upgrades, and defense repairs spend temporary Match Shop Cash. Zombie kills, loot, and Daily Spin never grant currency.


## Active source contract addendum — 2026-11-27

The current `chatgpt.md` contract supersedes older historical notes above where they conflict. Current source behavior and constraints:

- Matchmaking is a screen-GUI workflow with Solo/Duo/Trio/Squad capacities 1/2/3/4, host-selected difficulty, full-party Start, and a 20-second countdown after Start. Start, Cancel, and Leave are GUI actions; physical status signs and leave prompts are retired.
- Server queue controls prevent countdown resets from repeated Start requests and prevent difficulty changes while countdown is active. Client controls mirror these restrictions.
- Day and night each last five minutes; Blood Moon is every five days; boss night every ten days; Day 333 is the victory boundary.
- Chocolate sales grant temporary Match Shop Cash only. Permanent Choco Coins settle at one per full completed in-game day survived at match end. Zombie kills, loot, and Daily Spin never mint currency.
- Only ChocoCoins, PurchasedCharacters, and BestDaysSurvived persist. All match state is temporary; same-server rejoin restoration is supported, but full snapshot recovery after server restart is not.
- Match PlaceId and Lobby PlaceId are zero/unconfigured, so cross-place matchmaking and return-to-lobby remain disabled. Unapproved gameplay values/configuration stay fail-closed.
- Preserve the existing map and tracked RBXL. Do not run blank-place generators, Play tests, publish, or replace the binary place without explicit owner authorization. Static source review is not runtime verification.

## Reserved-session and persistence hardening — 2026-11-27

The active `RejoinService` contract now includes:

- Session joins validate registered membership, actual `game.PlaceId`, original difficulty/mode, and exact party capacity derived from Solo/Duo/Trio/Squad. Session creation enforces the same capacity mapping.
- MemoryStore join-registration and empty-server presence updates retry transient request failures with bounded retries. Reserved-server heartbeat updates retry transient errors rather than permanently stopping after one failure.
- `PlayerRemoving` stamps the local empty-server deadline synchronously before background persistence begins. The five-minute expiry is enforced locally and from the stored `EmptySince` value, including the exact expiry boundary. Older disconnect tasks cannot overwrite a later same-user rejoin/disconnect cycle.
- Match shutdown marks the session locally closed before the yielding MemoryStore close update. In-flight join registration rechecks that local close state before creating match state. Heartbeat loops also stop on local closure.
- Lobby rejoin teleports track pending requests and restore the Retry Rejoin UI on asynchronous `TeleportInitFailed` or timeout. Match return-to-lobby uses the same retry feedback pattern.
- Matchmaking launch requires finite positive integer Match and Lobby PlaceIds; the return UI/handler validates Lobby PlaceId using the same rules. Both values currently remain zero, so cross-place launch/return are intentionally blocked.

`PlayerDataService` computes profile session-lock expiry timestamps inside the `UpdateAsync` transform callbacks for both acquisition and renewal/save. Its lease duration remains 120 seconds and the configured autosave interval remains 60 seconds.

The read-only readiness validator now verifies the current MatchState and RejoinService lifecycle APIs, but has not been run in Studio in this session. These changes are static-source reviewed only; MemoryStore, DataStore, teleport, rejoin, and multiplayer runtime behavior remains unverified.
