local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (root and root:FindFirstChild("Town")) then return end

local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getState = remotes:WaitForChild("GetProductionState")
local processDrop = remotes:WaitForChild("ProcessCreatureDrop")
local mixChocolate = remotes:WaitForChild("MixChocolate")
local restock = remotes:WaitForChild("RestockChocolate")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosProduction", false, 28
gui.Parent = player:WaitForChild("PlayerGui")

local cocoa = Color3.fromRGB(53, 31, 29)
local lighter = Color3.fromRGB(86, 49, 39)
local cream = Color3.fromRGB(255, 231, 192)
local gold = Color3.fromRGB(231, 183, 105)

local open = Instance.new("TextButton")
open.Name, open.AnchorPoint = "ProductionButton", Vector2.new(0, 1)
open.Position, open.Size = UDim2.new(0, 18, 1, -20), UDim2.fromOffset(168, 42)
open.BackgroundColor3, open.TextColor3 = lighter, cream
open.Text, open.Font, open.TextSize = "CHOCOLATE FACTORY", Enum.Font.GothamBold, 13
open.Parent = gui
local openCorner = Instance.new("UICorner"); openCorner.CornerRadius = UDim.new(0, 10); openCorner.Parent = open
local openStroke = Instance.new("UIStroke"); openStroke.Color = gold; openStroke.Parent = open

local panel = Instance.new("Frame")
panel.Name, panel.AnchorPoint = "ProductionPanel", Vector2.new(0.5, 0.5)
panel.Position, panel.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(620, 500)
panel.BackgroundColor3, panel.Visible, panel.Parent = cocoa, false, gui
local panelCorner = Instance.new("UICorner"); panelCorner.CornerRadius = UDim.new(0, 14); panelCorner.Parent = panel
local panelStroke = Instance.new("UIStroke"); panelStroke.Color, panelStroke.Thickness = gold, 2; panelStroke.Parent = panel

-- Keep the fixed-size factory panel inside narrow phone/tablet viewports.
local panelScale = Instance.new("UIScale")
panelScale.Parent = panel
local viewportConnection
local cameraConnection
local function bindViewport()
	if viewportConnection then viewportConnection:Disconnect(); viewportConnection = nil end
	local camera = workspace.CurrentCamera
	if not camera then return end
	local function updateScale()
		if not panel.Parent then return end
		local viewport = camera.ViewportSize
		panelScale.Scale = math.clamp(math.min(viewport.X / 660, viewport.Y / 540), 0.45, 1)
	end
	updateScale()
	viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end
bindViewport()
cameraConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewport)

local title = Instance.new("TextLabel")
title.Position, title.Size = UDim2.fromOffset(16, 8), UDim2.new(1, -72, 0, 30)
title.BackgroundTransparency, title.TextColor3 = 1, gold
title.Font, title.TextSize, title.TextXAlignment = Enum.Font.GothamBold, 20, Enum.TextXAlignment.Left
title.Text, title.Parent = "CHOCOLATE FACTORY", panel
local close = Instance.new("TextButton")
close.Position, close.Size = UDim2.new(1, -44, 0, 8), UDim2.fromOffset(30, 28)
close.BackgroundColor3, close.TextColor3, close.Text = lighter, cream, "X"
close.Font, close.Parent = Enum.Font.GothamBold, panel
local closeCorner = Instance.new("UICorner"); closeCorner.CornerRadius = UDim.new(0, 7); closeCorner.Parent = close

local status = Instance.new("TextLabel")
status.Position, status.Size = UDim2.fromOffset(16, 42), UDim2.new(1, -32, 0, 34)
status.BackgroundTransparency, status.TextColor3 = 1, cream
status.Font, status.TextSize, status.TextWrapped = Enum.Font.Gotham, 13, true
status.TextXAlignment, status.Text = Enum.TextXAlignment.Left, "Process creature drops, mix any material combination, and restock the tables. No recipe unlocks."
status.Parent = panel

local scroll = Instance.new("ScrollingFrame")
scroll.Position, scroll.Size = UDim2.fromOffset(12, 82), UDim2.new(1, -24, 1, -94)
scroll.BackgroundColor3, scroll.BorderSizePixel = lighter, 0
scroll.ScrollBarThickness, scroll.AutomaticCanvasSize = 7, Enum.AutomaticSize.Y
scroll.CanvasSize, scroll.Parent = UDim2.new(), panel
local scrollCorner = Instance.new("UICorner"); scrollCorner.CornerRadius = UDim.new(0, 9); scrollCorner.Parent = scroll
local layout = Instance.new("UIListLayout")
layout.Padding, layout.SortOrder, layout.Parent = UDim.new(0, 6), Enum.SortOrder.LayoutOrder, scroll
local padding = Instance.new("UIPadding")
padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
padding.PaddingLeft, padding.PaddingRight, padding.Parent = UDim.new(0, 8), UDim.new(0, 8), scroll

