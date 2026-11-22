-- Adds a second, fully furnished ring of NPC homes to the existing Phase 1 town.
-- Existing homes remain untouched; each new home clones a different furnished template.
local root=workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root,"ChocoChaos_Phase1 not found")
local town=root:FindFirstChild("Town")
local homes=town and town:FindFirstChild("NPC Homes - loot locations")
assert(homes,"NPC home folder not found")
local details=homes:FindFirstChild("Expanded Home Realism Details")
if not details then details=Instance.new("Folder"); details.Name="Expanded Home Realism Details"; details.Parent=homes end
local spots={{-180,-145},{180,-145},{-180,-10},{180,-10},{-180,110},{180,110},{-180,230},{180,230}}
local accents={Color3.fromRGB(221,93,132),Color3.fromRGB(229,171,64),Color3.fromRGB(101,180,145),Color3.fromRGB(144,128,198),Color3.fromRGB(227,130,74),Color3.fromRGB(106,159,200),Color3.fromRGB(198,105,155),Color3.fromRGB(161,177,93)}
local warm=Color3.fromRGB(255,206,142)
local function part(parent,name,size,pos,color,material,shape)
	local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=CFrame.new(pos);p.Anchored=true;p.Color=color;p.Material=material
	if shape then p.Shape=shape end;p.Parent=parent;return p
end
for i,spot in ipairs(spots) do
	local homeName=string.format("NPC Home %02d",i+8)
	if not homes:FindFirstChild(homeName) then
		local source=homes:FindFirstChild(string.format("NPC Home %02d",i+1))
		assert(source and source:IsA("Model"),"Missing furnished template "..tostring(i+1))
		local clone=source:Clone();local pivot=clone:GetPivot();clone:PivotTo(pivot+Vector3.new(spot[1]-pivot.Position.X,0,spot[2]-pivot.Position.Z));clone.Name=homeName
		local resident=clone:FindFirstChild("NPC Resident Display");if resident then resident.Name="Resident Display - Home "..string.format("%02d",i+8) end
		clone.Parent=homes
		local x,z=spot[1],spot[2];local side=x<0 and -1 or 1;local accent=accents[i]
		-- Connect each new home's porch path to the sidewalk with a short paved spur.
		part(clone,"Home Spur Extension",Vector3.new(65,.22,6),Vector3.new(side*62.5,.13,z-22),Color3.fromRGB(183,163,143),Enum.Material.Concrete)
		part(clone,"Ridge Cap Detail",Vector3.new(34,.7,1.1),Vector3.new(x,19.4,z),Color3.fromRGB(94,51,39),Enum.Material.WoodPlanks)
		part(clone,"Warm Porch Lantern Plate",Vector3.new(2.2,4,1),Vector3.new(x+side*7,8,z-19),Color3.fromRGB(62,41,36),Enum.Material.Metal)
		local bulb=part(clone,"Warm Porch Lantern",Vector3.new(2.4,2.4,2.4),Vector3.new(x+side*7,10,z-20),warm,Enum.Material.Neon,Enum.PartType.Ball)
		local light=Instance.new("PointLight");light.Color=warm;light.Brightness=1.1;light.Range=18;light.Parent=bulb
		part(clone,"Window Flower Box",Vector3.new(10,1.4,2.2),Vector3.new(x,5,z-18),Color3.fromRGB(104,62,42),Enum.Material.WoodPlanks)
		for flower=-1,1 do part(clone,"Window Flower",Vector3.new(2,2,2),Vector3.new(x+flower*3,6.4,z-18),accent,Enum.Material.Grass,Enum.PartType.Ball) end
		local chimney=clone:FindFirstChild("Roof Chimney",true)
		if chimney and chimney:IsA("BasePart") then part(clone,"Chimney Cap Detail",Vector3.new(chimney.Size.X+2,1.2,chimney.Size.Z+2),chimney.Position+Vector3.new(0,chimney.Size.Y/2+.6,0),Color3.fromRGB(91,49,39),Enum.Material.Brick) end
		local residentLight=part(clone,"Interior Window Glow",Vector3.new(1,1,1),Vector3.new(x,7,z-18),warm,Enum.Material.Neon,Enum.PartType.Ball);residentLight.Transparency=.35;residentLight.CanCollide=false
	end
end
return "Expanded the town to 16 furnished NPC homes with connected paths and porch/window details"
