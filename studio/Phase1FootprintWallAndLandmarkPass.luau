-- Phase 1 targeted art pass for the existing Workspace.ChocoChaos_Phase1 scene.
-- Safe to rerun: it updates named footprint parts and replaces only this pass's folders.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root, "ChocoChaos_Phase1 not found; open the Phase 1 place first")
local town = root:FindFirstChild("Town")
local lobby = root:FindFirstChild("Lobby")
assert(town and lobby, "Town or Lobby folder is missing")

local function setPart(parent, name, size, position, color, material, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, CFrame.new(position)
	p.Anchored, p.Color, p.Material = true, color, material
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

local function resizeAt(parent, name, size, position)
	local p = parent:FindFirstChild(name)
	assert(p and p:IsA("BasePart"), "Missing part: " .. name)
	p.Size, p.CFrame = size, CFrame.new(position)
	return p
end

-- Extend the playable grounds while preserving the existing center landmarks.
resizeAt(town, "Town Ground", Vector3.new(480,4,600), Vector3.new(0,-2,60))
resizeAt(town, "Main Road", Vector3.new(34,.5,510), Vector3.new(0,.25,85))
local paths = town:FindFirstChild("Sidewalks and Street Paths")
if paths then
	for _,p in ipairs(paths:GetChildren()) do
		local side = p.Position.X < 0 and -1 or 1
		if p:IsA("BasePart") and p.Name == "Paved Sidewalk" then p.Size = Vector3.new(8,.24,510); p.CFrame = CFrame.new(side*22,.12,85) end
		if p:IsA("BasePart") and p.Name == "Raised Curb" then p.Size = Vector3.new(1,.45,510); p.CFrame = CFrame.new(side*17.5,.225,85) end
	end
end
for z=220,340,30 do setPart(town,"Road Dashes",Vector3.new(1,.15,13),Vector3.new(0,.6,z),Color3.fromRGB(244,233,207),Enum.Material.Neon) end

-- Larger rectangular enclosure: north end remains fixed by the lobby approach; town expands east, west, and south.
resizeAt(town, "North Wall", Vector3.new(480,34,12), Vector3.new(0,15,-229))
resizeAt(town, "West Wall", Vector3.new(12,34,596), Vector3.new(-234,15,63))
resizeAt(town, "East Wall", Vector3.new(12,34,596), Vector3.new(234,15,63))
resizeAt(town, "South Wall West", Vector3.new(202,34,12), Vector3.new(-139,15,355))
resizeAt(town, "South Wall East", Vector3.new(202,34,12), Vector3.new(139,15,355))
for _,name in ipairs({"Gate Pillar West","Gate Pillar East","Open Gate Arch","Sign - SWEET TOWN"}) do
	local p = town:FindFirstChild(name)
	if p and p:IsA("BasePart") then
		if name == "Gate Pillar West" then p.CFrame=CFrame.new(-38,19,355)
		elseif name == "Gate Pillar East" then p.CFrame=CFrame.new(38,19,355)
		elseif name == "Open Gate Arch" then p.CFrame=CFrame.new(0,40,355)
		elseif not p:GetAttribute("ExpandedGatePositionApplied") then
			local delta=Vector3.new(0,0,345-p.Position.Z);p.CFrame=p.CFrame+delta
			for _,child in ipairs(p:GetDescendants()) do if child:IsA("BasePart") then child.CFrame=child.CFrame+delta end end
			p:SetAttribute("ExpandedGatePositionApplied",true)
		end
	end
end

-- Extend and repitch the perimeter caps, towers, and battlements.
local fort = town:FindFirstChild("Wall Battlements and Corner Towers")
if fort then
	for _,p in ipairs(fort:GetChildren()) do
		if p:IsA("BasePart") then
			local x,z = p.Position.X,p.Position.Z
			if p.Name == "Corner Watchtower" or p.Name == "Watchtower Crown" then
				p.CFrame = CFrame.new((x < 0 and -1 or 1)*224,p.Position.Y,z < 0 and -220 or 345)
			elseif p.Name == "North Wall Cap" then p.Size = Vector3.new(460,2,14); p.CFrame = CFrame.new(0,33,-229)
			elseif p.Name == "South Wall Cap West" then p.Size = Vector3.new(202,2,14); p.CFrame = CFrame.new(-139,33,355)
			elseif p.Name == "South Wall Cap East" then p.Size = Vector3.new(202,2,14); p.CFrame = CFrame.new(139,33,355)
			elseif p.Name == "Side Wall Cap" then p.Size = Vector3.new(14,2,596); p.CFrame = CFrame.new(math.sign(x)*234,33,63)
			end
		end
	end
	for _,p in ipairs(fort:GetChildren()) do
		if p:IsA("BasePart") and (p.Name == "Side Wall Merlon" or p.Name == "North Wall Merlon" or p.Name == "South Wall Merlon") then p:Destroy() end
	end
	for _,side in ipairs({-1,1}) do
		for z=-218,342,28 do setPart(fort,"Side Wall Merlon",Vector3.new(14,5,7),Vector3.new(side*234,35.5,z),Color3.fromRGB(54,38,39),Enum.Material.Brick) end
	end
	for x=-216,216,24 do setPart(fort,"North Wall Merlon",Vector3.new(7,5,14),Vector3.new(x,35.5,-229),Color3.fromRGB(54,38,39),Enum.Material.Brick) end
	for _,side in ipairs({-1,1}) do
		for x=52,232,30 do setPart(fort,"South Wall Merlon",Vector3.new(7,5,14),Vector3.new(side*x,35.5,355),Color3.fromRGB(54,38,39),Enum.Material.Brick) end
	end
end

-- The lobby grows away from the town so it reads as a distinct destination.
resizeAt(lobby,"Lobby Island",Vector3.new(322,6,274),Vector3.new(0,-3,-386))
resizeAt(lobby,"Lobby Floor",Vector3.new(300,1,260),Vector3.new(0,.5,-385))

-- Invisible collision bounds sit beyond the visible masonry/floor edges; the town gate approach stays open.
for _,name in ipairs({"Lobby Invisible Boundaries","Town Invisible Boundaries","Expanded Phase 1 Gate Details"}) do
	local old = root:FindFirstChild(name)
	if old then old:Destroy() end
end
local lobbyBounds = Instance.new("Folder"); lobbyBounds.Name = "Lobby Invisible Boundaries"; lobbyBounds.Parent = root
for _,x in ipairs({-152,152}) do
	local p=setPart(lobbyBounds,"Invisible Lobby Side Wall",Vector3.new(1,120,260),Vector3.new(x,60,-385),Color3.new(1,1,1),Enum.Material.SmoothPlastic); p.Transparency=1; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
end
for _,z in ipairs({-516,-254}) do
	local p=setPart(lobbyBounds,"Invisible Lobby End Wall",Vector3.new(300,120,1),Vector3.new(0,60,z),Color3.new(1,1,1),Enum.Material.SmoothPlastic); p.Transparency=1; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
end
local townBounds = Instance.new("Folder"); townBounds.Name = "Town Invisible Boundaries"; townBounds.Parent = root
for _,x in ipairs({-260,260}) do
	local p=setPart(townBounds,"Invisible Town Side Wall",Vector3.new(1,120,620),Vector3.new(x,60,60),Color3.new(1,1,1),Enum.Material.SmoothPlastic); p.Transparency=1; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
end
for _,z in ipairs({-260,430}) do
	local p=setPart(townBounds,"Invisible Town End Wall",Vector3.new(520,120,1),Vector3.new(0,60,z),Color3.new(1,1,1),Enum.Material.SmoothPlastic); p.Transparency=1; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
end

-- More crafted open-gate details without closing its central lane.
local gate = Instance.new("Folder"); gate.Name = "Expanded Phase 1 Gate Details"; gate.Parent = root
for _,side in ipairs({-1,1}) do
	setPart(gate,"Open Iron Gate Leaf",Vector3.new(16,20,2),Vector3.new(side*48,13,355),Color3.fromRGB(58,43,42),Enum.Material.Metal)
	setPart(gate,"Open Gate Gold Brace",Vector3.new(16,.8,2.4),Vector3.new(side*48,7,354),Color3.fromRGB(224,173,80),Enum.Material.Metal)
	setPart(gate,"Gate Lantern Housing",Vector3.new(4,2,4),Vector3.new(side*54,25,345),Color3.fromRGB(230,179,78),Enum.Material.Metal)
	local glow=setPart(gate,"Gate Lantern",Vector3.new(3,3,3),Vector3.new(side*54,22,345),Color3.fromRGB(255,216,155),Enum.Material.Neon,Enum.PartType.Ball)
	local light=Instance.new("PointLight"); light.Color=glow.Color; light.Brightness=1.4; light.Range=22; light.Parent=glow
end
local crest=setPart(gate,"Gate Heart Crest",Vector3.new(5,5,1.5),Vector3.new(0,45,345),Color3.fromRGB(235,72,118),Enum.Material.Neon,Enum.PartType.Ball)
crest.CanCollide=false

-- Enrich the existing heart without changing its core silhouette or centered location.
local heart=town:FindFirstChild("Town Heart")
if heart then
	if not heart:GetAttribute("MovedOffMainRoad") then
		local delta=Vector3.new(54,0,0)
		for _,p in ipairs(heart:GetDescendants()) do if p:IsA("BasePart") then p.CFrame=p.CFrame+delta end end
		heart:SetAttribute("MovedOffMainRoad",true)
	end
	local base=heart:FindFirstChild("Heart Pedestal Base"); if base then base.Color=Color3.fromRGB(94,62,49); base.Material=Enum.Material.Slate end
	local crown=heart:FindFirstChild("Heart Pedestal Crown"); if crown then crown.Color=Color3.fromRGB(224,190,126); crown.Material=Enum.Material.Marble end
	local core=heart:FindFirstChild("Heart Sculpted Core")
	if core and not core:GetAttribute("ExpandedScaleApplied") then
		local center=Vector3.new(0,15,0); local scale=1.24
		for _,p in ipairs(core:GetDescendants()) do
			if p:IsA("BasePart") then local rotation=p.CFrame.Rotation; p.Size=p.Size*scale; p.CFrame=CFrame.new(center+(p.Position-center)*scale)*rotation end
		end
		core:SetAttribute("ExpandedScaleApplied",true)
	end
	local title=heart:FindFirstChild("Sign - TOWN HEART")
	if title and not title:GetAttribute("LetterOrderCorrected") then
		for _,stroke in ipairs(title:GetDescendants()) do
			if stroke:IsA("BasePart") and string.find(stroke.Name,"Letter Stroke") then
				local pos=stroke.Position;stroke.CFrame=CFrame.new(2*title.Position.X-pos.X,pos.Y,pos.Z)*stroke.CFrame.Rotation
			end
		end
		title:SetAttribute("LetterOrderCorrected",true)
	end
end

-- Keep the central travel lane unobstructed and give the heart its own paved approach.
local streetscape=town:FindFirstChild("Street Furniture and Planters")
if streetscape then
	for _,p in ipairs(streetscape:GetChildren()) do
		if p:IsA("BasePart") and math.abs(p.Position.Z)<.1 and p.Position.X>0 then
			if p.Name=="Streetlamp Post" or p.Name=="Streetlamp Hood" or p.Name=="Warm Lantern" then p.CFrame=CFrame.new(86,p.Position.Y,0)
			elseif p.Name=="Planter" or p.Name=="Shrub" then p.CFrame=CFrame.new(99,p.Position.Y,0) end
		end
	end
end
local approachName="Town Heart Plaza Approach";local oldApproach=town:FindFirstChild(approachName);if oldApproach then oldApproach:Destroy() end
local approach=Instance.new("Folder");approach.Name=approachName;approach.Parent=town
local path=setPart(approach,"Heart Plaza Connector",Vector3.new(34,.3,14),Vector3.new(36,.15,0),Color3.fromRGB(169,145,124),Enum.Material.Cobblestone);path.CanCollide=true

return "Phase 1 footprints, invisible boundaries, expanded perimeter, gate, and Town Heart pass applied"
