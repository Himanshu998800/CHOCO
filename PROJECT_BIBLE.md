# CHOCO CHAOS — Project Bible

## Identity
Cooperative multiplayer survival game about defending a chocolate town, making and selling chocolate, crafting defenses, and surviving through Day 333. It is PvE; permanent progress is limited to purchased characters and lobby Choco Coins.

## Phase 1 visual target
Build an original, polished chocolate-themed lobby and town, with four matchmaking pads, a character display area, chocolate shop, separate weapon and healing shops, Town Heart, NPC homes, one open entrance gate, walls, and first player, zombie, and boss models. Procedural geometry is a blockout foundation and must be refined before Phase 1 is called complete.

## Approved town layout
Medium enclosed town; one permanently open gate; a straight main road from the gate to the Chocolate Shop at the opposite end; Town Heart in the middle; NPC homes scattered around; separate Gun and Weapons Shop and Healing Shop. NPC houses are loot locations. No player homes or basement system. Zombies target players, defenses in their path, and the Town Heart; not homes, shop, or production machines.

## Chocolate shop
Exactly three starting facilities: Creature/Zombie Scrapper, manual Chocolate Mixer, and Chocolate Stock Tables. Conveyor and automatic mixing are later unlocks/upgrades. No recipe finding or unlocks. The manual mixer accepts any non-empty combination of processed creature materials. No other starting machines.

## Characters and creatures
Confirmed character concepts: Chocoman and Chocogolem. Creature concepts include Chocolate Walker, Cocoa Runner, Caramel Slime, Choco Brute, Toxic Cocoa, Choco Skeleton, Frozen Fudge, Dark Cocoa, Lava Fudge, and Cocoa Crawler. Boss concepts include Chocolate King, Choco Dragon, Caramel Golem, and Cocoa Overlord. Roster, appearance details, and schedules remain open unless explicitly approved.

## Scope constraints
Do not implement gameplay systems before visual foundation is ready. Do not invent unapproved economy values, upgrade levels, prices, rewards, ending story, or creature schedule. Preserve all specifics in the user's master prompt.

## Expanded visual targets (owner-approved)
- Enlarge the lobby and town visual footprints, refine the gate/road/Town Heart/shops, and expand the NPC house count.
- Develop display catalogs targeting 45 zombie types, 33 boss types, 100 chocolate types, and visual designs for the 16 weapons named in the master prompt. Identity and gameplay schedules can be refined as assets are created.
- Lobby showcases for chocolate, weapons, crafting, scrapping, mixing, and leaderboards are visual-only in Phase 1. Functional leaderboards, machine interactions, and shop purchase audio/animations belong to later phases.
- Keep lobby and town as separate Roblox places when Phase 2 matchmaking is built; Phase 1 holds the visual foundations in the current place.

## Draft visual identity roster
These are provisional names to guide model production toward the requested counts. They do not define a spawn schedule, abilities, unlock timing, or boss-day order.

### Zombie design candidates (45)
1. Chocolate Walker
2. Cocoa Runner
3. Caramel Slime
4. Choco Brute
5. Toxic Cocoa
6. Choco Skeleton
7. Frozen Fudge
8. Cocoa Crawler
9. Dark Cocoa Stalker
10. Dark Cocoa Drifter
11. Lava Fudge
12. Molten Truffle Ghoul
13. Cocoa Miner
14. Cocoa Chef
15. Caramel Sprinter
16. Sugar Dust Mummy
17. Bitter Bean Biter
18. Wafer Knight
19. Cracked Praline
20. Mint Frost Ripper
21. Hot Cocoa Spitter
22. Bitter Bean Grinder
23. Salted Caramel Shambler
24. Ruby Cacao Wisp
25. Espresso Stalker
26. Vanilla Husk
27. Marshmallow Leaper
28. Peanut Brittle Bruiser
29. Cocoa Prowler
30. Hazelnut Husk
31. Orange Zest Howler
32. Matcha Molder
33. Ice Fudge Rusher
34. Nougat Knuckle
35. Honeycomb Swarm
36. Dark Chocolate Lurker
37. Jelly-Filled Husk
38. Golden Cacao Gnasher
39. Caramel Dripper
40. Powdered Sugar Shoveler
41. Cacao Pod Cracker
42. Toffee Tangle
43. Cinnamon Bark Creeper
44. Burnt Sugar Shrieker
45. White Chocolate Phantom

### Boss design candidates (33)
1. Chocolate King
2. Caramel Golem
3. Choco Dragon
4. Cocoa Overlord
5. Molten Cocoa Colossus
6. Crowned Fudge Titan
7. Praline Empress
8. Sugarstorm Kraken
9. Bitter Bean Behemoth
10. Dark Chocolate Monarch
11. Frozen Truffle King
12. Lava Fudge Leviathan
13. Caramel Rhino
14. Marshmallow Mountain
15. Hazelnut Dreadknight
16. Gummy Bear Goliath
17. Cocoa Furnace Giant
18. Raspberry Cocoa Queen
19. Wafer Warlord
20. Candy Cane General
21. Espresso Juggernaut
22. Honeycomb Hydra
23. Salted Caramel Leviathan
24. Ruby Cacao Sentinel
25. The Great Truffle
26. Frostbite Cocoa Mammoth
27. Chocolate Spider Matriarch
28. Toffee Tortoise
29. Nougat Hydra
30. White Chocolate Specter
31. Sugarplum Juggernaut
32. Gilded Cocoa Overlord
33. Platinum Praline Dragon

## Newly requested in-match shop loop

- Players cooperate to run the town Chocolate Shop by processing creature drops, manually mixing chocolates, and keeping the Stock Tables supplied. NPC customers automatically buy finished stock, following the approved NPC-sale payout table in the master prompt.
- Players earn points from chocolate sales and approved match rewards. The master prompt already defines Choco Coins as the currency, so use “points” as Choco Coins for planning unless the owner explicitly requests a separate score.
- Injured players can visit the separate Healing Shop and buy healing. Players can buy guns from the separate Gun and Weapons Shop.
- Prices, healing effects, consumable rules, shop stock, and gun unlocks are not specified yet. Keep them open until approved. Gun purchases are match-only under the current persistence rule; player weapon ammo is unlimited.
- This loop is planned gameplay, not implemented. The current town shops and chocolate facilities are visual foundations.


## Workflow direction update — 2026-11-22

The owner has changed the build order: implement the complete game systems and content source in the repository first; use Codex to generate/build the final RBXL from that repository after the source game is ready. The earlier Phase 1-only gameplay freeze is superseded. Keep the 10-phase plan as an organization and tracking framework, but continue source implementation across the full game. Do not generate the final RBXL or run Play tests unless requested.


## Town Heart health rule — owner-confirmed

- The Town Heart starts with 100 HP.
- Players can upgrade it with money up to a maximum of 1,000 HP.
- The exact HP increment per upgrade and coin cost are not yet recorded. Keep those config values unset until the owner confirms them.
