-- read-only: where is the DJ deck, and what are its parts (names, classes, sizes, positions)?
local out = {}
local seen = 0
for _, root in { workspace, game:GetService("ServerStorage"), game:GetService("ReplicatedStorage") } do
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			local n = string.lower(d.Name)
			if string.find(n, "jog") or string.find(n, "fader") or string.find(n, "knob") or string.find(n, "deckbody") or string.find(n, "mixer") or string.find(n, "deckspot") or string.find(n, "plateau") then
				seen += 1
				if seen <= 60 then
					table.insert(out, string.format("%s (%s%s) size %s pos %s rot %s", d:GetFullName(), d.ClassName,
						if d:IsA("Part") then " " .. d.Shape.Name else "", tostring(d.Size), tostring(d.Position), tostring(Vector3.new(d.CFrame:ToOrientation()) * (180 / math.pi))))
				end
			end
		end
	end
end
table.insert(out, "matches: " .. seen)
return table.concat(out, "\n")
