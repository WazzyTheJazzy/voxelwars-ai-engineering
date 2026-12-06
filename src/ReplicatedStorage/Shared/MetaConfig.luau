--!strict
--[[
	MetaConfig
	==========
	Every hub and meta-progression row, reached as Config.Meta. New content is a
	row here (a class, an upgrade, a cosmetic, a crate, a store offer, an Index
	page), never a new system.

	PRICING (Aiden, 2026-10-29): the Gem packs and the Gem prices (Tank 500,
	Gem Chest 100, store offers 150-300) are set. Rows still flagged
	Placeholder = true hold Gold prices, odds, refunds or rewards he has not
	confirmed (a row's flag covers all of its numbers). A zero ProductId is
	never written.
	Class Kits (Aiden, 2026-11-11): 220 Gems each, Gems only; the Champion Bundle is
	R$199 (developer product 3730470072). Both are on sale since build step K3b (Release 2, with
	Theme.KitArt and Theme.Wardrobe on for live servers).
	Slice 12 Loot (Aiden, 2026-11-16, asks 66-71 "Yes"): the pools of the 37 new rows (Wood Chest 43 items,
	Gem Chest 53), the Workshop prices (Workshop, confirmed in the R2 pricing pass) and the
	Kill Effect, Aura and Win Effect Index pages (under Index's flag) are the spec's P table; chest prices,
	odds, pity and refunds are unchanged. All of it is in the SLICE12_LOOT block, on for live servers since K3b.
	R2 pricing pass (Aiden 2026-11-18): Starter Pack 120 Gems from Release 2; Kits 220, Gem packs, Champion
	Bundle, chests, odds and Workshop unchanged.
]]

local IS_STUDIO = game:GetService("RunService"):IsStudio()
local Theme = require(script.Parent:WaitForChild("Theme"))

local function hex(h: string): Color3
	return Color3.fromHex(h)
end

export type Unlock = { Kind: string, Amount: number }
export type ClassRow = {
	Id: string,
	Name: string,
	Desc: string,
	Unlock: Unlock,
	StartItems: { [string]: { { Item: string, Count: number } } },
	Stats: { MaxHealth: number?, WalkSpeed: number? },
	Armor: string?,
	Kit: { string },
	-- Skin: the mannequin's look row; Torso shows as its TeamBand (the class colour).
	Look: { Skin: string?, Torso: Color3, Arms: Color3, Legs: Color3, Prop: Color3 },
}
-- Slice 7, class gear (architecture-gear.md section 5): one worn piece, its seat in its part's frame.
export type GearPiece = { Key: string, Slot: string, Offset: Vector3, HidesHair: boolean? }
export type ClassGearConfig = {
	KitFolder: string,
	AssetsFolder: string,
	Prefix: string,
	PieceAttribute: string,
	StandInAttribute: string,
	OffsetAttribute: string,
	HidesHairAttribute: string,
	AddedAttribute: string,
	MsAttribute: string,
	WeldName: string,
	MaxPerRig: number,
	InMatchMaxPerRig: number,
	DressBudgetMs: number,
	SheetIds: { string },
	CardClips: { [string]: string },
	Slots: { [string]: string },
	HatSkips: { [string]: boolean },
	Pieces: { [string]: { GearPiece } },
}
export type UpgradeRow = {
	Id: string,
	Name: string,
	Desc: string,
	MaxLevel: number,
	Costs: { number },
}
export type CosmeticRow = {
	Id: string,
	Slot: string,
	Name: string,
	Rarity: string,
	Crates: { string },
	InIndex: boolean?,
	Color: Color3?,
	Color2: Color3?,
	Text: string?,
	-- Look rows (Skin, Hair, Eyes): Free rows count as owned without a write.
	Free: boolean?,
	-- Sold only in a pack (Packs.<Key>.Owns): no chest, store offer or Index page, and the Locker hides it.
	ProductOnly: boolean?,
	Source: string?, -- the Products.Packs key that sells this product-only row
	ClassId: string?, -- a class outfit's class
	Fallback: { [string]: Color3 }?, -- Skin: Head/Torso/Arms/Legs; Hair, Eyes: Color
	Set: string?, -- Slice 11: the effect set a row belongs to (Autumn, Frost, Star, Storm, Ember, Void)
	Fx: string?, -- Slice 11: an effect row's template key in Assets.Fx.Cos (Shared.CosFx; Fx_<Id> by default)
}
export type LookRow = { Skin: string, Hair: string, Eyes: string }
export type CrateRow = {
	Id: string,
	Name: string,
	Currency: string,
	Price: number,
	Odds: { [string]: number },
	PityAt: number,
	PityMinRarity: string,
	Refund: { [string]: number },
	PaidRandom: boolean,
	Enabled: boolean,
	Placeholder: boolean,
	-- Slice 12 (Shared.LootRules): a seasonal chest opens only in its Season (Progression.SeasonAt) and counts its
	-- pity under PityKey (Crates.SeasonPityKey) instead of its Id; PolicyBlocked closes a chest that is not paid random
	-- where PolicyService restricts paid random items or has not answered; Model is the cutscene's chest (default Id).
	Season: number?,
	PityKey: string?,
	PolicyBlocked: boolean?,
	Model: string?,
}
-- Slice 12: the Workshop, a fixed-price sale of every chest item to a player whose chests are all closed by
-- PolicyService (Shared.LootRules.WorkshopOffer). Prices by currency, then rarity; Rows: per-item overrides.
export type WorkshopConfig = {
	Placeholder: boolean,
	CurrencyOrder: { string },
	Prices: { [string]: { [string]: number } },
	Rows: { [string]: { Currency: string, Price: number } },
}
export type PackRow = {
	Key: string,
	Name: string,
	Gems: number,
	Enabled: boolean,
	ProductId: number?,
	Placeholder: boolean,
	Desc: string?,
	PreviewRobux: number?,
	Owns: { string }?, -- cosmetic ids the receipt grants with the Gems
	OwnedFlag: string?, -- owning this cosmetic id means the one-per-account pack is used up
	-- Class Kits and the Champion Bundle (reports/v1/roblox-architect-class-kits.md, amendment A4)
	Kind: string?, -- Meta.ClassKits.Kind or .BundleKind; nil for the Gem packs and the Starter Pack
	ClassId: string?, -- a Kit's class
	OwnsClasses: { string }?, -- classes a Kit grants when the player does not own them
	NeedsClass: string?, -- a Kit answers "classfirst" until this class is owned
	GemPrice: number?, -- a Kit's Gem price (ClassKit_Buy)
	GemEnabled: boolean?, -- the Gem path is on sale (Products.IsGemOnSale)
	Reconcile: boolean?, -- owners get Owns ids added later at their next load (ClassKitService)
}
export type PassRow = {
	Key: string,
	Name: string,
	Desc: string,
	IconKey: string,
	Enabled: boolean,
	PassId: number?,
	PreviewRobux: number,
	GoldMult: number?, -- match Gold while the perk is on
	XpMult: number?, -- match XP while the perk is on
}
export type IndexPage = {
	Id: string,
	Name: string,
	Rewards: { [number]: { Gems: number?, Own: string? } },
	Season: number?, -- Slice 12: a Season<n> page lists that season's chest rows only, from the season's start
}

-- Head keeps the hats; Skin, Hair and Eyes are the look slots (Free rows, edited on the Head tab).
local SLOTS = {
	"Head",
	"NameColor",
	"Title",
	"Frame",
	"KillMessage",
	"DropTrail",
	"Cape",
	"Skin",
	"Hair",
	"Eyes",
}
-- Since K3b on for live servers (Theme.KitArt): Outfit (Slice 10 decision 1), KillFx, Aura and WinFx (Slice 11
-- decisions 3 and 15). Equipped.<slot> comes from normalize and, in saves, StatsService MIGRATIONS[3] (v4, ask 53).
if Theme.KitArt.Enabled then
	table.insert(SLOTS, "Outfit")
	table.insert(SLOTS, "KillFx")
	table.insert(SLOTS, "Aura")
	table.insert(SLOTS, "WinFx")
end
local RARITY_ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" }

-- On sale means Enabled with a real id. The server's prompts and the Shop's cards both ask this.
local function isOnSale(row: any): boolean
	local id = row.ProductId or row.PassId
	return row.Enabled == true and type(id) == "number" and id > 0
end

-- A Class Kit's Gem path is on sale: GemEnabled with a real Gem price. The server and the Shop both ask.
local function isGemOnSale(row: any): boolean
	return row.GemEnabled == true and type(row.GemPrice) == "number" and row.GemPrice > 0
end

local Meta = {
	-- Aiden kept today's Gold rewards and prices (2026-11-20, ask 18): no Studio "Test prices" note (MetaUI).
	PricingPlaceholder = false,

	Currencies = {
		Soft = { Id = "HubGold", DisplayName = "Gold", Suffix = "g" },
		Premium = { Id = "Gems", DisplayName = "Gems", CrateName = "Gem Chest" },
	},

	Hub = {
		SpawnPoint = Vector3.new(0, 201.5, 56),
		SpawnSpread = 4,
		SpawnLook = Vector3.new(0, 0, -1),
		MapWaitSeconds = 10,
		NpcFolderName = "HubActors",
		-- Client ambient FX (ReplicatedStorage.Assets.Fx templates).
		Fx = {
			LeafEmitters = 2,
			LeafRange = 90,
			LeafSwapSeconds = 4,
			CanopySuffix = "_CanopyLow",
			PortalFace = "PortalFace",
			StatueDustRange = 150,
		},
		-- The polish round's hub world (HubDress, HubLighting, HubWorldFx), filled below with the switch on.
		World = nil :: { [string]: any }?,
		LightPreset = "GoldenHour",
		LightPresets = {
			GoldenHour = {
				ClockTime = 16.2,
				Brightness = 1.6,
				Ambient = hex("#6E645C"),
				OutdoorAmbient = hex("#AA9E91"),
				ColorShift_Top = hex("#FFC98A"),
				EnvironmentDiffuseScale = 0.8,
				ShadowSoftness = 0.12,
				-- Offset and Haze fill the sky under the horizon with warm haze (no grey void).
				Atmosphere = {
					Density = 0.36,
					Offset = 0.5,
					Color = hex("#F2BE8C"),
					Decay = hex("#C07A48"),
					Haze = 2.2,
					Glare = 0.3,
				},
				-- LobbyService creates or updates Lighting.VW_* and Terrain.VW_Clouds from
				-- these rows; a missing row is skipped. Technology = Future is Aiden's switch.
				PostFx = {
					Lighting = {
						GlobalShadows = true,
						EnvironmentSpecularScale = 0.6,
						ExposureCompensation = 0,
						GeographicLatitude = 35,
					},
					Bloom = { Intensity = 0.4, Size = 24, Threshold = 1.4 },
					Grade = {
						Brightness = 0.02,
						Contrast = 0.1,
						Saturation = 0.12,
						TintColor = hex("#FFF0DC"),
					},
					SunRays = { Intensity = 0.05, Spread = 0.55 },
					Sky = {
						SunAngularSize = 14,
						MoonAngularSize = 9,
						StarCount = 1500,
						CelestialBodiesShown = true,
					},
					Clouds = { Cover = 0.42, Density = 0.32, Color = hex("#FFE3C4") },
				},
			},
			BrightNoon = {
				ClockTime = 13,
				Brightness = 3,
				Ambient = hex("#4A4A4A"),
				OutdoorAmbient = hex("#9A9A9A"),
				ColorShift_Top = hex("#FFFFFF"),
				EnvironmentDiffuseScale = 0.55,
				ShadowSoftness = 0.12,
				Atmosphere = {
					Density = 0.2,
					Offset = 0.25,
					Color = hex("#D8E6F2"),
					Decay = hex("#8AA0B8"),
					Haze = 0.8,
					Glare = 0,
				},
				PostFx = {
					Lighting = {
						GlobalShadows = true,
						EnvironmentSpecularScale = 0.6,
						ExposureCompensation = 0.15,
						GeographicLatitude = 35,
					},
					Bloom = { Intensity = 0.3, Size = 24, Threshold = 1.4 },
					Grade = {
						Brightness = 0.02,
						Contrast = 0.1,
						Saturation = 0.05,
						TintColor = hex("#FFFFFF"),
					},
					SunRays = { Intensity = 0.03, Spread = 0.55 },
					Sky = {
						SunAngularSize = 14,
						MoonAngularSize = 9,
						StarCount = 1500,
						CelestialBodiesShown = true,
					},
					Clouds = { Cover = 0.3, Density = 0.32, Color = hex("#FFFFFF") },
				},
			},
		},
		-- Names of the code-created lighting instances (LobbyService owns them).
		PostFxNames = {
			Bloom = "VW_Bloom",
			Grade = "VW_Grade",
			SunRays = "VW_SunRays",
			Sky = "VW_Sky",
			Clouds = "VW_Clouds",
		} :: { [string]: string },
		-- Engine-default post effects already in Lighting (not VW_*) are disabled at run
		-- time so they never stack with the preset; the saved place is not changed.
		DisableForeignPostFx = true,
		-- Keepers turn their head toward you while a station prompt is shown (client only).
		KeeperRoles = { Shop = true, Upgrades = true, Locker = true } :: { [string]: boolean },
		KeeperIdleClip = "Idle",
		-- With the voxel animation pack on, a keeper works at its stall: the clip by Role (Match is the match
		-- shopkeeper) and what it holds there. C0 is the pack report's grip: prop.CFrame = Arm.CFrame * C0.
		KeeperIdleByRole = if Theme.Voxel3D.Enabled
			then {
				Shop = "Keeper_CountCoins",
				Upgrades = "Keeper_Hammer",
				Locker = "Keeper_Polish",
				Match = "Keeper_CountCoins",
			}
			else {} :: { [string]: string },
		KeeperProps = {
			Keeper_CountCoins = {
				{
					Prop = "Prop_Coin",
					Arm = "Right Arm",
					C0 = CFrame.new(
						0,
						-1.5138,
						-0.3411,
						-1,
						0,
						0,
						0,
						-0.5736,
						-0.8192,
						0,
						-0.8192,
						0.5736
					),
				},
			},
			Keeper_Hammer = {
				{
					Prop = "Prop_Hammer",
					Arm = "Right Arm",
					-- The grip AnimationData 1a6839b341ed's Keeper_Hammer is keyed for (that clip is unchanged since
					-- 2ef813e2e35a): the handle runs in the swing plane.
					C0 = CFrame.new(
						-0.1302,
						-1.4959,
						-0.3468,
						0.9848,
						-0.1736,
						0,
						-0.1533,
						-0.8695,
						0.4695,
						-0.0815,
						-0.4623,
						-0.8829
					),
				},
			},
			Keeper_Polish = {
				{
					Prop = "Prop_Rag",
					Arm = "Right Arm",
					C0 = CFrame.new(0, -0.9375, 0, -1, 0, 0, 0, 1, 0, 0, 0, -1),
				},
				{
					Prop = "Prop_Coin",
					Arm = "Left Arm",
					C0 = CFrame.new(
						0,
						-1.5138,
						-0.3411,
						-1,
						0,
						0,
						0,
						-0.5736,
						-0.8192,
						0,
						-0.8192,
						0.5736
					),
				},
			},
		} :: { [string]: { { Prop: string, Arm: string, C0: CFrame } } },
	},

	-- The blocky character's looks (architecture-fidelity rev 2 section A).
	Character = {
		DefaultLook = { Skin = "Skin_Default", Hair = "Hair_Default", Eyes = "Eyes_Default" } :: LookRow,
		BotLooks = {
			{ Skin = "Skin_Tan", Hair = "Hair_ShortBlack", Eyes = "Eyes_Brown" },
			{ Skin = "Skin_Fair", Hair = "Hair_Ginger", Eyes = "Eyes_Green" },
			{ Skin = "Skin_Brown", Hair = "Hair_BuzzDark", Eyes = "Eyes_Amber" },
			{ Skin = "Skin_Peach", Hair = "Hair_Blonde", Eyes = "Eyes_Grey" },
			{ Skin = "Skin_Deep", Hair = "Hair_CurlyBlack", Eyes = "Eyes_Hazel" },
			{ Skin = "Skin_Default", Hair = "Hair_Auburn", Eyes = "Eyes_Green" },
			{ Skin = "Skin_Tan", Hair = "Hair_LongBrown", Eyes = "Eyes_Default" },
			{ Skin = "Skin_Brown", Hair = "Hair_Default", Eyes = "Eyes_Grey" },
		} :: { LookRow },
		-- Keyed by the HubNpcSpot Role; used when the spot carries no Look* attributes.
		NpcLooks = {
			Shop = { Skin = "Skin_Tan", Hair = "Hair_CurlyBlack", Eyes = "Eyes_Hazel" },
			Upgrades = { Skin = "Skin_Brown", Hair = "Hair_BuzzDark", Eyes = "Eyes_Grey" },
			Locker = { Skin = "Skin_Fair", Hair = "Hair_Blonde", Eyes = "Eyes_Green" },
		} :: { [string]: LookRow },
		StatueTint = hex("#E8D7A8"),
		StatueIdleClip = "Pose_Victory",
		MannequinIdleClip = "Pose_Mannequin",
		SkinDistance = 120, -- client builds skin Textures only for rigs this close
		SkinHysteresis = 10,
		SkinScanSeconds = 0.25,
		-- ReplicatedStorage.Assets.Character.<folder>.<RowId>: Decal carriers (experience-designer).
		AssetsFolder = "Character",
		CarrierFolders = { Skin = "Skins", Hair = "Hair", Eyes = "Eyes", Band = "Band" } :: {
			[string]: string,
		},
		TextureName = "VW_Skin",
		ZIndex = { Skin = 1, Hair = 2, Eyes = 3, Band = 4 } :: { [string]: number },
		-- Art px CharacterSkin keeps off each atlas cell edge: no filter bleed (R2-S10-SKINEDGE).
		SkinCropInsetPixels = 0.5,
		BandCarrier = "TeamBand", -- the one row in Assets.Character.Band
		-- The worn hat, a child of the rig: CosmeticService names it, CharacterSkin and MetaUI read it.
		HatName = "Cosmetic_Head",
		-- Head faces that lose the hair overlay under a hat: a brim leaves a floating wedge there.
		HairHiddenUnderHat = { Left = true, Right = true } :: { [string]: boolean },
	},

	Profile = {
		AutosaveSeconds = 60,
		LockStaleSeconds = 150,
		LockRetrySeconds = 3,
		LockWaitSeconds = 15,
		LoadRetrySeconds = 30,
		ReceiptLedgerMax = 200,
		SyncCoalesceSeconds = 0.25,
		DefaultClass = "Brawler",
	},

	Remote = {
		IdMaxLength = 32,
		CrateIdMaxLength = 16,
		Gaps = {
			Default = 0.25,
			Crate_Open = 0.8,
			Store_PromptProduct = 2,
			Store_PromptPass = 2,
			ClassKit_Buy = 1, -- one Gem buy a second
			Profile_Ready = 2,
			Index_Claim = 0.5,
			Index_MarkSeen = 0.5,
			Move_Stance = 0.1, -- Stance resends the latest until the attribute agrees, so a refusal loses nothing
			Combat_BowDraw = 0.1, -- the client asks again until the attribute agrees
			Combat_Shoot = 0.1, -- a real release comes once a cooldown at most
			Training_Enter = 3, -- it builds an arena; a sprint from the hub spawn to the gate takes longer than this
			Training_Give = 0.15,
			Training_SetClass = 0.75, -- it respawns him
			Training_ResetDummies = 1,
			Training_SetAttacker = 0.5,
		} :: { [string]: number },
	},

	Rewards = {
		Placeholder = true,
		ParticipationGold = 25,
		ParticipationXp = 30,
		KillGold = 10,
		KillXp = 15,
		FinalKillBonusGold = 10,
		BotKillGold = 3,
		BotKillXp = 3,
		WinGold = 100,
		WinXp = 100,
		PracticeWinGold = 40,
		PracticeWinXp = 40,
		FirstWinBonusGold = 150,
		WinBonusBankCap = 3,
		WinBonusStartBanked = 1,
		BotGoldDailyCap = 600,
		MinMatchSeconds = 15,
		ModeMultiplier = {
			BedWars = 1.5,
			SkyWars = 1.25,
			Duels = 0.75,
			TNTRun = 1,
			Spleef = 1,
			MurderMystery = 1,
		} :: { [string]: number },
	},

	Progression = {
		Placeholder = true,
		XpBase = 200,
		XpStep = 100,
		MaxLevel = 100,
		LevelUpGold = 50,
		LevelUpGems = 5,
		MilestoneEvery = 5,
		MilestoneGems = 20,
	},

	Loadout = { MaxHealthCap = 125, WalkSpeedMin = 13, WalkSpeedMax = 18, BaseHealth = 100 },

	Upgrades = {
		Placeholder = true,
		Modes = { BedWars = true, SkyWars = true } :: { [string]: boolean },
		BlocksPerLevel = 8,
		IronPerLevel = 4,
		HealthPerLevel = 5,
		GoldRushPerLevel = 0.05,
		StartBlock = { BedWars = "Wool", SkyWars = "Wood" } :: { [string]: string },
		SharpStartItem = { BedWars = "StoneSword", SkyWars = "WoodSword" } :: { [string]: string },
		ApplePouchItem = "GoldenApple",
		Order = { "StartBlocks", "StartIron", "SharpStart", "ToughSkin", "ApplePouch", "GoldRush" },
		Rows = {
			StartBlocks = {
				Id = "StartBlocks",
				Name = "Block Pouch",
				Desc = "+8 blocks at the start of Bed Wars and Sky Wars",
				MaxLevel = 3,
				Costs = { 600, 1500, 3000 },
			},
			StartIron = {
				Id = "StartIron",
				Name = "Iron Purse",
				Desc = "+4 Iron at the start of Bed Wars",
				MaxLevel = 3,
				Costs = { 500, 1200, 2500 },
			},
			SharpStart = {
				Id = "SharpStart",
				Name = "Sharp Start",
				Desc = "Spawn with a better sword",
				MaxLevel = 1,
				Costs = { 3500 },
			},
			ToughSkin = {
				Id = "ToughSkin",
				Name = "Tough Skin",
				Desc = "+5 max health",
				MaxLevel = 2,
				Costs = { 1500, 4000 },
			},
			ApplePouch = {
				Id = "ApplePouch",
				Name = "Apple Pouch",
				Desc = "+1 Glow Apple at the start",
				MaxLevel = 1,
				Costs = { 2000 },
			},
			GoldRush = {
				Id = "GoldRush",
				Name = "Gold Rush",
				Desc = "+5% match Gold",
				MaxLevel = 5,
				Costs = { 800, 1600, 3200, 6400, 12800 },
			},
		} :: { [string]: UpgradeRow },
	},

	Classes = {
		Placeholder = true,
		Modes = { BedWars = true, SkyWars = true } :: { [string]: boolean },
		Order = { "Brawler", "Builder", "Miner", "Scout", "Knight", "Forager", "Medic", "Tank" },
		Rows = {
			Brawler = {
				Id = "Brawler",
				Name = "Brawler",
				Desc = "Starts with 2 Steak",
				Unlock = { Kind = "Free", Amount = 0 },
				StartItems = {
					BedWars = { { Item = "Steak", Count = 2 } },
					SkyWars = { { Item = "Steak", Count = 2 } },
				},
				Stats = {},
				Kit = { "WoodSword", "Steak", "Wool" },
				Look = {
					Skin = "Skin_Default",
					Torso = hex("#C9462C"),
					Arms = hex("#F2C9A0"),
					Legs = hex("#3A3A52"),
					Prop = hex("#963C28"),
				},
			},
			Builder = {
				Id = "Builder",
				Name = "Builder",
				Desc = "Starts with 16 blocks",
				Unlock = { Kind = "Gold", Amount = 1000 },
				StartItems = {
					BedWars = { { Item = "Wool", Count = 16 } },
					SkyWars = { { Item = "Wood", Count = 16 } },
				},
				Stats = {},
				Kit = { "Wool", "Wood", "WoodSword" },
				Look = {
					Skin = "Skin_Default",
					Torso = hex("#E8B13A"),
					Arms = hex("#F2C9A0"),
					Legs = hex("#6E4527"),
					Prop = hex("#B08852"),
				},
			},
			Miner = {
				Id = "Miner",
				Name = "Miner",
				Desc = "Starts with a pickaxe",
				Unlock = { Kind = "Gold", Amount = 2000 },
				StartItems = {
					BedWars = { { Item = "WoodPickaxe", Count = 1 } },
					SkyWars = { { Item = "WoodPickaxe", Count = 1 } },
				},
				Stats = {},
				Kit = { "WoodPickaxe", "WoodSword", "Wool" },
				Look = {
					Skin = "Skin_Default",
					Torso = hex("#7D7D86"),
					Arms = hex("#F2C9A0"),
					Legs = hex("#3A3029"),
					Prop = hex("#888888"),
				},
			},
			Scout = {
				Id = "Scout",
				Name = "Scout",
				Desc = "Faster, but 10 less health",
				Unlock = { Kind = "Gold", Amount = 3000 },
				StartItems = {},
				Stats = { WalkSpeed = 2, MaxHealth = -10 },
				Kit = { "WoodSword", "Steak", "Wool" },
				Look = {
					Skin = "Skin_Default",
					Torso = hex("#5AB0F0"),
					Arms = hex("#F2C9A0"),
					Legs = hex("#2F4F7F"),
					Prop = hex("#5AB0F0"),
				},
			},
			Knight = {
				Id = "Knight",
				Name = "Knight",
				Desc = "Always wears chain armour, a little slower",
				Unlock = { Kind = "Gold", Amount = 4500 },
				StartItems = {},
				Stats = { WalkSpeed = -1 },
				Armor = "Chain",
				Kit = { "StoneSword", "WoodSword", "Steak" },
				Look = {
					Skin = "Skin_Default",
					Torso = hex("#D8D8D8"),
					Arms = hex("#BFBFBF"),
					Legs = hex("#5E5E66"),
					Prop = hex("#DCDCDC"),
				},
			},
			Forager = {
				Id = "Forager",
				Name = "Forager",
				Desc = "Starts with an iron axe and 2 Steak",
				Unlock = { Kind = "Level", Amount = 10 },
				StartItems = {
					BedWars = { { Item = "IronAxe", Count = 1 }, { Item = "Steak", Count = 2 } },
					SkyWars = { { Item = "IronAxe", Count = 1 }, { Item = "Steak", Count = 2 } },
				},
				Stats = {},
				Kit = { "IronAxe", "Steak", "Wood" },
				Look = {
					Skin = "Skin_Default",
					Torso = hex("#5E7A2E"),
					Arms = hex("#F2C9A0"),
					Legs = hex("#6E4527"),
					Prop = hex("#A0A0A0"),
				},
			},
			Medic = {
				Id = "Medic",
				Name = "Medic",
				Desc = "+10 max health and a Glow Apple",
				Unlock = { Kind = "Gold", Amount = 6000 },
				StartItems = {
					BedWars = { { Item = "GoldenApple", Count = 1 } },
					SkyWars = { { Item = "GoldenApple", Count = 1 } },
				},
				Stats = { MaxHealth = 10 },
				Kit = { "GoldenApple", "WoodSword", "Steak" },
				Look = {
					Skin = "Skin_Default",
					Torso = hex("#F2F2F2"),
					Arms = hex("#F2C9A0"),
					Legs = hex("#C9462C"),
					Prop = hex("#FFC83D"),
				},
			},
			Tank = {
				Id = "Tank",
				Name = "Tank",
				Desc = "+20 max health, slower",
				Unlock = { Kind = "Gems", Amount = 500 },
				StartItems = {},
				Stats = { MaxHealth = 20, WalkSpeed = -2 },
				Kit = { "WoodSword", "Steak", "Wool" },
				Look = {
					Skin = "Skin_Default",
					Torso = hex("#5E5E66"),
					Arms = hex("#7D7D86"),
					Legs = hex("#3A3A42"),
					Prop = hex("#5E5E66"),
				},
			},
		} :: { [string]: ClassRow },
	},

	-- Slice 7, class gear: set at the end of the polish block below; nil with the switch off.
	ClassGear = nil :: ClassGearConfig?,

	Slots = SLOTS,
	RarityOrder = RARITY_ORDER,
	Rarities = {
		Common = { Rank = 1, Color = hex("#B8B8B8") },
		Uncommon = { Rank = 2, Color = hex("#7FDC6A") },
		Rare = { Rank = 3, Color = hex("#5AA9FF") },
		Epic = { Rank = 4, Color = hex("#C07BFF") },
		Legendary = { Rank = 5, Color = hex("#FFB02E") },
		Mythic = { Rank = 6, Color = hex("#FF5A8A") },
	} :: { [string]: { Rank: number, Color: Color3 } },

	-- Rows are filled below from COSMETICS (Id -> row).
	Cosmetics = {
		DefaultKillLine = "{victim} was toppled by {killer}",
		-- Sized for the 6-stud blocky rig (1.5-stud head, 1.5 x 2.25 x 0.75 torso).
		CapeSize = Vector3.new(1.875, 3, 0.1875),
		CapeOffset = CFrame.new(0, -0.375, 0.47),
		CapeJointC0 = CFrame.new(0, 1.125, 0.47), -- top-back of the torso
		CapeJointC1 = CFrame.new(0, 1.5, 0), -- top of the cape
		HeadOffset = CFrame.new(0, 0.85, 0),
		FallbackHatSize = Vector3.new(1.3, 0.5, 1.3),
		LookSlots = { "Skin", "Hair", "Eyes" } :: { string },
		TrailLifetime = 0.5,
		TrailWidth = 0.6,
		Rows = {} :: { [string]: CosmeticRow },
		List = {} :: { CosmeticRow },
	},

	NameTag = {
		Size = Vector2.new(220, 44),
		StudsOffsetY = 2.2,
		MaxDistance = 60,
		PhoneMaxDistance = 30, -- studs, others' tags on a phone; your own hides (Controllers.PhoneLayout)
		BotFolderWaitSeconds = 30, -- seconds PhoneLayout waits for Workspace.VoxelBots
		NameTextSize = 18,
		TitleTextSize = 14,
		TitleColor = hex("#FFFFFF"),
		-- CosmeticService adds this label while the attribute is true.
		VipBadgeName = "VipBadge",
		VipAttribute = "Pass_VIP",
		VipText = "VIP",
		VipColor = hex("#FFD24A"),
		VipTextSize = 16,
		VipSize = UDim2.fromScale(0.2, 0.45),
		VipPositionWithTitle = UDim2.fromScale(0.02, 0),
		VipPositionAlone = UDim2.fromScale(0.4, 0),
	},

	Crates = {
		Placeholder = true,
		Order = { "Wood", "Gem" },
		BigRollMinRarity = "Legendary",
		BigRollSlackSeconds = 0.2, -- past Theme.Reveal.Times.End, for the Roll's trip to the client
		Rows = {
			Wood = {
				Id = "Wood",
				Name = "Wood Chest",
				Currency = "HubGold",
				Price = 250,
				Odds = { Common = 62, Uncommon = 26, Rare = 9, Epic = 3 },
				PityAt = 40,
				PityMinRarity = "Epic",
				Refund = { Common = 40, Uncommon = 80, Rare = 160, Epic = 400 },
				PaidRandom = false,
				Enabled = true,
				Placeholder = true,
			},
			Gem = {
				Id = "Gem",
				Name = "Gem Chest",
				Currency = "Gems",
				Price = 100,
				Odds = { Uncommon = 35, Rare = 38, Epic = 19, Legendary = 6.5, Mythic = 1.5 },
				PityAt = 50,
				PityMinRarity = "Legendary",
				Refund = { Uncommon = 10, Rare = 20, Epic = 40, Legendary = 100, Mythic = 250 },
				PaidRandom = true,
				Enabled = true,
				Placeholder = true,
			},
		} :: { [string]: CrateRow },
		-- Slice 12, set in the SLICE12_LOOT block below; nil with Theme.KitArt off.
		SeasonPityKey = nil :: string?, -- the one Pity.<key> every seasonal chest counts in
		Copy = nil :: { [string]: string }?, -- the odds sheet's and the Workshop's words (MetaUI)
	},

	Store = {
		Placeholder = true,
		EpochMonday = 1767571200, -- 2026-01-05 00:00 UTC, Monday
		WeekSeconds = 7 * 24 * 3600,
		Rotation = {
			{ OfferId = "Head_PumpkinHat", Currency = "HubGold", Price = 500 },
			{ OfferId = "Cape_Autumn", Currency = "HubGold", Price = 900 },
			{ OfferId = "Title_Bridger", Currency = "HubGold", Price = 900 },
			{ OfferId = "Trail_Sparks", Currency = "Gems", Price = 150 },
			{ OfferId = "Kill_Yeet", Currency = "HubGold", Price = 900 },
			{ OfferId = "Cape_Knight", Currency = "Gems", Price = 200 },
			{ OfferId = "Frame_Iron", Currency = "HubGold", Price = 900 },
			{ OfferId = "Name_Emerald", Currency = "Gems", Price = 300 },
		} :: { { OfferId: string, Currency: string, Price: number } },
	},

	-- Slice 12, the Workshop: set in the SLICE12_LOOT block below; nil with Theme.KitArt off, so nothing sells there.
	Workshop = nil :: WorkshopConfig?,

	-- Gem packs priced by Aiden 2026-10-29 (R$49 / 99 / 199 / 399; managed pricing,
	-- so the shop reads the live Robux price with GetProductInfo). Keys stay stable.
	-- The Starter Pack and both passes went on sale at R$49, R$99 and R$149.
	Products = {
		Placeholder = false,
		Order = { "GemPouch", "GemSack", "GemChest", "GemVault" },
		IsOnSale = isOnSale,
		IsGemOnSale = isGemOnSale,
		PriceFormat = "R$%d",
		AmountFormat = "%s\n%s Gems",
		Packs = {
			GemPouch = {
				Key = "GemPouch",
				Name = "Gem Handful",
				Gems = 55,
				Enabled = true,
				ProductId = 3723654605,
				Placeholder = false,
			},
			GemSack = {
				Key = "GemSack",
				Name = "Gem Pouch",
				Gems = 115,
				Enabled = true,
				ProductId = 3723654827,
				Placeholder = false,
			},
			GemChest = {
				Key = "GemChest",
				Name = "Gem Sack",
				Gems = 240,
				Enabled = true,
				ProductId = 3723654956,
				Placeholder = false,
			},
			GemVault = {
				Key = "GemVault",
				Name = "Gem Vault",
				Gems = 500,
				Enabled = true,
				ProductId = 3723655047,
				Placeholder = false,
			},
			-- One per account, and not in Order, so it stays out of the Gems row. PreviewRobux is only for
			-- the Studio ShopPreview; the live price comes from Roblox.
			Starter = {
				Key = "Starter",
				Name = "Starter Pack",
				Desc = "100 Gems, a cape and a title. One per account.",
				Gems = 100,
				Enabled = true,
				ProductId = 3727584925,
				Placeholder = false,
				PreviewRobux = 49,
				Owns = { "Cape_Starter", "Title_Starter" },
				OwnedFlag = "Title_Starter",
			},
			-- Class Kits (reports/v1/roblox-architect-class-kits.md, amendment A4): 220 Gems each, Gems
			-- only. Enabled stays false for good and no Kit has a ProductId, so Store_PromptProduct refuses
			-- every Kit ("disabled") and ClassKit_Buy is the only path; GemEnabled is true since K3b (the
			-- Release 2 switch-on, with Theme.KitArt and Theme.Wardrobe).
			-- OwnedFlag is a rowless Owned.Cosmetics id. Never change a Key or an OwnedFlag and never remove
			-- an Owns id: ClassKitService.Reconcile hands ids added later to every owner at their next load.
			ClassKit_Brawler = {
				Key = "ClassKit_Brawler",
				Kind = "ClassKit",
				Name = "Brawler Kit",
				Desc = "Scrapper's Gi and the Scrapper title. The Brawler is free for everyone.",
				Gems = 0,
				Enabled = false,
				Placeholder = false,
				ClassId = "Brawler",
				Owns = { "Outfit_Brawler_ScrappersGi", "Title_Scrapper" },
				OwnedFlag = "ClassKit_Brawler",
				GemPrice = 220,
				GemEnabled = true,
				Reconcile = true,
			},
			ClassKit_Builder = {
				Key = "ClassKit_Builder",
				Kind = "ClassKit",
				Name = "Builder Kit",
				Desc = "Site Overalls and the Site Boss title.",
				Gems = 0,
				Enabled = false,
				Placeholder = false,
				ClassId = "Builder",
				OwnsClasses = { "Builder" },
				Owns = { "Outfit_Builder_SiteOveralls", "Title_SiteBoss" },
				OwnedFlag = "ClassKit_Builder",
				GemPrice = 220,
				GemEnabled = true,
				Reconcile = true,
			},
			ClassKit_Miner = {
				Key = "ClassKit_Miner",
				Kind = "ClassKit",
				Name = "Miner Kit",
				Desc = "Lamplight Coveralls and the Lamplighter title.",
				Gems = 0,
				Enabled = false,
				Placeholder = false,
				ClassId = "Miner",
				OwnsClasses = { "Miner" },
				Owns = { "Outfit_Miner_LamplightCoveralls", "Title_Lamplighter" },
				OwnedFlag = "ClassKit_Miner",
				GemPrice = 220,
				GemEnabled = true,
				Reconcile = true,
			},
			ClassKit_Scout = {
				Key = "ClassKit_Scout",
				Kind = "ClassKit",
				Name = "Scout Kit",
				Desc = "Trail Ranger and the Trailblazer title.",
				Gems = 0,
				Enabled = false,
				Placeholder = false,
				ClassId = "Scout",
				OwnsClasses = { "Scout" },
				Owns = { "Outfit_Scout_TrailRanger", "Title_Trailblazer" },
				OwnedFlag = "ClassKit_Scout",
				GemPrice = 220,
				GemEnabled = true,
				Reconcile = true,
			},
			ClassKit_Knight = {
				Key = "ClassKit_Knight",
				Kind = "ClassKit",
				Name = "Knight Kit",
				Desc = "Squire's Gambeson and the Squire title.",
				Gems = 0,
				Enabled = false,
				Placeholder = false,
				ClassId = "Knight",
				OwnsClasses = { "Knight" },
				Owns = { "Outfit_Knight_SquiresGambeson", "Title_Squire" },
				OwnedFlag = "ClassKit_Knight",
				GemPrice = 220,
				GemEnabled = true,
				Reconcile = true,
			},
			-- The Forager Kit grants the Forager without its Level 10 gate (Aiden, 2026-11-11).
			ClassKit_Forager = {
				Key = "ClassKit_Forager",
				Kind = "ClassKit",
				Name = "Forager Kit",
				Desc = "Hedgerow Smock and the Hedgewalker title.",
				Gems = 0,
				Enabled = false,
				Placeholder = false,
				ClassId = "Forager",
				OwnsClasses = { "Forager" },
				Owns = { "Outfit_Forager_HedgerowSmock", "Title_Hedgewalker" },
				OwnedFlag = "ClassKit_Forager",
				GemPrice = 220,
				GemEnabled = true,
				Reconcile = true,
			},
			ClassKit_Medic = {
				Key = "ClassKit_Medic",
				Kind = "ClassKit",
				Name = "Medic Kit",
				Desc = "Field Medic and the Lifeline title.",
				Gems = 0,
				Enabled = false,
				Placeholder = false,
				ClassId = "Medic",
				OwnsClasses = { "Medic" },
				Owns = { "Outfit_Medic_FieldMedic", "Title_Lifeline" },
				OwnedFlag = "ClassKit_Medic",
				GemPrice = 220,
				GemEnabled = true,
				Reconcile = true,
			},
			-- The Tank sells for 500 Gems, so its Kit needs the Tank first and never undercuts it.
			ClassKit_Tank = {
				Key = "ClassKit_Tank",
				Kind = "ClassKit",
				Name = "Tank Kit",
				Desc = "Bulwark Brigandine and the Bulwark title. Needs the Tank class.",
				Gems = 0,
				Enabled = false,
				Placeholder = false,
				ClassId = "Tank",
				NeedsClass = "Tank",
				Owns = { "Outfit_Tank_BulwarkBrigandine", "Title_Bulwark" },
				OwnedFlag = "ClassKit_Tank",
				GemPrice = 220,
				GemEnabled = true,
				Reconcile = true,
			},
			-- One per account, Robux only (R$199, managed pricing; created 2026-11-11). Not in Order. On
			-- sale since K3b (the Release 2 switch-on, with Theme.KitArt and Theme.Wardrobe); its real id stays, so a
			-- pending receipt always finds this row (ByProductId).
			Bundle_Champion = {
				Key = "Bundle_Champion",
				Kind = "Bundle",
				Name = "Champion Bundle",
				Desc = "250 Gems, the Champion Hat and the Champion Cape. One per account.",
				Gems = 250,
				Enabled = true,
				ProductId = 3730470072,
				Placeholder = false,
				PreviewRobux = 199,
				Owns = { "Head_ChampionHat", "Cape_Champion" },
				OwnedFlag = "Bundle_Champion",
				Reconcile = true,
			},
		} :: { [string]: PackRow },
		ByProductId = {} :: { [number]: PackRow },
		-- Kit order on cards (Classes.Order), class id -> its Kit (filled below), and the bundle's key.
		ClassKitOrder = {
			"ClassKit_Brawler",
			"ClassKit_Builder",
			"ClassKit_Miner",
			"ClassKit_Scout",
			"ClassKit_Knight",
			"ClassKit_Forager",
			"ClassKit_Medic",
			"ClassKit_Tank",
		} :: { string },
		ClassKitByClass = {} :: { [string]: PackRow },
		BundleKey = "Bundle_Champion",
		-- Gamepasses. PassService reads the perks; they stay off where PolicyService restricts paid
		-- random items, which is also where the cards stay hidden. PreviewRobux is only for the Studio
		-- ShopPreview; the live price comes from Roblox.
		PassOrder = { "VIP", "Gold2x" },
		PassAttributePrefix = "Pass_", -- Pass_VIP, Pass_Gold2x, Pass_Starter (PassService writes them)
		PassRetryAttempts = 3,
		PassRetrySeconds = 1,
		PassConfirmAttempts = 6, -- after a purchase: asks again this many times, PassConfirmSeconds apart
		PassConfirmSeconds = 5,
		PassByPassId = {} :: { [number]: PassRow },
		Passes = {
			VIP = {
				Key = "VIP",
				Name = "VIP",
				Desc = "VIP tag and +10% match XP",
				IconKey = "VIP",
				Enabled = true,
				PassId = 2068698703,
				PreviewRobux = 99,
				XpMult = 1.1,
			},
			Gold2x = {
				Key = "Gold2x",
				Name = "2x Gold",
				Desc = "Doubles match gold, not bonuses or level rewards",
				IconKey = "Gold",
				Enabled = true,
				PassId = 2066832819,
				PreviewRobux = 149,
				GoldMult = 2,
			},
		} :: { [string]: PassRow },
	},

	-- Class Kits (reports/v1/roblox-architect-class-kits.md, amendments A1-A4): the Kind values of their
	-- Products.Packs rows, the Studio-only sale switches and the player text in one place.
	ClassKits = {
		Kind = "ClassKit",
		BundleKind = "Bundle",
		-- Studio only: this player attribute (KitHarness writes it) turns the Gem path on for that player.
		DevSaleAttribute = "DevKitSale",
		-- Studio only: this player attribute (KitHarness writes it) puts the Champion Bundle's Robux prompt on sale
		-- for that player (StoreService.OnSale, K3a).
		DevBundleSaleAttribute = "DevBundleSale",
		Copy = {
			ComesWith = "Comes with the %s",
			IncludesClass = "Includes the %s class",
			OwnsClass = "You own the %s",
			NeedsClass = "Needs the %s class first",
			HonestUnlock = "Same stats as earning the %s", -- A5: a Kit sheet's OfferLine
			KitButton = "Kit",
			KitOwned = "KIT OWNED",
			TryOn = "Try on",
			GemPrice = "%d Gems",
			ShortGems = "%d more Gems needed",
			GetGems = "Get Gems",
			SectionTitle = "Class Kits",
			Owned = "OWNED", -- a Kit's Gems button, and the bundle's, once owned
			Contents = "%s · %s title", -- a Kit card: its outfit · its title
			TitleChip = "Title: %s", -- the offer sheet's title chip
			ClassLink = "%s class ›", -- the offer sheet's link to the Classes hall while NeedsClass is unmet
			ToastClass = "the %s class", -- the Rewards toast's part for a class the Kit added
		} :: { [string]: string },
	},

	-- Offer pacing (Part C): the Champion Bundle shows from this Level, after the Starter Pack or after
	-- any purchase. No offer opens by itself in Release 2.
	Offers = {
		ChampionMinLevel = 10,
		ChampionAfterPurchase = true,
	},

	Index = {
		Placeholder = true,
		Order = {
			"Classes",
			"Head",
			"NameColor",
			"Title",
			"Frame",
			"KillMessage",
			"DropTrail",
			"Cape",
			"All",
		},
		Pages = {
			Classes = {
				Id = "Classes",
				Name = "Classes",
				Rewards = { [1] = { Gems = 20 }, [2] = { Gems = 100 } },
			},
			Head = {
				Id = "Head",
				Name = "Head",
				Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } },
			},
			NameColor = {
				Id = "NameColor",
				Name = "Name Color",
				Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } },
			},
			Title = {
				Id = "Title",
				Name = "Title",
				Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } },
			},
			Frame = {
				Id = "Frame",
				Name = "Frame",
				Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } },
			},
			KillMessage = {
				Id = "KillMessage",
				Name = "Kill Message",
				Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } },
			},
			DropTrail = {
				Id = "DropTrail",
				Name = "Drop Trail",
				Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } },
			},
			Cape = {
				Id = "Cape",
				Name = "Cape",
				Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } },
			},
			All = { Id = "All", Name = "All", Rewards = { [2] = { Own = "Title_Completionist" } } },
		} :: { [string]: IndexPage },
		-- Slice 12, set in the SLICE12_LOOT block below; nil with Theme.KitArt off. A seasonal chest's Season<n> page
		-- is named SeasonPagePrefix .. n, titled SeasonPageName, and pays SeasonRewards.
		SeasonRewards = nil :: { [number]: { Gems: number?, Own: string? } }?,
		SeasonPagePrefix = nil :: string?,
		SeasonPageName = nil :: string?,
	},

	Leaderboards = {
		Order = { "TopKills", "BestStreak", "FastestWin" },
		SeasonDays = 30,
		StoreNames = {
			TopKills = "VW_TopKills_S%d",
			BestStreak = "VW_BestStreak_S%d",
			FastestWin = "VW_FastestDuels_S%d",
		} :: { [string]: string },
		StudioStoreNames = {
			TopKills = "VW_Studio_TopKills_S%d",
			BestStreak = "VW_Studio_BestStreak_S%d",
			FastestWin = "VW_Studio_FastestDuels_S%d",
		} :: { [string]: string },
		Field = { TopKills = "Kills", BestStreak = "BestStreak", FastestWin = "FastestDuels" } :: { [string]: string },
		Ascending = { TopKills = false, BestStreak = false, FastestWin = true } :: { [string]: boolean },
		Titles = {
			TopKills = "TOP KILLS",
			BestStreak = "BEST STREAK",
			FastestWin = "FASTEST WIN",
		} :: { [string]: string },
		Subtitles = {
			TopKills = "30 days",
			BestStreak = "30 days",
			FastestWin = "Duels · 30 days",
		} :: { [string]: string },
		TextSizes = { Header = 36, Subtitle = 22, Row = 27, You = 28 },
		RefreshSeconds = 120,
		StaggerSeconds = 40,
		PageSize = 10,
		MinBudget = 5,
		NameCacheSize = 200,
		StatueSpinSeconds = 20,
		StatueFallbackColor = hex("#7D7D86"),
		EmptyRowText = "-",
		YouEmptyText = "Play a match to get on the board",
	},

	HubBots = {
		Enabled = true,
		InStudio = false,
		Count = 2,
		KeepFreeForFill = 6,
		PauseMin = 3,
		PauseMax = 8,
		WalkSpeed = 10,
		RespawnSeconds = 20,
		LoopSeconds = 5,
		ModeId = "Hub",
		Looks = {
			{ Cape = "Cape_Autumn", Head = "Head_Beanie" },
			{ Cape = "Cape_Red", Head = "Head_PumpkinHat" },
			{ Cape = "Cape_Knight", Head = "" },
		} :: { { Cape: string, Head: string } },
	},

	Training = { DummyHitText = "-%d", PopSeconds = 0.8, PopRise = 3 },

	-- Locker tabs: the Head tab is the look editor (sections); every other tab is one slot.
	LockerTabs = {
		{ Tab = "Head", Sections = { "Skin", "Hair", "Eyes", "Head" } },
		{ Tab = "NameColor" },
		{ Tab = "Title" },
		{ Tab = "Frame" },
		{ Tab = "KillMessage" },
		{ Tab = "DropTrail" },
		{ Tab = "Cape" },
	} :: { { Tab: string, Sections: { string }? } },
	SlotLabels = {
		Skin = "Skin",
		Hair = "Hair",
		Eyes = "Eyes",
		Head = "Hats",
	} :: { [string]: string },
	-- Section chips under LockerPanel.Body.HeadSections.
	SectionChips = { Skin = "SkinChip", Hair = "HairChip", Eyes = "EyesChip", Head = "HatChip" } :: {
		[string]: string,
	},
	LockerHints = {
		Skin = "Your body and clothes",
		Hair = "Your hair",
		Eyes = "Your eyes",
		Head = "Sits on your head",
		NameColor = "Your name, everywhere it shows",
		Title = "Under your name, above your head",
		Frame = "Around your card on boards and the feed",
		KillMessage = "In the feed when you win a fight",
		DropTrail = "Follows you as you drop into a match",
		Cape = "Hangs from your shoulders",
	} :: { [string]: string },
	FreeRarityText = "Free",
	SeenCamera = { Height = 1, Distance = 9, LookY = 0 },

	-- The dressing room's player text and lists (architecture-wardrobe.md, 2a). Read only by Controllers.Wardrobe and
	-- Shared.WardrobeRules, and only while Theme.Wardrobe is on, so the off path keeps LockerTabs, LockerHints and the
	-- rest above. Its sound rows wait for the Game Master's sound step: a key with no Audio row plays nothing.
	Wardrobe = {
		Groups = {
			{
				Id = "Look",
				Label = "Look",
				Icon = "Slot_Head",
				Chips = { "Skin", "Hair", "Eyes", "Head", "Outfit", "Cape" },
			},
			{
				Id = "Name",
				Label = "Name",
				Icon = "Slot_NameColor",
				Chips = { "NameColor", "Title", "Frame", "KillMessage" },
			},
			{
				Id = "Effects",
				Label = "Effects",
				Icon = "Slot_DropTrail",
				Chips = { "DropTrail", "KillFx", "Aura", "WinFx" },
			},
		} :: { { Id: string, Label: string, Icon: string, Chips: { string } } },
		DefaultGroup = "Look",
		DefaultChip = "Skin",
		GroupTabSuffix = "Tab", -- WardrobeList.Groups.<Id>Tab
		ChipSuffix = "Chip", -- WardrobeList.Sections.<Slot>Chip
		ChipLabels = {
			Skin = "Skin",
			Hair = "Hair",
			Eyes = "Eyes",
			Head = "Hats",
			Outfit = "Outfit",
			Cape = "Cape",
			NameColor = "Name Color",
			Title = "Title",
			Frame = "Frame",
			KillMessage = "Kill Message",
			DropTrail = "Drop Trail",
			KillFx = "Kill Effect",
			Aura = "Aura",
			WinFx = "Win Effect",
		} :: { [string]: string },
		Hints = {
			Skin = "Your body and clothes",
			Hair = "Your hair",
			Eyes = "Your eyes",
			Head = "Sits on your head",
			Outfit = "Over your clothes",
			Cape = "Hangs from your shoulders",
			NameColor = "Your name above your head",
			Title = "Under your name, above your head",
			Frame = "Around your card on boards and the feed",
			KillMessage = "In the feed when you win a fight",
			DropTrail = "Follows you as you run",
			KillFx = "When you win a fight",
			Aura = "Around you in the town",
			WinFx = "When you win a match",
		} :: { [string]: string },
		Notes = {
			NameColor = "Team matches show your team's colour",
			Hair = "Hat off while you style",
			Eyes = "Hat off while you style",
			Aura = "Shows in the town only",
		} :: { [string]: string },
		Copy = {
			TryingOn = "Trying on",
			Owned = "Owned",
			Wearing = "Wearing",
			ModelComing = "Model coming",
			New = "NEW",
			Wear = "Wear",
			WearAll = "Wear all (%d)",
			TrayPill = "Trying on %d · Wear all",
			BackToMine = "Back to mine",
			TakeOff = "Take off",
			OwnedLine = "%s · owned",
			OnYouLine = "%s · on you",
			OutfitLine = "Shows in matches when you play the %s",
			ChestLine = "%s: %s per open",
			TwoChestLine = "%s %s · %s %s per open",
			ChestBlocked = "%s: not available here",
			ChestButton = "%s ›",
			ChestsButton = "Chests ›",
			ShopLine = "In the Shop this week: %s",
			ShopButton = "Shop ›",
			IndexLine = "Index reward: find every item",
			IndexButton = "Index ›",
			OfferButton = "%s ›",
			SourceKitLine = "%s · %s",
			Percent = "%.2f%%",
			TurnHint = "Drag to turn you",
			MatchLook = "In a match as %s",
			MatchLookOn = "On",
			MatchLookOff = "Off",
			Front = "Front",
			Side = "Side",
			Back = "Back",
			Title = "LOCKER",
			Remove = "×",
		} :: { [string]: string },
		ChestShort = { Wood = "Wood", Gem = "Gem" } :: { [string]: string },
		Feed = { Killer = "{killer}", Victim = "Practice Dummy", VictimToken = "{victim}" },
		Board = {
			Title = "TOP KILLS",
			Rows = {
				{ Name = "MapleMauler", Value = 41 },
				{ Name = "", Value = 37 }, -- the empty name is you
				{ Name = "PixelPike", Value = 29 },
			},
		},
		MannequinCape = "Cape_Red",
		-- R2-S10-FEEL: what a Head, Cape or Outfit card sounds like on a try-on and on Wear (Theme.Wardrobe.WearFeel
		-- .Sounds.Material). w0-spec.md:164, "helm, crown, halo, brigandine": a new metal item is a row.
		WearMaterial = {
			Head_KnightHelm = "Metal",
			Head_Crown = "Metal",
			Head_FlameHalo = "Metal",
			Head_PrismHalo = "Metal",
			Head_AntlerCrown = "Metal",
			Head_EmberLanternCrown = "Metal",
			Outfit_Tank_BulwarkBrigandine = "Metal",
		} :: { [string]: string },
		WearMaterialDefault = "Cloth",
		Panels = {
			Crates = "CratesPanel",
			Shop = "ShopPanel",
			Index = "IndexPanel",
			Locker = "LockerPanel",
			Classes = "ClassesPanel",
		} :: { [string]: string },
		OfferSources = { Kit = "Kit", Bundle = "Bundle" }, -- K2 openOffer(source, key)
	},

	-- A manual budget for the walkthrough's W4 and the structural test; no script reads it at run time.
	Fidelity = {
		TextureBudgetMb = 160, -- measured GraphicsTexture ceiling (W4, Test 7)
	},

	UI = {
		ChipTextMax = 16, -- Locker HeadSections chip labels
		ToastSeconds = 5,
		BindWaitSeconds = 10,
		BadgeMax = 9,
		CountSeconds = 0.9,
		LevelUpSeconds = 2,
		BigRollNoticeSeconds = 4,
		BeamFlashSeconds = 3,
		DummyReach = 12,
		-- The reveal stays until NICE or WEAR; this only clears a forgotten overlay.
		RevealHoldSeconds = 30,
		SilhouetteColor = hex("#14161e"),
	},

	-- In-match HUD (StarterGui.MatchHud, wired by Controllers.MatchHud). Display only.
	MatchHud = {
		Hearts = 10,
		KillFeedLines = 3,
		KillFeedLinesPhone = 2, -- while UIKit.IsPhone(): the feed sits top right (Theme.Phone.MatchHud)
		KillFeedSeconds = 8,
		CountdownGoSeconds = 0.7,
		EndMomentSeconds = 3,
		RewardWaitSeconds = 2,
		ShakeDegrees = 4,
		ShakeSeconds = 0.15,
		LobbyKey = Enum.KeyCode.L,
		LobbyTextDesktop = "[L] Lobby",
		LobbyTextTouch = "Lobby",
		HeartColor = Color3.fromHex("#e0433a"),
		ArmorColor = Color3.fromHex("#d8d8d8"),
		EmptyColor = Color3.fromHex("#0b0d12"),
		SelectedStroke = { Color = hex("#FFE24A"), Thickness = 4 },
		IdleStroke = { Color = hex("#000308"), Thickness = 3 },
		SelectScale = 1.08,
		SelectedZIndex = 2, -- over its neighbours while scaled up
		IdleZIndex = 1,
		FullImageColor = hex("#FFFFFF"), -- a full heart or armour icon shows as drawn
		EmptyImageTransparency = 0.25,
		HeartPopScale = 1.25, -- a heart that just emptied pops from this size
		ResourceModes = { BedWars = true, Training = true } :: { [string]: boolean },
		Resources = { "Iron", "Gold", "Diamond", "Emerald" },
		-- Scoreboard line keys shown in InfoPanel.Stats, in this order.
		Stats = {
			{ Key = "Kills", Label = "Kills" },
			{ Key = "Final Kills", Label = "Finals" },
			{ Key = "Beds Broken", Label = "Beds" },
		},
		-- Feed copy the server sends (MatchService, BedWars).
		Copy = {
			BotJoined = "%d bot joined",
			BotsJoined = "%d bots joined",
			BotNote = "Wins vs bots don't count",
			Eliminated = "ELIMINATED", -- Match.Eliminate's headline when a mode names none
			BedBroken = "%s bed broken by %s!",
			TitleJoin = " · ",
		},
		BedSafe = "Bed safe",
		NoBed = "No bed · %s",
		Out = "Out",
		You = " (you)",
		-- Match-end titles (MatchService.End) that open a Moment instead of a title.
		EndTitles = {
			["VICTORY!"] = { Moment = "Victory", Title = "VICTORY", Sound = "Victory" },
			["GAME OVER"] = { Moment = "Defeated", Title = "Good fight", Sound = "Defeat" },
			["DRAW"] = { Moment = "Defeated", Title = "Draw", Sound = "Defeat" },
		} :: { [string]: { Moment: string, Title: string, Sound: string } },
		-- Elimination headlines (Match.Eliminate) that open the calm Defeated moment.
		EliminateTitles = {
			["ELIMINATED"] = true,
			["YOU DIED!"] = true,
			["SPLEEFED!"] = true,
			["YOU FELL!"] = true,
		} :: { [string]: boolean },
		-- A headline that only means a respawn in that mode: Bed Wars says "YOU DIED!" with the bed
		-- alive, where Murder Mystery's same words are an elimination. A feed line, not a moment.
		RespawnTitles = {
			BedWars = { ["YOU DIED!"] = true },
			Training = { ["YOU DIED!"] = true },
		} :: { [string]: { [string]: boolean } },
		-- Headline to subtitle words: such a title repeats a Hud_Notice line, so it skips the feed. The
		-- bed owner's "You will no longer respawn!" is news of its own and stays.
		FeedRepeatTitles = {
			["BED DESTROYED!"] = "bed was destroyed by",
		} :: { [string]: string },
	},

	-- Sound kit (experience-designer ui/audio-kit.json; ids verified in content/assets.json).
	Audio = {
		UiOpen = { Id = "rbxassetid://9126266458", Volume = 0.5, Speed = 1.0 },
		UiClose = { Id = "rbxassetid://9126266458", Volume = 0.4, Speed = 0.85 },
		UiTab = { Id = "rbxasset://sounds/switch.wav", Volume = 0.4, Speed = 1.0 },
		Equip = { Id = "rbxasset://sounds/snap.wav", Volume = 0.5, Speed = 1.0 },
		BuyGold = { Id = "rbxassetid://9126073001", Volume = 0.5, Speed = 1.0 },
		BuyGems = { Id = "rbxassetid://9126073001", Volume = 0.5, Speed = 1.12 },
		Deny = { Id = "rbxasset://sounds/button.wav", Volume = 0.35, Speed = 0.8 },
		CoinTick = { Id = "rbxasset://sounds/clickfast.wav", Volume = 0.3, Speed = 1.2 },
		LevelUp = { Id = "rbxassetid://9126073318", Volume = 0.6, Speed = 1.0 },
		Play = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.4, Speed = 1.0 },
		MatchFound = { Id = "rbxasset://sounds/victory.wav", Volume = 0.45, Speed = 1.0 },
		CrateShake = { Id = "rbxassetid://9126267413", Volume = 0.5, Speed = 1.0 },
		CrateOpen = { Id = "rbxassetid://9126266712", Volume = 0.6, Speed = 1.1 },
		RevealCommon = { Id = "rbxassetid://9126073001", Volume = 0.5, Speed = 0.9 },
		RevealUncommon = { Id = "rbxassetid://9126073001", Volume = 0.5, Speed = 1.05 },
		RevealRare = { Id = "rbxassetid://9126073001", Volume = 0.55, Speed = 1.0 },
		RevealEpic = { Id = "rbxassetid://9126073318", Volume = 0.6, Speed = 1.0 },
		RevealLegendary = { Id = "rbxassetid://9126073011", Volume = 0.65, Speed = 1.0 },
		RevealMythic = { Id = "rbxassetid://9126073011", Volume = 0.7, Speed = 1.15 },
		Hit = { Id = "rbxasset://sounds/hit.wav", Volume = 0.45, Speed = 1.0 },
		CountTick = { Id = "rbxassetid://9113399918", Volume = 0.4, Speed = 1.0 },
		CountGo = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.5, Speed = 1.25 },
		Kill = { Id = "rbxasset://sounds/swordslash.wav", Volume = 0.45, Speed = 1.1 },
		BedBroken = { Id = "rbxassetid://9120885006", Volume = 0.6, Speed = 0.9 },
		Victory = { Id = "rbxassetid://9040142241", Volume = 0.5, Speed = 1.0 },
		Defeat = { Id = "rbxassetid://1840076509", Volume = 0.4, Speed = 1.0 },
	} :: { [string]: { Id: string, Volume: number, Speed: number } },

	Goals = {
		FirstMatch = "Play your first match",
		OpenWoodCrate = "Open a Wood Chest · %dg",
		NextClass = "Next: %s class · %d / %dg",
		NextLevel = "LV %d reward · %d / %d XP",
	},

	Textures = {
		Enabled = true,
		-- Art still being generated: missing is expected, not an error. Remove a row once its
		-- variant or face exists (empty today: VW_TNT and TNTTop landed).
		PendingArt = {} :: { [string]: boolean },
		GrassTopOverlay = true,
		StudsPerTile = 3,
		FacesFolder = "BlockFaces",
		HubPalette = {
			{ Palette = "#7FA34A", Block = "Grass", TopTint = hex("#B8D27A") },
			{ Palette = "#8A5A3B", Block = "Dirt", Tint = hex("#FFFFFF") },
			{ Palette = "#7D7D86", Block = "Stone", Tint = hex("#FFFFFF") },
			{ Palette = "#5E5E66", Block = "Cobble", Tint = hex("#A0A0A8") },
			{ Palette = "#A39E93", Block = "Cobble", Tint = hex("#FFFFFF") },
			{ Palette = "#847F75", Block = "Cobble", Tint = hex("#C8C8C8") },
			{ Palette = "#A8743F", Block = "Wood", Tint = hex("#FFFFFF") },
			{ Palette = "#6E4527", Block = "Planks", Tint = hex("#FFFFFF") },
			{ Palette = "#EFE3C8", Block = "Quartz", Tint = hex("#FFFFFF") },
			{ Palette = "trunk", Block = "Log", Tint = hex("#FFFFFF") },
			{ Palette = "canopy", Block = "Leaves", Tint = hex("#E07A2E") },
		} :: { { [string]: any } },
	},

	-- Studio-only test prices footer flag for MetaUI.
	ShowTestPriceFooter = IS_STUDIO,
}

