-- CHOCO CHAOS unified lobby interface.
-- Mouse, touch, and gamepad supported. All purchases and rewards are server validated.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local worldRoot = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (worldRoot and worldRoot:FindFirstChild("Lobby")) then return end
local shared = ReplicatedStorage:WaitForChild("ChocoChaosShared")
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")

local ChocolateCatalog = require(shared.Config.ChocolateCatalogConfig)
local DailySpinConfig = require(shared.Config.DailySpinConfig)
local ConsumableConfig = require(shared.Config.ConsumableConfig)

local old = playerGui:FindFirstChild("ChocoChaosHubGui")
if old then old:Destroy() end

local COLORS = {
	Cocoa = Color3.fromRGB(43, 25, 29),
	Cocoa2 = Color3.fromRGB(67, 38, 42),
	Cocoa3 = Color3.fromRGB(91, 49, 54),
	Cream = Color3.fromRGB(255, 245, 224),
	Gold = Color3.fromRGB(255, 207, 105),
	Caramel = Color3.fromRGB(202, 111, 66),
	Pink = Color3.fromRGB(255, 115, 161),
	Mint = Color3.fromRGB(112, 222, 181),
	Blue = Color3.fromRGB(117, 199, 255),
	Purple = Color3.fromRGB(185, 155, 255),
	Lemon = Color3.fromRGB(255, 229, 120),
	Muted = Color3.fromRGB(218, 193, 181),
	Panel = Color3.fromRGB(54, 32, 39),
	Panel2 = Color3.fromRGB(77, 44, 50),
}

local function corner(parent, radius)
	local item = Instance.new("UICorner")
	item.CornerRadius = UDim.new(0, radius)
	item.Parent = parent
	return item
end

local function stroke(parent, color, thickness, transparency)
	local item = Instance.new("UIStroke")
	item.Color = color
	item.Thickness = thickness or 1
	item.Transparency = transparency or 0
	item.Parent = parent
	return item
end

local function text(parent, value, size, color, font, alignment)
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Text = value
	item.TextColor3 = color or COLORS.Cream
	item.Font = font or Enum.Font.Gotham
	item.TextSize = size or 14
	item.TextXAlignment = alignment or Enum.TextXAlignment.Left
	item.TextYAlignment = Enum.TextYAlignment.Center
	item.TextWrapped = true
	item.Parent = parent
	return item
end

local viewportStates = {}

local function viewportPart(parent, name, size, cf, color, material, shape)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = true
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color
	if shape then part.Shape = shape end
	part.Parent = parent
	return part
end

