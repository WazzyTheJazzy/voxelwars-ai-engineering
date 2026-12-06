--!strict
--[[
	WardrobeStage (client)
	======================
	The dressing room's 3D half (architecture-wardrobe.md section 7, 2a): the saved stage, the wipe, the camera, the
	clone of you, the turntable, the Drop Trail lap, the wear ring, the try-on sparkle, the easel board and the lights.
	Display only: nothing here is sent to the server. Required only by Controllers.Wardrobe, so never with the room off.
	  Load()                      clone Assets.Wardrobe once (cached), PivotTo StagePosition, CastShadow off; false and
	                              one warning if a Theme.Wardrobe.Required child is missing
	  Cover(onCovered, reduced)   PlayerGui.WardrobeWipe covers (Theme.Wardrobe.Wipe), or a ReducedFade fade; then
	                              onCovered runs once, and the cover holds until Uncover
	  Uncover(instant?)           the cover leaves (instant: at once)
	  Enter(camera, dress, tag, vip)  saves the camera and goes Scriptable, the stage under it with its grade, your root
	                              frozen, the clone built and dressed (slot -> id) with its tag, the lights on; false
	                              (nothing left behind) without a stage or a character to copy
	  Leave()                     idempotent, every step under its own pcall: the camera back exactly, the root thawed,
	                              the clone, effects and grade gone, lights off, the stage unparented and reset
	  Apply(slot, id?, motion?)   one slot on the clone at once; nil or "" is the default look, or nothing. motion:
	                              TryOn(slot) after it (R2-S10-FEEL). It drops a TryOnPiece still waiting for the slot
	  TryOnPiece(slot, id, sparkle, rarity?)  a card's try-on (FEEL fix rounds 1-2): the old piece stays until the new
	                              one can be drawn whole. From the tap a veiled copy of it (WearFeel.Load.
	                              VeilTransparency: drawn, not seen) sits in place on the stage, so the renderer fetches
	                              what it draws with then. Revision 2, Aiden's "quick, then sharpens": the swap waits
	                              until the copy has been drawn for Load.MinSeconds, its meshes read Success with Load.
	                              SettleSeconds since the last one on its way, and each texture has finished its first
	                              phase or was never asked for (it may sharpen after), at most Load.MaxSeconds after the
	                              tap; each floor also lasts Load.MinFrames drawn frames. Then the swap, Sparkle(slot,
	                              rarity) when sparkle, and
	                              TryOn(slot) start in one frame. A piece that settled this visit, or a slot with no kit
	                              template, swaps at once. The last tap wins: a later call or Apply on the slot drops the
	                              wait and its copy, so nothing stacks
	  TryOn(slot) -> boolean      R2-S10-FEEL: the piece in slot plays AnimationPlayer.TryOn, except under reduced
	                              motion and for an outfit under the match look, where it stays at rest. TryOnPiece
	                              calls it after Sparkle, so the sparkle's box is the piece at rest
	  SetChip(slot, free, instant?)  the chip's shot and turn; SetFree(free) reframes after a layout change. PH-2: the
	                              shot's row reaches BoxFor and SolveShot through WardrobeRules.ShotRow(row, free), so
	                              the phone's side column frames with the row's PhoneSide fields and nothing else does
	  PullIn(seconds)             the open's push-in from OpenPull times the shot's distance
	  TurnBy(deg), TurnTo(deg, seconds?), SetTurnInput(key, stick), Zoom(mult)
	  SetTag(spec, vip), SetFrame(color?), Ring()
	  SetMatchLook(classId?)      the class's gear and the outfit under it; a class look asked for while a card's
	                              outfit is still waiting goes on with that outfit at its swap (review fix1 #1), and
	                              its gear is drawn veiled with the outfit's copy meanwhile (fix round 2)
	  Sparkle(slot, rarity?)      a try-on's burst, chosen by WardrobeRules.SparkleFor (R2-S10-FEEL): below
	                              WearFeel.Sparkle.From, 2a's RaritySparkle on the piece, tinted the neutral
	                              WearFeel.Sparkle.RoomColor (fix round 1); from it up, Assets.Fx.WearSparkle's sparks in
	                              the rarity's colour on a box round the worn piece (Pad). Live bursts' counts plus the
	                              new one stay within Budgets.RoomParticles, else it is refused (false); none under
	                              reduced motion
	  Replay(slot)                Slice 11: the KillFx or WinFx preview again (a re-tap of the card)
	  Model(), Clone(), SetFlexListener(fn?), Debug()  Debug().load: the try-ons still waiting by slot, the veiled
	                              copies alive, and the last swap's rule (firstPhase, resident, cap or cached), wait,
	                              drawn time and frames, each texture's phase, and fetch reads (at the tap, each change
	                              while it waited, at the swap and after it), frames and Unix ms. Debug().fx: the
	                              room's previews (Controllers.CosmeticFx) and the Prefix instances on the stage
	Slice 11 (roblox-architect-slice11-vfx.md decision 12): the clone shows the room's effects through Controllers.CosmeticFx.
	Enter strips the town's effects the clone was copied with and, once dressed, syncs its aura, Void trail stream and item
	effect (Full); every Head, Cape, Drop Trail or Aura change syncs them again. A KillFx plays once on the stage floor under
	Anchor_Dummy (Theme.Fx.Cos.Room) and a WinFx once on the clone with a win dance, when their chip opens with an id and on
	every tap (Replay); once a frame for an id. The clone flexes on the KillFx chip as on KillMessage. Leave clears every preview
	before the clone goes. Previews send nothing; reduced motion skips the dance and the flex, never the effect itself.
	Studio only: _SetBreak(name, on) for a check's control (NoCut, CameraTurns, LapInPlace, KeepStage, WorldLight,
	SparkleAnyRarity: every rarity takes WearSparkle's box, and KeepFx: Leave keeps the previews).
	Everything per frame runs on Heartbeat, never RenderStepped, so the room keeps working while the display sleeps. The one
	RenderStepped connection only counts drawn frames for a try-on's wait (when its copy was first drawn, and the
	MinFrames floors): with the display asleep none are drawn, and a waiting try-on swaps at Load.MaxSeconds.
]]

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local ClassGear = require(Shared:WaitForChild("ClassGear"))
local Config = require(Shared:WaitForChild("Config"))
local NameTag = require(Shared:WaitForChild("NameTag"))
local Theme = require(Shared:WaitForChild("Theme"))
local WardrobeRules = require(Shared:WaitForChild("WardrobeRules"))
local Wear = require(Shared:WaitForChild("Wear"))
local AnimationPlayer = require(script.Parent:WaitForChild("AnimationPlayer"))
local CharacterSkin = require(script.Parent:WaitForChild("CharacterSkin"))
local CosmeticFx = require(script.Parent:WaitForChild("CosmeticFx"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))
local RigPreview = require(script.Parent:WaitForChild("RigPreview"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))

local player = Players.LocalPlayer
local ROOM = Theme.Wardrobe
local ATTR = ROOM.Attributes
local META = Config.Meta
local COS = META.Cosmetics
local LOOK_SLOTS = COS.LookSlots
local DEFAULT_LOOK = META.Character.DefaultLook :: any
local PACK: any = Config.Anim.Voxel
local GLOW: any = if META.Hub.World then META.Hub.World.Glow else nil
local STANCE_ATTRIBUTE = Config.Stance.Attribute
local UNSET = Theme.Kit.ViewportUnsetMax
local ROOT_NAME = "HumanoidRootPart"
local NAME_TAG = ROOM.Tag.Name
local HAT_OFF_CHIPS: { [string]: boolean } = { Hair = true, Eyes = true }
local TWO_PI = 2 * math.pi
local DEG_PER_TURN = 360
local FEEL = ROOM.Feel
local GLIDE_RATE = FEEL.GlideRate
local TURN_EPSILON = FEEL.TurnEpsilon
local SETTLE_SNAP = FEEL.SettleSnap
local LAP_LOOK_AHEAD = FEEL.LapLookAhead
local LOAD = ROOM.WearFeel.Load -- FEEL fix rounds 1-2: a card's try-on waits until its piece can be drawn
-- Fix round 2: a fetch status that means the content is still on its way (asked for, or not yet asked for).
local FETCH_WAITING: { [string]: boolean } = {
	[Enum.AssetFetchStatus.Loading.Name] = true,
	[Enum.AssetFetchStatus.None.Name] = true,
}
local GEAR = META.ClassGear -- nil with Theme.Polish off: no class gear to draw veiled
local GEAR_FOLDER = "Gear" -- in a veiled copy's Folder: the held class look's gear (fix round 2)
-- Revision 2: a texture's phase while its piece waits. Early: asked for while a mesh was still on its way (a
-- download beside the meshes, not yet the renderer's own request); idle: no phase counted yet; loading: a phase the
-- renderer asked for once the meshes were in; firstPhase: that phase finished, so the texture draws, perhaps soft,
-- and sharpens in its later phases after the swap.
local TEX_IDLE = "idle"
local TEX_EARLY = "early"
local TEX_LOADING = "loading"
local TEX_DONE = "firstPhase"
-- Which rule swapped a try-on, for Debug: a texture finished its first phase, none was asked for, the cap, or the
-- piece had settled earlier this visit.
local RULE_FIRST_PHASE = TEX_DONE
local RULE_RESIDENT = "resident"
local RULE_CAP = "cap"
local RULE_CACHED = "cached"
local MS_PER_SECOND = 1000
-- Shared.Wear's Options.Context values: the room's preview, and its "In a match as" look (Slice 10 decision 13).
local WEAR_CONTEXT_ROOM = "Room"
local WEAR_CONTEXT_MATCH = "Match"
-- Slice 11: the room's effect previews (Controllers.CosmeticFx) and the slots whose change re-syncs the clone's.
local FX_ROOM = Theme.Fx.Cos.Room
local FX_PREFIX = Theme.Fx.Cos.Prefix
local FX_PLAY_SLOTS: { [string]: boolean } = { KillFx = true, WinFx = true }
local FX_SYNC_SLOTS: { [string]: boolean } =
	{ Head = true, Cape = true, DropTrail = true, Aura = true }

export type Rect = WardrobeRules.Rect

type Cache = {
	Model: Model,
	Origin: BasePart,
	CloneRest: CFrame, -- Anchor_Clone in Origin's space, raised to the root's centre
	FloorRest: CFrame, -- Origin raised to the root's centre: the lap's height
	DummyAngle: number,
	Turntable: { { Part: BasePart, Rest: CFrame } },
	Ring: { { Part: BasePart, Rest: CFrame } },
	Dummy: Instance,
	BoardGui: Instance?,
	Key: SpotLight?,
	Rim: SpotLight?,
	Candles: { { Light: PointLight, Phase: number } },
	Mannequin: Model,
	MannequinDressed: boolean,
}

