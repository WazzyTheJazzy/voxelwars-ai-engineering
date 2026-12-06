assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-80-piece-roundtrip.luau (world-builder, giant-pumpkin v2 Drop 5.1, report 241 follow-up; Edit via execute_luau; needs the switch, _G.D5Install)
-- The per-piece round trip of report 239 section 5.9 #11: apply, undo, apply, EQUAL. The pieces are already applied when this runs, so a cycle is  digest, undo, digest, apply, digest, undo, digest, apply, digest:
--   EQUAL means  digest after the first apply = digest before  = digest after the second apply, and  the two undone states equal each other.
-- The digest is a canonical multiset of lines, one per instance of Workspace.Map (and of Workspace.Terrain's attachments, the other children of Workspace, and the structure of ServerStorage.Drop5Stage):
-- path | class | for a BasePart its CFrame (12 numbers, 3 decimals), Size, Color, Material, Transparency, CanCollide, CanQuery, CanTouch, Anchored, CastShadow (and for a union its fidelities and UsePartColor);
-- for an Attachment its CFrame; for a ProximityPrompt Enabled, MaxActivationDistance, Style, the two key codes, HoldDuration, RequiresLineOfSight; a SurfaceGui's Enabled and Face; a GuiObject's Visible, a
-- label's Text, an image's Image; a Model's pivot | attributes (sorted) | tags (sorted). The lines are sorted, so a different child order inside a parent cannot differ; the hash is djb2 over them.
-- A cycle is ONE chunk call, the world misses the piece for the length of a digest or two (about half a second); it re-applies the pieces even when a step errors.
-- Cache: running this file leaves _G.D5Cycle(ids) and _G.D5Digest(); a later cycle is `return _G.D5Cycle({ "B09" })`.
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local MAP = workspace:WaitForChild("Map")

local function r3(n: number): string
	local s = string.format("%.3f", n)
	if s == "-0.000" then
		s = "0.000"
	end
	return s
end
local function cfStr(cf: CFrame): string
	local c = { cf:GetComponents() }
	local t = {}
	for i, v in c do
		t[i] = r3(v)
	end
	return table.concat(t, ",")
end
local function v3(v: Vector3): string
	return r3(v.X) .. "," .. r3(v.Y) .. "," .. r3(v.Z)
end
local function valStr(v: any): string
	local t = typeof(v)
	if t == "number" then
		return r3(v)
	elseif t == "Vector3" then
		return v3(v)
	elseif t == "CFrame" then
		return cfStr(v)
	elseif t == "Color3" then
		return r3(v.R) .. "," .. r3(v.G) .. "," .. r3(v.B)
	end
	return tostring(v)
end
local function flagsOf(p: BasePart): string
	return (if p.CanCollide then "C" else "-") .. (if p.CanQuery then "Q" else "-") .. (if p.CanTouch then "T" else "-") .. (if p.Anchored then "A" else "-") .. (if p.CastShadow then "S" else "-")
end
local function props(inst: Instance): string
	if inst:IsA("BasePart") then
		local s = cfStr(inst.CFrame) .. "|" .. v3(inst.Size) .. "|" .. valStr(inst.Color) .. "|" .. tostring(inst.Material.Value) .. "|" .. r3(inst.Transparency) .. "|" .. flagsOf(inst)
		if inst:IsA("UnionOperation") then
			s ..= "|" .. tostring(inst.CollisionFidelity.Value) .. "," .. tostring(inst.RenderFidelity.Value) .. "," .. tostring(inst.UsePartColor)
		end
		return s
	elseif inst:IsA("Attachment") then
		return cfStr(inst.CFrame)
	elseif inst:IsA("ProximityPrompt") then
		return tostring(inst.Enabled) .. "," .. r3(inst.MaxActivationDistance) .. "," .. tostring(inst.Style.Value) .. "," .. tostring(inst.KeyboardKeyCode.Value) .. "," .. tostring(inst.GamepadKeyCode.Value) .. "," .. r3(inst.HoldDuration) .. "," .. tostring(inst.RequiresLineOfSight)
	elseif inst:IsA("SurfaceGui") then
		return tostring(inst.Enabled) .. "," .. tostring(inst.Face.Value)
	elseif inst:IsA("TextLabel") or inst:IsA("TextButton") then
		return tostring(inst.Visible) .. "," .. inst.Text
	elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
		return tostring(inst.Visible) .. "," .. inst.Image
	elseif inst:IsA("GuiObject") then
		return tostring(inst.Visible)
	elseif inst:IsA("Model") then
		return cfStr(inst:GetPivot())
	end
	return ""
end
local function line(inst: Instance, withProps: boolean): string
	local attrs = inst:GetAttributes()
	local keys: { string } = {}
	for k in attrs do
		table.insert(keys, k)
	end
	table.sort(keys)
	local ap: { string } = {}
	for _, k in keys do
		table.insert(ap, k .. "=" .. valStr(attrs[k]))
	end
	local tags = CS:GetTags(inst)
	table.sort(tags)
	return inst:GetFullName() .. "|" .. inst.ClassName .. "|" .. (if withProps then props(inst) else "") .. "|" .. table.concat(ap, ";") .. "|" .. table.concat(tags, ",")
end
local function djb2(s: string): number
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + string.byte(s, i)) % 4294967296
	end
	return h
