--!strict
--[[
	AudioHarness (Studio only)
	==========================
	C104-C112, the polish round's sound, added to BotHarness the way TrainingHarness adds its own. Loaded by MetaHarness only
	with Theme.Polish.Enabled. The client's half is Controllers.AudioProbe, and most of what these prove is on the client:
	a check here reads its evidence.

	  C104 every row loads          C105 groups and toggles    C106 music
	  C107 steps, engine sounds     C108 combat                C109 blocks and items
	  C110 the world's loops        C111 the sound board       C112 leaks and cost
	  C113 the button click

	These prove a sound was asked for, in its group, at the right moment. Nobody has heard any of it.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Items = require(Shared:WaitForChild("Items"))

local Server = ServerScriptService:WaitForChild("Server")
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local AudioEvents = require(Services:WaitForChild("AudioEvents"))
local BotHarness = require(script.Parent:WaitForChild("BotHarness"))
local CombatService = require(Services:WaitForChild("CombatService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local MatchService = require(Services:WaitForChild("MatchService"))
local StatsService = require(Services:WaitForChild("StatsService"))
local TrainingService = require(Services:WaitForChild("TrainingService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))

type Check = { pass: boolean, evidence: string }

local CHECK_IDS = { "C104", "C105", "C106", "C107", "C108", "C109", "C110", "C111", "C112", "C113" }
local STRIP_Y = 24 -- local cells: well above anything in the Training arena
local STRIP_LENGTH = 36
local STRIP_HALF_WIDTH = 3
local STAND_ABOVE = 3.2 -- studs from a block's top to a standing root
local NEAR_STUDS = 7 -- how far off a dummy to stand
local PROFILE_FIELDS = { "HubGold", "Gems", "Xp", "AccountXp", "AccountLevel" }

local AudioHarness = {}

local evidence: { [string]: any } = {}
local mark: () -> () = function() end
local damageLog: { { [string]: any } } = {}
local changeLog: { { [string]: any } } = {}
local profileBefore: string? = nil

local function player(): Player
	return Players:GetPlayers()[1]
end

local function failList(fails: { string }): string
	return table.concat(fails, "; ")
end

local function clientFails(id: string): (boolean, string)
	local client = evidence[id]
	if not client then
		return false, "no " .. id
	end
	if client.done ~= true then
		return false, id .. " did not finish"
	end
	if #client.fails > 0 then
		return false, id .. ": " .. failList(client.fails)
	end
	return true, id .. " clean"
end

local function uiCheck(ids: { string }): () -> Check
	return function(): Check
		local notes: { string } = {}
		local pass = true
		for _, id in ids do
			local ok, note = clientFails(id)
			pass = pass and ok
			table.insert(notes, note)
		end
		return { pass = pass, evidence = table.concat(notes, " | ") }
	end
end

-- The whole saved profile, in a stable order, so two readings can be compared.
local function encode(value: any): string
	if type(value) ~= "table" then
		return tostring(value)
	end
	local keys: { string } = {}
	for key in value do
		table.insert(keys, tostring(key))
	end
	table.sort(keys)
	local parts: { string } = {}
	for _, key in keys do
		local item = value[key]
		if item == nil then
			item = value[tonumber(key)]
		end
		table.insert(parts, key .. "=" .. encode(item))
	end
	return "{" .. table.concat(parts, ",") .. "}"
end

local handlers: { [string]: (any) -> any } = {}

handlers.aProfile = function()
	profileBefore = encode(StatsService.Read(player()))
	return { ok = true, bytes = #profileBefore }
end

handlers.aProfileSame = function()
	local now = encode(StatsService.Read(player()))
	evidence.ProfileSame = now == profileBefore
	return { ok = true, same = evidence.ProfileSame, bytes = #now }
end

handlers.aWallet = function()
	local p = player()
	local profile = StatsService.Read(p)
	local out: { [string]: any } = { ok = true, class = profile.Equipped.Class }
	for _, name in PROFILE_FIELDS do
		out[name] = profile[name]
	end
	local looks: { [string]: any } = {}
	for key, value in p:GetAttributes() do
		if string.sub(key, 1, 4) == "Cos_" then
			looks[key] = value
		end
	end
	out.looks = looks
	return out
end

local function ownMatch(): any
	return MatchService.GetMatch(player())
end

-- A strip of one block high above the Training arena, with the player at one end, looking along it. A real Part with its real
-- Material, so a step finds what it finds on any floor.
handlers.aFloor = function(args)
	local match = ownMatch()
	if not match then
		return { ok = false, error = "no match" }
	end
	local block = args.block
	match:Fill(
		Vector3.new(0, STRIP_Y, -STRIP_HALF_WIDTH),
		Vector3.new(STRIP_LENGTH, STRIP_Y, STRIP_HALF_WIDTH),
		block
	)
	local B = Config.BLOCK
	local origin = match.Arena.OriginCell + Vector3.new(2, STRIP_Y, 0)
	local top = Grid.Center(origin) + Vector3.new(0, B / 2 + STAND_ABOVE, 0)
	local character = Participant.Character(player())
	local root = Participant.Root(player())
	if character and root then
		character:PivotTo(CFrame.lookAt(top, top + Vector3.xAxis))
		root.AssemblyLinearVelocity = Vector3.zero
	end
	return { ok = true, at = { top.X, top.Y, top.Z } }
end

handlers.aGive = function(args)
	local p = player()
	InventoryService.Give(p, args.item, args.count or 1)
	task.wait(0.05)
	InventoryService.SelectItem(p, args.item)
	return { ok = true }
end

handlers.aClear = function()
	InventoryService.Clear(player())
	return { ok = true }
end

-- A world position to aim at, and where to stand: a dummy of this tier in Training.
handlers.aDummy = function(args)
	local match = ownMatch()
	if not match then
		return { ok = false, error = "no match" }
	end
	for _, dummy in match.Data.Dummies do
		if dummy.Tier.Id == args.tier then
			local root = Participant.Root(dummy.Bot)
			local character = Participant.Character(player())
			if root and character then
				local at = root.Position + root.CFrame.LookVector * NEAR_STUDS
				character:PivotTo(CFrame.lookAt(at, root.Position))
				local own = Participant.Root(player())
				if own then
					own.AssemblyLinearVelocity = Vector3.zero
				end
				return {
					ok = true,
					name = dummy.Bot.Name,
					at = { root.Position.X, root.Position.Y, root.Position.Z },
				}
			end
		end
	end
	return { ok = false, error = "no dummy" }
end

handlers.aBlockAt = function(args)
	-- A real block in the Training arena, by local cell. Placed: it counts as a player's, so it can be broken.
	local match = ownMatch()
	if not match then
		return { ok = false, error = "no match" }
	end
	local cell = match.Arena.OriginCell + Vector3.new(args.x, args.y, args.z)
	VoxelService.SetBlock(match.Arena, cell, args.block, { Placed = args.placed ~= false })
	local center = Grid.Center(cell)
	return { ok = true, at = { center.X, center.Y, center.Z }, key = Grid.Key(cell) }
end

handlers.aStand = function(args)
	local match = ownMatch()
	if not match then
		return { ok = false, error = "no match" }
	end
	local cell = match.Arena.OriginCell + Vector3.new(args.x, args.y, args.z)
	local at = Grid.Center(cell) + Vector3.new(0, Config.BLOCK / 2 + STAND_ABOVE, 0)
	local character = Participant.Character(player())
	if character then
		local look = if args.lookX then Vector3.new(args.lookX, 0, args.lookZ) else Vector3.xAxis
		character:PivotTo(CFrame.lookAt(at, at + look))
		local own = Participant.Root(player())
		if own then
			own.AssemblyLinearVelocity = Vector3.zero
		end
	end
	return { ok = true }
end

handlers.aMap = function(args)
	-- Stands the player beside something in the hub, by its place under Workspace.Map.
	local inst: Instance? = workspace:FindFirstChild("Map")
	for part in string.gmatch(args.path, "[^.]+") do
		inst = inst and inst:FindFirstChild(part)
	end
	local character = Participant.Character(player())
	if not inst or not character then
		return { ok = false, error = "not found" }
	end
	local position = if inst:IsA("BasePart")
		then inst.Position
		else (inst :: Model):GetPivot().Position
	local look = Vector3.new(args.dx or 6, 0, args.dz or 0)
	local at = position + look + Vector3.new(0, args.dy or 3, 0)
	character:PivotTo(CFrame.lookAt(at, Vector3.new(position.X, at.Y, position.Z)))
	local own = Participant.Root(player())
	if own then
		own.AssemblyLinearVelocity = Vector3.zero
	end
	return { ok = true, at = { at.X, at.Y, at.Z } }
end

-- Stands the player a few studs off a hub training dummy, the local pop's kind.
handlers.aHubDummy = function()
	for _, model in CollectionService:GetTagged("TrainingDummy") do
		if model:IsA("Model") and model:GetAttribute("TrainingDummy") == true then
			local at = model:GetPivot().Position
			local character = Participant.Character(player())
			if character then
				local from = at + Vector3.new(NEAR_STUDS, 0, 0)
				character:PivotTo(CFrame.lookAt(from, at))
			end
			return { ok = true, at = { at.X, at.Y, at.Z } }
		end
	end
	return { ok = false, error = "no dummy" }
end

handlers.aAttacker = function(args)
	TrainingService.SetAttacker(player(), args.on == true)
	return { ok = true }
end

handlers.aSetHealth = function(args)
	local humanoid = Participant.Humanoid(player())
	if humanoid then
		humanoid.Health = args.health
	end
	return { ok = true }
end

handlers.aGenerate = function(args)
	-- A generator's real pickup: stands the player between these pads with something waiting on each. Their tick does the rest.
	local match = ownMatch()
	if not match then
		return { ok = false }
	end
	local middle = Vector3.zero
	local count = 0
	for _, gen in match.Data.Generators or {} do
		if table.find(args.resources, gen.Resource) then
			middle += gen.Pos
			count += 1
		end
	end
	if count == 0 then
		return { ok = false, error = "no generator" }
	end
	local at = middle / count + Vector3.new(0, STAND_ABOVE, 0)
	local character = Participant.Character(player())
	if character then
		character:PivotTo(CFrame.new(at))
	end
	for _, gen in match.Data.Generators do
		if table.find(args.resources, gen.Resource) then
			gen.Count = math.max(gen.Count, args.count or 1)
		end
	end
	return { ok = true, at = { at.X, at.Y, at.Z }, pads = count }
end

-- A Training dummy does what a client can only see from the outside: it takes out a bow, draws, lets go, or swaps its item.
handlers.aBot = function(args)
	local match = ownMatch()
	if not match then
		return { ok = false }
	end
	local bot: any = nil
	for _, dummy in match.Data.Dummies do
		if dummy.Tier.Id == args.tier then
			bot = dummy.Bot
		end
	end
	if not bot then
		return { ok = false, error = "no dummy" }
	end
	if args.give then
		InventoryService.Give(bot, args.give, 1)
		task.wait(0.05)
		InventoryService.SelectItem(bot, args.give)
		return { ok = true }
	end
	if args.draw ~= nil then
		return { ok = (CombatService.BowDraw(bot, args.draw)) }
	end
	if args.shoot then
		local ok, reason = CombatService.Shoot(bot, Vector3.new(0, 0.2, 1))
		return { ok = ok, reason = reason }
	end
	return { ok = false }
end

handlers.aCell = function(args)
	-- A cell's middle in the Training arena, by local cell, and whether a block is there.
	local match = ownMatch()
	if not match then
		return { ok = false }
	end
	local cell = match.Arena.OriginCell + Vector3.new(args.x, args.y, args.z)
	local center = Grid.Center(cell)
	return {
		ok = true,
		at = { center.X, center.Y, center.Z },
		block = VoxelService.Get(cell) ~= nil,
		key = Grid.Key(cell),
	}
end

handlers.aLogs = function(args)
	local out = { ok = true, damage = damageLog, changes = #changeLog, fired = AudioEvents.Fired() }
	if args and args.clear then
		damageLog = {}
		changeLog = {}
	end
	return out
end

-- A check's control on the server's side of the sound.
handlers.aBreakServer = function(args)
	AudioEvents._Break(args.name, args.on == true)
	return { ok = true }
end

handlers.aDamageCheck = function()
	-- Every melee hit since the log was cleared, against the item's own number and the target's armour. A crit
	-- (Config.Gameplay.Crit: the "Damage" event's crit flag) deals Multiplier times the hit, armour after.
	local fails: { string } = {}
	local rows = 0
	local crits = 0
	for _, row in damageLog do
		if row.source == "melee" then
			rows += 1
			local item = if row.itemId then (Items :: any)[row.itemId] else nil
			local base = if item and item.Damage then item.Damage else Config.FistDamage
			if row.crit == true then
				crits += 1
				base *= Config.Gameplay.Crit.Multiplier
			end
			local wanted = base * (1 - math.clamp(row.armor or 0, 0, 0.8))
			if math.abs(row.dealt - wanted) > 0.01 then
				table.insert(
					fails,
					string.format(
						"%s dealt %.2f, wants %.2f%s",
						tostring(row.itemId),
						row.dealt,
						wanted,
						if row.crit == true then " (crit)" else ""
					)
				)
			end
		end
	end
	local critCount = if crits > 0 then crits else nil -- no key without a crit: the reading is the build before it
	evidence.C108Damage =
		{ id = "C108Damage", fails = fails, done = true, rows = rows, crits = critCount }
	return { ok = true, fails = fails, rows = rows, crits = critCount }
end

local CHECKS: { [string]: () -> Check } = {}

CHECKS.C104 = uiCheck({ "C104Client" })
CHECKS.C105 = function(): Check
	local ok, note = clientFails("C105Client")
	local ok2, note2 = clientFails("C105Groups")
	local same = evidence.ProfileSame == true
	return {
		pass = ok and ok2 and same,
		evidence = note .. " | " .. note2 .. " | profile same: " .. tostring(same),
	}
end
CHECKS.C106 = uiCheck({ "C106Client" })
CHECKS.C107 = uiCheck({ "C107Client" })
CHECKS.C108 = uiCheck({ "C108Client", "C108Damage" })
CHECKS.C109 = uiCheck({ "C109Client" })
CHECKS.C110 = uiCheck({ "C110Client" })
CHECKS.C111 = uiCheck({ "C111Client" })
CHECKS.C112 = uiCheck({ "C112Client" })
CHECKS.C113 = uiCheck({ "C113Client" })

function AudioHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	evidence = deps.Evidence
	mark = deps.Mark
	assert(ServerStorage:FindFirstChild("VoxelTest"), "AudioHarness runs in Studio only")
	MatchEvents.Connect("Damage", function(e)
		local armor = Participant.GetAttribute(e.victim, "Armor")
		table.insert(damageLog, {
			source = e.source,
			dealt = e.dealt,
			itemId = e.itemId,
			armor = if typeof(armor) == "number" then armor else 0,
			crit = if e.crit == true then true else nil, -- Config.Gameplay.Crit; no key on a plain hit
		})
	end)
	MatchEvents.Connect("BlockChanged", function(e)
		table.insert(changeLog, { kind = e.kind, blockId = e.blockId })
	end)
	local wrapped: { [string]: any } = {}
	for id, fn in CHECKS do
		wrapped[id] = function(): Check
			local ok, r = pcall(fn)
			mark()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end
	end
	BotHarness.Extend({ checkIds = CHECK_IDS, checks = wrapped, handlers = handlers })
end

return AudioHarness
