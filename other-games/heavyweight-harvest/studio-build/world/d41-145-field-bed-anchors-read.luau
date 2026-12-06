assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-145-field-bed-anchors-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau, READ ONLY)
-- The Prize beds and the walk's lanterns for the Lantern Night and tend frames: each PrizeBeds bed's Soil, TendAnchor, BedSign and the face direction (soil to anchor), every Lantern/Garland part of the field with its
-- position, and the FestivalField's direct children names. Writes nothing.
-- (Saved after the run, in the closing pass of this report: the code below is the call exactly as it was sent; the file was not written when the chunk ran.)
local field = workspace.Map.FestivalField
local out = {}
local function p(v: Vector3): string
	return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z)
end
local kids = {}
for _, c in field:GetChildren() do
	table.insert(kids, c.Name)
end
table.insert(out, "FestivalField children: " .. table.concat(kids, ", "))
for _, bed in field.PrizeBeds:GetChildren() do
	if bed:IsA("Model") then
		local soil, anchor, sign = bed:FindFirstChild("Soil"), bed:FindFirstChild("TendAnchor"), bed:FindFirstChild("BedSign")
		local face = if soil and anchor then ((anchor.Position - soil.Position) * Vector3.new(1, 0, 1)).Unit else Vector3.zero
		table.insert(out, string.format("%s: soil %s, anchor %s, sign %s, face direction (%.2f, %.2f), attrs BedIndex=%s", bed.Name, soil and p(soil.Position) or "?", anchor and p(anchor.Position) or "?", sign and p(sign.Position) or "?", face.X, face.Z, tostring(bed:GetAttribute("BedIndex"))))
	end
end
for _, d in field:GetDescendants() do
	if (d:IsA("BasePart") or d:IsA("Model")) and (string.find(d.Name, "Lantern") or string.find(d.Name, "Garland")) then
		local at = if d:IsA("BasePart") then d.Position else d:GetPivot().Position
		local lights = 0
		for _, x in d:GetDescendants() do
			if x:IsA("PointLight") then
				lights += 1
			end
		end
		table.insert(out, string.format("%s %s at %s lights %d", d.ClassName, d:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", ""), p(at), lights))
	end
end
return table.concat(out, "\n")
