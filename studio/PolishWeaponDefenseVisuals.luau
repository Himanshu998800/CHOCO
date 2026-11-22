-- CHOCO CHAOS — fictional weapon prop and defense visual upgrade.
-- Run in Roblox Studio Edit mode AFTER GenerateWeaponDefenseTemplates.luau.
-- These are stylized, non-functional game props, not replicas of real firearms.
-- No operating mechanisms, firing behavior, damage, range, or economy values are added.
-- Only CHOCO-generated templates are changed; custom models are preserved.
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

local function part(parent, name, size, cf, color, material, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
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
    return p
end

local function weld(host, item)
    local joint = Instance.new("WeldConstraint")
    joint.Part0 = host
    joint.Part1 = item
    joint.Parent = item
end

local function attached(parent, host, name, size, offset, color, material, shape)
    local item = part(parent, name, size, host.CFrame * CFrame.new(offset), color, material, shape)
    weld(host, item)
    return item
end

local palettes = {
    DesertEagle = {Color3.fromRGB(70, 76, 86), Color3.fromRGB(191, 150, 88), Color3.fromRGB(255, 208, 126)},
    Revolver = {Color3.fromRGB(75, 54, 48), Color3.fromRGB(171, 111, 73), Color3.fromRGB(248, 190, 113)},
    SemiAutomaticPistol = {Color3.fromRGB(66, 82, 91), Color3.fromRGB(127, 156, 153), Color3.fromRGB(191, 231, 216)},
    PumpShotgun = {Color3.fromRGB(92, 60, 43), Color3.fromRGB(174, 124, 78), Color3.fromRGB(251, 203, 131)},
    BarrelShotgun = {Color3.fromRGB(75, 55, 48), Color3.fromRGB(188, 139, 87), Color3.fromRGB(248, 205, 143)},
    sk12 = {Color3.fromRGB(77, 65, 55), Color3.fromRGB(172, 126, 82), Color3.fromRGB(255, 206, 132)},
    ump = {Color3.fromRGB(56, 72, 75), Color3.fromRGB(105, 151, 146), Color3.fromRGB(175, 223, 209)},
    m416 = {Color3.fromRGB(67, 76, 68), Color3.fromRGB(145, 151, 111), Color3.fromRGB(226, 210, 154)},
    akm = {Color3.fromRGB(76, 59, 46), Color3.fromRGB(165, 111, 71), Color3.fromRGB(241, 187, 118)},
    p90 = {Color3.fromRGB(60, 68, 88), Color3.fromRGB(123, 140, 177), Color3.fromRGB(202, 215, 255)},
    minimum = {Color3.fromRGB(74, 64, 84), Color3.fromRGB(155, 113, 174), Color3.fromRGB(233, 190, 255)},
    laserGun = {Color3.fromRGB(46, 69, 83), Color3.fromRGB(82, 166, 174), Color3.fromRGB(130, 255, 232)},
    rocketLauncher = {Color3.fromRGB(70, 79, 72), Color3.fromRGB(138, 154, 115), Color3.fromRGB(255, 205, 121)},
    grenadeLaucher = {Color3.fromRGB(77, 68, 59), Color3.fromRGB(164, 125, 89), Color3.fromRGB(255, 211, 150)},
}
local fallback = {Color3.fromRGB(73, 48, 42), Color3.fromRGB(177, 119, 72), Color3.fromRGB(255, 215, 149)}

local weaponFolder = ServerStorage:FindFirstChild("ChocoChaosWeaponTools")
local weaponsPolished = 0
if weaponFolder then
    for _, tool in ipairs(weaponFolder:GetChildren()) do
        if tool:IsA("Tool") and tool:GetAttribute("ChocoChaosGeneratedTemplate") == true then
            local handle = tool:FindFirstChild("Handle")
            if handle and handle:IsA("BasePart") then
                local details = folder(tool, "ChocoChaosWeaponVisualUpgrade")
                clear(details)
                local palette = palettes[tool.Name] or fallback
                local shell, trim, glow = palette[1], palette[2], palette[3]
                local isBlade = tool.Name == "Knife" or tool.Name == "Sword"

                -- Decorative side armour and an enamel center badge; these are visual panels only.
                attached(details, handle, "Left Sculpted Side Panel", Vector3.new(1.28, .13, 1.75),
                    Vector3.new(-.48, .22, -.95), shell, Enum.Material.Metal)
                attached(details, handle, "Right Sculpted Side Panel", Vector3.new(1.28, .13, 1.75),
                    Vector3.new(.48, .22, -.95), shell, Enum.Material.Metal)
                attached(details, handle, "Raised Enamel Crest", Vector3.new(.46, .12, .62),
                    Vector3.new(0, .67, -1.0), trim, Enum.Material.Metal, Enum.PartType.Ball)

                -- Soft grip ribs add a crafted, tactile finish without changing the handle.
                for rib = 1, 5 do
                    attached(details, handle, "Grip Texture Rib " .. rib, Vector3.new(.94, .1, .12),
                        Vector3.new(0, -.52 + rib * .15, -.1), trim, Enum.Material.Rubber)
                end
                for side = -1, 1, 2 do
                    attached(details, handle, "Decorative Brass Rivet " .. side, Vector3.new(.16, .16, .16),
                        Vector3.new(side * .59, .3, -1.0), glow, Enum.Material.Metal, Enum.PartType.Ball)
                end

                if not isBlade then
                    -- Fictional energy-cell styling deliberately avoids real firearm mechanisms.
                    local cell = attached(details, handle, "Sealed Cocoa Energy Cell", Vector3.new(.48, .48, .95),
                        Vector3.new(0, -.62, -1.15), shell, Enum.Material.Metal)
                    attached(details, handle, "Energy Cell Window", Vector3.new(.28, .08, .56),
                        Vector3.new(0, -.62, -1.15), glow, Enum.Material.Neon)
                    attached(details, handle, "Decorative Top Spine", Vector3.new(.36, .16, 1.35),
                        Vector3.new(0, .68, -1.4), trim, Enum.Material.Metal)
                    for index = 1, 3 do
                        attached(details, handle, "Status Light " .. index, Vector3.new(.13, .13, .13),
                            Vector3.new((index - 2) * .23, .52, -1.2), glow, Enum.Material.Neon, Enum.PartType.Ball)
                    end
                    -- Rounded cocoa muzzle collar is an ornamental cap, not a functional barrel part.
                    attached(details, handle, "Rounded Cocoa Muzzle Collar", Vector3.new(.78, .78, .22),
                        Vector3.new(0, .2, -3.62), trim, Enum.Material.Metal, Enum.PartType.Cylinder)
                else
                    attached(details, handle, "Blade Guard Inlay", Vector3.new(1.0, .12, .22),
                        Vector3.new(0, .35, -.65), glow, Enum.Material.Metal)
                    attached(details, handle, "Pommel Emblem", Vector3.new(.3, .3, .3),
                        Vector3.new(0, 0, .78), glow, Enum.Material.Neon, Enum.PartType.Ball)
                end

                tool:SetAttribute("ChocoChaosVisualPolished", true)
                tool:SetAttribute("FictionalNonFunctionalProp", true)
                weaponsPolished += 1
            end
        end
    end
end

local function anchoredDecoration(parent, name, size, cf, color, material, shape)
    local item = part(parent, name, size, cf, color, material, shape)
    item.Anchored = true
    return item
end

local defenseFolder = ServerStorage:FindFirstChild("ChocoChaosDefenseTemplates")
local defensesPolished = 0
if defenseFolder then
    for _, model in ipairs(defenseFolder:GetChildren()) do
        if model:IsA("Model") and model:GetAttribute("ChocoChaosGeneratedTemplate") == true then
            local base = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
            if base then
                local details = folder(model, "ChocoChaosDefenseVisualUpgrade")
                clear(details)
                local dark = Color3.fromRGB(47, 34, 32)
                local brass = Color3.fromRGB(205, 158, 86)
                local glow = Color3.fromRGB(255, 202, 119)
                local boxCf, boxSize = model:GetBoundingBox()
                local center = boxCf.Position
                if string.find(model.Name, "Turret") then
                    for side = -1, 1, 2 do
                        local plate = anchoredDecoration(details, "Layered Turret Side Armour " .. side,
                            Vector3.new(1.0, 2.7, 3.8),
                            CFrame.new(center.X + side * (boxSize.X / 2 + .28), center.Y + .4, center.Z),
                            dark, Enum.Material.Metal)
                        local trim = anchoredDecoration(details, "Turret Armour Brass Edge " .. side,
                            Vector3.new(1.05, .16, 3.9),
                            plate.CFrame * CFrame.new(0, 1.1, 0), brass, Enum.Material.Metal)
                    end
                    local core = anchoredDecoration(details, "Turret Energy Core Housing",
                        Vector3.new(2.2, 2.2, 2.2), CFrame.new(center.X, center.Y + boxSize.Y / 2 + .7, center.Z),
                        dark, Enum.Material.Metal, Enum.PartType.Ball)
                    anchoredDecoration(details, "Turret Core Glow",
                        Vector3.new(1.2, 1.2, 1.2), core.CFrame, glow, Enum.Material.Neon, Enum.PartType.Ball)
                    for side = -1, 1, 2 do
                        anchoredDecoration(details, "Turret Base Foot " .. side,
                            Vector3.new(1.3, .55, 2.0),
                            CFrame.new(center.X + side * 2.6, center.Y - boxSize.Y / 2 + .3, center.Z + 1.4),
                            brass, Enum.Material.Metal)
                    end
                else
                    for side = -1, 1, 2 do
                        anchoredDecoration(details, "Defense Reinforced Corner Cap " .. side,
                            Vector3.new(.45, .45, .45),
                            CFrame.new(center.X + side * boxSize.X / 2, center.Y + .2, center.Z),
                            brass, Enum.Material.Metal, Enum.PartType.Ball)
                    end
                end
                model:SetAttribute("ChocoChaosVisualPolished", true)
                defensesPolished += 1
            end
        end
    end
end

print(string.format(
    "[ChocoChaos] Fictional prop visual upgrade complete: %d generated weapons and %d generated defenses. No functional weapon behavior or balance values added.",
    weaponsPolished, defensesPolished
))
