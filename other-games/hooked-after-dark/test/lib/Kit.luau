--!nocheck
--[[
	Game-specific helpers for Hooked After Dark tests: boot a server, join players,
	walk to fishing spots, play the reel minigame like a human, read the screen.
]]

local World = require("../engine/World")
local Engine = World.Engine
local Bundle = require("../build/Bundle")

local task = Engine.task
local S = Engine.S
local V3 = Engine.datatypes.Vector3

local Kit = {}
math.randomseed(1234)
Kit.Engine = Engine
Kit.World = World
Kit.task = task
Kit.S = S
Kit.V3 = V3

-- Fishing spots (dock top is y=6, character root stands ~3 studs above)
Kit.SPOTS = {
	safe = { pos = V3.new(0, 9, 44), look = V3.new(0, 0, 1) }, -- south side of THE DROP ring (fishing spot)
	deepEast = { pos = V3.new(40, 9, 84), look = V3.new(-1, 0, 0) }, -- east side of the ring
	pier = { pos = V3.new(0, 9, 10), look = V3.new(0, 0, 1) }, -- on the pier: no fishing, no Lurker
	land = { pos = V3.new(0, 8, -30), look = V3.new(0, 0, 1) }, -- spawn, not on the dock
	market = { pos = V3.new(16, 7, -30), look = V3.new(1, 0, 0) }, -- in front of the Fish Market counter
}

---------------------------------------------------------------------------
-- waiting
---------------------------------------------------------------------------
function Kit.wait(t)
	return task.wait(t)
end

function Kit.waitUntil(cond, timeout, step)
	local start = S.now
	while not cond() do
		if S.now - start > (timeout or 10) then
			return false
		end
		task.wait(step or 1 / 30)
	end
	return true
end

---------------------------------------------------------------------------
-- boot / join
---------------------------------------------------------------------------
-- opts: World options + configure(ConfigTable) hook applied BEFORE server scripts run
function Kit.boot(opts)
	opts = opts or {}
	local w = World.new(Bundle, opts)
	if opts.longDay then
		-- measurement tests: a full 6-minute day so night/raids don't interrupt
		local cfg = w:serverRequire(w.services.ReplicatedStorage.Shared.Config)
		cfg.STUDIO_FAST_CYCLE = false
		cfg.DAY_LENGTH = 3600
	end
	if opts.configure then
		local cfgModule = w.services.ReplicatedStorage.Shared.Config
		local cfg = w:serverRequire(cfgModule)
		opts.configure(cfg)
	end
	w:bootServer()
	task.wait(0.2)
	return w
end

function Kit.services(w)
	return w.services.ServerScriptService.Server.Services
end

function Kit.serverModule(w, name)
	return w:serverRequire(Kit.services(w)[name])
end

function Kit.data(w, p)
	return Kit.serverModule(w, "DataService").get(p)
end

function Kit.clientState(w, p)
	local m = p.PlayerScripts.Client.Controllers.State
	return w:clientRequire(p, m)
end

function Kit.join(w, name, opts)
	local p = w:addPlayer(name or "Tester", opts)
	local ok = Kit.waitUntil(function()
		if not p.Parent then
			return true
		end
		local ps = p:FindFirstChild("PlayerScripts")
		local client = ps and ps:FindFirstChild("Client")
		if not client then
			return false
		end
		local st = Kit.clientState(w, p)
		return st.data ~= nil and p.Character ~= nil and Kit.rodEquipped(p)
	end, 15)
	return p, ok and p.Parent ~= nil
end

function Kit.rodEquipped(p)
	local c = p.Character
	return c ~= nil and c:FindFirstChild("Rod") ~= nil
end

function Kit.goTo(w, p, spotName)
	local s = Kit.SPOTS[spotName]
	w:teleport(p, s.pos, s.look)
end

---------------------------------------------------------------------------
-- screen
---------------------------------------------------------------------------
function Kit.text(w, p, name)
	local g = w:findGui(p, name)
	return g and g.Text or nil
end

