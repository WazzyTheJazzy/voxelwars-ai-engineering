assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-156-play-field-lantern2.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel; the second Lantern Night run)
-- The first Lantern Night frames (d41-142) were taken from the walk at ground level, where the beds' wooden rails and the arch posts hid much of each giant and the face glowed as a detached shape at the
-- rail: this run frames each giant HEAD-ON from the walk's centre line or from across it (the giants face the walk: the north row, Beds 4-6 at z -165, toward +Z; the south row, Beds 1-3 at z -129, toward -Z), at the
-- midpoint of two arches so that no post stands in the way (the arches stand at x 100, 131, 161 and 190; the beds' centres, 116, 146 and 176, are 15 studs from the nearest), plus an arch hero and an elevated
-- oblique along the north row. Run right after the live season clock was set to the Lantern Night (d41-133's hook: SET "A" Sat 31 Oct 2026 20:08:30 UTC, 1793477310, giants 7.8-9.7 studs wide; SET "B" Mon 26 Oct
-- 2026 00:08:30 UTC, 1792973310, 4.7-6.0 wide) with the people at their anchors beforehand (WB.round(540)); the round time goes to 300 here (Rosie at T4W, Bert at T5W). The camera timeline starts at an
-- ABSOLUTE machine time (T0 below, unix seconds, a few seconds after the call) so that a burst capture started in the background before this call (d41-128 with -StartAt T0+2 -Every 2.5) takes two frames of every
-- five-second pose, 2 s and 4.5 s into it. The text below is the SET "A" run's; SET "B" ran it with the one SET line and T0 replaced.
local SET = "A"
local T0 = 0 -- replaced before the run by the absolute machine time (unix seconds) the first pose starts at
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
		{ dt = 0, eye = Vector3.new(116, 3.2, -147.5), at = Vector3.new(172, 7.5, -147.5), fov = 62 }, -- GA1 arch hero from x 116 looking east
		{ dt = 5, eye = Vector3.new(116, 3.4, -146), at = Vector3.new(116, 5.0, -162), fov = 48 }, -- GA2 Rosie's wink, head-on
		{ dt = 10, eye = Vector3.new(146, 3.4, -146), at = Vector3.new(146, 4.8, -162), fov = 48 }, -- GA3 Bert, sleepy
		{ dt = 15, eye = Vector3.new(176, 3.4, -146), at = Vector3.new(176, 5.0, -162), fov = 48 }, -- GA4 Mabel, stars
		{ dt = 20, eye = Vector3.new(146, 3.4, -148), at = Vector3.new(146, 4.9, -132), fov = 48 }, -- GA5 Fern, smile, from the north side of the walk
		{ dt = 25, eye = Vector3.new(176, 3.4, -148), at = Vector3.new(176, 5.0, -132), fov = 48 }, -- GA6 Theo, wow
		{ dt = 30, eye = Vector3.new(92, 8.5, -141), at = Vector3.new(150, 4.0, -165), fov = 50 }, -- GA7 elevated oblique along the north row
		{ dt = 35, eye = Vector3.new(92, 8.5, -153), at = Vector3.new(150, 4.0, -129), fov = 50 }, -- GA8 elevated oblique along the south row
	},
	B = {
		{ dt = 0, eye = Vector3.new(116, 3.2, -147.5), at = Vector3.new(172, 7.5, -147.5), fov = 62 }, -- GB1 arch hero
		{ dt = 5, eye = Vector3.new(116, 3.0, -148.5), at = Vector3.new(116, 4.2, -163), fov = 44 }, -- GB2 Rosie
		{ dt = 10, eye = Vector3.new(176, 3.0, -148.5), at = Vector3.new(176, 4.2, -163), fov = 44 }, -- GB3 Mabel
	},
}
local su = workspace:GetServerTimeNow()
local du = DateTime.now().UnixTimestampMillis / 1000
if T0 <= 0 then
	T0 = du + 12 -- no absolute time given: the first pose starts 12 s after the call (the burst capture is started right after it, -StartAt T0+2)
end
-- the timeline in server time: the machine clock T0 mapped onto it
table.insert(out, WB.timeline(POSES[SET], su + (T0 - du)))
table.insert(out, string.format("SET %s: machine now %.3f; first pose at machine %.3f (in %.1f s); %d poses of 5 s", SET, du, T0, T0 - du, #POSES[SET]))
return table.concat(out, "\n")
