assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-r2-04-board-and-stall.luau  (experience-designer, giant-pumpkin v2 drop 1, build run 2) -- idempotent; execute_luau (Edit).
-- Workspace.Map.Hub.RecordsBoard.BoardFace.BoardGui (Title, Row1..Row3 kept; v1 TitleRule replaced by TitleBand/TitleShadow,
-- RosetteLeft/Right, RowStrip1..3) on 720 x 480 (12 x 8 studs at 60 pps), and Workspace.Map.Hub.SeedStall.StallSign.SignGui
-- (StallLabel kept; Band, BandShadow, SeedBagLeft/Right) on 600 x 150 (12 x 3 studs at 50 pps). Rows wrap to two lines.
local FONT = {
	LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular),
	NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy),
}
local INK, WOOD_T, WOOD_B, CREAM, PAPER = "#4a2e1a", "#94613b", "#7c5030", "#f3e3c3", "#fbf3df"
local LIGHT, RED, BRASS = "#fff3dc", "#c8473a", "#c9a13b"
local IMG = { SeedBag = "rbxassetid://113306955136442", RosetteGold = "rbxassetid://88928224188100" } -- Portraits.Items
local function F(name, rect, z, bg, bgT, o) return { cls = "Frame", name = name, rect = rect, z = z, bg = bg or "#ffffff", bgT = bgT or 0, o = o or {} } end
local function L(name, rect, z, text, font, size, color, o) return { cls = "TextLabel", name = name, rect = rect, z = z, text = text, font = font, size = size, color = color, o = o or {} } end
local function I(name, rect, z, img, o) return { cls = "ImageLabel", name = name, rect = rect, z = z, img = img, o = o or {} } end
local function make(e, parent: Instance, W: number, H: number): GuiObject
	local inst = Instance.new(e.cls) :: any
	inst.Name = e.name
	local r = e.rect
	inst.Position = UDim2.fromScale(r[1] / W, r[2] / H)
	inst.Size = UDim2.fromScale(r[3] / W, r[4] / H)
	inst.ZIndex = e.z
	inst.BorderSizePixel = 0
	local o = e.o
	if e.cls == "Frame" then
		inst.BackgroundColor3 = Color3.fromHex(e.bg)
		inst.BackgroundTransparency = e.bgT
	else
		inst.BackgroundTransparency = 1
	end
	if e.cls == "TextLabel" then
		inst.Text = e.text
		inst.FontFace = FONT[e.font]
		inst.TextSize = e.size
		inst.TextScaled = false
		inst.TextWrapped = o.wrap == true
		inst.TextColor3 = Color3.fromHex(e.color)
		inst.TextXAlignment = Enum.TextXAlignment[o.xa or "Center"]
		inst.TextYAlignment = Enum.TextYAlignment.Center
		inst.RichText = false
		if o.outline then
			local s = Instance.new("UIStroke")
			s.Name = "Outline"; s.Color = Color3.fromHex(o.outline[1]); s.Thickness = o.outline[2]
			s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual; s.LineJoinMode = Enum.LineJoinMode.Round
			s.Parent = inst
		end
	elseif e.cls == "ImageLabel" then
		inst.Image = e.img
		inst.ScaleType = Enum.ScaleType.Fit
	end
	if o.corner or o.round then
		local c = Instance.new("UICorner")
		c.Name = "Corner"
		c.CornerRadius = if o.round then UDim.new(0.5, 0) else UDim.new(0, o.corner)
		c.Parent = inst
	end
	if o.stroke then
		local s = Instance.new("UIStroke")
		s.Name = "Stroke"; s.Color = Color3.fromHex(o.stroke[1]); s.Thickness = o.stroke[2]
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.LineJoinMode = Enum.LineJoinMode.Round
		s.Parent = inst
	end
	if o.grad then
		local kp = {}
		for _, k in o.grad[2] do table.insert(kp, ColorSequenceKeypoint.new(k[1], Color3.fromHex(k[2]))) end
		local g = Instance.new("UIGradient")
		g.Name = "Gradient"; g.Rotation = o.grad[1]; g.Color = ColorSequence.new(kp)
		g.Parent = inst
	end
	inst.Parent = parent
	return inst
