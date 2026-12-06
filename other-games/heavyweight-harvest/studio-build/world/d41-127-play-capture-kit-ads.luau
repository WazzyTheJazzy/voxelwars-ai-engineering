assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-127-play-capture-kit-ads.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel of a play session started under ServerStorage.DevPlayLock)
-- d41-113's kit (report 148) with the additions the ad frames need. Everything it makes or changes is client-local and goes when play stops (WB.stop() also gives it back by hand). It NEVER empties or destroys
-- anything under Workspace.ClientFx (ClientFx.Growers and ClientFx.People are the subject); the trail's dots are hidden by Transparency 1 and their emitters switched off. After it, _G.WB155 holds:
--   WB.hide()                 every PlayerGui ScreenGui disabled (new ones too: the render step repeats it twice a second), the core GUI off, the CoreGui.TopBarApp ScreenGuis disabled
--   WB.quiet()                the trail's dots hidden (Transparency 1, emitters off and cleared), run every frame by the camera's render step
--   WB.look(eye, at, fov)     hold the camera at CFrame.lookAt(eye, at), vertical FieldOfView fov (default 70), Scriptable, by a render step at Last priority; clears a running timeline
--   WB.timeline(list, t0)     a camera timeline: list of { dt = seconds after t0, eye, at, fov } (t0 = a server time, default now); the render step takes the newest entry whose time has come
--   WB.round(tau)             the folk clock: sets the client-local DevRoundOffset on ClientFx.People so that the round time is tau now and counts on (FairFolk reads it in Studio only)
--   WB.badges(on)             the people's BillboardGuis (name and role badges) on or off; WB.say's card is never touched by it
--   WB.hideSelf(on)           the player's own character hidden locally (LocalTransparencyModifier 1 every frame, no name tag): no real user name in a frame
--   WB.find(id)               the Model of a FolkId ("mabel", "rosie" ... : a Hub rig or a ClientFx.People clone), or nil
--   WB.say(id, key)           a FolkSay card on that person's head with the fixed Content.Lines text of key, placed as FolkTalk.say places it (Adornee Head, StudsOffset = the badge's offset, MaxDistance Balance.FolkTalk.SayStuds)
--   WB.unsay()                the staged cards away
--   WB.burst(key, at, count)  the game's own Fx.burst on a point (a clone of Assets.Fx.<key> under Terrain, emitted once, removed after 5 s)
--   WB.stage(name)            Workspace.WB155Stage (a client-only Folder for staged models), made on first use
--   WB.growers() / WB.people() / WB.info()   reads (as d41-113)
--   WB.stop()                 give everything back: render step unbound, GUIs, trail dots, emitters, badges, character, staged models and cards removed
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer
local STEP = "WB155Cam"
local ROUND_SECONDS, OFFSET_SECONDS = 600, 150 -- Balance.Contest, for the fallback when the server has not published a round
local prev = (_G :: any).WB155
if prev then
	prev.stop()
end
local WB: any = { guis = {}, topbar = {}, seen = {}, badgeSeen = {}, selfSeen = {}, target = nil, fov = 70, line = nil, selfHidden = false, frame = 0, say = nil }
;(_G :: any).WB155 = WB

local function clientFx(name: string): Instance?
	local fx = workspace:FindFirstChild("ClientFx")
	return if fx then fx:FindFirstChild(name) else nil
end

function WB.hide()
	for _, g in lp:WaitForChild("PlayerGui"):GetChildren() do
		if g:IsA("ScreenGui") then
			if WB.guis[g] == nil then
				WB.guis[g] = g.Enabled
			end
			g.Enabled = false
		end
	end
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	end)
	local topbar = game:GetService("CoreGui"):FindFirstChild("TopBarApp")
	if topbar then
		for _, g in topbar:GetChildren() do
			if g:IsA("ScreenGui") then
				if WB.topbar[g] == nil then
					WB.topbar[g] = g.Enabled
				end
				g.Enabled = false
			end
		end
	end
end

function WB.quiet(): number
	local trail = clientFx("Trail")
	if trail == nil then
		return 0
	end
	local n = 0
	for _, d in trail:GetDescendants() do
		if d:IsA("BasePart") then
			if WB.seen[d] == nil then
				WB.seen[d] = d.Transparency
			end
			d.Transparency = 1
			n += 1
		elseif d:IsA("ParticleEmitter") then
			if WB.seen[d] == nil then
				WB.seen[d] = d.Enabled
			end
			d.Enabled = false
			d:Clear()
		end
	end
	return n
