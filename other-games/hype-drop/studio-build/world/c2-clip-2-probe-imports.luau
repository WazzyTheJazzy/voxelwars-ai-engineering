assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 2: READ-ONLY probe of the six import entries (RBX_ANIMSAVES children 6-11) and
-- their Workspace "Scene" models. For each entry it resolves the model the entry's Value points at (by instance, not by name: all six are called
-- "Scene"), the KeyframeSequence it holds, the model's size and scale, and compares the import model's 23 bone rest frames (CFrame local to the
-- parent bone) with BOTH templates at scale 1 (a temporary ScaleTo(1) clone, destroyed at the end): FanRig_A and Volt. The clip is expected to play
-- on the template whose rest frames match to ~1e-6; the chunk-12 conjugation uses R from the template at scale 1.
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local saves = SS:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "RBX_ANIMSAVES missing")
local out = {}
local function add(line: string)
	table.insert(out, line)
end

local function unscaledRest(template: Model): { [string]: CFrame }
	local old = workspace:FindFirstChild("C2_RestProbe")
	if old then
		old:Destroy()
	end
	local probe = template:Clone()
	probe.Name = "C2_RestProbe"
	probe.Parent = workspace
	probe:ScaleTo(1)
	task.wait()
	local rest: { [string]: CFrame } = {}
	for _, d in probe:GetDescendants() do
		if d:IsA("Bone") then
			rest[d.Name] = d.CFrame
		end
	end
	probe:Destroy()
	return rest
end

local templates = {
	FanRig_A = unscaledRest(RS.Assets.Crowd.FanRig_A),
	Volt = unscaledRest(RS.Assets.Rigs.Volt),
}

local function compare(importRest: { [string]: CFrame }, templateRest: { [string]: CFrame }): (number, number, number)
	local missing, worstPos, worstRot = 0, 0, 0
	for name, cf in importRest do
		local other = templateRest[name]
		if not other then
			missing += 1
		else
			worstPos = math.max(worstPos, (cf.Position - other.Position).Magnitude / math.max(1, other.Position.Magnitude))
			local _, angle = (cf.Rotation:Inverse() * other.Rotation):ToAxisAngle()
			worstRot = math.max(worstRot, math.deg(math.abs(angle)))
		end
	end
	for name in templateRest do
		if not importRest[name] then
			missing += 1
		end
	end
	return missing, worstPos, worstRot
end

for index, entry in saves:GetChildren() do
	if index >= 6 and entry:IsA("ObjectValue") and entry.Value and entry.Value:IsA("Model") and entry.Value.Parent == workspace then
		local model = entry.Value :: Model
		local sequences = {}
		for _, child in entry:GetChildren() do
			table.insert(sequences, child.Name .. " <" .. child.ClassName .. ">")
		end
		local rest: { [string]: CFrame } = {}
		local boneCount, scripts, parts, animators = 0, 0, 0, 0
		local kinds = {}
		for _, d in model:GetDescendants() do
			if d:IsA("Bone") then
				boneCount += 1
				rest[d.Name] = d.CFrame
			elseif d:IsA("LuaSourceContainer") then
				scripts += 1
			elseif d:IsA("BasePart") then
				parts += 1
			elseif d:IsA("Animator") then
				animators += 1
			end
		end
		for _, child in model:GetChildren() do
			table.insert(kinds, child.Name .. "<" .. child.ClassName .. ">")
		end
		local cf, size = model:GetBoundingBox()
		local missingA, posA, rotA = compare(rest, templates.FanRig_A)
		local missingV, posV, rotV = compare(rest, templates.Volt)
		add(string.format("entry %d [%s] model %s pos (%.1f, %.1f, %.1f) size (%.1f, %.1f, %.1f) scale %.4f | bones %d parts %d animators %d scripts %d | children: %s", index, table.concat(sequences, ","), model:GetFullName(), cf.Position.X, cf.Position.Y, cf.Position.Z, size.X, size.Y, size.Z, model:GetScale(), boneCount, parts, animators, scripts, table.concat(kinds, ", ")))
		add(string.format("    rest frames vs FanRig_A at scale 1: missing %d, worst relative position difference %.2e, worst rotation difference %.4f deg | vs Volt: missing %d, %.2e, %.4f deg", missingA, posA, rotA, missingV, posV, rotV))
	end
end
return table.concat(out, "\n")
