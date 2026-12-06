assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-111-field-layout-read.luau (world-builder, giant-pumpkin v2 drop 4.1 card-frames run, report 148; Edit via execute_luau; READ ONLY)
-- The Prize Pumpkin Field as built, for framing the card frames: every direct child and grandchild of Workspace.Map.FestivalField that is a BasePart or Model, with its class, centre and size (bounding box for a
-- Model), CanCollide and Transparency; the PrizeBed models' children; and the PumpkinPreview template's extents (the giants are copies of it). Nothing is changed.
local field = workspace.Map.FestivalField
local out = {}
local function line(inst: Instance, depth: number)
	local pos, size
	if inst:IsA("BasePart") then
		pos, size = inst.Position, inst.Size
	elseif inst:IsA("Model") then
		local cf, sz = inst:GetBoundingBox()
		pos, size = cf.Position, sz
	else
		return
	end
	table.insert(out, string.format("%s%s (%s) centre (%.1f, %.1f, %.1f) size (%.1f, %.1f, %.1f)%s", string.rep("  ", depth), inst.Name, inst.ClassName, pos.X, pos.Y, pos.Z, size.X, size.Y, size.Z,
		if inst:IsA("BasePart") then string.format(" cc=%s tr=%.1f", tostring(inst.CanCollide), inst.Transparency) else ""))
end
for _, c in field:GetChildren() do
	line(c, 0)
	if c:IsA("Folder") or c:IsA("Model") then
		for _, g in c:GetChildren() do
			line(g, 1)
			if c.Name == "PrizeBeds" and g:IsA("Model") and (g.Name == "Bed1" or g.Name == "Bed4") then
				for _, p in g:GetChildren() do
					line(p, 2)
				end
			end
		end
	end
end
local tpl = game:GetService("ReplicatedStorage"):FindFirstChild("Assets") and game:GetService("ReplicatedStorage").Assets:FindFirstChild("PumpkinPreview")
if tpl and tpl:IsA("Model") then
	local cf, sz = tpl:GetBoundingBox()
	table.insert(out, string.format("PumpkinPreview template: bounding box size (%.2f, %.2f, %.2f), pivot offset from box centre (%.2f, %.2f, %.2f), children: %s", sz.X, sz.Y, sz.Z,
		(tpl:GetPivot().Position - cf.Position).X, (tpl:GetPivot().Position - cf.Position).Y, (tpl:GetPivot().Position - cf.Position).Z, (function() local t = {} for _, c in tpl:GetChildren() do table.insert(t, c.Name .. ":" .. c.ClassName) end return table.concat(t, ", ") end)()))
end
return table.concat(out, "\n")
