# Choco Chaos — ChatGPT Project Notes

## Project

CHOCO CHAOS is a Roblox co-op chocolate-town survival game. The repository is source-first: `default.project.json` maps `src/shared`, `src/server`, and `src/client`. The tracked `CHOCO_CHAOS.rbxl` is an older saved-place checkpoint and is not automatically updated by GitHub source changes.

## Current authoritative state — 2026-11-27

- Phase 1 visual foundation and the full-game source are still in progress. Do not claim the game is release-ready until source is synchronized into the existing place, Studio-only asset/map passes are applied, the read-only validator is run, and owner-authorized runtime/multiplayer tests pass.
- Lobby matchmaking is GUI-only: Solo, Duo, Trio, Squad with capacities 1/2/3/4. Host chooses difficulty, Start requires a full party, and a 20-second countdown begins only after Start. The screen GUI provides Start, Cancel, and Leave; no physical queue status sign or Leave Queue ProximityPrompt is part of the current design.
- Matchmaking and return-to-lobby remain disabled until their respective PlaceIds are configured in `GameConfig`.
- Match loop: five-minute day and five-minute night, Blood Moon every five days, boss night every ten days, and Day 333 victory. Zombie/boss schedules and combat balance remain disabled until owner-approved configuration and validated rigs are available.
- Currency is strictly split: NPC chocolate sales grant temporary Match Shop Cash only. Permanent Choco Coins are awarded at match end at exactly one coin per full completed in-game day survived, on defeat or Day 333 victory. Character Shop spends persistent Choco Coins. Match Healing/Weapon shops, Town Heart upgrades, and defense repairs spend temporary Match Shop Cash. Zombie kills, loot, and Daily Spin never grant currency.
- Persistent profile allowlist: `ChocoCoins`, `PurchasedCharacters`, and `BestDaysSurvived`. Match cash, inventory, resources, and purchased match weapons are temporary.
- Rejoin is limited to the original reserved server during its five-minute empty-server window. Same-server in-memory inventory restoration exists in source; full match snapshot recovery after server restart is not implemented.
- All unapproved prices, rewards, recipes, material yields, combat/effect values, defense costs, and upgrade values must remain fail-closed. Never invent or silently approve balance.
- Preserve the existing Roblox map. Do not run the blank-place `studio/BuildPhase1.luau` generator against the current place. Apply additive Studio passes only after inspecting their documented scope.
- Do not start Play tests, publish, or replace the tracked RBXL unless the owner explicitly authorizes it. Static source review is not runtime verification.

## How to work on this project

- Read `FULL_GAME_PLAN.md`, `TECHNICAL_ARCHITECTURE.md`, `ASSET_TRACKER.md`, and the latest `PROGRESS.md` before substantial changes.
- Audit the active source paths and current config contracts before editing. Make small targeted fixes; do not replace entire services for a narrow bug.
- Prefer one meaningful commit for a coherent batch, and update both `PROGRESS.md` and these project notes whenever a material issue is found or fixed.
- Do not call display-only models functional inventory, combat, or interactive assets.
- Keep the readiness validator read-only. It checks source/config/map prerequisites in Edit mode; it does not prove runtime correctness.

## Useful files

- `FULL_GAME_PLAN.md` — 10-phase roadmap and phase exit gates.
- `PROGRESS.md` — completed work, current status, and remaining work.
- `TECHNICAL_ARCHITECTURE.md` — Studio structure, services, and workflow constraints.
- `ASSET_TRACKER.md` — visual assets and completion status.
- `LOBBY_DESIGN_REFERENCES.md` — lobby footprint and layout.
- `studio/ChocoChaosQueueService.server.luau` — touch queues and leave prompt.
- `studio/Phase1LobbyFacingAndQueuePass.luau` — lobby building facing, spin path, and queue touch settings.


## Latest owner-approved Phase 1 additions — 2026-11-22

- Queue pads are four distinct modes: Pad 1 Solo (1 player), Pad 2 Duo (2), Pad 3 Trio (3), and Pad 4 Squad (4). Touching the pad or join plate joins the queue; the accessible Join Queue prompt on the join plate is also supported. The 20-second countdown starts only after the host presses Start on the screen GUI. Players use the screen-GUI Leave control; no physical Leave Queue prompt or status sign is required.
- Queue countdown completion currently displays a ready state only. Match teleporting is still a Phase 2 task; do not claim a match starts until that system exists.
- Expand the town from 16 to 24 furnished NPC homes, refine the main road, give the Town Heart a clear plaza, and connect the main Chocolate Shop entrance to its forecourt.
- The main Chocolate Shop gets an actual open doorway, hinged open/close door, framed glass windows, and interior display fixtures.
- Add Settings, Chocolate Collection, and Inventory navigation panels through studio/ChocoChaosHubGui.client.luau. Settings currently has a local master-audio toggle; Chocolate Collection and Inventory show honest empty states until their gameplay data systems exist.
- New Studio passes: studio/Phase1TownHeartHomesRoadPass.luau and studio/Phase1ChocolateShopInteractionPass.luau.
- Legacy scripts under studio are not the active runtime implementation. Use src/server/Services/MatchmakingService and src/server/ChocolateShopDoor through default.project.json; ChocoChaosHubGui is source-mapped under src/client.
- studio/PHASE1_UPDATE_INSTALL.md contains the manual Studio application steps. GitHub source edits do not modify the open Studio scene or the binary .rbxl automatically.
- No Play test or phase transition is authorized. Apply the passes in Edit mode, save the place, and wait for the owner to request testing.


## Owner direction — repository-first full game

The owner now wants the complete game's source implemented in GitHub before generating the final .rbxl. Codex should merge src into the existing map and preserve Workspace geometry; a code-only Rojo build is not a complete game place.

Source structure: default.project.json maps src/shared, src/server, and src/client. Server systems are server-authoritative. Keep the ten-phase feature dependencies as the implementation guide, but source work can proceed without generating a binary place between phases.

Current source systems: player profile persistence for lobby Choco Coins and purchased characters; global leaderboards for days survived, zombie kills, and lifetime Choco Coins earned; teleport-data match initialization; five-minute day/five-minute night cycle; Blood Moon cadence every five days; boss-night flag every ten days; Day 333 victory boundary; four touch queues with capacities 1/2/3/4, a host-started 20-second countdown, host-selected difficulty, and reserved-server launch contract.

Matchmaking is disabled until Config.Matchmaking.MatchPlaceId is set. The previous studio queue service is deprecated and must not be installed alongside the source MatchmakingService. Gameplay testing remains deferred until explicitly requested. Do not invent unapproved prices, effects, material yields, crafting costs, weapon balance, or rewards.


### Survival AI foundation

ZombieService now provides the server-side pathfinding/targeting/attack loop, spawns only from an explicit per-day/per-difficulty WaveConfig, and clears active zombies at sunrise. It only targets living match players, configured defenses, and the Town Heart; it does not target houses, shops, or production machines. TownHeartService ends the match when configured Heart health reaches zero. ZombieWaveConfig remains empty, and combat-ready rig templates plus approved balance/schedule attributes are required before enemies can spawn. This source is untested.


### Matchmaking / rejoin / production / shops

Matchmaking now reserves a server and registers session/user mappings in MemoryStore. The match server heartbeats the session; if the last player leaves, the five-minute rejoin window begins. A lobby UI offers rejoin. Rejoin is only supported while the original reserved server process remains alive; full match-state snapshot restore after server restart is not implemented.

ChocolateProductionService provides server-authoritative creature processing, any-combination manual mixing with no recipe unlocks, player chocolate inventory, stock restocking, and a configurable automatic stock-sale hook. ShopService provides server-authoritative healing and weapon purchases from match Choco Coins. Client panels exist for production and shops.

ChocolateRecipeConfig has empty CreatureProcessing and SaleCoins maps. MixOutputCount=1 and PayoutBaseMode=GrossPerPlayer with 100/75/60/50 party percentages. Healing effects, weapon catalog/tool assets, material yields, chocolate sale prices, and customer spawn settings remain open. No tests have been run.


### Combat and defenses

CombatService now handles server-validated hitscan weapon fire. Tool templates must provide Damage, Range, and FireRate; the server enforces match membership, equipped tool, UnlimitedAmmo, fire-rate limits, server raycasts, and zombie-only damage. DefenseService provides craft/place/move/repair/turret-load APIs, and TurretService targets visible active zombies and consumes one AmmoBox per shot after the approved 200-box load. A client crafting/defense panel is included. DefenseConfig, weapon Tools, defense templates, the Crafting Table and placement zones are not configured yet. These systems remain untested.


### Loot

LootService adds server-owned search prompts to NPC homes and supports future rare chests. It tracks each location once per match and grants configured shared resources, match coins, finished chocolate, healing, or weapon Tools. LootConfig is empty; amounts, weighted chances, healing values, weapon rewards, and rare chest spawn rules are intentionally not guessed. No tests have been run.


### Character shop and Daily Spin

CharacterShopService uses persistent PurchasedCharacters and Choco Coins, validates proximity/prices, and selects owned characters. CharacterAppearanceService can apply a rigged model from ServerStorage.ChocoChaosCharacterTemplates; selected character is session-only and defaults to the first owned character on a new session. CharacterCatalog lists Chocoman and Chocogolem, but prices and rigged templates are missing.

DailySpinService uses a MemoryStore-backed 24-hour cooldown and weighted rewards for Choco Coins or approved characters. DailySpinConfig is empty, so the spin UI is disabled until rewards are approved. No tests have been run.


### Queue and station integration

Runtime queues now match the four physical pad modes: Solo 1, Duo 2, Trio 3, Squad 4, with a 20-second countdown and host difficulty selection. Mode is included in match and rejoin teleport data. ProductionService now targets named stations inside the main Chocolate Shop; the incremental Studio pass creates those parts. Town pass adds the Crafting Table/resource meter. DefensePlacementZones is still empty. MatchPlaceId remains unconfigured, so match launch is disabled.


### Physical leaderboards

LeaderboardBoardService now updates the three physical lobby boards from the global OrderedDataStores every 60 seconds: Most Days Survived, Most Zombies Killed, and Most Choco Coins Earned. The collections pass was updated with matching board names and row slots. Studio application and live DataStore verification remain pending.


### Choco Coins wallet

Choco Coins from chocolate sales, loot and Daily Spin now credit the persistent profile wallet. Healing and weapon shops spend that same wallet. PlayerDataService centrally records lifetime coins earned for the global leaderboard; character-shop refunds do not inflate that total.

Defense repair, when configured, also spends persistent Choco Coins rather than a separate match wallet.


### NPC customers

NPCShopperService now supports spawning a rigged customer, pathfinding to the Chocolate Shop checkout, and purchasing stocked chocolate through the server-side payout flow. The shop Studio pass adds customer spawn/checkout points. CustomerConfig has owner-approved pacing (22 seconds, maximum 3 active shoppers); spawning still depends on approved sale prices/stock and the customer rig being integrated.


### Boss encounters

BossService now supports configured boss nights and the Day 333 final boss, reusing ZombieService's server-side AI and combat. BossConfig and the boss rig folder are still empty; no boss identities, schedules, or stats have been invented.


### Current build-order instruction

Owner changed the workflow on 2026-11-22: build the complete game source in the repository first, then have Codex generate the final RBXL. This supersedes the earlier Phase 1-only gameplay freeze. Keep the 10-phase roadmap for tracking; do not generate the RBXL or run Play tests yet.


### Creature rosters

The exact 45 zombie and 33 boss design candidates from PROJECT_BIBLE.md are now in ZombieRosterConfig and BossRosterConfig. These catalogs define names only. Models, rigged templates, stats, abilities, and spawn schedules remain outstanding.


### Weapon roster

WeaponRosterConfig contains the exact 16 master-prompt names: Knife; Sword; Desert Eagle; Revolver; Semi-Automatic Pistol; Pump Shotgun; Barrel Shotgun; sk12; ump; m416; akm; p90; minimum; laser gun; rocket launcher; grenade laucher. Spelling/capitalization is preserved. Four later owner-approved fantasy additions (Lollipop Hammer, Cocoa Scepter, Gumdrop Bow, Marshmallow Blaster) bring the total source roster to 20. Tool templates, prices, and combat attributes are still missing; the shop remains disabled until configured.

The lobby collections pass now uses the exact WeaponRosterConfig names for all 16 static weapon display models.

NPC sale payout is now set to GrossPerPlayer: each player receives the displayed chocolate price multiplied by 100%, 75%, 60%, or 50% for parties of 1, 2, 3, or 4. Chocolate sale prices and customer spawn settings remain missing.


### Source audit fixes — 2026-11-22

- Bootstrap now initializes BossService with DayNightService so configured boss nights and the Day 333 boss event can run.
- BossService reads the Day 333 limit from GameConfig.Survival.MaximumDay.
- Weapon purchases now spend the persistent Choco Coins profile wallet, consistent with the approved wallet flow used by healing, characters, production, loot, and Daily Spin.
- These are source-level fixes only; no gameplay tests or RBXL generation have been run.


### Full-game source continuation — 2026-11-22

- Town Heart rule: 100 starting HP, 1,000 maximum HP. TownHeartService now creates a health display and a proximity upgrade prompt. UpgradeAmount and UpgradeCost are unset until approved.
- studio/GenerateCreatureRigTemplates.luau reads the roster/catalog modules and generates R6 templates for 45 zombies, 33 bosses, Chocoman, Chocogolem, and one Chocolate Customer. It leaves balance, drop, and schedule attributes unset.
- CustomerConfig points to Chocolate Customer with owner-approved 22-second pacing and a maximum of 3 active shoppers; sale prices/stock and the saved-place rig remain blockers.
- ZombieService and NPCShopperService account for rig scale when positioning spawned models.
- ChocoChaosHubGui is mapped into src/client.
- Use source-mapped MatchmakingService and ChocolateShopDoor. The older studio queue/door scripts are legacy and must not be installed alongside them.
- No tests or RBXL generation were run.


### Weapon and defense asset generation — 2026-11-22

- Added studio/GenerateWeaponDefenseTemplates.luau for 16 stylized candy/chocolate weapon Tools and five defense templates.
- It uses stable WeaponRosterConfig IDs for Tool names and preserves custom assets.
- No combat stats, shop prices, defense health, crafting/repair costs, or turret values are assigned. The pass is authored but not executed in Studio.


### Match-end UI and return flow — 2026-11-22

- Added MatchResultService and a client match-end panel.
- The panel displays Day 333 victory, Town Heart defeat, or another match end with day/mode/difficulty.
- ReturnToLobby is server-validated but disabled until GameConfig.Matchmaking.LobbyPlaceId is configured.
- Win/loss rewards and revive costs remain unconfigured; no values were invented.


### Static readiness audit — 2026-11-22

- Added studio/ValidateChocoChaosReadiness.luau for read-only inspection of source integration, map structures, templates, config values, and place IDs.
- It is not a gameplay test and has not been run.


### Owner-approved currency economy — 2026-11-22

- Permanent Choco Coins are earned only at match end: 1 coin per full in-game day survived, whether the team loses or reaches Day 333.
- Match Shop Cash is separate, starts at zero each match, and can only be earned from selling chocolates to NPC customers.
- Zombie kills grant no currency; creature drops are crafting materials only. Loot and Daily Spin cannot grant permanent Choco Coins.
- Healing, weapon purchases, Town Heart upgrades, and defense repairs spend Match Shop Cash, never permanent Choco Coins.
- Match Shop Cash is not persistent and is discarded at match end. Permanent Choco Coins remain in the player profile.
- Best lifetime completed days survived is stored in the player profile and shown above each player's head to everyone, with a tiered emoji badge.
- Do not add zombie-kill cash, loot cash, Daily Spin currency, passive income, or sale-to-permanent-wallet conversion.
- Chocolate sale prices and shop prices still need a full hard-economy balance pass before the economy can be considered playable.


### 3D creature and chocolate model asset pipeline — 2026-11-22

- `studio/GenerateCreatureRigTemplates.luau` generates the 45 zombie and 33 boss 3D R6 models, now with distinct silhouette details by creature category/name. It also generates Chocoman, Chocogolem, and the Chocolate Customer rig foundations.
- `src/shared/Config/ChocolateCatalogConfig.luau` defines 100 stable chocolate catalog IDs and names.
- `studio/GenerateChocolateCatalogModels.luau` generates 100 multi-part 3D chocolate models in ServerStorage, preserving custom models with matching IDs.
- These scripts must be executed in Studio Edit mode and visually inspected before assets can be called ready in the saved RBXL. Source scripts alone do not mean the models have been generated into the place.


## Town and lobby realism pass — 2026-11-22

- Added `studio/Phase1TownLobbyRealismPass.luau` as a safe, repeatable, additive Edit-mode visual pass.
- It adds architectural detailing to existing NPC homes: porch structures, framed glass windows, shutters, eaves, chimneys, garden planters, fences, shrubs, and warm porch lights.
- It adds raised sidewalks, brass curbs, streetlamps, trees, road drains, and benches along the existing town avenue.
- It upgrades the existing Town Heart into a more prominent civic plaza with layered stone/brass foundations, carved pillars, warm crystal lighting, trees, benches, and a sign.
- It adds facade detailing and lighting to the existing Choco Bakery Kiosk, Character Shop, and Daily Spin Pavilion without adding duplicate buildings or changing queue/gameplay systems.
- The script refreshes only its own generated detail folders. It does not replace the map, move existing houses, remove gameplay objects, or alter the saved RBXL automatically.
- Run after `Phase1TownHeartHomesRoadPass.luau` and the existing lobby/building passes in Studio Edit mode. It has not yet been executed or visually inspected in Studio.


- The town home pass was expanded from the 24-home layout toward 32 furnished NPC homes. It adds eight outer-ring candidates, checks their positions against existing home pivots to reduce collisions, and reports how many were added. The final count must be confirmed after the Studio pass runs.


- Added `studio/PolishChocoChaos3DAssetModels.luau`: generated zombie/boss/character/customer rigs receive layered chest armor, arm bracers, shin guards, rivets, and extra boss shoulder crests; generated chocolate models receive individual trays, gold edging, corner bonbon studs, and display-name plaques. Only CHOCO-generated assets are modified; custom models are preserved.
- This pass must run after both creature and chocolate catalog generators. It is not yet executed in Studio.


## Weapon and defense prop visual upgrade — 2026-11-22

- Added `studio/PolishWeaponDefenseVisuals.luau`, to run after `GenerateWeaponDefenseTemplates.luau`.
- Generated weapon Tools receive fictional premium finishes: sculpted enamel side panels, grip texture ribs, decorative rivets, sealed glowing cocoa energy-cell styling, status lights, and ornamental muzzle collars. Weapon IDs and catalog display names are preserved.
- Generated turrets and defense models receive layered armour plates, brass trim, reinforced corners, base feet, and glowing cores.
- These remain original fictional, non-functional Roblox props—not exact real-world firearm replicas. No firing/operating mechanisms or weapon balance values were added.
- Script is committed but has not yet been run in Roblox Studio.


### Animation and audio system — 2026-11-22

- Added `ANIMATION_SOUND_SYSTEM.md` as the implementation specification for zombie archetype animations, player weapon animations, chocolate mixer sequences, server-validated chocolate eating with a playful yum sound, customer shopping/eating lifecycle, day/night/Blood Moon/Boss Night transitions, and a centralized sound event registry.
- This is a specification only. The current source still needs the presentation service, runtime event wiring, Roblox animation uploads, approved sound assets, and Studio verification. Do not claim the animations or sounds are implemented yet.
- Preserve existing gameplay balance and server authority: visual archetypes do not set zombie stats; successful server operations gate mixer/eating/customer success effects; weapon animation never determines hit results.


### Zombie animation foundation — 2026-11-22

- Added `src/shared/Config/PresentationConfig.luau` as the central registry for zombie animation profiles and future sound asset IDs. IDs remain empty until the owner publishes the actual assets.
- Added `src/client/ChocoChaosPresentation.client.luau` to watch active zombies and play configured Idle/Walk/Run/Death tracks based on Humanoid movement and death.
- Added `studio/ConfigureCreaturePresentationProfiles.luau` to tag generated zombie/boss rigs as Walker, Runner, Heavy, Crawler, Exploder, or Boss. These tags are visual only and do not change combat balance.
- Added Studio setup notes to `studio/PHASE1_UPDATE_INSTALL.md`.
- This is a source foundation only. No Roblox animation IDs are configured, so no animation clip can play until the owner authors and publishes the assets. Attack, hit-react, spawn, special, weapon, mixer, eating, and customer animation events remain outstanding. No Studio execution or gameplay test was performed.

- Follow-up visual pass: the client presentation controller now adds a brief non-colliding spawn pulse for newly appearing zombies and a larger cosmetic shockwave when an Exploder-profile zombie is defeated. The effect is visual-only and applies no damage or gameplay force. Still requires Studio inspection.


### Citizen schedule and boss health presentation — 2026-11-22

- Added `src/server/Services/CitizenService.luau`: reuses resident display models already placed inside NPC homes, moves them around their home area during Day, and returns/hides them at Night. It does not create replacement residents or change loot/home models.
- Bootstrap initializes the citizen service with DayNightService.
- Added `src/client/ChocoChaosBossHealth.client.luau`: a screen-space boss title and animated health bar that follows boss Humanoid health and MaxHealth changes, then shows a short defeated state.
- These source changes require Studio/Rojo sync and visual inspection. Existing residents must be Model descendants named `NPC Resident Display` or `Resident Display - ...`; non-rig display models can move as whole models but do not gain true limb-walk animations. No Studio or Play test was run.
- LootConfig and DefenseConfig remain intentionally empty. Chests, spikes, fences, and turret models need the additive Studio asset pass plus owner-approved reward/crafting/balance config before they can be called functional. The existing Crafting Table is generated by the town pass and defense placement zones remain empty.


### Town chest and defense layout pass — 2026-11-22

- Added `studio/GenerateTownLootAndDefenseLayout.luau` as an additive Edit-mode pass. It creates six distinct 3D rare-chest props near existing homes and four invisible defense placement bounds around the Town Heart. It preserves custom chest models with matching names.
- Existing defense template generator already creates stylized Turret, Advanced Turret, Spikes, Wooden Fence, and Metal Fence templates; the Crafting Table and Chocolate Shop service counter are generated by the existing town/shop passes.
- Updated LootService so it only creates search prompts when a real non-empty loot table is configured. This prevents clickable but guaranteed-failing loot prompts while LootConfig remains empty.
- No loot amounts, drop chances, defense recipes, damage/health, repair costs, or shop prices were invented. The chest props and build zones are not functional rewards until LootConfig and DefenseConfig are approved and populated. Studio pass is authored but not run.


### Consumables, shop, weapon input, and defense UI polish — 2026-11-22

- Added a compact seven-slot match consumable hotbar with keyboard shortcuts and mobile touch buttons, live inventory counts, and a health meter. The server remains authoritative for use, healing, boosts, and revival.
- Reworked the shop interface to open only near the corresponding Healing Shop or Gun and Weapons Shop, show only that shop's catalog, and display temporary Match Cash (not permanent Choco Coins).
- Added mobile center-screen aiming to the weapon controller while preserving published animation clips and the existing procedural fallback.
- Added client feedback hooks for turret loading and repair prompts; placed turrets display live ammo counts above the model.
- Hardened consumable effects so healing-over-time stops when a match ends and timed boosts are cleared when a player leaves or a match ends.
- Fixed weapon purchases to validate roster combat stats before charging Match Cash, and apply authoritative damage/range/fire-rate/class attributes to purchased Tools. Previously the stats validation happened after payment and could charge for a weapon whose stats were missing.
- Improved the crafting/defense interface for mobile world taps and limited its open button to the crafting-table area. All defense placement, repairs, and turret loading remain server validated.
- Studio sync and runtime testing are still required; no claim of verified Play-mode success.


### Customer schedule and combat animation wiring — 2026-11-22

- NPC shoppers now spawn only during Day, follow a path to the counter, browse, buy available chocolate, play Eat/Happy action states, and leave. Night and match-end events destroy active customers and invalidate their movement tasks. Path waypoint waits now have a timeout so a stuck customer cannot permanently consume an active-customer slot.
- Added customer animation profile slots and a client controller for Walk/Eat/Happy clips. IDs remain blank until the owner publishes assets; customers still move and run their lifecycle without custom clips.
- Zombie spawn and attack actions now increment the action sequence attributes. The client presentation controller listens for action sequence changes and plays configured Spawn/Attack/HitReact clips where available.
- Melee weapons now use a server-side forward cone check with line-of-sight against active zombie models rather than behaving like a narrow hitscan ray. Damage and cooldown remain server authoritative.
- These are source changes and still need Studio sync and runtime testing.


