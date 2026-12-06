assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-99-hat-dressing-probe.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up run, report 145; Edit via execute_luau; needs _G.D4Install (d4-90); READ ONLY apart from the dressing, put back and asserted)
-- Why did the six costume-hat Handles read CanCollide true again after d41-90 had set them false (d41-92: all false; d41-98's first read, after two dressing cycles of d41-93 and d41-42: all true)?
-- This reads, for each of the six Hub rigs, the Handle's CanCollide, CanQuery, CanTouch, Massless, Anchored and its parent path, in the dressing in force and after each dress() call: halloween (hats on the rigs),
-- open (hats parked), preopen (parked). Whatever flips is then visible at the step that flips it.
-- (Result when it ran: all six false at every read. That was not the answer: each read came one frame after its dress() call, and the flip lands about a second after the hats come off the rigs; d41-100 to
-- d41-102 found it. The chunk is saved as it ran.)
local D4: any = (_G :: any).D4Install
assert(D4 and D4.dress, "load d4-90-install first")
local SS = game:GetService("ServerStorage")
local MAP = workspace:WaitForChild("Map")
local RIGS = { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" }
local function handleOf(name: string): (BasePart?, string)
	local rig = MAP.Hub.People:FindFirstChild(name)
	local hat: Instance? = if rig then rig:FindFirstChild("CostumeHat") else nil
	local where = "on the rig"
	if not hat then
		where = "parked"
		for _, c in SS.SeasonParked:GetChildren() do
			if c.Name == "CostumeHat" and c:GetAttribute("ParkedFrom") == "Map/Hub/People/" .. name then
				hat = c
				break
			end
		end
	end
	local h = if hat then hat:FindFirstChild("Handle") else nil
	return (if h and h:IsA("BasePart") then h else nil), where
end
local function read(label: string): string
	local lines = { label }
	for _, name in RIGS do
		local h, where = handleOf(name)
		if h then
			table.insert(lines, string.format("  %-9s %-10s %s CanCollide %s CanQuery %s CanTouch %s Massless %s Anchored %s", name, where, h.ClassName, tostring(h.CanCollide), tostring(h.CanQuery), tostring(h.CanTouch), tostring(h.Massless), tostring(h.Anchored)))
		else
			table.insert(lines, "  " .. name .. " NO HANDLE")
		end
	end
	return table.concat(lines, "\n")
end
local out = {}
table.insert(out, read("in force now (preopen)"))
local ok, err = pcall(function()
	for _, st in { "halloween", "open", "preopen" } do
		table.insert(out, D4.dress(st):split("\n")[1])
		task.wait()
		table.insert(out, read("after dress " .. st))
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
	table.insert(out, D4.dress("preopen"):split("\n")[1])
end
local n = 0
for _, c in workspace.Map:GetDescendants() do
	if c:IsA("BasePart") then
		n += 1
	end
end
assert(n == 827 and #SS.SeasonParked:GetChildren() == 14, "the dressing is not back at preopen")
return table.concat(out, "\n")
