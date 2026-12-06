-- HYPE DROP Phase 2 socketing, verify 6a (read-only): structure, A2 properties, children, template vs GearPreview identity,
-- unchanged MeshIds and texture ids against the imports (while the imports still exist), emission directions.
-- Run through execute_luau (Edit). Returns a JSON string: { fails = { ... }, templates = { id = {...} } }. fails must be empty.
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local gear = SS.Templates.Gear
local preview = RS.Assets.GearPreview

local function names(list)
	local t = {}
	for _, n in ipairs(list) do t[n] = 1 end
	return t
end

local EXPECT = {
	lightbars = { parts = 4, primary = "Mount", import = { Mount = "lightbars.Mount" }, counts = {
		Mount = 1, Bar1 = 1, Bar2 = 1, Bar3 = 1, Cone1 = 1, Cone2 = 1, Cone3 = 1, Cone4 = 1, Cone5 = 1,
		LightCone1 = 1, LightCone2 = 1, LightCone3 = 1, LightCone4 = 1, LightCone5 = 1, CableTop = 1 } },
	haze = { parts = 2, primary = "HazeL", import = { HazeL = "haze.HazeUnit", HazeR = "haze.HazeUnit" }, counts = {
		HazeL = 1, HazeR = 1, Nozzle = 2, Fx_Haze = 2, CableTop = 2, FogHiss = 1 } },
	confetti = { parts = 2, primary = "CannonL", import = { CannonL = "confetti.Cannon", CannonR = "confetti.Cannon" }, counts = {
		CannonL = 1, CannonR = 1, Fx_Confetti = 4, CableTop = 2 } },
	lasers = { parts = 2, primary = "Body", import = { Body = "lasers.Body" }, counts = {
		Body = 1, Heads = 1, Beam1 = 1, Beam2 = 1, Beam3 = 1, Beam4 = 1, Beam5 = 1, Beam6 = 1,
		LaserBeam1 = 1, LaserBeam2 = 1, LaserBeam3 = 1, LaserBeam4 = 1, LaserBeam5 = 1, LaserBeam6 = 1, LaserSpot = 1, CableTop = 1 } },
	ledpanels = { parts = 4, primary = "FrameL", import = { FrameL = "ledpanels.LedFrame", FrameR = "ledpanels.LedFrame" }, counts = {
		FrameL = 1, FrameR = 1, ScreenL = 1, ScreenR = 1, PanelGui = 2, CableTop = 2,
		Bar01 = 2, Bar02 = 2, Bar03 = 2, Bar04 = 2, Bar05 = 2, Bar06 = 2, Bar07 = 2, Bar08 = 2, Bar09 = 2, Bar10 = 2, Bar11 = 2, Bar12 = 2 } },
	mirrorball = { parts = 2, primary = "Ball", import = { Ball = "mirrorball.Ball" }, counts = {
		Ball = 1, Chain = 1, BallLight = 1, Fx_Sparkle = 2, CableTop = 1 } },
	sparks = { parts = 4, primary = "Base1", import = { Base1 = "sparks.SparkBase", Base2 = "sparks.SparkBase", Base3 = "sparks.SparkBase", Base4 = "sparks.SparkBase" }, counts = {
		Base1 = 1, Base2 = 1, Base3 = 1, Base4 = 1, Fx_Spark = 8, CableTop = 4 } },
	fireworks = { parts = 1, primary = "Rack", import = { Rack = "fireworks.Rack" }, counts = { Rack = 1, Fx_Shell = 6, CableTop = 1 } },
	jumbotrons = { parts = 4, primary = "FrameL", import = { FrameL = "jumbotrons.JumboFrame", FrameR = "jumbotrons.JumboFrame" }, counts = {
		FrameL = 1, FrameR = 1, ScreenL = 1, ScreenR = 1, JumboGui = 2, DisplayName = 2, Combo = 2, Headshot = 2, CableTop = 2 } },
	hologram = { parts = 2, primary = "Figure", import = { Figure = "hologram.Figure", Projector = "hologram.Projector" }, counts = {
		Figure = 1, Projector = 1, CableTop = 1 } },
}

