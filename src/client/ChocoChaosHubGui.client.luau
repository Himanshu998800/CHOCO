-- CHOCO CHAOS unified lobby interface.
-- Mouse, touch, and gamepad supported. All purchases and rewards are server validated.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local worldRoot = workspace:FindFirstChild("ChocoChaos_Phase1")
if not (worldRoot and worldRoot:FindFirstChild("Lobby")) then return end
local shared = ReplicatedStorage:WaitForChild("ChocoChaosShared")
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")

local ChocolateCatalog = require(shared.Config.ChocolateCatalogConfig)
local DailySpinConfig = require(shared.Config.DailySpinConfig)
local ConsumableConfig = require(shared.Config.ConsumableConfig)

local old = playerGui:FindFirstChild("ChocoChaosHubGui")
if old then old:Destroy() end

local COLORS = {
	Cocoa = Color3.fromRGB(48, 28, 27),
	Cocoa2 = Color3.fromRGB(68, 39, 34),
	Cocoa3 = Color3.fromRGB(91, 53, 42),
	Cream = Color3.fromRGB(255, 239, 210),
	Gold = Color3.fromRGB(239, 185, 91),
	Caramel = Color3.fromRGB(190, 111, 59),
	Pink = Color3.fromRGB(219, 111, 137),
	Mint = Color3.fromRGB(113, 197, 164),
	Muted = Color3.fromRGB(204, 177, 151),
	Panel = Color3.fromRGB(58, 35, 32),
	Panel2 = Color3.fromRGB(77, 47, 41),
}

local function corner(parent, radius)
	local item = Instance.new("UICorner")
	item.CornerRadius = UDim.new(0, radius)
	item.Parent = parent
	return item
end

local function stroke(parent, color, thickness, transparency)
	local item = Instance.new("UIStroke")
	item.Color = color
	item.Thickness = thickness or 1
	item.Transparency = transparency or 0
	item.Parent = parent
	return item
end

local function text(parent, value, size, color, font, alignment)
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Text = value
	item.TextColor3 = color or COLORS.Cream
	item.Font = font or Enum.Font.Gotham
	item.TextSize = size or 14
	item.TextXAlignment = alignment or Enum.TextXAlignment.Left
	item.TextYAlignment = Enum.TextYAlignment.Center
	item.TextWrapped = true
	item.Parent = parent
	return item
end

local function button(parent, value, height, color)
	local item = Instance.new("TextButton")
	item.AutoButtonColor = false
	item.Active = true
	item.Selectable = true
	item.Text = value
	item.TextColor3 = COLORS.Cream
	item.Font = Enum.Font.GothamBold
	item.TextSize = 14
	item.BackgroundColor3 = color or COLORS.Cocoa3
	item.BorderSizePixel = 0
	item.Size = UDim2.new(1, 0, 0, height or 42)
	item.Parent = parent
	corner(item, 10)
	stroke(item, COLORS.Gold, 1.15, 0.2)
	item.MouseEnter:Connect(function()
		TweenService:Create(item, TweenInfo.new(0.12), {BackgroundColor3 = item.BackgroundColor3:Lerp(COLORS.Gold, 0.16)}):Play()
	end)
	item.MouseLeave:Connect(function()
		TweenService:Create(item, TweenInfo.new(0.12), {BackgroundColor3 = color or COLORS.Cocoa3}):Play()
	end)
	return item
end

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosHubGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local scale = Instance.new("UIScale")
scale.Parent = gui

local top = Instance.new("Frame")
top.Name = "ChocolateTopBar"
top.AnchorPoint = Vector2.new(0.5, 0)
top.Position = UDim2.new(0.5, 0, 0, 14)
top.Size = UDim2.new(1, -32, 0, 56)
top.BackgroundColor3 = COLORS.Cocoa
top.BorderSizePixel = 0
top.Parent = gui
corner(top, 16)
stroke(top, COLORS.Gold, 1.5, 0.12)

