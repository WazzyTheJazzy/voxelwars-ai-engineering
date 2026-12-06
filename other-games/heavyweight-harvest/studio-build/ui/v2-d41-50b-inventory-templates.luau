-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), read chunk 50b: the inventory of the world templates, read-only.
-- One line per GuiObject (class, sizes, colours, visibility, modifiers) and per text element (font, size, colour, stroke, words),
-- for the roots named in ROOTS. Run once per root list; nothing is written.
local RF = game:GetService("ReplicatedFirst")
local RS = game:GetService("ReplicatedStorage")
local ROOT_NAMES = { "FolkBadge", "FolkSay", "GrowerSign" } -- ReplicatedStorage.Assets.Ui
local out: { string } = {}
local function u(d: UDim2): string
	return string.format("{%g,%g|%g,%g}", d.X.Scale, d.X.Offset, d.Y.Scale, d.Y.Offset)
end
local function hex(c: Color3): string
	return "#" .. c:ToHex()
end
local function mods(node: Instance): string
	local parts: { string } = {}
	for _, c in node:GetChildren() do
		if c:IsA("UICorner") then
			table.insert(parts, string.format("Corner(%g,%g)", c.CornerRadius.Scale, c.CornerRadius.Offset))
		elseif c:IsA("UIStroke") then
			table.insert(parts, string.format("Stroke(%g,%s,t%.2f)", c.Thickness, hex(c.Color), c.Transparency))
		elseif c:IsA("UIGradient") then
			table.insert(parts, string.format("Gradient(%s>%s,r%g)", hex(c.Color.Keypoints[1].Value), hex(c.Color.Keypoints[#c.Color.Keypoints].Value), c.Rotation))
		elseif c:IsA("UIPadding") then
			table.insert(parts, string.format("Padding(%g,%g,%g,%g)", c.PaddingTop.Offset, c.PaddingRight.Offset, c.PaddingBottom.Offset, c.PaddingLeft.Offset))
		elseif c:IsA("UIListLayout") then
			table.insert(parts, string.format("List(%s,pad%g)", c.FillDirection.Name, c.Padding.Offset))
		elseif c:IsA("UIGridLayout") then
			table.insert(parts, "Grid")
		elseif c:IsA("UIScale") then
			table.insert(parts, string.format("Scale(%g)", c.Scale))
		elseif c:IsA("UISizeConstraint") then
			table.insert(parts, string.format("SizeC(%g,%g>%g,%g)", c.MinSize.X, c.MinSize.Y, c.MaxSize.X, c.MaxSize.Y))
		elseif c:IsA("UIAspectRatioConstraint") then
			table.insert(parts, string.format("Aspect(%g)", c.AspectRatio))
		elseif c:IsA("UITextSizeConstraint") then
			table.insert(parts, string.format("TextC(%d,%d)", c.MinTextSize, c.MaxTextSize))
		end
	end
	return table.concat(parts, ",")
end
local function describe(root: Instance)
	table.insert(out, "== " .. root:GetFullName())
	local function line(node: Instance)
		local rel = if node == root then "(root)" else node:GetFullName():sub(#root:GetFullName() + 2)
		if node:IsA("BillboardGui") then
			table.insert(out, string.format("%s | Billboard | Size=%s SizeOff=%s Studs=%s Max=%g Top=%s LightInf=%g Active=%s Enabled=%s", rel, u(node.Size), tostring(node.SizeOffset), tostring(node.StudsOffset), node.MaxDistance, tostring(node.AlwaysOnTop), node.LightInfluence, tostring(node.Active), tostring(node.Enabled)))
			return
		elseif node:IsA("LayerCollector") then
			local extra = ""
			if node:IsA("ScreenGui") then
				extra = string.format("Insets=%s IgnoreInset=%s Order=%d Reset=%s", node.ScreenInsets.Name, tostring(node.IgnoreGuiInset), node.DisplayOrder, tostring(node.ResetOnSpawn))
			elseif node:IsA("SurfaceGui") then
				extra = string.format("Face=%s Sizing=%s PPS=%g Canvas=%s LightInf=%g Bright=%g ZOff=%d", node.Face.Name, node.SizingMode.Name, node.PixelsPerStud, tostring(node.CanvasSize), node.LightInfluence, node.Brightness, node.ZOffset)
			end
			table.insert(out, string.format("%s | %s | %s Enabled=%s", rel, node.ClassName, extra, tostring(node.Enabled)))
			return
		end
		if not node:IsA("GuiObject") then
			return
		end
		local g = node :: GuiObject
		local parts = {
			rel,
			g.ClassName,
			"Z" .. g.ZIndex,
			"S" .. u(g.Size),
			"P" .. u(g.Position),
			string.format("A(%g,%g)", g.AnchorPoint.X, g.AnchorPoint.Y),
			string.format("bg %s t%.2f", hex(g.BackgroundColor3), g.BackgroundTransparency),
			if g.Visible then "vis" else "HIDDEN",
		}
		if g.AutomaticSize ~= Enum.AutomaticSize.None then
			table.insert(parts, "auto" .. g.AutomaticSize.Name)
		end
		if g:IsA("ImageLabel") or g:IsA("ImageButton") then
			table.insert(parts, string.format("img t%.2f %s", g.ImageTransparency, g.ScaleType.Name))
		end
		if g:IsA("TextLabel") or g:IsA("TextButton") then
			local t = g :: TextLabel
			local family = (t.FontFace.Family:match("([^/]+)%.json$")) or t.FontFace.Family
			table.insert(parts, string.format("TEXT %s/%s sz%d scaled=%s wrap=%s col %s strokeT%.2f%s xa=%s ya=%s trunc=%s %q", family, t.FontFace.Weight.Name, t.TextSize, tostring(t.TextScaled), tostring(t.TextWrapped), hex(t.TextColor3), t.TextStrokeTransparency, if t.TextStrokeTransparency < 1 then " " .. hex(t.TextStrokeColor3) else "", t.TextXAlignment.Name, t.TextYAlignment.Name, t.TextTruncate.Name, t.Text))
		end
		local m = mods(g)
		if m ~= "" then
			table.insert(parts, "[" .. m .. "]")
		end
		local attrs = g:GetAttributes()
		if next(attrs) ~= nil then
			local keys: { string } = {}
			for k in attrs do
				table.insert(keys, k)
			end
			table.sort(keys)
			local shown: { string } = {}
			for _, k in keys do
				table.insert(shown, k .. "=" .. tostring(attrs[k]))
			end
			table.insert(parts, "{" .. table.concat(shown, " ") .. "}")
		end
		table.insert(out, table.concat(parts, " | "))
	end
	line(root)
	for _, d in root:GetDescendants() do
		line(d)
	end
end
for _, name in ROOT_NAMES do
	local root = RS.Assets.Ui:FindFirstChild(name)
	if root then
		describe(root)
	else
		table.insert(out, "MISSING ReplicatedStorage.Assets.Ui." .. name)
	end
end
return table.concat(out, "\n")
