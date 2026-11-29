# Progress

## Phase 1 of 10 — Visual Foundation
Status: In progress.

### Completed
- Read master prompt and inspected project directory.
- Confirmed the workspace contains only Git metadata; no Roblox place or source project is present.
- Established project memory and a procedural Studio build workflow.
- Generated `Workspace.ChocoChaos_Phase1` in the open Roblox Studio `Place1`. The lobby and town now have layered roofs, warm house windows, porch lanterns, planted street edges, and a more finished town-heart landmark.
- Visually reviewed the lobby, character gallery, town perimeter/gate, and Chocolate Shop through Studio captures.
- Added the refined generator source: four pads, gallery and lobby landmarks, three Chocolate Shop facility visuals, the enclosed town and single open gate, straight main road, three shops, Town Heart, eight varied NPC homes, and street furniture.
- Added Chocoman/Chocogolem display concepts and eight creature/boss silhouettes: Chocolate Walker, Cocoa Runner, Choco Brute, Caramel Slime, Toxic Cocoa, Frozen Fudge, Choco Skeleton, Cocoa Crawler, plus the Chocolate King. The expanded roster remains concepts, not an approved spawn schedule.
- Removed the default Baseplate from the Studio scene and moved the hidden spawn point to the lobby; aligned the town road with the Chocolate Shop entrance.
- Added warm evening lighting and refined the street-level art pass.
- Added wall caps, battlements, and four corner watchtowers while keeping the central entrance open.
- Added a live realism detail pass: pitched roof planes and ridge caps on all eight houses, chimney caps, flower boxes, lit porch and street lanterns, raised planters, leafy shrubs, and trim around the Town Heart.
- Replaced the blockout Chocoman display and Chocolate Walker silhouette with generated detailed mesh concepts in the lobby and town creature gallery. Generated asset IDs: Chocoman `128962755851078`; Chocolate Walker `79144546355347`.
- Replaced the Chocogolem display and Cocoa Runner concept with generated detailed meshes. Generated asset IDs: Chocogolem `125552978074951`; Cocoa Runner `124026943616335`.
- Replaced the Chocolate King boss silhouette with a generated boss mesh and set it on a display plinth in the creature gallery. Asset ID: `79321234579294`.
- Reviewed live town and lobby captures after the visual pass. The town now sits in surrounding grassland with low hills and an outer tree line. Current live root has 886 descendants before adding the boss mesh.
- Saved the repeatable supplemental environment/detail generator in `studio/Phase1RealismPass.luau`.
- Rebuilt the Town Heart as a sculpted heart with rounded lobes, a tapered point, and a glowing gold center.
- Replaced solid front walls with open doorway/window shells in all eight NPC homes, three town shops, and the lobby gallery and two pavilions. Added side windows, open door leaves, warm interior lighting, and walk-in access.
- Furnished all eight homes with distinct room palettes, beds, desks, storage, bookcases, and home-specific details. Furnished the Chocolate, Weapons, and Healing shops with counters, displays, and themed products; added gallery display plinths, a chocolate collection counter, and a decorative spin wheel to the lobby interiors.
- Added eight named static home residents and three static shopkeepers to make the village read as inhabited. They are visual displays; NPC behavior is later work.
- Replaced floating-only sign text with raised 3D stroke lettering on all 16 lobby, pad, shop, and Town Heart signs; updated the generator's `label` helper to match. Removed blank GUI overlays from the live signs.
- Replaced the heart's stepped block plinth with round display tiers, removed an old trim slab that obscured its point, and added a continuous gold outline around the heart silhouette.
- Moved the three Chocolate Shop facility displays to the forecourt edges and added a clear centered approach to the entrance.
- Reviewed fresh Studio captures of the heart, home exterior, shop interior, and creature gallery. Moved the shop display cabinet to the rear wall and corrected home bed/bookcase placement so furnishings no longer crowd the entry side.
- Added raised 3D lettering to all 16 sign plates after SurfaceGui text remained blank in Edit captures; shop, gallery, heart, and matchmaking labels are now readable in the viewport.
- Moved the Character Gallery to the left edge of the lobby so it no longer blocks the spawn-to-matchmaking view. The four pads, both character displays, and service pavilions stay in the plaza.
- Reviewed fresh captures of the heart, home exterior, shop interior, creature gallery, and lobby arrival path. Corrected the visible layout issues found during those reviews.
- Confirmed the live Phase 1 model contains 2,743 descendants, eight furnished home interiors, three furnished shop interiors, three lobby building interiors, eight home residents, three shopkeepers, the sculpted heart, and 16 raised-letter signs. This was a structural count only; gameplay testing remains deferred.
- Reviewed a fresh aerial view of the enclosed town. The Chocolate King display was moved off the straight main road, and the follow-up viewport capture confirms the road is clear.
- Added a static 80-descendant Caramel Golem boss concept model to the town creature gallery on a cocoa plinth with a gold side ring. Its scale and display base were refined in viewport review; this remains an unfinalized concept.
- Recorded the owner's expanded visual targets: larger town and lobby, more houses, 45 zombie types, 33 boss types, 100 chocolate types, weapon designs, and lobby showcase boards/models. No later-phase behavior has been started.
- Expanded the town footprint to 480×600 studs and the lobby floor to 300×260 studs; rebuilt the visible perimeter caps and open gate location, and added four invisible collision bounds around each area.
- Expanded the NPC housing ring to 16 furnished homes with individual porch/window details and connected footpaths.
- Moved the Town Heart off the straight main road into a side plaza, enlarged its heart silhouette, refined the plinth materials, and added a paved connector.
- Added a lobby Chocolate Vault with 100 named chocolate designs, 16 weapon design models, visual-only crafting table/scrapper/mixer exhibits, and three static leaderboard displays. Reviewed the entrance view; the central aisle is clear.
- Added a Dark Cocoa Stalker zombie concept on a dedicated plinth at the expanded town edge.
- Added hand-built Mint Frost Ripper and White Chocolate Phantom zombie concepts and a Choco Dragon boss concept after the Studio asset-generation jobs failed to reach the edit datamodel.
- Confirmed transparent, collidable boundaries on all four sides of the town and lobby. The south town gate remains open between the visible gate leaves.
- Separated the lobby from the town/map: moved the lobby and its invisible boundary walls 900 studs east, retaining its own independent Lobby Island/Lobby Floor base. Added the repeatable targeted pass at `studio/Phase1SeparateLobbyMapPass.luau`.
- Expanded the isolated lobby floor/base to 360×320 studs and aligned its four invisible border walls with the floor edges so there is no walkable apron beyond the border. Removed the central chocolate fountain and added paved entry/center/side footpaths.
- Replaced the four thin ring pads with four square, touch-to-join queue pads. Added the server-side queue service: up to four players per pad; the first player activates the pad's invisible collidable walls; more players can join via the outside touch plate; queued players can leave with a ProximityPrompt. Queue-to-map teleporting is not connected yet.
- Converted the Character Gallery pavilion to a Character Shop, with raised 3D shop lettering and the existing character displays/counter. Retained the Daily Spin wheel pavilion and the 100-design Chocolate Vault showcase.
- Queue geometry and script structure were inspected in Edit mode. Gameplay touch behavior was not tested, as requested.
- Reworked the lobby into an outdoor bakery-market hub based on Bake or Die references: removed `Lobby Island`, `Lobby Floor`, and the enclosed Chocolate Vault hall; replaced the slab with 288 sand ground tiles; built a compact Choco Bakery kiosk with mixer/oven/shelf details and six sample chocolates; and added a quest board. The Character Shop, Daily Spin, four square queues, and invisible border remain.
- Preserved all 100 named chocolate designs in `ServerStorage.ChocoChaosChocolateCatalog`; six are displayed at the bakery counter. The research links and size plan are in `LOBBY_DESIGN_REFERENCES.md`.
- Reduced the lobby to 320×280 studs, replaced the 288-tile ground with a 224-tile layout, aligned the invisible border to its new edges, and added cocoa-brick perimeter walls with frosting caps, sprinkles, and bonbon medallions. Anchored all static lobby character-display parts.
- Wrote the ten-phase roadmap in `FULL_GAME_PLAN.md`, keeping Phase 1 active and gameplay tests deferred to Phase 9 per the owner's preference.
- Current structural count: 4,941 workspace descendants (4,607 under `ChocoChaos_Phase1`); 16 NPC homes, 100 named chocolate designs, 16 weapon designs, 11 zombie concepts, and 3 boss concepts. This is a structure count only; no gameplay tests have been run.
- Latest lobby pass: continuous 36-stud chocolate walls now enclose all four edges with no gate. The lobby keeps exactly four square pads and three builds (bakery, Character Shop, Daily Spin), one connected premium cobble path, and three small 3D floor chocolates. Removed the extra chocolate collection pavilion, collection/exhibit displays, quest board, entrance arch, and plaza slab. Static lobby display characters remain anchored.
- Current structure review: 4,689 workspace descendants (4,355 under `ChocoChaos_Phase1`), 224 ground tiles, 372 chocolate wall parts, 130 premium path parts, four queue pads, and three floor chocolate models. Character display scan found zero unanchored parts. This was an Edit-mode structure/viewport review, not gameplay testing.
- Saved the latest Studio place to `Downloads\\Place1.rbxl` and synchronized the project copy at `CHOCO_CHAOS.rbxl`; both are the same 1,876,570-byte file as of 2026-11-22.
- Latest user-requested lobby update: aligned the bakery, Character Shop, and Daily Spin pivots to face south into the shared courtyard; rotated the Daily Spin pavilion's physical entrance to face the route and connected it to the pavers. Queue service now accepts touch on both the 34×34 square pad and its outer join plate, keeps four player capacity, activates the invisible walls, updates the status board, and leaves through the prompt. Queue functionality remains untested per the owner's request; teleporting to a match is still unwired.