### Customer animation readiness and final combat/UI hardening — 2026-11-22

- Added Customer Idle/Walk/Eat/Happy animation slots; the Active Customers folder is now created during service initialization so the client presentation watcher never waits for a folder that may not exist.
- Hardened revival: the server now bounds its wait for the respawned character, preserves the revived player if their root part is delayed, and catches unexpected errors so the consumable lock is always released and the item can be restored on failure.
- Improved procedural weapon presentation by class: melee swings, magic support-hand poses, heavy-weapon holds, and a short equip blend. Published clips still override the procedural fallback when configured.
- No custom animation/sound IDs are fabricated. These remain owner-published assets and require Studio validation.

- Added a client toast for server-confirmed turret ammo loading and defense repair prompts, so proximity actions return visible success/failure feedback.


### Additional fantasy weapon roster — 2026-11-22

- Added four original chocolate/candy-themed weapons: Lollipop Hammer (melee), Cocoa Scepter (magic), Gumdrop Bow (ranged), and Marshmallow Blaster (blaster).
- New weapon stats reuse existing roster archetype values rather than creating a new balance tier; shop prices are aligned with the existing catalog tiers. All generated models remain stylized fantasy props, not real-world weapon replicas.
- The Studio weapon/defense generator now gives the hammer, scepter, and bow distinct silhouettes. Run the generator in Edit mode after syncing to create the new templates.


### Customer NPC asset generation and ammo economy — 2026-11-22

- Added an Edit-mode Studio generator for a friendly R15 Chocolate Customer with apron and cap, preserving any custom template already in ServerStorage.
- Enabled customer pacing at one spawn attempt every 22 seconds with up to 3 active shoppers. Customers are day-only, browse, purchase, eat, react, and leave; night/match-end cleanup removes them.
- Added procedural customer walk/eat/happy poses when owner-published animation clips are not configured. Custom clip IDs remain blank and are not fabricated.
- Updated the rare chest AmmoBoxes reward to 200 so a single successful ammo reward can satisfy the 200-box turret reload requirement; this avoids requiring five separate rare chest ammo drops for one reload.


### Duplicate client input/UI cleanup — 2026-11-22

- Retired the old `ChocoChaosWeaponInput` because it duplicated the active weapon controller's Tool.Activated handler and could fire two shots per click.
- Retired the old `ChocoChaosShopHUD` because it duplicated the nearby-shop UI and exposed a second H/G keyboard panel, which could overlap the active shop interface.
- Retired the old `ChocoChaosDefenseHUD` because it duplicated world-click handlers with the newer mobile-capable crafting/defense UI.
- Retired the old `ChocoChaosConsumables` hotbar because it duplicated the SurvivalHUD hotbar and could invoke a consumable twice per key press.
- Moved the crafting open button above the production button and moved defense action feedback below the boss health bar to prevent UI overlap.

- Added client-side procedural limb movement for resident NPC display rigs while their server-controlled daytime roaming tween is active. This improves walking appearance where the resident models contain Motor6D joints; non-rig static models still move as whole models.

- Added two searchable 3D Ammo Supply Crates near the Town Heart. Each grants 200 team AmmoBoxes once per match, matching the turret reload requirement; LootService attaches the server-validated prompt from DefaultAmmoCrate.
- The nearby-shop UI now consumes the server's array-shaped catalog and sends each row's actual item ID; the server catalog is intentionally an array, not a dictionary.


### Read-only Studio readiness validator — 2026-11-22

- Added `studio/ValidateChocoChaosSetup.luau`, a read-only Edit-mode audit that checks place IDs, zombie/boss schedules, weapon roster/shop/tool alignment, defense recipes/templates, chocolate catalog, consumables, loot tables, customer rig/pacing, key town assets, and blank animation/sound slots.
- It prints PASS/WARN/BLOCK counts and does not modify the map or start a Play session. Current known hard blockers remain MatchPlaceId/LobbyPlaceId = 0, empty ZombieWaveConfig.Waves, and empty BossConfig schedules.


### Defense placement alignment fix — 2026-11-22

- Fixed `DefenseService` placement and move alignment. The old code used half the PrimaryPart height as the lift, which could leave custom/generated defenses floating or sunk when their PrimaryPart was not centered at the model base.
- Placement now uses the complete model bounding-box bottom to align the defense base with the requested ground point while preserving its pivot rotation. The same calculation is used when moving an existing defense.
- Source-only fix; no Studio sync, Play test, or RBXL generation was performed.


### Match interface, weapon presentation, and defense feedback — 2026-11-22

- Kept the existing specialized client panels as the only active interfaces: `ChocoChaosSurvivalHUD`, `ChocoChaosShop`, and `ChocoChaosCrafting`. A duplicate experimental field UI was removed to avoid overlapping hotbars, proximity prompts, and world-click handlers.
- Improved the existing Healing Shop / Weapon Armory rows to show server-provided item descriptions and weapon class/damage/range summaries, with a responsive panel scale for smaller screens.
- Improved the existing crafting/defense UI's responsive scale and touch placement ray conversion. The UI continues to call the server-owned Craft/Place/Move/Repair/Load remotes; it does not apply defense state locally.
- Expanded the existing inventory panel to show live match consumable counts and carried/equipped weapon names.
- Added cosmetic candy-energy flashes and melee slash feedback to the existing weapon controller. Weapon hits and damage remain server-authoritative; authored animation clips still use owner-published IDs and procedural arm posing remains the fallback.
- Expanded `studio/GenerateWeaponDefenseTemplates.luau` with more distinct original fantasy silhouettes for heavy-energy launchers, laser weapons, shotgun-style candy blasters, compact pistols, and pulse blasters. Re-run this Studio generator after syncing source to refresh generated templates; custom templates are preserved.
- Added health bars above placed defenses and retained the turret ammo counter. Turret target scans now run on a 0.1-second accumulator rather than scanning every Heartbeat, reducing idle server work.
- Fixed a loot reward bug: a weapon granted by a loot table now receives the same validated Damage, Range, FireRate, WeaponClass, WeaponId, and unlimited-ammo attributes as a shop-purchased weapon. Missing roster stats fail safely instead of granting a non-functional Tool.
- No Studio sync, Play test, or RBXL generation was performed. Do not mark these as runtime-verified until the owner applies the updated source and checks the saved place.


### Consumable boost feedback — 2026-11-22

- Speed, jump, and damage boosts now publish explicit active-state player attributes for the HUD.
- Timed boosts now end on their configured duration or immediately when the boosted Humanoid dies. Expiry restores the original movement property and clears the corresponding active flag; token checks prevent an old expiry callback from cancelling a newer boost.
- The Survival HUD now displays a compact active-boost strip for Speed, Jump, and Damage.
- The match HUD, shop, and crafting panels remain the existing specialized UI scripts; no duplicate UI controller was left in the source tree.
- Source-only change; no Studio or Play test was run.


### Owner-approved feature direction — sack, vacuum, salvage and progression — 2026-11-22

- New matches give every player a Starter Sack with 6 item slots. Sack capacity upgrades are available from the match shop and as NPC-home/boss loot.
- A separate Vacuum Bag can capture eligible zombies, maximum 15. It has contextual Drop/Throw actions; captured zombies are selected and released through a validated Throw action.
- Sack Drop lets players drop owned carried items. Sack/vacuum contextual controls must be usable on desktop and touch.
- NPC-home furniture and props (chairs, tables, paintings, metal cans and other tagged metal/wood objects) become salvageable. A Scrapper at the Crafting Table converts carried salvage into the existing shared Wood/Metal team resources.
- Add server-authoritative weapon magazines/reserve ammo and reload. Do not enable Reload UI until each weapon has approved ammo values; melee weapons have no reload.
- Add tiered Town Heart upgrades and equipment upgrades for Chocolate, Healing and Weapons shops. Costs/effects must be explicitly configured, not guessed.
- Full design and acceptance criteria: BAG_VACUUM_SALVAGE_UPGRADES.md. Partial runtime source now exists for the six-slot hand inventory and home salvage/scrapper. The Studio model generator is committed but must still be run in Roblox Studio; Sack storage/upgrades, Vacuum capture/throw, reload, and town/shop progression remain pending.
- Preserve owner instruction: do not run Play tests or generate the final RBXL until explicitly requested.


### Defense placement usability — 2026-11-22

- The Crafting client now displays local translucent green floor markers and outlines over the invisible server-owned DefensePlacementZones while placing or moving a defense. Markers are removed when placement mode ends, the panel closes, the player leaves the table, or the match ends.
- Failed placement keeps the selected defense and markers active so the player can correct the position. Successful placement clears the markers.
- Updated the town layout generator's completion message to reflect that loot and defense rules are now configured in shared source; those values are still draft pending owner review.
- Source-only; not yet inspected in Studio.


### Readiness and balance audit — 2026-11-22

- Corrected stale configuration comments: ShopCatalog, ConsumableConfig, DefenseConfig, and WeaponRosterConfig contain draft match-only values, not final owner-approved balance.
- Confirmed `ChocolateRecipeConfig.SaleCoins` is empty, so NPC sales cannot currently mint Match Cash; shop purchases therefore cannot be exercised through the intended earning loop yet.
- Confirmed hard launch/gameplay blockers remain: MatchPlaceId and LobbyPlaceId are 0; ZombieWaveConfig.Waves is empty; BossConfig.Bosses/BossesByDay are empty; DailySpinConfig.Rewards is empty; ChocolateRecipeConfig sale values and TownHeart upgrade amount/cost are unset; generated ServerStorage rigs/templates and Studio passes still need to be applied.
- Added client-only green floor markers/outlines for defense placement and movement; the server placement zones remain invisible validation geometry.
- No Studio Play test or saved RBXL update was performed. The source cannot be described as full-game ready until these blockers are resolved and the place is verified.


### Final UI polish follow-up — 2026-11-22

- Hub inventory panel now sorts and summarizes consumables and carried/equipped weapons in a taller, compact list.
- Boss health bar now has constrained minimum/maximum width so it remains readable on narrow screens.
- Turret health and ammo billboards are vertically separated to avoid overlapping labels.
- Defense placement client overlays use translucent local floor markers plus outlines; server build-zone parts remain invisible and authoritative.
- No Studio or Play test was run.


### Six-slot carry inventory implementation — 2026-11-22

- Added `src/shared/Config/CarryConfig.luau`: 6 carry/hand slots, maximum 12 items per stack, eligible categories Zombie/Wood/Metal. Sack, Vacuum Bag, and weapon Tools are explicitly excluded from this slot/stack limit.
- Added `src/server/Services/CarryInventoryService.luau`: server-owned match inventory, validated add/select/drop remote functions, dropped-item pickup prompts, match-end cleanup, and a Starter Sack Tool grant for active participants.
- Added `src/client/ChocoChaosCarryHUD.client.luau`: six responsive hand-slot buttons, keyboard selection 1–6, touch selection, and contextual Drop button (Q on desktop).
- Bootstrap initializes the new service. This is the first runtime source slice; salvage collection, Vacuum Bag capture/throw, sack capacity upgrades, weapon magazine/reload, Town Heart tier upgrades, and shop equipment upgrades remain to be implemented.
- No Studio sync, Play test, or RBXL generation has been run. The new source is not runtime-verified.


### Carry, salvage and 3D asset source pass — 2026-11-22

- Added `studio/GenerateCarryAndSalvageModels.luau`: generated visible Starter Sack and Vacuum Bag Tools; 3D pickup models for seven consumables and Turret Ammo Box; six salvage furniture templates (wooden chair/table/painting and metal can/lamp/shelf); six salvage props in each existing NPC home; and a Town Scrapper model.
- Added `SalvageConfig.luau` and server `SalvageService.luau`: proximity-checked one-time salvage enters the six-slot hand inventory; the scrapper deposits carried Wood/Metal into shared team resources.
- Starter Sack grant now clones the generated Tool when the Studio asset exists. Added salvage feedback client UI.
- Added `studio/3D_ASSET_GENERATION_GUIDE.md` with the complete order for existing 45 zombie rigs, 33 boss rigs, 20 weapon Tools, five defense templates, 100 chocolate models, and the new carry/salvage assets.
- Expanded `ValidateChocoChaosReadiness.luau` to check carry/salvage assets and runtime services, and corrected the stale weapon roster count to 24 and NPC home expectation to 16.
- The generator has not been executed in Roblox Studio in this session. Visual placement, tool grip, prompts, and multiplayer runtime remain unverified. Vacuum capture/throw, Sack storage, weapon reload, Town Heart tiers and shop upgrades are still pending.


### 3D asset generator review — 2026-11-22
- Hardened the additive generator so it preserves custom models/folders instead of overwriting them. Corrected upright can/lamp cylinder dimensions and per-home furniture pivot heights so generated props rest at the floor and wall paintings sit above it.
- Updated the readiness audit for all 20 weapon entries, the current 16-home town plan, the six salvage templates, eight pickup models and both carry Tools.
- Source review only. Studio execution and visual placement checks are still required before claiming the 3D assets are installed or working in the live place.


### Premium world, catalog and UI visual pass — 2026-11-22

- Added `studio/Phase1PremiumVisualPass.luau`: additive/idempotent visual finish for generated zombie/boss/character rigs, fantasy weapon Tools and 100 chocolate models; detailed house-front props; premium bakery-kiosk dressing; lobby entry arch; and restrained Lighting post-processing. It refreshes only its own folders and preserves map geometry, gameplay prompts and balance values.
- Added `src/client/ChocoChaosAmbientAnimation.client.luau`: lightweight client-local float/pulse/spin presentation for explicitly tagged decorative parts.
- Added `src/client/ChocoChaosUIRefinement.client.luau`: hover/press feedback, panel entrance motion, gradient/stroke polish and soft blur for the existing hub GUI. Original button actions and layout are retained.
- Updated `studio/3D_ASSET_GENERATION_GUIDE.md` and `ANIMATION_SOUND_SYSTEM.md` with application order and acceptance checks.
- Important: these are committed source scripts only. Roblox Studio has not been available to execute them here. Do not say the new props, upgraded models, ambient motion or UI have been installed or Play-tested until the owner syncs source, runs the Studio pass and validates them.
- Published animation IDs remain blank in `PresentationConfig.luau`; existing procedural zombie presentation is not a substitute for owner-authored clips. Map visuals, object placement, tool grip clearance, UI behavior and mobile performance still need in-Studio inspection.


### Premium visual pass follow-up — 2026-11-22
- Extended `Phase1PremiumVisualPass.luau` so the separately cloned chocolate display models on the Choco Bakery kiosk receive the same premium topper, foil mark and sugar-pearl details as the ServerStorage catalog models.
- Replaced new unsupported wedge-shape enum references with supported Part shapes in the premium pass.
- Extended `ValidateChocoChaosReadiness.luau` to check the premium rig/weapon/chocolate/home/lobby assets, visible chocolate samples, ambient tags and the two new client LocalScripts. Corrected the premium home-folder lookup to use a local path at the validator's actual scope.
- Still source-only: no Roblox Studio execution or syntax/runtime verification in Studio has occurred.


### Gameplay HUD refinement — 2026-11-22
- Added `src/client/ChocoChaosGameplayUIRefinement.client.luau` to apply consistent cocoa/gold styling, responsive scale, hover/press feedback and entrance motion across the in-match survival HUD, consumable hotbar, carry slots, shop panel and leaderboard.
- Extended the static readiness validator to require the new gameplay UI script as well as the hub UI refinement and ambient animation scripts.
- UI source only; mouse/touch behavior and different viewport sizes still require in-Studio Play testing.


### Cinematic world, model and animation pass — 2026-11-22
- Added `studio/Phase1CinematicDetailPass.luau`: additive road crossing/edge paint, storm drains and manhole; rear-facing home rainpipes, exterior condenser units and utility boxes; side-promenade lobby benches, planters and wayfinding; role-specific cosmetic details for generated zombie/boss/character rigs, decorative candy-tech finishes for 20 fantasy Tools, and foil/maker-mark details for all 100 catalog chocolates and visible lobby samples.
- The new Studio pass anchors house details to each original `House Volume`, refreshes only its own folders, and leaves map geometry, doorways/salvage gameplay, prompts, combat stats, prices and loot untouched. It must run after the premium pass and after `ConfigureCreaturePresentationProfiles.luau` assigns zombie/boss presentation metadata.
- Improved `ChocoChaosPresentation.client.luau` with distinct procedural idle/walk/action fallback motion for Walker, Runner, Heavy, Crawler, Exploder and Boss; improved customer idle/look-around/browse/eat/happy fallback motion; and added subtle sway/bob to held fantasy Tools.
- Added `Sway` to `ChocoChaosAmbientAnimation.client.luau`; animated the in-match health bar/damage response and smoothed zombie overhead health bars.
- Expanded `ValidateChocoChaosReadiness.luau` to check cinematic road/home/lobby details, role-specific rig/tool/chocolate upgrades, visible kiosk samples, animation profile assignment and presentation LocalScripts.
- Source-only status: none of the Studio passes or new client behavior have been executed in Roblox Studio here. No saved RBXL, Play test, screenshots, desktop/mobile QA or asset placement verification has been done. Published animation IDs remain empty; procedural motion is a fallback, not a replacement for authored clips.


### Carry, salvage and scrapper visual follow-up — 2026-11-22
- Extended `studio/Phase1CinematicDetailPass.luau` to finish all eight consumable/ammo pickup models with readable enamel nameplates and float accents; finish six salvage templates and the generated salvageable props in homes with material/yield badges; and add an enamel sign/status jewels to the Town Scrapper.
- Expanded `ValidateChocoChaosReadiness.luau` to check all eight pickup finishes, all six salvage-template finishes, all generated home salvage props and the scrapper presentation details.
- These are additive decorative details. The existing ProximityPrompts, item IDs, salvage yields, tools, combat stats and economy are unchanged. Studio application and interaction clearance checks remain pending.


### Lobby placement and road realism correction — 2026-11-22

- Fixed a world-coordinate mismatch in `Phase1CinematicDetailPass.luau`: lobby benches, planters and signs now derive placement from the live `Lobby Floor` CFrame/size instead of fixed coordinates hundreds of studs outside the base map's lobby footprint.
- Added six low-profile reflective rainwater patches to the existing main road.
- Extended the read-only Studio validator to detect cinematic lobby parts that extend beyond the Lobby Floor bounds and to check the six rainwater details.
- This is source-only. No Studio pass execution, saved RBXL update, visual inspection or Play test has been performed.


### Match HUD camera-resize resilience — 2026-11-22

- Updated `ChocoChaosGameplayUIRefinement.client.luau` to rebind its viewport-size listener whenever `Workspace.CurrentCamera` changes, rather than keeping a stale camera reference after respawn/camera replacement.
- The GUI now disconnects the active viewport and camera listeners when its ScreenGui is destroyed.
- Source-only; device/respawn viewport testing in Roblox Studio is still required.


### Lobby queue pad positioning and functionality pass — 2026-11-22

- Fixed the missing queue host assignment, which previously left every queue without a host and made difficulty selection impossible.
- Queue membership is now allowed before MatchPlaceId is configured; only the final TeleportService reservation/launch is blocked and reports that configuration dependency.
- Added a server-validated LeaveQueue remote, a leave action in the queue panel, direct Join Queue ProximityPrompts, touch-debounce, refreshed party list/status data and correct host handoff behavior.
- Queue slot positions now use the pad's local CFrame orientation. Host departure clears the old difficulty and lets the new host choose again.
- Added `studio/Phase1QueuePadUpgrade.luau` to reposition the four queue pads relative to the actual lobby ground mosaic, at least 45 studs inside the perimeter and clear of the central market walkway. It adds mode-labelled signs, join labels, a medallion, corner bonbons and a beacon.
- Expanded the readiness validator for four pad modes/capacities, touch surfaces, join/leave prompts, invisible queue walls, non-overlap, central-walkway clearance and lobby-edge spacing.
- No Roblox Studio pass execution, saved RBXL update or multiplayer Play test was performed. Do not claim queue runtime is verified. Real match launching still requires a configured MatchPlaceId.


### Lobby compatibility and controller-navigation follow-up — 2026-11-22

- Moved the four queue pads into the open southern courtyard, clear of the Daily Spin approach. Join plates are now placed on the near edge of each pad rather than outside its floor footprint; the pass checks at least 45 studs of ground-edge clearance.
- Queue pad refresh removes the old static Queue Status billboard before matchmaking creates its live count/status board.
- Fixed the cinematic lobby visual pass for the final Bake Or Die map: it now derives its anchor and size from the tiled ground mosaic when the legacy Lobby Floor part is absent.
- Expanded the readiness validator to test pad overlaps with all lobby paver paths and the bakery, character shop and Daily Spin buildings.
- Added explicit left/right/down gamepad selection between difficulty buttons and Leave Queue, plus focus restoration on controller connect/input.
- Source-only status remains: no Roblox Studio execution, saved RBXL update or multi-client Play test has been performed.


### Queue pad ambient motion — 2026-11-22

- The queue-pad Studio pass now tags its brass medallion for a slow rotation, its four corner bonbons for a small float, and its mode beacon for a soft pulse. These use the existing client-local `ChocoChaosAmbientAnimation` system; they remain anchored, decorative and non-collidable.
- Source-only; verify appearance and frame time in Roblox Studio after syncing the ambient client script and applying `Phase1QueuePadUpgrade.luau`.


### South-wall spawn bug fix — 2026-11-24

- The previous lobby spawn coordinate Z −242 was outside the current unbroken south chocolate wall. Corrected it to Z −270 in both the Bake Or Die lobby builder and the final lobby integration pass.
- Added the 3D CHOCO CHAOS welcome sign on the inside of that wall and added an explicit validator assertion for interior spawn placement.
- Keep the continuous wall; do not introduce extra footpaths or a gate to workaround this spawn issue.
- Still source-only until the user applies the passes and syncs the code in Roblox Studio.


### Records, inventory and responsive 3D page finish — 2026-11-24

- Player Record stat rows and Global Rankings rows each show 3D medal / coin miniatures.
- Inventory lists consumables with medical-kit / potion miniatures and carried Tools with a stylized candy-wand preview. Settings uses a 3D audio emblem.
- 3D item/action rows now reserve layout space for icon, title, description and button; narrow screens use compact dimensions so buttons and text do not run over each other.
- Main Hub GUI resets scroll to the top when switching pages. Ten chocolate models per page remain the cap for catalogue preview count.
- Source-level block matching passed for the changed Luau scripts; Roblox Studio syntax/runtime and device testing remain outstanding.


## Kid-friendly CHOCO CHAOS GUI update — 2026-11-24
Use a brighter candy palette (strawberry, mint, sky, grape and lemon accents) over the cocoa base. Keep labels easy to read, controls large enough for touch, and the existing chocolate identity. Lobby navigation must show the selected page. Shared buttons should visibly react to mouse hover and controller/keyboard focus. The Chocolate Collection should support case-insensitive search and filtered paging over the original 100 catalog entries. Daily Spin must clearly show a safe unavailable/coming-soon state when its reward table is empty; never present an empty wheel as ready. Profile stats must tolerate missing values. Shop buttons must show unavailable or purchase-result feedback. Keep all remote purchases/rewards server-authoritative. The assistant has only authored and statically checked source; Roblox Studio application and runtime verification are separate required steps.


## Daily Choco Coin Wheel — 2026-11-24
The Daily Spin reward table now contains exactly six coin prizes: 1 (70% weight), 5 (27%), 10 (2.5%), 25 (0.4%), 50 (0.09%) and 100 (0.01%). Integer weights are 7000/2700/250/40/9/1, with a total of 10,000. Therefore, prizes over 5 coins have a 3% combined chance. DailySpinService grants awards through PlayerDataService.AddChocoCoins; no temporary cosmetic rewards are used. The wheel is still one free spin per 24 hours and has no paid-spin feature. Roblox Studio and live profile persistence still need testing.


