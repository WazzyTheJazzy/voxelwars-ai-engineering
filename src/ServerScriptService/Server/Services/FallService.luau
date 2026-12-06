--!strict
--[[
	FallService (Release 3 Wave 1)
	==============================
	The fall half of "the fight and the fall" (scratchpad r3w1/contract.md 2.11). Every participant of a playing match,
	players and bots alike, is sampled on the server every Config.Gameplay.Fall.SampleSeconds. Main inits it only while
	Config.Gameplay.Enabled and Fall or Crit is on. Otherwise only Studio's GameplayHarness requires it (for _Break and
	Debug, never Init), and its module scope makes and connects nothing.

	  Floor    five rays down from Fall.RayUpStuds over the feet (CharacterRig.FeetY) to Fall.RayDownStuds below them, at
	           the root's middle and Fall.FootprintStuds out along X and Z (a side point only where a level ray from the
	           middle reaches it, never inside a wall), past every character and through anything that does not
	           collide; the highest top counts. Grounded: the feet stand at most Fall.GroundStuds over that top (a top
	           above the feet counts too).
	  Track    airborne or not, when it left the ground (the last sample that still stood), the highest feet since,
	           the feet now and the vertical speed between the last two samples. The speed comes from the samples,
	           never from AssemblyLinearVelocity, so a client-owned player and a server-owned bot read alike.
	  Resets   the fall starts over at the feet now: on "Spawned" (a new life is a new track), every sample for
	           Fall.SpawnGraceSeconds from a track's first sample, and on a move of more than Fall.TeleportStuds
	           between two samples. A participant this tick does not sample has no track.
	  Landing  an airborne sample that turns grounded deals Fall.PerBlock for each whole block, past Fall.SafeBlocks,
	           between the peak and the floor's top, through CombatService.Damage with no attacker, so the last
	           hitter keeps the kill within KillCreditWindow. Only with the Fall predicate, the mode's FallDamage row,
	           the cages open (match.Data.Released ~= false) and damage above 0. Damage is dealt after the tick has
	           read everyone, so a death's listeners never run inside the walk over a match's players.
	  Faults   each participant's sample, and each landing's Damage call, runs in its own pcall: one body's error
	           costs only its own step that tick, never the samples and landings after it. A failing participant
	           warns at most once every WARN_REPEAT_SECONDS; so does the pcall around the tick, which holds the rest
	           (the ray filter, the match list).

	  Init()             idempotent: the air probe, the Spawned listener, the removal cleanup and the sampler
	  Falling(p)         CombatService's air probe: airborne for Crit.MinAirSeconds, falling faster than
	                     Crit.MinFallSpeed and Crit.MinDrop under its peak. It does not read the Crit predicate;
	                     CombatService does.
	  Debug(p)           read only, the harness's evidence. lastDamage is what the last landing came to, before the
	                     predicate, mode, cage and _Break gates; the "Damage" event is the proof of what was dealt.
	  _Break(name, on)   Studio only. "Fall": no landing damage, the build before it (Falling keeps working).
	                     "Grace": no spawn grace and no teleport reset, SpawnSafe's control; the reset at Spawned stays.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))
local CombatService = require(script.Parent:WaitForChild("CombatService"))
local MatchService = require(script.Parent:WaitForChild("MatchService"))
local MatchEvents = require(script.Parent:WaitForChild("MatchEvents"))

type Participant = Participant.Participant

type Track = {
	Character: Model,
	Airborne: boolean,
	AirSince: number,
	PeakY: number,
	FeetY: number,
	Vy: number,
	Position: Vector3,
	At: number,
	GraceUntil: number,
	LastDamage: number?,
}

type Landing = { Match: any, Participant: Participant, Damage: number }

local GAMEPLAY = Config.Gameplay
local PLAYING = "Playing"
local FALL_SOURCE = "fall"
local BREAKS: { [string]: boolean } = { Fall = true, Grace = true }
local WARN_REPEAT_SECONDS = 30 -- a failure that repeats every sample warns once in this long, not once a sample
local TICK_WARNING = "tick" -- warnedAt's key for a fault outside every participant's own step
local QUIET_NOTE = "; its repeats are quiet for " .. tostring(WARN_REPEAT_SECONDS) .. " s:"

local FallService = {}

local tracks: { [any]: Track } = {}
local warnedAt: { [any]: number } = {} -- by participant (or TICK_WARNING): when that key last warned
local broken: { [string]: boolean } = {}
local rayParams: RaycastParams? = nil
local accumulated = 0
local initialized = false

-- The sampler runs while either feature that reads it is on.
local function sampling(): boolean
	return Config.Gameplay.Enabled
		and (Config.Gameplay.Fall.Enabled or Config.Gameplay.Crit.Enabled)
