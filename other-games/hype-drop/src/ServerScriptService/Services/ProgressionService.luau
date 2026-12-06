--!strict
-- ProgressionService: everything a player spends or unlocks (architecture.md revision 2 A:415-432 and
-- the Data Flow A:584-631). It handles Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow and
-- Boost_Use, pays fan mail on join and the Gig Days streak on the day's first headline, unlocks glows
-- (boss clears, streak days, venues, passes), runs the play-time clock, and publishes the
-- progression attributes with the VenueReady edge and the CapReached check.
--
-- Every handler runs, failing silently: RateLimiter.allow -> types (typeof, whole, finite) -> range
-- -> BoothIndex > 0 (Gear_Buy, Venue_Book, Boost_Use: gameplay needs a booth; a setting or a glow
-- does not) -> PlayerData.canWrite -> state -> one PlayerData.update -> publish. The client sends
-- indices into Content tables only; the server reads every price, level, cap and reward from
-- Balance, Content and RhythmMath.
-- Gear_Buy: venue >= row.venueMin, level < the venue's levelCap, cheers >= gearCost(row, level);
-- then cheers - cost, gear + 1 and tutorial 2 -> 3 in one update. A first level lands on the next
-- downbeat (StageService.applyGear with SpawnBeat; GearLanded when it has landed); a later level
-- raises the model's Level. Venue_Book: RhythmMath.venueReady; venue + 1 and the venue glows in one
-- update; nothing resets; the backdrop swaps at the end of the current track, in a Gap the coming
-- track's (StageService.applyVenue with SetService.lastClosingBeat(); SetService's track end lands
-- it and lengthens that Gap for Showtime's Venue Unlock).
-- Boost_Use: a token is spent only when the boost can act: a Hype Shot needs a free meter
-- (RhythmService.canUseHypeShot), a Crowd Push needs the headline not armed.
-- publish: VenueReady false -> true sends one VenueReady toast (a = the venue that wants you) and the
-- Analytics VenueReady event once per venue per session; CapReached logs once per venue per session
-- when every unlocked gear is at the venue's cap. Writes tutorialStep 2 -> 3 (Tutorial.DoneStep).
-- Sole writer of the player attributes Fans, VenueIndex (and leaderstats.Venue), LevelCap,
-- VenueReady, Gear_<id>, GlowSelected, Glow_<id>, StreakDays, Set_<key>, HypeShots and CrowdPushes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local Analytics = require(script.Parent.Analytics)
local MonetizationService = require(script.Parent.MonetizationService)
local PlayerData = require(script.Parent.PlayerData)
local RateLimiter = require(script.Parent.RateLimiter)
local RhythmService = require(script.Parent.RhythmService)
local SetService = require(script.Parent.SetService)
local StageService = require(script.Parent.StageService)

type Profile = PlayerData.Profile
type GearRow = Content.Gear
type GlowRow = Content.Glow

type Session = {
	stampedAt: number, -- os.clock() up to which this session's play time is in stats.playSeconds
	readyNotified: { [number]: boolean }, -- venues whose VenueReady toast and event went out
	capLogged: { [number]: boolean }, -- venues whose CapReached event went out
}

local Attr = Content.Attributes
local Steps = Content.TutorialSteps

