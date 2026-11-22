local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (root and root:FindFirstChild("Town")) then return end
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getState = remotes:WaitForChild("GetCraftingState")
local craft = remotes:WaitForChild("CraftDefense")
local place = remotes:WaitForChild("PlaceDefense")
local move = remotes:WaitForChild("MoveDefense")
local repair = remotes:WaitForChild("RepairDefense")
local loadAmmo = remotes:WaitForChild("LoadTurretAmmo")
local mouse = player:GetMouse()

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosCrafting", false, 25
gui.Parent = player:WaitForChild("PlayerGui")
local open = Instance.new("TextButton")
open.AnchorPoint, open.Position, open.Size = Vector2.new(0, 1), UDim2.new(0, 16, 1, -70), UDim2.fromOffset(145, 42)
open.BackgroundColor3, open.TextColor3 = Color3.fromRGB(76, 43, 35), Color3.fromRGB(255, 231, 192)
open.Text, open.TextSize, open.Font = "CRAFT / DEFEND", 13, Enum.Font.GothamBold
open.Parent = gui
local oc = Instance.new("UICorner"); oc.CornerRadius = UDim.new(0, 10); oc.Parent = open
local os = Instance.new("UIStroke"); os.Color = Color3.fromRGB(231, 183, 105); os.Parent = open

local panel = Instance.new("Frame")
panel.AnchorPoint, panel.Position, panel.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(0.95, 0, 0.72, 0)
panel.BackgroundColor3, panel.Visible, panel.Parent = Color3.fromRGB(53, 31, 29), false, gui
local panelConstraint = Instance.new("UISizeConstraint")
panelConstraint.MaxSize = Vector2.new(470, 420)
panelConstraint.MinSize = Vector2.new(280, 300)
panelConstraint.Parent = panel
local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 14); pc.Parent = panel
local ps = Instance.new("UIStroke"); ps.Color = Color3.fromRGB(231, 183, 105); ps.Thickness = 2; ps.Parent = panel
local title = Instance.new("TextLabel")
title.Position, title.Size = UDim2.fromOffset(14, 8), UDim2.new(1, -60, 0, 30)
title.BackgroundTransparency, title.TextColor3, title.Font, title.TextSize = 1, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 19
title.Text, title.Parent = "CRAFTING & DEFENSE", panel
local close = Instance.new("TextButton")
close.Position, close.Size = UDim2.new(1, -42, 0, 8), UDim2.fromOffset(30, 28)
close.BackgroundColor3, close.TextColor3, close.Text, close.Font = Color3.fromRGB(86, 49, 39), Color3.fromRGB(255, 231, 192), "X", Enum.Font.GothamBold
close.Parent = panel
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 7); cc.Parent = close
local status = Instance.new("TextLabel")
status.Position, status.Size = UDim2.fromOffset(14, 42), UDim2.new(1, -28, 0, 26)
status.BackgroundTransparency, status.TextColor3, status.Font, status.TextSize = 1, Color3.fromRGB(255, 231, 192), Enum.Font.Gotham, 13
status.TextXAlignment, status.Text = Enum.TextXAlignment.Left, "Select a recipe to craft."
status.Parent = panel
local actions = Instance.new("Frame")
actions.Position, actions.Size, actions.BackgroundTransparency = UDim2.fromOffset(12, 72), UDim2.new(1, -24, 0, 38), 1
actions.Parent = panel
local actionLayout = Instance.new("UIListLayout"); actionLayout.FillDirection = Enum.FillDirection.Horizontal; actionLayout.Padding = UDim.new(0, 6); actionLayout.Parent = actions
local scroll = Instance.new("ScrollingFrame")
scroll.Position, scroll.Size = UDim2.fromOffset(12, 118), UDim2.new(1, -24, 1, -130)
scroll.BackgroundColor3, scroll.BorderSizePixel = Color3.fromRGB(86, 49, 39), 0
scroll.ScrollBarThickness, scroll.AutomaticCanvasSize, scroll.CanvasSize = 6, Enum.AutomaticSize.Y, UDim2.new()
scroll.Parent = panel
local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 8); sc.Parent = scroll
local list = Instance.new("UIListLayout"); list.Padding = UDim.new(0, 6); list.Parent = scroll
local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 8); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8); pad.Parent = scroll

local pendingPlacement
local pendingAction
local pendingMoveModel
local zoneHighlights = {}
local function setBuildZoneHighlights(enabled)
	for _, highlight in ipairs(zoneHighlights) do
		if highlight.Parent then highlight:Destroy() end
	end
	table.clear(zoneHighlights)
	if not enabled then return end
	local town = root:FindFirstChild("Town")
	local zones = town and town:FindFirstChild("DefensePlacementZones")
	if not zones then return end
	for _, zone in ipairs(zones:GetChildren()) do
		if zone:IsA("BasePart") and zone:GetAttribute("ChocoChaosGeneratedBuildZone") == true then
			local marker = Instance.new("Part")
			marker.Name = "LocalDefenseBuildZoneMarker"
			marker.Size = Vector3.new(zone.Size.X, 0.14, zone.Size.Z)
			marker.CFrame = zone.CFrame * CFrame.new(0, -zone.Size.Y / 2 + 0.08, 0)
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanTouch = false
			marker.CanQuery = false
			marker.Material = Enum.Material.ForceField
			marker.Color = Color3.fromRGB(96, 214, 151)
			marker.Transparency = 0.76
			marker.Parent = workspace
			local outline = Instance.new("SelectionBox")
			outline.Name = "BuildZoneOutline"
			outline.Adornee = marker
			outline.Color3 = Color3.fromRGB(147, 255, 190)
			outline.LineThickness = 0.055
			outline.SurfaceTransparency = 1
			outline.Parent = marker
			table.insert(zoneHighlights, marker)
		end
	end
