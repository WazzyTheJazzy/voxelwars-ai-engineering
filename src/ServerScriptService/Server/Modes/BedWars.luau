--!strict
--[[
	Bed Wars
	========
	Up to four teams on floating islands. Protect your bed: while it stands you
	respawn. Generators feed iron/gold at home, diamonds on side islands and
	emeralds in the middle; spend them at the shopkeeper. Beds self-destruct
	at Sudden Death. Last team standing wins.

	The loop (Config.Loop; scratchpad r3w2/contract.md 3.2), read at each use. Off, every line
	below is the build before it.
	  Upgrades  Mode.ExtraCatalog(match) adds the Upgrades rows to each team's own shopkeeper. A
	            team buys each once, with Diamonds (team.Data.Upgrades): Keen Blades adds to its
	            swords' hits and Team Plating cuts the melee damage it takes (Mode.MeleeDamage);
	            Forge Boost speeds its own Iron and Gold generators (addGenerator's team).
	  Tiers     at each Tiers step's time (Studio: match.Data.TierAt) every Diamond and Emerald
	            generator speeds up, once; the scoreboard's second line names the next event.
	  TNT       Config.Explosives (explosivesOn): the shop's TNT row. ExplosionService primes it.
	  _Break("Upgrades" | "Tiers", on)  Studio's controls: on, that feature is the build before it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))

local Server = script.Parent.Parent
local Kit = require(Server:WaitForChild("Kit"))
local MapRows = require(Server:WaitForChild("MapRows"))
local Services = Server:WaitForChild("Services")
local VoxelService = require(Services:WaitForChild("VoxelService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local ShopService = require(Services:WaitForChild("ShopService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local CharacterService = require(Services:WaitForChild("CharacterService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local CosmeticService = require(Services:WaitForChild("CosmeticService"))
local Participant = require(Server:WaitForChild("Participant"))

type Participant = Participant.Participant

local B = Config.BLOCK
local TUNING = Config.Modes.BedWars

local ISLAND_DISTANCE = TUNING.IslandDistance
local RESPAWN_TIME = TUNING.RespawnTime
local SUDDEN_DEATH_AT = TUNING.SuddenDeathAt
local GENERATORS = TUNING.Generators
local LABEL = TUNING.GeneratorLabel

local CURRENCIES: { [string]: Color3 } = {
	Iron = Color3.fromRGB(230, 230, 230),
	Gold = Color3.fromRGB(255, 200, 40),
	Diamond = Color3.fromRGB(90, 230, 230),
	Emerald = Color3.fromRGB(60, 220, 100),
}
local CURRENCY_ORDER = { "Iron", "Gold", "Diamond", "Emerald" }

local ARMOR_LEVELS = Config.ArmorLevels
local PICKAXES = { "WoodPickaxe", "IronPickaxe", "DiamondPickaxe" }

local Mode = {}
Mode.Id = "BedWars"
Mode.DisplayName = "Bed Wars"
Mode.Description = "Protect your bed, destroy theirs. Teams of 2."
Mode.Color = Color3.fromRGB(255, 85, 85)
Mode.MinPlayers = TUNING.MinPlayers
Mode.MaxPlayers = TUNING.MaxPlayers
Mode.TeamSize = TUNING.TeamSize
Mode.Duration = TUNING.Duration
Mode.AllowBuilding = true

Mode.ShopCatalog = TUNING.ShopCatalog

-- ─── The loop (Config.Loop) ────────────────────────────────────────────────

-- Studio's controls (Mode._Break): a feature named here is off in every match.
local broken: { [string]: boolean } = {}

-- Config.Loop.Upgrades, read at each use, and not turned off by Studio's control.
local function upgradesOn(): boolean
	return Config.Loop.Enabled and Config.Loop.Upgrades.Enabled and not broken.Upgrades
end

-- Config.Loop.Tiers, read at each use, and not turned off by Studio's control.
local function tiersOn(): boolean
	return Config.Loop.Enabled and Config.Loop.Tiers.Enabled and not broken.Tiers
end

-- Config.Explosives and the mode's own row (contract 1.1): true only for Bed Wars.
local function explosivesOn(modeId: string): boolean
	if not Config.Explosives.Enabled then
		return false
	end
	local row = (Config.Modes :: { [string]: any })[modeId]
	return type(row) == "table" and row.Explosives == true
end

-- The Upgrades row with this Id, or nil.
local function findUpgrade(id: string?): Config.TeamUpgradeRow?
	for _, row in Config.Loop.Upgrades.Rows do
		if row.Id == id then
			return row
		end
	end
	return nil
end

-- Keen Blades: what the team's own upgrades add to each sword hit (their sum).
local function swordBonus(team: any): number
	local owned = team.Data.Upgrades
	local bonus = 0
	if type(owned) == "table" then
		for _, row in Config.Loop.Upgrades.Rows do
			if row.Effect == "SwordBonus" and owned[row.Id] then
				bonus += row.Value
			end
		end
	end
	return bonus
end

-- Team Plating: the share of melee damage the team's own upgrades take off (the highest owned).
local function plating(team: any): number
	local owned = team.Data.Upgrades
	local best = 0
	if type(owned) == "table" then
		for _, row in Config.Loop.Upgrades.Rows do
			if row.Effect == "Plating" and owned[row.Id] then
				best = math.max(best, row.Value)
			end
		end
	end
	return best
end

-- Seconds after match.StartedAt when tier step `index` comes: Studio's match.Data.TierAt, else
-- its row.
local function tierAt(match: any, index: number): number
	-- Studio only, as MatchService.Start's opts.Data: a live server always reads the rows.
	local override = if Config.IsStudio then match.Data.TierAt else nil
	if type(override) == "table" and type(override[index]) == "number" then
		return override[index]
	end
	return Config.Loop.Tiers.Steps[index].At
end

-- The next tier step's index: the steps done so far (match.Data.TiersDone; none when missing),
-- plus one.
local function nextTier(match: any): number
	local done = match.Data.TiersDone
	return (if type(done) == "number" then done else 0) + 1
end

-- The scoreboard's next event and its time after match.StartedAt: each tier step in turn, then
-- sudden death.
local function nextEvent(match: any): (string, number)
	local tiers = Config.Loop.Tiers
	local i = nextTier(match)
	local step = tiers.Steps[i]
	if step then
		return step.Name, tierAt(match, i)
	end
	return tiers.SuddenDeathName, SUDDEN_DEATH_AT
end

--[[
	What a team's shopkeeper sells besides ShopCatalog, built at each call: ShopService reads it
	at each purchase, so the switches and Studio's control act at once. Each Upgrades row becomes
	a team upgrade bought with Upgrades.Currency (no Item, no Amount); the TNT row is
	Config.Explosives.Shop itself. With every switch off it is {}.
]]
function Mode.ExtraCatalog(match: any): { Config.ShopEntry }
	local out: { Config.ShopEntry } = {}
	if upgradesOn() then
		local upgrades = Config.Loop.Upgrades
		for _, row in upgrades.Rows do
			table.insert(out, {
				Id = row.Id,
				Category = upgrades.Category,
				Name = row.Name,
				Currency = upgrades.Currency,
				Cost = row.Cost,
				Color = CURRENCIES[upgrades.Currency],
				TeamUpgrade = row.Id,
				Level = row.Level,
			})
		end
	end
	if explosivesOn(match.Mode.Id) then
		table.insert(out, Config.Explosives.Shop)
	end
	return out
end

-- ─── Generators ────────────────────────────────────────────────────────────

-- `team` names the team whose own generator this is (Forge Boost speeds it up); nil for the shared
-- ones and for Training's.
local function addGenerator(match: any, x: number, z: number, resource: string, team: string?)
	local tuning = GENERATORS[resource]
	local top = match:WorldAt(x, 0, z) + Vector3.new(0, B / 2, 0)
	local pad = Instance.new("Part")
	pad.Name = resource .. "Generator"
	pad.Anchored = true
	pad.CanCollide = false
	pad.CanQuery = false
	pad.Size = Vector3.new(B * 0.9, 0.3, B * 0.9)
	pad.Position = top + Vector3.new(0, 0.15, 0)
	pad.Material = Enum.Material.Neon
	pad.Color = CURRENCIES[resource]
	match:AddProp(pad)
	local label = Kit.Hologram(
		match,
		top + Vector3.new(0, tuning.LabelHeight, 0),
		resource,
		CURRENCIES[resource],
		LABEL
	)
	table.insert(match.Data.Generators, {
		Resource = resource,
		Pos = top,
		Interval = tuning.Interval,
		Cap = tuning.Cap,
		Count = 0,
		Timer = 0,
		Label = label,
		Shown = "",
		Team = team,
	})
end

local function tickGenerators(match: any, dt: number)
	for _, gen in match.Data.Generators do
		gen.Timer += dt
		if gen.Timer >= gen.Interval then
			gen.Timer -= gen.Interval
			gen.Count = math.min(gen.Cap, gen.Count + 1)
		end
		if gen.Count > 0 then
			for _, player in match.Players do
				if match:IsAlive(player) then
					local root = CharacterService.GetRoot(player)
					if root then
						local d = root.Position - gen.Pos
						if
							Vector3.new(d.X, 0, d.Z).Magnitude < TUNING.GeneratorPickupRadius
							and math.abs(d.Y) < TUNING.GeneratorPickupHeight
						then
							local cur = Participant.GetAttribute(player, gen.Resource)
							Participant.SetAttribute(
								player,
								gen.Resource,
								(if typeof(cur) == "number" then cur else 0) + gen.Count
							)
							gen.Count = 0
							break
						end
					end
				end
			end
		end
		local text = string.format("%s x%d", gen.Resource, gen.Count)
		-- The resource's own interval decides the countdown, so a tier's faster Diamond keeps it.
		if GENERATORS[gen.Resource].Interval >= LABEL.CountdownFrom then
			text ..= string.format(
				"<br/><font color='#aaaaaa'>%ds</font>",
				math.ceil(gen.Interval - gen.Timer)
			)
		end
		if gen.Shown ~= text then
			gen.Shown = text
			gen.Label.Text = text
		end
	end
end

-- Training's generators are these.
Mode.AddGenerator = addGenerator
Mode.TickGenerators = tickGenerators

-- ─── Build ─────────────────────────────────────────────────────────────────

local DIRECTIONS =
	{ Vector3.new(0, 0, -1), Vector3.new(0, 0, 1), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0) }

-- Release 4 Wave B (scratchpad r4wb/contract.md section 6.3): a shopkeeper at `at` facing `faces` (local cells, y 0),
-- with the loop's rows after the catalog's, as Build's A path makes it (BedWars.luau:308-322).
local function kioskAt(match: any, at: Vector3, faces: Vector3)
	local shopPos = match:WorldAt(at.X, 0, at.Z) + Vector3.new(0, B / 2, 0)
	local facing = match:WorldAt(faces.X, 0, faces.Z) + Vector3.new(0, B / 2, 0)
	local extra = Mode.ExtraCatalog(match)
	if #extra > 0 then
		local combined = table.clone(Mode.ShopCatalog)
		for _, e in extra do
			table.insert(combined, e)
		end
		ShopService.CreateKiosk(match, CFrame.lookAt(shopPos, facing), nil, combined)
	else
		ShopService.CreateKiosk(match, CFrame.lookAt(shopPos, facing))
	end
end

-- Release 4 Wave B (scratchpad r4wb/contract.md section 6.3): Config.MapFit.Maps.BedWars.B. The base is laid out
-- around the bed (spawn 3 cells toward the middle, Iron 2 behind, Gold and the shopkeeper beside); with the match
-- pinned merged (Wave C), every island is merged boxes (Kit.IslandMerged); beds are always single blocks.
local function buildB(match: any)
	local rows = MapRows.Rows("BedWars", "B") :: Config.BedWarsMapRows
	local island = if MapRows.MergeOf(match) then Kit.IslandMerged else Kit.Island
	match:AssignTeams(Mode.TeamSize, TUNING.MaxTeams)
	match.Data.Generators = {}
	match.Data.SuddenDeath = false
	local layout = MapRows.Layout("BedWars", rows, #match.TeamOrder, 0)
	for i, team in match.TeamOrder do
		local t = layout.Teams[i]
		local c = t.Island.Centre
		island(match, c.X, 0, c.Z, rows.TeamRadius, "Grass", "Dirt", rows.TeamDepth)
		for _, bed in t.Beds do
			match:SetBlock(bed.X, bed.Y, bed.Z, "Bed", { Team = team.Name, Color = team.Color })
		end
		local iron, gold = t.Iron :: Vector3, t.Gold :: Vector3
		addGenerator(match, iron.X, iron.Z, "Iron", team.Name)
		addGenerator(match, gold.X, gold.Z, "Gold", team.Name)
		kioskAt(match, t.Kiosk :: Vector3, t.Spawn)
		team.Data.BedAlive = true
		team.Data.SpawnCell = t.Spawn
		team.Data.Spawn = match:StandOn(t.Spawn.X, 0, t.Spawn.Z, Vector3.zero)
	end
	for j = #match.TeamOrder + 1, #layout.Islands do -- the four diamond islands, then the centre
		local isl = layout.Islands[j]
		island(
			match,
			isl.Centre.X,
			isl.Centre.Y,
			isl.Centre.Z,
			isl.Radius,
			isl.Top,
			isl.Under,
			isl.Depth
		)
	end
	for _, pad in layout.Pads do -- the diamond and emerald generators (the teams' are placed above)
		if pad.Team == nil then
			addGenerator(match, pad.Cell.X, pad.Cell.Z, pad.Resource)
		end
	end
	match:SetBuildBounds(rows.BuildMin, rows.BuildMax)
end

function Mode.Build(match: any)
	if MapRows.Pin(match) == "B" then
		buildB(match)
		return
	end
	match:AssignTeams(Mode.TeamSize, TUNING.MaxTeams)
	match.Data.Generators = {}
	match.Data.SuddenDeath = false

	for i, team in match.TeamOrder do
		local d = DIRECTIONS[i]
		local perp = Vector3.new(-d.Z, 0, d.X)
		local c = d * ISLAND_DISTANCE
		Kit.Island(match, c.X, 0, c.Z, 6, "Grass", "Dirt", 4)

		-- Bed: two blocks behind spawn, team colored.
		local bedA = c + d * 3
		local bedB = bedA + perp
		match:SetBlock(bedA.X, 1, bedA.Z, "Bed", { Team = team.Name, Color = team.Color })
		match:SetBlock(bedB.X, 1, bedB.Z, "Bed", { Team = team.Name, Color = team.Color })

		local gen = c + d * 5
		addGenerator(match, gen.X, gen.Z, "Iron", team.Name)
		addGenerator(match, gen.X + perp.X * 2, gen.Z + perp.Z * 2, "Gold", team.Name)

		local shop = c - perp * 4 + d
		local shopPos = match:WorldAt(shop.X, 0, shop.Z) + Vector3.new(0, B / 2, 0)
		local facing = match:WorldAt(c.X, 0, c.Z) + Vector3.new(0, B / 2, 0)
		-- The loop's rows (Mode.ExtraCatalog) after the catalog's. The list is fixed here; the
		-- server still judges each purchase against ExtraCatalog at that moment.
		local extra = Mode.ExtraCatalog(match)
		if #extra > 0 then
			local combined = table.clone(Mode.ShopCatalog)
			for _, e in extra do
				table.insert(combined, e)
			end
			ShopService.CreateKiosk(match, CFrame.lookAt(shopPos, facing), nil, combined)
		else
			ShopService.CreateKiosk(match, CFrame.lookAt(shopPos, facing))
		end

		team.Data.BedAlive = true
		team.Data.SpawnCell = c
		team.Data.Spawn = match:StandOn(c.X, 0, c.Z, Vector3.zero)
	end

	-- Diamond islands on the diagonals, emerald island in the middle.
	for _, p in
		{
			Vector3.new(1, 0, 1),
			Vector3.new(-1, 0, 1),
			Vector3.new(1, 0, -1),
			Vector3.new(-1, 0, -1),
		}
	do
		local c = p * 19
		Kit.Island(match, c.X, 0, c.Z, 3, "Grass", "Dirt", 3)
		addGenerator(match, c.X, c.Z, "Diamond")
	end
	Kit.Island(match, 0, 0, 0, 6, "Stone", "Stone", 4)
	addGenerator(match, -2, 0, "Emerald")
	addGenerator(match, 2, 0, "Emerald")

	match:SetBuildBounds(Vector3.new(-48, -12, -48), Vector3.new(48, 24, 48))
end

-- ─── Spawning ──────────────────────────────────────────────────────────────

local function loadout(match: any, player: Participant)
	local ps = match:GetState(player)
	InventoryService.Give(player, "WoodSword", 1)
	if ps.Data.Pickaxe then
		InventoryService.Give(player, ps.Data.Pickaxe, 1)
	end
	if ps.Data.Shears then
		InventoryService.Give(player, "Shears", 1)
	end
	if ps.Data.Axe then
		InventoryService.Give(player, "IronAxe", 1)
	end
	Participant.SetAttribute(player, "Armor", ARMOR_LEVELS[ps.Data.Armor or ""] or 0)
end

function Mode.Respawn(match: any, player: Participant)
	local team = match:GetTeam(player)
	if not team then
		return
	end
	match:SpawnPlayer(player, team.Data.Spawn, function(p)
		loadout(match, p)
	end)
end

function Mode.Start(match: any)
	for _, player in match.Players do
		for _, currency in CURRENCY_ORDER do
			Participant.SetAttribute(player, currency, 0)
		end
		local team = match:GetTeam(player)
		if team then
			match:Title(
				player,
				"BED WARS",
				"You are on the " .. team.Name .. " team. Protect your bed!",
				team.Color,
				3.5
			)
		end
	end
end

-- ─── Rules ─────────────────────────────────────────────────────────────────

function Mode.BlockColor(match: any, player: Participant, blockId: string): Color3?
	if blockId == "Wool" then
		local team = match:GetTeam(player)
		return team and team.Color
	end
	return nil
end

function Mode.CanPlace(match: any, _player: Participant, cell: Vector3): boolean
	local localCell = cell - match.Arena.OriginCell
	for _, team in match.TeamOrder do
		local s = team.Data.SpawnCell
		-- Keep each spawn point clear so nobody is entombed on respawn.
		if localCell.X == s.X and localCell.Z == s.Z and localCell.Y >= 1 and localCell.Y <= 2 then
			return false
		end
	end
	return true
end

-- What a client can test before the server answers. AudioEvents publishes it; it decides nothing.
function Mode.PlaceRules(match: any): { [string]: any }
	local reserved: { Vector3 } = {}
	for _, team in match.TeamOrder do
		table.insert(reserved, team.Data.SpawnCell)
	end
	return { Reserved = reserved }
end

function Mode.CanBreak(match: any, player: Participant, record: any): boolean
	if record.Type == "Bed" then
		if record.Team == match:GetTeamName(player) then
			match:Title(player, "", "You can't break your own bed!", Kit.Red, 1.2)
			return false
		end
		return true
	end
	return record.Placed
end

--[[
	A melee hit's damage, through CombatService's hook, which replaces its default: so the default
	is computed here with CombatService's exact expression. Upgrades on: Keen Blades adds to a sword
	of the attacker's team, then the victim team's Team Plating multiplies it by (1 - Plating). The
	crit and the armour come after, in CombatService. Off, or under Studio's control, it is the
	default: the build before it.
]]
function Mode.MeleeDamage(
	match: any,
	attacker: Participant,
	victim: Participant,
	itemId: string?
): number?
	local item = if itemId then (Items :: any)[itemId] else nil
	local damage: number = if item and item.Damage then item.Damage else Config.FistDamage
	if not upgradesOn() then
		return damage -- exactly CombatService's default: Wave 1's numbers
	end
	local attackerTeam = match:GetTeam(attacker)
	if attackerTeam and item and item.Kind == "Sword" then
		damage += swordBonus(attackerTeam)
	end
	local victimTeam = match:GetTeam(victim)
	if victimTeam then
		damage *= 1 - plating(victimTeam)
	end
	return damage
end

local function destroyBed(match: any, team: any, breaker: Participant?)
	if not team.Data.BedAlive then
		return
	end
	team.Data.BedAlive = false
	local toRemove = {}
	VoxelService.ForEachInArena(match.Arena.Id, function(record)
		if record.Type == "Bed" and record.Team == team.Name then
			table.insert(toRemove, record.Key)
		end
	end)
	for _, key in toRemove do
		VoxelService.Remove(key)
	end
	for _, player in match.Players do
		if match:GetTeamName(player) == team.Name then
			match:Title(player, "BED DESTROYED!", "You will no longer respawn!", Kit.Red, 3)
		elseif breaker then
			match:Title(
				player,
				"BED DESTROYED!",
				string.format(
					"%s's bed was destroyed by %s!",
					team.Name,
					Participant.DisplayName(breaker)
				),
				team.Color,
				2.5
			)
		end
	end
	if breaker then
		local ps = match:GetState(breaker)
		if ps then
			ps.Data.BedsBroken = (ps.Data.BedsBroken or 0) + 1
		end
		match:Notice(
			string.format(
				Config.Meta.MatchHud.Copy.BedBroken,
				team.Name,
				Participant.DisplayName(breaker)
			),
			"Bed",
			breaker
		)
	end
	MatchEvents.Fire("BedDestroyed", { match = match, team = team.Name, breaker = breaker })
	-- Teammates who are dead right now (waiting to respawn) are out.
	for _, member in team.Members do
		local ps = match:GetState(member)
		if ps and ps.InMatch and not ps.Eliminated and not ps.Alive then
			match:Eliminate(member, "ELIMINATED", "Your bed was destroyed.")
		end
	end
	match:CheckWin()
end

function Mode.OnBlockBroken(match: any, player: Participant, record: any)
	if record.Type == "Bed" and record.Team then
		local team = match.Teams[record.Team]
		if team then
			-- Removes both halves; VoxelService's own removal is then a no-op.
			destroyBed(match, team, player)
		end
	end
end

-- Config.Loop.Tiers: at most one step a tick, each once and in order. Every Diamond and Emerald
-- generator (the diagonals' and the middle's) takes the step's interval, everyone in the match is
-- told, and the bus hears it.
local function tickTiers(match: any)
	local i = nextTier(match)
	local step = Config.Loop.Tiers.Steps[i]
	if not step or os.clock() - match.StartedAt < tierAt(match, i) then
		return
	end
	match.Data.TiersDone = i
	for _, gen in match.Data.Generators do
		if gen.Resource == "Diamond" then
			gen.Interval = step.Diamond
		elseif gen.Resource == "Emerald" then
			gen.Interval = step.Emerald
		end
	end
	match:Title(nil, step.Title, step.Sub, Kit.Aqua, Config.Loop.Tiers.TitleSeconds)
	MatchEvents.Fire(
		"GeneratorTier",
		{ match = match, step = i, diamond = step.Diamond, emerald = step.Emerald }
	)
end

function Mode.Tick(match: any, dt: number)
	tickGenerators(match, dt)
	if tiersOn() then
		tickTiers(match)
	end
	if not match.Data.SuddenDeath and os.clock() - match.StartedAt >= SUDDEN_DEATH_AT then
		match.Data.SuddenDeath = true
		match:Title(nil, "SUDDEN DEATH", "All beds have been destroyed!", Kit.Red, 3)
		for _, team in match.TeamOrder do
			destroyBed(match, team, nil)
		end
	end
end

function Mode.OnDeath(match: any, player: Participant, killer: Participant?)
	local team = match:GetTeam(player)
	local final = not (team and team.Data.BedAlive)

	-- Hypixel rule: the killer loots your resources; otherwise they're lost.
	for _, currency in CURRENCY_ORDER do
		local amount = Participant.GetAttribute(player, currency)
		if killer and killer ~= player and typeof(amount) == "number" and amount > 0 then
			local cur = Participant.GetAttribute(killer, currency)
			Participant.SetAttribute(
				killer,
				currency,
				(if typeof(cur) == "number" then cur else 0) + amount
			)
		end
		Participant.SetAttribute(player, currency, 0)
	end

	local suffix = if final then " FINAL KILL!" else ""
	if killer and killer ~= player then
		match:AddKill(killer, final, player)
		match:Notice(
			CosmeticService.KillLine(killer, player) .. suffix,
			if final then "FinalKill" else "Kill",
			killer
		)
	else
		match:Notice(Participant.DisplayName(player) .. " died." .. suffix, "Kill")
	end

	-- Pickaxes drop a tier on death, like Hypixel (swords reset to wood).
	local ps = match:GetState(player)
	if ps and ps.Data.Pickaxe then
		local i = table.find(PICKAXES, ps.Data.Pickaxe) or 1
		if i > 1 then
			ps.Data.Pickaxe = PICKAXES[i - 1]
		end
	end

	if final then
		match:Eliminate(player, "ELIMINATED", "Your bed was destroyed.")
		return
	end
	match:Title(
		player,
		"YOU DIED!",
		string.format("You will respawn in %d seconds!", RESPAWN_TIME),
		Kit.Red,
		RESPAWN_TIME - 0.5
	)
	task.delay(RESPAWN_TIME, function()
		local state = match:GetState(player)
		if
			match.State == "Playing"
			and state
			and state.InMatch
			and not state.Eliminated
			and not state.Alive
		then
			Mode.Respawn(match, player)
		end
	end)
end

function Mode.OnTimeout(match: any)
	-- Most players still in the game wins; ties are a draw.
	local best, bestCount, tied = nil, 0, false
	for _, team in match:RemainingTeams() do
		local n = 0
		for _, m in team.Members do
			local ps = match:GetState(m)
			if ps and ps.InMatch and not ps.Eliminated then
				n += 1
			end
		end
		if n > bestCount then
			best, bestCount, tied = team, n, false
		elseif n == bestCount then
			tied = true
		end
	end
	if best and not tied then
		match:End(best.Members, best.Name .. " wins on time!")
	else
		match:End({}, "Time's up!")
	end
end

-- ─── Shop ──────────────────────────────────────────────────────────────────

-- A team upgrade (an ExtraCatalog entry): once per team, and a row's Requires first. Never yields.
local function canBuyTeamUpgrade(match: any, player: Participant, entry: any): (boolean, string?)
	if not upgradesOn() then
		return false, nil
	end
	local team = match:GetTeam(player)
	local row = findUpgrade(entry.TeamUpgrade)
	if not team or not row then
		return false, nil
	end
	local copy = Config.Loop.Upgrades.Copy
	local owned = team.Data.Upgrades
	if owned and owned[row.Id] then
		return false, string.format(copy.Owned, row.Name)
	end
	if row.Requires and not (owned and owned[row.Requires]) then
		local first = findUpgrade(row.Requires)
		return false, string.format(copy.NeedsFirst, if first then first.Name else row.Requires)
	end
	return true
end

-- The team's upgrade is bought: it is the team's, Forge Boost speeds the team's own generators,
-- and the team is told who bought it. ShopService has already taken the Diamonds. Never yields.
local function grantTeamUpgrade(match: any, player: Participant, entry: any)
	local team = match:GetTeam(player)
	local row = findUpgrade(entry.TeamUpgrade)
	if not team or not row then
		return
	end
	team.Data.Upgrades = team.Data.Upgrades or {}
	team.Data.Upgrades[row.Id] = true
	if row.Effect == "Forge" then
		for _, gen in match.Data.Generators do
			if gen.Team == team.Name and table.find(row.Resources or {}, gen.Resource) then
				gen.Interval = GENERATORS[gen.Resource].Interval / row.Value
			end
		end
	end
	local copy = Config.Loop.Upgrades.Copy
	match:Title(
		team.Members,
		string.format(copy.Bought, Participant.DisplayName(player), row.Name),
		row.Blurb,
		team.Color,
		copy.Seconds
	)
	MatchEvents.Fire(
		"TeamUpgrade",
		{ match = match, team = team.Name, upgrade = row.Id, buyer = player }
	)
end

function Mode.CanBuy(match: any, player: Participant, entry: any): (boolean, string?)
	-- Bots never buy a team upgrade or TNT in this wave (contract 3.6).
	if
		Participant.IsBot(player)
		and (entry.TeamUpgrade ~= nil or entry.Id == Config.Explosives.Shop.Id)
	then
		return false, nil
	end
	if entry.TeamUpgrade ~= nil and match.Mode.Id == Mode.Id then
		return canBuyTeamUpgrade(match, player, entry)
	end
	local ps = match:GetState(player)
	if entry.Armor then
		local current = ARMOR_LEVELS[ps.Data.Armor or ""] or 0
		if ARMOR_LEVELS[entry.Armor] <= current then
			return false, "You already have this armor or better!"
		end
	elseif entry.Item == "Shears" and ps.Data.Shears then
		return false, "You already own shears!"
	elseif entry.Item == "IronAxe" and ps.Data.Axe then
		return false, "You already own an axe!"
	elseif table.find(PICKAXES, entry.Item) then
		local have = table.find(PICKAXES, ps.Data.Pickaxe or "") or 0
		if (table.find(PICKAXES, entry.Item) :: number) <= have then
			return false, "You already have this pickaxe or better!"
		end
	end
	-- Swords and pickaxe upgrades replace a slot; everything else needs room.
	local replacesSlot = entry.Category == "Melee"
		or (table.find(PICKAXES, entry.Item) ~= nil and ps.Data.Pickaxe ~= nil)
	if
		entry.Item
		and not replacesSlot
		and not InventoryService.CanFit(player, entry.Item, entry.Amount or 1)
	then
		return false, "Your hotbar is full!"
	end
	return true
end

function Mode.GrantPurchase(match: any, player: Participant, entry: any)
	if entry.TeamUpgrade ~= nil and match.Mode.Id == Mode.Id then
		grantTeamUpgrade(match, player, entry)
		return
	end
	local ps = match:GetState(player)
	if entry.Armor then
		ps.Data.Armor = entry.Armor
		Participant.SetAttribute(player, "Armor", ARMOR_LEVELS[entry.Armor])
	elseif entry.Category == "Melee" then
		InventoryService.ReplaceKind(player, "Sword", entry.Item)
	elseif entry.Item == "Shears" then
		ps.Data.Shears = true
		InventoryService.Give(player, "Shears", 1)
	elseif entry.Item == "IronAxe" then
		ps.Data.Axe = true
		InventoryService.Give(player, "IronAxe", 1)
	elseif table.find(PICKAXES, entry.Item) then
		for _, id in PICKAXES do
			InventoryService.RemoveItem(player, id)
		end
		ps.Data.Pickaxe = entry.Item
		InventoryService.Give(player, entry.Item, 1)
	else
		InventoryService.Give(player, entry.Item, entry.Amount or 1)
	end
end

-- ─── Scoreboard ────────────────────────────────────────────────────────────

function Mode.Scoreboard(match: any, player: Participant): (string, { string })
	local lines = { "" }
	local elapsed = os.clock() - (match.StartedAt or os.clock())
	if not match.Data.SuddenDeath and tiersOn() then
		-- Config.Loop.Tiers: the next tier step, then sudden death, in the same line.
		local name, at = nextEvent(match)
		table.insert(
			lines,
			string.format(Config.Loop.Tiers.Line, name)
				.. Kit.Colored(MatchService.FormatTime(at - elapsed), Kit.Green)
		)
	elseif not match.Data.SuddenDeath then
		table.insert(
			lines,
			"Sudden Death in "
				.. Kit.Colored(MatchService.FormatTime(SUDDEN_DEATH_AT - elapsed), Kit.Green)
		)
	else
		table.insert(
			lines,
			"Game Ends in " .. Kit.Colored(MatchService.FormatTime(match:TimeLeft()), Kit.Green)
		)
	end
	table.insert(lines, "")
	local myTeam = match:GetTeamName(player)
	for _, team in match.TeamOrder do
		local alive = 0
		for _, m in team.Members do
			local ps = match:GetState(m)
			if ps and ps.InMatch and not ps.Eliminated then
				alive += 1
			end
		end
		local status
		if team.Data.BedAlive then
			status = Kit.Colored("✔", Kit.Green)
		elseif alive > 0 then
			status = Kit.Colored(tostring(alive), Kit.Yellow)
		else
			status = Kit.Colored("✘", Kit.Red)
		end
		local you = if team.Name == myTeam then Kit.Colored(" YOU", Kit.Gray) else ""
		table.insert(
			lines,
			string.format(
				"%s %s: %s%s",
				Kit.Colored(team.Name:sub(1, 1), team.Color),
				team.Name,
				status,
				you
			)
		)
	end
	local ps = match:GetState(player)
	table.insert(lines, "")
	table.insert(lines, "Kills: " .. Kit.Colored(tostring(ps.Kills), Kit.Green))
	table.insert(lines, "Final Kills: " .. Kit.Colored(tostring(ps.FinalKills), Kit.Green))
	table.insert(
		lines,
		"Beds Broken: " .. Kit.Colored(tostring(ps.Data.BedsBroken or 0), Kit.Green)
	)
	return "BED WARS", lines
end

-- A check's control (LoopHarness C171): "Upgrades" on takes the Upgrades rows out of ExtraCatalog
-- and leaves every hit and generator as the build before it; "Tiers" on stops the tier steps and
-- puts the scoreboard back.
function Mode._Break(name: string, on: boolean)
	assert(Config.IsStudio, "BedWars._Break is Studio only")
	broken[name] = if on then true else nil
end

return Mode
