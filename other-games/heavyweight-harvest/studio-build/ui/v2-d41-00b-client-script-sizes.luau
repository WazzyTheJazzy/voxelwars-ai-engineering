local out = {}
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local function lines(s) local _, n = string.gsub(s, "\n", "") return n + 1 end
for _, d in SPS:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		table.insert(out, d:GetFullName() .. " " .. d.ClassName .. " " .. lines(d.Source) .. " lines " .. #d.Source .. " bytes")
	end
end
for _, d in game:GetService("ReplicatedStorage"):GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		table.insert(out, d:GetFullName() .. " " .. d.ClassName .. " " .. lines(d.Source) .. " lines " .. #d.Source .. " bytes")
	end
end
for _, d in game:GetService("ReplicatedFirst"):GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		table.insert(out, d:GetFullName() .. " " .. d.ClassName .. " " .. lines(d.Source) .. " lines")
	end
end
return table.concat(out, "\n")
