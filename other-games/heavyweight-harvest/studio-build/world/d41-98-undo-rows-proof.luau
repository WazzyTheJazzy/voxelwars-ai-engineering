assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-98-undo-rows-proof.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up run, report 145; Edit via execute_luau; needs _G.D41Install (d41-90); undoes and re-applies the install in ONE call)
-- The second undo of this run. The first round trip (d41-91) began in the report-141 state, where the six costume-hat Handles and Fairgoer4's two torso rows were still true, so its undo found those rows
-- already at their old value and never wrote them back (the inventory it compared does not record CanCollide either). This one starts from the applied state: read the rows -> undo (every row written back)
-- -> read the rows -> apply again -> read the rows, so that "one undo restores the old world" is shown for all twelve torso rows and all six hat Handles, not argued. The world is undone for the length of
-- the call only (the apply builds four rigs, a few seconds); nothing is saved. It does nothing, and says so, if a play session runs or a DevPlayLock is set (somebody may be about to play).
-- (Run twice, the same text. The first run found the six hat Handles at true again before it started: the dressing passes of d41-93 and d41-42 had taken the hats off the rigs, and the engine sets a Handle's
-- CanCollide true when it does that (d41-101, d41-102), so its undo found the hats already true and wrote only the torso rows. The second run came after an apply had set the hats false again and wrote all
-- eighteen rows back: that is the proof quoted in report 145.)
local D: any = (_G :: any).D41Install
assert(D and D.run, "load d41-90-install.luau first")
local RunService = game:GetService("RunService")
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local MAP = workspace:WaitForChild("Map")
if RunService:IsRunning() then
	return "a play session is running: nothing changed"
end
if SS:GetAttribute("DevPlayLock") ~= nil then
	return "DevPlayLock is set (" .. tostring(SS:GetAttribute("DevPlayLock")) .. "): nothing changed, look again in 2 minutes"
end
local RIGS = { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" }
local function partsIn(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local function hatHandle(name: string): BasePart?
	local rig = MAP.Hub.People:FindFirstChild(name)
	local hat: Instance? = if rig then rig:FindFirstChild("CostumeHat") else nil
	if not hat then
		for _, c in SS.SeasonParked:GetChildren() do
			if c.Name == "CostumeHat" and c:GetAttribute("ParkedFrom") == "Map/Hub/People/" .. name then
				hat = c
				break
			end
		end
	end
	local h = if hat then hat:FindFirstChild("Handle") else nil
	return if h and h:IsA("BasePart") then h else nil
end
local function rows(label: string): string
	local torsoTrue, hatTrue, hatMissing = 0, 0, 0
	for _, name in RIGS do
		local rig = MAP.Hub.People[name]
		for _, pn in { "UpperTorso", "LowerTorso" } do
			if (rig[pn] :: BasePart).CanCollide then
				torsoTrue += 1
			end
		end
		local h = hatHandle(name)
		if not h then
			hatMissing += 1
		elseif h.CanCollide then
			hatTrue += 1
		end
	end
	local assets = RS:WaitForChild("Assets")
	return string.format(
		"%s: torso rows CanCollide true %d of 12; hat Handles CanCollide true %d of 6 (missing %d); FolkMark %d; Assets.People %s; Assets.LanternFaces %s; Map %d, Hub %d, FairNpc %d",
		label, torsoTrue, hatTrue, hatMissing, #CS:GetTagged("FolkMark"), if assets:FindFirstChild("People") then "there" else "gone", if assets:FindFirstChild("LanternFaces") then "there" else "gone", partsIn(MAP), partsIn(MAP.Hub), #CS:GetTagged("FairNpc")
	)
end
local function head(s: string, n: number): string
	local lines = s:split("\n")
	local keep = {}
	for i = 1, math.min(n, #lines) do
		table.insert(keep, "  " .. lines[i])
	end
	return table.concat(keep, "\n")
end
local out = {}
local t0 = os.clock()
table.insert(out, rows("BEFORE (applied)"))
local undone = D.run("undo")
table.insert(out, "UNDO\n" .. head(undone, 5))
table.insert(out, rows("UNDONE"))
local applied = D.run("apply")
table.insert(out, "APPLY\n" .. head(applied, 5))
table.insert(out, rows("AFTER (applied again)"))
table.insert(out, string.format("undo to apply took %.1f s", os.clock() - t0))
return table.concat(out, "\n")
