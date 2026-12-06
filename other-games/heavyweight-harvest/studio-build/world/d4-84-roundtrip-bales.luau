assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-84-roundtrip-bales.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 113, items 2 and 3; Edit; needs _G.D4Install (d4-90 with the Border.Bales CFrame row) and _G.D4Inv (d4-63))
-- d4-64's round trip in ONE call, so the shared Studio shows the undone Drop 3 world for well under a second: undo -> snapshot "undone" (kept in memory, page files fetched afterwards with
-- _G.D4Inv.page) -> direct reads -> apply (which ends in the pre-opening dressing) -> snapshot "applied" -> direct reads. The direct reads now also print Border.Bales' CFrame to nine
-- digits, its D4P_CFrame record (the exact old CFrame, a CFrame attribute) and where the BedSignStakes union stands (under Map, or in the stage while undone).
-- The FIRST run (the 109 world has no CFrame record yet) carries the move out; the SECOND run is the proof: undo must put the pile back on its recorded CFrame, apply moves it again.
-- Afterwards: assemble the "undone" pages and compare with world/d4-01-baseline.json (expect EQUAL); assemble the "applied" pages for world/d4-drop4-inventory.json.
local D, Inv = (_G :: any).D4Install, (_G :: any).D4Inv
assert(D and Inv, "load d4-90-install and d4-63-inventory-pages first")
local map = workspace.Map
local SS = game:GetService("ServerStorage")
local out = {}
local t0 = os.clock()
table.insert(out, "before: " .. D.status():split("\n")[1])
local function cfText(cf: CFrame): string
	local t = {}
	for _, v in { cf:GetComponents() } do
		table.insert(t, string.format("%.9g", v))
	end
	return table.concat(t, ", ")
end
local function find(root: Instance, path: string): Instance?
	local cur: Instance? = root
	for seg in string.gmatch(path, "[^/]+") do
		cur = (cur :: Instance):FindFirstChild(seg)
		if not cur then
			return nil
		end
	end
	return cur
end
local function reads(label: string)
	local ff = map.FestivalField
	local home = ff:FindFirstChild("Edge") or ff
	local posts: any = (if ff:FindFirstChild("Entrance") and ff.Entrance:FindFirstChild("FarmGate") then ff.Entrance.FarmGate else home.FarmGate).Posts
	local ring = ff:FindFirstChild("Border") or ff:FindFirstChild("Edge")
	local cc = {}
	for _, n in { "CornRing_North", "CornRing_South", "CornRing_East", "CornRing_West", "Bales" } do
		local p = (ring :: Instance):FindFirstChild(n) :: any
		table.insert(cc, n .. "=" .. (if p then tostring(p.CanCollide) else "missing"))
	end
	local bales: any = (ring :: Instance):FindFirstChild("Bales")
	local rec = if bales then bales:GetAttribute("D4P_CFrame") else nil
	local stakes = find(map, "FestivalField/PrizeBeds/BedSignStakes") or find(SS, "Drop4Stage/New/FestivalField/PrizeBeds/BedSignStakes")
	table.insert(out, string.format("%s: FarmGate.Posts %s; %s; Bales CFrame (%s), D4P_CFrame %s; BedSignStakes %s", label, posts.CollisionFidelity.Name, table.concat(cc, " "), if bales then cfText(bales.CFrame) else "missing", if rec then "(" .. cfText(rec :: CFrame) .. ")" else "none", if stakes then stakes:GetFullName() else "missing"))
end
reads("applied before the undo")
local undoRes = D.run("undo")
local undone = Inv.take("undone")
reads("after the undo")
local tUndone = os.clock() - t0
local applyRes = D.run("apply")
local applied = Inv.take("applied")
reads("after the apply")
table.insert(out, "UNDO\n" .. undoRes)
table.insert(out, "SNAPSHOT " .. undone .. string.format(" (the undone world was on screen for about %.2f s of script time)", tUndone))
table.insert(out, "APPLY\n" .. applyRes)
table.insert(out, "SNAPSHOT " .. applied)
table.insert(out, string.format("the whole round trip took %.2f s", os.clock() - t0))
return table.concat(out, "\n")
