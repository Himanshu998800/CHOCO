-- CHOCO CHAOS match HUD.
-- The persistent coin wallet and global leaderboard have moved into ChocoChaosHubGui.
-- This script only displays live match phase and temporary Match Cash.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("ChocoChaosRuntimeHud")
if previous then previous:Destroy() end

local cocoa = Color3.fromRGB(48, 28, 27)
local cocoaLight = Color3.fromRGB(86, 49, 39)
local cream = Color3.fromRGB(255, 239, 210)
local gold = Color3.fromRGB(239, 185, 91)

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosRuntimeHud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = playerGui

local function makeCard(name, position, size, color)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(1, 0)
	frame.Position = position
	frame.Size = size
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame
	local outline = Instance.new("UIStroke")
	outline.Color = gold
	outline.Thickness = 1.2
	outline.Transparency = 0.2
	outline.Parent = frame
	return frame
end

local cashCard = makeCard("MatchCashCard", UDim2.new(1, -18, 0, 18), UDim2.fromOffset(196, 42), cocoaLight)
local cashText = Instance.new("TextLabel")
cashText.Name = "MatchCash"
cashText.Size = UDim2.fromScale(1, 1)
cashText.BackgroundTransparency = 1
cashText.Text = "SHOP CASH  •  0"
cashText.TextColor3 = cream
cashText.TextSize = 15
cashText.Font = Enum.Font.GothamBold
cashText.Parent = cashCard

local phaseCard = makeCard("MatchPhaseCard", UDim2.new(1, -18, 0, 68), UDim2.fromOffset(196, 42), cocoa)
local phaseText = Instance.new("TextLabel")
phaseText.Name = "MatchPhase"
phaseText.Size = UDim2.fromScale(1, 1)
phaseText.BackgroundTransparency = 1
phaseText.Text = "DAY 1  •  DAY"
phaseText.TextColor3 = gold
phaseText.TextSize = 14
phaseText.Font = Enum.Font.GothamBold
phaseText.Parent = phaseCard

local function updateVisibility()
	local active = player:GetAttribute("InChocoMatch") == true
	cashCard.Visible = active
	phaseCard.Visible = active
end

local function updateCash()
	cashText.Text = string.format("SHOP CASH  •  %d", math.max(0, tonumber(player:GetAttribute("MatchCash")) or 0))
end

local function updatePhase()
	local day = tonumber(Lighting:GetAttribute("ChocoDay")) or tonumber(player:GetAttribute("MatchDay")) or 1
	local phase = tostring(Lighting:GetAttribute("ChocoPhase") or player:GetAttribute("MatchPhase") or "DAY")
	local suffix = Lighting:GetAttribute("IsBloodMoon") and "  •  BLOOD MOON" or ""
	if Lighting:GetAttribute("IsBossNight") then suffix ..= "  •  BOSS" end
	phaseText.Text = string.format("DAY %d  •  %s%s", day, string.upper(phase), suffix)
end

for _, attribute in ipairs({"InChocoMatch", "MatchCash", "MatchDay", "MatchPhase"}) do
	player:GetAttributeChangedSignal(attribute):Connect(function()
		updateVisibility()
		updateCash()
		updatePhase()
	end)
end
for _, attribute in ipairs({"ChocoDay", "ChocoPhase", "IsBloodMoon", "IsBossNight"}) do
	Lighting:GetAttributeChangedSignal(attribute):Connect(updatePhase)
end

updateVisibility()
updateCash()
updatePhase()
return gui
