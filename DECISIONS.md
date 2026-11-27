# Decisions

## Approved by the user
- Game: CHOCO CHAOS, a cooperative chocolate-themed survival game.
- Work proceeds in ten sequential phases; finish the current phase before starting the next.
- The pasted master prompt is the design source of truth. Phase order and all explicit constraints in it are approved.
- Phase 1 is the current phase. Do not begin the next phase until Phase 1 is complete.
- No commits without explicit permission.

## Still open
- Visual details not specified in the master prompt, final creature roster/schedule, exact machine upgrades, reward values, Robux prices, and secret ending story.
- Ten-phase breakdown beyond the source prompt's eight phases: split implementation polish/verification into distinct sequential phases later, without changing approved feature order.

## Newly approved visual scope
- Expand the town and lobby visual footprints, add more NPC homes, and refine the gate, Town Heart, road, shops, and lobby presentation.
- Target visual catalog sizes: 45 zombie types, 33 boss types, and 100 chocolate types. Individual designs and spawn schedules remain to be developed; counts do not approve gameplay balance or unlock timing.
- Create visual gun designs for the 16 weapons named in the master prompt.
- Add lobby display models for crafting, scrapping, mixing, chocolate collections, weapon collections, and leaderboard boards. These are displays in Phase 1, not functional systems.
- Make the lobby and match town separate Roblox places when matchmaking is implemented in Phase 2. Keep both visual areas organized in the current Phase 1 place until then.
- NPC purchase sounds and chocolate showcase animations belong with later NPC/economy/shop behavior; do not implement them in Phase 1.

## Newly requested gameplay scope

- Players cooperatively operate the town Chocolate Shop by producing and restocking chocolate; NPC customers buy available stock.
- Players earn points from chocolate sales and use the Healing Shop when injured and the Gun and Weapons Shop to buy guns.
- Planning assumption only: use existing Choco Coins for the requested points until the owner confirms a separate score/currency. Do not create a second wallet silently.
- Shop prices, healing behavior/effects, stock rules, and gun purchase unlocks remain open. Do not invent values.
- This scope belongs to the later production and economy phases. Current shop/machine models are visual only; functional purchase/sale systems have not been built.


## Additional approved Phase 1 scope — 2026-11-22

- The four physical lobby pads map one-to-one to Solo (1 player), Duo (2), Trio (3), and Squad (4). Each queue uses a 20-second countdown after its first player joins, a floating pad-attached status GUI, touch-to-join, and the existing leave prompt.
- The town visual expansion target is 24 furnished NPC homes, with a refined main road, a clear Town Heart plaza, and a direct approach to the main Chocolate Shop.
- The main Chocolate Shop entrance must be physically enterable, with an open/close hinged door, display windows, and interior chocolate displays.
- Add HUD buttons for Settings, Chocolate Collection, and Inventory. The Settings master-audio toggle can work locally; Chocolate Collection and Inventory remain empty-state panels until their gameplay data systems exist.
- Countdown expiry may show a ready state but must not pretend to teleport or start a match. Matchmaking and teleporting remain Phase 2.
- Phase 1 passes and runtime scripts must be applied in Roblox Studio and saved into the .rbxl by the owner/Studio workflow. Do not claim the binary place is updated merely because repository scripts were committed.
- No Play testing or phase transition unless explicitly requested.


## Owner direction — repository-first delivery (2026-11-22)

- Build the complete game implementation in repository source before generating/synchronizing the final .rbxl. Codex is expected to merge the source into the existing map; preserve existing Workspace geometry and assets.
- Keep the ten-phase feature dependencies as the implementation guide, but do not stop to generate a binary place between source phases. This direction supersedes the earlier requirement to finish the current visual-only phase before any source work in later systems.
- Use the Rojo source mapping for code organization. A code-only Rojo build must not be mistaken for the complete map or used to overwrite the existing binary checkpoint.
- Matchmaking uses four physical touch pads, each with capacity four. The first player is host, the host selects Easy/Medium/Hard/Insane, and the queue countdown is 30 seconds. Transfer host if they leave. Do not silently change these rules to Solo/Duo/Trio/Squad capacity tiers.
- Matchmaking launch remains disabled until the separate match PlaceId is configured.
- Continue to defer Play testing and gameplay tests until the owner explicitly asks. Do not claim untested source is verified.
- Preserve the approved persistence boundary: only lobby Choco Coins and purchased characters persist. Match resources and progression are temporary.
- Continue not to invent unapproved prices, healing effects, mix output quantity, material yields, weapon balance, crafting costs, revive costs, or reward values.


## Owner workflow update — 2026-11-22

- The owner now wants the complete game systems and content source implemented in the repository before generating the final Roblox place file. Codex will generate/build the RBXL from the repository after the game source is ready.
- This supersedes the earlier instruction to stop all gameplay implementation until Phase 1 visual sign-off. Keep the 10-phase organization and exit gates as planning structure, but continue implementing the full game source now.
- Do not generate or deliver the final RBXL yet. Do not start Play tests unless the owner explicitly asks.


## Owner-confirmed Town Heart health — 2026-11-22

- Town Heart starts at 100 HP.
- It can be upgraded with money to a maximum of 1,000 HP.
- Upgrade increment and price were not specified; keep both unset rather than inventing them.


## Current authoritative owner decisions — 2026-11-27 (supersedes conflicting historical bullets)

- Lobby matchmaking modes are Solo, Duo, Trio, and Squad with capacities 1/2/3/4. Queue GUI has Start, Cancel, and Leave controls; the countdown is 20 seconds after the host starts a full party. No floating queue signboards.
- Weapon roster/catalog contains 20 identities: the 16 original master-prompt entries plus Lollipop Hammer, Cocoa Scepter, Gumdrop Bow, and Marshmallow Blaster.
- NPC customer pacing is 22 seconds with at most 3 active customers.
- Currency: NPC chocolate sales award temporary Match Shop Cash only. Permanent Choco Coins are awarded at match end at exactly 1 per full completed in-game day survived, on either defeat or Day 333 victory. Character Shop spends persistent Choco Coins. Match Healing/Weapon shops, Town Heart upgrades, and defense repairs spend Match Shop Cash. Zombie kills, loot, and Daily Spin never award currency.
- Persistent profile allowlist: ChocoCoins, PurchasedCharacters, BestDaysSurvived. Match cash/resources/inventory and purchased match weapons are temporary.
- Rejoin is limited to the original reserved server during its five-minute empty-server window. Same-server in-memory inventory restoration is implemented in source; full recovery after server restart is not.
- All draft shop/combat/consumable/defense balance remains unapproved and fail-closed. Do not invent prices, rewards, effects, recipes, or combat values.
- Source-first workflow remains active. CHOCO_CHAOS.rbxl is a historical 2026-11-22 checkpoint, not the current source build. Preserve it until source is synced and Studio inspection is completed. No Play tests, publishing, or RBXL replacement without explicit owner authorization.