local REMOTE_GEAR_BUY = "Gear_Buy"
local REMOTE_VENUE_BOOK = "Venue_Book"
local REMOTE_SETTINGS_SET = "Settings_Set"
local REMOTE_STYLE_SELECT_GLOW = "Style_SelectGlow"
local REMOTE_BOOST_USE = "Boost_Use"
local BOOST_HYPE_SHOT = "hypeshot" -- Content.Boosts ids
local BOOST_CROWD_PUSH = "crowdpush"
local AUDIO_OFFSET_KEY = "audioOffset" -- the setting whose changes log CalibrationApplied
local PASS_DOUBLE_CHEERS = "DoubleCheers" -- the Products.Passes key RhythmMath's pass mult follows
local GLOW_FREE = "free" -- Content.Glows unlockKind values
local GLOW_BOSS = "boss"
local GLOW_STREAK = "streak"
local GLOW_VENUE = "venue"
local GLOW_PASS = "pass"
local FIRST_VENUE = 1
local NO_BEAT = -1
local NO_GEAR = 0 -- Gear_<id> of a piece not owned
local MESSAGE_GEAR_LANDED = "GearLanded"
local MESSAGE_VENUE_READY = "VenueReady"
local MESSAGE_VENUE_BOOKED = "VenueBooked"
local MESSAGE_SHOUT_VENUE = "ShoutVenue"
local MESSAGE_FAN_MAIL = "FanMail"
local MESSAGE_STREAK_DAY = "StreakDay"
local MESSAGE_GLOW_UNLOCKED = "GlowUnlocked"
local MESSAGE_REQUEST_TRACK = "RequestTrack"
local DEV_CHEERS = "Cheers"
local DEV_FANS = "Fans"
local DEV_GEAR = "Gear"
local DEV_VENUE = "Venue"

