-- Read-only structural acceptance checks for the CHOCO CHAOS lobby.
-- Run in Roblox Studio Edit mode after the lobby passes and Rojo source sync.
-- Does not modify Workspace or start a Play session.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local ServerScriptService = game:GetService("ServerScriptService")

local root = Workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "BLOCKER: ChocoChaos_Phase1 is missing")
local lobby = root:FindFirstChild("Lobby")
assert(lobby, "BLOCKER: Lobby folder is missing")

local function countNamed(parent, name)
	local count = 0
	for _, child in ipairs(parent:GetChildren()) do
		if child.Name == name then count += 1 end
	end
	return count
end

local ground = lobby:FindFirstChild("Bake Or Die Lobby Ground Mosaic")
assert(ground, "BLOCKER: tiled lobby ground is missing")
local tiles, minX, maxX, minZ, maxZ = 0, math.huge, -math.huge, math.huge, -math.huge
for _, tile in ipairs(ground:GetChildren()) do
	if tile:IsA("BasePart") and tile:GetAttribute("LobbyGroundTile") == true then
		tiles += 1
		minX = math.min(minX, tile.Position.X - tile.Size.X / 2)
		maxX = math.max(maxX, tile.Position.X + tile.Size.X / 2)
		minZ = math.min(minZ, tile.Position.Z - tile.Size.Z / 2)
		maxZ = math.max(maxZ, tile.Position.Z + tile.Size.Z / 2)
	end
end
assert(tiles >= 200, "BLOCKER: lobby ground mosaic is incomplete (" .. tiles .. " marked tiles)")
assert(maxX - minX >= 320 and maxZ - minZ >= 280, "BLOCKER: lobby ground footprint is too small")

-- The current south wall has no opening; spawn must be on its interior side.
local spawn = lobby:FindFirstChild("LobbySpawn")
assert(spawn and spawn:IsA("BasePart"), "BLOCKER: LobbySpawn is missing")
assert(spawn.Position.Z <= -260 and spawn.Position.Z > minZ,
	"BLOCKER: LobbySpawn is outside or beyond the south chocolate wall")

-- The wall carries a readable physical CHOCO CHAOS sign.
local generated = lobby:FindFirstChild("Chocolate Lobby UI Pass - Generated")
local brandSign = generated and generated:FindFirstChild("CHOCO CHAOS Welcome Sign Frame")
assert(brandSign and brandSign:FindFirstChildOfClass("SurfaceGui"),
	"BLOCKER: raised chocolate lobby welcome sign is missing")

-- There must be exactly one walkway collection. This script does not add walkways.
local paths = lobby:FindFirstChild("Premium Cocoa Stone Footpaths")
assert(paths and paths:IsA("Folder"), "BLOCKER: canonical paver network is missing")
for _, oldName in ipairs({"Bake Or Die Lobby Paths", "Lobby Footpaths - Phase Ready"}) do
	assert(not lobby:FindFirstChild(oldName), "BLOCKER: obsolete path folder remains: " .. oldName)
end
assert(not paths:FindFirstChild("Spin Pavilion Door Approach"), "BLOCKER: obsolete second wheel approach remains")

local pavers, duplicateCenters = {}, 0
for _, item in ipairs(paths:GetDescendants()) do
	if item:IsA("BasePart") and item.Name == "Individually Laid Cobble Paver" then
		for _, prior in ipairs(pavers) do
			if math.abs(prior.X - item.Position.X) <= 0.25
				and math.abs(prior.Z - item.Position.Z) <= 0.25
				and math.abs(prior.Y - item.Position.Y) <= 0.12 then
				duplicateCenters += 1
				break
			end
		end
		table.insert(pavers, item.Position)
	end
