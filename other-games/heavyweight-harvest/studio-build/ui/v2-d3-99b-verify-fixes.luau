assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-99b-verify-fixes.luau (experience-designer, giant-pumpkin v2 drop 3, W2/W3/W5 checks; execute_luau, Edit; READ-ONLY, writes nothing)
-- 1. structure: the three new SurfaceGuis (names, faces, the faces' world normals, D3 marks, no words, image ids) and the new TrailDot template;
-- 2. the swap: each new SurfaceGui is a top-most D3 instance under Map (so d3-90 undo stages it and apply installs it) and none of its
--    ancestors carries D3; the count of new instances under Map (the applied inventory gains exactly these entries);
-- 3. the 844 x 390 arithmetic (the v2-d3-99 method): a picture's height on a phone from its audience spot. Classic camera: focus 4.5 studs above
--    the feet, 12.5 studs behind, yawed at the picture, pitched 10/15/20 degrees down, vertical FOV 70 (f = 195 / tan 35 = 278.5 px).
--    Pictures, not text: no 14 px rule. For reference the Signpost's pictures read at 15-21 px (report 83), the HUD bag button is 44 px.
local MAP = workspace.Map
local out, problems = {}, 0
local function note(ok: boolean, line: string)
	if not ok then
		problems += 1
	end
	table.insert(out, (if ok then "  ok   " else "  FAIL ") .. line)
end
table.insert(out, "Layout " .. tostring(MAP:GetAttribute("Layout")))

-- 1. structure -------------------------------------------------------------------------------------------------------------------------
local frame = MAP.Hub.RecordsBoard.BoardFrame
local body = MAP.Hub.SeedStall.StallBody
local NORTH, SOUTH = Vector3.new(0, 0, -1), Vector3.new(0, 0, 1)
local function normalOf(part: BasePart, faceId: Enum.NormalId): Vector3
	return part.CFrame:VectorToWorldSpace(Vector3.fromNormalId(faceId))
end
local guis = {
	{ part = frame, name = "BackFaceGui", face = Enum.NormalId.Right, look = NORTH, image = "rbxassetid://88928224188100", pic = "Rosette" },
	{ part = body, name = "SideGuiNorth", face = Enum.NormalId.Right, look = NORTH, image = "rbxassetid://113306955136442", pic = "Sign.Picture" },
	{ part = body, name = "SideGuiSouth", face = Enum.NormalId.Left, look = SOUTH, image = "rbxassetid://113306955136442", pic = "Sign.Picture" },
}
local newCount = 0
for _, row in guis do
	local g = row.part:FindFirstChild(row.name)
	note(g ~= nil and g:IsA("SurfaceGui"), row.part.Name .. "." .. row.name .. " is a SurfaceGui")
	if g then
		note(g.Face == row.face and normalOf(row.part, row.face):Dot(row.look) > 0.999,
			string.format("%s on face %s, which looks %s", row.name, g.Face.Name, if row.look == NORTH then "north" else "south"))
		note(g:GetAttribute("D3") == true, row.name .. " carries D3 = true")
		local words, marked = 0, 0
		for _, d in g:GetDescendants() do
			if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
				words += 1
			end
			if d:GetAttribute("D3") ~= nil then
				marked += 1
			end
		end
		note(words == 0, row.name .. ": no TextLabel, TextButton or TextBox (" .. words .. ")")
		note(marked == 0, row.name .. ": no descendant carries its own D3 mark (" .. marked .. ")")
		local pic: Instance? = g
		for seg in string.gmatch(row.pic, "[^%.]+") do
			pic = pic and pic:FindFirstChild(seg)
		end
		note(pic ~= nil and pic:IsA("ImageLabel") and (pic :: ImageLabel).Image == row.image, row.name .. "." .. row.pic .. " shows " .. row.image)
		newCount += 1 + #g:GetDescendants()
	end
end
local dot = game:GetService("ReplicatedStorage").Assets.Props:FindFirstChild("TrailDot")
note(dot ~= nil and dot:IsA("UnionOperation"), "Assets.Props.TrailDot is one UnionOperation (a BasePart: Trail's ClientState.find(..., \"BasePart\") takes it)")
if dot and dot:IsA("UnionOperation") then
	note((dot.Size - Vector3.new(1, 0.7, 1)).Magnitude < 0.01, "TrailDot size " .. tostring(dot.Size) .. " (core 0.7, collar 1.0)")
	note(dot.Material == Enum.Material.Neon and dot.UsePartColor == false, "TrailDot Neon, UsePartColor false (the gold core and the ink collar keep their colours)")
	note(dot.Anchored and not dot.CanCollide and not dot.CanQuery and not dot.CanTouch and not dot.CastShadow, "TrailDot inert, no shadow")
	note(#dot:GetChildren() == 0, "TrailDot has no children (Trail attaches TrailSparkle to each copy)")
end
local ss = game:GetService("ServerStorage")
local stage = ss:FindFirstChild("Drop3Stage")
local staged = stage and stage:FindFirstChild("New")
note(staged == nil or #staged:GetChildren() == 0, "ServerStorage.Drop3Stage.New is empty (the applied state)")

-- 2. the swap ----------------------------------------------------------------------------------------------------------------------------
local function topD3(root: Instance, list: { Instance }): { Instance }
	for _, c in root:GetChildren() do
		if c:GetAttribute("D3") then
			table.insert(list, c)
		else
			topD3(c, list)
		end
	end
	return list
end
local top = topD3(MAP, {})
local found = 0
for _, inst in top do
	if inst.Name == "BackFaceGui" or inst.Name == "SideGuiNorth" or inst.Name == "SideGuiSouth" then
		found += 1
	end
end
note(found == 3, string.format("the 3 new SurfaceGuis are top-most D3 instances under Map (%d of 3; %d top-most D3 instances in all)", found, #top))
for _, row in guis do
	local a: Instance? = row.part
	local clean = true
	while a and a ~= MAP do
		if a:GetAttribute("D3") ~= nil then
			clean = false
		end
		a = a.Parent
	end
	note(clean, row.name .. ": no ancestor up to Map carries D3 (undo stages exactly this SurfaceGui)")
end
table.insert(out, string.format("  info new instances under Map: %d (the applied inventory world/d3-drop3-inventory.json gains these entries)", newCount))

-- 3. the 844 x 390 arithmetic ---------------------------------------------------------------------------------------------------------------
table.insert(out, "844x390 PICTURE HEIGHT FROM THE AUDIENCE SPOT (pitch 10 / 15 / 20 deg)")
local F = 195 / math.tan(math.rad(35))
local function facePoint(part: BasePart, faceId: Enum.NormalId, pps: number, u: number, v: number): Vector3
	local s = part.Size
	local lp: Vector3
	if faceId == Enum.NormalId.Right then -- canvas u runs toward the part's -Z
		lp = Vector3.new(s.X / 2, s.Y / 2 - v / pps, s.Z / 2 - u / pps)
	elseif faceId == Enum.NormalId.Left then -- canvas u runs toward the part's +Z
		lp = Vector3.new(-s.X / 2, s.Y / 2 - v / pps, -s.Z / 2 + u / pps)
	else
		error("face not handled")
	end
	return part.CFrame:PointToWorldSpace(lp)
end
local function screenSize(feet: Vector3, toward: Vector3, pitchDeg: number, centre: Vector3, studs: number): number
	local focus = feet + Vector3.new(0, 4.5, 0)
	local flat = Vector3.new(toward.X - focus.X, 0, toward.Z - focus.Z).Unit
	local p = math.rad(pitchDeg)
	local look = flat * math.cos(p) - Vector3.yAxis * math.sin(p)
	local cam = CFrame.lookAt(focus - look * 12.5, focus)
	local function sy(w: Vector3): number
		local c = cam:PointToObjectSpace(w)
		return 195 - F * (c.Y / -c.Z)
	end
	return math.abs(sy(centre - Vector3.yAxis * studs / 2) - sy(centre + Vector3.yAxis * studs / 2))
end
local function measure(label: string, g: SurfaceGui, e: GuiObject, fraction: number, spots: { { string | Vector3 } })
	local pps = g.PixelsPerStud
	local u = e.AbsolutePosition.X + e.AbsoluteSize.X / 2
	local v = e.AbsolutePosition.Y + e.AbsoluteSize.Y / 2
	local part = g.Parent :: BasePart
	local centre = facePoint(part, g.Face, pps, u, v)
	local studs = e.AbsoluteSize.Y / pps * fraction
	for _, spot in spots do
		local name, feet = spot[1] :: string, spot[2] :: Vector3
		local sizes = {}
		for _, pitch in { 10, 15, 20 } do
			table.insert(sizes, string.format("%.1f", screenSize(feet, centre, pitch, centre, studs)))
		end
		table.insert(out, string.format("  info %s (%.2f studs tall) from %s, %.0f studs: %s px", label, studs, name, (centre - feet).Magnitude,
			table.concat(sizes, " / ")))
	end
end
local north, south, back = body.SideGuiNorth, body.SideGuiSouth, frame.BackFaceGui
-- the seed bag fills about 0.75 of its label's height (art/portraits items/SeedBag.png), the rosette about 0.75 of its label's
measure("north sign's seed bag", north, north.Sign.Picture, 0.75, {
	{ "Patch1's gate front (-44, 1, -45)", Vector3.new(-44, 1, -45) },
	{ "fresh eyes 9's spot (-39.5, 0, -23)", Vector3.new(-39.5, 0, -23) },
	{ "Patch2's gate front (0, 1, -45)", Vector3.new(0, 1, -45) },
})
measure("north sign (the whole board)", north, north.Sign, 1, { { "Patch1's gate front (-44, 1, -45)", Vector3.new(-44, 1, -45) } })
measure("south sign's seed bag", south, south.Sign.Picture, 0.75, {
	{ "Patch4's gate front (-44, 1, 45)", Vector3.new(-44, 1, 45) },
	{ "the south midpoint (-39.5, 0, 23)", Vector3.new(-39.5, 0, 23) },
	{ "Patch5's gate front (0, 1, 45)", Vector3.new(0, 1, 45) },
})
measure("board back's medallion", back, back.Medallion, 1, {
	{ "Patch1's arrival (-44, 1, -72)", Vector3.new(-44, 1, -72) },
	{ "plot 1 (-37, 1, -57)", Vector3.new(-37, 1, -57) },
	{ "Patch2's arrival (0, 1, -72)", Vector3.new(0, 1, -72) },
})
measure("board back's rosette", back, back.Rosette, 0.75, { { "plot 1 (-37, 1, -57)", Vector3.new(-37, 1, -57) } })
-- the trail dot's core (0.7) and collar (1.0) on the ground ahead of a walking player, camera pitched 15 deg
local feet = Vector3.new(0, 1, 0)
for _, ahead in { 6, 14, 30, 50 } do
	local centre = Vector3.new(0, 1 + 0.85, ahead)
	local core = screenSize(feet, Vector3.new(0, 0, 100), 15, centre, 0.7)
	table.insert(out, string.format("  info trail dot core 0.7 studs, %d studs ahead of the feet: %.1f px tall (collar 1.0 wide: about %.1f px)", ahead, core,
		core / 0.7))
end
table.insert(out, string.format("PROBLEMS: %d", problems))
return table.concat(out, "\n")
