-- CHOCO CHAOS — second-stage 3D craftsmanship pass.
-- Run in Studio Edit mode AFTER Phase1UltimateAssetRealismPass.luau.
-- Adds a separate, rerunnable layer of model-specific geometry and finishing.
-- Uses native Roblox geometry/materials; it is high-detail stylized 3D, not imported photoreal meshes.
-- Every new detail piece is decorative only: no collision, touch, or query.
-- Existing gameplay, hitboxes, prompts, prices, stats, and saved map geometry are preserved.

local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local C = {
	Dark = Color3.fromRGB(42, 27, 27),
	Cocoa = Color3.fromRGB(83, 47, 38),
	Milk = Color3.fromRGB(145, 91, 62),
	Cream = Color3.fromRGB(255, 236, 203),
	Gold = Color3.fromRGB(224, 175, 94),
	Pink = Color3.fromRGB(225, 112, 145),
	Mint = Color3.fromRGB(112, 198, 157),
	Blue = Color3.fromRGB(104, 159, 205),
	Purple = Color3.fromRGB(157, 119, 197),
	Steel = Color3.fromRGB(112, 128, 138),
	Glass = Color3.fromRGB(196, 231, 231),
	Wood = Color3.fromRGB(122, 78, 51),
	Red = Color3.fromRGB(196, 76, 77),
}

local OWNER_ATTRIBUTE = "ChocoChaosCraftsmanshipOwner"

local function detailFolder(parent, name)
	if not parent then return nil end
	local old = parent:FindFirstChild(name)
	if old and old:GetAttribute(OWNER_ATTRIBUTE) ~= true then
		warn("[ChocoChaos] Preserving unowned folder:", old:GetFullName())
		return nil
	end
	if not old then
		old = Instance.new("Folder")
		old.Name = name
		old:SetAttribute(OWNER_ATTRIBUTE, true)
		old.Parent = parent
	else
		for _, child in ipairs(old:GetChildren()) do child:Destroy() end
	end
	return old
end

local function makePart(parent, name, size, cf, color, material, shape, transparency, reflectance)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, cf
	p.Color = color or C.Cocoa
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	p.CastShadow = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Transparency, p.Reflectance = transparency or 0, reflectance or 0
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

local function makeWelded(parent, host, name, size, offset, color, material, shape, rotation)
	local p = Instance.new("Part")
	p.Name, p.Size = name, size
	p.CFrame = host.CFrame * CFrame.new(offset) * (rotation or CFrame.identity)
	p.Color, p.Material = color or C.Cocoa, material or Enum.Material.SmoothPlastic
	p.Anchored, p.Massless = false, true
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	p.CastShadow = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = host, p, p
	return p
end

local function rod(parent, name, a, b, diameter, color, material)
	local length = (b - a).Magnitude
	if length < 0.025 then return nil end
	local cf = CFrame.lookAt((a + b) * 0.5, b) * CFrame.Angles(math.rad(90), 0, 0)
	return makePart(parent, name, Vector3.new(diameter, length, diameter), cf, color, material, Enum.PartType.Cylinder)
end

local function localRod(parent, frame, name, a, b, diameter, color, material)
	return rod(parent, name, frame:PointToWorldSpace(a), frame:PointToWorldSpace(b), diameter, color, material)
end

local function addBolt(parent, frame, name, offset, diameter, color)
	return makePart(parent, name, Vector3.new(diameter, diameter, diameter),
		frame * CFrame.new(offset), color or C.Gold, Enum.Material.Metal, Enum.PartType.Ball)
end

local function addLabel(panel, heading, caption, accentColor)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Craftsmanship Enamel Label"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 48
	gui.LightInfluence = 0
	gui.Parent = panel
	local base = Instance.new("Frame")
	base.Size = UDim2.fromScale(1, 1)
	base.BackgroundColor3 = C.Dark
	base.BorderSizePixel = 0
	base.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Parent = accentColor or C.Gold, 2, base
	local title = Instance.new("TextLabel")
	title.Position, title.Size = UDim2.fromScale(0.05, 0.11), UDim2.fromScale(0.9, 0.48)
	title.BackgroundTransparency = 1
	title.Text, title.TextColor3 = heading, C.Cream
	title.Font, title.TextScaled = Enum.Font.GothamBlack, true
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Parent = base
	local sub = Instance.new("TextLabel")
	sub.Position, sub.Size = UDim2.fromScale(0.05, 0.64), UDim2.fromScale(0.9, 0.23)
	sub.BackgroundTransparency = 1
	sub.Text, sub.TextColor3 = caption, accentColor or C.Gold
	sub.Font, sub.TextScaled = Enum.Font.GothamBold, true
	sub.TextTruncate = Enum.TextTruncate.AtEnd
	sub.Parent = base
end

