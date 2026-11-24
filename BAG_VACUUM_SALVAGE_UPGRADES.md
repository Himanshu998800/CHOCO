# CHOCO CHAOS — Bag, Vacuum, Salvage, Reload and Upgrades

Status: approved feature specification; runtime implementation and Studio asset wiring are pending. Do not present these systems as playable until server/client code, assets, and acceptance checks are complete.

## Core player carry system

### Six-slot inventory and hand slots — owner clarification
- The inventory/hand-slot carry bar has exactly 6 slots.
- Each slot stacks up to 12 units of the same eligible zombie item, wood item, or metal item.
- The six-slot count and 12-unit stack cap do not apply to the Starter Sack, Vacuum Bag, or gun/weapon Tools; those are separate equipment systems with their own capacities/ammo rules.
- Inventory and hand-slot selection are one shared six-slot system, not six extra slots in addition to another six-slot backpack.
- Server owns all slot data, validates every add/remove/drop, and rejects overflow without silently deleting items.
### Starter Sack
- Every player joining an active match receives one Starter Sack automatically.
- Capacity: 6 distinct item slots. A slot may contain a stack only when the item definition explicitly allows stacking.
- Sack contents are match-scoped and server-owned. Never trust client-reported item names, counts, capacity, or drop positions.
- Sack tiers are upgradeable through the match shop and discoverable as loot in NPC homes and boss rewards.
- Upgrading must preserve existing contents. Reject an upgrade safely if the new tier cannot contain them.

### Vacuum Bag
- Separate shop item/tool, not an automatic replacement for the Starter Sack.
- Captures eligible zombie models into a server-owned capture inventory, maximum 15 zombies.
- Server validates match membership, equipped vacuum, range, line of sight, target living state, eligibility, capacity and cooldown.
- Bosses and special/immune enemies are excluded unless an explicit roster flag allows capture.
- Store roster IDs and approved metadata, never serialized Instances.
- Show a capacity meter (e.g. 4/15) and provide a mobile vacuum action.
- Vacuum captures; it does not damage or kill zombies.

### Drop and throw actions
- Contextual Drop button appears while Sack or Vacuum Bag is equipped.
- Sack Drop selects an owned item/stack and creates a server-controlled pickup near the player. Validate ownership, match state, distance, world bounds and cooldown.
- Vacuum Throw releases one selected captured zombie at a valid nearby spawn point. Validate roster ID, clearance, active zombie cap, match phase and cooldown.
- If release fails, retain the stored capture. Never allow boss injection or arbitrary model paths.
- Keyboard and touch controls call the same server actions.

## Scrap and salvage loop
- NPC homes contain salvageable chairs, tables, paintings, metal cans, shelves, lamps and other explicitly tagged props.
- Each prop has stable ScrapId, ScrapType and configured Wood/Metal yield. Never infer material from a display name.
- Server validates match membership, proximity, tag, one-time salvage state and bag capacity.
- Successful salvage removes or dismantles the prop and adds configured resources. No repeated farming after rejoin.
- Add a Scrapper station at the Crafting Table shop. Depositing carried salvage adds it to shared MatchState team Wood/Metal resources.
- Do not create a second competing team resource wallet.

## Gun ammunition and reload
- Replace UnlimitedAmmo with server-authoritative magazine/reserve values after every weapon has explicit magazine size, reserve capacity, reload duration and ammo type.
- Reload validates active match, equipped weapon, reload state, magazine capacity, reserve ammo and cooldown.
- Firing consumes a round on the server; reload transfers only the missing magazine amount. Client animation/UI is presentation only.
- Ammo boxes replenish configured reserve ammo. Turrets retain their separate 200-box loading rule unless explicitly unified.
- Melee weapons do not show reload controls. Do not enable reload until ammo values are configured.

## Town progression
### Town Heart upgrades
- Upgrade tiers increase maximum health and restore a configured amount.
- Each tier has explicit cost, health increase and maximum tier in TownHeartConfig.
- Validate match participation, prompt distance, tier, health and payment.
- Preserve the existing 100 starting HP / 1,000 maximum HP constraints until approved config changes them.

### Shop equipment upgrades
- Chocolate Shop: mixer speed, production capacity, storage capacity and customer checkout throughput.
- Healing Shop: stock capacity and restock efficiency; healing effects remain in ConsumableConfig.
- Weapons Shop: display/stock capacity and purchase service; do not silently alter weapon combat balance.
- Every station has explicit tier, cost, effect and cap in ShopUpgradeConfig. No guessed prices or effects.
- Upgrades are match-scoped unless persistent progression is explicitly approved.
- UI shows current tier, next effect, cost and locked/disabled reason.

