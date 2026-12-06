assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-99-verify.luau (experience-designer, giant-pumpkin v2 drop 3; execute_luau, Edit, in the Drop 3 layout; leaves the place as it found it)
-- 1. structure: every Name the code and the tests use, as a direct child of the right class, and the swap marks (D3 on the new children of Drop 2
--    pieces, none on the GUIs of Drop 3 pieces);
-- 2. fits: realistic samples set for a moment (names, weights, "Fair grower", the empty line), TextBounds and TextFits read, then put back;
-- 3. the 844 x 390 arithmetic: each world text's TextSize as a phone draws it from its audience spot. Classic camera: focus 4.5 studs above the
--    feet, 12.5 studs behind, yawed at the sign, pitched 10/15/20 degrees down; vertical FOV 70 (f = 195 / tan 35 = 278.5 px); the text's
--    on-screen size is the projected height of a TextSize-tall segment at the label's centre (rendered size = TextSize x every UIScale above it).
local SUMMARY = false -- true: return the count, the FAIL lines, the fits and the required measurements only
local out = {}
local problems = 0
local function note(ok: boolean, line: string)
	if not ok then
		problems += 1
	end
	table.insert(out, (if ok then "  ok   " else "  FAIL ") .. line)
end
local MAP = workspace.Map
assert(MAP:GetAttribute("Layout") == "Drop3", "run in the Drop 3 layout")
local function child(parent: Instance, name: string, class: string): any
	local c = parent:FindFirstChild(name)
	note(c ~= nil and c:IsA(class), parent:GetFullName() .. "." .. name .. " (" .. class .. ")")
	return c
end

-- 1. structure ---------------------------------------------------------------------------------------------------------------------------
table.insert(out, "STRUCTURE")
local arch = MAP.FairPaths.FairArch.SignBoard
local sg = child(arch, "SignGui", "SurfaceGui")
child(sg, "TitleLabel", "TextLabel")
note(sg.Face == Enum.NormalId.Front and sg:GetAttribute("D3") == nil and MAP.FairPaths.FairArch:GetAttribute("D3") == true, "SignGui on Face Front, rides with the D3 FairArch")
for _, b in { "Board_Stall", "Board_Stage", "Board_Patches", "Board_Records" } do
	local board = MAP.Hub.Signpost[b]
	for _, f in { "FrontGui", "BackGui" } do
		local g = child(board, f, "SurfaceGui")
		child(g, "Picture", "ImageLabel")
		child(g, "WordLabel", "TextLabel")
		note(g.Face == (if f == "FrontGui" then Enum.NormalId.Front else Enum.NormalId.Back) and g.Picture.Image ~= "", b .. "." .. f .. " face and picture " .. g.Picture.Image)
	end
end
local board = MAP.Hub.RecordsBoard.BoardFace.BoardGui
for _, n in { "SubLabel", "SubTab", "SubTabShadow" } do
	local c = board:FindFirstChild(n)
	note(c ~= nil and c:GetAttribute("D3") == true, "BoardGui." .. n .. " D3")
end
for _, n in { "RowStrip1", "Row1", "RowStrip2", "Row2", "RowStrip3", "Row3" } do
	local s = board[n]:FindFirstChild("Drop3Scale")
	note(s ~= nil and s:IsA("UIScale") and s:GetAttribute("D3") == true, "BoardGui." .. n .. ".Drop3Scale D3")
