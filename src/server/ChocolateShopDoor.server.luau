local TweenService = game:GetService("TweenService")
local root = workspace:FindFirstChild("ChocoChaos_Phase1")
local town = root and root:FindFirstChild("Town")
if not town then return end
local shop = town:WaitForChild("Chocolate Shop")
local upgrade = shop:WaitForChild("Chocolate Shop Phase1 Upgrade")
local assembly = upgrade:WaitForChild("Door Assembly")
local prompt = assembly:FindFirstChildWhichIsA("ProximityPrompt", true)
assert(prompt, "Chocolate Shop door prompt missing")

local closed = assembly:GetPivot()
local open = closed * CFrame.Angles(0, math.rad(100), 0)
local pivot = Instance.new("CFrameValue")
pivot.Name = "DoorPivotTween"
pivot.Value = closed
pivot.Parent = script
pivot:GetPropertyChangedSignal("Value"):Connect(function()
	if assembly.Parent then assembly:PivotTo(pivot.Value) end
end)

local isOpen, busy = false, false
prompt.ActionText, prompt.ObjectText = "Open Shop", "Chocolate Shop"
prompt.Triggered:Connect(function()
	if busy or not assembly.Parent then return end
	busy = true
	isOpen = not isOpen
	prompt.ActionText = isOpen and "Close Shop" or "Open Shop"
	local tween = TweenService:Create(pivot, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Value = isOpen and open or closed})
	tween:Play()
	tween.Completed:Wait()
	busy = false
end)