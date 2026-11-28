local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local ChocolateUI = require(script.Parent:WaitForChild("ChocoChaosChocolateUI"))

local player = Players.LocalPlayer

-- Match-only shop UI; the Lobby Place has no Town hierarchy.
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
local town = root and root:FindFirstChild("Town")
if not town then return end
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getCatalog = remotes:WaitForChild("GetShopCatalog")
local buyHealing = remotes:WaitForChild("PurchaseHealing")
local buyWeapon = remotes:WaitForChild("PurchaseWeapon")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosShopUI", false, 23
gui.Parent = player:WaitForChild("PlayerGui")

local open = Instance.new("TextButton")
open.Name, open.AnchorPoint = "OpenTownShops", Vector2.new(0.5, 1)
open.Position, open.Size = UDim2.new(0.5, 0, 0.72, 0), UDim2.fromOffset(190, 42)
open.BackgroundColor3, open.TextColor3 = Color3.fromRGB(76, 43, 35), Color3.fromRGB(255, 231, 192)
open.Text, open.TextSize, open.Font = "OPEN SHOP  [E]", 13, Enum.Font.GothamBold
open.Visible, open.Parent = false, gui
ChocolateUI.DecorateButton(open, Color3.fromRGB(76, 43, 35))

local panel = Instance.new("Frame")
panel.Name = "ShopPanel"
panel.AnchorPoint, panel.Position, panel.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(0.9, 0, 0.78, 0)
panel.BackgroundColor3, panel.Visible, panel.Parent = Color3.fromRGB(35, 25, 27), false, gui
local constraint = Instance.new("UISizeConstraint"); constraint.MaxSize = Vector2.new(620, 520); constraint.MinSize = Vector2.new(280, 300); constraint.Parent = panel
ChocolateUI.DecoratePanel(panel, 16)

local title = Instance.new("TextLabel")
title.Position, title.Size = UDim2.fromOffset(62, 10), UDim2.new(0.5, -80, 0, 30)
title.BackgroundTransparency, title.TextColor3 = 1, Color3.fromRGB(255, 231, 192)
title.Font, title.TextSize, title.TextXAlignment = Enum.Font.GothamBlack, 14, Enum.TextXAlignment.Left
title.TextTruncate = Enum.TextTruncate.AtEnd
title.Text = "TOWN SHOP"; title.Parent = panel
local titleIcon = ChocolateUI.CreateIcon(panel, "3D Chocolate Shop Icon", UDim2.fromOffset(46, 46), "mascot")
titleIcon.Position = UDim2.fromOffset(8, 4)
titleIcon.BackgroundTransparency = 1

local cash = Instance.new("TextLabel")
cash.AnchorPoint, cash.Position, cash.Size = Vector2.new(1, 0), UDim2.new(1, -45, 0, 12), UDim2.fromOffset(72, 26)
cash.BackgroundTransparency, cash.TextColor3 = 1, Color3.fromRGB(244, 194, 115)
cash.Font, cash.TextSize, cash.TextXAlignment = Enum.Font.GothamBlack, 13, Enum.TextXAlignment.Right
cash.Parent = panel
local cashIcon = ChocolateUI.CreateIcon(panel, "3D Match Cash Coin", UDim2.fromOffset(26, 26), "coin")
cashIcon.Position = UDim2.new(1, -158, 0, 10)
cashIcon.BackgroundTransparency = 1

local close = Instance.new("TextButton")
close.Position, close.Size = UDim2.new(1, -40, 0, 9), UDim2.fromOffset(28, 28)
close.BackgroundColor3, close.TextColor3, close.Text, close.Font = Color3.fromRGB(86, 49, 39), Color3.fromRGB(255, 231, 192), "×", Enum.Font.GothamBold
close.TextSize = 20; close.Parent = panel
ChocolateUI.DecorateButton(close, Color3.fromRGB(86, 49, 39))

local status = Instance.new("TextLabel")
status.Position, status.Size = UDim2.fromOffset(16, 44), UDim2.new(1, -32, 0, 25)
status.BackgroundTransparency, status.TextColor3 = 1, Color3.fromRGB(255, 211, 157)
status.Font, status.TextSize, status.TextXAlignment = Enum.Font.GothamMedium, 12, Enum.TextXAlignment.Left
status.TextWrapped = true
status.Text = "Match Cash comes from selling finished chocolate."; status.Parent = panel