### Remaining
- Finish shop and full-map visual sign-off; the current gate/road and lobby arrival views have been reviewed.
- Build the remaining creature catalogs: 34 zombie designs and 30 boss designs to reach the requested 45 and 33 visual targets. These are display concepts only; the combat roster schedule remains open.
- Save as separate Roblox places when Phase 2 matchmaking begins; currently both visual areas remain in one place file.
- Add NPC purchase sound and chocolate showcase animation with the later shop/economy behavior phases.
- `CHOCO_CHAOS.rbxl` and `Downloads\Place1.rbxl` now both contain the latest saved scene.
- Review remaining small details across the full map, including creature scale and the outlying landscape. The aerial review confirms the enclosure, single open gate, straight road, Town Heart, homes, shops, and outer landscaping are present.
- Complete final visual sign-off for original player, zombie, and boss model presentation. Chocoman, Chocogolem, Chocolate Walker, Cocoa Runner, Chocolate King, and the Caramel Golem concept have detailed models; other creature roster entries remain concept models, not an approved spawn schedule.
- Verify Phase 1 deliverables and close any visual blockers before moving on.

### Next
Continue Phase 1 with the remaining visual review and the requested zombie/boss catalog designs. Gameplay testing remains deferred. Stay in Phase 1 until the visual foundation is complete.

### Planning update — 2026-11-22
- Rewrote `FULL_GAME_PLAN.md` as the detailed 10-phase plan, with a clear “requested / built / remaining” status, current lobby and town layout, approved survival rules, and phase exit gates.
- Added the owner-requested match loop: players operate and restock the Chocolate Shop, NPCs buy available chocolate, players earn points/Choco Coins, injured players buy healing at the Healing Shop, and players buy guns from the Gun and Weapons Shop.
- These sales, points, healing, and gun purchases are planned features only. The buildings and machine models are visual foundations; prices, healing effects, stock rules, and transaction systems are not implemented or approved yet.
- Planning assumption: “points” refers to the existing Choco Coins, to avoid introducing an unapproved second currency. Confirm this before building a separate points score.
- Phase 1 remains active. No gameplay test was run and no phase transition occurred.


### Owner-approved follow-up — 2026-11-22 (source authored; Studio application pending)

- Reworked the four queue pads into fixed Solo, Duo, Trio, and Squad modes with capacities 1/2/3/4, a 20-second countdown, and a BillboardGui attached directly to each physical pad. Countdown completion shows a ready state; matchmaking teleport remains unwired for Phase 2.
- Authored a town polish pass to add eight furnished NPC homes (target 24 total), brass-edged road details, a defined Town Heart plaza, and a direct Chocolate Shop forecourt connector.
- Authored a Chocolate Shop interaction pass with an open-front doorway shell, two framed display windows, a hinged door assembly, doorstep, counter, and display shelving.
- Added a server script to animate the shop door open/closed and a client HUD script with Settings, Chocolate Collection, and Inventory buttons. Settings has a local master-audio toggle; Chocolate Collection and Inventory show empty states until their data systems are implemented.
- Added studio/PHASE1_UPDATE_INSTALL.md with exact Roblox Studio application steps.
- These are committed source changes only. They have not been executed in Roblox Studio, the live scene has not been saved, and the binary .rbxl has not been modified by this session.
- No Play session, gameplay test, matchmaking teleport, or later phase was started.


### Repository-first full-game source work — 2026-11-22

- Owner requested completing the game's source implementation in the repository before generating the final .rbxl. Existing map geometry must be preserved when Codex merges source; code-only Rojo output is not the finished map.
- Added Rojo source mapping, shared approved configuration, server-authoritative profile persistence for lobby Choco Coins and purchased characters, global OrderedDataStore leaderboards, match state from CHOCO_MATCH_V1 teleport data, and the approved 5-minute day / 5-minute night cycle through Day 333.
- Added source matchmaking for four physical touch pads, each with four-player capacity, 30-second countdown, first-player host, host-selected difficulty, reserved-server teleport contract, and failure recovery.
- Added client queue selection and global leaderboard presentation.
- Match PlaceId remains 0 until the separate match Place exists; matchmaking correctly refuses to launch while it is unset.
- This is source implementation, not a tested or complete game. Zombie AI, wave spawn configuration, loot, damage/health systems, any-combination mixing/material yields, chocolate sales, crafting costs, shop prices/effects, match settlement, and rejoin behavior remain.
- No Play test or gameplay test was run.


### Survival AI source foundation — 2026-11-22

- Added a data-driven zombie AI service that clones combat-ready templates, pathfinds from the single open gate, targets living players, configured defenses, and the Town Heart, and clears surviving zombies at sunrise.
- Added Town Heart damage handling and the Day 333 match-end hook.
- Added an explicit wave-config schema. It is intentionally empty until approved wave counts, creature unlock days, and boss schedules are provided. Combat templates must supply their own Humanoid, root, health, speed, attack, and drop attributes; no balance values were fabricated.
- The Town Heart's Health attribute and combat-ready zombie templates are not yet present in the current visual map, so the AI engine is not spawn-ready. This is an authored source foundation, not verified gameplay.


### Production, shops and rejoin source work — 2026-11-22

- Added MemoryStore-backed match sessions and per-player rejoin mappings. Matchmaking now reserves the match server explicitly, registers party members, and sends only the reserved-server teleport data. Match servers heartbeat their session and track the five-minute empty-server window.
- Added a lobby rejoin panel. Match state keeps temporary data when a player disconnects and rejoins the same running reserved server.
- Added ChocolateProductionService: server-validated creature processing, no recipe unlock; any-combination manual mixing, per-player finished-chocolate inventory, and stock-table restocking. Added a client production panel.
- Added ShopService: server-side Healing Shop and Gun and Weapons Shop purchase validation, match-wallet spending, healing application, and match-only weapon Tool grants with UnlimitedAmmo attribute. Added a client shop panel.
- Added the no-recipe-discovery mixing contract: any non-empty combination of processed creature materials can be mixed into a selected chocolate catalog item. CreatureProcessing and SaleCoins remain empty; MixOutputCount=1 and GrossPerPlayer payout are configured. NPC shoppers still need a customer rig and spawn settings.
- Rejoin is not crash-resilient yet: if the reserved match server process restarts, the service rejects rejoin because full match-state snapshot restoration is not implemented.
- Match PlaceId remains unconfigured; matchmaking is fail-closed. No Play test was run.


### Combat and defense source work — 2026-11-22

- Added CombatService and client weapon input. Server checks match membership, equipped tool, UnlimitedAmmo, configured Damage/Range/FireRate, rate limits, raycasts from the character, and only damages active zombie models.
- Added DefenseService APIs for crafting, placing, moving, repairing and loading turrets. Added team-crafted defense inventory to MatchStateService.
- Implemented the approved 200 AmmoBoxes-per-turret-load rule.
- Added TurretService for server-side target selection, line-of-sight checks, configured firing rate/range/damage, and ammo consumption.
- Added a crafting/defense client panel with craft, place, move, repair, and turret-load actions.
- DefenseConfig remains empty; no defense recipes, health, costs, repair prices, placement zones, or templates have been fabricated. Weapon Tools also need configured attributes and templates.
- No gameplay tests were run.


### Loot source work — 2026-11-22

- Added LootService with server-side proximity checks, one-search-per-location-per-match tracking, weighted loot-table selection, and validated reward handling.
- Added home search prompts and support for a future Rare Chests folder.
- Supported reward contracts: shared resource, match Choco Coins, finished chocolate, instant healing, and unlimited-ammo weapon Tool.
- Added client loot result notifications and LootConfig schema. LootConfig remains empty because reward amounts, weights/chances, healing amounts, weapon rewards, and chest spawn rules have not been approved.
- No gameplay test was run.


### Character shop and daily spin — 2026-11-22

