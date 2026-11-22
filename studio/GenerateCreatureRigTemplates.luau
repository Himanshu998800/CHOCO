-- CHOCO CHAOS — generated rig template pass.
-- Run in Roblox Studio Edit mode after the Rojo source tree is merged.
-- Creates original, stylized, non-graphic R6 rigs for all roster entries plus
-- Chocoman, Chocogolem, and one Chocolate Customer. It deliberately does NOT
-- set gameplay balance, drop, schedule, weapon, or reward attributes.
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("ChocoChaosShared")
local config = shared:WaitForChild("Config")

local zombieRoster = require(config:WaitForChild("ZombieRosterConfig")).Zombies
local bossRoster = require(config:WaitForChild("BossRosterConfig")).Bosses
local characterCatalog = require(config:WaitForChild("CharacterCatalog")).Characters

local PALETTES = {
	{Body = Color3.fromRGB(91, 49, 38), Dark = Color3.fromRGB(48, 27, 25), Accent = Color3.fromRGB(220, 153, 85), Glow = Color3.fromRGB(255, 205, 117)},
	{Body = Color3.fromRGB(139, 83, 57), Dark = Color3.fromRGB(77, 43, 35), Accent = Color3.fromRGB(244, 196, 126), Glow = Color3.fromRGB(255, 226, 164)},
	{Body = Color3.fromRGB(230, 211, 178), Dark = Color3.fromRGB(139, 111, 91), Accent = Color3.fromRGB(178, 111, 91), Glow = Color3.fromRGB(255, 242, 201)},
	{Body = Color3.fromRGB(190, 111, 65), Dark = Color3.fromRGB(93, 53, 39), Accent = Color3.fromRGB(255, 194, 107), Glow = Color3.fromRGB(255, 222, 146)},
	{Body = Color3.fromRGB(126, 75, 106), Dark = Color3.fromRGB(57, 38, 65), Accent = Color3.fromRGB(239, 139, 170), Glow = Color3.fromRGB(255, 197, 218)},
	{Body = Color3.fromRGB(100, 142, 126), Dark = Color3.fromRGB(43, 74, 68), Accent = Color3.fromRGB(178, 222, 174), Glow = Color3.fromRGB(221, 255, 204)},
	{Body = Color3.fromRGB(89, 117, 157), Dark = Color3.fromRGB(39, 54, 84), Accent = Color3.fromRGB(160, 203, 239), Glow = Color3.fromRGB(208, 235, 255)},
	{Body = Color3.fromRGB(156, 128, 91), Dark = Color3.fromRGB(76, 58, 43), Accent = Color3.fromRGB(221, 190, 125), Glow = Color3.fromRGB(255, 228, 166)},
}

local function folder(name)
	local existing = ServerStorage:FindFirstChild(name)
	if existing then return existing end
	local result = Instance.new("Folder")
	result.Name = name
	result.Parent = ServerStorage
	return result
end

local function part(parent, name, size, cf, color, material, shape, transparency)
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.CFrame = cf
	item.Color = color
	item.Material = material or Enum.Material.SmoothPlastic
	item.Shape = shape or Enum.PartType.Block
	item.Transparency = transparency or 0
	item.Anchored = false
	item.CanCollide = false
	item.CanTouch = false
	item.CanQuery = false
	item.Massless = true
	item.TopSurface = Enum.SurfaceType.Smooth
	item.BottomSurface = Enum.SurfaceType.Smooth
	item.Parent = parent
	return item
end

local function weld(part0, part1)
	local joint = Instance.new("WeldConstraint")
	joint.Part0 = part0
	joint.Part1 = part1
	joint.Parent = part1
	return joint
end

local function detail(host, name, size, offset, color, material, shape, scale)
	local item = part(host.Parent, name, size * scale, host.CFrame * CFrame.new(offset * scale), color, material, shape)
	weld(host, item)
	return item
end

local function motor(parent, name, part0, part1, c0, c1)
	local joint = Instance.new("Motor6D")
	joint.Name = name
	joint.Part0 = part0
	joint.Part1 = part1
	joint.C0 = c0
	joint.C1 = c1
	joint.Parent = parent
	return joint
end

