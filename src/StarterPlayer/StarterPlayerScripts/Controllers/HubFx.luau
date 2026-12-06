--!strict
--[[
	HubFx (client)
	==============
	Places the experience-designer FX templates (ReplicatedStorage.Assets.Fx) in
	the hub. Display only, local to this client:
	  PortalShimmer  looping, on Workspace.Map.ArenaPortal.PortalFace
	  LeafFall       looping, at most Hub.Fx.LeafEmitters at once, moved to the
	                 canopies nearest the camera every LeafSwapSeconds; off in a match
	  StatueDust     a burst on a leaderboard statue slot when its statue changes
	                 (LeaderboardService sets the slot's StatueChanged attribute)
	The place streams (StreamingEnabled), so map parts are picked up as they
	arrive through Map.DescendantAdded, and re-dressed if they stream back in.
	A missing template is skipped with one warning.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local player = Players.LocalPlayer
local HUB = Config.Meta.Hub
local FX = HUB.Fx
local STATUE_TAG = "LeaderboardStatueSlot"

local HubFx = {}

local warned: { [string]: boolean } = {}
local templates: Instance? = nil

local function warnOnce(name: string)
	if not warned[name] then
		warned[name] = true
		warn("[HubFx] missing " .. name)
	end
end

local function clone(name: string): Attachment?
	local t = templates and templates:FindFirstChild(name)
	if not t or not t:IsA("Attachment") then
		warnOnce("Assets.Fx." .. name)
		return nil
	end
	return t:Clone()
end

local function setLooping(att: Attachment, enabled: boolean)
	for _, e in att:GetDescendants() do
		if e:IsA("ParticleEmitter") then
			e.Enabled = enabled
		end
	end
end

local function burst(att: Attachment)
	for _, e in att:GetDescendants() do
		if e:IsA("ParticleEmitter") then
			local count = e:GetAttribute("EmitCount")
			e:Emit(if type(count) == "number" then count else 12)
		end
	end
end

-- ─── Portal ────────────────────────────────────────────────────────────────

local function placePortal(face: BasePart)
	if face:FindFirstChild("HubFx_PortalShimmer") then
		return
	end
	local att = clone("PortalShimmer")
	if att then
		att.Name = "HubFx_PortalShimmer"
		att.Parent = face
		setLooping(att, true)
	end
end

-- ─── Leaves ────────────────────────────────────────────────────────────────

local leafPool: { Attachment } = {}
local canopies: { BasePart } = {}

-- Picks up one streamed-in map part: the portal face or a tree canopy.
local function onMapPart(d: Instance)
	if not d:IsA("BasePart") then
		return
	end
	if d.Name == FX.PortalFace then
		placePortal(d)
	elseif string.sub(d.Name, -#FX.CanopySuffix) == FX.CanopySuffix then
		if not table.find(canopies, d) then
			table.insert(canopies, d)
		end
	end
end

local function swapLeaves()
	local camera = workspace.CurrentCamera
	local inMatch = player:GetAttribute("Mode") ~= nil
	if not camera or inMatch or #canopies == 0 then
		for _, att in leafPool do
			setLooping(att, false)
		end
		return
	end
	local from = camera.CFrame.Position
	local near: { { part: BasePart, d: number } } = {}
	for i = #canopies, 1, -1 do
		if not canopies[i].Parent then
			table.remove(canopies, i) -- streamed out
		end
	end
	for _, part in canopies do
		if part.Parent then
			local d = (part.Position - from).Magnitude
			if d <= FX.LeafRange then
				table.insert(near, { part = part, d = d })
			end
		end
	end
	table.sort(near, function(a, b)
		return a.d < b.d
	end)
	for i = 1, #leafPool do
		local att = leafPool[i]
		local pick = near[i]
		if pick and att.Parent ~= pick.part then
			if not pcall(function()
				att.Parent = pick.part
			end) then
				-- Destroyed with a canopy that streamed out: make a fresh emitter.
				local fresh = clone("LeafFall")
				if not fresh then
					return
				end
				fresh.Name = att.Name
				fresh.Parent = pick.part
				leafPool[i] = fresh
				att = fresh
			end
		end
		pcall(setLooping, att, pick ~= nil)
	end
end

local function startLeaves()
	for i = 1, FX.LeafEmitters do
		local att = clone("LeafFall")
		if not att then
			return
		end
		att.Name = "HubFx_LeafFall" .. i
		setLooping(att, false)
		table.insert(leafPool, att)
	end
	task.spawn(function()
		while true do
			local ok, err = pcall(swapLeaves)
			if not ok then
				warnOnce("LeafFall swap: " .. tostring(err))
			end
			task.wait(FX.LeafSwapSeconds)
		end
	end)
	player:GetAttributeChangedSignal("Mode"):Connect(swapLeaves)
end

-- ─── Statues ───────────────────────────────────────────────────────────────

local function watchStatue(slot: Instance)
	if not slot:IsA("BasePart") then
		return
	end
	local att = clone("StatueDust")
	if not att then
		return
	end
	att.Name = "HubFx_StatueDust"
	setLooping(att, false)
	att.Parent = slot
	slot:GetAttributeChangedSignal("StatueChanged"):Connect(function()
		local camera = workspace.CurrentCamera
		if camera and (camera.CFrame.Position - slot.Position).Magnitude <= FX.StatueDustRange then
			burst(att)
		end
	end)
end

function HubFx.Init()
	local assets = ReplicatedStorage:WaitForChild("Assets", HUB.MapWaitSeconds)
	templates = assets and assets:WaitForChild("Fx", HUB.MapWaitSeconds)
	if not templates then
		warnOnce("ReplicatedStorage.Assets.Fx")
		return
	end
	local m = workspace:WaitForChild("Map", HUB.MapWaitSeconds)
	if not m then
		warnOnce("Workspace.Map")
		return
	end
	m.DescendantAdded:Connect(onMapPart)
	for _, d in m:GetDescendants() do
		onMapPart(d)
	end
	startLeaves()
	for _, slot in CollectionService:GetTagged(STATUE_TAG) do
		watchStatue(slot)
	end
	CollectionService:GetInstanceAddedSignal(STATUE_TAG):Connect(watchStatue)
end

return HubFx
