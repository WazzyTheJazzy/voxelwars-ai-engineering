local function u2(u) return string.format("{%.4g,%g,%.4g,%g}", u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset) end
local function hex(c) return "#" .. c:ToHex() end
local function desc(o)
	local s = o.ClassName .. " " .. o.Name
	if o:IsA("SurfaceGui") then
		s ..= string.format(" Face=%s PPS=%g SizingMode=%s LightInf=%g Bright=%g AlwaysOnTop=%s ZOffset=%g CanvasSize=%s MaxDist=%g", o.Face.Name, o.PixelsPerStud, o.SizingMode.Name, o.LightInfluence, o.Brightness, tostring(o.AlwaysOnTop), o.ZOffset, tostring(o.CanvasSize), o.MaxDistance)
	elseif o:IsA("GuiObject") then
		s ..= " P" .. u2(o.Position) .. " S" .. u2(o.Size)
		if o.AnchorPoint ~= Vector2.zero then s ..= string.format(" A(%g,%g)", o.AnchorPoint.X, o.AnchorPoint.Y) end
		if not o.Visible then s ..= " HIDDEN" end
		s ..= " Z" .. o.ZIndex
		if o.BackgroundTransparency < 1 then s ..= " bg" .. hex(o.BackgroundColor3) .. "@" .. string.format("%.2g", o.BackgroundTransparency) end
		if o:IsA("TextLabel") then
			local fam = o.FontFace.Family:match("([%w]+)%.json") or o.FontFace.Family
			s ..= string.format(" font=%s/%s sz=%d scaled=%s wrap=%s col=%s text=%q", fam, o.FontFace.Weight.Name, o.TextSize, tostring(o.TextScaled), tostring(o.TextWrapped), hex(o.TextColor3), o.Text)
			if o.TextXAlignment ~= Enum.TextXAlignment.Center then s ..= " X" .. o.TextXAlignment.Name end
			if o.TextTruncate ~= Enum.TextTruncate.None then s ..= " trunc" end
			s ..= string.format(" abs=%dx%d", o.AbsoluteSize.X, o.AbsoluteSize.Y)
		end
		if o:IsA("ImageLabel") then s ..= " img=" .. o.Image:gsub("rbxassetid://", "") end
	elseif o:IsA("UICorner") then s ..= " r" .. tostring(o.CornerRadius)
	elseif o:IsA("UIStroke") then s ..= string.format(" %s t%g %s", hex(o.Color), o.Thickness, o.ApplyStrokeMode.Name)
	elseif o:IsA("UIListLayout") then s ..= string.format(" %s pad=%s H=%s V=%s", o.FillDirection.Name, tostring(o.Padding), o.HorizontalAlignment.Name, o.VerticalAlignment.Name)
	end
	local a = {}
	for k, v in o:GetAttributes() do table.insert(a, k .. "=" .. tostring(v)) end
	if #a > 0 then s ..= " [" .. table.concat(a, ",") .. "]" end
	return s
end
local out = {}
local function walk(o, depth, maxDepth)
	table.insert(out, string.rep("  ", depth) .. desc(o))
	if depth < maxDepth then for _, c in o:GetChildren() do walk(c, depth + 1, maxDepth) end end
end
local map = workspace.Map
walk(map.Hub.RecordsBoard.BoardFace.BoardGui, 0, 3)
local p1 = map.Patches:FindFirstChild("Patch1", true)
local os = p1 and p1:FindFirstChild("OwnerSign", true)
if os then walk(os:FindFirstChild("SignGui"), 0, 3) table.insert(out, "OwnerSign part size " .. tostring(os.Size)) end
local arch = map.FairPaths:FindFirstChild("FairArch", true)
local sb = arch and arch:FindFirstChild("SignBoard", true)
if sb then walk(sb.SignGui, 0, 2) table.insert(out, "SignBoard size " .. tostring(sb.Size)) end
table.insert(out, "BoardFace size " .. tostring(map.Hub.RecordsBoard.BoardFace.Size))
return table.concat(out, "\n")
