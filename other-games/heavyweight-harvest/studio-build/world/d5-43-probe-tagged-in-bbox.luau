assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-43-probe-tagged-in-bbox.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit, READ ONLY).
-- The structure checks (d4-40, the playtester) test "tagged object inside solid geometry" with each solid's oriented bounding box, so one long union of blockers would report every tagged, non-collidable part
-- whose position lies inside its box. Which parts would that be? For the row box x -66..66, z -52..-45 (north) and the mirrored south box, y -1..7, and for the per-patch boxes
-- (Patch1 x -66..-25, Patch2 x -19..19, Patch3 x 25..66): every BasePart under Workspace with at least one tag and CanCollide false, plus every BasePart with an attribute named ShowWhen or PromptAnchor-like name,
-- whose Position is inside. Also all parts named like marks (HostMark, ArrivalPoint, PromptAnchor, CustomerMark, ViewMark) in the rows, tagged or not.
local CS = game:GetService("CollectionService")
local out = {}
local function short(inst: Instance): string
	return (inst:GetFullName():gsub("^Workspace%.", ""))
end
local volumes = {
	{ "north row", -66, 66, -52, -45 },
	{ "south row", -66, 66, 45, 52 },
	{ "Patch1 north", -66, -25, -52, -45 },
	{ "Patch2 north", -19, 19, -52, -45 },
	{ "Patch3 north", 25, 66, -52, -45 },
}
for _, v in volumes do
	local hits = {}
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") and d ~= workspace.Terrain then
			local p = d.Position
			if p.X > v[2] and p.X < v[3] and p.Z > v[4] and p.Z < v[5] and p.Y > -1 and p.Y < 7 then
				local tags = CS:GetTags(d)
				local markName = d.Name:find("Mark") or d.Name:find("Anchor") or d.Name:find("Arrival") or d.Name:find("Point")
				if (#tags > 0 and not d.CanCollide) or markName then
					table.insert(hits, string.format("%s cc=%s tags [%s] at (%.2f, %.2f, %.2f)", short(d), tostring(d.CanCollide), table.concat(tags, ","), p.X, p.Y, p.Z))
				end
			end
		end
	end
	table.sort(hits)
	table.insert(out, `{v[1]}: {#hits} tagged non-collidable or mark-named parts inside`)
	for _, h in hits do
		table.insert(out, "   " .. h)
	end
end
return table.concat(out, "\n")
