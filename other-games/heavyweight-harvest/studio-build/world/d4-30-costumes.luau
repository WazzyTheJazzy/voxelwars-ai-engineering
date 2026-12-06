assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-30-costumes.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit via execute_luau; needs d4-10-lib)
-- S2, the one-for-one Halloween costume swap. Stages (ServerStorage.Drop4Stage.New/Hub, D4 = true, ShowWhen "Halloween", no tag):
--   Hub/People/<NPC>/CostumeHat   an Accessory (AccessoryType Hat) like the NPCs' own hats: Handle = ONE UnionOperation (0.5-stud boxes, SmoothPlastic, per-box colours; Anchored
--                                 false, CanCollide false, CanQuery true, CanTouch false, Massless), a HatAttachment placed so it coincides with the Head's HatAttachment, and an
--                                 AccessoryRigidConstraint (Attachment0 = Handle.HatAttachment, Attachment1 = <NPC>.Head.HatAttachment) welding it to the head, exactly as the
--                                 existing hats are built. The Handle already stands on the head in world space, so a re-parent moves nothing.
--   Hub/Decor/ScarecrowCostume    ONE UnionOperation at the Scarecrow's own pose (origin (-58, 1, -11), faces +X): the same scarecrow (d3 03c box list) in a starry purple hat and an
--                                 orange scarf. CanCollide false, CanQuery true, CanTouch false, like the Scarecrow.
-- Designs (friendly, nothing scary): Host starry purple hat, Keeper scarecrow straw hat, Fairgoer1 orange cat ears, Fairgoer2 pumpkin hat, Fairgoer3 starry orange hat, Fairgoer4 purple cat ears.
-- Coordinates of a hat are relative to the Head's HatAttachment (x right, y up, z back; the face looks -Z); the head's top is y 0.
local B = _G.D4B
assert(B, "load d4-10-lib first")
local C = B.C
local V3 = Vector3.new
local out = {}
local PINK = "#f2b58f"

local function starry(l: { any }, col: string)
	B.box(l, col, -1.5, -0.3, -1.5, 1.5, 0.2, 1.5) -- brim
	B.box(l, col, -1, 0.2, -1, 1, 0.7, 1)
	B.box(l, col, -0.75, 0.7, -0.75, 0.75, 1.2, 0.75)
	B.box(l, col, -0.5, 1.2, -0.5, 0.5, 1.7, 0.5)
	B.box(l, col, -0.25, 1.7, -0.25, 0.25, 2.2, 0.25)
	B.box(l, col, 0.25, 1.9, -0.25, 0.75, 2.4, 0.25) -- the tip flops over to one side
	B.box(l, C.GOLD, -1.1, 0.2, -1.1, 1.1, 0.45, 1.1) -- band
	B.box(l, C.GOLD, -0.25, 0.7, -1, 0.25, 1.2, -0.75) -- stars: a dot on the front, one on each side
	B.box(l, C.GOLD, -1.25, 0.3, -0.25, -1, 0.8, 0.25)
	B.box(l, C.GOLD, 1, 0.3, -0.25, 1.25, 0.8, 0.25)
	B.box(l, C.GOLD, -0.25, 1.2, -0.75, 0.25, 1.7, -0.5)
end
local function scarecrow(l: { any })
	B.box(l, C.HAY, -1.75, -0.3, -1.75, 1.75, 0.2, 1.75) -- floppy straw brim
	B.box(l, C.HAY, -1, 0.2, -1, 1, 1.2, 1)
	B.box(l, C.HAY, -0.75, 1.2, -0.75, 0.75, 1.5, 0.75)
	B.box(l, C.RED, -1.1, 0.2, -1.1, 1.1, 0.5, 1.1) -- band
	B.box(l, C.CREAM, -0.4, 0.65, -1.15, 0.4, 1.1, -1) -- a patch with stitches
	B.box(l, C.DARK, -0.4, 0.8, -1.2, 0.4, 0.9, -1.15)
	B.box(l, C.DARK, -0.05, 0.65, -1.2, 0.05, 1.1, -1.15)
	for _, w in { { -2.25, -0.25, -1.75, 0.25 }, { 1.75, 0.5, 2.25, 1 }, { -0.75, -2.25, -0.25, -1.75 }, { 0.25, 1.75, 0.75, 2.25 } } do -- straw wisps poking out of the brim
		B.box(l, C.HAYD, w[1], -0.1, w[2], w[3], 0.15, w[4])
	end
