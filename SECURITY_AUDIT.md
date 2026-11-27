# CHOCO CHAOS — Security and Release Audit

**Last updated:** 2026-11-27  
**Branch:** `main`  
**Review type:** Static source and configuration review only  
**Release status:** BLOCKED — not runtime verified

## Status definitions

- **Source reviewed:** inspected statically; this is not proof of runtime correctness.
- **Generated:** an Edit-mode Studio generator has been run and its output inspected.
- **Integrated:** the generated/source content is present in the saved `CHOCO_CHAOS.rbxl`.
- **Runtime verified:** tested in Roblox Studio/Play or a published test place with the required services enabled.

Never treat these states as interchangeable.

## Static checks completed or recently hardened

| Area | Static finding / protection | Status |
|---|---|---|
| Match state and wallet | Participant checks; party sale payout validates every recipient before changing balances | Source reviewed |
| Combat | Server checks match membership, equipped tool, tool attributes, cadence, server raycast and zombie target | Source reviewed; runtime untested |
| Shop | Match membership, living character, proximity, item/template and price checks; weapon prepared before cash is charged | Source reviewed; draft prices remain blocked for release |
| Consumables | Match membership, item definition, stack, use lock, and revive target UserId validation | Source reviewed; draft effects remain blocked for release |
| Defenses | Participant, model ownership/container, crafting-table proximity, placement bounds and resource checks; turret ammo state now finite/non-negative/integer | Source reviewed; draft balance remains blocked for release |
| Loot | Match membership, target Model validation, once-per-location state and reward rollback | Source reviewed; reward tables need final approval |
| NPC customers | Match-state and spawn/checkout BasePart validation; owner-approved 22-second interval and 3-customer cap | Source reviewed; rig/Studio integration and sale economy remain unverified |
| Salvage / scrapper | Connected-player, participant, target and inventory validation; partial team-resource credit is rolled back before carried items are restored | Source reviewed |
| Carry / Vacuum Bag | Connected-player and active-participant checks; finite release slot/position validation; per-player failed-attempt and dropped-pickup throttles | Source reviewed; asset/runtime unverified |
| Persistence | Profile session ownership, load-disconnect race handling, guarded save/release and autosave paths | Source reviewed; live DataStore behavior untested |
| Matchmaking / rejoin | Queue membership and movement guards; session creation/presence validation and rejoin checks | Source reviewed; live MemoryStore/Teleport behavior untested |
| Daily Spin | Permanent Choco Coin rewards disabled; no non-currency reward is configured or approved | Intentionally paused |

## Release blockers

1. **Place routing:** `GameConfig.Matchmaking.MatchPlaceId` and `LobbyPlaceId` are both `0`. Cross-place match launch and return-to-lobby cannot be considered ready.
2. **Zombie waves:** `ZombieWaveConfig.Waves` is empty. No approved day/difficulty wave schedule exists.
3. **Boss encounters:** `BossConfig.Bosses`, `BossesByDay`, and `FinalBossId` are empty. Boss rigs, stats, abilities, and schedules are not release-ready.
4. **Loot, salvage and customer completion:** Loot reward tables and salvage yields are intentionally empty pending approved weights/amounts. Customer pacing is approved at 22 seconds and a maximum of 3 shoppers, but sale prices/stock and the saved-place customer rig are still missing.
5. **Chocolate production economy:** `ChocolateRecipeConfig.CreatureProcessing` and `SaleCoins` are empty. Creature processing and customer sale payouts cannot complete end-to-end.
6. **Draft balance:** `ShopCatalog`, `ConsumableConfig`, `DefenseConfig`, and `WeaponRosterConfig` explicitly label their current values as draft and require owner balance review. Do not treat those prices, effects, costs, damage, ranges, health, or cooldowns as approved release balance.
7. **Town Heart upgrades:** `UpgradeAmount` and `UpgradeCost` are unset.
8. **Character shop:** character prices are unset; matching rig templates must exist in ServerStorage and be verified in the saved place.
9. **Daily Spin:** paused until a non-currency reward is explicitly approved. Permanent Choco Coins remain match-end-only.
10. **Studio assets:** generator/polish passes have not been confirmed as executed and visually inspected. Source scripts do not prove that 45 zombie rigs, 33 boss rigs, 100 chocolate models, weapons, defenses, customer rigs, carry tools, or town/lobby details exist in the saved place.
11. **Saved place:** GitHub source edits do not update the binary `CHOCO_CHAOS.rbxl`. Source-to-place merge and final saved-place verification remain outstanding.
12. **Runtime services:** DataStore, OrderedDataStore, MemoryStore, reserved-server teleport, NPC pathfinding, combat, production, shops, and multiplayer behavior have not been live-tested.
13. **Full security audit:** every RemoteEvent/RemoteFunction and server entry point still needs a complete endpoint-by-endpoint review, including rate limits, duplicate requests, transaction boundaries, cleanup, and service-failure paths. Anti-cheat detection and incident logging are not release-certified.

## Release checklist

