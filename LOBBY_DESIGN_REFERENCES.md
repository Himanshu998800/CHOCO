# CHOCO CHAOS — Lobby design and installation reference

## Design direction

The lobby takes inspiration from the compact outdoor service-hub structure used by Bake or Die: a central arrival space, visible service kiosks, a class/character shop, and an easy-to-understand reward interaction. CHOCO CHAOS keeps its own chocolate-factory identity, 3D confection details, character shop, prize wheel, and square queue pads. No Bake or Die assets or UI artwork are reused.

Reference reading:
- [Bake or Die lobby and class shop overview](https://games.gg/roblox/guides/roblox-bake-or-die-beginners-guide/)
- [Bake or Die beginner guide: lobby board and diner stations](https://bake-or-die.wiki/guides/getting-started/)
- [Bake or Die on Roblox](https://www.roblox.com/games/125840658308537/Bake-or-Die)

## Canonical current layout

| Area | Current authored layout |
|---|---|
| Ground mosaic | 18 × 16 individual 20-stud tiles (288 total); 360 × 320 studs |
| Ground bounds | X 720–1080; Z −545 to −225; centered at (900, −385) |
| Chocolate perimeter | Four 36-stud-high wall runs; visual wall bounds X 740–1060 and Z −525 to −245 |
| Spawn | (900, 1.5, −270), 11 studs inside the continuous south wall, near the south entry |
| Queue pads | Solo / Duo / Trio / Squad centered at X 788, 862, 938, 1012; Z −298; capacities 1 / 2 / 3 / 4 |
| Character Shop | West-side pavilion, centered near (824, −405) |
| Daily Spin | East-side pavilion, centered near (977, −360) |
| Choco Bakery kiosk | 88 × 56-stud deck, centered near (900, −470); open counter, mixer, oven and cooling shelves |
| Live record boards | Three freestanding 3D boards on the east side at X 1020, Z −470 / −420 / −370 |
| Lobby buildings | One bakery kiosk, one Character Shop, one Daily Spin pavilion |
| Footpaths | One connected network only: Premium Cocoa Stone Footpaths; center spine plus west/east connectors |
| Chocolate showcase | Three small 3D samples along the market route; 100 named chocolate models retained in ServerStorage, six samples displayed at the bakery |

A 3D CHOCO CHAOS welcome plaque is mounted on the inner face of the south wall. The entry wall remains continuous; the spawn was moved from the old outside position to the interior.

The queue pad positions are derived from the real ground mosaic bounds by Phase1QueuePadUpgrade.luau; they are not the earlier visual-only positions from the initial lobby blockout.

## Unified lobby GUI

The single lobby interface is src/client/ChocoChaosHubGui.client.luau. It provides Home, Player Record, Global Rankings, Character Shop, Daily Chocolate Wheel, Chocolate Catalogue, Inventory, and Settings. The navigation supports mouse, touch, and gamepad selection and is hidden while the player is in a survival match.

The in-match HUD keeps only temporary Match Cash and day/phase information. The in-match Healing Shop and Weapon Armory remain available through ChocoChaosShop.client.luau. The duplicate legacy character-shop and daily-spin panels are retired to prevent overlapping windows.

The player record combines saved Choco Coins / best survival day with lifetime OrderedDataStore records for zombies defeated and coins earned. Three physical lobby boards use the same live leaderboard service.

## Daily chocolate wheel

The Daily Spin Pavilion contains a physical 3D wheel with eight named prize markers, a fixed pointer, a stand, lighting, and a proximity prompt. The server selects the reward, enforces one free spin per 24 hours with MemoryStore, animates the physical wheel to the selected slice, and gives the player a temporary cosmetic highlight for the current server session.

The reward wheel does not spend coins, sell spins, or use paid random rewards. It does not award persistent coins or permanent cosmetics because those reward values and persistent cosmetic ownership have not been approved. This boundary is explicit in the UI.

## Canonical Studio application order

Apply these additive passes in Roblox Studio Edit mode to the existing place:

1. studio/Phase1BakeOrDieLobbyPass.luau — tiled ground and bakery kiosk.
2. studio/Phase1LobbyLargeChocolateWallsAndPremiumPaths.luau — continuous chocolate walls and the single connected path network.
3. studio/Phase1QueuePadUpgrade.luau — exact Solo/Duo/Trio/Squad pad placement and visuals.
4. studio/Phase1LobbyFacingAndQueuePass.luau — face service buildings toward the courtyard and remove old path generations.
5. studio/Phase1ChocolateLobbyReadyPass.luau — physical wheel, board displays, prompts, and duplicate-paver cleanup.
6. studio/Phase1CinematicDetailPass.luau — optional 3D benches, planters, and wayfinding dressing; it does not create another walkway.

Then sync the full src tree using default.project.json, and run studio/ValidateChocolateLobbyReady.luau and studio/ValidateChocoChaosReadiness.luau in Edit mode.

Do not run studio/BuildPhase1.luau on the existing saved scene. Do not rerun legacy Phase1LobbyReadyPass.luau or Phase1LobbyChocolateBorderPass.luau. Do not install the legacy standalone queue service. The active matchmaking implementation is src/server/Services/MatchmakingService.luau.

## Current functional boundaries

- Lobby queue pads accept touch and ProximityPrompt interaction; real match teleport remains disabled until MatchPlaceId is configured.
- Character Shop UI is functional, but purchases remain locked until character prices and valid rig templates are present.
- The Healing Shop and Weapon Armory GUI are match-only and use temporary Match Cash.
- The Chocolate Catalogue lists all 100 game designs; it does not claim that every item is already owned by the player.
- Inventory lists match consumables; match resources are not part of permanent profile storage.
- The wheel is free and awards session-only cosmetic glow. No unapproved persistent reward values are invented.
- The source changes and Studio passes still require application and Play-mode testing in Roblox Studio before the lobby can be declared bug-free.


The Player Record and Global Rankings pages use 3D medal / coin miniatures; the Inventory page uses 3D medical kits, potions and abstract candy-tool icons; Settings has a 3D audio emblem. Character, catalogue and inventory rows shrink their icon and action-button spacing on compact screens. No page loads all 100 chocolate thumbnails at once: ten catalogue models are rendered on the active page.
