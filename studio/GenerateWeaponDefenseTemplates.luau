-- CHOCO CHAOS — stylized weapon Tool and defense template generator.
-- Run in Roblox Studio Edit mode after Rojo source modules are merged.
-- Creates original, non-realistic chocolate/candy fantasy props only.
-- Weapon damage/range/fire cadence are read from the abstract game-only roster config.
-- Prices and crafting costs remain separate and are not assigned here.
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local config = ReplicatedStorage:WaitForChild("ChocoChaosShared"):WaitForChild("Config")
local weaponRoster = require(config:WaitForChild("WeaponRosterConfig")).Weapons

local PALETTE = {
	Color3.fromRGB(83, 45, 36),
	Color3.fromRGB(139, 78, 51),
	Color3.fromRGB(189, 119, 75),
	Color3.fromRGB(230, 196, 145),
	Color3.fromRGB(114, 76, 120),
	Color3.fromRGB(81, 132, 119),
	Color3.fromRGB(95, 117, 160),
	Color3.fromRGB(205, 111, 130),
}
local CREAM = Color3.fromRGB(255, 231, 192)
local GOLD = Color3.fromRGB(231, 183, 105)
local DARK = Color3.fromRGB(48, 28, 26)

local function getFolder(name)
	local found = ServerStorage:FindFirstChild(name)
	if found then return found end
	local created = Instance.new("Folder")
	created.Name = name
	created.Parent = ServerStorage
	return created
end

local function newPart(parent, name, size, cf, color, material, shape, anchored)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Shape = shape or Enum.PartType.Block
	p.Anchored = anchored == true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function weld(host, item)
	local joint = Instance.new("WeldConstraint")
	joint.Part0 = host
	joint.Part1 = item
	joint.Parent = item
end

local function toolPart(tool, handle, name, size, offset, color, material, shape)
	local localFrame = CFrame.new(offset)
	if shape == Enum.PartType.Cylinder then localFrame *= CFrame.Angles(math.rad(90), 0, 0) end
	local item = newPart(tool, name, size, handle.CFrame * localFrame, color, material, shape, false)
	item.Massless = true
	weld(handle, item)
	return item
end

