--!strict
--[[
	CosmeticFx (client)
	===================
	Every Slice 11 effect a client draws, under one budget (roblox-architect-slice11-vfx.md decisions 5-12, Client:
	CosmeticFx): the hub's auras, the Void trail's star stream, the Mythic and Legendary hat and cape effects, the kill
	and win effects the server sends, and the dressing room's previews. Display only: nothing here is sent to the
	server. ClientMain starts it only while Theme.KitArt is on, and Init does nothing unless KitAssets.Enabled(); every
	scan and every play asks again, so with the switch or its override off it draws nothing and drops what it holds.
	Scenes: "Room" while the local player's camera-away attribute (Config.Anim.Polish.CutsceneAttribute: the dressing room
	and the chest reveal) is true, else "Match" while its Mode attribute is set, else "Hub".
	Every Theme.Fx.Cos.RankSeconds it reads each character (and Studio fixture): its root, its worn hat and cape KitKeys
	(Shared.CosFx.Pick: one item effect a player), its owner's Cos_DropTrail and Cos_Aura. One ledger a scan
	(Shared.CosFx.Allocate, roblox-architect-s11-f2-budgets.md D2) gives every aura, stream and item a tier within the
	scene's cap: everyone in Range starts at Min (an effect's lead emitter alone), then Theme.Fx.Cos.Ladder upgrades you
	first, then the nearest. Auras are candidates in the hub only, streams not on a low-end device; the room turns every
	town effect off (yours too), and a win effect turns the streams off (and clears them) until its FxSeconds +
	WinFx.PauseExtra, the items too only when Item.PauseAtWin; in a match the ledger reserves the KillFx quota's worst
	(and the WinFx's while it plays). A tier rises only after Ladder.UpgradeHoldSeconds of the ledger wanting it (yours at
	once) and falls at once, and at most Ladder.AttachPerScan entries attach a scan (yours at once), so the applied tiers
	never pass the ledger's (D4). Then the screen's flash pass (D6): Theme.Fx.MaxFlashesPerSecond less the playing
	KillFx's and WinFx's FxFlashes, spent on your trail and item first (Ladder.FlashKinds), then by distance; an entry
	that does not fit is flash-muted (its Flash emitters at 0, the rest at its tier). Emitters are cloned when an effect
	first leaves Off (Size keys x SizeScale; a velocity-oriented card at Speed 0, which the engine never draws, at
	OrientedMinSpeed: R2-S11-AURADRAW) and destroyed DetachSeconds after it went Off; a tier change only sets the rate
	(the tier's rate, LowRate or x Item.LowEndRate on a low-end device; Min: the lead's own low-end rate, the rest 0: the
	emitter's Rate, or a driven lead's DrivenRate) and Enabled = rate > 0, so nothing pops. One Heartbeat runs it all
	(never RenderStepped): the scan, the item orbits of Full and Quiet entries (the mythic-fx-spec section 5 item 4
	formulas), the driven leads' clock, the volumes' follow and Win_Beam's fade, one Transparency over FadeSeconds (step
	2 issue #3).
	Volumes (R2-S11-MOTEPOINT, roblox-architect-s11-auradraw.md D2-D3): an Aura or WinFx emitter with a Shared.CosFx.Volume
	plan (its Shape attribute at least Theme.Fx.Cos.Volume.MinExtent across) emits from an invisible, anchored client part
	instead of its holder Attachment: Prefix .. "Volume_<template Attachment>", sized and shaped by the plan, in the client
	Folder Workspace.<Prefix .. Volume.Folder> (outside every character, never welded). cloneAttachment alone makes one, its
	CFrame set before any Emit; every holder Attachment is still made and is the volume's anchor; each Heartbeat, after
	the orbits, one workspace:BulkMoveTo puts every volume whose part and anchor are parented on the anchor's world frame
	lifted by the plan's Lift. A volume goes with its entry (destroyHolders: Off past DetachSeconds, a host gone, a
	remade entry, dropAll, _SetFeet, _ClearFixtures, the room's clear) or its one-shot (endShot). Init makes the Folder,
	so with the switch off there is no Folder, no part and no follow.
	Driven leads (R2-S11-QUALITYTHIN, roblox-architect-s11-auradraw.md D7-D9; P-EMIT: Emit ignores the graphics level,
	which thins a Rate emitter to about Rate x level / 21): a town or room entry's lead (CosFx.IsLead) of a
	Theme.Fx.Cos.Lead.Driven kind (Aura: its AuraRing_ ring; Item: its Body or Accent) runs at Rate 0 with its tier
	rate as the row's DrivenRate and the emitter's Lead.RateAttribute attribute, Enabled while that rate is above 0.
	Each Heartbeat, after the orbits, its Carry gains DrivenRate x dt up to Lead.MaxCarry and its whole cards are emitted
	(at most MaxCarry a step, so no hitch or sleep bunches them): a slow device draws it as a fast one does. Leaving rate
	0 it starts at MaxCarry (its first card at once); a tier change keeps its Carry. Every other emitter keeps the
	engine's Rate (it still thins on a slow device), and the one-shots only burst. The ledger is unchanged: a driven
	lead costs its tier rate x Lifetime.Max (TemplateLive), the steady state the clock makes.
	Kill effects (KillFx_Play: index, spot) play only in a match, before your win effect, two at a time: each template
	Attachment is cloned straight under workspace.Terrain at CFrame.new(spot) * its own CFrame (step 2 issue #2), named
	Prefix .. "Kill_<n>_<name>". Win effects (WinFx_Play: index, character) play one at a time on the winner's root (Feet:
	the template's frame on the rig's soles, feetOf). Each burst emitter emits EmitCount (LowCount on low-end) at each
	EmitAt (a volume's later EmitAt only while its anchor holder is parented: a host gone takes it), and everything goes
	at FxSeconds + ClearPad; a flashing one (FxFlashes above 0) is counted, and the scan run, before its first Emit, and
	its end runs the scan again. A payload that is not an index into CosFx.Order, a finite spot, or a player's character
	in Workspace is dropped silently and counted (dropped.Malformed).
	Every instance it makes is named Theme.Fx.Cos.Prefix .. something.
	  Init()                         once (see above); loads Controllers.FxProbe in Studio
	  Strip(model)                   destroys every descendant named Prefix..*; the count
	  SyncPreview(model, dress)      the room's clone: its aura, trail stream and item effect at Full (dress: slot -> id),
	                                 then the room's flash pass (G5): MaxFlashesPerSecond less the playing previews'
	                                 FxFlashes, spent first-fit on the clone's entries, the slot tried on last first
	                                 (the one effect slot whose id changed since the last call on this clone; cleared
	                                 with the room by ClearPreview or a new clone), then Ladder.FlashKinds; a flashing
	                                 preview takes its share before its first Emit and gives it back when it ends
	  PlayPreview(slot, id, at)      the room's KillFx at a CFrame (on Terrain) or WinFx on a Model; replaces that slot's
	                                 previous preview at once; true when it played
	  ClearPreview()                 every room preview gone; the instances destroyed
	  Debug()                        { scene, lowEnd, paused, live, cap, counts, entries, dropped, winUntil, orbitMoves,
	                                 room, received, played, ledger, tiers, flashes, emittersOn, largeCards, inRange,
	                                 held, attachWaiting, volumes, leads }; live is the sum of what plays now: each entry's
	                                 cost at its tier (the TemplateLive numbers the ledger spends) and each shot's Fx*
	                                 budget (Low on a low-end device), so live <= ledger.spent + the shots, within cap;
	                                 ledger { cap, reserve, floor, spent, hardStop, granted } and flashes { budget, used,
	                                 muted, playing } are the last scan's; a town row adds distance, flashes and muted, a
	                                 room row flashes and muted, every row volumes (its parented volume parts), a town or
	                                 room row leadRate (its driven lead's DrivenRate; 0 when it has none) and leadEmits
	                                 (the cards the clock has emitted for it); roomFlashes { budget, used, muted, recent }
	                                 is the room pass's; volumes { town, room, shots, folder, moved }: the parented volume
	                                 parts of the town entries, the room entries and the one-shots, the Folder's children,
	                                 and the parts the last follow moved; leads { driven, emits, off }: the driven leads
	                                 running now (a DrivenRate above 0, the town's and the room's), every card the clock
	                                 has emitted, and Studio's RateLeads break; largeCards reads a driven lead's DrivenRate
	Studio only: _Break(name, on) (AuraInMatch, ItemFullEveryone, NoKillCap, NoWinPause, NoFlashGuard, PointMotes:
	every emitter on its holder Attachment, as before the volumes; RateLeads: every lead on the engine's Rate, as before
	the clock; a change to either drops the town, which attaches again, and a room entry reads both as it is made),
	_SetLowEnd(on?), _AddFixture(model, dress), _ClearFixtures(), _Receive(kind, ...) (the remote's own handler),
	_SetFeet(above?) (every Feet frame that many studs under the root; nil: the rig's own), _HoldersOf(host, kind) (an
	Aura, Stream or Item entry's holder Attachments and volume parts on that host, the town's, else the room's; WinFx:
	the newest playing one-shot on a host of that name, its holder Attachments and volume parts; {} when there is none).
]]

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local CosFx = require(Shared:WaitForChild("CosFx"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local Wear = require(Shared:WaitForChild("Wear"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))

local player = Players.LocalPlayer
local COS_FX = Theme.Fx.Cos
local CAPS = COS_FX.Caps
local ITEM = COS_FX.Item
local WIN = COS_FX.WinFx
local LADDER = COS_FX.Ladder
local MAX_FLASHES = Theme.Fx.MaxFlashesPerSecond
local PREFIX = COS_FX.Prefix
local KIT_ATTR = Theme.KitArt.Attributes
local CUTSCENE_ATTRIBUTE = Config.Anim.Polish.CutsceneAttribute
local MODE_ATTRIBUTE = "Mode" -- set by the server while the player is in a match
local HAT_NAME = Config.Meta.Character.HatName
local CAPE_NAME = Wear.WornName("Cape") :: string
local TRAIL_NAME = Theme.Wardrobe.Wear.Trail.Name
local ROOT_NAME = "HumanoidRootPart"
local HUB, MATCH, ROOM = "Hub", "Match", "Room"
local FULL, QUIET, MIN, OFF = CosFx.Tiers.Full, CosFx.Tiers.Quiet, CosFx.Tiers.Min, CosFx.Tiers.Off
local TIER_RANK: { [string]: number } = { Off = 0, Min = 1, Quiet = 2, Full = 3 }
local AURA, STREAM, ITEM_KIND = "Aura", "Stream", "Item"
-- A dress slot's entry kind: the room's try-ons that move its flash order (G5); other slots (KillFx, WinFx, a title)
-- leave it.
local SLOT_KINDS: { [string]: string } =
	{ Aura = AURA, DropTrail = STREAM, Head = ITEM_KIND, Cape = ITEM_KIND }
local KILL_SLOT, WIN_SLOT = "KillFx", "WinFx"
local NAME_AURA = PREFIX .. "Aura"
local NAME_STREAM = PREFIX .. "Stream"
local NAME_ITEM = PREFIX .. "Item"
local NAME_KILL = PREFIX .. "Kill_"
local NAME_WIN = PREFIX .. "Win_"
local VOLUME = COS_FX.Volume
local NAME_VOLUME = PREFIX .. "Volume_" -- then the template Attachment's name
local FOLDER_NAME = PREFIX .. VOLUME.Folder -- the volumes' client Folder under Workspace
-- An entry kind's template KitSlot: what CosFx.Volume is asked about.
local SLOT_OF: { [string]: string } =
	{ [AURA] = AURA, [STREAM] = "DropTrail", [ITEM_KIND] = "ItemFx" }
local LEAD = COS_FX.Lead -- R2-S11-QUALITYTHIN: the lead kinds the Heartbeat clock emits (Driven by entry kind)
local STREAM_ATTRIBUTE = "Stream" -- the Void trail template's client-only attachment
local EMIT_SEPARATOR = ";"
local TWO_PI = 2 * math.pi
local FLASH_SLACK = 1e-9 -- the ceil's float slack (as CosFx.TemplateFlashes)
local POINT_MOTES = "PointMotes" -- the Studio break that keeps every emitter on its holder Attachment
local RATE_LEADS = "RateLeads" -- the Studio break that keeps every lead on the engine's Rate (no clock)
local BREAKS: { [string]: boolean } = {
	AuraInMatch = true,
	ItemFullEveryone = true,
	NoKillCap = true,
	NoWinPause = true,
	NoFlashGuard = true,
	[POINT_MOTES] = true,
	[RATE_LEADS] = true,
}

-- An emitter's rates: Full and Quiet, its LowRate (nil: x Item.LowEndRate on a low-end device), and Min's (the lead's
-- own low-end rate; 0 for every other emitter). Flash: a flash pass may mute it. Driven: a lead the clock emits
-- (R2-S11-QUALITYTHIN) at DrivenRate, its tier rate (its Rate stays 0); Carry: the part of a card it has saved up.
type Emitter = {
	Emitter: ParticleEmitter,
	Full: number,
	Quiet: number,
	LowRate: number?,
	Lead: boolean,
	Flash: boolean,
	MinRate: number,
	Driven: boolean,
	DrivenRate: number,
	Carry: number,
}
-- A template's numbers, cached per template key: its TemplateLive costs and TemplateFlashes per tier on each path, and
-- whether its lead is a large soft card (a Size key at Ladder.LargeCardStuds or more, after SizeScale).
type TierCosts = { Full: number, Quiet: number, Min: number }
type TemplateInfo = {
	Template: Folder,
	Costs: { [boolean]: TierCosts },
	Flashes: { [boolean]: { [string]: number } },
	Large: boolean,
}
type Orbit = {
	Attachment: Attachment,
	Rest: CFrame,
	R: number,
	Degs: number,
	Plane: string,
	Tilt: number,
}
-- A volume (D3): its anchored part in the Folder, the holder Attachment it follows, and the plan's Lift above it.
type Volume = { Part: BasePart, Anchor: Attachment, Lift: CFrame }
type Entry = {
	Kind: string,
	Id: string,
	Host: Model, -- the character
	Part: BasePart, -- what the attachments sit on: the root, or an item's Shell or Row part
	Worn: Instance?, -- an item's worn hat or cape (a re-dress replaces it)
	Template: Folder,
	Budget: CosFx.Budget,
	Costs: { [boolean]: TierCosts }, -- the template's cached TemplateLive costs (TemplateInfo)
	Flashes: { [boolean]: { [string]: number } }, -- and its TemplateFlashes
	Large: boolean, -- its lead is a large soft card
	Tier: string, -- the applied tier
	FlashMuted: boolean, -- the flash pass zeroed its Flash emitters
	DueTier: string?, -- a higher tier the ledger has wanted since DueSince (the upgrade hold)
	DueSince: number?,
	Own: boolean, -- the last scan's: on your character
	Distance: number, -- from you
	Seq: number, -- the scan's tie-break
	Holders: { Attachment },
	Volumes: { Volume }, -- its emitters' volumes, anchored on its holders
	Emitters: { Emitter },
	Orbits: { Orbit },
	OffSince: number?,
	LowEnd: boolean,
	Room: boolean,
	LeadEmits: number, -- the cards the clock has emitted for its driven lead
}
type Shot = {
	Kind: string,
	Id: string,
	Budget: CosFx.Budget,
	Flashes: number, -- ceil(FxFlashes): what it takes from the screen's flash pass while it plays (not a preview)
	Instances: { Instance }, -- everything it made (its volume parts too): endShot destroys them
	Volumes: { Volume },
	Beams: { { Beam: Beam, Fade: NumberSequence, Seconds: number } },
	Started: number,
	Ends: number,
	LowEnd: boolean,
	Token: number,
	Preview: boolean,
	Emitted: number, -- the particles its bursts emitted so far (C134 KillClient's low-end reading)
	Host: string?, -- a WinFx: the character it plays on
}
type Fixture = { Model: Model, Dress: { [string]: string } }

local CosmeticFx = {}

local initialized = false
local running = false
local entries: { [Model]: { [string]: Entry } } = {}
local roomEntries: { Entry } = {}
local shots: { Shot } = {}
local previews: { [string]: Shot } = {}
local fixtures: { Fixture } = {}
local breaks: { [string]: boolean } = {}
local lowOverride: boolean? = nil
local feetOverride: number? = nil -- Studio: _SetFeet's studs from the root down to the Feet frame
local winUntil = 0
local nextScan = 0
local shotToken = 0
local orbitMoves = 0
local clears = 0 -- streams cleared at a win's start (decision 10); a tier change never clears
local lastWin: { [string]: any }? = nil
local dropped: { [string]: number } = {}
local received = { KillFx = 0, WinFx = 0 }
local played = { KillFx = 0, WinFx = 0 }
local templateInfo: { [string]: TemplateInfo } = {} -- by template key
-- The last scan's readings, for Debug.
local lastLedger: CosFx.Ledger? = nil
local lastFlashes = { budget = MAX_FLASHES, used = 0, muted = 0, playing = 0 }
local lastHeld, lastWaiting, lastInRange = 0, 0, 0
-- The room session (G5): the clone SyncPreview last dressed, that dress, and the effect slot tried on last; the room
-- pass's last reading.
local roomModel: Model? = nil
local roomDress: { [string]: string } = {}
local roomRecent: string? = nil
local lastRoomFlashes = { budget = MAX_FLASHES, used = 0, muted = 0 }
-- The volumes (D3): the client Folder, and the follow's two arrays, reused every Heartbeat; the last follow's count.
local volumeFolderRef: Folder? = nil
local followParts: { BasePart } = {}
local followFrames: { CFrame } = {}
local followMoved = 0
-- The driven leads' clock (R2-S11-QUALITYTHIN): every card it has emitted, and the last Heartbeat's time (dt's start).
local leadEmits = 0
local lastStep: number? = nil

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function isLowEnd(): boolean
	if lowOverride ~= nil then
		return lowOverride
	end
	return RewardFx.IsLowEnd()
end

local function sceneNow(): string
	if player:GetAttribute(CUTSCENE_ATTRIBUTE) == true then
		return ROOM
	elseif player:GetAttribute(MODE_ATTRIBUTE) ~= nil then
		return MATCH
	end
	return HUB
end

local function capOf(scene: string, lowEnd: boolean): number
	local cap = if scene == MATCH then CAPS.Match else CAPS.Hub
	return cap * (if lowEnd then CAPS.LowEndShare else 1)
end

local function drop(reason: string)
	dropped[reason] = (dropped[reason] or 0) + 1
end

local function numberAttr(inst: Instance, name: string): number?
	local value = inst:GetAttribute(name)
	return if type(value) == "number" and value == value then value else nil
end

local function rootOf(model: Instance?): BasePart?
	local root = if model then model:FindFirstChild(ROOT_NAME) else nil
	return if root and root:IsA("BasePart") then root else nil
end

-- A rig's soles in its root's frame, where a template's Feet frame (feet at 0) sits: CharacterRig.RootCenterY() studs
-- under the root (Config's rig: the legs, HipHeight and half the root), at the model's scale. That is where the engine
-- stands every player and bot (C39) and where WardrobeStage stands the room's clone (R2-S11-AURAFEET: Slice 11's 3.4
-- was the effect tool's rig, 0.15 too deep, and buried every aura). Crouch moves joints, never the root.
local function feetOf(model: Model): CFrame
	local above = feetOverride or CharacterRig.RootCenterY() * model:GetScale()
	return CFrame.new(0, -above, 0)
end

-- A one-shot's live particles at a tier, by its template's Fx* budget.
local function budgetAt(budget: CosFx.Budget, tier: string, lowEnd: boolean): number
	if tier == FULL then
		return if lowEnd then budget.Low else budget.Live
	elseif tier == QUIET then
		return if lowEnd then budget.LowQuiet else budget.Quiet
	end
	return 0
end

-- A cached cost at a tier (Off 0).
local function costAt(costs: TierCosts, tier: string): number
	if tier == FULL then
		return costs.Full
	elseif tier == QUIET then
		return costs.Quiet
	elseif tier == MIN then
		return costs.Min
	end
	return 0
end

-- A town or room entry's live particles at its applied tier: the cached cost the ledger spent (Min's too).
local function entryLive(entry: Entry): number
	return costAt(entry.Costs[entry.LowEnd], entry.Tier)
end

-- A template's cached numbers (TemplateInfo), worked out once per template key and again if the Folder is replaced.
local function infoOf(template: Folder): TemplateInfo
	local key = template.Name
	local cached = templateInfo[key]
	if cached and cached.Template == template then
		return cached
	end
	local costs: { [boolean]: TierCosts } = {}
	local flashes: { [boolean]: { [string]: number } } = {}
	for _, lowEnd in { false, true } do
		costs[lowEnd] = {
			Full = CosFx.TemplateLive(template, FULL, lowEnd),
			Quiet = CosFx.TemplateLive(template, QUIET, lowEnd),
			Min = CosFx.TemplateLive(template, MIN, lowEnd),
		}
		flashes[lowEnd] = {
			[FULL] = CosFx.TemplateFlashes(template, FULL, lowEnd),
			[QUIET] = CosFx.TemplateFlashes(template, QUIET, lowEnd),
			[MIN] = CosFx.TemplateFlashes(template, MIN, lowEnd),
			[OFF] = 0,
		}
	end
	local large = false
	for _, inst in template:GetDescendants() do
		if inst:IsA("ParticleEmitter") and CosFx.IsLead(inst) then
			for _, point in inst.Size.Keypoints do
				large = large or point.Value * COS_FX.SizeScale >= LADDER.LargeCardStuds
			end
		end
	end
	local made: TemplateInfo =
		{ Template = template, Costs = costs, Flashes = flashes, Large = large }
	templateInfo[key] = made
	return made
end

-- A disabled copy of a template emitter with Theme.Fx.Cos.SizeScale applied to its Size keys. A velocity-oriented card
-- (VelocityPerpendicular or VelocityParallel) whose Speed is exactly 0 (Min and Max) has no velocity to face and the
-- engine draws nothing, so the copy takes Theme.Fx.Cos.OrientedMinSpeed (R2-S11-AURADRAW: every aura ring and every
-- kill and win ring). Any other range moves, a negative one too (against EmissionDirection), and is copied as filed.
local function cloneEmitter(source: ParticleEmitter): ParticleEmitter
	local e = source:Clone()
	e.Enabled = false
	local orientation = source.Orientation
	local speed = source.Speed
	if
		(
			orientation == Enum.ParticleOrientation.VelocityPerpendicular
			or orientation == Enum.ParticleOrientation.VelocityParallel
		)
		and speed.Min == 0
		and speed.Max == 0
	then
		e.Speed = NumberRange.new(COS_FX.OrientedMinSpeed)
	end
	local scale = COS_FX.SizeScale
	if scale ~= 1 then
		local keys: { NumberSequenceKeypoint } = {}
		for _, key in source.Size.Keypoints do
			table.insert(
				keys,
				NumberSequenceKeypoint.new(key.Time, key.Value * scale, key.Envelope * scale)
			)
		end
		e.Size = NumberSequence.new(keys)
	end
	return e
end

type Pair = { Emitter: ParticleEmitter, Source: ParticleEmitter }

-- The volumes' client Folder under Workspace (Archivable false), made if it is gone.
local function volumeFolder(): Folder
	local folder = volumeFolderRef
	if folder and folder.Parent == workspace then
		return folder
	end
	local found = workspace:FindFirstChild(FOLDER_NAME)
	if found and found:IsA("Folder") then
		volumeFolderRef = found
		return found
	end
	local made = Instance.new("Folder")
	made.Name = FOLDER_NAME
	made.Archivable = false
	made.Parent = workspace
	volumeFolderRef = made
	return made
end

-- One emitter's volume (D3): the copy takes the plan's shape, then sits in an anchored, invisible part with no
-- collision, touch, query or shadow, the plan's Size, at `world` (the holder's world frame, worked out before the holder
-- is parented) lifted by the plan's Lift, in the Folder; the part is whole before it is parented, so before any Emit.
local function makeVolume(
	emitter: ParticleEmitter,
	plan: CosFx.VolumePlan,
	holder: Attachment,
	world: CFrame,
	attachmentName: string
): Volume
	emitter.Shape = plan.Shape
	emitter.ShapePartial = plan.Partial
	emitter.ShapeStyle = plan.Style
	emitter.ShapeInOut = plan.InOut
	local lift = CFrame.new(0, plan.Lift, 0)
	local part = Instance.new("Part")
	part.Name = NAME_VOLUME .. attachmentName
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Massless = true
	part.Transparency = 1
	part.Archivable = false
	part.Size = plan.Size
	part.CFrame = world * lift
	emitter.Parent = part
	part.Parent = volumeFolder()
	return { Part = part, Anchor = holder, Lift = lift }
end

-- A template Attachment's copy (its emitters too) on `parent` at `frame`, named `name`; each copy with its source. An
-- emitter with a CosFx.Volume plan for `slot` (the template's KitSlot) goes in its own volume part, anchored on the
-- holder (Studio's PointMotes break, or a controller that is not running, keeps it on the holder); every other one goes
-- on the holder, which is made in every case.
local function cloneAttachment(
	source: Attachment,
	parent: Instance,
	frame: CFrame,
	name: string,
	slot: string
): (Attachment, { Pair }, { Volume })
	local holder = Instance.new("Attachment")
	holder.Name = name
	holder.CFrame = frame
	local world = if parent:IsA("BasePart") then parent.CFrame * frame else frame
	local made: { Pair } = {}
	local volumes: { Volume } = {}
	for _, child in source:GetChildren() do
		if child:IsA("ParticleEmitter") then
			local e = cloneEmitter(child)
			local plan = if breaks[POINT_MOTES] or not running
				then nil
				else CosFx.Volume(child, slot)
			if plan then
				table.insert(volumes, makeVolume(e, plan, holder, world, source.Name))
			else
				e.Parent = holder
			end
			table.insert(made, { Emitter = e, Source = child })
		end
	end
	holder.Parent = parent
	return holder, made, volumes
end

-- The rates an emitter takes: Full and Quiet, and its LowRate (nil: x Item.LowEndRate on a low-end device).
local function ratesOf(source: ParticleEmitter): (number, number, number?)
	local loop = numberAttr(source, "Rate") or source.Rate
	local full = numberAttr(source, "RateFull") or loop
	local quiet = numberAttr(source, "RateQuiet") or loop
	return full, quiet, numberAttr(source, "LowRate")
end

-- Each emitter's rate at a tier on this path: Full or Quiet as ratesOf says; Min the lead's MinRate on both paths, never
-- halved again (every other emitter 0); a flash-muted entry's Flash emitters 0; Off 0. A driven lead takes it as its
-- DrivenRate (and the Lead.RateAttribute attribute) at Rate 0, for the clock (driveLeads); leaving rate 0 it starts at
-- Lead.MaxCarry, so its first card comes at once, and any other change keeps its Carry. Every other emitter takes it
-- as its Rate, as before the clock.
local function applyRates(entry: Entry, tier: string, lowEnd: boolean, muted: boolean)
	for _, row in entry.Emitters do
		local rate = 0
		if tier == MIN then
			rate = row.MinRate
		elseif tier == FULL or tier == QUIET then
			local base = if tier == FULL then row.Full else row.Quiet
			rate = if not lowEnd
				then base
				elseif row.LowRate ~= nil then row.LowRate
				else base * ITEM.LowEndRate
		end
		if muted and row.Flash then
			rate = 0
		end
		if row.Driven then
			if row.DrivenRate <= 0 and rate > 0 then
				row.Carry = LEAD.MaxCarry
			end
			row.DrivenRate = rate
			row.Emitter:SetAttribute(LEAD.RateAttribute, rate)
			row.Emitter.Rate = 0
		else
			row.Emitter.Rate = rate
		end
		row.Emitter.Enabled = rate > 0
	end
end

-- Every instance an entry made goes: its holder Attachments and its volume parts (the emitters with them).
local function destroyHolders(entry: Entry)
	for _, holder in entry.Holders do
		holder:Destroy()
	end
	for _, volume in entry.Volumes do
		volume.Part:Destroy()
	end
	table.clear(entry.Holders)
	table.clear(entry.Volumes)
	table.clear(entry.Emitters)
	table.clear(entry.Orbits)
end

-- Clones the entry's template attachments onto its part (Feet: on the host's soles, feetOf; Item: the template's own
-- frame on its host part, which entry.Part already is for the first; each attachment names its host), each emitter
-- with a volume plan for the entry's slot in its volume (cloneAttachment).
local function attach(entry: Entry)
	destroyHolders(entry)
	local template = entry.Template
	local name = if entry.Kind == AURA
		then NAME_AURA
		elseif entry.Kind == STREAM then NAME_STREAM
		else NAME_ITEM
	for _, source in template:GetChildren() do
		if not source:IsA("Attachment") then
			continue
		end
		local parent: BasePart? = entry.Part
		local frame = source.CFrame
		if entry.Kind == AURA then
			frame = feetOf(entry.Host) * source.CFrame
		elseif entry.Kind == STREAM then
			if source:GetAttribute(STREAM_ATTRIBUTE) ~= true then
				continue
			end
		elseif entry.Kind == ITEM_KIND then
			local hostName = source:GetAttribute("Parent")
			local worn = entry.Worn
			local host = if worn and type(hostName) == "string"
				then worn:FindFirstChild(hostName)
				else nil
			parent = if host and host:IsA("BasePart") then host else nil
		end
		if not parent then
			continue
		end
		local holder, cloned, volumes =
			cloneAttachment(source, parent, frame, name, SLOT_OF[entry.Kind] or entry.Kind)
		table.insert(entry.Holders, holder)
		for _, volume in volumes do
			table.insert(entry.Volumes, volume)
		end
		for _, pair in cloned do
			local full, quiet, lowRate = ratesOf(pair.Source)
			local lead = CosFx.IsLead(pair.Source)
			table.insert(entry.Emitters, {
				Emitter = pair.Emitter,
				Full = full,
				Quiet = quiet,
				LowRate = lowRate,
				Lead = lead,
				Flash = (numberAttr(pair.Source, "Flash") or 0) > 0,
				-- Min (D1): the lead at its low-end Quiet rate, as CosFx.TemplateLive counts it
				MinRate = if lead then lowRate or quiet * ITEM.LowEndRate else 0,
				-- R2-S11-QUALITYTHIN: a lead of a Lead.Driven kind runs on the clock (Studio's RateLeads: on its Rate)
				Driven = lead and LEAD.Driven[entry.Kind] == true and not breaks[RATE_LEADS],
				DrivenRate = 0,
				Carry = 0,
			})
		end
		local r = numberAttr(source, "OrbitR")
		if r then
			table.insert(entry.Orbits, {
				Attachment = holder,
				Rest = source.CFrame,
				R = r,
				Degs = numberAttr(source, "OrbitDegs") or 0,
				Plane = tostring(source:GetAttribute("OrbitPlane")),
				Tilt = numberAttr(source, "Tilt") or 0,
			})
		end
	end
end

-- Whether every holder and every volume part of an entry is still parented (none gone: else it attaches again).
local function attached(entry: Entry): boolean
	if #entry.Holders == 0 then
		return false
	end
	for _, holder in entry.Holders do
		if not holder.Parent then
			return false
		end
	end
	for _, volume in entry.Volumes do
		if not volume.Part.Parent then
			return false
		end
	end
	return true
end

-- Sets an entry's tier: leaving Off attaches it (lazily), a change (or a flash mute) sets the rates, Off waits
-- DetachSeconds.
local function setTier(entry: Entry, tier: string, lowEnd: boolean, now: number, muted: boolean?)
	local mute = muted == true
	if tier ~= OFF and not attached(entry) then
		attach(entry)
		entry.Tier = OFF
	end
	if tier == entry.Tier and lowEnd == entry.LowEnd and mute == entry.FlashMuted then
		if tier == OFF and entry.OffSince and now - entry.OffSince >= ITEM.DetachSeconds then
			destroyHolders(entry)
			entry.OffSince = nil
		end
		return
	end
	applyRates(entry, tier, lowEnd, mute)
	entry.Tier = tier
	entry.LowEnd = lowEnd
	entry.FlashMuted = mute
	entry.OffSince = if tier == OFF then now else nil
end

local function newEntry(
	kind: string,
	id: string,
	host: Model,
	part: BasePart,
	template: Folder,
	worn: Instance?
): Entry
	local info = infoOf(template)
	return {
		Kind = kind,
		Id = id,
		Host = host,
		Part = part,
		Worn = worn,
		Template = template,
		Budget = CosFx.Budget(template),
		Costs = info.Costs,
		Flashes = info.Flashes,
		Large = info.Large,
		Tier = OFF,
		FlashMuted = false,
		DueTier = nil,
		DueSince = nil,
		Own = false,
		Distance = 0,
		Seq = 0,
		Holders = {},
		Volumes = {},
		Emitters = {},
		Orbits = {},
		OffSince = nil,
		LowEnd = false,
		Room = false,
		LeadEmits = 0,
	}
end

-- ─── Reading a character ───────────────────────────────────────────────────

type Wants = {
	Aura: string?,
	Stream: string?,
	Item: string?,
	ItemWorn: Instance?,
	ItemTemplate: Folder?,
}

local function wornModel(character: Model, name: string): Instance?
	local worn = character:FindFirstChild(name)
	return if worn and worn:IsA("Model") then worn else nil
end

local function kitKey(worn: Instance?): string?
	local key = if worn then worn:GetAttribute(KIT_ATTR.Key) else nil
	return if type(key) == "string" then key else nil
end

-- What a character could show: its aura and trail rows (the owner's Cos_ attributes, or a fixture's dress) and its
-- one item effect (its worn hat and cape).
local function wantsOf(character: Model, owner: Player?, dress: { [string]: string }?): Wants
	local auraId = if dress then dress.Aura elseif owner then owner:GetAttribute("Cos_Aura") else nil
	local trailId = if dress
		then dress.DropTrail
		elseif owner then owner:GetAttribute("Cos_DropTrail")
		else nil
	local hat, cape = wornModel(character, HAT_NAME), wornModel(character, CAPE_NAME)
	local pick = CosFx.Pick(kitKey(hat), kitKey(cape))
	local out: Wants = {}
	if type(auraId) == "string" and CosFx.Template(auraId) then
		out.Aura = auraId
	end
	local root = rootOf(character)
	local trailTemplate = if type(trailId) == "string" then CosFx.Template(trailId) else nil
	-- the stream rides the textured trail only: a template with a Stream, on a root that wears the ribbon
	if
		trailTemplate
		and root
		and root:FindFirstChild(TRAIL_NAME)
		and CosFx.TrailLook(trailId :: string)
		and (CosFx.TrailLook(trailId :: string) :: CosFx.TrailLook).Stream
	then
		out.Stream = trailId :: string
	end
	if pick then
		local template = CosFx.Template(pick)
		if template then
			out.Item = pick
			out.ItemWorn = if kitKey(hat) == pick then hat else cape
			out.ItemTemplate = template
		end
	end
	return out
end

-- ─── The town ──────────────────────────────────────────────────────────────

local function dropEntry(entry: Entry)
	destroyHolders(entry)
end

local function dropAll()
	for host, byKind in entries do
		for _, entry in byKind do
			dropEntry(entry)
		end
		entries[host] = nil
	end
end

-- The entry of `kind` on a host for `id`, made or remade when the id, the template or the worn piece changed.
local function entryFor(
	host: Model,
	kind: string,
	id: string?,
	part: BasePart?,
	template: Folder?,
	worn: Instance?
): Entry?
	local byKind = entries[host]
	local old = if byKind then byKind[kind] else nil
	if
		old
		and (
			not id
			or old.Id ~= id
			or old.Template ~= template
			or old.Worn ~= worn
			or old.Part ~= part
		)
	then
		dropEntry(old)
		if byKind then
			byKind[kind] = nil
		end
		old = nil
	end
	if old or not id or not part or not template then
		return old
	end
	local made = newEntry(kind, id, host, part, template, worn)
	local list = byKind or {}
	list[kind] = made
	entries[host] = list
	return made
end

local function trailStreams(): { Entry }
	local out: { Entry } = {}
	for _, byKind in entries do
		local stream = byKind[STREAM]
		if stream then
			table.insert(out, stream)
		end
	end
	return out
end

-- The flash events a second the playing one-shots take (not the previews): what the screen's flash pass leaves.
local function playingFlashes(): number
	local n = 0
	for _, shot in shots do
		if not shot.Preview then
			n += shot.Flashes
		end
	end
	return n
end

-- The room's flash pass (D6 on the room's screen, G5: the town is off there, so the clone and its previews are all of
-- it): MaxFlashesPerSecond less the playing previews' FxFlashes, spent on the clone's entries, the slot the player
-- tried on last first, then Ladder.FlashKinds order (the trail, then the hat or cape); an entry that does not fit
-- keeps its tier with its Flash emitters at 0. Studio's NoFlashGuard mutes none.
local function roomFlashPass(now: number)
	local budget = MAX_FLASHES
	for _, shot in shots do
		if shot.Preview then
			budget -= shot.Flashes
		end
	end
	local kinds = LADDER.FlashKinds
	local recentKind = if roomRecent then SLOT_KINDS[roomRecent] else nil
	local position: { [Entry]: number } = {}
	for index, entry in roomEntries do
		position[entry] = index
	end
	local function rankOf(entry: Entry): number
		if recentKind ~= nil and entry.Kind == recentKind then
			return 0
		end
		return table.find(kinds, entry.Kind) or (#kinds + 1)
	end
	local ordered = table.clone(roomEntries)
	table.sort(ordered, function(a: Entry, b: Entry): boolean
		local ka, kb = rankOf(a), rankOf(b)
		if ka ~= kb then
			return ka < kb
		end
		return position[a] < position[b]
	end)
	local used, muted = 0, 0
	for _, entry in ordered do
		local cost = entry.Flashes[entry.LowEnd][entry.Tier] or 0
		local mute = false
		if cost > 0 then
			if breaks.NoFlashGuard or used + cost <= budget then
				used += cost
			else
				mute = true
				muted += 1
			end
		end
		setTier(entry, entry.Tier, entry.LowEnd, now, mute)
	end
	lastRoomFlashes = { budget = budget, used = used, muted = muted }
end

-- A room session's try-on (G5): on the clone SyncPreview dressed last, the one effect slot (SLOT_KINDS) whose id
-- changed since that call is now the slot tried on last; several at once (an outfit) leave none; a new clone starts
-- a new session. The dress is copied (WardrobeStage passes its live table).
local function noteTryOn(model: Model, dress: { [string]: string })
	if model ~= roomModel then
		roomModel = model
		roomRecent = nil
		roomDress = table.clone(dress)
		return
	end
	local changed: string? = nil
	local count = 0
	for slot in SLOT_KINDS do
		if (dress[slot] or "") ~= (roomDress[slot] or "") then
			changed = slot
			count += 1
		end
	end
	if count == 1 then
		roomRecent = changed
	elseif count > 1 then
		roomRecent = nil
	end
	roomDress = table.clone(dress)
end

-- Whether an entry is the ledger's candidate now: never in the room; a stream neither on a low-end device nor at a win;
-- an aura in the hub (in a match only with Studio's AuraInMatch); an item unless Item.PauseAtWin holds it at a win.
local function isCandidate(kind: string, scene: string, lowEnd: boolean, paused: boolean): boolean
	if scene == ROOM then
		return false
	elseif kind == STREAM then
		return not lowEnd and not paused
	elseif kind == AURA then
		return scene ~= MATCH or breaks.AuraInMatch == true
	end
	return not (paused and ITEM.PauseAtWin)
end

-- The ledger's reserve: none in the hub; in a match the KillFx quota times the worst KillFx, plus the WinFx quota's
-- worst while a win effect plays.
local function reserveOf(scene: string, lowEnd: boolean, paused: boolean): number
	if scene ~= MATCH then
		return 0
	end
	local field = if lowEnd then "Low" else "Live"
	local reserve = CosFx.Quota(MATCH, KILL_SLOT) * CosFx.Worst(KILL_SLOT, field)
	if paused then
		reserve += CosFx.Quota(MATCH, WIN_SLOT) * CosFx.Worst(WIN_SLOT, field)
	end
	return reserve
end

-- The walk: yours first, then by distance; one character's in Ladder.FlashKinds order (the trail, then the hat or cape).
local function walkBefore(a: Entry, b: Entry): boolean
	if a.Own ~= b.Own then
		return a.Own
	end
	if a.Distance ~= b.Distance then
		return a.Distance < b.Distance
	end
	local kinds = LADDER.FlashKinds
	local ka = table.find(kinds, a.Kind) or (#kinds + 1)
	local kb = table.find(kinds, b.Kind) or (#kinds + 1)
	if ka ~= kb then
		return ka < kb
	end
	return a.Seq < b.Seq
end

local function scan(now: number)
	if not CosFx.Enabled() then
		dropAll()
		lastLedger = nil
		lastHeld, lastWaiting, lastInRange = 0, 0, 0
		return
	end
	local scene = sceneNow()
	local lowEnd = isLowEnd()
	local paused = now < winUntil
	local you = rootOf(player.Character)
	local origin = if you then you.Position else workspace.CurrentCamera.Focus.Position
	local seen: { [Model]: boolean } = {}
	local all: { Entry } = {} -- every town entry this scan
	local list: { CosFx.Candidate } = {} -- the ledger's candidates among them
	local inRange: { [Model]: boolean } = {}
	local function consider(
		character: Model?,
		owner: Player?,
		dress: { [string]: string }?,
		own: boolean
	)
		local root = rootOf(character)
		if not character or not root or not character.Parent then
			return
		end
		seen[character] = true
		local wants = wantsOf(character, owner, dress)
		local distance = (root.Position - origin).Magnitude
		local auraTemplate = if wants.Aura then CosFx.Template(wants.Aura) else nil
		local streamTemplate = if wants.Stream then CosFx.Template(wants.Stream) else nil
		local itemWorn = wants.ItemWorn
		local itemPart = if itemWorn and itemWorn:IsA("Model") then itemWorn.PrimaryPart else nil
		for kind, row in
			{
				[AURA] = { wants.Aura, root, auraTemplate, nil },
				[STREAM] = { wants.Stream, root, streamTemplate, nil },
				[ITEM_KIND] = { wants.Item, itemPart or root, wants.ItemTemplate, itemWorn },
			} :: { [string]: { any } }
		do
			local entry = entryFor(character, kind, row[1], row[2], row[3], row[4])
			if entry then
				table.insert(all, entry)
				entry.Own = own
				entry.Distance = distance
				entry.Seq = #all
				if isCandidate(kind, scene, lowEnd, paused) then
					local costs = entry.Costs[lowEnd]
					table.insert(list, {
						Key = entry,
						Host = character,
						Kind = kind,
						Distance = distance,
						Own = own,
						Index = #list + 1,
						-- Quiet is an item's tier only (D1)
						Cost = {
							Full = costs.Full,
							Quiet = if kind == ITEM_KIND then costs.Quiet else nil,
							Min = costs.Min,
						},
					})
					if own or distance <= COS_FX.Range then
						inRange[character] = true
					end
				end
			end
		end
	end
	for _, other in Players:GetPlayers() do
		consider(other.Character, other, nil, other == player)
	end
	for _, fixture in fixtures do
		consider(fixture.Model, nil, fixture.Dress, false)
	end
	for host, byKind in entries do
		if not seen[host] then
			for _, entry in byKind do
				dropEntry(entry)
			end
			entries[host] = nil
		end
	end
	-- The ledger (D2): what each entry may show within the scene's cap, the reserve held for the one-shots.
	local desired, ledger =
		CosFx.Allocate(list, scene, capOf(scene, lowEnd), reserveOf(scene, lowEnd, paused))
	if breaks.ItemFullEveryone then
		for _, c in list do
			if c.Kind == ITEM_KIND then
				desired[c.Key] = FULL
			end
		end
	end
	-- The applied tiers (D4): a fall at once, a rise once the ledger has wanted it for UpgradeHoldSeconds (yours at
	-- once), at most AttachPerScan entries attaching (yours not counted), nearest first. Each is at or under the
	-- ledger's tier, so what plays stays within what the ledger spent.
	table.sort(all, walkBefore)
	local applied: { [Entry]: string } = {}
	local held, waiting, attaching = 0, 0, 0
	for _, entry in all do
		local want = desired[entry] or OFF
		local tier = want
		if not entry.Own and (TIER_RANK[want] or 0) > (TIER_RANK[entry.Tier] or 0) then
			if entry.DueTier ~= want then
				entry.DueTier = want
				entry.DueSince = now
			end
			if now - (entry.DueSince or now) < LADDER.UpgradeHoldSeconds then
				tier = entry.Tier
				held += 1
			end
		end
		if tier ~= OFF and not entry.Own and not attached(entry) then
			if attaching < LADDER.AttachPerScan then
				attaching += 1
			else
				tier = OFF -- next scan, its hold already served
				waiting += 1
			end
		end
		if tier == want then
			entry.DueTier = nil
			entry.DueSince = nil
		end
		applied[entry] = tier
	end
	-- The screen's flash pass (D6): MaxFlashesPerSecond less the playing one-shots', spent in the walk's order; an
	-- entry that does not fit keeps its tier with its Flash emitters at 0. Studio's NoFlashGuard mutes none.
	local playing = playingFlashes()
	local budget = MAX_FLASHES - playing
	local used, muted = 0, 0
	for _, entry in all do
		local tier = applied[entry]
		local cost = entry.Flashes[lowEnd][tier] or 0
		local mute = false
		if cost > 0 then
			if breaks.NoFlashGuard or used + cost <= budget then
				used += cost
			else
				mute = true
				muted += 1
			end
		end
		setTier(entry, tier, lowEnd, now, mute)
	end
	local hosts = 0
	for _ in inRange do
		hosts += 1
	end
	lastLedger = ledger
	lastFlashes = { budget = budget, used = used, muted = muted, playing = playing }
	lastHeld, lastWaiting, lastInRange = held, waiting, hosts
end

-- The win's start: the streams off at once and their live stars cleared (decision 10), then the scan with the win's
-- reserve (the items keep playing at the win ledger's tiers unless Item.PauseAtWin).
local function pauseForWin(now: number)
	for _, entry in trailStreams() do
		setTier(entry, OFF, entry.LowEnd, now)
		for _, row in entry.Emitters do
			row.Emitter:Clear()
			clears += 1
		end
	end
	scan(now)
end

-- ─── One-shots ─────────────────────────────────────────────────────────────

local function activeShots(kind: string, preview: boolean): number
	local n = 0
	for _, shot in shots do
		if shot.Kind == kind and shot.Preview == preview then
			n += 1
		end
	end
	return n
end

local function endShot(shot: Shot)
	shot.Token = -1
	for _, inst in shot.Instances do
		inst:Destroy()
	end
	table.clear(shot.Instances)
	table.clear(shot.Volumes)
	table.clear(shot.Beams)
	local index = table.find(shots, shot)
	if index then
		table.remove(shots, index)
	end
	for slot, current in previews do
		if current == shot then
			previews[slot] = nil
		end
	end
	if shot.Flashes > 0 and not shot.Preview then
		nextScan = 0 -- its flashes go back to the town's flash pass at once
	elseif shot.Flashes > 0 then
		roomFlashPass(os.clock()) -- a room preview's go back to the clone's
	end
end

-- Each burst emitter emits its count at each EmitAt; every instance goes at FxSeconds + ClearPad. A flashing one-shot
-- (not a preview) is counted first and the scan runs, so the flash pass gives way before its first Emit (D6).
local function startShot(shot: Shot, emitters: { Pair })
	local token = shot.Token
	table.insert(shots, shot)
	if shot.Flashes > 0 and not shot.Preview then
		local scanned, scanError = pcall(scan, os.clock())
		if not scanned then
			warn("[CosmeticFx] the flash pass before a one-shot failed: " .. tostring(scanError))
		end
	elseif shot.Flashes > 0 then
		roomFlashPass(os.clock()) -- a flashing room preview takes its share before its first Emit
	end
	-- A volume's emitter bursts at a later EmitAt only while its anchor (the holder on the host) is
	-- parented: a host gone mid-shot takes its holders, so its volume must not burst at the last spot.
	local anchorOf: { [Instance]: Attachment } = {}
	for _, volume in shot.Volumes do
		for _, child in volume.Part:GetChildren() do
			anchorOf[child] = volume.Anchor
		end
	end
	for _, row in emitters do
		local source = row.Source
		local count = numberAttr(source, "EmitCount")
		if not count then
			continue
		end
		local n = if shot.LowEnd then numberAttr(source, "LowCount") or count else count
		local at = source:GetAttribute("EmitAt")
		for _, text in string.split(if type(at) == "string" then at else "0", EMIT_SEPARATOR) do
			local delay = tonumber(text) or 0
			local e = row.Emitter
			local anchor = anchorOf[e]
			if delay <= 0 then
				e:Emit(n)
				shot.Emitted += n
			else
				task.delay(delay, function()
					local hosted = anchor == nil or anchor.Parent ~= nil
					if shot.Token == token and e.Parent and hosted then
						e:Emit(n)
						shot.Emitted += n
					end
				end)
			end
		end
	end
	task.delay(shot.Ends - shot.Started, function()
		if shot.Token == token then
			endShot(shot)
		end
	end)
end

local function newShot(kind: string, id: string, template: Folder, preview: boolean): Shot
	shotToken += 1
	local now = os.clock()
	local budget = CosFx.Budget(template)
	local flashes = numberAttr(template, "FxFlashes") or 0
	return {
		Kind = kind,
		Id = id,
		Budget = budget,
		Flashes = if flashes > 0 then math.ceil(flashes - FLASH_SLACK) else 0,
		Instances = {},
		Volumes = {},
		Beams = {},
		Started = now,
		Ends = now + budget.Seconds + COS_FX.ClearPad,
		LowEnd = isLowEnd(),
		Token = shotToken,
		Preview = preview,
		Emitted = 0,
		Host = nil,
	}
end

-- A one-shot's volumes: each part among what endShot destroys, and each volume followed while it plays.
local function addShotVolumes(shot: Shot, volumes: { Volume })
	for _, volume in volumes do
		table.insert(shot.Instances, volume.Part)
		table.insert(shot.Volumes, volume)
	end
end

-- A KillFx at a world spot: each template Attachment straight under Terrain (an Attachment under another one gets no
-- world position, step 2 issue #2), at CFrame.new(spot) * its own CFrame. KillFx is no Volume slot (D6): every emitter
-- stays on its holder.
local function playKillAt(id: string, at: CFrame, preview: boolean): boolean
	local template = CosFx.Template(id)
	if not template then
		drop("Template")
		return false
	end
	local shot = newShot(KILL_SLOT, id, template, preview)
	local emitters: { Pair } = {}
	for _, source in template:GetChildren() do
		if source:IsA("Attachment") then
			local holder, cloned, volumes = cloneAttachment(
				source,
				workspace.Terrain,
				at * source.CFrame,
				NAME_KILL .. shot.Token .. "_" .. source.Name,
				KILL_SLOT
			)
			table.insert(shot.Instances, holder)
			addShotVolumes(shot, volumes)
			for _, pair in cloned do
				table.insert(emitters, pair)
			end
		end
	end
	startShot(shot, emitters)
	return true
end

-- A WinFx on a character's root: Feet frames (on its soles, feetOf), its showers in their volumes (cloneAttachment),
-- and Win_Beam's beam between its own attachments.
local function playWinOn(id: string, character: Model, preview: boolean): boolean
	local template = CosFx.Template(id)
	local root = rootOf(character)
	if not template or not root then
		drop("Template")
		return false
	end
	local shot = newShot(WIN_SLOT, id, template, preview)
	shot.Host = character.Name
	local name = NAME_WIN .. shot.Token
	local feet = feetOf(character)
	local emitters: { Pair } = {}
	local copies: { [Attachment]: Attachment } = {}
	for _, source in template:GetChildren() do
		if source:IsA("Attachment") then
			local holder, cloned, volumes =
				cloneAttachment(source, root, feet * source.CFrame, name, WIN_SLOT)
			copies[source] = holder
			table.insert(shot.Instances, holder)
			addShotVolumes(shot, volumes)
			for _, pair in cloned do
				table.insert(emitters, pair)
			end
		end
	end
	for _, source in template:GetChildren() do
		if source:IsA("Beam") then
			local a0, a1 = source.Attachment0, source.Attachment1
			local fade = source:GetAttribute("Fade")
			local seconds = numberAttr(source, "FadeSeconds")
			if
				a0
				and a1
				and copies[a0]
				and copies[a1]
				and typeof(fade) == "NumberSequence"
				and seconds
			then
				local beam = source:Clone()
				beam.Name = name
				beam.Attachment0 = copies[a0]
				beam.Attachment1 = copies[a1]
				beam.Transparency = NumberSequence.new(fade.Keypoints[1].Value)
				beam.Enabled = true
				beam.Parent = root
				table.insert(shot.Instances, beam)
				table.insert(shot.Beams, { Beam = beam, Fade = fade, Seconds = seconds })
			end
		end
	end
	startShot(shot, emitters)
	return true
end

-- A NumberSequence's value at time t in [0, 1] (linear between keypoints).
local function sequenceAt(sequence: NumberSequence, t: number): number
	local keys = sequence.Keypoints
	local alpha = math.clamp(t, 0, 1)
	for index = 2, #keys do
		local a, b = keys[index - 1], keys[index]
		if alpha <= b.Time then
			local span = b.Time - a.Time
			local f = if span > 0 then (alpha - a.Time) / span else 1
			return a.Value + (b.Value - a.Value) * f
		end
	end
	return keys[#keys].Value
end

-- ─── The remotes (and _Receive) ────────────────────────────────────────────

local function isWholeIn(value: unknown, count: number): boolean
	return type(value) == "number" and value == math.floor(value) and value >= 1 and value <= count
end

local function isSpot(value: unknown): boolean
	if typeof(value) ~= "Vector3" then
		return false
	end
	local v = value :: Vector3
	for _, c in { v.X, v.Y, v.Z } do
		if c ~= c or c == math.huge or c == -math.huge then
			return false
		end
	end
	return v.Magnitude < COS_FX.MaxSpotMagnitude
end

local function onKill(index: unknown, spot: unknown)
	received.KillFx += 1
	if not CosFx.Enabled() then
		drop("Off")
		return
	end
	if not isWholeIn(index, #CosFx.Order(KILL_SLOT)) or not isSpot(spot) then
		drop("Malformed")
		return
	end
	local scene = sceneNow()
	if scene ~= MATCH then
		drop(scene)
		return
	end
	if os.clock() < winUntil then
		drop("Win")
		return
	end
	if not breaks.NoKillCap and activeShots(KILL_SLOT, false) >= CosFx.Quota(MATCH, KILL_SLOT) then
		drop("Cap")
		return
	end
	local id = CosFx.IdAt(KILL_SLOT, index :: number)
	if id and playKillAt(id, CFrame.new(spot :: Vector3), false) then
		played.KillFx += 1
	end
end

local function onWin(index: unknown, character: unknown)
	received.WinFx += 1
	if not CosFx.Enabled() then
		drop("Off")
		return
	end
	if not isWholeIn(index, #CosFx.Order(WIN_SLOT)) then
		drop("Malformed")
		return
	end
	if typeof(character) ~= "Instance" then
		drop("Malformed")
		return
	end
	local model = character :: Instance
	if
		not model:IsA("Model")
		or not model:IsDescendantOf(workspace)
		or not rootOf(model)
		or Players:GetPlayerFromCharacter(model) == nil
	then
		drop("Malformed")
		return
	end
	if activeShots(WIN_SLOT, false) >= CosFx.Quota(MATCH, WIN_SLOT) then
		drop("Cap")
		return
	end
	local id = CosFx.IdAt(WIN_SLOT, index :: number)
	local template = if id then CosFx.Template(id) else nil
	if not id or not template then
		drop("Template")
		return
	end
	if playWinOn(id, model :: Model, false) then
		played.WinFx += 1
		lastWin = {
			id = id,
			index = index,
			host = model.Name,
			own = model == player.Character,
			at = os.clock(),
		}
		local now = os.clock()
		if not breaks.NoWinPause then
			winUntil = now + CosFx.Budget(template).Seconds + WIN.PauseExtra
			pauseForWin(now)
		end
	end
end

-- Your own KillFx and WinFx textures, at match start, so your first play never shows a blank (Preload.Others: false).
local function preloadOwn()
	if not COS_FX.Preload.Own then
		return
	end
	local list: { Instance } = {}
	for _, slot in { KILL_SLOT, WIN_SLOT } do
		local id = player:GetAttribute("Cos_" .. slot)
		local template = if type(id) == "string" then CosFx.Template(id) else nil
		if template then
			table.insert(list, template)
		end
	end
	if #list > 0 then
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync(list)
			end)
		end)
	end
end

-- ─── The frame ─────────────────────────────────────────────────────────────

-- The orbits move on Full and Quiet entries only: a Min entry's orbit emitters are at rate 0 (D4).
local function orbitAll(now: number)
	local moves = 0
	local function move(entry: Entry)
		if entry.Tier ~= FULL and entry.Tier ~= QUIET then
			return
		end
		for _, orbit in entry.Orbits do
			if orbit.Attachment.Parent then
				local theta = (now * math.rad(orbit.Degs)) % TWO_PI
				local spin = if orbit.Plane == "XZ"
					then CFrame.Angles(0, -theta, 0) * CFrame.new(orbit.R, 0, 0) * CFrame.Angles(
						0,
						0,
						math.rad(orbit.Tilt)
					)
					else CFrame.Angles(0, 0, theta) * CFrame.new(orbit.R, 0, 0)
				orbit.Attachment.CFrame = CFrame.new(orbit.Rest.Position)
					* orbit.Rest.Rotation
					* spin
				moves += 1
			end
		end
	end
	for _, byKind in entries do
		local item = byKind[ITEM_KIND]
		if item then
			move(item)
		end
	end
	for _, entry in roomEntries do
		move(entry)
	end
	orbitMoves = moves
end

local function fadeBeams(now: number)
	for _, shot in shots do
		for _, row in shot.Beams do
			local t = (now - shot.Started) / row.Seconds
			row.Beam.Transparency = NumberSequence.new(sequenceAt(row.Fade, t))
		end
	end
end

-- The follow's arrays from `count` on: each volume whose part and anchor are both parented, at the anchor's world frame
-- lifted by its Lift (an unparented one is skipped; its entry or one-shot destroys it). The new count.
local function collectVolumes(list: { Volume }, count: number): number
	for _, volume in list do
		if volume.Part.Parent and volume.Anchor.Parent then
			count += 1
			followParts[count] = volume.Part
			followFrames[count] = volume.Anchor.WorldCFrame * volume.Lift
		end
	end
	return count
end

-- Every volume onto its anchor (D3), after the orbits: the town's, the room's and the one-shots', in one BulkMoveTo
-- (none with no volume). The two arrays are reused, cut to this frame's count.
local function followVolumes()
	local count = 0
	for _, byKind in entries do
		for _, entry in byKind do
			count = collectVolumes(entry.Volumes, count)
		end
	end
	for _, entry in roomEntries do
		count = collectVolumes(entry.Volumes, count)
	end
	for _, shot in shots do
		count = collectVolumes(shot.Volumes, count)
	end
	for index = #followParts, count + 1, -1 do
		followParts[index] = nil
		followFrames[index] = nil
	end
	followMoved = count
	if count > 0 then
		workspace:BulkMoveTo(followParts, followFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- One entry's driven leads on the clock (D8): each at a DrivenRate above 0 with a parented emitter gains DrivenRate x
-- dt of Carry, held at Lead.MaxCarry, and emits its whole cards (so no hitch or sleep ever fires more than MaxCarry at
-- once), each counted on the entry and in leadEmits.
local function driveEntry(entry: Entry, dt: number)
	for _, row in entry.Emitters do
		if row.Driven and row.DrivenRate > 0 and row.Emitter.Parent then
			row.Carry = math.min(row.Carry + row.DrivenRate * dt, LEAD.MaxCarry)
			local cards = math.floor(row.Carry)
			if cards >= 1 then
				row.Emitter:Emit(cards)
				row.Carry -= cards
				entry.LeadEmits += cards
				leadEmits += cards
			end
		end
	end
end

-- The driven leads of every town and room entry (R2-S11-QUALITYTHIN); the one-shots only burst.
local function driveLeads(dt: number)
	for _, byKind in entries do
		for _, entry in byKind do
			driveEntry(entry, dt)
		end
	end
	for _, entry in roomEntries do
		driveEntry(entry, dt)
	end
end

local function step()
	local ok, err = pcall(function()
		local now = os.clock()
		local dt = if lastStep then now - lastStep else 0 -- 0 on the first step
		lastStep = now
		if now >= nextScan then
			nextScan = now + COS_FX.RankSeconds
			scan(now)
		end
		orbitAll(now)
		driveLeads(dt)
		followVolumes()
		fadeBeams(now)
	end)
	if not ok then
		warn("[CosmeticFx] a frame failed: " .. tostring(err))
	end
end

-- ─── Public ────────────────────────────────────────────────────────────────

function CosmeticFx.Init()
	if initialized then
		return
	end
	initialized = true
	if not Theme.KitArt.Enabled or not CosFx.Enabled() then
		return
	end
	running = true
	volumeFolder() -- made past the switch only (and a volume needs running): with it off, no Folder and no part
	Net.Get("KillFx_Play").OnClientEvent:Connect(onKill)
	Net.Get("WinFx_Play").OnClientEvent:Connect(onWin)
	player:GetAttributeChangedSignal(MODE_ATTRIBUTE):Connect(function()
		if player:GetAttribute(MODE_ATTRIBUTE) ~= nil then
			preloadOwn()
		else
			winUntil = 0
		end
	end)
	RunService.Heartbeat:Connect(step)
	if Config.IsStudio then
		local probe = script.Parent:FindFirstChild("FxProbe")
		if probe and probe:IsA("ModuleScript") then
			local started, probeError = pcall(function()
				(require(probe) :: any).Init()
			end)
			if not started then
				warn("[CosmeticFx] FxProbe failed to start", probeError)
			end
		end
	end
end

function CosmeticFx.Strip(model: Instance): number
	local count = 0
	for _, inst in model:GetDescendants() do
		if string.sub(inst.Name, 1, #PREFIX) == PREFIX and inst.Parent then
			inst:Destroy()
			count += 1
		end
	end
	return count
end

local function clearRoomEntries(): number
	local count = 0
	for _, entry in roomEntries do
		count += #entry.Holders + #entry.Volumes
		destroyHolders(entry)
	end
	table.clear(roomEntries)
	return count
end

function CosmeticFx.SyncPreview(model: Model, dress: { [string]: string })
	clearRoomEntries()
	if not CosFx.Enabled() or typeof(model) ~= "Instance" then
		return
	end
	local root = rootOf(model)
	if not root then
		return
	end
	noteTryOn(model, dress)
	local lowEnd = isLowEnd()
	local wants = wantsOf(model, nil, dress)
	local now = os.clock()
	local function add(
		kind: string,
		id: string?,
		part: BasePart?,
		template: Folder?,
		worn: Instance?
	)
		if not id or not part or not template then
			return
		end
		local entry = newEntry(kind, id, model, part, template, worn)
		entry.Room = true
		table.insert(roomEntries, entry)
		setTier(entry, FULL, lowEnd, now)
	end
	add(AURA, wants.Aura, root, if wants.Aura then CosFx.Template(wants.Aura) else nil, nil)
	add(STREAM, wants.Stream, root, if wants.Stream then CosFx.Template(wants.Stream) else nil, nil)
	local worn = wants.ItemWorn
	add(
		ITEM_KIND,
		wants.Item,
		if worn and worn:IsA("Model") then worn.PrimaryPart or root else root,
		wants.ItemTemplate,
		worn
	)
	roomFlashPass(now)
end

function CosmeticFx.PlayPreview(slot: string, id: string, at: CFrame | Model): boolean
	local current = previews[slot]
	if current then
		endShot(current)
	end
	if not CosFx.Enabled() or type(id) ~= "string" or id == "" then
		return false
	end
	local before = #shots
	local ok = false
	if slot == KILL_SLOT and typeof(at) == "CFrame" then
		ok = playKillAt(id, at :: CFrame, true)
	elseif slot == WIN_SLOT and typeof(at) == "Instance" and (at :: Instance):IsA("Model") then
		ok = playWinOn(id, at :: Model, true)
	end
	if ok and #shots > before then
		previews[slot] = shots[#shots]
	end
	return ok
end

function CosmeticFx.ClearPreview(): number
	local count = clearRoomEntries()
	for slot, shot in previews do
		count += #shot.Instances
		endShot(shot)
		previews[slot] = nil
	end
	-- the room is over: its session's try-ons go with it (G5)
	roomModel, roomRecent = nil, nil
	table.clear(roomDress)
	return count
end

-- How many of these volumes' parts are parented (Debug).
local function parentedVolumes(list: { Volume }): number
	local n = 0
	for _, volume in list do
		if volume.Part.Parent then
			n += 1
		end
	end
	return n
end

-- An entry's enabled emitters; its lead's live particles when the lead is a large soft card (D5's overdraw reading: a
-- driven lead's DrivenRate, else its Rate, x Lifetime.Max); its driven lead's DrivenRate (0 when none is parented);
-- and its driven leads running now (a DrivenRate above 0).
local function emitterReading(entry: Entry): (number, number, number, number)
	local on, cards, leadRate, driven = 0, 0, 0, 0
	for _, row in entry.Emitters do
		local e = row.Emitter
		if row.Driven and e.Parent then
			leadRate = row.DrivenRate
			driven += if row.DrivenRate > 0 then 1 else 0
		end
		if e.Enabled and e.Parent then
			on += 1
			if row.Lead and entry.Large then
				cards += (if row.Driven then row.DrivenRate else e.Rate) * e.Lifetime.Max
			end
		end
	end
	return on, cards, leadRate, driven
end

function CosmeticFx.Debug(): { [string]: any }
	local now = os.clock()
	local scene = sceneNow()
	local lowEnd = isLowEnd()
	local live = 0
	local counts: { [string]: number } = {
		Aura = 0,
		Stream = 0,
		Item = 0,
		KillFx = 0,
		WinFx = 0,
		Full = 0,
		Quiet = 0,
		Min = 0,
		Off = 0,
	}
	local tiers: { [string]: { [string]: number } } = {}
	for _, kind in { AURA, STREAM, ITEM_KIND } do
		tiers[kind] = { Full = 0, Quiet = 0, Min = 0, Off = 0 }
	end
	local emittersOn, largeCards, drivenLeads = 0, 0, 0
	local volumes = { town = 0, room = 0, shots = 0 }
	local rows: { { [string]: any } } = {}
	local function count(row: { [string]: any })
		live += row.budget
		counts[row.tier] = (counts[row.tier] or 0) + 1
		if row.tier ~= OFF then
			counts[row.kind] = (counts[row.kind] or 0) + 1
		end
		table.insert(rows, row)
	end
	for host, byKind in entries do
		for kind, entry in byKind do
			local on, cards, leadRate, driven = emitterReading(entry)
			emittersOn += on
			largeCards += cards
			drivenLeads += driven
			local byTier = tiers[kind]
			if byTier then
				byTier[entry.Tier] = (byTier[entry.Tier] or 0) + 1
			end
			local parts = parentedVolumes(entry.Volumes)
			volumes.town += parts
			count({
				kind = kind,
				id = entry.Id,
				tier = entry.Tier,
				budget = entryLive(entry),
				room = false,
				host = host.Name,
				own = host == player.Character,
				attached = #entry.Holders,
				volumes = parts,
				leadRate = leadRate,
				leadEmits = entry.LeadEmits,
				distance = entry.Distance,
				flashes = entry.Flashes[entry.LowEnd][entry.Tier] or 0,
				muted = entry.FlashMuted,
			})
		end
	end
	for _, entry in roomEntries do
		local on, cards, leadRate, driven = emitterReading(entry)
		emittersOn += on
		largeCards += cards
		drivenLeads += driven
		local parts = parentedVolumes(entry.Volumes)
		volumes.room += parts
		count({
			kind = entry.Kind,
			id = entry.Id,
			tier = entry.Tier,
			budget = entryLive(entry),
			room = true,
			host = entry.Host.Name,
			own = false,
			attached = #entry.Holders,
			volumes = parts,
			leadRate = leadRate,
			leadEmits = entry.LeadEmits,
			flashes = entry.Flashes[entry.LowEnd][entry.Tier] or 0,
			muted = entry.FlashMuted,
		})
	end
	for _, shot in shots do
		local parts = parentedVolumes(shot.Volumes)
		volumes.shots += parts
		count({
			kind = shot.Kind,
			id = shot.Id,
			tier = FULL,
			budget = budgetAt(shot.Budget, FULL, shot.LowEnd),
			room = shot.Preview,
			host = shot.Host,
			emitted = shot.Emitted,
			lowEnd = shot.LowEnd,
			token = shot.Token,
			volumes = parts,
		})
	end
	local folder = volumeFolderRef
	if not (folder and folder.Parent == workspace) then
		local found = workspace:FindFirstChild(FOLDER_NAME)
		folder = if found and found:IsA("Folder") then found else nil
	end
	local room = #roomEntries
	for _ in previews do
		room += 1
	end
	local ledger = lastLedger
	return {
		running = running,
		scene = scene,
		lowEnd = lowEnd,
		paused = scene == ROOM or now < winUntil,
		live = math.floor(live * 100 + 0.5) / 100,
		cap = capOf(scene, lowEnd),
		counts = counts,
		entries = rows,
		dropped = table.clone(dropped),
		winUntil = winUntil,
		now = now,
		orbitMoves = orbitMoves,
		clears = clears,
		lastWin = if lastWin then table.clone(lastWin) else nil,
		room = room,
		received = table.clone(received),
		played = table.clone(played),
		fixtures = #fixtures,
		ledger = if ledger
			then {
				cap = ledger.cap,
				reserve = ledger.reserve,
				floor = math.floor(ledger.floor * 100 + 0.5) / 100,
				spent = math.floor(ledger.spent * 100 + 0.5) / 100,
				hardStop = ledger.hardStop,
				granted = table.clone(ledger.granted),
			}
			else nil,
		tiers = tiers,
		flashes = table.clone(lastFlashes),
		roomFlashes = {
			budget = lastRoomFlashes.budget,
			used = lastRoomFlashes.used,
			muted = lastRoomFlashes.muted,
			recent = roomRecent,
		},
		emittersOn = emittersOn,
		largeCards = math.floor(largeCards * 100 + 0.5) / 100,
		inRange = lastInRange,
		held = lastHeld,
		attachWaiting = lastWaiting,
		volumes = {
			town = volumes.town,
			room = volumes.room,
			shots = volumes.shots,
			folder = if folder then #folder:GetChildren() else 0,
			moved = followMoved,
		},
		leads = { driven = drivenLeads, emits = leadEmits, off = breaks[RATE_LEADS] == true },
	}
end

-- ─── Studio only ───────────────────────────────────────────────────────────

local function assertStudio(name: string)
	assert(Config.IsStudio, "CosmeticFx." .. name .. " runs in Studio only")
end

-- Studio: one break on or off (nil or false: off). A change to PointMotes or RateLeads drops the town, so the next scan
-- attaches every entry again with (or without) its volumes or its driven leads, as _SetFeet does; a one-shot reads
-- PointMotes as it starts, and a room entry reads both when SyncPreview makes it.
function CosmeticFx._Break(name: string, on: boolean?)
	assertStudio("_Break")
	assert(
		BREAKS[name],
		"CosmeticFx._Break takes AuraInMatch, ItemFullEveryone, NoKillCap, NoWinPause, NoFlashGuard, PointMotes"
			.. " or RateLeads"
	)
	local value: boolean? = if on then true else nil
	local changed = breaks[name] ~= value
	breaks[name] = value
	if (name == POINT_MOTES or name == RATE_LEADS) and changed then
		dropAll()
	end
	nextScan = 0
end

function CosmeticFx._SetLowEnd(on: boolean?)
	assertStudio("_SetLowEnd")
	lowOverride = on
	nextScan = 0
end

-- Studio: every Feet frame `above` studs under the root (nil: the rig's own, feetOf), for C134 Aura's control. A change
-- drops the town's auras, so the next scan attaches them again on the new frame; a WinFx reads it as it starts.
function CosmeticFx._SetFeet(above: number?)
	assertStudio("_SetFeet")
	assert(
		above == nil or (type(above) == "number" and above == above),
		"CosmeticFx._SetFeet takes a number of studs or nil"
	)
	if above == feetOverride then
		return
	end
	feetOverride = above
	for _, byKind in entries do
		local aura = byKind[AURA]
		if aura then
			dropEntry(aura)
			byKind[AURA] = nil
		end
	end
	nextScan = 0
end

function CosmeticFx._AddFixture(model: Model, dress: { [string]: string })
	assertStudio("_AddFixture")
	table.insert(fixtures, { Model = model, Dress = table.clone(dress) })
	nextScan = 0
end

function CosmeticFx._ClearFixtures()
	assertStudio("_ClearFixtures")
	for _, fixture in fixtures do
		local byKind = entries[fixture.Model]
		if byKind then
			for _, entry in byKind do
				dropEntry(entry)
			end
			entries[fixture.Model] = nil
		end
	end
	table.clear(fixtures)
	nextScan = 0
end

-- Studio: where an effect on `host` emits from, for the probes (the volumes live outside the host). Aura, Stream or
-- Item: that entry's holder Attachments and volume parts, the town's on the host, else the room's; WinFx: the newest
-- playing one-shot on a host of that name, its holder Attachments and volume parts; {} when there is none.
function CosmeticFx._HoldersOf(host: Model, kind: string): { Instance }
	assertStudio("_HoldersOf")
	local out: { Instance } = {}
	if typeof(host) ~= "Instance" then
		return out
	end
	if kind == WIN_SLOT then
		local newest: Shot? = nil
		for _, shot in shots do
			if
				shot.Kind == WIN_SLOT
				and shot.Host == host.Name
				and (newest == nil or shot.Token > newest.Token)
			then
				newest = shot
			end
		end
		if newest then
			for _, inst in newest.Instances do
				if inst:IsA("Attachment") then
					table.insert(out, inst)
				end
			end
			for _, volume in newest.Volumes do
				table.insert(out, volume.Part)
			end
		end
		return out
	end
	local byKind = entries[host]
	local entry = if byKind then byKind[kind] else nil
	if not entry then
		for _, room in roomEntries do
			if room.Host == host and room.Kind == kind then
				entry = room
				break
			end
		end
	end
	if entry then
		for _, holder in entry.Holders do
			table.insert(out, holder)
		end
		for _, volume in entry.Volumes do
			table.insert(out, volume.Part)
		end
	end
	return out
end

-- The remote's own handler, for the probes: ("KillFx", index, spot) or ("WinFx", index, character).
function CosmeticFx._Receive(kind: string, a: unknown, b: unknown)
	assertStudio("_Receive")
	if kind == KILL_SLOT then
		onKill(a, b)
	elseif kind == WIN_SLOT then
		onWin(a, b)
	end
end

-- Studio: the scan now, so a probe need not wait a RankSeconds (it is what the Heartbeat would run).
function CosmeticFx._ScanNow()
	assertStudio("_ScanNow")
	scan(os.clock())
end

-- Studio: the win pause over at once, and every one-shot (not the previews) gone, between a probe's readings.
function CosmeticFx._ResetPlays()
	assertStudio("_ResetPlays")
	winUntil = 0
	for index = #shots, 1, -1 do
		local shot = shots[index]
		if not shot.Preview then
			endShot(shot)
		end
	end
	table.clear(dropped)
	nextScan = 0
end

return CosmeticFx
