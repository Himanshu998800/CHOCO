-- Town citizens: roam during the day and shelter/disappear at night.
-- Uses the existing resident display rigs inside NPC Homes; does not clone or replace them.
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local townRoot

local Service = {}
local residents = {}
local phaseToken = 0
local running = false

local function isResident(model)
	return model:IsA("Model") and (model.Name == "NPC Resident Display" or string.sub(model.Name, 1, 16) == "Resident Display")
end

local function getResidentModels()
	local homes = townRoot:FindFirstChild("NPC Homes - loot locations")
	local found = {}
	if not homes then return found end
	for _, descendant in ipairs(homes:GetDescendants()) do
		if isResident(descendant) then table.insert(found, descendant) end
	end
	return found
end

local function capture(model)
	local parts = {}
	for _, item in ipairs(model:GetDescendants()) do
		if item:IsA("BasePart") then
			parts[item] = {Transparency = item.Transparency, CanCollide = item.CanCollide}
		end
	end
	return {
		Model = model,
		HomePivot = model:GetPivot(),
		Parts = parts,
		Busy = false,
	}
end

local function setVisible(state, visible)
	for part, values in pairs(state.Parts) do
		if part.Parent then
			part.Transparency = visible and values.Transparency or 1
			part.CanCollide = visible and values.CanCollide or false
		end
	end
	for _, item in ipairs(state.Model:GetDescendants()) do
		if item:IsA("Decal") or item:IsA("Texture") then
			if item:GetAttribute("ChocoOriginalTransparency") == nil then
				item:SetAttribute("ChocoOriginalTransparency", item.Transparency)
			end
			item.Transparency = visible and item:GetAttribute("ChocoOriginalTransparency") or 1
		end
	end
end

local function movePivot(state, destination, duration, token)
	if not state.Model.Parent or token ~= phaseToken then return false end
	local pivotValue = Instance.new("CFrameValue")
	pivotValue.Value = state.Model:GetPivot()
	local connection = pivotValue:GetPropertyChangedSignal("Value"):Connect(function()
		if state.Model.Parent and token == phaseToken then state.Model:PivotTo(pivotValue.Value) end
	end)
	local tween = TweenService:Create(pivotValue, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Value = destination})
	local completed = false
	local completedConnection = tween.Completed:Connect(function() completed = true end)
	tween:Play()
	while not completed and state.Model.Parent and token == phaseToken do task.wait(0.05) end
	if token ~= phaseToken then tween:Cancel() end
	connection:Disconnect()
	completedConnection:Disconnect()
	pivotValue:Destroy()
	return completed and state.Model.Parent ~= nil and token == phaseToken
end

local function hideAtNight(state, token)
	if not state.Model.Parent or token ~= phaseToken then return end
	state.Busy = true
	state.Model:SetAttribute("ChocoCitizenWalking", false)
	movePivot(state, state.HomePivot, 2.5, token)
	if token == phaseToken and state.Model.Parent then
		setVisible(state, false)
		state.Model:SetAttribute("CitizenSheltered", true)
	end
	state.Busy = false
end

local function roamDuringDay(state, token)
	if state.Busy or not state.Model.Parent then return end
	state.Busy = true
	setVisible(state, true)
	state.Model:SetAttribute("CitizenSheltered", false)
	local home = state.HomePivot
	local homePosition = home.Position
	while running and token == phaseToken and state.Model.Parent do
		local angle = math.random() * math.pi * 2
		local radius = math.random(5, 13)
		local offset = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
		local targetPosition = homePosition + offset
		local target = CFrame.new(targetPosition) * (home - home.Position)
		state.Model:SetAttribute("ChocoCitizenWalking", true)
		local moved = movePivot(state, target, math.random(4, 7), token)
		state.Model:SetAttribute("ChocoCitizenWalking", false)
		if not moved then break end
		task.wait(math.random(2, 5))
	end
	state.Busy = false
end

local function refreshResidents()
	for _, model in ipairs(getResidentModels()) do
		if not residents[model] then residents[model] = capture(model) end
	end
	for model, state in pairs(residents) do
		if not model.Parent then residents[model] = nil end
	end
end

local function onPhase(phase)
	phaseToken += 1
	local token = phaseToken
	refreshResidents()
	if phase == "Night" then
		for _, state in pairs(residents) do task.spawn(hideAtNight, state, token) end
	elseif phase == "Day" then
		for _, state in pairs(residents) do
			task.spawn(function()
				task.wait(0.12)
				if token == phaseToken then roamDuringDay(state, token) end
			end)
		end
	end
end

function Service.Init(dayNight)
	if running then return end
	local worldRoot = workspace:FindFirstChild("ChocoChaos_Phase1")
	townRoot = worldRoot and worldRoot:FindFirstChild("Town")
	if not townRoot then
		warn("[ChocoChaos] CitizenService: Town folder unavailable; citizen presentation is disabled in this Place.")
		return
	end
	running = true
	refreshResidents()
	dayNight.PhaseChanged:Connect(onPhase)
	-- Match start may occur after the service has initialized; the next Day phase
	-- event starts citizen movement. A safe initial day presentation is applied now.
	local initialPhase = Lighting:GetAttribute("ChocoPhase")
	if initialPhase ~= "Day" and initialPhase ~= "Night" then initialPhase = "Day" end
	onPhase(initialPhase)
	local homes = townRoot:FindFirstChild("NPC Homes - loot locations")
	if homes then
		homes.DescendantAdded:Connect(function(item)
			if isResident(item) then
				task.defer(function()
					if item.Parent and not residents[item] then
						residents[item] = capture(item)
						if Lighting:GetAttribute("ChocoPhase") == "Night" then
							-- New residents must use the current phase token just like
							-- residents discovered during the phase refresh. Without it,
							-- hideAtNight rejects the call and leaves the model visible.
							hideAtNight(residents[item], phaseToken)
						else
							task.spawn(roamDuringDay, residents[item], phaseToken)
						end
					end
				end)
			end
		end)
	end
end

return Service