- Added CharacterShopService with persistent purchase records, Choco Coin spending, shop proximity validation, ownership checks, and selection.
- Added CharacterAppearanceService to apply a rigged purchased character model on spawn when a matching ServerStorage template exists. Selected character is session-only; the first owned character is used as the default on a fresh session.
- Added DailySpinService with an atomic MemoryStore 24-hour cooldown, weighted reward selection, and Choco Coin/approved-character reward handling.
- Added Character Shop and Daily Spin client panels.
- CharacterCatalog currently lists Chocoman and Chocogolem, but prices and rigged character templates are absent. DailySpinConfig has no rewards, so the spin remains disabled until approved rewards are supplied.
- No tests were run.


### Queue and production integration correction — 2026-11-22

- Aligned runtime matchmaking with the physical queue modes: Solo 1, Duo 2, Trio 3, Squad 4; 20-second countdown; host difficulty selection.
- Matchmaking, reserved-server session records, rejoin teleport data, MatchState, and the queue client now carry the selected mode.
- Fixed production station lookup to use the actual Chocolate Shop interior. The incremental Studio pass now creates the required scrapper bowl, mixer bowl, and stock table top.
- The town visual pass now creates the functional Crafting Table and a visible team resource meter. DefensePlacementZones folder is created but remains empty until placement areas are approved.
- No runtime tests were run.


### Physical leaderboard integration — 2026-11-22

- Added LeaderboardBoardService to render live global OrderedDataStore results on the three physical lobby boards.
- Updated the lobby collections pass to name the boards Most Days Survived, Most Zombies Killed, and Most Choco Coins Earned, with matching leaderboard keys.
- Each board updates its five visible rows every 60 seconds with rank, player name, and value.
- The Studio collections pass still needs to be applied to the generated place; DataStore-backed live display has not been runtime-tested.


### Persistent Choco Coins integration — 2026-11-22

- PlayerDataService now records lifetime Choco Coins earned whenever it grants Choco Coins, while keeping refunds excluded from the earned total.
- Chocolate stock sales and Choco Coin loot now grant persistent profile currency.
- Healing and weapon purchases now spend the same persistent Choco Coins wallet shown in the HUD.
- Daily Spin rewards already use the persistent wallet and now inherit the same earned-total tracking.

- Aligned defense repair purchases with the persistent Choco Coins wallet; material costs are refunded if the coin spend fails.


### Physical NPC customer flow — 2026-11-22

- Added NPCShopperService with server-side customer rig cloning, pathfinding to the Chocolate Shop checkout, stock detection, and calls into the validated purchase/payout handler.
- Added Customer Spawn Point and Customer Checkout Point to the incremental Chocolate Shop Studio pass.
- Removed the old background-only auto-sale timer so stock sales are tied to shopper arrival.
- CustomerConfig uses owner-approved 22-second pacing and a maximum of 3 active shoppers; ServerStorage.ChocoChaosCustomerTemplates and approved sale prices/stock are still required before customers can purchase.


### Boss encounter source foundation — 2026-11-22

- Added BossService for configured boss nights and the Day 333 final-boss event.
- Extended ZombieService to spawn boss rigs from a separate ServerStorage.ChocoChaosBossTemplates folder while reusing server-side AI and combat.
- BossConfig is intentionally empty. Boss identities, schedule, rig templates, and health/movement/attack attributes remain to be configured.
- No boss testing was run.


### Build-order update — 2026-11-22

- Owner explicitly changed the workflow: implement the complete game source first, then use Codex to generate the final RBXL from the repository.
- The previous Phase 1-only gameplay freeze is superseded for source work. Keep phase tracking, but continue across the complete game.
- Final RBXL generation and Play testing remain deferred until the owner asks.


### Creature roster catalog — 2026-11-22

- Added all 45 PROJECT_BIBLE zombie design candidates to ZombieRosterConfig.
- Added all 33 PROJECT_BIBLE boss design candidates to BossRosterConfig.
- Roster names are now structured data for Codex/model asset generation. Gameplay stats, wave schedules, boss days, and abilities remain unconfigured.


### Weapon roster — 2026-11-22

- Added WeaponRosterConfig with all 16 exact owner-provided names: Knife; Sword; Desert Eagle; Revolver; Semi-Automatic Pistol; Pump Shotgun; Barrel Shotgun; sk12; ump; m416; akm; p90; minimum; laser gun; rocket launcher; grenade laucher.
- Preserved original spelling/capitalization. ShopCatalog.Weapons remains empty until matching Tool templates and approved prices are available.

- Corrected the 16 static weapon display names in Phase1LobbyCollectionsPass to match the exact WeaponRosterConfig names.

- Resolved NPC sale payout base from the owner's master-prompt rule: GrossPerPlayer. Each player receives the displayed chocolate price multiplied by the party-size percentage (100/75/60/50% for 1/2/3/4 players).


### Full-game source audit — 2026-11-22

- Fixed a critical bootstrap omission: BossService was required but never initialized, so scheduled boss nights and the Day 333 boss hook could not receive NightStarted events.
- Fixed the Day 333 final-boss boundary to read GameConfig.Survival.MaximumDay, matching the actual configuration schema.
- Fixed weapon purchases to spend the same persistent Choco Coins wallet as healing, character purchases, production sales, loot, and Daily Spin. The previous call used the separate match-only wallet, which had no active reward source and could make every weapon purchase fail.
- These are static source corrections only. No Play session, test, or RBXL generation was run.


### Full-game source continuation — 2026-11-22

- Added an idempotent Studio rig-generation pass for all 45 zombie roster entries, all 33 boss entries, Chocoman, Chocogolem, and a Chocolate Customer. It preserves custom rigs and deliberately omits combat stats, drops, and schedules. The pass has not yet been executed in Studio.
- Added TownHeartConfig with the owner-confirmed 100 starting HP and 1,000 maximum HP. TownHeartService now owns the health state, damage, world health bar, and proximity upgrade prompt. Upgrade amount and coin cost remain unset.
- CustomerConfig references Chocolate Customer and uses approved 22-second pacing with a maximum of 3 active shoppers; saved-place rig integration and sale prices/stock remain blockers.
- Added scale-aware spawn positioning for generated zombie/boss/customer rigs.
- Moved the Settings/Recipes/Inventory HUD into src/client so it is included by the Rojo source mapping.
- Updated Studio integration notes: source-mapped MatchmakingService and ChocolateShopDoor are authoritative; legacy studio scripts must not be installed as duplicate runtime services.
- No Play tests, RBXL generation, or publishing were run.


### Weapon and defense content pipeline — 2026-11-22

- Authored studio/GenerateWeaponDefenseTemplates.luau to create 16 original stylized candy/chocolate weapon Tools and five defense templates: Wooden Fence, Metal Fence, Spikes, Turret, and Advanced Turret.
- The generator uses WeaponRosterConfig IDs as Tool names and preserves existing custom templates.
- It intentionally leaves weapon Damage/Range/FireRate, prices, defense health, crafting/repair costs, and turret stats unset. Purchase and crafting systems remain disabled until approved configs are entered.
- The pass has not been executed in Studio; generated ServerStorage templates are still pending.


### Match-end flow — 2026-11-22

- Added MatchResultService to Bootstrap. It listens to MatchState.MatchEnded, records which players are eligible to leave the ended match, and sends a result payload to each remaining participant.
- Added a client result panel for Day 333 victory, Town Heart defeat, and other end reasons. It displays the day, mode, and difficulty.
- Added Matchmaking.LobbyPlaceId with a safe default of 0 and a server-validated ReturnToLobby remote. Teleporting remains disabled until the actual lobby PlaceId is supplied.
- No defeat/win reward values were created, and no runtime or teleport test was run.


### Static readiness validator — 2026-11-22

- Added studio/ValidateChocoChaosReadiness.luau. It audits the merged source tree, lobby/town structure, shop stations, queue pads, leaderboards, rig templates, config completeness, and place IDs.
- The validator is read-only: it reports PASS/BLOCKED/WARNING items and does not mutate the place or start a Play session.
- It has not been executed yet; no readiness result is being claimed.


### Survival reward and shop-cash economy — 2026-11-22

- Split permanent Choco Coins from temporary in-match Shop Cash.
- NPC chocolate sales now pay only Match Cash. Zombie kills never grant currency.
- Healing, weapon purchases, Town Heart upgrades, and defense repairs now spend Match Cash, which resets each match.
- Each completed in-game day is recorded once per player. At win or defeat, each participant receives 1 permanent Choco Coin per completed day survived.
- Best lifetime days survived is saved in the player profile and shown to all players in a server-created overhead badge with tier emojis.
- Loot and Daily Spin cannot grant permanent Choco Coins. Daily Spin is restricted to non-currency rewards.
- Static source change only; no Play test or RBXL generation was run. Chocolate sale prices and shop costs remain unconfigured, so the hard economy still needs a balance pass.


### 3D creature and chocolate catalog assets — 2026-11-22

