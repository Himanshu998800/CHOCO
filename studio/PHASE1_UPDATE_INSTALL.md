# CHOCO CHAOS — source-first Studio integration

The owner has chosen to complete the full game source in this repository before generating the final RBXL. Do not generate or overwrite the binary place yet, and do not start a Play session unless the owner asks.

## Runtime source

default.project.json maps the complete runtime source:

- src/shared → ReplicatedStorage/ChocoChaosShared
- src/server → ServerScriptService/ChocoChaosServer
- src/client → StarterPlayer/StarterPlayerScripts/ChocoChaosClient

Codex should merge this source into the existing place while preserving the current Workspace map and ServerStorage assets.

Do not manually install studio/ChocoChaosQueueService.server.luau. It is a legacy queue script. src/server/Services/MatchmakingService.luau is the active queue implementation.

Do not manually install studio/ChocoChaosShopDoor.server.luau. The active source-mapped door controller is src/server/ChocolateShopDoor.server.luau.

## Studio-only content passes

After the source tree has been merged so its shared config modules are available, run the following scripts from Roblox Studio's Command Bar in Edit mode when preparing the final place:

1. studio/Phase1TownHeartHomesRoadPass.luau
2. studio/Phase1ChocolateShopInteractionPass.luau
3. studio/Phase1TownLobbyRealismPass.luau
4. studio/Phase1TownExpansionAndGrandGatePass.luau
5. studio/Phase1TownInteriorsAndShopCraftsmanshipPass.luau
6. studio/GenerateCreatureRigTemplates.luau
7. studio/GenerateChocolateCatalogModels.luau
8. studio/PolishChocoChaos3DAssetModels.luau
9. studio/GenerateWeaponDefenseTemplates.luau
10. studio/PolishWeaponDefenseVisuals.luau

The creature-rig pass creates generated R6 template models for the 45 zombie roster entries, 33 boss roster entries, Chocoman, Chocogolem, and one Chocolate Customer. It preserves custom templates already present. These are visual/rig foundations only: it deliberately does not assign combat stats, drops, wave schedules, boss schedules, shop prices, or rewards.

The Chocolate Shop pass creates the exact named production stations and customer points used by ChocolateProductionService and NPCShopperService.

The weapon/defense pass creates 20 stylized candy/chocolate Tool templates and five defense Models. It assigns no combat, health, price, or crafting values; those remain disabled until approved config is supplied.

## Approved Town Heart baseline

TownHeartConfig uses the owner-provided 100 starting HP and 1,000 HP maximum. The upgrade amount and Choco Coin cost are still unset. The service displays a world health bar and exposes an upgrade prompt only after those two values are approved and configured.

## Remaining config blockers

Do not invent values to make disabled systems appear complete. The following still need owner-approved content values and/or rig assets:

- Zombie wave counts, difficulty schedules, per-rig health/speed/attack values, and drop attributes
- Boss-day mapping, final boss identity, and boss rig combat attributes
- Chocolate recipes, material yields, output counts, sale prices, and customer spawn pacing
- Loot entries, weights, and reward amounts
- Healing item effects/prices and weapon prices/catalog attributes
- Defense crafting/repair recipes, stats, and legal placement zones
- Daily Spin reward weights/amounts
- Town Heart upgrade increment and cost
- Match PlaceId and Lobby PlaceId

The global leaderboard and persistent profile source is present, but DataStore/OrderedDataStore behavior still needs later owner-authorized testing.

MatchResultService and ChocoChaosMatchResult.client.luau are source-mapped runtime components. Return-to-lobby is disabled until Matchmaking.LobbyPlaceId is configured.

## Safety of the build workflow

- Do not run studio/BuildPhase1.luau; it replaces the Phase 1 root.
- Keep the known-good CHOCO_CHAOS.rbxl checkpoint until Codex has merged the source and inspected the generated place.
- Before final RBXL generation, run studio/ValidateChocoChaosReadiness.luau in Edit mode to produce a read-only list of missing assets/configs. It does not start a Play session.

No Play tests, live publishing, or RBXL replacement until the owner explicitly requests that step.


## 3D creature and chocolate catalog asset passes

After Rojo/Codex syncs the latest source and shared config, run in Roblox Studio Edit mode:

