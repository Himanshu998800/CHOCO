-- CHOCO CHAOS — read-only Studio setup validator.
-- Run in Roblox Studio Edit mode after syncing the repository and running the asset generators.
-- This script does not modify the place, publish assets, or start a Play session.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local passCount, warningCount, blockCount = 0, 0, 0
local function report(level, label, detail)
	if level == "PASS" then passCount += 1
	elseif level == "WARN" then warningCount += 1
	else blockCount += 1 end
	print(string.format("[%s] %s%s", level, label, detail and (": " .. detail) or ""))
end

local function requireConfig(name)
	local shared = ReplicatedStorage:FindFirstChild("ChocoChaosShared")
	local folder = shared and shared:FindFirstChild("Config")
	local module = folder and folder:FindFirstChild(name)
	if not module then report("BLOCK", "Missing config module", name); return nil end
	local ok, result = pcall(require, module)
	if not ok then report("BLOCK", "Config failed to load", name .. " — " .. tostring(result)); return nil end
	return result
end

local function hasEntries(value)
	return type(value) == "table" and next(value) ~= nil
end

local gameConfig = requireConfig("GameConfig")
local waveConfig = requireConfig("ZombieWaveConfig")
local bossConfig = requireConfig("BossConfig")
local weaponRoster = requireConfig("WeaponRosterConfig")
local shopCatalog = requireConfig("ShopCatalog")
local defenseConfig = requireConfig("DefenseConfig")
local lootConfig = requireConfig("LootConfig")
local customerConfig = requireConfig("CustomerConfig")
local consumableConfig = requireConfig("ConsumableConfig")
local presentationConfig = requireConfig("PresentationConfig")

local root = workspace:FindFirstChild("ChocoChaos_Phase1")
local town = root and root:FindFirstChild("Town")
local lobby = root and root:FindFirstChild("Lobby")
report(root and town and lobby and "PASS" or "BLOCK", "Phase 1 world structure", root and town and lobby and "Town and Lobby found" or "ChocoChaos_Phase1/Town/Lobby is incomplete")

if gameConfig then
	local matchmaking = gameConfig.Matchmaking or {}
	report(tonumber(matchmaking.MatchPlaceId) and matchmaking.MatchPlaceId > 0 and "PASS" or "BLOCK",
		"MatchPlaceId", tostring(matchmaking.MatchPlaceId or "missing"))
	report(tonumber(matchmaking.LobbyPlaceId) and matchmaking.LobbyPlaceId > 0 and "PASS" or "BLOCK",
		"LobbyPlaceId", tostring(matchmaking.LobbyPlaceId or "missing"))
end

if waveConfig then
	report(hasEntries(waveConfig.Waves) and "PASS" or "BLOCK", "Zombie wave schedule",
		hasEntries(waveConfig.Waves) and "Wave entries configured" or "ZombieWaveConfig.Waves is empty; no night waves can spawn")
end
if bossConfig then
	local ready = hasEntries(bossConfig.Bosses) and hasEntries(bossConfig.BossesByDay) and type(bossConfig.FinalBossId) == "string"
	report(ready and "PASS" or "BLOCK", "Boss schedule",
		ready and "Boss roster, day schedule, and final boss configured" or "BossConfig is incomplete; no scheduled boss encounters can spawn")
end