local selectedIngredients = {}
local refreshing = false
local refresh
local function clearRows()
	for _, child in ipairs(scroll:GetChildren()) do
		if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
	end
end
local function section(text)
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.new(1, -4, 0, 28), 1
	label.Text, label.TextColor3 = text, gold
	label.Font, label.TextSize, label.TextXAlignment = Enum.Font.GothamBold, 14, Enum.TextXAlignment.Left
	label.Parent = scroll
end
local function makeRow(text, buttonText, callback, disabled)
	local frame = Instance.new("Frame")
	frame.Size, frame.BackgroundColor3 = UDim2.new(1, -4, 0, 44), cocoa
	frame.Parent = scroll
	local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 7); corner.Parent = frame
	local label = Instance.new("TextLabel")
	label.Position, label.Size = UDim2.fromOffset(9, 0), UDim2.new(1, -118, 1, 0)
	label.BackgroundTransparency, label.TextColor3 = 1, cream
	label.Text, label.Font, label.TextSize = text, Enum.Font.Gotham, 12
	label.TextXAlignment, label.TextTruncate = Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
	label.Parent = frame
	if buttonText then
		local button = Instance.new("TextButton")
		button.Position, button.Size = UDim2.new(1, -104, 0.5, -14), UDim2.fromOffset(96, 28)
		button.BackgroundColor3, button.TextColor3 = gold, cocoa
		button.Text, button.Font, button.TextSize = buttonText, Enum.Font.GothamBold, 11
		button.Active, button.AutoButtonColor = not disabled, not disabled
		button.TextTransparency = disabled and 0.5 or 0
		button.Parent = frame
		local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = button
		if not disabled and callback then button.Activated:Connect(callback) end
	end
	return frame
end
local function materialRow(material)
	local frame = Instance.new("Frame")
	frame.Size, frame.BackgroundColor3 = UDim2.new(1, -4, 0, 44), cocoa
	frame.Parent = scroll
	local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 7); corner.Parent = frame
	local selected = selectedIngredients[material.Id] or 0
	local label = Instance.new("TextLabel")
	label.Position, label.Size = UDim2.fromOffset(9, 0), UDim2.new(1, -154, 1, 0)
	label.BackgroundTransparency, label.TextColor3 = 1, cream
	label.Font, label.TextSize, label.TextXAlignment = Enum.Font.Gotham, 12, Enum.TextXAlignment.Left
	label.Text = string.format("%s  •  Available: %d  •  Selected: %d", material.Id, material.Count, selected)
	label.Parent = frame
	local minus = Instance.new("TextButton")
	minus.Position, minus.Size = UDim2.new(1, -140, 0.5, -14), UDim2.fromOffset(38, 28)
	minus.BackgroundColor3, minus.TextColor3, minus.Text = lighter, cream, "−"
	minus.Font, minus.TextSize, minus.Parent = Enum.Font.GothamBold, 18, frame
	local plus = Instance.new("TextButton")
	plus.Position, plus.Size = UDim2.new(1, -94, 0.5, -14), UDim2.fromOffset(38, 28)
	plus.BackgroundColor3, plus.TextColor3, plus.Text = gold, cocoa, "+"
	plus.Font, plus.TextSize, plus.Parent = Enum.Font.GothamBold, 18, frame
	local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 6); mc.Parent = minus
	local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 6); pc.Parent = plus
	minus.Active, minus.AutoButtonColor = selected > 0, selected > 0
	plus.Active, plus.AutoButtonColor = selected < material.Count, selected < material.Count
	minus.Activated:Connect(function()
		local nextValue = math.max(0, (selectedIngredients[material.Id] or 0) - 1)
		if nextValue == 0 then selectedIngredients[material.Id] = nil else selectedIngredients[material.Id] = nextValue end
		task.defer(function() refresh() end)
	end)
	plus.Activated:Connect(function()
		local nextValue = math.min(material.Count, (selectedIngredients[material.Id] or 0) + 1)
		if nextValue > 0 then selectedIngredients[material.Id] = nextValue end
		task.defer(function() refresh() end)
	end)
