local Leaderboards = require(script.Parent.LeaderboardService)
local Service = {}

function Service.RecordDaysSurvived(player, day)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false end
	return Leaderboards.Record(player, "DaysSurvived", day, "best")
end

function Service.RecordZombieKill(player, count)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false end
	return Leaderboards.Record(player, "ZombiesKilled", count or 1, "total")
end

function Service.RecordChocoCoinsEarned(player, amount)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false end
	return Leaderboards.Record(player, "ChocoCoinsEarned", amount, "total")
end

return Service