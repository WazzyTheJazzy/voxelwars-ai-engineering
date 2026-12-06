assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-95-undo-trail-fences.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau): the undo of d4-94-build-trail-fences.luau.
-- Destroys the three invisible Trail blockers it built (FairPaths.TrailFence_North, FairPaths.TrailFence_South, FestivalField.TrailFence_PrizeBoardPost), each only if it carries the Note attribute d4-94 wrote
-- (a part somebody else made under that name is never touched), then asserts nothing named TrailFence* is left under Map and reports the part counts. It writes nothing else; it never touches Terrain, Lighting or a script.
-- Afterwards the Map is the world of report 113 / 120 again (824 BaseParts pre-opening, 835 in the Halloween dressing).
local MAP = workspace:WaitForChild("Map")
local ROWS: { { any } } = {
	{ MAP:WaitForChild("FairPaths"), "TrailFence_North" },
	{ MAP:WaitForChild("FairPaths"), "TrailFence_South" },
	{ MAP:WaitForChild("FestivalField"), "TrailFence_PrizeBoardPost" },
}
local function partsIn(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local before = partsIn(MAP)
local removed = {}
for _, row in ROWS do
	local p = (row[1] :: Instance):FindFirstChild(row[2] :: string)
	if p then
		local note = p:GetAttribute("Note")
		assert(type(note) == "string" and string.find(note, "follow-up 125", 1, true), `{p:GetFullName()} has no follow-up 125 Note: not ours, left alone`)
		p:Destroy()
		table.insert(removed, row[2])
	end
end
local left = {}
for _, d in MAP:GetDescendants() do
	if string.sub(d.Name, 1, 10) == "TrailFence" then
		table.insert(left, d:GetFullName())
	end
end
assert(#left == 0, "still there: " .. table.concat(left, ", "))
return `undo: removed {#removed} ({table.concat(removed, ", ")}); Map BaseParts {before} -> {partsIn(MAP)}; nothing named TrailFence* under Map; Workspace.D5Temp left: {tostring(workspace:FindFirstChild("D5Temp") ~= nil)}`
