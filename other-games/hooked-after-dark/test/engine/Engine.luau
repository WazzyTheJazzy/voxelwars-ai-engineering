--!nocheck
--[[
	MockRoblox: a headless Roblox runtime for testing game code outside Studio.

	What it simulates (enough to run the real server + client scripts together):
	  - Instance tree with STRICT member checking against the real Roblox API (ClassDB):
	    unknown properties/methods error exactly like Roblox ("X is not a valid member of Y"),
	    property assignments are type-checked ("Unable to assign property...").
	  - Separate server / client contexts (own module caches, RunService:IsServer, LocalPlayer).
	  - RemoteEvents with network latency, argument serialization rules, and the client queue.
	  - task library + virtual clock (os.clock/os.time/GetServerTimeNow), Heartbeat/RenderStepped.
	  - DataStores (shared across simulated servers), with Studio failure modes:
	      unpublished place  -> GetDataStore errors
	      API access off     -> UpdateAsync errors
	  - Players, characters, Backpack/tool equip, ProximityPrompts, GuiButtons, TweenService,
	    MarketplaceService, CollectionService and stub services.
	What it does NOT simulate: physics, rendering, real networking, animation.
	Every error thrown in any script thread is captured with a traceback.
]]

local DB = require("./ClassDB")
local Classes, EnumsDB = DB.Classes, DB.Enums

local Engine = {}
Engine.errors = {}
Engine.logs = {}
Engine.warnings = {}

---------------------------------------------------------------------------
-- Scheduler / virtual time
---------------------------------------------------------------------------
local S = { now = 0, queue = {}, seq = 0 }
Engine.S = S
local EPOCH = 1793000000
local threadCtx = setmetatable({}, { __mode = "k" })
local cancelled = setmetatable({}, { __mode = "k" })
Engine.harnessCtx = { kind = "harness", label = "harness", vm = {} }

function Engine.ctx()
	return threadCtx[coroutine.running()] or Engine.harnessCtx
end

local inErrorHook = false
local function recordError(ctx, err, co)
	local trace = co and debug.traceback(co) or debug.traceback()
	table.insert(Engine.errors, {
		ctx = ctx and ctx.label or "?",
		err = tostring(err),
		trace = trace,
		time = S.now,
	})
	-- like Roblox: fire ScriptContext.Error on the machine (server or that client) where it happened
	if Engine.onError and ctx and ctx.world and not inErrorHook then
		inErrorHook = true
		pcall(Engine.onError, ctx, tostring(err), trace)
		inErrorHook = false
	end
end

local function resume(co, ...)
	if cancelled[co] or coroutine.status(co) == "dead" then
		return
	end
	local ctx = threadCtx[co]
	if ctx and ctx.dead then
		return
	end
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		recordError(ctx, err, co)
	end
end
Engine.resume = resume

local function newThread(ctx, fn)
	local co = coroutine.create(fn)
	threadCtx[co] = ctx
	return co
end
Engine.newThread = newThread

local function schedule(t, co, ...)
	S.seq += 1
	table.insert(S.queue, { t = t, seq = S.seq, co = co, args = table.pack(...) })
end

local frameSignals = {} -- { {signal, clientOnly} } registered per world

function Engine.step(dt)
	S.now += dt
	for _, fs in frameSignals do
		if not fs.world.dead then
			fs.signal:Fire(dt)
		end
	end
	for _, w in Engine.worlds or {} do
		if not w.dead then
			w:_renderStep(dt)
		end
	end
	while true do
		local bestI, best = nil, nil
		for i, item in S.queue do
			if item.t <= S.now and (best == nil or item.t < best.t or (item.t == best.t and item.seq < best.seq)) then
				bestI, best = i, item
			end
		end
		if not bestI then
			break
		end
		table.remove(S.queue, bestI)
		resume(best.co, table.unpack(best.args, 1, best.args.n))
	end
end

local task = {}
function task.wait(d)
	d = math.max(tonumber(d) or 0, 1 / 60)
	local co = coroutine.running()
	if not threadCtx[co] then
		error("task.wait called from a non-script thread", 2)
	end
	local start = S.now
	schedule(S.now + d - 1e-9, co)
	coroutine.yield()
	return S.now - start
end
function task.spawn(f, ...)
	local co = if type(f) == "thread" then f else newThread(Engine.ctx(), f)
	resume(co, ...)
	return co
end
function task.defer(f, ...)
	local co = if type(f) == "thread" then f else newThread(Engine.ctx(), f)
	schedule(S.now, co, ...)
	return co
end
function task.delay(d, f, ...)
	local co = if type(f) == "thread" then f else newThread(Engine.ctx(), f)
	schedule(S.now + (tonumber(d) or 0), co, ...)
	return co
end
function task.cancel(co)
	cancelled[co] = true
end
function task.synchronize() end
function task.desynchronize() end
Engine.task = task

---------------------------------------------------------------------------
-- typeof + datatypes
---------------------------------------------------------------------------
local TYPE = {} -- metatable -> type name
local instData = setmetatable({}, { __mode = "k" })

local function typeof_(v)
	if instData[v] then
		return "Instance"
	end
	local mt = getmetatable(v)
	if mt and TYPE[mt] then
		return TYPE[mt]
	end
	return typeof(v)
end
Engine.typeof = typeof_

-- Vector3 -----------------------------------------------------------------
local V3 = {}
local V3MT = {}
TYPE[V3MT] = "Vector3"
local function v3(x, y, z)
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3MT)
end
V3MT.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	elseif k == "Unit" then
		local m = math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
		if m == 0 then
			return v3(0 / 0, 0 / 0, 0 / 0)
		end
		return v3(v.X / m, v.Y / m, v.Z / m)
	elseif k == "x" then
		return v.X
	elseif k == "y" then
		return v.Y
	elseif k == "z" then
		return v.Z
	elseif V3[k] then
		return V3[k]
	end
	error(tostring(k) .. " is not a valid member of Vector3", 2)
end
V3MT.__newindex = function(_, k)
	error(tostring(k) .. " cannot be assigned to", 2)
end
V3MT.__add = function(a, b)
	if getmetatable(a) ~= V3MT or getmetatable(b) ~= V3MT then
		error("invalid argument #2 (Vector3 expected)", 2)
	end
	return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
V3MT.__sub = function(a, b)
	if getmetatable(a) ~= V3MT or getmetatable(b) ~= V3MT then
		error("invalid argument #2 (Vector3 expected)", 2)
	end
	return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
