assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-31-lanternfaces.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit via execute_luau; needs d4-10-lib)
-- S1, the lantern faces: ServerStorage.Templates.LanternFaces.Face_<id> for smile, wink, stars, kitty, wow and sleepy. Each is ONE all-Neon UnionOperation (#ffd35c) with the Pumpkin
-- template's Face size (4 x 2.5 x 1.5) and pose (CFrame (0, 2.75, -2.75), the front looks -Z), so SeasonService swaps it for a Prize model's Face by cloning the template and giving it
-- the old Face's CFrame (PumpkinLook paints every part named "Face": swap it in after painting, or the face turns body-coloured and SmoothPlastic). Anchored, CanCollide / CanQuery /
-- CanTouch false, like the template's Face. Created in place under Templates (not staged: they are resources, not world). Friendly designs only: eyes, cheeks of light and a smile or a
-- small "o"; no teeth, nothing angry or scary.
-- The grid is 8 x 5 cells of 0.5 studs across the face. Column 0 is the viewer's left (the pumpkin looks -Z, so the viewer's left is world +X); row 0 is the top. Every design reaches all four
-- edges of the 4 x 2.5 envelope, so the union's size equals the template Face's.
local B = _G.D4B
assert(B, "load d4-10-lib first")
local C = B.C
local SS = game:GetService("ServerStorage")
local tpl = SS.Templates.Pumpkin.Face
local out = {}
local DESIGNS = {
	smile = { ".X....X.", ".X....X.", "........", "X......X", ".XXXXXX." },
	wink = { ".XX...X.", "......X.", "........", "X......X", ".XXXXXX." },
	stars = { ".X....X.", "XXX..XXX", ".X....X.", "..X..X..", "...XX..." },
	-- first drafts of kitty (ears stepping straight down into the eyes) and sleepy (flat bars at the top edge) read as angry brows in the 2026-10-15 face chart; these are the second drafts:
	-- the kitty's ears stand apart from the eyes (a gap row), the sleepy eyes are two closed "u" arcs
	kitty = { "X......X", "XX....XX", "........", ".X.XX.X.", "..X..X.." },
	wow = { "XX....XX", "XX....XX", "........", "...XX...", "...XX..." },
	sleepy = { "X.X..X.X", ".X....X.", "........", "........", "...XX..." },
}
local ORDER = { "smile", "wink", "stars", "kitty", "wow", "sleepy" }

local templates = SS.Templates
local old = templates:FindFirstChild("LanternFaces")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "LanternFaces"
B.finish(folder)
folder.Parent = templates

local zFront, zBack = -3.5, -2.0 -- the template Face spans z -3.5..-2.0 (centre -2.75, depth 1.5)
for _, id in ORDER do
	local rows = DESIGNS[id]
	local boxes = {}
	for r, line in rows do
		local i = 1
		while i <= #line do
			if string.sub(line, i, i) == "X" then
				local j = i
				while j < #line and string.sub(line, j + 1, j + 1) == "X" do
					j += 1
				end
				-- cells i-1 .. j-1 (columns from the viewer's left, which is +X): x from 2 - 0.5 * j to 2 - 0.5 * (i - 1)
				local x1, x0 = 2 - 0.5 * (i - 1), 2 - 0.5 * j
				local yTop = 4.0 - 0.5 * (r - 1)
				B.box(boxes, C.FACE, x0, yTop - 0.5, zFront, x1, yTop, zBack)
				i = j + 1
			else
				i += 1
			end
		end
	end
	local u = B.fuse(folder, "Face_" .. id, CFrame.identity, boxes, { material = Enum.Material.Neon, cc = false, cq = false, ct = false, shadow = tpl.CastShadow })
	local same = (u.Size - tpl.Size).Magnitude < 0.001 and (u.CFrame.Position - tpl.CFrame.Position).Magnitude < 0.001
	u.Color = B.hex(C.FACE)
	table.insert(out, string.format("Face_%s (%d boxes): %s; equals the template Face's size and pose: %s", id, #boxes, B.describe(u), tostring(same)))
end
table.insert(out, string.format("template Face: size %s, CFrame position %s, rotation identity %s, Anchored %s, CastShadow %s", tostring(tpl.Size), tostring(tpl.Position), tostring(tpl.CFrame.Rotation == CFrame.identity), tostring(tpl.Anchored), tostring(tpl.CastShadow)))
return table.concat(out, "\n")
