assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 00: the builder kit the 5.1 GUI files use
-- (Drop 5's kit, ui/v2-d5-00-kit.luau, unchanged, plus the 5.1 portrait ids and colours). Kept in _G.XDKit for the replay only
-- (never saved with the place). Run first; v2-d51-99-kit-clear.luau sets _G.XDKit = nil at the end (the preflight wants _G
-- without designer entries).
local K = {}
K.F = {
	LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular),
	NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy),
	NX = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold),
	NB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold),
}
local function hex(h: string): Color3 return Color3.fromHex(h) end
K.hex = hex
K.C = {
	ink = hex("#4a2e1a"), brown = hex("#6e4527"), wood = hex("#8a5a35"), cream = hex("#f3e3c3"), card = hex("#fbf3df"),
	paper = hex("#fff3dc"), red = hex("#c8473a"), leaf = hex("#5c9a3c"), gold = hex("#f2c230"), glow = hex("#ffd65a"),
	glowEdge = hex("#fff4b0"), dim = hex("#6b5240"), teal = hex("#2aa89c"), guess = hex("#e0b23a"), ducks = hex("#f5d547"),
	tan = hex("#d9c29a"), white = Color3.new(1, 1, 1), print = hex("#f6ead2"), brass = hex("#c9a13b"), pond = hex("#5f9fb4"),
	splash = hex("#8fd0f5"), hay = hex("#e2c25a"), hayDark = hex("#b8933a"), heart = hex("#d9534a"),
	-- Drop 5.1: the two new games' colours (Content.FairGames colorHex) and the kite's sky
	pull = hex("#d0453a"), kite = hex("#6fb7e6"), sky = hex("#e3f3fc"), tyre = hex("#3a2f2a"), hub = hex("#4a3e39"),
}
function K.new(class: string, props: { [string]: any }?, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props or {} do
		(i :: any)[k] = v
	end
	if parent then i.Parent = parent end
	return i
end
function K.frame(name: string, parent: Instance?, props: { [string]: any }?): Frame
	local f = K.new("Frame", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0 })
	for k, v in props or {} do (f :: any)[k] = v end
	if parent then f.Parent = parent end
	return f
end
function K.corner(parent: Instance, scale: number, offset: number): UICorner
	return K.new("UICorner", { Name = "UICorner", CornerRadius = UDim.new(scale, offset) }, parent)
end
function K.stroke(parent: Instance, th: number, color: Color3, transp: number?, name: string?, contextual: boolean?): UIStroke
	return K.new("UIStroke", { Name = name or "Stroke", Thickness = th, Color = color, Transparency = transp or 0,
		ApplyStrokeMode = if contextual then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round }, parent)
end
-- dom "Height"/"Width": a sub-element driven by one axis (ScaleWithParentSize, as the shipped bubble buttons); "Fit" or nil: a box that fits within its Size
function K.ar(parent: Instance, ar: number, dom: string?): UIAspectRatioConstraint
	local c = Instance.new("UIAspectRatioConstraint")
	c.Name = "UIAspectRatioConstraint"
	c.AspectRatio = ar
	if dom == "Fit" or dom == nil then
		c.AspectType = Enum.AspectType.FitWithinMaxSize
		c.DominantAxis = Enum.DominantAxis.Width
	else
		c.AspectType = Enum.AspectType.ScaleWithParentSize
		c.DominantAxis = if dom == "Height" then Enum.DominantAxis.Height else Enum.DominantAxis.Width
	end
	c.Parent = parent
	return c
end
function K.sizec(parent: Instance, min: Vector2, max: Vector2?): UISizeConstraint
	return K.new("UISizeConstraint", { Name = "UISizeConstraint", MinSize = min, MaxSize = max or Vector2.new(math.huge, math.huge) }, parent)
end
function K.tsc(parent: Instance, min: number, max: number): UITextSizeConstraint
	return K.new("UITextSizeConstraint", { Name = "UITextSizeConstraint", MinTextSize = min, MaxTextSize = max }, parent)
end
function K.label(name: string, parent: Instance?, text: string, font: Font, minS: number, maxS: number, props: { [string]: any }?): TextLabel
	local l = K.new("TextLabel", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Text = text, FontFace = font,
		TextColor3 = K.C.ink, TextScaled = true, TextWrapped = true, TextSize = minS, RichText = false })
	for k, v in props or {} do (l :: any)[k] = v end
	K.tsc(l, minS, maxS)
	if parent then l.Parent = parent end
	return l