- Added distinct 3D silhouette details to the 45-zombie / 33-boss rig generator.
- Added a stable 100-item ChocolateCatalogConfig and multi-part 3D chocolate model generator.
- Preserves custom Studio models when IDs match; generated models can be safely refreshed.
- Source only: Studio generation and visual inspection are still pending. Do not call models ready in the saved place until the scripts have been run and verified.


### Source hardening — 2026-11-22
- Fixed defense placement and move ground alignment in `src/server/Services/DefenseService.luau`: models now align using their full bounding-box bottom instead of assuming the PrimaryPart is centered at the base. This prevents offset templates from floating or sinking when placed/moved.
- No Studio sync, Play test, or RBXL generation was performed.


### Match interface, weapon presentation, and defense feedback — 2026-11-22

- Existing specialized HUD/shop/crafting panels were retained as the only active UI set; an experimental duplicate field interface was removed to avoid duplicate controls and world input handlers.
- Shop UI now shows item descriptions and weapon class/damage/range summaries, and its panel scales for smaller screens. Crafting/defense UI now scales and uses screen-coordinate ray conversion for touch placement.
- Inventory panel shows live consumable counts and carried/equipped weapon names.
- Weapon controller adds client-only candy-energy flash and melee slash feedback; server CombatService remains authoritative for hits/damage. Published animation IDs remain optional and blank slots use procedural pose fallback.
- Weapon template generator now produces more distinct stylized silhouettes for heavy launchers, laser weapons, shotgun-style blasters, compact pistols, and pulse blasters. Re-run the Studio generator after syncing.
- Placed defenses now display live health bars; turret ammo counters remain. Turret scanning is throttled to 10 Hz to reduce Heartbeat overhead.
- Loot weapon grants now attach the same combat attributes as shop purchases, preventing non-functional dropped weapons.
- Source changes only. No Studio sync, Play test, or RBXL generation was performed.


### Consumable boost feedback — 2026-11-22

- Added active-state attributes for Speed, Jump, and Damage boosts and a compact HUD indicator.
- Boost effects now expire on timer or Humanoid death, restore movement baselines, and use token checks to prevent stale callbacks from overriding later effects.
- No Studio or Play test was run.


## New approved feature scope — 2026-11-22
- Added BAG_VACUUM_SALVAGE_UPGRADES.md covering Starter Sack (6 slots), upgradeable sack tiers, Vacuum Bag (15 zombie capacity), contextual Drop/Throw, home-prop salvage and Scrapper deposits, server-authoritative gun reload/ammo, Town Heart upgrades and shop equipment progression.
- This scope is partially implemented in source: six-slot carry inventory and home salvage/scrapper now have server services; a Studio generator creates carry tools, pickup props, furniture and the scrapper. Sack storage/upgrades, Vacuum capture/throw, reload, Town Heart/shop upgrades and Studio execution remain incomplete; do not describe the whole scope as playable.


### Defense placement usability — 2026-11-22

- Crafting UI now overlays local green floor markers/outlines over valid invisible placement zones during place/move mode. Markers clear on success, closing the panel, leaving the crafting area, or match end; failed placement keeps the mode active for correction.
- Updated town layout generator output to match the current source configuration state. No Studio visual test performed.


### Readiness and balance audit — 2026-11-22

- Source config comments now identify shop, consumable, defense, and weapon values as draft values awaiting owner balance review.
- Confirmed the Match Cash economy is blocked because ChocolateRecipeConfig.SaleCoins is empty. Hard blockers also include both PlaceIds at 0, empty zombie waves and boss schedules, empty Daily Spin rewards, unset Town Heart upgrade amount/cost, and pending Studio-generated ServerStorage assets.
- Added client-only visible build-zone floor markers for defense placement/moving.
- No Studio Play test or RBXL update was performed.


### Final UI polish follow-up — 2026-11-22

- Inventory panel summarizes sorted consumables and weapons; boss bar is constrained for mobile; turret health/ammo labels no longer share the same vertical offset.
- No Studio or Play test was run.


## 2026-11-22 — Six-slot carry inventory source slice
- Added shared carry rules: six inventory/hand slots total, up to twelve matching Zombie/Wood/Metal items per stack. Starter Sack, Vacuum Bag and weapons are excluded from this stack limit.
- Added server-authoritative carry inventory APIs for reading, adding, selecting and dropping eligible stack items. Adds are all-or-nothing when space is insufficient to prevent partial-grant duplication.
- Added dropped-item world pickups with server-side match checks and a six-slot hand-slot HUD with keyboard/touch selection and Drop action.
- Added Starter Sack equipment grant to active match participants; its independent six-slot sack storage/upgrades are still pending.
- Connected the service through src/server/Bootstrap.server.luau.
- Not Studio-synced or Play-tested. No RBXL generated. Vacuum capture/throw, salvage/scrapper, ammo/reload, Sack storage/upgrades, Town Heart tiers and shop equipment upgrades remain pending.


## 2026-11-22 — 3D carry/salvage asset and runtime pass
- Added Studio generator `studio/GenerateCarryAndSalvageModels.luau` for the 3D Starter Sack and Vacuum Bag Tools, seven consumable pickup models, Turret Ammo Box, six salvageable furniture/metal templates, six props in each NPC home, and a Town Scrapper machine.
- Added `src/shared/Config/SalvageConfig.luau`, `src/server/Services/SalvageService.luau`, and `src/client/ChocoChaosSalvageFeedback.client.luau`.
- Salvage uses server-checked proximity and one-time claims. Carried Wood/Metal is deposited into the existing shared MatchState team resources at the scrapper; zombie stacks are not deposited.
- CarryInventoryService now grants the generated Starter Sack Tool when the asset exists and waits briefly for the player's Backpack.
- Added `studio/3D_ASSET_GENERATION_GUIDE.md` and extended the static readiness audit to check 45 zombies, 33 bosses, 20 weapons, 5 defenses, 100 chocolates, carry tools, item models, salvage props and new services. Corrected stale expected counts (20 weapons and 16 homes).
- Important: the Studio generator was committed but NOT run here. The actual generated assets are not confirmed in the live place; no screenshots, Play tests or RBXL save were performed.
- Still pending: Sack's separate 6-slot storage/upgrades, Vacuum zombie capture/15-slot storage/throw, weapon magazine/reload, mobile combat controls, Town Heart tiers, shop equipment upgrades and final visual/animation review.


### 3D asset generator review — 2026-11-22
- Hardened the additive generator so it preserves custom models/folders instead of overwriting them. Corrected upright can/lamp cylinder dimensions and per-home furniture pivot heights so generated props rest at the floor and wall paintings sit above it.
- Updated the readiness audit for all 20 weapon entries, the current 16-home town plan, the six salvage templates, eight pickup models and both carry Tools.
- Source review only. Studio execution and visual placement checks are still required before claiming the 3D assets are installed or working in the live place.


## 2026-11-22 — premium visual and interface polish source pass
- Added `studio/Phase1PremiumVisualPass.luau` for additive premium dressing on the current town/lobby, house frontages, bakery market kiosk and generated zombie/boss/character, fantasy weapon and chocolate catalog models.
- Added `src/client/ChocoChaosAmbientAnimation.client.luau` for low-amplitude local animation of explicitly tagged decorative props.
- Added `src/client/ChocoChaosUIRefinement.client.luau` for animated hub-panel opening, button hover/press feedback, gradients/strokes and soft background blur while preserving existing hub actions.
- Updated the 3D generation and animation guides with apply order and verification checklists.
- Source-only completion: no Roblox Studio execution, Rojo sync, saved RBXL update, screenshots, desktop/mobile Play test or placement review was performed. Do not mark the visual pass as live-installed until applied and checked in Studio.
- Next verification: run the new premium Studio pass after the existing base generators; inspect all house props, kiosk clearances, spawn arch, generated rig/tool/catalog details; then verify hub GUI mouse/touch flows and ambient motion performance.


### Premium visual pass follow-up — 2026-11-22
- Updated the Studio visual pass to polish the visible chocolate samples already cloned into the lobby bakery, not only the ServerStorage source catalog.
- Hardened the visual pass to use supported Part shape values.
- Expanded the static readiness validator to verify premium rig/weapon/chocolate/home/lobby dressing, visible sample clones, ambient tags and the new ambient/UI client scripts.
- No Studio run or Play test yet; these checks will only pass once source is synced and the visual pass has been applied to the saved place.


### Gameplay HUD follow-up — 2026-11-22
- Added `ChocoChaosGameplayUIRefinement.client.luau` for coordinated visual styling and responsive interaction motion across the match HUD, hotbars, carry inventory, shops and leaderboards.
- Added the gameplay UI LocalScript to the static readiness audit.
- No mouse/touch Play test or mobile viewport test has been performed in Studio.


