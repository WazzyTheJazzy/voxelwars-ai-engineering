--!strict
--[[
	Net
	===
	All RemoteEvents in one place, named Domain_Action. The server creates them
	at startup; the client waits for them.

	Client -> Server
	  Block_Action          (action: "Place"|"BreakStart"|"Break", key: string, normal: Vector3?)
	  Inventory_SelectSlot  (slot: number)
	  Combat_Attack         (target: Player | bot character Model)
	  Combat_Shoot          (direction: Vector3)
	  Combat_UseItem        ()                       -- eat the held food
	  Combat_BowDraw        (drawing: boolean)       -- only with Theme.Polish.Enabled; there, Combat_Shoot means let go
	  Shop_Purchase         (entryId: string)
	  Queue_Request         (action: "Join"|"Leave"|"LeaveMatch"|"Refresh", modeId: string?)
	  Profile_Ready         ()                       -- asks for a Profile_Sync
	  Class_Unlock          (classId: string)
	  Class_Equip           (classId: string)
	  Upgrade_Buy           (upgradeId: string)
	  Locker_Equip          (slot: string, cosmeticId: string | false)
	  Crate_Open            (crateId: string)
	  Store_Buy             (offerId: string)
	  Store_PromptProduct   (packKey: string)        -- prompts only; grants in ProcessReceipt
	  Store_PromptPass      (key: string)            -- prompts only; ownership comes from Roblox
	  Index_Claim           (pageId: string, tier: number)
	  Index_MarkSeen        (pageId: string)
	  ClassKit_Buy          (kitKey: string)         -- a Class Kit for Gems; the server validates and grants
  Move_Stance           (stance: string)         -- "Walk"|"Sprint"|"Crouch"; only with Theme.Polish.Enabled
	  Training_Enter        ()                       -- the gate's prompt; only with Theme.Polish.Enabled, as are these
	  Training_Give         (itemId: string)
	  Training_SetClass     (classId: string)
	  Training_ResetDummies ()
	  Training_SetAttacker  (on: boolean)

	Server -> Client
	  Inventory_Sync        (slots, selected)
	  Hud_Scoreboard        (title, lines)
	  Hud_Title             (text, subtitle, color, duration)
	  Hud_Notice            (text, kind?, mine?)     -- message; kind "Kill" or "FinalKill" = kill feed, "Bed" = bed line
	  Combat_Knockback      (velocity: Vector3, hold: true?) -- hold (Release 3 Wave 1, Config.Gameplay.Knockback): true is
	                        the server asking for a held push, which the client's Shared.KnockbackHold carries until he
	                        lands. With no second argument (the switch off, or _Break("Knockback")) the client sets the
	                        velocity as it always did. CombatService decides it: for a melee hit, and through
	                        CombatService.Knockback for a TNT blast (Release 3 Wave 3, Config.Explosives)
	  Lobby_Snapshot        (info table: modes, player counts, your queue)
	  Shop_Toggle           (open: boolean, catalog)
	  Profile_Sync          (view table)
	  Meta_Result           (kind: string, data table)
	  Training_Stats        (total: number, dps: number, seconds: number) -- the arena's owner only
	  Combat_ArrowShot      (id: number, shooter: Model, origin: Vector3, velocity: Vector3) -- only with Theme.Polish.Enabled, as are these
	  Combat_ArrowHit       (id: number, position: Vector3, stuck: boolean, how: string)
	  Combat_ArrowsClear    ()
	  Combat_Hit            (victim: Model, kind: string, armoured: boolean, attacker: Model?) -- a melee hit that landed; attacker is the recipient's own character, or nil; only with Theme.Polish.Enabled
	                        (victim, kind, armoured, attacker, crit: true) on a critical hit (Release 3 Wave 1,
	                        Config.Gameplay.Crit): AudioEvents adds the fifth argument only when the "Damage" event's
	                        crit is true (the fourth is still the recipient's own character or nil), and any other hit
	                        sends the same four as before
	  Block_Changed         (kind: string, position: Vector3, blockId: string, actor: Model?) -- "Place"|"Break" by a player or bot; only with Theme.Polish.Enabled
	  KillFx_Play           (index: number, spot: Vector3)   -- a kill effect at a server-made ground spot (Shared.CosFx index); only with Theme.KitArt.Enabled
	  WinFx_Play            (index: number, character: Model) -- a winner's win effect; only with Theme.KitArt.Enabled, as is KillFx_Play
	                        The server only fires these two: nothing connects OnServerEvent, so a client's FireServer reaches nothing.
]]

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(script.Parent:WaitForChild("Theme"))

local NAMES = {
	"Block_Action",
	"Inventory_SelectSlot",
	"Combat_Attack",
	"Combat_Shoot",
	"Combat_UseItem",
	"Shop_Purchase",
	"Queue_Request",
	"Inventory_Sync",
	"Hud_Scoreboard",
	"Hud_Title",
	"Hud_Notice",
	"Combat_Knockback",
	"Lobby_Snapshot",
	"Shop_Toggle",
	"Profile_Ready",
	"Class_Unlock",
	"Class_Equip",
	"Upgrade_Buy",
	"Locker_Equip",
	"Crate_Open",
	"Store_Buy",
	"Store_PromptProduct",
	"Store_PromptPass",
	"Index_Claim",
	"Index_MarkSeen",
	"ClassKit_Buy",
	"Profile_Sync",
	"Meta_Result",
}
if Theme.Polish.Enabled then
	table.insert(NAMES, "Move_Stance")
	for _, name in
		{
			"Combat_BowDraw",
			"Combat_ArrowShot",
			"Combat_ArrowHit",
			"Combat_ArrowsClear",
			"Combat_Hit",
			"Block_Changed",
		}
	do
		table.insert(NAMES, name)
	end
	for _, name in
		{
			"Training_Enter",
			"Training_Give",
			"Training_SetClass",
			"Training_ResetDummies",
			"Training_SetAttacker",
			"Training_Stats",
		}
	do
		table.insert(NAMES, name)
	end
end
-- Slice 11's effects (roblox-architect-slice11-vfx.md decisions 5 and 6): server to client only, Studio until K3b.
if Theme.KitArt.Enabled then
	table.insert(NAMES, "KillFx_Play")
	table.insert(NAMES, "WinFx_Play")
end

local Net = {}

local folder: Instance

if RunService:IsServer() then
	local existing = ReplicatedStorage:FindFirstChild("Remotes")
	if existing then
		existing:Destroy()
	end
	local created = Instance.new("Folder")
	created.Name = "Remotes"
	for _, name in NAMES do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = created
	end
	created.Parent = ReplicatedStorage
	folder = created
else
	folder = ReplicatedStorage:WaitForChild("Remotes")
end

function Net.Get(name: string): RemoteEvent
	local remote = folder:WaitForChild(name, 10)
	assert(remote and remote:IsA("RemoteEvent"), "Unknown remote " .. name)
	return remote
end

return Net
