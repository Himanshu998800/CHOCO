-- Shared lightweight chocolate UI styling and static 3D ViewportFrame miniatures.
-- Safe for client LocalScripts; preview models are local, anchored and non-interactive.
local TweenService = game:GetService("TweenService")

local UI = {}

UI.Colors = table.freeze({
	Cocoa = Color3.fromRGB(48, 28, 27),
	Cocoa2 = Color3.fromRGB(68, 39, 34),
	Cocoa3 = Color3.fromRGB(91, 53, 42),
	Cream = Color3.fromRGB(255, 239, 210),
	Gold = Color3.fromRGB(239, 185, 91),
	Caramel = Color3.fromRGB(190, 111, 59),
	Pink = Color3.fromRGB(255, 115, 161),
	Mint = Color3.fromRGB(112, 222, 181),
	Blue = Color3.fromRGB(117, 199, 255),
	Purple = Color3.fromRGB(185, 155, 255),
	Lemon = Color3.fromRGB(255, 229, 120),
	Muted = Color3.fromRGB(218, 193, 181),
})

local function addCorner(parent, radius)
	local item = Instance.new("UICorner")
	item.CornerRadius = UDim.new(0, radius)
	item.Parent = parent
	return item
end

local function addStroke(parent, color, thickness, transparency)
	local item = Instance.new("UIStroke")
	item.Color = color
	item.Thickness = thickness or 1
	item.Transparency = transparency or 0
	item.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	item.Parent = parent
	return item
end

function UI.DecoratePanel(frame, radius)
	frame.BorderSizePixel = 0
	addCorner(frame, radius or 16)
	addStroke(frame, UI.Colors.Gold, 1.8, 0.12)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(104, 61, 45)),
		ColorSequenceKeypoint.new(0.48, UI.Colors.Cocoa2),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 25, 26)),
	})
	gradient.Rotation = 90
	gradient.Parent = frame
	return frame
end

function UI.DecorateButton(button, baseColor, accentColor)
	local base = baseColor or UI.Colors.Cocoa3
	button.AutoButtonColor = false
	button.BackgroundColor3 = base
	button.BorderSizePixel = 0
	button.Active = true
	button.Selectable = true
	addCorner(button, 10)
	local outline = addStroke(button, accentColor or UI.Colors.Gold, 1.25, 0.18)

	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(base:Lerp(UI.Colors.Cream, 0.11), base:Lerp(UI.Colors.Cocoa, 0.12))
	gradient.Rotation = 90
	gradient.Parent = button

	local upperGlaze = Instance.new("Frame")
	upperGlaze.Name = "ChocolateGlazeHighlight"
	upperGlaze.Position = UDim2.fromOffset(7, 4)
	upperGlaze.Size = UDim2.new(1, -14, 0, 2)
	upperGlaze.BackgroundColor3 = UI.Colors.Cream
	upperGlaze.BackgroundTransparency = 0.5
	upperGlaze.BorderSizePixel = 0
	upperGlaze.Parent = button
	addCorner(upperGlaze, 2)

	local lowerCaramel = Instance.new("Frame")
	lowerCaramel.Name = "CaramelBevel"
	lowerCaramel.AnchorPoint = Vector2.new(0, 1)
	lowerCaramel.Position = UDim2.new(0, 7, 1, -4)
	lowerCaramel.Size = UDim2.new(1, -14, 0, 2)
	lowerCaramel.BackgroundColor3 = UI.Colors.Caramel
	lowerCaramel.BackgroundTransparency = 0.2
	lowerCaramel.BorderSizePixel = 0
	lowerCaramel.Parent = button
	addCorner(lowerCaramel, 2)

	local scale = Instance.new("UIScale")
	scale.Parent = button
	local hoverColor = base:Lerp(UI.Colors.Gold, 0.18)
	local function setHighlighted(highlighted)
		TweenService:Create(button, TweenInfo.new(0.12), {BackgroundColor3 = highlighted and hoverColor or base}):Play()
		TweenService:Create(scale, TweenInfo.new(0.12), {Scale = highlighted and 1.035 or 1}):Play()
		TweenService:Create(outline, TweenInfo.new(0.12), {
			Color = highlighted and UI.Colors.Lemon or (accentColor or UI.Colors.Gold),
			Thickness = highlighted and 2.1 or 1.25,
			Transparency = highlighted and 0.02 or 0.18,
		}):Play()
	end
	button.MouseEnter:Connect(function() setHighlighted(true) end)
	button.MouseLeave:Connect(function() setHighlighted(false) end)
	button.SelectionGained:Connect(function() setHighlighted(true) end)
	button.SelectionLost:Connect(function() setHighlighted(false) end)
	button.Activated:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.07), {Scale = 0.97}):Play()
		task.delay(0.08, function()
			if scale.Parent then
				TweenService:Create(scale, TweenInfo.new(0.1), {Scale = 1}):Play()
			end
		end)
	end)
	return button
end

local function makePart(parent, name, size, cf, color, material, shape)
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

