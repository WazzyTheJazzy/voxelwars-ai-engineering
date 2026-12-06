--!strict
--[[
	Theme
	=====
	The cartoon look's one source of truth: fonts, colours, gradients, strokes, corners, motion,
	FX budgets, art ids and icon ids. Data only, so world labels on the server, the client and
	Edit-mode build chunks can all require it.

	A colour is one row: edit its line and everything built from it follows. An Art row stays ""
	until its image is uploaded, and UIKit skips an overlay whose row is empty.
]]

local hex = Color3.fromHex

-- The three round switches. Gate C (Aiden, 2026-11-10): on for live servers, as in Studio. Since K3b (Release 2)
-- they stay true: off, Theme.KitArt and Theme.Wardrobe go off while MetaConfig keeps the Kits and the Champion Bundle
-- on sale, so a buyer would get items with no model. To undo Release 2, restore the previous Published version in
-- Version History.
local VOXEL3D_ENABLED = true
local CUTSCENE_ENABLED = true
-- The polish round's switch (ui/CONTRACT-polish.md).
local POLISH_ENABLED = true
-- Release 2 "Wardrobe" kit art (architecture-kit.md, 8a). On for live servers since K3b (the Release 2 publish), as
-- Gate C did the three above. Off, Shared.KitAssets returns the Release 1 Assets.Models template for every key and
-- Services.KitArt copies nothing. Saves are not affected (StatsService v4 keeps the Equipped slots either way).
local KIT_ART_ENABLED = true
-- Release 2 "Wardrobe" dressing room (architecture-wardrobe.md, 2a). On for live servers since K3b, with
-- KIT_ART_ENABLED. Off, MetaUI never requires Controllers.Wardrobe and the Locker is the Release 1 one.
local WARDROBE_ENABLED = true
local CUTSCENE_END = 4.3

type GradientRow = {
	Top: Color3,
	Mid: Color3?,
	Bottom: Color3,
	LipLight: Color3?,
	LipDark: Color3?,
}

local function grad(
	top: string,
	mid: string?,
	bottom: string,
	lipLight: string?,
	lipDark: string?
): GradientRow
	return {
		Top = hex(top),
		Mid = if mid then hex(mid) else nil,
		Bottom = hex(bottom),
		LipLight = if lipLight then hex(lipLight) else nil,
		LipDark = if lipDark then hex(lipDark) else nil,
	}
end

-- Columns: Top, Mid (optional), Bottom, Lip light (optional), Lip dark (optional).
-- The lips are the hard bands along the bottom edge of a header, banner or button.
local GRADIENT_ROWS: { [string]: GradientRow } = {
	HeaderBlue = grad("#00E0F5", "#00A6F7", "#006FED", "#94BCF9", "#00337F"),
	HeaderRed = grad("#FA484B", "#F52329", "#ED1014", "#F7989A", "#7A0F12"),
	HeaderLime = grad("#F1F104", "#91CF04", "#25B301", "#C6F06E", "#0E6100"),
	HeaderGreen = grad("#B8F01E", nil, "#18A52C", nil, "#0B6B1B"),
	ButtonLime = grad("#F1F104", "#91CF04", "#25B301", "#C6F06E"),
	ButtonDisabled = grad("#8A93A6", nil, "#5B6375", "#A8B0C0"),
	ButtonOwned = grad("#5AC8E8", nil, "#1E86B8", "#9FE0F4"),
	ButtonGold = grad("#FFDF6B", nil, "#F5A81C", "#FFE99A"),
	ButtonGems = grad("#5CF09A", nil, "#1FAF5C", "#A8F7C8"),
	CloseRed = grad("#F5510B", "#EE2A06", "#DE0000", "#FF6D6B"),
	CardGems = grad("#EDEE00", "#92D619", "#089800"),
	CardVIP = grad("#F6E36D", nil, "#E3C13C"),
	CardGold2x = grad("#92FB98", nil, "#3BDC2A"),
	CardStarter = grad("#FCCE01", "#F2A201", "#DC8301"),
	CardFeatured = grad("#FF1DE2", nil, "#EE067F"),
	CardBlue = grad("#00C9FE", nil, "#0258FE"),
	CardPurple = grad("#F433C4", nil, "#89098A"),
	CardLime = grad("#F3F11E", nil, "#22981C"),
	CardYellow = grad("#FFE45C", nil, "#F5B414"),
	CardMagenta = grad("#F33DC8", nil, "#931D97"),
	CardCyan = grad("#3FE6FF", nil, "#12A8D8"),
	Body = grad("#2F6A80", nil, "#1B4656"),
	BodyDark = grad("#20525F", nil, "#16323F"),
	Well = grad("#5F7FA8", nil, "#2B4163"),
}

local FLAT_ROWS: { [string]: Color3 } = {
	Border = hex("#000308"),
	TextWhite = hex("#FFFFFF"),
	TextStroke = hex("#000000"),
	Pill = hex("#0F2A3A"),
	SelectedSlot = hex("#FFE24A"),
	HeartEmpty = hex("#3A3A46"),
	PipFull = hex("#FFE24A"),
	PipEmpty = hex("#0F2A3A"),
	HitPop = hex("#FF5555"),
	KillMine = hex("#FFE24A"), -- a kill feed line about you
	-- A UIGradient multiplies its surface's own colour, so a painted surface stays pure white.
	GradientBase = hex("#FFFFFF"),
}

-- Keyed by the rarity ids in Meta.Rarities. Each Bottom is that rarity's Meta colour.
local RARITY_ROWS: { [string]: GradientRow } = {
	Common = grad("#EDEDED", nil, "#B8B8B8"),
	Uncommon = grad("#C4F7B6", nil, "#7FDC6A"),
	Rare = grad("#B4DAFF", nil, "#5AA9FF"),
	Epic = grad("#E6C8FF", nil, "#C07BFF"),
	Legendary = grad("#FFE680", nil, "#FFB02E"),
}

-- Mythic's rainbow, first stop to last.
local RAINBOW_ROWS: { Color3 } = {
	hex("#FF3B3B"),
	hex("#FF9A2E"),
	hex("#FFE63B"),
	hex("#3BE85A"),
	hex("#3BB4FF"),
	hex("#B45CFF"),
}

-- Uploaded images, as "rbxassetid://<id>". Empty means not uploaded yet.
local ART: { [string]: string } = {
	StudTile = "rbxassetid://71741001214360",
	Halftone = "rbxassetid://140508314061491",
	GlossStripe = "rbxassetid://100571545750095",
	RayBurst = "rbxassetid://136910547486758",
	RainbowArc = "rbxassetid://82071481482526",
	LightBeam = "rbxassetid://108667843471045",
	LightBeamPivot = "rbxassetid://91950997458872",
	Sparkle = "rbxassetid://117317451363228",
	Chest_Wood_Closed = "rbxassetid://137844362025807",
	Chest_Wood_Open = "rbxassetid://89961768081908",
	Chest_Gem_Closed = "rbxassetid://70883721678115",
	Chest_Gem_Open = "rbxassetid://119598255950868",
	VoxelPalette = "rbxassetid://109967565793613", -- the one texture every voxel mesh shares
}

-- Glossy icons by IconKey. A key not listed here uses the pixel atlas.
local ICONS: { [string]: string } = {
	-- Currencies
	Gold = "rbxassetid://127099213486402", -- pack Coins/LowPolyCoin: gold coin with $
	Gems = "rbxassetid://17368064384", -- pack Gems/GemIcon: big magenta gem
	Gem = "rbxassetid://17368064384", -- same image for new code
	GemOwned = "rbxassetid://105228528934490", -- ours, same look, safe if the pack id vanishes
	Robux = "rbxassetid://100080995145795", -- ours, white
	Xp = "rbxassetid://15402964203", -- pack Currency/BetaGem: blue four-point star
	-- Navigation
	Shop = "rbxassetid://15403066964", -- pack Menus/Store: red basket, as in refs 31, 34, 35
	Crates = "rbxassetid://88861953496085", -- ours, wood chest
	Classes = "rbxassetid://17368087730", -- pack Stats/Power2: crossed swords
	Locker = "rbxassetid://15402958715", -- pack Menus/Inventory: backpack
	Upgrades = "rbxassetid://110770057885112", -- pack Arrows/Upgrade2: green arrow
	Index = "rbxassetid://127110909372919", -- pack Menus/Index: blue book
	Portal = "rbxassetid://17368164592", -- pack Menus/Portal: swirl
	Play = "rbxassetid://17368164592", -- same swirl, the ModePicker title icon
	VIP = "rbxassetid://16912465495", -- pack Menus/VIP: gold crown
	Settings = "rbxassetid://17368089841", -- pack Menus/Settings: gear
	Gift = "rbxassetid://17368068524", -- pack Menus/Rewards: red gift
	Goal = "rbxassetid://15402908284", -- pack Misc/Locate: red map pin
	Friends = "rbxassetid://17368071983", -- pack Menus/Friends: two block heads
	Bell = "rbxassetid://14895343020", -- pack Menus/Notifications
	Stats = "rbxassetid://15403009775", -- pack Menus/Stats: bar chart
	Trash = "rbxassetid://17368204793", -- pack Menus/Trash
	-- States and marks
	Close = "rbxassetid://17368208554", -- pack Misc/Deny: red X; the CloseX button itself uses a white "X" label
	Plus = "rbxassetid://75590499344429", -- pack Misc/More: green plus
	Minus = "rbxassetid://85181966836773", -- ours
	Check = "rbxassetid://17368190066", -- pack Misc/Accept
	Lock = "rbxassetid://17368080973", -- pack Misc/LockClosed
	Unlock = "rbxassetid://17368081924", -- pack Misc/LockOpen
	Warning = "rbxassetid://83899021818887", -- pack Misc/Warning
	Exclaim = "rbxassetid://15402956142", -- pack Misc/Exclaim
	Question = "rbxassetid://15403140844", -- pack Misc/Question
	SoundOn = "rbxassetid://126420099797067", -- pack Misc/SoundOn
	SoundOff = "rbxassetid://78540890913606", -- pack Misc/SoundOff
	Back = "rbxassetid://17368177673", -- pack Arrows/Back/Undo
	ArrowLeft = "rbxassetid://15403018096", -- pack Arrows/Left
	ArrowRight = "rbxassetid://15403015683", -- pack Arrows/Right
	Redo = "rbxassetid://112809647646818", -- ours
	Revise = "rbxassetid://135554430358602", -- ours
	-- Match and rewards
	Trophy = "rbxassetid://12129301834", -- pack Stats/Trophies/Wins
	Star = "rbxassetid://15403116835", -- pack Stars/Star2
	Sword = "rbxassetid://17368210998", -- pack Stats/Power: really a single sword
	Skull = "rbxassetid://17368093079", -- pack Stats/Kills: really a skull
	LevelUp = "rbxassetid://17368045028", -- pack Arrows/Upgrade: green double chevron
	Heart = "rbxassetid://17368075795", -- pack Stats/Health
	Armor = "rbxassetid://122445882277802", -- ours
	Speed = "rbxassetid://17368052918", -- pack Stats/Speed: red shoe
	Fire = "rbxassetid://15403144723", -- pack Currency/Fire
	-- Gem packs, smallest to largest. Keys differ from display names, so the art follows the amount.
	Pack_GemPouch = "rbxassetid://17368064384", -- "Gem Handful" 55: one gem
	Pack_GemSack = "rbxassetid://15402885986", -- "Gem Pouch" 115: pack Gems/GemPile
	Pack_GemChest = "rbxassetid://15402892798", -- "Gem Sack" 240: pack Gems/GemBag
	Pack_GemVault = "rbxassetid://15402896733", -- "Gem Vault" 500: pack Gems/GemChest
	-- Crates
	Crate_Wood = "rbxassetid://88861953496085", -- ours
	Crate_Gem = "rbxassetid://131282506964372", -- ours
	-- Items, ours, pixel art like the atlas's item cells (PixelIconPrefixes below)
	Item_Clay = "rbxassetid://123728909077045",
	Item_Glass = "rbxassetid://132877611728567",
	Item_EndStone = "rbxassetid://74940925370306",
	Item_Obsidian = "rbxassetid://131625861313902",
	Item_Cobble = "rbxassetid://103597674129650",
	Item_IronSword = "rbxassetid://137137584243883",
	Item_DiamondSword = "rbxassetid://91380218525030",
	Item_IronPickaxe = "rbxassetid://111034593001153",
	Item_DiamondPickaxe = "rbxassetid://102898487649213",
	Item_DiamondShovel = "rbxassetid://130178869815894",
	Item_DiamondArmor = "rbxassetid://80293050128249",
	Item_Knife = "rbxassetid://98999296392473",
	Item_Gun = "rbxassetid://110942054557224",
	-- Starter Pack cosmetics, ours, pixel art like the atlas's cosmetic cells
	Cos_Cape_Starter = "rbxassetid://134675149972316",
	Cos_Title_Starter = "rbxassetid://136072740582002",
}

-- What a key shows when its row's image fails to load. Tried in order: the row named here (a
-- Theme.Icons key or an atlas key), the key's own atlas cell, its text mark, then hidden.
local ICON_FALLBACK: { [string]: string } = {
	Gems = "GemOwned",
	Gem = "GemOwned",
	Portal = "Play",
	Unlock = "Lock",
	VIP = "Cos_Head_Crown",
	Sword = "Item_WoodSword",
	Speed = "Item_Boots",
	Star = "Xp",
}

local ICON_MARKS: { [string]: string } = {
	Robux = "R$",
	Close = "X",
	Plus = "+",
	Minus = "-",
	Check = "OK",
	Warning = "!",
	Exclaim = "!",
	Question = "?",
	Back = "<",
	ArrowLeft = "<",
	ArrowRight = ">",
	Trophy = "#1",
	Skull = "KO",
	LevelUp = "UP",
	Settings = "SET",
	Gift = "GIFT",
	Friends = "2P",
	Bell = "!",
	Stats = "#",
	Trash = "DEL",
	SoundOn = "ON",
	SoundOff = "OFF",
	Fire = "HOT",
}

local function sequenceOf(row: GradientRow): ColorSequence
	if row.Mid then
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, row.Top),
			ColorSequenceKeypoint.new(0.5, row.Mid),
			ColorSequenceKeypoint.new(1, row.Bottom),
		})
	end
	return ColorSequence.new(row.Top, row.Bottom)
end

local Colors: { [string]: Color3 } = {}
local Gradients: { [string]: ColorSequence } = {}
for name, row in GRADIENT_ROWS do
	Colors[name] = row.Mid or row.Top:Lerp(row.Bottom, 0.5)
	Gradients[name] = sequenceOf(row)
