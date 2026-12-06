--!strict
--[[
	KnockbackHold
	=============
	A melee push that carries (Release 3 Wave 1, Config.Gameplay.Knockback; scratchpad r3w1/contract.md 2.2). A Humanoid
	brakes its own horizontal speed at once, so a velocity set by itself moves a body about a stud. Apply sets the push,
	then holds its horizontal with one plane-mode LinearVelocity until the body lands, the held speed falling to
	AirKeepPerSecond of itself each second. The vertical is left to gravity.

	  Apply(root, kb, rows?)  new velocity = old x KeepOld + kb, rising no faster than kb itself; then the hold.
	                          rows defaults to Config.Gameplay.Knockback, read at the call.
	  Clear(root)             ends the hold now; safe when there is none.
	  Held(root)              true while a hold exists.

	The hold is root.KnockbackHold (a LinearVelocity) on root.KnockbackHoldAttachment, at most one of each per root. It
	ends at the first of: a landing after MinHoldSeconds, MaxHoldSeconds, the Humanoid's Died, the root's Destroying,
	or Clear. With no Humanoid it lasts MaxHoldSeconds. A new Apply replaces it.

	A landing is the Humanoid's FloorMaterial reading a floor again after it has read Air since the push, with the root
	back down within LANDING_RISE_STUDS of its height at the push. FloorMaterial goes on reading the floor through the
	first frames of the rise (C170 on 2026-11-23: every hold ended at MinHoldSeconds, 2.5 studs of travel), so a floor
	reading before the body has been seen in the air, or high above where it was pushed from, is not a landing. Every
	hold, a push into a wall included, ends by MaxHoldSeconds; a body that never reads Air (a push along the floor) or
	never comes back down (a push onto something higher) ends there.

	Users: CombatService for bots (their roots are the server's) and Interact for this client's own character. Nothing
	here runs or connects at require time.
]]

local RunService = game:GetService("RunService")

local Config = require(script.Parent:WaitForChild("Config"))

type Rows = Config.KnockbackRows

type Hold = {
	Velocity: LinearVelocity,
	Attachment: Attachment,
	Connections: { RBXScriptConnection },
}

local HOLD_NAME = "KnockbackHold"
local ATTACHMENT_NAME = "KnockbackHoldAttachment"
-- Studs over its height at the push that a root may stand and still count as back down for a landing: room for a
-- landed root that settles a little higher than it stood, and about one frame of a fall at the push's own speed.
local LANDING_RISE_STUDS = 0.5

local KnockbackHold = {}

-- Emptied as each hold ends, and every hold ends by MaxHoldSeconds, so nothing here grows per root.
local holds: { [BasePart]: Hold } = {}

function KnockbackHold.Clear(root: BasePart)
	local hold = holds[root]
	if not hold then
		return
	end
	holds[root] = nil
	for _, connection in hold.Connections do
		connection:Disconnect()
	end
	hold.Velocity:Destroy()
	hold.Attachment:Destroy()
end

function KnockbackHold.Held(root: BasePart): boolean
	return holds[root] ~= nil
end

function KnockbackHold.Apply(root: BasePart, kb: Vector3, rows: Rows?)
	local size = kb.Magnitude
	if size ~= size or size == math.huge then
		return
	end
	local r: Rows = rows or Config.Gameplay.Knockback
	KnockbackHold.Clear(root)

	local old = root.AssemblyLinearVelocity
	local keep = r.KeepOld
	local x = old.X * keep + kb.X
	local z = old.Z * keep + kb.Z
	root.AssemblyLinearVelocity = Vector3.new(x, math.min(old.Y * keep + kb.Y, kb.Y), z)

	local parent = root.Parent
	local humanoid = if parent then parent:FindFirstChildOfClass("Humanoid") else nil
	if humanoid and humanoid.Health <= 0 then
		return -- a body that has died already keeps the push but no hold, as Died would end it
	end

	local attachment = Instance.new("Attachment")
	attachment.Name = ATTACHMENT_NAME
	attachment.Parent = root

	local velocity = Instance.new("LinearVelocity")
	velocity.Name = HOLD_NAME
	velocity.Attachment0 = attachment
	velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	velocity.PrimaryTangentAxis = Vector3.xAxis
	velocity.SecondaryTangentAxis = Vector3.zAxis
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	velocity.MaxForce = r.MaxForce
	velocity.PlaneVelocity = Vector2.new(x, z)
	velocity.Parent = root

	local hold: Hold = { Velocity = velocity, Attachment = attachment, Connections = {} }
	holds[root] = hold

	local function finish()
		if holds[root] == hold then
			KnockbackHold.Clear(root)
		end
	end

	-- The landing rule (header): a floor reading counts only once Air has been read since the push, MinHoldSeconds
	-- have passed and the root is back down near pushedFromY.
	local pushedFromY = root.Position.Y
	local elapsed = 0
	local leftFloor = false
	table.insert(
		hold.Connections,
		RunService.Heartbeat:Connect(function(dt: number)
			elapsed += dt
			local landed = false
			if humanoid then
				if humanoid.FloorMaterial == Enum.Material.Air then
					leftFloor = true
				else
					landed = leftFloor
						and elapsed >= r.MinHoldSeconds
						and root.Position.Y <= pushedFromY + LANDING_RISE_STUDS
				end
			end
			if landed or elapsed >= r.MaxHoldSeconds then
				finish()
				return
			end
			velocity.PlaneVelocity *= r.AirKeepPerSecond ^ dt
		end)
	)
	if humanoid then
		table.insert(hold.Connections, humanoid.Died:Connect(finish))
	end
	table.insert(hold.Connections, root.Destroying:Connect(finish))
end

return KnockbackHold
