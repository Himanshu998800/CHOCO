-- CHOCO CHAOS: assign visual animation profiles to generated zombie and boss rigs.
-- Run in Studio Edit mode after GenerateCreatureRigTemplates.luau.
-- This script never changes combat stats, rig scale, health, or wave configuration.

local ServerStorage = game:GetService("ServerStorage")
local assignments = {
	Runner = {"runner", "sprinter", "speed"},
	Heavy = {"heavy", "brute", "giant", "mammoth", "rhino", "golem"},
	Crawler = {"crawler", "spider", "kraken"},
	Exploder = {"exploder", "blaster", "bomb", "volatile"},
	Boss = {"boss", "dragon", "hydra", "king", "queen", "titan", "mummy lord"},
}

local function chooseProfile(name, isBoss)
	local lowered = string.lower(name)
	if isBoss then return "Boss" end
	for profile, terms in pairs(assignments) do
		if profile ~= "Boss" then
			for _, term in ipairs(terms) do
				if string.find(lowered, term, 1, true) then return profile end
			end
		end
	end
	return "Walker"
end

local function configure(folderName, isBoss)
	local folder = ServerStorage:FindFirstChild(folderName)
	if not folder then warn("[CHOCO] Missing template folder:", folderName); return 0 end
	local count = 0
	for _, model in ipairs(folder:GetChildren()) do
		if model:IsA("Model") then
			local profile = chooseProfile(model.Name, isBoss)
			model:SetAttribute("ChocoAnimationProfile", profile)
			model:SetAttribute("ChocoSpawnEffect", profile == "Exploder" and "CocoaBurst" or (profile == "Boss" and "Portal" or "Standard"))
			model:SetAttribute("ChocoSoundProfile", profile)
			-- Only ordinary rig profiles are eligible. Bosses, Exploders and
			-- anything explicitly marked CaptureImmune remain excluded.
			local captureProfile = profile == "Walker" or profile == "Runner" or profile == "Heavy" or profile == "Crawler"
			model:SetAttribute("VacuumCaptureAllowed", not isBoss and captureProfile and model:GetAttribute("CaptureImmune") ~= true)
			model:SetAttribute("CaptureTemplateName", model.Name)
			count += 1
		end
	end
	return count
end

local zombies = configure("ChocoChaosZombieTemplates", false)
local bosses = configure("ChocoChaosBossTemplates", true)
print(string.format("[CHOCO] Assigned visual profiles to %d zombie and %d boss templates. No combat stats changed.", zombies, bosses))
