assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-90-install.luau (world-builder, giant-pumpkin v2 drop 4 "Prize Pumpkin Season", build step 2 + the 109 and 113 follow-ups; Edit via execute_luau)
-- The Drop 4 install: ONE reversible switch between the Drop 3 world (Workspace.Map as live v258, Layout "Drop3") and the Drop 4 world with the Prize Pumpkin Field built
-- (Layout "Drop4"), modelled on d3-90-swap but much smaller. It never touches Terrain, Lighting or a script.
--   MODE "status"    Layout, Festival Field Status, staged units and parts, parked pieces, D4 / ShowWhen / ParkedFrom census, part counts (Map, Hub, FestivalField), tag census
--                    (no tag under ServerStorage), leftovers.
--   MODE "apply"     Layout "Drop4Swapping" -> 1 install every top-most D4 unit of ServerStorage.Drop4Stage.New at its path under Map (SwapTags become tags) -> 2 move the old
--                    Edge pieces into the new folders (FarmGate model and the closed Gate leaf -> Entrance, the four CornRings and the Bales -> Border; the Edge folder goes), each
--                    recording its old parent path in D4From -> 3 attributes: FestivalField Status "Open", ShowWhen on the pieces that swap (the closed Gate "FieldNotOpen"; each NPC's
--                    everyday hat or scarf and the Scarecrow "NotHalloween") and the Scarecrow's tag SeasonalDecor kept in D4Tags (a swapped piece carries no tag), and the PROPS rows:
--                    FarmGate.Posts' CollisionFidelity Box -> PreciseConvexDecomposition (its Box is the whole 12-stud gate line and seals the opening even when the gate is open) and
--                    CanCollide false -> true on the five Border pieces (CornRing_North/South/East/West, Bales: Drop 3's walk-through Edge pieces; decision 11, Drop 3: decor a player could
--                    walk into collides, so the Trail bends round it and enters by the gate) and Border.Bales' CFrame 4 studs east (centre (98, 1.5, -68) -> (102, 1.5, -68), rotation kept: the
--                    Trail's long first leg cut the pile's corner by the entrance, follow-up 113). Each old value is kept in D4P_<property> (the Drop 3 d3-90 pattern; D4P_CFrame holds the
--                    exact old CFrame as a CFrame attribute, the others hold text) -> 4 dress
--                    "preopen": the closed Gate in place; GateOpen, the Halloween set, the six CostumeHats and ScarecrowCostume parked in ServerStorage.SeasonParked -> Layout "Drop4".
--   MODE "undo"      Layout "Drop4Swapping" -> 1 unpark everything -> 2 the moved pieces go home (the Edge folder is made again) -> 3 every top-most D4 unit goes back to
--                    Drop4Stage.New at its path (tags -> SwapTags) -> 4 ShowWhen removed from the pieces that gained it, the Scarecrow's tag restored, every D4P_<property> record written back
--                    to its property (read back after a yield, then cleared), Status "Reserved" -> Layout "Drop3";
--                    asserts no bookkeeping attribute is left under Map and no tag under ServerStorage. The inventory then equals world/d4-01-baseline.json (it does not record
--                    CollisionFidelity or CanCollide: read those directly).
--   MODE "dress"     STATE "preopen" | "open" | "halloween" | "after": what SeasonService's dressing pass will do, so the part counts and the costumes can be measured in Edit. Each piece
--                    carrying ShowWhen is shown (at its home, ParkedFrom removed) or hidden (parked, ParkedFrom = "Map/" .. its home parent path) by the rule below.
--                    FieldOpen = the clock is past openAt; Halloween = inside the dressing window. "open" and "after" dress the same; "halloween" is open plus Halloween.
--   MODE "finalize"  (only after the release is verified live, never before) strips D4, D4From, D4Tags, SwapTags and the D4P_ records from Map, SeasonParked and Templates and deletes the
--                    empty Drop4Stage; the changed properties (FarmGate.Posts Precise, the Border pieces CanCollide true, Border.Bales where it was moved) stay.
--                    DRY = true only reports what it would do.
-- RETIRED 2026-10-16 (report 140 #6, drop 4.1 world step 1 item 4): once the finalize has run and the release is live (ServerStorage.Drop4Stage gone, no D4 attribute left under Map, SeasonParked or Templates),
-- MODE "apply" and MODE "undo" REFUSE with an error before they touch anything. Their bookkeeping (D4, D4From, D4Tags, D4P_*, the stage folder) is deleted, so an undo would only unpark every
-- parked piece at once, destroy SeasonParked and strip ShowWhen from the 22 swap pieces while passing its own asserts, and an apply would stop at its first move row. "status", "dress" and "finalize"
-- still work; "status" prints whether the refusal is armed.
-- The swap contract for SeasonService (re-parent only; never :PivotTo, never set a CFrame):
--   show a piece : piece.Parent = <the instance at ParkedFrom, resolved from Map>; piece:SetAttribute("ParkedFrom", nil)
--   hide a piece : piece:SetAttribute("ParkedFrom", "Map/" .. <path of piece.Parent below Map>); piece.Parent = ServerStorage.SeasonParked
--   A parked piece is found by (Name, ParkedFrom): the six CostumeHats share their name and differ in ParkedFrom. A piece carries no tag, ever.
-- Cache: running this file leaves _G.D4Install; later calls in the same Studio session use `return _G.D4Install.run("undo")`.
local MODE = "status" -- "status" | "apply" | "undo" | "dress" | "finalize"
local STATE = "preopen" -- for "dress"
local DRY = true -- for "finalize"

local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local MAP = workspace:WaitForChild("Map")

-- the old Edge pieces that join the new folders: cur = where they stand when the row runs, from = the parent path recorded in D4From, to = their new parent
local MOVES = {
	{ cur = "FestivalField/Edge/FarmGate/Gate", from = "FestivalField/Edge/FarmGate", to = "FestivalField/Entrance" },
	{ cur = "FestivalField/Edge/FarmGate", from = "FestivalField/Edge", to = "FestivalField/Entrance" },
	{ cur = "FestivalField/Edge/CornRing_North", from = "FestivalField/Edge", to = "FestivalField/Border" },
	{ cur = "FestivalField/Edge/CornRing_South", from = "FestivalField/Edge", to = "FestivalField/Border" },
	{ cur = "FestivalField/Edge/CornRing_East", from = "FestivalField/Edge", to = "FestivalField/Border" },
	{ cur = "FestivalField/Edge/CornRing_West", from = "FestivalField/Edge", to = "FestivalField/Border" },
	{ cur = "FestivalField/Edge/Bales", from = "FestivalField/Edge", to = "FestivalField/Border" },
}
-- existing pieces that gain ShowWhen (path when apply step 3 runs)
local SHOW = {
	{ "FestivalField/Entrance/Gate", "FieldNotOpen" },
	{ "Hub/People/Host/BoaterHat", "NotHalloween" },
	{ "Hub/People/Keeper/StrawHat", "NotHalloween" },
	{ "Hub/People/Fairgoer1/KnitHat", "NotHalloween" },
	{ "Hub/People/Fairgoer2/FlatCap", "NotHalloween" },
	{ "Hub/People/Fairgoer3/Beret", "NotHalloween" },
	{ "Hub/People/Fairgoer4/Scarf", "NotHalloween" },
	{ "Hub/Decor/Scarecrow", "NotHalloween" },
}
-- existing pieces whose properties change at apply: { path when apply step 3 runs, property, the new value, the Drop 3 value it must have now }. A Box union is its whole bounding
-- box: FarmGate.Posts (two posts 1 wide at x 84..85 and 95..96) would fill the gate line. The Border pieces collide so that the Trail enters by the gate (decision 11, Drop 3).
-- A "CFrame" row names POSITIONS (a Vector3 each): apply moves the piece there and keeps its rotation; D4P_CFrame keeps the exact old CFrame.
-- Apply asserts the Drop 3 value before it records it in D4P_<property> (so a part somebody already changed by hand can never be recorded as "the original"), sets the new value,
-- yields once and asserts it took (a UnionOperation's CollisionFidelity applies only after the script yields); undo writes the record back, yields, asserts, then clears it.
local PROPS = {
	{ "FestivalField/Entrance/FarmGate/Posts", "CollisionFidelity", Enum.CollisionFidelity.PreciseConvexDecomposition, Enum.CollisionFidelity.Box },
	{ "FestivalField/Border/CornRing_North", "CanCollide", true, false },
	{ "FestivalField/Border/CornRing_South", "CanCollide", true, false },
	{ "FestivalField/Border/CornRing_East", "CanCollide", true, false },
	{ "FestivalField/Border/CornRing_West", "CanCollide", true, false },
	{ "FestivalField/Border/Bales", "CanCollide", true, false },
	{ "FestivalField/Border/Bales", "CFrame", Vector3.new(102, 1.5, -68), Vector3.new(98, 1.5, -68) },
}
local function propText(v: any): string -- the text kept in D4P_<property> (a CFrame row's record is the CFrame itself, see recordOf)
	return if typeof(v) == "EnumItem" then v.Name else tostring(v)
end
local function sameAs(prop: string, cur: any, want: any): boolean -- a CFrame row's `want` is a position, the others' the value itself
	if prop == "CFrame" then
		return (cur.Position - want).Magnitude < 0.001
	end
	return cur == want
end
local function sameCFrame(a: CFrame, b: CFrame): boolean -- undo's read-back: where it stands and which way it faces
	return (a.Position - b.Position).Magnitude < 0.001 and a.LookVector:Dot(b.LookVector) > 0.99999 and a.UpVector:Dot(b.UpVector) > 0.99999
end
local function newValue(prop: string, cur: any, want: any): any -- what apply writes
	if prop == "CFrame" then
		return CFrame.new(want) * cur.Rotation
	end
	return want
end
local function recordOf(prop: string, cur: any, old: any): any -- what D4P_<property> holds
	if prop == "CFrame" then
		return cur
	end
	return propText(old)
end
local DECODE: { [string]: (any) -> any } = {
	CanCollide = function(s: any): any
		return tostring(s) == "true"
	end,
	CollisionFidelity = function(s: any): any
		return assert((Enum.CollisionFidelity :: any)[tostring(s)], "unknown CollisionFidelity " .. tostring(s))
	end,
	CFrame = function(v: any): any
		assert(typeof(v) == "CFrame", "D4P_CFrame must hold a CFrame, not " .. typeof(v))
		return v
	end,
}
for _, p in PROPS do
	assert(DECODE[p[2]], "PROPS: no decoder for " .. p[2])
end
local STATES = { preopen = { open = false, hal = false }, open = { open = true, hal = false }, halloween = { open = true, hal = true }, after = { open = true, hal = false } }

-- ---------------------------------------------------------------- helpers
local function at(root: Instance, path: string): Instance?
	local cur: Instance? = root
	for seg in string.gmatch(path, "[^/]+") do
		cur = (cur :: Instance):FindFirstChild(seg)
		if not cur then
			return nil
		end
	end
	return cur
end
local function pathOf(inst: Instance, root: Instance): string -- names from below root down to inst, joined by "/"
	local names, cur = {}, inst
	while cur ~= root do
		table.insert(names, 1, cur.Name)
		cur = cur.Parent :: Instance
	end
	return table.concat(names, "/")
end
local function depthOf(path: string): number
	local n = 0
	for _ in string.gmatch(path, "[^/]+") do
		n += 1
	end
	return n
end
local function folderIn(parent: Instance, name: string): Folder
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f :: Folder
end
local function selfAndDesc(root: Instance): { Instance }
	local t = root:GetDescendants()
	table.insert(t, 1, root)
	return t
end
local function stripTags(root: Instance, attr: string)
	for _, inst in selfAndDesc(root) do
		local tags = CS:GetTags(inst)
		if #tags > 0 then
			inst:SetAttribute(attr, table.concat(tags, ","))
			for _, tag in tags do
				CS:RemoveTag(inst, tag)
			end
		end
	end
end
local function restoreTags(root: Instance, attr: string)
	for _, inst in selfAndDesc(root) do
		local s = inst:GetAttribute(attr)
		if s then
			for tag in string.gmatch(s :: string, "[^,]+") do
				CS:AddTag(inst, tag)
			end
			inst:SetAttribute(attr, nil)
		end
	end
end
local function topD4(root: Instance, out: { Instance }): { Instance } -- top-most D4-marked instances below root
	for _, c in root:GetChildren() do
		if c:GetAttribute("D4") then
			table.insert(out, c)
		else
			topD4(c, out)
		end
	end
	return out
end
local function pruneEmpty(root: Instance) -- drop empty proxy folders (never a D4-marked one)
	for _, c in root:GetChildren() do
		if c:IsA("Folder") and not c:GetAttribute("D4") then
			pruneEmpty(c)
			if #c:GetChildren() == 0 then
				c:Destroy()
			end
		end
	end
end
local function parts(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local function layout(): string
	return (MAP:GetAttribute("Layout") :: string?) or "none"
end
local function stageRoot(): Folder
	return folderIn(folderIn(SS, "Drop4Stage"), "New")
end
local function proxy(root: Instance, path: string): Instance
	local cur = root
	for seg in string.gmatch(path, "[^/]+") do
		cur = folderIn(cur, seg)
	end
	return cur
end
local function resolveHome(path: string): Instance?
	return at(MAP, (string.gsub(path, "^Map/?", "")))
end
local function tagsUnder(root: Instance): { string }
	local out = {}
	for _, inst in selfAndDesc(root) do
		if #CS:GetTags(inst) > 0 then
			table.insert(out, inst:GetFullName())
		end
	end
	return out
end
local function parkedFolder(): Folder
	return folderIn(SS, "SeasonParked")
end
-- The refusal (report 140 #6): true when the install was finalized, i.e. neither ServerStorage.Drop4Stage nor any D4 attribute remains. Then apply and undo have nothing to work from.
local function retired(): (boolean, string)
	if SS:FindFirstChild("Drop4Stage") then
		return false, ""
	end
	local roots = { MAP }
	for _, name in { "SeasonParked", "Templates" } do
		local r = SS:FindFirstChild(name)
		if r then
			table.insert(roots, r)
		end
	end
	for _, root in roots do
		for _, inst in selfAndDesc(root) do
			if inst:GetAttribute("D4") ~= nil then
				return false, ""
			end
		end
	end
	return true, "d4-90 REFUSED: this install was finalized (no ServerStorage.Drop4Stage, no D4 attribute left); MODE apply and MODE undo are retired and changed nothing. Use MODE status or dress."
end

-- ---------------------------------------------------------------- dressing (what SeasonService will do)
local function shown(sw: string, open: boolean, hal: boolean): boolean
	if sw == "FieldOpen" then
		return open
	elseif sw == "FieldNotOpen" then
		return not open
	elseif sw == "Halloween" then
		return hal
	elseif sw == "NotHalloween" then
		return not hal
	end
	error("unknown ShowWhen " .. tostring(sw))
end
local function park(piece: Instance)
	assert(#tagsUnder(piece) == 0, "a swapped piece carries no tag: " .. piece:GetFullName())
	piece:SetAttribute("ParkedFrom", "Map/" .. pathOf(piece.Parent :: Instance, MAP))
	piece.Parent = parkedFolder()
end
local function unpark(piece: Instance)
	local home = resolveHome(piece:GetAttribute("ParkedFrom") :: string)
	assert(home, "unpark: no home for " .. piece.Name .. " (" .. tostring(piece:GetAttribute("ParkedFrom")) .. ")")
	piece.Parent = home
	piece:SetAttribute("ParkedFrom", nil)
end
local function dress(state: string): string
	local st = assert(STATES[state], "STATE must be preopen, open, halloween or after")
	local atHome, inStore = {}, {}
	for _, d in MAP:GetDescendants() do
		if d:GetAttribute("ShowWhen") then
			table.insert(atHome, d)
		end
	end
	local pk = SS:FindFirstChild("SeasonParked")
	if pk then
		for _, c in pk:GetChildren() do
			if c:GetAttribute("ShowWhen") then
				table.insert(inStore, c)
			end
		end
	end
	local hidden, revealed = 0, 0
	for _, p in atHome do
		if not shown(p:GetAttribute("ShowWhen") :: string, st.open, st.hal) then
			park(p)
			hidden += 1
		end
	end
	for _, p in inStore do
		if shown(p:GetAttribute("ShowWhen") :: string, st.open, st.hal) then
			unpark(p)
			revealed += 1
		end
	end
	return `dress {state}: {hidden} pieces parked, {revealed} shown (open {tostring(st.open)}, halloween {tostring(st.hal)})`
end

-- ---------------------------------------------------------------- APPLY
local function apply(): string
	local gone, why = retired()
	if gone then
		error(why, 0)
	end
	local cur = layout()
	if cur == "Drop4" then
		return "already applied (Layout Drop4)"
	end
	assert(cur == "Drop3" or cur == "Drop4Swapping", "unknown Layout " .. cur .. " (apply needs Drop3; run undo after a crash)")
	local out = {}
	MAP:SetAttribute("Layout", "Drop4Swapping")
	local ff = assert(MAP:FindFirstChild("FestivalField"), "no FestivalField")

	-- 1 install
	local New = stageRoot()
	local n = 0
	for _, piece in topD4(New, {}) do
		local parentPath = pathOf(piece.Parent :: Instance, New)
		local dest = assert(at(MAP, parentPath), "install: no destination Map/" .. parentPath .. " for " .. piece.Name)
		assert(not dest:FindFirstChild(piece.Name), "install: " .. parentPath .. "/" .. piece.Name .. " already exists")
		piece.Parent = dest
		restoreTags(piece, "SwapTags")
		n += 1
	end
	pruneEmpty(New)
	table.insert(out, `1 install: {n} staged units installed`)

	-- 2 the old Edge pieces move into the new folders
	local moved = 0
	for _, m in MOVES do
		local piece = at(MAP, m.cur)
		assert(piece, "move: " .. m.cur .. " not found")
		local dest = assert(at(MAP, m.to), "move: no " .. m.to)
		assert(not dest:FindFirstChild(piece.Name), "move: " .. m.to .. "/" .. piece.Name .. " already exists")
		piece:SetAttribute("D4From", m.from)
		piece.Parent = dest
		moved += 1
	end
	local edge = at(MAP, "FestivalField/Edge")
	if edge then
		assert(#edge:GetChildren() == 0, "the Edge folder still holds " .. #edge:GetChildren() .. " children")
		edge:Destroy()
	end
	table.insert(out, `2 move: {moved} old Edge pieces into Entrance and Border; Edge removed`)

	-- 3 attributes
	ff:SetAttribute("Status", "Open")
	for _, s in SHOW do
		local piece = assert(at(MAP, s[1]), "ShowWhen: " .. s[1] .. " not found")
		piece:SetAttribute("ShowWhen", s[2])
	end
	stripTags(assert(at(MAP, "Hub/Decor/Scarecrow")), "D4Tags") -- a swapped piece carries no tag; undo gives it back
	local propChanged = {}
	for _, p in PROPS do
		local piece = assert(at(MAP, p[1]), p[2] .. ": " .. p[1] .. " not found") :: any
		local attr = "D4P_" .. p[2]
		local cur = piece[p[2]]
		if piece:GetAttribute(attr) == nil then
			assert(sameAs(p[2], cur, p[4]), `{p[2]}: {p[1]} is {propText(cur)}, the Drop 3 value is {propText(p[4])}: run undo, restore it, apply again`)
			piece:SetAttribute(attr, recordOf(p[2], cur, p[4]))
		end
		piece[p[2]] = newValue(p[2], cur, p[3])
		table.insert(propChanged, { piece, p })
	end
	task.wait() -- the engine applies a CollisionFidelity change after the script yields: read straight back, the property still shows the old value (found 2026-10-15)
	for _, c in propChanged do
		assert(sameAs(c[2][2], c[1][c[2][2]], c[2][3]), `{c[2][2]}: {c[2][1]} did not take {propText(c[2][3])}`)
	end
	table.insert(out, `3 attributes: Status "Open", ShowWhen on {#SHOW} existing pieces, the Scarecrow's tag kept in D4Tags, {#PROPS} property row(s) changed (FarmGate.Posts CollisionFidelity, the five Border pieces' CanCollide, Border.Bales' CFrame 4 studs east)`)

	-- 4 the pre-opening dressing
	table.insert(out, "4 " .. dress("preopen"))
	MAP:SetAttribute("Layout", "Drop4")
	table.insert(out, "Layout Drop4")
	return table.concat(out, "\n")
end

-- ---------------------------------------------------------------- UNDO
local BOOK = { "D4", "D4From", "D4Tags", "SwapTags", "ParkedFrom" }
for _, p in PROPS do
	if not table.find(BOOK, "D4P_" .. p[2]) then
		table.insert(BOOK, "D4P_" .. p[2])
	end
end
local function leftovers(): { string }
	local out = {}
	for _, inst in MAP:GetDescendants() do
		for name in inst:GetAttributes() do
			if table.find(BOOK, name) then
				table.insert(out, pathOf(inst, MAP) .. "." .. name)
			end
		end
		if inst:GetAttribute("ShowWhen") then
			table.insert(out, pathOf(inst, MAP) .. ".ShowWhen")
		end
	end
	return out
end
local function undo(): string
	local gone, why = retired()
	if gone then
		error(why, 0)
	end
	local cur = layout()
	if cur == "Drop3" and #leftovers() == 0 then
		return "already Drop3"
	end
	local out = {}
	MAP:SetAttribute("Layout", "Drop4Swapping")
	local ff = assert(MAP:FindFirstChild("FestivalField"), "no FestivalField")

	-- 1 unpark everything
	local pk = SS:FindFirstChild("SeasonParked")
	local back = 0
	if pk then
		for _, c in pk:GetChildren() do
			if c:GetAttribute("ParkedFrom") then
				unpark(c)
				back += 1
			end
		end
		assert(#pk:GetChildren() == 0, "SeasonParked still holds " .. #pk:GetChildren() .. " pieces without ParkedFrom")
		pk:Destroy()
	end
	table.insert(out, `1 unpark: {back} pieces back home; SeasonParked removed`)

	-- 2 the moved pieces go home, shallow homes first
	local list = {}
	for _, d in MAP:GetDescendants() do
		if d:GetAttribute("D4From") then
			table.insert(list, d)
		end
	end
	table.sort(list, function(a, b)
		return depthOf(a:GetAttribute("D4From") :: string) < depthOf(b:GetAttribute("D4From") :: string)
	end)
	if #list > 0 and not at(MAP, "FestivalField/Edge") then
		local e = Instance.new("Folder")
		e.Name = "Edge"
		e.Parent = ff
	end
	for _, piece in list do
		local home = assert(at(MAP, piece:GetAttribute("D4From") :: string), "undo: no home " .. tostring(piece:GetAttribute("D4From")))
		piece.Parent = home
		piece:SetAttribute("D4From", nil)
	end
	table.insert(out, `2 home: {#list} old Edge pieces back`)

	-- 3 every top-most D4 unit goes back to the stage
	local New = stageRoot()
	local units = topD4(MAP, {})
	for _, piece in units do
		local parentPath = pathOf(piece.Parent :: Instance, MAP)
		stripTags(piece, "SwapTags")
		piece.Parent = proxy(New, parentPath)
	end
	table.insert(out, `3 stage: {#units} units back in Drop4Stage.New`)

	-- 4 the existing pieces lose what apply gave them
	local nShow, nTag, nProp = 0, 0, 0
	local propChanged = {}
	for _, d in MAP:GetDescendants() do
		if d:GetAttribute("ShowWhen") then
			d:SetAttribute("ShowWhen", nil)
			nShow += 1
		end
		if d:GetAttribute("D4Tags") then
			restoreTags(d, "D4Tags")
			nTag += 1
		end
		for name, raw in d:GetAttributes() do
			if string.sub(name, 1, 4) == "D4P_" then
				local prop = string.sub(name, 5)
				local decode = assert(DECODE[prop], "undo: no decoder for " .. name)
				local value = decode(raw)
				local target: any = d
				target[prop] = value
				table.insert(propChanged, { target, prop, value, name })
			end
		end
	end
	task.wait() -- a CollisionFidelity change is applied after the script yields (apply step 3); a record is cleared only once its value is read back
	for _, c in propChanged do
		local took = if c[2] == "CFrame" then sameCFrame(c[1][c[2]], c[3]) else c[1][c[2]] == c[3]
		assert(took, `undo: {c[1]:GetFullName()} did not take {c[2]} {propText(c[3])}`)
		c[1]:SetAttribute(c[4], nil)
		nProp += 1
	end
	ff:SetAttribute("Status", "Reserved")
	MAP:SetAttribute("Layout", "Drop3")
	local left = leftovers()
	assert(#left == 0, "undo left bookkeeping attributes: " .. table.concat(left, ", "):sub(1, 400))
	local tagged = {}
	for _, d in SS:GetDescendants() do
		if #CS:GetTags(d) > 0 then
			table.insert(tagged, d:GetFullName())
		end
	end
	assert(#tagged == 0, "tags under ServerStorage: " .. table.concat(tagged, ", "):sub(1, 400))
	table.insert(out, `4 restore: ShowWhen removed from {nShow} pieces, {nTag} tags restored, {nProp} property record(s) written back and read back, Status "Reserved", Layout Drop3; no bookkeeping attribute under Map; no tag under ServerStorage`)
	return table.concat(out, "\n")
end

-- ---------------------------------------------------------------- status, finalize, dispatch
local function status(): string
	local st = SS:FindFirstChild("Drop4Stage")
	local New = st and st:FindFirstChild("New")
	local stageUnits, stageParts = 0, 0
	if New then
		for _, u in topD4(New, {}) do
			stageUnits += 1
			stageParts += parts(u)
		end
	end
	local pk = SS:FindFirstChild("SeasonParked")
	local parkedN, parkedParts = 0, 0
	local parkedBy = {}
	if pk then
		for _, c in pk:GetChildren() do
			parkedN += 1
			parkedParts += parts(c)
			local sw = tostring(c:GetAttribute("ShowWhen"))
			parkedBy[sw] = (parkedBy[sw] or 0) + 1
		end
	end
	local homeBy, d4n, fromN, tagsN, propBy = {}, 0, 0, 0, {}
	for _, d in MAP:GetDescendants() do
		local sw = d:GetAttribute("ShowWhen")
		if sw then
			homeBy[tostring(sw)] = (homeBy[tostring(sw)] or 0) + 1
		end
		if d:GetAttribute("D4") then
			d4n += 1
		end
		if d:GetAttribute("D4From") then
			fromN += 1
		end
		if d:GetAttribute("D4Tags") then
			tagsN += 1
		end
		for name in d:GetAttributes() do
			if string.sub(name, 1, 4) == "D4P_" then
				propBy[string.sub(name, 5)] = (propBy[string.sub(name, 5)] or 0) + 1
			end
		end
	end
	local function fmt(t: { [string]: number }): string
		local keys = {}
		for k, v in t do
			table.insert(keys, k .. "=" .. v)
		end
		table.sort(keys)
		return if #keys == 0 then "none" else table.concat(keys, " ")
	end
	local ff = MAP:FindFirstChild("FestivalField")
	local tagged = {}
	for _, d in SS:GetDescendants() do
		if #CS:GetTags(d) > 0 then
			table.insert(tagged, d:GetFullName())
		end
	end
	local lf = SS:FindFirstChild("Templates") and SS.Templates:FindFirstChild("LanternFaces")
	return table.concat({
		`Layout: {layout()}; FestivalField Status: {tostring(ff and ff:GetAttribute("Status"))}`,
		`stage: {stageUnits} D4 units, {stageParts} parts staged`,
		`SeasonParked: {parkedN} pieces, {parkedParts} parts (ShowWhen {fmt(parkedBy)})`,
		`ShowWhen at home under Map: {fmt(homeBy)}; D4-marked instances under Map: {d4n}; D4From: {fromN}; D4Tags: {tagsN}; D4P_ records: {fmt(propBy)}`,
		`BaseParts: Map {parts(MAP)}, Hub {parts(MAP.Hub)}, FestivalField {if ff then parts(ff) else 0}`,
		`Templates.LanternFaces: {if lf then #lf:GetChildren() else 0} faces`,
		`tag census: {#tagged} tagged instances under ServerStorage (must be 0) {table.concat(tagged, ", "):sub(1, 200)}`,
		`refusal armed (apply and undo are retired): {tostring((retired()))}`,
	}, "\n")
end

local function finalize(): string
	assert(layout() == "Drop4", "finalize needs Layout Drop4")
	local roots = { MAP }
	local pk = SS:FindFirstChild("SeasonParked")
	if pk then
		table.insert(roots, pk)
	end
	local tpl = SS:FindFirstChild("Templates")
	if tpl then
		table.insert(roots, tpl)
	end
	local st = SS:FindFirstChild("Drop4Stage")
	local New = st and st:FindFirstChild("New")
	assert(not New or #topD4(New, {}) == 0, "the stage still holds D4 units")
	local n = 0
	for _, root in roots do
		for _, inst in selfAndDesc(root) do
			for name in inst:GetAttributes() do
				if table.find(BOOK, name) and name ~= "ParkedFrom" then
					if not DRY then
						inst:SetAttribute(name, nil)
					end
					n += 1
				end
			end
		end
	end
	if not DRY and st then
		st:Destroy()
	end
	return `finalize{if DRY then " (DRY RUN, nothing changed)" else ""}: {n} bookkeeping attributes {if DRY then "would be " else ""}stripped (D4, D4From, D4Tags, SwapTags and the D4P_ records; FarmGate.Posts stays PreciseConvexDecomposition, the Border pieces stay CanCollide true and Border.Bales stays where it was moved); Drop4Stage {if DRY then "would be " else ""}deleted; ParkedFrom and ShowWhen stay (they are the live swap contract)`
end

local D4Install = {}
function D4Install.run(mode: string, state: string?): string
	if mode == "status" then
		return status()
	elseif mode == "apply" then
		return apply() .. "\n" .. status()
	elseif mode == "undo" then
		return undo() .. "\n" .. status()
	elseif mode == "dress" then
		return dress(state or "preopen") .. "\n" .. status()
	elseif mode == "finalize" then
		return finalize()
	end
	error("MODE must be status, apply, undo, dress or finalize")
end
D4Install.status = status
D4Install.dress = dress
D4Install.retired = retired
;(_G :: any).D4Install = D4Install
return D4Install.run(MODE, STATE)