type Ease = { From: number, To: number, Start: number, Seconds: number }
-- A try-on's sparkle burst while its instance lives (R2-S10-FEEL): its kind, particle count, colour and box.
type Burst = {
	Inst: Instance,
	Kind: string,
	Count: number,
	Color: string?,
	Box: Vector3?,
	Bounds: Vector3?,
}
-- A card's try-on waiting until its piece can be drawn (FEEL fix rounds 1-2). Warm: the veiled copy's Folder on the
-- stage (the piece, and with a held look its class gear), drawn since the tap; nil when it swaps at once. Ids: the
-- content ids Warm draws with; MeshIds and TexIds the same by kind, read each Heartbeat (revision 2), with TexState
-- each texture's phase. WarmFrame: renderFrames when Warm last changed; DrawnAt: the clock at the first Heartbeat after
-- Warm was next drawn (nil: not yet). MeshBusyAt and MeshBusyFrame: the clock and renderFrames at the last read that
-- found a mesh on its way (nil: none yet); SawWaiting: any read found an id on its way. HeldLook: a class match look
-- asked for while an outfit waits, put on with it at the swap (SetMatchLook); GearFor: the class whose gear Warm holds.
-- Trail (each changed read), LastRead, FetchAtTap and the tap's clock, frames and Unix ms are for Debug.
type Pending = {
	Slot: string,
	Id: string,
	Sparkle: boolean,
	Rarity: string?,
	HeldLook: string?,
	Warm: Folder?,
	GearFor: string?,
	Ids: { string },
	MeshIds: { string },
	TexIds: { string },
	TexState: { [string]: string },
	WarmFrame: number,
	DrawnAt: number?,
	MeshBusyAt: number?,
	MeshBusyFrame: number?,
	SawWaiting: boolean,
	Trail: { { [string]: any } },
	LastRead: string,
	FetchAtTap: { [string]: number },
	TapAt: number,
	TapFrame: number,
	TapRender: number,
	TapUnix: number,
}
-- A veiled copy after its swap (fix round 2): kept Load.SettleSeconds and Load.MinFrames drawn frames more (revision
-- 2), so what it fetched stays in use while the worn piece is first drawn; each changed read of its ids meanwhile goes
-- to the swap's reading (afterSwap).
type Spent = {
	Warm: Folder,
	Ids: { string },
	SwapRender: number,
	SwapAt: number,
	Reading: { [string]: any },
	LastRead: string,
}

type Session = {
	Camera: Camera,
	Saved: {
		CameraType: Enum.CameraType,
		Subject: Instance?,
		Fov: number,
		CFrame: CFrame,
		Focus: CFrame,
	},
	Clone: Model?,
	Root: BasePart?,
	Grade: ColorCorrectionEffect?,
	Connection: RBXScriptConnection?,
	RenderConnection: RBXScriptConnection?,
	FrozenRoot: BasePart?,
	FrozenWasAnchored: boolean,
	Dress: { [string]: string },
	TagSpec: NameTag.Spec,
	Vip: boolean,
	Turn: number,
	TurnGoal: number,
	TurnEase: Ease?,
	TurnWritten: number,
	TickIndex: number,
	TickTimes: { number },
	KeyTurn: number,
	StickTurn: number,
	Chip: string,
	Shot: string,
	Free: Rect?,
	Zoom: number,
	CamFrom: CFrame,
	CamFromFov: number,
	CamTo: CFrame,
	CamToFov: number,
	CamStart: number,
	CamSeconds: number,
	Fits: boolean,
	Lap: boolean,
	LapAngle: number,
	Flex: boolean,
	FlexNext: number,
	IdleNext: number,
	CapeSwing: number,
	LastTurn: number,
	RingStart: number?,
	RingPlays: number,
	Temp: { Instance },
	Bursts: { Burst },
	Pending: { [string]: Pending },
	Spent: { Spent },
	MatchLook: string?,
	CandleNext: number,
	ShotOverride: string?,
}

local WardrobeStage = {}

local cache: Cache? = nil
local session: Session? = nil
local wipeGui: ScreenGui? = nil
local wipeToken = 0
local flexListener: (() -> ())? = nil
local warned: { [string]: boolean } = {}
local breaks: { [string]: boolean } = {}
local SHELL = "Shell" -- world/47's shell folder (walls, floor, ceiling, beams)
local random = Random.new()
-- FEEL fix round 2: the kit pieces (and class gear) whose veiled copy settled this visit: their next try-on swaps at
-- the tap. Cleared on Leave, as nothing in the room keeps them drawn after it. Then the last swap's reading, and the
-- Heartbeat and drawn (RenderStepped) frames counted while the room is open, for the wait and for Debug.
local piecesReady: { [string]: boolean } = {}
local gearReady: { [string]: boolean } = {}
local lastLoad: { [string]: any }? = nil
local frameCount = 0
local renderFrames = 0
-- Slice 11: Enter's dressing syncs the clone's effects once, after its last slot; and the frame and id each preview last
-- played, so a tap's own Apply and its Replay play it once, while another id in that frame (back to mine, then a card)
-- still plays.
local fxSyncHeld = false
local fxPlayedFrame: { [string]: number } = {}
local fxPlayedId: { [string]: string } = {}

local function warnOnce(text: string)
	if not warned[text] then
		warned[text] = true
		warn("[WardrobeStage] " .. text)
	end
end

local function safely(step: () -> ())
	local ok, err = pcall(step)
	if not ok then
		warn("[WardrobeStage] a step failed: " .. tostring(err))
	end
end

local function reduced(): boolean
	return RewardFx.IsReducedMotion()
end

local function eased(row: any, alpha: number): number
	return TweenService:GetValue(math.clamp(alpha, 0, 1), row.Style, row.Direction)
end

local function viewportOf(camera: Camera): Vector2
	local size = camera.ViewportSize
	if size.X <= UNSET or size.Y <= UNSET then
		return ROOM.Camera.NominalViewport
	end
	return size
end

local function partOf(model: Instance, name: string): BasePart?
	local part = model:FindFirstChild(name)
	return if part and part:IsA("BasePart") then part else nil
end

-- ─── Load ──────────────────────────────────────────────────────────────────

local function collectParts(root: Instance?, origin: BasePart): { { Part: BasePart, Rest: CFrame } }
	local list = {}
	if root then
		for _, part in root:GetDescendants() do
			if part:IsA("BasePart") then
				table.insert(list, { Part = part, Rest = origin.CFrame:ToObjectSpace(part.CFrame) })
			end
		end
	end
	return list
end

function WardrobeStage.Load(): boolean
	if cache then
		return true
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local template = if assets then assets:FindFirstChild(ROOM.AssetName) else nil
	if not template or not template:IsA("Model") then
		warnOnce("Assets." .. ROOM.AssetName .. " is missing, the Locker stays as it is")
		return false
	end
	for _, name in ROOM.Required do
		if not template:FindFirstChild(name) then
			warnOnce(
				"Assets."
					.. ROOM.AssetName
					.. "."
					.. name
					.. " is missing, the Locker stays as it is"
			)
			return false
		end
	end
	local model = template:Clone()
	model:PivotTo(CFrame.new(ROOM.StagePosition))
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CastShadow = false
		end
	end
	local origin = partOf(model, "Origin")
	local anchorClone = partOf(model, "Anchor_Clone")
	local anchorDummy = partOf(model, "Anchor_Dummy")
	local mannequin = model:FindFirstChild("Mannequin")
	if
		not origin
		or not anchorClone
		or not anchorDummy
		or not mannequin
		or not mannequin:IsA("Model")
	then
		model:Destroy()
		warnOnce("the stage's anchors are not parts, the Locker stays as it is")
		return false
	end
	local rootY = CharacterRig.RootCenterY()
	local toDummy = origin.CFrame:PointToObjectSpace(anchorDummy.Position)
	local candles = {}
	local props = model:FindFirstChild("Props")
	local glowName = if GLOW then GLOW.Name else nil
	if props and glowName then
		for _, light in props:GetDescendants() do
			if light:IsA("PointLight") and light.Name == glowName then
				table.insert(candles, { Light = light, Phase = random:NextNumber(0, TWO_PI) })
			end
		end
	end
	local lights = model:FindFirstChild("Lights")
	local key = if lights then lights:FindFirstChild(ROOM.Lights.KeyName, true) else nil
	local rim = if lights then lights:FindFirstChild(ROOM.Lights.RimName, true) else nil
	local easel = model:FindFirstChild("Easel")
	local dummy = model:FindFirstChild("Dummy") :: Instance
	local built: Cache = {
		Model = model,
		Origin = origin,
		CloneRest = origin.CFrame:ToObjectSpace(anchorClone.CFrame) * CFrame.new(0, rootY, 0),
		FloorRest = CFrame.new(0, rootY, 0),
		DummyAngle = math.deg(math.atan2(-toDummy.X, -toDummy.Z)),
		Turntable = collectParts(model:FindFirstChild("Turntable"), origin),
		Ring = collectParts(model:FindFirstChild("WearRing"), origin),
		Dummy = dummy,
		BoardGui = if easel then easel:FindFirstChildWhichIsA("SurfaceGui", true) else nil,
		Key = if key and key:IsA("SpotLight") then key else nil,
		Rim = if rim and rim:IsA("SpotLight") then rim else nil,
		Candles = candles,
		Mannequin = mannequin,
		MannequinDressed = false,
	}
	dummy.Parent = nil -- parented only while an Fx chip shows
	cache = built
	return true
end

-- ─── The wipe ──────────────────────────────────────────────────────────────

type Tile = { Label: GuiObject, Delay: number }

local function destroyWipe()
	wipeToken += 1
	if wipeGui then
		wipeGui:Destroy()
		wipeGui = nil
	end
end

local function newWipeGui(): ScreenGui?
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return nil
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = ROOM.Wipe.Name
	gui.DisplayOrder = ROOM.Wipe.DisplayOrder
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	return gui
end

-- A fixed grid of stud tiles that grow on a diagonal stagger, as the chest cutscene's wipe does.
local function buildTiles(gui: ScreenGui): ({ Tile }, number, number)
	local row = ROOM.Wipe
	local camera = workspace.CurrentCamera
	local size = if camera then viewportOf(camera) else ROOM.Camera.NominalViewport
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
	return tiles, row.Overlap / cols, row.Overlap / rows
end

