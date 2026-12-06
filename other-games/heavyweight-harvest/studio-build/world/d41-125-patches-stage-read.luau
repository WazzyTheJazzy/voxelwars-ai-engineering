assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-125-patches-stage-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau, READ ONLY)
-- Where the three-looks frame can stand: every patch (Workspace.Map.Patches, MorePatches) with its Soil, PromptAnchor and sign, and the weigh stage's parts (scale, plinth, camera mark). Writes nothing.
local out = {}
local function p(v: Vector3): string
	return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z)
end
for _, zoneName in { "Patches", "MorePatches" } do
	local zone = workspace.Map:FindFirstChild(zoneName)
	if zone then
		for _, c in zone:GetChildren() do
			local attrs = {}
			for k, v in c:GetAttributes() do
				table.insert(attrs, k .. "=" .. tostring(v))
			end
			table.sort(attrs)
			if c:IsA("Model") then
				local cf, size = c:GetBoundingBox()
				table.insert(out, string.format("%s/%s [Model] centre %s size %s %s", zoneName, c.Name, p(cf.Position), p(size), table.concat(attrs, " ")))
				for _, d in c:GetDescendants() do
					if d:IsA("BasePart") and (d.Name == "Soil" or d.Name == "PromptAnchor" or string.find(d.Name, "Sign")) then
						table.insert(out, string.format("    %s at %s size %s", d.Name, p(d.Position), p(d.Size)))
					end
				end
			elseif c:IsA("BasePart") then
				table.insert(out, string.format("%s/%s [%s] at %s size %s %s", zoneName, c.Name, c.ClassName, p(c.Position), p(c.Size), table.concat(attrs, " ")))
			else
				table.insert(out, string.format("%s/%s [%s] children %d", zoneName, c.Name, c.ClassName, #c:GetChildren()))
			end
		end
	end
end
local stage = workspace.Map.Hub.WeighStage
for _, d in stage:GetDescendants() do
	if d:IsA("BasePart") then
		table.insert(out, string.format("WeighStage/%s at %s size %s", d:GetFullName():gsub("^Workspace%.Map%.Hub%.WeighStage%.", ""), p(d.Position), p(d.Size)))
	end
end
return table.concat(out, "\n")