end
local refresh
local function actionButton(name, callback)
	local button = Instance.new("TextButton")
	button.Size, button.BackgroundColor3 = UDim2.new(0.333, -5, 1, 0), Color3.fromRGB(116, 68, 44)
	button.Text, button.TextColor3, button.Font, button.TextSize = name, Color3.fromRGB(255, 231, 192), Enum.Font.GothamBold, 11
	button.Parent = actions
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 7); c.Parent = button
	button.Activated:Connect(callback)
end
local function clearRows()
	for _, child in ipairs(scroll:GetChildren()) do if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end end
end
local function section(value)
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.new(1, -4, 0, 24), 1
	label.Text, label.TextColor3, label.Font, label.TextSize = value, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 13
	label.TextXAlignment, label.Parent = Enum.TextXAlignment.Left, scroll
end
local function getSelectedDefense(targetPart)
	local current = targetPart or mouse.Target
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local town = root and root:FindFirstChild("Town")
	local folder = town and town:FindFirstChild("Defenses")
	while current and folder and current.Parent ~= folder do current = current.Parent end
	if current and folder and current.Parent == folder and current:IsA("Model") then return current end
	return nil
end

local function row(recipe, count)
	local frame = Instance.new("Frame")
	frame.Size, frame.BackgroundColor3 = UDim2.new(1, -4, 0, 44), Color3.fromRGB(53, 31, 29)
	frame.Parent = scroll
	local label = Instance.new("TextLabel")
	label.Position, label.Size = UDim2.fromOffset(8, 0), UDim2.new(1, -174, 1, 0)
	label.BackgroundTransparency, label.TextColor3, label.Font, label.TextSize = 1, Color3.fromRGB(255, 231, 192), Enum.Font.Gotham, 12
	label.TextXAlignment, label.TextWrapped = Enum.TextXAlignment.Left, true
	local costs = {}
	for key, value in pairs(recipe.Costs or {}) do table.insert(costs, key .. " " .. value) end
	table.sort(costs)
	label.Text = recipe.Name .. "  •  " .. (#costs > 0 and table.concat(costs, ", ") or "COSTS NOT SET") .. "  •  OWNED " .. count
	label.Parent = frame
	local craftButton = Instance.new("TextButton")
	craftButton.Position, craftButton.Size = UDim2.new(1, -158, 0.5, -15), UDim2.fromOffset(72, 30)
	craftButton.BackgroundColor3, craftButton.TextColor3, craftButton.Text = Color3.fromRGB(116, 68, 44), Color3.fromRGB(255, 231, 192), "CRAFT"
	craftButton.Font, craftButton.TextSize, craftButton.Parent = Enum.Font.GothamBold, 11, frame
	local placeButton = Instance.new("TextButton")
	placeButton.Position, placeButton.Size = UDim2.new(1, -80, 0.5, -15), UDim2.fromOffset(72, 30)
	placeButton.BackgroundColor3, placeButton.TextColor3, placeButton.Text = Color3.fromRGB(86, 72, 42), Color3.fromRGB(255, 231, 192), "PLACE"
	placeButton.Font, placeButton.TextSize, placeButton.Parent = Enum.Font.GothamBold, 11, frame
	for _, button in ipairs({craftButton, placeButton}) do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = button end
	craftButton.Activated:Connect(function()
		local ok, success, message = pcall(function() return craft:InvokeServer(recipe.Id) end)
		status.Text = ok and (message or (success and "Crafted" or "Craft failed")) or "Craft request failed"
		task.defer(function() if panel.Visible then refresh() end end)
	end)
	placeButton.Active = count > 0
	placeButton.TextTransparency = count > 0 and 0 or 0.5
	placeButton.Activated:Connect(function()
		if count <= 0 then return end
		pendingPlacement = recipe.Id
		pendingAction, pendingMoveModel = "Place", nil
		setBuildZoneHighlights(true)
		status.Text = "BUILD ZONES HIGHLIGHTED  •  click or tap a green area."
	end)
end
refresh = function()
	clearRows()
	local ok, state, message = pcall(function() return getState:InvokeServer() end)
	if not ok or type(state) ~= "table" then status.Text = message or "Join a match to craft defenses"; return end
	local resources = {}
	for key, value in pairs(state.TeamResources) do table.insert(resources, key .. " " .. value) end
	table.sort(resources)
	status.Text = "TEAM RESOURCES: " .. (#resources > 0 and table.concat(resources, " • ") or "none")
	section("DEFENSE RECIPES")
	if #state.Catalog.Recipes == 0 then section("No approved defense recipes configured yet") end
	for _, recipe in ipairs(state.Catalog.Recipes) do row(recipe, state.CraftedDefenses[recipe.Id] or 0) end
	section("TURRET RULE: LOAD EXACTLY " .. tostring(state.Catalog.TurretAmmoBoxesRequired) .. " AMMO BOXES")
end
actionButton("REPAIR TARGET", function() pendingAction = "Repair"; pendingPlacement = nil; status.Text = "Click a placed defense to repair." end)
actionButton("LOAD TURRET", function() pendingAction = "Load"; pendingPlacement = nil; status.Text = "Click a placed turret to load ammo." end)
actionButton("MOVE TARGET", function() pendingAction = "MoveSelect"; pendingPlacement = nil; pendingMoveModel = nil; status.Text = "Click a placed defense, then click its new position." end)

local function raycastAt(screenPosition)
	local camera = workspace.CurrentCamera
	if not camera then return nil, nil end
	local ray = camera:ScreenPointToRay(screenPosition.X, screenPosition.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {player.Character}
	params.IgnoreWater = true
	local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
	return result and result.Instance, result and result.Position
end

local function handleWorldAction(targetPart, worldPosition)
	if not panel.Visible then return end
	if pendingPlacement then
		local id = pendingPlacement
		local ok, success, message = pcall(function() return place:InvokeServer(id, worldPosition) end)
		status.Text = ok and (message or (success and "Placed" or "Placement failed")) or "Placement request failed"
		if ok and success then
			pendingPlacement = nil
			setBuildZoneHighlights(false)
		end
		task.defer(refresh)
	elseif pendingAction == "Repair" or pendingAction == "Load" then
		local target = getSelectedDefense(targetPart)
		if not target then status.Text = "Select a placed defense"; return end
		local remote = pendingAction == "Repair" and repair or loadAmmo
		local ok, success, message = pcall(function() return remote:InvokeServer(target) end)
		status.Text = ok and (message or (success and "Done" or "Action failed")) or "Request failed"
		pendingAction = nil
		task.defer(refresh)
	elseif pendingAction == "MoveSelect" then
		local target = getSelectedDefense(targetPart)
		if not target then status.Text = "Select a placed defense"; return end
		pendingMoveModel = target
		pendingAction = "MovePlace"
		setBuildZoneHighlights(true)
		status.Text = "BUILD ZONES HIGHLIGHTED  •  choose the new position."
	elseif pendingAction == "MovePlace" and pendingMoveModel then
		local target = pendingMoveModel
		pendingMoveModel, pendingAction = nil, nil
		local ok, success, message = pcall(function() return move:InvokeServer(target, worldPosition) end)
		setBuildZoneHighlights(false)
		status.Text = ok and (message or (success and "Moved" or "Move failed")) or "Move request failed"
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or input.UserInputType ~= Enum.UserInputType.MouseButton1 or not panel.Visible then return end
	handleWorldAction(mouse.Target, mouse.Hit.Position)
end)
UserInputService.TouchTapInWorld:Connect(function(position, processed)
	if processed or not panel.Visible then return end
	local target, worldPosition = raycastAt(position)
	if target and worldPosition then handleWorldAction(target, worldPosition) end
end)

local function nearCraftingTable()
	if player:GetAttribute("InChocoMatch") ~= true then return false end
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	local town = root:FindFirstChild("Town")
	local tableModel = town and town:FindFirstChild("Crafting Table", true)
	local position = tableModel and (tableModel:IsA("Model") and tableModel:GetPivot().Position or (tableModel:IsA("BasePart") and tableModel.Position))
	return rootPart ~= nil and position ~= nil and (rootPart.Position - position).Magnitude <= 24
end

open.Visible = false
open.Activated:Connect(function() panel.Visible = not panel.Visible; if panel.Visible then refresh() else pendingPlacement = nil; pendingAction = nil; setBuildZoneHighlights(false) end end)
close.Activated:Connect(function() panel.Visible = false; pendingPlacement = nil; pendingAction = nil; setBuildZoneHighlights(false) end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.E and open.Visible then
		panel.Visible = not panel.Visible
		if panel.Visible then refresh() else pendingPlacement = nil; pendingAction = nil; setBuildZoneHighlights(false) end
	elseif not processed and input.KeyCode == Enum.KeyCode.Escape then
		panel.Visible = false
		pendingPlacement = nil
		pendingAction = nil
		setBuildZoneHighlights(false)
	end
end)
RunService.Heartbeat:Connect(function()
	local near = nearCraftingTable()
	open.Visible = near and not panel.Visible
	if panel.Visible and not near then
		panel.Visible = false
		pendingPlacement = nil
		pendingAction = nil
		setBuildZoneHighlights(false)
	end
end)
player:GetAttributeChangedSignal("InChocoMatch"):Connect(function()
	if not player:GetAttribute("InChocoMatch") then
		panel.Visible, open.Visible = false, false
		pendingPlacement, pendingAction = nil, nil
		setBuildZoneHighlights(false)
	end
end)