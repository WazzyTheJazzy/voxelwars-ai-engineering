--!strict
--[[
	Duels
	=====
	1v1 sword fight with a fixed kit on a walled platform. First death loses.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Server = script.Parent.Parent
local Kit = require(Server:WaitForChild("Kit"))
local Services = Server:WaitForChild("Services")
local InventoryService = require(Services:WaitForChild("InventoryService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local Participant = require(Server:WaitForChild("Participant"))

type Participant = Participant.Participant

local TUNING = Config.Modes.Duels
local GRACE = TUNING.Grace

local Mode = {}
Mode.Id = "Duels"
Mode.DisplayName = "Duels"
Mode.Description = "Classic 1v1. Iron sword, iron armor, golden apples."
Mode.Color = Color3.fromRGB(255, 170, 0)
Mode.MinPlayers = TUNING.MinPlayers
Mode.MaxPlayers = TUNING.MaxPlayers
Mode.Duration = TUNING.Duration
Mode.AllowBuilding = false

function Mode.Build(match: any)
	match:AssignTeams(1, 2)
	-- Checkered floor
	match:Fill(Vector3.new(-12, 0, -7), Vector3.new(12, 0, 7), function(c: Vector3)
		return if (c.X + c.Z) % 2 == 0 then "Quartz" else "Stone"
	end)
	match:Fill(Vector3.new(-12, -1, -7), Vector3.new(12, -1, 7), "Bedrock")
	-- Invisible walls keep the fight on the platform
	match:Fill(Vector3.new(-13, 1, -8), Vector3.new(13, 5, -8), "Barrier")
	match:Fill(Vector3.new(-13, 1, 8), Vector3.new(13, 5, 8), "Barrier")
	match:Fill(Vector3.new(-13, 1, -7), Vector3.new(-13, 5, 7), "Barrier")
	match:Fill(Vector3.new(13, 1, -7), Vector3.new(13, 5, 7), "Barrier")
	-- Corner pillars for looks
	for _, c in
		{
			Vector3.new(-12, 0, -7),
			Vector3.new(12, 0, -7),
			Vector3.new(-12, 0, 7),
			Vector3.new(12, 0, 7),
		}
	do
		match:Fill(Vector3.new(c.X, 1, c.Z), Vector3.new(c.X, 3, c.Z), "Brick")
	end

	local spots = { Vector3.new(-9, 0, 0), Vector3.new(9, 0, 0) }
	for i, team in match.TeamOrder do
		local s = spots[i]
		team.Data.Spawn = match:StandOn(s.X, 0, s.Z, Vector3.zero)
	end
end

function Mode.Respawn(match: any, player: Participant)
	local team = match:GetTeam(player)
	if not team then
		return
	end
	match:SpawnPlayer(player, team.Data.Spawn, function(p)
		InventoryService.Give(p, "IronSword", 1)
		InventoryService.Give(p, "GoldenApple", TUNING.GoldenApples)
		Participant.SetAttribute(p, "Armor", TUNING.Armor)
	end)
end

function Mode.Start(match: any)
	match:Title(nil, "DUEL", string.format("Fight starts in %d...", GRACE), Mode.Color, GRACE - 0.3)
	task.delay(GRACE, function()
		if match.State == "Playing" then
			match:Title(nil, "FIGHT!", "", Kit.Red, 1)
		end
	end)
end

function Mode.CanDamage(match: any, attacker: Participant, victim: Participant): boolean
	return os.clock() - match.StartedAt >= GRACE
		and match:GetTeamName(attacker) ~= match:GetTeamName(victim)
end

function Mode.OnTimeout(match: any)
	-- Higher health wins on time.
	local best, bestHp, tied = nil, -1, false
	for _, p in match:Remaining() do
		local hum = Participant.Humanoid(p)
		local hp = if hum then hum.Health else 0
		if hp > bestHp then
			best, bestHp, tied = p, hp, false
		elseif hp == bestHp then
			tied = true
		end
	end
	if best and not tied then
		match:End({ best }, Participant.DisplayName(best) .. " wins on health!")
	else
		match:End({}, "Time's up!")
	end
end

function Mode.Scoreboard(match: any, _player: Participant): (string, { string })
	local lines = {
		"",
		"Time Left: " .. Kit.Colored(MatchService.FormatTime(match:TimeLeft()), Kit.Green),
		"",
	}
	for _, p in match.Players do
		local hum = Participant.Humanoid(p)
		local hp = if hum and match:IsAlive(p) then math.ceil(hum.Health) else 0
		local team = match:GetTeam(p)
		local name = Kit.Colored(Participant.DisplayName(p), if team then team.Color else Kit.Gray)
		table.insert(
			lines,
			string.format(
				"%s: %s",
				name,
				Kit.Colored(hp .. " HP", if hp > 40 then Kit.Green else Kit.Red)
			)
		)
	end
	return "DUELS", lines
end

return Mode