end

local function selfStep()
	local character = lp.Character
	if character == nil then
		return
	end
	for _, d in character:GetDescendants() do
		if d:IsA("BasePart") then
			if WB.selfSeen[d] == nil then
				WB.selfSeen[d] = d.LocalTransparencyModifier
			end
			d.LocalTransparencyModifier = 1
		end
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		if WB.selfSeen[humanoid] == nil then
			WB.selfSeen[humanoid] = humanoid.DisplayDistanceType
		end
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
end

RunService:BindToRenderStep(STEP, Enum.RenderPriority.Last.Value, function()
	WB.frame += 1
	WB.quiet()
	if WB.frame % 30 == 0 then
		WB.hide()
	end
	if WB.selfHidden then
		selfStep()
	end
	local cam = workspace.CurrentCamera
	local line = WB.line
	if line and cam then
		local now = workspace:GetServerTimeNow()
		for _, shot in line do
			if shot.at <= now then
				WB.target, WB.fov = shot.cframe, shot.fov
			end
		end
	end
	if WB.target and cam then
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = WB.target
		cam.FieldOfView = WB.fov
	end
end)

function WB.look(eye: Vector3, at: Vector3, fov: number?): string
	WB.hide()
	WB.line = nil
	WB.target, WB.fov = CFrame.lookAt(eye, at), fov or 70
	return string.format("camera (%.1f, %.1f, %.1f) -> (%.1f, %.1f, %.1f), FOV %d", eye.X, eye.Y, eye.Z, at.X, at.Y, at.Z, fov or 70)
end

