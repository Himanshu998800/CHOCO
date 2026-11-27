# Asset Tracker

| Asset | Phase | Status | Notes |
|---|---:|---|---|
| Central chocolate lobby | 1 | Redesigned, in progress | 360×320-stud tiled outdoor lobby ground with four queue pads repositioned inside the perimeter; exactly three buildings (Choco Bakery, Character Shop, Daily Spin); connected market footpaths; separate Roblox PlaceId/match teleporting remains later work |
| Warm evening atmosphere | 1 | Generated | Lighting/Atmosphere/Bloom setup |
| Four matchmaking pads | 1 | Source updated; Studio application and tests pending | Solo 1 / Duo 2 / Trio 3 / Squad 4; 45+ stud lobby-edge clearance; central market walkway kept open; touch and Join Queue prompt admission; host difficulty selection, party panel, 20-second countdown, screen-GUI Start/Cancel/Leave controls, dynamic invisible walls; no physical Leave Queue prompt; cross-place launch requires distinct MatchPlaceId and LobbyPlaceId |
| Character display area | 1 | Generated, reviewed | Detailed Chocoman (128962755851078) and Chocogolem (125552978074951) meshes on lobby display stands |
| Town map | 1 | Expanded, in progress | 480×600-stud ground, expanded wall perimeter, open gate, straight road, invisible outer bounds, up to 32 furnished homes (outer-ring additions collision-checked), detailed porches/windows/chimneys/gardens, raised sidewalks, streetlamps, trees, benches, warm lanterns |
| Chocolate Shop | 1 | Visual foundation; gameplay planned | Walk-in town shop and three approved starting facility models: Creature/Zombie Scrapper, manual Chocolate Mixer, and Chocolate Stock Tables. Player-operated production, NPC purchases, and points/Choco Coin payouts are not implemented |
| Gun and Weapons Shop | 1 | Visual foundation; gameplay planned | Walk-in town interior with service counter and weapon displays. Match-only gun purchases are planned for Phase 7; prices/unlock rules are open |
| Healing Shop | 1 | Visual foundation; gameplay planned | Walk-in town interior with healing displays. Healing purchases are planned for Phase 7; item effects and prices are open |
| Town Heart | 1 | In progress | Sculpted heart silhouette with rounded lobes, tapered point, and glowing gold center |
| NPC homes and residents | 1 | In progress | Sixteen furnished homes with open doors, side windows, warm lights, paths, and static resident displays |
| Town shop interiors and staff | 1 | In progress | Three walk-in shop interiors with counters, themed displays, and static shopkeepers |
| Lobby interiors | 1 | In progress | Character Shop, Daily Spin pavilion, and open Choco Bakery kiosk face the southern courtyard; the Daily Spin doorway faces its path; extra collection pavilion and quest-board structures were removed; service displays are static |
| Player character models | 1 | In progress | Detailed Chocoman mesh (128962755851078) and Chocogolem mesh (125552978074951) |
| Zombie models | 1 | In progress | Detailed Chocolate Walker (79144546355347) and Cocoa Runner (124026943616335); remaining roster are procedural concepts |
| Boss models | 1 | In progress | Chocolate King detailed mesh (79321234579294) and a static Caramel Golem boss concept (80 descendants) staged on display plinths; remaining possible bosses are concepts, not an approved spawn schedule |
| Zombie catalog | 1 | In progress | Owner target: 45 original visual types; 11 visual concepts staged, including Dark Cocoa Stalker, Mint Frost Ripper, and White Chocolate Phantom; 34 designs remain |
| Boss catalog | 1 | In progress | Owner target: 33 original visual types; Chocolate King, Caramel Golem, and Choco Dragon staged; 30 designs remain |
| Chocolate catalog | 1 | Generated, retained | All 100 named 3D designs are preserved in `ServerStorage.ChocoChaosChocolateCatalog`; six sample models appear at the compact bakery counter after removal of the Chocolate Vault hall |
| Weapon designs | 1 | Tracked; location needs confirmation | The master list contains 16 named designs. The compact lobby exhibit group was removed; verify the current model source/location before Phase 1 sign-off |
| Lobby showcase boards and machines | 1 | Removed from lobby | The current compact lobby has no extra exhibit buildings or board rows; functional crafting and leaderboards remain later-phase work |

