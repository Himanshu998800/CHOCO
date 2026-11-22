-- CHOCO CHAOS — match HUD, consumable hotbar, proximity shops, and defense crafting.
-- All purchases, item use, crafting, and placement are confirmed by server remotes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("ChocoChaosRemotes")
local ConsumableConfig = require(ReplicatedStorage.ChocoChaosShared.Config.ConsumableConfig)

local old = playerGui:FindFirstChild("ChocoChaosFieldInterface")
if old then old:Destroy() end

local COLORS = {
    panel = Color3.fromRGB(39, 27, 30),
    panel2 = Color3.fromRGB(67, 43, 42),
    panel3 = Color3.fromRGB(88, 58, 50),
    cream = Color3.fromRGB(255, 235, 205),
    muted = Color3.fromRGB(205, 181, 156),
    gold = Color3.fromRGB(226, 178, 101),
    green = Color3.fromRGB(109, 190, 139),
    red = Color3.fromRGB(218, 102, 100),
    blue = Color3.fromRGB(122, 177, 220),
}

local gui = Instance.new("ScreenGui")
gui.Name = "ChocoChaosFieldInterface"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 35
gui.Parent = playerGui

local scale = Instance.new("UIScale")
scale.Parent = gui
local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local size = camera.ViewportSize
    scale.Scale = math.clamp(math.min(size.X / 1120, size.Y / 760), 0.68, 1)
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local function corner(parent, radius)
    local item = Instance.new("UICorner")
    item.CornerRadius = UDim.new(0, radius)
    item.Parent = parent
end
local function outline(parent, color, thickness)
    local item = Instance.new("UIStroke")
    item.Color = color
    item.Thickness = thickness or 1
    item.Transparency = 0.12
    item.Parent = parent
end
local function label(parent, name, text, size, position, color, textSize)
    local item = Instance.new("TextLabel")
    item.Name = name
    item.Size = size
    item.Position = position
    item.BackgroundTransparency = 1
    item.Text = text
    item.TextColor3 = color or COLORS.cream
    item.Font = Enum.Font.Gotham
    item.TextSize = textSize or 14
    item.TextWrapped = true
    item.Parent = parent
    return item
end
local function button(parent, name, text, size, position)
    local item = Instance.new("TextButton")
    item.Name = name
    item.Size = size
    item.Position = position
    item.BackgroundColor3 = COLORS.panel3
    item.BorderSizePixel = 0
    item.Text = text
    item.TextColor3 = COLORS.cream
    item.Font = Enum.Font.GothamBold
    item.TextSize = 14
    item.TextWrapped = true
    item.AutoButtonColor = true
    item.Parent = parent
    corner(item, 9)
    outline(item, COLORS.gold, 1)
    return item
end

local status = Instance.new("Frame")
status.Name = "MatchStatus"
status.AnchorPoint = Vector2.new(0.5, 0)
status.Position = UDim2.new(0.5, 0, 0, 16)
status.Size = UDim2.fromOffset(340, 48)
status.BackgroundColor3 = COLORS.panel
status.BackgroundTransparency = 0.08
status.Parent = gui
corner(status, 12)
outline(status, COLORS.gold, 1.5)
local statusText = label(status, "StatusText", "CHOCO CHAOS  •  WAITING FOR MATCH", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), COLORS.cream, 14)
statusText.Font = Enum.Font.GothamBold

local hotbar = Instance.new("Frame")
hotbar.Name = "ConsumableHotbar"
hotbar.AnchorPoint = Vector2.new(0.5, 1)
hotbar.Position = UDim2.new(0.5, 0, 1, -20)
hotbar.Size = UDim2.fromOffset(770, 76)
hotbar.BackgroundColor3 = COLORS.panel
hotbar.BackgroundTransparency = 0.08
hotbar.Parent = gui
corner(hotbar, 13)
outline(hotbar, COLORS.gold, 1.4)
local hotbarLayout = Instance.new("UIListLayout")
hotbarLayout.FillDirection = Enum.FillDirection.Horizontal
hotbarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
hotbarLayout.VerticalAlignment = Enum.VerticalAlignment.Center
hotbarLayout.Padding = UDim.new(0, 7)
hotbarLayout.Parent = hotbar
local hotbarPadding = Instance.new("UIPadding")
hotbarPadding.PaddingLeft = UDim.new(0, 8)
hotbarPadding.PaddingRight = UDim.new(0, 8)
hotbarPadding.Parent = hotbar

