# Bugs and Blockers

## Current blockers
- The project contains a saved binary `.rbxl` checkpoint, but the latest live Studio scene (expanded town, compact 320×280 lobby, chocolate border walls, four queue pads, anchored lobby character displays, 16 homes, heart plaza, 100 chocolate designs, 16 weapon models, static lobby exhibits, and 14 creature concepts) is unsaved. A text-based `.rbxlx` copy is not available yet. Studio MCP exposes no save-to-file operation; the current place must be saved from Studio.
- Three AI model-generation jobs (Mint Frost Ripper, White Chocolate Phantom, Choco Dragon) failed because the asset datamodel was unreachable. Hand-built static part models were added for those concepts instead.
- The four-pad touch queue and dynamic invisible queue walls have been authored in `ServerScriptService.ChocoChaosLobbyQueueService` but have not been playtested, as requested. Queue-to-map teleporting is still unwired.

## Known bugs
- No gameplay test or playtest has been run; deferred as requested.


## Additional Phase 1 application blockers — 2026-11-22

- The latest queue, town-polish, shop-door, and HUD updates are authored in repository source but have not been executed in Roblox Studio. This session has GitHub repository access but no connected Roblox Studio scene/save tool.
- Run the two Phase 1 passes in Edit mode and install the three runtime scripts using studio/PHASE1_UPDATE_INSTALL.md; then save the place from Studio. The committed CHOCO_CHAOS.rbxl remains the previous checkpoint until that save is performed and synchronized.
- The new queue countdown ends in a ready status only. Match teleport is intentionally not implemented until Phase 2.
- Chocolate Collection and Inventory panels are navigation/UI shells with empty states. The production UI now supports free-form material combinations; the collection panel still needs its persistent collection data source.
- No Play test or gameplay test has been run, in keeping with the owner's instruction.


## Repository-first implementation blockers — 2026-11-22

- Matchmaking cannot launch until Matchmaking.MatchPlaceId is set to the separate match PlaceId. The current value is intentionally 0 and the service fails closed.
- The new source tree must be merged into the existing map by Codex. A code-only Rojo build does not contain the existing Workspace map and must not replace the known-good .rbxl.
- DataStore session locking, profile saving, OrderedDataStore leaderboards, matchmaking teleport behavior, and day/night progression have not been runtime-tested.
- Source foundations now exist for zombie AI, Town Heart damage, loot, production/sales, crafting/defenses, healing/weapon purchases, and rejoin. They remain incomplete as playable systems because required configs, rigged assets, placement zones, place IDs, and match settlement values are missing; none have been runtime-tested.
- The previous Studio queue script is deprecated. Do not install it alongside src/server/Services/MatchmakingService.luau.


## Survival AI source blockers — 2026-11-22

- ZombieService is implemented as a data-driven AI engine, but ZombieWaveConfig is intentionally empty because wave counts, spawn schedule, boss order, and balance values have not been approved.
- ServerStorage.ChocoChaosZombieTemplates must contain combat-ready rig models with Humanoid, HumanoidRootPart/PrimaryPart, MaxHealth, MoveSpeed, AttackDamage, AttackRange, and AttackCooldown attributes. Existing static display concepts are not automatically valid combat rigs.
- Town Heart damage requires an approved Health attribute. Defensive structures must expose a Health attribute before zombies can damage them.
- Zombie kills only credit a player when the future weapon/combat system sets LastDamagerUserId on the zombie.


## Production / shop / rejoin blockers — 2026-11-22