V3MT.__mul = function(a, b)
	if type(a) == "number" then
		return v3(b.X * a, b.Y * a, b.Z * a)
	elseif type(b) == "number" then
		return v3(a.X * b, a.Y * b, a.Z * b)
	end
	return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V3MT.__div = function(a, b)
	if type(b) == "number" then
		return v3(a.X / b, a.Y / b, a.Z / b)
	end
	return v3(a.X / b.X, a.Y / b.Y, a.Z / b.Z)
end
V3MT.__unm = function(a)
	return v3(-a.X, -a.Y, -a.Z)
end
V3MT.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y and a.Z == b.Z
end
V3MT.__tostring = function(v)
	return string.format("%g, %g, %g", v.X, v.Y, v.Z)
end
function V3.Dot(a, b)
	return a.X * b.X + a.Y * b.Y + a.Z * b.Z
end
function V3.Cross(a, b)
	return v3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X)
end
function V3.Lerp(a, b, t)
	return a + (b - a) * t
end
function V3.Abs(a)
	return v3(math.abs(a.X), math.abs(a.Y), math.abs(a.Z))
end
local Vector3 = {
	new = v3,
	zero = v3(0, 0, 0),
	one = v3(1, 1, 1),
	xAxis = v3(1, 0, 0),
	yAxis = v3(0, 1, 0),
	zAxis = v3(0, 0, 1),
}

-- Vector2 -----------------------------------------------------------------
local V2MT = {}
TYPE[V2MT] = "Vector2"
local function v2(x, y)
	return setmetatable({ X = x or 0, Y = y or 0 }, V2MT)
end
V2MT.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y)
	end
	error(tostring(k) .. " is not a valid member of Vector2", 2)
end
V2MT.__add = function(a, b)
	return v2(a.X + b.X, a.Y + b.Y)
end
V2MT.__sub = function(a, b)
	return v2(a.X - b.X, a.Y - b.Y)
end
V2MT.__mul = function(a, b)
	if type(b) == "number" then
		return v2(a.X * b, a.Y * b)
	end
	return v2(a.X * b.X, a.Y * b.Y)
end
V2MT.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y
end
local Vector2 = { new = v2, zero = v2(0, 0), one = v2(1, 1) }

-- CFrame ------------------------------------------------------------------
-- stored as position + 3x3 rotation (row-major r00..r22)
local CFMT = {}
TYPE[CFMT] = "CFrame"
local CF = {}
local function cfRaw(x, y, z, r)
	return setmetatable({ x = x, y = y, z = z, r = r }, CFMT)
end
local ID = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
local function mulR(a, b)
	local r = {}
	for i = 0, 2 do
		for j = 0, 2 do
			r[i * 3 + j + 1] = a[i * 3 + 1] * b[j + 1] + a[i * 3 + 2] * b[3 + j + 1] + a[i * 3 + 3] * b[6 + j + 1]
		end
	end
	return r
end
local function transR(a)
	return { a[1], a[4], a[7], a[2], a[5], a[8], a[3], a[6], a[9] }
end
local function rotV(r, x, y, z)
	return r[1] * x + r[2] * y + r[3] * z, r[4] * x + r[5] * y + r[6] * z, r[7] * x + r[8] * y + r[9] * z
end
local function angles(rx, ry, rz)
	local cx, sx, cy, sy, cz, sz = math.cos(rx), math.sin(rx), math.cos(ry), math.sin(ry), math.cos(rz), math.sin(rz)
	local Rx = { 1, 0, 0, 0, cx, -sx, 0, sx, cx }
	local Ry = { cy, 0, sy, 0, 1, 0, -sy, 0, cy }
	local Rz = { cz, -sz, 0, sz, cz, 0, 0, 0, 1 }
	return cfRaw(0, 0, 0, mulR(mulR(Rx, Ry), Rz))
end
CFMT.__index = function(c, k)
	if k == "Position" or k == "p" then
		return v3(c.x, c.y, c.z)
	elseif k == "X" then
		return c.x
	elseif k == "Y" then
		return c.y
	elseif k == "Z" then
		return c.z
	elseif k == "LookVector" then
		return v3(-c.r[3], -c.r[6], -c.r[9])
	elseif k == "RightVector" then
		return v3(c.r[1], c.r[4], c.r[7])
	elseif k == "UpVector" then
		return v3(c.r[2], c.r[5], c.r[8])
	elseif k == "Rotation" then
		return cfRaw(0, 0, 0, c.r)
	elseif CF[k] then
		return CF[k]
	end
	error(tostring(k) .. " is not a valid member of CFrame", 2)
end
CFMT.__mul = function(a, b)
	if getmetatable(b) == CFMT then
		local x, y, z = rotV(a.r, b.x, b.y, b.z)
		return cfRaw(a.x + x, a.y + y, a.z + z, mulR(a.r, b.r))
	elseif getmetatable(b) == V3MT then
		local x, y, z = rotV(a.r, b.X, b.Y, b.Z)
		return v3(a.x + x, a.y + y, a.z + z)
	end
	error("invalid argument #2 to CFrame * (CFrame or Vector3 expected)", 2)
end
CFMT.__add = function(a, b)
	if getmetatable(b) ~= V3MT then
		error("CFrame + expects Vector3", 2)
	end
	return cfRaw(a.x + b.X, a.y + b.Y, a.z + b.Z, a.r)
end
CFMT.__sub = function(a, b)
	if getmetatable(b) ~= V3MT then
		error("CFrame - expects Vector3", 2)
	end
	return cfRaw(a.x - b.X, a.y - b.Y, a.z - b.Z, a.r)
end
CFMT.__eq = function(a, b)
	return a.x == b.x and a.y == b.y and a.z == b.z
end
CFMT.__tostring = function(c)
	return string.format("CFrame(%g, %g, %g)", c.x, c.y, c.z)
end
-- true 3x3 inverse (a transpose would compound float error frame after frame)
local function invR(m)
	local a, b, c, d, e, f, g, h, i = table.unpack(m)
	local A, B, C = e * i - f * h, -(d * i - f * g), d * h - e * g
	local det = a * A + b * B + c * C
	if math.abs(det) < 1e-12 then
		return transR(m)
	end
	local inv = 1 / det
	return {
		A * inv, -(b * i - c * h) * inv, (b * f - c * e) * inv,
		B * inv, (a * i - c * g) * inv, -(a * f - c * d) * inv,
		C * inv, -(a * h - b * g) * inv, (a * e - b * d) * inv,
	}
