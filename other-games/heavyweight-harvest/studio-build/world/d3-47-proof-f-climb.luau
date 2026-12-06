-- d3-47-proof-f-climb.luau (world-builder, giant-pumpkin v2 drop 3, stage A; needs a PLAY session: start_stop_play true, then execute_luau with datamodel_type "Client")
-- F Test 4 f (#23): a character pushed into each patch's FenceRun_Left and FenceRun_Right, a hedge strip, the front runs, the gate posts and the arch's posts for 2 s
-- never reports HumanoidStateType.Climbing. The game has no PlayerModule, but FairClient and the engine's controller set the move direction every frame, so (found
-- 2026-10-14, micro-pass C) a Humanoid:Move from a Heartbeat connection does NOTHING in the current build and every push would "pass" with moved 0.0: the push is
-- bound as the LAST render step (priority 100000) instead, and a push that did not move the character is not a pass. Teleports use the local character; each push
-- samples hum:GetState() and the root's height every frame. Three or four pushes per call keep each call under about 8 s.
-- (A character climbs solids up to 3 studs above the walk's top but not 4: world/d3-47 against 2, 3 and 4-stud blocks and the hedge strips, report 86.)
-- Run 1 (defines the helpers and does the first push), then the calls listed in "PUSHES" below. Stop play afterwards and check get_studio_state says Edit.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer
local GATES = { { -44, -48, 1 }, { 0, -48, 1 }, { 44, -48, 1 }, { -44, 48, -1 }, { 0, 48, -1 }, { 44, 48, -1 } }
_G.FRAME = function(n: number): CFrame -- the patch frame: origin on the gate line, -Z out through the gate, local +Z into the patch
	local g = GATES[n]
	local p = Vector3.new(g[1], 0, g[2])
	return CFrame.lookAt(p, p + Vector3.new(0, 0, g[3]))
end
_G.PUSH = function(label: string, startPos: Vector3, dir: Vector3, seconds: number): string
	local c = lp.Character :: Model
	local h = c:WaitForChild("Humanoid") :: Humanoid
	local r = c:WaitForChild("HumanoidRootPart") :: BasePart
	c:PivotTo(CFrame.lookAt(startPos, startPos + dir))
	r.AssemblyLinearVelocity = Vector3.zero
	task.wait(0.6)
	local seen, maxY = {}, -math.huge
	RunService:BindToRenderStep("D3Push", 100000, function()
		h:Move(dir, false)
		seen[(tostring(h:GetState()):gsub("Enum.HumanoidStateType.", ""))] = true
		maxY = math.max(maxY, r.Position.Y)
	end)
	local p0 = r.Position
	task.wait(seconds)
	RunService:UnbindFromRenderStep("D3Push")
	h:Move(Vector3.zero, false)
	local p1 = r.Position
	local keys = {}
	for k in seen do
		table.insert(keys, k)
	end
	table.sort(keys)
	return string.format("%-26s (%.1f, %.1f, %.1f) -> (%.1f, %.1f, %.1f) moved %.1f; highest root y %.2f; states: %s; Climbing: %s", label, p0.X, p0.Y, p0.Z, p1.X, p1.Y, p1.Z, (Vector3.new(p1.X, 0, p1.Z) - Vector3.new(p0.X, 0, p0.Z)).Magnitude, maxY, table.concat(keys, ","), tostring(seen.Climbing == true))
end
-- PUSHES (run each group in its own call):
--   for n = 1, 6: F = _G.FRAME(n); _G.PUSH("Patch"..n.." FenceRun_Left",  F:PointToWorldSpace(Vector3.new(-13, 4, 25)), F:VectorToWorldSpace(Vector3.new(-1, 0, 0)), 2)
--                                   _G.PUSH("Patch"..n.." FenceRun_Right", F:PointToWorldSpace(Vector3.new(13, 4, 25)),  F:VectorToWorldSpace(Vector3.new(1, 0, 0)), 2)
--   hedge strips, from the walk into the open end: HedgeStrip_12 from (-22, 4, -42) toward -Z, _23 from (22, 4, -42) toward -Z, _45 from (-22, 4, 42) and _56 from (22, 4, 42) toward +Z
--   front runs from the walk side: F1:PointToWorldSpace(Vector3.new(+-12, 4, -4)) toward local +Z
--   gate posts: F1:PointToWorldSpace(Vector3.new(+-3, 4, 0.5)) toward local +-X; through the opening: (0, 4, -6) toward local +Z
--   arch post: Vector3.new(-200, 4, 12) toward -Z (the post stands at z 5..7)
local F = _G.FRAME(1)
return _G.PUSH("Patch1 FenceRun_Left", F:PointToWorldSpace(Vector3.new(-13, 4, 25)), F:VectorToWorldSpace(Vector3.new(-1, 0, 0)), 2)
