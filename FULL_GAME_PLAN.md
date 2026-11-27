# CHOCO CHAOS — Full Game Plan

**Last updated:** 2026-11-22  
**Current phase:** Phase 1 of 10 — Visual Foundation  
**Status:** Visual foundation is substantially built; Phase 1 is not signed off.  
**Current saved place:** `CHOCO_CHAOS.rbxl` (also mirrored at `Downloads/Place1.rbxl`).

## 1. Game goal

Build an original cooperative Roblox survival game where up to four players defend a chocolate town from chocolate-themed zombies. During each match, the team gathers resources, operates the town's chocolate production shop, sells chocolate to NPC customers, earns points/Choco Coins, buys healing from the Healing Shop and guns from the Gun and Weapons Shop, crafts defenses, and protects the Town Heart. The final survival goal is Day 333.

The game is PvE. Match progress is temporary. The currently approved permanent player data is purchased characters and lobby Choco Coins. Do not invent a permanent weapon collection, shop prices, healing amounts, recipes, or the Day 333 story.

## 2. What the owner asked for

### World and lobby

- Keep the lobby and match town in distinct physical locations. Do not join them on one baseplate. Separate Roblox Places and matchmaking teleporting are Phase 2 work.
- Make the lobby compact, enclosed, chocolate-themed, and easy to read. The current target is a 320 × 280-stud courtyard with no gate, no surrounding apron, and invisible collision bounds.
- Keep exactly four square matchmaking pads. Touching a pad should join it; the first player should activate invisible walls around that queue.
- The current focused lobby should contain one bakery, one Character Shop, one Daily Spin pavilion, the four pads, paved paths, and a few chocolate models. Avoid extra halls and unrelated builds.
- Keep lobby Chocolate Collection access as a compact UI/collection screen; do not add a separate hall while the owner wants only the three lobby buildings.
- Build a separate medium town with one permanently open entrance gate, a straight main road, the Chocolate Shop at the far end, the Town Heart near the middle, scattered NPC houses, and separate Gun and Weapons and Healing shops.
- Houses are loot locations. Do not add player homes or basements.

### Gameplay and economy

- Let the team run the Chocolate Shop by processing creature materials, manually mixing chocolates, and keeping the Stock Tables supplied. NPC customers automatically buy available stock.
- NPC chocolate sales earn temporary **Match Shop Cash** only. Permanent **Choco Coins** are awarded at match end at exactly 1 per full completed in-game day survived, on either defeat or Day 333 victory. Zombie kills, loot, and Daily Spin never grant currency.
- When injured, players can go to the Healing Shop and buy a healing item. Players can also buy weapons from the town Gun and Weapons Shop.
- Shop costs, healing strength, gun prices, and exact item behavior have not been approved. Leave these values open for design review; never invent them in code.
- Preserve the cooperative rules, party sale payout table, 10-minute day, zombie targeting, Blood Moon cadence, boss cadence, and Day 333 ending goal from the master prompt.

### Asset targets

- 100 chocolate designs.
- 45 zombie visual types and 33 boss visual types.
- Visual designs for the 16 named weapons in the master prompt. Keep the weapon name `SK12` as written.
- Original characters, creatures, buildings, machines, and UI. Do not copy Bake or Die assets. References can guide layout only.

## 3. What is built now

### Roblox place and map layout

- The saved place contains physically separate lobby and town areas in one Roblox Place. It is not yet split into separate Roblox Places.
- The lobby is 320 × 280 studs, uses 224 separate ground tiles, has invisible outer bounds, and has continuous 36-stud chocolate perimeter walls with no gate.
- The compact lobby has exactly four square queue pads, one Choco Bakery kiosk, one Character Shop, and one Daily Spin pavilion. All three buildings face the courtyard. A single premium paver path network connects the spawn, pads, and service buildings. Three small 3D chocolate models sit along the path.
- Static lobby character displays are anchored.
- The town is expanded with 16 furnished NPC houses, three town shops, a straight road, an open entrance gate, a Town Heart, surrounding landscape, and invisible bounds.

### Art and assets

- The 100-design chocolate catalog is preserved in `ServerStorage.ChocoChaosChocolateCatalog`; six samples are shown at the bakery counter.
- The project tracks 16 visual weapon designs. Their display group was removed from the compact lobby; confirm their current storage/location before Phase 1 sign-off.
- Eleven zombie concepts and three boss concepts are recorded in progress. The 45-zombie and 33-boss visual targets are incomplete.
- Chocoman and Chocogolem are character concepts. Static lobby display characters are anchored.

