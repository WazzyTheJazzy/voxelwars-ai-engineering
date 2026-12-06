-- d41-121-play-signfix2.luau (world-builder, giant-pumpkin v2 drop 4.1 card-frames run, report 148; execute_luau with datamodel_type "Client" in a play session; needs _G.WB148 (d41-113); client-local; no place assert: it writes nothing to the place)
-- Replaces WB148.signfix (d41-119's version, which scaled the label text sizes by 0.6 and still truncated) with the cause's fix, client-side. d41-120 measured the running overlays: each Grower_<id>.Sign is a
-- SurfaceGui parented to the giant model, so Model:ScaleTo scales its PixelsPerStud (80 / the giant's scale: 48, 45, 41, 43 and 54 here), which shrinks its canvas to 243 to 322 px wide and its labels' heights
-- (23 to 40 px) below their text sizes (52, 32 and 44 px authored for an 800 x 600 canvas), so every label reports TextFits false and shows its first word and an ellipsis. signfix(true) sets each Sign's
-- PixelsPerStud to 800 / 6 = 133.3, so the 6 stud BedSign carries the template's 800 px width (an 800 x 400 canvas), whatever the giant's scale; signfix(false) puts back what ScaleTo had left. signFits() reads
-- every label's TextFits. A frame taken with signfix on shows the sign as it will read after that one-line fix in GrowerBeds; its file name says so. Nothing is written to the Edit datamodel.
local WB: any = (_G :: any).WB148
assert(WB, "install d41-113 first")
WB.signPpu = WB.signPpu or {}
function WB.signfix(on: boolean): string
	local fx = workspace:FindFirstChild("ClientFx")
	local gf = if fx then fx:FindFirstChild("Growers") else nil
	if gf == nil then
		return "no ClientFx.Growers"
	end
	local n = 0
	for _, m in gf:GetChildren() do
		local sign = m:FindFirstChild("Sign")
		if sign and sign:IsA("SurfaceGui") then
			if WB.signPpu[sign] == nil then
				WB.signPpu[sign] = sign.PixelsPerStud
			end
			sign.PixelsPerStud = if on then 800 / 6 else WB.signPpu[sign]
			n += 1
		end
	end
	return n .. " signs at PixelsPerStud " .. (if on then "133.3 (the 6 stud board carries the template's 800 px canvas)" else "as the giant's ScaleTo left them")
end
function WB.signFits(): string
	local fx = workspace:FindFirstChild("ClientFx")
	local gf = if fx then fx:FindFirstChild("Growers") else nil
	if gf == nil then
		return "no ClientFx.Growers"
	end
	local total, fit, lines = 0, 0, {}
	for _, m in gf:GetChildren() do
		local sign = m:FindFirstChild("Sign")
		local panel = if sign then sign:FindFirstChild("Panel") else nil
		if panel then
			for _, name in { "OwnerLabel", "GrowerMark", "DaysLabel" } do
				local l = panel:FindFirstChild(name)
				if l and l:IsA("TextLabel") then
					total += 1
					if l.TextFits then
						fit += 1
					end
					table.insert(lines, string.format("%s.%s %dx%d px, text %d px, bounds %dx%d, fits %s", m.Name, name, l.AbsoluteSize.X, l.AbsoluteSize.Y, l.TextSize, l.TextBounds.X, l.TextBounds.Y, tostring(l.TextFits)))
				end
			end
		end
	end
	return fit .. " of " .. total .. " labels fit: " .. table.concat(lines, "; ")
end
return "WB148.signfix and signFits ready"
