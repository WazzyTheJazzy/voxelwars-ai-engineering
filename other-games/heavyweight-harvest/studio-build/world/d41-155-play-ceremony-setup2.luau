assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- STATUS: NOT RUN. A drafted second take that no Studio window was free for (the roblox-playtester held ServerStorage.DevPlayLock at every weigh-off boundary after the first take, 1792200150); kept as the plan for a
-- follow-up capture run, untested. Before it runs: (1) the host's line is a TextChatService bubble that her FolkBadge draws over (report 155, issue #19), so hide only her badge from the ceremony row's 1.4 s to 8 s (a
-- render step at a priority above the kit's) if a clean bubble frame is wanted; (2) put the hero pose at dt 1.2 so that it holds the first place's hop (1.4-2.0 s) and the line's start (1.6 s); (3) start the burst
-- capture with -MaxFrames 260 (the first take's 70-frame cap ended it 2.7 s into the ceremony).
-- d41-155-play-ceremony-setup2.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel of a play session started under ServerStorage.DevPlayLock with d41-129's CEREMONY seed)
-- The second take of the real weigh-off ceremony (d41-144 was the first). What the first take showed and this one changes: the first Garden_Harvest of the session went unheard because the character stood 17.7 studs from
-- Slot1's PromptAnchor (Garden.ReachStuds is 16): this one stands beside the anchor first (a client-side PivotTo of the own character, then the same Garden_Harvest remote for slot 1); the burst capture of the first take
-- stopped at its 70-frame cap 2.7 s into the ceremony (13 frames a second, not the 3 expected), so this one is run with a 260-frame cap; and the poses are re-timed around what the frames showed (the wide pose
-- frames the first two hops and their confetti well; the hero pose gets the third hop, the cheer and the host's line; a close one on the host; one from the aisle on the gathered people).
-- The director: when the server's ContestCeremonyUntil attribute (ReplicatedStorage) turns positive (the ceremony row arrives with it; the first take: about 0.75 s after the boundary) the camera timeline starts from that
-- instant (WB.cerT0 = its server time). Nothing in the world changes: the harvest is the one real action; the camera, the hidden own character and the badges are client-local.
local WB = _G.WB155
local RS = game:GetService("ReplicatedStorage")
local lp = game:GetService("Players").LocalPlayer
local out = {}
table.insert(out, WB.hideSelf(true))
table.insert(out, "badges " .. WB.badges(true))
table.insert(out, WB.look(Vector3.new(33, 3.4, -16), Vector3.new(47.5, 6.6, -18), 46)) -- the waiting pose
local POSES = {
	{ dt = 0, eye = Vector3.new(28, 4.0, -17), at = Vector3.new(48, 6.0, -19), fov = 52 }, -- P1 wide: the hops begin (3rd at 0.4 s, 2nd at 0.9 s), confetti
	{ dt = 1.8, eye = Vector3.new(33, 3.4, -16), at = Vector3.new(47.5, 6.6, -18), fov = 46 }, -- P2 hero: 1st hops (1.4 s, up to 2.0 s), the cheer (about 1.4-1.8 s), the host's line (1.6 s)
	{ dt = 3.6, eye = Vector3.new(36.5, 3.0, -9.5), at = Vector3.new(42.5, 5.8, -12), fov = 38 }, -- P3 close on the host and her line
	{ dt = 4.8, eye = Vector3.new(41, 3.0, -28.5), at = Vector3.new(55, 5.2, -31), fov = 40 }, -- P4 from the aisle: the gathered people (Rosie, Bert) cheering, Theo's pumpkin at the right
	{ dt = 6.0, eye = Vector3.new(28, 4.0, -17), at = Vector3.new(48, 6.0, -19), fov = 52 }, -- P5 wide again: the clear (3rd first) begins at 6 s
	{ dt = 8.0, eye = Vector3.new(36, 3.2, -34), at = Vector3.new(50, 5.5, -22), fov = 48 }, -- P6 from the north-west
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
-- the weigh-in: stand beside Slot1's anchor, then the real remote for slot 1
local anchor = workspace.Map.Patches.Patch1.Slot1:FindFirstChild("PromptAnchor")
local character = lp.Character
if anchor and character then
	character:PivotTo(CFrame.new(anchor.Position + Vector3.new(0, 1.5, 2)))
	task.wait(0.6)
end
local harvest = RS:WaitForChild("Remotes"):WaitForChild("Garden_Harvest")
local sent = workspace:GetServerTimeNow()
harvest:FireServer(1)
table.insert(out, string.format("Garden_Harvest fired for slot 1 at server time %.2f from beside %s", sent, tostring(anchor and anchor.Position)))
task.wait(1.0)
table.insert(out, string.format("ContestStartsAt %s, ContestEndsAt %s, ContestEntrants %s, server now %.2f", tostring(RS:GetAttribute("ContestStartsAt")), tostring(RS:GetAttribute("ContestEndsAt")), tostring(RS:GetAttribute("ContestEntrants")), workspace:GetServerTimeNow()))
return table.concat(out, "\n")