- Matchmaking still requires a valid separate MatchPlaceId. Match server reservations and MemoryStore rejoin sessions cannot be runtime-verified until the place is configured and API services are enabled.
- Rejoin works only while the original reserved server process is alive. Match resources, stock, match coins, day/phase, and production state are not snapshotted/restored after a server process restart.
- ChocolateRecipeConfig has empty CreatureProcessing and SaleCoins maps. MixOutputCount is 1; there are no recipe definitions or unlocks. Creature material yields and chocolate sale prices remain unconfigured. Existing zombie templates also need DropItemId and DropCount attributes.
- Automatic NPC stock purchases are disabled until CustomerConfig and SaleCoins are configured and a customer rig is supplied. PayoutBaseMode is resolved as GrossPerPlayer.
- ShopCatalog is empty. Healing item prices/effects, weapon prices, weapon Tool assets, and the 16-item weapon catalog are not configured. Purchase handlers are present but correctly reject unconfigured items.
- No loot system, defense crafting/placement/repair system, full combat weapon scripts, NPC customer visuals, match reward settlement, defeat/revive flow, or full save/release flow is complete.
- None of the new production, shop, rejoin, persistence, matchmaking, or zombie systems have been runtime-tested.


## Combat and defense blockers — 2026-11-22

- Weapon combat requires Tools in ServerStorage.ChocoChaosWeaponTools with approved Damage, Range, and FireRate attributes. The weapon catalog and Tool assets are not configured.
- DefenseConfig is empty. Crafting recipes, material costs, max health, repair costs, repair prices, and template names remain unapproved/unconfigured.
- Defense crafting requires a physical Town.Crafting Table. Placement requires Town.DefensePlacementZones with authored zone parts and ServerStorage.ChocoChaosDefenseTemplates with matching models.
- Turrets require configured IsTurret recipes and Damage/Range/FireRate attributes. The service loads exactly 200 team AmmoBoxes and consumes one per shot.
- Combat and turret AI are source-only and have not been tested in Roblox Studio.


## Loot blockers — 2026-11-22

- LootConfig is empty. House/chest reward tables, resource quantities, weighted chances, healing values, and weapon rewards need approved data before searches grant loot.
- A Rare Chests folder and chest placement/spawn pass do not exist yet. The service supports that folder when it is authored.
- Home prompts are source-authored but not applied to the live Studio scene or runtime-tested.


## Character / daily-spin blockers — 2026-11-22

- CharacterCatalog has no prices, and ServerStorage.ChocoChaosCharacterTemplates does not yet contain rigged Chocoman/Chocogolem models. Character purchases and avatar replacement therefore remain unavailable.
- Character selection is not persisted; purchased character IDs and Choco Coins are the only approved profile fields. On a new session, the first owned character is selected by default.
- DailySpinConfig has no reward entries. The 24-hour MemoryStore cooldown and weighted reward handler are authored but cannot grant anything until rewards are approved.
- MemoryStore cooldown and character avatar replacement have not been runtime-tested.


## Integration findings — 2026-11-22

- Runtime matchmaking had been treating all four pads as four-player queues. It is now aligned to Solo/Duo/Trio/Squad capacities 1/2/3/4 and a 20-second countdown. Match PlaceId is still zero, so launch remains disabled.
- Chocolate production station lookup now targets the main Chocolate Shop interior fixtures. The Studio pass must be applied to create the exact named station parts before production interactions can work.
- Crafting Table is now included in the town visual pass. DefensePlacementZones exists but is empty, so placement remains disabled until legal zones are authored.


## Leaderboard display blocker — 2026-11-22

- The live leaderboard board service is authored and wired into the lobby bootstrap, but the updated Phase1LobbyCollectionsPass must be applied so the physical board models use the exact three configured names and row slots.
- OrderedDataStore read/write behavior and player-name lookups have not been runtime-tested in a published Roblox experience with API services enabled.


## Currency consistency — 2026-11-22

- Production sales, loot, Daily Spin rewards, character purchases, and match shops now use the persistent profile Choco Coins wallet. Lifetime-earned totals are recorded centrally by PlayerDataService on grants; refunds are excluded.
- This flow depends on profile loading and DataStore availability. It has not been runtime-tested.

- Defense repair prices remain unconfigured; once configured, the repair handler uses persistent Choco Coins and refunds consumed materials if payment fails.


## NPC customer blocker — 2026-11-22

