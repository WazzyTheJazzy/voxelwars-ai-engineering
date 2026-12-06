-- W1 props: TrainingYard (dummy straw + target boards + bale bands), Decor (tree flares / offset canopies / droop, rocks, fence-post caps).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local VW = _G.VW
local D = VW.D
local STRAW = "#E8B13A"

do -- TrainingYard
	local z = VW.begin("TrainingYard")
	for i = 1, 4 do
		local m = z:FindFirstChild("Dummy_" .. i)
		local head = m and m:FindFirstChild("Head")
		if head then
			local x, hy, zz = head.Position.X, head.Position.Y, head.Position.Z
			local o = { parent = m }
			D(z, "StrawTuftA", x + 0.3, hy + 1.05, zz, 0.5, 0.7, 0.5, STRAW, o)
			D(z, "StrawTuftB", x - 0.3, hy + 1.05, zz + 0.4, 0.5, 0.7, 0.5, STRAW, o)
			D(z, "StrawTuftC", x, hy + 1.2, zz - 0.4, 0.5, 0.7, 0.5, STRAW, o)
			D(z, "StrawArmL", x, hy - 1.9, zz + 2.7, 0.6, 0.6, 0.8, STRAW, o)
			D(z, "StrawArmR", x, hy - 1.9, zz - 2.7, 0.6, 0.6, 0.8, STRAW, o)
			D(z, "NeckBind", x, hy - 0.95, zz, 1.2, 0.3, 1.2, "#8A5A3B", o)
			D(z, "EyeL", x - 0.85, hy + 0.2, zz + 0.35, 0.1, 0.3, 0.3, "#2A2A33", o)
			D(z, "EyeR", x - 0.85, hy + 0.2, zz - 0.35, 0.1, 0.3, 0.3, "#2A2A33", o)
			D(z, "WaistRope", x, hy - 3.7, zz, 1.2, 0.3, 1.2, "#8A5A3B", o)
		end
	end
	for i, x in ipairs({ 48, 60, 72 }) do
		D(z, "TargetFrame_" .. i, x, 205.5, -70.6, 3.6, 3.6, 0.4, "dwood")
		D(z, "TargetFace_" .. i, x, 205.5, -70.3, 3, 3, 0.3, "cream")
		D(z, "TargetRing_" .. i, x, 205.5, -70.1, 2, 2, 0.2, "#C9462C")
		D(z, "TargetBull_" .. i, x, 205.5, -69.95, 0.8, 0.8, 0.2, "#FFC83D")
	end
	for i = 1, 4 do
		local bale = z:FindFirstChild("HayBale_" .. i)
		if bale then
			local p = bale.Position
			D(z, "BaleBandA_" .. i, p.X - 0.7, p.Y, p.Z, 0.3, 2.1, 2.1, "#8A5A3B")
			D(z, "BaleBandB_" .. i, p.X + 0.7, p.Y, p.Z, 0.3, 2.1, 2.1, "#8A5A3B")
		end
	end
end

do -- Decor
	local z = VW.begin("Decor")
	local keys = { "leafO", "leafR", "leafY" }
	for i = 1, 10 do
		local trunk = z:FindFirstChild("AutumnTree_" .. i .. "_Trunk")
		local low = z:FindFirstChild("AutumnTree_" .. i .. "_CanopyLow")
		if trunk and low then
			local tp, ts, lp, ls = trunk.Position, trunk.Size, low.Position, low.Size
			local by = tp.Y - ts.Y / 2 + 0.5
			local h = ts.X / 2 + 0.5
			D(z, "Tree" .. i .. "_FlareE", tp.X + h, by, tp.Z, 1, 1, 1, "log")
			D(z, "Tree" .. i .. "_FlareW", tp.X - h, by, tp.Z, 1, 1, 1, "log")
			D(z, "Tree" .. i .. "_FlareN", tp.X, by, tp.Z - h, 1, 1, 1, "log")
			D(z, "Tree" .. i .. "_FlareS", tp.X, by, tp.Z + h, 1, 1, 1, "log")
			D(z, "Tree" .. i .. "_BlobA", lp.X + 0.46 * ls.X, lp.Y + 0.5, lp.Z + 0.2 * ls.Z, 0.36 * ls.X, 1.6, 0.4 * ls.Z, keys[(i % 3) + 1])
			D(z, "Tree" .. i .. "_BlobB", lp.X - 0.44 * ls.X, lp.Y + 1.25, lp.Z - 0.25 * ls.Z, 0.4 * ls.X, 1.5, 0.36 * ls.Z, keys[((i + 1) % 3) + 1])
			D(z, "Tree" .. i .. "_DroopA", lp.X + 0.4 * ls.X, lp.Y - 1.75, lp.Z + 0.4 * ls.Z, 1, 1.5, 1, keys[(i % 3) + 1])
			D(z, "Tree" .. i .. "_DroopB", lp.X - 0.4 * ls.X, lp.Y - 1.75, lp.Z + 0.1 * ls.Z, 1, 1.5, 1, keys[((i + 2) % 3) + 1])
			D(z, "Tree" .. i .. "_DroopC", lp.X + 0.1 * ls.X, lp.Y - 1.75, lp.Z - 0.42 * ls.Z, 1, 1.5, 1, keys[((i + 1) % 3) + 1])
		end
	end
	for i, p in ipairs({ { 76, 20 }, { -75, 12 }, { 74, -12 } }) do
		D(z, "RockBase_" .. i, p[1], 201.8, p[2], 3, 1.6, 2.4, "dstone")
		D(z, "RockTop_" .. i, p[1] + 0.3, 203.1, p[2] - 0.2, 1.8, 1.2, 1.6, "stone")
		D(z, "RockPebble_" .. i, p[1] - 2.2, 201.3, p[2] + 1.2, 0.6, 0.6, 0.6, "trim")
	end
	local n = 0
	for _, d in ipairs(z:GetChildren()) do
		if d.Name:match("^EdgeFence.*_Post%d+$") then
			n += 1
			D(z, "PostCap_" .. n, d.Position.X, d.Position.Y + d.Size.Y / 2 + 0.15, d.Position.Z, 1.5, 0.3, 1.5, "dwood")
		end
	end
end
return VW.done()
