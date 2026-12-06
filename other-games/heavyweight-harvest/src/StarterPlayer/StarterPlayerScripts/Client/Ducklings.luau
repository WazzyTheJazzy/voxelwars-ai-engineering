--!strict
-- Ducklings: Lost Ducklings on this client (architecture-v2-drop5 A8, Scripts Detail
-- "Client.Ducklings"; experience handoff 228b sections 6-9 and 11; report 231a's SHELL API;
-- DucklingService as reports 229b and 229c left it). It only draws: the server picks the day's
-- spots, finds a duckling by distance, takes the found ones home and pairs the parades, so nothing
-- here is sent anywhere and nothing is granted.
-- - The local player's hidden ducklings: one Assets.Games.Duckling at each of today's spots
--   (ReplicatedStorage DuckSpot1..n, a DuckSpot mark's SpotIndex) whose bit is not in DucksFound.
--   Within Ducks.PeepStuds each peeps every Ducks.PeepEverySeconds: its pooled Assets.Ui.DuckPeep
--   pops for Ducks.PeepHoldSeconds (walls hide it) with DucklingPeep at the spot.
-- - Followers: for every player within Fair.ParadeWithinStuds, the ducklings in DucksFound and not
--   in DucksHome (their own masks, today's) walk Ducks.FollowGapStuds apart along the leader's
--   path, facing their heading, waddling Ducks.WaddleDegrees each way every Ducks.WaddleSeconds
--   while the leader moves, hopping Ducks.JoinHopStuds while the leader is in the air, and waiting
--   where they are while the leader plays a round (FairRound). A player first seen (a join, or
--   coming into range) shows their line with no hop.
-- - A find (the mask, then row 36 DuckFound: a the duckling, b found today): the hidden duckling
--   hops into the line over Motion.SettleSeconds with DuckHop and DuckJoin, and DuckCount
--   ("2 of 5") floats over it.
-- - A homecoming (the home mask, then row 37 DucksHome: a home today, b 1 for a parade): each
--   follower hops to the mother duck in a Ducks.HomeHopSeconds arc and fades out; CountryQuack,
--   WaterSplash and PondRipple at the mother, once per homecoming. A parade (b 1) floats
--   DuckParade over the nest with Claps and Confetti once per homecoming, however often row 37
--   repeats it (it can arrive twice).
-- - The nest sign's CountLabel (NestBox's SignGui, which FairCardService clones and never writes
--   there): Text.NestCount with the own home count and Ducks.Count, on this client's copy only.
-- Everything hides while ReplicatedStorage FairOpen is not true, and a new DuckDay starts afresh
-- (the night took them home). Hook: Ducklings (the ducklings drawn, keepsakes included) on
-- Workspace.ClientFx.Games.
-- Drop 5.1 (buglist #116, report 238 #3; report 239 4.3): a leader with ducklings in line, wading
-- in a pond, leaves its path on the water's surface (one ray down onto Terrain water per such
-- leader and frame; the Mill Pond's water is B01's Terrain, surface y 0: the "part" 238 read at
-- y 1 was LaneRopes.Floats' Box collision), so the line swims on top instead of under it. Review
-- 234b #7: the line also waits while its leader is seated (a regatta rider pinned to the boat
-- until Done, or a bench), not only while the round's FairRound shows, so it never steps out
-- onto the pond after a finished rider; a waiting line holds its height too (a leader in the air
-- while it waits, as a seated one reads, no longer lifts its ducklings a little more each frame).
-- Drop 5.1 (S6, report 239 4.3; world-builder 241b's loop): the duckling keepsake. Every player
-- whose DuckKeepsake is true (DucklingService writes it only while Balance.Fair.Drop51Open) and
-- who holds a patch gets one duckling (Assets.Games.DucklingKeepsake if it is there, else the
-- Duckling) waddling round the Ducks.KeepsakeLoop at Ducks.KeepsakeStudsPerSecond on server time,
-- each point (x, z) in their patch's Gate.ArrivalPoint frame (PointToWorldSpace, set down on the
-- patch's floor by one ray when it is placed), drawn while that gate is within
-- Fair.ParadeWithinStuds of the camera. A grant this session (DuckKeepsake turning true after the
-- join's publish, which carries DuckFullDays) shows Copy.KeepsakeDuckling once, with DuckJoin and
-- a DuckHop burst at the own keepsake as it shows. Nothing while 5.1 is dark.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local Notify = require(script.Parent.Notify)
local Sfx = require(script.Parent.Sfx)

-- A drawn duckling: hidden at its spot (the local player's), joining a line, following, or
-- hopping home.
type Duck = {
	index: number, -- 1..Ducks.Count: its bit is index - 1
	part: BasePart,
	state: string,
	from: CFrame, -- where a join or a homecoming started (feet)
	startAt: number,
	feet: CFrame, -- where it stands now (feet)
}

-- A player whose line is drawn, with the path their ducklings follow (newest point first).
type Leader = {
	player: Player,
	ducks: { [number]: Duck },
	trail: { Vector3 },
	found: number,
	home: number,
	airborne: boolean,
	moving: boolean,
}

-- A hidden duckling's peep bubble.
type Peep = { gui: BillboardGui, pop: UIScale?, nextAt: number, hideAt: number, showing: boolean }

-- A hidden duckling of the local player.
type Hidden = { duck: Duck, spotIndex: number, spot: Attachment, peep: Peep? }

-- Drop 5.1 (S6): a player's keepsake duckling on its loop at their patch's gate.
type Keepsake = {
	patchIndex: number,
	part: BasePart,
	corners: { Vector3 }, -- the loop's points on the patch's floor, in Ducks.KeepsakeLoop order
	along: { number }, -- the distance round the loop to each point
	total: number, -- the loop's whole length, its closing side included
}

local Ducks = Balance.Ducks
local Fair = Balance.Fair
local Motion = Balance.Motion
local Attr = Content.Attributes

local GAME_ID = "ducks"
local FOLDER_NAME = "Ducklings" -- the clones' folder under Workspace.ClientFx.Games
local DRAWN_HOOK = "Ducklings"
local STATE = table.freeze({
	Hidden = "Hidden",
	Joining = "Joining",
	Following = "Following",
	Homing = "Homing",
	Fading = "Fading",
})
local SIGN_GUI, COUNT_LABEL = "SignGui", "CountLabel" -- the nest's sign (FairCardService's clone)
local MOTHER_PATH = { "Countryside", "Near", "DuckPond", "MotherDuck" }
local MIN_POP = 0.01
local TRAIL_STEP_SHARE = 0.5 -- a breadcrumb every half a gap
local TRAIL_SPARE = 2 -- breadcrumbs kept past the last follower, in gaps
local AIR = Enum.Material.Air
local HOME_SPLASH, PARADE_CONFETTI = 8, 12 -- handoff 228b section 8: the bursts' counts
local FLOAT_STUDS = 1.5 -- the count's float over a duckling, and the parade's over the nest
-- Drop 5.1 (#116): the water over a wading leader's feet is looked for this far up (the ponds are
-- one or two 4-stud voxels deep, and a deeper one makes the leader swim at the surface)
local WATER_PROBE_STUDS = 8
-- Drop 5.1 (S6): the keepsake (handoff 243b sections 5 and 7)
local KEEPSAKE_TEMPLATE = "DucklingKeepsake" -- optional; the Duckling when it is not built
local KEEPSAKE_NAME = "Keepsake_%d" -- .. the owner's UserId, under the Ducklings folder
local ARRIVAL_PATH = { "Gate", "ArrivalPoint" } -- under a patch's model (tag Patch)
local FLOOR_LIFT_STUDS = 2 -- a loop point's floor ray starts this far over the ArrivalPoint ...
local FLOOR_DROP_STUDS = 12 -- ... and looks this far down (the arrival floats 3 over the floor)
local TURN_STUDS = 0.5 -- the keepsake turns through a corner this far either side
local KEEPSAKE_NOTICE, KEEPSAKE_PICTURE = "KeepsakeDuckling", "Duckling" -- Copy and Items keys
local KEEPSAKE_HOP = 6 -- handoff 243b section 7: DuckHop 6 at the keepsake as the notice shows

local localPlayer = Players.LocalPlayer

local Ducklings = {}

local _folder: Folder? = nil
local _games: Folder? = nil
local _template: BasePart? = nil
local _peepTemplate: BillboardGui? = nil
local _pivotInverse = CFrame.identity
local _spots: { [number]: Attachment } = {} -- SpotIndex -> its DuckSpot mark
local _day = 0
local _open = false
local _hidden: { [number]: Hidden } = {}
local _leaders: { [Player]: Leader } = {}
local _homeShown: { [string]: boolean } = {} -- day:mask homecomings already splashed
local _paraded: { [string]: boolean } = {} -- day:mask homecomings already paraded
local _countText = ""
local _random = Random.new()
local _waterParams = RaycastParams.new() -- Drop 5.1 (#116): the Terrain's water only
_waterParams.FilterType = Enum.RaycastFilterType.Include
_waterParams.FilterDescendantsInstances = { workspace.Terrain }
_waterParams.IgnoreWater = false
local _keepsakeTemplate: BasePart? = nil -- Drop 5.1 (S6): the keepsake's part, and its pivot
local _keepsakeInverse = CFrame.identity
local _keepsakes: { [Player]: Keepsake } = {}
local _keepsakeSeen: boolean? = nil -- the own DuckKeepsake as the join published it (nil: not yet)
local _floorParams = RaycastParams.new() -- Drop 5.1 (S6): the map's floors and the Terrain only
_floorParams.FilterType = Enum.RaycastFilterType.Include
_floorParams.RespectCanCollide = true

-- Helpers -----------------------------------------------------------------------------------------

local function has(mask: number, index: number): boolean
	return bit32.btest(mask, bit32.lshift(1, index - 1))
end

local function countOf(mask: number): number
	local count = 0
	for index = 1, Ducks.Count do
		if has(mask, index) then
			count += 1
		end
	end
	return count
end

local function maskOf(player: Player, name: string): number
	return ClientState.whole(player:GetAttribute(name), 0, 2 ^ Ducks.Count - 1) or 0
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

local function humanoidOf(player: Player): Humanoid?
	local character = player.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

-- Drop 5.1 (#116): a point lifted to the surface of the Terrain water over it (a pond's bed under
-- a wading leader), else the point itself.
local function onSurface(point: Vector3): Vector3
	local probe = Vector3.new(0, WATER_PROBE_STUDS, 0)
	local hit = workspace:Raycast(point + probe, -probe, _waterParams)
	if hit and hit.Material == Enum.Material.Water and hit.Position.Y > point.Y then
		return Vector3.new(point.X, hit.Position.Y, point.Z)
	end
	return point
end

-- The point under a character's feet.
local function feetOf(player: Player): Vector3?
	local root = rootOf(player)
	local humanoid = humanoidOf(player)
	if root == nil or humanoid == nil then
		return nil
	end
	return root.Position - Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)
end

local function motherPoint(): Vector3?
	local mother = ClientState.mapChild(MOTHER_PATH)
	if mother and mother:IsA("PVInstance") then
		return mother:GetPivot().Position
	end
	local home = CollectionService:GetTagged(Content.Tags.DuckHome)[1]
	return if home and home:IsA("Attachment") then home.WorldPosition else nil
end

local function newDuck(index: number, feet: CFrame, state: string): Duck?
	local template, folder = _template, _folder
	if template == nil or folder == nil then
		return nil
	end
	local part = template:Clone()
	part.Name = "Duckling" .. index
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CFrame = feet * _pivotInverse
	part.Parent = folder
	return {
		index = index,
		part = part,
		state = state,
		from = feet,
		startAt = os.clock(),
		feet = feet,
	}
end

local function dropDuck(duck: Duck)
	duck.part:Destroy()
end

-- Spots and the hidden ducklings ------------------------------------------------------------------

local function refreshSpots()
	table.clear(_spots)
	for _, mark in CollectionService:GetTagged(Content.Tags.DuckSpot) do
		local index = ClientState.whole(mark:GetAttribute(Attr.SpotIndex), 1, math.huge)
		if index and mark:IsA("Attachment") then
			_spots[index] = mark
		end
	end
end

local function dropHidden(index: number)
	local hidden = _hidden[index]
	if hidden then
		_hidden[index] = nil
		dropDuck(hidden.duck)
		local peep = hidden.peep
		if peep then
			peep.gui:Destroy()
		end
	end
end

local function newPeep(spot: Attachment): Peep?
	local template, folder = _peepTemplate, _folder
	if template == nil or folder == nil then
		return nil
	end
	local gui = template:Clone()
	gui.Enabled = false
	gui.Adornee = spot
	gui.Parent = folder
	local low, high = Ducks.PeepEverySeconds[1], Ducks.PeepEverySeconds[2]
	return {
		gui = gui,
		pop = ClientState.find(gui, "PopScale", "UIScale"),
		nextAt = os.clock() + _random:NextNumber(low, high),
		hideAt = 0,
		showing = false,
	}
end

-- The local player's ducklings not yet found, one at each of today's spots.
local function syncHidden(found: number, spots: { number })
	for index = 1, Ducks.Count do
		local spotIndex = spots[index] or 0
		local spot = _spots[spotIndex]
		local hidden = _hidden[index]
		local wanted = spot ~= nil and not has(found, index)
		if hidden and (not wanted or hidden.spotIndex ~= spotIndex) then
			dropHidden(index)
			hidden = nil
		end
		if wanted and hidden == nil and spot then
			local feet = spot.WorldCFrame
			local duck = newDuck(index, feet, STATE.Hidden)
			if duck then
				_hidden[index] =
					{ duck = duck, spotIndex = spotIndex, spot = spot, peep = newPeep(spot) }
			end
		end
	end
end

-- Leaders and their lines -------------------------------------------------------------------------

local function dropLeader(player: Player)
	local leader = _leaders[player]
	if leader then
		_leaders[player] = nil
		for _, duck in leader.ducks do
			dropDuck(duck)
		end
	end
end

-- Drop 5.1 (S6): a player's keepsake goes.
local function dropKeepsake(player: Player)
	local keepsake = _keepsakes[player]
	if keepsake then
		_keepsakes[player] = nil
		keepsake.part:Destroy()
	end
end

local function clearAll()
	for index in _hidden do
		dropHidden(index)
	end
	for player in _leaders do
		dropLeader(player)
	end
	for player in _keepsakes do
		dropKeepsake(player)
	end
	table.clear(_homeShown)
	table.clear(_paraded)
end

-- The point distance studs back along a leader's path (its feet first), and the heading there.
local function along(leader: Leader, from: Vector3, distance: number): (Vector3, Vector3)
	local previous = from
	local left = distance
	for _, point in leader.trail do
		local segment = (previous - point).Magnitude
		if segment >= left and segment > 0 then
			local at = previous:Lerp(point, left / segment)
			return at, previous - point
		end
		left -= segment
		previous = point
	end
	local last = leader.trail[#leader.trail]
	local heading = if last then from - last else Vector3.new(0, 0, -1)
	return previous, heading
end

local function facing(at: Vector3, heading: Vector3): CFrame
	local flat = Vector3.new(heading.X, 0, heading.Z)
	if flat.Magnitude < 1e-3 then
		return CFrame.new(at)
	end
	return CFrame.lookAt(at, at + flat.Unit)
end

-- The ducklings a leader's masks want in line now, the homecomings and the joins: the first sync
-- of a leader places its line with no hop.
local function syncLeader(leader: Leader, found: number, home: number, seeded: boolean)
	local feet = feetOf(leader.player)
	for index = 1, Ducks.Count do
		local duck = leader.ducks[index]
		local wanted = has(found, index) and not has(home, index)
		local wentHome = has(home, index) and not has(leader.home, index)
		if
			duck
			and wentHome
			and seeded
			and duck.state ~= STATE.Homing
			and duck.state ~= STATE.Fading
		then
			duck.state = STATE.Homing
			duck.from = duck.feet
			duck.startAt = os.clock()
		elseif
			duck
			and not wanted
			and duck.state ~= STATE.Homing
			and duck.state ~= STATE.Fading
		then
			leader.ducks[index] = nil
			dropDuck(duck)
		elseif duck == nil and wanted and feet then
			local hidden = if leader.player == localPlayer then _hidden[index] else nil
			local start = if hidden then hidden.duck.feet else CFrame.new(feet)
			local joined = newDuck(index, start, if seeded then STATE.Joining else STATE.Following)
			if joined then
				leader.ducks[index] = joined
				if seeded then
					Fx.burst("DuckHop", start)
				end
			end
			if hidden then
				dropHidden(index)
			end
		end
	end
	leader.found, leader.home = found, home
end

local function ensureLeader(player: Player): (Leader, boolean)
	local leader = _leaders[player]
	if leader then
		return leader, true
	end
	local fresh: Leader = {
		player = player,
		ducks = {},
		trail = {},
		found = 0,
		home = 0,
		airborne = false,
		moving = false,
	}
	_leaders[player] = fresh
	return fresh, false
end

local function syncLocal()
	if not _open then
		return
	end
	local ducks = ClientState.ducks()
	local leader, seeded = ensureLeader(localPlayer)
	syncLeader(leader, ducks.found, ducks.home, seeded)
end

-- The sign and the moments --------------------------------------------------------------------------

local function nestLabel(): TextLabel?
	for _, sign in CollectionService:GetTagged(Content.Tags.GameSign) do
		if sign:GetAttribute(Attr.GameId) == GAME_ID then
			return ClientState.find(sign:FindFirstChild(SIGN_GUI), COUNT_LABEL, "TextLabel")
		end
	end
	return nil
end

local function renderNest(home: number)
	local label = nestLabel()
	if label == nil then
		return
	end
	local text =
		string.format(Content.Text.NestCount, tostring(countOf(home)), tostring(Ducks.Count))
	if label.Text ~= text or _countText ~= text then
		_countText = text
		label.Text = text
	end
end

-- Row 36: the find's count over the duckling as it joins, with DuckJoin.
local function onFound(a: number?, b: number?, _c: number?, _d: number?)
	local index = ClientState.whole(a, 1, Ducks.Count)
	local foundToday = ClientState.whole(b, 0, Ducks.Count)
	if index == nil or foundToday == nil then
		return
	end
	syncLocal()
	Sfx.play("DuckJoin")
	local leader = _leaders[localPlayer]
	local duck = if leader then leader.ducks[index] else nil
	local over = if duck then duck.part else ClientState.root()
	if over then
		Fx.float(
			over,
			ClientState.copy("DuckCount", { n = foundToday, total = Ducks.Count }),
			Motion.FloatSeconds,
			FLOAT_STUDS
		)
	end
end

-- Row 37: the homecoming's splash once, and a parade's cheer once, however often it arrives.
local function onHome(_a: number?, b: number?, _c: number?, _d: number?)
	syncLocal()
	local ducks = ClientState.ducks()
	local key = ducks.day .. ":" .. ducks.home
	local mother = motherPoint()
	if mother and not _homeShown[key] then
		_homeShown[key] = true
		Sfx.playAt("CountryQuack", mother)
		Fx.burst("WaterSplash", mother, HOME_SPLASH)
		Fx.burst("PondRipple", mother)
	end
	if b == 1 and mother and not _paraded[key] then
		_paraded[key] = true
		local nest = nestLabel()
		local sign = if nest then nest:FindFirstAncestorWhichIsA("BasePart") else nil
		local over: BasePart? = if sign and sign:IsA("BasePart") then sign else ClientState.root()
		if over then
			Fx.float(over, ClientState.copy("DuckParade"), Motion.FloatSeconds, FLOAT_STUDS)
		end
		Sfx.playAt("Claps", mother)
		Fx.burst("Confetti", mother, PARADE_CONFETTI)
	end
end

-- The keepsake (Drop 5.1, S6) ----------------------------------------------------------------------

-- A patch's Gate.ArrivalPoint (the model tagged Patch with that PatchIndex), or nil.
local function arrivalOf(patchIndex: number): BasePart?
	for _, patch in CollectionService:GetTagged(Content.Tags.Patch) do
		if patch:GetAttribute(Attr.PatchIndex) == patchIndex then
			local node: Instance? = patch
			for _, name in ARRIVAL_PATH do
				node = if node then node:FindFirstChild(name) else nil
			end
			return if node and node:IsA("BasePart") then node else nil
		end
	end
	return nil
end

-- The floor under a point: the first collidable top of the map or the Terrain within
-- FLOOR_DROP_STUDS below it, or nil.
local function floorUnder(from: Vector3): Vector3?
	local map = workspace:FindFirstChild("Map")
	_floorParams.FilterDescendantsInstances = if map
		then { map, workspace.Terrain }
		else { workspace.Terrain }
	local hit = workspace:Raycast(from, Vector3.new(0, -FLOOR_DROP_STUDS, 0), _floorParams)
	return if hit then hit.Position else nil
end

-- A player's keepsake at their patch's gate: the loop's points in the ArrivalPoint's frame, each
-- set down on the floor under it (the arrival's own floor for a point with none), or nil.
local function newKeepsake(player: Player, patchIndex: number, arrival: BasePart): Keepsake?
	local template, folder = _keepsakeTemplate, _folder
	if template == nil or folder == nil then
		return nil
	end
	local lift = Vector3.new(0, FLOOR_LIFT_STUDS, 0)
	local home = floorUnder(arrival.Position + lift)
	local corners: { Vector3 } = {}
	for _, point in Ducks.KeepsakeLoop do
		local at = arrival.CFrame:PointToWorldSpace(Vector3.new(point[1], 0, point[2]))
		local floor = floorUnder(at + lift) or home
		if floor == nil then
			return nil
		end
		table.insert(corners, Vector3.new(at.X, floor.Y, at.Z))
	end
	local distances: { number } = {}
	local total = 0
	for index, corner in corners do
		table.insert(distances, total)
		total += (corners[index % #corners + 1] - corner).Magnitude
	end
	if #corners < 2 or total <= 0 then
		return nil
	end
	local part = template:Clone()
	part.Name = string.format(KEEPSAKE_NAME, player.UserId)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CFrame = CFrame.new(corners[1]) * _keepsakeInverse
	part.Parent = folder
	return {
		patchIndex = patchIndex,
		part = part,
		corners = corners,
		along = distances,
		total = total,
	}
end

-- The point distance studs round a keepsake's loop from its first point (wrapped either way).
local function loopPoint(keepsake: Keepsake, distance: number): Vector3
	local corners, distances = keepsake.corners, keepsake.along
	local at = distance % keepsake.total
	for index = #corners, 1, -1 do
		if at >= distances[index] then
			local ends = if index == #corners then keepsake.total else distances[index + 1]
			local length = ends - distances[index]
			local share = if length > 0 then (at - distances[index]) / length else 0
			return corners[index]:Lerp(corners[index % #corners + 1], share)
		end
	end
	return corners[1]
end

-- The keepsake's feet now: round its loop at Ducks.KeepsakeStudsPerSecond on server time (the same
-- on every client), turning through each corner, waddling as a follower does.
local function keepsakeFeet(keepsake: Keepsake, now: number, serverNow: number): CFrame
	local distance = serverNow * Ducks.KeepsakeStudsPerSecond
	local ahead = loopPoint(keepsake, distance + TURN_STUDS)
	local behind = loopPoint(keepsake, distance - TURN_STUDS)
	local sway = math.rad(Ducks.WaddleDegrees) * math.sin(2 * math.pi * now / Ducks.WaddleSeconds)
	return facing(loopPoint(keepsake, distance), ahead - behind) * CFrame.Angles(0, 0, sway)
end

-- Once a second: a keepsake for each player who holds one (DuckKeepsake true) and a patch whose
-- gate is within Fair.ParadeWithinStuds of the camera; one whose owner moved, left or went far
-- goes. None while Drop 5.1 is dark.
local function syncKeepsakes()
	local eye = workspace.CurrentCamera.CFrame.Position
	local open = Balance.Fair.Drop51Open == true
	for _, player in Players:GetPlayers() do
		local patchIndex =
			ClientState.whole(player:GetAttribute(Attr.PatchIndex), 1, Balance.Garden.PatchCount)
		local held = open and player:GetAttribute(Attr.DuckKeepsake) == true
		local arrival = if patchIndex and held then arrivalOf(patchIndex) else nil
		local near = arrival ~= nil and (arrival.Position - eye).Magnitude <= Fair.ParadeWithinStuds
		local kept = _keepsakes[player]
		if kept and (not near or kept.patchIndex ~= patchIndex) then
			dropKeepsake(player)
			kept = nil
		end
		if near and kept == nil and arrival and patchIndex then
			local made = newKeepsake(player, patchIndex, arrival)
			if made then
				_keepsakes[player] = made
			end
		end
	end
	for player in _keepsakes do
		if player.Parent ~= Players then
			dropKeepsake(player)
		end
	end
end

-- The grant's notice, once a session: the own DuckKeepsake turning true after the join published
-- it (that publish carries DuckFullDays too, and shows what the profile already held).
local function noteKeepsake()
	local held = localPlayer:GetAttribute(Attr.DuckKeepsake) == true
	if _keepsakeSeen == nil then
		if localPlayer:GetAttribute(Attr.DuckFullDays) ~= nil then
			_keepsakeSeen = held
		end
		return
	end
	if not held or _keepsakeSeen then
		return
	end
	_keepsakeSeen = true
	Notify.notice(
		ClientState.copy(KEEPSAKE_NOTICE),
		ClientState.itemImage(KEEPSAKE_PICTURE),
		function(_portrait: GuiObject?)
			Sfx.play("DuckJoin")
			local own = _keepsakes[localPlayer]
			if own then
				Fx.burst("DuckHop", own.part.Position, KEEPSAKE_HOP)
			end
		end
	)
end

-- Steps -------------------------------------------------------------------------------------------

local function stepPeeps(now: number, root: BasePart?)
	for _, hidden in _hidden do
		local peep = hidden.peep
		if peep then
			local near = root ~= nil
				and (root.Position - hidden.spot.WorldPosition).Magnitude <= Ducks.PeepStuds
			if peep.showing and now >= peep.hideAt then
				peep.showing = false
				local pop = peep.pop
				if pop then
					Fx.tween(pop, "leave", { Scale = MIN_POP })
				end
				task.delay(Motion.LeaveSeconds, function()
					if not peep.showing then
						peep.gui.Enabled = false
					end
				end)
			elseif not peep.showing and near and now >= peep.nextAt then
				peep.showing = true
				peep.hideAt = now + Ducks.PeepHoldSeconds
				local low, high = Ducks.PeepEverySeconds[1], Ducks.PeepEverySeconds[2]
				peep.nextAt = now + Ducks.PeepHoldSeconds + _random:NextNumber(low, high)
				peep.gui.Enabled = true
				Fx.popIn(peep.pop, MIN_POP)
				Sfx.playAt("DucklingPeep", hidden.spot.WorldPosition, { rollOff = Ducks.PeepStuds })
			end
		end
	end
end

-- A leader's path: a breadcrumb every half a gap while it walks, none while it plays a round or
-- sits (234b #7: a finished rider stays seated on the boat until Done; a bench seats too). Drop
-- 5.1 (#116): a leader with ducklings in line leaves it on the water's surface where it wades.
local function stepTrail(leader: Leader): Vector3?
	local feet = feetOf(leader.player)
	if feet == nil then
		return nil
	elseif next(leader.ducks) ~= nil then
		feet = onSurface(feet)
	end
	local humanoid = humanoidOf(leader.player)
	-- FloorMaterial is the owner's own (it does not replicate): only the local player's line hops
	leader.airborne = leader.player == localPlayer
		and humanoid ~= nil
		and humanoid.FloorMaterial == AIR
	local playing = leader.player:GetAttribute(Attr.FairRound)
	local seated = humanoid ~= nil and humanoid.Sit
	if (typeof(playing) == "string" and playing ~= "") or seated then
		leader.moving = false
		return nil -- the ducklings wait at the game's edge, or by the seat
	end
	local newest = leader.trail[1]
	local gap = Ducks.FollowGapStuds
	leader.moving = newest == nil or (feet - newest).Magnitude >= gap * TRAIL_STEP_SHARE
	if leader.moving then
		table.insert(leader.trail, 1, feet)
		local keep = math.ceil((Ducks.Count + TRAIL_SPARE) / TRAIL_STEP_SHARE)
		while #leader.trail > keep do
			table.remove(leader.trail)
		end
	end
	return feet
end

local function stepLeader(leader: Leader, now: number, parts: { BasePart }, frames: { CFrame })
	local feet = stepTrail(leader)
	local slot = 0
	local mother = motherPoint()
	for index = 1, Ducks.Count do
		local duck = leader.ducks[index]
		if duck then
			if duck.state == STATE.Following or duck.state == STATE.Joining then
				slot += 1
				-- Drop 5.1 (234b #7): a line that waits (no feet: a round, a seat) holds where it
				-- is, a duckling hopping in finishing its hop at its spot; nothing lifts it further
				local target = if duck.state == STATE.Joining then duck.from else duck.feet
				if feet then
					local at, heading = along(leader, feet, slot * Ducks.FollowGapStuds)
					target = facing(at, heading)
				end
				if duck.state == STATE.Joining then
					local share = math.clamp((now - duck.startAt) / Motion.SettleSeconds, 0, 1)
					local lift = Ducks.JoinHopStuds * math.sin(math.pi * share)
					duck.feet = duck.from:Lerp(target, share) + Vector3.new(0, lift, 0)
					if share >= 1 then
						duck.state = STATE.Following
					end
				else
					local lift = if leader.airborne and feet ~= nil
						then Ducks.JoinHopStuds * math.abs(
							math.sin(math.pi * now / Ducks.WaddleSeconds)
						)
						else 0
					local sway = if leader.moving
						then math.rad(Ducks.WaddleDegrees) * math.sin(
							2 * math.pi * now / Ducks.WaddleSeconds
						)
						else 0
					duck.feet = target * CFrame.Angles(0, 0, sway) + Vector3.new(0, lift, 0)
				end
			elseif duck.state == STATE.Homing then
				local share = math.clamp((now - duck.startAt) / Ducks.HomeHopSeconds, 0, 1)
				local to = if mother then mother else duck.from.Position
				local at = duck.from.Position:Lerp(to, share)
				local lift = Ducks.JoinHopStuds * math.sin(math.pi * share)
				duck.feet = facing(at + Vector3.new(0, lift, 0), to - duck.from.Position)
				if share >= 1 then
					duck.state = STATE.Fading
					duck.startAt = now
				end
			elseif duck.state == STATE.Fading then
				local share = math.clamp((now - duck.startAt) / Motion.LeaveSeconds, 0, 1)
				duck.part.Transparency = share
				if share >= 1 then
					leader.ducks[index] = nil
					dropDuck(duck)
				end
			end
			if leader.ducks[index] then
				table.insert(parts, duck.part)
				table.insert(frames, duck.feet * _pivotInverse)
			end
		end
	end
end

-- Every frame (FairClient's render steps): the lines, the joins, the homecomings, the keepsakes
-- (Drop 5.1) and the peeps.
function Ducklings.onRender(_dt: number)
	if not _open then
		return
	end
	local now = os.clock()
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	for _, leader in _leaders do
		stepLeader(leader, now, parts, frames)
	end
	local serverNow = ClientState.serverNow()
	for _, keepsake in _keepsakes do
		table.insert(parts, keepsake.part)
		table.insert(frames, keepsakeFeet(keepsake, now, serverNow) * _keepsakeInverse)
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	stepPeeps(now, ClientState.root())
end

-- Once per server second: the switch, the day, the spots, the hidden ducklings, who is in range,
-- every line's masks, the keepsakes and the grant's notice (Drop 5.1), the nest's count and the
-- hook.
function Ducklings.onSecond(_dt: number)
	local shared = ClientState.fairShared()
	local ducks = ClientState.ducks()
	local open = shared.open and ducks.day > 0
	if not open then
		if _open then
			_open = false
			clearAll()
		end
		return
	end
	if not _open or ducks.day ~= _day then
		clearAll()
		_day = ducks.day
		refreshSpots()
	end
	_open = true
	local root = ClientState.root()
	for _, player in Players:GetPlayers() do
		local other = rootOf(player)
		local inRange = player == localPlayer
			or (
				root ~= nil
				and other ~= nil
				and (root.Position - other.Position).Magnitude <= Fair.ParadeWithinStuds
			)
		if inRange then
			local leader, seeded = ensureLeader(player)
			local found = if player == localPlayer
				then ducks.found
				else maskOf(player, Attr.DucksFound)
			local home = if player == localPlayer
				then ducks.home
				else maskOf(player, Attr.DucksHome)
			syncLeader(leader, found, home, seeded)
		else
			dropLeader(player)
		end
	end
	for player in _leaders do
		if player.Parent ~= Players then
			dropLeader(player)
		end
	end
	-- after the lines, so a find this second hops from its spot
	syncHidden(ducks.found, ducks.spots)
	syncKeepsakes()
	noteKeepsake()
	renderNest(ducks.home)
	local drawn = 0
	for _ in _hidden do
		drawn += 1
	end
	for _, leader in _leaders do
		for _ in leader.ducks do
			drawn += 1
		end
	end
	for _ in _keepsakes do
		drawn += 1
	end
	local games = _games
	if games then
		ClientState.setHook(games, DRAWN_HOOK, drawn)
	end
end

function Ducklings.init(games: Folder)
	_games = games
	local assets = ClientState.need(ReplicatedStorage, "Assets", "Folder")
	local gamesAssets = ClientState.find(assets, "Games", "Folder")
	local template: BasePart? = ClientState.find(gamesAssets, "Duckling", "BasePart")
	if template == nil then
		warn("Ducklings: Assets.Games.Duckling is missing; no duckling is drawn")
		return
	end
	_template = template
	_pivotInverse = template.PivotOffset:Inverse()
	local keepsake: BasePart = ClientState.find(gamesAssets, KEEPSAKE_TEMPLATE, "BasePart")
		or template
	_keepsakeTemplate = keepsake
	_keepsakeInverse = keepsake.PivotOffset:Inverse()
	_peepTemplate =
		ClientState.find(ClientState.find(assets, "Ui", "Folder"), "DuckPeep", "BillboardGui")
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = games
	_folder = folder
	ClientState.setHook(games, DRAWN_HOOK, 0)
	Notify.register("DuckFound", onFound)
	Notify.register("DucksHome", onHome)
	Players.PlayerRemoving:Connect(function(player: Player)
		dropLeader(player)
		dropKeepsake(player) -- Drop 5.1 (S6)
	end)
end

return Ducklings
