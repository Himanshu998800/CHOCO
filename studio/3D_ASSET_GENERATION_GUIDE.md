# CHOCO CHAOS — 3D Asset Generation and Installation

This is the additive Studio asset pass for the existing map. It creates editable Roblox Models, Parts, Tools, WeldConstraints, ProximityPrompts and model attributes. It does not replace `ChocoChaos_Phase1`, clear the town, or create a new blank place.

## Source-controlled 3D generators

Run these scripts from Roblox Studio **Edit mode** after syncing `default.project.json` source into the place. Use the Command Bar or open the script in Studio and run it. Do not run `studio/BuildPhase1.luau` for this task; it is the blank-place generator and can replace the existing Phase 1 root.

1. `studio/GenerateCreatureRigTemplates.luau`
   - Creates the 45 roster zombie rigs, 33 boss rigs, character rigs and customer rigs in ServerStorage.
   - The rigs use original candy/chocolate silhouettes and R6 joints/Humanoids.
   - Immediately after this, run `studio/ConfigureCreaturePresentationProfiles.luau` to assign Walker/Runner/Heavy/Crawler/Exploder/Boss presentation profiles. This is visual metadata only and does not change zombie stats.
2. `studio/PolishChocoChaos3DAssetModels.luau`
   - Adds generated visual detail to the creature, boss, character and customer rigs.
3. `studio/GenerateChocolateCatalogModels.luau`
   - Creates all 100 catalog chocolate models in ServerStorage.
4. `studio/GenerateWeaponDefenseTemplates.luau`
   - Creates 24 stylized weapon Tools and five defense templates (wood fence, metal fence, spikes, turret and advanced turret).
5. `studio/PolishWeaponDefenseVisuals.luau`
   - Adds generated visual trim to the weapon Tools and defense templates.
6. `studio/GenerateTownLootAndDefenseLayout.luau`
   - Adds the existing town chest/ammo-crate/defense-zone props.
7. `studio/GenerateCarryAndSalvageModels.luau`
   - Creates a visible Starter Sack Tool and Vacuum Bag Tool.
   - Creates 3D pickup models for Bandage, First Aid Kit, Revival Kit, Healing Potion, Speed Boost Potion, Jump Boost Potion, Damage Boost Potion and Turret Ammo Box.
   - Creates reusable 3D salvage templates for wooden chairs/tables/paintings and metal cans/lamps/shelves.
   - Places six salvageable objects in each existing NPC home, each with explicit ScrapId, Wood/Metal type, yield and a ProximityPrompt.
   - Adds the Town Scrapper machine and its interaction prompt.

## Runtime connection

- `CarryInventoryService` grants the generated Starter Sack Tool when its template exists. The six inventory/hand slots and twelve-per-stack rule remain separate from Sack, Vacuum Bag and weapon equipment.
- `SalvageService` validates match participation, object identity, configured yield, proximity, one-time salvage and available carry capacity. It only destroys the furniture after the carry inventory accepts the salvage.
- The Town Scrapper removes carried Wood/Metal salvage from the six hand slots and deposits it into the shared match team's Wood/Metal resources.
- The generated Vacuum Bag is a visual Tool with a 15-capacity attribute. Zombie capture, storage, throw, shop purchase and upgrade logic are separate runtime work and are not claimed complete by this asset pass.
- Consumable pickup models are generated visual assets; the existing consumable service still grants and consumes match consumables through its server-authoritative inventory. World pickup spawning/collection for these models remains separate work.
- Weapon Tool models and defense templates are visual assets. Existing combat/defense services still own gameplay. Ammo magazines/reload and weapon animation work remain separate tasks.

## Review checklist after running in Studio

- Confirm the Starter Sack and Vacuum Bag have a visible Handle and attached detail parts.
- Equip both Tools and inspect their grip/scale from front, side and third-person camera.
- Confirm all seven consumable models and the Turret Ammo Box have a PrimaryPart.
- Visit every NPC home; check furniture placement, doorway clearance and wall painting height.
- Confirm each salvage prompt shows the correct item name and yield.
- Salvage one wood item and one metal item; verify they enter the six-slot inventory only when capacity exists.
- Use the Town Scrapper; verify only Wood/Metal slots are converted to shared team resources and zombie stacks remain.
- Confirm all 45 zombie rigs, 33 boss rigs, 24 weapons, five defense templates and 100 chocolate models exist in their expected ServerStorage folders.
- Run `studio/ValidateChocoChaosReadiness.luau` and resolve blockers. This static audit does not replace multiplayer Play tests.

