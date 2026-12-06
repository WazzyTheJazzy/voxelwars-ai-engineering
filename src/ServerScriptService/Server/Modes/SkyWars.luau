--!strict
--[[
	Sky Wars
	========
	Solo free-for-all. Everyone starts caged above their own island; cages
	drop after a short countdown. Loot chests, bridge to the middle for better
	gear, knock everyone else into the void. Last player alive wins.

	Refills (Config.Gameplay.Refill): an island chest gives Modes.SkyWars.Guarantee
	before its rolls, and at each Modes.SkyWars.RefillAt time every chest is full
	again. With the switch off, or with match.Data.NoRefill (Studio's control),
	the match is the build before it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Blocks = require(Shared:WaitForChild("Blocks"))
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))

local Server = script.Parent.Parent
local Kit = require(Server:WaitForChild("Kit"))
local MapRows = require(Server:WaitForChild("MapRows"))
local Services = Server:WaitForChild("Services")
local InventoryService = require(Services:WaitForChild("InventoryService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local Participant = require(Server:WaitForChild("Participant"))

type Participant = Participant.Participant
type Bot = Participant.Bot

local TUNING = Config.Modes.SkyWars
local CAGE_TIME = TUNING.CageTime
local ISLAND_RING = TUNING.IslandRing
local ARMOR_LEVELS = Config.ArmorLevels
local ISLAND_LOOT = TUNING.IslandLoot
local CENTER_LOOT = TUNING.CenterLoot
local SWORD_KIND = "Sword" -- the Shared.Items kinds Modes.SkyWars.Guarantee looks for
local BLOCK_KIND = "Block"
local PHASE_LINE = 2 -- the scoreboard's phase line; the refill line goes right after it

type LootEntry = Config.LootEntry

-- One thing a chest gives: an item and how many, or an armour piece (Amount 1).
type LootRoll = { Item: string?, Armor: string?, Amount: number }

export type Chest = {
	Index: number,
	Record: any,
	Prompt: ProximityPrompt,
	Loot: { LootEntry },
	Opened: boolean,
	Color: Color3, -- the Part's colour when it was added; a refill tints it back
	Island: boolean, -- one of Build's island chests, the only ones Modes.SkyWars.Guarantee fills
}

local Mode = {}
Mode.Id = "SkyWars"
Mode.DisplayName = "Sky Wars"
Mode.Description = "Loot chests, bridge out, last one standing wins."
Mode.Color = Color3.fromRGB(85, 255, 255)
Mode.MinPlayers = TUNING.MinPlayers
Mode.MaxPlayers = TUNING.MaxPlayers
Mode.Duration = TUNING.Duration
Mode.AllowBuilding = true

local function pick(tbl: { LootEntry }): LootEntry
	local total = 0
	for _, e in tbl do
		total += e.Weight
	end
	local r = math.random() * total
	for _, e in tbl do
		r -= e.Weight
		if r <= 0 then
			return e
		end
	end
	return tbl[#tbl]
end

-- Config.Gameplay.Refill, read at each use, and not turned off for this match by Studio's control.
local function refillOn(match: any): boolean
	return Config.Gameplay.Enabled
		and Config.Gameplay.Refill.Enabled
		and match.Data.NoRefill ~= true
end

-- The rows of a chest's loot that give an item of `kind` (Shared.Items).
local function rowsOfKind(loot: { LootEntry }, kind: string): { LootEntry }
	local rows: { LootEntry } = {}
	for _, e in loot do
		local item = if e.Item then Items[e.Item] else nil
		if not e.Armor and item and item.Kind == kind then
			table.insert(rows, e)
		end
	end
	return rows
end

-- The rows of a chest's loot that give armour.
local function armourRows(loot: { LootEntry }): { LootEntry }
	local rows: { LootEntry } = {}
	for _, e in loot do
		if e.Armor then
			table.insert(rows, e)
		end
	end
	return rows
end

--[[
	Modes.SkyWars.Guarantee, given before the rolls and in this order, each a pick by
	weight from the chest's own rows: a sword, Blocks of one block, an armour piece.
	Only an island chest of a Sky Wars match, with refills on: Training's chest and
	the middle's never get it.
]]
local function rollGuarantee(match: any, chest: Chest, out: { LootRoll })
	if not chest.Island or match.Mode.Id ~= Mode.Id or not refillOn(match) then
		return
	end
	local want = TUNING.Guarantee
	if want.Sword then
		local rows = rowsOfKind(chest.Loot, SWORD_KIND)
		if #rows > 0 then
			table.insert(out, { Item = pick(rows).Item, Amount = 1 })
		end
	end
	if want.Blocks > 0 then
		local rows = rowsOfKind(chest.Loot, BLOCK_KIND)
		if #rows > 0 then
			table.insert(out, { Item = pick(rows).Item, Amount = want.Blocks })
		end
	end
	if want.Armour then
		local rows = armourRows(chest.Loot)
		if #rows > 0 then
			table.insert(out, { Armor = pick(rows).Armor, Amount = 1 })
		end
	end
end

-- One roll: armour as it is, an item with its amount drawn now (the draws each roll always made).
local function rollEntry(e: LootEntry): LootRoll?
	if e.Armor then
		return { Armor = e.Armor, Amount = 1 }
	elseif e.Item then
		return { Item = e.Item, Amount = math.random(e.Min or 1, e.Max or 1) }
	end
	return nil
end

-- What a chest gives if opened now: the guarantee first, then LootRollsMin..LootRollsMax rolls as before.
local function rollLoot(match: any, chest: Chest): { LootRoll }
	local out: { LootRoll } = {}
	rollGuarantee(match, chest, out)
	local rolls = math.random(TUNING.LootRollsMin, TUNING.LootRollsMax)
	for _ = 1, rolls do
		local roll = rollEntry(pick(chest.Loot))
		if roll then
			table.insert(out, roll)
		end
	end
	return out
end

local function giveLoot(player: Participant, rolls: { LootRoll })
	for _, roll in rolls do
		local armor, itemId = roll.Armor, roll.Item
		if armor then
			local cur = Participant.GetAttribute(player, "Armor")
			local level = ARMOR_LEVELS[armor]
			if typeof(cur) ~= "number" or cur < level then
				Participant.SetAttribute(player, "Armor", level)
			end
		elseif itemId then
			InventoryService.Give(player, itemId, roll.Amount)
		end
	end
end

-- The side of a block that looks most along a direction on the ground.
local function faceToward(direction: Vector3): Enum.NormalId
	if math.abs(direction.X) >= math.abs(direction.Z) then
		return if direction.X >= 0 then Enum.NormalId.Right else Enum.NormalId.Left
	end
	return if direction.Z >= 0 then Enum.NormalId.Back else Enum.NormalId.Front
end

-- A chest's colour: the Part's, which tints its variant, and its front's, a Texture the Part's colour does not reach.
function Mode.TintChest(record: any, color: Color3)
	record.Part.Color = color
	local front = record.Part:FindFirstChild("FrontFace")
	if front and front:IsA("Texture") then
		front.Color3 = color
	end
end

-- facing: which way its front looks. With none, a chest is as it always was.
-- island: one of Build's island chests (Modes.SkyWars.Guarantee). With none, it is not.
local function addChest(
	match: any,
	x: number,
	y: number,
	z: number,
	loot: { LootEntry },
	facing: Vector3?,
	island: boolean?
)
	local record =
		match:SetBlock(x, y, z, "Chest", if facing then { Front = faceToward(facing) } else nil)
	if not record then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ChestPrompt"
	prompt.ActionText = "Open"
	prompt.ObjectText = "Chest"
	prompt.HoldDuration = TUNING.ChestHoldDuration
	prompt.MaxActivationDistance = TUNING.ChestRange
	prompt.RequiresLineOfSight = false
	prompt.Parent = record.Part
	local chests: { Chest } = match.Data.Chests
	local index = #chests + 1
	table.insert(chests, {
		Index = index,
		Record = record,
		Prompt = prompt,
		Loot = loot,
		Opened = false,
		Color = record.Part.Color,
		Island = island == true,
	})
	prompt.Triggered:Connect(function(player: Player)
		Mode.OpenChest(match, player, index)
	end)
end

--[[
	Opens chest `index` for a player (prompt) or a bot (direct call). The server
	checks range itself, so a prompt and a bot obey the same rule. Opened is set
	before the loot is given, so two openers in one frame cannot both loot.
]]
function Mode.OpenChest(match: any, p: Participant, index: number): (boolean, string)
	if match.State ~= "Playing" or not match:IsAlive(p) then
		return false, "state"
	end
	if not match.Data.Released then
		return false, "locked"
	end
	local chest: Chest? = (match.Data.Chests or {})[index]
	if not chest then
		return false, "noentry"
	end
	if chest.Opened then
		return false, "opened"
	end
	local root = Participant.Root(p)
	if
		not root
		or (root.Position - chest.Record.Part.Position).Magnitude
			> TUNING.ChestRange + TUNING.ChestRangeSlack
	then
		return false, "range"
	end
	chest.Opened = true
	chest.Prompt.Enabled = false
	Mode.TintChest(chest.Record, Color3.fromRGB(80, 56, 30))
	giveLoot(p, rollLoot(match, chest))
	MatchEvents.Fire("ChestOpened", { match = match, actor = p, index = index })
	return true, "ok"
end

Mode.AddChest = addChest -- Training's chest is one of these

--[[
	Studio only (GameplayHarness's Refill mark): what chest `index` would give if
	opened now, the guarantee first. It is the roll OpenChest makes, and it gives,
	opens and tints nothing.
]]
function Mode._RollLoot(match: any, index: number): { LootRoll }
	assert(Config.IsStudio, "SkyWars._RollLoot is Studio only")
	local chest: Chest? = (match.Data.Chests or {})[index]
	if not chest then
		return {}
	end
	return rollLoot(match, chest)
end

-- Release 4 Wave B (scratchpad r4wb/contract.md section 6.2): islands on the ring R(n), the chest 2 and the tree 3
-- cells out, the centre and its pillar, from Config.MapFit.Maps.SkyWars.B. Bots bridge with BridgeMinBlocks blocks.
local function buildB(match: any, angle: number)
	local rows = MapRows.Rows("SkyWars", "B") :: Config.SkyWarsMapRows
	match.Data.BridgeMinBlocks = rows.BridgeMinBlocks
	local layout = MapRows.Layout("SkyWars", rows, #match.TeamOrder, angle)
	for i, team in match.TeamOrder do
		local t = layout.Teams[i]
		local p = t.Island.Centre
		local chest, tree = t.Chest :: Vector3, t.Tree :: Vector3
		Kit.Island(match, p.X, 0, p.Z, rows.IslandRadius, "Grass", "Dirt", rows.IslandDepth)
		addChest(
			match,
			chest.X,
			chest.Y,
			chest.Z,
			ISLAND_LOOT,
			Vector3.new(p.X - chest.X, 0, p.Z - chest.Z),
			true
		)
		for y = 0, 2 do
			match:SetBlock(tree.X, tree.Y + y, tree.Z, "Log")
		end
		match:SetBlock(tree.X, tree.Y + 3, tree.Z, "Leaves")
		for _, cell in Kit.Cage(match, p.X, rows.CageY, p.Z) do
			table.insert(match.Data.Cages, cell)
		end
		team.Data.Spawn = match:StandOn(p.X, rows.CageY, p.Z, Vector3.zero)
	end
	Kit.Island(match, 0, 0, 0, rows.CentreRadius, "Grass", "Stone", rows.CentreDepth)
	for _, c in rows.CentreChests do
		addChest(match, c.X, 1, c.Z, CENTER_LOOT, c)
	end
	match:Fill(Vector3.new(0, 1, 0), Vector3.new(0, rows.PillarHeight, 0), "Stone")
	match:SetBuildBounds(rows.BuildMin, rows.BuildMax)
end

function Mode.Build(match: any)
	local variant = MapRows.Pin(match)
	match:AssignSolo()
	match.Data.Cages = {}
	match.Data.Chests = {}
	match.Data.Released = false
	if refillOn(match) then
		match.Data.RefillsDone = 0 -- Config.Gameplay.Refill: none yet (Mode.Tick)
	end

	-- Release 4 Wave B: the ring's angle, drawn as before and kept on the match; a Studio harness may name it.
	local drawn = math.random() * math.pi
	local angle = if Config.IsStudio and type(match.Data.RingAngle) == "number"
		then match.Data.RingAngle
		else drawn
	match.Data.RingAngle = angle
	if variant == "B" then
		buildB(match, angle)
		return
	end
	local ring = Kit.Ring(math.max(#match.TeamOrder, 1), ISLAND_RING, angle)
	for i, team in match.TeamOrder do
		local p = ring[i]
		Kit.Island(match, p.X, 0, p.Z, 3, "Grass", "Dirt", 3)
		-- Chest on the outer edge of the island
		local out = if p.Magnitude > 0 then p.Unit else Vector3.new(1, 0, 0)
		local chestX, chestZ = p.X + math.round(out.X * 2), p.Z + math.round(out.Z * 2)
		addChest(
			match,
			chestX,
			1,
			chestZ,
			ISLAND_LOOT,
			Vector3.new(p.X - chestX, 0, p.Z - chestZ),
			true
		)
		-- Small tree for wood
		local tx, tz = p.X - math.round(out.Z * 2), p.Z + math.round(out.X * 2)
		for y = 1, 3 do
			match:SetBlock(tx, y, tz, "Log")
		end
		match:SetBlock(tx, 4, tz, "Leaves")

		for _, cell in Kit.Cage(match, p.X, 3, p.Z) do
			table.insert(match.Data.Cages, cell)
		end
		team.Data.Spawn = match:StandOn(p.X, 3, p.Z, Vector3.zero)
	end

	Kit.Island(match, 0, 0, 0, 6, "Grass", "Stone", 5)
	for _, c in
		{
			Vector3.new(2, 0, 2),
			Vector3.new(-2, 0, 2),
			Vector3.new(2, 0, -2),
			Vector3.new(-2, 0, -2),
		}
	do
		addChest(match, c.X, 1, c.Z, CENTER_LOOT, c)
	end
	match:Fill(Vector3.new(0, 1, 0), Vector3.new(0, 3, 0), "Stone")

	match:SetBuildBounds(Vector3.new(-40, -12, -40), Vector3.new(40, 30, 40))
end

function Mode.Respawn(match: any, player: Participant)
	local team = match:GetTeam(player)
	if team then
		match:SpawnPlayer(player, team.Data.Spawn)
	end
end

function Mode.Start(match: any)
	match:Title(
		nil,
		"SKY WARS",
		string.format("Cages open in %d seconds!", CAGE_TIME),
		Mode.Color,
		3
	)
end

-- Config.Gameplay.Refill: the refill times, in seconds after match.StartedAt. Studio's harness can name its own.
local function refillTimes(match: any): { number }
	local times = match.Data.RefillAt
	return if type(times) == "table" then times else TUNING.RefillAt
end

-- The next refill time still to come, or nil: refills off, the cages still shut, or every time used.
local function nextRefill(match: any): number?
	if not refillOn(match) or not match.Data.Released then
		return nil
	end
	local t = refillTimes(match)[(match.Data.RefillsDone or 0) + 1]
	return if type(t) == "number" then t else nil
end

-- Every chest full again: shut, its prompt back and its colour back. Bots forget they looted, so they loot again.
local function refillChests(match: any)
	local done = (match.Data.RefillsDone or 0) + 1
	match.Data.RefillsDone = done
	local reopened = 0
	for _, chest: Chest in match.Data.Chests or {} do
		if chest.Opened then
			reopened += 1
		end
		chest.Opened = false
		chest.Prompt.Enabled = true
		Mode.TintChest(chest.Record, chest.Color)
	end
	for _, p in match.Players do
		if Participant.IsBot(p) then
			local bot: Bot = p
			bot.Brain.Looted = nil
			bot.Brain.LootTries = nil
		end
	end
	local copy = TUNING.RefillCopy
	match:Title(nil, copy.Title, copy.Subtitle, Kit.Gold, copy.Seconds)
	MatchEvents.Fire("ChestsRefilled", { match = match, refill = done, reopened = reopened })
end

function Mode.Tick(match: any)
	if not match.Data.Released and os.clock() - match.StartedAt >= CAGE_TIME then
		match.Data.Released = true
		MatchEvents.Fire("PlaceRulesChanged", { match = match })
		Kit.RemoveCells(match, match.Data.Cages)
		match:Title(nil, "GO!", "Loot your chest and fight!", Kit.Green, 1.5)
	end
	-- Config.Gameplay.Refill: at most one refill a tick, each time once and in order.
	local refillAt = nextRefill(match)
	if refillAt and os.clock() - match.StartedAt >= refillAt then
		refillChests(match)
	end
end

function Mode.CanDamage(match: any, attacker: Participant, victim: Participant): boolean
	return match.Data.Released and attacker ~= victim
end

function Mode.CanPlace(match: any): boolean
	return match.Data.Released
end

-- What a client can test before the server answers. AudioEvents publishes it; it decides nothing.
function Mode.PlaceRules(match: any): { [string]: any }
	return { Open = match.Data.Released == true }
end

function Mode.CanBreak(match: any, _player: Participant, record: any): boolean
	return match.Data.Released and record.Type ~= "Chest"
end

function Mode.OnBlockBroken(_match: any, player: Participant, record: any)
	local def = Blocks[record.Type]
	local drop = (def and def.Drop) or record.Type
	if drop ~= "Glass" and drop ~= "Leaves" then
		InventoryService.Give(player, drop, 1)
	end
end

function Mode.OnTimeout(match: any)
	local remaining = match:Remaining()
	match:End(remaining, "Time's up! Survivors share the win.")
end

function Mode.Scoreboard(match: any, player: Participant): (string, { string })
	local ps = match:GetState(player)
	local phase = if match.Data.Released then "Game Ends in " else "Cages Open in "
	local left = if match.Data.Released
		then match:TimeLeft()
		else math.max(0, CAGE_TIME - (os.clock() - match.StartedAt))
	local lines = {
		"",
		phase .. Kit.Colored(MatchService.FormatTime(left), Kit.Green),
		"",
		"Players Left: " .. Kit.Colored(tostring(#match:Remaining()), Kit.Green),
		"",
		"Kills: " .. Kit.Colored(tostring(ps.Kills), Kit.Green),
		"",
		"Map: " .. Kit.Colored("Floating Isles", Kit.Aqua),
	}
	-- Config.Gameplay.Refill: the time to the next refill, while the match is on.
	local refillAt = nextRefill(match)
	if refillAt and match.State == "Playing" then
		local untilRefill = refillAt - (os.clock() - match.StartedAt)
		table.insert(
			lines,
			PHASE_LINE + 1,
			TUNING.RefillCopy.Line .. Kit.Colored(MatchService.FormatTime(untilRefill), Kit.Green)
		)
	end
	return "SKY WARS", lines
end

return Mode
