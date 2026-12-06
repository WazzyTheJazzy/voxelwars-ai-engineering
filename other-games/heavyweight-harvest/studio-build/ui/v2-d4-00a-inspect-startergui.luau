local SG = game:GetService("StarterGui")
local out = {}
for _, g in SG:GetChildren() do
	local line = g.ClassName .. " " .. g.Name
	if g:IsA("ScreenGui") then
		line ..= string.format(" DO=%d Reset=%s IgnoreInset=%s Insets=%s Enabled=%s ZBehavior=%s desc=%d",
			g.DisplayOrder, tostring(g.ResetOnSpawn), tostring(g.IgnoreGuiInset), g.ScreenInsets.Name, tostring(g.Enabled), g.ZIndexBehavior.Name, #g:GetDescendants())
		local kids = {}
		for _, c in g:GetChildren() do table.insert(kids, c.Name .. "(" .. c.ClassName .. ")") end
		line ..= "\n    children: " .. table.concat(kids, ", ")
	end
	table.insert(out, line)
end
local RS = game:GetService("ReplicatedStorage")
local assets = RS:FindFirstChild("Assets")
for _, f in { "Ui", "Fx", "Props" } do
	local folder = assets and assets:FindFirstChild(f)
	if folder then
		local kids = {}
		for _, c in folder:GetChildren() do table.insert(kids, c.Name .. "(" .. c.ClassName .. ")") end
		table.insert(out, "Assets." .. f .. ": " .. table.concat(kids, ", "))
	end
end
return table.concat(out, "\n")
