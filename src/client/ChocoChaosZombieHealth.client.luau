local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

-- Zombie nameplates are Match-only; skip initialization in the Town-free Lobby.
local world = workspace:FindFirstChild("ChocoChaos_Phase1")
local town = world and world:FindFirstChild("Town")
local zombies = town and town:FindFirstChild("Active Zombies")
if not zombies then return end
local active = {}

local COLORS = {
	Walker = Color3.fromRGB(117, 204, 139),
	Runner = Color3.fromRGB(245, 177, 92),
	Heavy = Color3.fromRGB(221, 117, 102),
	Crawler = Color3.fromRGB(151, 180, 223),
	Exploder = Color3.fromRGB(239, 126, 82),
	Boss = Color3.fromRGB(215, 115, 145),
}

local function attach(model)
	if not model:IsA("Model") or active[model] then return end
	local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 4)
	if not humanoid or not model.Parent then return end
	if model:GetAttribute("IsBoss") == true or model:GetAttribute("ChocoAnimationProfile") == "Boss" then return end
	local adornee = model:FindFirstChild("Head") or model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	if not adornee or not adornee:IsA("BasePart") then return end

	local profile = model:GetAttribute("ChocoAnimationProfile") or "Walker"
	local gui = Instance.new("BillboardGui")
	gui.Name = "ChocoZombieNameplate"
	gui.Adornee = adornee
	gui.Size = UDim2.fromOffset(138, 34)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 1.25, 0)
	gui.MaxDistance = 78
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Parent = adornee

	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Size = UDim2.new(1, 0, 0, 16)
	name.Font = Enum.Font.GothamBold
	name.TextSize = 11
	name.TextColor3 = COLORS[profile] or COLORS.Walker
	name.TextStrokeTransparency = 0.45
	name.Text = tostring(model:GetAttribute("DisplayName") or model.Name)
	name.Parent = gui

	local track = Instance.new("Frame")
	track.Position = UDim2.fromOffset(12, 19)
	track.Size = UDim2.new(1, -24, 0, 8)
	track.BackgroundColor3 = Color3.fromRGB(52, 36, 38)
	track.BorderSizePixel = 0
	track.Parent = gui
	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = COLORS[profile] or COLORS.Walker
	fill.BorderSizePixel = 0
	fill.Parent = track
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	local state = {Gui = gui, Connections = {}}
	active[model] = state
	local function update()
		if humanoid.MaxHealth <= 0 then return end
		local ratio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
		TweenService:Create(fill, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(ratio, 1),
			BackgroundColor3 = ratio <= 0.25 and Color3.fromRGB(210, 88, 91) or (COLORS[profile] or COLORS.Walker),
		}):Play()
		name.Text = string.format("%s  %d%%", tostring(model:GetAttribute("DisplayName") or model.Name), math.floor(ratio * 100 + 0.5))
	end
	table.insert(state.Connections, humanoid.HealthChanged:Connect(update))
	table.insert(state.Connections, humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(update))
	table.insert(state.Connections, model.Destroying:Connect(function()
		for _, connection in ipairs(state.Connections) do connection:Disconnect() end
		gui:Destroy()
		active[model] = nil
	end))
	update()
	if humanoid.Health <= 0 then gui.Enabled = false end
end

for _, child in ipairs(zombies:GetChildren()) do task.spawn(attach, child) end
zombies.ChildAdded:Connect(function(child) task.defer(attach, child) end)
