local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Leaderboards = require(script.Parent.LeaderboardService)
local Config = require(ReplicatedStorage.ChocoChaosShared.Config.LeaderboardConfig)
local Service = {}

local function makeRowLabel(rowPart)
	local gui = rowPart:FindFirstChild("Leaderboard Live Text")
	if gui and not gui:IsA("SurfaceGui") then gui:Destroy(); gui = nil end
	if not gui then
		gui = Instance.new("SurfaceGui")
		gui.Name = "Leaderboard Live Text"
		gui.Face = Enum.NormalId.Left
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 45
		gui.LightInfluence = 0
		gui.Parent = rowPart
	end
	local label = gui:FindFirstChild("Entry")
	if label and not label:IsA("TextLabel") then label:Destroy(); label = nil end
	if not label then
		label = Instance.new("TextLabel")
		label.Name = "Entry"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(255, 231, 192)
		label.Font = Enum.Font.GothamBold
		label.TextScaled = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = gui
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 8)
		padding.PaddingRight = UDim.new(0, 8)
		padding.Parent = label
	end
	return label
end

local function valueText(key, value)
	if key == "DaysSurvived" then return tostring(value) .. " DAYS" end
	if key == "ZombiesKilled" then return tostring(value) .. " KILLS" end
	return tostring(value) .. " COINS"
end

local function updateBoard(folder, boardConfig)
	local board = folder:FindFirstChild(boardConfig.Title .. " - Static Display")
	if not board then return end
	local rows = {}
	for _, child in ipairs(board:GetDescendants()) do
		if child:IsA("BasePart") and child.Name == "Leaderboard Entry Slot" then table.insert(rows, child) end
	end
	table.sort(rows, function(a,b) return a.Position.Y > b.Position.Y end)
	local entries, err = Leaderboards.GetTop(boardConfig.Key, #rows)
	for index, rowPart in ipairs(rows) do
		local label = makeRowLabel(rowPart)
		local entry = entries and entries[index]
		if entry then
			label.Text = string.format("#%d  %s  •  %s", entry.Rank, entry.Name, valueText(boardConfig.Key, entry.Value))
		elseif entries then
			label.Text = "--"
		else
			label.Text = "LEADERBOARD UNAVAILABLE"
		end
	end
end

function Service.Init()
	local root = workspace:FindFirstChild("ChocoChaos_Phase1")
	local lobby = root and root:FindFirstChild("Lobby")
	local folder = lobby and lobby:FindFirstChild("Lobby Leaderboards - Visual Boards")
	if not folder then
		local exhibits = lobby and lobby:FindFirstChild("Phase1 Collections and Exhibits")
		folder = exhibits and exhibits:FindFirstChild("Lobby Leaderboards - Visual Boards")
	end
	if not folder then
		warn("[ChocoChaos] Physical leaderboard boards are not present in this Place.")
		return
	end
	task.spawn(function()
		while folder.Parent do
			for _, boardConfig in ipairs(Config) do updateBoard(folder, boardConfig) end
			task.wait(60)
		end
	end)
end
return Service