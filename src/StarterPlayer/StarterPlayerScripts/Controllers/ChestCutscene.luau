--!strict
--[[
	ChestCutscene (client)
	======================
	The chest reveal in real 3D (ui/CONTRACT-voxel3d.md sections 3 and 4): the vault, the player's own
	character, the chest and the real item. Display only. The server has already rolled and paid, this
	sends nothing, and Rewards keeps the queue, the wallet hold, tap to skip, the text and the buttons.
	  Start(data, row, staging, hooks)  false when the stage, the chest or the character is missing, and
	                                    Rewards then plays its 2D storyboard
	  SkipToEnd()                       the end frame at once, in silence
	  Stop()                            idempotent, from any state: camera, FOV, HUD, panels and controls
	                                    back; stage, post effects, rig and sprites gone
	  Preload()                         yields; call it with task.spawn

	The storyboard is one clock. Cues fire once, in time order, and everything else is a function of
	the clock, so a skip is that clock jumped forward and the harness can turn it by hand (C50). Until
	LidOpen nothing reads the item, the rarity or the refund: they wait in scene.Result, and the first
	reader is the lidOpen cue. All of it runs under pcall. An error goes to Stop, then hooks.OnError,
	and Rewards shows the 2D end frame, so a paid roll always shows.

	A missing clip warns once and the chest moves procedurally from Theme.Cutscene.Effects. A missing
	optional Vault child (torches, FloorKick, ChestKey) or chest Attachment warns once and
	the shot goes on without it.

	Reveal stands (R2-S10-FEEL, Theme.Cutscene.Effects.Stands), with KitAssets on only: a Head, Cape or Outfit row
	whose rising item is its Assets.Wearables kit template gets a stand, built at LidOpen and parented at RarityPop:
	Assets.RevealStands' head form or hanger, or the class's mannequin on its base, scaled with the item and placed
	where the rig part it is worn on would be. It rises out of the chest on Item.Settle while the item glides to rest,
	and from End the two turn once together about the stand's post (Stands.Turn), then hold still. Reduced motion: at
	rest from RarityPop, no turn. Every other row plays as before. A kit piece faces FaceDegrees' Kit<Slot> row when it
	has one (KitCape 180: the cape's outside; fix round 1, F3 #4: KitHead and KitOutfit 0, the hat on its head form and
	the outfit on its mannequin face front), else its slot's row as before. A missing stand model warns once and the row plays without one. Studio only:
	_SetStands(on?) (false: none; nil: on), and _SetBreak("KitFaceDefault", on): kit pieces skip their Kit<Slot> row, as
	before fix round 1 (C153 Stands' heading control).

	Effect reveal (Slice 12, roblox-architect-slice12-loot.md decision 8; Theme.Cutscene.Effects.FxReveal), with KitAssets
	on only: a won KillFx, WinFx, Aura or DropTrail row whose template is in Assets.Fx.Cos rises as its card (its atlas-v7
	cell, or CosFx.CardImage through UIKit.SetIcon) and, from RarityPop (a skip too), plays for real through
	Controllers.CosmeticFx's room-preview API: a KillFx at the chest's base and a WinFx on the stand-in rig, each again
	every ReplaySeconds while the end frame holds; an Aura on the rig; a trail on an invisible wisp lapping the card
	(Trail.Radius, once every Trail.LapSeconds), the Void with its stars. Reduced motion: one play and no replays, and the
	wisp still laps, since it is the item. Stop clears the previews before the stage goes, and the wisp is in Temp.
	Nothing reads the row before LidOpen, so the frames before it are unchanged. A crate row's Model names its chest
	(Chest_<Model>, default its Id). Debug().fx says what played; Studio only: _SetBreak("NoFxReveal", on), no effect
	reveal (C135 Reveal's control).
]]

local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))
local AnimationPlayer = require(script.Parent:WaitForChild("AnimationPlayer"))
local PropClips = require(script.Parent:WaitForChild("PropClips"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))
local RigPreview = require(script.Parent:WaitForChild("RigPreview"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local CUTSCENE = Theme.Cutscene
local TIMES = CUTSCENE.Times
local FX = CUTSCENE.Effects
local REVEAL = Theme.Reveal
local LOOK_SLOTS = Config.Meta.Cosmetics.LookSlots
-- R2-S10-FEEL's reveal stands: their rows, the cape joint and rig rows they are placed by, and Shared.Wear's hat
-- offset attribute.
local STANDS = FX.Stands
local COS = Config.Meta.Cosmetics
local RIG = Config.Character.Rig
local TORSO_NAME = "Torso"
local TORSO_ABOVE_FEET = RIG.Parts[TORSO_NAME].Center.Y * RIG.PxStuds -- 3.375: a rest rig's torso centre (art #3)
local ATTACH_OFFSET = "AttachOffset"
-- Slice 12's effect reveal: the slots that take it, how often a KillFx or WinFx plays again, and the trail's wisp.
local FX_REVEAL = FX.FxReveal
local REVEAL_SLOTS: { [string]: boolean } = FX_REVEAL.Slots
local REPLAY_SECONDS: { [string]: number } = FX_REVEAL.ReplaySeconds
local WISP = FX_REVEAL.Trail
local ROOT_NAME = "HumanoidRootPart" -- what Shared.Wear and CosmeticFx seat a trail and its stream on
local KILL_SLOT, WIN_SLOT, AURA_SLOT, TRAIL_SLOT = "KillFx", "WinFx", "Aura", "DropTrail"
local FX_PREFIX = Theme.Fx.Cos.Prefix -- every instance CosmeticFx makes
local TWO_PI = 2 * math.pi
local SHOTS = { "Cam_Wide", "Cam_Medium", "Cam_Close", "Cam_Crane", "Cam_End" }
local REQUIRED = { "Anchor_Chest", "Anchor_Character", "Anchor_ItemRest" }
local CLIP = {
	WalkIn = "Cut_WalkIn",
	Recoil = "Cut_Recoil",
	LidHeave = "Cut_LidHeave",
	Stagger = "Cut_Stagger",
	HoldAloft = "Cut_HoldAloft",
	Shrug = "Cut_Shrug",
	CheerSmall = "Cut_CheerSmall",
	CheerBig = "Cut_CheerBig",
}
local CHEST_CLIP = {
	Drop = "Chest_Drop",
	Rattle = "Chest_Rattle",
	Burst = "Chest_Burst",
	Idle = "Chest_IdleBreath",
}

export type Hooks = {
	SetHidden: (hidden: boolean) -> (),
	Flash: () -> (),
	OnItemLand: () -> (),
	OnRarityPop: () -> (),
	OnEnd: () -> (),
	OnAbort: () -> (),
	OnError: (message: string) -> (),
	Instant: boolean?, -- this replaces a cutscene: no wipe, the stage stays on screen
	Manual: boolean?, -- Studio only: the clock turns only through _Seek
	ThrowAt: number?, -- Studio only: a cue that throws
}

type Result = { Data: { [string]: any }, Row: any, Staging: any }
type Shot = { CFrame: CFrame, Fov: number }
type Move = { Shot: string, Time: number, Motion: any }
type Plate = { Part: BasePart, Rest: CFrame, Delay: number }
type StageCache = {
	Model: Model,
	Torches: { { Flame: ParticleEmitter?, Glow: PointLight? } },
	Plates: { Plate },
	Box: CFrame,
	BoxSize: Vector3,
}
-- R2-S10-FEEL: a won kit piece's stand. Rel is its pivot in the item's pivot frame (they turn as one); AnchorPart
-- stands where the rig part the item is worn on would be, HandleRel from the item's Handle. Rest, ItemRest, Rise
-- and Slide are set at RarityPop.
type Stand = {
	Model: Model,
	Kind: string,
	AnchorPart: BasePart,
	Handle: BasePart,
	HandleRel: CFrame,
	Rel: CFrame,
	Rig: Model?,
	Rest: CFrame?,
	ItemRest: CFrame?,
	Rise: number,
	Slide: number,
	Parented: boolean,
}
type Tile = { Label: ImageLabel, Delay: number }
type Wipe = { Gui: ScreenGui, Tiles: { Tile }, CellX: number, CellY: number }
type Saved = {
	CameraType: Enum.CameraType,
	Subject: Instance?,
	Fov: number,
	CFrame: CFrame,
	Focus: CFrame,
	Touch: boolean,
}
type Scene = {
	Result: Result,
	Hooks: Hooks,
	Camera: Camera,
	Cache: StageCache,
	Chest: Model,
	Body: BasePart,
	Lid: BasePart,
	Lock: BasePart?,
	Rig: Model,
	Item: Model?,
	ItemFace: number, -- radians: the item's turn to front on, from Item.FaceDegrees
	Stand: Stand?,
	-- Slice 12's effect reveal: the won row's slot (set at LidOpen, nil for none), started at RarityPop, how many plays,
	-- the clock of the next KillFx or WinFx replay, and the trail's wisp and its marker root.
	FxSlot: string?,
	FxStarted: boolean,
	FxPlays: number,
	FxNext: number,
	FxWisp: Model?,
	FxWispRoot: BasePart?,
	RootRest: CFrame,
	Facing: CFrame,
	Hands: Vector3,
	Mouth: Vector3,
	ItemRest: Vector3,
	Focus: Vector3,
	ChestRest: CFrame,
	HingeFrame: CFrame,
	LidRest: CFrame,
	LockRest: CFrame?,
	LandTime: number,
	CutAt: number,
	Shots: { [string]: Shot },
	Moves: { Move },
	Saved: Saved,
	StartedAt: number,
	Clock: number,
	Manual: boolean,
	Still: boolean,
	LowEnd: boolean,
	Skipping: boolean,
	Cut: boolean,
	Hidden: boolean,
	KickDone: boolean,
	Cues: { Cue },
	NextCue: number,
	Drivers: { Driver },
	Temp: { Instance },
	Connections: { RBXScriptConnection },
	FxMouth: Part,
	FxBase: Part,
	FxHands: Part,
	FxLock: Part,
	MouthAttachment: Attachment,
	LockGlow: PointLight?,
	Wipe: Wipe?,
	Grade: ColorCorrectionEffect?,
	Dof: DepthOfFieldEffect?,
	CueLog: { string },
	SoundLog: { string },
	ClipLog: { string },
}
type Cue = { Time: number, Order: number, Name: string, Run: (Scene) -> () }
type Driver = { Start: number, Seconds: number, Run: (number) -> () }

local ChestCutscene = {}

local scene: Scene? = nil
local stageCache: StageCache? = nil
local cubePool: { Part } = {}
local pending: { Instance } = {} -- made by a Start that has no scene yet, should it throw
local controlsFrozen = false
local warned: { [string]: boolean } = {}
local rng = Random.new()
local standsOverride: boolean? = nil -- _SetStands (Studio): false = no stand; nil = on
local breaks: { [string]: boolean } = {} -- _SetBreak (Studio): a check's control

local function warnOnce(text: string)
	if not warned[text] then
		warned[text] = true
		warn("[ChestCutscene] " .. text)
	end
end

local function eased(row: any, alpha: number): number
	return TweenService:GetValue(math.clamp(alpha, 0, 1), row.Style, row.Direction)
end

local function assetsChild(name: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	return assets and assets:FindFirstChild(name)
end

local function newMarker(name: string, cframe: CFrame, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.one
	part.CFrame = cframe
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = parent
	return part
end

-- ─── Stage ─────────────────────────────────────────────────────────────────

local function partOf(model: Instance, name: string): BasePart?
	local part = model:FindFirstChild(name)
	return if part and part:IsA("BasePart") then part else nil
end

local function collectTorches(model: Model): { { Flame: ParticleEmitter?, Glow: PointLight? } }
	local torches = {}
	for index = 1, FX.Torch.Count do
		local torch = model:FindFirstChild("Torch_" .. index)
		if torch then
			local flame = torch:FindFirstChild("Flame", true)
			local glow = torch:FindFirstChild("Glow", true)
			if glow and glow:IsA("PointLight") then
				glow.Brightness = FX.Torch.Brightness
				glow.Range = FX.Torch.Range
			end
			table.insert(torches, {
				Flame = if flame and flame:IsA("ParticleEmitter") then flame else nil,
				Glow = if glow and glow:IsA("PointLight") then glow else nil,
			})
		else
			warnOnce("Assets.Vault.Torch_" .. index .. " is missing")
		end
	end
	return torches
end

local function collectPlates(model: Model, chestAt: Vector3): { Plate }
	local plates: { Plate } = {}
	local folder = model:FindFirstChild("FloorKick")
	if not folder then
		warnOnce("Assets.Vault.FloorKick is missing")
		return plates
	end
	for _, plate in folder:GetChildren() do
		if plate:IsA("BasePart") then
			table.insert(plates, {
				Part = plate,
				Rest = plate.CFrame,
				Delay = (plate.Position - chestAt).Magnitude * FX.FloorKick.StaggerPerStud,
			})
		end
	end
	return plates
end

-- One clone for the session, parented under the camera only while playing. Nil if a child the shots
-- cannot do without is missing.
local function loadStage(): StageCache?
	if stageCache then
		return stageCache
	end
	local template = assetsChild("Vault")
	if not template or not template:IsA("Model") then
		warnOnce("Assets.Vault is missing, using the 2D reveal")
		return nil
	end
	for _, list in { REQUIRED, SHOTS } do
		for _, name in list do
			if not partOf(template, name) then
				warnOnce("Assets.Vault." .. name .. " is missing, using the 2D reveal")
				return nil
			end
		end
	end
	local model = template:Clone()
	model:PivotTo(CFrame.new(CUTSCENE.StagePosition))
	-- The engine shows a wall's shadow 10 s or more after a cut, and the room then turned from daylight
	-- to torchlight in the middle of a reveal. With no shadow from the shell, every moment looks the same.
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CastShadow = false
		end
	end
	local box, size = model:GetBoundingBox()
	local cache: StageCache = {
		Model = model,
		Torches = collectTorches(model),
		Plates = collectPlates(model, (partOf(model, "Anchor_Chest") :: BasePart).Position),
		Box = box,
		BoxSize = size,
	}
	local key = model:FindFirstChild("Key", true)
	if key and key:IsA("SpotLight") then
		key.Brightness = FX.KeyBrightness
	else
		warnOnce("Assets.Vault.ChestKey.Key is missing")
	end
	stageCache = cache
	return cache
end

local function resetStage(cache: StageCache)
	for _, torch in cache.Torches do
		if torch.Flame then
			torch.Flame.Enabled = false
		end
		if torch.Glow then
			torch.Glow.Enabled = false
		end
	end
	for _, plate in cache.Plates do
		plate.Part.CFrame = plate.Rest
	end
	cache.Model.Parent = nil
end

-- Pulls a shot back along its own line on a narrow screen, as far as the walls allow, then widens the
-- lens for the rest. Shots are authored for 16:9; a wider screen only sees more.
local function fitShot(cache: StageCache, part: BasePart, focus: Vector3, aspect: number): Shot
	local attribute = part:GetAttribute("FieldOfView")
	local fov = if type(attribute) == "number" then attribute else FX.Fov
	local cframe = part.CFrame
	local need = FX.AuthoredAspect / aspect
	if need <= 1 then
		return { CFrame = cframe, Fov = fov }
	end
	local distance = (cframe.Position - focus).Magnitude
	local wanted = cframe.Position
		- cframe.LookVector * distance * (math.min(need, FX.MaxDolly) - 1)
	local inRoom = cache.Box:PointToObjectSpace(wanted)
	local half = cache.BoxSize / 2 - Vector3.one * FX.WallMargin
	local clamped = cache.Box:PointToWorldSpace(
		Vector3.new(
			math.clamp(inRoom.X, -half.X, half.X),
			math.clamp(inRoom.Y, -half.Y, half.Y),
			math.clamp(inRoom.Z, -half.Z, half.Z)
		)
	)
	local reached = (clamped - focus).Magnitude / math.max(distance, 1)
	local left = math.max(1, need / math.max(reached, 1))
	local widened = 2 * math.deg(math.atan(math.tan(math.rad(fov) / 2) * left))
	return {
		CFrame = cframe.Rotation + clamped,
		Fov = math.min(widened, FX.MaxFov),
	}
end

local function buildMoves(): { Move }
	local moves: { Move } = {}
	for _, row in CUTSCENE.CamMoves do
		table.insert(moves, { Shot = row.Shot, Time = (TIMES :: any)[row.At], Motion = row.Motion })
	end
	return moves
end

-- ─── Chest and item ────────────────────────────────────────────────────────

-- Anchored, untouchable and silent to the physics, with the palette when a mesh arrived without it.
local function prepareParts(root: Instance)
	local palette = Theme.Art.VoxelPalette
	local list = root:GetDescendants()
	table.insert(list, root)
	for _, inst in list do
		if inst:IsA("BasePart") then
			inst.Anchored = true
			inst.CanCollide = false
			inst.CanQuery = false
			inst.CanTouch = false
			inst.CastShadow = false
			if inst:IsA("MeshPart") and palette and palette ~= "" and inst.TextureID == "" then
				inst.TextureID = palette
			end
		elseif inst:IsA("LuaSourceContainer") then
			inst:Destroy()
		end
	end
end

-- Slice 12: the chest a crate row shows, Chest_<its Model> (a seasonal chest may borrow one), else Chest_<its Id>.
local function chestKey(crateId: string): string
	local row = Config.Meta.Crates.Rows[crateId]
	return if row and row.Model then row.Model else crateId
end

local function newChest(crateId: string): Model?
	local template = KitAssets.Model("Chest_" .. crateId)
	if not template or not template:IsA("Model") then
		warnOnce("Assets.Models.Chest_" .. crateId .. " is missing, using the 2D reveal")
		return nil
	end
	if not partOf(template, "Body") or not partOf(template, "Lid") then
		warnOnce("Chest_" .. crateId .. " needs Body and Lid, using the 2D reveal")
		return nil
	end
	local chest = template:Clone()
	prepareParts(chest)
	return chest
end

-- The base centre goes on the anchor, wherever the model's pivot was left.
local function placeChest(chest: Model, anchor: CFrame)
	local box, size = chest:GetBoundingBox()
	local base = box.Position - box.UpVector * (size.Y / 2)
	local baseLocal = chest:GetPivot():PointToObjectSpace(base)
	chest:PivotTo(anchor * CFrame.new(-baseLocal))
end

local function attachmentPoint(part: BasePart, name: string, fallback: Vector3): Vector3
	local attachment = part:FindFirstChild(name)
	if attachment and attachment:IsA("Attachment") then
		return part.CFrame:PointToWorldSpace(attachment.Position)
	end
	warnOnce("the chest's " .. part.Name .. "." .. name .. " is missing")
	return fallback
end

-- The first model that exists for a row, by slot (contract section 4). Nil means the icon card.
local function itemTemplate(row: any): Instance?
	local models = assetsChild("Models")
	if not models then
		return nil
	end
	local keys: { string }
	if row.Slot == "Cape" then
		keys = { (string.gsub(row.Id, "^Cape_", "CapeMesh_")), row.Id }
	elseif row.Slot == "Head" then
		keys = { row.Id }
	else
		keys = { "Cos_" .. row.Id, row.Id }
	end
	for _, key in keys do
		local template = KitAssets.Model(key)
		if template and (template:IsA("BasePart") or template:IsA("Model")) then
			return template
		end
	end
	return nil
end

local function iconCard(row: any): Model
	warnOnce("no 3D model for " .. tostring(row.Id) .. ", showing its icon")
	local model = Instance.new("Model")
	model.Name = "CutsceneItem"
	local part = newMarker("IconCard", CFrame.new(), model)
	model.PrimaryPart = part
	local board = Instance.new("BillboardGui")
	board.Name = "IconBoard"
	board.Size = UDim2.fromScale(FX.Item.BoardStuds, FX.Item.BoardStuds)
	board.LightInfluence = 0
	board.Adornee = part
	board.Parent = part
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.ScaleType = Enum.ScaleType.Fit
	image.Parent = board
	UIKit.SetIcon(image, "Cos_" .. row.Id)
	return model
end

-- Centred on its own bounding box, so it turns about its middle, and sized to Effects.Item.Size.
local function fitItem(model: Model)
	local box, size = model:GetBoundingBox()
	model.PrimaryPart = nil
	model.WorldPivot = box
	local largest = math.max(size.X, size.Y, size.Z)
	if largest > 0 then
		model:ScaleTo(model:GetScale() * FX.Item.Size / largest)
	end
end

local function buildItem(row: any): Model
	if table.find(LOOK_SLOTS, row.Slot) then
		local head = RigPreview.HeadItem(row, FX.Item.HeadSize)
		if head then
			return head
		end
	end
	local template = itemTemplate(row)
	if not template then
		return iconCard(row)
	end
	local clone = template:Clone()
	prepareParts(clone)
	local model: Model
	if clone:IsA("Model") then
		model = clone
	else
		model = Instance.new("Model")
		clone.Parent = model
	end
	model.Name = "CutsceneItem"
	fitItem(model)
	return model
end

-- ─── Reveal stands (R2-S10-FEEL) ───────────────────────────────────────────

-- The row's Assets.Wearables kit template when the item that rises is that template (Shared.Wear.Template), else
-- nil. With KitAssets off (every live client) it is nil before Shared.Wear is ever loaded.
local function kitTemplateOf(row: any): Model?
	if not Theme.KitArt.WearSlots[row.Slot] or not KitAssets.Enabled() then
		return nil
	end
	-- Shared.Wear is required on first use, with KitAssets on only, so a live client loads what it did before
	-- (AnimationPlayer's rule for the same module).
	local Wear = require(Shared:WaitForChild("Wear")) :: any
	local kit: Model? = Wear.Template(row.Id)
	return if kit and itemTemplate(row) == kit then kit else nil
end

-- The item's turn to front on: Item.FaceDegrees by slot, and Kit<Slot> for a kit piece, which is built in the rig's
-- frame: KitCape (art #1: its outside faces the camera and covers its hanger), KitHead and KitOutfit (fix round 1, F3
-- #4: the hat and its head form, the outfit and its class mannequin face the camera). A kit slot with no Kit row keeps
-- its slot's row.
local function faceFor(row: any, kit: boolean): number
	local faces = FX.Item.FaceDegrees
	local kitDegrees = if kit and not breaks.KitFaceDefault then faces["Kit" .. row.Slot] else nil
	return math.rad(kitDegrees or faces[row.Slot] or faces.Default)
end

-- Where Shared.Wear seats a hat's Handle on the head: the template Handle's AttachOffset, else Seats.Head.
local function hatOffset(kit: Model): CFrame
	local handle = kit.PrimaryPart
	local attr = if handle then handle:GetAttribute(ATTACH_OFFSET) else nil
	if typeof(attr) == "CFrame" then
		return attr
	elseif typeof(attr) == "Vector3" then
		return CFrame.new(attr)
	end
	return CFrame.new(Theme.KitArt.Seats.Head)
end

-- The lowest and highest world Y of a model's parts.
local function verticalExtent(model: Model): (number, number)
	local low, high = math.huge, -math.huge
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local cf, half = part.CFrame, part.Size / 2
			local reach = math.abs(cf.RightVector.Y) * half.X
				+ math.abs(cf.UpVector.Y) * half.Y
				+ math.abs(cf.LookVector.Y) * half.Z
			low = math.min(low, cf.Position.Y - reach)
			high = math.max(high, cf.Position.Y + reach)
		end
	end
	return low, high
end

-- The class's mannequin (RigPreview's class rig, its gear on when Stands.MannequinGear) on MannequinBase, its feet on
-- the plate's top centre (the base's Anchor); the Model's pivot is the rig's Torso, at rig scale.
local function buildMannequin(row: any, folder: Instance): (Model?, BasePart?, Model?)
	local class = Config.Meta.Classes.Rows[row.ClassId]
	local base = folder:FindFirstChild(STANDS.MannequinBase)
	if not class or not base or not base:IsA("Model") then
		warnOnce("no mannequin for " .. tostring(row.Id) .. ", the outfit rises alone")
		return nil, nil, nil
	end
	local rig = RigPreview.Clone(class.Look, if STANDS.MannequinGear then row.ClassId else nil)
	local torso = if rig then rig:FindFirstChild(TORSO_NAME) else nil
	if not rig or not torso or not torso:IsA("BasePart") then
		if rig then
			rig:Destroy()
		end
		warnOnce("no mannequin rig for " .. tostring(row.Id) .. ", the outfit rises alone")
		return nil, nil, nil
	end
	local stand = Instance.new("Model")
	local plate = base:Clone()
	plate:PivotTo(torso.CFrame * CFrame.new(0, -TORSO_ABOVE_FEET, 0))
	plate.Parent = stand
	rig.Parent = stand
	stand.WorldPivot = torso.CFrame
	return stand, torso, rig
end

-- Built at LidOpen, unparented: the stand scaled as the item was fitted and placed where the rig part it is worn on
-- would be (Shared.Wear.Attach inverted). Nil (the row rises alone) when the stands are off, with KitAssets off, or
-- with a model or the item's Handle missing.
local function buildStand(row: any, item: Model, kit: Model): Stand?
	if standsOverride == false or not KitAssets.Enabled() then
		return nil
	end
	local found = item:FindFirstChild(Theme.KitArt.HandleName)
	local handle: BasePart? = if found and found:IsA("BasePart") then found else nil
	local folder = assetsChild(STANDS.Folder)
	if not handle or not folder then
		warnOnce(
			"no stand for " .. tostring(row.Id) .. " (Assets." .. STANDS.Folder .. " or its Handle)"
		)
		return nil
	end
	local scale = item:GetScale() / kit:GetScale()
	local function scaled(cf: CFrame): CFrame
		return cf.Rotation + cf.Position * scale
	end
	local model: Model?, anchorPart: BasePart?, rig: Model? = nil, nil, nil
	local handleRel = CFrame.identity
	if row.Slot == "Outfit" then
		model, anchorPart, rig = buildMannequin(row, folder)
	else
		local name = STANDS.Models[row.Slot]
		local source = if name then folder:FindFirstChild(name) else nil
		local copy = if source and source:IsA("Model") then source:Clone() else nil
		local anchor = if copy then copy:FindFirstChild(STANDS.AnchorName) else nil
		if not copy or not anchor or not anchor:IsA("BasePart") then
			if copy then
				copy:Destroy()
			end
			warnOnce(
				"Assets."
					.. STANDS.Folder
					.. "."
					.. tostring(name)
					.. " is missing, the item rises alone"
			)
			return nil
		end
		model, anchorPart = copy, anchor
		handleRel = if row.Slot == "Head"
			then scaled(hatOffset(kit)):Inverse()
			else scaled(COS.CapeJointC1) * scaled(COS.CapeJointC0):Inverse()
	end
	if not model or not anchorPart then
		return nil
	end
	model.Name = STANDS.Name
	prepareParts(model)
	model:ScaleTo(scale)
	model:PivotTo(handle.CFrame * handleRel)
	return {
		Model = model,
		Kind = row.Slot,
		AnchorPart = anchorPart,
		Handle = handle,
		HandleRel = handleRel,
		Rel = item:GetPivot():ToObjectSpace(model:GetPivot()),
		Rig = rig,
		Rest = nil,
		ItemRest = nil,
		Rise = 0,
		Slide = 0,
		Parented = false,
	}
end

-- The stand's turn from End: once round over Stands.Turn, ending front on; none under reduced motion.
local function standTurn(s: Scene, t: number): number
	if s.Still or t < TIMES.End then
		return 0
	end
	return TWO_PI * eased(STANDS.Turn, (t - TIMES.End) / STANDS.Turn.Duration)
end

-- A turn of theta about the vertical through the stand's rest: its post's axis.
local function turnAbout(stand: Stand, theta: number): CFrame
	local rest = stand.Rest
	if not rest or theta == 0 then
		return CFrame.identity
	end
	local axis = rest.Position
	return CFrame.new(axis) * CFrame.Angles(0, theta, 0) * CFrame.new(-axis)
end

-- ─── Effect reveal (Slice 12) ──────────────────────────────────────────────

-- Shared.CosFx, Shared.Wear and Controllers.CosmeticFx, required on first use with KitAssets on only (kitTemplateOf's
-- rule), so a live client loads what it did before. A module that is not there means no effect reveal.
type FxModules = { CosFx: any, Wear: any, CosmeticFx: any }
local fxModules: FxModules? = nil

local function moduleIn(parent: Instance?, name: string): any
	local module = if parent then parent:FindFirstChild(name) else nil
	if module and module:IsA("ModuleScript") then
		return require(module) :: any
	end
	return nil
end

local function fxModulesNow(): FxModules?
	if fxModules then
		return fxModules
	end
	local cosFx = moduleIn(Shared, "CosFx")
	local wear = moduleIn(Shared, "Wear")
	local cosmeticFx = moduleIn(script.Parent, "CosmeticFx")
	if not cosFx or not wear or not cosmeticFx then
		return nil
	end
	local made: FxModules = { CosFx = cosFx, Wear = wear, CosmeticFx = cosmeticFx }
	fxModules = made
	return made
end

-- An effect step never stops the reveal: a failure warns once, and the card still rises, lands and holds.
local function fxGuarded(what: string, step: () -> ())
	local ok, err = pcall(step)
	if not ok then
		warnOnce("the effect " .. what .. " failed: " .. tostring(err))
	end
end

-- The won row's slot when its effect plays on the stage (FxReveal.Slots, KitAssets on, its Assets.Fx.Cos template),
-- else nil. A Head, Cape or Outfit row keeps its stand and never takes this.
local function fxSlotOf(row: any): string?
	if
		breaks.NoFxReveal
		or type(row) ~= "table"
		or not REVEAL_SLOTS[row.Slot]
		or not KitAssets.Enabled()
	then
		return nil
	end
	local modules = fxModulesNow()
	return if modules and modules.CosFx.Template(row.Id) then row.Slot else nil
end

-- The wisp's place at clock t: once round the card's rest every LapSeconds, from RarityPop.
local function wispPoint(s: Scene, t: number): Vector3
	local theta = TWO_PI * (t - TIMES.RarityPop) / WISP.LapSeconds
	return s.ItemRest + Vector3.new(math.cos(theta), 0, math.sin(theta)) * WISP.Radius
end

-- A KillFx at the chest's base, or a WinFx on the stand-in rig, through the room's preview API (a play replaces that
-- slot's last one at once).
local function playFxPreview(s: Scene)
	local modules = fxModules
	local slot = s.FxSlot
	if not modules or not slot then
		return
	end
	local id = s.Result.Row.Id
	local played = false
	if slot == KILL_SLOT then
		played = modules.CosmeticFx.PlayPreview(slot, id, CFrame.new(s.FxBase.Position)) == true
	elseif slot == WIN_SLOT then
		played = modules.CosmeticFx.PlayPreview(slot, id, s.Rig) == true
	end
	if played then
		s.FxPlays += 1
	end
end

-- From RarityPop, under a skip too, so the end frame shows it: a KillFx or WinFx plays now (and again in
-- updateFxReveal), an Aura goes on the rig until Stop, and a trail goes on the wisp: a Model with only a marker root,
-- in Temp, so Stop takes it.
local function startFxReveal(s: Scene)
	local modules = fxModules
	local slot = s.FxSlot
	if s.FxStarted or not modules or not slot then
		return
	end
	s.FxStarted = true
	local id = s.Result.Row.Id
	if slot == AURA_SLOT then
		modules.CosmeticFx.SyncPreview(s.Rig, { Aura = id })
		s.FxPlays += 1
	elseif slot == TRAIL_SLOT then
		local wisp = Instance.new("Model")
		wisp.Name = WISP.WispName
		local root = newMarker(ROOT_NAME, CFrame.new(wispPoint(s, s.Clock)), wisp)
		wisp.PrimaryPart = root
		table.insert(s.Temp, wisp)
		wisp.Parent = s.Cache.Model
		s.FxWisp = wisp
		s.FxWispRoot = root
		modules.Wear.AttachTrail(wisp, id)
		modules.CosmeticFx.SyncPreview(wisp, { DropTrail = id })
		s.FxPlays += 1
	else
		local every = REPLAY_SECONDS[slot]
		s.FxNext = if every then s.Clock + every else math.huge
		playFxPreview(s)
	end
end

-- Every step from RarityPop: the wisp on its lap, and a KillFx or WinFx again each ReplaySeconds (none under reduced
-- motion, whose one play is the first).
local function updateFxReveal(s: Scene, t: number)
	if not s.FxStarted then
		return
	end
	local root = s.FxWispRoot
	if root then
		root.CFrame = CFrame.new(wispPoint(s, t))
	end
	if not s.Still and t >= s.FxNext then
		local every = REPLAY_SECONDS[s.FxSlot or ""]
		s.FxNext = if every then t + every else math.huge
		fxGuarded("replay", function()
			playFxPreview(s)
		end)
	end
end

-- ─── Small helpers for cues ────────────────────────────────────────────────

local function playSound(s: Scene, key: string)
	table.insert(s.SoundLog, key)
	if not s.Skipping and not s.Manual then
		Sfx.Play(key)
	end
end

local function playClip(s: Scene, clipName: string, loop: boolean?)
	if not s.Skipping then
		table.insert(s.ClipLog, clipName)
		AnimationPlayer.Play(s.Rig, clipName, { Loop = loop })
	end
end

local function drive(s: Scene, start: number, seconds: number, run: (number) -> ())
	table.insert(s.Drivers, { Start = start, Seconds = seconds, Run = run })
end

-- One burst of an Assets.Fx emitter template. Half on a low-end device, none during a skip.
local function emit(
	s: Scene,
	templateName: string,
	holder: BasePart,
	count: number,
	colors: ColorSequence?
)
	if s.Skipping then
		return
	end
	local folder = assetsChild("Fx")
	local template = folder and folder:FindFirstChild(templateName)
	if not template then
		warnOnce("Assets.Fx." .. templateName .. " is missing")
		return
	end
	local copy = template:Clone()
	copy.Parent = holder
	table.insert(s.Temp, copy)
	local share = if s.LowEnd then FX.LowEndParticleShare else 1
	local amount = math.max(1, math.floor(count * share))
	for _, emitter in copy:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = false
			if colors then
				emitter.Color = colors
			end
			emitter:Emit(amount)
		end
	end
end

local function beamColors(staging: any): { Color3 }
	if staging.RainbowBeams then
		local colors: { Color3 } = {}
		for _, stop in Theme.RarityGradients.Mythic.Keypoints do
			table.insert(colors, stop.Value)
		end
		return colors
	end
	return { staging.BeamColor }
end

local function sparkleColors(staging: any): ColorSequence
	if staging.RainbowBeams then
		return Theme.RarityGradients.Mythic
	end
	return ColorSequence.new(staging.BeamColor)
end

-- ─── Controls ──────────────────────────────────────────────────────────────

-- The control scripts have no one off switch: GetControls, ControlModule.Enabled or nothing, depending on
-- the engine's layout and flags. Anchoring the character's root on this client needs none of them, and
-- it does not replicate. A respawn or a match ends the cutscene, so it only ever covers the hub.
local frozenRoot: BasePart? = nil
local frozenWasAnchored = false

local function freezeCharacter()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		frozenRoot = root
		frozenWasAnchored = root.Anchored
		root.Anchored = true
	end
end

local function thawCharacter()
	local root = frozenRoot
	frozenRoot = nil
	local humanoid = root and root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
	-- The server anchors a character when it dies, so a dead one stays as it is.
	if root and humanoid and humanoid.Health > 0 then
		root.Anchored = frozenWasAnchored
	end
end

-- ─── Cues ──────────────────────────────────────────────────────────────────

local function addPostEffects(s: Scene)
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "CutsceneGrade"
	grade.Brightness = FX.Grade.Brightness
	grade.Contrast = FX.Grade.Contrast
	grade.Saturation = FX.Grade.Saturation
	grade.TintColor = FX.Grade.TintColor
	grade.Parent = s.Camera
	s.Grade = grade
	if s.LowEnd then
		return
	end
	local dof = Instance.new("DepthOfFieldEffect")
	dof.Name = "CutsceneDof"
	dof.FarIntensity = FX.Dof.FarIntensity
	dof.NearIntensity = FX.Dof.NearIntensity
	dof.InFocusRadius = FX.Dof.InFocusRadius
	dof.Parent = s.Camera
	s.Dof = dof
end

local function cutToStage(s: Scene)
	s.Cut = true
	s.Camera.CameraType = Enum.CameraType.Scriptable
	s.Cache.Model.Parent = s.Camera
	addPostEffects(s)
	freezeCharacter()
	controlsFrozen = true
	GuiService.TouchControlsEnabled = false
	s.Hidden = true
	s.Hooks.SetHidden(true)
	playClip(s, CLIP.WalkIn)
end

local function lightTorch(s: Scene, index: number)
	local torch = s.Cache.Torches[index]
	if torch.Flame then
		torch.Flame.Enabled = true
	end
	if torch.Glow then
		torch.Glow.Enabled = true
	end
end

local function dropChest(s: Scene)
	s.Chest.Parent = s.Cache.Model
end

local function land(s: Scene)
	playSound(s, "ChestDrop")
	emit(s, FX.Dust.Template, s.FxBase, FX.Dust.Count)
	playClip(s, CLIP.Recoil)
end

local function rattleStart(s: Scene)
	playClip(s, CLIP.LidHeave)
	local row = FX.LockGlow
	local light = Instance.new("PointLight")
	light.Name = "LockGlow"
	light.Color = row.Color
	light.Range = row.Range
	light.Brightness = 0
	light.Parent = s.FxLock
	s.LockGlow = light
	drive(s, TIMES.Rattle, row.Motion.Duration, function(alpha: number)
		light.Brightness = row.Brightness * eased(row.Motion, alpha)
	end)
end

local function lidOpen(s: Scene)
	playClip(s, CLIP.Stagger)
	PropClips.Reset(s.Chest)
	if s.LockGlow then
		s.LockGlow.Enabled = false
	end
	local row = FX.MouthLight
	local light = Instance.new("PointLight")
	light.Name = "MouthLight"
	light.Color = row.Color
	light.Range = row.Range
	light.Brightness = 0
	light.Parent = s.FxMouth
	drive(s, TIMES.LidOpen, row.Motion.Duration, function(alpha: number)
		light.Brightness = row.Brightness * eased(row.Motion, alpha)
	end)
	local itemRow = s.Result.Row
	local kit = kitTemplateOf(itemRow)
	local item = buildItem(itemRow)
	s.Item = item
	s.ItemFace = faceFor(itemRow, kit ~= nil)
	local stand = if kit then buildStand(itemRow, item, kit) else nil
	if stand then
		s.Stand = stand
		table.insert(s.Temp, stand.Model)
	end
	-- Slice 12: whether this row's effect plays at RarityPop. Read here, the first reader of the row, as the item is.
	fxGuarded("lookup", function()
		s.FxSlot = fxSlotOf(itemRow)
	end)
end

local function lidBurst(s: Scene)
	playSound(s, "LidBurst")
	if not s.Skipping then
		s.Hooks.Flash()
	end
end

local function addBeams(s: Scene, staging: any)
	local row = FX.Beam
	local rotations = REVEAL.BeamRotations[staging.BeamCount] or {}
	local colors = beamColors(staging)
	local tips: { Attachment } = {}
	local directions: { Vector3 } = {}
	for index, degrees in rotations do
		local tip = Instance.new("Attachment")
		tip.Name = "BeamTip"
		tip.Parent = s.FxMouth
		local beam = Instance.new("Beam")
		beam.Name = "RevealBeam"
		beam.Attachment0 = s.MouthAttachment
		beam.Attachment1 = tip
		beam.Color = ColorSequence.new(colors[(index - 1) % #colors + 1])
		beam.Texture = Theme.Art.LightBeam
		beam.LightEmission = row.LightEmission
		beam.LightInfluence = 0
		beam.FaceCamera = true
		beam.Segments = 1
		beam.Width0 = row.Width0
		beam.Width1 = row.Width1
		beam.Transparency = NumberSequence.new(row.TransparencyFrom, row.TransparencyTo)
		beam.Parent = s.FxMouth
		table.insert(tips, tip)
		table.insert(directions, CFrame.Angles(0, 0, math.rad(degrees)).UpVector)
	end
	drive(s, TIMES.Stage, row.Motion.Duration, function(alpha: number)
		local length = row.Length * eased(row.Motion, alpha)
		for index, tip in tips do
			tip.Position = directions[index] * math.max(length, row.MinLength)
		end
	end)
end

-- A ring of voxel blocks running out across the floor from the pedestal.
local function addShockwave(s: Scene, staging: any)
	local row = FX.Shockwave
	local center = s.FxBase.Position
	local blocks: { Part } = {}
	for index = 1, row.Count do
		local block = newMarker("ShockwaveBlock", CFrame.new(center), s.Cache.Model)
		block.Size = row.BlockSize
		block.Material = Enum.Material.Neon
		block.Color = staging.Glow
		table.insert(s.Temp, block)
		blocks[index] = block
	end
	drive(s, TIMES.Stage, row.Motion.Duration, function(alpha: number)
		local radius = row.ToRadius * eased(row.Motion, alpha)
		local transparency = row.Transparency + (1 - row.Transparency) * alpha
		for index, block in blocks do
			local angle = index / row.Count * TWO_PI
			local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * radius
			block.CFrame = CFrame.new(center + out) * CFrame.Angles(0, -angle, 0)
			block.Transparency = transparency
		end
	end)
end

local function launchCubes(s: Scene, staging: any)
	local row = FX.Cubes
	local colors = beamColors(staging)
	local flying: { { Part: Part, Velocity: Vector3, Spin: Vector3 } } = {}
	for index = 1, row.Count do
		local cube = cubePool[index]
		if not cube then
			cube = Instance.new("Part")
			cube.Name = "VoxelCube"
			cube.Size = Vector3.one * row.Size
			cube.Material = Enum.Material.SmoothPlastic
			cube.Anchored = true
			cube.CanCollide = false
			cube.CanQuery = false
			cube.CanTouch = false
			cube.CastShadow = false
			cubePool[index] = cube
		end
		cube.Color = colors[(index - 1) % #colors + 1]
		cube.Transparency = 0
		cube.CFrame = CFrame.new(s.Mouth)
		cube.Parent = s.Cache.Model
		local angle = rng:NextNumber(0, TWO_PI)
		local speed = rng:NextNumber(row.MinSpeed, row.MaxSpeed)
		table.insert(flying, {
			Part = cube,
			Velocity = Vector3.new(
				math.cos(angle) * speed,
				rng:NextNumber(row.MinUp, row.MaxUp),
				math.sin(angle) * speed
			),
			Spin = Vector3.new(
				rng:NextNumber(-row.SpinRadians, row.SpinRadians),
				rng:NextNumber(-row.SpinRadians, row.SpinRadians),
				rng:NextNumber(-row.SpinRadians, row.SpinRadians)
			),
		})
	end
	drive(s, TIMES.Stage, row.Seconds, function(alpha: number)
		local seconds = alpha * row.Seconds
		for _, cube in flying do
			local fall = Vector3.yAxis * (row.Gravity / 2 * seconds * seconds)
			local spin = cube.Spin * seconds
			cube.Part.CFrame = CFrame.new(s.Mouth + cube.Velocity * seconds - fall)
				* CFrame.Angles(spin.X, spin.Y, spin.Z)
			cube.Part.Transparency = math.max(0, (alpha - row.FadeFrom) / (1 - row.FadeFrom))
			if alpha >= 1 then
				cube.Part.Parent = nil
			end
		end
	end)
end

-- Everything that depends on the rarity starts here.
local function stageRarity(s: Scene)
	local result = s.Result
	local staging = result.Staging
	local row = FX.RoomTint
	local grade = s.Grade
	if grade then
		local share = row.Share[tostring(result.Data.rarity)] or 0
		local tint = FX.Grade.TintColor:Lerp(staging.Glow, share)
		drive(s, TIMES.Stage, row.Motion.Duration, function(alpha: number)
			grade.TintColor = FX.Grade.TintColor:Lerp(tint, eased(row.Motion, alpha))
		end)
	end
	addBeams(s, staging)
	if s.Skipping then
		return
	end
	emit(s, FX.Sparkle.Template, s.FxMouth, staging.Sparkles, sparkleColors(staging))
	RewardFx.PostPulse(staging.BloomPeak)
	local rarity = tostring(result.Data.rarity)
	if FX.Shockwave.Rarities[rarity] then
		addShockwave(s, staging)
	end
	if FX.Cubes.Rarities[rarity] and not s.LowEnd then
		launchCubes(s, staging)
	end
end

local function itemRise(s: Scene)
	playSound(s, "ItemRise")
	if s.Item then
		s.Item.Parent = s.Cache.Model
	end
end

local function itemLand(s: Scene)
	local from, to = s.RootRest, s.Facing
	drive(s, TIMES.ItemLand, FX.RigTurn.Duration, function(alpha: number)
		s.Rig:PivotTo(from:Lerp(to, eased(FX.RigTurn, alpha)))
	end)
	if s.Skipping then
		return
	end
	local duplicate = s.Result.Data.duplicate == true
	playClip(s, if duplicate then CLIP.Shrug else CLIP.HoldAloft, not duplicate)
	local staging = s.Result.Staging
	emit(s, FX.Sparkle.Template, s.FxHands, staging.Sparkles, sparkleColors(staging))
	s.Hooks.OnItemLand()
end

-- R2-S10-FEEL: the stand's rest under the item's rest; it rises from the chest mouth (its top there at the start), on
-- the chest's centre line (art #2: Slide, Anchor_Chest's Z), unless reduced motion holds it at rest. Parented here
-- and posed by updateStand in this same step, so it is never seen before RarityPop. A skip runs this too.
local function placeStand(s: Scene)
	local stand = s.Stand
	if not stand or stand.Parented then
		return
	end
	local itemRest = CFrame.new(s.ItemRest) * CFrame.Angles(0, s.ItemFace, 0)
	local rest = itemRest * stand.Rel
	stand.ItemRest = itemRest
	stand.Rest = rest
	stand.Model:PivotTo(rest)
	local _, top = verticalExtent(stand.Model)
	stand.Rise = if s.Still then 0 else math.max(0, top - s.Mouth.Y)
	stand.Slide = if s.Still then 0 else s.FxBase.Position.Z - rest.Position.Z
	stand.Model.Parent = s.Cache.Model
	stand.Parented = true
end

local function rarityPop(s: Scene)
	placeStand(s)
	-- Slice 12: the won effect starts here, under a skip too, so the end frame shows it.
	fxGuarded("reveal", function()
		startFxReveal(s)
	end)
	if not s.Skipping then
		s.Hooks.OnRarityPop()
	end
end

local function finish(s: Scene)
	-- A duplicate holds calm after its shrug, at any rarity.
	if s.Result.Data.duplicate ~= true then
		local big = FX.CheerBig[tostring(s.Result.Data.rarity)] == true
		table.insert(s.ClipLog, if big then CLIP.CheerBig else CLIP.CheerSmall)
		AnimationPlayer.Play(s.Rig, if big then CLIP.CheerBig else CLIP.CheerSmall, { Loop = true })
	end
	if not s.Skipping then
		s.Hooks.OnEnd()
	end
end

local function addCue(s: Scene, at: number, name: string, run: (Scene) -> ())
	table.insert(s.Cues, { Time = at, Order = #s.Cues, Name = name, Run = run })
end

local function buildCues(s: Scene)
	addCue(s, s.CutAt, "Cut", cutToStage)
	for index in s.Cache.Torches do
		local at = s.CutAt + FX.Torch.FirstAt + (index - 1) * FX.Torch.GapSeconds
		addCue(s, at, "Torch" .. index, function(current: Scene)
			lightTorch(current, index)
		end)
	end
	addCue(s, TIMES.Drop, "Drop", dropChest)
	addCue(s, s.LandTime, "Land", land)
	addCue(s, TIMES.Rattle, "Rattle", rattleStart)
	local ticks = PropClips.EventTimes(CHEST_CLIP.Rattle, "RattleTick")
	for _, tick in if #ticks > 0 then ticks else FX.Rattle.Ticks do
		addCue(s, TIMES.Rattle + tick, "RattleTick", function(current: Scene)
			playSound(current, "ChestRattle")
		end)
	end
	addCue(s, TIMES.LidOpen, "LidOpen", lidOpen)
	local burst = FX.Burst
	local lockAt = PropClips.EventTimes(CHEST_CLIP.Burst, "LockPop")[1] or burst.LockDelay
	addCue(s, TIMES.LidOpen + lockAt, "LockPop", function(current: Scene)
		playSound(current, "LockPop")
	end)
	local lidAt = PropClips.EventTimes(CHEST_CLIP.Burst, "LidOpen")[1] or burst.LidDelay
	addCue(s, TIMES.LidOpen + lidAt, "LidBurst", lidBurst)
	addCue(s, TIMES.Stage, "Stage", stageRarity)
	addCue(s, TIMES.ItemRise, "ItemRise", itemRise)
	addCue(s, TIMES.ItemLand, "ItemLand", itemLand)
	addCue(s, TIMES.RarityPop, "RarityPop", rarityPop)
	addCue(s, TIMES.End, "End", finish)
	local throwAt = s.Hooks.ThrowAt
	if throwAt and Config.IsStudio then
		addCue(s, throwAt, "ProbeThrow", function()
			error("CutsceneProbe: a planned error")
		end)
	end
	table.sort(s.Cues, function(a: Cue, b: Cue): boolean
		if a.Time ~= b.Time then
			return a.Time < b.Time
		end
		return a.Order < b.Order
	end)
end

-- ─── The clock ─────────────────────────────────────────────────────────────

local function updateWipe(s: Scene, t: number)
	local wipe = s.Wipe
	if not wipe then
		return
	end
	local row = FX.Wipe
	if t >= row.UncoverAt + row.Stagger + row.TileSeconds then
		wipe.Gui:Destroy()
		s.Wipe = nil
		return
	end
	for _, tile in wipe.Tiles do
		local cover = math.clamp((t - tile.Delay) / row.TileSeconds, 0, 1)
		local uncover = math.clamp((t - row.UncoverAt - tile.Delay) / row.TileSeconds, 0, 1)
		local shown = cover * (1 - uncover)
		tile.Label.Visible = shown > 0
		tile.Label.Size = UDim2.fromScale(wipe.CellX * shown, wipe.CellY * shown)
	end
end

local function poseDrop(s: Scene, seconds: number)
	if PropClips.Has(CHEST_CLIP.Drop) then
		PropClips.Sample(s.Chest, CHEST_CLIP.Drop, seconds)
		return
	end
	local row = FX.Drop
	local height = row.Height * (1 - eased(row.Motion, seconds / row.Motion.Duration))
	s.Chest:PivotTo(s.ChestRest * CFrame.new(0, height, 0))
end

local function poseRattle(s: Scene, seconds: number)
	if s.Still then
		return
	end
	if PropClips.Has(CHEST_CLIP.Rattle) then
		PropClips.Sample(s.Chest, CHEST_CLIP.Rattle, seconds)
		return
	end
	local row = FX.Rattle
	local angle = 0
	for index, start in row.Ticks do
		local into = seconds - start
		if into >= 0 and into < row.Seconds then
			local wave = math.sin(into / row.Seconds * TWO_PI * row.Swings)
			angle = math.rad(row.Degrees[index]) * wave
		end
	end
	s.Chest:PivotTo(s.ChestRest * CFrame.Angles(0, 0, angle))
end

local function poseBurst(s: Scene, seconds: number)
	if PropClips.Has(CHEST_CLIP.Burst) then
		PropClips.Sample(s.Chest, CHEST_CLIP.Burst, seconds)
		return
	end
	local row = FX.Burst
	local open = eased(row.LidMotion, (seconds - row.LidDelay) / row.LidMotion.Duration)
	s.Lid.CFrame = s.HingeFrame
		* CFrame.Angles(math.rad(row.LidDegrees) * open, 0, 0)
		* s.HingeFrame:ToObjectSpace(s.LidRest)
	local lock, lockRest = s.Lock, s.LockRest
	if lock and lockRest then
		local flight = row.Lock
		local into = math.clamp(seconds - row.LockDelay, 0, flight.Seconds)
		local rise = flight.Up * into - flight.Gravity / 2 * into * into
		-- In the chest's axes: a filed mesh's own frame is turned 180 degrees from its pivot's.
		local frame = s.ChestRest.Rotation + lockRest.Position
		lock.CFrame = frame
			* CFrame.new(flight.Side * into, rise, -flight.Forward * into)
			* CFrame.Angles(math.rad(flight.Degrees) * into, 0, 0)
			* frame:ToObjectSpace(lockRest)
		lock.Transparency = if into >= flight.Seconds then 1 else 0
	end
end

local function updateChest(s: Scene, t: number)
	if t < TIMES.Drop then
		return
	elseif t < TIMES.Rattle then
		poseDrop(s, t - TIMES.Drop)
	elseif t < TIMES.LidOpen then
		poseRattle(s, t - TIMES.Rattle)
	else
		poseBurst(s, t - TIMES.LidOpen)
		if t >= TIMES.End and PropClips.Has(CHEST_CLIP.Idle) then
			local length = PropClips.Length(CHEST_CLIP.Idle) or 1
			PropClips.Sample(s.Chest, CHEST_CLIP.Idle, (t - TIMES.End) % math.max(length, 0.01))
		end
	end
end

local function updateFloorKick(s: Scene, t: number)
	if s.Still or s.KickDone or t < s.LandTime then
		return
	end
	local row = FX.FloorKick
	local active = false
	for _, plate in s.Cache.Plates do
		local alpha = (t - s.LandTime - plate.Delay) / row.Seconds
		if alpha >= 1 then
			plate.Part.CFrame = plate.Rest
		else
			active = true
			if alpha > 0 then
				plate.Part.CFrame = plate.Rest
					+ Vector3.yAxis * math.sin(alpha * math.pi) * row.Height
			end
		end
	end
	s.KickDone = not active
end

local function shotAt(s: Scene, t: number): (CFrame, number)
	local moves = s.Moves
	local index = 1
	for candidate, move in moves do
		if move.Time <= t then
			index = candidate
		end
	end
	local move = moves[index]
	local shot = s.Shots[move.Shot]
	local row = move.Motion
	if index == 1 or not row then
		return shot.CFrame, shot.Fov
	end
	local from = s.Shots[moves[index - 1].Shot]
	local alpha = eased(row, (t - move.Time) / row.Duration)
	return from.CFrame:Lerp(shot.CFrame, alpha), from.Fov + (shot.Fov - from.Fov) * alpha
end

local function kickAt(s: Scene, t: number): CFrame
	local into = t - s.LandTime
	local row = FX.CameraKick
	if s.Still or into < 0 or into >= row.Seconds then
		return CFrame.identity
	end
	local fade = 1 - into / row.Seconds
	local wave = math.sin(into / row.Seconds * TWO_PI * row.Waves) * fade
	return CFrame.new(0, -row.Studs * wave, 0) * CFrame.Angles(math.rad(row.Degrees) * wave, 0, 0)
end

local function updateCamera(s: Scene, t: number)
	if not s.Cut then
		return
	end
	local cframe, fov = shotAt(s, t)
	local camera = s.Camera
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable -- anything else that resets it must not win
	end
	camera.CFrame = cframe * kickAt(s, t)
	camera.FieldOfView = fov
	camera.Focus = CFrame.new(s.Focus)
	if s.Dof then
		s.Dof.FocusDistance = (cframe.Position - s.Focus).Magnitude
	end
end

local function updateItem(s: Scene, t: number)
	local item = s.Item
	if not item or t < TIMES.ItemRise then
		return
	end
	local row = FX.Item
	local position: Vector3
	local yaw: number
	if t < TIMES.ItemLand then
		local alpha = eased(row.Rise, (t - TIMES.ItemRise) / (TIMES.ItemLand - TIMES.ItemRise))
		position = s.Mouth:Lerp(s.Hands, alpha)
		yaw = (alpha - 1) * row.SpinTurns * TWO_PI
	else
		if t < TIMES.RarityPop then
			position = s.Hands
		else
			position = s.Hands:Lerp(
				s.ItemRest,
				eased(row.Settle, (t - TIMES.RarityPop) / row.Settle.Duration)
			)
		end
		yaw = math.rad(row.SwayDegrees) * math.sin((t - TIMES.ItemLand) / row.SwaySeconds * TWO_PI)
	end
	local stand = s.Stand
	if stand and stand.Parented then
		-- R2-S10-FEEL: on a stand the sway eases out with the settle, and from End the item turns with its stand.
		yaw *= 1 - eased(row.Settle, (t - TIMES.RarityPop) / row.Settle.Duration)
	end
	local pose = CFrame.new(position) * CFrame.Angles(0, s.ItemFace + yaw, 0)
	if stand and stand.Parented then
		pose = turnAbout(stand, standTurn(s, t)) * pose
	end
	item:PivotTo(pose)
end

-- R2-S10-FEEL: the stand from RarityPop: Rest lowered by Rise and slid by Slide, both easing to 0 on Item.Settle,
-- then from End turned once with its item about the vertical through Rest.
local function updateStand(s: Scene, t: number)
	local stand = s.Stand
	local rest = if stand then stand.Rest else nil
	if not stand or not rest or not stand.Parented then
		return
	end
	local settle = FX.Item.Settle
	local left = 1 - eased(settle, (t - TIMES.RarityPop) / settle.Duration)
	local pose = CFrame.new(0, -stand.Rise * left, stand.Slide * left) * rest
	stand.Model:PivotTo(turnAbout(stand, standTurn(s, t)) * pose)
end

local function runDrivers(s: Scene, t: number)
	for index = #s.Drivers, 1, -1 do
		local driver = s.Drivers[index]
		local alpha = math.clamp((t - driver.Start) / driver.Seconds, 0, 1)
		driver.Run(alpha)
		if alpha >= 1 then
			table.remove(s.Drivers, index)
		end
	end
end

local function advance(s: Scene, t: number)
	s.Clock = t
	while true do
		local cue = s.Cues[s.NextCue]
		if not cue or cue.Time > t then
			break
		end
		s.NextCue += 1
		table.insert(s.CueLog, cue.Name)
		cue.Run(s)
		if scene ~= s then
			return -- a hook ended the cutscene
		end
	end
	updateWipe(s, t)
	updateChest(s, t)
	updateFloorKick(s, t)
	runDrivers(s, t)
	updateItem(s, t)
	updateStand(s, t)
	updateFxReveal(s, t)
	updateCamera(s, t)
end

local function fail(s: Scene, message: string)
	if scene ~= s then
		return
	end
	warn("[ChestCutscene] " .. message)
	ChestCutscene.Stop()
	s.Hooks.OnError(message)
end

local function turn(s: Scene, t: number)
	local ok, err = pcall(advance, s, t)
	if not ok then
		fail(s, tostring(err))
	end
end

-- ─── Start ─────────────────────────────────────────────────────────────────

local function buildWipe(): Wipe?
	local row = FX.Wipe
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local camera = workspace.CurrentCamera
	if not playerGui or not camera then
		return nil
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "ChestWipe"
	gui.DisplayOrder = row.DisplayOrder
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local size = camera.ViewportSize
	local rows = row.Rows
	local cols = math.clamp(math.ceil(rows * size.X / math.max(size.Y, 1)), 1, row.MaxCols)
	local tiles: { Tile } = {}
	for y = 1, rows do
		for x = 1, cols do
			local label = Instance.new("ImageLabel")
			label.Name = "WipeTile"
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.BackgroundColor3 = row.Color
			label.BorderSizePixel = 0
			label.Image = Theme.Art.StudTile
			label.ImageTransparency = row.StudTransparency
			label.ScaleType = Enum.ScaleType.Tile
			label.TileSize = row.StudTile
			label.Position = UDim2.fromScale((x - 0.5) / cols, (y - 0.5) / rows)
			label.Size = UDim2.fromScale(0, 0)
			label.Visible = false
			label.Parent = gui
			local share = (x + y - 2) / math.max(cols + rows - 2, 1)
			table.insert(tiles, { Label = label, Delay = share * row.Stagger })
		end
	end
	gui.Parent = playerGui
	return {
		Gui = gui,
		Tiles = tiles,
		CellX = row.Overlap / cols,
		CellY = row.Overlap / rows,
	}
end

local function aliveHumanoid(): Humanoid?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return if humanoid and humanoid.Health > 0 then humanoid else nil
end

local function watchCharacter(s: Scene, humanoid: Humanoid)
	local function abort()
		if scene == s then
			s.Hooks.OnAbort()
			if scene == s then
				ChestCutscene.Stop()
			end
		end
	end
	table.insert(s.Connections, humanoid.Died:Connect(abort))
	table.insert(s.Connections, player.CharacterRemoving:Connect(abort))
	table.insert(s.Connections, player.CharacterAdded:Connect(abort))
end

local function begin(data: { [string]: any }, row: any, staging: any, hooks: Hooks): boolean
	local camera = workspace.CurrentCamera
	local humanoid = aliveHumanoid()
	if not camera or not humanoid or player:GetAttribute("Mode") ~= nil then
		return false -- a match never loses its camera or controls to a late roll
	end
	local cache = loadStage()
	if not cache then
		return false
	end
	local chest = newChest(chestKey(tostring(data.crateId)))
	if not chest then
		return false
	end
	local rig = RigPreview.Clone()
	if not rig then
		chest:Destroy()
		warnOnce("no character to clone, using the 2D reveal")
		return false
	end
	table.insert(pending, chest)
	table.insert(pending, rig)
	local stage = cache.Model
	local anchorChest = (partOf(stage, "Anchor_Chest") :: BasePart).CFrame
	local anchorRig = (partOf(stage, "Anchor_Character") :: BasePart).CFrame
	local itemRest = (partOf(stage, "Anchor_ItemRest") :: BasePart).Position
	local viewport = camera.ViewportSize
	local aspect = viewport.X / math.max(viewport.Y, 1)
	local focus = anchorChest.Position + Vector3.yAxis * FX.FocusHeight
	local shots: { [string]: Shot } = {}
	for _, name in SHOTS do
		shots[name] = fitShot(cache, partOf(stage, name) :: BasePart, focus, aspect)
	end

	placeChest(chest, anchorChest)
	PropClips.Capture(chest)
	local body = partOf(chest, "Body") :: BasePart
	local lid = partOf(chest, "Lid") :: BasePart
	local lock = partOf(chest, "Lock")
	local chestRest = chest:GetPivot()
	local chestTurn = chestRest.Rotation
	local lidBack = lid.Position + chestTurn * (lid.Size * Vector3.new(0, -0.5, 0.5))
	local hinge = attachmentPoint(body, "Hinge", lidBack)
	local mouth = attachmentPoint(body, "Mouth", body.Position + Vector3.yAxis * (body.Size.Y / 2))
	local seat = attachmentPoint(
		body,
		"LockSeat",
		if lock
			then lock.Position
			else lid.Position + chestTurn * (lid.Size * Vector3.new(0, 0, -0.5))
	)

	local rootRest = anchorRig * CFrame.new(0, CharacterRig.RootCenterY(), 0)
	rig:PivotTo(rootRest)
	rig.Parent = stage
	AnimationPlayer.AttachPreview(rig)
	local endAt = shots.Cam_End.CFrame.Position
	local facing = CFrame.lookAt(rootRest.Position, Vector3.new(endAt.X, rootRest.Y, endAt.Z))
	local itemRow = FX.Item
	local hands = facing.Position
		+ facing.LookVector * itemRow.HandsForward
		+ Vector3.yAxis * (itemRow.HandsHeight - CharacterRig.RootCenterY())

	local fxMouth = newMarker("FxMouth", CFrame.new(mouth), stage)
	local fxBase = newMarker("FxBase", CFrame.new(anchorChest.Position), stage)
	local fxHands = newMarker("FxHands", CFrame.new(hands), stage)
	local fxLock = newMarker("FxLock", CFrame.new(seat), stage)
	table.insert(pending, fxMouth)
	table.insert(pending, fxBase)
	table.insert(pending, fxHands)
	table.insert(pending, fxLock)
	local mouthAttachment = Instance.new("Attachment")
	mouthAttachment.Name = "MouthAttachment"
	mouthAttachment.Parent = fxMouth

	local still = RewardFx.IsReducedMotion()
	local instant = hooks.Instant == true
	local landOffset = PropClips.EventTimes(CHEST_CLIP.Drop, "Land")[1] or FX.Drop.Motion.Duration
	local s: Scene = {
		Result = { Data = data, Row = row, Staging = staging },
		Hooks = hooks,
		Camera = camera,
		Cache = cache,
		Chest = chest,
		Body = body,
		Lid = lid,
		Lock = lock,
		Rig = rig,
		Item = nil,
		ItemFace = 0,
		Stand = nil,
		FxSlot = nil,
		FxStarted = false,
		FxPlays = 0,
		FxNext = math.huge,
		FxWisp = nil,
		FxWispRoot = nil,
		RootRest = rootRest,
		Facing = facing,
		Hands = hands,
		Mouth = mouth,
		ItemRest = itemRest,
		Focus = focus,
		ChestRest = chestRest,
		HingeFrame = CFrame.new(hinge) * chestRest.Rotation,
		LidRest = lid.CFrame,
		LockRest = if lock then lock.CFrame else nil,
		LandTime = TIMES.Drop + landOffset,
		CutAt = if instant or still then 0 else FX.Wipe.CutAt,
		Shots = shots,
		Moves = buildMoves(),
		Saved = {
			CameraType = camera.CameraType,
			Subject = camera.CameraSubject,
			Fov = camera.FieldOfView,
			CFrame = camera.CFrame,
			Focus = camera.Focus,
			Touch = GuiService.TouchControlsEnabled,
		},
		StartedAt = os.clock(),
		Clock = 0,
		Manual = hooks.Manual == true and Config.IsStudio,
		Still = still,
		LowEnd = RewardFx.IsLowEnd(),
		Skipping = false,
		Cut = false,
		Hidden = false,
		KickDone = false,
		Cues = {},
		NextCue = 1,
		Drivers = {},
		Temp = { rig, chest, fxMouth, fxBase, fxHands, fxLock },
		Connections = {},
		FxMouth = fxMouth,
		FxBase = fxBase,
		FxHands = fxHands,
		FxLock = fxLock,
		MouthAttachment = mouthAttachment,
		LockGlow = nil,
		Wipe = if instant or still then nil else buildWipe(),
		Grade = nil,
		Dof = nil,
		CueLog = {},
		SoundLog = {},
		ClipLog = {},
	}
	scene = s
	table.clear(pending)
	buildCues(s)
	watchCharacter(s, humanoid)
	advance(s, 0)
	if scene == s then
		table.insert(
			s.Connections,
			RunService.Heartbeat:Connect(function()
				if scene ~= s then
					return
				end
				if s.Manual then
					updateCamera(s, s.Clock) -- a held frame keeps its shot
				else
					turn(s, os.clock() - s.StartedAt)
				end
			end)
		)
	end
	return true
end

function ChestCutscene.Start(data: { [string]: any }, row: any, staging: any, hooks: Hooks): boolean
	ChestCutscene.Stop()
	if not CUTSCENE.Enabled then
		return false
	end
	local ok, result = pcall(begin, data, row, staging, hooks)
	if not ok then
		warn("[ChestCutscene] could not start: " .. tostring(result))
		ChestCutscene.Stop()
		for _, inst in pending do
			inst:Destroy()
		end
		table.clear(pending)
		return false
	end
	return result == true
end

function ChestCutscene.SkipToEnd()
	local s = scene
	if not s or s.Clock >= TIMES.End then
		return
	end
	s.Skipping = true
	s.StartedAt = os.clock() - TIMES.End
	local ok, err = pcall(advance, s, TIMES.End)
	s.Skipping = false
	if not ok then
		fail(s, tostring(err))
	end
end

local function safely(step: () -> ())
	local ok, err = pcall(step)
	if not ok then
		warn("[ChestCutscene] a stop step failed: " .. tostring(err))
	end
end

function ChestCutscene.Stop()
	local s = scene
	if not s then
		return
	end
	scene = nil
	safely(function()
		for _, connection in s.Connections do
			connection:Disconnect()
		end
	end)
	safely(function()
		if s.Cut then
			local camera = s.Camera
			local saved = s.Saved
			camera.CameraType = saved.CameraType
			camera.FieldOfView = saved.Fov
			camera.CFrame = saved.CFrame
			camera.Focus = saved.Focus
			-- A match can swap the character while the camera is away, and the old one can keep its parent.
			local character = player.Character
			local subject = saved.Subject
			local stillHere = subject
				and subject:IsDescendantOf(workspace)
				and (not subject:IsA("Humanoid") or subject.Parent == character)
			camera.CameraSubject = if stillHere
				then subject
				else character and character:FindFirstChildOfClass("Humanoid")
		end
	end)
	safely(function()
		if controlsFrozen then
			controlsFrozen = false
			thawCharacter()
			GuiService.TouchControlsEnabled = s.Saved.Touch
		end
	end)
	safely(function()
		if s.Hidden then
			s.Hidden = false
			s.Hooks.SetHidden(false)
		end
	end)
	safely(function()
		RewardFx.ClearPulse()
		if s.Grade then
			s.Grade:Destroy()
		end
		if s.Dof then
			s.Dof:Destroy()
		end
		if s.Wipe then
			s.Wipe.Gui:Destroy()
			s.Wipe = nil
		end
	end)
	safely(function()
		-- Slice 12: the effect reveal's previews (a KillFx on Terrain, a WinFx or Aura on the rig, the wisp's stream) go
		-- before the stage does. The wisp itself is in Temp.
		local modules = fxModules
		if s.FxSlot and modules then
			modules.CosmeticFx.ClearPreview()
		end
	end)
	safely(function()
		if s.Item then
			s.Item:Destroy()
		end
		for _, inst in s.Temp do
			inst:Destroy()
		end
		for _, cube in cubePool do
			cube.Parent = nil
		end
	end)
	safely(function()
		resetStage(s.Cache)
	end)
end

function ChestCutscene.Preload()
	local list: { Instance } = {}
	local vault = assetsChild("Vault")
	if vault then
		table.insert(list, vault)
	end
	-- R2-S10-FEEL: the reveal stands, with KitAssets on only (no client reads them otherwise).
	local stands = if KitAssets.Enabled() then assetsChild(STANDS.Folder) else nil
	if stands then
		table.insert(list, stands)
	end
	local models = assetsChild("Models")
	for _, crateId in Config.Meta.Crates.Order do
		local chest = KitAssets.Model("Chest_" .. chestKey(crateId))
		if chest then
			table.insert(list, chest)
		end
	end
	-- Every item that can rise, in Config's order, once a session: the real item must not arrive late,
	-- and a list made before any roll says nothing about one.
	for _, row in Config.Meta.Cosmetics.List do
		local template = itemTemplate(row)
		if template then
			table.insert(list, template)
		end
	end
	if #list > 0 then
		pcall(ContentProvider.PreloadAsync, ContentProvider, list)
	end
	-- A big mesh first shown mid-shot arrives late, even preloaded: one copy of each chest stays in the
	-- world for the session, out of every shot, so the Drop is never empty.
	local camera = workspace.CurrentCamera
	if camera and models and not camera:FindFirstChild("CutsceneWarm") then
		local warm = Instance.new("Folder")
		warm.Name = "CutsceneWarm"
		local warmed: { [string]: boolean } = {} -- Slice 12: two rows may share one chest Model
		for _, crateId in Config.Meta.Crates.Order do
			local key = chestKey(crateId)
			local chest = if warmed[key] then nil else KitAssets.Model("Chest_" .. key)
			warmed[key] = true
			if chest and chest:IsA("Model") then
				local copy = chest:Clone()
				prepareParts(copy)
				copy:PivotTo(CFrame.new(CUTSCENE.StagePosition - Vector3.yAxis * FX.WarmDrop))
				copy.Parent = warm
			end
		end
		warm.Parent = camera
	end
end

-- The signed turn about world up from one frame to another, in degrees.
local function yawBetween(from: CFrame, to: CFrame): number
	local a, b = from.RightVector, to.RightVector
	return math.deg(math.atan2(a:Cross(b).Y, a:Dot(b)))
end

-- R2-S10-FEEL: the stand as the probe reads it (C153 Stands), or nil with no stand this reveal.
local function standDebug(s: Scene): { [string]: any }?
	local stand = s.Stand
	if not stand then
		return nil
	end
	local anchor = stand.AnchorPart.CFrame
	local wanted = stand.Handle.CFrame * stand.HandleRel
	local out: { [string]: any } = {
		kind = stand.Kind,
		parented = stand.Parented,
		anchorError = (anchor.Position - wanted.Position).Magnitude,
		anchorDeg = math.deg(math.acos(math.clamp(anchor.UpVector:Dot(wanted.UpVector), -1, 1))),
		mouth = s.Mouth.Y,
		rise = stand.Rise,
		slide = stand.Slide,
	}
	local rest, itemRest, item = stand.Rest, stand.ItemRest, s.Item
	if stand.Parented and rest and itemRest and item then
		local low, high = verticalExtent(stand.Model)
		out.top = high
		out.bottom = low
		out.yaw = yawBetween(rest, stand.Model:GetPivot())
		out.itemYaw = yawBetween(itemRest, item:GetPivot())
		local toCamera = s.Shots.Cam_End.CFrame.Position - anchor.Position
		out.backDot = if toCamera.Magnitude > 0 then (-anchor.LookVector):Dot(toCamera.Unit) else 0
		-- Fix round 1 (F3 #4): the rig part's front toward Cam_End (the mannequin's torso, for an outfit).
		out.frontDot = -out.backDot
	end
	local rig = stand.Rig
	local gear = Config.Meta.ClassGear
	if rig then
		local band = rig:GetAttribute("TeamColor") -- CharacterRig.ApplyLook's class band
		out.gearAdded = if gear then rig:GetAttribute(gear.AddedAttribute) else nil
		out.band = if typeof(band) == "Color3" then band:ToHex() else nil
	end
	return out
end

-- The CosmeticFx instances under a model (the rig's WinFx and Aura, the wisp's stream).
local function fxCount(model: Instance?): number
	local count = 0
	for _, inst in if model then model:GetDescendants() else {} do
		if string.sub(inst.Name, 1, #FX_PREFIX) == FX_PREFIX then
			count += 1
		end
	end
	return count
end

-- Slice 12: the effect reveal as the probe reads it (C135 Reveal), or nil when this row has none.
local function fxDebug(s: Scene): { [string]: any }?
	if not s.FxSlot then
		return nil
	end
	local root = s.FxWispRoot
	return {
		slot = s.FxSlot,
		id = s.Result.Row.Id,
		started = s.FxStarted,
		plays = s.FxPlays,
		wisp = s.FxWisp ~= nil,
		wispAt = if root then root.Position else nil,
		baseAt = s.FxBase.Position,
		itemRest = s.ItemRest,
		rigFx = fxCount(s.Rig),
		wispFx = fxCount(s.FxWisp),
	}
end

function ChestCutscene.Debug(): { [string]: any }
	local s = scene
	return {
		Playing = s ~= nil,
		Clock = if s then s.Clock else 0,
		ControlsFrozen = controlsFrozen,
		StageParented = stageCache ~= nil and stageCache.Model.Parent ~= nil,
		Stand = if s then standDebug(s) else nil,
		fx = if s then fxDebug(s) else nil,
	}
end

-- ─── Studio only (Controllers.CutsceneProbe, harness C50 and C51) ──────────

local function number3(value: number): string
	return string.format("%.3f", value)
end

local function frameText(cframe: CFrame): string
	local parts: { string } = {}
	for _, value in { cframe:GetComponents() } do
		table.insert(parts, number3(value))
	end
	return table.concat(parts, ",")
end

-- Holds the character on one frame of its clip, for a capture of that moment.
function ChestCutscene._PauseRig(paused: boolean)
	assert(Config.IsStudio, "ChestCutscene._PauseRig runs in Studio only")
	local s = scene
	if s then
		AnimationPlayer.SetPaused(s.Rig, paused)
	end
end

-- Turns a Manual cutscene's clock.
function ChestCutscene._Seek(seconds: number)
	assert(Config.IsStudio, "ChestCutscene._Seek runs in Studio only")
	local s = scene
	if s and s.Manual then
		turn(s, seconds)
	end
end

function ChestCutscene._TestAbort()
	assert(Config.IsStudio, "ChestCutscene._TestAbort runs in Studio only")
	local s = scene
	if s then
		s.Hooks.OnAbort()
		if scene == s then
			ChestCutscene.Stop()
		end
	end
end

-- Everything a player could see or hear of the scene so far, as text, so two rarities can be compared.
function ChestCutscene._Snapshot(): string
	assert(Config.IsStudio, "ChestCutscene._Snapshot runs in Studio only")
	local s = scene
	if not s then
		return "no scene"
	end
	local out: { string } = {
		"clock " .. number3(s.Clock),
		"cues " .. table.concat(s.CueLog, ","),
		"sounds " .. table.concat(s.SoundLog, ","),
		"clips " .. table.concat(s.ClipLog, ","),
	}
	if s.Cut then
		local camera = s.Camera
		table.insert(out, "camera " .. camera.CameraType.Name .. " " .. frameText(camera.CFrame))
		table.insert(out, "fov " .. number3(camera.FieldOfView))
	end
	local census: { [string]: number } = {}
	for _, inst in s.Cache.Model:GetDescendants() do
		census[inst.ClassName] = (census[inst.ClassName] or 0) + 1
	end
	local classes: { string } = {}
	for class, count in census do
		table.insert(classes, class .. "=" .. count)
	end
	table.sort(classes)
	table.insert(out, "stage " .. table.concat(classes, ","))
	local chestParts: { string } = {}
	for _, inst in s.Chest:GetDescendants() do
		if inst:IsA("BasePart") then
			table.insert(
				chestParts,
				inst.Name
					.. " "
					.. frameText(inst.CFrame)
					.. " "
					.. tostring(inst.Size)
					.. " "
					.. inst.Transparency
			)
		end
	end
	table.sort(chestParts)
	table.insert(out, "chest " .. table.concat(chestParts, ";"))
	table.insert(out, "rig " .. frameText(s.Rig:GetPivot()))
	for index, torch in s.Cache.Torches do
		table.insert(
			out,
			"torch"
				.. index
				.. " "
				.. tostring(torch.Flame and torch.Flame.Enabled)
				.. " "
				.. tostring(torch.Glow and torch.Glow.Enabled)
		)
	end
	for _, plate in s.Cache.Plates do
		table.insert(out, "plate " .. plate.Part.Name .. " " .. frameText(plate.Part.CFrame))
	end
	local glow = s.LockGlow
	if glow then
		table.insert(out, "lockglow " .. tostring(glow.Color) .. " " .. number3(glow.Brightness))
	end
	local bloom = s.Camera:FindFirstChild("RewardBloom")
	if bloom and bloom:IsA("BloomEffect") then
		table.insert(out, "bloom " .. tostring(bloom.Enabled) .. " " .. number3(bloom.Intensity))
	end
	local pulseGrade = s.Camera:FindFirstChild("RewardGrade")
	if pulseGrade and pulseGrade:IsA("ColorCorrectionEffect") then
		table.insert(
			out,
			"pulsegrade " .. tostring(pulseGrade.Enabled) .. " " .. number3(pulseGrade.Brightness)
		)
	end
	local grade = s.Grade
	if grade then
		table.insert(
			out,
			"grade "
				.. tostring(grade.TintColor)
				.. " "
				.. number3(grade.Brightness)
				.. " "
				.. number3(grade.Saturation)
		)
	end
	local stand = s.Stand
	if stand and stand.Parented then
		table.insert(out, "stand " .. stand.Kind .. " " .. frameText(stand.Model:GetPivot()))
	end
	table.insert(out, "item " .. tostring(s.Item ~= nil))
	return table.concat(out, "\n")
end

-- R2-S10-FEEL, Studio only: no stand on a reveal (false, C153 Stands' control); nil gives them back. The next Start
-- reads it.
function ChestCutscene._SetStands(on: boolean?)
	assert(Config.IsStudio, "ChestCutscene._SetStands runs in Studio only")
	standsOverride = on
end

-- FEEL fix round 1, Studio only: a check's control. "KitFaceDefault": a kit piece skips its Kit<Slot> row and faces its
-- slot's row, so a kit hat or outfit takes Default 180 as before the fix and shows Cam_End its back, the mannequin too
-- (C153 Stands' heading control). Off (false) gives the rows back. The next LidOpen reads it.
-- Slice 12: "NoFxReveal": a won effect row rises as its card and plays nothing (C135 Reveal's control); the next
-- LidOpen reads it too.
function ChestCutscene._SetBreak(name: string, on: boolean)
	assert(Config.IsStudio, "ChestCutscene._SetBreak runs in Studio only")
	breaks[name] = if on then true else nil
end

return ChestCutscene