local function accent(index)
	local palette = {C.Gold, C.Pink, C.Mint, C.Blue, C.Purple}
	return palette[((index - 1) % #palette) + 1]
end

local function addArc(parent, frame, name, radiusX, radiusZ, y, thickness, tint, material, firstAngle, lastAngle, segments)
	local previous
	for step = 0, segments do
		local angle = firstAngle + (lastAngle - firstAngle) * step / segments
		local point = Vector3.new(math.cos(angle) * radiusX, y, math.sin(angle) * radiusZ)
		if previous then localRod(parent, frame, name, previous, point, thickness, tint, material) end
		previous = point
	end
end

local function decorateChocolate(model, index)
	if not model:IsA("Model") or model:GetAttribute("ChocoChaosGeneratedChocolate") ~= true then return false end
	local detail = detailFolder(model, "ChocoChaosCraftsmanshipChocolate")
	if not detail then return false end
	local cf, size = model:GetBoundingBox()
	if size.Magnitude < 0.1 then return false end
	local halfX, halfY, halfZ = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
	local trayWidth, trayDepth = math.max(1.4, size.X * 1.18), math.max(1.1, size.Z * 1.2)
	local trayY = -halfY - 0.16
	local accentColor = accent(index)

	-- Layered presentation tray, brass lip, underside and rounded feet.
	makePart(detail, "Chocolate Display Tray Foot", Vector3.new(trayWidth * 0.92, 0.12, trayDepth * 0.92),
		cf * CFrame.new(0, trayY - 0.09, 0), C.Dark, Enum.Material.WoodPlanks)
	makePart(detail, "Chocolate Display Tray Inset", Vector3.new(trayWidth * 0.96, 0.07, trayDepth * 0.96),
		cf * CFrame.new(0, trayY - 0.015, 0), C.Cocoa, Enum.Material.SmoothPlastic)
	for side = -1, 1, 2 do
		makePart(detail, "Tray Long Brass Lip", Vector3.new(trayWidth, 0.09, 0.055),
			cf * CFrame.new(0, trayY + 0.035, side * trayDepth * 0.49), C.Gold, Enum.Material.Metal)
		makePart(detail, "Tray Short Brass Lip", Vector3.new(0.055, 0.09, trayDepth),
			cf * CFrame.new(side * trayWidth * 0.49, trayY + 0.035, 0), C.Gold, Enum.Material.Metal)
	end
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			makePart(detail, "Tray Brass Foot", Vector3.new(0.18, 0.13, 0.18),
				cf * CFrame.new(x * trayWidth * 0.4, trayY - 0.16, z * trayDepth * 0.4),
				C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
	end

	-- Each confection style receives a different physical finish.
	local style = (index - 1) % 10
	if style == 0 or style == 3 then
		for row = -1, 1 do
			local z = row * halfZ * 0.42
			localRod(detail, cf, "Raised Ganache Piping", Vector3.new(-halfX * 0.78, halfY + 0.065, z),
				Vector3.new(halfX * 0.78, halfY + 0.065, z), math.max(0.045, size.Y * 0.05), accentColor, Enum.Material.Glass)
		end
		for column = -1, 1 do
			local x = column * halfX * 0.4
			localRod(detail, cf, "Chocolate Segment Divider", Vector3.new(x, halfY + 0.07, -halfZ * 0.78),
				Vector3.new(x, halfY + 0.07, halfZ * 0.78), 0.035, C.Dark, Enum.Material.SmoothPlastic)
		end
	elseif style == 1 or style == 4 then
		addArc(detail, cf, "Truffle Ganache Drizzle", halfX * 0.68, halfZ * 0.68, halfY + 0.12,
			0.075, accentColor, Enum.Material.Glass, 0, math.pi * 1.75, 18)
		for pearl = 1, 5 do
			local angle = math.pi * 2 * pearl / 5
			makePart(detail, "Truffle Sugar Pearl", Vector3.new(0.15, 0.15, 0.15),
				cf * CFrame.new(math.cos(angle) * halfX * 0.55, halfY + 0.16, math.sin(angle) * halfZ * 0.55),
				C.Cream, Enum.Material.Glass, Enum.PartType.Ball)
		end
	elseif style == 2 or style == 9 then
		for ring = 1, 2 do
			addArc(detail, cf, "Bonbon Shell Inlay", halfX * (0.42 + ring * 0.1), halfZ * (0.42 + ring * 0.1),
				halfY + 0.09 + ring * 0.035, 0.045, ring == 1 and C.Gold or accentColor,
				Enum.Material.Metal, 0, math.pi * 2, 22)
		end
	elseif style == 5 then
		for stripe = -2, 2 do
			local x = stripe * halfX * 0.22
			localRod(detail, cf, "Lollipop Spiral Inlay", Vector3.new(x, halfY + 0.12, -halfZ * 0.5),
				Vector3.new(-x, halfY + 0.12, halfZ * 0.5), 0.06, stripe % 2 == 0 and C.Cream or accentColor, Enum.Material.Glass)
		end
	elseif style == 6 then
		addArc(detail, cf, "Frosted Ring Piping", halfX * 0.62, halfZ * 0.62, halfY + 0.1,
			0.07, C.Cream, Enum.Material.Glass, 0, math.pi * 2, 24)
	elseif style == 7 then
		for nut = 1, 7 do
			local angle = math.pi * 2 * nut / 7
			makePart(detail, "Praline Roasted Nut", Vector3.new(0.2, 0.13, 0.16),
				cf * CFrame.new(math.cos(angle) * halfX * 0.48, halfY + 0.12, math.sin(angle) * halfZ * 0.48),
				C.Gold, Enum.Material.Wood, Enum.PartType.Ball)
		end
	else
		for pearl = 1, 8 do
			local angle = math.pi * 2 * pearl / 8
			makePart(detail, "Cluster Pearl Accent", Vector3.new(0.13, 0.13, 0.13),
				cf * CFrame.new(math.cos(angle) * halfX * 0.58, halfY + 0.1, math.sin(angle) * halfZ * 0.58),
				pearl % 2 == 0 and C.Cream or accentColor, Enum.Material.Glass, Enum.PartType.Ball)
		end
	end
	makePart(detail, "Chocolate Maker Medallion", Vector3.new(0.3, 0.07, 0.3),
		cf * CFrame.new(0, halfY + 0.16, -halfZ * 0.52), C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
	for side = -1, 1, 2 do
		addBolt(detail, cf, "Foil Pin", Vector3.new(side * halfX * 0.76, halfY * 0.08, -halfZ - 0.03), 0.09, C.Gold)
	end
	model:SetAttribute("ChocoChaosCraftsmanshipFinished", true)
	model:SetAttribute("ChocoChaosCraftsmanshipParts", #detail:GetChildren())
	return true
end

local function decoratePickup(model, index)
	if not model:IsA("Model") or model:GetAttribute("ChocoChaosGeneratedItemModel") ~= true then return false end
	local detail = detailFolder(model, "ChocoChaosCraftsmanshipPickup")
	if not detail then return false end
	local cf, size = model:GetBoundingBox()
	local id = model.Name
	local sx, sy, sz = size.X, size.Y, size.Z
	local tint = accent(index)

	if id == "Bandage" then
		for wrap = 1, 5 do
			makePart(detail, "Gauze Roll Winding", Vector3.new(sx * 0.9, 0.045, sz * 1.04),
				cf * CFrame.new(0, -sy * 0.24 + wrap * sy * 0.1, 0), C.Cream, Enum.Material.Fabric)
		end
		makePart(detail, "Sterile Fabric Tab", Vector3.new(sx * 0.72, 0.08, sz * 0.18),
			cf * CFrame.new(0, sy * 0.47, -sz * 0.52), C.Mint, Enum.Material.Fabric)
	elseif id == "FirstAidKit" or id == "RevivalKit" or id == "TurretAmmoBox" then
		for side = -1, 1, 2 do
			makePart(detail, "Case Edge Bevel", Vector3.new(0.12, sy * 0.9, sz * 0.9),
				cf * CFrame.new(side * sx * 0.49, 0, 0), C.Gold, Enum.Material.Metal)
			for vertical = -1, 1, 2 do
				addBolt(detail, cf, "Case Hinge Rivet", Vector3.new(side * sx * 0.44, vertical * sy * 0.34, -sz * 0.52), 0.11, C.Cream)
			end
		end
		makePart(detail, "Case Lid Seam", Vector3.new(sx * 0.92, 0.045, 0.055),
			cf * CFrame.new(0, sy * 0.27, -sz * 0.54), C.Dark, Enum.Material.Metal)
		makePart(detail, "Case Handle Grip", Vector3.new(sx * 0.34, 0.13, 0.16),
			cf * CFrame.new(0, sy * 0.59, 0), C.Dark, Enum.Material.Fabric)
		for side = -1, 1, 2 do
			makePart(detail, "Handle Mount", Vector3.new(0.12, 0.18, 0.14),
				cf * CFrame.new(side * sx * 0.2, sy * 0.5, 0), C.Gold, Enum.Material.Metal)
		end
		if id == "FirstAidKit" then
			makePart(detail, "Cross Enamel Inset", Vector3.new(sx * 0.48, sy * 0.08, 0.06),
				cf * CFrame.new(0, sy * 0.05, -sz * 0.56), C.Cream, Enum.Material.SmoothPlastic)
		elseif id == "RevivalKit" then
			for ring = 1, 2 do
				makePart(detail, "Revival Core Concentric Ring", Vector3.new(sx * (0.7 - ring * 0.12), 0.06, sz * (0.7 - ring * 0.12)),
					cf * CFrame.new(0, sy * 0.61 + ring * 0.04, 0), ring == 1 and C.Gold or C.Mint,
					Enum.Material.Metal, Enum.PartType.Cylinder)
			end
		else
			makePart(detail, "Sugar Cell Crate Stripe", Vector3.new(sx * 0.13, sy * 0.88, 0.06),
				cf * CFrame.new(0, 0, -sz * 0.55), C.Gold, Enum.Material.Metal)
		end
	else
		makePart(detail, "Potion Liquid Meniscus", Vector3.new(sx * 0.62, 0.08, sz * 0.62),
			cf * CFrame.new(0, -sy * 0.12, 0), tint, Enum.Material.Glass, Enum.PartType.Cylinder, 0.12, 0.08)
		makePart(detail, "Potion Neck Seal", Vector3.new(sx * 0.76, 0.11, sz * 0.76),
			cf * CFrame.new(0, sy * 0.52, 0), C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
		makePart(detail, "Potion Stopper Crown", Vector3.new(sx * 0.58, sy * 0.13, sz * 0.58),
			cf * CFrame.new(0, sy * 0.7, 0), C.Wood, Enum.Material.Wood, Enum.PartType.Cylinder)
		makePart(detail, "Potion Glass Highlight", Vector3.new(sx * 0.11, sy * 0.42, 0.06),
			cf * CFrame.new(-sx * 0.25, -sy * 0.12, -sz * 0.51), C.Glass, Enum.Material.Glass, nil, 0.18, 0.12)
		local label = makePart(detail, "Potion Bottle Inset Label", Vector3.new(sx * 0.68, sy * 0.25, 0.045),
			cf * CFrame.new(0, -sy * 0.04, -sz * 0.53), C.Dark, Enum.Material.Metal)
		addLabel(label, string.upper(tostring(model:GetAttribute("DisplayName") or id)), "CHOCO CHAOS TONIC", tint)
		for bubble = 1, 3 do
			makePart(detail, "Potion Bubble Highlight", Vector3.new(0.09, 0.09, 0.09),
				cf * CFrame.new((bubble - 2) * sx * 0.16, -sy * 0.25 + bubble * 0.13, -sz * 0.49),
				C.Cream, Enum.Material.Glass, Enum.PartType.Ball)
		end
	end
	model:SetAttribute("ChocoChaosCraftsmanshipFinished", true)
	model:SetAttribute("ChocoChaosCraftsmanshipParts", #detail:GetChildren())
	return true
end

local function decorateRig(model, folderName)
	if not model:IsA("Model") then return false end
	if model:GetAttribute("ChocoChaosGeneratedRig") ~= true and model:GetAttribute("ChocoChaosGeneratedCustomer") ~= true then return false end
	local torso = model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
	local head = model:FindFirstChild("Head")
	if not torso or not head or not torso:IsA("BasePart") or not head:IsA("BasePart") then return false end
	local detail = detailFolder(model, "ChocoChaosCraftsmanshipRig")
	if not detail then return false end
	local scale = math.clamp(tonumber(model:GetAttribute("ChocoChaosRigScale")) or 1, 0.65, 2.2)
	local front, width, height = -torso.Size.Z * 0.5, torso.Size.X, torso.Size.Y
	local tint = accent(#model.Name + #tostring(folderName or ""))

	makeWelded(detail, torso, "Tailored Outer Waistcoat", Vector3.new(width * 0.7, height * 0.56, 0.075) * scale,
		Vector3.new(0, 0.02, front - 0.065), C.Cocoa, Enum.Material.Fabric)
	for side = -1, 1, 2 do
		makeWelded(detail, torso, "Waistcoat Piping", Vector3.new(0.045, height * 0.52, 0.045) * scale,
			Vector3.new(side * width * 0.34, 0.02, front - 0.115), C.Gold, Enum.Material.Metal)
		makeWelded(detail, torso, "Shoulder Epaulette", Vector3.new(0.46, 0.18, 0.42) * scale,
			Vector3.new(side * width * 0.48, height * 0.42, 0), tint, Enum.Material.Fabric)
		makeWelded(detail, torso, "Shoulder Gem Rivet", Vector3.new(0.14, 0.14, 0.14) * scale,
			Vector3.new(side * width * 0.48, height * 0.43, front - 0.06), C.Gold, Enum.Material.Metal, Enum.PartType.Ball)
	end
	for button = 1, 3 do
		makeWelded(detail, torso, "Waistcoat Button", Vector3.new(0.11, 0.11, 0.055) * scale,
			Vector3.new(0.06, height * 0.18 - button * 0.18, front - 0.12), C.Gold, Enum.Material.Metal, Enum.PartType.Ball)
	end
	makeWelded(detail, torso, "Waistcoat Waist Seam", Vector3.new(width * 0.72, 0.045, 0.05) * scale,
		Vector3.new(0, -height * 0.23, front - 0.11), C.Cream, Enum.Material.Fabric)

	for side = -1, 1, 2 do
		makeWelded(detail, head, "Candy Cheek Stud", Vector3.new(0.1, 0.1, 0.08) * scale,
			Vector3.new(side * head.Size.X * 0.28, -head.Size.Y * 0.14, -head.Size.Z * 0.51), tint, Enum.Material.Glass, Enum.PartType.Ball)
		makeWelded(detail, head, "Brow Accent", Vector3.new(head.Size.X * 0.22, 0.055, 0.05) * scale,
			Vector3.new(side * head.Size.X * 0.19, head.Size.Y * 0.16, -head.Size.Z * 0.52), C.Dark, Enum.Material.SmoothPlastic)
	end
	for _, limbName in ipairs({"Left Arm", "Right Arm", "Left Leg", "Right Leg", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg"}) do
		local limb = model:FindFirstChild(limbName)
		if limb and limb:IsA("BasePart") then
			makeWelded(detail, limb, "Tailored Limb Cuff", Vector3.new(limb.Size.X * 1.03, 0.075, limb.Size.Z * 1.03),
				Vector3.new(0, -limb.Size.Y * 0.34, 0), C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
	end
	model:SetAttribute("ChocoChaosCraftsmanshipFinished", true)
	model:SetAttribute("ChocoChaosCraftsmanshipParts", #detail:GetChildren())
	return true
end

local function decorateFantasyTool(tool, index)
	if not tool:IsA("Tool") or tool:GetAttribute("ChocoChaosGeneratedTemplate") ~= true then return false end
	local handle = tool:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then return false end
	local detail = detailFolder(tool, "ChocoChaosCraftsmanshipFantasyProp")
	if not detail then return false end
	local s, tint = handle.Size, accent(index)
	local melee = tool:GetAttribute("WeaponClass") == "Melee" or tool.Name == "Lollipop Hammer" or tool.Name == "Sword"

	-- Large confectionery crest, wafer spine and gem fittings; no real-world mechanisms.
	makeWelded(detail, handle, "Large Candy Crest", Vector3.new(s.X * 0.72, s.Y * 0.22, s.Z * 0.34),
		Vector3.new(0, s.Y * 0.38, -s.Z * 0.44), tint, Enum.Material.Metal, Enum.PartType.Ball)
	makeWelded(detail, handle, "Raised Wafer Spine", Vector3.new(s.X * 0.2, s.Y * 0.08, s.Z * 0.74),
		Vector3.new(0, s.Y * 0.48, -s.Z * 0.18), C.Cream, Enum.Material.WoodPlanks)
	for side = -1, 1, 2 do
		makeWelded(detail, handle, "Bonbon Side Ornament", Vector3.new(s.X * 0.23, s.Y * 0.25, s.Z * 0.2),
			Vector3.new(side * s.X * 0.43, s.Y * 0.14, -s.Z * 0.34), C.Gold, Enum.Material.Metal, Enum.PartType.Ball)
	end
	for band = 1, 4 do
		makeWelded(detail, handle, "Wrapped Candy Grip Band", Vector3.new(s.X * 0.94, s.Y * 0.055, s.Z * 0.08),
			Vector3.new(0, -s.Y * 0.42 + band * s.Y * 0.14, 0), band % 2 == 0 and C.Gold or C.Cream, Enum.Material.Fabric)
	end
	if melee then
		makeWelded(detail, handle, "Pommel Bonbon", Vector3.new(s.X * 0.4, s.Y * 0.3, s.Z * 0.38),
			Vector3.new(0, -s.Y * 0.58, 0), tint, Enum.Material.Glass, Enum.PartType.Ball)
	else
		makeWelded(detail, handle, "Floating Sugar Crystal", Vector3.new(s.X * 0.42, s.Y * 0.34, s.Z * 0.32),
			Vector3.new(0, s.Y * 0.72, -s.Z * 0.54), C.Mint, Enum.Material.Neon, Enum.PartType.Ball)
		for bead = 1, 3 do
			makeWelded(detail, handle, "Candy Bead", Vector3.new(s.X * 0.13, s.Y * 0.13, s.Z * 0.13),
				Vector3.new((bead - 2) * s.X * 0.25, s.Y * 0.68, -s.Z * 0.58), C.Cream, Enum.Material.Glass, Enum.PartType.Ball)
		end
	end
	tool:SetAttribute("FictionalNonFunctionalProp", true)
	tool:SetAttribute("ChocoChaosCraftsmanshipFinished", true)
	tool:SetAttribute("ChocoChaosCraftsmanshipParts", #detail:GetChildren())
	return true
end

local function decorateCarryTool(tool)
	if not tool:IsA("Tool") or tool:GetAttribute("ChocoChaosGeneratedCarryTool") ~= true then return false end
	local handle = tool:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then return false end
	local detail = detailFolder(tool, "ChocoChaosCraftsmanshipCarry")
	if not detail then return false end
	local s = handle.Size
	for side = -1, 1, 2 do
		makeWelded(detail, handle, "Double Stitch Seam", Vector3.new(0.035, s.Y * 0.78, 0.035),
			Vector3.new(side * s.X * 0.37, 0, -s.Z * 0.53), C.Cream, Enum.Material.Fabric)
		makeWelded(detail, handle, "Brass Strap Buckle", Vector3.new(0.18, 0.24, 0.1),
			Vector3.new(side * s.X * 0.38, s.Y * 0.34, -s.Z * 0.58), C.Gold, Enum.Material.Metal)
	end
	for stitch = 1, 5 do
		makeWelded(detail, handle, "Bottom Reinforced Stitch", Vector3.new(s.X * 0.07, 0.035, 0.035),
			Vector3.new((stitch - 3) * s.X * 0.18, -s.Y * 0.36, -s.Z * 0.54), C.Cream, Enum.Material.Fabric)
	end
	makeWelded(detail, handle, "Raised Equipment Maker Patch", Vector3.new(s.X * 0.48, s.Y * 0.26, 0.055),
		Vector3.new(0, s.Y * 0.1, -s.Z * 0.54), C.Dark, Enum.Material.Fabric)
	tool:SetAttribute("ChocoChaosCraftsmanshipFinished", true)
	tool:SetAttribute("ChocoChaosCraftsmanshipParts", #detail:GetChildren())
	return true
end

local function decorateSalvage(model)
	if not model:IsA("Model") then return false end
	if model:GetAttribute("ChocoChaosGeneratedSalvage") ~= true
		and model:GetAttribute("Salvageable") ~= true
		and model:GetAttribute("ChocoChaosGeneratedTownAsset") ~= true then return false end
	local detail = detailFolder(model, "ChocoChaosCraftsmanshipSalvage")
	if not detail then return false end
	local cf, size = model:GetBoundingBox()
	local low = string.lower(model.Name)
	local isMetal = string.find(low, "metal") ~= nil or string.find(low, "can") ~= nil or string.find(low, "lamp") ~= nil
	local tint = isMetal and C.Steel or C.Gold
	local yTop, yBottom = size.Y * 0.5, -size.Y * 0.5

	if string.find(low, "chair") or string.find(low, "table") or string.find(low, "shelf") then
		for side = -1, 1, 2 do
			localRod(detail, cf, "Woodgrain Inlay", Vector3.new(-size.X * 0.4, yTop * 0.72, side * size.Z * 0.48),
				Vector3.new(size.X * 0.4, yTop * 0.72, side * size.Z * 0.48), 0.035, C.Milk, Enum.Material.Wood)
		end
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				addBolt(detail, cf, "Furniture Brass Screw", Vector3.new(x * size.X * 0.42, yTop * 0.75, z * size.Z * 0.42), 0.09, C.Gold)
				makePart(detail, "Furniture Foot Cap", Vector3.new(0.16, 0.12, 0.16),
					cf * CFrame.new(x * size.X * 0.38, yBottom - 0.035, z * size.Z * 0.36), C.Steel, Enum.Material.Metal)
			end
		end
	else
		for side = -1, 1, 2 do
			makePart(detail, "Salvage Reinforcement Band", Vector3.new(0.08, size.Y * 0.9, size.Z * 1.02),
				cf * CFrame.new(side * size.X * 0.48, 0, 0), C.Steel, Enum.Material.Metal)
			for rivet = 1, 3 do
				addBolt(detail, cf, "Salvage Rivet", Vector3.new(side * size.X * 0.48, (rivet - 2) * size.Y * 0.28, -size.Z * 0.52), 0.09, tint)
			end
		end
	end
	model:SetAttribute("ChocoChaosCraftsmanshipFinished", true)
	model:SetAttribute("ChocoChaosCraftsmanshipParts", #detail:GetChildren())
	return true
end

local function decorateDefense(model)
	if not model:IsA("Model") or model:GetAttribute("ChocoChaosGeneratedTemplate") ~= true then return false end
	local detail = detailFolder(model, "ChocoChaosCraftsmanshipDefense")
	if not detail then return false end
	local base = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	if not base then return false end
	local cf, size = base.CFrame, base.Size
	makePart(detail, "Defense Pedestal Footprint", Vector3.new(size.X * 1.18, 0.12, size.Z * 1.18),
		cf * CFrame.new(0, -size.Y * 0.56, 0), C.Dark, Enum.Material.Metal)
	for side = -1, 1, 2 do
		makePart(detail, "Candy Enamel Armour Rail", Vector3.new(0.12, size.Y * 0.72, size.Z * 0.68),
			cf * CFrame.new(side * size.X * 0.52, 0, 0), accent(side + 2), Enum.Material.Metal)
		for rivet = -1, 1 do
			addBolt(detail, cf, "Defense Armour Rivet",
				Vector3.new(side * size.X * 0.55, rivet * size.Y * 0.28, -size.Z * 0.38), 0.12, C.Gold)
		end
	end
	local core = makePart(detail, "Candy Core Jewel", Vector3.new(0.38, 0.38, 0.38),
		cf * CFrame.new(0, size.Y * 0.55, -size.Z * 0.54), C.Mint, Enum.Material.Neon, Enum.PartType.Ball)
	core:SetAttribute("ChocoAmbientMotion", "Pulse")
	model:SetAttribute("ChocoChaosCraftsmanshipFinished", true)
	model:SetAttribute("ChocoChaosCraftsmanshipParts", #detail:GetChildren())
	return true
end

local function decorateMachines(town, lobby)
	local total = 0
	local shop = town and town:FindFirstChild("Chocolate Shop")
	local upgrade = shop and shop:FindFirstChild("Chocolate Shop Phase1 Upgrade")
	local fixtures = upgrade and upgrade:FindFirstChild("Interior Fixtures")
	if fixtures then
		local detail = detailFolder(fixtures, "ChocoChaosCraftsmanshipWorkshopDetail")
		if detail then
			for _, name in ipairs({"Chocolate Mixer Bowl", "Creature Scrapper Bowl"}) do
				local host = fixtures:FindFirstChild(name)
				if host and host:IsA("BasePart") then
					local cf, size = host.CFrame, host.Size
					for side = -1, 1, 2 do
						makePart(detail, name .. " Reinforced Outer Band", Vector3.new(size.X * 1.06, 0.14, size.Z * 1.06),
							cf * CFrame.new(0, side * size.Y * 0.31, 0), C.Steel, Enum.Material.Metal, Enum.PartType.Cylinder)
						for stud = 1, 4 do
							local angle = math.pi * 2 * stud / 4
							addBolt(detail, cf, name .. " Rim Rivet",
								Vector3.new(math.cos(angle) * size.X * 0.43, side * size.Y * 0.34, math.sin(angle) * size.Z * 0.43), 0.11, C.Gold)
						end
					end
					makePart(detail, name .. " Glazed Inner Surface", Vector3.new(size.X * 0.68, 0.07, size.Z * 0.68),
						cf * CFrame.new(0, size.Y * 0.38, 0),
						name == "Chocolate Mixer Bowl" and C.Milk or C.Purple, Enum.Material.Glass, Enum.PartType.Cylinder, 0.14, 0.1)
					total += 1
				end
			end
			local mixer = fixtures:FindFirstChild("Chocolate Mixer Bowl")
			if mixer and mixer:IsA("BasePart") then
				local cf, size = mixer.CFrame, mixer.Size
				makePart(detail, "Mixer Static Paddle Hub", Vector3.new(0.38, 0.16, 0.38),
					cf * CFrame.new(0, size.Y * 0.46, 0), C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
				for bladeIndex = 0, 2 do
					local angle = math.rad(bladeIndex * 120)
					makePart(detail, "Mixer Decorative Paddle", Vector3.new(size.X * 0.42, 0.08, 0.17),
						cf * CFrame.new(math.cos(angle) * size.X * 0.14, size.Y * 0.48, math.sin(angle) * size.Z * 0.14)
							* CFrame.Angles(0, angle, math.rad(-8)), C.Cream, Enum.Material.Metal)
				end
			end
			local scrapper = fixtures:FindFirstChild("Creature Scrapper Bowl")
			if scrapper and scrapper:IsA("BasePart") then
				local cf, size = scrapper.CFrame, scrapper.Size
				local gaugeCf = cf * CFrame.new(size.X * 0.38, size.Y * 0.42, -size.Z * 0.51) * CFrame.Angles(math.rad(90), 0, 0)
				makePart(detail, "Scrapper Enamel Status Gauge", Vector3.new(0.54, 0.12, 0.54),
					gaugeCf, C.Dark, Enum.Material.Metal, Enum.PartType.Cylinder)
				makePart(detail, "Scrapper Gauge Glass", Vector3.new(0.4, 0.07, 0.4),
					gaugeCf * CFrame.new(0, -0.08, 0), C.Glass, Enum.Material.Glass, Enum.PartType.Cylinder, 0.3, 0.1)
			end
		end
	end

	local bakery = lobby and lobby:FindFirstChild("Choco Bakery Kiosk")
	if bakery then
		local detail = detailFolder(bakery, "ChocoChaosCraftsmanshipBakeryDetail")
		if detail then
			local oven = bakery:FindFirstChild("Bakery Oven")
			if oven and oven:IsA("BasePart") then
				local cf, size = oven.CFrame, oven.Size
				makePart(detail, "Oven Door Raised Bezel", Vector3.new(size.X * 0.5, size.Y * 0.34, 0.1),
					cf * CFrame.new(0, -size.Y * 0.08, -size.Z * 0.57), C.Steel, Enum.Material.Metal)
				makePart(detail, "Oven Door Glass Inner Pane", Vector3.new(size.X * 0.43, size.Y * 0.27, 0.05),
					cf * CFrame.new(0, -size.Y * 0.08, -size.Z * 0.64), C.Glass, Enum.Material.Glass, nil, 0.28, 0.08)
				rod(detail, "Oven Door Brass Handle",
					cf:PointToWorldSpace(Vector3.new(-size.X * 0.18, -size.Y * 0.28, -size.Z * 0.68)),
					cf:PointToWorldSpace(Vector3.new(size.X * 0.18, -size.Y * 0.28, -size.Z * 0.68)), 0.095, C.Gold, Enum.Material.Metal)
			end
			local mixer = bakery:FindFirstChild("Chocolate Mixer Bowl")
			if mixer and mixer:IsA("BasePart") then
				local cf, size = mixer.CFrame, mixer.Size
				for ring = 1, 2 do
					makePart(detail, "Bakery Mixer Bowl Lip", Vector3.new(size.X * (1.02 + ring * 0.03), 0.08, size.Z * (1.02 + ring * 0.03)),
						cf * CFrame.new(0, size.Y * (0.53 + ring * 0.05), 0),
						ring == 1 and C.Gold or C.Steel, Enum.Material.Metal, Enum.PartType.Cylinder)
				end
			end
			total += 1
		end
	end
	return total
end

local function decorateCraftingTable(town)
	local model = town and town:FindFirstChild("Crafting Table")
	local worktop = model and model:FindFirstChild("Crafting Table Worktop")
	if not model or not model:IsA("Model") or not worktop or not worktop:IsA("BasePart") then return false end
	local detail = detailFolder(model, "ChocoChaosCraftsmanshipCrafting")
	if not detail then return false end
	local cf, size = worktop.CFrame, worktop.Size
	for side = -1, 1, 2 do
		makePart(detail, "Craft Bench Rear Rail", Vector3.new(size.X * 0.88, 0.12, 0.14),
			cf * CFrame.new(0, size.Y * 0.7, side * size.Z * 0.38), C.Wood, Enum.Material.WoodPlanks)
		for screw = -1, 1, 2 do
			addBolt(detail, cf, "Craft Bench Screw", Vector3.new(side * size.X * 0.43, size.Y * 0.58, screw * size.Z * 0.42), 0.1, C.Gold)
		end
	end
	for item = 1, 3 do
		local x = (item - 2) * size.X * 0.28
		makePart(detail, "Crafting Ingredient Well", Vector3.new(0.56, 0.18, 0.56),
			cf * CFrame.new(x, size.Y * 0.64, size.Z * 0.18), C.Steel, Enum.Material.Metal, Enum.PartType.Cylinder)
		makePart(detail, "Crafting Ingredient Center", Vector3.new(0.32, 0.09, 0.32),
			cf * CFrame.new(x, size.Y * 0.75, size.Z * 0.18),
			item == 1 and C.Pink or (item == 2 and C.Mint or C.Gold), Enum.Material.Glass, Enum.PartType.Ball)
	end
	makePart(detail, "Crafting Scoop Handle", Vector3.new(0.08, size.X * 0.22, 0.08),
		cf * CFrame.new(size.X * 0.36, size.Y * 0.68, -size.Z * 0.2) * CFrame.Angles(0, 0, math.rad(65)),
		C.Gold, Enum.Material.Metal, Enum.PartType.Cylinder)
	makePart(detail, "Crafting Scoop Head", Vector3.new(0.27, 0.12, 0.24),
		cf * CFrame.new(size.X * 0.45, size.Y * 0.76, -size.Z * 0.12), C.Steel, Enum.Material.Metal, Enum.PartType.Ball)
	model:SetAttribute("ChocoChaosCraftsmanshipFinished", true)
	model:SetAttribute("ChocoChaosCraftsmanshipParts", #detail:GetChildren())
	return true
end

local function decorateTownScrapper(town)
	local model = town and town:FindFirstChild("ChocoChaosScrapper")
	local base = model and model:FindFirstChild("Scrapper Base")
	if not model or not model:IsA("Model") or not base or not base:IsA("BasePart") then return false end
	local detail = detailFolder(model, "ChocoChaosCraftsmanshipTownScrapper")
	if not detail then return false end
	local cf, size = base.CFrame, base.Size
	for side = -1, 1, 2 do
		makePart(detail, "Scrapper Side Armour Panel", Vector3.new(0.16, size.Y * 0.78, size.Z * 0.82),
			cf * CFrame.new(side * size.X * 0.52, 0, 0), C.Steel, Enum.Material.DiamondPlate)
		makePart(detail, "Scrapper Brass Service Rail", Vector3.new(0.09, size.Y * 0.72, 0.08),
			cf * CFrame.new(side * size.X * 0.61, 0, -size.Z * 0.44), C.Gold, Enum.Material.Metal)
	end
	local hopper = makePart(detail, "Scrapper Decorative Feed Hopper", Vector3.new(size.X * 0.56, 0.48, size.Z * 0.42),
		cf * CFrame.new(0, size.Y * 0.55, size.Z * 0.08), C.Dark, Enum.Material.Metal)
	for stud = 1, 4 do
		local x = (stud - 2.5) * size.X * 0.14
		addBolt(detail, hopper.CFrame, "Feed Hopper Rivet", Vector3.new(x, 0.2, -size.Z * 0.2), 0.09, C.Gold)
	end
	local console = makePart(detail, "Scrapper Status Console", Vector3.new(size.X * 0.52, 0.34, 0.1),
		cf * CFrame.new(0, size.Y * 0.25, -size.Z * 0.55), C.Dark, Enum.Material.Metal)
	addLabel(console, "SCRAPPER", "SALVAGE PROCESSING", C.Mint)
	for lamp = 1, 3 do
		makePart(detail, "Scrapper Status Lamp", Vector3.new(0.12, 0.12, 0.08),
			cf * CFrame.new((lamp - 2) * 0.22, size.Y * 0.05, -size.Z * 0.58),
			({C.Mint, C.Gold, C.Pink})[lamp], Enum.Material.Neon, Enum.PartType.Ball)
	end
	model:SetAttribute("ChocoChaosCraftsmanshipFinished", true)
	model:SetAttribute("ChocoChaosCraftsmanshipParts", #detail:GetChildren())
	return true
end

local function decorateGroup(folderName, decorator)
	local source = ServerStorage:FindFirstChild(folderName)
	local count = 0
	if source then
		for index, item in ipairs(source:GetChildren()) do
			if decorator(item, index) then count += 1 end
		end
	end
	return count
end

local chocolateCount = decorateGroup("ChocoChaosChocolateCatalog", decorateChocolate)
local pickupCount = decorateGroup("ChocoChaosItemModels", decoratePickup)
local weaponCount = decorateGroup("ChocoChaosWeaponTools", decorateFantasyTool)
local carryCount = decorateGroup("ChocoChaosCarryTools", decorateCarryTool)
local defenseCount = decorateGroup("ChocoChaosDefenseTemplates", decorateDefense)
local salvageCount = decorateGroup("ChocoChaosSalvageTemplates", decorateSalvage)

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
local craftingReady = decorateCraftingTable(town)
local scrapperReady = decorateTownScrapper(town)
local machineCount = decorateMachines(town, lobby)

-- Town display chests and supply crates are separate workspace clones, not the ServerStorage templates.
local townPropCount = 0
for _, folderName in ipairs({"Rare Chests", "Ammo Supply Crates"}) do
	local source = town and town:FindFirstChild(folderName)
	if source then
		for _, model in ipairs(source:GetChildren()) do
			if decorateSalvage(model) then townPropCount += 1 end
		end
	end
end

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

print(string.format(
	"[ChocoChaos] 3D craftsmanship: chocolates=%d, pickups=%d, candy props=%d, rigs=%d, carry=%d, salvage templates=%d, town chests/crates=%d, home salvage=%d, defenses=%d, machine groups=%d, crafting=%s, scrapper=%s.",
	chocolateCount, pickupCount, weaponCount, rigCount, carryCount, salvageCount, townPropCount, homeSalvageCount,
	defenseCount, machineCount, tostring(craftingReady), tostring(scrapperReady)
))
print("[ChocoChaos] Decorative only: all added detail parts have collisions, touch and query disabled.")
