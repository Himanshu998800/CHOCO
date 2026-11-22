-- Place this LocalScript in StarterPlayerScripts as ChocoChaosHubGui.
-- Provides working Settings, Recipes, and Inventory navigation panels.
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ConsumableConfig = require(ReplicatedStorage:WaitForChild("ChocoChaosShared").Config.ConsumableConfig)
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("ChocoChaosHubGui")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosHubGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30
gui.Parent = playerGui

local cocoa = Color3.fromRGB(53, 31, 29)
local cocoaLight = Color3.fromRGB(86, 49, 39)
local cream = Color3.fromRGB(255, 231, 192)
local gold = Color3.fromRGB(231, 183, 105)
local pink = Color3.fromRGB(226, 111, 137)

local function corner(parent, radius)
	local item = Instance.new("UICorner")
	item.CornerRadius = UDim.new(0, radius)
	item.Parent = parent
end

local function stroke(parent, color, thickness)
	local item = Instance.new("UIStroke")
	item.Color = color
	item.Thickness = thickness
	item.Parent = parent
end

local rail = Instance.new("Frame")
rail.Name = "Navigation"
rail.AnchorPoint = Vector2.new(1, 0)
rail.Position = UDim2.new(1, -22, 0, 110)
rail.Size = UDim2.fromOffset(178, 158)
rail.BackgroundTransparency = 1
rail.Parent = gui

local railLayout = Instance.new("UIListLayout")
railLayout.Padding = UDim.new(0, 8)
railLayout.SortOrder = Enum.SortOrder.LayoutOrder
railLayout.Parent = rail

local panels = {}
local activePanel = nil

local function makeButton(parent, name, text, size, color)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Size = size
	button.BackgroundColor3 = color or cocoaLight
	button.BorderSizePixel = 0
	button.Text = text
	button.TextColor3 = cream
	button.TextSize = 16
	button.Font = Enum.Font.GothamBold
	button.AutoButtonColor = true
	button.Parent = parent
	corner(button, 10)
	stroke(button, gold, 1.3)
	return button
end

local function makePanel(name, titleText, bodyText)
	local panel = Instance.new("Frame")
	panel.Name = name .. "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(440, 310)
	panel.BackgroundColor3 = cocoa
	panel.BorderSizePixel = 0
	panel.Visible = false
	panel.Parent = gui
	corner(panel, 16)
	stroke(panel, gold, 2)

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 54)
	header.BackgroundColor3 = cocoaLight
	header.BorderSizePixel = 0
	header.Parent = panel
	corner(header, 16)

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Position = UDim2.fromOffset(18, 0)
	title.Size = UDim2.new(1, -78, 1, 0)
	title.BackgroundTransparency = 1
	title.Text = titleText
	title.TextColor3 = gold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextSize = 21
	title.Font = Enum.Font.GothamBold
	title.Parent = header

	local close = makeButton(header, "Close", "✕", UDim2.fromOffset(38, 36), pink)
	close.Position = UDim2.new(1, -48, 0, 9)
	close.TextSize = 18
	close.Activated:Connect(function()
		panel.Visible = false
		if activePanel == name then activePanel = nil end
	end)

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Position = UDim2.fromOffset(18, 68)
	body.Size = UDim2.new(1, -36, 1, -86)
	body.BackgroundTransparency = 1
	body.Parent = panel

	local description = Instance.new("TextLabel")
	description.Name = "Description"
	description.Size = UDim2.new(1, 0, 0, 58)
	description.BackgroundTransparency = 1
	description.Text = bodyText
	description.TextColor3 = cream
	description.TextWrapped = true
	description.TextSize = 15
	description.Font = Enum.Font.Gotham
	description.TextXAlignment = Enum.TextXAlignment.Left
	description.TextYAlignment = Enum.TextYAlignment.Top
	description.Parent = body

	panels[name] = {frame = panel, body = body}
	return panels[name]
end

local settings = makePanel("Settings", "SETTINGS", "Adjust your local game audio.")
local soundEnabled = true
local soundButton = makeButton(settings.body, "MasterSound", "MASTER SOUND: ON", UDim2.new(1, 0, 0, 44), cocoaLight)
soundButton.Position = UDim2.fromOffset(0, 70)
local originalVolume = SoundService.Volume
soundButton.Activated:Connect(function()
	soundEnabled = not soundEnabled
	SoundService.Volume = soundEnabled and originalVolume or 0
	soundButton.Text = soundEnabled and "MASTER SOUND: ON" or "MASTER SOUND: OFF"
end)
local settingsNote = Instance.new("TextLabel")
settingsNote.Position = UDim2.fromOffset(0, 128)
settingsNote.Size = UDim2.new(1, 0, 0, 48)
settingsNote.BackgroundTransparency = 1
settingsNote.Text = "More options will appear as additional game systems are added."
settingsNote.TextColor3 = Color3.fromRGB(205, 181, 151)
settingsNote.TextWrapped = true
settingsNote.TextSize = 13
settingsNote.Font = Enum.Font.Gotham
settingsNote.TextXAlignment = Enum.TextXAlignment.Left
settingsNote.Parent = settings.body

