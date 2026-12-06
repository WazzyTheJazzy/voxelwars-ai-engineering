-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): read-only. How far the people's hats (everyday and the
-- parked Halloween CostumeHats) rise above their heads, so FolkBadge and FolkSay float clear of them. Changes nothing.
local out = {}
local function topOf(inst: Instance): number?
	local top: number? = nil
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") then
			local y = d.Position.Y + d.Size.Y / 2
			top = if top then math.max(top, y) else y
		end
	end
	if inst:IsA("BasePart") then
		local y = inst.Position.Y + inst.Size.Y / 2
		top = if top then math.max(top, y) else y
	end
	return top
end
for _, rig in workspace.Map.Hub.People:GetChildren() do
	local head = rig:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		local headTop = head.Position.Y + head.Size.Y / 2
		local parts = {}
		for _, acc in rig:GetChildren() do
			if acc:IsA("Accessory") then
				local t = topOf(acc)
				table.insert(parts, string.format("%s +%.2f", acc.Name, (t or headTop) - headTop))
			end
		end
		table.insert(out, string.format("%s head centre %.2f top %.2f; %s", rig.Name, head.Position.Y, headTop, table.concat(parts, ", ")))
	end
end
local parked = game:GetService("ServerStorage"):FindFirstChild("SeasonParked")
if parked then
	for _, piece in parked:GetChildren() do
		if string.find(piece.Name, "Costume") or string.find(piece.Name, "Hat") then
			local handle = piece:FindFirstChildWhichIsA("BasePart", true)
			table.insert(out, string.format("parked %s (%s) from %s: handle size %s", piece.Name, piece.ClassName,
				tostring(piece:GetAttribute("ParkedFrom")), handle and tostring(handle.Size) or "?"))
		end
	end
end
return table.concat(out, "\n")
