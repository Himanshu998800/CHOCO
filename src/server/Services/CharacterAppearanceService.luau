local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local Data = require(script.Parent.PlayerDataService)
local Service = {}
local applying = {}

function Service.Apply(player)
	if not player or not player:IsA("Player") or player.Parent ~= Players then
		return false, "Player is not connected"
	end
	if applying[player] then return false, "Character swap already in progress" end
	local selected = player:GetAttribute("SelectedCharacter")
	if type(selected) ~= "string" or selected == "" or not Data.OwnsCharacter(player, selected) then
		return false, "No owned character selected"
	end
	local folder = ServerStorage:FindFirstChild("ChocoChaosCharacterTemplates")
	local template = folder and folder:FindFirstChild(selected)
	if not template or not template:IsA("Model") then return false, "Character rig asset is unavailable" end
	local humanoid = template:FindFirstChildOfClass("Humanoid")
	local root = template:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or not root:IsA("BasePart") then
		return false, "Character template must be a rigged Humanoid model"
	end
	local old = player.Character
	if not old or not old.Parent then return false, "Player character is not ready" end

	applying[player] = true
	local clone
	local ok, err = pcall(function()
		clone = template:Clone()
		if not clone or not clone:IsA("Model") then error("Character template could not be cloned") end
		local cloneRoot = clone:FindFirstChild("HumanoidRootPart")
		if not cloneRoot or not cloneRoot:IsA("BasePart") or not clone:FindFirstChildOfClass("Humanoid") then
			error("Cloned character rig is incomplete")
		end
		clone.Name = player.Name
		clone:SetAttribute("ChocoChaosCustomCharacter", true)
		clone.PrimaryPart = cloneRoot
		clone:PivotTo(old:GetPivot())
		clone.Parent = workspace
		player.Character = clone
	end)
	applying[player] = nil

	if not ok then
		if clone and clone.Parent then clone:Destroy() end
		warn("[ChocoChaos] Character appearance swap failed:", player.UserId, err)
		return false, "Character appearance could not be applied"
	end
	if old.Parent then old:Destroy() end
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