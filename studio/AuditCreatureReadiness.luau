-- CHOCO CHAOS — creature readiness audit (read-only).
-- Run in Roblox Studio Edit mode after syncing the Rojo source tree.
-- This script does not modify templates, balance values, schedules, or the place.
-- It reports exactly which generated creature assets are ready for server spawning.

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("ChocoChaosShared")
local configFolder = shared:WaitForChild("Config")

local ZombieRoster = require(configFolder:WaitForChild("ZombieRosterConfig")).Zombies
local BossRoster = require(configFolder:WaitForChild("BossRosterConfig")).Bosses
local WaveConfig = require(configFolder:WaitForChild("ZombieWaveConfig"))
local BossConfig = require(configFolder:WaitForChild("BossConfig"))
local GameConfig = require(configFolder:WaitForChild("GameConfig"))

local REQUIRED_STATS = {
	"MaxHealth",
	"MoveSpeed",
	"AttackDamage",
	"AttackRange",
	"AttackCooldown",
}

local report = {
	ZombieReady = 0,
	ZombieTotal = #ZombieRoster,
	BossReady = 0,
	BossTotal = #BossRoster,
	Issues = {},
	Warnings = {},
}

local function issue(message)
	table.insert(report.Issues, message)
end

local function warning(message)
	table.insert(report.Warnings, message)
end

local function auditRig(folderName, entry, category)
	local folder = ServerStorage:FindFirstChild(folderName)
	if not folder then
		issue(category .. " template folder is missing: " .. folderName)
		return false
	end

	local model = folder:FindFirstChild(entry.Name)
	if not model or not model:IsA("Model") then
		issue(category .. " rig is missing: " .. entry.Name)
		return false
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	local valid = true
	if not humanoid then
		issue(category .. " rig has no Humanoid: " .. entry.Name)
		valid = false
	end
	if not root or not root:IsA("BasePart") then
		issue(category .. " rig has no HumanoidRootPart/PrimaryPart: " .. entry.Name)
		valid = false
	end

	for _, attributeName in ipairs(REQUIRED_STATS) do
		local value = tonumber(model:GetAttribute(attributeName))
		if not value or value <= 0 then
			issue(category .. " rig missing positive " .. attributeName .. ": " .. entry.Name)
			valid = false
		end
	end

	if type(model:GetAttribute("ChocoAnimationProfile")) ~= "string" then
		warning(category .. " rig has no ChocoAnimationProfile: " .. entry.Name)
	end
	if valid then
		if category == "Zombie" then report.ZombieReady += 1 else report.BossReady += 1 end
	end
	return valid
end

local zombieNames = {}
for _, entry in ipairs(ZombieRoster) do
	zombieNames[entry.Name] = true
	auditRig("ChocoChaosZombieTemplates", entry, "Zombie")
end

local bossNames = {}
for _, entry in ipairs(BossRoster) do
	bossNames[entry.Name] = true
	auditRig("ChocoChaosBossTemplates", entry, "Boss")
end

local waveCount = 0
local waves = type(WaveConfig.Waves) == "table" and WaveConfig.Waves or {}
for day, difficultyMap in pairs(waves) do
	if type(day) ~= "number" or day < 1 or day ~= math.floor(day) or type(difficultyMap) ~= "table" then
		issue("Invalid wave day entry: " .. tostring(day))
		continue
	end
	for difficulty, entries in pairs(difficultyMap) do
		if not table.find(GameConfig.Matchmaking.HostDifficulties, difficulty) then
			issue("Unsupported wave difficulty on Day " .. day .. ": " .. tostring(difficulty))
		end
		if type(entries) ~= "table" then
			issue("Wave entries must be a table: Day " .. day .. " / " .. tostring(difficulty))
			continue
		end
		for _, waveEntry in ipairs(entries) do
			if type(waveEntry) ~= "table" or type(waveEntry.Template) ~= "string"
				or type(waveEntry.Count) ~= "number" or waveEntry.Count <= 0
				or waveEntry.Count ~= math.floor(waveEntry.Count) then
				issue("Invalid wave entry: Day " .. day .. " / " .. tostring(difficulty))
			elseif not zombieNames[waveEntry.Template] then
				issue("Wave references unknown zombie template: " .. waveEntry.Template)
			else
				waveCount += 1
			end
		end
	end
end
if waveCount == 0 then
	warning("No zombie wave entries are configured. ZombieService will spawn no scheduled waves.")
end

local scheduledBossCount = 0
for day, bossId in pairs(BossConfig.BossesByDay or {}) do
	local bossEntry = (BossConfig.Bosses or {})[bossId]
	if type(bossEntry) ~= "table" or type(bossEntry.Template) ~= "string" then
		issue("Boss schedule references missing BossConfig entry: Day " .. tostring(day))
	elseif not bossNames[bossEntry.Template] then
		issue("Boss schedule references a template outside BossRosterConfig: " .. bossEntry.Template)
	else
		scheduledBossCount += 1
	end
end

local finalBossId = BossConfig.FinalBossId
if type(finalBossId) ~= "string" or type((BossConfig.Bosses or {})[finalBossId]) ~= "table" then
	warning("FinalBossId is not configured; the final survival day cannot spawn its final boss.")
end
if scheduledBossCount == 0 then
	warning("No regular boss nights are configured in BossConfig.BossesByDay.")
end

print("========== CHOCO CHAOS CREATURE READINESS ==========")
print(string.format("Zombie rigs ready: %d / %d", report.ZombieReady, report.ZombieTotal))
print(string.format("Boss rigs ready: %d / %d", report.BossReady, report.BossTotal))
print("Valid wave entries: " .. waveCount)
print("Configured boss schedule entries: " .. scheduledBossCount)
print(string.format("Issues: %d | Warnings: %d", #report.Issues, #report.Warnings))
for _, message in ipairs(report.Issues) do warn("[CREATURE AUDIT][ISSUE] " .. message) end
for _, message in ipairs(report.Warnings) do warn("[CREATURE AUDIT][WARNING] " .. message) end
print("========== END CREATURE READINESS AUDIT ==========")

return report