end

local function fallOn(): boolean
	return Config.Gameplay.Enabled and Config.Gameplay.Fall.Enabled
end

-- Whether a failure under `key` may warn at `now`: once per WARN_REPEAT_SECONDS for each key. A yes stamps the time.
local function claimWarning(key: any, now: number): boolean
	local last = warnedAt[key]
	if last ~= nil and now - last < WARN_REPEAT_SECONDS then
		return false
	end
	warnedAt[key] = now
	return true
end

-- `step` ("a sample", "a landing") failed for `p`: a warning, unless `p` warned within WARN_REPEAT_SECONDS.
local function warnFailed(p: Participant, step: string, now: number, err: unknown)
	if claimWarning(p, now) then
		warn("[FallService] " .. step .. " failed for " .. Participant.Name(p) .. QUIET_NOTE, err)
	end
end

-- The mode's fall row. Training is not a Modes row (CutsceneProbe walks Config.Modes), so its row is Config.Training's.
local function fallDamageOn(modeId: string): boolean
	if modeId == Config.Training.ModeId then
		return Config.Training.FallDamage == true
	end
	local row = (Config.Modes :: { [string]: any })[modeId]
	return type(row) == "table" and row.FallDamage == true
end

-- What a landing from `peakY` onto a floor whose top is `floorY` comes to.
local function landingDamage(peakY: number, floorY: number): number
	local rows = GAMEPLAY.Fall
	local blocks = (peakY - floorY) / Config.BLOCK
	return math.max(0, math.floor(blocks - rows.SafeBlocks + rows.Epsilon)) * rows.PerBlock
end

local function land(match: any, p: Participant, track: Track, floorY: number, landings: { Landing })
	local damage = landingDamage(track.PeakY, floorY)
	track.LastDamage = damage
	local modeId = match.Mode.Id
	if
		damage > 0
		and fallOn()
		and not broken.Fall
		and type(modeId) == "string"
		and fallDamageOn(modeId)
		and match.Data.Released ~= false
	then
		table.insert(landings, { Match = match, Participant = p, Damage = damage })
	end
end

-- One landing's damage: no attacker (the last hitter keeps the kill), armour ignored, source "fall".
local function dealFall(p: Participant, damage: number)
	CombatService.Damage(p, damage, nil, true, FALL_SOURCE)
end

-- The centre and four points Fall.FootprintStuds out along X and Z: a body on a block's edge still has its floor.
local FOOTPRINT = { Vector3.zero, Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }

-- The highest floor top under the body's footprint, from RayUpStuds over the feet to RayDownStuds under them, or nil.
-- Only the torso collides, so a wall can stand nearer the middle than FootprintStuds. A side point past a wall face
-- is skipped: its ray would start inside that block, see through it, and read the block under it as a floor.
-- Known and kept: a side point can still read a top the body only passes beside (a slow step off an edge, a fall
-- within FootprintStuds of a lip). That top always stands above the real floor, so it can only under-count.
local function floorUnder(
	position: Vector3,
	feet: number,
	rows: Config.FallRows,
	params: RaycastParams
): number?
	local centre = Vector3.new(position.X, feet + rows.RayUpStuds, position.Z)
	local down = Vector3.new(0, -(rows.RayUpStuds + rows.RayDownStuds), 0)
	local best: number? = nil
	for _, offset in FOOTPRINT do
		local side = offset * rows.FootprintStuds
		if offset == Vector3.zero or workspace:Raycast(centre, side, params) == nil then
			local result = workspace:Raycast(centre + side, down, params)
			if result and (best == nil or result.Position.Y > best) then
				best = result.Position.Y
			end
		end
	end
	return best
end

-- One participant's sample. Returns without a track when the body cannot be read.
local function sample(
	match: any,
	p: Participant,
	now: number,
	params: RaycastParams,
	landings: { Landing }
)
	local character = Participant.Character(p)
	local root = Participant.Root(p)
	local feet = CharacterRig.FeetY(character)
	if not character or not root or not feet then
		return
	end
	local rows = GAMEPLAY.Fall
	local position = root.Position
	local floorY = floorUnder(position, feet, rows, params)
	local grounded = floorY ~= nil and feet - floorY <= rows.GroundStuds

	local track = tracks[p]
	if not track or track.Character ~= character then
		-- A new life (or the first look at this one): its fall starts here, and its grace from now.
		tracks[p] = {
			Character = character,
			Airborne = not grounded,
			AirSince = now,
			PeakY = feet,
			FeetY = feet,
			Vy = 0,
			Position = position,
			At = now,
			GraceUntil = now + rows.SpawnGraceSeconds,
			LastDamage = nil,
		}
		return
	end

	local lastAt = track.At
	local dt = now - lastAt
	local moved = (position - track.Position).Magnitude
	track.Vy = if dt > 0 then (feet - track.FeetY) / dt else track.Vy
	track.FeetY = feet
	track.Position = position
	track.At = now

	if not broken.Grace and (now < track.GraceUntil or moved > rows.TeleportStuds) then
		track.Airborne = not grounded
		track.AirSince = now
		track.PeakY = feet
		return
	end
	if not grounded then
		if not track.Airborne then
			track.Airborne = true
			track.AirSince = lastAt -- it left the ground after the last sample that still stood
		end
		track.PeakY = math.max(track.PeakY, feet) -- standing, PeakY held the feet: a step off starts from there
		return
	end
	if track.Airborne then
		track.Airborne = false
		land(match, p, track, floorY :: number, landings)
	end
	track.PeakY = feet