## CHOCO CHAOS ultimate 3D model pass — 2026-11-24
Run `studio/Phase1UltimateAssetRealismPass.luau` only after all current base asset generators and existing Premium/Cinematic visual passes. It adds detailed geometry to the chocolate catalog, healing pickups, character/customer/creature rigs, fantasy candy prop Tools, workshop machines, Crafting Table, Town Scrapper, bakery mixer/oven, salvage props, carry tools and defense templates.

Then run `studio/ValidateChocoChaos3DAssets.luau` to check every asset family and verify that all parts created by this pass remain non-collidable, non-touchable and non-queryable. Keep the existing saved map and tracked `.rbxl` checkpoint; never rerun the blank-place `BuildPhase1.luau` against the existing scene.

The models are improved using Roblox primitive geometry, built-in materials and surface labels. Describe them as high-detail stylized 3D until the owner has inspected them in Studio; this pass does not supply custom mesh assets or authored PBR texture maps.

The final asset pass clears its own prior detail folder before measuring model bounds, so repeated runs do not grow/shift successive detail layers. It also covers the visible salvage furniture clones placed in NPC homes, not just the ServerStorage templates.

## Second-stage 3D craftsmanship pass — 2026-11-24
- Added `studio/Phase1PhotorealCraftsmanshipPass.luau` after the previous ultimate detail pass. It is additive and rerunnable, and clears only its own `ChocoChaosCraftsmanshipOwner` folders.
- Added a second geometry layer to the full 100 chocolates (presentation trays, rim/foot details, style-specific ganache/shell/wafers/praline/pearls), eight healing/supply models (gauze winding, case hardware, potion glass/liquid/seals/labels), generated rigs (tailoring, buttons, cuffs, shoulder and face details), candy-fantasy props, carry equipment, salvage furniture, defenses, workshop machines, bakery and Crafting Table.
- Added a read-only validator at `studio/ValidateChocoChaosCraftsmanship.luau` for group coverage and decorative collision/touch/query flags.
- All new pieces are decorative and use native Roblox Parts and built-in materials. Fantasy Tool props remain explicitly non-functional in real-world terms.
- Do not describe these as photoreal imported meshes or PBR textures. No Roblox Studio execution, visual inspection, Play test, or saved RBXL change has been done in this source-only pass.



### Town display-prop coverage follow-up — 2026-11-24
- Extended the second-stage 3D craftsmanship pass to process the six visible Town Rare Chests and two Ammo Supply Crates in Workspace, in addition to the salvage templates and NPC-home salvage furniture.
- Extended the read-only validator to check for all eight decorated town displays.

## Town map expansion — 2026-11-24
- Added `studio/Phase1TownExpansionAndGrandGatePass.luau` and the read-only `studio/ValidateChocoChaosTownExpansion.luau`.
- Expands the town footprint to 600 x 700 studs and adds up to eight furnished NPC homes (33-40) after overlap checks.
- Widens the existing road to 54 studs and extends it toward the south gate, with road markings, sidewalks, lamps, trees and a crosswalk.
- Rebuilds the Town Heart plaza as a multi-tier stone/brass civic square with decorative rings, steps, pylons/lanterns, seating, planters and a sign. The existing functional Town Heart model and service are preserved.
- Upgrades the southern entrance with wider posts, a larger arch, open ornamental gate leaves, welcome plaque, lanterns, crest and a walkable threshold. The center lane remains unobstructed.
- New detail folders are owned by `ChocoChaosTownExpansionOwner` and safely refreshed on reruns. The pass is source-only; Studio execution, visual/walk clearance inspection, Play testing and saved place updates remain outstanding.
- Keep the separate lobby boundary and saved RBXL checkpoint unchanged; do not rerun `BuildPhase1.luau` on the existing place.

## Zombie animation, Starter Sack and Vacuum Bag — 2026-11-24
- Added procedural zombie spawn reveal, profile-specific locomotion, staged attack wind-up/strike/recovery, hit flash/recoil and fallback death slump in `src/client/ChocoChaosPresentation.client.luau`. Blank published animation IDs still use procedural fallbacks.
- Changed `ZombieService` to revalidate the target and apply damage at the strike timing rather than at action start; path refresh is throttled.
- Added separate server-owned Starter Sack storage (6 slots; 12 items per matching stack) with Store/Withdraw controls, respawn preservation and match-end cleanup.
- Added `VacuumBagService`: 15 captures maximum, server-selected living eligible zombie, equipped bag requirement, range/line-of-sight/cooldown checks, roster-ID storage, and safe release checks. Bosses, Exploders and CaptureImmune creatures are excluded by default.
- Added `src/client/ChocoChaosCarryEquipment.client.luau`, the VacuumBagService bootstrap hook, a LootService Equipment grant branch and `studio/ValidateZombieAndBagSystems.luau`.
- Vacuum Bag model already comes from `studio/GenerateCarryAndSalvageModels.luau`; configure profile eligibility with `studio/ConfigureCreaturePresentationProfiles.luau`.
- Do not claim night waves are ready: ZombieWaveConfig.Waves remains empty. Each spawnable rig still requires approved MaxHealth, MoveSpeed, AttackDamage, AttackRange and AttackCooldown. No default Vacuum Bag reward weight/shop price or combat values were invented.
- Static source-only work; Studio and multiplayer Play testing have not been run. The saved `CHOCO_CHAOS.rbxl` checkpoint was preserved.



## Town interiors and shop craftsmanship — 2026-11-24

- Added `studio/Phase1TownInteriorsAndShopCraftsmanshipPass.luau` as a repeatable, visual-only Edit-mode pass for the match town.
- It reveals the existing NPC home volumes as walk-in cutaway interiors and builds interior wall shells, front window glazing, oak floors, ceiling beams, warm lighting, living-room seating, rugs, bedrooms, beds, bedside furniture, kitchen cabinetry/sinks, dining nooks, bookcases and wall art. Homes receive four coordinated interior palettes.
- It upgrades the Gun and Weapons Shop and Healing Shop with walk-in wall shells, service counters, registers, layered side-wall display cabinets, product plinths, category plaques and ceiling lights. It adds trim/pendant details to the existing Chocolate Shop interior without replacing its production stations or shop interaction setup.
- It adds a small road-drain detail layer without widening or relocating the road. All new decorative pieces are non-collidable/non-touchable/non-queryable; shell walls and floors retain collision for room boundaries.
- The pass hides the existing solid `House Volume` / shop `Main Volume` parts but keeps them as named references, then creates replacement shell walls inside its own owned folders. Reruns refresh only those owned folders. Existing gameplay prompts, loot, services, house positions and shop systems are preserved.
- Run after `Phase1TownExpansionAndGrandGatePass.luau`, `Phase1ChocolateShopInteractionPass.luau`, and `Phase1TownLobbyRealismPass.luau`. Source-only: no Studio execution, visual inspection, saved RBXL update, or Play test has been performed.
- Describe the result as high-detail stylized 3D geometry. It does not use imported photoreal meshes or custom PBR textures.


## Owner release directive — full professional game readiness backlog — 2026-11-24

The owner explicitly wants implementation work to continue now, while all gameplay/Play testing is deferred until they request it. Do not stop at a plan or a visual mockup. Work through the backlog in dependency order, preserve existing systems and map, and keep this checklist current in this file and PROGRESS.md. Never mark a task complete merely because a script was authored; distinguish authored, integrated into the saved place, and Studio-tested states.

### A. Lobby, matchmaking and complete UI
- [ ] Replace every old queue sign, billboard status display and physical leave prompt with a clean in-world pad plus a client GUI; preserve the four physical queue footprints and their Solo/Duo/Trio/Squad capacities.
- [ ] Queue GUI: clear mode/capacity, party roster, host indicator, player count, 20-second countdown, START (host only), CANCEL (host only), and LEAVE (any queued player); support mouse, touch and gamepad navigation.
- [ ] Define queue lifecycle precisely: joining, waiting-for-host, countdown, cancelled/reset, queue-full, launch-pending, teleport-failed/retry; server owns membership and all transitions.
- [ ] Keep host departure/handoff, rejoin, player respawn, disconnect and simultaneous touch cases safe; never strand players inside queue walls.
- [ ] Configure and validate LobbyPlaceId/MatchPlaceId deployment contract before claiming match launch is ready.
- [ ] Complete all lobby pages: home, character selection, character shop, chocolate collection, inventory, player record, global rankings, settings, daily spin, queue panel and match result.
- [ ] Apply one polished kid-friendly chocolate visual system across every lobby and gameplay GUI: cocoa/ganache base, cream surfaces, strawberry/caramel/mint/blueberry accents, strong contrast, large readable type, responsive sizing, consistent iconography and clear empty/loading/error/success states.
- [ ] Add real button states, hover/press/focus feedback, page transitions, panel motion, sound toggles, safe-area handling and controller focus; no dead buttons, fake inventory or placeholder purchase success.
- [ ] Audit all GUI screens at desktop, tablet, phone and controller aspect ratios before release.

### B. Daily spin and economy
- [ ] Finish the six-prize Choco Coin wheel UI (1, 5, 10, 25, 50, 100) with accurate weighted result presentation, pointer/segment alignment, easing, result card, cooldown timer and unavailable/error states.
- [ ] Keep the server authoritative for reward selection, one-spin-per-24-hours cooldown, persistence, duplicate requests and reward grant; client animation must resolve to the server's actual prize.
- [ ] Keep the approved currency rules: permanent Choco Coins only from completed match days; Match Shop Cash only from NPC chocolate sales; no zombie-kill cash, loot cash, daily-spin currency, passive income or conversion between wallets.
- [ ] Complete and audit every price, reward, sale payout, healing cost and upgrade cost against the approved economy; leave unapproved values disabled rather than inventing balance.

### C. 3D lobby/town/maps and environment
- [ ] Apply the authored town expansion, gate, Town Heart, road, house exterior/interior, shop interior, premium visual, cinematic detail and final craftsmanship Studio passes in documented order.
- [ ] Build/verify complete lobby map dressing, bakery, character shop, Daily Spin pavilion, queue pads, paths, landscaping, lighting, signage and spawn clearances; remove obsolete physical queue signage.
- [ ] Finish the match town map, all accessible house interiors, Chocolate Shop production area, Healing Shop, Gun/Weapons Shop, Crafting Table, Town Scrapper, salvage locations, loot points and defense placement zones.
- [ ] Check every door, route, staircase, walkway, shop counter, station and spawn point for player clearance and functional interaction reach.
- [ ] Keep visual detail optimized: anchored decorative parts, collision/query/touch disabled where appropriate, streaming-aware grouping and no excessive per-frame effects.

### D. Characters, zombies, bosses and AI
- [ ] Generate, integrate and visually inspect all approved player characters, 45 zombie types, 33 boss types and customer/citizen rigs; preserve distinct silhouettes, materials, facial details and role identity.
- [ ] Ensure all required rigs have valid Humanoid, root/rig joints, collision setup, scale, hitbox and animation controller; no display-only model may be presented as a functional character.
- [ ] Complete spawn profiles and approved per-type health, speed, damage, range, cooldown, resistances, abilities, drops and spawn schedule; do not leave production waves empty or silently invent balance.
- [ ] Finish server-authoritative AI: spawn selection, pathfinding, target selection, attack telegraph/strike/recovery, obstacle handling, stuck recovery, despawn, day/night behavior, Blood Moon and boss-night cadence.
- [ ] Add readable boss health bars with name/phase, damage feedback, boss entrance cue, phase transitions, defeat sequence, rewards and cleanup; keep health/damage server authoritative.
- [ ] Add clear zombie/boss hit, stagger, knockback, death/disintegration/fade effects that remain age-appropriate and non-graphic; ensure effects do not obscure play.
- [ ] Ensure bosses and special zombies have differentiated abilities and behavior rather than only renamed copies; verify Vacuum Bag immunity/eligibility rules.

### E. Animation and movement
- [ ] Author or configure valid published animation assets for player idle, walk, run, jump, fall, land, interact, carry, equip, fire, reload, hurt and defeat.
- [ ] Author/configure zombie-specific idle, patrol, walk/run, chase, attack wind-up, strike, stagger, hit reaction, spawn reveal and death animations.
- [ ] Author/configure distinct boss idle, movement, attack, ability, phase transition, stagger and defeat animations.
- [ ] Author/configure customer/citizen idle, look-around, browse, buy, carry/eat and happy reactions.
- [ ] Add animation priorities, transitions, movement blending, replication expectations and safe procedural fallbacks when a published asset is unavailable.
- [ ] Do not label procedural movement as authored animation; keep asset IDs and ownership status tracked in PresentationConfig and ASSET_TRACKER.

### F. Combat, weapons, tools and defenses
- [ ] Finish all approved fantasy/candy weapon Tool models, grips, muzzle/effect attachments, equip/unequip behavior, firing/reload/impact effects and sound hooks.
- [ ] Complete the Vacuum Gun firing/capture/release flow with clear beam/suction particles, target feedback, capture capacity, cooldown, line-of-sight, eligibility and server validation.
- [ ] Complete Starter Sack and Vacuum Bag models, equip animations, carry/slot GUI, store/withdraw/capture/release feedback, capacity display and match-end cleanup.
- [ ] Finish all defense models and interactions: placement preview, valid-zone checks, crafting, moving, repairing, ammo loading, firing, damage and destruction feedback.
- [ ] Ensure combat is server validated, rate limited and restricted to the intended match targets; all weapon stats and shop prices require approved balance.
- [ ] Add responsive ammo/weapon state, hit confirmation and interaction feedback without duplicate client firing or duplicate remote requests.

### G. Chocolate production, healing, inventory and shops
- [ ] Complete creature-drop processing, mixer recipes/any-combination mixing, crafting table, stock management, scrapper/salvage and NPC checkout sale loop.
- [ ] Give every production station a clear state machine, prompt, progress/feedback animation, sound, output and error handling.
- [ ] Finish all healing and supply items (bandages, first-aid kit, revival kit, healing potion, speed/jump/damage boosts, ammo box) with real server-owned effects, cooldowns and clear UI.
- [ ] Complete shop catalog data, item icons/3D previews, prices, purchase confirmation, insufficient-funds feedback, ownership and inventory updates.
- [ ] Ensure inventory, collection and carry displays reflect actual server data; no fake stock, fake ownership or cosmetic-only action presented as functional.

### H. Audio, visual effects and presentation
- [ ] Create/configure an original, cohesive sound library: UI click/hover/confirm/cancel, spin, reward, queue join/leave/countdown/start, footsteps, character actions, zombie/boss cues, weapon firing/reload/impact, vacuum suction/capture/release, crafting/mixing, shop checkout, healing, day/night and match results.
- [ ] Configure background lobby music and match ambience with master/music/SFX volume controls, mute persistence and no overlapping sound spam.
- [ ] Add optimized particles and effects for chocolate splashes, candy sparkle, machine steam, healing, weapon firing, zombie spawn/hit/defeat, boss abilities and reward reveal.
- [ ] Track all animation/audio asset IDs, permissions, ownership, licensing/source and fallback behavior; do not use invented asset IDs or assume unpublished assets exist.
- [ ] Ensure audio/FX have distance rolloff, cooldowns, accessibility settings and mobile performance budgets.

### I. Engineering, data and release readiness (testing deferred by owner)
- [ ] Audit every RemoteEvent/RemoteFunction for server validation, ownership, distance, rate limits, malformed payloads and replay/duplicate protection.
- [ ] Audit persistence, session locks, retries, shutdown saves, MemoryStore expiry, teleport failure handling, rejoin and data schema migration.
- [ ] Audit Bootstrap ordering and all required dependencies; remove duplicate/retired scripts without breaking mapped source.
- [ ] Ensure configuration is complete: place IDs, wave schedules, rig templates, animation/audio IDs, catalog entries, prices, balance, spawn points and defense zones.
- [ ] Add/update static validators for map coverage, rig validity, animation/audio configuration, economy completeness, UI presence, queue setup, asset collision flags and missing references.
- [ ] Keep testing deferred: do not start Play tests or claim runtime verification until the owner asks. Static inspection and source validation may continue.
- [ ] Before release, owner-authorized Studio QA must cover single-player, full party, all queue modes, host cancel/leave/handoff, countdown, teleport/rejoin, daily spin/cooldown, every shop/station, sack/vacuum, all zombie classes, boss phases, death/respawn, save/rejoin and mobile/controller UI.
- [ ] Final release gate: no critical errors, no dead controls, no placeholder assets presented as complete, no missing required config, no unconfigured place IDs, no unresolved data-loss or exploit risks, and saved .rbxl checkpoint synchronized with source.

### Work reporting rules
- [ ] Update this checklist and PROGRESS.md after each meaningful implementation batch.
- [ ] Mark items as Source Authored, Integrated into Saved Place, or Studio Tested; never collapse these statuses.
- [ ] Preserve the current map and all working features. Never use the blank-place generator on the active place.
- [ ] Prefer focused, idempotent Studio passes and a small number of cohesive commits.
- [ ] The owner explicitly said testing will happen later; continue implementation and static validation without starting gameplay tests.


### GUI-only queue controls — 2026-11-24 (source authored; Studio application pending)
- Reworked the source matchmaking flow so queue status is sent through the player's screen GUI instead of a floating BillboardGui or physical queue status sign.
- Retired legacy queue status signs, BillboardGuis, SurfaceGuis and Leave Queue ProximityPrompts when the server registers the four pads. Touch-to-join remains, and the join prompt remains as an accessible admission option.
- Added a server-validated `ControlQueue` action remote. Only the current host can Start or Cancel; Start requires a selected difficulty and a full party for the selected Solo/Duo/Trio/Squad capacity.
- The 20-second countdown begins only after host Start. Cancel invalidates the active countdown token. If a member leaves before the countdown completes, the countdown is cancelled and the host must start again.
- The queue panel now exposes host-only Start/Cancel controls, plus Leave for every queued player, and displays the countdown and party state.
- Queue mode/capacity, host checks, difficulty validation and reserved-server launch behavior remain server-authoritative. Match launch is still blocked until the real MatchPlaceId is configured.
- Static source inspection only. No Roblox Studio sync, saved-place update, Play test, multiplayer test, or teleport test has been performed. The current RBXL checkpoint is unchanged.


### Queue feedback and creature defeat presentation — 2026-11-24 (source authored; Studio application pending)
- Refined the chocolate queue GUI with a countdown progress strip and a Start control that remains disabled until the host has selected a difficulty and the party has reached the mode's exact capacity. Cancel is shown only while the host-started countdown is active.
- Added a non-graphic chocolate-themed creature defeat effect: a short cocoa/gold sprinkle burst, warm highlight flash, and delayed local dissolve after the death pose. Temporary effect instances are cleaned up automatically.
- These are client source changes only. No Roblox Studio sync, visual inspection, Play test, mobile/controller test, or saved-place update has been performed.


### Boss presentation — live overhead health UI — 2026-11-24 (source authored; Studio application pending)
- Added a boss-only overhead nameplate and health bar to the client creature presentation layer. It displays the boss display name and current/max health, animates the fill when health changes, and shifts its fill color at low-health thresholds.
- The bar is removed with a short collapse when the boss is defeated. It is attached only when the replicated model has `IsBoss = true`; ordinary zombies do not receive the extra UI.
- This does not configure boss stats, schedules, rig templates, or spawning. Those remain separate blockers documented above. No Studio sync or runtime tests were performed.


### Creature readiness audit tool — 2026-11-24 (source authored; Studio execution pending)
- Added `studio/AuditCreatureReadiness.luau`, a read-only Roblox Studio Edit-mode audit for the generated zombie and boss rig folders.
- Checks each roster rig for a Humanoid, root part, positive `MaxHealth`, `MoveSpeed`, `AttackDamage`, `AttackRange`, and `AttackCooldown` attributes required by `ZombieService`.
- Checks configured wave entries against supported difficulties and the zombie roster, and checks boss schedule references against the boss config and boss roster. Reports missing schedules and final-boss configuration as warnings.
- The audit intentionally does not invent combat balance, populate wave schedules, edit templates, or mutate the saved place. Run it in Studio Edit mode after syncing the current source tree. No Studio execution or Play test has been performed.


### Match shop asset audit — 2026-11-24 (source authored; Studio execution pending)
- Added `studio/AuditShopAssets.luau`, a read-only Studio Edit-mode audit of the healing and weapon shop catalogs.
- Validates integer prices, healing shop references to existing consumable definitions, weapon catalog references to `WeaponRosterConfig`, positive damage/range/fire-rate values, and presence of each configured Tool under `ServerStorage.ChocoChaosWeaponTools`.
- Reports configured consumables not currently listed in the healing shop. It does not create missing assets or change balance values.
- No Studio execution, saved-place integration, or Play testing has been performed.


### Local weapon trail and impact feedback — 2026-11-24

- Updated `src/client/ChocoChaosWeaponController.client.luau` with a short-lived, locally rendered neon candy trail from the equipped Tool toward the player's aim direction.
- Added a small expanding impact flash when the local cosmetic ray hits world geometry or a creature. Color follows the existing weapon class palette; melee keeps its separate slash effect.
- Cosmetic raycasts exclude the local character/tool and do not apply damage, change targets, or replace the server-authoritative `FireWeapon` raycast. Server combat validation remains unchanged.
- Effects are anchored, non-collidable, non-touchable, non-queryable, shadow-free and cleaned up with Debris. Range is clamped for visual work only.
- Source authored and statically inspected; not synced into Studio, visually inspected, or Play-tested. The saved `.rbxl` remains unchanged.


### Server-confirmed weapon hit feedback — 2026-11-24

- Updated `src/server/Services/CombatService.luau` to create/use the `WeaponHitConfirmed` RemoteEvent and notify only the player whose server-validated hit damaged a living zombie.
- Feedback includes a defeated flag derived after server damage is applied; clients cannot award themselves hit/defeat confirmations.
- Updated `src/client/ChocoChaosWeaponController.client.luau` with a compact four-piece center hit marker and short HIT / DOWN! label. The effect is token-guarded so overlapping hits do not let an older cleanup hide newer feedback.
- This is presentation-only; server raycasts, match participation checks, tool validation, cooldowns and damage authority remain on the server. No damage values, prices or weapon balance were changed.
- Source authored and statically inspected; not synced into Roblox Studio, visually inspected or Play-tested. The saved `.rbxl` remains unchanged.


## Weapon muzzle presentation — 2026-11-24

- Updated `studio/GenerateWeaponDefenseTemplates.luau` to add a `ChocoMuzzle` Attachment to generated weapon Handles, with offsets selected by the existing candy-weapon archetype (melee, bows, wands, heavy fantasy launchers, shotguns, pistols and compact blasters).
- Updated `src/client/ChocoChaosWeaponController.client.luau` so the local firing flash and candy trail begin at that attachment rather than a generic point on the Handle. Custom Tools without the attachment retain the previous fallback origin; melee slash presentation is unchanged.
- This improves alignment between each generated model's visible emitter and its cosmetic shot effects. It does not change server raycasts, damage, weapon stats, prices or hit authority.
- Source authored and statically checked for attachment creation, client consumption and fallback. The Studio generator has not been run, models have not been visually inspected, and no Play tests or saved-place changes have been made.


## Weapon muzzle burst polish — 2026-11-24

- Extended `src/client/ChocoChaosWeaponController.client.luau` with a short-lived candy-spark burst at the generated `ChocoMuzzle` attachment after the existing muzzle flash.
- Burst count and spread vary by abstract weapon class: heavier bursts for HeavyEnergy, brighter multi-bead bursts for Magic/Energy, and smaller bursts for standard blasters. Melee keeps its existing slash effect without the muzzle burst.
- Spark parts are cosmetic, anchored, non-collidable, non-touchable, non-queryable, shadow-free and automatically cleaned with Debris. They do not affect raycasts, damage or server hit confirmation.
- Source-level checks confirm the burst helper, muzzle origin, class profiles and cleanup call. Roblox Studio visual inspection, generator execution, saved-place integration and Play testing remain pending.


## Zombie wave spawn safety — 2026-11-24

- Hardened `src/server/Services/ZombieService.luau` so a full night wave has one aggregate ceiling of 100 spawn attempts, rather than allowing every individual config entry to request up to 100 independently.
- Wave counts now reject NaN, infinity, non-positive values and fractional counts; malformed entries are skipped with a warning. Requests that exceed the aggregate budget are capped and logged.
- The spawn loop now exits if the wave token changes or the match ends, preventing remaining configured entries from spawning after cancellation.
- This is a safety/robustness limit based on the existing 100-spawn ceiling in the prior code. It does not create zombie schedules, assign creature combat stats, or change damage/balance values.
- Source checks confirm the aggregate cap, finite/integer validation, cancellation guard and warning paths. No Studio execution, live wave run, Play test or saved-place integration has been performed. ZombieWaveConfig and BossConfig remain intentionally unconfigured pending approved schedules and rig stats.


