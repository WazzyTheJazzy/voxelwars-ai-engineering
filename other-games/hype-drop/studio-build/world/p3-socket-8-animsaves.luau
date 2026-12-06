assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 socketing, chunk 8: tidy ServerStorage.RBX_ANIMSAVES so the Animation Editor can reopen the clips later.
--   * Crowd_Dance, Crowd_FistPump, Crowd_Jump move into the existing entry whose Value is Assets.Crowd.FanRig_A (it holds
--     Crowd_Groove and Crowd_Cheer; the pilot named it "Scene").
--   * Rival_Wave and Rival_Bow move into a NEW ObjectValue "Volt" whose Value is Assets.Rigs.Volt.
--   * Assets.Rigs.Volt.AnimSaves is re-pointed at that new entry (the clone still pointed at the Volt_Import entry).
--   * The ObjectValues that pointed at the import rigs (Volt_Import and the five Clip_ rigs) are destroyed.
-- Entries are matched by name AND by Value (the import rig in Workspace), so nothing else is touched: not the pilot's two old
-- "Scene" entries whose Value is unparented, not DJ_R15Rig's entry (the luau-scripter's).
-- Idempotent: a second run finds the moved clips already in place and the old entries gone.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local saves = ServerStorage:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "ServerStorage.RBX_ANIMSAVES missing")
local fanTemplate = ReplicatedStorage.Assets.Crowd.FanRig_A
local voltTemplate = ReplicatedStorage.Assets.Rigs.Volt

local fanEntry
local fanEntries = 0
local voltEntry
for _, child in ipairs(saves:GetChildren()) do
	if child:IsA("ObjectValue") and child.Value == fanTemplate then
		fanEntry = child
		fanEntries += 1
	elseif child:IsA("ObjectValue") and child.Value == voltTemplate then
		voltEntry = child
	end
end
assert(fanEntries == 1, "expected exactly one entry for FanRig_A, found " .. fanEntries)

if not voltEntry then
	voltEntry = Instance.new("ObjectValue")
	voltEntry.Name = "Volt"
	voltEntry.Value = voltTemplate
	voltEntry.Parent = saves
end

-- entry name, the import rig it pointed at, the clip, the destination entry
local MOVES = {
	{ "Clip_Crowd_Dance", "Crowd_Dance", fanEntry },
	{ "Clip_Crowd_FistPump", "Crowd_FistPump", fanEntry },
	{ "Clip_Crowd_Jump", "Crowd_Jump", fanEntry },
	{ "Clip_Rival_Wave", "Rival_Wave", voltEntry },
	{ "Clip_Rival_Bow", "Rival_Bow", voltEntry },
}
local log = {}
for _, move in ipairs(MOVES) do
	local entryName, clipName, destination = move[1], move[2], move[3]
	local source
	for _, child in ipairs(saves:GetChildren()) do
		if child:IsA("ObjectValue") and child.Name == entryName and child.Value == workspace:FindFirstChild(entryName) then
			source = child
		end
	end
	if source then
		local clip = source:FindFirstChild(clipName)
		assert(clip and clip:IsA("KeyframeSequence"), entryName .. " has no KeyframeSequence " .. clipName)
		assert(not destination:FindFirstChild(clipName), destination.Name .. " already holds " .. clipName)
		clip.Parent = destination
		table.insert(log, string.format("moved %s from %s into %s -> %s", clipName, entryName, destination.Name, destination.Value:GetFullName()))
	else
		table.insert(log, entryName .. ": source entry not found (already moved?)")
	end
end

-- the Volt template's editor pointer
local pointer = voltTemplate:FindFirstChild("AnimSaves")
if pointer and pointer:IsA("ObjectValue") then
	pointer.Value = voltEntry
	table.insert(log, "Rigs.Volt.AnimSaves -> " .. voltEntry:GetFullName())
end

-- destroy the entries that pointed at the import rigs (only those, only when matched by Value)
local destroyed = {}
local OLD = { "Volt_Import", "Clip_Crowd_Dance", "Clip_Crowd_FistPump", "Clip_Crowd_Jump", "Clip_Rival_Wave", "Clip_Rival_Bow" }
for _, oldName in ipairs(OLD) do
	for _, child in ipairs(saves:GetChildren()) do
		if child:IsA("ObjectValue") and child.Name == oldName and child.Value == workspace:FindFirstChild(oldName) then
			local leftovers = {}
			for _, k in ipairs(child:GetChildren()) do table.insert(leftovers, k.Name) end
			table.insert(destroyed, oldName .. " [still held: " .. table.concat(leftovers, ", ") .. "]")
			child:Destroy()
		end
	end
end
table.insert(log, "destroyed: " .. table.concat(destroyed, "; "))
return table.concat(log, "\n")
