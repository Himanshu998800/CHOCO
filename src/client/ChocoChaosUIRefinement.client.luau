-- CHOCO CHAOS — premium interaction and motion polish for the existing hub GUI.
-- Keeps the established layout and all existing button actions.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local gui = playerGui:WaitForChild("ChocoChaosHubGui", 30)
if not gui then
	warn("[CHOCO] Hub GUI was not found; premium UI refinement skipped.")
	return
end

local COLORS = {
	Cocoa = Color3.fromRGB(53, 31, 29),
	CocoaLight = Color3.fromRGB(91, 52, 43),
	Cream = Color3.fromRGB(255, 231, 192),
	Gold = Color3.fromRGB(231, 183, 105),
	GoldLight = Color3.fromRGB(255, 220, 151),
	Pink = Color3.fromRGB(226, 111, 137),
}

local QUICK = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PANEL_IN = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local boundButtons = setmetatable({}, {__mode = "k"})
local boundPanels = setmetatable({}, {__mode = "k"})
local openPanels = {}

local function getCorner(parent, radius)
	local corner = parent:FindFirstChildOfClass("UICorner")
	if not corner then
		corner = Instance.new("UICorner")
		corner.Parent = parent
	end
	corner.CornerRadius = UDim.new(0, radius)
	return corner
end

local function getStroke(parent, color, thickness, transparency)
	local stroke = parent:FindFirstChildOfClass("UIStroke")
	if not stroke then
		stroke = Instance.new("UIStroke")
		stroke.Parent = parent
	end
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Transparency = transparency
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	return stroke
end

local function getGradient(parent, fromColor, toColor)
	local gradient = parent:FindFirstChildOfClass("UIGradient")
	if not gradient then
		gradient = Instance.new("UIGradient")
		gradient.Parent = parent
	end
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, fromColor),
		ColorSequenceKeypoint.new(1, toColor),
	})
	gradient.Rotation = 90
	return gradient
end

local function scaleUDim2(value, factor)
	return UDim2.new(
		value.X.Scale * factor,
		math.floor(value.X.Offset * factor),
		value.Y.Scale * factor,
		math.floor(value.Y.Offset * factor)
	)
end

local function bindButton(button)
	if not button:IsA("TextButton") or boundButtons[button] then return end
	boundButtons[button] = true
	local baseColor = button.BackgroundColor3
	local hoverColor = baseColor:Lerp(COLORS.Gold, 0.2)
	button.AutoButtonColor = false
	getCorner(button, 11)
	getStroke(button, COLORS.Gold, 1.25, 0.18)
	getGradient(button, baseColor:Lerp(COLORS.Cream, 0.08), baseColor)
	local scale = button:FindFirstChildOfClass("UIScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Parent = button
	end
	scale.Scale = 1

	button.MouseEnter:Connect(function()
		TweenService:Create(button, QUICK, {BackgroundColor3 = hoverColor}):Play()
		TweenService:Create(scale, QUICK, {Scale = 1.025}):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(button, QUICK, {BackgroundColor3 = baseColor}):Play()
		TweenService:Create(scale, QUICK, {Scale = 1}):Play()
	end)
	button.Activated:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 0.965}):Play()
		task.delay(0.07, function()
			if scale.Parent then
				TweenService:Create(scale, QUICK, {Scale = 1}):Play()
			end
		end)
	end)
end

local blur = Lighting:FindFirstChild("ChocoChaosHubBlur")
if not blur then
	blur = Instance.new("BlurEffect")
	blur.Name = "ChocoChaosHubBlur"
	blur.Size = 0
	blur.Parent = Lighting
end

local function updateBlur()
	local anyOpen = false
	for panel in pairs(openPanels) do
		if panel.Parent and panel.Visible then
			anyOpen = true
			break
		end
		openPanels[panel] = nil
	end
	TweenService:Create(blur, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = anyOpen and 9 or 0,
	}):Play()
end

local function bindPanel(panel)
	if not panel:IsA("Frame") or not string.match(panel.Name, "Panel$") or boundPanels[panel] then return end
	boundPanels[panel] = true
	local originalSize = panel.Size
	getCorner(panel, 16)
	getStroke(panel, COLORS.Gold, 1.8, 0.08)
	getGradient(panel, COLORS.CocoaLight, COLORS.Cocoa)
	local panelScale = panel:FindFirstChildOfClass("UIScale")
	if not panelScale then
		panelScale = Instance.new("UIScale")
		panelScale.Parent = panel
	end
	panelScale.Scale = 1

	for _, child in ipairs(panel:GetChildren()) do
		if child:IsA("Frame") and child.Name == "Header" then
			getCorner(child, 16)
			getGradient(child, COLORS.CocoaLight, COLORS.Cocoa)
			getStroke(child, COLORS.Gold, 0.8, 0.5)
		end
	end

	panel:GetPropertyChangedSignal("Visible"):Connect(function()
		if panel.Visible then
			openPanels[panel] = true
			panelScale.Scale = 0.94
			TweenService:Create(panelScale, PANEL_IN, {Scale = 1}):Play()
		else
			openPanels[panel] = nil
		end
		updateBlur()
	end)
	if panel.Visible then openPanels[panel] = true end
end

for _, item in ipairs(gui:GetDescendants()) do
	bindButton(item)
	bindPanel(item)
end
gui.DescendantAdded:Connect(function(item)
	bindButton(item)
	bindPanel(item)
end)
updateBlur()

gui.Destroying:Connect(function()
	TweenService:Create(blur, QUICK, {Size = 0}):Play()
	task.delay(0.25, function()
		if blur and blur.Parent then blur:Destroy() end
	end)
end)