function WB.timeline(list: { any }, t0: number?): string
	WB.hide()
	local base = t0 or workspace:GetServerTimeNow()
	local line = {}
	for _, s in list do
		table.insert(line, { at = base + s.dt, cframe = CFrame.lookAt(s.eye, s.at), fov = s.fov or 70 })
	end
	table.sort(line, function(a, b)
		return a.at < b.at
	end)
	WB.line = line
	return string.format("timeline of %d shots from server time %.2f (first at %.2f)", #line, base, line[1] and line[1].at or 0)
end

function WB.round(tau: number): string
	local people = clientFx("People")
	if people == nil then
		return "no ClientFx.People yet"
	end
	local now = workspace:GetServerTimeNow()
	local startsAt, endsAt = RS:GetAttribute("ContestStartsAt"), RS:GetAttribute("ContestEndsAt")
	if type(startsAt) ~= "number" or type(endsAt) ~= "number" or startsAt <= 0 or endsAt <= startsAt then
		startsAt = OFFSET_SECONDS + ROUND_SECONDS * math.floor((now - OFFSET_SECONDS) / ROUND_SECONDS)
		endsAt = startsAt + ROUND_SECONDS
	end
	local natural = now - startsAt
	people:SetAttribute("DevRoundOffset", tau - natural)
	return string.format("round %d..%d, round time was %.1f s; DevRoundOffset %.1f makes it %.1f and counting (the round ends in %.0f s)", startsAt, endsAt, natural, tau - natural, tau, endsAt - now)
end

function WB.badges(on: boolean): number
	local n = 0
	local roots: { Instance } = {}
	local people = clientFx("People")
	if people then
		table.insert(roots, people)
	end
	local hub = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub")
	local hubPeople = if hub then hub:FindFirstChild("People") else nil
	if hubPeople then
		table.insert(roots, hubPeople)
	end
	for _, root in roots do
		for _, d in root:GetDescendants() do
			if d:IsA("BillboardGui") then
				if WB.badgeSeen[d] == nil then
					WB.badgeSeen[d] = d.Enabled
				end
				d.Enabled = if on then WB.badgeSeen[d] else false
				n += 1
			end
		end
	end
	return n
end

function WB.hideSelf(on: boolean): string
	WB.selfHidden = on
	if on then
		selfStep()
	else
		for d, was in WB.selfSeen do
			if d.Parent then
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = was
				elseif d:IsA("Humanoid") then
					d.DisplayDistanceType = was
				end
			end
		end
		WB.selfSeen = {}
	end
	return "own character hidden: " .. tostring(on)
end

function WB.find(id: string): Model?
	local roots: { Instance } = {}
	local people = clientFx("People")
	if people then
		table.insert(roots, people)
	end
	local hub = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub")
	local hubPeople = if hub then hub:FindFirstChild("People") else nil
	if hubPeople then
		table.insert(roots, hubPeople)
	end
	for _, root in roots do
		for _, m in root:GetChildren() do
			if m:IsA("Model") and m:GetAttribute("FolkId") == id then
				return m
			end
		end
	end
	return nil
end

function WB.stage(name: string?): Folder
	local folder = workspace:FindFirstChild("WB155Stage")
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = "WB155Stage"
		folder.Parent = workspace
	end
	return folder
end

-- FolkTalk.say, by hand: the pooled card is Assets.Ui.FolkSay on the speaker's Head at its badge's anchor (the badge's own StudsOffset is FairLife.badgeOffset), MaxDistance FolkTalk.SayStuds, the card raised over
-- the badge as authored (the badge is shown), the Label the fixed Content.Lines text. A card of its own, so the game's pooled card is not disturbed.
function WB.say(id: string, key: string): string
	local Content = require(RS.Shared.Config.Content)
	local Balance = require(RS.Shared.Config.Balance)
	local model = WB.find(id)
	local head = if model then model:FindFirstChild("Head") else nil
	local text = Content.Lines[key]
	if model == nil or head == nil or text == nil then
		return "no card: model " .. tostring(model) .. ", head " .. tostring(head) .. ", line " .. tostring(text)
	end
	local badge = head:FindFirstChild("FolkBadge") or head:FindFirstChildWhichIsA("BillboardGui")
	local card: BillboardGui = RS.Assets.Ui.FolkSay:Clone()
	card.Name = "WB155Say_" .. id
	card.Adornee = head
	card.StudsOffset = if badge then (badge :: BillboardGui).StudsOffset else Vector3.new(0, 2.3, 0)
	card.MaxDistance = Balance.FolkTalk.SayStuds
	local label = card.Card.Label
	label.Text = text
	card.Enabled = true
	card.Parent = WB.stage()
	return string.format("card on %s: \"%s\" (offset %.2f, badge %s)", id, text, card.StudsOffset.Y, tostring(badge and badge.Name))
end

function WB.unsay()
	local folder = workspace:FindFirstChild("WB155Stage")
	if folder then
		for _, c in folder:GetChildren() do
			if c:IsA("BillboardGui") then
				c:Destroy()
			end
		end
	end
end

-- Fx.burst by hand (the game's pooled Fx lives in its own module state): a clone of Assets.Fx.<key> under Terrain, each emitter emits its BurstShare of count (the template's BurstDefault when nil), removed after 5 s.
function WB.burst(key: string, at: Vector3, count: number?)
	local source = RS.Assets.Fx:FindFirstChild(key)
	if source == nil then
		return "no Assets.Fx." .. key
	end
	local copy = source:Clone()
	copy.Parent = workspace.Terrain
	copy.WorldCFrame = CFrame.new(at)
	local total = count or copy:GetAttribute("BurstDefault") or 20
	for _, e in copy:GetChildren() do
		if e:IsA("ParticleEmitter") then
			local share = e:GetAttribute("BurstShare") or 1
			e:Emit(math.max(1, math.round(total * share)))
		end
	end
	task.delay(5, function()
		copy:Destroy()
	end)
	return "burst " .. key
end

function WB.growers(): string
	local gf = clientFx("Growers")
	if gf == nil then
		return "no ClientFx.Growers"
	end
	local lines = { string.format("ClientFx.Growers: Giants %s, %d children", tostring(gf:GetAttribute("Giants")), #gf:GetChildren()) }
	for _, m in gf:GetChildren() do
		if m:IsA("Model") then
			local pivot = m:GetPivot().Position
			local _, sz = m:GetBoundingBox()
			local sign = m:FindFirstChild("Sign")
			local panel = if sign then sign:FindFirstChild("Panel") else nil
			local texts = {}
			if panel then
				for _, d in panel:GetDescendants() do
					if d:IsA("TextLabel") then
						table.insert(texts, d.Name .. "=" .. d.Text .. (if d.TextFits then "" else " [TRUNCATED]"))
					end
				end
			end
			table.insert(lines, string.format("  %s bed %s, lbs %s, tendDays %s, medal %s, face %s; pivot (%.1f, %.1f, %.1f), extents (%.1f, %.1f, %.1f); sign %s: %s", m.Name, tostring(m:GetAttribute("BedIndex")), tostring(m:GetAttribute("Lbs")), tostring(m:GetAttribute("TendDays")), tostring(m:GetAttribute("Medal")), tostring(m:GetAttribute("Face")), pivot.X, pivot.Y, pivot.Z, sz.X, sz.Y, sz.Z, if sign then tostring((sign :: any).Enabled) else "none", table.concat(texts, " | ")))
		end
	end
	return table.concat(lines, "\n")
end

function WB.people(): string
	local cam = workspace.CurrentCamera
	local lines = {}
	local pf = clientFx("People")
	if pf then
		local hooks = {}
		for _, k in { "Shown", "Animated", "Walking", "Gathered", "LastNotice", "LastCheer", "LastLine", "DevRoundOffset" } do
			table.insert(hooks, k .. "=" .. tostring(pf:GetAttribute(k)))
		end
		table.insert(lines, "ClientFx.People: " .. table.concat(hooks, ", "))
	else
		table.insert(lines, "no ClientFx.People")
	end
	local function add(m: Instance, where: string)
		if m:IsA("Model") then
			local p = m:GetPivot().Position
			table.insert(lines, string.format("  %-9s %-8s state %-7s tier %-4s at (%.1f, %.1f, %.1f) yaw %.0f, %.0f studs from the camera", tostring(m:GetAttribute("FolkId") or m.Name), where, tostring(m:GetAttribute("FolkState")), tostring(m:GetAttribute("FolkTier")), p.X, p.Y, p.Z, math.deg(math.atan2(-m:GetPivot().LookVector.X, -m:GetPivot().LookVector.Z)), (p - cam.CFrame.Position).Magnitude))
		end
	end
	if pf then
		for _, m in pf:GetChildren() do
			add(m, "clone")
		end
	end
	local hub = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub")
	local hubPeople = if hub then hub:FindFirstChild("People") else nil
	if hubPeople then
		for _, m in hubPeople:GetChildren() do
			add(m, "hub rig")
		end
	end
	return table.concat(lines, "\n")
end

function WB.info(): string
	local on = {}
	for _, g in lp.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled then
			table.insert(on, g.Name)
		end
	end
	local fx = {}
	local fxf = workspace:FindFirstChild("ClientFx")
	if fxf then
		for _, c in fxf:GetChildren() do
			table.insert(fx, c.Name .. "(" .. #c:GetChildren() .. ")")
		end
	end
	local trail = clientFx("Trail")
	local dots, hidden = 0, 0
	if trail then
		for _, d in trail:GetDescendants() do
			if d:IsA("BasePart") then
				dots += 1
				if d.Transparency >= 1 then
					hidden += 1
				end
			end
		end
	end
	local cam = workspace.CurrentCamera
	return string.format("ScreenGuis enabled: [%s]; ClientFx: %s; trail dots %d (%d hidden); camera %s at (%.1f, %.1f, %.1f) FOV %.0f; server time %.2f; render step alive", table.concat(on, ","), table.concat(fx, " "), dots, hidden, tostring(cam.CameraType), cam.CFrame.X, cam.CFrame.Y, cam.CFrame.Z, cam.FieldOfView, workspace:GetServerTimeNow())
end

function WB.stop()
	pcall(function()
		RunService:UnbindFromRenderStep(STEP)
	end)
	WB.hideSelf(false)
	for g, was in WB.guis do
		if g.Parent then
			g.Enabled = was
		end
	end
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
	end)
	for g, was in WB.topbar do
		if g.Parent then
			g.Enabled = was
		end
	end
	for d, was in WB.seen do
		if d.Parent then
			if d:IsA("BasePart") then
				d.Transparency = was
			elseif d:IsA("ParticleEmitter") then
				d.Enabled = was
			end
		end
	end
	for d, was in WB.badgeSeen do
		if d.Parent then
			d.Enabled = was
		end
	end
	local staged = workspace:FindFirstChild("WB155Stage")
	if staged then
		staged:Destroy()
	end
	WB.target, WB.line = nil, nil
end

WB.hide()
return "_G.WB155 ready: hide, quiet, look, timeline, round, badges, hideSelf, find, say, unsay, burst, stage, growers, people, info, stop. " .. WB.info()