local function drive(token: number, seconds: number, step: (number) -> (), done: () -> ())
	local started = os.clock()
	local connection: RBXScriptConnection? = nil
	connection = RunService.Heartbeat:Connect(function()
		if token ~= wipeToken then
			if connection then
				connection:Disconnect()
			end
			return
		end
		local t = os.clock() - started
		step(math.min(t, seconds))
		if t >= seconds then
			if connection then
				connection:Disconnect()
			end
			done()
		end
	end)
end

local wipeTiles: { Tile } = {}
local wipeCell = Vector2.zero
local wipeFade: Frame? = nil

function WardrobeStage.Cover(onCovered: () -> (), reducedMotion: boolean)
	destroyWipe()
	local gui = newWipeGui()
	local token = wipeToken
	local fired = false
	local function covered()
		if not fired then
			fired = true
			safely(onCovered)
		end
	end
	if not gui then
		covered()
		return
	end
	wipeGui = gui
	local row = ROOM.Wipe
	if reducedMotion then
		local fade = Instance.new("Frame")
		fade.Name = "WipeFade"
		fade.BackgroundColor3 = row.Color
		fade.BorderSizePixel = 0
		fade.BackgroundTransparency = 1
		fade.Size = UDim2.fromScale(1, 1)
		fade.Parent = gui
		wipeFade = fade
		wipeTiles = {}
		gui.Parent = player:FindFirstChildOfClass("PlayerGui")
		drive(token, ROOM.Times.ReducedFade / 2, function(t: number)
			fade.BackgroundTransparency = 1 - t / (ROOM.Times.ReducedFade / 2)
		end, covered)
		return
	end
	wipeFade = nil
	local tiles, cellX, cellY = buildTiles(gui)
	wipeTiles = tiles
	wipeCell = Vector2.new(cellX, cellY)
	gui.Parent = player:FindFirstChildOfClass("PlayerGui")
	drive(token, row.Stagger + row.TileSeconds, function(t: number)
		for _, tile in tiles do
			local shown = math.clamp((t - tile.Delay) / row.TileSeconds, 0, 1)
			tile.Label.Visible = shown > 0
			tile.Label.Size = UDim2.fromScale(cellX * shown, cellY * shown)
		end
	end, covered)
end

function WardrobeStage.Uncover(instant: boolean?)
	local gui = wipeGui
	if not gui then
		return
	end
	if instant then
		destroyWipe()
		return
	end
	wipeToken += 1
	local token = wipeToken
	local row = ROOM.Wipe
	local fade = wipeFade
	local tiles = wipeTiles
	local cell = wipeCell
	local seconds = if fade then ROOM.Times.ReducedFade / 2 else row.Stagger + row.TileSeconds
	drive(token, seconds, function(t: number)
		if fade then
			fade.BackgroundTransparency = t / seconds
			return
		end
		for _, tile in tiles do
			local gone = math.clamp((t - tile.Delay) / row.TileSeconds, 0, 1)
			local shown = 1 - gone
			tile.Label.Visible = shown > 0
			tile.Label.Size = UDim2.fromScale(cell.X * shown, cell.Y * shown)
		end
	end, function()
		if wipeGui == gui then
			gui:Destroy()
			wipeGui = nil
		end
	end)
end

-- ─── The clone ─────────────────────────────────────────────────────────────

local function rowOf(id: string?): any
	return if type(id) == "string" and id ~= "" then COS.Rows[id] else nil
end

local function tagSpecFor(s: Session): NameTag.Spec
	local nameRow = rowOf(s.Dress.NameColor)
	local titleRow = rowOf(s.Dress.Title)
	return {
		Name = s.TagSpec.Name,
		Color = if nameRow and nameRow.Color then nameRow.Color else ROOM.Tag.DefaultColor,
		Title = if titleRow then titleRow.Name else nil,
	}
end

local function buildTag(s: Session, spec: NameTag.Spec, vip: boolean)
	local clone = s.Clone
	local head = if clone then clone:FindFirstChild("Head") else nil
	if head then
		local tag = NameTag.Build(head, spec)
		NameTag.SetVip(tag, vip)
	end
end

local function hatOff(s: Session): boolean
	return HAT_OFF_CHIPS[s.Chip] == true
end

-- Slice 11: the clone's aura, trail stream and item effect, from what it wears now. Under its own safely: it runs
-- inside a try-on's swap (putOn's wearSlot), and an effect must never stop that swap's sparkle and motion.
local function syncFx(s: Session)
	local clone = s.Clone
	if clone and not fxSyncHeld then
		local wearer: Model = clone
		safely(function()
			CosmeticFx.SyncPreview(wearer, s.Dress)
		end)
	end
end

-- Slice 11: the KillFx on the stage floor under the Dummy's anchor, or the WinFx on the clone with its dance. Once a
-- frame for one id: a tap's Apply and its Replay land in the same one. Under its own safely, as syncFx.
local function playFx(s: Session, slot: string)
	local c = cache
	local clone = s.Clone
	local id = s.Dress[slot]
	if not c or not clone or not id or id == "" then
		return
	end
	if fxPlayedFrame[slot] == frameCount and fxPlayedId[slot] == id then
		return
	end
	fxPlayedFrame[slot] = frameCount
	fxPlayedId[slot] = id
	local stageModel: Model = c.Model
	local wearer: Model = clone
	local wearId: string = id
	safely(function()
		if slot == "KillFx" then
			local dummy = partOf(stageModel, FX_ROOM.DummyAnchor)
			local floor = partOf(stageModel, FX_ROOM.Floor)
			if dummy and floor then
				local spot = Vector3.new(dummy.Position.X, floor.Position.Y, dummy.Position.Z)
				CosmeticFx.PlayPreview(slot, wearId, CFrame.new(spot))
			end
		elseif slot == "WinFx" then
			CosmeticFx.PlayPreview(slot, wearId, wearer)
			if PACK and not reduced() then
				AnimationPlayer.Play(wearer, ROOM.Clips.Win)
			end
		end
	end)
end

local function wearSlot(s: Session, slot: string)
	local clone = s.Clone
	if not clone then
		return
	end
	local id = s.Dress[slot]
	if table.find(LOOK_SLOTS, slot) then
		clone:SetAttribute("Look" .. slot, if id and id ~= "" then id else DEFAULT_LOOK[slot])
		CharacterSkin.Apply(clone)
	elseif Wear.WornName(slot) then
		Wear.Remove(clone, slot)
		if id and id ~= "" and not (slot == "Head" and hatOff(s)) then
			-- Under the match look an outfit shows as it would in that class's match (amendment A3).
			Wear.Attach(clone, slot, id, {
				Context = if s.MatchLook then WEAR_CONTEXT_MATCH else WEAR_CONTEXT_ROOM,
				ClassId = s.MatchLook,
			})
		end
		if slot == "Head" then
			CharacterSkin.Apply(clone) -- the hair under a hat
			if s.MatchLook then
				ClassGear.Dress(clone, s.MatchLook) -- a hat skips the gear's head pieces
			end
		elseif slot == "Outfit" and Theme.KitArt.Enabled then
			CharacterSkin.Apply(clone) -- no skin or band under the outfit's thin sides (R2-S10-OUTFITGAP)
		end
	elseif slot == "NameColor" or slot == "Title" then
		buildTag(s, tagSpecFor(s), s.Vip)
	elseif slot == "Frame" then
		local frameRow = rowOf(id)
		WardrobeStage.SetFrame(if frameRow then frameRow.Color else nil)
	elseif slot == "DropTrail" then
		Wear.RemoveTrail(clone)
		if id and id ~= "" then
			Wear.AttachTrail(clone, id)
		end
	elseif FX_PLAY_SLOTS[slot] and s.Chip == slot then
		playFx(s, slot) -- the id is in s.Dress already; off its chip it only waits there
	end
	if FX_SYNC_SLOTS[slot] then
		syncFx(s)
	end
end

local function freezeCharacter(s: Session)
	local character = player.Character
	local root = if character then character:FindFirstChild(ROOT_NAME) else nil
	if root and root:IsA("BasePart") then
		s.FrozenRoot = root
		s.FrozenWasAnchored = root.Anchored
		root.Anchored = true
	end
end

local function thawCharacter(s: Session)
	local root = s.FrozenRoot
	s.FrozenRoot = nil
	local humanoid = if root and root.Parent
		then root.Parent:FindFirstChildOfClass("Humanoid")
		else nil
	-- The server anchors a character when it dies, so a dead one stays as it is.
	if root and humanoid and humanoid.Health > 0 then
		root.Anchored = s.FrozenWasAnchored
	end
end

local function dressMannequin(c: Cache)
	if c.MannequinDressed then
		return
	end
	if Wear.Attach(c.Mannequin, "Cape", META.Wardrobe.MannequinCape) then
		c.MannequinDressed = true
	end
end

local function fillBoard(c: Cache)
	local gui = c.BoardGui
	if not gui then
		return
	end
	local board = META.Wardrobe.Board
	local header = gui:FindFirstChild("Header")
	if header and header:IsA("TextLabel") then
		header.Text = board.Title
	end
	for index = 1, ROOM.Board.Rows do
		local rowFrame = gui:FindFirstChild("Row" .. index)
		local data = board.Rows[index]
		if rowFrame and data then
			local nameLabel = rowFrame:FindFirstChild("Name")
			local valueLabel = rowFrame:FindFirstChild("Value")
			if nameLabel and nameLabel:IsA("TextLabel") then
				nameLabel.Text = if data.Name ~= "" then data.Name else player.DisplayName
				nameLabel.TextSize = ROOM.Board.RowTextSize
			end
			if valueLabel and valueLabel:IsA("TextLabel") then
				valueLabel.Text = tostring(data.Value)
				valueLabel.TextSize = ROOM.Board.RowTextSize
			end
		end
	end
end

local function setLights(c: Cache, on: boolean)
	local lightRows = ROOM.Lights
	if c.Key then
		c.Key.Brightness = lightRows.Key
		c.Key.Enabled = on
	end
	if c.Rim then
		c.Rim.Brightness = lightRows.Rim
		c.Rim.Enabled = on
	end
	for _, candle in c.Candles do
		candle.Light.Brightness = lightRows.Candle
		candle.Light.Range = lightRows.CandleRange
		candle.Light.Enabled = on
	end
end

-- C133 Frames Light's control (Studio, WorldLight): the shell casts shadows as the town's parts do; off otherwise,
-- as Load leaves it. Applied on every Enter, so turning the break off restores the room on the next open.
local function setShellShadows(c: Cache, on: boolean)
	local shell = c.Model:FindFirstChild(SHELL)
	if not shell then
		return
	end
	for _, part in shell:GetDescendants() do
		if part:IsA("BasePart") then
			part.CastShadow = on
		end
	end
end

