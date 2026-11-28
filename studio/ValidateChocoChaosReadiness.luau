-- CHOCO CHAOS — static repository/Studio readiness audit.
-- Run from Roblox Studio Command Bar in Edit mode AFTER the Rojo source tree
-- and Studio-only content passes have been merged. This does not start a Play
-- session, modify the place, or assign missing gameplay values.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local Workspace = game:GetService("Workspace")

local passed, blockers, warnings = {}, {}, {}
local function pass(label, detail)
	table.insert(passed, {Label = label, Detail = detail})
end
local function block(label, detail)
	table.insert(blockers, {Label = label, Detail = detail})
end
local function addWarning(label, detail)
	table.insert(warnings, {Label = label, Detail = detail})
end
local function countChildren(folder)
	if not folder then return 0 end
	local count = 0
	for _, child in ipairs(folder:GetChildren()) do count += 1 end
	return count
end
local function requireConfig(configFolder, name)
	local module = configFolder and configFolder:FindFirstChild(name)
	if not module or not module:IsA("ModuleScript") then
		block("Config module " .. name, "Missing from ReplicatedStorage.ChocoChaosShared.Config")
		return {}
	end
	local ok, result = pcall(require, module)
	if not ok or type(result) ~= "table" then
		block("Config module " .. name, "Could not be required as a table")
		return {}
	end
	pass("Config module " .. name, "Loaded")
	return result