local recipes = makePanel("Recipes", "CHOCOLATE COLLECTION", "Your collected chocolate types will be listed here.")
local recipesEmpty = Instance.new("TextLabel")
recipesEmpty.Position = UDim2.fromOffset(0, 74)
recipesEmpty.Size = UDim2.new(1, 0, 0, 72)
recipesEmpty.BackgroundColor3 = cocoaLight
recipesEmpty.Text = "NO CHOCOLATES COLLECTED YET"
recipesEmpty.TextColor3 = cream
recipesEmpty.TextSize = 16
recipesEmpty.Font = Enum.Font.GothamBold
recipesEmpty.Parent = recipes.body
corner(recipesEmpty, 10)

local inventory = makePanel("Inventory", "INVENTORY", "Collected items and chocolate ingredients will appear here.")
inventory.frame.Size = UDim2.fromOffset(440, 360)
local inventoryEmpty = Instance.new("TextLabel")
inventoryEmpty.Position = UDim2.fromOffset(0, 74)
inventoryEmpty.Size = UDim2.new(1, 0, 0, 184)
inventoryEmpty.BackgroundColor3 = cocoaLight
inventoryEmpty.Text = "YOUR INVENTORY IS EMPTY"
inventoryEmpty.TextXAlignment = Enum.TextXAlignment.Left
inventoryEmpty.TextYAlignment = Enum.TextYAlignment.Top
inventoryEmpty.TextWrapped = true
inventoryEmpty.Position = UDim2.fromOffset(0, 74)
inventoryEmpty.BackgroundTransparency = 0.12
inventoryEmpty.TextSize = 13
inventoryEmpty.Font = Enum.Font.GothamMedium
inventoryEmpty.Text = "MATCH INVENTORY"
inventoryEmpty.TextColor3 = cream
inventoryEmpty.Parent = inventory.body
corner(inventoryEmpty, 10)

local function refreshInventory()
    local rows = {"CONSUMABLES"}
    local consumables = {}
    for itemId, definition in pairs(ConsumableConfig.Items) do
        local count = math.max(0, tonumber(player:GetAttribute("Consumable_" .. itemId)) or 0)
        if count > 0 then table.insert(consumables, {Name = definition.Name or itemId, Count = count}) end
    end
    table.sort(consumables, function(a, b) return a.Name < b.Name end)
    if #consumables == 0 then
        table.insert(rows, "No consumables yet. Search houses and chests.")
    else
        for index = 1, math.min(4, #consumables) do
            table.insert(rows, string.format("%s  ×%d", consumables[index].Name, consumables[index].Count))
        end
        if #consumables > 4 then table.insert(rows, string.format("and %d more consumable types", #consumables - 4)) end
    end

    local weaponNames = {}
    local function collectTools(container)
        if not container then return end
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("Tool") then table.insert(weaponNames, child:GetAttribute("DisplayName") or child.Name) end
        end
    end
    collectTools(player:FindFirstChildOfClass("Backpack"))
    collectTools(player.Character)
    table.sort(weaponNames)
    table.insert(rows, "")
    table.insert(rows, "WEAPONS")
    if #weaponNames == 0 then
        table.insert(rows, "No weapons equipped or carried.")
    else
        for index = 1, math.min(4, #weaponNames) do table.insert(rows, "• " .. weaponNames[index]) end
        if #weaponNames > 4 then table.insert(rows, string.format("and %d more weapons", #weaponNames - 4)) end
    end
    inventoryEmpty.Text = table.concat(rows, "\n")
end

for itemId in pairs(ConsumableConfig.Items) do
    player:GetAttributeChangedSignal("Consumable_" .. itemId):Connect(refreshInventory)
end
local function watchInventoryContainer(container)
    if not container then return end
    container.ChildAdded:Connect(refreshInventory)
    container.ChildRemoved:Connect(refreshInventory)
end
watchInventoryContainer(player:WaitForChild("Backpack"))
player.CharacterAdded:Connect(function(character)
    watchInventoryContainer(character)
    task.defer(refreshInventory)
end)
if player.Character then watchInventoryContainer(player.Character) end
refreshInventory()

local function showPanel(name)
	local shouldOpen = activePanel ~= name
	for panelName, panel in pairs(panels) do
		panel.frame.Visible = shouldOpen and panelName == name
	end
	activePanel = shouldOpen and name or nil
end

for _, item in ipairs({
	{"SettingsButton", "⚙  SETTINGS", "Settings"},
	{"RecipesButton", "▤  COLLECTION", "Recipes"},
	{"InventoryButton", "▣  INVENTORY", "Inventory"},
}) do
	local button = makeButton(rail, item[1], item[2], UDim2.new(1, 0, 0, 46), cocoa)
	button.Activated:Connect(function()
		showPanel(item[3])
	end)
end

-- Keep the centered panels usable on smaller screens without changing the layout.
local camera = workspace.CurrentCamera
local function updateScale()
	if not camera then return end
	local viewport = camera.ViewportSize
	local scale = math.clamp(math.min(viewport.X / 900, viewport.Y / 650), 0.72, 1)
	local uiScale = gui:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	uiScale.Scale = scale
	uiScale.Parent = gui
end
updateScale()
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end