- [x] Daily Spin cannot award permanent Choco Coins.
- [x] Scrapper partial-commit rollback prevents restoring carried materials while retaining a partial team-resource credit.
- [x] Turret loading rejects malformed ammunition state before charging team resources.
- [x] Revival validates client-supplied target UserIds before player lookup.
- [ ] Complete endpoint-by-endpoint remote and server-entry audit.
- [ ] Complete idempotency, rate-limit, transaction, and cleanup review.
- [ ] Approve all draft shop, consumable, weapon, defense, loot, wave, boss, and customer balance values.
- [ ] Configure both place IDs and verify reserved-server launch/return/rejoin.
- [ ] Execute Studio asset generation passes in Edit mode and inspect the resulting assets.
- [ ] Merge source into the existing place without replacing Workspace geometry.
- [ ] Run the read-only readiness audit in Studio when authorized.
- [ ] Obtain explicit authorization before Play, multiplayer, exploit-simulation, DataStore/MemoryStore live tests, or saved-place tests.
- [ ] Produce and inspect the final saved `.rbxl` after the preceding gates are satisfied.

## Recent source fixes

- 2026-11-27: Daily Spin currency rewards disabled pending approved non-currency rewards.
- 2026-11-27: Salvage/scrapper participant and input validation plus transactional rollback.
- 2026-11-27: Turret ammo state validation before consuming 200 team AmmoBoxes.
- 2026-11-27: Revival target UserId and character-root validation.

This audit is a living checklist, not a security certification or a claim that the game is ready.


## Additional rejoin hardening — 2026-11-27

- Session membership arrays are now checked for contiguous keys, unique positive whole-number IDs, 1–4 registered party members, and ActiveUserIds membership consistency before rejoin or presence updates.
- FindRejoinMatch now has a per-player two-second lookup throttle; both rejoin endpoints validate connected Player callers. Closed-session mapping cleanup fails safely on malformed membership data.
- Static only; live MemoryStore/Teleport behavior remains unverified.


## Rejoin validation follow-up — 2026-11-27

- Added an explicit type guard for the optional allowed-user list in the session-array validator and retained fail-closed checks for non-table ActiveUserIds values during both join and leave updates.
- This prevents malformed MemoryStore records from causing a table lookup exception or being silently normalized into an empty active-user list.
- Static source inspection only; live MemoryStore/Teleport tests remain deferred.


## Daily Spin status remote throttling — 2026-11-27

- Added a short per-player cache and request throttle to GetDailySpinStatus so repeated client calls cannot trigger unbounded MemoryStore reads.
- Successful reward grants invalidate the cached status, and player-removal cleanup clears throttle/cache state. Spin settlement and the 24-hour cooldown remain MemoryStore-authoritative.
- The feature remains paused because no non-currency reward has been approved. Static source inspection only; no MemoryStore or runtime tests were run.


## Weapon roster and shop consistency — 2026-11-27

- Reconciled the weapon catalog to 20 source entries: the exact 16 master-prompt names plus four later owner-approved fantasy additions. Removed only four undocumented extra entries; prices and combat values remain draft.
- ShopService omits catalog entries without valid matching roster combat stats. Studio tool generation and saved-place asset verification remain outstanding.
- Static source/config review only. No Studio, Play, combat, or saved-place tests were run.


## Economy configuration safety — 2026-11-27

- LootConfig default home/chest/ammo-crate rewards are empty; no invented reward weights or quantities are active.
- SalvageConfig.Items is empty; salvage prompts are only attached when a prop's ScrapId exists in an approved item config.
- Customer pacing is owner-approved at 22 seconds with up to 3 active shoppers; the service still needs approved sale prices/stock and the rig integrated into the saved place.
- These are explicit readiness blockers, not claims that the features are complete.



## Approved weapon and customer configuration correction — 2026-11-27

- Preserved the exact 16 master-prompt weapons and restored the four additional fantasy weapons explicitly approved in the 2026-11-22 project notes: Lollipop Hammer, Cocoa Scepter, Gumdrop Bow, and Marshmallow Blaster. Removed only four undocumented additions. The source roster and shop now contain 20 matching IDs.
- Updated both read-only Studio validators and the asset-generation guide to expect 20 weapon Tools.
- Restored owner-approved CustomerConfig pacing: one spawn attempt every 22 seconds, maximum 3 active customers. Customer purchases remain blocked by missing approved chocolate sale prices/stock and saved-place customer rig integration.
- Loot reward tables and salvage yields remain empty pending explicit approval; this preserves the project's no-invented-balance rule.
- Static consistency check confirms 20 roster IDs exactly match 20 shop weapon IDs. No Studio or Play tests were run.


## Validator consistency follow-up — 2026-11-27

- Updated the read-only readiness validator's exact weapon roster condition and combat-stat summary to 20, matching the 16 master-prompt weapons plus four approved fantasy additions.
- Customer pacing remains approved at 22 seconds / 3 active; loot and salvage yields remain unconfigured.



## Carry and Vacuum Bag remote hardening — 2026-11-27

- Vacuum capture/release attempts are throttled even when no target is found or a release point is blocked; successful-action cooldowns remain separate. The active-match and slot/teammate position checks fail closed.
- Dropped pickup creation is rate-limited per player and cleanup runs on match end/player removal. Lobby profile calls validate the connected Player and prompt panel names are bounded.
- Static only; no runtime or exploit simulation was run.


## Matchmaking remote throttling — 2026-11-27

- Difficulty selection, host queue control, and LeaveQueue now validate connected Player callers and apply per-player/per-action request throttles. Queue action strings are bounded; existing server-side host/capacity/difficulty checks remain authoritative.
- Static only; no queue or teleport runtime tests were run.


## Production and defense validation follow-up — 2026-11-27

- Production actions now fail closed on malformed match/participant state and bounded chocolate IDs; customer sale item IDs are validated before stock/payout processing.
- Defense proximity checks require a living character, valid BasePart root, and finite position/distance.
- Static only; runtime validation remains deferred.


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
