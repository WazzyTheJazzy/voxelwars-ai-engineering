assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-03-torso-stick-test.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau)
-- Does CanCollide false on a rig's UpperTorso and LowerTorso stick (buglist #64)? A clone of Fairgoer1 (FairNpc tag removed at once) at y 600 in Workspace.WB141Scratch: set both false, read back
-- at once, after one yield and after 1 s. Also reads Fairgoer4's torsos as they stand (report 125 / 140 say false). WB141Scratch is destroyed by d41-04.
local out = {}
local scratch = Instance.new("Folder")
scratch.Name = "WB141Scratch"
scratch.Parent = workspace
local c = workspace.Map.Hub.People.Fairgoer1:Clone()
c.Name = "ScratchRig"
-- NOTE: the clone carries the FairNpc tag; remove it at once so nothing sees a 7th person
game:GetService("CollectionService"):RemoveTag(c, "FairNpc")
c:PivotTo(CFrame.new(0, 600, 0))
c.Parent = scratch
local ut, lt = c.UpperTorso, c.LowerTorso
table.insert(out, "clone before: UT " .. tostring(ut.CanCollide) .. " LT " .. tostring(lt.CanCollide))
ut.CanCollide = false
lt.CanCollide = false
table.insert(out, "immediately: UT " .. tostring(ut.CanCollide) .. " LT " .. tostring(lt.CanCollide))
task.wait()
table.insert(out, "after 1 yield: UT " .. tostring(ut.CanCollide) .. " LT " .. tostring(lt.CanCollide))
task.wait(1)
table.insert(out, "after 1 s: UT " .. tostring(ut.CanCollide) .. " LT " .. tostring(lt.CanCollide))
-- the real Fairgoer4's value for the record
local f4 = workspace.Map.Hub.People.Fairgoer4
table.insert(out, "Fairgoer4 now: UT " .. tostring(f4.UpperTorso.CanCollide) .. " LT " .. tostring(f4.LowerTorso.CanCollide))
-- tags on the scratch (should be none)
table.insert(out, "FairNpc tagged now: " .. #game:GetService("CollectionService"):GetTagged("FairNpc"))
return table.concat(out, "\n")
