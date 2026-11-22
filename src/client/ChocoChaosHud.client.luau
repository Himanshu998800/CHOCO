local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getLeaderboard = remotes:WaitForChild("GetLeaderboard")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosRuntimeHud", false, 20
gui.Parent = player:WaitForChild("PlayerGui")

local function rounded(parent, radius)
	local item = Instance.new("UICorner")
	item.CornerRadius = UDim.new(0, radius)
	item.Parent = parent
end
local function outlined(parent)
	local item = Instance.new("UIStroke")
	item.Color = Color3.fromRGB(231, 183, 105)
	item.Thickness = 1.4
	item.Parent = parent
end
local function text(parent, name, value, position, size, fontSize, color)
	local item = Instance.new("TextLabel")
	item.Name, item.Text = name, value
	item.Position, item.Size = position, size
	item.BackgroundTransparency = 1
	item.TextColor3, item.Font, item.TextSize = color or Color3.fromRGB(255, 231, 192), Enum.Font.GothamBold, fontSize
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.Parent = parent
	return item
end
local cocoa = Color3.fromRGB(53, 31, 29)
local lightCocoa = Color3.fromRGB(86, 49, 39)
local cream = Color3.fromRGB(255, 231, 192)
local gold = Color3.fromRGB(255, 205, 119)

local wallet = Instance.new("TextLabel")
wallet.Name, wallet.AnchorPoint = "Wallet", Vector2.new(1, 0)
wallet.Position, wallet.Size = UDim2.new(1, -18, 0, 18), UDim2.fromOffset(230, 42)
wallet.BackgroundColor3, wallet.TextColor3 = cocoa, cream
wallet.TextSize, wallet.Font, wallet.Text = 17, Enum.Font.GothamBold, "CHOCO COINS  •  LOADING"
wallet.Parent = gui
rounded(wallet, 10); outlined(wallet)

local matchWallet = Instance.new("TextLabel")
matchWallet.Name, matchWallet.AnchorPoint = "MatchCash", Vector2.new(1, 0)
matchWallet.Position, matchWallet.Size = UDim2.new(1, -18, 0, 64), UDim2.fromOffset(230, 38)
matchWallet.BackgroundColor3, matchWallet.TextColor3 = lightCocoa, cream
matchWallet.TextSize, matchWallet.Font, matchWallet.Text = 15, Enum.Font.GothamBold, "SHOP CASH  •  0"
matchWallet.Visible = false
matchWallet.Parent = gui
rounded(matchWallet, 10); outlined(matchWallet)

local matchInfo = Instance.new("TextLabel")
matchInfo.Name, matchInfo.AnchorPoint = "MatchInfo", Vector2.new(1, 0)
matchInfo.Position, matchInfo.Size = UDim2.new(1, -18, 0, 108), UDim2.fromOffset(230, 38)
matchInfo.BackgroundColor3, matchInfo.TextColor3 = cocoa, gold
matchInfo.TextSize, matchInfo.Font, matchInfo.Text = 15, Enum.Font.GothamBold, "LOBBY"
matchInfo.Parent = gui
rounded(matchInfo, 10)

local boardButton = Instance.new("TextButton")
boardButton.Name, boardButton.AnchorPoint = "LeaderboardButton", Vector2.new(1, 0)
boardButton.Position, boardButton.Size = UDim2.new(1, -18, 0, 152), UDim2.fromOffset(230, 40)
boardButton.BackgroundColor3, boardButton.TextColor3 = lightCocoa, cream
boardButton.Text, boardButton.TextSize, boardButton.Font = "GLOBAL LEADERBOARDS", 14, Enum.Font.GothamBold
boardButton.Parent = gui
rounded(boardButton, 10); outlined(boardButton)

local panel = Instance.new("Frame")
panel.Name, panel.AnchorPoint = "LeaderboardPanel", Vector2.new(0.5, 0.5)
panel.Position, panel.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(520, 390)
panel.BackgroundColor3, panel.Visible, panel.Parent = cocoa, false, gui
rounded(panel, 16); outlined(panel)
text(panel, "Title", "GLOBAL LEADERBOARDS", UDim2.fromOffset(18, 12), UDim2.new(1, -72, 0, 34), 22, gold)
local close = Instance.new("TextButton")
close.Position, close.Size = UDim2.new(1, -48, 0, 10), UDim2.fromOffset(36, 34)
close.BackgroundColor3, close.TextColor3, close.Text = lightCocoa, cream, "X"
close.Font, close.TextSize, close.Parent = Enum.Font.GothamBold, 18, panel
rounded(close, 8)
local tabs = Instance.new("Frame")
tabs.Position, tabs.Size, tabs.BackgroundTransparency = UDim2.fromOffset(14, 58), UDim2.new(1, -28, 0, 42), 1
tabs.Parent = panel
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection, tabLayout.Padding, tabLayout.Parent = Enum.FillDirection.Horizontal, UDim.new(0, 6), tabs
local rowsFrame = Instance.new("Frame")
rowsFrame.Position, rowsFrame.Size = UDim2.fromOffset(16, 112), UDim2.new(1, -32, 1, -128)
rowsFrame.BackgroundColor3, rowsFrame.Parent = lightCocoa, panel
rounded(rowsFrame, 10)
local currentKey = "DaysSurvived"

