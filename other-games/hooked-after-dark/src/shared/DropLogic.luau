--[[
	DropLogic — the shared rules of The Drop (server generates, client plays, tests verify).

	Timeline of one drop:
	  0 ............ descend ......... bite ......... climb (dodge hazards in 3 lanes) ...... done
	A hazard at depth d is passed during the climb at  t = (1 - d / depth) * climbTime.
]]

local Config = require(script.Parent.Config)

local DropLogic = {}

export type Hazard = { t: number, depth: number, lanes: { number }, kind: string }

function DropLogic.descendTime(depth: number): number
	return 1 + depth / Config.DROP_DESCENT_SPEED
end

function DropLogic.climbTime(depth: number): number
	return Config.DROP_CLIMB_BASE + depth / Config.DROP_CLIMB_PER
end

-- x offset (studs from the hole centre) of a lane 1..3
function DropLogic.laneOffset(lane: number): number
	return (lane - (Config.DROP_LANES + 1) / 2) * Config.DROP_LANE_SPACING
end

-- Deterministic hazard schedule for a drop. Every hazard leaves at least one lane free.
function DropLogic.hazards(depth: number, tier: number, isNight: boolean, seed: number): { Hazard }
	local rng = Random.new(seed)
	local climb = DropLogic.climbTime(depth)
	local rate = Config.DROP_HAZARD_RATE + Config.DROP_HAZARD_RATE_PER_TIER * tier + (if isNight then Config.DROP_HAZARD_RATE_NIGHT else 0)
	local count = math.floor(climb * rate)
	local list = {}
	local t = 0.9
	local lastLanes = {}
	for _ = 1, count do
		t += Config.DROP_HAZARD_MIN_GAP + rng:NextNumber() * Config.DROP_HAZARD_MIN_GAP
		if t > climb - 0.4 then
			break
		end
		local d = depth * (1 - t / climb)
		local kind, lanes
		if d >= Config.DROP_TENTACLE_DEPTH and rng:NextNumber() < (if isNight then 0.4 else 0.25) then
			kind = "tentacle"
			local first = rng:NextInteger(1, Config.DROP_LANES - 1)
			lanes = { first, first + 1 }
		elseif rng:NextNumber() < Config.DROP_WALL_CHANCE then
			-- a wall: two separate hazards side by side, one free lane (sometimes far away)
			kind = "wall"
			local free = rng:NextInteger(1, Config.DROP_LANES)
			lanes = {}
			for lane = 1, Config.DROP_LANES do
				if lane ~= free then
					table.insert(lanes, lane)
				end
			end
		else
			kind = if rng:NextNumber() < 0.55 then "jelly" else "spike"
			-- avoid repeating the exact same lane back-to-back too often (keeps it readable)
			local lane = rng:NextInteger(1, Config.DROP_LANES)
			if #lastLanes == 1 and lastLanes[1] == lane and rng:NextNumber() < 0.5 then
				lane = (lane % Config.DROP_LANES) + 1
			end
			lanes = { lane }
		end
		lastLanes = lanes
		table.insert(list, { t = t, depth = d, lanes = lanes, kind = kind })
	end
	return list
end

-- How far above the lure (studs) you can see a hazard at this depth: it gets dark down there.
function DropLogic.visibility(depth: number, light: number?): number
	local v = Config.Zones[1].visibility
	for _, zone in Config.Zones do
		if depth >= zone.from then
			v = zone.visibility
		end
	end
	return v + (light or 0)
end

function DropLogic.blocks(h: Hazard, lane: number): boolean
	return table.find(h.lanes, lane) ~= nil
end

return DropLogic