end
child(board, "Title", "TextLabel")
note(board.Title:FindFirstChild("Drop3Scale") ~= nil and board.Title.Drop3Scale:GetAttribute("D3") == true, "BoardGui.Title.Drop3Scale D3")
for n = 1, 3 do
	local g = MAP.Hub.Podium["Plate" .. n].PlateGui
	for _, nm in { "Face", "Medal", "SunHat", "NameLabel", "LbsLabel", "EmptyLabel", "GrowerMark" } do
		child(g, nm, "GuiObject")
	end
	note(g.GrowerMark:IsA("TextLabel") and g.GrowerMark:GetAttribute("D3") == true and g.GrowerMark.Visible == false, "Plate" .. n .. ".GrowerMark TextLabel, D3, hidden")
	for _, nm in { "NameLabel", "LbsLabel", "EmptyLabel" } do
		local e = g[nm]
		note(e.Drop3Scale:GetAttribute("D3") == true and e.Drop3Fit:GetAttribute("D3") == true, "Plate" .. n .. "." .. nm .. " Drop3Scale + Drop3Fit D3")
	end
	note(g.Medal:FindFirstChild("PopScale") ~= nil and #g.Medal:GetChildren() == 4, "Plate" .. n .. ".Medal keeps PopScale and no new child")
end
-- no TextBox anywhere in the new GUIs
local boxes = 0
for _, root in { sg, board, MAP.Hub.Signpost, MAP.Hub.Podium } do
	for _, d in root:GetDescendants() do
		if d:IsA("TextBox") then
			boxes += 1
		end
	end
end
note(boxes == 0, "no TextBox (" .. boxes .. ")")

-- 2. fits with samples ------------------------------------------------------------------------------------------------------------------
table.insert(out, "FITS (samples set, read, put back)")
local function scaleOf(e: GuiObject): number
	local s = 1
	local cur: Instance? = e
	while cur and cur:IsA("GuiObject") do
		local u = cur:FindFirstChildOfClass("UIScale")
		if u then
			s *= u.Scale
		end
		cur = cur.Parent
	end
	return s
end
local function try(label: TextLabel, text: string): string
	local old, oldVis = label.Text, label.Visible
	label.Text = text
	label.Visible = true
	task.wait()
	local r = string.format("%q %dx%d fits %s", text, label.TextBounds.X, label.TextBounds.Y, tostring(label.TextFits))
	label.Text = old
	label.Visible = oldVis
	return r
end
for n = 1, 3 do
	local g = MAP.Hub.Podium["Plate" .. n].PlateGui
	table.insert(out, string.format("  Plate%d name %.1f px: %s | %s | %s", n, g.NameLabel.TextSize * scaleOf(g.NameLabel), try(g.NameLabel, "Mabel"), try(g.NameLabel, "Fern"), try(g.NameLabel, "Partydude896")))
	table.insert(out, string.format("  Plate%d lbs %.1f px: %s | %s; mark %d px: %s; empty %.1f px: %s", n, g.LbsLabel.TextSize * scaleOf(g.LbsLabel), try(g.LbsLabel, "900 lbs"),
		try(g.LbsLabel, "123,456 lbs"), g.GrowerMark.TextSize, try(g.GrowerMark, "Fair grower"), g.EmptyLabel.TextSize * scaleOf(g.EmptyLabel), try(g.EmptyLabel, "Your giant could be here")))
end
table.insert(out, "  Arch " .. try(sg.TitleLabel, "Giant Pumpkin Weigh-Off") .. "; Records sub " .. try(board.SubLabel, "Players' best"))

-- 3. the 844 x 390 arithmetic -----------------------------------------------------------------------------------------------------------
table.insert(out, "844x390 TEXT SIZE FROM THE AUDIENCE SPOT (pitch 10 / 15 / 20 deg; 14 px or more passes)")
local F = 195 / math.tan(math.rad(35))
-- world point of a canvas pixel (u, v) on a part face
local function facePoint(part: BasePart, faceId: Enum.NormalId, pps: number, u: number, v: number): (Vector3, Vector3)
	local s = part.Size
	local cf = part.CFrame
	local lp: Vector3
	local up = cf.UpVector
	if faceId == Enum.NormalId.Front then -- viewer's right is the part's -X
		lp = Vector3.new(s.X / 2 - u / pps, s.Y / 2 - v / pps, -s.Z / 2)
	elseif faceId == Enum.NormalId.Back then -- viewer's right is +X
		lp = Vector3.new(-s.X / 2 + u / pps, s.Y / 2 - v / pps, s.Z / 2)
	elseif faceId == Enum.NormalId.Left then -- viewer's right is +Z
		lp = Vector3.new(-s.X / 2, s.Y / 2 - v / pps, -s.Z / 2 + u / pps)
	else
		error("face not handled")
	end
	return cf:PointToWorldSpace(lp), up
end
local function screenSize(feet: Vector3, toward: Vector3, pitchDeg: number, centre: Vector3, up: Vector3, studs: number): number
	local focus = feet + Vector3.new(0, 4.5, 0)
	local flat = Vector3.new(toward.X - focus.X, 0, toward.Z - focus.Z).Unit
	local p = math.rad(pitchDeg)
	local look = flat * math.cos(p) - Vector3.yAxis * math.sin(p)
	local cam = CFrame.lookAt(focus - look * 12.5, focus)
	local function sy(w: Vector3): number
		local c = cam:PointToObjectSpace(w)
		return 195 - F * (c.Y / -c.Z)
	end
	return math.abs(sy(centre - up * studs / 2) - sy(centre + up * studs / 2))
end
-- required: a line that must reach 14 px (counted as a problem when it does not); info: reported, not counted
local function check(label: string, gui: SurfaceGui, e: GuiObject, textSize: number, feet: Vector3, toward: Vector3?, required: boolean)
	local part = gui.Parent :: BasePart
	local pps = gui.PixelsPerStud
	local u = e.AbsolutePosition.X + e.AbsoluteSize.X / 2
	local v = e.AbsolutePosition.Y + e.AbsoluteSize.Y / 2
	local centre, up = facePoint(part, gui.Face, pps, u, v)
	local sizes = {}
	local worst = math.huge
	for _, pitch in { 10, 15, 20 } do
		local px = screenSize(feet, toward or centre, pitch, centre, up, textSize / pps)
		worst = math.min(worst, px)
		table.insert(sizes, string.format("%.1f", px))
	end
	local line = string.format("%s: %.1f canvas px at %d px/stud, from feet (%.0f, %.0f, %.0f), %.1f studs: %s px", label, textSize, pps, feet.X, feet.Y,
		feet.Z, (centre - feet).Magnitude, table.concat(sizes, " / "))
	if required then
		note(worst >= 14, line)
	else
		table.insert(out, (if worst >= 14 then "  info " else "  info (under 14) ") .. line)
	end
end
-- the podium: a player on the ViewMark facing the podium (the camera yawed at the centre plate; every plate then sits at the same depth);
-- the same with the camera turned to each plate (farther for the side plates) is reported as info
local vm = MAP.Hub.Podium.ViewMark
local vmFeet = vm.Position + Vector3.new(0, vm.Size.Y / 2, 0)
local podiumCentre = MAP.Hub.Podium.Plate1.Position
for n = 1, 3 do
	local g = MAP.Hub.Podium["Plate" .. n].PlateGui
	check("Plate" .. n .. ".NameLabel (ViewMark, facing the podium)", g, g.NameLabel, g.NameLabel.TextSize * scaleOf(g.NameLabel), vmFeet, podiumCentre, true)
	check("Plate" .. n .. ".NameLabel (ViewMark, turned to this plate)", g, g.NameLabel, g.NameLabel.TextSize * scaleOf(g.NameLabel), vmFeet, nil, false)
	check("Plate" .. n .. ".GrowerMark (ViewMark, facing the podium)", g, g.GrowerMark, g.GrowerMark.TextSize, vmFeet, podiumCentre, false)
	check("Plate" .. n .. ".LbsLabel (ViewMark, facing the podium)", g, g.LbsLabel, g.LbsLabel.TextSize * scaleOf(g.LbsLabel), vmFeet, podiumCentre, false)
end
-- the Records Board: a player at the board (2 studs in front of its centre) and a little back (4 studs)
local bf = MAP.Hub.RecordsBoard.BoardFace
local normal = -bf.CFrame.RightVector -- the Left face looks along the part's -X
for _, dist in { 2, 4 } do
	local feet = Vector3.new(bf.Position.X, 1, bf.Position.Z) + normal * (bf.Size.X / 2 + dist)
	check(string.format("BoardGui.SubLabel (%d studs in front)", dist), board, board.SubLabel, board.SubLabel.TextSize, feet, nil, dist == 2)
	check(string.format("BoardGui.Title (%d studs in front)", dist), board, board.Title, board.Title.TextSize * scaleOf(board.Title), feet, nil, false)
	check(string.format("BoardGui.Row1 (%d studs in front)", dist), board, board.Row1, board.Row1.TextSize * scaleOf(board.Row1), feet, nil, false)
end
-- the signpost: a player on the green 6 and 10 studs in front of each board face (the words are reported; 14 px cannot fit a 1.4-stud board)
for _, b in { "Board_Stall", "Board_Stage", "Board_Patches", "Board_Records" } do
	local part = MAP.Hub.Signpost[b]
	for _, f in { "FrontGui", "BackGui" } do
		local g = part[f]
		local nrm = if f == "FrontGui" then part.CFrame.LookVector else -part.CFrame.LookVector
		for _, dist in { 6, 10 } do
			local feet = Vector3.new(part.Position.X, 1, part.Position.Z) + Vector3.new(nrm.X, 0, nrm.Z).Unit * dist
			check(string.format("%s.%s.WordLabel (%d studs)", b, f, dist), g, g.WordLabel, g.WordLabel.TextSize, feet, nil, false)
			check(string.format("%s.%s.Picture height (%d studs)", b, f, dist), g, g.Picture, g.Picture.AbsoluteSize.Y, feet, nil, false)
		end
	end
end
-- the arch: a player on the road 10 and 20 studs west of the arch, facing the fair
local archFeet = { Vector3.new(arch.Position.X - 10, 0, arch.Position.Z), Vector3.new(arch.Position.X - 20, 0, arch.Position.Z) }
for _, feet in archFeet do
	check(string.format("SignGui.TitleLabel (%.0f studs west)", arch.Position.X - feet.X), sg, sg.TitleLabel, sg.TitleLabel.TextSize, feet, nil, true)
end
table.insert(out, 1, string.format("v2-d3-99-verify: %d problem(s)", problems))
if SUMMARY then -- only the count, every FAIL, the fits and the measured lines (structure oks and info lines left out)
	local short = {}
	for _, line in out do
		local isStructureOk = string.sub(line, 1, 7) == "  ok   " and not string.find(line, " px", 1, true)
		local isInfo = string.sub(line, 1, 7) == "  info "
		if not isStructureOk and not isInfo then
			table.insert(short, line)
		end
	end
	return table.concat(short, "\n")
end
return table.concat(out, "\n")
