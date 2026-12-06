assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-91-roundtrip.luau (world-builder, giant-pumpkin v2 drop 5 step 0 DRAFT: written in the repo, never run in Studio; Edit via execute_luau; needs _G.D5Install (d5-90 and its files, d5-24-pieces-layout among them; the Boundary folder goes with the last boundary unit, so the undone Map inventory equals the baseline) and _G.D4Inv (d4-63))
-- The round trip, in ONE call so that the world is undone for seconds (the d41-91 pattern):
--   1 d5-90 undo of STAGE   2 a whole-Map inventory of the undone world, kept in _G.D4Inv.snapshots.undone (read out afterwards one page per call; compare with the baseline the Game Master took after
--   finalize41: world/d5-01-baseline.json, with tools/d3-inventory.mjs compare)   3 d5-90 apply of STAGE again (the staged units install without a rebuild)
-- The claim is the undone snapshot: "afterwards the Map inventory equals the baseline". The inventory records neither CanCollide nor CollisionFidelity, so the status line of each step is also returned.
-- STAGE "AB" proves the whole install; "A" after stage A alone (Drop 4.1.2: d5-90's HOLD leaves A04, A05 and A16 out of both the undo and the apply, so the round trip is exactly the 25 pieces that were applied).
-- An undo that stops half way (a PARTIAL piece) is an error that names it: undo it with ONLY = { id } and read the status.
-- Report 194 (the Studio run): the first round trip read 2 differences, the Canopy pivots of AutumnTreeNew_09 and AutumnTreeNew_03 (10 studs off their trunks): A21 and A25 had been applied BEFORE A03, so A03 parked the
-- original canopies at the moved places and the registry-order undo (A21, A25, then A03) returned them there. A21 and A25 now declare after = "A03" (d5-24), so that order cannot be applied; the parked
-- canopies were put back by hand and the second round trip read EQUAL (4257 entries, terrain cells 1513198 -> 1513404 -> 1513198 -> 1513404).
local STAGE = "A"
local D: any = (_G :: any).D5Install
local I: any = (_G :: any).D4Inv
assert(D and I, "load d5-90-install.luau (with d5-20-lib, d5-21-pieces-a, d5-24-pieces-layout and d5-23-pieces-b) and d4-63-inventory-pages.luau first")
local out = {}
local t0 = os.clock()
table.insert(out, "UNDO\n" .. D.run("undo", STAGE))
table.insert(out, string.format("SNAPSHOT (%.1f s after the undo started) %s", os.clock() - t0, I.take("undone")))
table.insert(out, "APPLY\n" .. D.run("apply", STAGE))
table.insert(out, string.format("round trip took %.1f s", os.clock() - t0))
return table.concat(out, "\n---\n")