## Server weapon validation hardening — 2026-11-24

- Hardened `src/server/Services/CombatService.luau` to reject non-finite damage, range and fire-rate attributes, including NaN and infinity, before they reach raycast/damage logic.
- Added finite-component checks for client aim vectors before magnitude checks and ray direction use.
- Changed the authoritative fire cooldown from a separate timestamp per player/tool name to one timestamp per player. Rapidly switching between Tools can no longer bypass the server cadence by alternating independent cooldown buckets.
- Player cooldown state is removed on PlayerRemoving. Weapon damage, range, fire-rate balance values and client visual effects were not changed.
- Static source checks confirm finite stat/vector validation, the per-player cooldown key and cleanup. No Studio execution, exploit simulation, Play test or saved-place integration has been performed.


## Defense interaction eligibility — 2026-11-24

- Hardened the shared `nearPosition` gate in `src/server/Services/DefenseService.luau`.
- Crafting-table use, placement, moving, repair and turret ammo loading now require the interacting participant to have a living Humanoid as well as a character root within the allowed distance.
- The helper also validates the supplied position type and positive distance before calculating proximity.
- This closes an interaction gap where an eliminated participant could still invoke defense actions if their character root remained available during the respawn window. It does not change defense recipes, prices, health, resource costs or placement zones.
- Static source checks confirm the alive-character gate and that all proximity-gated defense actions continue to use the shared helper. No Studio execution, Play test or saved-place integration has been performed.


## Turret firing validation — 2026-11-24

- Hardened `src/server/Services/TurretService.luau` so turret damage, range and fire-rate attributes must be finite positive numbers before a turret can fire.
- Ammo must be a positive whole number. Successful shots decrement it without allowing the stored count to go below zero.
- Immediately before applying damage, the service rechecks that the target is still inside the active-zombie folder, the turret is still inside the town defense folder, and the match remains active.
- Existing target selection, line-of-sight raycast, turret recipes, ammo-box cost, damage values and firing cadence are unchanged.
- Static source checks confirm finite-stat validation, whole-number ammo checks, target/turret membership rechecks and non-negative ammo decrement. No Studio execution, Play test or saved-place integration has been performed.


## Latest source update — DefenseService input hardening
- `DefenseService.luau` now validates finite numeric values and finite Vector3 components before placement-zone and proximity calculations, rejecting NaN/infinite coordinates or distances.
- Resource cost entries must be finite nonnegative whole numbers. Placement MaxHealth and repair costs/health values must be finite and valid; invalid or nonpositive defense health cannot be repaired.
- Turret ammo rule validation also rejects non-finite values. Existing configured balance values and gameplay costs were not changed.
- Commit: `3de636bc13fb72a323c14d6f7e3dc9518031a2ae`.
- Validation performed: source-level review only. No Roblox Studio execution, Play tests, multiplayer tests, or saved-place integration were performed, per owner instruction.


## Latest source update — creature spawn and AI validation
- `ZombieService.luau` now rejects spawn requests with a non-string creature name or non-finite/invalid Vector3 spawn position before cloning a template.
- Creature combat templates must provide finite positive MaxHealth, MoveSpeed, AttackDamage, AttackRange, and AttackCooldown values. The AI also ignores non-finite computed target distances.
- This is input/configuration hardening only: no creature stats, pathfinding cadence, damage balance, wave schedule, or boss schedule were changed.
- Commit: `e66b7a135e0d491d3113eae19f8e0a2d12fe2f30`.
- Validation performed: source-level checks only. Roblox Studio, Play, multiplayer, and saved-place testing remain deferred until requested.


## Latest source update — Town Heart health safety
- `TownHeartService.luau` now validates finite health/damage values and finite player/root positions before applying damage or accepting an upgrade proximity check.
- Invalid/non-finite configured maximum or initial health values fall back to safe configured defaults before clamping; the approved baseline remains 100 starting health and 1000 maximum health.
- Town Heart defeat handling is now one-shot: reaching zero health fires the destruction event and ends the match only once, even if additional damage calls arrive.
- Upgrade cost and amount remain unconfigured; no new prices or upgrade values were invented.
- Commit: `c9c8302d9184b5e66aee9d57e592baf3d5e32ac1`.
- Validation performed: static source checks only. No Roblox Studio, Play, multiplayer, or saved-place testing was performed.


## Latest source update — consumable validation
- `ConsumableService.luau` now validates each consumable definition before granting or using it. Healing amounts, heal-over-time tick counts/durations, and timed boost multipliers/durations must be finite and positive (boost multipliers must exceed 1).
- Healing rejects invalid amounts/MaxHealth values, and teammate revival checks both characters' root coordinates before distance calculations.
- Existing consumable effects, inventory stack limit, and balance values were not changed.
- Commit: `c84d84e6db6260b86af92fe16044be98c7b2db9e`.
- Validation performed: static source checks only. No Roblox Studio, Play, multiplayer, or saved-place testing was performed.


## Match shop transaction and eligibility hardening — 2026-11-24

- Updated `src/server/Services/ShopService.luau` to require a living match participant before either shop purchase.
- Shop proximity now validates the shop instance type and finite player/shop coordinates before measuring distance; malformed or missing shop geometry fails closed.
- Shop item IDs and prices are validated, and weapon damage/range/fire-rate values must be finite positive numbers.
- Weapon Tools are cloned and configured before match cash is charged. If inventory delivery fails after charging, the Tool is destroyed and the match cash is refunded; failures are logged for diagnosis.
- Existing shop prices, weapon stats, item effects and shop range are unchanged. This is source-only hardening; no Studio, Play, multiplayer or saved-place testing was performed.


## Match state economy and inventory validation — 2026-11-24

- Hardened `src/server/Services/MatchStateService.luau` with shared finite-number and whole-number validation for match cash, survival days, team resources, creature drops, player chocolate, chocolate stock and crafted defenses.
- Counter increments now reject non-finite overflow instead of storing invalid totals. Resource spending validates every cost and available balance before subtracting any resources.
- Player-facing getters safely return empty/default snapshots for invalid or departed Player references.
- Existing economy rules, resource names, reward amounts, recipes and gameplay balance were not changed. Source commits: `3fe55fef` and follow-up `20f647d2`.
- Source-level inspection only. No Roblox Studio execution, Play/multiplayer tests or saved-place integration were performed; testing remains deferred until requested.


## Loot reward and search reliability — 2026-11-24

- Hardened `src/server/Services/LootService.luau` so only living active participants can search loot locations.
- Loot-table weights and aggregate weight totals must be finite and positive; malformed totals fail closed. Resource, chocolate and consumable rewards require valid positive whole-number amounts, while direct healing requires a finite positive amount.
- Search proximity now checks finite character/loot positions and distance, confirms the loot model is still in Workspace, and validates its location ID.
- Weapon rewards validate finite positive combat stats and protect Tool preparation/delivery with failure handling. Reward-grant exceptions release the location's looted marker and log the error rather than leaving the chest permanently consumed.
- Existing loot tables, weights, reward values and balance were not changed. Source commit: `52bb0f08`.
- Source-level inspection only. Roblox Studio, Play/multiplayer tests and saved-place integration remain deferred until requested.


### Match lifecycle input validation — 2026-11-24

- Hardened `src/server/Services/MatchStateService.luau` so participant-only operations require a real Player still parented to Players.
- Match phase updates now require an active match, the supported Day/Night phases, and a finite whole-number day within the configured maximum. Blood Moon and Boss Night flags are only accepted during Night.
- Teleport initialization now rejects invalid/departed Player references and malformed supplied MatchId values rather than coercing arbitrary data into a session identifier.
- Existing match schedules, difficulty/mode choices, economy and balance values were not changed. Static source inspection only; no Studio/Play/multiplayer tests or saved-place integration were performed.
- Source commit: `b4db6d2cdf9cb2ff7e8fa065e151755a2388f9d0`.


### Vacuum Bag capture and release validation — 2026-11-24

- Hardened `src/server/Services/VacuumBagService.luau` to require a connected Player and a living character with a valid HumanoidRootPart for capture and release actions.
- Added finite Vector3 checks for player/head/target positions, line-of-sight ray directions, release offsets and ground hit positions; invalid or unavailable range settings fail closed.
- Existing capture roster, capacity, cooldowns, release boundaries, teammate spacing and creature eligibility remain unchanged. No combat stats or balance values were added.
- Static source inspection only; no Studio execution, Play/multiplayer tests or saved-place integration performed. Roblox Studio testing remains deferred.
- Source commits: `9d65c8e4381ecc57356a38fae73001bc643e7140` and `0c1f7be1cd41428d3c422491194f0238e55beff5`.


### Carry inventory and dropped pickup validation — 2026-11-24

- Hardened `src/server/Services/CarryInventoryService.luau` so inventory mutations require a connected Player in the active match and finite positive whole-number item amounts.
- Hand-slot drop requests are bounded by the configured stack limit; invalid slot indices and non-finite amounts are rejected.
- Dropping now requires a living character, valid root/forward vectors and a finite positive drop distance before creating a world pickup.
- Pickup collection rechecks active-match eligibility. Existing slot counts, stack limits, categories, sack behavior and item balance are unchanged.
- Static source inspection only; no Studio execution, Play/multiplayer tests or saved-place integration performed. Roblox Studio testing remains deferred.
- Source commits: `f955c57ba372347f18a4e68a573b1127fd783850` and `3a3b39181b8d52c79b4c4eb0e9703f3e81527e01`.


## Loot weapon roster lookup fix — 2026-11-24

- Fixed a source bug in `LootService`: weapon rewards now resolve their combat attributes from the existing `WeaponRosterConfig` lookup using the reward's ToolTemplate ID. The previous code referenced an undefined `stats` variable, so valid weapon rewards could never pass the stat check.
- ToolTemplate IDs are now checked for a non-empty bounded string, and missing roster entries fail closed before any Tool is cloned or delivered.
- No weapon stats, reward tables, drop weights, prices or balance values were changed.
- Source commit: `4cc44fc27a893d1e4f41cad17a547b05dd79f583`. Static source inspection only; no Roblox Studio, Play, multiplayer or saved-place tests were run.


## Chocolate production interaction hardening — 2026-11-24

- Hardened `ChocolateProductionService` so processing, mixing and restocking require a connected Player who is an active match participant with a living Humanoid.
- Station proximity now verifies valid BasePart geometry and finite player/station coordinates and distance before allowing an interaction. Shared count validation now rejects NaN and infinite values.
- Existing production recipes, output amounts, material costs, restock behavior, sale prices and payout rules were not changed.
- Source commit: `505e5fa33de2eb1deb22b5daba2c9398f1c1e385`. Static source inspection only; no Roblox Studio, Play, multiplayer or saved-place tests were run.


## Persistent profile numeric-data hardening — 2026-11-24

- Hardened `PlayerDataService` profile normalization so stored Choco Coin balances and best-survival-day values must be finite, nonnegative numbers before conversion to whole numbers. Malformed, negative, NaN or infinite stored values normalize to zero rather than contaminating live profile state.
- Duplicate approved character IDs are filtered during normalization, preventing malformed profile arrays from duplicating ownership entries.
- Profile session-lock expiry values that are missing or non-finite are treated as expired rather than allowing invalid metadata to block profile acquisition indefinitely.
- `RecordDaysSurvived`, `AddChocoCoins` and `TrySpendChocoCoins` now reject non-finite inputs. Coin awards also reject a non-finite resulting balance before mutating the profile.
- Existing valid balances, approved characters, currency rules and progression values are preserved; no economy or balance values changed.
- Source commit: `ed49a510014314c3ee0a07e110a2b59b3e4ebf60`. Static source inspection only; no Roblox Studio, Play, multiplayer, DataStore/live-service or saved-place tests were run.


## Daily Spin reward validation hardening — 2026-11-24

- Hardened `src/server/Services/DailySpinService.luau` to require a connected Player before status or spin operations and to fail closed when the configured cooldown is not a positive finite whole number.
- Pavilion proximity now validates the pavilion/model, character root, finite world positions and finite distance before allowing a spin.
- Reward selection now filters malformed entries, requires a bounded non-empty reward ID, the supported Coins reward type, a positive finite whole-number amount and a positive finite weight. Weight accumulation is checked for overflow; the fallback selects the last eligible reward rather than an arbitrary final config row.
- Persisted cooldown timestamps are normalized before use, and remaining time is clamped to the configured cooldown window. Existing valid reward amounts, weights, 24-hour cooldown, wallet behavior and wheel presentation were not changed.
- Source commit: `e5c53542c19de6ed856600eec474c36ba9d6b05d`. Static source inspection only. No Studio, Play, multiplayer, MemoryStore live tests or saved-place integration were performed.


## Atomic party chocolate-sale payouts — 2026-11-24

- Added `MatchStateService.AddMatchCashToParticipants`, which validates the active match, every recipient's participant status, duplicate recipients, the positive whole-number payout and every resulting wallet balance before mutating any participant wallet.
- Updated `ChocolateProductionService.TryCustomerPurchase` to use the batch payout instead of crediting players one at a time. If validation fails, the consumed chocolate stock is restored and no participant receives a partial payout.
- Existing sale prices, party payout percentages, match-cash rules and stock quantities are unchanged. This does not award permanent Choco Coins.
- Source commits: `afafa72952c32ed56bb90082cd6215d2de454f05` and `de0c3bc3475154d03a1e9205a68fa2ea23307051`. Static source inspection only; no Studio, Play, multiplayer or live-service tests and no saved-place integration were performed.


## NPC shopper path and rig input hardening — 2026-11-24

- Hardened `src/server/Services/NPCShopperService.luau` to validate finite spawn/checkout positions and require actual BasePart waypoints before pathfinding or spawning a customer.
- Path creation, path computation and MoveTo calls now fail closed when Roblox rejects the operation. Waypoint positions and the customer's root position are checked for finite Vector3 components before movement.
- Customer rig setup now verifies the HumanoidRootPart type and normalizes invalid/non-positive/extreme rig-scale attributes to the existing neutral scale. Customer interval, maximum active count and template name are validated before the spawn loop starts.
- Existing customer pacing, path timeout, sale flow, payout rules, spawn interval and active-customer limit are unchanged. No customer template or gameplay balance values were invented.
- Source commit: `9becce6e825ab8eec44c23de74e772de0f1d45a6`. Static source inspection only; no Studio, Play, multiplayer, pathfinding or saved-place tests were performed.


## Chocolate restock input validation — 2026-11-24

- Hardened `ChocolateProductionService.Restock` to require a bounded, non-empty chocolate ID that resolves to an actual Model in the approved server chocolate catalog before consuming the player's inventory.
- Restock quantities now use the service's existing positive finite whole-number validator, rejecting NaN, infinity, fractional and non-positive values while preserving numeric-string compatibility through the existing `tonumber` conversion.
- Existing restock interaction distance, inventory consumption, stock transfer and rollback behavior are unchanged. No recipes, stock limits, prices or economy values were changed.
- Source commit: `0e3b836e3174727fb3d0b318e513a5e33edb29b4`. Static source inspection only; no Studio, Play, multiplayer, economy or saved-place tests were performed.


## Character appearance swap failure safety — 2026-11-24

- Hardened `src/server/Services/CharacterAppearanceService.luau` to reject disconnected players and selected characters that are not owned in the loaded profile.
- Character template and cloned rig validation now requires a Humanoid and a real BasePart HumanoidRootPart. Clone, pivot, parenting and Character assignment are protected so a failed swap destroys the incomplete clone, leaves the existing character intact, clears the in-progress guard and returns a controlled failure.
- Existing owned-character selection, template names, appearance flow and character catalog are unchanged. No prices, unlocks or progression values were changed.
- Source commit: `8693bf59b34b862dc149ea1775c4adecf335ed9c`. Static source inspection only; no Studio, Play, respawn, multiplayer or saved-place tests were performed.


## Character shop outcome and input hardening — 2026-11-24

- Hardened `src/server/Services/CharacterShopService.luau` to validate connected players, bounded character IDs, finite positive whole-number prices and actual character Model/Humanoid/BasePart-root templates before purchase or selection.
- Fixed purchase handling that previously ignored a failed appearance swap: a successfully paid and recorded purchase remains successful, with a clear retry-on-character-ready message and the selected character retained for the existing CharacterAdded retry path.
- Character selection now restores the previous SelectedCharacter attribute if applying the newly selected appearance fails, preventing the saved selection state from drifting away from the character currently in use.
- Corrected catalog availability to use an explicit true template-readiness result. Existing catalog entries, ownership, unlocks, prices and progression remain unchanged.
- Source commits: `ac7febb200d5fcf03b0ec473ae9b993ae0ee4157` and `1ea072a88a81f09cfadbe5c3d454eb3dccefef2a`. Static source inspection only; no Studio, Play, respawn, multiplayer, DataStore or saved-place tests were performed.


## Owned character appearance retry reliability — 2026-11-24

- Added a bounded retry path in `src/server/Services/CharacterAppearanceService.luau` for owned-character appearance application after profile load and character respawn. Transient failures such as the character not being ready or another swap already being in progress are retried up to three times with a short delay.
- Retries stop when the player disconnects, the profile is not loaded, the selected character is not owned, or the current character is already the custom rig. The existing in-progress guard and failure-safe clone cleanup remain in place.
- Existing character ownership, selected character, templates and shop rules are unchanged. No gameplay values or unlocks were changed.
- Source commits: `e6d40713f786aedfef06a8e24f6a49646653fd19` and `0cd87b9522ad272e40c7b2d11aece8421b52e587`. Static source inspection only; no Studio, Play, respawn, multiplayer or saved-place tests were performed.


## Leaderboard input and numeric safety — 2026-11-24

- Hardened `src/server/Services/LeaderboardService.luau` to require a connected Player, a configured leaderboard key, a positive finite whole-number amount and an explicit supported aggregation mode (`best` or `total`) before writing.
- Ordered-store updates now normalize malformed/negative stored values, preserve best-score behavior, and fail the write rather than silently accepting an overflowing lifetime total. Update locks are still released after the protected DataStore operation.
- Personal lookups and page sizes now reject malformed, non-finite or fractional IDs/limits safely; returned row IDs and values are normalized before formatting names and display data.
- Existing leaderboard keys, sort order, page-size defaults, score meanings and progression rules are unchanged.
- Source commits: `f231875e0ffdfe7f9784eb72e7da68cd48445aab` and `93f7e8df3a80421a36eaa6407fcd4f7bc637cf27`. Static source inspection only; no Studio, Play, DataStore, leaderboard, multiplayer or saved-place tests were performed.


## Character shop proximity validation — 2026-11-24

- Hardened `src/server/Services/CharacterShopService.luau` so purchase and selection proximity checks fail closed unless the shop is a Model/BasePart, the player has a living Humanoid and a valid HumanoidRootPart, and both world positions contain finite coordinates.
- Shop pivot retrieval is protected so a malformed or transiently unavailable shop cannot throw through a character purchase/selection remote. The existing 40-stud interaction radius, character prices, ownership, catalog availability and selection behavior are unchanged.
- Source commit: `8f6707e2b8702cf2d4093289767d6211b176bf4b`. Static source inspection only; no Studio, Play, character shop, DataStore, multiplayer or saved-place tests were performed.


## Rejoin session record validation — 2026-11-24

- Hardened `src/server/Services/RejoinService.luau` before a player can inspect or use a saved rejoin session. Player IDs and match IDs are bounded/validated; session membership must be a real table containing the requesting user; heartbeat, destination PlaceId, server identifier and access code must be valid before a rejoin is offered.
- Optional empty-server timestamps are validated before expiry arithmetic, preventing malformed MemoryStore session fields from throwing through the rejoin remote. Existing session TTL, 60-second heartbeat freshness rule, empty-server grace period, access-code routing and rejoin eligibility remain unchanged.
- Source commit: `5f9ed46a2b61303999774d9f900928e552d29d93`. Static source inspection only; no MemoryStore, teleport, Studio, Play, multiplayer or saved-place tests were performed.


## Rejoin session creation and presence validation — 2026-11-24

- Hardened `RejoinService.CreateSession` to reject malformed match/access/server identifiers, invalid destination PlaceIds, empty/oversized mode or difficulty values, party arrays outside the existing 1–4 player capacity, disconnected/non-Player entries and duplicate user IDs before writing MemoryStore records.
- `MarkPlayerJoined` and `MarkPlayerLeft` now validate match IDs and user IDs before attempting presence updates; the leave path also requires a valid remaining-player array. This prevents malformed internal calls from indexing or iterating invalid data.
- Existing party capacity, match routing, session TTL, heartbeat cadence, rejoin eligibility and gameplay rules are unchanged.
- Source commit: `aad2608fbc5f7926a2247e9497f7fac77f809346`. Static source inspection only; no MemoryStore, teleport, Studio, Play, multiplayer or saved-place tests were performed.


## Rejoin presence record hardening — 2026-11-24

- `RejoinService.MarkPlayerJoined` now rejects malformed stored `UserIds` and non-table `ActiveUserIds` before membership checks or insertion.
- `MarkPlayerLeft` now verifies that the leaving user belongs to the session, rejects malformed active-user collections (including invalid or duplicate IDs), and derives `EmptySince` from the authoritative filtered `ActiveUserIds` list rather than trusting the caller-supplied remaining-player count.
- Existing session capacity, TTL, heartbeat, grace period, rejoin routing and gameplay behavior are unchanged. Static source inspection only; no MemoryStore, teleport, Studio, Play, multiplayer or saved-place tests were performed.
- Source commit: `9bc691d60ff86d5b5f7776b98eae8f13958f70ea`.


## Production inventory access control — 2026-11-24

- Restricted `MatchStateService.GetProductionState` to connected players registered as participants in the currently active match. Lobby players, spectators, departed players and invalid remote callers now receive no shared production snapshot.
- Updated `ChocolateProductionService.GetProductionState` to return a controlled unavailable response when the match-state service denies access, rather than dereferencing a missing snapshot.
- This closes a remote-query information leak affecting shared team resources, creature drops and chocolate stock. It does not change inventory, crafting, sales, prices, match eligibility or economy rules.
- Source commits: `71f46dd0eb000ae32886d4fe2fb858f3ded0061f` and `19c51364b541a597d655c0a1e3fbade071fee924`. Static source inspection only; no Studio, Play, multiplayer or saved-place tests were performed.


## Matchmaking queue movement and pad validation — 2026-11-24

- Hardened `src/server/Services/MatchmakingService.luau` so queue pads with malformed join plates, floors or wall containers are skipped with a warning instead of triggering an assertion that can stop the matchmaking service from initializing.
- Queue wall updates now tolerate a missing/removed wall container. Queue-slot and queue-exit character movement validate the live character, Humanoid and HumanoidRootPart, protect pivot/CFrame operations, and fail safely if the pad geometry or character changes during the operation.
- Existing queue modes, party capacities, countdowns, host/difficulty rules, teleport behavior, movement offsets and match balance remain unchanged.
- Source commit: `ef8b68d9c5f2b9ed08f057cbb217ef0e4680c74f`. Static source inspection only; no Roblox Studio, Play, teleport, multiplayer or saved-place tests were run.


## Profile load disconnect race fix — 2026-11-24

- Fixed a profile-loading race in `src/server/Services/PlayerDataService.luau`: if a player disconnects while the yielding DataStore lock/acquisition request is in flight, the service now avoids attaching a profile to the departed Player and attempts to release the session lock it just acquired.
- The lock release is conditional on the stored session still belonging to this server, so it does not clear a newer server's lock. Existing profile fields, currency, progression, retry behavior and session-lock duration are unchanged.
- Source commit: `1840fd906e82a7b5a1644909c1e2814e1e5c77b5`. Static source inspection only; no DataStore live tests, Studio, Play, multiplayer or saved-place tests were run.


## Leaderboard remote read throttling — 2026-11-24