## 2026-11-22 — cinematic map/model and procedural animation source pass
- Added `studio/Phase1CinematicDetailPass.luau` for a more lived-in town and lobby: pedestrian crossing and road drainage details; rear-side house water pipes, outdoor condenser and utility boxes; promenade benches, planters and directional signs; and additional cosmetic detail for generated character rigs, fantasy weapon Tools and chocolate catalog models/sample copies.
- The pass is additive and idempotent. It uses the original `House Volume` for home positioning and non-collidable decorative parts; it does not replace buildings, map geometry, salvageable props, prompts or gameplay settings.
- Expanded procedural zombie fallback animation by profile, including gait/idle variation, head turns and distinct Walker/Runner/Heavy/Crawler/Exploder/Boss movement. Added per-customer idle/browse/eat/happy variation and held-tool idle sway/movement bob.
- Added smooth match health-bar transitions/damage pulse and smoothed overhead zombie health bars. Ambient prop motion now supports foliage sway.
- Extended the readiness audit and generation guide with the new Studio pass, profile assignment dependency and desktop/mobile review steps.
- Important: source-only. Roblox Studio has not been run, assets have not been installed into the saved place, and no Play tests, screenshots or mobile performance checks have been performed. Published Roblox animation asset IDs remain blank in PresentationConfig.


### Carry and workshop model finish follow-up — 2026-11-22
- Extended the cinematic detail pass to label and finish the eight carry/survival pickup models, badge the six salvage templates and their generated home props, and add an enamel sign/status jewels to the Town Scrapper.
- Expanded the static validator to check these visual finishes as well as the previously added road, home, lobby, rig, weapon and chocolate detail.
- Source-only; verify pickup appearance and ProximityPrompt clearance in Studio after applying the pass.


### Lobby footprint and wet-road visual correction — 2026-11-22

- Corrected the cinematic lobby dressing to derive benches, planters and directional signs from the current `Lobby Floor` transform and dimensions. The previous hard-coded X≈752/1048 coordinates did not match the source map's X≈0 lobby footprint and could place those props far outside the island.
- Added six shallow, translucent asphalt reflections near the road edges, away from the crossing and drain grates.
- Extended `ValidateChocoChaosReadiness.luau` to check that every cinematic lobby prop remains inside the actual floor bounds and that all six road reflections were applied.
- Source-only correction. The Studio pass and validator have not been run in Roblox Studio; visual placement and runtime behavior remain unverified.


### Match HUD camera-resize resilience — 2026-11-22

- Updated `ChocoChaosGameplayUIRefinement.client.luau` to rebind its viewport-size listener whenever `Workspace.CurrentCamera` changes, rather than keeping a stale camera reference after respawn/camera replacement.
- The GUI now disconnects the active viewport and camera listeners when its ScreenGui is destroyed.
- Source-only; device/respawn viewport testing in Roblox Studio is still required.


### Fully wired lobby queue source and safer pad layout — 2026-11-22

- Fixed the queue-host assignment: the first player entering a pad is now the host and can choose the match difficulty.
- Removed the premature MatchPlaceId check from queue admission. Players can now join, form parties, select difficulty, see the countdown and leave while the real match PlaceId is still unset; only the final server reservation/teleport remains blocked and reports a clear message.
- Added server-authoritative LeaveQueue remote handling, a Leave Queue panel button, a direct Join Queue ProximityPrompt on each pad, and retained touch-to-join surfaces. Repeated touch events are debounced.
- Queue party state now reports member display names, current host, mode, capacity, difficulty and countdown. Host departure resets difficulty so the next host must choose it.
- Queue slot placement now follows each pad's local orientation. Active queue walls are released when the last player exits.
- Added `studio/Phase1QueuePadUpgrade.luau`: it derives the lobby perimeter from the actual Bake Or Die ground tiles and moves the four pads inward with at least 45 studs of edge clearance. It adds mode lettering, join lettering, corner bonbons, a floor medallion and a glowing beacon; cosmetic parts remain non-collidable.
- Expanded the static validator to check each pad's mode/capacity, touch surfaces, join/leave prompts, four invisible walls, model visuals, non-overlap, walkway clearance and 45-stud lobby-edge clearance.
- Source-only status: Roblox Studio has not run this pass here. Apply the Studio pass, sync the queue scripts, then test all four modes with multiple Studio clients. Match teleport still needs the real MatchPlaceId.


### Lobby compatibility and queue-pad clearance follow-up — 2026-11-22

- Moved the four matchmaking pads to the southern courtyard, away from the Daily Spin Pavilion and its entrance path. Join plates now sit on the near edge of each pad rather than sticking out beyond the floor; the full queue model must retain at least 45 studs of ground-edge clearance.
- Removed legacy static Queue Status billboards during pad regeneration so they do not overlap the server-created live queue status.
- Fixed `Phase1CinematicDetailPass.luau` to work with the final tiled Bake Or Die lobby, which replaces/deletes the old `Lobby Floor` part. It now derives the perimeter transform and dimensions from `LobbyGroundTile` parts.
- Expanded queue geometry validation to check every baked lobby path and the bakery, character shop and Daily Spin buildings for pad overlap.
- Added explicit controller selection paths and gamepad reconnect focus to the queue panel.
- Source-only. Run the refreshed Studio passes, sync the queue client script, run the validator and test with multiple Studio clients before treating pad spacing or matchmaking as installed/verified.


### Queue pad ambient motion — 2026-11-22

- The queue-pad Studio pass now tags its brass medallion for a slow rotation, its four corner bonbons for a small float, and its mode beacon for a soft pulse. These use the existing client-local `ChocoChaosAmbientAnimation` system; they remain anchored, decorative and non-collidable.
- Source-only; verify appearance and frame time in Roblox Studio after syncing the ambient client script and applying `Phase1QueuePadUpgrade.luau`.


### South-wall spawn correction and 3D arrival identity — 2026-11-24

- Found that the previous Bake Or Die builder placed LobbySpawn at Z −242, outside the continuous south chocolate wall (whose inner face is near Z −259). This would strand new spawns outside the lobby boundary.
- Updated the builder and final lobby pass to place LobbySpawn at (900, 1.5, −270), safely inside the wall and near the south courtyard.
- Added a physical welcome sign with CHOCO CHAOS lettering and chocolate/caramel support details on the wall's inner face. No gate opening or new path was added.
- Extended the read-only lobby validator to reject any spawn outside the inner side of the south wall and to require the welcome sign.
- Structural source checks only; the saved place needs the new passes applied and then tested in Roblox Studio.


### Final 3D page coverage and responsive layout — 2026-11-24

- Extended the main lobby ViewportFrame previews into Player Record stat cards, global leaderboard rows, inventory consumables, carried tool rows and the Settings audio switch.
- Added dedicated small 3D previews for medical kits, potions and abstract candy-fantasy tools in the lobby UI. Shop tool icons stay stylized and decorative.
- Fixed the 3D catalogue / character row layout to reserve the correct width for text, preview and action buttons. Compact screens use smaller 3D thumbnails and smaller action controls; the match shop does the same based on viewport width.
- Added a Reset of the lobby panel scroll position whenever a different page opens.
- Source-level Luau block-balance check completed on the shared UI module, queue, shop, HUD, main HubGui, 3D world-polish pass and lobby validator. This is not a Luau compiler / Roblox Studio test.


### Kid-friendly GUI polish — 2026-11-24 (source update; Studio application pending)
- Refreshed the lobby with brighter strawberry, mint, sky-blue, grape and lemon accents while keeping the chocolate theme and readable cocoa panels.
- Added a live selected-tab marker and distinctive colours for lobby navigation; shared buttons now highlight and animate on mouse hover and gamepad/keyboard focus.
- Improved the lobby's small-screen layout so the whole interface no longer shrinks to the earlier 58% minimum; the coin badge, brand and panel now adapt to narrow screens.
- Added a live search field to the 100-item Chocolate Collection with case-insensitive name/ID filtering, accurate result counts, empty-state messaging, and paging over filtered results.
- Made the Daily Spin page explain its actual reward behavior and show a clear “Coming Soon” state when no approved reward entries exist.
- Made profile lifetime-stat rendering nil-safe, highlighted the selected queue difficulty, colour-coded queue states, clarified unavailable shop items, and added clearer purchase-result feedback.
- Match HUD now uses phase colours for day/night/boss events and adjusts card sizing on smaller screens.
- Static source checks only. Roblox Studio Play testing, remote invocation checks, mobile touch tests, and saved-place application remain pending; no guarantee of live behavior is claimed.


