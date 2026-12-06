-- d41-117-play-wait-giants.luau (world-builder, giant-pumpkin v2 drop 4.1 card-frames run, report 148; execute_luau with datamodel_type "Client" in a play session started under ServerStorage.DevPlayLock; READ ONLY; no place assert: it writes nothing)
-- (the wait for the client to draw the growers' giants; reads hooks only)
-- Waits for Workspace.ClientFx, its Growers and People folders, then until GrowerBeds' hook Giants reads 5 (at most 45 s), and returns what it saw. In the first card-frame session it returned
-- "waited 0.0 s: Giants 5, People Shown 4, ClientFx children 8": the client had drawn the giants by the time the play call returned.
-- (Saved after it ran: the file name and these description lines are the only lines added; the code is as sent.)
local fx = workspace:WaitForChild("ClientFx", 60)
local gf = fx and fx:WaitForChild("Growers", 30)
local pf = fx and fx:WaitForChild("People", 30)
local t0 = os.clock()
while gf and (gf:GetAttribute("Giants") or 0) < 5 and os.clock() - t0 < 45 do
	task.wait(0.5)
end
return string.format("waited %.1f s: Giants %s, People Shown %s, ClientFx children %d", os.clock() - t0, tostring(gf and gf:GetAttribute("Giants")), tostring(pf and pf:GetAttribute("Shown")), if fx then #fx:GetChildren() else -1)
