# Choco Chaos Lobby Design References

## Reference read

The Bake or Die lobby is presented as an outdoor service hub with a class shop and lobby rewards. Its visual reference shows a compact kiosk, class stands, rough sandy ground, wood structures, and survival props rather than a large indoor exhibition hall. The game guide also describes the lobby quest board and class shop, then treats the diner stations (grinder, mixer, oven, shelf) as the core service area.

References:

- [Bake or Die lobby/class-shop overview and screenshot](https://games.gg/roblox/guides/roblox-bake-or-die-beginners-guide/)
- [Bake or Die getting-started guide: lobby board, class shop, and diner stations](https://bake-or-die.wiki/guides/getting-started/)
- [Bake or Die 4-stack lobby example](https://www.youtube.com/watch?v=-VP660DUcDM)
- [Bake or Die on Roblox](https://www.roblox.com/games/125840658308537/Bake-or-Die)

These references guide the layout and service-hub feel. Choco Chaos uses its own candy colors, character shop, chocolate bakery, and square queue pads.

## Choco Chaos lobby dimensions

| Area | Size / placement |
|---|---|
| Overall lobby boundary | 320 × 280 studs; X 740–1060, Z −525 to −245 |
| Ground construction | 16 × 14 separate 20-stud sand tiles; no single Lobby Island or Lobby Floor slab |
| Chocolate border | Continuous 36-stud-high chocolate block walls around all four sides, with layered cocoa brick, milk-chocolate caps, raised candy medallions, and caramel drips; no gate or opening |
| Spawn | Near the south entry at (900, 1.5, −262) |
| Queue pads | Four 34 × 34 square pads at X 765, 840, 960, 1035; Z −282; touching either the square pad or its join plate at Z −255 queues a player; capacity 4 each |
| Character Shop | Existing west-side pavilion, near X 824, Z −405 |
| Daily Spin | Existing east-side pavilion, near X 977, Z −360 |
| Choco Bakery kiosk | 88 × 56-stud deck centered near (900, −470); open counter, mixer, oven, cooling shelves, six chocolate samples |
| Lobby buildings | Exactly one Choco Bakery kiosk, one Character Shop, and one Daily Spin pavilion |
| Premium footpath | One connected cobble-paver network, with cocoa-stone edging and brass inlay, linking spawn, queues, bakery, Character Shop, and Daily Spin |
| Floor chocolate models | Three anchored 3D chocolate designs beside the central path; they are props, not additional buildings |
| Chocolate designs | All 100 retained in ServerStorage; six displayed at the compact bakery counter |

## Build pass

For a blank or pre-redesign lobby, first run `studio/Phase1BakeOrDieLobbyPass.luau`, then `studio/Phase1LobbyChocolateBorderPass.luau`, `studio/Phase1LobbyLargeChocolateWallsAndPremiumPaths.luau`, and `studio/Phase1LobbyFacingAndQueuePass.luau`. The facing pass points the bakery, Character Shop, and Daily Spin toward the southern courtyard and connects the spin entrance to its paver path. The queue service in `ServerScriptService.ChocoChaosLobbyQueueService` accepts touch on either the square pad or the outer join plate; it activates the four invisible walls, shows a 0–4 count, and provides a leave prompt. Match teleporting is not wired and the updated queue behavior has not been play-tested.
