-- CHOCO CHAOS — read-only validator for the town expansion / grand avenue / gate pass.
-- Run in Studio Edit mode AFTER Phase1TownExpansionAndGrandGatePass.luau.
local Workspace = game:GetService("Workspace")
local root = Workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "BLOCKER: ChocoChaos_Phase1 is missing")
local town = root:FindFirstChild("Town")
assert(town, "BLOCKER: Town folder is missing")

local passed, blocked = {}, {}
local function pass(name, detail) table.insert(passed, {Name = name, Detail = detail}) end
local function block(name, detail) table.insert(blocked, {Name = name, Detail = detail}) end
local function countParts(folder)
	local count = 0
	if folder then
		for _, item in ipairs(folder:GetDescendants()) do
			if item:IsA("BasePart") then count += 1 end
		end
	end
	return count
end

local homes = town:FindFirstChild("NPC Homes - loot locations")
local totalHomes, expansionHomes = 0, 0
if homes then
	for _, item in ipairs(homes:GetChildren()) do
		if item:IsA("Model") and item.Name:match("^NPC Home %d%d$") then
			totalHomes += 1
			if item:GetAttribute("TownExpansionAdded") == true then expansionHomes += 1 end
		end
	end
end
if totalHomes >= 40 and expansionHomes >= 8 then
	pass("Residential expansion", string.format("%d total homes; %d expansion homes", totalHomes, expansionHomes))
else
	block("Residential expansion", string.format("%d total homes and %d expansion homes; expected at least 40 and 8", totalHomes, expansionHomes))
end

local ground = town:FindFirstChild("Town Ground")
local road = town:FindFirstChild("Main Road")
if ground and ground.Size.X >= 600 and ground.Size.Z >= 700 then
	pass("Expanded town ground", string.format("%.0f x %.0f studs", ground.Size.X, ground.Size.Z))
else
	block("Expanded town ground", "Town Ground should be at least 600 x 700 studs")
end
if road and road.Size.X >= 54 and road.Size.Z >= 640 then
	pass("Grand Avenue", string.format("%.0f studs wide and %.0f studs long", road.Size.X, road.Size.Z))
else
	block("Grand Avenue", "Main Road should be at least 54 studs wide and 640 studs long")
end

local northWall = town:FindFirstChild("North Wall")
local westWall = town:FindFirstChild("West Wall")
local eastWall = town:FindFirstChild("East Wall")
local southWest = town:FindFirstChild("South Wall West")
local southEast = town:FindFirstChild("South Wall East")
if northWall and westWall and eastWall and southWest and southEast
	and math.abs(westWall.Position.X + 294) <= 1
	and math.abs(eastWall.Position.X - 294) <= 1
	and math.abs(southWest.Position.Z - 399) <= 1
	and math.abs(southEast.Position.Z - 399) <= 1 then
	pass("Expanded town perimeter", "North/south and side walls align with the new 600 x 700 footprint")
else
	block("Expanded town perimeter", "One or more perimeter walls are missing or still at old coordinates")
end

local gateWest = town:FindFirstChild("Gate Pillar West")
local gateEast = town:FindFirstChild("Gate Pillar East")
local gateArch = town:FindFirstChild("Open Gate Arch")
local gateOpening = 0
if gateWest and gateEast then
	gateOpening = math.abs(gateEast.Position.X - gateWest.Position.X)
		- gateWest.Size.X * 0.5 - gateEast.Size.X * 0.5
end
local gateDetails = town:FindFirstChild("Town Grand Gate Upgrade")
if gateWest and gateEast and gateArch and gateOpening >= 100 and gateDetails
	and gateDetails:FindFirstChild("Grand Gate Welcome Plaque")
	and gateDetails:FindFirstChild("Grand Gate Cobblestone Threshold") then
	pass("Grand open town gate", string.format("%.0f-stud clear opening with arch, sign and threshold", gateOpening))
else
	block("Grand open town gate", string.format("Clear opening %.0f studs or gate architecture is incomplete", gateOpening))
end

local plaza = town:FindFirstChild("Town Grand Heart Plaza Upgrade")
if plaza and plaza:FindFirstChild("Heart Plaza Lower Foundation")
	and plaza:FindFirstChild("Heart Plaza Brass Reveal Tier")
	and plaza:FindFirstChild("Heart Plaza Marble Walking Surface")
	and plaza:FindFirstChild("Heart Plaza Main Sign") then
	pass("Town Heart grand plaza", string.format("%d 3D plaza parts", countParts(plaza)))
else
	block("Town Heart grand plaza", "Expanded multi-tier plaza / sign is missing")
end

local roadDetails = town:FindFirstChild("Town Expansion Road Details")
local roadDetailParts = countParts(roadDetails)
if roadDetailParts >= 80 then pass("Road markings and roadside presentation", tostring(roadDetailParts) .. " detail parts")
else block("Road markings and roadside presentation", string.format("%d parts; expected at least 80", roadDetailParts)) end

local unsafeDetails = 0
-- These surfaces are meant to carry player movement. Every other new part is decoration.
local walkableDetailNames = {
	["Heart Plaza Lower Foundation"] = true,
	["Heart Plaza Brass Reveal Tier"] = true,
	["Heart Plaza Marble Walking Surface"] = true,
	["Heart Plaza West Entry Step"] = true,
	["Grand Gate Cobblestone Threshold"] = true,
}
local function checkVisualFolder(folder)
	if folder then
		for _, item in ipairs(folder:GetDescendants()) do
			if item:IsA("BasePart") then
				local shouldCollide = walkableDetailNames[item.Name] == true
				if (item.CanCollide ~= shouldCollide) or item.CanTouch or item.CanQuery then
					unsafeDetails += 1
				end
			end
		end
	end
end
checkVisualFolder(gateDetails)
checkVisualFolder(plaza)
checkVisualFolder(roadDetails)
if homes then
	for _, home in ipairs(homes:GetChildren()) do
		if home:IsA("Model") then checkVisualFolder(home:FindFirstChild("Town Expansion House Details")) end
	end
end
if unsafeDetails == 0 then
	pass("Decorative detail interaction flags", "Only the plaza platform/steps and gate threshold collide; all other detail parts are non-collidable, non-touchable and non-queryable")
else
	block("Decorative detail interaction flags", tostring(unsafeDetails) .. " detail parts have incorrect collision/touch/query flags")
end

print("========== CHOCO CHAOS TOWN EXPANSION VALIDATION ==========")
print(string.format("PASS: %d  BLOCKED: %d", #passed, #blocked))
for _, item in ipairs(passed) do print("[PASS] " .. item.Name .. " — " .. item.Detail) end
for _, item in ipairs(blocked) do warn("[BLOCKED] " .. item.Name .. " — " .. item.Detail) end
if #blocked == 0 then
	print("[READY] Structure checks passed. Walk through every road, house entrance, Heart approach and gate opening in Studio.")
else
	print("[NOT READY] Apply missing map geometry and rerun this read-only validator.")
end
return {Passed = passed, Blockers = blocked, UnsafeDetailParts = unsafeDetails}
