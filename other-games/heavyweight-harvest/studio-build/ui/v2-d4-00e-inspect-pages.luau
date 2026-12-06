local function u2(u) return string.format("{%.4g,%g,%.4g,%g}", u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset) end
local function hex(c) return "#" .. c:ToHex() end
local function desc(o)
	local s = o.ClassName .. " " .. o.Name
	if o:IsA("GuiObject") then
		s ..= " P" .. u2(o.Position) .. " S" .. u2(o.Size)
		if o.AnchorPoint ~= Vector2.zero then s ..= string.format(" A(%g,%g)", o.AnchorPoint.X, o.AnchorPoint.Y) end
		if not o.Visible then s ..= " HIDDEN" end
		s ..= " Z" .. o.ZIndex
		if o.BackgroundTransparency < 1 then s ..= " bg" .. hex(o.BackgroundColor3) .. "@" .. string.format("%.2g", o.BackgroundTransparency) end
		if o:IsA("TextLabel") or o:IsA("TextButton") then
			local fam = o.FontFace.Family:match("([%w]+)%.json") or o.FontFace.Family
			s ..= string.format(" font=%s/%s sz=%d scaled=%s wrap=%s col=%s text=%q", fam, o.FontFace.Weight.Name, o.TextSize, tostring(o.TextScaled), tostring(o.TextWrapped), hex(o.TextColor3), o.Text)
			if o.TextXAlignment ~= Enum.TextXAlignment.Center then s ..= " X" .. o.TextXAlignment.Name end
		end
		if o:IsA("ImageLabel") or o:IsA("ImageButton") then
			if o.Image ~= "" then s ..= " img=" .. o.Image:gsub("rbxassetid://", "") end
			if o.ImageTransparency > 0 then s ..= " it=" .. o.ImageTransparency end
		end
		if o:IsA("ScrollingFrame") then s ..= string.format(" canvas=%s barT=%d auto=%s dir=%s barImg=%s", tostring(o.CanvasSize), o.ScrollBarThickness, o.AutomaticCanvasSize.Name, o.ScrollingDirection.Name, hex(o.ScrollBarImageColor3)) end
	elseif o:IsA("UIAspectRatioConstraint") then s ..= string.format(" AR=%.4g %s %s", o.AspectRatio, o.AspectType.Name, o.DominantAxis.Name)
	elseif o:IsA("UISizeConstraint") then s ..= string.format(" min(%g,%g) max(%g,%g)", o.MinSize.X, o.MinSize.Y, o.MaxSize.X, o.MaxSize.Y)
	elseif o:IsA("UITextSizeConstraint") then s ..= string.format(" %d-%d", o.MinTextSize, o.MaxTextSize)
	elseif o:IsA("UICorner") then s ..= " r" .. tostring(o.CornerRadius)
	elseif o:IsA("UIStroke") then s ..= string.format(" %s t%g %s", hex(o.Color), o.Thickness, o.ApplyStrokeMode.Name)
	elseif o:IsA("UIScale") then s ..= " " .. o.Scale
	elseif o:IsA("UIListLayout") then s ..= string.format(" %s pad=%s H=%s V=%s", o.FillDirection.Name, tostring(o.Padding), o.HorizontalAlignment.Name, o.VerticalAlignment.Name)
	elseif o:IsA("UIPadding") then s ..= string.format(" L%s R%s T%s B%s", tostring(o.PaddingLeft), tostring(o.PaddingRight), tostring(o.PaddingTop), tostring(o.PaddingBottom))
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
local p = game.StarterGui.SatchelGui.Satchel.Pages
walk(p.IndexPage, 0, 1)
walk(p.IndexPage.Rows, 0, 1)
walk(p.IndexPage.Rows.RowTemplate, 0, 2)
walk(p.RibbonsPage, 0, 1)
walk(p.RibbonsPage.Ladder, 0, 1)
walk(p.RibbonsPage.Ladder:GetChildren()[2], 0, 2)
walk(p.RibbonsPage.Heaviest, 0, 2)
walk(game.StarterGui.SatchelGui.Satchel.Face, 0, 2)
return table.concat(out, "\n")
