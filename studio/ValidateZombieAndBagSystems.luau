-- CHOCO CHAOS — read-only zombie animation, spawning and carry-equipment validator.
-- Run in Roblox Studio Edit mode AFTER syncing source and running the creature/carry generators.
-- It does not create assets, assign combat balance, set wave schedules or start a Play session.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local passed, blocked, warnings = {}, {}, {}
local function pass(label, detail) table.insert(passed, {Label = label, Detail = detail}) end
local function block(label, detail) table.insert(blocked, {Label = label, Detail = detail}) end
local function warn(label, detail) table.insert(warnings, {Label = label, Detail = detail}) end
local function countChildren(parent)
	local count = 0
	if parent then for _, child in ipairs(parent:GetChildren()) do count += 1 end end
	return count
end
local function requiredCombatAttributes(model)
	local missing = {}
	for _, name in ipairs({"MaxHealth", "MoveSpeed", "AttackDamage", "AttackRange", "AttackCooldown"}) do
		local value = tonumber(model:GetAttribute(name))
		if not value or value <= 0 then table.insert(missing, name) end
	end
	return missing
end
local function requireConfig(name)
	local shared = ReplicatedStorage:FindFirstChild("ChocoChaosShared")
	local configs = shared and shared:FindFirstChild("Config")
	local module = configs and configs:FindFirstChild(name)
	if not module or not module:IsA("ModuleScript") then
		block("Config " .. name, "Missing from ReplicatedStorage.ChocoChaosShared.Config")
		return nil
	end
	local ok, value = pcall(require, module)
	if not ok or type(value) ~= "table" then
		block("Config " .. name, "Module failed to load")
		return nil
	end
	return value
end

local carryConfig = requireConfig("CarryConfig")
local waveConfig = requireConfig("ZombieWaveConfig")
local presentationConfig = requireConfig("PresentationConfig")
local zombieTemplates = ServerStorage:FindFirstChild("ChocoChaosZombieTemplates")
local bossTemplates = ServerStorage:FindFirstChild("ChocoChaosBossTemplates")
local carryTools = ServerStorage:FindFirstChild("ChocoChaosCarryTools")

local carryAssetsReady = true
for _, name in ipairs({"Starter Sack", "Vacuum Bag"}) do
	local tool = carryTools and carryTools:FindFirstChild(name)
	local handle = tool and tool:FindFirstChild("Handle")
	local equipment = tool and tool:GetAttribute("EquipmentType")
	if tool and tool:IsA("Tool") and handle and handle:IsA("BasePart")
		and equipment == (name == "Starter Sack" and "Sack" or "VacuumBag") then
		pass(name .. " model", "Tool, Handle and EquipmentType verified")
	else
		carryAssetsReady = false
		block(name .. " model", "Run studio/GenerateCarryAndSalvageModels.luau and inspect its Tool/Handle")
	end
end

if carryConfig then
	if carryConfig.SlotCount == 6 and carryConfig.StackLimit == 12
		and carryConfig.SackSlotCount == 6 and carryConfig.SackStackLimit == 12
		and carryConfig.VacuumBagCapacity == 15 then
		pass("Carry equipment limits", "6 hand slots, 12 per hand stack, separate 6-slot sack and 15 captured creatures")
	else
		block("Carry equipment limits", "CarryConfig does not match the agreed inventory/sack/vacuum limits")
	end
end