1. `studio/GenerateCreatureRigTemplates.luau` — refreshes the 45 zombie and 33 boss R6 rigs with distinct category/name-driven silhouettes and themed 3D details. Existing custom templates are preserved. Also generates character and customer rig foundations.
2. `studio/GenerateChocolateCatalogModels.luau` — creates all 100 stable chocolate catalog IDs as multi-part 3D confection models in `ServerStorage.ChocoChaosChocolateCatalog`. It preserves custom models with matching IDs.

These are actual 3D Part-based models, not image thumbnails. The generators do not set combat balance, schedules, drops, or sale prices. Run the read-only readiness validator after generation; visually inspect rigs and chocolate models before calling the asset phase complete. Do not overwrite the saved RBXL checkpoint or start Play tests during this source-first step.


## Town, Town Heart, and lobby realism upgrade

Run `studio/Phase1TownLobbyRealismPass.luau` in Edit mode after the existing town/home and lobby models are present. It is additive and repeatable: it refreshes only its own detail folders and preserves the current map, house models, service buildings, queue pads, and gameplay objects.

The pass adds porch architecture, framed glass windows, shutters, eaves, chimneys, garden beds, fences, shrubs, and porch lighting to the existing NPC homes. It adds raised sidewalks, brass curbs, streetlamps, trees, road drains, and benches around the existing avenue. It builds a larger civic plaza around the existing Town Heart model with layered stone/brass tiers, carved pillars, warm lights, trees, and seating. It also adds facade trim, pilasters, awnings, and entrance lighting to the existing Choco Bakery Kiosk, Character Shop, and Daily Spin Pavilion. It does not create duplicate lobby buildings or change queue/gameplay logic.

The pass is source-authored only until Codex runs it in Roblox Studio Edit mode and inspects the result. Do not start Play mode, publish, or replace the saved RBXL checkpoint as part of this visual-only pass.


## Generated creature and chocolate model polish

After running both `GenerateCreatureRigTemplates.luau` and `GenerateChocolateCatalogModels.luau`, run `studio/PolishChocoChaos3DAssetModels.luau` in Edit mode. It adds layered breastplates, bracers, shin guards, rivets, and boss shoulder crests to generated rigs; it adds individual presentation trays, gold edging, corner bonbon studs, and name plaques to the 100 generated chocolate models. It only touches models marked as generated by CHOCO and preserves custom models. All additions are visual-only; no combat, movement, rewards, or economy values are changed.


## Weapon and defense visual upgrade

Run `studio/PolishWeaponDefenseVisuals.luau` after `studio/GenerateWeaponDefenseTemplates.luau` in Edit mode. It upgrades the generated weapon Tools with fictional enamel side panels, tactile grip ribs, decorative rivets, sealed glowing cocoa energy-cell styling, status lights, and ornamental muzzle collars. It upgrades the generated turrets and defense models with layered armour, brass trim, reinforced corners, and glowing cores.

The weapon names in `WeaponRosterConfig` are preserved for the game's catalog, but the visuals are original fictional props, not exact real-world firearm replicas. This pass adds no firing mechanics, operating mechanisms, damage, range, fire rate, prices, or other weapon balance values. It only changes templates marked as CHOCO-generated and preserves custom models.


## Zombie animation profile setup

After `studio/GenerateCreatureRigTemplates.luau` has generated the zombie and boss template folders, run `studio/ConfigureCreaturePresentationProfiles.luau` in Edit mode. It assigns visual-only profiles (Walker, Runner, Heavy, Crawler, Exploder, Boss) and spawn/sound profile attributes. It does not modify health, speed, damage, attack range, cooldowns, drops, rig scale, or wave schedules.

The source-mapped client controller `src/client/ChocoChaosPresentation.client.luau` watches `Town/Active Zombies` and selects Idle/Walk/Run/Death clips from `src/shared/Config/PresentationConfig.luau`. Animation IDs are intentionally blank until the experience owner authors and publishes clips in Roblox Animation Editor. The controller will warn once per profile while IDs are missing; it will not substitute random public assets.

This is an initial locomotion/death foundation only. Attack, hit-react, spawn, special ability, weapon, mixer, eating, and customer clips still require their own event wiring and approved published animation IDs. Do not mark animation work complete until those assets are configured and inspected.


## Day/night citizens and boss health bar

