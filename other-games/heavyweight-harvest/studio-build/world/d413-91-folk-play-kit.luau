-- d413-91-folk-play-kit.luau (world-builder, giant-pumpkin v2 Drop 4.1.3 "The fair's people", reports 199 and 204). The play-session proofs of the folk rigs, as chunks to paste one at a time.
-- NOT one script: every CHUNK below is one execute_luau call (its datamodel is in the title) inside a long comment so that this file stays valid Luau; copy a chunk's body out to run it.
-- Nothing is saved; the client's _G and the probe's ScreenGui are gone when play stops.
-- Method (the lock protocol of buglist #92 and the playtester): ServerStorage.DevPlayLock = "world-builder <os.time()>" in Edit, a play session of at most 5 minutes, stop, clear the lock.
-- CAPTURES (GM standing rule, 2026-10-21, after report 199): NO window-fronting, resizing or PrintWindow scripts while Aiden is at the machine: not world/d4-93-front-studio.ps1 (it presses ALT and fronts Studio),
-- not world/d41-128-capture-burst.ps1, not world/d4-62-capture-jpg.ps1, no PrintWindow kit. Captures go only through the MCP's screen_capture, one at a time, when Studio is already drawing. If Studio stops
-- drawing (another window in front freezes its viewport and screen_capture then times out after 5 minutes: report 199) or a capture times out, retry once, then stop capturing and report it; the GM asks Aiden to click Studio.
-- Report 199's timed frames (Done + 0.7 s and + 3 s, 0.2-s bursts) came from the PrintWindow burst and are not repeated; read what the probe can read (the phase log P.ph with unix times, the tests below).
-- The probe's clock in the corner of the screen (chunk 1) still tells, in a single MCP capture, how far past Done the frame is. world/d413-92-arrival-fill.ps1 and world/d413-93-arrival-montage.ps1 only READ a folder of
-- frames named <prefix>_<m|p><seconds from the mark>.jpg (they front, resize and capture nothing); report 199's 0.2-s burst frames were the only such frames. Seconds from Done of a frame = (its name's signed seconds from
-- the mark) - (Done's unix time - the mark); Done's unix time is the "Done" row of the probe's P.ph.
--
-- THE CHUNKS (report 204: all ten rigs and Marmalade are in the Edit place; the proofs below need a drawn Studio viewport, which this run did not have: ViewportSize was real but RenderStepped fired 0 times in a second).
-- One rendered session, in this order (the folk logic runs in the render step, so every Client chunk needs frames):
--   0   (Edit)    the boxes of the six Hub models' heads, caps and arms as a ReplicatedStorage attribute (D413Boxes); self-contained (the boxes are embedded, tools/d413-pack-folk.mjs --kit prints them)
--   1   (Client)  the load probe: LoadingPhase log (Programme, Leaving, Done with unix times), the Scriptable camera, the clock in the corner  -> the LOAD READ and the cold-arrival read
--   2   (Client)  the kit: defines _G.D413T, runs nothing
--   2a  (Client)  return _G.D413T.rigTest("<rig>") for Host, Keeper, Fairgoer1, Fairgoer2, Fairgoer3, Fairgoer4: tags, idle FEET, walk-track FEET, BADGE anchor, DRESS rows (one rig per call, about 8 s)
--   2b  (Client)  return _G.D413T.collide({ 14, 20, 26 }) and return _G.D413T.sayHello(workspace.Map.Hub.People.<rig>, 5.0, true): SAY HELLO (the TalkPrompt press and the Wave) for each rig that has a prompt
--   2c  (Client)  the WAVE in detail, per arm part against the head and the cap (RIG at the top of the chunk)
--   3   (Server, then Client) the rota walk and the Halloween clocks
--   4   (Client)  the template folk: every clone in ClientFx.People, its state, feet and badge (Rosie, Bert, the parent, the child at 0.8)
--   5   (Client)  the face camera for MCP screen_capture: the FACE GLOW (Bloom on the pale skins and eye whites, report 203) from 6 studs, one capture at a time
--   6   (Server and Client) the TAGS: FairNpc = 6, each on a Model with a Humanoid; the templates carry none; no tagged instance under ServerStorage
-- Edit-time proofs already made in report 204 (not repeated here): verify clean on all twelve units, digests exact after an undo round trip, Halloween dress both ways, part census PASS, scripts unchanged.

-- CHUNK 0 (Edit): the boxes of the rig's head, cap and arms as a ReplicatedStorage attribute the client reads (the client VM has no _G.D413Models). Clear it afterwards: RS:SetAttribute("D413Boxes", nil).
-- Keyed by the model's name, then the part's: c the centre of the part's boxes in rig space, b each box's { centre - c (x, y, z), half size (x, y, z) }. Board_A has no Hat.
--[==[
local HttpService = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local B36 = "0123456789abcdefghijklmnopqrstuvwxyz"
-- tools/d413-pack-folk.mjs --kit prints this text: the six Hub models' head, cap and arm parts, boxes as 7-character strings (the palette key, then x y z sx sy sz in base 36)
local MINI = HttpService:JSONDecode([===[{"Hattie_A":{"voxelSize":0.25,"origin":[-2,0,-1.5],"parts":[{"name":"Head","offset":[4,17,2],"boxes":"S100115M200411S600115S201474H105683M110111S210421M610111S111164S611164P020211P620211S021132S721132H023115H723115H128221H528221S030141E130211S330241E530211S730121S033121S733121H034154H734144E140111W240111E540111W640111H248111H548111S150221S550211H750132H051131S052111S752111H053131H753131H560221H062121H762121H070511H171114S271413H671114H274411H774113S777111"},{"name":"RightUpperArm","offset":[12,13,4],"boxes":"C000424C020324S320111C321123C330111"},{"name":"RightLowerArm","offset":[12,10,4],"boxes":"C000231S200112C300134S001211C002332C210122C011221"},{"name":"RightHand","offset":[12,4,4],"boxes":"N101111g110214g011112g311112g121212N232111S040424"},{"name":"LeftUpperArm","offset":[0,13,4],"boxes":"C000424C020423C023321g323111C333111"},{"name":"LeftLowerArm","offset":[0,10,4],"boxes":"C000134S100112C200231S201211C102232S302111C303131C110122C311122C221111"},{"name":"LeftHand","offset":[0,8,4],"boxes":"S000424"},{"name":"Hat","offset":[2,25,0],"boxes":"Y100a1cY00111aYb0111aR212818Y222818"}]},"Pip_A":{"voxelSize":0.25,"origin":[-2,0,-1.5],"parts":[{"name":"Head","offset":[4,17,2],"boxes":"S100216M300211S500216S301275H106672S110126M210116W310211M510116S610126F020111F220116S320241F520116F720111S021123S721123H024124H724144S030131E130216E530216S730121H338211E140116W240116E540116W640116S041111S741111H042141H742141S043112S743121H045133S150216S550216H750132H051131S053111H054131H060121S160116H260221S460211H660116H063121H763114S767121H170118H470311S271114H371111S471214H671112S372113S673111H773113H674113H075112H275413S776111S077111S677111S279311"},{"name":"RightUpperArm","offset":[12,13,4],"boxes":"C000444"},{"name":"RightLowerArm","offset":[12,10,4],"boxes":"S000434"},{"name":"RightHand","offset":[12,4,4],"boxes":"q000424q121212d132211S040424"},{"name":"LeftUpperArm","offset":[0,13,4],"boxes":"C000444"},{"name":"LeftLowerArm","offset":[0,10,4],"boxes":"S000434"},{"name":"LeftHand","offset":[0,8,4],"boxes":"S000424"},{"name":"Hat","offset":[2,25,0],"boxes":"Y100a1cY00111aYb0111aD212818Y222814Y226214Y826214Y427413"}]},"Fern_A":{"voxelSize":0.25,"origin":[-2,0,-1.25],"parts":[{"name":"Head","offset":[4,17,1],"boxes":"S100616H106162S206481H606112H207171S307181H407231H308261S110216M310216S510216S616161H617151H020118P120216S320246P520216H720143S723141H724144H030133E130216E530216S033131H034124S537121E140116W240116E540116W640116S150216S550216H054113S057131H557121H060821S061811H062812S064812S066211S766122S167121S667121S268421S071116H171111S271211H471315S771112S172211H372114H173213H773112S775111H176111H676111S277111S477211"},{"name":"RightUpperArm","offset":[12,13,3],"boxes":"U000434U030413H033411"},{"name":"RightLowerArm","offset":[12,10,3],"boxes":"S000413U003231S203211U010423U213221"},{"name":"RightHand","offset":[12,8,3],"boxes":"S000424"},{"name":"LeftUpperArm","offset":[0,13,3],"boxes":"U000442U002322U302131U303111H313131H022321U023211H223121H332111H033211"},{"name":"LeftLowerArm","offset":[0,10,3],"boxes":"S000412S002312U302132U010121S110112U210222S011111U012322U120112U021111"},{"name":"LeftHand","offset":[0,8,3],"boxes":"S000424"},{"name":"Hat","offset":[3,23,0],"boxes":"C000a11C001119C901119C109211C709211U010a21U011129U911129U119221U719221U121828U329411C444222"}]},"Theo_A":{"voxelSize":0.25,"origin":[-2,0,-1.5],"parts":[{"name":"Head","offset":[4,17,2],"boxes":"S100117M200411S600118S201476H107281S307111H407181S507121M110111W210411M610111S111163S611117H114173H317171P020111S120611P720111S021124S721116H025113H527361G030121E130211G330221E530211G730121S731144S035111H735152H036152E140111W240111E540111W640117S840134H041142S043112S943111H844242H045141H846141H548241S050711H750131H952132H053132H857131H458131H060121S160211H360421H170214H870114S371311H671214H372215S572111H573114H274113H675112H778111H579211"},{"name":"RightUpperArm","offset":[12,13,4],"boxes":"O000444"},{"name":"RightLowerArm","offset":[12,10,4],"boxes":"L000421S001412S003111L103121S203211L011411O012321L312112L013111L213111O020412O322112O023311"},{"name":"RightHand","offset":[12,8,4],"boxes":"S000424"},{"name":"LeftUpperArm","offset":[0,13,4],"boxes":"O000444"},{"name":"LeftLowerArm","offset":[0,10,4],"boxes":"L000421S001213S201212L203121S303111L011213L311111O312121L313111O020314O320112O323111"},{"name":"LeftHand","offset":[0,4,4],"boxes":"j201143k301132j303141j331111x332111S040424"},{"name":"Hat","offset":[3,24,0],"boxes":"O001a21O002129O10a421O90a121O110811O112918O51a411O122818"}]},"Mabel_A":{"voxelSize":0.25,"origin":[-2,0,-1],"parts":[{"name":"Head","offset":[4,17,0],"boxes":"S100111M200411S600111H101612H103581S603115S104113H204484H107181M110111S210423M610111S111162S611162H613175H114173P020211P620211S021124S721124H025163H725163G030121E130211G330223E530211G730121E140111W240113E540113W640111H041122H741122S043112S743112H348241S050711H750131H053132H753132S060611H660121S061112S761111H762121H268121H070611H071112S171511H671211H172111S272411H672111H578111H379211"},{"name":"RightUpperArm","offset":[12,13,2],"boxes":"Y000444"},{"name":"RightLowerArm","offset":[12,10,2],"boxes":"S000414Y010421Y011323S311111Y312122Y321111"},{"name":"RightHand","offset":[12,8,2],"boxes":"S000424"},{"name":"LeftUpperArm","offset":[0,13,2],"boxes":"Y000444"},{"name":"LeftLowerArm","offset":[0,10,2],"boxes":"S000414Y010421S011311Y311123Y012322Y021311"},{"name":"LeftHand","offset":[0,8,2],"boxes":"S000424"},{"name":"Hat","offset":[6,25,2],"boxes":"H000414H111212"}]},"Board_A":{"voxelSize":0.25,"origin":[-2,0,-1],"parts":[{"name":"Head","offset":[4,17,0],"boxes":"H100211M300211H500211S101687S308251H110111M210111S310271M510111H610111H020111S120211S520211H720111S021163S721167H024111S025163S228121S528121S030151E130211E530211S730151S034151E140111W240111E540111W640111S150231S550231"},{"name":"RightUpperArm","offset":[12,13,2],"boxes":"J000444"},{"name":"RightLowerArm","offset":[12,10,2],"boxes":"S000413S003311J303131J010423J013321"},{"name":"RightHand","offset":[12,5,2],"boxes":"n201212n211122k311122S030424"},{"name":"LeftUpperArm","offset":[0,13,2],"boxes":"J000444"},{"name":"LeftLowerArm","offset":[0,10,2],"boxes":"S000413S003311J303131J010423J013321"},{"name":"LeftHand","offset":[0,8,2],"boxes":"S000424"}]}}]===])
local all = {}
for mname, m in MINI do
	local vs, o = m.voxelSize, m.origin
	local out = {}
	for _, spec in m.parts do
		local base = Vector3.new(o[1], o[2], o[3]) + Vector3.new(spec.offset[1], spec.offset[2], spec.offset[3]) * vs
		local los, his = {}, {}
		local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
		local s = spec.boxes
		for i = 1, #s // 7 do
			local at = (i - 1) * 7
			local v = {}
			for k = 1, 6 do
				v[k] = string.find(B36, string.sub(s, at + 1 + k, at + 1 + k), 1, true) - 1
			end
			local a = base + Vector3.new(v[1], v[2], v[3]) * vs
			local z = a + Vector3.new(v[4], v[5], v[6]) * vs
			los[i], his[i] = a, z
			lo = Vector3.new(math.min(lo.X, a.X), math.min(lo.Y, a.Y), math.min(lo.Z, a.Z))
			hi = Vector3.new(math.max(hi.X, z.X), math.max(hi.Y, z.Y), math.max(hi.Z, z.Z))
		end
		local c = (lo + hi) / 2
		local list = {}
		for i = 1, #los do
			local bc, h = (los[i] + his[i]) / 2 - c, (his[i] - los[i]) / 2
			list[i] = { bc.X, bc.Y, bc.Z, h.X, h.Y, h.Z }
		end
		out[spec.name] = { c = { c.X, c.Y, c.Z }, b = list }
	end
	all[mname] = out
end
local text = HttpService:JSONEncode(all)
RS:SetAttribute("D413Boxes", text)
return "D413Boxes set: " .. #text .. " characters"
]==]

-- CHUNK 1 (Client, right after start_stop_play): the load probe. A phase log of ReplicatedFirst.LoadingScreen (LoadingPhase: Programme, Leaving, Done, each with its unix time), a Scriptable camera on
-- the growers' row (P.camPos / P.camLook / P.fov; P.follow = a BasePart and P.followOffset to follow a walker) and a clock in the bottom-left corner of every frame:
-- "t <seconds since the probe> done <seconds since Done> frame <n> dt <ms>".
--[==[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RF = game:GetService("ReplicatedFirst")
local lp = Players.LocalPlayer
local P = { t0 = os.clock(), unix0 = DateTime.now().UnixTimestampMillis / 1000, ph = {}, frames = 0, hitches = {}, camOn = true, camPos = Vector3.new(46, 7, 20), camLook = Vector3.new(58, 5.2, 20) }
_G.D413Probe = P
local function rel() return os.clock() - P.t0 end
local function sinceDone() if P.doneClock then return os.clock() - P.doneClock end return nil end
task.spawn(function()
	local ls = RF:FindFirstChild("LoadingScreen")
	while ls == nil do task.wait(0.03) ls = RF:FindFirstChild("LoadingScreen") end
	local last
	local function onPhase()
		local ph = ls:GetAttribute("LoadingPhase")
		if ph ~= nil and ph ~= last then
			last = ph
			table.insert(P.ph, { ph, rel(), DateTime.now().UnixTimestampMillis / 1000 })
			if ph == "Done" then P.doneClock = os.clock() end
		end
	end
	ls:GetAttributeChangedSignal("LoadingPhase"):Connect(onPhase)
	onPhase()
end)
task.spawn(function()
	local pg = lp:WaitForChild("PlayerGui")
	local gui = Instance.new("ScreenGui")
	gui.Name = "D413Probe" gui.ResetOnSpawn = false gui.DisplayOrder = 100000 gui.IgnoreGuiInset = true
	local lbl = Instance.new("TextLabel")
	lbl.AnchorPoint = Vector2.new(0, 1) lbl.Position = UDim2.new(0, 8, 1, -8) lbl.Size = UDim2.fromOffset(760, 46)
	lbl.BackgroundColor3 = Color3.new(0, 0, 0) lbl.BackgroundTransparency = 0.2
	lbl.TextColor3 = Color3.fromRGB(255, 255, 120) lbl.Font = Enum.Font.Code lbl.TextSize = 28
	lbl.TextXAlignment = Enum.TextXAlignment.Left lbl.Text = "" lbl.Parent = gui
	gui.Parent = pg
	P.gui = gui
	RunService:BindToRenderStep("D413ProbeCam", Enum.RenderPriority.Camera.Value + 1, function(dt)
		P.frames += 1
		local cam = workspace.CurrentCamera
		if P.follow and P.follow.Parent then
			local p = P.follow.Position
			P.camLook = p + Vector3.new(0, 0.5, 0)
			P.camPos = p + P.followOffset
		end
		if P.camOn and cam then
			cam.CameraType = Enum.CameraType.Scriptable
			cam.FieldOfView = P.fov or 70
			cam.CFrame = CFrame.lookAt(P.camPos, P.camLook)
			cam.Focus = CFrame.new(P.camLook)
		end
		local sd = sinceDone()
		lbl.Text = string.format("t %6.2f  done %s  frame %d  dt %3.0fms", rel(), sd and string.format("%+6.2f", sd) or "  ----", P.frames, dt * 1000)
		if dt > 0.05 then table.insert(P.hitches, { rel(), dt }) end
	end)
end)
return string.format("probe on at client t=%.2f (unix %.2f)", rel(), P.unix0)
]==]

-- CHUNK 2 (Client, after Done + 8 s): the test kit. It defines _G.D413T and runs nothing; chunk 2a runs it rig by rig. The rig names are the Hub.People children: Host (Hattie), Keeper (Pip), Fairgoer1 (Fern),
-- Fairgoer2 (Theo), Fairgoer3 (Mabel), Fairgoer4 (the regular, no cap).
--   T.rigTest(name)             tags, idle FEET (2 s), walk-track FEET (3 s), BADGE and DRESS rows of Hub.People[name]
--   T.feet(model, s)            the lowest foot bottom (bounding-box lowest corner) above the ground under the root over s seconds: median, left and right range, the root's height above the ground
--   T.directWalk(model, s)      the same while the game's walk track (Balance.Folk.WalkAnimationId 913402848, Movement priority, speed 0.75) plays on the rig's Animator at home
--   T.badge(model)              the FolkBadge's anchor against the top of the head and the accessories
--   T.collide({ z, ... })       the player's character walks east into x 58 at each z from x 50 for 2.6 s: furthest x and the climb (the growers' row: Fairgoer1, 2 and 3)
--   T.sayHello(model, s, new)   stands the character 5.5 studs in front of the rig (along its root's look vector), reads the TalkPrompt and the HelloFloat label, presses the prompt (InputHoldBegin/End:
--                               ActionBubble's own path), lists the tracks and measures the arm-to-head gap while Wave plays (new = true: voxel boxes from D413Boxes; false: bounding boxes)
--   T.dress(model)              the rig's accessories (ShowWhen, handle collision, material)
--[==[
local HttpService = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local BOX = HttpService:JSONDecode(RS:GetAttribute("D413Boxes"))
local T = {}
_G.D413T = T
T.MODEL = { Host = "Hattie_A", Keeper = "Pip_A", Fairgoer1 = "Fern_A", Fairgoer2 = "Theo_A", Fairgoer3 = "Mabel_A", Fairgoer4 = "Board_A" }
local people = workspace.Map.Hub.People
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local function refreshFilter()
	local ex = { people }
	local fx = workspace:FindFirstChild("ClientFx")
	if fx then table.insert(ex, fx) end
	local ch = Players.LocalPlayer.Character
	if ch then table.insert(ex, ch) end
	rp.FilterDescendantsInstances = ex
end
T.refreshFilter = refreshFilter
refreshFilter()
local function ext(p)
	local cf, s = p.CFrame, p.Size
	return (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
end
function T.bottomY(p) return p.CFrame.Position.Y - ext(p) end
function T.topY(p) return p.CFrame.Position.Y + ext(p) end
function T.ground(model)
	local hit = workspace:Raycast(model.HumanoidRootPart.Position + Vector3.new(0, 2, 0), Vector3.new(0, -12, 0), rp)
	return hit and hit.Position.Y or nil
end
function T.feet(model, seconds)
	local rows = {}
	local conn = RunService.Heartbeat:Connect(function()
		local g = T.ground(model)
		if g then
			rows[#rows + 1] = { T.bottomY(model.LeftFoot) - g, T.bottomY(model.RightFoot) - g, model.HumanoidRootPart.Position.Y - g }
		end
	end)
	local t0 = os.clock()
	while os.clock() - t0 < seconds do task.wait(0.05) end
	conn:Disconnect()
	local lows, minL, minR, maxL, maxR, rootMin, rootMax = {}, math.huge, math.huge, -math.huge, -math.huge, math.huge, -math.huge
	for _, r in ipairs(rows) do
		minL, minR = math.min(minL, r[1]), math.min(minR, r[2])
		maxL, maxR = math.max(maxL, r[1]), math.max(maxR, r[2])
		lows[#lows + 1] = math.min(r[1], r[2])
		rootMin, rootMax = math.min(rootMin, r[3]), math.max(rootMax, r[3])
	end
	table.sort(lows)
	return { n = #rows, minL = minL, minR = minR, maxL = maxL, maxR = maxR, med = lows[math.max(1, #lows // 2)] or 0, rootMin = rootMin, rootMax = rootMax }
end
function T.fmt(s)
	return string.format("n=%d lowest-foot median %.3f | left %.3f..%.3f right %.3f..%.3f | root above ground %.3f..%.3f", s.n, s.med, s.minL, s.maxL, s.minR, s.maxR, s.rootMin, s.rootMax)
end
function T.directWalk(model, seconds)
	local animator = model:FindFirstChildWhichIsA("Animator", true)
	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://913402848"
	local track = animator:LoadAnimation(anim)
	track.Priority = Enum.AnimationPriority.Movement
	track.Looped = true
	track:Play(0.1, 1, 0.75)
	task.wait(0.4)
	local s = T.feet(model, seconds)
	track:Stop(0.1)
	task.wait(0.2)
	track:Destroy()
	anim:Destroy()
	return s
end
-- the gap between two oriented boxes: the largest separation along the 15 SAT axes (positive: apart by at least that; zero or negative: they overlap, by that depth at the weakest axis)
local function sat(ca, ha, Aa, cb, hb, Ab)
	local t = cb - ca
	local best = -math.huge
	local function test(axis)
		local m = axis.Magnitude
		if m < 1e-5 then return end
		axis = axis / m
		local ra = math.abs(Aa[1]:Dot(axis)) * ha.X + math.abs(Aa[2]:Dot(axis)) * ha.Y + math.abs(Aa[3]:Dot(axis)) * ha.Z
		local rb = math.abs(Ab[1]:Dot(axis)) * hb.X + math.abs(Ab[2]:Dot(axis)) * hb.Y + math.abs(Ab[3]:Dot(axis)) * hb.Z
		local g = math.abs(t:Dot(axis)) - ra - rb
		if g > best then best = g end
	end
	for i = 1, 3 do test(Aa[i]) test(Ab[i]) end
	for i = 1, 3 do for j = 1, 3 do test(Aa[i]:Cross(Ab[j])) end end
	return best
end
T.sat = sat
local function boxesOf(mname, part, name)
	local cf = part.CFrame
	local list = {}
	for i, b in ipairs(BOX[mname][name].b) do
		list[i] = { cf:PointToWorldSpace(Vector3.new(b[1], b[2], b[3])), Vector3.new(b[4], b[5], b[6]) }
	end
	return list, { cf.RightVector, cf.UpVector, cf.LookVector }
end
-- mname is the model's name in D413Boxes (T.MODEL[rig name]); nameA and nameB are part names in it ("Head", "Hat", "RightHand" ...)
function T.gap(mname, partA, nameA, partB, nameB)
	local la, Aa = boxesOf(mname, partA, nameA)
	local lb, Ab = boxesOf(mname, partB, nameB)
	local best, bi, bj = math.huge, 0, 0
	for i, a in ipairs(la) do
		for j, b in ipairs(lb) do
			if (a[1] - b[1]).Magnitude < 3.2 then
				local g = sat(a[1], a[2], Aa, b[1], b[2], Ab)
				if g < best then best, bi, bj = g, i, j end
			end
		end
	end
	return best, bi, bj
end
-- the rig's everyday cap's Handle (not the CostumeHat), when the model has a Hat part in the boxes
function T.capOf(model)
	local mname = T.MODEL[model.Name]
	if not (mname and BOX[mname] and BOX[mname].Hat) then return nil end
	for _, d in ipairs(model:GetChildren()) do
		if d:IsA("Accessory") and d.Name ~= "CostumeHat" and d:FindFirstChild("Handle") then return d.Handle end
	end
	return nil
end
function T.armsVsHead(model)
	local mname = T.MODEL[model.Name]
	local head = model.Head
	local cap = T.capOf(model)
	local best, what = math.huge, ""
	for _, arm in ipairs({ "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand" }) do
		local g, i, j = T.gap(mname, model[arm], arm, head, "Head")
		if g < best then best, what = g, arm .. "#" .. i .. " vs Head#" .. j end
		if cap then
			g, i, j = T.gap(mname, model[arm], arm, cap, "Hat")
			if g < best then best, what = g, arm .. "#" .. i .. " vs Hat#" .. j end
		end
	end
	return best, what
end
function T.bboxGap(partA, partB)
	local ca, cb = partA.CFrame, partB.CFrame
	return sat(ca.Position, partA.Size / 2, { ca.RightVector, ca.UpVector, ca.LookVector }, cb.Position, partB.Size / 2, { cb.RightVector, cb.UpVector, cb.LookVector })
end
function T.badge(model)
	local out = {}
	local top = -math.huge
	local head = model:FindFirstChild("Head")
	if head then top = math.max(top, T.topY(head)) end
	for _, d in ipairs(model:GetChildren()) do
		if d:IsA("Accessory") and d:FindFirstChild("Handle") then top = math.max(top, T.topY(d.Handle)) end
	end
	local found = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BillboardGui") then
			local ad = d.Adornee or d.Parent
			if ad and ad:IsA("BasePart") and ad:IsDescendantOf(model) then found[#found + 1] = d end
		end
	end
	for _, d in ipairs(Players.LocalPlayer.PlayerGui:GetDescendants()) do
		if d:IsA("BillboardGui") and d.Adornee and d.Adornee:IsDescendantOf(model) then found[#found + 1] = d end
	end
	for _, bb in ipairs(found) do
		local part = bb.Adornee or bb.Parent
		local pos = part.Position + bb.StudsOffsetWorldSpace + part.CFrame:VectorToWorldSpace(bb.StudsOffset)
		out[#out + 1] = string.format("%s on %s (adornee %s): anchor y %.2f, offset %s, size %s; head/hat top y %.2f; anchor above the top %.2f", bb.Name, bb.Parent and bb.Parent.Name or "nil", part.Name, pos.Y, tostring(bb.StudsOffset), tostring(bb.Size), top, pos.Y - top)
	end
	if #out == 0 then out[1] = "no BillboardGui on " .. model.Name end
	return table.concat(out, "\n")
end
function T.collide(zs)
	local lp = Players.LocalPlayer
	local char = lp.Character
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char.HumanoidRootPart
	local out = {}
	for _, z in ipairs(zs) do
		char:PivotTo(CFrame.lookAt(Vector3.new(50, 5.5, z), Vector3.new(60, 5.5, z)))
		root.AssemblyLinearVelocity = Vector3.zero
		task.wait(0.7)
		hum:MoveTo(Vector3.new(70, 5.5, z))
		local t0 = os.clock()
		local maxX, maxY, y0 = -1e9, -1e9, root.Position.Y
		while os.clock() - t0 < 2.6 do
			maxX = math.max(maxX, root.Position.X)
			maxY = math.max(maxY, root.Position.Y)
			task.wait()
		end
		out[#out + 1] = string.format("walk east into z=%d from x=50: furthest x %.2f, end x %.2f, root y %.2f..%.2f", z, maxX, root.Position.X, y0, maxY)
	end
	return table.concat(out, "\n")
end
function T.sayHello(model, watchSeconds, newRig)
	local lp = Players.LocalPlayer
	local char = lp.Character
	local root = char.HumanoidRootPart
	local hrp = model.HumanoidRootPart
	local stand = hrp.Position + hrp.CFrame.LookVector * 5.5
	char:PivotTo(CFrame.lookAt(Vector3.new(stand.X, hrp.Position.Y + 1, stand.Z), Vector3.new(hrp.Position.X, hrp.Position.Y + 1, hrp.Position.Z)))
	root.AssemblyLinearVelocity = Vector3.zero
	task.wait(1.6)
	local out = {}
	local prompt = model.HumanoidRootPart:FindFirstChild("TalkPrompt")
	if not prompt then return "no TalkPrompt on " .. model.Name end
	out[#out + 1] = string.format("TalkPrompt before the press: Enabled %s Style %s ActionText '%s' ObjectText '%s' MaxActivationDistance %.1f HoldDuration %.2f on %s; character %.1f studs from the root", tostring(prompt.Enabled), prompt.Style.Name, prompt.ActionText, prompt.ObjectText, prompt.MaxActivationDistance, prompt.HoldDuration, prompt.Parent.Name, (root.Position - model.HumanoidRootPart.Position).Magnitude)
	for _, g in ipairs(lp.PlayerGui:GetDescendants()) do
		if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text ~= "" then
			local s = g.Text:lower()
			if s:find("hello") or s:find("talk") then out[#out + 1] = "gui text '" .. g.Text .. "' (" .. g.ClassName .. ", visible " .. tostring(g.Visible) .. ") at " .. g:GetFullName() end
		end
	end
	local fx = workspace:FindFirstChild("ClientFx")
	local folder = fx and fx:FindFirstChild("People")
	out[#out + 1] = "LastLine before: " .. tostring(folder and folder:GetAttribute("LastLine"))
	local animator = model:FindFirstChildWhichIsA("Animator", true)
	local seen, waveGap, waveWhat, waveFrames = {}, math.huge, "", 0
	local restGap = if newRig then T.armsVsHead(model) else T.bboxGap(model.RightHand, model.Head)
	local conn = RunService.Heartbeat:Connect(function()
		local names, waving = {}, false
		for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
			local id = (t.Animation and t.Animation.AnimationId or ""):match("%d+") or "?"
			names[#names + 1] = (t.Animation and t.Animation.Name or "?") .. ":" .. id
			if id == "507770239" then waving = true end
		end
		table.sort(names)
		local k = table.concat(names, " | ")
		seen[k] = (seen[k] or 0) + 1
		if waving then
			waveFrames += 1
			local g, what
			if newRig then g, what = T.armsVsHead(model) else g, what = T.bboxGap(model.RightHand, model.Head), "RightHand bbox vs Head bbox" end
			if g < waveGap then waveGap, waveWhat = g, what end
		end
	end)
	prompt:InputHoldBegin()
	task.wait(0.15)
	prompt:InputHoldEnd()
	local t0 = os.clock()
	while os.clock() - t0 < watchSeconds do task.wait(0.05) end
	conn:Disconnect()
	out[#out + 1] = string.format("after the press (%.1f s): LastLine %s", watchSeconds, tostring(folder and folder:GetAttribute("LastLine")))
	for k, v in pairs(seen) do out[#out + 1] = string.format("tracks [%s] x%d frames", k, v) end
	out[#out + 1] = string.format("rest pose: closest arm-to-head/cap gap %.3f; Wave frames %d; closest approach while waving: %s, gap %.3f studs (negative = the voxels overlap)", restGap, waveFrames, waveWhat, waveGap)
	return table.concat(out, "\n")
end
function T.dress(model)
	local out = {}
	for _, d in ipairs(model:GetChildren()) do
		if d:IsA("Accessory") then
			local h = d:FindFirstChild("Handle")
			out[#out + 1] = string.format("accessory %s: ShowWhen %s, ParkedFrom %s, Handle %s cc=%s size %s material %s", d.Name, tostring(d:GetAttribute("ShowWhen")), tostring(d:GetAttribute("ParkedFrom")), h and h.ClassName or "-", h and tostring(h.CanCollide) or "-", h and tostring(h.Size) or "-", h and h.Material.Name or "-")
		end
	end
	if #out == 0 then out[1] = "no accessory on " .. model.Name end
	return table.concat(out, "\n")
end
function T.rigTest(name)
	refreshFilter()
	local model = people:FindFirstChild(name)
	if not model then return "no Hub.People." .. name end
	local out = {}
	local bp = 0
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then bp += 1 end
	end
	out[#out + 1] = "RIG: " .. model.Name .. " D413=" .. tostring(model:GetAttribute("D413")) .. " head class " .. model.Head.ClassName .. " tags [" .. table.concat(CollectionService:GetTags(model), ",") .. "] BaseParts " .. bp
	out[#out + 1] = "IDLE (2 s): " .. T.fmt(T.feet(model, 2.0))
	out[#out + 1] = "DIRECT WALK track 913402848 at speed 0.75 (3 s): " .. T.fmt(T.directWalk(model, 3.0))
	out[#out + 1] = "BADGE: " .. T.badge(model)
	out[#out + 1] = "DRESS: " .. T.dress(model)
	return table.concat(out, "\n")
end
return "D413T loaded for " .. #HttpService:JSONEncode(BOX) .. " characters of boxes; rigs: Host Keeper Fairgoer1 Fairgoer2 Fairgoer3 Fairgoer4"
]==]

-- CHUNK 2a (Client): one call per rig, about 8 s each:
--   return _G.D413T.rigTest("Host")        -- then "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4"
-- Passes when the idle and walk-track feet read what report 199 read for Theo's fixed model (the lowest foot within a few hundredths of the ground), the badge sits above the head or the cap, FairNpc is in
-- the tags row, and Fairgoer4 shows no accessory in the preopen dressing.

-- CHUNK 2b (Client): then, one call each (the character is moved by both):
--   return _G.D413T.collide({ 14, 20, 26 })
--   return _G.D413T.sayHello(workspace.Map.Hub.People.Fairgoer2, 5.0, true)        -- true: the new voxel rig; false: the original MeshPart rig; any rig with a TalkPrompt
-- The press waves (a line is not said in the first minute or before tutorial step 3: FolkTalk's quiet start); the HelloFloat label is the docked "Say hello" button.

-- CHUNK 2c (Client): the wave in detail, per arm part, idle against wave (the waving arm is the rig's LEFT: its hand, forearm and shoulder move; T from chunk 2 must be loaded; character moved as in sayHello).
-- Set RIG to a Hub.People name (default Fairgoer2); the cap is the rig's everyday cap (none for Fairgoer4).
--[==[
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local T = _G.D413T
local RIG = "Fairgoer2"
local model = workspace.Map.Hub.People[RIG]
local mname = T.MODEL[RIG]
local hrp = model.HumanoidRootPart
local char = Players.LocalPlayer.Character
local stand = hrp.Position + hrp.CFrame.LookVector * 5.5
char:PivotTo(CFrame.lookAt(Vector3.new(stand.X, hrp.Position.Y + 1, stand.Z), Vector3.new(hrp.Position.X, hrp.Position.Y + 1, hrp.Position.Z)))
char.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
task.wait(1.6)
local prompt = hrp:FindFirstChild("TalkPrompt")
local animator = model:FindFirstChildWhichIsA("Animator", true)
local head, cap = model.Head, T.capOf(model)
local parts = { "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand" }
local mins = {}
for _, p in ipairs(parts) do
	mins[p .. "/Head"] = { idle = math.huge, wave = math.huge, idleWhere = "", waveWhere = "" }
	mins[p .. "/Cap"] = { idle = math.huge, wave = math.huge, idleWhere = "", waveWhere = "" }
end
local waveFrames, idleFrames = 0, 0
local conn = RunService.Heartbeat:Connect(function()
	local waving = false
	for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
		if ((t.Animation and t.Animation.AnimationId or ""):match("%d+")) == "507770239" then waving = true end
	end
	if waving then waveFrames += 1 else idleFrames += 1 end
	local f = if waving then "wave" else "idle"
	for _, p in ipairs(parts) do
		local g1, i1, j1 = T.gap(mname, model[p], p, head, "Head")
		local k1, k2 = mins[p .. "/Head"], mins[p .. "/Cap"]
		if g1 < k1[f] then k1[f] = g1 k1[f .. "Where"] = i1 .. "/" .. j1 end
		if cap then
			local g2, i2, j2 = T.gap(mname, model[p], p, cap, "Hat")
			if g2 < k2[f] then k2[f] = g2 k2[f .. "Where"] = i2 .. "/" .. j2 end
		end
	end
end)
task.wait(0.8)
prompt:InputHoldBegin()
task.wait(0.15)
prompt:InputHoldEnd()
local t0 = os.clock()
while os.clock() - t0 < 4.5 do task.wait(0.05) end
conn:Disconnect()
local out = { string.format("%s (%s): frames: idle %d, wave %d (gap in studs between each arm part's voxel boxes and the head's / the cap's; negative = overlap)", RIG, mname, idleFrames, waveFrames) }
for _, p in ipairs(parts) do
	local a, b = mins[p .. "/Head"], mins[p .. "/Cap"]
	out[#out + 1] = string.format("%-13s vs Head: idle %.3f (%s) wave %.3f (%s) | vs Cap: idle %.3f wave %.3f", p, a.idle, a.idleWhere, a.wave, a.waveWhere, b.idle, b.wave)
end
return table.concat(out, "\n")
]==]

-- CHUNK 3 (Server, then Client): the rota walk. The field opens at season clock >= Content.Seasons[1].openAt (Fri 23 Oct 16:00 UTC = 1792771200):
--   Server:  game.ServerStorage.DevHooks:Invoke("Season", "Clock", 1792778400)
-- A grower walks its trip only in its rota round (Folk.GrowerRota { mabel, theo, fern }; round n = floor((startsAt - 150) / 600), the walker is rota[n % 3 + 1]: Theo's rounds are n % 3 == 1, ten minutes
-- in thirty) and only from its anchor: set ClientFx.People's DevRoundOffset so that the round time is 3 s (the anchor stands until tau 14) and Theo's FolkState turns "Walk" about 11 s later:
--   Client:  local RS = game:GetService("ReplicatedStorage")
--            local now = workspace:GetServerTimeNow()
--            local startsAt = RS:GetAttribute("ContestStartsAt")      -- or floor((now - 150) / 600) * 600 + 150 while it reads 0
--            workspace.ClientFx.People:SetAttribute("DevRoundOffset", 3 - (now - startsAt))
-- Halloween in play: Server DevHooks:Invoke("Season", "Clock", 1793277000) (Thu 29 Oct 12:30 UTC; the dressing window is 1792972800..1793577600); a few seconds later the rig wears its CostumeHat.
-- Do not require the game's modules from execute_luau: the client modules load a second, uninitialised copy there (ClientState.contest() is nil).

-- CHUNK 4 (Client): the template folk. FairFolk keeps client-local clones of Assets.People's Rosie, Bert, FolkParent and FolkChild (the child is built at 0.8) in Workspace.ClientFx.People, shown by the
-- field's routine. Each clone: its state, tier and parts, its feet over 1.5 s and its badge. T from chunk 2 must be loaded. A clone that is Parked or Far reads nothing (no ground under a parked root).
--[==[
local T = _G.D413T
T.refreshFilter()
local folder = workspace.ClientFx.People
local out = {}
for _, m in ipairs(folder:GetChildren()) do
	if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") then
		local unions, parts = 0, 0
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then parts += 1 end
			if d:IsA("UnionOperation") then unions += 1 end
		end
		local row = string.format("%s: FolkId %s state %s tier %s | BaseParts %d unions %d | head size %s", m.Name, tostring(m:GetAttribute("FolkId")), tostring(m:GetAttribute("FolkState")), tostring(m:GetAttribute("FolkTier")), parts, unions, tostring(m.Head.Size))
		out[#out + 1] = row
		if m:GetAttribute("FolkState") ~= "Parked" and m:GetAttribute("FolkTier") ~= "Far" then
			out[#out + 1] = "   FEET (1.5 s): " .. T.fmt(T.feet(m, 1.5))
			out[#out + 1] = "   BADGE: " .. T.badge(m)
		end
	end
end
if #out == 0 then out[1] = "no clone in ClientFx.People yet (the field opens at the season clock of chunk 3)" end
return table.concat(out, "\n")
]==]

-- CHUNK 5 (Client): the face camera. The probe of chunk 1 holds a Scriptable camera; this points it at a rig's face from 6 studs and then the MCP's screen_capture takes the frame (one capture at a time, only
-- while Studio is drawing; retry once on a timeout, then stop and report it). The painted faces and the Bloom: report 203 capped the palest skins and the eye whites; the read is whether a face glows out.
--[==[
local P = assert(_G.D413Probe, "run chunk 1 first")
local RIG = "Fairgoer2"
local head = workspace.Map.Hub.People[RIG].Head
P.follow = nil
P.camPos = head.Position + head.CFrame.LookVector * 6 + Vector3.new(0, 0.3, 0)
P.camLook = head.Position
P.fov = 35
return string.format("camera on %s's face from 6 studs: %s", RIG, tostring(P.camPos))
]==]

-- CHUNK 6 (Server, then Client): the tags. FairNpc is on the six Hub.People models and on nothing else; the templates and the clones carry none; no instance under ServerStorage carries a tag.
--   Server or Client: local CS = game:GetService("CollectionService")
--                     local n, bad = 0, {}
--                     for _, m in CS:GetTagged("FairNpc") do n += 1 if not (m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")) then table.insert(bad, m:GetFullName()) end end
--                     return n .. " tagged FairNpc (expected 6); not a Humanoid model: " .. table.concat(bad, ", ")