- NPCShopperService is authored, but CustomerConfig has no template name, spawn interval, or active-customer cap. ServerStorage.ChocoChaosCustomerTemplates also needs a rigged customer model.
- The Chocolate Shop pass creates the spawn/checkout points, but the pass must be applied to the generated place. Sales also require approved chocolate sale prices.


## Boss system blockers — 2026-11-22

- BossService is wired to NightStarted and Day 333, but BossConfig has no boss schedule or FinalBossId.
- ServerStorage.ChocoChaosBossTemplates has no approved boss rigs. Each rig needs HumanoidRootPart, Humanoid, MaxHealth, MoveSpeed, AttackDamage, AttackRange, and AttackCooldown attributes.
- BossService and the extended ZombieService have not been runtime-tested.


## Creature content blockers — 2026-11-22

- The 45 zombie and 33 boss candidate names are now structured in roster configs, but the remaining visual models and rigged ServerStorage templates are not complete.
- ZombieWaveConfig and BossConfig still have no schedules or gameplay stats. BossService therefore has no boss to spawn until boss templates and schedule data are supplied.


## Weapon content blocker — 2026-11-22

- The exact 16 names are captured in WeaponRosterConfig, but no complete set of 16 weapon Tool templates, approved prices, or Damage/Range/FireRate attributes is present. ShopCatalog.Weapons remains empty, so weapon purchases are correctly unavailable.

- The updated lobby collections pass must be rerun during Codex RBXL generation so its static weapon display captions use the exact owner-provided names.

- NPC sale payout interpretation is now resolved as GrossPerPlayer. Remaining sales blockers are chocolate SaleCoins values, customer spawn configuration, and the customer rig.


## Critical source audit fixes — 2026-11-22

- Fixed BossService initialization in Bootstrap.server.luau. Before this fix, the service was required but never subscribed to DayNightService.NightStarted, preventing scheduled boss spawns.
- Fixed the Day 333 final boss comparison to use GameConfig.Survival.MaximumDay. The previous lookup used a nonexistent top-level GameConfig.MaximumDay.
- Fixed ShopService.PurchaseWeapon to spend the persistent Choco Coins profile wallet, matching the approved wallet contract. It previously spent MatchState.MatchCoins, which was not credited by the current approved reward flow.
- These fixes have not been runtime-tested. Keep test/play mode deferred until the owner asks.


## Additional full-game source blockers — 2026-11-22

- studio/GenerateCreatureRigTemplates.luau is authored but not yet executed. ServerStorage still needs generated rig folders before NPC customers, characters, zombies, and bosses can use those templates.
- Generated rigs intentionally omit gameplay attributes. ZombieWaveConfig, BossConfig, creature drop attributes, and combat values remain unconfigured; waves and bosses must remain disabled until approved values are supplied.
- Town Heart now uses the owner-confirmed 100 starting HP and 1,000 maximum HP. Its upgrade prompt remains disabled until UpgradeAmount and UpgradeCost are approved.
- CustomerConfig names the generated Chocolate Customer template, but SpawnIntervalSeconds and MaxActiveCustomers remain unset.
- CharacterCatalog prices remain unset. Generated character templates must be created in ServerStorage before character appearance replacement can be used.
- Chocolate recipes/yields/sale prices, loot tables, healing and weapon catalog values, defense recipes/stats/placement zones, Daily Spin rewards, and separate place IDs remain outstanding.
- No runtime or Play testing has been performed.


## Weapon and defense asset blocker — 2026-11-22

- studio/GenerateWeaponDefenseTemplates.luau is authored but not executed. ServerStorage still needs the 16 generated weapon Tools and five defense Models.
- The generated templates have no combat or economy attributes. ShopCatalog and DefenseConfig remain empty until approved prices, weapon Damage/Range/FireRate, defense MaxHealth, crafting costs, repair costs, and turret stats are supplied.
- No combat or defense gameplay test has been run.


## Match-end and return blocker — 2026-11-22