-- The player attribute of each Content.Boosts field (Data Flow A:619).
local BOOST_ATTRIBUTES: { [string]: string } = table.freeze({
	hypeShots = Attr.HypeShots,
	crowdPushes = Attr.CrowdPushes,
})

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("ProgressionService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Gear_Buy = remoteEvent(REMOTE_GEAR_BUY),
	Venue_Book = remoteEvent(REMOTE_VENUE_BOOK),
	Settings_Set = remoteEvent(REMOTE_SETTINGS_SET),
	Style_SelectGlow = remoteEvent(REMOTE_STYLE_SELECT_GLOW),
	Boost_Use = remoteEvent(REMOTE_BOOST_USE),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local ProgressionService = {}

local _initialized = false
local _sessions: { [Player]: Session } = {}
local _stampAccumulator = 0 -- seconds since the last periodic stamp (onHeartbeat)

-- Helpers ----------------------------------------------------------------------------------------------

local function isWhole(value: unknown): boolean
	return typeof(value) == "number"
		and value == value
		and math.abs(value :: number) ~= math.huge
		and (value :: number) % 1 == 0
end

-- A whole number in 1..count (an index into a Content table).
local function isIndex(value: unknown, count: number): boolean
	return isWhole(value) and (value :: number) >= 1 and (value :: number) <= count
end

local function setIfChanged(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function notify(player: Player, messageId: string, a: number?, b: number?, c: number?)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex, a, b, c)
	end
end

local function notifyGlows(player: Player, glowIds: { string })
	for _, glowId in glowIds do
		notify(player, MESSAGE_GLOW_UNLOCKED, Content.GlowIndex[glowId])
	end
end

local function setLeaderVenue(player: Player, venue: number)
	local folder = player:FindFirstChild(Attr.LeaderstatsFolder)
	local stat = if folder then folder:FindFirstChild(Attr.LeaderVenue) else nil
	if stat and stat:IsA("IntValue") and stat.Value ~= venue then
		stat.Value = venue
	end
end

-- Seconds played in all, this session included (the Analytics value of VenueReady, VenueBooked and
-- CapReached): the stamped total plus the seconds since this session's last stamp.
local function playSeconds(player: Player, profile: Profile): number
	local session = _sessions[player]
	local unstamped = if session then math.floor(os.clock() - session.stampedAt) else 0
	return profile.stats.playSeconds + unstamped
end

-- One update: lastSeen = now, and the whole seconds played since the last stamp join
-- stats.playSeconds (the fraction waits for the next stamp). It runs every Data.AutosaveSeconds and
-- on leave, so every autosave carries a fresh stamp: a crash, or a shutdown whose release starts
-- before PlayerRemoving, loses at most one interval, and fan mail never pays for time played.
local function stamp(player: Player, session: Session)
	local played = math.floor(os.clock() - session.stampedAt)
	local now = os.time()
	local ok = PlayerData.update(player, function(draft: Profile)
		draft.lastSeen = now
		draft.stats.playSeconds += played
	end)
	if ok then
		session.stampedAt += played
	end
end

-- The periodic stamp for every loaded session (init connects it to Heartbeat).
local function onHeartbeat(dt: number)
	_stampAccumulator += dt
	if _stampAccumulator < Balance.Data.AutosaveSeconds then
		return
	end
	_stampAccumulator = 0
	for player, session in _sessions do
		if player.Parent == Players and PlayerData.canWrite(player) then
			stamp(player, session)
		end
	end
end

local function passKeyOf(row: GlowRow): string?
	local value = row.unlockValue
	if row.unlockKind == GLOW_PASS and type(value) == "string" then
		return value
	end
	return nil
end

local function ownsGlow(player: Player, profile: Profile, row: GlowRow): boolean
	if profile.glowsOwned[row.id] == true then
		return true
	end
	local passKey = passKeyOf(row)
	return passKey ~= nil and MonetizationService.ownsPass(player, passKey)
end

-- Inside a mutator: every glow whose condition the draft now meets joins glowsOwned; their ids go
-- into unlocked.
local function unlockGlows(player: Player, draft: Profile, unlocked: { string })
	for _, row in Content.Glows do
		if draft.glowsOwned[row.id] ~= true then
			local value = row.unlockValue
			local kind = row.unlockKind
			local earned = (kind == GLOW_FREE)
				or (kind == GLOW_BOSS and type(value) == "number" and draft.stats.bossClears >= value)
				or (kind == GLOW_STREAK and type(value) == "number" and draft.streak.days >= value)
				or (kind == GLOW_VENUE and type(value) == "number" and draft.venue >= value)
				or (
					kind == GLOW_PASS
					and type(value) == "string"
					and MonetizationService.ownsPass(player, value)
				)
			if earned then
				draft.glowsOwned[row.id] = true
				table.insert(unlocked, row.id)
			end
		end
	end
end

local function perHitBase(player: Player, profile: Profile): number
	local venueRow = Content.Venues[profile.venue]
	local doubleCheers = MonetizationService.ownsPass(player, PASS_DOUBLE_CHEERS)
	return RhythmMath.perHitBase(RhythmMath.sums(profile.gear), venueRow, doubleCheers, false)
end

-- Every unlocked gear row is at the venue's level cap.
local function atCap(profile: Profile): boolean
	local cap = Content.Venues[profile.venue].levelCap
	for _, row in Content.Gear do
		if row.venueMin <= profile.venue and (profile.gear[row.id] or NO_GEAR) < cap then
			return false
		end
	end
	return true
end

local function totalLevels(gear: { [string]: number }): number
	local total = 0
	for _, row in Content.Gear do
		total += gear[row.id] or NO_GEAR
	end
	return total
end

-- Publish ------------------------------------------------------------------------------------------------

-- Every attribute this module writes (unchanged values are skipped), the VenueReady edge, the
-- CapReached check, the booth's pit fans (a Content.FanMilestones row reached adds fans) and the
-- NamePlate. The spec's refreshVenueReady: RhythmService calls it after it credits Fans,
-- MonetizationService after a grant.
function ProgressionService.publish(player: Player)
	if player.Parent ~= Players then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil then
		return
	end
	local venueRow = Content.Venues[profile.venue]
	setIfChanged(player, Attr.Fans, profile.fans)
	setIfChanged(player, Attr.VenueIndex, profile.venue)
	setLeaderVenue(player, profile.venue)
	setIfChanged(player, Attr.LevelCap, venueRow.levelCap)
	for _, row in Content.Gear do
		setIfChanged(player, Attr.GearPrefix .. row.id, profile.gear[row.id] or NO_GEAR)
	end
	setIfChanged(player, Attr.GlowSelected, profile.glow)
	for _, row in Content.Glows do
		setIfChanged(player, Attr.GlowPrefix .. row.id, ownsGlow(player, profile, row))
	end
	setIfChanged(player, Attr.StreakDays, profile.streak.days)
	for _, row in Content.Settings do
		setIfChanged(player, Attr.SettingPrefix .. row.key, profile.settings[row.key])
	end
	for _, row in Content.Boosts do
		setIfChanged(player, BOOST_ATTRIBUTES[row.field], profile.boosts[row.field] or 0)
	end
	local ready = RhythmMath.venueReady(profile.fans, profile.venue, profile.gear)
	local session = _sessions[player]
	if session and ready and not session.readyNotified[profile.venue] then
		session.readyNotified[profile.venue] = true
		notify(player, MESSAGE_VENUE_READY, profile.venue + 1)
		Analytics.custom(
			player,
			Analytics.Custom.VenueReady,
			playSeconds(player, profile),
			profile.venue
		)
	end
	setIfChanged(player, Attr.VenueReady, ready)
	if session and not session.capLogged[profile.venue] and atCap(profile) then
		session.capLogged[profile.venue] = true
		Analytics.custom(
			player,
			Analytics.Custom.CapReached,
			playSeconds(player, profile),
			profile.venue
		)
	end
	StageService.setFans(player)
	StageService.writeNamePlate(player)
end

-- Handlers -----------------------------------------------------------------------------------------------

local function scheduleLanding(player: Player, row: GearRow, landsAt: number)
	local delaySeconds = math.max(0, landsAt - workspace:GetServerTimeNow())
		+ Balance.Stage.GearDropSeconds
	task.delay(delaySeconds, function()
		if player.Parent == Players then
			StageService.markLanded(player, row.id)
			notify(player, MESSAGE_GEAR_LANDED, Content.GearIndex[row.id])
		end
	end)
end

local function onGearBuy(player: Player, gearIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_GEAR_BUY) then
		return
	end
	if not isIndex(gearIndex, #Content.Gear) then
		return
	end
	if StageService.boothIndexOf(player) <= 0 or not PlayerData.canWrite(player) then
		return
	end
	local row = Content.Gear[gearIndex :: number]
	local profile = PlayerData.get(player)
	if profile == nil or profile.venue < row.venueMin then
		return
	end
	local level = profile.gear[row.id] or NO_GEAR
	if level >= Content.Venues[profile.venue].levelCap then
		return
	end
	local cost = RhythmMath.gearCost(row, level)
	if profile.cheers < cost then
		return
	end
	local bought = false
	local tutorialFrom = 0
	local tutorialTo = 0
	local levelsBefore = 0
	local ending = 0
	local ok = PlayerData.update(player, function(draft: Profile)
		bought = false
		if (draft.gear[row.id] or NO_GEAR) ~= level or draft.cheers < cost then
			return
		end
		levelsBefore = totalLevels(draft.gear)
		draft.cheers -= cost
		draft.gear[row.id] = level + 1
		tutorialFrom = draft.tutorialStep
		if draft.tutorialStep == Steps.FirstDrop then
			draft.tutorialStep = Steps.FirstGear
		end
		tutorialTo = draft.tutorialStep
		ending = draft.cheers
		bought = true
	end)
	if not ok or not bought then
		return
	end
	local newLevel = level + 1
	if newLevel == 1 then
		local spawnBeat, landsAt = SetService.nextDownbeat()
		StageService.applyGear(player, row.id, newLevel, spawnBeat)
		scheduleLanding(player, row, landsAt)
	else
		StageService.applyGear(player, row.id, newLevel, NO_BEAT)
	end
	StageService.setFans(player)
	ProgressionService.publish(player)
	RhythmService.publish(player)
	Analytics.cheersSink(player, Analytics.Sinks.Gear, cost, ending, row.id)
	if tutorialFrom < Steps.FirstGear and tutorialTo >= Steps.FirstGear then
		Analytics.onboarding(player, Analytics.Steps.FirstGear)
	end
	if levelsBefore == 1 then
		Analytics.onboarding(player, Analytics.Steps.SecondGear) -- the second purchase
	end
end

local function onVenueBook(player: Player)
	if not RateLimiter.allow(player, REMOTE_VENUE_BOOK) then
		return
	end
	if StageService.boothIndexOf(player) <= 0 or not PlayerData.canWrite(player) then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil or not RhythmMath.venueReady(profile.fans, profile.venue, profile.gear) then
		return
	end
	local from = profile.venue
	local booked = false
	local unlocked: { string } = {}
	local ok = PlayerData.update(player, function(draft: Profile)
		booked = false
		table.clear(unlocked)
		if
			draft.venue ~= from or not RhythmMath.venueReady(draft.fans, draft.venue, draft.gear)
		then
			return
		end
		draft.venue = from + 1
		unlockGlows(player, draft, unlocked)
		booked = true
	end)
	if not ok or not booked then
		return
	end
	local venue = from + 1
	StageService.applyVenue(player, venue, SetService.lastClosingBeat())
	ProgressionService.publish(player)
	notify(player, MESSAGE_VENUE_BOOKED, venue)
	SetService.shout(MESSAGE_SHOUT_VENUE, venue, nil, nil, player.DisplayName)
	notifyGlows(player, unlocked)
	Analytics.custom(player, Analytics.Custom.VenueBooked, playSeconds(player, profile), venue)
	if from == FIRST_VENUE then
		Analytics.onboarding(player, Analytics.Steps.FirstVenue)
	end
end

local function onSettingsSet(player: Player, settingIndex: unknown, valueIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_SETTINGS_SET) then
		return
	end
	if not isIndex(settingIndex, #Content.Settings) or not isWhole(valueIndex) then
		return
	end
	local row = Content.Settings[settingIndex :: number]
	local chosen = valueIndex :: number
	if chosen < row.min or chosen > row.max then
		return
	end
	if not PlayerData.canWrite(player) then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil or profile.settings[row.key] == chosen then
		return
	end
	local ok = PlayerData.update(player, function(draft: Profile)
		draft.settings[row.key] = chosen
	end)
	if not ok then
		return
	end
	ProgressionService.publish(player)
	if row.key == AUDIO_OFFSET_KEY then
		Analytics.custom(player, Analytics.Custom.CalibrationApplied, chosen, profile.venue)
	end
end

local function onStyleSelectGlow(player: Player, glowIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_STYLE_SELECT_GLOW) then
		return
	end
	if not isIndex(glowIndex, #Content.Glows) then
		return
	end
	if not PlayerData.canWrite(player) then
		return
	end
	local row = Content.Glows[glowIndex :: number]
	local profile = PlayerData.get(player)
	if profile == nil or profile.glow == row.id or not ownsGlow(player, profile, row) then
		return
	end
	local ok = PlayerData.update(player, function(draft: Profile)
		draft.glow = row.id
	end)
	if not ok then
		return
	end
	StageService.applyGlow(player)
	ProgressionService.publish(player)
end

local function onBoostUse(player: Player, boostIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_BOOST_USE) then
		return
	end
	if not isIndex(boostIndex, #Content.Boosts) then
		return
	end
	if StageService.boothIndexOf(player) <= 0 or not PlayerData.canWrite(player) then
		return
	end
	local row = Content.Boosts[boostIndex :: number]
	local profile = PlayerData.get(player)
	if profile == nil or (profile.boosts[row.field] or 0) < 1 or not SetService.isPlaying() then
		return
	end
	if row.id == BOOST_HYPE_SHOT then
		if not RhythmService.canUseHypeShot(player) then
			return
		end
	elseif row.id == BOOST_CROWD_PUSH then
		if SetService.isHeadlineArmed() then
			return
		end
	else
		return
	end
	local spent = false
	local ok = PlayerData.update(player, function(draft: Profile)
		spent = false
		local held = draft.boosts[row.field] or 0
		if held < 1 then
			return
		end
		draft.boosts[row.field] = held - 1
		spent = true
	end)
	if not ok or not spent then
		return
	end
	if row.id == BOOST_HYPE_SHOT then
		RhythmService.useHypeShot(player)
	else
		SetService.addCrowd(math.ceil(SetService.crowdTarget() * Balance.Boosts.CrowdPushFraction))
	end
	ProgressionService.publish(player)
end

-- Public -------------------------------------------------------------------------------------------------

-- Join (Main, after MonetizationService.onJoin): the play-time clock starts; fan mail for an absence
-- of FanMail.MinAwaySeconds or more, lastSeen and any glow now earned in one update; every attribute;
-- today's request track.
function ProgressionService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	_sessions[player] = { stampedAt = os.clock(), readyNotified = {}, capLogged = {} }
	local profile = PlayerData.get(player)
	if profile and PlayerData.canWrite(player) then
		local now = os.time()
		local away = now - profile.lastSeen
		local mail = 0
		if profile.lastSeen > 0 and away >= Balance.FanMail.MinAwaySeconds then
			local venueRow = Content.Venues[profile.venue]
			local doubleCheers = MonetizationService.ownsPass(player, PASS_DOUBLE_CHEERS)
			local passive =
				RhythmMath.passivePerBeat(RhythmMath.sums(profile.gear), venueRow, doubleCheers)
			mail = RhythmMath.fanMail(passive, away)
		end
		local cap = Balance.Economy.CheersCap
		local unlocked: { string } = {}
		local ending = 0
		local ok = PlayerData.update(player, function(draft: Profile)
			table.clear(unlocked)
			if mail > 0 then
				draft.cheers = math.min(cap, draft.cheers + mail)
				draft.lifetimeEarned = math.min(cap, draft.lifetimeEarned + mail)
			end
			draft.lastSeen = now
			unlockGlows(player, draft, unlocked)
			ending = draft.cheers
		end)
		if ok then
			if mail > 0 then
				notify(player, MESSAGE_FAN_MAIL, mail)
				Analytics.cheersSource(player, Analytics.Sources.FanMail, mail, ending)
			end
			notifyGlows(player, unlocked)
		end
	end
	ProgressionService.publish(player)
	RhythmService.publish(player)
	notify(player, MESSAGE_REQUEST_TRACK, SetService.dailyRequestRow())
end

-- The Gig Days streak (RhythmService, after a headline bonus): the first headline of a UTC day
-- advances the ladder (a missed day starts it again at day 1; it stays on the last day while the
-- streak holds) and pays that day's perHitBase x rewardHits, plus its glow.
function ProgressionService.onHeadline(player: Player)
	if not PlayerData.canWrite(player) then
		return
	end
	local profile = PlayerData.get(player)
	local today = PlayerData.today()
	if profile == nil or profile.streak.lastDay == today then
		return
	end
	local days = if profile.streak.lastDay == today - 1
		then math.min(#Content.StreakDays, profile.streak.days + 1)
		else 1
	local dayRow = Content.StreakDays[days]
	local reward = math.floor(perHitBase(player, profile) * dayRow.rewardHits)
	local cap = Balance.Economy.CheersCap
	local paid = false
	local unlocked: { string } = {}
	local ending = 0
	local ok = PlayerData.update(player, function(draft: Profile)
		paid = false
		table.clear(unlocked)
		if draft.streak.lastDay == today then
			return
		end
		draft.streak.lastDay = today
		draft.streak.days = days
		draft.cheers = math.min(cap, draft.cheers + reward)
		draft.lifetimeEarned = math.min(cap, draft.lifetimeEarned + reward)
		local dayGlow = dayRow.glowId
		if dayGlow and draft.glowsOwned[dayGlow] ~= true then
			draft.glowsOwned[dayGlow] = true
			table.insert(unlocked, dayGlow)
		end
		unlockGlows(player, draft, unlocked)
		ending = draft.cheers
		paid = true
	end)
	if not ok or not paid then
		return
	end
	notify(player, MESSAGE_STREAK_DAY, days, reward)
	notifyGlows(player, unlocked)
	Analytics.cheersSource(player, Analytics.Sources.Streak, reward, ending)
	ProgressionService.publish(player)
	RhythmService.publish(player)
end

-- A boss win (RhythmService, after stats.bossClears + 1): the boss glows, the trophies on the plate.
function ProgressionService.onBossClear(player: Player)
	local unlocked: { string } = {}
	if PlayerData.canWrite(player) then
		local ok = PlayerData.update(player, function(draft: Profile)
			table.clear(unlocked)
			unlockGlows(player, draft, unlocked)
		end)
		if ok then
			notifyGlows(player, unlocked)
		end
	end
	ProgressionService.publish(player)
end

-- Leave (Main, before PlayerData.release): one last stamp (lastSeen = now and the seconds played
-- since the previous stamp), then the session goes.
function ProgressionService.clear(player: Player)
	local session = _sessions[player]
	_sessions[player] = nil
	if session == nil then
		return
	end
	stamp(player, session)
end

-- Studio only; only Main's DevHooks reaches it. Each sets a value and returns a short string:
-- Cheers(player, n) and Fans(player, n) set the balance to n; Gear(player, gearId, level) sets that
-- level, clamped to the venue's cap (the piece lands at once); Venue(player, n) moves to venue n at
-- once and keeps the gear.
function ProgressionService.dev(op: string, player: Player, first: unknown, second: unknown): string
	if not RunService:IsStudio() then
		error("ProgressionService.dev is Studio only")
	end
	if not PlayerData.canWrite(player) then
		return "not ready"
	end
	local cap = Balance.Economy.CheersCap
	if op == DEV_CHEERS or op == DEV_FANS then
		if not isWhole(first) or (first :: number) < 0 then
			return "bad arguments"
		end
		local amount = math.min(first :: number, cap)
		local ok = PlayerData.update(player, function(draft: Profile)
			if op == DEV_CHEERS then
				draft.cheers = amount
			else
				draft.fans = amount
			end
		end)
		if not ok then
			return "refused"
		end
		ProgressionService.publish(player)
		RhythmService.publish(player)
		return "ok " .. string.lower(op) .. " " .. amount
	elseif op == DEV_GEAR then
		local row = if type(first) == "string" then Content.GearById[first] else nil
		if row == nil or not isWhole(second) or (second :: number) < 1 then
			return "bad arguments"
		end
		local profile = PlayerData.get(player)
		if profile == nil then
			return "not ready"
		end
		local level = math.min(second :: number, Content.Venues[profile.venue].levelCap)
		local ok = PlayerData.update(player, function(draft: Profile)
			draft.gear[row.id] = level
		end)
		if not ok then
			return "refused"
		end
		StageService.applyGear(player, row.id, level, NO_BEAT)
		StageService.setFans(player)
		ProgressionService.publish(player)
		return "ok gear " .. row.id .. " " .. level
	elseif op == DEV_VENUE then
		if not isIndex(first, #Content.Venues) then
			return "bad arguments"
		end
		local venue = first :: number
		local unlocked: { string } = {}
		local ok = PlayerData.update(player, function(draft: Profile)
			table.clear(unlocked)
			draft.venue = venue
			unlockGlows(player, draft, unlocked)
		end)
		if not ok then
			return "refused"
		end
		StageService.applyVenue(player, venue, NO_BEAT)
		ProgressionService.publish(player)
		notifyGlows(player, unlocked)
		return "ok venue " .. venue
	end
	return "unknown op"
end

-- Binds the five progression remotes. Main runs it after RhythmService.init.
function ProgressionService.init()
	if _initialized then
		return
	end
	_initialized = true
	assert(
		Content.BoostById[BOOST_HYPE_SHOT] ~= nil and Content.BoostById[BOOST_CROWD_PUSH] ~= nil,
		"ProgressionService: Content.Boosts must hold hypeshot and crowdpush"
	)
	for _, row in Content.Boosts do
		assert(
			BOOST_ATTRIBUTES[row.field] ~= nil,
			"ProgressionService: no attribute for boost " .. row.field
		)
	end
	assert(
		Content.SettingByKey[AUDIO_OFFSET_KEY] ~= nil,
		"ProgressionService: Content.Settings has no " .. AUDIO_OFFSET_KEY
	)
	Remotes.Gear_Buy.OnServerEvent:Connect(onGearBuy)
	Remotes.Venue_Book.OnServerEvent:Connect(onVenueBook)
	Remotes.Settings_Set.OnServerEvent:Connect(onSettingsSet)
	Remotes.Style_SelectGlow.OnServerEvent:Connect(onStyleSelectGlow)
	Remotes.Boost_Use.OnServerEvent:Connect(onBoostUse)
	RunService.Heartbeat:Connect(onHeartbeat) -- the periodic lastSeen / playSeconds stamp
end

return table.freeze(ProgressionService)
