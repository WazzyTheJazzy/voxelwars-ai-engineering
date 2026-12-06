assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-123-hub-survey-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau, READ ONLY)
-- What the ad-capture cameras are planned from: every child of Workspace.Map.Hub (position, size, class), the Hub people rigs (name, FolkId, position), the Podium, and the instances the staging will clone
-- (ServerStorage.Templates.Pumpkin, ReplicatedStorage.Assets.PumpkinPreview, Assets.Ui.FolkSay). Writes nothing.
local out = {}
local function p(v: Vector3): string
	return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z)
end
local hub = workspace.Map.Hub
for _, c in hub:GetChildren() do
	if c:IsA("Model") then
		local cf, size = c:GetBoundingBox()
		table.insert(out, string.format("Hub/%s [Model] centre %s size %s children %d", c.Name, p(cf.Position), p(size), #c:GetChildren()))
	elseif c:IsA("BasePart") then
		table.insert(out, string.format("Hub/%s [%s] at %s size %s", c.Name, c.ClassName, p(c.Position), p(c.Size)))
	else
		table.insert(out, string.format("Hub/%s [%s] children %d", c.Name, c.ClassName, #c:GetChildren()))
	end
end
local people = hub:FindFirstChild("People")
if people then
	for _, m in people:GetChildren() do
		table.insert(out, string.format("People/%s FolkId=%s at %s", m.Name, tostring(m:GetAttribute("FolkId")), p(m:GetPivot().Position)))
	end
end
local pod = hub:FindFirstChild("Podium")
if pod then
	for _, d in pod:GetDescendants() do
		if d:IsA("BasePart") and (string.find(d.Name, "Step") or string.find(d.Name, "Plate") or string.find(d.Name, "Mark") or string.find(d.Name, "Bell")) then
			table.insert(out, string.format("Podium/%s at %s size %s", d:GetFullName():gsub("^Workspace%.Map%.Hub%.Podium%.", ""), p(d.Position), p(d.Size)))
		end
	end
end
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local t = SS:FindFirstChild("Templates")
table.insert(out, "ServerStorage.Templates: " .. (if t then table.concat((function() local n = {} for _, c in t:GetChildren() do table.insert(n, c.Name) end return n end)(), ", ") else "none"))
local assets = RS:FindFirstChild("Assets")
table.insert(out, "ReplicatedStorage.Assets: " .. (if assets then table.concat((function() local n = {} for _, c in assets:GetChildren() do table.insert(n, c.Name) end return n end)(), ", ") else "none"))
local ui = assets and assets:FindFirstChild("Ui")
local say = ui and ui:FindFirstChild("FolkSay")
if say then
	local d = {}
	for _, x in say:GetDescendants() do
		table.insert(d, x.Name .. ":" .. x.ClassName)
	end
	table.insert(out, string.format("Assets.Ui.FolkSay [%s] Size %s StudsOffset %s MaxDistance %s AlwaysOnTop %s LightInfluence %s; descendants %s", say.ClassName, tostring(say.Size), tostring(say.StudsOffset), tostring(say.MaxDistance), tostring(say.AlwaysOnTop), tostring(say.LightInfluence), table.concat(d, " ")))
end
return table.concat(out, "\n")