The runtime source now includes `src/server/Services/CitizenService.luau`, initialized from Bootstrap with DayNightService. It reuses resident display models under `Town/NPC Homes - loot locations` whose names are `NPC Resident Display` or begin with `Resident Display`. Residents roam within a small radius of their own home during Day, return to their saved home pivot, and become invisible during Night. This is a whole-model movement fallback; it does not create true limb-walk animation clips. Verify the resident model names and positions in Studio after syncing.

The client script `src/client/ChocoChaosBossHealth.client.luau` adds an animated top-screen boss health bar for models marked `IsBoss`. It tracks Humanoid health and MaxHealth and hides after the boss is defeated or removed. Boss rigs must be generated and BossConfig populated before a boss encounter can appear.

No Play test has been run. The boss UI and resident movement still require Studio visual inspection.


## Town chests and defense placement layout

After the town and defense template passes, run `studio/GenerateTownLootAndDefenseLayout.luau` in Edit mode. It creates six named rare-chest display models beside existing homes, two searchable Ammo Supply Crates (200 AmmoBoxes each), and four invisible defense placement bounds around the Town Heart. It preserves custom chest models with the same names. The existing weapon/defense generator already creates Turret, Advanced Turret, Spikes, Wooden Fence, and Metal Fence templates; the town pass creates the Crafting Table, and the Chocolate Shop pass creates its service counter.

LootService now skips ProximityPrompt creation unless the matching LootConfig entry table has at least one entry. This avoids exposing search prompts that cannot grant anything while LootConfig is empty. Chests are visual-only until approved loot entries are configured. Defense placement zones are geometry only until DefenseConfig recipes, costs, and stats are configured. Do not invent those economy or combat values.


## Consumables, shops, weapon combat, and defense workshop

The runtime source adds `ConsumableService` and `ConsumableConfig`. Match inventory includes Bandage, First Aid Kit, Revival Kit, Healing Potion, Speed Boost Potion, Jump Boost Potion, and Damage Boost Potion. The consumable roster and server-authoritative effects are authored, but ConsumableConfig.BalanceApproved remains false; use/grants and healing-shop purchases are disabled until the owner approves effects and prices. LootConfig is empty, so no loot prompt can grant these items. The Revival Kit implementation exists but is disabled with the rest of the consumables.

The weapon roster/catalog contains 20 original stylized candy-fantasy identities. Their combat values are draft and WeaponRosterConfig.BalanceApproved remains false, so CombatService, weapon purchases, and loot weapon grants are fail-closed. Run `studio/GenerateWeaponDefenseTemplates.luau` again in Edit mode after syncing to regenerate the Tool templates with combat attributes and the four added fantasy designs. The client weapon controller sends aim requests; CombatService validates hits on the server. Weapon animation IDs remain blank until authored and published by the owner.

New client interfaces: `ChocoChaosSurvivalHUD.client.luau` (health, day/phase, Match Cash and 1–7 consumable hotbar), `ChocoChaosShopHUD.client.luau` (H = healing shop, G = weapons shop), and `ChocoChaosDefenseHUD.client.luau` (B = defense workshop, craft/place/load turret ammo). These depend on the runtime source being synced with Rojo.

DefenseConfig contains draft costs and abstract health/damage/range/fire-rate values for Wooden Fence, Metal Fence, Spikes, Turret and Advanced Turret, but DefenseConfig.BalanceApproved is false; crafting, placement, repair, spike damage, and turret firing are disabled. LootConfig.Homes/Chests/AmmoCrates and defaults are empty, so there are currently no loot rewards or searchable loot prompts. The approved turret reload rule remains 200 team AmmoBoxes per load; each turret shot consumes one loaded box after defense balance is approved.

The client zombie nameplate shows archetype-colored health bars. All new interfaces and combat flows still require Roblox Studio Play testing; do not mark them verified from source alone.


## Match HUD, shops, weapon controls, and defenses

The client source now includes a seven-slot consumable hotbar with health meter, keyboard/touch use, and a nearby-shop UI that shows temporary Match Cash. Weapon input uses center-screen camera direction on touch devices and retains configured animation clips/procedural arm fallback. The crafting/defense panel is only available near the Crafting Table and supports world taps on touch devices for place/move/select actions.

Placed turrets receive a ProximityPrompt to load exactly 200 Ammo Boxes and a live overhead ammo counter. Repair prompts are only created when their repair costs are configured. The server validates the active match, range, target defense, team resources, and Match Cash.

