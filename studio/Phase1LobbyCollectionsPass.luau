-- Static Phase 1 lobby showroom pass. Creates catalog/display models only; no shop, audio,
-- crafting, leaderboard, inventory, combat, or animation behavior is implemented here.
local root=workspace:FindFirstChild("ChocoChaos_Phase1")
assert(root,"ChocoChaos_Phase1 not found")
local lobby=root:FindFirstChild("Lobby")
assert(lobby,"Lobby folder not found")
local old=lobby:FindFirstChild("Phase1 Collections and Exhibits")
if old then old:Destroy() end
local exhibit=Instance.new("Folder");exhibit.Name="Phase1 Collections and Exhibits";exhibit.Parent=lobby

local function part(parent,name,size,pos,color,material,shape,transparency)
	local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=typeof(pos)=="CFrame" and pos or CFrame.new(pos);p.Anchored=true;p.Color=color;p.Material=material
	if shape then p.Shape=shape end
	if transparency then p.Transparency=transparency end
	p.CanTouch=false;p.CastShadow=false;p.Parent=parent;return p
end
local function light(host,color,brightness,range)
	local l=Instance.new("PointLight");l.Color=color;l.Brightness=brightness;l.Range=range;l.Parent=host;return l
end

local glyphs={A="abcefg",B="cdefg",C="adef",D="bcdeg",E="adefg",F="aefg",G="acdefg",H="bcefg",I="bc",J="bcde",K="bcefg",L="def",M="abcefg",N="bcefg",O="abcdef",P="abefg",Q="abcdfg",R="abcefg",S="acdfg",T="defg",U="bcdef",V="bcdef",W="bcdef",X="bcefg",Y="bcdfg",Z="abdeg",["0"]="abcdef",["1"]="bc",["2"]="abdeg",["3"]="abcdg",["4"]="bcfg",["5"]="acdfg",["6"]="acdefg",["7"]="abc",["8"]="abcdefg",["9"]="abcdfg",["&"]="acdefg",["-"]="g"}
local seg={a={0,.55,.68,.1},g={0,0,.68,.1},d={0,-.55,.68,.1},f={-.34,.28,.1,.5},b={.34,.28,.1,.5},e={-.34,-.28,.1,.5},c={.34,-.28,.1,.5}}
local function raisedLabel(parent,text,width,height,cf,color)
	local board=part(parent,"Plaque - "..text,Vector3.new(width,height,.7),cf,Color3.fromRGB(59,37,35),Enum.Material.WoodPlanks)
	local scale=math.min(height*.76,width*.88/math.max(#text-.32,1));local z=cf.Position.Z+.4
	local group=Instance.new("Folder");group.Name="Raised 3D Lettering";group.Parent=board
	for i=1,#text do
		local ch=text:sub(i,i);local pattern=glyphs[ch] or "";local cx=cf.Position.X+(i-(#text+1)/2)*scale
		for j=1,#pattern do local s=seg[pattern:sub(j,j)];if s then local p=part(group,"Letter Stroke "..ch,Vector3.new(s[3]*scale,s[4]*scale,.16*scale),Vector3.new(cx+s[1]*scale,cf.Y+s[2]*scale,z),color,Enum.Material.Neon);p.CanCollide=false end end
	end
	return board
end
local function billboard(host,text,width,height,offset,color)
	local gui=Instance.new("BillboardGui");gui.Name="Display Caption";gui.Adornee=host;gui.Size=UDim2.fromOffset(width,height);gui.StudsOffsetWorldSpace=offset;gui.AlwaysOnTop=false;gui.Parent=host
	local t=Instance.new("TextLabel");t.Name="Caption";t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(48,31,30);t.BackgroundTransparency=.1;t.BorderSizePixel=0;t.Text=text;t.TextColor3=color;t.TextScaled=true;t.Font=Enum.Font.GothamBold;t.Parent=gui
	local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,5);corner.Parent=t
	return gui
end

-- Move the lobby arrival arch and spawn behind the new showroom, only once.
if not lobby:GetAttribute("ExpandedEntryMoved") then
	for _,name in ipairs({"Welcome Arch Left","Welcome Arch Right","Welcome Arch Top","Sign - CHOCO CHAOS"}) do
		local p=lobby:FindFirstChild(name)
		if p and p:IsA("BasePart") then local delta=Vector3.new(0,0,-48);p.CFrame=p.CFrame+delta;for _,d in ipairs(p:GetDescendants()) do if d:IsA("BasePart") then d.CFrame=d.CFrame+delta end end end
	end
	local spawn=lobby:FindFirstChild("LobbySpawn");if spawn then spawn.CFrame=CFrame.new(0,1.5,-500) end
	lobby:SetAttribute("ExpandedEntryMoved",true)
end
local lobbyFloor=lobby:FindFirstChild("Lobby Floor")
if lobbyFloor then lobbyFloor.Color=Color3.fromRGB(213,197,173);lobbyFloor.Material=Enum.Material.Marble;lobbyFloor.Reflectance=.04 end

-- A covered chocolate vault fills the expanded rear plaza and presents 100 distinct 3D designs.
local vault=Instance.new("Folder");vault.Name="100 Chocolate Designs - Visual Catalog";vault.Parent=exhibit
part(vault,"Vault Floor",Vector3.new(280,.8,72),Vector3.new(0,1.25,-450),Color3.fromRGB(103,67,51),Enum.Material.Marble)
for _,side in ipairs({-1,1}) do
	part(vault,"Vault Back Wall Wing",Vector3.new(112,25,2),Vector3.new(side*84,13,-486),Color3.fromRGB(101,59,46),Enum.Material.Brick)
	part(vault,"Vault Rear Entry Column",Vector3.new(4,24,4),Vector3.new(side*27,13,-486),Color3.fromRGB(83,51,43),Enum.Material.Marble)
end
part(vault,"Vault Rear Entry Header",Vector3.new(50,3,4),Vector3.new(0,25,-486),Color3.fromRGB(224,175,89),Enum.Material.Metal)
for _,side in ipairs({-1,1}) do
	part(vault,"Vault Side Wall",Vector3.new(2,25,72),Vector3.new(side*139,13,-450),Color3.fromRGB(114,72,53),Enum.Material.Brick)
	part(vault,"Vault Front Column",Vector3.new(5,25,5),Vector3.new(side*137,13,-414),Color3.fromRGB(83,51,43),Enum.Material.Marble)
	part(vault,"Column Gold Capital",Vector3.new(8,2,8),Vector3.new(side*137,26,-414),Color3.fromRGB(224,175,89),Enum.Material.Metal)
end
part(vault,"Vault Front Header",Vector3.new(274,5,8),Vector3.new(0,25,-414),Color3.fromRGB(67,41,37),Enum.Material.WoodPlanks)
part(vault,"Vault Roof Canopy",Vector3.new(280,2,74),Vector3.new(0,28,-450),Color3.fromRGB(73,42,37),Enum.Material.WoodPlanks)
raisedLabel(vault,"CHOCO VAULT",76,8,CFrame.new(0,37,-409),Color3.fromRGB(255,204,99))
for _,x in ipairs({-95,0,95}) do local lamp=part(vault,"Vault Ceiling Lantern",Vector3.new(4,2,4),Vector3.new(x,25,-449),Color3.fromRGB(255,209,145),Enum.Material.Neon,Enum.PartType.Ball);lamp.CanCollide=false;light(lamp,lamp.Color,1.6,30) end

local flavors={
	{"Classic Cocoa",Color3.fromRGB(91,48,32)},{"Caramel",Color3.fromRGB(190,122,57)},{"Hazelnut",Color3.fromRGB(145,87,52)},{"Raspberry",Color3.fromRGB(169,58,80)},{"Mint",Color3.fromRGB(78,156,128)},
	{"Orange",Color3.fromRGB(223,124,54)},{"Coconut",Color3.fromRGB(235,219,186)},{"Coffee",Color3.fromRGB(112,79,62)},{"Strawberry",Color3.fromRGB(222,111,143)},{"Pistachio",Color3.fromRGB(153,176,107)}
}
local types={"Chocolate Bar","Praline","Truffle","Wafer","Bonbon","Fudge Bite","Lollipop","Caramel Cup","Biscuit","Heart Chocolate"}
local cocoa=Color3.fromRGB(70,37,30);local cream=Color3.fromRGB(248,219,165);local gold=Color3.fromRGB(242,183,68)
local function candyModel(parent,flavorName,flavorColor,typeName,shapeIndex,position)
	local model=Instance.new("Model");model.Name=flavorName.." "..typeName
	local x,y,z=position.X,position.Y,position.Z
	local bodySize=Vector3.new(4,1.6,3.4);local bodyShape=Enum.PartType.Block;local bodyColor=shapeIndex%3==0 and flavorColor or cocoa;local bodyCf=CFrame.new(x,y,z)
	if shapeIndex==2 or shapeIndex==3 or shapeIndex==5 then bodySize=Vector3.new(3,2.7,2.9);bodyShape=Enum.PartType.Ball;bodyColor=flavorColor
	elseif shapeIndex==4 or shapeIndex==8 then bodySize=Vector3.new(1.9,2.9,2.9);bodyShape=Enum.PartType.Cylinder;bodyCf=CFrame.new(x,y,z)*CFrame.Angles(0,0,math.pi/2);bodyColor=flavorColor
	elseif shapeIndex==7 then bodySize=Vector3.new(2.5,2.5,2);bodyShape=Enum.PartType.Ball;bodyColor=flavorColor
	elseif shapeIndex==9 then bodySize=Vector3.new(1.9,2.9,2.9);bodyShape=Enum.PartType.Cylinder;bodyCf=CFrame.new(x,y,z)*CFrame.Angles(0,math.pi/2,0);bodyColor=Color3.fromRGB(139,86,57)
	elseif shapeIndex==10 then bodySize=Vector3.new(2.3,1.7,2);bodyShape=Enum.PartType.Wedge;bodyColor=flavorColor
	end
	local body=part(model,"Chocolate Shell",bodySize,bodyCf.Position,bodyColor,Enum.Material.SmoothPlastic,bodyShape);body.CFrame=bodyCf;body.CanCollide=false
	if shapeIndex==1 or shapeIndex==4 or shapeIndex==6 then
		for stripe=1,3 do local detail=part(model,"Raised Chocolate Segment",Vector3.new(.85,.18,2.2),Vector3.new(x+(stripe-2)*1.05,y+.88,z),flavorColor,Enum.Material.SmoothPlastic);detail.CanCollide=false end
	elseif shapeIndex==7 then
		local stick=part(model,"Lollipop Stick",Vector3.new(.42,2, .42),Vector3.new(x,y-1.95,z),Color3.fromRGB(239,220,180),Enum.Material.Wood);stick.CanCollide=false
	elseif shapeIndex==10 then
		for side=-1,1,2 do local lobe=part(model,"Heart Bonbon Lobe",Vector3.new(1.55,1.55,1.55),Vector3.new(x+side*.66,y+.65,z),flavorColor,Enum.Material.SmoothPlastic,Enum.PartType.Ball);lobe.CanCollide=false end
	end
	if shapeIndex%2==0 or shapeIndex==3 or shapeIndex==5 then
		local topping=part(model,"Flavor Drizzle",Vector3.new(.68,.36,2.05),Vector3.new(x,y+1.26,z),shapeIndex%2==0 and cream or gold,Enum.Material.SmoothPlastic);topping.CanCollide=false
	end
	model.Parent=parent
	return model
end
for typeIndex,typeName in ipairs(types) do
	local display=Instance.new("Model");display.Name=typeName.." Tasting Case"
	local x,z,feature
	if typeIndex<=8 then
		local column=(typeIndex-1)%4;local row=math.floor((typeIndex-1)/4);local xs={-105,-55,55,105}
		x,z,feature=xs[column+1],row==0 and -468 or -429,false
		part(display,"Case Cocoa Base",Vector3.new(49,1.2,23),Vector3.new(x,2.1,z),Color3.fromRGB(84,50,39),Enum.Material.WoodPlanks)
		part(display,"Lower Glass Shelf",Vector3.new(46,.7,20),Vector3.new(x,3,z),Color3.fromRGB(210,188,158),Enum.Material.Marble)
		part(display,"Upper Glass Shelf",Vector3.new(46,.7,20),Vector3.new(x,7.2,z),Color3.fromRGB(210,188,158),Enum.Material.Marble)
		for _,side in ipairs({-1,1}) do
			local panel=part(display,"Glass Case Side",Vector3.new(1,4,20),Vector3.new(x+side*23,5,z),Color3.fromRGB(222,239,241),Enum.Material.Glass,nil,.68);panel.CanCollide=false
		end
		for _,depth in ipairs({-1,1}) do local pane=part(display,"Glass Case Front",Vector3.new(46,4,1),Vector3.new(x,5,z+depth*9.5),Color3.fromRGB(222,239,241),Enum.Material.Glass,nil,.72);pane.CanCollide=false end
		raisedLabel(display,typeName:upper(),40,2.4,CFrame.new(x,11,z+12),Color3.fromRGB(255,217,141))
	else
		z=typeIndex==9 and -468 or -429;x=0;feature=true
		part(display,"Suspended Showcase Shelf",Vector3.new(48,.8,16),Vector3.new(0,17.5,z),Color3.fromRGB(109,70,48),Enum.Material.WoodPlanks)
		part(display,"Suspended Showcase Upper Shelf",Vector3.new(48,.8,16),Vector3.new(0,22,z),Color3.fromRGB(205,180,146),Enum.Material.Marble)
		raisedLabel(display,typeName:upper(),42,2.3,CFrame.new(0,26,z+9),Color3.fromRGB(255,217,141))
	end
	for taste=1,10 do
		local slot=(taste-1)%5;local level=math.floor((taste-1)/5);local y
		if feature then y=level==0 and 19.7 or 24.1 else y=level==0 and 4.4 or 8.65 end
		candyModel(display,flavors[taste][1],flavors[taste][2],typeName,typeIndex,Vector3.new(x+(slot-2)*8,y,z))
	end
	display.Parent=vault
	task.wait(.03)
end

-- 16 static weapon design studies, mounted on a lobby-side armory wall.
local armory=Instance.new("Folder");armory.Name="16 Weapon Designs - Visual Catalog";armory.Parent=exhibit
part(armory,"Armory Backboard",Vector3.new(2,31,112),Vector3.new(-144,16,-367),Color3.fromRGB(67,48,44),Enum.Material.WoodPlanks)
for _,z in ipairs({-413,-321}) do part(armory,"Armory Gold Edge",Vector3.new(1,31,1),Vector3.new(-142.5,16,z),gold,Enum.Material.Metal) end
local weapons={"Knife","Sword","Desert Eagle","Revolver","Semi-Automatic Pistol","Pump Shotgun","Double-Barrel Shotgun","SK12","UMP","M416","AKM","P90","Minigun","Laser Gun","Rocket Launcher","Grenade Launcher"}
local metals={Color3.fromRGB(73,62,58),Color3.fromRGB(119,85,52),Color3.fromRGB(69,80,79),Color3.fromRGB(106,54,50)}
local function weaponCaption(host,text)
	local gui=Instance.new("BillboardGui");gui.Name="Weapon Name Display";gui.Adornee=host;gui.Size=UDim2.fromOffset(82,16);gui.StudsOffsetWorldSpace=Vector3.new(3,2.5,0);gui.AlwaysOnTop=false;gui.Parent=host
	local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundColor3=Color3.fromRGB(51,33,31);label.BackgroundTransparency=.12;label.Text=text;label.TextColor3=Color3.fromRGB(255,225,172);label.TextScaled=true;label.Font=Enum.Font.GothamBold;label.Parent=gui
end
for i,name in ipairs(weapons) do
	local row=math.floor((i-1)/4);local col=(i-1)%4;local y=5+row*5.2;local z=-405+col*25
	local model=Instance.new("Model");model.Name="Weapon Design - "..name
	local accent=metals[(i-1)%#metals+1];local body=part(model,"Display Receiver",Vector3.new(1.5,1.4,4.6),Vector3.new(-138,y,z),accent,Enum.Material.Metal)
	if i==1 or i==2 then
		local blade=part(model,"Cocoa Steel Blade",Vector3.new(.5,.45,i==1 and 4.8 or 8),Vector3.new(-138,y,z+3),Color3.fromRGB(210,207,192),Enum.Material.Metal);blade.CFrame=blade.CFrame*CFrame.Angles(0,0,0);blade.CanCollide=false
		part(model,"Gold Crossguard",Vector3.new(2,.5,.8),Vector3.new(-138,y,z-.2),gold,Enum.Material.Metal)
		part(model,"Chocolate Grip",Vector3.new(.8,.8,1.7),Vector3.new(-138,y,z-1.7),Color3.fromRGB(93,52,39),Enum.Material.WoodPlanks)
	else
		local length=(i>=6 and i<=12) and 5.5 or 3.2
		part(model,"Weapon Barrel",Vector3.new(.55,.55,length),Vector3.new(-138,y,z+3.6),Color3.fromRGB(44,45,45),Enum.Material.Metal)
		part(model,"Cocoa Grip",Vector3.new(.8,1.6,1),Vector3.new(-138,y-1.2,z-.4),Color3.fromRGB(89,54,41),Enum.Material.WoodPlanks)
		part(model,"Magazine",Vector3.new(.8,1.7,1.1),Vector3.new(-138,y-1.25,z+1.1),i%2==0 and accent or Color3.fromRGB(56,57,58),Enum.Material.Metal)
		if i>=8 and i<=13 then part(model,"Shoulder Stock",Vector3.new(1,1.1,2.8),Vector3.new(-138,y,z-3.4),Color3.fromRGB(103,62,44),Enum.Material.WoodPlanks) end
		if i==13 then for rotor=1,3 do part(model,"Minigun Barrel Cluster",Vector3.new(.4,.4,5.2),Vector3.new(-138+(rotor-2)*.55,y+.45,z+4),Color3.fromRGB(53,54,56),Enum.Material.Metal) end end
		if i==14 then local beam=part(model,"Neon Laser Emitter",Vector3.new(.65,.7,2.3),Vector3.new(-138,y+.2,z+5),Color3.fromRGB(91,234,237),Enum.Material.Neon);beam.CanCollide=false end
		if i==15 or i==16 then local nose=part(model,"Launcher Nose",Vector3.new(1.6,1.6,2),Vector3.new(-138,y,z+5.7),i==15 and Color3.fromRGB(172,70,54) or gold,Enum.Material.Metal);nose.Shape=Enum.PartType.Cylinder;nose.CFrame=nose.CFrame*CFrame.Angles(0,math.pi/2,0) end
	end
	model.Parent=armory
	task.wait(.01)
end
local armoryTitle=part(armory,"Armory Title Marker",Vector3.new(1,1,1),Vector3.new(-138,32,-367),gold,Enum.Material.Neon,Enum.PartType.Ball);armoryTitle.Transparency=1;armoryTitle.CanCollide=false;billboard(armoryTitle,"ARMORY COLLECTION",135,22,Vector3.new(3,0,0),Color3.fromRGB(255,208,113))

-- Static equipment scale models on the east side of the lobby: crafting, scrapping, mixing.
local production=Instance.new("Folder");production.Name="Crafting Scrapper Mixer - Visual Exhibits";production.Parent=exhibit
local stations={{"Crafting Table",-300},{"Creature Scrapper",-350},{"Chocolate Mixer",-400}}
for i,station in ipairs(stations) do
	local model=Instance.new("Model");model.Name=station[1].." - Lobby Display"
	local x,z=114,station[2]
	part(model,"Display Plinth",Vector3.new(26,1,24),Vector3.new(x,1.5,z),Color3.fromRGB(88,55,45),Enum.Material.Marble)
	if i==1 then
		for _,sx in ipairs({-9,9}) do for _,sz in ipairs({-8,8}) do part(model,"Heavy Table Leg",Vector3.new(2,6,2),Vector3.new(x+sx,4.5,z+sz),Color3.fromRGB(70,47,38),Enum.Material.WoodPlanks) end end
		part(model,"Worktop",Vector3.new(23,2,20),Vector3.new(x,8,z),Color3.fromRGB(128,82,52),Enum.Material.WoodPlanks)
		part(model,"Crafting Anvil",Vector3.new(8,3,5),Vector3.new(x-4,10.5,z-3),Color3.fromRGB(69,71,73),Enum.Material.Metal)
		for ingot=1,3 do part(model,"Metal Ingot Display",Vector3.new(4,1.2,2),Vector3.new(x+6,9.7,z+(ingot-2)*3),gold,Enum.Material.Metal) end
		part(model,"Hammer Display Handle",Vector3.new(1,5,1),Vector3.new(x+3,11,z+5),Color3.fromRGB(97,58,40),Enum.Material.Wood)
		part(model,"Hammer Display Head",Vector3.new(5,1.7,2),Vector3.new(x+3,13,z+5),Color3.fromRGB(92,94,94),Enum.Material.Metal)
	elseif i==2 then
		part(model,"Scrapper Housing",Vector3.new(20,12,14),Vector3.new(x,8,z),Color3.fromRGB(76,69,64),Enum.Material.Metal)
		part(model,"Scrapper Intake Hopper",Vector3.new(16,7,14),Vector3.new(x,16,z),Color3.fromRGB(122,83,53),Enum.Material.CorrodedMetal)
		for roller=1,3 do local r=part(model,"Scrapper Roller",Vector3.new(4,4,11),Vector3.new(x+(roller-2)*5,5,z-1),gold,Enum.Material.Metal,Enum.PartType.Cylinder);r.CFrame=r.CFrame*CFrame.Angles(0,0,math.pi/2) end
		part(model,"Output Cocoa Tray",Vector3.new(13,2,7),Vector3.new(x,2.5,z+11),Color3.fromRGB(89,48,31),Enum.Material.WoodPlanks)
	else
		part(model,"Mixer Pedestal",Vector3.new(15,7,13),Vector3.new(x,5,z),Color3.fromRGB(93,86,75),Enum.Material.Metal)
		local bowl=part(model,"Mixer Bowl",Vector3.new(15,7,15),Vector3.new(x,11,z),Color3.fromRGB(178,153,119),Enum.Material.Metal,Enum.PartType.Ball)
		part(model,"Chocolate Mixture",Vector3.new(11,3,11),Vector3.new(x,13,z),Color3.fromRGB(93,44,32),Enum.Material.SmoothPlastic,Enum.PartType.Ball)
		part(model,"Mixer Paddle",Vector3.new(1.5,13,1.5),Vector3.new(x,17,z),gold,Enum.Material.Metal)
		part(model,"Mixer Cross Paddle",Vector3.new(9,1.5,2),Vector3.new(x,14,z),gold,Enum.Material.Metal)
		bowl.CanCollide=false
	end
	raisedLabel(model,station[1]:upper(),22,2.4,CFrame.new(x,22,z-11),Color3.fromRGB(255,214,138))
	model.Parent=production;task.wait(.02)
end

-- Attractive physical leaderboard boards, awaiting later-phase live data.
local boards=Instance.new("Folder");boards.Name="Lobby Leaderboards - Visual Boards";boards.Parent=exhibit
local boardSpecs={
	{Title="MOST DAYS SURVIVED",Key="DaysSurvived"},
	{Title="MOST ZOMBIES KILLED",Key="ZombiesKilled"},
	{Title="MOST CHOCO COINS EARNED",Key="ChocoCoinsEarned"},
}
for index,spec in ipairs(boardSpecs) do
	local title=spec.Title
	local z=-430+(index-1)*43;local board=Instance.new("Model");board.Name=title.." - Static Display";board:SetAttribute("LeaderboardKey",spec.Key)
	part(board,"Leaderboard Frame",Vector3.new(3,30,36),Vector3.new(143,16,z),Color3.fromRGB(73,48,40),Enum.Material.WoodPlanks)
	part(board,"Leaderboard Screen",Vector3.new(.7,25,30),Vector3.new(141.1,16,z),Color3.fromRGB(35,52,56),Enum.Material.Glass)
	for rank=1,5 do
		local y=25-(rank-1)*4.3
		local coin=part(board,"Rank Medallion",Vector3.new(.8,2,2),Vector3.new(140.5,y,z-11),rank==1 and gold or Color3.fromRGB(186,181,167),Enum.Material.Metal,Enum.PartType.Ball)
		coin.CanCollide=false
		local row=part(board,"Leaderboard Entry Slot",Vector3.new(.5,2.2,19),Vector3.new(140.4,y,z+3),Color3.fromRGB(99,113,107),Enum.Material.SmoothPlastic);row.CanCollide=false
	end
	local tag=part(board,"Leaderboard Title Marker",Vector3.new(1,1,1),Vector3.new(140,31,z),gold,Enum.Material.Neon,Enum.PartType.Ball);tag.Transparency=1;tag.CanCollide=false;billboard(tag,title,88,15,Vector3.new(0,1,0),Color3.fromRGB(255,224,154))
	board.Parent=boards
end

return "Lobby showroom added: 100 named chocolate models, 16 weapon designs, crafting/scrapper/mixer displays, and three live-data-ready leaderboard boards for days survived, zombies killed, and Choco Coins earned"