local definitions = {
	{Key = "DaysSurvived", Label = "DAYS SURVIVED"},
	{Key = "ZombiesKilled", Label = "ZOMBIES KILLED"},
	{Key = "ChocoCoinsEarned", Label = "COINS EARNED"},
}
local function showBoard(key)
	currentKey = key
	for _, child in ipairs(rowsFrame:GetChildren()) do child:Destroy() end
	local loading = text(rowsFrame, "Loading", "LOADING GLOBAL RANKINGS...", UDim2.fromOffset(14, 14), UDim2.new(1, -28, 0, 32), 16, cream)
	task.spawn(function()
		local ok, rows, message = pcall(function() return getLeaderboard:InvokeServer(key) end)
		if not rowsFrame.Parent or currentKey ~= key then return end
		loading:Destroy()
		if not ok or type(rows) ~= "table" then
			text(rowsFrame, "Error", message or "LEADERBOARD UNAVAILABLE", UDim2.fromOffset(14, 14), UDim2.new(1, -28, 0, 38), 15, cream)
			return
		end
		if #rows == 0 then
			text(rowsFrame, "Empty", "NO SCORES RECORDED YET", UDim2.fromOffset(14, 14), UDim2.new(1, -28, 0, 38), 15, cream)
			return
		end
		for index, row in ipairs(rows) do
			local line = Instance.new("Frame")
			line.Name, line.Position, line.Size = "Rank" .. index, UDim2.fromOffset(8, 7 + (index - 1) * 24), UDim2.new(1, -16, 0, 23)
			line.BackgroundColor3 = index % 2 == 0 and cocoa or lightCocoa
			line.Parent = rowsFrame
			rounded(line, 6)
			text(line, "Rank", "#" .. row.Rank, UDim2.fromOffset(8, 0), UDim2.fromOffset(48, 23), 14, gold)
			text(line, "Player", row.Name, UDim2.fromOffset(58, 0), UDim2.new(1, -150, 1, 0), 14, cream)
			local value = Instance.new("TextLabel")
			value.AnchorPoint, value.Position, value.Size = Vector2.new(1, 0), UDim2.new(1, -8, 0, 0), UDim2.fromOffset(90, 23)
			value.BackgroundTransparency, value.TextColor3, value.Font = 1, gold, Enum.Font.GothamBold
			value.TextSize, value.TextXAlignment, value.Text = 14, Enum.TextXAlignment.Right, tostring(row.Value)
			value.Parent = line
		end
	end)
end

for _, definition in ipairs(definitions) do
	local button = Instance.new("TextButton")
	button.Size, button.BackgroundColor3 = UDim2.new(1/3, -5, 1, 0), lightCocoa
	button.Text, button.TextColor3, button.Font, button.TextSize = definition.Label, cream, Enum.Font.GothamBold, 11
	button.Parent = tabs
	rounded(button, 7)
	button.Activated:Connect(function() showBoard(definition.Key) end)
end
boardButton.Activated:Connect(function()
	panel.Visible = not panel.Visible
	if panel.Visible then showBoard(currentKey) end
end)
close.Activated:Connect(function() panel.Visible = false end)

local function updateWallet()
	if player:GetAttribute("ProfileLoaded") then
		wallet.Text = string.format("CHOCO COINS  •  %d", tonumber(player:GetAttribute("ChocoCoins")) or 0)
	elseif player:GetAttribute("ProfileLoadFailed") then
		wallet.Text = "PROFILE UNAVAILABLE"
	end
end
for _, attribute in ipairs({"ProfileLoaded", "ProfileLoadFailed", "ChocoCoins"}) do player:GetAttributeChangedSignal(attribute):Connect(updateWallet) end
updateWallet()
local function updateMatchCash()
	local active = player:GetAttribute("InChocoMatch") == true
	matchWallet.Visible = active
	matchWallet.Text = string.format("SHOP CASH  •  %d", tonumber(player:GetAttribute("MatchCash")) or 0)
end
for _, attribute in ipairs({"InChocoMatch", "MatchCash"}) do player:GetAttributeChangedSignal(attribute):Connect(updateMatchCash) end
updateMatchCash()

local function updateMatch()
	local day = Lighting:GetAttribute("ChocoDay")
	local phase = Lighting:GetAttribute("ChocoPhase")
	if day and phase then
		local suffix = Lighting:GetAttribute("IsBloodMoon") and " • BLOOD MOON" or ""
		if Lighting:GetAttribute("IsBossNight") then suffix ..= " • BOSS" end
		matchInfo.Text = string.format("DAY %d  •  %s%s", day, string.upper(phase), suffix)
	else
		matchInfo.Text = "LOBBY"
	end
end
for _, attribute in ipairs({"ChocoDay", "ChocoPhase", "IsBloodMoon", "IsBossNight"}) do
	Lighting:GetAttributeChangedSignal(attribute):Connect(updateMatch)
end
updateMatch()