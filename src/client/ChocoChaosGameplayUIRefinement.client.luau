-- CHOCO CHAOS — consistent premium styling for in-match HUD and shop screens.
-- This is presentation-only: it does not change button actions, inventory data or shop logic.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local PALETTE = {
	Cocoa = Color3.fromRGB(44, 29, 29),
	CocoaLight = Color3.fromRGB(78, 49, 43),
	CocoaSoft = Color3.fromRGB(104, 67, 53),
	Cream = Color3.fromRGB(255, 231, 192),
	Gold = Color3.fromRGB(223, 177, 100),
	GoldSoft = Color3.fromRGB(255, 215, 148),
	Teal = Color3.fromRGB(115, 176, 163),
	Coral = Color3.fromRGB(215, 119, 116),
}

local TARGET_GUI_NAMES = {
	ChocoChaosSurvivalHUD = true,
	ChocoChaosCarryHUD = true,
	ChocoChaosShopUI = true,
	ChocoChaosRuntimeHud = true,
}

local PANEL_NAMES = {
	MatchStatus = true,
	ActiveBoosts = true,
	ConsumableHotbar = true,
	SixSlotHandInventory = true,
	ShopPanel = true,
	LeaderboardPanel = true,
}

local BUTTON_NAMES = {
	OpenTownShops = true,
	LeaderboardButton = true,
	DropSelected = true,
}

local QUICK = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PANEL_IN = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local styled = setmetatable({}, {__mode = "k"})

local function corner(instance, radius)
	local item = instance:FindFirstChildOfClass("UICorner")
	if not item then
		item = Instance.new("UICorner")
		item.Parent = instance
	end
	item.CornerRadius = UDim.new(0, radius)
end

local function outline(instance, color, thickness, transparency)
	local item = instance:FindFirstChildOfClass("UIStroke")
	if not item then
		item = Instance.new("UIStroke")
		item.Parent = instance
	end
	item.Color = color
	item.Thickness = thickness
	item.Transparency = transparency
end

local function gradient(instance, first, last)
	local item = instance:FindFirstChildOfClass("UIGradient")
	if not item then
		item = Instance.new("UIGradient")
		item.Parent = instance
	end
	item.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, first),
		ColorSequenceKeypoint.new(1, last),
	})
	item.Rotation = 90
end

local function stylePanel(frame)
	if styled[frame] or not PANEL_NAMES[frame.Name] then return end
	styled[frame] = true

	local base = frame.BackgroundColor3
	corner(frame, 12)
	outline(frame, PALETTE.Gold, 1.4, 0.16)
	gradient(frame, base:Lerp(PALETTE.CocoaSoft, 0.18), base)

	if frame.Name == "ShopPanel" or frame.Name == "LeaderboardPanel" then
		local scale = frame:FindFirstChildOfClass("UIScale")
		if not scale then
			scale = Instance.new("UIScale")
			scale.Parent = frame
		end
		scale.Scale = 1
		frame:GetPropertyChangedSignal("Visible"):Connect(function()
			if frame.Visible then
				scale.Scale = 0.94
				TweenService:Create(scale, PANEL_IN, {Scale = 1}):Play()
			end
		end)
	end
end

local function styleLabel(label)
	if styled[label] then return end
	if label.Name ~= "Wallet" and label.Name ~= "MatchCash" and label.Name ~= "MatchInfo" then return end
	styled[label] = true
	label.BackgroundTransparency = 0.08
	label.BackgroundColor3 = label.Name == "MatchCash" and PALETTE.CocoaLight or PALETTE.Cocoa
	label.TextColor3 = PALETTE.Cream
	corner(label, 9)
	outline(label, PALETTE.Gold, 1.1, 0.3)
end

local function styleButton(button)
	if styled[button] then return end
	styled[button] = true
	local base = button.BackgroundColor3
	button.AutoButtonColor = false
	corner(button, 9)
	outline(button, PALETTE.Gold, 1.1, 0.22)
	gradient(button, base:Lerp(PALETTE.Cream, 0.06), base)

	local scale = button:FindFirstChildOfClass("UIScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Parent = button
	end
	button.MouseEnter:Connect(function()
		TweenService:Create(button, QUICK, {
			BackgroundColor3 = base:Lerp(PALETTE.Gold, 0.18),
		}):Play()
		TweenService:Create(scale, QUICK, {Scale = 1.025}):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(button, QUICK, {BackgroundColor3 = base}):Play()
		TweenService:Create(scale, QUICK, {Scale = 1}):Play()
	end)
	button.Activated:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.07), {Scale = 0.965}):Play()
		task.delay(0.07, function()
			if scale.Parent then TweenService:Create(scale, QUICK, {Scale = 1}):Play() end
		end)
	end)
end

local function styleGui(gui)
	if not gui:IsA("ScreenGui") or not TARGET_GUI_NAMES[gui.Name] then return end

	local function styleItem(item)
		if item:IsA("Frame") then
			stylePanel(item)
		elseif item:IsA("TextButton") then
			styleButton(item)
		elseif item:IsA("TextLabel") then
			styleLabel(item)
		end
	end

	for _, item in ipairs(gui:GetDescendants()) do
		styleItem(item)
	end
	gui.DescendantAdded:Connect(styleItem)

	local scale = gui:FindFirstChildOfClass("UIScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Parent = gui
	end

	local viewportConnection
	local cameraConnection
	local function bindViewportCamera()
		if viewportConnection then
			viewportConnection:Disconnect()
			viewportConnection = nil
		end
		local camera = Workspace.CurrentCamera
		if not camera then return end
		local function updateScale()
			if not gui.Parent or not scale.Parent then return end
			local viewport = camera.ViewportSize
			scale.Scale = math.clamp(math.min(viewport.X / 980, viewport.Y / 700), 0.78, 1)
		end
		updateScale()
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end

	bindViewportCamera()
	cameraConnection = Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewportCamera)
	gui.Destroying:Connect(function()
		if viewportConnection then viewportConnection:Disconnect() end
		if cameraConnection then cameraConnection:Disconnect() end
	end)
end

for _, child in ipairs(playerGui:GetChildren()) do
	styleGui(child)
end
playerGui.ChildAdded:Connect(function(child)
	styleGui(child)
end)
