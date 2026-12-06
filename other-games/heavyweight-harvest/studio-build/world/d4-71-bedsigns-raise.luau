assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-71-bedsigns-raise.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112, item 2; Edit via execute_luau; the field APPLIED, Layout "Drop4")
-- The six PrizeBeds' BedSign unions go up 0.5 stud, from centre y 1.5 to the architecture's centre y 2 (the board 6 x 3 x 0.4 then spans y 0.5..3.5). Only the part's CFrame changes (x, z and
-- the facing stay): the experience-designer's SignGui (a SurfaceGui child of each BedSign, 21 instances inside) rides along and is not touched; the chunk only COUNTS what is inside it before and
-- after (instances, direct children, parent, Face, Enabled) and refuses to run if a sign is not at y 1.5 (so a second run does nothing).
local ff = workspace.Map.FestivalField
assert(workspace.Map:GetAttribute("Layout") == "Drop4", "the field must be applied (Layout Drop4)")
local out = {}
local function guiState(gui: Instance?): string
	if not gui then
		return "no SignGui"
	end
	local g = gui :: SurfaceGui
	return string.format("%d instances, %d children, parent %s, Face %s, Enabled %s", #g:GetDescendants(), #g:GetChildren(), g.Parent and g.Parent.Name or "nil", g.Face.Name, tostring(g.Enabled))
end
for k = 1, 6 do
	local sign = ff.PrizeBeds["Bed" .. k].BedSign :: BasePart
	local before = sign.Position
	local gui = sign:FindFirstChild("SignGui")
	local guiBefore = guiState(gui)
	assert(math.abs(before.Y - 1.5) < 0.001, `Bed{k}.BedSign is at y {before.Y}, not 1.5: already raised?`)
	sign.CFrame = sign.CFrame + Vector3.new(0, 0.5, 0)
	local after = sign.Position
	local guiAfter = guiState(sign:FindFirstChild("SignGui"))
	table.insert(out, string.format("Bed%d.BedSign (%s, cc %s, front looks %s): (%.2f, %.2f, %.2f) -> (%.2f, %.2f, %.2f), y span %.2f..%.2f; SignGui before: %s; after: %s -> %s", k, sign.ClassName, tostring(sign.CanCollide), tostring(sign.CFrame.LookVector), before.X, before.Y, before.Z, after.X, after.Y, after.Z, after.Y - sign.Size.Y / 2, after.Y + sign.Size.Y / 2, guiBefore, guiAfter, if guiBefore == guiAfter and math.abs(after.Y - 2) < 0.001 and after.X == before.X and after.Z == before.Z then "PASS" else "FAIL"))
end
return table.concat(out, "\n")
