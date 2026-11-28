local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.GameConfig)
local Data = require(script.Parent.PlayerDataService)

local Service = {}
local running, token, matchState = false, 0, nil
local changed, night, sunrise = Instance.new("BindableEvent"), Instance.new("BindableEvent"), Instance.new("BindableEvent")
Service.PhaseChanged, Service.NightStarted, Service.Sunrise = changed.Event, night.Event, sunrise.Event

local visualTweenInfo = TweenInfo.new(8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local function getOrCreateEffect(className, name)
	local effect = Lighting:FindFirstChild(name)
	if effect and effect.ClassName ~= className then effect:Destroy(); effect = nil end
	if not effect then effect = Instance.new(className); effect.Name = name; effect.Parent = Lighting end
	return effect
end
local atmosphere = getOrCreateEffect("Atmosphere", "ChocoChaosAtmosphere")
local colorGrade = getOrCreateEffect("ColorCorrectionEffect", "ChocoChaosColorGrade")
local function tweenProperties(instance, properties)
	TweenService:Create(instance, visualTweenInfo, properties):Play()
end
local function applyVisualPhase(phase, blood, boss)
	if phase == "Night" then
		tweenProperties(Lighting, {
			ClockTime = blood and 0.1 or 0.35,
			Brightness = blood and 1.0 or 1.35,
			Ambient = blood and Color3.fromRGB(82, 48, 58) or Color3.fromRGB(54, 63, 88),
			OutdoorAmbient = blood and Color3.fromRGB(75, 38, 48) or Color3.fromRGB(48, 58, 82),
			FogColor = blood and Color3.fromRGB(82, 35, 48) or Color3.fromRGB(34, 43, 66),
			FogEnd = 360,
		})
		tweenProperties(atmosphere, {Density = blood and 0.42 or 0.32, Haze = blood and 2.2 or 1.4, Glare = 0})
		tweenProperties(colorGrade, {
			TintColor = blood and Color3.fromRGB(255, 166, 177) or (boss and Color3.fromRGB(185, 205, 255) or Color3.fromRGB(205, 216, 255)),
			Saturation = blood and -0.12 or -0.05,
			Contrast = boss and 0.12 or 0.04,
		})
	else
		tweenProperties(Lighting, {
			ClockTime = 14.2,
			Brightness = 2.5,
			Ambient = Color3.fromRGB(130, 119, 108),
			OutdoorAmbient = Color3.fromRGB(150, 145, 132),
			FogColor = Color3.fromRGB(198, 185, 160),
			FogEnd = 900,
		})
		tweenProperties(atmosphere, {Density = 0.22, Haze = 0.7, Glare = 0.12})
		tweenProperties(colorGrade, {TintColor = Color3.fromRGB(255, 245, 224), Saturation = 0.04, Contrast = 0.02})
	end
end

local function publish(phase, day)
	local blood = phase == "Night" and day % Config.Survival.BloodMoonEveryDays == 0
	local boss = phase == "Night" and day % Config.Survival.BossEveryDays == 0
	matchState.SetPhase(phase, day, blood, boss)
	applyVisualPhase(phase, blood, boss)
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
				-- This updates the authoritative profile synchronously; only the
				-- secondary global leaderboard write is scheduled asynchronously.
				Data.RecordDaysSurvived(player, day)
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
	-- Existing players can finish teleport-data validation while Bootstrap is
	-- still wiring services. Do not miss MatchStarted if that happens early.
	local state = matchState.GetState()
	if type(state) == "table" and state.Active == true then Service.Start() end
end
return Service