- Match-end UI and the server-side return-to-lobby handler are now source-authored.
- Matchmaking.LobbyPlaceId remains 0, so the return button correctly reports that lobby teleport is not configured. A valid Lobby PlaceId is still required.
- Win/loss settlement rewards remain unimplemented because the exact retention/reward amounts and revive rules are not approved.
- Teleport behavior has not been runtime-tested.


## Static readiness tooling — 2026-11-22

- Added studio/ValidateChocoChaosReadiness.luau to report missing runtime source, map structures, ServerStorage templates, gameplay config values, and PlaceIds.
- This is a read-only Edit-mode audit, not a gameplay test. It has not been run, so the current blocker count is not yet measured.


# Current blocker refresh — 2026-11-27 (supersedes historical entries above)

## Source fixes since 2026-11-22
- 20 weapon roster/catalog IDs are aligned; the old 16-weapon count is obsolete.
- CustomerConfig pacing is set to 22 seconds and maximum 3 active customers; sale prices, recipe/material values, and customer rig integration remain outstanding.
- Town Heart service now resolves the BasePart inside the Folder created by the map generator. Studio validation is still outstanding.
- Same-server rejoin restores match carry inventory, Sack contents, Vacuum Bag captures/cooldowns, consumable counts, and purchased match weapons. Cross-server/server-restart snapshot restore is not implemented.
- Draft weapon/shop/consumable/defense values are explicitly fail-closed behind approval flags. Loot and Daily Spin reward tables remain empty.

## Current release blockers
- Matchmaking MatchPlaceId and LobbyPlaceId remain 0; public matchmaking/return-to-lobby cannot be verified.
- ZombieWaveConfig.Waves and BossConfig schedules remain empty; no live zombie/boss combat balance is approved.
- Chocolate production recipes, material yields, sale prices, and NPC customer rig integration remain incomplete.
- Shop weapon/healing prices and combat/effect balance remain unapproved; all related purchase/use/damage paths are disabled until approval.
- Defense recipes, placement zones, health/damage/repair values remain draft and disabled.
- LootConfig, SalvageConfig yields, and DailySpinConfig.Rewards remain empty/disabled pending owner-approved rewards.
- CharacterCatalog prices/valid character rigs and Town Heart upgrade increment/cost remain missing.
- Animation IDs and authored action clips remain incomplete.
- CHOCO_CHAOS.rbxl was last committed on 2026-11-22; current source is not synced into the saved place. The Studio-only passes, source sync, visual inspection, read-only validator, Play tests, multiplayer, DataStore/OrderedDataStore, MemoryStore and Teleport tests remain outstanding.


## Saved-place source-version contract check — 2026-11-27

- Extended ValidateChocoChaosReadiness to require the current MatchStateService rejoin API: PlayerJoined signal, AddPlayerWeapon, and GetPlayerWeapons. This catches a saved place that contains the expected service name but still has the older pre-rejoin source snapshot.
- The validator uses pcall(require) in Edit mode and reports a blocker if the module is missing, outdated, or cannot load. It is still a read-only structural/source-contract check, not a Play test or proof that teleport/inventory restoration works at runtime.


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


## Combat support, loot, and ambient presentation audit — 2026-11-29

- Reviewed TurretService, SpikeService, LootService, BossService, CitizenService, DayNightService, customer/resident client presentation, and the main lobby hub UI.
- Confirmed turret and spike damage loops are disabled while DefenseConfig.BalanceApproved is false; turret ammunition is consumed only after a valid target is found and damaged. The loops use bounded scan intervals and clean up stale per-model cooldown state.
- Confirmed loot prompts are not created while LootConfig is unapproved or a table has no entries. Searches validate active match membership, proximity, model presence, and one-time location claims; failed grants release the claim. Weapon loot is gated by WeaponRoster approval and records match weapon ownership before delivery with rollback on failure.
- Confirmed boss spawning is gated by BossConfig approval and configured schedule/template entries; current empty schedules do not silently spawn placeholder bosses. Day/night milestones remain 5-day blood moons and 10-day boss nights, with the Day 333 end boundary.
- Confirmed resident and customer presentation is cosmetic-only, exits early when the Town hierarchy is absent, and cleans up per-model animation state when models are removed. Actual pathing, animation quality, and performance still require Studio observation.
- Fixed the concrete duplicate match status UI in commit c5dee1d: ChocoChaosHud is now a no-op compatibility stub, SurvivalHUD is the single active match status/health/hotbar UI, and the read-only validator/install guide reflect that ownership.
- No combat, loot, wave, reward, or economy values were enabled or changed. Static review only; no Luau parse, Studio sync, Play test, DataStore/MemoryStore, or multiplayer test was performed.


