assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-04-scratch-cleanup.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau)
-- Destroys Workspace.WB141Scratch, the temporary folder this run makes for rig experiments (it is this run's own, never the Map's).
local s = workspace:FindFirstChild("WB141Scratch")
if s then s:Destroy() end
return "scratch gone: " .. tostring(workspace:FindFirstChild("WB141Scratch") == nil) .. "; FairNpc tagged " .. #game:GetService("CollectionService"):GetTagged("FairNpc")
