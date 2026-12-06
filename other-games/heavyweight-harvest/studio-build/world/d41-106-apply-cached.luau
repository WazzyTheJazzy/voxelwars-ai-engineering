assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-106-apply-cached.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up run, report 145; Edit via execute_luau; needs _G.D41Install (d41-90))
-- (the cached module's apply, as the d41-90 header describes: hats true -> false after the dressing passes of d41-99, d41-101 and d41-102; everything else is already there and left alone)
-- Prints the five lines of the apply (torsos, hats, faces, people, marks), the people line cut to 120 characters.
-- (Saved after it ran: the file name and these description lines are the only lines added; the code is as sent.)
local D: any = (_G :: any).D41Install
assert(D and D.run, "load d41-90-install.luau first")
local lines = D.run("apply"):split("\n")
return table.concat({ lines[1], lines[2], lines[3], lines[4]:sub(1, 120), lines[5] }, "\n")
