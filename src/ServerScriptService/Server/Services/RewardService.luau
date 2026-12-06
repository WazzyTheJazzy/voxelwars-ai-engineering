--!strict
--[[
	RewardService
	=============
	Pays Gold and XP when a match ends, from the server's own record of it
	(MatchService PlayerState). Bots have no profile and are never paid; a
	player who quit gets nothing; bot-sourced Gold is capped per UTC day; the
	First Win bank (one charge per day, capped) adds a bonus on a win.
	The 2x Gold pass multiplies match Gold and VIP match XP, through PassService's
	helpers (off where paid random items are restricted). The bot cap counts Gold
	before the pass; the bonus, level rewards and refunds are never multiplied.
	Compute() is pure so the harness can check the numbers (C22, C44).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Progression = require(Shared:WaitForChild("Progression"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local PassService = require(Services:WaitForChild("PassService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local Participant = require(Services.Parent:WaitForChild("Participant"))

local R = Config.Meta.Rewards
local UPGRADES = Config.Meta.Upgrades

export type Input = {
	modeId: string,
	practice: boolean,
	quit: boolean,
	winner: boolean,
	counted: boolean,
	realKills: number,
	realFinalKills: number,
	botKills: number,
	matchSeconds: number,
	botGoldToday: number,
	banked: number,
	goldRushLevel: number,
	goldPassMult: number,
	xpPassMult: number,
}

export type Result = {
	gold: number,
	xp: number,
	botGold: number,
	passGold: number,
	usedBonus: boolean,
}

local RewardService = {}

function RewardService.Compute(input: Input): Result
	if input.quit or input.matchSeconds < R.MinMatchSeconds then
		return { gold = 0, xp = 0, botGold = 0, passGold = 0, usedBonus = false }
	end
	local realGold, realXp = 0, 0
	if not input.practice then
		realGold = R.ParticipationGold
			+ input.realKills * R.KillGold
			+ input.realFinalKills * R.FinalKillBonusGold
			+ (if input.counted then R.WinGold else 0)
		realXp = R.ParticipationXp
			+ input.realKills * R.KillXp
			+ (if input.counted then R.WinXp else 0)
	end
	local botGold = input.botKills * R.BotKillGold
	local botXp = input.botKills * R.BotKillXp
	if input.practice then
		botGold += R.ParticipationGold + (if input.winner then R.PracticeWinGold else 0)
		botXp += R.ParticipationXp + (if input.winner then R.PracticeWinXp else 0)
	end
	local modeMult = R.ModeMultiplier[input.modeId] or 1
	local goldMult = modeMult * (1 + UPGRADES.GoldRushPerLevel * input.goldRushLevel)
	local capLeft = math.max(0, R.BotGoldDailyCap - input.botGoldToday)
	local paidBot = math.min(math.floor(botGold * goldMult), capLeft)
	local usedBonus = input.winner and input.banked >= 1
	local baseGold = math.floor(realGold * goldMult) + paidBot
	local earnedGold = math.floor(baseGold * input.goldPassMult)
	local gold = earnedGold + (if usedBonus then R.FirstWinBonusGold else 0)
	local baseXp = math.floor(realXp * modeMult) + math.floor(botXp * modeMult)
	local xp = math.floor(baseXp * input.xpPassMult)
	return {
		gold = gold,
		xp = xp,
		botGold = paidBot,
		passGold = earnedGold - baseGold,
		usedBonus = usedBonus,
	}
end

-- True when a match pays meta rewards: every live match but a NoRewards mode's; a Studio harness match only with
-- Data.Meta.
function RewardService.MatchHasMeta(match: any): boolean
	return not match.Mode.NoRewards and (match.Source ~= "harness" or match.Data.Meta == true)
end

local function pay(
	match: any,
	player: Player,
	winnerSet: { [any]: boolean },
	practice: boolean,
	seconds: number
)
	local ps = match.PlayerStates[player]
	local profile = StatsService.Read(player)
	if not ps or not profile then
		return
	end
	local loaded = StatsService.IsLoaded(player)
	local day = Progression.Day(os.time())
	local botGoldToday = if profile.Daily.Day == day then profile.Daily.BotGold else 0
	local winner = winnerSet[player] == true
	local counted = match.WinCounted[player] == true
	local input: Input = {
		modeId = match.Mode.Id,
		practice = practice,
		quit = ps.Quit,
		winner = winner,
		counted = counted,
		realKills = ps.RealKills,
		realFinalKills = ps.RealFinalKills,
		botKills = ps.BotKills,
		matchSeconds = seconds,
		botGoldToday = botGoldToday,
		-- An unloaded profile's bank is unknown: no bonus until it loads.
		banked = if loaded then profile.WinBonus.Banked else 0,
		goldRushLevel = profile.Upgrades.GoldRush or 0,
		goldPassMult = PassService.GoldMultiplier(player),
		xpPassMult = PassService.XpMultiplier(player),
	}
	local result = RewardService.Compute(input)
	if input.quit then
		return
	end

	local ops: { StatsService.Op } = {
		{ Op = "Add", Path = "HubGold", Amount = result.gold },
		{ Op = "Add", Path = "Xp", Amount = result.xp },
		{ Op = "Add", Path = "Matches", Amount = 1 },
		{ Op = "Set", Path = "Daily.Day", Value = day },
		{ Op = "Set", Path = "Daily.BotGold", Value = botGoldToday + result.botGold },
	}
	if ps.RealFinalKills > 0 then
		table.insert(ops, { Op = "Add", Path = "FinalKills", Amount = ps.RealFinalKills })
	end
	if result.usedBonus then
		table.insert(ops, { Op = "Set", Path = "WinBonus.Banked", Value = input.banked - 1 })
	end
	local season = StatsService.CurrentSeason()
	if counted then
		local streak = profile.CurrentStreak + 1
		table.insert(ops, { Op = "Set", Path = "CurrentStreak", Value = streak })
		table.insert(ops, { Op = "Max", Path = "BestStreak", Value = streak })
		table.insert(
			ops,
			{ Op = "Season", Kind = "Max", Field = "BestStreak", Value = streak, SeasonId = season }
		)
		if match.Mode.Id == "Duels" then
			local tenths = math.max(1, math.floor(seconds * 10 + 0.5))
			table.insert(ops, { Op = "Min", Path = "FastestWin.Duels", Value = tenths })
			table.insert(ops, {
				Op = "Season",
				Kind = "Min",
				Field = "FastestDuels",
				Value = tenths,
				SeasonId = season,
			})
		end
	elseif not practice and not winner and #match.Winners > 0 then
		table.insert(ops, { Op = "Set", Path = "CurrentStreak", Value = 0 })
	end
	if ps.RealKills > 0 then
		table.insert(ops, {
			Op = "Season",
			Kind = "Add",
			Field = "Kills",
			Value = ps.RealKills,
			SeasonId = season,
		})
	end
	-- Level-up rewards for every level reached and not yet rewarded. An unloaded
	-- profile is the default (LevelRewarded 1), so it pays none; the next match
	-- after the load pays any level it crosses.
	local levelFrom = Progression.LevelFor(profile.Xp)
	local levelTo = Progression.LevelFor(profile.Xp + result.xp)
	local rewardedTo = math.max(profile.LevelRewarded, 1)
	local bonusGold, bonusGems = 0, 0
	if loaded then
		for level = rewardedTo + 1, levelTo do
			local g, gems = Progression.LevelReward(level)
			bonusGold += g
			bonusGems += gems
		end
	end
	if loaded and levelTo > rewardedTo then
		table.insert(ops, { Op = "Add", Path = "HubGold", Amount = bonusGold })
		table.insert(ops, { Op = "Add", Path = "Gems", Amount = bonusGems })
		table.insert(ops, { Op = "Max", Path = "LevelRewarded", Value = levelTo })
	end

	StatsService.Apply(player, ops, "Reward")
	local summary = {
		gold = result.gold,
		xp = result.xp,
		levelFrom = levelFrom,
		levelTo = levelTo,
		levelGold = bonusGold,
		levelGems = bonusGems,
		bonusGold = if result.usedBonus then R.FirstWinBonusGold else 0,
		passGold = result.passGold,
		matchId = match.Id,
		mode = match.Mode.Id,
		winner = winner,
		practice = practice,
	}
	StatsService.Result(player, "Reward", summary)
	MatchEvents.Fire("Reward", {
		player = player,
		matchId = match.Id,
		input = input,
		result = result,
		summary = summary,
	})
end

--[[
	MatchService.Init{OnMatchEnded} hook (the caller pcall-wraps it). Pays every
	real, present, non-quitting participant. A harness match pays only with
	Data.Meta.
]]
function RewardService.OnMatchEnded(match: any, winners: { any })
	if not RewardService.MatchHasMeta(match) then
		return
	end
	local winnerSet: { [any]: boolean } = {}
	for _, p in winners do
		winnerSet[p] = true
	end
	local practice = match.StartRealCount < 1 + Config.Bots.MinRealOpponentsForWin
	local seconds = math.max(0, (match.EndedAt or os.clock()) - match.StartedAt)
	for _, p in match.Players do
		if Participant.IsPlayer(p) and Participant.IsPresent(p) then
			pay(match, p :: Player, winnerSet, practice, seconds)
		end
	end
end

return RewardService
