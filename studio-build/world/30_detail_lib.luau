-- VoxelWars fidelity W1: detail helpers on top of 00_lib (run 00_lib first, then this). Installs VW.begin / VW.D with zone caps.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local VW = _G.VW
VW.caps = { HubIsland = 110, SpawnPad = 60, Plaza = 140, Walkways = 90, Spine = 30, ArenaPortal = 120, LeaderboardRow = 130, ClassesHall = 230,
	IndexLibrary = 200, Garden = 110, ShopStall = 170, UpgradesStall = 140, LockerBooth = 120, CrateStage = 130, TrainingYard = 120, Decor = 260 }
VW.cnt, VW.skipped, VW.added = {}, {}, {}
local function count(zn)
	local n = 0
	for _, d in ipairs(workspace.Map[zn]:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
	return n
end
function VW.begin(zn)
	VW.cnt[zn] = count(zn); VW.z = zn; VW.skipped[zn] = 0; VW.added[zn] = 0
	return VW.zone(zn)
end
-- Detail box: non-colliding, CanQuery false by default, CastShadow off when every dimension is under 1 stud, hard zone cap.
function VW.D(z, name, cx, cy, cz, sx, sy, sz, key, o)
	o = o or {}
	local parent = o.parent or z
	local e = parent:FindFirstChild(name)
	if e then return e end
	local zn = VW.z
	if VW.cnt[zn] >= VW.caps[zn] then VW.skipped[zn] += 1 return nil end
	if o.s == nil then o.s = false end
	if o.q == nil then o.q = false end
	local p = VW.box(z, name, cx, cy, cz, sx, sy, sz, key, o)
	p.CastShadow = not (sx < 1 and sy < 1 and sz < 1)
	VW.cnt[zn] += 1; VW.added[zn] += 1
	return p
end
function VW.done()
	local r = {}
	for zn, n in pairs(VW.added) do r[#r + 1] = zn .. " +" .. n .. " (skipped " .. VW.skipped[zn] .. ") = " .. VW.cnt[zn] .. "/" .. VW.caps[zn] end
	table.sort(r)
	return table.concat(r, "; ")
end
return "detail lib ok"
