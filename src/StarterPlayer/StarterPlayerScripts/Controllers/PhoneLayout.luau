--!strict
--[[
	PhoneLayout (client)
	====================
	The part of the phone layout (reports/v1/experience-designer-phone-look.md) that is not a ScreenGui row: name tags.
	While UIKit.IsPhone() this client hides its own Head.NameTag, which sat in the dead centre of a phone's screen, and
	shows everyone else's (players and bots) only within Meta.NameTag.PhoneMaxDistance studs. CosmeticService builds every
	tag on the server and builds it again on a cosmetic change, so a new tag is caught as it lands in its Head. Nothing is
	sent or saved, and the server is not touched. Off a phone every tag gets back the Enabled and MaxDistance it had.
	The ScreenGui rows (Theme.Phone) are MetaUI's and MatchHud's; the touch buttons are Stance's; the statue labels are
	ModeStatues'. All of them follow UIKit.WatchPhone.

	In Studio a BindableFunction Run under this script reaches the live modules for a check, as the probes do:
	  Client chunk: return game.Players.LocalPlayer.PlayerScripts.Controllers.PhoneLayout.Run:Invoke("State")
	  "SetPhone", on          UIKit._SetPhone(on): true runs the phone layout on a PC, false keeps it off, nil lets go
	  "MenuPress"             what MenuButton's click calls
	  "HudPress", path        what a HubHud tile's click calls ("LeftGrid.ClassesButton")
	  "State"                 IsPhone, the name tags, ModeStatues.Debug(), Stance.Debug() and MetaUI's tray, as JSON

	API: Init(), Debug().
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local TAG = Config.Meta.NameTag
local TAG_NAME = "NameTag"
local HEAD_NAME = "Head"
local BOT_FOLDER = "VoxelBots" -- BotService's Workspace folder of bot characters
local BOT_FOLDER_WAIT_SECONDS = TAG.BotFolderWaitSeconds

type Kept = { Enabled: boolean, MaxDistance: number }

local PhoneLayout = {}

local initialized = false
local phone = false
local kept: { [BillboardGui]: Kept } = {}
local heads: { [Instance]: { RBXScriptConnection } } = {}
-- The tag each watched Head shows. When the server destroys a character, this client takes the tag out of the Head
-- before the Head's AncestryChanged, and no ChildRemoved fires, so the Head alone cannot say which tag to forget.
local headTags: { [Instance]: BillboardGui } = {}
local characters: { [Instance]: { RBXScriptConnection } } = {}

local function isOwn(tag: BillboardGui): boolean
	local character = player.Character
	return character ~= nil and tag:IsDescendantOf(character)
end

-- One tag as the layout says now. The first phone change keeps what it had; leaving the phone gives that back. A kept
-- entry ends with its Head's watch (ChildRemoved, unwatchHead), so no tag holds a connection of its own.
local function styleTag(tag: BillboardGui)
	if not phone then
		local was = kept[tag]
		if was then
			kept[tag] = nil
			tag.Enabled = was.Enabled
			tag.MaxDistance = was.MaxDistance
		end
		return
	end
	if not kept[tag] then
		kept[tag] = { Enabled = tag.Enabled, MaxDistance = tag.MaxDistance }
	end
	if isOwn(tag) then
		tag.Enabled = false
	else
		tag.MaxDistance = TAG.PhoneMaxDistance
	end
end

local function tagOf(head: Instance): BillboardGui?
	local tag = head:FindFirstChild(TAG_NAME)
	return if tag and tag:IsA("BillboardGui") then tag else nil
end

-- A tag gets back the values it had before the phone layout, and is forgotten.
local function releaseTag(tag: BillboardGui)
	local was = kept[tag]
	if was then
		kept[tag] = nil
		tag.Enabled = was.Enabled
		tag.MaxDistance = was.MaxDistance
	end
end

-- A Head's tag as the layout says now. A new tag in the same Head (the server rebuilt it) replaces the one before.
local function styleHeadTag(head: Instance, tag: BillboardGui)
	local before = headTags[head]
	if before and before ~= tag then
		kept[before] = nil
	end
	headTags[head] = tag
	styleTag(tag)
end

local function unwatchHead(head: Instance)
	local connections = heads[head]
	if connections then
		heads[head] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
	end
	-- A respawn parents the old character away rather than destroying it, so its tag never fires Destroying. It gets
	-- its own values back here: a phone session keeps no entry per death, and a Head that comes back is styled afresh.
	local tag = headTags[head] or tagOf(head)
	headTags[head] = nil
	if tag then
		releaseTag(tag)
	end
end

-- A Head's tag now, and any tag the server puts there later. It stops when the Head leaves the world.
local function watchHead(head: Instance)
	if heads[head] then
		return
	end
	heads[head] = {
		head.ChildAdded:Connect(function(child)
			if child.Name == TAG_NAME and child:IsA("BillboardGui") then
				styleHeadTag(head, child)
			end
		end),
		head.ChildRemoved:Connect(function(child)
			if child:IsA("BillboardGui") then
				kept[child] = nil -- the server rebuilt the tag: the old one is gone
				if headTags[head] == child then
					headTags[head] = nil
				end
			end
		end),
		head.AncestryChanged:Connect(function()
			if not head:IsDescendantOf(workspace) then
				unwatchHead(head)
			end
		end),
	}
	local tag = tagOf(head)
	if tag then
		styleHeadTag(head, tag)
	end
end

local function unwatchCharacter(character: Instance)
	local connections = characters[character]
	if connections then
		characters[character] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end

-- A character's Head, now or when it arrives (streaming, or a rig still being built). The watch ends when the character
-- is removed: a respawn parents it to nil, and a bot is destroyed.
local function watchCharacter(character: Instance)
	if characters[character] then
		return
	end
	local head = character:FindFirstChild(HEAD_NAME)
	if head then
		watchHead(head)
	end
	characters[character] = {
		character.ChildAdded:Connect(function(child)
			if child.Name == HEAD_NAME then
				watchHead(child)
			end
		end),
		character.AncestryChanged:Connect(function()
			if character.Parent == nil then
				unwatchCharacter(character)
			elseif character:IsDescendantOf(workspace) then
				local back = character:FindFirstChild(HEAD_NAME)
				if back then
					watchHead(back) -- moved out of the world and back: its Head is watched again (watchHead is idempotent)
				end
			end
		end),
	}
end

local function watchPlayer(other: Player)
	other.CharacterAdded:Connect(watchCharacter)
	if other.Character then
		watchCharacter(other.Character)
	end
end

local function watchBots()
	local folder = workspace:WaitForChild(BOT_FOLDER, BOT_FOLDER_WAIT_SECONDS)
	if not folder then
		return -- no bots on this server: nothing to dress
	end
	folder.ChildAdded:Connect(watchCharacter)
	for _, character in folder:GetChildren() do
		watchCharacter(character)
	end
end

local function setPhone(on: boolean)
	if phone == on then
		return
	end
	phone = on
	for head in heads do
		local tag = tagOf(head)
		if tag then
			styleTag(tag)
		end
	end
	if not on then
		for tag in table.clone(kept) do
			styleTag(tag) -- a tag that left its Head while kept still gets its values back
		end
	end
end

function PhoneLayout.Debug(): { [string]: any }
	local character = player.Character
	local head = character and character:FindFirstChild(HEAD_NAME)
	local own = head and tagOf(head)
	local watched, others, near = 0, 0, 0
	local distances: { [string]: number } = {}
	for watchedHead in heads do
		watched += 1
		local tag = tagOf(watchedHead)
		if tag and not isOwn(tag) then
			others += 1
			if tag.MaxDistance == TAG.PhoneMaxDistance then
				near += 1
			end
			local owner = watchedHead.Parent
			if owner then
				distances[owner.Name] = tag.MaxDistance
			end
		end
	end
	local held = 0
	for _ in kept do
		held += 1
	end
	return {
		phone = phone,
		isPhone = UIKit.IsPhone(),
		own = if own then { enabled = own.Enabled, maxDistance = own.MaxDistance } else nil,
		others = others,
		othersAtPhoneDistance = near,
		otherDistances = distances,
		kept = held,
		heads = watched,
	}
end

-- Studio only: the live modules, for a check.
local function run(command: string, value: any): string
	local out: { [string]: any } = { command = command }
	local metaTest = require(script.Parent:WaitForChild("MetaUI"))._Test()
	if command == "SetPhone" then
		UIKit._SetPhone(if type(value) == "boolean" then value else nil)
		out.isPhone = UIKit.IsPhone()
	elseif command == "MenuPress" then
		metaTest.MenuPress()
		out.tray = metaTest.TrayOpen()
	elseif command == "HudPress" then
		out.pressed = metaTest.HudPress(tostring(value))
		out.tray = metaTest.TrayOpen()
		out.panel = metaTest.OpenName()
	elseif command == "State" then
		out.isPhone = UIKit.IsPhone()
		out.tags = PhoneLayout.Debug()
		out.tray = metaTest.TrayOpen()
		out.panel = metaTest.OpenName()
		local controllers = script.Parent
		local statues = controllers and controllers:FindFirstChild("ModeStatues")
		if statues and statues:IsA("ModuleScript") then
			out.statues = (require(statues) :: any).Debug()
		end
		local stance = controllers and controllers:FindFirstChild("Stance")
		if stance and stance:IsA("ModuleScript") then
			out.stance = (require(stance) :: any).Debug()
		end
	else
		out.error = "unknown command"
	end
	return HttpService:JSONEncode(out)
end

function PhoneLayout.Init()
	if initialized then
		return
	end
	initialized = true
	UIKit.WatchPhone(setPhone)
	Players.PlayerAdded:Connect(watchPlayer)
	for _, other in Players:GetPlayers() do
		watchPlayer(other)
	end
	task.spawn(watchBots)
	if RunService:IsStudio() and not script:FindFirstChild("Run") then
		local call = Instance.new("BindableFunction")
		call.Name = "Run"
		call.OnInvoke = run
		call.Parent = script
	end
end

return PhoneLayout
