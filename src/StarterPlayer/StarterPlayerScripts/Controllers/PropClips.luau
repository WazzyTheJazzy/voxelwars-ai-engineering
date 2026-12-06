--!strict
--[[
	PropClips (client)
	==================
	Plays Shared.PropClipData on a model's separate anchored parts, setting CFrame and Size. Client
	only, nothing replicates. The chest's Body, Lid and Lock use it; a character uses AnimationPlayer.

	DATA FORMAT (Shared/PropClipData.luau, written by the designer's exporter):

	return {
		Version = "<anything that changes with the data>",
		Clips = {
			Chest_Burst = {
				Length = 0.6,      -- seconds
				Loop = false,      -- optional
				Events = {         -- optional; each fires once per pass, in time order
					{ Time = 0, Name = "LockPop" },
				},
				Pivots = {         -- optional; the point a part turns and scales about, in model
					Lid = { 0, 2.6, 2 }, -- space (studs). Default: the part's own rest centre
				},
				Tracks = {         -- a part with no track stays where it is
					Lid = {        -- keys in time order; before the first and after the last, the end key holds
						{ Time = 0, Rot = { 0, 0, 0 } },
						{ Time = 0.2, Pos = { 0, 0, 0 }, Rot = { 112, 0, 0 }, Scale = { 1, 1, 1 }, Ease = "Out" },
					},
				},
			},
		},
	}

	Every key is relative to the model's rest pose, in the model's own axes, in Roblox space (+Y up, the
	model's front faces -Z). Blender's (x, y, z) is Roblox's (-x, z, y), as in tools/anim/export_clips.py.
	  Pos    studs added to the pivot. Missing means { 0, 0, 0 }
	  Rot    degrees, CFrame.Angles(x, y, z) order, about the pivot. Missing means { 0, 0, 0 }
	  Scale  a share of the rest Size, about the pivot. Missing means { 1, 1, 1 }
	  Ease   how this key moves on to the next: "Linear" (the default), "In", "Out", "InOut" (Quad)
	         or "Back" (overshoots). Bake a dense track if a curve needs more than that
	So a part ends up at: restPivot * T(pivot + Pos) * Rot * T((restCentre - pivot) * Scale), keeping its
	rest rotation, and Size = restSize * Scale.

	API: Has(clip), Length(clip), EventTimes(clip, name), Capture(model), Sample(model, clip, seconds),
	Reset(model), Play(model, clip, { Loop, Speed, OnEvent }) -> stop().
	Capture records the rest pose: call it once the model is placed, before anything moves it. Sample
	and Play capture on first use otherwise. A missing clip warns once and does nothing.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local PropClipData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PropClipData"))

type Key = { Time: number, Pos: Vector3, Rot: CFrame, Scale: Vector3, Ease: string? }
type ClipEvent = { Time: number, Name: string }
type Compiled = {
	Length: number,
	Loop: boolean,
	Events: { ClipEvent },
	Pivots: { [string]: Vector3 },
	Tracks: { [string]: { Key } },
}
type RestPart = { Part: BasePart, Local: CFrame, Size: Vector3 }
type Rest = { Pivot: CFrame, Parts: { [string]: RestPart } }
export type PlayOptions = { Loop: boolean?, Speed: number?, OnEvent: ((string) -> ())? }

local EASES: { [string]: { Style: Enum.EasingStyle, Direction: Enum.EasingDirection } } = {
	In = { Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.In },
	Out = { Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.Out },
	InOut = { Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.InOut },
	Back = { Style = Enum.EasingStyle.Back, Direction = Enum.EasingDirection.Out },
}

local PropClips = {}

local compiled: { [string]: Compiled } = {}
local rests: { [Model]: Rest } = setmetatable({}, { __mode = "k" }) :: any
local warned: { [string]: boolean } = {}

local function noop() end

local function warnOnce(clipName: string)
	if not warned[clipName] then
		warned[clipName] = true
		warn("[PropClips] no clip " .. clipName)
	end
end

local function vectorOf(values: { number }?, default: Vector3): Vector3
	return if values then Vector3.new(values[1], values[2], values[3]) else default
end

local function compileKey(raw: any): Key
	local rot = vectorOf(raw.Rot, Vector3.zero)
	return {
		Time = raw.Time,
		Pos = vectorOf(raw.Pos, Vector3.zero),
		Rot = CFrame.Angles(math.rad(rot.X), math.rad(rot.Y), math.rad(rot.Z)),
		Scale = vectorOf(raw.Scale, Vector3.one),
		Ease = raw.Ease,
	}
end

local function clipOf(clipName: string): Compiled?
	local done = compiled[clipName]
	if done then
		return done
	end
	local raw = (PropClipData :: any).Clips[clipName]
	if not raw then
		return nil
	end
	local tracks: { [string]: { Key } } = {}
	for partName, keys in raw.Tracks do
		local list: { Key } = table.create(#keys)
		for index, key in keys do
			list[index] = compileKey(key)
		end
		tracks[partName] = list
	end
	local pivots: { [string]: Vector3 } = {}
	for partName, point in raw.Pivots or {} do
		pivots[partName] = vectorOf(point, Vector3.zero)
	end
	local clip: Compiled = {
		Length = raw.Length,
		Loop = raw.Loop == true,
		Events = raw.Events or {},
		Pivots = pivots,
		Tracks = tracks,
	}
	compiled[clipName] = clip
	return clip
end

local function poseAt(keys: { Key }, seconds: number): (Vector3, CFrame, Vector3)
	local first = keys[1]
	if seconds <= first.Time then
		return first.Pos, first.Rot, first.Scale
	end
	for index = 2, #keys do
		local key = keys[index]
		if seconds < key.Time then
			local from = keys[index - 1]
			local alpha = (seconds - from.Time) / (key.Time - from.Time)
			local ease = if from.Ease then EASES[from.Ease] else nil
			if ease then
				alpha = TweenService:GetValue(alpha, ease.Style, ease.Direction)
			end
			return from.Pos:Lerp(key.Pos, alpha),
				from.Rot:Lerp(key.Rot, alpha),
				from.Scale:Lerp(key.Scale, alpha)
		end
	end
	local last = keys[#keys]
	return last.Pos, last.Rot, last.Scale
end

function PropClips.Has(clipName: string): boolean
	return clipOf(clipName) ~= nil
end

function PropClips.Length(clipName: string): number?
	local clip = clipOf(clipName)
	return if clip then clip.Length else nil
end

-- The times of one event in a clip, in order. Empty when the clip or the event is missing.
function PropClips.EventTimes(clipName: string, eventName: string): { number }
	local times: { number } = {}
	local clip = clipOf(clipName)
	for _, event in if clip then clip.Events else {} do
		if event.Name == eventName then
			table.insert(times, event.Time)
		end
	end
	table.sort(times)
	return times
end

function PropClips.Capture(model: Model)
	local pivot = model:GetPivot()
	local parts: { [string]: RestPart } = {}
	for _, inst in model:GetDescendants() do
		if inst:IsA("BasePart") and inst.Anchored and not parts[inst.Name] then
			parts[inst.Name] =
				{ Part = inst, Local = pivot:ToObjectSpace(inst.CFrame), Size = inst.Size }
		end
	end
	rests[model] = { Pivot = pivot, Parts = parts }
end

local function restOf(model: Model): Rest
	local rest = rests[model]
	if not rest then
		PropClips.Capture(model)
		rest = rests[model]
	end
	return rest
end

-- Poses every tracked part at a time in the clip. False when the clip is missing.
function PropClips.Sample(model: Model, clipName: string, seconds: number): boolean
	local clip = clipOf(clipName)
	if not clip then
		warnOnce(clipName)
		return false
	end
	local rest = restOf(model)
	for partName, keys in clip.Tracks do
		local entry = rest.Parts[partName]
		if entry then
			local pos, rot, scale = poseAt(keys, seconds)
			local centre = entry.Local.Position
			local pivot = clip.Pivots[partName] or centre
			local offset = (centre - pivot) * scale
			entry.Part.CFrame = rest.Pivot
				* CFrame.new(pivot + pos)
				* rot
				* CFrame.new(offset)
				* entry.Local.Rotation
			local size = entry.Size * scale
			if entry.Part.Size ~= size then
				entry.Part.Size = size
			end
		end
	end
	return true
end

function PropClips.Reset(model: Model)
	local rest = restOf(model)
	for _, entry in rest.Parts do
		entry.Part.CFrame = rest.Pivot * entry.Local
		entry.Part.Size = entry.Size
	end
end

local function fireEvents(clip: Compiled, from: number, to: number, onEvent: (string) -> ())
	for _, event in clip.Events do
		if event.Time >= from and event.Time < to then
			onEvent(event.Name)
		end
	end
end

-- Plays on Heartbeat. A clip that does not loop holds its last pose. Stopping leaves the pose as it is.
function PropClips.Play(model: Model, clipName: string, options: PlayOptions?): () -> ()
	local clip = clipOf(clipName)
	if not clip then
		warnOnce(clipName)
		return noop
	end
	local opts: PlayOptions = options or {}
	local loop = if opts.Loop == nil then clip.Loop else opts.Loop
	local speed = opts.Speed or 1
	local onEvent = opts.OnEvent
	local connection: RBXScriptConnection? = nil
	local function stop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end
	local elapsed = 0
	connection = RunService.Heartbeat:Connect(function(deltaTime: number)
		if not model.Parent then
			stop()
			return
		end
		local before = elapsed
		elapsed += deltaTime * speed
		local finished = elapsed >= clip.Length
		if onEvent then
			fireEvents(clip, before, math.min(elapsed, clip.Length + deltaTime), onEvent)
		end
		if finished and loop then
			elapsed %= math.max(clip.Length, deltaTime)
		elseif finished then
			stop()
			elapsed = clip.Length
		end
		PropClips.Sample(model, clipName, elapsed)
	end)
	PropClips.Sample(model, clipName, 0)
	return stop
end

return PropClips
