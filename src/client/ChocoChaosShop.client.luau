local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (root and root:FindFirstChild("Town")) then return end
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getCatalog = remotes:WaitForChild("GetShopCatalog")
local buyHealing = remotes:WaitForChild("PurchaseHealing")
local buyWeapon = remotes:WaitForChild("PurchaseWeapon")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosShopUI", false, 23
gui.Parent = player:WaitForChild("PlayerGui")
local open = Instance.new("TextButton")
open.Name, open.AnchorPoint = "OpenTownShops", Vector2.new(0, 1)
open.Position, open.Size = UDim2.new(0, 198, 1, -20), UDim2.fromOffset(140, 42)
open.BackgroundColor3, open.TextColor3 = Color3.fromRGB(76, 43, 35), Color3.fromRGB(255, 231, 192)
open.Text, open.TextSize, open.Font = "TOWN SHOPS", 13, Enum.Font.GothamBold
open.Parent = gui
local oc = Instance.new("UICorner"); oc.CornerRadius = UDim.new(0, 10); oc.Parent = open
local os = Instance.new("UIStroke"); os.Color = Color3.fromRGB(231, 183, 105); os.Parent = open

local panel = Instance.new("Frame")
panel.AnchorPoint, panel.Position, panel.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(440, 340)
panel.BackgroundColor3, panel.Visible, panel.Parent = Color3.fromRGB(53, 31, 29), false, gui
local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 14); pc.Parent = panel
local ps = Instance.new("UIStroke"); ps.Color = Color3.fromRGB(231, 183, 105); ps.Thickness = 2; ps.Parent = panel
local title = Instance.new("TextLabel")
title.Position, title.Size = UDim2.fromOffset(14, 8), UDim2.new(1, -60, 0, 30)
title.BackgroundTransparency, title.TextColor3, title.Font, title.TextSize = 1, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 19
title.Text, title.Parent = "TOWN SHOPS", panel
local close = Instance.new("TextButton")
close.Position, close.Size = UDim2.new(1, -42, 0, 8), UDim2.fromOffset(30, 28)
close.BackgroundColor3, close.TextColor3, close.Text, close.Font = Color3.fromRGB(86, 49, 39), Color3.fromRGB(255, 231, 192), "X", Enum.Font.GothamBold
close.Parent = panel
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 7); cc.Parent = close
local status = Instance.new("TextLabel")
status.Position, status.Size = UDim2.fromOffset(14, 42), UDim2.new(1, -28, 0, 26)
status.BackgroundTransparency, status.TextColor3, status.Font, status.TextSize = 1, Color3.fromRGB(255, 231, 192), Enum.Font.Gotham, 13
status.TextXAlignment, status.Text = Enum.TextXAlignment.Left, "Visit the correct shop to purchase."
status.Parent = panel
local scroll = Instance.new("ScrollingFrame")
scroll.Position, scroll.Size = UDim2.fromOffset(12, 74), UDim2.new(1, -24, 1, -86)
scroll.BackgroundColor3, scroll.BorderSizePixel = Color3.fromRGB(86, 49, 39), 0
scroll.ScrollBarThickness, scroll.AutomaticCanvasSize, scroll.CanvasSize = 6, Enum.AutomaticSize.Y, UDim2.new()
scroll.Parent = panel
local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 8); sc.Parent = scroll
local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 6); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = scroll
local padding = Instance.new("UIPadding"); padding.PaddingTop = UDim.new(0, 8); padding.PaddingLeft = UDim.new(0, 8); padding.PaddingRight = UDim.new(0, 8); padding.Parent = scroll

local function section(name)
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.new(1, -4, 0, 24), 1
	label.Text, label.TextColor3, label.Font, label.TextSize = name, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 14
	label.TextXAlignment, label.Parent = Enum.TextXAlignment.Left, scroll
end
local function itemRow(item, action, callback)
	local frame = Instance.new("Frame")
	frame.Size, frame.BackgroundColor3 = UDim2.new(1, -4, 0, 42), Color3.fromRGB(53, 31, 29)
	frame.Parent = scroll
	local label = Instance.new("TextLabel")
	label.Position, label.Size = UDim2.fromOffset(8, 0), UDim2.new(1, -120, 1, 0)
	label.BackgroundTransparency, label.TextColor3, label.Font, label.TextSize = 1, Color3.fromRGB(255, 231, 192), Enum.Font.Gotham, 13
	label.TextXAlignment, label.Text = Enum.TextXAlignment.Left, item.Name .. "  •  " .. tostring(item.Price or "PRICE NOT SET") .. " Choco Coins"
	label.Parent = frame
	local button = Instance.new("TextButton")
	button.AnchorPoint, button.Position, button.Size = Vector2.new(1, 0.5), UDim2.new(1, -6, 0.5, 0), UDim2.fromOffset(100, 30)
	button.BackgroundColor3, button.TextColor3, button.Text = Color3.fromRGB(116, 68, 44), Color3.fromRGB(255, 231, 192), action
	button.Font, button.TextSize, button.Parent = Enum.Font.GothamBold, 11, frame
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = button
	button.Activated:Connect(callback)
end
local function clear()
	for _, child in ipairs(scroll:GetChildren()) do if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end end
end
local function refresh()
	clear()
	local ok, catalog = pcall(function() return getCatalog:InvokeServer() end)
	if not ok or type(catalog) ~= "table" then status.Text = "Shop catalog unavailable"; return end
	section("HEALING SHOP")
	if #catalog.HealingItems == 0 then section("No approved healing items configured") end
	for _, item in ipairs(catalog.HealingItems) do
		itemRow(item, "BUY", function()
			local success, bought, message = pcall(function() return buyHealing:InvokeServer(item.Id) end)
			status.Text = success and (message or (bought and "Purchase complete" or "Purchase failed")) or "Purchase request failed"
		end)
	end
	section("GUN AND WEAPONS SHOP")
	if #catalog.Weapons == 0 then section("No approved weapons configured") end
	for _, item in ipairs(catalog.Weapons) do
		itemRow(item, "BUY", function()
			local success, bought, message = pcall(function() return buyWeapon:InvokeServer(item.Id) end)
			status.Text = success and (message or (bought and "Purchase complete" or "Purchase failed")) or "Purchase request failed"
		end)
	end
end
open.Activated:Connect(function() panel.Visible = not panel.Visible; if panel.Visible then refresh() end end)
close.Activated:Connect(function() panel.Visible = false end)
player:GetAttributeChangedSignal("InChocoMatch"):Connect(function() if not player:GetAttribute("InChocoMatch") then panel.Visible = false end end)