end
local function ears(l: { any }, col: string)
	B.box(l, col, -0.8, -0.3, -0.8, 0.8, 0.1, -0.6) -- the headband: a ring round the crown of the head
	B.box(l, col, -0.8, -0.3, 0.6, 0.8, 0.1, 0.8)
	B.box(l, col, -0.8, -0.3, -0.6, -0.6, 0.1, 0.6)
	B.box(l, col, 0.6, -0.3, -0.6, 0.8, 0.1, 0.6)
	for _, s in { -1, 1 } do -- an ear on each side: three steps up
		local x0 = if s < 0 then -1.25 else 0.25
		B.box(l, col, x0, 0.1, -0.25, x0 + 1, 0.6, 0.25)
		B.box(l, col, x0 + 0.25, 0.6, -0.25, x0 + 0.75, 1.1, 0.25)
		B.box(l, col, x0 + 0.375, 1.1, -0.25, x0 + 0.625, 1.35, 0.25)
		B.box(l, PINK, x0 + 0.25, 0.1, -0.35, x0 + 0.75, 0.6, -0.25) -- the inner ear
		B.box(l, PINK, x0 + 0.375, 0.6, -0.35, x0 + 0.625, 0.9, -0.25)
	end
end
local function pumpkinHat(l: { any })
	B.box(l, C.RIBS, -0.9, -0.3, -0.9, 0.9, 0.2, 0.9)
	B.box(l, C.PUMPKIN, -1.1, 0.2, -1.1, 1.1, 1.2, 1.1)
	B.box(l, C.RIBS, -0.9, 1.2, -0.9, 0.9, 1.7, 0.9)
	B.box(l, C.STEM, -0.25, 1.7, -0.25, 0.25, 2.2, 0.25)
	B.box(l, C.LEAF, 0.25, 1.7, -0.25, 0.75, 1.95, 0.25)
	B.box(l, C.RIBS, -0.6, 0.2, -1.2, -0.45, 1.2, -1.1) -- two ribs, 0.1 proud
	B.box(l, C.RIBS, 0.45, 0.2, -1.2, 0.6, 1.2, -1.1)
	B.box(l, C.FACE, -0.45, 0.85, -1.2, -0.15, 1.1, -1.1) -- a friendly face in pale yellow
	B.box(l, C.FACE, 0.15, 0.85, -1.2, 0.45, 1.1, -1.1)
	B.box(l, C.FACE, -0.4, 0.4, -1.2, 0.4, 0.55, -1.1)
	B.box(l, C.FACE, -0.55, 0.55, -1.2, -0.4, 0.7, -1.1)
	B.box(l, C.FACE, 0.4, 0.55, -1.2, 0.55, 0.7, -1.1)
end
local DESIGNS = {
	{ "Host", function(l) starry(l, C.PURPLE) end, "starry purple" },
	{ "Keeper", scarecrow, "scarecrow straw" },
	{ "Fairgoer1", function(l) ears(l, C.ORANGE) end, "orange cat ears" },
	{ "Fairgoer2", pumpkinHat, "pumpkin" },
	{ "Fairgoer3", function(l) starry(l, C.ORANGE) end, "starry orange" },
	{ "Fairgoer4", function(l) ears(l, C.PURPLE) end, "purple cat ears" },
}