local itemOrder = {"Bandage", "FirstAidKit", "HealingPotion", "RevivalKit", "SpeedBoostPotion", "JumpBoostPotion", "DamageBoostPotion"}
local itemButtons = {}
local itemShort = {
    Bandage = "BANDAGE", FirstAidKit = "FIRST AID", HealingPotion = "HEAL POTION",
    RevivalKit = "REVIVE", SpeedBoostPotion = "SPEED", JumpBoostPotion = "JUMP", DamageBoostPotion = "DAMAGE",
}
local function nearestEliminatedTeammate()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local best, bestDistance
    if not root then return nil end
    for _, candidate in ipairs(Players:GetPlayers()) do
        if candidate ~= player then
            local otherCharacter = candidate.Character
            local humanoid = otherCharacter and otherCharacter:FindFirstChildOfClass("Humanoid")
            local otherRoot = otherCharacter and otherCharacter:FindFirstChild("HumanoidRootPart")
            if humanoid and humanoid.Health <= 0 and otherRoot then
                local distance = (otherRoot.Position - root.Position).Magnitude
                if distance <= 16 and (not bestDistance or distance < bestDistance) then
                    best, bestDistance = candidate, distance
                end
            end
        end
    end
    return best
end

local function useItem(itemId)
    local remote = remotes:FindFirstChild("UseConsumable")
    if not remote then return end
    local targetUserId
    if itemId == "RevivalKit" then
        local target = nearestEliminatedTeammate()
        targetUserId = target and target.UserId
        if not targetUserId then statusText.Text = "REVIVAL KIT  •  NO ELIMINATED TEAMMATE NEARBY"; return end
    end
    task.spawn(function()
        local ok, success, message = pcall(function()
            return remote:InvokeServer(itemId, targetUserId)
        end)
        statusText.Text = ok and (success and "✓ " or "• ") .. tostring(message) or "Unable to contact match server"
    end)
end

for _, itemId in ipairs(itemOrder) do
    local definition = ConsumableConfig.Items[itemId]
    local tile = button(hotbar, itemId, "", UDim2.fromOffset(100, 58), UDim2.new())
    tile.BackgroundColor3 = COLORS.panel2
    local count = label(tile, "Count", "×0", UDim2.new(1, -8, 0, 18), UDim2.new(0, 4, 0, 3), COLORS.gold, 13)
    count.TextXAlignment = Enum.TextXAlignment.Right
    local name = label(tile, "ItemName", itemShort[itemId] or definition.Name, UDim2.new(1, -6, 0, 28), UDim2.new(0, 3, 0, 22), COLORS.cream, 11)
    name.Font = Enum.Font.GothamBold
    itemButtons[itemId] = {Button = tile, Count = count, Name = name}
    tile.Activated:Connect(function()
        if (tonumber(player:GetAttribute("Consumable_" .. itemId)) or 0) > 0 then useItem(itemId) end
    end)
end

local panel = Instance.new("Frame")
panel.Name = "ContextPanel"
panel.AnchorPoint = Vector2.new(1, 0.5)
panel.Position = UDim2.new(1, -22, 0.5, 0)
panel.Size = UDim2.fromOffset(390, 460)
panel.BackgroundColor3 = COLORS.panel
panel.Visible = false
panel.Parent = gui
corner(panel, 15)
outline(panel, COLORS.gold, 1.6)
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 54)
header.BackgroundColor3 = COLORS.panel2
header.BorderSizePixel = 0
header.Parent = panel
corner(header, 15)
local panelTitle = label(header, "Title", "TOWN SERVICES", UDim2.new(1, -70, 1, 0), UDim2.fromOffset(16, 0), COLORS.gold, 19)
panelTitle.Font = Enum.Font.GothamBold
local closeButton = button(header, "Close", "×", UDim2.fromOffset(38, 36), UDim2.new(1, -48, 0, 9))
closeButton.Activated:Connect(function() panel.Visible = false end)
local balance = label(panel, "Balance", "MATCH CASH  0", UDim2.new(1, -30, 0, 28), UDim2.fromOffset(15, 62), COLORS.green, 14)
balance.Font = Enum.Font.GothamBold
balance.TextXAlignment = Enum.TextXAlignment.Left
local message = label(panel, "Message", "Visit a shop or the Crafting Table.", UDim2.new(1, -30, 0, 42), UDim2.fromOffset(15, 90), COLORS.muted, 12)
message.TextXAlignment = Enum.TextXAlignment.Left
message.TextYAlignment = Enum.TextYAlignment.Center

local list = Instance.new("ScrollingFrame")
list.Name = "Items"
list.Position = UDim2.fromOffset(14, 138)
list.Size = UDim2.new(1, -28, 1, -152)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 5
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = panel
local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = list

local currentMode = nil
local catalogCache = nil
local selectedDefense = nil
local placeMode = false
local lastDefenseRefresh = 0

