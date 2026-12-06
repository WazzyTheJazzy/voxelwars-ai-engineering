--!strict
-- DucklingService: Lost Ducklings on the server (architecture-v2-drop5 A8, Scripts Detail
-- "DucklingService", Data Flow; report 226's INTERFACE CONTRACT; the duckling keepsake, S6, cut by
-- the Game Master's core games, decision 81, comes with Drop 5.1, report 239 section 4.3). It owns
-- the day's spots, every present player's finds and homecomings, the parades, the keepsake and the
-- duckling attributes. No remote reaches it: the server finds a duckling by distance, so a client
-- never claims one.
--
-- The day. At each UTC day of the season clock (FairCardService.today()), FairRules.spotsFor(day,
-- areaOf) picks the day's spots from the DuckSpot marks (tag DuckSpot: SpotIndex and Area), the
-- same everywhere; duckling i hides at the i-th. Each player has their own ducklings.
--
-- The pass, every Ducks.CheckSeconds, for each present player whose profile can be written: a
-- duckling not yet found today is found once the HumanoidRootPart comes within Ducks.FindStuds of
-- its spot (one PlayerData.update per find: fair.ducks takes today's day and the duckling's bit
-- in found; a new day's first find starts both masks at 0); every found duckling not yet home
-- goes home once the player comes within Ducks.HomeStuds of the nest's HomeMark (tag DuckHome).
-- The homecoming that brings all of the day's ducklings home is ONE FairCardService.recordResult
-- (player, "ducks", { tier = fullDays + 1, best = fullDays + 1, extra = the masks and fullDays })
-- (the punch, pennants at 1, 3 and 7 full days, and the best: the days with all home); any other
-- homecoming is one update of the home mask. A radius is acted on when the player enters it, so
-- a refused write is never retried in a loop: it is tried again on the next entry (a find
-- re-arms the nest). Found but not home ducklings stay found for the day across a rejoin; a new
-- day's masks start empty (the masks of fair.ducks are always for its day).
--
-- Parades: two homecomings within Ducks.ParadeWindowSeconds of each other give both players a
-- parade (Ui_Notify DucksHome with b 1); it pays nothing. Ui_Notify (numbers only): DuckFound (a
-- duckling 1..Count, b found today) at a find; DucksHome (a home today, b 1 for a parade) at a
-- homecoming. Analytics: DuckFound (the count found today) and DucksAllHome (the full days).
--
-- The keepsake (S6; Drop 5.1, only while Balance.Fair.Drop51Open): once a profile's fullDays
-- reaches Ducks.KeepsakeDays, the full homecoming's own update also sets the set entry
-- keepsakes[Content.KeepsakeIds.Duckling] (the v3 field: the saved shape does not change), and a
-- join catches a profile up with one update when it is due and missing. It grants nothing else;
-- the client's own duckling waddles at the owner's gate. Analytics DuckKeepsake at the grant.
--
-- Attributes (this module is their one writer, each written on change, none while the fair is
-- closed): ReplicatedStorage DuckDay and DuckSpotPrefix .. i (duckling i's SpotIndex; 0 for
-- none); each player's DucksFound and DucksHome (masks of DuckDay's ducklings), DuckFullDays and,
-- while Drop 5.1 is open, DuckKeepsake (true once the keepsake is held, else absent).
--
-- The live switch (rebase 185): every path refuses unless FairCardService.isOpen(); while the
-- fair is closed nothing is found, written or published. The finale pause does not stop the
-- ducklings (A9). Studio only: dev("Ducks", csv) hides today's ducklings at the SpotIndexes csv
-- lists (up to Ducks.Count, until the day ends; "" goes back to the day's own spots);
-- dev("Ducks") answers the state as JSON.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local Analytics = require(script.Parent.Analytics)
local FairCardService = require(script.Parent.FairCardService)
local PlayerData = require(script.Parent.PlayerData)

type Profile = PlayerData.Profile

-- A DuckSpot mark: its SpotIndex, Area and the mark itself.
type Spot = { index: number, area: string, mark: Instance }

-- A present player's ducklings as the profile last committed them, and the radii acted on.
type DuckState = {
	day: number, -- the day the masks are for (fair.ducks.day)
	found: number,
	home: number,
	fullDays: number,
	keepsake: boolean, -- Drop 5.1: the profile holds the duckling keepsake
	findInside: { [number]: boolean }, -- duckling i: acted on while inside its FindStuds
	homeInside: boolean, -- acted on while inside HomeStuds
}

-- Studio only (dev): the spots that replace one day's own.
type Override = { day: number, spots: { number } }

local Attr = Content.Attributes
local Ducks = Balance.Ducks

local GAME_ID = "ducks"
local KEEPSAKE_ID = Content.KeepsakeIds.Duckling -- Drop 5.1 (S6): a set entry in keepsakes
local REMOTE_NOTIFY = "Ui_Notify"
local MESSAGE_FOUND = "DuckFound"
local MESSAGE_HOME = "DucksHome"
local NO_DAY = 0
local NO_SPOT = 0
local NO_MASK = 0
local NO_PARADE = 0
local PARADE = 1
local CSV_ITEM = "[^,]+"
local CSV_SEPARATOR = ","
local DEV_DUCKS = "Ducks"
local NAME = table.freeze({
	Remotes = "Remotes",
	Map = "Map",
	HumanoidRootPart = "HumanoidRootPart",
})

local DucklingService = {}

local _initialized = false
local _ready = false
local _notifyRemote: RemoteEvent? = nil
local _spots: { [number]: Spot } = {} -- by SpotIndex
local _areaOf: { [number]: string } = {} -- SpotIndex -> Area, FairRules.spotsFor's argument
local _home: Instance? = nil -- the nest's HomeMark
local _day = NO_DAY -- the day _today is for
local _today: { number } = {} -- the day's SpotIndexes: duckling i hides at _today[i]
local _override: Override? = nil
local _shown = false -- whether ReplicatedStorage carries the open fair's duckling attributes
local _states: { [Player]: DuckState } = {}
local _homeAt: { [Player]: number } = {} -- os.clock() of each player's last homecoming
local _paraded: { [Player]: boolean } = {} -- whether that homecoming has had its parade
local _accumulator = 0
local _passing = false
local _warned: { [string]: boolean } = {}

-- Helpers -----------------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("DucklingService: " .. message)
end

local function setAttr(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

-- An Attachment's or a part's world position; nil for anything else.
local function markPosition(mark: Instance): Vector3?
	if mark:IsA("Attachment") then
		return mark.WorldPosition
	elseif mark:IsA("BasePart") then
		return mark.Position
	end
	return nil
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild(NAME.HumanoidRootPart) else nil
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function notify(player: Player, messageId: string, a: number, b: number)
	local remote = _notifyRemote
	local index = Content.MessageIndex[messageId]
	if remote == nil or index == nil or player.Parent ~= Players then
		return
	end
	remote:FireClient(player, index, a, b)
end

local function isOpen(): boolean
	return _ready and FairCardService.isOpen()
end

-- Duckling i's bit in a mask (bit i - 1).
local function bitOf(duckling: number): number
	return bit32.lshift(1, duckling - 1)
end

local function countBits(mask: number): number
	local count = 0
	for duckling = 1, Ducks.Count do
		if bit32.band(mask, bitOf(duckling)) ~= NO_MASK then
			count += 1
		end
	end
	return count
end

-- Every one of the day's ducklings.
local function fullMask(): number
	return bit32.lshift(1, #_today) - 1
end

-- The masks a state holds for today (a past day's are empty).
local function masksFor(state: DuckState, today: number): (number, number)
	if state.day == today then
		return state.found, state.home
	end
	return NO_MASK, NO_MASK
end

-- The day ------------------------------------------------------------------------------------------

local function refreshDay(today: number)
	if _day == today then
		return
	end
	local override = _override
	if override and override.day ~= today then
		_override = nil
		override = nil
	end
	_today = if override then table.clone(override.spots) else FairRules.spotsFor(today, _areaOf)
	_day = today
	for _, state in _states do
		state.findInside = {} -- new spots: every radius is entered afresh
		state.homeInside = false
	end
end

local function showDay(today: number)
	_shown = true
	setAttr(ReplicatedStorage, Attr.DuckDay, today)
	for duckling = 1, Ducks.Count do
		setAttr(ReplicatedStorage, Attr.DuckSpotPrefix .. duckling, _today[duckling] or NO_SPOT)
	end
end

-- The closed fair: none of the duckling attributes, the players' included (a reopening's pass
-- publishes them again from the states it keeps).
local function hideDay()
	if not _shown then
		return
	end
	_shown = false
	setAttr(ReplicatedStorage, Attr.DuckDay, nil)
	for duckling = 1, Ducks.Count do
		setAttr(ReplicatedStorage, Attr.DuckSpotPrefix .. duckling, nil)
	end
	for player in _states do
		setAttr(player, Attr.DucksFound, nil)
		setAttr(player, Attr.DucksHome, nil)
		setAttr(player, Attr.DuckFullDays, nil)
		setAttr(player, Attr.DuckKeepsake, nil)
	end
end

-- Players -----------------------------------------------------------------------------------------

local function publishPlayer(player: Player, state: DuckState, today: number)
	local found, home = masksFor(state, today)
	setAttr(player, Attr.DucksFound, found)
	setAttr(player, Attr.DucksHome, home)
	setAttr(player, Attr.DuckFullDays, state.fullDays)
	setAttr(
		player,
		Attr.DuckKeepsake,
		if Balance.Fair.Drop51Open and state.keepsake then true else nil
	)
end

-- The state's masks from the committed profile; false when it cannot be read.
local function reload(player: Player, state: DuckState): boolean
	local profile = PlayerData.get(player)
	if profile == nil then
		return false
	end
	local ducks = profile.fair.ducks
	state.day = ducks.day
	state.found = ducks.found
	state.home = ducks.home
	state.fullDays = ducks.fullDays
	state.keepsake = profile.keepsakes[KEEPSAKE_ID] == true
	return true
end

-- Drop 5.1 (S6), inside an update: the keepsake's set entry once fullDays reaches
-- Ducks.KeepsakeDays; true when this update set it. Nothing while Drop 5.1 is dark.
local function grantKeepsake(draft: Profile): boolean
	if
		not Balance.Fair.Drop51Open
		or draft.fair.ducks.fullDays < Ducks.KeepsakeDays
		or draft.keepsakes[KEEPSAKE_ID] == true
	then
		return false
	end
	draft.keepsakes[KEEPSAKE_ID] = true
	return true
end

-- A present, writable player's state, read once from the profile.
local function stateOf(player: Player): DuckState?
	local known = _states[player]
	if known then
		return known
	end
	if player.Parent ~= Players or not PlayerData.canWrite(player) then
		return nil
	end
	local state: DuckState = {
		day = NO_DAY,
		found = NO_MASK,
		home = NO_MASK,
		fullDays = 0,
		keepsake = false,
		findInside = {},
		homeInside = false,
	}
	if not reload(player, state) then
		return nil
	end
	_states[player] = state
	return state
end

local function find(player: Player, state: DuckState, today: number, duckling: number)
	local bit = bitOf(duckling)
	local applied = false
	local ok = PlayerData.update(player, function(draft: Profile)
		applied = false
		local ducks = draft.fair.ducks
		if ducks.day ~= today then
			ducks.day = today
			ducks.found = NO_MASK
			ducks.home = NO_MASK
		end
		if bit32.band(ducks.found, bit) ~= NO_MASK then
			return
		end
		ducks.found = bit32.bor(ducks.found, bit)
		applied = true
	end)
	if not ok or not applied or not reload(player, state) then
		return
	end
	state.homeInside = false -- a new duckling re-arms the nest
	publishPlayer(player, state, today)
	local count = countBits(state.found)
	notify(player, MESSAGE_FOUND, duckling, count)
	Analytics.custom(player, Analytics.Custom.DuckFound, count)
end

-- Two homecomings within ParadeWindowSeconds: both players get the parade, once each. home is
-- the player's home count today after this homecoming.
local function parade(player: Player, home: number, today: number)
	local now = os.clock()
	local partnered = false
	for other, at in _homeAt do
		if
			other ~= player
			and other.Parent == Players
			and now - at <= Ducks.ParadeWindowSeconds
		then
			partnered = true
			local otherState = _states[other]
			if otherState and not _paraded[other] then
				_paraded[other] = true
				local _, otherHome = masksFor(otherState, today)
				notify(other, MESSAGE_HOME, countBits(otherHome), PARADE)
			end
		end
	end
	_homeAt[player] = now
	_paraded[player] = partnered
	notify(player, MESSAGE_HOME, home, if partnered then PARADE else NO_PARADE)
end

-- Whether every one of the day's ducklings (full) is in mask.
local function holdsAll(mask: number, full: number): boolean
	return full ~= NO_MASK and bit32.band(mask, full) == full
end

-- Every found duckling not yet home goes home; the homecoming of all of the day's ducklings is
-- the game's result.
local function goHome(player: Player, state: DuckState, today: number)
	local found, home = masksFor(state, today)
	if bit32.band(found, bit32.bnot(home)) == NO_MASK then
		return
	end
	local full = fullMask()
	if holdsAll(found, full) then
		local fullDays = state.fullDays + 1
		local keepsakeGranted = false
		local ok, outcome = pcall(FairCardService.recordResult, player, GAME_ID, {
			tier = fullDays,
			best = fullDays,
			extra = function(draft: Profile)
				keepsakeGranted = false
				local ducks = draft.fair.ducks
				if
					ducks.day == today
					and holdsAll(ducks.found, full)
					and not holdsAll(ducks.home, full)
				then
					ducks.home = bit32.bor(ducks.home, ducks.found)
					ducks.fullDays += 1
				end
				keepsakeGranted = grantKeepsake(draft)
			end,
		})
		if not ok then
			warnOnce("recordResult", "FairCardService.recordResult failed: " .. tostring(outcome))
			return
		end
		if
			not outcome.recorded
			or not reload(player, state)
			or state.day ~= today
			or not holdsAll(state.home, full)
		then
			return -- not recorded: tried again on the next entry
		end
		Analytics.custom(player, Analytics.Custom.DucksAllHome, state.fullDays)
		if keepsakeGranted then
			Analytics.custom(player, Analytics.Custom.DuckKeepsake)
		end
	else
		local applied = false
		local ok = PlayerData.update(player, function(draft: Profile)
			applied = false
			local ducks = draft.fair.ducks
			local homing = bit32.band(ducks.found, bit32.bnot(ducks.home))
			if ducks.day ~= today or homing == NO_MASK or holdsAll(ducks.found, full) then
				return -- nothing to bring home, or the full homecoming (recordResult's)
			end
			ducks.home = bit32.bor(ducks.home, homing)
			applied = true
		end)
		if not ok or not applied or not reload(player, state) then
			return
		end
	end
	publishPlayer(player, state, today)
	local _, homeNow = masksFor(state, today)
	parade(player, countBits(homeNow), today)
end

-- A radius is acted on when the player enters it.
local function checkPlayer(player: Player, state: DuckState, today: number)
	local root = rootOf(player)
	if root == nil then
		return
	end
	local at = root.Position
	local found = masksFor(state, today)
	for duckling, spotIndex in _today do
		if bit32.band(found, bitOf(duckling)) == NO_MASK then
			local spot = _spots[spotIndex]
			local spotAt = if spot then markPosition(spot.mark) else nil
			if spotAt and (spotAt - at).Magnitude <= Ducks.FindStuds then
				if not state.findInside[duckling] then
					state.findInside[duckling] = true
					find(player, state, today, duckling)
				end
			else
				state.findInside[duckling] = nil
			end
		end
	end
	local home = _home
	local homeAt = if home then markPosition(home) else nil
	if homeAt and (homeAt - at).Magnitude <= Ducks.HomeStuds then
		if not state.homeInside then
			state.homeInside = true
			goHome(player, state, today)
		end
	else
		state.homeInside = false
	end
end

-- The pass ----------------------------------------------------------------------------------------

local function pass()
	if not isOpen() then
		hideDay()
		return
	end
	local today = FairCardService.today()
	refreshDay(today)
	showDay(today)
	for _, player in Players:GetPlayers() do
		local state = stateOf(player)
		if state then
			publishPlayer(player, state, today)
			if PlayerData.canWrite(player) then
				checkPlayer(player, state, today)
			end
		end
	end
	local now = os.clock()
	for player in _states do
		if player.Parent ~= Players then
			_states[player] = nil
		end
	end
	for player, at in _homeAt do
		if player.Parent ~= Players or now - at > Ducks.ParadeWindowSeconds then
			_homeAt[player] = nil
			_paraded[player] = nil
		end
	end
end

local function onHeartbeat(dt: number)
	if not _ready then
		return
	end
	_accumulator += dt
	if _accumulator < Ducks.CheckSeconds then
		return
	end
	_accumulator %= Ducks.CheckSeconds
	if _passing then
		return -- a pass that yielded in another service is still running: never two at once
	end
	_passing = true
	local ok, err = pcall(pass)
	_passing = false
	if not ok then
		warnOnce("pass", "the pass failed: " .. tostring(err))
	end
end

-- Joins and leaves ----------------------------------------------------------------------------

-- Drop 5.1 (S6): a profile that is due the keepsake and lacks it gets it in one update (a grant a
-- dark server could not make, or one an earlier homecoming missed).
local function catchUpKeepsake(player: Player, state: DuckState)
	if
		not Balance.Fair.Drop51Open
		or state.keepsake
		or state.fullDays < Ducks.KeepsakeDays
		or not PlayerData.canWrite(player)
	then
		return
	end
	local granted = false
	local ok = PlayerData.update(player, function(draft: Profile)
		granted = grantKeepsake(draft)
	end)
	if ok and granted and reload(player, state) then
		Analytics.custom(player, Analytics.Custom.DuckKeepsake)
	end
end

-- After the profile loads: the player's ducklings of today, read afresh, the keepsake caught up
-- (Drop 5.1), then published.
function DucklingService.onJoin(player: Player)
	_states[player] = nil
	if not isOpen() then
		return
	end
	local state = stateOf(player)
	if state then
		catchUpKeepsake(player, state)
		publishPlayer(player, state, FairCardService.today())
	end
end

function DucklingService.clear(player: Player)
	_states[player] = nil
	_homeAt[player] = nil
	_paraded[player] = nil
end

-- Studio ------------------------------------------------------------------------------------------

-- Studio only; only Main's DevHooks reaches it. Ducks <csv>: today's ducklings hide at these
-- SpotIndexes (1 to Ducks.Count of them, distinct) until the day ends; Ducks "": the day's own
-- spots again; Ducks alone: the state as JSON.
function DucklingService.dev(op: string, first: unknown): string
	if not RunService:IsStudio() then
		error("DucklingService.dev is Studio only")
	end
	if op ~= DEV_DUCKS then
		return "unknown op"
	end
	if first == nil then
		local players = {}
		for player, state in _states do
			players[player.Name] = {
				day = state.day,
				found = state.found,
				home = state.home,
				fullDays = state.fullDays,
			}
		end
		return HttpService:JSONEncode({
			ready = _ready,
			open = isOpen(),
			day = _day,
			spots = _today,
			override = _override ~= nil,
			players = players,
		})
	end
	if type(first) ~= "string" then
		return "bad arguments"
	elseif not isOpen() then
		return "closed"
	end
	local text: string = first
	if text == "" then
		_override = nil
		_day = NO_DAY -- the next pass picks the day's own spots
		return "ducks auto"
	end
	local spots: { number } = {}
	local seen: { [number]: boolean } = {}
	for item in string.gmatch(text, CSV_ITEM) do
		local index = tonumber(item)
		if index == nil or _spots[index] == nil or seen[index] then
			return "bad arguments"
		end
		seen[index] = true
		table.insert(spots, index)
	end
	if #spots == 0 or #spots > Ducks.Count then
		return "bad arguments"
	end
	_override = { day = FairCardService.today(), spots = spots }
	_day = NO_DAY -- the next pass publishes them
	return "ducks " .. table.concat(spots, CSV_SEPARATOR)
end

-- Init --------------------------------------------------------------------------------------------

-- The keys this module reads, against their rules; empty when they hold.
local function configProblems(): { string }
	local problems: { string } = {}
	local function check(ok: boolean, message: string)
		if not ok then
			table.insert(problems, message)
		end
	end
	check(Ducks.CheckSeconds > 0, "Ducks.CheckSeconds must be above 0")
	check(Ducks.Count >= 1 and Ducks.Count % 1 == 0, "Ducks.Count must be whole and at least 1")
	check(Ducks.FindStuds > 0 and Ducks.HomeStuds > 0, "Ducks.FindStuds and HomeStuds")
	check(Ducks.ParadeWindowSeconds >= 0, "Ducks.ParadeWindowSeconds must be 0 or more")
	check(
		not Balance.Fair.Drop51Open or (Ducks.KeepsakeDays >= 1 and Ducks.KeepsakeDays % 1 == 0),
		"Ducks.KeepsakeDays must be whole and at least 1 (the keepsake; checked while 5.1 is open)"
	)
	check(
		FairRules.isEnabled(FairRules.gameIndex(GAME_ID)),
		"the ducks' FairGames row is not enabled"
	)
	return problems
end

-- Resolves Ui_Notify, the DuckSpot marks and the nest's DuckHome mark under Workspace.Map, and
-- starts the pass. A missing piece or a bad key keeps the ducklings away (one warning); a bad
-- spot is skipped with a warning; init never throws.
function DucklingService.init()
	if _initialized then
		return
	end
	_initialized = true
	local problems = configProblems()
	local remotes = ReplicatedStorage:FindFirstChild(NAME.Remotes)
	local notifyRemote = if remotes then remotes:FindFirstChild(REMOTE_NOTIFY) else nil
	if notifyRemote and notifyRemote:IsA("RemoteEvent") then
		_notifyRemote = notifyRemote
	else
		table.insert(problems, "ReplicatedStorage.Remotes.Ui_Notify is missing")
	end
	local map = workspace:FindFirstChild(NAME.Map)
	if map then
		for _, mark in CollectionService:GetTagged(Content.Tags.DuckSpot) do
			local index = mark:GetAttribute(Attr.SpotIndex)
			local area = mark:GetAttribute(Attr.Area)
			if
				mark:IsDescendantOf(map)
				and typeof(index) == "number"
				and index >= 1
				and index % 1 == 0
				and _spots[index] == nil
				and typeof(area) == "string"
				and Content.DuckAreaById[area] ~= nil
				and markPosition(mark) ~= nil
			then
				_spots[index] = { index = index, area = area, mark = mark }
				_areaOf[index] = area
			else
				warnOnce(
					"spot " .. mark:GetFullName(),
					"skipped the DuckSpot " .. mark:GetFullName()
				)
			end
		end
		for _, mark in CollectionService:GetTagged(Content.Tags.DuckHome) do
			if _home == nil and mark:IsDescendantOf(map) and markPosition(mark) ~= nil then
				_home = mark
			end
		end
	end
	if next(_spots) == nil then
		table.insert(problems, "no DuckSpot mark under Workspace.Map")
	end
	if _home == nil then
		table.insert(problems, "no DuckHome mark under Workspace.Map")
	end
	_ready = #problems == 0
	if not _ready then
		warnOnce("init", "the ducklings stay away: " .. table.concat(problems, "; "))
	end
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(DucklingService)
