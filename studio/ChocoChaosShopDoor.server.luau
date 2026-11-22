-- Place this Script in ServerScriptService as ChocoChaosShopDoor.
-- It animates the hinged door built by Phase1ChocolateShopInteractionPass.
local TweenService = game:GetService("TweenService")
local root = workspace:WaitForChild("ChocoChaos_Phase1")
local shop = root:WaitForChild("Town"):WaitForChild("Chocolate Shop")
local upgrade = shop:WaitForChild("Chocolate Shop Phase1 Upgrade")
local door = upgrade:WaitForChild("Door Assembly")
local prompt = door:FindFirstChildWhichIsA("ProximityPrompt", true)
assert(prompt, "Chocolate Shop door ProximityPrompt is missing")

local closedPivot = door:GetPivot()
local openAngle = door:GetAttribute("DoorOpenAngle") or 100
local openPivot = closedPivot * CFrame.Angles(0, math.rad(openAngle), 0)
local pivotValue = Instance.new("CFrameValue")
pivotValue.Value = closedPivot
pivotValue.Parent = script
pivotValue:GetPropertyChangedSignal("Value"):Connect(function()
	if door.Parent then
		door:PivotTo(pivotValue.Value)
	end
end)

local isOpen = false
local isMoving = false
prompt.ActionText = "Open Shop"
prompt.ObjectText = "Chocolate Shop"

prompt.Triggered:Connect(function()
	if isMoving or not door.Parent then
		return
	end
	isMoving = true
	isOpen = not isOpen
	prompt.ActionText = isOpen and "Close Shop" or "Open Shop"
	local target = isOpen and openPivot or closedPivot
	local tween = TweenService:Create(
		pivotValue,
		TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{Value = target}
	)
	tween:Play()
	tween.Completed:Wait()
	isMoving = false
end)