### Daily Choco Coin wheel — 2026-11-24 (source update; Studio application pending)
- Replaced temporary cosmetic rewards with six persistent Choco Coin rewards: 1, 5, 10, 25, 50 and 100.
- Integer weights total 10,000: 1 coin 70%, 5 coins 27%, 10 coins 2.5%, 25 coins 0.4%, 50 coins 0.09%, 100 coins 0.01%.
- Rewards above 5 coins have a 3% combined chance; 100 coins is a 1-in-10,000 outcome per free spin.
- DailySpinService now grants coins through PlayerDataService.AddChocoCoins, updating the loaded profile and wallet attribute for normal autosave/persist-on-leave behavior.
- The lobby wheel displays the six amounts and publishes the odds. It remains one free spin per 24 hours; there are no paid spins.
- Source checks only; no Roblox Studio runtime, MemoryStore, DataStore or saved-place test has been performed.


### Ultimate 3D model pass — 2026-11-24 (source authored; Studio application pending)
- Added an additive final detailing pass for all 100 chocolates, 8 healing/supply pickups, 24 fictional candy props, player/customer/zombie/boss rigs, mixer and scrapper stations, Town Scrapper, Crafting Table, bakery mixer/oven, salvage props, carry tools and defenses.
- Chocolates gain silhouette-specific detail such as molded grooves, wafer ridges, caramel ribbons, sugar pearls, sprinkles, crystal garnishes and product plaques.
- Healing pickups gain case hinges/latches/corner guards, fabric wraps, glass/cork/foil potion fittings, revival-core details and a fictional sugar-cell supply-case finish.
- Character rigs gain tailored costume layers, chest piping, belts, cheek details, cuffs and shoes; Chocoman, Chocogolem and the Chocolate Customer receive distinct model-specific accessories.
- Fantasy prop models receive decorative enamel/candy finishes only; no realistic weapon mechanisms are added.
- Workshop fixtures gain polished bowl rims, control-panel trim, status lights, guard ribs, branded consoles, worktop edge binding, ingredient trays and oven fittings.
- New decoration parts are non-collidable, non-touchable and non-queryable. Original gameplay parts, prompts, balance attributes and the `.rbxl` checkpoint remain untouched.
- Added a read-only validator for asset coverage and decoration interaction flags.
- Source authored and statically checked; not yet run in Roblox Studio. No claim of photorealism or runtime success until the place is synced, visually inspected and tested.

- Follow-up review made the detail pass fully rerunnable without growing model bounds and extended the salvage detailing to the furniture clones already placed inside NPC homes.

### Second-stage 3D model craftsmanship — 2026-11-24

- Added studio/Phase1PhotorealCraftsmanshipPass.luau as a separate rerunnable detail layer after the existing ultimate model pass.
- Enhanced all 100 chocolates with individual tray bases, brass lips/feet, maker details and style-specific ganache, shell, wafer, praline or pearl geometry.
- Enhanced eight healing/supply models with gauze winding, case edges/hinges/rivets, potion stopper/glass/liquid/label details and a clearly fictional sugar-cell crate finish.
- Added tailored outerwear seams, buttons, shoulder pieces, cuffs and small face accents to all generated character, customer, zombie and boss rigs.
- Added strongly candy-fantasy, non-functional ornamental geometry to generated weapon-like props; no real-world loading, trigger, chamber or firing mechanisms are created.
- Added stitching/buckles to carry gear, wood/metal finish to salvage furniture, pedestal armour to defenses, and dimensional fittings to mixer/scrapper stations, bakery machinery and Crafting Table.
- Added studio/ValidateChocoChaosCraftsmanship.luau to check required model-family coverage and ensure every new detail part is non-collidable, non-touchable and non-queryable.
- Updated the 3D generation guide and installation order. Source-only: Roblox Studio execution, visual inspection, Play testing and saved RBXL changes have not been performed. Result should be described as high-detail stylized Roblox 3D, not photoreal imported meshes/PBR.



### Town chest and supply crate craftsmanship coverage — 2026-11-24

- Extended the second-stage craftsmanship pass to decorate the six visible Town Rare Chests and two Ammo Supply Crates as well as the ServerStorage salvage templates and NPC-home salvage props.
- Extended the read-only validator to require all eight town chest/crate instances and include their detail folders in the safety audit.

### Town expansion, grand avenue and gate upgrade — 2026-11-24

- Added studio/Phase1TownExpansionAndGrandGatePass.luau as a separate rerunnable town-map pass.
- Expanded Town Ground and perimeter bounds to 600 x 700 studs and extended the existing wall/tower/battlement ring while preserving a wide southern opening.
- Added up to eight new furnished NPC homes (33-40) in the new east/west residential strips. Placement checks existing home model bounds to avoid overlap.
- Widened the existing Main Road from its prior 34-stud width to 54 studs and extended it to the entrance, with edge inlays, center dashes, sidewalks, roadside lamps/trees and an entrance crosswalk.
- Rebuilt the Town Heart plaza with a multi-tier stone/brass platform, inlay rings, entry steps, carved lamp pylons, benches, planters and a dedicated plaza sign. The existing Town Heart model, health attributes, prompts and service are preserved.
- Enlarged the south gate posts/arch and added open ornamental gate leaves, a welcome plaque, lanterns, crest and threshold paving. The road's central passage remains open.
- Added studio/ValidateChocoChaosTownExpansion.luau to check 40 homes, road width, perimeter alignment, gate opening, Town Heart plaza and decorative interaction flags.
- Source-only: Roblox Studio execution, visual inspection, walking clearance checks, Play testing and saved RBXL changes have not been performed. The tracked place checkpoint is preserved.

### Zombie animation, sack storage and Vacuum Bag integration — 2026-11-24

- Extended the client zombie presentation with spawn pulse/reveal, procedural idle and locomotion, staged attack wind-up/strike/recovery, hit flash/recoil and fallback death slump. Published clip IDs remain blank; procedural fallbacks are used.
- Reworked server ZombieService to validate active targets and apply melee damage at a delayed strike check rather than immediately when the attack action begins. Path calculations are throttled, and night spawns are directed to the outside of the expanded south gate.
- Added server-authoritative Starter Sack storage separate from the six hand slots: six independent storage slots, 12 per matching stack, store/withdraw UI actions, persists across character respawn and clears at match end.
- Added VacuumBagService with equipped-tool/range/line-of-sight/living-target/cooldown/capacity checks, a 15-creature roster-ID capture inventory, and safe-release checks for town ground bounds, teammate spacing and obstruction. Bosses / Exploders / CaptureImmune templates are excluded by default.
- Added the Carry Equipment HUD, source-mapped VacuumBagService initialization, a LootService Equipment reward branch for an explicitly configured Vacuum Bag grant, and studio/ValidateZombieAndBagSystems.luau.
- Updated ConfigureCreaturePresentationProfiles to assign default Vacuum eligibility to ordinary Walker / Runner / Heavy / Crawler profiles only.
- No default Vacuum Bag shop price/loot chance, zombie combat stats or wave schedules were invented. ZombieWaveConfig.Waves is still empty and templates still need owner-approved MaxHealth / MoveSpeed / AttackDamage / AttackRange / AttackCooldown attributes.
- Source-only status: scripts have not been executed in Roblox Studio; Play-mode animation, spawn, hit timing, capture, release, respawn and multiplayer tests remain outstanding. The tracked CHOCO_CHAOS.rbxl checkpoint is preserved and unchanged.



## Town interiors and shop craftsmanship — 2026-11-24
- Added `studio/Phase1TownInteriorsAndShopCraftsmanshipPass.luau` for detailed, walk-in cutaway interiors across the NPC homes and all three town shops.
- Each NPC home receives a coordinated interior layout with layered timber flooring, room-shell walls, front window glazing, ceiling beams, warm lighting, a living room, sofa and coffee table, bedroom with bed/mattress/quilt/pillows, bedside cabinet and lamp, kitchenette with cabinets/sink/tap/backsplash, dining nook, bookcase and framed wall art.
- Gun and Weapons Shop and Healing Shop receive open walk-in interior shells, counters/registers, display cabinets, glass shelves, product plinths, category plaques and ceiling lights. Chocolate Shop production fixtures and the existing interaction shell are preserved and receive decorative finishing only.
- A small drain-grate detail layer is added to the existing main road without changing its width or alignment.
- Pass is additive/repeatable and refreshes only folders marked with its ownership attribute. Existing gameplay objects, prompts, loot, shop services and map placements are preserved. It must be run after the town expansion, shop interaction and town/lobby realism passes.
- Source-only status: the script has been committed but has not been run in Roblox Studio. House/shop interior visibility, collision clearance, lighting and performance still require Edit-mode visual inspection. No Play test or RBXL replacement was performed.


## GUI-only matchmaking controls — 2026-11-24

- Updated `src/server/Services/MatchmakingService.luau` and `src/client/ChocoChaosQueue.client.luau`.
- Queue status is screen-GUI based; legacy physical status signs and Leave Queue prompts are removed at service initialization. Touch-to-join and the accessible Join Queue prompt remain.
- Added host-only Start and Cancel controls. Start validates the chosen difficulty and full party capacity, then begins the configured 20-second countdown. Cancel stops the countdown; a party-size change also cancels it.
- Every queued player retains a Leave button. The server owns host identity, party membership, countdown timing and launch validation.
- MatchPlaceId remains 0, so teleporting is intentionally unavailable until the match place is configured.
- Source-authored only. Studio application and all Play/multiplayer tests are deferred per owner instruction.


