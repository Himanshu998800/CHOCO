# Source-first project workflow

The owner wants the complete game implemented in repository source before the final .rbxl is generated. Codex should merge the source tree into the existing CHOCO_CHAOS.rbxl map and preserve all existing Workspace geometry and assets.

## Source mapping

default.project.json maps:
- src/shared -> ReplicatedStorage/ChocoChaosShared
- src/server -> ServerScriptService/ChocoChaosServer
- src/client -> StarterPlayer/StarterPlayerScripts/ChocoChaosClient

The studio folder contains legacy Edit-mode passes and references. Do not install the deprecated studio/ChocoChaosQueueService.server.luau in addition to the source MatchmakingService; that would create duplicate touch handlers.

## Build and merge

A Rojo build of default.project.json is a code-only source model unless the existing map is explicitly merged. Do not use that code-only output to replace the current Workspace or the known-good binary checkpoint. Use Codex to merge the source mapping into the existing map, then generate and review the final .rbxl after the complete game source is ready.

## Required configuration

Set Matchmaking.MatchPlaceId in src/shared/Config/GameConfig.luau after creating the separate match Place. Until it is configured, matchmaking rejects queue joins with a clear message.

Enable API Services in a published test experience before verifying DataStores. Gameplay testing remains deferred until the owner explicitly requests it.