function UI.CreateIcon(parent, name, size, variant)
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = name or "3D Chocolate Icon"
	viewport.Size = size or UDim2.fromOffset(48, 48)
	viewport.BackgroundColor3 = UI.Colors.Cocoa2
	viewport.BackgroundTransparency = 0.12
	viewport.BorderSizePixel = 0
	viewport.Ambient = Color3.fromRGB(190, 172, 151)
	viewport.LightColor = Color3.fromRGB(255, 237, 206)
	viewport.LightDirection = Vector3.new(-1, -1, -2)
	viewport.Parent = parent
	addCorner(viewport, 10)
	addStroke(viewport, UI.Colors.Gold, 1.0, 0.28)

	local world = Instance.new("WorldModel")
	world.Name = "ChocolateIconWorld"
	world.Parent = viewport
	local model = Instance.new("Model")
	model.Name = tostring(variant or "bonbon") .. " Icon"
	model.Parent = world

	local function part(partName, partSize, position, color, shape, material, yaw)
		local cf = CFrame.new(position)
		if yaw then cf *= CFrame.Angles(0, yaw, 0) end
		return makePart(model, partName, partSize, cf, color, material, shape)
	end

	local cocoa = Color3.fromRGB(69, 37, 30)
	local milk = Color3.fromRGB(137, 80, 52)
	local caramel = Color3.fromRGB(217, 146, 67)
	local cream = Color3.fromRGB(255, 231, 191)
	local accent = UI.Colors.Pink
	local kind = tostring(variant or "bonbon")

	if kind == "coin" or kind == "medal" or kind == "wheel" then
		local diameter = kind == "wheel" and 3.35 or 2.55
		local thickness = kind == "wheel" and 0.38 or 0.34
		local centerDisc = part("Caramel Coin Rim", Vector3.new(thickness, diameter, diameter), Vector3.zero,
			caramel, Enum.PartType.Cylinder, Enum.Material.Metal, math.rad(90))
		local face = part("Milk Chocolate Disc", Vector3.new(thickness * 0.55, diameter * 0.86, diameter * 0.86),
			Vector3.new(0, 0, -0.04), milk, Enum.PartType.Cylinder, Enum.Material.SmoothPlastic, math.rad(90))
		part("Cocoa Coin Inset", Vector3.new(thickness * 0.58, diameter * 0.68, diameter * 0.68),
			Vector3.new(0, 0, -0.08), cocoa, Enum.PartType.Cylinder, Enum.Material.SmoothPlastic, math.rad(90))
		if kind == "wheel" then
			local colors = {UI.Colors.Pink, UI.Colors.Mint, UI.Colors.Gold, cream, caramel, Color3.fromRGB(123, 132, 207)}
			for index, color in ipairs(colors) do
				local angle = math.rad((index - 1) * 60 - 90)
				part("Wheel Bonbon Slice", Vector3.new(0.58, 0.58, 0.5),
					Vector3.new(math.cos(angle) * 0.92, math.sin(angle) * 0.92, -0.36),
					color, Enum.PartType.Ball, Enum.Material.Neon)
			end
		end
		part("Gold Cocoa Coin Center", Vector3.new(0.42, 0.82, 0.82), Vector3.new(0, 0, -0.28),
			cream, Enum.PartType.Cylinder, Enum.Material.Metal, math.rad(90))
		if kind == "medal" then
			part("Medal Ribbon Left", Vector3.new(0.55, 1.15, 0.18), Vector3.new(-0.45, -1.3, 0), UI.Colors.Pink)
			part("Medal Ribbon Right", Vector3.new(0.55, 1.15, 0.18), Vector3.new(0.45, -1.3, 0), UI.Colors.Mint)
		end
	elseif kind == "mascot" or kind == "golem" then
		local bodyColor = kind == "golem" and milk or cocoa
		part("Chocolate Mascot Body", Vector3.new(2.4, 2.6, 1.75), Vector3.new(0, -0.45, 0), bodyColor, Enum.PartType.Ball)
		part("Chocolate Mascot Head", Vector3.new(1.95, 1.85, 1.7), Vector3.new(0, 1.15, 0), milk, Enum.PartType.Ball)
		for side = -1, 1, 2 do
			part("Mascot Cocoa Eye", Vector3.new(0.22, 0.28, 0.14), Vector3.new(side * 0.42, 1.22, -0.78), cocoa, Enum.PartType.Ball)
			part("Mascot Candy Shoulder", Vector3.new(0.56, 0.56, 0.56), Vector3.new(side * 1.35, 0.0, 0),
				side < 0 and UI.Colors.Mint or UI.Colors.Pink, Enum.PartType.Ball, Enum.Material.Neon)
		end
		part("Vanilla Chef Hat", Vector3.new(1.9, 0.55, 1.55), Vector3.new(0, 2.15, 0), cream)
		part("Hat Sugar Puff", Vector3.new(1.5, 0.95, 1.35), Vector3.new(0, 2.65, 0), cream, Enum.PartType.Ball)
	elseif kind == "medical" then
		part("First Aid Cocoa Kit", Vector3.new(2.6, 1.7, 1.5), Vector3.new(0, 0, 0), cream)
		part("Mint Medical Cross", Vector3.new(0.48, 1.15, 0.16), Vector3.new(0, 0, -0.82), UI.Colors.Mint)
		part("Mint Medical Cross Arm", Vector3.new(1.15, 0.42, 0.16), Vector3.new(0, 0, -0.84), UI.Colors.Mint)
		part("Caramel Handle", Vector3.new(1.1, 0.2, 0.22), Vector3.new(0, 1.0, 0), caramel)
	elseif kind == "potion" then
		part("Potion Glass Bottle", Vector3.new(1.55, 1.8, 1.25), Vector3.new(0, -0.2, 0), UI.Colors.Pink, Enum.PartType.Ball, Enum.Material.Glass)
		part("Potion Neck", Vector3.new(0.72, 0.65, 0.68), Vector3.new(0, 0.85, 0), milk)
		part("Golden Potion Cork", Vector3.new(0.85, 0.42, 0.82), Vector3.new(0, 1.34, 0), caramel, Enum.PartType.Block, Enum.Material.Wood)
		part("Potion Pearl", Vector3.new(0.38, 0.38, 0.35), Vector3.new(0, -0.05, -0.62), cream, Enum.PartType.Ball, Enum.Material.Neon)
	elseif kind == "wafer" then
		part("Wafer Base", Vector3.new(2.65, 0.45, 1.8), Vector3.new(0, -0.45, 0), caramel, Enum.PartType.Block, Enum.Material.WoodPlanks)
		part("Vanilla Wafer Filling", Vector3.new(2.55, 0.38, 1.7), Vector3.new(0, 0.0, 0), cream)
		part("Cocoa Wafer Top", Vector3.new(2.65, 0.52, 1.8), Vector3.new(0, 0.48, 0), cocoa)
		for index = -1, 1 do
			part("Wafer Chocolate Ridge", Vector3.new(0.27, 0.18, 1.5), Vector3.new(index * 0.82, 0.78, 0), milk)
		end
	elseif kind == "candywand" then
		part("Candy Cocoa Wand Handle", Vector3.new(0.48, 2.35, 0.45), Vector3.new(0, -0.3, 0), milk, Enum.PartType.Block, Enum.Material.Wood)
		part("Wrapped Candy Head", Vector3.new(1.25, 1.25, 1.15), Vector3.new(0, 1.05, 0), UI.Colors.Pink, Enum.PartType.Ball, Enum.Material.Neon)
		part("Candy Cream Pearl", Vector3.new(0.42, 0.42, 0.4), Vector3.new(0, 1.12, -0.66), cream, Enum.PartType.Ball)
		for side = -1, 1, 2 do
			part("Candy Wrapper Fold", Vector3.new(0.62, 0.42, 0.48), Vector3.new(side * 0.75, 1.05, 0), caramel, Enum.PartType.Ball)
		end
	else
		part("Chocolate Bonbon", Vector3.new(2.1, 2.1, 1.9), Vector3.new(0, 0, 0), cocoa, Enum.PartType.Ball)
		part("Caramel Ribbon", Vector3.new(0.32, 1.7, 0.24), Vector3.new(0.35, 0.42, -0.75), caramel)
		part("Vanilla Sugar Pearl", Vector3.new(0.5, 0.5, 0.45), Vector3.new(-0.55, 0.92, -0.55), cream, Enum.PartType.Ball, Enum.Material.Neon)
	end

	local camera = Instance.new("Camera")
	camera.Name = "Chocolate Icon Camera"
	local distance = (kind == "mascot" or kind == "golem" or kind == "wheel") and 7 or 5.6
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.1, -distance), Vector3.new(0, 0, 0))
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	model.WorldPivot = CFrame.new()
	return viewport
end

function UI.VariantForItem(item)
	local identifier = type(item) == "table" and tostring(item.Id or item.Name or "") or tostring(item or "")
	local lower = string.lower(identifier)
	if lower:find("bandage") or lower:find("firstaid") or lower:find("revival") or lower:find("healing") then
		return "medical"
	elseif lower:find("potion") or lower:find("boost") then
		return "potion"
	elseif lower:find("wafer") then
		return "wafer"
	elseif lower:find("chocolate") or lower:find("cocoa") or lower:find("bonbon") then
		return "bonbon"
	elseif lower:find("knife") or lower:find("sword") or lower:find("hammer") or lower:find("gun")
		or lower:find("launcher") or lower:find("bow") or lower:find("wand") or lower:find("blaster")
		or lower:find("rifle") or lower:find("pistol") or lower:find("shotgun") or lower:find("revolver")
		or lower:find("deserteagle") or lower:find("sk12") or lower:find("ump") or lower:find("m416")
		or lower:find("akm") or lower:find("p90") or lower:find("minimum") or lower:find("laser") then
		return "candywand"
	end
	return "bonbon"
end

return table.freeze(UI)
