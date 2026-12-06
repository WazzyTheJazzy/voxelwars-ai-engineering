assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-r2-03-scale-display.luau  (experience-designer, giant-pumpkin v2 drop 1, build run 2) -- idempotent; execute_luau (Edit).
-- Workspace.Map.Hub.WeighStage.ScaleDisplay.DisplayGui (NameLabel, KindLabel added, WeightLabel; decorative Board, Trim) and
-- ReplicatedStorage.Assets.Ui.ScaleCount (the owner's count-up overlay) get ONE layout, so the overlay hands over seamlessly at 3.0 s.
-- PixelsPerStud 64 -> 50 (canvas 700 x 300 on the 14 x 6 display): TextSize caps at 100, so the lower pps makes the weight 2 studs
-- tall instead of 1.56. KindLabel wraps to two lines (the idle line "<name> · <kind>"). ScaleCount keeps Face Front and ZOffset 1.
local FONT = {
	LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular),
	NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy),
}
local INK, DARK, LIGHT, SOFT, COIN, BRASS = "#4a2e1a", "#6e4527", "#fff3dc", "#ffe7b5", "#ffd35c", "#c9a13b"
local function F(name, rect, z, bg, bgT, o) return { cls = "Frame", name = name, rect = rect, z = z, bg = bg or "#ffffff", bgT = bgT or 0, o = o or {} } end
local function L(name, rect, z, text, font, size, color, o) return { cls = "TextLabel", name = name, rect = rect, z = z, text = text, font = font, size = size, color = color, o = o or {} } end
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
		inst.TextXAlignment = Enum.TextXAlignment.Center
		inst.TextYAlignment = Enum.TextYAlignment.Center
		inst.RichText = false
		if o.outline then
			local s = Instance.new("UIStroke")
			s.Name = "Outline"; s.Color = Color3.fromHex(o.outline[1]); s.Thickness = o.outline[2]
			s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual; s.LineJoinMode = Enum.LineJoinMode.Round
			s.Parent = inst
		end
	end
	if o.corner then
		local c = Instance.new("UICorner")
		c.Name = "Corner"; c.CornerRadius = UDim.new(0, o.corner)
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
local function displaySpec(nameText: string, kindText: string, weightText: string)
	return { W = 700, H = 300, els = {
		F("Board", { 0, 0, 700, 300 }, 1, "#ffffff", 0, { grad = { 90, { { 0, DARK }, { 1, INK } } } }),
		F("Trim", { 8, 8, 684, 284 }, 2, "#ffffff", 1, { corner = 12, stroke = { BRASS, 5 } }),
		L("NameLabel", { 30, 30, 640, 40 }, 3, nameText, "NH", 38, LIGHT),
		L("KindLabel", { 24, 70, 652, 84 }, 3, kindText, "LG", 40, SOFT, { wrap = true, outline = { INK, 3 } }),
		L("WeightLabel", { 20, 148, 660, 120 }, 3, weightText, "LG", 100, COIN, { outline = { INK, 6 } }),
	} }
end
local function apply(gui: SurfaceGui, spec)
	for _, c in gui:GetChildren() do c:Destroy() end
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.LightInfluence = 0
	gui.Brightness = 1
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.AlwaysOnTop = false
	for _, e in spec.els do make(e, gui, spec.W, spec.H) end
end
local display = workspace.Map.Hub.WeighStage.ScaleDisplay.DisplayGui
apply(display, displaySpec("PumpkinPal", "Golden Lumina", "1,980 lbs")) -- sample; GardenService writes the show or the idle record
local overlay = game.ReplicatedStorage.Assets.Ui.ScaleCount
local zOffset, face = overlay.ZOffset, overlay.Face
apply(overlay, displaySpec("PumpkinPal", "Golden Lumina", "312 lbs"))
overlay.ZOffset = zOffset
overlay.Face = face
return string.format("display %s pps=%d | overlay pps=%d zoff=%.1f", tostring(display.AbsoluteSize), display.PixelsPerStud, overlay.PixelsPerStud, overlay.ZOffset)
