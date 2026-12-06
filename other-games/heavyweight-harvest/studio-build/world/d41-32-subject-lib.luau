assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-32-subject-lib.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY; adds to _G.D41 from d41-30)
-- "The subject rule" of architecture-v2-drop4-1 World Layout, in report 140 2D's projection: a person must not cover the pumpkin, the ScaleDisplay or the ScalePlatform in the REAL weigh-in shot
-- for D 4, 8, 14 and 20 at 16:9 and 844 x 390 (WeighIn.beginFull: eye = WeighCameraMark.Position - LookVector x (CameraBaseStuds 0 + D x CameraPerDiameterStuds 0.5), aimed at the midpoint of
-- the pumpkin's centre on the platform top and the display, FieldOfView 70 = the vertical field, ScaleTo D / Visual.TemplateDiameterStuds 7).
--   D41.shot(D)                         the camera CFrame, and the three subject boxes (the pumpkin = Templates.Pumpkin's bounding box scaled; the display; the platform)
--   D41.personRects(x, z, floorY, D, aspect)   the person's 2 x 5.2 x 2 body as a screen rectangle { umin, umax, vmin, vmax } (u across, v up, both -1..1 at the frame's edges), and the subjects'
--   D41.subjectAt(x, z, floorY)         the overlaps of that body with the three subjects over the 8 shots: a list of "D20 16:9 pumpkin" strings, empty when it covers none
--   D41.legSubject(a, b)                the same along the straight leg a -> b every 1 stud, with the first offending point
-- A person behind the subject is still an overlap in this 2D test (report 140 measures rectangles, not what hides what).
local D41: any = (_G :: any).D41
assert(D41, "run d41-30-proof-lib first")
local map = workspace:WaitForChild("Map")
local TAN = math.tan(math.rad(35))
local ASPECTS = { { "16:9", 16 / 9 }, { "844x390", 844 / 390 } }
local DIAMETERS = { 4, 8, 14, 20 }
local TEMPLATE_D, BASE, PER_D = 7, 0, 0.5

local stage = map.Hub.WeighStage
local mark: BasePart = stage.WeighCameraMark
local platform: BasePart = stage.ScalePlatform
local display: BasePart = stage.ScaleDisplay
local tpl = game.ServerStorage.Templates.Pumpkin
local tcf, tsize = tpl:GetBoundingBox()
local toffset = tcf.Position - tpl:GetPivot().Position
local landing = platform.Position + Vector3.new(0, platform.Size.Y / 2, 0)

local function boxCorners(centre: Vector3, size: Vector3): { Vector3 }
	local t = {}
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				table.insert(t, centre + Vector3.new(sx * size.X / 2, sy * size.Y / 2, sz * size.Z / 2))
			end
		end
	end
	return t
end
local function partCorners(p: BasePart): { Vector3 }
	local t = {}
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				table.insert(t, (p.CFrame * CFrame.new(sx * p.Size.X / 2, sy * p.Size.Y / 2, sz * p.Size.Z / 2)).Position)
			end
		end
	end
	return t
end

function D41.shot(D: number): (CFrame, { [string]: { Vector3 } })
	local scale = D / TEMPLATE_D
	local centre = landing + Vector3.new(0, 5 / 2 * scale, 0) -- WeighIn.beginFull: Visual.BodyHeightStuds 5 / 2 x scale above the landing
	local focus = (centre + display.Position) / 2
	local eye = mark.Position - mark.CFrame.LookVector * (BASE + D * PER_D)
	local cam = CFrame.lookAt(eye, focus)
	local pumpkin = boxCorners(landing + toffset * scale, tsize * scale)
	return cam, { pumpkin = pumpkin, display = partCorners(display), platform = partCorners(platform) }
end

-- The box's screen rectangle. A box that crosses the camera's near plane (depth 0.05) is clipped there first: every edge with one end in front and one behind contributes the point where it meets
-- the plane, so a person standing beside the eye plane far to the side projects far out in u (not over the frame's middle). (A first version treated any such box as covering the frame.)
local EDGES = { { 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 }, { 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 }, { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 } } -- corner pairs differing in one sign (boxCorners / partCorners order)
local function rectOf(cam: CFrame, aspect: number, corners: { Vector3 }): { number }?
	local NEAR = 0.05
	local loc: { Vector3 } = {}
	for i, p in corners do
		loc[i] = cam:PointToObjectSpace(p)
	end
	local pts: { Vector3 } = {}
	for i, l in loc do
		if -l.Z > NEAR then
			table.insert(pts, l)
		end
	end
	if #pts == 0 then
		return nil
	end
	for _, e in EDGES do
		local a, b = loc[e[1]], loc[e[2]]
		local da, db = -a.Z, -b.Z
		if (da > NEAR) ~= (db > NEAR) then
			local t = (NEAR - da) / (db - da)
			table.insert(pts, a:Lerp(b, t))
		end
	end
	local umin, umax, vmin, vmax = math.huge, -math.huge, math.huge, -math.huge
	for _, l in pts do
		local d = -l.Z
		local u = (l.X / d) / (TAN * aspect)
		local v = (l.Y / d) / TAN
		umin, umax = math.min(umin, u), math.max(umax, u)
		vmin, vmax = math.min(vmin, v), math.max(vmax, v)
	end
	return { umin, umax, vmin, vmax }
end
local function overlaps(a: { number }, b: { number }): boolean
	-- both clipped to the frame first
	local au0, au1, av0, av1 = math.max(a[1], -1), math.min(a[2], 1), math.max(a[3], -1), math.min(a[4], 1)
	local bu0, bu1, bv0, bv1 = math.max(b[1], -1), math.min(b[2], 1), math.max(b[3], -1), math.min(b[4], 1)
	if au0 >= au1 or av0 >= av1 or bu0 >= bu1 or bv0 >= bv1 then
		return false
	end
	return au0 < bu1 and au1 > bu0 and av0 < bv1 and av1 > bv0
end

local shots: { [number]: { cam: CFrame, rects: { [string]: { { number } } } } } = {}
local function ensureShots()
	for _, D in DIAMETERS do
		local cam, subjects = D41.shot(D)
		local per = {}
		for i, asp in ASPECTS do
			local r = {}
			for name, corners in subjects do
				r[name] = rectOf(cam, asp[2], corners)
			end
			per[i] = r
		end
		shots[D] = { cam = cam, rects = per }
	end
end
ensureShots()

function D41.personRects(x: number, z: number, floorY: number, D: number, aspect: number): { number }?
	return rectOf(shots[D].cam, aspect, boxCorners(Vector3.new(x, floorY + 2.6, z), Vector3.new(2, 5.2, 2)))
end
function D41.subjectAt(x: number, z: number, floorY: number): { string }
	local hits = {}
	for _, D in DIAMETERS do
		local s = shots[D]
		for i, asp in ASPECTS do
			local body = rectOf(s.cam, asp[2], boxCorners(Vector3.new(x, floorY + 2.6, z), Vector3.new(2, 5.2, 2)))
			if body then
				for name, r in s.rects[i] do
					if r and overlaps(body, r) then
						table.insert(hits, `D{D} {asp[1]} {name}`)
					end
				end
			end
		end
	end
	return hits
end
function D41.legSubject(a: Vector3, b: Vector3): (boolean, string)
	local len = Vector3.new(b.X - a.X, 0, b.Z - a.Z).Magnitude
	local n = math.max(1, math.ceil(len))
	for i = 0, n do
		local p = a:Lerp(b, i / n)
		local h = D41.subjectAt(p.X, p.Z, p.Y)
		if #h > 0 then
			return false, string.format("at (%.1f, %.1f) %s", p.X, p.Z, table.concat(h, ", "):sub(1, 90))
		end
	end
	return true, ""
end
function D41.rectText(x: number, z: number, floorY: number, D: number, aspect: number): string
	local r = D41.personRects(x, z, floorY, D, aspect)
	if not r then
		return "behind the camera"
	end
	return string.format("u %.2f..%.2f v %.2f..%.2f", r[1], r[2], r[3], r[4])
end

-- self-test against report 140 2D: C5..C8 at u +0.44..+0.67 (16:9; +0.36..+0.55 at 844 x 390), v -0.61..-0.21; C9 and C10 at u -0.87..-0.46, v -0.62..-0.28; the D 20 pumpkin u -0.30..+0.30, v -0.64..+0.32
local out = {}
local s20 = shots[20]
local p = s20.rects[1].pumpkin
table.insert(out, string.format("D20 16:9 pumpkin u %.2f..%.2f v %.2f..%.2f (report 140: u -0.30..0.30, v -0.64..0.32); display u %.2f..%.2f v %.2f..%.2f; platform u %.2f..%.2f v %.2f..%.2f", p[1], p[2], p[3], p[4], s20.rects[1].display[1], s20.rects[1].display[2], s20.rects[1].display[3], s20.rects[1].display[4], s20.rects[1].platform[1], s20.rects[1].platform[2], s20.rects[1].platform[3], s20.rects[1].platform[4]))
for _, c in { { "C5", 46.5, 22 }, { "C8", 58, 32.5 }, { "C9", 46, -29.5 }, { "C10", 50, -30 }, { "C2", 26, -9 }, { "C1", 23, -5.5 }, { "C3", 29.5, 10 } } do
	table.insert(out, string.format("%s D20 16:9: %s | D14: %s | D8 844x390: %s | overlaps: [%s]", c[1], D41.rectText(c[2], c[3], 1, 20, 16 / 9), D41.rectText(c[2], c[3], 1, 14, 16 / 9), D41.rectText(c[2], c[3], 1, 8, 844 / 390), table.concat(D41.subjectAt(c[2], c[3], 1), ", ")))
end
table.insert(out, `pumpkin template bbox at scale 1: size {tsize.X}, {tsize.Y}, {tsize.Z}; offset from pivot {toffset.X}, {toffset.Y}, {toffset.Z}; landing {landing.X}, {landing.Y}, {landing.Z}`)
return "subject lib loaded: shot, personRects, subjectAt, legSubject, rectText\n" .. table.concat(out, "\n")