local function makeViewport(parent, name, size, variant, autoSpin)
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = name
	viewport.Size = size
	viewport.BackgroundColor3 = COLORS.Cocoa2
	viewport.BackgroundTransparency = 0.12
	viewport.BorderSizePixel = 0
	viewport.Ambient = Color3.fromRGB(185, 166, 146)
	viewport.LightColor = Color3.fromRGB(255, 236, 205)
	viewport.LightDirection = Vector3.new(-1, -1, -2)
	viewport.Parent = parent
	corner(viewport, 12)
	stroke(viewport, COLORS.Gold, 1.25, 0.18)

	local world = Instance.new("WorldModel")
	world.Name = "ChocolateMiniatureWorld"
	world.Parent = viewport

	local model = Instance.new("Model")
	model.Name = variant .. " 3D Preview"
	model.Parent = world

	local function part(name, sizeValue, position, color, shape, material)
		return viewportPart(model, name, sizeValue, CFrame.new(position), color, material, shape)
	end
	local cocoa = Color3.fromRGB(73, 39, 31)
	local milk = Color3.fromRGB(135, 79, 52)
	local dark = Color3.fromRGB(43, 28, 27)
	local caramel = Color3.fromRGB(218, 150, 71)
	local cream = Color3.fromRGB(255, 232, 191)
	local accent = COLORS.Pink
	local primary

	if variant == "coin" or variant == "medal" then
		primary = part("Coin Core", Vector3.new(0.48, 2.7, 2.7), Vector3.new(0, 0, 0), caramel, Enum.PartType.Cylinder, Enum.Material.Metal)
		primary.CFrame = CFrame.new() * CFrame.Angles(0, math.rad(90), 0)
		local face = part("Milk Chocolate Coin Face", Vector3.new(0.22, 2.32, 2.32), Vector3.new(0, 0, 0), milk, Enum.PartType.Cylinder)
		face.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
		local inset = part("Cocoa Coin Inset", Vector3.new(0.25, 1.86, 1.86), Vector3.new(0, 0, 0), cocoa, Enum.PartType.Cylinder)
		inset.CFrame = CFrame.new(0, 0, -0.06) * CFrame.Angles(0, math.rad(90), 0)
		part("Coin Bonbon Center", Vector3.new(0.7, 0.7, 0.7), Vector3.new(0, 0, -0.42), cream, Enum.PartType.Ball, Enum.Material.Neon)
		for index = 1, 8 do
			local angle = math.rad((index - 1) * 45)
			part("Coin Sugar Stud", Vector3.new(0.19, 0.19, 0.19),
				Vector3.new(math.cos(angle) * 0.95, math.sin(angle) * 0.95, -0.42),
				index % 2 == 0 and cream or caramel, Enum.PartType.Ball, Enum.Material.Metal)
		end
		if variant == "medal" then
			part("Medal Ribbon Left", Vector3.new(0.6, 1.35, 0.22), Vector3.new(-0.48, -1.48, 0), COLORS.Pink, Enum.PartType.Block, Enum.Material.SmoothPlastic)
			part("Medal Ribbon Right", Vector3.new(0.6, 1.35, 0.22), Vector3.new(0.48, -1.48, 0), COLORS.Mint, Enum.PartType.Block, Enum.Material.SmoothPlastic)
		end
	elseif variant == "bar" then
		primary = part("Chocolate Bar Base", Vector3.new(3.8, 0.95, 2.65), Vector3.new(0, 0, 0), cocoa, Enum.PartType.Block)
		for row = 1, 2 do
			for column = 1, 3 do
				part("Raised Chocolate Bar Segment", Vector3.new(1.02, 0.38, 1.05),
					Vector3.new((column - 2) * 1.12, 0.62, (row - 1.5) * 1.18),
					row == 1 and milk or caramel, Enum.PartType.Block)
			end
		end
		part("Bar Cream Drizzle", Vector3.new(0.32, 0.18, 2.1), Vector3.new(0, 0.88, 0), cream, Enum.PartType.Block)
	elseif variant == "truffle" then
		primary = part("Round Cocoa Truffle", Vector3.new(2.8, 2.55, 2.7), Vector3.new(0, 0, 0), cocoa, Enum.PartType.Ball)
		part("Truffle Caramel Ribbon", Vector3.new(0.34, 2.1, 0.28), Vector3.new(0.25, 0.25, -1.12), caramel, Enum.PartType.Block)
		part("Truffle Vanilla Pearl", Vector3.new(0.72, 0.48, 0.5), Vector3.new(0, 1.18, -0.85), cream, Enum.PartType.Ball, Enum.Material.Neon)
		for index = 1, 4 do
			local angle = math.rad(index * 90)
			part("Truffle Sugar Dot", Vector3.new(0.25, 0.25, 0.25),
				Vector3.new(math.cos(angle) * 0.82, math.sin(angle) * 0.82, -0.92), COLORS.Gold, Enum.PartType.Ball)
		end
	elseif variant == "wafer" then
		primary = part("Wafer Chocolate Bottom", Vector3.new(3.6, 0.55, 2.3), Vector3.new(0, -0.38, 0), caramel, Enum.PartType.Block, Enum.Material.WoodPlanks)
		part("Wafer Cream Filling", Vector3.new(3.45, 0.42, 2.18), Vector3.new(0, 0.1, 0), cream, Enum.PartType.Block)
		part("Wafer Cocoa Top", Vector3.new(3.6, 0.65, 2.3), Vector3.new(0, 0.62, 0), cocoa, Enum.PartType.Block)
		for column = -1, 1 do
			part("Wafer Raised Ridge", Vector3.new(0.32, 0.22, 2.0), Vector3.new(column * 1.0, 1.03, 0), milk, Enum.PartType.Block)
		end
	elseif variant == "heart" then
		primary = part("Heart Chocolate Lower Point", Vector3.new(2.7, 2.2, 1.6), Vector3.new(0, -0.2, 0), COLORS.Pink, Enum.PartType.Wedge)
		for side = -1, 1, 2 do
			part("Heart Chocolate Round Lobe", Vector3.new(1.72, 1.72, 1.6), Vector3.new(side * 0.72, 0.62, 0), COLORS.Pink, Enum.PartType.Ball)
		end
		part("Heart Caramel Center", Vector3.new(0.62, 0.62, 0.3), Vector3.new(0, 0.35, -0.83), caramel, Enum.PartType.Ball, Enum.Material.Neon)
	elseif variant == "cup" then
		primary = part("Chocolate Dessert Cup", Vector3.new(2.5, 1.9, 1.9), Vector3.new(0, -0.1, 0), milk, Enum.PartType.Cylinder)
		primary.CFrame = CFrame.new(0, -0.1, 0) * CFrame.Angles(0, math.rad(90), 0)
		local filling = part("Cup Cocoa Filling", Vector3.new(0.38, 1.68, 1.68), Vector3.new(0, 0.85, 0), cocoa, Enum.PartType.Cylinder)
		filling.CFrame = CFrame.new(0, 0.85, -0.04) * CFrame.Angles(0, math.rad(90), 0)
		part("Cup Whipped Cream", Vector3.new(1.55, 0.85, 1.4), Vector3.new(0, 1.65, -0.04), cream, Enum.PartType.Ball)
		part("Cup Cherry Bonbon", Vector3.new(0.58, 0.58, 0.58), Vector3.new(0.25, 2.15, -0.52), COLORS.Pink, Enum.PartType.Ball, Enum.Material.Neon)
	elseif variant == "medical" then
		primary = part("Cocoa First Aid Kit", Vector3.new(2.7, 1.8, 1.6), Vector3.new(0, 0, 0), cream, Enum.PartType.Block)
		part("Mint Medical Cross Upright", Vector3.new(0.44, 1.12, 0.18), Vector3.new(0, 0, -0.88), COLORS.Mint, Enum.PartType.Block, Enum.Material.Neon)
		part("Mint Medical Cross Bar", Vector3.new(1.12, 0.44, 0.18), Vector3.new(0, 0, -0.9), COLORS.Mint, Enum.PartType.Block, Enum.Material.Neon)
		part("Caramel Kit Handle", Vector3.new(0.95, 0.2, 0.22), Vector3.new(0, 1.0, 0), caramel, Enum.PartType.Block)
	elseif variant == "potion" then
		primary = part("Ruby Cocoa Potion Bottle", Vector3.new(1.8, 2.0, 1.55), Vector3.new(0, -0.2, 0), COLORS.Pink, Enum.PartType.Ball, Enum.Material.Glass)
		part("Potion Neck", Vector3.new(0.76, 0.7, 0.72), Vector3.new(0, 0.85, 0), milk, Enum.PartType.Block)
		part("Caramel Potion Cork", Vector3.new(0.88, 0.38, 0.84), Vector3.new(0, 1.37, 0), caramel, Enum.PartType.Block, Enum.Material.Wood)
		part("Vanilla Potion Pearl", Vector3.new(0.48, 0.48, 0.45), Vector3.new(0, -0.08, -0.76), cream, Enum.PartType.Ball, Enum.Material.Neon)
	elseif variant == "candywand" then
		primary = part("Candy Cocoa Wand Handle", Vector3.new(0.48, 2.4, 0.45), Vector3.new(0, -0.35, 0), milk, Enum.PartType.Block, Enum.Material.WoodPlanks)
		part("Wrapped Candy Head", Vector3.new(1.25, 1.25, 1.15), Vector3.new(0, 1.05, 0), COLORS.Pink, Enum.PartType.Ball, Enum.Material.Neon)
		part("Vanilla Candy Pearl", Vector3.new(0.42, 0.42, 0.4), Vector3.new(0, 1.12, -0.65), cream, Enum.PartType.Ball)
		for side = -1, 1, 2 do
			part("Caramel Wrapper Fold", Vector3.new(0.6, 0.42, 0.46), Vector3.new(side * 0.78, 1.05, 0), caramel, Enum.PartType.Ball)
		end
	elseif variant == "wheel" then
		primary = part("Wheel Axle", Vector3.new(0.35, 0.35, 0.35), Vector3.new(0, 0, 0), caramel, Enum.PartType.Ball)
		local rim = part("Chocolate Prize Wheel Rim", Vector3.new(0.55, 5.3, 5.3), Vector3.new(0, 0, 0), caramel, Enum.PartType.Cylinder, Enum.Material.Metal)
		rim.CFrame = CFrame.Angles(0, math.rad(90), 0)
		local face = part("Chocolate Prize Wheel Face", Vector3.new(0.28, 4.8, 4.8), Vector3.new(0, 0, -0.05), cocoa, Enum.PartType.Cylinder)
		face.CFrame = CFrame.new(0, 0, -0.05) * CFrame.Angles(0, math.rad(90), 0)
		for index, reward in ipairs(DailySpinConfig.Rewards) do
			local angle = math.rad((index - 1) * (360 / #DailySpinConfig.Rewards) + 90)
			part("Prize Bonbon " .. index, Vector3.new(0.66, 0.66, 0.48),
				Vector3.new(math.cos(angle) * 1.62, math.sin(angle) * 1.62, -0.34),
				reward.Color, Enum.PartType.Ball, Enum.Material.Neon)
		end
		local wheelHub = part("Wheel Cocoa Center", Vector3.new(0.9, 1.22, 1.22),
			Vector3.new(0, 0, -0.52), caramel, Enum.PartType.Cylinder, Enum.Material.Metal)
		wheelHub.CFrame = CFrame.new(0, 0, -0.52) * CFrame.Angles(0, math.rad(90), 0)
	elseif variant == "mascot" or variant == "golem" then
		local heavy = variant == "golem"
		local torsoColor = heavy and milk or cocoa
		primary = part("Chocolate Mascot Torso", heavy and Vector3.new(3.1, 3.3, 2.0) or Vector3.new(2.45, 2.8, 1.7),
			Vector3.new(0, -0.35, 0), torsoColor, Enum.PartType.Ball)
		part("Chocolate Mascot Head", heavy and Vector3.new(2.45, 2.3, 2.15) or Vector3.new(2.0, 2.0, 1.9),
			Vector3.new(0, 1.72, 0), milk, Enum.PartType.Ball)
		for side = -1, 1, 2 do
			part("Mascot Eye", Vector3.new(0.28, 0.34, 0.18), Vector3.new(side * 0.43, 1.82, -0.91), dark, Enum.PartType.Ball)
			part("Icing Cheek", Vector3.new(0.32, 0.2, 0.16), Vector3.new(side * 0.72, 1.38, -0.91), COLORS.Pink, Enum.PartType.Ball)
			part("Candy Arm", Vector3.new(0.72, heavy and 2.4 or 2.0, 0.78),
				Vector3.new(side * (heavy and 1.82 or 1.48), -0.48, 0), torsoColor, Enum.PartType.Ball)
			part("Wafer Boot", Vector3.new(0.9, 0.9, 1.0), Vector3.new(side * 0.62, -2.0, -0.05), dark, Enum.PartType.Block, Enum.Material.WoodPlanks)
		part("Candy Shoulder Gem", Vector3.new(0.58, 0.58, 0.58),
			Vector3.new(side * (heavy and 1.75 or 1.38), 0.62, -0.05), side < 0 and COLORS.Mint or COLORS.Pink, Enum.PartType.Ball, Enum.Material.Neon)
		part("Chocolate Hair Curl", Vector3.new(0.65, 0.75, 0.65),
			Vector3.new(side * 0.55, 2.55, 0.1), cocoa, Enum.PartType.Ball)
		part("Fudge Belt Stud", Vector3.new(0.24, 0.24, 0.24), Vector3.new(side * 0.55, -0.35, -0.98), caramel, Enum.PartType.Ball, Enum.Material.Metal)
		end
	end
	if not primary then
		primary = part("Chocolate Bonbon", Vector3.new(2.5, 2.5, 2.25), Vector3.new(0, 0, 0), cocoa, Enum.PartType.Ball)
		part("Caramel Drizzle", Vector3.new(0.34, 2.0, 0.3), Vector3.new(0.0, 0.8, -0.92), caramel, Enum.PartType.Block)
		part("Mint Candy Leaf", Vector3.new(0.55, 0.8, 0.3), Vector3.new(0.7, 1.05, -0.6), COLORS.Mint, Enum.PartType.Ball)
		part("Vanilla Bonbon Pearl", Vector3.new(0.42, 0.42, 0.42), Vector3.new(-0.7, 0.95, -0.7), cream, Enum.PartType.Ball, Enum.Material.Neon)
	end

	-- Use a fixed origin pivot rather than PrimaryPart so cylinder-face
	-- orientation is preserved for the 3D coins and the wheel's face-on view.
	model.WorldPivot = CFrame.new()
	local camera = Instance.new("Camera")
	camera.Name = "Miniature Camera"
	camera.FieldOfView = variant == "wheel" and 38 or ((variant == "mascot" or variant == "golem") and 42 or 34)
	local targetY = (variant == "mascot" or variant == "golem") and 0.35 or 0
	local distance = variant == "wheel" and 9 or ((variant == "mascot" or variant == "golem") and 8.6 or 6)
	camera.CFrame = CFrame.lookAt(Vector3.new(0, targetY, -distance), Vector3.new(0, targetY, 0))
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	local rotation = Instance.new("NumberValue")
	rotation.Name = "PreviewRotation"
	rotation.Value = 0
	rotation.Parent = viewport
	local state = {Viewport = viewport, Model = model, Rotation = rotation, Variant = variant, AutoSpin = autoSpin == true, Animating = false}
	table.insert(viewportStates, state)
	viewport.Destroying:Connect(function()
		rotation:Destroy()
	end)
	return viewport, state
end

RunService.RenderStepped:Connect(function(deltaTime)
	for index = #viewportStates, 1, -1 do
		local state = viewportStates[index]
		if not state.Viewport.Parent or not state.Model.Parent then
			table.remove(viewportStates, index)
		else
			if state.AutoSpin then state.Rotation.Value += deltaTime * 28 end
			if state.AutoSpin or state.Animating then
				local angle = math.rad(state.Rotation.Value)
				local transform
				if state.Variant == "wheel" then
					transform = CFrame.Angles(0, 0, angle)
				else
					transform = CFrame.Angles(math.rad(-6), angle, math.rad(4))
				end
				state.Model:PivotTo(transform)
			end
		end
	end
end)

local function button(parent, value, height, color)
	local item = Instance.new("TextButton")
	item.AutoButtonColor = false
	item.Active = true
	item.Selectable = true
	item.Text = value
	item.TextColor3 = COLORS.Cream
	item.Font = Enum.Font.GothamBold
	item.TextSize = 14
	item.BackgroundColor3 = color or COLORS.Cocoa3
	item.BorderSizePixel = 0
	item.Size = UDim2.new(1, 0, 0, height or 42)
	item.Parent = parent
	item.ZIndex = 2
	corner(item, 11)
	stroke(item, COLORS.Gold, 1.5, 0.12)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, (color or COLORS.Cocoa3):Lerp(COLORS.Cream, 0.12)),
		ColorSequenceKeypoint.new(1, (color or COLORS.Cocoa3):Lerp(COLORS.Cocoa, 0.12)),
	})
	gradient.Rotation = 90
	gradient.Parent = item

	local shine = Instance.new("Frame")
	shine.Name = "ChocolateGlazeHighlight"
	shine.Position = UDim2.fromOffset(8, 4)
	shine.Size = UDim2.new(1, -16, 0, 3)
	shine.BackgroundColor3 = COLORS.Cream
	shine.BackgroundTransparency = 0.55
	shine.BorderSizePixel = 0
	shine.ZIndex = 3
	shine.Parent = item
	corner(shine, 3)

	local lowerEdge = Instance.new("Frame")
	lowerEdge.Name = "CaramelLowerBevel"
	lowerEdge.AnchorPoint = Vector2.new(0, 1)
	lowerEdge.Position = UDim2.new(0, 8, 1, -4)
	lowerEdge.Size = UDim2.new(1, -16, 0, 3)
	lowerEdge.BackgroundColor3 = COLORS.Caramel
	lowerEdge.BackgroundTransparency = 0.22
	lowerEdge.BorderSizePixel = 0
	lowerEdge.ZIndex = 3
	lowerEdge.Parent = item
	corner(lowerEdge, 3)

	local scale = Instance.new("UIScale")
	scale.Parent = item
	item.MouseEnter:Connect(function()
		TweenService:Create(item, TweenInfo.new(0.12), {BackgroundColor3 = (color or COLORS.Cocoa3):Lerp(COLORS.Gold, 0.16)}):Play()
		TweenService:Create(scale, TweenInfo.new(0.12), {Scale = 1.025}):Play()
	end)
	item.MouseLeave:Connect(function()
		TweenService:Create(item, TweenInfo.new(0.12), {BackgroundColor3 = color or COLORS.Cocoa3}):Play()
		TweenService:Create(scale, TweenInfo.new(0.12), {Scale = 1}):Play()
	end)
	item.Activated:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.07), {Scale = 0.965}):Play()
		task.delay(0.08, function()
			if scale.Parent then TweenService:Create(scale, TweenInfo.new(0.1), {Scale = 1}):Play() end
		end)
	end)
	return item
