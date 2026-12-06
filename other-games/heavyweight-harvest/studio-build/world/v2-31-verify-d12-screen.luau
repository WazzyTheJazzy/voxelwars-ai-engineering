-- v2-31-verify-d12-screen.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b)  READ ONLY (a temporary 12-stud pumpkin clone is made and deleted in the same chunk)
-- Projects the final scene into the D-12 weigh-in frame (844 x 390, FOV 70 vertical, WeighIn.beginFull: eye = WeighCameraMark pulled back 0.5 x 12 along its look, aimed at the midpoint of the pumpkin's centre and the
-- ScaleDisplay's centre) and reports, in pixels, where the Host's head and hat, the ScaleDisplay, the ScaleTower and the pumpkin fall, so the "the Host's head is clear of the tower and the display" claim (buglist #22) is a measurement.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local hub = workspace.Map.Hub
local stage = hub.WeighStage
local mark = stage.WeighCameraMark
local disp = stage.ScaleDisplay
local W, H, FOV = 844, 390, 70
local out = {}
local function add(s) out[#out + 1] = s end

local clone = game.ReplicatedStorage.Assets.PumpkinPreview:Clone()
clone.Name = "V2Capture_Pumpkin_Temp"
clone.Parent = workspace
clone:ScaleTo(12 / 7)
clone:PivotTo(CFrame.new(0, 4, 19))
local ok, err = pcall(function()
	-- WeighIn.beginFull: centre = landing.Position + (0, Visual.BodyHeightStuds / 2 * PumpkinLook.scaleFor(lbs), 0); landing = the platform's top centre, BodyHeightStuds 5, scale = 12 / 7 for a 12-stud pumpkin
	local plat = stage.ScalePlatform
	local platTop = Vector3.new(plat.Position.X, plat.Position.Y + plat.Size.Y / 2, plat.Position.Z)
	local centre = platTop + Vector3.new(0, 5 / 2 * (12 / 7), 0)
	local eye = mark.Position - mark.CFrame.LookVector * (0 + 12 * 0.5)
	local cam = CFrame.lookAt(eye, (centre + disp.Position) / 2)
	local fovT = math.tan(math.rad(FOV / 2))
	local aspect = W / H
	-- pixel of a world point: x right, y down; returns nil behind the camera
	local function px(p)
		local lp = cam:PointToObjectSpace(p)
		if lp.Z >= 0 then return nil end
		local d = -lp.Z
		local nx = (lp.X / d) / (fovT * aspect)
		local ny = (lp.Y / d) / fovT
		return Vector2.new((nx + 1) / 2 * W, (1 - ny) / 2 * H)
	end
	local function boxPx(part)
		local h = part.Size / 2
		local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
		for sx = -1, 1, 2 do
			for sy = -1, 1, 2 do
				for sz = -1, 1, 2 do
					local q = px(part.CFrame:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz)))
					if q then
						minX, minY, maxX, maxY = math.min(minX, q.X), math.min(minY, q.Y), math.max(maxX, q.X), math.max(maxY, q.Y)
					end
				end
			end
		end
		return minX, minY, maxX, maxY
	end
	local function boxesPx(parts)
		local a, b, c, d = math.huge, math.huge, -math.huge, -math.huge
		for _, p in ipairs(parts) do
			local x0, y0, x1, y1 = boxPx(p)
			a, b, c, d = math.min(a, x0), math.min(b, y0), math.max(c, x1), math.max(d, y1)
		end
		return a, b, c, d
	end
	local function line(label, a, b, c, d)
		add(string.format("%-34s x %6.1f .. %6.1f   y %6.1f .. %6.1f   (%.0f x %.0f px)", label, a, c, b, d, c - a, d - b))
	end
	add(string.format("camera eye (%.2f, %.2f, %.2f) aimed at (%.2f, %.2f, %.2f); look (%.3f, %.3f, %.3f); pitch %.2f deg", eye.X, eye.Y, eye.Z, ((centre + disp.Position) / 2).X, ((centre + disp.Position) / 2).Y, ((centre + disp.Position) / 2).Z, cam.LookVector.X, cam.LookVector.Y, cam.LookVector.Z, math.deg(math.asin(cam.LookVector.Y))))
	-- the horizon row: the pixel where a level ray lands
	local hor = px(eye + Vector3.new(0, 0, 1000))
	add(string.format("horizon (level ray) at y = %.1f px", hor and hor.Y or -1))
	-- the 12-stud pumpkin: bounding box of the clone's parts
	local pparts = {}
	for _, d in ipairs(clone:GetDescendants()) do if d:IsA("BasePart") then pparts[#pparts + 1] = d end end
	line("pumpkin (12 studs, bounding boxes)", boxesPx(pparts))
	line("ScaleDisplay (whole)", boxPx(disp))
	for _, n in ipairs({ "ScaleTower", "ScalePlatform" }) do
		local inst = stage:FindFirstChild(n)
		if inst then
			if inst:IsA("BasePart") then line(n, boxPx(inst)) end
		end
	end
	-- every stage child that is not the deck/steps, to name the tower parts
	local lines = {}
	for _, c in ipairs(stage:GetDescendants()) do
		if c:IsA("BasePart") and c.Transparency < 1 then
			local x0, y0, x1, y1 = boxPx(c)
			lines[#lines + 1] = string.format("   stage part %-24s x %6.1f .. %6.1f  y %6.1f .. %6.1f", c.Name, x0, x1, y0, y1)
		end
	end
	table.sort(lines)
	for _, l in ipairs(lines) do add(l) end
	-- the podium: where its parts fall in the frame (the steps and plates must sit on the left side)
	local pod = {}
	for _, p in ipairs(hub.Podium:GetChildren()) do
		if p:IsA("BasePart") and p.Transparency < 1 then pod[#pod + 1] = p end
	end
	line("Podium (all visible parts)", boxesPx(pod))
	for _, n in ipairs({ "Step1", "Step2", "Step3", "Plate1", "Plate2", "Plate3", "Beam", "TitleBoard", "Bell" }) do
		line("   Podium." .. n, boxPx(hub.Podium[n]))
	end
	-- the Host: head, hat, torso
	local host = hub.People.Host
	local hostParts = { "Head", "UpperTorso", "LowerTorso" }
	for _, n in ipairs(hostParts) do
		local p = host:FindFirstChild(n)
		if p then line("Host " .. n, boxPx(p)) end
	end
	local hat = host:FindFirstChild("BoaterHat")
	if hat and hat:FindFirstChild("Handle") then line("Host BoaterHat.Handle", boxPx(hat.Handle)) end
	local hp = {}
	for _, n in ipairs({ "Head" }) do if host:FindFirstChild(n) then hp[#hp + 1] = host[n] end end
	if hat and hat:FindFirstChild("Handle") then hp[#hp + 1] = hat.Handle end
	local hx0, hy0, hx1, hy1 = boxesPx(hp)
	line("Host head + hat", hx0, hy0, hx1, hy1)
	-- the Host against the rest of the frame: horizontal gaps
	local px0, py0, px1, py1 = boxesPx(pparts)
	local dx0, dy0, dx1, dy1 = boxPx(disp)
	add(string.format("Host head+hat left edge %.1f px vs the pumpkin box's right edge %.1f px: gap %.1f px (the pumpkin's silhouette is narrower than its box)", hx0, px1, hx0 - px1))
	add(string.format("Host head+hat top %.1f px vs the display's bottom edge %.1f px: %.1f px below it; the display spans x %.1f..%.1f, the Host x %.1f..%.1f: %s", hy0, dy1, hy0 - dy1, dx0, dx1, hx0, hx1, (hx0 > dx1 or hx1 < dx0) and "no horizontal overlap with the display" or "OVERLAPS the display's columns"))
	add(string.format("Host head+hat top %.1f px vs the horizon %.1f px: head is %.1f px BELOW the horizon (camera y %.1f, head y %.2f): a ray through her head ends on the ground beyond, never the sky", hy0, hor.Y, hy0 - hor.Y, eye.Y, host.Head.Position.Y))
	-- what is directly behind her head: cast rays from the camera through the head's centre and its four box corners, report the first thing hit past the Host
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { clone, host }
	rp.FilterDescendantsInstances = ex
	local hc = host.Head.Position
	local behind = {}
	for _, off in ipairs({ Vector3.new(0, 0, 0), Vector3.new(0.6, 0.6, 0), Vector3.new(-0.6, 0.6, 0), Vector3.new(0.6, -0.6, 0), Vector3.new(-0.6, -0.6, 0), Vector3.new(0, 1.2, 0) }) do
		local dir = ((hc + off) - eye).Unit
		local r = workspace:Raycast(eye, dir * 1500, rp)
		behind[#behind + 1] = r and (r.Instance:GetFullName():gsub("^Workspace%.Map%.", "") .. string.format(" @ %.1f studs", r.Distance)) or "sky (no hit)"
	end
	add("first thing behind the Host's head along the D-12 ray (centre, four corners, hat top): " .. table.concat(behind, " | "))
end)
clone:Destroy()
if not ok then error(err) end
return table.concat(out, "\n")
