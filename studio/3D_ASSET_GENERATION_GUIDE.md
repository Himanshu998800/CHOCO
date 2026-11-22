# CHOCO CHAOS — 3D Asset Generation and Installation

This is the additive Studio asset pass for the existing map. It creates editable Roblox Models, Parts, Tools, WeldConstraints, ProximityPrompts and model attributes. It does not replace `ChocoChaos_Phase1`, clear the town, or create a new blank place.

## Source-controlled 3D generators

Run these scripts from Roblox Studio **Edit mode** after syncing `default.project.json` source into the place. Use the Command Bar or open the script in Studio and run it. Do not run `studio/BuildPhase1.luau` for this task; it is the blank-place generator and can replace the existing Phase 1 root.

1. `studio/GenerateCreatureRigTemplates.luau`
   - Creates the 45 roster zombie rigs, 33 boss rigs, character rigs and customer rigs in ServerStorage.
   - The rigs use original candy/chocolate silhouettes and R6 joints/Humanoids.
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

- `ChocoChaosAmbientAnimation.client.luau`: subtle local float/pulse/spin motion for parts explicitly tagged by the premium pass.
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