end

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosHubGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local scale = Instance.new("UIScale")
scale.Parent = gui

local top = Instance.new("Frame")
top.Name = "ChocolateTopBar"
top.AnchorPoint = Vector2.new(0.5, 0)
top.Position = UDim2.new(0.5, 0, 0, 14)
top.Size = UDim2.new(1, -32, 0, 56)
top.BackgroundColor3 = COLORS.Cocoa
top.BorderSizePixel = 0
top.Parent = gui
corner(top, 17)
stroke(top, COLORS.Gold, 1.8, 0.08)
local topGradient = Instance.new("UIGradient")
topGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(91, 48, 38)),
	ColorSequenceKeypoint.new(0.52, COLORS.Cocoa2),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(37, 23, 24)),
})
topGradient.Rotation = 12
topGradient.Parent = top

local logoPreview = makeViewport(top, "3D Chocolate Brand Bonbon", UDim2.fromOffset(48, 48), "bonbon", true)
logoPreview.Position = UDim2.fromOffset(8, 4)
logoPreview.BackgroundTransparency = 1
logoPreview.ZIndex = 3

local brand = text(top, "CHOCO CHAOS", 19, COLORS.Gold, Enum.Font.GothamBlack)
brand.Position = UDim2.fromOffset(62, 0)
brand.Size = UDim2.new(0.4, -62, 1, 0)

local tagline = text(top, "THE CHOCOLATE TOWN", 9, COLORS.Muted, Enum.Font.GothamBold)
tagline.Position = UDim2.fromOffset(64, 34)
tagline.Size = UDim2.new(0.4, -64, 0, 14)

local coinPill = Instance.new("Frame")
coinPill.Name = "ChocoCoinBalance"
coinPill.AnchorPoint = Vector2.new(1, 0.5)
coinPill.Position = UDim2.new(1, -14, 0.5, 0)
coinPill.Size = UDim2.fromOffset(178, 38)
coinPill.BackgroundColor3 = COLORS.Cocoa3
coinPill.BorderSizePixel = 0
coinPill.Parent = top
corner(coinPill, 12)
stroke(coinPill, COLORS.Gold, 1.2, 0.25)
local coinGradient = Instance.new("UIGradient")
coinGradient.Color = ColorSequence.new(COLORS.Cocoa3, COLORS.Cocoa)
coinGradient.Rotation = 90
coinGradient.Parent = coinPill
local coinPreview = makeViewport(coinPill, "3D Choco Coin", UDim2.fromOffset(32, 32), "coin", true)
coinPreview.Position = UDim2.fromOffset(4, 3)
coinPreview.BackgroundTransparency = 1
local coinText = text(coinPill, "0 CHOCO COINS", 12, COLORS.Gold, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
coinText.Position = UDim2.fromOffset(40, 0)
coinText.Size = UDim2.new(1, -44, 1, 0)

local tabs = Instance.new("ScrollingFrame")
tabs.Name = "LobbyNavigation"
tabs.Position = UDim2.new(0, 16, 0, 84)
tabs.Size = UDim2.new(1, -32, 0, 50)
tabs.BackgroundTransparency = 1
tabs.BorderSizePixel = 0
tabs.CanvasSize = UDim2.new()
tabs.AutomaticCanvasSize = Enum.AutomaticSize.X
tabs.ScrollingDirection = Enum.ScrollingDirection.X
tabs.ScrollBarThickness = 3
tabs.ScrollBarImageColor3 = COLORS.Gold
tabs.Parent = gui

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabs

local panel = Instance.new("Frame")
panel.Name = "LobbyPanel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.58)
panel.Size = UDim2.new(0.88, 0, 0.68, 0)
panel.BackgroundColor3 = COLORS.Panel
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
corner(panel, 19)
stroke(panel, COLORS.Gold, 2.2, 0.04)
local panelGradient = Instance.new("UIGradient")
panelGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(82, 49, 42)),
	ColorSequenceKeypoint.new(0.45, COLORS.Panel),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 25, 27)),
})
panelGradient.Rotation = 90
panelGradient.Parent = panel
local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(290, 270)
sizeConstraint.MaxSize = Vector2.new(760, 590)
sizeConstraint.Parent = panel

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 58)
header.BackgroundColor3 = COLORS.Cocoa2
header.BorderSizePixel = 0
header.Parent = panel
corner(header, 18)
local headerGradient = Instance.new("UIGradient")
headerGradient.Color = ColorSequence.new(Color3.fromRGB(116, 69, 47), COLORS.Cocoa2)
headerGradient.Rotation = 90
headerGradient.Parent = header