local fails = {}
local function fail(msg) fails[#fails + 1] = msg end

local function importMeshPart(importName)
	local imp = workspace:FindFirstChild(importName)
	if not imp then return nil end
	for _, d in ipairs(imp:GetDescendants()) do
		if d:IsA("MeshPart") then return d end
	end
end

local function a2(p)
	if not (p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow) then return false end
	if p:IsA("MeshPart") then
		return p.CollisionFidelity == Enum.CollisionFidelity.Box and p.RenderFidelity == Enum.RenderFidelity.Automatic and p.DoubleSided == false
	end
	return true
end

local function signature(model)
	local rows = {}
	for _, d in ipairs(model:GetDescendants()) do
		local path = d:GetFullName():gsub("^.-%.Gear%.", ""):gsub("^.-%.GearPreview%.", "")
		local row = path .. "|" .. d.ClassName
		if d:IsA("BasePart") then
			row ..= string.format("|%s|%s|%s|%s|%s", tostring(d.Size), tostring(d.CFrame), tostring(d.Color), d.Material.Name, tostring(d.Transparency))
		elseif d:IsA("Attachment") then
			row ..= "|" .. tostring(d.CFrame)
		elseif d:IsA("ParticleEmitter") then
			row ..= string.format("|%s|%s|%s|%s", d.EmissionDirection.Name, tostring(d.Rate), d.Texture, tostring(d.Enabled))
		elseif d:IsA("Beam") then
			row ..= string.format("|%s|%s|%s", tostring(d.Width0), tostring(d.Width1), tostring(d.Enabled))
		end
		rows[#rows + 1] = row
	end
	table.sort(rows)
	return table.concat(rows, "\n")
end

local report = {}
for id, exp in pairs(EXPECT) do
	local info = { }
	for _, home in ipairs({ { gear, "template" }, { preview, "preview" } }) do
		local m = home[1]:FindFirstChild(id)
		local tag = id .. " " .. home[2]
		if not m then
			fail(tag .. ": MISSING")
		else
			local nParts, nMesh, nBox = 0, 0, 0
			local counts = {}
			for _, d in ipairs(m:GetDescendants()) do
				counts[d.Name] = (counts[d.Name] or 0) + 1
				if d:IsA("BasePart") then
					nParts += 1
					if not a2(d) then fail(tag .. ": A2 properties wrong on " .. d.Name) end
					if d:IsA("MeshPart") then
						nMesh += 1
						if d.CollisionFidelity == Enum.CollisionFidelity.Box then nBox += 1 end
					end
				elseif d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Light") then
					if d.Enabled then fail(tag .. ": " .. d.Name .. " is Enabled") end
					if d:IsA("Beam") and (d.Attachment0 == nil or d.Attachment1 ~= nil) then fail(tag .. ": " .. d.Name .. " attachments wrong") end
					if d:IsA("ParticleEmitter") and d.Texture == "" then fail(tag .. ": " .. d.Name .. " has an empty Texture (renders nothing)") end
				elseif d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then
					fail(tag .. ": contains a script " .. d.Name)
				elseif d:IsA("TextBox") then
					fail(tag .. ": contains a TextBox " .. d.Name)
				end
			end
			if nParts ~= exp.parts then fail(tag .. ": part count " .. nParts .. " expected " .. exp.parts) end
			if nBox ~= nMesh then fail(tag .. ": " .. (nMesh - nBox) .. " MeshParts not Box") end
			if not m.PrimaryPart or m.PrimaryPart.Name ~= exp.primary then fail(tag .. ": PrimaryPart " .. tostring(m.PrimaryPart and m.PrimaryPart.Name) .. " expected " .. exp.primary) end
			local pivot = m:GetPivot()
			if pivot.Position.Magnitude > 1e-4 or (pivot.RightVector - Vector3.xAxis).Magnitude > 1e-4 or (pivot.UpVector - Vector3.yAxis).Magnitude > 1e-4 then fail(tag .. ": pivot not at the origin " .. tostring(pivot)) end
			for name, want in pairs(exp.counts) do
				if (counts[name] or 0) ~= want then fail(tag .. ": '" .. name .. "' x" .. (counts[name] or 0) .. " expected " .. want) end
			end
			-- Neon contract and screens
			for _, n in ipairs({ "Bar1", "Bar2", "Bar3", "Heads" }) do
				local p = m:FindFirstChild(n, true)
				if p and not (p.ClassName == "Part" and p.Material == Enum.Material.Neon) then fail(tag .. ": " .. n .. " is not a Neon Part") end
			end
			for _, n in ipairs({ "ScreenL", "ScreenR" }) do
				local p = m:FindFirstChild(n, true)
				if p then
					local gui = p:FindFirstChildOfClass("SurfaceGui")
					if p.ClassName ~= "Part" or not gui then fail(tag .. ": " .. n .. " must be a Part with a SurfaceGui")
					elseif not (gui.Face == Enum.NormalId.Back and gui.LightInfluence == 0 and math.abs(gui.Brightness - 1.2) < 1e-6) then fail(tag .. ": " .. n .. " SurfaceGui settings wrong") end
				end
			end
			if id == "hologram" then
				local f = m.Figure
				if not (f.Material == Enum.Material.Neon and f.TextureID == "" and not f:FindFirstChildOfClass("SurfaceAppearance") and math.abs(f.Transparency - 0.35) < 1e-6 and f.Color:ToHex() == "2ef2ff") then fail(tag .. ": Figure is not an untextured Neon 2EF2FF 0.35") end
			end
			-- MeshId and texture ids unchanged against the imports (only while the imports exist)
			for partName, importName in pairs(exp.import) do
				local mp = m:FindFirstChild(partName, true)
				local src = importMeshPart(importName)
				if mp and src then
					if mp.MeshId ~= src.MeshId then fail(tag .. ": " .. partName .. " MeshId changed") end
					local sa, ssa = mp:FindFirstChildOfClass("SurfaceAppearance"), src:FindFirstChildOfClass("SurfaceAppearance")
					if (sa == nil) ~= (ssa == nil) then fail(tag .. ": " .. partName .. " SurfaceAppearance presence differs from the import")
					elseif sa and (sa.ColorMap ~= ssa.ColorMap or sa.NormalMap ~= ssa.NormalMap or sa.RoughnessMap ~= ssa.RoughnessMap or sa.MetalnessMap ~= ssa.MetalnessMap) then fail(tag .. ": " .. partName .. " texture ids changed") end
				end
			end
			-- emission direction in the world, from the attachment frame
			for _, d in ipairs(m:GetDescendants()) do
				if d:IsA("ParticleEmitter") and d.Parent:IsA("Attachment") then
					local dir = d.Parent.WorldCFrame:VectorToWorldSpace(Vector3.FromNormalId(d.EmissionDirection))
					local want = (id == "haze") and Vector3.zAxis or Vector3.yAxis
					if id ~= "mirrorball" and (dir - want).Magnitude > 1e-3 then fail(tag .. ": " .. d.Parent.Name .. "/" .. d.Name .. " emits " .. tostring(dir) .. " expected " .. tostring(want)) end
				end
			end
			info[home[2]] = { parts = nParts, meshParts = nMesh, boxFidelity = nBox }
		end
	end
	local t, p = gear:FindFirstChild(id), preview:FindFirstChild(id)
	if t and p and signature(t) ~= signature(p) then fail(id .. ": template and GearPreview copy differ") end
	report[id] = info
end

-- speakers must be untouched and still complete
for _, home in ipairs({ gear, preview }) do
	local sp = home:FindFirstChild("speakers")
	if not sp then fail("speakers missing in " .. home.Name) else
		local n = 0
		for _, d in ipairs(sp:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
		if n ~= 4 then fail("speakers parts " .. n .. " in " .. home.Name) end
	end
end

-- DJDeck
do
	local deck = SS.Templates.Booth:FindFirstChild("DJDeck")
	if not deck then fail("DJDeck missing") else
		local n = 0
		for _, d in ipairs(deck:GetDescendants()) do
			if d:IsA("BasePart") then
				n += 1
				if not a2(d) then fail("DJDeck A2 wrong on " .. d.Name) end
			end
		end
		if n ~= 3 then fail("DJDeck parts " .. n) end
		if not (deck.PrimaryPart and deck.PrimaryPart.Name == "DeckBody") then fail("DJDeck primary") end
		if deck:GetPivot().Position.Magnitude > 1e-4 then fail("DJDeck pivot " .. tostring(deck:GetPivot().Position)) end
		local db = deck.DeckBody
		if (db.Size - Vector3.new(8, 4, 3)).Magnitude > 1e-3 then fail("DeckBody size " .. tostring(db.Size)) end
		for _, nm in ipairs({ "DeckBody", "JogL", "JogR" }) do
			local mp = deck:FindFirstChild(nm)
			local src = importMeshPart(nm == "DeckBody" and "deck.DeckBody" or "deck.Jog")
			if mp and src and mp.MeshId ~= src.MeshId then fail("DJDeck " .. nm .. " MeshId changed") end
		end
		for _, d in ipairs(deck:GetDescendants()) do if d:IsA("Attachment") then fail("DJDeck has an attachment " .. d.Name) end end
	end
end

-- DJHeadphones
do
	local acc = RS.Assets.Accessories:FindFirstChild("DJHeadphones")
	if not acc then fail("DJHeadphones missing") else
		local h = acc:FindFirstChild("Handle")
		if not (acc:IsA("Accessory") and h and h:IsA("MeshPart")) then fail("DJHeadphones structure") else
			if not (h.Anchored == false and h.CanCollide == false and h.Massless == true) then fail("Handle Anchored/CanCollide/Massless wrong") end
			if h.CollisionFidelity ~= Enum.CollisionFidelity.Box then fail("Handle CollisionFidelity " .. h.CollisionFidelity.Name) end
			if not h:FindFirstChild("HatAttachment") then fail("Handle lacks HatAttachment") end
			if acc.AccessoryType ~= Enum.AccessoryType.Hat then fail("AccessoryType " .. acc.AccessoryType.Name) end
			local src = importMeshPart("accessories.DJHeadphones")
			if src and h.MeshId ~= src.MeshId then fail("Handle MeshId changed") end
		end
	end
end

return HttpService:JSONEncode({ fails = fails, templates = report })
