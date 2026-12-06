-- VoxelWars UI replay, chunk 00: shared builder helpers (experience-designer, build 1, 2026-10-29)
-- Run every file in games/voxelwars/ui/ in name order through execute_luau (datamodel_type "Edit").
-- This chunk installs helpers into _G.VWUI (the Edit VM keeps _G between calls); later chunks assert it.
-- Builds nothing. No scripts. Palette and font from the approved board (art/board-hub/index.html).
-- One UIStroke per element: frames carry a Border stroke; text carries a Contextual outline; a button is a
-- TextButton (Text "") with a Border stroke and a child TextLabel `Label` (white text, black outline).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local P = {}
local function hex(h: string): Color3 return Color3.fromHex(h) end
P.hex = hex
P.C = {
	slate = hex("#1d2230"), slate2 = hex("#262c3d"), slate3 = hex("#323a50"), edge = hex("#0d1018"),
	text = hex("#f4f5fa"), textDim = hex("#9aa2b8"), black = hex("#000000"), white = hex("#ffffff"),
	gold = hex("#f5c033"), goldDk = hex("#b9861a"), gem = hex("#2fcf72"), gemDk = hex("#1c8f4c"),
	play = hex("#3fbf4a"), playDk = hex("#23802c"), badge = hex("#e5372f"), xp = hex("#5fd35a"),
	bar = hex("#0b0d12"), chip = hex("#0d1018"),
	tClasses = hex("#2f7fd6"), tLocker = hex("#f0a020"), tUpgrades = hex("#d8483a"), tIndex = hex("#d9479a"),
	tShop = hex("#7a4fd0"), tCrates = hex("#1f9e8f"), tPlay = hex("#3fbf4a"), tLater = hex("#f5c033"),
	rCommon = hex("#b8b8b8"), rUncommon = hex("#7fdc6a"), rRare = hex("#4ea3ff"), rEpic = hex("#b26cff"),
	rLegendary = hex("#ffb02e"), rMythic = hex("#ff5a8a"),
}
P.FONT = Font.fromEnum(Enum.Font.Arcade)
function P.new(class, props, children)
	local inst = Instance.new(class)
	local parent = props.Parent
	for k, v in props do if k ~= "Parent" then (inst :: any)[k] = v end end
	if children then for _, c in children do c.Parent = inst end end
	if parent then inst.Parent = parent end
	return inst
end
function P.border(inst, thickness, color)
	return P.new("UIStroke", { Name = "Border", ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = thickness or 2,
		Color = color or P.C.black, LineJoinMode = Enum.LineJoinMode.Miter, Parent = inst })
end
function P.sizeC(inst, minX, minY, maxX, maxY)
	return P.new("UISizeConstraint", { MinSize = Vector2.new(minX, minY), MaxSize = Vector2.new(maxX, maxY), Parent = inst })
end
function P.aspect(inst, ratio) return P.new("UIAspectRatioConstraint", { AspectRatio = ratio, Parent = inst }) end
function P.pad(inst, s)
	return P.new("UIPadding", { PaddingLeft = UDim.new(s, 0), PaddingRight = UDim.new(s, 0),
		PaddingTop = UDim.new(s, 0), PaddingBottom = UDim.new(s, 0), Parent = inst })
end
function P.frame(name, pos, size, color, parent, extra)
	local props = { Name = name, Position = pos, Size = size, BorderSizePixel = 0,
		BackgroundColor3 = color or P.C.slate, BackgroundTransparency = if color then 0 else 1 }
	if extra then for k, v in extra do props[k] = v end end
	props.Parent = parent
	return P.new("Frame", props)
end
-- Scaled text: TextScaled with a 14 pt floor (UITextSizeConstraint); white text, black outline by default.
function P.label(name, text, pos, size, parent, extra)
	local props = { Name = name, Text = text, Position = pos, Size = size, BackgroundTransparency = 1,
		FontFace = P.FONT, TextColor3 = P.C.text, TextScaled = true, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center }
	local maxSize, stroke = 28, true
	if extra then for k, v in extra do
		if k == "MaxText" then maxSize = v elseif k == "NoStroke" then stroke = not v else props[k] = v end
	end end
	props.Parent = nil
	local l = P.new("TextLabel", props)
	P.new("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = maxSize, Parent = l })
	if stroke then
		P.new("UIStroke", { Name = "TextOutline", ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Thickness = 2, Color = P.C.black, Parent = l })
	end
	l.Parent = parent
	return l
end
-- Coloured button, 44 px minimum on both axes. Scripts set `<Button>.Label.Text`.
function P.button(name, text, pos, size, color, parent, extra)
	local props = { Name = name, Text = "", Position = pos, Size = size, BackgroundColor3 = color, BorderSizePixel = 0, AutoButtonColor = true }
	local maxText = 26
	local minX, minY, maxX, maxY = 44, 44, 4096, 4096
	if extra then for k, v in extra do
		if k == "MaxText" then maxText = v elseif k == "Min" then minX, minY = v.X, v.Y
		elseif k == "Max" then maxX, maxY = v.X, v.Y else props[k] = v end
	end end
	local b = P.new("TextButton", props)
	P.border(b, 2)
	P.sizeC(b, minX, minY, maxX, maxY)
	P.label("Label", text, UDim2.fromScale(0.06, 0.14), UDim2.fromScale(0.88, 0.72), b, {
		TextXAlignment = Enum.TextXAlignment.Center, MaxText = maxText, ZIndex = b.ZIndex + 1 })
	b.Parent = parent
	return b
end
-- Icon placeholder: ImageLabel with IconKey; MetaUI resolves Meta.Icons[IconKey] once ids are uploaded.
function P.icon(name, key, pos, size, parent, extra)
	local props = { Name = name, Position = pos, Size = size, BackgroundTransparency = 1, Image = "",
		ScaleType = Enum.ScaleType.Fit, ResampleMode = Enum.ResamplerMode.Pixelated }
	if extra then for k, v in extra do props[k] = v end end
	local i = P.new("ImageLabel", props)
	i:SetAttribute("IconKey", key)
	i.Parent = parent
	return i
end
-- Red count badge on a HUD button (hidden at 0; MetaUI shows it from Badge_* attributes).
function P.badge(parent, sample)
	local b = P.frame("Badge", UDim2.new(1, 0, 0, 0), UDim2.new(0.42, 0, 0.42, 0), P.C.badge, nil, {
		AnchorPoint = Vector2.new(0.65, 0.35), Visible = sample ~= "", ZIndex = 4 })
	P.border(b, 2, P.C.white)
	P.label("Count", sample, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), b, { TextXAlignment = Enum.TextXAlignment.Center, MaxText = 18, ZIndex = 5 })
	b.Parent = parent
	return b
end
-- Horizontal bar with a Fill child (Size.X.Scale = progress).
function P.bar(name, pos, size, fillColor, progress, parent)
	local f = P.frame(name, pos, size, P.C.bar, nil)
	P.border(f, 2)
	P.frame("Fill", UDim2.fromScale(0, 0), UDim2.fromScale(progress, 1), fillColor, f)
	f.Parent = parent
	return f
end
-- Idempotent ScreenGui: destroys an existing one of the same name (only safe before MetaUI holds references).
function P.screen(name, order, insets)
	local SG = game:GetService("StarterGui")
	local old = SG:FindFirstChild(name)
	if old then old:Destroy() end
	return P.new("ScreenGui", { Name = name, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = order, ScreenInsets = insets or Enum.ScreenInsets.CoreUISafeInsets, Parent = SG })
end
_G.VWUI = P
return "VWUI helpers installed"
