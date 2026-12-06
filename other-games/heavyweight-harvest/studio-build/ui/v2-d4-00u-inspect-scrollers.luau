-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), read-only chunk 00u (Edit): the five ScrollingFrames under
-- StarterGui before the scrollbar-inset fix (Game Master's request: the Seeds cards flicker between two sizes when the 6 px bar
-- shows and hides). For each: direction, insets, bar, canvas, its UIPadding and layout, and the first child's sizing. Writes nothing.
local SG = game:GetService("StarterGui")
local out = {}
local function u2(u: UDim2): string
	return string.format("{%.4g,%g,%.4g,%g}", u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset)
end
local function ud(u: UDim): string
	return string.format("%.4g,%g", u.Scale, u.Offset)
end
for _, s in SG:GetDescendants() do
	if s:IsA("ScrollingFrame") then
		table.insert(out, string.format("%s dir=%s hInset=%s vInset=%s bar=%d img=%s auto=%s canvas=%s P=%s S=%s abs=%s clip=%s elastic=%s",
			s:GetFullName(), s.ScrollingDirection.Name, s.HorizontalScrollBarInset.Name, s.VerticalScrollBarInset.Name, s.ScrollBarThickness,
			tostring(s.ScrollBarImageTransparency), s.AutomaticCanvasSize.Name, u2(s.CanvasSize), u2(s.Position), u2(s.Size),
			tostring(s.AbsoluteSize), tostring(s.ClipsDescendants), s.ElasticBehavior.Name))
		for _, c in s:GetChildren() do
			if c:IsA("UIPadding") then
				table.insert(out, string.format("  UIPadding %s T=%s B=%s L=%s R=%s", c.Name, ud(c.PaddingTop), ud(c.PaddingBottom), ud(c.PaddingLeft), ud(c.PaddingRight)))
			elseif c:IsA("UIListLayout") or c:IsA("UIGridLayout") then
				local extra = if c:IsA("UIListLayout") then " fill=" .. c.FillDirection.Name .. " pad=" .. ud(c.Padding) .. " H=" .. c.HorizontalAlignment.Name .. " V=" .. c.VerticalAlignment.Name else ""
				table.insert(out, "  " .. c.ClassName .. " " .. c.Name .. extra)
			elseif c:IsA("UIBase") then
				table.insert(out, "  " .. c.ClassName .. " " .. c.Name)
			end
		end
		local shown = 0
		for _, c in s:GetChildren() do
			if c:IsA("GuiObject") then
				shown += 1
				if shown <= 2 then
					local ar = c:FindFirstChildOfClass("UIAspectRatioConstraint")
					local sz = c:FindFirstChildOfClass("UISizeConstraint")
					table.insert(out, string.format("  child %s (%s) S=%s vis=%s%s%s", c.Name, c.ClassName, u2(c.Size), tostring(c.Visible),
						if ar then string.format(" AR=%.4g %s %s", ar.AspectRatio, ar.AspectType.Name, ar.DominantAxis.Name) else "",
						if sz then string.format(" size min(%g,%g) max(%g,%g)", sz.MinSize.X, sz.MinSize.Y, sz.MaxSize.X, sz.MaxSize.Y) else ""))
				end
			end
		end
		table.insert(out, "  children (GuiObject): " .. shown)
	end
end
return table.concat(out, "\n")