Weapon purchases validate the weapon roster stats before charging Match Cash and assign Damage, Range, FireRate, and WeaponClass server-side. This prevents charging a player for a weapon that has no combat stats. Match-end cleanup restores timed consumable boosts and stops healing-over-time ticks.


## Daytime customers and action animations

The shopper service is initialized with DayNightService. It spawns customers only during Day, walks them to the shop counter, gives them a brief browse period, executes the server-validated purchase, then emits Eat and Happy action attributes before the customer exits. At Night and match end, active customers are removed. Path movement uses bounded waits to prevent stuck NPCs from permanently occupying the active-customer limit.

The client presentation source watches `Town/Active Customers` and plays the optional Walk/Eat/Happy clips from `PresentationConfig.Customer`. These IDs are blank until published by the owner. Zombie Spawn, Attack, and HitReact action attributes are now wired to configured profile tracks by the client presentation controller. Melee weapon hits use a server-validated forward cone and line-of-sight check.


## Customer animation slots and weapon procedural fallback

`PresentationConfig.Customer` now provides Idle, Walk, Eat, and Happy animation ID slots. The server creates `Town/Active Customers` at initialization, and the client customer presentation controller watches it. Blank IDs mean the customer lifecycle and default humanoid movement continue, but custom clips will not play until published IDs are supplied.

The weapon controller includes procedural class-specific fallback poses for Melee, Magic, HeavyEnergy, and standard ranged tools, plus a short equip blend. Published owner-authored clips take precedence. Revival now uses bounded character-load waits and catches errors to avoid leaving the consumable use lock stuck.


The client script `src/client/ChocoChaosDefenseFeedback.client.luau` displays server-confirmed results from turret ammo loading and defense repair proximity prompts.


## Additional fantasy weapon models

The roster/catalog now includes Lollipop Hammer, Cocoa Scepter, Gumdrop Bow, and Marshmallow Blaster. Their combat values reuse existing roster archetype profiles; the Studio generator creates distinctive candy/fantasy silhouettes for the hammer, scepter, and bow. Re-run `studio/GenerateWeaponDefenseTemplates.luau` in Edit mode after syncing to generate these new Tool templates. Existing custom Tool models are preserved by the generator.


## Customer rig generation

Run `studio/GenerateCustomerRigTemplates.luau` in Studio Edit mode after syncing source. It creates a generic R15 town customer with a chocolate apron and cap in `ServerStorage/ChocoChaosCustomerTemplates/Chocolate Customer`, and preserves a custom template if one already exists. Customer pacing is configured at 22 seconds with a maximum of 3 active shoppers. The client controller provides procedural walk/eat/happy motion until published animation IDs are assigned.

The 200 AmmoBoxes turret reload requirement is approved, but no chest/ammo-crate loot reward is active: LootConfig remains empty pending owner-approved reward entries.


## Legacy client scripts retired to prevent duplicate input

The following old client scripts are intentionally left as comment-only stubs: `ChocoChaosWeaponInput.client.luau`, `ChocoChaosShopHUD.client.luau`, `ChocoChaosDefenseHUD.client.luau`, and `ChocoChaosConsumables.client.luau`. Their active replacements are respectively `ChocoChaosWeaponController`, `ChocoChaosShop`, `ChocoChaosCrafting`, and `ChocoChaosSurvivalHUD`. Keeping both versions active caused duplicate weapon firing, overlapping shop/defense panels, and double consumable use.


Resident display rigs with Motor6D joints now receive a lightweight client-side procedural walk cycle while the server moves them around their homes during Day. Static display models without rig joints still use whole-model movement and cannot show limb articulation until replaced with a proper rig.


## Read-only readiness validation

After syncing source and running the Studio asset generators, run `studio/ValidateChocoChaosSetup.luau` in Edit mode. It checks the required map folders and models, generated ServerStorage assets, weapon/shop/stat consistency, defense recipe templates, consumable and loot config, customer NPC setup, place IDs, zombie/boss schedules, and animation/sound asset slots. It prints PASS/WARN/BLOCK totals and makes no changes to the place.

Current source-level blockers to resolve before the game can be called ready: `GameConfig.Matchmaking.MatchPlaceId` and `LobbyPlaceId` are still 0; `ZombieWaveConfig.Waves` is empty; `BossConfig.Bosses` and `BossesByDay` are empty. The validator will report these as BLOCK items.


## Latest weapon, shop, inventory, and defense polish