## Important status

The generator scripts and runtime source are committed, but this environment has not executed Roblox Studio. Do not treat the models as present in the live place until the scripts have been run and inspected in Studio. No RBXL was generated or replaced by this change.


## Premium visual pass — 2026-11-22

After all previous base map and asset generators/polish passes have been applied, run:

- `studio/Phase1PremiumVisualPass.luau`
  - Adds per-house number plaques, mailboxes and supply crates without moving or replacing the 16 existing homes.
  - Adds a bakery-market canopy layer, warm hanging bulbs, pennants, planters and ingredient props to the existing Choco Bakery Kiosk.
  - Adds an entrance arch using the existing LobbySpawn transform.
  - Adds signature finishing details to generated zombie/boss/character rigs, all generated fantasy weapon Tools, the 100 chocolate catalog models and the visible chocolate samples cloned into the lobby bakery.
  - Applies restrained bloom/color grading and preserves the active day/night clock.
  - Only refreshes its own named detail folders. It does not rebuild the town, lobby, paths, gameplay prompts, weapon stats, or chocolate values.

Sync these client scripts from `src/client` with the rest of the Rojo source:

- `ChocoChaosAmbientAnimation.client.luau`: subtle local float/pulse/spin/sway motion for parts explicitly tagged by the premium and cinematic passes.
- `ChocoChaosUIRefinement.client.luau`: hover/press feedback, panel entrance motion, gradient/stroke polish and a soft background blur for the existing hub GUI. Existing navigation and button actions remain owned by `ChocoChaosHubGui.client.luau`.
- `ChocoChaosGameplayUIRefinement.client.luau`: matching responsive polish for the in-match status HUD, boosts, consumable bar, carry inventory, shop and leaderboard screens.

### Premium pass review checklist

- Apply the pass only after the previous map/lobby and ServerStorage asset generators have run.
- Inspect all 16 house frontages for mailbox, plaque and crate clearance; ensure none obstruct salvage prompts or entry doors.
- Inspect the bakery entrance, counter, sample case, ovens, mixer and queue approach from player-height and top-down camera angles.
- Check the new arch does not block the spawn approach or camera.
- Inspect zombie/boss silhouettes and confirm all attached details follow the rig during movement.
- Inspect every generated weapon Tool in first- and third-person; ornamental details must not obstruct tool grips or obscure the existing silhouette.
- Inspect the chocolate catalog in both the hidden ServerStorage source and the lobby sample clones.
- Check ambient motion on low-end/mobile graphics settings and ensure there are no anchored-part collisions or excessive lights.
- Open Settings, Collection and Inventory from mouse and touch; confirm all original button actions still work and the blur always clears when panels close.

The premium scripts are committed source only. They have not been executed in Roblox Studio or visually verified in a live Play session in this session. The procedural ambient motion does not replace the still-empty published animation IDs in `PresentationConfig.luau`.


- `ChocoChaosGameplayUIRefinement.client.luau`: consistent cocoa/gold presentation, button hover/press motion and responsive scaling for the match status, consumable hotbar, carry inventory, shop and leaderboard screens. The script does not replace the existing remote calls or button callbacks.


## Cinematic world and model detail pass — 2026-11-22

Run this only after the Premium Visual Pass and after creature presentation profiles have been assigned:

- `studio/Phase1CinematicDetailPass.luau`
  - Adds decorative road crossing paint, reflective lane edges, storm drains, a manhole and six shallow rainwater reflections to the existing Main Road.
  - Adds rear-wall rainwater pipes, compact exterior utility boxes and condenser details to the existing NPC homes. The home footprint is anchored to each original `House Volume`; the pass does not move the homes or their salvage props.
  - Adds benches, planters with subtle sway, and market wayfinding signs along the outer lobby promenade. Their positions are calculated from the actual `Lobby Floor` CFrame and size, so a layout shift cannot strand them at unrelated world coordinates.
  - Adds role-specific candy details to generated zombie/boss/character rigs based on `ChocoAnimationProfile`, ornamental candy-tech detail to the 24 fantasy Tools, and foil seals/maker marks to all 100 chocolates and visible kiosk samples.
  - It owns only its named folders and does not change map dimensions, collidable gameplay objects, weapon stats, combat behavior, economy, loot or zombie stats.