-- ─── Cosmetic rows (W = Wood Chest, G = Gem Chest) ─────────────────────────

local W, G, WG = { "Wood" }, { "Gem" }, { "Wood", "Gem" }
local NONE: { string } = {}

local COSMETICS: { CosmeticRow } = {
	{
		Id = "Head_PumpkinHat",
		Slot = "Head",
		Name = "Pumpkin Hat",
		Rarity = "Common",
		Crates = W,
		Color = hex("#E07A2E"),
	},
	{
		Id = "Head_Beanie",
		Slot = "Head",
		Name = "Beanie",
		Rarity = "Common",
		Crates = W,
		Color = hex("#C9462C"),
	},
	{
		Id = "Head_KnightHelm",
		Slot = "Head",
		Name = "Knight Helm",
		Rarity = "Rare",
		Crates = WG,
		Color = hex("#D8D8D8"),
	},
	{
		Id = "Head_Crown",
		Slot = "Head",
		Name = "Crown",
		Rarity = "Legendary",
		Crates = G,
		Color = hex("#FFC83D"),
	},
	{
		Id = "Head_FlameHalo",
		Slot = "Head",
		Name = "Flame Halo",
		Rarity = "Mythic",
		Crates = G,
		Color = hex("#FF7A2E"),
	},
	{
		Id = "Head_ChampionHat",
		Slot = "Head",
		Name = "Champion Hat",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "Bundle_Champion",
		Color = hex("#2E4A9E"),
	},

	{
		Id = "Name_Leaf",
		Slot = "NameColor",
		Name = "Leaf",
		Rarity = "Common",
		Crates = W,
		Color = hex("#E8A33D"),
	},
	{
		Id = "Name_Sky",
		Slot = "NameColor",
		Name = "Sky",
		Rarity = "Uncommon",
		Crates = W,
		Color = hex("#5AB0F0"),
	},
	{
		Id = "Name_Ruby",
		Slot = "NameColor",
		Name = "Ruby",
		Rarity = "Rare",
		Crates = WG,
		Color = hex("#E0433A"),
	},
	{
		Id = "Name_Emerald",
		Slot = "NameColor",
		Name = "Emerald",
		Rarity = "Epic",
		Crates = G,
		Color = hex("#3CCB6A"),
	},
	{
		Id = "Name_Gold",
		Slot = "NameColor",
		Name = "Gold",
		Rarity = "Legendary",
		Crates = G,
		Color = hex("#FFC83D"),
	},

	{ Id = "Title_Rookie", Slot = "Title", Name = "Rookie", Rarity = "Common", Crates = W },
	{ Id = "Title_Bridger", Slot = "Title", Name = "Bridger", Rarity = "Uncommon", Crates = W },
	{ Id = "Title_BedBreaker", Slot = "Title", Name = "Bed Breaker", Rarity = "Rare", Crates = WG },
	{
		Id = "Title_Untouchable",
		Slot = "Title",
		Name = "Untouchable",
		Rarity = "Epic",
		Crates = WG,
	},
	{ Id = "Title_Legend", Slot = "Title", Name = "Legend", Rarity = "Legendary", Crates = G },
	{ Id = "Title_Mythic", Slot = "Title", Name = "Voxel Myth", Rarity = "Mythic", Crates = G },
	{
		Id = "Title_Completionist",
		Slot = "Title",
		Name = "Completionist",
		Rarity = "Legendary",
		Crates = NONE,
		InIndex = false,
	},
	{
		Id = "Title_Starter",
		Slot = "Title",
		Name = "Pioneer",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
	},
	-- Class Kit titles: each sold only in its Kit (Source); text only, no art.
	{
		Id = "Title_Scrapper",
		Slot = "Title",
		Name = "Scrapper",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Brawler",
	},
	{
		Id = "Title_SiteBoss",
		Slot = "Title",
		Name = "Site Boss",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Builder",
	},
	{
		Id = "Title_Lamplighter",
		Slot = "Title",
		Name = "Lamplighter",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Miner",
	},
	{
		Id = "Title_Trailblazer",
		Slot = "Title",
		Name = "Trailblazer",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Scout",
	},
	{
		Id = "Title_Squire",
		Slot = "Title",
		Name = "Squire",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Knight",
	},
	{
		Id = "Title_Hedgewalker",
		Slot = "Title",
		Name = "Hedgewalker",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Forager",
	},
	{
		Id = "Title_Lifeline",
		Slot = "Title",
		Name = "Lifeline",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Medic",
	},
	{
		Id = "Title_Bulwark",
		Slot = "Title",
		Name = "Bulwark",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Tank",
	},

	{
		Id = "Frame_Oak",
		Slot = "Frame",
		Name = "Oak",
		Rarity = "Common",
		Crates = W,
		Color = hex("#A8743F"),
	},
	{
		Id = "Frame_Iron",
		Slot = "Frame",
		Name = "Iron",
		Rarity = "Uncommon",
		Crates = W,
		Color = hex("#D8D8D8"),
	},
	{
		Id = "Frame_Diamond",
		Slot = "Frame",
		Name = "Diamond",
		Rarity = "Epic",
		Crates = WG,
		Color = hex("#5AE6E6"),
	},
	{
		Id = "Frame_Ember",
		Slot = "Frame",
		Name = "Ember",
		Rarity = "Legendary",
		Crates = G,
		Color = hex("#FF7A2E"),
	},

	{
		Id = "Kill_Bonk",
		Slot = "KillMessage",
		Name = "Bonk",
		Rarity = "Common",
		Crates = W,
		Text = "{victim} got bonked by {killer}",
	},
	{
		Id = "Kill_Yeet",
		Slot = "KillMessage",
		Name = "Yeet",
		Rarity = "Uncommon",
		Crates = WG,
		Text = "{killer} sent {victim} flying",
	},
	{
		Id = "Kill_Leaves",
		Slot = "KillMessage",
		Name = "Leaf Rake",
		Rarity = "Rare",
		Crates = WG,
		Text = "{victim} was raked up by {killer}",
	},
	{
		Id = "Kill_Pie",
		Slot = "KillMessage",
		Name = "Pumpkin Pie",
		Rarity = "Epic",
		Crates = G,
		Text = "{killer} turned {victim} into pumpkin pie",
	},
	{
		Id = "Kill_Thunder",
		Slot = "KillMessage",
		Name = "Thunder",
		Rarity = "Legendary",
		Crates = G,
		Text = "{killer} struck {victim} down",
	},

	{
		Id = "Trail_Leaves",
		Slot = "DropTrail",
		Name = "Falling Leaves",
		Rarity = "Uncommon",
		Crates = W,
		Color = hex("#E07A2E"),
		Color2 = hex("#E8B13A"),
	},
	{
		Id = "Trail_Sparks",
		Slot = "DropTrail",
		Name = "Sparks",
		Rarity = "Rare",
		Crates = WG,
		Color = hex("#FFE08A"),
		Color2 = hex("#FF7A2E"),
	},
	{
		Id = "Trail_Emerald",
		Slot = "DropTrail",
		Name = "Emerald Dust",
		Rarity = "Epic",
		Crates = G,
		Color = hex("#3CCB6A"),
		Color2 = hex("#B8F5C8"),
	},
	{
		Id = "Trail_Ember",
		Slot = "DropTrail",
		Name = "Ember",
		Rarity = "Legendary",
		Crates = G,
		Color = hex("#FF7A2E"),
		Color2 = hex("#C9462C"),
	},
	{
		Id = "Trail_Void",
		Slot = "DropTrail",
		Name = "Void",
		Rarity = "Mythic",
		Crates = G,
		Color = hex("#7A4FD0"),
		Color2 = hex("#1D1030"),
	},

	{
		Id = "Cape_Red",
		Slot = "Cape",
		Name = "Red Cape",
		Rarity = "Common",
		Crates = W,
		Color = hex("#C9462C"),
	},
	{
		Id = "Cape_Autumn",
		Slot = "Cape",
		Name = "Autumn Cape",
		Rarity = "Uncommon",
		Crates = WG,
		Color = hex("#E07A2E"),
	},
	{
		Id = "Cape_Knight",
		Slot = "Cape",
		Name = "Knight Cape",
		Rarity = "Rare",
		Crates = WG,
		Color = hex("#5E5E66"),
	},
	{
		Id = "Cape_Emerald",
		Slot = "Cape",
		Name = "Emerald Cape",
		Rarity = "Epic",
		Crates = G,
		Color = hex("#3CCB6A"),
	},
	{
		Id = "Cape_Phoenix",
		Slot = "Cape",
		Name = "Phoenix Cape",
		Rarity = "Legendary",
		Crates = G,
		Color = hex("#FF7A2E"),
	},
	{
		Id = "Cape_Starfall",
		Slot = "Cape",
		Name = "Starfall Cape",
		Rarity = "Mythic",
		Crates = G,
		Color = hex("#2A2A5A"),
	},
	{
		Id = "Cape_Starter",
		Slot = "Cape",
		Name = "Starter Cape",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Color = hex("#F2A201"),
	},
	{
		Id = "Cape_Champion",
		Slot = "Cape",
		Name = "Champion Cape",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "Bundle_Champion",
		Color = hex("#2E4A9E"),
	},

	-- Class outfits, one per Kit (Slice 10: the kit models, Shared.Wear's attach and Wear.OutfitShows). "Outfit" is
	-- in Meta.Slots only while Theme.KitArt is on (on for live servers since K3b, see SLOTS).
	{
		Id = "Outfit_Brawler_ScrappersGi",
		Slot = "Outfit",
		Name = "Scrapper's Gi",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Brawler",
		ClassId = "Brawler",
	},
	{
		Id = "Outfit_Builder_SiteOveralls",
		Slot = "Outfit",
		Name = "Site Overalls",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Builder",
		ClassId = "Builder",
	},
	{
		Id = "Outfit_Miner_LamplightCoveralls",
		Slot = "Outfit",
		Name = "Lamplight Coveralls",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Miner",
		ClassId = "Miner",
	},
	{
		Id = "Outfit_Scout_TrailRanger",
		Slot = "Outfit",
		Name = "Trail Ranger",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Scout",
		ClassId = "Scout",
	},
	{
		Id = "Outfit_Knight_SquiresGambeson",
		Slot = "Outfit",
		Name = "Squire's Gambeson",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Knight",
		ClassId = "Knight",
	},
	{
		Id = "Outfit_Forager_HedgerowSmock",
		Slot = "Outfit",
		Name = "Hedgerow Smock",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Forager",
		ClassId = "Forager",
	},
	{
		Id = "Outfit_Medic_FieldMedic",
		Slot = "Outfit",
		Name = "Field Medic",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Medic",
		ClassId = "Medic",
	},
	{
		Id = "Outfit_Tank_BulwarkBrigandine",
		Slot = "Outfit",
		Name = "Bulwark Brigandine",
		Rarity = "Epic",
		Crates = NONE,
		InIndex = false,
		ProductOnly = true,
		Source = "ClassKit_Tank",
		ClassId = "Tank",
	},
}

-- ─── Look rows (all free in v1; never in the Index or a crate) ────────────

local SHIRT, PANTS = hex("#00A8A8"), hex("#3A3A9C")
local SKIN_TONES = {
	{ Id = "Skin_Default", Name = "Classic", Tone = hex("#C69680") },
	{ Id = "Skin_Fair", Name = "Fair", Tone = hex("#F2D0B8") },
	{ Id = "Skin_Peach", Name = "Peach", Tone = hex("#E0B394") },
	{ Id = "Skin_Tan", Name = "Tan", Tone = hex("#B07A5A") },
	{ Id = "Skin_Brown", Name = "Brown", Tone = hex("#8A5A3C") },
	{ Id = "Skin_Deep", Name = "Deep", Tone = hex("#5E3B26") },
}
local HAIRS = {
	{ Id = "Hair_Default", Name = "Classic", Color = hex("#3B2A1A") },
	{ Id = "Hair_ShortBlack", Name = "Short Black", Color = hex("#1E1B20") },
	{ Id = "Hair_Ginger", Name = "Messy Ginger", Color = hex("#C65A22") },
	{ Id = "Hair_Blonde", Name = "Long Blonde", Color = hex("#E6C463") },
	{ Id = "Hair_BuzzDark", Name = "Buzz Dark", Color = hex("#2A241F") },
	{ Id = "Hair_LongBrown", Name = "Long Brown", Color = hex("#6A4228") },
	{ Id = "Hair_CurlyBlack", Name = "Curly Black", Color = hex("#1C1616") },
	{ Id = "Hair_Auburn", Name = "Auburn Bob", Color = hex("#8C3A20") },
}
local EYES = {
	{ Id = "Eyes_Default", Name = "Classic", Color = hex("#4B3B9B") },
	{ Id = "Eyes_Brown", Name = "Brown", Color = hex("#5B3A1F") },
	{ Id = "Eyes_Green", Name = "Green", Color = hex("#2F8F4A") },
	{ Id = "Eyes_Grey", Name = "Grey", Color = hex("#7D8590") },
	{ Id = "Eyes_Hazel", Name = "Hazel", Color = hex("#8C6D2C") },
	{ Id = "Eyes_Amber", Name = "Amber", Color = hex("#C88A1C") },
}
local function lookRow(id: string, slot: string, name: string, fallback: { [string]: Color3 })
	table.insert(COSMETICS, {
		Id = id,
		Slot = slot,
		Name = name,
		Rarity = "Common",
		Crates = NONE,
		InIndex = false,
		Free = true,
		Fallback = fallback,
	})
end
for _, s in SKIN_TONES do
	lookRow(s.Id, "Skin", s.Name, { Head = s.Tone, Arms = s.Tone, Torso = SHIRT, Legs = PANTS })
end
for _, h in HAIRS do
	lookRow(h.Id, "Hair", h.Name, { Color = h.Color })
end
for _, e in EYES do
	lookRow(e.Id, "Eyes", e.Name, { Color = e.Color })
end

-- Slice 10 (decision 16): the 16 final hats and capes that had no row. Only while Theme.KitArt is on (on for live
-- servers since K3b). Fixed items: no chest (Crates NONE), no Index page, no price; Slice 12 sets the
-- pools. Names from w0-spec.md; rarities provisional (P gate).
if Theme.KitArt.Enabled then
	local SLICE10_WEAR: { { Id: string, Slot: string, Name: string, Rarity: string } } = {
		{ Id = "Head_AcornCap", Slot = "Head", Name = "Acorn Cap", Rarity = "Common" },
		{ Id = "Head_StrawSunHat", Slot = "Head", Name = "Straw Sun Hat", Rarity = "Common" },
		{ Id = "Head_Nightcap", Slot = "Head", Name = "Nightcap", Rarity = "Uncommon" },
		{ Id = "Head_BoleteCap", Slot = "Head", Name = "Bolete Cap", Rarity = "Uncommon" },
		{ Id = "Head_TrapperHat", Slot = "Head", Name = "Trapper Hat", Rarity = "Rare" },
		{ Id = "Head_CaptainsTricorn", Slot = "Head", Name = "Captain's Tricorn", Rarity = "Rare" },
		{ Id = "Head_StargazerHat", Slot = "Head", Name = "Stargazer Hat", Rarity = "Epic" },
		{ Id = "Head_AntlerCrown", Slot = "Head", Name = "Antler Crown", Rarity = "Epic" },
		{
			Id = "Head_EmberLanternCrown",
			Slot = "Head",
			Name = "Ember Lantern Crown",
			Rarity = "Legendary",
		},
		{ Id = "Head_PrismHalo", Slot = "Head", Name = "Prism Halo", Rarity = "Mythic" },
		{ Id = "Cape_PlaidCloak", Slot = "Cape", Name = "Plaid Cloak", Rarity = "Uncommon" },
		{ Id = "Cape_Thunder", Slot = "Cape", Name = "Thunder Cape", Rarity = "Legendary" },
		{ Id = "Cape_Void", Slot = "Cape", Name = "Void Cape", Rarity = "Mythic" },
		{ Id = "Cape_Patchwork", Slot = "Cape", Name = "Patchwork Cape", Rarity = "Common" },
		{ Id = "Cape_Banner", Slot = "Cape", Name = "Banner Cape", Rarity = "Rare" },
		{ Id = "Cape_Frost", Slot = "Cape", Name = "Frost Cape", Rarity = "Epic" },
	}
	for _, wear in SLICE10_WEAR do
		table.insert(COSMETICS, {
			Id = wear.Id,
			Slot = wear.Slot,
			Name = wear.Name,
			Rarity = wear.Rarity,
			Crates = NONE,
			InIndex = false,
			Color = Meta.Rarities[wear.Rarity].Color,
		})
	end
end

-- Slice 11 (roblox-architect-slice11-vfx.md decisions 3, 4 and 13, Rows): 5 new drop trails and the KillFx, Aura and
-- WinFx rows, slot-prefixed (Kill_Leaves and Kill_Thunder are kill messages). Only while Theme.KitArt is on (on for
-- live servers since K3b), like the slots above. Fixed items: no chest (Crates NONE), no Index page, no
-- price; Slice 12 sets the pools. Fx is the row's template (ServerStorage.KitArt.Fx, copied to Assets.Fx.Cos); the
-- five older trails keep their rows and take their look from Fx_<Id> too. ItemFx: the Mythic and Legendary hats and
-- capes whose effect Shared.CosFx plays. The two Gaps rate the server's own sends (no client fires these remotes).
if Theme.KitArt.Enabled then
	local function effectRow(
		id: string,
		slot: string,
		name: string,
		rarity: string,
		set: string?
	): any
		return { Id = id, Slot = slot, Name = name, Rarity = rarity, Set = set }
	end
	local SLICE11_FX: { { Id: string, Slot: string, Name: string, Rarity: string, Set: string? } } =
		{
			effectRow("Trail_Bubbles", "DropTrail", "Soap Bubbles", "Common"),
			effectRow("Trail_Snow", "DropTrail", "Snow Flurry", "Uncommon", "Frost"),
			effectRow("Trail_Petals", "DropTrail", "Blossom", "Rare"),
			effectRow("Trail_Starlight", "DropTrail", "Starlight", "Epic", "Star"),
			effectRow("Trail_Storm", "DropTrail", "Storm", "Legendary", "Storm"),
			effectRow("KillFx_Poof", "KillFx", "Poof", "Common"),
			effectRow("KillFx_Confetti", "KillFx", "Confetti Pop", "Uncommon"),
			effectRow("KillFx_Leaves", "KillFx", "Leaf Pile", "Rare", "Autumn"),
			effectRow("KillFx_Pumpkin", "KillFx", "Pumpkin Pop", "Epic", "Autumn"),
			effectRow("KillFx_Thunder", "KillFx", "Thunderclap", "Legendary", "Storm"),
			effectRow("KillFx_Star", "KillFx", "Starburst", "Mythic", "Star"),
			effectRow("Aura_Fireflies", "Aura", "Fireflies", "Uncommon"),
			effectRow("Aura_Leaves", "Aura", "Leaf Swirl", "Rare", "Autumn"),
			effectRow("Aura_Frost", "Aura", "Frost Ring", "Epic", "Frost"),
			effectRow("Aura_Ember", "Aura", "Hearth Glow", "Legendary", "Ember"),
			effectRow("Aura_Void", "Aura", "Void Ring", "Mythic", "Void"),
			effectRow("WinFx_Confetti", "WinFx", "Confetti Shower", "Uncommon"),
			effectRow("WinFx_Fireworks", "WinFx", "Fireworks", "Rare"),
			effectRow("WinFx_Gold", "WinFx", "Gold Rush", "Epic"),
			effectRow("WinFx_Beam", "WinFx", "Victory Beam", "Legendary"),
			effectRow("WinFx_Starfall", "WinFx", "Starfall Crown", "Mythic", "Star"),
		}
	-- The new trails' two colours (fx-manifest.json "trails"): the Locker swatch and the flat ribbon's fallback.
	local TRAIL_COLORS: { [string]: { string } } = {
		Trail_Bubbles = { "#9ED8F5", "#FFFFFF" },
		Trail_Snow = { "#DDF1FF", "#8EC9F2" },
		Trail_Petals = { "#FF9EC4", "#FFE0EC" },
		Trail_Starlight = { "#2B3A8C", "#FFE9A8" },
		Trail_Storm = { "#5FD4FF", "#E8FBFF" },
	}
	for _, fx in SLICE11_FX do
		local colors = TRAIL_COLORS[fx.Id]
		table.insert(COSMETICS, {
			Id = fx.Id,
			Slot = fx.Slot,
			Name = fx.Name,
			Rarity = fx.Rarity,
			Crates = NONE,
			InIndex = false,
			Color = if colors then hex(colors[1]) else Meta.Rarities[fx.Rarity].Color,
			Color2 = if colors then hex(colors[2]) else nil,
			Set = fx.Set,
			Fx = Theme.Fx.Cos.TemplatePrefix .. fx.Id,
		})
	end
	-- Wear id -> its effect (Mythic and Legendary hats and capes; a new one is a row here plus a template).
	local ITEM_FX: { [string]: { Fx: string, Tier: string, Name: string } } = {
		Head_FlameHalo = { Fx = "Fx_Mythic_FlameHalo", Tier = "Mythic", Name = "Ember Spiral" },
		Head_PrismHalo = { Fx = "Fx_Mythic_PrismHalo", Tier = "Mythic", Name = "Prism Rays" },
		Cape_Starfall = { Fx = "Fx_Mythic_Starfall", Tier = "Mythic", Name = "Meteor Shower" },
		Cape_Void = { Fx = "Fx_Mythic_Void", Tier = "Mythic", Name = "Starwell" },
		Head_Crown = { Fx = "Fx_Legendary_Crown", Tier = "Legendary", Name = "Gilded Gleam" },
		Head_EmberLanternCrown = {
			Fx = "Fx_Legendary_EmberLantern",
			Tier = "Legendary",
			Name = "Lantern Drift",
		},
		Cape_Phoenix = { Fx = "Fx_Legendary_Phoenix", Tier = "Legendary", Name = "Firefeathers" },
		Cape_Thunder = { Fx = "Fx_Legendary_Thunder", Tier = "Legendary", Name = "Static Crackle" },
	}
	local cosmetics: any = Meta.Cosmetics
	cosmetics.ItemFx = ITEM_FX
	Meta.Remote.Gaps.KillFx_Play = 0.5 -- at most one kill effect per killer every 0.5 s
	Meta.Remote.Gaps.WinFx_Play = 5 -- one win effect a winner a match
	local copy: any = Meta.Wardrobe.Copy
	copy.ItemFx = "%s effect: %s" -- the action bar's note for an item with an effect (WardrobeRules.ItemFxNote)
end

-- SLICE12_LOOT (roblox-architect-slice12-loot.md, The P table; Aiden 2026-11-16, asks 66-71 "Yes"): the chest pools of
-- the 37 Slice 10 and Slice 11 rows (W, G, WG above), which makes the Wood Chest 43 items (Common 12, Uncommon 13, Rare
-- 13, Epic 5) and the Gem Chest 53 (Uncommon 5, Rare 13, Epic 13, Legendary 13, Mythic 9); the 36 live rows keep
-- theirs. Only while Theme.KitArt is on (on for live servers since K3b); off, a server keeps the 21 / 25 pools, 9 Index
-- pages and no Workshop. Here too: both chests close where PolicyService restricts paid random items or has not
-- answered (Wood.PolicyBlocked, the approved reading), the seasonal chest rows (S0: none), the odds sheet's and the
-- Workshop's words, the Kill Effect, Aura and Win Effect Index pages, the Workshop and the Store_Buy gap. Every rule
-- that reads them is in Shared.LootRules.
if Theme.KitArt.Enabled then
	local POOLS: { [string]: { string } } = {
		Head_AcornCap = W,
		Head_StrawSunHat = W,
		Head_Nightcap = WG,
		Head_BoleteCap = WG,
		Head_TrapperHat = WG,
		Head_CaptainsTricorn = WG,
		Head_StargazerHat = WG,
		Head_AntlerCrown = WG,
		Head_EmberLanternCrown = G,
		Head_PrismHalo = G,
		Cape_PlaidCloak = WG,
		Cape_Thunder = G,
		Cape_Void = G,
		Cape_Patchwork = W,
		Cape_Banner = WG,
		Cape_Frost = WG,
		Trail_Bubbles = W,
		Trail_Snow = W,
		Trail_Petals = WG,
		Trail_Starlight = G,
		Trail_Storm = G,
		KillFx_Poof = W,
		KillFx_Confetti = W,
		KillFx_Leaves = WG,
		KillFx_Pumpkin = G,
		KillFx_Thunder = G,
		KillFx_Star = G,
		Aura_Fireflies = W,
		Aura_Leaves = WG,
		Aura_Frost = G,
		Aura_Ember = G,
		Aura_Void = G,
		WinFx_Confetti = W,
		WinFx_Fireworks = WG,
		WinFx_Gold = G,
		WinFx_Beam = G,
		WinFx_Starfall = G,
	}
	local named, pooled = 0, 0
	for _ in POOLS do
		named += 1
	end
	for _, row in COSMETICS do
		local pool = POOLS[row.Id]
		if pool then
			row.Crates = pool
			row.InIndex = nil
			pooled += 1
		end
	end
	if pooled ~= named then
		warn("[Loot] SLICE12_LOOT names", named, "rows but pooled", pooled)
	end

	local crates = Meta.Crates
	-- The approved reading (finding #1, Aiden 2026-11-16): this one line closes the Wood Chest too where PolicyService
	-- restricts paid random items or has not answered. Remove it to keep the Wood Chest open there.
	crates.Rows.Wood.PolicyBlocked = true
	local SEASON_PITY_KEY = "Season"
	crates.SeasonPityKey = SEASON_PITY_KEY
	-- One CrateRow per seasonal chest, with its Season (Progression.SeasonAt) and its rows' pools ({ "<Id>" }); each
	-- is added to Rows and Order, counts in Pity.Season and makes its Season<n> Index page. S0 (Aiden 2026-11-16): none
	-- in Release 2; the mechanism is built and unused.
	local SEASON_CRATES: { CrateRow } = {}
	crates.Copy = {
		OddsHeaderMore = "Chance per open · tap for every item",
		SheetTitle = "%s: every item's chance per open",
		SheetPity = "%s or better within %d opens · duplicates refund %s",
		SheetNote = "At the pity open only items of that rarity or better can come",
		WorkshopTitle = "Workshop: buy any %s item",
		WorkshopNote = "Chests are closed in your region: buy items directly",
		WorkshopButton = "Buy %s",
		Owned = "Owned",
		Closed = "This chest opens in its season",
		RewardsClaimed = "Rewards claimed",
	}

	-- The Index: Kill Effect, Aura and Win Effect pages before All (no Outfit page: option O1), then any Season pages.
	local index = Meta.Index
	local SEASON_REWARDS = { [1] = { Gems = 10 }, [2] = { Gems = 40 } }
	local SEASON_PAGE_PREFIX = "Season"
	local SEASON_PAGE_NAME = "Season %d"
	index.SeasonRewards = SEASON_REWARDS
	index.SeasonPagePrefix = SEASON_PAGE_PREFIX
	index.SeasonPageName = SEASON_PAGE_NAME
	index.Pages.KillFx = {
		Id = "KillFx",
		Name = "Kill Effect",
		Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } },
	}
	index.Pages.Aura = {
		Id = "Aura",
		Name = "Aura",
		Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } },
	}
	index.Pages.WinFx = {
		Id = "WinFx",
		Name = "Win Effect",
		Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } },
	}
	local allAt = table.find(index.Order, "All")
	if allAt then
		table.remove(index.Order, allAt)
	end
	for _, pageId in { "KillFx", "Aura", "WinFx" } do
		table.insert(index.Order, pageId)
	end
	for _, crate in SEASON_CRATES do
		crate.PityKey = SEASON_PITY_KEY
		if crate.PolicyBlocked == nil then
			crate.PolicyBlocked = crates.Rows.Wood.PolicyBlocked
		end
		crates.Rows[crate.Id] = crate
		table.insert(crates.Order, crate.Id)
		local season = crate.Season
		if season then
			local pageId = SEASON_PAGE_PREFIX .. season
			if not index.Pages[pageId] then
				index.Pages[pageId] = {
					Id = pageId,
					Name = string.format(SEASON_PAGE_NAME, season),
					Season = season,
					Rewards = SEASON_REWARDS,
				}
				table.insert(index.Order, pageId)
			end
		end
	end
	table.insert(index.Order, "All")

	-- The Workshop (decision 5): open to a player only on a known restricted answer; it sells a pooled row when every
	-- open chest holding it is closed for him. Gold if any of those chests is a Gold chest, else Gems; by rarity. Rows:
	-- per-item overrides { [id] = { Currency, Price } } (none). The weekly featured offer keeps its Store price.
	Meta.Workshop = {
		Placeholder = false,
		CurrencyOrder = { "HubGold", "Gems" },
		Prices = {
			HubGold = { Common = 500, Uncommon = 900, Rare = 1500, Epic = 3000 },
			Gems = { Uncommon = 100, Rare = 150, Epic = 300, Legendary = 400, Mythic = 500 },
		},
		Rows = {},
	}
	Meta.Remote.Gaps.Store_Buy = 1 -- one buy a second (the ClassKit_Buy precedent), the featured offer's too
	local wardrobeCopy = Meta.Wardrobe.Copy
	wardrobeCopy.WorkshopLine = "Workshop: %s" -- the dressing room's action bar for a locked row the Workshop sells
	wardrobeCopy.WorkshopButton = "Buy %s"
