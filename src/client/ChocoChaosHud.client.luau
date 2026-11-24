-- CHOCO CHAOS match HUD.
-- The persistent coin wallet and global leaderboard have moved into ChocoChaosHubGui.
-- This script only displays live match phase and temporary Match Cash.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ChocolateUI = require(script.Parent:WaitForChild("ChocoChaosChocolateUI"))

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
	ChocolateUI.DecoratePanel(frame, 10)
	return frame
end

local cashCard = makeCard("MatchCashCard", UDim2.new(1, -18, 0, 18), UDim2.fromOffset(196, 42), cocoaLight)
local cashText = Instance.new("TextLabel")
cashText.Name = "MatchCash"
cashText.Position = UDim2.fromOffset(42, 0)
cashText.Size = UDim2.new(1, -48, 1, 0)
cashText.BackgroundTransparency = 1
cashText.Text = "SHOP CASH  •  0"
cashText.TextColor3 = cream
cashText.TextSize = 15
cashText.Font = Enum.Font.GothamBold
cashText.Parent = cashCard
local cashIcon = ChocolateUI.CreateIcon(cashCard, "3D Match Cash Bonbon", UDim2.fromOffset(34, 34), "coin")
cashIcon.Position = UDim2.fromOffset(4, 4)
cashIcon.BackgroundTransparency = 1

local phaseCard = makeCard("MatchPhaseCard", UDim2.new(1, -18, 0, 68), UDim2.fromOffset(196, 42), cocoa)
local phaseText = Instance.new("TextLabel")
phaseText.Name = "MatchPhase"
phaseText.Position = UDim2.fromOffset(42, 0)
phaseText.Size = UDim2.new(1, -48, 1, 0)
phaseText.BackgroundTransparency = 1
phaseText.Text = "DAY 1  •  DAY"
phaseText.TextColor3 = gold
phaseText.TextSize = 14
phaseText.Font = Enum.Font.GothamBold
phaseText.Parent = phaseCard
local phaseIcon = ChocolateUI.CreateIcon(phaseCard, "3D Match Phase Bonbon", UDim2.fromOffset(34, 34), "bonbon")
phaseIcon.Position = UDim2.fromOffset(4, 4)
phaseIcon.BackgroundTransparency = 1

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
