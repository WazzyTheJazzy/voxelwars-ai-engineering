--!strict
-- Fx: motion and particles (architecture-v2 A3, B9). The motion tokens as TweenInfo (pop, settle,
-- leave, count, float, easeCam), the emitter templates of ReplicatedStorage.Assets.Fx (bursts with
-- :Emit from a small pool per key, at most 40 particles a burst, and "on" copies at the template
-- Rate), screen-space flyers (coins and seed packets into MomentGui.FlyLayer), pooled world
-- FloatText, the hop and the fade-lift. Everything here is client-local presentation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local ClientState = require(script.Parent.ClientState)

type Flyer = {
	sprite: ImageLabel,
	from: Vector2,
	to: GuiObject | Vector2,
	layer: GuiObject,
	startAt: number,
	seconds: number,
	size: UDim2,
	onArrive: (() -> ())?,
}

local Motion = Balance.Motion

local MAX_BURST = 40 -- A3 and B13: at most 40 particles in one burst
local POOL_PER_KEY = 4 -- B13: burst emitters pooled 4 per key
local BURST_DEFAULT = "BurstDefault" -- the template's own burst size (attribute)
local BURST_SHARE = "BurstShare" -- each emitter's share of a burst (attribute)
local FLOAT_RISE_STUDS = 2 -- handoff: FloatText rises 2 studs while it fades
local FLY_ARRIVE_SCALE = 0.7 -- handoff: flyers shrink to 70% on arrival
local FLY_ARC_SHARE = 0.2 -- the flight's arc height as a share of its length
local FLY_STAGGER_SECONDS = 0.05 -- between the sprites of one flight
local ASSET_WAIT_SECONDS = 5 -- how long init waits for a replicated Assets template