### Functionality and verification status

- The lobby queue service is authored and installed. It accepts touch on a square pad or its outer join plate, tracks up to four players per pad, activates invisible queue walls, updates the status sign, and provides a leave prompt.
- Queue behavior has not been play-tested. Match countdown, host/difficulty selection, separate match instances, teleporting, and rejoin handling are not implemented yet.
- The town shops, chocolate machines, customer purchases, injury healing purchases, and gun purchases are currently visual foundations. They do not yet provide functional inventory, currency, products, or NPC sales.
- No gameplay test has been run. The owner asked to defer testing until later.

## 4. Core match loop

1. **Queue and deploy:** Players use one of four lobby pads. Phase 2 will form a maximum-four-player match, select a host and difficulty, then teleport the group into a separate match Place.
2. **Prepare the town:** Players explore the town, gather materials from approved loot locations, and locate the chocolate, healing, and gun shops.
3. **Survive the day/night cycle:** The team prepares during the five-minute day and defends during the five-minute night. Zombies enter through the open gate and target players, defensive structures in their way, and the Town Heart.
4. **Collect and process:** Players defeat creatures and take their drops to the Creature/Zombie Scrapper. Processing a new creature automatically unlocks its associated recipe.
5. **Run the Chocolate Shop:** Players manually combine materials in the Chocolate Mixer, then place finished stock on the Chocolate Stock Tables. NPC customers automatically purchase available stock. Shop operation means the team makes and restocks product; no manual cashier system is specified.
6. **Earn Match Shop Cash:** NPC chocolate sales credit temporary cash using the approved party payout percentages. Do not mint currency from kills, loot, or other unapproved sources. Crafting resources remain team-shared where specified.
7. **Recover and arm:** Injured players can visit the Healing Shop and buy healing. Players can visit the Gun and Weapons Shop to buy a weapon. Exact prices and item effects await owner approval. Player weapon ammunition is unlimited under the master prompt.
8. **Build defenses:** Processed wood and metal feed the Crafting Table. The team builds, moves, repairs, and uses defenses around town while protecting the Town Heart.
9. **Advance or lose:** Repeat through escalating days, rare creature unlocks, Blood Moons every five days, and a different boss every ten days. Losing the Town Heart ends the match; surviving through Day 333 wins.
10. **Settle the match:** Award exactly 1 permanent Choco Coin per full completed in-game day survived, on defeat or Day 333 victory. Match Shop Cash, inventory, resources, and match progression reset; only approved profile fields persist.

## 5. Economy and shop rules

### Currency and payout

- Main currency in the master prompt: Choco Coins. The latest owner wording also says “points”; use Choco Coins as the working name for those points unless the owner explicitly requests a separate score.
- Each player has an individual wallet. Match resources for crafting are shared by the team; do not merge individual wallets.
- The approved payout per player for NPC chocolate sales is:

| Players in match | Sale payout per player |
|---:|---:|
| 1 | 100% |
| 2 | 75% |
| 3 | 60% |
| 4 | 50% |

- Apply this table exactly. Confirm the payout base if implementation requires interpreting whether the percentages apply to gross sale value or a per-player share; do not silently reinterpret them.
- Match coin sources include zombie kills, chests, NPC houses, chocolate sales, bosses, and progression.
- Permanent Choco Coins are saved. The approved settlement is exactly 1 Choco Coin per full completed day survived on both defeat and victory. Do not add separate win/loss multipliers or unapproved leave rewards.

### Chocolate Shop

- Start with exactly three facilities: Creature/Zombie Scrapper, manual Chocolate Mixer, and Chocolate Stock Tables.
- Creature types yield their approved materials. Recipes unlock on first processing; no blueprint hunt.
- Players operate a cooperative production loop by processing, mixing, and restocking. NPCs automatically take and buy stock.
- The conveyor and automatic mixer are later upgrades unlocked from the Crafting Table. Do not add them as starting facilities.
- Add the requested short showcase animation and “yum yum yum” sound on an NPC purchase during presentation/economy polish. Do not add them before the underlying purchase system exists.

### Healing Shop