## Client/server contract audit — 2026-11-29

- Reviewed the client/server remote contracts for queue state/difficulty/leave/control, match result/return, inventory, shop, crafting/defense, chocolate production, loot feedback, and rejoin. No missing server declaration or mismatched remote name was confirmed in these paths.
- Matchmaking's developer-generated GUID assigned to TeleportOptions.ReservedServerId is consistent with current Roblox Creator Hub guidance; the same ID is stored for the rejoin session. This is a static API-contract check, not a live teleport verification.
- Ordinary zombie nameplates skip boss-tagged models; the separate boss HUD is responsible for boss health display. Runtime concurrency and visual behavior remain unverified.
- No new confirmed source bug was found in this pass. All existing release blockers remain, especially separate PlaceIds, authored assets/configuration, Studio source sync, saved-place validation, and live service/gameplay tests.


## Readiness validator stale HUD assertion — fixed 2026-11-29

- `studio/ValidateChocolateLobbyReady.luau` previously required the retired `ChocoChaosHud` compatibility stub. Since the active match interface is `ChocoChaosSurvivalHUD`, this could incorrectly accept a place with no active match HUD.
- Updated the assertion to require `ChocoChaosSurvivalHUD`. Confirm the validator passes in Studio after syncing the latest source.


## Queue panel ownership consistency — fixed 2026-11-29

- The lobby readiness validator incorrectly required a physical Queue Status Sign with a LeaveQueuePrompt, even though the current queue UX places Start, Cancel, and Leave in the on-screen queue panel. Removed that obsolete physical-sign/leave-prompt requirement while retaining checks for the touch-enabled pad, join plate, JoinQueuePrompt, and correct queue mode.
- Updated the lobby hub's How to Play text to direct players to the on-screen LEAVE QUEUE control instead of a physical Leave Queue prompt.
- MatchmakingService still supports both touch-to-join and a validated JoinQueuePrompt on the join plate; only the obsolete physical leave control was removed from the readiness contract.
- This is a source/documentation consistency fix. It does not alter queue gameplay, pads, countdowns, or the saved Roblox place. Studio sync and structural/runtime verification remain outstanding.


## Project-note queue contract cleanup — 2026-11-29

- Corrected two older project-note paragraphs that still described a join-triggered countdown, a physical Leave Queue ProximityPrompt, and a 30-second/four-player queue. The current source contract is Solo/Duo/Trio/Squad capacities 1/2/3/4, a host-started 20-second countdown, and screen-GUI Start/Cancel/Leave controls.
- The accessible Join Queue prompt on each join plate remains supported alongside touch-to-join; only the physical leave prompt/status sign is obsolete.
- No runtime behavior changed. This documentation-only correction aligns the project handoff notes with MatchmakingService, GameConfig, and the current queue UI.


## Pending teleport queue isolation — fixed 2026-11-29

- Found a matchmaking race: after TeleportAsync returns successfully, the lobby clears normal queue membership while it waits for each player's transfer result. A player who remained in the lobby could touch a different pad during that pending window and join a second queue before the first launch was resolved.
- Updated MatchmakingService.addPlayer to reject new queue admission while that player is still marked pending in a launch record. The existing resolution path clears the pending marker before re-adding a player after a confirmed/timeout failure, so legitimate retry-to-queue behavior remains available.
- This guard is server-side and does not change the 20-second queue countdown, party capacities, difficulty selection, or teleport destination. Static source review only; Roblox TeleportService timing and multi-client behavior still require Studio testing.
