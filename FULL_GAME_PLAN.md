# CHOCO CHAOS — Full Game Plan

## Project goal

Build CHOCO CHAOS as an original four-player cooperative Roblox survival game. Players defend the chocolate town, collect and process resources, make and sell chocolate, craft shared defenses, and survive through Day 333. The game is PvE; match progress is temporary, while purchased characters and lobby Choco Coins are permanent.

Work through these ten phases in order. Stay in the current phase until its exit gate is met. Gameplay testing is deferred to Phase 9 at the owner's request; do not claim untested systems work.

## Phase 1 — Visual Foundation *(current)*

Build and finish the visible game spaces and original art before advancing:

- Separate lobby and match-town spaces in the Roblox experience; keep the lobby and town physically apart. Phase 2 will make them separate Roblox Places.
- Finish the outdoor bakery-market lobby: exactly four square queue pads, Character Shop, Recipe Collection, 24-hour Daily Spin, and clear lobby signage. Current layout is 320×280 studs, bounded by invisible walls and topped with cocoa-brick frosting walls; the large lobby slab and Chocolate Vault hall are removed and replaced with 224 sand ground tiles and a compact Choco Bakery kiosk.
- Keep all 100 named chocolate models as assets; six are displayed at the small bakery counter and the full set is in `ServerStorage.ChocoChaosChocolateCatalog`.
- Finish the medium-sized enclosed town: exactly one permanently open entrance gate, straight road from gate to the Chocolate Shop at the far end, central Town Heart, scattered loot homes, separate weapons and healing shops, and no player homes or basements.
- Refine original player characters, all 16 prompted weapon designs, 45 zombie visual types, and 33 boss visual types. Keep creature names/designs distinct; do not treat the candidate list as an approved spawn schedule.
- Keep the three starting Chocolate Shop facilities exact: Creature/Zombie Scrapper, Chocolate Mixer, and Chocolate Stock Tables.

**Current state:** 16 furnished homes, three town shops, the open gate/road/heart layout, two detailed player character concepts, 16 weapon displays, 100 chocolate designs, 11 zombie concepts, and 3 boss concepts are present. The queue service has been authored but not play-tested. The 45-zombie and 33-boss visual targets remain incomplete. Current Studio `Place1.rbxl` changes are unsaved.

**Exit gate:** visual audit is complete, the 45/33 creature visual targets are present, the lobby/town/art checklist is complete, and the live place is saved. Do not start Phase 2 before then.

## Phase 2 — Lobby and Matchmaking

- Turn each of the four lobby pads into a separate maximum-four-player queue and match instance.
- Start a 30-second countdown when the first player joins.
- Make the first player Host; only the Host selects Easy, Medium, Hard, or Insane. Transfer Host automatically if they leave.
- Do not allow joining an ongoing match.
- On disconnect, offer rejoin or cancel. Keep rejoin available while the match exists and has not been empty for five minutes; permanently close rejoin after that empty period.
- Route each pad into a separate match instance using Roblox's supported place/teleport flow. Handle failures and return players safely to the lobby.

**Exit gate:** four queues have isolated match state, host/difficulty rules, countdown, disconnect handling, and safe teleport return paths.

## Phase 3 — Town and World Systems

- Set up the match-world state and team-shared resource/state interfaces used by later phases.
- Implement NPC houses as loot locations for wood, metal, other resources, and occasional uncommon chests containing healing chocolate or a gun.
- Preserve the approved targeting rules: zombies do not attack homes, the Chocolate Shop, or production machines; they target players, defensive structures in their way, and the Town Heart.
- Keep the single gate open and use it as the zombie entrance. Do not add player homes or basements.
- Connect town doors, shops, the Town Heart, loot locations, and legal defense placement areas to the match world.

**Exit gate:** the town can be entered and navigated in a match; approved world objects and loot locations work without changing the map layout rules.

## Phase 4 — Day/Night and Zombie Survival

- Implement the fixed 10-minute day: five minutes of day and five minutes of night.
- Spawn zombies at night through the gate; kill all remaining zombies at sunrise.
- Make zombies slightly stronger as days progress. Unlock rare types on owner-approved days.
- Start a Blood Moon every five days: strengthen normal zombies but never the boss.
- Spawn a different boss every ten days; bosses strengthen as progression advances and may coincide with a Blood Moon without receiving its buff.
- Support Easy, Medium, Hard, and Insane while keeping Day 333 as the final survival target on every difficulty.
- Avoid inventing final spawn schedules, health values, or difficulty multipliers where the owner has not approved them.

**Exit gate:** match clock, wave lifecycle, targeting, sunrise cleanup, rare unlock hooks, Blood Moon and boss rules follow the approved timing.

## Phase 5 — Chocolate Production and NPC Sales

- Process defeated creatures through the single Creature/Zombie Scrapper; each creature type yields its approved materials.
- Unlock a recipe automatically the first time its creature is processed. Do not require blueprint hunting.
- Keep the Chocolate Mixer manual at first. Validate ingredient combinations and record results without changing owner-approved recipes silently.
- Store finished chocolate on the Chocolate Stock Tables; NPC customers automatically take and buy available stock.
- Split NPC-sale payout per player exactly as approved: 1 player 100%, 2 players 75%, 3 players 60%, 4 players 50%.
- Keep the conveyor and automatic mixer as upgrades unlocked through Crafting Table progression; the actual craft/upgrade flow is completed in Phase 6.