## UI and controls
- Sack panel: slots, icons/names/counts, capacity, selected item and Drop.
- Vacuum panel: captured roster, 0–15 capacity, selected creature and Throw.
- Mobile: contextual Attack/Fire, Reload, Vacuum and Drop buttons; show only relevant actions.
- Desktop/gamepad bindings use the same action handlers. Mobile is not the only control path.
- Keep survival HUD readable and avoid overlap with health, boosts, hotbar, shops and thumb controls.
- Show feedback for full inventory, full vacuum, invalid drop, blocked throw, no ammo, reloading, salvage and deposit.

## Required implementation order
1. BagConfig and server-owned match bag state; starter sack grant and inventory APIs.
2. Pickup/drop lifecycle and sack shop/loot tier grants.
3. Salvage tags, one-time salvage service and scrapper deposit into shared MatchState resources.
4. Vacuum capture inventory and secure capture/throw handlers.
5. Weapon magazine/reserve config, server ammo consumption, reload action and UI.
6. Town Heart tier config/service and shop station upgrade config/service.
7. Sack/vacuum/weapon mobile and desktop UI integration.
8. Studio passes for models, scrap props, scrapper station, shop upgrade displays and UI polish.
9. Source validation; after owner authorization, Studio Edit-mode validation and then multiplayer Play-mode tests.

## Acceptance checklist
- New match participant receives exactly one 6-slot Starter Sack; rejoin does not duplicate it.
- Sack contents persist through character respawn within the same match and clear at match end.
- Capacity upgrades preserve items and reject overflow safely.
- Vacuum cannot capture outside range, through walls, after death, during invalid phases or beyond 15.
- Boss/immune zombies cannot be captured unless explicitly configured.
- Throw retains capture if spawn fails and cannot exceed active zombie cap.
- Every salvage prop yields exactly once per match and feeds shared team resources only after scrapper deposit.
- Server ammo cannot go negative or be duplicated; reload visibility matches weapon class.
- Town Heart/shop upgrades enforce tiers, costs, proximity and caps.
- Keyboard, gamepad and mobile actions call the same server-validated APIs.
- No testing, Studio save or RBXL generation is claimed until actually run.

## Implementation status — 2026-11-22
- Implemented in source: six-slot inventory/hand bar with a maximum of 12 matching Zombie/Wood/Metal units per stack; server-side slot selection/drop/pickup; generated Starter Sack Tool grant; one-time NPC-home salvage; Wood/Metal scrapper deposits to shared team resources.
- Added Studio asset generator for Starter Sack/Vacuum Bag Tools, all seven consumable pickup models, Turret Ammo Box, six salvageable home prop models, per-home salvage props and the scrapper machine.
- Added a 3D asset generation guide and expanded static readiness checks.
- Not yet implemented: Sack's independent 6-slot contents and upgrades; Vacuum Bag's server-authoritative zombie capture, 15-capacity contents and Throw; Vacuum shop purchase; gun ammo/reload; Town Heart tier upgrades; shop equipment upgrades; final mobile Attack/Fire/Reload/Vacuum/Drop integration.
- Not yet executed in Studio: asset generation, visual placement review, static readiness audit and multiplayer tests. Source presence is not proof of runtime readiness.

## Implementation status update — 2026-11-24

The source now includes a first integrated Sack/Vacuum implementation layer:

- Starter Sack: a separate, server-owned, match-scoped 6-slot store with a 12-unit same-item stack cap. Store selected hand stack and withdraw a stored stack through the carry equipment UI. Sack contents survive character respawn and clear at match end.
- Vacuum Bag: a separate 3D Tool and server-authoritative capture inventory capped at 15. Captures store template/roster IDs and display metadata, not live zombie Instances. Capture requires an active participant, the Vacuum Bag equipped, an eligible living target, range, clear line-of-sight, available capacity and cooldown.
- Vacuum target eligibility is configured by `ConfigureCreaturePresentationProfiles.luau`: ordinary Walker / Runner / Heavy / Crawler profiles may be eligible; bosses and Exploders are excluded by default. Templates with `CaptureImmune=true` remain excluded.
- Release checks active-match state, stored slot, bag ownership, cooldown, clear ground, town footprint, nearby teammate spacing, obstruction and the active-zombie cap. The capture is only removed after ZombieService confirms that a valid rig was recreated.
- LootService understands an explicit `{Type="Equipment", Id="VacuumBag"}` reward. No default reward weight or shop price was inserted; the owner must choose and approve an acquisition source before it appears in normal gameplay.

Remaining blockers / owner-side configuration:
- `ZombieWaveConfig.Waves` is still empty. The new AI/presentation code does not invent day/difficulty wave schedules.
- Generated creature rigs are visual templates only. Each must receive approved `MaxHealth`, `MoveSpeed`, `AttackDamage`, `AttackRange` and `AttackCooldown` attributes before the server will spawn it.
- Published animation clip IDs in `PresentationConfig.luau` are still blank. Procedural fallback animation covers idle, locomotion, spawn, attack wind-up/strike, hit reaction and a death slump; owner-authored clips can replace these later.
- Roblox Studio Edit-mode validation, Play-mode multi-player testing, visual inspection and saved-place changes have not been run.

