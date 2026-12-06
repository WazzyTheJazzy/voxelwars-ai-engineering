local ff = workspace.Map.FestivalField
local out = {}
for k = 1, 6 do
	local bed = ff.PrizeBeds["Bed" .. k]
	local s = bed.BedSign :: BasePart
	local a = bed:FindFirstChild("TendAnchor") :: BasePart?
	local lv = s.CFrame.LookVector
	out[#out + 1] = string.format("Bed%d sign pos (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f) look (%.2f, %.2f, %.2f) bottom y %.2f top y %.2f | anchor %s",
		k, s.Position.X, s.Position.Y, s.Position.Z, s.Size.X, s.Size.Y, s.Size.Z, lv.X, lv.Y, lv.Z, s.Position.Y - s.Size.Y / 2, s.Position.Y + s.Size.Y / 2,
		a and string.format("(%.1f, %.1f, %.1f)", a.Position.X, a.Position.Y, a.Position.Z) or "none")
end
local walk = ff:FindFirstChild("BedWalk", true) :: BasePart?
if walk then
	out[#out + 1] = string.format("BedWalk %s pos (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f) top %.2f z %.2f..%.2f", walk:GetFullName(), walk.Position.X, walk.Position.Y, walk.Position.Z, walk.Size.X, walk.Size.Y, walk.Size.Z, walk.Position.Y + walk.Size.Y / 2, walk.Position.Z - walk.Size.Z / 2, walk.Position.Z + walk.Size.Z / 2)
end
local soil = ff.PrizeBeds.Bed1:FindFirstChild("Soil", true) :: BasePart?
if soil then out[#out + 1] = string.format("Bed1 Soil pos (%.1f, %.2f, %.1f) size (%.1f, %.2f, %.1f)", soil.Position.X, soil.Position.Y, soil.Position.Z, soil.Size.X, soil.Size.Y, soil.Size.Z) end
local fence = ff.PrizeBeds.Bed1:FindFirstChild("BedFence", true)
if fence and fence:IsA("BasePart") then out[#out + 1] = string.format("Bed1 BedFence pos (%.1f, %.2f, %.1f) size (%.1f, %.2f, %.1f)", fence.Position.X, fence.Position.Y, fence.Position.Z, fence.Size.X, fence.Size.Y, fence.Size.Z) end
local g = ff.PrizeBeds.Bed1.BedSign.SignGui
out[#out + 1] = "SignGui face " .. g.Face.Name .. " pps " .. g.PixelsPerStud .. " abs " .. tostring(g.AbsoluteSize)
return table.concat(out, "\n")