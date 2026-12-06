--!strict
--[[
	AudioAlternates (Studio only)
	=============================
	What else could go in each sound row, from ui/audio-kit-polish.json, where the full notes are. Only the sound board and
	the probe require this, and only in Studio, so a live client never loads it. A row's own Id is in Config.Audio.Rows: a
	swap is one change there, and these are only what to swap to.
	The Wardrobe section (R2-S10-FEEL, ui/audio-kit-wear.json) lists only the rows Config.Audio.Rows holds: the 4 wear rows
	with Theme.KitArt on, the room's 8 with Theme.Wardrobe on, and none that was taken out. So the board and the measure
	never name a row AudioMix lacks.
]]

local Config = require(script.Parent:WaitForChild("Config"))

local AudioAlternates = {}

export type Alt = { Id: string, Seconds: number }
export type Note = { Short: string, Seconds: number, Alts: { Alt } }

AudioAlternates.Sections = {
	{ Name = "Music", Rows = { "MusicHub", "MusicMatch" } },
	{
		Name = "World",
		Rows = { "AmbWind", "AmbCrickets", "AmbFire", "AmbPortal", "AmbGenerator", "KeeperClink" },
	},
	{
		Name = "Character",
		Rows = {
			"StepGrass1",
			"StepGrass2",
			"StepGrass3",
			"StepStone1",
			"StepStone2",
			"StepStone3",
			"StepWood1",
			"StepWood2",
			"StepDirt1",
			"StepDirt2",
			"StepWool1",
			"StepWool2",
			"StepSand1",
			"StepSand2",
			"StepGlass1",
			"StepGlass2",
			"Jump",
			"LandSoft",
			"LandHard",
			"Hurt",
			"Death",
		},
	},
	{
		Name = "Combat",
		Rows = {
			"SwingSword",
			"SwingFist",
			"HitSword",
			"HitFist",
			"HitArmour",
			"BowDraw",
			"BowRelease",
			"ArrowHitBlock",
			"ArrowHitPlayer",
		},
	},
	{
		Name = "Blocks",
		Rows = {
			"BlockPlaceGrass",
			"BlockBreakGrass",
			"BlockMineGrass",
			"BlockPlaceDirt",
			"BlockBreakDirt",
			"BlockMineDirt",
			"BlockPlaceStone",
			"BlockBreakStone",
			"BlockMineStone",
			"BlockPlaceWood",
			"BlockBreakWood",
			"BlockMineWood",
			"BlockPlaceWool",
			"BlockBreakWool",
			"BlockMineWool",
			"BlockPlaceSand",
			"BlockBreakSand",
			"BlockMineSand",
			"BlockPlaceGlass",
			"BlockBreakGlass",
			"BlockMineGlass",
		},
	},
	{
		Name = "Items",
		Rows = { "Eat", "EquipSword", "EquipBlock", "EquipTool", "EquipBow", "GeneratorPickup" },
	},
	{ Name = "UI", Rows = { "UiHover", "UiClick", "UiOpen", "UiClose", "UiTab" } },
} :: { { Name: string, Rows: { string } } }

local wardrobeRows: { string } = {}
local audio = Config.Audio
for _, key in
	{
		"WearCloth",
		"WearMetal",
		"WearRare",
		"CapeFlap",
		"WardrobeOpen",
		"WardrobeClose",
		"TryOn",
		"Wear",
		"TakeOff",
		"TurnTick",
		"Swish",
		"RoomTone",
	}
do
	if audio and audio.Rows[key] then
		table.insert(wardrobeRows, key)
	end
end
if #wardrobeRows > 0 then
	table.insert(AudioAlternates.Sections, { Name = "Wardrobe", Rows = wardrobeRows })
end

