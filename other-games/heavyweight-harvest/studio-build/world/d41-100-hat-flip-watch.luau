assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-100-hat-flip-watch.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up run, report 145; Edit via execute_luau; needs _G.D41Install (d41-90); writes only what d41-90 "apply" writes (the six hat Handles true -> false; the rest is already there))
-- The six CostumeHat Handles were found CanCollide true again, twice, minutes after d41-90 had set them false (d41-92 false; d41-98's first read true; d41-99 false; a read about a minute later true), with no
-- write of mine in between (d41-99 shows that dress() does not flip them). This sets them false through the install and then reads the six Handles every second for 75 s (the call must return)
-- and prints the second at which each one changes, so that the flip can be placed against the other session's play runs and calls.
-- (Result when it ran: no change in 76 s. The premise above, "dress() does not flip them", was wrong: d41-99 read one frame after each dress() call, and the flip lands about a second after the hats come off
-- the rigs (d41-101, d41-102). Output labels lose the first letter of each rig name, e.g. "ost" for Host: string.sub(..., 17) on "Map/Hub/People/<rig>" should have been 16; the chunk is saved as it ran.)
local D: any = (_G :: any).D41Install
assert(D and D.run, "load d41-90-install.luau first")
local SS = game:GetService("ServerStorage")
local function handles(): { [string]: BasePart }
	local t = {}
	for _, c in SS.SeasonParked:GetChildren() do
		if c.Name == "CostumeHat" then
			local h = c:FindFirstChild("Handle")
			if h and h:IsA("BasePart") then
				t[string.sub(tostring(c:GetAttribute("ParkedFrom")), 17)] = h
			end
		end
	end
	return t
end
local out = {}
local applied = D.run("apply"):split("\n")
table.insert(out, applied[1] .. " | " .. applied[2])
local hs = handles()
local state: { [string]: boolean } = {}
local names = {}
for name, h in hs do
	state[name] = h.CanCollide
	table.insert(names, name)
end
table.sort(names)
local function line(): string
	local p = {}
	for _, n in names do
		table.insert(p, n .. "=" .. tostring(hs[n].CanCollide))
	end
	return table.concat(p, " ")
end
table.insert(out, "t=0   " .. line())
local t0 = os.clock()
local flips = 0
while os.clock() - t0 < 75 do
	task.wait(1)
	for _, n in names do
		local h = hs[n]
		if not h.Parent then
			table.insert(out, string.format("t=%.0f %s: Handle gone (parent nil)", os.clock() - t0, n))
			state[n] = nil :: any
		elseif state[n] ~= nil and h.CanCollide ~= state[n] then
			flips += 1
			table.insert(out, string.format("t=%.0f %s: CanCollide %s -> %s (os.time %d)", os.clock() - t0, n, tostring(state[n]), tostring(h.CanCollide), os.time()))
			state[n] = h.CanCollide
		end
	end
end
table.insert(out, string.format("t=%.0f %s; %d flip(s) seen", os.clock() - t0, line(), flips))
return table.concat(out, "\n")