end
function CF.Inverse(c)
	local ri = invR(c.r)
	local x, y, z = rotV(ri, -c.x, -c.y, -c.z)
	return cfRaw(x, y, z, ri)
end
function CF.PointToObjectSpace(c, v)
	local rt = invR(c.r)
	local x, y, z = rotV(rt, v.X - c.x, v.Y - c.y, v.Z - c.z)
	return v3(x, y, z)
end
function CF.PointToWorldSpace(c, v)
	return c * v
end
function CF.VectorToWorldSpace(c, v)
	return v3(rotV(c.r, v.X, v.Y, v.Z))
end
function CF.ToObjectSpace(a, b)
	return CF.Inverse(a) * b
end
function CF.ToWorldSpace(a, b)
	return a * b
end
function CF.Lerp(a, b, t)
	return cfRaw(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t, if t < 0.5 then a.r else b.r)
end
function CF.GetComponents(c)
	return c.x, c.y, c.z, table.unpack(c.r)
end
local CFrame = {}
function CFrame.new(a, b, c)
	if a == nil then
		return cfRaw(0, 0, 0, ID)
	end
	if getmetatable(a) == V3MT then
		if b and getmetatable(b) == V3MT then
			return CFrame.lookAt(a, b)
		end
		return cfRaw(a.X, a.Y, a.Z, ID)
	end
	if type(a) ~= "number" or type(b) ~= "number" or type(c) ~= "number" then
		error("CFrame.new: invalid arguments", 2)
	end
	return cfRaw(a, b, c, ID)
end
function CFrame.Angles(rx, ry, rz)
	return angles(rx, ry, rz)
end
CFrame.fromEulerAnglesXYZ = CFrame.Angles
function CFrame.fromOrientation(rx, ry, rz)
	local a = angles(0, ry, 0)
	local b = angles(rx, 0, 0)
	local c = angles(0, 0, rz)
	return a * b * c
end
function CFrame.lookAt(pos, target)
	local look = (target - pos).Unit
	local up = v3(0, 1, 0)
	local right = V3.Cross(look, up)
	if right.Magnitude < 1e-6 then
		right = v3(1, 0, 0)
	end
	right = right.Unit
	local up2 = V3.Cross(right, look)
	-- columns: right, up, -look
	return cfRaw(pos.X, pos.Y, pos.Z, { right.X, up2.X, -look.X, right.Y, up2.Y, -look.Y, right.Z, up2.Z, -look.Z })
end
CFrame.identity = cfRaw(0, 0, 0, ID)

-- Color3 ------------------------------------------------------------------
local C3MT = {}
TYPE[C3MT] = "Color3"
local C3 = {}
local function c3(r, g, b)
	return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, C3MT)
end
C3MT.__index = function(_, k)
	if C3[k] then
		return C3[k]
	end
	error(tostring(k) .. " is not a valid member of Color3", 2)
end
C3MT.__eq = function(a, b)
	return a.R == b.R and a.G == b.G and a.B == b.B