- The shop is a separate town building. During a match, an injured player can buy healing there using match-earned points/Choco Coins.
- Purchase and health changes must be server-authoritative and validated against the player's wallet and current health.
- Healing item types, prices, healing amounts, inventory/consumable rules, stock limits, and use cooldowns are open decisions. Do not fabricate them.

### Gun and Weapons Shop

- The shop is separate from the Chocolate Shop and Healing Shop. During a match, players can spend match-earned points/Choco Coins to buy weapons there.
- Weapon list and visual identities follow the 16-item master prompt. Weapon purchases, ownership, prices, and any restrictions must be server-authoritative.
- Player ammunition is unlimited. Turrets still require 200 ammo boxes at once.
- The master prompt only saves purchased characters and lobby Choco Coins. Treat gun ownership as match-only unless the owner approves a permanent unlock system.

## 6. Ten sequential development phases

### Phase 1 — Visual Foundation *(current)*

Complete the lobby and town environment, four lobby pads, bakery, Character Shop, Daily Spin, Chocolate Shop, separate gun/healing shops, Town Heart, NPC houses, gate, road, player characters, zombie designs, and boss designs. Keep lobby and town physically apart and build clean 3D presentation. Complete the 100 chocolate, 45 zombie, 33 boss, and 16 weapon visual targets. No advanced gameplay implementation before the visual foundation is signed off.

**Already done:** saved Roblox place, separate physical lobby/town areas, current compact lobby, four square pads and queue service structure, bakery/Character Shop/Daily Spin, expanded enclosed town, 16 houses, three shop buildings, Town Heart, 100 chocolate models, character concepts, and initial zombie/boss concepts.  
**Remaining:** complete/review the 45/33 creature art targets, verify the 16 weapon design assets after the lobby exhibit removal, finish visual art sign-off, and confirm all maps/buildings meet the current layout.  
**Exit gate:** requested Phase 1 assets and visual checks are complete; owner reviews and approves moving on. Do not begin Phase 2 early.

### Phase 2 — Lobby Matchmaking

- Separate lobby and match into distinct Roblox Places.
- Keep four isolated queues, each capped at four players. Start a 30-second countdown after the first player joins.
- First player is Host and chooses Easy, Medium, Hard, or Insane. Transfer Host if they leave. Do not join a match after it begins.
- Route each pad to a distinct match instance and return all players safely when the match ends.
- On disconnect, offer rejoin or cancel. Rejoin remains open while the match exists and until it has been empty for five minutes; close it permanently after that period.
- Handle teleport failures, duplicate join requests, queue cleanup, and players who leave.

**Exit gate:** four-player queue, countdown, host/difficulty, isolated match launch, disconnect/rejoin rules, and safe return flow are implemented.

### Phase 3 — Town and World Systems

- Create the match state and team-shared resource interfaces.
- Implement house loot for wood, metal, other resources, and occasional uncommon chests with healing chocolate or a gun.
- Connect the gate, road, shops, Town Heart, loot locations, and legal defense placement areas to the match world.
- Preserve target rules: zombies do not attack NPC houses, the Chocolate Shop, or production machines. They target players, defensive structures in their way, and the Town Heart. Do not invent extra target types.
- Do not add player homes or basements.

**Exit gate:** players can navigate and use the town world objects and loot locations while the approved layout and targeting constraints remain intact.

### Phase 4 — Day/Night and Zombie Survival

- A game day is exactly ten minutes: five minutes day, five minutes night.
- Spawn zombies at night through the single open town gate. Kill remaining zombies at sunrise.
- Make zombies slightly stronger each day and unlock rare types only on owner-approved days.
- Blood Moon every five days strengthens normal zombies but never the boss.
- A different boss appears every ten days. Bosses grow stronger as progression advances and can coincide with a Blood Moon without receiving its buff.
- Every difficulty has the same Day 333 final goal. Do not invent final spawn schedules, health values, or multipliers.

**Exit gate:** clock, waves, target selection, sunrise cleanup, rare unlock hooks, Blood Moon, and boss cadence follow the approved rules.

### Phase 5 — Chocolate Production and NPC Sales