local brand = text(top, "CHOCO CHAOS", 19, COLORS.Gold, Enum.Font.GothamBlack)
brand.Position = UDim2.fromOffset(18, 0)
brand.Size = UDim2.new(0.4, -18, 1, 0)

local tagline = text(top, "THE CHOCOLATE TOWN", 9, COLORS.Muted, Enum.Font.GothamBold)
tagline.Position = UDim2.fromOffset(20, 34)
tagline.Size = UDim2.new(0.4, -20, 0, 14)

local coinPill = Instance.new("Frame")
coinPill.Name = "ChocoCoinBalance"
coinPill.AnchorPoint = Vector2.new(1, 0.5)
coinPill.Position = UDim2.new(1, -14, 0.5, 0)
coinPill.Size = UDim2.fromOffset(178, 38)
coinPill.BackgroundColor3 = COLORS.Cocoa3
coinPill.BorderSizePixel = 0
coinPill.Parent = top
corner(coinPill, 12)
stroke(coinPill, COLORS.Gold, 1, 0.35)
local coinText = text(coinPill, "●  0 CHOCO COINS", 13, COLORS.Gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
coinText.Size = UDim2.fromScale(1, 1)

local tabs = Instance.new("ScrollingFrame")
tabs.Name = "LobbyNavigation"
tabs.Position = UDim2.new(0, 16, 0, 84)
tabs.Size = UDim2.new(1, -32, 0, 50)
tabs.BackgroundTransparency = 1
tabs.BorderSizePixel = 0
tabs.CanvasSize = UDim2.new()
tabs.AutomaticCanvasSize = Enum.AutomaticSize.X
tabs.ScrollingDirection = Enum.ScrollingDirection.X
tabs.ScrollBarThickness = 3
tabs.ScrollBarImageColor3 = COLORS.Gold
tabs.Parent = gui

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabs

local panel = Instance.new("Frame")
panel.Name = "LobbyPanel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.58)
panel.Size = UDim2.new(0.88, 0, 0.68, 0)
panel.BackgroundColor3 = COLORS.Panel
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
corner(panel, 18)
stroke(panel, COLORS.Gold, 2, 0.08)
local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(290, 270)
sizeConstraint.MaxSize = Vector2.new(760, 590)
sizeConstraint.Parent = panel

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 58)
header.BackgroundColor3 = COLORS.Cocoa2
header.BorderSizePixel = 0
header.Parent = panel
corner(header, 18)

local panelTitle = text(header, "LOBBY", 20, COLORS.Gold, Enum.Font.GothamBlack)
panelTitle.Position = UDim2.fromOffset(18, 0)
panelTitle.Size = UDim2.new(1, -76, 1, 0)

local close = button(header, "✕", 34, COLORS.Pink)
close.Size = UDim2.fromOffset(38, 34)
close.Position = UDim2.new(1, -48, 0, 12)

local body = Instance.new("ScrollingFrame")
body.Name = "Body"
body.Position = UDim2.fromOffset(16, 72)
body.Size = UDim2.new(1, -32, 1, -88)
body.BackgroundTransparency = 1
body.BorderSizePixel = 0
body.ScrollBarThickness = 6
body.ScrollBarImageColor3 = COLORS.Gold
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.CanvasSize = UDim2.new()
body.Parent = panel

local bodyLayout = Instance.new("UIListLayout")
bodyLayout.Padding = UDim.new(0, 9)
bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
bodyLayout.Parent = body

local bodyPadding = Instance.new("UIPadding")
bodyPadding.PaddingBottom = UDim.new(0, 10)
bodyPadding.PaddingRight = UDim.new(0, 6)
bodyPadding.Parent = body

local currentPage = nil
local lastFocus = nil
local buttonsByName = {}
local soundEnabled = true
local originalVolume = SoundService.Volume
local spinning = false

