--!strict
--[[
	AnimationPlayer (client)
	========================
	Code-driven animation (architecture-fidelity section 6). Every VW_Rig in the
	Workspace and every Locker preview gets Motor6D.Transform written here from
	Shared.AnimationData; no Animator tracks exist. A clip with no keys falls
	back to a small procedural Idle / Walk, so the game moves without the data.

	Layers, low to high (one clip each, crossfaded, masked by joint name):
	  Base    locomotion, or the rig's AnimIdle attribute on static rigs
	  Hold    from the HeldItem's Kind (Anim.HoldByKind)
	  Action  server AnimCue one-shots, local prediction, the BlockMine loop
	  React   HitFlinch
	  Death   holds its last frame
	Then the procedural cape sway (CapeJoint) and the keeper head turn (Neck).
	Clients only read cues: nothing here is ever sent to the server.

	LOD: the local rig and previews update every step; on-screen rigs within
	FullRateDistance update every step (nearest MaxFullRateRigs); other on-screen
	rigs within ReducedRateDistance update at ReducedRateHz; the rest keep their pose.

	API: Init(interact), AttachPreview(model), LookAt(model, target?),
	DebugState() -> { rigs = { [name] = { base, hold, action } }, ms = average },
	Play(model, clip, { Loop, Layer }?) -> stop(), SetPaused(model, paused).
	Play needs only the joints: a model it has not seen becomes a preview rig (the HumanoidRootPart, else
	its PrimaryPart, is anchored and updates every step). A clip with no data warns once and does
	nothing. A clip Config lists no row for plays with a row made here, on the Action layer and every
	joint unless told otherwise, so Cut_ and Class_ clips take no cue number. Client only.

	The voxel animation pack (Config.Anim.Voxel, nil with the switch off, and then every branch on it is
	skipped): the Swing, BlockPlace, Eat and BowRelease cues keep their names and numbers, so prediction
	and the server's gaps work as they did, and each client turns them into the pack's clips per rig.
	Landing, tumbling, the void, hub idles and keepers are read from what the rig is doing. Display only.
	API: Celebrate(won), PortalDive(facing?) -> stop(), KeeperNear(model, near), KeeperAnswer(model, pleased).

	The polish round (with Theme.Polish.Enabled, and every branch on it skipped otherwise): one swing, the Stance
	attribute chooses Sprint and the crouch clips for every rig, and composeLayered replaces compose. A joint a
	clip's mask leaves alone stays on what is under it, also while a crossfade passes, so nothing pops; a row with
	RootAdd puts its root's turn on top of what the layers below gave it, so a swing leaves a crouch's drop and a
	sprint's lean alone. A light lean from acceleration and turning goes on last. Over the crouch clips (Stance
	Crouch, or bridging) a swing's turn stops at the row's RootMaxDegCrouch, and the lean eases out and stays out.

	Card pose clips (gear REVISION 2, with Theme.Polish.Enabled only): Shared.AnimationDataCard's clips join the
	clip table after AnimationData's, with the same preparation, and a name already there is refused with one
	warn. They are never cued (ANIM.Clips is untouched): a class card plays one by name through Icon3D.MountRig.

	The dressing room (Theme.Wardrobe): a preview rig's PreviewSpeed attribute stands in for its velocity, and its
	PreviewCapeDeg is added to its cape's goal. Only Controllers.WardrobeStage sets them, on its own clone.

	Release 2 kit wear (Slice 10 decisions 10, 11, 20 and 21), with Theme.KitArt on only; with it off none of this is
	read or required and every cape runs applyCape as before. A worn cape whose Row1..Row5 hang on Motor6Ds
	CapeRow1..5 (Shared.Wear) turns as one hem angle on a damped spring (Anim.KitCape): row n by hem * (w_n - w_(n-1)),
	w from the rows' KitHinge depths, with CapeJoint held at identity. It holds beyond KitCape.RangeStuds from the
	camera or off screen, steps at LowEndRate of the frames on a low-end device, and in the hub and the dressing room
	(no Mode on the local player) sways gently at a stand. A hat's HatSpin turns and the Anim.KitMythic.Loops parts
	pulse; beyond KitMythic.RangeStuds, off screen and on a low-end device they rest at the template's look. On a phone
	another rig's Cosmetic_Outfit is not drawn beyond Anim.KitOutfit.PhoneCullStuds; never the local rig's. A culled
	outfit carries Theme.KitArt.Attributes.Culled (true) until it is drawn again, so CharacterSkin paints the skin under
	it. A cape with no rows (every voxel cape) takes the rigid path unchanged.
	API: DebugWear(model) -> { hem, rows, rowAngles, weights, spinDeg, loops, cull, capeLive, mythicLive }?. Studio
	only: _SetCapeIdle(on?) (false: no idle sway, true: always, nil: the hub rule), _SetMythicRange(studs?) (nil: the
	Config row).

	R2-S10-FEEL try-on motions (Theme.Wardrobe.WearFeel.Motion), on a preview rig only (the dressing room's clone), with
	Theme.KitArt on only. TryOn(model, slot) rescans the rig, writes the first pose before it returns and plays the rest
	from here, under every other layer: a hat's welds to the head and an outfit's welds to its limbs become Motor6Ds
	JointName, lifted LiftStuds and settling to rest (an outfit's limbs in Order, GapSeconds apart); a hinged cape's rows
	start folded FoldDegrees from the row above and unroll from the collar, RowGapSeconds apart, over the hem spring. At
	the end every motor and fold is written once at rest; the motors stay, and at rest they are the welds' pose.
	API: TryOn(model, slot) -> boolean, DebugTryOn(model) -> { active, slot, elapsed, lifts, limbs, folds, count }?.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AnimationData = require(Shared:WaitForChild("AnimationData"))
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local Theme = require(Shared:WaitForChild("Theme"))

local ANIM = Config.Anim
local RIG_TAG = Config.Character.Rig.Tag
local ROWS: { [string]: { [string]: any } } = table.clone(ANIM.ClipRows) -- Play adds rows here
local JOINTS = ANIM.Joints
local PROCEDURAL = ANIM.Procedural
local IDENTITY = CFrame.identity
local TWO_PI = 2 * math.pi
local player = Players.LocalPlayer
local PACK: { [string]: any } = ANIM.Voxel or {}
local PACK_ON = ANIM.Voxel ~= nil
local POLISH_ON = PACK_ON and Theme.Polish.Enabled
local POLISH = ANIM.Polish
local STANCE_ATTRIBUTE = Config.Stance.Attribute
local LEAN_MAX = math.rad(POLISH.LeanMaxDeg)
local LEAN_PER_ACCEL = math.rad(POLISH.LeanPerAccel)
local JUMP_CLIP: string = if POLISH_ON then PACK.JumpClip else "Jump"
local FALL_CLIP: string = if POLISH_ON then PACK.FallClip else "Fall"
local ROOT_JOINT = "RootJoint"
local NECK_JOINT = "Neck"
local MINE_CLIP: string = PACK.Mine or "BlockMine"
local BOW_DRAW_CLIP: string = PACK.BowDraw or "BowDraw"
local BOW = Config.Combat.Bow
local BOW_RELEASE_CLIP: string? = PACK.BowRelease
local MOVE_LAYERS = { "Action", "React" }
local PLAY_LOG_MAX = 400
local PREVIEW_SPEED = Theme.Wardrobe.Rig.SpeedAttribute
local PREVIEW_CAPE = Theme.Wardrobe.Rig.CapeAttribute
-- Release 2 kit wear (Slice 10): read only while Theme.KitArt is on.
local KIT_ON = Theme.KitArt.Enabled
local KIT_CAPE = ANIM.KitCape
local KIT_MYTHIC = ANIM.KitMythic
local KIT_OUTFIT = ANIM.KitOutfit
local KIT_PARTS = Theme.KitArt.Parts
local KIT_JOINTS = Theme.KitArt.Joints
local KIT_ATTRIBUTES = Theme.KitArt.Attributes
local CAPE_MODEL = Theme.Wardrobe.Wear.CapeName
local OUTFIT_MODEL = Theme.Wardrobe.Wear.OutfitName
local OUTFIT_CULLED = KIT_ATTRIBUTES.Culled
local HAT_MODEL: string = Config.Meta.Character.HatName
-- R2-S10-FEEL: the try-on motions' rows, and the piece each slot's motion moves.
local TRY_ON = Theme.Wardrobe.WearFeel.Motion
local TRY_ON_WORN: { [string]: string } =
	{ Head = HAT_MODEL, Cape = CAPE_MODEL, Outfit = OUTFIT_MODEL }
local HUB_MODE_ATTRIBUTE = "Mode" -- nil on the local player in the hub and the dressing room, as chooseIdle reads it
local HEM_WALK_SPEED = Config.Character.WalkSpeed
local HEM_RUN_SPEED = Config.Character.WalkSpeed * Config.Stance.SprintMult
local SPRING_MAX_STEP = 1 / 60 -- the hem spring never steps further than this at once
local ROW_NAMES: { string } = {}
local HINGE_NAMES: { string } = {}
-- The hem spring from its time to the first peak and that peak's overshoot: damping ratio, natural and damped
-- frequency. Outside (0, 1) the hem goes straight to its goal (Shared.Wear.Validate reports such a row).
local HEM_ZETA, HEM_OMEGA, HEM_DAMPED = 0, 0, 0
-- The phone and low-end answers. UIKit (IconRects, Theme, UI) and RewardFx (Theme, Sfx, UIKit) never require this
-- module, so there is no cycle; with the switch off neither is required here, and a live client loads them as before.
local isPhone: () -> boolean = function()
	return false
end
local isLowEnd: () -> boolean = function()
	return false
end
-- A Mythic loop part's rest look comes from its template (Shared.Wear.Template), never from the worn part itself: a
-- clone of the local character (RigPreview.Clone: ChestCutscene, the Locker view) copies Size and Transparency
-- mid-pulse. Shared.Wear requires Config, KitAssets and Theme only; with the switch off it is not required here.
local templateOf: (id: string) -> Model? = function(_id: string): Model?
	return nil
end
if KIT_ON then
	for index = 1, KIT_PARTS.RowCount do
		ROW_NAMES[index] = KIT_PARTS.RowPrefix .. index
		HINGE_NAMES[index] = KIT_JOINTS.HingePrefix .. index
	end
	local logOvershoot = math.log(KIT_CAPE.Overshoot)
	HEM_ZETA = -logOvershoot / math.sqrt(math.pi ^ 2 + logOvershoot ^ 2)
	HEM_DAMPED = math.pi / KIT_CAPE.PeakSeconds
	HEM_OMEGA = HEM_DAMPED / math.sqrt(1 - HEM_ZETA ^ 2)
	isPhone = require(script.Parent:WaitForChild("UIKit")).IsPhone
	isLowEnd = require(script.Parent:WaitForChild("RewardFx")).IsLowEnd
	templateOf = require(Shared:WaitForChild("Wear")).Template
end
local HEM_SPRING_OK = HEM_ZETA > 0 and HEM_ZETA < 1 and HEM_DAMPED > 0
local HEM_DECAY = HEM_ZETA * HEM_OMEGA
local capeIdleOverride: boolean? = nil -- Studio only (_SetCapeIdle): false = no idle sway, true = always
local mythicRangeOverride: number? = nil -- Studio only (_SetMythicRange): nil = Anim.KitMythic.RangeStuds
local wearFlagsAt = 0
local wearPhone = false
local wearLowEnd = false

-- Sign of the procedural swing per joint (arms and legs in opposition).
local SWING_SIGN: { [string]: number } = {
	["Right Shoulder"] = 1,
	["Left Shoulder"] = -1,
	["Right Hip"] = -1,
	["Left Hip"] = 1,
}

type Track = { T: { number }, F: { CFrame } }
type Clip = { Length: number, Loop: boolean?, Events: { any }?, Tracks: { [string]: Track } }
export type PlayOptions = { Loop: boolean?, Layer: string? }
-- Release 2 kit wear on one rig (Slice 10), made at its first scan while Theme.KitArt is on.
type LoopPart = { Part: BasePart, Size: Vector3, Transparency: number, Phase: number }
type WearLoop = {
	Model: Model,
	Row: Config.KitMythicLoop,
	Parts: { LoopPart },
	Scaled: boolean,
	ScaleMin: number,
	ScaleMax: number,
}
type WearSpin = { Motor: Motor6D, Axis: Vector3, Seconds: number }
type WearState = {
	Start: number, -- the first scan: the idle sway, spins and loops run from here, so neighbours are out of step
	CapeModel: Model?,
	Rows: { Motor6D }, -- CapeRow1..n, in order
	Weights: { number }, -- w_n: row n's share of the hem angle, from the torso
	Steps: { number }, -- w_n - w_(n-1): what row n turns from the row above
	HemAngle: number, -- degrees, the spring's own angle
	HemVelocity: number,
	HemShown: number, -- the hem angle the rows were last turned by
	RateCredit: number, -- a low-end device's share of the frames
	RatePending: number, -- the seconds a low-end skip has not stepped yet
	CapeLive: boolean, -- within Anim.KitCape.RangeStuds and on screen
	HatModel: Model?,
	Spins: { WearSpin },
	SpinDeg: number,
	Loops: { WearLoop },
	MythicLive: boolean, -- the spins and loops run: in range, on screen, and not paused for a low-end device
	OutfitModel: Model?,
	OutfitParts: { BasePart }, -- the parts the phone cull hid
	Culled: boolean,
	Fold: { number }, -- R2-S10-FEEL: degrees each cape row is folded on top of the hem, during a try-on
	TryOnLift: number, -- R2-S10-FEEL: studs a trying-on hat's HatSpin is lifted
}
-- R2-S10-FEEL: one motor a try-on lifts, the limb its piece sits on, and when and how far it settles.
type TryOnLift = {
	Motor: Motor6D,
	Name: string,
	Limb: string,
	Delay: number,
	Studs: number,
	Motion: any,
}
type TryOnState = {
	Slot: string,
	Model: Model, -- the worn piece; gone (Parent nil) ends the motion
	Start: number,
	Total: number,
	Active: boolean,
	Elapsed: number, -- seconds into the motion of the pose last written
	Lifts: { TryOnLift },
	LiftNow: { [string]: number }, -- part name -> studs last written
	Limbs: { [string]: string }, -- part name -> its limb
	Spin: Motor6D?, -- a hat's HatSpin, lifted with the rest
	Rows: number, -- a cape's folded rows
	Count: number, -- try-ons this rig has started
}
type Layer = {
	Name: string,
	Clip: string?,
	Time: number,
	Rate: number,
	Prev: string?,
	PrevTime: number,
	Blend: number,
	Weight: number,
	Target: number,
	HoldTime: number,
}
type Rig = {
	UpdatedAt: number,
	Model: Model,
	Preview: boolean,
	Layers: { [string]: Layer },
	Pose: { [string]: CFrame },
	Motors: { [string]: Motor6D },
	MotorCount: number,
	Root: BasePart?,
	Torso: BasePart?,
	Humanoid: Humanoid?,
	Cape: Motor6D?,
	CapeAngle: number,
	NextScan: number,
	Pending: number,
	Distance: number,
	BaseWanted: string?,
	Running: boolean,
	AirTime: number,
	InAir: boolean,
	AirSince: number,
	AirClip: string,
	HoldScale: number,
	PlaceTimes: { number },
	LocalPlayed: { [string]: number },
	LookTarget: (Vector3 | BasePart)?,
	LookYaw: number,
	Connection: RBXScriptConnection?,
	Paused: boolean,
	SwingAt: number,
	Combo: number,
	ComboAt: number,
	PlaceTurn: number,
	LastFood: string?,
	PeakFall: number,
	HitAt: number?,
	NextVoidCheck: number,
	IdleSince: number,
	IdleWait: number,
	Fidget: string?,
	Celebrate: string?,
	CelebrateUntil: number,
	Keeper: boolean,
	KeeperNear: boolean,
	GreetStage: number,
	NextGreet: number,
	NextLook: number,
	AutoLook: BasePart?,
	FullRate: boolean,
	Static: boolean,
	BaseHeld: boolean,
	LeanPitch: number,
	LeanRoll: number,
	LeanGoalPitch: number,
	LeanGoalRoll: number,
	LeanClock: number,
	LeanYaw: number,
	LeanVelocity: Vector3,
	Wear: WearState?, -- Release 2 kit wear, from the first scan while Theme.KitArt is on
	TryOn: TryOnState?, -- R2-S10-FEEL: the last try-on on a preview rig, kept (Active false) once it has ended
}

local AnimationPlayer = {}

local rigs: { [Model]: Rig } = {}
local missingClips: { [string]: boolean } = {}
local visible: { Rig } = {}
local initialized = false
local isDrawing: () -> boolean = function()
	return false
end
local isBreaking: () -> boolean = function()
	return false
end
local isBridging: () -> boolean = function()
	return false
end
local statTotal, statSteps, statStart, statMs = 0, 0, os.clock(), 0
local useOldCompose = false -- the Studio checks' control, through DebugOldCompose
local random = Random.new()
local voidParams = RaycastParams.new()
voidParams.FilterType = Enum.RaycastFilterType.Exclude
-- Every clip a rig started, for the Studio checks only.
local playLog: { { Rig: string, Clip: string, At: number } }? = if RunService:IsStudio()
	then {}
	else nil

-- ─── Clip data ─────────────────────────────────────────────────────────────

local CLIPS: { [string]: Clip } = {}
local ROUND_CLIPS_ON = Theme.Cutscene.Enabled or Theme.Voxel3D.Enabled
for name, raw in (AnimationData :: any).Clips do
	if not ROUND_CLIPS_ON and not ROWS[name] then
		continue -- nothing on the switched-off path can play a clip Config has no row for
	end
	local tracks: { [string]: Track } = {}
	for joint, track in raw.Tracks do
		local frames: { CFrame } = table.create(#track.T)
		for i, q in track.Q do
			local p = if track.P then track.P[i] else nil
			frames[i] = CFrame.new(
				if p then p[1] else 0,
				if p then p[2] else 0,
				if p then p[3] else 0,
				q[2],
				q[3],
				q[4],
				q[1]
			)
		end
		tracks[joint] = { T = track.T, F = frames }
	end
	CLIPS[name] = { Length = raw.Length, Loop = raw.Loop, Events = raw.Events, Tracks = tracks }
end

-- Gear REVISION 2: Shared.AnimationDataCard's card pose clips, Polish only. Each gets the loop's preparation
-- above, unless its name is a clip already: then one warn, and it is skipped.
if Theme.Polish.Enabled then
	-- The module is in the join snapshot, so once the game has loaded FindFirstChild cannot miss it (and a
	-- deleted module never hangs this, as WaitForChild would).
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	local cardModule = Shared:FindFirstChild("AnimationDataCard")
	local loaded = false
	local cardData: any = nil
	if cardModule and cardModule:IsA("ModuleScript") then
		loaded, cardData = pcall(require, cardModule)
	end
	if loaded and type(cardData) == "table" and type(cardData.Clips) == "table" then
		for name, raw in cardData.Clips do
			if CLIPS[name] or (AnimationData :: any).Clips[name] then
				warn(
					"[AnimationPlayer] card clip "
						.. tostring(name)
						.. " is already a clip, skipped"
				)
				continue
			end
			local tracks: { [string]: Track } = {}
			for joint, track in raw.Tracks do
				local frames: { CFrame } = table.create(#track.T)
				for i, q in track.Q do
					local p = if track.P then track.P[i] else nil
					frames[i] = CFrame.new(
						if p then p[1] else 0,
						if p then p[2] else 0,
						if p then p[3] else 0,
						q[2],
						q[3],
						q[4],
						q[1]
					)
				end
				tracks[joint] = { T = track.T, F = frames }
			end
			CLIPS[name] =
				{ Length = raw.Length, Loop = raw.Loop, Events = raw.Events, Tracks = tracks }
		end
	elseif cardModule then
		warn("[AnimationPlayer] card clips not loaded: " .. tostring(cardData))
	end
end

local function lengthOf(clipId: string): number
	local clip = CLIPS[clipId]
	if clip then
		return clip.Length
	end
	if clipId == "Idle" then
		return PROCEDURAL.IdlePeriod
	elseif clipId == "Walk" or clipId == "Run" then
		return PROCEDURAL.WalkPeriod
	end
	return PROCEDURAL.OneShotSeconds
end

local function trackAt(track: Track, t: number): CFrame
	local times, frames = track.T, track.F
	local count = #times
	if t <= times[1] then
		return frames[1]
	elseif t >= times[count] then
		return frames[count]
	end
	local lo, hi = 1, count
	while hi - lo > 1 do
		local mid = (lo + hi) // 2
		if times[mid] <= t then
			lo = mid
		else
			hi = mid
		end
	end
	return frames[lo]:Lerp(frames[hi], (t - times[lo]) / (times[hi] - times[lo]))
end

local function proceduralAt(clipId: string, joint: string, t: number): CFrame
	local sign = SWING_SIGN[joint]
	if not sign then
		return IDENTITY
	end
	if clipId == "Walk" or clipId == "Run" then
		local phase = t / PROCEDURAL.WalkPeriod * TWO_PI
		return CFrame.Angles(math.rad(PROCEDURAL.SwingDeg) * sign * math.sin(phase), 0, 0)
	elseif clipId == "Idle" and string.find(joint, "Shoulder", 1, true) then
		local phase = t / PROCEDURAL.IdlePeriod * TWO_PI
		return CFrame.Angles(math.rad(PROCEDURAL.IdleDeg) * math.sin(phase), 0, 0)
	end
	return IDENTITY
end

local function poseAt(clipId: string, joint: string, t: number): CFrame
	local clip = CLIPS[clipId]
	if not clip then
		return proceduralAt(clipId, joint, t)
	end
	local track = clip.Tracks[joint]
	return if track then trackAt(track, t) else IDENTITY
end

-- ─── Layers ────────────────────────────────────────────────────────────────

local function newLayer(name: string): Layer
	return {
		Name = name,
		Clip = nil,
		Time = 0,
		Rate = 1,
		Prev = nil,
		PrevTime = 0,
		Blend = 1,
		Weight = if name == "Base" then 1 else 0,
		Target = 0,
		HoldTime = 0,
	}
end

-- The bow's draw is stretched over its cooldown; every other clip plays at rate 1. The pack's release plays
-- first, so its draw has what is left.
local function rateFor(clipId: string): number
	if clipId == BOW_DRAW_CLIP then
		local bow = (Items :: any)[ANIM.BowDrawItem]
		local cooldown = if bow then bow.Cooldown else nil
		local release = if PACK_ON then lengthOf(PACK.BowRelease) else 0
		if type(cooldown) == "number" and cooldown > ANIM.BowDrawSlack + release then
			return lengthOf(clipId) / (cooldown - ANIM.BowDrawSlack - release)
		end
	end
	return 1
end

local function play(rig: Rig, clipId: string, rate: number?)
	local row = ROWS[clipId]
	if not row then
		return
	end
	local layer = rig.Layers[row.Layer]
	if layer.Clip == clipId and row.Loop then
		layer.Target = 1
		layer.Rate = rate or layer.Rate
		return
	end
	if layer.Clip and layer.Weight > 0 then
		layer.Prev = layer.Clip
		layer.PrevTime = layer.Time
		layer.Blend = 0
	else
		layer.Prev = nil
		layer.Blend = 1
	end
	layer.Clip = clipId
	layer.Time = 0
	layer.Rate = rate or rateFor(clipId)
	layer.Target = 1
	layer.HoldTime = 0
	if playLog then
		table.insert(playLog, { Rig = rig.Model.Name, Clip = clipId, At = os.clock() })
		if #playLog > PLAY_LOG_MAX then
			table.remove(playLog, 1)
		end
	end
end

local function advance(rig: Rig, layer: Layer, dt: number)
	local clipId = layer.Clip
	if not clipId then
		return
	end
	local row = ROWS[clipId]
	if layer.Target > layer.Weight then
		layer.Weight = if row.FadeIn > 0 then math.min(1, layer.Weight + dt / row.FadeIn) else 1
	elseif layer.Target < layer.Weight then
		layer.Weight = if row.FadeOut > 0 then math.max(0, layer.Weight - dt / row.FadeOut) else 0
		if layer.Weight <= 0 then
			layer.Clip = nil
			layer.Prev = nil
			return
		end
	end
	if layer.Blend < 1 then
		local fade = if layer.Prev == clipId and row.RestartFade
			then row.RestartFade
			else row.FadeIn
		layer.Blend = if fade > 0 then math.min(1, layer.Blend + dt / fade) else 1
		layer.PrevTime += dt
		if layer.Blend >= 1 then
			layer.Prev = nil
		end
	end
	layer.Time += dt * layer.Rate
	local length = lengthOf(clipId)
	if layer.Time < length then
		return
	end
	if row.Loop then
		layer.Time %= length
	elseif row.Next then
		play(rig, row.Next)
	else
		layer.Time = length
		if not row.HoldLast then
			layer.Target = 0
		elseif layer.Name ~= "Death" and not row.HoldForever then
			-- A held draw lets go once the bow is ready again; Death and HoldForever hold for good.
			layer.HoldTime += dt
			if layer.HoldTime >= ANIM.BowDrawSlack then
				layer.Target = 0
			end
		end
	end
end

local function compose(rig: Rig)
	local pose = rig.Pose
	for _, joint in JOINTS do
		pose[joint] = IDENTITY
	end
	for _, name in ANIM.Layers do
		local layer = rig.Layers[name]
		local clipId = layer.Clip
		if clipId and layer.Weight > 0 then
			local weight = layer.Weight * (if name == "Hold" then rig.HoldScale else 1)
			local prev = if layer.Blend < 1 then layer.Prev else nil
			for _, joint in ROWS[clipId].Mask do
				local target = poseAt(clipId, joint, layer.Time)
				if prev then
					target = poseAt(prev, joint, layer.PrevTime):Lerp(target, layer.Blend)
				end
				pose[joint] = if weight >= 1 then target else pose[joint]:Lerp(target, weight)
			end
		end
	end
end

local MASKS: { [string]: { [string]: boolean } } = {}

local function maskOf(clipId: string): { [string]: boolean }
	local set = MASKS[clipId]
	if not set then
		set = {}
		for _, joint in ROWS[clipId].Mask do
			set[joint] = true
		end
		MASKS[clipId] = set
	end
	return set
end

-- A clip's own turn of the root, less whatever would carry the lean past the row's limit.
local function turnWithin(own: CFrame, under: CFrame, limitDeg: number?): CFrame
	if not limitDeg then
		return own
	end
	local _, ownAngle = own:ToAxisAngle()
	local _, underAngle = under:ToAxisAngle()
	local turn, lean = math.abs(ownAngle), math.abs(underAngle)
	local limit = math.rad(limitDeg)
	if turn + lean <= limit then
		return own
	end
	return IDENTITY:Lerp(own, math.max(limit - lean, 0) / turn)
end

-- The crouch clips are his Base (Stance Crouch, or bridging): a swing over them tips him less, and he takes no lean.
local function crouchPose(rig: Rig): boolean
	local clipId = rig.Layers.Base.Clip
	return POLISH_ON and clipId ~= nil and (clipId == PACK.CrouchIdle or clipId == PACK.CrouchWalk)
end

-- What a clip makes of a joint, given what the layers below made of it.
local function layeredAt(
	clipId: string,
	joint: string,
	t: number,
	under: CFrame,
	crouched: boolean
): CFrame
	if not maskOf(clipId)[joint] then
		return under
	end
	local own = poseAt(clipId, joint, t)
	local row = ROWS[clipId]
	if row.RootAdd then
		if joint == ROOT_JOINT then
			local limit = if crouched and row.RootMaxDegCrouch
				then row.RootMaxDegCrouch
				else row.RootMaxDeg
			return under * turnWithin(own, under, limit)
		elseif joint == NECK_JOINT then
			return under * own -- the base keeps his head up over its lean, and a clip's nod goes on that
		end
	end
	return own
end

local function composeLayered(rig: Rig)
	local pose = rig.Pose
	local crouched = crouchPose(rig)
	for _, joint in JOINTS do
		pose[joint] = IDENTITY
	end
	for _, name in ANIM.Layers do
		local layer = rig.Layers[name]
		local clipId = layer.Clip
		if clipId and layer.Weight > 0 then
			local weight = layer.Weight * (if name == "Hold" then rig.HoldScale else 1)
			local prev = if layer.Blend < 1 then layer.Prev else nil
			local clipMask = maskOf(clipId)
			local prevMask = if prev then maskOf(prev) else nil
			for _, joint in JOINTS do
				if clipMask[joint] or (prevMask and prevMask[joint]) then
					local under = pose[joint]
					local target = layeredAt(clipId, joint, layer.Time, under, crouched)
					if prev then
						local from = layeredAt(prev, joint, layer.PrevTime, under, crouched)
						target = from:Lerp(target, layer.Blend)
					end
					pose[joint] = if weight >= 1 then target else under:Lerp(target, weight)
				end
			end
		end
	end
end

-- ─── Choosing clips ────────────────────────────────────────────────────────

local function isLocalRig(rig: Rig): boolean
	return rig.Model == player.Character
end

local function sneaking(rig: Rig, now: number): boolean
	if POLISH_ON and rig.Model:GetAttribute(STANCE_ATTRIBUTE) == "Crouch" then
		return true
	end
	if isLocalRig(rig) then
		return isBridging()
	end
	local times = rig.PlaceTimes
	local need = ANIM.BridgeCues
	return #times >= need and now - times[#times - need + 1] <= ANIM.BridgeWindow
end

-- A soft or hard landing by how fast he was falling. A stumble still playing carries the landing itself.
local function onLanded(rig: Rig)
	if rig.Layers.Death.Clip then
		return -- a dead body's fall is not a landing
	end
	local react = rig.Layers.React
	if react.Clip == "Tumble_Air" or react.Clip == "Void_Flail" then
		react.Target = 0
	elseif react.Clip and react.Target ~= 0 then
		return
	end
	if rig.Layers.Action.Clip == "Respawn_Pop" then
		return -- the spawn lift's short drop is part of the pop
	end
	if rig.PeakFall >= PACK.LandHardFall then
		play(rig, "Land_Hard")
	elseif rig.PeakFall >= PACK.LandSoftFall then
		play(rig, "Land_Soft")
	end
end

local function airClip(rig: Rig, dt: number, now: number, vy: number): string?
	local humanoid = rig.Humanoid
	local airborne: boolean
	local jumping = false
	if isLocalRig(rig) and humanoid then
		local state = humanoid:GetState()
		airborne = state == Enum.HumanoidStateType.Freefall
			or state == Enum.HumanoidStateType.Jumping
		-- This step runs before physics, so on a jump's first frame the velocity is still the old one.
		jumping = POLISH_ON and state == Enum.HumanoidStateType.Jumping
	else
		rig.AirTime = if math.abs(vy) > ANIM.AirVy then rig.AirTime + dt else 0
		airborne = rig.AirTime >= ANIM.AirSeconds
	end
	if not airborne then
		if PACK_ON and rig.InAir then
			onLanded(rig)
		end
		rig.InAir = false
		return nil
	end
	if not rig.InAir then
		rig.InAir = true
		rig.AirSince = now
		rig.AirClip = if jumping or vy > ANIM.JumpVy then JUMP_CLIP else FALL_CLIP
		rig.PeakFall = 0
	elseif now - rig.AirSince >= ANIM.FallDelay then
		rig.AirClip = FALL_CLIP
	end
	rig.PeakFall = math.max(rig.PeakFall, -vy)
	return rig.AirClip
end

-- Standing still in the hub with nothing in hand, he gets bored every so often.
local function chooseIdle(rig: Rig, now: number): string
	if
		not isLocalRig(rig)
		or player:GetAttribute("Mode") ~= nil
		or rig.Model:FindFirstChild("HeldItem")
	then
		rig.IdleSince = 0
		return "Idle"
	end
	local fidget = rig.Fidget
	if fidget then
		if rig.Layers.Base.Clip == fidget then
			return fidget
		end
		-- Its row's Next has already put Base back on Idle.
		rig.Fidget = nil
		rig.BaseWanted = "Idle"
		rig.IdleSince = 0
	end
	if rig.IdleSince == 0 then
		rig.IdleSince = now
		rig.IdleWait = random:NextNumber(PACK.IdleAfterMin, PACK.IdleAfterMax)
	end
	if now - rig.IdleSince < rig.IdleWait then
		return "Idle"
	end
	rig.Fidget = PACK.Idles[random:NextInteger(1, #PACK.Idles)]
	return rig.Fidget :: string
end

-- A loop clip's rate for this real speed, so the planted foot keeps up with the ground.
local function strideRate(clipId: string, speed: number): number
	return math.clamp(speed / ROWS[clipId].RefSpeed, ANIM.RateMin, ANIM.RateMax)
end

-- Picks the Base clip; returns the horizontal speed for the Hold weight and the cape.
local function updateBase(rig: Rig, root: BasePart, dt: number, now: number): number
	local v = root.AssemblyLinearVelocity
	local speed = Vector3.new(v.X, 0, v.Z).Magnitude
	local told = if rig.Preview then rig.Model:GetAttribute(PREVIEW_SPEED) else nil
	if type(told) == "number" then
		speed = told
	end
	local idle = rig.Model:GetAttribute("AnimIdle")
	local wanted: string
	local rate = 1
	local air = if type(idle) == "string" then nil else airClip(rig, dt, now, v.Y)
	if type(idle) == "string" and ROWS[idle] then
		wanted = idle
	elseif air then
		wanted = air
	elseif sneaking(rig, now) then
		if not POLISH_ON then
			wanted = "Sneak"
		elseif speed < ANIM.WalkThreshold then
			wanted = PACK.CrouchIdle
		else
			wanted = PACK.CrouchWalk
			rate = strideRate(wanted, speed)
		end
	elseif speed < ANIM.WalkThreshold then
		rig.Running = false
		wanted = if PACK_ON then chooseIdle(rig, now) else "Idle"
	elseif POLISH_ON and rig.Model:GetAttribute(STANCE_ATTRIBUTE) == "Sprint" then
		rig.Running = false
		wanted = PACK.SprintClip
		rate = strideRate(wanted, speed)
	else
		local runFrom = if rig.Running then ANIM.RunSpeed - ANIM.RunHysteresis else ANIM.RunSpeed
		rig.Running = speed >= runFrom
		wanted = if rig.Running then "Run" else "Walk"
		rate = math.clamp(speed / ANIM.WalkRefSpeed, ANIM.RateMin, ANIM.RateMax)
	end
	if PACK_ON then
		if wanted ~= "Idle" and wanted ~= rig.Fidget then
			rig.Fidget = nil
			rig.IdleSince = 0
		end
		local idleRow = if type(idle) == "string" then ROWS[idle] else nil
		rig.Keeper = idleRow ~= nil and idleRow.Keeper == true
		rig.Static = type(idle) == "string"
	end
	if wanted ~= rig.BaseWanted then
		rig.BaseWanted = wanted
		play(rig, wanted, rate)
	elseif not rig.BaseHeld then
		rig.Layers.Base.Rate = rate
	end
	return speed
end

local function updateHold(rig: Rig, speed: number)
	local layer = rig.Layers.Hold
	local held = rig.Model:FindFirstChild("HeldItem")
	local itemId = if held then held:GetAttribute("Item") else nil
	local item = if type(itemId) == "string" then (Items :: any)[itemId] else nil
	local clipId = if type(item) == "table" then ANIM.HoldByKind[item.Kind] else nil
	local bowInHand = type(item) == "table" and item.Kind == "Gun"
	if POLISH_ON and bowInHand then
		clipId = BOW.RestHold
	end
	if PACK_ON and type(item) == "table" and item.Kind == "Food" then
		rig.LastFood = itemId -- the last one is gone from his hand by the time its cue lands
	end
	if clipId then
		if layer.Clip ~= clipId or layer.Target == 0 then
			play(rig, clipId)
		end
	elseif layer.Clip then
		layer.Target = 0
	end
	rig.HoldScale = if speed >= ANIM.WalkThreshold
		then ANIM.HoldWeightMoving
		else ANIM.HoldWeightIdle
	local action = rig.Layers.Action
	if POLISH_ON then
		-- Drawn while the server says so, and the player's own while the player holds the button: the release's cue gets
		-- here first on this rig, and the attribute is still on its way back.
		local drawing = bowInHand
			and (
				if isLocalRig(rig)
					then isDrawing()
					else rig.Model:GetAttribute(BOW.DrawAttribute) == true
			)
		if drawing then
			if
				action.Clip ~= BOW_RELEASE_CLIP
				and (action.Clip ~= BOW_DRAW_CLIP or action.Target == 0)
			then
				play(rig, BOW_DRAW_CLIP, lengthOf(BOW_DRAW_CLIP) / BOW.FullDrawSeconds)
			end
		elseif action.Clip == BOW_DRAW_CLIP then
			action.Target = 0
		end
	elseif action.Clip == BOW_DRAW_CLIP and clipId ~= ANIM.HoldByKind.Gun then
		action.Target = 0
	elseif
		PACK_ON
		and clipId == ANIM.HoldByKind.Gun
		and (not action.Clip or action.Target == 0)
	then
		-- A bow in hand stays drawn, so every release starts from the pose the release expects.
		play(rig, BOW_DRAW_CLIP, lengthOf(BOW_DRAW_CLIP) / PACK.BowSelectSeconds)
	end
end

local function updateMining(rig: Rig)
	local action = rig.Layers.Action
	local mining = rig.Model:GetAttribute("AnimMining") == true
		or (isLocalRig(rig) and isBreaking())
	if mining then
		if not action.Clip or action.Target == 0 or (PACK_ON and action.Clip == BOW_DRAW_CLIP) then
			play(rig, MINE_CLIP)
		end
	elseif action.Clip == MINE_CLIP then
		action.Target = 0
	end
end

-- ─── Kit wear: what a rig wears (Slice 10) ─────────────────────────────────

local function wornModel(model: Model, name: string): Model?
	local child = model:FindFirstChild(name)
	return if child and child:IsA("Model") then child else nil
end

local function newWear(now: number): WearState
	return {
		Start = now,
		CapeModel = nil,
		Rows = {},
		Weights = {},
		Steps = {},
		HemAngle = KIT_CAPE.HemRestDeg,
		HemVelocity = 0,
		HemShown = KIT_CAPE.HemRestDeg,
		RateCredit = 0,
		RatePending = 0,
		CapeLive = false,
		HatModel = nil,
		Spins = {},
		SpinDeg = 0,
		Loops = {},
		MythicLive = false,
		OutfitModel = nil,
		OutfitParts = {},
		Culled = false,
		Fold = {},
		TryOnLift = 0,
	}
end

-- Decision 10: the cape's CapeRow motors in order, and each row's weight from its Part1's KitHinge (cape frame):
-- d_n = -Y, mid_n = (d_n + d_(n+1)) / 2 (the last: d + half the last gap), L = the last d + that gap,
-- w_n = (mid_n / L) ^ Exponent. The first row with no motor or no KitHinge ends the list, as it ends Wear's chain.
local function buildRows(wear: WearState, cape: Model?)
	if cape ~= wear.CapeModel then
		wear.HemAngle, wear.HemVelocity, wear.HemShown = KIT_CAPE.HemRestDeg, 0, KIT_CAPE.HemRestDeg
	end
	wear.CapeModel = cape
	table.clear(wear.Rows)
	table.clear(wear.Weights)
	table.clear(wear.Steps)
	if not cape then
		return
	end
	local depths: { number } = {}
	for index, rowName in ROW_NAMES do
		local row = cape:FindFirstChild(rowName)
		local found = if row then row:FindFirstChild(HINGE_NAMES[index]) else nil
		local motor = if found and found:IsA("Motor6D") then found else nil
		local part1 = if motor then motor.Part1 else nil
		local hinge = if part1 then part1:GetAttribute(KIT_ATTRIBUTES.Hinge) else nil
		if not motor or typeof(hinge) ~= "Vector3" then
			break
		end
		table.insert(wear.Rows, motor)
		table.insert(depths, -(hinge :: Vector3).Y)
	end
	local count = #depths
	if count == 0 then
		return
	end
	local tail = if count >= 2 then depths[count] - depths[count - 1] else 0
	local length = depths[count] + tail
	local previous = 0
	for index, depth in depths do
		local mid = if index < count then (depth + depths[index + 1]) / 2 else depth + tail / 2
		local weight = if length > 0 then math.clamp(mid / length, 0, 1) ^ KIT_CAPE.Exponent else 1
		wear.Weights[index] = weight
		wear.Steps[index] = weight - previous
		previous = weight
	end
end

-- A new cape, a motor that left, or a row that arrived after the last look.
local function rowsStale(wear: WearState, cape: Model?): boolean
	if cape ~= wear.CapeModel then
		return true
	elseif not cape then
		return false
	end
	local count = #wear.Rows
	if count > 0 and wear.Rows[count].Parent == nil then
		return true
	elseif count >= #ROW_NAMES then
		return false
	end
	local row = cape:FindFirstChild(ROW_NAMES[count + 1])
	return row ~= nil and row:FindFirstChild(HINGE_NAMES[count + 1]) ~= nil
end

-- The HatSpin motor Shared.Wear hangs on a hat's Spin part, with its axis (seat frame) and turn time.
local function spinMotor(hat: Model?): Motor6D?
	local part = if hat then hat:FindFirstChild(KIT_PARTS.Spin) else nil
	local found = if part then part:FindFirstChild(KIT_JOINTS.Spin) else nil
	return if found and found:IsA("Motor6D") then found else nil
end

local function buildSpins(wear: WearState, hat: Model?)
	for _, spin in wear.Spins do
		spin.Motor.Transform = IDENTITY
	end
	wear.HatModel = hat
	wear.SpinDeg = 0
	table.clear(wear.Spins)
	local motor = spinMotor(hat)
	local spin = if motor then motor.Part1 else nil
	local axis = if spin then spin:GetAttribute(KIT_ATTRIBUTES.SpinAxis) else nil
	local seconds = if spin then spin:GetAttribute(KIT_ATTRIBUTES.SpinSeconds) else nil
	if
		motor
		and typeof(axis) == "Vector3"
		and axis.Magnitude > 0
		and type(seconds) == "number"
		and seconds > 0
	then
		table.insert(wear.Spins, { Motor = motor, Axis = axis.Unit, Seconds = seconds })
	end
end

local function spinsStale(wear: WearState, hat: Model?): boolean
	if hat ~= wear.HatModel then
		return true
	end
	local spin = wear.Spins[1]
	if spin then
		return spin.Motor.Parent == nil
	end
	return spinMotor(hat) ~= nil
end

-- The rest look: each loop part's template Transparency and Size.
local function restLoops(wear: WearState)
	for _, loop in wear.Loops do
		for _, entry in loop.Parts do
			entry.Part.Transparency = entry.Transparency
			if loop.Scaled then
				entry.Part.Size = entry.Size
			end
		end
	end
end

-- Decision 11: a worn Model's Anim.KitMythic.Loops row by its KitKey, its parts by name. Each part's rest look is its
-- template part's Size and Transparency (the worn part's own only when the template lacks it), so a clone made
-- mid-pulse rests and scales from the approved art. A listed part the model lacks is skipped; the n-th listed part
-- runs (n - 1) * PhaseStep of a loop behind.
local function addLoop(wear: WearState, model: Model?)
	local key = if model then model:GetAttribute(KIT_ATTRIBUTES.Key) else nil
	local row: Config.KitMythicLoop? = if type(key) == "string" then KIT_MYTHIC.Loops[key] else nil
	if not model or not row or not (row.Seconds > 0) then
		return
	end
	local template = templateOf(key :: string)
	local parts: { LoopPart } = {}
	for index, partName in row.Parts do
		local found = model:FindFirstChild(partName)
		if found and found:IsA("BasePart") then
			local source = if template then template:FindFirstChild(partName) else nil
			local rest: BasePart = if source and source:IsA("BasePart") then source else found
			table.insert(parts, {
				Part = found,
				Size = rest.Size,
				Transparency = rest.Transparency,
				Phase = (index - 1) * row.PhaseStep,
			})
		end
	end
	local scaleMin = row.ScaleMin or 1
	local scaleMax = row.ScaleMax or 1
	table.insert(wear.Loops, {
		Model = model,
		Row = row,
		Parts = parts,
		Scaled = scaleMin ~= 1 or scaleMax ~= 1,
		ScaleMin = scaleMin,
		ScaleMax = scaleMax,
	})
end

-- Rebuilt from the worn hat and cape: the old parts get their rest look back first, so a base is never a pulse, and
-- the new parts start at theirs, so a clone copied mid-pulse that is not live at its first look shows the approved
-- art. A live rig pulses them again at its next update (the local rig and previews: this step, after the scan).
local function buildLoops(wear: WearState)
	restLoops(wear)
	table.clear(wear.Loops)
	addLoop(wear, wear.HatModel)
	addLoop(wear, wear.CapeModel)
	restLoops(wear)
end

-- A listed loop part that arrived after the last look.
local function loopsStale(wear: WearState): boolean
	for _, loop in wear.Loops do
		if #loop.Parts < #loop.Row.Parts then
			local present = 0
			for _, partName in loop.Row.Parts do
				local found = loop.Model:FindFirstChild(partName)
				if found and found:IsA("BasePart") then
					present += 1
				end
			end
			if present > #loop.Parts then
				return true
			end
		end
	end
	return false
end

local function restSpins(wear: WearState)
	for _, spin in wear.Spins do
		spin.Motor.Transform = IDENTITY
	end
	wear.SpinDeg = 0
end

local function uncullOutfit(wear: WearState)
	for _, part in wear.OutfitParts do
		part.LocalTransparencyModifier = 0
	end
	table.clear(wear.OutfitParts)
	local outfit = wear.OutfitModel
	if wear.Culled and outfit then
		outfit:SetAttribute(OUTFIT_CULLED, nil) -- drawn again: CharacterSkin takes the skin off its faces
	end
	wear.Culled = false
end

-- Decision 20: on a phone, another rig's Cosmetic_Outfit is not drawn beyond Anim.KitOutfit.PhoneCullStuds from the
-- camera. Never the local rig, nor a preview of it.
local function applyOutfitCull(rig: Rig, wear: WearState, distance: number)
	local outfit = if rig.Preview or isLocalRig(rig)
		then nil
		else wornModel(rig.Model, OUTFIT_MODEL)
	local cull = outfit ~= nil and wearPhone and distance > KIT_OUTFIT.PhoneCullStuds
	if outfit == wear.OutfitModel and cull == wear.Culled then
		return
	end
	uncullOutfit(wear)
	wear.OutfitModel = outfit
	if outfit and cull then
		for _, inst in outfit:GetDescendants() do
			if inst:IsA("BasePart") then
				inst.LocalTransparencyModifier = 1
				table.insert(wear.OutfitParts, inst)
			end
		end
		outfit:SetAttribute(OUTFIT_CULLED, true) -- not drawn: CharacterSkin paints the skin under it
	end
	wear.Culled = cull
end

-- Everything the wear changed on its parts, put back (a rig that leaves).
local function restWear(wear: WearState)
	restSpins(wear)
	restLoops(wear)
	uncullOutfit(wear)
end

-- How far the rig is from the camera and whether it is on screen, as the step judges other rigs. A preview outside
-- the Workspace (a ViewportFrame) is shown by its own camera: near and on screen.
local function wearView(rig: Rig): (number, boolean)
	local camera = workspace.CurrentCamera
	local root = rig.Root
	if not camera or not root then
		return math.huge, false
	elseif not rig.Model:IsDescendantOf(workspace) then
		return 0, true
	end
	local position = root.Position
	local point = camera:WorldToViewportPoint(position)
	local viewport = camera.ViewportSize
	local margin = ANIM.ScreenMarginPx
	local onScreen = point.Z > 0
		and point.X >= -margin
		and point.X <= viewport.X + margin
		and point.Y >= -margin
		and point.Y <= viewport.Y + margin
	return (position - camera.CFrame.Position).Magnitude, onScreen
end

-- The device answers, at most once a scan period for every rig together.
local function refreshWearFlags(now: number)
	if now >= wearFlagsAt then
		wearFlagsAt = now + ANIM.ScanSeconds
		wearPhone = isPhone()
		wearLowEnd = isLowEnd()
	end
end

-- Runs with scan, every Anim.ScanSeconds for every rig, on screen or off.
local function scanWear(rig: Rig, now: number)
	local wear = rig.Wear or newWear(now)
	rig.Wear = wear
	local model = rig.Model
	local cape = wornModel(model, CAPE_MODEL)
	local hat = wornModel(model, HAT_MODEL)
	local changed = cape ~= wear.CapeModel or hat ~= wear.HatModel
	if rowsStale(wear, cape) then
		buildRows(wear, cape)
	end
	if spinsStale(wear, hat) then
		buildSpins(wear, hat)
	end
	if changed or loopsStale(wear) then
		buildLoops(wear)
	end
	refreshWearFlags(now)
	local distance, onScreen = wearView(rig)
	local shown = onScreen and not rig.Paused
	wear.CapeLive = shown and distance <= KIT_CAPE.RangeStuds
	local range = mythicRangeOverride or KIT_MYTHIC.RangeStuds
	-- A range of 0 rests every moving part, a preview outside the Workspace (distance 0) included.
	local live = shown
		and range > 0
		and distance <= range
		and not (KIT_MYTHIC.PauseLowEnd and wearLowEnd)
	if wear.MythicLive and not live then
		restSpins(wear)
		restLoops(wear)
	end
	wear.MythicLive = live
	applyOutfitCull(rig, wear, distance)
end

-- ─── Procedural: cape and keeper head ──────────────────────────────────────

local function scan(rig: Rig, now: number)
	if now < rig.NextScan then
		return
	end
	rig.NextScan = now + ANIM.ScanSeconds
	local model = rig.Model
	local root = model:FindFirstChild("HumanoidRootPart")
	rig.Root = if root and root:IsA("BasePart") then root else nil
	if not rig.Root and rig.Preview then
		rig.Root = model.PrimaryPart
	end
	local torso = model:FindFirstChild("Torso")
	rig.Torso = if torso and torso:IsA("BasePart") then torso else nil
	rig.Humanoid = model:FindFirstChildOfClass("Humanoid")
	local cape = model:FindFirstChild(ANIM.CapeJointName, true)
	rig.Cape = if cape and cape:IsA("Motor6D") then cape else nil
	if rig.MotorCount < #JOINTS then
		local motors: { [string]: Motor6D } = {}
		local count = 0
		for _, joint in JOINTS do
			local motor = model:FindFirstChild(joint, true)
			if motor and motor:IsA("Motor6D") then
				motors[joint] = motor
				count += 1
			end
		end
		rig.Motors = motors
		rig.MotorCount = count
	end
	if KIT_ON then
		scanWear(rig, now)
	end
end

local function applyCape(rig: Rig, speed: number, dt: number)
	local cape = rig.Cape
	if not cape or not cape.Parent then
		return
	end
	local swing = math.min(speed / ANIM.CapeRefSpeed, 1) * ANIM.CapeSwingDeg
	local goal = ANIM.CapeBaseDeg + swing
	local extra = if rig.Preview then rig.Model:GetAttribute(PREVIEW_CAPE) else nil
	if type(extra) == "number" then
		goal += extra
	end
	local alpha = 1 - math.exp(-ANIM.CapeSmoothing * dt)
	rig.CapeAngle += (goal - rig.CapeAngle) * alpha
	-- Negative about X lifts the cape's lower edge away from the back (+Z).
	cape.Transform = CFrame.Angles(math.rad(-rig.CapeAngle), 0, 0)
end

-- ─── Kit wear: each step (Slice 10) ────────────────────────────────────────

-- HemRestDeg at a stand, HemWalkDeg at Character.WalkSpeed and HemRunDeg at a sprint (x Stance.SprintMult); linear
-- between and clamped.
local function hemDeg(speed: number): number
	local rest, walk, run = KIT_CAPE.HemRestDeg, KIT_CAPE.HemWalkDeg, KIT_CAPE.HemRunDeg
	if speed <= 0 then
		return rest
	elseif speed < HEM_WALK_SPEED then
		return rest + (walk - rest) * speed / HEM_WALK_SPEED
	elseif speed < HEM_RUN_SPEED then
		return walk + (run - walk) * (speed - HEM_WALK_SPEED) / (HEM_RUN_SPEED - HEM_WALK_SPEED)
	end
	return run
end

-- Decision 10's idle sway, at a stand in the hub and the dressing room (no Mode on the local player).
local function idleSway(wear: WearState, speed: number, now: number): number
	local on = if capeIdleOverride ~= nil
		then capeIdleOverride
		else player:GetAttribute(HUB_MODE_ATTRIBUTE) == nil
	if not on then
		return 0
	end
	local stand = math.max(0, 1 - speed / HEM_WALK_SPEED)
	return KIT_CAPE.IdleDeg * stand * math.sin(TWO_PI * (now - wear.Start) / KIT_CAPE.IdleSeconds)
end

-- The hem's damped spring toward goal over dt, in substeps of at most SPRING_MAX_STEP, each exact for a held goal.
local function stepHem(wear: WearState, goal: number, dt: number)
	if not HEM_SPRING_OK then
		wear.HemAngle, wear.HemVelocity = goal, 0
		return
	end
	local steps = math.max(1, math.ceil(dt / SPRING_MAX_STEP))
	local h = dt / steps
	local decay = math.exp(-HEM_DECAY * h)
	local cosine, sine = math.cos(HEM_DAMPED * h), math.sin(HEM_DAMPED * h)
	local offset, velocity = wear.HemAngle - goal, wear.HemVelocity
	for _ = 1, steps do
		local swing = (velocity + HEM_DECAY * offset) / HEM_DAMPED
		local pull = (HEM_DECAY * velocity + HEM_OMEGA ^ 2 * offset) / HEM_DAMPED
		local nextOffset = decay * (offset * cosine + swing * sine)
		velocity = decay * (velocity * cosine - pull * sine)
		offset = nextOffset
	end
	wear.HemAngle, wear.HemVelocity = goal + offset, velocity
end

-- Rows on the hem angle: CapeJoint at identity, row n turned by hem * (w_n - w_(n-1)) from the row above, so its
-- angle from the torso is hem * w_n. Held beyond Anim.KitCape.RangeStuds or off screen.
local function applyCapeRows(rig: Rig, wear: WearState, speed: number, dt: number, now: number)
	if not wear.CapeLive then
		return
	end
	if wearLowEnd then
		wear.RateCredit += KIT_CAPE.LowEndRate
		if wear.RateCredit < 1 then
			wear.RatePending = math.min(wear.RatePending + dt, ANIM.MaxStepSeconds)
			return
		end
		wear.RateCredit -= 1
		dt += wear.RatePending
		wear.RatePending = 0
	end
	local goal = hemDeg(speed) + idleSway(wear, speed, now)
	local extra = if rig.Preview then rig.Model:GetAttribute(PREVIEW_CAPE) else nil
	if type(extra) == "number" then
		goal += extra
	end
	stepHem(wear, goal, dt)
	local cape = rig.Cape
	if cape and cape.Parent then
		cape.Transform = IDENTITY
	end
	local hem = wear.HemAngle
	for index, motor in wear.Rows do
		-- Negative about X lifts the row's lower edge away from the back (+Z), as the rigid cape turns. A try-on's
		-- fold (R2-S10-FEEL) turns the same way on top, and is 0 at rest.
		motor.Transform =
			CFrame.Angles(-math.rad(hem * wear.Steps[index] + (wear.Fold[index] or 0)), 0, 0)
	end
	wear.HemShown = hem
end

-- Decision 11: the Prism Halo's turn, one every KitSpinSeconds about the seat-frame axis; a trying-on hat's lift
-- (R2-S10-FEEL) goes under it, 0 at rest.
local function applySpin(wear: WearState, now: number)
	for _, spin in wear.Spins do
		local angle = TWO_PI * ((now - wear.Start) % spin.Seconds) / spin.Seconds
		spin.Motor.Transform = CFrame.new(0, wear.TryOnLift, 0)
			* CFrame.fromAxisAngle(spin.Axis, angle)
		wear.SpinDeg = math.deg(angle)
	end
end

-- Decision 11: the n-th part's brightness b = 1/2 - 1/2 cos(2 pi (t / Seconds - phase)); Transparency is
-- DimTransparency * (1 - b), and a scaled row's Size is the template's times lerp(ScaleMin, ScaleMax, b).
local function applyLoops(wear: WearState, now: number)
	local t = now - wear.Start
	for _, loop in wear.Loops do
		local row = loop.Row
		local cycles = t / row.Seconds
		for _, entry in loop.Parts do
			local bright = 0.5 - 0.5 * math.cos(TWO_PI * (cycles - entry.Phase))
			entry.Part.Transparency = row.DimTransparency * (1 - bright)
			if loop.Scaled then
				entry.Part.Size = entry.Size
					* (loop.ScaleMin + (loop.ScaleMax - loop.ScaleMin) * bright)
			end
		end
	end
end

-- ─── Try-on motions (R2-S10-FEEL) ──────────────────────────────────────────

local function eased(row: any, alpha: number): number
	return TweenService:GetValue(math.clamp(alpha, 0, 1), row.Style, row.Direction)
end

-- The cape's rows at the hem last shown plus their folds, for the frames applyCapeRows does not turn them.
local function writeRows(wear: WearState)
	for index, motor in wear.Rows do
		motor.Transform = CFrame.Angles(
			-math.rad(wear.HemShown * wear.Steps[index] + (wear.Fold[index] or 0)),
			0,
			0
		)
	end
end

-- One frame of a try-on, before applyWear: lifts on the swapped motors, a hat's HatSpin, a cape's folds. The last
-- frame writes them all at rest once and ends it; a piece that left (Parent nil) ends it with nothing to write.
local function applyTryOn(rig: Rig, now: number)
	local state = rig.TryOn
	local wear = rig.Wear
	if not state or not state.Active or not wear then
		return
	end
	if state.Model.Parent == nil then
		state.Active = false
		wear.TryOnLift = 0
		table.clear(wear.Fold)
		return
	end
	local elapsed = now - state.Start
	local done = elapsed >= state.Total
	state.Elapsed = if done then state.Total else elapsed
	local hatLift = 0
	for _, lift in state.Lifts do
		local studs = if done
			then 0
			else lift.Studs * (1 - eased(
				lift.Motion,
				(elapsed - lift.Delay) / lift.Motion.Duration
			))
		state.LiftNow[lift.Name] = studs
		hatLift = studs
		if lift.Motor.Parent then
			lift.Motor.Transform = if studs == 0 then IDENTITY else CFrame.new(0, studs, 0)
		end
	end
	if state.Slot == "Head" then
		wear.TryOnLift = hatLift
		local spin = state.Spin
		if spin and spin.Parent and not wear.MythicLive then
			spin.Transform = if hatLift == 0 then IDENTITY else CFrame.new(0, hatLift, 0)
		end
	elseif state.Slot == "Cape" then
		local cape = TRY_ON.Cape
		for index = 1, state.Rows do
			local alpha = (elapsed - (index - 1) * cape.RowGapSeconds) / cape.Motion.Duration
			wear.Fold[index] = if done
				then 0
				else cape.FoldDegrees * (1 - eased(cape.Motion, alpha))
		end
		writeRows(wear)
	end
	if done then
		state.Active = false
		wear.TryOnLift = 0
		table.clear(wear.Fold)
	end
end

-- The cape after the clips: hinged rows when it has them, else the rigid cape exactly as before; then the Mythic parts.
local function applyWear(rig: Rig, speed: number, dt: number, now: number)
	local wear = rig.Wear
	if wear and #wear.Rows > 0 then
		applyCapeRows(rig, wear, speed, dt, now)
	else
		applyCape(rig, speed, dt)
	end
	if wear and wear.MythicLive then
		applySpin(wear, now)
		applyLoops(wear, now)
	end
end

local function applyLookAt(rig: Rig, dt: number)
	local target = rig.LookTarget or rig.AutoLook
	local torso = rig.Torso
	local goal = 0
	if target and torso then
		local position = if typeof(target) == "Vector3" then target else target.Position
		local flat = torso.CFrame:PointToObjectSpace(position)
		if Vector3.new(flat.X, 0, flat.Z).Magnitude > 0.01 then
			local limit = math.rad(ANIM.LookAtMaxDeg)
			goal = math.clamp(math.atan2(-flat.X, -flat.Z), -limit, limit)
		end
	end
	rig.LookYaw += (goal - rig.LookYaw) * (1 - math.exp(-ANIM.LookAtSmoothing * dt))
	if math.abs(rig.LookYaw) > 0.001 then
		rig.Pose.Neck = CFrame.Angles(0, rig.LookYaw, 0) * rig.Pose.Neck
	end
end

-- ─── The voxel pack, per rig ───────────────────────────────────────────────

local function nearestHead(rig: Rig): BasePart?
	local torso = rig.Torso
	if not torso then
		return nil
	end
	local best: BasePart? = nil
	local bestDistance = PACK.KeeperLookDistance
	for _, other in Players:GetPlayers() do
		local head = if other.Character then other.Character:FindFirstChild("Head") else nil
		if head and head:IsA("BasePart") then
			local distance = (head.Position - torso.Position).Magnitude
			if distance < bestDistance then
				best, bestDistance = head, distance
			end
		end
	end
	return best
end

-- Runs only while the rig updates, so a keeper off screen or far away costs nothing here.
local function updateKeeper(rig: Rig, now: number)
	if rig.KeeperNear and rig.GreetStage < 2 and now >= rig.NextGreet then
		local action = rig.Layers.Action
		if not action.Clip or action.Target == 0 then
			play(rig, if rig.GreetStage == 0 then PACK.KeeperWave else PACK.KeeperBeckon)
			rig.GreetStage += 1
			rig.NextGreet = now + PACK.KeeperGreetGapSeconds
		end
	end
	if now >= rig.NextLook then
		rig.NextLook = now + PACK.KeeperLookSeconds
		rig.AutoLook = nearestHead(rig)
	end
end

local function updateCelebrate(rig: Rig, speed: number, now: number)
	local clip = rig.Celebrate
	if not clip then
		return
	end
	local action = rig.Layers.Action
	if now >= rig.CelebrateUntil then
		rig.Celebrate = nil
		if action.Clip == clip then
			action.Target = 0
		end
	elseif speed < ANIM.WalkThreshold and (action.Clip ~= clip or action.Target == 0) then
		play(rig, clip)
	end
end

-- Anything on the Action layer but a drawn bow, which is a stance rather than something he is doing.
local function isActing(rig: Rig): boolean
	local action = rig.Layers.Action
	return action.Clip ~= nil and action.Target ~= 0 and action.Clip ~= BOW_DRAW_CLIP
end

local function updatePack(rig: Rig, root: BasePart, speed: number, now: number)
	if rig.Layers.Death.Clip then
		return -- Death is above every other layer, so nothing here would show
	end
	-- A clip that owns the legs lets go when he moves, or his feet slide.
	for _, name in MOVE_LAYERS do
		local layer = rig.Layers[name]
		local row = if layer.Clip then ROWS[layer.Clip] else nil
		if
			row
			and row.StopOnMove
			and layer.Target ~= 0
			and speed >= ANIM.WalkThreshold
			and layer.Time >= (row.MoveGrace or 0)
		then
			layer.Target = 0
		end
	end
	local react = rig.Layers.React
	-- React is above Action: a landing or a stumble must not hide a swing he starts during it.
	local reactRow = if react.Clip then ROWS[react.Clip] else nil
	if reactRow and reactRow.YieldsToAction and react.Target ~= 0 and isActing(rig) then
		react.Target = 0
	end
	local hitAt = rig.HitAt
	if hitAt then
		if now - hitAt > PACK.TumbleWindowSeconds then
			rig.HitAt = nil
		elseif rig.InAir and now - rig.AirSince >= PACK.TumbleAirSeconds then
			rig.HitAt = nil
			play(rig, "Tumble_Air")
		end
	end
	if
		root.AssemblyLinearVelocity.Y <= -PACK.VoidFallSpeed
		and react.Clip ~= "Void_Flail"
		and now >= rig.NextVoidCheck
	then
		rig.NextVoidCheck = now + PACK.VoidCheckSeconds
		voidParams.FilterDescendantsInstances = { rig.Model }
		local down = Vector3.new(0, -PACK.VoidFloorDepth, 0)
		if not workspace:Raycast(root.Position, down, voidParams) then
			play(rig, "Void_Flail")
		end
	end
	updateCelebrate(rig, speed, now)
	if rig.Keeper then
		updateKeeper(rig, now)
	end
end

-- ─── The lean ──────────────────────────────────────────────────────────────

-- A clip on Action or React that owns the root, such as a dance, is a whole-body pose with no room for a lean.
local function clipOwnsRoot(layer: Layer): boolean
	local clipId = layer.Clip
	return clipId ~= nil
		and layer.Target ~= 0
		and maskOf(clipId)[ROOT_JOINT] == true
		and not ROWS[clipId].RootAdd
end

-- Into acceleration and into a turn, smoothed, on the root after the clips. Velocity and yaw are read a little
-- apart, because another rig's arrive in steps and one frame's difference between them is noise.
local function applyLean(rig: Rig, root: BasePart, speed: number, dt: number)
	if rig.Layers.Death.Clip then
		rig.LeanPitch, rig.LeanRoll, rig.LeanGoalPitch, rig.LeanGoalRoll = 0, 0, 0, 0
		return
	end
	rig.LeanClock += dt
	if rig.LeanClock >= POLISH.LeanSampleSeconds then
		local elapsed = rig.LeanClock
		rig.LeanClock = 0
		local look = root.CFrame.LookVector
		local yaw = math.atan2(-look.X, -look.Z)
		local v = root.AssemblyLinearVelocity
		local flat = Vector3.new(v.X, 0, v.Z)
		-- Turning left is a positive yaw and rolls his top to his left; speeding up tips it forward.
		local turn = (yaw - rig.LeanYaw + math.pi) % TWO_PI - math.pi
		local ahead = (flat - rig.LeanVelocity):Dot(look) / elapsed
		rig.LeanYaw, rig.LeanVelocity = yaw, flat
		if rig.FullRate then
			rig.LeanGoalPitch = -ahead * LEAN_PER_ACCEL
			rig.LeanGoalRoll = turn / elapsed * speed * LEAN_PER_ACCEL
			local size = math.sqrt(rig.LeanGoalPitch ^ 2 + rig.LeanGoalRoll ^ 2)
			if size > LEAN_MAX then
				rig.LeanGoalPitch *= LEAN_MAX / size
				rig.LeanGoalRoll *= LEAN_MAX / size
			end
		else
			rig.LeanGoalPitch, rig.LeanGoalRoll = 0, 0
		end
	end
	-- Crouched, the clips' own tilt is the whole pose: the lean eases out and stays out.
	local free = not crouchPose(rig)
		and not clipOwnsRoot(rig.Layers.Action)
		and not clipOwnsRoot(rig.Layers.React)
	local alpha = 1 - math.exp(-POLISH.LeanSmoothing * dt)
	rig.LeanPitch += ((if free then rig.LeanGoalPitch else 0) - rig.LeanPitch) * alpha
	rig.LeanRoll += ((if free then rig.LeanGoalRoll else 0) - rig.LeanRoll) * alpha
	rig.Pose[ROOT_JOINT] = rig.Pose[ROOT_JOINT] * CFrame.Angles(rig.LeanPitch, 0, rig.LeanRoll)
end

-- ─── Per-rig update ────────────────────────────────────────────────────────

local function updateRig(rig: Rig, now: number)
	rig.UpdatedAt = now
	local dt = rig.Pending
	rig.Pending = 0
	local root = rig.Root
	if not root then
		return
	end
	local speed = updateBase(rig, root, dt, now)
	if not rig.Preview then
		updateHold(rig, speed)
		updateMining(rig)
		if PACK_ON then
			updatePack(rig, root, speed, now)
		end
	end
	for _, name in ANIM.Layers do
		advance(rig, rig.Layers[name], dt)
	end
	if POLISH_ON and not useOldCompose then
		composeLayered(rig)
		if not rig.Preview and not rig.Static then
			applyLean(rig, root, speed, dt)
		end
	else
		compose(rig)
	end
	applyLookAt(rig, dt)
	for joint, motor in rig.Motors do
		motor.Transform = rig.Pose[joint]
	end
	if KIT_ON then
		applyTryOn(rig, now)
		applyWear(rig, speed, dt, now)
	else
		applyCape(rig, speed, dt)
	end
end

-- ─── Tracking and cues ─────────────────────────────────────────────────────

local function newRig(model: Model, preview: boolean): Rig
	local layers: { [string]: Layer } = {}
	for _, name in ANIM.Layers do
		layers[name] = newLayer(name)
	end
	return {
		Model = model,
		Preview = preview,
		Layers = layers,
		Pose = {},
		Motors = {},
		MotorCount = 0,
		Root = nil,
		Torso = nil,
		Humanoid = nil,
		Cape = nil,
		CapeAngle = ANIM.CapeBaseDeg,
		NextScan = 0,
		Pending = 0,
		Distance = 0,
		BaseWanted = nil,
		Running = false,
		AirTime = 0,
		InAir = false,
		AirSince = 0,
		AirClip = FALL_CLIP,
		HoldScale = 1,
		PlaceTimes = {},
		LocalPlayed = {},
		LookTarget = nil,
		LookYaw = 0,
		Connection = nil,
		Paused = false,
		SwingAt = 0,
		Combo = 0,
		ComboAt = 0,
		PlaceTurn = 0,
		LastFood = nil,
		PeakFall = 0,
		HitAt = nil,
		NextVoidCheck = 0,
		IdleSince = 0,
		IdleWait = 0,
		Fidget = nil,
		Celebrate = nil,
		CelebrateUntil = 0,
		Keeper = false,
		KeeperNear = false,
		GreetStage = 0,
		NextGreet = 0,
		NextLook = 0,
		AutoLook = nil,
		FullRate = true,
		Static = false,
		BaseHeld = false,
		LeanPitch = 0,
		LeanRoll = 0,
		LeanGoalPitch = 0,
		LeanGoalRoll = 0,
		LeanClock = 0,
		LeanYaw = 0,
		LeanVelocity = Vector3.zero,
		Wear = nil,
		TryOn = nil,
	}
end

-- What a rig plays for a cue with the pack on, or nil when the clip should wait. The swing an attack makes
-- always reaches the server (Interact); only a clip restarted before its hit frame would never show a hit.
local function packClip(rig: Rig, clipId: string, now: number): string?
	if clipId == "Swing" then
		if now - rig.SwingAt < PACK.SwingMinPlaySeconds then
			return nil
		end
		rig.SwingAt = now
		local held = rig.Model:FindFirstChild("HeldItem")
		local itemId = if held then held:GetAttribute("Item") else nil
		local item = if type(itemId) == "string" then (Items :: any)[itemId] else nil
		if type(item) == "table" and item.Kind == "Tool" then
			return PACK.ToolSwing
		end
		if type(item) ~= "table" or not PACK.ComboKinds[item.Kind] then
			return PACK.HeavySwing
		end
		if now - rig.ComboAt > PACK.ComboResetSeconds then
			rig.Combo = 0
		end
		rig.ComboAt = now
		rig.Combo = rig.Combo % #PACK.Combo + 1
		return PACK.Combo[rig.Combo]
	elseif clipId == "BlockPlace" then
		rig.PlaceTurn = rig.PlaceTurn % #PACK.Place + 1
		return PACK.Place[rig.PlaceTurn]
	elseif clipId == "Eat" then
		local held = rig.Model:FindFirstChild("HeldItem")
		local itemId = if held then held:GetAttribute("Item") else rig.LastFood
		return if type(itemId) == "string" and PACK.EatByItem[itemId]
			then PACK.EatByItem[itemId]
			else PACK.EatDefault
	elseif clipId == "BowRelease" then
		return PACK.BowRelease
	end
	return clipId
end

-- A rig's end of a match, for as long as the end screen. The same kind of end already showing stays as it
-- is: the local player's title and the server's cue both land here, and neither should change his dance.
local function celebrate(rig: Rig, clip: string, now: number)
	local current = rig.Celebrate
	if current and now < rig.CelebrateUntil and (current == PACK.Slump) == (clip == PACK.Slump) then
		return
	end
	rig.Celebrate = clip
	rig.CelebrateUntil = now + PACK.CelebrateSeconds
	play(rig, clip)
end

local function playCue(rig: Rig, clipId: string)
	if not PACK_ON then
		play(rig, clipId)
		return
	end
	local now = os.clock()
	if PACK.EndClips[clipId] then
		celebrate(rig, clipId, now)
		return
	end
	if clipId == "HitFlinch" or clipId == "Stumble_Back" then
		rig.HitAt = now
	end
	-- Stumble_Back owns both arms for longer than the time between hits. A blow landing while he is acting
	-- takes the old flinch, which moves only RootJoint and Neck, so the swing stays in sight. CharacterSkin
	-- tints from the cue itself, so the tint is the same either way.
	if clipId == "Stumble_Back" and isActing(rig) then
		clipId = "HitFlinch"
	end
	local chosen = packClip(rig, clipId, now)
	if chosen then
		play(rig, chosen)
	end
end

-- `fn` hears every cue on every rig, on screen or off. Nothing listens with Polish off.
local cueListeners: { (Model, string) -> () } = {}

function AnimationPlayer.OnCue(fn: (Model, string) -> ())
	table.insert(cueListeners, fn)
end

local function onCue(rig: Rig)
	local value = rig.Model:GetAttribute("AnimCue")
	if type(value) ~= "number" then
		return
	end
	local clipId = ANIM.Clips[value % ANIM.CueEncodeBase]
	if not clipId then
		return
	end
	for _, listener in cueListeners do
		listener(rig.Model, clipId)
	end
	local now = os.clock()
	if clipId == "BlockPlace" then
		table.insert(rig.PlaceTimes, now)
		if #rig.PlaceTimes > ANIM.BridgeCues then
			table.remove(rig.PlaceTimes, 1)
		end
	end
	local predicted = rig.LocalPlayed[clipId]
	if predicted and now - predicted < ANIM.LocalCueWindow then
		return
	end
	playCue(rig, clipId)
end

local function track(model: Instance)
	if not model:IsA("Model") or rigs[model] or not model:IsDescendantOf(workspace) then
		return
	end
	local rig = newRig(model, false)
	rigs[model] = rig
	rig.Connection = model:GetAttributeChangedSignal("AnimCue"):Connect(function()
		onCue(rig)
	end)
	local value = if PACK_ON then model:GetAttribute("AnimCue") else nil
	if type(value) == "number" and ANIM.Clips[value % ANIM.CueEncodeBase] == "Respawn_Pop" then
		onCue(rig) -- a character can reach this client with its spawn cue already set
	end
end

local function untrack(model: Instance)
	local rig = if model:IsA("Model") then rigs[model] else nil
	if rig then
		if rig.Connection then
			rig.Connection:Disconnect()
		end
		if rig.Wear then
			restWear(rig.Wear)
		end
		rigs[rig.Model] = nil
	end
end

local function onLocalAction(clipId: string)
	local rig = player.Character and rigs[player.Character]
	if rig then
		rig.LocalPlayed[clipId] = os.clock()
		playCue(rig, clipId)
	end
end

-- ─── The step ──────────────────────────────────────────────────────────────

local function step(dt: number)
	local started = os.clock()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local cameraPos = camera.CFrame.Position
	local viewport = camera.ViewportSize
	local margin = ANIM.ScreenMarginPx
	table.clear(visible)
	for _, rig in rigs do
		rig.Pending = math.min(rig.Pending + dt, ANIM.MaxStepSeconds)
		scan(rig, started)
		local root = rig.Root
		if root then
			if rig.Preview or isLocalRig(rig) then
				if not rig.Paused then
					updateRig(rig, started)
				end
			else
				local distance = (root.Position - cameraPos).Magnitude
				local point = camera:WorldToViewportPoint(root.Position)
				local onScreen = point.Z > 0
					and point.X >= -margin
					and point.X <= viewport.X + margin
					and point.Y >= -margin
					and point.Y <= viewport.Y + margin
				if onScreen and distance <= ANIM.ReducedRateDistance then
					rig.Distance = distance
					table.insert(visible, rig)
				end
			end
		end
	end
	table.sort(visible, function(a: Rig, b: Rig): boolean
		return a.Distance < b.Distance
	end)
	local reducedGap = 1 / ANIM.ReducedRateHz
	for i, rig in visible do
		local full = i <= ANIM.MaxFullRateRigs and rig.Distance <= ANIM.FullRateDistance
		rig.FullRate = full
		if full or rig.Pending >= reducedGap then
			updateRig(rig, started)
		end
	end
	local finished = os.clock()
	statTotal += finished - started
	statSteps += 1
	if finished - statStart >= ANIM.StatsWindowSeconds then
		statMs = statTotal / statSteps * 1000
		statTotal, statSteps, statStart = 0, 0, finished
	end
end

-- ─── API ───────────────────────────────────────────────────────────────────

-- What a rig's base layer is playing, how far in, and when the rig last stepped. A rig off screen does not step.
function AnimationPlayer.BaseClip(model: Model): (string?, number?, number)
	local rig = rigs[model]
	if not rig then
		return nil, nil, 0
	end
	local base = rig.Layers.Base
	return base.Clip, base.Time, rig.UpdatedAt
end

-- Plays Idle on a local clone in the Locker preview until it is destroyed.
function AnimationPlayer.AttachPreview(model: Model)
	if rigs[model] then
		return
	end
	model:SetAttribute("AnimIdle", "Idle")
	local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if root and root:IsA("BasePart") then
		root.Anchored = true
	end
	rigs[model] = newRig(model, true)
	model.Destroying:Once(function()
		untrack(model)
	end)
end

-- Turns a rig's head toward `target` (nil returns it). Client only, Neck yaw only.
function AnimationPlayer.LookAt(model: Model, target: (Vector3 | BasePart)?)
	local rig = rigs[model]
	if rig then
		rig.LookTarget = target
	end
end

local function noop() end

-- The row a Play uses: Config's own, untouched, or one made here that follows its caller.
local function publicRow(clipName: string, clip: Clip, options: PlayOptions?): { [string]: any }
	local row = ROWS[clipName]
	if row and not row.Public then
		return row
	end
	local opts: PlayOptions = options or {}
	local fade = Theme.Voxel3D.ClipFadeSeconds
	local made = row
		or {
			Public = true,
			FadeIn = fade,
			FadeOut = fade,
			Mask = JOINTS,
			Layer = "Action",
			Loop = false,
		}
	made.Layer = if opts.Layer and table.find(ANIM.Layers, opts.Layer) then opts.Layer else "Action"
	if opts.Loop ~= nil then
		made.Loop = opts.Loop
	else
		made.Loop = clip.Loop == true
	end
	ROWS[clipName] = made
	return made
end

-- Plays a clip on a rig, on any layer. Stopping fades it out, if it is still the one playing.
function AnimationPlayer.Play(model: Model, clipName: string, options: PlayOptions?): () -> ()
	local clip = CLIPS[clipName]
	if not clip then
		if not missingClips[clipName] then
			missingClips[clipName] = true
			warn("[AnimationPlayer] no clip " .. clipName)
		end
		return noop
	end
	if not rigs[model] then
		AnimationPlayer.AttachPreview(model)
	end
	local rig = rigs[model]
	local row = publicRow(clipName, clip, options)
	play(rig, clipName)
	local stopped = false
	return function()
		if stopped then
			return
		end
		stopped = true
		local layer = rig.Layers[row.Layer]
		if layer.Clip == clipName then
			layer.Target = 0
		end
	end
end

-- A paused preview rig holds its pose and costs nothing (Icon3D's budget).
function AnimationPlayer.SetPaused(model: Model, paused: boolean)
	local rig = rigs[model]
	if rig then
		rig.Paused = paused
	end
end

-- The local rig's end of a match: a dance for a win, a slump otherwise, for as long as the end screen.
function AnimationPlayer.Celebrate(won: boolean)
	local rig = if player.Character then rigs[player.Character] else nil
	if PACK_ON and rig then
		local clip = if won then PACK.Dances[random:NextInteger(1, #PACK.Dances)] else PACK.Slump
		celebrate(rig, clip, os.clock())
	end
end

-- The local rig turns to face `facing` and dives. The returned function lets go if he does not leave.
function AnimationPlayer.PortalDive(facing: BasePart?): () -> ()
	local rig = if player.Character then rigs[player.Character] else nil
	if not PACK_ON or not rig then
		return noop
	end
	local root = rig.Root
	if root and facing then
		local from = root.Position
		local target = Vector3.new(facing.Position.X, from.Y, facing.Position.Z)
		if (target - from).Magnitude > 0.1 then
			root.CFrame = CFrame.lookAt(from, target)
		end
	end
	play(rig, PACK.PortalDive)
	return function()
		local action = rig.Layers.Action
		if action.Clip == PACK.PortalDive then
			action.Target = 0
		end
	end
end

-- A player is at this keeper's prompt: a wave, then a beckon if he stays and has not opened it.
function AnimationPlayer.KeeperNear(model: Model, near: boolean)
	local rig = rigs[model]
	if PACK_ON and rig then
		rig.KeeperNear = near
		if not near then
			rig.GreetStage = 0 -- NextGreet stands, so coming straight back is not a second wave
		end
	end
end

-- The keeper's answer to a purchase: a nod, or a shrug.
function AnimationPlayer.KeeperAnswer(model: Model, pleased: boolean)
	local rig = rigs[model]
	if PACK_ON and rig then
		play(rig, if pleased then PACK.KeeperNod else PACK.KeeperShrug)
	end
end

-- Stops a layer's clock with the pose still written every step: a look at one frame. Studio only. A paused
-- rig would not do it: a world rig's joints do not hold a Transform nobody writes.
function AnimationPlayer.DebugHold(model: Model, layerName: string, hold: boolean)
	local rig = rigs[model]
	if rig and playLog then
		rig.Layers[layerName].Rate = if hold then 0 else 1
		if layerName == "Base" then
			rig.BaseHeld = hold
		end
	end
end

-- Runs every rig through the old compose from here on. Studio only: what the checks' control fails against.
function AnimationPlayer.DebugOldCompose(old: boolean)
	useOldCompose = old and playLog ~= nil
end

-- What this Base and this Action, at these times, give each joint through either compose. Studio only.
function AnimationPlayer.DebugCompose(
	baseClip: string,
	baseTime: number,
	actionClip: string?,
	actionTime: number,
	old: boolean
): { [string]: CFrame }
	local rig = newRig(Instance.new("Model"), true)
	rig.Layers.Base.Clip, rig.Layers.Base.Time, rig.Layers.Base.Weight = baseClip, baseTime, 1
	if actionClip then
		rig.Layers.Action.Clip, rig.Layers.Action.Time, rig.Layers.Action.Weight =
			actionClip, actionTime, 1
	end
	if old then
		compose(rig)
	else
		composeLayered(rig)
	end
	return rig.Pose
end

-- Training's clip viewer, Studio only: any clip by name on this rig, on every joint and over whatever he is doing.
-- It plays under its own name, so a clip's real row and its place in the game are left alone.
function AnimationPlayer.DebugViewClip(model: Model, clipName: string): () -> ()
	local clip = CLIPS[clipName]
	local rig = rigs[model]
	if not clip or not rig or not playLog then
		return noop
	end
	local viewName = "View_" .. clipName
	if not CLIPS[viewName] then
		CLIPS[viewName] = clip
		ROWS[viewName] = {
			Public = true,
			FadeIn = Theme.Voxel3D.ClipFadeSeconds,
			FadeOut = Theme.Voxel3D.ClipFadeSeconds,
			Mask = JOINTS,
			Layer = "React",
			Loop = clip.Loop == true,
		}
	end
	play(rig, viewName)
	return function()
		local layer = rig.Layers.React
		if layer.Clip == viewName then
			layer.Target = 0
		end
	end
end

-- Every clip started since the last call that cleared it. Studio only.
function AnimationPlayer.DebugLog(clear: boolean?): { { Rig: string, Clip: string, At: number } }
	local log = playLog or {}
	local out = table.clone(log)
	if clear then
		table.clear(log)
	end
	return out
end

function AnimationPlayer.DebugState(): { [string]: any }
	local out: { [string]: any } = {}
	for model, rig in rigs do
		-- A Locker preview is a clone with the player's name: keep it apart.
		out[if rig.Preview then "Preview_" .. model.Name else model.Name] = {
			base = rig.Layers.Base.Clip,
			hold = rig.Layers.Hold.Clip,
			action = rig.Layers.Action.Clip,
			react = rig.Layers.React.Clip,
			death = rig.Layers.Death.Clip,
			paused = rig.Paused,
			baseTime = rig.Layers.Base.Time,
			actionTime = rig.Layers.Action.Time,
			reactTime = rig.Layers.React.Time,
			baseRate = rig.Layers.Base.Rate,
			leanPitch = math.deg(rig.LeanPitch),
			leanRoll = math.deg(rig.LeanRoll),
		}
	end
	return { rigs = out, ms = statMs, count = #visible, dataVersion = AnimationData.Version }
end

-- A rig's kit wear (Slice 10), for the probe: the hem spring's angle, each row's angle from the torso (hem * w_n, as
-- last turned), the weights, the spin's angle, each loop part's Transparency and size ratio, and whether its outfit is
-- culled. Nil for a rig not seen yet, or with Theme.KitArt off.
function AnimationPlayer.DebugWear(model: Model): { [string]: any }?
	local rig = rigs[model]
	local wear = if rig then rig.Wear else nil
	if not wear then
		return nil
	end
	local rowAngles: { number } = {}
	for index, weight in wear.Weights do
		rowAngles[index] = wear.HemShown * weight
	end
	local loops: { [string]: { transparency: number, sizeRatio: number } } = {}
	for _, loop in wear.Loops do
		for _, entry in loop.Parts do
			local base = entry.Size.Magnitude
			loops[entry.Part.Name] = {
				transparency = entry.Part.Transparency,
				sizeRatio = if base > 0 then entry.Part.Size.Magnitude / base else 1,
			}
		end
	end
	return {
		hem = wear.HemAngle,
		rows = #wear.Rows,
		rowAngles = rowAngles,
		weights = table.clone(wear.Weights),
		spinDeg = wear.SpinDeg,
		loops = loops,
		cull = wear.Culled,
		capeLive = wear.CapeLive,
		mythicLive = wear.MythicLive,
	}
end

-- R2-S10-FEEL: starts slot's try-on motion on a preview rig (the dressing room's clone). False, with nothing changed,
-- for any other rig, with Theme.KitArt off, with no kit piece worn there, or for a cape with no hinged rows. A try-on
-- still moving lands at rest first. Never a joint the rig, the cape or the kit wear already uses (WearFeel's JointName,
-- checked by Shared.WardrobeRules.ValidateRows), and Shared.Wear.Worn counts no such motor.
function AnimationPlayer.TryOn(model: Model, slot: string): boolean
	local rig = rigs[model]
	local wornName = TRY_ON_WORN[slot]
	if not KIT_ON or not rig or not rig.Preview or not wornName then
		return false
	end
	local worn = wornModel(model, wornName)
	if not worn or type(worn:GetAttribute(KIT_ATTRIBUTES.Key)) ~= "string" then
		return false
	end
	local now = os.clock()
	rig.NextScan = 0
	scan(rig, now)
	local wear = rig.Wear
	if not wear or (slot == "Cape" and (wear.CapeModel ~= worn or #wear.Rows == 0)) then
		return false
	end
	local previous = rig.TryOn
	if previous and previous.Active then
		previous.Start = now - previous.Total
		applyTryOn(rig, now)
	end
	local state: TryOnState = {
		Slot = slot,
		Model = worn,
		Start = now,
		Total = 0,
		Active = true,
		Elapsed = 0,
		Lifts = {},
		LiftNow = {},
		Limbs = {},
		Spin = nil,
		Rows = 0,
		Count = (if previous then previous.Count else 0) + 1,
	}
	if slot == "Cape" then
		local cape = TRY_ON.Cape
		state.Rows = #wear.Rows
		state.Total = (state.Rows - 1) * cape.RowGapSeconds + cape.Motion.Duration
	else
		local row: any = if slot == "Head" then TRY_ON.Hat else TRY_ON.Outfit
		local lastDelay = 0
		-- Each weld from a rig part (the head, or the outfit's limbs) to a piece becomes a motor at the same frame,
		-- parented before the weld goes, so the piece never hangs free. A hat's Spin keeps its HatSpin.
		for _, inst in worn:GetDescendants() do
			local part0 = if inst:IsA("WeldConstraint") then inst.Part0 else nil
			local part1 = if inst:IsA("WeldConstraint") then inst.Part1 else nil
			if
				part0
				and part1
				and part1:IsDescendantOf(worn)
				and not part0:IsDescendantOf(worn)
				and part0:IsDescendantOf(model)
			then
				local motor = Instance.new("Motor6D")
				motor.Name = TRY_ON.JointName
				motor.Part0 = part0
				motor.Part1 = part1
				motor.C0 = IDENTITY
				motor.C1 = part1.CFrame:ToObjectSpace(part0.CFrame)
				motor.Parent = part1
				inst:Destroy()
				local order = if row.Order then row.Order[part0.Name] or 0 else 0
				local delay = order * (row.GapSeconds or 0)
				lastDelay = math.max(lastDelay, delay)
				table.insert(state.Lifts, {
					Motor = motor,
					Name = part1.Name,
					Limb = part0.Name,
					Delay = delay,
					Studs = row.LiftStuds,
					Motion = row.Motion,
				})
				state.Limbs[part1.Name] = part0.Name
			end
		end
		if slot == "Head" then
			state.Spin = spinMotor(worn)
		end
		if #state.Lifts == 0 and not state.Spin then
			return false
		end
		state.Total = lastDelay + row.Motion.Duration
	end
	rig.TryOn = state
	applyTryOn(rig, now)
	return true
end

-- R2-S10-FEEL: the rig's last try-on, for the probe: whether it still moves, its slot, the seconds into it of the pose
-- last written, each lifted part's studs and limb, each cape row's fold, and how many this rig has started.
function AnimationPlayer.DebugTryOn(model: Model): { [string]: any }?
	local rig = rigs[model]
	local state = if rig then rig.TryOn else nil
	if not rig or not state then
		return nil
	end
	local wear = rig.Wear
	local folds: { number } = {}
	for index = 1, state.Rows do
		folds[index] = if wear then wear.Fold[index] or 0 else 0
	end
	return {
		active = state.Active,
		slot = state.Slot,
		elapsed = state.Elapsed,
		total = state.Total,
		lifts = table.clone(state.LiftNow),
		limbs = table.clone(state.Limbs),
		folds = folds,
		count = state.Count,
	}
end

-- Studio only: the capes' idle sway always (true), never (false: C152 Hinge's speed readings), or by the hub rule (nil).
function AnimationPlayer._SetCapeIdle(on: boolean?)
	assert(Config.IsStudio, "AnimationPlayer._SetCapeIdle runs in Studio only")
	capeIdleOverride = on
end

-- Studio only: the Mythic moving parts' range in studs (0 rests every one: C152 Mythic's control); nil = the Config row.
-- Every rig looks again on the next step, so the rest look lands at once.
function AnimationPlayer._SetMythicRange(studs: number?)
	assert(Config.IsStudio, "AnimationPlayer._SetMythicRange runs in Studio only")
	assert(studs == nil or studs >= 0, "AnimationPlayer._SetMythicRange takes studs >= 0, or nil")
	mythicRangeOverride = studs
	for _, rig in rigs do
		rig.NextScan = 0
	end
end

function AnimationPlayer.Init(interact: any)
	if initialized or not ANIM.Enabled then
		return
	end
	initialized = true
	isBreaking = interact.IsBreaking
	isBridging = interact.IsBridging
	isDrawing = interact.IsDrawing
	interact.OnLocalAction(onLocalAction)
	for _, model in CollectionService:GetTagged(RIG_TAG) do
		track(model)
	end
	CollectionService:GetInstanceAddedSignal(RIG_TAG):Connect(track)
	CollectionService:GetInstanceRemovedSignal(RIG_TAG):Connect(untrack)
	RunService.PreSimulation:Connect(step)
	if PACK_ON then
		-- A match shopkeeper's prompt lives on the rig. MetaUI tells the hub's keepers itself.
		local function shopkeeperNear(prompt: ProximityPrompt, near: boolean)
			local model = prompt:FindFirstAncestorOfClass("Model")
			if model and model:GetAttribute("Shop") == true then
				AnimationPlayer.KeeperNear(model, near)
			end
		end
		ProximityPromptService.PromptShown:Connect(function(prompt)
			shopkeeperNear(prompt, true)
		end)
		ProximityPromptService.PromptHidden:Connect(function(prompt)
			shopkeeperNear(prompt, false)
		end)
		ProximityPromptService.PromptTriggered:Connect(function(prompt)
			shopkeeperNear(prompt, false)
		end)
	end
	if RunService:IsStudio() then
		-- Test transport: the MCP's Client chunk has its own module cache, so it asks this one.
		local debug = Instance.new("BindableFunction")
		debug.Name = "AnimationDebug"
		debug.OnInvoke = AnimationPlayer.DebugState
		debug.Parent = script
	end
end

return AnimationPlayer
