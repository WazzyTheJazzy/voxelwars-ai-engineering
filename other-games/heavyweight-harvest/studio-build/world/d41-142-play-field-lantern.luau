assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-142-play-field-lantern.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel; the Lantern Night part of a session)
-- Run right after the live season clock was set to a Lantern Night (d41-133's hook, CLOCK 1793477310 = Sat 31 Oct 2026 20:08:30 UTC for SET "A", 1792973310 = Mon 26 Oct 2026 00:08:30 UTC for SET "B"), with the
-- people already at their anchors (WB.round(540) before the clock call, so that Rosie and Bert may leave their pre-season routes for the field ones): the round time goes to 300 (Rosie at T4W, Bert at T5W), the
-- speech card and the stage models go, and a camera timeline of the SET's poses starts 12 s after the call, seven seconds a pose: along the BedWalk and across it at the giants' lantern faces (Fern smile, Theo wow,
-- Mabel stars, Rosie wink, Bert sleepy: the giants face the walk, the north row (Beds 4-6, z -165) toward +Z, the south row (Beds 1-3, z -129) toward -Z; the walk's centre line is z -147).
-- The Hub session's text ran with SET "A"; the second field run with SET "B" (the one line below replaced).
local SET = "A"
local WB = _G.WB155
local out = {}
table.insert(out, WB.round(300))
WB.unsay()
local stage = workspace:FindFirstChild("WB155Stage")
if stage then
	for _, c in stage:GetChildren() do
		if string.sub(c.Name, 1, 11) == "WB155Look_" then
			c:Destroy()
		end
	end
end
local POSES = {
	A = {
		{ dt = 0, eye = Vector3.new(121, 3.0, -147.5), at = Vector3.new(178, 7.5, -148), fov = 64 }, -- FA1 arch hero (under the garland arch, looking east)
		{ dt = 7, eye = Vector3.new(92, 3.0, -147), at = Vector3.new(146, 6.0, -147), fov = 66 }, -- FA2 gateway
		{ dt = 14, eye = Vector3.new(106, 2.6, -146.5), at = Vector3.new(116, 5.6, -165), fov = 46 }, -- FA3 Rosie's wink from the walk
		{ dt = 21, eye = Vector3.new(131, 2.6, -146.2), at = Vector3.new(131, 5.8, -165), fov = 58 }, -- FA4 between Rosie and Bert
		{ dt = 28, eye = Vector3.new(161, 2.6, -146.2), at = Vector3.new(161, 5.8, -165), fov = 58 }, -- FA5 between Bert and Mabel
		{ dt = 35, eye = Vector3.new(161, 2.6, -147.8), at = Vector3.new(161, 5.4, -129), fov = 58 }, -- FA6 the south row: Fern and Theo
		{ dt = 42, eye = Vector3.new(186, 2.8, -146.6), at = Vector3.new(120, 6.0, -150), fov = 62 }, -- FA7 from the east end looking west
	},
	B = {
		{ dt = 0, eye = Vector3.new(121, 3.0, -147.5), at = Vector3.new(178, 7.5, -148), fov = 64 }, -- FB1 arch hero
		{ dt = 7, eye = Vector3.new(131, 2.6, -146.2), at = Vector3.new(131, 5.8, -165), fov = 58 }, -- FB2 between Rosie and Bert
		{ dt = 14, eye = Vector3.new(92, 3.0, -147), at = Vector3.new(146, 6.0, -147), fov = 66 }, -- FB3 gateway
	},
}
local su = workspace:GetServerTimeNow()
local du = DateTime.now().UnixTimestampMillis / 1000
local t0 = su + 12
table.insert(out, WB.timeline(POSES[SET], t0))
table.insert(out, string.format("SET %s: server now %.3f; t0 server %.3f = machine %.3f (frames: StartAt machine %.3f, Every 7, %d frames)", SET, su, t0, du + 12, du + 16, #POSES[SET]))
return table.concat(out, "\n")
