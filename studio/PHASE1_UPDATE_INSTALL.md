# Phase 1 update — Roblox Studio installation

These updates are committed as source files. They do not automatically modify the open Roblox Studio scene or the binary CHOCO_CHAOS.rbxl.

## 1. Apply the town and lobby visual passes

Open the current CHOCO_CHAOS.rbxl in Roblox Studio. Use View → Command Bar while in Edit mode.

Run the complete source of these scripts in this order:

1. Phase1TownHeartHomesRoadPass.luau
2. Phase1ChocolateShopInteractionPass.luau

The town pass adds homes 17–24, road edge inlays, the Town Heart plaza dressing, and a direct Chocolate Shop forecourt approach. The shop pass opens the shop's front shell when the original Main Volume is present, adds framed windows, creates the hinged door assembly, and adds display fixtures.

Do not run BuildPhase1.luau; it replaces the Phase 1 root and is not a safe incremental pass.

## 2. Install the queue service

In Explorer, open ServerScriptService and locate the existing ChocoChaosLobbyQueueService Script.

Replace its source with the complete contents of:

studio/ChocoChaosQueueService.server.luau

The four physical pads map as follows:

- Pad 1: Solo, capacity 1
- Pad 2: Duo, capacity 2
- Pad 3: Trio, capacity 3
- Pad 4: Squad, capacity 4

The first player starts a 20-second countdown. The overhead BillboardGui is parented to the physical pad. Touching the pad or join plate joins; the existing ProximityPrompt leaves the queue.

When the countdown reaches zero, the pad displays a ready state. Match teleporting is not connected until Phase 2, so do not treat this as a completed match launch.

## 3. Install the Chocolate Shop door controller

Create a normal Script in ServerScriptService named ChocoChaosShopDoor.

Paste the complete contents of:

studio/ChocoChaosShopDoor.server.luau

It animates the Door Assembly created by the shop pass and changes the ProximityPrompt between Open Shop and Close Shop.

## 4. Install the Settings / Recipes / Inventory HUD

Create a LocalScript in StarterPlayer > StarterPlayerScripts named ChocoChaosHubGui.

Paste the complete contents of:

studio/ChocoChaosHubGui.client.luau

The three buttons open and close their respective panels. Settings currently includes a local master-audio toggle. Recipes and Inventory intentionally show empty states until the corresponding gameplay systems and data are implemented.

## 5. Save and review

Save the Studio place as CHOCO_CHAOS.rbxl and synchronize the saved file to the repository checkpoint.

Do not start a Play session or run gameplay tests unless the owner explicitly requests it. A static Edit-mode review can confirm object placement and that the scripts are present, but runtime behavior remains unverified until testing is authorized.
