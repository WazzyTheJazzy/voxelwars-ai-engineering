--!strict
--[[
	Spleef
	======
	Everyone gets a diamond shovel on a snow floor. Dig the snow out from
	under the other players. Last one standing wins. No PvP.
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

local TUNING = Config.Modes.Spleef
local GRACE = TUNING.Grace
local SIZE = TUNING.Size

local Mode = {}
Mode.Id = "Spleef"
Mode.DisplayName = "Spleef"
Mode.Description = "Dig the snow out from under everyone else."
Mode.Color = Color3.fromRGB(240, 240, 255)
Mode.MinPlayers = TUNING.MinPlayers
Mode.MaxPlayers = TUNING.MaxPlayers
Mode.Duration = TUNING.Duration
Mode.AllowBuilding = true -- breaking only; nobody has blocks to place
Mode.NoKnockback = true

function Mode.Build(match: any)
	match:Fill(Vector3.new(-SIZE, 0, -SIZE), Vector3.new(SIZE, 0, SIZE), "Snow")
	match:Fill(Vector3.new(-SIZE, -6, -SIZE), Vector3.new(SIZE, -6, SIZE), "Snow")
	-- Ice-blue rim around the top layer
	match:Fill(Vector3.new(-SIZE - 1, 0, -SIZE - 1), Vector3.new(SIZE + 1, 3, -SIZE - 1), "Glass")
	match:Fill(Vector3.new(-SIZE - 1, 0, SIZE + 1), Vector3.new(SIZE + 1, 3, SIZE + 1), "Glass")
	match:Fill(Vector3.new(-SIZE - 1, 0, -SIZE), Vector3.new(-SIZE - 1, 3, SIZE), "Glass")
	match:Fill(Vector3.new(SIZE + 1, 0, -SIZE), Vector3.new(SIZE + 1, 3, SIZE), "Glass")
end

function Mode.Respawn(match: any, player: Participant)
	local x, z = math.random(-SIZE + 2, SIZE - 2), math.random(-SIZE + 2, SIZE - 2)
	match:SpawnPlayer(player, match:StandOn(x, 0, z, Vector3.zero), function(p)
		InventoryService.Give(p, "DiamondShovel", 1)
	end)
end

function Mode.Start(match: any)
	match:Title(
		nil,
		"SPLEEF",
		string.format("Shovels ready in %d seconds!", GRACE),
		Mode.Color,
		GRACE - 0.2
	)
end

function Mode.CanDamage(): boolean
	return false
end

function Mode.CanPlace(): boolean
	return false
end

-- What a client can test before the server answers. AudioEvents publishes it; it decides nothing.
function Mode.PlaceRules(): { [string]: any }
	return { Open = false }
end

function Mode.CanBreak(match: any, _player: Participant, record: any): boolean
	return os.clock() - match.StartedAt >= GRACE and record.Type == "Snow"
end

function Mode.OnDeath(match: any, player: Participant)
	match:Notice(Participant.DisplayName(player) .. " was spleefed!")
	match:Eliminate(player, "SPLEEFED!", "Better luck next round.")
end

function Mode.OnTimeout(match: any)
	match:End(match:Remaining(), "Time's up! Survivors share the win.")
end

function Mode.Scoreboard(match: any, _player: Participant): (string, { string })
	return "SPLEEF",
		{
			"",
			"Time Left: " .. Kit.Colored(MatchService.FormatTime(match:TimeLeft()), Kit.Green),
			"",
			"Players Left: " .. Kit.Colored(tostring(#match:Remaining()), Kit.Green),
		}
end

return Mode