The Bake or Die-inspired layout references and dimensions are recorded in `LOBBY_DESIGN_REFERENCES.md`. The current saved Studio scene is mirrored in `Downloads\Place1.rbxl` and the project-root `CHOCO_CHAOS.rbxl`.


## Repository implementation status — 2026-11-22

The owner has directed that the complete game source be implemented before Codex generates the final RBXL. The earlier Phase 1-only visual freeze is superseded for source work. The 10 phases remain useful for tracking, but source implementation continues across the whole game.

### Systems with source implementation

- Four queue modes: Solo 1, Duo 2, Trio 3, Squad 4; 20-second countdown; host difficulty selection; reserved match server and same-server rejoin.
- Match state, day/night cycle, player stats, persistent Choco Coins, global OrderedDataStore leaderboards, and physical lobby leaderboard rendering.
- Chocolate production APIs, stock, server-side purchase payouts, and a physical NPC shopper engine.
- Server-side weapon hit validation, unlimited-ammo handling, defense crafting/placement/repair APIs, turret AI, and the approved 200 AmmoBoxes-per-turret-load rule.
- Home/chest loot engine, character purchase/selection engine, 24-hour Daily Spin cooldown, and boss-night / Day 333 boss spawn engine.

### Source-authored but blocked by missing content/configuration

- Matchmaking MatchPlaceId is still 0; the separate match Place must be created/configured before teleporting works.
- ZombieWaveConfig.Waves and BossConfig.Bosses/BossesByDay remain empty and block night waves and boss encounters. ChocolateRecipeConfig sale/processing maps and DailySpinConfig reward entries still need approved values. LootConfig, DefenseConfig, CustomerConfig, ConsumableConfig, ShopCatalog, and the weapon roster now contain source configuration.
- ServerStorage needs rigged zombie, boss, customer, character, weapon Tool, and defense template assets.
- TownHeart health values are configured. The additive defense-zone/chest layout generator is authored, but the zones and chest props must still be generated in Studio.
- Customer spawn pacing is configured (22-second interval, maximum 3 active); NPC spawning still requires the generated customer rig to be created in ServerStorage.
- Character purchases are unavailable until prices and rigged character templates exist.
- Daily Spin is disabled until reward entries are configured.
- Boss encounters are disabled until boss schedule, templates, and rig attributes exist.
- Physical Studio passes must be applied by Codex/Roblox Studio and saved into the generated RBXL.

### Verification status

No Roblox Studio Play tests or gameplay tests have been run. Source commits do not prove runtime correctness. The final RBXL has not been generated.


## Creature roster catalog update — 2026-11-22

- Added ZombieRosterConfig with all 45 original zombie design candidates from PROJECT_BIBLE.md.
- Added BossRosterConfig with all 33 original boss design candidates from PROJECT_BIBLE.md.
- These catalogs lock the current candidate names for asset production only. They do not define stats, abilities, unlock timing, spawn days, wave counts, or difficulty balance.
- ZombieWaveConfig and BossConfig remain empty until schedules, template assets, and gameplay values are approved.


### Weapon roster update — 2026-11-22

The 16 original owner-provided weapon names remain represented, and the current WeaponRosterConfig has expanded to 24 match-only entries by adding original candy-fantasy weapons (Lollipop Hammer, Cocoa Scepter, Gumdrop Bow, Marshmallow Blaster, Cocoa Burst Launcher, Frost Wand, Candy Bow, Syrup Sprayer). The roster now has abstract game-only Damage/Range/FireRate/Class values; ShopCatalog has match-cash prices and template IDs for all 24. Original legacy IDs/spellings such as sk12, ump, m416, akm, p90, minimum, and grenadeLaucher are preserved internally.