end
assert(#pavers >= 50, "BLOCKER: canonical path has too few pavers (" .. #pavers .. ")")
assert(duplicateCenters == 0, "BLOCKER: " .. duplicateCenters .. " overlapping paver centers remain")

-- Exactly four physical queues, with join/leave access still available.
local pads = lobby:FindFirstChild("Square Game Pads - Touch Queues")
assert(pads and #pads:GetChildren() == 4, "BLOCKER: expected exactly four queue pad models")
for index, mode in ipairs({"Solo", "Duo", "Trio", "Squad"}) do
	local pad = pads:FindFirstChild(string.format("Square Game Pad %02d", index))
	assert(pad, "BLOCKER: missing " .. mode .. " queue pad")
	local floor = pad:FindFirstChild("Square Pad Floor")
	local join = pad:FindFirstChild("Touch to Join " .. index)
	local sign = pad:FindFirstChild("Queue Status Sign")
	assert(floor and floor:IsA("BasePart") and floor.CanTouch, "BLOCKER: " .. mode .. " floor cannot be touched")
	assert(join and join:IsA("BasePart") and join.CanTouch, "BLOCKER: " .. mode .. " join plate cannot be touched")
	assert(join:FindFirstChild("JoinQueuePrompt"), "BLOCKER: " .. mode .. " has no Join Queue prompt")
	assert(sign and sign:FindFirstChild("LeaveQueuePrompt"), "BLOCKER: " .. mode .. " has no Leave Queue prompt")
	assert(pad:GetAttribute("QueueMode") == mode, "BLOCKER: " .. mode .. " mode attribute is wrong")
end

-- The wheel is physical 3D geometry and is under the same pavilion searched by the server.
local pavilion = lobby:FindFirstChild("Daily Spin Pavilion")
assert(pavilion and pavilion:IsA("Model"), "BLOCKER: Daily Spin Pavilion is missing")
local wheel = pavilion:FindFirstChild("Choco Chaos Chocolate Wheel")
assert(wheel and wheel:IsA("Model"), "BLOCKER: physical Chocolate Wheel model is missing from Daily Spin Pavilion")
local rotor = wheel:FindFirstChild("Rotating Prize Wheel")
assert(rotor and rotor:IsA("Model") and rotor.PrimaryPart, "BLOCKER: wheel rotor or PrimaryPart is missing")
local markerCount = 0
for _, item in ipairs(rotor:GetDescendants()) do
	if item:IsA("BasePart") and item.Name:match("^Prize Slice Marker") then markerCount += 1 end
end
assert(markerCount == 8, "BLOCKER: expected 8 physical prize markers, found " .. markerCount)
local wheelPrompt = wheel:FindFirstChild("Wheel Interaction Anchor")
local wheelPromptObject = wheelPrompt and wheelPrompt:FindFirstChild("Open Lobby Panel")
assert(wheelPromptObject and wheelPromptObject:GetAttribute("ChocoOpenPanel") == "DailySpin",
	"BLOCKER: wheel interaction prompt is not connected to the DailySpin UI")

-- Core lobby businesses and physical global records.
for _, name in ipairs({"Choco Bakery Kiosk", "Character Shop", "Daily Spin Pavilion"}) do
	local model = lobby:FindFirstChild(name)
	assert(model and model:IsA("Model"), "BLOCKER: " .. name .. " model is missing")
end
local boards = lobby:FindFirstChild("Lobby Leaderboards - Visual Boards")
assert(boards and #boards:GetChildren() == 3, "BLOCKER: expected three physical player-record boards")
for _, title in ipairs({"MOST DAYS SURVIVED", "MOST ZOMBIES KILLED", "MOST CHOCO COINS EARNED"}) do
	local board = boards:FindFirstChild(title .. " - Static Display")
	assert(board, "BLOCKER: missing physical record board " .. title)
	local slots = 0
	for _, item in ipairs(board:GetDescendants()) do
		if item:IsA("BasePart") and item.Name == "Leaderboard Entry Slot" then slots += 1 end
	end
	assert(slots == 10, "BLOCKER: " .. title .. " should have 10 live score rows")
end

-- Runtime integration objects required by the unified UI and live record boards.
local clientRoot = StarterPlayer:FindFirstChild("StarterPlayerScripts")
clientRoot = clientRoot and clientRoot:FindFirstChild("ChocoChaosClient")
assert(clientRoot and clientRoot:FindFirstChild("ChocoChaosHubGui"),
	"BLOCKER: unified chocolate lobby UI LocalScript has not been synced")
assert(clientRoot:FindFirstChild("ChocoChaosQueue"),
	"BLOCKER: queue LocalScript has not been synced")
local chocolateUI = clientRoot:FindFirstChild("ChocoChaosChocolateUI")
assert(chocolateUI and chocolateUI:IsA("ModuleScript"),
	"BLOCKER: shared 3D Chocolate UI ModuleScript has not been synced")
assert(clientRoot:FindFirstChild("ChocoChaosShop"),
	"BLOCKER: chocolate-styled Healing/Weapon shop LocalScript has not been synced")
assert(clientRoot:FindFirstChild("ChocoChaosSurvivalHUD"),
	"BLOCKER: active chocolate match HUD (SurvivalHUD) has not been synced")
local serverRoot = ServerScriptService:FindFirstChild("ChocoChaosServer")
local services = serverRoot and serverRoot:FindFirstChild("Services")
assert(services and services:FindFirstChild("LobbyHubService"),
	"BLOCKER: LobbyHubService has not been synced")
assert(services:FindFirstChild("DailySpinService"), "BLOCKER: DailySpinService is missing")
assert(services:FindFirstChild("LeaderboardBoardService"), "BLOCKER: LeaderboardBoardService is missing")

-- Premium 3D chocolate-world dressing pass.
local polish = lobby:FindFirstChild("ChocoChaos 3D Chocolate Lobby Polish")
assert(polish and polish:IsA("Folder"), "BLOCKER: 3D Chocolate Lobby Polish pass has not been applied")
assert(polish:FindFirstChild("Choco Town Mascot Statue"), "BLOCKER: 3D Choco Town mascot statue is missing")
assert(polish:FindFirstChild("3D Chocolate Fountain Display"), "BLOCKER: 3D Cocoa Falls fountain is missing")
local entryColumns = 0
for _, item in ipairs(polish:GetChildren()) do
	if item:IsA("Model") and item.Name:match("^Chocolate Entry Bonbon Column") then entryColumns += 1 end
end
assert(entryColumns == 2, "BLOCKER: expected two 3D chocolate entry columns")
for _, item in ipairs(polish:GetDescendants()) do
	if item:IsA("BasePart") then
		assert(item.CanCollide == false, "BLOCKER: a decorative 3D lobby piece is collidable: " .. item:GetFullName())
	end
end

local bootstrap = serverRoot and serverRoot:FindFirstChild("Bootstrap")
assert(bootstrap, "BLOCKER: server Bootstrap is missing; runtime UI remotes are created there when a server starts")
local shared = ReplicatedStorage:FindFirstChild("ChocoChaosShared")
local sharedConfig = shared and shared:FindFirstChild("Config")
assert(sharedConfig and sharedConfig:FindFirstChild("DailySpinConfig"),
	"BLOCKER: DailySpinConfig has not been synced")

print(string.format(
	"[CHOCO LOBBY READY] %d ground tiles, %d canonical pavers, 4 queues, 8 wheel markers, 3 record boards, 2 3D entry columns, mascot and shared 3D HUD/shop/queue module. Structural checks passed; controller, touch and DataStore behavior still require Play-mode testing.",
	tiles, #pavers
))
