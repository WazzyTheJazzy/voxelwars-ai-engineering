-- d41-120-play-signs-read.luau (world-builder, giant-pumpkin v2 drop 4.1 card-frames run, report 148; execute_luau with datamodel_type "Client" in a play session; READ ONLY; no place assert: it writes nothing)
-- Why the growers' bed signs read "Bert's...", "Fair..." and "Tended 25...": what the overlay's SurfaceGui and labels measure in the running client, for every Grower_<id> under Workspace.ClientFx.Growers: the
-- SurfaceGui's Adornee size, SizingMode, PixelsPerStud, CanvasSize and AbsoluteSize, then the Panel and each label's AbsoluteSize, TextSize, the text, TextBounds (what the text needs) and TextFits. d41-118 read the
-- template and the server's sign in Edit; this reads the sized overlay as it draws.
local fx = workspace:FindFirstChild("ClientFx")
local gf = if fx then fx:FindFirstChild("Growers") else nil
if gf == nil then
	return "no ClientFx.Growers"
end
local out = {}
for _, m in gf:GetChildren() do
	local sign = m:FindFirstChild("Sign")
	if sign and sign:IsA("SurfaceGui") then
		local adornee = sign.Adornee
		table.insert(out, string.format("%s: Sign Adornee %s size (%.1f, %.1f, %.2f), SizingMode %s, PixelsPerStud %s, CanvasSize (%.0f, %.0f), AbsoluteSize (%.0f, %.0f), Face %s", m.Name, if adornee then adornee:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", "") else "nil", if adornee and adornee:IsA("BasePart") then adornee.Size.X else 0, if adornee and adornee:IsA("BasePart") then adornee.Size.Y else 0, if adornee and adornee:IsA("BasePart") then adornee.Size.Z else 0, tostring(sign.SizingMode), tostring(sign.PixelsPerStud), sign.CanvasSize.X, sign.CanvasSize.Y, sign.AbsoluteSize.X, sign.AbsoluteSize.Y, tostring(sign.Face)))
		local panel = sign:FindFirstChild("Panel")
		if panel and panel:IsA("GuiObject") then
			table.insert(out, string.format("  Panel AbsoluteSize (%.0f, %.0f)", panel.AbsoluteSize.X, panel.AbsoluteSize.Y))
			for _, name in { "OwnerLabel", "GrowerMark", "DaysLabel" } do
				local l = panel:FindFirstChild(name)
				if l and l:IsA("TextLabel") then
					table.insert(out, string.format("  %s AbsoluteSize (%.0f, %.0f), TextSize %d, text %q, TextBounds (%.0f, %.0f), TextFits %s", name, l.AbsoluteSize.X, l.AbsoluteSize.Y, l.TextSize, l.Text, l.TextBounds.X, l.TextBounds.Y, tostring(l.TextFits)))
				end
			end
		end
	end
end
return table.concat(out, "\n")
