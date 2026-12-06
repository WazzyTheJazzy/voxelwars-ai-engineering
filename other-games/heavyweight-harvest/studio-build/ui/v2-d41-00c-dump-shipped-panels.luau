-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): read-only. Dumps the shipped look of the panel,
-- banner and chip templates (MomentGui.NoticeCard, MomentGui.PrizeBanner, HudGui.EventChip) so 4.1 reuses the same
-- colours, fonts, strokes, corners and painted kit. Changes nothing.
local SG = game:GetService("StarterGui")
local function hex(c: Color3): string return "#" .. c:ToHex() end
local function udim2(u: UDim2): string
	return string.format("{%.4g,%g,%.4g,%g}", u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset)
end
local function fontOf(t: any): string
	local ok, f = pcall(function() return t.FontFace end)
	if ok and f then return tostring(f.Family):match("([^/]+)%.json$") .. "/" .. f.Weight.Name end
	return tostring(t.Font)
end
local out = {}
local function line(depth: number, s: string) table.insert(out, string.rep("  ", depth) .. s) end
local function dump(inst: Instance, depth: number)
	local c = inst.ClassName
	local s = c .. " " .. inst.Name
	if inst:IsA("GuiObject") then
		s ..= " size " .. udim2(inst.Size) .. " pos " .. udim2(inst.Position)
		if inst.AnchorPoint ~= Vector2.zero then s ..= string.format(" ap (%g,%g)", inst.AnchorPoint.X, inst.AnchorPoint.Y) end
		s ..= " bg " .. hex(inst.BackgroundColor3) .. "@" .. string.format("%g", inst.BackgroundTransparency) .. " z" .. inst.ZIndex
		if not inst.Visible then s ..= " HIDDEN" end
		if inst.Rotation ~= 0 then s ..= " rot " .. inst.Rotation end
		if inst.AutomaticSize ~= Enum.AutomaticSize.None then s ..= " auto " .. inst.AutomaticSize.Name end
		if inst.LayoutOrder ~= 0 then s ..= " lo " .. inst.LayoutOrder end
	end
	if inst:IsA("TextLabel") or inst:IsA("TextButton") then
		s ..= string.format(" font %s ts %d col %s scaled %s wrap %s xa %s ya %s text %q", fontOf(inst), inst.TextSize, hex(inst.TextColor3),
			tostring(inst.TextScaled), tostring(inst.TextWrapped), inst.TextXAlignment.Name, inst.TextYAlignment.Name, inst.Text)
		if inst.TextStrokeTransparency < 1 then s ..= " stroke " .. inst.TextStrokeTransparency end
	end
	if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
		s ..= " img " .. inst.Image .. " imgcol " .. hex(inst.ImageColor3) .. "@" .. inst.ImageTransparency .. " scale " .. inst.ScaleType.Name
	end
	if inst:IsA("UICorner") then s ..= " r " .. tostring(inst.CornerRadius) end
	if inst:IsA("UIStroke") then s ..= " " .. hex(inst.Color) .. " t" .. inst.Thickness .. "@" .. inst.Transparency .. " " .. inst.ApplyStrokeMode.Name .. " " .. inst.LineJoinMode.Name end
	if inst:IsA("UIGradient") then
		local ks = {}
		for _, k in inst.Color.Keypoints do table.insert(ks, string.format("%.2f:%s", k.Time, hex(k.Value))) end
		s ..= " rot " .. inst.Rotation .. " " .. table.concat(ks, " ")
		local ts = {}
		for _, k in inst.Transparency.Keypoints do table.insert(ts, string.format("%.2f:%.2f", k.Time, k.Value)) end
		s ..= " tr " .. table.concat(ts, " ")
	end
	if inst:IsA("UIAspectRatioConstraint") then s ..= " ar " .. inst.AspectRatio .. " " .. inst.AspectType.Name .. " " .. inst.DominantAxis.Name end
	if inst:IsA("UISizeConstraint") then s ..= " min " .. tostring(inst.MinSize) .. " max " .. tostring(inst.MaxSize) end
	if inst:IsA("UITextSizeConstraint") then s ..= " min " .. inst.MinTextSize .. " max " .. inst.MaxTextSize end
	if inst:IsA("UIScale") then s ..= " scale " .. inst.Scale end
	if inst:IsA("UIPadding") then s ..= string.format(" pad L%s R%s T%s B%s", tostring(inst.PaddingLeft), tostring(inst.PaddingRight), tostring(inst.PaddingTop), tostring(inst.PaddingBottom)) end
	if inst:IsA("UIListLayout") then s ..= " " .. inst.FillDirection.Name .. " pad " .. tostring(inst.Padding) .. " h " .. inst.HorizontalAlignment.Name .. " v " .. inst.VerticalAlignment.Name .. " sort " .. inst.SortOrder.Name end
	local attrs = {}
	for k, v in inst:GetAttributes() do table.insert(attrs, k .. "=" .. tostring(v)) end
	if #attrs > 0 then s ..= " [" .. table.concat(attrs, ", ") .. "]" end
	line(depth, s)
	for _, child in inst:GetChildren() do dump(child, depth + 1) end
end
for _, path in { { "MomentGui", "NoticeCard" }, { "MomentGui", "PrizeBanner" }, { "HudGui", "EventChip" } } do
	local cur: Instance = SG
	for _, name in path do cur = cur:FindFirstChild(name) :: Instance end
	dump(cur, 0)
end
local moment = SG.MomentGui
line(0, string.format("MomentGui: IgnoreGuiInset %s ScreenInsets %s DisplayOrder %d ResetOnSpawn %s ZIndexBehavior %s", tostring(moment.IgnoreGuiInset), moment.ScreenInsets.Name, moment.DisplayOrder, tostring(moment.ResetOnSpawn), moment.ZIndexBehavior.Name))
local hud = SG.HudGui
line(0, string.format("HudGui: IgnoreGuiInset %s ScreenInsets %s DisplayOrder %d ResetOnSpawn %s ZIndexBehavior %s", tostring(hud.IgnoreGuiInset), hud.ScreenInsets.Name, hud.DisplayOrder, tostring(hud.ResetOnSpawn), hud.ZIndexBehavior.Name))
return table.concat(out, "\n")
