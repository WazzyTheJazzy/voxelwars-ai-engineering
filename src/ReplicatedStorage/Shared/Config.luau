--!strict
--[[
	Config
	======
	Every tunable in VoxelWars, shared by server and client: global rules,
	per-service limits and each mode's tuning (Config.Modes.<Id>). New content
	is a row here, not a new system.
]]

local RunService = game:GetService("RunService")

local IS_STUDIO = RunService:IsStudio()
-- In Studio, every mode can start with one player so you can test alone.
local ALLOW_SOLO_IN_STUDIO = true

export type ShopEntry = {
	Id: string,
	Category: string,
	Item: string?,
	Armor: string?,
	Name: string?,
	Amount: number?,
	Currency: string,
	Cost: number,
	Color: Color3?,
	-- Release 3 Wave 2 (Config.Loop.Upgrades): a team upgrade's row Id, and its level when it has more than one.
	-- Only Modes/BedWars' ExtraCatalog makes such entries; Config.Modes.BedWars.ShopCatalog has none.
	TeamUpgrade: string?,
	Level: number?,
}

export type LootEntry = {
	Item: string?,
	Armor: string?,
	Min: number?,
	Max: number?,
	Weight: number,
}

-- One Mythic moving part's loop (Anim.KitMythic.Loops): template part names in phase order.
export type KitMythicLoop = {
	Parts: { string },
	Seconds: number,
	DimTransparency: number,
	PhaseStep: number,
	ScaleMin: number?, -- nil = 1
	ScaleMax: number?, -- nil = 1
}

-- Release 3 Wave 1, the fight and the fall (Config.Gameplay; scratchpad r3w1/contract.md is the cross-file contract).
export type FeatureSwitch = { Enabled: boolean }

export type GravityRows = { Enabled: boolean, Value: number }

export type KnockbackRows = {
	Enabled: boolean,
	Horizontal: number,
	Vertical: number,
	SprintBonus: number,
	KeepOld: number,
	AirKeepPerSecond: number,
	MinHoldSeconds: number,
	MaxHoldSeconds: number,
	MaxForce: number,
}

export type CritRows = {
	Enabled: boolean,
	Multiplier: number,
	MinFallSpeed: number,
	MinAirSeconds: number,
	MinDrop: number,
}

export type FallRows = {
	Enabled: boolean,
	SafeBlocks: number,
	PerBlock: number,
	SampleSeconds: number,
	SpawnGraceSeconds: number,
	TeleportStuds: number,
	Epsilon: number,
	RayUpStuds: number,
	RayDownStuds: number,
	GroundStuds: number,
	FootprintStuds: number,
}

export type SprintRows = {
	Enabled: boolean,
	DoubleTapW: boolean,
	DoubleTapSeconds: number,
	DoubleTapKey: Enum.KeyCode,
}

export type DebrisRows = {
	Enabled: boolean,
	BreakPieces: number,
	ChipPieces: number,
	ChipSeconds: number,
	Size: number,
	Speed: number,
	Gravity: number,
	Life: number,
	MaxParts: number,
	CritPieces: number,
	CritColor: Color3,
	ReducedScale: number,
	FolderName: string,
	ModuleWaitSeconds: number,
}

export type GameplayRows = {
	Enabled: boolean,
	PreviewAttribute: string,
	HitImmunity: number,
	Gravity: GravityRows,
	Knockback: KnockbackRows,
	Crit: CritRows,
	Fall: FallRows,
	Sprint: SprintRows,
	Debris: DebrisRows,
	Refill: FeatureSwitch,
}

-- Sky Wars island chests: what each gives before its rolls (Config.Gameplay.Refill).
export type SkyWarsGuarantee = { Sword: boolean, Blocks: number, Armour: boolean }

export type RefillCopy = { Title: string, Subtitle: string, Line: string, Seconds: number }

-- Release 3 Waves 2 and 3, the Bed Wars loop and TNT (Config.Loop, Config.Explosives; scratchpad r3w2/contract.md is
-- the cross-file contract).
export type TeamUpgradeRow = {
	Id: string,
	Name: string,
	Cost: number,
	Effect: string, -- "SwordBonus" | "Plating" | "Forge"
	Value: number,
	Level: number?,
	Requires: string?, -- another row's Id the team must own first
	Resources: { string }?, -- Forge: the team generators it speeds up
	Blurb: string,
}

export type TeamUpgradeCopy = { Bought: string, Owned: string, NeedsFirst: string, Seconds: number }

export type TeamUpgradesRows = {
	Enabled: boolean,
	Currency: string,
	Category: string,
	Rows: { TeamUpgradeRow },
	Copy: TeamUpgradeCopy,
}

export type TierStep = {
	At: number,
	Diamond: number,
	Emerald: number,
	Title: string,
	Sub: string,
	Name: string,
}

export type TiersRows = {
	Enabled: boolean,
	Steps: { TierStep },
	TitleSeconds: number,
	Line: string,
	SuddenDeathName: string,
}

export type PlayAgainRows = { Enabled: boolean, Label: string, ShowSeconds: number }

export type LoopRows = {
	Enabled: boolean,
	PreviewAttribute: string,
	Upgrades: TeamUpgradesRows,
	Tiers: TiersRows,
	PlayAgain: PlayAgainRows,
}

export type ExplosivesRows = {
	Enabled: boolean,
	PreviewAttribute: string,
	Block: string,
	DamageSource: string,
	Fuse: number,
	FlashEvery: number,
	FlashColor: Color3,
	FlashMaterial: Enum.Material,
	RadiusBlocks: number,
	Power: number,
	Damage: number,
	SelfScale: number,
	KnockOut: number,
	KnockUp: number,
	RayStepBlocks: number,
	Resistance: { [string]: number },
	Shop: ShopEntry,
}

-- Release 4 Wave A, 50-player servers with no one left waiting (Config.Scale; scratchpad r4wa/contract.md is the
-- cross-file contract).
-- TrainWhileQueued and TrainingHoldSeconds: Release 4 A2b, waiting from Training (scratchpad r4wa2/contract.md).
export type ScaleQueueRows = {
	Enabled: boolean,
	LeftoverSeconds: number,
	MultiLaunch: boolean,
	TrainWhileQueued: boolean,
	TrainingHoldSeconds: number,
}

export type ScaleBotsRows = { Enabled: boolean, Reserve: number }

export type ScaleArenasRows = { Enabled: boolean, Spacing: number }

-- Release 4 Wave A, A4: arena builds and closes on one shared per-frame budget (scratchpad r4wa4/contract.md).
export type ScaleBuildRows = { Enabled: boolean, BudgetMs: number, CloseWaitSeconds: number }

export type ScaleRows = {
	Enabled: boolean,
	PreviewAttribute: string,
	Queue: ScaleQueueRows,
	Bots: ScaleBotsRows,
	Arenas: ScaleArenasRows,
	Build: ScaleBuildRows,
}

