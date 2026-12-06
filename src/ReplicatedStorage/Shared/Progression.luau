--!strict
--[[
	Progression
	===========
	Pure account-level and Index math shared by server and client. The XP to go
	from level n to n + 1 is XpBase + XpStep * (n - 1); total XP is never reset.
]]

local MetaConfig = require(script.Parent:WaitForChild("MetaConfig"))

local P = MetaConfig.Progression

local Progression = {}

function Progression.XpForNext(level: number): number
	return P.XpBase + P.XpStep * (math.max(1, level) - 1)
end

-- Returns level, XP into that level, XP needed for the next level.
function Progression.FromXp(totalXp: number): (number, number, number)
	local xp = if totalXp == totalXp then math.max(0, math.floor(totalXp)) else 0
	local level = 1
	while level < P.MaxLevel do
		local need = Progression.XpForNext(level)
		if xp < need then
			return level, xp, need
		end
		xp -= need
		level += 1
	end
	return P.MaxLevel, 0, 0
end

function Progression.LevelFor(totalXp: number): number
	local level = Progression.FromXp(totalXp)
	return level
end

-- Gold and Gems granted on reaching `level` (level >= 2).
function Progression.LevelReward(level: number): (number, number)
	local gems = P.LevelUpGems
	if P.MilestoneEvery > 0 and level % P.MilestoneEvery == 0 then
		gems += P.MilestoneGems
	end
	return P.LevelUpGold, gems
end

-- Index tier thresholds for a page of `total` entries: tier 1 = half (rounded up), tier 2 = all.
function Progression.IndexThreshold(total: number, tier: number): number
	if tier <= 1 then
		return math.ceil(total * 0.5)
	end
	return total
end

-- Season number for a unix time (1-based, SeasonDays long, from Store.EpochMonday).
function Progression.SeasonAt(unixTime: number): number
	local length = MetaConfig.Leaderboards.SeasonDays * 86400
	return math.max(1, (unixTime - MetaConfig.Store.EpochMonday) // length + 1)
end

function Progression.SeasonEndsAt(season: number): number
	local length = MetaConfig.Leaderboards.SeasonDays * 86400
	return MetaConfig.Store.EpochMonday + season * length
end

function Progression.WeekAt(unixTime: number): number
	return math.max(0, (unixTime - MetaConfig.Store.EpochMonday) // MetaConfig.Store.WeekSeconds)
end

function Progression.Day(unixTime: number): number
	return unixTime // 86400
end

return Progression
