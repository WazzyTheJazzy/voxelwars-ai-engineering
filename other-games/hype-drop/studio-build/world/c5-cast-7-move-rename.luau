assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 7: WRITE. Moves each imported clip (KeyframeSequence "Armature|<library name>|baselayer" under an
-- import entry: an ObjectValue "Scene" whose Value is a Workspace model "Scene") into the Clip Editor's OWN entry for its rig (report 10
-- finding 38: the "Hoopla" / "Knox" ObjectValues the editor created when it was opened on the templates, found by Value), renames it to
-- its key and sets Loop false and Priority Action (one-shot story gestures; the scripter can loop a track in code). The import model
-- must be the clip's own rig: 170 units tall for HOOPLA, 190 for KNOX (chunk 3: every clip's bone rest frames equal its rig import's).
-- Re-running is safe: a clip already moved is reported and left alone.
local saves = game.ServerStorage.RBX_ANIMSAVES
local MOVES = {
	{ source = "Armature|Talk_with_Hands_Open|baselayer", key = "Hoopla_Talk", rig = "Hoopla", height = 170 },
	{ source = "Armature|Headache_Relief|baselayer", key = "Hoopla_Gasp", rig = "Hoopla", height = 170 },
	{ source = "Armature|Wave_for_Help_3|baselayer", key = "Hoopla_Hype", rig = "Hoopla", height = 170 },
	{ source = "Armature|Finger_Wag_No|baselayer", key = "Knox_Block", rig = "Knox", height = 190 },
	{ source = "Armature|Talk_with_Right_Hand_Open|baselayer", key = "Knox_Talk", rig = "Knox", height = 190 },
	{ source = "Armature|victory|baselayer", key = "Knox_Yes", rig = "Knox", height = 190 },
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
	local rig = workspace:FindFirstChild(move.rig)
	assert(rig, "Workspace." .. move.rig .. " (the template on the editor stage) missing")
	local destEntry = entryFor(rig)
	assert(rig:FindFirstChild("AnimSaves") and rig.AnimSaves.Value == destEntry, move.rig .. ".AnimSaves does not point at its editor entry")
	local matches = {}
	for _, entry in saves:GetChildren() do
		if entry:IsA("ObjectValue") and entry.Name == "Scene" and entry.Value and entry.Value:IsA("Model") and entry.Value.Name == "Scene" and entry.Value.Parent == workspace then
			local sequence = entry:FindFirstChild(move.source)
			if sequence and sequence:IsA("KeyframeSequence") then
				local _, size = (entry.Value :: Model):GetBoundingBox()
				assert(math.abs(size.Y - move.height) < 0.5, move.source .. " sits on a " .. size.Y .. "-unit import, expected " .. move.height)
				table.insert(matches, sequence)
			end
		end
	end
	local existing = destEntry:FindFirstChild(move.key)
	if #matches == 0 then
		assert(existing and existing:IsA("KeyframeSequence"), "neither the import " .. move.source .. " nor " .. move.key .. " exists")
		table.insert(out, string.format("%s: already moved", move.key))
	else
		assert(#matches == 1, "more than one import holds " .. move.source)
		assert(existing == nil, destEntry:GetFullName() .. " already has a child named " .. move.key)
		local sequence = matches[1]
		sequence.Name = move.key
		sequence.Parent = destEntry
	end
	local sequence = destEntry:FindFirstChild(move.key) :: KeyframeSequence
	sequence.Loop = false
	sequence.Priority = Enum.AnimationPriority.Action
	local keyframes = sequence:GetKeyframes()
	local last = 0
	for _, k in keyframes do
		last = math.max(last, (k :: Keyframe).Time)
	end
	table.insert(out, string.format("%s.%s: %d keyframes, %.4f s, Loop %s, Priority %s", destEntry:GetFullName(), sequence.Name, #keyframes, last, tostring(sequence.Loop), sequence.Priority.Name))
end
return table.concat(out, "\n")
