--!strict
--[[
	ExplosionService
	================
	Release 3 Wave 3, TNT (Config.Explosives; scratchpad r3w2/contract.md 3.5). Main.server inits it at boot only
	while Config.Explosives.Enabled; until then nothing requires it, and a TNT block is the inert block it always was.
	Requiring it creates and connects nothing: all its work is in Init or in the call.

	  Init()                      idempotent: VoxelService.SetPlaceHook(ExplosionService.Prime)
	  Prime(match, placer, record)  VoxelService's place hook, never yields. A TNT placed in a mode whose Modes row says
	                              Explosives = true (Bed Wars), in a Playing match, is primed: record.Data.Primed = true
	                              (VoxelService then refuses its Break), it flashes every FlashEvery seconds and goes
	                              off after Fuse, only while it is still the same record and the match still Playing.
	                              Otherwise, at the fuse's end, it is the inert TNT again.
	  _Break("Prime", on)         Studio's control: on, Prime does nothing, and a fuse already running ends inert.

	The blast, in order:
	  1. the TNT itself is removed, with a "BlockChanged" Break event;
	  2. the blocks within RadiusBlocks are decided on the world as it is: player-placed, in this arena, not a bed, a
	     chest, an Unbreakable block or another primed TNT, Power * (1 - distance / RadiusBlocks) above its Resistance
	     (a missing type counts as 0), and no block of Resistance math.huge (Glass, Obsidian) on the line from the TNT;
	  3. each is removed through VoxelService.Remove with a "BlockChanged" Break event whose actor is the placer, so
	     sounds and debris come with it. Mode.OnBlockBroken is never called: no drops and no bed handling;
	  4. every living character within the radius takes Damage falling off with distance: the placer SelfScale of it
	     with no attacker (never his own kill credit), anyone else only when CombatService.CanDamage(placer, victim),
	     credited to the placer through the last-hit record. Each is thrown (KnockOut out, KnockUp up) through
	     CombatService.Knockback unless the mode sets NoKnockback;
	  5. MatchEvents "Explosion" { match, placer, position, broken, hit }.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Blocks = require(Shared:WaitForChild("Blocks"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))
local VoxelService = require(script.Parent:WaitForChild("VoxelService"))
local CombatService = require(script.Parent:WaitForChild("CombatService"))
local MatchEvents = require(script.Parent:WaitForChild("MatchEvents"))

type Participant = Participant.Participant
type Record = VoxelService.Record

-- One character the blast reaches, decided before any of them is hurt.
type Hit = {
	Victim: Participant,
	Root: BasePart,
	Amount: number,
	Attacker: Participant?,
}

local EXPLOSIVES = Config.Explosives -- the table itself: every row below is read when it acts
local B = Config.BLOCK
local PLAYING = "Playing" -- MatchService's state for a running match
local BED_BLOCK = "Bed"
local CHEST_BLOCK = "Chest"
local MIN_THROW_FLAT = 0.01 -- studs: a character closer than this to straight above is thrown straight up

local ExplosionService = {}

local initialized = false
local broken: { [string]: boolean } = {}

-- The Explosives predicate, mode row included (contract 1.1). Training is not a Modes row, so it is false there.
local function explosivesOn(modeId: string): boolean
	if not Config.Explosives.Enabled then
		return false
	end
	local row = (Config.Modes :: { [string]: any })[modeId]
	return type(row) == "table" and row.Explosives == true
end

local function fireBreak(match: any, actor: Participant?, other: Record)
	local position = other.Part.Position -- read before the removal destroys the part
	VoxelService.Remove(other.Key)
	MatchEvents.Fire("BlockChanged", {
		match = match,
		actor = actor,
		kind = "Break",
		blockId = other.Type,
		position = position,
	})
end

-- True when a block of Resistance math.huge lies on the line from the TNT's cell to the target's. The line is sampled
-- every RayStepBlocks and each sample rounded to its cell; the two end cells are not samples.
local function shielded(origin: Vector3, offset: Vector3, distance: number): boolean
	local step = EXPLOSIVES.RayStepBlocks
	if not (step > 0) then
		return true -- a row that cannot sample the line lets the blast through nothing
	end
	local resistance = EXPLOSIVES.Resistance
	local target = origin + offset
	local k = 1
	while k * step < distance do
		local p = origin + offset * (k * step / distance)
		local cell = Vector3.new(math.round(p.X), math.round(p.Y), math.round(p.Z))
		if cell ~= origin and cell ~= target then
			local blocker = VoxelService.Get(cell)
			if blocker and resistance[blocker.Type] == math.huge then
				return true
			end
		end
		k += 1
	end
	return false
end

-- Whether the blast at `record` breaks `other`, which sits `offset` cells away (`distance` = its length).
local function breaks(
	record: Record,
	other: Record,
	offset: Vector3,
	distance: number,
	radius: number
): boolean
	if not other.Placed or other.ArenaId ~= record.ArenaId then
		return false
	end
	if other.Type == BED_BLOCK or other.Type == CHEST_BLOCK then
		return false
	end
	local def = Blocks[other.Type]
	if def and def.Unbreakable then
		return false
	end
	if other.Data.Primed == true then
		return false -- another primed TNT keeps its own fuse
	end
	local resistance = EXPLOSIVES.Resistance[other.Type] or 0
	if not (EXPLOSIVES.Power * (1 - distance / radius) > resistance) then
		return false
	end
	return not shielded(record.Cell, offset, distance)
end

-- The characters the blast reaches, each with its damage and whose credit it is.
local function decideHits(match: any, placer: Participant, centre: Vector3, studs: number): { Hit }
	local hits: { Hit } = {}
	for _, p in table.clone(match.Players) do
		local root = Participant.Root(p)
		if root and match:IsAlive(p) then
			local d = (root.Position - centre).Magnitude
			local amount = if d <= studs then EXPLOSIVES.Damage * (1 - d / studs) else 0
			if amount > 0 then
				if p == placer then
					-- His own blast: a share of it, and no attacker, so it is never kill credit for him.
					local share = amount * EXPLOSIVES.SelfScale
					local own: Hit = { Victim = p, Root = root, Amount = share }
					table.insert(hits, own)
				elseif CombatService.CanDamage(placer, p) then
					local hit: Hit = { Victim = p, Root = root, Amount = amount, Attacker = placer }
					table.insert(hits, hit)
				end
			end
		end
	end
	return hits
end

local function blast(match: any, placer: Participant, record: Record)
	local radius = EXPLOSIVES.RadiusBlocks
	local studs = radius * B
	local centre = record.Part.Position
	local actor: Participant? = if Participant.IsPresent(placer) then placer else nil

	-- The TNT itself.
	fireBreak(match, actor, record)
	local brokenCount = 1

	-- The blocks, all decided before the first of them is removed.
	local targets: { Record } = {}
	if radius > 0 then
		local reach = math.floor(radius)
		for x = -reach, reach do
			for y = -reach, reach do
				for z = -reach, reach do
					local offset = Vector3.new(x, y, z)
					local distance = offset.Magnitude
					if distance > 0 and distance <= radius then
						local other = VoxelService.Get(record.Cell + offset)
						if other and breaks(record, other, offset, distance, radius) then
							table.insert(targets, other)
						end
					end
				end
			end
		end
	end
	for _, other in targets do
		if VoxelService.Get(other.Key) == other then
			fireBreak(match, actor, other)
			brokenCount += 1
		end
	end

	-- The characters.
	local hitCount = 0
	if studs > 0 then
		for _, hit in decideHits(match, placer, centre, studs) do
			if match.State ~= PLAYING then
				break
			end
			local victim = hit.Victim
			if match:IsAlive(victim) then
				CombatService.Damage(
					victim,
					hit.Amount,
					hit.Attacker,
					false,
					EXPLOSIVES.DamageSource,
					EXPLOSIVES.Block
				)
				hitCount += 1
				if not match.Mode.NoKnockback then
					local position = hit.Root.Position
					local flat = Vector3.new(position.X - centre.X, 0, position.Z - centre.Z)
					local dir = if flat.Magnitude > MIN_THROW_FLAT then flat.Unit else Vector3.zero
					CombatService.Knockback(
						victim,
						dir * EXPLOSIVES.KnockOut + Vector3.new(0, EXPLOSIVES.KnockUp, 0),
						{ attacker = hit.Attacker }
					)
				end
			end
		end
	end

	MatchEvents.Fire("Explosion", {
		match = match,
		placer = placer,
		position = centre,
		broken = brokenCount,
		hit = hitCount,
	})
end

-- The fuse's end: the blast, or, when anything changed, the inert TNT again.
local function fuseEnd(
	match: any,
	placer: Participant,
	record: Record,
	material: Enum.Material,
	color: Color3
)
	local same = VoxelService.Get(record.Key) == record
	if not same or match.State ~= PLAYING or not explosivesOn(match.Mode.Id) or broken.Prime then
		if same then
			record.Data.Primed = nil
			record.Part.Material = material
			record.Part.Color = color
		end
		return
	end
	blast(match, placer, record)
end

function ExplosionService.Prime(match: any, placer: Participant, record: Record)
	if not explosivesOn(match.Mode.Id) or broken.Prime then
		return
	end
	if record.Type ~= EXPLOSIVES.Block or match.State ~= PLAYING then
		return
	end
	if record.Data.Primed == true then
		return -- already primed: one fuse per block
	end
	record.Data.Primed = true
	local part = record.Part
	local material, color = part.Material, part.Color
	local primedAt = os.clock()
	local fuse = EXPLOSIVES.Fuse
	local lit = false
	local function flash()
		if
			record.Data.Primed ~= true
			or VoxelService.Get(record.Key) ~= record
			or os.clock() - primedAt >= fuse
		then
			return
		end
		lit = not lit
		part.Material = if lit then EXPLOSIVES.FlashMaterial else material
		part.Color = if lit then EXPLOSIVES.FlashColor else color
		task.delay(EXPLOSIVES.FlashEvery, flash)
	end
	flash()
	task.delay(fuse, function()
		local ok, err = pcall(fuseEnd, match, placer, record, material, color)
		if not ok then
			warn("[Explosion] the fuse's end failed:", err)
		end
	end)
end

function ExplosionService.Init()
	if initialized then
		return
	end
	-- A wave applied only in part (CombatService without its Wave 3 exports) fails here, in Main's pcall, and every
	-- TNT stays an inert block; it never becomes a blast that errors after removing blocks.
	local combat = CombatService :: any
	assert(
		type(combat.CanDamage) == "function" and type(combat.Knockback) == "function",
		"ExplosionService needs CombatService.CanDamage and CombatService.Knockback"
	)
	assert(
		type((VoxelService :: any).SetPlaceHook) == "function",
		"ExplosionService needs VoxelService.SetPlaceHook"
	)
	initialized = true
	VoxelService.SetPlaceHook(ExplosionService.Prime)
end

function ExplosionService._Break(name: string, on: boolean)
	assert(Config.IsStudio, "ExplosionService._Break is Studio only")
	broken[name] = if on then true else nil
end

return ExplosionService
