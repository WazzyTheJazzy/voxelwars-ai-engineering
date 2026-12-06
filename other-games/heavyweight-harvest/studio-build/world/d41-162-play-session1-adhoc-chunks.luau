-- d41-162-play-session1-adhoc-chunks.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel; the FIRST play session, the five small chunks sent one after another after d41-127's kit, with
-- the live clock hook (d41-133, CLOCK 1792324800) between the second and the third). Each block below is one execute_luau call, in the order sent; the frames they made (a-01, a2_*, a3_* in the session scratchpad) were
-- scouting frames and none of them is delivered: the session taught that the family lingers beside the growers' row (so the Hub frames are taken at round time 60 on), that a rota grower walks away once the field is
-- open (so the Hub frames are taken with the field closed), and that the left structure of the Hub frames is scenery. (Saved after the run as the record of the five calls: each block restates one call, its `return`
-- written as a comment or a local because the blocks share one file; the calls, poses and numbers are as sent. This file is not meant to be run as one chunk.)

-- block 1: the growers' row from the south-west, round time 300, Mabel's card
do
	local WB = _G.WB155
	local out = {}
	table.insert(out, WB.hideSelf(true))
	table.insert(out, WB.round(300))
	table.insert(out, WB.say("mabel", "MabelHello"))
	table.insert(out, WB.look(Vector3.new(47, 3.2, 36), Vector3.new(58, 5.3, 20), 50))
	table.insert(out, WB.people())
	-- returned the people's states: Theo was walking his rota trip (the field open on the Nov 10 clock)
end

-- block 2: everyone to their anchors (round time 535) and a look at the people after 2.5 s
do
	local WB = _G.WB155
	local out = {}
	table.insert(out, WB.round(535))
	task.wait(2.5)
	table.insert(out, WB.people())
	-- returned: Fern, Theo, Mabel at home (Near), the family gathered at C5 and C6 (46.5, 22) and (49, 25.5), Rosie and Bert at C9 and C10
end

-- (between blocks 2 and 3: the live season clock to 1792324800, d41-133: the field closes, so no rota trip)

-- block 3: round time 300, a closer south-west pose, and the people after 2.5 s
do
	local WB = _G.WB155
	local out = {}
	table.insert(out, WB.round(300))
	table.insert(out, WB.look(Vector3.new(45, 3.0, 36), Vector3.new(58, 5.4, 21), 46))
	task.wait(2.5)
	table.insert(out, WB.people())
	-- returned: the family lingering at (59, 32) and (62, 35) beside Mabel
end

-- block 4: the first timeline (three poses of ten seconds, from 12 s after the call) with the clock check (server time against the machine's UTC clock: 0.004 s apart)
do
	local WB = _G.WB155
	local su = workspace:GetServerTimeNow()
	local du = DateTime.now().UnixTimestampMillis / 1000
	local t0 = su + 12
	local msg = WB.timeline({
		{ dt = 0, eye = Vector3.new(45, 3.0, 36), at = Vector3.new(58, 5.4, 21), fov = 46 },
		{ dt = 10, eye = Vector3.new(47, 3.2, 8.5), at = Vector3.new(58, 5.4, 22), fov = 46 },
		{ dt = 20, eye = Vector3.new(40, 3.4, 20), at = Vector3.new(58, 5.6, 20), fov = 40 },
	}, t0)
	local _ = string.format("%s\nserver now %.3f, machine UTC now %.3f (server - machine %.3f); t0 server %.3f = machine %.3f", msg, su, du, su - du, t0, du + 12)
end

-- block 5: round time 180 and the second timeline (three poses of ten seconds)
do
	local WB = _G.WB155
	local out = {}
	table.insert(out, WB.round(180))
	local su = workspace:GetServerTimeNow()
	local du = DateTime.now().UnixTimestampMillis / 1000
	local t0 = su + 10
	table.insert(out, WB.timeline({
		{ dt = 0, eye = Vector3.new(40, 3.4, 18), at = Vector3.new(58, 5.6, 19.5), fov = 42 },
		{ dt = 10, eye = Vector3.new(41, 3.0, 31), at = Vector3.new(58, 5.6, 20), fov = 44 },
		{ dt = 20, eye = Vector3.new(41, 3.2, 10), at = Vector3.new(58, 5.6, 21), fov = 44 },
	}, t0))
	table.insert(out, string.format("os.time-ish: server now %.3f; t0 server %.3f = machine %.3f", su, t0, du + 10))
	-- returned the family still beside the growers' row at round time 180 (the schedule of d41-134 shows why: it lingers from 170 to 510)
end
