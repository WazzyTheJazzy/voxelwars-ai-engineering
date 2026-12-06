local out = {}
for _, d in workspace.Map:GetDescendants() do
	local n = d.Name:lower()
	if (n:find("windmill") or n:find("weighcameramark") or n == "viewmark" or n:find("arrivalpoint")) then
		local pos = if d:IsA("BasePart") then d.Position elseif d:IsA("Model") then d:GetPivot().Position else nil
		local extra = ""
		if d:IsA("Model") then local cf, size = d:GetBoundingBox() extra = " bbox " .. tostring(cf.Position) .. " size " .. tostring(size) end
		if d:IsA("BasePart") then extra = " look " .. tostring(d.CFrame.LookVector) end
		table.insert(out, d:GetFullName() .. " " .. d.ClassName .. " " .. tostring(pos) .. extra)
	end
end
local L = game:GetService("Lighting")
table.insert(out, string.format("Lighting ClockTime=%.2f GeoLat=%g", L.ClockTime, L.GeographicLatitude))
table.insert(out, "SunDir " .. tostring(L:GetSunDirection()) .. " MoonDir " .. tostring(L:GetMoonDirection()))
return table.concat(out, "\n")