- Added per-player server-side throttling to the `GetLeaderboard` RemoteFunction in `src/server/Services/LeaderboardService.luau`. Repeated requests within two seconds now receive a controlled retry message instead of repeatedly triggering OrderedDataStore reads and username lookups.
- The handler validates that the caller is still a connected Player, and the throttle entry is cleared when that player leaves. Existing leaderboard keys, page size, ranking order, score values and UI data shape are unchanged.
- Source commit: `fdebbec0ce3dc099b44ff9af5deeb49424ba07bd`. Static source inspection only; no live DataStore, Studio, Play, multiplayer or saved-place tests were run.


## Matchmaking teleport callback departure guard — 2026-11-24

- Hardened `MatchmakingService.addPlayer` to require a live, connected Player before any queue membership, attributes, wall state or slot movement can be changed.
- This closes a lifecycle edge case where a delayed `TeleportInitFailed` callback could arrive after `PlayerRemoving` and attempt to restore a departed player into the lobby queue, potentially leaving a stale party entry or consuming a queue slot.
- Existing queue capacity, host selection, countdown, teleport handling and match rules are unchanged.
- Source commit: `5e3efcdc3f2536ef421f1f9a13ebabf6941df4d6`. Static source inspection only; no Studio, Play, teleport, multiplayer or saved-place tests were run.


## Match-state player type guard — 2026-11-24

- Hardened the shared `MatchStateService.validPlayer` predicate to verify `typeof(player) == "Instance"` before calling `IsA("Player")`. Invalid values supplied to player-facing state helpers now fail closed instead of raising an indexing/method error.
- This protects participant checks and read helpers that share the predicate; connected-player requirements and all match, inventory, currency and progression rules remain unchanged.
- Source commit: `b7b69b1a514b95b64697e81ec46c42874593af13`. Static source inspection only; no Studio, Play, multiplayer or saved-place tests were run.


## Defense remote model argument guard — 2026-11-24

- Hardened `DefenseService.validModel` to verify a supplied defense reference is an actual Roblox Instance and a Model before checking its parent. Invalid client-supplied values now fail closed instead of raising an `IsA` method error in move, repair and turret-loading request paths.
- Valid placed defenses still must belong to the active town Defenses container; ownership, placement zones, crafting costs, repair costs, turret ammunition and all gameplay values are unchanged.
- Source commit: `55ad1dee8cb36fb87d1077c85313725444a10a48`. Static source inspection only; no Studio, Play, defense interaction, multiplayer or saved-place tests were run.


## Character shop player argument type guard — 2026-11-24

- Hardened `CharacterShopService.validPlayer` to verify `typeof(player) == "Instance"` before calling `IsA("Player")`. Malformed non-Instance values passed to the service now fail closed rather than raising a method-indexing error; the existing connected-player requirement remains in place.
- Character catalog, ownership, purchase/selection behavior, shop distance, prices and progression are unchanged.
- Source commit: `ce1fab793812ac0f602d0c2b1cc401d6464e6ab6`. Static source inspection only; no Roblox Studio, Play, character shop, DataStore, multiplayer or saved-place tests were performed.


## Match shop player and proximity validation — 2026-11-27

- Hardened `src/server/Services/ShopService.luau` so match-shop actions verify the caller is a connected Player, the match state is a valid active state, and the participant collection is valid before proceeding.
- Shop proximity now validates the player and requested shop name, safely handles Model/BasePart positions, and protects `GetPivot()` so a transiently unavailable or malformed shop fails closed rather than throwing through a purchase remote. The existing 40-stud interaction radius is unchanged.
- Healing/weapon catalog entries, prices, match-cash rules, consumable grants, weapon stats, inventory behavior and all balance values are unchanged.
- Source commit: `2718ae175da17ce1289d87f5ada3318042f8e1dd`. Static source inspection only; no Roblox Studio, Play, shop interaction, DataStore, multiplayer or saved-place tests were performed.


## Defense service access and crafting proximity guard — 2026-11-27

- Hardened `DefenseService.active` to require a real connected Player, a valid active match-state table and a valid participant collection before defense actions proceed.
- Hardened crafting-table proximity so the discovered object must be a Model or BasePart, Model pivot retrieval is protected, and only a finite Vector3 position is accepted. A missing, malformed or transiently unavailable crafting table now fails closed instead of throwing through defense crafting.
- Existing defense recipes, placement rules, ownership, repair costs, team resources, turret ammunition and gameplay balance are unchanged.
- Source commit: `9235375addb3af131d06fd6a18eab872d189ed31`. Static source inspection only; no Roblox Studio, Play, defense interaction, multiplayer or saved-place tests were performed.


## Consumable service access validation — 2026-11-27

- Hardened `ConsumableService.isActive` to require a real connected Player, a valid active match-state table, and a valid participant collection before granting or using match consumables.
- Hardened `GetInventory` to return an empty inventory for invalid or disconnected callers rather than reading player attributes from an invalid reference.
- Healing, revive, speed/jump/damage boost effects, item counts, cooldowns, stack limits, and all configured balance values remain unchanged.
- Source commit: `2e0d99fd9647a0ba1af76fbce34ea1c8a66d59bc`. Static source inspection only; no Roblox Studio, Play, consumable interaction, multiplayer or saved-place tests were performed.


## Owner requirement — complete systems, anti-cheat and asset protection — 2026-11-27

The completion target covers the entire playable game, not only 3D models. Every player-facing feature must be connected end-to-end: lobby/queues, match lifecycle, map interactions, NPCs, loot, creature drops, scrapper, manual mixer, stock tables, customer purchases and payouts, healing inventory/use, weapon purchase/equip/combat, crafting, defenses, Town Heart, zombies, bosses, progression, rewards, persistence, rejoin, settings, HUD, audio, animations, and all shop/collection interfaces.

### Security and exploit-resistance requirements

- Treat every client RemoteEvent/RemoteFunction argument as untrusted. Validate type, bounds, finite numbers/vectors, enum/catalog IDs, ownership, active-match membership, character state, distance, line-of-sight where relevant, cooldown, inventory, wallet, stock, and state transitions on the server.
- Keep currency, inventory grants/removals, purchase settlement, drops, crafting, damage, health, NPC sales, match results, unlocks, and persistent writes server-authoritative. Client UI and effects are presentation only.
- Add per-player and per-action rate limits, duplicate-request/idempotency protection, transaction rollback or atomic mutation where multiple values change, and cleanup on PlayerRemoving/MatchEnded.
- Detect impossible movement, fire cadence, reach, repeated invalid remote calls, unauthorized instance references, and impossible economy/progression changes with conservative server-side checks. Log evidence and use graduated responses; do not punish on a single noisy signal or trust client-reported detections.
- Never place DataStore/API secrets, privileged tokens, authoritative formulas, private server codes, or security-sensitive configuration in replicated/client files. Keep server-only modules and assets in ServerScriptService/ServerStorage where appropriate.
- Review every RemoteEvent/RemoteFunction and every server service entry point. Audit DataStore/MemoryStore/Teleport failure paths, profile/session locks, rejoin, duplicate rewards, race conditions, and permission boundaries.
- Minimize unnecessary replicated assets and metadata; do not expose unused prototypes or server-only content. Keep source maps and asset permissions intentional.
- Anti-reverse-engineering is a risk-reduction goal, not a guarantee. Roblox clients must receive assets/code needed to render or play, so a determined player may inspect or extract replicated content. Do not promise that client code, meshes, textures, animations, or replicated assets are impossible to copy. Protect valuable logic and secrets by keeping them server-side, limiting replication, using original assets, and avoiding secret material in client code. Obfuscation alone is not security.
- Maintain a security issue log and static audit checklist. Release is blocked by exploitable currency/inventory duplication, client-authoritative damage/purchases, remote abuse, exposed secrets, or broken profile/session ownership.
- Do not begin Play, exploit simulation, multiplayer, or Studio tests until the owner explicitly authorizes testing. Static review can proceed meanwhile.


## Working rule for future continuation

Treat the owner's "continue" as authorization to keep progressing through the whole CHOCO CHAOS completion backlog, not as permission to skip dependencies or testing restrictions. Prioritize end-to-end functional completeness and security alongside visuals. Track each feature as source-authored, generated in Studio, integrated into the saved place, statically reviewed, or runtime-tested; never collapse these into one "done" status.


## Defense placement bounds hardening — 2026-11-27

- Hardened `DefenseService.overlapsExistingDefense` to validate the requested placement and new model bounds before calculating overlap.
- Protected model-bound retrieval with `pcall`. If an existing defense has malformed, unavailable, non-finite, or zero-sized bounds, placement now fails closed rather than allowing an exception or treating the occupied area as empty.
- Existing overlap padding, placement zones, defense sizes, ownership, costs, and gameplay balance are unchanged.
- Source commit: `ed3871bcc4c32b6b45e826d4c1c95161c2a91821`. Static source inspection only; no Roblox Studio, Play, defense interaction, multiplayer, or saved-place tests were performed.


## Match return handler validation — 2026-11-27

- Hardened `MatchResultService.ReturnToLobby` to reject non-Player, invalid, or disconnected caller references before reading player properties or attributes.
- The handler now safely reads the matchmaking configuration and fails closed when the configuration table is unavailable. The existing ended-match authorization, five-second per-player throttle, configured PlaceId requirement, and protected teleport call remain in place.
- No PlaceIds, rewards, or gameplay values were changed.
- Source commit: `92d63b7d36769bd4fab733c0b5d5435c4bf87780`. Static source inspection only; no Roblox Studio, teleport, Play, multiplayer, or saved-place tests were performed.


## Town Heart participant validation — 2026-11-27

- Hardened `TownHeartService.isParticipant` to require a real connected Player, a valid active match-state table, and a valid participant collection before Town Heart upgrades can proceed.
- Invalid or disconnected player references and malformed match-state data now fail closed instead of being dereferenced by the upgrade path.
- Town Heart health, upgrade costs/amounts, proximity distance, match-cash rules, and defeat behavior are unchanged.
- Source commit: `685684c8b554c514209a1166fe16261b929e9fe3`. Static source inspection only; no Roblox Studio, Play, upgrade interaction, multiplayer, or saved-place tests were performed.


## Weapon fire participant validation — 2026-11-27

- Hardened the `CombatService` weapon-fire remote handler to validate that the caller is a connected Player before reading player properties.
- The handler now validates the match-state table, requires `Active == true`, and verifies the participant collection is a table containing the caller before processing aim or weapon data.
- Server raycasts, equipped-tool checks, weapon attributes, fire cadence, damage authority, and all combat balance remain unchanged.
- Source commit: `308e322993cee1ccf78c2501194b716218f1274d`. Static source inspection only; no Roblox Studio, weapon firing, Play, exploit simulation, multiplayer, or saved-place tests were performed.


## Carry inventory participant and equipment validation — 2026-11-27

- Hardened `CarryInventoryService.active` to validate the match-state value and participant collection before checking membership. Invalid state data now fails closed.
- Hardened `HasVacuumBag` to reject invalid, non-Player, and disconnected player references before reading character or backpack state.
- Sack capacity, stack limits, pickup behavior, item handling, equipment ownership, and balance are unchanged.
- Source commit: `d85eeba5006580bdf6540d70642c9ffd23a2e42c`. Static source inspection only; no Roblox Studio, Play, inventory interactions, multiplayer, exploit simulation, or saved-place tests were performed.


## Loot search participant and target validation — 2026-11-27

- Hardened `LootService.inMatch` to require a real connected Player, valid active match-state table, and valid participant collection before loot can be searched.
- Hardened `LootService.Search` to validate the supplied target is an Instance Model before calling model methods.
- Existing 14-stud search distance, location-once-per-match behavior, loot selection, reward validation, grant rollback, and reward balance remain unchanged.
- Source commit: `c618bb9f8f158c31ba0f8323aefe3cb3b9bb9665`. Static source inspection only; no Roblox Studio, loot interactions, Play, exploit simulation, multiplayer, or saved-place tests were performed.


## NPC shopper match-state and point validation — 2026-11-27

- Added a fail-closed match-state helper to `NPCShopperService` and used it before customer spawning, customer purchases, and the day-phase spawn loop.
- Hardened customer spawn/checkout point validation to require an actual BasePart before reading its position.
- Customer cadence, stock selection, pathfinding, purchase behavior, and balance remain unchanged.
- Source commit: `86678da4cd725ea881c6a6e7d10384776156e361`. Static source inspection only; no Roblox Studio, NPC pathfinding, shop purchase, Play, multiplayer, or saved-place tests were performed.


## Daily Spin economy guard — 2026-11-27

- Found a conflict between the configured Daily Spin coin prizes and the later owner-approved economy rule: permanent Choco Coins are awarded only at match end for full in-game days survived; Daily Spin cannot grant permanent coins.
- Disabled the unapproved coin reward table and removed Daily Spin's dependency on the persistent Choco Coin wallet. The server reward grant now fails closed until an approved non-currency reward is defined.
- Updated the lobby wheel panel to explain the pause and show an honest "rewards not configured" state instead of advertising coin odds.
- The 24-hour cooldown and wheel presentation code are retained for a future approved reward set. No prices, odds, rewards, or currency conversions were invented.
- Static source/document review only. No Studio, Play, DataStore, MemoryStore, multiplayer, or saved-place tests were run.


## Scrapper transaction rollback and input validation — 2026-11-27

- Hardened SalvageService's active-match and proximity helpers to require a connected Player, valid active match state/participant list, living character, finite positions, and a valid BasePart target.
- Added fail-closed Model validation for salvage and scrapper targets, plus validation of carried material slot IDs, categories, and positive whole-number amounts before deposit.
- Fixed a partial-commit duplication bug: if Wood was credited to team storage but the subsequent Metal credit failed, the old rollback restored the player's carried materials without removing the Wood already credited. The service now reverses every successful team-resource credit before restoring inventory; if that rollback itself fails, it does not restore the carried items and logs the failure to avoid duplication.
- Preserved original item display names during inventory rollback. No scrap yields, prices, capacity, or gameplay balance were changed.
- Static source inspection only. No Studio, Play, multiplayer, or saved-place tests were run.


## Turret ammunition state validation — 2026-11-27

- Hardened turret loading to require an existing finite, non-negative whole-number AmmoBoxes attribute before consuming team ammunition.
- The resulting ammunition count is checked for finite whole-number overflow before the 200-box resource charge is committed. Malformed turret state now fails closed instead of being silently treated as zero.
- The existing 200 AmmoBoxes-per-load rule, turret firing behavior, and balance are unchanged.
- Static source inspection only. No Studio, Play, multiplayer, or saved-place tests were run.


## Revive remote target validation — 2026-11-27

- Added strict positive whole-number UserId validation before resolving a revive target from the client-supplied argument. Invalid, fractional, non-finite, zero, and negative target IDs now fail before the consumable is spent or passed to player lookup.
- Reuses the validated ID in the revive operation and verifies both source and target HumanoidRootParts are BaseParts before proximity/position operations.
- Bounded consumable item IDs to 64 characters in the use remote. Existing revive distance, health, inventory, cooldown, and healing/buff values are unchanged.
- Static source inspection only. No Studio, Play, multiplayer, or saved-place tests were run.


## Security audit tracking — 2026-11-27

- Added `SECURITY_AUDIT.md` to keep static review findings, completed hardening, and release blockers in one place.
- The audit explicitly distinguishes source-reviewed, Studio-generated, saved-place-integrated, and runtime-verified states. It records the unapproved draft balance configs, missing wave/boss/production settings, unconfigured PlaceIds, pending Studio assets, and deferred runtime checks as blockers.
- The audit is partial and does not certify the complete remote surface or runtime security.


## Rejoin membership and lookup hardening — 2026-11-27

- Added strict validation for stored session UserIds and ActiveUserIds arrays: 1–4 unique positive whole-number IDs, contiguous array keys, and active IDs restricted to registered party members.
- Applied the checks before accepting a rejoin, marking a player joined, or updating player presence on leave. Malformed MemoryStore membership data now fails closed rather than being trusted or carried forward.
- Guarded closed-session player-map cleanup against malformed UserIds, validated both rejoin remotes' caller state, and added a two-second per-player throttle to FindRejoinMatch to reduce repeated MemoryStore reads. Existing rejoin eligibility, five-minute empty-server window, heartbeat cadence, and teleport destination rules are unchanged.
- Static source inspection only. No MemoryStore, Teleport, Studio, Play, multiplayer, or saved-place tests were run.


## Rejoin validation follow-up — 2026-11-27

- Added an explicit type guard for the optional allowed-user list in the session-array validator and retained fail-closed checks for non-table ActiveUserIds values during both join and leave updates.
- This prevents malformed MemoryStore records from causing a table lookup exception or being silently normalized into an empty active-user list.
- Static source inspection only; live MemoryStore/Teleport tests remain deferred.


## Daily Spin status remote throttling — 2026-11-27

- Added a short per-player cache and request throttle to GetDailySpinStatus so repeated client calls cannot trigger unbounded MemoryStore reads.
- Successful reward grants invalidate the cached status, and player-removal cleanup clears throttle/cache state. Spin settlement and the 24-hour cooldown remain MemoryStore-authoritative.
- The feature remains paused because no non-currency reward has been approved. Static source inspection only; no MemoryStore or runtime tests were run.


## Weapon roster and shop consistency — 2026-11-27

- Reconciled the weapon catalog to 20 source entries: the exact 16 master-prompt names plus the four later owner-approved fantasy additions (Lollipop Hammer, Cocoa Scepter, Gumdrop Bow, Marshmallow Blaster). Removed only four undocumented extra entries (CocoaBurstLauncher, FrostWand, CandyBow, SyrupSprayer); no approved IDs or draft values were changed.
- ShopService omits catalog entries without valid matching roster combat stats, preventing phantom weapons from appearing in the shop.
- Prices and combat values remain explicitly draft and are not release-approved. Studio tool generation and saved-place asset verification remain outstanding.
- Static source/config review only. No Studio, Play, combat, or saved-place tests were run.


## Unapproved loot and salvage defaults disabled; approved customer pacing preserved — 2026-11-27

- Removed unapproved default home/chest/ammo-crate reward tables and their invented weighted chances/amounts. Loot prompts remain absent until an approved non-empty table is configured.
- Emptied SalvageConfig.Items rather than using unapproved wood/metal yields. SalvageService attaches prompts only to props whose ScrapId exists in the approved config; Scrapper remains available for resources earned through future approved sources.
- Preserved the explicitly approved customer pacing of one spawn attempt every 22 seconds and up to 3 active shoppers. Customer spawning still cannot complete until chocolate sale prices/stock and the customer rig are integrated.
- No user-approved item names, carry capacities, stack limits, six-slot sack, or 15-capacity Vacuum Bag rules were changed.
- Static source/config review only. No Studio, Play, economy, NPC pathfinding, or saved-place tests were run.


## Readiness validator count correction — 2026-11-27

- Corrected the read-only readiness validator's roster condition and combat-attribute summary to use the reconciled 20-weapon source roster (16 master-prompt entries plus four approved fantasy additions).
- Customer pacing remains the approved 22-second / 3-active setting; loot and salvage reward values remain disabled until approved.
- Static source/config inspection only; Studio validator execution remains deferred.


## Carry and Vacuum Bag remote throttling — 2026-11-27

- Hardened VacuumBagService's active-match helper and finite slot-index validation; teammate positions are validated before release-distance checks.
- Added per-player attempt throttles to Vacuum Bag capture/release so failed target searches and blocked release-point checks cannot be spammed into repeated world scans/raycast/overlap work. Successful-action cooldowns remain authoritative and the first action is not delayed by server uptime.
- Added a per-player dropped-pickup creation throttle, bounded inventory removal IDs, and cleanup on match end/player removal. LobbyHubService now validates the profile remote caller and bounds prompt panel identifiers.
- Existing six-slot inventory, 12-item stacks, six-slot Starter Sack, 15-capacity Vacuum Bag, capture range, and release behavior were not rebalanced.
- Static source inspection only. No Studio, Play, exploit simulation, multiplayer, or saved-place tests were run.


## Matchmaking remote request throttling — 2026-11-27

- Added connected-player validation and per-player/per-action throttles to difficulty selection, queue Start/Cancel control, and LeaveQueue. Queue control actions are bounded to short string values before processing.
- Existing host-only checks, full-party/difficulty requirements, countdown tokens, queue capacities, and teleport configuration gates remain unchanged.
- Throttle state is cleared on PlayerRemoving. Static source inspection only; no queue, teleport, Studio, Play, or multiplayer tests were run.


## Production and defense position validation — 2026-11-27

- ChocolateProductionService now validates the active match snapshot and participant array before production actions, bounds mixer/customer chocolate IDs, and rejects malformed customer sale identifiers before stock/payout lookup.
- DefenseService proximity checks now require a living participant with a valid BasePart root and finite coordinates/distance before craft/place/move/repair/reload range checks.
- No sale prices, crafting yields/costs, defense costs, or combat balance values were changed.
- Static source inspection only; no Studio, Play, production, defense, or multiplayer tests were run.


## Profile persistence allowlist aligned with approved progression — 2026-11-27

- Static review found `PlayerDataService` already normalizes and saves `BestDaysSurvived`, and the owner-approved progression rules require the best lifetime completed days survived to persist. `GameConfig.ApprovedPersistence` incorrectly listed only Choco Coins and purchased characters.
- Added `BestDaysSurvived` to the approved persistence allowlist and extended the read-only Studio readiness validator to require all three approved profile fields. Also added the already-required `PlayerStatsService` to the validator's server-service presence checks.
- No existing profile data, currency rules, or balance values were changed. Static source review only; no DataStore, Studio, Play, or saved-place tests were run.


## Draft economy and combat values now fail closed — 2026-11-27

- Review found several configs explicitly labelled DRAFT but their services would still execute the values if templates and match PlaceIds were later added. This affected weapon/healing shop prices, weapon damage/range/fire rate, consumable effects, and defense crafting/repair/turret balance.
- Added explicit `BalanceApproved = false` gates to ShopCatalog, WeaponRosterConfig, ConsumableConfig, and DefenseConfig. Shop purchases/catalog exposure, consumable grants/uses, defense crafting/placement/movement/repair/turret loading, and turret firing now remain disabled until the corresponding config is deliberately approved. Existing draft values are preserved for review and are not silently deleted or rebalanced.
- Extended the read-only readiness validator to report each missing owner approval as a release blocker and to load/check ConsumableConfig.
- This is a fail-closed source safeguard, not a claim that the economy or combat is balanced. Static source review only; no Studio, Play, combat, or saved-place tests were run.


## Readiness validator source-coverage follow-up — 2026-11-27

- Expanded the read-only Studio validator's server-service presence list to include all initialized runtime services from Bootstrap, including PlayerOverheadService, SpikeService, and CitizenService.
- Expanded client source checks to cover every current `src/client` Luau script (30 scripts), including Hub GUI, character/daily-spin panels, customer/citizen presentation, boss health, weapon input, and defense feedback/HUD modules. This reduces the chance that an unreferenced client script is silently omitted from the saved place.
- Static source/tree comparison only. The validator has not been executed in Studio and does not prove runtime behavior.


## Concurrent leaderboard update preservation — 2026-11-27

- Static review found `LeaderboardService.Record` rejected a second same-player/same-stat update while the first DataStore `UpdateAsync` was yielding. Concurrent zombie kills could therefore be omitted from the lifetime kill total.
- Added a per-player/stat pending accumulator: total counters are summed and best-score updates keep the maximum, then the queued aggregate is written after the in-flight update. This uses the existing atomic `UpdateAsync` path and preserves the best-vs-total semantics.
- A DataStore failure still reports storage unavailable; this change does not claim durable offline buffering or runtime-tested persistence. Static source review only; no DataStore/Studio/Play tests were run.


## NPC customer lifecycle cleanup — 2026-11-27

- Wrapped each spawned customer clone's movement/purchase lifecycle in a protected block and registered the clone before model setup. Whether setup, pathfinding, presentation, or purchase handling succeeds or errors, the clone is destroyed and removed from `activeCustomers` before the spawn task finishes.
- This prevents an unexpected runtime error from leaving an orphaned customer in the town or stale active-customer bookkeeping that can interfere with the configured concurrency cap.
- Customer pacing, purchase flow, stock prices, and rewards are unchanged. Static source inspection only; no NPC pathfinding, Studio, Play, or saved-place tests were run.


## Town Heart zero-health match-start guard — 2026-11-27