After syncing the current source, the existing active UI scripts are `ChocoChaosSurvivalHUD`, `ChocoChaosShop`, and `ChocoChaosCrafting`. Do not install or enable retired legacy HUDs or duplicate panels. The weapon controller is `src/client/ChocoChaosWeaponController.client.luau` and provides client-only cosmetic pose/flash feedback; hit validation remains in server CombatService.

The shop panel now displays item descriptions and weapon class/damage/range summaries. The inventory panel lists match consumable counts and carried/equipped weapon names. The crafting panel is responsive and supports touch placement. Placed defenses show a health bar; turrets also show remaining ammo boxes.

After syncing the latest source, re-run `studio/GenerateWeaponDefenseTemplates.luau` in Edit mode to refresh generated candy-fantasy weapon silhouettes. It preserves custom templates. Then run `studio/ValidateChocoChaosSetup.luau` and resolve BLOCK items before Play testing.

Source hardening: turret scans are throttled to 0.1 seconds; loot-granted weapons receive the validated combat attributes required by CombatService. No Play test or RBXL generation has been run.


The Survival HUD also displays active Speed, Jump, and Damage boost states. Boosts end when their duration expires or the boosted character dies; the server restores baseline movement values and clears the active flags. This remains source-only until Studio Play testing.


The defense placement zones remain invisible server-side bounds. During Crafting UI place/move mode, the client draws local translucent green floor markers and outlines over those bounds. The markers are removed when the action ends or the player exits the workshop/match; they do not change the server validation geometry.


The Hub inventory panel summarizes carried weapons and consumable counts. The boss bar has a constrained width for small screens. Turret health and ammo labels are vertically offset so they do not overlap.


## Final chocolate lobby and unified GUI integration — 2026-11-24

For the current lobby scene, apply the lobby passes in this exact order in Edit mode:

1. studio/Phase1BakeOrDieLobbyPass.luau
2. studio/Phase1LobbyLargeChocolateWallsAndPremiumPaths.luau
3. studio/Phase1QueuePadUpgrade.luau
4. studio/Phase1LobbyFacingAndQueuePass.luau
5. studio/Phase1ChocolateLobbyReadyPass.luau
6. studio/Phase1CinematicDetailPass.luau

The final 3D lobby pass keeps the single Premium Cocoa Stone Footpaths network and removes the old path folders / detached wheel spur. It adds the physical prize wheel inside Daily Spin Pavilion, three live 10-row leaderboard boards, building interaction prompts, and the welcome sign. It moves LobbySpawn to (900, 1.5, -270), inside the continuous south chocolate wall. This replaces the previous outside spawn position.

Then sync the entire src tree with default.project.json. ChocoChaosHubGui is the single lobby UI. The old ChocoChaosCharacterShop and ChocoChaosDailySpin LocalScripts are retired no-op compatibility files; do not re-enable their former duplicate windows. ChocoChaosHud is a retired no-op compatibility stub; its duplicate Match Cash / day-phase display is consolidated into ChocoChaosSurvivalHUD. Do not enable a second match HUD. ChocoChaosShop remains the match-only Healing Shop / Weapon Armory UI.

Run studio/ValidateChocolateLobbyReady.luau and studio/ValidateChocoChaosReadiness.luau in Edit mode after source sync. The new lobby validator checks the interior spawn, 3D welcome sign, one path network, queue pads, physical wheel, live leaderboard boards, and source-mapped scripts.

Do not run BuildPhase1.luau, Phase1LobbyReadyPass.luau, or Phase1LobbyChocolateBorderPass.luau on the current saved scene. Do not delete CHOCO_CHAOS.rbxl; it remains the only tracked place checkpoint.

The 8-slice wheel UI is present, but DailySpinConfig.Rewards is empty and Daily Spin remains disabled until the owner approves a reward table. It does not award Choco Coins or permanent cosmetics. Character Shop purchases remain disabled until character prices and valid character rigs are configured.

Source and Studio scripts are ready for owner-side integration, but they are not yet applied to the saved RBXL. The structural validator is read-only; Play-mode checks for proximity prompts, touch queueing, controller navigation, MemoryStore cooldown and animation are still required.


The current HubGui provides 3D medal/coin stat cards, 3D leaderboard row badges, medical/potion/candy-tool inventory previews and a 3D settings emblem. The 100-item chocolate catalogue pages through ten 3D models at a time. Shop and character rows use compact icon / action layouts at narrow viewport widths.


