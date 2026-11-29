local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local resultRemote = remotes:WaitForChild("MatchResult")
local returnRemote = remotes:WaitForChild("ReturnToLobby")
local returnFailedRemote = remotes:WaitForChild("ReturnToLobbyFailed")

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosMatchResult"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Enabled = true
gui.Parent = player:WaitForChild("PlayerGui")

-- Scale the fixed-layout result card down on narrow phones and short screens.
local uiScale = Instance.new("UIScale")
uiScale.Parent = gui
local function updateScale()
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	uiScale.Scale = math.clamp(math.min(viewport.X / 520, viewport.Y / 320), 0.62, 1)
end
local viewportConnection
local cameraConnection
local function bindCamera()
	if viewportConnection then viewportConnection:Disconnect(); viewportConnection = nil end
	local camera = Workspace.CurrentCamera
	if camera then
		updateScale()
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end
end
bindCamera()
cameraConnection = Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)

local panel = Instance.new("Frame")
panel.Name = "ResultPanel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(480, 280)
panel.BackgroundColor3 = Color3.fromRGB(49, 29, 27)
panel.Visible = false
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = panel
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(231, 183, 105)
stroke.Thickness = 2
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Position = UDim2.fromOffset(22, 24)
title.Size = UDim2.new(1, -44, 0, 52)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 205, 119)
title.Font = Enum.Font.GothamBlack
title.TextSize = 27
title.TextWrapped = true
title.Parent = panel

local summary = Instance.new("TextLabel")
summary.Name = "Summary"
summary.Position = UDim2.fromOffset(22, 88)
summary.Size = UDim2.new(1, -44, 0, 62)
summary.BackgroundTransparency = 1
summary.TextColor3 = Color3.fromRGB(255, 231, 192)
summary.Font = Enum.Font.Gotham
summary.TextSize = 17
summary.TextWrapped = true
summary.Parent = panel

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Position = UDim2.fromOffset(22, 158)
status.Size = UDim2.new(1, -44, 0, 30)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(211, 189, 163)
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextWrapped = true
status.Parent = panel

local returnButton = Instance.new("TextButton")
returnButton.Name = "ReturnToLobby"
returnButton.Position = UDim2.fromOffset(22, 204)
returnButton.Size = UDim2.new(1, -44, 0, 48)
returnButton.BackgroundColor3 = Color3.fromRGB(116, 68, 44)
returnButton.TextColor3 = Color3.fromRGB(255, 231, 192)
returnButton.Font = Enum.Font.GothamBold
returnButton.TextSize = 16
returnButton.Text = "RETURN TO LOBBY"
returnButton.Parent = panel
local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 10)
buttonCorner.Parent = returnButton

local canReturn = false
local returnFailureSequence = 0
returnButton.Activated:Connect(function()
	if not canReturn then return end
	returnButton.Active = false
	returnButton.Text = "RETURNING..."
	local failureSequenceAtStart = returnFailureSequence
	local ok, success, message = pcall(function()
		return returnRemote:InvokeServer()
	end)
	if not ok or not success then
		status.Text = message or "Return failed. Please try again."
		returnButton.Text = "RETRY RETURN"
		returnButton.Active = true
	elseif returnFailureSequence == failureSequenceAtStart then
		status.Text = message or "Returning to lobby..."
	end
end)

returnFailedRemote.OnClientEvent:Connect(function(message)
	returnFailureSequence += 1
	status.Text = tostring(message or "Could not return to the lobby. Please retry.")
	returnButton.Text = "RETRY RETURN"
	returnButton.Active = true
end)

resultRemote.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" then return end
	title.Text = tostring(payload.Title or "MATCH ENDED")
	summary.Text = string.format("Day %d  •  %s  •  %s\nSurvived %d full days  •  +%d permanent Choco Coins", tonumber(payload.Day) or 1, tostring(payload.Mode or "Unknown"), tostring(payload.Difficulty or "Unknown"), tonumber(payload.DaysSurvived) or 0, tonumber(payload.ChocoCoinsAwarded) or 0)
	canReturn = payload.CanReturnToLobby == true
	if canReturn then
		returnButton.Text = "RETURN TO LOBBY"
		returnButton.Active = true
		status.Text = payload.Won and "Your team reached the final survival day." or "Your match has ended."
	else
		returnButton.Text = "LOBBY PLACE NOT CONFIGURED"
		returnButton.Active = false
		status.Text = "The match result is saved for this session. Lobby teleport will be enabled after the Lobby PlaceId is set."
	end
	panel.Visible = true
end)


gui.Destroying:Connect(function()
	if viewportConnection then viewportConnection:Disconnect() end
	if cameraConnection then cameraConnection:Disconnect() end
end)
