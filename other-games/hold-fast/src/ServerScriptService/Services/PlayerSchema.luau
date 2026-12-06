--!strict
-- PlayerSchema: the saved player-profile shape only (version, defaults, migrations).

local SCHEMA_VERSION = 2

export type Loadout = {
	hullPaint: string,
	sails: string,
	figurehead: string,
	flag: string,
	cannonType: string,
}

export type Stats = {
	voyagesBanked: number,
	chestsBanked: number,
	valueBanked: number,
	timesRobbed: number,
	robberies: number,
	shipsSunk: number,
	protectedVoyagesLeft: number,
}

export type Profile = {
	SCHEMA_VERSION: number,
	doubloons: number,
	tutorialComplete: boolean,
	fightComplete: boolean,
	graduated: boolean,
	loadout: Loadout,
	ownedCosmetics: { [string]: boolean },
	ownedWeapons: { [string]: boolean },
	stats: Stats,
	loginDay: number,
	loginStreak: number,
	receipts: { [string]: number },
	dailyClaims: { [string]: number },
	upgrades: { [string]: number },
	records: { [string]: number },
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
	doubloons = 0,
	tutorialComplete = false,
	fightComplete = false,
	graduated = false,
	loadout = {
		hullPaint = "HarborBlue",
		sails = "Canvas",
		figurehead = "Gull",
		flag = "Crew",
		cannonType = "Standard",
	},
	ownedCosmetics = { HarborBlue = true, Canvas = true, Gull = true, Crew = true },
	ownedWeapons = { Standard = true },
	stats = {
		voyagesBanked = 0,
		chestsBanked = 0,
		valueBanked = 0,
		timesRobbed = 0,
		robberies = 0,
		shipsSunk = 0,
		protectedVoyagesLeft = 3,
	},
	loginDay = 0,
	loginStreak = 0,
	receipts = {},
	dailyClaims = {},
	upgrades = {},
	records = {},
}

local MIGRATIONS: { [number]: (any) -> any } = {}

MIGRATIONS[1] = function(p: any): any
	for _, name in { "dailyClaims", "upgrades", "records" } do
		if type(p[name]) ~= "table" then
			p[name] = {}
		end
	end
	if
		p.dailyClaims.Streak == nil
		and type(p.loginDay) == "number"
		and p.loginDay == p.loginDay
		and p.loginDay > 0
	then
		p.dailyClaims.Streak = p.loginDay
	end
	return p
end

return deepFreeze({
	SCHEMA_VERSION = SCHEMA_VERSION,
	DEFAULTS = DEFAULTS,
	MIGRATIONS = MIGRATIONS,
})
