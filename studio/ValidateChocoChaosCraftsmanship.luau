-- CHOCO CHAOS — read-only validator for the second-stage 3D craftsmanship pass.
-- Run in Roblox Studio Edit mode AFTER Phase1PhotorealCraftsmanshipPass.luau.
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local passed, blocked = {}, {}
local function pass(name, detail) table.insert(passed, {Name = name, Detail = detail}) end
local function block(name, detail) table.insert(blocked, {Name = name, Detail = detail}) end

local function countFinished(folderName, minimum, label)
	local source = ServerStorage:FindFirstChild(folderName)
	local count = 0
	if source then
		for _, item in ipairs(source:GetChildren()) do
			if item:GetAttribute("ChocoChaosCraftsmanshipFinished") == true then count += 1 end
		end
	end
	if count >= minimum then pass(label, string.format("%d finished", count))
	else block(label, string.format("%d finished; expected at least %d", count, minimum)) end
	return count
end

countFinished("ChocoChaosChocolateCatalog", 100, "100 chocolate catalogue models")
countFinished("ChocoChaosItemModels", 8, "Eight healing/supply models")
countFinished("ChocoChaosWeaponTools", 24, "24 fictional candy-fantasy props")
countFinished("ChocoChaosCharacterTemplates", 2, "Player character templates")
countFinished("ChocoChaosCustomerTemplates", 1, "Customer rig")
countFinished("ChocoChaosCarryTools", 2, "Carry equipment")
countFinished("ChocoChaosDefenseTemplates", 5, "Defense templates")
countFinished("ChocoChaosSalvageTemplates", 6, "Salvage templates")

local creatureCount = 0
for _, folderName in ipairs({"ChocoChaosZombieTemplates", "ChocoChaosBossTemplates"}) do
	local source = ServerStorage:FindFirstChild(folderName)
	if source then
		for _, item in ipairs(source:GetChildren()) do
			if item:GetAttribute("ChocoChaosCraftsmanshipFinished") == true then creatureCount += 1 end
		end
	end
end
if creatureCount >= 78 then pass("Zombie and boss rigs", tostring(creatureCount) .. " finished")
else block("Zombie and boss rigs", string.format("%d finished; expected at least 78", creatureCount)) end

local world = Workspace:FindFirstChild("ChocoChaos_Phase1")
local town = world and world:FindFirstChild("Town")
local lobby = world and world:FindFirstChild("Lobby")
local crafting = town and town:FindFirstChild("Crafting Table")
if crafting and crafting:GetAttribute("ChocoChaosCraftsmanshipFinished") == true then
	pass("Crafting table", tostring(crafting:GetAttribute("ChocoChaosCraftsmanshipParts")) .. " new detail instances")
else
	block("Crafting table", "Crafting Table/worktop not found or pass not applied")
end
local scrapper = town and town:FindFirstChild("ChocoChaosScrapper")
if scrapper and scrapper:GetAttribute("ChocoChaosCraftsmanshipFinished") == true then
	pass("Town scrapper", tostring(scrapper:GetAttribute("ChocoChaosCraftsmanshipParts")) .. " new detail instances")
else
	block("Town scrapper", "Town scrapper/base not found or pass not applied")
end

local shop = town and town:FindFirstChild("Chocolate Shop")
local upgrade = shop and shop:FindFirstChild("Chocolate Shop Phase1 Upgrade")
local fixtures = upgrade and upgrade:FindFirstChild("Interior Fixtures")
local workshop = fixtures and fixtures:FindFirstChild("ChocoChaosCraftsmanshipWorkshopDetail")
local workshopParts = 0
if workshop then
	for _, item in ipairs(workshop:GetDescendants()) do if item:IsA("BasePart") then workshopParts += 1 end end
end
local bakery = lobby and lobby:FindFirstChild("Choco Bakery Kiosk")
local bakeryDetail = bakery and bakery:FindFirstChild("ChocoChaosCraftsmanshipBakeryDetail")
local bakeryParts = 0
if bakeryDetail then
	for _, item in ipairs(bakeryDetail:GetDescendants()) do if item:IsA("BasePart") then bakeryParts += 1 end end
end
if workshopParts >= 20 and bakeryParts >= 4 then
	pass("Mixer, creature scrapper and bakery", string.format("%d workshop + %d bakery parts", workshopParts, bakeryParts))
else
	block("Mixer, creature scrapper and bakery", string.format("%d workshop + %d bakery parts; expected at least 20 + 4", workshopParts, bakeryParts))
end

local townPropCount = 0
for _, folderName in ipairs({"Rare Chests", "Ammo Supply Crates"}) do
	local source = town and town:FindFirstChild(folderName)
	if source then
		for _, item in ipairs(source:GetChildren()) do
			if item:GetAttribute("ChocoChaosCraftsmanshipFinished") == true then townPropCount += 1 end
		end
	end
end
if townPropCount >= 8 then pass("Town rare chests and supply crates", tostring(townPropCount) .. " finished")
else block("Town rare chests and supply crates", string.format("%d finished; expected at least 8", townPropCount)) end

local detailParts, unsafe = 0, 0
local roots = {ServerStorage}
if world then table.insert(roots, world) end
for _, root in ipairs(roots) do
	for _, item in ipairs(root:GetDescendants()) do
		if item:IsA("Folder") and item:GetAttribute("ChocoChaosCraftsmanshipOwner") == true then
			for _, part in ipairs(item:GetDescendants()) do
				if part:IsA("BasePart") then
					detailParts += 1
					if part.CanCollide or part.CanTouch or part.CanQuery then unsafe += 1 end
				end
			end
		end
	end
end
if detailParts > 0 and unsafe == 0 then
	pass("Decorative interaction safety", string.format("%d parts are non-collidable, non-touchable and non-queryable", detailParts))
else
	block("Decorative interaction safety", string.format("%d total detail parts; %d unsafe", detailParts, unsafe))
end

print("========== CHOCO CHAOS CRAFTSMANSHIP VALIDATION ==========")
print(string.format("PASS: %d  BLOCKED: %d", #passed, #blocked))
for _, item in ipairs(passed) do print("[PASS] " .. item.Name .. " — " .. item.Detail) end
for _, item in ipairs(blocked) do warn("[BLOCKED] " .. item.Name .. " — " .. item.Detail) end
if #blocked == 0 then print("[READY] All measured 3D craftsmanship groups pass. Visual inspection is still required.")
else print("[NOT READY] Apply missing base assets or finish details and rerun this read-only validator.") end
return {Passed = passed, Blockers = blocked, DetailPartCount = detailParts, UnsafeDetailPartCount = unsafe}