**Exit gate:** creature materials flow through the three approved facilities into stock and NPC sales, with shared match state and correct party payout shares.

## Phase 6 — Crafting and Defense

- Attach the separate Wood and Metal Scrapper to the Crafting Table and show processed shared resources in a visible meter.
- Craft Wooden Fence, Metal Fence, Spikes, Turret, and Advanced Turret.
- Let players place and move shared defenses around town. Give fences HP and require both material and money for repairs.
- Require 200 ammo boxes at once for a turret. Player weapon ammunition stays unlimited.
- Add the Phase 5 conveyor and automatic-mixer upgrades through the Crafting Table.
- Keep exact upgrade tiers and percentage changes open until the owner approves them.

**Exit gate:** shared resources, crafting, placement, movement, repair costs, turret ammunition, and upgrade paths are connected to the town/survival loop.

## Phase 7 — Economy and Character System

- Use individual Choco Coin wallets. Save only permanent lobby Choco Coins and purchased characters; keep match progress temporary.
- Award match coins through approved sources: zombie kills, chests, houses, chocolate sales, bosses, and progression.
- On loss, return only a very small portion of match-earned coins; exact percentage needs owner approval.
- Leaving without rejoining yields zero match reward. A player who rejoins may retain their match rewards.
- Give a moderate Choco Coin victory reward only after surviving Day 333.
- Sell characters in the lobby for Choco Coins. Players can change character only in the lobby. Abilities do not stack except explicitly approved teammate enchantments. Chocoman and Chocogolem are confirmed concepts; other abilities require owner approval.
- Make the spin wheel reset individually 24 hours after a player's last spin. Keep reward contents open until approved.
- Implement defeat/revive choices only after the owner approves prices and conditions: restart, return to lobby, revive the full team, or revive only the paying player.

**Exit gate:** secure server-side wallet and purchase handling, approved persistence only, character selection rules, sale/reward accounting, and owner-approved unresolved values.

## Phase 8 — Presentation and UX Polish

- Finish consistent HUD, lobby, queue, shop, recipe, crafting, and day/night UI for desktop, mobile, and controller layouts.
- Add the approved NPC purchase presentation: a short chocolate showcase animation and the requested “yum yum yum” purchase sound.
- Refine character/zombie/boss animations, weapon presentation, environment lighting, sound cues, accessibility, and onboarding.
- Remove placeholder buttons or labels that imply unimplemented functionality.
- Keep visual and audio assets original; do not copy Bake or Die models or other game assets.

**Exit gate:** all player-facing screens and cues communicate actual game state and are visually consistent across supported devices.

## Phase 9 — Testing, Security, and Optimization

- Run the deferred gameplay tests only after the owner is ready to test.
- Test solo and four-player matches, pad capacity/countdown/host changes, disconnect and rejoin windows, day/night timing, waves, boss/Blood Moon overlap, production, payout splits, crafting, repairs, character purchases, daily rewards, and match-end rewards.
- Review server authority and remote validation for currency, purchases, damage, rewards, and queue membership.
- Exercise DataStore and teleport failure cases, duplicate reward protection, respawns, and players leaving during state changes.
- Profile the town, 45-zombie/33-boss catalogs, AI and four-player scenes; reduce excess parts and expensive work where needed.
- Fix critical defects before proceeding. Do not claim verified behavior unless the test actually passed.

**Exit gate:** critical gameplay/security issues are closed, performance is acceptable on target devices, and regression checks cover the full match loop.

## Phase 10 — Release Readiness and Launch

- Finalize onboarding, game icon/thumbnail, store descriptions, settings, private-server behavior, support/feedback routes, and release checklist.
- Confirm the approved permanent data fields, economy values, monetization/revive terms, platform compatibility, and Roblox content requirements.
- Complete the Day 333 secret-ending story only from owner-provided direction; do not invent it. Verify the same cinematic is shown to every player and players return to lobby afterward.
- Release privately for a final owner review, then publish only when explicitly authorized. Monitor crashes, saves, teleports, queue fill, and match completion after launch.

**Exit gate:** the owner approves the release candidate and publishing action; the Day 333 ending and all monetization details are approved and present.

## Rules that apply to every phase

- Preserve the master prompt and `DECISIONS.md`; ask before changing approved rules or assigning open values.
- Work in small, ordered batches. Fix the current phase before beginning the next.
- Prefer targeted changes over rewriting whole systems. Keep scripts organized and server-authoritative.
- Defer gameplay tests until Phase 9 at the owner's request. Visual/structural inspection is not a gameplay test.
- Do not commit without explicit permission. Save the Roblox place in Studio after meaningful milestones; documentation files do not save the live place.

## Open owner decisions

- Full zombie/boss visual roster review and later spawn schedule/unlock days.
- Chocolate recipe outcomes and machine upgrade tiers/speed values.
- Exact defeat coin retention, daily-spin rewards, Robux revive prices/conditions, and other economy values not set in the master prompt.
- Additional playable characters and their abilities.
- Day 333 secret-ending story.
