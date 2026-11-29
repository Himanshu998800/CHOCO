local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local findMatch = remotes:WaitForChild("FindRejoinMatch")
local rejoin = remotes:WaitForChild("RejoinMatch")
local rejoinFailed = remotes:WaitForChild("RejoinFailed")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "ChocoChaosRejoin", false, 40
gui.Parent = player:WaitForChild("PlayerGui")

-- Keep the rejoin prompt within narrow phone viewports.
local uiScale = Instance.new("UIScale")
uiScale.Parent = gui
local function updateScale()
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	uiScale.Scale = math.clamp(math.min(viewport.X / 430, viewport.Y / 170), 0.62, 1)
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
panel.AnchorPoint, panel.Position, panel.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 18), UDim2.fromOffset(390, 126)
panel.BackgroundColor3, panel.Visible, panel.Parent = Color3.fromRGB(53, 31, 29), false, gui
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 14); corner.Parent = panel
local outline = Instance.new("UIStroke"); outline.Color = Color3.fromRGB(231, 183, 105); outline.Thickness = 2; outline.Parent = panel
local title = Instance.new("TextLabel")
title.Position, title.Size = UDim2.fromOffset(14, 8), UDim2.new(1, -28, 0, 28)
title.BackgroundTransparency, title.TextColor3, title.Font, title.TextSize = 1, Color3.fromRGB(255, 205, 119), Enum.Font.GothamBold, 18
title.Text, title.Parent = "MATCH AVAILABLE", panel
local details = Instance.new("TextLabel")
details.Position, details.Size = UDim2.fromOffset(14, 38), UDim2.new(1, -28, 0, 24)
details.BackgroundTransparency, details.TextColor3, details.Font, details.TextSize = 1, Color3.fromRGB(255, 231, 192), Enum.Font.Gotham, 14
details.Text, details.Parent = "You can return to your previous match.", panel
local join = Instance.new("TextButton")
join.Position, join.Size = UDim2.fromOffset(14, 76), UDim2.fromOffset(230, 36)
join.BackgroundColor3, join.TextColor3, join.Text = Color3.fromRGB(116, 68, 44), Color3.fromRGB(255, 231, 192), "REJOIN MATCH"
join.Font, join.TextSize, join.Parent = Enum.Font.GothamBold, 14, panel
local jc = Instance.new("UICorner"); jc.CornerRadius = UDim.new(0, 8); jc.Parent = join
local dismiss = Instance.new("TextButton")
dismiss.Position, dismiss.Size = UDim2.fromOffset(254, 76), UDim2.fromOffset(120, 36)
dismiss.BackgroundColor3, dismiss.TextColor3, dismiss.Text = Color3.fromRGB(78, 48, 41), Color3.fromRGB(255, 231, 192), "NOT NOW"
dismiss.Font, dismiss.TextSize, dismiss.Parent = Enum.Font.GothamBold, 13, panel
local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(0, 8); dc.Parent = dismiss

local function check()
	if player:GetAttribute("InChocoMatch") then panel.Visible = false; return end
	local ok, session = pcall(function() return findMatch:InvokeServer() end)
	if not ok or type(session) ~= "table" or not session.Available then panel.Visible = false; return end
	title.Text = "MATCH AVAILABLE"
	details.Text = "Mode: " .. tostring(session.Mode) .. "  •  Difficulty: " .. tostring(session.Difficulty) .. (session.EmptySecondsRemaining and ("  •  Rejoin window: " .. session.EmptySecondsRemaining .. "s") or "  •  Team still active")
	panel.Visible = true
end
local rejoinFailureSequence = 0
join.Activated:Connect(function()
	join.Active = false
	join.Text = "CONNECTING..."
	local failureSequenceAtStart = rejoinFailureSequence
	local ok, accepted, message = pcall(function() return rejoin:InvokeServer() end)
	if not ok or not accepted then
		join.Text = "RETRY REJOIN"
		join.Active = true
		details.Text = message or "Rejoin failed. The match may have closed."
	elseif rejoinFailureSequence == failureSequenceAtStart then
		join.Text = "CONNECTING..."
	end
end)

rejoinFailed.OnClientEvent:Connect(function(message)
	rejoinFailureSequence += 1
	join.Text = "RETRY REJOIN"
	join.Active = true
	details.Text = tostring(message or "Rejoin failed. Please try again.")
	panel.Visible = true
end)
dismiss.Activated:Connect(function() panel.Visible = false end)
player:GetAttributeChangedSignal("InChocoMatch"):Connect(function()
	if player:GetAttribute("InChocoMatch") then panel.Visible = false end
end)
player.CharacterAdded:Connect(function() task.delay(2, check) end)
task.delay(2, check)

gui.Destroying:Connect(function()
	if viewportConnection then viewportConnection:Disconnect() end
	if cameraConnection then cameraConnection:Disconnect() end
end)
