=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), review round 0, lens (b) security, server authority and kid safety
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\review-security-r0.md
Architecture: r3w1\design.md (read in full), the plan's "Wave 1: the fight and the fall" section (read in full), r3w1\contract.md (read in full)
Task: Review the Wave 1 prep (ROOT\new against ROOT\orig and the mirror) through one lens: security, server authority and kid safety.
Scope: MEDIUM (the task rates the risk HIGH). 7 files read in full (KnockbackHold 125, CombatService 528, FallService 309, FeelFx 368, AudioEvents 179, StanceService 207, SkyWars 475: 2,191 lines). All 18 per-file diffs read in full (W01-W18). Read in context: Interact's Combat_Knockback handler, heldPush and OnMining; Stance's sprint, send and input code (lines 180-470); Config lines 1-20, 130-165 and every Wave 1 row; the GameplayHarness guards, controls, tKnockSweep and Init. 14 integration points checked: Net remote registry, RateLimiter, MetaConfig Gaps, Participant helpers, CharacterRig.FeetY, MatchEvents.Fire, MatchService.Start's opts.Data merge, network-owner claims for bots, every "Damage" listener, every Damage caller, ReceiptService, PolicyGate, BotHarness's HarnessCall and Main's Studio harness block. Out of scope: physics tuning, lifecycle, C124 and decor reach, and write-order publish safety (lenses a and c).
Completeness: GAP: GameplayHarness lines 216-379 and 401-1539 unread (the mark bodies). That code is Studio-only and cannot be reached live: Main.server.luau:241 `if Config.IsStudio`, BotHarness.luau:131 assert, GameplayHarness.luau:1691 and :1625 asserts, HarnessCall is a ServerStorage BindableFunction (BotHarness.luau:3155). BotHarness, MetaHarness, TrainingHarness and AudioHarness were reviewed through their diffs only, for the same reason. Interact (1250 lines), Stance (646) and Config (2799) were reviewed through their diffs plus the context listed above, not end to end. Every orig file is byte-equal to the mirror (checked with cmp). The 4 new files do not exist in the mirror.
Play session: none (get_studio_state: Edit only). Studio was read once with search_game_tree for TextBox instances. Nothing was written.

