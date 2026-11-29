local Players = game:GetService("Players")
local Service = {}
local attachedPlayers = {}

local function badgeFor(days)
	if days >= 100 then return "👑" end
	if days >= 50 then return "🏆" end
	if days >= 20 then return "🍭" end
	if days >= 5 then return "🍬" end
	if days >= 1 then return "🍫" end
	return "🌱"
end

local function attach(player)
	if attachedPlayers[player] then return end
	attachedPlayers[player] = true
	local currentLabel
	local function refresh()
		if currentLabel and currentLabel.Parent then
			local days = math.max(0, math.floor(tonumber(player:GetAttribute("BestDaysSurvived")) or 0))
			currentLabel.Text = string.format("%s  %s  •  %d DAYS SURVIVED", badgeFor(days), player.DisplayName, days)
		end
	end
	player:GetAttributeChangedSignal("BestDaysSurvived"):Connect(refresh)
	local function onCharacter(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		local head = character:WaitForChild("Head", 10)
		-- CharacterAdded callbacks can yield while a newer respawn begins.
		-- Never attach an overhead label to a character that is no longer current.
		if not humanoid or not head or player.Character ~= character or not character.Parent then return end
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		local old = head:FindFirstChild("ChocoDaysOverhead")
		if old then old:Destroy() end
		local gui = Instance.new("BillboardGui")
		gui.Name, gui.Adornee = "ChocoDaysOverhead", head
		gui.Size, gui.StudsOffsetWorldSpace = UDim2.fromOffset(220, 54), Vector3.new(0, 2.8, 0)
		gui.AlwaysOnTop, gui.MaxDistance, gui.LightInfluence = true, 120, 0
		gui.Parent = head
		local label = Instance.new("TextLabel")
		label.Name, label.Size = "DaysLabel", UDim2.fromScale(1, 1)
		label.BackgroundColor3, label.BackgroundTransparency = Color3.fromRGB(53, 31, 29), 0.12
		label.BorderSizePixel, label.TextColor3 = 0, Color3.fromRGB(255, 231, 192)
		label.Font, label.TextSize, label.Parent = Enum.Font.GothamBold, 14, gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius, corner.Parent = UDim.new(0, 9), label
		local stroke = Instance.new("UIStroke")
		stroke.Color, stroke.Thickness, stroke.Parent = Color3.fromRGB(231, 183, 105), 1.2, label
		currentLabel = label
		refresh()
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then task.defer(onCharacter, player.Character) end
end

function Service.Init()
	Players.PlayerAdded:Connect(attach)
	for _, player in ipairs(Players:GetPlayers()) do attach(player) end
	Players.PlayerRemoving:Connect(function(player)
		attachedPlayers[player] = nil
	end)
end

return Service
