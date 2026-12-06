assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 4: WRITE. Moves each imported KeyframeSequence out of its import entry
-- (an ObjectValue named "Scene" whose Value is a Workspace model named "Scene": all six import entries share that name, so each clip is matched
-- by the KeyframeSequence's own name) into the template's own RBX_ANIMSAVES entry (found by its Value: FanRig_A or Volt), renames it to its key
-- and sets Loop and Priority. Re-running is safe: a clip already moved is reported and left alone. Entries 1-5 and the empty entries 2 and 3
-- are never written to except for the six new children of the FanRig_A and Volt entries; entry 5 (DJ_R15Rig) is not touched.
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local saves = SS:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "RBX_ANIMSAVES missing")

local FAN = RS.Assets.Crowd.FanRig_A
local VOLT = RS.Assets.Rigs.Volt
-- source: the imported sequence name; key: the Config.Assets.Animations key; destination: the model whose entry receives it
local MOVES = {
	{ source = "Armature|Finger_Wag_No|baselayer", key = "Rival_Challenge", destination = VOLT, loop = false, priority = Enum.AnimationPriority.Action },
	{ source = "Armature|Headache_Relief|baselayer", key = "Rival_Spin", destination = VOLT, loop = false, priority = Enum.AnimationPriority.Action },
	{ source = "Armature|Clapping_Run|baselayer", key = "Crowd_Run", destination = FAN, loop = true, priority = Enum.AnimationPriority.Action },
	{ source = "Armature|Gangnam_Groove|baselayer", key = "Rival_Dance", destination = VOLT, loop = true, priority = Enum.AnimationPriority.Action },
	{ source = "Armature|Cheer_with_Both_Hands|baselayer", key = "Crowd_HandWave", destination = FAN, loop = true, priority = Enum.AnimationPriority.Action },
	{ source = "Armature|Wave_One_Hand|baselayer", key = "Crowd_Sway", destination = FAN, loop = true, priority = Enum.AnimationPriority.Movement },
}

local function entryFor(value: Instance): ObjectValue
	local found: ObjectValue? = nil
	local count = 0
	for _, child in saves:GetChildren() do
		if child:IsA("ObjectValue") and child.Value == value then
			found = child
			count += 1
		end
	end
	assert(found and count == 1, string.format("expected exactly one RBX_ANIMSAVES entry for %s, found %d", value:GetFullName(), count))
	return found
end

local out = {}
for _, move in MOVES do
	local destEntry = entryFor(move.destination)
	-- the import entries: ObjectValues whose Value is a Model named "Scene" parented to Workspace
	local matches = {}
	for _, entry in saves:GetChildren() do
		if entry:IsA("ObjectValue") and entry.Value and entry.Value:IsA("Model") and entry.Value.Name == "Scene" and entry.Value.Parent == workspace then
			local sequence = entry:FindFirstChild(move.source)
			if sequence and sequence:IsA("KeyframeSequence") then
				table.insert(matches, sequence)
			end
		end
	end
	local existing = destEntry:FindFirstChild(move.key)
	if #matches == 0 then
		assert(existing and existing:IsA("KeyframeSequence"), "neither the import " .. move.source .. " nor " .. move.key .. " exists")
		table.insert(out, string.format("%s: already moved (%s.%s)", move.key, destEntry:GetFullName(), move.key))
	else
		assert(#matches == 1, "more than one import holds " .. move.source)
		assert(existing == nil, destEntry:GetFullName() .. " already has a child named " .. move.key)
		assert(destEntry:FindFirstChild(move.key .. "_Fixed") == nil, destEntry:GetFullName() .. " already has " .. move.key .. "_Fixed")
		local sequence = matches[1]
		sequence.Name = move.key
		sequence.Parent = destEntry
		table.insert(out, string.format("%s: moved into entry -> %s", move.key, move.destination:GetFullName()))
	end
	local sequence = destEntry:FindFirstChild(move.key) :: KeyframeSequence
	sequence.Loop = move.loop
	sequence.Priority = move.priority
	table.insert(out, string.format("    %s.%s: %d keyframes, Loop %s, Priority %s", destEntry:GetFullName(), sequence.Name, #sequence:GetKeyframes(), tostring(sequence.Loop), sequence.Priority.Name))
end
return table.concat(out, "\n")