AudioAlternates.Rows = {
	MusicHub = {
		Short = "A Pastoral Setting, KPM Main Series.",
		Seconds = 159.74,
		Alts = {
			{ Id = "rbxassetid://1839388492", Seconds = 96.75 },
			{ Id = "rbxassetid://9045766377", Seconds = 152.22 },
			{ Id = "rbxassetid://80175683173365", Seconds = 105.48 },
		},
	},
	MusicMatch = {
		Short = "Team Work (a), KPM 1000 LP Series.",
		Seconds = 149.89,
		Alts = {
			{ Id = "rbxassetid://1840939562", Seconds = 207.07 },
			{ Id = "rbxassetid://1840445372", Seconds = 123.9 },
			{ Id = "rbxassetid://88606749349996", Seconds = 111.33 },
		},
	},
	AmbWind = {
		Short = "Hub bed.",
		Seconds = 75.77,
		Alts = {
			{ Id = "rbxassetid://9116258282", Seconds = 87.38 },
			{ Id = "rbxassetid://9114057104", Seconds = 37.38 },
		},
	},
	AmbCrickets = {
		Short = "Hub bed.",
		Seconds = 63.5,
		Alts = {
			{ Id = "rbxassetid://9112764558", Seconds = 36.01 },
			{ Id = "rbxassetid://9125485532", Seconds = 83.14 },
		},
	},
	AmbFire = {
		Short = "Fireplace, crackly, constant burning flame.",
		Seconds = 42.75,
		Alts = {
			{ Id = "rbxassetid://9112780193", Seconds = 36.01 },
			{ Id = "rbxassetid://9112780438", Seconds = 36.01 },
		},
	},
	AmbPortal = {
		Short = "Stand-in: no portal listing exists. Magic glow, constant, pulsing warbled hum, ringing, lo",
		Seconds = 27.02,
		Alts = {
			{ Id = "rbxassetid://9116392411", Seconds = 36.01 },
			{ Id = "rbxassetid://9125515916", Seconds = 45.73 },
		},
	},
	AmbGenerator = {
		Short = "Stand-in: no game-generator listing exists. Magic glow, constant, deep ticking bassy hum, ",
		Seconds = 21.25,
		Alts = {
			{ Id = "rbxassetid://9112889082", Seconds = 36.01 },
			{ Id = "rbxassetid://9116389843", Seconds = 18.02 },
		},
	},
	KeeperClink = {
		Short = "Anvil hit, ringing metal clink, blacksmith, sharp dinging impact (full name Blacksmith...",
		Seconds = 0.59,
		Alts = {
			{ Id = "rbxassetid://9125361323", Seconds = 0.67 },
			{ Id = "rbxassetid://9113133597", Seconds = 0.75 },
		},
	},
	StepGrass1 = {
		Short = "Engine sound.",
		Seconds = 0.6,
		Alts = {
			{ Id = "rbxassetid://9120062960", Seconds = 0.43 },
			{ Id = "rbxassetid://9120063512", Seconds = 0.57 },
		},
	},
	StepGrass2 = {
		Short = "Engine sound, second grass file.",
		Seconds = 0.6,
		Alts = { { Id = "rbxassetid://9120063512", Seconds = 0.57 } },
	},
	StepGrass3 = {
		Short = "Engine sound, third grass file.",
		Seconds = 0.6,
		Alts = { { Id = "rbxassetid://9120062960", Seconds = 0.43 } },
	},
	StepStone1 = {
		Short = "Engine sound.",
		Seconds = 0.6,
		Alts = {
			{ Id = "rbxassetid://9118249853", Seconds = 0.67 },
			{ Id = "rbxassetid://9118250616", Seconds = 0.66 },
		},
	},
	StepStone2 = {
		Short = "Engine sound, second stone file.",
		Seconds = 0.6,
		Alts = { { Id = "rbxassetid://9118250616", Seconds = 0.66 } },
	},
	StepStone3 = {
		Short = "Engine sound, third stone file.",
		Seconds = 0.6,
		Alts = { { Id = "rbxassetid://9118249853", Seconds = 0.67 } },
	},
	StepWood1 = {
		Short = "Stand-in: the library has no human step on wood. Wood grab, hand and body, muted thuds, so",
		Seconds = 0.69,
		Alts = {
			{ Id = "rbxassetid://9125816969", Seconds = 0.54 },
			{ Id = "rbxassetid://9125817599", Seconds = 0.55 },
		},
	},
	StepWood2 = {
		Short = "Stand-in, same set as StepWood1, take 19.",
		Seconds = 0.67,
		Alts = { { Id = "rbxassetid://9125817599", Seconds = 0.55 } },
	},
	StepDirt1 = {
		Short = "Stand-in: rock hit dirt, close deep thunking impact with crackling debris. A rock, not a f",
		Seconds = 0.38,
		Alts = {
			{ Id = "rbxassetid://9118598469", Seconds = 0.43 },
			{ Id = "rbxassetid://9114658169", Seconds = 0.61 },
		},
	},
	StepDirt2 = {
		Short = "Stand-in, same set as StepDirt1, take 16.",
		Seconds = 0.35,
		Alts = { { Id = "rbxassetid://9118598729", Seconds = 0.35 } },
	},
	StepWool1 = {
		Short = "Foot stomp on a hard carpeted floor.",
		Seconds = 0.45,
		Alts = {
			{ Id = "rbxassetid://9114523345", Seconds = 0.45 },
			{ Id = "rbxassetid://9114523358", Seconds = 0.47 },
		},
	},
	StepWool2 = {
		Short = "Same set as StepWool1, take 2.",
		Seconds = 0.46,
		Alts = { { Id = "rbxassetid://9114523345", Seconds = 0.45 } },
	},
	StepSand1 = {
		Short = "Stand-in: sand impacts, loose, sharp hits. Also Snow.",
		Seconds = 0.75,
		Alts = {
			{ Id = "rbxassetid://9125965053", Seconds = 0.78 },
			{ Id = "rbxassetid://9114658169", Seconds = 0.61 },
		},
	},
	StepSand2 = {
		Short = "Stand-in, same set as StepSand1, take 5.",
		Seconds = 0.69,
		Alts = { { Id = "rbxassetid://9125965053", Seconds = 0.78 } },
	},
	StepGlass1 = {
		Short = "Engine ice file, used for glass.",
		Seconds = 0.6,
		Alts = { { Id = "rbxassetid://9114597147", Seconds = 0.75 } },
	},
	StepGlass2 = {
		Short = "Engine ice file, second.",
		Seconds = 0.6,
		Alts = { { Id = "rbxassetid://9114597147", Seconds = 0.75 } },
	},
	Jump = {
		Short = "Engine jump sound, the one players already know.",
		Seconds = 0.34,
		Alts = {
			{ Id = "rbxasset://sounds/action_get_up.mp3", Seconds = 0.57 },
			{ Id = "rbxassetid://9113534108", Seconds = 0.69 },
		},
	},
	LandSoft = {
		Short = "Engine landing sound.",
		Seconds = 0.26,
		Alts = {
			{ Id = "rbxassetid://9113480917", Seconds = 0.38 },
			{ Id = "rbxassetid://9114523161", Seconds = 0.45 },
		},
	},
	LandHard = {
		Short = "Body fall on a wood floor, interior.",
		Seconds = 0.83,
		Alts = {
			{ Id = "rbxassetid://9113480917", Seconds = 0.38 },
			{ Id = "rbxassetid://9113477522", Seconds = 0.95 },
		},
	},
	Hurt = {
		Short = "Engine voice sound.",
		Seconds = 0.33,
		Alts = {
			{ Id = "rbxasset://sounds/oof.ogg", Seconds = 0.33 },
			{ Id = "rbxassetid://9113520887", Seconds = 0.45 },
		},
	},
	Death = {
		Short = "Engine oof, the id ui/audio-kit.json already named.",
		Seconds = 0.33,
		Alts = {
			{ Id = "rbxasset://sounds/oof.ogg", Seconds = 0.33 },
			{ Id = "rbxassetid://9113481839", Seconds = 0.83 },
		},
	},
	SwingSword = {
		Short = "Swish, medium high end, sharp, swords, fast punches, take 13.",
		Seconds = 0.46,
		Alts = {
			{ Id = "rbxassetid://9126013382", Seconds = 0.48 },
			{ Id = "rbxasset://sounds/swordslash.wav", Seconds = 0.65 },
		},
	},
	SwingFist = {
		Short = "Whoosh, tennis racket, heavy punches, arm swings, midrange.",
		Seconds = 0.65,
		Alts = {
			{ Id = "rbxassetid://9120729339", Seconds = 0.72 },
			{ Id = "rbxassetid://9120728815", Seconds = 0.67 },
		},
	},
	HitSword = {
		Short = "Body hit with a metal handle, metal impact.",
		Seconds = 0.83,
		Alts = {
			{ Id = "rbxassetid://9113500863", Seconds = 0.54 },
			{ Id = "rbxassetid://9119747120", Seconds = 0.68 },
		},
	},
	HitFist = {
		Short = "Body hit, chin hit with a rubber glove.",
		Seconds = 0.45,
		Alts = {
			{ Id = "rbxassetid://9117969584", Seconds = 0.49 },
			{ Id = "rbxassetid://9113534108", Seconds = 0.69 },
		},
	},
	HitArmour = {
		Short = "Shield clang as hit by a metal sword, hubcap.",
		Seconds = 0.74,
		Alts = {
			{ Id = "rbxassetid://9119744718", Seconds = 0.4 },
			{ Id = "rbxassetid://9125426391", Seconds = 0.43 },
		},
	},
	BowDraw = {
		Short = "Bow stretches, wood creaking, take 8.",
		Seconds = 1.04,
		Alts = {
			{ Id = "rbxassetid://9125407239", Seconds = 1.12 },
			{ Id = "rbxassetid://9125405163", Seconds = 0.75 },
		},
	},
	BowRelease = {
		Short = "Stand-in: no bow twang exists, so a short sword swish. A1, A2: long arrow whoosh.",
		Seconds = 0.48,
		Alts = {
			{ Id = "rbxassetid://9113166361", Seconds = 2.74 },
			{ Id = "rbxassetid://9113166206", Seconds = 2.57 },
		},
	},
	ArrowHitBlock = {
		Short = "Stand-in: rock hit dirt, deep thunk. The library's arrow hits start with their flight.",
		Seconds = 0.43,
		Alts = {
			{ Id = "rbxassetid://9116189678", Seconds = 0.78 },
			{ Id = "rbxassetid://9116189404", Seconds = 0.6 },
		},
	},
	ArrowHitPlayer = {
		Short = "Stand-in, for the same reason as ArrowHitBlock.",
		Seconds = 1.01,
		Alts = {
			{ Id = "rbxassetid://9113518407", Seconds = 0.59 },
			{ Id = "rbxassetid://9113500863", Seconds = 0.54 },
		},
	},
	BlockPlaceGrass = {
		Short = "Tip toe, placement of an object onto grass, take 8.",
		Seconds = 0.43,
		Alts = { { Id = "rbxassetid://9120063512", Seconds = 0.57 } },
	},
	BlockBreakGrass = {
		Short = "Foliage crunchy rustle. Bigger.",
		Seconds = 1.27,
		Alts = {
			{ Id = "rbxassetid://9114518386", Seconds = 1.31 },
			{ Id = "rbxassetid://9114518233", Seconds = 0.93 },
		},
	},
	BlockMineGrass = {
		Short = "Reuse: engine grass file, sped up, as the tick.",
		Seconds = 0.6,
		Alts = { { Id = "rbxassetid://9120062960", Seconds = 0.43 } },
	},
	BlockPlaceDirt = {
		Short = "Rock hit dirt, deep thunking impact, take 15.",
		Seconds = 0.43,
		Alts = {
			{ Id = "rbxassetid://9120950231", Seconds = 0.7 },
			{ Id = "rbxassetid://9118616114", Seconds = 0.78 },
		},
	},
	BlockBreakDirt = {
		Short = "Dirt dig, dirt thrown from a shovel, take 1.",
		Seconds = 0.9,
		Alts = {
			{ Id = "rbxassetid://9114083746", Seconds = 0.76 },
			{ Id = "rbxassetid://9114109952", Seconds = 1.26 },
		},
	},
	BlockMineDirt = {
		Short = "Rock hit dirt, take 20.",
		Seconds = 0.35,
		Alts = {
			{ Id = "rbxassetid://9118598279", Seconds = 0.38 },
			{ Id = "rbxassetid://9114657970", Seconds = 1 },
		},
	},
	BlockPlaceStone = {
		Short = "Rock impact dirt, hard muted thud.",
		Seconds = 0.78,
		Alts = {
			{ Id = "rbxassetid://9118617342", Seconds = 0.86 },
			{ Id = "rbxassetid://9118587494", Seconds = 1.39 },
		},
	},
	BlockBreakStone = {
		Short = "Rock drop on concrete, drops and breaks, take 10.",
		Seconds = 1.15,
		Alts = {
			{ Id = "rbxassetid://9119050772", Seconds = 1.17 },
			{ Id = "rbxassetid://9125869797", Seconds = 1.08 },
		},
	},
	BlockMineStone = {
		Short = "Stand-in: no single pick on stone. Dirt digging with a pick, some metal ring on impact. Lo",
		Seconds = 0.99,
		Alts = {
			{ Id = "rbxassetid://9119596406", Seconds = 1.11 },
			{ Id = "rbxasset://sounds/stone3.mp3", Seconds = 0.6 },
		},
	},
	BlockPlaceWood = {
		Short = "Wood hit, giant wood beam, dull thuds and knocks.",
		Seconds = 0.63,
		Alts = {
			{ Id = "rbxassetid://9126266712", Seconds = 0.56 },
			{ Id = "rbxassetid://9120950231", Seconds = 0.7 },
		},
	},
	BlockBreakWood = {
		Short = "Wood snap, crack, splinter, take 2.",
		Seconds = 0.83,
		Alts = {
			{ Id = "rbxassetid://9120962912", Seconds = 1.11 },
			{ Id = "rbxassetid://9120965373", Seconds = 1.03 },
		},
	},
	BlockMineWood = {
		Short = "Wood chops, exterior, sharp cracking strikes.",
		Seconds = 0.49,
		Alts = {
			{ Id = "rbxassetid://9120809592", Seconds = 0.5 },
			{ Id = "rbxassetid://9120811299", Seconds = 0.55 },
		},
	},
	BlockPlaceWool = {
		Short = "Body pats, cloth hits, take 24.",
		Seconds = 0.69,
		Alts = {
			{ Id = "rbxassetid://9113533810", Seconds = 1.01 },
			{ Id = "rbxassetid://9114523345", Seconds = 0.45 },
		},
	},
	BlockBreakWool = {
		Short = "Stand-in: no fabric tear that suits. Body pats, cloth hits, take 12.",
		Seconds = 0.85,
		Alts = {
			{ Id = "rbxassetid://9113533810", Seconds = 1.01 },
			{ Id = "rbxassetid://9117373366", Seconds = 1.87 },
		},
	},
	BlockMineWool = {
		Short = "Foot stomp on carpet, take 4, sped up as a soft tick.",
		Seconds = 0.47,
		Alts = {
			{ Id = "rbxassetid://9114657218", Seconds = 0.93 },
			{ Id = "rbxassetid://9113533383", Seconds = 0.85 },
		},
	},
	BlockPlaceSand = {
		Short = "Sand impacts, loose, sharp hits, take 5.",
		Seconds = 0.69,
		Alts = {
			{ Id = "rbxassetid://9125965053", Seconds = 0.78 },
			{ Id = "rbxassetid://9114658169", Seconds = 0.61 },
		},
	},
	BlockBreakSand = {
		Short = "Sand silt, soft falling with some clumps.",
		Seconds = 1.97,
		Alts = {
			{ Id = "rbxassetid://9118770617", Seconds = 2.38 },
			{ Id = "rbxassetid://9118771226", Seconds = 1.21 },
		},
	},
	BlockMineSand = {
		Short = "Reuse: sand impacts, take 4, sped up.",
		Seconds = 0.75,
		Alts = { { Id = "rbxassetid://9118768193", Seconds = 0.69 } },
	},
	BlockPlaceGlass = {
		Short = "Glass clinks, bar glasses.",
		Seconds = 0.75,
		Alts = {
			{ Id = "rbxassetid://9116200093", Seconds = 1.13 },
			{ Id = "rbxasset://sounds/ice3.mp3", Seconds = 0.6 },
		},
	},
	BlockBreakGlass = {
		Short = "Glass brick, glass shard.",
		Seconds = 1.14,
		Alts = {
			{ Id = "rbxasset://sounds/glassbreak.wav", Seconds = 1.58 },
			{ Id = "rbxassetid://9114591567", Seconds = 1.22 },
		},
	},
	BlockMineGlass = {
		Short = "Reuse: engine ice file, sped up.",
		Seconds = 0.6,
		Alts = { { Id = "rbxassetid://9116200093", Seconds = 1.13 } },
	},
	Eat = {
		Short = "Apple chew, bite and chew.",
		Seconds = 1.62,
		Alts = {
			{ Id = "rbxassetid://9114225125", Seconds = 1.58 },
			{ Id = "rbxassetid://9114224859", Seconds = 5.39 },
		},
	},
	EquipSword = {
		Short = "Engine unsheath.",
		Seconds = 0.73,
		Alts = { { Id = "rbxassetid://9119744718", Seconds = 0.4 } },
	},
	EquipBlock = {
		Short = "Engine snap, today's Equip row at a lower level.",
		Seconds = 0.42,
		Alts = { { Id = "rbxassetid://9120917438", Seconds = 0.49 } },
	},
	EquipTool = {
		Short = "Cast iron grate, metal on metal, take 3.",
		Seconds = 0.43,
		Alts = { { Id = "rbxassetid://9113763590", Seconds = 0.87 } },
	},
	EquipBow = {
		Short = "Bow stretches, wood creaking, take 1.",
		Seconds = 0.75,
		Alts = { { Id = "rbxassetid://9125406749", Seconds = 0.79 } },
	},
	GeneratorPickup = {
		Short = "Synth sparkle tone, high pitch burst ping.",
		Seconds = 0.88,
		Alts = {
			{ Id = "rbxassetid://9119669225", Seconds = 0.5 },
			{ Id = "rbxassetid://9113848518", Seconds = 0.87 },
		},
	},
	UiHover = {
		Short = "Switch click, on or off, toggle button, take 2.",
		Seconds = 0.23,
		Alts = {
			{ Id = "rbxassetid://9119717529", Seconds = 0.23 },
			{ Id = "rbxasset://sounds/switch.wav", Seconds = 0.24 },
		},
	},
	UiClick = {
		Short = "Soft impacts on temple blocks, soft resonant clunks.",
		Seconds = 0.5,
		Alts = {
			{ Id = "rbxassetid://9120917438", Seconds = 0.49 },
			{ Id = "rbxasset://sounds/switch.wav", Seconds = 0.24 },
		},
	},
	UiOpen = {
		Short = "Same temple block as UiClick, lower.",
		Seconds = 0.5,
		Alts = {
			{ Id = "rbxassetid://9119976006", Seconds = 0.75 },
			{ Id = "rbxassetid://9126266458", Seconds = 0.51 },
		},
	},
	UiClose = {
		Short = "Temple block, take 1, lower and quieter than UiOpen.",
		Seconds = 0.49,
		Alts = {
			{ Id = "rbxassetid://9119976006", Seconds = 0.75 },
			{ Id = "rbxassetid://9126266458", Seconds = 0.51 },
		},
	},
	UiTab = {
		Short = "Soft impacts on temple blocks, take 1, higher.",
		Seconds = 0.49,
		Alts = {
			{ Id = "rbxasset://sounds/switch.wav", Seconds = 0.24 },
			{ Id = "rbxassetid://9119717529", Seconds = 0.23 },
		},
	},
	-- R2-S10-FEEL (ui/audio-kit-wear.json): the wardrobe's 4 wear rows and the room's 8 carried rows. FEEL fix round 1
	-- (experience-designer-feel-f3.md): WearRare's and TakeOff's picks changed, and each old pick is now an alternate.
	WearCloth = {
		Short = "Cloth movement: sliding, rubbing, light smacks, rustling (take 1).",
		Seconds = 0.705,
		Alts = {
			{ Id = "rbxassetid://9113823112", Seconds = 0.87 },
			{ Id = "rbxassetid://9113824230", Seconds = 0.939 },
		},
	},
	WearMetal = {
		Short = "Keys on a small ring, grabbed: light metal clinks.",
		Seconds = 0.495,
		Alts = {
			{ Id = "rbxassetid://9116163913", Seconds = 0.942 },
			{ Id = "rbxassetid://9113156159", Seconds = 0.965 },
		},
	},
	WearRare = {
		Short = "Synth sparkle tone, bell tone burst: one ding with an echoey ring (Burst 4).",
		Seconds = 0.872,
		Alts = {
			{ Id = "rbxassetid://9116394545", Seconds = 1.431 },
			{ Id = "rbxassetid://9114301515", Seconds = 2.444 },
		},
	},
	CapeFlap = {
		Short = "Cloth flap: whump, heavy rustle, muffled. One flap.",
		Seconds = 0.594,
		Alts = {
			{ Id = "rbxassetid://9113819586", Seconds = 0.537 },
			{ Id = "rbxassetid://9113820124", Seconds = 0.613 },
		},
	},
	WardrobeOpen = {
		Short = "Wooden cabinet doors, open and close (take 6).",
		Seconds = 0.814,
		Alts = {
			{ Id = "rbxassetid://9113656789", Seconds = 0.854 },
			{ Id = "rbxassetid://9113821992", Seconds = 0.781 },
		},
	},
	WardrobeClose = {
		Short = "Soft wood hits inside a cabinet, short hand slide, pat.",
		Seconds = 0.84,
		Alts = {
			{ Id = "rbxassetid://9120890516", Seconds = 0.958 },
			{ Id = "rbxassetid://9120890896", Seconds = 0.845 },
		},
	},
	TryOn = {
		Short = "Clothing on a rack: moving, hanging, handling (take 1).",
		Seconds = 0.849,
		Alts = {
			{ Id = "rbxassetid://9113821935", Seconds = 0.882 },
			{ Id = "rbxassetid://9113823418", Seconds = 1.093 },
		},
	},
	Wear = {
		Short = "Synth sparkle bell, high ding with a ring (take 3).",
		Seconds = 1.12,
		Alts = {
			{ Id = "rbxassetid://9126073026", Seconds = 1.163 },
			{ Id = "rbxassetid://9114557074", Seconds = 1.371 },
		},
	},
	TakeOff = {
		Short = "Cloth flap 20 (CapeFlap's set): a soft cloth whump, close to a pull.",
		Seconds = 0.613,
		Alts = {
			{ Id = "rbxassetid://9113823745", Seconds = 0.918 },
			{ Id = "rbxassetid://9113822269", Seconds = 0.915 },
			{ Id = "rbxassetid://9113823265", Seconds = 1.529 },
		},
	},
	TurnTick = {
		Short = "Soft impact on a temple block, a resonant wood clunk (take 2).",
		Seconds = 0.5,
		Alts = {
			{ Id = "rbxassetid://9120917604", Seconds = 0.499 },
			{ Id = "rbxassetid://9120917794", Seconds = 0.478 },
		},
	},
	Swish = {
		Short = "Soft paddle swish (take 14), the shortest of the set.",
		Seconds = 0.488,
		Alts = {
			{ Id = "rbxassetid://9119702970", Seconds = 0.767 },
			{ Id = "rbxassetid://9126014226", Seconds = 0.672 },
		},
	},
	RoomTone = {
		Short = "Fireplace, crackly, constant burning flame (take 3), tagged Loop.",
		Seconds = 36.011,
		Alts = {
			{ Id = "rbxassetid://9112780193", Seconds = 36.011 },
			{ Id = "rbxassetid://9112858540", Seconds = 46.01 },
		},
	},
} :: { [string]: Note }

return AudioAlternates