end

refresh = function()
	if refreshing then return end
	refreshing = true
	local ok, state = pcall(function() return getState:InvokeServer() end)
	clearRows()
	if not ok or type(state) ~= "table" then
		status.Text = "Production state unavailable"
		refreshing = false
		return
	end
	if state.ProductionAvailable ~= true then
		status.Text = "Chocolate production is paused until its balance settings are approved."
		makeRow("PRODUCTION PAUSED  •  Waiting for owner approval of recipes, material yields and sale prices.", nil)
		refreshing = false
		return
	end
	for _, material in ipairs(state.MixableMaterials or {}) do
		selectedIngredients[material.Id] = math.min(selectedIngredients[material.Id] or 0, material.Count)
		if selectedIngredients[material.Id] <= 0 then selectedIngredients[material.Id] = nil end
	end
	status.Text = "Any combination of processed creature materials works. Each mix creates " .. tostring(state.MixOutputCount or 1) .. " selected chocolate. No recipe discovery."
	section("CREATURE DROPS  •  USE THE SCRAPPER")
	local dropCount = 0
	for creatureId, count in pairs(state.CreatureDrops or {}) do
		if count > 0 then
			dropCount += 1
			makeRow(creatureId .. "  •  " .. count .. " available", "PROCESS", function()
				local callOk, success, message = pcall(function() return processDrop:InvokeServer(creatureId) end)
				status.Text = callOk and (message or (success and "Materials processed" or "Process failed")) or "Request failed"
				refresh()
			end)
		end
	end
	if dropCount == 0 then makeRow("No creature drops available", nil) end

	section("PROCESSED CREATURE MATERIALS  •  SELECT ANY COMBINATION")
	for _, material in ipairs(state.MixableMaterials or {}) do materialRow(material) end
	if #(state.MixableMaterials or {}) == 0 then makeRow("No creature material types configured yet", nil) end

	section("CHOCOLATE CATALOG  •  CHOOSE WHAT TO MIX")
	local chocolates = state.AvailableChocolates or {}
	for _, itemId in ipairs(chocolates) do
		local price = state.SaleMatchCash and state.SaleMatchCash[itemId]
		local priceText = price and (tostring(price) .. " MATCH CASH") or "SALE PRICE NOT SET"
		makeRow(itemId .. "  •  " .. priceText, "MIX", function()
			if next(selectedIngredients) == nil then status.Text = "Select at least one creature material first"; return end
			local ingredientCopy = table.clone(selectedIngredients)
			local callOk, success, message = pcall(function() return mixChocolate:InvokeServer(itemId, ingredientCopy) end)
			status.Text = callOk and (message or (success and "Chocolate mixed" or "Mix failed")) or "Mix request failed"
			if callOk and success then selectedIngredients = {} end
			refresh()
		end, next(selectedIngredients) == nil)
	end
	if #chocolates == 0 then makeRow("Chocolate catalog is not present in ServerStorage", nil) end

	section("YOUR FINISHED CHOCOLATE  •  RESTOCK TABLES")
	local inventoryCount = 0
	for itemId, count in pairs(state.PlayerChocolate or {}) do
		if count > 0 then
			inventoryCount += 1
			makeRow(itemId .. "  •  Inventory: " .. count, "RESTOCK 1", function()
				local callOk, success, message = pcall(function() return restock:InvokeServer(itemId, 1) end)
				status.Text = callOk and (message or (success and "Stock replenished" or "Restock failed")) or "Request failed"
				refresh()
			end)
		end
	end
	if inventoryCount == 0 then makeRow("No finished chocolate in your inventory", nil) end

	section("NPC STOCK TABLES")
	local stockCount = 0
	for itemId, count in pairs(state.ChocolateStock or {}) do
		if count > 0 then
			stockCount += 1
			local price = state.SaleMatchCash and state.SaleMatchCash[itemId]
			makeRow(itemId .. "  •  Stock: " .. count .. "  •  " .. (price and (tostring(price) .. " MATCH CASH") or "PRICE NOT SET"), nil)
		end
	end
	if stockCount == 0 then makeRow("No chocolate stocked for customers", nil) end
	refreshing = false
end

open.Activated:Connect(function()
	panel.Visible = not panel.Visible
	if panel.Visible then refresh() end
end)
close.Activated:Connect(function() panel.Visible = false end)
gui.Destroying:Connect(function()
	if viewportConnection then viewportConnection:Disconnect() end
	if cameraConnection then cameraConnection:Disconnect() end
end)