## Queue UI and creature defeat polish — 2026-11-24

- Queue GUI now shows a server-countdown progress strip and prevents the host from pressing Start until a difficulty is selected and the party is full for its mode. Cancel is only available during the active countdown.
- Creature presentation now includes a non-graphic cocoa/gold sprinkle burst, a warm highlight, and a delayed local dissolve after the death pose. Temporary VFX objects are cleaned up.
- Updated source files: `src/client/ChocoChaosQueue.client.luau`, `src/client/ChocoChaosPresentation.client.luau`.
- Source-authored only; Studio sync, visual inspection, Play tests and saved RBXL integration remain pending.


## Boss health presentation — 2026-11-24

- Added a boss-only overhead nameplate and live health bar showing display name and current/max health. Health changes animate smoothly; the bar changes color at low-health thresholds.
- The boss bar collapses and cleans up when the boss is defeated. Normal zombies do not get the additional boss UI.
- Updated: `src/client/ChocoChaosPresentation.client.luau`.
- Source-authored only. Boss config/rig/spawn setup is still incomplete; no Studio sync, visual inspection or Play test has been performed.


## Creature readiness audit — 2026-11-24

- Added `studio/AuditCreatureReadiness.luau` as a read-only Studio Edit-mode diagnostic.
- It checks generated zombie/boss templates for required rig parts and positive combat attributes, validates wave template names and difficulty keys, and checks boss schedule references.
- Current source still intentionally leaves wave schedules, boss schedules, and combat balance unconfigured. The audit reports those gaps; it does not fill them with invented values.
- Source-authored only. Script has not been executed in Studio; no visual or Play testing performed.


## Match shop asset audit — 2026-11-24

- Added `studio/AuditShopAssets.luau` as a read-only diagnostic for healing/weapon shop catalog integrity.
- Checks price validity, consumable definition links, weapon roster/stat links, and the actual Tool templates expected by `ShopService` in `ServerStorage.ChocoChaosWeaponTools`.
- Reports unlisted consumables and missing assets without changing project data. Draft shop prices remain subject to owner balance review.
- Source-authored only; not executed in Studio and no Play tests performed.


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


### Latest code hardening
- Hardened `DefenseService` against NaN/infinite positions, distances, resource costs, health, and repair values; no balance values changed.
- Source update commit: `3de636bc13fb72a323c14d6f7e3dc9518031a2ae`.
- Static source review only. Studio and Play testing remain deferred until requested.


### Latest code hardening
- Hardened creature spawn requests, finite combat template stats, and AI target-distance validation in `ZombieService`.
- Source update commit: `e66b7a135e0d491d3113eae19f8e0a2d12fe2f30`.
- Source review only; no Roblox Studio or Play testing performed.


### Latest code hardening
- Hardened Town Heart finite health/damage and upgrade-proximity validation, with one-shot defeat handling. Existing approved baseline health values retained; upgrade values remain unset.
- Source update commit: `c9c8302d9184b5e66aee9d57e592baf3d5e32ac1`.
- Static source review only; Studio/Play testing remains deferred.


### Latest code hardening
- Added consumable definition/effect validation, safe healing amount checks, and finite teammate-revival position checks.
- Source update commit: `c84d84e6db6260b86af92fe16044be98c7b2db9e`.
- Static source checks only; Studio and Play testing remain deferred.


### Match shop transaction and eligibility hardening — 2026-11-24
- Hardened shop purchases to require a living active participant and finite, valid shop geometry.
- Validated item IDs, prices and weapon combat stats; prepared weapon Tools before charging and added a refund path if delivery fails.
- No balance values changed. Static source review only; Studio/Play testing remains deferred.


### Match state economy and inventory validation — 2026-11-24
- Added finite whole-number checks and overflow-safe counter updates across match cash, team resources, drops, chocolate inventory/stock and crafted defenses.
- Team resource costs are fully validated before any deduction; player getters safely handle invalid/departed references.
- No reward, recipe, resource or balance values changed. Source review only; Studio/Play testing remains deferred.


### Loot reward and search reliability — 2026-11-24
- Added finite loot-weight/reward validation, living-player eligibility and safe finite-distance/model checks.
- Hardened weapon reward preparation/delivery and made failed reward grants release the searched-location marker.
- Existing loot tables and balance unchanged. Source review only; Studio/Play tests remain deferred.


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


## Loot weapon reward bug fix — 2026-11-24

- Corrected `LootService` to look up weapon combat stats from the existing WeaponRosterConfig map using the reward ToolTemplate ID; the old undefined `stats` reference blocked weapon loot rewards.
- Invalid or unknown ToolTemplate IDs now fail closed before cloning. No loot weights, rewards or balance values changed.
- Commit: `4cc44fc27a893d1e4f41cad17a547b05dd79f583`. Static source review only; Roblox Studio/Play/multiplayer tests remain deferred.


## Chocolate production interaction safety — 2026-11-24

- Production actions now require a connected, living match participant. Station proximity checks validate BasePart geometry and finite positions/distances; positive whole-number validation rejects non-finite values.
- No recipes, costs, outputs, prices or payout balance changed. Commit: `505e5fa33de2eb1deb22b5daba2c9398f1c1e385`. Static source review only; Studio/Play/multiplayer tests remain deferred.


## Persistent player profile data safety — 2026-11-24

- Profile loading now normalizes malformed/non-finite stored currency and best-days values safely; duplicate approved character IDs are removed.
- Invalid session-lock expiry metadata no longer blocks acquisition indefinitely. Profile progression and wallet mutation APIs reject NaN/infinite values, and coin awards check the resulting balance before mutation.
- No valid balance, economy rule or progression value changed. Commit: `ed49a510014314c3ee0a07e110a2b59b3e4ebf60`. Static source inspection only; no Studio/Play/multiplayer/DataStore live tests or saved-place integration were performed.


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


### Current implementation boundary

The requirements above are now recorded as the project's completion and security acceptance criteria. This documentation update does not itself implement or verify every system. Existing known blockers, missing Studio-generated assets, unconfigured content/economy values, PlaceIds, and deferred runtime tests remain blockers until individually resolved and verified.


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

- Reconciled the weapon catalog to 20 source entries: the exact 16 master-prompt names plus four later owner-approved fantasy additions. Removed only four undocumented extra entries; no approved IDs or draft values were changed.
- ShopService omits catalog entries without valid matching roster combat stats, preventing phantom weapons from appearing in the shop.
- Prices and combat values remain draft and are not release-approved. Studio tool generation and saved-place asset verification remain outstanding.
- Static source/config review only. No Studio, Play, combat, or saved-place tests were run.


## Unapproved loot and salvage defaults disabled; approved customer pacing preserved — 2026-11-27

- Removed unapproved default home/chest/ammo-crate reward tables and their invented weighted chances/amounts. Loot prompts remain absent until an approved non-empty table is configured.
- Emptied SalvageConfig.Items rather than using unapproved wood/metal yields. SalvageService attaches prompts only to props whose ScrapId exists in the approved config.
- Preserved owner-approved customer pacing (22-second interval, maximum 3 active shoppers); sale prices/stock and the customer rig remain required for actual purchases.
- Carry capacities, stack limits, six-slot sack and 15-capacity Vacuum Bag rules were not changed.
- Static source/config review only. No Studio, Play, economy, NPC pathfinding, or saved-place tests were run.


## Readiness validator count correction — 2026-11-27

- Corrected the read-only readiness validator's weapon roster count and combat-attribute summary to expect all 20 approved source entries.
- No Studio validator execution or Play test was run.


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


## Matchmaking readiness audit alignment — 2026-11-27

- Corrected `studio/ValidateChocoChaosReadiness.luau` to match the current owner-approved GUI-only queue design. It no longer treats a physical Queue Status Sign or Leave Queue ProximityPrompt as required; Start, Cancel, Leave, party status, and countdown are handled by the screen GUI.
- Tightened the join-plate check so `JoinQueuePrompt` must be an actual ProximityPrompt rather than merely an object with the expected name.
- This removes a false readiness blocker caused by a stale Phase 1 physical-sign expectation while preserving the four-pad, touch, queue-wall, and join-prompt checks. Static source inspection only; the Studio validator has not been executed and no Play test was run.


## NPC shopper sale-config contract fix — 2026-11-27