local INFO: { [string]: TweenInfo } = {
	pop = TweenInfo.new(Motion.PopSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	settle = TweenInfo.new(Motion.SettleSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	leave = TweenInfo.new(Motion.LeaveSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
	count = TweenInfo.new(Motion.CountMinSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	float = TweenInfo.new(
		Motion.FloatSeconds,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut,
		-1,
		true
	),
	easeCam = TweenInfo.new(
		Motion.EaseCamSeconds,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut
	),
}

local Fx = {}

local _templates: Instance? = nil
local _coinSprite: ImageLabel? = nil
local _seedSprite: ImageLabel? = nil
local _floatTemplate: BillboardGui? = nil
local _flyLayer: GuiObject? = nil
local _pool: Instance? = nil
local _bursts: { [string]: { attachments: { Attachment }, nextIndex: number } } = {}
local _floats: { BillboardGui } = {}
local _flyers: { Flyer } = {}
local _wiggles: { [GuiObject]: number } = setmetatable({}, { __mode = "k" }) :: any
local _hopHomes: { [GuiObject]: UDim2 } = setmetatable({}, { __mode = "k" }) :: any
local _warned: { [string]: boolean } = {}

-- Tokens -------------------------------------------------------------------------------------

-- The TweenInfo of a motion token, optionally with another duration.
function Fx.info(token: string, seconds: number?): TweenInfo
	local base = INFO[token] or INFO.settle
	if seconds == nil then
		return base
	end
	return TweenInfo.new(
		seconds,
		base.EasingStyle,
		base.EasingDirection,
		base.RepeatCount,
		base.Reverses
	)
end

function Fx.tween(
	instance: Instance,
	token: string,
	goals: { [string]: any },
	seconds: number?
): Tween
	local tween = TweenService:Create(instance, Fx.info(token, seconds), goals)
	tween:Play()
	return tween
end

-- A UIScale from `from` up to 1 (pop): an element appearing.
function Fx.popIn(scale: UIScale?, from: number)
	if scale then
		scale.Scale = from
		Fx.tween(scale, "pop", { Scale = 1 })
	end
end

-- A UIScale 1 -> peak -> 1: a bump on a change.
function Fx.bump(scale: UIScale?, peak: number)
	if scale == nil then
		return
	end
	local up = Fx.tween(scale, "pop", { Scale = peak })
	up.Completed:Once(function(state: Enum.PlaybackState)
		if state == Enum.PlaybackState.Completed then
			Fx.tween(scale, "settle", { Scale = 1 })
		end
	end)
end

-- Rotation 0 -> -degrees -> 0.8 x degrees -> 0 (two pops); a newer wiggle replaces a running one.
function Fx.wiggle(gui: GuiObject, degrees: number)
	local token = (_wiggles[gui] or 0) + 1
	_wiggles[gui] = token
	task.spawn(function()
		for _, angle in { -degrees, degrees * 0.8, 0 } do
			if _wiggles[gui] ~= token then
				return
			end
			Fx.tween(gui, "pop", { Rotation = angle }).Completed:Wait()
		end
	end)
end

-- A hop (handoff 11.2): Position Y rises by rise of the parent's height (pop) and settles back, for
-- an element whose Size an aspect constraint holds. A newer hop restarts from the same home.
function Fx.hop(gui: GuiObject, rise: number)
	local home = _hopHomes[gui] or gui.Position
	_hopHomes[gui] = home
	gui.Position = home
	local up = UDim2.new(home.X, UDim.new(home.Y.Scale - rise, home.Y.Offset))
	Fx.tween(gui, "pop", { Position = up }).Completed:Once(function(state: Enum.PlaybackState)
		if state == Enum.PlaybackState.Completed then
			Fx.tween(gui, "settle", { Position = home })
		end
	end)
end

-- Emitters -----------------------------------------------------------------------------------

local function template(key: string): Attachment?
	local folder = _templates
	local found = if folder then folder:FindFirstChild(key) else nil
	if found and found:IsA("Attachment") then
		return found
	end
	if not _warned[key] then
		_warned[key] = true
		warn("Fx: ReplicatedStorage.Assets.Fx." .. key .. " is missing")
	end
	return nil
end

local function emitters(root: Instance): { ParticleEmitter }
	local list: { ParticleEmitter } = {}
	for _, child in root:GetChildren() do
		if child:IsA("ParticleEmitter") then
			table.insert(list, child)
		end
	end
	return list
end

-- A burst of the template at a point: each emitter emits its BurstShare of count (the template's
-- BurstDefault when nil), at most MAX_BURST in all.
function Fx.burst(key: string, at: Vector3 | CFrame, count: number?)
	local pool = _bursts[key]
	if pool == nil then
		local source = template(key)
		if source == nil then
			return
		end
		pool = { attachments = {}, nextIndex = 1 }
		for _ = 1, POOL_PER_KEY do
			local copy = source:Clone()
			copy.Parent = workspace.Terrain
			table.insert(pool.attachments, copy)
		end
		_bursts[key] = pool
	end
	local attachment = pool.attachments[pool.nextIndex]
	pool.nextIndex = pool.nextIndex % #pool.attachments + 1
	attachment.WorldCFrame = if typeof(at) == "CFrame" then at else CFrame.new(at)
	local total = math.min(count or ClientState.num(attachment, BURST_DEFAULT), MAX_BURST)
	for _, emitter in emitters(attachment) do
		local share = ClientState.finite(emitter:GetAttribute(BURST_SHARE)) or 1
		emitter:Emit(math.max(1, math.round(total * share)))
	end
end

-- An "on" copy of the template under parent (a part, or Terrain), its emitters Enabled at the
-- template Rate; maxRate caps all of them together. Fx.release turns it off.
function Fx.attach(key: string, parent: Instance, at: CFrame?, maxRate: number?): Attachment?
	local source = template(key)
	if source == nil then
		return nil
	end
	local copy = source:Clone()
	copy.CFrame = at or CFrame.identity
	local list = emitters(copy)
	for _, emitter in list do
		if maxRate then
			emitter.Rate = math.min(emitter.Rate, maxRate / #list)
		end
		emitter.Enabled = true
	end
	copy.Parent = parent
	return copy
end

function Fx.release(attachment: Attachment?)
	if attachment then
		attachment:Destroy()
	end
end

-- A local copy of a part rises studs over seconds (leave) while the part and every painted piece of
-- its SurfaceGuis fade to 1, then goes: a SurfaceGui has no group transparency (handoff 11.2).
-- shown is the part's Transparency as players saw it (the server may have hidden it already).
function Fx.fadeLift(
	source: BasePart,
	parent: Instance,
	studs: number,
	seconds: number,
	shown: number
)
	local copy = source:Clone()
	copy.Anchored = true
	copy.CanCollide = false
	copy.CanQuery = false
	copy.CanTouch = false
	copy.Transparency = shown
	local info = Fx.info("leave", seconds)
	for _, descendant in copy:GetDescendants() do
		local goal: { [string]: number } = {}
		if descendant:IsA("SurfaceGui") then
			descendant.Enabled = true
		elseif descendant:IsA("UIStroke") then
			goal.Transparency = 1
		elseif descendant:IsA("GuiObject") then
			if descendant.BackgroundTransparency < 1 then
				goal.BackgroundTransparency = 1
			end
			if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
				goal.TextTransparency = 1
			elseif descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
				goal.ImageTransparency = 1
			end
		end
		if next(goal) ~= nil then
			TweenService:Create(descendant, info, goal):Play()
		end
	end
	copy.Parent = parent
	local lifted = copy.CFrame + Vector3.new(0, studs, 0)
	TweenService:Create(copy, info, { CFrame = lifted, Transparency = 1 }):Play()
	task.delay(seconds, copy.Destroy, copy)
end

-- Flyers -------------------------------------------------------------------------------------

-- The centre of a GUI element in a layer's pixels (MomentGui.FlyLayer by default).
function Fx.guiPoint(gui: GuiObject, layer: GuiObject?): Vector2
	local target = layer or _flyLayer
	local origin = if target then target.AbsolutePosition else Vector2.zero
	return gui.AbsolutePosition + gui.AbsoluteSize / 2 - origin
end

-- A world point in a layer's pixels, or nil behind the camera.
function Fx.worldPoint(position: Vector3, layer: GuiObject?): Vector2?
	local point = workspace.CurrentCamera:WorldToScreenPoint(position)
	if point.Z <= 0 then
		return nil
	end
	local target = layer or _flyLayer
	local origin = if target then target.AbsolutePosition else Vector2.zero
	return Vector2.new(point.X, point.Y) - origin
end

-- count sprites fly on a small arc from a point to a GUI element (or a point) in seconds and shrink
-- on arrival: coins when image is nil, else a seed packet showing image. onArrive runs once, when
-- the first sprite lands.
function Fx.fly(
	from: Vector2,
	to: GuiObject | Vector2,
	image: string?,
	count: number,
	seconds: number,
	onArrive: (() -> ())?,
	layer: GuiObject?
)
	local parent = layer or _flyLayer
	local source = if image then _seedSprite else _coinSprite
	if parent == nil or source == nil then
		if onArrive then
			task.spawn(onArrive)
		end
		return
	end
	for index = 1, math.max(1, count) do
		local sprite = source:Clone()
		if image then
			sprite.Image = image
		end
		sprite.AnchorPoint = Vector2.new(0.5, 0.5)
		sprite.Position = UDim2.fromOffset(from.X, from.Y)
		sprite.Visible = true
		sprite.Parent = parent
		table.insert(_flyers, {
			sprite = sprite,
			from = from,
			to = to,
			layer = parent,
			startAt = os.clock() + (index - 1) * FLY_STAGGER_SECONDS,
			seconds = seconds,
			size = sprite.Size,
			onArrive = if index == 1 then onArrive else nil,
		})
	end
end

local function stepFlyer(flyer: Flyer, now: number): boolean
	local alpha = math.clamp((now - flyer.startAt) / flyer.seconds, 0, 1)
	local to = flyer.to
	local target = if typeof(to) == "Vector2" then to else Fx.guiPoint(to, flyer.layer)
	local eased = 1 - (1 - alpha) ^ 2
	local position = flyer.from:Lerp(target, eased)
	local arc = 4 * eased * (1 - eased) * FLY_ARC_SHARE * (target - flyer.from).Magnitude
	flyer.sprite.Position = UDim2.fromOffset(position.X, position.Y - arc)
	local scale = 1 - (1 - FLY_ARRIVE_SCALE) * alpha
	local size = flyer.size
	flyer.sprite.Size = UDim2.new(
		size.X.Scale * scale,
		size.X.Offset * scale,
		size.Y.Scale * scale,
		size.Y.Offset * scale
	)
	return alpha >= 1
end

-- Floats -------------------------------------------------------------------------------------

-- A FloatText line rising from a part (pooled BillboardGuis): it starts height studs above the
-- part, rises FLOAT_RISE_STUDS and fades out over seconds.
function Fx.float(adornee: BasePart, text: string, seconds: number, height: number)
	local source = _floatTemplate
	local pool = _pool
	if source == nil or pool == nil then
		return
	end
	local gui = table.remove(_floats) or source:Clone()
	local label = gui:FindFirstChild("FloatLabel")
	if label == nil or not label:IsA("TextLabel") then
		gui:Destroy()
		return
	end
	gui.Adornee = adornee
	gui.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	label.Text = text
	label.TextTransparency = 0
	local strokes: { UIStroke } = {}
	for _, child in label:GetChildren() do
		if child:IsA("UIStroke") then
			child.Transparency = 0
			table.insert(strokes, child)
		end
	end
	gui.Enabled = true
	gui.Parent = pool
	local info = Fx.info("settle", seconds)
	TweenService:Create(gui, info, {
		StudsOffsetWorldSpace = Vector3.new(0, height + FLOAT_RISE_STUDS, 0),
	}):Play()
	TweenService:Create(label, info, { TextTransparency = 1 }):Play()
	for _, stroke in strokes do
		TweenService:Create(stroke, info, { Transparency = 1 }):Play()
	end
	task.delay(seconds, function()
		gui.Enabled = false
		gui.Adornee = nil
		table.insert(_floats, gui)
	end)
end

-- Loop and init ------------------------------------------------------------------------------

-- Every frame (FairClient's render dispatcher): the flyers.
function Fx.onRender()
	local now = os.clock()
	for index = #_flyers, 1, -1 do
		local flyer = _flyers[index]
		if stepFlyer(flyer, now) then
			table.remove(_flyers, index)
			flyer.sprite:Destroy()
			if flyer.onArrive then
				task.spawn(flyer.onArrive)
			end
		end
	end
end

local function templateOf(parent: Instance?, name: string, className: string): any
	local found = if parent then parent:WaitForChild(name, ASSET_WAIT_SECONDS) else nil
	if found and found:IsA(className) then
		return found
	end
	warn("Fx: ReplicatedStorage.Assets." .. name .. " is missing; that effect is skipped")
	return nil
end

function Fx.init(flyLayer: GuiObject, pool: Instance)
	_flyLayer = flyLayer
	_pool = pool
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	_templates = templateOf(assets, "Fx", "Folder")
	local ui = templateOf(assets, "Ui", "Folder")
	_coinSprite = templateOf(ui, "CoinSprite", "ImageLabel")
	_seedSprite = templateOf(ui, "SeedSprite", "ImageLabel")
	_floatTemplate = templateOf(ui, "FloatText", "BillboardGui")
end

return Fx