local function clearRows()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
end
local function makeRow(name, description, actionText, callback, order)
    local row = Instance.new("Frame")
    row.Name = "Row_" .. tostring(order)
    row.Size = UDim2.new(1, -6, 0, 70)
    row.BackgroundColor3 = COLORS.panel2
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = list
    corner(row, 10)
    local title = label(row, "Name", name, UDim2.new(1, -118, 0, 25), UDim2.fromOffset(12, 6), COLORS.cream, 14)
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    local detail = label(row, "Description", description, UDim2.new(1, -118, 0, 28), UDim2.fromOffset(12, 34), COLORS.muted, 11)
    detail.TextXAlignment = Enum.TextXAlignment.Left
    detail.TextYAlignment = Enum.TextYAlignment.Top
    local action = button(row, "Action", actionText, UDim2.fromOffset(96, 42), UDim2.new(1, -106, 0.5, -21))
    action.Activated:Connect(callback)
    return row, action
end

local function refreshBalance()
    balance.Text = "MATCH CASH  " .. tostring(tonumber(player:GetAttribute("MatchCash")) or 0)
end

local function openPanel(mode, titleText, noteText)
    currentMode = mode
    placeMode = false
    panel.Visible = true
    panelTitle.Text = titleText
    message.Text = noteText
    refreshBalance()
end

local function loadShopCatalog()
    if catalogCache then return catalogCache end
    local remote = remotes:FindFirstChild("GetShopCatalog")
    if not remote then return nil end
    local ok, result = pcall(function() return remote:InvokeServer() end)
    if ok and type(result) == "table" then catalogCache = result end
    return catalogCache
end

local function showShop(mode)
    openPanel(mode, mode == "Healing" and "HEALING SHOP" or "GUN & WEAPONS", "Purchases use temporary Match Cash earned by selling chocolate.")
    clearRows()
    local catalog = loadShopCatalog()
    if not catalog then message.Text = "Shop catalogue unavailable. Try again."; return end
    local entries = mode == "Healing" and catalog.HealingItems or catalog.Weapons
    if type(entries) ~= "table" or #entries == 0 then message.Text = "No products are configured."; return end
    for index, entry in ipairs(entries) do
        local price = tonumber(entry.Price)
        local text = price and ("BUY  •  " .. price) or "UNAVAILABLE"
        makeRow(entry.Name or entry.Id, entry.Description or (mode == "Healing" and "Match-only consumable" or "Match-only weapon"), text, function()
            if not price then message.Text = "This item is not configured."; return end
            task.spawn(function()
                local remote = remotes:FindFirstChild(mode == "Healing" and "PurchaseHealing" or "PurchaseWeapon")
                if not remote then message.Text = "Purchase service unavailable."; return end
                local ok, success, result = pcall(function() return remote:InvokeServer(entry.Id) end)
                message.Text = ok and (success and "✓ " or "• ") .. tostring(result) or "Purchase request failed."
                refreshBalance()
            end)
        end, index)
    end
end