FOREMAN FINDINGS: 2 received (1 blocking), both in synthetic control states. Every real state was clean: S0-S19 (each write-order prefix, S19 is the switch on) and R14-R17 (restores) each report MIRROR GATE PASSED, 0 findings. remote-audit shows handlers 28 and callers 55 in every state: no new handler.
- F1 (CTL-F1) src-mirror\ServerScriptService\Server\Services\FallService.luau — FALSE POSITIVE: a planted control. integrate\gate.mjs (lines 41-55) rewrites `local FallService = {}` as `local FallService={}` in the gate copy only, so the gate must report F1. new\...\FallService.luau is StyLua-clean: S3-S19 pass, and my own `stylua --check` over ROOT\new exits 0. No GATE-CLEAN: no real state contains it.
- L1 (CTL-L1) src-mirror\ServerScriptService\Server\Services\FallService.luau:309 — FALSE POSITIVE: a planted control. gate.mjs injects `print(undefinedControlGlobal)` before the final return, so the gate must FAIL. A diff against new\ shows that line is the only difference. My own Selene run over ROOT\new reports 0 errors, 0 warnings, 0 parse errors. No GATE-CLEAN: the blocking finding exists only in the control copy, and the real switched-on tree (S19) passes mirror-gate.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#1 [LOW]: A crit's "real airtime" is measured from client-owned motion, so a client that holds its own character aloft can crit without jumping
Location: ServerScriptService.Server.Services.FallService:243-253 (Falling) and ReplicatedStorage.Shared.Config:63-69 (CritRows) and :732-738 (Gameplay.Crit)   (mirror after apply: same paths; scratch: r3w1\new\...)
Expected: a crit needs real airtime (lens brief).   Actual: Falling needs server-observed airtime of at least 0.1 s, a sample speed below -3 studs/s and a drop of at least 0.5 studs, all read from the attacker's replicated root. A player's character is owned by its own client, so an exploit client can float about a stud off the ground and drift down at just over 3 studs/s. The server then sees "falling" on almost every swing. The same trust model already holds the reach and line-of-sight checks, so this is a residual risk of Roblox's network ownership, not a new client-supplied outcome. No remote argument is involved.
Impact: an exploiter can crit on every hit HitImmunity allows (one every 0.5 s), at 1.5x damage, without a visible jump. A skilled jump-critter gets most of that legitimately, so the gain is about 1.2-1.3x DPS. The same ownership lets a client skip its own fall damage (a slow descent, or a drop of more than TeleportStuds just before landing). That only helps the client itself and cannot be fixed on the server short of movement anti-cheat; it is listed under Not confirmed.
Fix: luau-scripter — optional hardening. Contract owner adds the row `Crit.MinFallRatio = 0.5` (and its type). Movement owner then makes Falling require a ballistic fall: speed of at least MinFallRatio x sqrt(2 x workspace.Gravity x drop). A legit fall at 115 measures about 0.73 at the 0.5-stud minimum drop and about 0.84 in the Crit mark's 8-stud lift. A drift down fails it. Rerun t170Mark Crit after applying it. If the mark turns flaky in Studio, drop this fix, because it is LOW.
Current code (FallService.luau:243-253):
```lua
-- CombatService's air probe (SetAirProbe): is `p` falling right now, as the last sample saw it?
function FallService.Falling(p: Participant): boolean
	local track = tracks[p]
	if not track or not track.Airborne or track.Character ~= Participant.Character(p) then
		return false
	end
	local crit = GAMEPLAY.Crit
	return os.clock() - track.AirSince >= crit.MinAirSeconds
		and track.Vy < -crit.MinFallSpeed
		and track.PeakY - track.FeetY >= crit.MinDrop
end
```
Replacement code (complete function; StyLua- and Selene-clean in a scratch copy):
```lua
-- CombatService's air probe (SetAirProbe): is `p` falling right now, as the last sample saw it? A real fall from the
-- peak is ballistic, so its speed is at least Crit.MinFallRatio of a free fall's over the same drop: a body held aloft
-- and drifting down (a client moving its own character) is not falling.
function FallService.Falling(p: Participant): boolean
	local track = tracks[p]
	if not track or not track.Airborne or track.Character ~= Participant.Character(p) then
		return false
	end
	local crit = GAMEPLAY.Crit
	local drop = track.PeakY - track.FeetY
	if
		os.clock() - track.AirSince < crit.MinAirSeconds
		or track.Vy >= -crit.MinFallSpeed
		or drop < crit.MinDrop
	then
		return false
	end
	local freeFall = math.sqrt(2 * workspace.Gravity * drop)
	return -track.Vy >= crit.MinFallRatio * freeFall
end
```
Config, current (Config.luau:63-69 and :732-738):
```lua
export type CritRows = {
	Enabled: boolean,
	Multiplier: number,
	MinFallSpeed: number,
	MinAirSeconds: number,
	MinDrop: number,
}
```
```lua
		Crit = {
			Enabled = true,
			Multiplier = 1.5,
			MinFallSpeed = 3,
			MinAirSeconds = 0.1,
			MinDrop = 0.5,
		},
```
Config, replacement:
```lua
export type CritRows = {
	Enabled: boolean,
	Multiplier: number,
	MinFallSpeed: number,
	MinAirSeconds: number,
	MinDrop: number,
	MinFallRatio: number,
}
```
```lua
		Crit = {
			Enabled = true,
			Multiplier = 1.5,
			MinFallSpeed = 3,
			MinAirSeconds = 0.1,
			MinDrop = 0.5,
			MinFallRatio = 0.5, -- a falling body's speed is at least this share of a free fall from its peak
		},
```
Contract: section 2.1's CritRows and Crit row, and section 2.11's Falling definition, gain the same clause.