- Process defeated creatures through the single Creature/Zombie Scrapper; material yields follow approved creature data.
- Unlock a recipe automatically the first time a creature is processed.
- Let players review their collected chocolate types through the Chocolate Collection UI. No recipe list or recipe unlock state is maintained.
- Keep the Chocolate Mixer manual initially. Validate material combinations; do not silently change owner-approved recipes.
- Place finished chocolate on the Chocolate Stock Tables. NPC customers automatically purchase available stock.
- Award temporary Match Shop Cash for NPC sales using the exact approved 1/2/3/4 player payout table.
- Add protections against selling unavailable, duplicate, or already-purchased stock.
- The team is responsible for production and restocking; do not add cashier interactions unless the owner asks.
- Conveyor and automatic mixer are Crafting Table upgrades from Phase 6.

**Exit gate:** creature materials can become chocolate stock and NPC sales, with correct individual payouts and team production state.

### Phase 6 — Crafting and Defense

- Attach the Wood and Metal Scrapper to the Crafting Table and display processed shared resources in a visible meter.
- Craft Wooden Fence, Metal Fence, Spikes, Turret, and Advanced Turret.
- Let players place and move shared defenses around town. Fences have HP; repair costs both materials and money.
- A turret requires 200 ammo boxes at once. Player weapon ammo remains unlimited.
- Unlock the conveyor and automatic mixer here. Upgrade tiers and speed values await approval.

**Exit gate:** shared resources, crafting, placement, movement, repairs, ammo-box rule, and upgrades connect to the match loop.

### Phase 7 — Economy, Healing/Gun Shops, and Characters

- Use server-authoritative individual Choco Coin wallets. Persist only lobby Choco Coins and purchased characters. Match progress and purchased match items reset.
- Implement approved match earnings, tiny defeat retention, zero reward for leaving without rejoining, rejoin reward retention, and Day 333 victory reward.
- Implement Healing Shop purchase flow for injured players and Gun and Weapons Shop purchase flow. Validate wallet, stock/catalog, player state, and purchase duplication on the server. Use owner-approved prices/effects only.
- Characters are bought with lobby Choco Coins and can be changed only in the lobby. Do not stack abilities except explicitly approved teammate enchantments. Chocoman and Chocogolem are confirmed concepts; other ability designs need approval.
- Daily Spin resets individually 24 hours after a player's last spin; exact rewards are open.
- Implement defeat/revive choices only after the owner approves costs and conditions: restart, return to lobby, revive the full team, or revive only the payer.

**Exit gate:** secure wallet and purchase systems, healing and gun access, approved persistence, character selection, reward settlement, and unresolved economy values approved.

### Phase 8 — Presentation and UX Polish

- Complete readable HUD and shop, recipe, crafting, queue, injury/health, day/night, and match-end UI for desktop, mobile, and controller.
- Provide Chocolate Collection access from the lobby UI without adding a fourth lobby building.
- Add the “yum yum yum” audio and chocolate showcase animation after a successful NPC purchase.
- Refine character/zombie/boss animations, weapon presentation, map lighting, onboarding, accessibility, and sound cues.
- Remove placeholder buttons or text that imply unavailable behavior. Use original art; do not copy another game.

**Exit gate:** player-facing visuals communicate real game state and are consistent on supported devices.

### Phase 9 — Testing, Security, and Optimization

Gameplay testing is intentionally deferred until the owner says to begin.

- Test solo and four-player queue, countdown, capacity, host changes, teleport failures, disconnect/rejoin window, and safe return.
- Test day/night, zombie entry/targeting, sunrise cleanup, Blood Moon/boss overlap, and progression.
- Test house loot, creature processing, recipes, manual mixing, stock tables, NPC purchases, and every party payout count.
- Test player injuries and healing purchases, gun purchases, currency validation, crafting, repairs, turret ammo-box costs, character buys, spin reset, match defeat, reconnect, and Day 333 rewards.
- Audit RemoteEvent/RemoteFunction validation, server authority, DataStore/teleport failure handling, duplicate rewards, respawns, and leaving during state changes.
- Profile town, 45 zombie/33 boss assets, AI, and four-player sessions; reduce excess parts and expensive work where required.
- Fix critical defects before moving on. Never call a feature tested unless the relevant test actually passed.

**Exit gate:** critical gameplay/security issues are closed, performance is acceptable on target devices, and regression checks cover the full match loop.

### Phase 10 — Release Readiness and Launch

- Prepare onboarding, icon/thumbnail, store page, settings, private-server behavior, support/feedback path, and release checklist.
- Confirm permanent data fields, economy values, healing and weapon purchase terms, revive rules, platform compatibility, and Roblox content requirements.
- Complete the Day 333 secret-ending story only from owner-provided direction. Ensure all players see the same cinematic and return to the lobby afterward.
- Prepare a private release candidate for owner review. Publish only with explicit owner approval. Monitor crashes, saves, teleports, queue fill, shop sales, and match completion after launch.

