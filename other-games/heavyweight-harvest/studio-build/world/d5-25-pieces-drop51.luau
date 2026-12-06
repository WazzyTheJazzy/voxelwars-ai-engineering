assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-25-pieces-drop51.luau (world-builder, giant-pumpkin v2 Drop 5.1 "The Tractor Pull and Kite Hill", report 241; Edit via execute_luau) -- the pieces of Drop 5.1: B04 (the pull lanes, S1), B07 (the kite game,
-- S2) and B14 (the trailer ride spot, S3, report 239 section 5.3), MOVED here from d5-23-pieces-b.luau with one change each (the GameStart marks stand 4 studs above the ground, see START_MARK_LIFT). The release's polish pieces (B09 on) are world/d5-26-polish-drop51.luau.
-- Load it after d5-23-pieces-b.luau and before the switch (world/d5-90-install.luau), or on its own into a session that already holds the switch: it registers (a piece with the same id is replaced) and changes
-- nothing in the place. B04 and B07 are applied through the switch with ONLY = { "B04", "B07" } (d5-90's HOLD table keeps them out of a stage selection until the follow-up empties it).
local L = (_G :: any).D5Lib
assert(L, "load world/d5-20-lib.luau first (and d5-22-models, d5-12-terrain before it, d5-21, d5-24 and d5-23 after it)")

local ATTPOS = L.ATTPOS
local BOX = L.BOX
local EXPORT = L.EXPORT
local NEW = L.NEW
local PRECISE = L.PRECISE
local POSE = L.POSE
local V3 = L.V3
local addPrompt = L.addPrompt
local attach = L.attach
local dropDoubled = L.dropDoubled
local dropParts = L.dropParts
local floorAt = L.floorAt
local mergeParts = L.mergeParts
local newPart = L.newPart
local piece = L.piece
local place = L.place
local scratch = L.scratch
local solo = L.solo

-- GM ruling (report 241, from the play-through of 25 Oct): a ProximityPrompt shows only while its point is ON SCREEN. The guess stand's anchor, 1 stud above the ground, fell below a close camera's bottom
-- edge and E did nothing; it stands at y 4.0 now (about root height). Every GameStart mark of a new place therefore sits START_MARK_LIFT studs above the ground the player stands on (the architecture's
-- table says y 1 for the pull lanes' marks and 1.5 above the summit for the kite stand's). The mark's x and z are the architecture's; the lane marks double as the lanes' start points, so a reader that needs
-- the lane's ground takes x and z from the mark and y from the lane's Exit mark (y 1) or a ray.
local START_MARK_LIFT = 4.0
local function aboveGround(x: number, z: number, fromY: number): number
	local pos = floorAt(x, z, fromY)
	return math.floor((pos.Y + START_MARK_LIFT) * 100 + 0.5) / 100
end

local function unitFolder(name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = scratch()
	return f
end
local function gameStart(host: BasePart, name: string, pos: Vector3, gameId: string, lane: number?): Attachment
	local attrs: { [string]: any } = { GameId = gameId }
	if lane then
		attrs.Lane = lane
	end
	local a = attach(host, name, pos, nil, { "GameStart" }, attrs)
	addPrompt(a, "StartPrompt")
	return a
end

-- ---------------------------------------------------------------- the pull lanes (Countryside.Near.PullLanes): chalk, three tractors and sleds, boards, bunting, the sign
local PULL_Z = { -126, -134, -142 }
local function buildPullLanes(): Instance
	local folder = unitFolder("PullLanes")
	local chalk = solo("ChalkLines", "ChalkLines", CFrame.new(41, 0, -134), { collision = BOX, cc = false, cq = false, ct = false, shadow = false, parent = folder })
	for k, z in PULL_Z do
		gameStart(chalk, "Lane" .. k .. "Start", V3(70, aboveGround(70, z, 12), z), "pull", k)
		attach(chalk, "Lane" .. k .. "Exit", V3(74, 1, z), nil, nil, nil)
	end
	-- the pull camera, re-aimed from (40, 12, -112) looking -Z so every lane's whole pull (x 9.75..70), the bunting and the figures stay in frame at aspects 1.33 to 2.16 (reports 255 #2 and 257; undo: d51-257-pull-camera.luau)
	attach(chalk, "GameCamera", V3(40, 28, -95.5), V3(0, -0.38, -1), nil, nil)
	for k, z in PULL_Z do
		-- the static tractor: Body with Trim merged, and the Wheels (2 unions). The promoted Meshy v2 model (report 190, 3.5 x 4 x 4.5 studs, nose at -Z, 0.5 grid) doubles no cell, so dropDoubled
		-- removes nothing: it stays as a guard (the wheels would win any cell the body doubled). Its footprint at pivot (62, 0, laneZ) turned 90 degrees is x 59.75..64.25, z laneZ +-1.75: 0.75
		-- studs in front of the sled's nose (x 65.0), 2.0 inside each chalk line and 4.5 from the next lane's tractor.
		place("PedalTractor", {
			pivot = CFrame.new(62, 0, z) * CFrame.Angles(0, math.rad(90), 0),
			name = "Tractor" .. k,
			parent = folder,
			mutate = function(m: any)
				mergeParts(m, "Body", { "Trim" })
				dropDoubled(m, "Body")
			end,
			expect = { "Body", "Wheels" },
			flags = { Body = { CanCollide = true }, Wheels = { CanCollide = true } },
		})
		-- the static sled: the Sled part only (the pumpkins on it are the client's)
		place("PullSled", {
			pivot = CFrame.new(67.5, 0, z) * CFrame.Angles(0, math.rad(90), 0),
			name = "Sled" .. k,
			parent = folder,
			mutate = function(m: any)
				dropParts(m, { "Load" })
			end,
			expect = { "Sled" },
			flags = { Sled = { CanCollide = true } },
		})
	end
	-- the distance marks are chalk on the ground now (report 190b #1, 187d): five cross-lines and the figures 10..40, one union at the same pivot, inert like ChalkLines (no collision, no query, no shadow, no
	-- Precise), so the part count is unchanged. It spans x 15.75..57.75, z -146..-119, 0.1 stud over the Mud.
	solo("DistanceBoards", "DistanceBoards", CFrame.new(36, 0, -121.5), { collision = BOX, cc = false, cq = false, ct = false, shadow = false, parent = folder })
	-- the bunting is raised (190b #2, 187d): posts 10 tall, cord y 9..9.5, pennants y 8..9, so a seated rider's head (about y 6.1) clears the lowest tip by 1.9. The two posts stand 26 studs apart in one
	-- union: Precise keeps the gap between them open (a Box union would be one long invisible wall)
	place("FullPullBunting", { pivot = CFrame.new(16, 0, -134), name = "FullPullBunting", parent = folder, expect = { "Pennants", "Posts" }, collision = { Posts = PRECISE }, flags = { Posts = { CanCollide = true }, Pennants = { CanCollide = false } } })
	-- the PullSign (layout plan G4): on the ground (centre y 2), facing -X toward the lanes, flush with the corn ring's west face (x 79.25: a 0.25 gap), 4.6 studs east of Lane2Exit (74, 1, -134)
	newPart("PullSign", V3(6, 4, 0.4), CFrame.new(78.8, 2, -134) * CFrame.Angles(0, math.rad(90), 0), "#f3e3c3", { cc = true, tags = { "GameSign" }, attrs = { GameId = "pull" }, parent = folder })
	return folder
end

-- the Tractor Pull signpost board: d5-21's A16 hands its NEW row over (EXPORT.pullBoardRow) while PULL_BOARD_WITH_B04 is true; B04 installs the unit staged in Drop5Stage.New, or builds it (Hub +1)
local b04Delta: { [string]: number } = { ["Countryside/Near"] = 14 }
local b04Rows: { any } = {
	NEW("Countryside/Near/PullLanes", buildPullLanes),
	ATTPOS("Countryside/Near/Routes/TractorRoute/W01", V3(12, 0, -116), V3(26, 0, -153)),
	ATTPOS("Countryside/Near/Routes/TractorRoute/W02", V3(64, 0, -116), V3(68, 0, -153)),
	POSE("Countryside/Near/Animals/Tractor", CFrame.new(12, 0, -116) * CFrame.Angles(0, math.rad(-90), 0), CFrame.new(26, 0, -153) * CFrame.Angles(0, math.rad(-90), 0)),
}
if EXPORT.pullBoardRow then
	b04Delta["Hub"] = 1
	table.insert(b04Rows, EXPORT.pullBoardRow)
	-- report 239 section 2.3 (Game Master follow-up of 2026-10-26): the board is the one piece that would speak on a dark server ("Tractor Pull" pointing at a game that is off), so it goes in DARK: both
	-- SurfaceGuis Enabled false, which FairCardService (the scripter) turns on only for an enabled pull. The record is the board row's onInstall, which runs after the unit is installed, every time (the first
	-- apply, a re-apply from the stage, a rebuild). Two PROP rows (FrontGui.Enabled and BackGui.Enabled true -> false) were built first and the round trip found they cannot work in the switch: a PROP row
	-- on a unit that the SAME piece parks has no path while the piece is undone, so its probe reads BAD, the undo's last assertion ("the piece reads absent") fails and the apply's preflight refuses the piece.
	-- The same hook sets the board's picture, Portraits.Game_pull (the project's own upload, art/portraits/uploaded.json), which B13 did as two PROP rows and which has the same flaw: B13 read BAD whenever B04 was
	-- undone, so a whole-stage apply after a whole-stage undo (d5-91) would have stopped at its preflight. B13 is retired; the picture is part of the unit, as Board_Regatta and Board_Kite carry theirs.
	local PULL_PICTURE = "rbxassetid://136864647400173"
	EXPORT.pullBoardRow.onInstall = function(unit: Instance)
		for _, face in { "FrontGui", "BackGui" } do
			local gui = unit:FindFirstChild(face)
			if gui and gui:IsA("SurfaceGui") then
				gui.Enabled = false
				local pic = gui:FindFirstChild("Picture")
				if pic and pic:IsA("ImageLabel") then
					pic.Image = PULL_PICTURE
				end
			end
		end
	end
end
piece({
	id = "B04", stage = "B", name = "Pull lanes", after = "A16", delta = b04Delta, needs = { "ChalkLines", "PedalTractor", "PullSled", "DistanceBoards", "FullPullBunting" },
	src = "World Layout 'The pull lanes': ChalkLines (1, Lane1Start..3Start GameStart pull with StartPrompt, 4 studs above the ground (report 241), Lane1Exit..3, GameCamera), Tractor1..3 (Body + Wheels = 6), Sled1..3 (3), DistanceBoards (1: chalk on the ground, 190b #1), FullPullBunting (2: raised, 10-tall posts, 190b #2), PullSign (1): 14 parts; layout plan (192 G4): the PullSign at (78.8, 2, -134) facing -X, and the big tractor's lap moves to the north headland: TractorRoute W01 (12, 0, -116) -> (26, 0, -153) and W02 (64, 0, -116) -> (68, 0, -153) (CountrysideLife reads them by RouteIndex), and the static tractor model is posed at the new W01 (an addition of report 187e); plus the Tractor Pull signpost board Hub.Signpost.Board_Pull (1 part, Hub +1) while A16 hands it over, installed DARK and with its picture (both faces' SurfaceGui.Enabled false and Picture = Portraits.Game_pull, set by the board row's onInstall: report 239 2.3; B13 retired)",
	rows = b04Rows,
})

-- ---------------------------------------------------------------- Kite Hill's game (Countryside.Middle.KiteHill, units added to B05's folder): the stand with the start prompt, the flyer spots and the camera; the rack; the sign
local function buildKiteStand(): Instance
	local stand = solo("KiteStand", "KiteStand", CFrame.new(338, 24, 144), { collision = BOX, cc = true, cq = true, ct = false })
	gameStart(stand, "StartPromptAnchor", V3(337, aboveGround(337, 146, 40), 146), "kite", nil)
	for k = 1, 6 do
		attach(stand, "FlyerSpot" .. k, V3(338, 24.5, 152 + 4 * k), V3(1, 0, 0), nil, nil)
	end
	attach(stand, "GameCamera", V3(326, 30, 166), V3(1, 0.3, 0), nil, nil)
	return stand
end
-- the rack moves 3.75 studs east and collides (report 190b #3, 187d): pivot (341.75, 24, 144), so it spans x 336..347.5 against the stall's back (z 142.5..143) with its west post at the stall's west
-- corner, and the corridor x 330..336 from the steps' top (330, 151) to the KiteBench (334, 136) stays open. A frame with open space under its five kites: Precise, or a Box union would be a solid wall
local function buildKiteRack(): Instance
	return solo("KiteRack", "KiteRack", CFrame.new(341.75, 24, 144), { collision = PRECISE, cc = true, cq = true, ct = false })
end
-- the KiteSign (layout plan G5) leaves the summit for the hill's foot: (272, 2, 141), on the ground, facing -X toward the arriving track, 4.5 studs north-west of the first tread; the summit corridor stays empty
local function buildKiteSign(): Instance
	return newPart("KiteSign", V3(6, 4, 0.4), CFrame.new(272, 2, 141) * CFrame.Angles(0, math.rad(90), 0), "#f3e3c3", { cc = true, tags = { "GameSign" }, attrs = { GameId = "kite" } })
end
piece({
	id = "B07", stage = "B", name = "Kite Hill game (S2)", after = "B05", delta = { ["Countryside/Middle"] = 3 }, needs = { "KiteStand", "KiteRack" },
	src = "World Layout 'Kite Hill', the game's pieces: KiteStand (StartPromptAnchor GameStart kite with StartPrompt, 4 studs above the summit (report 241), FlyerSpot1..6, GameCamera), KiteRack (pivot (341.75, 24, 144): x 336..347.5, solid and Precise, 190b #3), KiteSign (GameSign kite, (272, 2, 141) at the hill's foot): 3 parts, units under B05's KiteHill folder",
	rows = {
		NEW("Countryside/Middle/KiteHill/KiteStand", buildKiteStand),
		NEW("Countryside/Middle/KiteHill/KiteRack", buildKiteRack),
		NEW("Countryside/Middle/KiteHill/KiteSign", buildKiteSign),
	},
})

-- ---------------------------------------------------------------- B14, S3: the trailer ride spot (report 239 section 5.3; d5-23's RIDE_SPOT row moved here, so B06's 21 seats are never re-applied)
-- An Attachment RideSpot on the big tractor's Trailer (Countryside.Near.Animals.Tractor.Trailer, the hay trailer, a part of the CountryMover model, so it travels with the tractor) at the Trailer's centre + (0, 2.4, 0),
-- tag RideSpot, holding a RidePrompt: addPrompt is Style Custom, E, ButtonX, MaxActivationDistance 12, RequiresLineOfSight false, HoldDuration 0, Enabled false (PropLife enables it only for the focused offer of an open
-- feature). 0 parts. The ids of the delta (B13 for S3, B14 for the beds) moved: B13 is the pull board's picture, and #97 is closed without a bed cut, so B14 is free and is this piece.
piece({
	id = "B14", stage = "B", name = "Trailer ride spot (S3)", delta = {},
	src = "report 239 5.3 (S3): Countryside.Near.Animals.Tractor.Trailer gets the Attachment RideSpot at the Trailer's centre + (0, 2.4, 0), tag RideSpot, with a RidePrompt (Style Custom, E, ButtonX, 12 studs, no line of sight, no hold, Enabled false): 0 parts",
	rows = {
		{
			kind = "child",
			parent = "Countryside/Near/Animals/Tractor/Trailer",
			name = "RideSpot",
			build = function(host: BasePart): Instance
				local a = attach(host, "RideSpot", host.Position + V3(0, 2.4, 0), nil, { "RideSpot" }, nil)
				addPrompt(a, "RidePrompt")
				return a
			end,
		},
	},
})

local nB = 0
for _, p in L.PIECES do
	if p.stage == "B" then
		nB += 1
	end
end
return string.format("d5-25: B04, B07 and B14 registered (B04 and B07 moved from d5-23, GameStart marks %g studs above the ground; B14 is S3's RideSpot); %d stage B pieces in all. Next: world/d5-90-install.luau (run apply with ONLY = { \"B04\", \"B07\", \"B14\" })", START_MARK_LIFT, nB)
