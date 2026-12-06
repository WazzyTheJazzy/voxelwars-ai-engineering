assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-102-hat-attach-detach-probe.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up run, report 145; Edit via execute_luau; needs _G.D4Install (d4-90); changes only the dressing (put back to preopen, asserted) and the six Handles' CanCollide, which it leaves as it found them)
-- d41-101 saw all six CostumeHat Handles go from CanCollide false to true one second after dress("open") parked the hats (took them off the rigs), and not after dress("halloween") put them on. This finds out
-- what the engine does on each side, with the Handles read every second for 3 s after every step:
--   1  as found (hats parked)             2  attach (dress halloween): does the value change on attach?
--   3  set all six false while attached   4  set Host's true while attached: does the engine force it back?
--   5  detach (dress open): the flip      6  set all six false while parked, wait 6 s: does a parked Handle keep a written value?
-- Ends with dress preopen, a re-read, and the six Handles at the value they had when found.
local D4: any = (_G :: any).D4Install
assert(D4 and D4.dress, "load d4-90-install first")
local SS = game:GetService("ServerStorage")
local MAP = workspace:WaitForChild("Map")
local RIGS = { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" }
local function handleOf(name: string): (BasePart?, string)
	local rig = MAP.Hub.People:FindFirstChild(name)
	local hat: Instance? = if rig then rig:FindFirstChild("CostumeHat") else nil
	local where = "on rig"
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
local function line(): string
	local p = {}
	local where = ""
	for _, name in RIGS do
		local h, w = handleOf(name)
		where = w
		table.insert(p, name .. "=" .. (if h then tostring(h.CanCollide) else "MISSING"))
	end
	return where .. ": " .. table.concat(p, " ")
end
local function setAll(v: boolean)
	for _, name in RIGS do
		local h = handleOf(name)
		if h then
			h.CanCollide = v
		end
	end
end
local out = {}
local t0 = os.clock()
local function say(s: string)
	table.insert(out, string.format("t=%3.0f %s", os.clock() - t0, s))
end
local function watch(label: string, seconds: number)
	for i = 0, seconds do
		say(string.format("%s +%ds  %s", label, i, line()))
		if i < seconds then
			task.wait(1)
		end
	end
end
local found = {}
for _, name in RIGS do
	local h = handleOf(name)
	found[name] = if h then h.CanCollide else false
end
local ok, err = pcall(function()
	say("1 as found  " .. line())
	say("2 " .. D4.dress("halloween"):split("\n")[1])
	watch("2 attached", 3)
	setAll(false)
	say("3 set all six false while attached")
	watch("3 attached", 3)
	local host = handleOf("Host")
	if host then
		host.CanCollide = true
	end
	say("4 set Host's Handle true while attached")
	watch("4 attached", 3)
	say("5 " .. D4.dress("open"):split("\n")[1])
	watch("5 detached", 3)
	setAll(false)
	say("6 set all six false while parked")
	watch("6 parked", 6)
end)
if not ok then
	say("ERROR: " .. tostring(err))
end
say("end " .. D4.dress("preopen"):split("\n")[1])
for _, name in RIGS do
	local h = handleOf(name)
	if h then
		h.CanCollide = found[name]
	end
end
say("restored to the values found: " .. line())
local n = 0
for _, c in MAP:GetDescendants() do
	if c:IsA("BasePart") then
		n += 1
	end
end
assert(n == 827 and #SS.SeasonParked:GetChildren() == 14, "the dressing is not back at preopen")
return table.concat(out, "\n")
