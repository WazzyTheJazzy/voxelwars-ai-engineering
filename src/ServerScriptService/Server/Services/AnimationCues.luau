--!strict
--[[
	AnimationCues
	=============
	Server -> client animation cues as character attributes (architecture-fidelity
	section 6). Clients only listen: an attribute a client sets never replicates,
	and a cue grants nothing.
	  AnimCue    number  seq * Anim.CueEncodeBase + clip index in Anim.Clips; seq rises
	                     per character, so the same clip twice still fires a change
	  AnimMining boolean while a BreakStart is in progress (auto-clears)
	Sources: MatchEvents Action / Damage (players and bots go through the same
	services, so bots animate with no bot code) and CharacterService (Death).
	With the voxel animation pack on, also Knockback (a blow from in front stumbles
	the victim), Death (the killer flexes), Spawned, MatchEnded (winners dance and
	losers slump, for everyone to see) and ShopService's CueModel.
	A mode whose rules keep the killer secret (Mode.HideKiller: Murder Mystery) cues
	no flex, since every client sees every cue.
	The same clip is cued at most every Anim.CueMinGap seconds per character,
	except the clips in Anim.CueGapExempt.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))

local Services = script.Parent
local Participant = require(Services.Parent:WaitForChild("Participant"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local InventoryService = require(Services:WaitForChild("InventoryService"))

local ANIM = Config.Anim
local CUE_ATTR = "AnimCue"
local MINING_ATTR = "AnimMining"

local CLIP_INDEX: { [string]: number } = {}
for i, id in ANIM.Clips do
	CLIP_INDEX[id] = i
end
local RESULT_SETS: { [string]: { [string]: boolean } } = {}
for action, results in ANIM.CueResults do
	local set = {}
	for _, result in results do
		set[result] = true
	end
	RESULT_SETS[action] = set
end
local MINING_STOP: { [string]: boolean } = {}
for _, action in ANIM.MiningStopActions do
	MINING_STOP[action] = true
end

local AnimationCues = {}

-- Per character (weak keys: a destroyed character takes its state with it).
local sequence: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any
local lastCue: { [Model]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any
local miningToken: { [any]: number } = {}
local initialized = false
local endPick = Random.new()

-- Cues `clipId` on a rig that is nobody's character, such as a match shopkeeper. Same rules as Cue.
function AnimationCues.CueModel(character: Model, clipId: string): boolean
	local index = CLIP_INDEX[clipId]
	if not index then
		return false
	end
	local now = os.clock()
	local last = lastCue[character]
	if not last then
		last = {}
		lastCue[character] = last
	end
	if not ANIM.CueGapExempt[clipId] and last[clipId] and now - last[clipId] < ANIM.CueMinGap then
		return false
	end
	last[clipId] = now
	local seq = (sequence[character] or 0) + 1
	sequence[character] = seq
	character:SetAttribute(CUE_ATTR, seq * ANIM.CueEncodeBase + index)
	return true
end

-- Cues `clipId` on the participant's character. Returns true when the attribute changed.
function AnimationCues.Cue(p: any, clipId: string): boolean
	local character = Participant.Character(p)
	if not character then
		return false
	end
	return AnimationCues.CueModel(character, clipId)
end

-- Mining on or off; on clears itself after `seconds` (capped at MiningMaxSeconds).
function AnimationCues.SetMining(p: any, on: boolean, seconds: number?)
	local character = Participant.Character(p)
	local token = (miningToken[p] or 0) + 1
	miningToken[p] = token
	if not character then
		return
	end
	if character:GetAttribute(MINING_ATTR) ~= on then
		character:SetAttribute(MINING_ATTR, on)
	end
	if on then
		local hold = math.min(seconds or ANIM.MiningMaxSeconds, ANIM.MiningMaxSeconds)
		task.delay(hold, function()
			if miningToken[p] == token and character.Parent then
				character:SetAttribute(MINING_ATTR, false)
			end
		end)
	end
end

-- Decodes an AnimCue value into (seq, clip id).
function AnimationCues.Decode(value: number): (number, string?)
	local base = ANIM.CueEncodeBase
	return value // base, ANIM.Clips[value % base]
end

local function onAction(e: { [string]: any })
	local actor, action, result = e.actor, e.action, e.result
	if type(action) ~= "string" or not Participant.Is(actor) then
		return
	end
	if MINING_STOP[action] then
		AnimationCues.SetMining(actor, false)
	end
	if action == "BreakStart" then
		if result == "ok" and type(e.block) == "string" then
			local held = InventoryService.GetSelected(actor)
			local seconds = Items.BreakTime(e.block, held)
			if seconds > 0 and seconds < math.huge then
				AnimationCues.SetMining(actor, true, seconds + ANIM.MiningSlack)
			end
		end
		return
	end
	local clip = ANIM.CueByAction[action]
	local results = RESULT_SETS[action]
	if clip and results and type(result) == "string" and results[result] then
		AnimationCues.Cue(actor, clip)
	end
end

local function onDamage(e: { [string]: any })
	if type(e.dealt) == "number" and e.dealt > 0 and Participant.Is(e.victim) then
		AnimationCues.Cue(e.victim, "HitFlinch")
	end
end

-- HitFlinch is already cued by the Damage just before this: a blow from behind keeps it. Both land in one
-- frame, so a client sees the later one, and CharacterSkin tints on either.
local function onKnockback(e: { [string]: any })
	local victimRoot = Participant.Root(e.victim)
	local attackerRoot = Participant.Root(e.attacker)
	if victimRoot and attackerRoot then
		local toAttacker = attackerRoot.Position - victimRoot.Position
		if victimRoot.CFrame.LookVector:Dot(toAttacker) > 0 then
			AnimationCues.Cue(e.victim, "Stumble_Back")
		end
	end
end

-- Not in a mode whose rules hide the killer: every client sees the cue, so it would name him.
local function onDeath(e: { [string]: any })
	local mode = e.match and e.match.Mode
	if mode and mode.HideKiller then
		return
	end
	if e.killer and e.killer ~= e.victim and Participant.Is(e.killer) then
		AnimationCues.Cue(e.killer, "Kill_Flex")
	end
end

local function onSpawned(e: { [string]: any })
	AnimationCues.Cue(e.participant, "Respawn_Pop")
end

local function onMatchEnded(e: { [string]: any })
	local pack = ANIM.Voxel :: { [string]: any }
	local winners: { [any]: boolean } = {}
	for _, p in e.winners do
		winners[p] = true
	end
	for p in e.match.PlayerStates do
		-- Still standing in this match: someone who left is back in the hub by now.
		local humanoid = Participant.Humanoid(p)
		if humanoid and humanoid.Health > 0 and e.match:IsAlive(p) then
			local clip = if winners[p]
				then pack.Dances[endPick:NextInteger(1, #pack.Dances)]
				else pack.Slump
			AnimationCues.Cue(p, clip)
		end
	end
end

function AnimationCues.Init()
	if initialized or not ANIM.Enabled then
		return
	end
	initialized = true
	MatchEvents.Connect("Action", onAction)
	MatchEvents.Connect("Damage", onDamage)
	if ANIM.Voxel then
		MatchEvents.Connect("Knockback", onKnockback)
		MatchEvents.Connect("Death", onDeath)
		MatchEvents.Connect("Spawned", onSpawned)
		MatchEvents.Connect("MatchEnded", onMatchEnded)
	end
	Participant.OnRemoving(function(p)
		miningToken[p] = nil
	end)
end

return AnimationCues
