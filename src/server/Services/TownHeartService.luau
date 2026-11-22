local MatchState = require(script.Parent.MatchStateService)
local Service = {}
local heartModel
local destroyed = Instance.new("BindableEvent")
Service.Destroyed = destroyed.Event

function Service.GetHealth()
	return heartModel and tonumber(heartModel:GetAttribute("Health")) or nil
end

function Service.ApplyDamage(amount, source)
	local health = Service.GetHealth()
	amount = tonumber(amount)
	if not health or not amount or amount <= 0 then return false, "Town Heart health/damage is not configured" end
	local nextHealth = math.max(0, health - amount)
	heartModel:SetAttribute("Health", nextHealth)
	heartModel:SetAttribute("LastDamageSource", tostring(source or "Unknown"))
	if nextHealth <= 0 then
		destroyed:Fire(source)
		MatchState.End("TownHeartDestroyed")
	end
	return true, nextHealth
end

function Service.Init()
	local root = workspace:WaitForChild("ChocoChaos_Phase1")
	heartModel = root:WaitForChild("Town"):WaitForChild("Town Heart")
	if Service.GetHealth() == nil then warn("[ChocoChaos] Town Heart damage disabled until approved Health/MaxHealth attributes are configured.") end
end
return Service