- Fixed an edge case where a Town Heart already at zero health when the match starts had `defeatHandled` initialized true, preventing the normal damage path from ending the match. The service now resets the guard at match start and immediately triggers the defeat result if the loaded Heart health is zero; it also checks the already-active-match case after initialization.
- The 100 starting HP / 1,000 maximum HP rule and unapproved upgrade cost/amount remain unchanged. Static source inspection only; no Studio, Play, or saved-place test was run.


## Town Heart folder-root integration fix — 2026-11-27

- Cross-checked `TownHeartService` against the Phase 1 map generator: `Town Heart` is created as a Folder containing the actual sculpted BasePart, not as a Model or a BasePart itself. The service previously treated a Folder as the root and disabled itself, so the Heart could not display health, accept damage, or end the match in the generated map.
- Changed the service to resolve a BasePart recursively from the Town Heart container (while still accepting a BasePart container directly). Extended the Studio readiness validator to explicitly block if no BasePart exists.
- This was a source-to-map structural bug found by comparing the current map generator and runtime service. Static source review only; no Studio scene or Play test was run.


## Spike defense balance gate — 2026-11-27

- Follow-up review found `TurretService` respected `DefenseConfig.BalanceApproved`, but `SpikeService` could still apply draft damage/range/fire-rate attributes to any pre-existing Spikes model in the active defense folder. Added the same fail-closed approval gate to the spike damage loop.
- No spike values, defense recipes, or gameplay behavior are approved or changed; the service remains inert until the defense balance flag is deliberately enabled.
- Static source review only; no Studio, Play, combat, or saved-place test was run.


## Weapon combat approval gate — 2026-11-27

- Extended the unapproved weapon-balance fail-closed rule into the server-authoritative `CombatService` fire handler. Previously, ShopService blocked draft weapon purchases, but any Tool already present with combat attributes could still reach the damage handler. Weapon fire now requires `WeaponRosterConfig.BalanceApproved == true` before processing a shot.
- No weapon stats, templates, cadence, raycasts, or damage values were changed. Static source review only; no Studio, Play, combat, or saved-place tests were run.


## Character shop remote hardening — 2026-11-27

- Added per-player throttles for character catalog reads, purchases, and selection changes. This reduces repeated server-side catalog work and rapid character rig swaps from a spammed RemoteFunction.
- Character shop remote binding now replaces a same-name object of the wrong Roblox remote class instead of attempting to assign `OnServerInvoke` to an incompatible instance.
- Purchase rules, approved character list, profile currency, prices, and rig assets are unchanged. Static source inspection only; no Studio, remote stress, DataStore, or Play tests were run.


## Remote instance class validation across gameplay services — 2026-11-27

- Hardened RemoteFunction/RemoteEvent setup in ShopService, ChocolateProductionService, ConsumableService, MatchResultService, CombatService, SalvageService, and VacuumBagService. If an old same-name object has the wrong class, the service now replaces it with the expected remote type before binding callbacks.
- This prevents startup errors or a broken remote surface when the saved place contains stale/mismatched remotes from an earlier script version. Existing remote names, callback contracts, gameplay rules, and balance are unchanged.
- Static source review only; no Studio initialization, client/server remote, Play, or saved-place tests were run.


## Lobby/profile and remaining service remote-class checks — 2026-11-27

- Extended remote class validation to DailySpinService, LeaderboardService, CarryInventoryService, and DefenseService. Their RemoteFunctions and RemoteEvents are now recreated when an old same-name object has the wrong class, matching the earlier service hardening pass.
- This makes remote binding consistent across the major gameplay/lobby services and avoids runtime property errors from stale instances in the saved place. Remote names and payloads are unchanged.
- Static source inspection only; no Studio startup, client/server remote, Play, or saved-place tests were run.


## Finite-number checks in readiness and spike systems — 2026-11-27

- Corrected the readiness validator's positive-number helper so NaN and infinity cannot be reported as valid positive health, range, speed, or balance values. Combat-attribute checks now use the same finite-number rule.
- Added finite-positive validation for spike damage, radius, and derived hit interval before the runtime spike loop can apply damage. This complements the defense-balance approval gate and prevents malformed attributes from being treated as valid active values.
- No approved balance values were added or changed. Static source review only; no Studio, Play, combat, or saved-place tests were run.


## Creature rig root validation — 2026-11-27

- Hardened ZombieService target selection, AI setup, spawning, and Vacuum Bag capture checks to require actual BasePart roots rather than trusting any same-name child. Malformed character/creature templates now fail closed instead of causing position/network-owner errors in the AI loop.
- Updated the Studio readiness validator's rig check to require a Humanoid and a real BasePart root (PrimaryPart or HumanoidRootPart), matching the runtime requirement.
- No zombie/boss stats, spawn counts, drops, or balance were added. Static source inspection only; no Studio, pathfinding, AI, Play, or saved-place tests were run.


## Balance catalog validation in Studio readiness audit — 2026-11-27

- Expanded the read-only readiness validator to verify unique weapon roster IDs and finite positive combat stats, exact weapon catalog-to-roster coverage, positive whole-number shop prices, healing-item-to-consumable mappings, and complete defense recipe cost/repair/health/turret definitions.
- The validator also checks the approved 200 AmmoBoxes-per-turret-load rule. Balance approval flags remain independent blockers; structurally valid draft values do not become approved automatically.
- Hardened malformed-config handling in the validator so missing/non-table sub-configs are reported as blockers rather than causing avoidable indexing/iteration errors. Static source review only; the Studio validator has not been executed.


## Match-end profile-load settlement guard — 2026-11-27

- Cross-service review found that a very fast match end could occur before the match server's asynchronous PlayerDataService profile load finished. MatchResultService previously checked once and could skip the approved permanent day-survival award even while the existing profile retry loop was still running.
- MatchResultService now waits for the profile load to complete or fail (bounded to 45 seconds) before settling the day reward and sending the result panel. If the player disconnects, it does not attempt to send the panel. If profile loading fails, it logs that the permanent reward could not be settled rather than pretending it was saved.
- The award formula remains exactly one permanent Choco Coin per full completed day survived. Static source inspection only; no DataStore, teleport, Studio, Play, or multiplayer test was run.


## Loot prompt host and weapon-reward approval guard — 2026-11-27

- Hardened LootService host selection so a nested object named `Foundation` is used only when it is a BasePart; otherwise it falls back to a valid BasePart primary/root. Loot prompts are no longer attached to arbitrary folders/models that cannot provide a usable prompt host.
- Loot weapon grants now also require `WeaponRosterConfig.BalanceApproved == true`, matching ShopService and CombatService. Added RemoteEvent class validation for LootResult to prevent stale wrong-class remotes from breaking service startup.
- Loot tables remain empty and disabled pending owner-approved rewards. Static source review only; no Studio prompt, loot, Play, or saved-place test was run.


## Same-reserved-server rejoin inventory restoration — 2026-11-27

- Added `MatchStateService.PlayerJoined`, fired once after each valid participant is registered (including a returning player). Carry inventory, Vacuum Bag, consumable inventory, and shop weapon restoration now use this event instead of relying only on the first-player MatchStarted event.
- Carry inventory, six-slot Sack contents, Vacuum Bag captured-creature slots/cooldowns, and consumable counts are now retained by UserId while the original reserved server's five-minute rejoin window is open. Player-instance listeners/throttles are still cleaned up; match-end handlers clear retained temporary state.
- MatchState now tracks match-only purchased weapon IDs. Shop purchases register the weapon after successful delivery, and the same-server rejoin path recreates owned match weapons in the returning player's Backpack. Match-end cleanup removes match weapon Tools. The temporary inventory state is not persisted across a server restart; full snapshot restoration after server loss remains unsupported.
- Existing capacity, stack, weapon stats/prices, reward rules, and balance approvals are unchanged. Static source inspection only; no MemoryStore, teleport, inventory, weapon, Studio, Play, or multiplayer tests were run.


## Match weapon restoration after respawn — 2026-11-27

- Extended the match weapon restoration binding to listen for CharacterAdded as well as PlayerJoined. A purchased match weapon recorded in MatchState is recreated in the Backpack after a returning player rejoins or respawns, while duplicate Tools are avoided.
- Player-instance CharacterAdded bindings are removed on PlayerRemoving. Match-end cleanup still removes match-only weapons; the approval gate and draft weapon values are unchanged.
- Static source inspection only; no respawn, rejoin, weapon, Studio, Play, or multiplayer test was run.


## Day/night bootstrap race guard — 2026-11-27

- DayNightService now checks the current MatchState immediately after connecting MatchStarted/MatchEnded listeners and starts the survival loop if the match is already active. This covers a fast teleport-data/MemoryStore join completing while Bootstrap is still wiring services, which could otherwise miss the one-time MatchStarted event and leave a match without its day/night clock.
- The five-minute day/night durations, Blood Moon/boss cadence, survival-day accounting, and Day 333 ending are unchanged. Static source review only; no teleport, timing, Studio, or Play test was run.


## NPC phase initialization consistency — 2026-11-27

- CitizenService and NPCShopperService now initialize from the current `Lighting.ChocoPhase` attribute instead of assuming Day. If Bootstrap wires either service while a match is already in Night, residents remain sheltered and customer spawning stays paused until the next Day event.
- Day/night durations, resident movement, customer pacing, and sale rules are unchanged. Static source inspection only; no Studio, NPC, timing, or Play test was run.


## Rejoin remote class validation — 2026-11-27

- Added the same stale-remote class guard to RejoinService's `FindRejoinMatch` and `RejoinMatch` RemoteFunctions. If a saved place contains a same-name RemoteEvent or other incompatible instance, it is replaced before server callbacks are assigned.
- Rejoin eligibility, MemoryStore session validation, cooldowns, reserved-server access handling, and the five-minute rejoin window are unchanged. Static source inspection only; no MemoryStore, Teleport, Studio, or Play test was run.


## Stale map-instance type guards — 2026-11-27

- Added class checks before reusing the Town Heart upgrade ProximityPrompt, salvage/scrapper prompts, and physical leaderboard SurfaceGui/TextLabel instances. Same-name stale objects of incompatible classes are replaced rather than causing property/connection errors during service initialization.
- Prompt behavior, health rules, salvage config, and leaderboard data are unchanged. Static source inspection only; no Studio initialization or visual test was run.


## Lobby queue touch-throttle cleanup — 2026-11-27

- MatchmakingService now clears each queue pad's per-player touch cooldown entry when that player leaves the lobby server. This avoids retaining departed Player references in the four long-lived pad cooldown tables.
- Queue join behavior, countdown, capacity, host controls, and teleport rules are unchanged. Static source inspection only; no queue or multiplayer test was run.


## Saved-place source-version contract check — 2026-11-27

- Extended ValidateChocoChaosReadiness to require the current MatchStateService rejoin API: PlayerJoined signal, AddPlayerWeapon, and GetPlayerWeapons. This catches a saved place that contains the expected service name but still has the older pre-rejoin source snapshot.
- The validator uses pcall(require) in Edit mode and reports a blocker if the module is missing, outdated, or cannot load. It is still a read-only structural/source-contract check, not a Play test or proof that teleport/inventory restoration works at runtime.


## Remaining draft config approval gates — 2026-11-27

- Added explicit false approval flags and runtime gates for zombie wave schedules, boss schedules, loot tables, salvage yields, chocolate production/sale prices, character shop prices, Town Heart upgrade increment/cost, and Daily Spin rewards.
- ZombieService/BossService will not spawn draft waves/bosses; LootService/SalvageService will not create or process draft rewards; ChocolateProductionService and NPCShopperService will not process production or sales; CharacterShop purchases and Town Heart upgrades remain disabled; Daily Spin status/spin remain disabled.
- The readiness validator now reports each approval as its own blocker. Existing draft values, empty reward tables, approved customer pacing, and the approved 200 AmmoBoxes turret reload rule are preserved. No new rewards, prices, recipes, schedules, or upgrade values were invented.
- Static source review only; no Studio, AI, loot, production, NPC, Daily Spin, DataStore, or Play tests were run.


## Match Cash terminology and profile UI consistency — 2026-11-27

- Renamed the chocolate sale-price config/state field from SaleCoins to SaleMatchCash so its temporary wallet purpose is explicit. Updated ChocolateProductionService, the production client, and the Studio validator to use the new field.
- Production sale prices now display MATCH CASH instead of CHOCO COINS, and the Town Heart upgrade prompt names Match Cash because upgrades spend the temporary match wallet. The lobby profile summary now lists Best Days Survived alongside persistent Choco Coins and purchased characters.
- No payout percentages, prices, or persistent reward rules changed. Static source review only; no UI, NPC sale, Studio, or Play test was run.


## Defense repair wallet terminology — 2026-11-27

- Renamed the draft defense recipe field from RepairCoins to RepairMatchCash in DefenseConfig, DefenseService, and the Studio readiness validator. Defense repair costs are paid from temporary Match Shop Cash, not persistent Choco Coins.
- Draft repair amounts remain disabled behind DefenseConfig.BalanceApproved; no balance values changed.


## Daily Spin implementation-readiness gate — 2026-11-27

- Added a separate DailySpinConfig.GrantImplementationReady flag, currently false. Daily Spin now requires both owner balance approval and a completed reward-grant implementation before status can become ready or a spin can consume cooldown.
- This reflects the current source truth: grantReward remains a fail-closed stub and no supported non-currency wheel reward has been implemented/approved. The readiness validator reports this separately rather than treating a populated reward table alone as proof of readiness.
- No reward type, amount, cooldown, or currency source was invented. Static source inspection only; no wheel, DataStore, Studio, or Play test was run.


## Return-to-lobby waits for settled result — follow-up

- Tightened MatchResultService so ReturnToLobby checks only the separate settledPlayers marker, which is set after the reward calculation and result payload are prepared. It no longer relies on the earlier MatchEnded Player attribute, avoiding an event-order race where the result could be ready before that attribute is set.
- The settled marker is cleared on PlayerRemoving and on the next MatchStarted. This also prevents a client from invoking ReturnToLobby before the delayed profile/reward settlement completes.


## Loot readiness coverage expanded — 2026-11-27

- The Studio readiness validator now checks all three loot categories (home, chest, ammo crate) and each default fallback entry table, not just home loot. A partially populated loot config can no longer look ready while chest/ammo-crate rewards are still missing.
- Current loot tables/defaults remain intentionally empty and blocked pending owner-approved reward types, amounts, and weights. Static source inspection only; the validator has not been executed in Studio.


## Readiness audit maintenance — 2026-11-27

- The current matchmaking controls are GUI-only: Start, Cancel, Leave, party status, and countdown are rendered in the player's screen GUI. Do not make physical queue status signs or Leave Queue ProximityPrompts a readiness requirement.
- When updating `studio/ValidateChocoChaosReadiness.luau`, validate the four pad modes/capacities, touch-enabled floor/join plate, a correctly typed `JoinQueuePrompt`, queue boundary walls, pad visuals, and the mapped queue client script. The physical sign is intentionally not part of the current contract.
- Keep this validator read-only. It is an Edit-mode structural/configuration audit, not proof of live queue, teleport, or multiplayer behavior.


## Latest source audit — 2026-11-27

- Fixed `NPCShopperService.firstStockedItem()` to read `ChocolateRecipeConfig.SaleMatchCash`, matching the current config and `ChocolateProductionService.TryCustomerPurchase()`. The stale `SaleCoins` lookup prevented stocked chocolates from being selected for customer purchases even after production balance was approved and configured.
- The sale table remains empty and `BalanceApproved` remains false pending owner-approved recipe/yield/price values. This fixes the field-contract mismatch only; it does not enable sales or invent economy values.


## Daily Spin currency-rule hardening — 2026-11-27

- Updated `DailySpinService.chooseReward()` so reward eligibility requires a non-empty, owner-defined reward type other than `Coins`, plus a valid ID and positive finite weight. This aligns the selector with the approved rule that Daily Spin must never grant permanent Choco Coins.
- `grantReward()` remains deliberately fail-closed, and `DailySpinConfig.BalanceApproved` / `GrantImplementationReady` must remain false until a concrete non-currency reward type and server-side grant implementation are owner-approved. No reward types, quantities, or values were invented.
- This is a safety/contract correction, not completion of Daily Spin. Static source review only; no runtime tests were run.


## Dropped-item pickup distance validation — 2026-11-27

- Hardened `CarryInventoryService.DropItem()`: a dropped-item ProximityPrompt now independently verifies that the collector is an active, living match participant with a valid HumanoidRootPart within 12 studs of the server-created pickup.
- This does not trust `ProximityPrompt.Triggered` as proof of proximity, preventing remote prompt invocation from collecting dropped inventory across the map. The existing pickup ownership/claim guard, item contents, and pickup lifetime are unchanged.
- Static source inspection only; no Studio, exploit simulation, or Play/multiplayer test was run.


## Lobby queue prompt proximity validation — 2026-11-27

- Hardened the matchmaking pad's `JoinQueuePrompt.Triggered` handler with a server-side living-character and distance check against the actual join plate before calling the queue join routine.
- This prevents a client from invoking a ProximityPrompt remotely to join a queue from elsewhere in the lobby. The touch-to-join path, queue capacity, host/difficulty rules, 20-second countdown, and teleport flow are unchanged.
- Static source inspection only; no Studio, exploit simulation, queue, or multiplayer test was run.


## Player profile load serialization — 2026-11-27

- Added a per-Player loading guard around `PlayerDataService` profile acquisition. The startup `GetPlayers()` sweep and `PlayerAdded` event can both observe the same joining player; concurrent DataStore session-lock acquisitions could otherwise race to attach/overwrite the in-memory profile.
- Profile loading is now serialized per Player and skips duplicate loads once a profile is attached. The existing DataStore session-lock policy, retry schedule, persistent schema, and save behavior are unchanged.
- Static source review only; no DataStore, Studio, shutdown, or multiplayer test was run.


## Matchmaking countdown guard — 2026-11-27

- The server ignores repeated `Start` actions once a queue countdown is active, so remote spam cannot keep resetting the timer.
- The server rejects difficulty changes during an active countdown; the queue GUI also disables difficulty buttons until the host cancels.
- Treat server checks as authoritative. This is source-reviewed only and still requires owner-authorized Studio/multiplayer testing.


## Character purchase transaction guard — 2026-11-27

- `CharacterShopService.Purchase` serializes purchase requests per player, preventing overlapping remote calls from charging twice for one character. It releases the lock after success, expected rejection, or unexpected error, and clears it on PlayerRemoving.
- `PlayerDataService.RecordPurchasedCharacter` remains idempotent. Keep character prices gated by owner approval and do not infer purchase readiness from source code alone.


## Citizen night shelter correction — 2026-11-27

- In `CitizenService`, residents dynamically inserted into the home folder during Night must call `hideAtNight(state, phaseToken)`. The function intentionally rejects missing/stale tokens; omitting the token left newly inserted residents visible. The insertion path now passes the current token. Runtime movement/visibility is still unverified.


## Teammate revive concurrency guard — 2026-11-27

- `ConsumableService` now serializes revives by target UserId. Per-source-player use locks alone did not prevent two different teammates from simultaneously attempting to load the same eliminated player's character.
- The target lock is released after the protected revive operation, including unexpected errors. Keep revival costs/effects fail-closed until owner approval and verify the behavior in authorized multiplayer tests.


## Profile-load error terminal state — 2026-11-27

- `PlayerDataService.load` now sets `ProfileLoadFailed=true` if the protected profile acquisition unexpectedly throws while the player remains connected. This allows `MatchResultService` to stop waiting immediately instead of waiting through its 45-second profile polling deadline.
- Do not treat this as a substitute for DataStore reliability tests; static review only.

## Loot weapon rejoin ownership consistency — 2026-11-27

- Found that a weapon granted from a loot reward was placed in the Backpack but was not registered in `MatchStateService`. The same-server rejoin/respawn restoration path therefore restored shop-purchased weapons but silently omitted loot-granted weapons.
- Loot weapon grants now reject duplicate match ownership, register the weapon ID before delivery, and roll back that registration if Backpack delivery fails. This aligns loot rewards with the existing match-only weapon restoration contract.
- Loot balance approval and empty reward tables remain unchanged. Static source inspection only; no loot, inventory, respawn, rejoin, Studio, or multiplayer test was run.

## Match weapon restoration decoupled from shop pricing approval — 2026-11-27

- Follow-up review found the restoration service still required `ShopCatalog.BalanceApproved` and a shop catalog entry to recreate a match-owned weapon. That incorrectly coupled rejoin/respawn recovery to shop prices, even for a weapon granted by an independently approved loot table.
- `ShopService` now recreates owned weapons from the approved weapon roster and uses the optional shop template mapping when present, otherwise the stable roster ID. The shop catalog price approval no longer blocks restoration of an already-owned match weapon.
- Weapon combat approval remains required; shop purchases still require shop price approval, and loot rewards still require loot approval. No balance values or reward gates were opened. Static source inspection only; no weapon, loot, respawn, rejoin, Studio, or multiplayer test was run.
- Match-end cleanup uses the same template fallback, so a loot weapon restored without a shop-catalog mapping is still removed when the temporary match ends.

## Reserved-match heartbeat transient failure recovery — 2026-11-27

- Fixed `RejoinService` heartbeat handling so a temporary MemoryStore failure no longer permanently stops the reserved-server heartbeat task. The old path exited on the first failed update; after the 60-second freshness window, a healthy live match could then be reported unavailable for rejoin.
- Heartbeats now log and retry transient update errors on the existing interval. The task still exits when an update succeeds but the session is closed, missing, or owned by a different server. The five-minute empty-server rule and session TTL are unchanged.
- Static source inspection only; no MemoryStore throttling simulation, teleport, Studio, Play, or multiplayer test was run.

## Reserved-match join registration transient failure recovery — 2026-11-27

- Hardened `RejoinService.MarkPlayerJoined` with up to three attempts when MemoryStore `UpdateAsync` throws, using short bounded backoff. A single transient store error no longer immediately rejects an otherwise valid player teleport into the reserved match server.
- A successful update that returns no session, has invalid membership, is closed, or belongs to another server remains an immediate rejection; only request errors are retried. Registration remains idempotent when a prior update may have committed despite a failed response.
- Static source inspection only; no MemoryStore fault injection, teleport, Studio, Play, or multiplayer test was run.

## Loot-location ID contract alignment — 2026-11-27

- Found a validation mismatch: `LootService.Search` accepts location IDs up to 128 characters, but `MatchStateService.MarkLootedLocation` reused the generic 64-character ID validator. Lootable models with IDs 65–128 characters could pass the service check but fail to be marked searched.
- Updated the match-state loot marker to enforce the same 1–128 character contract. Other IDs retain their existing 64-character limit. Loot rewards remain disabled pending approval. Static source inspection only; no loot, Studio, Play, or multiplayer test was run.

## Town Heart upgrade living-player validation — 2026-11-27

- Hardened `TownHeartService.Upgrade` to require a living Humanoid before checking proximity or spending Match Cash. The previous handler checked active match participation and distance but did not reject an eliminated player's character, unlike the existing crafting, shop, loot, and defense interactions.
- Upgrade amounts and costs remain closed behind the owner approval flag. Static source inspection only; no ProximityPrompt exploit, Studio, Play, or multiplayer test was run.

## Match return teleport failure feedback — 2026-11-27

- Added an explicit pending-return record and `TeleportInitFailed` handler to `MatchResultService`. A synchronous TeleportAsync error now clears its retry throttle; an asynchronous failure clears the pending state and notifies the affected player through `ReturnToLobbyFailed`.
- Updated the match-result UI to listen for that failure event and restore its Retry Return button. A sequence guard prevents an earlier asynchronous failure notification from being overwritten by the in-flight RemoteFunction response.
- Successful teleports, lobby PlaceId gates, and match reward settlement are unchanged. Static source inspection only; no teleport, Studio, Play, or multiplayer test was run.

## Same-server rejoin versus stale disconnect ordering — 2026-11-27

- Hardened the reserved-server presence cleanup against a rapid disconnect/rejoin race. `MatchStateService` now passes the departing Player instance into `RejoinService.MarkPlayerLeft`; the MemoryStore update skips the stale departure if a different Player instance with the same UserId is already connected, and confirms the update still belongs to this reserved server.
- This prevents an older asynchronous PlayerRemoving update from marking a newly rejoined player absent or restarting the five-minute empty-server window. Membership and match identity checks remain enforced. Static source inspection only; no rapid reconnect, MemoryStore, teleport, Studio, Play, or multiplayer test was run.

## Character shop lobby-only enforcement — 2026-11-27

