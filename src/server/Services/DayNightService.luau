local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local Data = require(script.Parent.PlayerDataService)

local Service = {}
local running, token, matchState = false, 0, nil
local changed, night, sunrise = Instance.new("BindableEvent"), Instance.new("BindableEvent"), Instance.new("BindableEvent")
Service.PhaseChanged, Service.NightStarted, Service.Sunrise = changed.Event, night.Event, sunrise.Event

local function publish(phase, day)
	local blood = phase == "Night" and day % Config.Survival.BloodMoonEveryDays == 0
	local boss = phase == "Night" and day % Config.Survival.BossEveryDays == 0
	matchState.SetPhase(phase, day, blood, boss)
	Lighting:SetAttribute("ChocoDay", day)
	Lighting:SetAttribute("ChocoPhase", phase)
	Lighting:SetAttribute("IsBloodMoon", blood)
	Lighting:SetAttribute("IsBossNight", boss)
	changed:Fire(phase, day, blood, boss)
	if phase == "Night" then night:Fire(day, blood, boss) else sunrise:Fire(day) end
end

local function loop(myToken)
	local day = 1
	while running and token == myToken and day <= Config.Survival.MaximumDay do
		publish("Day", day)
		task.wait(Config.Survival.DaySeconds)
		if not running or token ~= myToken then break end
		publish("Night", day)
		task.wait(Config.Survival.NightSeconds)
		if not running or token ~= myToken then break end
		for _, player in ipairs(matchState.GetParticipants()) do
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				matchState.RecordDaySurvived(player, day)
					task.spawn(Data.RecordDaysSurvived, player, day)
			end
		end
		day += 1
	end
	if running and token == myToken and day > Config.Survival.MaximumDay then running = false; matchState.End("Day333Victory") end
end
function Service.Start()
	if running then return false end
	running = true
	token += 1
	task.spawn(loop, token)
	return true
end
function Service.Stop() running = false; token += 1 end
function Service.Init(matchService)
	matchState = matchService
	matchState.MatchStarted:Connect(Service.Start)
	matchState.MatchEnded:Connect(Service.Stop)
end
return Service