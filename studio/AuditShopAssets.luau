-- CHOCO CHAOS — match shop asset audit (read-only).
-- Run in Roblox Studio Edit mode after syncing the Rojo source tree.
-- Verifies that every configured shop listing can resolve to its catalog stats,
-- consumable definition, and/or ServerStorage tool template.
-- This script never changes prices, assets, templates, or the saved place.

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local config = ReplicatedStorage:WaitForChild("ChocoChaosShared"):WaitForChild("Config")

local ShopCatalog = require(config:WaitForChild("ShopCatalog"))
local ConsumableConfig = require(config:WaitForChild("ConsumableConfig"))
local WeaponRoster = require(config:WaitForChild("WeaponRosterConfig"))

local report = {
	HealingReady = 0,
	HealingTotal = 0,
	WeaponsReady = 0,
	WeaponsTotal = 0,
	Issues = {},
	Warnings = {},
}

local function issue(message)
	table.insert(report.Issues, message)
end

local function warning(message)
	table.insert(report.Warnings, message)
end

local function validPrice(value)
	return type(value) == "number" and value > 0 and value == math.floor(value)
end

local weaponStats = {}
for _, entry in ipairs(WeaponRoster.Weapons or {}) do
	if type(entry.Id) == "string" then
		if weaponStats[entry.Id] then
			issue("Duplicate weapon roster ID: " .. entry.Id)
		else
			weaponStats[entry.Id] = entry
		end
	end
end

for itemId, item in pairs(ShopCatalog.HealingItems or {}) do
	report.HealingTotal += 1
	local valid = true
	if type(item) ~= "table" then
		issue("Healing shop entry is not a table: " .. tostring(itemId))
		valid = false
	else
		if not validPrice(item.Price) then
			issue("Healing shop entry has invalid integer price: " .. tostring(itemId))
			valid = false
		end
		if type(item.ConsumableId) ~= "string" or not ConsumableConfig.Items[item.ConsumableId] then
			issue("Healing shop entry references missing consumable config: " .. tostring(itemId))
			valid = false
		end
	end
	if valid then report.HealingReady += 1 end
end

local toolFolder = ServerStorage:FindFirstChild("ChocoChaosWeaponTools")
if not toolFolder then
	warning("ServerStorage.ChocoChaosWeaponTools is missing; no weapon purchase can resolve its tool template.")
end

for itemId, item in pairs(ShopCatalog.Weapons or {}) do
	report.WeaponsTotal += 1
	local valid = true
	if type(item) ~= "table" then
		issue("Weapon shop entry is not a table: " .. tostring(itemId))
		valid = false
	else
		if not validPrice(item.Price) then
			issue("Weapon shop entry has invalid integer price: " .. tostring(itemId))
			valid = false
		end
		if type(item.ToolTemplate) ~= "string" or item.ToolTemplate == "" then
			issue("Weapon shop entry has no ToolTemplate: " .. tostring(itemId))
			valid = false
		elseif toolFolder then
			local tool = toolFolder:FindFirstChild(item.ToolTemplate)
			if not tool or not tool:IsA("Tool") then
				issue("Missing Tool template for shop item " .. tostring(itemId) .. ": " .. item.ToolTemplate)
				valid = false
			end
		end
		local stats = weaponStats[itemId]
		if not stats then
			issue("Weapon shop entry has no matching WeaponRosterConfig entry: " .. tostring(itemId))
			valid = false
		else
			if type(stats.Damage) ~= "number" or stats.Damage <= 0
				or type(stats.Range) ~= "number" or stats.Range <= 0
				or type(stats.FireRate) ~= "number" or stats.FireRate <= 0 then
				issue("Weapon roster stats invalid for shop item: " .. tostring(itemId))
				valid = false
			end
			if stats.Class ~= "Melee" and stats.Class ~= "Blaster" and stats.Class ~= "Energy"
				and stats.Class ~= "HeavyEnergy" and stats.Class ~= "Magic" and stats.Class ~= "Ranged" then
				warning("Weapon has an unrecognized presentation/combat class: " .. tostring(itemId))
			end
		end
	end
	if valid then report.WeaponsReady += 1 end
end

for itemId in pairs(ConsumableConfig.Items or {}) do
	local listed = false
	for _, shopItem in pairs(ShopCatalog.HealingItems or {}) do
		if shopItem.ConsumableId == itemId then listed = true break end
	end
	if not listed then
		warning("Consumable is configured but not sold in the healing shop: " .. tostring(itemId))
	end
end

for itemId in pairs(ShopCatalog.HealingItems or {}) do
	local shopItem = ShopCatalog.HealingItems[itemId]
	if shopItem and shopItem.ConsumableId and not ConsumableConfig.Items[shopItem.ConsumableId] then
		issue("Shop consumable cannot be granted by ConsumableService: " .. tostring(itemId))
	end
end

print("========== CHOCO CHAOS SHOP ASSET AUDIT ==========")
print(string.format("Healing listings valid: %d / %d", report.HealingReady, report.HealingTotal))
print(string.format("Weapon listings valid: %d / %d", report.WeaponsReady, report.WeaponsTotal))
print(string.format("Issues: %d | Warnings: %d", #report.Issues, #report.Warnings))
for _, message in ipairs(report.Issues) do warn("[SHOP AUDIT][ISSUE] " .. message) end
for _, message in ipairs(report.Warnings) do warn("[SHOP AUDIT][WARNING] " .. message) end
print("========== END SHOP ASSET AUDIT ==========")

return report
