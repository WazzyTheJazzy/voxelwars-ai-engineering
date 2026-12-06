-- Giant Pumpkin v2 Drop 4, ui-designer finisher (step 4b, report 117), read-only chunk 50a (Edit): installs _G.UiInv, a compact
-- tree describer used by the inventory reads 50b.. (it changes nothing in the place; the finisher sets _G.UiInv = nil at the end).
-- Per GuiObject: class, name, Position/Size as {xScale,xOffset,yScale,yOffset}, anchor, Z, LayoutOrder, hidden flag, background,
-- text properties (font family/weight, size, scaled, wrapped, colour, alignment, truncation, line height, text) or image,
-- and every UI modifier with its values; attributes in brackets.
local function u2(u: UDim2): string
	return string.format("{%.4g,%g,%.4g,%g}", u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset)
end
local function hex(c: Color3): string
	return "#" .. c:ToHex()
end
local function desc(o: Instance): string
	local s = o.ClassName .. " " .. o.Name
	if o:IsA("GuiObject") then
		s ..= " P" .. u2(o.Position) .. " S" .. u2(o.Size)
		if o.AnchorPoint ~= Vector2.zero then s ..= string.format(" A(%g,%g)", o.AnchorPoint.X, o.AnchorPoint.Y) end
		if not o.Visible then s ..= " HIDDEN" end
		s ..= " Z" .. o.ZIndex
		if o.LayoutOrder ~= 0 then s ..= " LO" .. o.LayoutOrder end
		if o.BackgroundTransparency < 1 then s ..= " bg" .. hex(o.BackgroundColor3) .. "@" .. string.format("%.2g", o.BackgroundTransparency) end
		if o:IsA("TextLabel") or o:IsA("TextButton") then
			local fam = o.FontFace.Family:match("([%w]+)%.json") or o.FontFace.Family
			s ..= string.format(" font=%s/%s sz=%d scaled=%s wrap=%s col=%s", fam, o.FontFace.Weight.Name, o.TextSize, tostring(o.TextScaled), tostring(o.TextWrapped), hex(o.TextColor3))
			s ..= string.format(" xa=%s ya=%s", o.TextXAlignment.Name, o.TextYAlignment.Name)
			if o.TextTruncate ~= Enum.TextTruncate.None then s ..= " trunc=" .. o.TextTruncate.Name end
			if o.LineHeight ~= 1 then s ..= " lh=" .. o.LineHeight end
			if o.TextTransparency ~= 0 then s ..= " tt=" .. o.TextTransparency end
			if o.TextStrokeTransparency < 1 then s ..= string.format(" tstroke=%s@%.2g", hex(o.TextStrokeColor3), o.TextStrokeTransparency) end
			s ..= string.format(" text=%q", o.Text)
		end
		if o:IsA("ImageLabel") or o:IsA("ImageButton") then
			s ..= " img=" .. (o.Image:gsub("rbxassetid://", "")) .. " ic=" .. hex(o.ImageColor3)
			if o.ImageTransparency ~= 0 then s ..= " it=" .. o.ImageTransparency end
			s ..= " " .. o.ScaleType.Name
		end
		if o:IsA("GuiButton") then s ..= string.format(" btn(auto=%s active=%s)", tostring(o.AutoButtonColor), tostring(o.Active)) end
		if o:IsA("ScrollingFrame") then s ..= string.format(" scroll(canvas=%s auto=%s vInset=%s hInset=%s bar=%d)", u2(o.CanvasSize), o.AutomaticCanvasSize.Name, o.VerticalScrollBarInset.Name, o.HorizontalScrollBarInset.Name, o.ScrollBarThickness) end
	elseif o:IsA("UICorner") then
		s ..= " r" .. tostring(o.CornerRadius)
	elseif o:IsA("UIStroke") then
		s ..= string.format(" %s t%g %s tr%.2g enabled=%s", hex(o.Color), o.Thickness, o.ApplyStrokeMode.Name, o.Transparency, tostring(o.Enabled))
	elseif o:IsA("UIGradient") then
		s ..= string.format(" rot=%g enabled=%s keys=%d", o.Rotation, tostring(o.Enabled), #o.Color.Keypoints)
	elseif o:IsA("UIPadding") then
		s ..= string.format(" L%s R%s T%s B%s", tostring(o.PaddingLeft), tostring(o.PaddingRight), tostring(o.PaddingTop), tostring(o.PaddingBottom))
	elseif o:IsA("UIScale") then
		s ..= " scale=" .. o.Scale
	elseif o:IsA("UISizeConstraint") then
		s ..= string.format(" min(%g,%g) max(%g,%g)", o.MinSize.X, o.MinSize.Y, o.MaxSize.X, o.MaxSize.Y)
	elseif o:IsA("UITextSizeConstraint") then
		s ..= string.format(" min=%d max=%d", o.MinTextSize, o.MaxTextSize)
	elseif o:IsA("UIAspectRatioConstraint") then
		s ..= string.format(" ratio=%.4g type=%s dom=%s", o.AspectRatio, o.AspectType.Name, o.DominantAxis.Name)
	elseif o:IsA("UIListLayout") then
		s ..= string.format(" %s pad=%s H=%s V=%s sort=%s", o.FillDirection.Name, tostring(o.Padding), o.HorizontalAlignment.Name, o.VerticalAlignment.Name, o.SortOrder.Name)
	elseif o:IsA("UIGridLayout") then
		s ..= string.format(" cell=%s pad=%s sort=%s", u2(o.CellSize), u2(o.CellPadding), o.SortOrder.Name)
	end
	local a = {}
	for k, v in o:GetAttributes() do table.insert(a, k .. "=" .. tostring(v)) end
	if #a > 0 then
		table.sort(a)
		s ..= " [" .. table.concat(a, ",") .. "]"
	end
	return s
end
local function walk(o: Instance, depth: number, maxDepth: number, out: { string })
	table.insert(out, string.rep("  ", depth) .. desc(o))
	if depth < maxDepth then
		for _, c in o:GetChildren() do walk(c, depth + 1, maxDepth, out) end
	end
end
_G.UiInv = { desc = desc, walk = walk }
return "UiInv installed"
