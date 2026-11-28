local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer

-- This client script is shared by both Places; boss rigs exist only in Match.
local world = workspace:FindFirstChild("ChocoChaos_Phase1")
local town = world and world:FindFirstChild("Town")
local zombies = town and town:FindFirstChild("Active Zombies")
if not zombies then return end

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosBossHealth"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "BossPanel"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 28)
panel.Size = UDim2.new(0.58, 0, 0, 74)
local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(250, 74)
sizeConstraint.MaxSize = Vector2.new(620, 74)
sizeConstraint.Parent = panel
panel.BackgroundColor3 = Color3.fromRGB(38, 25, 30)
panel.BackgroundTransparency = 0.08
panel.Visible = false
panel.Parent = gui
local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 12)
panelCorner.Parent = panel
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(214, 157, 91)
stroke.Thickness = 2
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(14, 5)
title.Size = UDim2.new(1, -28, 0, 24)
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(255, 224, 184)
title.TextScaled = true
title.Text = "BOSS"
title.Parent = panel

local track = Instance.new("Frame")
track.Position = UDim2.new(0, 14, 0, 37)
track.Size = UDim2.new(1, -28, 0, 22)
track.BackgroundColor3 = Color3.fromRGB(76, 55, 57)
track.BorderSizePixel = 0
track.Parent = panel
local trackCorner = Instance.new("UICorner")
trackCorner.CornerRadius = UDim.new(0, 7)
trackCorner.Parent = track

local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(1, 1)
fill.BackgroundColor3 = Color3.fromRGB(194, 57, 66)
fill.BorderSizePixel = 0
fill.Parent = track
local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 7)
fillCorner.Parent = fill

local valueText = Instance.new("TextLabel")
valueText.BackgroundTransparency = 1
valueText.Size = UDim2.fromScale(1, 1)
valueText.Font = Enum.Font.GothamBold
valueText.TextColor3 = Color3.new(1, 1, 1)
valueText.TextScaled = true
valueText.ZIndex = 2
valueText.Parent = track

local currentBoss
local connections = {}

local function disconnectAll()
	for _, connection in ipairs(connections) do connection:Disconnect() end
	table.clear(connections)
end

local function setHealth(humanoid)
	if not humanoid or humanoid.MaxHealth <= 0 then return end
	local ratio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
	TweenService:Create(fill, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(ratio, 1),
	}):Play()
	valueText.Text = string.format("%d / %d", math.ceil(humanoid.Health), math.ceil(humanoid.MaxHealth))
	if humanoid.Health <= 0 then
		title.Text = "BOSS DEFEATED"
		task.delay(2.2, function()
			if currentBoss and currentBoss:FindFirstChildOfClass("Humanoid") == humanoid then
				panel.Visible = false
				currentBoss = nil
			end
		end)
	end
end

local function attachBoss(model)
	if not model:IsA("Model") then return end
	task.spawn(function()
		local deadline = os.clock() + 3
		while model.Parent and model:GetAttribute("IsBoss") ~= true and os.clock() < deadline do
			task.wait(0.08)
		end
		if not model.Parent or model:GetAttribute("IsBoss") ~= true then return end
		local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 3)
		if not humanoid then return end
		disconnectAll()
		currentBoss = model
		local bossId = tostring(model:GetAttribute("BossId") or model.Name)
		title.Text = string.upper(string.gsub(bossId, "([a-z])([A-Z])", "%1 %2"))
		fill.Size = UDim2.fromScale(1, 1)
		panel.Visible = true
		setHealth(humanoid)
		table.insert(connections, humanoid.HealthChanged:Connect(function() setHealth(humanoid) end))
		table.insert(connections, humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(function() setHealth(humanoid) end))
		table.insert(connections, model.Destroying:Connect(function()
			if currentBoss == model then
				disconnectAll()
				panel.Visible = false
				currentBoss = nil
			end
		end))
	end)
end

for _, child in ipairs(zombies:GetChildren()) do attachBoss(child) end
zombies.ChildAdded:Connect(attachBoss)
