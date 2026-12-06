assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-08-animate-onrunning.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- Prints the fresh Animate script's onRunning (how it speeds the walk: setAnimationSpeed(speed / scale), scale 16.0). Reads Workspace.WB141Scratch.ScratchAdult.Animate from d41-06.
local animate = workspace.WB141Scratch.ScratchAdult.Animate
local src = animate.Source
local lines = src:split("\n")
local out = {}
-- print the onRunning function and surrounding walk/run blending code
local startAt
for i, l in lines do
	if l:find("function onRunning", 1, true) then startAt = i break end
end
for i = startAt - 40, math.min(#lines, startAt + 60) do
	table.insert(out, i .. ": " .. lines[i])
end
return table.concat(out, "\n")
