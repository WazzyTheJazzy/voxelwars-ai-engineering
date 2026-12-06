assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d51-257-pull-camera.luau (world-builder, giant-pumpkin v2 Drop 5.1 fix round, reports 255 #2 and 257; Edit via execute_luau; ONE instance moves, apply and undo are one chunk each)
-- The Tractor Pull's fixed camera is the Attachment Workspace.Map.Countryside.Near.PullLanes.ChalkLines.GameCamera (B04, world/d5-25-pieces-drop51.luau, buildPullLanes). TractorPull supplies no camera of its own, so FairPlay
-- eases the round's camera to that attachment's WorldCFrame over Motion.EaseCamSeconds and nothing sets FieldOfView (70, vertical). From (40, 12, -112) looking -Z the nose left the frame at about 34 ft on lane 1 and 42 ft on lane 2
-- at the window's own aspect 1.43 and was cut on lane 3, and the chalk figures 10..40 stood under the bottom edge.
--   OLD  position (40, 12, -112)    look (0, 0, -1)       level, 20 studs north of the field fence, 14 studs from lane 1's centre line
--   NEW  position (40, 28, -95.5)   look (0, -0.38, -1)   pitched down 20.8 degrees, side-on, centred on x 40 (the pull is x 9.75..70), 30.5 studs south of lane 1's centre line and 22 up
-- Why this high and this far south: the narrowest aspect the report holds (1.33) needs the tractor-and-sled hull (x 9.75..70, y 0..6.1, z laneZ +- 1.75) of the NEAREST lane inside 3 percent of each side, which fixes the depth at about 34 studs
-- to lane 1; the AutumnTree canopies at z -107.5..-100.5 (y up to 12, x 44.9..51.9 and 17.8..24.8) stand between that camera and the lanes, and below y 27 they hide the chalk "10". At y 28 every sight line clears them by 3 studs.
-- What the NEW camera holds (report 257, by projection, checked against the engine's WorldToViewportPoint at 1651 x 1153 to 0.0001): for every lane at aspects 1.33, 1.78 and 2.16 the hull, the bunting's cord and both post tops and the
-- four chalk figures stay inside 3 percent of each side (the nearest is 3.25 percent) and out of the top 12 percent (the highest is at 48 percent); the horizon sits at 23 percent of the frame height.
-- A replay of B04 builds the NEW camera (the attach line in d5-25 carries the same numbers), so this file is only for the live place that already holds B04.
-- Run it as ONE chunk (datamodel_type Edit): set MODE, paste the whole file. "apply" expects the OLD camera and writes the NEW one; "undo" expects the NEW one and writes the OLD one. Each asserts, in this order: the ids (line 1),
-- Edit with no play session, no DevPlayLock (another agent's lock: wait for it, never clear it), the attachment, the state it expects; then it writes, reads back and returns both CFrames. It changes nothing else, saves nothing.
local MODE: string = "apply" -- "apply" or "undo"
assert(MODE == "apply" or MODE == "undo", 'MODE is "apply" or "undo"')

local OLD_POS, OLD_LOOK = Vector3.new(40, 12, -112), Vector3.new(0, 0, -1)
local NEW_POS, NEW_LOOK = Vector3.new(40, 28, -95.5), Vector3.new(0, -0.38, -1)
local POS_TOLERANCE, LOOK_TOLERANCE = 0.01, 0.001

local RunService = game:GetService("RunService")
assert(RunService:IsEdit() and not RunService:IsRunning(), "not in Edit, or a play session is running: wait, and never stop another agent's session")
assert(game:GetService("ServerStorage"):GetAttribute("DevPlayLock") == nil, "DevPlayLock is set by another agent: wait, and never set or clear a lock that is not yours")

local att = workspace.Map.Countryside.Near.PullLanes.ChalkLines:FindFirstChild("GameCamera")
assert(att and att:IsA("Attachment"), "Workspace.Map.Countryside.Near.PullLanes.ChalkLines.GameCamera is missing (B04 is not applied)")

local expectPos, expectLook, writePos, writeLook = OLD_POS, OLD_LOOK, NEW_POS, NEW_LOOK
if MODE == "undo" then
	expectPos, expectLook, writePos, writeLook = NEW_POS, NEW_LOOK, OLD_POS, OLD_LOOK
end
local before = att.WorldCFrame
assert((before.Position - expectPos).Magnitude <= POS_TOLERANCE, string.format("%s expects the GameCamera at %s, it is at %s", MODE, tostring(expectPos), tostring(before.Position)))
assert((before.LookVector - expectLook.Unit).Magnitude <= LOOK_TOLERANCE, string.format("%s expects the GameCamera looking %s, it looks %s", MODE, tostring(expectLook.Unit), tostring(before.LookVector)))

att.WorldCFrame = CFrame.lookAt(writePos, writePos + writeLook)
local after = att.WorldCFrame
assert((after.Position - writePos).Magnitude <= POS_TOLERANCE, "the position did not land: " .. tostring(after.Position))
assert((after.LookVector - writeLook.Unit).Magnitude <= LOOK_TOLERANCE, "the look did not land: " .. tostring(after.LookVector))

local function fmt(v: Vector3): string
	return string.format("(%.4f, %.4f, %.4f)", v.X, v.Y, v.Z)
end
return string.format("%s: GameCamera was %s looking %s, now %s looking %s (up %s); local CFrame %s", MODE, fmt(before.Position), fmt(before.LookVector), fmt(after.Position), fmt(after.LookVector), fmt(after.UpVector), tostring(att.CFrame))
