assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-172-reapply-after-dress.luau (world-builder, giant-pumpkin v2 drop 4.1 fix round 3, world part, report 159; Edit via execute_luau; needs the cached _G.D41Install of d41-90 with the 83-row table)
-- d41-169's proof dresses the world "open" and "halloween" in Edit and puts it back to "preopen", and the engine sets the six CostumeHat Handles' CanCollide back to true when a hat comes off a rig (the finding of report 145
-- section 4, noted in d41-90's header): so after every proof run, MODE "apply" again. It is idempotent: the marks already there are checked against the table (83, all as the table says), the people, the faces and the
-- torsos are left alone, and the six Handles go true -> false. Returns the apply's output and the module's status.
local D: any = (_G :: any).D41Install
assert(D and D.run, "no cached d41-90 module")
return D.run("apply")