#2 [LOW]: One participant's fault aborts the whole FallService tick for every match
Location: ServerScriptService.Server.Services.FallService:198-219 (tick)
Expected: a fault in one body costs only that body (defence in depth for a server-wide feature).   Actual: a single pcall wraps the whole tick (onHeartbeat:236). An error in any one sample, or in any landing's Damage call, ends the walk. Every participant after it then goes unsampled, and every landing already collected in every match is dropped for that tick. I found no client-reachable error. CharacterRig.FeetY, Participant.Character, Participant.Root and the ray inputs are all nil-safe, and MatchEvents.Fire pcalls each listener. But if a client ever found one (a malformed body, a NaN position that the engine let through), it would switch off fall damage and crits server-wide while it held.
Impact: none known today. The fix isolates any future fault to the participant who caused it.
Fix: luau-scripter (Movement owner) — pcall each sample and each landing, reusing the existing `warned` flag (FallService.luau:75). Keep the outer pcall in onHeartbeat.
Current code (FallService.luau:198-219):
```lua
	for _, match in MatchService.ListMatches() do
		if match.State == PLAYING then
			for _, p in match.Players do
				if match:IsAlive(p) then
					seen[p] = true
					sample(match, p, now, params, landings)
				end
			end
		end
	end
	for p in tracks do
		if not seen[p] then
			tracks[p] = nil
		end
	end
	for _, landing in landings do
		-- An earlier landing's death can end a match inside this loop: only a live body in a playing match is hurt.
		local match = landing.Match
		if match.State == PLAYING and match:IsAlive(landing.Participant) then
			CombatService.Damage(landing.Participant, landing.Damage, nil, true, FALL_SOURCE)
		end
	end
```
Replacement code (complete block; StyLua- and Selene-clean in a scratch copy):
```lua
	for _, match in MatchService.ListMatches() do
		if match.State == PLAYING then
			for _, p in match.Players do
				if match:IsAlive(p) then
					seen[p] = true
					-- One body's fault costs only its own sample, never every other match's this tick.
					local ok, err = pcall(sample, match, p, now, params, landings)
					if not ok and not warned then
						warned = true
						warn("[FallService] a sample failed; later failures are not repeated:", err)
					end
				end
			end
		end
	end
	for p in tracks do
		if not seen[p] then
			tracks[p] = nil
		end
	end
	for _, landing in landings do
		-- An earlier landing's death can end a match inside this loop: only a live body in a playing match is hurt.
		local match = landing.Match
		if match.State == PLAYING and match:IsAlive(landing.Participant) then
			local ok, err = pcall(
				CombatService.Damage,
				landing.Participant,
				landing.Damage,
				nil,
				true,
				FALL_SOURCE
			)
			if not ok and not warned then
				warned = true
				warn("[FallService] a landing failed; later failures are not repeated:", err)
			end
		end
	end
```

