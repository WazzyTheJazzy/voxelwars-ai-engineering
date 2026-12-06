assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 9: clean the default scene (task item 7).
--   * Workspace.DJ_R15Rig (the Phase 3 DJ clip authoring rig) is moved UNCHANGED into the new folder ServerStorage.AuthoringRigs, so players never see it.
--     It goes back to Workspace only for clip editing (the ObjectValue ServerStorage.RBX_ANIMSAVES.DJ_R15Rig keeps pointing at the same instance).
--   * the default Workspace.Baseplate and Workspace.SpawnLocation are destroyed (Arena.Floor and Arena.SpawnLocation replace them). Run after the Arena exists.
-- Run through execute_luau (Edit). Idempotent.
local ServerStorage = game:GetService("ServerStorage")
assert(workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Arena") and workspace.Map.Arena:FindFirstChild("Floor") and workspace.Map.Arena:FindFirstChild("SpawnLocation"), "the Arena floor and spawn must exist first")

local out = {}
local function log(s)
	out[#out + 1] = s
end

-- the rig
local authoring = ServerStorage:FindFirstChild("AuthoringRigs")
if not authoring then
	authoring = Instance.new("Folder")
	authoring.Name = "AuthoringRigs"
	authoring.Parent = ServerStorage
end
local rig = workspace:FindFirstChild("DJ_R15Rig")
if rig then
	local before = rig:GetPivot()
	local count = #rig:GetDescendants()
	rig.Parent = authoring
	local after = rig:GetPivot()
	log(string.format("DJ_R15Rig moved to %s; descendants %d -> %d; pivot unchanged %s (%s)", rig:GetFullName(), count, #rig:GetDescendants(), tostring(before == after), tostring(after.Position)))
else
	log("DJ_R15Rig not in Workspace (already moved?): AuthoringRigs holds " .. #authoring:GetChildren() .. " child(ren)")
end
local link = ServerStorage:FindFirstChild("RBX_ANIMSAVES") and ServerStorage.RBX_ANIMSAVES:FindFirstChild("DJ_R15Rig")
log("RBX_ANIMSAVES.DJ_R15Rig -> " .. tostring(link and link.Value and link.Value:GetFullName()))

-- the defaults (their values go in the report for ROLLBACK)
local base = workspace:FindFirstChild("Baseplate")
if base then
	log(string.format("DESTROY Workspace.Baseplate [%s] size %s pos %s Material %s Color %s", base.ClassName, tostring(base.Size), tostring(base.Position), tostring(base.Material), tostring(base.Color)))
	base:Destroy()
end
local tpl = workspace:FindFirstChild("SpawnLocation")
if tpl then
	log(string.format("DESTROY Workspace.SpawnLocation [%s] size %s pos %s Neutral %s Duration %s Enabled %s", tpl.ClassName, tostring(tpl.Size), tostring(tpl.Position), tostring(tpl.Neutral), tostring(tpl.Duration), tostring(tpl.Enabled)))
	tpl:Destroy()
end

local names = {}
for _, c in ipairs(workspace:GetChildren()) do
	names[#names + 1] = c.Name .. "[" .. c.ClassName .. "]"
end
log("Workspace children now: " .. table.concat(names, ", "))
return table.concat(out, "\n")
