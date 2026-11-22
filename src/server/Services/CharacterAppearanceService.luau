local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local Data = require(script.Parent.PlayerDataService)
local Service = {}
local applying = {}

function Service.Apply(player)
	if applying[player] then return false, "Character swap already in progress" end
	local selected = player:GetAttribute("SelectedCharacter")
	if type(selected) ~= "string" or selected == "" then return false, "No character selected" end
	local folder = ServerStorage:FindFirstChild("ChocoChaosCharacterTemplates")
	local template = folder and folder:FindFirstChild(selected)
	if not template or not template:IsA("Model") then return false, "Character rig asset is unavailable" end
	local humanoid = template:FindFirstChildOfClass("Humanoid")
	local root = template:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then return false, "Character template must be a rigged Humanoid model" end
	local old = player.Character
	if not old then return false, "Player character is not ready" end
	applying[player] = true
	local clone = template:Clone()
	clone.Name = player.Name
	clone:SetAttribute("ChocoChaosCustomCharacter", true)
	clone.PrimaryPart = clone:FindFirstChild("HumanoidRootPart")
	clone:PivotTo(old:GetPivot())
	clone.Parent = workspace
	player.Character = clone
	if old and old.Parent then old:Destroy() end
	applying[player] = nil
	return true
end

function Service.Init()
	local function connect(player)
		local function applyOwned()
			if player:GetAttribute("SelectedCharacter") or not player:GetAttribute("ProfileLoaded") then return end
			local profile = Data.GetProfile(player)
			local firstOwned = profile and profile.PurchasedCharacters[1]
			if firstOwned then player:SetAttribute("SelectedCharacter", firstOwned); task.defer(Service.Apply, player) end
		end
		player:GetAttributeChangedSignal("ProfileLoaded"):Connect(applyOwned)
		player.CharacterAdded:Connect(function(character)
			if character:GetAttribute("ChocoChaosCustomCharacter") then return end
			task.defer(function() Service.Apply(player) end)
		end)
		task.defer(applyOwned)
	end
	Players.PlayerAdded:Connect(connect)
	for _, player in ipairs(Players:GetPlayers()) do connect(player) end
end
return Service