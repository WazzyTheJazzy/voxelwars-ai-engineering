--!strict
--[[
	AudioCombat (client)
	====================
	Swings, hits, the bow, arrows and eating. Required only with Theme.Polish.Enabled. Sounds only: the server decides every
	hit, and nothing here sends anything.

	Own actions come from Interact the moment they happen and play 2D; the server's cue for this client's own character is
	ignored, so nothing plays twice. Everyone else's come from the cues every client already gets (AnimationPlayer.OnCue),
	BowDrawing and Combat_ArrowHit, and play 3D.

	Combat_Hit is the one thing a client cannot work out: who was hit with what. It carries one melee hit that landed, once.
	Its attacker is this client's own character or nil, since who landed anyone else's hit is not sent. Those count their Gap
	by the victim.
	The old Hit row plays only for a hub training dummy's local pop, which never reaches the server, so a hit never plays twice.
	A critical hit (Combat_Hit's fifth argument, true; Release 3 Wave 1) layers Combat.CritRow over the hit row, never in
	its place, and only while Config.Gameplay's crits are on. CritRow is not one of HitRows.

	API: Init(interact, hotbar, animationPlayer, characters), Debug().
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local AudioMix = require(script.Parent:WaitForChild("AudioMix"))

local player = Players.LocalPlayer
local AUDIO = Config.Audio :: { [string]: any }
local COMBAT = AUDIO.Combat
local GAMEPLAY = Config.Gameplay -- the table itself, read at each hit
local DRAW_ATTRIBUTE = Config.Combat.Bow.DrawAttribute
local HELD_NAME = "HeldItem"
local HELD_ATTRIBUTE = "Item"
local DRAW_ROW = "BowDraw"
local RELEASE_ROW = "BowRelease"
local EAT_ROW = "Eat"

local AudioCombat = {}

local initialized = false
local ownDraw: AudioMix.Handle? = nil
local ownDrawing = false
local otherDraws: { [Model]: AudioMix.Handle } = {}
local nextBowPoll = 0
local hits = 0

local function rootOf(model: Instance?): BasePart?
	local root = model and model:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function swingRow(itemId: unknown): string
	local item = if type(itemId) == "string" then (Items :: any)[itemId] else nil
	local kind = if type(item) == "table" then item.Kind else nil
	return COMBAT.SwingRows[kind] or COMBAT.SwingDefault
end

local function onLocalAction(clipId: string, hotbar: any)
	local character = player.Character
	if clipId == "Swing" then
		AudioMix.Play(swingRow(hotbar.GetSelected()), { Source = character, Self = true })
	elseif clipId == "BowRelease" then
		AudioMix.Stop(ownDraw)
		ownDraw = nil
		AudioMix.Play(RELEASE_ROW, { Source = character, Self = true })
	elseif clipId == "Eat" then
		-- The server refuses a full stomach, and a refused bite makes no sound.
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health < humanoid.MaxHealth then
			AudioMix.Play(EAT_ROW, { Source = character, Self = true })
		end
	end
end

-- Another character's cue. This client's own is already sounding.
local function onCue(model: Model, clipId: string)
	if model == player.Character then
		return
	end
	local root = rootOf(model)
	if not root then
		return
	end
	if clipId == "Swing" then
		local held = model:FindFirstChild(HELD_NAME)
		local itemId = if held then held:GetAttribute(HELD_ATTRIBUTE) else nil
		AudioMix.Play(swingRow(itemId), { Source = model, Position = root.Position })
	elseif clipId == "BowRelease" then
		AudioMix.Stop(otherDraws[model])
		otherDraws[model] = nil
		AudioMix.Play(RELEASE_ROW, { Source = model, Position = root.Position })
	elseif clipId == "Eat" then
		AudioMix.Play(EAT_ROW, { Source = model, Position = root.Position })
	end
end

local function onHit(
	victim: unknown,
	kind: unknown,
	armoured: unknown,
	attacker: unknown,
	crit: unknown
)
	if typeof(victim) ~= "Instance" or type(kind) ~= "string" then
		return
	end
	local key = COMBAT.HitRows[kind]
	local root = rootOf(victim)
	if not key or not root then
		return
	end
	hits += 1
	local character = player.Character
	local source: any = if typeof(attacker) == "Instance" then attacker else victim
	local own = victim == character or (attacker ~= nil and attacker == character)
	local options = { Source = source, Position = root.Position, Self = own }
	AudioMix.Play(key, options)
	if armoured == true then
		AudioMix.Play(COMBAT.HitArmour, options)
	end
	local critRow = COMBAT.CritRow -- exists only when Config loaded with crits on
	if crit == true and GAMEPLAY.Enabled and GAMEPLAY.Crit.Enabled and critRow ~= nil then
		AudioMix.Play(critRow, options)
	end
	if AudioMix.Broken("HitDoubles") then
		AudioMix.Play(COMBAT.DummyPop)
	end
end

local function onArrowHit(_id: unknown, position: unknown, _stuck: unknown, how: unknown)
	local key = if type(how) == "string" then COMBAT.ArrowRows[how] else nil
	if key and typeof(position) == "Vector3" then
		AudioMix.Play(key, { Position = position })
	end
end

local function stepOwnDraw(interact: any)
	local drawing = interact.IsDrawing()
	if drawing and not ownDrawing then
		ownDraw = AudioMix.Play(DRAW_ROW, { Source = player.Character, Self = true })
	elseif ownDrawing and not drawing then
		if not AudioMix.Broken("DrawKeeps") then
			AudioMix.Stop(ownDraw)
		end
		ownDraw = nil
	end
	ownDrawing = drawing
end

local function stepOtherDraws(characters: any, now: number)
	if now < nextBowPoll then
		return
	end
	nextBowPoll = now + COMBAT.BowPollSeconds
	for model, t in characters.List() do
		if model ~= player.Character then
			local drawing = model:GetAttribute(DRAW_ATTRIBUTE) == true
			local handle = otherDraws[model]
			local root = t.Root
			if drawing and not handle and root then
				local started =
					AudioMix.Play(DRAW_ROW, { Source = model, Position = root.Position })
				if started then
					otherDraws[model] = started
				end
			elseif handle and not drawing then
				AudioMix.Stop(handle)
				otherDraws[model] = nil
			end
		end
	end
	for model, handle in otherDraws do
		if not model.Parent then
			AudioMix.Stop(handle)
			otherDraws[model] = nil
		end
	end
end

function AudioCombat.Init(interact: any, hotbar: any, animationPlayer: any, characters: any)
	if initialized then
		return
	end
	initialized = true
	interact.OnLocalAction(function(clipId: string)
		onLocalAction(clipId, hotbar)
	end)
	interact.OnDummyPop(function()
		AudioMix.Play(COMBAT.DummyPop)
	end)
	animationPlayer.OnCue(onCue)
	Net.Get("Combat_Hit").OnClientEvent:Connect(onHit)
	Net.Get("Combat_ArrowHit").OnClientEvent:Connect(onArrowHit)
	RunService.Heartbeat:Connect(AudioMix.Timed("Combat", function()
		stepOwnDraw(interact)
		stepOtherDraws(characters, os.clock())
	end))
end

function AudioCombat.Debug(): { [string]: any }
	local others = 0
	for _ in otherDraws do
		others += 1
	end
	return { hits = hits, ownDrawing = ownDrawing, otherDraws = others }
end

return AudioCombat