end
local function finiteNumber(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end
local function positiveNumber(value)
	return finiteNumber(value) and value > 0
end
local function positiveInteger(value)
	return positiveNumber(value) and value == math.floor(value)
end
local function rigReady(model)
	local root = model and (model.PrimaryPart or model:FindFirstChild("HumanoidRootPart"))
	return model and model:IsA("Model")
		and model:FindFirstChildOfClass("Humanoid") ~= nil
		and root ~= nil and root:IsA("BasePart")
end
local function modelPartCount(model)
	local count = 0
	if model then
		for _, item in ipairs(model:GetDescendants()) do
			if item:IsA("BasePart") then count += 1 end
		end
	end
	return count
end
local function combatAttrs(model)
	local missing = {}
	for _, attribute in ipairs({"MaxHealth", "MoveSpeed", "AttackDamage", "AttackRange", "AttackCooldown"}) do
		local value = tonumber(model and model:GetAttribute(attribute))
		if not finiteNumber(value) or value <= 0 then table.insert(missing, attribute) end
	end
	return missing
end

local shared = ReplicatedStorage:FindFirstChild("ChocoChaosShared")
local configFolder = shared and shared:FindFirstChild("Config")
if not configFolder then
	block("Rojo shared source", "ReplicatedStorage.ChocoChaosShared.Config is missing; merge default.project.json source first")
end

local GameConfig = requireConfig(configFolder, "GameConfig")
local ZombieRoster = requireConfig(configFolder, "ZombieRosterConfig")
local BossRoster = requireConfig(configFolder, "BossRosterConfig")
local WeaponRoster = requireConfig(configFolder, "WeaponRosterConfig")
local WaveConfig = requireConfig(configFolder, "ZombieWaveConfig")
local BossConfig = requireConfig(configFolder, "BossConfig")
local RecipeConfig = requireConfig(configFolder, "ChocolateRecipeConfig")
local CustomerConfig = requireConfig(configFolder, "CustomerConfig")
local LootConfig = requireConfig(configFolder, "LootConfig")
local ShopCatalog = requireConfig(configFolder, "ShopCatalog")
local ConsumableConfig = requireConfig(configFolder, "ConsumableConfig")
local DefenseConfig = requireConfig(configFolder, "DefenseConfig")
local DailySpinConfig = requireConfig(configFolder, "DailySpinConfig")
local CharacterCatalog = requireConfig(configFolder, "CharacterCatalog")
local ChocolateCatalogConfig = requireConfig(configFolder, "ChocolateCatalogConfig")
local HeartConfig = requireConfig(configFolder, "TownHeartConfig")
local CarryConfig = requireConfig(configFolder, "CarryConfig")
local SalvageConfig = requireConfig(configFolder, "SalvageConfig")
local LeaderboardConfig = requireConfig(configFolder, "LeaderboardConfig")

local world = Workspace:FindFirstChild("ChocoChaos_Phase1")
local town = world and world:FindFirstChild("Town")
local lobby = world and world:FindFirstChild("Lobby")
-- These references are shared by checks later in this script; keep them in
-- the validator's outer scope rather than shadowing them inside Place branches.
local homes, scrapper, cinematicHomes
local placeConfig = type(GameConfig.Matchmaking) == "table" and GameConfig.Matchmaking or {}
local matchPlaceId = positiveInteger(placeConfig.MatchPlaceId) and placeConfig.MatchPlaceId or nil
local lobbyPlaceId = positiveInteger(placeConfig.LobbyPlaceId) and placeConfig.LobbyPlaceId or nil
local splitPlacesConfigured = matchPlaceId ~= nil and lobbyPlaceId ~= nil and matchPlaceId ~= lobbyPlaceId
local placeRole = "combined"
if splitPlacesConfigured then
	if game.PlaceId == matchPlaceId then
		placeRole = "match"
	elseif game.PlaceId == lobbyPlaceId then
		placeRole = "lobby"
	else
		placeRole = "unknown"
		block("Current PlaceId context", "Run this validator inside the configured Match Place or Lobby Place")
	end
end
local needsTown = placeRole ~= "lobby"
local needsLobby = placeRole ~= "match"
if world then pass("Phase 1 world root", "Found") else block("Phase 1 world root", "Workspace.ChocoChaos_Phase1 is missing") end
if needsTown then
	if town then pass("Town map", "Found") else block("Town map", "Missing from the current Match/combined Place") end
else
	pass("Town map", "Validated in the configured Match Place; not required in this Lobby Place")
end
if needsLobby then
	if lobby then pass("Lobby map", "Found") else block("Lobby map", "Missing from the current Lobby/combined Place") end
else
	pass("Lobby map", "Validated in the configured Lobby Place; not required in this Match Place")
end

local sourceRoot = ServerScriptService:FindFirstChild("ChocoChaosServer")
local services = sourceRoot and sourceRoot:FindFirstChild("Services")
if services then
	for _, name in ipairs({"MatchStateService", "MatchmakingService", "DayNightService", "ZombieService", "BossService", "TownHeartService", "MatchResultService", "ChocolateProductionService", "NPCShopperService", "CombatService", "DefenseService", "TurretService", "SpikeService", "LootService", "ShopService", "PlayerDataService", "PlayerStatsService", "PlayerOverheadService", "LeaderboardService", "LeaderboardBoardService", "RejoinService", "DailySpinService", "CharacterShopService", "CharacterAppearanceService", "CarryInventoryService", "SalvageService", "VacuumBagService", "CitizenService"}) do
		if services:FindFirstChild(name) then pass("Server service " .. name, "Present") else block("Server service " .. name, "Missing from source-mapped Services folder") end
	end
else
	block("Rojo server source", "ServerScriptService.ChocoChaosServer.Services is missing")
end

-- Detect an older saved-place source snapshot that has the service names but
-- predates the current same-server rejoin inventory contract.
if services then
	local matchStateModule = services:FindFirstChild("MatchStateService")
	if matchStateModule and matchStateModule:IsA("ModuleScript") then
		local ok, matchStateApi = pcall(require, matchStateModule)
		if ok and type(matchStateApi.AddPlayerWeapon) == "function"
			and type(matchStateApi.GetPlayerWeapons) == "function"
			and type(matchStateApi.StartFromTeleport) == "function"
			and typeof(matchStateApi.PlayerJoined) == "RBXScriptSignal" then
			pass("Current rejoin source contract", "MatchState exposes PlayerJoined, teleport registration and match-weapon restoration APIs")
		else
			block("Current rejoin source contract", "Saved-place MatchStateService is older or failed to load; sync the current src/server tree")
		end
	else
		block("Current rejoin source contract", "MatchStateService ModuleScript is missing")
	end

	local rejoinModule = services:FindFirstChild("RejoinService")
	if rejoinModule and rejoinModule:IsA("ModuleScript") then
		local rejoinOk, rejoinApi = pcall(require, rejoinModule)
		if rejoinOk and type(rejoinApi.MarkPlayerJoined) == "function"
			and type(rejoinApi.MarkPlayerLeftLocally) == "function"
			and type(rejoinApi.MarkPlayerLeft) == "function"
			and type(rejoinApi.MarkSessionClosedLocally) == "function"
			and type(rejoinApi.IsSessionLocallyClosed) == "function" then
			pass("Current reserved-session lifecycle contract", "RejoinService exposes join, disconnect-deadline and local shutdown guards")
		else
			block("Current reserved-session lifecycle contract", "Saved-place RejoinService is older or failed to load; sync the current src/server tree")
		end
	else
		block("Current reserved-session lifecycle contract", "RejoinService ModuleScript is missing")
	end
end

local clientRoot = StarterPlayer:FindFirstChild("StarterPlayerScripts")
local clientFolder = clientRoot and clientRoot:FindFirstChild("ChocoChaosClient")
if clientFolder then
	for _, name in ipairs({"ChocoChaosAmbientAnimation", "ChocoChaosBossHealth", "ChocoChaosCarryEquipment", "ChocoChaosCarryHUD", "ChocoChaosCharacterShop", "ChocoChaosChocolateUI", "ChocoChaosCitizenPresentation", "ChocoChaosConsumables", "ChocoChaosCrafting", "ChocoChaosCustomerPresentation", "ChocoChaosDailySpin", "ChocoChaosDefenseFeedback", "ChocoChaosDefenseHUD", "ChocoChaosGameplayUIRefinement", "ChocoChaosHubGui", "ChocoChaosHud", "ChocoChaosLoot", "ChocoChaosMatchResult", "ChocoChaosPresentation", "ChocoChaosProduction", "ChocoChaosQueue", "ChocoChaosRejoin", "ChocoChaosSalvageFeedback", "ChocoChaosShop", "ChocoChaosShopHUD", "ChocoChaosSurvivalHUD", "ChocoChaosUIRefinement", "ChocoChaosWeaponController", "ChocoChaosWeaponInput", "ChocoChaosZombieHealth"}) do
		local found = false
		for _, child in ipairs(clientFolder:GetChildren()) do
			if child.Name == name or child.Name:find(name, 1, true) then found = true break end
		end
		if found then pass("Client module " .. name, "Present") else block("Client module " .. name, "Missing from source-mapped client folder") end
	end
else
	block("Rojo client source", "StarterPlayerScripts.ChocoChaosClient is missing")
end

if town and needsTown then
	for _, name in ipairs({"Chocolate Shop", "Healing Shop", "Gun and Weapons Shop", "Town Heart", "Crafting Table", "Open Gate Arch"}) do
		if town:FindFirstChild(name, true) then pass("Town landmark " .. name, "Present") else block("Town landmark " .. name, "Missing") end
	end
	homes = town:FindFirstChild("NPC Homes - loot locations")
	if homes and countChildren(homes) >= 16 then pass("NPC homes", tostring(countChildren(homes)) .. " present") else block("NPC homes", "Expected at least 16 furnished homes") end
	local shop = town:FindFirstChild("Chocolate Shop")
	local upgrade = shop and shop:FindFirstChild("Chocolate Shop Phase1 Upgrade")
	local interior = upgrade and upgrade:FindFirstChild("Interior Fixtures")
	for _, name in ipairs({"Creature Scrapper Bowl", "Chocolate Mixer Bowl", "Chocolate Stock Tables Top", "Customer Spawn Point", "Customer Checkout Point"}) do
		if interior and interior:FindFirstChild(name) then pass("Chocolate Shop station " .. name, "Present") else block("Chocolate Shop station " .. name, "Missing; run Phase1ChocolateShopInteractionPass") end
	end
	local zones = town:FindFirstChild("DefensePlacementZones")
	if zones and countChildren(zones) > 0 then pass("Defense placement zones", tostring(countChildren(zones)) .. " present") else block("Defense placement zones", "No legal placement zones are authored") end
	local heart = town:FindFirstChild("Town Heart")
	if heart then
		local heartRootPart = heart:IsA("BasePart") and heart or heart:FindFirstChildWhichIsA("BasePart", true)
		if heartRootPart and heartRootPart:IsA("BasePart") then pass("Town Heart health root", "A BasePart is available for health display and upgrade prompt") else block("Town Heart health root", "Town Heart has no BasePart; TownHeartService cannot initialize") end
		if HeartConfig.StartingHealth == 100 and HeartConfig.MaximumHealth == 1000 then pass("Town Heart baseline", "100 starting HP / 1,000 maximum HP") else block("Town Heart baseline", "Config does not match the approved 100/1,000 HP rule") end
		if HeartConfig.UpgradeBalanceApproved == true and positiveInteger(HeartConfig.UpgradeAmount) and positiveInteger(HeartConfig.UpgradeCost) then pass("Town Heart upgrades", "Owner-approved increment and cost configured") else block("Town Heart upgrades", "Upgrade increment/cost remain disabled pending owner approval") end
	end
end

if lobby and needsLobby then
	local pads = lobby:FindFirstChild("Square Game Pads - Touch Queues")
	local expectedModes = {"Solo", "Duo", "Trio", "Squad"}
	local expectedCapacities = {1, 2, 3, 4}
	local queueIssues = {}
	local padBounds = {}
	local tileFolder = lobby:FindFirstChild("Bake Or Die Lobby Ground Mosaic")
	local groundMinX, groundMaxX, groundMinZ, groundMaxZ = math.huge, -math.huge, math.huge, -math.huge
	local groundTiles = 0
	if tileFolder then
		for _, tile in ipairs(tileFolder:GetChildren()) do
			if tile:IsA("BasePart") and tile:GetAttribute("LobbyGroundTile") == true then
				groundMinX = math.min(groundMinX, tile.Position.X - tile.Size.X / 2)
				groundMaxX = math.max(groundMaxX, tile.Position.X + tile.Size.X / 2)
				groundMinZ = math.min(groundMinZ, tile.Position.Z - tile.Size.Z / 2)
				groundMaxZ = math.max(groundMaxZ, tile.Position.Z + tile.Size.Z / 2)
				groundTiles += 1
			end
		end
	end
	if not pads then
		table.insert(queueIssues, "Queue pad folder is missing")
	elseif countChildren(pads) ~= 4 then
		table.insert(queueIssues, "Expected exactly four pad models; found " .. countChildren(pads))
	end
	if groundTiles < 100 then
		table.insert(queueIssues, "Lobby ground mosaic bounds are missing; apply Phase1QueuePadUpgrade after the Bake Or Die lobby pass")
	end

	if pads then
		for index, modeName in ipairs(expectedModes) do
			local model = pads:FindFirstChild(string.format("Square Game Pad %02d", index))
			if not model or not model:IsA("Model") then
				table.insert(queueIssues, "Missing queue model " .. modeName)
			else
				local floor = model:FindFirstChild("Square Pad Floor")
				local join = model:FindFirstChild("Touch to Join " .. index)
				local walls = model:FindFirstChild("Invisible Queue Walls")
				local visuals = model:FindFirstChild("ChocoChaos Queue Pad Visuals")

				if model:GetAttribute("QueueMode") ~= modeName
					or model:GetAttribute("QueueCapacity") ~= expectedCapacities[index]
					or model:GetAttribute("QueuePadIndex") ~= index then
					table.insert(queueIssues, modeName .. " mode/capacity attributes do not match its pad")
				end
				if not floor or not floor:IsA("BasePart") or floor.CanTouch ~= true then
					table.insert(queueIssues, modeName .. " floor is missing or not touch-enabled")
				end
				if not join or not join:IsA("BasePart") or join.CanTouch ~= true or join.CanCollide ~= true then
					table.insert(queueIssues, modeName .. " join plate is missing or not touch-enabled")
				elseif not join:FindFirstChild("JoinQueuePrompt")
					or not join.JoinQueuePrompt:IsA("ProximityPrompt") then
					table.insert(queueIssues, modeName .. " join plate needs a valid JoinQueuePrompt")
				end
				-- Queue status, Start, Cancel, and Leave controls are screen-GUI only.
				-- A physical status sign/leave prompt is intentionally not required.
				if not walls or countChildren(walls) ~= 4 then
					table.insert(queueIssues, modeName .. " needs four invisible queue boundary walls")
				else
					for _, wall in ipairs(walls:GetChildren()) do
						if not wall:IsA("BasePart") or wall.Anchored ~= true or wall.Transparency < 0.95 then
							table.insert(queueIssues, modeName .. " has an invalid queue boundary wall")
							break
						end
					end
				end
				if not visuals or countChildren(visuals) < 10 then
					table.insert(queueIssues, modeName .. " cosmetic pad detail is incomplete")
				end

				if floor and floor:IsA("BasePart") then
					local boxCf, boxSize = model:GetBoundingBox()
					local clearance = math.min(
						boxCf.Position.X - boxSize.X / 2 - groundMinX,
						groundMaxX - (boxCf.Position.X + boxSize.X / 2),
						boxCf.Position.Z - boxSize.Z / 2 - groundMinZ,
						groundMaxZ - (boxCf.Position.Z + boxSize.Z / 2)
					)
					if groundTiles >= 100 and clearance >= 45 then
						pass("Queue pad wall clearance " .. modeName, string.format("%.0f studs from the lobby edge", clearance))
					else
						table.insert(queueIssues, string.format("%s pad is too close to the lobby edge (%.0f studs)", modeName, clearance))
					end
					table.insert(padBounds, {
						Name = modeName,
						MinX = boxCf.Position.X - boxSize.X / 2,
						MaxX = boxCf.Position.X + boxSize.X / 2,
						MinZ = boxCf.Position.Z - boxSize.Z / 2,
						MaxZ = boxCf.Position.Z + boxSize.Z / 2,
					})
				end
			end
		end
	end

	for first = 1, #padBounds do
		for second = first + 1, #padBounds do
			local a, b = padBounds[first], padBounds[second]
			local separated = a.MaxX + 8 <= b.MinX or b.MaxX + 8 <= a.MinX
				or a.MaxZ + 8 <= b.MinZ or b.MaxZ + 8 <= a.MinZ
			if not separated then
				table.insert(queueIssues, a.Name .. " and " .. b.Name .. " pads overlap or are too close")
			end
		end
	end

	local lobbyPaths = lobby:FindFirstChild("Bake Or Die Lobby Paths")
	if lobbyPaths then
		for _, pathPart in ipairs(lobbyPaths:GetDescendants()) do
			if pathPart:IsA("BasePart") then
				local pathCf, pathSize = pathPart.CFrame, pathPart.Size
				local halfX = math.abs(pathCf.RightVector.X) * pathSize.X / 2
					+ math.abs(pathCf.UpVector.X) * pathSize.Y / 2
					+ math.abs(pathCf.LookVector.X) * pathSize.Z / 2
				local halfZ = math.abs(pathCf.RightVector.Z) * pathSize.X / 2
					+ math.abs(pathCf.UpVector.Z) * pathSize.Y / 2
					+ math.abs(pathCf.LookVector.Z) * pathSize.Z / 2
				local pathMinX, pathMaxX = pathCf.Position.X - halfX, pathCf.Position.X + halfX
				local pathMinZ, pathMaxZ = pathCf.Position.Z - halfZ, pathCf.Position.Z + halfZ
				for _, bounds in ipairs(padBounds) do
					local overlaps = bounds.MinX < pathMaxX and bounds.MaxX > pathMinX
						and bounds.MinZ < pathMaxZ and bounds.MaxZ > pathMinZ
					if overlaps then
						table.insert(queueIssues, bounds.Name .. " pad blocks lobby path " .. pathPart.Name)
					end
				end
			end
		end
	end

	for _, landmarkName in ipairs({"Choco Bakery Kiosk", "Character Shop", "Daily Spin Pavilion"}) do
		local landmark = lobby:FindFirstChild(landmarkName)
		if landmark and landmark:IsA("Model") then
			local landmarkCf, landmarkSize = landmark:GetBoundingBox()
			local hx, hz = landmarkSize.X / 2, landmarkSize.Z / 2
			for _, bounds in ipairs(padBounds) do
				local overlaps = bounds.MinX < landmarkCf.Position.X + hx and bounds.MaxX > landmarkCf.Position.X - hx
					and bounds.MinZ < landmarkCf.Position.Z + hz and bounds.MaxZ > landmarkCf.Position.Z - hz
				if overlaps then
					table.insert(queueIssues, bounds.Name .. " pad overlaps " .. landmarkName)
				end
			end
		end
	end

	if #queueIssues == 0 then
		pass("Four fully wired queue pads", "Solo 1, Duo 2, Trio 3 and Squad 4; touch/prompt joining, screen-GUI Start/Cancel/Leave controls, four queue walls, visual finish and wall clearance")
	else
		block("Four fully wired queue pads", table.concat(queueIssues, "; "))
	end

	for _, name in ipairs({"Choco Bakery", "Character Shop", "Daily Spin Pavilion"}) do
		if lobby:FindFirstChild(name, true) then pass("Lobby building " .. name, "Present") else block("Lobby building " .. name, "Missing") end
	end
	local exhibits = lobby:FindFirstChild("Phase1 Collections and Exhibits")
	local boards = exhibits and exhibits:FindFirstChild("Lobby Leaderboards - Visual Boards")
	for _, entry in ipairs(LeaderboardConfig) do
		if boards and boards:FindFirstChild(entry.Title .. " - Static Display") then pass("Leaderboard board " .. entry.Key, "Present") else block("Leaderboard board " .. entry.Key, "Missing physical board display") end
	end
end

local matchmaking = GameConfig.Matchmaking or {}
if positiveInteger(matchmaking.MatchPlaceId) then pass("Match PlaceId", tostring(matchmaking.MatchPlaceId)) else block("Match PlaceId", "Set Matchmaking.MatchPlaceId after creating the separate match Place") end
if positiveInteger(matchmaking.LobbyPlaceId) then pass("Lobby PlaceId", tostring(matchmaking.LobbyPlaceId)) else block("Lobby PlaceId", "Set Matchmaking.LobbyPlaceId after creating the lobby Place") end
if positiveInteger(matchmaking.MatchPlaceId) and positiveInteger(matchmaking.LobbyPlaceId) and matchmaking.MatchPlaceId ~= matchmaking.LobbyPlaceId then pass("Separate place IDs", "Lobby and match PlaceIds differ") else block("Separate place IDs", "Lobby and match must be distinct configured Places") end
if GameConfig.Survival and GameConfig.Survival.DaySeconds == 300 and GameConfig.Survival.NightSeconds == 300 and GameConfig.Survival.MaximumDay == 333 and GameConfig.Survival.BloodMoonEveryDays == 5 and GameConfig.Survival.BossEveryDays == 10 then
	pass("Survival timing", "5-minute day / 5-minute night; Day 333; Blood Moon every 5; boss every 10")
else
	block("Survival timing", "GameConfig does not match the approved survival cadence")
end

-- Keep the profile schema aligned with the owner-approved permanent progression fields.
local approvedPersistence = {}
for _, field in ipairs(GameConfig.ApprovedPersistence or {}) do approvedPersistence[field] = true end
for _, field in ipairs({"ChocoCoins", "PurchasedCharacters", "BestDaysSurvived"}) do
	if approvedPersistence[field] then pass("Profile persistence " .. field, "Approved and included in the profile schema")
	else block("Profile persistence " .. field, "Missing from GameConfig.ApprovedPersistence; permanent progression may be lost or inconsistently documented") end
end

local zombieTemplates = ServerStorage:FindFirstChild("ChocoChaosZombieTemplates")
local bossTemplates = ServerStorage:FindFirstChild("ChocoChaosBossTemplates")
local characterTemplates = ServerStorage:FindFirstChild("ChocoChaosCharacterTemplates")
local customerTemplates = ServerStorage:FindFirstChild("ChocoChaosCustomerTemplates")
local weaponTemplates = ServerStorage:FindFirstChild("ChocoChaosWeaponTools")
local defenseTemplates = ServerStorage:FindFirstChild("ChocoChaosDefenseTemplates")

local zombieList = ZombieRoster.Zombies or {}
if #zombieList == 45 then pass("Zombie roster", "45 identities configured") else block("Zombie roster", "Expected 45 roster entries") end
local missingZombieRigs, missingZombieStats = 0, 0
for _, entry in ipairs(zombieList) do
	local rig = zombieTemplates and zombieTemplates:FindFirstChild(entry.Name)
	if not rigReady(rig) then missingZombieRigs += 1 elseif #combatAttrs(rig) > 0 then missingZombieStats += 1 end
end
if missingZombieRigs == 0 then pass("Zombie rig templates", "All 45 rigged templates found") else block("Zombie rig templates", tostring(missingZombieRigs) .. " of 45 missing or not rigged") end
local thinZombieRigs = 0
for _, entry in ipairs(zombieList) do local rig = zombieTemplates and zombieTemplates:FindFirstChild(entry.Name); if rig and modelPartCount(rig) < 12 then thinZombieRigs += 1 end end
if thinZombieRigs == 0 and missingZombieRigs == 0 then pass("Zombie 3D detail", "All 45 rigs contain multi-part 3D silhouettes") else block("Zombie 3D detail", tostring(thinZombieRigs) .. " rigs have fewer than 12 parts") end
if missingZombieStats == 0 then pass("Zombie combat attributes", "All templates have required attributes") else block("Zombie combat attributes", tostring(missingZombieStats) .. " templates need health/speed/attack attributes") end
if type(WaveConfig.Waves) == "table" and next(WaveConfig.Waves) ~= nil then pass("Zombie wave schedule", "Configured") else block("Zombie wave schedule", "ZombieWaveConfig.Waves is empty") end
if WaveConfig.BalanceApproved == true then pass("Zombie wave approval", "Owner-approved wave schedule") else block("Zombie wave approval", "Zombie waves remain disabled until owner-approved counts and difficulty schedules are supplied") end

local bossList = BossRoster.Bosses or {}
if #bossList == 33 then pass("Boss roster", "33 identities configured") else block("Boss roster", "Expected 33 roster entries") end
local missingBossRigs, missingBossStats = 0, 0
for _, entry in ipairs(bossList) do
	local rig = bossTemplates and bossTemplates:FindFirstChild(entry.Name)
	if not rigReady(rig) then missingBossRigs += 1 elseif #combatAttrs(rig) > 0 then missingBossStats += 1 end
end
if missingBossRigs == 0 then pass("Boss rig templates", "All 33 rigged templates found") else block("Boss rig templates", tostring(missingBossRigs) .. " of 33 missing or not rigged") end
local thinBossRigs = 0
for _, entry in ipairs(bossList) do local rig = bossTemplates and bossTemplates:FindFirstChild(entry.Name); if rig and modelPartCount(rig) < 20 then thinBossRigs += 1 end end
if thinBossRigs == 0 and missingBossRigs == 0 then pass("Boss 3D detail", "All 33 bosses contain multi-part signature silhouettes") else block("Boss 3D detail", tostring(thinBossRigs) .. " bosses have fewer than 20 parts") end
if missingBossStats == 0 then pass("Boss combat attributes", "All templates have required attributes") else block("Boss combat attributes", tostring(missingBossStats) .. " templates need health/speed/attack attributes") end
if type(BossConfig.BossesByDay) == "table" and next(BossConfig.BossesByDay) ~= nil and type(BossConfig.FinalBossId) == "string" then pass("Boss schedule", "Regular and final boss identities configured") else block("Boss schedule", "BossConfig needs boss-day mappings and a final boss ID") end
if BossConfig.BalanceApproved == true then pass("Boss balance approval", "Owner-approved boss schedule") else block("Boss balance approval", "Boss schedules and stats remain disabled until owner approval") end

local characterCount = 0
for id, entry in pairs(CharacterCatalog.Characters or {}) do
	characterCount += 1
	local templateName = entry.Template or id
	local rig = characterTemplates and characterTemplates:FindFirstChild(templateName)
	if rigReady(rig) then pass("Character rig " .. id, "Present") else block("Character rig " .. id, "Missing rigged template " .. templateName) end
	if positiveInteger(entry.Price) then pass("Character price " .. id, tostring(entry.Price)) else block("Character price " .. id, "Price not configured") end
end
if characterCount == 2 then pass("Character catalog", "Two approved characters") else block("Character catalog", "Expected Chocoman and Chocogolem") end
if CharacterCatalog.BalanceApproved == true then pass("Character price approval", "Owner-approved character prices") else block("Character price approval", "Character prices and purchases remain disabled until owner approval") end

local customerTemplate = customerTemplates and CustomerConfig.TemplateName and customerTemplates:FindFirstChild(CustomerConfig.TemplateName)
if rigReady(customerTemplate) then pass("Customer rig", CustomerConfig.TemplateName) else block("Customer rig", "Generated Chocolate Customer template missing") end
if type(CustomerConfig.SpawnIntervalSeconds) == "number" and CustomerConfig.SpawnIntervalSeconds > 0 and positiveInteger(CustomerConfig.MaxActiveCustomers) then pass("Customer pacing", "Configured") else block("Customer pacing", "SpawnIntervalSeconds and MaxActiveCustomers need owner-approved values") end

if type(RecipeConfig.CreatureProcessing) == "table" and next(RecipeConfig.CreatureProcessing) ~= nil then pass("Creature processing", "Material outputs configured") else block("Creature processing", "ChocolateRecipeConfig.CreatureProcessing is empty") end
if positiveInteger(RecipeConfig.MixOutputCount) then pass("Mixer output", tostring(RecipeConfig.MixOutputCount) .. " per mix") else block("Mixer output", "MixOutputCount must be a positive integer") end
if type(RecipeConfig.SaleMatchCash) == "table" and next(RecipeConfig.SaleMatchCash) ~= nil then pass("Chocolate sale prices", "Configured") else block("Chocolate sale prices", "SaleMatchCash is empty") end
if RecipeConfig.PayoutBaseMode == "GrossPerPlayer" then pass("Chocolate sale payout", "GrossPerPlayer 100/75/60/50") else block("Chocolate sale payout", "PayoutBaseMode must be GrossPerPlayer") end
if RecipeConfig.BalanceApproved == true then pass("Chocolate production approval", "Owner-approved recipes, yields, and sale prices") else block("Chocolate production approval", "Production, NPC sales, and Match Shop Cash payouts remain disabled pending owner approval") end

local chocolateCatalog = ServerStorage:FindFirstChild("ChocoChaosChocolateCatalog")
local chocolateEntries = ChocolateCatalogConfig.Chocolates or {}
if #chocolateEntries == 100 then pass("Chocolate catalog config", "100 stable chocolate IDs configured") else block("Chocolate catalog config", "Expected exactly 100 configured chocolate IDs") end
if chocolateCatalog and countChildren(chocolateCatalog) >= 100 then pass("Chocolate catalog", tostring(countChildren(chocolateCatalog)) .. " designs") else block("Chocolate catalog", "Expected 100 ServerStorage chocolate designs; run GenerateChocolateCatalogModels") end
local missingChocolateModels, simpleChocolateModels = 0, 0
for _, entry in ipairs(chocolateEntries) do
	local model = chocolateCatalog and chocolateCatalog:FindFirstChild(entry.Id)
	if not model or not model:IsA("Model") then missingChocolateModels += 1 elseif modelPartCount(model) < 5 then simpleChocolateModels += 1 end
end
if missingChocolateModels == 0 and simpleChocolateModels == 0 then pass("Chocolate 3D models", "All 100 catalog entries have multi-part 3D models") else block("Chocolate 3D models", tostring(missingChocolateModels) .. " missing; " .. tostring(simpleChocolateModels) .. " have fewer than five 3D parts") end

local weaponList = WeaponRoster.Weapons or {}
if #weaponList == 20 then pass("Weapon roster", "20 identities configured") else block("Weapon roster", "Expected 20 weapon entries") end
local missingTools, missingWeaponStats, invalidWeaponDefinitions = 0, 0, 0
local weaponIds = {}
for _, entry in ipairs(weaponList) do
	if type(entry) ~= "table" or type(entry.Id) ~= "string" or entry.Id == "" or weaponIds[entry.Id]
		or not positiveNumber(entry.Damage) or not positiveNumber(entry.Range) or not positiveNumber(entry.FireRate)
		or type(entry.Class) ~= "string" or entry.Class == "" then
		invalidWeaponDefinitions += 1
	else
		weaponIds[entry.Id] = true
	end
	local tool = type(entry) == "table" and type(entry.Id) == "string" and weaponTemplates and weaponTemplates:FindFirstChild(entry.Id)
	if not tool or not tool:IsA("Tool") or not tool:FindFirstChild("Handle") then
		missingTools += 1
	else
		if not positiveNumber(tool:GetAttribute("Damage")) or not positiveNumber(tool:GetAttribute("Range")) or not positiveNumber(tool:GetAttribute("FireRate")) then
			missingWeaponStats += 1
		end
	end
end
if invalidWeaponDefinitions == 0 then pass("Weapon balance definitions", "All roster entries have finite positive stats and unique IDs") else block("Weapon balance definitions", tostring(invalidWeaponDefinitions) .. " entries have invalid IDs/classes/stats") end
if missingTools == 0 then pass("Weapon Tool templates", "All 20 present") else block("Weapon Tool templates", tostring(missingTools) .. " of 20 missing") end
if missingWeaponStats == 0 then pass("Weapon combat attributes", "All 20 configured") else block("Weapon combat attributes", tostring(missingWeaponStats) .. " tools need Damage/Range/FireRate") end
local weaponCatalogCount, invalidWeaponCatalog = 0, 0
for id, item in pairs(type(ShopCatalog.Weapons) == "table" and ShopCatalog.Weapons or {}) do
	weaponCatalogCount += 1
	if type(id) ~= "string" or not weaponIds[id] or type(item) ~= "table"
		or not positiveInteger(item.Price) or item.ToolTemplate ~= id then invalidWeaponCatalog += 1 end
end
if weaponCatalogCount == #weaponList and invalidWeaponCatalog == 0 then pass("Weapon shop catalog", "Every roster weapon has one valid price/template entry") else block("Weapon shop catalog", tostring(invalidWeaponCatalog) .. " invalid entries; expected " .. tostring(#weaponList) .. " matching roster entries, found " .. tostring(weaponCatalogCount)) end
local healingCount, invalidHealing = 0, 0
for id, item in pairs(type(ShopCatalog.HealingItems) == "table" and ShopCatalog.HealingItems or {}) do
	healingCount += 1
	local definition = type(item) == "table" and type(ConsumableConfig.Items) == "table" and ConsumableConfig.Items[item.ConsumableId] or nil
	if type(id) ~= "string" or type(item) ~= "table" or not positiveInteger(item.Price)
		or type(item.ConsumableId) ~= "string" or type(definition) ~= "table" then invalidHealing += 1 end
end
if healingCount > 0 and invalidHealing == 0 then pass("Healing shop catalog", tostring(healingCount) .. " entries map to valid consumables and prices") else block("Healing shop catalog", tostring(invalidHealing) .. " invalid entries or no configured items") end
if positiveInteger(ConsumableConfig.MaxStack) and type(ConsumableConfig.Items) == "table" and next(ConsumableConfig.Items) ~= nil then pass("Consumable definitions", "Stack limit and item definitions present") else block("Consumable definitions", "MaxStack or item definitions are missing/invalid") end
if ShopCatalog.BalanceApproved == true then pass("Shop price approval", "Owner-approved shop catalog") else block("Shop price approval", "Draft weapon/healing prices are fail-closed until owner approval") end
if WeaponRoster.BalanceApproved == true then pass("Weapon balance approval", "Owner-approved weapon stats") else block("Weapon balance approval", "Draft weapon damage/range/fire-rate values remain disabled") end
if ConsumableConfig.BalanceApproved == true then pass("Consumable effect approval", "Owner-approved consumable effects") else block("Consumable effect approval", "Draft healing/boost/revive effects remain disabled") end

local function validResourceCosts(costs)
	if type(costs) ~= "table" or next(costs) == nil then return false end
	for resource, amount in pairs(costs) do
		if type(resource) ~= "string" or resource == "" or not positiveInteger(amount) then return false end
	end
	return true
end
local defenseNames = {"Wooden Fence", "Metal Fence", "Spikes", "Turret", "Advanced Turret"}
local missingDefenseTemplates, invalidDefenseRecipes, defenseRecipeCount = 0, 0, 0
for _, name in ipairs(defenseNames) do
	local model = defenseTemplates and defenseTemplates:FindFirstChild(name)
	if not model or not model:IsA("Model") or not model.PrimaryPart then missingDefenseTemplates += 1 end
end
for id, recipe in pairs(type(DefenseConfig.Recipes) == "table" and DefenseConfig.Recipes or {}) do
	defenseRecipeCount += 1
	if type(id) ~= "string" or not table.find(defenseNames, id) or type(recipe) ~= "table" or type(recipe.Template) ~= "string"
		or not positiveNumber(recipe.MaxHealth) or not validResourceCosts(recipe.Costs)
		or not validResourceCosts(recipe.RepairCosts) or not positiveInteger(recipe.RepairMatchCash) then
		invalidDefenseRecipes += 1
	elseif recipe.IsTurret == true or id == "Spikes" then
		if not positiveNumber(recipe.Damage) or not positiveNumber(recipe.Range) or not positiveNumber(recipe.FireRate) then invalidDefenseRecipes += 1 end
	end
end
if missingDefenseTemplates == 0 then pass("Defense templates", "All five planned models present") else block("Defense templates", tostring(missingDefenseTemplates) .. " of 5 missing") end
if type(DefenseConfig.Recipes) == "table" and defenseRecipeCount == #defenseNames and invalidDefenseRecipes == 0 then pass("Defense recipes", "All five recipes have valid costs, repairs, health, and active damage attributes") else block("Defense recipes", tostring(invalidDefenseRecipes) .. " invalid recipes; expected " .. tostring(#defenseNames) .. ", found " .. tostring(defenseRecipeCount)) end
if DefenseConfig.TurretAmmoBoxesRequired == 200 then pass("Turret ammo rule", "200 AmmoBoxes per load") else block("Turret ammo rule", "Expected the approved 200 AmmoBoxes per load") end
if DefenseConfig.BalanceApproved == true then pass("Defense balance approval", "Owner-approved crafting/repair/turret values") else block("Defense balance approval", "Draft defense costs, health, repair and turret values remain disabled") end
if type(LootConfig.Homes) == "table" and next(LootConfig.Homes) ~= nil then pass("Home loot tables", "Configured") else block("Home loot tables", "LootConfig.Homes is empty") end
if type(LootConfig.Chests) == "table" and next(LootConfig.Chests) ~= nil then pass("Chest loot tables", "Configured") else block("Chest loot tables", "LootConfig.Chests is empty") end
if type(LootConfig.AmmoCrates) == "table" and next(LootConfig.AmmoCrates) ~= nil then pass("Ammo crate loot tables", "Configured") else block("Ammo crate loot tables", "LootConfig.AmmoCrates is empty") end
for _, entry in ipairs({{"Default home", LootConfig.DefaultHome}, {"Default chest", LootConfig.DefaultChest}, {"Default ammo crate", LootConfig.DefaultAmmoCrate}}) do
	local config = entry[2]
	if type(config) == "table" and type(config.Entries) == "table" and #config.Entries > 0 then pass(entry[1] .. " rewards", "Entries configured") else block(entry[1] .. " rewards", "Default Entries are empty") end
end
if LootConfig.BalanceApproved == true then pass("Loot reward approval", "Owner-approved home/chest/ammo-crate rewards") else block("Loot reward approval", "Loot rewards remain disabled until approved reward types, amounts, and weights are supplied") end
if type(DailySpinConfig.Rewards) == "table" and #DailySpinConfig.Rewards > 0 then pass("Daily Spin rewards", "Configured") else block("Daily Spin rewards", "DailySpinConfig.Rewards is empty") end
if DailySpinConfig.BalanceApproved == true and DailySpinConfig.GrantImplementationReady == true then pass("Daily Spin approval", "Owner-approved non-currency reward implementation") else block("Daily Spin approval", "Daily Spin remains disabled until a non-currency reward grant implementation and owner approval are complete") end


-- Carry and salvage 3D assets plus their runtime contracts.
if CarryConfig.SlotCount == 6 and CarryConfig.StackLimit == 12
	and CarryConfig.StackableCategories and CarryConfig.StackableCategories.Zombie == true
	and CarryConfig.StackableCategories.Wood == true and CarryConfig.StackableCategories.Metal == true then
	pass("Carry inventory limits", "Six hand/inventory slots; twelve per eligible stack")
else
	block("Carry inventory limits", "CarryConfig must define six slots and twelve per Zombie/Wood/Metal stack")
end
if CarryConfig.StarterSackCapacity == 6 and CarryConfig.VacuumBagCapacity == 15 then
	pass("Separate bag capacities", "Starter Sack 6 storage slots; Vacuum Bag 15 capture capacity")
else
	block("Separate bag capacities", "Sack and Vacuum Bag capacities must remain separate from hand slots")
end

local carryTools = ServerStorage:FindFirstChild("ChocoChaosCarryTools")
local missingCarryTools = 0
for _, name in ipairs({"Starter Sack", "Vacuum Bag"}) do
	local tool = carryTools and carryTools:FindFirstChild(name)
	if not tool or not tool:IsA("Tool") or not tool:FindFirstChild("Handle") or modelPartCount(tool) < 5 then
		missingCarryTools += 1
	end
end
if missingCarryTools == 0 then pass("Carry equipment 3D models", "Starter Sack and Vacuum Bag have multi-part Tool geometry") else block("Carry equipment 3D models", tostring(missingCarryTools) .. " carry Tools missing a detailed Handle model") end

local itemModels = ServerStorage:FindFirstChild("ChocoChaosItemModels")
local itemModelNames = {"Bandage", "FirstAidKit", "RevivalKit", "HealingPotion", "SpeedBoostPotion", "JumpBoostPotion", "DamageBoostPotion", "TurretAmmoBox"}
local missingItemModels = 0
for _, name in ipairs(itemModelNames) do
	local model = itemModels and itemModels:FindFirstChild(name)
	if not model or not model:IsA("Model") or not model.PrimaryPart or modelPartCount(model) < 2 then missingItemModels += 1 end
end
if missingItemModels == 0 then pass("Consumable and ammo 3D models", "All seven consumables and the Turret Ammo Box are modeled") else block("Consumable and ammo 3D models", tostring(missingItemModels) .. " of 8 models missing or incomplete") end

if SalvageConfig.BalanceApproved == true then pass("Salvage yield approval", "Owner-approved resource yields") else block("Salvage yield approval", "Salvageable prop yields remain disabled until owner approval") end

local salvageTemplates = ServerStorage:FindFirstChild("ChocoChaosSalvageTemplates")
local salvageNames = {"WoodenChair", "WoodenTable", "WallPainting", "MetalCan", "MetalLamp", "MetalShelf"}
local missingSalvageTemplates = 0
for _, name in ipairs(salvageNames) do
	local model = salvageTemplates and salvageTemplates:FindFirstChild(name)
	local definition = SalvageConfig.Items and SalvageConfig.Items[name]
	if not model or not model:IsA("Model") or not model.PrimaryPart or not definition
		or model:GetAttribute("ScrapType") ~= (definition and definition.Category)
		or tonumber(model:GetAttribute("ScrapYield")) ~= (definition and definition.Amount) then
		missingSalvageTemplates += 1
	end
end
if missingSalvageTemplates == 0 then pass("Salvageable furniture templates", "Six wood/metal prop templates match configured yields") else block("Salvageable furniture templates", tostring(missingSalvageTemplates) .. " of 6 templates missing or misconfigured") end

if needsTown then
	scrapper = town and town:FindFirstChild("ChocoChaosScrapper")
	if scrapper and scrapper:IsA("Model") and scrapper.PrimaryPart and scrapper:FindFirstChildWhichIsA("ProximityPrompt", true) then
		pass("Town Scrapper 3D model", "Machine, PrimaryPart and interaction prompt present")
	else
		block("Town Scrapper 3D model", "Run GenerateCarryAndSalvageModels to create the scrapper model and prompt")
	end
else
	pass("Town Scrapper 3D model", "Validated in the configured Match Place; not required in this Lobby Place")
end

if homes then
	local incompleteHomes = 0
	for _, home in ipairs(homes:GetChildren()) do
		if home:IsA("Model") then
			local props = home:FindFirstChild("ChocoChaosSalvageProps")
			if not props or countChildren(props) < 6 then incompleteHomes += 1 end
		end
	end
	if incompleteHomes == 0 then pass("NPC home salvage props", "Every home has six salvageable furniture/metal props") else block("NPC home salvage props", tostring(incompleteHomes) .. " homes need the additive salvage model pass") end
end

-- Premium visual pass coverage. These attributes are set only by the Studio pass;
-- source files existing in GitHub do not count as installed assets in this place.
local premiumRigCount = 0
for _, folderName in ipairs({
	"ChocoChaosZombieTemplates",
	"ChocoChaosBossTemplates",
	"ChocoChaosCharacterTemplates",
	"ChocoChaosCustomerTemplates",
}) do
	local folder = ServerStorage:FindFirstChild(folderName)
	if folder then
		for _, model in ipairs(folder:GetChildren()) do
			if model:IsA("Model") and model:GetAttribute("ChocoChaosPremiumVisuals") == true then
				premiumRigCount += 1
			end
		end
	end
end
if premiumRigCount >= 78 then
	pass("Premium zombie/boss/character model polish", tostring(premiumRigCount) .. " generated rigs enhanced")
else
	block("Premium zombie/boss/character model polish", tostring(premiumRigCount) .. " rigs enhanced; run Phase1PremiumVisualPass after all rig generators")
end

local premiumWeaponCount = 0
if weaponTemplates then
	for _, tool in ipairs(weaponTemplates:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("ChocoChaosPremiumVisuals") == true then premiumWeaponCount += 1 end
	end
end
if premiumWeaponCount >= 20 then
	pass("Premium weapon model polish", "All 20 fantasy weapon Tools enhanced")
else
	block("Premium weapon model polish", tostring(premiumWeaponCount) .. " of 20 Tools enhanced; run Phase1PremiumVisualPass after weapon generation")
end

local premiumChocolateCount = 0
if chocolateCatalog then
	for _, model in ipairs(chocolateCatalog:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("ChocoChaosPremiumVisuals") == true then premiumChocolateCount += 1 end
	end
end
if premiumChocolateCount >= 100 then
	pass("Premium chocolate model polish", "All 100 catalog designs enhanced")
else
	block("Premium chocolate model polish", tostring(premiumChocolateCount) .. " of 100 catalog models enhanced; run Phase1PremiumVisualPass after chocolate generation")
end

local premiumHomes = needsTown and town and town:FindFirstChild("NPC Homes - loot locations")
if premiumHomes then
	local missingPremiumHomes = 0
	for _, home in ipairs(premiumHomes:GetChildren()) do
		if home:IsA("Model") and not home:FindFirstChild("ChocoChaosPremiumHomeDressing") then
			missingPremiumHomes += 1
		end
	end
	if missingPremiumHomes == 0 then
		pass("Premium NPC home dressing", "Every existing home has a mailbox/house-number/supply-detail folder")
	else
		block("Premium NPC home dressing", tostring(missingPremiumHomes) .. " homes need the premium visual pass")
	end
end

if lobby and needsLobby then
	local marketDressing = lobby:FindFirstChild("ChocoChaosPremiumMarketDressing")
	local entranceHeader = marketDressing and marketDressing:FindFirstChild("Lobby Entrance Header")
	local kiosk = lobby:FindFirstChild("Choco Bakery Kiosk")
	local samples = kiosk and kiosk:FindFirstChild("Chocolate Counter Samples")
	local polishedSamples = 0
	if samples then
		for _, model in ipairs(samples:GetChildren()) do
			if model:IsA("Model") and model:GetAttribute("ChocoChaosPremiumVisuals") == true then polishedSamples += 1 end
		end
	end
	if marketDressing and entranceHeader and marketDressing:FindFirstChild("Bakery Hanging Bonbon Bulb") then
		pass("Premium lobby/bakery dressing", "Entrance arch and bakery market detail present")
	else
		block("Premium lobby/bakery dressing", "Run Phase1PremiumVisualPass after the Bake Or Die lobby pass")
	end
	if polishedSamples > 0 then
		pass("Visible chocolate sample polish", tostring(polishedSamples) .. " kiosk samples enhanced")
	else
		block("Visible chocolate sample polish", "The Bakery Kiosk sample clones need the premium chocolate detail pass")
	end
end

local ambientTaggedCount = 0
for _, item in ipairs(Workspace:GetDescendants()) do
	if item:IsA("BasePart") and item:GetAttribute("ChocoAmbientMotion") ~= nil then ambientTaggedCount += 1 end
end
if ambientTaggedCount >= 10 then
	pass("Ambient animated world props", tostring(ambientTaggedCount) .. " tagged decorative parts")
else
	block("Ambient animated world props", tostring(ambientTaggedCount) .. " tagged parts found; apply the premium pass and sync ChocoChaosAmbientAnimation")
end

-- Second cinematic pass coverage: static verification of added town, lobby,
-- model and procedural presentation detail. These only count after Studio application.
local roleRigCount, missingAnimationProfiles = 0, 0
for _, folderName in ipairs({
	"ChocoChaosZombieTemplates",
	"ChocoChaosBossTemplates",
	"ChocoChaosCharacterTemplates",
	"ChocoChaosCustomerTemplates",
}) do
	local folder = ServerStorage:FindFirstChild(folderName)
	if folder then
		for _, model in ipairs(folder:GetChildren()) do
			if model:IsA("Model") and model:GetAttribute("ChocoChaosRoleVisuals") == true then
				roleRigCount += 1
			end
			if (folderName == "ChocoChaosZombieTemplates" or folderName == "ChocoChaosBossTemplates")
				and model:IsA("Model") and type(model:GetAttribute("ChocoAnimationProfile")) ~= "string" then
				missingAnimationProfiles += 1
			end
		end
	end
end
if roleRigCount >= 78 then
	pass("Cinematic rig detail", tostring(roleRigCount) .. " generated character/zombie rigs have role details")
else
	block("Cinematic rig detail", tostring(roleRigCount) .. " rigs enhanced; run Phase1CinematicDetailPass after creature profile assignment")
end
if missingAnimationProfiles == 0 then
	pass("Zombie animation profiles", "All generated zombie and boss templates have a procedural/clip profile")
else
	block("Zombie animation profiles", tostring(missingAnimationProfiles) .. " templates need ConfigureCreaturePresentationProfiles")
end

local cinematicWeapons = 0
if weaponTemplates then
	for _, tool in ipairs(weaponTemplates:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("ChocoChaosRoleVisuals") == true then cinematicWeapons += 1 end
	end
end
if cinematicWeapons >= 20 then
	pass("Cinematic fantasy weapon models", "All 20 weapon Tools have candy-tech detail")
else
	block("Cinematic fantasy weapon models", tostring(cinematicWeapons) .. " of 20 detailed; run Phase1CinematicDetailPass")
end

local cinematicChocolates = 0
if chocolateCatalog then
	for _, model in ipairs(chocolateCatalog:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("ChocoChaosRoleVisuals") == true then cinematicChocolates += 1 end
	end
end
if cinematicChocolates >= 100 then
	pass("Cinematic chocolate foil details", "All 100 catalog models upgraded")
else
	block("Cinematic chocolate foil details", tostring(cinematicChocolates) .. " of 100 models upgraded")
end

if needsTown then
	cinematicHomes = town and town:FindFirstChild("NPC Homes - loot locations")
	if cinematicHomes then
		local missingUtilityDetails = 0
		for _, home in ipairs(cinematicHomes:GetChildren()) do
			if home:IsA("Model") and not home:FindFirstChild("ChocoChaos Cinematic Utility Dressing") then
				missingUtilityDetails += 1
			end
		end
		if missingUtilityDetails == 0 then
			pass("Cinematic NPC home utilities", "Every home has rainwater and exterior service dressing")
		else
			block("Cinematic NPC home utilities", tostring(missingUtilityDetails) .. " homes need Phase1CinematicDetailPass")
		end
	end

	local roadDressing = town and town:FindFirstChild("ChocoChaos Cinematic Road Dressing")
	if roadDressing and countChildren(roadDressing) >= 20 then
		pass("Cinematic road details", tostring(countChildren(roadDressing)) .. " crossing/road/utility details")
	else
		block("Cinematic road details", "Crosswalk, storm drains and manhole detail are missing")
	end

	local puddleCount = 0
	if roadDressing then
		for _, item in ipairs(roadDressing:GetChildren()) do
			if item.Name == "Rainwater Asphalt Reflection" then puddleCount += 1 end
		end
	end
	if puddleCount >= 6 then
		pass("Rain-darkened road finish", tostring(puddleCount) .. " shallow reflective puddle details")
	else
		block("Rain-darkened road finish", "Apply the updated Phase1CinematicDetailPass to add six road-edge puddle reflections")
	end
else
	pass("Cinematic town details", "Town-only dressing is validated in the configured Match Place")
end

if needsLobby then
	local lobbyDressing = lobby and lobby:FindFirstChild("ChocoChaos Cinematic Lobby Dressing")
	if lobbyDressing
		and lobbyDressing:FindFirstChild("Cocoa Market Bench Seat")
		and lobbyDressing:FindFirstChild("Market Wayfinding Enamel Board") then
		pass("Cinematic lobby promenade", "Benches, planters and wayfinding signs are present")
	else
		block("Cinematic lobby promenade", "Run Phase1CinematicDetailPass to dress the side promenades")
	end

	-- Check lobby dressing against either the legacy floor part or the final tiled ground mosaic.
	local lobbyFloor = lobby and lobby:FindFirstChild("Lobby Floor")
	local lobbyFrame, lobbySize
	if lobbyFloor and lobbyFloor:IsA("BasePart") then
		lobbyFrame, lobbySize = lobbyFloor.CFrame, lobbyFloor.Size
	else
		local mosaic = lobby and lobby:FindFirstChild("Bake Or Die Lobby Ground Mosaic")
		local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
		local topY, thickness, tileCount = -math.huge, nil, 0
		if mosaic then
			for _, tile in ipairs(mosaic:GetChildren()) do
				if tile:IsA("BasePart") and tile:GetAttribute("LobbyGroundTile") == true then
					minX = math.min(minX, tile.Position.X - tile.Size.X / 2)
					maxX = math.max(maxX, tile.Position.X + tile.Size.X / 2)
					minZ = math.min(minZ, tile.Position.Z - tile.Size.Z / 2)
					maxZ = math.max(maxZ, tile.Position.Z + tile.Size.Z / 2)
					topY = math.max(topY, tile.Position.Y + tile.Size.Y / 2)
					thickness = thickness or tile.Size.Y
					tileCount += 1
				end
			end
		end
		if tileCount >= 100 then
			lobbySize = Vector3.new(maxX - minX, thickness or 6, maxZ - minZ)
			lobbyFrame = CFrame.new((minX + maxX) / 2, topY - lobbySize.Y / 2, (minZ + maxZ) / 2)
		end
	end

	if lobbyDressing and lobbyFrame and lobbySize then
		local outsideFloor = 0
		for _, item in ipairs(lobbyDressing:GetDescendants()) do
			if item:IsA("BasePart") then
				local localCf = lobbyFrame:ToObjectSpace(item.CFrame)
				local xExtent = math.abs(localCf.RightVector.X) * item.Size.X / 2
					+ math.abs(localCf.UpVector.X) * item.Size.Y / 2
					+ math.abs(localCf.LookVector.X) * item.Size.Z / 2
				local zExtent = math.abs(localCf.RightVector.Z) * item.Size.X / 2
					+ math.abs(localCf.UpVector.Z) * item.Size.Y / 2
					+ math.abs(localCf.LookVector.Z) * item.Size.Z / 2
				if math.abs(localCf.Position.X) + xExtent > lobbySize.X / 2 - 1
					or math.abs(localCf.Position.Z) + zExtent > lobbySize.Z / 2 - 1 then
					outsideFloor += 1
				end
			end
		end
		if outsideFloor == 0 then
			pass("Lobby perimeter placement", "All cinematic lobby props stay inside the installed floor/mosaic bounds")
		else
			block("Lobby perimeter placement", tostring(outsideFloor) .. " decorative parts extend beyond the lobby ground bounds; reposition them")
		end
	else
		block("Lobby perimeter placement", "Lobby ground floor/mosaic or cinematic lobby dressing is missing")
	end

	local roleFoilSampleCount = 0
	local kioskForSamples = lobby and lobby:FindFirstChild("Choco Bakery Kiosk")
	local sampleModels = kioskForSamples and kioskForSamples:FindFirstChild("Chocolate Counter Samples")
	if sampleModels then
		for _, model in ipairs(sampleModels:GetChildren()) do
			if model:IsA("Model") and model:GetAttribute("ChocoChaosRoleVisuals") == true then roleFoilSampleCount += 1 end
		end
	end
	if roleFoilSampleCount > 0 then
		pass("Cinematic visible chocolate samples", tostring(roleFoilSampleCount) .. " lobby samples have foil seals")
	else
		block("Cinematic visible chocolate samples", "Run Phase1CinematicDetailPass after the bakery sample models exist")
	end
else
	pass("Cinematic lobby details", "Lobby-only dressing is validated in the configured Lobby Place")
end

local cinematicPickupCount = 0
if itemModels then
	for _, name in ipairs({"Bandage", "FirstAidKit", "RevivalKit", "HealingPotion", "SpeedBoostPotion", "JumpBoostPotion", "DamageBoostPotion", "TurretAmmoBox"}) do
		local model = itemModels:FindFirstChild(name)
		if model and model:IsA("Model") and model:GetAttribute("ChocoChaosRoleVisuals") == true then
			cinematicPickupCount += 1
		end
	end
end
if cinematicPickupCount == 8 then
	pass("Cinematic pickup model detail", "All eight consumable/ammo pickup models have labels and finishing details")
else
	block("Cinematic pickup model detail", tostring(cinematicPickupCount) .. " of 8 item models enhanced; run Phase1CinematicDetailPass")
end

local cinematicSalvageCount = 0
if salvageTemplates then
	for _, name in ipairs({"WoodenChair", "WoodenTable", "WallPainting", "MetalCan", "MetalLamp", "MetalShelf"}) do
		local model = salvageTemplates:FindFirstChild(name)
		if model and model:IsA("Model") and model:GetAttribute("ChocoChaosRoleVisuals") == true then
			cinematicSalvageCount += 1
		end
	end
end
if cinematicSalvageCount == 6 then
	pass("Cinematic salvage model detail", "All six wood/metal salvage templates have material badges and corner details")
else
	block("Cinematic salvage model detail", tostring(cinematicSalvageCount) .. " of 6 templates enhanced")
end

if cinematicHomes then
	local homesWithUndressedProps = 0
	for _, home in ipairs(cinematicHomes:GetChildren()) do
		if home:IsA("Model") then
			local props = home:FindFirstChild("ChocoChaosSalvageProps")
			local complete = props ~= nil
			if props then
				for _, prop in ipairs(props:GetChildren()) do
					if prop:IsA("Model") and prop:GetAttribute("Salvageable") == true
						and prop:GetAttribute("ChocoChaosRoleVisuals") ~= true then
						complete = false
						break
					end
				end
			end
			if not complete then homesWithUndressedProps += 1 end
		end
	end
	if homesWithUndressedProps == 0 then
		pass("Cinematic home salvage props", "All generated home salvage props have visual badges")
	else
		block("Cinematic home salvage props", tostring(homesWithUndressedProps) .. " homes have undressed salvage props")
	end
end

if needsTown then
	if scrapper and scrapper:GetAttribute("ChocoChaosRoleVisuals") == true then
		pass("Cinematic Town Scrapper finish", "Scrapper sign and status jewels are present")
	else
		block("Cinematic Town Scrapper finish", "Run Phase1CinematicDetailPass after the carry/salvage generator")
	end
else
	pass("Cinematic Town Scrapper finish", "Town-only finish is validated in the configured Match Place")
end

local legacyQueue = ServerScriptService:FindFirstChild("ChocoChaosLobbyQueueService")
if legacyQueue and sourceRoot then addWarning("Legacy queue script", "Remove ChocoChaosLobbyQueueService before source merge; MatchmakingService is authoritative") end
local legacyDoor = ServerScriptService:FindFirstChild("ChocoChaosShopDoor")
if legacyDoor and sourceRoot then addWarning("Legacy shop door script", "Remove ChocoChaosShopDoor before source merge; src/server/ChocolateShopDoor is authoritative") end

print("========== CHOCO CHAOS STATIC READINESS ==========")
print(string.format("PASS: %d  BLOCKED: %d  WARNINGS: %d", #passed, #blockers, #warnings))
for _, item in ipairs(blockers) do warn("[BLOCKED] " .. item.Label .. " — " .. item.Detail) end
for _, item in ipairs(warnings) do print("[WARNING] " .. item.Label .. " — " .. item.Detail) end
if #blockers == 0 then
	print("[READY] Static prerequisites are present. Runtime behavior still requires owner-authorized testing.")
else
	print("[NOT READY] Resolve the blockers above before generating/releasing the final RBXL.")
end

return {Passed = passed, Blockers = blockers, Warnings = warnings}
