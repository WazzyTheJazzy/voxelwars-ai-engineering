--!strict
--[[
	Murder Mystery
	==============
	One Murderer, one Detective, everyone else Innocent. Roles are secret.
	The Murderer gets a one-hit knife after a short delay. The Detective has
	a bow (hitscan, one-shot). Innocents collect gold; 10 gold buys a bow.
	Shoot an innocent and you die too. If the bow holder dies, the bow drops
	for an innocent to grab.

	Murderer wins when every non-murderer is dead. Innocents win if the
	murderer dies or time runs out.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Server = script.Parent.Parent
local Kit = require(Server:WaitForChild("Kit"))
local Services = Server:WaitForChild("Services")
local InventoryService = require(Services:WaitForChild("InventoryService"))
local CombatService = require(Services:WaitForChild("CombatService"))
local CharacterService = require(Services:WaitForChild("CharacterService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local Participant = require(Server:WaitForChild("Participant"))

type Participant = Participant.Participant

local TUNING = Config.Modes.MurderMystery
local KNIFE_DELAY = TUNING.KnifeDelay
local GOLD_INTERVAL = TUNING.GoldInterval
local MAX_GOLD_ON_MAP = TUNING.MaxGoldOnMap
local GOLD_FOR_BOW = TUNING.GoldForBow
local SIZE = TUNING.Size
local PICKUP_RANGE = TUNING.PickupRange

local ROLE_COLORS: { [string]: Color3 } = {
	Murderer = Color3.fromRGB(255, 85, 85),
	Detective = Color3.fromRGB(85, 140, 255),
	Innocent = Color3.fromRGB(85, 255, 85),
}

local Mode = {}
Mode.Id = "MurderMystery"
Mode.DisplayName = "Murder Mystery"
Mode.Description = "Find the murderer before they find you."
Mode.Color = Color3.fromRGB(170, 0, 0)
Mode.MinPlayers = TUNING.MinPlayers
Mode.MaxPlayers = TUNING.MaxPlayers
Mode.Duration = TUNING.Duration
Mode.AllowBuilding = false
Mode.NoKnockback = true
Mode.HideTeams = true
Mode.HideKiller = true -- roles are secret, so no cue may show who made a kill

local function role(match: any, player: Participant): string
	local ps = match:GetState(player)
	return if ps and ps.Data.Role then ps.Data.Role else "Innocent"
end

-- Players and bots: a touching part's character resolves through Participant.
local function playerFromHit(hit: BasePart): Participant?
	return Participant.FromCharacter(hit:FindFirstAncestorOfClass("Model"))
end

-- ─── Map ───────────────────────────────────────────────────────────────────

function Mode.Build(match: any)
	match.Data.Gold = {}
	match.Data.GoldTimer = 0
	match.Data.FloorCells = {}

	-- Floor and outer walls
	match:Fill(Vector3.new(-SIZE, 0, -SIZE), Vector3.new(SIZE, 0, SIZE), function(c: Vector3)
		return if (c.X // 3 + c.Z // 3) % 2 == 0 then "Planks" else "Wood"
	end)
	match:Fill(Vector3.new(-SIZE - 1, 0, -SIZE - 1), Vector3.new(SIZE + 1, 4, -SIZE - 1), "Brick")
	match:Fill(Vector3.new(-SIZE - 1, 0, SIZE + 1), Vector3.new(SIZE + 1, 4, SIZE + 1), "Brick")
	match:Fill(Vector3.new(-SIZE - 1, 0, -SIZE), Vector3.new(-SIZE - 1, 4, SIZE), "Brick")
	match:Fill(Vector3.new(SIZE + 1, 0, -SIZE), Vector3.new(SIZE + 1, 4, SIZE), "Brick")

	-- Interior walls with doorways: a 3x3 grid of rooms
	for _, wx in { -5, 5 } do
		match:Fill(Vector3.new(wx, 1, -SIZE), Vector3.new(wx, 3, SIZE), function(c: Vector3)
			local z = c.Z
			if math.abs(z - 10) <= 1 or math.abs(z) <= 1 or math.abs(z + 10) <= 1 then
				return nil -- doorways
			end
			return "Quartz"
		end)
	end
	for _, wz in { -5, 5 } do
		match:Fill(Vector3.new(-SIZE, 1, wz), Vector3.new(SIZE, 3, wz), function(c: Vector3)
			local x = c.X
			if math.abs(x - 10) <= 1 or math.abs(x) <= 1 or math.abs(x + 10) <= 1 then
				return nil
			end
			if match:GetBlock(c.X, c.Y, c.Z) then
				return nil
			end
			return "Quartz"
		end)
	end

	-- Furniture: tables and bookshelves for cover
	for _, t in
		{
			Vector3.new(-10, 0, -10),
			Vector3.new(10, 0, 10),
			Vector3.new(-10, 0, 10),
			Vector3.new(10, 0, -10),
			Vector3.new(0, 0, 0),
		}
	do
		match:SetBlock(t.X, 1, t.Z, "Log")
		match:SetBlock(t.X + 1, 1, t.Z, "Log")
	end
	match:Fill(Vector3.new(-14, 1, -2), Vector3.new(-14, 2, 2), "Planks")
	match:Fill(Vector3.new(14, 1, -2), Vector3.new(14, 2, 2), "Planks")

	-- Open floor cells (for spawns and gold)
	for x = -SIZE + 1, SIZE - 1 do
		for z = -SIZE + 1, SIZE - 1 do
			if not match:GetBlock(x, 1, z) and not match:GetBlock(x, 2, z) then
				table.insert(match.Data.FloorCells, Vector3.new(x, 0, z))
			end
		end
	end
end

-- ─── Roles ─────────────────────────────────────────────────────────────────

function Mode.Setup(match: any)
	-- Studio harness only: MatchService merges ForcedRoles in Studio, never live.
	local forced: { [any]: string } = match.Data.ForcedRoles or {}
	local needMurderer = #match.Players > 1
	local needDetective = true
	local list = {}
	for _, p in match.Players do
		local r = forced[p]
		local ps = match:GetState(p)
		if ps and (r == "Murderer" or r == "Detective" or r == "Innocent") then
			ps.Data.Role = r
			ps.Data.Gold = 0
			if r == "Murderer" then
				needMurderer = false
			elseif r == "Detective" then
				needDetective = false
			end
		else
			table.insert(list, p)
		end
	end
	for i = #list, 2, -1 do
		local j = math.random(1, i)
		list[i], list[j] = list[j], list[i]
	end
	for _, p in list do
		-- One murderer and one detective; a solo Studio test gets the detective (bow).
		local r = "Innocent"
		if needMurderer then
			r = "Murderer"
			needMurderer = false
		elseif needDetective then
			r = "Detective"
			needDetective = false
		end
		local ps = match:GetState(p)
		if ps then
			ps.Data.Role = r
			ps.Data.Gold = 0
		end
	end
end

local function randomFloorCFrame(match: any): CFrame
	local cells = match.Data.FloorCells
	local c = cells[math.random(1, #cells)]
	return match:StandOn(c.X, 0, c.Z)
end

function Mode.Respawn(match: any, player: Participant)
	match:SpawnPlayer(player, randomFloorCFrame(match), function(p)
		if role(match, p) == "Detective" then
			InventoryService.Give(p, "Gun", 1)
		end
	end)
end

function Mode.Start(match: any)
	for _, p in match.Players do
		local r = role(match, p)
		local sub = if r == "Murderer"
			then string.format("Kill everyone. You get your knife in %d seconds.", KNIFE_DELAY)
			elseif r == "Detective" then "Find and shoot the murderer. Don't hit innocents!"
			else string.format("Survive. Collect %d gold for a bow.", GOLD_FOR_BOW)
		match:Title(p, string.upper(r), sub, ROLE_COLORS[r], 4)
	end
	task.delay(KNIFE_DELAY, function()
		if match.State ~= "Playing" then
			return
		end
		for _, p in match.Players do
			if role(match, p) == "Murderer" and match:IsAlive(p) then
				InventoryService.Give(p, "Knife", 1)
				match:Title(p, "", "You have your knife.", ROLE_COLORS.Murderer, 1.5)
			end
		end
		match:Notice("The murderer has received their knife!")
	end)
end

-- ─── Pickups (gold and dropped bow) ────────────────────────────────────────

local function makePickup(
	match: any,
	name: string,
	pos: Vector3,
	color: Color3,
	size: Vector3,
	onTouch: (Participant) -> boolean
): BasePart
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Size = size
	part.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.random() * math.pi, 0)
	local used = false
	part.Touched:Connect(function(hit)
		if used or match.State ~= "Playing" then
			return
		end
		local p = playerFromHit(hit)
		if not p or not match:IsAlive(p) then
			return
		end
		local root = CharacterService.GetRoot(p)
		if not root or (root.Position - part.Position).Magnitude > PICKUP_RANGE then
			return
		end
		if onTouch(p) then
			used = true
			part:Destroy()
		end
	end)
	match:AddProp(part)
	return part
end

local function giveBow(match: any, p: Participant)
	if InventoryService.Count(p, "Gun") == 0 then
		InventoryService.Give(p, "Gun", 1)
		match:Title(p, "", "You got a bow! Shoot the murderer.", ROLE_COLORS.Detective, 2)
	end
end

local function spawnGold(match: any)
	local count = 0
	for part in match.Data.Gold do
		if part.Parent then
			count += 1
		else
			match.Data.Gold[part] = nil
		end
	end
	if count >= MAX_GOLD_ON_MAP then
		return
	end
	local cf = randomFloorCFrame(match)
	local pos = cf.Position - Vector3.new(0, 2, 0)
	local part = makePickup(
		match,
		"GoldPickup",
		pos,
		Color3.fromRGB(255, 200, 40),
		Vector3.new(1, 0.5, 1.6),
		function(p)
			local ps = match:GetState(p)
			if not ps then
				return false
			end
			ps.Data.Gold = (ps.Data.Gold or 0) + 1
			ps.Data.GoldTotal = (ps.Data.GoldTotal or 0) + 1
			MatchEvents.Fire(
				"GoldCollected",
				{ match = match, actor = p, total = ps.Data.GoldTotal }
			)
			if role(match, p) ~= "Murderer" and ps.Data.Gold >= GOLD_FOR_BOW then
				ps.Data.Gold -= GOLD_FOR_BOW
				giveBow(match, p)
			end
			return true
		end
	)
	match.Data.Gold[part] = true
end

local function dropBow(match: any, pos: Vector3)
	match:Notice("The bow has been dropped! Find it.")
	makePickup(
		match,
		"BowPickup",
		pos,
		ROLE_COLORS.Detective,
		Vector3.new(0.6, 1.4, 2.4),
		function(p)
			if role(match, p) == "Murderer" or InventoryService.Count(p, "Gun") > 0 then
				return false
			end
			giveBow(match, p)
			return true
		end
	)
end

function Mode.Tick(match: any, dt: number)
	match.Data.GoldTimer += dt
	if match.Data.GoldTimer >= GOLD_INTERVAL then
		match.Data.GoldTimer = 0
		spawnGold(match)
	end
end

-- ─── Combat rules ──────────────────────────────────────────────────────────

function Mode.CanDamage(match: any, attacker: Participant, victim: Participant): boolean
	return attacker ~= victim and role(match, attacker) == "Murderer"
end

function Mode.MeleeDamage(
	match: any,
	attacker: Participant,
	_victim: Participant,
	itemId: string?
): number?
	if role(match, attacker) == "Murderer" and itemId == "Knife" then
		return TUNING.KnifeDamage
	end
	return nil
end

function Mode.OnShot(match: any, shooter: Participant, victim: Participant)
	CombatService.Damage(victim, TUNING.BowDamage, shooter, true, "shot", "Gun")
	if role(match, victim) ~= "Murderer" then
		-- Friendly fire: the shooter pays with their life too.
		match:Title(shooter, "WRONG TARGET!", "You shot an innocent.", ROLE_COLORS.Murderer, 2)
		task.defer(function()
			CharacterService.Kill(shooter)
		end)
	end
end

function Mode.OnDeath(match: any, player: Participant, killer: Participant?)
	local r = role(match, player)
	if killer and killer ~= player then
		match:AddKill(killer, true, player)
	end
	if InventoryService.Count(player, "Gun") > 0 and r ~= "Murderer" then
		local root = CharacterService.GetRoot(player)
		if root then
			dropBow(match, root.Position - Vector3.new(0, 1.5, 0))
		end
	end
	if r == "Detective" then
		match:Notice("The Detective has been killed!")
	end
	local article = if r == "Murderer" then "the" else "an"
	match:Eliminate(player, "YOU DIED!", string.format("You were %s %s.", article, r))
end

-- A bow holder who quits drops the bow where they stood, as on death.
function Mode.OnLeave(match: any, player: Participant)
	if role(match, player) ~= "Murderer" and InventoryService.Count(player, "Gun") > 0 then
		local root = CharacterService.GetRoot(player)
		if root then
			dropBow(match, root.Position - Vector3.new(0, 1.5, 0))
		end
	end
end

local function innocentsWin(match: any, headline: string)
	local winners = {}
	for _, p in match.Players do
		if role(match, p) ~= "Murderer" then
			table.insert(winners, p)
		end
	end
	match:End(winners, headline)
end

function Mode.CheckWin(match: any)
	if match.State ~= "Playing" then
		return
	end
	local murdererAlive, othersAlive = false, 0
	for _, p in match:Remaining() do
		if role(match, p) == "Murderer" then
			murdererAlive = true
		else
			othersAlive += 1
		end
	end
	local hasMurderer = false
	for _, p in match.Players do
		if role(match, p) == "Murderer" then
			hasMurderer = true
		end
	end
	if hasMurderer and not murdererAlive then
		innocentsWin(match, "The murderer has been stopped!")
	elseif murdererAlive and othersAlive == 0 then
		local murderers = {}
		for _, p in match.Players do
			if role(match, p) == "Murderer" then
				table.insert(murderers, p)
			end
		end
		match:End(murderers, "The murderer killed everyone!")
	elseif not hasMurderer and othersAlive == 0 then
		match:End({}, "Everyone died.")
	end
end

function Mode.OnTimeout(match: any)
	innocentsWin(match, "Time's up! The innocents survived.")
end

-- ─── Scoreboard ────────────────────────────────────────────────────────────

function Mode.Scoreboard(match: any, player: Participant): (string, { string })
	local r = role(match, player)
	local innocents, detectiveAlive = 0, false
	for _, p in match:Remaining() do
		local pr = role(match, p)
		if pr ~= "Murderer" then
			innocents += 1
		end
		if pr == "Detective" then
			detectiveAlive = true
		end
	end
	local ps = match:GetState(player)
	local lines = {
		"",
		"Role: " .. Kit.Colored(r, ROLE_COLORS[r]),
		"",
		"Innocents Left: " .. Kit.Colored(tostring(innocents), Kit.Green),
		"Time Left: " .. Kit.Colored(MatchService.FormatTime(match:TimeLeft()), Kit.Green),
		"",
		"Detective: " .. (if detectiveAlive
			then Kit.Colored("Alive", Kit.Green)
			else Kit.Colored("Bow Dropped", Kit.Red)),
	}
	if r ~= "Murderer" then
		table.insert(
			lines,
			"Gold: "
				.. Kit.Colored(string.format("%d/%d", ps.Data.Gold or 0, GOLD_FOR_BOW), Kit.Gold)
		)
	else
		table.insert(lines, "Kills: " .. Kit.Colored(tostring(ps.Kills), Kit.Red))
	end
	return "MURDER MYSTERY", lines
end

return Mode