## Final high-detail asset pass — 2026-11-24

After syncing the source tree and applying the base generators, run `studio/Phase1UltimateAssetRealismPass.luau` after the existing Premium and Cinematic model polish passes. It upgrades chocolates, healing pickups, character/customer/creature rigs, fictional candy props, production mixer/scrapper stations, the Town Scrapper, Crafting Table, bakery mixer/oven, salvage furniture, carry tools, chests and defenses.

Recommended order: sync source; run the existing chocolate, creature, customer, carry/salvage and fantasy prop generators as needed; ensure the current Town/Chocolate Shop/Lobby construction passes are already installed; run `PolishChocoChaos3DAssetModels` and `PolishWeaponDefenseVisuals`; run `Phase1PremiumVisualPass`; run `Phase1CinematicDetailPass`; run `Phase1UltimateAssetRealismPass`; then run the read-only `ValidateChocoChaos3DAssets` validator. Inspect all model groups in close-up before release.

Do not run `BuildPhase1.luau` on the existing saved scene. The ultimate pass adds only its own detail folders and non-collidable visuals; it does not modify game balance or original map geometry. The result is high-detail stylized 3D built from Roblox geometry and materials, not bespoke photoreal meshes or PBR texture maps.

## Second-stage 3D craftsmanship finish

After studio/Phase1UltimateAssetRealismPass.luau has completed, run:

1. studio/Phase1PhotorealCraftsmanshipPass.luau — adds the second geometry/detail layer to chocolate, healing/supply models, all generated rigs, candy-fantasy props, carry gear, salvage furniture, defenses, workshop machines, bakery fixtures, Crafting Table and Town Scrapper.
2. studio/ValidateChocoChaosCraftsmanship.luau — read-only coverage and interaction-safety validator.

This pass is rerunnable and only owns its ChocoChaosCraftsmanshipOwner folders. It does not change existing hitboxes, prompts, collisions, weapon values, recipes, rewards, inventory, map layout or the saved RBXL checkpoint. It uses native Roblox geometry and materials; it does not create imported photoreal meshes or PBR textures. Visually inspect each family in Studio before Play testing.

## Town expansion and grand gate

Apply after the existing town passes have populated the current houses, ground, walls, main road and Town Heart:

1. studio/Phase1FootprintWallAndLandmarkPass.luau (only if the current saved place still needs the expanded base footprint).
2. studio/Phase1ExpandedHomesPass.luau and studio/Phase1TownHeartHomesRoadPass.luau (only if the corresponding house rings are not already present).
3. studio/Phase1TownLobbyRealismPass.luau (only if the existing home/streetscape/Town Heart detail pass has not yet been applied).
4. studio/Phase1TownExpansionAndGrandGatePass.luau.
5. studio/ValidateChocoChaosTownExpansion.luau.

The new pass expands to 40 homes, widens the existing Main Road to 54 studs, adds a crosswalk / curb / street furniture, rebuilds the multi-tier Town Heart plaza, and enlarges the southern open gate to a 136-stud wall opening (with more than 100 studs of clear passage between its posts). Do not add a closed door across the center of the gate. The new details are separate and rerunnable; the Town Heart model and its gameplay health/upgrade behavior are not replaced.

Do not rerun BuildPhase1.luau or the old lobby border scripts on the current saved place. Keep the continuous chocolate lobby wall and its existing separate lobby map intact.

## Zombie presentation and carry equipment system — 2026-11-24

Sync the updated `src` tree through `default.project.json`. In Studio Edit mode:

1. Run `studio/GenerateCreatureRigTemplates.luau` if the current zombie/boss rig templates are missing or out of date.
2. Run `studio/ConfigureCreaturePresentationProfiles.luau` to assign Walker / Runner / Heavy / Crawler / Exploder / Boss presentation profiles and default Vacuum eligibility.
3. Run `studio/GenerateCarryAndSalvageModels.luau` if ServerStorage does not already contain the `Starter Sack` and `Vacuum Bag` Tools with Handles.
4. Run `studio/ValidateZombieAndBagSystems.luau` in Edit mode.

The source implementation adds separate 6-slot Starter Sack storage (12-unit stack cap), a 15-capture Vacuum Bag, a bag-management HUD, server-side capture/release validation, zombie spawn reveals, procedural movement/action fallback animation and an attack wind-up before the server hit check. The existing six hand slots remain separate from the Starter Sack.