The Phase1LobbyCollectionsPass weapon display list has been corrected to match WeaponRosterConfig exactly, including the owner's original spelling/capitalization. Apply the updated pass when generating the RBXL.


## Additional full-game source assets — 2026-11-22

- Authored studio/GenerateCreatureRigTemplates.luau for 45 zombie templates, 33 boss templates, Chocoman, Chocogolem, and one Chocolate Customer. The pass is not yet executed in Studio.
- Generated rigs are visual/rig foundations only; they have no combat stats, drops, spawn schedules, boss schedules, or balance attributes. Existing custom templates are preserved.
- Added TownHeartConfig and updated TownHeartService for 100 starting HP, 1,000 maximum HP, a floating health bar, and a proximity upgrade path. Upgrade increment and price remain open.
- CustomerConfig uses owner-approved 22-second pacing and a maximum of 3 active shoppers; the generated Chocolate Customer rig is still required in ServerStorage.
- The Chocolate Shop pass creates the named production stations and customer points expected by the production and shopper services.


### Weapon and defense template pipeline — 2026-11-22

- Added studio/GenerateWeaponDefenseTemplates.luau to create all 24 stylized, non-realistic chocolate/candy Tool templates using WeaponRosterConfig IDs. The generator now gives distinct fantasy silhouettes to melee, bows/wands, heavy launchers, laser weapons, shotgun-style candy blasters, compact pistols, and pulse blasters.
- The same pass creates the five planned defense templates: Wooden Fence, Metal Fence, Spikes, Turret, and Advanced Turret.
- Weapon stats and shop prices are now configured in source. DefenseConfig now includes recipes, team-resource crafting costs, MaxHealth, repair costs, turret stats, and the exact 200 AmmoBoxes-per-load rule. The Studio-generated templates still must be created in ServerStorage before purchases/crafting/placement can work in the saved place.
- The generator has not yet been run in Studio; ServerStorage asset creation remains pending.


### 3D creature and chocolate catalog generator update — 2026-11-22

- Expanded the Studio creature-rig generator with distinct silhouette details for dragon/hydra, kraken/spider, mammoth/rhino, royal bosses, golems/colossi, slimes, crawlers, speed types, ice types, toxic/honeycomb types, phantoms, mummies/husks, and profession-themed zombies.
- Added `ChocolateCatalogConfig.luau` with 100 stable chocolate IDs and display names.
- Added `studio/GenerateChocolateCatalogModels.luau`, an idempotent Studio Edit-mode generator that creates 100 multi-part 3D chocolate models with ten confection silhouettes, varied palettes, layers, toppings, wrappers/garnishes and display attributes. Custom models with matching IDs are preserved.
- Both generators are source-authored only. They still must be run by Codex in Roblox Studio Edit mode and visually inspected in the actual place. The models are not yet confirmed present in the saved RBXL.


## Town and lobby realism update — 2026-11-22

- Added `studio/Phase1TownLobbyRealismPass.luau` for detailed house architecture, street furniture, sidewalks, landscaping, Town Heart civic plaza, and facade upgrades to the existing lobby service buildings.
- Expanded `studio/Phase1TownHeartHomesRoadPass.luau` from eight to sixteen additional house positions, targeting up to 32 furnished NPC homes. The second ring checks against existing home pivots; actual count depends on the saved map's clear positions and must be confirmed in Studio.
- These are additive Studio Edit-mode passes. GitHub source is committed, but the actual saved RBXL has not been changed or visually verified by these commits.


- Added `studio/PolishChocoChaos3DAssetModels.luau` to give generated creature rigs layered armor/accessories and generated chocolates presentation trays, metallic edging, and name plaques. Run after the two model generators; Studio execution and visual review remain pending.


## Weapon and defense visual pass — 2026-11-22

