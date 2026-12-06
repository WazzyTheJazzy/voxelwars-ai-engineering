assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243): clears the replay's _G entries (the builder kit, the rail's
-- apply/undo and the mobile check). Nothing in the place changes. Load ui/v2-d51-00-kit.luau, ui/v2-d51-01-rail.luau or
-- ui/v2-d51-98-mobile-check.luau again to use them.
local G = _G :: any
local had = {}
for _, k in { "XDKit", "XD51Rail", "XD51Check" } do
	if G[k] ~= nil then
		table.insert(had, k)
		G[k] = nil
	end
end
return "cleared: " .. (if #had > 0 then table.concat(had, ", ") else "nothing")
