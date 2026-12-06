local out = {}
table.insert(out, string.format("GameId %d PlaceId %d", game.GameId, game.PlaceId))
local RF = game:GetService("ReplicatedFirst")
table.insert(out, "ReplicatedFirst children:")
for _, c in RF:GetChildren() do table.insert(out, "  " .. c.ClassName .. " " .. c.Name) end
for k, v in RF:GetAttributes() do table.insert(out, "  attr " .. k .. "=" .. tostring(v)) end
local RS = game:GetService("ReplicatedStorage")
local assets = RS:FindFirstChild("Assets")
table.insert(out, "Assets children:")
if assets then
	for _, c in assets:GetChildren() do
		table.insert(out, "  " .. c.ClassName .. " " .. c.Name .. " (" .. #c:GetChildren() .. ")")
	end
	local ui = assets:FindFirstChild("Ui")
	if ui then
		table.insert(out, "Assets.Ui:")
		for _, c in ui:GetChildren() do table.insert(out, "  " .. c.ClassName .. " " .. c.Name .. " desc " .. #c:GetDescendants()) end
	end
	local people = assets:FindFirstChild("People")
	if people then
		table.insert(out, "Assets.People:")
		for _, c in people:GetChildren() do table.insert(out, "  " .. c.ClassName .. " " .. c.Name .. " desc " .. #c:GetDescendants()) end
	end
end
local SG = game:GetService("StarterGui")
table.insert(out, "StarterGui:")
for _, c in SG:GetChildren() do table.insert(out, "  " .. c.ClassName .. " " .. c.Name .. " desc " .. #c:GetDescendants()) end
local SS = game:GetService("ServerStorage")
for k, v in SS:GetAttributes() do table.insert(out, "  ServerStorage attr " .. k .. "=" .. tostring(v)) end
table.insert(out, "os.time " .. os.time())
return table.concat(out, "\n")
