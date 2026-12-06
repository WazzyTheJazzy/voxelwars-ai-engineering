assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-21-beds.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit via execute_luau; needs d4-10-lib and d4-20-core)
-- Stages FestivalField.PrizeBeds.Bed<FROM>..Bed<TO> (run as FROM, TO = 1, 2 and then 3, 6: a bed takes 0.1-0.8 s, a chunk stays far under 8 s). Each bed is a Model (tag PrizeBed as SwapTags, BedIndex k, OwnerUserId 0,
-- explicit pivot at the soil's base centre) holding four parts:
--   Soil        union 24 x 1 x 24, top y 1: tilled soil in 2-stud furrows (#5b3a24 / #66402a) inside a 1-stud straw rim (#d9b95f); CanCollide, Box
--   BedFence    union 24 x 1.5 x 24 standing on the rim: 1 x 1.5 x 1 posts every 4 studs, one 0.5 x 0.5 rail at y 1.5..2; a 6-stud gap centred on the walk side; Precise
--               (Box would seal the gap; the giant, 20 studs at most, keeps 1 stud inside the fence)
--   BedSign     union 6 x 3 x 0.4 at (bx - 8, 1.5, bz -+ 13), stakes in the ground: a wood frame round a cream face (5 x 1.5, y 1.0..2.5 above the sign's foot) for
--               SignGui.{OwnerLabel, DaysLabel}; the Front face looks at the walk; CanCollide, Box (the Trail bends round it, decision 11)
--   TendAnchor  Part 2 x 2 x 1 at (bx, 2.5, bz -+ 13), Transparency 1, CanCollide/CanQuery/CanTouch false (a PromptAnchor like the patches'), holding TendPrompt
--               (ProximityPrompt: ActionText "Tend", Style Custom, E / ButtonX, MaxActivationDistance 12, Enabled false, RequiresLineOfSight false, OnePerButton)
-- Bed centres: Bed1 (116, -129), Bed2 (146, -129), Bed3 (176, -129) [south row, z -141..-117, walk side -Z]; Bed4..6 at z -165 [north row, z -177..-153, walk side +Z].
local FROM, TO = 1, 2
local B = _G.D4B
assert(B, "load d4-10-lib first")
local C = B.C
local V3 = Vector3.new
local ff = B.proxy("FestivalField")
local beds = ff:FindFirstChild("PrizeBeds") or B.unitFolder(ff, "PrizeBeds")
local CENTRES = { { 116, -129 }, { 146, -129 }, { 176, -129 }, { 116, -165 }, { 146, -165 }, { 176, -165 } }
local FURROW_B = "#66402a"
local out = {}

local function buildBed(k: number)
	local bx, bz = CENTRES[k][1], CENTRES[k][2]
	local w = if k <= 3 then -1 else 1 -- the walk side: -Z for the south row, +Z for the north row
	local zA = bz + w * 13 -- the strip between the straw rim and the walk: anchor and sign
	local t0 = os.clock()
	local bed = B.model(beds, "Bed" .. k, CFrame.new(bx, 0, bz), { tags = { "PrizeBed" }, attrs = { BedIndex = k, OwnerUserId = 0 } })

	-- Soil
	local soil = {}
	for i = 0, 10 do
		B.box(soil, if i % 2 == 0 then C.SOIL else FURROW_B, bx - 11 + 2 * i, 0, bz - 11, bx - 9 + 2 * i, 1, bz + 11)
	end
	B.box(soil, C.STRAW, bx - 12, 0, bz - 12, bx - 11, 1, bz + 12)
	B.box(soil, C.STRAW, bx + 11, 0, bz - 12, bx + 12, 1, bz + 12)
	B.box(soil, C.STRAW, bx - 11, 0, bz - 12, bx + 11, 1, bz - 11)
	B.box(soil, C.STRAW, bx - 11, 0, bz + 11, bx + 11, 1, bz + 12)
	local soilU = B.fuse(bed, "Soil", CFrame.identity, soil, { cc = true })

	-- BedFence: posts on the rim, a rail between them
	local fence = {}
	local function post(cx: number, cz: number)
		B.box(fence, C.WOOD, cx - 0.5, 1, cz - 0.5, cx + 0.5, 2.5, cz + 0.5)
	end
	local walkZ, farZ = bz + w * 11.5, bz - w * 11.5 -- the post lines of the walk side and the far side (centres of the rim cells)
	for _, off in { -11.5, -7.5, -3.5, 3.5, 7.5, 11.5 } do
		post(bx + off, walkZ)
	end
	for _, off in { -11.5, -7.5, -3.5, 0, 3.5, 7.5, 11.5 } do
		post(bx + off, farZ)
	end
	for _, off in { -7.5, -3.5, 0, 3.5, 7.5 } do
		post(bx - 11.5, bz + off)
		post(bx + 11.5, bz + off)
	end
	local function railZ(x0: number, x1: number, zc: number)
		B.box(fence, C.DARK, x0, 1.5, zc - 0.25, x1, 2, zc + 0.25)
	end
	railZ(bx - 11.5, bx - 3.5, walkZ) -- the walk side stops 3 studs either side of the centre
	railZ(bx + 3.5, bx + 11.5, walkZ)
	railZ(bx - 11.5, bx + 11.5, farZ)
	B.box(fence, C.DARK, bx - 11.75, 1.5, bz - 11.5, bx - 11.25, 2, bz + 11.5)
	B.box(fence, C.DARK, bx + 11.25, 1.5, bz - 11.5, bx + 11.75, 2, bz + 11.5)
	local fenceU = B.fuse(bed, "BedFence", CFrame.identity, fence, { collision = Enum.CollisionFidelity.PreciseConvexDecomposition, cc = true })

	-- BedSign: built in its own frame (x right when facing the sign, y up, z back), centre (bx - 8, 1.5, zA), Front face toward the walk
	local sign = {}
	B.box(sign, C.WOOD, -3, 1.0, -0.2, 3, 1.5, 0.2)
	B.box(sign, C.WOOD, -3, -1.0, -0.2, 3, -0.5, 0.2)
	B.box(sign, C.WOOD, -3, -0.5, -0.2, -2.5, 1.0, 0.2)
	B.box(sign, C.WOOD, 2.5, -0.5, -0.2, 3, 1.0, 0.2)
	B.box(sign, C.CREAM, -2.5, -0.5, -0.2, 2.5, 1.0, 0.2)
	B.box(sign, C.DARK, -2.25, -1.5, -0.2, -1.75, -1.0, 0.2)
	B.box(sign, C.DARK, 1.75, -1.5, -0.2, 2.25, -1.0, 0.2)
	local yaw = if w < 0 then 0 else math.rad(180)
	local signU = B.fuse(bed, "BedSign", CFrame.new(bx - 8, 1.5, zA) * CFrame.Angles(0, yaw, 0), sign, { cc = true })

	-- TendAnchor and TendPrompt
	local anchor = B.part(bed, "TendAnchor", V3(2, 2, 1), CFrame.new(bx, 2.5, zA), C.WOOD, { transparency = 1, cc = false, cq = false, ct = false, shadow = false })
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TendPrompt"
	prompt.ActionText = "Tend"
	prompt.ObjectText = ""
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.RequiresLineOfSight = false
	prompt.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
	prompt.ClickablePrompt = true
	prompt.UIOffset = Vector2.new(0, 0)
	prompt.Enabled = false
	prompt.Parent = anchor

	table.insert(out, string.format("Bed%d (%d, %d) %.2fs: %s | %s | %s | %s | BedSign front looks %s", k, bx, bz, os.clock() - t0, B.describe(soilU), B.describe(fenceU), B.describe(signU), B.describe(anchor), tostring(signU.CFrame.LookVector)))
end

for k = FROM, TO do
	buildBed(k)
end
return table.concat(out, "\n")
