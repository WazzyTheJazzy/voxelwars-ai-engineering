-- d41-163-play-ceremony-state-reads.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel of the ceremony session (S5, lock 1792200026); READ ONLY; no place assert: it writes nothing)
-- The two small reads sent during the weigh-off session, one after the other, each an execute_luau call of its own (the blocks below share one file; this file is not meant to be run as one chunk). Saved after the run in
-- the closing pass of this report; the calls are as sent.

-- block 1 (sent about 1 minute before the boundary): the entrants, the ceremony attribute, the podium's first place and the people's states
do
	local RS = game:GetService("ReplicatedStorage")
	local podium = workspace.Map.Hub.Podium
	local _ = string.format("server now %.2f; ContestEntrants %s, CeremonyUntil %s, Podium1 %s lbs / %s / %s; CeremonyPhase %s\n%s", workspace:GetServerTimeNow(), tostring(RS:GetAttribute("ContestEntrants")), tostring(RS:GetAttribute("ContestCeremonyUntil")), tostring(RS:GetAttribute("Podium1Lbs")), tostring(RS:GetAttribute("Podium1Grower")), tostring(RS:GetAttribute("Podium1UserId")), tostring(podium:GetAttribute("CeremonyPhase")), _G.WB155.people())
	-- (the call returned that string)
end

-- block 2 (sent about 25 s before the boundary): the entrants again and the last cheer
do
	local RS = game:GetService("ReplicatedStorage")
	local _ = string.format("server now %.2f; ContestEntrants %s; to boundary %.1f s; Podium1 %s lbs user %s; LastCheer %s", workspace:GetServerTimeNow(), tostring(RS:GetAttribute("ContestEntrants")), 1792200150 - workspace:GetServerTimeNow(), tostring(RS:GetAttribute("Podium1Lbs")), tostring(RS:GetAttribute("Podium1UserId")), tostring(workspace.ClientFx.People:GetAttribute("LastCheer")))
	-- (the call returned that string)
end