local panelIcon = makeViewport(header, "3D Cocoa Panel Emblem", UDim2.fromOffset(44, 44), "coin", false)
panelIcon.Position = UDim2.fromOffset(8, 6)
panelIcon.BackgroundTransparency = 1

local panelTitle = text(header, "LOBBY", 20, COLORS.Gold, Enum.Font.GothamBlack)
panelTitle.Position = UDim2.fromOffset(60, 0)
panelTitle.Size = UDim2.new(1, -118, 1, 0)

local close = button(header, "✕", 34, COLORS.Pink)
close.Size = UDim2.fromOffset(38, 34)
close.Position = UDim2.new(1, -48, 0, 12)

local body = Instance.new("ScrollingFrame")
body.Name = "Body"
body.Position = UDim2.fromOffset(16, 72)
body.Size = UDim2.new(1, -32, 1, -88)
body.BackgroundTransparency = 1
body.BorderSizePixel = 0
body.ScrollBarThickness = 6
body.ScrollBarImageColor3 = COLORS.Gold
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.CanvasSize = UDim2.new()
body.Parent = panel

local bodyLayout = Instance.new("UIListLayout")
bodyLayout.Padding = UDim.new(0, 9)
bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
bodyLayout.Parent = body

local bodyPadding = Instance.new("UIPadding")
bodyPadding.PaddingBottom = UDim.new(0, 10)
bodyPadding.PaddingRight = UDim.new(0, 6)
bodyPadding.Parent = body

local currentPage = nil
local lastFocus = nil
local buttonsByName = {}
local navIndicators = {}
local soundEnabled = true
local originalVolume = SoundService.Volume
local spinning = false

local function addHeading(value)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -4, 0, 30)
	frame.BackgroundTransparency = 1
	frame.Parent = body
	local label = text(frame, value, 13, COLORS.Gold, Enum.Font.GothamBlack)
	label.Size = UDim2.fromScale(1, 1)
	return frame
end

local function addParagraph(value, height)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -4, 0, height or 58)
	frame.BackgroundColor3 = COLORS.Panel2
	frame.BorderSizePixel = 0
	frame.Parent = body
	corner(frame, 12)
	stroke(frame, COLORS.Gold, 1, 0.58)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.fromRGB(93, 55, 44), Color3.fromRGB(57, 36, 34))
	gradient.Rotation = 90
	gradient.Parent = frame
	local glaze = Instance.new("Frame")
	glaze.Name = "CaramelGlazeLine"
	glaze.Position = UDim2.fromOffset(12, 6)
	glaze.Size = UDim2.new(1, -24, 0, 2)
	glaze.BackgroundColor3 = COLORS.Gold
	glaze.BackgroundTransparency = 0.56
	glaze.BorderSizePixel = 0
	glaze.Parent = frame
	corner(glaze, 2)
	local label = text(frame, value, 13, COLORS.Cream)
	label.Position = UDim2.fromOffset(12, 11)
	label.Size = UDim2.new(1, -24, 1, -18)
	label.TextYAlignment = Enum.TextYAlignment.Top
	return frame
end

local function addRow(titleText, detailText, actionText, action, previewVariant, targetParent)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -4, 0, 68)
	frame.BackgroundColor3 = COLORS.Panel2
	frame.BorderSizePixel = 0
	frame.Parent = targetParent or body
	corner(frame, 12)
	stroke(frame, COLORS.Gold, 1, 0.66)
	local rowGradient = Instance.new("UIGradient")
	rowGradient.Color = ColorSequence.new(Color3.fromRGB(91, 53, 43), Color3.fromRGB(54, 34, 33))
	rowGradient.Rotation = 90
	rowGradient.Parent = frame

	local title = text(frame, titleText, 13, COLORS.Cream, Enum.Font.GothamBlack)
	title.Position = UDim2.fromOffset(12, 5)
	title.Size = UDim2.new(1, -142, 0, 25)
	title.TextTruncate = Enum.TextTruncate.AtEnd

	local detail = text(frame, detailText or "", 10, COLORS.Muted)
	detail.Position = UDim2.fromOffset(12, 32)
	detail.Size = UDim2.new(1, -142, 0, 25)
	detail.TextTruncate = Enum.TextTruncate.AtEnd

	if actionText or previewVariant then
		local lowerTitle = string.lower(titleText)
		local iconVariant = previewVariant or "bonbon"
		if not previewVariant then
			if lowerTitle:find("golem") then iconVariant = "golem"
			elseif lowerTitle:find("character") or lowerTitle:find("chocoman") then iconVariant = "mascot"
			elseif lowerTitle:find("wheel") or lowerTitle:find("spin") then iconVariant = "wheel"
			elseif lowerTitle:find("record") or lowerTitle:find("ranking") then iconVariant = "medal"
			elseif lowerTitle:find("leaderboard") then iconVariant = "medal"
			elseif lowerTitle:find("coin") then iconVariant = "coin" end
		end
		local camera = workspace.CurrentCamera
		local compact = camera ~= nil and camera.ViewportSize.X < 520
		local previewSize = compact and 40 or 52
		local textLeft = compact and 51 or 68
		local preview = makeViewport(frame, "3D " .. titleText .. " Icon", UDim2.fromOffset(previewSize, previewSize), iconVariant, false)
		preview.Position = compact and UDim2.fromOffset(5, 14) or UDim2.fromOffset(7, 8)
		title.Position = UDim2.fromOffset(textLeft, 5)
		local actionWidth = compact and 80 or 118
		local rightPadding = actionText and (textLeft + actionWidth + 12) or (textLeft + 14)
		title.Size = UDim2.new(1, -rightPadding, 0, 25)
		detail.Position = UDim2.fromOffset(textLeft, 32)
		detail.Size = UDim2.new(1, -rightPadding, 0, 25)

		if actionText then
			local actionButton = button(frame, actionText, compact and 34 or 38, COLORS.Caramel)
			actionButton.AnchorPoint = Vector2.new(1, 0.5)
			actionButton.Position = UDim2.new(1, -8, 0.5, 0)
			actionButton.Size = UDim2.fromOffset(actionWidth, compact and 34 or 38)
			if compact then actionButton.TextSize = 10 end
			if action then actionButton.Activated:Connect(action) end
			return actionButton
		end
	end
	return frame
end

local function clearBody()
	for _, child in ipairs(body:GetChildren()) do
		if child ~= bodyLayout and child ~= bodyPadding then child:Destroy() end
	end
end

local function showPage(name, titleValue)
	currentPage = name
	lastFocus = nil
	clearBody()
	body.CanvasPosition = Vector2.zero
	panelTitle.Text = titleValue or string.upper(name)
	panel.Visible = true
	for pageName, indicator in pairs(navIndicators) do
		indicator.Visible = pageName == name
	end
	GuiService.SelectedObject = close
end

local function closePage()
	panel.Visible = false
	currentPage = nil
	for _, indicator in pairs(navIndicators) do indicator.Visible = false end
	GuiService.SelectedObject = nil
	if UserInputService:GetLastInputType().Name:find("Gamepad") and tabs.Visible then
		task.defer(function() GuiService.SelectedObject = tabs:FindFirstChild("HomeTab") end)
	end
end
close.Activated:Connect(closePage)

local function updateCoinBalance()
	local balance = tostring(math.max(0, tonumber(player:GetAttribute("ChocoCoins")) or 0))
	local camera = workspace.CurrentCamera
	coinText.Text = camera and camera.ViewportSize.X < 520 and ("COINS  " .. balance) or (balance .. " CHOCO COINS")
end
updateCoinBalance()
player:GetAttributeChangedSignal("ChocoCoins"):Connect(updateCoinBalance)