local function resetStage(c: Cache)
	for _, entry in c.Turntable do
		entry.Part.CFrame = c.Origin.CFrame * entry.Rest
	end
	for _, entry in c.Ring do
		entry.Part.CFrame = c.Origin.CFrame * entry.Rest
		entry.Part.Transparency = 1
	end
	c.Dummy.Parent = nil
	setLights(c, false)
	local stroke = WardrobeStage.YouStroke()
	if stroke then
		stroke.Enabled = false
	end
end

-- ─── Framing ───────────────────────────────────────────────────────────────

local function stagePivot(c: Cache): CFrame
	return c.Origin.CFrame
end

local function lapAngleNow(s: Session): number
	return if s.Lap then s.LapAngle else 0
end

-- The shot's camera for the current chip, free rect and zoom, in stage model space.
local function solve(s: Session, zoom: number?): (CFrame, number, boolean)
	local _, row = WardrobeRules.ShotFor(s.Chip)
	if s.ShotOverride and ROOM.Shots[s.ShotOverride] then
		row = ROOM.Shots[s.ShotOverride]
	end
	local free = s.Free
	if not free then
		local size = viewportOf(s.Camera)
		free = { X = 0, Y = 0, W = size.X, H = size.Y }
	end
	local shot = WardrobeRules.ShotRow(row, free :: Rect)
	local box = WardrobeRules.BoxFor(shot, free :: Rect, 0)
	return WardrobeRules.SolveShot(shot, box, viewportOf(s.Camera), free :: Rect, zoom)
end

local function aimCamera(s: Session, seconds: number)
	local cf, fov, fits = solve(s, s.Zoom)
	s.Fits = fits
	local c = cache :: Cache
	local camera = s.Camera
	local now = os.clock()
	s.CamFrom = stagePivot(c):ToObjectSpace(camera.CFrame)
	s.CamFromFov = camera.FieldOfView
	s.CamTo = cf
	s.CamToFov = fov
	s.CamStart = now
	s.CamSeconds = if reduced() then 0 else seconds
end

local function turnTo(s: Session, deg: number, seconds: number)
	if reduced() or seconds <= 0 then
		s.Turn = deg
		s.TurnGoal = deg
		s.TurnEase = nil
		return
	end
	s.TurnGoal = deg
	s.TurnEase = { From = s.Turn, To = deg, Start = os.clock(), Seconds = seconds }
end

local function shotTurn(c: Cache, row: any): number
	if row.FaceAnchor then
		return c.DummyAngle
	end
	return row.Turn or ROOM.Turn.Front
end

-- ─── A card's try-on, once it can be drawn (FEEL fix rounds 1-2) ──────────

-- The content ids a script can read on a piece or its veiled copy: each MeshPart's mesh and texture, decals and
-- special meshes. Only the tapped piece's (and its held look's gear), so a try-on never fetches a whole chip (the
-- room's texture cap).
local function contentIds(template: Instance): { string }
	local ids: { string } = {}
	local function add(id: string)
		if id ~= "" and not table.find(ids, id) then
			table.insert(ids, id)
		end
	end
	for _, inst in template:GetDescendants() do
		if inst:IsA("MeshPart") then
			add(inst.MeshId)
			add(inst.TextureID)
		elseif inst:IsA("Decal") then
			add(inst.Texture)
		elseif inst:IsA("SpecialMesh") then
			add(inst.MeshId)
			add(inst.TextureId)
		end
	end
	return ids
end

-- Revision 2: the same ids by kind, since the swap rule reads a mesh and a texture differently.
local function contentKinds(root: Instance): ({ string }, { string })
	local meshes: { string } = {}
	local textures: { string } = {}
	local function add(list: { string }, id: string)
		if id ~= "" and not table.find(list, id) then
			table.insert(list, id)
		end
	end
	for _, inst in root:GetDescendants() do
		if inst:IsA("MeshPart") then
			add(meshes, inst.MeshId)
			add(textures, inst.TextureID)
		elseif inst:IsA("Decal") then
			add(textures, inst.Texture)
		elseif inst:IsA("SpecialMesh") then
			add(meshes, inst.MeshId)
			add(textures, inst.TextureId)
		end
	end
	return meshes, textures
end

-- Each texture id idle: no phase counted yet.
local function idleStates(ids: { string }): { [string]: string }
	local states: { [string]: string } = {}
	for _, id in ids do
		states[id] = TEX_IDLE
	end
	return states
end

-- One id's ContentProvider fetch status now, by name ("Error" when the read fails).
local function statusOf(id: string): string
	local ok, name = pcall(function(): string
		return ContentProvider:GetAssetFetchStatus(id).Name
	end)
	return if ok then name else "Error"
end

-- Each id's ContentProvider fetch status now, counted by status name.
local function fetchCounts(ids: { string }): { [string]: number }
	local counts: { [string]: number } = {}
	for _, id in ids do
		local key = statusOf(id)
		counts[key] = (counts[key] or 0) + 1
	end
	return counts
end

-- A read as one comparable line ("Loading7 Success1"), for the wait's trail.
local function readText(counts: { [string]: number }): string
	local parts: { string } = {}
	for name, n in counts do
		table.insert(parts, name .. n)
	end
	table.sort(parts)
	return table.concat(parts, " ")
end

-- True while some id is still on its way: Loading, or None (not yet asked for).
local function waitingIn(counts: { [string]: number }): boolean
	for name in counts do
		if FETCH_WAITING[name] then
			return true
		end
	end
	return false
end

local function nowUnix(): number
	return DateTime.now().UnixTimestampMillis
end

-- Fix round 2 (R2-FEEL-SWAP): a copy the renderer draws but the player does not see. Every visible part takes
-- Load.VeilTransparency (under 1, so it is still drawn; a part already invisible stays so), and a decal no less; it is
-- anchored, and touches, collides with and shadows nothing. It is never jointed to the clone, so no rig, animation or
-- probe takes it for a worn piece.
local function veil(root: Instance)
	for _, inst in root:GetDescendants() do
		if inst:IsA("BasePart") then
			inst.Anchored = true
			inst.CanCollide = false
			inst.CanQuery = false
			inst.CanTouch = false
			inst.CastShadow = false
			inst.Transparency = if inst.Transparency >= 1
				then 1
				else math.max(inst.Transparency, LOAD.VeilTransparency)
		elseif inst:IsA("Decal") then
			inst.Transparency = math.max(inst.Transparency, LOAD.VeilTransparency)
		end
	end
end

-- The tapped piece's veiled copy, in a Folder (Load.WarmName) on the stage: its Handle on the clone's Head (a hat) or
-- Torso (a cape, an outfit), so it is drawn at the size and distance the worn piece will be, with the same mesh detail
-- and texture. Veiled, it needs no exact seat.
local function warmPiece(c: Cache, clone: Model, slot: string, template: Model): Folder
	local folder = Instance.new("Folder")
	folder.Name = LOAD.WarmName
	local copy = template:Clone()
	veil(copy)
	local anchor = partOf(clone, if slot == "Head" then "Head" else "Torso")
	local handle = copy.PrimaryPart
	if anchor and handle then
		copy:PivotTo(anchor.CFrame * handle.CFrame:ToObjectSpace(copy:GetPivot()))
	end
	copy.Parent = folder
	folder.Parent = c.Model
	return folder
end

-- An outfit swaps with its held class look's gear, so that gear is drawn veiled in the same Folder: each piece of
-- ClassGear.Pieces on its rig part at its row's offset (ClassGear's seat, from Assets.<ClassGear.AssetsFolder>.<class>).
-- A later look replaces it, and the wait's drawn frames count again from here.
local function warmGear(pending: Pending, clone: Model, classId: string)
	local warm = pending.Warm
	local gear = GEAR
	if not warm or not gear or pending.GearFor == classId then
		return
	end
	local old = warm:FindFirstChild(GEAR_FOLDER)
	if old then
		old:Destroy()
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local kit = if assets then assets:FindFirstChild(gear.AssetsFolder) else nil
	local templates = if kit then kit:FindFirstChild(classId) else nil
	local folder = Instance.new("Folder")
	folder.Name = GEAR_FOLDER
	for _, row in ClassGear.Pieces(classId) do
		local source = if templates then templates:FindFirstChild(row.Key) else nil
		local partName = gear.Slots[row.Slot]
		local part = if partName then partOf(clone, partName) else nil
		if source and source:IsA("BasePart") and part then
			local piece = source:Clone()
			piece.CFrame = part.CFrame * CFrame.new(row.Offset) * source.PivotOffset:Inverse()
			piece.Parent = folder
		end
	end
	veil(folder)
	folder.Parent = warm
	pending.GearFor = classId
	pending.Ids = contentIds(warm)
	pending.MeshIds, pending.TexIds = contentKinds(warm)
	-- Review fix2-r2 #2: only the Folder's textures now, each keeping its phase, so a replaced look's gear leaves no
	-- entry in Debug's textures, phases or rule.
	local states: { [string]: string } = {}
	for _, id in pending.TexIds do
		states[id] = pending.TexState[id] or TEX_IDLE
	end
	pending.TexState = states
	pending.WarmFrame = renderFrames
	pending.DrawnAt = nil -- the floor counts again from the gear's first drawn frame
end

-- A dropped try-on takes its veiled copy with it.
local function dropWarm(pending: Pending?)
	local warm = if pending then pending.Warm else nil
	if pending and warm then
		pending.Warm = nil
		warm:Destroy()
	end
end

-- The match look on the clone: the class's gear (or none), and the outfit worn again under it. An outfit of another
-- class does not show under a class look (Wear.OutfitShows).
local function applyMatchLook(s: Session, clone: Model, classId: string?)
	s.MatchLook = classId
	if classId then
		ClassGear.Dress(clone, classId)
	else
		ClassGear.Clear(clone)
	end
	wearSlot(s, "Outfit") -- the outfit follows the look: shown in the room, in a match only per Wear.OutfitShows
end

-- The swap: the piece at rest (an outfit with the class look held for it), then its sparkle (whose box is the piece
-- at rest; none while the Hair or Eyes chip has the hat off), then its motion, all before the frame renders, so the
-- motion's first pose is the first thing drawn of it (review #1, R10).
local function putOn(s: Session, pending: Pending)
	local slot = pending.Slot
	s.Dress[slot] = pending.Id
	local clone = s.Clone
	local look = pending.HeldLook
	if look and clone and slot == "Outfit" then
		applyMatchLook(s, clone, look)
	else
		wearSlot(s, slot)
	end
	if pending.Sparkle and not (slot == "Head" and hatOff(s)) then
		WardrobeStage.Sparkle(slot, pending.Rarity)
	end
	WardrobeStage.TryOn(slot)
end

