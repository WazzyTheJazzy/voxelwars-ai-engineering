assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250), file 00: the snapshot kit (read-only for the place).
-- Registers _G.UI250 (K.sig, K.roots, K.snap) and stores _G.UI250Base, a signature of every GuiObject and UI modifier under
-- StarterGui, ReplicatedStorage.Assets.Ui and the 83 world SurfaceGuis and BillboardGuis (6,350 instances on 2026-10-26 before the first
-- write): class, the layout, colour, text, image and scroll properties, the modifiers' properties, the ScreenGui/SurfaceGui/BillboardGui
-- properties and every attribute. Run again later and diff (file 99 clears it): the diff proves what changed. Memory only (never saved).
local K = {}
local function fmt(v: any): string
	local t = typeof(v)
	if t == "UDim2" then return string.format("%.5f,%d,%.5f,%d", v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset)
	elseif t == "UDim" then return string.format("%.5f,%d", v.Scale, v.Offset)
	elseif t == "Vector2" then return string.format("%.4f,%.4f", v.X, v.Y)
	elseif t == "Vector3" then return string.format("%.4f,%.4f,%.4f", v.X, v.Y, v.Z)
	elseif t == "Color3" then return "#" .. v:ToHex()
	elseif t == "number" then return string.format("%.5g", v)
	elseif t == "EnumItem" then return v.Name
	elseif t == "Font" then return v.Family:match("[^/]+$") .. ":" .. v.Weight.Name .. ":" .. v.Style.Name
	elseif t == "ColorSequence" then
		local p = {}
		for _, k in ipairs(v.Keypoints) do table.insert(p, string.format("%.3f=#%s", k.Time, k.Value:ToHex())) end
		return table.concat(p, ";")
	elseif t == "NumberSequence" then
		local p = {}
		for _, k in ipairs(v.Keypoints) do table.insert(p, string.format("%.3f=%.3f", k.Time, k.Value)) end
		return table.concat(p, ";")
	elseif t == "NumberRange" then return string.format("%g-%g", v.Min, v.Max)
	end
	return tostring(v)
end
K.fmt = fmt
local COMMON = { "Visible", "Active", "ZIndex", "LayoutOrder", "AnchorPoint", "Size", "Position", "Rotation", "ClipsDescendants", "Selectable",
	"BackgroundColor3", "BackgroundTransparency", "BorderSizePixel", "AutomaticSize" }
local TEXT = { "Text", "TextSize", "TextScaled", "TextWrapped", "TextColor3", "TextTransparency", "TextStrokeColor3", "TextStrokeTransparency",
	"TextXAlignment", "TextYAlignment", "FontFace", "LineHeight", "RichText", "MaxVisibleGraphemes", "TextTruncate" }
local IMAGE = { "Image", "ImageColor3", "ImageTransparency", "ScaleType", "ResampleMode" }
local MODS = {
	UICorner = { "CornerRadius" }, UIStroke = { "Thickness", "Color", "Transparency", "ApplyStrokeMode", "LineJoinMode", "Enabled" },
	UIGradient = { "Color", "Rotation", "Transparency", "Offset", "Enabled" }, UIPadding = { "PaddingLeft", "PaddingRight", "PaddingTop", "PaddingBottom" },
	UIScale = { "Scale" }, UISizeConstraint = { "MinSize", "MaxSize" }, UITextSizeConstraint = { "MinTextSize", "MaxTextSize" },
	UIAspectRatioConstraint = { "AspectRatio", "AspectType", "DominantAxis" },
	UIListLayout = { "Padding", "FillDirection", "HorizontalAlignment", "VerticalAlignment", "SortOrder", "Wraps" },
	UIGridLayout = { "CellSize", "CellPadding", "FillDirection", "SortOrder" },
}
local ROOT = { ScreenGui = { "Enabled", "ResetOnSpawn", "DisplayOrder", "IgnoreGuiInset", "ZIndexBehavior", "ScreenInsets" },
	SurfaceGui = { "Enabled", "Face", "SizingMode", "PixelsPerStud", "CanvasSize", "AlwaysOnTop", "LightInfluence", "Brightness" },
	BillboardGui = { "Enabled", "Size", "StudsOffset", "ExtentsOffset", "AlwaysOnTop", "MaxDistance", "LightInfluence", "ResetOnSpawn" } }
local SCROLL = { "CanvasSize", "AutomaticCanvasSize", "ScrollBarThickness", "ScrollingDirection", "CanvasPosition" }
local function read(o: Instance, list: { string }, out: { string })
	for _, p in ipairs(list) do
		local ok, v = pcall(function() return (o :: any)[p] end)
		if ok then table.insert(out, p .. "=" .. fmt(v)) end
	end
end
function K.sig(o: Instance): string
	local out = { o.ClassName }
	if o:IsA("GuiObject") then
		read(o, COMMON, out)
		if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then read(o, TEXT, out) end
		if o:IsA("ImageLabel") or o:IsA("ImageButton") then read(o, IMAGE, out) end
		if o:IsA("ScrollingFrame") then read(o, SCROLL, out) end
	else
		for cls, list in pairs(MODS) do if o:IsA(cls) then read(o, list, out) end end
		for cls, list in pairs(ROOT) do if o:IsA(cls) then read(o, list, out) end end
	end
	local at = o:GetAttributes()
	local keys = {}
	for k in pairs(at) do table.insert(keys, k) end
	table.sort(keys)
	for _, k in ipairs(keys) do table.insert(out, "@" .. k .. "=" .. fmt(at[k])) end
	return table.concat(out, "|")
end
function K.roots(): { Instance }
	local r: { Instance } = {}
	for _, sg in ipairs(game:GetService("StarterGui"):GetChildren()) do table.insert(r, sg) end
	local ui = game:GetService("ReplicatedStorage"):FindFirstChild("Assets") and game.ReplicatedStorage.Assets:FindFirstChild("Ui")
	if ui then table.insert(r, ui) end
	for _, o in ipairs(workspace:GetDescendants()) do
		if o:IsA("SurfaceGui") or o:IsA("BillboardGui") then table.insert(r, o) end
	end
	return r
end
function K.snap(): ({ [string]: string }, { [string]: number }, number)
	local map: { [string]: string } = {}
	local perRoot: { [string]: number } = {}
	local n = 0
	for _, root in ipairs(K.roots()) do
		local key = root:GetFullName()
		local cnt = 0
		local function add(o: Instance)
			local path = o:GetFullName()
			local p = path
			local i = 1
			while map[p] do i += 1 p = path .. "#" .. i end
			map[p] = K.sig(o)
			cnt += 1
		end
		add(root)
		for _, d in ipairs(root:GetDescendants()) do add(d) end
		perRoot[key] = cnt
		n += cnt
		if n % 1500 < cnt then task.wait() end
	end
	return map, perRoot, n
end
_G.UI250 = K
local map, perRoot, n = K.snap()
_G.UI250Base = map
return string.format("snapshot %d instances in %d roots", n, (function() local c = 0 for _ in pairs(perRoot) do c += 1 end return c end)())
