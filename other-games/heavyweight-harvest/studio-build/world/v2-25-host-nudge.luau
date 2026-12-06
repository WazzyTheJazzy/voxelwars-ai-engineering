-- v2-25-host-nudge.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b, C1 / C2 / buglist #22)  -- the Host's stage home moves 1.9 studs north (back) along the deck beside the platform (allowed: up to 2 studs along the deck)
-- Hub.People.Host root (-8.00, 6.19, 13.40) -> (-8.00, 6.19, 15.30); the feet stay on the deck (deck z 11..25), facing (-Z) unchanged, Home stays "Stage".
-- Why: the Patch3 walk lane wraps the deck's south-west corner at (-10.8, 11.8) -> (-13.4, 14.8) and passed 3.16 studs from the Host (Drop 1 accepted it, the C2 rule is 4). At z 15.3 she is 4.4 studs from every lane.
-- (A first nudge 1.5 studs west to x -9.5 cleared the pumpkin's silhouette in the D-12 frame but put her 1.98 studs from that lane, so it was reverted by this move.)
-- The D-12 frame: her head stays clear of the ScaleDisplay, the tower frame and the tower legs (see the report); behind her head are distant grass and the perimeter trees, since the camera (y 14.2) looks down on her head (y 8).
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local host = workspace.Map.Hub.People.Host
local hrp = host.HumanoidRootPart
local from = hrp.Position
host:PivotTo(host:GetPivot() + (Vector3.new(-8.0, from.Y, 15.3) - from))
return string.format("Host root (%.2f, %.2f, %.2f) -> (%.2f, %.2f, %.2f); look (%.2f, %.2f, %.2f); Home %s", from.X, from.Y, from.Z, hrp.Position.X, hrp.Position.Y, hrp.Position.Z, hrp.CFrame.LookVector.X, hrp.CFrame.LookVector.Y, hrp.CFrame.LookVector.Z, tostring(host:GetAttribute("Home")))
