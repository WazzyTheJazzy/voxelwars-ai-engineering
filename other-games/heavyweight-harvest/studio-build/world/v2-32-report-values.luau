-- v2-32-report-values.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b)  READ ONLY
-- The measured values the report hands to the scripter and the experience-designer, read back from the built world: the podium's pivot and every part (position, size, top height, front-face normal, flags), each Plate's and the
-- TitleBoard's face (size, centre, normal), the Bell's pivot, the five lanterns, PodiumMark and ViewMark, the three trolleys (pivot, cart, ShowPumpkin diameter), the GrowerIndex assignment and the six RailBoards' faces
-- (which normal faces the fair path). A SurfaceGui on Face Front looks along the part's LookVector, so "front normal" is the direction the experience-designer's gui faces.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local CS = game:GetService("CollectionService")
local map = workspace.Map
local hub = map.Hub
local podium = hub.Podium
local out = {}
local function add(s) out[#out + 1] = s end
local function v3(v) return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z) end
local function flags(p) return string.format("A%d C%d Q%d T%d transp %.1f shadow %s", p.Anchored and 1 or 0, p.CanCollide and 1 or 0, p.CanQuery and 1 or 0, p.CanTouch and 1 or 0, p.Transparency, tostring(p.CastShadow)) end

add(string.format("== Hub.Podium (%s): WorldPivot %s, look %s, children %d ==", podium.ClassName, v3(podium:GetPivot().Position), v3(podium:GetPivot().LookVector), #podium:GetChildren()))
local names = {}
for _, c in ipairs(podium:GetChildren()) do names[#names + 1] = c.Name end
table.sort(names)
for _, n in ipairs(names) do
	local p = podium[n]
	if p:IsA("BasePart") then
		local top = p.Position.Y + p.Size.Y / 2
		local faceCentre = p.Position + p.CFrame.LookVector * (p.Size.Z / 2)
		add(string.format("  %-10s %-14s pos %s size %s top y %.3f | front face centre %s normal %s | %s | col %s", p.Name, p.ClassName, v3(p.Position), v3(p.Size), top, v3(faceCentre), v3(p.CFrame.LookVector), flags(p), p.Color:ToHex()))
	else
		add("  " .. p.Name .. " " .. p.ClassName)
	end
end
local bell = podium.Bell
add(string.format("Bell: pivot (the hanging point, top of the bell) %s, PivotOffset %s, bbox centre %s size %s", v3(bell:GetPivot().Position), v3(bell.PivotOffset.Position), v3(bell.Position), v3(bell.Size)))
add(string.format("PodiumMark %s look %s size %s | ViewMark %s look %s size %s", v3(podium.PodiumMark.Position), v3(podium.PodiumMark.CFrame.LookVector), v3(podium.PodiumMark.Size), v3(podium.ViewMark.Position), v3(podium.ViewMark.CFrame.LookVector), v3(podium.ViewMark.Size)))
for i = 1, 5 do
	local l = podium["Lantern" .. i]
	add(string.format("Lantern%d pos %s size %s (hangs from the beam's front lip; the beam front face is z %.2f)", i, v3(l.Position), v3(l.Size), podium.Beam.Position.Z - podium.Beam.Size.Z / 2))
end
add(string.format("steps: Step1 top %.3f (centre, size %s), Step2 top %.3f, Step3 top %.3f; stage deck top %.3f", podium.Step1.Position.Y + podium.Step1.Size.Y / 2, v3(podium.Step1.Size), podium.Step2.Position.Y + podium.Step2.Size.Y / 2, podium.Step3.Position.Y + podium.Step3.Size.Y / 2, hub.WeighStage.StageDeck.Position.Y + hub.WeighStage.StageDeck.Size.Y / 2))
add(string.format("Plate faces: Plate1 %.1f x %.1f, Plate2 %.1f x %.1f, Plate3 %.1f x %.1f; TitleBoard face %.1f x %.1f; Plate z plane %.3f (Step1 front face z 18.000)", podium.Plate1.Size.X, podium.Plate1.Size.Y, podium.Plate2.Size.X, podium.Plate2.Size.Y, podium.Plate3.Size.X, podium.Plate3.Size.Y, podium.TitleBoard.Size.X, podium.TitleBoard.Size.Y, podium.Plate1.Position.Z - podium.Plate1.Size.Z / 2))

add("== Hub.GrowerTrolleys ==")
for _, t in ipairs(hub.GrowerTrolleys:GetChildren()) do
	local c, s = t.Cart, t.ShowPumpkin
	add(string.format("  %s (%s) tags [%s] GrowerIndex %s (%s) | pivot %s | Cart pos %s size %s look %s | ShowPumpkin pos %s size %s diameter %.3f base y %.3f top y %.3f | %s / %s", t.Name, t.ClassName, table.concat(CS:GetTags(t), ","), tostring(t:GetAttribute("GrowerIndex")), typeof(t:GetAttribute("GrowerIndex")), v3(t:GetPivot().Position), v3(c.Position), v3(c.Size), v3(c.CFrame.LookVector), v3(s.Position), v3(s.Size), math.max(s.Size.X, s.Size.Z), s.Position.Y - s.Size.Y / 2, s.Position.Y + s.Size.Y / 2, flags(c), flags(s)))
end
add("== Hub.People ==")
for _, rig in ipairs(hub.People:GetChildren()) do
	local r = rig.HumanoidRootPart
	add(string.format("  %-9s root %s look %s tags [%s] Role %s Home %s GrowerIndex %s", rig.Name, v3(r.Position), v3(r.CFrame.LookVector), table.concat(CS:GetTags(rig), ","), tostring(rig:GetAttribute("Role")), tostring(rig:GetAttribute("Home")), tostring(rig:GetAttribute("GrowerIndex"))))
end
local hay = hub.Decor:FindFirstChild("HayBaleStack_01")
if hay then add(string.format("  Decor.HayBaleStack_01 %s pos %s", hay.ClassName, v3(hay:IsA("BasePart") and hay.Position or hay:GetPivot().Position))) end

add("== RibbonRails ==")
for i = 1, 6 do
	local patch = map.Patches["Patch" .. i]
	local gate = patch.Gate
	local rr = gate.RibbonRail
	local rb, rope = rr.RailBoard, rr.Rope
	local sign = gate.OwnerSign
	local arrival = gate.ArrivalPoint
	local side = sign.Position.X > 0 and "east gate (x +)" or "west gate (x -)"
	local faceCentre = rb.Position + rb.CFrame.LookVector * (rb.Size.Z / 2)
	local backCentre = rb.Position - rb.CFrame.LookVector * (rb.Size.Z / 2)
	local lowest = math.min(rb.Position.Y - rb.Size.Y / 2, rope.Position.Y - rope.Size.Y / 2)
	add(string.format("  Patch%d %s: RailBoard pos %s size %s | FRONT (Face Front, toward the fair path) normal %s centre %s | BACK (Face Back) normal %s centre %s | Rope pos %s size %s | lowest point y %.2f = %.2f over the aisle | ArrivalPoint %s | %s / %s", i, side, v3(rb.Position), v3(rb.Size), v3(rb.CFrame.LookVector), v3(faceCentre), v3(-rb.CFrame.LookVector), v3(backCentre), v3(rope.Position), v3(rope.Size), lowest, lowest - 1.0, v3(arrival.Position), flags(rb), flags(rope)))
end
add("tags: GrowerPumpkin " .. #CS:GetTagged("GrowerPumpkin") .. ", FairNpc " .. #CS:GetTagged("FairNpc"))
return table.concat(out, "\n")