**Exit gate:** owner approves the release candidate and publish action; ending and monetization details are approved.

## 7. Open decisions — do not invent

- Whether any additional score display is desired beyond the approved temporary Match Shop Cash wallet; do not create a third currency without approval.
- Whether sale percentages apply to gross sale value or another base; preserve the stated percentages until clarified.
- Chocolate prices, healing items and restore amounts, gun prices, shop stock/restock, and whether healing is instant or a consumable.
- Exact recipe outcomes, machine upgrade tiers/speeds, defense prices/HP, and defeat coin retention percentage.
- Daily-spin reward table, revive price/conditions, additional character abilities, zombie/boss unlock days and spawn schedule.
- Day 333 ending story.

## 8. Rules for all future work

- Follow the original master prompt and `DECISIONS.md`; do not silently change approved rules.
- Finish the current phase and its exit gate before moving on. Work through one user-requested task at a time.
- Make targeted edits. Do not rewrite whole scripts to fix a small bug.
- Do not start gameplay tests before the owner asks; update the plan to reflect that testing remains deferred.
- Keep mechanics server-authoritative, secure, and modular. Keep visuals separate from working systems.
- Keep documentation current. Do not claim a feature works unless verified.
- Do not publish the game without explicit approval.


## Owner direction — source-first full-game implementation (2026-11-22)

The owner has changed the delivery order: finish the complete game's repository source implementation first, then have Codex merge/build the final place file. Do not treat the existing binary .rbxl as the working source of truth during implementation. Preserve the ten-phase feature order and dependencies, but do not require a new binary place build between phases. The existing map geometry must be preserved when Codex merges the source; a code-only Rojo build is not a replacement for the map.

The source implementation has started:
- Rojo source mapping under default.project.json, with shared config, server services, and client scripts.
- Persistent player profile foundation for lobby Choco Coins and purchased characters, including session locks and autosave.
- Global OrderedDataStore leaderboards for days survived, zombies killed, and Choco Coins earned, with a client leaderboard panel.
- Match-state initialization from validated CHOCO_MATCH_V1 teleport data.
- Approved 5-minute day / 5-minute night cycle, Blood Moon every five days, boss-night flag every ten days, and Day 333 victory boundary.
- Four server-owned touch queues, each with four-player capacity, 30-second countdown, first-player host, host-selected difficulty, reserved-server teleport contract, and safe failure behavior.

Implementation status is not release-ready. The separate match PlaceId is not configured; the queues intentionally fail closed until it is. Rejoin persistence, zombie AI/spawning, town damage, loot, production recipes/material yields, shop prices/effects, crafting costs, and full reward settlement remain to be implemented. Do not claim a system is complete until its required code and data contracts exist.

The binary place should be generated only after the source implementation is complete and reviewed. Codex must merge the scripts into the existing map rather than replacing the Workspace with an empty code-only project. Gameplay testing remains deferred until the owner explicitly requests it.


### Additional source implementation update — survival foundation

The repository now contains a configurable zombie AI engine and Town Heart damage service. This does not complete the survival loop yet: the wave table is empty pending approved spawn schedules/counts, combat-ready templates and their stats are required, and the current Town Heart model has no configured health value. The approved target restrictions and sunrise cleanup are represented in the engine. Do not claim zombies are playable until those data/assets and runtime verification exist.


### Matchmaking, rejoin, production and shop source update

- Matchmaking now reserves a server per queue and stores a server-only rejoin session in MemoryStore. It tracks registered users, reserved-server access code, server heartbeat, active users, and the five-minute empty-server window. The lobby offers a rejoin panel.
- Match state retains temporary player coins, creature drops, player chocolate inventory, team materials, and stocked chocolate while the same reserved server remains alive. If that server restarts, rejoin is rejected because a complete match snapshot restore has not yet been implemented.
- Added server-side chocolate production APIs for creature-drop processing, any-combination manual mixing with no recipe unlocks, and restocking finished chocolate. Client production UI reads server state and calls validated remotes.
- Added server-authoritative Healing Shop and Gun and Weapons Shop purchase handlers. They validate match membership, shop proximity, configured price/effect/tool template, wallet balance, and duplicate weapon ownership. Weapons are marked unlimited-ammo.
- ChocolateRecipeConfig contains empty CreatureProcessing and SaleMatchCash maps; ShopCatalog remains empty. MixOutputCount is one chocolate per mixer action, and PayoutBaseMode is GrossPerPlayer with approved 100/75/60/50 party percentages. Customer spawn settings, chocolate sale prices, healing values, weapon catalog/prices, and creature material yields remain unconfigured.
- These are source implementations only; no runtime test has been run.


