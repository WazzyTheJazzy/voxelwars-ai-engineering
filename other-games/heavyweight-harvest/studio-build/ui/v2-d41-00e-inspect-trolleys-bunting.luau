-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): read-only. The growers' trolleys (S1's TrolleyCard
-- goes on one of their faces; the world-builder names the part and face), the Hub bunting colours (the backdrop's
-- pennants match them), and the people's heads (the FolkBadge and FolkSay offsets). Changes nothing.
local out = {}
local function hex(c: Color3): string return "#" .. c:ToHex() end
local hub = workspace.Map.Hub
local trolleys = hub:FindFirstChild("GrowerTrolleys", true)
if trolleys then
	table.insert(out, "GrowerTrolleys " .. trolleys:GetFullName() .. " " .. trolleys.ClassName)
	for _, d in trolleys:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(out, string.format("  %s %s size %s pos %s rot %s col %s mat %s", d.ClassName, d:GetFullName():gsub("^.-GrowerTrolleys%.", ""),
				tostring(d.Size), tostring(d.Position), tostring(d.Orientation), hex(d.Color), d.Material.Name))
		end
	end
else
	for _, d in hub:GetDescendants() do
		if string.find(string.lower(d.Name), "trolley") then
			table.insert(out, "found " .. d.ClassName .. " " .. d:GetFullName())
		end
	end
end
local decor = hub:FindFirstChild("Decor")
local colours: { [string]: number } = {}
if decor then
	for _, d in decor:GetDescendants() do
		if d:IsA("BasePart") and string.find(d:GetFullName(), "Bunting") then
			local k = hex(d.Color) .. " " .. d.Material.Name
			colours[k] = (colours[k] or 0) + 1
		end
	end
end
for k, n in colours do table.insert(out, "bunting colour " .. k .. " x" .. n) end
for _, name in { "Host", "Keeper", "Fairgoer1", "Fairgoer4" } do
	local rig = hub.People:FindFirstChild(name)
	local head = rig and rig:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		table.insert(out, string.format("%s head size %s pos %s pivot %s", name, tostring(head.Size), tostring(head.Position), tostring(rig:GetPivot().Position)))
	end
end
return table.concat(out, "\n")
