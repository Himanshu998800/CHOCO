local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getInventory = remotes:WaitForChild("GetInventory")
local selectSlot = remotes:WaitForChild("SelectInventorySlot")
local dropItem = remotes:WaitForChild("DropInventoryItem")
local changed = remotes:WaitForChild("InventoryChanged")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosCarryHUD", false, 19
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "SixSlotHandInventory"
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 1, -108)
panel.Size = UDim2.fromOffset(390, 72)
panel.BackgroundColor3 = Color3.fromRGB(37, 25, 29)
panel.BackgroundTransparency = 0.06
panel.Visible = false
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel
local stroke = Instance.new("UIStroke")
stroke.Color, stroke.Thickness = Color3.fromRGB(195, 145, 88), 1.4
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position, title.Size = UDim2.fromOffset(9, 2), UDim2.fromOffset(190, 14)
title.Font, title.TextSize = Enum.Font.GothamBold, 9
title.TextXAlignment, title.TextColor3 = Enum.TextXAlignment.Left, Color3.fromRGB(255, 225, 184)
title.Text = "CARRY / HAND SLOTS  •  6 SLOTS  •  STACK LIMIT 12"
title.Parent = panel

local slots = {}
local current = {Slots = {}, SelectedSlot = 1}
local busy = false

local function toast(message)
	local label = panel:FindFirstChild("Feedback")
	if not label then
		label = Instance.new("TextLabel")
		label.Name = "Feedback"
		label.BackgroundTransparency = 1
		label.Position, label.Size = UDim2.new(0, 8, 0, -18), UDim2.new(1, -16, 0, 16)
		label.Font, label.TextSize = Enum.Font.GothamMedium, 10
		label.TextColor3, label.TextXAlignment = Color3.fromRGB(255, 211, 157), Enum.TextXAlignment.Center
		label.Parent = panel
	end
	label.Text = tostring(message)
end

local function renderInventory(data)
	if type(data) ~= "table" or type(data.Slots) ~= "table" then return end
	current = data
	for i = 1, 6 do
		local slot = current.Slots[i]
		local button = slots[i]
		if button then
			button.Text = slot and (slot.Name .. "\n×" .. tostring(slot.Amount)) or ("EMPTY\n" .. tostring(i))
			button.BackgroundColor3 = (current.SelectedSlot == i) and Color3.fromRGB(137, 87, 54) or Color3.fromRGB(68, 44, 43)
		end
	end
end

local function requestInventory()
	local ok, result = pcall(function() return getInventory:InvokeServer() end)
	if ok and type(result) == "table" then
		renderInventory(result)
	end
end

local function choose(index)
	if busy or player:GetAttribute("InChocoMatch") ~= true then return end
	busy = true
	local ok, success, result = pcall(function() return selectSlot:InvokeServer(index) end)
	if ok and success and type(result) == "table" then
		renderInventory(result)
	else
		toast(ok and result or "Inventory connection failed")
	end
	busy = false
end

local function dropSelected()
	if busy or player:GetAttribute("InChocoMatch") ~= true then return end
	local index = current.SelectedSlot or 1
	local slot = current.Slots[index]
	if not slot then toast("Select a filled slot first"); return end
	busy = true
	local ok, success, message = pcall(function() return dropItem:InvokeServer(index, slot.Amount) end)
	toast(ok and (message or (success and "Dropped" or "Drop failed")) or "Drop connection failed")
	-- The server publishes InventoryChanged after a successful drop.
	busy = false
end

for i = 1, 6 do
	local button = Instance.new("TextButton")
	button.Name = "Slot" .. i
	button.Position = UDim2.fromOffset(8 + (i - 1) * 48, 20)
	button.Size = UDim2.fromOffset(44, 44)
	button.BackgroundColor3 = Color3.fromRGB(68, 44, 43)
	button.TextColor3 = Color3.fromRGB(255, 231, 192)
	button.Font, button.TextSize = Enum.Font.GothamBold, 9
	button.TextWrapped = true
	button.Text = "EMPTY\n" .. i
	button.Parent = panel
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 7)
	c.Parent = button
	button.Activated:Connect(function() choose(i) end)
	slots[i] = button
end

local drop = Instance.new("TextButton")
drop.Name = "DropSelected"
drop.Position, drop.Size = UDim2.fromOffset(302, 20), UDim2.fromOffset(80, 44)
drop.BackgroundColor3, drop.TextColor3 = Color3.fromRGB(174, 103, 65), Color3.fromRGB(255, 240, 215)
drop.Font, drop.TextSize, drop.Text = Enum.Font.GothamBold, 11, "DROP"
drop.Parent = panel
local dropCorner = Instance.new("UICorner")
dropCorner.CornerRadius = UDim.new(0, 8)
dropCorner.Parent = drop
drop.Activated:Connect(dropSelected)

changed.OnClientEvent:Connect(renderInventory)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() then return end
	for i = 1, 6 do
		if input.KeyCode == Enum.KeyCode[i == 1 and "One" or i == 2 and "Two" or i == 3 and "Three" or i == 4 and "Four" or i == 5 and "Five" or "Six"] then
			choose(i)
			return
		end
	end
	if input.KeyCode == Enum.KeyCode.Q then dropSelected() end
end)

local function updateVisible()
	local active = player:GetAttribute("InChocoMatch") == true
	panel.Visible = active
	if active then requestInventory() end
end
player:GetAttributeChangedSignal("InChocoMatch"):Connect(updateVisible)
updateVisible()