Do not invent combat balance or wave schedules. Each template selected for live spawning must have approved `MaxHealth`, `MoveSpeed`, `AttackDamage`, `AttackRange` and `AttackCooldown` values. `ZombieWaveConfig.Waves` remains empty until day/difficulty entries are approved. The Vacuum Bag is a separate equipment item; an acquisition source must explicitly grant `{Type="Equipment", Id="VacuumBag"}` through an owner-approved loot table or future approved shop price. No default loot chance or price was added.

Animation IDs in PresentationConfig remain blank, so the new zombie presentation uses procedural fallbacks. Studio Edit-mode checks and multiplayer Play-mode testing are still required. This source-only change does not edit `CHOCO_CHAOS.rbxl`.



## Town interior and shop craftsmanship pass

After the existing town/home and shop interaction passes, run `studio/Phase1TownInteriorsAndShopCraftsmanshipPass.luau` in Edit mode. It builds detailed cutaway interiors for the NPC homes and the Gun and Weapons / Healing shops, while adding trim-only details to the existing Chocolate Shop production fixtures. It hides the original solid `House Volume` and shop `Main Volume` blocks but keeps them as references, replacing their visible mass with walk-in room shell parts under an owned, rerunnable detail folder. It does not delete or replace gameplay prompts, loot locations, service stations, shop systems or map placements.

Inspect every house/shop from outside and inside after applying the pass. Confirm that the new walls/floors do not block doors, loot prompts, customer/production interactions or player routes. The script is source-only until executed in Roblox Studio; do not claim the saved place has changed until it is saved from Studio. Do not enter Play mode or replace the saved RBXL as part of this visual-only pass.


## Current authoritative source state — 2026-11-27

This section supersedes earlier descriptions in this file where they conflict with the current repository source.

- The latest source is committed on main; it is not yet merged into the tracked CHOCO_CHAOS.rbxl. The tracked RBXL's last recorded change is 2026-11-22, while source hardening continued through 2026-11-27. Do not treat the RBXL as current.
- The current weapon roster and shop catalog contain 20 matching identities. Weapon stats/prices are draft; shop, combat, and loot weapon paths remain disabled until the owner approves them.
- Consumable effects/prices, defense recipes/stats, loot rewards, and Daily Spin rewards are fail-closed. Loot tables are empty; no reward should be invented to make the validator pass.
- NPC shopper pacing is configured at 22 seconds with at most 3 active shoppers. Chocolate sale prices and production recipes/yields remain unapproved.
- The approved wallet contract is: NPC sales earn temporary Match Shop Cash only; permanent Choco Coins are awarded only at match end, exactly 1 per full completed in-game day survived on defeat or Day 333 victory. Character Shop spends persistent Choco Coins. Match Healing/Weapon shops, Town Heart upgrades, and defense repairs spend temporary Match Shop Cash. Zombie kills, loot, and Daily Spin do not grant currency.
- Approved persistent profile fields are ChocoCoins, PurchasedCharacters, and BestDaysSurvived. Match-only resources, Match Shop Cash, consumables, Sack/Vacuum Bag contents, captured creatures, and purchased match weapons remain temporary.
- Same-reserved-server rejoin now restores server-retained carry inventory, Sack contents, Vacuum Bag captures/cooldowns, consumable counts, and purchased match weapons. Full match snapshot restoration after a server restart is not implemented.
- Before release, source must be synced into the existing map without replacing its Workspace geometry; generated templates/passes must be applied and inspected in Studio Edit mode; the readiness validator must run; then owner-authorized Play/multiplayer/DataStore/Teleport tests are still required.
- Do not overwrite the tracked RBXL or start Play mode without the owner's explicit authorization.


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


## Daily Spin implementation-readiness gate — 2026-11-27

- Added a separate DailySpinConfig.GrantImplementationReady flag, currently false. Daily Spin now requires both owner balance approval and a completed reward-grant implementation before status can become ready or a spin can consume cooldown.
- This reflects the current source truth: grantReward remains a fail-closed stub and no supported non-currency wheel reward has been implemented/approved. The readiness validator reports this separately rather than treating a populated reward table alone as proof of readiness.
- No reward type, amount, cooldown, or currency source was invented. Static source inspection only; no wheel, DataStore, Studio, or Play test was run.
