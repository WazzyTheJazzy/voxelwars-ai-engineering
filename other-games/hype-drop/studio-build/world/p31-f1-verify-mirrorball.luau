assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP rev 3.1 follow-up #F1 verify (read-only), world-builder. Run through execute_luau (Edit) after p31-f1-mirrorball-chain.luau.
-- Walkthrough step 8 (mirrorball after F1) plus the p2-socket-6a checks (A2 flags, counts, PrimaryPart, pivot, Enabled false, the
-- template == GearPreview signature) restricted to the mirrorball model, in both copies. It never reads any other gear template, so it
-- is safe while another agent rebuilds the ledpanels and jumbotrons GUIs. Tolerances: sizes +-0.005, positions +-0.01.
-- Returns "ok (0 fails)" or the fail list, then the read-back values.

local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")

local fails = {}
local function fail(msg) fails[#fails + 1] = msg end
local function n4(x)
	local v = math.round(x * 10000) / 10000
	if v == 0 then v = 0 end
	return string.format("%.4f", v)
end
local function v3s(v) return string.format("(%s, %s, %s)", n4(v.X), n4(v.Y), n4(v.Z)) end
local function close(a, b, tol) return math.abs(a - b) <= tol end
local function v3close(a, b, tol) return close(a.X, b.X, tol) and close(a.Y, b.Y, tol) and close(a.Z, b.Z, tol) end

local function aabbOf(part)
	local c, h = part.CFrame, part.Size / 2
	local mnx, mny, mnz, mxx, mxy, mxz = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	for _, sx in ipairs({ -1, 1 }) do
		for _, sy in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local p = c:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z))
				mnx, mny, mnz = math.min(mnx, p.X), math.min(mny, p.Y), math.min(mnz, p.Z)
				mxx, mxy, mxz = math.max(mxx, p.X), math.max(mxy, p.Y), math.max(mxz, p.Z)
			end
		end
	end
	return Vector3.new(mxx - mnx, mxy - mny, mxz - mnz), Vector3.new((mxx + mnx) / 2, (mny + mxy) / 2, (mnz + mxz) / 2), mny, mxy
end

-- verbatim from p2-socket-6a
local function a2(p)
	if not (p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow) then return false end
	if p:IsA("MeshPart") then
		return p.CollisionFidelity == Enum.CollisionFidelity.Box and p.RenderFidelity == Enum.RenderFidelity.Automatic and p.DoubleSided == false
	end
	return true
end

