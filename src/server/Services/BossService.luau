local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.BossConfig)
local GameConfig = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local ZombieService = require(script.Parent.ZombieService)

local Service = {}
local spawnedDays = {}

local function spawnForNight(day, _, isBossNight)
	if Config.BalanceApproved ~= true then return end
	local bossId
	if day == GameConfig.Survival.MaximumDay then
		bossId = Config.FinalBossId
	elseif isBossNight then
		bossId = Config.BossesByDay[day]
	else
		return
	end
	if type(bossId) ~= "string" then
		warn("[ChocoChaos] Boss night has no configured boss for Day " .. tostring(day))
		return
	end
	local entry = Config.Bosses[bossId]
	if type(entry) ~= "table" or type(entry.Template) ~= "string" then
		warn("[ChocoChaos] Boss config is missing or invalid:", bossId)
		return
	end
	if spawnedDays[day] then return end
	local folder = ServerStorage:FindFirstChild("ChocoChaosBossTemplates")
	local template = folder and folder:FindFirstChild(entry.Template)
	if not template or not template:IsA("Model") then
		warn("[ChocoChaos] Missing boss rig template:", entry.Template)
		return
	end
	local town = workspace:FindFirstChild("ChocoChaos_Phase1") and workspace.ChocoChaos_Phase1:FindFirstChild("Town")
	local gate = town and town:FindFirstChild("Open Gate Arch")
	local position = gate and Vector3.new(gate.Position.X, 3, gate.Position.Z) or Vector3.new(0, 3, 399)
	local boss = ZombieService.SpawnBoss(entry.Template, position + Vector3.new(0, 0, 8))
	if boss then
		boss:SetAttribute("BossId", bossId)
		boss:SetAttribute("IsBoss", true)
		spawnedDays[day] = true
	end
end

function Service.Init(dayNight)
	dayNight.PhaseChanged:Connect(function(phase, day)
		if phase == "Day" and day == 1 then
			table.clear(spawnedDays)
		end
	end)
	dayNight.NightStarted:Connect(spawnForNight)
end
return Service