end

local function tick(now: number)
	local params = rayParams
	if not params then
		return
	end
	params.FilterDescendantsInstances = Participant.AllCharacters()
	local seen: { [any]: boolean } = {}
	local landings: { Landing } = {}
	for _, match in MatchService.ListMatches() do
		if match.State == PLAYING then
			for _, p in match.Players do
				if match:IsAlive(p) then
					seen[p] = true
					-- One body's fault costs only its own sample: the walk goes on to everyone after it.
					local ok, err = pcall(sample, match, p, now, params, landings)
					if not ok then
						warnFailed(p, "a sample", now, err)
					end
				end
			end
		end
	end
	for p in tracks do
		if not seen[p] then
			tracks[p] = nil
		end
	end
	for _, landing in landings do
		-- An earlier landing's death can end a match inside this loop: only a live body in a playing match is hurt.
		local match = landing.Match
		local p = landing.Participant
		if match.State == PLAYING and match:IsAlive(p) then
			-- Its own pcall too: one landing's fault never drops the landings after it.
			local ok, err = pcall(dealFall, p, landing.Damage)
			if not ok then
				warnFailed(p, "a landing", now, err)
			end
		end
	end
end

local function onHeartbeat(dt: number)
	if not sampling() then
		accumulated = 0
		if next(tracks) ~= nil then
			table.clear(tracks)
		end
		return
	end
	local period = GAMEPLAY.Fall.SampleSeconds
	accumulated += dt
	if accumulated < period then
		return
	end
	accumulated = math.min(accumulated - period, period) -- a long frame costs one sample, never a burst
	local now = os.clock()
	local ok, err = pcall(tick, now)
	if not ok and claimWarning(TICK_WARNING, now) then
		warn("[FallService] a tick failed" .. QUIET_NOTE, err)
	end
end

-- CombatService's air probe (SetAirProbe): is `p` falling right now, as the last sample saw it?
function FallService.Falling(p: Participant): boolean
	local track = tracks[p]
	if not track or not track.Airborne or track.Character ~= Participant.Character(p) then
		return false
	end
	local crit = GAMEPLAY.Crit
	return os.clock() - track.AirSince >= crit.MinAirSeconds
		and track.Vy < -crit.MinFallSpeed
		and track.PeakY - track.FeetY >= crit.MinDrop
end

-- Read only: what the sampler holds for `p`, for the harness's evidence.
function FallService.Debug(p: Participant): { [string]: any }
	local track = tracks[p]
	if not track then
		return {
			tracked = false,
			airborne = false,
			airSeconds = 0,
			vy = 0,
			graceLeft = 0,
		}
	end
	local now = os.clock()
	return {
		tracked = true,
		airborne = track.Airborne,
		airSeconds = if track.Airborne then now - track.AirSince else 0,
		peakY = track.PeakY,
		feetY = track.FeetY,
		vy = track.Vy,
		graceLeft = if broken.Grace then 0 else math.max(0, track.GraceUntil - now),
		lastDamage = track.LastDamage,
	}
end

-- Studio's controls (C170): "Fall" deals no landing damage; "Grace" drops the spawn grace and the teleport reset.
function FallService._Break(name: string, on: boolean)
	assert(Config.IsStudio, "FallService._Break is Studio only")
	assert(BREAKS[name], "FallService._Break takes Fall or Grace")
	broken[name] = if on then true else nil
end

function FallService.Init()
	if initialized then
		return
	end
	CombatService.SetAirProbe(FallService.Falling)
	initialized = true
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	rayParams = params
	MatchEvents.Connect("Spawned", function(e: { [string]: any })
		local p = e.participant
		if p ~= nil then
			tracks[p] = nil -- the next sample starts this life's track, and its grace
		end
	end)
	Participant.OnRemoving(function(p)
		tracks[p] = nil
		warnedAt[p] = nil
	end)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return FallService