local function addProfileStat(labelText, valueText)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -4, 0, 48)
	frame.BackgroundColor3 = COLORS.Panel2
	frame.BorderSizePixel = 0
	frame.Parent = body
	corner(frame, 10)
	stroke(frame, COLORS.Gold, 1, 0.68)
	local lower = string.lower(labelText)
	local iconVariant = lower:find("coin") and "coin" or (lower:find("character") and "mascot" or "medal")
	local icon = makeViewport(frame, "3D " .. labelText .. " Record Icon", UDim2.fromOffset(40, 40), iconVariant, false)
	icon.Position = UDim2.fromOffset(4, 4)
	icon.BackgroundTransparency = 1
	local left = text(frame, labelText, 11, COLORS.Muted, Enum.Font.GothamBold)
	left.Position = UDim2.fromOffset(52, 0)
	left.Size = UDim2.new(0.58, -56, 1, 0)
	local right = text(frame, valueText, 14, COLORS.Gold, Enum.Font.GothamBlack, Enum.TextXAlignment.Right)
	right.Position = UDim2.new(0.60, 0, 0, 0)
	right.Size = UDim2.new(0.40, -10, 1, 0)
	return frame
end

local function addHeroCard()
	local card = Instance.new("Frame")
	card.Name = "ChocolateHeroCard"
	card.Size = UDim2.new(1, -4, 0, 166)
	card.BackgroundColor3 = COLORS.Cocoa2
	card.BorderSizePixel = 0
	card.Parent = body
	corner(card, 16)
	stroke(card, COLORS.Gold, 1.6, 0.12)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(125, 69, 91)),
		ColorSequenceKeypoint.new(0.48, Color3.fromRGB(81, 68, 111)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(43, 25, 29)),
	})
	gradient.Rotation = 12
	gradient.Parent = card

	local heroTitle = text(card, "WELCOME TO\nCHOCO CHAOS", 19, COLORS.Gold, Enum.Font.GothamBlack)
	heroTitle.Position = UDim2.fromOffset(15, 18)
	heroTitle.Size = UDim2.new(0.57, -18, 0, 58)
	heroTitle.TextYAlignment = Enum.TextYAlignment.Top
	local caption = text(card, "A CHOCOLATE TOWN\nBUILT FOR BIG ADVENTURES", 10, COLORS.Cream, Enum.Font.GothamBold)
	caption.Position = UDim2.fromOffset(16, 82)
	caption.Size = UDim2.new(0.58, -20, 0, 36)
	caption.TextYAlignment = Enum.TextYAlignment.Top
	local badge = text(card, "✦  CANDY-COATED SURVIVAL", 9, COLORS.Mint, Enum.Font.GothamBlack)
	badge.Position = UDim2.fromOffset(16, 133)
	badge.Size = UDim2.new(0.62, -18, 0, 20)

	local heroPreview = makeViewport(card, "3D Choco Town Mascot", UDim2.fromOffset(142, 142), "mascot", true)
	heroPreview.AnchorPoint = Vector2.new(1, 0.5)
	heroPreview.Position = UDim2.new(1, -9, 0.5, 0)
	heroPreview.BackgroundTransparency = 0.22
	return card
end

