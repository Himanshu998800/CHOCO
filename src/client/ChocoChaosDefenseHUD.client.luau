local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local mouse = player:GetMouse()
local catalogRemote = remotes:WaitForChild("GetCraftingCatalog")
local stateRemote = remotes:WaitForChild("GetCraftingState")
local craftRemote = remotes:WaitForChild("CraftDefense")
local placeRemote = remotes:WaitForChild("PlaceDefense")
local loadRemote = remotes:WaitForChild("LoadTurretAmmo")
local repairRemote = remotes:WaitForChild("RepairDefense")

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosDefenseWorkshop"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "WorkshopPanel"
panel.AnchorPoint = Vector2.new(1, 0.5)
panel.Position = UDim2.new(1, -10, 0.52, 0)
panel.Size = UDim2.fromOffset(310, 420)
panel.BackgroundColor3 = Color3.fromRGB(38, 26, 30)
panel.Visible = false
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 13)
corner.Parent = panel
local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(198, 151, 94)
outline.Thickness = 1.5
outline.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(14, 9)
title.Size = UDim2.new(1, -28, 0, 28)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 224, 184)
title.Text = "DEFENSE WORKSHOP  [B]"
title.Parent = panel

local resources = Instance.new("TextLabel")
resources.BackgroundTransparency = 1
resources.Position = UDim2.fromOffset(14, 38)
resources.Size = UDim2.new(1, -28, 0, 22)
resources.Font = Enum.Font.GothamMedium
resources.TextSize = 12
resources.TextXAlignment = Enum.TextXAlignment.Left
resources.TextColor3 = Color3.fromRGB(222, 194, 159)
resources.Parent = panel

local status = Instance.new("TextLabel")
status.BackgroundColor3 = Color3.fromRGB(61, 42, 43)
status.Position = UDim2.fromOffset(12, 65)
status.Size = UDim2.new(1, -24, 0, 36)
status.Font = Enum.Font.GothamMedium
status.TextSize = 12
status.TextWrapped = true
status.TextColor3 = Color3.fromRGB(255, 226, 187)
status.Text = "Craft defenses, then place them in marked zones."
status.Parent = panel
local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 8)
statusCorner.Parent = status

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Recipes"
scroll.Position = UDim2.fromOffset(12, 110)
scroll.Size = UDim2.new(1, -24, 1, -168)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.Parent = panel
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 7)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = scroll

local actions = Instance.new("Frame")
actions.BackgroundTransparency = 1
actions.AnchorPoint = Vector2.new(0, 1)
actions.Position = UDim2.new(0, 12, 1, -10)
actions.Size = UDim2.new(1, -24, 0, 48)
actions.Parent = panel

local function makeButton(parent, text, position, size)
	local button = Instance.new("TextButton")
	button.Position, button.Size = position, size
	button.BackgroundColor3 = Color3.fromRGB(112, 70, 53)
	button.TextColor3 = Color3.fromRGB(255, 235, 205)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 12
	button.Text = text
	button.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = button
	return button
end

local loadButton = makeButton(actions, "LOAD AMMO", UDim2.new(0, 0, 0, 0), UDim2.new(0.34, -5, 1, 0))
local repairButton = makeButton(actions, "REPAIR", UDim2.new(0.34, 2, 0, 0), UDim2.new(0.31, -4, 1, 0))
local refreshButton = makeButton(actions, "REFRESH", UDim2.new(0.65, 4, 0, 0), UDim2.new(0.35, -4, 1, 0))

local currentMode, selectedDefense, busy = nil, nil, false
local currentCatalog, currentState = {}, nil

local function showStatus(message)
	status.Text = tostring(message)
end

local function invoke(remote, ...)
	local args = table.pack(...)
	local ok, a, b = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
	if not ok then return false, "Server request failed" end
	return a, b
end

