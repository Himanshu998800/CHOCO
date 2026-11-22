-- LEGACY PREPARATION PASS. Superseded by Phase1BakeOrDieLobbyPass.luau, which
-- removes these broad floor parts and builds the tiled outdoor lobby instead.
-- Do not rerun this pass after the Bake or Die lobby redesign.
-- Targeted Phase 1 lobby update: independent footprint, square queue pads,
-- an isolated lobby border, short paths, and a character shop frontage.
-- Safe to rerun: only this pass's pad/path folders are rebuilt.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found")
local lobby = root:FindFirstChild("Lobby")
assert(lobby, "Lobby folder not found")
local border = root:FindFirstChild("Lobby Invisible Boundaries")
assert(border, "Lobby Invisible Boundaries folder not found")

local CENTER_X, CENTER_Z = 900, -385
local island = lobby:FindFirstChild("Lobby Island")
local floor = lobby:FindFirstChild("Lobby Floor")
assert(island and floor, "Lobby Island or Lobby Floor missing")
island.Size = Vector3.new(360, 6, 320)
island.CFrame = CFrame.new(CENTER_X, -3, CENTER_Z)
floor.Size = Vector3.new(360, 1, 320)
floor.CFrame = CFrame.new(CENTER_X, .5, CENTER_Z)

-- The invisible wall sits exactly at the lobby floor edge. There is no walkable
-- floor beyond it; the island's one-stud trim is a narrow outside lip.
local wallLayout = {
	["Invisible Lobby Side Wall"] = {
		{Vector3.new(1, 120, 320), Vector3.new(CENTER_X - 180, 60, CENTER_Z)},
		{Vector3.new(1, 120, 320), Vector3.new(CENTER_X + 180, 60, CENTER_Z)},
	},
	["Invisible Lobby End Wall"] = {
		{Vector3.new(360, 120, 1), Vector3.new(CENTER_X, 60, CENTER_Z - 160)},
		{Vector3.new(360, 120, 1), Vector3.new(CENTER_X, 60, CENTER_Z + 160)},
	},
}
for name, placements in pairs(wallLayout) do
	local matching = {}
	for _, p in ipairs(border:GetChildren()) do
		if p:IsA("BasePart") and p.Name == name then table.insert(matching, p) end
	end
	for index, spec in ipairs(placements) do
		local p = matching[index]
		if not p then
			p = Instance.new("Part")
			p.Name = name
			p.Anchored = true
			p.Transparency = 1
			p.CanCollide = true
			p.CanTouch = false
			p.CanQuery = false
			p.CastShadow = false
			p.Parent = border
		end
		p.Size, p.CFrame = spec[1], CFrame.new(spec[2])
	end
	for index = #placements + 1, #matching do matching[index]:Destroy() end
end

-- Remove the old central fountain to clear the main walking route.
local fountain = lobby:FindFirstChild("Chocolate Fountain Landmark")
if fountain then fountain:Destroy() end

-- Move the join spawn just inside the south entrance, inside the new border.
local lobbySpawn = lobby:FindFirstChild("LobbySpawn")
if lobbySpawn and lobbySpawn:IsA("BasePart") then
	lobbySpawn.CFrame = CFrame.new(CENTER_X, 1.5, CENTER_Z + 143)
end