-- Debug's reading of a swap (fix rounds 1-2). rule (revision 2): firstPhase (a texture finished its first phase),
-- resident (none was asked for), cap, or cached. drawnFrames and drawnMs: drawn with the veiled copy (since its gear,
-- when an outfit's look added it) before the swap; sawWaiting: a read found an id on its way, so the renderer asked
-- for more than the join's preload had; textures: each texture's phase at the swap; meshIds: for stepSpent; trail:
-- each changed read while it waited (ms and drawn frames since the tap, meshes, textures, phases); afterSwap: the
-- changed reads after the swap while the copy stays (stepSpent).
local function loadReading(
	pending: Pending,
	cached: boolean,
	timedOut: boolean,
	waited: number,
	atSwap: { [string]: number }
): { [string]: any }
	local phased = false
	for _, state in pending.TexState do
		phased = phased or state == TEX_DONE
	end
	local drawnAt = pending.DrawnAt
	return {
		slot = pending.Slot,
		id = pending.Id,
		rule = if cached
			then RULE_CACHED
			elseif timedOut then RULE_CAP
			elseif phased then RULE_FIRST_PHASE
			else RULE_RESIDENT,
		cached = cached,
		waited = waited,
		timedOut = timedOut,
		drawnFrames = renderFrames - pending.WarmFrame,
		drawnMs = if drawnAt then math.round((os.clock() - drawnAt) * MS_PER_SECOND) else nil,
		sawWaiting = pending.SawWaiting,
		gear = pending.GearFor,
		textures = table.clone(pending.TexState),
		meshIds = pending.MeshIds,
		trail = pending.Trail,
		fetchAtTap = table.clone(pending.FetchAtTap),
		fetchAtSwap = atSwap,
		afterSwap = {},
		tapFrame = pending.TapFrame,
		swapFrame = frameCount,
		tapRender = pending.TapRender,
		swapRender = renderFrames,
		tapUnix = pending.TapUnix,
		swapUnix = nowUnix(),
	}
end

-- One texture's phase after a read (revision 2): a request while a mesh is on its way is a download (early), and
-- the phase that counts is one the renderer asks for once the meshes are in; firstPhase stays, whatever comes next.
local function nextPhase(state: string, waiting: boolean, meshWaiting: boolean): string
	if waiting then
		if state == TEX_IDLE then
			return if meshWaiting then TEX_EARLY else TEX_LOADING
		end
		return state
	elseif state == TEX_EARLY then
		return TEX_IDLE -- the download is in: the renderer's own phase may still come
	elseif state == TEX_LOADING then
		return TEX_DONE
	end
	return state
end

-- Each Heartbeat while the room is open (revision 2, Aiden's "quick, then sharpens"): a waiting try-on swaps once its
-- veiled copy can be drawn whole, which is when all of these hold:
-- * the copy has been drawn, LOAD.MinSeconds and LOAD.MinFrames drawn frames ago or more (in the veil check the
--   renderer's request showed by drawn frame 5, 119 ms);
-- * every mesh reads done (Success, or failed for good), with LOAD.SettleSeconds and LOAD.MinFrames drawn frames since
--   the last read that found one on its way (a texture was asked for up to 93 ms after its meshes);
-- * every texture has finished one phase asked for once the meshes were in (firstPhase: it draws, perhaps soft, and
--   sharpens in its later phases after the swap), or is idle and done now (resident: never asked for).
-- Or once LOAD.MaxSeconds have passed since the tap (cap). With the display asleep no frame is drawn, so only the cap.
-- A settled piece (and its gear) swaps at the tap for the rest of the visit. Its copy stays a little longer (stepSpent).
local function stepPending(s: Session, now: number)
	for slot, pending in s.Pending do
		if not pending.DrawnAt and renderFrames > pending.WarmFrame then
			pending.DrawnAt = now
		end
		local meshCounts = fetchCounts(pending.MeshIds)
		local meshWaiting = waitingIn(meshCounts)
		if meshWaiting then
			pending.MeshBusyAt = now
			pending.MeshBusyFrame = renderFrames
			pending.SawWaiting = true
		end
		local texReady = true
		local texCounts: { [string]: number } = {}
		for _, id in pending.TexIds do
			local status = statusOf(id)
			texCounts[status] = (texCounts[status] or 0) + 1
			local waitingNow = FETCH_WAITING[status] == true
			local was = pending.TexState[id] or TEX_IDLE
			local state = nextPhase(was, waitingNow, meshWaiting)
			pending.TexState[id] = state
			pending.SawWaiting = pending.SawWaiting or waitingNow
			if was == TEX_EARLY then
				-- Review fix2-r2 #1: a texture fetched beside the meshes counts as one of their downloads, so the
				-- meshes' settle runs again from the read that finds it in: the renderer's own phase follows it as it
				-- follows the meshes, however long after them it ends.
				pending.MeshBusyAt = now
				pending.MeshBusyFrame = renderFrames
			end
			texReady = texReady and (state == TEX_DONE or (state == TEX_IDLE and not waitingNow))
		end
		local counts = fetchCounts(pending.Ids)
		local read = readText(counts)
		local phases: { [string]: number } = {}
		for _, state in pending.TexState do
			phases[state] = (phases[state] or 0) + 1
		end
		local meshRead, texRead, phaseRead =
			readText(meshCounts), readText(texCounts), readText(phases)
		local line = meshRead .. " | " .. texRead .. " | " .. phaseRead
		if line ~= pending.LastRead then
			pending.LastRead = line
			table.insert(pending.Trail, {
				ms = math.round((now - pending.TapAt) * MS_PER_SECOND),
				frame = renderFrames - pending.TapRender,
				meshes = meshRead,
				textures = texRead,
				phases = phaseRead,
			})
		end
		local drawnAt = pending.DrawnAt
		local floorPassed = drawnAt ~= nil
			and now - drawnAt >= LOAD.MinSeconds
			and renderFrames - pending.WarmFrame >= LOAD.MinFrames
		local busyAt, busyFrame = pending.MeshBusyAt, pending.MeshBusyFrame
		local meshesIn = not meshWaiting
			and (
				busyAt == nil
				or busyFrame == nil
				or (
					now - busyAt >= LOAD.SettleSeconds
					and renderFrames - busyFrame >= LOAD.MinFrames
				)
			)
		local ready = floorPassed and meshesIn and texReady
		local timedOut = not ready and now - pending.TapAt >= LOAD.MaxSeconds
		if ready or timedOut then
			s.Pending[slot] = nil
			local reading = loadReading(pending, false, timedOut, now - pending.TapAt, counts)
			lastLoad = reading
			-- The copy goes to stepSpent before the swap, so a swap that fails still leaves it where stepSpent or Leave
			-- destroys it (review fix2 #1).
			local warm = pending.Warm
			if warm then
				table.insert(s.Spent, {
					Warm = warm,
					Ids = pending.Ids,
					SwapRender = renderFrames,
					SwapAt = now,
					Reading = reading,
					LastRead = read,
				})
			end
			if ready then
				piecesReady[pending.Id] = true
				local gearFor = pending.GearFor
				if gearFor then
					gearReady[gearFor] = true
				end
			end
			putOn(s, pending)
		end
	end
end

-- After its swap a veiled copy stays LOAD.SettleSeconds and LOAD.MinFrames drawn frames (LOAD.MaxSeconds when none
-- are drawn), and each changed read of its ids goes to the swap's reading, with whether a mesh was on its way again:
-- a texture's later phase there is the sharpening Aiden chose (revision 2), and a mesh is not expected.
local function stepSpent(s: Session, now: number)
	for index = #s.Spent, 1, -1 do
		local spent = s.Spent[index]
		local read = readText(fetchCounts(spent.Ids))
		if read ~= spent.LastRead then
			spent.LastRead = read
			local meshIds = spent.Reading.meshIds
			table.insert(spent.Reading.afterSwap, {
				ms = math.round((now - spent.SwapAt) * MS_PER_SECOND),
				frame = renderFrames - spent.SwapRender,
				read = read,
				meshWaiting = type(meshIds) == "table" and waitingIn(fetchCounts(meshIds)),
			})
		end
		local settled = now - spent.SwapAt >= LOAD.SettleSeconds
			and renderFrames - spent.SwapRender >= LOAD.MinFrames
		if settled or now - spent.SwapAt >= LOAD.MaxSeconds then
			spent.Warm:Destroy()
			table.remove(s.Spent, index)
		end
	end
end

-- ─── Per frame ─────────────────────────────────────────────────────────────

local function stepTurn(s: Session, dt: number, now: number)
	local turnRows = ROOM.Turn
	local input = s.KeyTurn * turnRows.KeyDegreesPerSecond
		+ s.StickTurn * turnRows.StickDegreesPerSecond
	if input ~= 0 then
		s.TurnEase = nil
		s.TurnGoal += input * dt
		s.Turn = s.TurnGoal
	end
	local ease = s.TurnEase
	if ease then
		local alpha = if ease.Seconds > 0 then (now - ease.Start) / ease.Seconds else 1
		s.Turn = ease.From + (ease.To - ease.From) * eased(Theme.Motion.EaseCam, alpha)
		if alpha >= 1 then
			s.TurnEase = nil
			s.Turn = ease.To
		end
	elseif input == 0 then
		local glide = 1 - math.exp(-GLIDE_RATE * dt / turnRows.GlideSeconds)
		s.Turn += (s.TurnGoal - s.Turn) * glide
		if math.abs(s.TurnGoal - s.Turn) < SETTLE_SNAP then
			s.Turn = s.TurnGoal
		end
	end
	local tick = math.floor(s.Turn / turnRows.TickDegrees)
	if tick ~= s.TickIndex then
		s.TickIndex = tick
		local times = s.TickTimes
		local last = times[#times]
		if not last or now - last >= 1 / turnRows.TicksPerSecondMax then
			table.insert(times, now)
			-- Debug reads the busiest second; two seconds of ticks are all it needs.
			if #times > 2 * turnRows.TicksPerSecondMax then
				table.remove(times, 1)
			end
			for _, key in ROOM.Sounds.Tick do
				Sfx.Play(key)
			end
		end
	end
end

local function placeTurn(s: Session, c: Cache)
	local spin = CFrame.Angles(0, math.rad(s.Turn), 0)
	local origin = c.Origin.CFrame
	for _, entry in c.Turntable do
		entry.Part.CFrame = origin * spin * entry.Rest
	end
	local root = s.Root
	if root and not s.Lap then
		root.CFrame = origin * spin * c.CloneRest
	end
	if math.abs(s.Turn - s.TurnWritten) >= TURN_EPSILON then
		s.TurnWritten = s.Turn
		c.Model:SetAttribute(ATTR.Turn, math.floor(s.Turn * 10 + 0.5) / 10)
	end
end

local function stepLap(s: Session, c: Cache, dt: number)
	local root = s.Root
	local clone = s.Clone
	if not root or not clone then
		return
	end
	if not s.Lap then
		if clone:GetAttribute(ROOM.Rig.SpeedAttribute) ~= nil then
			clone:SetAttribute(ROOM.Rig.SpeedAttribute, nil)
		end
		return
	end
	local lap = ROOM.Lap
	clone:SetAttribute(ROOM.Rig.SpeedAttribute, lap.Speed)
	if breaks.LapInPlace then
		return -- a check's control: he jogs on the spot, so no trail draws
	end
	s.LapAngle = (s.LapAngle + lap.Speed / lap.Radius * dt) % TWO_PI
	local here = WardrobeRules.LapPoint(s.LapAngle)
	local ahead = WardrobeRules.LapPoint(s.LapAngle + LAP_LOOK_AHEAD)
	local origin = c.Origin.CFrame * c.FloorRest
	local at = origin * CFrame.new(here)
	root.CFrame = CFrame.lookAt(at.Position, (origin * CFrame.new(ahead)).Position)
end

local function stepCamera(s: Session, c: Cache, now: number)
	local camera = s.Camera
	if not breaks.NoCut and camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable -- anything else that resets it must not win
	end
	if breaks.NoCut then
		return
	end
	local alpha = if s.CamSeconds > 0 then (now - s.CamStart) / s.CamSeconds else 1
	local a = eased(Theme.Motion.EaseCam, alpha)
	local toCf, toFov = s.CamTo, s.CamToFov
	local free = s.Free
	if s.Lap and free and free.Detail and not reduced() then
		local _, row = WardrobeRules.ShotFor(s.Chip)
		if row.Detail == "Follow" then
			-- The ease runs toward the moving follow camera (CamFrom is what was on screen), so nothing doubles or snaps.
			toCf, toFov = WardrobeRules.FollowCamera(
				s.CamTo,
				s.CamToFov,
				s.LapAngle,
				viewportOf(camera),
				free
			)
		end
	end
	local cf = s.CamFrom:Lerp(toCf, a)
	local fov = s.CamFromFov + (toFov - s.CamFromFov) * a
	local pivot = stagePivot(c)
	camera.CFrame = pivot * cf
	camera.FieldOfView = fov
	if free then
		local _, shotRow = WardrobeRules.ShotFor(s.Chip)
		local shot = WardrobeRules.ShotRow(shotRow, free)
		camera.Focus = pivot * CFrame.new(WardrobeRules.BoxFor(shot, free, lapAngleNow(s)).Center)
	end
end

local function stepCape(s: Session, dt: number, now: number)
	local clone = s.Clone
	if not clone then
		return
	end
	local cape = ROOM.Cape
	local rate = if dt > 0 then (s.Turn - s.LastTurn) / dt else 0
	s.LastTurn = s.Turn
	local goal = math.clamp(math.abs(rate) * cape.SwingPerDegreePerSecond, 0, cape.SwingMax)
	local settle = 1 - math.exp(-GLIDE_RATE * dt / cape.SettleSeconds)
	s.CapeSwing += (goal - s.CapeSwing) * settle
	local sway = if reduced()
		then 0
		else cape.SwayDegrees * math.sin(TWO_PI * now / cape.SwaySeconds)
	clone:SetAttribute(ROOM.Rig.CapeAttribute, sway + s.CapeSwing)
end

local function stepClips(s: Session, now: number)
	local clone = s.Clone
	if not clone then
		return
	end
	local clips = ROOM.Clips
	if s.Flex and now >= s.FlexNext then
		s.FlexNext = now + clips.FlexEverySeconds
		AnimationPlayer.Play(clone, clips.Flex)
		local listener = flexListener
		if listener then
			safely(listener)
		end
		return
	end
	if s.Lap or s.Flex or not PACK or not PACK.Idles or RewardFx.IsLowEnd() or reduced() then
		return
	end
	if now >= s.IdleNext then
		s.IdleNext = now + random:NextNumber(PACK.IdleAfterMin, PACK.IdleAfterMax)
		AnimationPlayer.Play(clone, PACK.Idles[random:NextInteger(1, #PACK.Idles)])
	end
end

local function stepRing(s: Session, c: Cache, now: number)
	local started = s.RingStart
	if not started then
		return
	end
	local ring = ROOM.Ring
	local alpha = (now - started) / ring.Seconds
	local origin = c.Origin.CFrame
	if alpha >= 1 then
		s.RingStart = nil
		for _, entry in c.Ring do
			entry.Part.CFrame = origin * entry.Rest
			entry.Part.Transparency = 1
		end
		return
	end
	local rise = if reduced() then 0 else ring.Rise * math.sin(math.pi * alpha)
	for _, entry in c.Ring do
		entry.Part.CFrame = origin * CFrame.new(0, rise, 0) * entry.Rest
		entry.Part.Transparency = 0
	end
end

local function stepCandles(s: Session, c: Cache, now: number)
	if not GLOW or now < s.CandleNext or RewardFx.IsLowEnd() then
		return
	end
	local wobble = GLOW.Wobble
	s.CandleNext = now + wobble.StepSeconds
	for _, candle in c.Candles do
		local wave = 0
		for _, row in wobble.Waves do
			wave += row.Weight * math.sin(TWO_PI * row.Hz * now + candle.Phase)
		end
		candle.Light.Brightness = ROOM.Lights.Candle * (1 + wobble.Share * wave)
	end
end

local function step(dt: number)
	local s = session
	local c = cache
	if not s or not c then
		return
	end
	local ok, err = pcall(function()
		local now = os.clock()
		frameCount += 1
		stepPending(s, now)
		stepSpent(s, now)
		stepTurn(s, dt, now)
		stepLap(s, c, dt)
		placeTurn(s, c)
		stepCamera(s, c, now)
		stepCape(s, dt, now)
		stepClips(s, now)
		stepRing(s, c, now)
		stepCandles(s, c, now)
	end)
	if not ok then
		warnOnce("a frame failed: " .. tostring(err))
	end
end

-- Fix round 2: drawn frames, counted only while the room is open (a try-on's wait: its first drawn frame and floors).
local function countRender()
	renderFrames += 1
end

-- ─── Enter and Leave ───────────────────────────────────────────────────────

function WardrobeStage.Enter(
	camera: Camera,
	dress: { [string]: string },
	tag: NameTag.Spec,
	vip: boolean
): boolean
	if session then
		WardrobeStage.Leave()
	end
	if not WardrobeStage.Load() then
		return false
	end
	local c = cache :: Cache
	local clone = RigPreview.CloneForStage()
	if not clone then
		warnOnce("no character to copy, the Locker stays as it is")
		return false
	end
	CosmeticFx.Strip(clone) -- the town's effects came with the copy (CloneForStage keeps particles)
	local s: Session = {
		Camera = camera,
		Saved = {
			CameraType = camera.CameraType,
			Subject = camera.CameraSubject,
			Fov = camera.FieldOfView,
			CFrame = camera.CFrame,
			Focus = camera.Focus,
		},
		Clone = clone,
		Root = nil,
		Grade = nil,
		Connection = nil,
		RenderConnection = nil,
		FrozenRoot = nil,
		FrozenWasAnchored = false,
		Dress = table.clone(dress),
		TagSpec = tag,
		Vip = vip,
		Turn = ROOM.Turn.Front,
		TurnGoal = ROOM.Turn.Front,
		TurnEase = nil,
		TurnWritten = math.huge,
		TickIndex = 0,
		TickTimes = {},
		KeyTurn = 0,
		StickTurn = 0,
		Chip = META.Wardrobe.DefaultChip,
		Shot = (WardrobeRules.ShotFor(META.Wardrobe.DefaultChip)),
		Free = nil,
		Zoom = 1,
		CamFrom = CFrame.identity,
		CamFromFov = camera.FieldOfView,
		CamTo = CFrame.identity,
		CamToFov = camera.FieldOfView,
		CamStart = 0,
		CamSeconds = 0,
		Fits = false,
		Lap = false,
		LapAngle = 0,
		Flex = false,
		FlexNext = 0,
		IdleNext = os.clock() + (if PACK then PACK.IdleAfterMin else 0),
		CapeSwing = 0,
		LastTurn = ROOM.Turn.Front,
		RingStart = nil,
		RingPlays = 0,
		Temp = {},
		Bursts = {},
		Pending = {},
		Spent = {},
		MatchLook = nil,
		CandleNext = 0,
		ShotOverride = nil,
	}
	session = s
	local ok, err = pcall(function()
		if not breaks.NoCut then
			camera.CameraType = Enum.CameraType.Scriptable
		end
		resetStage(c)
		setShellShadows(c, breaks.WorldLight == true)
		c.Model.Parent = camera
		local grade = Instance.new("ColorCorrectionEffect")
		grade.Name = ROOM.Grade.Name
		grade.Brightness = ROOM.Grade.Brightness
		grade.Contrast = ROOM.Grade.Contrast
		grade.Saturation = ROOM.Grade.Saturation
		grade.TintColor = ROOM.Grade.TintColor
		grade.Parent = camera
		s.Grade = grade
		freezeCharacter(s)
		for _, slot in { "Head", "Cape", "Outfit" } do
			Wear.Remove(clone, slot)
		end
		Wear.RemoveTrail(clone)
		local head = clone:FindFirstChild("Head")
		local oldTag = if head then head:FindFirstChild(NAME_TAG) else nil
		if oldTag then
			oldTag:Destroy()
		end
		ClassGear.Clear(clone)
		clone:SetAttribute(STANCE_ATTRIBUTE, nil)
		clone.Name = ROOM.CloneName
		clone:PivotTo(c.Origin.CFrame * c.CloneRest)
		clone.Parent = c.Model
		AnimationPlayer.AttachPreview(clone)
		clone:SetAttribute("AnimIdle", nil) -- the clone walks the lap and plays idle variety, not one held idle
		local root = clone:FindFirstChild(ROOT_NAME)
		s.Root = if root and root:IsA("BasePart") then root else nil
		fxSyncHeld = true
		for slot in s.Dress do
			wearSlot(s, slot)
		end
		fxSyncHeld = false
		syncFx(s)
		buildTag(s, tagSpecFor(s), vip)
		dressMannequin(c)
		fillBoard(c)
		setLights(c, true)
		c.Model:SetAttribute(ATTR.Turn, s.Turn)
		s.Connection = RunService.Heartbeat:Connect(step)
		s.RenderConnection = RunService.RenderStepped:Connect(countRender)
	end)
	if not ok then
		fxSyncHeld = false
		warn("[WardrobeStage] Enter failed: " .. tostring(err))
		WardrobeStage.Leave()
		return false
	end
	return true
end

function WardrobeStage.Leave()
	local s = session
	if not s then
		return
	end
	session = nil
	local c = cache
	-- A try-on still waiting never lands, and every veiled copy goes with the visit, as does what it knew was drawn.
	safely(function()
		for _, pending in s.Pending do
			dropWarm(pending)
		end
		for _, spent in s.Spent do
			spent.Warm:Destroy()
		end
		-- And any copy a failed step left on the cached stage: none outlives the visit (review fix2 #1).
		local model = if c then c.Model else nil
		for _, child in if model then model:GetChildren() else {} do
			if child.Name == LOAD.WarmName and child:IsA("Folder") then
				child:Destroy()
			end
		end
	end)
	table.clear(s.Pending)
	table.clear(s.Spent)
	table.clear(piecesReady)
	table.clear(gearReady)
	safely(function()
		if s.Connection then
			s.Connection:Disconnect()
		end
		if s.RenderConnection then
			s.RenderConnection:Disconnect()
		end
	end)
	safely(function()
		local camera = s.Camera
		local saved = s.Saved
		camera.CameraType = saved.CameraType
		camera.FieldOfView = saved.Fov
		camera.CFrame = saved.CFrame
		camera.Focus = saved.Focus
		-- A match or a respawn can swap the character while the camera is away.
		local character = player.Character
		local subject = saved.Subject
		local stillHere = subject
			and subject:IsDescendantOf(workspace)
			and (not subject:IsA("Humanoid") or subject.Parent == character)
		camera.CameraSubject = if stillHere
			then subject
			else character and character:FindFirstChildOfClass("Humanoid")
	end)
	safely(function()
		thawCharacter(s)
	end)
	safely(function()
		table.clear(fxPlayedFrame)
		table.clear(fxPlayedId)
		if not breaks.KeepFx then
			CosmeticFx.ClearPreview()
		end
	end)
	safely(function()
		if s.Clone then
			s.Clone:Destroy()
			s.Clone = nil
		end
		for _, inst in s.Temp do
			inst:Destroy()
		end
		table.clear(s.Temp)
	end)
	safely(function()
		if s.Grade then
			s.Grade:Destroy()
		end
	end)
	safely(function()
		if c then
			resetStage(c)
			c.Model:SetAttribute(ATTR.Shot, nil)
			c.Model:SetAttribute(ATTR.Chip, nil)
			c.Model:SetAttribute(ATTR.Turn, nil)
			c.Model:SetAttribute(ATTR.TryOns, nil)
			if not breaks.KeepStage then
				c.Model.Parent = nil
			end
		end
	end)
end

-- A check's control left the stage under the camera: take it down now.
local function dropKeptStage()
	local c = cache
	if c and not session then
		c.Model.Parent = nil
	end
end

-- ─── Slots, shots and turning ──────────────────────────────────────────────

-- R2-S10-FEEL: the worn piece in slot plays its try-on motion on the clone. None under reduced motion, for an empty
-- slot, or for an outfit under the match look (the class gear sits over it, decision 11). True when one started.
function WardrobeStage.TryOn(slot: string): boolean
	local s = session
	local clone = if s then s.Clone else nil
	local id = if s then s.Dress[slot] else nil
	if not s or not clone or not id or id == "" then
		return false
	end
	if reduced() or (slot == "Outfit" and s.MatchLook ~= nil) then
		return false
	end
	return AnimationPlayer.TryOn(clone, slot)
end

function WardrobeStage.Apply(slot: string, id: string?, motion: boolean?)
	local s = session
	if not s then
		return
	end
	-- A direct change of the slot drops a card's try-on still waiting for it, with its veiled copy; a class look held
	-- for that outfit goes on now, as it would have at the swap.
	local dropped = s.Pending[slot]
	s.Pending[slot] = nil
	dropWarm(dropped)
	s.Dress[slot] = if id then id else ""
	local look = if dropped then dropped.HeldLook else nil
	local clone = s.Clone
	if look and clone and slot == "Outfit" then
		applyMatchLook(s, clone, look)
	else
		wearSlot(s, slot)
	end
	if motion == true then
		WardrobeStage.TryOn(slot)
	end
end

-- FEEL fix rounds 1-2 (F3 #1, R2-FEEL-SWAP): a card's try-on. The old piece stays until the new one can be drawn:
-- from the tap its veiled copy is drawn in place (warmPiece), and stepPending swaps once that copy can be drawn whole
-- (revision 2: meshes in, each texture's first phase done), never later than WearFeel.Load.MaxSeconds after the tap;
-- then the swap, its sparkle and its motion start in one frame. A piece that settled this visit (an outfit tried
-- under a class look: with that class's gear too), or a slot with no kit
-- template, swaps at once. The last tap wins: this call, or an Apply on the slot, drops any earlier wait for it and its
-- copy. A second tap on the piece already waiting keeps that wait, so it swaps once.
function WardrobeStage.TryOnPiece(slot: string, id: string, sparkle: boolean, rarity: string?)
	local s = session
	local c = cache
	if not s or not c then
		return
	end
	local waiting = s.Pending[slot]
	if waiting and waiting.Id == id then
		return
	end
	s.Pending[slot] = nil
	dropWarm(waiting)
	local template = if Wear.WornName(slot) then Wear.Template(id) else nil
	local ids = if template then contentIds(template) else {}
	local meshIds: { string }, texIds: { string } = {}, {}
	if template then
		meshIds, texIds = contentKinds(template) -- the veiled copy is the template's clone: the same ids
	end
	local heldLook = if waiting then waiting.HeldLook else nil -- a superseded outfit's held look carries over
	local pending: Pending = {
		Slot = slot,
		Id = id,
		Sparkle = sparkle,
		Rarity = rarity,
		HeldLook = heldLook,
		Warm = nil,
		GearFor = nil,
		Ids = ids,
		MeshIds = meshIds,
		TexIds = texIds,
		TexState = idleStates(texIds),
		WarmFrame = renderFrames,
		DrawnAt = nil,
		MeshBusyAt = nil,
		MeshBusyFrame = nil,
		SawWaiting = false,
		Trail = {},
		LastRead = "",
		FetchAtTap = fetchCounts(ids),
		TapAt = os.clock(),
		TapFrame = frameCount,
		TapRender = renderFrames,
		TapUnix = nowUnix(),
	}
	-- An outfit tried under a class look swaps with that class's gear, so it is settled only with that gear settled too.
	local row = rowOf(id)
	local classId = if row and type(row.ClassId) == "string" then row.ClassId else nil
	local lookNow = if heldLook then heldLook else s.MatchLook
	local gearCold = slot == "Outfit"
		and lookNow ~= nil
		and GEAR ~= nil
		and classId ~= nil
		and not gearReady[classId]
	-- Review fix2 #2: an outfit of another class than the look now on waits too, so the SetMatchLook that Wardrobe
	-- sends right after the tap is held for the swap, and the outfit, its gear and its sparkle go on together.
	local lookChange = slot == "Outfit" and lookNow ~= nil and classId ~= nil and classId ~= lookNow
	local clone = s.Clone
	if template and clone and (not piecesReady[id] or gearCold or lookChange) then
		-- Registered before its gear is warmed, so a failure there still leaves the copy where Apply, the swap or Leave
		-- destroys it (review fix2 #1).
		pending.Warm = warmPiece(c, clone, slot, template)
		s.Pending[slot] = pending
		if heldLook then
			warmGear(pending, clone, heldLook)
		end
		return
	end
	if template then
		lastLoad = loadReading(pending, true, false, 0, fetchCounts(ids))
	end
	putOn(s, pending)
end

function WardrobeStage.SetChip(slot: string, free: Rect, instant: boolean?)
	local s = session
	local c = cache
	if not s or not c then
		return
	end
	local wasHatOff = hatOff(s)
	local shotName, row = WardrobeRules.ShotFor(slot)
	s.Chip = slot
	s.Shot = shotName
	s.Free = free
	s.Zoom = 1
	s.ShotOverride = nil
	if hatOff(s) ~= wasHatOff then
		wearSlot(s, "Head") -- off while you style the hair or eyes, back after
	end
	local lapWas = s.Lap
	s.Lap = slot == "DropTrail"
	if s.Lap and not lapWas then
		s.LapAngle = 0
	end
	s.Flex = slot == "KillMessage" or (slot == "KillFx" and not reduced())
	s.FlexNext = os.clock()
	c.Dummy.Parent = if row.FaceAnchor then c.Model else nil
	local seconds = if instant then 0 else Theme.Motion.EaseCam.Duration
	local turn = shotTurn(c, row)
	if row.SpinSeconds and not instant and not reduced() then
		turnTo(s, turn, 0)
		s.TurnEase =
			{ From = turn - DEG_PER_TURN, To = turn, Start = os.clock(), Seconds = row.SpinSeconds }
		s.Turn = turn - DEG_PER_TURN
	else
		turnTo(s, turn, seconds)
	end
	aimCamera(s, seconds)
	c.Model:SetAttribute(ATTR.Shot, shotName)
	c.Model:SetAttribute(ATTR.Chip, slot)
	if FX_PLAY_SLOTS[slot] then
		playFx(s, slot)
	end
end

-- Slice 11: a KillFx or WinFx card tapped again plays its preview again (Controllers.Wardrobe's onCard).
function WardrobeStage.Replay(slot: string)
	local s = session
	if s and FX_PLAY_SLOTS[slot] then
		playFx(s, slot)
	end
end

-- Frames a named Shots row whatever the chip (the offer sheet's full-body shot); nil goes back to the chip's.
function WardrobeStage.SetShot(name: string?)
	local s = session
	if not s then
		return
	end
	s.ShotOverride = name
	aimCamera(s, Theme.Motion.EaseCam.Duration)
end

function WardrobeStage.SetFree(free: Rect)
	local s = session
	if not s then
		return
	end
	s.Free = free
	aimCamera(s, Theme.Motion.EaseCam.Duration)
end

function WardrobeStage.PullIn(seconds: number)
	local s = session
	local c = cache
	if not s or not c or reduced() then
		return
	end
	local cf, fov = solve(s, ROOM.Camera.OpenPull)
	s.Camera.CFrame = stagePivot(c) * cf
	s.Camera.FieldOfView = fov
	aimCamera(s, seconds)
end

function WardrobeStage.TurnBy(deg: number)
	local s = session
	if not s then
		return
	end
	if breaks.CameraTurns then
		-- A check's control: the drag orbits the camera round the clone instead of turning him.
		local c = cache :: Cache
		local around = CFrame.Angles(0, math.rad(deg), 0)
		s.CamTo = around * s.CamTo
		s.CamFrom = s.CamTo
		s.CamStart = os.clock()
		s.CamSeconds = 0
		if c then
			s.Camera.CFrame = stagePivot(c) * s.CamTo
		end
		return
	end
	s.TurnEase = nil
	s.TurnGoal += deg
	if reduced() then
		s.Turn = s.TurnGoal
	end
end

function WardrobeStage.TurnTo(deg: number, seconds: number?)
	local s = session
	if s then
		turnTo(s, deg, seconds or ROOM.Turn.ButtonSeconds)
	end
end

function WardrobeStage.SetTurnInput(key: number, stick: number)
	local s = session
	if s then
		s.KeyTurn = math.clamp(key, -1, 1)
		s.StickTurn = math.clamp(stick, -1, 1)
	end
end

function WardrobeStage.Zoom(mult: number)
	local s = session
	if not s then
		return
	end
	s.Zoom = math.clamp(mult, ROOM.Camera.ZoomMin, ROOM.Camera.ZoomMax)
	aimCamera(s, ROOM.Camera.ZoomGlideSeconds)
end

function WardrobeStage.ZoomLevel(): number
	local s = session
	return if s then s.Zoom else 1
end

-- ─── Tag, board, gear and effects ──────────────────────────────────────────

function WardrobeStage.SetTag(spec: NameTag.Spec, vip: boolean)
	local s = session
	if s then
		s.TagSpec = spec
		s.Vip = vip
		buildTag(s, tagSpecFor(s), vip)
	end
end

-- The easel row that is you (Theme.Wardrobe.Board.YouRow) and its Frame stroke.
function WardrobeStage.YouStroke(): UIStroke?
	local c = cache
	local gui = if c then c.BoardGui else nil
	local rowFrame = if gui then gui:FindFirstChild("Row" .. ROOM.Board.YouRow) else nil
	local stroke = if rowFrame then rowFrame:FindFirstChildWhichIsA("UIStroke") else nil
	return if stroke then stroke else nil
end

function WardrobeStage.SetFrame(color: Color3?)
	local stroke = WardrobeStage.YouStroke()
	if stroke then
		stroke.Enabled = color ~= nil
		if color then
			stroke.Color = color
		end
	end
end

function WardrobeStage.SetMatchLook(classId: string?)
	local s = session
	local clone = if s then s.Clone else nil
	if not s or not clone then
		return
	end
	-- Review fix1 #1: while a card's outfit is still waiting, a class look waits for it, because the outfit still worn
	-- may be another class's and would not show under it (an empty outfit slot until the swap). The look off goes on
	-- at once: every outfit shows in the room's own look. Fix round 2: the held look's gear is drawn veiled with the
	-- outfit's copy meanwhile, so the outfit and the gear swap in together, both drawn.
	local waiting = s.Pending.Outfit
	if waiting then
		waiting.HeldLook = classId
		if classId then
			warmGear(waiting, clone, classId)
			return
		end
	end
	applyMatchLook(s, clone, classId)
end

function WardrobeStage.Ring()
	local s = session
	if s then
		s.RingStart = os.clock()
		s.RingPlays += 1
	end
end

-- A ColorSequence's keypoint colours as hex, for the probe.
local function colorText(colors: ColorSequence): string
	local hexes: { string } = {}
	for _, key in colors.Keypoints do
		table.insert(hexes, key.Value:ToHex())
	end
	return table.concat(hexes, ",")
end

-- The particles of the bursts still alive; a finished burst (destroyed by its delay) leaves the list and Temp.
local function liveParticles(s: Session): number
	for index = #s.Temp, 1, -1 do
		if not s.Temp[index].Parent then
			table.remove(s.Temp, index)
		end
	end
	local total = 0
	for index = #s.Bursts, 1, -1 do
		local burst = s.Bursts[index]
		if burst.Inst.Parent then
			total += burst.Count
		else
			table.remove(s.Bursts, index)
		end
	end
	return total
end

local function fxTemplate(name: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("Fx") else nil
	local template = if folder then folder:FindFirstChild(name) else nil
	if not template then
		warnOnce("Assets.Fx." .. name .. " is missing")
	end
	return template
end

-- R2-S10-FEEL: the kind comes from WardrobeRules.SparkleFor, by the row's rarity (SparkleAnyRarity: every rarity
-- takes the Wear kind). True when a burst was made.
function WardrobeStage.Sparkle(slot: string, rarity: string?): boolean
	local s = session
	local c = cache
	local clone = if s then s.Clone else nil
	if not s or not c or not clone or reduced() then
		return false
	end
	local plan = WardrobeRules.SparkleFor({ Rarity = rarity }, breaks.SparkleAnyRarity == true)
	local count = if RewardFx.IsLowEnd() then plan.LowEndCount else plan.Count
	if liveParticles(s) + count > ROOM.Budgets.RoomParticles then
		return false
	end
	local wornName = Wear.WornName(slot)
	local found = if wornName then clone:FindFirstChild(wornName) else nil
	local worn: Model? = if found and found:IsA("Model") then found else nil
	local burst: Burst
	if plan.Kind == WardrobeRules.SparkleKinds.Wear then
		local feel = ROOM.WearFeel.Sparkle
		local template = fxTemplate(feel.Template)
		if not template or not worn then
			return false
		end
		local box, bounds = worn:GetBoundingBox()
		local holder = Instance.new("Part")
		holder.Name = feel.HolderName
		holder.Size = bounds * feel.Pad
		holder.CFrame = box
		holder.Transparency = 1
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanQuery = false
		holder.CanTouch = false
		holder.CastShadow = false
		holder.Parent = c.Model
		local colors = plan.Colors
		for _, source in template:GetDescendants() do
			if source:IsA("ParticleEmitter") then
				local emitter = source:Clone()
				emitter.Enabled = false
				if colors then
					emitter.Color = colors
				end
				emitter.Parent = holder
				emitter:Emit(count)
			end
		end
		burst = {
			Inst = holder,
			Kind = plan.Kind,
			Count = count,
			Color = if colors then colorText(colors) else nil,
			Box = holder.Size,
			Bounds = bounds,
		}
	else
		local template = fxTemplate(ROOM.Sparkle.Template)
		local holder: Instance? = if worn then worn.PrimaryPart else nil
		holder = holder or clone:FindFirstChild("Head")
		if not template or not holder then
			return false
		end
		-- Fix round 1 (F3 #3): below From the burst is neutral, so only Epic and up sparkle in a colour.
		local tint = ColorSequence.new(ROOM.WearFeel.Sparkle.RoomColor)
		local copy = template:Clone()
		copy.Parent = holder
		for _, emitter in copy:GetDescendants() do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = false
				emitter.Color = tint
				emitter:Emit(count)
			end
		end
		burst = {
			Inst = copy,
			Kind = plan.Kind,
			Count = count,
			Color = colorText(tint),
			Box = nil,
			Bounds = nil,
		}
	end
	local inst = burst.Inst
	table.insert(s.Temp, inst)
	table.insert(s.Bursts, burst)
	task.delay(ROOM.Times.SparkleSeconds, function()
		inst:Destroy()
	end)
	return true
end

function WardrobeStage.Model(): Model?
	local c = cache
	return if c and session then c.Model else nil
end

function WardrobeStage.Clone(): Model?
	local s = session
	return if s then s.Clone else nil
end

function WardrobeStage.SetFlexListener(fn: (() -> ())?)
	flexListener = fn
end

function WardrobeStage.Debug(): { [string]: any }
	local s = session
	local c = cache
	local clone = if s then s.Clone else nil
	-- R2-S10-FEEL: the try-on bursts still alive, each with its kind, count, colour, and box against the worn piece's.
	local sparkles: { { [string]: any } } = {}
	if s then
		liveParticles(s)
		for _, burst in s.Bursts do
			local box, bounds = burst.Box, burst.Bounds
			table.insert(sparkles, {
				kind = burst.Kind,
				count = burst.Count,
				color = burst.Color,
				box = if box then { box.X, box.Y, box.Z } else nil,
				bounds = if bounds then { bounds.X, bounds.Y, bounds.Z } else nil,
			})
		end
	end
	-- Fix rounds 1-2 (F3 #1, R2-FEEL-SWAP): the try-ons still waiting by slot, the veiled copies alive, and the last
	-- swap's reading, for the probes and strips.
	local waiting: { [string]: string } = {}
	local warmCopies = 0
	if s then
		for slot, pending in s.Pending do
			waiting[slot] = pending.Id
			if pending.Warm then
				warmCopies += 1
			end
		end
		warmCopies += #s.Spent
	end
	local maxPerSecond = 0
	if s then
		for i, at in s.TickTimes do
			local n = 0
			for j = i, #s.TickTimes do
				if s.TickTimes[j] - at < 1 then
					n += 1
				end
			end
			maxPerSecond = math.max(maxPerSecond, n)
		end
	end
	local fxInstances = 0
	for _, inst in if c then c.Model:GetDescendants() else {} do
		if string.sub(inst.Name, 1, #FX_PREFIX) == FX_PREFIX then
			fxInstances += 1
		end
	end
	return {
		fx = { room = CosmeticFx.Debug().room, instances = fxInstances },
		loaded = c ~= nil,
		open = s ~= nil,
		parented = c ~= nil and c.Model.Parent ~= nil,
		turn = if s then s.Turn else 0,
		turnGoal = if s then s.TurnGoal else 0,
		shot = if s then s.Shot else "",
		chip = if s then s.Chip else "",
		zoom = if s then s.Zoom else 1,
		fits = if s then s.Fits else false,
		lap = if s then s.Lap else false,
		lapAngle = if s then s.LapAngle else 0,
		ringPlays = if s then s.RingPlays else 0,
		ticks = if s then #s.TickTimes else 0,
		ticksPerSecondMax = maxPerSecond,
		matchLook = if s then s.MatchLook else nil,
		wiping = wipeGui ~= nil,
		sparkles = sparkles,
		tryOn = if clone then AnimationPlayer.DebugTryOn(clone) else nil,
		load = {
			waiting = waiting,
			busy = next(waiting) ~= nil,
			warmCopies = warmCopies,
			last = if lastLoad then table.clone(lastLoad) else nil,
			maxSeconds = LOAD.MaxSeconds,
			minSeconds = LOAD.MinSeconds,
			settleSeconds = LOAD.SettleSeconds,
			minFrames = LOAD.MinFrames,
			frame = frameCount,
			renderFrame = renderFrames,
		},
	}
end

function WardrobeStage._SetBreak(name: string, on: boolean)
	assert(Config.IsStudio, "WardrobeStage._SetBreak is Studio only")
	breaks[name] = if on then true else nil
	if name == "KeepStage" and not on then
		dropKeptStage()
	end
end

return WardrobeStage
