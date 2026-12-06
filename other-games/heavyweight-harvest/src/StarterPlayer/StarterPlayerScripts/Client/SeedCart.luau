--!strict
-- SeedCart: the seed cart and Turnip the pony (architecture-v2 A1, A7, B9). Its place is a pure
-- function of workspace:GetServerTimeNow() and the replicated NextRestockAt, so every player sees
-- the same cart: it fades in at the road's end Cart.ApproachSeconds before each restock, rolls
-- along CartRoute (ordered by each part's RouteIndex) to the stall, unloads for
-- Cart.UnloadSeconds, turns, rolls back over Cart.LeaveSeconds and fades out; otherwise it hides.
-- It turns round on the spot over the unload's last Cart.TurnSeconds, the pony swinging out on the
-- side away from Hub.SeedStall, so it leaves pony first. Its facing turns by yaw the shortest way,
-- eased at TURN_RATE, and is set straight on the first frame it shows (a join, each new approach).
-- Wheels spin, the pony bobs, CartWheels and CartDust run while it moves. The Restock notify
-- plays the arrival beat (the bell, the keeper's line, the crates hop). Test hook: Phase.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)
local Stall = require(script.Parent.Stall)

local Cart = Balance.Cart
local Attr = Content.Attributes

local PARKED, APPROACH, UNLOAD, LEAVE = "Parked", "Approach", "Unload", "Leave"
local ROUTE_INDEX = "RouteIndex" -- world-builder: the route order (CartStop is the last)
local TURN_RATE = 3 -- the cart's facing eases toward its heading at this rate per second
local HALF_TURN_SLACK = math.rad(5) -- a turn this close to a half turn goes the way turnSide says
local FALLBACK_SIDE = 1 -- with no Hub.SeedStall: +1 turns the facing from +X toward +Z first
local PONY_STEP_STUDS = 1.5 -- one bob of the pony per this many studs rolled
local WHEELS = { "WheelLeft", "WheelRight" }
local CRATE_COUNT = 3 -- CartCrate1..3
local CRATE_HOP_RISE = 0.06 -- handoff 11.2: a crate picture hops Position Y 0.5 to 0.44 and back

local SeedCart = {}

local _model: Model? = nil
local _parts: { BasePart } = {}
local _offsets: { CFrame } = {}
local _wheel: { [BasePart]: boolean } = {}
local _pony: { [BasePart]: boolean } = {}
local _points: { Vector3 } = {}
local _along: { number } = {} -- the route length up to each point
local _total = 0
local _phase = ""
local _alpha = -1
local _facing = Vector3.new(0, 0, -1)
local _lastDistance: number? = nil
local _rolled = 0
local _moving = false
local _wheelSound: Sound? = nil
local _dust: { Attachment } = {}
local _crates: { { gui: SurfaceGui, picture: ImageLabel? } } = {}

-- The point and heading at a distance along the route (no heading on a leg straight up or down).
local function pointAt(distance: number): (Vector3, Vector3?)
	for index = 2, #_points do
		if distance <= _along[index] or index == #_points then
			local from, to = _points[index - 1], _points[index]
			local span = math.max(_along[index] - _along[index - 1], 1e-3)
			local share = math.clamp((distance - _along[index - 1]) / span, 0, 1)
			local heading = (to - from) * Vector3.new(1, 0, 1)
			return from:Lerp(to, share), if heading.Magnitude > 1e-3 then heading.Unit else nil
		end
	end
	return _points[1], nil
end

-- A flat direction's yaw (radians from +X toward +Z), and the flat direction of a yaw.
local function yawOf(direction: Vector3): number
	return math.atan2(direction.Z, direction.X)
end

local function facingAt(yaw: number): Vector3
	return Vector3.new(math.cos(yaw), 0, math.sin(yaw))
end

-- The way the cart turns when it must turn half round: +1 turns the facing from +X toward +Z
-- first. The pony swings out on the side away from Hub.SeedStall (found by name, like the Counter
-- in onRestock); with no stall, or the stall dead ahead or behind, FALLBACK_SIDE.
local function turnSide(position: Vector3, facing: Vector3): number
	local stall = ClientState.mapChild({ "Hub", "SeedStall" })
	local centre: Vector3? = nil
	if stall and stall:IsA("Model") then
		centre = stall:GetBoundingBox().Position
	elseif stall and stall:IsA("BasePart") then
		centre = stall.Position
	end
	if centre == nil then
		return FALLBACK_SIDE
	end
	-- the facing a quarter turn toward +1, where the pony points halfway round on that side
	local across = Vector3.new(-facing.Z, 0, facing.X):Dot(centre - position)
	if across < 0 then
		return 1
	elseif across > 0 then
		return -1
	end
	return FALLBACK_SIDE
end

-- `from` turned toward `to` (flat unit directions) by `share` of the shortest signed yaw between
-- them. Within HALF_TURN_SLACK of a half turn the shortest way is a coin toss: turnSide decides.
local function turnToward(from: Vector3, to: Vector3, share: number, position: Vector3): Vector3
	if share >= 1 then
		return to
	end
	local yaw = yawOf(from)
	local delta = (yawOf(to) - yaw + math.pi) % (2 * math.pi) - math.pi
	if math.abs(delta) > math.pi - HALF_TURN_SLACK then
		local side = turnSide(position, from)
		if delta * side < 0 then
			delta += side * 2 * math.pi
		end
	end
	return facingAt(yaw + delta * share)
end

-- Smoothstep: 0..1 eased in and out, so the turn-round starts and ends at rest.
local function easeInOut(share: number): number
	return share * share * (3 - 2 * share)
end

-- The phase, the distance along the route (nil while parked), how visible the cart is (0..1) and
-- how far it has turned round at the stall (0..1 over the unload's last Cart.TurnSeconds).
local function phaseAt(now: number): (string, number?, number, number)
	local nextRestock = ClientState.finite(ReplicatedStorage:GetAttribute(Attr.NextRestockAt))
	if nextRestock == nil or _total <= 0 then
		return PARKED, nil, 0, 0
	end
	local window = Balance.Shop.WindowSeconds
	local last = if now >= nextRestock then nextRestock else nextRestock - window
	local untilNext = last + window - now
	if untilNext <= Cart.ApproachSeconds then
		local alpha = math.clamp((Cart.ApproachSeconds - untilNext) / Cart.FadeSeconds, 0, 1)
		return APPROACH, _total * (1 - untilNext / Cart.ApproachSeconds), alpha, 0
	end
	local since = now - last
	if since < Cart.UnloadSeconds then
		local turnSeconds = math.min(Cart.TurnSeconds, Cart.UnloadSeconds)
		local turned = if turnSeconds > 0
			then math.clamp((since - Cart.UnloadSeconds) / turnSeconds + 1, 0, 1)
			else 0
		return UNLOAD, _total, 1, turned
	end
	since -= Cart.UnloadSeconds
	if since < Cart.LeaveSeconds then
		local alpha = math.clamp((Cart.LeaveSeconds - since) / Cart.FadeSeconds, 0, 1)
		return LEAVE, _total * (1 - since / Cart.LeaveSeconds), alpha, 0
	end
	return PARKED, nil, 0, 0
end

-- The cart crates: seed bags on the way in (the next stock is the server's until the restock),
-- this window's stock rarest first while it unloads, nothing on the way home.
local function renderCrates(hop: boolean)
	local out = _alpha > 0 and _phase ~= LEAVE
	local stocked = if _phase == UNLOAD then Stall.stockedCrops() else nil
	for number, crate in _crates do
		local crop = if stocked then stocked[number] else nil
		crate.gui.Enabled = out and (stocked == nil or crop ~= nil)
		local picture = crate.picture
		if picture then
			picture.Image = if crop
				then ClientState.cropImage(crop.id)
				else ClientState.itemImage("SeedBag")
			if hop and crop then
				Fx.hop(picture, CRATE_HOP_RISE)
			end
		end
	end
end

local function setAlpha(alpha: number)
	if alpha == _alpha then
		return
	end
	_alpha = alpha
	for _, part in _parts do
		part.LocalTransparencyModifier = 1 - alpha
	end
	renderCrates(false)
end

local function setMoving(moving: boolean)
	if moving == _moving then
		return
	end
	_moving = moving
	if moving and _wheelSound == nil and _model then
		_wheelSound = Sfx.loop("CartWheels", _model:FindFirstChild("CartBody"))
	elseif not moving then
		Sfx.stop(_wheelSound)
		_wheelSound = nil
	end
	for _, attachment in _dust do
		for _, emitter in attachment:GetChildren() do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = moving
			end
		end
	end
end

-- Every frame: the phase, the fade, and (while it is out) the cart, its wheels and the pony.
function SeedCart.onRender(dt: number)
	local model = _model
	if model == nil then
		return
	end
	local phase, distance, alpha, turned = phaseAt(ClientState.serverNow())
	if phase ~= _phase then
		_phase = phase
		ClientState.setHook(model, Attr.Phase, phase)
		renderCrates(false)
	end
	setAlpha(alpha)
	setMoving(distance ~= nil and alpha > 0 and phase ~= UNLOAD)
	if distance == nil or alpha <= 0 then
		_lastDistance = nil
		return
	end
	local position, heading = pointAt(distance)
	-- The facing eases down the route (home on LEAVE). Over the turn-round it follows the half turn
	-- exactly, as that is eased already and the same for every player. On the first frame after the
	-- cart was hidden (a join, a stream-in, a new approach) it faces its way at once.
	local wanted = _facing
	local share = math.clamp(dt * TURN_RATE, 0, 1)
	if heading and turned > 0 then
		local side = turnSide(position, heading)
		wanted = facingAt(yawOf(heading) + side * math.pi * easeInOut(turned))
		share = 1
	elseif heading then
		wanted = if phase == LEAVE then -heading else heading
	end
	if _lastDistance == nil then
		share = 1
	end
	_facing = turnToward(_facing, wanted, share, position)
	local previous = _lastDistance
	if previous then
		_rolled += math.abs(distance - previous)
	end
	_lastDistance = distance
	local cart = CFrame.lookAt(position, position + _facing)
	local spin = CFrame.Angles(-math.rad(Cart.WheelDegreesPerStud * _rolled), 0, 0)
	local bob = Vector3.new(
		0,
		math.abs(math.sin(_rolled * math.pi / PONY_STEP_STUDS)) * Cart.PonyBobStuds,
		0
	)
	local frames: { CFrame } = {}
	for index, part in _parts do
		local frame = cart * _offsets[index]
		if _wheel[part] then
			frame *= spin
		elseif _pony[part] then
			frame += bob
		end
		frames[index] = frame
	end
	workspace:BulkMoveTo(_parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- The Restock notify: the cart's arrival beat.
function SeedCart.onRestock()
	local counter = ClientState.mapPart({ "Hub", "SeedStall", "Counter" })
	if counter then
		Sfx.playAt("Restock", counter, { rollOff = Balance.Sfx.BellRollOffMaxStuds })
	end
	FairLife.keeperCart()
	Stall.onRestock()
	renderCrates(true)
end

function SeedCart.init()
	local model = ClientState.mapChild({ "FairPaths", "SeedCart" })
	local route = ClientState.mapChild({ "FairPaths", "CartRoute" })
	if model == nil or not model:IsA("Model") or route == nil then
		warn("SeedCart: Workspace.Map.FairPaths.SeedCart or CartRoute is missing; no cart rolls")
		return
	end
	_model = model
	local pivot = model:GetPivot()
	local pony = model:FindFirstChild("Pony")
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(_parts, descendant)
			table.insert(_offsets, pivot:ToObjectSpace(descendant.CFrame))
			_pony[descendant] = if pony and descendant:IsDescendantOf(pony) then true else nil
		end
	end
	for _, name in WHEELS do
		local wheel = ClientState.find(model, name, "BasePart")
		if wheel then
			_wheel[wheel] = true
			local dust = Fx.attach("CartDust", wheel)
			if dust then
				table.insert(_dust, dust)
			end
		end
	end
	for number = 1, CRATE_COUNT do
		local crate = model:FindFirstChild("CartCrate" .. number)
		local gui = ClientState.find(crate, "CrateGui", "SurfaceGui")
		if gui then
			local picture = ClientState.find(gui, "Picture", "ImageLabel")
			table.insert(_crates, { gui = gui, picture = picture })
		end
	end
	local stops: { BasePart } = {}
	for _, child in route:GetChildren() do
		if child:IsA("BasePart") and ClientState.finite(child:GetAttribute(ROUTE_INDEX)) then
			table.insert(stops, child)
		end
	end
	table.sort(stops, function(a: BasePart, b: BasePart): boolean
		return ClientState.num(a, ROUTE_INDEX) < ClientState.num(b, ROUTE_INDEX)
	end)
	for index, stop in stops do
		table.insert(_points, stop.Position)
		local step = if index > 1 then (stop.Position - _points[index - 1]).Magnitude else 0
		_total += step
		table.insert(_along, _total)
	end
	if #_points < 2 then
		warn("SeedCart: CartRoute needs two parts with a RouteIndex; the cart stays hidden")
		_total = 0
	else
		local _, heading = pointAt(0)
		if heading then
			_facing = heading
		end
	end
	setMoving(false)
	_phase = PARKED
	setAlpha(0)
	ClientState.setHook(model, Attr.Phase, PARKED)
	ClientState.on(ClientState.Section.Shop, function()
		renderCrates(false) -- the new stock replicates around the restock
	end)
end

return SeedCart