local function addHeading(value)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -4, 0, 30)
	frame.BackgroundTransparency = 1
	frame.Parent = body
	local label = text(frame, value, 13, COLORS.Gold, Enum.Font.GothamBlack)
	label.Size = UDim2.fromScale(1, 1)
	return frame
end

local function addParagraph(value, height)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -4, 0, height or 58)
	frame.BackgroundColor3 = COLORS.Panel2
	frame.BorderSizePixel = 0
	frame.Parent = body
	corner(frame, 10)
	local label = text(frame, value, 13, COLORS.Cream)
	label.Position = UDim2.fromOffset(12, 7)
	label.Size = UDim2.new(1, -24, 1, -14)
	label.TextYAlignment = Enum.TextYAlignment.Top
	return frame
end

local function addRow(titleText, detailText, actionText, action)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -4, 0, 66)
	frame.BackgroundColor3 = COLORS.Panel2
	frame.BorderSizePixel = 0
	frame.Parent = body
	corner(frame, 10)

	local title = text(frame, titleText, 13, COLORS.Cream, Enum.Font.GothamBold)
	title.Position = UDim2.fromOffset(12, 5)
	title.Size = UDim2.new(1, -142, 0, 25)
	title.TextTruncate = Enum.TextTruncate.AtEnd

	local detail = text(frame, detailText or "", 10, COLORS.Muted)
	detail.Position = UDim2.fromOffset(12, 32)
	detail.Size = UDim2.new(1, -142, 0, 25)
	detail.TextTruncate = Enum.TextTruncate.AtEnd

	if actionText then
		local actionButton = button(frame, actionText, 38, COLORS.Caramel)
		actionButton.AnchorPoint = Vector2.new(1, 0.5)
		actionButton.Position = UDim2.new(1, -9, 0.5, 0)
		actionButton.Size = UDim2.fromOffset(118, 38)
		if action then actionButton.Activated:Connect(action) end
		return actionButton
	end
	return frame
end

local function clearBody()
	for _, child in ipairs(body:GetChildren()) do
		if child ~= bodyLayout and child ~= bodyPadding then child:Destroy() end
	end
end

local function showPage(name, titleValue)
	currentPage = name
	lastFocus = nil
	clearBody()
	panelTitle.Text = titleValue or string.upper(name)
	panel.Visible = true
	GuiService.SelectedObject = close
end

local function closePage()
	panel.Visible = false
	currentPage = nil
	GuiService.SelectedObject = nil
	if UserInputService:GetLastInputType().Name:find("Gamepad") and tabs.Visible then
		task.defer(function() GuiService.SelectedObject = tabs:FindFirstChild("HomeTab") end)
	end
end
close.Activated:Connect(closePage)

local function updateCoinBalance()
	coinText.Text = "●  " .. tostring(math.max(0, tonumber(player:GetAttribute("ChocoCoins")) or 0)) .. " CHOCO COINS"
end
updateCoinBalance()
player:GetAttributeChangedSignal("ChocoCoins"):Connect(updateCoinBalance)

local function addProfileStat(labelText, valueText)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -4, 0, 48)
	frame.BackgroundColor3 = COLORS.Panel2
	frame.BorderSizePixel = 0
	frame.Parent = body
	corner(frame, 9)
	local left = text(frame, labelText, 12, COLORS.Muted, Enum.Font.GothamBold)
	left.Position = UDim2.fromOffset(12, 0)
	left.Size = UDim2.new(0.6, -12, 1, 0)
	local right = text(frame, valueText, 15, COLORS.Gold, Enum.Font.GothamBlack, Enum.TextXAlignment.Right)
	right.Position = UDim2.new(0.6, 0, 0, 0)
	right.Size = UDim2.new(0.4, -12, 1, 0)
	return frame
end

local openPage