end
for name, color in FLAT_ROWS do
	Colors[name] = color
end

local RarityGradients: { [string]: ColorSequence } = {}
for rarityId, row in RARITY_ROWS do
	RarityGradients[rarityId] = sequenceOf(row)
end
local rainbowStops: { ColorSequenceKeypoint } = {}
for index, color in RAINBOW_ROWS do
	table.insert(rainbowStops, ColorSequenceKeypoint.new((index - 1) / (#RAINBOW_ROWS - 1), color))
end
RarityGradients.Mythic = ColorSequence.new(rainbowStops)

local function motion(duration: number, style: Enum.EasingStyle, direction: Enum.EasingDirection)
	return {
		Duration = duration,
		Style = style,
		Direction = direction,
		Info = TweenInfo.new(duration, style, direction),
	}
end

local Theme = {
	-- Both faces exist at weight 400 only, so never ask them for Bold. LuckiestGuy has no clean lower
	-- case, so UIKit.SetText upper-cases Title text.
	Fonts = {
		Title = {
			Enum = Enum.Font.LuckiestGuy,
			Face = Font.fromEnum(Enum.Font.LuckiestGuy),
			DropScale = 0.12, -- its glyphs ride high in the line, so text moves down this share
		},
		Body = { Enum = Enum.Font.FredokaOne, Face = Font.fromEnum(Enum.Font.FredokaOne) },
	} :: { [string]: { Enum: Enum.Font, Face: Font, DropScale: number? } },

	-- Every row by name. A gradient row's flat colour is its Mid, or the middle of Top and Bottom.
	Colors = Colors,
	Gradients = Gradients,
	GradientRows = GRADIENT_ROWS,
	RarityGradients = RarityGradients,
	-- Degrees on a UIGradient: 90 runs top to bottom, 0 runs left to right.
	GradientRotation = { Default = 90, Mythic = 0 } :: { [string]: number },

	Text = {
		MinSize = 14, -- the readability floor
		FitMaxAttribute = "FitTextMax", -- the largest size UI.FitText may use on a label
		DefaultTier = "Body",
		DefaultFont = "Body",
		TierOrder = { "Small", "Body", "Title", "Hero" },
		MaxSize = { Small = 18, Body = 28, Title = 44, Hero = 72 },
	},

	Strokes = {
		Text = { Small = 1.5, Body = 2.5, Title = 3.5, Hero = 5 }, -- by Text tier
		Border = {
			Panel = 3,
			Header = 3, -- inside a panel this is the black line under the bar
			Banner = 5,
			Card = 3,
			Button = 3,
			Close = 3,
			Well = 3,
			Pill = 2.5,
			SelectedSlot = 4,
		},
	},

	Corners = {
		Panel = 12,
		Header = 0, -- the panel clips it
		Banner = 8,
		Card = 10,
		Button = 8,
		Close = 8,
		Well = 8,
		PillScale = 0.5, -- a share of the pill's height, not pixels
	},

	-- ZIndex of decoration. Negative, so default-ZIndex content on a surface draws above it.
	Layers = {
		Decor = -6,
		StudTile = -5,
		Halftone = -5,
		GlossStripe = -4,
		GhostIcon = -3,
		RayBurst = -2,
	} :: { [string]: number },

	Motion = {
		Pop = motion(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		Settle = motion(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		Leave = motion(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		Count = motion(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		Float = motion(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		EaseCam = motion(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		Press = motion(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		Drop = motion(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		Steady = motion(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
		CountMaxDuration = 1.2, -- Count stretches up to this for big sums
		FloatMaxDuration = 3,
		FloatMaxScale = 0.06, -- Float stays under 6% scale
		PressScale = 0.94,

		-- The polish round's UI motion (Controllers.UIKit). Read only with Polish.Enabled. Snappy: a fast player never waits.
		PanelOpen = motion(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		PanelLeave = motion(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		ScrimIn = motion(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		ScrimLeave = motion(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		HoverIn = motion(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		HoverOut = motion(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		TabSlide = motion(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		TabFade = motion(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		CardPop = motion(0.13, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		FillEase = motion(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		FillRoll = motion(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), -- up to full, on a level-up
		BannerIn = motion(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		BannerLeave = motion(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		FeedPush = motion(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		PulseBeat = motion(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), -- each way
		Panel = { FromScale = 0.94, Rise = 14, LeaveScale = 0.9, LeaveDrop = 10 }, -- Rise and LeaveDrop in px
		Tray = { FromScale = 0.85 }, -- the phone hub's Menu tray: Pop in from this scale, Leave back to it
		Hover = {
			LiftPixels = 8, -- how much wider it gets, so a big card and a small icon lift alike
			ScrollLiftPixels = 4, -- in a scrolling list, whose clip would cut more off a first row or column
			MinScale = 1.015,
			MaxScale = 1.06,
			Glow = 0.93, -- the wash's transparency while hovered: more than this greys a colour
			Edge = 0.2, -- its light rim's transparency while hovered
			EdgeThickness = 2, -- the rim sits just inside the surface, so no clip takes it
			GlowZIndex = -1, -- over a surface's own art, under its content
			TickGapSeconds = 0.07,
			CoverSeconds = 0.1, -- how often a held hover asks whether something now covers it
			CardPrefixes = {
				"ClassCard_",
				"UpgradeCard_",
				"CrateCard_",
				"PackCard_",
				"PassCard_",
				"IndexCell_",
				"ItemCell_",
			},
		},
		Stagger = {
			GapSeconds = 0.03,
			TotalSeconds = 0.25, -- the whole list, first pop to last landing
			MaxCards = 12, -- the rest are there from the start
			FromScale = 0.8,
			Panels = {
				ClassesPanel = { "ClassCard_" },
				UpgradesPanel = { "UpgradeCard_" },
				ModePicker = { "ModeCard_" },
				CratesPanel = { "CrateCard_" },
				LockerPanel = { "ItemCard_" },
				IndexPanel = { "IndexCell_" },
				ShopPanel = { "StarterPackRow", "PassCard_", "PackCard_", "FeaturedCard" },
			} :: { [string]: { string } },
		},
		Tab = { LineHeight = 4, LineShare = 0.72, LineInset = 8 }, -- px up from a tab's bottom edge, over its lip
		Ghost = { MaxCards = 16 }, -- old cards that fade over the new ones on a tab change
		Pulse = { Scale = 1.035 },
		Banner = { Margin = 8 },
		Feed = { RowPixels = 22, MaxRows = 3 },
		StaggerRowKey = 10000, -- orders saved cards by row, then by column
	},

	Fx = {
		MaxBurstSprites = 40,
		MaxFlashesPerSecond = 3,
		ReducedSprites = 16,
		LowQualityLevel = 3, -- a saved graphics level at or under this takes the reduced tier
		BumpScale = 1.25, -- a count that just rose
		CoinTickPerSecond = 8,
		WorldBurstSeconds = 4, -- an Assets.Fx burst on the character is cleared after this
		DefaultEmit = 12, -- for an emitter with no EmitCount attribute
		Sparkle = {
			MinRadius = 60,
			MaxRadius = 240,
			MinSize = 16,
			MaxSize = 44,
			MinSeconds = 0.45,
			MaxSeconds = 0.8,
			SpinDegrees = 90,
			EndSizeShare = 0.4,
		},
		Fly = {
			GapSeconds = 0.05,
			Size = 32,
			Motion = motion(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		},
		PostPulse = {
			BloomSize = 24,
			BloomThreshold = 0.8,
			BrightnessShare = 0.15,
			Rise = motion(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			Fall = motion(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		},
		-- Slice 11's effects (roblox-architect-slice11-vfx.md, Config): drop trails, kill and win effects, auras and the
		-- Mythic and Legendary item effects. Read by Shared.CosFx, Services.CosFxService, Controllers.CosmeticFx and the
		-- room, and every path that acts on them also asks KitAssets.Enabled(), so with Theme.KitArt off (every live
		-- server and client) nothing does. The templates (ServerStorage.KitArt.Fx, world/43f and 43g) carry each
		-- effect's look and budget; these rows are the rules round them. The caps cover cosmetic particles only, beside
		-- HubWorldFx's own budget; one nearest-first ledger a scan (Ladder, CosFx.Allocate) spends each scene's cap, so
		-- the cap holds however big the crowd (R2-S11-F2, roblox-architect-s11-f2-budgets.md D2).
		Cos = {
			Prefix = "CosFx_", -- every instance a client makes for an effect (Strip and the teardown checks)
			TemplatePrefix = "Fx_", -- the Fx family's kit prefix (Theme.KitArt.Families)
			StandInTexture = "rbxasset://textures/particles/sparkles_main.dds", -- ui/07's engine texture: no upload
			SizeScale = 1, -- multiplies every cloned emitter's Size keys (decision 17, F capture 1's lever)
			-- Studs a second: a cloned velocity-oriented card (VelocityPerpendicular or VelocityParallel) at template
			-- Speed 0 takes this speed: with no velocity to face, the engine draws nothing (R2-S11-AURADRAW: the 5
			-- aura rings, the 10 kill and win rings). The Crown sheen's 0.01: a 4 s ring drifts 0.04 studs.
			OrientedMinSpeed = 0.01,
			-- R2-S11-MOTEPOINT: an Aura or WinFx emitter whose Shape attribute (the board's emission volume) is at least
			-- MinExtent across emits from an invisible, anchored client part in Workspace.<Prefix .. Folder>, moved each
			-- Heartbeat onto the world frame of the holder Attachment it replaces. Directed emitters (spread under
			-- UndirectedSpread) take DirectedShape, the shape that keeps EmissionDirection; the rest keep their solid.
			Volume = {
				Folder = "Volumes",
				Slots = { Aura = true, WinFx = true } :: { [string]: boolean },
				MinExtent = 2.5, -- studs: a narrower volume sits inside the body (about 2 wide) and stays a point
				UndirectedSpread = 90, -- degrees: at or above, the emitter has no direction to keep
				DirectedShape = "Disc", -- Enum.ParticleEmitterShape name (lever: "Box")
				Solids = { Ring = "Disc", Disc = "Disc", Cylinder = "Cylinder", Sphere = "Sphere" } :: { [string]: string },
				RingInner = 0.8, -- a Ring's inner radius share (ShapePartial)
				Thin = 0.05, -- studs: a flat volume's height
				Style = "Volume", -- Enum.ParticleEmitterShapeStyle name
				InOut = "Outward", -- Enum.ParticleEmitterShapeInOut name
			},
			-- R2-S11-QUALITYTHIN (P-EMIT, 2026-11-20: Emit ignores the graphics level): a lead (CosFx.IsLead) of these
			-- kinds is emitted by CosmeticFx's Heartbeat clock with Emit at its tier rate (Rate 0), so the graphics level
			-- never thins it; the rest keep the engine's Rate. A kind set false goes back to the Rate path (the slow-phone
			-- lever; a publish once live).
			Lead = {
				Driven = { Aura = true, Item = true } :: { [string]: boolean },
				MaxCarry = 1, -- the most cards one clock step fires; a lead leaving rate 0 starts here (its first at once)
				RateAttribute = "DrivenRate", -- on the cloned emitter: the rate the clock runs it at
			},
			BudgetTolerance = 0.011, -- a template's Fx* number and its emitters' sum may differ by one rounding step
			Caps = { Hub = 120, Match = 106, LowEndShare = 0.5 }, -- live particles; the room uses Hub's
			Range = 60, -- studs: auras, trail streams and item effects farther than this from you are off
			RankSeconds = 0.25, -- how often the client runs the ledger over the wearers round it
			-- Feet frames (auras, win effects) sit on the rig's soles, CharacterRig.RootCenterY() under its root: there is
			-- no row for it here (R2-S11-AURAFEET: this table's 3.4 was the effect tool's rig and buried every aura).
			-- The one-shots' counts (KillFx and WinFx playing at once) and the room's rows; the town's auras, streams and
			-- item effects are the Ladder's below.
			Quotas = {
				Hub = { KillFx = 0, WinFx = 0 },
				Match = { KillFx = 2, WinFx = 1 },
				-- Sparkle: the room's try-on sparkle budget (Theme.Wardrobe.Budgets.RoomParticles)
				Room = {
					Aura = 1,
					Stream = 1,
					ItemFull = 1,
					ItemQuiet = 0,
					KillFx = 1,
					WinFx = 1,
					Sparkle = 24,
				},
			} :: { [string]: { [string]: number } },
			-- The town's ledger (R2-S11-F2 D2, Shared.CosFx.Allocate), one a scan: everyone in Range starts at Min (Floor),
			-- then each scene's steps upgrade, in order and nearest first, while its cap holds; a step ends at its first
			-- grant that would pass the cap, or after Count grants (0: every other one). Who: Own or Other; Kind: Item,
			-- Aura, Stream or All. Min is an effect's lead emitter alone (a Role in LeadRoles, or an attachment whose name
			-- starts with a LeadAttachments prefix) at its low-end rate. A tier rises after UpgradeHoldSeconds of wanting
			-- it (yours at once) and falls at once; at most AttachPerScan entries attach a scan (yours not counted).
			-- FlashKinds: one character's order in the screen's flash pass. LargeCardStuds: a lead this big counts as a
			-- large soft card (CosmeticFx.Debug). DesignCrowd: the players in range C134 proves (CosFx.Validate).
			Ladder = {
				Hub = {
					{ Who = "Own", Kind = "All", Tier = "Full", Count = 0 },
					{ Who = "Other", Kind = "Item", Tier = "Full", Count = 1 },
					{ Who = "Other", Kind = "Aura", Tier = "Full", Count = 2 },
					{ Who = "Other", Kind = "Stream", Tier = "Full", Count = 2 },
					{ Who = "Other", Kind = "Item", Tier = "Quiet", Count = 0 },
					{ Who = "Other", Kind = "Aura", Tier = "Full", Count = 3 },
					{ Who = "Other", Kind = "Stream", Tier = "Full", Count = 3 },
				},
				Match = {
					{ Who = "Own", Kind = "All", Tier = "Full", Count = 0 },
					{ Who = "Other", Kind = "Item", Tier = "Full", Count = 1 },
					{ Who = "Other", Kind = "Stream", Tier = "Full", Count = 7 },
					{ Who = "Other", Kind = "Item", Tier = "Quiet", Count = 0 },
				},
				Floor = { Hub = true, Match = true } :: { [string]: boolean },
				KindOrder = { "Item", "Aura", "Stream" },
				FlashKinds = { "Stream", "Item" },
				LeadRoles = { "Body", "Accent" },
				LeadAttachments = { "AuraRing_" },
				UpgradeHoldSeconds = 1,
				AttachPerScan = 8,
				LargeCardStuds = 3,
				DesignCrowd = { Hub = { 6, 8, 12, 16, 24 }, Match = { 8, 12 } } :: { [string]: { number } },
			},
			-- Studs: who sees a kill effect, and its ground ray from RayLift above the root; at most MaxPlaying at once.
			KillFx = { Range = 120, GroundRay = 8, RayLift = 0.5, MaxPlaying = 2 },
			WinFx = { Range = 120, MaxPlaying = 1, PauseExtra = 0.5 },
			-- One item effect a player: Mythic over Legendary, then the hat over the cape. Emitters are cloned when an
			-- effect first leaves Off and destroyed DetachSeconds after it went Off. PauseAtWin: item effects go Off
			-- while a win effect plays (false: they keep playing, Aiden 2026-11-18; the trail streams always pause).
			Item = {
				TierOrder = { "Mythic", "Legendary" },
				SlotOrder = { "Head", "Cape" },
				LowEndRate = 0.5,
				DetachSeconds = 5,
				PauseAtWin = false,
			},
			-- The F0 rarity table and trail rules: the templates carry the values, these check them (C134 Trail).
			Trail = {
				WidthByRarity = {
					Common = 1.6,
					Uncommon = 1.6,
					Rare = 1.8,
					Epic = 2.0,
					Legendary = 2.2,
					Mythic = 2.2,
				} :: { [string]: number },
				LifetimeByRarity = {
					Common = 0.5,
					Uncommon = 0.5,
					Rare = 0.6,
					Epic = 0.7,
					Legendary = 0.8,
					Mythic = 0.8,
				} :: { [string]: number },
				LengthPerWidth = 4,
				WidthScale = { 1, 0.55 },
				Transparency = { { 0, 0 }, { 0.6, 0.2 }, { 1, 1 } },
			},
			GlowStep = {
				Common = 0,
				Uncommon = 0,
				Rare = 0,
				Epic = 0.5,
				Legendary = 0.8,
				Mythic = 1,
			} :: { [string]: number }, -- the most LightEmission a rarity (or an item's tier) may carry
			Room = { DummyAnchor = "Anchor_Dummy", Floor = "Origin" }, -- the KillFx preview's spot on the stage floor
			Preload = { Own = true, Others = false }, -- at match start: your own KillFx and WinFx textures only
			ClearPad = 0.2, -- seconds a one-shot's instances outlive its FxSeconds
			Card = { BookPixels = 512, TrailPixels = 128 }, -- CardImage: a flipbook sheet's side; a trail's left square
			MaxSpotMagnitude = 100000, -- a KillFx spot this far from the origin is a malformed payload
			DebugLog = 20, -- CosFxService.Debug keeps the last sends
		},
	},

	Art = ART,
	Icons = ICONS,
	IconFallback = ICON_FALLBACK,
	IconMarks = ICON_MARKS,
	-- The v4 atlas is renders rather than pixel art, so it filters smooth while the switch is on.
	IconResample = {
		Full = Enum.ResamplerMode.Default,
		Atlas = if VOXEL3D_ENABLED
			then Enum.ResamplerMode.Default
			else Enum.ResamplerMode.Pixelated,
		PixelImage = Enum.ResamplerMode.Pixelated, -- a whole-image Theme.Icons row of pixel art
	},
	-- A key with one of these prefixes is pixel art, wherever its image comes from.
	PixelIconPrefixes = { "Item_", "Cos_" },
	CurrencyIcons = { HubGold = "Gold", Gems = "Gems", Robux = "Robux" } :: { [string]: string },
	-- The Item Shop's armour rows carry no Item id, so their icon keys go by catalog id. A key with
	-- no row in Icons or the atlas leaves the row's colour swatch.
	ItemShopIcons = {
		chainarmor = "Item_ChainArmor",
		ironarmor = "Item_IronArmor",
		diamondarmor = "Item_DiamondArmor",
	} :: { [string]: string },

	-- How each overlay image always draws, and which goes on top. GlossStripe stays Crop: Stretch
	-- distorts its 18 degree angle on a wide header.
	OverlayOrder = { "StudTile", "Halftone", "GlossStripe" },
	OverlayScaleTypes = {
		StudTile = Enum.ScaleType.Tile,
		Halftone = Enum.ScaleType.Tile,
		GlossStripe = Enum.ScaleType.Crop,
	} :: { [string]: Enum.ScaleType },

	-- Overlays by surface. Never put studs and halftone on one card.
	Overlays = {
		Header = {
			StudTile = { TileSize = UDim2.fromOffset(24, 24), Transparency = 0.15 },
			GlossStripe = { Transparency = 0 },
		},
		CardStudded = {
			StudTile = { TileSize = UDim2.fromOffset(21, 21), Transparency = 0.25 },
		},
		CardHalftone = {
			Halftone = {
				TileSize = UDim2.fromOffset(96, 96),
				PhoneTileSize = UDim2.fromOffset(72, 72),
				Transparency = 0.62,
				Fade = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.15),
					NumberSequenceKeypoint.new(0.5, 1),
					NumberSequenceKeypoint.new(1, 0),
				}),
				FadeRotation = 60,
			},
			GlossStripe = { Transparency = 0.2 },
		},
		PriceButton = {
			StudTile = { TileSize = UDim2.fromOffset(18, 18), Transparency = 0.55 },
		},
		PanelBody = {
			StudTile = { TileSize = UDim2.fromOffset(28, 28), Transparency = 0.72 },
		},
	} :: { [string]: { [string]: any } },

	-- WidthScale 1 is as wide as its surface; the art is empty past the inscribed circle.
	RayBurst = { DegreesPerSecond = 18, FullTurn = 360, Transparency = 0.15, WidthScale = 1 },

	-- The reward tiers other than the crate reveal (Controllers.Rewards).
	Moments = {
		Copy = {
			Kill = "Kill",
			FinalKill = "Final kill",
			Bed = "Bed",
			RewardsLater = "Rewards arrive when the match ends",
			MatchRewards = "Match rewards",
			FirstWin = "First win today +%s",
			Level = "Level %d",
			LevelReward = "+%s   +%d Gems",
			Unlocked = "%s unlocked",
			UpgradeLevel = "%s LV %d",
			IndexReward = "Index reward",
			PackGems = "+%d Gems",
			MissedRoll = "%s from your chest",
			MissedDuplicate = "%s duplicate: +%s",
			PassBonus = "%s +%s",
			PassPending = "Thanks! Your pass turns on the next time you join.",
		},
		FlyLandSeconds = 0.9, -- the wallet starts counting once the coins are on their way in
		-- What the Studio previews show; never a real reward.
		PreviewReward = {
			gold = 120,
			xp = 60,
			bonusGold = 0,
			passGold = 60,
			levelFrom = 3,
			levelTo = 4,
			levelGold = 100,
			levelGems = 10,
		},
		Big = {
			PopFromScale = 0.6,
			TitleGradient = "Mythic",
			VictoryBloom = 0.5,
			LevelBloom = 0.4,
			Coins = 10,
		},
		Medium = {
			Seconds = 2.2,
			GapSeconds = 0.2,
			PopFromScale = 0.7,
			Sparkles = 16,
			Coins = 8,
			SparkleColors = { hex("#FFE24A"), hex("#FFFFFF"), hex("#FFB02E") },
		},
		Small = {
			KillGradient = "CloseRed",
			FinalKillGradient = "Mythic",
			BedGradient = "CardStarter",
			PopFromScale = 0.6,
			HoldSeconds = 0.55,
			Fade = motion(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			Y = 0.3, -- shares of PopLayer: the first pop, each one under it, and the drift as it fades
			StepY = 0.075,
			Rise = 0.05,
		},
	},

	-- Release 3 Wave 2's Play again button (Controllers.Rewards; scratchpad r3w2/contract.md
	-- section 3.8). Rewards builds it at run time as a kit PriceButton with no icon, the crate reveal's
	-- WEAR button's recipe, on the Victory or Defeated moment under its XpLine (0.61, 0.11 tall), only
	-- while Config.Loop's PlayAgain predicate holds; Config.Loop.PlayAgain holds its words and how long
	-- it shows. Desk is every screen but a phone's and Phone a phone's (UIKit.IsPhone(), read at each
	-- show). Sizes are points, never under Kit.TouchMin in either side. Moments draws over MatchHud, so
	-- the button takes the tap wherever it sits.
	PlayAgain = {
		State = "Normal", -- a ButtonStates row
		Studs = true, -- the PriceButton surface's stud tile, as on WEAR
		ZIndex = 5, -- over the moment's Title, GoldLine and XpLine (4)
		Desk = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.76), -- clear of XpLine (it ends at 0.665), well over the hotbar
			Size = UDim2.fromOffset(200, 56), -- WEAR's largest size
		},
		Phone = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.79), -- clear of XpLine at 780 x 302; the HUD under it is dimmed
			Size = UDim2.fromOffset(176, 46),
		},
	},

	-- The crate reveal's storyboard (Controllers.Rewards).
	Reveal = {
		-- Seconds from the overlay showing. Nothing differs by rarity before LidOpen.
		Times = {
			SkipFrom = 0.2,
			Drop = 0.1,
			Shake = 0.45,
			LidOpen = 1.25,
			ItemRise = 1.35,
			ItemLand = 1.95,
			RarityPop = 2.1,
			-- The whole reveal's length, whichever plays: CrateService and the harness read it.
			End = if CUTSCENE_ENABLED then CUTSCENE_END else 2.3,
			End2D = 2.3, -- the 2D storyboard's own end frame, also the cutscene's fallback
		},
		HoldTimeoutSeconds = 3, -- an Open the server never answers stops holding the wallet
		CountFullAmount = 1000, -- a wallet change this big takes the longest count
		Dim = motion(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		DimTransparency = 0.18,
		GlowColor = hex("#FFF2A6"),
		GlowTransparency = 0.55,
		DropHeight = 1.2, -- the chest starts this share of the overlay above its rest
		Shake = { Degrees = { 3, 5, 7, 9 }, StepSeconds = 0.2, Scale = 1.06 },
		SquashScale = 1.08,
		FlashFrom = 0.55,
		FlashMotion = motion(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		Staging = motion(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		ItemRise = motion(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		ItemScale = motion(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		ItemStartScale = 0.2,
		ItemStartRotation = -10,
		ItemLandScale = 1.12,
		ItemMouth = Vector2.new(0.487, 0.75), -- used only when Crate.Beams cannot be measured
		ArcControlSide = 0.1,
		ArcControlY = 0.1,
		PopFromScale = 0.6,
		SettleDrop = 0.04,
		PathSparkleShare = 0.25, -- of a rarity's sparkles, spent along the rise; the rest on landing
		RefundCoins = 6,
		WorldBeamTransparency = 0.35,
		Beam = { WidthShare = 0.38, HeightShare = 0.97, Max = 5 }, -- shares of the chest
		BeamRotations = {
			[2] = { -14, 14 },
			[3] = { -24, 0, 24 },
			[4] = { -38, -14, 12, 36 },
			[5] = { -44, -22, 0, 22, 44 },
		},
		-- A row with no RaysColor has no rays, and one with no RainbowTransparency no rainbow.
		Rarities = {
			Common = {
				Glow = hex("#B8B8B8"),
				BeamCount = 2,
				BeamColor = hex("#FFFFFF"),
				Sparkles = 6,
			},
			Uncommon = {
				Glow = hex("#7FDC6A"),
				BeamCount = 3,
				BeamColor = hex("#BFF5B0"),
				RaysColor = hex("#7FDC6A"),
				RaysTransparency = 0.7,
				RaysSpin = 12,
				Sparkles = 10,
			},
			Rare = {
				Glow = hex("#5AA9FF"),
				BeamCount = 4,
				BeamColor = hex("#A8D4FF"),
				RaysColor = hex("#5AA9FF"),
				RaysTransparency = 0.5,
				RaysSpin = 18,
				Sparkles = 16,
				BloomPeak = 0.2,
			},
			Epic = {
				Glow = hex("#C07BFF"),
				BeamCount = 4,
				BeamColor = hex("#E0C2FF"),
				RaysColor = hex("#C07BFF"),
				RaysTransparency = 0.35,
				RaysSpin = 18,
				Sparkles = 24,
				BloomPeak = 0.35,
			},
			Legendary = {
				Glow = hex("#FFB02E"),
				BeamCount = 5,
				BeamColor = hex("#FFD24A"),
				RaysColor = hex("#FFE17A"),
				RaysTransparency = 0.25,
				RaysSpin = 24,
				RainbowTransparency = 0.45,
				Sparkles = 32,
				BloomPeak = 0.5,
			},
			Mythic = {
				Glow = hex("#FF5A8A"),
				BeamCount = 5,
				RainbowBeams = true,
				RaysColor = hex("#FFFFFF"),
				RaysTransparency = 0.15,
				RaysSpin = 30,
				RainbowTransparency = 0,
				Sparkles = 40,
				BloomPeak = 0.7,
			},
		} :: { [string]: any },
	},

	Polish = { Enabled = POLISH_ENABLED and VOXEL3D_ENABLED }, -- its rows, clips and hand all need the pack

	-- Release 2 kit art (architecture-kit.md sections 1 and 2). Code reads Shared.KitAssets.Enabled(), never this
	-- Enabled, so the harness keeps a Studio-only override. The fallback families need the voxel pack, and the
	-- Polish-off boot (C114) turns kit art off with it. These rows are the only family config: new content is a row.
	KitArt = {
		Enabled = KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED,
		AssetsFolder = "Assets", -- ReplicatedStorage.Assets
		FallbackFolder = "Models", -- Assets.Models: today's voxel templates, the rollback
		SourceFolder = "KitArt", -- ServerStorage.KitArt.<Source>: the saved templates (world/43..46)
		ArmorSource = "Armor", -- ServerStorage.KitArt.Armor: server only, never copied (Services.KitArt.Armor)
		-- In match order, longest prefix first within a family. A key starting with From is the kit key To .. rest.
		Families = {
			{
				Name = "Wearables",
				Source = "Wearables",
				Target = { "Wearables" },
				Fallback = false,
				Prefixes = {
					{ From = "Cos_Outfit_", To = "Outfit_" },
					{ From = "Cos_Head_", To = "Head_" },
					{ From = "Cos_Cape_", To = "Cape_" },
					{ From = "CapeMesh_", To = "Cape_" },
					{ From = "Outfit_", To = "Outfit_" },
					{ From = "Head_", To = "Head_" },
					{ From = "Cape_", To = "Cape_" },
				},
			},
			{
				Name = "Items",
				Source = "Items",
				Target = { "Items" },
				Fallback = true,
				Prefixes = {
					{ From = "Item_", To = "Item_" },
					{ From = "Bow_", To = "Bow_" },
					{ From = "Prop_", To = "Prop_" },
				},
			},
			{
				Name = "Chests",
				Source = "Chests",
				Target = { "Chests" },
				Fallback = true,
				Prefixes = { { From = "Chest_", To = "Chest_" } },
			},
			{
				Name = "Fx",
				Source = "Fx",
				Target = { "Fx", "Cos" },
				Fallback = true,
				Prefixes = { { From = "Fx_", To = "Fx_" } },
			},
		},
		WearSlots = { Head = true, Cape = true, Outfit = true } :: { [string]: boolean },
		-- The kit frame (tools/kit/make_wear.py HAT_SEAT, CAPE_JOINT = MetaConfig Cosmetics.CapeJointC0).
		Seats = { Head = Vector3.new(0, 0.75, 0), Cape = Vector3.new(0, 1.125, 0.47) },
		HandleName = "Handle",
		HandleSize = 0.2,
		Attributes = {
			Key = "KitKey",
			Family = "KitFamily",
			Slot = "KitSlot",
			StandIn = "KitStandIn",
			Digest = "KitDigest",
			HidesHair = "KitHidesHair",
			Part = "KitPart",
			Offset = "KitOffset",
			Hinge = "KitHinge",
			Mesh = "KitMesh", -- every template part: the name of its mesh (Slice 10 decision 6)
			SpinAxis = "KitSpinAxis", -- a hat's Spin part: the unit axis it turns about, in the seat frame
			SpinPivot = "KitSpinPivot", -- the point it turns about, in the seat frame
			SpinSeconds = "KitSpinSeconds", -- seconds per turn
			Culled = "KitCulled", -- client only: an outfit the phone cull hides (AnimationPlayer sets, CharacterSkin reads)
		},
		-- Slice 10 template part names (decision 6). A glow part is its piece's name plus GlowSuffix.
		Parts = {
			Shell = "Shell", -- a hat's body
			Collar = "Collar", -- a cape's top piece, welded to the Handle
			Spin = "Spin", -- a hat's turning piece
			RowPrefix = "Row", -- a cape's hinged rows, Row1 (top) to Row<RowCount>
			RowCount = 5,
			GlowSuffix = "_Glow",
		},
		-- The Motor6Ds Shared.Wear makes when it attaches; never Config.Anim.CapeJointName (decision 10).
		Joints = { HingePrefix = "CapeRow", Spin = "HatSpin" },
		-- Where a worn class outfit shows in a match (amendment A3): "OwnClass" (only while its own class plays),
		-- "Any" or "Never". The hub and the dressing room always show it. Shared.Wear keeps a Studio override.
		OutfitInMatch = "OwnClass",
		-- Studs a cape row's KitHinge may sit from its row's top face: the 0.04 row overlap plus 0.01.
		HingeTolerance = 0.05,
	},

	-- Release 2's dressing room (architecture-wardrobe.md, 2a). Code reads Controllers.Wardrobe.On(), never this
	-- Enabled, so the harness keeps a Studio-only override. The room wears kit art only and needs the polish pack (its
	-- clips, ClassGear and the stage-away attribute), so it is off whenever either is. Model space: Origin is the
	-- floor-top centre at the podium; the camera side is -Z. Rects are viewport px; Layout rows are LockerPanel paths.
	Wardrobe = {
		Enabled = WARDROBE_ENABLED and KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED,
		AssetName = "Wardrobe", -- ReplicatedStorage.Assets.Wardrobe, the saved stage (world/47)
		CloneName = "WardrobeClone",
		StagePosition = Vector3.new(0, 5000, 600), -- 600 from the Vault
		Required = {
			"Origin",
			"Anchor_Clone",
			"Anchor_Dummy",
			"Anchor_Board",
			"Anchor_Mannequin",
			"Turntable",
			"WearRing",
			"Mannequin",
			"Dummy",
			"Easel",
			"Lights",
		},
		Attributes = {
			Shot = "Shot",
			TryOns = "TryOns",
			Turn = "Turn",
			Chip = "Chip",
			Layout = "Layout",
			Sheet = "Sheet",
			OfferSource = "OfferSource",
			OfferId = "OfferId",
			Prompted = "Prompted",
			OpenedFrom = "OpenedFrom",
		},
		Rig = { SpeedAttribute = "PreviewSpeed", CapeAttribute = "PreviewCapeDeg" }, -- AnimationPlayer reads both
		Room = {
			CameraBox = { Min = Vector3.new(-15, 1, -16.5), Max = Vector3.new(15, 20.5, 9.5) }, -- X clear of the bookshelf and mirror
		},
		Boxes = {
			Full = { Center = Vector3.new(0, 4.4, 0), Size = Vector3.new(8, 7.4, 8) },
			Wide = { Center = Vector3.new(0, 4.6, 0), Size = Vector3.new(10, 8, 10) },
			Upper = { Center = Vector3.new(0, 5.6, 0), Size = Vector3.new(2.8, 3.6, 2) },
			Head = { Center = Vector3.new(0, 6.25, 0), Size = Vector3.new(1.8, 1.8, 1.8) },
			HeadHat = { Center = Vector3.new(0, 6.7, 0), Size = Vector3.new(2.4, 2.7, 2.4) },
			Tag = { Center = Vector3.new(0, 6.4, 0), Size = Vector3.new(3, 6.2, 1.5) },
			Lap = { Center = Vector3.new(0, 3.5, 0), Size = Vector3.new(14, 7, 14) },
			Fx = { Center = Vector3.new(-1.8, 4, -0.6), Size = Vector3.new(11, 8, 8) },
			Frame = { Center = Vector3.new(-4, 4.2, 1.6), Size = Vector3.new(13, 7.4, 6) },
			Board = { Center = Vector3.new(-8.5, 4.4, 3), Size = Vector3.new(4.4, 3.4, 0.6) },
			-- PhoneBox boxes: the collapsed phone sheet's tighter frames, so the camera stays inside Room.CameraBox.
			FullPhone = { Center = Vector3.new(0, 4.5, 0), Size = Vector3.new(4, 7, 3) },
			FxPhone = { Center = Vector3.new(-2.8, 4.2, -0.6), Size = Vector3.new(8.8, 6.4, 3.2) },
			LapPhone = { Center = Vector3.new(0, 4, 0), Size = Vector3.new(13, 4.5, 5) },
			-- Slice 11: the Aura chip's Wide shot on the collapsed sheet, from the feet (its ring) to the head.
			WidePhone = { Center = Vector3.new(0, 3.7, 0), Size = Vector3.new(5.6, 7.4, 5) },
		} :: { [string]: { Center: Vector3, Size: Vector3 } },
		-- Detail: the box for the expanded phone strip; Follow: Solve.FollowBox (Upper) on the clone as it laps.
		-- PhoneBox: the box for the collapsed phone sheet (WardrobeRules.BoxFor); Box everywhere else.
		-- PhoneSide (PH-2): fields the phone's side column frames with in place of the row's own (WardrobeRules.ShotRow,
		-- only on the PhoneSide rect), so the desktop and the sheet never read it.
		Shots = {
			Full = {
				Box = "Full",
				Detail = "Upper",
				Yaw = 30,
				Pitch = -12,
				Fov = 50,
				Margin = 0.1,
				PhoneBox = "FullPhone",
			},
			Face = { Box = "Head", Detail = "Head", Yaw = 8, Pitch = 0, Fov = 42, Fill = 0.45 },
			Head = {
				Box = "HeadHat",
				Detail = "HeadHat",
				Yaw = 32,
				Pitch = -6,
				Fov = 42,
				Fill = 0.55,
			},
			Back = {
				Box = "Full",
				Detail = "Upper",
				Yaw = 24,
				Pitch = -12,
				Fov = 50,
				Margin = 0.1,
				Turn = 160,
				PhoneBox = "FullPhone",
			},
			Outfit = {
				Box = "Full",
				Detail = "Upper",
				Yaw = 30,
				Pitch = -12,
				Fov = 50,
				Margin = 0.1,
				SpinSeconds = 4,
				PhoneBox = "FullPhone",
			},
			Tag = { Box = "Tag", Detail = "Head", Yaw = 0, Pitch = 0, Fov = 46, Margin = 0.1 },
			Trail = {
				Box = "Lap",
				Detail = "Follow",
				Yaw = 24,
				Pitch = -30,
				Fov = 52,
				Margin = 0.06,
				PhoneBox = "LapPhone",
			},
			Fx = {
				Box = "Fx",
				Detail = "Upper",
				Yaw = 8,
				Pitch = -10,
				Fov = 46,
				Margin = 0.1,
				FaceAnchor = "Anchor_Dummy",
				PhoneBox = "FxPhone",
			},
			Frame = {
				Box = "Frame",
				Detail = "Board",
				Yaw = -20,
				Pitch = -8,
				Fov = 50,
				Margin = 0.1,
				PhoneBox = "Board",
				MinRowPx = 14,
			},
			Wide = {
				Box = "Wide",
				Detail = "Upper",
				Yaw = 30,
				Pitch = -12,
				Fov = 54,
				Margin = 0.12,
				PhoneBox = "WidePhone",
				PhoneSide = { Yaw = 20 }, -- the Aura's WidePhone box fits the side column's stage only from here
			},
		} :: { [string]: { [string]: any } },
		ChipShots = {
			Skin = "Full",
			Hair = "Face",
			Eyes = "Face",
			Head = "Head",
			Outfit = "Outfit",
			Cape = "Back",
			NameColor = "Tag",
			Title = "Tag",
			Frame = "Frame",
			KillMessage = "Fx",
			DropTrail = "Trail",
			KillFx = "Fx",
			Aura = "Wide",
			WinFx = "Full",
		} :: { [string]: string },
		-- The fit's search (WardrobeRules.SolveShot): 5% steps out from the closed form, 2 degree FOV steps.
		Solve = {
			StepGrowth = 1.05,
			MaxSteps = 40,
			FovStep = 2,
			FollowBox = "Upper", -- the expanded strip follows the lapping clone's upper body
			MinDistance = 0.01,
		},
		Camera = {
			FovMin = 40,
			FovMax = 60,
			OpenPull = 1.3,
			ZoomMin = 0.6,
			ZoomMax = 1.6,
			WheelStep = 0.1,
			ZoomGlideSeconds = 0.2,
			NominalViewport = Vector2.new(1920, 1080), -- used while the viewport is unset (Kit.ViewportUnsetMax)
		},
		Turn = {
			DegreesPerPixel = 0.45,
			GlideSeconds = 0.35,
			ButtonSeconds = 0.6,
			Front = 0,
			Side = 90,
			Back = 180,
			TickDegrees = 30,
			TicksPerSecondMax = 4,
			KeyDegreesPerSecond = 120,
			StickDegreesPerSecond = 180,
			StickDeadZone = 0.2,
		},
		Lap = { Radius = 6, Speed = 16 }, -- Config.Character.WalkSpeed; about 2.4 s a lap
		Cape = {
			SwayDegrees = 3,
			SwaySeconds = 2.4,
			SwingPerDegreePerSecond = 0.05,
			SwingMax = 20,
			SettleSeconds = 0.6,
		},
		Clips = { Flex = "Kill_Flex", FlexEverySeconds = 4, Win = "Win_Dance1" },
		Times = {
			Cut = 0.12,
			Uncover = 0.14,
			Settle = 0.75,
			CloseCut = 0.12,
			CloseUncover = 0.14,
			ReducedFade = 0.15,
			HintSeconds = 4,
			PopSeconds = 0.18,
			OfferReturn = 1,
			SparkleSeconds = 2, -- a try-on's sparkle burst is destroyed after this
		},
		Wipe = {
			Name = "WardrobeWipe",
			Color = hex("#F0A020"),
			Stagger = 0.08,
			TileSeconds = 0.04,
			Rows = 5,
			MaxCols = 14,
			Overlap = 1.04,
			StudTile = UDim2.fromScale(0.5, 0.5),
			StudTransparency = 0.2,
			DisplayOrder = 30,
		},
		Grade = {
			Name = "WardrobeGrade",
			Brightness = 0.02,
			Contrast = 0.05,
			Saturation = 0.04,
			TintColor = hex("#FFF8F0"),
		},
		-- 0: the contract's fallback (Risk Areas, issue #4). The 2a frames session measured the room brightening 8-10 s
		-- after the cut; with these at 0 the stage lights stay dark from the first frame and the preset carries the look.
		Lights = {
			Key = 0,
			Rim = 0,
			Candle = 0,
			CandleRange = 8,
			KeyName = "Key",
			RimName = "Rim",
		},
		Sparkle = { Template = "RaritySparkle", Count = 12, LowEndCount = 6 },
		Ring = { Cubes = 24, Rise = 1.5, Seconds = 0.6, CubePrefix = "Cube_" },
		WearAll = { GapMargin = 0.1, ConfirmSeconds = 2 },
		Edges = { TryOn = hex("#3FE6FF"), Thickness = 3 },
		Board = { PixelsPerStud = 50, RowTextSize = 22, RowStuds = 0.44, YouRow = 2, Rows = 3 },
		Sounds = {
			Open = { "WardrobeOpen" },
			Close = { "UiClose", "WardrobeClose" },
			Tab = { "UiTab" },
			TryOn = { "TryOn" },
			Wear = { "Equip", "Wear" },
			TakeOff = { "TakeOff" },
			Tick = { "TurnTick" },
			Button = { "UiClick", "Swish" },
			Room = "RoomTone",
			RoomFadeSeconds = 0.4,
			Offer = { "UiOpen" },
		},
		-- The turntable and the lap (Controllers.WardrobeStage): a glide is 95% done in its seconds (1 - e^-3).
		Feel = { GlideRate = 3, TurnEpsilon = 0.05, SettleSnap = 0.01, LapLookAhead = 0.05 },
		Cards = {
			Template = "WardrobeCard", -- HubPanels.Templates.WardrobeCard
			Prefix = "ItemCard_", -- C130 WearOnly and K2's KitProbe read this prefix
			LockedOrder = 100,
			GlowName = "TryOnGlow",
			WiredAttribute = "WardrobeWired",
			-- R2-S10-ROOMTEX (Aiden, 2026-11-14): while atlas-v6 is the atlas in use, a
			-- Head, Cape or Outfit card that is not selected shows its own cell, and only
			-- the selected card mounts its model; a key with no cell mounts as before.
			-- false: every kit card mounts (today's path). Read by Controllers.Wardrobe.
			Flat = true,
		},
		Tray = {
			ChipPrefix = "TrayChip_",
			Height = 44,
			MinWidth = 52,
			RemoveSize = 44,
			TextSize = 16,
			Padding = 8,
			WearAllOrder = 1000,
		},
		Input = {
			Priority = Enum.ContextActionPriority.High.Value,
			TapPixels = 8,
			Actions = {
				Turn = "WardrobeTurn",
				Wear = "WardrobeWear",
				Group = "WardrobeGroup",
				Escape = "WardrobeEscape",
			},
		},
		-- Controllers.WardrobeLayout's rows (section 6). Enter runs in every mode; Side, Collapsed, Expanded and PhoneSide
		-- are per element, and Expanded applies over Collapsed. A path segment "@Class" is that class's first child. FreeAt
		-- puts an element at a point of the free rect (a share of it) plus an offset, in content px.
		Layout = {
			ListShare = 0.31,
			ListMin = 380,
			ListMax = 560,
			Margin = 8,
			SheetCollapsed = 120,
			SheetExpanded = 210,
			ActionColumn = 196,
			HandlePullPixels = 24, -- a handle drag down this far collapses the sheet
			-- PH-2 (Aiden, "A, side column"): the phone's layout. "PhoneSide" is the full-height column on the right,
			-- with nothing to open or close (PhoneSide rows on the saved GUI, like Side); "Sheet" is 2a's bottom sheet
			-- (Collapsed and Expanded) and the one-row rollback. The desktop is Side either way.
			PhoneMode = "PhoneSide",
			Free = {
				Side = { Left = 16, Top = 16, Right = 24, Bottom = 76 }, -- right of the list: W - L - 40 wide
				Collapsed = { Left = 60, Top = 8, Right = 62, Bottom = 128 },
				Expanded = { Left = 8, Top = 8, Right = 62, Bottom = 218 },
				-- left of the 400 px column (8 + 400 + 8), above the stage floor's buttons: 348 x 264 at 772 x 332
				PhoneSide = { Left = 8, Top = 8, Right = 416, Bottom = 60 },
			},
			Enter = {
				[""] = {
					AnchorPoint = Vector2.zero,
					Position = UDim2.fromScale(0, 0),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
				},
				["@UIStroke"] = { Enabled = false },
				["@UISizeConstraint"] = {
					MinSize = Vector2.zero,
					MaxSize = Vector2.new(math.huge, math.huge),
				},
				["@UIScale"] = { Scale = 1 },
				TitleBar = { Visible = false },
				Body = { Visible = false },
				-- The panel's own dressing would draw over the whole stage once the panel fills the screen.
				StudOverlay = { Visible = false },
				TitleBarFill = { Visible = false },
				HeaderLine = { Visible = false },
				WardrobeList = { Visible = true },
				StageControls = { Visible = true },
				WardrobeOffer = { Visible = false },
			} :: { [string]: { [string]: any } },
			Elements = {
				{
					Path = "WardrobeList",
					Side = {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -8, 0, 8),
						Size = UDim2.new(0.31, 0, 1, -16),
					},
					Collapsed = {
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.fromScale(0, 1),
						Size = UDim2.new(1, 0, 0, 120),
					},
					Expanded = { Size = UDim2.new(1, 0, 0, 210) },
					-- PH-2: the full-height column on the right (content x W-408..W-8, y 4..H-4)
					PhoneSide = {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -8, 0, 4),
						Size = UDim2.new(0, 400, 1, -8),
					},
				},
				{
					Path = "WardrobeList.@UISizeConstraint",
					Side = { MinSize = Vector2.new(380, 0), MaxSize = Vector2.new(560, 10000) },
					Collapsed = {
						MinSize = Vector2.zero,
						MaxSize = Vector2.new(math.huge, math.huge),
					},
					PhoneSide = {
						MinSize = Vector2.zero,
						MaxSize = Vector2.new(math.huge, math.huge),
					},
				},
				{
					Path = "WardrobeList.Handle",
					Side = { Visible = false },
					Collapsed = { Visible = true, Position = UDim2.new(0.5, -32, 0, -28) },
					PhoneSide = { Visible = false },
				},
				{
					Path = "WardrobeList.Header",
					Side = { Visible = true },
					Collapsed = { Visible = false },
					PhoneSide = { Visible = false },
				},
				-- PH-2 issue #1: the header's two strips under the Header frame, hidden with it on every phone layout.
				{
					Path = "WardrobeList.HeaderFill",
					Side = { Visible = true },
					Collapsed = { Visible = false },
					PhoneSide = { Visible = false },
				},
				{
					Path = "WardrobeList.HeaderLine",
					Side = { Visible = true },
					Collapsed = { Visible = false },
					PhoneSide = { Visible = false },
				},
				{
					Path = "WardrobeList.Groups",
					Collapsed = {
						Position = UDim2.fromOffset(8, 8),
						Size = UDim2.fromOffset(144, 44),
					},
					-- PH-2b: the chosen tab (104) and two 44 px tiles, 6 apart (the strip's saved list padding)
					PhoneSide = {
						Position = UDim2.fromOffset(8, 6),
						Size = UDim2.fromOffset(204, 44),
					},
				},
				-- PH-2b: the side column's group tabs are picture-only 44 x 44 tiles; Layout.Chosen widens the one you are
				-- on and shows its name. Each property Chosen sets has its PhoneSide row here, so Enter keeps it.
				{
					Path = "WardrobeList.Groups.LookTab",
					PhoneSide = { Size = UDim2.new(0, 44, 1, 0) },
				},
				{
					Path = "WardrobeList.Groups.NameTab",
					PhoneSide = { Size = UDim2.new(0, 44, 1, 0) },
				},
				{
					Path = "WardrobeList.Groups.EffectsTab",
					PhoneSide = { Size = UDim2.new(0, 44, 1, 0) },
				},
				{
					Path = "WardrobeList.Groups.LookTab.Label",
					PhoneSide = { Visible = false },
				},
				{
					Path = "WardrobeList.Groups.NameTab.Label",
					PhoneSide = { Visible = false },
				},
				{
					Path = "WardrobeList.Groups.EffectsTab.Label",
					PhoneSide = { Visible = false },
				},
				{
					Path = "WardrobeList.Sections",
					Collapsed = {
						Position = UDim2.fromOffset(160, 8),
						Size = UDim2.new(1, -372, 0, 44),
					},
					Expanded = { Size = UDim2.new(1, -600, 0, 44) }, -- the match switch takes the row's end
					PhoneSide = {
						Position = UDim2.fromOffset(8, 54),
						Size = UDim2.new(1, -16, 0, 44),
					},
				},
				{
					Path = "WardrobeList.RoomHint",
					Side = { Visible = true },
					Collapsed = { Visible = false },
					PhoneSide = { Visible = false },
				},
				{
					Path = "WardrobeList.CardGrid",
					Side = { ScrollingDirection = Enum.ScrollingDirection.Y },
					Collapsed = {
						Position = UDim2.fromOffset(8, 60),
						Size = UDim2.new(1, -220, 0, 56),
						ScrollingDirection = Enum.ScrollingDirection.X,
						AutomaticCanvasSize = Enum.AutomaticSize.X,
						CanvasSize = UDim2.new(),
					},
					Expanded = {
						Size = UDim2.new(1, -220, 0, 142),
						ScrollingDirection = Enum.ScrollingDirection.Y,
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
					},
					-- PH-2: the cards at column x 8..392, y 104..222 (two rows of 189 x 56 in view, scrolling down): the
					-- grid's saved UIPadding (4 a side) sits inside this frame, so it is 4 px larger on every side.
					-- PH-2b: it reaches the action bar's top (column H - 98), so a taller phone gives the cards the extra
					-- height; at 332 it is the same 126 px.
					PhoneSide = {
						Position = UDim2.fromOffset(4, 100),
						Size = UDim2.new(1, -8, 1, -198),
						ScrollingDirection = Enum.ScrollingDirection.Y,
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.new(),
					},
				},
				{
					Path = "WardrobeList.CardGrid.@UIGridLayout",
					Side = { CellSize = UDim2.new(0.5, -4, 0, 86) },
					Collapsed = {
						CellSize = UDim2.fromOffset(134, 56),
						FillDirection = Enum.FillDirection.Vertical,
						FillDirectionMaxCells = 1,
					},
					Expanded = {
						CellSize = UDim2.new(0.25, -6, 0, 64),
						FillDirection = Enum.FillDirection.Horizontal,
						FillDirectionMaxCells = 4,
					},
					PhoneSide = {
						CellSize = UDim2.new(0.5, -3, 0, 56),
						CellPadding = UDim2.fromOffset(6, 6),
						FillDirection = Enum.FillDirection.Horizontal,
						FillDirectionMaxCells = 2,
					},
				},
				{
					Path = "WardrobeList.TryOnTray",
					Side = { Visible = true },
					Collapsed = { Visible = false },
					Expanded = {
						Visible = true,
						AnchorPoint = Vector2.zero,
						Position = UDim2.new(1, -204, 0, 8),
						Size = UDim2.fromOffset(196, 44),
					},
					-- PH-2: the Wear all pill in the column's first row, beside the group tabs. PH-2b: right of the 204 px
					-- tab strip (10 px gap), 12 px left of Close.
					PhoneSide = {
						Visible = true,
						AnchorPoint = Vector2.zero,
						Position = UDim2.fromOffset(222, 6),
						Size = UDim2.fromOffset(112, 44),
					},
				},
				{
					Path = "WardrobeList.TryOnTray.WearAllButton",
					Expanded = { Size = UDim2.fromScale(1, 1) },
					PhoneSide = { Size = UDim2.fromScale(1, 1) },
				},
				{
					Path = "WardrobeList.ActionBar",
					Collapsed = {
						AnchorPoint = Vector2.zero,
						Position = UDim2.new(1, -204, 0, 0),
						Size = UDim2.new(0, 196, 1, 0),
					},
					-- PH-2b: pinned to the column's bottom (its buttons 6 px above it, at column y 226..318 at 332)
					PhoneSide = {
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.new(0, 8, 1, -6),
						Size = UDim2.new(1, -16, 0, 92),
					},
				},
				{
					Path = "WardrobeList.ActionBar.ItemName",
					Collapsed = { Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 18) },
					Expanded = { Position = UDim2.fromOffset(0, 106) },
					PhoneSide = { Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 18) },
				},
				{
					Path = "WardrobeList.ActionBar.ItemLine",
					Collapsed = {
						Position = UDim2.fromOffset(0, 26),
						Size = UDim2.new(1, 0, 0, 18),
					},
					Expanded = {
						Position = UDim2.fromOffset(0, 124),
						Size = UDim2.new(1, 0, 0, 16),
					},
					PhoneSide = {
						Position = UDim2.fromOffset(0, 18),
						Size = UDim2.new(1, 0, 0, 18),
					},
				},
				{
					Path = "WardrobeList.ActionBar.ItemNote",
					Collapsed = { Visible = false },
					PhoneSide = { Visible = false },
				},
				{
					Path = "WardrobeList.ActionBar.MainButton",
					Collapsed = {
						AnchorPoint = Vector2.zero,
						Position = UDim2.fromOffset(0, 64),
						Size = UDim2.fromOffset(196, 56),
					},
					Expanded = { Position = UDim2.fromOffset(0, 148) },
					-- PH-2: centred at content (W-114, 297), in the right thumb's corner
					PhoneSide = {
						AnchorPoint = Vector2.zero,
						Position = UDim2.fromOffset(188, 42),
						Size = UDim2.fromOffset(196, 50),
					},
				},
				{
					Path = "WardrobeList.ActionBar.SecondaryButton",
					Collapsed = { Visible = false },
					Expanded = {
						Visible = true,
						AnchorPoint = Vector2.zero,
						Position = UDim2.fromOffset(0, 58),
						Size = UDim2.fromOffset(196, 44),
					},
					PhoneSide = {
						AnchorPoint = Vector2.zero,
						Position = UDim2.fromOffset(0, 42),
						Size = UDim2.fromOffset(180, 50),
					},
				},
				{
					Path = "WardrobeOffer",
					Side = {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -8, 0, 8),
						Size = UDim2.new(0.31, 0, 1, -16),
					},
					Collapsed = {
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.fromScale(0, 1),
						Size = UDim2.new(1, 0, 0, 210),
					},
					-- PH-2: the offer takes the column's footprint
					PhoneSide = {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -8, 0, 4),
						Size = UDim2.new(0, 400, 1, -8),
					},
				},
				{
					Path = "WardrobeOffer.@UISizeConstraint",
					Side = { MinSize = Vector2.new(380, 0), MaxSize = Vector2.new(560, 10000) },
					Collapsed = {
						MinSize = Vector2.zero,
						MaxSize = Vector2.new(math.huge, math.huge),
					},
					PhoneSide = {
						MinSize = Vector2.zero,
						MaxSize = Vector2.new(math.huge, math.huge),
					},
				},
				{
					Path = "WardrobeOffer.BackButton",
					Collapsed = { AnchorPoint = Vector2.zero, Position = UDim2.fromOffset(8, 8) },
				},
				{
					Path = "WardrobeOffer.PriceRow",
					Collapsed = {
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.new(1, -8, 1, -8),
						Size = UDim2.fromOffset(196, 56),
					},
					PhoneSide = {
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.new(1, -8, 1, -6),
						Size = UDim2.fromOffset(196, 56),
					},
				},
				{
					Path = "WardrobeOffer.PriceRow.GemButton",
					Collapsed = { Size = UDim2.fromOffset(196, 56) },
					PhoneSide = { Size = UDim2.fromOffset(196, 56) },
				},
				{
					Path = "WardrobeOffer.PriceRow.RobuxButton",
					Collapsed = { Size = UDim2.fromOffset(196, 56) },
					PhoneSide = { Size = UDim2.fromOffset(196, 56) },
				},
				{
					Path = "WardrobeOffer.PriceRow.AltLink",
					Collapsed = {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(0, -8, 0.5, 0),
						Size = UDim2.fromOffset(160, 44),
					},
					PhoneSide = {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(0, -8, 0.5, 0),
						Size = UDim2.fromOffset(160, 44),
					},
				},
				-- The offer's chips on the phone sheet: a 2x2 grid between the title lines and the price row (Chip bottoms at
				-- y 136, the PriceRow's top at 146); the list's 6 px Padding spaces both axes once it Wraps. PhoneSide keeps
				-- the saved vertical list of four 44 px rows (y 58..252, the PriceRow's top at 262).
				{
					Path = "WardrobeOffer.Chips",
					Collapsed = {
						Position = UDim2.fromOffset(8, 58),
						Size = UDim2.new(1, -16, 0, 78),
					},
					PhoneSide = { Position = UDim2.fromOffset(8, 58) },
				},
				{
					Path = "WardrobeOffer.Chips.@UIListLayout",
					Collapsed = { FillDirection = Enum.FillDirection.Horizontal, Wraps = true },
				},
				{
					Path = "WardrobeOffer.Chips.Chip1",
					Collapsed = { Size = UDim2.new(0.5, -3, 0, 36) },
				},
				{
					Path = "WardrobeOffer.Chips.Chip2",
					Collapsed = { Size = UDim2.new(0.5, -3, 0, 36) },
				},
				{
					Path = "WardrobeOffer.Chips.Chip3",
					Collapsed = { Size = UDim2.new(0.5, -3, 0, 36) },
				},
				{
					Path = "WardrobeOffer.Chips.Chip4",
					Collapsed = { Size = UDim2.new(0.5, -3, 0, 36) },
				},
				{
					Path = "StageControls.CloseButton",
					Side = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14) },
					Collapsed = {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -8, 0, 4),
					},
					-- PH-2: content (W-62..W-16, 4..48) over the column's top right, 10 px above the chip row (y 58)
					PhoneSide = {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -16, 0, 4),
					},
				},
				-- PH-2: on the side column's stage floor (content y H-52..H-8), beside the match switch
				{
					Path = "StageControls.FrontButton",
					Side = {
						AnchorPoint = Vector2.zero,
						Size = UDim2.fromOffset(96, 44),
						FreeAt = { At = Vector2.new(0.5, 1), Offset = Vector2.new(-152, 16) },
					},
					Collapsed = {
						Visible = true,
						AnchorPoint = Vector2.zero,
						Position = UDim2.fromOffset(8, 8),
						Size = UDim2.fromOffset(44, 44),
					},
					Expanded = { Visible = false },
					PhoneSide = {
						Visible = true,
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.new(0, 210, 1, -8),
						Size = UDim2.fromOffset(44, 44),
					},
				},
				{
					Path = "StageControls.SideButton",
					Side = {
						AnchorPoint = Vector2.zero,
						Size = UDim2.fromOffset(96, 44),
						FreeAt = { At = Vector2.new(0.5, 1), Offset = Vector2.new(-48, 16) },
					},
					Collapsed = {
						Visible = true,
						AnchorPoint = Vector2.zero,
						Position = UDim2.fromOffset(8, 58),
						Size = UDim2.fromOffset(44, 44),
					},
					Expanded = { Visible = false },
					PhoneSide = {
						Visible = true,
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.new(0, 260, 1, -8),
						Size = UDim2.fromOffset(44, 44),
					},
				},
				{
					Path = "StageControls.BackButton",
					Side = {
						AnchorPoint = Vector2.zero,
						Size = UDim2.fromOffset(96, 44),
						FreeAt = { At = Vector2.new(0.5, 1), Offset = Vector2.new(56, 16) },
					},
					Collapsed = {
						Visible = true,
						AnchorPoint = Vector2.zero,
						Position = UDim2.fromOffset(8, 108),
						Size = UDim2.fromOffset(44, 44),
					},
					Expanded = { Visible = false },
					PhoneSide = {
						Visible = true,
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.new(0, 310, 1, -8),
						Size = UDim2.fromOffset(44, 44),
					},
				},
				{
					Path = "StageControls.MatchLookToggle",
					Side = {
						AnchorPoint = Vector2.zero,
						Position = UDim2.new(0, 16, 1, -60),
						Size = UDim2.fromOffset(220, 44),
					},
					Collapsed = { Visible = false },
					Expanded = {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -212, 1, -202),
					},
					PhoneSide = {
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.new(0, 8, 1, -8),
						Size = UDim2.fromOffset(196, 44),
					},
				},
				-- PH-2: the match switch's two labels in its 196 px phone size ("In a match as Forager" fits 140 px)
				{
					Path = "StageControls.MatchLookToggle.State",
					PhoneSide = {
						Position = UDim2.new(0, 6, 0.5, 0),
						Size = UDim2.fromOffset(40, 28),
					},
				},
				{
					Path = "StageControls.MatchLookToggle.Label",
					PhoneSide = {
						Position = UDim2.fromOffset(50, 0),
						Size = UDim2.new(1, -56, 1, 0),
						TextSize = 14,
					},
				},
				{
					Path = "StageControls.TurnHint",
					-- just above Front/Side/Back (desktop) or the sheet (phone), below the clone
					Side = {
						AnchorPoint = Vector2.new(0.5, 1),
						FreeAt = { At = Vector2.new(0.5, 1), Offset = Vector2.new(0, 8) },
					},
					Collapsed = {
						AnchorPoint = Vector2.new(0.5, 1),
						FreeAt = { At = Vector2.new(0.5, 1), Offset = Vector2.new(0, 8) },
					},
					Expanded = { Visible = false },
					-- PH-2: inside the side column's stage, at its bottom centre over the turntable
					PhoneSide = {
						AnchorPoint = Vector2.new(0.5, 1),
						FreeAt = { At = Vector2.new(0.5, 1), Offset = Vector2.new(0, -8) },
					},
				},
				-- The phone's kill feed spot (Phone.MatchHud.KillFeed, top right since Release 1). PH-2: the side column's
				-- stage top right, the nearest spot to the match feed that the column does not cover.
				{
					Path = "StageControls.FeedLine",
					Collapsed = { Copy = { "Phone", "MatchHud", "KillFeed" } },
					PhoneSide = {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -416, 0, 8),
					},
				},
			} :: { { [string]: any } },
			-- PH-2b: the chosen group tab (WardrobeLayout.Choose, from Wardrobe.renderGroups): its picture and its name.
			-- Paths are under the tab ("" is the tab); each property also has a row of the same mode on every tab above,
			-- so Enter keeps it and Leave restores it. Only the side column has rows: Side and the sheet are untouched.
			Chosen = {
				Strip = "WardrobeList.Groups",
				PhoneSide = {
					[""] = { Size = UDim2.new(0, 104, 1, 0) }, -- "Effects" at 18 px is 55 of the Label's 58
					Label = { Visible = true },
				} :: { [string]: { [string]: any } },
			},
		},
		-- Shared.Wear and Shared.NameTag build what CosmeticService built before them, from these rows.
		Wear = {
			CapeName = "Cosmetic_Cape",
			OutfitName = "Cosmetic_Outfit",
			Trail = {
				Name = "Cosmetic_Trail",
				AttachA = "CosmeticTrailA",
				AttachB = "CosmeticTrailB",
				Top = Vector3.new(0, 0.8, 0.5),
				Bottom = Vector3.new(0, -0.8, 0.5),
				MinLength = 0.1,
				Width = { 1, 0 },
				Transparency = { 0.2, 1 },
				DefaultColor = hex("#FFFFFF"),
			},
		},
		Tag = {
			Name = "NameTag",
			NameLabel = "NameLabel",
			TitleLabel = "TitleLabel",
			NameAnchor = Vector2.new(0, 1),
			NamePosition = UDim2.fromScale(0, 1),
			NameSize = UDim2.fromScale(1, 0.55),
			TitleSize = UDim2.fromScale(1, 0.45),
			StrokeTransparency = 0.3,
			DefaultColor = hex("#FFFFFF"),
		},
		Budgets = { StageParts = 300, RoomParticles = 24 },
		-- R2-S10-FEEL (roblox-architect-wardrobe-feel.md, w0-spec.md:159-176): the try-on's sound, sparkle and motion.
		-- Shared.WardrobeRules chooses from these rows, Controllers.WardrobeStage and AnimationPlayer play them, and only
		-- the room reads them, so with the room off (every live client) nothing does.
		WearFeel = {
			-- A Head, Cape or Outfit card's material sound (Meta.Wardrobe.WearMaterial), plus Rare from RareFrom up.
			Sounds = {
				Material = { Cloth = "WearCloth", Metal = "WearMetal" } :: { [string]: string },
				Rare = "WearRare",
				RareFrom = "Epic",
				KitSlots = { Head = true, Cape = true, Outfit = true } :: { [string]: boolean },
			},
			-- Epic and up: Assets.Fx.WearSparkle's emitter on a box round the worn piece, in place of Sparkle's burst.
			-- Gradient: the rarities whose sparks take Theme.RarityGradients' sequence instead of the flat colour.
			-- RoomColor (FEEL fix round 1, F3 #3): below From, Sparkle's burst is tinted this neutral cream, so only
			-- Epic and up sparkle in a colour (decision 4's "neutral" burst).
			Sparkle = {
				Template = "WearSparkle",
				HolderName = "WearSparkleBox",
				From = "Epic",
				Counts = { Epic = 10, Legendary = 12, Mythic = 14 } :: { [string]: number },
				CountRange = { 8, 14 },
				LowEndShare = 0.5,
				Pad = 1.15,
				Gradient = { Mythic = true } :: { [string]: boolean },
				RoomColor = hex("#FFF6E6"),
			},
			-- A card's try-on (FEEL fix rounds 1-2, F3 #1, R2-FEEL-SWAP; revision 2 is Aiden's "quick, then sharpens",
			-- 2026-11-15): the old piece stays until the new one can be drawn whole. From the tap a veiled copy of it
			-- (every visible part at VeilTransparency: drawn, but not seen; for an outfit under a held class look, that
			-- class's gear too) sits in place on the stage in a Folder named WarmName, so the renderer fetches what it
			-- draws with then. It swaps once the copy has been drawn for MinSeconds, every mesh reads Success with
			-- SettleSeconds since the last read that found one on its way, and every texture has finished its first
			-- phase or was never asked for; each floor also lasts at least MinFrames drawn frames. A texture may be
			-- soft for a moment and sharpens after the swap. Never later than MaxSeconds after the tap. From the veil
			-- check (2026-11-15, 42 fps): a request showed by drawn frame 5 (119 ms), a texture was asked for up to 93
			-- ms after its meshes, and the slowest first texture phase ended 0.83 s after its copy appeared. Then the
			-- swap, its sparkle and its motion start in one frame.
			Load = {
				MaxSeconds = 1.2,
				MinSeconds = 0.15,
				SettleSeconds = 0.15,
				MinFrames = 6,
				VeilTransparency = 0.99,
				WarmName = "TryOnWarm",
			},
			-- The clone's try-on motions: a hat pops on, cape rows unroll from the collar, an outfit settles from the
			-- shoulders down (Order: each KitPart limb's place in line, GapSeconds apart). Never longer than MaxSeconds.
			-- FEEL fix round 1 (F3 #2): the hat drops 0.45 studs (2.4 rig pixels) and the outfit settles 0.35, each over
			-- 0.25 s Quad Out (no dip into the head), so a phone sees them.
			Motion = {
				JointName = "TryOnJoint",
				MaxSeconds = 0.5,
				Hat = {
					LiftStuds = 0.45,
					Motion = motion(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				},
				Cape = {
					FoldDegrees = 36,
					RowGapSeconds = 0.06,
					Motion = motion(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				},
				Outfit = {
					LiftStuds = 0.35,
					GapSeconds = 0.075,
					Order = {
						Torso = 0,
						["Left Arm"] = 1,
						["Right Arm"] = 1,
						["Left Leg"] = 2,
						["Right Leg"] = 2,
					} :: { [string]: number },
					Motion = motion(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				},
			},
		},
	},

	-- Live 3D icons (Controllers.Icon3D, RigPreview). Viewports show no particles, beams, lights or
	-- SurfaceGuis, so nothing here may need them.
	Voxel3D = {
		Enabled = VOXEL3D_ENABLED,
		MaxAnimating = 6,
		LowEndMaxAnimating = 2,
		LowEndUseAtlas = true, -- on a low-end device no viewport mounts, and every surface shows its v4 atlas image
		TurnSeconds = 2.5,
		SettleSeconds = 0.25, -- back to the three-quarter pose when a turn ends
		Ambient = hex("#9C9CA8"),
		LightColor = hex("#FFF6E6"),
		LightDirection = Vector3.new(-1, -1.6, 0.8), -- from the camera's side, so the faces it sees are lit
		ViewportZIndex = 0, -- over the host's image, under its children such as the Lock
		CameraFov = 28,
		CameraFrom = Vector3.new(0.75, 0.6, -1), -- from the model toward the three-quarter camera
		BackOutPrefix = "CapeMesh_", -- a cape's outside is its back, so these turn half round to show it
		-- The same for a kit Model whose KitSlot is in this set (Slice 10 decision 14; Icon3D keeps a Studio override).
		BackOutSlots = { Cape = true } :: { [string]: boolean },
		CameraMargin = 1.12, -- 1 touches the edges; a sphere fit, for a model that turns all the way round
		FitMargin = 1.15, -- the same, on the model's own outline as the camera sees it: fills a small well
		ClipFadeSeconds = 0.12, -- AnimationPlayer.Play on a clip Config has no row for
		PortraitCamera = { Height = 1.5, Distance = 14, LookY = -0.1, Yaw = 32 }, -- at CameraFov, root at origin
		-- A portrait holds Kit[1]'s model in its right hand. A thin item stands in the hand's side plane with
		-- its grip pixels at the fist.
		ClassProp = {
			Forward = 0.25, -- studs in front of the arm's bottom face
			FlatDepth = 1, -- a model thinner than this is a flat item
			FlatScale = 0.75,
			FlatGrip = CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(-0.63, 0.63, 0),
			BlockScale = 0.4,
			BlockGrip = CFrame.new(0, -0.35, -0.2),
		},
		-- Where a filed mesh goes when worn (CosmeticService).
		Worn = {
			-- A hat's base centre in the head's frame. The head's centre is 0 and its top 0.75.
			Head = {
				Head_KnightHelm = CFrame.new(0, -0.75, 0),
				Head_Beanie = CFrame.new(0, 0.2, 0),
				Head_PumpkinHat = CFrame.new(0, 0.2, 0),
				Head_Crown = CFrame.new(0, 0.55, 0),
				Head_FlameHalo = CFrame.new(0, 0.8, 0), -- just over the hair; its flame tips reach the name tag
			} :: { [string]: CFrame },
			-- The point on the cape, in its own frame, that hangs from Cosmetics.CapeJointC0.
			Cape = {
				Cape_Autumn = CFrame.new(0, 1.5, 0),
				Cape_Emerald = CFrame.new(0, 1.5, 0),
				Cape_Knight = CFrame.new(0, 1.5, 0),
				Cape_Phoenix = CFrame.new(0, 1.5, 0),
				Cape_Red = CFrame.new(0, 1.5, 0),
				Cape_Starfall = CFrame.new(0, 1.5, 0),
				Cape_Starter = CFrame.new(0, 1.5, 0),
			} :: { [string]: CFrame },
		},
		Panels = {
			UpgradesPanel = true,
			CratesPanel = true,
			ClassesPanel = true,
			ModePicker = true,
			LockerPanel = true,
			IndexPanel = true,
			ShopPanel = true,
		} :: { [string]: boolean },
		-- The art on a FrontFace block's own front, on that same cube.
		BlockFrontMaps = { Chest = "rbxassetid://103259331205815" } :: { [string]: string },
		-- A panel's scrolling grid: its cards mount only while their row is in view.
		Grids = { LockerPanel = "ItemGrid", IndexPanel = "IndexGrid" } :: { [string]: string },
		-- Keys whose well is too small for a viewport to beat the image: at 24 px the Locker tabs read better flat.
		FlatPrefixes = { "Slot_" },
		FlatHostParents = { Kit = true } :: { [string]: boolean }, -- the class kit chips stay on their image
		HeadItemSize = 1.5, -- studs: a Skin, Hair or Eyes row on a lone head
		CubeStuds = 2, -- a block's textured cube, in a viewport
		-- The MaterialVariants' ColorMaps, for that cube's Texture faces, because a game script cannot read
		-- ColorMap. Read from MaterialService in Edit on 2026-11-03.
		BlockColorMaps = {
			Bed = "rbxassetid://84008843496179",
			Bedrock = "rbxassetid://121081244802195",
			Brick = "rbxassetid://93466397451216",
			Chest = if POLISH_ENABLED and VOXEL3D_ENABLED
				then "rbxassetid://76709970532500"
				else "rbxassetid://103259331205815",
			Clay = "rbxassetid://122062827843463",
			Cobble = "rbxassetid://124569464345539",
			Dirt = "rbxassetid://100587903239827",
			EndStone = "rbxassetid://77969619988325",
			Grass = "rbxassetid://134850789964948",
			Gravel = "rbxassetid://109651668428913",
			Leaves = "rbxassetid://100043728392709",
			Log = "rbxassetid://89058878564160",
			Obsidian = "rbxassetid://115655965064477",
			Planks = "rbxassetid://123713418754879",
			Quartz = "rbxassetid://136237602984833",
			Sand = "rbxassetid://114366499322314",
			Snow = "rbxassetid://74070148519732",
			Stone = "rbxassetid://127334934414352",
			TNT = "rbxassetid://83187459723527",
			Wood = "rbxassetid://83023365770496",
			Wool = "rbxassetid://84008843496179",
		} :: { [string]: string },
		-- The Frame cosmetic around a board row, a kill-feed line and its Locker card.
		FrameStroke = { Name = "FrameStroke", Thickness = 3 },
		-- A held filed item's size against its filed size; a row by item id, Tool, then Kind.
		HeldScale = {
			Default = 0.75,
			Food = 0.42,
			Gun = 0.8,
		} :: { [string]: number },
		-- A saved key whose model goes by another name. The key stays, because it names the flat image a
		-- missing model falls back to and UIKit's load check on that image.
		ModelKeys = {
			Crate_Wood = "Chest_Wood",
			Crate_Gem = "Chest_Gem",
			Cos_Head_Beanie = "Head_Beanie",
			Cos_Head_Crown = "Head_Crown",
			Cos_Head_FlameHalo = "Head_FlameHalo",
			Cos_Head_KnightHelm = "Head_KnightHelm",
			Cos_Head_PumpkinHat = "Head_PumpkinHat",
			Cos_Cape_Autumn = "CapeMesh_Autumn",
			Cos_Cape_Emerald = "CapeMesh_Emerald",
			Cos_Cape_Knight = "CapeMesh_Knight",
			Cos_Cape_Phoenix = "CapeMesh_Phoenix",
			Cos_Cape_Red = "CapeMesh_Red",
			Cos_Cape_Starfall = "CapeMesh_Starfall",
			Cos_Cape_Starter = "CapeMesh_Starter",
		} :: { [string]: string },
		DefaultMotion = "Bob",
		Motions = {
			Spin = { DegreesPerSecond = 70 },
			Bob = { Seconds = 1.8, Rise = 0.05, Degrees = 12 }, -- Rise is a share of the model's size
			Swing = { Seconds = 1.4, Degrees = 16 },
			Bounce = { Seconds = 0.8, Rise = 0.08 },
			Flap = { Seconds = 0.6, Degrees = 10 },
			Wobble = { Seconds = 1.3, Degrees = 7 },
		} :: { [string]: { [string]: number } },
		-- One-shots (Icon3D.Play). Share is of the model's size.
		Shots = {
			Settle = { Seconds = 0.35, Degrees = 18, Waves = 1.5 },
			Bump = { Seconds = 0.25, Share = 0.2 },
			PopSpin = { Seconds = 0.7, Turns = 1 },
		} :: { [string]: { [string]: number } },
		KeyMotion = {
			Upgrade_StartBlocks = "Bob",
			Upgrade_StartIron = "Bounce",
			Upgrade_SharpStart = "Swing",
			Upgrade_ToughSkin = "Wobble",
			Upgrade_ApplePouch = "Spin",
			Upgrade_GoldRush = "Bounce",
			Chest_Wood = "Wobble",
			Chest_Gem = "Wobble",
		} :: { [string]: string },
	},

	-- The chest cutscene (Controllers.ChestCutscene). Nothing differs by rarity before LidOpen (harness
	-- C50). Reveal.Times.End follows Times.End here, and the 2D fallback keeps Reveal.Times.End2D.
	Cutscene = {
		Enabled = CUTSCENE_ENABLED,
		StagePosition = Vector3.new(0, 5000, 0),
		Times = { -- a tap skips from Reveal.Times.SkipFrom, the one row both storyboards use
			Wipe = 0,
			Drop = 0.3,
			Rattle = 1,
			LidOpen = 2.2,
			Stage = 2.3,
			ItemRise = 2.6,
			ItemLand = 3.4,
			RarityPop = 3.8,
			End = CUTSCENE_END,
		},
		-- One row per shot, in order; Shot is a Vault Cam_* part, At a row of Times. No Motion is a cut.
		CamMoves = {
			{ Shot = "Cam_Wide", At = "Wipe" },
			{
				Shot = "Cam_Medium",
				At = "Rattle",
				Motion = motion(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			},
			{
				Shot = "Cam_Close",
				At = "LidOpen",
				Motion = motion(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			},
			{
				Shot = "Cam_Crane",
				At = "ItemRise",
				Motion = motion(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			},
			{
				Shot = "Cam_End",
				At = "RarityPop",
				Motion = motion(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			},
		} :: { { Shot: string, At: string, Motion: any } },
		Effects = {
			WarmDrop = 60, -- both chests wait this far below the stage, so their meshes never pop in
			AuthoredAspect = 16 / 9, -- what the Cam_* parts are framed for
			Fov = 70, -- for a Cam_* part with no FieldOfView attribute
			MaxFov = 100, -- how far a portrait screen widens the lens
			MaxDolly = 1.7, -- how far a narrow screen pulls a shot back, as a share of its distance
			WallMargin = 4.5, -- studs inside the Vault's bounding box, past its 3-stud shell
			FocusHeight = 3, -- above Anchor_Chest: what a shot pulls back from, and what stays sharp
			LowEndParticleShare = 0.5,
			CheerBig = { Epic = true, Legendary = true, Mythic = true } :: { [string]: boolean },
			Wipe = {
				CutAt = 0.12, -- the screen is covered by then: Stagger + TileSeconds
				UncoverAt = 0.14,
				Stagger = 0.08,
				TileSeconds = 0.04,
				Rows = 5,
				MaxCols = 14,
				Overlap = 1.04, -- a share of a cell, so no line shows between tiles
				Color = hex("#6E5A3C"),
				StudTile = UDim2.fromScale(0.5, 0.5), -- two studs across a tile
				StudTransparency = 0.2,
				DisplayOrder = 30, -- over Moments
			},
			-- The saved Vault's lights blow out under the hub's Lighting; these replace their values.
			Torch = {
				Count = 6,
				FirstAt = 0.1, -- counts from the cut
				GapSeconds = 0.12,
				Brightness = 0.4,
				Range = 10, -- a glow on the wall beside it, so its light reaching the room late changes little
			},
			KeyBrightness = 0.8,
			-- The rarity reaches the room as a tint from Stage: a world light takes 10 s or more to show after a
			-- cut. A share of Reveal.Rarities[rarity].Glow.
			RoomTint = {
				Share = {
					Common = 0,
					Uncommon = 0.3,
					Rare = 0.3,
					Epic = 0.3,
					Legendary = 0.3,
					Mythic = 0.22,
				} :: { [string]: number },
				Motion = motion(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			},
			Drop = {
				Height = 15,
				Motion = motion(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			},
			Dust = { Template = "StatueDust", Count = 24 },
			FloorKick = { Height = 0.6, Seconds = 0.3, StaggerPerStud = 0.012 },
			CameraKick = { Seconds = 0.35, Studs = 0.4, Degrees = 1.2, Waves = 2 },
			Rattle = {
				Ticks = { 0.05, 0.42, 0.8 },
				Seconds = 0.3,
				Degrees = { 3, 5, 8 },
				Swings = 2,
			},
			LockGlow = {
				Color = hex("#FFD27A"), -- neutral gold, the same for every rarity
				Brightness = 1.5,
				Range = 7,
				Motion = motion(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			},
			Burst = {
				LockDelay = 0,
				LidDelay = 0.03,
				LidDegrees = 112,
				LidMotion = motion(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				-- Off to the side: straight at the camera it covers the open chest in the Close shot.
				Lock = {
					Seconds = 0.42,
					Up = 7,
					Gravity = 34,
					Side = -7,
					Forward = 1.5,
					Degrees = 420,
				},
			},
			Beam = {
				Length = 24,
				MinLength = 0.1,
				Width0 = 1.4,
				Width1 = 7,
				TransparencyFrom = 0.3,
				TransparencyTo = 1,
				LightEmission = 1,
				Motion = motion(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			},
			Sparkle = { Template = "RaritySparkle" }, -- Reveal.Rarities' Sparkles row is the count
			Shockwave = {
				Rarities = { Legendary = true, Mythic = true } :: { [string]: boolean },
				Count = 32,
				BlockSize = Vector3.new(1.4, 0.35, 1.4),
				ToRadius = 24,
				Transparency = 0.1,
				Motion = motion(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			},
			Cubes = {
				Rarities = { Legendary = true, Mythic = true } :: { [string]: boolean },
				Count = 24,
				Size = 0.8,
				Seconds = 1.3,
				MinSpeed = 8,
				MaxSpeed = 20,
				MinUp = 14,
				MaxUp = 28,
				Gravity = 40,
				SpinRadians = 6,
				FadeFrom = 0.7,
			},
			Item = {
				Size = 3.2, -- studs across its longest side
				HeadSize = 2.6, -- a Skin, Hair or Eyes row's head: a solid block reads bigger
				Rise = motion(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				Settle = motion(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				HandsHeight = 7.6, -- above the character's feet: a 3.2-stud item's centre, clear of the head
				HandsForward = 0.4,
				SpinTurns = 1, -- on the way up, ending front on at ItemLand
				SwayDegrees = 22, -- after it lands, either side of front on: a flat item never shows its edge
				SwaySeconds = 3.2,
				-- A filed mesh shows its back at 0, and an item icon's back is mirrored. A cape's outside is its back,
				-- and a Skin, Hair or Eyes row is a head whose face is on the camera's side already. Kit<Slot>: a row
				-- whose item is its Assets.Wearables kit template, which is built in the rig's own frame (front -Z), so
				-- at 0 its worn front faces the camera. KitCape (R2-S10-FEEL art #1): the outside faces the camera at
				-- 180, with its hanger behind it. KitHead and KitOutfit (FEEL fix round 1, F3 #4): a won hat on its
				-- head form, and an outfit on its class mannequin, face the camera at 0. A voxel row, or a kit slot
				-- with no row here, keeps its slot's row.
				FaceDegrees = {
					Default = 180,
					Cape = 0,
					KitCape = 180,
					KitHead = 0,
					KitOutfit = 0,
					Skin = 0,
					Hair = 0,
					Eyes = 0,
				} :: { [string]: number },
				BoardStuds = 4, -- a row with no model: its icon on a card this size
			},
			-- R2-S10-FEEL: a won hat, cape or outfit whose kit template resolves settles onto its stand, which rises
			-- out of the chest on Item.Settle from RarityPop and turns once with the item from End (Turn). Head and
			-- Cape: an Assets.<Folder> Model by slot; Outfit: the class's mannequin on MannequinBase, its gear on
			-- when MannequinGear. Each Model's PrimaryPart is AnchorName; the stand in the stage is named Name.
			Stands = {
				Folder = "RevealStands",
				Models = { Head = "HeadStand", Cape = "CapeHanger" } :: { [string]: string },
				MannequinBase = "MannequinBase",
				AnchorName = "Anchor",
				Name = "CutsceneStand",
				MannequinGear = true,
				Turn = motion(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			},
			-- Slice 12 (roblox-architect-slice12-loot.md, decision 8): a won effect row plays for real on the stage from
			-- RarityPop, through CosmeticFx's room-preview API, while Shared.KitAssets is on. Slots: the slots that take
			-- it (a Head, Cape or Outfit row keeps its stand). ReplaySeconds: a KillFx or WinFx plays again this often
			-- while the end frame holds (once only with reduced motion). Trail: a won trail rides an invisible wisp, a
			-- Model named WispName holding a marker part named HumanoidRootPart, that laps the card at Radius studs once
			-- every LapSeconds. Read by Controllers.ChestCutscene.
			FxReveal = {
				Slots = { DropTrail = true, KillFx = true, Aura = true, WinFx = true } :: { [string]: boolean },
				ReplaySeconds = { KillFx = 2.5, WinFx = 3.5 } :: { [string]: number },
				Trail = { Radius = 1.4, LapSeconds = 1.6, WispName = "CutsceneTrailWisp" },
			},
			RigTurn = motion(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			Grade = {
				Brightness = 0,
				Contrast = 0.05,
				Saturation = 0.05,
				TintColor = hex("#FFFFFF"),
			},
			Dof = { FarIntensity = 0.35, NearIntensity = 0, InFocusRadius = 16 },
			-- At the mouth from LidOpen, the same for every rarity, so an open chest is never dull.
			MouthLight = {
				Color = hex("#FFF2D6"),
				Brightness = 0.6,
				Range = 10,
				Motion = motion(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			},
			-- What closing a reveal fades out, and a new Roll cuts at once, so nothing rings on after NICE.
			SoundFade = {
				Seconds = 0.25,
				Keys = {
					"ChestDrop",
					"ChestRattle",
					"LockPop",
					"LidBurst",
					"ItemRise",
					"RevealCommon",
					"RevealUncommon",
					"RevealRare",
					"RevealEpic",
					"RevealLegendary",
					"RevealMythic",
				},
			},
		},
	},

	-- What SetButtonState paints. Short looks like Disabled but stays tappable, so the server can
	-- still answer "not enough to buy that yet".
	ButtonStates = {
		Normal = { Gradient = "ButtonLime", Text = "TextWhite", Active = true },
		Disabled = { Gradient = "ButtonDisabled", Text = "TextWhite", Active = false },
		Short = { Gradient = "ButtonDisabled", Text = "TextWhite", Active = true },
		Owned = { Gradient = "ButtonOwned", Text = "TextWhite", Active = true },
		AffordableGold = { Gradient = "ButtonGold", Text = "TextWhite", Active = true },
		AffordableGems = { Gradient = "ButtonGems", Text = "TextWhite", Active = true },
	} :: { [string]: { Gradient: string, Text: string, Active: boolean } },
	-- The state for a price the player can afford, by currency id.
	AffordableStates = {
		HubGold = "Normal",
		Gems = "AffordableGems",
		Robux = "Normal",
	} :: { [string]: string },

	-- Builder layout. Heights, insets and lips are shares of the surface; default Sizes are for a
	-- caller that passes none.
	Kit = {
		TouchMin = 44,
		PhoneMaxHeight = 500, -- viewport height at or under this takes a surface's PhoneTileSize
		-- px: a viewport side at or under this is no screen yet (before the first frame) or not drawn (a minimised window;
		-- Studio reads 1x1 while its display sleeps). UIKit.IsPhone() then keeps the answer the layout has.
		ViewportUnsetMax = 100,
		LipEdge = 0.001, -- gradient distance between two bands, so the line reads hard
		Header = {
			GradientKey = "HeaderBlue",
			Surface = "Header",
			Size = UDim2.new(1, 0, 0, 56),
			LipLight = 0.054, -- 3 px of 56
			LipDark = 0.089, -- 5 px of 56
			IconHeight = 0.786,
			IconInset = 0.012,
			TitleHeight = 0.72,
			TitleInset = 0.025,
			TitleInsetWithIcon = 0.08,
			TitleWidth = 0.6,
		},
		Banner = {
			GradientKey = "HeaderLime",
			Surface = "CardHalftone",
			Size = UDim2.fromOffset(280, 92),
			LipLight = 0.04,
			LipDark = 0.16,
			IconHeight = 0.62,
			IconInset = 0.04,
			TitleHeight = 0.6,
			TitleInset = 0.05,
			TitleWidthWithIcon = 0.62,
		},
		Card = {
			GradientKey = "CardGems",
			Surface = "CardStudded",
			Size = UDim2.fromOffset(240, 200),
			Ghost = {
				Position = UDim2.fromScale(0.7, -0.15),
				Rotation = -8,
				Size = UDim2.fromScale(0.55, 1.3),
				Transparency = 0.72,
			},
		},
		Price = {
			DefaultIconKey = "Robux",
			DefaultState = "Normal",
			Surface = "PriceButton",
			Size = UDim2.fromOffset(150, 48),
			LipLight = 0.068, -- 3 px of 44
			IconHeight = 0.62,
			IconGapPx = 28, -- the icon sits this far left of the text's centre
			TextMax = 22,
			LabelHeight = 0.66,
			LabelInset = 0.04,
			LabelInsetWithIcon = 0.3,
		},
		Close = {
			GradientKey = "CloseRed",
			Glyph = "X",
			Position = UDim2.new(1, -5, 0, 3),
			Size = UDim2.fromOffset(46, 44),
			LipLight = 0.068,
			LabelHeight = 0.66,
		},
	},

	-- The two touch buttons (Controllers.TouchActions), in MatchHud's TouchActions frame on phones and tablets. These
	-- are a tablet's places: one line at the right edge, Action left of Use as on a phone, under the InfoPanel and just
	-- above the two slots the engine gives Sprint and Crouch in its ContextButtonFrame (right 30%, lower half; slots
	-- 60 and 70 px below its top), so a thumb on the jump button reaches them. A phone takes Theme.Phone.MatchHud's
	-- TouchActions rows. Sizes are points.
	Touch = {
		Action = {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -104, 0.5, 50),
			Size = UDim2.fromOffset(72, 72),
		},
		Use = {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -28, 0.5, 46), -- right of Action, centred on the same line
			Size = UDim2.fromOffset(64, 64),
		},
		Color = hex("#0F2A3A"),
		PressedColor = hex("#1E86B8"),
		BackgroundTransparency = 0.2,
		StrokeColor = hex("#000308"),
		StrokeThickness = 3,
		Corner = UDim.new(0.5, 0),
		IconPosition = UDim2.fromScale(0.5, 0.4), -- ends at 0.66, where the label starts
		IconSize = UDim2.fromScale(0.52, 0.52),
		LabelPosition = UDim2.fromScale(0.5, 0.96), -- the label's bottom middle
		LabelSize = UDim2.fromScale(0.86, 0.3), -- 19.2 px on the smaller, 64 px button
		LabelTier = "Small",
		DimTransparency = 0.6, -- the Use button's icon and label while nothing in hand can be used
		PressedScale = 0.92,
	},

	-- The bridge assist's ghost (Controllers.Interact): a client-only outline of the cell a held place button fills.
	Bridge = {
		Ghost = {
			Color3 = hex("#FFFFFF"),
			LineThickness = 0.05,
			Transparency = 0.15,
			SurfaceColor3 = hex("#FFFFFF"),
			SurfaceTransparency = 0.82,
		},
	},

	-- The Class Kits' Shop and Classes surfaces (reports/v1/roblox-architect-class-kits.md section 8; ui/32 builds them,
	-- MetaUI renders them). KitGrid's cells: MetaUI takes Phone while UIKit.IsPhone() and Desk otherwise (ui/32 saves
	-- Desk); Ratio is a cell's width over its height (the grid's UIAspectRatioConstraint). A card's phone places are
	-- Theme.Phone.ShopPanel's rows.
	ClassKits = {
		Grid = {
			Desk = { CellSize = UDim2.new(0.5, -4, 0, 500), Ratio = 2.7 },
			Phone = { CellSize = UDim2.new(1, 0, 0, 500), Ratio = 6 },
			Padding = UDim2.fromOffset(8, 8),
		},
		-- A ClassCard while its ClassKitButton shows: the button takes the start-item chips' place in the BuyButton's row
		-- (ui/32 saves it there) and the chips move up under the portrait, so the Perk keeps its full width.
		StartItemsWithKit = {
			Position = UDim2.fromScale(0.03, 0.44),
			Size = UDim2.fromScale(0.32, 0.18),
		},
	},

	-- The phone layout (reports/v1/experience-designer-phone-look.md), one table of rows per ScreenGui. While
	-- UIKit.IsPhone(), UIKit.ApplyPhoneRows sets a gui's rows and keeps what they replace; RestorePhoneRows puts it back,
	-- so desktop and tablets keep the saved values. A row is a dotted path under the gui and the values a phone takes; a
	-- path step ending in * takes every child whose Name starts with the rest. Keys: Position, Size, AnchorPoint,
	-- SizeConstraint, Visible, MinSize (a UISizeConstraint's), FillDirection (a UIListLayout's) and ChildStep
	-- { Prefix, Step }: child <Prefix>N goes to fromScale((N - 1) * Step, 0). No row sets a GoalChip's or a badge's
	-- Visible: MetaUI's renderHud owns those.
	Phone = {
		HubHud = {
			MenuButton = { Visible = true }, -- the tray's handle; desktop never shows it
			-- The tray MetaUI opens from MenuButton: hidden at rest, here when open, next to the Menu tile.
			LeftGrid = { Visible = false, Position = UDim2.fromOffset(88, 56) },
			AudioToggles = {
				Visible = false,
				AnchorPoint = Vector2.zero,
				Position = UDim2.fromOffset(244, 56), -- 88 + LeftGrid's 148 px MaxSize width + an 8 px gap
				Size = UDim2.fromOffset(112, 94), -- the two 44 px toggles and their 6 px gap, one above the other
			},
			["AudioToggles.UIListLayout"] = { FillDirection = Enum.FillDirection.Vertical },
			GoalChip = { Position = UDim2.new(0.5, 0, 1, -70) }, -- 6 px above PLAY, out of the centre
			ClassStrip = { Visible = false }, -- the Classes panel and the match hotbar show the same
		} :: { [string]: { [string]: any } },
		MatchHud = {
			XpBar = { Position = UDim2.new(0.5, 0, 1, -60) },
			-- Hearts and armour share one row over the XP bar: hearts the left half, armour the right.
			Hearts = {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0.5, -206, 1, -80),
				Size = UDim2.fromOffset(206, 20),
				SizeConstraint = Enum.SizeConstraint.RelativeXY,
				ChildStep = { Prefix = "Heart", Step = 0.1 }, -- 20 px icons at a 20.6 px step
			},
			["Hearts.UISizeConstraint"] = { MinSize = Vector2.zero },
			ArmorRow = {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0.5, 0, 1, -80),
				Size = UDim2.fromOffset(206, 20),
				SizeConstraint = Enum.SizeConstraint.RelativeXY,
				ChildStep = { Prefix = "Armor", Step = 0.1 },
			},
			["ArmorRow.UISizeConstraint"] = { MinSize = Vector2.zero },
			-- Top left on a phone, so the right edge belongs to the thumb (touch buttons, Sprint, Crouch, jump): 8..204 x
			-- 4..148, outside the centre window from 772 wide. Its Lobby button moves to its right on the top line (210..282).
			InfoPanel = { AnchorPoint = Vector2.zero, Position = UDim2.fromOffset(8, 4) },
			["InfoPanel.LobbyButton"] = {
				AnchorPoint = Vector2.zero,
				Position = UDim2.new(1, 6, 0, 0),
			},
			-- "Yellow (you)" is 74 px and "No bed · 3" 58 px: 79 px each in the phone panel.
			["InfoPanel.Teams.TeamRow*.TeamName"] = { Size = UDim2.fromScale(0.44, 1) },
			["InfoPanel.Teams.TeamRow*.BedState"] = {
				Position = UDim2.fromScale(0.56, 0),
				Size = UDim2.fromScale(0.44, 1),
			},
			-- Top right, above the touch buttons (Use starts at H - 236); MetaConfig MatchHud.KillFeedLinesPhone lines.
			KillFeed = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 4) },
			-- The touch buttons (TouchActions) round the jump button, Bed Wars style. Action (72) sits up-left of jump where
			-- the right thumb rests (W-176..W-104 x H-176..H-104); Use (64) sits at the right edge over Crouch (W-92..W-28 x
			-- H-236..H-172), so bridging is tap Crouch, then press and hold Use. With Config.Stance.Phone every gap is 12 px or
			-- more and nothing reaches the centre window or the hotbar, at every phone size measured down to 780 x 302.
			["TouchActions.Action"] = {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -104, 1, -104),
				Size = UDim2.fromOffset(72, 72),
			},
			["TouchActions.Use"] = {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -28, 1, -172),
				Size = UDim2.fromOffset(64, 64),
			},
		} :: { [string]: { [string]: any } },
		-- Training's HUD on a phone (Controllers.TrainingPanel applies these while UIKit.IsPhone()): MatchHud's InfoPanel
		-- holds the top left, so the Training button sits right of its Lobby button on the top line and the meter under the
		-- panel (a Card, not Active, so the thumbstick still starts through it). These are the places at 332 px tall
		-- (290..440 x 4..52 and 8..158 x 152..236) and the floor: the panel grows with the height (196x144 to 260x190), so
		-- TrainingPanel keeps Config.Training.Panel's PhoneButtonGap and PhoneMeterGap clear of it, live.
		TrainingHud = {
			OpenButton = { Position = UDim2.fromOffset(290, 4) },
			DpsMeter = { Position = UDim2.fromOffset(8, 152), Size = UDim2.fromOffset(150, 84) },
		} :: { [string]: { [string]: any } },
		-- The Shop's Class Kit cards on a phone (MetaUI applies these to HubPanels.ShopPanel while UIKit.IsPhone(), with
		-- Theme.ClassKits.Grid.Phone's one-column cells): the text keeps the middle, and Try on and the Gems button share
		-- the right, about 105 px each at 772.
		ShopPanel = {
			["Body.Scroll.KitGrid.KitCard_*.Title"] = {
				Position = UDim2.fromScale(0.18, 0.08),
				Size = UDim2.fromScale(0.44, 0.3),
			},
			["Body.Scroll.KitGrid.KitCard_*.Contents"] = {
				Position = UDim2.fromScale(0.18, 0.4),
				Size = UDim2.fromScale(0.44, 0.24),
			},
			["Body.Scroll.KitGrid.KitCard_*.ClassLine"] = {
				Position = UDim2.fromScale(0.18, 0.66),
				Size = UDim2.fromScale(0.44, 0.24),
			},
			["Body.Scroll.KitGrid.KitCard_*.TryButton"] = {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0.64, 0.5),
				Size = UDim2.fromScale(0.16, 0.5),
			},
			["Body.Scroll.KitGrid.KitCard_*.GemButton"] = {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(0.98, 0.5),
				Size = UDim2.fromScale(0.16, 0.5),
			},
		} :: { [string]: { [string]: any } },
		-- PH-2b: the Chests odds on a phone (MetaUI applies these to HubPanels.CratesPanel while UIKit.IsPhone()): a
		-- wider rarity column, so "Uncommon" (67 px at 14) fits from 667 wide; the chance column right-aligned beside it.
		CratesPanel = {
			["Body.CrateCard_*.OddsTable.Row_*.Rarity"] = { Size = UDim2.fromScale(0.39, 1) },
			["Body.CrateCard_*.OddsTable.Row_*.Chance"] = {
				Position = UDim2.fromScale(0.42, 0),
				Size = UDim2.fromScale(0.56, 1),
			},
		} :: { [string]: { [string]: any } },
	},
}

local function deepFreeze(value: any)
	if type(value) == "table" and not table.isfrozen(value) then
		table.freeze(value)
		for _, child in value do
			deepFreeze(child)
		end
	end
end
deepFreeze(Theme)

return Theme
