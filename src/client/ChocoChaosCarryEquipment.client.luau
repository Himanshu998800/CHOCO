-- CHOCO CHAOS — Starter Sack and Vacuum Bag HUD.
-- The server owns every slot/capture; this client only displays snapshots and requests actions.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local getInventory = remotes:WaitForChild("GetInventory")
local getSack = remotes:WaitForChild("GetSackStorage")
local storeToSack = remotes:WaitForChild("StoreSelectedToSack")
local withdrawFromSack = remotes:WaitForChild("WithdrawFromSack")
local getVacuum = remotes:WaitForChild("GetVacuumBagState")
local releaseVacuum = remotes:WaitForChild("ReleaseVacuumCaptured")
local vacuumCapture = remotes:WaitForChild("VacuumCapture")
local sackChanged = remotes:WaitForChild("SackStorageChanged")
local vacuumChanged = remotes:WaitForChild("VacuumBagChanged")
local equipmentResult = remotes:WaitForChild("CarryEquipmentResult")

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosCarryEquipmentHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "BagManagement"
panel.AnchorPoint = Vector2.new(1, 0)
panel.Position = UDim2.new(1, -10, 0, 14)
panel.Size = UDim2.fromOffset(310, 370)
panel.BackgroundColor3 = Color3.fromRGB(37, 25, 29)
panel.BackgroundTransparency = 0.05
panel.Visible = false
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel
local stroke = Instance.new("UIStroke")
stroke.Color, stroke.Thickness = Color3.fromRGB(195, 145, 88), 1.3
stroke.Parent = panel

local function textLabel(name, position, size, text, fontSize, color)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = position
	label.Size = size
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color or Color3.fromRGB(255, 225, 184)
	label.Font = Enum.Font.GothamBold
	label.TextSize = fontSize or 11
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = panel
	return label
end

local function button(name, position, size, text, parent)
	local control = Instance.new("TextButton")
	control.Name = name
	control.Position = position
	control.Size = size
	control.BackgroundColor3 = Color3.fromRGB(68, 44, 43)
	control.TextColor3 = Color3.fromRGB(255, 231, 192)
	control.Font = Enum.Font.GothamBold
	control.TextSize = 10
	control.TextWrapped = true
	control.Text = text
	control.AutoButtonColor = true
	control.Parent = parent or panel
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = control
	return control
end

textLabel("Header", UDim2.fromOffset(9, 6), UDim2.fromOffset(292, 22), "CARRY EQUIPMENT", 13)
textLabel("SackTitle", UDim2.fromOffset(9, 34), UDim2.fromOffset(292, 17), "STARTER SACK  •  0/6", 10)
local sackSlots = {}
local selectedSackSlot = 1
for index = 1, 6 do
	local col = (index - 1) % 3
	local row = math.floor((index - 1) / 3)
	local control = button("SackSlot" .. index,
		UDim2.fromOffset(8 + col * 98, 54 + row * 34),
		UDim2.fromOffset(92, 29),
		"EMPTY " .. index)
	control.TextSize = 9
	control.Activated:Connect(function()
		selectedSackSlot = index
		for slotIndex, slotButton in ipairs(sackSlots) do
			slotButton.BackgroundColor3 = slotIndex == selectedSackSlot
				and Color3.fromRGB(137, 87, 54) or Color3.fromRGB(68, 44, 43)
		end
	end)
	sackSlots[index] = control
end

local storeButton = button("StoreHandSlot", UDim2.fromOffset(8, 126), UDim2.fromOffset(142, 28), "STORE SELECTED HAND SLOT")
local takeButton = button("WithdrawSackSlot", UDim2.fromOffset(160, 126), UDim2.fromOffset(142, 28), "TAKE SELECTED SACK SLOT")

textLabel("VacuumTitle", UDim2.fromOffset(9, 160), UDim2.fromOffset(292, 18), "VACUUM BAG  •  0/15", 10)
local vacuumSlots = {}
local selectedVacuumSlot = 1
for index = 1, 15 do
	local col = (index - 1) % 5
	local row = math.floor((index - 1) / 5)
	local control = button("VacuumSlot" .. index,
		UDim2.fromOffset(8 + col * 59, 181 + row * 28),
		UDim2.fromOffset(54, 24),
		tostring(index))
	control.TextSize = 8
	control.Activated:Connect(function()
		selectedVacuumSlot = index
		for slotIndex, slotButton in ipairs(vacuumSlots) do
			slotButton.BackgroundColor3 = slotIndex == selectedVacuumSlot
				and Color3.fromRGB(71, 115, 114) or Color3.fromRGB(68, 44, 43)
		end
	end)
	vacuumSlots[index] = control
end

local releaseButton = button("ReleaseCaptured", UDim2.fromOffset(8, 273), UDim2.fromOffset(294, 29), "RELEASE SELECTED CAPTURE")
local instruction = textLabel("VacuumHint", UDim2.fromOffset(9, 307), UDim2.fromOffset(292, 50),
	"Equip the Vacuum Bag and activate it near an eligible zombie. Captured creatures are stored as roster IDs; they are not killed.", 9,
	Color3.fromRGB(210, 190, 166))
instruction.TextWrapped = true
instruction.TextYAlignment = Enum.TextYAlignment.Top

local toast = textLabel("EquipmentToast", UDim2.fromOffset(9, -18), UDim2.fromOffset(292, 18), "", 9, Color3.fromRGB(255, 218, 157))
toast.TextXAlignment = Enum.TextXAlignment.Center
local toastSequence = 0
local function showToast(message, success)
	toastSequence += 1
	local thisToast = toastSequence
	toast.Text = tostring(message or "")
	toast.TextColor3 = success == false and Color3.fromRGB(255, 165, 150) or Color3.fromRGB(255, 218, 157)
	task.delay(2.8, function()
		if toastSequence == thisToast then toast.Text = "" end
	end)
