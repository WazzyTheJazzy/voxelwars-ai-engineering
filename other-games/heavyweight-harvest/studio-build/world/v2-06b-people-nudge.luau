-- v2-06b-people-nudge.luau  (world-builder, giant-pumpkin v2 drop 1)  -- final homes after the walk-lane analysis; v2-06 already carries these positions and CanCollide = false, so run this only on a world built
-- from an earlier v2-06. The facing is kept (only the translation changes).
-- Why: PathfindingService from the spawn (it ignores Humanoid rigs, so it routes straight through NPCs) fans out over the plaza: the board forces a detour north of z 7 for the east patches, so the north-east
-- quadrant in front of the stage is the busiest lane; a diagonal over the stage's south-west corner serves Patch3. Clearance of each home from every spawn route (6 patch arrivals, CustomerMark, stage steps,
-- board front), the two mouth lines (z = 0) and the steps rectangle:
--   Fairgoer1 (-12.5, 1, 6.0)  5.2  in front of the stage, west of the steps (arms clear of the bunting line at x -10.25)
--   Fairgoer2 (12.5, 1, -4.5)  4.5  east of the spawn, south of the east lane (no spot in front of the stage east of the steps is clear: best 3.2)
--   Fairgoer3 (17.5, 1, -5.0)  5.0  in front of the Records Board (frame at x 21.5), facing +X
--   Fairgoer4 (-16.5, 1, -5.5) 5.5  near the scarecrow (unchanged)
--   Host (-8, 3, 13.4)         3.1  the literal deck corner the architecture names (4.7 from the straight lines; the Patch3 diagonal wraps this corner)
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local people = workspace.Map.Hub.People
local MOVES = {
	Fairgoer1 = Vector3.new(-12.5, 1, 6.0),
	Fairgoer2 = Vector3.new(12.5, 1, -4.5),
	Fairgoer3 = Vector3.new(17.5, 1, -5.0),
}
local out = {}
for name, feet in pairs(MOVES) do
	local rig = people[name]
	local hrp = rig.HumanoidRootPart
	local target = Vector3.new(feet.X, hrp.Position.Y, feet.Z)
	rig:PivotTo(rig:GetPivot() + (target - hrp.Position))
	out[#out + 1] = string.format("%s root=(%.2f, %.2f, %.2f) look=(%.2f, %.2f, %.2f)", name, hrp.Position.X, hrp.Position.Y, hrp.Position.Z, hrp.CFrame.LookVector.X, hrp.CFrame.LookVector.Y, hrp.CFrame.LookVector.Z)
end
-- static ambient people never body-block a lane: no NPC part collides (CanQuery stays true so a tap reaches them)
local parts = 0
for _, rig in ipairs(people:GetChildren()) do
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			parts += 1
		end
	end
end
table.sort(out)
out[#out + 1] = "NPC parts set CanCollide=false: " .. parts
return table.concat(out, "\n")
