assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-07-board-back.luau (experience-designer, giant-pumpkin v2 drop 3, fixes from fresh eyes run 1 and blind play: W2, decision 53;
-- execute_luau, Edit, in the applied Drop 3 layout; refuses to run twice)
-- Workspace.Map.Hub.RecordsBoard.BoardFrame.BackFaceGui: the Records Board's back (the face that looks north, into Patch1 and Patch2) gets
-- a painted face of its own instead of "a plain brown wooden panel ... like the back of a sign" (blind play #6):
--   * the board's own planked wood (the front Board's gradient, #94613b -> #7c5030) with three plank seams and an ink painted edge,
--     brass nails in the corners (the front board's nails);
--   * one painted medallion: a fair-red roundel with an ink edge and a cream ring, holding the gold rosette (Rosette_Gold, the picture the
--     front board's title band and the Signpost's Board_Records show: gold on red, as on the front's title band), flanked by two small
--     Patch Pumpkins (the plain portrait the Signpost's Board_Patches shows): "the prize pumpkins' board", in pictures, with no words.
--     (A cream roundel was tried first: the pale rosette on cream did not read.)
-- Quiet by construction: LightInfluence 1, so the paint takes the same shade as the board's wood (this face looks away from the WSW sun);
-- nothing glows, nothing moves; the medallion sits in the upper half, above the patch fence line, and is 5.2 studs across on a 14 x 12 back.
-- Measured in the arrival phone frame (reports/v2/96-design-captures/01): the medallion's mean luminance 0.18 against the wood's 0.10
-- (contrast 1.5), plot 1's glow ring 0.59 against its soil's 0.14 (3.3), and about a third of the glow's area.
-- Swap rules: the RecordsBoard is a Drop 2 piece the swap moves, so the new SurfaceGui carries D3 = true at birth (undo stages it in
-- ServerStorage.Drop3Stage.New/Hub/RecordsBoard/BoardFrame, apply installs it). Its children carry no mark (they travel with it).
-- Canvas: the BoardFrame union's Right face (its RightVector is world -Z, checked below): 14 studs wide x 12 tall at 50 px a stud = 700 x 600.
-- The union's collision box is flat at z -47 over the whole face (raycast grid, 2026-10-14), so the GUI sits on its back plane.
local Layout = workspace.Map:GetAttribute("Layout")
assert(Layout == "Drop3", "the Drop 3 layout is not applied (Layout " .. tostring(Layout) .. ")")
local frame = workspace.Map.Hub.RecordsBoard.BoardFrame
assert(frame:IsA("BasePart"), "BoardFrame is not a part")
assert(frame:FindFirstChild("BackFaceGui") == nil, "BackFaceGui exists")
assert(frame.CFrame.RightVector:Dot(Vector3.new(0, 0, -1)) > 0.999, "BoardFrame's Right face does not look north")

local ROSETTE = "rbxassetid://88928224188100" -- art/portraits items/Rosette_Gold.png
local PUMPKIN = "rbxassetid://105287566497619" -- art/portraits crops/blend/patch_plain.png
local W, H = 700, 600
local INK, CREAM, RED, BRASS, SEAM = "#4a2e1a", "#f3e3c3", "#c8473a", "#c9a13b", "#6e4527"

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end
local function hex(h: string): Color3
	return Color3.fromHex(h)
end
local function rect(x: number, y: number, w: number, h: number): (UDim2, UDim2) -- canvas pixels as Scale (position, size)
	return UDim2.fromScale(x / W, y / H), UDim2.fromScale(w / W, h / H)
end
local function frameAt(name: string, x: number, y: number, w: number, h: number, color: string, transparency: number, z: number, parent: Instance): Frame
	local p, s = rect(x, y, w, h)
	return make("Frame", { Name = name, Position = p, Size = s, BackgroundColor3 = hex(color), BackgroundTransparency = transparency,
		BorderSizePixel = 0, ZIndex = z }, parent)
end
local function round(f: GuiObject, radius: UDim)
	make("UICorner", { Name = "Corner", CornerRadius = radius }, f)
end
local function stroke(f: GuiObject, color: string, thickness: number, transparency: number)
	make("UIStroke", { Name = "Stroke", Color = hex(color), Thickness = thickness, Transparency = transparency,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
end

local gui = make("SurfaceGui", { Name = "BackFaceGui", Face = Enum.NormalId.Right, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
	PixelsPerStud = 50, LightInfluence = 1, Brightness = 1, AlwaysOnTop = false, ZOffset = 0, ClipsDescendants = true, MaxDistance = 0,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ResetOnSpawn = false }, nil)
gui:SetAttribute("D3", true)

-- 1. the board's wood, its plank seams, the painted edge and the nails
local board = frameAt("Board", 0, 0, W, H, "#ffffff", 0, 1, gui)
make("UIGradient", { Name = "Gradient", Rotation = 90, Color = ColorSequence.new(hex("#94613b"), hex("#7c5030")) }, board)
for i, y in { 150, 300, 450 } do
	frameAt("Seam" .. i, 28, y - 2, W - 56, 4, SEAM, 0.25, 2, gui)
end
local edge = frameAt("Edge", 22, 22, W - 44, H - 44, INK, 1, 3, gui)
round(edge, UDim.new(0, 14))
stroke(edge, INK, 6, 0.05)
for i, c in { { 46, 46 }, { W - 46, 46 }, { 46, H - 46 }, { W - 46, H - 46 } } do
	local nail = frameAt("Nail" .. i, c[1] - 9, c[2] - 9, 18, 18, BRASS, 0, 4, gui)
	round(nail, UDim.new(0.5, 0))
	stroke(nail, INK, 1.5, 0)
end

-- 2. the medallion: centre (350, 230) = world y 8.4, 260 px (5.2 studs) across; its shadow; the cream ring; the rosette
local MX, MY, MD = 350, 230, 260
local shadow = frameAt("MedallionShadow", MX - MD / 2 + 6, MY - MD / 2 + 8, MD, MD, INK, 0.45, 5, gui)
round(shadow, UDim.new(0.5, 0))
local medallion = frameAt("Medallion", MX - MD / 2, MY - MD / 2, MD, MD, RED, 0, 6, gui)
round(medallion, UDim.new(0.5, 0))
stroke(medallion, INK, 5, 0)
local RD = MD - 34
local ring = frameAt("Ring", MX - RD / 2, MY - RD / 2, RD, RD, CREAM, 1, 7, gui)
round(ring, UDim.new(0.5, 0))
stroke(ring, CREAM, 6, 0.05)
local RS = 236
local p, s = rect(MX - RS / 2, MY - RS / 2 + 6, RS, RS)
make("ImageLabel", { Name = "Rosette", Image = ROSETTE, ScaleType = Enum.ScaleType.Fit, Position = p, Size = s, BackgroundTransparency = 1,
	BorderSizePixel = 0, ZIndex = 8 }, gui)

-- 3. a Patch Pumpkin either side of the medallion, on the same line (the prize pumpkins)
local PS = 128
for i, x in { 150, W - 150 } do
	p, s = rect(x - PS / 2, MY - PS / 2 + 30, PS, PS)
	make("ImageLabel", { Name = "Pumpkin" .. i, Image = PUMPKIN, ScaleType = Enum.ScaleType.Fit, Position = p, Size = s, BackgroundTransparency = 1,
		BorderSizePixel = 0, ZIndex = 8 }, gui)
end

gui.Parent = frame
task.wait()
local names = {}
for _, c in gui:GetChildren() do
	table.insert(names, c.Name)
end
return string.format("v2-d3-07-board-back: %s Face %s canvas %dx%d LightInfluence %.1f D3 %s; children: %s", gui:GetFullName(), gui.Face.Name,
	gui.AbsoluteSize.X, gui.AbsoluteSize.Y, gui.LightInfluence, tostring(gui:GetAttribute("D3")), table.concat(names, ", "))