local list = Instance.new("ScrollingFrame")
list.Position, list.Size = UDim2.fromOffset(14, 76), UDim2.new(1, -28, 1, -90)
list.BackgroundColor3, list.BorderSizePixel = Color3.fromRGB(48, 35, 37), 0
list.ScrollBarThickness, list.AutomaticCanvasSize, list.CanvasSize = 5, Enum.AutomaticSize.Y, UDim2.new()
list.Parent = panel
local listCorner = Instance.new("UICorner"); listCorner.CornerRadius = UDim.new(0, 10); listCorner.Parent = list
local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 7); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = list
local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 8); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8); pad.Parent = list

local activeShop
local catalog
local function positionOf(name)
	local object = town:FindFirstChild(name)
	if not object then return nil end
	if object:IsA("Model") then return object:GetPivot().Position end
	if object:IsA("BasePart") then return object.Position end
	return nil
end

local function detectShop()
	if player:GetAttribute("InChocoMatch") ~= true then return nil end
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return nil end
	local healing = positionOf("Healing Shop")
	local weapons = positionOf("Gun and Weapons Shop")
	local healingDistance = healing and (rootPart.Position - healing).Magnitude or math.huge
	local weaponDistance = weapons and (rootPart.Position - weapons).Magnitude or math.huge
	if math.min(healingDistance, weaponDistance) > 40 then return nil end
	return healingDistance <= weaponDistance and "Healing" or "Weapons"
end

local function clearRows()
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
	end
end

local function addSection(text)
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.new(1, -4, 0, 24), 1
	label.Text, label.TextColor3, label.Font, label.TextSize = text, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 14
	label.TextXAlignment, label.Parent = Enum.TextXAlignment.Left, list
end

local function renderItems()
	clearRows()
	if type(catalog) ~= "table" then return end
	local items = activeShop == "Healing" and catalog.HealingItems or catalog.Weapons
	addSection(activeShop == "Healing" and "HEALING & SURVIVAL" or "WEAPON ARMORY")
	if type(items) ~= "table" or #items == 0 then
		addSection("No items are currently configured.")
		return
	end
	local camera = workspace.CurrentCamera
	local compact = camera ~= nil and camera.ViewportSize.X < 520
	local iconSize = compact and 44 or 56
	local textLeft = compact and 56 or 70
	local buyWidth = compact and 76 or 84
	local textRightPadding = textLeft + buyWidth + 14
	for _, item in ipairs(items) do
		local selectedItemId = item.Id
		local row = Instance.new("Frame")
		row.Size, row.BackgroundColor3 = UDim2.new(1, -4, 0, 78), Color3.fromRGB(64, 46, 47)
		row.BorderSizePixel = 0
		row.Parent = list
		local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 11); corner.Parent = row
		local rowStroke = Instance.new("UIStroke"); rowStroke.Color = Color3.fromRGB(214, 163, 94); rowStroke.Transparency = 0.62; rowStroke.Parent = row
		local rowGradient = Instance.new("UIGradient")
		rowGradient.Color = ColorSequence.new(Color3.fromRGB(91, 53, 43), Color3.fromRGB(54, 34, 33))
		rowGradient.Rotation = 90
		rowGradient.Parent = row
		local icon = ChocolateUI.CreateIcon(row, "3D " .. tostring(item.Name) .. " Preview", UDim2.fromOffset(iconSize, iconSize), ChocolateUI.VariantForItem(item))
		icon.Position = compact and UDim2.fromOffset(5, 17) or UDim2.fromOffset(7, 10)
		icon.BackgroundTransparency = 0.18
		local name = Instance.new("TextLabel")
		name.Position, name.Size = UDim2.fromOffset(textLeft, 4), UDim2.new(1, -textRightPadding, 0, 22)
		name.BackgroundTransparency, name.TextColor3 = 1, Color3.fromRGB(255, 231, 192)
		name.Font, name.TextSize, name.TextXAlignment = Enum.Font.GothamBold, 13, Enum.TextXAlignment.Left
		name.TextTruncate, name.Text = Enum.TextTruncate.AtEnd, item.Name
		name.Parent = row
		local price = Instance.new("TextLabel")
		price.Position, price.Size = UDim2.fromOffset(textLeft, 55), UDim2.new(1, -textRightPadding, 0, 17)
		price.BackgroundTransparency, price.TextColor3 = 1, Color3.fromRGB(213, 176, 133)
		price.Font, price.TextSize, price.TextXAlignment = Enum.Font.GothamMedium, 11, Enum.TextXAlignment.Left
		price.Text = tostring(item.Price or "—") .. " Match Cash"; price.Parent = row
		local detail = Instance.new("TextLabel")
		detail.Position, detail.Size = UDim2.fromOffset(textLeft, 28), UDim2.new(1, -textRightPadding, 0, 22)
		detail.BackgroundTransparency, detail.TextColor3 = 1, Color3.fromRGB(199, 174, 148)
		detail.Font, detail.TextSize, detail.TextXAlignment = Enum.Font.Gotham, 10, Enum.TextXAlignment.Left
		detail.TextTruncate, detail.Text = Enum.TextTruncate.AtEnd, item.Description or "Match-only item"
		detail.Parent = row
		local buy = Instance.new("TextButton")
		buy.AnchorPoint, buy.Position, buy.Size = Vector2.new(1, 0.5), UDim2.new(1, -8, 0.5, 0), UDim2.fromOffset(buyWidth, compact and 32 or 34)
		buy.BackgroundColor3, buy.TextColor3 = Color3.fromRGB(185, 119, 67), Color3.fromRGB(34, 24, 25)
		buy.Font, buy.TextSize, buy.Text = Enum.Font.GothamBlack, 11, "BUY"; buy.Parent = row
		ChocolateUI.DecorateButton(buy, activeShop == "Healing" and Color3.fromRGB(65, 119, 91) or Color3.fromRGB(76, 105, 145))
		if item.Price == nil then
			buy.Active = false
			buy.Text = "SOON"
			buy.TextTransparency = 0.35
		end
		buy.Activated:Connect(function()
			if not buy.Active then return end
			buy.Active = false
			buy.Text = "..."
			local remote = activeShop == "Healing" and buyHealing or buyWeapon
			local ok, success, message = pcall(function() return remote:InvokeServer(selectedItemId) end)
			status.Text = ok and (message or (success and "Purchase complete!" or "Purchase failed")) or "Shop connection failed"
			status.TextColor3 = ok and success and Color3.fromRGB(130, 225, 177) or Color3.fromRGB(255, 145, 153)
			cash.Text = "¢ " .. tostring(player:GetAttribute("MatchCash") or 0)
			buy.Text = "BUY"
			buy.Active = item.Price ~= nil
		end)
	end