end
local function apply(gui: SurfaceGui, spec)
	for _, c in gui:GetChildren() do c:Destroy() end
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.LightInfluence = 0.2
	gui.Brightness = 1.05
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.AlwaysOnTop = false
	for _, e in spec.els do make(e, gui, spec.W, spec.H) end
end
local function nails(t, W, H, size, inset)
	for i, p in { { inset, inset }, { W - inset - size, inset }, { inset, H - inset - size }, { W - inset - size, H - inset - size } } do
		table.insert(t, F("Nail" .. i, { p[1], p[2], size, size }, 3, BRASS, 0, { round = true, stroke = { INK, 1.5 } }))
	end
end
local board = { W = 720, H = 480, els = { F("Board", { 0, 0, 720, 480 }, 1, "#ffffff", 0, { grad = { 90, { { 0, WOOD_T }, { 1, WOOD_B } } } }) } }
nails(board.els, 720, 480, 12, 3)
for _, e in {
	F("PanelShadow", { 18, 23, 684, 439 }, 3, INK, 0.45, { corner = 14 }),
	F("Panel", { 18, 18, 684, 439 }, 4, CREAM, 0, { corner = 14, stroke = { INK, 3 } }),
	F("TitleShadow", { 130, 38, 460, 80 }, 5, INK, 0, { corner = 10 }),
	F("TitleBand", { 130, 33, 460, 80 }, 6, RED, 0, { corner = 10, stroke = { INK, 3 } }),
	I("RosetteLeft", { 52, 26, 88, 100 }, 7, IMG.RosetteGold),
	I("RosetteRight", { 580, 26, 88, 100 }, 7, IMG.RosetteGold),
	L("Title", { 140, 33, 440, 80 }, 8, "Fair Records", "LG", 58, LIGHT, { outline = { INK, 3 } }),
} do table.insert(board.els, e) end
-- samples; GardenService writes Text.BoardRow ("%d. %s: %s lbs %s") or Text.BoardEmptyRow per rank
local rows = { "1. PumpkinPal: 3,120 lbs Golden Lumina", "2. HayRide42: 1,980 lbs Atlantic Giant", "Your giant could be here 🎃" }
for i, text in rows do
	local y = 136 + (i - 1) * 106
	table.insert(board.els, F("RowStrip" .. i, { 40, y, 640, 96 }, 5, PAPER, 0, { corner = 10, stroke = { "#c9b08a", 2 } }))
	table.insert(board.els, L("Row" .. i, { 58, y, 606, 96 }, 6, text, "NH", 40, INK, { xa = "Left", wrap = true }))
end
local stall = { W = 600, H = 150, els = { F("Board", { 0, 0, 600, 150 }, 1, "#ffffff", 0, { grad = { 90, { { 0, WOOD_T }, { 1, WOOD_B } } } }) } }
nails(stall.els, 600, 150, 10, 2)
for _, e in {
	F("BandShadow", { 12, 15, 576, 123 }, 3, INK, 0, { corner = 12 }),
	F("Band", { 12, 11, 576, 123 }, 4, RED, 0, { corner = 12, stroke = { INK, 3 } }),
	I("SeedBagLeft", { 22, 19, 104, 104 }, 5, IMG.SeedBag),
	I("SeedBagRight", { 474, 19, 104, 104 }, 5, IMG.SeedBag),
	L("StallLabel", { 128, 11, 344, 123 }, 6, "Seed Stall", "LG", 66, LIGHT, { outline = { INK, 4 } }),
} do table.insert(stall.els, e) end
apply(workspace.Map.Hub.RecordsBoard.BoardFace.BoardGui, board)
apply(workspace.Map.Hub.SeedStall.StallSign.SignGui, stall)
return "ok"
