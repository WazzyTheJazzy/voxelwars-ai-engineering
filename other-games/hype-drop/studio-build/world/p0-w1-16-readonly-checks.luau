assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 16 (read-only): the checks the report quotes besides chunks 10 and 15. Run through execute_luau (Edit). Changes nothing.
--   1. BeatClick: typed PreloadAsync of SoundService.BeatClick (rbxasset://sounds/electronicpingshort.wav) in a task.spawn with a time limit: Success, TimeLength 0.720 s.
--   2. The three Arena image ids (Templates.Arena.Lattice, CrowdStrip1, CrowdStrip2) and a placed truss texture: Success on all four.
--   3. WideShot framing: its CFrame at Camera.WideFov 60, key Arena points as fractions of the viewport at 16:9 and at 844x390 (all inside 0..1).
local CP = game:GetService("ContentProvider")
local out = {}

local function preload(label, instance)
	local r = { done = false, status = "none" }
	task.spawn(function()
		pcall(function()
			CP:PreloadAsync({ instance }, function(_, status)
				r.status = tostring(status)
			end)
		end)
		r.done = true
	end)
	local t0 = os.clock()
	while not r.done and os.clock() - t0 < 8 do
		task.wait(0.1)
	end
	out[#out + 1] = string.format("%s: done=%s status=%s", label, tostring(r.done), r.status)
end

local click = game:GetService("SoundService").BeatClick
preload("SoundService.BeatClick (" .. click.SoundId .. ")", click)
out[#out + 1] = string.format("  TimeLength %.3f IsLoaded %s", click.TimeLength, tostring(click.IsLoaded))
local tpl = game:GetService("ServerStorage").Templates.Arena
preload("Templates.Arena.Lattice", tpl.Lattice)
preload("Templates.Arena.CrowdStrip1", tpl.CrowdStrip1)
preload("Templates.Arena.CrowdStrip2", tpl.CrowdStrip2)
preload("Arena.Trusses.Truss0.LatticeFront", workspace.Map.Arena.Trusses.Truss0.LatticeFront)

local cf = workspace.Map.Arena.WideShot.CFrame
local t = math.tan(math.rad(60) / 2)
local function proj(p, aspect)
	local l = cf:PointToObjectSpace(p)
	local depth = -l.Z
	return 0.5 + (l.X / depth) / (t * aspect) / 2, 0.5 - (l.Y / depth) / t / 2
end
for _, pt in ipairs({
	{ "wall top-left (-96, 34)", Vector3.new(-96, 34, -47) },
	{ "wall top-right (96, 34)", Vector3.new(96, 34, -47) },
	{ "top band bottom-left (-96, 26)", Vector3.new(-96, 26, -47) },
	{ "WingL top outer (-111.3, 24)", Vector3.new(-111.3, 24, -30) },
	{ "WingR top outer (111.3, 24)", Vector3.new(111.3, 24, -30) },
	{ "deck left end (-100, 4, -18)", Vector3.new(-100, 4, -18) },
	{ "spawn pad (0, 1, 0)", Vector3.new(0, 1, 0) },
}) do
	local ax, ay = proj(pt[2], 16 / 9)
	local bx, by = proj(pt[2], 844 / 390)
	out[#out + 1] = string.format("%-32s 16:9 (%.3f, %.3f)  844x390 (%.3f, %.3f)", pt[1], ax, ay, bx, by)
end
return table.concat(out, "\n")
