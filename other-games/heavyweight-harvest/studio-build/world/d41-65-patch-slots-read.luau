assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-65-patch-slots-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- The structure of Patch3's slots, gate and aisle (a demo giant for the Grow loading card stands on a Slot's soil as PumpkinLook.slotPivot poses it), and the pumpkin template's bounding box.
local out = {}
local function fmt(v: Vector3): string return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z) end
for _, pn in { "Patch3" } do
	local p = workspace.Map.Patches[pn]
	table.insert(out, string.format("%s pivot %s", pn, fmt(p:GetPivot().Position)))
	for _, c in p:GetChildren() do
		if c.Name:sub(1, 4) == "Slot" or c.Name == "Gate" or c.Name == "Aisle" then
			table.insert(out, string.format("  %s (%s) pivot %s", c.Name, c.ClassName, fmt(c:GetPivot().Position)))
			for _, d in c:GetChildren() do
				if d:IsA("BasePart") then
					table.insert(out, string.format("      %s %s size %s at %s tr %.2f cc %s attrs %s", d.Name, d.ClassName, fmt(d.Size), fmt(d.Position), d.Transparency, tostring(d.CanCollide), game:GetService("HttpService"):JSONEncode(d:GetAttributes()):sub(1, 90)))
				else
					table.insert(out, string.format("      %s %s", d.Name, d.ClassName))
				end
			end
		end
	end
end
local tpl = game.ServerStorage.Templates.Pumpkin
local cf, size = tpl:GetBoundingBox()
table.insert(out, string.format("Templates.Pumpkin bbox size %s centre offset from pivot %s; children %s", fmt(size), fmt(cf.Position - tpl:GetPivot().Position), (function() local t = {} for _, c in tpl:GetChildren() do table.insert(t, c.Name .. ":" .. c.ClassName) end return table.concat(t, ",") end)()))
return table.concat(out, "\n")