local function makeWeapon(folder, entry, index)
	local existing = folder:FindFirstChild(entry.Id)
	if existing and existing:GetAttribute("ChocoChaosGeneratedTemplate") ~= true then
		warn("[ChocoChaos] Preserving custom weapon Tool:", entry.Id)
		return
	end
	if existing then existing:Destroy() end

	local accent = PALETTE[((index - 1) % #PALETTE) + 1]
	local tool = Instance.new("Tool")
	tool.Name = entry.Id
	tool.ToolTip = entry.Name
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool:SetAttribute("WeaponId", entry.Id)
	tool:SetAttribute("DisplayName", entry.Name)
	tool:SetAttribute("ChocoChaosGeneratedTemplate", true)
	tool:SetAttribute("VisualOnlyUntilConfigured", false)
	tool:SetAttribute("UnlimitedAmmo", true)
	tool:SetAttribute("Damage", entry.Damage)
	tool:SetAttribute("Range", entry.Range)
	tool:SetAttribute("FireRate", entry.FireRate)
	tool:SetAttribute("WeaponClass", entry.Class or "Blaster")
	tool.Parent = folder

	local isBlade = entry.Id == "Knife" or entry.Id == "Sword"
	local handleSize = isBlade and Vector3.new(0.55, 0.55, 1.25) or Vector3.new(0.9, 0.9, 1.2)
	local handle = newPart(tool, "Handle", handleSize, CFrame.new(), DARK, Enum.Material.WoodPlanks, Enum.PartType.Block, false)
	handle.Massless = false

	-- A consistent attachment gives client presentation a real model-specific origin.
	-- Offsets follow the generator's local forward axis (-Z); custom Tools keep fallback behavior.
	local muzzleOffset = -3.8
	if entry.Class == "Melee" then
		muzzleOffset = -1.0
	elseif entry.Id == "GumdropBow" or entry.Id == "CandyBow" then
		muzzleOffset = -3.5
	elseif entry.Id == "CocoaScepter" or entry.Id == "FrostWand" then
		muzzleOffset = -4.2
	elseif entry.Class == "HeavyEnergy" then
		muzzleOffset = -5.8
	elseif entry.Id == "PumpShotgun" or entry.Id == "BarrelShotgun" or entry.Id == "sk12" then
		muzzleOffset = -4.8
	elseif entry.Id == "DesertEagle" or entry.Id == "Revolver" or entry.Id == "SemiAutomaticPistol" then
		muzzleOffset = -2.9
	elseif entry.Id == "p90" or entry.Id == "ump" or entry.Id == "m416" or entry.Id == "akm" or entry.Id == "minimum" then
		muzzleOffset = -4.2
	end
	local muzzle = Instance.new("Attachment")
	muzzle.Name = "ChocoMuzzle"
	muzzle.Position = Vector3.new(0, 0.2, muzzleOffset)
	muzzle.Parent = handle
	if entry.Id == "LollipopHammer" then
		toolPart(tool, handle, "Candy Hammer Shaft", Vector3.new(0.55, 0.55, 3.4), Vector3.new(0, 0, -1.6), GOLD, Enum.Material.Metal)
		toolPart(tool, handle, "Lollipop Hammer Head", Vector3.new(2.8, 2.8, 2.8), Vector3.new(0, 0, -3.5), accent, Enum.Material.Neon, Enum.PartType.Ball)
		toolPart(tool, handle, "Lollipop Wafer Face", Vector3.new(3.2, 0.45, 3.2), Vector3.new(0, 0, -3.5), CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	elseif entry.Id == "CocoaScepter" then
		toolPart(tool, handle, "Scepter Cocoa Staff", Vector3.new(0.5, 0.5, 4.5), Vector3.new(0, 0, -2.1), GOLD, Enum.Material.Metal)
		toolPart(tool, handle, "Scepter Cocoa Crystal", Vector3.new(1.9, 1.9, 1.9), Vector3.new(0, 0, -4.2), accent, Enum.Material.Neon, Enum.PartType.Ball)
		toolPart(tool, handle, "Scepter Crown Ring", Vector3.new(2.4, 0.35, 2.4), Vector3.new(0, 0, -4.2), CREAM, Enum.Material.Metal, Enum.PartType.Cylinder)
	elseif entry.Id == "GumdropBow" then
		toolPart(tool, handle, "Gumdrop Bow Grip", Vector3.new(0.8, 1.2, 0.65), Vector3.new(0, 0, -0.8), accent, Enum.Material.SmoothPlastic)
		toolPart(tool, handle, "Candy Bow Upper Limb", Vector3.new(0.5, 0.65, 3.4), Vector3.new(0, 1.35, -1.5), GOLD, Enum.Material.Metal)
		toolPart(tool, handle, "Candy Bow Lower Limb", Vector3.new(0.5, 0.65, 3.4), Vector3.new(0, -1.35, -1.5), GOLD, Enum.Material.Metal)
		toolPart(tool, handle, "Gumdrop Bowstring", Vector3.new(0.12, 2.8, 0.12), Vector3.new(0, 0, -3.1), CREAM, Enum.Material.Neon)
		toolPart(tool, handle, "Gumdrop Energy Tip", Vector3.new(0.65, 0.65, 0.65), Vector3.new(0, 0, -3.1), accent, Enum.Material.Neon, Enum.PartType.Ball)
	elseif isBlade then
		toolPart(tool, handle, "Candy Grip", Vector3.new(0.8, 0.9, 0.55), Vector3.new(0, 0, 0.15), accent, Enum.Material.SmoothPlastic)
		toolPart(tool, handle, "Wafer Guard", Vector3.new(1.4, 0.18, 0.45), Vector3.new(0, 0, -0.65), GOLD, Enum.Material.Metal)
		toolPart(tool, handle, "Chocolate Wafer Blade", Vector3.new(entry.Id == "Sword" and 0.55 or 0.38, 0.25, entry.Id == "Sword" and 3.2 or 2.1), Vector3.new(0, 0, -2.2), CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Wedge)
		toolPart(tool, handle, "Candy Pommel", Vector3.new(0.55, 0.55, 0.55), Vector3.new(0, 0, 0.75), accent, Enum.Material.Neon, Enum.PartType.Ball)
	elseif entry.Id == "CandyBow" then
		toolPart(tool, handle, "Candy Bow Grip", Vector3.new(0.75, 1.1, 0.65), Vector3.new(0, 0, 0), GOLD, Enum.Material.WoodPlanks)
		toolPart(tool, handle, "Upper Wafer Bow Limb", Vector3.new(0.48, 2.7, 0.55), Vector3.new(0, 1.65, -0.1), accent, Enum.Material.SmoothPlastic, Enum.PartType.Wedge)
		toolPart(tool, handle, "Lower Wafer Bow Limb", Vector3.new(0.48, 2.7, 0.55), Vector3.new(0, -1.65, -0.1), accent, Enum.Material.SmoothPlastic, Enum.PartType.Wedge)
		toolPart(tool, handle, "Candy Bowstring", Vector3.new(0.12, 4.2, 0.12), Vector3.new(0, 0, -0.28), CREAM, Enum.Material.Neon)
		toolPart(tool, handle, "Bow Bonbon", Vector3.new(0.7, 0.7, 0.7), Vector3.new(0, 0, -0.4), GOLD, Enum.Material.Neon, Enum.PartType.Ball)
	elseif entry.Id == "FrostWand" then
		toolPart(tool, handle, "Frost Wand Shaft", Vector3.new(0.5, 3.6, 0.5), Vector3.new(0, 0, -1.5), accent, Enum.Material.Metal, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Frost Crystal", Vector3.new(1.15, 1.6, 1.15), Vector3.new(0, 0, -3.3), CREAM, Enum.Material.Ice, Enum.PartType.Wedge)
		toolPart(tool, handle, "Crystal Glow", Vector3.new(0.55, 0.55, 0.55), Vector3.new(0, 0, -3.3), Color3.fromRGB(140, 224, 255), Enum.Material.Neon, Enum.PartType.Ball)
	elseif entry.Id == "SyrupSprayer" then
		toolPart(tool, handle, "Syrup Sprayer Body", Vector3.new(1.35, 1.25, 2.4), Vector3.new(0, 0.15, -0.9), accent, Enum.Material.SmoothPlastic)
		toolPart(tool, handle, "Syrup Glass Tank", Vector3.new(1.1, 1.5, 1.0), Vector3.new(0, 0.95, 0.45), Color3.fromRGB(214, 117, 87), Enum.Material.Glass)
		toolPart(tool, handle, "Syrup Nozzle", Vector3.new(0.62, 0.62, 1.7), Vector3.new(0, 0.18, -2.6), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Syrup Bubble", Vector3.new(0.55, 0.55, 0.55), Vector3.new(0, 0.95, 0.45), CREAM, Enum.Material.Neon, Enum.PartType.Ball)
	elseif entry.Id == "CocoaBurstLauncher" then
		toolPart(tool, handle, "Cocoa Burst Launcher Body", Vector3.new(1.7, 1.2, 2.8), Vector3.new(0, 0.2, -1.1), accent, Enum.Material.Metal)
		for lane = -1, 1 do
			toolPart(tool, handle, "Burst Candy Barrel " .. (lane + 2), Vector3.new(0.62, 0.62, 2.1), Vector3.new(lane * 0.55, 0.2, -3.2), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
		toolPart(tool, handle, "Burst Cocoa Core", Vector3.new(0.75, 0.75, 0.75), Vector3.new(0, 0.95, -1.1), CREAM, Enum.Material.Neon, Enum.PartType.Ball)
	elseif entry.Class == "HeavyEnergy" then
		-- Oversized fantasy launcher built from wafer shells and glowing candy capsules.
		toolPart(tool, handle, "Heavy Cocoa Capsule Body", Vector3.new(1.8, 1.55, 3.5), Vector3.new(0, 0.2, -1.35), accent, Enum.Material.Metal)
		toolPart(tool, handle, "Oversized Wafer Tube", Vector3.new(1.1, 1.1, 3.4), Vector3.new(0, 0.25, -3.7), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Frosted Candy Aperture", Vector3.new(1.45, 1.45, 0.65), Vector3.new(0, 0.25, -5.35), CREAM, Enum.Material.Neon, Enum.PartType.Ball)
		toolPart(tool, handle, "Side Cocoa Capsule", Vector3.new(0.8, 1.5, 1.25), Vector3.new(1.05, 0.35, -1.35), GOLD, Enum.Material.Glass)
		toolPart(tool, handle, "Heavy Candy Core", Vector3.new(0.8, 0.8, 0.8), Vector3.new(0, 1.1, -1.2), accent, Enum.Material.Neon, Enum.PartType.Ball)
	elseif entry.Id == "laserGun" then
		toolPart(tool, handle, "Laser Candy Wand Body", Vector3.new(0.9, 0.85, 2.5), Vector3.new(0, 0.15, -1.1), accent, Enum.Material.Metal)
		toolPart(tool, handle, "Laser Crystal Rail", Vector3.new(0.45, 0.45, 2.9), Vector3.new(0, 0.8, -1.6), Color3.fromRGB(128, 235, 218), Enum.Material.Neon)
		toolPart(tool, handle, "Laser Ring Emitter", Vector3.new(1.25, 1.25, 0.5), Vector3.new(0, 0.15, -3), CREAM, Enum.Material.Neon, Enum.PartType.Ball)
		toolPart(tool, handle, "Laser Bonbon Cell", Vector3.new(0.75, 0.75, 0.75), Vector3.new(0, -0.65, -0.5), accent, Enum.Material.Neon, Enum.PartType.Ball)
	elseif entry.Id == "PumpShotgun" or entry.Id == "BarrelShotgun" or entry.Id == "sk12" then
		toolPart(tool, handle, "Wide Wafer Blaster Shell", Vector3.new(1.5, 1.05, 2.8), Vector3.new(0, 0.2, -1.1), accent, Enum.Material.WoodPlanks)
		local barrelCount = entry.Id == "sk12" and 3 or 2
		for lane = 1, barrelCount do
			local x = (lane - (barrelCount + 1) / 2) * 0.58
			toolPart(tool, handle, "Frosted Candy Barrel " .. lane, Vector3.new(0.48, 0.48, 2.25), Vector3.new(x, 0.25, -3.45), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
			toolPart(tool, handle, "Wafer Muzzle Ring " .. lane, Vector3.new(0.68, 0.68, 0.35), Vector3.new(x, 0.25, -4.55), CREAM, Enum.Material.Neon, Enum.PartType.Ball)
		end
		toolPart(tool, handle, "Bonbon Pump Grip", Vector3.new(1.7, 0.55, 0.75), Vector3.new(0, -0.55, -2.4), GOLD, Enum.Material.SmoothPlastic)
	elseif entry.Id == "DesertEagle" or entry.Id == "Revolver" or entry.Id == "SemiAutomaticPistol" then
		toolPart(tool, handle, "Compact Bonbon Blaster Body", Vector3.new(1.05, 0.85, 1.9), Vector3.new(0, 0.2, -0.75), accent, Enum.Material.SmoothPlastic)
		toolPart(tool, handle, "Short Wafer Emitter", Vector3.new(0.55, 0.55, 1.3), Vector3.new(0, 0.2, -2.25), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Candy Sight Crystal", Vector3.new(0.48, 0.48, 0.48), Vector3.new(0, 0.78, -0.7), CREAM, Enum.Material.Neon, Enum.PartType.Ball)
		toolPart(tool, handle, "Frosted Grip", Vector3.new(0.82, 0.95, 0.72), Vector3.new(0, -0.7, -0.1), GOLD, Enum.Material.SmoothPlastic)
	elseif entry.Id == "p90" or entry.Id == "ump" or entry.Id == "m416" or entry.Id == "akm" or entry.Id == "minimum" then
		toolPart(tool, handle, "Candy Pulse Blaster Shell", Vector3.new(1.25, 1.0, 2.7), Vector3.new(0, 0.2, -1.1), accent, Enum.Material.SmoothPlastic)
		toolPart(tool, handle, "Long Wafer Energy Tube", Vector3.new(0.58, 0.58, entry.Id == "p90" and 1.1 or 1.8), Vector3.new(0, 0.2, -3.25), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Side Bonbon Magazine", Vector3.new(0.72, 1.25, 0.9), Vector3.new(0.82, -0.55, -1.05), CREAM, Enum.Material.SmoothPlastic)
		toolPart(tool, handle, "Energy Status Gem", Vector3.new(0.5, 0.5, 0.5), Vector3.new(0, 0.85, -1.1), accent, Enum.Material.Neon, Enum.PartType.Ball)
	else
		-- Original toy-like cocoa blaster silhouette, intentionally non-realistic.
		toolPart(tool, handle, "Cocoa Blaster Body", Vector3.new(1.15, 0.85, 2.2), Vector3.new(0, 0.2, -1.1), accent, Enum.Material.SmoothPlastic)
		toolPart(tool, handle, "Wafer Candy Barrel", Vector3.new(0.58, 0.58, 1.6), Vector3.new(0, 0.2, -2.65), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
		toolPart(tool, handle, "Frosting Muzzle", Vector3.new(0.88, 0.88, 0.5), Vector3.new(0, 0.2, -3.45), CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		toolPart(tool, handle, "Cocoa Candy Core", Vector3.new(0.48, 0.48, 0.25), Vector3.new(0, 0.68, -1.25), accent, Enum.Material.Neon, Enum.PartType.Ball)
		toolPart(tool, handle, "Grip Wrap", Vector3.new(0.82, 0.9, 0.72), Vector3.new(0, -0.75, -0.15), GOLD, Enum.Material.SmoothPlastic)
	end
end

local function anchoredModel(folder, name, templateId)
	local existing = folder:FindFirstChild(name)
	if existing and existing:GetAttribute("ChocoChaosGeneratedTemplate") ~= true then
		warn("[ChocoChaos] Preserving custom defense model:", name)
		return nil
	end
	if existing then existing:Destroy() end
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("DefenseId", templateId)
	model:SetAttribute("ChocoChaosGeneratedTemplate", true)
	model:SetAttribute("VisualOnlyUntilConfigured", true)
	model.Parent = folder
	return model
end

local function defensePart(model, name, size, offset, color, material, shape)
	local localFrame = CFrame.new(offset)
	if shape == Enum.PartType.Cylinder then localFrame *= CFrame.Angles(math.rad(90), 0, 0) end
	local item = newPart(model, name, size, localFrame, color, material, shape, true)
	item.CanCollide = true
	return item
end

local function makeFence(folder, name, metal)
	local model = anchoredModel(folder, name, metal and "MetalFence" or "WoodenFence")
	if not model then return end
	local base = defensePart(model, "Base", Vector3.new(9, 0.6, 1.2), Vector3.new(0, 0.3, 0), DARK, Enum.Material.Metal)
	local postColor = metal and Color3.fromRGB(112, 125, 137) or Color3.fromRGB(91, 52, 39)
	for x = -4, 4, 8 do
		defensePart(model, "Fence Post", Vector3.new(0.8, 6, 0.8), Vector3.new(x, 3.3, 0), postColor, metal and Enum.Material.Metal or Enum.Material.WoodPlanks)
	end
	for y = 2, 4, 2 do
		defensePart(model, "Fence Rail", Vector3.new(8.6, 0.55, 0.7), Vector3.new(0, y, 0), metal and GOLD or Color3.fromRGB(125, 74, 49), metal and Enum.Material.Metal or Enum.Material.WoodPlanks)
	end
	for x = -3, 3, 2 do
		defensePart(model, metal and "Metal Bar" or "Chocolate Wafer Plank", Vector3.new(metal and 0.28 or 1.25, 4.8, 0.5), Vector3.new(x, 3.1, 0), metal and postColor or Color3.fromRGB(126, 75, 49), metal and Enum.Material.Metal or Enum.Material.WoodPlanks)
	end
	model.PrimaryPart = base
end

local function makeSpikes(folder)
	local model = anchoredModel(folder, "Spikes", "Spikes")
	if not model then return end
	local base = defensePart(model, "Chocolate Trap Base", Vector3.new(8, 0.7, 8), Vector3.new(0, 0.35, 0), DARK, Enum.Material.Metal)
	for x = -3, 3, 2 do
		for z = -3, 3, 2 do
			defensePart(model, "Candy Cone", Vector3.new(1.1, 2.2, 1.1), Vector3.new(x, 1.8, z), GOLD, Enum.Material.SmoothPlastic, Enum.PartType.Wedge)
		end
	end
	model.PrimaryPart = base
end

local function makeTurret(folder, advanced)
	local name = advanced and "Advanced Turret" or "Turret"
	local id = advanced and "AdvancedTurret" or "Turret"
	local model = anchoredModel(folder, name, id)
	if not model then return end
	local base = defensePart(model, "Turret Base", Vector3.new(6, 1.2, 6), Vector3.new(0, 0.6, 0), DARK, Enum.Material.Metal)
	defensePart(model, "Cocoa Turret Body", Vector3.new(4.2, 3.4, 4.2), Vector3.new(0, 2.7, 0), PALETTE[2], Enum.Material.Metal)
	local barrelCount = advanced and 2 or 1
	for index = 1, barrelCount do
		local x = advanced and (index == 1 and -1.15 or 1.15) or 0
		defensePart(model, "Candy Blaster Barrel", Vector3.new(0.9, 0.9, 4.5), Vector3.new(x, 3.1, -3), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
		defensePart(model, "Frosting Muzzle", Vector3.new(1.2, 1.2, 0.8), Vector3.new(x, 3.1, -5.3), CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	end
	defensePart(model, "Candy Core", Vector3.new(1.4, 1.4, 1.4), Vector3.new(0, 4.8, 0), PALETTE[7], Enum.Material.Neon, Enum.PartType.Ball)
	if advanced then
		for side = -1, 1, 2 do
			defensePart(model, "Advanced Cocoa Armor", Vector3.new(0.8, 2.8, 4), Vector3.new(side * 2.5, 2.8, 0), PALETTE[4], Enum.Material.Metal)
		end
	end
	model.PrimaryPart = base
end

local weapons = getFolder("ChocoChaosWeaponTools")
local defenses = getFolder("ChocoChaosDefenseTemplates")
for index, entry in ipairs(weaponRoster) do makeWeapon(weapons, entry, index) end
makeFence(defenses, "Wooden Fence", false)
makeFence(defenses, "Metal Fence", true)
makeSpikes(defenses)
makeTurret(defenses, false)
makeTurret(defenses, true)

print(string.format("[ChocoChaos] Created %d stylized weapon Tools and 5 defense templates.", #weaponRoster))
print("[ChocoChaos] Gameplay attributes and prices are intentionally unset. These templates remain unavailable to purchases/crafting until their approved catalogs are configured.")
