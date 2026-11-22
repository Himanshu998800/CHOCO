# CHOCO CHAOS

Roblox cooperative chocolate-town survival game. The repository is the source of truth; generate/synchronize the binary place only after the source implementation is ready.

## Source-first workflow

- default.project.json is the Rojo project mapping.
- src/shared contains approved shared rules and client/server contracts.
- src/server contains server-authoritative gameplay and persistence.
- src/client contains presentation only.
- studio retains incremental Edit-mode visual passes for the existing scene.
- FULL_GAME_PLAN.md remains the feature and design source of truth.

## Build

Run from the repository root:

    rojo build default.project.json -o CHOCO_CHAOS.rbxlx

Review the generated place before saving or publishing. Keep the last known-good binary checkpoint until the new place has been inspected.

Set Matchmaking.MatchPlaceId after creating the separate match Place. Until then, matchmaking launch is disabled safely. Enable DataStore access in a published test experience before verifying profile persistence.

Unapproved prices, material yields, mix output quantities, weapon damage, healing values, crafting costs, and reward amounts are intentionally not invented.


## Survival source contracts

ZombieService is a data-driven engine. Before waves can run, configure approved entries in src/shared/Config/ZombieWaveConfig.luau and provide combat-ready rig models in ServerStorage/ChocoChaosZombieTemplates. Each rig needs a Humanoid, root part, and MaxHealth, MoveSpeed, AttackDamage, AttackRange, and AttackCooldown attributes. Set the Town Heart Health attribute and Health attributes on defense models. Static display models are not combat rigs. Wave schedules and balance values are intentionally not guessed.


## Current gameplay source modules

- MatchmakingService and RejoinService: four four-player touch queues, host difficulty, reserved match servers, MemoryStore sessions, and a five-minute rejoin window while the same server remains alive.
- MatchStateService and DayNightService: temporary match wallet/team inventory, teleport validation, 5/5 minute cycle, milestone flags, and Day 333 boundary.
- ZombieService and TownHeartService: configurable gate spawns, pathfinding, target restrictions, sunrise cleanup, and Heart defeat hook.
- ChocolateProductionService: creature processing, any-combination manual mixing with no recipe unlocks, and stock restocking.
- ShopService: server-validated healing and match-only weapon purchase flows.
- PlayerDataService and LeaderboardService: approved persistent profile fields and global rankings.

ZombieWaveConfig, CreatureProcessing yields, chocolate SaleCoins, shop catalogs, loot tables, boss schedules, and other unapproved economy/balance values remain unconfigured. MatchPlaceId must be set before teleporting works. Remaining major blockers include full match-state restore after a reserved-server restart, customer rig assets/spawn settings, zombie/boss/weapon/defense templates, legal defense placement zones, and match reward settlement.


## Combat and defense source modules

CombatService handles server-side hitscan damage with unlimited player ammo; each Tool must define Damage, Range, and FireRate. DefenseService provides data-driven crafting, placement, movement, repair, and turret loading. TurretService uses server-side targeting and the approved 200-ammo-box load. A client crafting/defense panel is included. These systems require configured weapon/defense templates, stats, material yields, and placement zones; no balance values are guessed.


## Loot source module

LootService adds server-side home search prompts, one-time-per-match loot tracking, weighted loot table selection, and validated rewards. LootConfig remains empty until reward values, drop weights, healing, weapon rewards, and rare chest rules are approved.


## Character shop and Daily Spin

CharacterShopService handles persistent character purchases and selection. CharacterAppearanceService applies rigged templates when supplied. DailySpinService enforces a 24-hour MemoryStore cooldown and weighted rewards. Character prices/rigs and daily rewards are intentionally unconfigured; no values are guessed.


## Queue mode and production layout

The four touch pads are Solo (1), Duo (2), Trio (3), and Squad (4), with a 20-second countdown. Match and rejoin data carry the mode. Chocolate production uses the functional stations inside the main Chocolate Shop; the incremental Studio pass creates the required parts. The town pass adds a Crafting Table/resource meter. Defense placement remains disabled until DefensePlacementZones is populated.


## Physical leaderboards

LeaderboardBoardService refreshes the three in-world boards every 60 seconds from the global OrderedDataStores: Most Days Survived, Most Zombies Killed, and Most Choco Coins Earned. Apply the updated lobby collections pass to create matching board models and rows.


## Currency

All awarded Choco Coins use the persistent PlayerData profile wallet and update lifetime-earned leaderboard totals. Healing/weapon and character purchases spend that same wallet. Refunds do not count as earned currency.