end

local function digest(): ({ string }, number)
	local lines: { string } = { line(MAP, false) }
	for _, d in MAP:GetDescendants() do
		table.insert(lines, line(d, true))
	end
	for _, d in workspace.Terrain:GetChildren() do
		table.insert(lines, line(d, true))
	end
	for _, d in workspace:GetChildren() do
		table.insert(lines, "workspace child " .. d.Name .. "|" .. d.ClassName)
	end
	local stage = SS:FindFirstChild("Drop5Stage")
	if stage then
		for _, d in stage:GetDescendants() do
			table.insert(lines, line(d, false))
		end
	end
	table.sort(lines)
	return lines, djb2(table.concat(lines, "\n"))
end
-- the lines that are in a but not in b, and the reverse (multiset), at most `limit` of each
local function diff(a: { string }, b: { string }, limit: number): ({ string }, { string }, number, number)
	local count: { [string]: number } = {}
	for _, l in a do
		count[l] = (count[l] or 0) + 1
	end
	local onlyB: { string } = {}
	local totalB = 0
	for _, l in b do
		local n = count[l]
		if n and n > 0 then
			count[l] = n - 1
		else
			totalB += 1
			if #onlyB < limit then
				table.insert(onlyB, l)
			end
		end
	end
	local onlyA: { string } = {}
	local totalA = 0
	for l, n in count do
		if n > 0 then
			totalA += n
			if #onlyA < limit then
				table.insert(onlyA, l)
			end
		end
	end
	return onlyA, onlyB, totalA, totalB
end
local function stagedUnits(): number
	local stage = SS:FindFirstChild("Drop5Stage")
	local nw = if stage then stage:FindFirstChild("New") else nil
	local n = 0
	if nw then
		for _, d in nw:GetDescendants() do
			if d:GetAttribute("D5") then
				n += 1
			end
		end
	end
	return n
end

-- a piece whose rows sit on another piece's unit (the retired B13 on B04's Board_Pull) cannot go through one call of the switch with it: apply's preflight reads the dependent as BAD while the piece it stands on
-- is absent (its rows have no path). So a group is undone one piece at a time, last first, and applied one piece at a time, first first. (No such piece is left: B13 was folded into B04's board row.)
local function runEach(I: any, mode: string, ids: { string })
	if mode == "undo" then
		for i = #ids, 1, -1 do
			I.run("undo", nil, { ids[i] })
		end
	else
		for _, id in ids do
			I.run("apply", nil, { id })
		end
	end
end

local function cycle(ids: { string }): string
	local I: any = (_G :: any).D5Install
	assert(I and I.run, "load world/d5-90-install.luau first")
	local label = table.concat(ids, "+")
	local t0 = os.clock()
	local before, hBefore = digest()
	local notes: { string } = {}
	local ok, err = pcall(function()
		local undoneRef: { string }? = nil
		for round = 1, 2 do
			runEach(I, "undo", ids)
			local su, hu = digest()
			local staged = stagedUnits()
			if undoneRef == nil then
				undoneRef = su
				local _, _, na, nb = diff(before, su, 3)
				table.insert(notes, string.format("undo %d: %d lines gone from the world, %d new (the staged units), %d units in Drop5Stage.New", round, na, nb, staged))
			else
				local a, b, na, nb = diff(undoneRef, su, 3)
				table.insert(notes, string.format("undo %d: %s the first undone state (hash %d)", round, if na == 0 and nb == 0 then "EQUAL to" else "DIFFERS from", hu))
				if na > 0 or nb > 0 then
					table.insert(notes, "  only in the first: " .. table.concat(a, " || ") .. " | only in this: " .. table.concat(b, " || "))
				end
			end
			runEach(I, "apply", ids)
			local sa, ha = digest()
			local a, b, na, nb = diff(before, sa, 3)
			table.insert(notes, string.format("apply %d: %s the state before (hash %d, %d lines)", round, if na == 0 and nb == 0 then "EQUAL to" else "DIFFERS from", ha, #sa))
			if na > 0 or nb > 0 then
				table.insert(notes, "  only before: " .. table.concat(a, " || ") .. " | only now: " .. table.concat(b, " || "))
			end
		end
	end)
	if not ok then
		-- never leave the pieces undone
		local reOk, reErr = pcall(runEach, I, "apply", ids)
		table.insert(notes, "ERROR: " .. tostring(err) .. "; re-apply " .. (if reOk then "done" else "FAILED: " .. tostring(reErr)))
	end
	local _, hAfter = digest()
	local equal = ok and hAfter == hBefore
	return string.format("%s: %s (hash before %d, after %d; %d lines; %.1f s)\n  %s", label, if equal then "EQUAL" else "NOT EQUAL", hBefore, hAfter, #before, os.clock() - t0, table.concat(notes, "\n  "))
end
;(_G :: any).D5Cycle = cycle
;(_G :: any).D5Digest = digest
local lines, h = digest()
return string.format("d5-80 loaded: _G.D5Cycle(ids) and _G.D5Digest(); the world digest now: %d lines, djb2 %d", #lines, h)
