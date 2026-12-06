assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer fix round (report 258; capture report 255 issue #1): the gate rail's Pennants row and Items
-- re-laid so no flag, ribbon or count badge sits under, or against, the rail frame's posts. The 12 Map SurfaceGuis
-- Workspace.Map.Patches.Patch1..6.Gate.RibbonRail.RailBoard.RailFront/RailBack (the 8 x 2-stud board at 50 px a stud: a 400 x 100
-- canvas), identically on each. Layout properties only: Position and Size of Items, its slots, their Pictures and CountLabels,
-- Pennants, the five Pennant_<game> frames and Cord2, and the Items list's Padding. 0 parts, 0 instances created or deleted; no
-- Visible, Text, Image, colour, name, parent, UIScale or script change. Registers _G.XD258Rail = { apply, undo, status, measure }
-- and runs nothing by itself; clear it afterwards (_G.XD258Rail = nil: the preflight wants _G without designer entries).
--
-- WHAT WAS MEASURED (2026-10-26, Patch1.Gate.RibbonRail.Rope, a UnionOperation whose collision fidelity is Box, so rays cannot see
-- its shape; CSG probes (IntersectAsync against a clone, 130 calls, probe widths 0.02 stud) read the real mesh):
--   posts: x -4.00..-3.50 and 3.50..4.00 stud (canvas 0..25 px and 375..400 px), full height; depth 0.50 stud, centred on the
--   board, so each post stands 0.15 stud (7.5 px) in front of the face and reaches 0.35 stud behind it (the board is transparent,
--   so the post's inner side face shows through the gui); the top bar lies above the board (y 1.00..1.50), clear of the canvas.
--   This is the 0.5-stud-voxel GateRope model (world/v2-24-gate-rails.luau) to the probe's resolution.
-- WHAT IT MEANS FOR THE CANVAS: a viewer sideways e studs from the board's middle and D studs in front of the face sees
--   the OCCLUDER edge (where a post's front slab hides the face) at 25 + 50*(-3.5 - e)*0.15/(D - 0.15) px on the left when e < -3.5
--   (the right post mirrors), and the SILHOUETTE edge (the post's front plus the inner side face seen through the board) at
--   25 + 50*(e + 3.5)*0.35/(D + 0.35) px on the left when e > -3.5. Head-on: occluder 25/375, silhouette 30/370 at 12 studs and
--   32.1/367.9 at 8.25 studs. At 30 degrees and 12 studs the occluder moves in by at most 2.2 px and the silhouette by at most 15.5 px.
--   Checked against report 255's head-on frame (reports/v2/255-captures/06-rail-pennants-headon-owner-side.jpg, scanned along y 480):
--   the left post's outer edge, its front-to-side-face edge and its silhouette edge sit at screen x 399, 446 and 464.5; the model with
--   the camera 8.24 studs from the face gives 398, 445 and 464.1. The right post's occluder edge, where the regatta flag's sliver
--   ends, is at 1096 (model 1095).
-- THE RULE the layout meets (R.measure checks it from the live GUI on a clone, everything shown): every element's rectangle (slot,
--   picture, count badge, hook, pennant frame, flag, peg, star, cord) AND its drawn ink (the Pennant, Star and Rosette art bounds, read
--   from the portraits' alpha boxes) is >= 6 px clear of both edges of each post (the occluder edge and the silhouette edge), head-on at
--   12 and 8.25 studs and 30 degrees either side at 12 studs (along the ray and perpendicular). The silhouette edge is the binding one:
--   at 30 degrees it is at 40.5 px (and 359.5), so every rectangle lies inside 46.5..353.5.
-- THE LAYOUT (px on the 400 x 100 canvas): Items [47.2, 245.6]: four slots of 49.6 px with no padding (a slot is 0.25 of Items), the
--   Picture 0.496 of the height (49.6 px square), the CountLabel 0.95 of the slot (47.1 px: "x99" is 43 px at TextSize 24, the real
--   "x99" with the multiplication sign 39 px); Pennants [246.8, 352.8], flags 45 px tall (frame 36.9 wide, art 28.5 px: +12.5 %),
--   34.5 px between centres, the first string's flags hang from the rope at y 0, the second string (Cord2) at y 49, its flags
--   between the first row's. Every rectangle spans 47.2..352.75.
-- apply() expects exactly v2-d51-01's re-laid state on all 12 faces (it refuses if any value differs), undo() expects exactly this
-- layout and puts v2-d51-01's back; neither can run twice, and each is one non-yielding chunk. Edit writes need RunService:IsEdit(),
-- not running, ServerStorage.DevPlayLock nil.
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local CoreGui = game:GetService("CoreGui")

local CW, CH = 400, 100 -- the face's canvas in px
type Layout = {
	itemsPos: UDim2, itemsSize: UDim2, padding: UDim, slotSize: UDim2, pictureSize: UDim2, countSize: UDim2,
	pennantsPos: UDim2, pennantsSize: UDim2, flagSize: UDim2, flagPos: { [string]: UDim2 }, cordPos: UDim2, cordSize: UDim2,
}
-- v2-d51-01's re-laid state (read back from Patch1.RailFront 2026-10-26)
local PREV: Layout = {
	itemsPos = UDim2.new(0, 0, 0, 0), itemsSize = UDim2.fromScale(0.705, 1), padding = UDim.new(0, 6), slotSize = UDim2.new(0.234, 0, 1, 0),
	pictureSize = UDim2.new(0, 0, 0.6, 0), countSize = UDim2.new(0.9, 0, 0.3, 0), pennantsPos = UDim2.fromScale(0.72, 0), pennantsSize = UDim2.fromScale(0.27, 1),
	flagSize = UDim2.new(0, 0, 0.4, 0), cordPos = UDim2.fromScale(0.5, 0.52), cordSize = UDim2.new(0.9, 0, 0, 3),
	flagPos = { guess = UDim2.fromScale(0.165, 0.06), ducks = UDim2.fromScale(0.5, 0.06), regatta = UDim2.fromScale(0.835, 0.06),
		pull = UDim2.fromScale(0.3325, 0.56), kite = UDim2.fromScale(0.6675, 0.56) },
}
-- this layout, in px
local ITEMS_LEFT, SLOT_W, SLOT_PAD = 47.2, 49.6, 0 -- Items starts at 47.2; four slots of 49.6 with nothing between
local ITEMS_W = 4 * SLOT_W + 3 * SLOT_PAD -- 198.4, so the list fills its frame when all four show (it centres whatever shows)
local PICTURE_H, BADGE_W = SLOT_W / CH, 0.95 -- the Picture's height share (a square as wide as the slot: 49.6 px), the CountLabel's width share (47.1 px)
local P_LEFT, P_W, SPACING = 246.8, 106, 34.5 -- the Pennants zone and the distance between flag centres on a string
local FLAG_H = 45 -- px; the frame is 0.82 as wide (36.9), the art 77 % of that
local ROW1_Y, ROW2_Y, CORD_Y = 6.75, 53.4, 49 -- px: the flags' tops (row 1's hook then ends at the rope, y 0) and the second string's middle
local NEW: Layout = {
	itemsPos = UDim2.fromScale(ITEMS_LEFT / CW, 0), itemsSize = UDim2.fromScale(ITEMS_W / CW, 1), padding = UDim.new(0, SLOT_PAD),
	slotSize = UDim2.new(SLOT_W / ITEMS_W, 0, 1, 0), pictureSize = UDim2.new(0, 0, PICTURE_H, 0), countSize = UDim2.new(BADGE_W, 0, 0.3, 0),
	pennantsPos = UDim2.fromScale(P_LEFT / CW, 0), pennantsSize = UDim2.fromScale(P_W / CW, 1), flagSize = UDim2.new(0, 0, FLAG_H / CH, 0),
	cordPos = UDim2.fromScale(0.5, CORD_Y / CH), cordSize = UDim2.new(0.9, 0, 0, 3),
	flagPos = { guess = UDim2.fromScale(0.5 - SPACING / P_W, ROW1_Y / CH), ducks = UDim2.fromScale(0.5, ROW1_Y / CH), regatta = UDim2.fromScale(0.5 + SPACING / P_W, ROW1_Y / CH),
		pull = UDim2.fromScale(0.5 - SPACING / 2 / P_W, ROW2_Y / CH), kite = UDim2.fromScale(0.5 + SPACING / 2 / P_W, ROW2_Y / CH) },
}

local SLOTS = { "Ribbon", "First", "Second", "Third", "Keepsake" } -- Keepsake: v2-d51-01's hidden copy of Third (no writer yet)
local GAMES = { "guess", "ducks", "regatta", "pull", "kite" }
local HOOK = { guess = 0.27, ducks = 0.27, regatta = 0.27, pull = 0.2, kite = 0.2 } -- the hook's length, a share of the flag's height
local STARS = { { 0.34, 0.27 }, { 0.51, 0.22 }, { 0.66, 0.17 } } -- y on the flag and size (a share of its width): unchanged, they scale with the flag

type Exp = { path: { string }, prop: string, want: any, write: boolean }
-- every value a face must hold in a state; write = true marks the ones this layout changes, the rest must not differ in either state
local function expectations(s: Layout): { Exp }
	local list: { Exp } = {}
	local function add(path: { string }, prop: string, want: any, write: boolean)
		table.insert(list, { path = path, prop = prop, want = want, write = write })
	end
	add({ "Items" }, "Position", s.itemsPos, true)
	add({ "Items" }, "Size", s.itemsSize, true)
	add({ "Items", "UIListLayout" }, "Padding", s.padding, true)
	for _, n in SLOTS do
		add({ "Items", n }, "Size", s.slotSize, true)
		add({ "Items", n, "Picture" }, "Size", s.pictureSize, true)
		add({ "Items", n, "CountLabel" }, "Size", s.countSize, true)
		add({ "Items", n, "Picture" }, "Position", UDim2.fromScale(0.5, 0.1), false)
		add({ "Items", n, "CountLabel" }, "Position", UDim2.new(0.5, 0, 1, -2), false)
		add({ "Items", n, "CountLabel" }, "TextSize", 24, false)
		add({ "Items", n, "Hook" }, "Size", UDim2.new(0, 4, 0.14, 0), false)
		add({ "Items", n, "PopScale" }, "Scale", 1, false)
	end
	add({ "Pennants" }, "Position", s.pennantsPos, true)
	add({ "Pennants" }, "Size", s.pennantsSize, true)
	add({ "Pennants", "Cord2" }, "Position", s.cordPos, true)
	add({ "Pennants", "Cord2" }, "Size", s.cordSize, true)
	for _, id in GAMES do
		local p = "Pennant_" .. id
		add({ "Pennants", p }, "Position", s.flagPos[id], true)
		add({ "Pennants", p }, "Size", s.flagSize, true)
		add({ "Pennants", p, "PopScale" }, "Scale", 1, false)
		add({ "Pennants", p, "UIAspectRatioConstraint" }, "AspectRatio", 0.82, false)
		add({ "Pennants", p, "Hook" }, "Position", UDim2.fromScale(0.5, 0.12), false)
		add({ "Pennants", p, "Hook" }, "Size", UDim2.new(0, 3, HOOK[id], 0), false)
		add({ "Pennants", p, "Peg" }, "Position", UDim2.fromScale(0.5, 0.1), false)
		add({ "Pennants", p, "Peg" }, "Size", UDim2.fromScale(0.2, 0.2), false)
		add({ "Pennants", p, "Flag" }, "Size", UDim2.fromScale(1, 1), false)
		for i, st in STARS do
			add({ "Pennants", p, "Star" .. i }, "Position", UDim2.fromScale(0.5, st[1]), false)
			add({ "Pennants", p, "Star" .. i }, "Size", UDim2.fromScale(st[2], 0), false)
		end
	end
	return list
end
local EXPECT_PREV, EXPECT_NEW = expectations(PREV), expectations(NEW)

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 2e-4
end
local function same(got: any, want: any): boolean
	local t = typeof(want)
	if t == "UDim2" then
		return near(got.X.Scale, want.X.Scale) and got.X.Offset == want.X.Offset and near(got.Y.Scale, want.Y.Scale) and got.Y.Offset == want.Y.Offset
	elseif t == "UDim" then
		return near(got.Scale, want.Scale) and got.Offset == want.Offset
	elseif t == "number" then
		return near(got, want)
	end
	return got == want
end
local function resolve(gui: Instance, path: { string }): Instance?
	local node: Instance? = gui
	for _, name in path do
		node = if node then node:FindFirstChild(name) else nil
	end
	return node
end
-- every value that differs from a state (empty: the face is in it)
local function problems(gui: Instance, list: { Exp }): { string }
	local bad: { string } = {}
	for _, e in list do
		local o = resolve(gui, e.path)
		if o == nil then
			table.insert(bad, gui:GetFullName() .. "." .. table.concat(e.path, ".") .. " is missing")
		elseif not same((o :: any)[e.prop], e.want) then
			table.insert(bad, string.format("%s.%s = %s, expected %s", o:GetFullName(), e.prop, tostring((o :: any)[e.prop]), tostring(e.want)))
		end
	end
	return bad
end
local function setLayout(gui: Instance, list: { Exp })
	for _, e in list do
		if e.write then
			local o = resolve(gui, e.path)
			assert(o, gui:GetFullName() .. "." .. table.concat(e.path, ".") .. " is missing")
			;(o :: any)[e.prop] = e.want
		end
	end
end
local function faces(): { SurfaceGui }
	local list = {}
	for p = 1, 6 do
		local board = workspace.Map.Patches:FindFirstChild("Patch" .. p)
		board = board and board:FindFirstChild("Gate")
		board = board and board:FindFirstChild("RibbonRail")
		board = board and board:FindFirstChild("RailBoard")
		assert(board, "Patch" .. p .. ".Gate.RibbonRail.RailBoard is missing")
		for _, f in { "RailFront", "RailBack" } do
			local gui = board:FindFirstChild(f)
			assert(gui and gui:IsA("SurfaceGui"), board:GetFullName() .. "." .. f .. " is missing")
			table.insert(list, gui)
		end
	end
	return list
end
local function guard(what: string)
	assert(RunService:IsEdit() and not RunService:IsRunning(), what .. " refused: Studio is not in Edit")
	assert(ServerStorage:GetAttribute("DevPlayLock") == nil, what .. " refused: ServerStorage.DevPlayLock is set (" .. tostring(ServerStorage:GetAttribute("DevPlayLock")) .. ")")
end

-- the posts and where they stand, in canvas px (measured, see the header)
local POST_L, POST_R, PX_STUD = 25, 375, 50
local FRONT_STUDS, BACK_STUDS = 0.15, 0.35 -- a post stands 0.15 stud in front of the face and reaches 0.35 behind it
-- a viewer e studs sideways of the board's middle (positive: toward larger canvas x), D studs in front of the face:
-- occluder edges (where a front slab hides the face) and silhouette edges (front plus the inner side face seen through the board)
local function edges(e: number, D: number): (number, number, number, number)
	local inL, inR = (POST_L - CW / 2) / PX_STUD, (POST_R - CW / 2) / PX_STUD -- -3.5 and +3.5 studs
	local aL = POST_L + PX_STUD * math.max(0, inL - e) * FRONT_STUDS / (D - FRONT_STUDS)
	local aR = POST_R - PX_STUD * math.max(0, e - inR) * FRONT_STUDS / (D - FRONT_STUDS)
	local bL = math.max(aL, POST_L + PX_STUD * math.max(0, e - inL) * BACK_STUDS / (D + BACK_STUDS))
	local bR = math.min(aR, POST_R - PX_STUD * math.max(0, inR - e) * BACK_STUDS / (D + BACK_STUDS))
	return aL, aR, bL, bR
end
local A30, S30 = math.rad(30), math.sin(math.rad(30))
local VIEWS = { -- name, e (studs sideways), D (studs in front of the face)
	{ "head-on 12 studs", 0, 12 }, { "head-on 8.25 studs (255's frame)", 0, 8.25 },
	{ "+30 deg, 12 along the ray", 12 * S30, 12 * math.cos(A30) }, { "-30 deg, 12 along the ray", -12 * S30, 12 * math.cos(A30) },
	{ "+30 deg, 12 perpendicular", 12 * math.tan(A30), 12 }, { "-30 deg, 12 perpendicular", -12 * math.tan(A30), 12 },
}
-- the drawn art inside a square Fit-scaled image: the portraits' alpha boxes in 512 px (x0, x1, y0, y1)
local FLAG_INK = { 58 / 512, 454 / 512, 69 / 512, 464 / 512 } -- art/portraits/items/Pennant.png
local STAR_INK = { 38 / 512, 474 / 512, 48 / 512, 484 / 512 } -- PennantStar.png
local ROSETTE_INK = { 120 / 512, 392 / 512, 69 / 512, 464 / 512 } -- Rosette_*.png and Contest_1st/2nd/3rd.png

type Rect = { x0: number, x1: number, y0: number, y1: number }
type Item = { name: string, frame: Rect, ink: Rect? } -- ink is nil for a transparent container (a slot, a Pennant_ frame)
local function rectOf(o: GuiObject): Rect
	local p, s = o.AbsolutePosition, o.AbsoluteSize
	return { x0 = p.X, x1 = p.X + s.X, y0 = p.Y, y1 = p.Y + s.Y }
end
local function inkOf(o: GuiObject, box: { number }): Rect
	local r = rectOf(o)
	local w, h = r.x1 - r.x0, r.y1 - r.y0
	local side = math.min(w, h)
	local ix, iy = r.x0 + (w - side) / 2, r.y0 + (h - side) / 2
	return { x0 = ix + side * box[1], x1 = ix + side * box[2], y0 = iy + side * box[3], y1 = iy + side * box[4] }
end

local R = {}
function R.status(): string
	local newN, prevN, other = 0, 0, 0
	for _, gui in faces() do
		if #problems(gui, EXPECT_NEW) == 0 then
			newN += 1
		elseif #problems(gui, EXPECT_PREV) == 0 then
			prevN += 1
		else
			other += 1
		end
	end
	return string.format("rail258: %d faces re-laid by 258, %d as v2-d51-01 left them, %d in neither state", newN, prevN, other)
end
function R.apply(): string
	guard("apply")
	local list = faces()
	for _, gui in list do
		local bad = problems(gui, EXPECT_PREV)
		if #bad > 0 then -- the message is built only on a failure (bad[1] is nil on a match; assert would build it first)
			error(gui:GetFullName() .. " is not as v2-d51-01 left it: apply refused (" .. #bad .. " differences, first: " .. bad[1] .. ")")
		end
	end
	for _, gui in list do
		setLayout(gui, EXPECT_NEW)
	end
	return "applied. " .. R.status()
end
function R.undo(): string
	guard("undo")
	local list = faces()
	for _, gui in list do
		local bad = problems(gui, EXPECT_NEW)
		if #bad > 0 then
			error(gui:GetFullName() .. " is not as 258 laid it: undo refused (" .. #bad .. " differences, first: " .. bad[1] .. ")")
		end
	end
	for _, gui in list do
		setLayout(gui, EXPECT_PREV)
	end
	return "undone. " .. R.status()
end

-- Read-only: measures a face on a clone in CoreGui (nothing in the place changes; it yields three frames). Every slot, flag, star and
-- badge is shown on the clone, so it is the worst case; with layout = "new" or "prev" the clone is first set to that layout, so a layout
-- can be judged before it is applied. Returns the text report: rectangles, then each viewpoint's edges and the smallest clearances.
function R.measure(face: SurfaceGui, layout: string?, listAll: boolean?): string
	local old = CoreGui:FindFirstChild("ZZ_XD258Rig")
	if old then
		old:Destroy()
	end
	local root = Instance.new("ScreenGui")
	root.Name = "ZZ_XD258Rig"
	root.Parent = CoreGui
	local out: { string } = {}
	local ok, err = pcall(function()
		local clone = face:Clone()
		if layout == "new" then
			setLayout(clone, EXPECT_NEW)
		elseif layout == "prev" then
			setLayout(clone, EXPECT_PREV)
		end
		clone.Enabled = true
		clone.Adornee = face.Parent :: BasePart
		clone.Parent = root
		local items = clone.Items
		for _, n in { "Ribbon", "First", "Second", "Third" } do
			items[n].Visible = true
		end
		for _, n in { "First", "Second", "Third" } do
			items[n].CountLabel.Visible = true
			items[n].CountLabel.Text = "\u{00D7}99"
		end
		clone.Pennants.Visible = true
		for _, id in GAMES do
			local p = clone.Pennants["Pennant_" .. id]
			p.Flag.Visible = true
			for i = 1, 3 do
				p["Star" .. i].Visible = true
			end
		end
		for _ = 1, 3 do
			task.wait()
		end
		local list: { Item } = {}
		local function add(name: string, o: GuiObject, box: { number }?, container: boolean?)
			local r = rectOf(o)
			table.insert(list, { name = name, frame = r, ink = if container then nil elseif box then inkOf(o, box) else r })
		end
		for _, n in { "Ribbon", "First", "Second", "Third" } do
			local slot = items[n]
			add(n, slot, nil, true)
			add(n .. ".Hook", slot.Hook)
			add(n .. ".Picture", slot.Picture, ROSETTE_INK)
			if n ~= "Ribbon" then
				add(n .. ".CountLabel", slot.CountLabel)
			end
		end
		for _, id in GAMES do
			local p = clone.Pennants["Pennant_" .. id]
			add("Pennant_" .. id, p, nil, true)
			add("Pennant_" .. id .. ".Flag", p.Flag, FLAG_INK)
			add("Pennant_" .. id .. ".Hook", p.Hook)
			add("Pennant_" .. id .. ".Peg", p.Peg)
			for i = 1, 3 do
				add("Pennant_" .. id .. ".Star" .. i, p["Star" .. i], STAR_INK)
			end
		end
		add("Cord2", clone.Pennants.Cord2)
		local minY, maxY, minX, maxX = math.huge, -math.huge, math.huge, -math.huge
		for _, it in list do
			minY, maxY = math.min(minY, it.frame.y0), math.max(maxY, it.frame.y1)
			minX, maxX = math.min(minX, it.frame.x0), math.max(maxX, it.frame.x1)
		end
		local inkX0, inkX1, inkName0, inkName1 = math.huge, -math.huge, "", ""
		for _, it in list do
			local ink = it.ink
			if ink and ink.x0 < inkX0 then inkX0, inkName0 = ink.x0, it.name end
			if ink and ink.x1 > inkX1 then inkX1, inkName1 = ink.x1, it.name end
		end
		table.insert(out, string.format("layout %s | frames span x %.1f..%.1f, y %.1f..%.1f (canvas 0..%d, 0..%d) | ink spans x %.1f (%s) .. %.1f (%s)",
			layout or "live", minX, maxX, minY, maxY, CW, CH, inkX0, inkName0, inkX1, inkName1))
		if listAll then
			for _, it in list do
				local ink = it.ink
				table.insert(out, string.format("  %-26s frame x %6.1f..%6.1f y %5.1f..%5.1f | ink %s", it.name, it.frame.x0, it.frame.x1, it.frame.y0, it.frame.y1,
					if ink then string.format("x %6.1f..%6.1f", ink.x0, ink.x1) else "(container)"))
			end
		end
		local worstFrame, worstInk, worstFrameSil = math.huge, math.huge, math.huge
		for _, v in VIEWS do
			local aL, aR, bL, bR = edges(v[2], v[3])
			local fA, fAName, iB, iBName, fB, fBName = math.huge, "", math.huge, "", math.huge, ""
			for _, it in list do
				local c1, c2 = it.frame.x0 - aL, aR - it.frame.x1
				if math.min(c1, c2) < fA then fA, fAName = math.min(c1, c2), it.name end
				local ink = it.ink
				if ink then
					local d1, d2 = ink.x0 - bL, bR - ink.x1
					if math.min(d1, d2) < iB then iB, iBName = math.min(d1, d2), it.name end
				end
				local f1, f2 = it.frame.x0 - bL, bR - it.frame.x1
				if math.min(f1, f2) < fB then fB, fBName = math.min(f1, f2), it.name end
			end
			worstFrame, worstInk, worstFrameSil = math.min(worstFrame, fA), math.min(worstInk, iB), math.min(worstFrameSil, fB)
			table.insert(out, string.format("  %-34s occluder %.1f/%.1f silhouette %.1f/%.1f | frames vs occluder %.1f (%s) | ink vs silhouette %.1f (%s) | frames vs silhouette %.1f (%s)",
				v[1], aL, aR, bL, bR, fA, fAName, iB, iBName, fB, fBName))
		end
		table.insert(out, string.format("  WORST: frames vs occluder %.1f px, ink vs silhouette %.1f px, frames vs silhouette %.1f px (needs 6.0, 6.0, info)", worstFrame, worstInk, worstFrameSil))
	end)
	root:Destroy()
	if not ok then
		table.insert(out, "ERROR: " .. tostring(err))
	end
	return table.concat(out, "\n")
end
_G.XD258Rail = R
return "XD258Rail registered. " .. R.status()
