--!strict
--[[
	TNT Run
	=======
	The floor vanishes under your feet. Three layers; keep moving and be the
	last one above the void. No PvP.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))

local Server = script.Parent.Parent
local Kit = require(Server:WaitForChild("Kit"))
local Services = Server:WaitForChild("Services")
local VoxelService = require(Services:WaitForChild("VoxelService"))
local CharacterService = require(Services:WaitForChild("CharacterService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local Participant = require(Server:WaitForChild("Participant"))

type Participant = Participant.Participant

local TUNING = Config.Modes.TNTRun
local GRACE = TUNING.Grace
local DROP_DELAY = TUNING.DropDelay
local SIZE = TUNING.Size -- floor spans -SIZE..SIZE
local LAYERS =
	{ { Y = 0, Block = "Sand" }, { Y = -6, Block = "Gravel" }, { Y = -12, Block = "Sand" } }
local FOOTPRINT = {
	Vector3.zero,
	Vector3.new(0.8, 0, 0.8),
	Vector3.new(-0.8, 0, 0.8),
	Vector3.new(0.8, 0, -0.8),
	Vector3.new(-0.8, 0, -0.8),
}

local Mode = {}
Mode.Id = "TNTRun"
Mode.DisplayName = "TNT Run"
Mode.Description = "Blocks vanish where you step. Don't stop running."
Mode.Color = Color3.fromRGB(255, 85, 85)
Mode.MinPlayers = TUNING.MinPlayers
Mode.MaxPlayers = TUNING.MaxPlayers
Mode.Duration = TUNING.Duration
Mode.AllowBuilding = false
Mode.NoKnockback = true

function Mode.Build(match: any)
	match.Data.Pending = {}
	for _, layer in LAYERS do
		match:Fill(
			Vector3.new(-SIZE, layer.Y, -SIZE),
			Vector3.new(SIZE, layer.Y, SIZE),
			layer.Block
		)
	end
	-- Waist-high barrier ring so nobody walks off the top layer by accident
	for _, layer in LAYERS do
		match:Fill(
			Vector3.new(-SIZE - 1, layer.Y + 1, -SIZE - 1),
			Vector3.new(SIZE + 1, layer.Y + 2, -SIZE - 1),
			"Barrier"
		)
		match:Fill(
			Vector3.new(-SIZE - 1, layer.Y + 1, SIZE + 1),
			Vector3.new(SIZE + 1, layer.Y + 2, SIZE + 1),
			"Barrier"
		)
		match:Fill(
			Vector3.new(-SIZE - 1, layer.Y + 1, -SIZE),
			Vector3.new(-SIZE - 1, layer.Y + 2, SIZE),
			"Barrier"
		)
		match:Fill(
			Vector3.new(SIZE + 1, layer.Y + 1, -SIZE),
			Vector3.new(SIZE + 1, layer.Y + 2, SIZE),
			"Barrier"
		)
	end
end

function Mode.Respawn(match: any, player: Participant)
	local x, z = math.random(-SIZE + 2, SIZE - 2), math.random(-SIZE + 2, SIZE - 2)
	match:SpawnPlayer(player, match:StandOn(x, 0, z, Vector3.zero))
end

function Mode.Start(match: any)
	local subtitle = string.format("The floor starts falling in %d seconds. Keep moving!", GRACE)
	match:Title(nil, "TNT RUN", subtitle, Mode.Color, GRACE - 0.2)
end

function Mode.CanDamage(): boolean
	return false
end

function Mode.Tick(match: any)
	local now = os.clock()
	if now - match.StartedAt < GRACE then
		return
	end
	local pending = match.Data.Pending
	for _, player in match.Players do
		if match:IsAlive(player) then
			local root = CharacterService.GetRoot(player)
			local feetY = CharacterRig.FeetY(Participant.Character(player))
			if root and feetY then
				for _, off in FOOTPRINT do
					local cell = Grid.ToCell(
						Vector3.new(root.Position.X + off.X, feetY - 0.4, root.Position.Z + off.Z)
					)
					local record = VoxelService.Get(cell)
					if
						record
						and record.ArenaId == match.Arena.Id
						and record.Type ~= "Barrier"
						and not pending[record.Key]
					then
						pending[record.Key] = now + DROP_DELAY
						record.Part.Color = record.Part.Color:Lerp(Color3.fromRGB(220, 60, 40), 0.5)
					end
				end
			end
		end
	end
	for key, at in pending do
		if now >= at then
			pending[key] = nil
			VoxelService.Remove(key)
		end
	end
end

function Mode.OnDeath(match: any, player: Participant)
	match:Notice(Participant.DisplayName(player) .. " fell into the void!")
	match:Eliminate(player, "YOU FELL!", "Better luck next round.")
end

function Mode.OnTimeout(match: any)
	match:End(match:Remaining(), "Time's up! Survivors share the win.")
end

function Mode.Scoreboard(match: any, _player: Participant): (string, { string })
	return "TNT RUN",
		{
			"",
			"Time Left: " .. Kit.Colored(MatchService.FormatTime(match:TimeLeft()), Kit.Green),
			"",
			"Players Left: " .. Kit.Colored(tostring(#match:Remaining()), Kit.Green),
			"",
			Kit.Colored("Keep moving!", Kit.Yellow),
		}
end

return Mode