end
function C3.Lerp(a, b, t)
	return c3(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end
local Color3 = {
	new = c3,
	fromRGB = function(r, g, b)
		return c3((r or 0) / 255, (g or 0) / 255, (b or 0) / 255)
	end,
	fromHSV = function(h, sat, v)
		local i = math.floor(h * 6)
		local f = h * 6 - i
		local p, q, t = v * (1 - sat), v * (1 - f * sat), v * (1 - (1 - f) * sat)
		i = i % 6
		if i == 0 then
			return c3(v, t, p)
		elseif i == 1 then
			return c3(q, v, p)
		elseif i == 2 then
			return c3(p, v, t)
		elseif i == 3 then
			return c3(p, q, v)
		elseif i == 4 then
			return c3(t, p, v)
		end
		return c3(v, p, q)
	end,
}

-- UDim / UDim2 ------------------------------------------------------------
local UDMT = {}
TYPE[UDMT] = "UDim"
local function udim(s, o)
	return setmetatable({ Scale = s or 0, Offset = o or 0 }, UDMT)
end
UDMT.__index = function(_, k)
	error(tostring(k) .. " is not a valid member of UDim", 2)
end
UDMT.__add = function(a, b)
	return udim(a.Scale + b.Scale, a.Offset + b.Offset)
end
local UD2MT = {}
TYPE[UD2MT] = "UDim2"
local function udim2(xs, xo, ys, yo)
	return setmetatable({ X = udim(xs, xo), Y = udim(ys, yo) }, UD2MT)
end
UD2MT.__index = function(u, k)
	if k == "Width" then
		return u.X
	elseif k == "Height" then
		return u.Y
	end
	error(tostring(k) .. " is not a valid member of UDim2", 2)
end
UD2MT.__add = function(a, b)
	return udim2(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset)
end
UD2MT.__eq = function(a, b)
	return a.X.Scale == b.X.Scale and a.X.Offset == b.X.Offset and a.Y.Scale == b.Y.Scale and a.Y.Offset == b.Y.Offset
end
local UDim = { new = udim }
local UDim2 = {
	new = function(xs, xo, ys, yo)
		if getmetatable(xs) == UDMT then
			return udim2(xs.Scale, xs.Offset, xo.Scale, xo.Offset)
		end
		return udim2(xs, xo, ys, yo)
	end,
	fromScale = function(x, y)
		return udim2(x, 0, y, 0)
	end,
	fromOffset = function(x, y)
		return udim2(0, x, 0, y)
	end,
}

-- simple value types --------------------------------------------------------
local function simpleType(name, ctor)
	local mt = {}
	TYPE[mt] = name
	return {
		new = function(...)
			return setmetatable(ctor(...), mt)
		end,
	}
end
local NumberRange = simpleType("NumberRange", function(a, b)
	return { Min = a, Max = b or a }
end)
local NumberSequence = simpleType("NumberSequence", function(a, b)
	return { a = a, b = b }
end)
local ColorSequence = simpleType("ColorSequence", function(a, b)
	return { a = a, b = b }
end)
local ColorSequenceKeypoint = simpleType("ColorSequenceKeypoint", function(t, c)
	return { Time = t, Value = c }
end)
local R3MT = {}
TYPE[R3MT] = "Region3"
local R3 = {}
R3MT.__index = function(r, k)
	if k == "Size" then
		return r.max - r.min
	elseif k == "CFrame" then
		return CFrame.new((r.min + r.max) / 2)
	elseif R3[k] then
		return R3[k]
	end
	error(tostring(k) .. " is not a valid member of Region3", 2)
end
local function region3(min, max)
	return setmetatable({ min = min, max = max }, R3MT)
end
function R3.ExpandToGrid(r, res)
	return region3(
		v3(math.floor(r.min.X / res) * res, math.floor(r.min.Y / res) * res, math.floor(r.min.Z / res) * res),
		v3(math.ceil(r.max.X / res) * res, math.ceil(r.max.Y / res) * res, math.ceil(r.max.Z / res) * res)
	)
end
local Region3 = { new = region3 }
local TweenInfo = simpleType("TweenInfo", function(time, style, dir, repeatCount, reverses, delay)
	return { Time = time or 1, EasingStyle = style, EasingDirection = dir, RepeatCount = repeatCount or 0, Reverses = reverses or false, DelayTime = delay or 0 }
end)
local RaycastParams = simpleType("RaycastParams", function()
	return {}
end)
local OverlapParams = simpleType("OverlapParams", function()
	return {}
end)
local PhysicalProperties = simpleType("PhysicalProperties", function()
	return {}
end)
local Rect = simpleType("Rect", function()
	return {}
end)

-- Random ------------------------------------------------------------------
local RandMT = {}
TYPE[RandMT] = "Random"
local seedCounter = 12345
local RandM = {}
RandMT.__index = RandM
local function rnext(self)
	self.s = (self.s * 16807) % 2147483647
	return (self.s - 1) / 2147483646
end
function RandM.NextNumber(self, a, b)
	a = a or 0
	b = b or 1
	return a + rnext(self) * (b - a)
end
function RandM.NextInteger(self, a, b)
	if b < a then
		error("NextInteger: invalid range", 2)
	end
	return math.min(b, a + math.floor(rnext(self) * (b - a + 1)))
end
local Random = {
	new = function(seed)
		seedCounter += 7919
		local s = math.floor(seed or seedCounter) % 2147483646 + 1
		return setmetatable({ s = s }, RandMT)
	end,
}
Engine.datatypes = {
	Vector3 = Vector3, Vector2 = Vector2, CFrame = CFrame, Color3 = Color3, UDim = UDim, UDim2 = UDim2,
	NumberRange = NumberRange, NumberSequence = NumberSequence, ColorSequence = ColorSequence,
	TweenInfo = TweenInfo, RaycastParams = RaycastParams, OverlapParams = OverlapParams,
	PhysicalProperties = PhysicalProperties, Rect = Rect, Random = Random,
	ColorSequenceKeypoint = ColorSequenceKeypoint, Region3 = Region3,
}
Engine.schedule = schedule
Engine.frameSignals = frameSignals

-- Enum --------------------------------------------------------------------
local EnumItemMT = {}
TYPE[EnumItemMT] = "EnumItem"
EnumItemMT.__tostring = function(e)
	return "Enum." .. e.EnumType .. "." .. e.Name
end
EnumItemMT.__index = function(e, k)
	if k == "IsA" then
		return function(self, n)
			return self.EnumType == n
		end
	end
	error(tostring(k) .. " is not a valid member of EnumItem", 2)
end
local enumCache = {}
local EnumTypeMT = {}
TYPE[EnumTypeMT] = "Enum"
EnumTypeMT.__index = function(et, item)
	if item == "GetEnumItems" then
		return function()
			local out = {}
			for _, n in EnumsDB[et.__name] do
				table.insert(out, et[n])
			end
			return out
		end
	end
	local cache = enumCache[et.__name]
	if cache[item] then
		return cache[item]
	end
	for i, n in EnumsDB[et.__name] do
		if n == item then
			local e = setmetatable({ Name = n, Value = i - 1, EnumType = et.__name }, EnumItemMT)
			cache[item] = e
			return e
		end
	end
	error(tostring(item) .. " is not a valid member of \"Enum." .. et.__name .. "\"", 2)
end
local enumTypes = {}
local Enum = setmetatable({}, {
	__index = function(_, name)
		if not EnumsDB[name] then
			error(tostring(name) .. " is not a valid member of \"Enums\"", 2)
		end
		if not enumTypes[name] then
			enumCache[name] = {}
			enumTypes[name] = setmetatable({ __name = name }, EnumTypeMT)
		end
		return enumTypes[name]
	end,
})
Engine.Enum = Enum

---------------------------------------------------------------------------
-- Signals
---------------------------------------------------------------------------
local Signal = {}
Signal.__index = Signal
local ConnMT = { __index = {} }
TYPE[ConnMT] = "RBXScriptConnection"
function ConnMT.__index.Disconnect(c)
	c.Connected = false
end
local SignalMT = { __index = Signal }
TYPE[SignalMT] = "RBXScriptSignal"

function Signal.new(name)
	return setmetatable({ conns = {}, waiters = {}, name = name }, SignalMT)
end
function Signal:Connect(fn)
	if type(fn) ~= "function" then
		error("Attempt to connect failed: Passed value is not a function", 2)
	end
	if self.guard then
		self.guard()
	end
	local conn = setmetatable({ Connected = true, fn = fn, ctx = Engine.ctx() }, ConnMT)
	table.insert(self.conns, conn)
	if self.onConnect then
		self.onConnect(conn)
	end
	return conn
end
function Signal:Once(fn)
	local conn
	conn = self:Connect(function(...)
		conn.Connected = false
		fn(...)
	end)
	return conn
end
function Signal:Wait()
	local co = coroutine.running()
	table.insert(self.waiters, co)
	return coroutine.yield()
end
-- Engine.deferred = true mimics Workspace.SignalBehavior = Deferred (the default for new places):
-- handlers run later in the same frame instead of immediately inside :Fire().
Engine.deferred = false
function Signal:Fire(...)
	for _, c in table.clone(self.conns) do
		if c.Connected and (self.filter == nil or self.filter(c, ...)) then
			if Engine.deferred then
				schedule(S.now, newThread(c.ctx, c.fn), ...)
			else
				resume(newThread(c.ctx, c.fn), ...)
			end
		end
	end
	local waiters = self.waiters
	self.waiters = {}
	for _, co in waiters do
		resume(co, ...)
	end
end
function Signal:hasConnections()
	for _, c in self.conns do
		if c.Connected then
			return true
		end
	end
	return false
end
Engine.Signal = Signal

---------------------------------------------------------------------------
-- Instance system
---------------------------------------------------------------------------
local function classInfo(cn)
	return Classes[cn]
end
local function isA(cn, target)
	local c = cn
	for _ = 1, 60 do
		if c == target then
			return true
		end
		local info = Classes[c]
		if not info or info.super == "" then
			return false
		end
		c = info.super
	end
	return false
end
local function propType(cn, key)
	local c = cn
	for _ = 1, 60 do
		local info = Classes[c]
		if not info then
			return nil
		end
		local t = info.props[key]
		if t then
			return t
		end
		if info.super == "" then
			return nil
		end
		c = info.super
	end
	return nil
end
local function dbHasMethod(cn, key)
	local c = cn
	for _ = 1, 60 do
		local info = Classes[c]
		if not info then
			return false
		end
		if info.methods[key] then
			return true
		end
		if info.super == "" then
			return false
		end
		c = info.super
	end
	return false
end

local M = {} -- implemented methods: M[className][methodName]
local function method(className, name, fn)
	M[className] = M[className] or {}
	M[className][name] = fn
end
local function findMethod(cn, key)
	local c = cn
	for _ = 1, 60 do
		local t = M[c]
		if t and t[key] then
			return t[key]
		end
		local info = Classes[c]
		if not info or info.super == "" then
			return nil
		end
		c = info.super
	end
	return nil
end

local DATATYPE_NAMES = {
	Vector3 = true, Vector2 = true, CFrame = true, Color3 = true, UDim = true, UDim2 = true,
	NumberRange = true, NumberSequence = true, ColorSequence = true, Rect = true, PhysicalProperties = true,
}

local function checkAssign(cn, key, t, v)
	local optional = t:sub(-1) == "?"
	local base = if optional then t:sub(1, -2) else t
	local function fail(got)
		error(string.format("Unable to assign property %s. %s expected, got %s", key, base, got), 4)
	end
	if v == nil then
		if optional or base == "any" or Classes[base] then
			return
		end
		fail("nil")
	end
	local tv = typeof_(v)
	if base == "number" then
		if tv ~= "number" then
			fail(tv)
		end
	elseif base == "string" or base == "ContentId" or base == "Content" then
		if tv ~= "string" and not (base == "Content" and tv == "Content") then
			fail(tv)
		end
	elseif base == "boolean" then
		if tv ~= "boolean" then
			fail(tv)
		end
	elseif DATATYPE_NAMES[base] then
		if tv ~= base then
			fail(tv)
		end
	elseif base:sub(1, 4) == "Enum" and EnumsDB[base:sub(5)] then
		if tv ~= "EnumItem" or v.EnumType ~= base:sub(5) then
			fail(if tv == "EnumItem" then ("Enum." .. v.EnumType) else tv)
		end
	elseif Classes[base] then
		if tv ~= "Instance" or not isA(instData[v].ClassName, base) then
			fail(if tv == "Instance" then instData[v].ClassName else tv)
		end
	end
end

local DEFAULTS_BY_TYPE = {
	number = 0, string = "", boolean = false,
}
local SPECIFIC_DEFAULTS = {
	Health = 100, MaxHealth = 100, WalkSpeed = 16, Visible = true, Enabled = true, Archivable = true,
	CanCollide = true, CanQuery = true, CanTouch = true, Transparency = 0, Brightness = 1,
	ResetOnSpawn = true, AutoButtonColor = true, Scale = 1, TextSize = 14, RequiresHandle = true,
	CanBeDropped = true, Volume = 0.5, HoldDuration = 0, MaxActivationDistance = 10,
}

local function defaultFor(cn, key, t)
	if SPECIFIC_DEFAULTS[key] ~= nil then
		return SPECIFIC_DEFAULTS[key]
	end
	-- Roblox's real defaults where "first enum item" would be wrong
	if key == "Shape" and isA(cn, "Part") then
		return Enum.PartType.Block
	elseif key == "Material" and isA(cn, "BasePart") then
		return Enum.Material.Plastic
	end
	if key == "Size" and isA(cn, "BasePart") then
		return v3(4, 1, 2)
	end
	local base = t:gsub("%?$", "")
	if DEFAULTS_BY_TYPE[base] ~= nil then
		return DEFAULTS_BY_TYPE[base]
	end
	if base == "Vector3" then
		return Vector3.zero
	elseif base == "Vector2" then
		return Vector2.zero
	elseif base == "CFrame" then
		return CFrame.identity
	elseif base == "Color3" then
		return c3(0.64, 0.64, 0.64)
	elseif base == "UDim2" then
		return udim2(0, 0, 0, 0)
	elseif base == "UDim" then
		return udim(0, 0)
	elseif base:sub(1, 4) == "Enum" and EnumsDB[base:sub(5)] then
		return Enum[base:sub(5)][EnumsDB[base:sub(5)][1]]
	end
	return nil
end

Engine.serverOnlyRoots = setmetatable({}, { __mode = "k" })
local function visible(inst)
	local d = instData[inst]
	if Engine.ctx().kind == "client" then
		local cur = inst
		while cur do
			if Engine.serverOnlyRoots[cur] then
				return {}
			end
			cur = instData[cur].parent
		end
	end
	return d.children
end
Engine.visible = visible

local InstMT = {}
local function fullName(inst)
	local parts = {}
	local cur = inst
	while cur and instData[cur] do
		local d = instData[cur]
		if d.ClassName == "DataModel" then
			break
		end
		table.insert(parts, 1, d.props.Name)
		cur = d.parent
	end
	return table.concat(parts, ".")
end
Engine.fullName = fullName

Engine.signalGuards = {} -- [signalName] = function() error-if-wrong-context end
local function getSignal(inst, key)
	local d = instData[inst]
	if not d.signals[key] then
		local s = Signal.new(key)
		s.guard = Engine.signalGuards[key]
		s.owner = inst
		d.signals[key] = s
	end
	return d.signals[key]
end
Engine.getSignal = getSignal

local propHooks = {} -- propHooks[key] = function(inst, d, value) -> handled
local getHooks = {}

InstMT.__index = function(inst, key)
	local d = instData[inst]
	if key == "ClassName" then
		return d.ClassName
	elseif key == "Parent" then
		return d.parent
	elseif key == "Name" then
		return d.props.Name
	end
	local m = findMethod(d.ClassName, key)
	if m then
		return m
	end
	local gh = getHooks[key]
	if gh then
		local handled, v = gh(inst, d)
		if handled then
			return v
		end
	end
	local t = propType(d.ClassName, key)
	if t == "@signal" or key == "Changed" then
		return getSignal(inst, key)
	end
	if t then
		local v = d.props[key]
		if v ~= nil then
			return v
		end
		return defaultFor(d.ClassName, key, t)
	end
	for _, c in visible(inst) do
		if instData[c].props.Name == key then
			return c
		end
	end
	if dbHasMethod(d.ClassName, key) then
		error("[MOCK] method " .. d.ClassName .. ":" .. key .. " is not implemented in the test engine", 2)
	end
	error(tostring(key) .. " is not a valid member of " .. d.ClassName .. ' "' .. fullName(inst) .. '"', 2)
end

local setParent
InstMT.__newindex = function(inst, key, v)
	local d = instData[inst]
	if key == "Parent" then
		setParent(inst, v)
		return
	end
	local t = propType(d.ClassName, key)
	if not t or t == "@signal" then
		error(tostring(key) .. " is not a valid member of " .. d.ClassName .. ' "' .. fullName(inst) .. '"', 2)
	end
	if key == "ClassName" then
		error("ClassName is read-only", 2)
	end
	checkAssign(d.ClassName, key, t, v)
	local hook = propHooks[key]
	if hook and hook(inst, d, v) then
		return
	end
	local old = d.props[key]
	d.props[key] = v
	if old ~= v then
		local ps = d.propSignals[key]
		if ps then
			ps:Fire()
		end
		if d.signals.Changed then
			d.signals.Changed:Fire(key)
		end
	end
end
InstMT.__tostring = function(inst)
	return instData[inst].props.Name
end

local function newInstance(className, world)
	local info = classInfo(className)
	if not info then
		error('Unable to create an Instance of type "' .. tostring(className) .. '"', 3)
	end
	local inst = setmetatable({}, InstMT)
	instData[inst] = {
		ClassName = className,
		props = { Name = className },
		children = {},
		attrs = {},
		attrSignals = {},
		propSignals = {},
		signals = {},
		tags = {},
		parent = nil,
		world = world,
	}
	if isA(className, "BasePart") then
		instData[inst].props.CFrame = CFrame.identity
	end
	return inst
end
Engine.newInstance = newInstance
Engine.instData = instData

local function isDescendantOf(inst, ancestor)
	local cur = instData[inst].parent
	while cur do
		if cur == ancestor then
			return true
		end
		cur = instData[cur].parent
	end
	return false
end

local function characterOwner(model)
	if not model then
		return nil
	end
	local md = instData[model]
	if not md or md.ClassName ~= "Model" then
		return nil
	end
	for _, c in md.children do
		if instData[c].ClassName == "Humanoid" then
			return c
		end
	end
	return nil
end

setParent = function(inst, newParent)
	local d = instData[inst]
	if d.destroyed then
		error("The Parent property of " .. d.props.Name .. " is locked, current parent: NULL, new parent " .. tostring(newParent), 3)
	end
	if newParent ~= nil and not instData[newParent] then
		error("Unable to assign property Parent. Instance expected, got " .. typeof_(newParent), 3)
	end
	if newParent == inst or (newParent and isDescendantOf(newParent, inst)) then
		error("Attempt to set " .. d.props.Name .. " as its own parent", 3)
	end
	local old = d.parent
	if old == newParent then
		return
	end
	if old then
		local od = instData[old]
		local i = table.find(od.children, inst)
		if i then
			table.remove(od.children, i)
		end
	end
	d.parent = newParent
	if newParent then
		table.insert(instData[newParent].children, inst)
	end
	-- tool equip semantics
	if d.ClassName == "Tool" then
		if old and characterOwner(old) and not (newParent and characterOwner(newParent)) then
			getSignal(inst, "Unequipped"):Fire()
		end
		if newParent and characterOwner(newParent) and not (old and characterOwner(old)) then
			getSignal(inst, "Equipped"):Fire()
		end
	end
	if old then
		local s = instData[old].signals.ChildRemoved
		if s then
			s:Fire(inst)
		end
	end
	if newParent then
		local s = instData[newParent].signals.ChildAdded
		if s then
			s:Fire(inst)
		end
		local cur = newParent
		while cur do
			local ds = instData[cur].signals.DescendantAdded
			if ds then
				ds:Fire(inst)
			end
			cur = instData[cur].parent
		end
	end
	local anc = d.signals.AncestryChanged
	if anc then
		anc:Fire(inst, newParent)
	end
end

-- Position <-> CFrame for BaseParts
propHooks.Position = function(inst, d, v)
	if isA(d.ClassName, "BasePart") then
		local cf = d.props.CFrame or CFrame.identity
		d.props.CFrame = cfRaw(v.X, v.Y, v.Z, cf.r)
		return true
	end
	return false
end
getHooks.Position = function(inst, d)
	if isA(d.ClassName, "BasePart") then
		local cf = d.props.CFrame or CFrame.identity
		return true, cf.Position
	end
	return false
end
-- WeldConstraint-like: moving a part's CFrame moves parts welded to it (for the Lurker tween)
propHooks.CFrame = function(inst, d, v)
	if not isA(d.ClassName, "BasePart") then
		return false
	end
	local old = d.props.CFrame or CFrame.identity
	d.props.CFrame = v
	if d.weldedTo then
		local delta = v * CF.Inverse(old)
		for _, other in d.weldedTo do
			local od = instData[other]
			od.props.CFrame = delta * (od.props.CFrame or CFrame.identity)
		end
	end
	return true
end
propHooks.Part1 = function(inst, d, v)
	d.props.Part1 = v
	if d.ClassName == "WeldConstraint" and d.props.Part0 and v then
		local p0 = instData[d.props.Part0]
		p0.weldedTo = p0.weldedTo or {}
		table.insert(p0.weldedTo, v)
	end
	return true
end
propHooks.Shape = function(inst, d, v)
	d.props.Shape = v
	if v == Enum.PartType.Ball then
		local s = d.props.Size or v3(4, 1, 2)
		local m = math.min(s.X, s.Y, s.Z)
		d.props.Size = v3(m, m, m)
	end
	return true
end
propHooks.Size = function(inst, d, v)
	if isA(d.ClassName, "BasePart") and d.props.Shape == Enum.PartType.Ball then
		local m = math.min(v.X, v.Y, v.Z)
		d.props.Size = v3(m, m, m)
		return true
	end
	return false
end

-- generic Instance methods ---------------------------------------------------
method("Instance", "FindFirstChild", function(self, name, recursive)
	for _, c in visible(self) do
		if instData[c].props.Name == name then
			return c
		end
	end
	if recursive then
		for _, c in visible(self) do
			local f = c:FindFirstChild(name, true)
			if f then
				return f
			end
		end
	end
	return nil
end)
method("Instance", "FindFirstChildOfClass", function(self, cn)
	for _, c in visible(self) do
		if instData[c].ClassName == cn then
			return c
		end
	end
	return nil
end)
method("Instance", "FindFirstChildWhichIsA", function(self, cn, recursive)
	for _, c in visible(self) do
		if isA(instData[c].ClassName, cn) then
			return c
		end
	end
	if recursive then
		for _, c in instData[self].children do
			local f = c:FindFirstChildWhichIsA(cn, true)
			if f then
				return f
			end
		end
	end
	return nil
end)
method("Instance", "FindFirstAncestorOfClass", function(self, cn)
	local cur = instData[self].parent
	while cur do
		if instData[cur].ClassName == cn then
			return cur
		end
		cur = instData[cur].parent
	end
	return nil
end)
method("Instance", "FindFirstAncestorWhichIsA", function(self, cn)
	local cur = instData[self].parent
	while cur do
		if isA(instData[cur].ClassName, cn) then
			return cur
		end
		cur = instData[cur].parent
	end
	return nil
end)
method("Instance", "WaitForChild", function(self, name, timeout)
	local found = self:FindFirstChild(name)
	if found then
		return found
	end
	if not threadCtx[coroutine.running()] then
		error("WaitForChild yielded on a non-script thread", 2)
	end
	local start = S.now
	local warned = false
	while true do
		task.wait(1 / 30)
		found = self:FindFirstChild(name)
		if found then
			return found
		end
		if instData[self].destroyed then
			return nil
		end
		if timeout and S.now - start >= timeout then
			return nil
		end
		if not timeout and not warned and S.now - start >= 5 then
			warned = true
			table.insert(Engine.warnings, {
				ctx = Engine.ctx().label,
				msg = 'Infinite yield possible on \'' .. fullName(self) .. ':WaitForChild("' .. tostring(name) .. '")\'',
				time = S.now,
			})
		end
	end
end)
method("Instance", "GetChildren", function(self)
	return table.clone(visible(self))
end)
method("Instance", "GetDescendants", function(self)
	local out = {}
	local function walk(i)
		for _, c in visible(i) do
			table.insert(out, c)
			walk(c)
		end
	end
	walk(self)
	return out
end)
method("Instance", "IsA", function(self, cn)
	return isA(instData[self].ClassName, cn)
end)
method("Instance", "IsDescendantOf", function(self, other)
	return isDescendantOf(self, other)
end)
method("Instance", "IsAncestorOf", function(self, other)
	return isDescendantOf(other, self)
end)
method("Instance", "GetFullName", function(self)
	return fullName(self)
end)
method("Instance", "Destroy", function(self)
	local d = instData[self]
	if d.destroyed then
		return
	end
	for _, c in table.clone(d.children) do
		c:Destroy()
	end
	if d.parent then
		setParent(self, nil)
	end
	d.destroyed = true
	local s = d.signals.Destroying
	if s then
		s:Fire()
	end
	for _, s2 in d.signals do
		s2.conns = {}
	end
end)
method("Instance", "ClearAllChildren", function(self)
	for _, c in table.clone(instData[self].children) do
		c:Destroy()
	end
end)
method("Instance", "Clone", function(self)
	local d = instData[self]
	local copy = newInstance(d.ClassName, d.world)
	local cd = instData[copy]
	for k, v in d.props do
		cd.props[k] = v
	end
	for k, v in d.attrs do
		cd.attrs[k] = v
	end
	for k, v in d.tags do
		cd.tags[k] = v
	end
	cd.source = d.source
	local map = { [self] = copy }
	for _, c in d.children do
		local cc = c:Clone()
		map[c] = cc
		setParent(cc, copy)
	end
	-- remap welds / instance-valued props inside the cloned subtree
	local function remap(orig, clone)
		local od, ccd = instData[orig], instData[clone]
		for k, v in od.props do
			if instData[v] and map[v] then
				ccd.props[k] = map[v]
			end
		end
		if od.weldedTo then
			ccd.weldedTo = {}
			for _, w in od.weldedTo do
				table.insert(ccd.weldedTo, map[w] or w)
			end
		end
		for i, c in od.children do
			remap(c, ccd.children[i])
		end
	end
	remap(self, copy)
	return copy
end)
method("Instance", "SetAttribute", function(self, name, value)
	local d = instData[self]
	local tv = typeof_(value)
	if value ~= nil and not ({ string = true, number = true, boolean = true, Vector3 = true, Color3 = true, UDim2 = true, CFrame = true, EnumItem = true, Vector2 = true, UDim = true })[tv] then
		error("SetAttribute: type " .. tv .. " is not supported", 2)
	end
	local old = d.attrs[name]
	d.attrs[name] = value
	if old ~= value then
		local s = d.attrSignals[name]
		if s then
			s:Fire()
		end
		local s2 = d.signals.AttributeChanged
		if s2 then
			s2:Fire(name)
		end
	end
end)
method("Instance", "GetAttribute", function(self, name)
	return instData[self].attrs[name]
end)
method("Instance", "GetAttributes", function(self)
	return table.clone(instData[self].attrs)
end)
method("Instance", "GetAttributeChangedSignal", function(self, name)
	local d = instData[self]
	d.attrSignals[name] = d.attrSignals[name] or Signal.new("Attr_" .. name)
	return d.attrSignals[name]
end)
method("Instance", "GetPropertyChangedSignal", function(self, name)
	local d = instData[self]
	if not propType(d.ClassName, name) then
		error(name .. " is not a valid property name.", 2)
	end
	d.propSignals[name] = d.propSignals[name] or Signal.new("Prop_" .. name)
	return d.propSignals[name]
end)
method("Instance", "AddTag", function(self, tag)
	instData[self].tags[tag] = true
end)
method("Instance", "HasTag", function(self, tag)
	return instData[self].tags[tag] == true
end)
method("Instance", "RemoveTag", function(self, tag)
	instData[self].tags[tag] = nil
end)
method("Instance", "GetTags", function(self)
	local out = {}
	for t in instData[self].tags do
		table.insert(out, t)
	end
	return out
end)

-- BindableEvent
method("BindableEvent", "Fire", function(self, ...)
	getSignal(self, "Event"):Fire(...)
end)

-- Model
local function modelParts(model)
	local out = {}
	local function walk(i)
		for _, c in instData[i].children do
			if isA(instData[c].ClassName, "BasePart") then
				table.insert(out, c)
			end
			walk(c)
		end
	end
	walk(model)
	return out
end
local function bbox(model)
	local mn, mx = nil, nil
	for _, p in modelParts(model) do
		local d = instData[p]
		local pos = (d.props.CFrame or CFrame.identity).Position
		local size = d.props.Size or v3(4, 1, 2)
		local lo, hi = pos - size / 2, pos + size / 2
		mn = if mn then v3(math.min(mn.X, lo.X), math.min(mn.Y, lo.Y), math.min(mn.Z, lo.Z)) else lo
		mx = if mx then v3(math.max(mx.X, hi.X), math.max(mx.Y, hi.Y), math.max(mx.Z, hi.Z)) else hi
	end
	if not mn then
		return CFrame.identity, Vector3.zero
	end
	return CFrame.new((mn + mx) / 2), mx - mn
end
method("Model", "GetBoundingBox", function(self)
	return bbox(self)
end)
method("Model", "GetExtentsSize", function(self)
	local _, size = bbox(self)
	return size
end)
method("Model", "GetPivot", function(self)
	local pp = instData[self].props.PrimaryPart
	if pp then
		-- like Roblox: a Model's pivot is its PrimaryPart's pivot (CFrame * PivotOffset)
		return (instData[pp].props.CFrame or CFrame.identity) * (instData[pp].props.PivotOffset or CFrame.identity)
	end
	local cf = bbox(self)
	return cf
end)
method("Model", "PivotTo", function(self, cf)
	if cf.x ~= cf.x or cf.r[1] ~= cf.r[1] then
		error("PivotTo got a NaN CFrame", 2)
	end
	local current = self:GetPivot()
	local delta = cf * CF.Inverse(current)
	for _, p in modelParts(self) do
		local d = instData[p]
		d.props.CFrame = delta * (d.props.CFrame or CFrame.identity)
		if d.props.CFrame.x ~= d.props.CFrame.x then
			error("PivotTo produced NaN: current=" .. tostring(current) .. " r1=" .. tostring(current.r[1]) .. " cf=" .. tostring(cf), 2)
		end
	end
end)
-- BasePart pivots honour PivotOffset (Roblox: GetPivot = CFrame * PivotOffset)
method("BasePart", "GetPivot", function(self)
	local d = instData[self]
	return (d.props.CFrame or CFrame.identity) * (d.props.PivotOffset or CFrame.identity)
end)
method("BasePart", "PivotTo", function(self, cf)
	local d = instData[self]
	self.CFrame = cf * CF.Inverse(d.props.PivotOffset or CFrame.identity)
end)
-- Attachment world space (read-only here): parent part CFrame * attachment CFrame
getHooks.WorldCFrame = function(inst, d)
	if d.ClassName == "Attachment" then
		local parent = d.parent
		local base = if parent and isA(instData[parent].ClassName, "BasePart") then (instData[parent].props.CFrame or CFrame.identity) else CFrame.identity
		return true, base * (d.props.CFrame or CFrame.identity)
	end
	return false
end
getHooks.WorldPosition = function(inst, d)
	if d.ClassName == "Attachment" then
		local _, cf = getHooks.WorldCFrame(inst, d)
		return true, cf.Position
	end
	return false
end
-- Network ownership: like Roblox, only unanchored parts can have an owner set
method("BasePart", "CanSetNetworkOwnership", function(self)
	if instData[self].props.Anchored then
		return false, "Cannot change the network ownership of an anchored part"
	end
	return true, nil
end)
method("BasePart", "SetNetworkOwner", function(self, owner)
	local d = instData[self]
	if d.props.Anchored then
		error("Network Ownership API cannot be called on Anchored parts or parts welded to Anchored parts.", 2)
	end
	d.networkOwner = owner
	d.networkOwnerSet = true
end)
method("BasePart", "GetNetworkOwner", function(self)
	return instData[self].networkOwner
end)
method("Model", "ScaleTo", function(self, scale)
	local pivot = self:GetPivot()
	for _, p in modelParts(self) do
		local d = instData[p]
		local rel = CF.ToObjectSpace(pivot, d.props.CFrame or CFrame.identity)
		d.props.Size = (d.props.Size or v3(4, 1, 2)) * scale
		d.props.CFrame = pivot * cfRaw(rel.x * scale, rel.y * scale, rel.z * scale, rel.r)
	end
end)

-- Humanoid
method("Humanoid", "EquipTool", function(self, tool)
	local character = instData[self].parent
	for _, c in instData[character].children do
		if instData[c].ClassName == "Tool" and c ~= tool then
			local player = instData[character].world and instData[character].world:playerFromCharacter(character)
			setParent(c, player and player:FindFirstChildOfClass("Backpack") or nil)
		end
	end
	setParent(tool, character)
end)
method("Humanoid", "UnequipTools", function(self)
	local character = instData[self].parent
	local player = instData[character].world:playerFromCharacter(character)
	for _, c in table.clone(instData[character].children) do
		if instData[c].ClassName == "Tool" then
			setParent(c, player:FindFirstChildOfClass("Backpack"))
		end
	end
end)
method("Humanoid", "TakeDamage", function(self, n)
	self.Health = math.max(0, self.Health - n)
end)
method("Humanoid", "ChangeState", function() end)

-- Sound
method("Sound", "Play", function() end)
method("Sound", "Stop", function() end)

-- ParticleEmitter
method("ParticleEmitter", "Emit", function() end)

Engine.setParent = setParent
Engine.method = method
Engine.isA = isA
Engine.propType = propType
Engine.isDescendantOf = isDescendantOf
Engine.EPOCH = EPOCH
return Engine
