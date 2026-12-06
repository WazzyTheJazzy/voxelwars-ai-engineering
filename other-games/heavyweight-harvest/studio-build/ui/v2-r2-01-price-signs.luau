assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-r2-01-price-signs.luau  (experience-designer, giant-pumpkin v2 drop 1, build run 2) -- idempotent; run through execute_luau (Edit).
-- Repaints the 24 Workspace.Map.Patches.PatchN.SlotK.PriceSign.SignGui (K = 2..5) in A's painted look. Canvas 512 x 192
-- (8 x 3 studs, 64 pps; Face stays as world-builder set it). Children (architecture-v2 C1): Title, PriceLabel, CoinIcon, Picture,
-- Glow, all direct children of SignGui; decorative Board, Nail1..4, PanelShadow, Panel. Slots 2-4: painted wood, coin + price.
-- Slot 5: the brass pass sign, CoinIcon hidden, no Robux price. Texts are samples; GardenService writes Title and PriceLabel at init.
-- If a call times out, run it again with PATCHES = { 1, 2, 3 } and then { 4, 5, 6 }.
local PATCHES = { 1, 2, 3, 4, 5, 6 }
local FONT = {
	LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular),
	NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy),
}
local INK, WOOD_T, WOOD_B, CREAM = "#4a2e1a", "#94613b", "#7c5030", "#f3e3c3"
local RED, BRASS = "#c8473a", "#c9a13b"
local IMG = { Coin = "rbxassetid://80626085202165", Plot = "rbxassetid://77512209733151" } -- Portraits.Items.Coin, .Pass_ExtraSlot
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
	if o.visible == false then inst.Visible = false end
	if e.cls == "TextLabel" then
		inst.Text = e.text
		inst.FontFace = FONT[e.font]
		inst.TextSize = e.size
		inst.TextScaled = false
		inst.TextWrapped = o.wrap == true
		inst.TextColor3 = Color3.fromHex(e.color)
		inst.TextXAlignment = Enum.TextXAlignment[o.xa or "Center"]
		inst.TextYAlignment = Enum.TextYAlignment[o.ya or "Center"]
		inst.RichText = false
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
local function priceSpec(brass: boolean, priceText: string)
	local W, H = 512, 192
	local els = {
		F("Board", { 0, 0, W, H }, 1, "#ffffff", 0, { grad = if brass then { 90, { { 0, "#d2ab45" }, { 1, "#8f6f22" } } } else { 90, { { 0, WOOD_T }, { 1, WOOD_B } } } }),
		-- Glow: hidden; the client shows it on the owner's affordable next sign and pulses BackgroundTransparency 0 <-> 0.45.
		F("Glow", { 0, 0, W, H }, 2, "#ffffff", 0, { visible = false, grad = { 0, { { 0, "#ffe27a" }, { 0.5, "#ffc93c" }, { 1, "#ffe27a" } } } }),
	}
	for _, n in nails(W, H, if brass then "#f1d77f" else BRASS, 10, 2) do table.insert(els, n) end
	table.insert(els, F("PanelShadow", { 14, 18, 484, 164 }, 3, INK, 0.45, { corner = 10 }))
	table.insert(els, F("Panel", { 14, 14, 484, 164 }, 4, if brass then "#ffffff" else CREAM, 0, { corner = 10, stroke = { if brass then "#7a5c1c" else INK, 3 }, grad = if brass then { 90, { { 0, "#f3dc8c" }, { 1, "#d4ad45" } } } else nil }))
	table.insert(els, I("Picture", { 24, 30, 132, 132 }, 5, IMG.Plot))
	table.insert(els, L("Title", { 166, 20, 330, 72 }, 5, "New plot", "LG", 62, if brass then INK else RED, { xa = "Left" }))
	if brass then
		table.insert(els, I("CoinIcon", { 168, 104, 52, 52 }, 5, IMG.Coin, { visible = false }))
		table.insert(els, L("PriceLabel", { 168, 96, 328, 68 }, 5, priceText, "NH", 58, INK, { xa = "Left" }))
	else
		table.insert(els, I("CoinIcon", { 168, 104, 52, 52 }, 5, IMG.Coin))
		table.insert(els, L("PriceLabel", { 226, 96, 270, 68 }, 5, priceText, "NH", 58, INK, { xa = "Left" }))
	end
	return { W = W, H = H, gui = { LightInfluence = 0.2, Brightness = 1.05 }, els = els }
end

local PRICES = { [2] = "300 coins", [3] = "3,000 coins", [4] = "50,000 coins" } -- what GardenService writes (Text.PlotSignPrice)
local out = {}
for _, p in PATCHES do
	local patch = workspace.Map.Patches["Patch" .. p]
	for s = 2, 5 do
		local gui = patch["Slot" .. s].PriceSign.SignGui
		apply(gui, if s == 5 then priceSpec(true, "+1 Patch Slot") else priceSpec(false, PRICES[s]))
		table.insert(out, string.format("P%dS%d n=%d title=%s price=%s(%s)", p, s, #gui:GetDescendants(), tostring(gui.Title.TextFits), gui.PriceLabel.Text, tostring(gui.PriceLabel.TextFits)))
	end
end
return table.concat(out, "\n")
