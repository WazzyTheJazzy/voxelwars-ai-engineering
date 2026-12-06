-- HYPE DROP client test hook. PLAY-SESSION ONLY: never run this in Edit, never save the place
-- while the hook exists. Written by luau-scripter run S3 (cycle 2, Phase 2) with the Game Master's
-- approval; S4 and the play-testers may reuse it.
--
-- Why: an execute_luau `require` in the Client datamodel gets its own fresh copy of a module
-- (ClientState reports hasClock false and has no context during a playing track), so it cannot
-- reach the running game's module state. This chunk creates, at runtime in the Client datamodel of
-- a play session, a LocalScript in PlayerScripts. Being a game script, its `require` returns the
-- game's own module instances. It answers calls through a BindableFunction beside it.
--
-- Rules:
-- - Run it only through execute_luau with datamodel_type "Client" while a play session runs. The
--   asserts below refuse Edit and the server.
-- - It calls only the allowlisted client functions below and returns their results. Those are
--   presentation hooks: none fires a remote or touches server state, and nothing is saved.
-- - Before stopping play, run it again with MODE = "remove". Then, back in Edit, confirm that no
--   instance named ClientTestHook or ClientTestHookCall exists anywhere.
--
-- Use (each step is one execute_luau call, datamodel_type "Client"):
--   1. This chunk with MODE = "install". It returns "installed" once the hook answers.
--   2. Calls, for example:
--        local call = game.Players.LocalPlayer.PlayerScripts.ClientTestHookCall
--        return call:Invoke("StageFx", "rivalPlay", "win")
--        return call:Invoke("ClientState", "setShowtime", { id = "BossVictory", version = "long", cinematic = true })
--        return call:Invoke("CameraRig", "playShot", "VenueHero")
--      Each Invoke returns { ok = true, results = { ... } } or { ok = false, error = "..." }.
--   3. This chunk with MODE = "remove". It returns what it removed.

local MODE = "install" -- "install" or "remove"

assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
local RunService = game:GetService("RunService")
assert(RunService:IsStudio(), "Studio only")
assert(RunService:IsClient() and RunService:IsRunning(), "play-session Client datamodel only")

local Players = game:GetService("Players")
local playerScripts = Players.LocalPlayer:WaitForChild("PlayerScripts")
local HOOK_NAME = "ClientTestHook"
local CALL_NAME = "ClientTestHookCall"

local function removeHook(): { string }
	local removed = {}
	for _, name in { HOOK_NAME, CALL_NAME } do
		local existing = playerScripts:FindFirstChild(name)
		while existing do
			table.insert(removed, existing:GetFullName())
			existing:Destroy()
			existing = playerScripts:FindFirstChild(name)
		end
	end
	return removed
end

if MODE == "remove" then
	local removed = removeHook()
	return if #removed > 0 then "removed " .. table.concat(removed, ", ") else "nothing to remove"
end
assert(MODE == "install", "MODE must be install or remove")
removeHook()

-- The hook's own source (it runs as a game LocalScript, so require returns the live modules).
local HOOK_SOURCE = [==[
local RunService = game:GetService("RunService")
if not (RunService:IsStudio() and RunService:IsClient() and RunService:IsRunning()) then
	return
end
local client = script.Parent:WaitForChild("Client")
local call = script.Parent:WaitForChild("ClientTestHookCall")
-- The functions a test may call: the Showtime hooks of run S3 and their read-backs. Nothing here
-- fires a remote or writes server state.
local ALLOWED = {
	ClientState = {
		tickerY = true, wallDockX = true, countInStart = true, boothCentreX = true,
		showtime = true, setShowtime = true, zone = true, setZone = true, showtimeReady = true,
		cameraMode = true, beatNow = true, boothIndex = true, serverNow = true, trackStart = true,
		lengthBeats = true, playing = true,
	},
	StageFx = {
		rivalPlay = true, rivalSettle = true, rivalHold = true, rivalShown = true,
		holdVenueLights = true, snapVenueLight = true, sweepSpot = true, cancelSweep = true,
		fireAll = true,
	},
	CameraRig = { playShot = true, fadeShot = true, releaseShot = true, shot = true },
	CrowdFx = { showMood = true, runIn = true, holdArrivals = true, backRowHands = true },
}
local modules = {}
call.OnInvoke = function(moduleName, functionName, ...)
	local allowed = ALLOWED[moduleName]
	if allowed == nil or not allowed[functionName] then
		return { ok = false, error = "not allowed: " .. tostring(moduleName) .. "." .. tostring(functionName) }
	end
	local module = modules[moduleName]
	if module == nil then
		module = require(client:WaitForChild(moduleName))
		modules[moduleName] = module
	end
	local results = table.pack(pcall(module[functionName], ...))
	if not results[1] then
		return { ok = false, error = tostring(results[2]) }
	end
	return { ok = true, results = { table.unpack(results, 2, results.n) } }
end
script:SetAttribute("Ready", true)
]==]

local callFunction = Instance.new("BindableFunction")
callFunction.Name = CALL_NAME
callFunction.Parent = playerScripts
local hook = Instance.new("LocalScript")
hook.Name = HOOK_NAME
hook.Source = HOOK_SOURCE
hook.Parent = playerScripts
local started = os.clock()
while hook:GetAttribute("Ready") ~= true and os.clock() - started < 5 do
	task.wait(0.1)
end
if hook:GetAttribute("Ready") ~= true then
	removeHook()
	return "the hook did not start (a runtime LocalScript did not run); removed"
end
return "installed"
