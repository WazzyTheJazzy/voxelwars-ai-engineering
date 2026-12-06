-- d41-132-play-wait-ready.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; execute_luau with datamodel_type "Client" in a play session started under ServerStorage.DevPlayLock; READ ONLY; no place assert: it writes nothing)
-- Waits for Workspace.ClientFx and its Growers and People folders, until the Hub growers carry their FolkId hooks (FairFolk adopted them) and GrowerBeds' Giants reads 5 (at most 45 s), and returns what it saw;
-- also whether a ModuleScript of the game, required from here, is the game's own running instance (FairFolk.people() has the 8 people) or a second copy of its own. First session result: "waited 0.0 s: hub rigs
-- adopted 4, Giants 5, People Shown 6, ClientFx children 8; require(FairFolk).people() -> true 0": the module comes back as a SECOND copy (0 people), so the kit reads instances, never the game's modules.
-- (Saved after it ran: the file name and these description lines are the only lines added; the code is as sent.)
local fx = workspace:WaitForChild("ClientFx", 60)
local gf = fx and fx:WaitForChild("Growers", 30)
local pf = fx and fx:WaitForChild("People", 30)
local t0 = os.clock()
local function adopted(): number
	local n = 0
	local hub = workspace.Map.Hub.People
	for _, m in hub:GetChildren() do
		if m:GetAttribute("FolkId") ~= nil then
			n += 1
		end
	end
	return n
end
while os.clock() - t0 < 45 and (adopted() < 4 or (gf and (gf:GetAttribute("Giants") or 0) < 5)) do
	task.wait(0.5)
end
local ok, shared = pcall(function()
	local mod = require(game.Players.LocalPlayer.PlayerScripts.Client.FairFolk)
	return #mod.people()
end)
return string.format("waited %.1f s: hub rigs adopted %d, Giants %s, People Shown %s, ClientFx children %d; require(FairFolk).people() -> %s %s; server time %.2f", os.clock() - t0, adopted(), tostring(gf and gf:GetAttribute("Giants")), tostring(pf and pf:GetAttribute("Shown")), if fx then #fx:GetChildren() else -1, tostring(ok), tostring(shared), workspace:GetServerTimeNow())