#3 [LOW]: Contract gap: the remote registry in Net.luau still documents the old payloads of the two changed remotes
Location: ReplicatedStorage.Shared.Net:41 and :50 (comment block only; Net.luau is unowned in contract section 3)
Expected: the one remote registry the team audits from lists `Combat_Knockback (velocity, hold: true?)` and Combat_Hit's fifth argument, `crit: true?`, both server to client.   Actual: the pre-Wave-1 shapes. The combat builder raised the same point (build-combat.md ISSUES #1). The contract changes the two payloads (sections 2.4, 2.5, 5 and 8) but gives Net.luau to no owner.
Impact: none at run time. A later auditor reading Net.luau would miss that two server-to-client remotes carry an extra flag.
Fix: contract owner — add Net.luau to the combat owner's files for a comment-only edit (a new step in the write order, beside AudioEvents), or file it for the next docs pass.
Current code (Net.luau:41 and :50):
```lua
	  Combat_Knockback      (velocity: Vector3)
	  Combat_Hit            (victim: Model, kind: string, armoured: boolean, attacker: Model?) -- a melee hit that landed; attacker is the recipient's own character, or nil; only with Theme.Polish.Enabled
```
Replacement code:
```lua
	  Combat_Knockback      (velocity: Vector3, hold: true?) -- hold: the server asks this client to hold the push (Config.Gameplay.Knockback)
	  Combat_Hit            (victim: Model, kind: string, armoured: boolean, attacker: Model?, crit: true?) -- a melee hit that landed; attacker is the recipient's own character, or nil; crit only when the server decided a critical hit; only with Theme.Polish.Enabled
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82 (mirror). `PurchaseFinished` appears only in the server files PassService and ReceiptService. No Wave 1 line touches purchases: the added lines contain no MarketplaceService, Prompt*Purchase or PurchaseFinished.
- ProcessReceipt count: 1, at ReceiptService.luau:82. Unchanged.
- PolicyService: not applicable. Sky Wars loot, guarantees and refills are free match loot, rolled on the server from Config rows. Wave 1 adds no paid random item and no trading. PolicyGate is untouched.
- Free text between players: none. search_game_tree (Edit, TextBox, depth 10) finds only RobloxPluginGuiService.MaterialPicker...TextBox, which is Studio's own plugin UI. No script holds a TextBox. Stance.luau only reads GetFocusedTextBox() and ChatInputBarConfiguration.IsFocused, to ignore typing. No FilterStringAsync is needed and none was added.
- Client-supplied amount/reward/position/outcome: none. Wave 1 adds no client-to-server remote (17 FireServer/OnServerEvent sites in non-test files before and after). The only client input it uses is the existing Move_Stance("Sprint"): RateLimiter gap 0.1 s (MetaConfig:466), the ACCEPTED set, the alive and draw checks (StanceService.luau:138-150). The server decides every knockback vector, the hold flag, sprint bonus, immunity, crit, multiplier, fall damage, refill time and loot roll.

VERIFIED CORRECT:
- Security:
  - Combat_Attack (CombatService.luau:472) is unchanged.
    - The target goes through Participant.FromInstance.
    - attack() keeps, in order: the per-attacker rate gate (1/MaxAttacksPerSecond, 12/s), the same match and Playing state, canDamage, the reach (AttackReach + ReachSlack), the line-of-sight ray, then immunity.
    - Wave 1 changes only what happens after every check passed.
  - The fifth Combat_Hit argument is server to client only.
    - It is set only from CombatService's own crit decision (CombatService.luau:287 → Damage payload :150 → AudioEvents.luau:71/76-86).
    - No OnServerEvent exists for Combat_Hit or Combat_Knockback anywhere in the mirror or in new\, so a client FireServer on either reaches nothing.
    - It carries a boolean only. The attacker Model still goes only to the hitter (AudioEvents.luau:83), so Murder Mystery's secret is unchanged.
    - Clients use it only for sound (AudioCombat) and sparks (FeelFx), each behind its own Crit predicate.
  - Combat_Knockback's `hold` is server-decided (CombatService.luau:195) and fired to the victim alone.
    - Interact (new:1231-1243) type-checks the velocity and applies it only to its own root.
    - KnockbackHold.Apply rejects a NaN or infinite push (KnockbackHold.luau:61-64).
    - The vertical is capped at the push (`math.min(old.Y * KeepOld + kb.Y, kb.Y)`, :72), so repeated hits cannot juggle a body higher to amplify fall damage.
  - Sprint bonus:
    - It is read from the character attribute `Stance`. Its only server writer is StanceService (SetAttribute at :86, :118, :160; WardrobeStage's write is to a local clone), and a client's attribute write never replicates.
    - The bonus is a fixed Config row, applied once per landed hit and at most once per victim per HitImmunity (0.5 s).
    - EndSprint (StanceService.luau:167-172) drops Sprint to Walk on the server after every sprint hit. Bots have no state, so they get no bonus.
    - A legitimate client holding the key gets one bonus. SprintKey and double-tap are presses (InputBegan), and readServerStance clears the local sprint after EndSprint.
    - An exploit client can re-ask Sprint 0.1 s later. That equals a perfect W-tap, which the server cannot tell apart from a fast player, and no amount comes from the client.
  - Crits:
    - The decision is the server's (isCrit, CombatService.luau:222-229).
    - It needs the Crit predicate, no _Break, a registered probe, and a pcall'd probe answering true. An error counts as no crit.
    - The probe needs server-sampled airtime, a fall speed and a drop.
    - The spawn grace and the 20-stud teleport reset both restart AirSince, so a teleport-then-swing never crits. The residual is issue #1.
  - Fall damage cannot be turned against other players:
    - It is dealt only to the participant whose own sampled track landed (FallService.luau:213-219), with no attacker, armour ignored, source "fall".
    - Only for a match in Playing, only for a live participant, only when the mode's FallDamage row is true, and never before Sky Wars' cages open (:107-117).
    - Credit: attacker nil leaves lastHits alone (CombatService.luau:140), so GetKiller credits a real hitter within KillCreditWindow, exactly as void deaths do today.
    - Another player cannot move a player's root, and bot roots are server-owned (SetNetworkOwner(nil): MatchService:366, BotService:291/327/506, Bot:128).
    - The floor ray excludes every character and respects CanCollide.
  - Studio-only hooks all assert Config.IsStudio (`RunService:IsStudio()`, Config.luau:12/161):
    - CombatService._Break (:524), FallService._Break (:282, names checked :283), SkyWars._RollLoot (:283), GameplayHarness.Init (:1691), tKnockSweep (:1625).
    - tKnockSweep also range-checks every swept value (SWEEP_LIMITS 0-200) and restores the rows on success and on error.
    - match.Data.NoRefill and RefillAt reach a match only through MatchService.Start's opts.Data, which is merged only `if Config.IsStudio` (MatchService:742). The live caller TrainingService:116 passes no Data.
    - The harness loads only from Main's `if Config.IsStudio` block (Main.server.luau:241).
  - Rate limits unchanged: MaxAttacksPerSecond 12, MaxBlockActionsPerSecond 14, MetaConfig Gaps (Move_Stance 0.1, Combat_Shoot 0.1, Combat_BowDraw 0.1, Default 0.25), and RateLimiter.luau are all untouched. Only immunity moves, 0.45 → 0.5, and only with Knockback on.
  - Sky Wars: OpenChest (SkyWars.luau:245-273) still checks Playing, alive, Released, that the chest exists, Opened, and the server range (ChestRange + Slack) before it gives anything. Opened is set before the loot. Refills run only on the server's own clock (Tick :402-414, after Released).
- Data: no DataStore, profile or schema code changes. The schema-guard hash b9bec3aff5c16421 (version 4) is unchanged in all 26 gate states.
- Memory and lifecycle (security-relevant parts only):
  - FallService tracks are cleared on Spawned, on Participant.OnRemoving, and when a participant goes unsampled (:208-212).
  - KnockbackHold entries end by MaxHoldSeconds, Died, Destroying or Clear (:98-122).
  - FeelFx's pool is capped at MaxParts (90), so a burst of server Block_Changed events cannot grow client memory.
- Cross-system:
  - No new remote and no new handler (remote-audit: handlers 28, callers 55 in every state). Damage's new seventh parameter is passed only by the melee path. FallService passes five arguments; every other caller passes six.
  - The "Damage" listeners (AnimationCues, AudioEvents, CosFxService, TrainingService and the harnesses) tolerate `crit` and a nil attacker.
  - The HitCrit asset rbxassetid://9113500009 is HitSword's and passes content-lint C3 in every state.
- Conventions:
  - All 18 new Sources: `--!strict` on line 1, LF, no BOM, a final LF, each under 200,000 characters (largest: TrainingHarness at 159,187).
  - Every module ends in `return <Module>`. ClientMain ends in a bare `return`. Main.server ends in its print (a Script), which is lens a's call.
  - StyLua --check over ROOT\new exits 0, using pipeline\vendor\stylua.exe and games\voxelwars\stylua.toml.
  - Selene over ROOT\new reports 0 errors, 0 warnings, 0 parse errors, using pipeline\vendor\selene.exe and games\voxelwars\selene.toml.
  - Player-facing text: only "CHESTS REFILLED", "Every chest has new loot." and "Refill in " (Config Modes.SkyWars.RefillCopy), all our own words.
  - A scan of every added line finds no Minecraft, Hypixel or Mojang name, mob, borrowed upgrade name or trademark.
- Not confirmed (a static read cannot see these):
  - (a) Whether the engine lets a client replicate a NaN root position. It is not needed once #2 is applied. If #2 is skipped, verify it in Studio with a Client chunk that sets the root to a NaN CFrame, then watch for the server's "[FallService] a sample failed" warning.
  - (b) That the Crit mark still passes with #1's MinFallRatio. Verify with t170Mark { mark = "Crit" } after #1.
  - (c) Self-only movement exploits stay possible, as they are today on any client-owned character, and Wave 1 adds no fix for them: ignoring Combat_Knockback (anti-knockback), avoiding one's own fall damage by drifting down or dropping more than TeleportStuds just before landing, and faking a fall. Only server movement validation would close them, and that is a feature for next_planned, not a Wave 1 fix.
  - (d) The movement builder's MEDIUM #2: a processed W press can count toward the double tap, refused only while typing() is true. It is a correctness question for lens a. For this lens, typing in chat or a TextBox still never sprints, and the worst case is one local sprint request that the server validates as usual.

WAITING ON AIDEN:
- None. Live v757 is not exploitable through this change: none of these Sources is in Studio yet, and the master switch ships off.

FIX ORDER: #1 needs the Config row (contract owner) before the FallService edit (strict types). #2 and #3 are independent. All three are LOW and may wait for a later touch.

VERDICT: PASS
