assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-113-play-capture-kit-cards.luau (world-builder, giant-pumpkin v2 drop 4.1 card-frames run, report 148; CLIENT datamodel of a play session started under ServerStorage.DevPlayLock)
-- The client side of a card-frame session; everything it makes or changes is client-local and goes when play stops. It is d41-66's kit with the one change the Game Master ordered: it NEVER empties a folder under
-- Workspace.ClientFx (report 145's TrailDot error came from ClearAllChildren on ClientFx.Trail destroying the dots Trail.layout still pools). ClientFx.Growers (the giants) and ClientFx.People are the subject
-- and are left alone. The trail's dots are hidden by Transparency 1 and their emitters switched off and cleared, every frame, and put back by stop(). After it, _G.WB148 holds:
--   WB.hide()                 every PlayerGui ScreenGui disabled (new ones too), the core GUI off, and the ScreenGuis inside the CoreGui.TopBarApp FOLDER disabled. Nothing in ClientFx is touched. Called by look().
--   WB.quiet()                the trail's dots (BaseParts under ClientFx.Trail): Transparency 1; their ParticleEmitters: Enabled false and Clear(). Run every frame by the camera's render step.
--   WB.look(eye, at, fov)     hold the camera at CFrame.lookAt(eye, at), vertical FieldOfView fov (default 70), Scriptable, by a render step at Last priority (the game sets the camera back to Custom
--                             a few seconds after joining; the binding wins every frame)
--   WB.round(tau)             the folk clock: sets the client-local DevRoundOffset on ClientFx.People so that the round time is tau now and counts on from there (FairFolk reads it in Studio only)
--   WB.badges(on)             the people's BillboardGuis (name and role badges, speech cards) Enabled on or off (originals kept)
--   WB.growers()              Grower_<id> under ClientFx.Growers: the Giants hook, each giant's bed, lbs, tend days, medal, pivot, extents and its sign's texts
--   WB.people()               ClientFx.People and the Hub rigs: FolkId, FolkState, FolkTier, where they stand and how far from the camera; the People folder's hooks
--   WB.info()                 ScreenGuis enabled, ClientFx children, the trail's dots, the camera
--   WB.stop()                 give everything back (render step unbound, GUIs, trail dots, emitters and badges restored)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer
local STEP = "WB148Cam"
local ROUND_SECONDS, OFFSET_SECONDS = 600, 150 -- Balance.Contest, for the fallback when the server has not published a round
local prev = (_G :: any).WB148
if prev then
	prev.stop()
end
local WB: any = { guis = {}, topbar = {}, seen = {}, badgeSeen = {}, target = nil, fov = 70 }
;(_G :: any).WB148 = WB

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

RunService:BindToRenderStep(STEP, Enum.RenderPriority.Last.Value, function()
	WB.quiet()
	local cam = workspace.CurrentCamera
	if WB.target and cam then
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = WB.target
		cam.FieldOfView = WB.fov
	end
end)

function WB.look(eye: Vector3, at: Vector3, fov: number?): string
	WB.hide()
	WB.target, WB.fov = CFrame.lookAt(eye, at), fov or 70
	return string.format("camera (%.1f, %.1f, %.1f) -> (%.1f, %.1f, %.1f), FOV %d", eye.X, eye.Y, eye.Z, at.X, at.Y, at.Z, fov or 70)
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
						table.insert(texts, d.Name .. "=" .. d.Text)
					end
				end
			end
			table.insert(lines, string.format("  %s bed %s, lbs %s, tendDays %s, medal %s; pivot (%.1f, %.1f, %.1f), extents (%.1f, %.1f, %.1f); sign %s: %s", m.Name, tostring(m:GetAttribute("BedIndex")), tostring(m:GetAttribute("Lbs")), tostring(m:GetAttribute("TendDays")), tostring(m:GetAttribute("Medal")), pivot.X, pivot.Y, pivot.Z, sz.X, sz.Y, sz.Z, if sign then tostring((sign :: any).Enabled) else "none", table.concat(texts, " | ")))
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
			table.insert(lines, string.format("  %-9s %-8s state %-7s tier %-4s at (%.1f, %.1f, %.1f), %.0f studs from the camera", tostring(m:GetAttribute("FolkId") or m.Name), where, tostring(m:GetAttribute("FolkState")), tostring(m:GetAttribute("FolkTier")), p.X, p.Y, p.Z, (p - cam.CFrame.Position).Magnitude))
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
	return string.format("ScreenGuis enabled: [%s]; ClientFx: %s; trail dots %d (%d hidden); camera %s at (%.1f, %.1f, %.1f) FOV %.0f; render step alive", table.concat(on, ","), table.concat(fx, " "), dots, hidden, tostring(cam.CameraType), cam.CFrame.X, cam.CFrame.Y, cam.CFrame.Z, cam.FieldOfView)
end

function WB.stop()
	pcall(function()
		RunService:UnbindFromRenderStep(STEP)
	end)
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
	WB.target = nil
end

WB.hide()
return "_G.WB148 ready: hide, quiet, look, round, badges, growers, people, info, stop. " .. WB.info()