- Added `studio/PolishWeaponDefenseVisuals.luau` for all generated weapon Tools and defense templates.
- Weapons receive original fictional enamel panels, tactile grip ribs, decorative rivets, sealed cocoa energy-cell styling, status lights, and ornamental muzzle collars. Existing weapon IDs/display names remain unchanged.
- Turrets and defense templates receive layered armour, brass trim, reinforced corners, and glowing energy cores.
- The visual pass is explicitly non-functional: no real-world firearm replicas, operating mechanisms, firing behavior, damage, range, fire rate, or prices are added.
- Run after `studio/GenerateWeaponDefenseTemplates.luau`; Studio execution and visual review are pending.


## Current gameplay configuration update — 2026-11-22

- `ConsumableConfig` now defines Bandage, First Aid Kit, Revival Kit, Healing Potion, Speed Boost Potion, Jump Boost Potion, and Damage Boost Potion with server-authoritative effects. `ShopCatalog` contains draft Match Cash prices for the seven healing/survival items and all 20 weapon entries; owner balance review remains pending.
- `LootConfig` now contains default home/chest loot tables and an ammo-crate table that grants exactly 200 team AmmoBoxes. The Studio town layout pass creates six rare chest props and four invisible defense build zones; it has not yet been run in the saved place.
- `DefenseConfig` now defines Wooden Fence, Metal Fence, Spikes, Turret, and Advanced Turret recipes, resource costs, health, repair costs, and turret values. These are draft balance values pending owner review. DefenseService adds placed-defense health bars; TurretService consumes one AmmoBox per shot and requires 200 to reload.
- `CustomerConfig` is set to a 22-second spawn interval and maximum three active customers, but the generated customer rig is still required in ServerStorage.
- The active client UI set remains SurvivalHUD, Shop, Crafting, HubGui, BossHealth, and WeaponController. Legacy duplicate HUDs are retired. Weapon/shop/crafting panels have received responsive layout and feedback improvements.
- Source configuration is not equivalent to saved-place assets. Run the Studio generators, sync Rojo source, save the RBXL, then run the read-only validator. MatchPlaceId/LobbyPlaceId remain unconfigured; zombie wave and boss schedules remain empty.


**Economy blocker:** `ChocolateRecipeConfig.SaleCoins` is empty, so NPC sales cannot currently mint Match Cash. The shop price tables are draft values only. Do not claim the shop economy is ready until sale prices/yields are approved and configured.


## Premium model, town/lobby and UI polish source — 2026-11-22

- Added `studio/Phase1PremiumVisualPass.luau` for premium house-front dressing, bakery-market lobby details, lobby spawn arch, generated rig accessories, fantasy weapon enamel details, and signature chocolate catalog toppers/foil marks. The pass only refreshes its own detail folders and does not rebuild existing geometry or gameplay assets.
- Added client-side ambient animation for explicitly tagged decorative parts and hub GUI motion/interaction polish in `src/client/ChocoChaosAmbientAnimation.client.luau` and `src/client/ChocoChaosUIRefinement.client.luau`.
- This pass is source-only and not Studio-applied or visually checked. All model placement, house/door/prompt clearance, weapon grip clearance, lobby queue access, mobile UI and frame-rate checks remain pending.
- Existing authored zombie/customer/weapon animation asset IDs in `PresentationConfig.luau` remain blank; premium ambient movement does not complete those animation clips.


## Gameplay UI refinement — 2026-11-22

- Added `src/client/ChocoChaosGameplayUIRefinement.client.luau` for coordinated styling and interaction polish across the survival status panel, boosts, consumable hotbar, carry inventory, town shop and leaderboard screens.
- The new LocalScript preserves original control handlers and applies cocoa/gold surfaces, outlines, responsive viewport scaling, and hover/press/panel entrance motion.
- The script is source-only; touch, mouse, small-screen and gamepad navigation have not been Play-tested in Roblox Studio.


## Cinematic map/model and procedural animation source — 2026-11-22

