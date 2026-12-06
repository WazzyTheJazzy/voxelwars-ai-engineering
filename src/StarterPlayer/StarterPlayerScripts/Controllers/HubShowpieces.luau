--!strict
--[[
	HubShowpieces (client, Theme.Polish.Enabled only)
	=================================================
	The Vault's display chests (architecture-vault.md section 3), from Config.Meta.Hub.World.Showpieces. Display only and
	local to this client: nothing here reaches the server, and nothing here reads a wallet, a price, the odds, a roll or
	anyone else's purchase. A Model under Workspace.Map named a key of Showpieces.Models is a showpiece, bound once its
	Body, Lid and Spill_Pane and Body's Hinge Attachment exist (and its Crest, where its row has one); one still missing
	a part BindGraceSeconds after it came is warned about once and skipped. This module is the one writer of each
	showpiece's Lid and Crest CFrame, its Spill_Pane's Transparency and its Spill light.
	  Dormant   the town is not laid out, a Mode or the cutscene is on, or the camera is further than IdleRange from the
	            pivot: the rest pose once (lid and crest at rest, pane closed, light off), then no writes
	  Idle      the lid breathes about its Hinge, BreathDegrees over BreathSeconds from shut; a crest turns and bobs on it
	  Near      this client's Chests prompt shown: the breath's base eases up to NearDegrees, and back when it hides
	  Answer    this player's own press of that prompt: a knock up to PeakDegrees, down to DipDegrees and back into the
	            breath, a puff from the Mouth, the AnswerSound once; one answer per AnswerCooldownSeconds
	The pane and the light follow the angle, and a property is written only when it moves past WriteDegrees or
	WriteValue. A chest whose crate row is PaidRandom greets (Near, Answer) only a player whose PaidRandomAllowed is true:
	nil or false keeps it Idle, as decoration. So does one whose row is PolicyBlocked (Slice 12: the Wood Chest closes there
	too, so it no longer greets a restricted player). RewardFx.IsLowEnd(): the rest pose, the light off, no motion and no puff.
	RewardFx.IsReducedMotion(): the lid still at ReducedRestDegrees with its light on, the crest still, no knock and no
	puff; the sound still plays. Nothing here reacts to a roll.
	API: Init(), Debug(), Costs(clear?), and in Studio _SetPaused(on), _SetLowEnd(on?), _SetReduced(on?).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local HubWorldFx = require(script.Parent:WaitForChild("HubWorldFx"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))

local player = Players.LocalPlayer
local HUB = Config.Meta.Hub
local WORLD = HUB.World :: { [string]: any }
local SHOW = WORLD.Showpieces
local PARTS = SHOW.Parts
local ANSWER = SHOW.Answer
local EASING = SHOW.Easing
local MODELS = SHOW.Models :: { [string]: { [string]: any } }
local LAYOUT = WORLD.Layout :: { [string]: any }?
local CRATES: { [string]: any } = Config.Meta.Crates.Rows :: any
local CUTSCENE_ATTRIBUTE = Config.Anim.Polish.CutsceneAttribute
local MODE_ATTRIBUTE = "Mode"
local POLICY_ATTRIBUTE = "PaidRandomAllowed" -- PolicyGate's, its one writer; anything but true is no
local STATION_ATTRIBUTE = "Station" -- on a station prompt's part, as MetaUI reads it
local STATION_PROMPT = "StationPrompt"
local IS_STUDIO = RunService:IsStudio()
local TAU = 2 * math.pi
local KNOCK_SECONDS = ANSWER.PeakSeconds + ANSWER.DipSeconds + ANSWER.SettleSeconds

type Ease = {
	From: number,
	To: number,
	Started: number,
	Seconds: number,
	Style: Enum.EasingStyle,
	Direction: Enum.EasingDirection,
}
-- What was last written, so nothing is written again until it moves.
type Written = {
	Angle: number?,
	Yaw: number?,
	Bob: number?,
	Pane: number?,
	Light: number?,
	LightOn: boolean?,
}
type Piece = {
	Model: Model,
	Row: { [string]: any },
	Lid: BasePart,
	Crest: BasePart?,
	Pane: BasePart,
	Light: PointLight?,
	Puff: ParticleEmitter?,
	Hinge: CFrame,
	HingeInverse: CFrame,
	RestLid: CFrame,
	RestCrest: CFrame?,
	CrestOffset: CFrame?, -- the crest at rest, in the lid's space at rest
	Pivot: Vector3,
	PaidRandom: boolean,
	Live: boolean,
	Resting: boolean,
	Ease: Ease,
	State: string,
	Angle: number,
	CrestYaw: number,
	Written: Written,
	Answers: number,
	LastAnswerAt: number?,
	KnockAt: number?,
	KnockFrom: number?,
	Peak: number,
}

local HubShowpieces = {}

local initialized = false
local hubMap: Instance? = nil
local pieces: { [Model]: Piece } = {}
local owners: { [Instance]: Model } = {}
local pending: { [Model]: boolean } = {}
local warnAt: { [Model]: boolean } = {}
local prompts: { [ProximityPrompt]: { RBXScriptConnection } } = {}
local shown: { [ProximityPrompt]: boolean } = {}
local lowEndOverride: boolean? = nil
local reducedOverride: boolean? = nil
local paused = false
local active = false
local townOn = false
local lowEnd = false
local reduced = false
local dirty = true
local nextEval = 0
local writes = 0
local puffs = 0
local spent = 0
local frames = 0

-- ─── Motion ────────────────────────────────────────────────────────────────

local function lerp(a: number, b: number, alpha: number): number
	return a + (b - a) * alpha
end

local function eased(
	alpha: number,
	row: { Style: Enum.EasingStyle, Direction: Enum.EasingDirection }
): number
	return TweenService:GetValue(math.clamp(alpha, 0, 1), row.Style, row.Direction)
end

local function still(value: number, now: number): Ease
	return {
		From = value,
		To = value,
		Started = now,
		Seconds = 0,
		Style = EASING.NearOut.Style,
		Direction = EASING.NearOut.Direction,
	}
end

local function baseAt(ease: Ease, now: number): number
	if ease.Seconds <= 0 then
		return ease.To
	end
	return lerp(ease.From, ease.To, eased((now - ease.Started) / ease.Seconds, ease))
end

local function lidAt(piece: Piece, angle: number): CFrame
	if angle == 0 then
		return piece.RestLid
	end
	return piece.Hinge * CFrame.Angles(math.rad(angle), 0, 0) * piece.HingeInverse * piece.RestLid
end

-- The pose written: the lid at `angle`, the crest riding it, the pane and the light following it.
local function writePose(piece: Piece, angle: number, yaw: number, bob: number, lightOn: boolean)
	local w = piece.Written
	local lastAngle = w.Angle
	local lidMoved = lastAngle == nil or math.abs(angle - lastAngle) > SHOW.WriteDegrees
	if lidMoved then
		piece.Lid.CFrame = lidAt(piece, angle)
		w.Angle = angle
		writes += 1
	end
	local crest, offset, restCrest = piece.Crest, piece.CrestOffset, piece.RestCrest
	if crest and offset and restCrest then
		local lastYaw, lastBob = w.Yaw, w.Bob
		if
			lidMoved
			or lastYaw == nil
			or lastBob == nil
			or math.abs(yaw - lastYaw) > SHOW.WriteDegrees
			or math.abs(bob - lastBob) > SHOW.WriteValue
		then
			local lidAngle = w.Angle or 0
			local atRest = lidAngle == 0 and yaw == 0 and bob == 0
			local riding = CFrame.new(0, bob, 0) * CFrame.Angles(0, math.rad(yaw), 0)
			crest.CFrame = if atRest then restCrest else lidAt(piece, lidAngle) * offset * riding
			w.Yaw = yaw
			w.Bob = bob
			writes += 1
		end
	end
	local spill = piece.Row.Spill
	local k = math.clamp(angle / spill.FullAtDegrees, 0, 1)
	local pane = lerp(spill.PaneClosed, spill.PaneOpen, k)
	local lastPane = w.Pane
	if lastPane == nil or math.abs(pane - lastPane) > SHOW.WriteValue then
		piece.Pane.Transparency = pane
		w.Pane = pane
		writes += 1
	end
	local light = piece.Light
	if light then
		if w.LightOn ~= lightOn then
			light.Enabled = lightOn
			w.LightOn = lightOn
			writes += 1
		end
		local brightness = lerp(spill.LightMin, spill.LightMax, k)
		local lastLight = w.Light
		if lastLight == nil or math.abs(brightness - lastLight) > SHOW.WriteValue then
			light.Brightness = brightness
			w.Light = brightness
			writes += 1
		end
	end
end

local function greets(piece: Piece): boolean
	return not piece.PaidRandom or player:GetAttribute(POLICY_ATTRIBUTE) == true
end

-- The breath's base: up to NearDegrees while the prompt shows and this chest may greet, else back to 0.
local function updateNear(piece: Piece, now: number)
	local want = piece.Live and not lowEnd and not reduced and next(shown) ~= nil and greets(piece)
	local target = if want then piece.Row.NearDegrees else 0
	local ease = piece.Ease
	if ease.To == target then
		return
	end
	local row = if want then EASING.NearIn else EASING.NearOut
	piece.Ease = {
		From = baseAt(ease, now),
		To = target,
		Started = now,
		Seconds = if want then SHOW.NearInSeconds else SHOW.NearOutSeconds,
		Style = row.Style,
		Direction = row.Direction,
	}
end

local function puff(piece: Piece)
	local emitter = piece.Puff
	if emitter and not lowEnd and not reduced then
		emitter:Emit(piece.Row.Puff.Count)
		puffs += piece.Row.Puff.Count
	end
end

-- One frame of one chest.
local function drive(piece: Piece, now: number)
	if not piece.Live or lowEnd then
		piece.State = if piece.Live then "LowEnd" else "Dormant"
		piece.KnockAt = nil
		piece.KnockFrom = nil
		if not piece.Resting then
			piece.Resting = true
			piece.Ease = still(0, now)
			piece.Angle = 0
			piece.CrestYaw = 0
			writePose(piece, 0, 0, 0, false)
		end
		return
	end
	piece.Resting = false
	if reduced then
		piece.State = "Reduced"
		piece.KnockAt = nil
		piece.KnockFrom = nil
		if piece.Ease.From ~= 0 or piece.Ease.To ~= 0 then
			piece.Ease = still(0, now)
		end
		piece.Angle = SHOW.ReducedRestDegrees
		piece.CrestYaw = 0
		writePose(piece, SHOW.ReducedRestDegrees, 0, 0, true)
		return
	end
	local row = piece.Row
	local base = baseAt(piece.Ease, now)
	local angle = base
		+ row.BreathDegrees
			* (0.5 - 0.5 * math.cos(TAU * (now + row.PhaseSeconds) / row.BreathSeconds))
	local state = if piece.Ease.To > 0 or base > 0 then "Near" else "Idle"
	local knockAt = piece.KnockAt
	if knockAt and now >= knockAt then
		local from = piece.KnockFrom
		if from == nil then
			from = piece.Angle
			piece.KnockFrom = from
			piece.Peak = from
			puff(piece)
		end
		local t = now - knockAt
		if t < ANSWER.PeakSeconds then
			angle = lerp(from, row.PeakDegrees, eased(t / ANSWER.PeakSeconds, EASING.Peak))
		elseif t < ANSWER.PeakSeconds + ANSWER.DipSeconds then
			angle = lerp(
				row.PeakDegrees,
				ANSWER.DipDegrees,
				eased((t - ANSWER.PeakSeconds) / ANSWER.DipSeconds, EASING.Dip)
			)
		elseif t < KNOCK_SECONDS then
			local settle = (t - ANSWER.PeakSeconds - ANSWER.DipSeconds) / ANSWER.SettleSeconds
			angle = lerp(ANSWER.DipDegrees, angle, eased(settle, EASING.Settle))
		else
			piece.KnockAt = nil
			piece.KnockFrom = nil
		end
		if piece.KnockAt then
			state = "Answer"
			piece.Peak = math.max(piece.Peak, angle)
		end
	end
	local yaw, bob = 0, 0
	local crestRow = row.Crest
	if crestRow and piece.Crest then
		yaw = 360 * ((now / crestRow.TurnSeconds) % 1)
		bob = crestRow.BobStuds * (0.5 - 0.5 * math.cos(TAU * now / crestRow.BobSeconds))
	end
	piece.State = state
	piece.Angle = angle
	piece.CrestYaw = yaw
	writePose(piece, angle, yaw, bob, true)
end

-- ─── State ─────────────────────────────────────────────────────────────────

local function readLowEnd(): boolean
	if lowEndOverride ~= nil then
		return lowEndOverride
	end
	return RewardFx.IsLowEnd()
end

local function readReduced(): boolean
	if reducedOverride ~= nil then
		return reducedOverride
	end
	return RewardFx.IsReducedMotion()
end

local function hubActive(): boolean
	return not paused
		and player:GetAttribute(MODE_ATTRIBUTE) == nil
		and player:GetAttribute(CUTSCENE_ATTRIBUTE) ~= true
end

-- Whether HubDress has laid the town out: Workspace.Map's Layout attribute.
local function townLaid(): boolean
	local layout, map = LAYOUT, hubMap
	return layout ~= nil and map ~= nil and map:GetAttribute(layout.AppliedAttribute) == true
end

local function evaluate(now: number)
	active = hubActive()
	townOn = townLaid()
	lowEnd = readLowEnd()
	reduced = readReduced()
	local camera = workspace.CurrentCamera
	local from = if camera then camera.CFrame.Position else nil
	for _, piece in pieces do
		piece.Live = active
			and townOn
			and from ~= nil
			and (piece.Pivot - from).Magnitude <= SHOW.IdleRange
		updateNear(piece, now)
	end
end

local function step()
	if paused then
		return
	end
	local started = os.clock()
	if dirty or started >= nextEval then
		nextEval = started + SHOW.EvalSeconds
		dirty = false
		evaluate(started)
	end
	for _, piece in pieces do
		drive(piece, started)
	end
	if IS_STUDIO then
		spent += os.clock() - started
		frames += 1
	end
end

-- A Mode, the cutscene, the policy or the town changed: settled at once, not at the next frame.
local function refresh()
	if paused then
		return
	end
	local now = os.clock()
	evaluate(now)
	for _, piece in pieces do
		drive(piece, now)
	end
end

local function onTriggered(who: Player)
	if who ~= player or paused then
		return
	end
	local now = os.clock()
	evaluate(now)
	local answered = false
	for _, piece in pieces do
		local last = piece.LastAnswerAt
		if
			piece.Live
			and greets(piece)
			and (last == nil or now - last >= SHOW.AnswerCooldownSeconds)
		then
			piece.LastAnswerAt = now
			piece.Answers += 1
			answered = true
			if not lowEnd and not reduced then
				piece.KnockAt = now + piece.Row.DelaySeconds
				piece.KnockFrom = nil
			end
		end
	end
	if answered and SHOW.AnswerSound ~= "" then
		Sfx.Play(SHOW.AnswerSound)
	end
end

local function nearChanged()
	local now = os.clock()
	for _, piece in pieces do
		updateNear(piece, now)
	end
end

-- ─── Finding the chests and the prompt ─────────────────────────────────────

local function partOf(parent: Instance?, name: string): BasePart?
	local found = if parent then parent:FindFirstChild(name) else nil
	return if found and found:IsA("BasePart") then found else nil
end

-- The first contract part a model still lacks, or nil.
local function missingOf(model: Model, row: { [string]: any }): string?
	local body = partOf(model, PARTS.Body)
	local hinge = if body then body:FindFirstChild(PARTS.Hinge) else nil
	if not body then
		return PARTS.Body
	elseif not partOf(model, PARTS.Lid) then
		return PARTS.Lid
	elseif not partOf(model, PARTS.Pane) then
		return PARTS.Pane
	elseif not hinge or not hinge:IsA("Attachment") then
		return PARTS.Hinge
	elseif row.Crest and not partOf(model, PARTS.Crest) then
		return PARTS.Crest
	end
	return nil
end

local function bind(model: Model)
	local row = MODELS[model.Name]
	if pieces[model] or not row or not model:IsDescendantOf(workspace) then
		return
	end
	local missing = missingOf(model, row)
	if missing then
		if not warnAt[model] then
			warnAt[model] = true
			task.delay(SHOW.BindGraceSeconds, function()
				local map = hubMap
				local lacking = if map
						and model:IsDescendantOf(map)
						and not pieces[model]
					then missingOf(model, row)
					else nil
				if lacking then
					warn("[HubShowpieces] " .. model.Name .. " lacks " .. lacking)
				end
			end)
		end
		return
	end
	local body = partOf(model, PARTS.Body) :: BasePart
	local lid = partOf(model, PARTS.Lid) :: BasePart
	local pane = partOf(model, PARTS.Pane) :: BasePart
	local hinge = body:FindFirstChild(PARTS.Hinge) :: Attachment
	local crest = if row.Crest then partOf(model, PARTS.Crest) else nil
	local light = pane:FindFirstChild(PARTS.Light)
	local mouth = body:FindFirstChild(PARTS.Mouth)
	local crate = CRATES[row.CrateId]
	local hingeAt = hinge.WorldCFrame
	local now = os.clock()
	local piece: Piece = {
		Model = model,
		Row = row,
		Lid = lid,
		Crest = crest,
		Pane = pane,
		Light = if light and light:IsA("PointLight") then light else nil,
		Puff = if mouth and mouth:IsA("Attachment")
			then HubWorldFx.MakeEmitter(row.Puff, mouth)
			else nil,
		Hinge = hingeAt,
		HingeInverse = hingeAt:Inverse(),
		RestLid = lid.CFrame,
		RestCrest = if crest then crest.CFrame else nil,
		CrestOffset = if crest then lid.CFrame:ToObjectSpace(crest.CFrame) else nil,
		Pivot = model:GetPivot().Position,
		-- No crate row reads as paid random: the greeting fails closed. A PolicyBlocked row (Slice 12) greets as one too.
		PaidRandom = crate == nil or crate.PaidRandom ~= false or crate.PolicyBlocked == true,
		Live = false,
		Resting = false,
		Ease = still(0, now),
		State = "Dormant",
		Angle = 0,
		CrestYaw = 0,
		Written = {},
		Answers = 0,
		LastAnswerAt = nil,
		KnockAt = nil,
		KnockFrom = nil,
		Peak = 0,
	}
	local spill = piece.Light
	if spill then
		spill.Color = row.Spill.Color
		writes += 1
	end
	pieces[model] = piece
	for _, inst in { model, body, lid, pane, hinge, crest, light, mouth } :: { Instance? } do
		if inst then
			owners[inst] = model
		end
	end
	dirty = true
end

-- A showpiece that lost a part, or went: forgotten, and put back at rest if anything of it stays.
local function forget(model: Model)
	local piece = pieces[model]
	if not piece then
		return
	end
	pieces[model] = nil
	for inst, owner in owners do
		if owner == model then
			owners[inst] = nil
		end
	end
	piece.Lid.CFrame = piece.RestLid
	local crest, restCrest = piece.Crest, piece.RestCrest
	if crest and restCrest then
		crest.CFrame = restCrest
	end
	piece.Pane.Transparency = piece.Row.Spill.PaneClosed
	local light, emitter = piece.Light, piece.Puff
	if light then
		light.Enabled = false
	end
	if emitter then
		emitter:Destroy()
	end
end

local function showpieceOf(d: Instance): Model?
	local at: Instance? = d
	while at and at ~= hubMap do
		if at:IsA("Model") and MODELS[at.Name] then
			return at
		end
		at = at.Parent
	end
	return nil
end

local function watchPrompt(prompt: ProximityPrompt)
	local part = prompt.Parent
	if prompts[prompt] or not part or part:GetAttribute(STATION_ATTRIBUTE) ~= SHOW.Station then
		return
	end
	prompts[prompt] = {
		prompt.PromptShown:Connect(function()
			shown[prompt] = true
			nearChanged()
		end),
		prompt.PromptHidden:Connect(function()
			shown[prompt] = nil
			nearChanged()
		end),
		prompt.Triggered:Connect(onTriggered),
	}
end

local function onMapDescendant(d: Instance)
	if d:IsA("ProximityPrompt") and d.Name == STATION_PROMPT then
		watchPrompt(d)
	end
	local model = showpieceOf(d)
	if model and not pieces[model] and not pending[model] then
		-- After the rest of what arrived with it: a model streams in whole.
		pending[model] = true
		task.defer(function()
			pending[model] = nil
			bind(model)
		end)
	end
end

local function onMapRemoving(d: Instance)
	if d:IsA("ProximityPrompt") then
		local connections = prompts[d]
		if connections then
			prompts[d] = nil
			shown[d] = nil
			for _, connection in connections do
				connection:Disconnect()
			end
			nearChanged()
		end
	end
	local model = owners[d]
	if model then
		forget(model)
	end
	if d:IsA("Model") then
		warnAt[d] = nil
	end
end

function HubShowpieces.Init()
	if initialized then
		return
	end
	initialized = true
	player:GetAttributeChangedSignal(MODE_ATTRIBUTE):Connect(refresh)
	player:GetAttributeChangedSignal(CUTSCENE_ATTRIBUTE):Connect(refresh)
	player:GetAttributeChangedSignal(POLICY_ATTRIBUTE):Connect(refresh)
	RunService.Heartbeat:Connect(step)
	local map = workspace:WaitForChild(WORLD.Dress.MapName, HUB.MapWaitSeconds)
	if not map then
		return
	end
	hubMap = map
	local layout = LAYOUT
	if layout then
		map:GetAttributeChangedSignal(layout.AppliedAttribute):Connect(refresh)
	end
	map.DescendantAdded:Connect(onMapDescendant)
	map.DescendantRemoving:Connect(onMapRemoving)
	for _, d in map:GetDescendants() do
		onMapDescendant(d)
	end
end

-- ─── For the checks ────────────────────────────────────────────────────────

function HubShowpieces.Debug(): { [string]: any }
	local models: { [string]: { [string]: any } } = {}
	local now = os.clock()
	local watched = 0
	for _ in prompts do
		watched += 1
	end
	for _, piece in pieces do
		models[piece.Model.Name] = {
			state = piece.State,
			angle = piece.Angle,
			base = baseAt(piece.Ease, now),
			crestYaw = piece.CrestYaw,
			pane = piece.Written.Pane,
			light = piece.Written.Light,
			lightOn = piece.Written.LightOn == true,
			answers = piece.Answers,
			lastAnswerAt = piece.LastAnswerAt,
			knockAt = piece.KnockAt,
			peak = piece.Peak,
			greets = greets(piece),
			live = piece.Live,
		}
	end
	return {
		active = active,
		townOn = townOn,
		lowEnd = lowEnd,
		reduced = reduced,
		paused = paused,
		near = next(shown) ~= nil,
		prompts = watched,
		writes = writes,
		puffs = puffs,
		models = models,
	}
end

function HubShowpieces.Costs(clear: boolean?): { [string]: number }
	local out = { frames = frames, ms = spent / math.max(frames, 1) * 1000 }
	if clear then
		spent = 0
		frames = 0
	end
	return out
end

-- A check's control: every chest at rest once, and nothing here runs, for the cost of having none.
function HubShowpieces._SetPaused(on: boolean)
	assert(IS_STUDIO, "HubShowpieces._SetPaused is Studio only")
	paused = on
	if on then
		active = false
		local now = os.clock()
		for _, piece in pieces do
			piece.Live = false
			drive(piece, now)
		end
	else
		dirty = true
	end
end

function HubShowpieces._SetLowEnd(on: boolean?)
	assert(IS_STUDIO, "HubShowpieces._SetLowEnd is Studio only")
	lowEndOverride = on
	dirty = true
end

function HubShowpieces._SetReduced(on: boolean?)
	assert(IS_STUDIO, "HubShowpieces._SetReduced is Studio only")
	reducedOverride = on
	dirty = true
end

return HubShowpieces
