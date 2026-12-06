--!strict
--[[
	CombatService
	=============
	Server-validated melee, hitscan guns, eating, and kill credit, for players
	(through the remotes) and bots (direct calls) under the same rules.
	With Theme.Polish.Enabled a gun is the bow: BowService holds the draw and the arrow, and Shoot means let go.
	Attack, Shoot and UseItem return (ok, reason); reasons are fixed strings for
	server callers and are never sent to a client.

	Mode hooks (all optional):
	  mode.CanDamage(match, attacker, victim) -> boolean   (default: not same team)
	  mode.MeleeDamage(match, attacker, victim, itemId?) -> number?
	  mode.OnShot(match, shooter, victim)                   (guns; default 100 damage)
	  mode.NoKnockback                                      boolean

	Release 3 Wave 1 (Config.Gameplay; scratchpad r3w1/contract.md 2.4). Off, every line below is the build before it.
	  Knockback  the push is Gameplay.Knockback's, plus SprintBonus when the attacker's Stance attribute is Sprint,
	             and it is held until the victim lands (Shared.KnockbackHold): here for a bot, and for a player by its
	             own client, told so by Combat_Knockback's second argument (true). The sprint then ends
	             (StanceService.EndSprint), and a victim ignores melee for Gameplay.HitImmunity, not HitInvulnerability.
	  Crit       a melee hit by an attacker the air probe calls falling deals Crit.Multiplier times its damage, and its
	             "Damage" event carries crit = true. SetAirProbe(fn) is FallService's, so nothing here requires it.
	  _Break("Knockback" | "Crit", on)  Studio's controls: on, that feature is the build before it.

	Release 3 Wave 3 (Config.Explosives; scratchpad r3w2/contract.md 3.3). ExplosionService's two exports. Nothing in
	this file calls them, so every path above is Wave 1's; with Explosives off nothing calls them at all.
	  CanDamage(attacker, victim)          may a blast by attacker hurt victim? The victim alive in a Playing match
	                                       the attacker is in (alive or not), then the melee rule: never himself, the
	                                       mode's CanDamage hook (a grace, a cage), else not the same team.
	  Knockback(victim, velocity, opts?)   a push a melee hit would give: held unless the Knockback predicate is off
	                                       or _Break("Knockback") is on (opts.held decides instead), then the
	                                       "Knockback" event with opts.attacker, which may be nil. The caller checks
	                                       Mode.NoKnockback.
	  A blast's damage is Damage(victim, amount, placer, ...), so lastHits and GetKiller credit the placer.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local KnockbackHold = require(Shared:WaitForChild("KnockbackHold"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))
local RateLimiter = require(script.Parent.Parent:WaitForChild("RateLimiter"))
local MatchEvents = require(script.Parent:WaitForChild("MatchEvents"))

type Participant = Participant.Participant

local MAX_ARMOR = 0.8 -- armor never blocks more than 80% of a hit
local SHOT_RANGE = Config.Combat.ShotRange
local MIN_AIM_LENGTH = 0.5
local BOW_PATH = Theme.Polish.Enabled
local BOW_DRAW_REMOTE = "Combat_BowDraw"
local SHOOT_REMOTE = "Combat_Shoot"
local GAMEPLAY = Config.Gameplay -- the table itself, so each hit reads its rows as they are now (tKnockSweep)
local STANCE_ATTRIBUTE = Config.Stance.Attribute
local SPRINT_STANCE = "Sprint" -- StanceService's name for a sprint
local STANCE_SERVICE = "StanceService"

type Hooks = {
	GetMatch: (Participant) -> any,
	GetSelected: (Participant) -> string?,
	Take: (Participant, string, number?) -> boolean,
}

-- CombatService.Knockback's options (Release 3 Wave 3): held overrides the Knockback predicate, attacker goes in the
-- "Knockback" event.
export type KnockbackOptions = { held: boolean?, attacker: Participant? }

local CombatService = {}

local hooks: Hooks? = nil
local lastHits: { [any]: { By: Participant, At: number } } = {}
local invulnerableUntil: { [any]: number } = {}
local attackLog: { [any]: number } = {}
local lastShot: { [any]: number } = {}
local lastEat: { [any]: number } = {}
local bowService: any = nil -- only with BOW_PATH
local stanceService: any = nil -- found at the first sprint hit, only with Theme.Polish.Enabled
local airProbe: ((Participant) -> boolean)? = nil -- FallService.Falling, through SetAirProbe
local broken: { [string]: boolean } = {}

local knockbackRemote = Net.Get("Combat_Knockback")

local function fireAction(actor: Participant, action: string, result: string, target: any?)
	MatchEvents.Fire("Action", { actor = actor, action = action, target = target, result = result })
end

local function sameMatchPlaying(h: Hooks, a: Participant, b: Participant): any
	local match = h.GetMatch(a)
	if not match or match.State ~= "Playing" or h.GetMatch(b) ~= match then
		return nil
	end
	if not match:IsAlive(a) or not match:IsAlive(b) then
		return nil
	end
	return match
end

local function canDamage(match: any, attacker: Participant, victim: Participant): boolean
	if attacker == victim then
		return false
	end
	if match.Mode.CanDamage then
		return match.Mode.CanDamage(match, attacker, victim)
	end
	local ta, tv = match:GetTeamName(attacker), match:GetTeamName(victim)
	return ta == nil or ta ~= tv
end

-- True when arena blocks do not fully separate the two characters.
local function hasClearSwing(match: any, attacker: Participant, victim: Participant): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { match.Arena.BlockFolder }
	local ca, cv = Participant.Character(attacker), Participant.Character(victim)
	for _, partName in { "Head", "HumanoidRootPart" } do
		local a = ca and ca:FindFirstChild(partName)
		local b = cv and cv:FindFirstChild(partName)
		if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
			if not workspace:Raycast(a.Position, b.Position - a.Position, params) then
				return true
			end
		end
	end
	return false
end

-- Applies damage with armor reduction and records kill credit. With no attacker (a fall) the last hitter keeps it.
-- crit is only ever true from a critical melee hit (Config.Gameplay.Crit); the "Damage" event carries it then alone.
function CombatService.Damage(
	victim: Participant,
	amount: number,
	attacker: Participant?,
	ignoreArmor: boolean?,
	source: string?,
	itemId: string?,
	crit: boolean?
)
	local humanoid = Participant.Humanoid(victim)
	if not humanoid or amount <= 0 then
		return
	end
	local dealt = amount
	if not ignoreArmor then
		local armor = Participant.GetAttribute(victim, "Armor")
		if typeof(armor) == "number" then
			dealt *= 1 - math.clamp(armor, 0, MAX_ARMOR)
		end
	end
	if attacker and attacker ~= victim then
		lastHits[victim] = { By = attacker, At = os.clock() }
	end
	humanoid:TakeDamage(dealt)
	MatchEvents.Fire("Damage", {
		victim = victim,
		attacker = attacker,
		dealt = dealt,
		source = source or "other",
		itemId = itemId,
		crit = if crit == true then true else nil, -- nil adds no key: the payload is the build before it
	})
end

-- Who should get the kill for this death (recent hit within the window)?
function CombatService.GetKiller(victim: Participant): Participant?
	local hit = lastHits[victim]
	lastHits[victim] = nil
	if hit and os.clock() - hit.At <= Config.KillCreditWindow and Participant.IsPresent(hit.By) then
		return hit.By
	end
	return nil
end

function CombatService.ClearCredit(victim: Participant)
	lastHits[victim] = nil
end

-- Config.Gameplay.Crit's probe: is this participant falling? FallService.Init registers FallService.Falling, so this
-- module never requires FallService. nil clears it, and with none no hit is a crit.
function CombatService.SetAirProbe(fn: ((Participant) -> boolean)?)
	airProbe = fn
end

local function knockback(victim: Participant, velocity: Vector3)
	if Participant.IsBot(victim) then
		-- Bots are server-owned: the server applies the same vector a client would.
		local root = Participant.Root(victim)
		if root then
			root.AssemblyLinearVelocity = velocity
		end
	else
		Participant.FireClient(knockbackRemote, victim, velocity)
	end
end

-- Config.Gameplay.Knockback: the same push, held until the victim lands. A bot's hold is the server's; a player's is
-- its own client's (Interact), which the second argument asks for.
local function heldKnockback(victim: Participant, velocity: Vector3)
	if Participant.IsBot(victim) then
		local root = Participant.Root(victim)
		if root then
			KnockbackHold.Apply(root, velocity)
		end
	else
		Participant.FireClient(knockbackRemote, victim, velocity, true)
	end
end

-- Release 3 Wave 3 (Config.Explosives): may `attacker`'s blast hurt `victim`? The victim alive in a Playing match
-- that the attacker is in, alive or not (a placer who died during the fuse still counts, one who left does not), then
-- canDamage, a swing's own rule. No rate, reach, line of sight or hit immunity: those are a swing's alone.
function CombatService.CanDamage(attacker: Participant, victim: Participant): boolean
	local h = hooks
	if not h then
		return false
	end
	local match = h.GetMatch(victim)
	if not match or match.State ~= "Playing" or not match:IsAlive(victim) then
		return false
	end
	if h.GetMatch(attacker) ~= match then
		return false
	end
	return canDamage(match, attacker, victim) == true
end

-- Release 3 Wave 3 (Config.Explosives): a push the server decided elsewhere (a blast), given as a melee hit gives
-- it. Read at each call: held is the Knockback predicate unless opts.held says, so Wave 1's hold (KnockbackHold for
-- a bot, Combat_Knockback's second argument for a player) or the plain push. A non-finite velocity is no push.
function CombatService.Knockback(victim: Participant, velocity: Vector3, opts: KnockbackOptions?)
	local length = velocity.Magnitude
	if length ~= length or length == math.huge then
		return
	end
	local held = if opts and opts.held ~= nil
		then opts.held
		else GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled and not broken.Knockback
	if held then
		heldKnockback(victim, velocity)
	else
		knockback(victim, velocity)
	end
	local attacker = if opts then opts.attacker else nil
	MatchEvents.Fire("Knockback", { victim = victim, attacker = attacker })
end

-- The attacker's stance as StanceService last wrote it. A bot's character never has the attribute.
local function isSprinting(attacker: Participant): boolean
	local character = Participant.Character(attacker)
	return character ~= nil and character:GetAttribute(STANCE_ATTRIBUTE) == SPRINT_STANCE
end

-- Ends the attacker's sprint after a sprint hit landed. StanceService exists only with Theme.Polish.Enabled, and it is
-- found here at the first call, never at require time; a missing module means no sprint to end.
local function endSprint(attacker: Participant)
	if not Theme.Polish.Enabled then
		return
	end
	if not stanceService then
		local module = script.Parent:FindFirstChild(STANCE_SERVICE)
		if not module or not module:IsA("ModuleScript") then
			return
		end
		stanceService = require(module) :: any
	end
	stanceService.EndSprint(attacker)
end

-- Config.Gameplay.Crit: is the attacker falling, as the air probe (FallService.Falling) sees it? An error is no crit.
local function isCrit(attacker: Participant): boolean
	local probe = airProbe
	if not (GAMEPLAY.Enabled and GAMEPLAY.Crit.Enabled) or broken.Crit or not probe then
		return false
	end
	local ok, falling = pcall(probe, attacker)
	return ok and falling == true
end

local function attack(h: Hooks, attacker: Participant, victim: Participant): (boolean, string)
	local now = os.clock()
	if now - (attackLog[attacker] or 0) < 1 / Config.MaxAttacksPerSecond then
		return false, "rate"
	end
	attackLog[attacker] = now

	local match = sameMatchPlaying(h, attacker, victim)
	if not match then
		return false, "state"
	end
	if not canDamage(match, attacker, victim) then
		return false, "rule"
	end
	local ra, rv = Participant.Root(attacker), Participant.Root(victim)
	if
		not ra
		or not rv
		or (ra.Position - rv.Position).Magnitude > Config.AttackReach + Config.Combat.ReachSlack
	then
		return false, "reach"
	end
	if not hasClearSwing(match, attacker, victim) then
		return false, "los"
	end
	if now < (invulnerableUntil[victim] or 0) then
		return false, "invulnerable"
	end

	local itemId = h.GetSelected(attacker)
	local damage: number?
	if match.Mode.MeleeDamage then
		damage = match.Mode.MeleeDamage(match, attacker, victim, itemId)
	else
		local item = if itemId then Items[itemId] else nil
		damage = if item and item.Damage then item.Damage else Config.FistDamage
	end
	if not damage or damage <= 0 then
		return false, "nodamage"
	end

	-- Read at each hit, so a one-row write or Studio's control turns the feature off at once.
	local kbOn = GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled and not broken.Knockback
	invulnerableUntil[victim] = now
		+ (if kbOn then GAMEPLAY.HitImmunity else Config.HitInvulnerability)
	local crit = isCrit(attacker)
	-- Armour still applies inside Damage, to the multiplied amount.
	local amount: number = if crit then damage * GAMEPLAY.Crit.Multiplier else damage
	local sprinting = kbOn and isSprinting(attacker) -- before the hit, so nothing it sets off can change it
	CombatService.Damage(
		victim,
		amount,
		attacker,
		false,
		"melee",
		itemId,
		if crit then true else nil
	)

	if not match.Mode.NoKnockback then
		local offset = rv.Position - ra.Position
		local flat = Vector3.new(offset.X, 0, offset.Z)
		local dir = if flat.Magnitude > 0.01 then flat.Unit else ra.CFrame.LookVector
		if kbOn then
			local rows = GAMEPLAY.Knockback
			local horizontal = rows.Horizontal + (if sprinting then rows.SprintBonus else 0)
			heldKnockback(victim, dir * horizontal + Vector3.new(0, rows.Vertical, 0))
			if sprinting then
				endSprint(attacker)
			end
		else
			knockback(
				victim,
				dir * Config.KnockbackHorizontal + Vector3.new(0, Config.KnockbackVertical, 0)
			)
		end
		MatchEvents.Fire("Knockback", { victim = victim, attacker = attacker })
	end
	return true, "ok"
end

-- One melee swing by `attacker` at `victim` (a player or a bot).
function CombatService.Attack(attacker: Participant, victim: Participant): (boolean, string)
	local h = hooks
	if not h then
		return false, "state"
	end
	local ok, reason = attack(h, attacker, victim)
	fireAction(attacker, "Attack", reason, victim)
	return ok, reason
end

local function tracer(from: Vector3, to: Vector3, color: Color3)
	local length = (to - from).Magnitude
	local part = Instance.new("Part")
	part.Name = "ShotTracer"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Size = Vector3.new(0.15, 0.15, length)
	part.CFrame = CFrame.lookAt((from + to) / 2, to)
	part.Parent = workspace
	Debris:AddItem(part, Config.Combat.TracerLifetime)
end

-- What a shot does to the character it reached.
local function land(match: any, shooter: Participant, victim: Participant, itemId: string?)
	if match.Mode.OnShot then
		match.Mode.OnShot(match, shooter, victim)
	elseif canDamage(match, shooter, victim) then
		CombatService.Damage(victim, Config.Combat.DefaultShotDamage, shooter, true, "shot", itemId)
	end
end

local function shoot(h: Hooks, shooter: Participant, aim: Vector3): (boolean, string, any)
	local length = aim.Magnitude
	if length < MIN_AIM_LENGTH or length ~= length or length == math.huge then
		if bowService then
			bowService.Draw(shooter, false)
		end
		return false, "aim", nil
	end
	local direction: Vector3 = aim.Unit
	if bowService then
		local ok, reason = bowService.Release(shooter, direction)
		return ok, reason, nil
	end
	local match = h.GetMatch(shooter)
	if not match or match.State ~= "Playing" or not match:IsAlive(shooter) then
		return false, "state", nil
	end
	local itemId = h.GetSelected(shooter)
	local item = if itemId then Items[itemId] else nil
	if not item or item.Kind ~= "Gun" then
		return false, "noitem", nil
	end
	local now = os.clock()
	if
		now - (lastShot[shooter] or -math.huge)
		< (item.Cooldown or 1) - Config.Remote.ShotCooldownSlack
	then
		return false, "cooldown", nil
	end
	lastShot[shooter] = now

	local character = Participant.Character(shooter)
	local head = Participant.Head(shooter)
	if not character or not head then
		return false, "state", nil
	end
	local origin = head.Position
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(origin, direction * SHOT_RANGE, params)
	local hitPos = if result then result.Position else origin + direction * SHOT_RANGE
	tracer(origin, hitPos, item.Color)

	if not result then
		return false, "miss", nil
	end
	local victim = Participant.FromCharacter(result.Instance:FindFirstAncestorOfClass("Model"))
	if
		not victim
		or victim == shooter
		or h.GetMatch(victim) ~= match
		or not match:IsAlive(victim)
	then
		return false, "miss", nil
	end
	land(match, shooter, victim, itemId)
	return true, "ok", victim
end

-- One gun shot along `aim` from the shooter's own head (fixes #20: finite only). With the bow, the release of a draw.
function CombatService.Shoot(shooter: Participant, aim: Vector3): (boolean, string)
	local h = hooks
	if not h then
		return false, "state"
	end
	local ok, reason, victim = shoot(h, shooter, aim)
	fireAction(shooter, "Shoot", reason, victim)
	return ok, reason
end

-- The bow's draw on or off, for players through the remote and for bots. Only with BOW_PATH.
function CombatService.BowDraw(p: Participant, drawing: boolean): (boolean, string)
	if not bowService then
		return false, "state"
	end
	return bowService.Draw(p, drawing)
end

-- How long the bow has been drawn on the server's clock, or nil.
function CombatService.BowHeld(p: Participant): number?
	return if bowService then bowService.Held(p) else nil
end

local function useItem(h: Hooks, player: Participant): (boolean, string)
	local now = os.clock()
	if now - (lastEat[player] or 0) < Config.Remote.EatGap then
		return false, "rate"
	end
	local match = h.GetMatch(player)
	if not match or match.State ~= "Playing" or not match:IsAlive(player) then
		return false, "state"
	end
	local itemId = h.GetSelected(player)
	local item = if itemId then Items[itemId] else nil
	local humanoid = Participant.Humanoid(player)
	if not itemId or not item or item.Kind ~= "Food" or not humanoid then
		return false, "noitem"
	end
	if humanoid.Health >= humanoid.MaxHealth then
		return false, "full"
	end
	if not h.Take(player, itemId, 1) then
		return false, "noitem"
	end
	lastEat[player] = now
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + (item.Heal or 0))
	return true, "ok"
end

-- Eats the held food.
function CombatService.UseItem(player: Participant): (boolean, string)
	local h = hooks
	if not h then
		return false, "state"
	end
	local ok, reason = useItem(h, player)
	fireAction(player, "UseItem", reason, nil)
	return ok, reason
end

function CombatService.Init(h: Hooks)
	hooks = h
	-- target: a Player, or a bot character Model (resolved by Participant.FromInstance).
	Net.Get("Combat_Attack").OnServerEvent:Connect(function(player: Player, target: unknown)
		local victim = Participant.FromInstance(target)
		if not victim then
			return
		end
		CombatService.Attack(player, victim)
	end)
	Net.Get(SHOOT_REMOTE).OnServerEvent:Connect(function(player: Player, aim: unknown)
		if BOW_PATH and not RateLimiter.Allow(player, SHOOT_REMOTE) then
			return
		end
		if typeof(aim) ~= "Vector3" then
			return
		end
		CombatService.Shoot(player, aim)
	end)
	if BOW_PATH then
		local service = require(script.Parent:WaitForChild("BowService"))
		service.Init({
			GetMatch = h.GetMatch,
			GetSelected = h.GetSelected,
			LastShot = lastShot,
			Fire = fireAction,
			Land = land,
		})
		bowService = service
		-- Only a start is limited. false can only end a draw that exists, and a false the limiter ate would leave one running.
		Net.Get(BOW_DRAW_REMOTE).OnServerEvent:Connect(function(player: Player, drawing: unknown)
			if type(drawing) ~= "boolean" then
				return
			end
			if drawing and not RateLimiter.Allow(player, BOW_DRAW_REMOTE) then
				return
			end
			service.Draw(player, drawing)
		end)
	end
	Net.Get("Combat_UseItem").OnServerEvent:Connect(function(player: Player)
		CombatService.UseItem(player)
	end)
	Participant.OnRemoving(function(player)
		lastHits[player] = nil
		invulnerableUntil[player] = nil
		attackLog[player] = nil
		lastShot[player] = nil
		lastEat[player] = nil
	end)
end

-- A check's control (GameplayHarness C170): "Knockback" on puts back the push, the immunity and the sprint of the build
-- before Wave 1; "Crit" on makes no hit a crit.
function CombatService._Break(name: string, on: boolean)
	assert(Config.IsStudio, "CombatService._Break is Studio only")
	broken[name] = if on then true else nil
end

return CombatService
