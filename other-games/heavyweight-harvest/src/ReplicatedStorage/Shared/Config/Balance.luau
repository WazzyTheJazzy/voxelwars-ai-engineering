--!strict
-- Balance: every tunable of Giant Pumpkin in one frozen table (architecture, Config (Balance); the Drop 1
-- keys come from architecture-v2 B12, the Drop 2 keys from architecture-v2-drop2 B12; each weigh-off
-- client key arrives with the module that reads it). New content is a row in Content, never a new key.
-- Drop 3 (architecture-v2-drop3 C3): the flight arc's range, the Country table (CountrysideLife),
-- the Country sounds and their sound group, and the retuned distances.
-- Drop 4 (architecture-v2-drop4 Config): the Season and Standings tables (the Prize Pumpkin
-- Season's rules; its calendar is the Content.Seasons row), the Season_Tend and Season_Face
-- cooldowns, and the Jack-o'-Lantern look's end moved to Mon 2 Nov 00:00 UTC.
-- Drop 4.1 (architecture-v2-drop4-1 Config): the Loading, Folk and FolkTalk tables (the loading
-- programme, the fair's people and their lines), read by the client only. LoadingScreen's two boot
-- literals (its hard cap and its Skip delay) stay in that script, because they must hold before
-- this module can arrive.
-- Drop 4.1.1 (buglist #89, experience handoff 179): the RowYield table (the HUD's top row yields to
-- the fair's lines), read by the client only (Hud, FairLife).
-- Drop 4.1.3 (experience handoff 200 H11): Bubble.TagGapPx (Say hello's button beside a name
-- tag) and the Cat table (Marmalade's tail and glance), read by the client only (ActionBubble,
-- FairLife).
-- Drop 4.1.4 "Marmalade's rounds" (experience report 206, art/board-cat; reports 209 and 211): the
-- Cat table's rounds, poses' dials, Pip's beat and the hearts, and Audio.CatBell, read by the
-- client only (CatRules, StallCat, FairLife).
-- Drop 5 "The fair's games" (architecture-v2-drop5 Config (Balance), rebase 185 Config, report
-- 217 F1; the Game Master's scope of 2026-10-24, the core games): the four Fair_* cooldowns,
-- the FairCard, Fair, Regatta, Guess, Ducks and Prop tables, Bubble.OfferRank,
-- Ui.OptionalGuiWaitSeconds, Folk.SignStoryMaxChars and five Audio rows. Fair.LiveEnabled is the
-- live switch (rebase 185, Protection, option D): false while Drop 5 is built, so a live server
-- keeps every fair game shut; the Game Master's last preflight write turns it on. Each game's
-- reach is its Content.FairGames row's reachStuds (one source). The Tractor Pull (S1), Kite Hill
-- (S2) and the duckling keepsake (S6) came with Drop 5.1 (below), and the cheer's (S4) keys with its
-- own hunk: RemoteCooldowns.Fair_Cheer, Bubble.OfferRank.Cheer and Regatta.CheerStuds.
-- Drop 5's client step (report 231a; experience handoff 228b; the Game Master's ruling on 229b
-- #1): the card's and the rounds' client timings in FairCard and Fair (the punch's second hole,
-- the full card's hold, the introduction's reach, the punch's sync; a start's wait, the panel's
-- entry, the result's delay, grace, timeout and beats, the big button's press and GO words, the
-- ring's splash), Guess.SizeJitterShare (GuessService), Regatta.RushedShare 0.45 (Game Master
-- decision 83, "rhythm beats speed") and Audio's DucklingPeep and DuckJoin.
-- Drop 5's step 3b-2 (report 231c): the steelyard's hold-to-repeat, tick and stick in Guess and
-- the reveal's float; the peep's hold, the join hop, the waddle and the home hop in Ducks; the
-- seat's reach, lift, grace and walk in Prop (GuessStand, Ducklings and PropLife). Review 234b:
-- Prop.SitClearMaxStuds (a seat's bubble clearance, PropLife).
-- Drop 5.1 (report 239, sections 2.1 and 4.7; report 240): the release switch below
-- (Fair.Drop51Enabled and Fair.Drop51Open, read once at load on every VM), FairCard.Holes 4 while
-- open (3 while dark), Regatta.RushedGapSeconds while open (J), the Pull and Kite tables (S1, S2),
-- the keepsake's and the followers' Ducks rows (S6, #116), the props' reaction and ride rows (H,
-- S3), the inputs' send gap and repeat, the guess punch's wait, Bubble.OfferRank.Kite, the three
-- Audio rows of the pull and the kite, Stall.OpenStuds 20 (#85) and no Guess.RevealFloatStuds
-- (#117).
-- Drop 5.2 "the player's feel" (report 260 sections 3.1 and 6.4; Game Master decision 94): the
-- release switch below (Fair.Drop52Enabled and Fair.Drop52Open, read once at load on every VM; a
-- 5.2 row that changes reads its new value only while DROP52_OPEN, so a dark VM keeps 5.1's
-- numbers) and B1's Prop rows (the sit's walk to a seat's front, its stall rule and its hop), which
-- ship lit and never read the switch.
-- Read by Main, every service and the client. Keys marked [cycle 1] hold values the architecture fixed
-- in its template, light or timing notes, so no script carries a magic number. The v1 client's keys
-- (Ui toast, card, shout and come-back timings, Audio.HarvestChimeId) retired with GardenController.

local RunService = game:GetService("RunService")

-- Drop 5.1's release switch (report 239, section 2.1). The release's LAST write sets
-- DROP51_ENABLED true. Studio opens 5.1 unless this ModuleScript carries the attribute DevD51Dark
-- = true (Content.Attributes.DevD51Dark; drill D25b); a live server opens it only once
-- DROP51_ENABLED is true (a live server never reads the attribute). Read once, at load, on every
-- VM, and the attribute replicates with this module, so a client and its server always agree.
local DROP51_ENABLED = true
local DROP51_OPEN = DROP51_ENABLED
	or (RunService:IsStudio() and script:GetAttribute("DevD51Dark") ~= true)

-- Drop 5.2's release switch (report 260, section 3.1; 5.1's pattern above). R-B's LAST write sets
-- DROP52_ENABLED true. Studio opens 5.2 unless this ModuleScript carries the attribute DevD52Dark
-- = true (Content.Attributes.DevD52Dark; drill D45); a live server opens it only once
-- DROP52_ENABLED is true (a live server never reads the attribute). Read once, at load, on every
-- VM, so a client and its server always agree. F1 (the lantern faces), B1 (the sit) and the
-- polish ship lit and never read it.
local DROP52_ENABLED = false
local DROP52_OPEN = DROP52_ENABLED
	or (RunService:IsStudio() and script:GetAttribute("DevD52Dark") ~= true)

local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

-- One sound of the kit (architecture-v2 A3): an asset id, the volume, the PlaybackSpeed, the trim
-- (PlaybackRegion 0..regionEnd seconds; 0 plays the whole take) and whether it loops.
export type AudioRow = {
	id: number,
	volume: number,
	speed: number,
	regionEnd: number,
	looped: boolean,
}

local Balance = {
	-- RateLimiter: the minimum seconds between two calls of one remote by one player.
	RemoteCooldowns = {
		Default = 0.25,
		Garden_Plant = 0.4,
		Garden_Water = 0.4,
		Garden_Harvest = 0.4,
		Garden_Boost = 0.4,
		Shop_BuySeed = 0.15,
		Shop_BuySlot = 1,
		Gift_Claim = 1,
		Season_Tend = 1, -- Drop 4: one press a second
		Season_Face = 1,
		-- Drop 5: the fair's games (a regatta stroke needs 0.45 s to be more than a splash)
		Fair_Start = 1,
		Fair_Input = 0.08,
		Fair_Leave = 0.5,
		Fair_Guess = 1,
		Fair_Cheer = 2, -- Drop 5.1 (S4, report 239 section 4.4): one cheer every 2 s
	} :: { [string]: number },

	-- PlayerData: the store, retries, save cadence, close budget and session lock.
	Data = {
		StoreName = "GiantPumpkinPlayer_v1", -- never renamed after launch (Main asserts it)
		StudioStoreSuffix = "_Studio_",
		RetryAttempts = 3,
		RetryBaseSeconds = 1,
		BudgetWaitSeconds = 1,
		AutosaveSeconds = 60,
		EconomyRetrySeconds = 15,
		CloseBudgetSeconds = 25,
		LockStaleSeconds = 1800,
		LockWaitSeconds = 12,
		LockPollSeconds = 3,
		SaveNowWaitSeconds = 10,
	},

	-- Studio defaults; the ServerStorage attributes DevDataMode and DevStoreTag override them in Studio.
	Dev = {
		StudioDataMode = "Memory",
		StudioStoreTag = "gp1",
		ShowcaseCount = 24, -- [cycle 1] DevHooks Showcase: the playtester's Test 7 pumpkins
	},

	Garden = {
		TickSeconds = 5,
		PatchCount = 6,
		SlotCount = 5,
		GrowthRate = 1,
		PassGrowthRate = 2,
		OfflineCapSeconds = 28800,
		WaterSeconds = 60,
		PassWaterSeconds = 120,
		WaterCooldownSeconds = 60,
		InstantGrowSeconds = 3600,
		MaxInstantGrowsPerPlanting = 3,
		MinRipeAgeSeconds = 30,
		ReachStuds = 16,
		ArrivalHeightStuds = 3,
		ArrivalWaitSeconds = 10, -- [cycle 1] how long placeAtGate waits for a HumanoidRootPart
	},

	Mutation = {
		MaxChance = 0.30,
		AgeTauSeconds = 7200,
		GuaranteedGoldenHarvest = 4,
		GuaranteedMutationId = "golden",
		-- 2026-11-02 00:00 UTC (Drop 4; it was 1 Nov, US Halloween evening): the Jack-o'-Lantern
		-- share drops to 0. The Halloween evenings window in Content.Seasons ends here too.
		FestivalEndsAt = 1793577600,
	},

	Visual = {
		TemplateDiameterStuds = 7,
		BodyHeightStuds = 5,
		MinDiameterStuds = 1,
		MaxDiameterStuds = 12,
		ScaleStepFraction = 0.01,
		TagGapStuds = 2,
		TagMaxDistance = 150,
		RosetteTopStuds = 4.5, -- the flat Rosette pin's top above the template base (world-builder)
		StemRosetteFromLbs = 2000, -- the stem rosette shows (Gold, the ladder colour) from here
		FlightSeconds = 0.6,
		-- Drop 3: a flight lifts clamp(flat span x FlightArcPerStud, FlightArcStuds,
		-- FlightArcMaxStuds) studs (PumpkinLook.flightArcStuds): a long one still lands as a lob.
		FlightArcStuds = 10,
		FlightArcPerStud = 0.14,
		FlightArcMaxStuds = 20,
		ScaleShowSeconds = 6,
		DisplayIdleAfterSeconds = 30, -- then the scale display shows the fair record (never stale)
		ShowFxMaxRate = 10, -- [drop 1] the scale show's particles per second, all emitters (B4, B13)
		RipeBarGrowingHex = "#e2c25a", -- [cycle 1] WeightTag GrowBar.Fill while growing
		RipeBarRipeHex = "#7fc94a", -- [cycle 1] and once ripe
		MutationLightRange = 12, -- [cycle 1] the Moonlit and Jack-o'-Lantern glow (lantern values)
		MutationLightBrightness = 1,
	},

	Shop = {
		WindowSeconds = 300,
		SeedMultiplier = 1000003,
		PityPeriodWindows = 36,
		PityCropId = "atlantic",
		FallbackCropId = "sugarpie",
		FallbackStock = 3,
		FreeSeedCropId = "patch",
		FreeSeedBelowCoins = 20,
		RareToastMinRarity = 3,
		StockCheckSeconds = 1,
	},

	Slots = {
		SlotPrices = { 0, 300, 3000, 50000, 0 },
		PassSlot = 5,
		MaxBoughtSlots = 3,
		PassSignAfterHarvests = 1, -- the pass plot's sign stays hidden until the first weigh-in
	},

	Index = {
		RowRewardMultiplier = 5,
		Columns = { "plain", "frosted", "golden", "moonlit" },
		FestivalColumn = "jack",
	},

	Records = {
		BoardSize = 3,
	},

	Shouts = {
		MinGapSeconds = 15,
		QueueSize = 3,
		RecordMinLbs = 500,
		HeavyLbs = 2000,
		MoonlitMutationId = "moonlit", -- [cycle 1] "any Moonlit" shouts with ShoutMoonlit
	},

	-- The weigh-off (architecture-v2-drop2 B3): rounds of RoundSeconds on server time from OffsetSeconds
	-- (ContestRound.bounds), the boundary check, the ceremony, the prizes and the lanterns. The prize of
	-- place p is max(PlaceMinCoins[p], lbs // PrizeDivisors[p]); everyone else who entered gets
	-- max(ThanksMinCoins, lbs // ThanksDivisor).
	Contest = {
		RoundSeconds = 600, -- a weigh-off every ten minutes
		OffsetSeconds = 150, -- halfway between two cart arrivals (asserted against Shop.WindowSeconds)
		CheckSeconds = 1, -- the boundary check
		CeremonySeconds = 6, -- the frozen podium and the display's weigh-off line
		PrizeDivisors = { 2, 3, 5 }, -- 1st half the lbs in coins, 2nd a third, 3rd a fifth
		PlaceMinCoins = { 40, 25, 15 }, -- a place always beats a thank-you
		ThanksDivisor = 10,
		ThanksMinCoins = 10, -- half a Patch seed at least
		LanternAtShare = { 0, 0.225, 0.45, 0.675, 0.9 }, -- 0:07, 2:15, 4:30, 6:45, 9:00 (the call)
		LanternOneDelaySeconds = 7, -- lantern 1 after the clear
		RehopAtSeconds = 0.6, -- the new round's standings hop on at 6.6, 7.0 and 7.4 s (Podium)
		RehopGapSeconds = 0.4,
		-- The podium (client: Podium). Seconds count from the ContestCeremony row's arrival.
		HopAtSeconds = { 1.4, 0.9, 0.4 }, -- the ceremony's hop by place (1st last)
		FirstHopScale = 1.15, -- 1st hops a little bigger
		NamesAtSeconds = 1.6, -- the host reads the three names
		ClearGapSeconds = 0.15, -- the podium clears at CeremonySeconds, one pumpkin each gap
		ConfettiByPlace = { 18, 12, 10 }, -- 40 per ceremony
		PulseSeconds = 0.6, -- the lantern pulse and the light under 1st
		PulseLightHex = "#ffc46b", -- the lantern colour
		PulseLightRange = 12,
		PulseLightBrightness = 2,
		HopSeconds = 0.6, -- a hop from the scale to a step
		HopArcStuds = 6,
		PodiumHopAfterLandSeconds = 1.8, -- others see the hop with the owner (harvest + 2.4)
		PodiumDisplayShare = 0.6, -- a display pumpkin's share of its real diameter ...
		PodiumMaxDiameterStuds = 5, -- ... kept within these (a 6-stud step)
		PodiumMinDiameterStuds = 1.5,
		GrowerSwapSeconds = 0.3, -- a grower's trolley pumpkin fades as the podium copy pops on
		BellSwings = 3, -- the call: the bell swings 3 times, +-16 degrees, over 1.2 s
		BellSwingSeconds = 1.2,
		BellSwingDegrees = 16,
		RailInViewStuds = 60, -- a new rosette pops on the gate rail once the rail is on screen this near
		RailSparkles = 12,
		-- The result card (client: ContestCard) and the round marker (Hud).
		ResultAtSeconds = 2.4, -- the card shows this long after the ContestCeremony row
		CardHoldSeconds = 4, -- it holds this long, then leaves into the round marker
		CardFirstBeatSeconds = 4, -- a first weigh-off's card holds each of its two beats this long
		-- CardPanelWaitSeconds: a first weigh-off's result (row 27) never drops; it waits for the
		-- panel however long (Game Master decision 25).
		CardPanelWaitSeconds = 20, -- with the stall or satchel open it waits this long, then drops
		-- CardMiniPodiumBeyondStuds: a first weigh-off's card shows the mini podium at any distance
		-- (Game Master decision 31).
		CardMiniPodiumBeyondStuds = 60, -- farther than this from the podium it adds the mini podium
		PurseHoldMaxSeconds = 3.5, -- a named purse holder clears itself after this long
		MarkerGlowSeconds = 1.2, -- the round marker glows this long at the call
		MarkerCaptionSeconds = 4, -- a newcomer's caption under the round marker holds this long
		MarkerCaptionEntries = 3, -- captions show while the kept ContestEntered is below this
	},

	-- The Prize Pumpkin Season (architecture-v2-drop4 A2, Config). Its dates, weeks, evenings and
	-- dressing are the Content.Seasons row (SeasonCalendar reads both). Tend-day k is the k-th UTC
	-- day with a tend; nothing bought ever reaches the Prize Pumpkin.
	Season = {
		TendBaseLbs = 200, -- a day's first tend adds TendBaseLbs + TendStepLbs x (k - 1) ...
		TendStepLbs = 20, -- ... 200 at planting, 920 on tend-day 37
		TendsPerDay = 4, -- tends per UTC day, the first one included
		ExtraTendGapSeconds = 10800, -- an extra tend waits this long after the previous tend
		ExtraTendShare = 0.25, -- an extra tend adds floor(that day's gain x this)
		NeglectLbsPerDay = 50, -- each UTC day with no tend still adds this; it never shrinks
		ReachStuds = 16, -- Garden.ReachStuds' rule, from the bed's TendAnchor
		PrizeMinDiameterStuds = 3, -- D = clamp(PrizeStudsPerCbrtLb x cbrt(lbs), min, max)
		PrizeMaxDiameterStuds = 20,
		PrizeStudsPerCbrtLb = 0.6,
		PrizeCoinsPerLb = 1, -- the Grand Weigh-Off pays the Prize Pumpkin's weight in coins
		CheckSeconds = 1, -- the season clock's pass
		DressingCheckSeconds = 10, -- the dressing swap's pass
		IntroMinPumpkinsSold = 2, -- the season intro waits for this many weigh-ins ...
		IntroIdleSeconds = 3, -- ... and this long idle
		EventPreviewSeconds = 120, -- the event chip names the next evening this long before it
		EventChipMinPumpkinsSold = 1, -- the event chip shows from this many weigh-ins
		LanternNightBrightness = 1.4, -- the fair's lantern lights x this at Lantern Night (client)
		RipeCallBeyondStuds = 40, -- beyond this from the ArrivalPoint, the ripe beacon shows
		TieBreakScale = 1000, -- a race value is lbs x TieBreakScale + tie (0 .. TieBreakScale - 1)
	},

	-- The global races (architecture-v2-drop4 A4; StandingsService). The OrderedDataStores are
	-- PrizeStorePrefix .. season key and RaceStorePrefix .. season key .. "_w" .. week, never
	-- renamed after launch. RaceAllowsInstantGrow: Aiden's pick 2026-10-15, every pumpkin counts in
	-- the weekly race (Instant Grow-boosted ones too); the Prize race is purchase-proof by design.
	Standings = {
		RefreshSeconds = 300, -- the boards and the standings attributes are read this often
		Size = 10, -- rows read per race (the Season tab's lists)
		BoardRows = 5, -- rows on each field board
		WriteMinGapSeconds = 30, -- at most one write per player per store this often
		NameCacheSeconds = 3600, -- a DisplayName is cached this long
		RaceAllowsInstantGrow = true,
		PrizeStorePrefix = "GiantPumpkinPrize_",
		RaceStorePrefix = "GiantPumpkinRace_",
	},

	Tutorial = {
		DoneDelaySeconds = 4,
		DoneStep = 6,
	},

	Monetization = {
		PassRetryAttempts = 3,
		PassRetrySeconds = 2,
		ReceiptLedgerSize = 100,
		ReceiptLoadWaitSeconds = 60, -- ProcessReceipt waits this long for a profile still loading
		PriceRetryRoundSeconds = 60, -- a failed Price_<Key> lookup is tried again this often
	},

	-- The personal-best ribbon ladder (Content.Ribbons rows; RibbonLadder holds the maths).
	Ribbons = {
		CoinsPerRungLb = 1, -- a rung's first-time bonus is its lbs x this ("a ribbon pays its weight")
		GoldRepeatLbs = 1000, -- past the last rung, Gold repeats every this many lbs
		MaxRungsPerHarvest = 40, -- the loop bound; rungs past it in one harvest pass unpaid
	},

	WelcomeBack = {
		MinAwaySeconds = 300, -- no welcome back after a quick rejoin
		MinGainLbs = 1,
		FloatGapSeconds = 0.4,
		BufferSeconds = 30, -- floats wait this long for the patch to bind, then drop
	},

	Goals = {
		HoldSeconds = 60,
		DoneShowSeconds = 2,
		ComeBackSessionSeconds = 480,
		IndexMinFound = 2, -- an Index row is a goal from this many cards (4+: never; a row has 4)
		SwitchMargin = 0.23, -- standing lead a challenger needs to replace an unfinished shown goal
	},

	Gift = {
		PopMinSessionSeconds = 60,
		PopIdleSeconds = 3,
		PopAfterJoinSeconds = 4,
	},

	-- The weigh-in moment (architecture-v2 A2), seconds from the tap unless noted.
	WeighIn = {
		LiftSeconds = 0.3,
		LandAtSeconds = 0.6,
		CountStartSeconds = 0.9,
		CountSeconds = 1.0,
		RibbonAtSeconds = 2.0,
		RibbonGapSeconds = 0.33,
		CoinsAtSeconds = 2.4,
		CoinFlySeconds = 0.5,
		ReturnAtSeconds = 3.0,
		-- The weigh-off additions (architecture-v2-drop2 A3; client: WeighIn).
		HostLineAtSeconds = 1.4, -- the host's line starts here, so it has settled by the ribbon (#22)
		PlaceTagAtSeconds = 2.0, -- the place tag drops from the scale display
		PodiumHopAtSeconds = 2.4, -- a top-three pumpkin hops onto its podium step
		ReturnAtPlacedSeconds = 3.4, -- the camera returns this late when the pumpkin hopped
		QuickSeconds = 1.0,
		StampSeconds = 1.0,
		MaxTicks = 12,
		TickSpeedFrom = 0.9,
		TickSpeedTo = 1.15,
		ConfettiMax = 40,
		MaxRibbonPops = 5,
		CoinFlyCount = 8,
		SkipHintFromHarvest = 2,
		SkipHintToHarvest = 4,
		-- WeighCameraMark is already a framing pose 27 studs out; pull back only 0.5 x D from it
		CameraBaseStuds = 0,
		CameraPerDiameterStuds = 0.5,
		ShowWaitSeconds = 0.5,
		QueueMax = 2,
		FactMaxAgeSeconds = 1,
	},

	-- Motion tokens (architecture-v2 A3).
	Motion = {
		PopSeconds = 0.18,
		SettleSeconds = 0.35,
		LeaveSeconds = 0.2,
		CountMinSeconds = 0.6,
		CountMaxSeconds = 1.2,
		FloatSeconds = 2.5,
		EaseCamSeconds = 0.6,
		SwayDegrees = 2,
		SwellOvershoot = 0.06,
		SwellMinStepFraction = 0.03,
		PlotInvitePulseSeconds = 2.2,
	},

	-- The action bubble and its touch-safe placement.
	Bubble = {
		MoveZoneWidthFraction = 0.4,
		MoveZoneHeightFraction = 0.67,
		JumpZonePxAt390 = 180,
		EdgeMarginPx = 8,
		WalkToTimeoutSeconds = 8,
		TagGapPx = 4, -- Drop 4.1.3 (handoff 200 H4): Say hello's button stands this far off the tag
		-- Drop 5 (rebase 185 A3): the offers' rank by mode, the lower first; within a rank the
		-- nearer offer wins, and a mode with no row ranks last. Kite (1) and Cheer (2) came with
		-- S2 and S4.
		OfferRank = { Game = 1, Kite = 1, Cheer = 2, Prop = 3, Talk = 4 } :: { [string]: number },
	},

	Trail = {
		DotSpacingStuds = 4,
		MaxDots = 16,
		RecomputeStuds = 6,
		RecomputeSeconds = 2,
		ArriveStuds = 8,
		HoverStuds = 0.5,
		FaceSeconds = 0.4, -- a Find seeds press turns the camera's yaw along the trail this long
		FaceMinDegrees = 60, -- ... when the trail's first stretch is more than this off its look
		-- Decision 29 (#70): the Prize Pumpkin's tend turns the camera the same way, and the turn
		-- ends with the giant this far off the screen's centre, beside the avatar, not behind it
		FaceAsideDegrees = 20,
	},

	-- Weight tags: far tags show the weight only.
	Tags = {
		CompactBeyondStuds = 60,
		CheckSeconds = 1,
	},

	Npc = {
		GreetHoldSeconds = 20,
		WaveStuds = 20,
		WaveGapSeconds = 20,
		WatchRadiusStuds = 45,
		WatchSeconds = 4,
		NameDisplayStuds = 50, -- Drop 3: the growers stand 41-46 studs from ViewMark
		LineGapSeconds = 6,
		StrollSeconds = 6,
		FadeSeconds = 0.3,
		PriorityWaitSeconds = 6, -- HostCall and HostWinners wait this long for the line gap
		LineDeferMaxSeconds = 4, -- a line waits this long for the head to clear the HUD row (#22)
	},

	-- Roblox's default R15 Animate ids (verify against a fresh character's Animate script).
	NpcAnimations = {
		Idle = 507766388,
		Wave = 507770239,
		Cheer = 507770677,
		Point = 507770453,
	},

	Stall = {
		OpenStuds = 20, -- the counter's front, its ends, the sign's end and the south side (#85)
		RefreshDelaySeconds = 1,
	},

	-- The seed cart: phases around each restock (NextRestockAt) and its motion.
	Cart = {
		ApproachSeconds = 60,
		UnloadSeconds = 8,
		TurnSeconds = 2, -- buglist #50: it turns round on the spot over the unload's last seconds
		LeaveSeconds = 60, -- Drop 3: home along the 301-stud road at 5 studs/s, as it came
		FadeSeconds = 0.5,
		PonyBobStuds = 0.15,
		WheelDegreesPerStud = 57,
	},

	-- The countryside's life (architecture-v2-drop3 A4, C3; client: CountrysideLife). A near mover
	-- animates only within AnimateWithinStuds of the camera, the MaxNearMovers nearest first; the
	-- sails and the balloon always run. A { low, high } row is a range a timer picks from.
	Country = {
		AnimateWithinStuds = 300,
		MaxNearMovers = 10,
		SailTurnSeconds = 20, -- one turn
		TractorStudsPerSecond = 3, -- headland laps
		TractorPauseSeconds = 4,
		DuckStudsPerSecond = 1,
		CowBobSeconds = 1.2, -- grazing: the head dips CowHeadDegrees and back
		CowBobEverySeconds = { 6, 9 },
		CowHeadDegrees = 25,
		CowTurnDegrees = 30,
		CowTurnEverySeconds = { 30, 60 },
		CornSwayDegrees = 2, -- the wind, on the float token
		GustSwayDegrees = 5,
		GustEverySeconds = { 15, 25 },
		ScarecrowSwayDegrees = 3,
		BalloonLapSeconds = 480,
		BirdCount = 7,
		BirdStudsPerSecond = 12,
		BirdPauseSeconds = { 40, 60 },
		BirdFlapHz = 1.5, -- under 3 Hz
		-- The sound rules (A4): never two Country one-shots within OneShotGapSeconds, none while a
		-- moment runs or within MomentQuietSeconds of it, each key no sooner than its own
		-- MinGapSeconds, and only with the camera inside its HearStuds (its roll-off).
		OneShotGapSeconds = 10,
		MomentQuietSeconds = 2,
		MooHearStuds = 70,
		QuackHearStuds = 45,
		RustleHearStuds = 40,
		CreakHearStuds = 60,
		PutterHearStuds = 50,
		MooMinGapSeconds = 30,
		QuackMinGapSeconds = 20,
		RustleMinGapSeconds = 15,
		GustMinGapSeconds = 40,
		CreakMinGapSeconds = 25,
		PutterMinGapSeconds = 30,
	},

	Sfx = {
		GrowStepMinGapSeconds = 4,
		GrowStepHearStuds = 30,
		RipeHearStuds = 60,
		ClapsMinGapSeconds = 4,
		PitchJitter = 0.04,
		SpotRollOffMaxStuds = 110, -- Drop 3: every gate (100-102 from the scale) hears the crowd
		BellRollOffMaxStuds = 250,
		LanternHearStuds = 30, -- a podium lantern's pluck is heard this near
		GroupVolumes = {
			Ui = 0.8,
			Moments = 1,
			World = 0.9,
			Ambience = 0.6,
			Country = 0.5, -- Drop 3: the countryside's one-shots, under Ambience
		} :: { [string]: number },
	},

	-- The sound kit (architecture-v2 A3): ProSoundEffects ids, every one in content/assets.json verified.
	-- Boost (the Instant Grow token) reuses the verified Moon take, brighter (Game Master, Drop 1).
	Audio = {
		UiTap = { id = 9120917813, volume = 0.35, speed = 1, regionEnd = 0, looped = false },
		UiOpen = { id = 9119195254, volume = 0.35, speed = 1, regionEnd = 0.5, looped = false },
		UiClose = { id = 9119196006, volume = 0.25, speed = 0.85, regionEnd = 0.45, looped = false },
		Plant = { id = 9114083746, volume = 0.5, speed = 1, regionEnd = 0.6, looped = false },
		Water = { id = 9120566187, volume = 0.5, speed = 1, regionEnd = 0, looped = false },
		GrowStep = { id = 9120548220, volume = 0.15, speed = 1, regionEnd = 0, looped = false },
		Ripe = { id = 9117042092, volume = 0.45, speed = 1, regionEnd = 1.4, looped = false },
		Harvest = { id = 9119669074, volume = 0.55, speed = 1, regionEnd = 0.6, looped = false },
		WeighThud = { id = 9126267420, volume = 0.6, speed = 0.8, regionEnd = 0, looped = false },
		-- the count-up ramps PlaybackSpeed from WeighIn.TickSpeedFrom to WeighIn.TickSpeedTo
		WeighTick = { id = 9119717523, volume = 0.25, speed = 0.9, regionEnd = 0, looped = false },
		Ribbon = { id = 9126073318, volume = 0.45, speed = 1, regionEnd = 1.0, looped = false },
		Record = { id = 9119447936, volume = 0.45, speed = 1, regionEnd = 3.0, looped = false },
		Claps = { id = 9113137529, volume = 0.25, speed = 1, regionEnd = 2.0, looped = false },
		Coins = { id = 9113849492, volume = 0.4, speed = 1, regionEnd = 0.8, looped = false },
		Buy = { id = 9125724242, volume = 0.45, speed = 1, regionEnd = 0.5, looped = false },
		Unlock = { id = 9113283950, volume = 0.45, speed = 1, regionEnd = 1.0, looped = false },
		Claim = { id = 9125723704, volume = 0.45, speed = 1, regionEnd = 0, looped = false },
		Restock = { id = 9125485591, volume = 0.5, speed = 1, regionEnd = 1.5, looped = false },
		Sparkle = { id = 9116394545, volume = 0.4, speed = 1, regionEnd = 1.2, looped = false },
		GoalDone = { id = 9116394545, volume = 0.3, speed = 1, regionEnd = 0.5, looped = false },
		Moon = { id = 9116394876, volume = 0.35, speed = 0.85, regionEnd = 1.2, looped = false },
		Frost = { id = 9120296573, volume = 0.4, speed = 1, regionEnd = 1.2, looped = false },
		Jack = { id = 9116224467, volume = 0.4, speed = 0.7, regionEnd = 1.6, looped = false },
		AmbientBirds = { id = 9112831708, volume = 0.25, speed = 1, regionEnd = 0, looped = true },
		AmbientCrowd = { id = 9112766543, volume = 0.3, speed = 1, regionEnd = 0, looped = true },
		CartWheels = { id = 9120872067, volume = 0.35, speed = 1, regionEnd = 0, looped = true },
		Boost = { id = 9116394876, volume = 0.4, speed = 1.15, regionEnd = 1.0, looped = false },
		-- The weigh-off (architecture-v2-drop2 B12). The bell and the fanfare are the Game Master's
		-- picks (reports/v2/43); the fanfare plays whole. The others are takes of the kit's sounds.
		WeighOffBell = { id = 9113421863, volume = 1, speed = 1, regionEnd = 1.5, looped = false },
		WeighOffFanfare = {
			id = 1841173505,
			volume = 0.3,
			speed = 1,
			regionEnd = 0,
			looped = false,
		},
		PodiumHop = { id = 9126267420, volume = 0.3, speed = 1.25, regionEnd = 0, looped = false },
		LanternLight = { id = 9120917813, volume = 0.2, speed = 0.8, regionEnd = 0, looped = false },
		Prize = { id = 9126073318, volume = 0.45, speed = 0.9, regionEnd = 1.0, looped = false },
		Thanks = { id = 9116394545, volume = 0.3, speed = 1, regionEnd = 0.5, looped = false },
		PlaceTag = { id = 9119195254, volume = 0.25, speed = 1, regionEnd = 0.3, looped = false },
		GateSparkle = { id = 9116394545, volume = 0.4, speed = 1, regionEnd = 0.5, looped = false },
		-- The countryside's one-shots (architecture-v2-drop3 C3): the Game Master's picks from
		-- Roblox's licensed libraries (reports/v2/78). CountryMoo and CountryPutter have no
		-- licensed take yet, so their rows stay out (never an id 0) and CountrysideLife skips them.
		CountryQuack = { id = 1845012569, volume = 0.2, speed = 1, regionEnd = 0.8, looped = false },
		CountryRustle = {
			id = 9116258071,
			volume = 0.2,
			speed = 1,
			regionEnd = 2.5,
			looped = false,
		},
		CountryGust = { id = 9114057104, volume = 0.12, speed = 1, regionEnd = 3, looped = false },
		CountryCreak = {
			id = 9120839010,
			volume = 0.18,
			speed = 1,
			regionEnd = 1.5,
			looped = false,
		},
		-- Drop 4.1.4 (report 206): Marmalade's collar bell at each landing (StallCat), a higher take of
		-- the kit's verified "Coins Or Keys Jingle 5". It ships only if Aiden likes it in his playtest
		-- (decision 55): volume 0 silences it.
		CatBell = { id = 9113849445, volume = 0.12, speed = 1.6, regionEnd = 0.25, looped = false },
		-- Drop 5 (architecture-v2-drop5 A13; the Game Master's picks, report 222, each verified in
		-- content/assets.json): the punch, the pennant (a cloth flick, then one small bell: a pair,
		-- because no single take holds both), a round's start and a good regatta stroke, trimmed
		-- as report 222 says. Nobody has listened yet. CountryMoo has no good take, so its row
		-- stays out (never an id 0); the duckling's two rows follow below; the Pull's and the
		-- Kite's come with their follow-up.
		PunchClack = { id = 9118826892, volume = 0.35, speed = 1, regionEnd = 0.3, looped = false },
		PennantFlap = { id = 9113818130, volume = 0.3, speed = 1, regionEnd = 0.3, looped = false },
		PennantBell = { id = 9116223604, volume = 0.25, speed = 1, regionEnd = 0, looped = false },
		GameStart = { id = 9119976843, volume = 0.35, speed = 1, regionEnd = 0, looped = false },
		PaddleSplash = { id = 9117137917, volume = 0.3, speed = 1, regionEnd = 0.4, looped = false },
		-- Drop 5's client step (handoff 228b section 9, report 228 #6): report 222 found no
		-- licensed duckling peep, so a hidden duckling's peep and a found duckling's answer are
		-- the pond's quack (CountryQuack's verified take) pitched up. UNHEARD: nobody has listened
		-- to either yet; the Game Master's ear check keeps or drops each row (a dropped row's
		-- moment plays silent, never an id 0).
		DucklingPeep = {
			id = 1845012569,
			volume = 0.15,
			speed = 1.45,
			regionEnd = 0.8,
			looped = false,
		},
		DuckJoin = { id = 1845012569, volume = 0.3, speed = 1.3, regionEnd = 0.8, looped = false },
		-- Drop 5.1 (report 239 section 4.7; report 222's picks, PreloadAsync Success re-checked
		-- 2026-10-26, each verified in content/assets.json): the pedal's creak and the kite's
		-- flutter loop while they last, the wheel spin plays once. UNHEARD: they wait for Aiden's
		-- ear check (alternates 9113438209, 9118771226 and 9114462805).
		PedalCreak = { id = 9125655166, volume = 0.3, speed = 1, regionEnd = 0, looped = true },
		WheelSpin = { id = 9113312788, volume = 0.35, speed = 1, regionEnd = 0.5, looped = false },
		KiteFlutter = { id = 9114461415, volume = 0.25, speed = 1, regionEnd = 0, looped = true },
	} :: { [string]: AudioRow },

	Camera = {
		ArrivalMatchStuds = 4,
		SpawnSetWithinSeconds = 3,
	},

	Analytics = {
		StudioLogSize = 50, -- the Studio ring buffer DevHooks Analytics reads (drill D8)
	},

	Ui = {
		ButtonHoverLift = 0.06,
		ButtonPressScale = 0.94,
		ButtonHoverSeconds = 0.12,
		ButtonPressSeconds = 0.08,
		PromptDistanceStuds = 12,
		NoticeSeconds = 6,
		OptionalGuiWaitSeconds = 10, -- Drop 5 (rebase 185): FairClient waits for GameGui, CardGui
	},

	-- The loading programme (architecture-v2-drop4-1 A2, A3; ReplicatedFirst.LoadingScreen,
	-- FairShowcase, FairClient's Loading moment). The screen leaves once the first-minute preload
	-- is done or PreloadSeconds have passed since game.Loaded, FairClient has started (or
	-- ClientWaitSeconds have passed since Loaded) and ContentProvider's request queue has read 0
	-- for QueueQuietSeconds in a row (the world's meshes and textures still arrive after Loaded)
	-- or QueueWaitMaxSeconds have passed since the first two held, whatever the queue (a live
	-- server's queue also carries other players' avatars as they join; fix 7b), and once the
	-- programme is drawn it stays at least MinProgrammeSeconds (fix round 7; a Skip leaves
	-- sooner). FairClient ends its Loading moment by MomentCapSeconds at the latest.
	-- FadeSeconds is the leave: the words go at once and the backdrop lifts over it (Quad In),
	-- slowly (fix 7c, Aiden's "6 s plus a slow 3-s fade"), because the engine is still building the
	-- map's unions when the screen leaves and no script can see it; the cap's leave plus the fade
	-- stays inside MomentCapSeconds. The programme settles in on Motion.SettleSeconds and the lead
	-- cross-fades on Motion.EaseCamSeconds (handoff 143); with reduced motion every one is 0.
	Loading = {
		PreloadSeconds = 4,
		ClientWaitSeconds = 3,
		MinProgrammeSeconds = 6, -- about two lead pictures at LeadCycleSeconds
		QueueQuietSeconds = 0.5,
		QueueWaitMaxSeconds = 3,
		MaxRows = 5, -- rows on the page; 4 if 667x375 cannot fit 5 at 44 px (Test 5)
		LeadCycleSeconds = 3, -- the lead picture moves on to the next row this often
		FadeSeconds = 3,
		MomentCapSeconds = 20,
		LeadSwapAt = 0.5, -- the lead's words swap at this fraction of its picture's cross-fade
		SkipPopFrom = 0.9, -- the Skip pops in from this PressScale (Motion.PopSeconds)
		ShimmerSeconds = 1.2, -- the progress shimmer's slide across the track, until Loaded
		ShimmerRestAt = 0.5, -- with reduced motion it rests still here, a fraction of the track
		EveningWeekdayAfterSeconds = 43200, -- an evening further off shows its weekday
		-- the arrival's sounds (Audio keys), images (StarterGui ScreenGuis), area (Map zones,
		-- never the whole Map) and the ReplicatedStorage.Assets folders its clones come from (the
		-- people, the pumpkins and their lantern faces, the trail and the glow ring, the badges
		-- and speech cards, the bursts)
		FirstMinuteSounds = { "UiTap", "Plant", "Water", "Coins", "GrowStep", "Harvest" },
		FirstMinuteGuis = { "HudGui", "ActionGui", "MomentGui" },
		FirstMinuteMap = { "Hub", "Patches", "FairPaths" },
		FirstMinuteAssets = { "People", "PumpkinPreview", "LanternFaces", "Props", "Ui", "Fx" },
	},

	-- The fair's people (architecture-v2-drop4-1 B2-B4, B7; FolkRules, FairFolk, GrowerBeds).
	Folk = {
		NearStuds = 60, -- the tiers by camera distance: Near, Mid, then Far (parked)
		FarStuds = 150,
		MaxAnimatedOnScreen = 12, -- the phone rig budget, the host and the keeper included
		MaxWalking = 6,
		MaxTurning = 3, -- B7's per-frame movers: at most this many people turn at once
		StrollStudsPerSecond = 5, -- a stroll (a player walks 16); every leg's speed stays within
		MinStrollStudsPerSecond = 3.5, -- ... these two
		MaxStrollStudsPerSecond = 7,
		-- The walk and the pivot, measured in play on the installed templates (report 141 #2): a
		-- fresh R15 character's own walk keeps the soles within 0.034 of the floor and covers 6.7
		-- studs a second at AdjustSpeed 1 on a full-size rig; the root stands 3.19 above the soles.
		-- A template's own PivotAboveFeet (the child 2.57) and WalkStudsPerSecond (the child 5.39)
		-- attributes win over these two.
		PivotAboveFeetStuds = 3.19, -- soles on the floor
		WalkAnimationId = 913402848, -- the walk track (507777826 floats and sinks the soles)
		WalkAnimStudsPerSecond = 6.7, -- the walk track plays at speed / this
		TurnReachStuds = 1.5, -- corners turn smoothly (CountrysideLife's ground reach)
		GroupGapStuds = 2.5, -- the child trails the parent this far on the proven line
		CorridorPauseSeconds = 8, -- the longest stand on a Trail corridor (zone 3)
		GatherLeadSeconds = 80, -- at the stage 20 s before the bell (600 - 80 = 520) ...
		GatherHoldSeconds = 14, -- ... and away after the re-hop
		GlanceStuds = 15, -- a glance of 2 s or less, never a stare
		GlanceConeDegrees = 75,
		GlanceSeconds = 1.8,
		GlanceRepeatSeconds = 20,
		HeadTurnDegrees = 60, -- S5: a walker's head glance turns at most this far from its way
		TendNoticeStuds = 30, -- tenders look up as you reach the field
		WaveRepeatSeconds = 180, -- waves stay special
		WaveGapSeconds = 6,
		YieldStuds = 3, -- a walker steps aside when its next 3 studs near your character
		YieldSideStuds = 2,
		CheerStaggerSeconds = 0.4, -- cheers never in unison
		ReactStuds = 45, -- Npc.WatchRadiusStuds
		BestCheerers = 3, -- a few claps for a personal best
		TendCheerStuds = 30, -- one cheer for your tend
		TendPointEverySeconds = { 8, 14 }, -- varied idles: { low, high }
		ChatGestureEverySeconds = { 6, 9 },
		TendFxStuds = 80, -- a grower's tend splash only near the camera
		GrowerRota = { "mabel", "theo", "fern" }, -- S1: FairFolk ids, one walks each round
		SitAnimationId = 2506281703, -- S6 only
		SignStoryMaxChars = 26, -- Drop 5 (report 217 F1): the longest routine line on a bed sign
	},

	-- The fair's people's lines (architecture-v2-drop4-1 B5; FolkTalk): one line on screen at a
	-- time, LineGapSeconds between any two, SpeakerGapSeconds per speaker, never within
	-- HostQuietSeconds of a host or keeper line; LineMinSeconds + LineSecondsPerChar per character
	-- on screen, at most LineMaxSeconds; every line LineMaxChars or fewer.
	FolkTalk = {
		LineGapSeconds = 25,
		SpeakerGapSeconds = 90,
		HostQuietSeconds = 6,
		LineMinSeconds = 4,
		LineMaxSeconds = 6,
		LineSecondsPerChar = 0.05,
		LineMaxChars = 50,
		QuietAfterJoinSeconds = 60, -- the first minute stays Drop 3's ...
		MinTutorialStep = 3, -- ... and so does everything before the first weigh-in
		LongStaySeconds = 600, -- the rate halves (LongStayGapScale) for a player who stays put
		LongStayStuds = 60,
		LongStayGapScale = 2,
		ReactRepeatSeconds = 300, -- a grower's reaction stays rare
		BeatenDelaySeconds = 7, -- after the podium clears
		SayStuds = 40, -- the card's MaxDistance
		ReactSayStuds = 60, -- a reaction line's reach (decision 16 #4)
		TapCooldownSeconds = 5, -- S2
	},

	-- Drop 4.1.1 (buglist #89, handoff 179): the HUD's top row yields to the fair's lines. A piece of
	-- the row (the purse, the goal chip, the round marker with its caption, the event chip) that a
	-- line's footprint overlaps fades to Opacity (the leave token) and comes back (settle) once clear
	-- for HoldSeconds. The engine bubble's footprint is an estimate (FairLife): its text measured,
	-- at most BubbleMaxWidthPx wide, its height wrapped at BubbleWrapPx.
	RowYield = {
		Opacity = 0.2, -- a yielded piece shows at this share of its own opacity ("faint")
		HoldSeconds = 0.6, -- clear this long before a piece comes back
		MarginPx = 6, -- a line's footprint counts this far past its edges
		BubbleMaxWidthPx = 330, -- the engine bubble at its widest (phone frames 03 and 07)
		BubbleWrapPx = 258, -- the text column its height is estimated in (CoreGui: 274 - 2 x 8)
	},

	-- Marmalade, the seed stall's cat (client only: CatRules and StallCat; Pip's beat in FairLife).
	-- Drop 4.1.3 (handoff 200 H9; Aiden's pick "alive"): on his seat his tail flicks
	-- TailSwingDegrees out and back over Motion.FloatSeconds after a rest of TailRestSeconds
	-- { low, high }, and he watches a player within GlanceStuds of his neck (measured flat),
	-- turning at most HeadTurnDegrees, for WatchSeconds, then looks ahead for LookAwaySeconds
	-- { low, high }, so he never stares.
	-- Drop 4.1.4 "Marmalade's rounds" (report 206, art/board-cat; GM decisions 55 and 59): one
	-- outing a CycleSeconds cycle of the server clock, inside OutingWindow { from, to } seconds of
	-- it, its draw seeded by Seed + the cycle's number; Pip about PetChance of them. He walks at
	-- WalkStudsPerSecond and rubs along the post at RubStudsPerSecond, his legs (LegStuds long)
	-- swinging StrideDegrees (RubStrideDegrees on a rub), so a stride is 4 * LegStuds *
	-- sin(StrideDegrees) and his paws never skate. He turns in place at TurnDegreesPerSecond where a
	-- corner is sharper than CornerMaxDegrees, gentler ones over CornerStuds. His sit tips him
	-- SitTiltDegrees and drops him SitDropStuds; lying for Pip drops him LoafDropStuds (the poses are
	-- Content.CatPoses; CatRules checks these three against them). While he watches you he blinks
	-- for BlinkSeconds every BlinkEverySeconds { low, high }; your own avatar within YieldStuds of
	-- him, his way or his landing moves him up to YieldSideStuds aside, on your screen only. HopDown
	-- and HopUp are the hops' beats (seconds) and arcs (Lift: studs over the straight line at the
	-- middle); Pet is the loaf (lying down, each stroke, the strokes, the stretch). Pip starts
	-- StartSeconds after the cat lands, turns and steps over TurnSeconds, walks his lane at
	-- WalkStudsPerSecond (his walk track blending in and out over WalkFadeSeconds, let go that long
	-- before each end of the lane), reaches A > B over StrokeReachSeconds of each stroke, and his
	-- four joints take these turns over his Animator's pose (degrees, CFrame.Angles about the
	-- listed axes in order); leaning in and out, his shoulder and elbow pass the Lift turns at
	-- LiftLean and the Over turns at OverLean (shares of the lean), so his hand clears the Counter.
	-- Each stroke sends up one heart (at most HeartsAtOnce): it starts HeartAboveStuds over his
	-- head, pops in from HeartPopFrom, rises HeartRiseStuds over HeartSeconds and fades. Each
	-- landing rings Audio.CatBell, heard within BellHearStuds; a floor landing puffs LandDust specks.
	Cat = {
		GlanceStuds = 12,
		HeadTurnDegrees = 60,
		WatchSeconds = 4,
		LookAwaySeconds = { 3, 6 },
		TailSwingDegrees = 12,
		TailRestSeconds = { 4, 8 },
		CycleSeconds = 75,
		OutingWindow = { 22, 62 },
		Seed = 4140,
		PetChance = 0.5,
		WalkStudsPerSecond = 2.25,
		RubStudsPerSecond = 1.2,
		StrideDegrees = 28,
		RubStrideDegrees = 20,
		LegStuds = 0.8,
		TurnDegreesPerSecond = 300,
		CornerStuds = 0.6,
		CornerMaxDegrees = 45,
		SitTiltDegrees = 35,
		SitDropStuds = 0.57,
		LoafDropStuds = 0.6,
		BlinkEverySeconds = { 8, 14 },
		BlinkSeconds = 0.6,
		YieldStuds = 1.6,
		YieldSideStuds = 1.0,
		HeartRiseStuds = 1.2,
		HeartSeconds = 1.2,
		HeartPopFrom = 0.6,
		-- tuned on his loaf (report 210): the heart starts 0.04 studs over his ear tips
		HeartAboveStuds = 0.4,
		HeartsAtOnce = 2,
		BellHearStuds = 30,
		LandDust = 2,
		HopDown = { Rise = 0.35, Turn = 0.3, Crouch = 0.25, Air = 0.42, Land = 0.15, Lift = 1.5 },
		HopUp = { Turn = 0.3, Crouch = 0.3, Air = 0.5, Land = 0.15, Lift = 1.8 },
		Pet = { LieSeconds = 0.5, StrokeSeconds = 1.1, Strokes = 3, StretchSeconds = 1.0 },
		Pip = {
			StartSeconds = 0.2,
			WalkStudsPerSecond = 3.5,
			WalkFadeSeconds = 0.2,
			TurnSeconds = 0.35,
			StrokeReachSeconds = 0.7,
			-- fitted in play over his Idle (report 210): the palm stays on the cat's back, 0.08 studs
			-- at most from the stroke's ends and 0.05 from the back's line between them
			Waist = { axes = "yx", degrees = { -18.7, -4.4 } },
			Neck = { axes = "yx", degrees = { -14, -10 } },
			ShoulderStart = { axes = "xzy", degrees = { 46.9, 6.9, -8.6 } },
			ShoulderEnd = { axes = "xzy", degrees = { 69.2, 18.3, -33.8 } },
			ElbowStart = { axes = "x", degrees = { 72.2 } },
			ElbowEnd = { axes = "x", degrees = { 32.9 } },
			-- fitted in play (report 210): his arm swings back and bends (Lift), comes forward
			-- still bent over the counter (Over), then reaches down to A; no arm part enters the
			-- Counter on the way
			LiftLean = 0.3,
			LiftShoulder = { axes = "xzy", degrees = { -25, 0, 0 } },
			LiftElbow = { axes = "x", degrees = { 110 } },
			OverLean = 0.65,
			OverShoulder = { axes = "xzy", degrees = { 40, 0, 0 } },
			OverElbow = { axes = "x", degrees = { 110 } },
		},
	},

	-- Drop 5: the Fair Card (architecture-v2-drop5 A1, A2, A12; FairRules, FairCardService, the
	-- client's FairCard and GoalPicker). Holes holes fill a day's card, from any games; the
	-- featured game's first clear punches FeaturedPunches. Holes is 4 while Drop 5.1 is open (the
	-- blueprint's card: the featured game and two others) and 3 while it is dark (Drop 5's cut row,
	-- "With S1 also cut, 3 games and Holes 3"; report 239 section 3). A new pennant pays
	-- PennantCoins[tier] once ever. Outside the season the card's introduction waits for
	-- IntroMinPumpkinsSold weigh-ins, then for IntroIdleSeconds idle, and spotlights the chip for
	-- IntroSpotlightSeconds; the chip stands at GoalBase + GoalPerHole x holes. The fair pauses
	-- from FinalePauseBeforeSeconds before the Grand Weigh-Off to FinalePauseAfterSeconds after it
	-- (FairRules.pausedAt). The punch moment holds PunchHoldSeconds from its first hole's pop; a
	-- featured punch's second hole pops SecondHoleSeconds after the first, and a full card holds
	-- FullHoldSeconds more after its prize flies (handoff 228b 3.2). The introduction plays only
	-- within IntroArrivalStuds of the own ArrivalPoint (A1). A change to the card's holes with no
	-- punch row PunchSyncSeconds behind it (a new day) shows at once. A guess's punch waits
	-- GuessPunchAfterSeconds after its reveal shows, GuessPunchWaitSeconds at most (234b #11).
	FairCard = {
		Holes = if DROP51_OPEN then 4 else 3,
		FeaturedPunches = 2,
		PennantCoins = { 100, 250, 500 }, -- the first ribbon rungs' scale
		IntroMinPumpkinsSold = 3,
		IntroIdleSeconds = 3,
		IntroSpotlightSeconds = 60, -- one hold of the chip
		GoalBase = 0.40,
		GoalPerHole = 0.15,
		FinalePauseBeforeSeconds = 600, -- 17:50 to 18:20 UTC on the finale's day
		FinalePauseAfterSeconds = 1200,
		PunchHoldSeconds = 0.9,
		SecondHoleSeconds = 0.12,
		FullHoldSeconds = 1.2,
		IntroArrivalStuds = 40,
		PunchSyncSeconds = 0.5,
		GuessPunchAfterSeconds = 1.2,
		GuessPunchWaitSeconds = 6,
	},

	-- Drop 5: what the fair's games share. LiveEnabled is the live switch (rebase 185, Protection,
	-- option D): a live server opens the games (FairCardService.isOpen and ReplicatedStorage
	-- FairOpen) only once it is true; Studio is open unless ServerStorage DevSimulateLive is true.
	-- The fair's pass runs every PassSeconds (FairCardService's day, featured game, pause, prize and
	-- FairOpen; GuessService's reveals). The game services simulate every TickSeconds and publish
	-- every PublishSeconds; a client draws others' boats within RenderWithinStuds of its camera and
	-- others' ducklings within ParadeWithinStuds; after a round the server pivots a rider still more
	-- than ExitPivotBeyondStuds from the exit mark onto it.
	-- The client (FairPlay, report 231a; A3, handoff 228b section 2): a start the server takes
	-- turns FairRound within StartWaitSeconds (else the bubble comes back); the panel comes in
	-- PanelInSeconds after the camera starts its ease; a round's result card shows
	-- ResultAfterSeconds after its row (the finish moment first), a round the server ended waits
	-- ResultGraceSeconds for its row, and a card nobody answers ends the round after
	-- ResultTimeoutSeconds; the count ticks at most every ResultTickSeconds, a pennant's stars pop
	-- StarGapSeconds apart and its bell follows its flick by BellAfterFlapSeconds. The big button
	-- presses to PressScale over PressSeconds, says the GO words GoWordsSeconds, and a splash's
	-- ring colour shows SplashFlashSeconds. Drop 5.1: Drop51Enabled is the release switch and
	-- Drop51Open whether 5.1 is open on this VM (both above, at load); FairPlay sends an input at
	-- most every InputGapSeconds and repeats the current state every InputRepeatSeconds while a
	-- round plays, so a state the limiter drops comes back within InputRepeatSeconds.
	Fair = {
		LiveEnabled = true,
		Drop51Enabled = DROP51_ENABLED,
		Drop51Open = DROP51_OPEN,
		-- Drop 5.2 (report 260 section 3.1): its switch and whether 5.2 is open on this VM (both
		-- above, at load); a client site reads Drop52Open == true, so an absent key reads dark
		Drop52Enabled = DROP52_ENABLED,
		Drop52Open = DROP52_OPEN,
		PassSeconds = 1,
		TickSeconds = 0.1,
		PublishSeconds = 0.2,
		RenderWithinStuds = 250,
		ParadeWithinStuds = 150,
		ExitPivotBeyondStuds = 20,
		StartWaitSeconds = 2,
		PanelInSeconds = 0.35,
		ResultAfterSeconds = 3,
		ResultGraceSeconds = 2,
		ResultTimeoutSeconds = 10,
		ResultTickSeconds = 0.1,
		StarGapSeconds = 0.12,
		BellAfterFlapSeconds = 0.15,
		PressScale = 0.9,
		PressSeconds = 0.06,
		GoWordsSeconds = 1,
		SplashFlashSeconds = 0.25,
		InputGapSeconds = 0.1,
		InputRepeatSeconds = 0.25,
		-- Drop 5.1 (review 244): Again releases the rider onto the game's exit first and sends
		-- Fair_Start only this long (plus the round trip) after, so the server's reach check (on its
		-- own copy of the root) sees the rider there
		AgainAfterReleaseSeconds = 0.5,
	},

	-- Drop 5: the Pumpkin Regatta (A4; FairRules' judge and course, RegattaService). Lanes fill in
	-- LaneOrder, the fair's racers taking the empty ones. Tapping Race gathers the next race for
	-- GatherSeconds, or until every player within GatherNearStuds of the dock has a lane, never
	-- under CountdownSeconds; a race ends when every player has finished or at RaceMaxSeconds, and
	-- its result shows DoneSeconds. The judge: a stroke under SplashBelowSeconds after the last one
	-- is a splash (no headway), under RushedBelowSeconds rushed (RushedShare), to GoodUpToSeconds
	-- good, after it late (LateShare). Each stroke moves its share of StrokeStuds over
	-- StrokeGlideSeconds; the course is CourseStuds. "Steady!" pops after SteadyStrokes good
	-- strokes in a row, and the paddle's ring closes over RingSeconds.
	Regatta = {
		Lanes = 6,
		LaneOrder = { 3, 4, 2, 5, 1, 6 }, -- a solo player paddles in the middle
		GatherSeconds = 8,
		CountdownSeconds = 3,
		GatherNearStuds = 30,
		RaceMaxSeconds = 150, -- a steady, slow paddler still finishes
		DoneSeconds = 4,
		CourseStuds = 60, -- 47 good strokes
		StrokeStuds = 1.28,
		StrokeGlideSeconds = 0.6,
		SplashBelowSeconds = 0.45,
		RushedBelowSeconds = 0.70,
		GoodUpToSeconds = 0.95,
		-- Game Master decision 83, "rhythm beats speed" (review 230b): at 0.45 every rushed rhythm
		-- is slower than every good one (0.45 x 1.28 / 0.45 = 1.28 studs/s, against 1.347 for good
		-- strokes 0.95 s apart); at 0.6 a steady rushed rhythm beat good strokes on a 0.80 s beat
		-- and reached the third pennant
		RushedShare = 0.45,
		-- Drop 5.1 (J, report 239 section 4.7): while open, a rushed stroke dt after the last one
		-- carries dt / RushedGapSeconds of a good one, so rushing moves 1.28 studs/s at any gap, below
		-- every good rhythm (1.347 and up); while dark it is absent and RushedShare stands
		RushedGapSeconds = if DROP51_OPEN then 1 else nil,
		LateShare = 0.8,
		SteadyStrokes = 3,
		RingSeconds = 0.8,
		-- Drop 5.1 (S4, report 239 section 4.4): a spectator cheers a race from within CheerStuds
		-- of the Mill Pond's PondCentre (the whole bank: the water's edge is 36-51 studs out, the
		-- dock's start 50.9; review 249)
		CheerStuds = 52,
	},

	-- Drop 5.1: the Tractor Pull (A5; report 239 sections 4.2 and 4.7; FairRules' needle, band and
	-- pull, TractorPullService, the client's TractorPull). A round is Pulls pulls on one of Lanes
	-- lanes, the k-th with k pumpkins on the sled. Pull 1's GO comes CountdownSeconds after the
	-- start, each later pull's ResetSeconds after the last one ends; a pull lasts PullSeconds, or
	-- until the sled has come FullPullFt (a full pull). The server simulates it on a grid of
	-- StepSeconds from its GO, cut at each pedal change. Held, the pedal raises the needle at
	-- NeedleRiseFast up to NeedleKnee, then at NeedleRiseSlow; let go, it falls at NeedleFall. In the
	-- green band (GreenStart[load] narrowing to GreenEnd[load] at a full pull, GraceShare wider on
	-- each side on the server) the sled moves at SpeedFtPerSecond[load], outside it at CrawlShare of
	-- that, and not at all at needle 0 or while the wheels spin: RedHoldSeconds with the needle at
	-- RedFrom or more spins them, the sled stops for SpinStallSeconds and the needle drops to
	-- SpinDropTo. A foot is StudsPerFt studs down the lane, and the dial has DialTicks ticks. After a
	-- round, once the result card's longest stay is over (Fair.ResultAfterSeconds +
	-- ResultTimeoutSeconds), a rider still within ReleaseStillStuds of where the round left it,
	-- inside its lane's swept box (SweptStuds down the lane from its start mark, SweptHalfStuds each
	-- side of its line) and more than Fair.ExitPivotBeyondStuds from its exit is moved onto the exit.
	-- The game's reach is its Content.FairGames row's reachStuds.
	Pull = {
		Lanes = 3,
		Pulls = 3,
		CountdownSeconds = 3,
		PullSeconds = 14,
		FullPullFt = 50,
		ResetSeconds = 1.5,
		StudsPerFt = 1,
		StepSeconds = 0.02,
		NeedleKnee = 0.40,
		NeedleRiseFast = 0.8,
		NeedleRiseSlow = 0.22,
		NeedleFall = 0.30,
		RedFrom = 0.85,
		RedHoldSeconds = 0.5,
		SpinStallSeconds = 1.0,
		SpinDropTo = 0.50,
		GreenStart = { { 0.40, 0.78 }, { 0.45, 0.76 }, { 0.50, 0.74 } },
		GreenEnd = { { 0.48, 0.75 }, { 0.53, 0.72 }, { 0.57, 0.72 } },
		GraceShare = 0.04,
		-- report 239b ruling 1: the client's dial eases toward the needle it carries forward from the
		-- server's PullNeedle sample over this time constant (TractorPull)
		NeedleEaseSeconds = 0.12,
		SpeedFtPerSecond = { 6, 5.5, 5 },
		CrawlShare = 0.25,
		DialTicks = 40,
		SweptStuds = 61, -- x 70 to 9: a moving copy's nose reaches x 9.75 at 50 ft (report 239 5.1)
		SweptHalfStuds = 2.5,
		ReleaseStillStuds = 2,
	},

	-- Drop 5.1: Kite Hill (A6; report 239 sections 4.2 and 4.7; FairRules' wind and kite,
	-- KiteService, the client's KiteHill). Up to Flyers fly at once, one per FlyerSpot. A flight's GO
	-- comes CountdownSeconds after its start and it flies RoundSeconds, on a grid of StepSeconds
	-- from GO; its height at the end is the mark. The slider sends notches 0..Notches and stands at
	-- StartNotch (the bottom, out of the band) until the first. The wind is one periodic pattern on
	-- server time, the same for everyone, WindPeriodSeconds a period and exactly four a flight: the
	-- lift band's centre is BandBase + BandSwing sin(2 pi t / period) + GustRise x the gust's share,
	-- its half-width BandHalfWidth. A gust ramps up over GustRampInSeconds from GustAtShare of the
	-- period, holds GustSeconds and ramps down over GustRampOutSeconds, warned GustWarnSeconds
	-- ahead. A notch is in the band when it lies inside it at t, t - lag/3, t - 2 lag/3 or t - lag
	-- (lag = LagWindowSeconds). In the band the kite climbs at ClimbFtPerSecond, at
	-- GustClimbFtPerSecond while the gust's share is GustFrom or more; outside it, it sinks at
	-- SinkFtPerSecond, never below 0 ft. The client: the slider steps a notch every
	-- SliderStepSeconds on a key, past StickDeadzone on a stick; the camera looks CameraLookShare of
	-- the way from the flyer to its kite; at most GustStreaksPerSecond streaks; a kite stands
	-- VisualBaseStuds + VisualStudsPerFt x ft over its spot and DownwindStuds + DownwindPerFt x ft
	-- downwind, others' kites within RenderWithinStuds of the camera, and the windmill's sails turn
	-- SailBoost x while a gust is near. The game's reach is its Content.FairGames row's reachStuds.
	Kite = {
		Flyers = 6,
		CountdownSeconds = 3,
		RoundSeconds = 45,
		StepSeconds = 0.1,
		Notches = 20,
		StartNotch = 0,
		WindPeriodSeconds = 11.25,
		-- report 239b ruling 2 (GustAtShare, BandSwing, GustRise, BandHalfWidth, SinkFtPerSecond): the
		-- swing leaves a parked slider, the gust rises from the swing's crest 2.025 s into a period and
		-- a slider parked in the gust band cannot bank height, so a parked notch ends under 85 ft
		GustAtShare = 0.18,
		GustSeconds = 3,
		GustRampInSeconds = 0.5,
		GustRampOutSeconds = 0.8,
		GustWarnSeconds = 2,
		GustFrom = 0.5,
		BandBase = 0.35,
		BandSwing = 0.24,
		GustRise = 0.30,
		BandHalfWidth = 0.10,
		LagWindowSeconds = 0.3,
		ClimbFtPerSecond = 8,
		GustClimbFtPerSecond = 20,
		SinkFtPerSecond = 8,
		SliderStepSeconds = 0.08,
		StickDeadzone = 0.5,
		CameraLookShare = 0.6,
		GustStreaksPerSecond = 6,
		VisualBaseStuds = 20,
		VisualStudsPerFt = 0.2,
		DownwindStuds = 20,
		DownwindPerFt = 0.05,
		RenderWithinStuds = 600,
		SailBoost = 3,
	},

	-- Drop 5: Guess the Weight (A7; GuessService, the client's GuessStand). The mystery pumpkin
	-- weighs MinLbs..MaxLbs in StepLbs steps; the steelyard's notches run 0..MaxNotch (lbs =
	-- notch x StepLbs) from StartNotch. A guess is revealed at the end of the first weigh-off
	-- round at least MinRevealSeconds after it; the stake's card flips within FlipWithinStuds. The
	-- mystery pumpkin's shown scale is jittered by up to SizeJitterShare either way, so its size
	-- never gives the weight back (the Game Master's ruling on 229b #1).
	Guess = {
		MinLbs = 150,
		MaxLbs = 1500,
		StepLbs = 10,
		MaxNotch = 200,
		StartNotch = 50,
		MinRevealSeconds = 30,
		FlipWithinStuds = 40,
		SizeJitterShare = 0.02, -- +-2 % on its shown scale (the Game Master's ruling on 229b #1)
		-- the steelyard (GuessStand, handoff 228b 2.3): -10 and +10 held repeat after
		-- RepeatDelaySeconds every RepeatEverySeconds; UiTap every TickEveryLbs crossed; the left
		-- stick steps past StickDeadzone
		RepeatDelaySeconds = 0.4,
		RepeatEverySeconds = 0.08,
		TickEveryLbs = 100,
		StickDeadzone = 0.5,
	},

	-- Drop 5: Lost Ducklings (A8; DucklingService, the client's Ducklings). Count ducklings hide
	-- a day at spots FairRules.spotsFor picks (seeded with the day and SpotSalt). Every
	-- CheckSeconds the server finds a duckling within FindStuds of its spot and takes the found
	-- ones home within HomeStuds of the nest. A client peeps a hidden one within PeepStuds every
	-- PeepEverySeconds { low, high }, and found ones follow FollowGapStuds apart; two parades
	-- home within ParadeWindowSeconds cheer.
	Ducks = {
		Count = 5,
		FindStuds = 8,
		HomeStuds = 12,
		CheckSeconds = 0.25,
		PeepStuds = 40,
		PeepEverySeconds = { 4, 6 },
		FollowGapStuds = 2,
		ParadeWindowSeconds = 10,
		SpotSalt = 7919, -- the spots are public anyway; the salt only spreads them
		-- the client's ducklings (Ducklings, handoff 228b 6-8): a peep shows PeepHoldSeconds; a join
		-- hops JoinHopStuds; followers waddle WaddleDegrees each way every WaddleSeconds; a
		-- homecoming hops to the mother in HomeHopSeconds
		PeepHoldSeconds = 1.2,
		JoinHopStuds = 0.6,
		WaddleDegrees = 6,
		WaddleSeconds = 0.5,
		HomeHopSeconds = 0.5,
		-- Drop 5.1 (report 239 section 4.7): the keepsake (S6) comes with KeepsakeDays days with
		-- all five home and waddles the KeepsakeLoop at KeepsakeStudsPerSecond, each point (x, z)
		-- being the patch's Gate.ArrivalPoint CFrame:PointToWorldSpace(Vector3.new(x, 0, z)) (the
		-- point looks out toward the gate, so +z runs deeper into the patch; world-builder 241b's
		-- proof: clear of the soil in all six patches, least clearance 1.57 studs); a follower
		-- checks the water's surface every SurfaceCheckSeconds (#116)
		KeepsakeDays = 7,
		KeepsakeStudsPerSecond = 1.5,
		SurfaceCheckSeconds = 0.25,
		KeepsakeLoop = { { -1, 3 }, { 1, 3 }, { 1, 7 }, { -1, 7 } },
	},

	-- Drop 5: the props that answer back (A10; client only: PropLife, CountrysideLife). Each
	-- answers once per ReactCooldownSeconds; a scarecrow tips its hat within HatTipStuds, at most
	-- once per HatTipEverySeconds; the pond's ducks scatter ScatterStuds over ScatterSeconds and
	-- regroup over RegroupSeconds. They grant nothing.
	Prop = {
		ReactCooldownSeconds = 5,
		HatTipStuds = 10,
		HatTipEverySeconds = 20,
		ScatterStuds = 3,
		ScatterSeconds = 0.6,
		RegroupSeconds = 3,
		-- sitting (PropLife, A10): seated within SitReachStuds of the mark, the root held
		-- SitRootLiftStuds over it; a move stands up only after SitGraceSeconds; a walk that does
		-- not arrive within SitWalkSeconds gives up
		SitReachStuds = 2,
		SitRootLiftStuds = 1.5,
		SitGraceSeconds = 0.3,
		-- Drop 5.2 (B1, report 260 section 4.2; lit): the walk to a seat's front is longer (was 3)
		SitWalkSeconds = 4,
		-- Drop 5.2 (B1, report 260 section 4.2; lit; PropLife): a sit walks to the seat's approach
		-- point, SitApproachStuds out from its front along the way a sitter faces, and arrives
		-- within SitArriveStuds (flat) of it. A press within SitHopFromStuds (flat) of the mark
		-- skips the walk, and a walk there that makes less than SitStallStuds of progress in
		-- SitStallSeconds hops from where it stopped (a seat in a planner guard's shadow). The hop
		-- carries the root onto the seat's pose over SitHopSeconds plus SitHopPerStudSeconds a
		-- stud of rise, arcing SitHopArcStuds; a seat whose top is within SitWalkOnStuds of the
		-- ground under its approach is walked onto (the Orchard's blankets). SitReachStuds (above)
		-- stays while the shipped PropLife reads it, and retires once B1's PropLife is in.
		SitApproachStuds = 1.25,
		SitArriveStuds = 1.0,
		SitHopFromStuds = 5.5,
		SitStallSeconds = 0.4,
		SitStallStuds = 0.25,
		SitHopSeconds = 0.35,
		SitHopPerStudSeconds = 0.05,
		SitHopArcStuds = 1.0,
		SitWalkOnStuds = 0.8,
		-- Drop 5.2 (B1, report 266; lit; PropLife): the walk lets the seat go when the player's
		-- heading (Humanoid.MoveDirection, flat) turns more than 60 degrees off the way to its aim,
		-- that is when the cosine between the two is below SitKeepDot (ActionBubble's tapped-slot
		-- rule); a heading toward the seat keeps the walk
		SitKeepDot = 0.5,
		-- a seat's bubble stands at most SitClearMaxStuds past its mark (#95): one union can hold
		-- two benches (the Mill Pond's HayBenches), whose half-width is not one seat's
		SitClearMaxStuds = 3,
		-- Drop 5.1 (report 239 section 4.7): a patted cow turns its head up to CowLookDegrees
		-- toward the player for CowLookSeconds, a scarecrow tips its hat HatTipDegrees (H); the ride
		-- (S3) hops on over RideHopSeconds and sets the rider down RideOffStuds beside the trailer
		CowLookDegrees = 60,
		CowLookSeconds = 6,
		HatTipDegrees = 20,
		RideHopSeconds = 0.3,
		RideOffStuds = 3,
	},
}

export type Balance = typeof(Balance)

return deepFreeze(Balance)
