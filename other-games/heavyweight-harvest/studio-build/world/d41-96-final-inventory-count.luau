assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-96-final-inventory-count.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY; needs _G.D4Inv (d4-63))
-- A last whole-Map inventory count of the applied world: 4,190 baseline entries plus the 65 FolkMark attachments that sit under Map floor parts = 4,255 (the 14 on Workspace.Terrain are outside Map).
local I: any = (_G :: any).D4Inv
assert(I, "load d4-63-inventory-pages.luau first")
return I.take("final")
