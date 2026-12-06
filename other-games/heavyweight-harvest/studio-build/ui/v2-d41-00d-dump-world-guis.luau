-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): read-only. Dumps the world GUIs 4.1 copies or
-- matches: Bed1.BedSign.SignGui (GrowerSign copies its canvas), Podium Plate1.PlateGui (the SunHat mark and
-- GrowerMark), the billboard templates PlaceTag and RipeBeacon, and the bubble's StallButton and FindSeedsButton (the
-- TalkButton's kit). Changes nothing.
local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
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
		s ..= string.format(" font %s ts %d col %s scaled %s wrap %s xa %s ya %s trunc %s text %q", fontOf(inst), inst.TextSize, hex(inst.TextColor3),
			tostring(inst.TextScaled), tostring(inst.TextWrapped), inst.TextXAlignment.Name, inst.TextYAlignment.Name, inst.TextTruncate.Name, inst.Text)
		if inst.TextStrokeTransparency < 1 then s ..= " stroke " .. inst.TextStrokeTransparency end
	end
	if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
		s ..= " img " .. inst.Image .. " imgcol " .. hex(inst.ImageColor3) .. "@" .. inst.ImageTransparency .. " scale " .. inst.ScaleType.Name
	end
	if inst:IsA("SurfaceGui") then
		s ..= string.format(" face %s sizing %s canvas %s pps %g light %g bright %g aot %s zoff %g maxd %g enabled %s",
			inst.Face.Name, inst.SizingMode.Name, tostring(inst.CanvasSize), inst.PixelsPerStud, inst.LightInfluence, inst.Brightness,
			tostring(inst.AlwaysOnTop), inst.ZOffset, inst.MaxDistance, tostring(inst.Enabled))
	end
	if inst:IsA("BillboardGui") then
		s ..= string.format(" size %s sizeoff %s studsoff %s studsoffws %s extoff %s light %g bright %g aot %s maxd %g active %s enabled %s",
			udim2(inst.Size), tostring(inst.SizeOffset), tostring(inst.StudsOffset), tostring(inst.StudsOffsetWorldSpace), tostring(inst.ExtentsOffset),
			inst.LightInfluence, inst.Brightness, tostring(inst.AlwaysOnTop), inst.MaxDistance, tostring(inst.Active), tostring(inst.Enabled))
	end
	if inst:IsA("UICorner") then s ..= " r " .. tostring(inst.CornerRadius) end
	if inst:IsA("UIStroke") then s ..= " " .. hex(inst.Color) .. " t" .. inst.Thickness .. "@" .. inst.Transparency .. " " .. inst.ApplyStrokeMode.Name .. " " .. inst.LineJoinMode.Name end
	if inst:IsA("UIGradient") then
		local ks = {}
		for _, k in inst.Color.Keypoints do table.insert(ks, string.format("%.2f:%s", k.Time, hex(k.Value))) end
		s ..= " rot " .. inst.Rotation .. " " .. table.concat(ks, " ")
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
local map = workspace.Map
local bedSign = map.FestivalField.PrizeBeds.Bed1.BedSign
line(0, string.format("BedSign %s size %s cframe %s", bedSign.ClassName, tostring(bedSign.Size), tostring(bedSign.CFrame)))
dump(bedSign.SignGui, 0)
dump(map.Hub.Podium.Plate1.PlateGui, 0)
dump(RS.Assets.Ui.PlaceTag, 0)
dump(RS.Assets.Ui.RipeBeacon, 0)
dump(SG.ActionGui.Bubble.Buttons.StallButton, 0)
dump(SG.ActionGui.Bubble.Buttons.FindSeedsButton, 0)
local buttons = SG.ActionGui.Bubble.Buttons
local names = {}
for _, b in buttons:GetChildren() do table.insert(names, b.ClassName .. " " .. b.Name .. (if b:IsA("GuiObject") then " lo " .. b.LayoutOrder .. (if b.Visible then "" else " hidden") else "")) end
line(0, "Bubble.Buttons children: " .. table.concat(names, "; "))
return table.concat(out, "\n")
