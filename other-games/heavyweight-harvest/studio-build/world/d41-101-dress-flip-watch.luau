assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-101-dress-flip-watch.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up run, report 145; Edit via execute_luau; needs _G.D4Install (d4-90) and _G.D41Install (d41-90); READ ONLY apart from the dressing, put back and asserted)
-- d41-100 watched the six CostumeHat Handles for 75 s with nothing else going on and saw no change. The two flips back to true both came after a dressing pass (d41-93 and d41-42; d41-99, whose reads right after
-- each dress() still showed false). This runs one pass, halloween -> open -> preopen, and reads the six Handles every second for 12 s after each step and for 30 s after the last, printing the second at which
-- a Handle changes: a flip a few seconds after a re-parent would say the re-parent (or what the shared place does with it) is the cause.
local D4: any = (_G :: any).D4Install
assert(D4 and D4.dress, "load d4-90-install first")
local SS = game:GetService("ServerStorage")
local MAP = workspace:WaitForChild("Map")
local RIGS = { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" }
local function handleOf(name: string): BasePart?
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
local function snapshot(): { [string]: string }
	local t = {}
	for _, name in RIGS do
		local h = handleOf(name)
		t[name] = if h then tostring(h.CanCollide) else "MISSING"
	end
	return t
end
local function show(t: { [string]: string }): string
	local p = {}
	for _, name in RIGS do
		table.insert(p, name .. "=" .. t[name])
	end
	return table.concat(p, " ")
end
local out = {}
local t0 = os.clock()
local last = snapshot()
table.insert(out, string.format("t=%3.0f start: %s", os.clock() - t0, show(last)))
local function watch(label: string, seconds: number)
	local tEnd = os.clock() + seconds
	while os.clock() < tEnd do
		task.wait(1)
		local now = snapshot()
		for _, name in RIGS do
			if now[name] ~= last[name] then
				table.insert(out, string.format("t=%3.0f %s: %s CanCollide %s -> %s", os.clock() - t0, label, name, last[name], now[name]))
			end
		end
		last = now
	end
end
local ok, err = pcall(function()
	for _, st in { "halloween", "open" } do
		table.insert(out, string.format("t=%3.0f %s", os.clock() - t0, D4.dress(st):split("\n")[1]))
		watch("after " .. st, 12)
	end
	table.insert(out, string.format("t=%3.0f %s", os.clock() - t0, D4.dress("preopen"):split("\n")[1]))
	watch("after preopen", 30)
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
	table.insert(out, D4.dress("preopen"):split("\n")[1])
end
table.insert(out, string.format("t=%3.0f end: %s", os.clock() - t0, show(snapshot())))
local n = 0
for _, c in MAP:GetDescendants() do
	if c:IsA("BasePart") then
		n += 1
	end
end
assert(n == 827 and #SS.SeasonParked:GetChildren() == 14, "the dressing is not back at preopen")
return table.concat(out, "\n")