local function refreshDefense()
    local remote = remotes:FindFirstChild("GetCraftingState")
    if not remote then message.Text = "Crafting service unavailable."; return end
    local ok, state = pcall(function() return remote:InvokeServer() end)
    if not ok or type(state) ~= "table" then message.Text = "Crafting data unavailable."; return end
    clearRows()
    local resources = state.TeamResources or {}
    balance.Text = string.format("WOOD  %d     METAL  %d     AMMO  %d", resources.Wood or 0, resources.Metal or 0, resources.AmmoBoxes or 0)
    local recipes = state.Catalog and state.Catalog.Recipes or {}
    for index, recipe in ipairs(recipes) do
        local costs = {}
        for resource, amount in pairs(recipe.Costs or {}) do table.insert(costs, resource .. " " .. tostring(amount)) end
        table.sort(costs)
        local owned = (state.CraftedDefenses or {})[recipe.Id] or 0
        local desc = (#costs > 0 and table.concat(costs, "  •  ") or "No recipe cost") .. "   |   crafted " .. tostring(owned)
        local row = makeRow(recipe.Name or recipe.Id, desc, "CRAFT", function()
            task.spawn(function()
                local remoteCraft = remotes:FindFirstChild("CraftDefense")
                local success, result = false, "Craft service unavailable"
                if remoteCraft then
                    local okCall, a, b = pcall(function() return remoteCraft:InvokeServer(recipe.Id) end)
                    if okCall then success, result = a, b else result = "Craft request failed" end
                end
                message.Text = (success and "✓ " or "• ") .. tostring(result)
                refreshDefense()
            end)
        end, index)
        local place = button(row, "Place", "PLACE", UDim2.fromOffset(96, 30), UDim2.new(1, -106, 1, -34))
        place.Position = UDim2.new(1, -106, 1, -34)
        place.Activated:Connect(function()
            selectedDefense = recipe.Id
            placeMode = true
            message.Text = "PLACEMENT MODE: tap/click inside a marked green build zone."
        end)
    end
    if #recipes == 0 then message.Text = "No defense recipes are configured."; end
end

local function nearestTownService()
    local world = workspace:FindFirstChild("ChocoChaos_Phase1")
    local town = world and world:FindFirstChild("Town")
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not town or not root then return nil end
    local nearest, nearestDistance
    for _, name in ipairs({"Healing Shop", "Gun and Weapons Shop", "Crafting Table"}) do
        local model = town:FindFirstChild(name, true)
        if model then
            local position
            if model:IsA("Model") then position = model:GetPivot().Position
            elseif model:IsA("BasePart") then position = model.Position end
            if position then
                local distance = (root.Position - position).Magnitude
                if distance <= 27 and (not nearestDistance or distance < nearestDistance) then
                    nearest, nearestDistance = name, distance
                end
            end
        end
    end
    return nearest
end

local function updateStatus()
    local cash = tonumber(player:GetAttribute("MatchCash")) or 0
    local day = tonumber(player:GetAttribute("MatchDay")) or 0
    local phase = tostring(player:GetAttribute("MatchPhase") or "LOBBY")
    if player:GetAttribute("InChocoMatch") == true and day > 0 then
        statusText.Text = string.format("DAY %d  •  %s  •  MATCH CASH %d", day, string.upper(phase), cash)
    else
        statusText.Text = "CHOCO CHAOS  •  WAITING FOR MATCH"
    end
    refreshBalance()
    local inMatch = player:GetAttribute("InChocoMatch") == true
    hotbar.Visible = inMatch
    for itemId, refs in pairs(itemButtons) do
        local count = math.max(0, tonumber(player:GetAttribute("Consumable_" .. itemId)) or 0)
        refs.Count.Text = "×" .. tostring(count)
        refs.Button.BackgroundTransparency = count > 0 and 0 or 0.38
        refs.Button.TextTransparency = count > 0 and 0 or 0.35
    end
end

local function placeAt(screenPosition)
    if not placeMode or not selectedDefense then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local guiObjects = GuiService:GetGuiObjectsAtPosition(screenPosition.X, screenPosition.Y)
    if #guiObjects > 0 then return end
    local ray = camera:ScreenPointToRay(screenPosition.X, screenPosition.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {player.Character}
    local hit = workspace:Raycast(ray.Origin, ray.Direction * 700, params)
    if not hit then return end
    local remote = remotes:FindFirstChild("PlaceDefense")
    if not remote then message.Text = "Placement service unavailable."; return end
    placeMode = false
    task.spawn(function()
        local ok, success, result = pcall(function() return remote:InvokeServer(selectedDefense, hit.Position) end)
        message.Text = ok and (success and "✓ " or "• ") .. tostring(result) or "Placement request failed."
        refreshDefense()
    end)
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        placeAt(Vector2.new(input.Position.X, input.Position.Y))
    elseif input.UserInputType == Enum.UserInputType.Touch then
        placeAt(Vector2.new(input.Position.X, input.Position.Y))
    end
end)

local currentService = nil
local lastProximityUpdate = 0
RunService.Heartbeat:Connect(function()
    local now = os.clock()
    if now - lastProximityUpdate < 0.35 then return end
    lastProximityUpdate = now
    updateStatus()
    local inMatch = player:GetAttribute("InChocoMatch") == true
    if not inMatch then
        panel.Visible = false
        hotbar.Visible = false
        placeMode = false
        currentService = nil
        return
    end
    local service = nearestTownService()
    if service ~= currentService then
        currentService = service
        if service == "Healing Shop" then showShop("Healing")
        elseif service == "Gun and Weapons Shop" then showShop("Weapons")
        elseif service == "Crafting Table" then openPanel("Defense", "DEFENSE WORKSHOP", "Craft fences, spikes and turrets with shared team resources."); refreshDefense()
        else panel.Visible = false; placeMode = false end
    elseif service == "Crafting Table" and panel.Visible and now - lastDefenseRefresh >= 1.5 then
        lastDefenseRefresh = now
        refreshDefense()
    end
end)

for _, itemId in ipairs(itemOrder) do
    player:GetAttributeChangedSignal("Consumable_" .. itemId):Connect(updateStatus)
end
for _, attribute in ipairs({"MatchCash", "MatchDay", "MatchPhase", "InChocoMatch"}) do
    player:GetAttributeChangedSignal(attribute):Connect(updateStatus)
end
updateStatus()