-- verbatim from p2-socket-6a
local function signature(model)
	local rows = {}
	for _, d in ipairs(model:GetDescendants()) do
		local path = d:GetFullName():gsub("^.-%.Gear%.", ""):gsub("^.-%.GearPreview%.", "")
		local row = path .. "|" .. d.ClassName
		if d:IsA("BasePart") then
			row ..= string.format("|%s|%s|%s|%s|%s", tostring(d.Size), tostring(d.CFrame), tostring(d.Color), d.Material.Name, tostring(d.Transparency))
		elseif d:IsA("Attachment") then
			row ..= "|" .. tostring(d.CFrame)
		elseif d:IsA("ParticleEmitter") then
			row ..= string.format("|%s|%s|%s|%s", d.EmissionDirection.Name, tostring(d.Rate), d.Texture, tostring(d.Enabled))
		elseif d:IsA("Beam") then
			row ..= string.format("|%s|%s|%s", tostring(d.Width0), tostring(d.Width1), tostring(d.Enabled))
		end
		rows[#rows + 1] = row
	end
	table.sort(rows)
	return table.concat(rows, "\n")
end

local EXPECT_COUNTS = { Ball = 1, Chain = 1, BallLight = 1, Fx_Sparkle = 2, CableTop = 1 }
local readback = {}

local function checkCopy(label, model)
	local tag = label .. ": "
	if not model then fail(tag .. "mirrorball MISSING") return end

	-- structure (walkthrough step 1 and 6a)
	local nParts, counts = 0, {}
	if #CS:GetTags(model) > 0 or next(model:GetAttributes()) ~= nil then fail(tag .. "the model carries tags or attributes") end
	for _, d in ipairs(model:GetDescendants()) do
		counts[d.Name] = (counts[d.Name] or 0) + 1
		if d:IsA("BasePart") then
			nParts += 1
			if not a2(d) then fail(tag .. "A2 properties wrong on " .. d.Name) end
		elseif d:IsA("ParticleEmitter") or d:IsA("Light") then
			if d.Enabled then fail(tag .. d.Name .. " is Enabled") end
			if d:IsA("ParticleEmitter") and d.Texture == "" then fail(tag .. d.Name .. " has an empty Texture") end
		elseif d:IsA("LuaSourceContainer") then
			fail(tag .. "contains a script " .. d.Name)
		end
		if #CS:GetTags(d) > 0 then fail(tag .. d.Name .. " carries tags") end
		if next(d:GetAttributes()) ~= nil then fail(tag .. d.Name .. " carries attributes") end
	end
	if nParts ~= 2 then fail(tag .. "BaseParts " .. nParts .. ", expected 2") end
	for name, want in pairs(EXPECT_COUNTS) do
		if (counts[name] or 0) ~= want then fail(tag .. "'" .. name .. "' x" .. (counts[name] or 0) .. ", expected " .. want) end
	end
	if not model.PrimaryPart or model.PrimaryPart.Name ~= "Ball" then fail(tag .. "PrimaryPart is not Ball") end
	local pv = model:GetPivot()
	if pv.Position.Magnitude > 1e-4 or (pv.RightVector - Vector3.xAxis).Magnitude > 1e-4 or (pv.UpVector - Vector3.yAxis).Magnitude > 1e-4 then fail(tag .. "pivot not at the origin " .. tostring(pv)) end

	-- walkthrough step 8
	local ball, chain = model:FindFirstChild("Ball"), model:FindFirstChild("Chain")
	if not (ball and ball:IsA("MeshPart") and chain) then fail(tag .. "Ball or Chain missing") return end
	local bSz, bCtr = aabbOf(ball)
	if not v3close(bSz, Vector3.new(2.663, 3.000, 2.680), 0.005) then fail(tag .. "Ball AABB size " .. v3s(bSz)) end
	if not v3close(bCtr, Vector3.new(0, 0.158, 0), 0.01) then fail(tag .. "Ball AABB centre " .. v3s(bCtr)) end
	local cSz, cCtr, cy0, cy1 = aabbOf(chain)
	if not (chain.ClassName == "Part" and chain.Shape == Enum.PartType.Cylinder) then fail(tag .. "Chain is not a Cylinder Part") end
	if not v3close(cSz, Vector3.new(0.4, 9.5, 0.4), 0.005) then fail(tag .. "Chain AABB size " .. v3s(cSz)) end
	if not v3close(cCtr, Vector3.new(0, 6.25, 0), 0.01) then fail(tag .. "Chain AABB centre " .. v3s(cCtr)) end
	if not (close(cy0, 1.5, 0.01) and close(cy1, 11, 0.01)) then fail(tag .. "Chain y range " .. n4(cy0) .. ".." .. n4(cy1)) end
	if not (chain.Material == Enum.Material.Metal and chain.Color:ToHex():lower() == "4a4066") then fail(tag .. "Chain material or colour changed") end
	if not (chain.Transparency == 0 and chain.Parent == model) then fail(tag .. "Chain transparency or parent changed") end
	local ct = chain:FindFirstChild("CableTop")
	if not (ct and ct:IsA("Attachment")) then fail(tag .. "CableTop missing under Chain") return end
	if not v3close(ct.WorldPosition, Vector3.new(0, 11, 0), 0.01) then fail(tag .. "CableTop WorldPosition " .. v3s(ct.WorldPosition)) end
	local light = ball:FindFirstChild("BallLight")
	if not (light and light:IsA("PointLight") and close(light.Range, 16, 1e-6) and close(light.Brightness, 1.5, 1e-6) and light.Color:ToHex():lower() == "f2eeff" and light.Enabled == false) then fail(tag .. "BallLight is not PointLight Range 16 Brightness 1.5 #F2EEFF Enabled false") end
	local spark = ball:FindFirstChild("Fx_Sparkle")
	if not (spark and spark:IsA("Attachment")) then fail(tag .. "Fx_Sparkle attachment missing") return end
	if not v3close(spark.WorldPosition, Vector3.zero, 0.01) then fail(tag .. "Fx_Sparkle WorldPosition " .. v3s(spark.WorldPosition)) end
	local emitter = spark:FindFirstChild("Fx_Sparkle")
	if not (emitter and emitter:IsA("ParticleEmitter") and close(emitter.Rate, 6, 1e-6)) then fail(tag .. "Fx_Sparkle emitter missing or Rate not 6") end

	local rx, ry, rz = chain.CFrame:ToOrientation()
	local bcf, bsz = model:GetBoundingBox()
	readback[#readback + 1] = string.format("%s %s: Chain Size %s CFrame pos %s rotdeg (%s, %s, %s) AABB size %s centre %s y %s..%s | CableTop WorldPosition %s local pos %s | Ball AABB size %s centre %s | model bbox size %s centre %s | pivot %s",
		label, model:GetFullName(), v3s(chain.Size), v3s(chain.Position), n4(math.deg(rx)), n4(math.deg(ry)), n4(math.deg(rz)), v3s(cSz), v3s(cCtr), n4(cy0), n4(cy1),
		v3s(ct.WorldPosition), v3s(ct.CFrame.Position), v3s(bSz), v3s(bCtr), v3s(bsz), v3s(bcf.Position), v3s(pv.Position))
end

local gear = SS:FindFirstChild("Templates") and SS.Templates:FindFirstChild("Gear")
local preview = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("GearPreview")
if not (gear and preview) then error("Templates.Gear or Assets.GearPreview missing") end
local t, p = gear:FindFirstChild("mirrorball"), preview:FindFirstChild("mirrorball")
checkCopy("template", t)
checkCopy("preview", p)
if t and p then
	local st, sp = signature(t), signature(p)
	if st ~= sp then fail("template and GearPreview signatures differ (p2-socket-6a method)") end
	readback[#readback + 1] = string.format("6a-style signature equal: %s (%d chars, %d rows)", tostring(st == sp), #st, select(2, st:gsub("\n", "")) + 1)
end
local map = workspace:FindFirstChild("Map")
readback[#readback + 1] = "Workspace.Map: " .. (map and "EXISTS" or "absent (0 parts)")

local head = #fails == 0 and "ok (0 fails)" or ("FAIL (" .. #fails .. "):\n" .. table.concat(fails, "\n"))
return head .. "\n" .. table.concat(readback, "\n")
