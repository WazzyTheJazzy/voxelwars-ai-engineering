--!strict
-- Content: frozen row tables. New content is a row, never a new system.
-- Rows are keyed by a string Id; remotes carry an index into a table, saved data stores the Id.
-- M1 tables: HelmCommands, TutorialSteps, CourseGates, Messages. Later milestones append tables.
-- Cycle 5 (client tutorial guide): TutorialSteps.Guide, GuideButtons, GuideGlyphs.
-- M2 (cycle 9, the fight): CannonCommands, FightSteps, AiRoutes, 8 Messages rows, 6 GuideButtons
-- rows with CannonCommand, and the lookups CannonCommandIndex and FightStepIndex.
-- M3 (cycle 10, the Shipwright): LoadoutSlots, HullStripes, SailPatterns, Figureheads, Flags, the
-- map LoadoutOptions, the lookup LoadoutSlotIndex, 2 Messages rows, and the asserts below.
-- M4 (cycle 11, treasure): TreasureSteps, TreasureTypes (keyed by Id), the lookup
-- TreasureStepIndex, 7 priced look rows, 8 Messages rows, and the price and treasure asserts.
-- The Balance-dependent asserts (Bank.MaxPayout covers the rows and every price) live in
-- BankService.init, because Content requires no Balance.
-- Cycle 12 (Charts): the TreasureTypes Chart row, Isles, DailyCharts, 6 Messages rows and the
-- Charts asserts.
-- Cycle 15 (M5b, voyages and friends): Voyages, the lookup VoyageIndex, 5 Messages rows and the
-- Voyages asserts.
-- Cycle 16 (M5b2, party routing): 1 Messages row (PartyHarborFull).
-- Cycle 17 (M5c1, steal): 7 Messages rows (Raided .. ProtectionOver).
-- Cycle 18 (M5c2, splash and chase): 2 Messages rows (ProtectedVoyages, ProtectedShot) and StealHints.
-- Cycle 19 (M5d1, crew core): 8 Messages rows (CrewShare .. CrewMateLeft).

export type HelmCommand = {
	Id: string,
	-- KeyCode name. "Space" on LeaveHelm is the engine jump-out; the HUD never binds it.
	Key: string,
	Button: string, -- the HelmPanel button that fires this command
}

export type TutorialStep = {
	Id: string,
	Check: string, -- name of the server check in TutorialService
	Icon: string,
	Hint: string,
	Guide: string, -- the client guide flow in GuideRules.FLOWS (presentation only)
}

export type CourseGate = {
	Index: number, -- matches the GateTrigger attribute GateIndex; positions live in the world
	Name: string,
	IsFinish: boolean,
}