end

-- R2_PRICING (reports/v1/roblox-architect-pricing-pass.md, option A; Aiden 2026-11-18, P1 "A"): Release 2's Starter Pack
-- amount, on for live servers since K3b (Theme.KitArt); a Release 1 server pays 100 Gems. Desc, Gems and
-- the Creator Hub description of developer product 3727584925 must name the same number.
if Theme.KitArt.Enabled then
	local starter = Meta.Products.Packs.Starter
	starter.Gems = 120
	starter.Desc = "120 Gems, a cape and a title. One per account."
end

for _, row in COSMETICS do
	Meta.Cosmetics.Rows[row.Id] = row
	table.insert(Meta.Cosmetics.List, row)
end

for _, pack in Meta.Products.Packs do
	local id = pack.ProductId
	if type(id) == "number" and id > 0 then
		Meta.Products.ByProductId[id] = pack
	end
end

for _, key in Meta.Products.ClassKitOrder do
	local kit = Meta.Products.Packs[key]
	if kit and kit.ClassId then
		Meta.Products.ClassKitByClass[kit.ClassId] = kit
	end
end

for _, pass in Meta.Products.Passes do
	local id = pass.PassId
	if type(id) == "number" and id > 0 then
		Meta.Products.PassByPassId[id] = pass
	end
