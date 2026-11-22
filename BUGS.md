# Bugs and Blockers

## Current blockers
- The project contains a saved binary `.rbxl` checkpoint, but the latest live Studio scene (expanded town, compact 320×280 lobby, chocolate border walls, four queue pads, anchored lobby character displays, 16 homes, heart plaza, 100 chocolate designs, 16 weapon models, static lobby exhibits, and 14 creature concepts) is unsaved. A text-based `.rbxlx` copy is not available yet. Studio MCP exposes no save-to-file operation; the current place must be saved from Studio.
- Three AI model-generation jobs (Mint Frost Ripper, White Chocolate Phantom, Choco Dragon) failed because the asset datamodel was unreachable. Hand-built static part models were added for those concepts instead.
- The four-pad touch queue and dynamic invisible queue walls have been authored in `ServerScriptService.ChocoChaosLobbyQueueService` but have not been playtested, as requested. Queue-to-map teleporting is still unwired.

## Known bugs
- No gameplay test or playtest has been run; deferred as requested.