end

local sackState = {Slots = {}, OccupiedSlots = 0}
local vacuumState = {Slots = {}, Count = 0, Owned = false}
local requestBusy = false

local function refreshSack()
	local ok, result = pcall(function() return getSack:InvokeServer() end)
	if ok and type(result) == "table" then
		sackState = result
		local heading = panel:FindFirstChild("SackTitle")
		if heading then heading.Text = string.format("STARTER SACK  •  %d/6", tonumber(result.OccupiedSlots) or 0) end
		for index = 1, 6 do
			local item = result.Slots[index]
			sackSlots[index].Text = item and (string.sub(item.Name, 1, 12) .. " x" .. item.Amount) or ("EMPTY " .. index)
			sackSlots[index].TextColor3 = item and Color3.fromRGB(255, 231, 192) or Color3.fromRGB(173, 153, 139)
		end
	end
end

local function refreshVacuum()
	local ok, result = pcall(function() return getVacuum:InvokeServer() end)
	if ok and type(result) == "table" then
		vacuumState = result
		local heading = panel:FindFirstChild("VacuumTitle")
		if heading then heading.Text = string.format("VACUUM BAG  •  %d/%d", tonumber(result.Count) or 0, tonumber(result.Capacity) or 15) end
		for index = 1, 15 do
			local item = result.Slots[index]
			vacuumSlots[index].Text = item and string.sub(item.DisplayName, 1, 8) or tostring(index)
			vacuumSlots[index].TextColor3 = item and Color3.fromRGB(197, 239, 221) or Color3.fromRGB(173, 153, 139)
		end
		if result.Owned then
			instruction.Text = "Equip the Vacuum Bag and activate it near an eligible zombie. Captured creatures are stored as roster IDs; they are not killed."
			releaseButton.Active = true
			releaseButton.AutoButtonColor = true
			releaseButton.Text = "RELEASE SELECTED CAPTURE"
		else
			instruction.Text = "Vacuum Bag model and capture system are ready. Acquire the separate Vacuum Bag tool from an enabled reward/shop source to use it."
			releaseButton.Active = false
			releaseButton.AutoButtonColor = false
			releaseButton.Text = "VACUUM BAG NOT ACQUIRED"
		end
	end
end

local function refreshAll()
	if player:GetAttribute("InChocoMatch") ~= true then return end
	refreshSack()
	refreshVacuum()
end

storeButton.Activated:Connect(function()
	if requestBusy then return end
	requestBusy = true
	local ok, hand = pcall(function() return getInventory:InvokeServer() end)
	if not ok or type(hand) ~= "table" then
		showToast("Hand inventory is unavailable", false)
		requestBusy = false
		return
	end
	local callOk, actionOk, message = pcall(function() return storeToSack:InvokeServer(hand.SelectedSlot or 1) end)
	showToast(callOk and (message or (actionOk and "Stored in Starter Sack" or "Store failed")) or "Store request failed", callOk and actionOk)
	refreshAll()
	requestBusy = false
end)

takeButton.Activated:Connect(function()
	if requestBusy then return end
	requestBusy = true
	local callOk, actionOk, message = pcall(function() return withdrawFromSack:InvokeServer(selectedSackSlot) end)
	showToast(callOk and (message or (actionOk and "Withdrawn" or "Withdraw failed")) or "Withdraw request failed", callOk and actionOk)
	refreshAll()
	requestBusy = false
end)

releaseButton.Activated:Connect(function()
	if requestBusy or not vacuumState.Owned then return end
	requestBusy = true
	local ok, success, message = pcall(function() return releaseVacuum:InvokeServer(selectedVacuumSlot) end)
	showToast(ok and (message or (success and "Released" or "Release failed")) or "Release request failed", ok and success)
	refreshAll()
	requestBusy = false
end)

sackChanged.OnClientEvent:Connect(function(state)
	if type(state) == "table" then sackState = state; refreshAll() end
end)
vacuumChanged.OnClientEvent:Connect(function(state)
	if type(state) == "table" then vacuumState = state; refreshAll() end
end)
equipmentResult.OnClientEvent:Connect(function(kind, success, message)
	showToast(message, success)
	refreshAll()
end)

local connectedTools = {}
local function connectVacuumTool(item)
	if not item:IsA("Tool") or item.Name ~= "Vacuum Bag" or connectedTools[item] then return end
	connectedTools[item] = item.Activated:Connect(function()
		if player:GetAttribute("InChocoMatch") == true then
			vacuumCapture:FireServer()
		end
	end)
	item.Destroying:Connect(function()
		local connection = connectedTools[item]
		if connection then connection:Disconnect() end
		connectedTools[item] = nil
	end)
end

local function watchContainer(container)
	if not container then return end
	for _, item in ipairs(container:GetChildren()) do
		connectVacuumTool(item)
	end
	container.ChildAdded:Connect(connectVacuumTool)
end

local backpack = player:WaitForChild("Backpack")
watchContainer(backpack)
local function onCharacter(character)
	watchContainer(character)
	task.defer(refreshAll)
end
if player.Character then onCharacter(player.Character) end
player.CharacterAdded:Connect(onCharacter)

player:GetAttributeChangedSignal("InChocoMatch"):Connect(function()
	panel.Visible = player:GetAttribute("InChocoMatch") == true
	if panel.Visible then refreshAll() end
end)
panel.Visible = player:GetAttribute("InChocoMatch") == true
if panel.Visible then refreshAll() end