### Combat and defense source foundation

- Added server-authoritative hitscan weapon input. A player must be in an active match, have an equipped Tool marked UnlimitedAmmo, and the Tool must provide approved Damage, Range, and FireRate attributes. The server raycasts from the player's character and applies damage only to active zombie models.
- Added a data-driven defense crafting/placement/movement/repair service and a turret ammunition-loading flow. Turrets require exactly 200 team AmmoBoxes per load, as approved.
- Added turret AI that targets visible active zombies, respects each turret's configured Range/Damage/FireRate, and consumes one ammo box per shot.
- Added a crafting/defense client panel for crafting, placing, moving, repairing, and loading a turret.
- DefenseConfig is empty and DefensePlacementZones, ChocoChaosDefenseTemplates, Crafting Table, and weapon Tool templates are not yet configured. The services therefore reject unconfigured craft/place/purchase actions rather than inventing balance values.


### House and rare-chest loot source foundation

- Added server-owned search prompts to NPC homes and rare-chest containers, with per-match one-time loot tracking.
- Loot reward types are data-driven: shared resources, match Choco Coins, finished chocolate, healing, and weapon Tools. All rewards are granted by the server.
- LootConfig is intentionally empty; home drop amounts, weights/chances, healing amounts, weapon rewards, and rare-chest spawn schedules remain unapproved/unconfigured. The existing town has home models but no rare-chest population pass yet.


### Character shop and daily-spin source foundation

- Added persistent character-purchase handling using the approved profile fields (PurchasedCharacters and Choco Coins), with server-side shop proximity and price validation.
- Added a character appearance adapter that can replace the player's avatar with a rigged model from ServerStorage.ChocoChaosCharacterTemplates. Purchased character IDs remain persistent; the selected character itself is not persisted and defaults to the first owned character on a new session.
- Added a 24-hour MemoryStore-backed Daily Spin cooldown and weighted reward engine for Choco Coins or approved characters.
- Added Character Shop and Daily Spin client panels. CharacterCatalog lists the approved Chocoman and Chocogolem names, but no prices or rig assets are configured. DailySpinConfig has no reward entries yet, so the spin correctly stays disabled.


### Queue-mode and production-station integration correction

- Unified runtime matchmaking with the physical four-pad design: Pad 1 Solo (1 player), Pad 2 Duo (2), Pad 3 Trio (3), Pad 4 Squad (4). All use a 20-second countdown and the host selects difficulty.
- Match and rejoin teleport data now carry the selected mode.
- Corrected ChocolateProductionService to look for the functional machines inside the main Chocolate Shop's Chocolate Shop Phase1 Upgrade / Interior Fixtures, not the static lobby exhibit models.
- The Studio shop pass now creates the named Creature Scrapper Bowl, Chocolate Mixer Bowl, and Chocolate Stock Tables Top parts. The town pass adds the functional Crafting Table and a shared resource meter.
- DefensePlacementZones is created but intentionally empty; approved placement areas still need to be marked.


### Live physical leaderboard boards

- Replaced the three static lobby board labels with the approved categories: Most Days Survived, Most Zombies Killed, and Most Choco Coins Earned.
- Added LeaderboardBoardService. It reads the existing global OrderedDataStore rankings and updates the five physical rows on each board every 60 seconds.
- The board service uses the same keys as LeaderboardConfig and displays rank, player name, and value. It requires the lobby collections pass to be applied in Studio.


### Choco Coins wallet consistency correction

- Choco Coins from chocolate sales, loot, and Daily Spin now credit the persistent PlayerData profile wallet and automatically record lifetime earned totals for the global Choco Coins leaderboard.
- Healing Shop and Gun and Weapons Shop now spend the same persistent Choco Coins wallet shown in the HUD, rather than a separate temporary match-only balance.
- Character purchase refunds are explicitly excluded from lifetime-earned leaderboard totals.


