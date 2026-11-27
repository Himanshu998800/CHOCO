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