- Enforced the character shop contract in `CharacterShopService`: purchases and character selection now reject active match participants and resolve the shop exclusively from the Lobby folder. The former lookup could fall back to a similarly named Town object and did not independently reject match membership.
- Character prices, ownership rules, selected-character data, and rig application behavior are unchanged. Static source inspection only; no character purchase, selection, respawn, Studio, Play, or multiplayer test was run.

## Daily Spin lobby-only enforcement — 2026-11-27

- Added an authoritative active-match participant check to `DailySpinService.Spin`. Proximity to the physical Daily Spin Pavilion alone is no longer sufficient for a player still registered in a match to attempt a lobby reward action.
- Cooldown, reward selection, grant implementation, and balance approval gates are unchanged; Daily Spin remains disabled pending owner-approved non-currency rewards and a completed grant implementation. Static source inspection only; no MemoryStore, exploit, Studio, Play, or multiplayer test was run.

## Match-only respawn window scope — 2026-11-27

- Changed `ConsumableService` so the 20-second respawn delay used to allow teammate revives is enabled when a match starts and restored to the server's original `Players.RespawnTime` when the match ends. A lobby-only server no longer inherits the match revival delay.
- Existing revive eligibility, item use, and match cleanup behavior are unchanged. Static source inspection only; no respawn, revive, Studio, Play, or multiplayer test was run.

## Local rejoin shutdown signal — 2026-11-27

- Added a local closed-session flag to `RejoinService`. `CloseSession` now stops the reserved-server heartbeat loop immediately and blocks further local joins for that match ID, even if the MemoryStore close operation is temporarily failing.
- New reserved sessions clear the local marker before registration. The existing remote `Closed` state, heartbeat freshness rule, membership checks, and five-minute empty-server policy remain unchanged. Static source inspection only; no MemoryStore outage, teleport, Studio, Play, or multiplayer test was run.
- Join registration also checks the local close signal inside its atomic MemoryStore callback and again before accepting the result, preventing a late in-flight join from being accepted after local match shutdown begins.

## Match-shop purchase serialization and rollback guards — 2026-11-27

- Added a per-player transaction lock around both match-shop purchase handlers. Overlapping healing/weapon RemoteFunction requests are rejected while one purchase is being processed, and the lock is cleared on normal completion, unexpected exceptions, and PlayerRemoving.
- Healing grants and weapon ownership registration now run under protected calls. A failed grant/registration triggers the existing Match Cash refund path; weapon delivery failure also destroys the unregistered Tool. Weapon purchases additionally reject an already-registered match weapon even if its Tool is temporarily missing.
- No shop prices, weapon stats, item effects, or balance approvals were changed. Static source inspection only; no live purchase, rollback, Studio, Play, or multiplayer test was run.

## Match-end survival-stat backfill — 2026-11-27

- Updated match-result settlement to call `PlayerDataService.RecordDaysSurvived` with the final completed-day count after the profile has loaded and before permanent Choco Coin settlement. This recovers the lifetime best-day profile/leaderboard value when earlier day-end callbacks ran before the profile finished loading.
- The call is protected so a leaderboard storage failure does not block the existing match coin settlement. Reward amount remains exactly one permanent Choco Coin per full completed day survived. Static source inspection only; no DataStore, settlement, Studio, Play, or multiplayer test was run.

## Reserved match teleport metadata validation — 2026-11-27

- Hardened `RejoinService.MarkPlayerJoined` to require the incoming teleport payload's difficulty and mode to match the original reserved-session record, and to require the stored PlaceId to equal the actual server PlaceId. `MatchStateService` now passes those payload fields into the validator.
- User membership, session closure, server ownership, and local shutdown guards remain required. This prevents a valid session member from registering the same reserved session with mismatched match settings. Static source inspection only; no teleport, PlaceId, Studio, Play, or multiplayer test was run.

## Match and Lobby PlaceId launch gate — 2026-11-27

- Matchmaking now requires both `MatchPlaceId` and `LobbyPlaceId` to be finite positive integers before reserving a match server. Previously it checked only MatchPlaceId, which could deploy a party into a match with no configured return destination.
- Match-result payloads and the return handler now use the same positive-integer LobbyPlaceId validation, so malformed numeric values cannot enable a broken return button or reach TeleportAsync. Current configured values remain zero; matchmaking therefore correctly stays disabled. Static source inspection only; no PlaceId setup, teleport, Studio, Play, or multiplayer test was run.

## Readiness report queue-control wording — 2026-11-27

- Corrected the read-only readiness validator's success detail for the four queue pads. It now describes screen-GUI Start/Cancel/Leave controls instead of the obsolete phrase “leave prompts”, matching the current GUI-only queue design and the validator's own physical-prompt exclusion check.
- This is a reporting/documentation consistency fix only; it does not change queue behavior or count as a Studio validation run.

## Zombie AI unexpected-error cleanup — 2026-11-27

- Wrapped each spawned zombie AI task in a protected call. If pathfinding or movement logic raises an unexpected runtime error, the server now removes that zombie from the active set, logs the failure, and destroys its non-functional rig instead of leaving an inert enemy occupying the map.
- Normal combat, spawn limits, target selection, approved wave configuration, and boss handling are unchanged. Static source inspection only; no pathfinding fault injection, Studio, Play, or multiplayer test was run.

## Match shutdown versus in-flight join race — 2026-11-27

- `MatchStateService.End` now marks the reserved session locally closed synchronously before scheduling the yielding MemoryStore close update. `StartFromTeleport`checks that local closure state again after its MemoryStore join registration returns, before it can initialize or re-add a participant.
- This closes the gap where a teleport registration already waiting on MemoryStore could resume after match shutdown and recreate ended match state. The remote session-close write, retry/heartbeat handling, and five-minute empty-server policy remain in place. Static source inspection only; no concurrent teleport, MemoryStore, Studio, Play, or multiplayer test was run.

## Immediate match-end startup guard — 2026-11-27

- Added a post-`MatchStarted` validation in `MatchStateService.StartFromTeleport`. A `MatchStarted` listener such as TownHeartService can synchronously end a match immediately (for example, a saved Town Heart at zero HP); the teleport handler now returns without setting `InChocoMatch` or firing `PlayerJoined` after that end has already occurred.
- This prevents carry, consumable, weapon, and other match services from initializing a player into an already-ended match. No health values or defeat rules changed. Static source inspection only; no zero-health startup, Studio, Play, or multiplayer test was run.

## Local empty-server rejoin deadline and presence retry — 2026-11-27

- `RejoinService` now records the empty-server start time in memory before attempting the MemoryStore presence update. `MarkPlayerJoined` checks that local deadline both before and after the yielding update, rejecting joins at/after the five-minute boundary even when the remote `EmptySince` write was throttled.
- Empty-server presence writes retry up to three times with bounded backoff. The persistent `EmptySince` timestamp uses the same locally captured start time, and a rejoin from a new Player instance clears the local empty timer so stale disconnect updates cannot restart it. The expiry boundary is consistent at `>= RejoinEmptyServerSeconds`.
- The local empty-server timestamp is now stamped synchronously by `MatchStateService.PlayerRemoving` before the yielding MemoryStore task is spawned, so task-scheduler delay cannot extend the five-minute rejoin window.
- This is static source review only; no MemoryStore outage, time-boundary, reconnect, teleport, Studio, Play, or multiplayer test was run.

## Asset tracker queue-control alignment — 2026-11-27

- Updated the Four matchmaking pads row in `ASSET_TRACKER.md` to specify the 20-second countdown and screen-GUI Start/Cancel/Leave controls, explicitly excluding a physical Leave Queue prompt and requiring distinct Match/Lobby PlaceIds.
- This removes the remaining tracker wording that could be misread as permission to reintroduce a physical leave prompt. It does not change the map or queue source.

## Lobby rejoin asynchronous teleport failure feedback — 2026-11-27

- Added a `RejoinFailed` RemoteEvent and pending-rejoin tracking to `RejoinService`. A matching `TeleportInitFailed` now clears the pending state and retry throttle and notifies the lobby client.
- Added a 20-second fallback that restores the retry path if a teleport remains pending without an initialization-failure event. Synchronous failures and PlayerRemoving also clear pending state. The client restores its Retry Rejoin button and status text when the failure event arrives.
- Static source inspection only; no asynchronous teleport failure, timeout, Studio, Play, or multiplayer test was run.

## Persistence lease timing and teleport retry fallbacks — 2026-11-27

- Moved profile session-lock timestamp calculation inside the `DataStore.UpdateAsync` callbacks for both acquisition and save/renewal. Slow requests or profile-load retry delays no longer reuse an earlier captured timestamp when deciding whether a different server's lock has expired or when extending this server's lease.
- Added a 20-second fallback to the match-result return-to-lobby flow. If Roblox neither completes teleport nor emits `TeleportInitFailed`, the pending state and throttle are cleared and the result UI receives its existing retry event.
- The lobby rejoin failure handler now reopens the rejoin panel as it restores the Retry Rejoin button, including when the player had dismissed the panel while the teleport was pending.
- Session-lock duration, autosave interval, PlaceId gates, and all progression/reward values are unchanged. Static source inspection only; no DataStore, teleport timeout, Studio, Play, or multiplayer test was run.

## Reserved party-size / queue-mode consistency — 2026-11-27

- Added `capacityForMode` validation to `RejoinService`. Session creation now rejects a party whose size does not exactly match its selected Solo/Duo/Trio/Squad capacity, and reserved-server join registration checks the stored `UserIds` count against the same capacity before accepting a player.
- This keeps queue mode, full-party admission, and reserved-session membership consistent. No party sizes or queue rules were changed. Static source inspection only; no queue, teleport, Studio, Play, or multiplayer test was run.

## Stale disconnect task versus newer rejoin deadline — 2026-11-27

- Split `RejoinService.MarkPlayerLeftLocally` (synchronous local deadline stamp) from `MarkPlayerLeft` (yielding MemoryStore persistence). The async persistence task now reads the already-stamped local value without recomputing it.
- This prevents an older delayed PlayerRemoving task from resetting the local five-minute timer after the same user has already rejoined and disconnected again. The current PlayerRemoving path stamps local state before spawning persistence. Static source inspection only; no rapid reconnect or MemoryStore concurrency test was run.

## Readiness validator reserved-session API coverage — 2026-11-27

- Extended `ValidateChocoChaosReadiness.luau` so it now verifies `MatchStateService.StartFromTeleport` and the current `RejoinService` join/disconnect-deadline/local-shutdown API methods, rather than only checking the older match-weapon restoration signals.
- An older saved-place RejoinService or MatchStateService now produces an explicit blocker before live match setup. The validator remains read-only and is not a substitute for teleport/MemoryStore testing. It has not been run in Studio in this session.

## Architecture and asset tracker synchronization — 2026-11-27

- Updated `TECHNICAL_ARCHITECTURE.md` with the current reserved-session lifecycle contract: mode/capacity/PlaceId checks, bounded MemoryStore retries, synchronous local empty-server deadlines, local shutdown guards, teleport retry fallbacks, two-PlaceId gating, profile lease callback timing, and current validator coverage.
- Corrected the historical queue follow-up note in `ASSET_TRACKER.md` so it no longer implies a physical Leave Queue prompt; it now identifies the screen-GUI-only design and distinct Match/Lobby PlaceId requirement.
- These are documentation consistency changes; no Studio integration or runtime validation was performed.

## Distinct PlaceId enforcement — 2026-11-27

- Matchmaking now rejects launch if MatchPlaceId and LobbyPlaceId are the same value, even when both are otherwise valid positive integers. The match-result return helper likewise refuses to treat the current Match Place as a valid Lobby destination.
- This aligns runtime server gates with the existing read-only validator's separate-Place requirement. PlaceIds remain zero/unconfigured. Static source inspection only; no teleport or Studio test was run.

## Master plan party-size and separate-place gates — 2026-11-27

- Updated the current source-of-truth addendum in `FULL_GAME_PLAN.md` to state that MatchPlaceId and LobbyPlaceId must be distinct finite positive integers and that reserved-session creation/join must enforce the selected Solo/Duo/Trio/Squad capacities exactly.
- This reconciles the master plan with the current MatchmakingService, RejoinService and readiness validator checks. It does not configure either PlaceId or authorize balance values.

## Reserved private-server identity binding — 2026-11-27

- `RejoinService.MarkPlayerJoined` now verifies that the `PrivateServerId` stored when the reserved match was created matches the actual `game.PrivateServerId` of the joining server, in addition to PlaceId, JobId ownership, party capacity, difficulty, mode and user membership. `findSession` also rejects session records missing their private-server identity.
- This binds the session to the original reserved server instead of relying only on matching teleport metadata and a previously recorded JobId. Static source inspection only; no reserved-server, teleport, MemoryStore or multiplayer test was run.

## Roblox reserved-server routing API migration — 2026-11-27

- Replaced the legacy `ReserveServerAsync` / `ReservedServerAccessCode` flow in matchmaking and rejoin with a server-generated GUID stored as `PrivateServerId` and routed through `TeleportOptions.ReservedServerId`. Match sessions no longer store an access code.
- Rejoin continues to validate the destination's `game.PrivateServerId`, PlaceId, original JobId, queue mode/difficulty, party capacity, member identity and live heartbeat. The five-minute same-server window and no-restart-snapshot rule remain unchanged.
- This follows current Roblox Creator Hub guidance, which recommends `GenerateGUID(false)` plus `ReservedServerId`; the legacy access-code APIs remain backward compatible but are no longer recommended for new work. Static source inspection only; no published-experience teleport test was run.

## Starter Sack overflow-stack placement correction — 2026-11-27

- Fixed `CarryInventoryService.StoreSelectedToSack`: when a matching sack stack was full but an empty sack slot remained, the item is now placed into that empty slot as a second stack rather than incorrectly rejecting the store operation.
- Existing six-slot capacity, 12-item stack limit, item category rules, and server-owned inventory accounting are unchanged. Static source inspection only; no inventory, respawn, Studio, Play, or multiplayer test was run.
- Extended the Sack placement correction to calculate total capacity across every matching stack and empty slot before mutating inventory, then fill existing stacks before creating overflow stacks. This prevents a full first matching stack from hiding free capacity in another matching stack. Hand inventory is unchanged on capacity rejection.

## Player overhead listener lifecycle guard — 2026-11-27

- Added a per-Player attachment guard to `PlayerOverheadService` so the startup `GetPlayers()` sweep and `PlayerAdded` event cannot attach duplicate `BestDaysSurvived` attribute listeners for the same Player instance. The guard is cleared on PlayerRemoving.
- Badge display content, thresholds and respawn recreation are unchanged. Static source inspection only; no overhead GUI, respawn, Studio, Play, or multiplayer test was run.

## Reserved-session close and mapping cleanup retries — 2026-11-27

- Hardened `RejoinService.CloseSession` with up to three bounded attempts for the MemoryStore session-close update and each player-to-match mapping cleanup. Local closure still happens synchronously before any yield, so failed storage retries never reopen the session in the running reserved server.
- Mapping cleanup checks the stored MatchId before removal, preserving a newer match mapping if one has replaced the old value. Failed cleanup is logged and naturally expires with the existing MemoryStore TTL.
- Static source inspection only; no MemoryStore outage, teleport, Studio, Play, or multiplayer test was run.

## Rejoin lookup current destination validation — 2026-11-27

- `RejoinService.findSession` now requires the stored session PlaceId to equal the currently configured MatchPlaceId and confirms it differs from the configured LobbyPlaceId. A stale MemoryStore mapping cannot route a rejoin into an old or no-longer-configured place.
- Missing, zero, malformed or identical Match/Lobby PlaceIds remain fail-closed. The current repository values are still zero, so rejoin and launch remain disabled until the two real Roblox Places are configured. Static source inspection only; no teleport or runtime test was run.

## Reserved-session creation write retries — 2026-11-27

- Added up to three bounded attempts for the initial MemoryStore session record and each player-to-match mapping during `RejoinService.CreateSession`. A temporary throttling/service error no longer immediately aborts registration for a full party.
- If any player mapping still cannot be written after retries, the service closes the partially created session using the retry-hardened close path and returns failure to matchmaking; it never proceeds with an incomplete mapping set.
- Static source inspection only; no MemoryStore throttling or reserved-server deployment test was run.

## Concurrent disconnect timestamp ordering correction — 2026-11-27

- Updated `RejoinService.MarkPlayerLeft` so the MemoryStore transform reads the latest locally stamped empty-server timestamp at callback execution time rather than capturing it before retries begin. Several teammates can leave in rapid succession and their yielding storage writes may commit in a different order; the final persistent `EmptySince` now retains the timestamp for the actual last-player departure.
- Player-instance identity and local deadline checks still prevent stale disconnect tasks from clearing a rejoined player or extending the five-minute window. Static source inspection only; no concurrent departure, MemoryStore, teleport, Studio, Play, or multiplayer test was run.

## Lobby queue teleport timeout recovery — 2026-11-27

- Added a 20-second fallback to the queue launch path. If `TeleportAsync` returns successfully but a player remains connected to the lobby and no matching `TeleportInitFailed` arrives, that specific player is re-added to the queue with a visible timeout message rather than remaining on the deployment screen indefinitely.
- A per-launch record prevents the fallback from re-adding players already handled by `TeleportInitFailed` or `PlayerRemoving`. The event handler also verifies the target PlaceId before recovering the player. Static source inspection only; no live teleport, timeout, Studio, or multiplayer test was run.

## Teleport request identity and party-level launch completion — 2026-11-27

- Reworked lobby queue launch tracking to keep a queue pad locked while one party's teleports are unresolved. Each party launch has a unique MatchId record, pending players are resolved by PlayerRemoving, matching TeleportInitFailed, or a 20-second timeout, and only after all outcomes are known are failed players requeued. Late failures from an older MatchId cannot alter a newer launch on the same pad.
- Queue `TeleportInitFailed` now checks the event's original `TeleportOptions:GetTeleportData().MatchId` and target PlaceId before resolving that player's pending launch.
- Rejoin teleports now include a unique RequestId in addition to the persistent MatchId. The failure handler checks both IDs, so a delayed failure from a prior rejoin attempt cannot unlock the retry state of a newer attempt to the same MatchId/PlaceId.
- Match return-to-lobby teleports similarly carry a unique RequestId. These are source-only changes; no live teleport or multi-client test has been run.

## Profile session ownership loss handling — 2026-11-28

- Hardened `PlayerDataService.save`: a transient DataStore request error still retains the in-memory profile for later retry, but a successful `UpdateAsync` that returns nil means this server no longer owns the profile session lock. That path now drops the writable in-memory profile, clears the published wallet/best-day attributes, and sets `ProfileLoaded=false` plus `ProfileSessionLost=true` while the player remains connected.
- This prevents a stale server from continuing to accept permanent wallet or character-data changes that it cannot safely persist after another server has acquired the profile. The service does not clear or overwrite the newer server's stored profile. Static source inspection only; no DataStore lock contention, failover, autosave, Studio, or multiplayer test was run.

## Rejoin lookup transient read recovery — 2026-11-28

- Hardened `RejoinService.findSession` so transient MemoryStore `GetAsync` failures for either the player-to-match mapping or the match session are retried up to three times with short bounded backoff. Previously one request error was reported as if no recent match existed or the match were unavailable, which could hide the rejoin offer.
- A successful read that returns no mapping, a missing session, or a closed session remains a normal unavailable result; only thrown service errors are retried and reported as temporary. Static source inspection only; no MemoryStore fault injection, teleport, Studio, Play, or multiplayer test was run.

## Lobby profile cache invalidation after session loss — 2026-11-28

- Updated `LobbyHubService.GetProfile` to check `ProfileSessionLost` and `ProfileLoadFailed` before returning its six-second cache. It now drops any cached wallet/profile payload and returns a specific recoverable status when the underlying `PlayerDataService` profile is unavailable.
- This keeps the lobby panel from briefly presenting stale Choco Coin or best-day values after the profile session lock is lost, and distinguishes a terminal load failure from an ordinary still-loading profile. Static source inspection only; no DataStore contention, UI, Studio, or multiplayer test was run.

## Immediate loaded-profile match reward settlement — 2026-11-28

- Made `PlayerDataService.RecordDaysSurvived` update the authoritative in-memory profile synchronously and schedule only the secondary OrderedDataStore leaderboard write asynchronously. This keeps the best-day value available to the profile save without yielding the match settlement path on a separate leaderboard service.
- Updated `MatchResultService` to settle immediately when a player's profile is already loaded at match end: it backfills the final best-day value, applies the permanent one-coin-per-completed-day award, and marks the result settled before sending the result UI. Players whose profile is still loading retain the bounded 45-second load wait; `ProfileSessionLost` now ends that wait immediately alongside other terminal load failures.
- Static source inspection only; no DataStore contention, disconnect-at-settlement, reward, Studio, Play, or multiplayer test was run.

- `DayNightService` now calls the non-yielding profile best-day updater directly at each sunrise instead of scheduling that primary profile update as a separate task. The profile attribute/cache is updated during the sunrise pass; the secondary OrderedDataStore leaderboard write remains asynchronous.

## Place-aware readiness validator and scope corrections — 2026-11-28

- Updated `studio/ValidateChocoChaosReadiness.luau` to identify whether it is running in the configured Match Place, Lobby Place, or an intentionally combined/unconfigured place. Town checks now run in the Match Place, lobby pad/building/perimeter checks run in the Lobby Place, and the existing combined-map requirement remains when distinct PlaceIds are not configured.
- Gated the later cinematic Town/Lobby detail checks and Town Scrapper checks by Place role. Fixed validator variable scope so NPC home, Town Scrapper, and cinematic home references remain available to their later checks instead of being shadowed inside conditional blocks.
- This is a read-only validator change; it has not been run in Roblox Studio and does not prove that either Place has the required assets or that runtime behavior works.

## NPC shopper incomplete-template cleanup — 2026-11-28

- `NPCShopperService` now destroys its cloned customer model on every completion/error path, including when the clone fails Humanoid/root validation before being parented into the Active Customers folder. Previously the cleanup guarded destruction on `customer.Parent`, leaving an invalid unparented clone allocated after validation failure.
- Customer pacing, movement, sale behavior, and configuration approval gates are unchanged. Static source inspection only; no Studio, pathfinding, customer rig, or gameplay test was run.


## Bounded chocolate mixer request validation — 2026-11-28

- Added a 64-entry ceiling to `ChocolateProductionService.validMaterials` so client-supplied mixer ingredient tables are rejected once they exceed the bounded material-key count.
- This limits validation and downstream team-resource consumption work for malformed oversized RemoteFunction payloads. Existing valid material IDs, quantities, recipes, prices, and economy behavior are unchanged.
- Static source review only; no Luau execution, Roblox Studio, Play, or multiplayer test was run.


## NPC shopper config dependency cleanup — 2026-11-28

- Removed a duplicate ChocolateRecipeConfig require from NPCShopperService; the service now uses one local config reference for sale-price eligibility and the production approval gate.
- No customer pacing, sale values, stock handling, or payout behavior changed.
- Static source inspection only; Roblox Studio pathfinding, customer animation, sale, and multiplayer tests remain outstanding.


## Lobby-only bootstrap safety — 2026-11-28

- Fixed `CitizenService` so requiring the module no longer blocks on `Workspace.ChocoChaos_Phase1.Town` being present. The service now resolves the Town folder inside `Init` and exits cleanly with a warning when the current Place is lobby-only.
- This prevents the top-level `Bootstrap.server` require chain from yielding forever before it can initialize lobby matchmaking, character shop, Daily Spin gates, lobby profile UI, and leaderboard boards in a separate Lobby Place without a Town map.
- Match Place citizen behavior is unchanged. Static source review only; no Roblox Studio, Play, multiplayer, or teleport test was run.


## Match Place missing-landmark startup safety — 2026-11-28

- Changed `TownHeartService.Init` to resolve the Phase 1 root, Town folder, and Town Heart with non-yielding lookups. If the Town Heart model is missing, the service now warns and returns instead of waiting forever.
- This matters because TownHeart initializes early in the Match Place bootstrap sequence; a missing landmark previously could stall initialization of zombie, boss, production, combat, defense, loot, salvage, and other gameplay services. The readiness validator still correctly treats the missing landmark as a release blocker.
- Town Heart health, damage, upgrades, and defeat behaviour are unchanged when the model exists. Static source review only; no Roblox Studio, Play, multiplayer, or map validation test was run.