export type Message = {
	Id: string,
	-- Toast text. The client replaces the literal tokens {arg} (the Ui_Notify argument),
	-- {gates} (#CourseGates), {steps} (#TutorialSteps), {fightsteps} (#FightSteps) and
	-- [M4] {treasuresteps} (#TreasureSteps).
	Text: string,
}

export type GuideButton = {
	Id: string, -- the ShipHud button name
	Side: string, -- where the pointer sits: Top, Bottom or AboveRow (a GuideGlyphs key)
	-- A HelmCommands Id: its Key feeds the KeyCap, and its row's Button must equal Id.
	Command: string?,
	-- [M2] A CannonCommands Id, the same way. A row carries Command or CannonCommand, never both.
	CannonCommand: string?,
}

-- [M2] Cannon_Command's payload is an index into CannonCommands (like Helm_Command).
export type CannonCommand = {
	Id: string,
	-- KeyCode name. "Space" on LeaveCannon is the engine jump-out; the HUD never binds it.
	Key: string,
	Button: string, -- the CannonPanel button that fires this command
}

-- [M2] The fight chain TutorialService runs after TutorialComplete, like TutorialSteps.
export type FightStep = {
	Id: string,
	Check: string, -- name of the server check in TutorialService
	Icon: string,
	Hint: string,
	Guide: string, -- the client guide flow in GuideRules.FLOWS (presentation only)
}

-- [M2] An AI ship's route: its plank name, its livery (hex colours no player can equip) and its
-- waypoints on the water (y is the sea level; positions live here because the route is open water).
export type AiLivery = {
	Sail: string,
	Stripe: string,
}

export type AiRoute = {
	Id: string,
	DisplayName: string,
	Livery: AiLivery,
	Waypoints: { Vector3 },
}

-- [M3] A look slot: the one mapping from a slot to its profile field, owned set and default.
-- ShipwrightService, LoadoutService, PlayerData and ShipwrightController all read it. The player
-- attribute that shows the equipped option is "Loadout" .. Id.
export type LoadoutSlot = {
	Id: string,
	Field: string, -- the profile.loadout field that holds the equipped option Id
	OwnedSet: string, -- the profile set that records owned option Ids (M3 never writes it)
	Default: string, -- always owned; a fresh profile and a reconcile reset use it
	Icon: string, -- the tab glyph
}

-- [M3] One option of a slot. Colours are 6-digit hex without '#', as in AiRoutes. A row is a
-- colour or a voxel model Id, never a Decal or a Texture.
export type LoadoutOption = {
	Id: string,
	DisplayName: string,
	Color: string?,
	Icon: string?,
	EmblemId: string?, -- Flags: a ServerStorage.ShipParts.FlagEmblems child
	-- 0 for every M3 row, forever; M4's appended rows carry plain earned-doubloon prices.
	PriceDoubloons: number,
}

-- [M4] The treasure chain TutorialService runs after FightComplete, like FightSteps.
export type TreasureStep = {
	Id: string,
	Check: string, -- name of the server check in TutorialService
	Icon: string,
	Hint: string,
	Guide: string, -- the client guide flow in GuideRules.FLOWS (presentation only)
}

-- [M4] A chest tier: fixed and visible from the moment the chest appears. Model is a
-- ServerStorage.LootModels child. Weight 0 never spawns (the Streak gift chest and, from cycle 12,
-- the Chart chest).
export type TreasureType = {
	Id: string,
	DisplayName: string,
	Model: string,
	Value: number,
	Weight: number,
}

-- [cycle 12] An isle a chart can name. One row until M5 adds isles (and moves their moor points here).
export type Isle = {
	Id: string,
	DisplayName: string,
	Icon: string,
}

-- [cycle 12] One day's chart: the row whose DayMod equals PlayerData.today() % #DailyCharts.
export type DailyChart = {
	DayMod: number,
	IsleId: string, -- a Content.Isles key
	DigSpotId: string, -- the DigSpotId attribute of one DigSpot-tagged mound
	BonusTypeId: string, -- a weight-0 TreasureTypes row, never Streak
}

-- [cycle 15, M5b] One voyage per server mode: the row whose FromMode is this server's ServerMode.
export type Voyage = {
	Id: string,
	DisplayName: string,
	Glyph: string,
	FromMode: string, -- "Harbor" or "OpenSea"
	NeedsGraduation: boolean,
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

local function indexById<T>(rows: { T }, idOf: (T) -> string): { [string]: number }
	local byId: { [string]: number } = {}
	for index, row in rows do
		local id = idOf(row)
		assert(byId[id] == nil, "Content: duplicate row Id " .. id)
		byId[id] = index
	end
	return byId
end

-- A table keyed by Id (AiRoutes): every row's Id must equal its key.
local function assertKeyedById<T>(rows: { [string]: T }, idOf: (T) -> string): { [string]: T }
	for key, row in rows do
		assert(idOf(row) == key, "Content: row keyed " .. key .. " has Id " .. idOf(row))
	end
	return rows
end

local HelmCommands: { HelmCommand } = {
	{ Id = "SailUp", Key = "W", Button = "SailUpButton" },
	{ Id = "SailDown", Key = "S", Button = "SailDownButton" },
	{ Id = "RudderLeft", Key = "A", Button = "RudderLeftButton" },
	{ Id = "RudderRight", Key = "D", Button = "RudderRightButton" },
	{ Id = "RudderCenter", Key = "C", Button = "RudderCenterButton" },
	{ Id = "AnchorToggle", Key = "R", Button = "AnchorButton" },
	{ Id = "LeaveHelm", Key = "Space", Button = "LeaveHelmButton" },
}

local TutorialSteps: { TutorialStep } = {
	{ Id = "Board", Check = "Aboard", Icon = "⚓→", Hint = "Board your ship", Guide = "Board" },
	{ Id = "TakeHelm", Check = "AtHelm", Icon = "☸", Hint = "Take the helm", Guide = "Helm" },
	{
		Id = "SetSail",
		Check = "SailSet",
		Icon = "⛵",
		Hint = "Raise anchor, set sail",
		Guide = "Sail",
	},
	{
		Id = "Gate1",
		Check = "FirstGate",
		Icon = "◎",
		Hint = "Sail through the buoys",
		Guide = "Steer",
	},
	{
		Id = "WalkUnderWay",
		Check = "WalkUnderWay",
		Icon = "👣",
		Hint = "Walk the deck while sailing",
		Guide = "Walk",
	},
	{
		Id = "DropAnchor",
		Check = "AnchoredStopped",
		Icon = "⚓",
		Hint = "Drop anchor",
		Guide = "Anchor",
	},
	{
		Id = "Overboard",
		Check = "OverboardReturn",
		Icon = "🏊",
		Hint = "Jump in, climb the ladder",
		Guide = "Overboard",
	},
	{
		Id = "Finish",
		Check = "CourseComplete",
		Icon = "🏁",
		Hint = "Finish the course",
		Guide = "Steer",
	},
}

local CourseGates: { CourseGate } = {
	{ Index = 1, Name = "Gate1", IsFinish = false },
	{ Index = 2, Name = "Gate2", IsFinish = false },
	{ Index = 3, Name = "Gate3", IsFinish = false },
	{ Index = 4, Name = "FinishGate", IsFinish = true },
}

local Messages: { Message } = {
	{ Id = "GatePassed", Text = "Gate {arg}/{gates}" },
	{ Id = "StepDone", Text = "Step {arg}/{steps} done" },
	{ Id = "CourseComplete", Text = "Course complete in {arg} s" },
	{ Id = "AnchorRaising", Text = "Raising anchor" },
	{ Id = "HarborFull", Text = "The harbor is full right now" },
	{ Id = "ReturnCooldown", Text = "Rescue ready in {arg} s" },
	-- [M2] Kind words only: practice, hit and sunk.
	{ Id = "FightStepDone", Text = "Practice step {arg}/{fightsteps} done" },
	{ Id = "PracticeHit", Text = "Hit! {arg} more to go" },
	{ Id = "PracticeSunk", Text = "Practice ship sunk! ⚓" },
	{ Id = "PracticeBack", Text = "The practice ship is back!" },
	{ Id = "Leak", Text = "Leak! Patch the hole" },
	{ Id = "HolePatched", Text = "Hole patched!" },
	{ Id = "ShipSinking", Text = "Your ship will be back in {arg} s ⚓" },
	{ Id = "ShipBack", Text = "Your ship is back!" },
	-- [M3] TutorialService sends ShipwrightReady Shipwright.ReadyToastDelaySeconds after a live
	-- TreasureComplete (a live FightComplete before M4); PlayerData sends NotSaved for an unsaved
	-- session.
	{ Id = "ShipwrightReady", Text = "The Shipwright is open! 🎨" },
	{ Id = "NotSaved", Text = "Your progress won't be saved this time" },
	-- [M4] TutorialService (TreasureStepDone), BankService (Banked, NotSavingBank, GiftChest),
	-- CargoService and BankService.grantGift (RackFull), CargoService (CargoSaved) and
	-- ShipwrightService (Bought, NeedDoubloons). Positive words only.
	{ Id = "TreasureStepDone", Text = "Treasure step {arg}/{treasuresteps} done" },
	{ Id = "Banked", Text = "+{arg} 🟡 banked!" },
	{ Id = "NotSavingBank", Text = "Can't bank right now: your progress isn't saving" },
	{ Id = "RackFull", Text = "Hold full, bank first" },
	{ Id = "GiftChest", Text = "A gift chest is on your ship! Day {arg} ⭐" },
	{ Id = "CargoSaved", Text = "Your crew saved your treasure! 🧰" },
	{ Id = "Bought", Text = "New look! 🎨" },
	{ Id = "NeedDoubloons", Text = "Find {arg} more 🟡" },
	-- [cycle 12] ChartService (all six); positive words only, no 'tomorrow', no streak.
	{ Id = "ChartReady", Text = "A treasure map is waiting at the board! 🗺" },
	{ Id = "ChartTaken", Text = "Map taken! Sail to the X 🏝" },
	{ Id = "ChartDug", Text = "A chart chest is on your ship! 🧰" },
	{ Id = "ChartDone", Text = "Today's treasure is found! ⭐" },
	{ Id = "ChartAnchorFirst", Text = "Anchor by the jetty, then dig ⚓" },
	{ Id = "NotSavingChart", Text = "Maps are paused: your progress isn't saving" },
	-- [cycle 15, M5b] MatchmakingService (all five); kind words, no player names.
	{ Id = "BankFirst", Text = "Bank your treasure first 🟡" },
	{ Id = "MoorFirst", Text = "Bring your ship home first ⚓" },
	{ Id = "FriendHarborGone", Text = "That harbor is full now ⚓" },
	{ Id = "VoyageFailed", Text = "Couldn't set sail. You're still here ⚓" },
	{ Id = "NotSavingVoyage", Text = "Voyages are paused: your progress isn't saving" },
	-- [cycle 16, M5b2] MatchmakingService: a party member past the party harbor's berths; no names.
	{ Id = "PartyHarborFull", Text = "Your party's harbor is full ⛵" },
	-- [cycle 17, M5c1] The steal layer (StealService, CargoService, BankService); no names, no taunts.
	{ Id = "Raided", Text = "A chest was taken from your ship 🧰" },
	{ Id = "ChestBack", Text = "Your chest is back on your ship! 🧰" },
	{ Id = "ChestFloating", Text = "Your chest is floating. Go get it! 🧰" },
	{ Id = "Salvage", Text = "+{arg} 🟡 salvage for your taken chest" },
	{ Id = "GrabbedChest", Text = "Got one! Take it to your ship ⛵" },
	{ Id = "ChestSlipped", Text = "The chest slipped away 🌊" },
	{ Id = "ProtectionOver", Text = "Your protection is over. Bank often! 🟡" },
	-- [cycle 18, M5c2] StealService; the owner only; no names.
	{ Id = "ProtectedVoyages", Text = "Protected voyages left: {arg} 🛡️" },
	{ Id = "ProtectedShot", Text = "Protected ships can't hit or be hit 🛡️" },
	-- [cycle 19, M5d1] Crews (BankService, CrewService); open-sea servers only; no names.
	{ Id = "CrewShare", Text = "+{arg} 🟡 crew share!" },
	{ Id = "CrewShareMissed", Text = "Not saving: your share went to the crew 🟡" },
	{ Id = "CaptainBanks", Text = "Your captain banks the crew's chests ⛵" },
	{ Id = "CrewJoined", Text = "You joined the crew! ⛵" },
	{ Id = "CrewLeft", Text = "You're sailing your own ship again ⛵" },
	{ Id = "CrewEnded", Text = "Your captain left, so the crew ended ⛵" },
	{ Id = "CrewMateJoined", Text = "A new crewmate is aboard! ⛵" },
	{ Id = "CrewMateLeft", Text = "A crewmate left the crew ⛵" },
}

-- [M2] Rows like HelmCommands. There is no Load row: CannonService loads on sitting and after
-- each reload.
local CannonCommands: { CannonCommand } = {
	{ Id = "AimLeft", Key = "A", Button = "AimLeftButton" },
	{ Id = "AimRight", Key = "D", Button = "AimRightButton" },
	{ Id = "AimUp", Key = "W", Button = "AimUpButton" },
	{ Id = "AimDown", Key = "S", Button = "AimDownButton" },
	{ Id = "Fire", Key = "F", Button = "FireButton" },
	{ Id = "LeaveCannon", Key = "Space", Button = "LeaveCannonButton" },
}

-- [M2] The fight chain, run by TutorialService after TutorialComplete.
local FightSteps: { FightStep } = {
	{
		Id = "SailToSpar",
		Check = "InSparring",
		Icon = "⛵→◎",
		Hint = "Sail to the practice buoy",
		Guide = "Spar",
	},
	{
		Id = "AnchorSpar",
		Check = "AnchoredInSparring",
		Icon = "⚓",
		Hint = "Drop anchor",
		Guide = "Anchor",
	},
	{
		Id = "ManCannon",
		Check = "AtCannon",
		Icon = "🪑",
		Hint = "Man a cannon",
		Guide = "Cannon",
	},
	{ Id = "FirstHit", Check = "FirstHit", Icon = "🎯", Hint = "Aim and fire", Guide = "Fire" },
	{
		Id = "SinkPractice",
		Check = "SankPractice",
		Icon = "🏁",
		Hint = "Sink the practice ship",
		Guide = "Fire",
	},
}

-- [M2] A clockwise hexagon of radius 130 round Balance.Sparring.Center (legs of 130, 60-degree
-- corners). The livery is Sloop.json's Sparring variant: colours no player can equip.
local AiRoutes: { [string]: AiRoute } = {
	Sparring = {
		Id = "Sparring",
		DisplayName = "Practice Ship",
		Livery = { Sail = "E8483B", Stripe = "F5F5F5" },
		Waypoints = {
			Vector3.new(-360, 0, -490),
			Vector3.new(-247, 0, -425),
			Vector3.new(-247, 0, -295),
			Vector3.new(-360, 0, -230),
			Vector3.new(-473, 0, -295),
			Vector3.new(-473, 0, -425),
		},
	},
}

-- The ShipHud buttons the guide can point at ("press this"). Glyphs and key names only: the guide
-- adds no player-visible words.
local GuideButtons: { GuideButton } = {
	{ Id = "ActionButton", Side = "Top" },
	{ Id = "ReturnButton", Side = "Top" },
	{ Id = "AnchorButton", Side = "Top", Command = "AnchorToggle" },
	{ Id = "SailUpButton", Side = "Top", Command = "SailUp" },
	{ Id = "LeaveHelmButton", Side = "Bottom", Command = "LeaveHelm" },
	{ Id = "RudderLeftButton", Side = "AboveRow", Command = "RudderLeft" },
	{ Id = "RudderCenterButton", Side = "AboveRow", Command = "RudderCenter" },
	{ Id = "RudderRightButton", Side = "AboveRow", Command = "RudderRight" },
	-- [M2] The CannonPanel buttons.
	{ Id = "FireButton", Side = "Top", CannonCommand = "Fire" },
	{ Id = "AimLeftButton", Side = "AboveRow", CannonCommand = "AimLeft" },
	{ Id = "AimRightButton", Side = "AboveRow", CannonCommand = "AimRight" },
	{ Id = "AimUpButton", Side = "Top", CannonCommand = "AimUp" },
	{ Id = "AimDownButton", Side = "Bottom", CannonCommand = "AimDown" },
	{ Id = "LeaveCannonButton", Side = "Bottom", CannonCommand = "LeaveCannon" },
}

-- Marker: the on-screen "go here" arrow; Edge: the off-screen arrow; the rest by GuideButtons.Side.
local GuideGlyphs: { [string]: string } = {
	Marker = "▼",
	Edge = "▲",
	Top = "▼",
	Bottom = "▲",
	AboveRow = "▼",
}

-- [M4] The treasure chain, run by TutorialService after FightComplete.
local TreasureSteps: { TreasureStep } = {
	{
		Id = "SailToIsle",
		Check = "NearIsle",
		Icon = "⛵→🏝",
		Hint = "Sail to Treasure Isle",
		Guide = "Isle",
	},
	{
		Id = "MoorIsle",
		Check = "MooredAtIsle",
		Icon = "⚓",
		Hint = "Drop anchor by the jetty",
		Guide = "Anchor",
	},
	{
		Id = "FindChest",
		Check = "HasChest",
		Icon = "🧰",
		Hint = "Go ashore, find a chest",
		Guide = "Chest",
	},
	{
		Id = "StowChest",
		Check = "ChestStowed",
		Icon = "📦",
		Hint = "Stow it at the hatch",
		Guide = "Stow",
	},
	{
		Id = "SailHome",
		Check = "MooredAtHarbor",
		Icon = "🏠",
		Hint = "Sail home, drop anchor",
		Guide = "Home",
	},
	{ Id = "BankIt", Check = "Banked", Icon = "🟡", Hint = "Bank your treasure", Guide = "Bank" },
}

-- [M4] Chest tiers, keyed by Id. Fixed and shown before pickup; every tier has the same glow.
-- The expected value of a spawned chest is 92.5. Streak and Chart (Weight 0) never spawn;
-- BankService.grantGift / grantChart claim them and CargoService.stowGift / stowChart place them.
local TreasureTypes: { [string]: TreasureType } = {
	Small = {
		Id = "Small",
		DisplayName = "Small chest",
		Model = "ChestSmall",
		Value = 50,
		Weight = 70,
	},
	Captain = {
		Id = "Captain",
		DisplayName = "Captain's chest",
		Model = "ChestCaptain",
		Value = 150,
		Weight = 25,
	},
	Gilded = {
		Id = "Gilded",
		DisplayName = "Gilded chest",
		Model = "ChestGilded",
		Value = 400,
		Weight = 5,
	},
	Streak = {
		Id = "Streak",
		DisplayName = "Gift chest",
		Model = "ChestCaptain",
		Value = 100,
		Weight = 0,
	},
	-- [cycle 12] The daily chart chest: the Captain tier and value, fixed every day.
	Chart = {
		Id = "Chart",
		DisplayName = "Chart chest",
		Model = "ChestCaptain",
		Value = 150,
		Weight = 0,
	},
}

-- [cycle 12] The isles a chart can name, keyed by Id.
local Isles: { [string]: Isle } = {
	TreasureIsle = { Id = "TreasureIsle", DisplayName = "Treasure Isle", Icon = "🏝" },
}

-- [cycle 12] One row per DayMod (PlayerData.today() % #DailyCharts). Every row names the same
-- fixed-value Chart row, so no day is worth more than another.
local DailyCharts: { DailyChart } = {
	{ DayMod = 0, IsleId = "TreasureIsle", DigSpotId = "Dig1", BonusTypeId = "Chart" },
	{ DayMod = 1, IsleId = "TreasureIsle", DigSpotId = "Dig3", BonusTypeId = "Chart" },
	{ DayMod = 2, IsleId = "TreasureIsle", DigSpotId = "Dig2", BonusTypeId = "Chart" },
	{ DayMod = 3, IsleId = "TreasureIsle", DigSpotId = "Dig4", BonusTypeId = "Chart" },
}

-- [cycle 15, M5b] One voyage per server mode: the GoButton shows the row whose FromMode is ServerMode.
local Voyages: { Voyage } = {
	{
		Id = "OpenSea",
		DisplayName = "Open sea",
		Glyph = "🌊",
		FromMode = "Harbor",
		NeedsGraduation = true,
	},
	{
		Id = "Harbor",
		DisplayName = "Harbor",
		Glyph = "🏠",
		FromMode = "OpenSea",
		NeedsGraduation = false,
	},
}

-- [M3] The four look slots. The 13 M3 rows cost 0 forever; M4 appends priced rows.
local LoadoutSlots: { LoadoutSlot } = {
	{
		Id = "HullStripe",
		Field = "hullPaint",
		OwnedSet = "ownedCosmetics",
		Default = "HarborBlue",
		Icon = "🎨",
	},
	{
		Id = "SailPattern",
		Field = "sails",
		OwnedSet = "ownedCosmetics",
		Default = "Canvas",
		Icon = "⛵",
	},
	{
		Id = "Figurehead",
		Field = "figurehead",
		OwnedSet = "ownedCosmetics",
		Default = "Gull",
		Icon = "🐬",
	},
	{ Id = "Flag", Field = "flag", OwnedSet = "ownedCosmetics", Default = "Crew", Icon = "🚩" },
}

-- [M3] Colour only, on the two HullStripe Parts.
local HullStripes: { LoadoutOption } = {
	{ Id = "HarborBlue", DisplayName = "Blue", Color = "2E6FB5", PriceDoubloons = 0 },
	{ Id = "CoralRed", DisplayName = "Coral", Color = "D9534F", PriceDoubloons = 0 },
	{ Id = "KelpGreen", DisplayName = "Kelp", Color = "3E8E5E", PriceDoubloons = 0 },
	{ Id = "SunGold", DisplayName = "Gold", Color = "E0A526", PriceDoubloons = 0 },
	-- [M4] Appended, so the M3 option indices are unchanged. A Small chest buys a colour.
	{ Id = "Mint", DisplayName = "Mint", Color = "7FD6B0", PriceDoubloons = 50 },
	{ Id = "Plum", DisplayName = "Plum", Color = "8E5AA8", PriceDoubloons = 50 },
	{ Id = "Midnight", DisplayName = "Night", Color = "2B3A67", PriceDoubloons = 150 },
}

-- [M3] Colour only, a solid colour on SailFull, SailHalf and SailFurled.
local SailPatterns: { LoadoutOption } = {
	{ Id = "Canvas", DisplayName = "Canvas", Color = "F2EBDD", PriceDoubloons = 0 },
	{ Id = "Sky", DisplayName = "Sky", Color = "7FC4EC", PriceDoubloons = 0 },
	{ Id = "Sunset", DisplayName = "Sunset", Color = "F6B38A", PriceDoubloons = 0 },
	-- [M4] Appended.
	{ Id = "Lemon", DisplayName = "Lemon", Color = "F7E08A", PriceDoubloons = 50 },
	{ Id = "Lilac", DisplayName = "Lilac", Color = "C9B6E4", PriceDoubloons = 150 },
}

-- [M3] Icon only; the model is ServerStorage.ShipParts.Figureheads.<Id>.
local Figureheads: { LoadoutOption } = {
	{ Id = "Gull", DisplayName = "Gull", Icon = "🐦", PriceDoubloons = 0 },
	{ Id = "Dolphin", DisplayName = "Dolphin", Icon = "🐬", PriceDoubloons = 0 },
	{ Id = "Turtle", DisplayName = "Turtle", Icon = "🐢", PriceDoubloons = 0 },
	-- [M4] Appended; the model is ShipParts.Figureheads.Seahorse. A Gilded chest buys it.
	{ Id = "Seahorse", DisplayName = "Seahorse", Icon = "🐴", PriceDoubloons = 400 },
}

-- [M3] Icon and Color: the tile shows the glyph on a swatch of the flag colour. Emblems are voxel
-- unions (ServerStorage.ShipParts.FlagEmblems.<EmblemId>), never decals.
local Flags: { LoadoutOption } = {
	{ Id = "Crew", DisplayName = "Plain", Icon = "🚩", Color = "2E6FB5", PriceDoubloons = 0 },
	{
		Id = "Star",
		DisplayName = "Star",
		Icon = "★",
		Color = "2E6FB5",
		EmblemId = "Star",
		PriceDoubloons = 0,
	},
	{
		Id = "Wave",
		DisplayName = "Wave",
		Icon = "〰",
		Color = "3E8E5E",
		EmblemId = "Wave",
		PriceDoubloons = 0,
	},
	-- [M4] Appended, with no emblem.
	{
		Id = "Sunrise",
		DisplayName = "Sunrise",
		Icon = "☀",
		Color = "F6B38A",
		PriceDoubloons = 150,
	},
}

-- [M3] The same row lists, keyed by slot Id.
local LoadoutOptions: { [string]: { LoadoutOption } } = {
	HullStripe = HullStripes,
	SailPattern = SailPatterns,
	Figurehead = Figureheads,
	Flag = Flags,
}

-- [M4] The 13 M3 look rows, free forever: no equipped look ever loses ownership, so nothing is
-- grandfathered.
local M3_FREE_IDS: { string } = table.freeze({
	"HarborBlue",
	"CoralRed",
	"KelpGreen",
	"SunGold",
	"Canvas",
	"Sky",
	"Sunset",
	"Gull",
	"Dolphin",
	"Turtle",
	"Crew",
	"Star",
	"Wave",
})

-- [M4] The owned sets a priced row may live in: PlayerData's SET_FIELDS keys.
local PRICED_OWNED_SETS: { [string]: boolean } = table.freeze({
	ownedCosmetics = true,
	ownedWeapons = true,
})

-- [M4] The only chest models ServerStorage.LootModels holds.
local CHEST_MODELS: { [string]: boolean } = table.freeze({
	ChestSmall = true,
	ChestCaptain = true,
	ChestGilded = true,
})

local function isWholeAtLeast(value: unknown, least: number): boolean
	return type(value) == "number"
		and value == value
		and math.abs(value) ~= math.huge
		and value % 1 == 0
		and value >= least
end

-- [M3] Content asserts at require time: a bad row stops the boot.
do
	local seenOptionIds: { [string]: string } = {}
	local priceOf: { [string]: number } = {}
	for _, slot in LoadoutSlots do
		local options = LoadoutOptions[slot.Id]
		assert(options ~= nil and #options > 0, "Content: slot " .. slot.Id .. " has no options")
		local hasDefault = false
		for _, row in options do
			assert(
				seenOptionIds[row.Id] == nil,
				"Content: option Id " .. row.Id .. " is not unique across the look slots"
			)
			seenOptionIds[row.Id] = slot.Id
			if row.Id == slot.Default then
				hasDefault = true
			end
			assert(
				row.Color == nil or string.match(row.Color, "^%x%x%x%x%x%x$") ~= nil,
				"Content: option " .. row.Id .. " has a bad Color"
			)
			-- [M4] Replaces the M3 "every price is 0" assert.
			assert(
				isWholeAtLeast(row.PriceDoubloons, 0),
				"Content: option " .. row.Id .. " has a bad PriceDoubloons"
			)
			assert(
				row.Id ~= slot.Default or row.PriceDoubloons == 0,
				"Content: slot " .. slot.Id .. "'s Default " .. row.Id .. " has a price"
			)
			assert(
				row.PriceDoubloons == 0 or PRICED_OWNED_SETS[slot.OwnedSet] == true,
				"Content: priced option " .. row.Id .. " sits in a slot with no owned set"
			)
			priceOf[row.Id] = row.PriceDoubloons
		end
		assert(hasDefault, "Content: slot " .. slot.Id .. " lacks its Default " .. slot.Default)
	end
	for _, id in M3_FREE_IDS do
		assert(priceOf[id] == 0, "Content: M3 option " .. id .. " must stay free")
	end
	for slotId in LoadoutOptions do
		local found = false
		for _, slot in LoadoutSlots do
			if slot.Id == slotId then
				found = true
			end
		end
		assert(found, "Content: LoadoutOptions." .. slotId .. " has no LoadoutSlots row")
	end
	-- [M4] Chest tiers: whole values above 0, whole weights of at least 0, at least one spawnable
	-- row, a Streak row that never spawns, and only the three LootModels.
	local anySpawnable = false
	for id, row in TreasureTypes do
		assert(isWholeAtLeast(row.Value, 1), "Content: TreasureTypes." .. id .. " has a bad Value")
		assert(
			isWholeAtLeast(row.Weight, 0),
			"Content: TreasureTypes." .. id .. " has a bad Weight"
		)
		assert(
			CHEST_MODELS[row.Model] == true,
			"Content: TreasureTypes." .. id .. " has a bad Model"
		)
		if row.Weight > 0 then
			anySpawnable = true
		end
	end
	assert(anySpawnable, "Content: no TreasureTypes row can spawn")
	assert(
		TreasureTypes.Streak ~= nil and TreasureTypes.Streak.Weight == 0,
		"Content: TreasureTypes.Streak must exist with Weight 0"
	)
	-- [cycle 12] Charts: DayMod covers 0..#DailyCharts - 1 once each; every IsleId is an Isles key; every
	-- DigSpotId is a non-empty string; every BonusTypeId is a weight-0 TreasureTypes row that is not Streak.
	assert(#DailyCharts >= 1, "Content: DailyCharts is empty")
	local seenMods: { [number]: boolean } = {}
	for index, row in DailyCharts do
		assert(
			isWholeAtLeast(row.DayMod, 0) and row.DayMod < #DailyCharts and not seenMods[row.DayMod],
			"Content: DailyCharts[" .. index .. "] has a bad or repeated DayMod"
		)
		seenMods[row.DayMod] = true
		assert(
			Isles[row.IsleId] ~= nil,
			"Content: DailyCharts[" .. index .. "] names an unknown isle"
		)
		assert(
			type(row.DigSpotId) == "string" and row.DigSpotId ~= "",
			"Content: DailyCharts[" .. index .. "] has no DigSpotId"
		)
		local bonus = TreasureTypes[row.BonusTypeId]
		assert(
			bonus ~= nil and bonus.Weight == 0 and row.BonusTypeId ~= "Streak",
			"Content: DailyCharts[" .. index .. "] needs a weight-0, non-Streak BonusTypeId"
		)
	end
	-- [cycle 15, M5b] Voyages: each FromMode is "Harbor" or "OpenSea" with exactly one row per mode,
	-- every Id, DisplayName and Glyph is a non-empty string, and NeedsGraduation is a boolean.
	local voyageModes: { [string]: number } = { Harbor = 0, OpenSea = 0 }
	for index, row in Voyages do
		local seen = voyageModes[row.FromMode]
		assert(seen ~= nil, "Content: Voyages[" .. index .. "] has a bad FromMode")
		voyageModes[row.FromMode] = seen + 1
		for _, text in { row.Id, row.DisplayName, row.Glyph } do
			assert(
				type(text) == "string" and text ~= "",
				"Content: Voyages[" .. index .. "] has an empty Id, DisplayName or Glyph"
			)
		end
		assert(
			type(row.NeedsGraduation) == "boolean",
			"Content: Voyages[" .. index .. "] has a bad NeedsGraduation"
		)
	end
	for mode, count in voyageModes do
		assert(count == 1, "Content: Voyages needs exactly one row from " .. mode)
	end
end

-- [cycle 18, M5c2] Client-only hint text: StealView writes it into a shown StealPrompt's ObjectText on that
-- client only. No names.
local StealHints: { [string]: string } = {
	EndsProtection = "Ends your protection 🛡️",
}

local Content = {
	HelmCommands = HelmCommands,
	TutorialSteps = TutorialSteps,
	CourseGates = CourseGates,
	Messages = Messages,
	GuideButtons = GuideButtons,
	GuideGlyphs = GuideGlyphs,
	CannonCommands = CannonCommands,
	FightSteps = FightSteps,
	AiRoutes = assertKeyedById(AiRoutes, function(row: AiRoute): string
		return row.Id
	end),
	LoadoutSlots = LoadoutSlots,
	HullStripes = HullStripes,
	SailPatterns = SailPatterns,
	Figureheads = Figureheads,
	Flags = Flags,
	LoadoutOptions = LoadoutOptions,
	TreasureSteps = TreasureSteps,
	TreasureTypes = assertKeyedById(TreasureTypes, function(row: TreasureType): string
		return row.Id
	end),
	Isles = assertKeyedById(Isles, function(row: Isle): string
		return row.Id
	end),
	DailyCharts = DailyCharts,
	Voyages = Voyages, -- [cycle 15, M5b]
	StealHints = StealHints, -- [cycle 18, M5c2]
	-- Derived lookups (Id -> row index), built once from the rows above.
	HelmCommandIndex = indexById(HelmCommands, function(row: HelmCommand): string
		return row.Id
	end),
	TutorialStepIndex = indexById(TutorialSteps, function(row: TutorialStep): string
		return row.Id
	end),
	MessageIndex = indexById(Messages, function(row: Message): string
		return row.Id
	end),
	GuideButtonIndex = indexById(GuideButtons, function(row: GuideButton): string
		return row.Id
	end),
	CannonCommandIndex = indexById(CannonCommands, function(row: CannonCommand): string
		return row.Id
	end),
	FightStepIndex = indexById(FightSteps, function(row: FightStep): string
		return row.Id
	end),
	LoadoutSlotIndex = indexById(LoadoutSlots, function(row: LoadoutSlot): string
		return row.Id
	end),
	TreasureStepIndex = indexById(TreasureSteps, function(row: TreasureStep): string
		return row.Id
	end),
	VoyageIndex = indexById(Voyages, function(row: Voyage): string
		return row.Id
	end),
}

export type Content = typeof(Content)

return deepFreeze(Content)