end

local function openShop()
	activeShop = detectShop()
	if not activeShop then return end
	local ok, result = pcall(function() return getCatalog:InvokeServer() end)
	if not ok or type(result) ~= "table" then status.Text = "Could not load shop catalog"; return end
	catalog = result
	title.Text = activeShop == "Healing" and "HEALING" or "ARMORY"
	cash.Text = "¢ " .. tostring(player:GetAttribute("MatchCash") or 0)
	status.Text = activeShop == "Healing" and "Bandages, first aid and boost potions." or "Choose a match weapon for your next night."
	renderItems()
	panel.Visible = true
	if UserInputService:GetLastInputType().Name:find("Gamepad") then
		task.defer(function()
			local firstBuy = list:FindFirstChildWhichIsA("TextButton", true)
			GuiService.SelectedObject = firstBuy or close
		end)
	end
end

open.Activated:Connect(openShop)
close.Activated:Connect(function() panel.Visible = false end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.E and open.Visible then
		if panel.Visible then panel.Visible = false else openShop() end
	elseif input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
		panel.Visible = false
		GuiService.SelectedObject = open.Visible and open or nil
	end
end)
UserInputService.LastInputTypeChanged:Connect(function(inputType)
	if inputType.Name:find("Gamepad") then
		task.defer(function()
			if panel.Visible then
				GuiService.SelectedObject = list:FindFirstChildWhichIsA("TextButton", true) or close
			elseif open.Visible then
				GuiService.SelectedObject = open
			end
		end)
	end
end)
local hadOpenButton = false
RunService.Heartbeat:Connect(function()
	local nearby = detectShop()
	open.Visible = nearby ~= nil and not panel.Visible
	if open.Visible and not hadOpenButton and UserInputService:GetLastInputType().Name:find("Gamepad") then
		GuiService.SelectedObject = open
	end
	hadOpenButton = open.Visible
	open.Text = nearby == "Healing" and "HEALING SHOP  [E]" or nearby == "Weapons" and "WEAPON ARMORY  [E]" or "OPEN SHOP  [E]"
	if panel.Visible and nearby ~= activeShop then panel.Visible = false end
end)
player:GetAttributeChangedSignal("MatchCash"):Connect(function()
	cash.Text = "¢ " .. tostring(player:GetAttribute("MatchCash") or 0)
end)
player:GetAttributeChangedSignal("InChocoMatch"):Connect(function()
	panel.Visible, open.Visible = false, false
end)
