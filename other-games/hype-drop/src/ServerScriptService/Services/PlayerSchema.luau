--!strict
-- PlayerSchema: the saved player-profile shape only (version, defaults, migrations) for the store
-- HypeDropPlayer_v1 (architecture.md revision 2, Player Data A:830-852; revision 3 A1 #19 and
-- revision 3.1 leave it unchanged; the story build adds the story table: reports/c4/roblox-architect-
-- story.md, Player Data). Requires nothing. This file is foreman.json's dataSchemaFile: a shape
-- change bumps SCHEMA_VERSION and adds a migration keyed by the old version (Foreman schema-guard
-- S2/S3). Version 1 was the first shape; version 2 (approved by Aiden 2026-10-27) adds story, with
-- MIGRATIONS[1] for every v1 save (only Studio test stores exist; nothing has shipped).
-- Whole, non-negative numbers only (PlayerData's reconcile refuses anything else): per-hit pay is
-- fractional, so RhythmService carries the fraction in memory and only the floor reaches the
-- profile; Fans only grow; cheers is capped at Balance.Economy.CheersCap (1e15 < 2^53).
-- gear is a whole map (gearId -> level 1..25, capped by the venue); glowsOwned is a set of glow ids;
-- settings and boosts are keyed by the Content.Settings and Content.Boosts rows; receipts is the
-- purchase ledger (PurchaseId -> os.time(), the newest Balance.Monetization.ReceiptLedgerSize kept).
-- story: introSeen 0 or 1; cleared and active are Content.Chapters counts and indices (active 0 =
-- none); checkpoint is the flow index active resumes at (0 = none); scenesSeen is a set of
-- Content.Scenes ids; records is a whole map (a Setlists anthemKey -> os.time() it was freed).
-- StoryService is its only writer.

local SCHEMA_VERSION = 2

export type Stats = {
	hits: number,
	perfects: number,
	drops: number,
	headlines: number,
	bossClears: number,
	bestCombo: number,
	playSeconds: number,
}

export type Streak = {
	lastDay: number, -- the UTC day (DayMath) of the last Gig Day counted; 0 = never
	days: number, -- the streak length, 0..#Content.StreakDays
}

export type Story = {
	introSeen: number, -- 0 or 1: the Cold Open was seen (or skipped)
	cleared: number, -- chapters cleared in order, 0..#Content.Chapters
	active: number, -- the chapter in progress, 0 = none
	checkpoint: number, -- the flow index active resumes at, 0 = none
	scenesSeen: { [string]: boolean }, -- Content.Scenes id -> true
	records: { [string]: number }, -- a Setlists anthemKey -> os.time() it was freed
}

export type Profile = {
	SCHEMA_VERSION: number,
	cheers: number,
	fans: number, -- lifetime, never spent
	venue: number, -- a Content.Venues index, 1..5
	lifetimeEarned: number, -- every Cheer ever credited
	gear: { [string]: number }, -- gearId -> level
	tutorialStep: number, -- 0 new, 1 first hit, 2 first drop, 3 first gear
	lastSeen: number, -- os.time() when the player last left; 0 = never
	stats: Stats,
	settings: { [string]: number }, -- Content.Settings key -> value index
	glow: string, -- the selected Content.Glows id
	glowsOwned: { [string]: boolean }, -- glowId -> true
	streak: Streak,
	boosts: { [string]: number }, -- Content.Boosts field -> tokens held
	receipts: { [string]: number }, -- PurchaseId -> os.time()
	story: Story,
}

local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

local DEFAULTS: Profile = {
	SCHEMA_VERSION = SCHEMA_VERSION,
	cheers = 0,
	fans = 0,
	venue = 1,
	lifetimeEarned = 0,
	gear = {},
	tutorialStep = 0,
	lastSeen = 0,
	stats = {
		hits = 0,
		perfects = 0,
		drops = 0,
		headlines = 0,
		bossClears = 0,
		bestCombo = 0,
		playSeconds = 0,
	},
	settings = {
		reducedMotion = 0,
		effects = 1,
		audioOffset = 21,
		musicVolume = 4,
		beatClick = 0,
		sfxVolume = 4,
		beatHelper = 1,
		cameraKick = 1,
	},
	glow = "magenta",
	glowsOwned = { magenta = true, cyan = true },
	streak = {
		lastDay = 0,
		days = 0,
	},
	boosts = {
		hypeShots = 0,
		crowdPushes = 0,
	},
	receipts = {},
	story = {
		introSeen = 0,
		cleared = 0,
		active = 0,
		checkpoint = 0,
		scenesSeen = {},
		records = {},
	},
}

-- MIGRATIONS[v] turns a v profile into a v + 1 profile and returns it (PlayerData runs them in order
-- inside the load transform; a non-table return fails the load and writes nothing).
-- v1 -> v2 (story build, approved by Aiden 2026-10-27): adds the story table with its defaults and
-- keeps every v1 field exactly as stored (reconcile checks the types afterwards). A v1 player has
-- seen no story, so introSeen starts at 0 and the Cold Open plays once (skippable).
local MIGRATIONS: { [number]: (any) -> any } = {
	[1] = function(old: any): any
		if type(old) ~= "table" then
			return nil
		end
		if type(old.story) ~= "table" then
			old.story = {
				introSeen = 0,
				cleared = 0,
				active = 0,
				checkpoint = 0,
				scenesSeen = {},
				records = {},
			}
		end
		old.SCHEMA_VERSION = 2
		return old
	end,
}

return deepFreeze({
	SCHEMA_VERSION = SCHEMA_VERSION,
	DEFAULTS = DEFAULTS,
	MIGRATIONS = MIGRATIONS,
})