local function refresh()
	if busy then return end
	busy = true
	local okCatalog, catalog = pcall(function() return catalogRemote:InvokeServer() end)
	local okState, state = pcall(function() return stateRemote:InvokeServer() end)
	if not okCatalog or not okState or type(catalog) ~= "table" or type(state) ~= "table" then
		showStatus("Workshop data unavailable. Try refresh.")
		busy = false
		return
	end
	currentCatalog, currentState = catalog, state
	local r = state.TeamResources or {}
	resources.Text = string.format("WOOD %d   METAL %d   AMMO BOXES %d", r.Wood or 0, r.Metal or 0, r.AmmoBoxes or 0)
	for _, child in ipairs(scroll:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
	for index, recipe in ipairs(catalog.Recipes or {}) do
		local row = Instance.new("Frame")
		row.LayoutOrder = index
		row.Size = UDim2.new(1, -6, 0, 66)
		row.BackgroundColor3 = Color3.fromRGB(57, 39, 40)
		row.Parent = scroll
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0, 8)
		rc.Parent = row
		local name = Instance.new("TextLabel")
		name.BackgroundTransparency = 1
		name.Position = UDim2.fromOffset(9, 4)
		name.Size = UDim2.new(1, -18, 0, 20)
		name.Font = Enum.Font.GothamBold
		name.TextSize = 13
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.TextColor3 = Color3.fromRGB(255, 224, 184)
		local count = (state.CraftedDefenses or {})[recipe.Id] or 0
		name.Text = string.format("%s  •  CRAFTED %d", recipe.Name, count)
		name.Parent = row
		local cost = Instance.new("TextLabel")
		cost.BackgroundTransparency = 1
		cost.Position = UDim2.fromOffset(9, 28)
		cost.Size = UDim2.new(1, -18, 0, 15)
		cost.Font = Enum.Font.Gotham
		cost.TextSize = 10
		cost.TextXAlignment = Enum.TextXAlignment.Left
		cost.TextColor3 = Color3.fromRGB(213, 190, 160)
		local costs = {}
		for resource, amount in pairs(recipe.Costs or {}) do table.insert(costs, tostring(resource) .. " " .. tostring(amount)) end
		table.sort(costs)
		cost.Text = table.concat(costs, "  •  ")
		cost.Parent = row
		local craft = makeButton(row, "CRAFT", UDim2.new(0, 8, 1, -22), UDim2.fromOffset(88, 19))
		craft.TextSize = 10
		craft.Activated:Connect(function()
			local success, message = invoke(craftRemote, recipe.Id)
			showStatus(message or (success and "Crafted" or "Craft failed"))
			task.defer(refresh)
		end)
		local place = makeButton(row, "PLACE", UDim2.new(1, -96, 1, -22), UDim2.fromOffset(88, 19))
		place.TextSize = 10
		place.BackgroundColor3 = count > 0 and Color3.fromRGB(74, 112, 84) or Color3.fromRGB(75, 67, 66)
		place.Activated:Connect(function()
			if count <= 0 then showStatus("Craft one first."); return end
			selectedDefense = recipe.Id
			currentMode = "Place"
			showStatus("Click a marked build zone to place " .. recipe.Name)
		end)
	end
	busy = false
end

local function findDefenseFromTarget(target)
	local current = target
	while current and current ~= workspace do
		if current:IsA("Model") and current.Parent and current.Parent.Name == "Defenses" then return current end
		current = current.Parent
	end
	return nil
end

mouse.Button1Down:Connect(function()
	if not panel.Visible or not currentMode or busy then return end
	if currentMode == "Place" then
		local position = mouse.Hit.Position
		busy = true
		local success, message = invoke(placeRemote, selectedDefense, position)
		showStatus(message or (success and "Defense placed" or "Placement failed"))
		currentMode, selectedDefense = nil, nil
		busy = false
		task.defer(refresh)
	elseif currentMode == "Load" or currentMode == "Repair" then
		local model = findDefenseFromTarget(mouse.Target)
		if not model then showStatus("Click a placed defense."); return end
		busy = true
		local remote = currentMode == "Load" and loadRemote or repairRemote
		local success, message = invoke(remote, model)
		showStatus(message or (success and "Defense updated" or "Could not update defense"))
		currentMode = nil
		busy = false
		task.defer(refresh)
	end
end)

loadButton.Activated:Connect(function()
	currentMode = "Load"
	showStatus("Click a placed turret to load 200 ammo boxes.")
end)
repairButton.Activated:Connect(function()
	currentMode = "Repair"
	showStatus("Click a damaged defense to repair it. Costs appear in the recipe config.")
end)
refreshButton.Activated:Connect(refresh)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.B and player:GetAttribute("InChocoMatch") == true then
		panel.Visible = not panel.Visible
		if panel.Visible then refresh() else currentMode, selectedDefense = nil, nil end
	end
	if input.KeyCode == Enum.KeyCode.Escape then
		panel.Visible = false
		currentMode, selectedDefense = nil, nil
	end
end)

player:GetAttributeChangedSignal("InChocoMatch"):Connect(function()
	if player:GetAttribute("InChocoMatch") ~= true then panel.Visible = false; currentMode = nil end
end)
