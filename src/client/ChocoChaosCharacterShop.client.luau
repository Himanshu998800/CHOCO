local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (root and root:FindFirstChild("Lobby")) then return end
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getCatalog = remotes:WaitForChild("GetCharacterCatalog")
local buy = remotes:WaitForChild("PurchaseCharacter")
local selectCharacter = remotes:WaitForChild("SelectCharacter")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosCharacterShop", false, 26
gui.Parent = player:WaitForChild("PlayerGui")
local open = Instance.new("TextButton")
open.AnchorPoint, open.Position, open.Size = Vector2.new(0, 1), UDim2.new(0, 494, 1, -20), UDim2.fromOffset(150, 42)
open.BackgroundColor3, open.TextColor3 = Color3.fromRGB(76, 43, 35), Color3.fromRGB(255, 231, 192)
open.Text, open.TextSize, open.Font = "CHARACTER SHOP", 13, Enum.Font.GothamBold
open.Parent = gui
local oc = Instance.new("UICorner"); oc.CornerRadius = UDim.new(0, 10); oc.Parent = open
local os = Instance.new("UIStroke"); os.Color = Color3.fromRGB(231, 183, 105); os.Parent = open
local panel = Instance.new("Frame")
panel.AnchorPoint, panel.Position, panel.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(420, 300)
panel.BackgroundColor3, panel.Visible, panel.Parent = Color3.fromRGB(53, 31, 29), false, gui
local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 14); pc.Parent = panel
local ps = Instance.new("UIStroke"); ps.Color = Color3.fromRGB(231, 183, 105); ps.Thickness = 2; ps.Parent = panel
local title = Instance.new("TextLabel")
title.Position, title.Size = UDim2.fromOffset(14, 8), UDim2.new(1, -60, 0, 30)
title.BackgroundTransparency, title.TextColor3, title.Font, title.TextSize = 1, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 19
title.Text, title.Parent = "CHARACTER SHOP", panel
local close = Instance.new("TextButton")
close.Position, close.Size = UDim2.new(1, -42, 0, 8), UDim2.fromOffset(30, 28)
close.BackgroundColor3, close.TextColor3, close.Text, close.Font = Color3.fromRGB(86, 49, 39), Color3.fromRGB(255, 231, 192), "X", Enum.Font.GothamBold
close.Parent = panel
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 7); cc.Parent = close
local status = Instance.new("TextLabel")
status.Position, status.Size = UDim2.fromOffset(14, 42), UDim2.new(1, -28, 0, 24)
status.BackgroundTransparency, status.TextColor3, status.Font, status.TextSize = 1, Color3.fromRGB(255, 231, 192), Enum.Font.Gotham, 13
status.TextXAlignment, status.Text = Enum.TextXAlignment.Left, "Purchased characters are saved to your profile."
status.Parent = panel
local scroll = Instance.new("ScrollingFrame")
scroll.Position, scroll.Size = UDim2.fromOffset(12, 72), UDim2.new(1, -24, 1, -84)
scroll.BackgroundColor3, scroll.BorderSizePixel = Color3.fromRGB(86, 49, 39), 0
scroll.ScrollBarThickness, scroll.AutomaticCanvasSize, scroll.CanvasSize = 6, Enum.AutomaticSize.Y, UDim2.new()
scroll.Parent = panel
local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 8); sc.Parent = scroll
local list = Instance.new("UIListLayout"); list.Padding = UDim.new(0, 6); list.Parent = scroll
local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 8); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8); pad.Parent = scroll
local function clear()
	for _, child in ipairs(scroll:GetChildren()) do if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end end
end
local function refresh()
	clear()
	local ok, catalog = pcall(function() return getCatalog:InvokeServer() end)
	if not ok or type(catalog) ~= "table" then status.Text = "Character catalog unavailable"; return end
	if #catalog == 0 then
		local empty = Instance.new("TextLabel"); empty.Size = UDim2.new(1, -4, 0, 40); empty.BackgroundTransparency = 1; empty.Text = "No characters configured"; empty.TextColor3 = Color3.fromRGB(255, 231, 192); empty.Parent = scroll
	end
	for _, item in ipairs(catalog) do
		local frame = Instance.new("Frame")
		frame.Size, frame.BackgroundColor3 = UDim2.new(1, -4, 0, 48), Color3.fromRGB(53, 31, 29)
		frame.Parent = scroll
		local label = Instance.new("TextLabel")
		label.Position, label.Size = UDim2.fromOffset(8, 0), UDim2.new(1, -120, 1, 0)
		label.BackgroundTransparency, label.TextColor3, label.Font, label.TextSize = 1, Color3.fromRGB(255, 231, 192), Enum.Font.Gotham, 13
		label.TextXAlignment, label.Text = Enum.TextXAlignment.Left, item.Name .. "  •  " .. (item.Owned and "OWNED" or (item.Price and (tostring(item.Price) .. " CHOCO COINS") or "PRICE NOT SET"))
		label.Parent = frame
		local button = Instance.new("TextButton")
		button.Position, button.Size = UDim2.new(1, -106, 0.5, -15), UDim2.fromOffset(98, 30)
		button.BackgroundColor3, button.TextColor3 = Color3.fromRGB(116, 68, 44), Color3.fromRGB(255, 231, 192)
		button.Font, button.TextSize = Enum.Font.GothamBold, 11
		button.Text = item.Owned and "SELECT" or (item.Available and item.Price and "BUY" or "UNAVAILABLE")
		button.Active = item.Owned or (item.Available and item.Price ~= nil)
		button.TextTransparency = button.Active and 0 or 0.5
		button.Parent = frame
		local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = button
		button.Activated:Connect(function()
			local success, accepted, message
			if item.Owned then
				success, accepted, message = pcall(function() return selectCharacter:InvokeServer(item.Id) end)
			else
				success, accepted, message = pcall(function() return buy:InvokeServer(item.Id) end)
			end
			status.Text = success and (message or (accepted and "Done" or "Action failed")) or "Request failed"
			task.defer(refresh)
		end)
	end
end
open.Activated:Connect(function() panel.Visible = not panel.Visible; if panel.Visible then refresh() end end)
close.Activated:Connect(function() panel.Visible = false end)