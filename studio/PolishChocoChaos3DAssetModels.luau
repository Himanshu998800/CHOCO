-- CHOCO CHAOS — final visual polish for generated 3D creature and chocolate assets.
-- Run in Roblox Studio Edit mode AFTER the creature and chocolate generators.
-- Only generated assets are touched. Custom models are deliberately preserved.
-- This pass changes visuals only; no combat, physics balance, economy, or gameplay attributes.
local ServerStorage = game:GetService("ServerStorage")

local function folder(parent, name)
    local found = parent:FindFirstChild(name)
    if found and found:IsA("Folder") then return found end
    if found then found:Destroy() end
    local created = Instance.new("Folder")
    created.Name = name
    created.Parent = parent
    return created
end

local function clear(target)
    for _, child in ipairs(target:GetChildren()) do child:Destroy() end
end

local function anchoredPart(parent, name, size, cf, color, material, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    if shape then p.Shape = shape end
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

local function weldedPart(parent, host, name, size, offset, color, material, shape, scale)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size * scale
    p.CFrame = host.CFrame * CFrame.new(offset * scale)
    p.Anchored = false
    p.Massless = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    if shape then p.Shape = shape end
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = host
    weld.Part1 = p
    weld.Parent = p
    return p
end

local rigFolders = {
    "ChocoChaosZombieTemplates",
    "ChocoChaosBossTemplates",
    "ChocoChaosCharacterTemplates",
    "ChocoChaosCustomerTemplates",
}
local rigsPolished = 0
for _, folderName in ipairs(rigFolders) do
    local source = ServerStorage:FindFirstChild(folderName)
    if source then
        for _, model in ipairs(source:GetChildren()) do
            if model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedRig") == true then
                local torso = model:FindFirstChild("Torso")
                if torso and torso:IsA("BasePart") then
                    local details = folder(model, "ChocoChaosVisualPolish")
                    clear(details)
                    local scale = model:GetAttribute("ChocoChaosRigScale") or 1
                    local accent = Color3.fromRGB(214, 169, 91)
                    local dark = Color3.fromRGB(55, 34, 31)
                    local glow = Color3.fromRGB(255, 218, 148)

                    -- Three overlapping chest layers create a sculpted armor profile.
                    for layer = 1, 3 do
                        weldedPart(details, torso, "Layered Cocoa Breastplate " .. layer,
                            Vector3.new(1.35 - layer * .12, .22, .18),
                            Vector3.new(0, .5 - layer * .34, -.59),
                            layer == 2 and accent or dark, Enum.Material.Metal, nil, scale)
                    end
                    weldedPart(details, torso, "Raised Heart Emblem",
                        Vector3.new(.42, .42, .18), Vector3.new(0, .1, -.76),
                        glow, Enum.Material.Neon, Enum.PartType.Ball, scale)
                    weldedPart(details, torso, "Lower Armor Belt",
                        Vector3.new(1.75, .2, 1.08), Vector3.new(0, -.82, 0),
                        dark, Enum.Material.Metal, nil, scale)

                    for side = -1, 1, 2 do
                        local arm = model:FindFirstChild(side < 0 and "Left Arm" or "Right Arm")
                        local leg = model:FindFirstChild(side < 0 and "Left Leg" or "Right Leg")
                        if arm and arm:IsA("BasePart") then
                            weldedPart(details, arm, "Layered Arm Bracer " .. side,
                                Vector3.new(1.08, .34, 1.08), Vector3.new(0, -.48, 0),
                                accent, Enum.Material.Metal, nil, scale)
                            weldedPart(details, arm, "Bracer Rivet " .. side,
                                Vector3.new(.22, .22, .22), Vector3.new(0, -.48, -.56),
                                glow, Enum.Material.Neon, Enum.PartType.Ball, scale)
                        end
                        if leg and leg:IsA("BasePart") then
                            weldedPart(details, leg, "Shin Guard " .. side,
                                Vector3.new(.82, .72, .2), Vector3.new(0, -.18, -.54),
                                dark, Enum.Material.Slate, nil, scale)
                            weldedPart(details, leg, "Shin Guard Crest " .. side,
                                Vector3.new(.32, .32, .14), Vector3.new(0, -.18, -.67),
                                accent, Enum.Material.Metal, Enum.PartType.Ball, scale)
                        end
                    end

                    local head = model:FindFirstChild("Head")
                    if head and head:IsA("BasePart") then
                        for side = -1, 1, 2 do
                            weldedPart(details, head, "Temple Candy Stud " .. side,
                                Vector3.new(.2, .2, .2), Vector3.new(side * .82, .05, -.34),
                                glow, Enum.Material.Neon, Enum.PartType.Ball, scale)
                        end
                    end

                    if model:GetAttribute("RigCategory") == "Boss" then
                        for side = -1, 1, 2 do
                            weldedPart(details, torso, "Boss Layered Shoulder Crest " .. side,
                                Vector3.new(1.3, .48, 1.25), Vector3.new(side * 1.02, .66, 0),
                                accent, Enum.Material.Metal, Enum.PartType.Ball, scale)
                        end
                        weldedPart(details, torso, "Boss Chest Core Frame",
                            Vector3.new(.9, 1.0, .2), Vector3.new(0, .12, -.78),
                            dark, Enum.Material.Metal, nil, scale)
                    end
                    model:SetAttribute("ChocoChaosVisualPolished", true)
                    rigsPolished += 1
                end
            end
        end
    end
end

local catalog = ServerStorage:FindFirstChild("ChocoChaosChocolateCatalog")
local chocolatesPolished = 0
if catalog then
    for _, model in ipairs(catalog:GetChildren()) do
        if model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedChocolate") == true then
            local details = folder(model, "ChocoChaosPresentationPolish")
            clear(details)
            local boxCf, boxSize = model:GetBoundingBox()
            local center = boxCf.Position
            local width = math.clamp(boxSize.X + .8, 3.2, 5.8)
            local depth = math.clamp(boxSize.Z + .8, 3.0, 5.4)
            local bottomY = center.Y - boxSize.Y / 2
            local trayY = bottomY - .13
            local trayColor = Color3.fromRGB(83, 49, 39)
            local gold = Color3.fromRGB(224, 177, 91)
            anchoredPart(details, "Polished Cocoa Display Tray",
                Vector3.new(width, .22, depth), CFrame.new(center.X, trayY, center.Z),
                trayColor, Enum.Material.WoodPlanks)
            for _, side in ipairs({-1, 1}) do
                anchoredPart(details, "Gold Tray Edge X " .. side,
                    Vector3.new(.12, .18, depth), CFrame.new(center.X + side * width / 2, trayY + .13, center.Z),
                    gold, Enum.Material.Metal)
                anchoredPart(details, "Gold Tray Edge Z " .. side,
                    Vector3.new(width, .18, .12), CFrame.new(center.X, trayY + .13, center.Z + side * depth / 2),
                    gold, Enum.Material.Metal)
            end
            for _, xSide in ipairs({-1, 1}) do
                for _, zSide in ipairs({-1, 1}) do
                    anchoredPart(details, "Tray Corner Bonbon Stud",
                        Vector3.new(.28, .16, .28),
                        CFrame.new(center.X + xSide * (width / 2 - .25), trayY + .22, center.Z + zSide * (depth / 2 - .25)),
                        Color3.fromRGB(255, 218, 148), Enum.Material.Neon, Enum.PartType.Ball)
                end
            end
            local plaque = anchoredPart(details, "Chocolate Display Name Plaque",
                Vector3.new(math.min(width - .3, 4.8), .12, .55),
                CFrame.new(center.X, trayY + .2, center.Z + depth / 2 + .38),
                trayColor, Enum.Material.WoodPlanks)
            local surface = Instance.new("SurfaceGui")
            surface.Face = Enum.NormalId.Top
            surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
            surface.PixelsPerStud = 45
            surface.Parent = plaque
            local label = Instance.new("TextLabel")
            label.Size = UDim2.fromScale(1, 1)
            label.BackgroundTransparency = 1
            label.Text = tostring(model:GetAttribute("DisplayName") or model.Name)
            label.TextColor3 = Color3.fromRGB(255, 224, 169)
            label.Font = Enum.Font.GothamBold
            label.TextScaled = true
            label.Parent = surface
            model:SetAttribute("ChocoChaosVisualPolished", true)
            chocolatesPolished += 1
        end
    end
end

print(string.format(
    "[ChocoChaos] 3D visual polish complete: %d generated rigs and %d generated chocolate models. Custom models preserved; gameplay values unchanged.",
    rigsPolished, chocolatesPolished
))
