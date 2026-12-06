assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-52-probes.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit; needs _G.D4Install for "border-solid")
-- The small checks of 2026-10-15 that had no file of their own, one MODE each. Every mode that changes anything puts it back before it returns.
--   "fidelity-timing"  FarmGate.Posts: a UnionOperation's CollisionFidelity setter takes effect after the script yields; read straight back, the property still shows the old value
--                      (found 2026-10-15; d4-90 apply and undo yield once and assert). Ends on the value it started with (checked after a yield).
--   "border-solid"     what the Trail does when the five Border pieces (CornRing_North/South/East/West, Bales: Drop 3's non-colliding Edge pieces) collide: 12 route lengths per dressing
--                      (open, pre-opening). Result of 2026-10-15: open, all six enter by the gate, ratios 0.825-0.919 of the Connection table; pre-opening, NoPath (the closed Gate seals the field).
--   "swap-table"       every piece SeasonService swaps: parked (Name, ShowWhen, ParkedFrom) and at home under Map (path, ShowWhen), plus the four base Lighting values
--   "anchors"          the six TendAnchors against real collision geometry (GetPartsInPart, by shape): touching nothing solid at +0, only the floor at +1, the fence at +3
--   "faces"            Templates.LanternFaces against the Pumpkin template's Face (size, pose, flags) and the Box unions named like an opening's frame under Map
--   "listing"          every collidable and decor part of the field (position, size, cc, cq, material, fidelity) and the SurfaceGui faces (size, position, Front direction)
local MODE = "swap-table"

local SS = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local map = workspace.Map
local ff = map.FestivalField
local function parts(root: Instance): number
	local c = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			c += 1
		end
	end
	return c
end

local MODES: { [string]: () -> string } = {}

MODES["fidelity-timing"] = function(): string
	local out = {}
	local posts: any = ff.Entrance.FarmGate.Posts
	local orig = posts.CollisionFidelity
	local function rd(label: string)
		table.insert(out, string.format("%-34s fidelity %s", label, posts.CollisionFidelity.Name))
	end
	rd("start")
	local other = if orig == Enum.CollisionFidelity.Box then Enum.CollisionFidelity.PreciseConvexDecomposition else Enum.CollisionFidelity.Box
	posts.CollisionFidelity = other
	rd("set " .. other.Name .. ", immediately")
	task.wait()
	rd("set " .. other.Name .. ", after task.wait()")
	posts.CollisionFidelity = orig
	rd("set " .. orig.Name .. ", immediately")
	task.wait()
	rd("set " .. orig.Name .. ", after task.wait()")
	assert(posts.CollisionFidelity == orig, "FarmGate.Posts did not go back to " .. orig.Name)
	return table.concat(out, "\n")
end

MODES["border-solid"] = function(): string
	local D = (_G :: any).D4Install
	assert(D, "run d4-90-install first")
	local PFS = game:GetService("PathfindingService")
	local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
	local feetY = 1.1
	local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
	local TABLE_S = { 16.7, 15.8, 14.9, 19.4, 18.9, 18.4 }
	local border, orig = {}, {}
	for _, c in ff.Border:GetChildren() do
		table.insert(border, c)
		orig[c] = (c :: any).CanCollide
	end
	local function goalOf(anchor: BasePart): Vector3
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { anchor }
		local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
		return if hit then hit.Position else anchor.Position
	end
	local out = {}
	local function run(label: string)
		for n = 1, 6 do
			local goal = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
			local path = PFS:CreatePath(AGENT)
			path:ComputeAsync(GF[n], goal)
			local wps = path:GetWaypoints()
			local len, prev = 0, nil
			for _, w in wps do
				if prev then
					len += (w.Position - prev).Magnitude
				end
				prev = w.Position
			end
			local entry = "none"
			for i = 2, #wps do
				local a, b = wps[i - 1].Position, wps[i].Position
				local function inField(p: Vector3): boolean
					return p.X >= 78 and p.X <= 208 and p.Z <= -58 and p.Z >= -186
				end
				if not inField(a) and inField(b) then
					entry = string.format("(%.1f, %.1f)->(%.1f, %.1f)", a.X, a.Z, b.X, b.Z)
					break
				end
			end
			table.insert(out, string.format("%s Patch%d: %s len %.1f vs table %.1f (ratio %.3f) enters %s", label, n, tostring(path.Status), len, TABLE_S[n] * 16, len / (TABLE_S[n] * 16), entry))
		end
	end
	local ok, err = pcall(function()
		D.dress("open")
		for _, c in border do
			(c :: any).CanCollide = true
		end
		task.wait()
		run("open, Border solid")
		D.dress("preopen")
		run("preopen, Border solid")
	end)
	for _, c in border do
		(c :: any).CanCollide = orig[c]
	end
	D.dress("preopen")
	local back = {}
	for _, c in border do
		table.insert(back, c.Name .. "=" .. tostring((c :: any).CanCollide))
	end
	table.insert(out, "reverted: " .. table.concat(back, " ") .. (if ok then "" else " ERROR " .. tostring(err)))
	return table.concat(out, "\n")
end

MODES["swap-table"] = function(): string
	local out = {}
	local rows = {}
	for _, c in SS.SeasonParked:GetChildren() do
		table.insert(rows, string.format("  parked  %-20s %-11s ParkedFrom %-28s %s, %d part(s), tags %d, D4 %s", c.Name, tostring(c:GetAttribute("ShowWhen")), tostring(c:GetAttribute("ParkedFrom")), c.ClassName, parts(c), #CS:GetTags(c), tostring(c:GetAttribute("D4"))))
	end
	table.sort(rows)
	for _, r in rows do
		table.insert(out, r)
	end
	local home = {}
	for _, d in map:GetDescendants() do
		if d:GetAttribute("ShowWhen") then
			table.insert(home, string.format("  at home %-20s %-12s at %s, %s, %d part(s), tags %d, D4 %s", d.Name, tostring(d:GetAttribute("ShowWhen")), (d:GetFullName():gsub("^Workspace%.", "")), d.ClassName, parts(d), #CS:GetTags(d), tostring(d:GetAttribute("D4"))))
		end
	end
	table.sort(home)
	for _, r in home do
		table.insert(out, r)
	end
	local L = game:GetService("Lighting")
	table.insert(out, string.format("Lighting: ClockTime %.2f Brightness %.2f Ambient %d,%d,%d OutdoorAmbient %d,%d,%d", L.ClockTime, L.Brightness, L.Ambient.R * 255 + 0.5, L.Ambient.G * 255 + 0.5, L.Ambient.B * 255 + 0.5, L.OutdoorAmbient.R * 255 + 0.5, L.OutdoorAmbient.G * 255 + 0.5, L.OutdoorAmbient.B * 255 + 0.5))
	return table.concat(out, "\n")
end

MODES["anchors"] = function(): string
	local out = {}
	local op = OverlapParams.new()
	local probe = Instance.new("Part")
	probe.Name = "D4AnchorProbe"
	probe.Anchored = true
	probe.CanCollide = false
	probe.Transparency = 1
	probe.Parent = workspace
	for k = 1, 6 do
		local a: BasePart = ff.PrizeBeds["Bed" .. k].TendAnchor
		local line = {}
		for _, grow in { 0, 1, 3 } do -- the anchor's own box, then grown by 1 and by 3 studs on every side
			probe.Size = a.Size + Vector3.one * (2 * grow)
			probe.CFrame = a.CFrame
			local names = {}
			for _, p in workspace:GetPartsInPart(probe, op) do
				if p ~= a and p ~= probe and p.CanCollide then
					table.insert(names, (p:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", "")))
				end
			end
			table.insert(line, string.format("+%d stud: %d [%s]", grow, #names, table.concat(names, ", ")))
		end
		local pr = a:FindFirstChild("TendPrompt") :: ProximityPrompt
		table.insert(out, string.format("Bed%d.TendAnchor (%.0f, %.1f, %.0f) cc=%s: %s; TendPrompt Style %s Key %s MaxActivationDistance %s Enabled %s", k, a.Position.X, a.Position.Y, a.Position.Z, tostring(a.CanCollide), table.concat(line, "  "), pr.Style.Name, pr.KeyboardKeyCode.Name, tostring(pr.MaxActivationDistance), tostring(pr.Enabled)))
	end
	probe:Destroy()
	table.insert(out, "probe removed: " .. tostring(workspace:FindFirstChild("D4AnchorProbe") == nil))
	return table.concat(out, "\n")
end

MODES["faces"] = function(): string
	local out = {}
	local pumpkin = SS.Templates.Pumpkin
	local pf = pumpkin.Face
	local rel = pumpkin.Body.CFrame:ToObjectSpace(pf.CFrame).Position
	table.insert(out, string.format("Templates.Pumpkin.Face: %s size (%.3f, %.3f, %.3f), pivot offset from Body (%.3f, %.3f, %.3f); Body size (%.2f, %.2f, %.2f)", pf.ClassName, pf.Size.X, pf.Size.Y, pf.Size.Z, rel.X, rel.Y, rel.Z, pumpkin.Body.Size.X, pumpkin.Body.Size.Y, pumpkin.Body.Size.Z))
	local names = {}
	for _, f in SS.Templates.LanternFaces:GetChildren() do
		table.insert(names, f.Name)
	end
	table.sort(names)
	for _, n in names do
		local f = SS.Templates.LanternFaces[n] :: BasePart
		local same = (f.Size - pf.Size).Magnitude < 1e-3 and (f.CFrame.Position - pf.CFrame.Position).Magnitude < 1e-3 and (f.CFrame.LookVector - pf.CFrame.LookVector).Magnitude < 1e-3
		local flags = f.Anchored == pf.Anchored and f.CanCollide == pf.CanCollide and f.CanQuery == pf.CanQuery and f.CanTouch == pf.CanTouch and f.CastShadow == pf.CastShadow
		local c = f.Color
		table.insert(out, string.format("  %-12s %s size (%.3f, %.3f, %.3f) Material %s Color #%02x%02x%02x; equal to the template Face's size and pose: %s; same Anchored/CanCollide/CanQuery/CanTouch/CastShadow: %s", f.Name, f.ClassName, f.Size.X, f.Size.Y, f.Size.Z, f.Material.Name, c.R * 255 + 0.5, c.G * 255 + 0.5, c.B * 255 + 0.5, tostring(same), tostring(flags)))
	end
	local frames = {}
	for _, d in map:GetDescendants() do
		if d:IsA("UnionOperation") and d.CanCollide and d.CollisionFidelity == Enum.CollisionFidelity.Box and (string.find(d.Name, "GatePosts") or d.Name == "Posts" and string.find(d.Parent and d.Parent.Name or "", "Gate")) then
			table.insert(frames, string.format("%s (%.1f x %.1f x %.1f)", (d:GetFullName():gsub("^Workspace%.Map%.", "")), d.Size.X, d.Size.Y, d.Size.Z))
		end
	end
	table.sort(frames)
	table.insert(out, "Box gate-post unions under Map (a Box fills the whole gate line): " .. #frames .. ": " .. table.concat(frames, " ;; "))
	return table.concat(out, "\n")
end

MODES["listing"] = function(): string
	local out = {}
	local function row(p: BasePart)
		local f = if p:IsA("UnionOperation") then " " .. p.CollisionFidelity.Name else ""
		table.insert(out, string.format("%-46s %-14s pos (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f) cc=%s cq=%s mat %s%s", (p:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", "")), p.ClassName, p.Position.X, p.Position.Y, p.Position.Z, p.Size.X, p.Size.Y, p.Size.Z, tostring(p.CanCollide), tostring(p.CanQuery), p.Material.Name, f))
	end
	for _, name in { "FieldPath", "BedWalk", "Entrance", "PrizeBeds", "WeekRaceBoard", "PrizeRaceBoard", "Decor" } do
		local root = ff[name]
		if root:IsA("BasePart") then
			row(root)
		end
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") then
				row(d)
			end
		end
	end
	table.insert(out, "--- faces for SurfaceGuis (Front = the part's -Z face; LookVector is the direction the Front face looks)")
	local function face(p: BasePart)
		table.insert(out, string.format("%-40s size (%.2f, %.2f, %.2f) at (%.2f, %.2f, %.2f), Front face looks (%.0f, %.0f, %.0f)", (p:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", "")), p.Size.X, p.Size.Y, p.Size.Z, p.Position.X, p.Position.Y, p.Position.Z, p.CFrame.LookVector.X, p.CFrame.LookVector.Y, p.CFrame.LookVector.Z))
	end
	face(ff.Entrance.ArchSign)
	for k = 1, 6 do
		face(ff.PrizeBeds["Bed" .. k].BedSign)
	end
	face(ff.WeekRaceBoard.RaceFace)
	face(ff.PrizeRaceBoard.RaceFace)
	return table.concat(out, "\n")
end

;(_G :: any).D4Probes = MODES -- later calls in the same Studio session: `return _G.D4Probes["anchors"]()`
local run = assert(MODES[MODE], "MODE must be fidelity-timing, border-solid, swap-table, anchors, faces or listing")
return run()