### Procedural animation and HUD polish in the source tree

Sync these source changes through Rojo after the Studio-only passes:

- `ChocoChaosPresentation.client.luau`: distinct procedural fallback gaits and idle head/torso motion for Walker, Runner, Heavy, Crawler, Exploder and Boss profiles. Published animation tracks still take precedence when configured.
- `ChocoChaosCustomerPresentation.client.luau`: varied walking, idle look-around, browsing, eating and happy reactions with per-customer phase offsets.
- `ChocoChaosWeaponController.client.luau`: subtle held-tool idle sway, movement bob and the existing cosmetic use flash/recoil feedback.
- `ChocoChaosSurvivalHUD.client.luau`: tweened health fill and short damage feedback on the status panel.
- `ChocoChaosZombieHealth.client.luau`: smoothed overhead zombie health-bar transitions.
- `ChocoChaosAmbientAnimation.client.luau`: supports `Sway` for decorative foliage in addition to Float/Pulse/Spin.

These procedural animations are visual fallbacks, not replacements for owner-authored Roblox animation clips. `PresentationConfig.luau` still contains blank published animation IDs until the experience owner creates and publishes the clips.

### Cinematic detail review checklist

- Confirm the crossing is aligned to the Chocolate Shop forecourt and road; verify the decorative stripes do not block player movement.
- Inspect the six rainwater reflections at player height; they should sit flat on the asphalt and stay clear of the crosswalk and storm drains.
- Inspect rainpipes, condenser units and utility boxes on every home; ensure they stay clear of salvage prompts, doors and nearby houses.
- Check benches, planters and wayfinding signs stay inside the actual Lobby Floor footprint and do not intrude into the queue pads, bakery approach, character shop or daily-spin area. The readiness validator now checks their floor bounds.
- Verify each zombie profile receives the intended visual silhouette after `ConfigureCreaturePresentationProfiles.luau` has run.
- Inspect all Tools in first- and third-person; new pieces must remain decorative and not obscure or distort the existing grip.
- Confirm foil seals and wrapper details sit correctly on all catalog models and visible bakery samples.
- Inspect all eight pickup model labels, all six salvage template badges and the copied home salvage props; verify the new details do not cover ProximityPrompts.
- Confirm the Town Scrapper sign is readable while the existing scrap interaction prompt remains accessible.
- Test procedural zombie/customer/weapon animation blending, damage feedback and ambient sway on desktop and mobile; monitor frame time with the full active-zombie count.
- Run `studio/ValidateChocoChaosReadiness.luau`; clear all new cinematic-detail blockers before considering the pass installed.

This new pass and source refinements are committed but have not been run in Roblox Studio here. Do not treat placement, animations, UI or mobile performance as verified until synced, saved and tested in Studio.


## Matchmaking queue pad layout and interaction update — 2026-11-22

After `studio/Phase1BakeOrDieLobbyPass.luau` has created the tiled outdoor lobby, run:

- `studio/Phase1QueuePadUpgrade.luau`
  - Derives the real lobby perimeter from the existing `LobbyGroundTile` parts; it does not assume fixed map coordinates.
  - Moves the four existing Solo/Duo/Trio/Squad pads inward, with a minimum 45-stud clearance from the tiled lobby edge.
  - Keeps the middle market walkway clear, preserves each pad's existing model, and refreshes only its named decorative-detail folder.
  - Ensures both touch surfaces and ProximityPrompts exist for joining; each pad also has a separate Leave Queue prompt.
  - Adds mode lettering, touch-to-join lettering, a floor medallion, four corner bonbons and a glowing mode beacon. Decorative parts have collisions and touches disabled.
- Sync the updated `src/server/Services/MatchmakingService.luau` and `src/client/ChocoChaosQueue.client.luau` through Rojo.
  - The first player is now assigned as queue host and can choose Easy/Medium/Hard/Insane.
  - Joining works from the floor touch surface, the outer join plate or the join ProximityPrompt.
  - The queue panel shows party members, host, difficulty, countdown and a Leave Queue action. It supports touch, mouse and gamepad selection.
  - Players are placed in four slots using the pad's local orientation. Queue walls activate while occupied and release when empty.
  - The 20-second countdown starts after the host selects difficulty. If the host leaves, the next host must select a difficulty again.
  - The queue itself remains usable when MatchPlaceId is unset; the server displays a clear configuration message instead of rejecting queue joins. Actual private-server reservation/teleport remains disabled until the real MatchPlaceId is configured.
