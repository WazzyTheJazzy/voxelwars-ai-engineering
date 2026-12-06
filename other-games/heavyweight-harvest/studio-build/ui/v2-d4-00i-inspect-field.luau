local ff = workspace.Map:FindFirstChild("FestivalField")
if not ff then return "no FestivalField" end
local out = { "Map Layout=" .. tostring(workspace.Map:GetAttribute("Layout")) .. " FF Status=" .. tostring(ff:GetAttribute("Status")) }
local function v(x) return string.format("(%.2f, %.2f, %.2f)", x.X, x.Y, x.Z) end
local function info(o)
	local s = o:GetFullName():gsub("Workspace.Map.FestivalField.", "") .. " " .. o.ClassName
	if o:IsA("BasePart") then
		s ..= " pos" .. v(o.Position) .. " size" .. v(o.Size) .. " look" .. v(o.CFrame.LookVector) .. " up" .. v(o.CFrame.UpVector)
		s ..= " col=#" .. o.Color:ToHex() .. " mat=" .. o.Material.Name
	end
	local a = {}
	for k, val in o:GetAttributes() do table.insert(a, k .. "=" .. tostring(val)) end
	if #a > 0 then s ..= " [" .. table.concat(a, ",") .. "]" end
	local kids = {}
	for _, c in o:GetChildren() do table.insert(kids, c.Name .. ":" .. c.ClassName) end
	if #kids > 0 and #kids < 12 then s ..= " {" .. table.concat(kids, ", ") .. "}" end
	return s
end
for _, c in ff:GetChildren() do
	table.insert(out, info(c))
end
local ent = ff:FindFirstChild("Entrance")
if ent then for _, c in ent:GetChildren() do table.insert(out, "  " .. info(c)) end end
local beds = ff:FindFirstChild("PrizeBeds")
if beds then
	for _, b in beds:GetChildren() do
		table.insert(out, "  " .. info(b))
		local sign = b:FindFirstChild("BedSign")
		if sign then table.insert(out, "    " .. info(sign)) end
		local ta = b:FindFirstChild("TendAnchor")
		if ta then table.insert(out, "    " .. info(ta)) end
	end
end
for _, name in { "WeekRaceBoard", "PrizeRaceBoard" } do
	local board = ff:FindFirstChild(name)
	if board then
		for _, c in board:GetChildren() do table.insert(out, "  " .. info(c)) end
	end
end
return table.concat(out, "\n")
