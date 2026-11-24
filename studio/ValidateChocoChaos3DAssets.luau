-- CHOCO CHAOS — read-only validation for the ultimate 3D asset finish pass.
-- Run in Roblox Studio Edit mode AFTER Phase1UltimateAssetRealismPass.
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local passed, blocked = {}, {}
local function pass(name, detail) table.insert(passed, {Name = name, Detail = detail}) end
local function block(name, detail) table.insert(blocked, {Name = name, Detail = detail}) end
local function countParts(root)
	local count = 0
	if root then
		for _, item in ipairs(root:GetDescendants()) do
			if item:IsA("BasePart") then count += 1 end
		end
	end
	return count
end
local function countTagged(folderName, attribute, expected, label)
	local folder = ServerStorage:FindFirstChild(folderName)
	local count = 0
	if folder then
		for _, item in ipairs(folder:GetChildren()) do
			if (item:IsA("Model") or item:IsA("Tool")) and item:GetAttribute(attribute) == true then
				count += 1
			end
		end
	end
	if count >= expected then
		pass(label, string.format("%d/%d tagged", count, expected))
	else
		block(label, string.format("%d tagged; expected at least %d. Run generators and the ultimate visual pass.", count, expected))
	end
	return count
end

countTagged("ChocoChaosChocolateCatalog", "ChocoChaosUltimate3D", 100, "Chocolate catalog")
countTagged("ChocoChaosItemModels", "ChocoChaosUltimate3D", 8, "Healing and supply pickups")
countTagged("ChocoChaosWeaponTools", "ChocoChaosUltimate3D", 24, "Fictional candy-fantasy props")
countTagged("ChocoChaosCharacterTemplates", "ChocoChaosUltimate3D", 2, "Player character templates")
countTagged("ChocoChaosCustomerTemplates", "ChocoChaosUltimate3D", 1, "Customer rig")

local creatureCount = 0
for _, folderName in ipairs({"ChocoChaosZombieTemplates", "ChocoChaosBossTemplates"}) do
	local folder = ServerStorage:FindFirstChild(folderName)
	if folder then
		for _, model in ipairs(folder:GetChildren()) do
			if model:IsA("Model") and model:GetAttribute("ChocoChaosUltimate3D") == true then creatureCount += 1 end
		end
	end
end
if creatureCount >= 78 then pass("Zombie and boss rigs", string.format("%d rigs finished", creatureCount))
else block("Zombie and boss rigs", string.format("%d rigs finished; expected at least 78", creatureCount)) end

local world = Workspace:FindFirstChild("ChocoChaos_Phase1")
local town = world and world:FindFirstChild("Town")
local lobby = world and world:FindFirstChild("Lobby")

local crafting = town and town:FindFirstChild("Crafting Table")
if crafting and crafting:GetAttribute("ChocoChaosUltimate3D") == true then
	pass("Crafting table", tostring(crafting:GetAttribute("ChocoChaosUltimateDetailCount")) .. " detail parts")
else
	block("Crafting table", "Model/worktop or ultimate details are missing")
end

local shop = town and town:FindFirstChild("Chocolate Shop")
local upgrade = shop and shop:FindFirstChild("Chocolate Shop Phase1 Upgrade")
local interior = upgrade and upgrade:FindFirstChild("Interior Fixtures")
local workshopDetails = interior and interior:FindFirstChild("ChocoChaosUltimateWorkshopDetail")
if workshopDetails and countParts(workshopDetails) >= 18 then
	pass("Town mixer and creature scrapper stations", tostring(countParts(workshopDetails)) .. " detail parts")
else
	block("Town mixer and creature scrapper stations", "Expected detailed bowls, guard ribs and labelled control panels")
end

local townScrapper = town and town:FindFirstChild("ChocoChaosScrapper")
if townScrapper and townScrapper:GetAttribute("ChocoChaosUltimate3D") == true then
	pass("Town scrapper", tostring(townScrapper:GetAttribute("ChocoChaosUltimateDetailCount")) .. " detail parts")
else
	block("Town scrapper", "Generated Town Scrapper or visual details are missing")
end

local bakery = lobby and lobby:FindFirstChild("Choco Bakery Kiosk")
local bakeryMixer = bakery and bakery:FindFirstChild("ChocoChaosUltimateBakeryMachineDetail")
local bakeryOven = bakery and bakery:FindFirstChild("ChocoChaosUltimateBakeryOvenDetail")
if bakeryMixer and bakeryOven and countParts(bakeryMixer) >= 4 and countParts(bakeryOven) >= 5 then
	pass("Bakery mixer and oven", "Mixer finish and oven fittings present")
else
	block("Bakery mixer and oven", "Bakery mixer/oven detail is missing")
end

local salvageCount = countTagged("ChocoChaosSalvageTemplates", "ChocoChaosUltimate3D", 6, "Salvage templates")
local carryCount = countTagged("ChocoChaosCarryTools", "ChocoChaosUltimate3D", 2, "Carry equipment")
local defenseCount = countTagged("ChocoChaosDefenseTemplates", "ChocoChaosUltimate3D", 5, "Defense templates")

-- Confirm every new detail part is decorative only.
local detailParts, unsafeParts = 0, 0
local roots = {ServerStorage}
if world then table.insert(roots, world) end
for _, root in ipairs(roots) do
	for _, item in ipairs(root:GetDescendants()) do
		if item:IsA("Folder") and item:GetAttribute("ChocoChaosUltimateDetailOwner") == true then
			for _, part in ipairs(item:GetDescendants()) do
				if part:IsA("BasePart") then
					detailParts += 1
					if part.CanCollide or part.CanTouch or part.CanQuery then unsafeParts += 1 end
				end
			end
		end
	end
end
if unsafeParts == 0 then
	pass("Detail collision/query safety", string.format("%d new parts are non-collidable, non-touchable and non-queryable", detailParts))
else
	block("Detail collision/query safety", string.format("%d of %d detail parts have interaction flags enabled", unsafeParts, detailParts))
end

print("========== CHOCO CHAOS ULTIMATE 3D ASSET VALIDATION ==========")
print(string.format("PASS: %d  BLOCKED: %d", #passed, #blocked))
for _, item in ipairs(passed) do print("[PASS] " .. item.Name .. " — " .. item.Detail) end
for _, item in ipairs(blocked) do warn("[BLOCKED] " .. item.Name .. " — " .. item.Detail) end
if #blocked == 0 then
	print("[READY] All tracked asset groups are detailed. Visual and runtime inspection is still required.")
else
	print("[NOT READY] Apply missing generators/details and rerun this read-only validator.")
end
return {Passed = passed, Blockers = blocked, DetailPartCount = detailParts, UnsafeDetailPartCount = unsafeParts}
