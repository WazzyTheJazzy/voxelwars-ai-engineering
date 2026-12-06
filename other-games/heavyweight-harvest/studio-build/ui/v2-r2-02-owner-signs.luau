assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-r2-02-owner-signs.luau  (experience-designer, giant-pumpkin v2 drop 1, build run 2) -- idempotent; execute_luau (Edit).
-- Repaints the 6 Workspace.Map.Patches.PatchN.Gate.OwnerSign.SignGui: OwnerLabel kept, SubLabel added, both inside SignGui.Words
-- (a UIListLayout holder, so the owner's name re-centres when the server hides SubLabel; OwnerLabel AutomaticSize Y grows to two
-- lines for long names). PixelsPerStud 100 -> 80 (canvas 640 x 160 on an 8 x 2 face).
-- INTERIM FACE: v1 drew this sign on the part's 1 x 2 stud end face (canvas 100 x 200, "Welcome" clipped). Until world-builder turns
-- the plank to face the path, the GUI sits on the broad face that looks toward the plaza: Back (+Z) for patches 1, 2, 4, 5 and
-- Front (-Z) for 3 and 6. Rollback: Face = Right on patches 1-3, Left on 4-6, PixelsPerStud 100.
local FONT = {
	LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular),
	NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy),
}
local INK, WOOD_T, WOOD_B, CREAM = "#4a2e1a", "#94613b", "#7c5030", "#f3e3c3"
local RED, BRASS = "#c8473a", "#c9a13b"
local function F(name, rect, z, bg, bgT, o) return { cls = "Frame", name = name, rect = rect, z = z, bg = bg or "#ffffff", bgT = bgT or 0, o = o or {} } end
local function L(name, rect, z, text, font, size, color, o) return { cls = "TextLabel", name = name, rect = rect, z = z, text = text, font = font, size = size, color = color, o = o or {} } end
local function make(e, parent: Instance, W: number, H: number, inList: boolean?): GuiObject
	local inst = Instance.new(e.cls) :: any
	inst.Name = e.name
	local r = e.rect
	if not inList then inst.Position = UDim2.fromScale(r[1] / W, r[2] / H) end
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
	if o.visible == false then inst.Visible = false end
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
		if o.autoY then inst.AutomaticSize = Enum.AutomaticSize.Y end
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
	if o.children then
		local list = Instance.new("UIListLayout")
		list.Name = "List"
		list.FillDirection = Enum.FillDirection.Vertical
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0, o.pad or 0)
		list.Parent = inst
		for i, c in o.children do
			local ci = make(c, inst, r[3], r[4], true)
			ci.LayoutOrder = i
		end
	end
	inst.Parent = parent
	return inst
end
local function apply(gui: SurfaceGui, spec)
	for _, c in gui:GetChildren() do c:Destroy() end
	for k, v in spec.gui do (gui :: any)[k] = v end
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.AlwaysOnTop = false
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	for _, e in spec.els do make(e, gui, spec.W, spec.H) end
end
local function nails(W, H, color, size, inset)
	local t = {}
	for i, p in { { inset, inset }, { W - inset - size, inset }, { inset, H - inset - size }, { W - inset - size, H - inset - size } } do
		table.insert(t, F("Nail" .. i, { p[1], p[2], size, size }, 3, color, 0, { round = true, stroke = { INK, 1.5 } }))
	end
	return t
end
local function ownerSpec(ownerText: string, subText: string, subVisible: boolean)
	local W, H = 640, 160
	local els = { F("Board", { 0, 0, W, H }, 1, "#ffffff", 0, { grad = { 90, { { 0, WOOD_T }, { 1, WOOD_B } } } }) }
	for _, n in nails(W, H, BRASS, 10, 1) do table.insert(els, n) end
	table.insert(els, F("PanelShadow", { 12, 15, 616, 133 }, 3, INK, 0.45, { corner = 10 }))
	table.insert(els, F("Panel", { 12, 12, 616, 133 }, 4, CREAM, 0, { corner = 10, stroke = { INK, 3 } }))
	table.insert(els, F("Words", { 24, 16, 592, 125 }, 5, "#ffffff", 1, { pad = 0, children = {
		L("OwnerLabel", { 0, 0, 592, 62 }, 6, ownerText, "LG", 58, RED, { wrap = true, autoY = true }),
		L("SubLabel", { 0, 0, 592, 40 }, 6, subText, "NH", 40, INK, { visible = subVisible }),
	} }))
	return { W = W, H = H, gui = { LightInfluence = 0.2, Brightness = 1.05, PixelsPerStud = 80 }, els = els }
end
local FACE = { Enum.NormalId.Back, Enum.NormalId.Back, Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Back, Enum.NormalId.Front }
local out = {}
for p = 1, 6 do
	local gui = workspace.Map.Patches["Patch" .. p].Gate.OwnerSign.SignGui
	gui.Face = FACE[p]
	apply(gui, ownerSpec("Free patch", "for the next grower", true)) -- what GardenService writes for a free patch
	local ol = gui:FindFirstChild("OwnerLabel", true)
	table.insert(out, string.format("Patch%d face=%s abs=%s fits=%s", p, gui.Face.Name, tostring(gui.AbsoluteSize), tostring(ol.TextFits)))
end
return table.concat(out, "\n")
