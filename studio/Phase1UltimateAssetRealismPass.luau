-- CHOCO CHAOS — high-detail 3D asset finish pass.
-- Run in Roblox Studio Edit mode AFTER the base asset generators and the existing
-- Premium + Cinematic model passes. This pass is additive and safe to rerun.
-- It refreshes only folders carrying ChocoChaosUltimateDetailOwner = true.
-- Original models, gameplay prompts, collisions, prices, damage, range and balance
-- values are not changed. Weapon-like props remain fictional candy-fantasy designs.
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local COLORS = {
	Dark = Color3.fromRGB(43, 27, 27),
	Cocoa = Color3.fromRGB(76, 43, 36),
	Milk = Color3.fromRGB(143, 87, 59),
	Cream = Color3.fromRGB(255, 235, 199),
	Gold = Color3.fromRGB(235, 183, 99),
	Pink = Color3.fromRGB(229, 111, 144),
	Mint = Color3.fromRGB(119, 205, 165),
	Blue = Color3.fromRGB(117, 178, 222),
	Purple = Color3.fromRGB(171, 137, 216),
	Steel = Color3.fromRGB(111, 126, 137),
	Glass = Color3.fromRGB(191, 230, 229),
	Wood = Color3.fromRGB(115, 72, 49),
}

local function ownedFolder(parent, name)
	if not parent then return nil end
	local current = parent:FindFirstChild(name)
	if current and current:GetAttribute("ChocoChaosUltimateDetailOwner") ~= true then
		warn("[ChocoChaos] Preserving unowned folder:", current:GetFullName())
		return nil
	end
	if not current then
		current = Instance.new("Folder")
		current.Name = name
		current:SetAttribute("ChocoChaosUltimateDetailOwner", true)
		current.Parent = parent
	else
		for _, child in ipairs(current:GetChildren()) do
			child:Destroy()
		end
	end
	return current
end

local function staticPart(parent, name, size, cf, color, material, shape, transparency, reflectance)
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.CFrame = cf
	item.Color = color
	item.Material = material or Enum.Material.SmoothPlastic
	item.Anchored = true
	item.CanCollide = false
	item.CanTouch = false
	item.CanQuery = false
	item.CastShadow = true
	item.TopSurface = Enum.SurfaceType.Smooth
	item.BottomSurface = Enum.SurfaceType.Smooth
	item.Transparency = transparency or 0
	item.Reflectance = reflectance or 0
	if shape then item.Shape = shape end
	item.Parent = parent
	return item
end

local function weldedPart(parent, host, name, size, offset, color, material, shape, rotation)
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.CFrame = host.CFrame * CFrame.new(offset) * (rotation or CFrame.identity)
	item.Color = color
	item.Material = material or Enum.Material.SmoothPlastic
	item.Anchored = false
	item.Massless = true
	item.CanCollide = false
	item.CanTouch = false
	item.CanQuery = false
	item.CastShadow = true
	item.TopSurface = Enum.SurfaceType.Smooth
	item.BottomSurface = Enum.SurfaceType.Smooth
	if shape then item.Shape = shape end
	item.Parent = parent
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = host
	weld.Part1 = item
	weld.Parent = item
	return item
end

local function labelSurface(panel, title, subtitle, accent)
	local surface = Instance.new("SurfaceGui")
	surface.Name = "High Detail Enamel Label"
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 42
	surface.LightInfluence = 0
	surface.Parent = panel

	local background = Instance.new("Frame")
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = COLORS.Dark
	background.BorderSizePixel = 0
	background.Parent = surface

	local heading = Instance.new("TextLabel")
	heading.Position = UDim2.fromScale(0.04, 0.12)
	heading.Size = UDim2.fromScale(0.92, 0.48)
	heading.BackgroundTransparency = 1
	heading.Text = title
	heading.TextColor3 = COLORS.Cream
	heading.Font = Enum.Font.GothamBlack
	heading.TextScaled = true
	heading.TextTruncate = Enum.TextTruncate.AtEnd
	heading.Parent = background

	local caption = Instance.new("TextLabel")
	caption.Position = UDim2.fromScale(0.04, 0.64)
	caption.Size = UDim2.fromScale(0.92, 0.26)
	caption.BackgroundTransparency = 1
	caption.Text = subtitle or "CHOCO CHAOS"
	caption.TextColor3 = accent or COLORS.Gold
	caption.Font = Enum.Font.GothamBold
	caption.TextScaled = true
	caption.TextTruncate = Enum.TextTruncate.AtEnd
	caption.Parent = background
end

local function makePlate(parent, frame, name, width, height, depth, title, subtitle, accent)
	local plate = staticPart(parent, name, Vector3.new(width, height, depth), frame,
		COLORS.Dark, Enum.Material.Metal)
	labelSurface(plate, title, subtitle, accent)
	return plate
end

