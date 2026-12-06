--!nocheck
--[[
	World: one simulated Roblox server (DataModel) plus its connected clients.
	Builds the place from the Rojo bundle, runs Scripts on the server context and
	LocalScripts per player on client contexts, and offers harness helpers
	(join/leave, click a button, trigger a prompt, hold input, teleport...).
]]

local Engine = require("./Engine")
local instData = Engine.instData
local newInstance = Engine.newInstance
local getSignal = Engine.getSignal
local method = Engine.method
local typeof_ = Engine.typeof
local S = Engine.S
local task = Engine.task
local D = Engine.datatypes
local Enum = Engine.Enum

local World = {}
World.__index = World
Engine.worlds = Engine.worlds or {}

-- Shared DataStore backend: persists across simulated server restarts.
Engine.dataStoreBackend = Engine.dataStoreBackend or {}
Engine.dataStoreCalls = 0

local LATENCY = 0.06 -- seconds, one way

---------------------------------------------------------------------------
-- context guards
---------------------------------------------------------------------------
local function requireServer(what)
	return function()
		local ctx = Engine.ctx()
		if ctx.kind == "client" then
			error(what .. " can only be used on the server", 3)
		end
	end
end
local function requireClient(what)
	return function()
		local ctx = Engine.ctx()
		if ctx.kind == "server" then
			error(what .. " can only be used on the client", 3)
		end
	end
end
Engine.signalGuards.OnServerEvent = requireServer("OnServerEvent")
Engine.signalGuards.OnClientEvent = requireClient("OnClientEvent")
Engine.signalGuards.RenderStepped = requireClient("RenderStepped")
Engine.signalGuards.PlayerMembershipChanged = nil

---------------------------------------------------------------------------
-- serialization rules
---------------------------------------------------------------------------
local function isArray(t)
	local n = #t
	local count = 0
	for k in t do
		count += 1
		if type(k) ~= "number" or k < 1 or k > n or k % 1 ~= 0 then
			return false
		end
	end
	return count == n
end

local function remoteCopy(v, path, problems, recipientIsClient)
	local t = typeof_(v)
	if t == "function" or t == "thread" or t == "userdata" then
		table.insert(problems, path .. ": cannot send a " .. t .. " through a remote (arrives as nil)")
		return nil
	elseif t == "table" then
		if getmetatable(v) then
			table.insert(problems, path .. ": metatable is stripped when sent through a remote")
		end
		local arr = isArray(v)
		local copy = {}
		for k, val in v do
			if not arr and type(k) ~= "string" then
				table.insert(problems, path .. ": mixed/non-string keys (" .. typeof_(k) .. ") are lost when sent through a remote")
			end
			copy[k] = remoteCopy(val, path .. "." .. tostring(k), problems, recipientIsClient)
		end
		return copy
	elseif t == "Instance" then
		if recipientIsClient then
			local cur = v
			while cur do
				if Engine.serverOnlyRoots[cur] then
					return nil -- not replicated: client receives nil
				end
				cur = instData[cur].parent
			end
		end
		if instData[v].destroyed then
			return nil
		end
		return v
	end
	return v
end

local function storeCopy(v, path)
	local t = typeof_(v)
	if t == "nil" or t == "boolean" or t == "string" then
		return v
	elseif t == "number" then
		if v ~= v or v == math.huge or v == -math.huge then
			error("104: Cannot store NaN/inf in data store (" .. path .. ")", 0)
		end
		return v
	elseif t == "table" then
		local arr = isArray(v)
		local copy = {}
		for k, val in v do
			if not arr and type(k) ~= "string" then
				error("104: Cannot store mixed or non-string-keyed table in data store (" .. path .. ")", 0)
			end
			copy[k] = storeCopy(val, path .. "." .. tostring(k))
		end
		return copy
	end
	error("104: Cannot store " .. t .. " in data store (" .. path .. ")", 0)
end

local function deepCopy(v)
	if type(v) ~= "table" then
		return v
	end
	local c = {}
	for k, x in v do
		c[k] = deepCopy(x)
	end
	return c
end

