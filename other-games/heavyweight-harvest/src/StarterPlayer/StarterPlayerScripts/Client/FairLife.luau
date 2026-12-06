--!strict
-- FairLife: the fair's people and ambient life (architecture-v2 A7, B9). It dresses the FairNpc
-- rigs (names from Content.Names, the fair's growers from Content.FairGrowers by GrowerIndex; idle
-- loops from Balance.NpcAnimations, each started at its own phase once its animation has loaded),
-- speaks their fixed Content lines with TextChatService:DisplayBubble on each Head (a DisplayName
-- shows only in the Shout templates and the weigh-off's winners line), runs the host's greet,
-- welcome-back and come-back beats at the player's gate and her walk to the weigh-off podium, the
-- keeper's wave and lines, the fairgoers' turn to watch each landing and cheer, and the bunting
-- sway, lantern breathing and drifting leaves. A line starts only when its NPC's head is off screen
-- or below the HUD row, the round marker's caption included while it shows (#22; it waits at most
-- Npc.LineDeferMaxSeconds), and the weigh-off's lines wait out the line gap instead of being
-- dropped (architecture-v2-drop2 A5, B10); the first weigh-in's line, the contest's first word,
-- speaks at once (hostTextNow, Game Master decision 31). No server script writes these CFrames:
-- this client moves them locally, and other players never see it.
-- The Prize Pumpkin Season (architecture-v2-drop4 Script Modifications): the host's season lines
-- (HostSeasonOpen, each evening's line) are said where she stands unless she is at this player's
-- gate (stageLine); the season intro uses the greet beat (greetAt, greeting); on a visit during a
-- fall variety's first day the keeper names it (KeeperNewVariety) instead of KeeperHello;
-- lanternBoost turns the fair's lantern lights up by Season.LanternNightBrightness for Lantern
-- Night, client-local, breathing as before; and a head counts as covered by the event chip only
-- where the chip stands, not as a new row-wide bottom (handoff 1.3).
-- The fair comes alive (architecture-v2-drop4-1 Script Modifications): release(role) hands a role's
-- rigs to FairFolk (the four fairgoers) and leaves FairLife's watch, cheer and Idle phasing, while
-- each record's visuals bookkeeping keeps running; cheer(kind) and watch(position) also call the
-- onCheer and onWatch handlers ("Best", "Record", or "Podium" for the podium's hop); headClearAt
-- and lastLineAt serve FolkTalk's quiet rules; and the host and the keeper wear an Assets.Ui
-- FolkBadge (name and role, fitted above the highest hat, refitted when a costume hat swaps in)
-- in place of the Humanoid's name, which fades with them. makeBadge and fitBadge serve FairFolk.
-- S3: TextChatService.OnBubbleAdded gives the host's and the keeper's DisplayBubble lines (the
-- bubbles without a TextSource) the Assets.Ui.FolkSay card's paper, ink and font; a player's
-- bubble (with a TextSource) and BubbleDuration stay Roblox's. No other script sets the callback.
-- The engine draws that bubble at the Head, where the FolkBadge stands, so while it shows (its
-- BubbleDuration and fade-out from the speaker's latest line) the badge steps aside (report 155
-- #19): Enabled false, back as the speaker's fade has it.
-- Drop 4.1.1 (buglist #89, experience handoff 179 3.2, 6): each of the host and the keeper keeps its
-- live engine bubbles (the newest BubbleChatConfiguration.MaxBubbles, each for its BubbleDuration
-- and fade), every line's text measured once (TextService: the bubbles' font, the configuration's
-- TextSize), and footprints(out) gives the HUD row's yield (FairClient registers it with Hud) their
-- bubble stacks by the estimate rule. hudBottom reads each piece's rect with ClientState.guiRect:
-- AbsolutePosition's space, which is WorldToScreenPoint's, with no inset arithmetic (fix round 1).
-- Drop 4.1.3 "The fair's people" (experience handoff 200 H8): a badge also stands aside while a
-- line or Say hello needs its room (buglist #94: FolkTalk.onRender's pass, through badgedNpcs,
-- badgeDrawn and setTagAside; setVisible and badgeAside's restore keep it aside until then).
-- Drop 4.1.4 "Marmalade's rounds" (experience report 206; GM decision 59): the stall's cat is
-- Client.StallCat's now. When he lies on the counter for Pip, StallCat hands Pip's beat here each
-- frame (keeperPet, CatRules.pipAt's pose): Pip walks his lane by PivotTo with
-- Folk.WalkAnimationId over Idle (AnimationPriority.Movement, at his speed /
-- Folk.WalkAnimStudsPerSecond) and strokes the cat with his left hand, his Waist, Neck,
-- LeftShoulder and LeftElbow turned (Balance.Cat.Pip) over the Animator's pose after the animation
-- step (RunService.PreSimulation, as FairFolk's head glance: the pose under the last write kept, a
-- frame the Animator did not evaluate skipped), by the beat's lean (in and out over
-- Motion.SettleSeconds). On the way in and out his shoulder and elbow pass the Lift and the Over
-- turns (report 210), so his hand rises above the Counter before it reaches over and his arm never
-- enters it; he turns and steps by the counter in his Idle (CatRules.pipAt's speed 0). From his
-- first turn until he is home keeperBusy() holds: his wave waits,
-- his lines still play, and the hook KeeperPet on Hub.People.Keeper reads "Going", "Stroking" or
-- "Back" ("" at home). His badge, hats, lines' bubbles and the stall's ShopPrompt (on the Counter)
-- go on as before; FolkTalk never offers Say hello for him (he is not one of its speakers).
-- Drop 5.1 (buglist #33, report 218 #3, the code side): Pip's lines stand on KeeperVoice, a clear
-- part (Workspace.ClientFx.People) VOICE_CLEAR_STUDS in front of his counter's customer face at
-- his head's height and lane, not on his Head, where the stall's sign and frame hid the bubble
-- from the customer side (in 218's views about 40% of its area; in front of the counter, none of
-- the front views). Where his lines stand is also what the HUD row's yield and the head-clear
-- rule read for him. The host's lines are unchanged.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local TextService = game:GetService("TextService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local CatRules = require(ReplicatedStorage.Shared.CatRules)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

type Fade = { from: number, to: number, startAt: number, done: (() -> ())? }
type Turn = { from: CFrame, to: CFrame, startAt: number, backAt: number }
-- A line waiting for its turn: the line gap (a priority line), or a head behind the HUD row.
type Line = {
	key: string,
	text: string,
	priority: boolean,
	requestedAt: number,
	coveredSince: number?,
}
-- Drop 4.1.1 (handoff 179 3.2): a line the engine draws as a bubble on the Head, until untilAt.
type Bubble = { text: string, untilAt: number }
export type Npc = {
	role: string,
	model: Model,
	humanoid: Humanoid?,
	head: BasePart?,
	home: CFrame,
	lift: number,
	visuals: { BasePart | Decal },
	tracks: { [string]: AnimationTrack },
	lastLineAt: number,
	fade: Fade?,
	turn: Turn?,
	stroll: { from: CFrame, to: CFrame, startAt: number }?,
	phased: boolean, -- the Idle loop started at its own random phase (#14)
	pending: Line?,
	badge: BillboardGui?, -- Drop 4.1: its FolkBadge, refitted when a costume hat swaps in
	bubbleUntil: number, -- its bubble shows (its badge aside) until this os.clock() (155 #19)
	bubbles: { Bubble }, -- Drop 4.1.1: its live engine bubbles, oldest first (handoff 179 3.2)
	tagAsideUntil: number, -- Drop 4.1.3 (#94): its badge stands aside until this os.clock()
}
-- A fair light that breathes (A7) from its authored Brightness; started once its random delay ran.
type Lantern = {
	light: PointLight,
	base: number,
	started: boolean,
	token: number, -- bumped by each Lantern Night change; a later change drops an earlier restart
	tween: Tween?,
}
-- Drop 4.1.4 (report 206): Pip's beat from StallCat (CatRules.pipAt's pose), and one of his four
-- stroke joints: its turns at the stroke's start (A) and end (B), the lift and over turns its lean
-- passes (report 210: the shoulder's and the elbow's; nil for the waist and the neck), and, as
-- FairFolk's head glance keeps them, the pose under its last write and the Transform it wrote
-- (both nil at rest). A StrokeRow names one and its Balance.Cat.Pip turns.
type PipPose = CatRules.PipPose
type CatTurn = Content.CatTurn
type StrokeJoint = {
	joint: AnimationConstraint,
	from: CFrame,
	to: CFrame,
	lift: CFrame?,
	over: CFrame?,
	base: CFrame?,
	written: CFrame?,
}
type StrokeRow = {
	part: string,
	joint: string,
	from: CatTurn,
	to: CatTurn,
	lift: CatTurn?,
	over: CatTurn?,
}

local Npc = Balance.Npc
local Pip = Balance.Cat.Pip
local Attr = Content.Attributes

local ROLE_HOST = "Host"
local ROLE_KEEPER = "Keeper"
local ROLE_FAIRGOER = "Fairgoer"
local ANIMATION_FORMAT = "rbxassetid://%d"
local IDLE_TRACK = "Idle" -- the one looped track; every other NpcAnimations row is an emote
local STROLL_STUDS = 4 -- the host's come-back stroll along the HostMark's look
local BUNTING_DEGREES = 1 -- A7: the bunting lines sway +-1 degree
local BREATHE_BRIGHTNESS = 0.15 -- A7: the lanterns breathe +-0.15 Brightness
local BREATHE_SECONDS = 3 -- over 3 s, phases offset
local MIN_TURN_STUDS = 0.5 -- a fairgoer this close to the landing does not turn
local MIN_LOOK = 0.01
local BUNTING_PATH = { "Hub", "Decor" }
local PODIUM_MARK_PATH = { "Hub", "Podium", "PodiumMark" }
local HUD_ROW = { "Purse", "GoalChip", "RoundMarker" } -- HudGui's top row (#22)
local CAPTION_PATH = { "RoundMarker", "Caption", "Face" } -- the marker's caption (decision 31)
local BUNTING_PREFIX = "BuntingLine"
local NEW_VARIETY_SECONDS = 86400 -- Drop 4: a fall variety's first day on sale (the keeper says so)
local LINE_KEEPER_NEW = "KeeperNewVariety"
local LINE_KEEPER_HELLO = "KeeperHello"
local CHEER_PODIUM = "Podium" -- cheer() with no kind: the podium's first hop (Drop 4.1)
local ASSETS, ASSETS_UI = "Assets", "Ui"
local BADGE_TEMPLATE = "FolkBadge" -- ReplicatedStorage.Assets.Ui's role badge (Drop 4.1)
local BADGE_PLATE, BADGE_NAME, BADGE_ROLE, BADGE_HAT = "Plate", "NameLabel", "Role", "SunHat"
local BADGE_GAP_STUDS = 0.35 -- handoff 143 3.1: the badge sits this far above the highest hat
local BADGE_REFIT_SECONDS = 0.5 -- a swapped hat settles on its wearer before the badge refits
local SAY_TEMPLATE, SAY_CARD, SAY_LABEL = "FolkSay", "Card", "Label" -- S3: the look's source
local BUBBLE_FADE_SECONDS = 0.5 -- a DisplayBubble fades out within this after its BubbleDuration
local COPY_ROLE_HOST, COPY_ROLE_KEEPER = "RoleHost", "RoleKeeper"
-- Drop 4.1.1 (handoff 179 3.2): the engine bubble's fixed geometry, read in CoreGui. Its anchor
-- stands BUBBLE_LIFT_STUDS up and BUBBLE_TOWARD_STUDS toward the camera from the Head's top (its
-- StudsOffset (0, 1, 0.1)); the stack's bottom is BUBBLE_BOTTOM_PX above the anchor (CaretPadding 8
-- + caret 6 - 1) and the caret's tip BUBBLE_CARET_TIP_PX; a bubble pads its text BUBBLE_PAD_PX a
-- side; two stacked bubbles stand BUBBLE_STACK_GAP_PX apart (BubblesSpacing 6 + a caret 6 - 1).
local BUBBLE_LIFT_STUDS = 1
local BUBBLE_TOWARD_STUDS = 0.1
local BUBBLE_BOTTOM_PX = 13
local BUBBLE_CARET_TIP_PX = 8
local BUBBLE_PAD_PX = 8
local BUBBLE_STACK_GAP_PX = 11
local BUBBLE_UNMEASURED_LINES = 2 -- a text not measured yet: BubbleMaxWidthPx wide, two lines tall
local MEASURED_LINES_KEPT = 64 -- texts kept measured (the fixed lines, recent shouts), then afresh
local KIND_BUBBLE = "Bubble" -- handoff 179 8: the RowYield hook's word for an engine bubble
local LEAF_SOURCES = {
	{ "Hub", "LeafSource" },
	{ "FairPaths", "LeafSourceWest" },
	{ "FairPaths", "LeafSourceEast" },
}
-- Drop 4.1.4 (report 206): Pip's stroke joints (each AnimationConstraint on its child part) with
-- the turns Balance.Cat.Pip gives them at the stroke's start and end (and his arm's lift and over
-- turns, report 210), and his lane walk.
local STROKE_JOINTS: { StrokeRow } = {
	{ part = "UpperTorso", joint = "Waist", from = Pip.Waist, to = Pip.Waist },
	{ part = "Head", joint = "Neck", from = Pip.Neck, to = Pip.Neck },
	{
		part = "LeftUpperArm",
		joint = "LeftShoulder",
		from = Pip.ShoulderStart,
		to = Pip.ShoulderEnd,
		lift = Pip.LiftShoulder,
		over = Pip.OverShoulder,
	},
	{
		part = "LeftLowerArm",
		joint = "LeftElbow",
		from = Pip.ElbowStart,
		to = Pip.ElbowEnd,
		lift = Pip.LiftElbow,
		over = Pip.OverElbow,
	},
}
local WALK_TRACK = "KeeperWalk"
local KEEPER_PLACE_EPSILON = 1e-3 -- Pip closer than this to his last placing is left where he is
local KEEPER_AT_HOME = "" -- KeeperPet while he is home
local NO_TURN = CFrame.identity -- a stroke joint's turn at no lean
-- Drop 5.1 (#33): where Pip's lines stand: a small clear part this far in front of his counter
local VOICE_NAME, VOICE_FOLDER, CLIENT_FX = "KeeperVoice", "People", "ClientFx"
local VOICE_CLEAR_STUDS = 1.5
local VOICE_SIZE = 0.2
local COUNTER_PATH = { "Hub", "SeedStall", "Counter" }

local FairLife = {}

local _npcs: { Npc } = {}
local _host: Npc? = nil
local _keeper: Npc? = nil
local _bunting: { { part: BasePart, base: CFrame, axis: Vector3, phase: number } } = {}
local _greetToken = 0
local _greeting = false
local _keeperNear = false
local _thankedThisVisit = false
local _lastWave = -math.huge
local _rng = Random.new()
local _warned = false
local _atPodium = false -- the host stands at the weigh-off podium (the call until the clear)
local _podiumMark: BasePart? = nil
local _hudRow: { GuiObject } = {}
local _marker: GuiObject? = nil -- HudGui.RoundMarker, for its caption
local _caption: GuiObject? = nil -- HudGui.RoundMarker.Caption (the round's words, Drop 4)
local _captionFace: GuiObject? = nil
local _eventChip: GuiObject? = nil -- HudGui.EventChip (Drop 4)
local _lanterns: { Lantern } = {}
local _lanternBoost = false -- Lantern Night: the lights breathe at Season.LanternNightBrightness x
local _badgeTemplate: BillboardGui? = nil
local _cheerHandlers: { (string) -> () } = {}
local _watchHandlers: { (Vector3) -> () } = {}
local _handlerWarned = false
local _bubbleFont: Font? = nil -- the host's and the keeper's bubble font (S3: FolkSay's Label's)
local _measured: { [string]: Vector2 } = {} -- a text's single-line width, its height at BubbleWrapPx
local _measuredCount = 0
local _measuring: { [string]: boolean } = {}
local _badged: { Npc } = {} -- Drop 4.1.3 (#94): the host's and the keeper's records with a badge
-- Drop 4.1.4 (report 206): Pip's beat
local _keeperBeat: PipPose? = nil -- this frame's (StallCat), nil while he is home
local _keeperPlaced: CFrame? = nil -- where the beat last put him
local _keeperAnimator: Animator? = nil
local _keeperWalk: AnimationTrack? = nil
local _strokes: { StrokeJoint } = {} -- his four stroke joints, all or none
local _strokeWritten = false -- a stroke's turns are in his joints
local _strokeWarned = false
-- Drop 5.1 (#33): Pip's voice part, his counter's customer face (a point on it) and its outward
-- flat normal (toward the CustomerMark)
local _keeperVoice: BasePart? = nil
local _voiceFace = Vector3.zero
local _voiceOut = Vector3.zero

-- Setup ---------------------------------------------------------------------------------------

local function loadTracks(npc: Npc)
	local humanoid = npc.humanoid
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	if animator == nil then
		return
	end
	for name, id in Balance.NpcAnimations do
		local animation = Instance.new("Animation")
		animation.Name = name
		animation.AnimationId = string.format(ANIMATION_FORMAT, id)
		local ok, track = pcall(animator.LoadAnimation, animator, animation)
		if ok and track then
			npc.tracks[name] = track
			if name ~= IDLE_TRACK then
				-- An emote is a beat over Idle. The asset's own Loop flag (Wave's is on) lands
				-- when it loads, so a lap that still comes ends the emote there.
				track.Looped = false
				track.DidLoop:Connect(function()
					track:Stop()
				end)
			end
		end
	end
	local idle = npc.tracks[IDLE_TRACK]
	if idle then
		idle.Looped = true
		idle:Play()
	end
end

-- #14: each Idle starts at its own random point once its animation has loaded (Length above 0), so
-- the fair's people never move in step; FairLife.onSecond tries until it has.
local function phaseIdle(npc: Npc)
	local idle = npc.tracks[IDLE_TRACK]
	if idle == nil then
		npc.phased = true
	elseif idle.Length > 0 then
		idle.TimePosition = _rng:NextNumber(0, idle.Length)
		npc.phased = true
	end
end

-- A fair grower's name on its tag (GrowerIndex into Content.FairGrowers), or nil.
local function growerName(model: Model): string?
	local index = ClientState.whole(model:GetAttribute(Attr.GrowerIndex), 1, #Content.FairGrowers)
	return if index then Content.FairGrowers[index].name else nil
end

-- Badges (Drop 4.1, B6) ---------------------------------------------------------------------------

-- The world height of a part's top (its bounding box, turned as it stands).
local function topOf(part: BasePart): number
	local frame, half = part.CFrame, part.Size / 2
	return frame.Position.Y
		+ math.abs(frame.RightVector.Y) * half.X
		+ math.abs(frame.UpVector.Y) * half.Y
		+ math.abs(frame.LookVector.Y) * half.Z
end

-- Where a badge (and FolkTalk's card) anchors over a head: BADGE_GAP_STUDS above the wearer's
-- highest hat (an Accessory's Handle), or above the Head's own top without one (handoff 143 3.1),
-- measured from the Head's centre.
function FairLife.badgeOffset(model: Model, head: BasePart): Vector3
	local top = topOf(head)
	for _, child in model:GetChildren() do
		local handle = if child:IsA("Accessory") then child:FindFirstChild("Handle") else nil
		if handle and handle:IsA("BasePart") then
			top = math.max(top, topOf(handle))
		end
	end
	return Vector3.new(0, top - head.Position.Y + BADGE_GAP_STUDS, 0)
end

function FairLife.fitBadge(badge: BillboardGui, model: Model)
	local head = badge.Adornee
	if head and head:IsA("BasePart") then
		badge.StudsOffset = FairLife.badgeOffset(model, head)
	end
end

-- A named person's FolkBadge: a copy of Assets.Ui.FolkBadge on its Head with the name, the role
-- and (a grower's) sun hat, fitted, shown within Npc.NameDisplayStuds; nil without the template or
-- a Head, so the caller keeps the Humanoid's own name.
function FairLife.makeBadge(
	model: Model,
	name: string,
	role: string,
	sunHat: boolean
): BillboardGui?
	local template = _badgeTemplate
	local head = model:FindFirstChild("Head")
	if template == nil or head == nil or not head:IsA("BasePart") then
		return nil
	end
	local badge = template:Clone()
	local plate = badge:FindFirstChild(BADGE_PLATE)
	local nameLabel: TextLabel? = ClientState.find(plate, BADGE_NAME, "TextLabel")
	local roleLabel: TextLabel? = ClientState.find(plate, BADGE_ROLE, "TextLabel")
	local hat: GuiObject? = ClientState.find(plate, BADGE_HAT, "GuiObject")
	if nameLabel then
		nameLabel.Text = name
	end
	if roleLabel then
		roleLabel.Text = role
	end
	if hat then
		hat.Visible = sunHat
	end
	badge.MaxDistance = Npc.NameDisplayStuds
	badge.Adornee = head
	FairLife.fitBadge(badge, model)
	badge.Parent = head
	return badge
end

-- A hat that swaps in or out (Drop 4 S2's costumes) moves the badge once the piece has settled.
local function refitLater(npc: Npc)
	local badge = npc.badge
	if badge then
		task.delay(BADGE_REFIT_SECONDS, FairLife.fitBadge, badge, npc.model)
	end
end

local function setup(model: Model): Npc
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local head = model:FindFirstChild("Head")
	local pivot = model:GetPivot()
	local boxCFrame, boxSize = model:GetBoundingBox()
	local visuals: { BasePart | Decal } = {}
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			table.insert(visuals, descendant)
		end
	end
	local role = tostring(model:GetAttribute(Attr.Role))
	local npc: Npc = {
		role = role,
		model = model,
		humanoid = humanoid,
		head = if head and head:IsA("BasePart") then head else nil,
		home = pivot,
		lift = pivot.Position.Y - (boxCFrame.Position.Y - boxSize.Y / 2),
		visuals = visuals,
		tracks = {},
		lastLineAt = -math.huge,
		phased = false,
		pending = nil,
		badge = nil,
		bubbleUntil = 0,
		bubbles = {},
		tagAsideUntil = 0,
	}
	if humanoid then
		local name = if role == ROLE_HOST
			then Content.Names.Host
			elseif role == ROLE_KEEPER then Content.Names.Keeper
			else growerName(model)
		humanoid.DisplayName = name or ""
		humanoid.NameDisplayDistance = Npc.NameDisplayStuds
		humanoid.DisplayDistanceType = if name
			then Enum.HumanoidDisplayDistanceType.Viewer
			else Enum.HumanoidDisplayDistanceType.None
	end
	-- Drop 4.1 (B6): the host and the keeper wear a badge in place of the Humanoid's name.
	if role == ROLE_HOST or role == ROLE_KEEPER then
		local name = if role == ROLE_HOST then Content.Names.Host else Content.Names.Keeper
		local roleText =
			ClientState.copy(if role == ROLE_HOST then COPY_ROLE_HOST else COPY_ROLE_KEEPER)
		local badge = FairLife.makeBadge(model, name, roleText, false)
		if badge and humanoid then
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		npc.badge = badge
	end
	loadTracks(npc)
	-- Drop 4 (S2): SeasonService re-parents the costume hats onto the fair's people and back while
	-- the server runs, and a re-parented piece reaches this client as a new instance. The painted
	-- pieces stay current: a piece that arrives takes the NPC's fade as it stands and fades with it
	-- from then on (the host's walks to the podium and home, her greets), and one that leaves is
	-- forgotten. Drop 4.1: this runs for a released record too (FairFolk fades it through the same
	-- list), and a wearer's badge refits to the hat it now wears.
	model.DescendantAdded:Connect(function(descendant: Instance)
		local visual: (BasePart | Decal)? = if descendant:IsA("BasePart")
			then descendant
			elseif descendant:IsA("Decal") then descendant
			else nil
		if visual then
			local first = npc.visuals[1]
			visual.LocalTransparencyModifier = if first then first.LocalTransparencyModifier else 0
			table.insert(npc.visuals, visual)
		end
		if descendant:IsA("BasePart") then
			refitLater(npc)
		end
	end)
	model.DescendantRemoving:Connect(function(descendant: Instance)
		local index = table.find(npc.visuals, descendant :: any)
		if index then
			table.remove(npc.visuals, index)
		end
		if descendant:IsA("BasePart") then
			refitLater(npc)
		end
	end)
	return npc
end

-- Speech ------------------------------------------------------------------------------------

local function npcOf(role: string): Npc?
	if role == ROLE_HOST then
		return _host
	elseif role == ROLE_KEEPER then
		return _keeper
	end
	return nil
end

-- Report 155 #19: the badge steps aside while the speaker's bubble shows, from its latest line for
-- BubbleChatConfiguration.BubbleDuration and the fade-out; then it shows as the speaker's fade has
-- it (setVisible's rule). A later line keeps it aside for its own bubble.
local function badgeAside(npc: Npc)
	local badge = npc.badge
	local config = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
	if badge == nil or config == nil or not config.Enabled then
		return -- no bubble chat draws no bubble, so the badge stays
	end
	local hold = config.BubbleDuration + BUBBLE_FADE_SECONDS
	local untilAt = os.clock() + hold
	npc.bubbleUntil = untilAt
	badge.Enabled = false
	task.delay(hold, function()
		local first = npc.visuals[1]
		local alpha = if first then first.LocalTransparencyModifier else 0
		if npc.bubbleUntil == untilAt and npc.badge == badge then
			badge.Enabled = alpha < 1 and os.clock() >= npc.tagAsideUntil -- Drop 4.1.3: #94's aside
		end
	end)
end

-- Drop 4.1.1 (handoff 179 3.2): a line's text measured once, off the caller's thread
-- (TextService:GetTextBoundsAsync, the bubbles' font at the configuration's TextSize): its
-- single-line width and its height wrapped at RowYield.BubbleWrapPx. Until it is in, or when it
-- fails, the bubble keeps the unmeasured estimate.
local function measure(text: string, config: BubbleChatConfiguration)
	if _measured[text] or _measuring[text] then
		return
	end
	_measuring[text] = true
	local font = _bubbleFont or config.FontFace
	local size = config.TextSize
	task.spawn(function()
		local ok, bounds = pcall(function(): Vector2
			local params = Instance.new("GetTextBoundsParams")
			params.Text = text
			params.Font = font
			params.Size = size
			local line = TextService:GetTextBoundsAsync(params)
			params.Width = Balance.RowYield.BubbleWrapPx
			local wrapped = TextService:GetTextBoundsAsync(params)
			return Vector2.new(line.X, wrapped.Y)
		end)
		_measuring[text] = nil
		if ok then
			if _measuredCount >= MEASURED_LINES_KEPT then
				table.clear(_measured)
				_measuredCount = 0
			end
			_measured[text] = bounds
			_measuredCount += 1
		end
	end)
end

-- Drop 4.1.1 (handoff 179 3.2): a line the engine now draws as a bubble, live for BubbleDuration and
-- its fade (badgeAside's window); the newest MaxBubbles stay, as the engine keeps them.
local function noteBubble(npc: Npc, text: string)
	local config = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
	if config == nil or not config.Enabled then
		return -- no bubble chat draws no bubble
	end
	local bubbles = npc.bubbles
	local untilAt = os.clock() + config.BubbleDuration + BUBBLE_FADE_SECONDS
	table.insert(bubbles, { text = text, untilAt = untilAt })
	while #bubbles > math.max(config.MaxBubbles, 1) do
		table.remove(bubbles, 1)
	end
	measure(text, config)
end

-- Drop 5.1 (#33): Pip's voice part in front of his counter, at his head's height and lane (out
-- front of it himself, at his head: it never pulls his lines back toward the counter).
local function placeVoice(npc: Npc)
	local voice, head = _keeperVoice, npc.head
	if voice == nil or head == nil then
		return
	end
	local along = (_voiceFace - head.Position):Dot(_voiceOut)
	local at = head.Position + _voiceOut * math.max(along + VOICE_CLEAR_STUDS, 0)
	if voice.Position ~= at then
		voice.Position = at
	end
end

-- Where an NPC's lines stand: its Head, or for Pip his voice part (#33), placed now.
local function voiceOf(npc: Npc): BasePart?
	local voice = _keeperVoice
	if npc == _keeper and voice and npc.head then
		placeVoice(npc)
		return voice
	end
	return npc.head
end

local function speak(npc: Npc, line: Line)
	local head = voiceOf(npc)
	if head == nil then
		return
	end
	npc.lastLineAt = os.clock()
	ClientState.setHook(npc.model, Attr.LastLineKey, line.key)
	local ok, err = pcall(TextChatService.DisplayBubble, TextChatService, head, line.text)
	if ok then
		badgeAside(npc)
		noteBubble(npc, line.text)
	elseif not _warned then
		_warned = true
		warn(
			"FairLife: DisplayBubble failed (is BubbleChatConfiguration enabled?): "
				.. tostring(err)
		)
	end
end

-- S3: the host's and the keeper's lines (DisplayBubble: no TextSource) in the FolkSay card's look,
-- read off the template so the two stay one look; a player's bubble keeps Roblox's.
local function styleBubbles(ui: Instance?)
	local say = ClientState.find(ui, SAY_TEMPLATE, "BillboardGui")
	local card: GuiObject? = ClientState.find(say, SAY_CARD, "GuiObject")
	local label: TextLabel? = ClientState.find(card, SAY_LABEL, "TextLabel")
	if card == nil or label == nil then
		warn("FairLife: Assets.Ui.FolkSay is missing; the host's bubbles keep Roblox's look")
		return
	end
	local paper, ink, font = card.BackgroundColor3, label.TextColor3, label.FontFace
	_bubbleFont = font
	TextChatService.OnBubbleAdded = function(
		message: TextChatMessage,
		_adornee: Instance
	): BubbleChatMessageProperties?
		if message.TextSource ~= nil then
			return nil
		end
		local properties = Instance.new("BubbleChatMessageProperties")
		properties.BackgroundColor3 = paper
		properties.TextColor3 = ink
		properties.FontFace = font
		return properties
	end
end

-- The HUD row's bottom edge above a screen x (the purse, the goal chip and the round marker that
-- show, and the marker's caption face while the caption and the marker both show; the event chip
-- only where it stands, Drop 4 handoff 1.3) in the GUI space WorldToScreenPoint returns; 0 when
-- none shows. Drop 4.1.1: each piece's rect by ClientState.guiRect, its AbsolutePosition and size,
-- already in that space for every ScreenGui (no inset added or taken off; playtest 182 #1).
local function hudBottom(x: number): number
	local bottom = 0
	for _, element in _hudRow do
		if element.Visible then
			local _, elementMax = ClientState.guiRect(element)
			bottom = math.max(bottom, elementMax.Y)
		end
	end
	local marker, caption, face = _marker, _caption, _captionFace
	if marker and caption and face and marker.Visible and caption.Visible then
		local _, faceMax = ClientState.guiRect(face)
		bottom = math.max(bottom, faceMax.Y)
	end
	local chip = _eventChip
	if chip and chip.Visible then
		local chipMin, chipMax = ClientState.guiRect(chip)
		if x >= chipMin.X and x <= chipMax.X then
			bottom = math.max(bottom, chipMax.Y)
		end
	end
	return bottom
end

-- Whether a head at position is off screen or below the HUD row's bottom edge (#22); FolkTalk's
-- cards keep the same rule (Drop 4.1 B5).
function FairLife.headClearAt(position: Vector3): boolean
	local point, onScreen = workspace.CurrentCamera:WorldToScreenPoint(position)
	return not onScreen or point.Y > hudBottom(point.X)
end

-- #22: a bubble starts only when its head is off screen or below the HUD row's bottom edge. A full
-- weigh-in's lines keep their beats (the moment frames its own shot). Drop 5.1 (#33): for Pip,
-- where his lines stand (his voice part).
local function headClear(npc: Npc): boolean
	local head = voiceOf(npc)
	if head == nil or ClientState.momentRunning() then
		return true
	end
	return FairLife.headClearAt(head.Position)
end

-- A pending line speaks when the line gap allows it (a priority line waits up to
-- Npc.PriorityWaitSeconds for the gap; any other is dropped, v1's rule) and the head is clear
-- (re-checked each second; after Npc.LineDeferMaxSeconds it speaks anyway).
local function tryLine(npc: Npc, now: number)
	local line = npc.pending
	if line == nil then
		return
	end
	if now - npc.lastLineAt < Npc.LineGapSeconds then
		if not (line.priority and now - line.requestedAt < Npc.PriorityWaitSeconds) then
			npc.pending = nil
		end
		return
	end
	if not headClear(npc) then
		local since = line.coveredSince or now
		line.coveredSince = since
		if now - since < Npc.LineDeferMaxSeconds then
			return
		end
	end
	npc.pending = nil
	speak(npc, line)
end

local function request(
	role: string,
	key: string,
	values: ClientState.Values?,
	text: string?,
	priority: boolean
)
	local npc = npcOf(role)
	local line = text or ClientState.line(key, values)
	if npc == nil or npc.head == nil or line == nil or line == "" then
		return
	end
	local waiting = npc.pending
	if waiting and waiting.priority and not priority then
		return -- a priority line keeps its turn
	end
	local now = os.clock()
	npc.pending =
		{ key = key, text = line, priority = priority, requestedAt = now, coveredSince = nil }
	tryLine(npc, now)
end

-- A bubble over the NPC's head: a Content.Lines key (filled from values), or a ready text (a
-- Content.Messages row already filled). At most one line per Npc.LineGapSeconds per NPC.
function FairLife.say(role: string, key: string, values: ClientState.Values?, text: string?)
	request(role, key, values, text, false)
end

-- A priority line (HostCall, HostWinners): it waits out the line gap instead of being dropped.
function FairLife.sayPriority(role: string, key: string, values: ClientState.Values?)
	request(role, key, values, nil, true)
end

-- Drop 4.1 (B5): when the host or the keeper last started a line (os.clock), so the folk stay
-- quiet around it; -math.huge before the first.
function FairLife.lastLineAt(): number
	local host, keeper = _host, _keeper
	return math.max(
		if host then host.lastLineAt else -math.huge,
		if keeper then keeper.lastLineAt else -math.huge
	)
end

-- The host leaves for this player's gate (a greet or the come-back stroll), so she skips the podium's
-- lines (architecture-v2-drop2 A5): a HostCall or HostWinners still waiting for its turn is dropped,
-- never said at the gate, and never holds back the gate's own line.
local function dropPriorityLine(npc: Npc)
	local line = npc.pending
	if line and line.priority then
		npc.pending = nil
	end
end

-- An emote plays once over Idle, which keeps looping underneath. Looped is set at every play:
-- the asset's own flag replaces it when the asset finishes loading.
local function play(npc: Npc?, trackName: string)
	local track = if npc then npc.tracks[trackName] else nil
	if track then
		track.Looped = false
		track:Play()
	end
end

-- Back on Idle alone: every emote still playing stops.
local function stopEmotes(npc: Npc)
	for name, track in npc.tracks do
		if name ~= IDLE_TRACK and track.IsPlaying then
			track:Stop()
		end
	end
end

-- Moving people locally -------------------------------------------------------------------------

local function setVisible(npc: Npc, alpha: number)
	for _, visual in npc.visuals do
		visual.LocalTransparencyModifier = alpha
	end
	local badge = npc.badge
	local humanoid = npc.humanoid
	if badge then
		-- no group transparency on a BillboardGui (handoff 143 3.1); aside under a bubble (155 #19)
		-- and while a line or Say hello needs its room (Drop 4.1.3, #94)
		local now = os.clock()
		badge.Enabled = alpha < 1 and now >= npc.bubbleUntil and now >= npc.tagAsideUntil
	elseif humanoid and humanoid.DisplayName ~= "" then
		humanoid.DisplayDistanceType = if alpha >= 1
			then Enum.HumanoidDisplayDistanceType.None
			else Enum.HumanoidDisplayDistanceType.Viewer
	end
end

local function fadeTo(npc: Npc, to: number, done: (() -> ())?)
	local current = if #npc.visuals > 0 then npc.visuals[1].LocalTransparencyModifier else 0
	npc.fade = { from = current, to = to, startAt = os.clock(), done = done }
end

-- The pose standing on a flat mark, facing its look (the rig's pivot sits `lift` above its feet).
local function poseOn(npc: Npc, mark: BasePart): CFrame
	local top = mark.Position + Vector3.new(0, mark.Size.Y / 2 + npc.lift, 0)
	local look = Vector3.new(mark.CFrame.LookVector.X, 0, mark.CFrame.LookVector.Z)
	if look.Magnitude < MIN_LOOK then
		return CFrame.new(top)
	end
	return CFrame.lookAt(top, top + look)
end

local function sendHome(npc: Npc)
	stopEmotes(npc) -- the greet's wave and the stroll's point end here at the latest
	fadeTo(npc, 1, function()
		npc.stroll = nil
		npc.model:PivotTo(npc.home)
		fadeTo(npc, 0, nil)
	end)
end

-- The host stands at the player's gate (Gate.HostMark), waves and says the line, then goes home
-- after Npc.GreetHoldSeconds or FairLife.endGreet (the first plant): the greet and welcome back.
function FairLife.greetAt(mark: BasePart?, key: string)
	local host = _host
	if host == nil or mark == nil or _greeting then
		return
	end
	_greeting = true
	_atPodium = false
	dropPriorityLine(host)
	_greetToken += 1
	local token = _greetToken
	host.fade = nil -- a walk still fading (home or to the podium) never ends here
	host.model:PivotTo(poseOn(host, mark))
	setVisible(host, 0)
	play(host, "Wave")
	FairLife.say(ROLE_HOST, key)
	task.delay(Npc.GreetHoldSeconds, function()
		if _greetToken == token then
			FairLife.endGreet()
		end
	end)
end

function FairLife.endGreet()
	local host = _host
	if _greeting and host then
		_greeting = false
		_greetToken += 1
		sendHome(host)
	end
end

-- Whether the host is at this player's gate (a greet, the welcome back or the come-back stroll):
-- the season intro waits for her (Drop 4 A1).
function FairLife.greeting(): boolean
	return _greeting
end

-- The host's season lines (Drop 4: HostSeasonOpen, an evening's line), said where she stands, the
-- stage or the podium, but never at this player's gate, where her greet keeps its own line.
function FairLife.stageLine(key: string)
	if not _greeting then
		FairLife.say(ROLE_HOST, key)
	end
end

-- The come-back beat: the host appears at the gate, strolls a few studs with HostComeBack, fades.
function FairLife.comeBackStroll(mark: BasePart?)
	local host = _host
	if host == nil or mark == nil or _greeting then
		return
	end
	_greeting = true
	_atPodium = false
	dropPriorityLine(host)
	local start = poseOn(host, mark)
	setVisible(host, 1)
	host.model:PivotTo(start)
	fadeTo(host, 0, nil)
	host.stroll =
		{ from = start, to = start * CFrame.new(0, 0, -STROLL_STUDS), startAt = os.clock() }
	play(host, "Point")
	FairLife.say(ROLE_HOST, "HostComeBack")
	task.delay(Npc.StrollSeconds, function()
		_greeting = false
		sendHome(host)
	end)
end

-- The call (architecture-v2-drop2 A1, A5): the host fades out wherever she stands, appears on
-- Podium.PodiumMark and says key (a priority line). Refused while she greets or strolls at this
-- player's gate: she stays there and says nothing. True when she is at the podium or on her way.
function FairLife.toPodium(key: string?): boolean
	local host = _host
	local mark = _podiumMark
	if host == nil or mark == nil or _greeting then
		return false
	end
	if _atPodium then
		if key then
			FairLife.sayPriority(ROLE_HOST, key)
		end
		return true
	end
	_atPodium = true
	stopEmotes(host)
	fadeTo(host, 1, function()
		host.stroll = nil
		host.model:PivotTo(poseOn(host, mark))
		fadeTo(host, 0, nil)
		if key then
			FairLife.sayPriority(ROLE_HOST, key)
		end
	end)
	return true
end

-- After the weigh-off's clear, or a round that closed with no ceremony: back to her stage home.
function FairLife.homeFromPodium()
	local host = _host
	if host == nil or not _atPodium then
		return
	end
	_atPodium = false
	sendHome(host)
end

function FairLife.atPodium(): boolean
	return _atPodium
end

-- The keeper's beats. A wave (a visit, or the cart's arrival) comes at most once per
-- Npc.WaveGapSeconds, never while he is away on the cat's beat (Drop 4.1.4: keeperBusy).
local function keeperWave()
	if _keeperBeat == nil and os.clock() - _lastWave >= Npc.WaveGapSeconds then
		_lastWave = os.clock()
		play(_keeper, "Wave")
	end
end

function FairLife.keeperCart()
	keeperWave()
	FairLife.say(ROLE_KEEPER, "KeeperCart")
end

function FairLife.keeperThanks()
	if not _thankedThisVisit then
		_thankedThisVisit = true
		FairLife.say(ROLE_KEEPER, "KeeperThanks")
	end
end

-- The stage host speaks a filled message (a Shout* or RareRestock row) on every client.
function FairLife.hostText(key: string, text: string)
	FairLife.say(ROLE_HOST, key, nil, text)
end

-- The host speaks a filled message at once: the first weigh-in's line, the contest's first word
-- (Game Master decision 31). No line gap and no head check, since the weigh-in frames its own shot,
-- so a recent shout or a pending HostCall can no longer drop it. A line still waiting keeps its
-- pending slot, and a waiting priority line (HostCall, HostWinners) starts its
-- Npc.PriorityWaitSeconds again from now, so the line gap this line opens cannot time it out (A5).
function FairLife.hostTextNow(key: string, text: string)
	local host = _host
	if host == nil or text == "" then
		return
	end
	local now = os.clock()
	speak(host, { key = key, text = text, priority = false, requestedAt = now, coveredSince = nil })
	local waiting = host.pending
	if waiting and waiting.priority then
		waiting.requestedAt = now
	end
end

-- Drop 4.1: the handlers FairFolk registers; one that errors is reported once and never stops the
-- caller (WeighIn's landing, Podium's hop).
local function callHandlers<T>(handlers: { (T) -> () }, value: T)
	for _, handler in handlers do
		local ok, err = pcall(handler, value)
		if not ok and not _handlerWarned then
			_handlerWarned = true
			warn("FairLife: a cheer or watch handler failed: " .. tostring(err))
		end
	end
end

-- Every fairgoer within Npc.WatchRadiusStuds turns to watch a landing for Npc.WatchSeconds; then
-- the onWatch handlers (FairFolk's people) get the landing.
function FairLife.watch(position: Vector3)
	local now = os.clock()
	for _, npc in _npcs do
		local root = npc.home.Position
		local flat = Vector3.new(position.X, root.Y, position.Z)
		if
			npc.role == ROLE_FAIRGOER
			and (root - position).Magnitude <= Npc.WatchRadiusStuds
			and (flat - root).Magnitude > MIN_TURN_STUDS
		then
			npc.turn = {
				from = npc.model:GetPivot(),
				to = CFrame.lookAt(root, flat),
				startAt = now,
				backAt = now + Npc.WatchSeconds,
			}
		end
	end
	callHandlers(_watchHandlers, position)
end

-- The fairgoers cheer, and the onCheer handlers get the kind: "Best" (a personal best), "Record"
-- (a fair record) or, with no kind, "Podium" (the podium's first hop).
function FairLife.cheer(kind: string?)
	for _, npc in _npcs do
		if npc.role == ROLE_FAIRGOER then
			play(npc, "Cheer")
		end
	end
	callHandlers(_cheerHandlers, kind or CHEER_PODIUM)
end

-- Drop 4.1: FairFolk's people react to every cheer and every landing FairLife hears of.
function FairLife.onCheer(handler: (string) -> ())
	table.insert(_cheerHandlers, handler)
end
function FairLife.onWatch(handler: (Vector3) -> ())
	table.insert(_watchHandlers, handler)
end

-- Drop 4.1: hands every rig of a role (FairFolk: the four fairgoers) over. Its records leave
-- FairLife's watch, cheer, fades and Idle phasing and come back as they stand, tracks loaded, while
-- their DescendantAdded and DescendantRemoving bookkeeping keeps each one's visuals and badge
-- current (a costume hat swapped in at Halloween still fades with its wearer). The host and the
-- keeper are never released: their beats stay here.
function FairLife.release(role: string): { Npc }
	local released: { Npc } = {}
	if role == ROLE_HOST or role == ROLE_KEEPER then
		return released
	end
	for index = #_npcs, 1, -1 do
		local npc = _npcs[index]
		if npc.role == role then
			table.remove(_npcs, index)
			npc.turn = nil
			npc.fade = nil
			npc.stroll = nil
			npc.pending = nil
			table.insert(released, 1, npc)
		end
	end
	return released
end

function FairLife.npc(role: string): Model?
	local npc = npcOf(role)
	return if npc then npc.model else nil
end

-- Drop 4.1.3 (handoff 200 H8, #94): the badges FolkTalk's step-aside pass may move, the host's and
-- the keeper's (a released fairgoer's badge is FairFolk's).
function FairLife.badgedNpcs(): { Npc }
	return _badged
end

-- Whether an NPC's badge shows by its own rule: it has one, its fade shows it (alpha below 1)
-- and no bubble of its own stands there (155 #19). A step-aside for #94 is not part of the rule.
function FairLife.badgeDrawn(npc: Npc): boolean
	local first = npc.visuals[1]
	local alpha = if first then first.LocalTransparencyModifier else 0
	return npc.badge ~= nil and alpha < 1 and os.clock() >= npc.bubbleUntil
end

-- The step-aside pass: the badge stays aside until untilAt (0: not at all) and shows by its own
-- rule otherwise, written only when that changes.
function FairLife.setTagAside(npc: Npc, untilAt: number)
	npc.tagAsideUntil = untilAt
	local badge = npc.badge
	if badge then
		local shown = FairLife.badgeDrawn(npc) and os.clock() >= untilAt
		if badge.Enabled ~= shown then
			badge.Enabled = shown
		end
	end
end

-- The top row's yield (Drop 4.1.1, handoff 179 3.2) ---------------------------------------------

-- A bubble's footprint size: its measured text plus the padding, at most BubbleMaxWidthPx wide;
-- unmeasured, that width and BUBBLE_UNMEASURED_LINES lines of textSize.
local function bubbleSize(measured: Vector2?, textSize: number): (number, number)
	local widest = Balance.RowYield.BubbleMaxWidthPx
	if measured == nil then
		return widest, BUBBLE_UNMEASURED_LINES * textSize + 2 * BUBBLE_PAD_PX
	end
	return math.min(measured.X + 2 * BUBBLE_PAD_PX, widest), measured.Y + 2 * BUBBLE_PAD_PX
end

-- A stack's footprint round its projected anchor (x, y): as wide as its widest bubble, its bubbles'
-- heights and gaps up from BUBBLE_BOTTOM_PX above the anchor, down to the caret's tip.
local function bubbleStack(
	x: number,
	y: number,
	width: number,
	height: number,
	count: number
): (number, number, number, number)
	local bottom = y - BUBBLE_BOTTOM_PX
	local top = bottom - height - BUBBLE_STACK_GAP_PX * (count - 1)
	return x - width / 2, top, x + width / 2, y - BUBBLE_CARET_TIP_PX
end

-- One speaker's live bubbles as one footprint, the expired ones dropped first: none without a Head,
-- with the camera beyond MinimizeDistance (the engine draws only "..." there) or behind the camera.
-- Drop 5.1 (#33): Pip's stand on his voice part, which this also keeps in front of him.
local function bubbleFootprint(
	npc: Npc?,
	config: BubbleChatConfiguration,
	camera: Camera,
	now: number,
	out: ClientState.FootprintSink
)
	if npc == nil then
		return
	end
	local bubbles = npc.bubbles
	while bubbles[1] and bubbles[1].untilAt <= now do
		table.remove(bubbles, 1)
	end
	local head = voiceOf(npc)
	if head == nil or #bubbles == 0 then
		return
	end
	local view = camera.CFrame
	if (head.Position - view.Position).Magnitude > config.MinimizeDistance then
		return
	end
	local top = head.Position + Vector3.new(0, head.Size.Y / 2, 0)
	local anchor = top + view.UpVector * BUBBLE_LIFT_STUDS - view.LookVector * BUBBLE_TOWARD_STUDS
	local point = camera:WorldToScreenPoint(anchor)
	if point.Z <= 0 then
		return
	end
	local width, height = 0, 0
	for _, bubble in bubbles do
		local bubbleWidth, bubbleHeight = bubbleSize(_measured[bubble.text], config.TextSize)
		width = math.max(width, bubbleWidth)
		height += bubbleHeight
	end
	out(KIND_BUBBLE, npc.role, bubbleStack(point.X, point.Y, width, height, #bubbles))
end

-- Drop 4.1.1 (handoff 179 3.2): the host's and the keeper's bubble stacks in GUI space, for the HUD
-- row's yield (Hud.addYieldSource), while the bubble chat is on; at most two a frame.
function FairLife.footprints(out: ClientState.FootprintSink)
	local host, keeper = _host, _keeper
	local speaking = (host ~= nil and #host.bubbles > 0) or (keeper ~= nil and #keeper.bubbles > 0)
	if not speaking then
		return
	end
	local config = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
	local camera = workspace.CurrentCamera
	if config == nil or not config.Enabled or camera == nil then
		return
	end
	local now = os.clock()
	bubbleFootprint(host, config, camera, now, out)
	bubbleFootprint(keeper, config, camera, now, out)
end

-- Pip's beat (Drop 4.1.4, report 206) -----------------------------------------------------------

-- Whether Pip is away on the cat's beat, from his first turn until he is home: his wave waits
-- (keeperWave) and his lines still play.
function FairLife.keeperBusy(): boolean
	return _keeperBeat ~= nil
end

-- Where Pip's feet stand at home and the yaw he faces there (StallCat's lane starts here); nil
-- without him.
function FairLife.keeperHome(): (Vector3?, number)
	local keeper = _keeper
	if keeper == nil then
		return nil, 0
	end
	local _, yaw = keeper.home:ToOrientation()
	return keeper.home.Position - Vector3.new(0, keeper.lift, 0), yaw
end

-- His lane walk: Folk.WalkAnimationId over Idle while the beat's speed is above 0, at that speed /
-- Folk.WalkAnimStudsPerSecond so his feet keep pace; blended in and out over Pip.WalkFadeSeconds.
local function keeperWalk(speed: number)
	local walk = _keeperWalk
	if walk == nil then
		return
	end
	if speed > 0 then
		if not walk.IsPlaying then
			walk:Play(Pip.WalkFadeSeconds)
		end
		walk:AdjustSpeed(speed / Balance.Folk.WalkAnimStudsPerSecond)
	elseif walk.IsPlaying then
		walk:Stop(Pip.WalkFadeSeconds)
	end
end

-- StallCat's call each frame while the cat's beat runs (CatRules.pipAt's pose), or nil. Pip stands
-- where the beat puts him (his feet on the lane, his pivot keeper.lift above them; PivotTo only when
-- he moved), walks while he moves, and the stroke's step takes the beat's lean and reach. nil after
-- a beat sends him home once (his authored pivot) and clears KeeperPet.
function FairLife.keeperPet(beat: PipPose?)
	local keeper = _keeper
	if keeper == nil then
		return
	end
	if beat == nil then
		if _keeperBeat ~= nil then
			_keeperBeat, _keeperPlaced = nil, nil
			keeperWalk(0)
			keeper.model:PivotTo(keeper.home)
			ClientState.setHook(keeper.model, Attr.KeeperPet, KEEPER_AT_HOME)
		end
		return
	end
	_keeperBeat = beat
	local feet = beat.feet + Vector3.new(0, keeper.lift, 0)
	local frame = CFrame.new(feet) * CFrame.Angles(0, beat.yaw, 0)
	local placed = _keeperPlaced
	if placed == nil or not placed:FuzzyEq(frame, KEEPER_PLACE_EPSILON) then
		_keeperPlaced = frame
		keeper.model:PivotTo(frame)
	end
	keeperWalk(beat.speed)
	ClientState.setHook(keeper.model, Attr.KeeperPet, beat.phase)
end

-- A stroke joint's turn at this lean: straight from rest for the waist and the neck; through the
-- arm's lift (at Pip.LiftLean) and over (at Pip.OverLean) turns for the shoulder and the elbow, so
-- his hand rises above the Counter before it reaches over the cat and lowers only once it is back
-- (report 210).
local function leanTurn(entry: StrokeJoint, turn: CFrame, lean: number): CFrame
	local lift, over = entry.lift, entry.over
	if lift == nil or over == nil then
		return NO_TURN:Lerp(turn, lean)
	elseif lean <= Pip.LiftLean then
		return NO_TURN:Lerp(lift, lean / Pip.LiftLean)
	elseif lean <= Pip.OverLean then
		return lift:Lerp(over, (lean - Pip.LiftLean) / (Pip.OverLean - Pip.LiftLean))
	end
	return over:Lerp(turn, (lean - Pip.OverLean) / (1 - Pip.OverLean))
end

-- After the animation step (RunService.PreSimulation): the stroke's turns over the Animator's pose,
-- by the beat's lean (eased in and out over Motion.SettleSeconds) and from A to B by its reach. As
-- FairFolk's head glance: the pose under the last write is kept while the Animator has not written
-- over it, a frame the Animator did not evaluate keeps its last pose and is skipped, and back at
-- rest each joint gets that pose back once.
local function stepStroke()
	local beat = _keeperBeat
	local lean = if beat then beat.lean else 0
	local animator = _keeperAnimator
	if animator == nil or (lean <= 0 and not _strokeWritten) or animator.EvaluationThrottled then
		return
	end
	local reach = if beat then beat.reach else 0
	for _, entry in _strokes do
		local joint = entry.joint
		local current = joint.Transform
		local written = entry.written
		local base = if written and current == written then entry.base or current else current
		if lean <= 0 then
			joint.Transform = base
			entry.base, entry.written = nil, nil
		else
			local turn = entry.from:Lerp(entry.to, reach)
			joint.Transform = base * leanTurn(entry, turn, lean)
			entry.base = base
			entry.written = joint.Transform -- as the joint holds it
		end
	end
	_strokeWritten = lean > 0
end

-- Pip's beat at init: his Animator, his walk track, the four stroke joints (all or none) and the
-- stroke's step. A missing joint is reported once, and he walks to the cat without stroking him.
local function setupKeeperBeat(keeper: Npc)
	ClientState.setHook(keeper.model, Attr.KeeperPet, KEEPER_AT_HOME)
	local humanoid = keeper.humanoid
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	_keeperAnimator = animator
	if animator == nil then
		return
	end
	local animation = Instance.new("Animation")
	animation.Name = WALK_TRACK
	animation.AnimationId = string.format(ANIMATION_FORMAT, Balance.Folk.WalkAnimationId)
	local ok, track = pcall(animator.LoadAnimation, animator, animation)
	if ok and track then
		track.Looped = true
		track.Priority = Enum.AnimationPriority.Movement -- over Idle, never blended with it (154 #1)
		_keeperWalk = track
	end
	for _, row in STROKE_JOINTS do
		local part = keeper.model:FindFirstChild(row.part)
		local joint = if part then part:FindFirstChild(row.joint) else nil
		if joint and joint:IsA("AnimationConstraint") then
			table.insert(_strokes, {
				joint = joint,
				from = CatRules.rotation(row.from),
				to = CatRules.rotation(row.to),
				lift = if row.lift then CatRules.rotation(row.lift) else nil,
				over = if row.over then CatRules.rotation(row.over) else nil,
				base = nil,
				written = nil,
			})
		end
	end
	if #_strokes < #STROKE_JOINTS then
		table.clear(_strokes)
		warn(
			"FairLife: the keeper lacks a stroke joint (UpperTorso.Waist, Head.Neck, "
				.. "LeftUpperArm.LeftShoulder, LeftLowerArm.LeftElbow); he does not stroke the cat"
		)
		return
	end
	RunService.PreSimulation:Connect(function()
		local stepped, err = pcall(stepStroke)
		if not stepped and not _strokeWarned then
			_strokeWarned = true
			warn("FairLife: the keeper's stroke step failed: " .. tostring(err))
		end
	end)
end

-- Loops -------------------------------------------------------------------------------------

local function stepNpc(npc: Npc, now: number)
	local fade = npc.fade
	if fade then
		local alpha = math.clamp((now - fade.startAt) / Npc.FadeSeconds, 0, 1)
		setVisible(npc, fade.from + (fade.to - fade.from) * alpha)
		if alpha >= 1 then
			npc.fade = nil
			if fade.done then
				fade.done()
			end
		end
	end
	local stroll = npc.stroll
	if stroll then
		local alpha = math.clamp((now - stroll.startAt) / Npc.StrollSeconds, 0, 1)
		npc.model:PivotTo(stroll.from:Lerp(stroll.to, alpha))
	end
	local turn = npc.turn
	if turn then
		local settle = Balance.Motion.SettleSeconds
		if now < turn.backAt then
			local alpha = math.clamp((now - turn.startAt) / settle, 0, 1)
			npc.model:PivotTo(turn.from:Lerp(turn.to, alpha))
		else
			local alpha = math.clamp((now - turn.backAt) / settle, 0, 1)
			npc.model:PivotTo(turn.to:Lerp(npc.home, alpha))
			if alpha >= 1 then
				npc.turn = nil
			end
		end
	end
end

-- Every frame: fades, the stroll, turning fairgoers and the bunting sway (Drop 4.1.4: the cat is
-- StallCat's, which hands Pip's beat to keeperPet).
function FairLife.onRender(_dt: number)
	local now = os.clock()
	for _, npc in _npcs do
		if npc.fade or npc.stroll or npc.turn then
			stepNpc(npc, now)
		end
	end
	local period = 2 * Balance.Motion.FloatSeconds
	for _, line in _bunting do
		local angle = math.rad(BUNTING_DEGREES)
			* math.sin((now + line.phase) * 2 * math.pi / period)
		line.part.CFrame = line.base * CFrame.fromAxisAngle(line.axis, angle)
	end
	local keeper = _keeper
	if keeper and #keeper.bubbles > 0 then
		placeVoice(keeper) -- Drop 5.1 (#33): his lines follow him along his lane
	end
end

-- Drop 4: a fall variety in its first day on sale (from its release, on the season clock), or nil.
local function newVariety(): Content.Crop?
	local now = ClientState.seasonNow()
	for _, crop in Content.Crops do
		local release = crop.availableFrom
		if
			crop.season ~= nil
			and release > 0
			and now >= release
			and now < release + NEW_VARIETY_SECONDS
			and ClientState.isCropOnSale(crop)
		then
			return crop
		end
	end
	return nil
end

-- Once per server second: waiting lines, Idle phases still to start, and the keeper notices the
-- player (a new visit: wave and hello, or during a fall variety's first day its name).
function FairLife.onSecond()
	local now = os.clock()
	for _, npc in _npcs do
		if npc.pending then
			tryLine(npc, now)
		end
		if not npc.phased then
			phaseIdle(npc)
		end
	end
	local keeper = _keeper
	if keeper == nil then
		return
	end
	local near = ClientState.flatDistance(keeper.home.Position) <= Npc.WaveStuds
	if near and not _keeperNear then
		_thankedThisVisit = false
		keeperWave()
		local fresh = newVariety()
		if fresh then
			FairLife.say(ROLE_KEEPER, LINE_KEEPER_NEW, { crop = fresh.displayName })
		else
			FairLife.say(ROLE_KEEPER, LINE_KEEPER_HELLO)
		end
	end
	_keeperNear = near
end

-- Ambient life ------------------------------------------------------------------------------

-- A light breathes +-BREATHE_BRIGHTNESS over BREATHE_SECONDS around its base, or around base x
-- Season.LanternNightBrightness while Lantern Night boosts the lanterns; a restart replaces the
-- running breath.
local function breathe(lantern: Lantern)
	local running = lantern.tween
	if running then
		running:Cancel()
	end
	local light = lantern.light
	if light.Parent == nil then
		return -- its piece left the client (a parked dressing piece)
	end
	local factor = if _lanternBoost then Balance.Season.LanternNightBrightness else 1
	local base = lantern.base * factor
	light.Brightness = base - BREATHE_BRIGHTNESS
	lantern.tween =
		Fx.tween(light, "float", { Brightness = base + BREATHE_BRIGHTNESS }, BREATHE_SECONDS)
end

-- Lantern Night (Drop 4 A3, Client.FairEvents): the fair's lantern lights (every PointLight under
-- the Map, client-local) breathe at Season.LanternNightBrightness x their base while on. Each light
-- takes its new breath after its own random delay within BREATHE_SECONDS, so the lights keep
-- breathing out of step (A7) instead of restarting together.
function FairLife.lanternBoost(on: boolean)
	if on == _lanternBoost then
		return
	end
	_lanternBoost = on
	for _, lantern in _lanterns do
		if lantern.started then
			lantern.token += 1
			local token = lantern.token
			task.delay(_rng:NextNumber(0, BREATHE_SECONDS), function()
				if lantern.token == token then
					breathe(lantern)
				end
			end)
		end
	end
end

local function startAmbient()
	local decor = ClientState.mapChild(BUNTING_PATH)
	for _, child in if decor then decor:GetChildren() else {} do
		if
			child:IsA("BasePart")
			and string.sub(child.Name, 1, #BUNTING_PREFIX) == BUNTING_PREFIX
		then
			local size = child.Size
			local axis = if size.X >= size.Y and size.X >= size.Z
				then Vector3.xAxis
				elseif size.Z >= size.Y then Vector3.zAxis
				else Vector3.yAxis
			table.insert(_bunting, {
				part = child,
				base = child.CFrame,
				axis = axis,
				phase = _rng:NextNumber(0, Balance.Motion.FloatSeconds),
			})
		end
	end
	local map = workspace:FindFirstChild("Map")
	for _, light in if map then map:GetDescendants() else {} do
		if light:IsA("PointLight") then
			local lantern: Lantern =
				{ light = light, base = light.Brightness, started = false, token = 0 }
			table.insert(_lanterns, lantern)
			task.delay(_rng:NextNumber(0, BREATHE_SECONDS), function()
				lantern.started = true
				breathe(lantern)
			end)
		end
	end
	for _, path in LEAF_SOURCES do
		local source = ClientState.mapPart(path)
		local leaves = if source then Fx.attach("DriftLeaves", source) else nil
		if leaves and source then
			for _, emitter in leaves:GetChildren() do
				emitter.Parent = source -- an emitter under the part fills its volume (Box area)
			end
			leaves:Destroy()
		end
	end
	Sfx.startAmbience(ClientState.mapPart({ "Hub", "WeighStage", "ScalePlatform" }))
end

-- Drop 5.1 (#33): Pip's voice part, from his counter's box and the CustomerMark (the customer's
-- side); without either, or without Workspace.ClientFx.People, his lines stay on his Head.
local function setupKeeperVoice()
	local counter = ClientState.mapPart(COUNTER_PATH)
	local mark = ClientState.customerMark()
	local folder = ClientState.find(workspace:FindFirstChild(CLIENT_FX), VOICE_FOLDER, "Folder")
	if counter == nil or mark == nil or folder == nil then
		return
	end
	local out = (mark.Position - counter.Position) * Vector3.new(1, 0, 1)
	if out.Magnitude < MIN_LOOK then
		return
	end
	out = out.Unit
	local frame, size = counter.CFrame, counter.Size
	local depth = math.abs(out:Dot(frame.RightVector)) * size.X / 2
		+ math.abs(out:Dot(frame.UpVector)) * size.Y / 2
		+ math.abs(out:Dot(frame.LookVector)) * size.Z / 2
	_voiceOut = out
	_voiceFace = counter.Position + out * depth
	local voice = Instance.new("Part")
	voice.Name = VOICE_NAME
	voice.Size = Vector3.one * VOICE_SIZE
	voice.Transparency = 1
	voice.Anchored = true
	voice.CanCollide = false
	voice.CanQuery = false
	voice.CanTouch = false
	voice.CastShadow = false
	voice.Parent = folder
	_keeperVoice = voice
end

function FairLife.init()
	local assets = ReplicatedStorage:FindFirstChild(ASSETS)
	local ui = ClientState.find(assets, ASSETS_UI, "Folder")
	_badgeTemplate = ClientState.find(ui, BADGE_TEMPLATE, "BillboardGui")
	if _badgeTemplate == nil then
		warn("FairLife: ReplicatedStorage.Assets.Ui.FolkBadge is missing; the names stay as before")
	end
	styleBubbles(ui)
	for _, tagged in CollectionService:GetTagged(Content.Tags.FairNpc) do
		if tagged:IsA("Model") then
			local npc = setup(tagged)
			table.insert(_npcs, npc)
			if npc.role == ROLE_HOST then
				_host = npc
			elseif npc.role == ROLE_KEEPER then
				_keeper = npc
			end
			if npc.badge and (npc.role == ROLE_HOST or npc.role == ROLE_KEEPER) then
				table.insert(_badged, npc) -- Drop 4.1.3 (#94): FolkTalk's step-aside pass
			end
		end
	end
	local keeper = _keeper
	if keeper then
		setupKeeperBeat(keeper) -- Drop 4.1.4: Pip's walk to the cat and his stroke
		setupKeeperVoice() -- Drop 5.1 (#33)
	end
	_podiumMark = ClientState.mapPart(PODIUM_MARK_PATH)
	local hud = ClientState.guis().HudGui
	for _, name in HUD_ROW do
		local element = ClientState.find(hud, name, "GuiObject")
		if element then
			table.insert(_hudRow, element)
		end
	end
	_marker = ClientState.find(hud, CAPTION_PATH[1], "GuiObject")
	_caption = ClientState.find(_marker, CAPTION_PATH[2], "GuiObject")
	_captionFace = ClientState.find(_caption, CAPTION_PATH[3], "GuiObject")
	_eventChip = ClientState.find(hud, "EventChip", "GuiObject")
	local bubbles = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
	if bubbles == nil or not bubbles.Enabled then
		warn("FairLife: BubbleChatConfiguration is off; the fair's people stay silent")
	end
	ClientState.on(ClientState.Section.Tutorial, function()
		if _greeting and ClientState.step() >= Content.TutorialSteps.Planted then
			FairLife.endGreet()
		end
	end)
	startAmbient()
end

return FairLife
