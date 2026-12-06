-- v2-11-owner-sign-turn.luau: Game Master one-line fix, 2026-10-11 (experience-designer run 2 issue #1).
-- v1 built each gate's OwnerSign plank (8 x 2 x 1) with its long axis along X, so its SignGui sat on the 1 x 2 end
-- face and the live game shows a clipped "Welcome". Turning the plank 90 degrees about Y lays its 8 x 2 face across the
-- gate opening, looking out along the path: local +Z (Back) faces world +X after the turn (west patches 1-3 look east to
-- WestPath), local -Z (Front) faces world -X (east patches 4-6 look west to EastPath). Positions are kept.
-- Measured after the turn (Patch1): the plank spans z cz-4..cz+4 and y 7..9; rays put the GateArch posts' inner faces
-- at cz-4 and cz+4 and the beam's underside at y 9.0, so the plank hangs flush in the opening (contact, no
-- intersection). OwnerSign is CanCollide false. Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
for i = 1, 6 do
	local sign = workspace.Map.Patches["Patch" .. i].Gate.OwnerSign
	sign.Orientation = Vector3.new(0, 90, 0)
	sign.SignGui.Face = if i <= 3 then Enum.NormalId.Back else Enum.NormalId.Front
end
return "turned 6 OwnerSigns"