### Physical NPC customer source foundation

- Added NPCShopperService. When configured, it clones a rigged customer from ServerStorage.ChocoChaosCustomerTemplates, pathfinds from the shop's customer spawn point to checkout, and invokes the server-side stock purchase flow.
- The Chocolate Shop Studio pass now creates the customer spawn and checkout points alongside the scrapper, mixer, and stock table.
- CustomerConfig is empty and no customer rig template exists. The service remains disabled until the template and spawn pacing are approved/configured. Automatic sales are now driven by actual shopper arrivals rather than a background stock timer.


### Boss encounter engine

- Added BossService, which listens for configured boss nights and the Day 333 final-boss night.
- ZombieService can now spawn rigged boss models from ServerStorage.ChocoChaosBossTemplates and reuse the server-side zombie AI, target selection, combat and kill tracking.
- BossConfig is empty; the 33 boss identities, day schedule, model templates, and each boss rig's health/movement/attack attributes still need to be authored. No boss stats or spawn days were invented.


### Owner workflow update

The owner now wants the complete game source and systems implemented in the repository before the final RBXL is generated by Codex. This supersedes the earlier Phase 1-only gameplay freeze. Continue implementing the full game source while retaining the 10-phase plan as a tracking structure. Do not generate the final RBXL or run Play tests until explicitly requested.


### Creature identity rosters

- Added ZombieRosterConfig with the 45 exact candidate names listed in PROJECT_BIBLE.md.
- Added BossRosterConfig with the 33 exact candidate names listed in PROJECT_BIBLE.md.
- These are identity/asset-production catalogs only. ZombieWaveConfig and BossConfig remain empty; no stats, spawn schedules, abilities, or difficulty values are inferred.


### Weapon identity catalog

- Added WeaponRosterConfig with the exact 16 names from the owner's master prompt: Knife; Sword; Desert Eagle; Revolver; Semi-Automatic Pistol; Pump Shotgun; Barrel Shotgun; sk12; ump; m416; akm; p90; minimum; laser gun; rocket launcher; grenade laucher.
- Original spelling/capitalization is preserved, including minimum and grenade laucher. This catalog defines names only; Tool templates, prices, damage, range, and fire rate remain unconfigured.


### NPC sale payout rule resolved

- Set PayoutBaseMode to GrossPerPlayer. The displayed chocolate SaleMatchCash value is the basis for each player's payout, multiplied by the party percentage: 1 player 100%, 2 players 75% each, 3 players 60% each, 4 players 50% each. This is not a shared party pool.
- Chocolate SaleMatchCash and NPC spawn interval remain unconfigured; the formula itself is no longer blocked.


## Repository-first source continuation — 2026-11-22

The owner wants the complete game source implemented in GitHub before Codex generates the final RBXL. Continue across all systems while retaining the ten-phase roadmap. Do not generate the final place or start Play tests yet.

New source work:
- Fixed BossService initialization and the Day 333 final-boss config lookup.
- Fixed weapon purchases to use the persistent Choco Coins profile wallet.
- Added TownHeartConfig with 100 starting HP and a 1,000 HP maximum. TownHeartService displays health and provides a server-side upgrade prompt; upgrade amount and cost remain open.
- Added an idempotent Studio rig-generation pass for all 45 zombie and 33 boss roster entries, Chocoman, Chocogolem, and a Chocolate Customer. Generated templates are not combat-ready until approved gameplay attributes and schedules are configured.
- CustomerConfig references the generated customer template but keeps spawn pacing unset.
- Added scale-aware spawn positioning and source-mapped Settings/Recipes/Inventory panels.
- Updated Studio integration notes to avoid installing duplicate legacy queue and door scripts.

These changes are source-authored and have not been executed in Studio or runtime-tested. Remaining blockers in ASSET_TRACKER.md and BUGS.md remain real.


### Weapon and defense template source

- Added an Edit-mode generator for the 16 original stylized candy/chocolate weapon Tools and the five planned defense templates (Wooden Fence, Metal Fence, Spikes, Turret, Advanced Turret).
- These templates remain visual-only until the owner-approved weapon combat values, shop prices, defense health, crafting/repair costs, and turret stats are configured.
- The generator is authored but has not yet been executed in Studio.


### Match-end presentation and return flow