- The old `Phase1LobbyReadyPass.luau` is a legacy preparation pass and must not be rerun after the Bake Or Die lobby redesign. Do not install the legacy `ChocoChaosLobbyQueueService`; source-mapped `MatchmakingService` is authoritative.

### Queue pad acceptance checks

- Confirm all four pads have at least 45 studs of clearance from the actual ground-tile edge.
- Confirm the inner pair does not obstruct the central market walkway.
- In Studio Edit mode, verify all four floor surfaces, join plates, decorative trim and invisible wall geometry.
- In Play mode with two or more clients, join each mode from its touch surface and from its Join Queue prompt.
- Confirm the first player is host, difficulty buttons work, the queue count and party list update, and every queued player can leave using the panel or the Leave Queue prompt.
- Confirm only the host can change difficulty, one player cannot enter two queues, and queue walls release when the last player leaves.
- Test Solo/Duo/Trio/Squad capacity limits. Do not expect teleporting to work until MatchPlaceId is set to the actual separate match Place.
- Run `studio/ValidateChocoChaosReadiness.luau` and clear queue-pad geometry/interaction blockers.

Source changes are committed but Studio application and multiplayer Play testing are still required. This update does not invent a PlaceId or claim that cross-place match launching is ready.


### Queue and lobby compatibility follow-up — 2026-11-22

- The queue pad row is placed in the open southern courtyard, not beside the Daily Spin entrance. Join plates now sit on the near edge of each pad rather than projecting 27 studs outside the floor, preserving at least 45 studs of boundary clearance.
- The layout pass removes the older static Queue Status billboard before the server creates its live count/difficulty display.
- `Phase1CinematicDetailPass.luau` now supports the actual Bake Or Die lobby, where the old `Lobby Floor` is removed and replaced by `Bake Or Die Lobby Ground Mosaic`. It derives floor center, top and dimensions from marked ground tiles.
- The readiness validator uses the same tile-derived bounds and checks queue pads against every Bake Or Die footpath and the Choco Bakery Kiosk, Character Shop and Daily Spin Pavilion—not only the Main Market Walk.
- The queue GUI now provides explicit left/right/down gamepad selection links and restores focus when a controller becomes active.

Apply the updated queue and cinematic Studio passes, sync the queue LocalScript, then run the validator and multi-client Play tests. These fixes are still source-only until applied and tested in the saved place.


### Queue pad ambient motion — 2026-11-22

- The queue-pad Studio pass now tags its brass medallion for a slow rotation, its four corner bonbons for a small float, and its mode beacon for a soft pulse. These use the existing client-local `ChocoChaosAmbientAnimation` system; they remain anchored, decorative and non-collidable.
- Source-only; verify appearance and frame time in Roblox Studio after syncing the ambient client script and applying `Phase1QueuePadUpgrade.luau`.


## 2026-11-24 final chocolate lobby additions

- The lobby is built as a service hub with a visible Choco Bakery, Character Shop, Daily Spin pavilion, four square queue pads, three physical live leaderboard boards and a single connected Premium Cocoa Stone Footpaths network.
- studio/Phase1ChocolateLobbyReadyPass.luau adds the 3D chocolate prize wheel, fixed pointer, eight prize markers, wheel interaction prompt, shop/catalog prompts, three record boards and the south-wall CHOCO CHAOS welcome sign.
- The final lobby pass does not create walkway pieces. It removes obsolete path groups and the separate wheel-entrance spur, then removes overlapping duplicate pavers.
- The current ground builder is an 18 × 16 mosaic (288 tiles, 360 × 320 studs). Queue pad centers are X 788 / 862 / 938 / 1012 and Z −298.
- LobbySpawn now sits at (900, 1.5, −270), inside the unbroken south chocolate wall. It was previously outside the wall; the final structural validator checks this.
- Apply the final pass after the queue/facing passes and before optional cinematic dressing. Run studio/ValidateChocolateLobbyReady.luau after syncing the Rojo source tree.
- Visual structure and source were authored only; Studio application and Play-mode testing remain outstanding.