local function makePart(parent, name, size, position, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, CFrame.new(position)
	p.Anchored = true
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Stone paths form a short entry spine and branches to the shop fronts.
local oldPaths = lobby:FindFirstChild("Lobby Footpaths - Phase Ready")
if oldPaths then oldPaths:Destroy() end
local paths = Instance.new("Folder")
paths.Name, paths.Parent = "Lobby Footpaths - Phase Ready", lobby
local pathColor = Color3.fromRGB(180, 159, 137)
local darkTrim = Color3.fromRGB(94, 62, 49)
makePart(paths, "South Entry Walk", Vector3.new(12, .22, 36), Vector3.new(CENTER_X, 1.12, -250), pathColor, Enum.Material.Slate)
makePart(paths, "Central Walk to Vault", Vector3.new(10, .22, 116), Vector3.new(CENTER_X, 1.12, -332), pathColor, Enum.Material.Slate)
makePart(paths, "Character Shop Walk", Vector3.new(66, .22, 8), Vector3.new(857, 1.12, -388), pathColor, Enum.Material.Slate)
makePart(paths, "Spin Pavilion Walk", Vector3.new(58, .22, 8), Vector3.new(929, 1.12, -356), pathColor, Enum.Material.Slate)
for _, x in ipairs({-1, 1}) do
	makePart(paths, "Walk Gold Edge", Vector3.new(.45, .12, 36), Vector3.new(CENTER_X + x * 5.7, 1.28, -250), Color3.fromRGB(222, 177, 88), Enum.Material.Metal)
end

-- The current gallery becomes a static character shop; transaction behavior is later work.
local gallery = lobby:FindFirstChild("Character Gallery") or lobby:FindFirstChild("Character Shop")
if gallery then
	gallery.Name = "Character Shop"
	local oldSign = gallery:FindFirstChild("Sign - CHARACTER GALLERY")
		or gallery:FindFirstChild("Sign - CHARACTER SHOP")
	if oldSign and oldSign:IsA("BasePart") then
		oldSign.Name = "Sign - CHARACTER SHOP"
		local oldLetters = oldSign:FindFirstChild("Raised 3D Lettering")
		if oldLetters then oldLetters:Destroy() end
		local priorBoard = gallery:FindFirstChild("Character Shop Signboard")
		if priorBoard then priorBoard:Destroy() end
		local board = makePart(gallery, "Character Shop Signboard", Vector3.new(48, 4, .8), Vector3.new(824, 27, -386), Color3.fromRGB(52, 33, 34), Enum.Material.WoodPlanks)
		local lettering = Instance.new("Folder")
		lettering.Name, lettering.Parent = "Character Shop Raised Lettering", board
		local glyphs = {
			A="abcefg", B="cdefg", C="adef", D="bcdeg", E="adefg", F="aefg", G="acdefg",
			H="bcefg", I="bc", J="bcde", K="bcefg", L="def", M="abcefg", N="bcefg",
			O="abcdef", P="abefg", Q="abcdfg", R="abcefg", S="acdfg", T="defg",
			U="bcdef", V="bcdef", W="bcdef", X="bcefg", Y="bcdfg", Z="abdeg",
		}
		local segments = {
			a={0,.55,.68,.1}, g={0,0,.68,.1}, d={0,-.55,.68,.1},
			f={-.34,.28,.1,.5}, b={.34,.28,.1,.5}, e={-.34,-.28,.1,.5}, c={.34,-.28,.1,.5},
		}
		local title, scale = "CHARACTER SHOP", 2.45
		local gap = 2.55
		for i = 1, #title do
			local ch = title:sub(i, i)
			local pattern = glyphs[ch] or ""
			local cx = 824 + (i - (#title + 1) / 2) * gap
			for j = 1, #pattern do
				local s = segments[pattern:sub(j, j)]
				if s then
					local stroke = makePart(lettering, "Raised Letter Stroke " .. ch,
						Vector3.new(s[3] * scale, s[4] * scale, .18),
						Vector3.new(cx + s[1] * scale, 27 + s[2] * scale, -385.55),
						Color3.fromRGB(255, 214, 104), Enum.Material.Neon)
					stroke.CanCollide, stroke.CanTouch = false, false
				end
			end
		end
	end
end

-- Replace the old thin ring pads with four square touch-to-join queues.
local oldPads = lobby:FindFirstChild("Matchmaking Pads - visual only")
if oldPads then oldPads:Destroy() end
local repeatedPads = lobby:FindFirstChild("Square Game Pads - Touch Queues")
if repeatedPads then repeatedPads:Destroy() end
local pads = Instance.new("Folder")
pads.Name, pads.Parent = "Square Game Pads - Touch Queues", lobby
local palette = {
	Color3.fromRGB(88, 218, 202), Color3.fromRGB(239, 91, 132),
	Color3.fromRGB(255, 204, 85), Color3.fromRGB(169, 130, 235),
}
for i = 1, 4 do
	local x = ({765, 840, 960, 1035})[i]
	local z = -270
	local model = Instance.new("Model")
	model.Name, model.Parent = string.format("Square Game Pad %02d", i), pads
	model:SetAttribute("QueueCapacity", 4)
	local baseColor = palette[i]
	makePart(model, "Square Pad Floor", Vector3.new(34, 1, 34), Vector3.new(x, 1.5, z), Color3.fromRGB(58, 43, 43), Enum.Material.Slate)
	makePart(model, "Square Pad Center", Vector3.new(28, .35, 28), Vector3.new(x, 2.18, z), baseColor, Enum.Material.Neon)
	for _, side in ipairs({-1, 1}) do
		makePart(model, "Candy Gold Square Border", Vector3.new(34, .45, .7), Vector3.new(x, 2.5, z + side * 16.5), Color3.fromRGB(235, 190, 96), Enum.Material.Metal)
		makePart(model, "Candy Gold Square Border", Vector3.new(.7, .45, 34), Vector3.new(x + side * 16.5, 2.5, z), Color3.fromRGB(235, 190, 96), Enum.Material.Metal)
	end
	local wallFolder = Instance.new("Folder")
	wallFolder.Name, wallFolder.Parent = "Invisible Queue Walls", model
	local wallSpecs = {
		{Vector3.new(1, 26, 36), Vector3.new(x - 18, 14, z)},
		{Vector3.new(1, 26, 36), Vector3.new(x + 18, 14, z)},
		{Vector3.new(36, 26, 1), Vector3.new(x, 14, z - 18)},
		{Vector3.new(36, 26, 1), Vector3.new(x, 14, z + 18)},
	}
	for wallIndex, spec in ipairs(wallSpecs) do
		local wall = makePart(wallFolder, "Queue Wall " .. wallIndex, spec[1], spec[2], baseColor, Enum.Material.SmoothPlastic)
		wall.Transparency, wall.CanCollide, wall.CanTouch, wall.CanQuery, wall.CastShadow = 1, false, false, false, false
	end
	local join = makePart(model, "Touch to Join " .. i, Vector3.new(16, 1, 10), Vector3.new(x, 1.5, z + 27), baseColor, Enum.Material.Neon)
	join.CanTouch, join.CanCollide = true, true
	local promptAnchor = makePart(model, "Queue Status Sign", Vector3.new(8, 4, .8), Vector3.new(x, 6, z), Color3.fromRGB(54, 35, 34), Enum.Material.WoodPlanks)
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Size, gui.StudsOffsetWorldSpace, gui.AlwaysOnTop, gui.Parent = "Queue Status", UDim2.fromOffset(210, 54), Vector3.new(0, 3.2, 0), true, promptAnchor
	local label = Instance.new("TextLabel")
	label.Name, label.Size, label.BackgroundTransparency = "Status", UDim2.fromScale(1, 1), .15
	label.BackgroundColor3, label.TextColor3 = Color3.fromRGB(48, 31, 30), Color3.fromRGB(255, 232, 184)
	label.Font, label.TextScaled, label.Text = Enum.Font.GothamBold, true, string.format("GAME %d  •  0/4", i)
	label.Parent = gui
	local leave = Instance.new("ProximityPrompt")
	leave.Name, leave.ActionText, leave.ObjectText = "Leave Queue", "Leave Queue", string.format("Game %d", i)
	leave.HoldDuration, leave.MaxActivationDistance, leave.RequiresLineOfSight, leave.Parent = 0, 10, false, promptAnchor
	model.PrimaryPart = model:FindFirstChild("Square Pad Floor")
end

-- The 100-piece Chocolate Vault and Daily Spin Pavilion remain as the lobby showcase buildings.
return "Lobby enlarged to 360x320 studs; fountain removed; four square touch queues, shop sign, paths, and edge-matched invisible border rebuilt."