local weaponTools = ServerStorage:FindFirstChild("ChocoChaosWeaponTools")
if weaponRoster and shopCatalog then
	local missing = {}
	for _, entry in ipairs(weaponRoster.Weapons or {}) do
		local item = shopCatalog.Weapons and shopCatalog.Weapons[entry.Id]
		local tool = weaponTools and weaponTools:FindFirstChild(entry.Id)
		if not item or item.ToolTemplate ~= entry.Id then table.insert(missing, entry.Id .. " shop entry") end
		if not tool or not tool:IsA("Tool") then table.insert(missing, entry.Id .. " Tool asset") end
		if type(entry.Damage) ~= "number" or type(entry.Range) ~= "number" or type(entry.FireRate) ~= "number" then
			table.insert(missing, entry.Id .. " combat stats")
		end
	end
	report(#missing == 0 and "PASS" or "BLOCK", "Weapon roster/assets",
		#missing == 0 and (tostring(#(weaponRoster.Weapons or {})) .. " weapon entries checked") or table.concat(missing, ", "))
end

local defenseTemplates = ServerStorage:FindFirstChild("ChocoChaosDefenseTemplates")
if defenseConfig then
	local missing = {}
	for id, recipe in pairs(defenseConfig.Recipes or {}) do
		if type(recipe.Template) ~= "string" or not defenseTemplates or not defenseTemplates:FindFirstChild(recipe.Template) then
			table.insert(missing, tostring(id) .. " template")
		end
	end
	report(hasEntries(defenseConfig.Recipes) and #missing == 0 and "PASS" or "BLOCK", "Defense recipes/templates",
		not hasEntries(defenseConfig.Recipes) and "DefenseConfig.Recipes is empty" or (#missing > 0 and table.concat(missing, ", ") or "All configured recipe templates found"))
end

local chocolateCatalog = ServerStorage:FindFirstChild("ChocoChaosChocolateCatalog")
report(chocolateCatalog and #chocolateCatalog:GetChildren() > 0 and "PASS" or "BLOCK",
	"Chocolate catalog assets", chocolateCatalog and tostring(#chocolateCatalog:GetChildren()) .. " entries" or "ChocoChaosChocolateCatalog missing")

if consumableConfig then
	report(hasEntries(consumableConfig.Items) and "PASS" or "BLOCK", "Consumable definitions",
		hasEntries(consumableConfig.Items) and "Consumables configured" or "ConsumableConfig.Items is empty")
end
if lootConfig then
	local homeReady = hasEntries(lootConfig.DefaultHome and lootConfig.DefaultHome.Entries)
	local chestReady = hasEntries(lootConfig.DefaultChest and lootConfig.DefaultChest.Entries)
	local ammoReady = hasEntries(lootConfig.DefaultAmmoCrate and lootConfig.DefaultAmmoCrate.Entries)
	report(homeReady and chestReady and ammoReady and "PASS" or "BLOCK", "Default loot tables",
		"Home=" .. tostring(homeReady) .. ", Chest=" .. tostring(chestReady) .. ", AmmoCrate=" .. tostring(ammoReady))
end

if customerConfig then
	local folder = ServerStorage:FindFirstChild("ChocoChaosCustomerTemplates")
	local template = folder and folder:FindFirstChild(customerConfig.TemplateName)
	local ready = template and template:IsA("Model") and tonumber(customerConfig.SpawnIntervalSeconds) and tonumber(customerConfig.MaxActiveCustomers)
	report(ready and "PASS" or "BLOCK", "Customer NPC template/pacing",
		ready and "Customer template and spawn pacing configured" or "Run GenerateCustomerRigTemplates and verify CustomerConfig")
end

if town then
	local required = {
		{"NPC Homes", town:FindFirstChild("NPC Homes - loot locations")},
		{"Rare Chests", town:FindFirstChild("Rare Chests")},
		{"Ammo Supply Crates", town:FindFirstChild("Ammo Supply Crates")},
		{"Defense Placement Zones", town:FindFirstChild("DefensePlacementZones")},
		{"Crafting Table", town:FindFirstChild("Crafting Table", true)},
		{"Chocolate Shop", town:FindFirstChild("Chocolate Shop", true)},
		{"Healing Shop", town:FindFirstChild("Healing Shop", true)},
		{"Gun and Weapons Shop", town:FindFirstChild("Gun and Weapons Shop", true)},
	}
	for _, entry in ipairs(required) do
		report(entry[2] and "PASS" or "BLOCK", "Town asset: " .. entry[1])
	end
	local upgrade = town:FindFirstChild("Chocolate Shop", true)
	local fixtures = upgrade and upgrade:FindFirstChild("Chocolate Shop Phase1 Upgrade")
	local interior = fixtures and fixtures:FindFirstChild("Interior Fixtures")
	local spawn = interior and interior:FindFirstChild("Customer Spawn Point")
	local checkout = interior and interior:FindFirstChild("Customer Checkout Point")
	report(spawn and checkout and "PASS" or "BLOCK", "Customer path points", spawn and checkout and "Spawn and checkout found" or "Shop customer points missing")
end

if presentationConfig then
	local blankAnimations = 0
	for _, profile in pairs(presentationConfig.Profiles or {}) do
		for _, id in pairs(profile) do if id == "" then blankAnimations += 1 end end
	end
	for _, id in pairs(presentationConfig.Customer or {}) do if id == "" then blankAnimations += 1 end end
	for _, id in pairs(presentationConfig.WeaponDefault or {}) do if id == "" then blankAnimations += 1 end end
	local blankSounds = 0
	for _, id in pairs(presentationConfig.Sounds or {}) do if id == "" then blankSounds += 1 end end
	report(blankAnimations == 0 and "PASS" or "WARN", "Published animation assets", blankAnimations == 0 and "All configured" or tostring(blankAnimations) .. " animation slots still blank; procedural fallbacks cover some actions")
	report(blankSounds == 0 and "PASS" or "WARN", "Published sound assets", blankSounds == 0 and "All configured" or tostring(blankSounds) .. " sound slots still blank")
end

print(string.format("[CHOCO VALIDATION] PASS=%d WARN=%d BLOCK=%d", passCount, warningCount, blockCount))
print("[CHOCO VALIDATION] This is a source/map inspection only. Run Play-mode tests after all BLOCK items are resolved.")
return {Pass = passCount, Warnings = warningCount, Blockers = blockCount}