local function openHome()
	showPage("Home", "WELCOME TO THE CHOCOLATE TOWN")
	addHeading("YOUR LOBBY")
	addParagraph("Explore the chocolate bakery, visit the Character Shop, check your records, and claim one free daily chocolate-wheel reward. Join a team using the four physical game pads in the plaza.", 78)
	addHeading("HOW TO PLAY")
	addParagraph("Walk onto a Solo, Duo, Trio, or Squad pad to join its queue. Use the Leave Queue prompt to step out. The party host chooses the difficulty on the queue panel.", 70)
	addRow("CHOCOLATE BAKERY", "Browse the 100 chocolate designs.", "OPEN COLLECTION", function() openPage("Collection") end)
	addRow("DAILY CHOCOLATE WHEEL", "One free spin every 24 hours.", "OPEN WHEEL", function() openPage("DailySpin") end)
	addRow("PLAYER RECORD", "Your saved coins and lifetime records.", "VIEW RECORD", function() openPage("Records") end)
	addRow("GLOBAL LEADERBOARDS", "Top players across all servers.", "VIEW RANKINGS", function() openPage("Leaderboard") end)
	addRow("SETTINGS", "Master audio and interface preferences.", "SETTINGS", function() openPage("Settings") end)
end

openPage = function(name)
	if name == "Home" then return openHome() end
	if name == "Records" then
		showPage(name, "PLAYER RECORD")
		addParagraph("Loading your profile and lifetime records…", 48)
		local ok, profile, message = pcall(function()
			return remotes:WaitForChild("GetLobbyProfile"):InvokeServer()
		end)
		clearBody()
		if not ok or type(profile) ~= "table" then
			addParagraph(message or "Your profile could not be loaded. Try again shortly.", 58)
			return
		end
		addHeading((profile.DisplayName or profile.Username or "PLAYER") .. "  •  @" .. tostring(profile.Username or "player"))
		addProfileStat("CHOCO COINS", tostring(profile.ChocoCoins or 0))
		addProfileStat("BEST DAYS SURVIVED", tostring(profile.BestDaysSurvived or 0))
		addProfileStat("LIFETIME ZOMBIES DEFEATED", profile.LifetimeZombiesKilled >= 0 and tostring(profile.LifetimeZombiesKilled) or "Not available yet")
		addProfileStat("LIFETIME CHOCO COINS EARNED", profile.LifetimeChocoCoinsEarned >= 0 and tostring(profile.LifetimeChocoCoinsEarned) or "Not available yet")
		addProfileStat("SELECTED CHARACTER", tostring(profile.SelectedCharacter or "Default Avatar"))
		addParagraph("Your permanent profile currently saves Choco Coins and purchased characters. Match-only resources are not kept after a match.", 56)
		return
	end
	if name == "Leaderboard" then
		showPage(name, "GLOBAL LEADERBOARDS")
		local definitions = {
			{Key = "DaysSurvived", Label = "DAYS SURVIVED"},
			{Key = "ZombiesKilled", Label = "ZOMBIES DEFEATED"},
			{Key = "ChocoCoinsEarned", Label = "COINS EARNED"},
		}
		local results = Instance.new("Frame")
		results.Name = "LeaderboardResults"
		results.Size = UDim2.new(1, -4, 0, 300)
		results.BackgroundColor3 = COLORS.Panel2
		results.BorderSizePixel = 0
		results.Parent = body
		results.LayoutOrder = 2
		corner(results, 10)
		local selectedKey = "DaysSurvived"
		local function renderBoard(key)
			selectedKey = key
			for _, child in ipairs(results:GetChildren()) do child:Destroy() end
			local loading = text(results, "Loading global rankings…", 13, COLORS.Muted)
			loading.Position = UDim2.fromOffset(12, 8)
			loading.Size = UDim2.new(1, -24, 0, 28)
			task.spawn(function()
				local ok, entries, message = pcall(function()
					return remotes:WaitForChild("GetLeaderboard"):InvokeServer(key)
				end)
				if not results.Parent or selectedKey ~= key then return end
				for _, child in ipairs(results:GetChildren()) do child:Destroy() end
				if not ok or type(entries) ~= "table" then
					local errorLabel = text(results, message or "Leaderboard is temporarily unavailable.", 13, COLORS.Cream)
					errorLabel.Position = UDim2.fromOffset(12, 12)
					errorLabel.Size = UDim2.new(1, -24, 0, 44)
					return
				end
				if #entries == 0 then
					local empty = text(results, "No global scores have been recorded yet.", 13, COLORS.Muted)
					empty.Position = UDim2.fromOffset(12, 12)
					empty.Size = UDim2.new(1, -24, 0, 44)
					return
				end
				local scroll = Instance.new("ScrollingFrame")
				scroll.Name = "RankRows"
				scroll.Position = UDim2.fromOffset(8, 8)
				scroll.Size = UDim2.new(1, -16, 1, -16)
				scroll.BackgroundTransparency = 1
				scroll.BorderSizePixel = 0
				scroll.ScrollBarThickness = 4
				scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
				scroll.CanvasSize = UDim2.new()
				scroll.Parent = results
				local layout = Instance.new("UIListLayout")
				layout.Padding = UDim.new(0, 5)
				layout.Parent = scroll
				for _, entry in ipairs(entries) do
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, -4, 0, 30)
					row.BackgroundColor3 = COLORS.Cocoa
					row.BorderSizePixel = 0
					row.Parent = scroll
					corner(row, 7)
					local rank = text(row, "#" .. tostring(entry.Rank), 12, COLORS.Gold, Enum.Font.GothamBlack)
					rank.Position = UDim2.fromOffset(8, 0)
					rank.Size = UDim2.fromOffset(40, 30)
					local playerName = text(row, tostring(entry.Name), 12, COLORS.Cream, Enum.Font.GothamMedium)
					playerName.Position = UDim2.fromOffset(50, 0)
					playerName.Size = UDim2.new(1, -145, 1, 0)
					playerName.TextTruncate = Enum.TextTruncate.AtEnd
					local score = text(row, tostring(entry.Value), 12, COLORS.Gold, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
					score.Position = UDim2.new(1, -88, 0, 0)
					score.Size = UDim2.fromOffset(78, 30)
				end
			end)
		end
		local categories = Instance.new("Frame")
		categories.Name = "LeaderboardCategories"
		categories.Size = UDim2.new(1, -4, 0, 40)
		categories.BackgroundTransparency = 1
		categories.Parent = body
		categories.LayoutOrder = 1
		local categoryLayout = Instance.new("UIListLayout")
		categoryLayout.FillDirection = Enum.FillDirection.Horizontal
		categoryLayout.Padding = UDim.new(0, 6)
		categoryLayout.Parent = categories
		for index, definition in ipairs(definitions) do
			local categoryButton = button(categories, definition.Label, 38)
			categoryButton.Size = UDim2.new(1 / #definitions, -4, 1, 0)
			categoryButton.TextSize = 10
			categoryButton.LayoutOrder = index
			categoryButton.Activated:Connect(function() renderBoard(definition.Key) end)
		end
		renderBoard("DaysSurvived")
		return
	end
	if name == "Characters" then
		showPage(name, "CHARACTER SHOP")
		addParagraph("Unlock and select your chocolate-town character. A purchase is only enabled once a price and a matching character rig have been configured.", 66)
		local ok, catalog = pcall(function()
			return remotes:WaitForChild("GetCharacterCatalog"):InvokeServer()
		end)
		if not ok or type(catalog) ~= "table" then
			addParagraph("Character Shop is temporarily unavailable.", 48)
			return
		end
		for _, item in ipairs(catalog) do
			local detail = item.Owned and "OWNED • Select this character" or (item.Price and (tostring(item.Price) .. " Choco Coins") or "Price not configured yet")
			local action = item.Owned and "SELECT" or (item.Available and item.Price and "BUY" or "LOCKED")
			local rowButton = addRow(item.Name or item.Id, detail, action, function()
				local endpoint = item.Owned and "SelectCharacter" or "PurchaseCharacter"
				local success, accepted, message = pcall(function()
					return remotes:WaitForChild(endpoint):InvokeServer(item.Id)
				end)
				local resultMessage = success and (message or (accepted and "Done" or "That action is unavailable.")) or "Shop connection failed."
				openPage("Characters")
				addParagraph(resultMessage, 46)
				updateCoinBalance()
			end)
			if action == "LOCKED" then
				rowButton.Active = false
				rowButton.TextTransparency = 0.4
			end
		end
		return
	end
	if name == "DailySpin" then
		showPage(name, "CHOCOLATE PRIZE WHEEL")
		addParagraph("One free spin every 24 hours. Every slice gives a temporary lobby cosmetic glow. No coins are spent and there are no paid spins.", 72)

		local wheelCard = Instance.new("Frame")
		wheelCard.Size = UDim2.new(1, -4, 0, 244)
		wheelCard.BackgroundColor3 = COLORS.Cocoa2
		wheelCard.BorderSizePixel = 0
		wheelCard.Parent = body
		corner(wheelCard, 14)
		stroke(wheelCard, COLORS.Gold, 1.2, 0.2)

		local pointer = text(wheelCard, "▼", 23, COLORS.Cream, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
		pointer.Position = UDim2.new(0.5, -14, 0, 4)
		pointer.Size = UDim2.fromOffset(28, 28)

		local wheel = Instance.new("Frame")
		wheel.Name = "ChocolateWheel"
		wheel.AnchorPoint = Vector2.new(0.5, 0.5)
		wheel.Position = UDim2.new(0.5, 0, 0.53, 0)
		wheel.Size = UDim2.fromOffset(184, 184)
		wheel.BackgroundColor3 = COLORS.Cocoa
		wheel.BorderSizePixel = 0
		wheel.Parent = wheelCard
		corner(wheel, 92)
		stroke(wheel, COLORS.Gold, 4)

		for index, reward in ipairs(DailySpinConfig.Rewards) do
			local angle = math.rad((index - 1) * (360 / #DailySpinConfig.Rewards) - 90)
			local marker = Instance.new("Frame")
			marker.Name = reward.Id
			marker.AnchorPoint = Vector2.new(0.5, 0.5)
			marker.Position = UDim2.new(0.5 + math.cos(angle) * 0.34, 0, 0.5 + math.sin(angle) * 0.34, 0)
			marker.Size = UDim2.fromOffset(42, 42)
			marker.BackgroundColor3 = reward.Color
			marker.BorderSizePixel = 0
			marker.Parent = wheel
			corner(marker, 21)
			stroke(marker, COLORS.Cream, 1.1, 0.15)
		end
		local hub = Instance.new("Frame")
		hub.AnchorPoint = Vector2.new(0.5, 0.5)
		hub.Position = UDim2.fromScale(0.5, 0.5)
		hub.Size = UDim2.fromOffset(54, 54)
		hub.BackgroundColor3 = COLORS.Gold
		hub.BorderSizePixel = 0
		hub.Parent = wheel
		corner(hub, 27)
		stroke(hub, COLORS.Cream, 2)

		local rewardNames = {}
		for _, reward in ipairs(DailySpinConfig.Rewards) do table.insert(rewardNames, reward.Name) end
		local rewardSummary = text(wheelCard, table.concat(rewardNames, "  •  "), 9, COLORS.Muted, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		rewardSummary.AnchorPoint = Vector2.new(0.5, 1)
		rewardSummary.Position = UDim2.new(0.5, 0, 1, -5)
		rewardSummary.Size = UDim2.new(1, -16, 0, 24)

		local status = addParagraph("Checking your free spin…", 42)
		local statusLabel = status:FindFirstChildWhichIsA("TextLabel")
		local spinButton = button(body, "SPIN — FREE", 46, COLORS.Caramel)
		spinButton.Activated:Connect(function()
			if spinning then return end
			spinning = true
			spinButton.Active = false
			spinButton.Text = "SPINNING…"
			if statusLabel then statusLabel.Text = "The chocolate wheel is spinning…" end

			local ok, accepted, message, rewardId, rewardIndex = pcall(function()
				return remotes:WaitForChild("SpinDailyReward"):InvokeServer()
			end)
			if ok and accepted then
				local degrees = 360 * 5 + ((#DailySpinConfig.Rewards - ((rewardIndex or 1) - 1)) % #DailySpinConfig.Rewards) * (360 / #DailySpinConfig.Rewards)
				local tween = TweenService:Create(wheel, TweenInfo.new(4.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					Rotation = wheel.Rotation + degrees,
				})
				tween:Play()
				tween.Completed:Wait()
				local chosen
				for _, reward in ipairs(DailySpinConfig.Rewards) do if reward.Id == rewardId then chosen = reward break end end
				if statusLabel then statusLabel.Text = chosen and ("YOU WON: " .. chosen.Name .. " • SESSION COSMETIC") or (message or "Reward unlocked!") end
			else
				if statusLabel then statusLabel.Text = ok and (message or "The spin could not be completed.") or "Daily Spin could not connect." end
			end
			spinning = false
			if ok and accepted then
				spinButton.Text = "SPIN USED • 24H COOLDOWN"
				spinButton.Active = false
			else
				spinButton.Text = "TRY AGAIN"
				spinButton.Active = true
			end
		end)

		local statusOk, spinState, spinMessage = pcall(function()
			return remotes:WaitForChild("GetDailySpinStatus"):InvokeServer()
		end)
		if statusLabel then
			if statusOk and type(spinState) == "table" then
				if spinState.Ready then
					statusLabel.Text = "READY • FREE SPIN AVAILABLE"
					spinButton.Active = true
					spinButton.Text = "SPIN — FREE"
				else
					local remaining = math.max(0, tonumber(spinState.RemainingSeconds) or 0)
					local hours = math.floor(remaining / 3600)
					local minutes = math.floor((remaining % 3600) / 60)
					statusLabel.Text = string.format("NEXT FREE SPIN IN %02d H %02d M", hours, minutes)
					spinButton.Active = false
					spinButton.Text = "SPIN USED"
				end
			else
				statusLabel.Text = spinMessage or "Spin status unavailable."
			end
		end
		return
	end
	if name == "Collection" then
		showPage(name, "CHOCOLATE COLLECTION")
		addParagraph("The CHOCO CHAOS catalogue. These are the designs available to the game; your owned or crafted chocolate records will appear here when those systems are connected.", 68)
		for index, item in ipairs(ChocolateCatalog.Chocolates) do
			addRow(string.format("%03d  •  %s", index, item.Name), item.Id, nil, nil)
		end
		return
	end
	if name == "Inventory" then
		showPage(name, "PLAYER INVENTORY")
		addParagraph("Lobby inventory is kept separate from temporary match resources. This page lists the non-combat consumables currently on your character.", 64)
		addHeading("CONSUMABLES")
		local found = 0
		local items = {}
		for itemId, definition in pairs(ConsumableConfig.Items) do
			local count = math.max(0, tonumber(player:GetAttribute("Consumable_" .. itemId)) or 0)
			if count > 0 then table.insert(items, {Id = itemId, Name = definition.Name or itemId, Count = count}) end
		end
		table.sort(items, function(a, b) return a.Name < b.Name end)
		for _, item in ipairs(items) do
			found += 1
			addParagraph(item.Name .. "  ×  " .. tostring(item.Count) .. "  •  Current match inventory", 42)
		end
		if found == 0 then addParagraph("No consumables are currently in your inventory.", 48) end
		return
	end
	if name == "Settings" then
		showPage(name, "SETTINGS")
		addHeading("AUDIO")
		local audio = button(body, "MASTER AUDIO: ON", 46)
		audio.Activated:Connect(function()
			soundEnabled = not soundEnabled
			SoundService.Volume = soundEnabled and originalVolume or 0
			audio.Text = soundEnabled and "MASTER AUDIO: ON" or "MASTER AUDIO: OFF"
		end)
		addParagraph("Audio setting applies locally on this device. More interface preferences can be added here later.", 54)
		return
	end
	openHome()
end

local navItems = {
	{"HOME", "Home"},
	{"RECORD", "Records"},
	{"RANKINGS", "Leaderboard"},
	{"SHOP", "Characters"},
	{"FREE WHEEL", "DailySpin"},
	{"CHOCOLATE", "Collection"},
	{"INVENTORY", "Inventory"},
	{"SETTINGS", "Settings"},
}
for index, item in ipairs(navItems) do
	local navButton = button(tabs, item[1], 42, COLORS.Cocoa3)
	navButton.Name = item[2] .. "Tab"
	navButton.LayoutOrder = index
	navButton.Size = UDim2.fromOffset(112, 42)
	navButton.TextSize = 11
	navButton.Activated:Connect(function() openPage(item[2]) end)
	buttonsByName[item[2]] = navButton
end

local openPanelEvent = remotes:WaitForChild("OpenLobbyPanel")
openPanelEvent.OnClientEvent:Connect(function(pageName)
	if type(pageName) == "string" and buttonsByName[pageName] then
		openPage(pageName)
	end
end)

local function updateScale()
	local camera = workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	scale.Scale = math.clamp(math.min(viewport.X / 1040, viewport.Y / 760), 0.58, 1)
end
updateScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateScale)

local function focusFirst()
	if not panel.Visible then
		GuiService.SelectedObject = tabs:FindFirstChildWhichIsA("TextButton")
		return
	end
	local focusable = {}
	for _, item in ipairs(body:GetDescendants()) do
		if item:IsA("TextButton") and item.Active and item.Visible then table.insert(focusable, item) end
	end
	local first = focusable[1] or close
	close.NextSelectionDown = first
	for index, item in ipairs(focusable) do
		item.NextSelectionUp = index == 1 and close or focusable[index - 1]
		item.NextSelectionDown = focusable[index + 1] or close
	end
	GuiService.SelectedObject = first
end

UserInputService.LastInputTypeChanged:Connect(function(inputType)
	if inputType.Name:find("Gamepad") then
		task.defer(focusFirst)
	end
end)
UserInputService.GamepadConnected:Connect(function()
	task.defer(focusFirst)
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
		if panel.Visible then closePage() end
	end
end)
panel:GetPropertyChangedSignal("Visible"):Connect(function()
	if panel.Visible then task.defer(focusFirst) end
end)

local function updateLobbyVisibility()
	local inMatch = player:GetAttribute("InChocoMatch") == true
	top.Visible = not inMatch
	tabs.Visible = not inMatch
	if inMatch then closePage() end
end
player:GetAttributeChangedSignal("InChocoMatch"):Connect(updateLobbyVisibility)
updateLobbyVisibility()

local function linkTabFocus()
	local navButtons = {}
	for _, item in ipairs(tabs:GetChildren()) do
		if item:IsA("TextButton") then table.insert(navButtons, item) end
	end
	table.sort(navButtons, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	for index, navButton in ipairs(navButtons) do
		navButton.NextSelectionLeft = navButtons[index > 1 and index - 1 or #navButtons]
		navButton.NextSelectionRight = navButtons[index < #navButtons and index + 1 or 1]
	end
end
linkTabFocus()

openHome()
panel.Visible = false
return gui
