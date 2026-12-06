assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- capture aid (part of chunk 14's temporary sandbox): hide the sandbox ScreenGui so the wall capture is unobstructed
local sandbox = game:GetService("StarterGui"):FindFirstChild("XdShowtimeLook")
if sandbox then
	sandbox.Enabled = false
end
return "sandbox enabled=" .. tostring(sandbox and sandbox.Enabled)
