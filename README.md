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

Unapproved prices, recipe formulas, material yields, weapon damage, healing values, crafting costs, and reward amounts are intentionally not invented.


## Survival source contracts

ZombieService is a data-driven engine. Before waves can run, configure approved entries in src/shared/Config/ZombieWaveConfig.luau and provide combat-ready rig models in ServerStorage/ChocoChaosZombieTemplates. Each rig needs a Humanoid, root part, and MaxHealth, MoveSpeed, AttackDamage, AttackRange, and AttackCooldown attributes. Set the Town Heart Health attribute and Health attributes on defense models. Static display models are not combat rigs. Wave schedules and balance values are intentionally not guessed.