local function createRig(parent, id, displayName, category, paletteIndex, scale, styleIndex)
	local palette = PALETTES[((paletteIndex - 1) % #PALETTES) + 1]
	local model = Instance.new("Model")
	model.Name = displayName
	model:SetAttribute("ChocoChaosGeneratedRig", true)
	model:SetAttribute("RosterId", id)
	model:SetAttribute("DisplayName", displayName)
	model:SetAttribute("RigCategory", category)
	model:SetAttribute("VisualOnlyUntilConfigured", true)
	model:SetAttribute("ChocoChaosRigScale", scale)
	model.Parent = parent

	local root = part(model, "HumanoidRootPart", Vector3.new(2, 2, 1) * scale, CFrame.new(0, 5 * scale, 0), palette.Dark, Enum.Material.SmoothPlastic, Enum.PartType.Block, 1)
	root.Name = "HumanoidRootPart"
	root.Massless = false
	local torso = part(model, "Torso", Vector3.new(2, 2, 1) * scale, CFrame.new(0, 5 * scale, 0), palette.Body)
	local head = part(model, "Head", Vector3.new(2, 1, 1) * scale, CFrame.new(0, 6.5 * scale, 0), palette.Body, Enum.Material.SmoothPlastic, Enum.PartType.Block)
	local leftArm = part(model, "Left Arm", Vector3.new(1, 2, 1) * scale, CFrame.new(-1.5 * scale, 5 * scale, 0), palette.Body)
	local rightArm = part(model, "Right Arm", Vector3.new(1, 2, 1) * scale, CFrame.new(1.5 * scale, 5 * scale, 0), palette.Body)
	local leftLeg = part(model, "Left Leg", Vector3.new(1, 2, 1) * scale, CFrame.new(-0.5 * scale, 3 * scale, 0), palette.Dark)
	local rightLeg = part(model, "Right Leg", Vector3.new(1, 2, 1) * scale, CFrame.new(0.5 * scale, 3 * scale, 0), palette.Dark)

	motor(root, "RootJoint", root, torso, CFrame.identity, CFrame.identity)
	motor(torso, "Neck", torso, head, CFrame.new(0, 1 * scale, 0), CFrame.new(0, -0.5 * scale, 0))
	motor(torso, "Left Shoulder", torso, leftArm, CFrame.new(-1 * scale, 0.5 * scale, 0), CFrame.new(0.5 * scale, 0.5 * scale, 0))
	motor(torso, "Right Shoulder", torso, rightArm, CFrame.new(1 * scale, 0.5 * scale, 0), CFrame.new(-0.5 * scale, 0.5 * scale, 0))
	motor(torso, "Left Hip", torso, leftLeg, CFrame.new(-0.5 * scale, -1 * scale, 0), CFrame.new(0, 1 * scale, 0))
	motor(torso, "Right Hip", torso, rightLeg, CFrame.new(0.5 * scale, -1 * scale, 0), CFrame.new(0, 1 * scale, 0))

	torso.CanCollide = true
	leftLeg.CanCollide, rightLeg.CanCollide = true, true

	local humanoid = Instance.new("Humanoid")
	local animator = Instance.new("Animator")
	animator.Parent = humanoid
	humanoid.Name = "Humanoid"
	humanoid.RigType = Enum.HumanoidRigType.R6
	humanoid.DisplayName = displayName
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.NameDisplayDistance = 0
	humanoid.Parent = model
	model.PrimaryPart = root

	-- Candy eyes and a simple, friendly face keep the creature silhouettes readable.
	for side = -1, 1, 2 do
		detail(head, side < 0 and "Left Cocoa Eye" or "Right Cocoa Eye",
			Vector3.new(0.2, 0.22, 0.12), Vector3.new(side * 0.36, 0.05, -0.51),
			palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale)
	end
	detail(head, "Cocoa Smile", Vector3.new(0.42, 0.07, 0.1), Vector3.new(0, -0.22, -0.54), palette.Dark, Enum.Material.SmoothPlastic, Enum.PartType.Block, scale)

	-- Chocolate armor, candy studs, and a drip crest are decorative only.
	detail(torso, "Chocolate Chest Plate", Vector3.new(1.2, 0.85, 0.22), Vector3.new(0, 0.15, -0.55), palette.Dark, Enum.Material.SmoothPlastic, Enum.PartType.Block, scale)
	for index = -1, 1 do
		detail(torso, "Candy Button " .. (index + 2), Vector3.new(0.22, 0.22, 0.12), Vector3.new(index * 0.34, -0.42, -0.69), palette.Accent, Enum.Material.Neon, Enum.PartType.Ball, scale)
	end
	detail(head, "Chocolate Drip Crest", Vector3.new(1.7, 0.28, 1.08), Vector3.new(0, 0.48, 0), palette.Dark, Enum.Material.SmoothPlastic, Enum.PartType.Block, scale)
	detail(torso, "Belt Buckle", Vector3.new(0.38, 0.28, 0.14), Vector3.new(0, -0.78, -0.56), palette.Accent, Enum.Material.Metal, Enum.PartType.Block, scale)

	local style = styleIndex % 6
	if style == 0 or category == "Boss" then
		for side = -1, 1, 2 do
			detail(head, "Candy Horn " .. side, Vector3.new(0.42, 0.9, 0.42), Vector3.new(side * 0.62, 0.75, 0), palette.Accent, Enum.Material.SmoothPlastic, Enum.PartType.Wedge, scale)
		end
	elseif style == 1 then
		detail(head, "Praline Crown", Vector3.new(1.45, 0.35, 1.05), Vector3.new(0, 0.72, 0), palette.Accent, Enum.Material.Metal, Enum.PartType.Block, scale)
		for side = -1, 1, 2 do detail(head, "Crown Point " .. side, Vector3.new(0.28, 0.62, 0.28), Vector3.new(side * 0.42, 1.08, 0), palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale) end
	elseif style == 2 then
		detail(torso, "Wafer Back Pack", Vector3.new(1.4, 1.25, 0.5), Vector3.new(0, 0.05, 0.72), palette.Accent, Enum.Material.WoodPlanks, Enum.PartType.Block, scale)
	elseif style == 3 then
		for side = -1, 1, 2 do detail(torso, "Shoulder Bonbon " .. side, Vector3.new(0.7, 0.7, 0.7), Vector3.new(side * 1.05, 0.58, 0), palette.Accent, Enum.Material.SmoothPlastic, Enum.PartType.Ball, scale) end
	elseif style == 4 then
		detail(head, "Frosted Sugar Cap", Vector3.new(1.8, 0.35, 1.15), Vector3.new(0, 0.7, 0), palette.Glow, Enum.Material.SmoothPlastic, Enum.PartType.Ball, scale)
	else
		detail(torso, "Honeycomb Emblem", Vector3.new(0.7, 0.7, 0.18), Vector3.new(0, 0.12, -0.68), palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale)
	end

	-- Bosses receive a larger silhouette and extra shoulder/crown decorations.
	if category == "Boss" then
		for side = -1, 1, 2 do
			detail(torso, "Boss Shoulder Armor " .. side, Vector3.new(1.15, 1.05, 1.15), Vector3.new(side * 1.08, 0.62, 0), palette.Dark, Enum.Material.Slate, Enum.PartType.Ball, scale)
			detail(torso, "Boss Shoulder Candy " .. side, Vector3.new(0.38, 0.38, 0.38), Vector3.new(side * 1.12, 0.66, -0.53), palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale)
		end
		detail(head, "Boss Crown Crest", Vector3.new(1.4, 0.3, 0.9), Vector3.new(0, 1.05, 0), palette.Accent, Enum.Material.Metal, Enum.PartType.Block, scale)
	end


	-- Strong silhouette language makes each roster entry read as its own 3D creature,
	-- rather than a palette-only recolor of the same base rig.
	local creatureId = string.lower(id)
	if category == "Boss" then
		if string.find(creatureId, "dragon") or string.find(creatureId, "hydra") then
			for side = -1, 1, 2 do
				detail(torso, "Wing Membrane " .. side, Vector3.new(1.8, 2.5, 0.22), Vector3.new(side * 1.65, 1.05, 0.55), palette.Accent, Enum.Material.SmoothPlastic, Enum.PartType.Wedge, scale)
				detail(torso, "Wing Jewel " .. side, Vector3.new(0.48, 0.48, 0.48), Vector3.new(side * 1.55, 1.2, 0.42), palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale)
			end
			for segment = 1, 4 do detail(torso, "Tail Segment " .. segment, Vector3.new(0.68, 0.68, 0.68), Vector3.new(0, -0.45 - segment * 0.34, segment * 0.48), palette.Dark, Enum.Material.SmoothPlastic, Enum.PartType.Ball, scale) end
			if string.find(creatureId, "hydra") then
				for side = -1, 1, 2 do
					local neck = detail(torso, "Hydra Neck " .. side, Vector3.new(0.5, 1.45, 0.5), Vector3.new(side * 0.82, 1.25, 0), palette.Body, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, scale)
					detail(neck, "Hydra Head " .. side, Vector3.new(0.78, 0.68, 0.82), Vector3.new(0, 0.72, 0), palette.Body, Enum.Material.SmoothPlastic, Enum.PartType.Ball, scale)
				end
			end
		elseif string.find(creatureId, "kraken") or string.find(creatureId, "spider") then
			local limbs = string.find(creatureId, "spider") and 8 or 6
			for limb = 1, limbs do
				local angle = (math.pi * 2 * limb) / limbs
				local x, z = math.cos(angle) * 1.45, math.sin(angle) * 1.45
				detail(torso, "Creature Limb " .. limb, Vector3.new(0.42, 2.35, 0.42), Vector3.new(x, -0.28, z), palette.Dark, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, scale)
				detail(torso, "Limb Candy Tip " .. limb, Vector3.new(0.5, 0.5, 0.5), Vector3.new(x * 1.32, -1.1, z * 1.32), palette.Accent, Enum.Material.Neon, Enum.PartType.Ball, scale)
			end
		elseif string.find(creatureId, "mammoth") or string.find(creatureId, "rhino") then
			for side = -1, 1, 2 do
				detail(head, "Ivory Wafer Tusk " .. side, Vector3.new(0.42, 1.5, 0.42), Vector3.new(side * 0.62, -0.45, -0.38), palette.Cream, Enum.Material.SmoothPlastic, Enum.PartType.Wedge, scale)
			end
			detail(head, "Cocoa Horn", Vector3.new(0.55, 1.0, 0.55), Vector3.new(0, 0.28, -0.72), palette.Accent, Enum.Material.SmoothPlastic, Enum.PartType.Wedge, scale)
		elseif string.find(creatureId, "queen") or string.find(creatureId, "empress") or string.find(creatureId, "king") or string.find(creatureId, "monarch") or string.find(creatureId, "overlord") then
			detail(head, "Royal Crown", Vector3.new(1.9, 0.72, 1.2), Vector3.new(0, 1.15, 0), palette.Accent, Enum.Material.Metal, Enum.PartType.Block, scale)
			detail(torso, "Royal Cocoa Medallion", Vector3.new(0.78, 0.78, 0.24), Vector3.new(0, 0.2, -0.75), palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale)
			for side = -1, 1, 2 do detail(torso, "Royal Cape Panel " .. side, Vector3.new(0.85, 1.8, 0.18), Vector3.new(side * 0.58, -0.15, 0.72), palette.Accent, Enum.Material.SmoothPlastic, Enum.PartType.Block, scale) end
		elseif string.find(creatureId, "golem") or string.find(creatureId, "colossus") or string.find(creatureId, "giant") or string.find(creatureId, "mountain") or string.find(creatureId, "titan") then
			for layer = 1, 3 do
				detail(torso, "Golem Boulder Plate " .. layer, Vector3.new(1.1 + layer * 0.2, 0.62, 0.5), Vector3.new(0, 0.55 - layer * 0.38, -0.62), palette.Dark, Enum.Material.Slate, Enum.PartType.Block, scale)
			end
			detail(torso, "Molten Core", Vector3.new(0.9, 0.9, 0.3), Vector3.new(0, 0.1, -0.96), palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale)
		else
			for n = 1, 5 do
				local angle = (math.pi * 2 * n) / 5
				detail(torso, "Boss Orbit Bonbon " .. n, Vector3.new(0.48, 0.48, 0.48), Vector3.new(math.cos(angle) * 1.55, 0.35, math.sin(angle) * 0.8), palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale)
			end
		end
	else
		if string.find(creatureId, "slime") or string.find(creatureId, "dripper") then
			detail(torso, "Glossy Cocoa Slime Shell", Vector3.new(2.3, 1.7, 1.45), Vector3.new(0, 0.05, 0), palette.Accent, Enum.Material.Glass, Enum.PartType.Ball, scale)
			for n = 1, 4 do detail(torso, "Slime Drip " .. n, Vector3.new(0.3, 0.72, 0.3), Vector3.new((n - 2.5) * 0.58, -0.72, -0.22), palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale) end
		elseif string.find(creatureId, "crawler") or string.find(creatureId, "lurker") or string.find(creatureId, "prowler") then
			for side = -1, 1, 2 do detail(torso, "Low Crawler Arm " .. side, Vector3.new(0.62, 2.0, 0.62), Vector3.new(side * 1.2, -0.58, -0.3), palette.Dark, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, scale) end
			detail(head, "Crawl Brow", Vector3.new(1.8, 0.42, 1.1), Vector3.new(0, 0.35, -0.28), palette.Dark, Enum.Material.SmoothPlastic, Enum.PartType.Block, scale)
		elseif string.find(creatureId, "runner") or string.find(creatureId, "sprinter") or string.find(creatureId, "rusher") or string.find(creatureId, "leaper") then
			for side = -1, 1, 2 do detail(torso, "Speed Fin " .. side, Vector3.new(0.28, 1.6, 0.9), Vector3.new(side * 1.05, 0.15, 0.35), palette.Accent, Enum.Material.SmoothPlastic, Enum.PartType.Wedge, scale) end
		elseif string.find(creatureId, "frozen") or string.find(creatureId, "ice") or string.find(creatureId, "frost") then
			for n = 1, 5 do detail(torso, "Ice Crystal " .. n, Vector3.new(0.35, 1.0 + (n % 2) * 0.45, 0.35), Vector3.new((n - 3) * 0.42, 0.75, 0.45), palette.Glow, Enum.Material.Ice, Enum.PartType.Wedge, scale) end
		elseif string.find(creatureId, "toxic") or string.find(creatureId, "swarm") or string.find(creatureId, "honeycomb") then
			for n = 1, 5 do detail(torso, "Candy Gas Bubble " .. n, Vector3.new(0.48, 0.48, 0.48), Vector3.new(math.cos(n * 1.25) * 0.85, (n % 3) * 0.5, math.sin(n * 1.25) * 0.72), palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale) end
		elseif string.find(creatureId, "phantom") or string.find(creatureId, "wisp") or string.find(creatureId, "specter") then
			detail(torso, "Spectral Cocoa Mantle", Vector3.new(2.3, 2.6, 1.1), Vector3.new(0, -0.25, 0.55), palette.Glow, Enum.Material.ForceField, Enum.PartType.Ball, scale)
			for side = -1, 1, 2 do detail(head, "Ghost Halo Orb " .. side, Vector3.new(0.42, 0.42, 0.42), Vector3.new(side * 0.95, 0.65, 0), palette.Glow, Enum.Material.Neon, Enum.PartType.Ball, scale) end
		elseif string.find(creatureId, "mummy") or string.find(creatureId, "husk") then
			for n = 1, 5 do detail(torso, "Wafer Wrap " .. n, Vector3.new(2.1, 0.12, 1.15), Vector3.new(0, (n - 3) * 0.28, -0.62), palette.Cream, Enum.Material.Fabric, Enum.PartType.Block, scale) end
		elseif string.find(creatureId, "miner") or string.find(creatureId, "chef") then
			detail(head, "Profession Cap", Vector3.new(1.75, 0.65, 1.2), Vector3.new(0, 0.82, 0), palette.Accent, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, scale)
			for side = -1, 1, 2 do detail(torso, "Apron Strap " .. side, Vector3.new(0.2, 1.5, 0.2), Vector3.new(side * 0.52, 0.05, -0.7), palette.Cream, Enum.Material.SmoothPlastic, Enum.PartType.Block, scale) end
		else
			for n = 1, 4 do detail(torso, "Candy Armor Scale " .. n, Vector3.new(0.42, 0.42, 0.22), Vector3.new((n - 2.5) * 0.42, 0.2, -0.7), palette.Accent, Enum.Material.SmoothPlastic, Enum.PartType.Ball, scale) end
		end
	end

	model:PivotTo(CFrame.new(0, 5 * scale, 0))
	return model
end

local function replaceGenerated(folderInstance, entry, category, index, scale)
	local existing = folderInstance:FindFirstChild(entry.Name)
	if existing and existing:GetAttribute("ChocoChaosGeneratedRig") ~= true then
		warn("[ChocoChaos] Preserving custom rig; generated template skipped:", entry.Name)
		return
	end
	if existing then existing:Destroy() end
	createRig(folderInstance, entry.Id, entry.Name, category, index, scale, index)
end

local zombies = folder("ChocoChaosZombieTemplates")
local bosses = folder("ChocoChaosBossTemplates")
local characters = folder("ChocoChaosCharacterTemplates")
local customers = folder("ChocoChaosCustomerTemplates")

for index, entry in ipairs(zombieRoster) do
	replaceGenerated(zombies, entry, "Zombie", index, 1.05)
end
for index, entry in ipairs(bossRoster) do
	replaceGenerated(bosses, entry, "Boss", index + 2, 2.0)
end

local characterIndex = 1
for id, entry in pairs(characterCatalog) do
	local templateEntry = {Id = id, Name = entry.Template or id}
	replaceGenerated(characters, templateEntry, "Character", characterIndex, 1.0)
	characterIndex += 1
end

local customerEntry = {Id = "ChocolateCustomer", Name = "Chocolate Customer"}
replaceGenerated(customers, customerEntry, "Customer", 8, 1.0)

print(string.format(
	"[ChocoChaos] Generated visual rig templates: %d zombies, %d bosses, %d characters, 1 customer.",
	#zombieRoster, #bossRoster, characterIndex - 1
))
print("[ChocoChaos] IMPORTANT: models are rigged 3D visual assets. Combat attributes, drops, schedules, prices and rewards remain unset until configured.")