## NPC customers

NPCShopperService pathfinds rigged customer models to the Chocolate Shop checkout and triggers the validated stock-purchase flow. CustomerConfig and customer rig assets are still required before it spawns customers; the old timer-only sales loop has been removed.


## Boss encounters

BossService supports scheduled boss nights and the Day 333 final boss using rigged models from ServerStorage.ChocoChaosBossTemplates. BossConfig and the boss template folder remain to be populated with approved identities, schedules, and stats.


## Creature catalogs

ZombieRosterConfig contains the 45 candidate zombie names and BossRosterConfig contains the 33 candidate boss names from PROJECT_BIBLE.md. These are content identity catalogs only; wave/boss schedules and stats remain open.


## Weapon roster

WeaponRosterConfig stores the 16 exact master-prompt names: Knife; Sword; Desert Eagle; Revolver; Semi-Automatic Pistol; Pump Shotgun; Barrel Shotgun; sk12; ump; m416; akm; p90; minimum; laser gun; rocket launcher; grenade laucher. Shop purchase entries and Tool assets remain unconfigured until approved.

Chocolate sales use the approved GrossPerPlayer payout formula: displayed SaleCoins multiplied by the 1/2/3/4-player percentage of 100/75/60/50 for each player. Chocolate sale prices and customer spawn settings still need values.


## Source-first game readiness updates — 2026-11-22

- Town Heart baseline: 100 starting HP and 1,000 maximum HP. Upgrade increment and Choco Coin cost remain unset.
- TownHeartService now owns the health attribute, floating health bar, damage handling, and a server-validated proximity upgrade prompt.
- studio/GenerateCreatureRigTemplates.luau creates R6 templates for all 45 zombie and 33 boss roster entries, Chocoman, Chocogolem, and a Chocolate Customer. It leaves combat stats, drops, and schedules unset.
- ZombieService and NPCShopperService use scale-aware spawn offsets for generated rigs.
- CustomerConfig references the generated Chocolate Customer template, while spawn pacing remains unconfigured.
- ChocoChaosHubGui is source-mapped under src/client.
- The source-mapped MatchmakingService and ChocolateShopDoor are authoritative. Do not install legacy queue or door scripts from studio as duplicates.
- These additions are source-authored only. No Studio execution, Play tests, or RBXL generation has occurred.


## Stylized weapon and defense templates

studio/GenerateWeaponDefenseTemplates.luau creates 16 original, stylized chocolate/candy Tool templates and five defense Models (Wooden Fence, Metal Fence, Spikes, Turret, Advanced Turret). The templates intentionally have no combat stats, prices, crafting costs, or health values. ToolTemplate names use WeaponRosterConfig IDs. The pass is authored but has not been executed in Studio.


## Match result and lobby return flow

- Added a server-authoritative MatchResultService and a client match-end panel.
- Day 333 victory, Town Heart defeat, and other match-end reasons are shown with day/mode/difficulty.
- Return-to-lobby teleport is implemented but remains disabled until Matchmaking.LobbyPlaceId is set. No win/loss reward amounts were invented.


## Static readiness audit

studio/ValidateChocoChaosReadiness.luau checks source mapping, map objects, queue pads, named shop stations, rig templates, configs, place IDs, and required assets. It does not modify the place or start a Play session. Run it only after source/content integration to identify blockers before final RBXL generation.


## Currency and survival rewards

- Match Shop Cash is temporary and starts at zero. The only way to earn it is selling finished chocolates to NPC customers.
- Zombie kills provide no currency. Creature drops remain crafting materials only.
- Healing, weapon purchases, Town Heart upgrades, and defense repairs spend temporary Match Shop Cash; unsold cash is not carried between matches.
- Permanent Choco Coins are awarded at match end: exactly 1 per full in-game day survived, on both defeat and Day 333 victory. The persistent wallet is not funded by chocolate sales, loot, or Daily Spin.
- Every player has a server-created overhead badge showing their lifetime best completed survival days, visible to everyone.


## 3D model asset pipeline

The source includes Studio Edit-mode generators for all 45 zombie rigs, 33 boss rigs, and 100 chocolate catalog models. The creature generator adds name/category-driven 3D silhouettes; the chocolate generator creates multi-part confection models from a stable 100-item config. These scripts must be executed in Roblox Studio by Codex and visually inspected before the saved RBXL can be described as asset-complete.
