assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-26-polish-drop51.luau (world-builder, giant-pumpkin v2 Drop 5.1, report 241; Edit via execute_luau) -- the world polish of the Game Master's list, each item one piece of the switch (reversible, recorded):
--   B09  #86  the notch at Patch 1's north-east corner on the North Walk, closed
--   B10  #98  the seed stall's four display crates, solid
--   B11  #111 Pip's two lane marks, 0.5 stud back from the counter
--   B12  #85  the seed stall's E reach (the world half)
--   (B13, the Tractor Pull signpost board's picture, was built and RETIRED: it is part of B04's board row now, see the end of this file)
-- Load it after d5-25-pieces-drop51.luau and before the switch (or on its own into a session that holds the switch): it registers and changes nothing in the place. Apply with
-- _G.D5Install.run("apply", nil, { "B09", "B10", "B11", "B12" }), undo with run("undo", nil, { ... }).
local L = (_G :: any).D5Lib
assert(L, "load world/d5-20-lib.luau first (and the files after it, up to d5-25)")

local ATTPOS = L.ATTPOS
local POS = L.POS
local PROP = L.PROP
local V3 = L.V3
local piece = L.piece

-- B09, #86 (reports/v2/171 #1): between Patch1.FenceRun_FrontLeft (the fence at z -49..-48, south), Patch1.Decor.LanternPost_01.Post (x -36..-35, west) and Hub.Decor.RecordsBoardRearFill (x -30..-14, east)
-- stands a 5 x 1.5 pocket of the walk (x -35..-30, z -48..-46.5), open only to the north: a player who walks into it is wedged and the camera sits behind the rails. The fill is the invisible solid that keeps
-- players behind the Records Board; it grows 5 studs west to the post (x -35..-14, same z and height), so the pocket is filled like the rest of the board's rear and nothing else moves. 0 parts.
local FILL = "Hub/Decor/RecordsBoardRearFill"
piece({
	id = "B09", stage = "B", name = "Patch 1 notch closed (#86)", delta = {},
	src = "buglist #86: Hub.Decor.RecordsBoardRearFill (invisible, solid) grows from x -30..-14 to x -35..-14 (Size 16 x 5 x 3 -> 21 x 5 x 3, centre x -22 -> -24.5), so the pocket between it, Patch1.FenceRun_FrontLeft and LanternPost_01 at (-32.8, -47.2) is closed: 0 parts",
	rows = {
		PROP(FILL, "Size", V3(16, 5, 3), V3(21, 5, 3)),
		POS(FILL, V3(-22, 3.5, -48), V3(-24.5, 3.5, -48)),
	},
})

-- B10, #98 (reports/v2/194c #5): the four display crates on the seed stall's counter (Hub.SeedStall.Crates.Crate1..4, 1.5 x 1.5 x 2, y 4.0..5.5, top 5.5 above the mat) were walk-through, 3.0 to 3.4 studs from
-- R01's path at the stall front: B5's rule is that a prop a player can walk into collides. They stand on the counter (x -39, z -2.25..2.25), so solid they stop nobody who was not already stopped by the counter. 0 parts.
local crateRows: { any } = {}
for i = 1, 4 do
	table.insert(crateRows, PROP("Hub/SeedStall/Crates/Crate" .. i, "CanCollide", false, true))
end
piece({
	id = "B10", stage = "B", name = "Seed stall crates solid (#98)", delta = {},
	src = "buglist #98: Hub.SeedStall.Crates.Crate1..4 CanCollide false -> true (B5: any prop a player can walk into collides; they stand on the counter, 3.0-3.4 studs from R01's path): 0 parts",
	rows = crateRows,
})

-- B11, #111 (reports/v2/210 #1): Pip's voxel arms reach 2.41 studs sideways from his pivot, his lane (KEEPER_LANE_HOME (-42.1, 1, 0) and KEEPER_LANE_END (-42.1, 1, 5.2), CatMark attachments on Hub.WestYard) runs 2.10
-- behind the counter's back face (x -40.00): his counter-side hand sat up to 0.22 inside the counter. Both marks move back to x -42.6 (z 0 and 5.2 kept, yaw 180 kept: an attachment's rotation is kept), which leaves 0.19
-- studs clear. The same two rows are in art/board-cat/marks.json and world/d414-90-cat-install.luau's table. 0 parts.
piece({
	id = "B11", stage = "B", name = "Pip's lane marks back (#111)", delta = {},
	src = "buglist #111: Hub.WestYard.KEEPER_LANE_HOME and KEEPER_LANE_END (CatMark attachments) x -42.1 -> -42.6, z 0 and 5.2 and yaw 180 kept: 0 parts",
	rows = {
		ATTPOS("Hub/WestYard/KEEPER_LANE_HOME", V3(-42.1, 1, 0), V3(-42.6, 1, 0)),
		ATTPOS("Hub/WestYard/KEEPER_LANE_END", V3(-42.1, 1, 5.2), V3(-42.6, 1, 5.2)),
	},
})

-- B12, #85 (reports/v2/171 #3 and blind play 218): the world half. The stall opens (ActionBubble.chooseFocus) when the player is within Balance.Stall.OpenStuds (15, flat) of Hub.SeedStall.CustomerMark (-35, 1.1, 0)
-- AND within the ShopPrompt's MaxActivationDistance (3D, from the Counter's centre (-39, 2.5, 0); inShopReach reads the property, so the world sets it). The failing approaches from the booth's north-west corner
-- ((-42.5, -13.1): 15.1 from the mark, 13.7 from the counter; (-45, -16): 18.9 and 17.2) are outside the first and, at (-45, -16), the second. The trail itself ends on the counter front (Edit-mode path from
-- the plot: ... (-30, -10) (-32, -6) (-33, -3) (-35, 0)), so no pad moves. The ShopPrompt reach goes from 15 to 20, which changes nothing while OpenStuds is 15 (the prompt is only enabled in Stall mode) and lets a
-- raise of Balance.Stall.OpenStuds to 20 (the scripter's half: it covers (-45, -16) with 1.1 to spare) work without another world edit. 0 parts.
piece({
	id = "B12", stage = "B", name = "Seed stall E reach 20 (#85)", delta = {},
	src = "buglist #85: Hub.SeedStall.Counter.ShopPrompt MaxActivationDistance 15 -> 20 (the world half; Balance.Stall.OpenStuds 15 -> 20 is the scripter's): 0 parts",
	rows = { PROP("Hub/SeedStall/Counter/ShopPrompt", "MaxActivationDistance", 15, 20) },
})

-- B13 (the Tractor Pull board's picture, found in play, report 241) is RETIRED: its two PROP rows sat on a unit that B04 parks, so the switch read it BAD whenever B04 was undone and a whole-stage apply
-- after a whole-stage undo (d5-91) would have stopped at its preflight. The picture (Portraits.Game_pull, rbxassetid://136864647400173) is set by the board row's onInstall in d5-25, together with the dark faces.

local nB = 0
for _, p in L.PIECES do
	if p.stage == "B" then
		nB += 1
	end
end
return string.format("d5-26: B09 to B12 registered; %d stage B pieces in all. Next: world/d5-90-install.luau (apply with ONLY = { \"B09\", \"B10\", \"B11\", \"B12\" })", nB)