The main Lobby UI now covers 3D previews on the Player Record, Global Rankings, Inventory and Settings pages as well as Home, Character Shop, Daily Spin and the Chocolate Catalogue. The catalogue renders ten 3D chocolate miniatures per page rather than loading all 100 simultaneously. Shop and action rows use a compact icon/text/button layout for narrow screens.


## Ultimate asset-detail pass — 2026-11-24

After all base models and the existing premium/cinematic model passes have been generated, run `studio/Phase1UltimateAssetRealismPass.luau` in Roblox Studio Edit mode. It adds a final high-detail geometry layer to the full 100-item chocolate catalog, all 8 healing/supply pickups, all generated fantasy candy props, player/customer/zombie/boss rigs, both Chocolate Shop production stations, the Town Scrapper, crafting table, bakery mixer/oven, salvage furniture, carry equipment and defense templates.

The pass owns only its uniquely named `ChocoChaosUltimate...` detail folders. It preserves unowned models and leaves existing interaction prompts, original gameplay parts, health/damage/cost attributes, prices and tool behavior untouched. Newly created details are anchored or welded, and are non-collidable, non-touchable and non-queryable. Weapon-like visuals remain fictional candy blasters and decorative game props; the pass does not add realistic weapon mechanisms.

Run `studio/ValidateChocoChaos3DAssets.luau` after applying the pass. It is read-only and reports coverage for each model family and confirms every part created by the ultimate pass has its interaction flags disabled.

The pass uses Roblox primitive geometry, built-in materials and SurfaceGui enamel plaques. It does not create external mesh files or PBR texture maps; Studio viewport inspection is still required before describing the assets as photorealistic.

## Second-stage model craftsmanship pass

After the current high-detail studio/Phase1UltimateAssetRealismPass.luau has been applied, run studio/Phase1PhotorealCraftsmanshipPass.luau in Studio Edit mode. This is a separate additive pass and refreshes only folders carrying the ChocoChaosCraftsmanshipOwner ownership attribute.

It adds layered display trays and model-specific ganache/shell detailing to the full 100-item chocolate catalogue; dimensional gauze, case hardware, bottle glass and liquid presentation to all eight supplies; tailored seams, cuffs, buttons and small face accents to the generated character/customer/zombie/boss rigs; stronger abstract candy-fantasy shapes to generated Tool props; reinforced stitching to carry equipment; wood/metal finishing to salvage furniture; and console, gauge, bowl, oven and crafting-bench fittings to the workshop.

Recommended final sequence: run all required base generators; run the existing model polish, Premium and Cinematic passes; run Phase1UltimateAssetRealismPass.luau; run Phase1PhotorealCraftsmanshipPass.luau; then run ValidateChocoChaosCraftsmanship.luau. Rerunning the craftsmanship pass clears only its own previous detail folders before rebuilding them. Do not run the blank-place BuildPhase1.luau on the tracked saved scene.

These are higher-detail stylized Roblox 3D models made from Part geometry and built-in materials, not photoreal imported meshes or custom PBR texture assets. The new geometry is decorative and is explicitly excluded from collision, touch and query. Studio application and visual inspection are still required.

## Town expansion, grand avenue, Town Heart and southern gate

After the existing town foundation, footprint, home expansion and Town Heart / streetscape passes have been applied, run studio/Phase1TownExpansionAndGrandGatePass.luau in Roblox Studio Edit mode. It expands the town ground and perimeter to a 600 x 700-stud footprint, creates furnished NPC Homes 33-40 along the new east/west residential strips, widens the existing Main Road to 54 studs, replaces the narrow-road streetscape with lane markings / sidewalks / lamps / trees / a gate crosswalk, rebuilds the Town Heart as a larger multi-tier plaza, and upgrades the existing southern entrance into a wide open gate with towers, arch, lanterns and a readable welcome plaque.

The south gate remains open and aligned with the road. Do not add a closed gate bar across the center lane. The existing Town Heart model, health attributes, upgrade prompt, crafting station, shops, NPC home residents, match systems and inventory are preserved. The pass refreshes only folders marked ChocoChaosTownExpansionOwner and uses overlap checks before placing new homes.

After applying it, run studio/ValidateChocoChaosTownExpansion.luau in Edit mode. Walk-test house access, the expanded sidewalks, Town Heart approach and gate clearance before Play mode. Do not run BuildPhase1.luau on the existing saved scene.