end
function K.card(parent: Instance, cornerPx: number, shadowPx: number, face: Color3, strokeColor: Color3, strokeTh: number, zShadow: number?, zFace: number?)
	local z0 = zShadow or 1
	local shadow = K.frame("Shadow", parent, { Size = UDim2.fromScale(1, 1), Position = UDim2.new(0, 0, 0, shadowPx), BackgroundColor3 = K.C.ink, BackgroundTransparency = 0, ZIndex = z0 })
	K.corner(shadow, 0, cornerPx)
	K.stroke(shadow, strokeTh, K.C.ink)
	local faceF = K.frame("Face", parent, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = face, BackgroundTransparency = 0, ZIndex = zFace or (z0 + 1) })
	K.corner(faceF, 0, cornerPx)
	K.stroke(faceF, strokeTh, strokeColor)
	return shadow, faceF
end
-- a button holder; press = false leaves out the PressScale (a button whose presenter owns its feel, UiSkipAnim, carries its
-- own PopScale instead: one UIScale per GuiObject, the engine applies only the first child UIScale, measured 2026-10-25)
function K.button(name: string, parent: Instance?, props: { [string]: any }?, press: boolean?): ImageButton
	local b = K.new("ImageButton", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", AutoButtonColor = false, Selectable = true })
	for k, v in props or {} do (b :: any)[k] = v end
	if press ~= false then
		K.new("UIScale", { Name = "PressScale", Scale = 1 }, b)
	end
	if parent then b.Parent = parent end
	return b
end
function K.cross(parent: Instance, z: number): Frame
	local cross = K.frame("Cross", parent, { Size = UDim2.fromScale(0.62, 0.62), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = z })
	for i, rot in { 45, -45 } do
		local bar = K.frame("Bar" .. i, cross, { Size = UDim2.fromScale(1, 0.2), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = rot, BackgroundColor3 = K.C.paper, BackgroundTransparency = 0, ZIndex = z })
		K.corner(bar, 0.5, 0)
		K.stroke(bar, 1.5, K.C.ink)
	end
	return cross
end
function K.list(parent: Instance, dir: string, pad: UDim, h: string?, v: string?): UIListLayout
	return K.new("UIListLayout", { Name = "UIListLayout", FillDirection = Enum.FillDirection[dir], Padding = pad,
		HorizontalAlignment = Enum.HorizontalAlignment[h or "Center"], VerticalAlignment = Enum.VerticalAlignment[v or "Center"],
		SortOrder = Enum.SortOrder.LayoutOrder }, parent)
end
function K.pad(parent: Instance, l: number, r: number, t: number, b: number): UIPadding
	return K.new("UIPadding", { Name = "UIPadding", PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r), PaddingTop = UDim.new(0, t), PaddingBottom = UDim.new(0, b) }, parent)
end
function K.image(name: string, parent: Instance?, id: number, key: string?, props: { [string]: any }?): ImageLabel
	local i = K.new("ImageLabel", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Image = "rbxassetid://" .. id, ScaleType = Enum.ScaleType.Fit })
	for k, v in props or {} do (i :: any)[k] = v end
	if key then i:SetAttribute("PortraitKey", key) end
	if parent then i.Parent = parent end
	return i
end
-- a drawn shape: an ImageLabel with no image (the class the code contract names), painted by its background
function K.shape(name: string, parent: Instance?, props: { [string]: any }?): ImageLabel
	local i = K.new("ImageLabel", { Name = name, BackgroundTransparency = 0, BorderSizePixel = 0, Image = "", ImageTransparency = 1 })
	for k, v in props or {} do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
-- a round dot (scale-sized square, centred), used by the drawn glyphs
function K.dot(name: string, parent: Instance, x: number, y: number, d: number, color: Color3, z: number, rot: number?, round: number?): Frame
	local f = K.frame(name, parent, { Size = UDim2.fromScale(d, d), Position = UDim2.fromScale(x, y), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color, BackgroundTransparency = 0, ZIndex = z, Rotation = rot or 0 })
	K.corner(f, round or 0.5, 0)
	return f
