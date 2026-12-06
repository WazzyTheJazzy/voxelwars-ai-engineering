--!nocheck
-- Test runner: executes every test in Tests.luau on a fresh simulated world and prints a report.
local Kit = require("./lib/Kit")
local Engine = Kit.Engine
local S = Engine.S
local Tests = require("./Tests")
local Filter = require("./build/Filter")
local Mode = require("./build/Mode")
Engine.deferred = Mode == "deferred"
print("signal mode: " .. (if Engine.deferred then "Deferred" else "Immediate"))

local FRAME = 1 / 30
local results = {}

local function resetEngine()
	table.clear(Engine.errors)
	table.clear(Engine.warnings)
	table.clear(Engine.logs)
	table.clear(S.queue)
	table.clear(Engine.frameSignals)
	for _, w in Engine.worlds do
		w.dead = true
		w.serverCtx.dead = true
		for _, c in w.clients do
			c.dead = true
		end
	end
	table.clear(Engine.worlds)
	table.clear(Engine.dataStoreBackend)
end

for _, tc in Tests.tests do
	if Filter ~= "" and not string.find(string.lower(tc.name), string.lower(Filter), 1, true) then
		continue
	end
	resetEngine()
	local r = { name = tc.name, checks = {}, notes = {}, errors = {}, ok = true }
	local AbortMarker = {}
	local t = {}
	function t.check(cond, msg)
		table.insert(r.checks, { ok = cond and true or false, msg = msg })
		if not cond then
			r.ok = false
		end
		return cond
	end
	function t.require(cond, msg)
		t.check(cond, msg)
		if not cond then
			error(AbortMarker)
		end
	end
	function t.note(msg)
		table.insert(r.notes, msg)
	end
	local startTime = S.now
	local finished = false
	local co = Engine.newThread(Engine.harnessCtx, function()
		local ok, err = pcall(tc.fn, t)
		if not ok and err ~= AbortMarker then
			r.ok = false
			table.insert(r.errors, "TEST CODE ERROR: " .. tostring(err))
		end
		finished = true
	end)
	Engine.resume(co)
	local wall = os.clock()
	while not finished do
		Engine.step(FRAME)
		if S.now - startTime > tc.timeout then
			r.ok = false
			table.insert(r.errors, string.format("TIMEOUT after %ds of game time", tc.timeout))
			break
		end
	end
	r.virtual = S.now - startTime
	r.wall = os.clock() - wall
	for _, e in Engine.errors do
		if tc.allowErrors and string.find(e.err, "INTENTIONAL", 1, true) then
			continue -- errors the test injected on purpose
		end
		table.insert(r.errors, string.format("[%s @%.1fs] %s\n%s", e.ctx, e.time - startTime, e.err, e.trace))
		r.ok = false
	end
	r.warnings = {}
	for _, wn in Engine.warnings do
		table.insert(r.warnings, string.format("[%s @%.1fs] %s", wn.ctx, wn.time - startTime, wn.msg))
	end
	table.insert(results, r)
	print(string.format("%s  %s  (%.0fs game / %.1fs real)", if r.ok then "PASS" else "FAIL", tc.name, r.virtual, r.wall))
	for _, c in r.checks do
		if not c.ok then
			print("      ✗ " .. tostring(c.msg))
		end
	end
	for _, n in r.notes do
		print("      · " .. n)
	end
	for _, e in r.errors do
		print("      ! " .. string.gsub(e, "\n", "\n        "))
	end
	for _, wn in r.warnings do
		print("      ~ " .. wn)
	end
end

local passed = 0
for _, r in results do
	if r.ok then
		passed += 1
	end
end
print(string.rep("-", 70))
print(string.format("%d/%d tests passed", passed, #results))
