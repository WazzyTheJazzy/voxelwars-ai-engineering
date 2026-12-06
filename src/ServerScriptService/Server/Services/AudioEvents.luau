--!strict
--[[
	AudioEvents (server)
	====================
	Tells clients the few things sound needs and they cannot see. Required only with Theme.Polish.Enabled. It listens to
	the bus and decides nothing: no rule, number or saved value depends on it. Nothing comes in from a client.

	  Combat_Hit     a melee hit that landed. A client can see a flinch, but not whose weapon, and a flinch also comes
	                 from a fall. Fired once a hit, to the players in that match. Who landed it goes only to that player:
	                 in Murder Mystery it is the round's secret. A critical hit (the "Damage" event's crit, Release 3
	                 Wave 1) adds a fifth argument, true; any other hit sends the same four as before.
	  Block_Changed  a block a player or bot placed or broke. A part appearing or going looks the same for a map build, a
	                 clear, a TNT Run floor falling and streaming. Fired once a block, to the players in that match.
	  AudioMineBlock on a character: the block its AnimMining is on, so a client can pick the row.
	  Place*         attributes on an arena's Blocks folder: what a client can test, so its own click sounds at once
	                 only when the server is going to take it (AudioBlocks). Mode.PlaceRules(match) says what is the mode's.

	API: Init({ GetMatch }).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))
local MatchEvents = require(script.Parent:WaitForChild("MatchEvents"))

local AUDIO = Config.Audio :: { [string]: any }
local COMBAT = AUDIO.Combat
local BLOCKS = AUDIO.Blocks
local MELEE = "melee"
local ARMOR_ATTRIBUTE = "Armor"
local PLAYING = "Playing"

local AudioEvents = {}

local getMatch: (any) -> any = function(_p: any)
	return nil
end
local hitRemote: RemoteEvent
local blockRemote: RemoteEvent
local initialized = false
local fired = { Hit = 0, Block = 0 }
local broken: { [string]: boolean } = {}

local function toMatch(match: any, remote: RemoteEvent, ...: any)
	for _, p in match.Players do
		if Participant.IsPlayer(p) and getMatch(p) == match then
			Participant.FireClient(remote, p, ...)
		end
	end
end

local function onDamage(e: { [string]: any })
	if e.source ~= MELEE or type(e.dealt) ~= "number" or e.dealt <= 0 then
		return
	end
	local victim = Participant.Character(e.victim)
	local match = getMatch(e.victim)
	if not victim or not match then
		return
	end
	local item = if type(e.itemId) == "string" then (Items :: any)[e.itemId] else nil
	local kind = if type(item) == "table" then COMBAT.HitKinds[item.Kind] else nil
	local armor = Participant.GetAttribute(e.victim, ARMOR_ATTRIBUTE)
	local armoured = typeof(armor) == "number" and armor > 0
	local attacker = if e.attacker then Participant.Character(e.attacker) else nil
	local crit = e.crit == true -- CombatService decided it; this only passes it on
	fired.Hit += 1
	for _, p in match.Players do
		if Participant.IsPlayer(p) and getMatch(p) == match then
			-- Whose hit it was goes only to whoever landed it. In Murder Mystery it is the round's secret.
			if crit then
				Participant.FireClient(
					hitRemote,
					p,
					victim,
					kind or COMBAT.HitDefault,
					armoured,
					if p == e.attacker or broken.AttackerToAll then attacker else nil,
					true
				)
				continue
			end
			Participant.FireClient(
				hitRemote,
				p,
				victim,
				kind or COMBAT.HitDefault,
				armoured,
				if p == e.attacker or broken.AttackerToAll then attacker else nil
			)
		end
	end
end

local function publish(match: any)
	local folder = match.Arena.BlockFolder
	local mode = match.Mode
	local open = mode.AllowBuilding == true and match.State == PLAYING
	local rules = if mode.PlaceRules then mode.PlaceRules(match) else nil
	local list: { string } = {}
	if rules then
		if rules.Open == false then
			open = false
		end
		for _, cell in rules.Reserved or {} do
			table.insert(list, string.format("%d,%d", cell.X, cell.Z))
		end
	end
	folder:SetAttribute("PlaceOpen", open)
	folder:SetAttribute("PlaceOrigin", match.Arena.OriginCell)
	folder:SetAttribute("PlaceMin", match.Arena.BuildMin)
	folder:SetAttribute("PlaceMax", match.Arena.BuildMax)
	folder:SetAttribute("PlaceReserved", table.concat(list, ";"))
end

local function onBlockChanged(e: { [string]: any })
	local match = e.match
	fired.Block += 1
	toMatch(
		match,
		blockRemote,
		e.kind,
		e.position,
		e.blockId,
		if e.actor then Participant.Character(e.actor) else nil
	)
	if match.Mode.PlaceRules then
		publish(match) -- Training's limit moves with every block
	end
end

local function onAction(e: { [string]: any })
	if e.action == "BreakStart" and e.result == "ok" and type(e.block) == "string" then
		local character = Participant.Character(e.actor)
		if character then
			character:SetAttribute(BLOCKS.MineAttribute, e.block)
		end
	end
end

function AudioEvents.Init(deps: { GetMatch: (any) -> any })
	if initialized then
		return
	end
	initialized = true
	getMatch = deps.GetMatch
	hitRemote = Net.Get("Combat_Hit")
	blockRemote = Net.Get("Block_Changed")
	MatchEvents.Connect("Damage", onDamage)
	MatchEvents.Connect("Action", onAction)
	MatchEvents.Connect("BlockChanged", onBlockChanged)
	MatchEvents.Connect("MatchStarted", function(e)
		publish(e.match)
	end)
	MatchEvents.Connect("PlaceRulesChanged", function(e)
		publish(e.match)
	end)
	MatchEvents.Connect("MatchEnded", function(e)
		e.match.Arena.BlockFolder:SetAttribute("PlaceOpen", false)
	end)
end

-- A check's control: one rule off.
function AudioEvents._Break(name: string, on: boolean)
	assert(RunService:IsStudio(), "AudioEvents._Break is Studio only")
	broken[name] = if on then true else nil
end

-- How many have gone out, for Studio's checks.
function AudioEvents.Fired(): { [string]: number }
	return fired
end

return AudioEvents
