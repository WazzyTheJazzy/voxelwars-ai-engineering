assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-144-play-ceremony-setup.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel of a play session started under ServerStorage.DevPlayLock with d41-129's CEREMONY seed)
-- The weigh-off ceremony as a real one, for the "Who's the champ?" frames. The player's seeded slot (a young ripe Patch Pumpkin, goldenDone so that it is a plain one) is harvested through the real remote
-- (Garden_Harvest, slot 1, the call the ActionBubble's Weigh button makes): a light pumpkin (about 60 lbs) that enters the open round BELOW the fair growers (Fern 120, Theo 350, Mabel 900), so the ceremony the
-- next boundary brings has the three growers on its podium and no player name anywhere (the host's HostWinners line names the three growers; no shout is spoken for a pumpkin that light).
-- The camera: _G.WB155 holds an establishing pose now; when the server's ContestCeremonyUntil attribute (ReplicatedStorage) turns positive (the ceremony row arrives with it) a camera timeline starts from that
-- instant (WB.cerT0 = its server time) with the poses below, each some seconds long, so that the burst capture (d41-128, started before the boundary) frames the hops, the confetti, the cheer and the host's
-- line from several sides. Nothing is changed in the world: the harvest is the one real action, and the camera, the hidden own character and the badges are client-local.
local WB = _G.WB155
local RS = game:GetService("ReplicatedStorage")
local out = {}
table.insert(out, WB.hideSelf(true))
table.insert(out, "badges " .. WB.badges(true))
-- the establishing pose (the waiting pose): the podium from the viewing mark's side
table.insert(out, WB.look(Vector3.new(33, 3.4, -16), Vector3.new(47.5, 6.6, -18), 46))
local POSES = {
	{ dt = -1000, eye = Vector3.new(33, 3.4, -16), at = Vector3.new(47.5, 6.6, -18), fov = 46 }, -- Q0 the waiting pose
	{ dt = 0, eye = Vector3.new(28, 4.0, -17), at = Vector3.new(48, 6.0, -19), fov = 52 }, -- Q1 wide: the hops begin (3rd 0.4 s, 2nd 0.9 s)
	{ dt = 1.3, eye = Vector3.new(33, 3.4, -16), at = Vector3.new(47.5, 6.6, -18), fov = 46 }, -- Q2 hero: 1st hops (1.4 s), confetti, cheer, the host's line (1.6 s)
	{ dt = 3.4, eye = Vector3.new(36, 3.2, -34), at = Vector3.new(50, 5.5, -22), fov = 48 }, -- Q3 from the north-west: the podium and the gathered people behind it
	{ dt = 5.2, eye = Vector3.new(38, 2.8, -17.5), at = Vector3.new(47.5, 4.0, -19), fov = 40 }, -- Q4 close on the plates and the pumpkins' bases
	{ dt = 7.0, eye = Vector3.new(38, 3.2, -3), at = Vector3.new(50, 5.5, -22), fov = 50 }, -- Q5 from the south-west
}
WB.cerT0 = nil
local function armed()
	local until_ = RS:GetAttribute("ContestCeremonyUntil")
	if type(until_) == "number" and until_ > 0 and WB.cerT0 == nil then
		WB.cerT0 = workspace:GetServerTimeNow()
		WB.timeline(POSES, WB.cerT0)
	end
end
RS:GetAttributeChangedSignal("ContestCeremonyUntil"):Connect(armed)
armed()
table.insert(out, "director armed on ContestCeremonyUntil (now " .. tostring(RS:GetAttribute("ContestCeremonyUntil")) .. ")")
-- the weigh-in: the real remote, slot 1
local harvest = RS:WaitForChild("Remotes"):WaitForChild("Garden_Harvest")
local sent = workspace:GetServerTimeNow()
harvest:FireServer(1)
table.insert(out, string.format("Garden_Harvest fired for slot 1 at server time %.2f", sent))
table.insert(out, string.format("ContestStartsAt %s, ContestEndsAt %s, ContestEntrants %s, server now %.2f", tostring(RS:GetAttribute("ContestStartsAt")), tostring(RS:GetAttribute("ContestEndsAt")), tostring(RS:GetAttribute("ContestEntrants")), workspace:GetServerTimeNow()))
return table.concat(out, "\n")
