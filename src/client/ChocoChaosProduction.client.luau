local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (root and root:FindFirstChild("Town")) then return end
local shared = ReplicatedStorage:WaitForChild("ChocoChaosShared")
local recipeConfig = require(shared.Config.ChocolateRecipeConfig)
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getState = remotes:WaitForChild("GetProductionState")
local processDrop = remotes:WaitForChild("ProcessCreatureDrop")
local mixChocolate = remotes:WaitForChild("MixChocolate")
local restock = remotes:WaitForChild("RestockChocolate")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosProduction", false, 24
gui.Parent = player:WaitForChild("PlayerGui")
local open = Instance.new("TextButton")
open.Name, open.AnchorPoint = "OpenProduction", Vector2.new(0, 1)
open.Position, open.Size = UDim2.new(0, 18, 1, -20), UDim2.fromOffset(170, 42)
open.BackgroundColor3, open.TextColor3 = Color3.fromRGB(76, 43, 35), Color3.fromRGB(255, 231, 192)
open.Text, open.TextSize, open.Font = "CHOCOLATE PRODUCTION", 13, Enum.Font.GothamBold
open.Parent = gui
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 10); corner.Parent = open
local outline = Instance.new("UIStroke"); outline.Color = Color3.fromRGB(231, 183, 105); outline.Parent = open

local panel = Instance.new("Frame")
panel.Name, panel.AnchorPoint = "ProductionPanel", Vector2.new(0, 1)
panel.Position, panel.Size = UDim2.new(0, 18, 1, -72), UDim2.fromOffset(430, 390)
panel.BackgroundColor3, panel.Visible, panel.Parent = Color3.fromRGB(53, 31, 29), false, gui
local panelCorner = Instance.new("UICorner"); panelCorner.CornerRadius = UDim.new(0, 14); panelCorner.Parent = panel
local panelStroke = Instance.new("UIStroke"); panelStroke.Color = Color3.fromRGB(231, 183, 105); panelStroke.Thickness = 1.5; panelStroke.Parent = panel

local title = Instance.new("TextLabel")
title.Position, title.Size = UDim2.fromOffset(14, 8), UDim2.new(1, -70, 0, 32)
title.BackgroundTransparency, title.TextColor3, title.Font, title.TextSize = 1, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 20
title.Text, title.Parent = "CHOCOLATE PRODUCTION", panel
local close = Instance.new("TextButton")
close.Position, close.Size = UDim2.new(1, -44, 0, 8), UDim2.fromOffset(32, 30)
close.BackgroundColor3, close.TextColor3, close.Text, close.Font = Color3.fromRGB(86, 49, 39), Color3.fromRGB(255, 231, 192), "X", Enum.Font.GothamBold
close.Parent = panel
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 7); cc.Parent = close

local status = Instance.new("TextLabel")
status.Position, status.Size = UDim2.fromOffset(14, 44), UDim2.new(1, -28, 0, 28)
status.BackgroundTransparency, status.TextColor3, status.Font, status.TextSize = 1, Color3.fromRGB(255, 231, 192), Enum.Font.Gotham, 13
status.TextXAlignment, status.Text = Enum.TextXAlignment.Left, "Process creature drops, mix recipes, then restock the tables."
status.Parent = panel

local scroll = Instance.new("ScrollingFrame")
scroll.Position, scroll.Size = UDim2.fromOffset(12, 78), UDim2.new(1, -24, 1, -90)
scroll.BackgroundColor3, scroll.BorderSizePixel = Color3.fromRGB(86, 49, 39), 0
scroll.ScrollBarThickness, scroll.AutomaticCanvasSize, scroll.CanvasSize = 6, Enum.AutomaticSize.Y, UDim2.new()
scroll.Parent = panel
local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 8); sc.Parent = scroll
local list = Instance.new("UIListLayout")
list.Padding, list.SortOrder, list.Parent = UDim.new(0, 6), Enum.SortOrder.LayoutOrder, scroll
local padding = Instance.new("UIPadding")
padding.PaddingTop, padding.PaddingBottom, padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8)
padding.Parent = scroll

local function clearRows()
	for _, child in ipairs(scroll:GetChildren()) do
		if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
	end
end
local function section(name)
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.new(1, -4, 0, 24), 1
	label.Text, label.TextColor3, label.Font, label.TextSize = name, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 14
	label.TextXAlignment, label.Parent = Enum.TextXAlignment.Left, scroll
