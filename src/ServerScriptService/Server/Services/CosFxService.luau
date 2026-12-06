--!strict
--[[
	CosFxService (server)
	=====================
	Slice 11's kill and win effects (roblox-architect-slice11-vfx.md decisions 5 and 6, Server: CosFxService). The server
	decides every one. On MatchEvents "Death" (fired only while a match is Playing) it sends KillFx_Play to the players
	of that match near the victim's ground spot; on "MatchEnded", WinFx_Play to the players near an eligible winner.
	Clients only play what they are sent: nothing here listens to a client (no OnServerEvent), and every send carries a
	server-made index into Shared.CosFx.Order and a server-made spot or character. Main requires it only while
	Theme.KitArt is on, and every event asks KitAssets.Enabled() again, so with the switch or its Studio override off
	nothing is sent. The kill feed, the Kill_Flex cue and every match rule are untouched.
	  Init()                       once; nothing unless Theme.KitArt and KitAssets.Enabled(): then it listens to Damage
	                               (a victim's last hit spot), Death and MatchEnded, and Participant.OnRemoving clears a
	                               leaver's last hit and playing windows
	  KillSpot(fromRoot, exclude)  the ground under fromRoot: a CanCollide raycast from KillFx.RayLift above it down past
	                               GroundRay, excluding those instances; with no hit, the soles of a rig whose root is
	                               at fromRoot (CharacterRig.RootCenterY() under it: every player and bot is that rig)
	  Recipients(spot, candidates, range?)  the candidates' players within range (KillFx.Range) of spot; pure
	  DecideKill(e)                (id, spot, reason). A kill effect plays only when the switch is on ("off"), the mode
	                               does not hide the killer ("hidekiller"), the killer is a present player ("notplayer")
	                               other than the victim ("self") whose owned Equipped.KillFx row ("noitem") has a
	                               template ("notemplate"), RateLimiter.Allow(killer, "KillFx_Play") passes ("gap"), and
	                               the spot resolves ("nospot": a void death uses the last hit within KillCreditWindow)
	  Debug()                      { ran, sent = { KillFx, WinFx }, skipped = { [reason]: n }, tested, log }: the last
	                               Theme.Fx.Cos.DebugLog sends (kind, index, to = the recipient's UserId, spot or the
	                               win's host = its character's name, at)
	A recipient is a player of that match whose root is within range: for a kill, one with fewer than KillFx.MaxPlaying
	of its kill effects still inside their template's FxSeconds plus ClearPad (as long as the client holds one); for a
	win, the nearest eligible winner's effect, or its own when it is one (each gets at most one). A winner is eligible
	when it is in e.winners, a present player still alive in the match (AnimationCues' rule), with an owned
	Equipped.WinFx whose template resolves and RateLimiter.Allow(winner, "WinFx_Play").
	Studio only (Config.IsStudio): _Break(name, on) (NoKillGap, RangeAll, SkipBotVictims, WinFxToAll), and
	_TestDeath(e) / _TestEnd(e): a fixture event through the same decision, dry (nothing sent, windows untouched) unless
	e.Fire. e.Fixtures maps a fixture participant to { KillFx?, WinFx? }, which makes it count as a present player with
	those rows; e.Hit = { Spot, Age } seeds the victim's last hit; e.Candidates = { { Player, Position } } stands in for
	the match's players. Each returns { reason, id, index, spot, to = { names } }. _ClearFixture(p) then forgets a
	fixture's rate gaps, last hit and windows.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local CosFx = require(Shared:WaitForChild("CosFx"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))

local Services = script.Parent
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local StatsService = require(Services:WaitForChild("StatsService"))
local Participant = require(Services.Parent:WaitForChild("Participant"))
local RateLimiter = require(Services.Parent:WaitForChild("RateLimiter"))

local COS = Config.Meta.Cosmetics
local COS_FX = Theme.Fx.Cos
local KILL = COS_FX.KillFx
local WIN = COS_FX.WinFx
local KILL_SLOT = "KillFx"
local WIN_SLOT = "WinFx"
local KILL_REMOTE = "KillFx_Play"
local WIN_REMOTE = "WinFx_Play"
local VOID = "void" -- CharacterService's cause for a fall into the void
local OK = "ok"
local BREAKS: { [string]: boolean } =
	{ NoKillGap = true, RangeAll = true, SkipBotVictims = true, WinFxToAll = true }

export type Candidate = { Player: any, Position: Vector3 }
type Hit = { Spot: Vector3, At: number }
type LogRow = { kind: string, index: number, to: number, spot: Vector3?, host: string?, at: number }
type Host = { Who: any, Id: string, Index: number, Character: Model, Position: Vector3 }

local CosFxService = {}

local initialized = false
local ran = false
local killRemote: RemoteEvent? = nil
local winRemote: RemoteEvent? = nil
local lastHit: { [any]: Hit } = {}
local killWindows: { [any]: { number } } = {}
local sent = { KillFx = 0, WinFx = 0 }
local tested = { KillFx = 0, WinFx = 0 }
local skipped: { [string]: number } = {}
local log: { LogRow } = {}
local breaks: { [string]: boolean } = {}
local fixtures: { [any]: { [string]: string } } = {}

local function skip(reason: string)
	skipped[reason] = (skipped[reason] or 0) + 1
end

local function remember(row: LogRow)
	table.insert(log, row)
	while #log > COS_FX.DebugLog do
		table.remove(log, 1)
	end
end

-- A present player, or a Studio fixture standing in for one.
local function isPresentPlayer(p: any): boolean
	if fixtures[p] ~= nil then
		return true
	end
	return Participant.IsPlayer(p) and Participant.IsPresent(p)
end

-- The participant's equipped row in slot, only when it is that slot's row and owned (normalize keeps it so; this
-- checks again); a fixture's row as given.
local function equippedId(p: any, slot: string): string?
	local fixture = fixtures[p]
	if fixture then
		return fixture[slot]
	end
	if not Participant.IsPlayer(p) then
		return nil
	end
	local profile = StatsService.Read(p :: Player)
	if not profile then
		return nil
	end
	local id = profile.Equipped[slot]
	local row = if type(id) == "string" and id ~= "" then COS.Rows[id] else nil
	if not row or row.Slot ~= slot or profile.Owned.Cosmetics[id] ~= true then
		return nil
	end
	return id
end

local function nameOf(p: any): string
	if Participant.IsPlayer(p) then
		return (p :: Player).Name
	end
	return if type(p) == "table" and type(p.Name) == "string" then p.Name else tostring(p)
end

function CosFxService.KillSpot(fromRoot: Vector3, exclude: { Instance }): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.RespectCanCollide = true
	local origin = fromRoot + Vector3.new(0, KILL.RayLift, 0)
	local hit =
		workspace:Raycast(origin, Vector3.new(0, -(KILL.GroundRay + KILL.RayLift), 0), params)
	if hit then
		return hit.Position
	end
	return fromRoot - Vector3.new(0, CharacterRig.RootCenterY(), 0)
end

function CosFxService.Recipients(spot: Vector3, candidates: { Candidate }, range: number?): { any }
	local limit = if breaks.RangeAll then math.huge else (range or KILL.Range)
	local out: { any } = {}
	for _, candidate in candidates do
		if (candidate.Position - spot).Magnitude <= limit then
			table.insert(out, candidate.Player)
		end
	end
	return out
end

-- The match's players who are still in it and have a root, where they stand now.
local function matchCandidates(match: any): { Candidate }
	local out: { Candidate } = {}
	local list = if type(match) == "table" and type(match.Players) == "table"
		then match.Players
		else {}
	local states = if type(match) == "table" and type(match.PlayerStates) == "table"
		then match.PlayerStates
		else {}
	for _, p in list do
		local state = states[p]
		if
			Participant.IsPlayer(p)
			and Participant.IsPresent(p)
			and (state == nil or state.InMatch)
		then
			local root = Participant.Root(p)
			if root then
				table.insert(out, { Player = p, Position = root.Position })
			end
		end
	end
	return out
end

-- The ground spot of a death: under the victim's root, or for a void death under its last hit inside the window.
local function victimSpot(e: { [string]: any }): Vector3?
	local exclude: { Instance } = {}
	for _, p in { e.victim, e.killer } :: { any } do
		local character = Participant.Character(p)
		if character then
			table.insert(exclude, character)
		end
	end
	if e.cause == VOID then
		local hit = lastHit[e.victim]
		if not hit or os.clock() - hit.At > Config.KillCreditWindow then
			return nil
		end
		return CosFxService.KillSpot(hit.Spot, exclude)
	end
	local root = Participant.Root(e.victim)
	if not root then
		return nil
	end
	return CosFxService.KillSpot(root.Position, exclude)
end

function CosFxService.DecideKill(e: { [string]: any }): (string?, Vector3?, string)
	if not KitAssets.Enabled() then
		return nil, nil, "off"
	end
	local match = e.match
	local mode = if type(match) == "table" then match.Mode else nil
	if type(mode) == "table" and mode.HideKiller then
		return nil, nil, "hidekiller"
	end
	local killer, victim = e.killer, e.victim
	if not isPresentPlayer(killer) then
		return nil, nil, "notplayer"
	end
	if killer == victim then
		return nil, nil, "self"
	end
	if breaks.SkipBotVictims and Participant.IsBot(victim) and fixtures[victim] == nil then
		return nil, nil, "break"
	end
	local id = equippedId(killer, KILL_SLOT)
	if not id then
		return nil, nil, "noitem"
	end
	if not CosFx.Template(id) then
		return nil, nil, "notemplate"
	end
	if not breaks.NoKillGap and not RateLimiter.Allow(killer :: any, KILL_REMOTE) then
		return nil, nil, "gap"
	end
	local spot = victimSpot(e)
	if not spot then
		return nil, nil, "nospot"
	end
	return id, spot, OK
end

-- How many of the recipient's kill effects are still playing now; spent windows drop off.
local function playing(recipient: any, now: number): number
	local windows = killWindows[recipient]
	if not windows then
		return 0
	end
	for index = #windows, 1, -1 do
		if windows[index] <= now then
			table.remove(windows, index)
		end
	end
	return #windows
end

local function killDecision(e: { [string]: any }, dry: boolean): { [string]: any }
	local id, spot, reason = CosFxService.DecideKill(e)
	local index = CosFx.IndexOf(KILL_SLOT, id)
	local template = CosFx.Template(id)
	if reason ~= OK or not id or not spot or not index or not template then
		skip(reason)
		return { reason = reason }
	end
	local seconds = CosFx.Budget(template).Seconds
	local candidates: { Candidate } = if type(e.Candidates) == "table"
		then e.Candidates
		else matchCandidates(e.match)
	local now = os.clock()
	local to: { string } = {}
	for _, recipient in CosFxService.Recipients(spot, candidates) do
		if playing(recipient, now) >= KILL.MaxPlaying then
			skip("busy")
			continue
		end
		table.insert(to, nameOf(recipient))
		if dry then
			tested.KillFx += 1
			continue
		end
		local remote = killRemote
		if remote and Participant.IsPlayer(recipient) then
			remote:FireClient(recipient, index, spot)
			sent.KillFx += 1
			local windows = killWindows[recipient] or {}
			-- Controllers.CosmeticFx holds a kill effect until FxSeconds + ClearPad after it arrives; so does this window
			table.insert(windows, now + seconds + COS_FX.ClearPad)
			killWindows[recipient] = windows
			remember({
				kind = KILL_SLOT,
				index = index,
				to = (recipient :: Player).UserId,
				spot = spot,
				host = nil,
				at = now,
			})
		end
	end
	return { reason = reason, id = id, index = index, spot = spot, to = to }
end

-- A winner that may show its win effect: its row id and character, or nil and why not.
local function winHost(p: any, match: any): (Host?, string)
	if not isPresentPlayer(p) then
		return nil, "notplayer"
	end
	local humanoid = Participant.Humanoid(p)
	local alive = if type(match) == "table" and type(match.IsAlive) == "function"
		then match:IsAlive(p)
		else false
	local character = Participant.Character(p)
	local root = Participant.Root(p)
	if not humanoid or humanoid.Health <= 0 or not alive or not character or not root then
		return nil, "dead"
	end
	local id = equippedId(p, WIN_SLOT)
	if not id then
		return nil, "noitem"
	end
	local index = CosFx.IndexOf(WIN_SLOT, id)
	if not index or not CosFx.Template(id) then
		return nil, "notemplate"
	end
	if not RateLimiter.Allow(p :: any, WIN_REMOTE) then
		return nil, "gap"
	end
	return { Who = p, Id = id, Index = index, Character = character, Position = root.Position }, OK
end

local function winDecision(e: { [string]: any }, dry: boolean): { [string]: any }
	if not KitAssets.Enabled() then
		skip("off")
		return { reason = "off" }
	end
	local match = e.match
	local hosts: { Host } = {}
	local hostOf: { [any]: Host } = {}
	for _, p in if type(e.winners) == "table" then e.winners else {} do
		local host, reason = winHost(p, match)
		if host then
			table.insert(hosts, host)
			hostOf[p] = host
		else
			skip(reason)
		end
	end
	-- WinFxToAll (a check's control): every participant's character shows the first winner's effect too.
	local first = hosts[1]
	if breaks.WinFxToAll and first then
		local list = if type(match) == "table" and type(match.Players) == "table"
			then match.Players
			else {}
		for _, p in list do
			local character = Participant.Character(p)
			local root = Participant.Root(p)
			if not hostOf[p] and character and root then
				table.insert(hosts, {
					Who = p,
					Id = first.Id,
					Index = first.Index,
					Character = character,
					Position = root.Position,
				})
			end
		end
	end
	if #hosts == 0 then
		return { reason = "nowinner" }
	end
	local candidates: { Candidate } = if type(e.Candidates) == "table"
		then e.Candidates
		else matchCandidates(match)
	local now = os.clock()
	local to: { string } = {}
	for _, candidate in candidates do
		local picks: { Host } = {}
		local own = hostOf[candidate.Player]
		if breaks.WinFxToAll then
			for _, host in hosts do
				if (host.Position - candidate.Position).Magnitude <= WIN.Range then
					table.insert(picks, host)
				end
			end
		elseif own then
			table.insert(picks, own)
		else
			local nearest: Host? = nil
			local best = WIN.Range
			for _, host in hosts do
				local distance = (host.Position - candidate.Position).Magnitude
				if distance <= best then
					nearest, best = host, distance
				end
			end
			if nearest then
				table.insert(picks, nearest)
			end
		end
		for _, host in picks do
			table.insert(to, nameOf(candidate.Player) .. "<" .. nameOf(host.Who))
			if dry then
				tested.WinFx += 1
				continue
			end
			local remote = winRemote
			if remote and Participant.IsPlayer(candidate.Player) then
				remote:FireClient(candidate.Player, host.Index, host.Character)
				sent.WinFx += 1
				remember({
					kind = WIN_SLOT,
					index = host.Index,
					to = (candidate.Player :: Player).UserId,
					spot = nil,
					host = host.Character.Name,
					at = now,
				})
			end
		end
	end
	return { reason = OK, to = to, hosts = #hosts }
end

local function onDamage(e: { [string]: any })
	local victim = e.victim
	if not Participant.Is(victim) or not KitAssets.Enabled() then
		return
	end
	local root = Participant.Root(victim)
	if root then
		lastHit[victim] = { Spot = root.Position, At = os.clock() }
	end
end

local function onDeath(e: { [string]: any })
	killDecision(e, false)
	if e.victim ~= nil then
		lastHit[e.victim] = nil
	end
end

local function onMatchEnded(e: { [string]: any })
	winDecision(e, false)
end

local function clear(p: any)
	lastHit[p] = nil
	killWindows[p] = nil
end

function CosFxService.Init()
	if initialized then
		return
	end
	initialized = true
	if not Theme.KitArt.Enabled or not KitAssets.Enabled() then
		return
	end
	killRemote = Net.Get(KILL_REMOTE)
	winRemote = Net.Get(WIN_REMOTE)
	ran = true
	MatchEvents.Connect("Damage", onDamage)
	MatchEvents.Connect("Death", onDeath)
	MatchEvents.Connect("MatchEnded", onMatchEnded)
	Participant.OnRemoving(clear)
end

function CosFxService.Debug(): { [string]: any }
	local rows: { { [string]: any } } = {}
	for _, row in log do
		table.insert(rows, table.clone(row) :: any)
	end
	return {
		ran = ran,
		sent = table.clone(sent),
		tested = table.clone(tested),
		skipped = table.clone(skipped),
		log = rows,
	}
end

-- ─── Studio only ───────────────────────────────────────────────────────────

local function assertStudio(name: string)
	assert(Config.IsStudio, "CosFxService." .. name .. " runs in Studio only")
end

function CosFxService._Break(name: string, on: boolean?)
	assertStudio("_Break")
	assert(
		BREAKS[name],
		"CosFxService._Break takes NoKillGap, RangeAll, SkipBotVictims or WinFxToAll"
	)
	breaks[name] = if on then true else nil
end

-- Runs `fn` with e's fixtures standing in for present players, then forgets them and their rate gaps.
local function withFixtures(e: { [string]: any }, fn: () -> { [string]: any }): { [string]: any }
	local added: { any } = {}
	if type(e.Fixtures) == "table" then
		for p, rows in e.Fixtures do
			fixtures[p] = if type(rows) == "table" then rows else {}
			table.insert(added, p)
		end
	end
	local ok, result = pcall(fn)
	for _, p in added do
		fixtures[p] = nil
	end
	if not ok then
		return { reason = "error", error = tostring(result) }
	end
	return result
end

function CosFxService._TestDeath(e: { [string]: any }): { [string]: any }
	assertStudio("_TestDeath")
	return withFixtures(e, function(): { [string]: any }
		local hit = e.Hit
		if type(hit) == "table" and typeof(hit.Spot) == "Vector3" and type(hit.Age) == "number" then
			lastHit[e.victim] = { Spot = hit.Spot, At = os.clock() - hit.Age }
		elseif e.victim ~= nil then
			lastHit[e.victim] = nil
		end
		local result = killDecision(e, e.Fire ~= true)
		if e.victim ~= nil then
			lastHit[e.victim] = nil
		end
		return result
	end)
end

function CosFxService._TestEnd(e: { [string]: any }): { [string]: any }
	assertStudio("_TestEnd")
	return withFixtures(e, function(): { [string]: any }
		return winDecision(e, e.Fire ~= true)
	end)
end

-- A fixture participant's rate gaps go with it (the harness calls this after a mark).
function CosFxService._ClearFixture(p: any)
	assertStudio("_ClearFixture")
	RateLimiter.Clear(p)
	clear(p)
end

return CosFxService
