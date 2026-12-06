assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 4 (READ ONLY): every Assets.Story part against the World Layout table (size, local position, colour, material, transparency),
-- the part flags, the pivot, the bounding boxes, the TvGui, and that no script / default name / animation sits in the models.
local RS = game:GetService("ReplicatedStorage")
local story = RS.Assets.Story
local N, S = Enum.Material.SmoothPlastic, Enum.Material.Neon
local spec = {
	DeckTarp = {
		primary = "TarpTop",
		parts = {
			TarpTop = { Vector3.new(9, 0.4, 3.6), Vector3.new(0, 4.2, 0), "#4A4066", N, 0 },
			TarpFront = { Vector3.new(9, 1.6, 0.2), Vector3.new(0, 3.4, 2.2), "#4A4066", N, 0 },
			DropGlow = { Vector3.new(1.2, 0.2, 0.8), Vector3.new(2.5, 4.45, 0.6), "#FFD34D", S, 0.4 },
		},
	},
	StreetSpeaker = {
		primary = "Pole",
		parts = {
			Pole = { Vector3.new(0.6, 10, 0.6), Vector3.new(0, 5, 0), "#3A2860", N, 0 },
			Box = { Vector3.new(2.4, 2, 1.6), Vector3.new(0, 10.6, 0.4), "#2A1C4A", N, 0 },
			Grille = { Vector3.new(1.8, 1.4, 0.2), Vector3.new(0, 10.6, 1.25), "#0B0716", N, 0 },
			LoopRing = { Vector3.new(2.6, 2.2, 0.1), Vector3.new(0, 10.6, 1.4), "#2EF2FF", S, 1 },
		},
	},
	GarageTV = {
		primary = "Body",
		parts = {
			Body = { Vector3.new(4, 2.6, 0.5), Vector3.new(0, 0, 0), "#2A1C4A", N, 0 },
			Screen = { Vector3.new(3.6, 2.2, 0.1), Vector3.new(0, 0, 0.3), "#0B0716", N, 0 },
		},
	},
	LoopTower = {
		primary = "Base",
		parts = {
			Base = { Vector3.new(2, 1, 2), Vector3.new(0, 0.5, 0), "#2A1C4A", N, 0 },
			Mast = { Vector3.new(1, 10, 1), Vector3.new(0, 6, 0), "#4A4066", N, 0 },
			Ring1 = { Vector3.new(2.4, 0.4, 2.4), Vector3.new(0, 5, 0), "#2EF2FF", S, 0 },
			Ring2 = { Vector3.new(2.4, 0.4, 2.4), Vector3.new(0, 8.5, 0), "#2EF2FF", S, 0 },
			Top = { Vector3.new(1.4, 1.4, 1.4), Vector3.new(0, 11.7, 0), "#2EF2FF", S, 0 },
		},
	},
}
local problems, lines = {}, {}
local function f(v)
	return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z)
end
local function near(a, b)
	return (a - b).Magnitude < 1e-3
end
local total = 0
for name, want in pairs(spec) do
	local m = story:FindFirstChild(name)
	if not m then
		table.insert(problems, name .. " missing")
	else
		local n = 0
		if m.PrimaryPart == nil or m.PrimaryPart.Name ~= want.primary then
			table.insert(problems, name .. " PrimaryPart is " .. tostring(m.PrimaryPart and m.PrimaryPart.Name))
		end
		if not near(m:GetPivot().Position, Vector3.zero) then
			table.insert(problems, name .. " pivot " .. f(m:GetPivot().Position))
		end
		for _, d in ipairs(m:GetDescendants()) do
			if d.Name == d.ClassName then
				table.insert(problems, d:GetFullName() .. " has a default name")
			end
			if d:IsA("LuaSourceContainer") or d:IsA("Animator") or d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Sound") then
				table.insert(problems, d:GetFullName() .. " is a " .. d.ClassName)
			end
			if d:IsA("BasePart") then
				n += 1
				local w = want.parts[d.Name]
				if not w then
					table.insert(problems, d:GetFullName() .. " is not in the spec")
				else
					if not near(d.Size, w[1]) then table.insert(problems, d.Name .. " size " .. f(d.Size)) end
					if not near(d.Position, w[2]) then table.insert(problems, d.Name .. " pos " .. f(d.Position)) end
					if d.Color:ToHex():upper() ~= w[3]:sub(2):upper() then table.insert(problems, d.Name .. " colour " .. d.Color:ToHex()) end
					if d.Material ~= w[4] then table.insert(problems, d.Name .. " material " .. d.Material.Name) end
					if math.abs(d.Transparency - w[5]) > 1e-3 then table.insert(problems, d.Name .. " transparency " .. d.Transparency) end
				end
				if not (d.Anchored and not d.CanCollide and not d.CanQuery and not d.CanTouch and not d.CastShadow) then
					table.insert(problems, d.Name .. " flags Anchored=" .. tostring(d.Anchored) .. " CanCollide=" .. tostring(d.CanCollide) .. " CanQuery=" .. tostring(d.CanQuery) .. " CanTouch=" .. tostring(d.CanTouch) .. " CastShadow=" .. tostring(d.CastShadow))
				end
			end
		end
		local expected = 0
		for _ in pairs(want.parts) do expected += 1 end
		if n ~= expected then table.insert(problems, name .. " has " .. n .. " parts, spec " .. expected) end
		total += n
		local cf, size = m:GetBoundingBox()
		table.insert(lines, name .. " parts=" .. n .. " bbox centre " .. f(cf.Position) .. " size " .. f(size) .. " (y " .. string.format("%.2f..%.2f", cf.Position.Y - size.Y / 2, cf.Position.Y + size.Y / 2) .. ")")
	end
end
local tv = story.GarageTV.Screen:FindFirstChild("TvGui")
if not tv then
	table.insert(problems, "TvGui missing")
else
	local face = tv:FindFirstChild("Face")
	table.insert(lines, "TvGui Face=" .. tv.Face.Name .. " sizing=" .. tv.SizingMode.Name .. " ppStud=" .. tv.PixelsPerStud .. " lightInfluence=" .. tv.LightInfluence .. " brightness=" .. tv.Brightness .. " Face frame=" .. tostring(face and face.ClassName) .. " size " .. tostring(face and face.Size) .. " colour " .. tostring(face and face.BackgroundColor3:ToHex()))
end
local worldParts = 0
for _, i in ipairs(workspace:GetDescendants()) do if i:IsA("BasePart") then worldParts += 1 end end
table.insert(lines, "story parts total " .. total .. " (spec 14); Workspace BaseParts " .. worldParts .. " (unchanged 341)")
table.insert(lines, #problems == 0 and "PROBLEMS: none" or ("PROBLEMS:\n" .. table.concat(problems, "\n")))
return table.concat(lines, "\n")