local function addFeaturedGallery()
	local gallery = Instance.new("Frame")
	gallery.Name = "3D Chocolate Showcase"
	gallery.Size = UDim2.new(1, -4, 0, 118)
	gallery.BackgroundColor3 = COLORS.Cocoa2
	gallery.BorderSizePixel = 0
	gallery.Parent = body
	corner(gallery, 13)
	stroke(gallery, COLORS.Gold, 1.1, 0.3)
	local items = {
		{"Classic Bonbon", "bonbon"},
		{"Choco Coin", "coin"},
		{"Caramel Medal", "medal"},
		{"Chocoman", "mascot"},
	}
	for index, item in ipairs(items) do
		local holder = Instance.new("Frame")
		holder.Name = item[1]
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.new(0.25, -5, 1, -8)
		holder.Position = UDim2.new((index - 1) * 0.25, 5, 0, 4)
		holder.Parent = gallery
		local preview = makeViewport(holder, "3D " .. item[1], UDim2.new(1, -6, 0, 78), item[2], false)
		preview.Position = UDim2.fromOffset(3, 0)
		preview.BackgroundTransparency = 0.1
		local label = text(holder, item[1], 9, COLORS.Cream, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		label.Position = UDim2.new(0, 0, 0, 80)
		label.Size = UDim2.new(1, 0, 0, 22)
	end
	return gallery
end

local openPage

local function openHome()
	showPage("Home", "WELCOME TO THE CHOCOLATE TOWN")
	addHeading("YOUR LOBBY")
	addHeroCard()
	addParagraph("Explore the chocolate bakery, visit the Character Shop, and check your records. Daily rewards are currently paused. Join a team using the four physical game pads in the plaza.", 78)
	addHeading("HOW TO PLAY")
	addParagraph("Walk onto a Solo, Duo, Trio, or Squad pad to join its queue. Use LEAVE QUEUE on the on-screen queue panel to step out. The party host chooses the difficulty on the queue panel.", 70)
	addRow("CHOCOLATE BAKERY", "Browse the 100 chocolate designs.", "OPEN COLLECTION", function() openPage("Collection") end)
	addRow("DAILY REWARDS", "Daily rewards are currently paused.", "VIEW STATUS", function() openPage("DailySpin") end)
	addRow("PLAYER RECORD", "Your saved coins and lifetime records.", "VIEW RECORD", function() openPage("Records") end)
	addRow("GLOBAL LEADERBOARDS", "Top players across all servers.", "VIEW RANKINGS", function() openPage("Leaderboard") end)
	addRow("SETTINGS", "Master audio and interface preferences.", "SETTINGS", function() openPage("Settings") end)
end

openPage = function(name)
	if name == "Home" then return openHome() end
	if name == "Records" then
		showPage(name, "PLAYER RECORD")
		addParagraph("Loading your profile and lifetime records…", 48)
		local ok, profile, message = pcall(function()
			return remotes:WaitForChild("GetLobbyProfile"):InvokeServer()
		end)
		clearBody()
		if not ok or type(profile) ~= "table" then
			addParagraph(message or "Your profile could not be loaded. Try again shortly.", 58)
			return
		end
		addHeading((profile.DisplayName or profile.Username or "PLAYER") .. "  •  @" .. tostring(profile.Username or "player"))
		addProfileStat("CHOCO COINS", tostring(profile.ChocoCoins or 0))
		addProfileStat("BEST DAYS SURVIVED", tostring(profile.BestDaysSurvived or 0))
		local lifetimeZombies = tonumber(profile.LifetimeZombiesKilled)
		local lifetimeCoins = tonumber(profile.LifetimeChocoCoinsEarned)
		addProfileStat("LIFETIME ZOMBIES DEFEATED", lifetimeZombies and lifetimeZombies >= 0 and tostring(lifetimeZombies) or "Not available yet")
		addProfileStat("LIFETIME CHOCO COINS EARNED", lifetimeCoins and lifetimeCoins >= 0 and tostring(lifetimeCoins) or "Not available yet")
		addProfileStat("SELECTED CHARACTER", tostring(profile.SelectedCharacter or "Default Avatar"))
		addParagraph("Your permanent profile saves Choco Coins, purchased characters, and best days survived. Match-only cash, resources, and inventory reset after a match.", 56)
		return
	end
	if name == "Leaderboard" then
		showPage(name, "GLOBAL LEADERBOARDS")
		local definitions = {
			{Key = "DaysSurvived", Label = "DAYS SURVIVED"},
			{Key = "ZombiesKilled", Label = "ZOMBIES DEFEATED"},
			{Key = "ChocoCoinsEarned", Label = "COINS EARNED"},
		}
		local results = Instance.new("Frame")
		results.Name = "LeaderboardResults"
		results.Size = UDim2.new(1, -4, 0, 300)
		results.BackgroundColor3 = COLORS.Panel2
		results.BorderSizePixel = 0
		results.Parent = body
		results.LayoutOrder = 2
		corner(results, 10)
		local selectedKey = "DaysSurvived"
		local function renderBoard(key)
			selectedKey = key
			for _, child in ipairs(results:GetChildren()) do child:Destroy() end
			local loading = text(results, "Loading global rankings…", 13, COLORS.Muted)
			loading.Position = UDim2.fromOffset(12, 8)
			loading.Size = UDim2.new(1, -24, 0, 28)
			task.spawn(function()
				local ok, entries, message = pcall(function()
					return remotes:WaitForChild("GetLeaderboard"):InvokeServer(key)
				end)
				if not results.Parent or selectedKey ~= key then return end
				for _, child in ipairs(results:GetChildren()) do child:Destroy() end
				if not ok or type(entries) ~= "table" then
					local errorLabel = text(results, message or "Leaderboard is temporarily unavailable.", 13, COLORS.Cream)
					errorLabel.Position = UDim2.fromOffset(12, 12)
					errorLabel.Size = UDim2.new(1, -24, 0, 44)
					return
				end
				if #entries == 0 then
					local empty = text(results, "No global scores have been recorded yet.", 13, COLORS.Muted)
					empty.Position = UDim2.fromOffset(12, 12)
					empty.Size = UDim2.new(1, -24, 0, 44)
					return
				end
				local scroll = Instance.new("ScrollingFrame")
				scroll.Name = "RankRows"
				scroll.Position = UDim2.fromOffset(8, 8)
				scroll.Size = UDim2.new(1, -16, 1, -16)
				scroll.BackgroundTransparency = 1
				scroll.BorderSizePixel = 0
				scroll.ScrollBarThickness = 4
				scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
				scroll.CanvasSize = UDim2.new()
				scroll.Parent = results
				local layout = Instance.new("UIListLayout")
				layout.Padding = UDim.new(0, 5)
				layout.Parent = scroll
				for _, entry in ipairs(entries) do
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, -4, 0, 32)
					row.BackgroundColor3 = COLORS.Cocoa
					row.BorderSizePixel = 0
					row.Parent = scroll
					corner(row, 8)
					local medal = makeViewport(row, "3D Rank Medal", UDim2.fromOffset(26, 26), "medal", false)
					medal.Position = UDim2.fromOffset(3, 3)
					medal.BackgroundTransparency = 1
					local rank = text(row, "#" .. tostring(entry.Rank), 11, COLORS.Gold, Enum.Font.GothamBlack)
					rank.Position = UDim2.fromOffset(32, 0)
					rank.Size = UDim2.fromOffset(38, 32)
					local playerName = text(row, tostring(entry.Name), 11, COLORS.Cream, Enum.Font.GothamMedium)
					playerName.Position = UDim2.fromOffset(72, 0)
					playerName.Size = UDim2.new(1, -166, 1, 0)
					playerName.TextTruncate = Enum.TextTruncate.AtEnd
					local score = text(row, tostring(entry.Value), 12, COLORS.Gold, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
					score.Position = UDim2.new(1, -88, 0, 0)
					score.Size = UDim2.fromOffset(78, 30)
				end
			end)
		end
		local categories = Instance.new("Frame")
		categories.Name = "LeaderboardCategories"
		categories.Size = UDim2.new(1, -4, 0, 40)
		categories.BackgroundTransparency = 1
		categories.Parent = body
		categories.LayoutOrder = 1
		local categoryLayout = Instance.new("UIListLayout")
		categoryLayout.FillDirection = Enum.FillDirection.Horizontal
		categoryLayout.Padding = UDim.new(0, 6)
		categoryLayout.Parent = categories
		for index, definition in ipairs(definitions) do
			local categoryButton = button(categories, definition.Label, 38)
			categoryButton.Size = UDim2.new(1 / #definitions, -4, 1, 0)
			categoryButton.TextSize = 10
			categoryButton.LayoutOrder = index
			categoryButton.Activated:Connect(function() renderBoard(definition.Key) end)
		end
		renderBoard("DaysSurvived")
		return
	end
	if name == "Characters" then
		showPage(name, "CHARACTER SHOP")
		addParagraph("Unlock and select your chocolate-town character. A purchase is only enabled once a price and a matching character rig have been configured.", 66)
		local ok, catalog = pcall(function()
			return remotes:WaitForChild("GetCharacterCatalog"):InvokeServer()
		end)
		if not ok or type(catalog) ~= "table" then
			addParagraph("Character Shop is temporarily unavailable.", 48)
			return
		end
		for _, item in ipairs(catalog) do
			local detail = item.Owned and "OWNED • Select this character" or (item.Price and (tostring(item.Price) .. " Choco Coins") or "Price not configured yet")
			local action = item.Owned and "SELECT" or (item.Available and item.Price and "BUY" or "LOCKED")
			local rowButton = addRow(item.Name or item.Id, detail, action, function()
				local endpoint = item.Owned and "SelectCharacter" or "PurchaseCharacter"
				local success, accepted, message = pcall(function()
					return remotes:WaitForChild(endpoint):InvokeServer(item.Id)
				end)
				local resultMessage = success and (message or (accepted and "Done" or "That action is unavailable.")) or "Shop connection failed."
				openPage("Characters")
				addParagraph(resultMessage, 46)
				updateCoinBalance()
			end)
			if action == "LOCKED" then
				rowButton.Active = false
				rowButton.TextTransparency = 0.4
			end
		end
		return
	end
	if name == "DailySpin" then
		showPage(name, "CHOCOLATE PRIZE WHEEL")
		addParagraph("Daily Spin is temporarily paused. Permanent Choco Coins are awarded only at match end, and no non-currency wheel reward has been approved yet.", 88)
		if #DailySpinConfig.Rewards == 0 then
			addParagraph("There are no active daily rewards right now. Permanent Choco Coins are earned through completed matches.", 62)
			return
		end

		local wheelCard = Instance.new("Frame")
		wheelCard.Size = UDim2.new(1, -4, 0, 244)
		wheelCard.BackgroundColor3 = COLORS.Cocoa2
		wheelCard.BorderSizePixel = 0
		wheelCard.Parent = body
		corner(wheelCard, 14)
		stroke(wheelCard, COLORS.Gold, 1.2, 0.2)

		local pointer = text(wheelCard, "▼", 23, COLORS.Cream, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		pointer.Position = UDim2.new(0.5, -14, 0, 2)
		pointer.Size = UDim2.fromOffset(28, 28)

		local wheel, wheelState = makeViewport(
			wheelCard,
			"3D Chocolate Reward Wheel",
			UDim2.fromOffset(180, 180),
			"wheel",
			false
		)
		wheel.AnchorPoint = Vector2.new(0.5, 0.5)
		wheel.Position = UDim2.new(0.5, 0, 0.5, 0)
		wheel.BackgroundTransparency = 1
		wheel.ZIndex = 3

		local rewardAmounts = {}
		for _, reward in ipairs(DailySpinConfig.Rewards) do
			table.insert(rewardAmounts, tostring(reward.Amount))
		end
		local rewardSummary = text(wheelCard, #rewardAmounts > 0 and (table.concat(rewardAmounts, "  •  ") .. " REWARDS") or "REWARDS NOT CONFIGURED", 9, COLORS.Muted, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		rewardSummary.AnchorPoint = Vector2.new(0.5, 1)
		rewardSummary.Position = UDim2.new(0.5, 0, 1, -5)
		rewardSummary.Size = UDim2.new(1, -16, 0, 24)

		local status = addParagraph("Checking your free spin…", 42)
		local statusLabel = status:FindFirstChildWhichIsA("TextLabel")
		local spinButton = button(body, "SPIN — FREE", 46, COLORS.Caramel)
		if #DailySpinConfig.Rewards == 0 then
			if statusLabel then statusLabel.Text = "PAUSED • WAITING FOR AN APPROVED NON-CURRENCY REWARD." end
			spinButton.Text = "COMING SOON"
			spinButton.Active = false
			spinButton.TextTransparency = 0.35
			return
		end
		spinButton.Activated:Connect(function()
			if spinning then return end
			spinning = true
			spinButton.Active = false
			spinButton.Text = "SPINNING…"
			if statusLabel then statusLabel.Text = "The chocolate wheel is spinning…" end

			local ok, accepted, message, rewardId, rewardIndex = pcall(function()
				return remotes:WaitForChild("SpinDailyReward"):InvokeServer()
			end)
			if ok and accepted then
				local count = #DailySpinConfig.Rewards
				local target = ((count - ((rewardIndex or 1) - 1)) % count) * (360 / count)
				local current = wheelState.Rotation.Value
				local delta = (target - (current % 360)) % 360
				wheelState.Animating = true
				local tween = TweenService:Create(wheelState.Rotation,
					TweenInfo.new(4.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
					{Value = current + 360 * 5 + delta}
				)
				tween:Play()
				tween.Completed:Wait()
				wheelState.Animating = false
				local chosen
				for _, reward in ipairs(DailySpinConfig.Rewards) do if reward.Id == rewardId then chosen = reward break end end
				if statusLabel then statusLabel.Text = chosen and ("YOU WON: " .. chosen.Name .. "!") or (message or "Reward unlocked!") end
			else
				if statusLabel then statusLabel.Text = ok and (message or "The spin could not be completed.") or "Daily Spin could not connect." end
			end
			spinning = false
			if ok and accepted then
				spinButton.Text = "SPIN USED • 24H COOLDOWN"
				spinButton.Active = false
			else
				spinButton.Text = "TRY AGAIN"
				spinButton.Active = true
			end
		end)

		local statusOk, spinState, spinMessage = pcall(function()
			return remotes:WaitForChild("GetDailySpinStatus"):InvokeServer()
		end)
		if statusLabel then
			if statusOk and type(spinState) == "table" then
				if spinState.Ready then
					statusLabel.Text = "READY • FREE SPIN AVAILABLE"
					spinButton.Active = true
					spinButton.Text = "SPIN — FREE"
				else
					local remaining = math.max(0, tonumber(spinState.RemainingSeconds) or 0)
					local hours = math.floor(remaining / 3600)
					local minutes = math.floor((remaining % 3600) / 60)
					statusLabel.Text = string.format("NEXT FREE SPIN IN %02d H %02d M", hours, minutes)
					spinButton.Active = false
					spinButton.Text = "SPIN USED"
				end
			else
				statusLabel.Text = spinMessage or "Spin status unavailable."
			end
		end
		return
	end
	if name == "Collection" then
		showPage(name, "CHOCOLATE COLLECTION")
		addParagraph("Browse every chocolate design with a live 3D miniature. Ten models are loaded per page so the catalogue stays smooth on touch devices and gamepads.", 68)
		addFeaturedGallery()

		local pageSize = 10
		local pageIndex = 1
		local filterText = ""

		local searchCard = Instance.new("Frame")
		searchCard.Name = "ChocolateCatalogueSearch"
		searchCard.Size = UDim2.new(1, -4, 0, 44)
		searchCard.BackgroundColor3 = COLORS.Panel2
		searchCard.BorderSizePixel = 0
		searchCard.Parent = body
		corner(searchCard, 11)
		stroke(searchCard, COLORS.Blue, 1.2, 0.28)
		local searchIcon = text(searchCard, "⌕", 27, COLORS.Lemon, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		searchIcon.Position = UDim2.fromOffset(4, 0)
		searchIcon.Size = UDim2.fromOffset(38, 44)
		local searchBox = Instance.new("TextBox")
		searchBox.Name = "TreatSearchBox"
		searchBox.Position = UDim2.fromOffset(42, 5)
		searchBox.Size = UDim2.new(1, -50, 1, -10)
		searchBox.BackgroundColor3 = COLORS.Cocoa
		searchBox.BorderSizePixel = 0
		searchBox.ClearTextOnFocus = false
		searchBox.Text = ""
		searchBox.PlaceholderText = "Find a chocolate..."
		searchBox.PlaceholderColor3 = COLORS.Muted
		searchBox.TextColor3 = COLORS.Cream
		searchBox.Font = Enum.Font.GothamMedium
		searchBox.TextSize = 12
		searchBox.TextXAlignment = Enum.TextXAlignment.Left
		searchBox.TextTruncate = Enum.TextTruncate.AtEnd
		searchBox.Active = true
		searchBox.Selectable = true
		searchBox.Parent = searchCard
		corner(searchBox, 8)
		stroke(searchBox, COLORS.Gold, 1, 0.55)

		local controls = Instance.new("Frame")
		controls.Name = "ChocolateCataloguePageControls"
		controls.Size = UDim2.new(1, -4, 0, 44)
		controls.BackgroundTransparency = 1
		controls.Parent = body

		local previousButton = button(controls, "‹  PREV", 38, COLORS.Blue)
		previousButton.Size = UDim2.fromOffset(86, 38)
		previousButton.Position = UDim2.fromOffset(0, 3)
		local nextButton = button(controls, "NEXT  ›", 38, COLORS.Pink)
		nextButton.AnchorPoint = Vector2.new(1, 0)
		nextButton.Size = UDim2.fromOffset(86, 38)
		nextButton.Position = UDim2.new(1, 0, 0, 3)
		local pageLabel = text(controls, "", 10, COLORS.Gold, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		pageLabel.Position = UDim2.new(0, 92, 0, 0)
		pageLabel.Size = UDim2.new(1, -184, 1, 0)
		pageLabel.TextSize = 8

		local collectionList = Instance.new("Frame")
		collectionList.Name = "3D Chocolate Catalogue Rows"
		collectionList.Size = UDim2.new(1, -4, 0, 0)
		collectionList.AutomaticSize = Enum.AutomaticSize.Y
		collectionList.BackgroundTransparency = 1
		collectionList.Parent = body

		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = UDim.new(0, 7)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = collectionList

		local previewTypes = {"bar", "truffle", "wafer", "bonbon", "heart", "cup"}
		local function getFilteredItems()
			local filtered = {}
			for sourceIndex, item in ipairs(ChocolateCatalog.Chocolates) do
				local searchable = string.lower(tostring(item.Name or "") .. " " .. tostring(item.Id or ""))
				if filterText == "" or string.find(searchable, filterText, 1, true) then
					table.insert(filtered, {Item = item, SourceIndex = sourceIndex})
				end
			end
			return filtered
		end

		local function renderCollectionPage()
			for _, child in ipairs(collectionList:GetChildren()) do
				if child ~= listLayout then child:Destroy() end
			end

			local filteredItems = getFilteredItems()
			local pageCount = math.max(1, math.ceil(#filteredItems / pageSize))
			pageIndex = math.clamp(pageIndex, 1, pageCount)
			local firstIndex = (pageIndex - 1) * pageSize + 1
			local lastIndex = math.min(#filteredItems, firstIndex + pageSize - 1)
			for matchIndex = firstIndex, lastIndex do
				local entry = filteredItems[matchIndex]
				local item = entry.Item
				local variant = previewTypes[(entry.SourceIndex - 1) % #previewTypes + 1]
				local row = addRow(
					string.format("%03d  •  %s", entry.SourceIndex, item.Name),
					"3D model preview  •  " .. item.Id,
					nil,
					nil,
					variant,
					collectionList
				)
				row.LayoutOrder = matchIndex
			end

			if #filteredItems == 0 then
				local empty = text(collectionList, "No treats found. Try another name!", 12, COLORS.Muted, Enum.Font.GothamBold)
				empty.Size = UDim2.new(1, -8, 0, 50)
			end
			pageLabel.Text = string.format("%d/%d  •  %d TREATS", pageIndex, pageCount, #filteredItems)
			previousButton.Active = pageIndex > 1
			previousButton.TextTransparency = pageIndex > 1 and 0 or 0.48
			nextButton.Active = pageIndex < pageCount
			nextButton.TextTransparency = pageIndex < pageCount and 0 or 0.48
		end

		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			filterText = string.lower(string.gsub(searchBox.Text, "^%s*(.-)%s*$", "%1"))
			pageIndex = 1
			renderCollectionPage()
		end)
		previousButton.Activated:Connect(function()
			if pageIndex > 1 then
				pageIndex -= 1
				renderCollectionPage()
			end
		end)
		nextButton.Activated:Connect(function()
			local pageCount = math.max(1, math.ceil(#getFilteredItems() / pageSize))
			if pageIndex < pageCount then
				pageIndex += 1
				renderCollectionPage()
			end
		end)
		renderCollectionPage()
		return
	end
	if name == "Inventory" then
		showPage(name, "PLAYER INVENTORY")
		addParagraph("Lobby ownership and temporary match inventory stay separate. These are the items currently carried by your character.", 64)
		addHeading("CONSUMABLES")
		local consumableCount = 0
		local items = {}
		for itemId, definition in pairs(ConsumableConfig.Items) do
			local count = math.max(0, tonumber(player:GetAttribute("Consumable_" .. itemId)) or 0)
			if count > 0 then table.insert(items, {Id = itemId, Name = definition.Name or itemId, Count = count}) end
		end
		table.sort(items, function(a, b) return a.Name < b.Name end)
		for _, item in ipairs(items) do
			consumableCount += 1
			local lower = string.lower(item.Id)
			local variant = (lower:find("potion") or lower:find("boost")) and "potion" or "medical"
			addRow(item.Name, "Current match supply  •  × " .. tostring(item.Count), nil, nil, variant)
		end
		if consumableCount == 0 then addParagraph("No consumables are currently carried.", 48) end

		addHeading("CARRIED TOOLS")
		local toolNames = {}
		local function collectTools(container)
			if not container then return end
			for _, child in ipairs(container:GetChildren()) do
				if child:IsA("Tool") then
					table.insert(toolNames, child:GetAttribute("DisplayName") or child.Name)
				end
			end
		end
		collectTools(player:FindFirstChildOfClass("Backpack"))
		collectTools(player.Character)
		table.sort(toolNames)
		if #toolNames == 0 then
			addParagraph("No tools are currently equipped or carried.", 48)
		else
			for _, toolName in ipairs(toolNames) do
				addRow(toolName, "Currently carried in this match", nil, nil, "candywand")
			end
		end
		return
	end
	if name == "Settings" then
		showPage(name, "SETTINGS")
		addHeading("AUDIO")
		local audio = button(body, "", 46)
		local audioIcon = makeViewport(audio, "3D Audio Setting Bonbon", UDim2.fromOffset(34, 34), "bonbon", false)
		audioIcon.Position = UDim2.fromOffset(7, 6)
		audioIcon.BackgroundTransparency = 1
		local audioCaption = text(audio, "MASTER AUDIO: ON", 13, COLORS.Cream, Enum.Font.GothamBlack)
		audioCaption.Position = UDim2.fromOffset(50, 0)
		audioCaption.Size = UDim2.new(1, -58, 1, 0)
		audio.Activated:Connect(function()
			soundEnabled = not soundEnabled
			SoundService.Volume = soundEnabled and originalVolume or 0
			audioCaption.Text = soundEnabled and "MASTER AUDIO: ON" or "MASTER AUDIO: OFF"
		end)
		addParagraph("Audio setting applies locally on this device. More interface preferences can be added here later.", 54)
		return
	end
	openHome()
end

local navItems = {
	{"HOME", "Home"},
	{"RECORD", "Records"},
	{"RANKINGS", "Leaderboard"},
	{"SHOP", "Characters"},
	{"REWARDS", "DailySpin"},
	{"CHOCOLATE", "Collection"},
	{"INVENTORY", "Inventory"},
	{"SETTINGS", "Settings"},
}
local navAccentColors = {
	Home = Color3.fromRGB(126, 73, 88),
	Records = Color3.fromRGB(72, 88, 129),
	Leaderboard = Color3.fromRGB(61, 105, 91),
	Characters = Color3.fromRGB(135, 82, 62),
	DailySpin = Color3.fromRGB(108, 72, 130),
	Collection = Color3.fromRGB(139, 78, 97),
	Inventory = Color3.fromRGB(61, 100, 119),
	Settings = Color3.fromRGB(91, 76, 104),
}
for index, item in ipairs(navItems) do
	local navButton = button(tabs, "", 46, navAccentColors[item[2]] or COLORS.Cocoa3)
	navButton.Name = item[2] .. "Tab"
	navButton.LayoutOrder = index
	navButton.Size = UDim2.fromOffset(112, 46)
	navButton.Text = ""
	local variant = "bonbon"
	if item[2] == "Records" or item[2] == "Leaderboard" then variant = "medal"
	elseif item[2] == "Characters" then variant = "mascot"
	elseif item[2] == "DailySpin" then variant = "medal"
	elseif item[2] == "Collection" then variant = "bonbon"
	elseif item[2] == "Inventory" then variant = "coin"
	elseif item[2] == "Settings" then variant = "golem" end
	local icon = makeViewport(navButton, "3D " .. item[2] .. " Icon", UDim2.fromOffset(27, 25), variant, false)
	icon.AnchorPoint = Vector2.new(0.5, 0)
	icon.Position = UDim2.new(0.5, 0, 0, 1)
	icon.ZIndex = navButton.ZIndex + 1
	icon.BackgroundTransparency = 1
	local label = text(navButton, item[1], 9, COLORS.Cream, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
	label.Position = UDim2.new(0, 2, 0, 26)
	label.Size = UDim2.new(1, -4, 0, 16)
	label.ZIndex = navButton.ZIndex + 1
	local selectedLine = Instance.new("Frame")
	selectedLine.Name = "SelectedCandyTabLine"
	selectedLine.AnchorPoint = Vector2.new(0.5, 1)
	selectedLine.Position = UDim2.new(0.5, 0, 1, -2)
	selectedLine.Size = UDim2.new(0.46, 0, 0, 3)
	selectedLine.BackgroundColor3 = ({COLORS.Lemon, COLORS.Blue, COLORS.Mint, COLORS.Pink, COLORS.Purple, COLORS.Gold, COLORS.Blue, COLORS.Mint})[index]
	selectedLine.BorderSizePixel = 0
	selectedLine.Visible = false
	selectedLine.ZIndex = navButton.ZIndex + 1
	selectedLine.Parent = navButton
	corner(selectedLine, 2)
	navIndicators[item[2]] = selectedLine
	navButton.Activated:Connect(function() openPage(item[2]) end)
	buttonsByName[item[2]] = navButton
end

local openPanelEvent = remotes:WaitForChild("OpenLobbyPanel")
openPanelEvent.OnClientEvent:Connect(function(pageName)
	if type(pageName) == "string" and buttonsByName[pageName] then
		openPage(pageName)
	end
end)

local function updateScale()
	local camera = workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	local compact = viewport.X < 520
	-- The layout is percentage-based, so keep mobile controls close to full size
	-- instead of shrinking the entire interface to an unusable 58 percent.
	scale.Scale = math.clamp(math.min(viewport.X / 760, viewport.Y / 700), 0.86, 1)
	top.Size = UDim2.new(1, compact and -18 or -32, 0, 56)
	tabs.Position = UDim2.new(0, compact and 9 or 16, 0, 84)
	tabs.Size = UDim2.new(1, compact and -18 or -32, 0, 50)
	coinPill.Size = UDim2.fromOffset(compact and 120 or 178, 38)
	coinText.TextSize = compact and 10 or 12
	coinText.TextWrapped = false
	brand.TextSize = compact and 13 or 19
	brand.TextWrapped = false
	brand.TextTruncate = Enum.TextTruncate.AtEnd
	brand.Size = UDim2.new(1, -(coinPill.Size.X.Offset + (compact and 82 or 240)), 1, 0)
	tagline.Size = brand.Size
	tagline.Visible = not compact
	panel.Size = compact and UDim2.new(0.94, 0, 0.74, 0) or UDim2.new(0.88, 0, 0.68, 0)
	sizeConstraint.MinSize = compact and Vector2.new(270, 260) or Vector2.new(290, 270)
	updateCoinBalance()
end
local viewportConnection
local cameraConnection
local function bindCamera()
	if viewportConnection then
		viewportConnection:Disconnect()
		viewportConnection = nil
	end
	local camera = workspace.CurrentCamera
	if camera then
		updateScale()
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end
end
bindCamera()
cameraConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)

local function focusFirst()
	if not panel.Visible then
		GuiService.SelectedObject = tabs:FindFirstChildWhichIsA("TextButton")
		return
	end
	local focusable = {}
	for _, item in ipairs(body:GetDescendants()) do
		if (item:IsA("TextButton") or item:IsA("TextBox")) and item.Active and item.Visible then table.insert(focusable, item) end
	end
	local first = focusable[1] or close
	close.NextSelectionDown = first
	for index, item in ipairs(focusable) do
		item.NextSelectionUp = index == 1 and close or focusable[index - 1]
		item.NextSelectionDown = focusable[index + 1] or close
	end
	GuiService.SelectedObject = first
end

UserInputService.LastInputTypeChanged:Connect(function(inputType)
	if inputType.Name:find("Gamepad") then
		task.defer(focusFirst)
	end
end)
UserInputService.GamepadConnected:Connect(function()
	task.defer(focusFirst)
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
		if panel.Visible then closePage() end
	end
end)
panel:GetPropertyChangedSignal("Visible"):Connect(function()
	if panel.Visible then task.defer(focusFirst) end
end)

local function updateLobbyVisibility()
	local inMatch = player:GetAttribute("InChocoMatch") == true
	top.Visible = not inMatch
	tabs.Visible = not inMatch
	if inMatch then closePage() end
end
player:GetAttributeChangedSignal("InChocoMatch"):Connect(updateLobbyVisibility)
updateLobbyVisibility()

local function linkTabFocus()
	local navButtons = {}
	for _, item in ipairs(tabs:GetChildren()) do
		if item:IsA("TextButton") then table.insert(navButtons, item) end
	end
	table.sort(navButtons, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	for index, navButton in ipairs(navButtons) do
		navButton.NextSelectionLeft = navButtons[index > 1 and index - 1 or #navButtons]
		navButton.NextSelectionRight = navButtons[index < #navButtons and index + 1 or 1]
	end
end
linkTabFocus()

openHome()
panel.Visible = false

gui.Destroying:Connect(function()
	if viewportConnection then viewportConnection:Disconnect() end
	if cameraConnection then cameraConnection:Disconnect() end
end)

return gui