---------------------------------------------------------------------------
-- world construction
---------------------------------------------------------------------------
--[[ opts:
	isStudio (bool, default true), published (bool: PlaceId ~= 0), apiAccess (bool),
	ownedPasses = { [userId] = { [passId] = true } }, verbose (bool)
]]
function World.new(bundle, opts)
	opts = opts or {}
	local self = setmetatable({}, World)
	self.opts = {
		isStudio = opts.isStudio ~= false,
		published = opts.published ~= false,
		apiAccess = opts.apiAccess ~= false,
		ownedPasses = opts.ownedPasses or {},
		verbose = opts.verbose or false,
	}
	self.jobId = opts.jobId or ("job-" .. tostring(#Engine.worlds + 1))
	self.serverCtx = { kind = "server", label = "server", vm = {}, G = {}, world = self }
	self.engineCtx = { kind = "engine", label = "engine", vm = {}, world = self }
	self.clients = {} -- [Player] = ctx
	self.bindToClose = {}
	self.renderBindings = {} -- { ctx, name, fn }
	self.prompts = { products = {}, passes = {}, invites = 0, favorites = 0, premium = 0 }
	self.analytics = {}
	self.kicked = {}
	self.nextUserId = 1000
	table.insert(Engine.worlds, self)

	local game = newInstance("DataModel", self)
	instData[game].props.Name = "Game"
	instData[game].props.JobId = self.jobId
	instData[game].props.PlaceId = if self.opts.published then 987654321 else 0
	instData[game].props.GameId = if self.opts.published then 123456 else 0
	self.game = game
	self.services = {}

	local function service(className)
		local s = newInstance(className, self)
		instData[s].props.Name = className
		Engine.setParent(s, game)
		self.services[className] = s
		return s
	end
	for _, cn in {
		"Workspace", "Players", "Lighting", "ReplicatedStorage", "ServerStorage", "ServerScriptService",
		"StarterPlayer", "StarterPack", "StarterGui", "RunService", "TweenService", "DataStoreService",
		"MarketplaceService", "AnalyticsService", "CollectionService", "SocialService", "AvatarEditorService",
		"SoundService", "UserInputService", "HttpService", "Debris", "TextChatService", "ScriptContext",
	} do
		service(cn)
	end
	Engine.serverOnlyRoots[self.services.ServerStorage] = true
	Engine.serverOnlyRoots[self.services.ServerScriptService] = true

	local sps = newInstance("StarterPlayerScripts", self)
	instData[sps].props.Name = "StarterPlayerScripts"
	Engine.setParent(sps, self.services.StarterPlayer)
	local scs = newInstance("StarterCharacterScripts", self)
	instData[scs].props.Name = "StarterCharacterScripts"
	Engine.setParent(scs, self.services.StarterPlayer)

	local terrain = newInstance("Terrain", self)
	instData[terrain].props.Name = "Terrain"
	Engine.setParent(terrain, self.services.Workspace)
	instData[self.services.Workspace].props.Terrain = terrain
	instData[terrain].legacyWater = opts.legacyWater == true
	local camera = newInstance("Camera", self)
	instData[camera].props.Name = "Camera"
	Engine.setParent(camera, self.services.Workspace)
	instData[self.services.Workspace].props.CurrentCamera = camera
	instData[camera].props.ViewportSize = opts.viewport or D.Vector2.new(1280, 720)
	self.workspace = self.services.Workspace

	-- frame signals
	table.insert(Engine.frameSignals, { world = self, signal = getSignal(self.services.RunService, "Heartbeat") })
	table.insert(Engine.frameSignals, { world = self, signal = getSignal(self.services.RunService, "Stepped") })

	self:_loadBundle(bundle)
	return self
end

function World:_loadBundle(bundle)
	for _, node in bundle.nodes do
		local parent = self.game
		for i = 1, #node.path - 1 do
			local name = node.path[i]
			local child = nil
			for _, c in instData[parent].children do
				if instData[c].props.Name == name then
					child = c
				end
			end
			if not child then
				child = newInstance("Folder", self)
				instData[child].props.Name = name
				Engine.setParent(child, parent)
			end
			parent = child
		end
		local inst = newInstance(node.class, self)
		instData[inst].props.Name = node.path[#node.path]
		instData[inst].source = node.source
		Engine.setParent(inst, parent)
	end
	for _, p in bundle.properties or {} do
		-- build-time properties (may be non-scriptable, e.g. Lighting.Technology): store raw
		local target = self.services[p.service]
		instData[target].props[p.prop] = p.value
	end
end

function World:playerFromCharacter(character)
	for _, p in self.services.Players:GetChildren() do
		if instData[p].props.Character == character then
			return p
		end
	end
	return nil
end

---------------------------------------------------------------------------
-- script environments
---------------------------------------------------------------------------
local realG = getfenv(0)

function World:_log(ctx, kind, ...)
	local parts = {}
	for i = 1, select("#", ...) do
		table.insert(parts, tostring((select(i, ...))))
	end
	local msg = table.concat(parts, " ")
	table.insert(Engine.logs, { ctx = ctx.label, kind = kind, msg = msg, time = S.now })
	if kind == "warn" then
		table.insert(Engine.warnings, { ctx = ctx.label, msg = msg, time = S.now })
	end
	if self.opts.verbose then
		print(string.format("[%7.2f %s %s] %s", S.now, ctx.label, kind, msg))
	end
end

function World:makeEnv(ctx, scriptInst)
	local world = self
	local env = {}
	env.script = scriptInst
	env.game = self.game
	env.workspace = self.workspace
	env.Workspace = self.workspace
	env.Instance = {
		new = function(className, parent)
			local inst = newInstance(className, world)
			if parent then
				inst.Parent = parent
			end
			return inst
		end,
	}
	for k, v in D do
		env[k] = v
	end
	env.Region3 = D.Region3
	env.Enum = Enum
	env.task = task
	env.typeof = typeof_
	env.tick = function()
		return Engine.EPOCH + S.now
	end
	env.time = function()
		return S.now
	end
	env.elapsedTime = env.time
	env.os = {
		clock = function()
			return S.now
		end,
		time = function(t)
			if t then
				return os.time(t)
			end
			return math.floor(Engine.EPOCH + S.now)
		end,
		date = os.date,
		difftime = os.difftime,
	}
	env.wait = function(t)
		return task.wait(t)
	end
	env.print = function(...)
		world:_log(ctx, "print", ...)
	end
	env.warn = function(...)
		world:_log(ctx, "warn", ...)
	end
	env.error = error
	env._G = ctx.G
	env.shared = ctx.G
	env.require = function(m)
		return world:requireIn(ctx, m)
	end
	return setmetatable(env, { __index = realG })
end

function World:requireIn(ctx, m)
	if typeof_(m) ~= "Instance" or instData[m].ClassName ~= "ModuleScript" then
		error("Attempted to call require with invalid argument(s).", 3)
	end
	local cache = ctx.vm
	local entry = cache[m]
	if entry then
		if entry.loading then
			error("Requested module was required recursively: " .. Engine.fullName(m), 3)
		end
		if entry.failed then
			error("Requested module experienced an error while loading: " .. Engine.fullName(m), 3)
		end
		return entry.value
	end
	entry = { loading = true }
	cache[m] = entry
	local f, err = loadstring(instData[m].source, "@" .. Engine.fullName(m))
	if not f then
		entry.failed = true
		error("Syntax error in module " .. Engine.fullName(m) .. ": " .. tostring(err), 3)
	end
	setfenv(f, self:makeEnv(ctx, m))
	local results = table.pack(pcall(f))
	if not results[1] then
		entry.failed = true
		entry.loading = false
		error(results[2], 0)
	end
	if results.n ~= 2 then
		entry.failed = true
		error("Module code did not return exactly one value: " .. Engine.fullName(m), 3)
	end
	entry.loading = false
	entry.value = results[2]
	return entry.value
end

function World:runScript(scriptInst, ctx)
	local f, err = loadstring(instData[scriptInst].source, "@" .. Engine.fullName(scriptInst))
	if not f then
		table.insert(Engine.errors, { ctx = ctx.label, err = "Syntax error: " .. tostring(err), trace = "", time = S.now })
		return
	end
	setfenv(f, self:makeEnv(ctx, scriptInst))
	Engine.resume(Engine.newThread(ctx, f))
end

-- Run fn inside a context and wait (from the harness thread) until it finishes.
function World:runIn(ctx, fn, ...)
	local done, results = false, nil
	local args = table.pack(...)
	local co = Engine.newThread(ctx, function()
		results = table.pack(fn(table.unpack(args, 1, args.n)))
		done = true
	end)
	Engine.resume(co)
	local start = S.now
	while not done do
		if coroutine.status(co) == "dead" then
			error("runIn: function errored (see Engine.errors)", 2)
		end
		task.wait(1 / 30)
		if S.now - start > 60 then
			error("runIn: timed out", 2)
		end
	end
	return table.unpack(results, 1, results.n)
end

function World:serverRequire(m)
	return self:runIn(self.serverCtx, function()
		return self:requireIn(self.serverCtx, m)
	end)
end

function World:clientRequire(player, m)
	local ctx = self.clients[player]
	return self:runIn(ctx, function()
		return self:requireIn(ctx, m)
	end)
end

---------------------------------------------------------------------------
-- server lifecycle
---------------------------------------------------------------------------
function World:bootServer()
	for _, d in self.services.ServerScriptService:GetDescendants() do
		if instData[d].ClassName == "Script" then
			self:runScript(d, self.serverCtx)
		end
	end
end

function World:shutdown()
	local pending = #self.bindToClose
	for _, fn in self.bindToClose do
		Engine.resume(Engine.newThread(self.serverCtx, function()
			fn()
			pending -= 1
		end))
	end
	local start = S.now
	while pending > 0 and S.now - start < 30 do
		task.wait(0.1)
	end
	self.serverCtx.dead = true
	for _, ctx in self.clients do
		ctx.dead = true
	end
	self.dead = true
	return pending == 0
end

---------------------------------------------------------------------------
-- players
---------------------------------------------------------------------------
function World:addPlayer(name, opts)
	opts = opts or {}
	self.nextUserId += 1
	local p = newInstance("Player", self)
	local d = instData[p]
	d.props.Name = name
	d.props.DisplayName = name
	d.props.UserId = opts.userId or self.nextUserId
	d.props.MembershipType = if opts.premium then Enum.MembershipType.Premium else Enum.MembershipType.None
	for _, cn in { "Backpack", "PlayerGui", "PlayerScripts" } do
		local c = newInstance(cn, self)
		instData[c].props.Name = cn
		Engine.setParent(c, p)
	end
	local ctx = { kind = "client", label = "client:" .. name, vm = {}, G = {}, player = p, world = self }
	self.clients[p] = ctx
	Engine.setParent(p, self.services.Players)
	getSignal(self.services.Players, "PlayerAdded"):Fire(p)

	-- client scripts start shortly after joining
	Engine.schedule(S.now + 0.15, Engine.newThread(self.engineCtx, function()
		local ps = p:FindFirstChild("PlayerScripts")
		local sps = self.services.StarterPlayer:FindFirstChild("StarterPlayerScripts")
		for _, c in instData[sps].children do
			Engine.setParent(c:Clone(), ps)
		end
		for _, desc in ps:GetDescendants() do
			if instData[desc].ClassName == "LocalScript" then
				self:runScript(desc, ctx)
			end
		end
	end))
	-- character spawns a little later
	Engine.schedule(S.now + 0.5, Engine.newThread(self.engineCtx, function()
		self:spawnCharacter(p)
	end))
	return p
end

function World:spawnCharacter(p)
	if not p.Parent then
		return
	end
	local old = instData[p].props.Character
	if old then
		old:Destroy()
	end
	local spawnPos = D.Vector3.new(0, 5, 0)
	for _, desc in self.workspace:GetDescendants() do
		if instData[desc].ClassName == "SpawnLocation" then
			spawnPos = desc.Position + D.Vector3.new(0, 3.5, 0)
			break
		end
	end
	local model = newInstance("Model", self)
	instData[model].props.Name = p.Name
	local humanoid = newInstance("Humanoid", self)
	Engine.setParent(humanoid, model)
	local root = newInstance("Part", self)
	instData[root].props.Name = "HumanoidRootPart"
	instData[root].props.Size = D.Vector3.new(2, 2, 1)
	instData[root].props.CFrame = D.CFrame.new(spawnPos.X, spawnPos.Y, spawnPos.Z)
	Engine.setParent(root, model)
	local head = newInstance("Part", self)
	instData[head].props.Name = "Head"
	Engine.setParent(head, model)
	instData[model].props.PrimaryPart = root
	instData[p].props.Character = model
	Engine.setParent(model, self.workspace)
	getSignal(p, "CharacterAdded"):Fire(model)
	return model
end

function World:removePlayer(p)
	getSignal(self.services.Players, "PlayerRemoving"):Fire(p)
	local ctx = self.clients[p]
	if ctx then
		ctx.dead = true
	end
	local char = instData[p].props.Character
	if char and not instData[char].destroyed then
		char:Destroy()
	end
	if not instData[p].destroyed then
		Engine.setParent(p, nil)
	end
	self.clients[p] = nil
end

---------------------------------------------------------------------------
-- rendering (client frame callbacks)
---------------------------------------------------------------------------
function World:_renderStep(dt)
	local rs = instData[self.services.RunService].signals.RenderStepped
	if rs then
		rs:Fire(dt)
	end
	for _, b in table.clone(self.renderBindings) do
		if not b.ctx.dead then
			Engine.resume(Engine.newThread(b.ctx, b.fn), dt)
		end
	end
end

---------------------------------------------------------------------------
-- harness helpers
---------------------------------------------------------------------------
function World:root(p)
	local char = instData[p].props.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

function World:teleport(p, pos, lookDir)
	local root = self:root(p)
	lookDir = lookDir or D.Vector3.new(0, 0, 1)
	local target = pos + lookDir
	instData[root].props.CFrame = D.CFrame.lookAt(pos, target)
end

function World:click(p, button)
	if not instData[button] or not Engine.isA(instData[button].ClassName, "GuiButton") then
		error("click: not a GuiButton", 2)
	end
	-- must be visible on screen (all ancestors visible)
	local cur = button
	while cur and instData[cur].ClassName ~= "PlayerGui" do
		local cd = instData[cur]
		if Engine.propType(cd.ClassName, "Visible") and cur.Visible == false then
			error("click: button '" .. tostring(button.Text) .. "' is not visible (" .. Engine.fullName(cur) .. " hidden)", 2)
		end
		cur = cd.parent
	end
	getSignal(button, "Activated"):Fire(nil, 1)
end

function World:triggerPrompt(p, prompt)
	local root = self:root(p)
	local part = instData[prompt].parent
	local dist = (root.Position - part.Position).Magnitude
	if dist > prompt.MaxActivationDistance + 2 then
		error(string.format("triggerPrompt: player is %.1f studs away (max %g)", dist, prompt.MaxActivationDistance), 2)
	end
	getSignal(prompt, "Triggered"):Fire(p)
end

local function inputObject(typeName, keyName)
	return {
		UserInputType = Enum.UserInputType[typeName or "Keyboard"],
		KeyCode = if keyName then Enum.KeyCode[keyName] else "KeyCode.Unknown",
		Position = D.Vector3.new(400, 300, 0),
		UserInputState = Enum.UserInputState.Begin,
	}
end

-- Fire a UserInputService event only to this player's client listeners.
function World:input(p, phase, typeName, keyName, processed)
	local uis = self.services.UserInputService
	local sig = instData[uis].signals["Input" .. phase]
	if not sig then
		return
	end
	local obj = inputObject(typeName, keyName)
	for _, c in table.clone(sig.conns) do
		if c.Connected and c.ctx.player == p then
			Engine.resume(Engine.newThread(c.ctx, c.fn), obj, processed or false)
		end
	end
end

-- Simulate the player's character touching a part (fires BasePart.Touched with the root).
function World:touch(p, part)
	local root = self:root(p)
	getSignal(part, "Touched"):Fire(root)
end

function World:activateTool(p)
	local char = instData[p].props.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool then
		return false
	end
	getSignal(tool, "Activated"):Fire()
	return true
end

function World:findGui(p, name)
	local pg = p:FindFirstChild("PlayerGui")
	for _, d in instData[pg].children do
		local f = d:FindFirstChild(name, true)
		if f then
			return f
		end
	end
	return nil
end

function World:isShown(inst)
	local cur = inst
	while cur and instData[cur].ClassName ~= "PlayerGui" do
		if Engine.propType(instData[cur].ClassName, "Visible") and cur.Visible == false then
			return false
		end
		cur = instData[cur].parent
	end
	return true
end

-- All visible text on the player's screen (for asserting hints/toasts).
function World:screenText(p)
	local out = {}
	local pg = p:FindFirstChild("PlayerGui")
	for _, d in pg:GetDescendants() do
		local cn = instData[d].ClassName
		if (cn == "TextLabel" or cn == "TextButton") and self:isShown(d) and d.Text ~= "" then
			table.insert(out, d.Text)
		end
	end
	return out
end

function World:findText(p, pattern, buttonsOnly)
	local pg = p:FindFirstChild("PlayerGui")
	for _, d in pg:GetDescendants() do
		local cn = instData[d].ClassName
		if (cn == "TextButton" or (not buttonsOnly and cn == "TextLabel")) and self:isShown(d) and string.find(d.Text, pattern) then
			return d
		end
	end
	return nil
end

-- Simulate a full Roblox purchase flow for a developer product (with retries like Roblox).
function World:purchaseProduct(p, productId, purchaseId)
	local mps = self.services.MarketplaceService
	local cb = instData[mps].props.ProcessReceipt
	if not cb then
		return "NoCallback"
	end
	local receipt = {
		PlayerId = p.UserId,
		ProductId = productId,
		PurchaseId = purchaseId or ("pid-" .. tostring(math.floor(S.now * 1000))),
		CurrencySpent = 1,
		CurrencyType = Enum.CurrencyType.Robux,
		PlaceIdWherePurchased = self.game.PlaceId,
	}
	local decisions = {}
	for _ = 1, 3 do
		local decision = self:runIn(self.serverCtx, cb, receipt)
		table.insert(decisions, decision and decision.Name or "nil")
		if decision == Enum.ProductPurchaseDecision.PurchaseGranted then
			break
		end
		task.wait(1)
	end
	return decisions, receipt
end

---------------------------------------------------------------------------
-- service method implementations
---------------------------------------------------------------------------
local function worldOf(inst)
	return instData[inst].world
end

method("DataModel", "GetService", function(self, name)
	local w = worldOf(self)
	local s = w.services[name]
	if not s then
		error("'" .. tostring(name) .. "' is not a valid Service name", 2)
	end
	return s
end)
method("DataModel", "BindToClose", function(self, fn)
	local ctx = Engine.ctx()
	if ctx.kind == "client" then
		error("BindToClose can only be called on the server", 2)
	end
	table.insert(worldOf(self).bindToClose, fn)
end)
method("DataModel", "IsLoaded", function()
	return true
end)

-- Workspace / Terrain
method("Workspace", "GetServerTimeNow", function()
	return Engine.EPOCH + S.now
end)
method("Workspace", "Raycast", function()
	return nil
end)
method("Workspace", "GetPartBoundsInBox", function()
	return {}
end)
local function checkArgs(name, spec, ...)
	local args = table.pack(...)
	for i, t in spec do
		local got = typeof_(args[i])
		if got ~= t then
			error(string.format("invalid argument #%d to '%s' (%s expected, got %s)", i, name, t, got), 3)
		end
	end
end
-- Terrain is modelled as a list of fill operations (last write wins), queried per 4-stud voxel.
-- Good enough to check "is there water here", "where is the ground surface", "does the dock
-- intersect terrain" — the things that broke in v3.
local function terrainOps(self)
	local d = instData[self]
	d.ops = d.ops or {}
	return d.ops
end
local BUCKET = 16
local function zRange(op)
	if op.kind == "block" then
		return op.min.Z, op.max.Z
	end
	return op.c.Z - op.r, op.c.Z + op.r
end
local function indexOp(self, op)
	local d = instData[self]
	d.zindex = d.zindex or {}
	local ops = terrainOps(self)
	table.insert(ops, op)
	op.order = #ops
	local lo, hi = zRange(op)
	for b = math.floor(lo / BUCKET), math.floor(hi / BUCKET) do
		d.zindex[b] = d.zindex[b] or {}
		table.insert(d.zindex[b], op)
	end
end
method("Terrain", "FillBlock", function(self, cf, size, material)
	checkArgs("FillBlock", { "CFrame", "Vector3", "EnumItem" }, cf, size, material)
	if material.EnumType ~= "Material" then
		error("FillBlock: material must be an Enum.Material", 2)
	end
	local p = cf.Position
	indexOp(self, { kind = "block", min = p - size / 2, max = p + size / 2, mat = material.Name })
end)
method("Terrain", "FillBall", function(self, center, radius, material)
	checkArgs("FillBall", { "Vector3", "number", "EnumItem" }, center, radius, material)
	indexOp(self, { kind = "ball", c = center, r = radius, mat = material.Name })
end)
method("Terrain", "FillCylinder", function(self, cf, height, radius, material)
	checkArgs("FillCylinder", { "CFrame", "number", "number", "EnumItem" }, cf, height, radius, material)
	indexOp(self, { kind = "cyl", c = cf.Position, h = height, r = radius, mat = material.Name })
end)
method("Terrain", "Clear", function(self)
	instData[self].ops = {}
	instData[self].zindex = {}
end)
method("Terrain", "SetMaterialColor", function(self, material, color)
	checkArgs("SetMaterialColor", { "EnumItem", "Color3" }, material, color)
end)
-- Roblox smooth terrain keeps WATER separately from solid occupancy (shorelines): filling Water
-- only fills EMPTY space — it never displaces solid material. Air clears everything; a solid
-- fill replaces whatever was there. Ops are replayed in order for the queried point.
local function inside(op, pos)
	if op.kind == "block" then
		return pos.X >= op.min.X and pos.X < op.max.X and pos.Y >= op.min.Y and pos.Y < op.max.Y and pos.Z >= op.min.Z and pos.Z < op.max.Z
	elseif op.kind == "ball" then
		return (pos - op.c).Magnitude <= op.r
	end
	local dx, dz = pos.X - op.c.X, pos.Z - op.c.Z
	return dx * dx + dz * dz <= op.r * op.r and math.abs(pos.Y - op.c.Y) <= op.h / 2
end
local function terrainMaterialAt(terrain, pos)
	local d = instData[terrain]
	local ops = (d.zindex or {})[math.floor(pos.Z / BUCKET)] or {}
	local state = "Air"
	for _, op in ops do -- bucket lists are in insertion order
		if inside(op, pos) then
			if op.mat == "Water" then
				if state == "Air" or d.legacyWater then
					state = "Water" -- (pre-Shorelines places: water cuts through anything)
				end -- else: solid stays solid, the water has nowhere to go
			else
				state = op.mat
			end
		end
	end
	return state
end
World.terrainMaterialAt = terrainMaterialAt
method("Terrain", "ReadVoxels", function(self, region, resolution)
	checkArgs("ReadVoxels", { "Region3", "number" }, region, resolution)
	if resolution ~= 4 then
		error("ReadVoxels: resolution must be 4", 2)
	end
	local mn, mx = region.min, region.max
	for _, c in { mn.X, mn.Y, mn.Z, mx.X, mx.Y, mx.Z } do
		if c % 4 ~= 0 then
			error("ReadVoxels: region must be aligned to the voxel grid (use ExpandToGrid)", 2)
		end
	end
	local materials, occupancies = {}, {}
	local xi = 0
	for x = mn.X + 2, mx.X - 2, 4 do
		xi += 1
		materials[xi], occupancies[xi] = {}, {}
		local yi = 0
		for y = mn.Y + 2, mx.Y - 2, 4 do
			yi += 1
			materials[xi][yi], occupancies[xi][yi] = {}, {}
			local zi = 0
			for z = mn.Z + 2, mx.Z - 2, 4 do
				zi += 1
				local m = terrainMaterialAt(self, D.Vector3.new(x, y, z))
				materials[xi][yi][zi] = Enum.Material[m]
				occupancies[xi][yi][zi] = if m == "Air" then 0 else 1
			end
		end
	end
	-- like Roblox: the arrays also carry a Size field (so pairs()-style iteration breaks)
	materials.Size = D.Vector3.new(xi, #(materials[1] or {}), #((materials[1] or {})[1] or {}))
	occupancies.Size = materials.Size
	return materials, occupancies
end)

-- harness: top of the solid (non-air, non-water) terrain at x,z (voxel resolution)
function World:groundTop(x, z)
	local terrain = self.workspace.Terrain
	-- 1-stud probe: partial-height fills render as slopes in Roblox, so measure them finely
	for y = 62.5, -62.5, -1 do
		local m = terrainMaterialAt(terrain, D.Vector3.new(x, y, z))
		if m ~= "Air" and m ~= "Water" then
			return y + 0.5
		end
	end
	return -math.huge
end
function World:materialAt(pos)
	return terrainMaterialAt(self.workspace.Terrain, pos)
end

-- RunService
method("RunService", "IsServer", function()
	return Engine.ctx().kind ~= "client"
end)
method("RunService", "IsClient", function()
	return Engine.ctx().kind == "client"
end)
method("RunService", "IsStudio", function(self)
	return worldOf(self).opts.isStudio
end)
method("RunService", "IsRunning", function()
	return true
end)
method("RunService", "BindToRenderStep", function(self, name, priority, fn)
	local ctx = Engine.ctx()
	if ctx.kind ~= "client" then
		error("BindToRenderStep can only be called from the client", 2)
	end
	checkArgs("BindToRenderStep", { "string", "number", "function" }, name, priority, fn)
	table.insert(worldOf(self).renderBindings, { ctx = ctx, name = name, fn = fn })
end)
method("RunService", "UnbindFromRenderStep", function(self, name)
	local w = worldOf(self)
	for i = #w.renderBindings, 1, -1 do
		if w.renderBindings[i].name == name and w.renderBindings[i].ctx == Engine.ctx() then
			table.remove(w.renderBindings, i)
		end
	end
end)

-- Players
method("Players", "GetPlayers", function(self)
	local out = {}
	for _, c in instData[self].children do
		if instData[c].ClassName == "Player" then
			table.insert(out, c)
		end
	end
	return out
end)
method("Players", "GetPlayerByUserId", function(self, id)
	for _, c in instData[self].children do
		if instData[c].props.UserId == id then
			return c
		end
	end
	return nil
end)
method("Players", "GetPlayerFromCharacter", function(self, char)
	return worldOf(self):playerFromCharacter(char)
end)
method("Player", "Kick", function(self, msg)
	local w = worldOf(self)
	table.insert(w.kicked, { player = self.Name, msg = msg })
	Engine.resume(Engine.newThread(w.engineCtx, function()
		w:removePlayer(self)
	end))
end)
method("Player", "GetMouse", function()
	return { Hit = D.CFrame.new(), Target = nil }
end)
method("Player", "LoadCharacter", function(self)
	worldOf(self):spawnCharacter(self)
end)
method("Player", "IsInGroup", function()
	return false
end)

-- TweenService
method("TweenService", "Create", function(self, inst, info, goals)
	checkArgs("TweenService:Create", { "Instance", "TweenInfo", "table" }, inst, info, goals)
	for k, v in goals do
		local t = Engine.propType(instData[inst].ClassName, k)
		if not t or t == "@signal" then
			error("TweenService:Create property named '" .. k .. "' cannot be tweened due to type mismatch (property is a 'nil', but given type is '" .. typeof_(v) .. "')", 2)
		end
		local cur = inst[k]
		if typeof_(cur) ~= typeof_(v) and not (t == "number") then
			error("TweenService:Create property named '" .. k .. "' cannot be tweened due to type mismatch", 2)
		end
	end
	local w = worldOf(self)
	local tween = newInstance("Tween", w)
	instData[tween].tw = { inst = inst, info = info, goals = goals }
	return tween
end)
method("Tween", "Play", function(self)
	local tw = instData[self].tw
	local w = instData[self].world
	tw.playing = true
	Engine.schedule(S.now + tw.info.DelayTime + tw.info.Time, Engine.newThread(w.engineCtx, function()
		if not tw.playing or instData[tw.inst].destroyed then
			return
		end
		for k, v in tw.goals do
			tw.inst[k] = v
		end
		if tw.info.RepeatCount ~= -1 then
			tw.playing = false
			getSignal(self, "Completed"):Fire(Enum.PlaybackState.Completed)
		end
	end))
end)
method("Tween", "Cancel", function(self)
	instData[self].tw.playing = false
end)
method("Tween", "Pause", function(self)
	instData[self].tw.playing = false
end)

-- DataStoreService
local function dsYield()
	task.wait(0.05)
end
method("DataStoreService", "GetDataStore", function(self, name, scope)
	local w = worldOf(self)
	if Engine.ctx().kind == "client" then
		error("DataStore can't be accessed from client", 2)
	end
	if not w.opts.published then
		error("You must publish this place to the web to access DataStore.", 2)
	end
	local backend = Engine.dataStoreBackend
	backend[name] = backend[name] or {}
	local data = backend[name]
	local store = {}
	local function check()
		Engine.dataStoreCalls += 1
		if w.dead then
			error("DataStore request on a closed server", 3)
		end
		if w.opts.isStudio and not w.opts.apiAccess then
			error("StudioAccessToApisNotAllowed: Studio access to APIs is not allowed.", 3)
		end
	end
	function store.GetAsync(_, key)
		check()
		dsYield()
		return deepCopy(data[key])
	end
	function store.SetAsync(_, key, value)
		check()
		dsYield()
		data[key] = storeCopy(value, key)
	end
	function store.RemoveAsync(_, key)
		check()
		dsYield()
		local old = data[key]
		data[key] = nil
		return old
	end
	function store.UpdateAsync(_, key, fn)
		check()
		if type(key) ~= "string" or #key > 50 then
			error("UpdateAsync: invalid key", 2)
		end
		dsYield()
		local current = deepCopy(data[key])
		local newValue = fn(current, nil)
		if newValue == nil then
			return nil
		end
		data[key] = storeCopy(newValue, key)
		return deepCopy(data[key])
	end
	return store
end)
method("DataStoreService", "GetOrderedDataStore", function(self, name)
	local w = worldOf(self)
	if Engine.ctx().kind == "client" then
		error("DataStore can't be accessed from client", 2)
	end
	if not w.opts.published then
		error("You must publish this place to the web to access DataStore.", 2)
	end
	local backend = Engine.dataStoreBackend
	local bname = "ordered:" .. name
	backend[bname] = backend[bname] or {}
	local data = backend[bname]
	local function check()
		Engine.dataStoreCalls += 1
		if w.dead then
			error("DataStore request on a closed server", 3)
		end
		if w.opts.isStudio and not w.opts.apiAccess then
			error("StudioAccessToApisNotAllowed: Studio access to APIs is not allowed.", 3)
		end
	end
	local store = {}
	function store.SetAsync(_, key, value)
		check()
		if type(value) ~= "number" or value % 1 ~= 0 then
			error("OrderedDataStore values must be integers (got " .. tostring(value) .. ")", 2)
		end
		task.wait(0.05)
		data[tostring(key)] = value
	end
	function store.GetAsync(_, key)
		check()
		task.wait(0.05)
		return data[tostring(key)]
	end
	function store.GetSortedAsync(_, ascending, pageSize)
		check()
		checkArgs("GetSortedAsync", { "boolean", "number" }, ascending, pageSize)
		if pageSize < 1 or pageSize > 100 then
			error("GetSortedAsync: pageSize must be 1..100", 2)
		end
		task.wait(0.05)
		local list = {}
		for k, v in data do
			table.insert(list, { key = k, value = v })
		end
		table.sort(list, function(a, b)
			if ascending then
				return a.value < b.value
			end
			return a.value > b.value
		end)
		local page = {}
		for i = 1, math.min(pageSize, #list) do
			page[i] = list[i]
		end
		return {
			IsFinished = #list <= pageSize,
			GetCurrentPage = function()
				return page
			end,
			AdvanceToNextPageAsync = function() end,
		}
	end
	return store
end)

method("Players", "GetNameFromUserIdAsync", function(self, userId)
	checkArgs("GetNameFromUserIdAsync", { "number" }, userId)
	task.wait(0.05)
	return "User" .. tostring(userId)
end)

-- MarketplaceService
method("MarketplaceService", "UserOwnsGamePassAsync", function(self, userId, passId)
	checkArgs("UserOwnsGamePassAsync", { "number", "number" }, userId, passId)
	task.wait(0.05)
	local owned = worldOf(self).opts.ownedPasses[userId]
	return owned ~= nil and owned[passId] == true
end)
method("MarketplaceService", "PromptProductPurchase", function(self, player, id)
	checkArgs("PromptProductPurchase", { "Instance", "number" }, player, id)
	table.insert(worldOf(self).prompts.products, id)
end)
method("MarketplaceService", "PromptGamePassPurchase", function(self, player, id)
	checkArgs("PromptGamePassPurchase", { "Instance", "number" }, player, id)
	table.insert(worldOf(self).prompts.passes, id)
end)
method("MarketplaceService", "PromptPremiumPurchase", function(self)
	worldOf(self).prompts.premium += 1
end)
method("MarketplaceService", "GetProductInfo", function()
	return { PriceInRobux = 0, Name = "Mock" }
end)

-- AnalyticsService (records + validates argument types)
local function analytics(name, spec)
	method("AnalyticsService", name, function(self, ...)
		if Engine.ctx().kind == "client" then
			error("AnalyticsService:" .. name .. " can only be called from the server", 2)
		end
		checkArgs(name, spec, ...)
		table.insert(worldOf(self).analytics, { name = name, args = table.pack(...) })
	end)
end
analytics("LogOnboardingFunnelStepEvent", { "Instance", "number" })
analytics("LogEconomyEvent", { "Instance", "EnumItem", "string", "number", "number", "string" })
analytics("LogCustomEvent", { "Instance", "string" })
analytics("LogProgressionEvent", { "Instance", "string", "EnumItem" })
analytics("LogFunnelStepEvent", { "Instance", "string" })

-- CollectionService
method("CollectionService", "AddTag", function(_, inst, tag)
	inst:AddTag(tag)
end)
method("CollectionService", "HasTag", function(_, inst, tag)
	return inst:HasTag(tag)
end)
method("CollectionService", "RemoveTag", function(_, inst, tag)
	inst:RemoveTag(tag)
end)
method("CollectionService", "GetTagged", function(self, tag)
	local out = {}
	for _, d in worldOf(self).game:GetDescendants() do
		if instData[d].tags[tag] then
			table.insert(out, d)
		end
	end
	return out
end)
method("CollectionService", "GetInstanceAddedSignal", function(self, tag)
	return getSignal(self, "Added_" .. tag)
end)

-- Social / avatar / sound / input
method("SocialService", "CanSendGameInviteAsync", function(self)
	task.wait(0.05)
	return true
end)
method("SocialService", "PromptGameInvite", function(self, player)
	checkArgs("PromptGameInvite", { "Instance" }, player)
	worldOf(self).prompts.invites += 1
end)
method("AvatarEditorService", "PromptSetFavorite", function(self, id, itemType, fav)
	checkArgs("PromptSetFavorite", { "number", "EnumItem", "boolean" }, id, itemType, fav)
	worldOf(self).prompts.favorites += 1
end)
method("SoundService", "PlayLocalSound", function(self, sound)
	checkArgs("PlayLocalSound", { "Instance" }, sound)
end)
method("UserInputService", "GetMouseLocation", function()
	return D.Vector2.new(400, 300)
end)
method("Debris", "AddItem", function(_, inst, t)
	task.delay(t or 10, function()
		inst:Destroy()
	end)
end)
method("HttpService", "GenerateGUID", function()
	return "guid-" .. tostring(math.random(1, 1e9))
end)

-- RemoteEvent ----------------------------------------------------------------
local function copyArgs(packed, where, problems, toClient)
	local out = { n = packed.n }
	for i = 1, packed.n do
		out[i] = remoteCopy(packed[i], where .. " arg" .. i, problems, toClient)
	end
	return out
end

local function remoteProblems(problems, where)
	for _, p in problems do
		table.insert(Engine.errors, { ctx = Engine.ctx().label, err = "[remote " .. where .. "] " .. p, trace = debug.traceback(), time = S.now })
	end
end

method("RemoteEvent", "FireServer", function(self, ...)
	local ctx = Engine.ctx()
	if ctx.kind ~= "client" then
		error("FireServer can only be called from the client", 2)
	end
	local problems = {}
	local args = copyArgs(table.pack(...), "FireServer(" .. self.Name .. ")", problems, false)
	remoteProblems(problems, self.Name)
	local w = worldOf(self)
	local player = ctx.player
	Engine.schedule(S.now + LATENCY, Engine.newThread(w.engineCtx, function()
		if not player.Parent then
			return
		end
		getSignal(self, "OnServerEvent"):Fire(player, table.unpack(args, 1, args.n))
	end))
end)

local function deliverToClient(remote, player, args)
	local w = worldOf(remote)
	local sig = getSignal(remote, "OnClientEvent")
	local delivered = false
	for _, c in table.clone(sig.conns) do
		if c.Connected and c.ctx.player == player and not c.ctx.dead then
			delivered = true
			Engine.resume(Engine.newThread(c.ctx, c.fn), table.unpack(args, 1, args.n))
		end
	end
	if not delivered then
		-- Roblox queues events for a client until a listener connects
		w.remoteQueue = w.remoteQueue or {}
		w.remoteQueue[remote] = w.remoteQueue[remote] or {}
		table.insert(w.remoteQueue[remote], { player = player, args = args })
		if not sig.onConnect then
			sig.onConnect = function(conn)
				local q = w.remoteQueue[remote]
				if not q or not conn.ctx.player then
					return
				end
				local keep = {}
				for _, item in q do
					if item.player == conn.ctx.player then
						Engine.schedule(S.now, Engine.newThread(conn.ctx, conn.fn), table.unpack(item.args, 1, item.args.n))
					else
						table.insert(keep, item)
					end
				end
				w.remoteQueue[remote] = keep
			end
		end
	end
end

method("RemoteEvent", "FireClient", function(self, player, ...)
	local ctx = Engine.ctx()
	if ctx.kind == "client" then
		error("FireClient can only be called from the server", 2)
	end
	if typeof_(player) ~= "Instance" or instData[player].ClassName ~= "Player" then
		error("FireClient: player argument must be a Player object", 2)
	end
	local problems = {}
	local args = copyArgs(table.pack(...), "FireClient(" .. self.Name .. ")", problems, true)
	remoteProblems(problems, self.Name)
	local w = worldOf(self)
	Engine.schedule(S.now + LATENCY, Engine.newThread(w.engineCtx, function()
		if player.Parent then
			deliverToClient(self, player, args)
		end
	end))
end)
method("RemoteEvent", "FireAllClients", function(self, ...)
	local ctx = Engine.ctx()
	if ctx.kind == "client" then
		error("FireAllClients can only be called from the server", 2)
	end
	local problems = {}
	local args = copyArgs(table.pack(...), "FireAllClients(" .. self.Name .. ")", problems, true)
	remoteProblems(problems, self.Name)
	local w = worldOf(self)
	Engine.schedule(S.now + LATENCY, Engine.newThread(w.engineCtx, function()
		for _, p in w.services.Players:GetPlayers() do
			deliverToClient(self, p, args)
		end
	end))
end)

-- LocalPlayer getter (context dependent)
local oldIndex = getmetatable(newInstance("Folder")).__index
getmetatable(newInstance("Folder")).__index = function(inst, key)
	if key == "LocalPlayer" and instData[inst].ClassName == "Players" then
		local ctx = Engine.ctx()
		return if ctx.kind == "client" then ctx.player else nil
	end
	if key == "ProcessReceipt" and instData[inst].ClassName == "MarketplaceService" then
		return instData[inst].props.ProcessReceipt
	end
	return oldIndex(inst, key)
end
local oldNewIndex = getmetatable(newInstance("Folder")).__newindex
getmetatable(newInstance("Folder")).__newindex = function(inst, key, v)
	if key == "ProcessReceipt" and instData[inst].ClassName == "MarketplaceService" then
		if Engine.ctx().kind == "client" then
			error("ProcessReceipt can only be set on the server", 2)
		end
		instData[inst].props.ProcessReceipt = v
		return
	end
	return oldNewIndex(inst, key, v)
end

Engine.onError = function(ctx, message, trace)
	local w = ctx.world
	if not w or w.dead then
		return
	end
	local sig = instData[w.services.ScriptContext].signals.Error
	if not sig then
		return
	end
	for _, c in table.clone(sig.conns) do
		local sameMachine = (ctx.kind == "client" and c.ctx.player == ctx.player) or (ctx.kind ~= "client" and c.ctx.kind ~= "client")
		if c.Connected and sameMachine and not c.ctx.dead then
			Engine.resume(Engine.newThread(c.ctx, c.fn), message, trace, nil)
		end
	end
end

World.Engine = Engine
return World