## Cosmetic character selection persistence — 2026-11-28

- Fixed the character shop selection not surviving a rejoin. The existing approved `PurchasedCharacters` profile field now stores the preferred character first in its owned-character list; selecting a different owned character moves it to the front, and a newly purchased character becomes the initial preference.
- The existing appearance-load path already applies the first owned character after profile load, so the preference now survives the existing autosave/departure save flow without adding a new persistent field or changing the approved profile schema.
- Character ownership, prices, catalog availability, and character rigs are unchanged. Static source review only; no DataStore, character-swap, Studio, Play, or multiplayer test was run.


## Carry HUD duplicate state-fetch removal — 2026-11-28

- Refactored the hand-inventory HUD to render the complete state payload already returned by SelectInventorySlot and already pushed through InventoryChanged.
- Removed the extra GetInventory RemoteFunction request after every slot selection, drop, and InventoryChanged event. This avoids redundant client/server round trips while preserving the initial inventory fetch and server-authoritative snapshots.
- Static source inspection only; no Roblox Studio, Play, latency, or multiplayer test was run.


## Departed profile save recovery — 2026-11-28

- Fixed a disconnect-save loss path in PlayerDataService. Previously PlayerRemoving attempted one final DataStore save and then discarded the in-memory profile even when the request failed transiently.
- Disconnect now makes up to three bounded save attempts. If storage is still unavailable, the profile remains in the server cache for the existing autosave worker to retry instead of being discarded.
- A later successful autosave detects the departed-player marker, writes the profile and releases that player's session lease in the same UpdateAsync operation, then clears the retained cache. A confirmed session-ownership loss still discards the stale writable cache.
- Approved profile fields and currency rules are unchanged. Static source inspection only; no DataStore outage simulation, disconnect/rejoin, Studio, or multiplayer test was run.


- Follow-up cleanup: the departed marker is cleared when no profile was acquired or the session lease was already lost during a concurrent join/disconnect, avoiding a stale Player-instance entry.


## Shutdown profile save retries — 2026-11-28

- Extended PlayerDataService BindToClose handling to retry failed profile saves up to three times with bounded backoff inside the existing 25-second shutdown budget.
- Each successful shutdown write still saves the complete approved profile and releases the session lease in the same UpdateAsync operation. Failures are logged if the shutdown deadline expires; the server does not claim an unsaved profile was flushed.
- Static source inspection only; no Roblox shutdown, DataStore outage, Studio, or multiplayer test was run.


- Same-server reconnect protection: a new Player instance now waits for any departed instance of the same UserId to finish its pending profile load/save and release the previous lease before loading a fresh profile. If the old snapshot cannot be safely flushed within a bounded wait, the new profile load fails closed rather than allowing stale and fresh caches to overwrite each other.

### Lobby daily-rewards UI accuracy
- The lobby home page no longer advertises a free daily wheel reward while the feature is paused.
- Navigation labels the page as Rewards rather than Free Wheel, and the page exits before constructing an interactive wheel when no rewards are configured.
- This keeps the current no-reward state clear and avoids presenting an inactive wheel as playable. No reward values or currency rules were changed.

### Chocolate Factory paused-state clarity
- `ChocolateProductionService.GetProductionState` now exposes `ProductionAvailable` from the authoritative balance-approval flag.
- The production client displays a clear paused message and omits processing, mixing and restocking controls while approval is pending. Server-side action gates remain authoritative and unchanged.
- No recipes, yields, sale prices, payouts or other balance values were invented or approved.

### Chocolate Factory mobile panel sizing
- Added a viewport-aware `UIScale` to the production panel so its 620×500 design scales down on narrow screens while retaining the desktop layout.
- Camera/viewport listeners are disconnected when the GUI is destroyed. This is a client presentation change only; production and balance rules are unchanged.

## Profile load/disconnect race guard — 2026-11-28

- Hardened the same-server profile recovery path for a disconnect that happens while the initial DataStore load is still yielding. PlayerRemoving now waits for the in-flight load to finish before deciding whether there is a profile to flush or a departed marker to clear.
- The prior-profile lookup now excludes the joining Player instance itself, preventing a concurrent disconnect from making its own load wait on its own loading flag. Only a distinct older Player instance with the same UserId is treated as a previous session.
- This preserves the existing fail-closed reconnect behavior and does not change the profile schema or approved data fields. Static source inspection only; no DataStore, disconnect/rejoin, Studio, or multiplayer test was run.


## Character shop mutation serialization — 2026-11-28

- Character purchases and character selections now share the same per-player mutation lock. A selection can yield while applying a character rig or saving the preferred-character field; overlapping selection/purchase calls could otherwise interleave and leave the live appearance inconsistent with the saved preference or currency transaction.
- Selection now releases the lock on unexpected errors and attempts to restore the previous appearance when preference persistence fails. Existing ownership, shop-distance, approved-price and approved-character checks remain unchanged.
- Static source inspection only; no Roblox Studio, rig-application, DataStore, latency, or multiplayer test was run.


## Lobby-only client presentation guard — 2026-11-28

- `ChocoChaosCitizenPresentation.client.luau` is mapped to both the Lobby and Match Places. It now uses optional hierarchy lookups and exits when the Town/NPC Homes folder is absent, avoiding an indefinitely yielding LocalScript in the intentionally Town-free Lobby Place.
- Match Place resident animation behavior is unchanged. Static source inspection only; Studio/runtime tests remain outstanding.


## Lobby-only customer presentation guard — 2026-11-28

- `ChocoChaosCustomerPresentation.client.luau` is shared by the Lobby and Match Places, but the `Active Customers` folder exists only in the Match Place. It now checks the optional Town/customer hierarchy and exits cleanly in the Lobby instead of yielding indefinitely.
- Match Place customer animation loading, state transitions, and fallback joint animation are unchanged. Static source inspection only; no Roblox Studio, animation asset, Play, or multiplayer test was run.


## Match-only zombie presentation guards — 2026-11-28

- `ChocoChaosBossHealth.client.luau` now checks for the optional Town/Active Zombies hierarchy and exits before creating its GUI in the Lobby Place.
- `ChocoChaosPresentation.client.luau` now checks the same hierarchy at startup and exits before creating a permanent RenderStepped listener when running in the Lobby. Its Match Place watcher uses the already-validated folder rather than yielding through `WaitForChild`.
- Zombie/boss presentation behavior in the Match Place is otherwise unchanged. Static source inspection only; no Roblox Studio, animation, Play, or multiplayer test was run.


## Match-only shop and zombie-nameplate guards — 2026-11-28

- `ChocoChaosShop.client.luau` now checks for the optional Town hierarchy and exits in the Lobby Place before creating Match-only shop UI or waiting on Match remotes.
- `ChocoChaosZombieHealth.client.luau` now checks for the optional Town/Active Zombies folder and exits in the Lobby before creating nameplate listeners.
- Match Place shop and nameplate behavior is unchanged. Static source inspection only; no Studio or runtime test was run.


## Latest source audit — 2026-11-28

- Verified the server bootstrap only calls `LootService.Init` and `VacuumBagService.Init` inside the Town-present branch. Their Town/Active Zombies waits therefore do not execute in a Lobby-only place; no patch was justified.
- The current repository tree has 150 entries and contains no tracked GitHub Actions workflow, Luau test/spec files, or lint/build configuration. README documents a local Rojo build command, but no Rojo build or automated tests were run in this audit.
- Current `GameConfig` still has `MatchPlaceId = 0` and `LobbyPlaceId = 0`. Owner must create/configure the separate places before cross-place matchmaking and lobby return can be validated.
- Remaining integration gates: merge latest source into the existing Studio place without replacing its map, run the documented Edit-mode asset generators, run the read-only readiness validator, inspect generated assets, verify DataStore/OrderedDataStore behavior, and complete authorized runtime/multiplayer tests.
- The binary `CHOCO_CHAOS.rbxl` remains an older checkpoint and was not regenerated or overwritten. Static review is not runtime verification; project is not release-ready.


## Follow-up audit — 2026-11-28 (lobby and character ownership)

- Reviewed the current server-authoritative matchmaking queue and its screen-GUI client. Host-only difficulty selection and Start/Cancel controls are validated server-side; Start requires a full queue, the countdown is token-cancelled when party membership changes, and teleport failure/timeout paths restore eligible connected players without retaining departed Player instances. No confirmed queue defect was found in this static pass.
- Reviewed CharacterShopService, CharacterAppearanceService, CharacterCatalog, and PlayerDataService. Character purchases/selections share a per-player mutation lock; ownership, approval, template readiness, lobby proximity, and profile state are checked server-side. Selection rolls back its in-memory preference and attempts to restore the previous appearance if persistence fails. Catalog pricing remains fail-closed while balance approval is false.
- Confirmed the legacy standalone character-shop client is an intentional no-op because the hub GUI owns the current panel; it does not create a duplicate window.
- No source changes were justified by this review. No Studio/runtime tests or DataStore tests were run. Character rig templates, owner-approved prices, and real persistence verification remain required before the character shop can be signed off.


## Lobby profile cache consistency fix — 2026-11-28

- Updated `src/server/Services/LobbyHubService.luau` so its six-second cache continues to reuse the slower lifetime leaderboard lookups but refreshes live profile fields (Choco Coins, best days survived, selected character) from the authoritative in-memory profile before returning cached data.
- This prevents a recent character purchase/selection or match settlement from leaving the lobby Records panel stale for the remainder of the cache window. If the authoritative profile is unavailable, the stale cached profile is discarded instead of being returned.
- Source commit: `8d196636bbd4df1e56c05ad086a7eb1aeb02d05d`. Refetched the committed source and verified the live-field refresh is present. Static verification only; no Roblox runtime test was run.


## Player overhead respawn race guard — 2026-11-29

- Updated `src/server/Services/PlayerOverheadService.luau` to verify that a character is still the player's current, parented character after the bounded Humanoid/Head waits complete.
- This prevents a delayed `CharacterAdded` callback from a previous respawn attaching the days-survived BillboardGui to an obsolete character or replacing the active label reference.
- Source commit: `f9243b9c2acae8fd56a6c446270a4b03aeb27584`. Static source verification only; no Roblox Studio respawn or multiplayer runtime test was run.


## Character catalog availability validation — 2026-11-29

- Updated `CharacterShopService.GetCatalog` so a character is marked available only when its configured price is a finite positive whole number, matching the server-side purchase validator.
- Invalid, fractional, missing, or non-finite prices are now omitted from the display payload and cannot make the lobby UI present a misleading BUY action. Character ownership/selection and all balance values remain unchanged.
- Source commit: `a9ac7b5adfe418567ad9aaac192f6fd800d894db`. Static source verification only; no Studio UI, purchase, DataStore, or multiplayer test was run.


## Repository source-map consistency audit — 2026-11-29

- Compared `Bootstrap.server.luau` service requires against the tracked `src/server/Services` tree: all 29 required service modules exist.
- Compared all 19 config modules referenced by `ValidateChocoChaosReadiness.luau` against `src/shared/Config`: none are missing.
- Compared all 28 server service names required by the readiness validator against the tracked service tree: none are missing.
- Confirmed `default.project.json` maps the shared, server, and client source roots to the expected Roblox services. No GitHub Actions workflow or tracked Luau test/lint configuration is present, so repository-side automated Luau validation is not currently available.
- This is a repository inventory/static consistency check only. It does not prove Luau syntax validity, Studio installation, generated asset readiness, or runtime behavior. No source code changed in this audit.


## Character catalog malformed-row guard — 2026-11-29

- Hardened `CharacterShopService.GetCatalog` so a malformed non-table catalog entry or invalid character key cannot throw while the lobby requests the full catalog.
- Only bounded, non-empty string IDs are returned. Invalid rows remain unavailable; valid rows retain the existing price, approval, ownership, and rig checks. Missing/invalid display names safely fall back to the character ID.
- Source commit: `0d3d7e1d8a4dcc3999cf5ed7800d7ed5a4aee963`.
- Static source verification only. No Studio catalog UI, purchase, persistence, or multiplayer runtime test was run.


## Mobile responsiveness for match return and rejoin panels — 2026-11-29

- Added viewport-aware UIScale handling to the match-result card and rejoin prompt so their fixed-layout panels fit narrow phone screens and short viewports.
- Both scripts now respond to viewport-size changes and camera replacement, and disconnect their viewport/camera listeners when their ScreenGui is destroyed.
- Source commits: MatchResult `a96ed226e5234b17a6d4ef33bf251bb6b15a7a0e`; Rejoin `35c0494abfb293303390c4f24534ceee1e48e5c9`.
- Refetched both files and verified UIScale, viewport listeners, and cleanup handlers are present. No Roblox Studio device-emulation or live teleport/rejoin test was run.


## Lobby UI camera replacement scaling fix — 2026-11-29

- Fixed a confirmed lifecycle issue in `ChocoChaosHubGui.client.luau`: the viewport scaling handler previously subscribed only to the camera present at startup. If Roblox replaced CurrentCamera, the lobby UI could stop adapting to the new viewport and retain a listener on the old camera.
- The UI now disconnects the old viewport listener, binds the replacement camera, updates scale immediately, and cleans up both camera connections when the GUI is destroyed.
- Source commit: `ff458442a6f43d68dc054f11e34a9ae1d8161a96`.
- Static refetch verification only; no Studio camera replacement, device emulation, or live UI test was run.


## Carry, Vacuum Bag, and match transaction audit — 2026-11-29

- Reviewed the active source implementations for CarryInventoryService, VacuumBagService, ZombieService capture/release, MatchStateService, MatchmakingService, ShopService, ChocolateProductionService, and Bootstrap initialization.
- Confirmed the Starter Sack and hand inventory remain match-scoped and server-owned; sack transfers validate capacity before removing the hand stack, and drops validate server-side character state/position with a bounded request rate and a proximity check before pickup.
- Confirmed Vacuum Bag capture requires the equipped tool, active match membership, an eligible visible zombie in range, capacity, and cooldown. Release checks a safe ground position, town bounds, teammate spacing, obstructions, and the active-zombie ceiling before recreating the rig. Captured state remains same-server/match scoped.
- Confirmed Healing/Weapon shop transactions use temporary Match Shop Cash and remain gated by owner-approved balance configuration. Chocolate processing, mixing, restocking, and customer sales remain fail-closed while the production balance configuration is unapproved.
- No confirmed source defect justified a code change in this pass. No prices, recipes, material yields, combat values, or rewards were changed. This was static inspection only; no Luau execution, Studio session, Play test, DataStore test, teleport test, or multiplayer test was run.


## Release-path follow-up audit — 2026-11-29

- Re-reviewed MatchStateService day completion and match-end ordering, DayNightService phase transitions, MatchResultService reward settlement, PlayerDataService profile save/lease handling, NPCShopperService customer lifecycle, DailySpinService fail-closed reward grant, SalvageService transactions, and DefenseService ownership/placement checks.
- Confirmed completed survival days are recorded once per participant at the end of each full night; match settlement awards one permanent Choco Coin per recorded completed day and records the lifetime best-day value in the profile. Partial days are not counted.
- Confirmed the customer purchase path is server-side and can only pay temporary Match Shop Cash from stocked chocolate when sale-price configuration is approved. The current recipe/sale config remains unapproved and empty, so customer sales do not mint cash yet.
- Confirmed Daily Spin currently fails closed: the grant implementation is intentionally a stub, and status/spin are gated by both owner approval and implementation readiness. No cooldown is consumed when the grant fails; this remains unavailable rather than pretending rewards work.
- Confirmed salvage checks the selected model is a descendant of the live Town, verifies configured yield attributes, marks it claimed before inventory grant, and rolls back on a failed grant. Scrapper deposits remove carried materials before crediting team resources and attempt rollback on a failed resource credit.
- Confirmed defense placement/movement requires a server-owned placed model, approved configuration, a legal placement zone, proximity, and overlap checks; crafting/repair/load remain blocked until approval.
- No new confirmed source defect justified a code change in this pass. No balance flags, reward tables, prices, yields, or schedules were enabled. Static review only; no Luau parser, Roblox Studio, DataStore, MemoryStore, Teleport, Play, or multiplayer execution was performed.

## Remaining release blockers — reaffirmed 2026-11-29

- Apply and inspect the additive Studio passes in the documented order; merge the current Rojo source into the existing place without replacing Workspace geometry; save the updated place.
- Run the read-only readiness validator in the configured Edit-mode place context and resolve every reported source/map/template/config blocker.
- Obtain owner-approved values and assets for production recipes/yields/sale prices, zombie waves and combat stats, boss schedules/stats, weapon/consumable balance, defense recipes/health/repair/turret stats, loot/salvage rewards, Daily Spin non-currency rewards, character prices/rigs, and Town Heart upgrades.
- Configure distinct valid Lobby and Match PlaceIds before enabling cross-place launch/return. Enable required Roblox API services and verify the experience's DataStore/MemoryStore permissions.
- Complete owner-authorized runtime, mobile/gamepad UI, multiplayer, persistence, teleport/rejoin, economy, combat, and performance tests; then generate and verify the final saved place file.
- These are not tasks that can be truthfully completed from repository source alone. No release-ready claim is made.


## Lobby, profile, and rejoin audit — 2026-11-29

- Reviewed LobbyHubService, MatchmakingService, RejoinService, MatchStateService, MatchResultService, PlayerDataService, LeaderboardService, LeaderboardBoardService, CharacterShopService, CharacterAppearanceService, the queue/rejoin client panels, and Bootstrap service initialization.
- Confirmed queue membership, host-only difficulty/start controls, party-capacity checks, prompt proximity checks, request throttling, and the configured 20-second countdown are enforced by the server. The queue UI receives state from server events rather than trusting client-supplied party state.
- Confirmed the match launch and rejoin paths use the same generated ReservedServerId, with match membership/session checks stored through MemoryStore. Roblox Creator documentation confirms this GUID-based ReservedServerId pattern is the current supported routing method. This is source/API review only; the actual teleport path has not been executed.
- Confirmed profile acquisition uses a DataStore session lease, duplicate loads are serialized, failed saves retain recoverable in-memory data, and a lost lease disables further profile writes. Character purchase transactions validate ownership, approval, proximity, and rig availability, with a refund path if ownership recording fails.
- Confirmed match-end settlement is separated from lobby rejoin UI, and leaderboard reads/writes are rate-limited or serialized per player/key. No confirmed defect was found in these reviewed paths, so no gameplay source was changed.
- No Luau compiler/analyzer, Rojo CLI, or Roblox Studio runtime is available in this execution environment. No parser, DataStore, MemoryStore, teleport, Play, controller/mobile, or multiplayer test was run. Do not treat static inspection as a successful build or release test.


## Duplicate match HUD cleanup — 2026-11-29

- Compared the active client UI scripts and install guide. Both ChocoChaosHud and ChocoChaosSurvivalHUD were creating separate live Match Cash/day-phase displays, while SurvivalHUD already owns the health meter, boost indicators, and consumable hotbar.
- Retired ChocoChaosHud as a no-op compatibility stub, keeping its mapped filename so old place references do not become confusing. The active ChocoChaosSurvivalHUD remains the single match status/health/hotbar interface.
- Updated ValidateChocoChaosReadiness so it no longer treats the retired duplicate HUD as a required active client module, and corrected the Studio install guide to state the single-HUD ownership.
- This is a source-level UI deduplication. No Studio sync, Luau parsing, mobile/gamepad visual test, or Play test was available; verify the single SurvivalHUD after source sync.


## Combat support, loot, and ambient presentation audit — 2026-11-29

- Reviewed TurretService, SpikeService, LootService, BossService, CitizenService, DayNightService, customer/resident client presentation, and the main lobby hub UI.
- Confirmed turret and spike damage loops are disabled while DefenseConfig.BalanceApproved is false; turret ammunition is consumed only after a valid target is found and damaged. The loops use bounded scan intervals and clean up stale per-model cooldown state.
- Confirmed loot prompts are not created while LootConfig is unapproved or a table has no entries. Searches validate active match membership, proximity, model presence, and one-time location claims; failed grants release the claim. Weapon loot is gated by WeaponRoster approval and records match weapon ownership before delivery with rollback on failure.
- Confirmed boss spawning is gated by BossConfig approval and configured schedule/template entries; current empty schedules do not silently spawn placeholder bosses. Day/night milestones remain 5-day blood moons and 10-day boss nights, with the Day 333 end boundary.
- Confirmed resident and customer presentation is cosmetic-only, exits early when the Town hierarchy is absent, and cleans up per-model animation state when models are removed. Actual pathing, animation quality, and performance still require Studio observation.
- Fixed the concrete duplicate match status UI in commit c5dee1d: ChocoChaosHud is now a no-op compatibility stub, SurvivalHUD is the single active match status/health/hotbar UI, and the read-only validator/install guide reflect that ownership.
- No combat, loot, wave, reward, or economy values were enabled or changed. Static review only; no Luau parse, Studio sync, Play test, DataStore/MemoryStore, or multiplayer test was performed.


## Client/server interaction and matchmaking routing audit — 2026-11-29

- Cross-checked the active queue, match-result, carry inventory, shop, crafting, production, loot-result, and rejoin client remote references against their corresponding server service declarations. The reviewed client/server remote names and expected RemoteEvent/RemoteFunction interaction patterns are aligned; no missing handler or naming mismatch was confirmed in this pass.
- Rechecked MatchmakingService reserved-server routing against current Roblox Creator Hub documentation. The service generates a GUID, assigns it to TeleportOptions.ReservedServerId, and reuses that same identifier in the rejoin session record. This is the documented current GUID-based reserved-server pattern; ReserveServerAsync/access-code migration is not required for this path.
- Reviewed zombie/boss health presentation ownership: ordinary zombie nameplates explicitly skip boss-tagged models, while the separate boss HUD handles IsBoss models. Runtime timing, concurrent boss spawn behavior, and visual performance still require Studio observation.
- No gameplay balance, combat, reward, or economy values were changed. No confirmed source defect justified a code change in this pass.
- Static source inspection only. No Luau parse, Studio sync, live teleport, rejoin, Play, DataStore/MemoryStore, mobile/gamepad, or multiplayer test was performed.


## Lobby validator HUD ownership correction — 2026-11-29

- Found a stale assertion in `studio/ValidateChocolateLobbyReady.luau`: it required `ChocoChaosHud` as the active match HUD even though that script was retired to a no-op compatibility stub when the live match HUD was consolidated into `ChocoChaosSurvivalHUD`.
- Updated the read-only lobby validator to require `ChocoChaosSurvivalHUD`, matching the current active client module and the main readiness validator. The old stub is no longer treated as the gameplay HUD.
- This prevents the lobby acceptance script from falsely passing when only the retired stub is present and the real match HUD is missing.
- No runtime gameplay, map geometry, balance, or saved place was changed. Studio execution is still required to verify the validator against the synced place.


## Queue panel ownership consistency — fixed 2026-11-29

- The lobby readiness validator incorrectly required a physical Queue Status Sign with a LeaveQueuePrompt, even though the current queue UX places Start, Cancel, and Leave in the on-screen queue panel. Removed that obsolete physical-sign/leave-prompt requirement while retaining checks for the touch-enabled pad, join plate, JoinQueuePrompt, and correct queue mode.
- Updated the lobby hub's How to Play text to direct players to the on-screen LEAVE QUEUE control instead of a physical Leave Queue prompt.
- MatchmakingService still supports both touch-to-join and a validated JoinQueuePrompt on the join plate; only the obsolete physical leave control was removed from the readiness contract.
- This is a source/documentation consistency fix. It does not alter queue gameplay, pads, countdowns, or the saved Roblox place. Studio sync and structural/runtime verification remain outstanding.


## Pending teleport queue isolation — fixed 2026-11-29

- Found a matchmaking race: after TeleportAsync returns successfully, the lobby clears normal queue membership while it waits for each player's transfer result. A player who remained in the lobby could touch a different pad during that pending window and join a second queue before the first launch was resolved.
- Updated MatchmakingService.addPlayer to reject new queue admission while that player is still marked pending in a launch record. The existing resolution path clears the pending marker before re-adding a player after a confirmed/timeout failure, so legitimate retry-to-queue behavior remains available.
- This guard is server-side and does not change the 20-second queue countdown, party capacities, difficulty selection, or teleport destination. Static source review only; Roblox TeleportService timing and multi-client behavior still require Studio testing.