end
-- a centred rectangle of size (w, h) in its parent's scale
function K.rect(name: string, parent: Instance, x: number, y: number, w: number, h: number, color: Color3, z: number, rot: number?, round: number?): Frame
	local f = K.frame(name, parent, { Size = UDim2.fromScale(w, h), Position = UDim2.fromScale(x, y), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color, BackgroundTransparency = 0, ZIndex = z, Rotation = rot or 0 })
	if round then K.corner(f, round, 0) end
	return f
end
-- the Drop 5 and 5.1 portraits (art/portraits/uploaded.json, preloaded Success) the templates show as samples, and the Lumina crop
K.IDS = { FairCard = 109008857654634, Pennant = 86355589236929, PennantStar = 124959431094186, Game_guess = 137895275497163,
	Game_ducks = 122962493191025, Game_regatta = 112529188483621, Duckling = 78571911931413, Area_fair = 110522037015003,
	Area_farm = 78513301308459, Area_fields = 102248094261552, Area_hill = 93023425364089, Lumina = 121516879159024,
	Game_pull = 136864647400173, Game_kite = 93775664742562, Kite_plain = 109830453555000, Kite_frosted = 125320587521575,
	Kite_golden = 137832081721016, Kite_moonlit = 127865810998877, Kite_jack = 94793352379287 }
-- a pumpkin-shaped card hole (Empty: the printed outline; Picture: punched, the game's picture in the dark cut)
function K.hole(name: string, parent: Instance?, gameKey: string?, z: number): Frame
	local hole = K.frame(name, nil, { Size = UDim2.fromScale(0.31, 0), ZIndex = z })
	K.ar(hole, 1, "Width")
	K.new("UIScale", { Name = "PopScale", Scale = 1 }, hole)
	local empty = K.frame("Empty", hole, { Size = UDim2.fromScale(1, 1), ZIndex = z })
	local stemE = K.frame("Stem", empty, { Size = UDim2.fromScale(0.14, 0.2), Position = UDim2.fromScale(0.5, 0.05), AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = K.C.print, BackgroundTransparency = 0, ZIndex = z })
	K.corner(stemE, 0.3, 0)
	K.stroke(stemE, 2, K.C.red, 0.25)
	local body = K.frame("Body", empty, { Size = UDim2.fromScale(0.94, 0.76), Position = UDim2.fromScale(0.5, 0.6), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = K.C.print, BackgroundTransparency = 0, ZIndex = z + 1 })
	K.corner(body, 0.5, 0)
	K.stroke(body, 2, K.C.red, 0.25)
	K.frame("Rib", body, { Size = UDim2.fromScale(0.05, 0.6), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = K.C.red, BackgroundTransparency = 0.7, ZIndex = z + 1 })
	local pic = K.image("Picture", hole, K.IDS[gameKey or "Game_regatta"], "Items." .. (gameKey or "Game_regatta"), {
		Size = UDim2.fromScale(0.94, 0.76), Position = UDim2.fromScale(0.5, 0.6), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = K.C.brown, BackgroundTransparency = 0, ZIndex = z + 2, Visible = false })
	K.corner(pic, 0.5, 0)
	K.stroke(pic, 2, K.C.ink)
	local stemP = K.frame("Stem", pic, { Size = UDim2.fromScale(0.15, 0.26), Position = UDim2.fromScale(0.5, -0.17), AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = K.C.brown, BackgroundTransparency = 0, ZIndex = z + 1 })
	K.corner(stemP, 0.3, 0)
	K.stroke(stemP, 2, K.C.ink)
	if parent then hole.Parent = parent end
	return hole
end
-- a pill button in the house style (transparent holder, Shadow, Face, Label, PressScale, 44 px minimum)
function K.pill(name: string, parent: Instance?, text: string, face: Color3, textColor: Color3, outline: boolean, props: { [string]: any }?): ImageButton
	local b = K.button(name, nil, props)
	K.sizec(b, Vector2.new(44, 44))
	K.card(b, 12, 3, face, K.C.ink, 3, 1, 2)
	local l = K.label("Label", b, text, K.F.LG, 14, 26, { Size = UDim2.fromScale(0.84, 0.6), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		TextColor3 = textColor, ZIndex = 3 })
	if outline then K.stroke(l, 1.5, K.C.ink, 0, "Outline", true) end
	if parent then b.Parent = parent end
	return b
end
_G.XDKit = K
return "kit registered (5.1)"
