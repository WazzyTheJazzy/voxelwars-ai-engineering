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
		end
		if o:IsA("ScrollingFrame") then s ..= string.format(" canvas=%s barT=%d auto=%s dir=%s", tostring(o.CanvasSize), o.ScrollBarThickness, o.AutomaticCanvasSize.Name, o.ScrollingDirection.Name) end
		s ..= string.format(" abs=%dx%d@%d,%d", o.AbsoluteSize.X, o.AbsoluteSize.Y, o.AbsolutePosition.X, o.AbsolutePosition.Y)
	elseif o:IsA("UIAspectRatioConstraint") then s ..= string.format(" AR=%.4g %s %s", o.AspectRatio, o.AspectType.Name, o.DominantAxis.Name)
	elseif o:IsA("UISizeConstraint") then s ..= string.format(" min(%g,%g) max(%g,%g)", o.MinSize.X, o.MinSize.Y, o.MaxSize.X, o.MaxSize.Y)
	elseif o:IsA("UITextSizeConstraint") then s ..= string.format(" %d-%d", o.MinTextSize, o.MaxTextSize)
	elseif o:IsA("UICorner") then s ..= " r" .. tostring(o.CornerRadius)
	elseif o:IsA("UIStroke") then s ..= string.format(" %s t%g %s", hex(o.Color), o.Thickness, o.ApplyStrokeMode.Name)
	elseif o:IsA("UIScale") then s ..= " " .. o.Scale
	elseif o:IsA("UIListLayout") then s ..= string.format(" %s pad=%s H=%s V=%s", o.FillDirection.Name, tostring(o.Padding), o.HorizontalAlignment.Name, o.VerticalAlignment.Name)
	elseif o:IsA("UIGradient") then
		local kp = {}
		for _, k in o.Color.Keypoints do table.insert(kp, string.format("%.2g:%s", k.Time, hex(k.Value))) end
		s ..= " rot" .. o.Rotation .. " " .. table.concat(kp, " ")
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
local cam = workspace.CurrentCamera
table.insert(out, "viewport " .. tostring(cam.ViewportSize))
local s = game.StarterGui.SatchelGui.Satchel
walk(s, 0, 1)
walk(s.Tabs, 0, 1)
walk(s.Tabs.RibbonsTab, 0, 3)
walk(s.Pages, 0, 1)
walk(s.CloseButton, 0, 2)
return table.concat(out, "\n")