local zombieCount, captureEligible, missingCombat, missingProfiles = 0, 0, 0, 0
local invalidCaptureFlags = 0
if zombieTemplates then
	for _, model in ipairs(zombieTemplates:GetChildren()) do
		if model:IsA("Model") then
			zombieCount += 1
			if not model:FindFirstChildOfClass("Humanoid")
				or not (model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")) then
				block("Zombie rig " .. model.Name, "Missing Humanoid or root part")
			end
			if #requiredCombatAttributes(model) > 0 then missingCombat += 1 end
			if type(model:GetAttribute("ChocoAnimationProfile")) ~= "string" then missingProfiles += 1 end
			if model:GetAttribute("VacuumCaptureAllowed") == true then
				captureEligible += 1
				if type(model:GetAttribute("CaptureTemplateName")) ~= "string" then invalidCaptureFlags += 1 end
			end
		end
	end
end
if zombieCount > 0 then pass("Zombie templates", tostring(zombieCount) .. " ordinary templates found")
else block("Zombie templates", "Run studio/GenerateCreatureRigTemplates.luau") end
if missingProfiles == 0 and zombieCount > 0 then
	pass("Zombie presentation profiles", "Every ordinary template has a locomotion/action profile")
else
	block("Zombie presentation profiles", string.format("%d of %d templates lack ChocoAnimationProfile; run ConfigureCreaturePresentationProfiles.luau", missingProfiles, zombieCount))
end
if captureEligible > 0 and invalidCaptureFlags == 0 then
	pass("Vacuum capture eligibility", string.format("%d ordinary templates marked eligible", captureEligible))
else
	block("Vacuum capture eligibility", string.format("%d eligible templates; %d missing capture template IDs. Run ConfigureCreaturePresentationProfiles.luau", captureEligible, invalidCaptureFlags))
end
if missingCombat == 0 and zombieCount > 0 then
	pass("Zombie combat template attributes", "MaxHealth, MoveSpeed, AttackDamage, AttackRange and AttackCooldown are present")
else
	block("Zombie combat template attributes", string.format("%d of %d templates are missing approved combat values", missingCombat, zombieCount))
end

local bossCount, bossCaptureFlags, missingBossCombat = 0, 0, 0
if bossTemplates then
	for _, model in ipairs(bossTemplates:GetChildren()) do
		if model:IsA("Model") then
			bossCount += 1
			if model:GetAttribute("VacuumCaptureAllowed") == true then bossCaptureFlags += 1 end
			if #requiredCombatAttributes(model) > 0 then missingBossCombat += 1 end
		end
	end
end
if bossCount > 0 then pass("Boss templates", tostring(bossCount) .. " found")
else warn("Boss templates", "No boss templates generated yet") end
if bossCaptureFlags == 0 then pass("Boss capture immunity", "No boss template is vacuum-capturable")
else block("Boss capture immunity", tostring(bossCaptureFlags) .. " boss templates are marked eligible; rerun profile configuration") end
if bossCount > 0 and missingBossCombat == 0 then
	pass("Boss combat attributes", "All boss templates have required combat values")
elseif bossCount > 0 then
	block("Boss combat attributes", string.format("%d boss templates are missing approved combat values", missingBossCombat))
end

local waveEntries = 0
if waveConfig and type(waveConfig.Waves) == "table" then
	for _, difficulties in pairs(waveConfig.Waves) do
		if type(difficulties) == "table" then
			for _, entries in pairs(difficulties) do
				if type(entries) == "table" then
					for _, entry in ipairs(entries) do
						if type(entry) == "table" and type(entry.Template) == "string"
							and type(entry.Count) == "number" and entry.Count > 0 and entry.Count == math.floor(entry.Count) then
							waveEntries += 1
							local template = zombieTemplates and zombieTemplates:FindFirstChild(entry.Template)
							if not template then block("Wave template " .. entry.Template, "Template not found in ChocoChaosZombieTemplates") end
						end
					end
				end
			end
		end
	end
end
if waveEntries > 0 then
	pass("Night wave schedule", tostring(waveEntries) .. " configured template/count entries")
else
	block("Night wave schedule", "ZombieWaveConfig.Waves is empty. Approved day/difficulty waves are still required for live spawning.")
end

local blankAnimationIds = 0
if presentationConfig then
	for _, profile in pairs(presentationConfig.Profiles or {}) do
		for _, id in pairs(profile) do if type(id) ~= "string" or id == "" then blankAnimationIds += 1 end end
	end
	if blankAnimationIds == 0 then pass("Published animation clips", "Animation IDs configured")
	else warn("Published animation clips", tostring(blankAnimationIds) .. " IDs blank; procedural idle/movement/attack/hit/spawn/death fallback is used") end
end

local services = ServerScriptService:FindFirstChild("ChocoChaosServer")
local serviceFolder = services and services:FindFirstChild("Services")
for _, name in ipairs({"ZombieService", "CarryInventoryService", "VacuumBagService"}) do
	if serviceFolder and serviceFolder:FindFirstChild(name) then pass("Server service " .. name, "Source-mapped module found")
	else block("Server service " .. name, "Sync the latest src/server/Services folder") end
end
local clientFolder = StarterPlayer:FindFirstChild("StarterPlayerScripts")
clientFolder = clientFolder and clientFolder:FindFirstChild("ChocoChaosClient")
for _, name in ipairs({"ChocoChaosPresentation", "ChocoChaosCarryEquipment"}) do
	local found
	if clientFolder then
		for _, child in ipairs(clientFolder:GetChildren()) do
			if child.Name == name or child.Name:find(name, 1, true) then found = child break end
		end
	end
	if found then pass("Client module " .. name, "Source-mapped LocalScript found")
	else block("Client module " .. name, "Sync the latest src/client folder") end
end

print("========== CHOCO CHAOS ZOMBIE / CARRY VALIDATION ==========")
print(string.format("PASS: %d  WARN: %d  BLOCKED: %d", #passed, #warnings, #blocked))
for _, entry in ipairs(passed) do print("[PASS] " .. entry.Label .. " — " .. entry.Detail) end
for _, entry in ipairs(warnings) do warn("[WARN] " .. entry.Label .. " — " .. entry.Detail) end
for _, entry in ipairs(blocked) do warn("[BLOCKED] " .. entry.Label .. " — " .. entry.Detail) end
if #blocked == 0 then
	print("[READY] Structural checks passed. Play-test spawn, movement, telegraphed strikes, sack transfers, capture, release and respawn cleanup in a private test session.")
else
	print("[NOT READY] Resolve blocked template/config/source requirements before live zombie waves can run.")
end
return {Passed = passed, Warnings = warnings, Blockers = blocked, ZombieCount = zombieCount, CaptureEligibleCount = captureEligible, WaveEntryCount = waveEntries, CarryAssetsReady = carryAssetsReady}
