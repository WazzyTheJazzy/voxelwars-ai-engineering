assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-126-fx-templates-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau, READ ONLY)
-- The look and tend effects the ad frames show: every ReplicatedStorage.Assets.Fx attachment with its emitters (rate, lifetime, speed, spread, size, burst attributes), so the camera can be placed where the
-- effect reads. Also the PumpkinPreview model's parts and the LanternFaces assets. Writes nothing.
local RS = game:GetService("ReplicatedStorage")
local out = {}
local fx = RS.Assets.Fx
for _, a in fx:GetChildren() do
	local emitters = {}
	for _, e in a:GetChildren() do
		if e:IsA("ParticleEmitter") then
			local size = e.Size.Keypoints
			table.insert(emitters, string.format("%s rate %.1f life %.2f-%.2f speed %.1f-%.1f spread %d,%d size %.2f..%.2f light %.2f enabled %s attrs %s", e.Name, e.Rate, e.Lifetime.Min, e.Lifetime.Max, e.Speed.Min, e.Speed.Max, e.SpreadAngle.X, e.SpreadAngle.Y, size[1].Value, size[#size].Value, e.LightEmission, tostring(e.Enabled), game:GetService("HttpService"):JSONEncode(e:GetAttributes())))
		elseif e:IsA("Light") then
			table.insert(emitters, e.Name .. " [" .. e.ClassName .. "]")
		end
	end
	table.insert(out, string.format("Fx.%s [%s] pos (%.1f, %.1f, %.1f) attrs %s\n    %s", a.Name, a.ClassName, (a :: any).Position.X, (a :: any).Position.Y, (a :: any).Position.Z, game:GetService("HttpService"):JSONEncode(a:GetAttributes()), table.concat(emitters, "\n    ")))
end
local prev = RS.Assets.PumpkinPreview
local parts = {}
for _, d in prev:GetDescendants() do
	if d:IsA("BasePart") then
		table.insert(parts, string.format("%s [%s] size (%.2f, %.2f, %.2f) transp %.1f", d.Name, d.ClassName, d.Size.X, d.Size.Y, d.Size.Z, d.Transparency))
	end
end
local cf, size = prev:GetBoundingBox()
table.insert(out, string.format("PumpkinPreview: pivot (%.2f, %.2f, %.2f) bbox centre (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f); parts: %s", prev:GetPivot().Position.X, prev:GetPivot().Position.Y, prev:GetPivot().Position.Z, cf.Position.X, cf.Position.Y, cf.Position.Z, size.X, size.Y, size.Z, table.concat(parts, "; ")))
local faces = {}
for _, f in RS.Assets.LanternFaces:GetChildren() do
	table.insert(faces, f.Name .. ":" .. f.ClassName)
end
table.insert(out, "Assets.LanternFaces: " .. table.concat(faces, ", "))
return table.concat(out, "\n")