function Kit.shown(w, p, name)
	local g = w:findGui(p, name)
	return g ~= nil and w:isShown(g)
end

function Kit.screenHas(w, p, pattern)
	for _, t in w:screenText(p) do
		if string.find(t, pattern) then
			return true
		end
	end
	return false
end

function Kit.clickMenu(w, p, key)
	w:click(p, w:findGui(p, "Menu_" .. key))
	task.wait(0.1)
end

function Kit.clickText(w, p, pattern)
	local b = w:findText(p, pattern, true)
	if not b then
		error("no visible button matching '" .. pattern .. "'. Screen: " .. table.concat(w:screenText(p), " | "), 2)
	end
	w:click(p, b)
	task.wait(0.1)
end

---------------------------------------------------------------------------
-- fishing
---------------------------------------------------------------------------
--[[ Human-like reel bot: looks at the bar every `reaction` seconds and decides to hold
	(line below the fish) or release (line above). Returns when the minigame closes. ]]
function Kit.playReel(w, p, reaction)
	reaction = reaction or 0.2
	local frame = w:findGui(p, "ReelFrame")
	local zone = w:findGui(p, "ReelZone")
	local marker = w:findGui(p, "ReelMarker")
	local holding = false
	local last = -1
	local start = S.now
	while frame.Visible and S.now - start < 20 do
		if S.now - last >= reaction then
			last = S.now
			local zc = zone.Position.X.Scale + zone.Size.X.Scale / 2
			local m = marker.Position.X.Scale
			local want = m < zc
			if want ~= holding then
				holding = want
				w:input(p, if want then "Began" else "Ended", "MouseButton1")
			end
		end
		task.wait(1 / 30)
	end
	if holding then
		w:input(p, "Ended", "MouseButton1")
	end
end

-- Human-like dodge bot for THE DROP climb: every `reaction` seconds it looks `lookahead`
-- seconds ahead; if the next hazard blocks its lane it presses A/D toward the nearest free lane.
function Kit.playDrop(w, p, reaction)
	-- A realistic player: sees a hazard only once it is ~60 studs above the lure (what the camera
	-- shows), then needs `reaction` seconds before pressing A/D toward the nearest free lane.
	reaction = reaction or 0.2
	local Drop = Kit.clientDrop(w, p)
	local DropLogic = w:clientRequire(p, w.services.ReplicatedStorage.Shared.DropLogic)
	local seen = {}
	local pending = {} -- { at = time, hazard = index }
	local start = S.now
	while Drop.state ~= nil and S.now - start < 40 do
		local st = Drop.state
		if st.phase == "climb" and not st.done then
			local elapsed = S.now - st.climbStart
			local speed = st.depth / st.climb
			for i, h in st.hazards do
				local visible = DropLogic.visibility(h.depth, st.light) / math.max(speed, 1)
				if not seen[i] and h.t - elapsed <= visible then
					seen[i] = true
					if math.random() > 0.05 then -- 5% of the time a human just doesn't react
						table.insert(pending, { at = S.now + reaction, hazard = i })
					end
				end
			end
			for k = #pending, 1, -1 do
				local job = pending[k]
				if S.now >= job.at then
					table.remove(pending, k)
					local h = st.hazards[job.hazard]
					if not st.resolved[job.hazard] and DropLogic.blocks(h, st.lane) then
						local best, bestDist = nil, math.huge
						for lane = 1, 3 do
							if not DropLogic.blocks(h, lane) and math.abs(lane - st.lane) < bestDist then
								best, bestDist = lane, math.abs(lane - st.lane)
							end
						end
						if best then
							local key = if best < st.lane then "A" else "D"
							for _ = 1, math.abs(best - st.lane) do
								w:input(p, "Began", "Keyboard", key)
							end
						end
					end
				end
			end
		end
		task.wait(1 / 30)
	end
end

function Kit.clientDrop(w, p)
	return w:clientRequire(p, p.PlayerScripts.Client.Controllers.Drop)
end