-- Release 4 Wave B, maps fitted to the movement (Config.MapFit; scratchpad r4wb/contract.md section 1). A rows mirror
-- v806's maps; B rows are Wave B's. Bed Wars' island-axis cells (Spawn, BedA, BedB, Iron, Gold, Kiosk): X = cells out
-- from the team island centre, away from the arena middle; Z = cells across (Modes.BedWars' perp); Y unused (0).
export type BedWarsMapRows = {
	TeamRadius: number,
	TeamDepth: number,
	IslandDistance: number,
	CentreRadius: number,
	CentreDepth: number,
	DiamondRadius: number,
	DiamondDepth: number,
	DiamondCell: number,
	Spawn: Vector3,
	BedA: Vector3,
	BedB: Vector3,
	Iron: Vector3,
	Gold: Vector3,
	Kiosk: Vector3,
	KioskFaces: string,
	Emeralds: { Vector3 },
	BuildMin: Vector3,
	BuildMax: Vector3,
	DecorSet: string,
}

export type SkyWarsMapRows = {
	IslandRadius: number,
	IslandDepth: number,
	ChestOffset: number,
	TreeOffset: number,
	CentreRadius: number,
	CentreDepth: number,
	RingFixed: number?,
	RingGapBlocks: number?,
	CentreGapBlocks: number?,
	CentreChests: { Vector3 },
	PillarHeight: number,
	CageY: number,
	BuildMin: Vector3,
	BuildMax: Vector3,
	BridgeMinBlocks: number,
	DecorSet: string,
}

export type TrainingBackstopRows = { Z: number, HalfWidth: number, Height: number, Block: string }

export type TrainingMapRows = {
	IslandRadius: number,
	IslandDepth: number,
	VoidGap: number,
	VoidRadius: number,
	VoidDepth: number,
	VoidZ: number,
	Backstop: TrainingBackstopRows,
	LedgeCells: { Vector3 },
	BuildMin: Vector3,
	BuildMax: Vector3,
	DecorSet: string,
}

export type MapFitMergeRows = {
	Enabled: boolean,
	Modes: { [string]: boolean },
	Blocks: { [string]: boolean },
	TileParity: string,
}

export type MapFitRows = {
	Enabled: boolean,
	PreviewAttribute: string,
	Merge: MapFitMergeRows,
	DecorStore: string,
	HubProgressStuds: number,
	Maps: {
		BedWars: { A: BedWarsMapRows, B: BedWarsMapRows },
		SkyWars: { A: SkyWarsMapRows, B: SkyWarsMapRows },
		Training: { A: TrainingMapRows, B: TrainingMapRows },
	},
}

local ARMOR_LEVELS: { [string]: number } = { Chain = 0.25, Iron = 0.4, Diamond = 0.55 }

local Config = {
	-- One Minecraft block = BLOCK studs. A Roblox character is ~5.5 studs tall,
	-- so 3 studs keeps the "two blocks tall" Minecraft proportion.
	BLOCK = 3,

	-- Interaction reach in studs, measured from the head (Minecraft: ~4.5 blocks).
	BlockReach = 15,
	AttackReach = 12, -- melee (Minecraft: 3 blocks) plus latency slack

	-- Server-side rate limits (actions per second).
	MaxBlockActionsPerSecond = 14,
	MaxAttacksPerSecond = 12,

	-- Melee
	FistDamage = 5, -- Humanoid has 100 HP; Minecraft damage x5
	HitInvulnerability = 0.45, -- seconds a victim ignores further melee hits
	KnockbackHorizontal = 38,
	KnockbackVertical = 26,
	KillCreditWindow = 10, -- seconds a hit counts toward a void/fall kill

	-- World layout
	LobbyOrigin = Vector3.new(0, 200, 0),
	LobbyKillDepth = 60, -- studs below the lobby floor before you respawn
	LobbySpawnSpread = 8, -- studs around the lobby centre a player may spawn
	ArenaOrigin = Vector3.new(0, 100, 1500), -- first arena slot
	ArenaSpacing = 900, -- studs between arena slots on the X axis
	VoidDepth = 45, -- studs below an arena's base before you die

	-- Queues
	QueueCountdown = 10, -- seconds once the minimum is reached
	QueueFullCountdown = 4, -- seconds once the queue is full
	EndScreenTime = 6, -- seconds on the victory screen before returning

	AllowSoloInStudio = ALLOW_SOLO_IN_STUDIO,
	IsStudio = IS_STUDIO,

	-- Persistent stats (DataStore). Studio sessions save to their own store so
	-- solo test matches never touch the live stats.
	DataStoreName = "VoxelWarsStats_v1",
	StudioDataStoreName = "VoxelWarsStats_Studio_v1",

	-- Remote validation limits and per-player gaps (seconds).
	Remote = {
		BlockKeyMaxLength = 40,
		ModeIdMaxLength = 32,
		QueueActionGap = 0.25,
		PurchaseGap = 0.12,
		EatGap = 0.8,
		ShotCooldownSlack = 0.1,
	},

	Inventory = {
		SlotCount = 9,
		HeldRefreshDelay = 0.1, -- coalesces held-item rebuilds while the slot changes quickly
		-- Held models: ServerStorage.<HeldModelFolder>.<Items[id].Model> (Aiden's FBX import),
		-- recoloured from ReplicatedStorage.Assets.<ItemSkinsFolder>.<ItemId> (Decal carrier).
		HeldModelFolder = "ItemModels",
		ItemSkinsFolder = "ItemSkins",
		HeldModelScale = 0.75,
		HeldGripForward = 0.25, -- studs in front of the arm's bottom face
		HeldGripPitchDeg = 0,
		-- Stands the flat FBX in the hand's side plane with the item's grip pixels at the fist (seen in play).
		HeldGrips = {
			Sword = CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(-0.63, 0.63, 0),
			Pickaxe = CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(-0.63, 0.63, 0),
			Bow = CFrame.Angles(math.rad(-135), 0, 0)
				* CFrame.Angles(0, math.rad(90), 0)
				* CFrame.new(-0.32, -0.32, 0),
		} :: { [string]: CFrame },
		-- While Theme.Voxel3D.Enabled: Assets.Models.Item_<Id> at Theme.Voxel3D.HeldScale, its pivot here in
		-- the hand's frame. A row by item id, Tool, then Kind. Art's right is the model's -X and art's up
		-- its +Y; the first turn stands the flat item in the hand's side plane with its edge forward.
		HeldGripsVoxel = {
			Sword = CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(-0.63, 0.63, 0),
			Knife = CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(-0.63, 0.63, 0),
			Pickaxe = CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(-0.63, 0.63, 0),
			Axe = CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(-0.63, 0.63, 0),
			Shovel = CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(-0.7, 0.7, 0),
			Shears = CFrame.new(0, 0, -0.25)
				* CFrame.Angles(0, math.rad(-90), 0)
				* CFrame.Angles(0, 0, math.rad(75))
				* CFrame.new(0, 0.55, 0),
			Food = CFrame.new(0, 0, -0.35),
			-- The bow clip raises the arm, so the arrow (art's right) runs along the arm and the bow stands upright.
			Gun = CFrame.fromMatrix(Vector3.zero, Vector3.yAxis, -Vector3.zAxis, -Vector3.xAxis)
				* CFrame.new(0.8, 0.2, 0),
		} :: { [string]: CFrame },
		HeldBlockSize = 0.75, -- a held block shows its own MaterialVariant
	},

	Character = {
		-- Minecraft jumps ~1.25 blocks: enough to climb one block (3 studs), never two.
		JumpHeight = 4.3,
		WalkSpeed = 16,
		SpawnLift = 3, -- studs above the spawn CFrame a character is placed
		LobbyRespawnDelay = 1.5, -- seconds after dying in the lobby
		VoidCheckInterval = 0.2,

		-- One code-built blocky rig for everyone (architecture-fidelity section 5).
		-- Sizes and centres in skin pixels (PxStuds studs each); the character faces -Z,
		-- its right is +X, feet at y = 0. CharacterRig derives every C0/C1 from Pivots.
		Rig = {
			PxStuds = 0.1875,
			RootSize = Vector3.new(2, 2, 1), -- R6 physics root, studs
			-- Measured: the engine stands an R6 root at leg height + 1 + HipHeight, using the
			-- real 2.25-stud legs, so HipHeight 0 puts the feet on the floor (root at 3.25).
			HipHeight = 0,
			R6LegLength = 2.25,
			HeadCanCollide = false,
			Tag = "VW_Rig",
			Version = 1,
			StripSeconds = 2, -- avatar instances are removed for this long after spawn
			HitboxName = "Hitbox",
			Hitbox = { Size = Vector3.new(1.8, 5.4, 1.8), Offset = Vector3.new(0, -0.55, 0) },
			Parts = {
				Torso = { Size = Vector3.new(8, 12, 4), Center = Vector3.new(0, 18, 0) },
				Head = { Size = Vector3.new(8, 8, 8), Center = Vector3.new(0, 28, 0) },
				["Right Arm"] = { Size = Vector3.new(4, 12, 4), Center = Vector3.new(6, 18, 0) },
				["Left Arm"] = { Size = Vector3.new(4, 12, 4), Center = Vector3.new(-6, 18, 0) },
				["Right Leg"] = { Size = Vector3.new(4, 12, 4), Center = Vector3.new(2, 6, 0) },
				["Left Leg"] = { Size = Vector3.new(4, 12, 4), Center = Vector3.new(-2, 6, 0) },
			} :: { [string]: { Size: Vector3, Center: Vector3 } },
			Pivots = {
				RootJoint = {
					Part0 = "HumanoidRootPart",
					Part1 = "Torso",
					Pivot = Vector3.new(0, 12, 0),
				},
				Neck = { Part0 = "Torso", Part1 = "Head", Pivot = Vector3.new(0, 24, 0) },
				["Right Shoulder"] = {
					Part0 = "Torso",
					Part1 = "Right Arm",
					Pivot = Vector3.new(6, 22, 0),
				},
				["Left Shoulder"] = {
					Part0 = "Torso",
					Part1 = "Left Arm",
					Pivot = Vector3.new(-6, 22, 0),
				},
				["Right Hip"] = {
					Part0 = "HumanoidRootPart",
					Part1 = "Right Leg",
					Pivot = Vector3.new(2, 12, 0),
				},
				["Left Hip"] = {
					Part0 = "HumanoidRootPart",
					Part1 = "Left Leg",
					Pivot = Vector3.new(-2, 12, 0),
				},
			} :: { [string]: { Part0: string, Part1: string, Pivot: Vector3 } },
			-- Instances an avatar load could add; stripped for StripSeconds after spawn.
			StripClasses = {
				"Accessory",
				"Shirt",
				"Pants",
				"ShirtGraphic",
				"BodyColors",
				"CharacterMesh",
			} :: { string },
		},
	},

	-- Code-driven animation (architecture-fidelity section 6). Clip keys live in
	-- Shared.AnimationData; layers, fades, loops and masks live in ClipRows below.
	Anim = {
		Enabled = true,
		Clips = {
			"Idle",
			"Walk",
			"Run",
			"Jump",
			"Fall",
			"Sneak",
			"HoldItem",
			"HoldSword",
			"HoldBlock",
			"HoldBow",
			"Swing",
			"BowDraw",
			"BowRelease",
			"Eat",
			"BlockPlace",
			"BlockMine",
			"HitFlinch",
			"Death",
			"Pose_Mannequin",
			"Pose_Victory",
		} :: { string },
		Joints = {
			"RootJoint",
			"Neck",
			"Right Shoulder",
			"Left Shoulder",
			"Right Hip",
			"Left Hip",
		} :: { string },
		Layers = { "Base", "Hold", "Action", "React", "Death" } :: { string },
		ClipRows = {} :: { [string]: { [string]: any } }, -- filled below
		Voxel = nil :: { [string]: any }?, -- the voxel animation pack, filled below with the switch on
		-- The polish round's motion (ui/CONTRACT-polish.md). Read only with Theme.Polish.Enabled.
		Polish = {
			CutsceneAttribute = "CutsceneHidden", -- a local Player attribute, MetaUI its one writer
			LeanMaxDeg = 7,
			LeanPerAccel = 0.06, -- degrees per stud/s^2, of forward acceleration or of turning (speed x turn rate)
			LeanSmoothing = 8,
			LeanSampleSeconds = 0.1, -- another rig's velocity arrives in steps, so it is read this far apart
			-- Controllers.MatchCamera: forced first person in a match.
			MatchCamera = {
				ThirdPersonZoom = 12, -- studs, held by Min = Max: Training's third-person view, and a match's end
				DefaultHubZoom = 12.5, -- the engine's own, for a player whose zoom could not be read going in
				-- studs: the most zoom inside a town room (SetIndoor), so the camera stays under its 20-stud ceiling
				IndoorMaxZoom = 12,
				ZoomPushFrames = 2, -- frames Min stays at the restored zoom, for the camera to take it
				ZoomSettleSeconds = 1, -- after a push, how long the camera may still be on its way to the restored zoom
				ZoomSampleSeconds = 0.25, -- how often the hub reads the zoom the player has chosen
				ZoomStillStuds = 0.05, -- two reads this close mean the camera has stopped moving
				PopSlack = 1, -- studs past the camera that count as something behind it
				PopMaxClear = 0.25, -- the engine's camera passes through anything at least this transparent
				PopPartsPassed = 6, -- parts one read may pass through before it calls the reading doubtful
				Crosshair = {
					Length = 14, -- pixels
					Thickness = 2,
					Color = Color3.fromRGB(255, 255, 255),
					EdgeColor = Color3.fromRGB(0, 0, 0),
					EdgeThickness = 1,
					DisplayOrder = 1,
				},
			},
			-- The first-person hand (Controllers.ViewModel, Shared.ViewModelClips). Positions are studs in camera
			-- space, before Scale. Scale builds the whole hand this small and this near: the same picture, and it
			-- stays out of a wall he stands against.
			ViewModel = {
				ShowDistance = 1, -- studs from the camera to its focus: the engine's zoom, which no clip on the rig can move
				-- Every position below is multiplied by this, and so is the item, so it changes nothing on screen. It keeps
				-- the whole swing inside the 0.87 studs from the camera to a wall the player stands against.
				Scale = 0.18,
				-- The empty hand: the arm in view.
				FistPosition = Vector3.new(1.2, -1.02, -2.2),
				Shoulder = Vector3.new(2.1, -2.4, -0.1),
				-- Holding something: a piece of fist at the bottom edge, and the arm goes straight off the bottom.
				HoldFistPosition = Vector3.new(0.99, -1.36, -2.2),
				HoldShoulder = Vector3.new(0.99, -4, -1.4),
				ItemTip = Vector3.new(0, 0.94, 0.34), -- where a blade points at rest: nearly upright, its top leaning back
				-- Where its flat faces, away from the eye: side on, so it reads thin, and from this side, or the art comes
				-- out mirrored against its hotbar icon.
				ItemFlatFacing = Vector3.new(1, 0, 0),
				BladeInModel = Vector3.new(-1, 1, 0), -- a filed item's art runs up and to the right
				ArmThickness = 0.75,
				ArmLength = 3.2, -- long enough to run off the screen
				-- The art's cell for the fist's end starts with sleeve, and every arm cell touches other colours. On a
				-- character those edges are out of sight; here they face the player.
				ArmCapSleeve = 0.375, -- of that cell, skipped
				ArmCellInset = 0.05, -- of a cell, kept off its other edges
				FadeSeconds = 0.15, -- Idle to Walk
				ReducedBob = 0.25, -- Idle and Walk with reduced motion on
				-- By Tool, then Kind. A block sits up on the hand, or the arm hides it.
				ItemScale = {
					Default = 0.81,
					Tool = 0.61,
					Shears = 0.48,
					Food = 0.46,
					Block = 0.42,
					Gun = 0.58,
				} :: { [string]: number },
				-- By Tool, then Kind: what a row's art needs on top of the fist. A blade or a tool rides up its own line, so
				-- the fist has the end of the handle and the rest stands above it.
				ItemOffset = {
					Gun = Vector3.new(0.22, 1.02, -0.75), -- no grip on the screen: the fist is at the bottom edge, under it
					Sword = Vector3.new(0, 0.25, 0.09),
					Knife = Vector3.new(0, 0.25, 0.09),
					Tool = Vector3.new(0, 0.37, 0.13),
					Shovel = Vector3.new(0, 0.45, 0.16), -- its long handle's end stays inside the arm
					Shears = Vector3.new(-0.15, 0.6, 0.2), -- its blades spread both ways, and both stay on the screen
					Food = Vector3.new(0, 0.42, 0), -- it sits on the fist
					Block = Vector3.new(0, 0.3, 0),
				} :: { [string]: Vector3 },
				-- By Tool, then Kind. Fist and Shoulder stand in for the Hold rows. Yaw stands a cube upright, turned about Y.
				-- Otherwise Tip and Facing, and Turn keeps that turn about Y in place of undoing the grip row's own.
				-- A bow's art runs along its model's axes, not a blade's diagonal, so it has Head, where the arrow's iron
				-- end points, and Limb, where the model's Y points: down, so the eye gets the face the hotbar icon shows.
				-- tools/anim/make_viewmodel_clips.py keys the draw from Head and Limb: change them together.
				KindRest = {
					Gun = {
						Head = Vector3.new(-0.15, 0.336, -0.93),
						Limb = Vector3.new(0, -0.94, -0.34),
						Fist = Vector3.new(0.99, -1.25, -2.2), -- the bow's clips are keyed from here
						Shoulder = Vector3.new(0.99, -4, -1.4),
					},
					Block = {
						-- A corner toward the eye. The eye sees the cube from 37 degrees to its left, so 45 about Y would show a face.
						Yaw = 8,
						Fist = Vector3.new(1.65, -1.47, -2.2),
						Shoulder = Vector3.new(1.65, -4, -1.4),
					},
					Food = {
						Tip = Vector3.new(0, 0.94, 0.34),
						Facing = Vector3.new(1, 0, 0),
						Fist = Vector3.new(1.25, -1.3, -2.2),
						Shoulder = Vector3.new(1.25, -4, -1.4),
					},
					-- A tool's head is what shows: it rides higher than a blade, as in the references.
					Tool = {
						Fist = Vector3.new(0.99, -1.25, -2.2),
						Shoulder = Vector3.new(0.99, -4, -1.4),
					},
				} :: {
					[string]: {
						Tip: Vector3?,
						Facing: Vector3?,
						Turn: number?,
						Head: Vector3?,
						Limb: Vector3?,
						Yaw: number?,
						Fist: Vector3?,
						Shoulder: Vector3?,
					},
				},
			},
		},
		HoldByKind = {
			Sword = "HoldSword",
			Knife = "HoldSword",
			Tool = "HoldItem",
			Food = "HoldItem",
			Block = "HoldBlock",
			Gun = "HoldBow",
		} :: { [string]: string },
		-- MatchEvents Action -> cue on the actor, only for the results listed.
		CueByAction = {
			Attack = "Swing",
			Shoot = "BowRelease",
			UseItem = "Eat",
			Place = "BlockPlace",
		} :: { [string]: string },
		CueResults = {
			Attack = { "ok", "invulnerable", "los", "reach", "nodamage" },
			Shoot = { "ok", "miss" },
			UseItem = { "ok" },
			Place = { "ok" },
		} :: { [string]: { string } },
		MiningStopActions = { "Break", "Place", "Attack" } :: { string },
		CueGapExempt = { Death = true, HitFlinch = true } :: { [string]: boolean },
		CueMinGap = 0.15,
		CueEncodeBase = 64,
		MiningSlack = 0.5,
		MiningMaxSeconds = 6,
		LocalCueWindow = 0.4,
		FullRateDistance = 50,
		ReducedRateDistance = 120,
		ReducedRateHz = 20,
		MaxFullRateRigs = 24,
		WalkThreshold = 0.5,
		WalkRefSpeed = 16,
		RunSpeed = 17.5,
		RunHysteresis = 1,
		RateMin = 0.5,
		RateMax = 1.6,
		AirVy = 2,
		AirSeconds = 0.1,
		JumpVy = 6,
		FallDelay = 0.25,
		BridgeWindow = 1.0,
		BridgeCues = 2,
		HoldWeightIdle = 1,
		HoldWeightMoving = 0.6,
		BowDrawItem = "Gun", -- BowDraw is time-scaled to this item's Cooldown minus the slack
		BowDrawSlack = 0.15,
		CapeJointName = "CapeJoint",
		CapeBaseDeg = 6,
		CapeSwingDeg = 40,
		CapeRefSpeed = 16,
		CapeSmoothing = 8,
		-- Release 2 kit capes (Slice 10 decision 10): rows Row1..Row5 hinged on one spring-driven hem angle. The four
		-- rows above stay for rigid capes. Read only while Theme.KitArt is on.
		KitCape = {
			HemRestDeg = 0, -- the rows hang straight at rest
			HemWalkDeg = 20, -- at Character.WalkSpeed
			HemRunDeg = 60, -- at Character.WalkSpeed * Stance.SprintMult; linear between, clamped
			Exponent = 1.6, -- a row's angle from the torso is (its mid-depth / the cape length) ^ this of the hem
			PeakSeconds = 0.25, -- the spring's time to its first peak
			Overshoot = 0.1, -- that peak's overshoot, as a fraction of the step
			MaxHz = 3, -- nothing flaps faster than this (Shared.Wear.Validate)
			RangeStuds = 120, -- held beyond this from the camera
			LowEndRate = 0.5, -- of the frame rate, on a low-end device
			IdleDeg = 3, -- the idle sway at a stand in the hub and the dressing room
			IdleSeconds = 3, -- one idle sway
		},
		-- The Mythic moving parts (Slice 10 decision 11), client only. Loops by Cosmetics id: the n-th part's
		-- brightness runs (n - 1) * PhaseStep of a loop behind the first's.
		KitMythic = {
			RangeStuds = 60, -- paused beyond this from the camera
			PauseLowEnd = true,
			Loops = {
				Head_FlameHalo = {
					Parts = { "Shell_Glow" },
					Seconds = 1.6,
					DimTransparency = 0.3, -- dim, never off: the size pulses too
					PhaseStep = 0,
					ScaleMin = 0.92,
					ScaleMax = 1.08,
				},
				Cape_Starfall = {
					Parts = { "Row1_Glow", "Row2_Glow", "Row3_Glow", "Row4_Glow", "Row5_Glow" },
					Seconds = 1.2,
					DimTransparency = 0.5,
					PhaseStep = 0.2, -- brightness runs down the trail
				},
				Cape_Void = {
					Parts = { "Row2_Glow", "Row3_Glow", "Row4_Glow", "Row5_Glow" }, -- Row1 has no glow
					Seconds = 2.4,
					DimTransparency = 0.5,
					PhaseStep = 0, -- the rifts breathe together
				},
			} :: { [string]: KitMythicLoop },
		},
		KitOutfit = {
			PhoneCullStuds = 90, -- on a phone, another rig's outfit hides beyond this from the camera
		},
		LookAtMaxDeg = 45,
		LookAtSmoothing = 6,
		HitTint = Color3.fromHex("#FF4040"),
		HitTintSeconds = 0.25,
		StatsWindowSeconds = 5, -- DebugState().ms averages over this window
		ScanSeconds = 0.25, -- how often a rig looks for its joints, root and cape again
		ScreenMarginPx = 100, -- a rig this far outside the viewport still counts as on screen
		MaxStepSeconds = 0.5, -- a rig that was skipped never jumps further than this
		-- Built-in fallback while a clip has no keys (AnimationData stub or a missing clip).
		Procedural = {
			SwingDeg = 30,
			IdleDeg = 2,
			IdlePeriod = 2.67,
			WalkPeriod = 0.67,
			OneShotSeconds = 0.3,
		},
	},

	Combat = {
		ReachSlack = 3, -- studs added to AttackReach on the server
		ShotRange = 300, -- hitscan length in studs
		DefaultShotDamage = 100,
		TracerLifetime = 0.15,
		-- The bow as Minecraft has it: hold to draw, let go to shoot, and an arrow that flies. Read only with
		-- Theme.Polish.Enabled. BowFlight turns the blocks into studs.
		Bow = {
			MinDrawSeconds = 0.15, -- let go sooner and it cancels: no shot, no cooldown
			FullDrawSeconds = 1,
			ArrowBlocksPerSecond = 60, -- at full power
			ArrowGravityBlocks = 20, -- per second squared
			DrawSpeedScale = 0.2, -- on the WalkSpeed, on top of class speed and its clamps
			FovNarrow = 0.15, -- field of view * (1 - this * power ^ 2), in first person
			FovEaseSeconds = 0.1, -- back to where it was, from full draw
			DrawAttribute = "BowDrawing", -- on the character; the server's
			RestHold = "HoldItem", -- third person, not drawing: a bow at the side
			ArrowLifeSeconds = 8,
			ArrowStuckSeconds = 10, -- in a block, on each client
			ArrowStuckMax = 16, -- on one client; the oldest goes first
			ArrowStuckDepth = 0.35, -- studs of its point inside the block
			ArrowStuckCheckSeconds = 0.5, -- how often a stuck arrow looks for its block, which may have been broken
			ArrowWorldScale = 0.7, -- of Bow_Arrow, flying or stuck
			ArrowOwnHideStuds = 2.5, -- the shooter's own arrow leaves from inside the camera: it shows from this far out
			MaxPassThrough = 8, -- things one step of an arrow may pass that it does not stop on
			ResendSeconds = 0.25, -- the client asks again until the attribute says yes
			ConfirmSeconds = 0.35, -- with no yes by then, its hand goes back to rest while it goes on asking
			EchoWaitSeconds = 1, -- the shooter's own arrow, gone if the server never answers for it
			StaveModel = "Bow_Stave",
			ArrowModel = "Bow_Arrow",
			StaveCentre = 0.1, -- studs along the stave's +X from Item_Gun's centre to its own: half a voxel, by the manifest
			StringThickness = 0.05, -- studs, at the bow's filed size
			StringColor = Color3.fromRGB(232, 226, 208),
			BotAimSteps = 3, -- how many times a bot refines its lead on a target
			BotHoldMaxSeconds = 5, -- a bot's draw that nothing lets go of
		},
	},

	Shop = {
		Range = 16, -- studs from a shopkeeper
		RangeSlack = 4,
	},

	Stats = {
		RetryAttempts = 3,
		RetryBaseSeconds = 1,
		ShutdownWaitSeconds = 25,
	},

	Match = {
		TickInterval = 0.1,
		ScoreboardInterval = 0.5,
		EliminateDelay = 3, -- seconds on the elimination title before the lobby
		LobbyScoreboardInterval = 1,
		QueueUpdateInterval = 0.25,
		QueueRefreshInterval = 1,
	},

	Input = {
		PlaceRepeat = 0.16, -- seconds between placements while holding RMB
		InstantBreakRepeat = 0.12,
		HoverRange = 80, -- studs the client looks for blocks and players
		-- Holding the place button. Read only with Theme.Polish.Enabled.
		PlaceTurnStopDeg = 25, -- past this far from where the view was at the press, the hold stops placing until release
		PlaceClickSeconds = 0.25, -- with the mouse free, a press shorter than this places one block on release
		PlaceClickTurnDeg = 3, -- and only if the view turned less than this: anything more was a camera drag
		-- Phones and tablets: the two mouse buttons as two buttons in MatchHud (Controllers.TouchActions). Their places and
		-- look are Theme.Touch rows (Theme.Phone.MatchHud on a phone).
		Touch = {
			-- The Action button shows the held item's own icon for these kinds, else ActionIcon.
			ActionKinds = { Sword = true, Knife = true, Tool = true, Gun = true },
			ActionIcon = "Sword", -- a block, food or an empty hand still swings, and breaks a block by hand
			-- The Use button shows the held item's own icon for these kinds; with anything else it is dimmed.
			UseKinds = { Block = true, Food = true },
			UseIcon = "Plus",
			ActionLabels = { Sword = "Hit", Knife = "Hit", Tool = "Mine", Gun = "Shoot" }, -- by the held item's Kind
			ActionLabel = "Hit",
			UseLabels = { Block = "Place", Food = "Eat" },
			UseLabel = "Use",
			FallbackDisplayOrder = 4, -- their own ScreenGui only when StarterGui ships no MatchHud (the legacy HUD)
		},
		-- Bridge assist (Controllers.Interact), crouched with a block in hand. The rule is in Interact's header. Read only
		-- with Theme.Polish.Enabled; the server is unchanged and checks every placement as it always has.
		Bridge = {
			Enabled = true,
			EdgeBand = 1.25, -- studs: a hit on the top of his own block this near its edge on the heading's axis
			MissReach = 3, -- studs past that edge an aim into the void may land, on his block's top plane, and count
			MissLateral = 0.5, -- studs either side of that edge's ends that still count
			MinDownward = 0.2, -- an aim into the void counts only pointing at least this far down (a unit vector's -Y)
			TopFaceMin = 0.9, -- a hit normal's Y above this is a block's top face
			FootSlack = 0.5, -- studs between his feet and a block's top that still count as standing on it
			StandSlack = 0.5, -- studs his middle may be past a block's side and still stand on it (the guard allows 0.4)
			SupportProbe = 0.6, -- studs behind his middle, along the heading, where a second ray looks for his block
			EmptyProbe = 1, -- studs: the side of the box that looks for a block already in the cell beside
			OccupancyScale = 0.96, -- the server's own box for "a body is in the cell" (VoxelService OCCUPANCY_SCALE)
			ResendSeconds = 0.5, -- the same cell is not asked for again this soon (the first block may be on its way)
		},
	},

	-- The polish round's sound, filled below with the switch on (ui/CONTRACT-polish.md).
	Audio = nil :: { [string]: any }?,

	-- Sprint and crouch (ui/CONTRACT-polish.md). Read only with Theme.Polish.Enabled.
	Stance = {
		Attribute = "Stance", -- on a player's character; StanceService is its one writer, every client reads it
		SprintMult = 1.3,
		CrouchMult = 0.45,
		MinSpeed = 5, -- Crouch's floor. Loadout.WalkSpeedMin (13) would undo a crouch, so it floors Sprint only
		MaxSpeed = 24, -- above the fastest class at a sprint: 18 x 1.3 = 23.4
		SpeedEpsilon = 0.01, -- a WalkSpeed this near the last one written is that write, not a new class speed
		StopSeconds = 0.25, -- sprint ends after this long with no movement input
		MoveEpsilon = 0.1, -- Humanoid.MoveDirection below this is no movement input
		ResendSeconds = 0.12, -- past the remote's gap: the client repeats the latest until the attribute agrees
		SprintKey = Enum.KeyCode.LeftControl,
		CrouchKey = Enum.KeyCode.LeftShift,
		GamepadSprint = Enum.KeyCode.ButtonL3,
		GamepadCrouch = Enum.KeyCode.ButtonR3,
		ShiftLockKey = Enum.KeyCode.M, -- shift lock's key, moved off Shift at run time
		CameraKeysWaitSeconds = 10, -- how long the engine's camera has to appear
		-- Edge guard: while crouched and on the ground, no walking off a drop deeper than EdgeDrop. A block is 3.
		EdgeDrop = 2,
		EdgeRayUp = 1, -- rays start this far above the feet, so a lip or a step up still counts as floor
		EdgeProbeRadius = 0.4, -- how far past an edge his middle may go; less than the root's half depth, 0.5
		EdgeLookMin = 0.1, -- studs ahead the guard tests
		EdgeLookFrames = 1.5, -- or this many frames of walking, when that is further
		EdgeFilterSeconds = 0.25, -- how often the rays learn which models are characters
		-- This client's view while crouched: Humanoid.CameraOffset goes down this far and back, local only.
		CrouchCameraDrop = -0.6, -- studs
		CrouchCameraSeconds = 0.15,
		SprintTitle = "Sprint",
		CrouchTitle = "Crouch",
		StandTitle = "Stand",
		HintText = "[Ctrl] Sprint   [Shift] Crouch",
		HintSize = UDim2.fromOffset(250, 20),
		HintPosition = UDim2.new(0, 14, 1, -14),
		HintDisplayOrder = 1,
		-- Phones only (UIKit.IsPhone()): the two touch buttons, off the engine's jump button (70x70 at (1,-95,1,-90)).
		-- SetPosition is inside the engine's ContextButtonFrame, so Scale 1 is the jump button's own right and bottom.
		Phone = {
			ButtonSize = UDim2.fromOffset(56, 56), -- "Crouch" in the engine's SourceSansBold 18 is 47 px wide
			SprintPosition = UDim2.new(1, -164, 1, -83), -- 13 px left of jump, under Action
			CrouchPosition = UDim2.new(1, -88, 1, -160), -- 14 px above jump, under Use
			RetryFrames = 10, -- GetButton is nil until the engine has made the button
		},
	},

	-- Release 3 Wave 1, the fight and the fall (scratchpad r3w1/contract.md). Off, every file behaves as the build before
	-- it. A feature runs only while Enabled here and its own Enabled are both true, read at each use, so one feature goes
	-- off with a one-row write and Studio's tKnockSweep retunes Knockback as data. The top-level KnockbackHorizontal,
	-- KnockbackVertical and HitInvulnerability rows stay the switched-off values (MetaHarness C56 pins them).
	Gameplay = {
		Enabled = true, -- the master switch: the wave's last write
		-- Studio only: with this ReplicatedStorage attribute true, a Studio session runs as though
		-- Enabled were true (C170 and tuning before the last write). Live servers never read it.
		PreviewAttribute = "GameplayPreview",
		HitImmunity = 0.5, -- seconds a victim ignores further melee hits, in place of HitInvulnerability (with Knockback)
		-- workspace.Gravity, set once by Main at boot. With Character.JumpHeight 4.3 a jump is about 0.55 s in the air.
		Gravity = { Enabled = true, Value = 115 },
		-- A melee hit's push. The victim keeps KeepOld of the velocity it had and never rises faster than Vertical, and
		-- Shared.KnockbackHold holds the horizontal until it lands, falling to AirKeepPerSecond of itself each second.
		Knockback = {
			Enabled = true,
			Horizontal = 30, -- studs a second
			Vertical = 26, -- a peak of 26^2 / (2 x 115) studs, about one block, at Gravity.Value
			SprintBonus = 26, -- added to Horizontal when the attacker's Stance is Sprint; that sprint then ends
			KeepOld = 0.5,
			AirKeepPerSecond = 0.15,
			MinHoldSeconds = 0.08, -- landing cannot end the hold before this, so the take-off frame never does
			MaxHoldSeconds = 0.45,
			MaxForce = 1e5, -- the hold's LinearVelocity.MaxForce
		},
		-- A melee hit whose attacker is falling (FallService.Falling) deals Multiplier times its damage.
		Crit = {
			Enabled = true,
			Multiplier = 1.5,
			MinFallSpeed = 3,
			MinAirSeconds = 0.1,
			MinDrop = 0.5,
		},
		-- Landing damage in a mode whose row says FallDamage = true: PerBlock for each whole block past SafeBlocks.
		Fall = {
			Enabled = true,
			SafeBlocks = 3,
			PerBlock = 5,
			SampleSeconds = 0.05, -- FallService samples every participant of a playing match at 20 Hz
			SpawnGraceSeconds = 2, -- after Spawned, nothing counts
			TeleportStuds = 20, -- moved this far between two samples: a teleport, so the fall starts over
			Epsilon = 0.05, -- in blocks: an exact drop of n blocks counts as n
			RayUpStuds = 1, -- the floor ray starts this far above the feet
			RayDownStuds = 8, -- and looks this far below them
			GroundStuds = 0.6, -- feet this near the floor's top stand on it
			FootprintStuds = 0.8, -- the side floor rays start this far out along X and Z (FallService)
		},
		-- Two presses of DoubleTapKey within DoubleTapSeconds start a sprint, as a tap of Stance.SprintKey does.
		Sprint = {
			Enabled = true,
			DoubleTapW = true,
			DoubleTapSeconds = 0.3,
			DoubleTapKey = Enum.KeyCode.W,
		},
		-- This client's block chips and crit sparks (Controllers.FeelFx): anchored cubes no ray, body or touch can meet.
		Debris = {
			Enabled = true,
			BreakPieces = 10, -- a broken block
			ChipPieces = 2, -- each ChipSeconds while a block is mined
			ChipSeconds = 0.15,
			Size = 0.45, -- studs
			Speed = 14, -- studs a second
			Gravity = 120, -- studs a second squared
			Life = 0.7, -- seconds
			MaxParts = 90, -- the pool's cap
			CritPieces = 6, -- sparks on a critical hit
			CritColor = Color3.fromRGB(255, 236, 150),
			ReducedScale = 0.3, -- pieces times this, at least one, with reduced motion on (UIKit.Reduced())
			FolderName = "FeelFxDebris", -- a folder under workspace, never under the camera (C69 counts its children)
			ModuleWaitSeconds = 5, -- how long ClientMain waits for the FeelFx module
		},
		-- Sky Wars chest refills (Modes.SkyWars.RefillAt) and island chest guarantees (Modes.SkyWars.Guarantee).
		Refill = { Enabled = true },
	} :: GameplayRows,

	-- The Training arena (ui/CONTRACT-polish.md). Read only with Theme.Polish.Enabled. Arena positions are local cells.
	Training = {
		ModeId = "Training",
		-- Config.Gameplay.Fall. Training is not a Modes row, so FallService reads this one by ModeId.
		FallDamage = true,
		ClassAttribute = "TrainingClass", -- on the Player: Modes/Training writes them, the panel reads them
		AttackerAttribute = "TrainingAttacker",
		MaxArenas = 4,
		Resources = 999,
		ResourceFloor = 64, -- spent below this, a resource fills back up to Resources
		MaxDummies = 20, -- 4 tiers and a fighter in each of 4 arenas. Their own pool: MaxBotsPerServer never counts them
		DummyRespawn = 3,
		PlayerRespawn = 2,
		TitleSeconds = 2, -- how long this arena's own titles show
		BedRespawn = 5,
		ChestRefill = 8,
		DummyHomeDistance = 2.5, -- studs knocked off its post before a dummy walks back
		MaxPlacedBlocks = 500, -- free blocks cost nothing and the arena has no timer, so this bounds its parts
		LimitNoticeSeconds = 3, -- at most one block-limit line this often
		LoadoutMode = "BedWars", -- a class trial gets this mode's StartItems, Block Pouch and the like
		StartItem = "WoodSword",
		AttackerItem = "StoneSword",
		AttackerName = "Fighter Bot",
		UpgradeCurrency = "Iron", -- never spent: the Upgrades keeper's rows cost 0 and last for this match
		DpsIdleSeconds = 6, -- a hit after this long starts the meter over
		DpsMinSeconds = 1, -- so the first hit does not read as its whole damage per no time at all
		Tiers = {
			{ Id = "None", Label = "No Armor Dummy", MaxHealth = 100 },
			{ Id = "Chain", Label = "Chain Dummy", Armor = "Chain", MaxHealth = 100 },
			{ Id = "Iron", Label = "Iron Dummy", Armor = "Iron", MaxHealth = 100 },
			{ Id = "Diamond", Label = "Diamond Dummy", Armor = "Diamond", MaxHealth = 100 },
		} :: { { Id: string, Label: string, Armor: string?, MaxHealth: number } },
		Arena = {
			IslandRadius = 8,
			IslandDepth = 1,
			Spawn = Vector3.new(0, 0, 0), -- far enough from the generators that their labels are not in his camera's lap
			DummyCells = {
				Vector3.new(-6, 0, -4),
				Vector3.new(-2, 0, -4),
				Vector3.new(2, 0, -4),
				Vector3.new(6, 0, -4),
			},
			Backstop = { Z = -6, HalfWidth = 5, Height = 2, Block = "Cobble" },
			AttackerCell = Vector3.new(0, 0, -2),
			ShopCell = Vector3.new(-6, 0, 1),
			UpgradesCell = Vector3.new(6, 0, 1),
			Generators = {
				{ Resource = "Iron", X = -3, Z = 5 },
				{ Resource = "Gold", X = -1, Z = 5 },
				{ Resource = "Diamond", X = 1, Z = 5 },
				{ Resource = "Emerald", X = 3, Z = 5 },
			},
			BedCells = { Vector3.new(-6, 1, 4), Vector3.new(-5, 1, 4) },
			BedColor = Color3.fromRGB(255, 85, 85),
			ChestCell = Vector3.new(6, 1, 4),
			-- One of each thing a tool is for, by the south rim, and put back by RESET.
			MineRow = {
				Z = 7,
				FromX = -4,
				Blocks = {
					"Wool",
					"Clay",
					"Wood",
					"EndStone",
					"Obsidian",
					"Dirt",
					"Sand",
					"Log",
					"Glass",
				},
			},
			-- Across a gap: a block to bridge and an edge to fall off.
			VoidIsland = { X = 14, Z = 0, Radius = 3, Depth = 1 },
			BuildMin = Vector3.new(-24, -6, -24),
			BuildMax = Vector3.new(24, 16, 24),
		},
		Gate = {
			Parent = "TrainingYard", -- under Workspace.Map; slice 5 re-dresses it and keeps Name
			Name = "TrainingGate",
			Position = Vector3.new(75, 201.5, -55), -- the floor under its middle: the yard's far end, on the lane between the dummy rows
			Facing = Vector3.new(-1, 0, 0), -- back down the lane, toward the yard's entrance
			PillarBlock = "Log",
			LintelBlock = "Planks",
			PillarOffset = 2, -- cells from the middle
			PillarHeight = 4, -- cells
			SignSize = Vector3.new(18, 5, 0.6),
			SignVariant = "VW_Planks",
			SignColor = Color3.fromRGB(58, 42, 26),
			SignText = "TRAINING",
			SignTextColor = Color3.fromRGB(255, 226, 74),
			SignPixelsPerStud = 40,
			PromptName = "TrainingGatePrompt",
			PromptAction = "Enter",
			PromptObject = "Training Arena",
			PromptRange = 16,
			PromptRangeSlack = 4, -- the server's own check: PromptRange plus this
		},
		Copy = {
			Full = "Training is full. Try again soon.",
			Queued = "Leave the queue first.",
			Failed = "Training could not start. Try again.",
			HotbarFull = "Your hotbar is full!",
			StartTitle = "TRAINING",
			StartSubtitle = "Nothing here is saved. [L] leaves.",
			DiedTitle = "YOU DIED!",
			DiedSubtitle = "Back in a moment.",
			ClassTitle = "CLASS",
			ClassSubtitle = "%s, for this arena only.",
			UpgradeLasts = "It lasts for this arena. Start items come on your next life.",
			UpgradeMax = "That is its top level.",
			UpgradesLabel = "UPGRADES",
			UpgradesCategory = "Upgrades",
			ShopLabel = "ITEM SHOP",
			FreePrice = "FREE",
			RowClass = "Class",
			RowFighter = "Fighter",
			RowBed = "Bed",
			RowDummies = "Dummies",
			On = "On",
			Off = "Off",
			BedBack = "Back soon",
			BlockLimit = "That's the block limit here. Break some to build more.",
		},
		-- The panel on the HUD, in Training only (Controllers.TrainingPanel).
		Panel = {
			DisplayOrder = 6, -- over MatchHud, under the item shop
			GradientKey = "BodyDark",
			Key = Enum.KeyCode.T,
			ButtonTextDesktop = "[T] Training",
			ButtonTextTouch = "Training",
			ButtonPosition = UDim2.fromOffset(8, 8),
			ButtonSize = UDim2.fromOffset(150, 48),
			MeterPosition = UDim2.fromOffset(8, 62),
			MeterSize = UDim2.fromOffset(150, 112),
			-- On a phone the button and the meter follow MatchHud's InfoPanel, which grows with the screen's height;
			-- Theme.Phone.TrainingHud holds their places at 332 px tall, the floor. px right of its Lobby button, px under it.
			PhoneButtonGap = 8,
			PhoneMeterGap = 4,
			Position = UDim2.new(0, 166, 0.5, 0),
			Size = UDim2.fromScale(0.34, 0.84),
			MinSize = Vector2.new(300, 260),
			HeaderHeight = 44,
			TabHeight = 44,
			CellHeight = 48,
			SmallCellHeight = 44,
			ItemColumns = 2,
			ClipColumns = 2,
			RowHeight = 56,
			Padding = 6,
			ScrollBar = 8,
			TabItems = "Items",
			TabClass = "Class",
			TabDummies = "Dummies",
			TabClips = "Clips",
			TabSounds = "Sounds",
			ViewFirst = "VIEW: FIRST PERSON",
			ViewThird = "VIEW: THIRD PERSON",
			ViewButtonWidth = 190,
			ClipEndSeconds = 0.3, -- after a clip that does not loop has run out, before the view comes back
			ClassOn = "Class on: %s",
			ResetText = "RESET DUMMIES",
			ResetHint = "Puts them back at full health. The bed, chest, mine row and meter too.",
			AttackerOn = "FIGHT BACK: ON",
			AttackerOff = "FIGHT BACK: OFF",
			AttackerHint = "One bot comes after you. Turn it off to send it away.",
			StopClip = "STOP CLIP",
			NowPlaying = "Playing: %s",
			NoClip = "Pick a clip. It plays on you.",
			MeterTotal = "Total %s",
			MeterDps = "DPS %s",
			MeterTime = "Time %ss",
			-- Release 4 A2b (Config.Scale.Queue.TrainWhileQueued; off, none of these is built): the Play tab, and
			-- the queue card beside the meter while he is queued: its line, QueueTextHeight px, over LEAVE QUEUE.
			TabPlay = "Play",
			QueueGap = 6, -- px between the meter and the queue card on its right
			QueueTextHeight = 48,
		},
		-- Release 4 A2b: what the queue panels say about Training while Config.Scale.Queue.TrainWhileQueued is on.
		-- %s is a mode's name, as the lobby snapshot gives it. MetaUI's mode card of the queue he is in reads Next
		-- and Waiting; TrainingPanel's queue card reads them too, and its Play tab the rest.
		QueueCopy = {
			Next = "Next %s in %d:%02d - practise while you wait",
			Waiting = "Waiting for %s - practise while you wait",
			Leave = "LEAVE QUEUE",
			Join = "JOIN %s",
			Joined = "LEAVE %s QUEUE",
			PlayHint = "Join a queue and keep practising. Your match takes you out of here when it starts.",
		},
	},

	ArmorLevels = ARMOR_LEVELS,

	-- Hub and meta progression rows (classes, crates, rewards, boards...).
	Meta = require(script.Parent:WaitForChild("MetaConfig")),

	Modes = {
		BedWars = {
			MinPlayers = 2,
			MaxPlayers = 8,
			TeamSize = 2,
			MaxTeams = 4,
			Duration = 20 * 60,
			IslandDistance = 30,
			RespawnTime = 5,
			SuddenDeathAt = 12 * 60,
			FallDamage = true, -- Config.Gameplay.Fall
			Explosives = true, -- Config.Explosives: TNT in this mode's shop, and a placed TNT goes off
			GeneratorPickupRadius = 4.5,
			GeneratorPickupHeight = 7,
			-- LabelHeight: studs above the generator, staggered so neighbours never overlap.
			Generators = {
				Iron = { Interval = 1, Cap = 48, LabelHeight = 3.5 },
				Gold = { Interval = 6, Cap = 12, LabelHeight = 6 },
				Diamond = { Interval = 30, Cap = 4, LabelHeight = 4.5 },
				Emerald = { Interval = 60, Cap = 2, LabelHeight = 4.5 },
			} :: { [string]: { Interval: number, Cap: number, LabelHeight: number } },
			-- Generator labels are sized in studs so they shrink with distance.
			GeneratorLabel = { Width = 5, Height = 1.6, MaxDistance = 60, CountdownFrom = 20 },
			ShopCatalog = {
				{
					Id = "wool",
					Category = "Blocks",
					Item = "Wool",
					Amount = 16,
					Currency = "Iron",
					Cost = 4,
				},
				{
					Id = "clay",
					Category = "Blocks",
					Item = "Clay",
					Amount = 16,
					Currency = "Iron",
					Cost = 12,
				},
				{
					Id = "glass",
					Category = "Blocks",
					Item = "Glass",
					Amount = 4,
					Currency = "Iron",
					Cost = 12,
				},
				{
					Id = "endstone",
					Category = "Blocks",
					Item = "EndStone",
					Amount = 12,
					Currency = "Iron",
					Cost = 24,
				},
				{
					Id = "wood",
					Category = "Blocks",
					Item = "Wood",
					Amount = 16,
					Currency = "Gold",
					Cost = 4,
				},
				{
					Id = "obsidian",
					Category = "Blocks",
					Item = "Obsidian",
					Amount = 4,
					Currency = "Emerald",
					Cost = 4,
				},
				{
					Id = "stonesword",
					Category = "Melee",
					Item = "StoneSword",
					Currency = "Iron",
					Cost = 10,
				},
				{
					Id = "ironsword",
					Category = "Melee",
					Item = "IronSword",
					Currency = "Gold",
					Cost = 7,
				},
				{
					Id = "diamondsword",
					Category = "Melee",
					Item = "DiamondSword",
					Currency = "Emerald",
					Cost = 4,
				},
				{
					Id = "chainarmor",
					Category = "Armor",
					Name = "Chainmail Armor",
					Armor = "Chain",
					Currency = "Iron",
					Cost = 24,
					Color = Color3.fromRGB(160, 160, 170),
				},
				{
					Id = "ironarmor",
					Category = "Armor",
					Name = "Iron Armor",
					Armor = "Iron",
					Currency = "Gold",
					Cost = 12,
					Color = Color3.fromRGB(220, 220, 220),
				},
				{
					Id = "diamondarmor",
					Category = "Armor",
					Name = "Diamond Armor",
					Armor = "Diamond",
					Currency = "Emerald",
					Cost = 6,
					Color = Color3.fromRGB(90, 230, 230),
				},
				{
					Id = "shears",
					Category = "Tools",
					Item = "Shears",
					Currency = "Iron",
					Cost = 20,
				},
				{
					Id = "woodpick",
					Category = "Tools",
					Item = "WoodPickaxe",
					Currency = "Iron",
					Cost = 10,
				},
				{
					Id = "ironpick",
					Category = "Tools",
					Item = "IronPickaxe",
					Currency = "Gold",
					Cost = 3,
				},
				{
					Id = "diamondpick",
					Category = "Tools",
					Item = "DiamondPickaxe",
					Currency = "Gold",
					Cost = 6,
				},
				{ Id = "axe", Category = "Tools", Item = "IronAxe", Currency = "Iron", Cost = 12 },
				{
					Id = "gapple",
					Category = "Utility",
					Item = "GoldenApple",
					Currency = "Gold",
					Cost = 3,
				},
			} :: { ShopEntry },
		},

		SkyWars = {
			MinPlayers = 2,
			MaxPlayers = 8,
			Duration = 8 * 60,
			CageTime = 5,
			IslandRing = 22,
			LootRollsMin = 3,
			LootRollsMax = 5,
			ChestHoldDuration = 0.25,
			ChestRange = 10,
			ChestRangeSlack = 2, -- server range check for prompt and bot opens (ChestRange + this)
			FallDamage = true, -- Config.Gameplay.Fall; the cage floor is 3 blocks up, which deals nothing
			-- Config.Gameplay.Refill: seconds after the match starts (match.StartedAt, the clock CageTime counts on) at
			-- which every chest is full again. Studio's harness can name its own in match.Data.RefillAt.
			RefillAt = { 180, 330 } :: { number },
			RefillCopy = {
				Title = "CHESTS REFILLED",
				Subtitle = "Every chest has new loot.",
				Line = "Refill in ", -- the scoreboard line, before the time left
				Seconds = 2, -- how long the title shows
			} :: RefillCopy,
			-- Config.Gameplay.Refill: an island chest (never the middle's) gives these first, each from IslandLoot's own
			-- rows by weight, then rolls as before: a sword, at least Blocks blocks of one kind and an armour piece.
			Guarantee = { Sword = true, Blocks = 32, Armour = true } :: SkyWarsGuarantee,
			IslandLoot = {
				{ Item = "Wood", Min = 16, Max = 32, Weight = 10 },
				{ Item = "Cobble", Min = 16, Max = 32, Weight = 10 },
				{ Item = "StoneSword", Weight = 7 },
				{ Item = "IronSword", Weight = 3 },
				{ Item = "WoodPickaxe", Weight = 5 },
				{ Item = "IronAxe", Weight = 3 },
				{ Item = "Steak", Min = 2, Max = 5, Weight = 6 },
				{ Item = "GoldenApple", Min = 1, Max = 1, Weight = 2 },
				{ Armor = "Chain", Weight = 5 },
				{ Armor = "Iron", Weight = 2 },
			} :: { LootEntry },
			CenterLoot = {
				{ Item = "Wood", Min = 24, Max = 48, Weight = 6 },
				{ Item = "IronSword", Weight = 6 },
				{ Item = "DiamondSword", Weight = 3 },
				{ Item = "IronPickaxe", Weight = 4 },
				{ Item = "DiamondPickaxe", Weight = 2 },
				{ Item = "GoldenApple", Min = 1, Max = 3, Weight = 5 },
				{ Item = "Obsidian", Min = 4, Max = 8, Weight = 2 },
				{ Armor = "Iron", Weight = 5 },
				{ Armor = "Diamond", Weight = 2 },
			} :: { LootEntry },
		},

		Duels = {
			MinPlayers = 2,
			MaxPlayers = 2,
			Duration = 3 * 60,
			Grace = 3,
			Armor = 0.4,
			GoldenApples = 3,
			FallDamage = true, -- Config.Gameplay.Fall; a flat floor, so nothing falls far today
		},

		TNTRun = {
			MinPlayers = 2,
			MaxPlayers = 12,
			Duration = 5 * 60,
			Grace = 3,
			DropDelay = 0.45,
			Size = 12, -- floor spans -Size..Size
		},

		Spleef = {
			MinPlayers = 2,
			MaxPlayers = 12,
			Duration = 5 * 60,
			Grace = 3,
			Size = 10,
		},

		MurderMystery = {
			MinPlayers = 3,
			MaxPlayers = 12,
			Duration = 4 * 60,
			KnifeDelay = 10,
			GoldInterval = 4,
			MaxGoldOnMap = 12,
			GoldForBow = 10,
			Size = 15,
			PickupRange = 6, -- studs from the root; rejects spoofed touches
			KnifeDamage = 1000,
			BowDamage = 1000,
		},
	},

	-- Release 3 Wave 2, the Bed Wars loop (scratchpad r3w2/contract.md). Off, every file behaves as the build before it.
	-- A feature runs only while Enabled here and its own Enabled are both true, read at each use. Upgrades are bought
	-- once per team from Bed Wars' own shopkeeper, Tiers speed the Diamond and Emerald generators up at At seconds after
	-- the match starts, and PlayAgain is the elimination and end titles' button back into the same mode's queue.
	Loop = {
		Enabled = true, -- Wave 2's master switch: the Game Master writes it last, after C171's loop marks pass
		-- Studio only: with this ReplicatedStorage attribute true, a Studio session runs as though Enabled were true
		-- (C171 before the last write). Live servers and clients never read it.
		PreviewAttribute = "LoopPreview",
		Upgrades = {
			Enabled = true,
			Currency = "Diamond",
			Category = "Upgrades", -- the shop tab they show under
			Rows = {
				{
					Id = "keen",
					Name = "Keen Blades",
					Cost = 4,
					Effect = "SwordBonus", -- Value is added to a sword's damage
					Value = 5,
					Blurb = "+5 damage on every sword for your team",
				},
				{
					Id = "plating1",
					Name = "Team Plating I",
					Cost = 2,
					Effect = "Plating", -- melee damage taken times (1 - Value), the highest level owned
					Value = 0.08,
					Level = 1,
					Blurb = "Your team takes 8% less melee damage",
				},
				{
					Id = "plating2",
					Name = "Team Plating II",
					Cost = 4,
					Effect = "Plating",
					Value = 0.16,
					Level = 2,
					Requires = "plating1",
					Blurb = "Your team takes 16% less melee damage",
				},
				{
					Id = "forge",
					Name = "Forge Boost",
					Cost = 4,
					Effect = "Forge", -- the team's Resources generators' intervals divide by Value
					Value = 1.5,
					Resources = { "Iron", "Gold" },
					Blurb = "Your Iron and Gold come 50% faster",
				},
			},
			Copy = {
				Bought = "%s bought %s for the team", -- the buyer's name, the upgrade's Name; shown to his team
				Owned = "Your team already has %s.",
				NeedsFirst = "Your team needs %s first.",
				Seconds = 2.5, -- how long the team's title shows
			},
		},
		-- At: seconds after the match starts (match.StartedAt). Studio's harness can name its own in match.Data.TierAt.
		Tiers = {
			Enabled = true,
			Steps = {
				{
					At = 240,
					Diamond = 22,
					Emerald = 45,
					Title = "Generators upgraded",
					Sub = "Diamond II and Emerald II",
					Name = "Tier II", -- on the scoreboard's Next line
				},
				{
					At = 480,
					Diamond = 15,
					Emerald = 30,
					Title = "Generators upgraded",
					Sub = "Diamond III and Emerald III",
					Name = "Tier III",
				},
			},
			TitleSeconds = 3,
			Line = "Next: %s in ", -- the next event's Name, then the time left
			SuddenDeathName = "Sudden Death", -- the Next line's event once every step is done
		},
		PlayAgain = {
			Enabled = true,
			Label = "Play again",
			ShowSeconds = 8, -- at most this long, and never past its title
		},
	} :: LoopRows,

	-- Release 3 Wave 3, TNT (scratchpad r3w2/contract.md). Off, a TNT block is the inert block it always was. Only a mode
	-- whose Modes row says Explosives = true sells it and lets it go off: Bed Wars. Placed, it is primed, flashes and
	-- goes off after Fuse. It breaks player-placed blocks within RadiusBlocks whose Resistance its power beats there,
	-- never through a block whose Resistance is math.huge, and hurts and throws the characters within that radius.
	Explosives = {
		Enabled = true, -- Wave 3's master switch: a one-row write of its own, after C171's Tnt marks pass
		-- Studio only, as Loop.PreviewAttribute.
		PreviewAttribute = "ExplosivesPreview",
		Block = "TNT", -- the block a placement primes (Shared.Blocks)
		DamageSource = "explosion", -- the "Damage" event's source for a blast
		Fuse = 3, -- seconds from the placement
		FlashEvery = 0.25, -- seconds between two flashes while it is primed
		FlashColor = Color3.fromRGB(255, 255, 255),
		FlashMaterial = Enum.Material.Neon,
		RadiusBlocks = 3,
		Power = 4, -- a block breaks when Power * (1 - distance / RadiusBlocks) beats its Resistance
		Damage = 60, -- at the middle, falling off to 0 at the radius
		SelfScale = 0.5, -- the one who placed it takes this much of it
		KnockOut = 45, -- studs a second, away from the middle
		KnockUp = 30,
		RayStepBlocks = 0.25, -- how far apart the shield test samples the line to each block
		Resistance = { -- a missing type counts as 0
			Wool = 0,
			Clay = 1,
			Wood = 1.5,
			EndStone = 2.5, -- breaks only point-blank: 4 x (1 - 1/3) = 2.67
			Glass = math.huge, -- immune, and it shields what lies behind it
			Obsidian = math.huge,
		},
		Shop = {
			Id = "tnt",
			Category = "Utility",
			Item = "TNT",
			Amount = 1,
			Currency = "Gold",
			Cost = 4,
		},
	} :: ExplosivesRows,

	-- Release 4 Wave A, 50 players with no one left waiting (scratchpad r4wa/contract.md). Off, every file behaves as
	-- the build before it. A feature runs only while Enabled here and its own Enabled are both true, read at each use.
	Scale = {
		Enabled = true, -- Wave A's master switch: the Game Master writes it last, after C172 and the LoadHarness readings
		-- Studio only: with this ReplicatedStorage attribute true, a Studio session runs as though Enabled were true
		-- (C172 before the last write). Live servers and clients never read it.
		PreviewAttribute = "ScalePreview",
		-- QueueService. When a countdown runs out, MultiLaunch starts every match the queue can fill in that update (one
		-- of up to MaxPlayers, then another while the rest still reach the mode's minimum), not one per mode per update.
		-- Players a launch leaves under the minimum get LeftoverSeconds, then launch with the bots they need at once.
		Queue = {
			Enabled = true,
			LeftoverSeconds = 4, -- the leftover countdown, in place of a fresh QueueCountdown plus FillAfterSeconds
			MultiLaunch = true,
			-- A2b, waiting from Training (scratchpad r4wa2/contract.md): a queued player may enter Training and a
			-- player in his own Training may queue. The launch that takes him waits while his Training is still
			-- starting, then takes him out through Training's own leave (the arena closes, nothing of it is saved).
			TrainWhileQueued = true,
			-- Seconds a launch waits, in all, for its picks' Trainings to finish starting (one wait per launch,
			-- however many enter Training in turn), and the most a Training's start keeps him queued. Past them the
			-- picks still starting leave the queue, as a player in any other match does, so no queue waits on
			-- Training for ever.
			TrainingHoldSeconds = 10,
		},
		-- BotService. Every fill counts the hub bots as free seats, since Acquire evicts them for a match first (buglist
		-- Q1-2), and the pool's last Reserve seats go only to the bots a queue needs to reach its mode's own MinPlayers,
		-- so a busy server keeps seats for a group a launch left under it.
		Bots = {
			Enabled = true,
			Reserve = 4, -- seats: two leftover groups at once, Murder Mystery's (2 bots to its 3) included
		},
		-- MatchService. Arena slots Spacing studs apart on X, in place of ArenaSpacing: over the 1024-stud
		-- StreamingTargetRadius plus an arena's ~150-stud radius, so a client streams only its own arena. A multiple of
		-- BLOCK (1401 = 467 cells), so every slot's origin sits on the block grid.
		Arenas = {
			Enabled = true,
			Spacing = 1401,
		},
		-- A4 (BuildBudget; scratchpad r4wa4/contract.md). Every arena loading or closing at once shares BudgetMs of
		-- each server frame: its blocks, props, bodies and decor while it loads (Build, Setup, dress, spawns) and its
		-- parts while it clears; a closing arena keeps its slot until its last part is gone. MatchService reads the
		-- switch at each Start, and a match keeps the pacing it started with.
		Build = {
			Enabled = true, -- A4's own switch: off, every arena loads and closes as before (a one-line undo)
			BudgetMs = 4, -- milliseconds of each server frame, shared by every arena loading or closing
			CloseWaitSeconds = 30, -- the most a close waits for a cancelled build to stop before it clears anyway
		},
	} :: ScaleRows,

	-- Release 4 Wave B, maps fitted to the movement (scratchpad r4wb/contract.md). Off, every map, decor set, bot and
	-- check is the build before it. ServerScriptService.Server.MapRows is the one reader of these rows: a match reads
	-- Enabled once, as its Build starts (MapRows.Pin), and keeps that map, its decor set and its rows until it closes.
	MapFit = {
		Enabled = false, -- Wave B's master switch: the Game Master writes it last, after C173, C124 and the Wave B reruns
		-- Studio only: with this ReplicatedStorage attribute true, a Studio session runs as though Enabled were true
		-- (read once, as Config loads). Live servers and clients never read it.
		PreviewAttribute = "MapFitPreview",
		-- Wave C: a B map of these modes is built of merged boxes, one Part a one-layer rectangle of one block type,
		-- with a VoxelService record for every cell (never a bed, never a placed block). Pinned at each Build with the
		-- map. A Bed Wars B map is only ever built merged: with this off it builds the A map (the interlock).
		Merge = {
			Enabled = true, -- Wave C's own switch: off, a Wave B Bed Wars match builds the A map (a one-line undo)
			Modes = { BedWars = true },
			Blocks = { Grass = true, Dirt = true, Stone = true }, -- the only block types a box holds
			TileParity = "odd", -- every box extent odd on each axis, as Meta.ArenaDecor.BlockIsle's
		},
		DecorStore = "ArenaDecorB", -- ServerStorage: the sets of the B maps whose rows say DecorSet "B"
		-- Bundled HUB-WALLCLOCK-STUCK: a hub walk that closed this many studs on its goal within WalkTimeSlack is still
		-- going, whatever the clock. Read by Bots.Brains.Hub at each tick, only while Enabled.
		HubProgressStuds = 1,
		-- A: the maps live at v806 (Build's literals, Config.Modes and Config.Training rows); nothing builds from them,
		-- and MapHarness C173 proves they describe the real A build. B: Wave B's maps, read inside each B Build.
		Maps = {
			BedWars = {
				A = {
					TeamRadius = 6,
					TeamDepth = 4,
					IslandDistance = 30,
					CentreRadius = 6,
					CentreDepth = 4,
					DiamondRadius = 3,
					DiamondDepth = 3,
					DiamondCell = 19,
					Spawn = Vector3.new(0, 0, 0),
					BedA = Vector3.new(3, 0, 0),
					BedB = Vector3.new(3, 0, 1),
					Iron = Vector3.new(5, 0, 0),
					Gold = Vector3.new(5, 0, 2),
					Kiosk = Vector3.new(1, 0, -4),
					KioskFaces = "Spawn",
					Emeralds = { Vector3.new(-2, 0, 0), Vector3.new(2, 0, 0) },
					BuildMin = Vector3.new(-48, -12, -48),
					BuildMax = Vector3.new(48, 24, 48),
					DecorSet = "A",
				},
				B = {
					TeamRadius = 9,
					TeamDepth = 4,
					IslandDistance = 35,
					CentreRadius = 8,
					CentreDepth = 4,
					DiamondRadius = 5,
					DiamondDepth = 3,
					DiamondCell = 22,
					Spawn = Vector3.new(-3, 0, 0),
					BedA = Vector3.new(0, 0, 0),
					BedB = Vector3.new(0, 0, 1),
					Iron = Vector3.new(2, 0, 0),
					Gold = Vector3.new(1, 0, -2),
					Kiosk = Vector3.new(0, 0, -3),
					KioskFaces = "Spawn",
					Emeralds = { Vector3.new(-2, 0, 0), Vector3.new(2, 0, 0) },
					BuildMin = Vector3.new(-56, -12, -56),
					BuildMax = Vector3.new(56, 24, 56),
					DecorSet = "B",
				},
			},
			SkyWars = {
				A = {
					IslandRadius = 3,
					IslandDepth = 3,
					ChestOffset = 2,
					TreeOffset = 2,
					CentreRadius = 6,
					CentreDepth = 5,
					RingFixed = 22,
					CentreChests = {
						Vector3.new(2, 0, 2),
						Vector3.new(-2, 0, 2),
						Vector3.new(2, 0, -2),
						Vector3.new(-2, 0, -2),
					},
					PillarHeight = 3,
					CageY = 3,
					BuildMin = Vector3.new(-40, -12, -40),
					BuildMax = Vector3.new(40, 30, 40),
					BridgeMinBlocks = 12,
					DecorSet = "A",
				},
				B = {
					IslandRadius = 5,
					IslandDepth = 2,
					ChestOffset = 2,
					TreeOffset = 3,
					CentreRadius = 7,
					CentreDepth = 4,
					RingGapBlocks = 11,
					CentreGapBlocks = 8,
					CentreChests = {
						Vector3.new(2, 0, 2),
						Vector3.new(-2, 0, 2),
						Vector3.new(2, 0, -2),
						Vector3.new(-2, 0, -2),
					},
					PillarHeight = 3,
					CageY = 3,
					BuildMin = Vector3.new(-40, -12, -40),
					BuildMax = Vector3.new(40, 30, 40),
					BridgeMinBlocks = 25,
					DecorSet = "A",
				},
			},
			Training = {
				A = {
					IslandRadius = 8,
					IslandDepth = 1,
					VoidGap = 2,
					VoidRadius = 3,
					VoidDepth = 1,
					VoidZ = 0,
					Backstop = { Z = -6, HalfWidth = 5, Height = 2, Block = "Cobble" },
					LedgeCells = {},
					BuildMin = Vector3.new(-24, -6, -24),
					BuildMax = Vector3.new(24, 16, 24),
					DecorSet = "A",
				},
				B = {
					IslandRadius = 8,
					IslandDepth = 1,
					VoidGap = 6,
					VoidRadius = 3,
					VoidDepth = 1,
					VoidZ = 0,
					Backstop = { Z = -6, HalfWidth = 7, Height = 2, Block = "Cobble" },
					LedgeCells = {
						Vector3.new(-7, 0, -6),
						Vector3.new(-6, 0, -6),
						Vector3.new(6, 0, -6),
						Vector3.new(7, 0, -6),
					},
					BuildMin = Vector3.new(-24, -6, -24),
					BuildMax = Vector3.new(24, 16, 24),
					DecorSet = "B",
				},
			},
		},
	} :: MapFitRows,

	-- Server bots: clearly tagged [BOT] participants that play by the same server
	-- rules as players. They never touch DataStore, Wins or Kills.
	Bots = {
		Enabled = true, -- master switch
		FillEnabled = true, -- live queues fill empty seats with bots
		FillInStudio = true, -- Studio queues fill like live; the harness can still turn fill off
		StudioQueueBots = 0, -- Studio only: bots added at once to every queue join
		-- Game feel: how long a lone player waits before [BOT] seats show. Launch fills anyway
		-- (BotService.LaunchFill), so this need not be shorter than QueueCountdown.
		FillAfterSeconds = 8,
		FillTo = {
			BedWars = 4,
			SkyWars = 4,
			Duels = 2,
			TNTRun = 4,
			Spleef = 4,
			MurderMystery = 5,
		} :: { [string]: number },
		MaxBotsPerMatch = 6,
		MaxBotsPerServer = 16,
		EndWhenNoRealPlayers = true, -- never run a bot-only live match
		OrphanReleaseSeconds = 10, -- a bot outside every match this long is released
		KillsOnBotsCount = false, -- lifetime Kills cannot be farmed on bots
		MinRealOpponentsForWin = 1, -- a saved Win needs a real opponent at the start
		NamePrefix = "[BOT] ",
		Names = {
			"Ember",
			"Pixel",
			"Cobble",
			"Flint",
			"Moss",
			"Basalt",
			"Birch",
			"Dusk",
			"Frost",
			"Gravel",
			"Onyx",
			"Pebble",
			"Rook",
			"Slate",
			"Tinder",
			"Ash",
		} :: { string },
		-- Fallback only when a Meta.Character look row is missing.
		BodyColors = {
			Skin = Color3.fromRGB(242, 201, 160),
			Legs = Color3.fromRGB(58, 58, 82),
			Torso = Color3.fromRGB(138, 138, 138),
		},
		WalkAnimationId = "", -- bots animate through AnimationPlayer like everyone else
		Seed = 0, -- 0 = time-seeded; the harness seeds for repeatable runs
		TickInterval = 0.2, -- brain loop, 5 Hz
		WalkSpeed = 14, -- players at 16 can outrun a bot
		BridgeWalkSpeed = 8,
		BridgeCenterTolerance = 1, -- studs from the floor cell centre before placing (R6 MoveTo stops ~0.8 short)
		PlaceInterval = 0.3,
		BreakSlackSeconds = 0.05,
		ReactionSeconds = 0.35, -- first sight to first swing or shot
		AttackRange = 9, -- inside the server's melee reach
		SwingInterval = 0.6,
		EatBelowHealth = 35,
		EatCooldown = 5,
		AimSpreadDegrees = 4,
		SightRange = 60,
		DefendRadius = 15,
		StuckMoveStuds = 1, -- a walking bot that goes less than this across the ground in StuckSeconds is stuck
		StuckSeconds = 0.6,
		StuckJumps = 2, -- jumps in a row that did not free a stuck bot before it sidesteps
		StuckSidestepCells = 1, -- whole blocks a sidestep goes, across the bot's way
		StuckSidestepSeconds = 0.6, -- how long a sidestep walks before the bot heads for its goal again
		MoveTimeoutSeconds = 4,
		ArriveDistance = 2, -- studs from a goal that count as arrived
		PathAgentRadius = 2,
		PathAgentHeight = 5,
		PathRecomputeSeconds = 1.5,
		PathRepathDistance = 6,
		PathComputesPerSecond = 6, -- server-wide token bucket
		PathWaypointReach = 2.5, -- studs from a waypoint before taking the next
		BedWars = {
			WoolEntryId = "wool",
			WoolIronCost = 4,
			WoolPurchases = 3,
			WoolTarget = 48,
			-- BOT-RUSH-PACE (Aiden 2026-11-14, "Soften the start"): a bot with its wool
			-- waits at its team spawn, off the iron pad, defending, until its match has
			-- been Playing this long, then bridges (Brains.BedWars.RushAfter). Harness
			-- matches never hold.
			RushAfterSeconds = 60,
			-- A real player still in the match at this AccountLevel or lower, or with
			-- none yet, is new: while one is, the hold is NewPlayerRushAfterSeconds.
			NewPlayerMaxLevel = 2,
			NewPlayerRushAfterSeconds = 120,
		},
		SkyWars = { BridgeMinBlocks = 12, IslandChestRadius = 4 },
		TNTRun = { WaypointRadiusCells = 5, RepickSeconds = 1.2, PickAttempts = 12 },
		Spleef = { BreaksPerSecond = 3, ChaseDistance = 9, HoleOvershoot = 1.5 },
		MurderMystery = {
			FleeRadius = 20,
			GoldSearchRadius = 80,
			FleeDistance = 12,
			GoldAwayDot = 0.3,
		},
		Harness = {
			LogLimit = 200,
			ReportEntries = 50,
			StartWaitSeconds = 15,
			LobbyWaitSeconds = 3,
		},
	},

	MinPlayersFor = function(modeMin: number): number
		if IS_STUDIO and ALLOW_SOLO_IN_STUDIO then
			return 1
		end
		return modeMin
	end,
}

-- Release 3 Wave 1 (scratchpad r3w1/contract.md section 4): Studio's preview of the master switch. Only a
-- Studio session reads the attribute, so a publish while it is set still ships the switch row as written.
-- It runs before the Polish block below, so HitCrit and Audio.Combat.CritRow see the preview too.
if
	IS_STUDIO
	and game:GetService("ReplicatedStorage"):GetAttribute(Config.Gameplay.PreviewAttribute)
		== true
then
	Config.Gameplay.Enabled = true
end

-- Release 3 Waves 2 and 3 (scratchpad r3w2/contract.md section 1): Studio's previews of Loop's and Explosives' master
-- switches, as Gameplay's above. Only a Studio session reads these attributes, once, as Config loads.
if IS_STUDIO then
	local replicated = game:GetService("ReplicatedStorage")
	if replicated:GetAttribute(Config.Loop.PreviewAttribute) == true then
		Config.Loop.Enabled = true
	end
	if replicated:GetAttribute(Config.Explosives.PreviewAttribute) == true then
		Config.Explosives.Enabled = true
	end
end

-- Release 4 Wave A (scratchpad r4wa/contract.md section 1): Studio's preview of Scale's master switch, as Loop's above.
-- Only a Studio session reads the attribute, once, as Config loads.
if
	IS_STUDIO
	and game:GetService("ReplicatedStorage"):GetAttribute(Config.Scale.PreviewAttribute) == true
then
	Config.Scale.Enabled = true
end

-- Release 4 Wave B (scratchpad r4wb/contract.md section 1): Studio's preview of MapFit's master switch, as Scale's
-- above. Only a Studio session reads the attribute, once, as Config loads.
if
	IS_STUDIO
	and game:GetService("ReplicatedStorage"):GetAttribute(Config.MapFit.PreviewAttribute)
		== true
then
	Config.MapFit.Enabled = true
end

-- Clip rows: layer, priority, fades, loop and mask (joint names) per clip.
do
	local anim = Config.Anim
	local all = anim.Joints
	local rs, ls, neck, root = "Right Shoulder", "Left Shoulder", "Neck", "RootJoint"
	local function clipRow(
		layer: string,
		fadeIn: number,
		fadeOut: number,
		loop: boolean,
		mask: { string }
	): { [string]: any }
		return {
			Layer = layer,
			Priority = table.find(anim.Layers, layer) or 1,
			FadeIn = fadeIn,
			FadeOut = fadeOut,
			Loop = loop,
			Mask = mask,
		}
	end
	local rows = anim.ClipRows
	rows.Idle = clipRow("Base", 0.2, 0.2, true, all)
	rows.Walk = clipRow("Base", 0.15, 0.15, true, all)
	rows.Run = clipRow("Base", 0.15, 0.15, true, all)
	rows.Jump = clipRow("Base", 0.08, 0.08, false, all)
	rows.Jump.Next = "Fall"
	rows.Fall = clipRow("Base", 0.12, 0.12, true, all)
	rows.Sneak = clipRow("Base", 0.15, 0.15, true, all)
	rows.HoldItem = clipRow("Hold", 0.1, 0.1, true, { rs })
	rows.HoldSword = clipRow("Hold", 0.1, 0.1, true, { rs })
	rows.HoldBlock = clipRow("Hold", 0.1, 0.1, true, { rs })
	rows.HoldBow = clipRow("Hold", 0.12, 0.12, true, { rs, ls, neck })
	rows.Swing = clipRow("Action", 0.04, 0.08, false, { rs, root, neck })
	rows.BowDraw = clipRow("Action", 0.06, 0.06, false, { rs, ls, neck })
	rows.BowDraw.HoldLast = true
	rows.BowRelease = clipRow("Action", 0.03, 0.03, false, { rs, ls })
	rows.BowRelease.Next = "BowDraw"
	rows.Eat = clipRow("Action", 0.08, 0.08, false, { rs, neck })
	rows.BlockPlace = clipRow("Action", 0.04, 0.04, false, { rs })
	rows.BlockMine = clipRow("Action", 0.06, 0.06, true, { rs, root })
	rows.HitFlinch = clipRow("React", 0.03, 0.03, false, { root, neck })
	rows.Death = clipRow("Death", 0.05, 0.05, false, all)
	rows.Death.HoldLast = true
	rows.Pose_Mannequin = clipRow("Base", 0, 0, true, all)
	rows.Pose_Victory = clipRow("Base", 0, 0, true, all)

	-- The voxel animation pack (reports/v1/experience-designer-voxel-pack.md). Rows and cue numbers exist only
	-- with the switch on: AnimationPlayer builds CFrames for any clip with a row, and with the switch off the
	-- old clips and cue numbers must be exactly today's. New cue numbers are appended, never reordered.
	-- HoldForever: a held last frame stays until something replaces it. StopOnMove: a clip that owns the legs
	-- fades once the rig moves, after MoveGrace seconds of the clip, or his feet would slide. YieldsToAction: a
	-- reaction on a layer above Action that fades as soon as he acts, so it never hides a swing.
	local theme = require(script.Parent:WaitForChild("Theme"))
	if theme.Polish.Enabled then
		-- The bow's cue is the release. How the arrow ends comes later and moves nobody's arm.
		anim.CueResults.Shoot = { "release" }
		-- The polish round's sound (ui/audio-kit-polish.json, ui/CONTRACT-polish.md). Every row has one Id, here, so a swap
		-- is one change. Controllers.AudioMix reads these, and Shared.AudioAlternates holds what else could go in each row.
		-- Space: 2D plays everywhere; 3D from a point, past RollMax it doesn't start. Self2D: the local player's own use is
		-- 2D. Gap: least seconds between two plays from one source. Jitter: a random speed spread. StopAfter: seconds into
		-- the sound where it fades out and stops. Step: counted against Limits.StepVoices.
		Config.Audio = {
			Rows = {
				MusicHub = {
					Id = "rbxassetid://1840449775",
					Volume = 0.45,
					Speed = 1,
					Group = "Music",
					Space = "2D",
					Gap = 0,
					Loop = true,
				},
				MusicMatch = {
					Id = "rbxassetid://1842314686",
					Volume = 0.38,
					Speed = 1,
					Group = "Music",
					Space = "2D",
					Gap = 0,
					Loop = true,
				},
				AmbWind = {
					Id = "rbxassetid://9116258071",
					Volume = 0.35,
					Speed = 1,
					Group = "Ambience",
					Space = "2D",
					Gap = 0,
					Loop = true,
				},
				AmbCrickets = {
					Id = "rbxassetid://9112764891",
					Volume = 0.22,
					Speed = 1,
					Group = "Ambience",
					Space = "2D",
					Gap = 0,
					Loop = true,
				},
				AmbFire = {
					Id = "rbxassetid://9112780462",
					Volume = 0.8,
					Speed = 1,
					Group = "Ambience",
					Space = "3D",
					Gap = 0,
					RollMin = 6,
					RollMax = 36,
					Loop = true,
				},
				AmbPortal = {
					Id = "rbxassetid://9125636597",
					Volume = 0.7,
					Speed = 1,
					Group = "Ambience",
					Space = "3D",
					Gap = 0,
					RollMin = 9,
					RollMax = 75,
					Loop = true,
				},
				AmbGenerator = {
					Id = "rbxassetid://9116389876",
					Volume = 0.6,
					Speed = 1,
					Group = "Ambience",
					Space = "3D",
					Gap = 0,
					RollMin = 6,
					RollMax = 48,
					Loop = true,
				},
				KeeperClink = {
					Id = "rbxassetid://9125361455",
					Volume = 0.5,
					Speed = 1,
					Group = "Ambience",
					Space = "3D",
					Gap = 0.25,
					RollMin = 9,
					RollMax = 75,
				},
				StepGrass1 = {
					Id = "rbxasset://sounds/grass.mp3",
					Volume = 0.3,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepGrass2 = {
					Id = "rbxasset://sounds/grass2.mp3",
					Volume = 0.3,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepGrass3 = {
					Id = "rbxasset://sounds/grass3.mp3",
					Volume = 0.3,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepStone1 = {
					Id = "rbxasset://sounds/stone.mp3",
					Volume = 0.3,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepStone2 = {
					Id = "rbxasset://sounds/stone2.mp3",
					Volume = 0.3,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepStone3 = {
					Id = "rbxasset://sounds/stone3.mp3",
					Volume = 0.3,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepWood1 = {
					Id = "rbxassetid://9120880314",
					Volume = 0.3,
					Speed = 1.15,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					StopAfter = 0.32,
					Step = true,
				},
				StepWood2 = {
					Id = "rbxassetid://9120880564",
					Volume = 0.3,
					Speed = 1.2,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					StopAfter = 0.32,
					Step = true,
				},
				StepDirt1 = {
					Id = "rbxassetid://9118598279",
					Volume = 0.26,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepDirt2 = {
					Id = "rbxassetid://9118598470",
					Volume = 0.26,
					Speed = 1.15,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepWool1 = {
					Id = "rbxassetid://9114523161",
					Volume = 0.3,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepWool2 = {
					Id = "rbxassetid://9114523351",
					Volume = 0.3,
					Speed = 1.15,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepSand1 = {
					Id = "rbxassetid://9118768256",
					Volume = 0.24,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					StopAfter = 0.35,
					Step = true,
				},
				StepSand2 = {
					Id = "rbxassetid://9118768193",
					Volume = 0.24,
					Speed = 1.15,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					StopAfter = 0.35,
					Step = true,
				},
				StepGlass1 = {
					Id = "rbxasset://sounds/ice.mp3",
					Volume = 0.22,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				StepGlass2 = {
					Id = "rbxasset://sounds/ice2.mp3",
					Volume = 0.22,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.06,
					Step = true,
				},
				Jump = {
					Id = "rbxasset://sounds/action_jump.mp3",
					Volume = 0.22,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.2,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.04,
				},
				LandSoft = {
					Id = "rbxasset://sounds/action_jump_land.mp3",
					Volume = 0.3,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.2,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.04,
				},
				LandHard = {
					Id = "rbxassetid://9113481839",
					Volume = 0.55,
					Speed = 0.9,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.25,
					RollMin = 8,
					RollMax = 50,
					Self2D = true,
					Jitter = 0.04,
				},
				Hurt = {
					Id = "rbxasset://sounds/ouch.ogg",
					Volume = 0.5,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.35,
					RollMin = 8,
					RollMax = 60,
					Self2D = true,
					Jitter = 0.04,
				},
				Death = {
					Id = "rbxasset://sounds/uuhhh.mp3",
					Volume = 0.6,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0,
					RollMin = 10,
					RollMax = 70,
					Self2D = true,
				},
				SwingSword = {
					Id = "rbxassetid://9126013644",
					Volume = 0.45,
					Speed = 1.05,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 50,
					Self2D = true,
					Jitter = 0.05,
				},
				SwingFist = {
					Id = "rbxassetid://9120729007",
					Volume = 0.35,
					Speed = 1.2,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.15,
					RollMin = 6,
					RollMax = 40,
					Self2D = true,
					Jitter = 0.05,
				},
				HitSword = {
					Id = "rbxassetid://9113500009",
					Volume = 0.75,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 8,
					RollMax = 70,
					Self2D = true,
					Jitter = 0.05,
				},
				HitFist = {
					Id = "rbxassetid://9113520887",
					Volume = 0.7,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 8,
					RollMax = 60,
					Self2D = true,
					Jitter = 0.05,
				},
				HitArmour = {
					Id = "rbxassetid://9119072660",
					Volume = 0.6,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 8,
					RollMax = 70,
					Self2D = true,
					Jitter = 0.05,
				},
				BowDraw = {
					Id = "rbxassetid://9125407249",
					Volume = 0.45,
					Speed = 1.04,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.5,
					RollMin = 6,
					RollMax = 50,
					Self2D = true,
				},
				BowRelease = {
					Id = "rbxassetid://9126013382",
					Volume = 0.55,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.1,
					RollMin = 8,
					RollMax = 70,
					Self2D = true,
					Jitter = 0.04,
					StopAfter = 0.7,
				},
				ArrowHitBlock = {
					Id = "rbxassetid://9118598469",
					Volume = 0.55,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 6,
					RollMax = 60,
					Jitter = 0.05,
				},
				ArrowHitPlayer = {
					Id = "rbxassetid://9113533810",
					Volume = 0.7,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 6,
					RollMax = 60,
					Jitter = 0.05,
					StopAfter = 0.5,
				},
				BlockPlaceGrass = {
					Id = "rbxassetid://9120062960",
					Volume = 0.45,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 6,
					RollMax = 60,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockBreakGrass = {
					Id = "rbxassetid://9114515257",
					Volume = 0.6,
					Speed = 1.15,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 8,
					RollMax = 70,
					Self2D = true,
					Jitter = 0.05,
					StopAfter = 0.6,
				},
				BlockMineGrass = {
					Id = "rbxasset://sounds/grass3.mp3",
					Volume = 0.32,
					Speed = 1.25,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.22,
					RollMin = 6,
					RollMax = 50,
					Self2D = true,
					Jitter = 0.04,
				},
				BlockPlaceDirt = {
					Id = "rbxassetid://9118598469",
					Volume = 0.45,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 6,
					RollMax = 60,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockBreakDirt = {
					Id = "rbxassetid://9114083260",
					Volume = 0.6,
					Speed = 1.05,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 8,
					RollMax = 70,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockMineDirt = {
					Id = "rbxassetid://9118598729",
					Volume = 0.32,
					Speed = 1.2,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.22,
					RollMin = 6,
					RollMax = 50,
					Self2D = true,
					Jitter = 0.04,
				},
				BlockPlaceStone = {
					Id = "rbxassetid://9118616114",
					Volume = 0.45,
					Speed = 1.15,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 6,
					RollMax = 60,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockBreakStone = {
					Id = "rbxassetid://9118588165",
					Volume = 0.6,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 8,
					RollMax = 70,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockMineStone = {
					Id = "rbxassetid://9114084427",
					Volume = 0.32,
					Speed = 1.2,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.22,
					RollMin = 6,
					RollMax = 50,
					Self2D = true,
					Jitter = 0.04,
					StopAfter = 0.3,
				},
				BlockPlaceWood = {
					Id = "rbxassetid://9126267413",
					Volume = 0.45,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 6,
					RollMax = 60,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockBreakWood = {
					Id = "rbxassetid://9120962910",
					Volume = 0.6,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 8,
					RollMax = 70,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockMineWood = {
					Id = "rbxassetid://9120813044",
					Volume = 0.32,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.22,
					RollMin = 6,
					RollMax = 50,
					Self2D = true,
					Jitter = 0.04,
				},
				BlockPlaceWool = {
					Id = "rbxassetid://9113534108",
					Volume = 0.45,
					Speed = 1.05,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 6,
					RollMax = 60,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockBreakWool = {
					Id = "rbxassetid://9113533383",
					Volume = 0.6,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 8,
					RollMax = 70,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockMineWool = {
					Id = "rbxassetid://9114523358",
					Volume = 0.32,
					Speed = 1.3,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.22,
					RollMin = 6,
					RollMax = 50,
					Self2D = true,
					Jitter = 0.04,
				},
				BlockPlaceSand = {
					Id = "rbxassetid://9118768193",
					Volume = 0.45,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 6,
					RollMax = 60,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockBreakSand = {
					Id = "rbxassetid://9118770616",
					Volume = 0.6,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 8,
					RollMax = 70,
					Self2D = true,
					Jitter = 0.05,
					StopAfter = 0.7,
				},
				BlockMineSand = {
					Id = "rbxassetid://9118768256",
					Volume = 0.32,
					Speed = 1.25,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.22,
					RollMin = 6,
					RollMax = 50,
					Self2D = true,
					Jitter = 0.04,
					StopAfter = 0.3,
				},
				BlockPlaceGlass = {
					Id = "rbxassetid://9114597147",
					Volume = 0.45,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 6,
					RollMax = 60,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockBreakGlass = {
					Id = "rbxassetid://9114593501",
					Volume = 0.6,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.05,
					RollMin = 8,
					RollMax = 70,
					Self2D = true,
					Jitter = 0.05,
				},
				BlockMineGlass = {
					Id = "rbxasset://sounds/ice3.mp3",
					Volume = 0.32,
					Speed = 1.3,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.22,
					RollMin = 6,
					RollMax = 50,
					Self2D = true,
					Jitter = 0.04,
				},
				Eat = {
					Id = "rbxassetid://9113138343",
					Volume = 0.5,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 1,
					RollMin = 4,
					RollMax = 25,
					Self2D = true,
					Jitter = 0.04,
				},
				EquipSword = {
					Id = "rbxasset://sounds/unsheath.wav",
					Volume = 0.35,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.08,
					RollMin = 4,
					RollMax = 25,
					Self2D = true,
				},
				EquipBlock = {
					Id = "rbxasset://sounds/snap.wav",
					Volume = 0.28,
					Speed = 1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.08,
					RollMin = 4,
					RollMax = 25,
					Self2D = true,
				},
				EquipTool = {
					Id = "rbxassetid://9125426391",
					Volume = 0.3,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.08,
					RollMin = 4,
					RollMax = 25,
					Self2D = true,
				},
				EquipBow = {
					Id = "rbxassetid://9125405163",
					Volume = 0.3,
					Speed = 1.1,
					Group = "Sfx",
					Space = "3D",
					Gap = 0.08,
					RollMin = 4,
					RollMax = 25,
					Self2D = true,
				},
				GeneratorPickup = {
					Id = "rbxassetid://9126076030",
					Volume = 0.4,
					Speed = 1.1,
					Group = "Sfx",
					Space = "2D",
					Gap = 0.08,
					Jitter = 0.05,
				},
				UiHover = {
					Id = "rbxassetid://9119717523",
					Volume = 0.14,
					Speed = 1.3,
					Group = "Ui",
					Space = "2D",
					Gap = 0.06,
				},
				UiClick = {
					Id = "rbxassetid://9120917813",
					Volume = 0.4,
					Speed = 1,
					Group = "Ui",
					Space = "2D",
					Gap = 0.05,
				},
				UiOpen = {
					Id = "rbxassetid://9120917813",
					Volume = 0.45,
					Speed = 0.9,
					Group = "Ui",
					Space = "2D",
					Gap = 0.1,
				},
				UiClose = {
					Id = "rbxassetid://9120917438",
					Volume = 0.35,
					Speed = 0.85,
					Group = "Ui",
					Space = "2D",
					Gap = 0.1,
				},
				UiTab = {
					Id = "rbxassetid://9120917438",
					Volume = 0.32,
					Speed = 1.15,
					Group = "Ui",
					Space = "2D",
					Gap = 0.05,
				},
			} :: { [string]: { [string]: any } },
			-- Today's Meta.Audio rows play through a group too, or the toggles miss them. UiOpen, UiClose, UiTab and UiHover
			-- are in Rows above, so these four names only ever mean Rows' on this path.
			ExistingGroups = {
				BedBroken = "Sfx",
				BuyGems = "Ui",
				BuyGold = "Ui",
				ChestDrop = "Sfx",
				ChestRattle = "Sfx",
				CoinTick = "Ui",
				CountGo = "Sfx",
				CountTick = "Sfx",
				CrateOpen = "Sfx",
				CrateShake = "Sfx",
				Defeat = "Sfx",
				Deny = "Ui",
				Equip = "Ui",
				Hit = "Sfx",
				ItemRise = "Sfx",
				Kill = "Sfx",
				LevelUp = "Ui",
				LidBurst = "Sfx",
				LockPop = "Sfx",
				MatchFound = "Ui",
				Play = "Ui",
				RevealCommon = "Sfx",
				RevealEpic = "Sfx",
				RevealLegendary = "Sfx",
				RevealMythic = "Sfx",
				RevealRare = "Sfx",
				RevealUncommon = "Sfx",
				UiClose = "Ui",
				UiHover = "Ui",
				UiOpen = "Ui",
				UiTab = "Ui",
				Victory = "Sfx",
			} :: { [string]: string },
			ExistingGroupDefault = "Ui",
			Groups = {
				Music = 0.35,
				Ambience = 0.6,
				Sfx = 1,
				Ui = 1,
			} :: { [string]: number },
			SoundToggleGroups = { "Ambience", "Sfx", "Ui" } :: { string },
			Limits = {
				Voices2D = 10,
				Voices3D = 20,
				StepVoices = 8, -- 3D steps at once; the farthest goes first
				PlacedLoops = 6, -- AmbFire, AmbPortal and AmbGenerator at once; the nearest within RollMax play
				MaxVoices = 32, -- the hard cap on everything sounding at once, music and loops included
				StartGraceSeconds = 0.25, -- a voice that has not begun yet is not finished
				LoadWaitSeconds = 5, -- a voice whose sound never loads goes back to the pool after this
				StopFadeSeconds = 0.05, -- StopAfter's fade
				CancelFadeSeconds = 0.08, -- a sound the moment has gone from, such as a cancelled draw
				LogMax = 600, -- Studio's record of what played
			},
			Music = {
				Hub = "MusicHub",
				Match = "MusicMatch",
				Beds = { "AmbWind", "AmbCrickets" } :: { string },
				CrossfadeSeconds = 2,
				RestMin = 15, -- a cue ends, then this long under whatever else is playing, then it starts again
				RestMax = 30,
				EndFadeSeconds = 0.5, -- when Victory or Defeat plays
				EndRows = { Victory = true, Defeat = true } :: { [string]: boolean },
				DuckLevel = 0.5, -- the Music group while the chest cutscene runs
				DuckFadeSeconds = 0.5,
				HoldFadeSeconds = 0.2, -- out of the way of the sound board
			},
			Character = {
				-- What the engine's default character sounds are called. Silent on this path: these rows replace them.
				EngineScript = "RbxCharacterSounds",
				EngineWaitSeconds = 10,
				EngineSounds = {
					Climbing = true,
					Died = true,
					FreeFalling = true,
					GettingUp = true,
					Jumping = true,
					Landing = true,
					Running = true,
					Splash = true,
					Swimming = true,
				} :: { [string]: boolean },
				HearStuds = 80, -- past the widest RollMax here: a character further off is not worked out at all
				-- One foot plant per this many studs. Half a cycle of each clip at its RefSpeed, so a step lands with the stride.
				StrideStuds = { Walk = 5.33, Run = 3.73, Sprint = 4.2, Crouch = 1.87 } :: { [string]: number },
				FirstStepAt = 0.5, -- of a stride, from a standing start
				StepScale = { Crouch = 0.5, Sprint = 1.15 } :: { [string]: number },
				MinSpeed = 0.5, -- Anim.WalkThreshold: slower than this the clip is an idle
				StepRows = {
					grass = { "StepGrass1", "StepGrass2", "StepGrass3" },
					stone = { "StepStone1", "StepStone2", "StepStone3" },
					wood = { "StepWood1", "StepWood2" },
					dirt = { "StepDirt1", "StepDirt2" },
					wool = { "StepWool1", "StepWool2" },
					sand = { "StepSand1", "StepSand2" },
					glass = { "StepGlass1", "StepGlass2" },
				} :: { [string]: { string } },
				GroundRaySeconds = 0.1, -- another character's floor is looked for this often
				GroundRayStuds = 4, -- from the root: three to the feet and one to spare
				TeleportStuds = 20, -- moved this far in a frame: a spawn or a teleport, so no step or landing from it
				SpawnQuietSeconds = 1, -- no step, jump or landing this soon after a spawn
				KnockQuietSeconds = 0.4, -- going up this soon after being hurt is a knockback, not a jump
				HealthEpsilon = 0.01,
				LandSoftFall = 25, -- studs a second of fall, as Anim.Voxel's: below this nothing plays
				LandHardFall = 70, -- about a 12 stud drop, 4 voxels
				EquipRows = {
					Sword = "EquipSword",
					Knife = "EquipSword",
					Block = "EquipBlock",
					Food = "EquipBlock",
					Tool = "EquipTool",
					Gun = "EquipBow",
				} :: { [string]: string },
				EquipQuietSeconds = 0.75, -- after a spawn, the loadout landing in the hand is no equip
				HeldPollSeconds = 0.1, -- how often another character's held item is read
				-- R2-S10-FEEL: a character in a kit cape (KitAssets on) flaps it once as it starts a sprint at FlapMinSpeed
				-- or more; FlapRow's Gap keeps it to one a second per character. Half of Character.WalkSpeed.
				FlapRow = "CapeFlap",
				FlapMinSpeed = 8,
			},
			Combat = {
				SwingRows = { Sword = "SwingSword", Knife = "SwingSword" } :: { [string]: string },
				SwingDefault = "SwingFist",
				HitRows = { Sword = "HitSword", Fist = "HitFist" } :: { [string]: string },
				HitKinds = { Sword = "Sword", Knife = "Sword" } :: { [string]: string }, -- any other item hits as a Fist
				HitDefault = "Fist",
				HitArmour = "HitArmour",
				DummyPop = "Hit", -- a hub training dummy's local pop: no server, no weapon row
				ArrowRows = { block = "ArrowHitBlock", character = "ArrowHitPlayer" } :: { [string]: string },
				BowPollSeconds = 0.1, -- how often another character's BowDrawing is read
			},
			Blocks = {
				Families = {
					Barrier = "stone",
					Bed = "wool",
					Bedrock = "stone",
					Brick = "stone",
					Chest = "wood",
					Clay = "stone",
					Cobble = "stone",
					Dirt = "dirt",
					EndStone = "stone",
					Glass = "glass",
					Grass = "grass",
					Gravel = "dirt",
					Leaves = "grass",
					Log = "wood",
					Obsidian = "stone",
					Planks = "wood",
					Quartz = "stone",
					Sand = "sand",
					Snow = "sand",
					Stone = "stone",
					TNT = "wool",
					Wood = "wood",
					Wool = "wool",
				} :: { [string]: string },
				FamiliesByMaterial = {
					Basalt = "stone",
					Brick = "stone",
					Cobblestone = "stone",
					Concrete = "stone",
					Fabric = "wool",
					ForceField = "stone",
					Glass = "glass",
					Grass = "grass",
					Ground = "dirt",
					Ice = "glass",
					LeafyGrass = "grass",
					Limestone = "stone",
					Marble = "stone",
					Mud = "dirt",
					Neon = "stone",
					Pebble = "dirt",
					Plastic = "stone",
					Sand = "sand",
					Slate = "stone",
					SmoothPlastic = "stone",
					Snow = "sand",
					Wood = "wood",
					WoodPlanks = "wood",
				} :: { [string]: string },
				FamilyFallback = "stone",
				FamilyRows = {
					grass = "Grass",
					dirt = "Dirt",
					stone = "Stone",
					wood = "Wood",
					wool = "Wool",
					sand = "Sand",
					glass = "Glass",
				} :: { [string]: string },
				MineAttribute = "AudioMineBlock", -- on a character, with AnimMining; AudioEvents is its one writer
				MineTickSeconds = 0.4, -- Mine_New's length: one tick per swing of the pick
				MinePollSeconds = 0.1, -- how often another character's mining is read
				PredictSeconds = 1, -- how long the server has to confirm a place this client has already sounded
				OccupancyScale = 0.96, -- VoxelService's: a cell's test box against characters
				ReservedLowY = 1, -- a reserved column runs over these local heights, as Bed Wars' and Training's rules do
				ReservedHighY = 2,
				Currencies = { "Iron", "Gold", "Diamond", "Emerald" } :: { string },
				PickupSlackStuds = 2, -- past the mode's own pickup radius, because the client is a moment behind
				PickupMaxDelta = 100, -- more than this at once is a loadout, not a generator
			},
			World = {
				FireTag = "AudioFire", -- anything with this tag gets an AmbFire loop
				-- The fire that exists today, found by its place in the map and tagged at run time.
				FireSeeds = { { Parent = "Forge", Name = "Coals" } } :: { { Parent: string, Name: string } },
				PortalFace = "PortalFace",
				MapName = "Map",
				ArenasName = "Arenas",
				PropsName = "Props",
				GeneratorSuffix = "Generator$", -- a pad in an arena's Props, as BedWars names them
				GeneratorLoops = false, -- no AmbGenerator loop in any match; a pickup still knows the pads, and the row stays on the board
				EvalSeconds = 0.5, -- how often placed loops are chosen
				LoopFadeSeconds = 0.4,
				Keeper = {
					Clip = "Keeper_Hammer",
					Length = 2.4,
					-- Where the hammer lands in the clip: two taps and the blow. AnimationData is not changed for this.
					Strikes = {
						{ At = 0.133, Scale = 0.6 },
						{ At = 0.4, Scale = 0.6 },
						{ At = 0.833, Scale = 1 },
					} :: { { At: number, Scale: number } },
					Row = "KeeperClink",
					Prop = "Prop_Hammer",
					IdleAttribute = "AnimIdle",
					ScanSeconds = 1, -- how often rigs are looked over for a keeper with this clip
					StaleSeconds = 0.25, -- the rig has not stepped for this long: off screen, so this module keeps time
					ResyncSeconds = 0.1, -- further apart than this when it comes back: take the rig's time, and no strike from the jump
				},
			},
			Toggles = {
				Name = "AudioToggles",
				Size = UDim2.fromOffset(112, 44),
				Gap = 6,
				Inset = UDim2.fromOffset(-14, -14), -- from the screen's lower right
				TouchLift = 150, -- px up on a phone: the jump button sits in that corner
				MusicOn = "MUSIC: ON",
				MusicOff = "MUSIC: OFF",
				SoundOn = "SOUND: ON",
				SoundOff = "SOUND: OFF",
				OnState = "Normal",
				OffState = "Short",
			},
			Click = {
				Row = "UiClick",
				Hover = "UiHover",
				SkipAttribute = "AudioNoClick", -- a button that stays silent, such as the sound board's
				-- These answer later, from the server, with a sound of their own.
				SilentNames = {
					"^BuyButton$",
					"^ClaimButton$",
					"^OpenButton$",
					"^WearButton$",
					"^AddButton$",
					"^ItemCard",
					"^ModeCard",
					"^Slot%d",
				} :: { string },
			},
		}
		-- R2-S10-FEEL (roblox-architect-wardrobe-feel.md, Config; ui/audio-kit-wear.json, A2's verified picks): the
		-- wardrobe's wear sounds with Theme.KitArt on, and the eight room rows 2a named (Theme.Wardrobe.Sounds) with the
		-- room on. Off (every live client) neither set exists, so nothing preloads or plays them. A swap is one Id here,
		-- from Shared.AudioAlternates' Wardrobe section; each carried row can be taken out on its own (decision 12).
		-- FEEL fix round 1 (experience-designer-feel-f3.md, measured): WearRare takes its alternate Bell Tone Burst 4,
		-- TakeOff takes Cloth Flap 20 at 0.2 (its old pick is now an alternate), Swish plays at 0.4.
		local audioRows = (Config.Audio :: { [string]: any }).Rows
		if theme.KitArt.Enabled then
			audioRows.WearCloth = {
				Id = "rbxassetid://9113822732",
				Volume = 0.4,
				Speed = 1,
				Group = "Ui",
				Space = "2D",
				Gap = 0.05,
				StopAfter = 0.35,
			}
			audioRows.WearMetal = {
				Id = "rbxassetid://9125616884",
				Volume = 0.35,
				Speed = 1,
				Group = "Ui",
				Space = "2D",
				Gap = 0.05,
				StopAfter = 0.3,
			}
			audioRows.WearRare = {
				Id = "rbxassetid://9126071452",
				Volume = 0.3,
				Speed = 1,
				Group = "Ui",
				Space = "2D",
				Gap = 0.1,
				StopAfter = 0.6,
			}
			audioRows.CapeFlap = {
				Id = "rbxassetid://9113819689",
				Volume = 0.25,
				Speed = 1,
				Group = "Sfx",
				Space = "3D",
				RollMin = 4,
				RollMax = 30,
				Self2D = true,
				Gap = 1,
				Jitter = 0.05,
				StopAfter = 0.35,
			}
		end
		if theme.Wardrobe.Enabled then
			audioRows.WardrobeOpen = {
				Id = "rbxassetid://9113656909",
				Volume = 0.35,
				Speed = 1,
				Group = "Ui",
				Space = "2D",
				Gap = 0.05,
				StopAfter = 0.6,
			}
			audioRows.WardrobeClose = {
				Id = "rbxassetid://9120890881",
				Volume = 0.35,
				Speed = 1,
				Group = "Ui",
				Space = "2D",
				Gap = 0.05,
				StopAfter = 0.35,
			}
			audioRows.TryOn = {
				Id = "rbxassetid://9113821869",
				Volume = 0.35,
				Speed = 1,
				Group = "Ui",
				Space = "2D",
				Gap = 0.05,
				StopAfter = 0.4,
			}
			audioRows.Wear = {
				Id = "rbxassetid://9126073064",
				Volume = 0.35,
				Speed = 1,
				Group = "Ui",
				Space = "2D",
				Gap = 0.05,
				StopAfter = 0.6,
			}
			audioRows.TakeOff = {
				Id = "rbxassetid://9113820124",
				Volume = 0.2,
				Speed = 1,
				Group = "Ui",
				Space = "2D",
				Gap = 0.05,
				StopAfter = 0.3,
			}
			audioRows.TurnTick = {
				Id = "rbxassetid://9120917609",
				Volume = 0.35,
				Speed = 1,
				Group = "Ui",
				Space = "2D",
				Gap = 0.25,
				Jitter = 0.04,
				StopAfter = 0.1,
			}
			audioRows.Swish = {
				Id = "rbxassetid://9119703221",
				Volume = 0.4,
				Speed = 1,
				Group = "Ui",
				Space = "2D",
				Gap = 0.05,
				StopAfter = 0.35,
			}
			audioRows.RoomTone = {
				Id = "rbxassetid://9112780212",
				Volume = 0.15,
				Speed = 1,
				Group = "Ambience",
				Space = "2D",
				Gap = 0,
				Loop = true,
			}
		end
		-- Release 3 Wave 1 (scratchpad r3w1/contract.md): a critical hit's layer over its hit row, HitSword's own asset
		-- played higher, so nothing is uploaded. The row and Combat.CritRow exist only with Config.Gameplay's crits on;
		-- off (every live client until the wave's last write), nothing preloads, lists or plays it.
		local gameplay = Config.Gameplay
		if gameplay.Enabled and gameplay.Crit.Enabled then
			audioRows.HitCrit = {
				Id = "rbxassetid://9113500009",
				Volume = 0.75,
				Speed = 1.4,
				Group = "Sfx",
				Space = "3D",
				Gap = 0.05,
				RollMin = 8,
				RollMax = 70,
				Self2D = true,
				Jitter = 0.05,
			}
			local audioCombat = (Config.Audio :: { [string]: any }).Combat
			audioCombat.CritRow = "HitCrit"
		end
	end
	if theme.Voxel3D.Enabled then
		local upper = { root, neck, rs, ls }
		local rightUp = { root, neck, rs }
		local leftUp = { root, neck, ls }
		for _, id in { "Swing_1", "Swing_2", "Swing_3", "Swing_Heavy" } do
			rows[id] = clipRow("Action", 0.04, 0.08, false, upper)
		end
		rows.Land_Soft = clipRow("React", 0.04, 0.1, false, upper)
		rows.Land_Soft.YieldsToAction = true
		rows.Land_Hard = clipRow("React", 0.04, 0.15, false, all)
		rows.Land_Hard.StopOnMove = true
		rows.Land_Hard.YieldsToAction = true
		rows.Stumble_Back = clipRow("React", 0.03, 0.12, false, all)
		rows.Stumble_Back.StopOnMove = true
		rows.Stumble_Back.MoveGrace = 0.3 -- the knockback itself moves him until then
		rows.Stumble_Back.YieldsToAction = true
		rows.Tumble_Air = clipRow("React", 0.08, 0.12, true, all)
		rows.Tumble_Air.YieldsToAction = true
		rows.Void_Flail = clipRow("React", 0.15, 0.1, true, all)
		rows.Kill_Flex = clipRow("React", 0.06, 0.12, false, leftUp)
		rows.Mine_New = clipRow("Action", 0.06, 0.06, true, rightUp)
		rows.Place_Right = clipRow("Action", 0.02, 0.04, false, rightUp)
		rows.Place_Left = clipRow("Action", 0.02, 0.04, false, leftUp)
		rows.Eat_Steak = clipRow("Action", 0.08, 0.08, false, rightUp)
		rows.Eat_Apple = clipRow("Action", 0.08, 0.08, false, rightUp)
		rows.Bow_Release_New = clipRow("Action", 0.03, 0.03, false, upper)
		if not theme.Polish.Enabled then
			rows.Bow_Release_New.Next = "Bow_Draw_New"
		end
		rows.Bow_Draw_New = clipRow("Action", 0.06, 0.06, false, upper)
		rows.Bow_Draw_New.HoldLast = true
		rows.Bow_Draw_New.HoldForever = true
		rows.Respawn_Pop = clipRow("Action", 0.03, 0.1, false, all)
		rows.Respawn_Pop.StopOnMove = true
		for _, id in { "Win_Dance1", "Win_Dance2", "Win_Dance3" } do
			rows[id] = clipRow("Action", 0.2, 0.2, true, all)
			rows[id].StopOnMove = true
		end
		rows.Lose_Slump = clipRow("Action", 0.25, 0.2, false, all)
		rows.Lose_Slump.HoldLast = true
		rows.Lose_Slump.HoldForever = true
		rows.Lose_Slump.StopOnMove = true
		for _, id in { "Idle_LookAround", "Idle_Stretch", "Idle_TapFoot" } do
			rows[id] = clipRow("Base", 0.2, 0.2, false, all)
			rows[id].Next = "Idle"
		end
		rows.Idle_Scratch = clipRow("Base", 0.2, 0.2, false, upper)
		rows.Idle_Scratch.Next = "Idle"
		rows.Portal_Dive = clipRow("Action", 0.06, 0.1, false, all)
		rows.Portal_Dive.HoldLast = true
		rows.Portal_Dive.HoldForever = true
		rows.Portal_Dive.StopOnMove = true
		rows.Keeper_Wave = clipRow("Action", 0.15, 0.2, false, rightUp)
		rows.Keeper_Beckon = clipRow("Action", 0.15, 0.2, false, rightUp)
		rows.Keeper_Nod = clipRow("Action", 0.1, 0.15, false, { root, neck })
		rows.Keeper_Shrug = clipRow("Action", 0.1, 0.2, false, upper)
		for _, id in { "Keeper_CountCoins", "Keeper_Polish", "Keeper_Hammer" } do
			rows[id] = clipRow("Base", 0.2, 0.2, true, upper)
			rows[id].Keeper = true
		end

		-- Only what a client cannot work out itself takes a cue number: which way a blow came from, who got
		-- the kill, a spawn, a match shopkeeper's answer, and who won. Swing, BlockPlace, Eat, BowRelease and
		-- HitFlinch stay the cues they are, and each client turns them into the pack's clips (AnimationPlayer).
		local cued = {
			"Stumble_Back",
			"Kill_Flex",
			"Respawn_Pop",
			"Keeper_Nod",
			"Keeper_Shrug",
			"Win_Dance1",
			"Win_Dance2",
			"Win_Dance3",
			"Lose_Slump",
		}
		for _, id in cued do
			table.insert(anim.Clips, id)
		end
		anim.CueGapExempt.Stumble_Back = true

		anim.Voxel = {
			Combo = { "Swing_1", "Swing_2", "Swing_3" },
			ComboKinds = { Sword = true, Knife = true },
			HeavySwing = "Swing_Heavy",
			ToolSwing = "Swing_3", -- a pick or axe comes down overhead; the heavy cross hides it behind the arm
			ComboResetSeconds = 0.7, -- back to the first swing after this long with no swing
			SwingMinPlaySeconds = 0.2, -- past every swing's hit frame; only the clip waits, never the attack
			Place = { "Place_Right", "Place_Left" },
			EatByItem = { GoldenApple = "Eat_Apple", Steak = "Eat_Steak" },
			EatDefault = "Eat_Steak",
			Mine = "Mine_New",
			BowRelease = "Bow_Release_New",
			BowDraw = "Bow_Draw_New",
			BowSelectSeconds = 0.8, -- how long the draw takes when the bow comes out
			LandSoftFall = 25, -- studs a second of fall; a plain jump lands at about 41
			LandHardFall = 70, -- about a 12 stud drop
			-- A knockback on flat ground is a 0.27 s hop and a jump is 0.42 s, and the stumble plays over those.
			-- In the air this long within a second of a hit, he was knocked off something.
			TumbleAirSeconds = 0.45,
			TumbleWindowSeconds = 1,
			VoidFallSpeed = 30,
			VoidFloorDepth = 150, -- nothing to land on within this many studs below
			VoidCheckSeconds = 0.25,
			Idles = { "Idle_LookAround", "Idle_Stretch", "Idle_TapFoot", "Idle_Scratch" },
			IdleAfterMin = 8,
			IdleAfterMax = 15,
			Dances = { "Win_Dance1", "Win_Dance2", "Win_Dance3" },
			Slump = "Lose_Slump",
			EndClips = {
				Win_Dance1 = true,
				Win_Dance2 = true,
				Win_Dance3 = true,
				Lose_Slump = true,
			},
			CelebrateSeconds = Config.EndScreenTime,
			PortalDive = "Portal_Dive",
			PortalDiveAtCountdown = 1, -- seconds left in the queue; the clip is 0.9 s
			PortalDiveRange = 40, -- studs from the portal; further away he is not going through it
			PortalDiveClearStuds = 3.4, -- how far the clip carries his Torso ahead of the root
			KeeperWave = "Keeper_Wave",
			KeeperBeckon = "Keeper_Beckon",
			KeeperNod = "Keeper_Nod",
			KeeperShrug = "Keeper_Shrug",
			KeeperGreetGapSeconds = 8,
			KeeperLookDistance = 18,
			KeeperLookSeconds = 0.5,
		}

		-- The polish round (ui/CONTRACT-polish.md, reports/v1/experience-designer-polish-clips.md), behind both
		-- switches. RootAdd: the root and the head keep what the layers below gave them and the clip's turn goes on
		-- top, so a swing while crouching stays crouched. RootMaxDeg: the root's lean and that turn together stop
		-- here, by taking from the clip's turn (a chop over a crouch would be 46 degrees). RestartFade: how long a
		-- restart of the same clip blends from the pose it was in. RefSpeed: the real speed a loop clip's stride fits.
		if theme.Polish.Enabled then
			local voxel = anim.Voxel :: { [string]: any }
			rows.Swing_Single = clipRow("Action", 0.04, 0.08, false, upper)
			rows.Swing_Single.RestartFade = 0.08
			rows.Sprint = clipRow("Base", 0.15, 0.15, true, all)
			rows.Sprint.RefSpeed = 21
			rows.Crouch_Idle = clipRow("Base", 0.2, 0.2, true, all)
			rows.Crouch_Walk = clipRow("Base", 0.15, 0.15, true, all)
			rows.Crouch_Walk.RefSpeed = 7
			rows.Jump_New = clipRow("Base", 0.08, 0.08, false, all)
			rows.Jump_New.Next = "Fall_New"
			rows.Fall_New = clipRow("Base", 0.12, 0.12, true, all)
			for _, id in
				{
					"Swing",
					"BlockMine",
					"Swing_1",
					"Swing_2",
					"Swing_3",
					"Swing_Single",
					"Swing_Heavy",
					"Mine_New",
					"Place_Right",
					"Place_Left",
					"Eat_Steak",
					"Eat_Apple",
					"Bow_Release_New",
					"Bow_Draw_New",
					"Land_Soft",
					"Kill_Flex",
					"HitFlinch",
				}
			do
				rows[id].RootAdd = true
				rows[id].RootMaxDeg = 38 -- Swing_Heavy alone peaks at 38.8, so standing it loses a hair and nothing else
				rows[id].RootMaxDegCrouch = 30 -- over the crouch clips (AnimationPlayer): a swing tips him less far
			end
			voxel.Combo = { "Swing_Single" }
			voxel.ToolSwing = "Swing_Single"
			voxel.JumpClip = "Jump_New"
			voxel.FallClip = "Fall_New"
			voxel.SprintClip = "Sprint"
			voxel.CrouchIdle = "Crouch_Idle"
			voxel.CrouchWalk = "Crouch_Walk"
		end
	end
end

return Config