end

-- The chest cutscene's sounds and one asset per reveal stinger (buglist U2; RevealCommon keeps its row).
-- Only while its switch is on, so a live server loads and plays today's. Ids: content/assets.json.
if Theme.Cutscene.Enabled then
	local rows: { [string]: { Id: string, Volume: number, Speed: number } } = {
		ChestDrop = { Id = "rbxassetid://9113481039", Volume = 0.7, Speed = 1.0 },
		ChestRattle = { Id = "rbxassetid://9119127069", Volume = 0.55, Speed = 1.1 },
		LockPop = { Id = "rbxassetid://9113808387", Volume = 0.6, Speed = 1.2 },
		LidBurst = { Id = "rbxassetid://9126240449", Volume = 0.55, Speed = 1.25 },
		ItemRise = { Id = "rbxassetid://9120715547", Volume = 0.5, Speed = 1.0 },
		RevealUncommon = { Id = "rbxassetid://1841391669", Volume = 0.5, Speed = 1.0 },
		RevealRare = { Id = "rbxassetid://1837739099", Volume = 0.55, Speed = 1.0 },
		RevealEpic = { Id = "rbxassetid://1837952872", Volume = 0.6, Speed = 1.0 },
		RevealLegendary = { Id = "rbxassetid://9045752363", Volume = 0.65, Speed = 1.0 },
		RevealMythic = { Id = "rbxassetid://9042409054", Volume = 0.7, Speed = 1.0 },
	}
	for key, row in rows do
		Meta.Audio[key] = row
	end