- Added `studio/Phase1CinematicDetailPass.luau` for road/crosswalk/drain detailing, home rainwater and exterior utility fittings, lobby promenade seating/planters/wayfinding, role-specific generated rig accessories, decorative candy-tech Weapon Tool trim and chocolate foil seals for ServerStorage catalog models and visible lobby samples.
- Added per-profile procedural zombie gaits and idle variation, per-customer browse/eat/happy movement variation, held-Tool sway/bob, an animated player health bar/damage response and smoothed zombie health bars.
- Extended ambient prop animation with a low-amplitude `Sway` mode for decorative foliage.
- Added validator coverage for cinema-detail folders, role detail attributes, animation profile assignment, weapon/chocolate model finishes and client presentation scripts.
- Installation remains pending: run `ConfigureCreaturePresentationProfiles.luau`, apply `Phase1PremiumVisualPass.luau`, then `Phase1CinematicDetailPass.luau`; sync current `src/client` via Rojo and run the static validator. No Studio execution, RBXL save, screenshots or runtime test has occurred in this session. Published animation asset IDs remain blank.


### Pickup, salvage and scrapper visual finish — 2026-11-22
- The cinematic Studio pass now adds enamel labels and accents to the eight consumable/ammo pickup models, material/yield badges to six salvage templates and home salvage props, and a sign/status jewel finish to the Town Scrapper.
- Validator coverage includes each new model group. The details are source-only and must be inspected in Roblox Studio for scale, legibility and ProximityPrompt clearance.




### Queue pad source follow-up — 2026-11-22
- Added a new additive Studio pass to move the existing four queue pads away from the outer walls using actual tile bounds, then add decorative mode lettering, a medallion, corner candy lights and a beacon.
- Fixed the matchmaking source so first joiner becomes host; join touch/prompt works before PlaceId setup; hosts can choose difficulty; players can see party status and leave through the screen GUI only. This historical note is superseded by the current four-pad row above: no physical Leave Queue prompt is used.
- Source-only. Apply `Phase1QueuePadUpgrade.luau`, sync the updated matchmaking service/client, and run owner-authorized multi-client Studio tests. Cross-place launch requires distinct configured MatchPlaceId and LobbyPlaceId values.


## Town interiors and shop craftsmanship — 2026-11-24
- Added `studio/Phase1TownInteriorsAndShopCraftsmanshipPass.luau` for a coordinated high-detail 3D interior layer across existing NPC homes and the three town shops.
- NPC homes: walk-in cutaway shell, window glazing, timber floors, wall/ceiling finish, warm lighting, living room furniture, bedroom set, kitchenette, dining nook, bookcase and framed decor; four interior palette variants.
- Gun and Weapons Shop / Healing Shop: walk-in room shells, service counters/registers, glass display cabinetry, product plinths, category plaques and ceiling lights.
- Chocolate Shop: detail-only trim and pendant lighting around existing production stations and fixtures.
- Map: decorative drain grates along the existing road; road footprint and alignment unchanged.
- Status: source authored and committed; Studio application, visual review, collision clearance and performance inspection remain pending. No Play tests or RBXL edits were performed.


## Current authoritative source / saved-place gap — 2026-11-27

- Current source contains 20 matching weapon roster/catalog identities; the historical 16-weapon blocker below is superseded. Draft combat stats and shop prices remain unapproved and fail-closed.
- NPC customer pacing is configured at 22 seconds / maximum 3 active; customer rig integration and Studio verification remain pending.
- Loot, Daily Spin, and salvage reward configuration remains empty or disabled pending owner-approved values. Defense and consumable balance flags remain false.
- Town Heart source now resolves the BasePart inside the generated Town Heart Folder; Studio map verification is still pending.
- Same-server rejoin source now retains and restores carry/Sack/Vacuum/consumable/weapon match inventory by UserId. It does not survive a server restart.
- CHOCO_CHAOS.rbxl is tracked at 1,876,969 bytes and its last commit is 2026-11-22. The current source changes have not been synced into that saved place. Do not mark assets, scripts, or map interactions integrated until the existing RBXL is updated and validated in Studio.
