local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getCatalog = remotes:WaitForChild("GetShopCatalog")
local buyHealing = remotes:WaitForChild("PurchaseHealing")
local buyWeapon = remotes:WaitForChild("PurchaseWeapon")

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosShopUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 22
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.new(0.9, 0, 0.78, 0)
local panelConstraint = Instance.new("UISizeConstraint")
panelConstraint.MinSize = Vector2.new(300, 320)
panelConstraint.MaxSize = Vector2.new(510, 440)
panelConstraint.Parent = panel
panel.BackgroundColor3 = Color3.fromRGB(38, 26, 30)
panel.Visible = false
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel
local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(205, 158, 99)
outline.Thickness = 2
outline.Parent = panel

local heading = Instance.new("TextLabel")
heading.BackgroundTransparency = 1
heading.Position = UDim2.fromOffset(16, 12)
heading.Size = UDim2.new(1, -32, 0, 28)
heading.Font = Enum.Font.GothamBold
heading.TextSize = 19
heading.TextXAlignment = Enum.TextXAlignment.Left
heading.TextColor3 = Color3.fromRGB(255, 224, 184)
heading.Text = "TOWN SHOP"
heading.Parent = panel

local subheading = Instance.new("TextLabel")
subheading.BackgroundTransparency = 1
subheading.Position = UDim2.fromOffset(16, 42)
subheading.Size = UDim2.new(1, -32, 0, 22)
subheading.Font = Enum.Font.Gotham
subheading.TextSize = 12
subheading.TextXAlignment = Enum.TextXAlignment.Left
subheading.TextColor3 = Color3.fromRGB(220, 192, 157)
subheading.Parent = panel

local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.fromOffset(14, 74)
scroll.Size = UDim2.new(1, -28, 1, -128)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local message = Instance.new("TextLabel")
message.BackgroundTransparency = 1
message.AnchorPoint = Vector2.new(0, 1)
message.Position = UDim2.new(0, 16, 1, -8)
message.Size = UDim2.new(1, -32, 0, 40)
message.Font = Enum.Font.GothamMedium
message.TextSize = 12
message.TextXAlignment = Enum.TextXAlignment.Left
message.TextColor3 = Color3.fromRGB(255, 224, 184)
message.TextWrapped = true
message.Parent = panel

local function button(parent, text, position, size)
	local item = Instance.new("TextButton")
	item.Position, item.Size = position, size
	item.BackgroundColor3 = Color3.fromRGB(105, 68, 51)
	item.TextColor3 = Color3.fromRGB(255, 235, 207)
	item.Font = Enum.Font.GothamBold
	item.TextSize = 12
	item.Text = text
	item.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = item
	return item
end

local close = button(panel, "×", UDim2.new(1, -48, 0, 10), UDim2.fromOffset(34, 30))
close.TextSize = 22
close.Activated:Connect(function() panel.Visible = false end)

local currentShop, busy = nil, false
local function render(shopType)
	if busy then return end
	busy = true
	currentShop = shopType
	local ok, catalog = pcall(function() return getCatalog:InvokeServer() end)
	if not ok or type(catalog) ~= "table" then
		message.Text = "Shop data could not load."
		busy = false
		return
	end
	heading.Text = shopType == "Healing" and "HEALING & BOOST SHOP" or "GUNS & WEAPONS"
	subheading.Text = "Paid with Match Cash earned from chocolate sales."
	for _, child in ipairs(scroll:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
	local entries = shopType == "Healing" and catalog.HealingItems or catalog.Weapons
	for index, entry in ipairs(entries or {}) do
		local row = Instance.new("Frame")
		row.LayoutOrder = index
		row.Size = UDim2.new(1, -8, 0, 58)
		row.BackgroundColor3 = Color3.fromRGB(58, 40, 41)
		row.Parent = scroll
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0, 8)
		rc.Parent = row
		local name = Instance.new("TextLabel")
		name.BackgroundTransparency = 1
		name.Position = UDim2.fromOffset(10, 5)
		name.Size = UDim2.new(1, -125, 0, 23)
		name.Font = Enum.Font.GothamBold
		name.TextSize = 13
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.TextColor3 = Color3.fromRGB(255, 224, 184)
		name.Text = entry.Name
		name.Parent = row
		local price = Instance.new("TextLabel")
		price.BackgroundTransparency = 1
		price.Position = UDim2.fromOffset(10, 29)
		price.Size = UDim2.new(1, -125, 0, 18)
		price.Font = Enum.Font.Gotham
		price.TextSize = 11
		price.TextXAlignment = Enum.TextXAlignment.Left
		price.TextColor3 = Color3.fromRGB(222, 194, 159)
		price.Text = tostring(entry.Price or "UNAVAILABLE") .. " MATCH CASH"
		price.Parent = row
		local buy = button(row, "BUY", UDim2.new(1, -94, 0.5, -17), UDim2.fromOffset(82, 34))
		buy.Activated:Connect(function()
			if busy then return end
			busy = true
			local remote = shopType == "Healing" and buyHealing or buyWeapon
			local okBuy, success, result = pcall(function() return remote:InvokeServer(entry.Id) end)
			if not okBuy then message.Text = "Purchase request failed."
			elseif success then message.Text = tostring(result or "Purchase complete.")
			else message.Text = tostring(result or "Purchase unavailable.") end
			busy = false
		end)
	end
	message.Text = shopType == "Healing" and "Bandages, kits and potions." or "Original candy-fantasy weapons."
	panel.Visible = true
	busy = false
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() then return end
	if player:GetAttribute("InChocoMatch") ~= true then return end
	if input.KeyCode == Enum.KeyCode.H then
		if panel.Visible and currentShop == "Healing" then panel.Visible = false else render("Healing") end
	elseif input.KeyCode == Enum.KeyCode.G then
		if panel.Visible and currentShop == "Weapons" then panel.Visible = false else render("Weapons") end
	elseif input.KeyCode == Enum.KeyCode.Escape then
		panel.Visible = false
	end
end)

player:GetAttributeChangedSignal("InChocoMatch"):Connect(function()
	if player:GetAttribute("InChocoMatch") ~= true then panel.Visible = false end
end)