- Added a server MatchResultService and client result panel for Day 333 victory, Town Heart defeat, and generic match endings.
- The panel displays day, queue mode, and difficulty.
- A server-validated return-to-lobby teleport path exists but remains disabled until LobbyPlaceId is configured. Settlement rewards and revive costs remain open.


### Static readiness audit tool

- Added a read-only Studio audit script to inspect source integration, map landmarks, shop stations, queue pads, leaderboards, ServerStorage templates, required config values, and separate PlaceIds.
- Run it after Codex merges the complete source/content tree and before final RBXL generation. It does not modify the place or run gameplay.


## Owner-approved economy rule

- Temporary Match Shop Cash starts at zero and is minted only when an NPC customer buys a finished chocolate.
- All match purchases/upgrades use Match Shop Cash. The balance resets when the match ends.
- Zombie kills never pay money or permanent currency; their drops are crafting materials only. Loot and Daily Spin are not sources of permanent Choco Coins.
- At defeat or Day 333 victory, award exactly one permanent Choco Coin for each full day the player survived. Do not award for a partially completed day.
- Display each player's lifetime best completed survival days above their head to all players, with a tiered emoji badge.
- Hard economy balancing must use chocolate sale prices and Match Cash shop costs; do not add passive or kill-based income.


### Draft balance values and remaining economy blocker

The current source includes draft match-only values in `ShopCatalog`, `ConsumableConfig`, `DefenseConfig`, and `WeaponRosterConfig`. Treat these as iteration defaults, not final owner-approved balance. `ChocolateRecipeConfig.SaleMatchCash` is still empty, so NPC chocolate sales currently cannot mint Match Cash; therefore shop purchases cannot be exercised through the intended economy yet. Do not invent sale prices or silently treat the draft shop/defense values as approved. Zombie wave schedules, boss schedules, Daily Spin rewards, revive costs, and separate PlaceIds also remain unconfigured.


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


### Completion gate addition

The ten phase exit gates are not sufficient for release unless the security and anti-cheat requirements above are also satisfied. Perform a full remote/service/data-flow audit and asset replication review before release. Anti-reverse-engineering claims must remain realistic: protect server logic and secrets, but do not claim replicated client assets can be made extraction-proof.


## Currency decision clarification — 2026-11-27

This section supersedes older planning text in this document that described chocolate sales, loot, kills, Daily Spin, or match shop purchases as persistent Choco Coin activity. NPC chocolate sales pay temporary Match Shop Cash only; the only permanent Choco Coin award is 1 per full completed in-game day survived at match end, on defeat or Day 333 victory. Character Shop spends persistent Choco Coins. Match Healing/Weapon shops, Town Heart upgrades, and defense repairs spend temporary Match Shop Cash. Zombie kills, loot, and Daily Spin never grant currency.


## Current source-of-truth addendum — 2026-11-27

This addendum supersedes conflicting historical planning text above where it describes queue controls, countdowns, currency, match timing, or test status. The current implementation contract is:

- Lobby queue UI is screen-GUI-only: Solo/Duo/Trio/Squad capacities 1/2/3/4; the host selects difficulty; Start is accepted only for a full party; the 20-second countdown starts only after Start. GUI actions are Start, Cancel, and Leave. No physical queue status sign or Leave Queue ProximityPrompt is part of the active design.
- The server ignores repeated Start requests during an active countdown and rejects difficulty changes until the host cancels. The client also disables difficulty controls during countdown.
- Match day and night are each five minutes. Blood Moon occurs every five days, boss night every ten days, and Day 333 is the victory boundary.
- NPC chocolate sales award temporary Match Shop Cash only. Permanent Choco Coins are awarded at match end at one per full completed in-game day survived, on defeat or Day 333 victory. Zombie kills, loot, and Daily Spin do not award currency.
- Persistent fields are limited to ChocoCoins, PurchasedCharacters, and BestDaysSurvived. Match cash, inventories, resources, and match weapons remain temporary.
- Matchmaking and return-to-lobby remain disabled until MatchPlaceId and LobbyPlaceId are both configured as distinct finite positive integers. Reserved-session creation and join validation must enforce that Solo/Duo/Trio/Squad party counts exactly match capacities 1/2/3/4. Combat schedules and balance, shop catalogs, rewards, prices, recipes, yields, and upgrade values remain fail-closed until owner-approved values and valid assets exist.
- Source fixes and static review do not count as runtime verification. Do not run Play tests, publish, or replace the tracked RBXL without explicit owner authorization.