local function accentFor(index)
	local accents = {COLORS.Gold, COLORS.Pink, COLORS.Mint, COLORS.Blue, COLORS.Purple}
	return accents[((index - 1) % #accents) + 1]
end

local function decorateChocolate(model, index)
	if not model:IsA("Model") or model:GetAttribute("ChocoChaosGeneratedChocolate") ~= true then return false end
	-- Clear this pass's previous layer before measuring the model so reruns do not expand the bounds.
	local details = ownedFolder(model, "ChocoChaosUltimateChocolateDetail")
	if not details then return false end
	local boxCf, boxSize = model:GetBoundingBox()
	if boxSize.Magnitude <= 0 then return false end

	local accent = accentFor(index)
	local topY = boxSize.Y / 2
	local halfX = boxSize.X / 2
	local halfZ = boxSize.Z / 2
	local function add(name, size, offset, color, material, shape, rotation)
		return staticPart(details, name, size, boxCf * CFrame.new(offset) * (rotation or CFrame.identity),
			color, material, shape)
	end

	-- Premium wrapper edges, embossed seal and a small sugar highlight.
	add("Foil Collar Left", Vector3.new(0.09, math.max(0.42, boxSize.Y * 0.62), math.min(boxSize.Z, 0.48)),
		Vector3.new(-halfX - 0.035, 0, 0), COLORS.Gold, Enum.Material.Metal)
	add("Foil Collar Right", Vector3.new(0.09, math.max(0.42, boxSize.Y * 0.62), math.min(boxSize.Z, 0.48)),
		Vector3.new(halfX + 0.035, 0, 0), COLORS.Gold, Enum.Material.Metal)
	add("Raised Foil Maker Seal", Vector3.new(0.42, 0.12, 0.42),
		Vector3.new(0, topY + 0.07, 0), accent, Enum.Material.Metal, Enum.PartType.Cylinder)
	add("Sugar Pearl Center", Vector3.new(0.2, 0.2, 0.2),
		Vector3.new(0, topY + 0.19, 0), COLORS.Cream, Enum.Material.Glass, Enum.PartType.Ball)

	local style = (index - 1) % 10
	if style == 0 then
		for row = -1, 1 do
			add("Bar Mold Groove", Vector3.new(boxSize.X * 0.82, 0.035, 0.045),
				Vector3.new(0, topY + 0.035, row * boxSize.Z * 0.25), COLORS.Dark, Enum.Material.SmoothPlastic)
		end
		for column = -1, 1 do
			add("Bar Mold Groove", Vector3.new(0.045, 0.035, boxSize.Z * 0.78),
				Vector3.new(column * boxSize.X * 0.25, topY + 0.04, 0), COLORS.Dark, Enum.Material.SmoothPlastic)
		end
	elseif style == 1 or style == 4 then
		for stripe = -1, 1 do
			add("Caramel Ribbon", Vector3.new(0.12, 0.12, boxSize.Z * 0.78),
				Vector3.new(stripe * boxSize.X * 0.2, topY * 0.72, 0), accent, Enum.Material.Glass,
				Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
			for side = -1, 1, 2 do
				add("Ganache Pearl", Vector3.new(0.16, 0.16, 0.16),
					Vector3.new(stripe * boxSize.X * 0.2 + side * 0.16, topY + 0.06, 0.2),
					COLORS.Cream, Enum.Material.Glass, Enum.PartType.Ball)
			end
		end
	elseif style == 2 or style == 9 then
		for pearl = 1, 6 do
			local angle = math.pi * 2 * pearl / 6
			add("Bonbon Sugar Pearl", Vector3.new(0.18, 0.18, 0.18),
				Vector3.new(math.cos(angle) * halfX * 0.55, topY + 0.08, math.sin(angle) * halfZ * 0.55),
				pearl % 2 == 0 and COLORS.Cream or accent, Enum.Material.Glass, Enum.PartType.Ball)
		end
	elseif style == 3 then
		for ridge = -2, 2 do
			add("Wafer Top Ridge", Vector3.new(0.12, 0.12, boxSize.Z * 0.84),
				Vector3.new(ridge * boxSize.X * 0.16, topY + 0.035, 0), COLORS.Milk, Enum.Material.WoodPlanks)
		end
		add("Wafer Cream Reveal", Vector3.new(boxSize.X * 0.86, 0.08, 0.08),
			Vector3.new(0, -topY * 0.2, -halfZ - 0.035), COLORS.Cream, Enum.Material.SmoothPlastic)
	elseif style == 5 then
		for side = -1, 1, 2 do
			add("Lollipop Wrapper Twist", Vector3.new(0.38, 0.38, 0.28),
				Vector3.new(side * halfX * 0.94, 0, 0), COLORS.Cream, Enum.Material.Fabric, Enum.PartType.Ball)
		end
		for dot = 1, 5 do
			local angle = math.pi * 2 * dot / 5
			add("Lollipop Sugar Dot", Vector3.new(0.14, 0.14, 0.14),
				Vector3.new(math.cos(angle) * halfX * 0.42, 0.15, -halfZ - 0.045),
				accent, Enum.Material.Glass, Enum.PartType.Ball)
		end
	elseif style == 6 then
		for sprinkle = 1, 8 do
			local angle = math.pi * 2 * sprinkle / 8
			add("Glaze Sprinkle", Vector3.new(0.28, 0.08, 0.08),
				Vector3.new(math.cos(angle) * halfX * 0.58, topY + 0.04, math.sin(angle) * halfZ * 0.58),
				sprinkle % 2 == 0 and COLORS.Pink or COLORS.Mint, Enum.Material.Neon)
		end
	elseif style == 7 then
		for nut = 1, 4 do
			local angle = math.pi * 2 * nut / 4
			add("Praline Nut Crumb", Vector3.new(0.24, 0.16, 0.18),
				Vector3.new(math.cos(angle) * halfX * 0.38, topY + 0.04, math.sin(angle) * halfZ * 0.38),
				COLORS.Gold, Enum.Material.Wood, Enum.PartType.Ball)
		end
	elseif style == 8 then
		for shard = 1, 3 do
			add("Sugar Crystal Shard", Vector3.new(0.22, 0.46, 0.22),
				Vector3.new((shard - 2) * 0.25, topY + 0.2, 0), COLORS.Cream, Enum.Material.Glass)
		end
	end

	local plaqueFrame = boxCf * CFrame.new(0, -topY * 0.35, -halfZ - 0.07)
	makePlate(details, plaqueFrame, "Chocolate Product Plaque",
		math.clamp(boxSize.X * 0.74, 1.05, 2.4), 0.42, 0.07,
		string.upper(tostring(model:GetAttribute("DisplayName") or model.Name)),
		string.format("CHOCO • %03d", index), accent)
	model:SetAttribute("ChocoChaosUltimate3D", true)
	model:SetAttribute("ChocoChaosUltimateDetailCount", #details:GetChildren())
	return true
end

local function decoratePickup(model, index)
	if not model:IsA("Model") or model:GetAttribute("ChocoChaosGeneratedItemModel") ~= true then return false end
	local details = ownedFolder(model, "ChocoChaosUltimatePickupDetail")
	if not details then return false end
	local boxCf, boxSize = model:GetBoundingBox()
	if boxSize.Magnitude <= 0 then return false end
	local id = model.Name
	local accent = accentFor(index)
	local function add(name, size, offset, color, material, shape)
		return staticPart(details, name, size, boxCf * CFrame.new(offset), color, material, shape)
	end

	if id == "Bandage" then
		for band = -1, 1 do
			add("Bandage Fabric Wrap", Vector3.new(0.12, boxSize.Y * 0.94, boxSize.Z * 0.98),
				Vector3.new(band * boxSize.X * 0.24, 0, 0), COLORS.Cream, Enum.Material.Fabric)
		end
		add("Bandage Seal Tab", Vector3.new(0.55, 0.24, 0.09),
			Vector3.new(0, 0.18, -boxSize.Z / 2 - 0.08), COLORS.Mint, Enum.Material.Fabric)
	elseif id == "FirstAidKit" then
		for side = -1, 1, 2 do
			add("First Aid Case Corner Guard", Vector3.new(0.16, boxSize.Y * 0.82, 0.16),
				Vector3.new(side * boxSize.X * 0.48, 0, -boxSize.Z * 0.48), COLORS.Gold, Enum.Material.Metal)
			add("First Aid Case Hinge", Vector3.new(0.13, 0.24, 0.13),
				Vector3.new(side * boxSize.X * 0.35, boxSize.Y * 0.49, 0), COLORS.Steel, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
		add("First Aid Latch", Vector3.new(0.36, 0.25, 0.16),
			Vector3.new(0, 0.06, -boxSize.Z * 0.54), COLORS.Gold, Enum.Material.Metal)
	elseif id == "RevivalKit" then
		add("Revival Core Guard Ring", Vector3.new(boxSize.X * 0.9, 0.15, boxSize.Z * 0.9),
			Vector3.new(0, boxSize.Y * 0.58, 0), COLORS.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
		for stud = 1, 4 do
			local angle = math.pi * 2 * stud / 4
			add("Revival Kit Crystal Stud", Vector3.new(0.2, 0.2, 0.2),
				Vector3.new(math.cos(angle) * boxSize.X * 0.42, boxSize.Y * 0.54, math.sin(angle) * boxSize.Z * 0.42),
				accent, Enum.Material.Neon, Enum.PartType.Ball)
		end
	elseif id == "TurretAmmoBox" then
		-- A whimsical sugar-cell supply case; no realistic ammunition is modeled.
		for side = -1, 1, 2 do
			add("Sugar Cell Carry Rail", Vector3.new(0.14, boxSize.Y * 0.78, boxSize.Z * 0.9),
				Vector3.new(side * boxSize.X * 0.48, 0, 0), COLORS.Gold, Enum.Material.Metal)
		end
		add("Sugar Cell Status Jewel", Vector3.new(0.32, 0.32, 0.18),
			Vector3.new(0, boxSize.Y * 0.52, -boxSize.Z / 2 - 0.04), COLORS.Mint, Enum.Material.Neon, Enum.PartType.Ball)
	else
		add("Potion Neck Gold Ferrule", Vector3.new(boxSize.X * 0.66, 0.12, boxSize.Z * 0.66),
			Vector3.new(0, boxSize.Y * 0.42, 0), COLORS.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
		add("Potion Bottle Glass Highlight", Vector3.new(0.09, boxSize.Y * 0.42, 0.07),
			Vector3.new(-boxSize.X * 0.25, -boxSize.Y * 0.12, -boxSize.Z * 0.48), COLORS.Glass, Enum.Material.Glass)
		add("Potion Cork Foil Seal", Vector3.new(boxSize.X * 0.58, 0.08, boxSize.Z * 0.58),
			Vector3.new(0, boxSize.Y * 0.68, 0), accent, Enum.Material.Metal, Enum.PartType.Cylinder)
		local plaqueFrame = boxCf * CFrame.new(0, 0, -boxSize.Z / 2 - 0.08)
		makePlate(details, plaqueFrame, "Potion Enamel Label",
			math.clamp(boxSize.X * 0.9, 0.55, 1.45), math.clamp(boxSize.Y * 0.3, 0.34, 0.68), 0.07,
			string.upper(tostring(model:GetAttribute("DisplayName") or id)), "CHOCO CHAOS", accent)
		for pearl = 1, 2 do
			add("Potion Bubble", Vector3.new(0.14, 0.14, 0.14),
				Vector3.new((pearl == 1 and -1 or 1) * boxSize.X * 0.2, -boxSize.Y * 0.18, -boxSize.Z * 0.48),
				pearl == 1 and COLORS.Cream or accent, Enum.Material.Neon, Enum.PartType.Ball)
		end
	end
	model:SetAttribute("ChocoChaosUltimate3D", true)
	model:SetAttribute("ChocoChaosUltimateDetailCount", #details:GetChildren())
	return true
end

local function decorateWeapon(tool, index)
	if not tool:IsA("Tool") or tool:GetAttribute("ChocoChaosGeneratedTemplate") ~= true then return false end
	local handle = tool:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then return false end
	local details = ownedFolder(tool, "ChocoChaosUltimateCandyPropDetail")
	if not details then return false end
	local accent = accentFor(index)
	local isMelee = tool:GetAttribute("WeaponClass") == "Melee" or tool.Name == "Knife" or tool.Name == "Sword"
	-- Original candy-themed fantasy props only. No realistic operating mechanisms.
	weldedPart(details, handle, "Raised Candy House Crest", Vector3.new(0.5, 0.14, 0.55),
		Vector3.new(0, 0.62, -0.72), accent, Enum.Material.Metal, Enum.PartType.Ball)
	for side = -1, 1, 2 do
		weldedPart(details, handle, "Rounded Enamel Side Cap " .. side, Vector3.new(0.22, 0.48, 0.6),
			Vector3.new(side * 0.52, 0.15, -0.85), COLORS.Gold, Enum.Material.Metal, Enum.PartType.Ball)
		weldedPart(details, handle, "Candy Gem Rivet " .. side, Vector3.new(0.16, 0.16, 0.16),
			Vector3.new(side * 0.6, 0.4, -0.98), COLORS.Cream, Enum.Material.Glass, Enum.PartType.Ball)
	end
	for band = 1, 3 do
		weldedPart(details, handle, "Confection Wrapper Band " .. band, Vector3.new(0.92, 0.08, 0.1),
			Vector3.new(0, -0.58 + band * 0.16, 0.1), accent, Enum.Material.Fabric)
	end
	if isMelee then
		weldedPart(details, handle, "Wafer Guard Gem", Vector3.new(0.26, 0.26, 0.18),
			Vector3.new(0, 0.38, -0.7), COLORS.Gold, Enum.Material.Metal, Enum.PartType.Ball)
	else
		weldedPart(details, handle, "Crystal Bonbon Badge", Vector3.new(0.42, 0.42, 0.2),
			Vector3.new(0, 0.68, -1.2), accent, Enum.Material.Neon, Enum.PartType.Ball)
		weldedPart(details, handle, "Frosting Accent Rail", Vector3.new(0.18, 0.11, 1.0),
			Vector3.new(0, 0.78, -1.35), COLORS.Cream, Enum.Material.SmoothPlastic)
	end
	tool:SetAttribute("FictionalNonFunctionalProp", true)
	tool:SetAttribute("ChocoChaosUltimate3D", true)
	tool:SetAttribute("ChocoChaosUltimateDetailCount", #details:GetChildren())
	return true
end

local function decorateRig(model, folderName)
	if not model:IsA("Model") then return false end
	local generatedRig = model:GetAttribute("ChocoChaosGeneratedRig") == true
	local generatedCustomer = model:GetAttribute("ChocoChaosGeneratedCustomer") == true
	if not generatedRig and not generatedCustomer then return false end
	local torso = model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
	local head = model:FindFirstChild("Head")
	if not torso or not head or not torso:IsA("BasePart") or not head:IsA("BasePart") then return false end
	local details = ownedFolder(model, "ChocoChaosUltimateCharacterDetail")
	if not details then return false end
	local scale = math.clamp(tonumber(model:GetAttribute("ChocoChaosRigScale")) or 1, 0.65, 2.2)
	local accent = accentFor(#model.Name + #folderName)
	local front = -torso.Size.Z / 2

	weldedPart(details, torso, "Tailored Chocolate Chest Panel",
		Vector3.new(torso.Size.X * 0.72, torso.Size.Y * 0.5, 0.12) * scale,
		Vector3.new(0, torso.Size.Y * 0.04, front - 0.07), COLORS.Cocoa, Enum.Material.Fabric)
	for side = -1, 1, 2 do
		weldedPart(details, torso, "Gold Chest Piping " .. side,
			Vector3.new(0.07, torso.Size.Y * 0.48, 0.07) * scale,
			Vector3.new(side * torso.Size.X * 0.36, 0.04, front - 0.15), COLORS.Gold, Enum.Material.Metal)
		weldedPart(details, torso, "Rounded Shoulder Bonbon " .. side,
			Vector3.new(0.52, 0.52, 0.52) * scale,
			Vector3.new(side * (torso.Size.X * 0.54 + 0.08), torso.Size.Y * 0.35, 0),
			accent, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	end
	weldedPart(details, torso, "Cocoa Utility Belt",
		Vector3.new(torso.Size.X * 0.94, 0.18, torso.Size.Z * 1.05) * scale,
		Vector3.new(0, -torso.Size.Y * 0.42, 0), COLORS.Dark, Enum.Material.SmoothPlastic)
	weldedPart(details, torso, "Golden Belt Medallion", Vector3.new(0.34, 0.34, 0.12) * scale,
		Vector3.new(0, -torso.Size.Y * 0.42, front - 0.12), accent, Enum.Material.Metal, Enum.PartType.Ball)
	weldedPart(details, torso, "Candy Badge", Vector3.new(0.3, 0.3, 0.1) * scale,
		Vector3.new(0.44, 0.14, front - 0.14), COLORS.Cream, Enum.Material.Glass, Enum.PartType.Ball)

	for side = -1, 1, 2 do
		local arm = model:FindFirstChild(side < 0 and "Left Arm" or "Right Arm")
			or model:FindFirstChild(side < 0 and "LeftHand" or "RightHand")
		if arm and arm:IsA("BasePart") then
			weldedPart(details, arm, "Tailored Sleeve Cuff " .. side,
				Vector3.new(arm.Size.X * 1.06, 0.16 * scale, arm.Size.Z * 1.06),
				Vector3.new(0, -arm.Size.Y * 0.38, 0), accent, Enum.Material.Fabric)
		end
		local leg = model:FindFirstChild(side < 0 and "Left Leg" or "Right Leg")
			or model:FindFirstChild(side < 0 and "LeftFoot" or "RightFoot")
		if leg and leg:IsA("BasePart") then
			weldedPart(details, leg, "Cocoa Boot Toe " .. side,
				Vector3.new(leg.Size.X * 1.12, leg.Size.Y * 0.2, leg.Size.Z * 1.24),
				Vector3.new(0, -leg.Size.Y * 0.38, -leg.Size.Z * 0.08), COLORS.Dark, Enum.Material.SmoothPlastic)
			weldedPart(details, leg, "Boot Gold Sole " .. side,
				Vector3.new(leg.Size.X * 1.14, 0.08 * scale, leg.Size.Z * 1.26),
				Vector3.new(0, -leg.Size.Y * 0.48, -leg.Size.Z * 0.08), COLORS.Gold, Enum.Material.SmoothPlastic)
		end
	end

	local headFront = -head.Size.Z / 2
	weldedPart(details, head, "Icing Brow", Vector3.new(head.Size.X * 0.55, 0.12, 0.1) * scale,
		Vector3.new(0, head.Size.Y * 0.15, headFront - 0.05), COLORS.Cocoa, Enum.Material.SmoothPlastic)
	for side = -1, 1, 2 do
		weldedPart(details, head, "Sugar Cheek " .. side, Vector3.new(0.14, 0.14, 0.08) * scale,
			Vector3.new(side * head.Size.X * 0.29, -head.Size.Y * 0.12, headFront - 0.07),
			COLORS.Pink, Enum.Material.Neon, Enum.PartType.Ball)
	end

	local lowerName = string.lower(model.Name)
	if string.find(lowerName, "chocoman") or generatedCustomer then
		weldedPart(details, head, "Chef Toque Brim",
			Vector3.new(head.Size.X * 1.02, 0.16, head.Size.Z * 0.92) * scale,
			Vector3.new(0, head.Size.Y * 0.52, 0), COLORS.Cream, Enum.Material.Fabric, Enum.PartType.Cylinder)
		weldedPart(details, head, "Chef Toque Puff",
			Vector3.new(head.Size.X * 0.74, head.Size.Y * 0.55, head.Size.Z * 0.72) * scale,
			Vector3.new(0, head.Size.Y * 0.84, 0), COLORS.Cream, Enum.Material.Fabric, Enum.PartType.Ball)
		if generatedCustomer then
			weldedPart(details, torso, "Bakery Apron Panel",
				Vector3.new(torso.Size.X * 0.78, torso.Size.Y * 0.8, 0.1) * scale,
				Vector3.new(0, -0.05, front - 0.18), COLORS.Dark, Enum.Material.Fabric)
			weldedPart(details, torso, "Apron Front Pocket",
				Vector3.new(torso.Size.X * 0.38, torso.Size.Y * 0.19, 0.08) * scale,
				Vector3.new(0, -torso.Size.Y * 0.28, front - 0.25), COLORS.Milk, Enum.Material.Fabric)
		end
	elseif string.find(lowerName, "chocogolem") then
		for side = -1, 1, 2 do
			weldedPart(details, torso, "Golem Cocoa Boulder Shoulder " .. side,
				Vector3.new(0.72, 0.82, 0.72) * scale,
				Vector3.new(side * (torso.Size.X * 0.54 + 0.18), 0.45, 0),
				COLORS.Milk, Enum.Material.Slate, Enum.PartType.Ball)
			weldedPart(details, torso, "Golem Crystal Inlay " .. side,
				Vector3.new(0.2, 0.52, 0.08) * scale,
				Vector3.new(side * 0.3, -0.02, front - 0.16), accent, Enum.Material.Neon)
		end
		weldedPart(details, head, "Golem Crown Sugar Crust",
			Vector3.new(head.Size.X * 0.94, 0.26, head.Size.Z * 0.9) * scale,
			Vector3.new(0, head.Size.Y * 0.48, 0), COLORS.Gold, Enum.Material.Slate)
	else
		for curl = -1, 1 do
			weldedPart(details, head, "Chocolate Hair Curl " .. curl,
				Vector3.new(0.28, 0.28, 0.28) * scale,
				Vector3.new(curl * head.Size.X * 0.25, head.Size.Y * 0.45, -head.Size.Z * 0.12),
				COLORS.Milk, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		end
	end

	if model:GetAttribute("RigCategory") == "Boss" then
		for side = -1, 1, 2 do
			weldedPart(details, torso, "Boss Royal Mantle " .. side,
				Vector3.new(0.7, torso.Size.Y * 0.86, 0.18) * scale,
				Vector3.new(side * torso.Size.X * 0.46, -0.1, torso.Size.Z * 0.48),
				accent, Enum.Material.Fabric)
		end
	end

	model:SetAttribute("ChocoChaosUltimate3D", true)
	model:SetAttribute("ChocoChaosUltimateDetailCount", #details:GetChildren())
	return true
end

local function decorateWorkshopFixtures(interior)
	if not interior then return 0 end
	local detail = ownedFolder(interior, "ChocoChaosUltimateWorkshopDetail")
	if not detail then return 0 end
	local count = 0

	local function decorateBowl(fixtureName, prefix, isScrapper)
		local source = interior:FindFirstChild(fixtureName)
		if not source or not source:IsA("BasePart") then return end
		local cf, size = source.CFrame, source.Size
		staticPart(detail, prefix .. " Polished Rim",
			Vector3.new(size.X * 1.05, 0.16, size.Z * 1.05),
			cf * CFrame.new(0, size.Y * 0.52, 0), COLORS.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
		staticPart(detail, prefix .. " Glazed Inner Surface",
			Vector3.new(size.X * 0.76, 0.08, size.Z * 0.76),
			cf * CFrame.new(0, size.Y * 0.49, 0), isScrapper and COLORS.Cocoa or COLORS.Milk,
			Enum.Material.Glass, Enum.PartType.Cylinder, 0.18, 0.08)
		if isScrapper then
			for slot = -2, 2 do
				staticPart(detail, prefix .. " Intake Guard Rib",
					Vector3.new(size.X * 0.09, 0.14, size.Z * 0.72),
					cf * CFrame.new(slot * size.X * 0.16, size.Y * 0.59, 0), COLORS.Steel, Enum.Material.Metal)
			end
		else
			for side = -1, 1, 2 do
				staticPart(detail, prefix .. " Side Handle " .. side, Vector3.new(0.2, 0.28, 1.0),
					cf * CFrame.new(side * size.X * 0.48, 0.04, 0), COLORS.Steel, Enum.Material.Metal, Enum.PartType.Cylinder)
			end
		end
		count += 1
	end

	decorateBowl("Chocolate Mixer Bowl", "Town Chocolate Mixer", false)
	decorateBowl("Creature Scrapper Bowl", "Creature Scrapper", true)

	local mixerBase = interior:FindFirstChild("Chocolate Mixer Base")
	if mixerBase and mixerBase:IsA("BasePart") then
		local cf, size = mixerBase.CFrame, mixerBase.Size
		local panel = staticPart(detail, "Mixer Enamel Control Panel", Vector3.new(2.2, 1.05, 0.16),
			cf * CFrame.new(0, 0.05, -size.Z / 2 - 0.1), COLORS.Dark, Enum.Material.Metal)
		labelSurface(panel, "CHOCO MIXER", "TEMPERATURE  •  SPEED", COLORS.Mint)
		for index = 1, 3 do
			staticPart(detail, "Mixer Control Button " .. index, Vector3.new(0.2, 0.2, 0.12),
				cf * CFrame.new(-0.55 + index * 0.52, -0.55, -size.Z / 2 - 0.12),
				({COLORS.Pink, COLORS.Mint, COLORS.Gold})[index], Enum.Material.Neon, Enum.PartType.Ball)
		end
		for side = -1, 1, 2 do
			staticPart(detail, "Mixer Pedestal Band " .. side, Vector3.new(size.X * 0.9, 0.16, size.Z * 0.9),
				cf * CFrame.new(0, side * size.Y * 0.35, 0), COLORS.Steel, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
	end

	local scrapperBase = interior:FindFirstChild("Creature Scrapper Base")
	if scrapperBase and scrapperBase:IsA("BasePart") then
		local cf, size = scrapperBase.CFrame, scrapperBase.Size
		local panel = staticPart(detail, "Creature Scrapper Control Panel", Vector3.new(2.5, 1.1, 0.16),
			cf * CFrame.new(0, 0.1, -size.Z / 2 - 0.1), COLORS.Dark, Enum.Material.Metal)
		labelSurface(panel, "CREATURE SCRAPPER", "PROCESSING STATION", COLORS.Pink)
		for vent = -2, 2 do
			staticPart(detail, "Scrapper Cooling Vent", Vector3.new(0.1, 0.72, 0.12),
				cf * CFrame.new(1.0 + vent * 0.2, -0.45, -size.Z / 2 - 0.13), COLORS.Steel, Enum.Material.Metal)
		end
	end
	return count
end

local function decorateBakeryMachines(bakery)
	if not bakery then return 0 end
	local count = 0
	local mixer = bakery:FindFirstChild("Chocolate Mixer Bowl")
	if mixer and mixer:IsA("BasePart") then
		local detail = ownedFolder(bakery, "ChocoChaosUltimateBakeryMachineDetail")
		if detail then
			local cf, size = mixer.CFrame, mixer.Size
			staticPart(detail, "Bakery Mixer Polished Rim", Vector3.new(size.X * 1.06, 0.2, size.Z * 1.06),
				cf * CFrame.new(0, size.Y * 0.53, 0), COLORS.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
			staticPart(detail, "Bakery Mixer Chocolate Surface", Vector3.new(size.X * 0.76, 0.12, size.Z * 0.76),
				cf * CFrame.new(0, size.Y * 0.44, 0), COLORS.Milk, Enum.Material.Glass, Enum.PartType.Cylinder, 0.18, 0.08)
			local plaque = staticPart(detail, "Bakery Mixer Nameplate", Vector3.new(4.2, 0.85, 0.14),
				cf * CFrame.new(0, -size.Y * 0.05, -size.Z / 2 - 0.12), COLORS.Dark, Enum.Material.Metal)
			labelSurface(plaque, "BAKERY MIXER", "FRESH CHOCOLATE", COLORS.Gold)
			count += 1
		end
	end

	local oven = bakery:FindFirstChild("Bakery Oven")
	if oven and oven:IsA("BasePart") then
		local detail = ownedFolder(bakery, "ChocoChaosUltimateBakeryOvenDetail")
		if detail then
			local cf, size = oven.CFrame, oven.Size
			for side = -1, 1, 2 do
				staticPart(detail, "Oven Door Hinge " .. side, Vector3.new(0.2, 1.1, 0.2),
					cf * CFrame.new(side * size.X * 0.34, -0.12, -size.Z / 2 - 0.08), COLORS.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
			end
			local panel = staticPart(detail, "Oven Control Panel", Vector3.new(size.X * 0.66, 0.85, 0.12),
				cf * CFrame.new(0, size.Y * 0.37, -size.Z / 2 - 0.09), COLORS.Dark, Enum.Material.Metal)
			labelSurface(panel, "BAKERY OVEN", "BAKE  •  WARM  •  READY", COLORS.Gold)
			local glass = staticPart(detail, "Oven Window Glass Bezel", Vector3.new(size.X * 0.42, size.Y * 0.24, 0.1),
				cf * CFrame.new(0, -size.Y * 0.02, -size.Z / 2 - 0.1), COLORS.Glass, Enum.Material.Glass, nil, 0.35, 0.15)
			for knob = 1, 3 do
				staticPart(detail, "Oven Enamel Control Knob", Vector3.new(0.24, 0.24, 0.16),
					cf * CFrame.new((knob - 2) * 0.48, size.Y * 0.39, -size.Z / 2 - 0.17),
					({COLORS.Pink, COLORS.Mint, COLORS.Gold})[knob], Enum.Material.Neon, Enum.PartType.Ball)
			end
			count += 1
		end
	end
	return count
end

local function decorateCraftingTable(town)
	local tableModel = town and town:FindFirstChild("Crafting Table")
	if not tableModel or not tableModel:IsA("Model") then return false end
	local worktop = tableModel:FindFirstChild("Crafting Table Worktop")
	if not worktop or not worktop:IsA("BasePart") then return false end
	local detail = ownedFolder(tableModel, "ChocoChaosUltimateCraftingTableDetail")
	if not detail then return false end
	local cf, size = worktop.CFrame, worktop.Size

	for side = -1, 1, 2 do
		staticPart(detail, "Crafting Table Long Brass Edge " .. side,
			Vector3.new(size.X * 0.95, 0.09, 0.12), cf * CFrame.new(0, size.Y * 0.55, side * size.Z * 0.46), COLORS.Gold, Enum.Material.Metal)
		staticPart(detail, "Crafting Table Short Brass Edge " .. side,
			Vector3.new(0.12, 0.09, size.Z * 0.88), cf * CFrame.new(side * size.X * 0.46, size.Y * 0.55, 0), COLORS.Gold, Enum.Material.Metal)
	end
	staticPart(detail, "Crafting Bench Inset Work Mat", Vector3.new(size.X * 0.42, 0.045, size.Z * 0.38),
		cf * CFrame.new(0, size.Y * 0.52, size.Z * 0.16), COLORS.Cocoa, Enum.Material.SmoothPlastic)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			staticPart(detail, "Crafting Table Corner Rivet", Vector3.new(0.22, 0.1, 0.22),
				cf * CFrame.new(x * size.X * 0.43, size.Y * 0.61, z * size.Z * 0.43), COLORS.Cream, Enum.Material.Metal, Enum.PartType.Ball)
		end
	end
	local plaque = staticPart(detail, "Crafting Table Front Enamel Plaque", Vector3.new(4.4, 0.8, 0.14),
		cf * CFrame.new(0, -size.Y * 0.15, -size.Z / 2 - 0.1), COLORS.Dark, Enum.Material.Metal)
	labelSurface(plaque, "CRAFTING TABLE", "CHOCOLATE WORKSHOP", COLORS.Mint)
	for bin = 1, 3 do
		local x = (bin - 2) * size.X * 0.27
		local tray = staticPart(detail, "Crafting Ingredient Tray " .. bin, Vector3.new(size.X * 0.16, 0.34, size.Z * 0.2),
			cf * CFrame.new(x, size.Y * 0.75, size.Z * 0.34), ({COLORS.Pink, COLORS.Mint, COLORS.Gold})[bin], Enum.Material.Metal)
		for pearl = 1, 3 do
			staticPart(detail, "Crafting Tray Bonbon Component", Vector3.new(0.18, 0.12, 0.18),
				tray.CFrame * CFrame.new((pearl - 2) * 0.28, 0.22, 0), COLORS.Cream, Enum.Material.Glass, Enum.PartType.Ball)
		end
	end
	tableModel:SetAttribute("ChocoChaosUltimate3D", true)
	tableModel:SetAttribute("ChocoChaosUltimateDetailCount", #detail:GetChildren())
	return true
end

local function decorateTownScrapper(town)
	local machine = town and town:FindFirstChild("ChocoChaosScrapper")
	if not machine or not machine:IsA("Model") then return false end
	local base = machine:FindFirstChild("Scrapper Base")
	if not base or not base:IsA("BasePart") then return false end
	local detail = ownedFolder(machine, "ChocoChaosUltimateScrapperDetail")
	if not detail then return false end
	local cf, size = base.CFrame, base.Size
	local panel = staticPart(detail, "Scrapper Operator Console", Vector3.new(1.8, 0.85, 0.14),
		cf * CFrame.new(0, 0.5, -size.Z / 2 - 0.11), COLORS.Dark, Enum.Material.Metal)
	labelSurface(panel, "TOWN SCRAPPER", "WOOD  •  METAL", COLORS.Gold)
	for side = -1, 1, 2 do
		staticPart(detail, "Scrapper Reinforced Corner", Vector3.new(0.24, size.Y * 0.8, size.Z * 0.82),
			cf * CFrame.new(side * (size.X / 2 - 0.14), 0, 0), COLORS.Steel, Enum.Material.Metal)
		staticPart(detail, "Scrapper Status Jewel", Vector3.new(0.22, 0.22, 0.22),
			cf * CFrame.new(side * (size.X / 2 - 0.3), size.Y * 0.55, -size.Z / 2 - 0.18),
			side < 0 and COLORS.Mint or COLORS.Gold, Enum.Material.Neon, Enum.PartType.Ball)
	end
	for vent = -2, 2 do
		staticPart(detail, "Scrapper Cooling Slot", Vector3.new(0.1, 0.65, 0.1),
			cf * CFrame.new(vent * 0.28, -0.25, -size.Z / 2 - 0.12), COLORS.Steel, Enum.Material.Metal)
	end
	machine:SetAttribute("ChocoChaosUltimate3D", true)
	machine:SetAttribute("ChocoChaosUltimateDetailCount", #detail:GetChildren())
	return true
end

local function decorateSalvage(model)
	if not model:IsA("Model") then return false end
	local recognized = model:GetAttribute("ChocoChaosGeneratedSalvage") == true
		or model:GetAttribute("Salvageable") == true
		or model:GetAttribute("ChocoChaosGeneratedTownAsset") == true
	if not recognized then return false end
	local detail = ownedFolder(model, "ChocoChaosUltimatePropDetail")
	if not detail then return false end
	local boxCf, boxSize = model:GetBoundingBox()
	if boxSize.Magnitude <= 0 then return false end
	for side = -1, 1, 2 do
		staticPart(detail, "Prop Corner Metal Stud", Vector3.new(0.12, 0.12, 0.12),
			boxCf * CFrame.new(side * boxSize.X * 0.38, boxSize.Y * 0.36, -boxSize.Z * 0.5 - 0.035),
			COLORS.Gold, Enum.Material.Metal, Enum.PartType.Ball)
	end
	if string.find(string.lower(model.Name), "chest") then
		for side = -1, 1, 2 do
			staticPart(detail, "Chest Lock Brass Plate", Vector3.new(0.2, boxSize.Y * 0.62, 0.1),
				boxCf * CFrame.new(side * boxSize.X * 0.34, 0, -boxSize.Z / 2 - 0.06), COLORS.Gold, Enum.Material.Metal)
		end
		staticPart(detail, "Chest Sugar Gem", Vector3.new(0.42, 0.42, 0.2),
			boxCf * CFrame.new(0, 0, -boxSize.Z / 2 - 0.12), COLORS.Mint, Enum.Material.Neon, Enum.PartType.Ball)
	end
	model:SetAttribute("ChocoChaosUltimate3D", true)
	model:SetAttribute("ChocoChaosUltimateDetailCount", #detail:GetChildren())
	return true
end

local function decorateCarryTools()
	local carry = ServerStorage:FindFirstChild("ChocoChaosCarryTools")
	local count = 0
	if not carry then return count end
	for _, tool in ipairs(carry:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("ChocoChaosGeneratedCarryTool") == true then
			local handle = tool:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				local detail = ownedFolder(tool, "ChocoChaosUltimateCarryDetail")
				if detail then
					for side = -1, 1, 2 do
						weldedPart(detail, handle, "Carry Equipment Brass Buckle " .. side,
							Vector3.new(0.22, 0.3, 0.12), Vector3.new(side * 0.48, 0.2, -0.48), COLORS.Gold, Enum.Material.Metal)
						weldedPart(detail, handle, "Carry Equipment Stitch " .. side,
							Vector3.new(0.07, 1.2, 0.06), Vector3.new(side * 0.55, -0.02, -0.48), COLORS.Cream, Enum.Material.Fabric)
					end
					weldedPart(detail, handle, "Carry Equipment Cocoa Patch",
						Vector3.new(0.72, 0.5, 0.1), Vector3.new(0, 0.15, -0.58), COLORS.Cocoa, Enum.Material.Fabric)
					tool:SetAttribute("ChocoChaosUltimate3D", true)
					tool:SetAttribute("ChocoChaosUltimateDetailCount", #detail:GetChildren())
					count += 1
				end
			end
		end
	end
	return count
end

local function decorateDefenseTemplates()
	local defenses = ServerStorage:FindFirstChild("ChocoChaosDefenseTemplates")
	local count = 0
	if not defenses then return count end
	for _, model in ipairs(defenses:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedTemplate") == true then
			local base = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
			if base then
				local detail = ownedFolder(model, "ChocoChaosUltimateDefenseDetail")
				if detail then
					local cf, size = base.CFrame, base.Size
					for side = -1, 1, 2 do
						staticPart(detail, "Defense Enamel Armour Plate", Vector3.new(0.16, size.Y * 0.62, size.Z * 0.58),
							cf * CFrame.new(side * (size.X / 2 + 0.08), 0, 0), COLORS.Cocoa, Enum.Material.Metal)
						staticPart(detail, "Defense Brass Corner Stud", Vector3.new(0.22, 0.22, 0.22),
							cf * CFrame.new(side * (size.X / 2 + 0.15), size.Y * 0.32, -size.Z * 0.32), COLORS.Gold, Enum.Material.Metal, Enum.PartType.Ball)
					end
					local gem = staticPart(detail, "Defense Status Crystal", Vector3.new(0.48, 0.48, 0.48),
						cf * CFrame.new(0, size.Y / 2 + 0.25, 0), COLORS.Mint, Enum.Material.Neon, Enum.PartType.Ball)
					gem:SetAttribute("ChocoAmbientMotion", "Pulse")
					model:SetAttribute("ChocoChaosUltimate3D", true)
					model:SetAttribute("ChocoChaosUltimateDetailCount", #detail:GetChildren())
					count += 1
				end
			end
		end
	end
	return count
end

local function decorateBakery(town, lobby)
	local bakery = lobby and lobby:FindFirstChild("Choco Bakery Kiosk")
	local count = 0
	if bakery then
		local oven = bakery:FindFirstChild("Bakery Oven")
		if oven and oven:IsA("BasePart") then
			local detail = ownedFolder(bakery, "ChocoChaosUltimateBakeryOvenDetail")
			if detail then
				local cf, size = oven.CFrame, oven.Size
				for side = -1, 1, 2 do
					staticPart(detail, "Oven Door Hinge " .. side, Vector3.new(0.2, 1.1, 0.2),
						cf * CFrame.new(side * size.X * 0.34, -0.12, -size.Z / 2 - 0.08), COLORS.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
				end
				local panel = staticPart(detail, "Oven Control Panel", Vector3.new(size.X * 0.66, 0.85, 0.12),
					cf * CFrame.new(0, size.Y * 0.37, -size.Z / 2 - 0.09), COLORS.Dark, Enum.Material.Metal)
				labelSurface(panel, "BAKERY OVEN", "BAKE  •  WARM  •  READY", COLORS.Gold)
				staticPart(detail, "Oven Window Glass Bezel", Vector3.new(size.X * 0.42, size.Y * 0.24, 0.1),
					cf * CFrame.new(0, -size.Y * 0.02, -size.Z / 2 - 0.1), COLORS.Glass, Enum.Material.Glass, nil, 0.35, 0.15)
				for knob = 1, 3 do
					staticPart(detail, "Oven Enamel Control Knob", Vector3.new(0.24, 0.24, 0.16),
						cf * CFrame.new((knob - 2) * 0.48, size.Y * 0.39, -size.Z / 2 - 0.17),
						({COLORS.Pink, COLORS.Mint, COLORS.Gold})[knob], Enum.Material.Neon, Enum.PartType.Ball)
				end
				count += 1
			end
		end
		local mixer = bakery:FindFirstChild("Chocolate Mixer Bowl")
		if mixer and mixer:IsA("BasePart") then
			local detail = ownedFolder(bakery, "ChocoChaosUltimateBakeryMachineDetail")
			if detail then
				local cf, size = mixer.CFrame, mixer.Size
				staticPart(detail, "Bakery Mixer Polished Rim", Vector3.new(size.X * 1.06, 0.2, size.Z * 1.06),
					cf * CFrame.new(0, size.Y * 0.53, 0), COLORS.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
				staticPart(detail, "Bakery Mixer Chocolate Surface", Vector3.new(size.X * 0.76, 0.12, size.Z * 0.76),
					cf * CFrame.new(0, size.Y * 0.44, 0), COLORS.Milk, Enum.Material.Glass, Enum.PartType.Cylinder, 0.18, 0.08)
				local plaque = staticPart(detail, "Bakery Mixer Nameplate", Vector3.new(4.2, 0.85, 0.14),
					cf * CFrame.new(0, -size.Y * 0.05, -size.Z / 2 - 0.12), COLORS.Dark, Enum.Material.Metal)
				labelSurface(plaque, "BAKERY MIXER", "FRESH CHOCOLATE", COLORS.Gold)
				count += 1
			end
		end
	end
	return count
end

local function decorateTownAssets(town)
	if not town then return 0 end
	local count = 0
	for _, folderName in ipairs({"Rare Chests", "Ammo Supply Crates"}) do
		local folder = town:FindFirstChild(folderName)
		if folder then
			for _, model in ipairs(folder:GetChildren()) do
				if model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedTownAsset") == true then
					if decorateSalvage(model) then count += 1 end
				end
			end
		end
	end
	return count
end

-- Run over all current model groups. Every group is opt-in by generator attribute.
local chocolateCount = 0
local chocolates = ServerStorage:FindFirstChild("ChocoChaosChocolateCatalog")
if chocolates then
	for index, model in ipairs(chocolates:GetChildren()) do
		if decorateChocolate(model, tonumber(model:GetAttribute("CatalogIndex")) or index) then chocolateCount += 1 end
	end
end

local pickupCount = 0
local itemModels = ServerStorage:FindFirstChild("ChocoChaosItemModels")
if itemModels then
	local ids = {"Bandage", "FirstAidKit", "RevivalKit", "HealingPotion", "SpeedBoostPotion", "JumpBoostPotion", "DamageBoostPotion", "TurretAmmoBox"}
	for index, id in ipairs(ids) do
		local model = itemModels:FindFirstChild(id)
		if model and decoratePickup(model, index) then pickupCount += 1 end
	end
end

local weaponCount = 0
local weapons = ServerStorage:FindFirstChild("ChocoChaosWeaponTools")
if weapons then
	local ordered = weapons:GetChildren()
	table.sort(ordered, function(a, b) return a.Name < b.Name end)
	for index, tool in ipairs(ordered) do
		if decorateWeapon(tool, index) then weaponCount += 1 end
	end
end

local rigCount = 0
for _, folderName in ipairs({"ChocoChaosCharacterTemplates", "ChocoChaosCustomerTemplates", "ChocoChaosZombieTemplates", "ChocoChaosBossTemplates"}) do
	local source = ServerStorage:FindFirstChild(folderName)
	if source then
		for _, model in ipairs(source:GetChildren()) do
			if decorateRig(model, folderName) then rigCount += 1 end
		end
	end
end

local world = Workspace:FindFirstChild("ChocoChaos_Phase1")
local town = world and world:FindFirstChild("Town")
local lobby = world and world:FindFirstChild("Lobby")
local shop = town and town:FindFirstChild("Chocolate Shop")
local upgrade = shop and shop:FindFirstChild("Chocolate Shop Phase1 Upgrade")
local interior = upgrade and upgrade:FindFirstChild("Interior Fixtures")
local workshopCount = decorateWorkshopFixtures(interior)
local craftingReady = decorateCraftingTable(town)
local scrapperReady = decorateTownScrapper(town)
local bakeryCount = decorateBakery(town, lobby)
local townAssetCount = decorateTownAssets(town)

local salvageCount = 0
local salvageFolder = ServerStorage:FindFirstChild("ChocoChaosSalvageTemplates")
if salvageFolder then
	for _, model in ipairs(salvageFolder:GetChildren()) do if decorateSalvage(model) then salvageCount += 1 end end
end

-- Existing home furniture props are separate clones of the ServerStorage templates.
-- Decorate them too, so the visible salvage targets match the finished templates.
local homeSalvageCount = 0
local homes = town and town:FindFirstChild("NPC Homes - loot locations")
if homes then
	for _, home in ipairs(homes:GetChildren()) do
		local props = home:IsA("Model") and home:FindFirstChild("ChocoChaosSalvageProps")
		if props then
			for _, model in ipairs(props:GetChildren()) do
				if decorateSalvage(model) then homeSalvageCount += 1 end
			end
		end
	end
end

local carryCount = decorateCarryTools()
local defenseCount = decorateDefenseTemplates()

print(string.format(
	"[ChocoChaos] Ultimate 3D model finish: chocolates=%d, pickups=%d, candy props=%d, rigs=%d, workshop fixtures=%d, crafting=%s, town scrapper=%s, bakery fixtures=%d, town props=%d, salvage templates+home props=%d, carry=%d, defenses=%d.",
	chocolateCount, pickupCount, weaponCount, rigCount, workshopCount, tostring(craftingReady),
	tostring(scrapperReady), bakeryCount, townAssetCount, salvageCount + homeSalvageCount, carryCount, defenseCount
))
print("[ChocoChaos] Visual-only. New detail parts cannot collide, touch, or be queried; existing gameplay behavior is unchanged.")
