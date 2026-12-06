assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-91-roundtrip.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D41Install (d41-90) and _G.D4Inv (d4-63))
-- The round trip of the task, in ONE call so that the world is undone for seconds, not for the length of five calls (the Drop 4.1 world is shared with the luau-scripter and the experience-designer):
--   1 d41-90 undo   2 a whole-Map inventory of the undone world, kept in _G.D4Inv.snapshots.undone (read out afterwards one page per call; compare with world/d4-1-baseline.json)   3 d41-90 apply again
-- Returns the three outputs. The undone snapshot is the claim: "afterwards the Map inventory equals the baseline".
-- (Run again, unchanged, by fix round 3 of report 159 after d41-167 had put the 83-row table into the cached module: "marks: 79 destroyed" ... "undone: 4190 entries, 5 pages" ... "marks: 83 FolkMark attachments (16 on
-- Workspace.Terrain, 67 on Map floor parts)", 0.7 s; the five pages compared with world/d4-1-baseline.json: ROUND TRIP: EQUAL.)
local D: any = (_G :: any).D41Install
local I: any = (_G :: any).D4Inv
assert(D and I, "load d41-90-install.luau and d4-63-inventory-pages.luau first")
local out = {}
local t0 = os.clock()
table.insert(out, "UNDO\n" .. D.run("undo"))
table.insert(out, string.format("SNAPSHOT (%.1f s after the undo started) %s", os.clock() - t0, I.take("undone")))
table.insert(out, "APPLY\n" .. D.run("apply"))
table.insert(out, string.format("round trip took %.1f s", os.clock() - t0))
return table.concat(out, "\n---\n")