- Fixed `src/server/Services/NPCShopperService.luau`: `firstStockedItem()` referenced the removed `SaleCoins` field while the authoritative `ChocolateRecipeConfig` and purchase payout service use `SaleMatchCash`.
- Updated the shopper lookup to `ProductionConfig.SaleMatchCash[itemId]`. This prevents the customer spawner from silently ignoring all stocked products after sale values are eventually configured.
- Verified by source inspection that `ChocolateRecipeConfig.SaleMatchCash` exists and `ChocolateProductionService.TryCustomerPurchase()` uses the same key. No sale values were added; `BalanceApproved=false` and empty sale tables remain fail-closed.
- No Studio session, Play test, RBXL modification, or publish was performed. Runtime customer movement/purchase verification remains pending.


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


## Matchmaking countdown hardening — 2026-11-27

- Closed a server-side queue-control gap: repeated `Start` requests can no longer reset an active countdown, and difficulty changes are rejected until the host cancels that countdown.
- Updated the queue GUI to disable difficulty selection while a countdown is active, matching the server rule. Server validation remains authoritative if a modified client still sends the requests.
- Static source review only; no Studio Play test or multiplayer test was run.


## Character purchase concurrency hardening — 2026-11-27

- Serialized character purchases per player so overlapping/retried RemoteFunction calls cannot both pass the ownership check and charge for the same character.
- Purchase lock is released on both normal and unexpected error paths and cleared when the player leaves. Existing price approval, proximity, ownership, rig-availability, and rollback checks remain intact.
- Static source review only; purchase behavior still needs owner-authorized Studio testing with configured catalog values and character rigs.


## Citizen night shelter insertion fix — 2026-11-27

- Fixed a phase-token omission in `CitizenService` for resident models added to the home folder while it is already Night. `hideAtNight` requires the current phase token; without it, the new resident was rejected by its own stale-call guard and remained visible instead of sheltering.
- Newly added residents now pass the current token, matching the existing phase-refresh path. Static source review only; citizen movement and visibility still require Studio runtime verification.


## Teammate revive concurrency guard — 2026-11-27

- Added a per-target revive lock in `ConsumableService`. Two different living teammates could previously pass their own per-player item-use locks and concurrently call `LoadCharacterAsync()` for the same eliminated teammate.
- The target lock now serializes that operation and is released after successful revival, validation rejection, or an unexpected error. The existing per-user item-use lock and item refund-on-failure behavior remain in place.
- Static source review only; no Studio or multiplayer revive test was run.


## Explicit profile-load terminal failure state — 2026-11-27

- Updated the `PlayerDataService.load` wrapper so an unexpected exception from profile acquisition sets `ProfileLoadFailed=true` while the player is still connected. Previously this exceptional path logged and returned without publishing a terminal status, leaving match-result settlement to poll for its full 45-second timeout.
- Normal retry exhaustion and successful profile loading behavior are unchanged. Static source review only; DataStore failure and match-settlement behavior still need runtime verification.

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

- Removed the module-load-time Town `WaitForChild` from `CitizenService`. Town lookup now occurs only when the service is initialized, and a missing Town cleanly disables citizen presentation for that Place.
- This unblocks the shared Bootstrap require chain in the intended separate Lobby Place, where Town is not required. The Match Place path still initializes residents normally when its Town folder exists.
- Static source review only. Roblox Studio sync, validator, Play, multiplayer, and cross-Place teleport tests remain outstanding.


## Match Place missing-landmark startup safety — 2026-11-28

- Replaced the Town Heart service's unbounded map `WaitForChild` chain with guarded `FindFirstChild` lookups and a clear warning/early return when the Town Heart model is absent.
- Prevents one missing map landmark from yielding the Match Place bootstrap before the remaining gameplay services initialize. The readiness validator remains responsible for flagging the missing Town Heart as a blocker.
- No gameplay values or Town Heart mechanics changed. Static source review only; Studio and runtime tests remain outstanding.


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

- PlayerRemoving now waits for an in-flight initial profile load as well as an in-flight save before deciding whether the departing Player has a profile to flush. This closes a gap where an early disconnect could clear the departed marker before the load finished acquiring/releasing its session lease.
- Same-server prior-profile lookup ignores the joining Player instance itself and waits only for a distinct departed instance with the same UserId, avoiding a self-wait if the current player disconnects while its load is running.
- No profile fields, persistence schema, currency rules, or gameplay balance changed. Static source inspection only; DataStore and multiplayer runtime tests remain outstanding.


## Character shop mutation serialization — 2026-11-28

- Unified the per-player lock across character purchases and selections so overlapping RemoteFunction calls cannot interleave character ownership, appearance application, and preferred-character persistence.
- Added bounded error handling around selection so the lock is always released and failed preference persistence restores the prior selection where possible.
- No catalog prices, ownership rules, approved character list, or currency values changed. Static source inspection only; Studio and multiplayer runtime tests remain outstanding.


## Lobby-only citizen presentation guard — 2026-11-28

- Updated `ChocoChaosCitizenPresentation.client.luau` to detect the optional Town/NPC Homes hierarchy before connecting its resident animation loop. The same client source is mapped into both Lobby and Match Places; the Lobby intentionally has no Town, so the script now exits cleanly there instead of yielding indefinitely on `WaitForChild`.
- Match Place resident animation discovery and joint motion are unchanged. Static source inspection only; no Roblox Studio, animation, Play, or multiplayer test was run.


## Lobby-only customer presentation guard — 2026-11-28

- Updated `ChocoChaosCustomerPresentation.client.luau` to detect the optional Town/Active Customers hierarchy before attaching customer animation listeners. The source is mapped into both Places, while the Lobby intentionally has no customer folder; the script now exits cleanly there rather than waiting indefinitely.
- Match Place customer animation behavior is unchanged. Static source inspection only; no Studio, animation, Play, or multiplayer test was run.


## Match-only zombie presentation guards — 2026-11-28

- `ChocoChaosBossHealth.client.luau` now checks for the optional Town/Active Zombies hierarchy and exits before creating its GUI in the Lobby Place.
- `ChocoChaosPresentation.client.luau` now checks the same hierarchy at startup and exits before creating a permanent RenderStepped listener when running in the Lobby. Its Match Place watcher uses the already-validated folder rather than yielding through `WaitForChild`.
- Zombie/boss presentation behavior in the Match Place is otherwise unchanged. Static source inspection only; no Roblox Studio, animation, Play, or multiplayer test was run.


## Match-only shop and zombie-nameplate guards — 2026-11-28

- `ChocoChaosShop.client.luau` now checks for the optional Town hierarchy and exits in the Lobby Place before creating Match-only shop UI or waiting on Match remotes.
- `ChocoChaosZombieHealth.client.luau` now checks for the optional Town/Active Zombies folder and exits in the Lobby before creating nameplate listeners.
- Match Place shop and nameplate behavior is unchanged. Static source inspection only; no Studio or runtime test was run.


## Source audit — 2026-11-28

- Reviewed `src/server/Bootstrap.server.luau` and the Town-dependent service initialization path. `LootService.Init` and `VacuumBagService.Init` are called only inside the `if town then` block, so their Town/Active Zombies waits do not run in a Lobby-only place. No change was needed.
- Rechecked the current `default.project.json` mapping and repository tree (150 entries). No tracked `.github/workflows`, Luau test/spec files, or lint/build configuration were present; therefore there is no repository CI or automated Luau test result to report. README documents a local Rojo build command, but this session did not run Rojo.
- Confirmed current `GameConfig` still has `MatchPlaceId = 0` and `LobbyPlaceId = 0`; cross-place matchmaking/return remains disabled until the owner creates and supplies both PlaceIds.
- Reviewed the source-first Studio integration checklist. The asset generators, latest source sync into the existing place, read-only readiness validator, visual inspection, DataStore/OrderedDataStore checks, and authorized multiplayer/runtime verification remain outstanding. The tracked `.rbxl` checkpoint was not modified.
- This was a static repository audit only. No Studio session, Play test, publish, or binary-place generation occurred.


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

- Cross-checked the active queue, match-result, carry inventory, shop, crafting, production, loot-result, and rejoin client remote references against their corresponding server service declarations. No missing handler or naming mismatch was confirmed in the reviewed paths.
- Verified that matchmaking's generated GUID + TeleportOptions.ReservedServerId + same-ID rejoin session design matches the current Roblox Creator Hub reserved-server guidance.
- Confirmed the ordinary zombie nameplate skips boss-tagged rigs while the dedicated boss HUD handles IsBoss rigs. Actual timing and presentation still need Studio validation.
- No balance/economy settings or gameplay source were changed. No Luau parser, Studio, live teleport/rejoin, persistence, Play, or multiplayer test was available.


## Lobby validator HUD ownership correction — 2026-11-29

- Fixed a stale `ValidateChocolateLobbyReady` check that looked for the retired no-op `ChocoChaosHud` rather than the active `ChocoChaosSurvivalHUD` LocalScript.
- The validator now checks the actual active match HUD, consistent with the main readiness validator and source install guide. This closes a false-positive gap in lobby acceptance checks.
- No runtime code or Workspace content changed; validator execution in Studio remains outstanding.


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