-- stand on a waterfall ledge
function Kit.goLedge(w, p, i)
	local WB = Kit.serverModule(w, "WorldBuilder")
	local ledge = WB.Info.ledges[i]
	local pos = (ledge.cframe * Engine.datatypes.CFrame.new(0, 0, -4)).Position
	w:teleport(p, V3.new(pos.X, ledge.top + 3, pos.Z), ledge.cframe.LookVector)
end

-- Cast once and (optionally) play the minigame. Returns "caught" | "escaped" | "failed" + fishId
function Kit.fishOnce(w, p, reaction, noReel)
	local data = Kit.data(w, p)
	local before = data.stats.caught
	if not w:activateTool(p) then
		return "notool"
	end
	local frame = w:findGui(p, "ReelFrame")
	local Drop = Kit.clientDrop(w, p)
	-- the click is handled this frame or (Deferred signals) a moment later
	Kit.waitUntil(function()
		return Kit.text(w, p, "Status") ~= "" or frame.Visible or Drop.state ~= nil
	end, 0.5)
	Kit.waitUntil(function()
		return frame.Visible or Drop.state ~= nil or Kit.text(w, p, "Status") == ""
	end, 16)
	if Drop.state ~= nil then
		-- THE DROP
		if noReel then
			Kit.waitUntil(function()
				return Drop.state == nil
			end, 40)
		else
			Kit.playDrop(w, p, reaction)
		end
		task.wait(0.6)
		if data.stats.caught > before then
			return "caught", data.bag[#data.bag] and data.bag[#data.bag].id
		end
		return "escaped"
	end
	if not frame.Visible then
		-- cast failed (toast) or no bite
		task.wait(0.3)
		return "failed"
	end
	if noReel then
		Kit.waitUntil(function()
			return not frame.Visible
		end, 20)
	else
		Kit.playReel(w, p, reaction)
	end
	task.wait(0.4)
	if data.stats.caught > before then
		return "caught", data.bag[#data.bag] and data.bag[#data.bag].id
	end
	return "escaped"
end

function Kit.setPower(w, p, power)
	local d = Kit.data(w, p)
	d.power = power
	Kit.serverModule(w, "DataService").push(p)
	task.wait(0.2)
end

function Kit.plot(w, p)
	local WorldBuilder = Kit.serverModule(w, "WorldBuilder")
	return WorldBuilder.Info.plots[p:GetAttribute("Plot")]
end

-- walk onto your own collect pad
function Kit.collect(w, p)
	local plot = Kit.plot(w, p)
	local pad = plot.pad
	w:teleport(p, pad.Position + V3.new(0, 3, 0), V3.new(0, 0, 1))
	w:touch(p, pad)
	task.wait(0.3)
end

-- display bag fish #i through the AQUARIUM panel UI
function Kit.displayViaUI(w, p, i)
	local panel = w:findGui(p, "Panel")
	if not panel.Visible or not string.find(Kit.text(w, p, "PanelTitle") or "", "Aquarium") then
		Kit.clickMenu(w, p, "Fish")
	end
	local row = w:findGui(p, "Bag" .. i)
	if not row then
		error("no bag row " .. i .. ". Screen: " .. table.concat(w:screenText(p), " | "))
	end
	w:click(p, row:FindFirstChild("Action"))
	task.wait(0.3)
	Kit.clickText(w, p, "^X$") -- close the panel again
end

function Kit.sell(w, p)
	Kit.goTo(w, p, "market")
	local prompt = w.workspace.Map.FishMarket.Counter:FindFirstChildOfClass("ProximityPrompt")
	w:triggerPrompt(p, prompt)
	task.wait(0.3)
end

-- Phase helpers (Studio fast cycle: 75s day / 75s night)
function Kit.phase(w)
	return w.services.ReplicatedStorage:GetAttribute("Phase")
end
function Kit.waitForPhase(w, phase, timeout)
	return Kit.waitUntil(function()
		return Kit.phase(w) == phase
	end, timeout or 200, 0.25)
end

return Kit