local hub = B.map.Hub
for _, d in DESIGNS do
	local npc = hub.People[d[1]]
	local head = npc.Head
	local headAtt = head.HatAttachment
	local attWorld = head.CFrame * headAtt.CFrame
	local frame = CFrame.new(attWorld.Position) * attWorld.Rotation
	local home = B.proxy("Hub/People/" .. d[1])
	local old = home:FindFirstChild("CostumeHat")
	if old then
		old:Destroy()
	end
	local acc = Instance.new("Accessory")
	acc.Name = "CostumeHat"
	acc.AccessoryType = Enum.AccessoryType.Hat
	B.finish(acc, { showWhen = "Halloween" })
	local boxes = {}
	d[2](boxes)
	local handle = B.fuse(acc, "Handle", frame, boxes, { cc = false, cq = true, ct = false })
	handle.Anchored = false
	handle.Massless = true
	local att = Instance.new("Attachment")
	att.Name = "HatAttachment"
	att.CFrame = handle.CFrame:ToObjectSpace(attWorld)
	att.Parent = handle
	local rc = Instance.new("RigidConstraint")
	rc.Name = "AccessoryRigidConstraint"
	rc.Attachment0 = att
	rc.Attachment1 = headAtt
	rc.Parent = handle
	acc.Parent = home
	local drift = (att.WorldCFrame.Position - attWorld.Position).Magnitude
	table.insert(out, string.format("%s.CostumeHat (%s, %d boxes): %s; attachment drift %.5f, handle yaw %.2f vs head yaw %.2f", d[1], d[3], #boxes, B.describe(handle), drift, math.deg(select(2, handle.CFrame:ToOrientation())), math.deg(select(2, head.CFrame:ToOrientation()))))
end

-- ScarecrowCostume: the Hub scarecrow's own boxes (03c-hub-decor) with a new hat and a scarf; origin (-58, 1, -11), faces +X
do
	local W, D, Cr, R, H = "#8a5a35", "#6e4527", C.CREAM, C.RED, C.HAY
	local l = {}
	B.box(l, D, -0.75, 0, -0.75, 0.75, 0.5, 0.75) -- foot
	B.box(l, W, -0.25, 0.5, -0.25, 0.25, 3.5, 0.25) -- pole
	B.box(l, H, -0.75, 1.75, -0.75, 0.75, 2, 0.75) -- straw skirt
	B.box(l, R, -0.5, 2, -0.75, 0.5, 4, 0.75) -- shirt
	B.box(l, Cr, 0.5, 2.75, -0.25, 0.75, 3.25, 0.25) -- shirt patch
	B.box(l, W, -0.25, 3.25, -1.25, 0.25, 3.75, 1.25) -- crossbar
	B.box(l, R, -0.5, 3, -1.25, 0.5, 4, -0.75) -- sleeves
	B.box(l, R, -0.5, 3, 0.75, 0.5, 4, 1.25)
	B.box(l, H, -0.25, 3, 1.25, 0.25, 4, 1.5) -- straw hands
	B.box(l, H, -0.25, 3, -1.5, 0.25, 4, -1.25)
	B.box(l, Cr, -0.5, 4, -0.5, 0.5, 5, 0.5) -- head
	B.box(l, D, 0.5, 4.625, -0.375, 0.75, 4.875, -0.125) -- eyes
	B.box(l, D, 0.5, 4.625, 0.125, 0.75, 4.875, 0.375)
	B.box(l, D, 0.5, 4.125, -0.25, 0.75, 4.25, 0.25) -- friendly smile: bar + two raised tips
	B.box(l, D, 0.5, 4.25, -0.5, 0.75, 4.5, -0.25)
	B.box(l, D, 0.5, 4.25, 0.25, 0.75, 4.5, 0.5)
	-- the costume: an orange scarf with one tail, and a starry purple hat
	B.box(l, C.ORANGE, -0.625, 3.75, -0.625, 0.625, 4.1, 0.625)
	B.box(l, C.ORANGE, 0.5, 2.6, 0.125, 0.75, 3.75, 0.5)
	B.box(l, C.PURPLE, -1.25, 5, -1.25, 1.25, 5.25, 1.25)
	B.box(l, C.PURPLE, -0.75, 5.25, -0.75, 0.75, 5.75, 0.75)
	B.box(l, C.PURPLE, -0.5, 5.75, -0.5, 0.5, 6.25, 0.5)
	B.box(l, C.PURPLE, -0.25, 6.25, -0.25, 0.25, 6.75, 0.25)
	B.box(l, C.GOLD, -0.85, 5.25, -0.85, 0.85, 5.5, 0.85) -- band
	B.box(l, C.GOLD, 0.75, 5.4, -0.125, 1, 5.65, 0.125) -- stars (front is +X)
	B.box(l, C.GOLD, 0.5, 5.75, -0.125, 0.75, 6, 0.125)
	B.box(l, C.GOLD, -0.125, 5.4, 0.75, 0.125, 5.65, 1)
	local dst = B.proxy("Hub/Decor")
	local u = B.fuse(dst, "ScarecrowCostume", CFrame.new(-58, 1, -11), l, { cc = false, cq = true, ct = false, showWhen = "Halloween" })
	local real = hub.Decor.Scarecrow
	table.insert(out, string.format("ScarecrowCostume (%d boxes): %s | the Scarecrow: %s", #l, B.describe(u), B.describe(real)))
end
return table.concat(out, "\n")