end

-- Slice 5, the world (ui/CONTRACT-polish.md, "Slice 5: world"). Only while the polish switch is on, so a live server
-- has neither the dusk preset nor any of these rows. Sky ids: art/uploaded-world.json, content/assets.json.
if Theme.Polish.Enabled then
	local SKY = "rbxassetid://"
	local SPARKLES = "rbxasset://textures/particles/sparkles_main.dds"
	-- Showpieces.AnswerSound is the cutscene's rattle: a row here too, so the knock is heard without Theme.Cutscene.
	local audio = Meta.Audio :: any
	audio.ChestRattle = audio.ChestRattle
		or { Id = "rbxassetid://9119127069", Volume = 0.55, Speed = 1.1 }
	-- Only Controllers.HubLighting applies this, on the client. The server keeps applying LightPreset, as today.
	-- Latitude 65 at 17:00 puts the sun 11 degrees up, behind the spawn and to its left as you face the portal, so
	-- PLAY's face (+Z) takes it at 49 degrees, not from behind (slice 5 report). The designer's 17.6 at 35 gave 6 degrees.
	(Meta.Hub.LightPresets :: any).AutumnDusk = {
		ClockTime = 17,
		Brightness = 1.3,
		Ambient = hex("#5B5866"),
		OutdoorAmbient = hex("#7F8096"),
		ColorShift_Top = hex("#FFAA6A"),
		EnvironmentDiffuseScale = 0.7,
		ShadowSoftness = 0.18,
		Atmosphere = {
			Density = 0.42,
			Offset = 0.35,
			Color = hex("#EDB088"),
			Decay = hex("#7A7FA0"),
			Haze = 2.4,
			Glare = 0.45,
		},
		PostFx = {
			Lighting = {
				GlobalShadows = true,
				EnvironmentSpecularScale = 0.4,
				ExposureCompensation = 0.1,
				GeographicLatitude = 65,
			},
			Bloom = { Intensity = 0.5, Size = 28, Threshold = 1.2 },
			Grade = {
				Brightness = 0,
				Contrast = 0.12,
				Saturation = 0.08,
				TintColor = hex("#FFE9D6"),
			},
			SunRays = { Intensity = 0.07, Spread = 0.6 },
			Sky = {
				SunAngularSize = 18,
				MoonAngularSize = 9,
				StarCount = 600,
				CelestialBodiesShown = true,
				SkyboxBk = SKY .. "70958784280588",
				SkyboxDn = SKY .. "136510372011617",
				SkyboxFt = SKY .. "71649401244541",
				SkyboxLf = SKY .. "105293009806027",
				SkyboxRt = SKY .. "131799762168050",
				SkyboxUp = SKY .. "115984404980015",
			},
			Clouds = { Cover = 0.48, Density = 0.3, Color = hex("#F2C4A2") },
		},
	}
	-- The town's day (architecture-town.md section 6), applied only by Controllers.HubLighting while Workspace.Map's
	-- TownLayout is true. The noon sun at latitude 35 stands in the southern sky behind the spawn, so PLAY's +Z face is
	-- lit. The sky is the engine's own day sky (rbxasset paths, no upload) until the designer files one.
	(Meta.Hub.LightPresets :: any).SunnyDay = {
		ClockTime = 13.5,
		Brightness = 2.2,
		Ambient = hex("#7C808A"),
		OutdoorAmbient = hex("#A3ABB5"),
		ColorShift_Top = hex("#FFF1D6"),
		EnvironmentDiffuseScale = 0.9,
		ShadowSoftness = 0.15,
		Atmosphere = {
			Density = 0.26,
			Offset = 0.2,
			Color = hex("#C9DDF0"),
			Decay = hex("#92B4D6"),
			Haze = 0.8,
			Glare = 0.1,
		},
		PostFx = {
			Lighting = {
				GlobalShadows = true,
				EnvironmentSpecularScale = 0.5,
				ExposureCompensation = 0,
				GeographicLatitude = 35,
			},
			Bloom = { Intensity = 0.3, Size = 24, Threshold = 1.8 },
			Grade = {
				Brightness = 0.02,
				Contrast = 0.08,
				Saturation = 0.12,
				TintColor = hex("#FFFFFF"),
			},
			SunRays = { Intensity = 0.03, Spread = 0.5 },
			Sky = {
				SunAngularSize = 21,
				MoonAngularSize = 11,
				StarCount = 0,
				CelestialBodiesShown = true,
				SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex",
				SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex",
				SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex",
				SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex",
				SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex",
				SkyboxUp = "rbxasset://textures/sky/sky512_up.tex",
			},
			Clouds = { Cover = 0.55, Density = 0.45, Color = hex("#FFFFFF") },
		},
	}
	Meta.Hub.World = {
		-- Controllers.HubLighting: the preset each state shows on this client.
		Lighting = {
			Hub = "AutumnDusk", -- Mode nil
			HubTown = "SunnyDay", -- Mode nil while Workspace.Map.TownLayout is true (the town)
			Match = "BrightNoon", -- any Mode, Training's included
			Cutscene = "GoldenHour", -- while the cutscene attribute is true: the Vault was tuned for it
			TweenSeconds = 0.6, -- a Mode change; the cutscene's two swaps are instant, under its wipe and its cut back
			DiscreteAt = 0.5, -- share of a tween where true/false rows and the sky faces switch
			EasingStyle = Enum.EasingStyle.Sine,
			EasingDirection = Enum.EasingDirection.InOut,
			ServerWaitSeconds = 10, -- past this, the server's VW_* instances came late: a warning, the wait goes on
		},
		-- The kit's PointLights, Enabled false as filed; Controllers.HubLighting is their one writer.
		Glow = {
			Name = "Glow",
			-- By the glowing mesh's name. LowEnd: still on on the low-end path. Wobble: a flame's flicker.
			Lights = {
				Building_Timber_A_Pane = { LowEnd = false, Wobble = false },
				Lantern_Post_A_Pane = { LowEnd = false, Wobble = false },
				Lantern_Hanging_A_Pane = { LowEnd = false, Wobble = false },
				Brazier_A_Coals = { LowEnd = true, Wobble = true },
				Candle_Cluster_Pane = { LowEnd = false, Wobble = true }, -- the library's candles: a light only
				Forge_Hearth_Embers = { LowEnd = true, Wobble = true }, -- the forge's light, at its coals
				Chandelier_Iron_Pane = { LowEnd = true, Wobble = true }, -- the town rooms' main light, still on at a low saved graphics level
				Sconce_Candle_Pane = { LowEnd = false, Wobble = true }, -- the rooms' wall candles
				Vault_Well_Light = { LowEnd = false, Wobble = false }, -- the Vault's ceiling well, over its light shaft
			} :: { [string]: { LowEnd: boolean, Wobble: boolean } },
			EvalSeconds = 1, -- how often the low-end setting is read again
			Wobble = {
				Share = 0.08, -- of the light's filed Brightness, at most, either way
				-- Weights add to 1, and nothing is faster than 1.5 a second (well under 3 flashes a second).
				Waves = { { Hz = 1.5, Weight = 0.6 }, { Hz = 0.9, Weight = 0.4 } } :: { { Hz: number, Weight: number } },
				StepSeconds = 1 / 15, -- how often a light's Brightness is written
				Range = 120, -- studs from the camera; further lights hold their filed Brightness
				PhasePerStud = 0.37, -- so two braziers never flicker as one
			},
		},
		-- Services.HubDress: the finished zones and what of the old map they keep.
		Dress = {
			Zones = {
				"Plaza",
				"LockerBooth",
				"SpawnPad",
				"Spine",
				"Walkways",
				"LeaderboardRow",
				"ClassesHall",
				"IndexLibrary",
				"Garden",
				"ShopStall",
				"UpgradesStall",
				"CrateStage",
				"TrainingYard",
				"HubIsland",
				"Decor",
			} :: { string },
			Source = "MapV2", -- ServerStorage.MapV2.<Zone>, built by world-builder; never tagged
			MapName = "Map",
			KeepAttribute = "Keep", -- world-builder's: true keeps that instance and everything in it
			KeepAttributes = { "Station", "Board", "NpcName", "Role", "Facing", "TrainingDummy" } :: { string },
			KeepNames = {
				PortalFace = true,
				SpawnLocation = true,
				Beam = true,
				Coals = true,
				Bays = true,
				Pedestal = true,
				Plate = true,
				Screen = true,
				Statue = true,
				BoardGui = true,
			} :: { [string]: boolean },
			KeepPatterns = { "PromptAnchor$", "^Board_", "^Bay_" } :: { string },
			KeepClasses = { SpawnLocation = true } :: { [string]: boolean },
			KeepHolders = { ProximityPrompt = true, ClickDetector = true } :: { [string]: boolean },
			-- Walkable slabs: CanCollide, this thin and this wide, with a top this near the zone's lowest slab top.
			Floor = { MaxThickness = 1, MinSide = 4, Band = 0.5 },
			-- A MapV2 zone holding one of these (or a tag, a keep attribute, a keep name or a loose part) is refused whole.
			RefuseClasses = {
				"LuaSourceContainer",
				"ProximityPrompt",
				"ClickDetector", -- a DragDetector is one too
				"SpawnLocation",
				"Seat",
				"VehicleSeat",
				"BackpackItem", -- a Tool lying in Workspace is picked up by touch
			} :: { string },
			RefuseUnanchored = true, -- every MapV2 part must be Anchored
		},
		-- Controllers.HubWorldFx: the designer's effects spec. Hub only; LowEnd* values on the low-end path.
		Effects = {
			ParticleCap = 250, -- expected live particles (Rate times mean Lifetime), hub-wide
			Range = 160, -- studs from the camera
			EvalSeconds = 0.5,
			Fire = {
				Attachment = "Fire", -- under a part named in Parents, as WorldKit files it
				-- By the kit mesh the Attachment sits under: its emitter rows (keys of this table), and whether the
				-- Attachment gets Config.Audio.World.FireTag, so AudioWorld gives it an AmbFire loop.
				Parents = {
					Brazier_A = { Emitters = { "Flame", "Embers" }, Tag = true },
					-- No tag: the hearth stands on the old map's kept Forge.Coals, 0.75 under its Fire, and
					-- Config.Audio.World.FireSeeds already gives those coals the forge's one AmbFire loop.
					Forge_Hearth = { Emitters = { "ForgeFlame", "ForgeEmbers" }, Tag = false },
				} :: { [string]: { Emitters: { string }, Tag: boolean } },
				Flame = {
					Name = "BrazierFlame",
					Texture = "rbxasset://textures/particles/fire_main.dds",
					Rate = 18,
					LowEndRate = 9,
					Lifetime = { 0.5, 0.9 },
					Speed = { 3, 5 },
					Spread = 8,
					Size = { { 0, 1.4 }, { 1, 0.2 } },
					Transparency = { { 0, 0.15 }, { 1, 1 } },
					Color = {
						{ 0, hex("#FFD27A") },
						{ 0.5, hex("#FF7A2A") },
						{ 1, hex("#7A2A10") },
					},
					LightEmission = 1,
					LightInfluence = 0,
					ZOffset = 0.5,
				},
				Embers = {
					Name = "Embers",
					Texture = SPARKLES,
					Rate = 4,
					LowEndRate = 2,
					Lifetime = { 2, 3.5 },
					Speed = { 2, 4 },
					Spread = 25,
					Size = { { 0, 0.12 }, { 1, 0.05 } },
					Transparency = { { 0, 0 }, { 1, 1 } },
					Color = { { 0, hex("#FFB04A") }, { 1, hex("#FFB04A") } },
					LightEmission = 1,
					LightInfluence = 0,
					Drag = 1.2,
					Acceleration = Vector3.new(0.3, 0.8, 0),
				},
				-- The forge's open hearth (Forge_Hearth): a 5.3-square pocket, open between its pillars up to 3.65 over
				-- Fire, then an iron hood narrowing from 4.2 to 1.2 out across the next 2.1, then a 2-wide chimney.
				-- Lower and wider than a brazier's and kept under the hood: a flame goes at most Speed[2] x
				-- Lifetime[2] = 4 from Fire, 2.3 out at 3.3 up at Spread 35; an ember stops by 4.2 up, 0.9 out.
				ForgeFlame = {
					Name = "ForgeFlame",
					Texture = "rbxasset://textures/particles/fire_main.dds",
					Rate = 24,
					LowEndRate = 12,
					Lifetime = { 0.6, 1 },
					Speed = { 2.5, 4 }, -- the designer's 6 reaches past the hood's slope at Spread 35
					Spread = 35,
					Size = { { 0, 1.8 }, { 1, 0.3 } },
					Transparency = { { 0, 0.15 }, { 1, 1 } },
					Color = {
						{ 0, hex("#FFD27A") },
						{ 0.5, hex("#FF7A2A") },
						{ 1, hex("#7A2A10") },
					},
					LightEmission = 1,
					LightInfluence = 0,
					ZOffset = 0.5,
				},
				ForgeEmbers = {
					Name = "ForgeEmbers",
					Texture = SPARKLES,
					Rate = 6,
					LowEndRate = 3,
					Lifetime = { 2, 3.5 },
					Speed = { 1.5, 3 }, -- the designer's 3 to 5 at Spread 30 and a sideways drift leave the hood
					Spread = 15,
					Size = { { 0, 0.14 }, { 1, 0.05 } },
					Transparency = { { 0, 0 }, { 1, 1 } },
					Color = { { 0, hex("#FFB04A") }, { 1, hex("#FFB04A") } },
					LightEmission = 1,
					LightInfluence = 0,
					Drag = 1.2,
					Acceleration = Vector3.new(0, 0.8, 0), -- up the chimney
				},
			},
			GroundFog = {
				Anchor = "FxAnchor_GroundFog", -- a part (fog fills it) or an Attachment, about 1 stud up
				MaxEmitters = 8,
				LowEndEmitters = 0,
				-- Alive from this time of day on this client: the slice 5 dusk (17) keeps it, the town's noon has none.
				FromClockTime = 16.5,
				Emitter = {
					Name = "GroundFog",
					Texture = "rbxasset://textures/particles/smoke_main.dds",
					Rate = 0.5,
					Lifetime = { 10, 14 },
					Speed = { 0.3, 0.3 },
					Spread = 0,
					Size = { { 0, 14 }, { 1, 20 } },
					Transparency = { { 0, 1 }, { 0.15, 0.86 }, { 1, 1 } },
					Color = { { 0, hex("#E8C4A8") }, { 1, hex("#E8C4A8") } },
					LightEmission = 0,
					LightInfluence = 1,
					Orientation = Enum.ParticleOrientation.VelocityPerpendicular, -- flat sheets
				},
			},
			Fireflies = {
				Anchor = "FxAnchor_Fireflies", -- a part (they fill it) or an Attachment, near trees and the garden
				MaxEmitters = 4,
				LowEndEmitters = 2,
				-- Alive from this time of day on this client: the hub's dusk itself, so retuning dusk moves both.
				FromClockTime = (Meta.Hub.LightPresets :: any).AutumnDusk.ClockTime,
				Emitter = {
					Name = "Fireflies",
					Texture = SPARKLES,
					Rate = 1.2,
					LowEndRate = 0.6,
					Lifetime = { 5, 8 },
					Speed = { 0.6, 0.6 },
					Spread = 180,
					Size = { { 0, 0.18 }, { 1, 0.18 } },
					Transparency = { { 0, 1 }, { 0.15, 0 }, { 0.85, 0 }, { 1, 1 } },
					Color = { { 0, hex("#FFE48A") }, { 1, hex("#FFE48A") } },
					LightEmission = 1,
					LightInfluence = 0,
					RotSpeed = { -40, 40 },
					Drag = 0.6,
					Acceleration = Vector3.new(0, 0.1, 0),
				},
			},
			Banner = {
				Pattern = "^Banner_.+_Cloth$", -- a part, with the Attachment named Hinge
				Hinge = "Hinge",
				Degrees = 4, -- either way, about the hinge's own X
				Hz = 0.35,
				PhasePerStud = 0.37,
				Range = 80,
				Max = 12,
			},
			-- The Vault's room (architecture-vault.md section 4): an Attachment or a part whose name matches an Anchors
			-- pattern gets that row's emitters; the first pattern that matches wins, and a part anchor fills its box.
			-- Only within Range of the camera, so from the plaza or the Forge door they cost nothing; under the same
			-- ParticleCap, and none on the low-end path.
			Points = {
				Range = 45, -- studs from the camera
				MaxSources = 24,
				LowEndSources = 0,
				Anchors = {
					{ Pattern = "^FxGlint_", Emitters = { "Glint" } }, -- the chests' trim, the spills, the gold piles
					{ Pattern = "^FxMotes_Wood$", Emitters = { "MotesWood" } }, -- each lid's seam
					{ Pattern = "^FxMotes_Gem$", Emitters = { "MotesGem" } },
					{ Pattern = "^FxAnchor_WellDust$", Emitters = { "WellDust" } }, -- a part: the dust fills the shaft
				} :: { { Pattern: string, Emitters: { string } } },
				-- A star now and then at a random point, never in step: about 3.3 a second room-wide from 13 anchors.
				Glint = {
					Name = "VaultGlint",
					Texture = SPARKLES,
					Rate = 0.25,
					LowEndRate = 0,
					Lifetime = { 0.45, 0.65 },
					Speed = { 0, 0 },
					Spread = 0,
					Size = { { 0, 0 }, { 0.35, 0.7 }, { 1, 0 } },
					Transparency = { { 0, 0 }, { 1, 0 } },
					Color = { { 0, hex("#FFF6D8") }, { 1, hex("#FFF6D8") } },
					LightEmission = 1,
					LightInfluence = 0,
					ZOffset = 0.4,
					RotSpeed = { -90, 90 },
				},
				MotesWood = {
					Name = "VaultMotesWood",
					Texture = SPARKLES,
					Rate = 1.5,
					LowEndRate = 0,
					Lifetime = { 1.6, 2.4 },
					Speed = { 0.3, 0.6 },
					Spread = 30,
					Size = { { 0, 0.1 }, { 1, 0.04 } },
					Transparency = { { 0, 1 }, { 0.2, 0.1 }, { 1, 1 } },
					Color = { { 0, hex("#FFD27A") }, { 1, hex("#FFB04A") } },
					LightEmission = 1,
					LightInfluence = 0,
					Drag = 0.8,
					Acceleration = Vector3.new(0, 0.25, 0),
				},
				MotesGem = {
					Name = "VaultMotesGem",
					Texture = SPARKLES,
					Rate = 2.5,
					LowEndRate = 0,
					Lifetime = { 1.6, 2.4 },
					Speed = { 0.3, 0.6 },
					Spread = 30,
					Size = { { 0, 0.1 }, { 1, 0.04 } },
					Transparency = { { 0, 1 }, { 0.2, 0.1 }, { 1, 1 } },
					Color = { { 0, hex("#F0B8FF") }, { 1, hex("#9F6BFF") } },
					LightEmission = 1,
					LightInfluence = 0,
					Drag = 0.8,
					Acceleration = Vector3.new(0, 0.25, 0),
				},
				WellDust = {
					Name = "VaultWellDust",
					Texture = SPARKLES,
					Rate = 3,
					LowEndRate = 0,
					Lifetime = { 6, 9 },
					Speed = { 0.1, 0.3 },
					Spread = 180,
					Size = { { 0, 0.07 }, { 1, 0.07 } },
					Transparency = { { 0, 1 }, { 0.2, 0.45 }, { 0.8, 0.45 }, { 1, 1 } },
					Color = { { 0, hex("#FFF1D6") }, { 1, hex("#FFF1D6") } },
					LightEmission = 0.5,
					LightInfluence = 0.5,
					Drag = 1,
					Acceleration = Vector3.new(0, -0.02, 0),
				},
			},
		},
		-- Controllers.ModeStatues: world-builder's mode statues get their label and prompt on this client.
		Statues = {
			ModelPrefix = "ModeStatue_", -- a kit Model named this plus one of ModeIds, anywhere under the map
			ModeIds = { "BedWars", "SkyWars", "Duels", "TNTRun", "Spleef", "MurderMystery" } :: { string },
			LabelPoint = "LabelPoint", -- Attachments on the statue's PrimaryPart
			PromptPoint = "PromptPoint",
			Label = {
				Name = "ModeStatueLabel",
				Width = 320, -- px: MURDER MYSTERY at TitleSize is 248, the longest status line at StatusSize 302
				-- px, fixed: a TextScaled billboard label written while off screen can stay blank
				TitleSize = 30,
				StatusSize = 20,
				PlayersSize = 20,
				LinePadding = 6, -- px under each line, room for its outline
				SizeOffset = Vector2.new(0, 0.5), -- its bottom edge on LabelPoint
				MaxDistance = 70, -- studs: hidden beyond
				-- studs, while Workspace.Map.TownLayout is true: from the spawn only the nearest pair shows (T49)
				TownMaxDistance = 55,
				LightInfluence = 0, -- full white at dusk, as the map's signs
				-- While UIKit.IsPhone(): one compact label, the nearest within MaxDistance of the camera, no Players line
				-- (the mode picker shows it). Title 22 + Status 14 + 2 x LinePadding = 48 px tall.
				Phone = {
					-- px: MURDER MYSTERY at 22 is 184; "Finding players 10:59 · starting in 10s" at 14 is 216
					Width = 232,
					TitleSize = 22,
					StatusSize = 14,
					MaxDistance = 45, -- studs, camera to LabelPoint
					CheckSeconds = 0.25, -- how often the nearest is chosen again
					SwitchStuds = 4, -- another label takes over only when it is this much nearer
				},
			},
			-- The hub's station prompts as saved in the map: E or ButtonX, no hold, 10 studs, no line of sight.
			Prompt = {
				Name = "ModeStatuePrompt",
				JoinText = "Join queue",
				LeaveText = "Leave queue", -- the mode picker's own button
				Key = Enum.KeyCode.E,
				GamepadKey = Enum.KeyCode.ButtonX,
				HoldSeconds = 0,
				Range = 10,
				LineOfSight = false,
				Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
			},
			-- A mode card's own words (MetaUI renderers.ModePicker): change both or neither.
			Words = {
				Finding = "Finding players %d:%02d", -- this player's queue: minutes and seconds waited
				InQueue = "%d in queue", -- Queued: the queue's real players plus its promised [BOT] seats
				Empty = "Bots fill in",
				Countdown = " · starting in %ds",
				Players = "%d-%d · %d playing", -- Min, Max, Playing
			},
		},
		-- Bots.HubWalks for Brains.Hub: a hub bot walks a straight line between two HubWaypoint parts, so it takes only
		-- a walk that no solid of the map stands on, swept as a box this wide from StepHeight to Height over the floor.
		HubWalks = {
			WaypointTag = "HubWaypoint",
			Width = 2, -- studs: a bot's shoulders
			FloorBelow = 0.5, -- a waypoint stands this far over the floor it marks
			StepHeight = 0.5, -- a ledge this low is walked over (a slab's edge on the grass)
			Height = 6, -- over the floor: a bot's head, with room
			ResyncStuds = 3, -- a bot pushed further than this off its walk chooses again from where it stands
			-- A hub walk counts as stuck only past its own time: Bots.MoveTimeoutSeconds is a match's 4 s, and at
			-- HubBots.WalkSpeed a walk longer than about 40 studs takes more than that.
			WalkTimeFactor = 1.5, -- times the walk's length over HubBots.WalkSpeed
			WalkTimeSlack = 2, -- seconds more, for the start and a jump
			-- studs, the town only (Workspace.Map's Layout attribute): a longer pair is shut untested. Its longest
			-- intended walk is 80; testing all 1,830 pairs took 90 ms a rebuild (2026-11-06). The slice 5 hub tests all.
			MaxWalk = 90,
		},
		-- Controllers.InteriorFade, the town only: a room's roof fades while you stand in it, and the zoom stays inside.
		-- Every value is this client's LocalTransparencyModifier; Interior and Collision never fade.
		InteriorFade = {
			Zones = {
				"IndexLibrary",
				"ClassesHall",
				"LockerBooth",
				"ShopStall",
				"UpgradesStall",
				"CrateStage",
			} :: { string }, -- each found as Workspace.Map.<Zone>.<BuildingName>
			BuildingName = "Building",
			VolumeName = "InteriorVolume", -- the room's box: inside means the character's root is in it
			WallsName = "Walls",
			CeilingName = "Ceiling",
			UpperName = "Upper",
			FadeSeconds = 0.25, -- from 0 to a row's value, or back
			UpperTransparency = 1, -- every part under Upper, while you are inside
			CeilingTransparency = 1, -- only while the camera is over the volume's top less CeilingCameraMargin
			CeilingCameraMargin = 1,
			WallTransparency = 0.8, -- a Walls part whose box meets the camera-to-head segment
			CheckSeconds = 0.1, -- how often the room and the walls are worked out
			HeadHeight = 1.5, -- studs over the root: the segment's far end
			SegmentRadius = 0.5, -- studs: the segment is this thick
		},
		-- Controllers.HubShowpieces, the town only (architecture-vault.md section 3): the Vault's display chests breathe,
		-- notice the Chests prompt and answer this player's own press of it. Display only, on this client: nothing here
		-- reads a wallet, a price, the odds or a roll. A Workspace.Map Model named a key of Models is a showpiece, so a
		-- new one is a row.
		Showpieces = {
			Station = "Crates", -- the StationPrompt whose part's Station attribute is this
			IdleRange = 60, -- studs from the camera to a model's pivot: lit and breathing seen through the door
			EvalSeconds = 0.25, -- how often range, the low-end path, reduced motion and the policy are read again
			BindGraceSeconds = 2, -- a model still missing a part this long after it came is warned about, once
			NearInSeconds = 0.35, -- the prompt shown: the lid eases up to its NearDegrees
			NearOutSeconds = 0.6, -- and back when it hides
			AnswerCooldownSeconds = 1.2, -- one answer per press
			-- The knock: from where the lid is to PeakDegrees, down to DipDegrees, then back into its breath.
			Answer = { PeakSeconds = 0.12, DipSeconds = 0.2, DipDegrees = 6, SettleSeconds = 0.23 },
			Easing = {
				NearIn = { Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.Out },
				NearOut = { Style = Enum.EasingStyle.Sine, Direction = Enum.EasingDirection.InOut },
				Peak = { Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.Out },
				Dip = { Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.In },
				Settle = { Style = Enum.EasingStyle.Sine, Direction = Enum.EasingDirection.InOut },
			} :: { [string]: { Style: Enum.EasingStyle, Direction: Enum.EasingDirection } },
			AnswerSound = "ChestRattle", -- a Meta.Audio row (the cutscene's); "" for none
			ReducedRestDegrees = 2, -- reduced motion: the lid still, its light seam showing
			WriteDegrees = 0.01, -- a lid or crest that moved less than this is not written
			WriteValue = 0.005, -- nor a pane or a light that changed less than this
			-- The cutscene chests' contract names: parts of the Model, and Hinge and Mouth Attachments on Body. Spill is the
			-- PointLight in Spill_Pane: not named Glow, so HubLighting never binds it.
			Parts = {
				Body = "Body",
				Lid = "Lid",
				Crest = "Crest",
				Pane = "Spill_Pane",
				Light = "Spill",
				Hinge = "Hinge",
				Mouth = "Mouth",
			},
			-- Angles are the lid's about its Hinge's X, in degrees; 0 is shut. Spill: the pane's Transparency and the light's
			-- Brightness follow the angle, from closed at 0 to open at FullAtDegrees. A crate row whose PaidRandom is true
			-- greets (Near, Answer) only a player whose PaidRandomAllowed is true.
			Models = {
				Chest_Vault_Wood = {
					CrateId = "Wood",
					BreathDegrees = 3,
					BreathSeconds = 3.2,
					PhaseSeconds = 0,
					NearDegrees = 8,
					PeakDegrees = 15,
					DelaySeconds = 0,
					Spill = {
						PaneClosed = 0.75,
						PaneOpen = 0.1,
						LightMin = 0.1,
						LightMax = 0.9,
						FullAtDegrees = 15,
						Color = hex("#FFC66B"),
					},
					Puff = {
						Count = 10,
						Name = "ShowpiecePuff",
						Texture = SPARKLES,
						Rate = 0,
						Lifetime = { 0.6, 0.9 },
						Speed = { 3, 5 },
						Spread = 35,
						Size = { { 0, 0.25 }, { 1, 0 } },
						Transparency = { { 0, 0 }, { 1, 0.4 } },
						Color = { { 0, hex("#FFD27A") }, { 1, hex("#FFD27A") } },
						LightEmission = 1,
						LightInfluence = 0,
						Drag = 1.5,
						Acceleration = Vector3.new(0, -6, 0),
					},
				},
				Chest_Vault_Gem = {
					CrateId = "Gem",
					BreathDegrees = 3.5,
					BreathSeconds = 3.8,
					PhaseSeconds = 1.3, -- so the two never breathe in step
					NearDegrees = 9,
					PeakDegrees = 15,
					DelaySeconds = 0.08, -- it knocks just after the Wood
					Spill = {
						PaneClosed = 0.75,
						PaneOpen = 0.1,
						LightMin = 0.1,
						LightMax = 1,
						FullAtDegrees = 15,
						Color = hex("#C98BFF"),
					},
					-- The crystal turns about its own Y once a TurnSeconds and bobs BobStuds over BobSeconds, riding the lid.
					Crest = { TurnSeconds = 10, BobStuds = 0.06, BobSeconds = 2.4 },
					Puff = {
						Count = 12,
						Name = "ShowpiecePuff",
						Texture = SPARKLES,
						Rate = 0,
						Lifetime = { 0.6, 0.9 },
						Speed = { 3, 5 },
						Spread = 35,
						Size = { { 0, 0.25 }, { 1, 0 } },
						Transparency = { { 0, 0 }, { 1, 0.4 } },
						Color = { { 0, hex("#E59BFF") }, { 1, hex("#E59BFF") } },
						LightEmission = 1,
						LightInfluence = 0,
						Drag = 1.5,
						Acceleration = Vector3.new(0, -6, 0),
					},
				},
			} :: { [string]: { [string]: any } },
		},
		-- Services.HubDress, the town (architecture-town.md section 4): all or nothing at boot. Any failing check leaves
		-- one warning and today's slice 5 hub from Dress. Paths are dot paths under Workspace.Map.
		Layout = {
			Enabled = true, -- false: the slice 5 hub exactly as today (MapV2, nothing moves)
			Source = "MapTown", -- ServerStorage.MapTown.<Zone>, world-builder's, final coordinates, MapV2's rules
			AppliedAttribute = "TownLayout", -- on Workspace.Map; HubDress is the one writer
			Zones = {
				"HubIsland",
				"Walkways",
				"Spine",
				"SpawnPad",
				"Plaza",
				"ArenaPortal",
				"LeaderboardRow",
				"ClassesHall",
				"IndexLibrary",
				"LockerBooth",
				"ShopStall",
				"UpgradesStall",
				"CrateStage",
				"TrainingYard",
				"Garden",
				"Decor",
			} :: { string },
			WaypointTemplate = "HubWaypoints.Waypoint_01", -- each Add is a clone, HubWaypoint tag and all
			Spawn = { Point = Vector3.new(0, 207.5, 76), Spread = 4, Look = Vector3.new(0, 0, -1) },
			TrainingGate = {
				Position = Vector3.new(115, 201.5, -123),
				Facing = Vector3.new(-1, 0, 0),
			},
			ProbePlaza = Vector3.new(0, 0, 12), -- TrainingProbe: stand 6 studs from each anchor toward this
			ShadowLights = { Prefix = "Chandelier", PerBuilding = 2 }, -- C43: interior lights allowed shadows
			-- Destroyed first. The 17 old floors, and every stepped roof slab of the old stalls: with the floors gone
			-- each is the lowest slab left in its zone, so HubDress's Floors rule would keep it (Studio, 2026-11-06).
			Drops = {
				"SpawnPad.PadFloor",
				"Plaza.PlazaFloor",
				"Spine.SpineFloor",
				"Walkways.West",
				"Walkways.East",
				"Walkways.SouthWest",
				"Walkways.SouthEast",
				"LeaderboardRow.RowFloor",
				"ClassesHall.HallFloor",
				"IndexLibrary.LibraryFloor",
				"LockerBooth.LockerFloor",
				"ShopStall.ShopFloor",
				"UpgradesStall.UpgradesFloor",
				"CrateStage.CrateFloor",
				"TrainingYard.YardFloor",
				"ArenaPortal.PlinthL",
				"ArenaPortal.PlinthR",
				"ClassesHall.Roof_1",
				"ClassesHall.Roof_2",
				"ClassesHall.Roof_3",
				"ClassesHall.Roof_4",
				"ClassesHall.Roof_5",
				"IndexLibrary.Roof_1",
				"IndexLibrary.Roof_2",
				"IndexLibrary.Roof_3",
				"LockerBooth.Roof_1",
				"LockerBooth.Roof_2",
				"ShopStall.Roof_1",
				"ShopStall.Roof_2",
				"UpgradesStall.Roof_1",
				"UpgradesStall.Roof_2",
			} :: { string },
			-- A Part row sets Size, then CFrame (absolute), then each attribute. A group row (a Folder or a Model)
			-- moves every part under it by Offset; with Yaw (Models only) it pivots the Model about its own pivot.
			Moves = {
				-- Island
				{
					Path = "HubIsland.GrassTop",
					CFrame = CFrame.new(0, 200, 0),
					Size = Vector3.new(320, 2, 290),
				},
				{
					Path = "HubIsland.EdgeWall_N",
					CFrame = CFrame.new(0, 221, -145.5),
					Size = Vector3.new(322, 40, 1),
				},
				{
					Path = "HubIsland.EdgeWall_S",
					CFrame = CFrame.new(0, 221, 145.5),
					Size = Vector3.new(322, 40, 1),
				},
				{
					Path = "HubIsland.EdgeWall_E",
					CFrame = CFrame.new(160.5, 221, 0),
					Size = Vector3.new(1, 40, 292),
				},
				{
					Path = "HubIsland.EdgeWall_W",
					CFrame = CFrame.new(-160.5, 221, 0),
					Size = Vector3.new(1, 40, 292),
				},
				-- Spawn and portal
				{ Path = "SpawnPad.SpawnLocation", CFrame = CFrame.new(0, 207.6, 76) },
				{
					Path = "ArenaPortal.PortalFace",
					CFrame = CFrame.new(0, 216, -74),
					Size = Vector3.new(16, 26, 0.5),
				},
				{ Path = "ArenaPortal.PromptAnchor", CFrame = CFrame.new(0, 204.5, -66) },
				-- Stations (Facing attributes unchanged: west +X, east -X)
				{ Path = "IndexLibrary.PromptAnchor", CFrame = CFrame.new(-77, 203, -55) },
				{ Path = "ClassesHall.EntrancePromptAnchor", CFrame = CFrame.new(-72, 203, 12) },
				{ Path = "LockerBooth.NpcSpot", CFrame = CFrame.new(-86, 201.6, 79) },
				{ Path = "LockerBooth.PromptAnchor", CFrame = CFrame.new(-77, 203, 79) },
				{ Path = "ShopStall.NpcSpot", CFrame = CFrame.new(86, 201.6, -55) },
				{ Path = "ShopStall.PromptAnchor", CFrame = CFrame.new(77, 203, -55) },
				{ Path = "UpgradesStall.NpcSpot", CFrame = CFrame.new(86, 201.6, 12) },
				{ Path = "UpgradesStall.PromptAnchor", CFrame = CFrame.new(77, 203, 12) },
				{ Path = "UpgradesStall.Forge.Coals", CFrame = CFrame.new(97, 204, 12) },
				{ Path = "CrateStage.PromptAnchor", CFrame = CFrame.new(77, 203, 79) },
				{
					Path = "CrateStage.Beam",
					CFrame = CFrame.new(86, 231.5, 79),
					Size = Vector3.new(2, 60, 2),
				},
				-- Groups
				{ Path = "ClassesHall.Bays", Offset = Vector3.new(-22, 0, 3) },
				{ Path = "LeaderboardRow.Board_TopKills", Offset = Vector3.new(0, 0, -66) },
				{ Path = "LeaderboardRow.Board_BestStreak", Offset = Vector3.new(0, 0, -66) },
				{ Path = "LeaderboardRow.Board_FastestWin", Offset = Vector3.new(0, 0, -66) },
				-- pivot (54, 208.981, 60) -> (86, ., 73), read in Studio
				{
					Path = "CrateStage.CrateDisplay_Wood",
					Offset = Vector3.new(32, 0, 13),
					Yaw = 90,
				},
				-- pivot (62, 209.988, 60) -> (86, ., 85), read in Studio
				{ Path = "CrateStage.CrateDisplay_Gem", Offset = Vector3.new(24, 0, 25), Yaw = 90 },
				{ Path = "TrainingYard.Dummy_1", Offset = Vector3.new(40, 0, -68) },
				{ Path = "TrainingYard.Dummy_2", Offset = Vector3.new(40, 0, -68) },
				{ Path = "TrainingYard.Dummy_3", Offset = Vector3.new(40, 0, -68) },
				{ Path = "TrainingYard.Dummy_4", Offset = Vector3.new(40, 0, -68) },
				-- CameraPoints (tag CameraPoint; ZoneName and FieldOfView unchanged)
				{
					Path = "HubIsland.CameraPoint_HubIsland",
					CFrame = CFrame.new(0, 320, 250),
					Attributes = { LookAt = Vector3.new(0, 201, 0) },
				},
				{
					Path = "SpawnPad.CameraPoint_SpawnPad",
					CFrame = CFrame.new(0, 220, 96),
					Attributes = { LookAt = Vector3.new(0, 209, 40) },
				},
				{
					Path = "Plaza.CameraPoint_Plaza",
					CFrame = CFrame.new(0, 250, 92),
					Attributes = { LookAt = Vector3.new(0, 204, -10) },
				},
				{
					Path = "ArenaPortal.CameraPoint_ArenaPortal",
					CFrame = CFrame.new(0, 214, -30),
					Attributes = { LookAt = Vector3.new(0, 216, -74) },
				},
				{
					Path = "Spine.CameraPoint_Spine",
					CFrame = CFrame.new(0, 232, -58),
					Attributes = { LookAt = Vector3.new(0, 205, -112) },
				},
				{
					Path = "Walkways.CameraPoint_Walkways",
					CFrame = CFrame.new(30, 214, 112),
					Attributes = { LookAt = Vector3.new(0, 203, 124) },
				},
				{
					Path = "LeaderboardRow.CameraPoint_LeaderboardRow",
					CFrame = CFrame.new(0, 214, -96),
					Attributes = { LookAt = Vector3.new(0, 212, -134) },
				},
				{
					Path = "ClassesHall.CameraPoint_ClassesHall",
					CFrame = CFrame.new(-30, 212, 12),
					Attributes = { LookAt = Vector3.new(-62, 210, 12) },
				},
				{
					Path = "IndexLibrary.CameraPoint_IndexLibrary",
					CFrame = CFrame.new(-30, 212, -55),
					Attributes = { LookAt = Vector3.new(-62, 210, -55) },
				},
				{
					Path = "LockerBooth.CameraPoint_LockerBooth",
					CFrame = CFrame.new(-30, 216, 79),
					Attributes = { LookAt = Vector3.new(-62, 210, 79) },
				},
				{
					Path = "ShopStall.CameraPoint_ShopStall",
					CFrame = CFrame.new(30, 212, -55),
					Attributes = { LookAt = Vector3.new(62, 210, -55) },
				},
				{
					Path = "UpgradesStall.CameraPoint_UpgradesStall",
					CFrame = CFrame.new(28, 212, 12),
					Attributes = { LookAt = Vector3.new(62, 210, 12) },
				},
				{
					Path = "CrateStage.CameraPoint_CrateStage",
					CFrame = CFrame.new(30, 216, 79),
					Attributes = { LookAt = Vector3.new(62, 210, 79) },
				},
				{
					Path = "TrainingYard.CameraPoint_TrainingYard",
					CFrame = CFrame.new(60, 214, -100),
					Attributes = { LookAt = Vector3.new(100, 204, -122) },
				},
				{
					Path = "Garden.CameraPoint_Garden",
					CFrame = CFrame.new(-60, 216, -96),
					Attributes = { LookAt = Vector3.new(-100, 202, -124) },
				},
				{
					Path = "Decor.CameraPoint_Decor",
					CFrame = CFrame.new(0, 214, 141),
					Attributes = { LookAt = Vector3.new(0, 212, 60) },
				},
				-- The 12 saved waypoints
				{ Path = "HubWaypoints.Waypoint_01", CFrame = CFrame.new(0, 202, 44) },
				{ Path = "HubWaypoints.Waypoint_02", CFrame = CFrame.new(-16, 202, 20) },
				{ Path = "HubWaypoints.Waypoint_03", CFrame = CFrame.new(16, 202, 20) },
				{ Path = "HubWaypoints.Waypoint_04", CFrame = CFrame.new(-20, 202, -6) },
				{ Path = "HubWaypoints.Waypoint_05", CFrame = CFrame.new(20, 202, -6) },
				{ Path = "HubWaypoints.Waypoint_06", CFrame = CFrame.new(0, 202, -30) },
				{ Path = "HubWaypoints.Waypoint_07", CFrame = CFrame.new(-40, 202, 18) },
				{ Path = "HubWaypoints.Waypoint_08", CFrame = CFrame.new(40, 202, 18) },
				{ Path = "HubWaypoints.Waypoint_09", CFrame = CFrame.new(-40, 202, -9) },
				{ Path = "HubWaypoints.Waypoint_10", CFrame = CFrame.new(40, 202, -9) },
				{ Path = "HubWaypoints.Waypoint_11", CFrame = CFrame.new(0, 202, -52) },
				{ Path = "HubWaypoints.Waypoint_12", CFrame = CFrame.new(-48, 202, -70) },
			} :: { { [string]: any } },
			-- Clones of WaypointTemplate beside it: Waypoint_13 .. Waypoint_61, all at y 202.
			Adds = {
				{ Name = "Waypoint_13", CFrame = CFrame.new(48, 202, -70) },
				{ Name = "Waypoint_14", CFrame = CFrame.new(-54, 202, -55) },
				{ Name = "Waypoint_15", CFrame = CFrame.new(-70, 202, -55) },
				{ Name = "Waypoint_16", CFrame = CFrame.new(54, 202, -55) },
				{ Name = "Waypoint_17", CFrame = CFrame.new(70, 202, -55) },
				{ Name = "Waypoint_18", CFrame = CFrame.new(-54, 202, 12) },
				{ Name = "Waypoint_19", CFrame = CFrame.new(-68, 202, 12) },
				{ Name = "Waypoint_20", CFrame = CFrame.new(-84, 202, 0) },
				{ Name = "Waypoint_21", CFrame = CFrame.new(-84, 202, 24) },
				{ Name = "Waypoint_22", CFrame = CFrame.new(50, 202, 12) },
				{ Name = "Waypoint_23", CFrame = CFrame.new(70, 202, 12) },
				{ Name = "Waypoint_24", CFrame = CFrame.new(-54, 202, 79) },
				{ Name = "Waypoint_25", CFrame = CFrame.new(-70, 202, 79) },
				{ Name = "Waypoint_26", CFrame = CFrame.new(54, 202, 79) },
				{ Name = "Waypoint_27", CFrame = CFrame.new(70, 202, 79) },
				{ Name = "Waypoint_28", CFrame = CFrame.new(-48, 202, 56) },
				{ Name = "Waypoint_29", CFrame = CFrame.new(48, 202, 56) },
				{ Name = "Waypoint_30", CFrame = CFrame.new(-48, 202, 100) },
				{ Name = "Waypoint_31", CFrame = CFrame.new(48, 202, 100) },
				{ Name = "Waypoint_32", CFrame = CFrame.new(-30, 202, 110) },
				{ Name = "Waypoint_33", CFrame = CFrame.new(30, 202, 110) },
				{ Name = "Waypoint_34", CFrame = CFrame.new(0, 202, 110) },
				{ Name = "Waypoint_35", CFrame = CFrame.new(0, 202, 138) },
				{ Name = "Waypoint_36", CFrame = CFrame.new(-16, 202, 139) },
				{ Name = "Waypoint_37", CFrame = CFrame.new(-48, 202, -82) },
				{ Name = "Waypoint_38", CFrame = CFrame.new(-48, 202, -108) },
				{ Name = "Waypoint_39", CFrame = CFrame.new(48, 202, -82) },
				{ Name = "Waypoint_40", CFrame = CFrame.new(48, 202, -108) },
				{ Name = "Waypoint_41", CFrame = CFrame.new(0, 202, -110) },
				{ Name = "Waypoint_42", CFrame = CFrame.new(-78, 202, -108) },
				{ Name = "Waypoint_43", CFrame = CFrame.new(-124, 202, -108) },
				{ Name = "Waypoint_44", CFrame = CFrame.new(-124, 202, -138) },
				{ Name = "Waypoint_45", CFrame = CFrame.new(-78, 202, -138) },
				{ Name = "Waypoint_46", CFrame = CFrame.new(72, 202, -110) },
				{ Name = "Waypoint_47", CFrame = CFrame.new(86, 202, -110) },
				{ Name = "Waypoint_48", CFrame = CFrame.new(84, 202, -123) },
				{ Name = "Waypoint_49", CFrame = CFrame.new(100, 202, -123) },
				{ Name = "Waypoint_50", CFrame = CFrame.new(-110, 202, -84) },
				{ Name = "Waypoint_51", CFrame = CFrame.new(-110, 202, -25) },
				{ Name = "Waypoint_52", CFrame = CFrame.new(-110, 202, 49) },
				{ Name = "Waypoint_53", CFrame = CFrame.new(-110, 202, 108) },
				{ Name = "Waypoint_54", CFrame = CFrame.new(110, 202, -84) },
				{ Name = "Waypoint_55", CFrame = CFrame.new(110, 202, -21.5) },
				{ Name = "Waypoint_56", CFrame = CFrame.new(110, 202, 45.5) },
				{ Name = "Waypoint_57", CFrame = CFrame.new(110, 202, 108) },
				{ Name = "Waypoint_58", CFrame = CFrame.new(-54, 202, 49) },
				{ Name = "Waypoint_59", CFrame = CFrame.new(54, 202, 45.5) },
				{ Name = "Waypoint_60", CFrame = CFrame.new(-54, 202, -25) },
				{ Name = "Waypoint_61", CFrame = CFrame.new(54, 202, -21.5) },
			} :: { { Name: string, CFrame: CFrame } },
			-- Kept instances that stay where the Moves put them, tagged and counted, but unseen and not solid (HubDress,
			-- after the Adds): the old display chests, which the Vault's new ones replace (architecture-vault.md section 2).
			Hides = { "CrateStage.CrateDisplay_Wood", "CrateStage.CrateDisplay_Gem" } :: { string },
			-- A hide may never reach anything a player uses.
			HideRefuseClasses = {
				"ProximityPrompt",
				"ClickDetector",
				"SpawnLocation",
				"Seat",
				"VehicleSeat",
			} :: { string },
		},
	}

	-- Slice 6: match-map decor (architecture-arenas.md). Read by Services.ArenaDecor and VoxelTest.ArenaHarness.
	-- Local studs: the frame is the top centre of an arena's local cell (0, 0, 0), so cell (x, y, z) fills
	-- 3x-1.5..3x+1.5, 3y-3..3y and 3z-1.5..3z+1.5, and every floor top is at y 0. Polish off: absent.
	do
		local function box(x0: number, y0: number, z0: number, x1: number, y1: number, z1: number)
			return { Min = Vector3.new(x0, y0, z0), Max = Vector3.new(x1, y1, z1) }
		end
		local function zone(class: string, groups: { string }, ...: number): { [string]: any }
			local v = { ... }
			return { Class = class, Groups = groups, Box = box(v[1], v[2], v[3], v[4], v[5], v[6]) }
		end
		local function coreExtra(): { { [string]: any } }
			return { { Name = "Core", Tier = "Core" }, { Name = "Extra", Tier = "Extra" } }
		end
		local DOORS = { { -35, -25 }, { -5, 5 }, { 25, 35 } }
		local function face(
			axis: string,
			at: number,
			into: number,
			top: number,
			gaps: { { number } }
		)
			return {
				Axis = axis,
				At = at,
				Into = into,
				Span = { -46.5, 46.5 },
				Top = top,
				Gaps = gaps,
			}
		end
		local bedWarsZones = {
			zone("Inlay", { "Team1" }, -2.4, 0, -107.4, 8.4, 0.15, -102.6),
			zone("CellSkin", { "Team1Extra" }, -19.5, -0.1, -109.5, 19.5, 2.6, -70.5),
			zone("Underside", { "Team1", "Team1Extra" }, -19.5, -60, -109.5, 19.5, -6, -70.5),
			zone("Inlay", { "Team2" }, -8.4, 0, 102.6, 2.4, 0.15, 107.4),
			zone("CellSkin", { "Team2Extra" }, -19.5, -0.1, 70.5, 19.5, 2.6, 109.5),
			zone("Underside", { "Team2", "Team2Extra" }, -19.5, -60, 70.5, 19.5, -6, 109.5),
			zone("Inlay", { "Team3" }, 102.6, 0, -2.4, 107.4, 0.15, 8.4),
			zone("CellSkin", { "Team3Extra" }, 70.5, -0.1, -19.5, 109.5, 2.6, 19.5),
			zone("Underside", { "Team3", "Team3Extra" }, 70.5, -60, -19.5, 109.5, -6, 19.5),
			zone("Inlay", { "Team4" }, -107.4, 0, -8.4, -102.6, 0.15, 2.4),
			zone("CellSkin", { "Team4Extra" }, -109.5, -0.1, -19.5, -70.5, 2.6, 19.5),
			zone("Underside", { "Team4", "Team4Extra" }, -109.5, -60, -19.5, -70.5, -6, 19.5),
			zone("Inlay", { "Always" }, 54.6, 0, 54.6, 59.4, 0.15, 59.4),
			zone("Inlay", { "Always" }, -59.4, 0, 54.6, -54.6, 0.15, 59.4),
			zone("Inlay", { "Always" }, 54.6, 0, -59.4, 59.4, 0.15, -54.6),
			zone("Inlay", { "Always" }, -59.4, 0, -59.4, -54.6, 0.15, -54.6),
			zone("Underside", { "Always" }, 46.5, -60, 46.5, 67.5, -6, 67.5),
			zone("Underside", { "Always" }, -67.5, -60, 46.5, -46.5, -6, 67.5),
			zone("Underside", { "Always" }, 46.5, -60, -67.5, 67.5, -6, -46.5),
			zone("Underside", { "Always" }, -67.5, -60, -67.5, -46.5, -6, -46.5),
			zone("Inlay", { "Always" }, -8.4, 0, -2.4, 8.4, 0.15, 2.4),
			zone("Underside", { "Always", "AlwaysExtra" }, -19.5, -60, -19.5, 19.5, -6, 19.5),
		}
		local murderZones = {
			zone("Inlay", { "Extra" }, -46.5, 0, -46.5, 46.5, 0.15, 46.5),
			zone("BlockSkin", { "Core", "Extra" }, -31.65, -0.05, -31.65, -25.35, 4.5, -28.35),
			zone("BlockSkin", { "Core", "Extra" }, 28.35, -0.05, -31.65, 34.65, 4.5, -28.35),
			zone("BlockSkin", { "Core", "Extra" }, -31.65, -0.05, 28.35, -25.35, 4.5, 31.65),
			zone("BlockSkin", { "Core", "Extra" }, 28.35, -0.05, 28.35, 34.65, 4.5, 31.65),
			zone("BlockSkin", { "Core", "Extra" }, -1.65, -0.05, -1.65, 4.65, 4.5, 1.65),
			zone("BlockSkin", { "Core", "Extra" }, -43.65, -0.05, -7.65, -40.35, 6.15, 7.65),
			zone("BlockSkin", { "Core", "Extra" }, 40.35, -0.05, -7.65, 43.65, 6.15, 7.65),
		}
		local murderFaces = {
			face("Z", -46.5, 1, 12, {}),
			face("Z", 46.5, -1, 12, {}),
			face("X", -46.5, 1, 12, {}),
			face("X", 46.5, -1, 12, {}),
			face("X", -16.5, -1, 9, DOORS),
			face("X", -13.5, 1, 9, DOORS),
			face("X", 13.5, -1, 9, DOORS),
			face("X", 16.5, 1, 9, DOORS),
			face("Z", -16.5, -1, 9, DOORS),
			face("Z", -13.5, 1, 9, DOORS),
			face("Z", 13.5, -1, 9, DOORS),
			face("Z", 16.5, 1, 9, DOORS),
		}
		local duelsZones = {
			zone("Underside", { "Core", "Extra" }, -40.5, -60, -25.5, 40.5, -6, 25.5),
		}
		local trainingZones = {
			zone("Underside", { "Core", "Extra" }, -25.5, -60, -25.5, 25.5, -6, 25.5),
			zone("Underside", { "Core", "Extra" }, 31.5, -60, -10.5, 52.5, -6, 10.5),
		}
		local meta: any = Meta
		meta.ArenaDecor = {
			StoreName = "ArenaDecor",
			FolderName = "Decor",
			MaxDressedArenas = 3,
			MaxDressedTraining = 4,
			PartCeiling = 5000,
			CoreFallback = true,
			Shed = { Enabled = true, TrainingFirst = true },
			PartsPerArena = 160,
			TrisPerArena = 60000,
			Margin = 6,
			BackdropMaxRadius = 420,
			BackdropY = { Min = -200, Max = 200 },
			InlayMaxHeight = 0.15,
			InlayCover = 0.05,
			ZoneSlack = 0.05,
			OverlapEpsilon = 0.01,
			CellSkin = {
				MaxHalf = 1.25,
				MaxHeight = 2.6,
				CentreSlack = 0.25,
				BottomSlack = 0.1,
				YawStep = 90,
			},
			WallSkin = { LowDepth = 0.25, HighDepth = 1.6, HighFrom = 6.2 },
			UndersideHang = { MaxHalf = 1.4, CellInset = 0.1, TopSlack = 0.1 },
			Footprints = { Shrine_Ring = { Kind = "Octagon", Half = 2.1, Chamfer = 1.25 } },
			-- REVISION 2: block isles (architecture-arenas.md sections 1a and 3a). Readers: Services.ArenaDecor
			-- (ValidateSet item 7), VoxelTest.ArenaHarness. Isles are built in Edit by world/90_arena_art_lib.luau;
			-- nothing reads these at match time.
			BlockIsle = {
				KitArt = "BlockIsle",
				Look = "Variant",
				TileParity = "odd",
				GridSlack = 0.001,
				ColorSlack = 1 / 255,
				Blocks = {
					Grass = true,
					Dirt = true,
					Stone = true,
					Snow = true,
					Sand = true,
					Gravel = true,
				},
				Roles = { top = true, under = true, core = true },
				TopRole = "top",
				PartPrefix = "Isle_",
				BlockAttribute = "IsleBlock",
				RoleAttribute = "IsleRole",
				IdAttribute = "IsleId",
				ShapeAttribute = "IsleShape",
				ThemeAttribute = "IsleTheme",
				Classes = { Backdrop = true, Underside = true },
			},
			Classes = { "Backdrop", "Underside", "Inlay", "CellSkin", "WallSkin", "BlockSkin" },
			ClassAttribute = "DecorClass",
			KitAttribute = "KitArt",
			StandInAttribute = "StandInFor",
			TrisAttribute = "DecorTris",
			VersionAttribute = "DecorVersion",
			SkippedAttribute = "DecorSkipped",
			ShedAttribute = "DecorShed",
			LiveAttribute = "DecorLiveAtDress",
			ReclaimAttribute = "DecorReclaim",
			RefuseClasses = {
				"LuaSourceContainer",
				"Light",
				"ParticleEmitter",
				"Beam",
				"Trail",
				"Fire",
				"Smoke",
				"Sparkles",
				"Sound",
				"ProximityPrompt",
				"ClickDetector",
				"Seat",
				"VehicleSeat",
				"SpawnLocation",
				"BackpackItem",
				"Humanoid",
				"SurfaceGui",
				"BillboardGui",
				"Constraint",
				"JointInstance",
			},
			BedOut = {
				Enabled = true,
				Mode = "BedWars",
				HideNames = { "^Banner_%a+_Cloth$" },
				DimNames = { "^Lantern_Post_A_Pane$" },
				DimColor = hex("#3A3A44"),
				DimMaterial = Enum.Material.SmoothPlastic,
				Attribute = "BedOut_%s",
			},
			Modes = {
				BedWars = {
					KeepOutCells = box(-48, -12, -48, 48, 24, 48),
					BoundsFromBuild = true,
					GrowthHeadroom = 100,
					UndersideHang = true,
					Groups = {
						{ Name = "Always", Tier = "Core" },
						{ Name = "AlwaysExtra", Tier = "Extra" },
						{ Name = "Team1", Tier = "Core", MinTeams = 1 },
						{ Name = "Team1Extra", Tier = "Extra", MinTeams = 1 },
						{ Name = "Team2", Tier = "Core", MinTeams = 2 },
						{ Name = "Team2Extra", Tier = "Extra", MinTeams = 2 },
						{ Name = "Team3", Tier = "Core", MinTeams = 3 },
						{ Name = "Team3Extra", Tier = "Extra", MinTeams = 3 },
						{ Name = "Team4", Tier = "Core", MinTeams = 4 },
						{ Name = "Team4Extra", Tier = "Extra", MinTeams = 4 },
					},
					Zones = bedWarsZones,
				},
				SkyWars = {
					KeepOutCells = box(-40, -12, -40, 40, 30, 40),
					BoundsFromBuild = true,
					GrowthHeadroom = 100,
					Groups = coreExtra(),
					Zones = {},
				},
				Duels = {
					KeepOutCells = box(-13, -1, -8, 13, 5, 8),
					Margin = 3,
					GrowthHeadroom = 0,
					Groups = coreExtra(),
					Zones = duelsZones,
				},
				TNTRun = {
					KeepOutCells = box(-13, -12, -13, 13, 2, 13),
					GrowthHeadroom = 0,
					Groups = coreExtra(),
					Zones = {},
				},
				Spleef = {
					KeepOutCells = box(-11, -6, -11, 11, 3, 11),
					GrowthHeadroom = 0,
					Groups = coreExtra(),
					Zones = {},
				},
				MurderMystery = {
					KeepOutCells = box(-16, 0, -16, 16, 4, 16),
					Margin = 3,
					GrowthHeadroom = 20,
					FloorCellBox = { Inset = 1.2, Low = 0.15, High = 6.2 },
					Groups = coreExtra(),
					Zones = murderZones,
					Faces = murderFaces,
				},
				Training = {
					KeepOutCells = box(-24, -6, -24, 24, 16, 24),
					BoundsFromBuild = true,
					GrowthHeadroom = 0,
					Groups = coreExtra(),
					Zones = trainingZones,
				},
			},
		}
	end

	-- Slice 7: class gear (architecture-gear.md sections 1, 2, Config). Read by Shared.ClassGear,
	-- ClassService, RigPreview, CharacterSkin and VoxelTest.GearHarness. Offset: the seat in its
	-- part's frame, in studs. Rows are in priority order: MaxPerRig and InMatchMaxPerRig keep the
	-- first N. HidesHair: a brimmed head piece hides side hair as a hat does. Polish off: nil.
	do
		local function gear(key: string, slot: string, offset: Vector3, hair: boolean): GearPiece
			return { Key = key, Slot = slot, Offset = offset, HidesHair = hair }
		end
		Meta.ClassGear = {
			KitFolder = "ClassGearKit", -- ServerStorage: the templates (the meshes world/42 filed)
			AssetsFolder = "Gear", -- ReplicatedStorage.Assets.Gear: the boot copy clients reach
			Prefix = "ClassGear_", -- a worn piece is ClassGear_<Slot>
			PieceAttribute = "ClassGear", -- on a worn piece: its key
			StandInAttribute = "GearStandIn",
			OffsetAttribute = "GearOffset", -- on a template: its row's Offset
			HidesHairAttribute = "GearHidesHair",
			AddedAttribute = "GearAdded", -- on a card rig: Dress's report
			MsAttribute = "GearMs",
			WeldName = "GearWeld",
			MaxPerRig = 3,
			InMatchMaxPerRig = 3, -- 2 if Test 7 reads within 250 parts of 5,000
			DressBudgetMs = 1,
			-- The two uploaded gear sheets (art/gear/uploaded-gear.json GearAtlas1, GearAtlas2), set with
			-- IconRects' ATLAS_V5. Validate with final: every template's TextureID is one of them, one a class.
			SheetIds = { "rbxassetid://84294943038494", "rbxassetid://123761534607124" },
			-- REVISION 2 (section 3): a class whose card plays its own pose names the clip here, one of
			-- Shared.AnimationDataCard's. MetaUI.renderClass3D passes it to the card, and a class with no
			-- row plays Class_<Id>. Also read by ClassGear.Validate (always), make_gear.py, make_atlas.py, C125.
			CardClips = { Knight = "Class_Knight_Card" },
			-- Slot to rig part. No ForearmR: the held items own the right forearm.
			Slots = {
				Head = "Head",
				ShoulderL = "Left Arm",
				ShoulderR = "Right Arm",
				UpperArmR = "Right Arm",
				ForearmL = "Left Arm",
				Chest = "Torso",
				Belt = "Torso",
			},
			HatSkips = { Head = true }, -- a worn hat wins
			Pieces = {
				Brawler = {
					gear("Gear_Brawler_Sash", "Belt", Vector3.new(0, -0.97, 0), false),
					gear("Gear_Brawler_WrapL", "ForearmL", Vector3.new(0, -0.82, 0), false),
					gear("Gear_Brawler_Headband", "Head", Vector3.new(0, 0.37, 0), false),
				},
				Builder = {
					gear("Gear_Builder_ToolBelt", "Belt", Vector3.new(0, -0.97, 0), false),
					gear("Gear_Builder_GloveL", "ForearmL", Vector3.new(0, -0.80, 0), false),
					gear("Gear_Builder_Cap", "Head", Vector3.new(0, 0.75, 0), true),
				},
				Miner = {
					gear("Gear_Miner_OreSack", "Belt", Vector3.new(0, -0.97, 0), false),
					gear("Gear_Miner_Lantern", "ForearmL", Vector3.new(0, -1.125, 0), false),
					gear("Gear_Miner_HardHat", "Head", Vector3.new(0, 0.75, 0), true),
				},
				Scout = {
					gear("Gear_Scout_Neckerchief", "Chest", Vector3.new(0, 1.125, 0), false),
					gear("Gear_Scout_CompassBracer", "ForearmL", Vector3.new(0, -0.70, 0), false),
					gear("Gear_Scout_Goggles", "Head", Vector3.new(0, 0.40, 0), false),
				},
				Knight = {
					gear("Gear_Knight_Shield", "ForearmL", Vector3.new(0, -0.60, -0.375), false),
					gear("Gear_Knight_Pauldron", "ShoulderR", Vector3.new(0, 1.125, 0), false),
				},
				Forager = {
					gear("Gear_Forager_ForageBasket", "Belt", Vector3.new(0, 0, 0), false),
					gear("Gear_Forager_LeafMantle", "ShoulderR", Vector3.new(0, 1.125, 0), false),
					gear("Gear_Forager_Bandana", "Head", Vector3.new(0, 0.75, 0), true),
				},
				Medic = {
					gear("Gear_Medic_MedBelt", "Belt", Vector3.new(0, -0.97, 0), false),
					gear("Gear_Medic_ArmBand", "UpperArmR", Vector3.new(0, 0.70, 0), false),
					gear("Gear_Medic_HeadMirror", "Head", Vector3.new(0, 0.35, 0), false),
				},
				Tank = {
					gear("Gear_Tank_PauldronR", "ShoulderR", Vector3.new(0, 1.125, 0), false),
					gear("Gear_Tank_PauldronL", "ShoulderL", Vector3.new(0, 1.125, 0), false),
					gear("Gear_Tank_GauntletL", "ForearmL", Vector3.new(0, -0.75, 0), false),
				},
			},
		}
	end
end

return Meta