end
local function row(name, detail, actionText, callback)
	local frame = Instance.new("Frame")
	frame.Size, frame.BackgroundColor3 = UDim2.new(1, -4, 0, 42), Color3.fromRGB(53, 31, 29)
	frame.Parent = scroll
	local label = Instance.new("TextLabel")
	label.Position, label.Size = UDim2.fromOffset(8, 2), UDim2.new(1, -110, 1, -4)
	label.BackgroundTransparency, label.TextColor3, label.Font, label.TextSize = 1, Color3.fromRGB(255, 231, 192), Enum.Font.Gotham, 12
	label.TextXAlignment, label.TextWrapped = Enum.TextXAlignment.Left, true
	label.Text = name .. "  •  " .. detail
	label.Parent = frame
	local button = Instance.new("TextButton")
	button.AnchorPoint, button.Position, button.Size = Vector2.new(1, 0.5), UDim2.new(1, -6, 0.5, 0), UDim2.fromOffset(92, 30)
	button.BackgroundColor3, button.TextColor3 = Color3.fromRGB(115, 67, 45), Color3.fromRGB(255, 231, 192)
	button.Text, button.TextSize, button.Font = actionText, 11, Enum.Font.GothamBold
	button.Parent = frame
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = button
	button.Activated:Connect(callback)
end

local function refresh()
	clearRows()
	local ok, state, message = pcall(function() return getState:InvokeServer() end)
	if not ok or type(state) ~= "table" then
		status.Text = message or "Production data unavailable. Join a match first."
		return
	end
	status.Text = "TEAM MATERIALS: " .. (function()
		local parts = {}
		for key, value in pairs(state.TeamResources) do table.insert(parts, key .. " " .. value) end
		table.sort(parts)
		return #parts > 0 and table.concat(parts, "  •  ") or "none"
	end)()

	section("CREATURE DROPS — PROCESS AT THE SCRAPPER")
	local anyDrops = false
	for creatureId, count in pairs(state.CreatureDrops) do
		if count > 0 then
			anyDrops = true
			row(creatureId, "x" .. count, "PROCESS", function()
				local success, result, text = pcall(function() return processDrop:InvokeServer(creatureId) end)
				status.Text = success and (text or (result and "Processed" or "Could not process")) or "Processing request failed"
				refresh()
			end)
		end
	end
	if not anyDrops then section("No creature drops available yet") end

	section("UNLOCKED RECIPES — MANUAL MIXER")
	local anyRecipes = false
	for recipeId, unlocked in pairs(state.UnlockedRecipes) do
		if unlocked then
			anyRecipes = true
			local recipe = recipeConfig.Recipes[recipeId]
			local output = recipe and recipe.OutputItemId or recipeId
			row(recipeId .. " → " .. output, "Unlocked", "MIX", function()
				local success, result, text = pcall(function() return mixChocolate:InvokeServer(recipeId) end)
				status.Text = success and (text or (result and "Mixed" or "Could not mix")) or "Mix request failed"
				refresh()
			end)
		end
	end
	if not anyRecipes then section("Process a creature to unlock its recipe") end

	section("YOUR FINISHED CHOCOLATE")
	local anyInventory = false
	for itemId, count in pairs(state.PlayerChocolate) do
		if count > 0 then
			anyInventory = true
			row(itemId, "x" .. count, "RESTOCK", function()
				local success, result, text = pcall(function() return restock:InvokeServer(itemId, 1) end)
				status.Text = success and (text or (result and "Restocked" or "Could not restock")) or "Restock request failed"
				refresh()
			end)
		end
	end
	if not anyInventory then section("No finished chocolate in your inventory") end

	section("CHOCOLATE STOCK TABLES")
	local anyStock = false
	for itemId, count in pairs(state.ChocolateStock) do
		if count > 0 then anyStock = true; section(itemId .. "  •  " .. count .. " stocked") end
	end
	if not anyStock then section("Tables are empty") end
end

open.Activated:Connect(function()
	panel.Visible = not panel.Visible
	if panel.Visible then refresh() end
end)
close.Activated:Connect(function() panel.Visible = false end)
player:GetAttributeChangedSignal("InChocoMatch"):Connect(function()
	if not player:GetAttribute("InChocoMatch") then panel.Visible = false end
end)