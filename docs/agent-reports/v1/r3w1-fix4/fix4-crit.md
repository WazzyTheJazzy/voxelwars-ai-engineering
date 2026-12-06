=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix 4 (offline, from the Game Master's first C170 run in Studio)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704 per the mirror manifest; not contacted, because the task says DO NOT USE STUDIO)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix4\reports\fix4-crit.md
Architecture: ROOT\design.md, ROOT\contract.md (2.2 KnockbackHold), plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md
Task: Crit mark timeline. Check the grace and KnockbackHold diagnoses against the code, list the other causes, write the smallest harness patch, and name any game bug.
Scope: FOCUSED — 4 scripts read in ROOT\new-r2 (FallService 332, KnockbackHold 125 and CombatService 528 in full; GameplayHarness 1-1159 and 1405-1714 of 1714). Read for the timeline: unchanged MatchService (Start, SpawnPlayer, IsAlive), CharacterService.Spawn, Modes.Duels, CharacterRig.FeetY and Participant in the repo mirror (2026-11-23T01:45Z). Also read: MetaHarness's GameplayHarness loader, Interact's Combat_Knockback handler and Config.Gameplay. 9 integration points checked. Out of scope: the other C170 marks, and fix4-kh's KnockbackHold rewrite (a sibling task's file; not reviewed here).
Completeness: GAP: GameplayHarness lines 1160-1404 unread. They hold the tails of SpawnSafe, Gravity and Refill, which are not on the Crit or knockback path. Every other in-scope script was read to its last line.
Play session: none; no Studio call was made (offline task)

FOREMAN FINDINGS: none received: gate not run yet this cycle
- The task has no "Foreman findings:" line. I read that as no gate run on these offline Sources. The Game Master still runs mirror-gate on the patched Sources before they go to Studio.

CRIT TIMELINE (task item 1). Every value comes from the code. T_P = match.StartedAt (State "Playing"), and s = the player's LoadCharacter time.
- t0: MARKS.Crit calls duelsWithPlayer, then startMatch(Duels, 1 bot, player). toLobby returns at once when the player is already in the hub. MatchService.Start builds the arena with no yield and task.spawns each Respawn. It then sets State = "Playing" and StartedAt = T_P, so T_P = t0 plus the Build time. The harness sees Playing by T_P + 0.05 (POLL_SECONDS).
- T_P + s: the player's Player:LoadCharacter returns (CharacterService.Spawn:146). SpawnPlayer sets ps.Alive = true, runs the loadout, ApplySpawn and Dress (I found no yield in them), then fires "Spawned" (MatchService:411). FallService drops the track (FallService:320-325). Its next sample, at most 0.05 s later, starts a new track with GraceUntil = now + SpawnGraceSeconds 2 (FallService:169-180). The grace ends at T_P + s + 2.00 to 2.05.
- T_P + 3.00-3.05: waitDamageOpen returns. Duels.CanDamage opens at Config.Modes.Duels.Grace = 3 s after StartedAt (Duels:86-89).
- Control pair, _Break("Crit"). walkNow returns at once because the stance is not Sprint. place x2, heal x2, then task.wait(max(0.6, 0.55)) = 0.6:
  - ground swing at T_P + ~3.65;
  - next settle 0.6, lift at T_P + ~4.25, swing at T_P + ~4.57 (0.15 + waitFrames to 0.30 + one frame).
- Real pair:
  - ground swing at T_P + ~5.17;
  - lift at T_P + ~5.77, swing at T_P + ~6.09. This is the measured "after=0.32s". It means waitFrames ran to its deadline: Falling was never true.
- Verdict: the swing is not inside the grace. The real lift comes about 3.7 s after the grace ends at T_P + s + 2.05, for any normal s. Covering the lift would need s >= ~3.7 s, and covering the samples before the swing would need s >= ~4.0 s, a LoadCharacter four seconds long. The Game Master's existing evidence settles it. If the control's ground hit reads reason "ok", the player was alive at T_P + 3.65 (Attack's sameMatchPlaying needs IsAlive). Spawned fires in the same thread right after ps.Alive, so the grace ended by T_P + 5.70, before the real lift at ~5.77. Nothing else restarts the grace in this mark. Spawned fires once per life, the character does not change, the player stays sampled, and every move is under TeleportStuds 20 (the lift is 8 studs). The patch below records graceLeft at the lift, so the next run proves it.

OTHER CAUSES THAT KEEP Falling FALSE (task item 2)
- Server PivotTo of a client-owned root (the likely cause). The player's character is owned by his client. The server's lift sets the server's copy at once, but the client's older physics updates can put that copy back on the floor until the client has applied the lift. After that, its fall reaches the server only through replication, L seconds late. The harness already knows this lag: PLAYER_SETTLE_SECONDS = 0.6 is "a placed player's replicated root catches up with the server's move" (GameplayHarness:148). critHit waits that long after place() but swings 0.15-0.30 s after the lift. Earlier rounds flagged it as a risk (reports\tests.md #5, build-movement.md #5, review-correctness r0-r2 note 4). Their remedy, a deadline of 0.35 at most, assumed the server sees the landing at 0.37 s. For a client-owned root it sees it at L + 0.37 s.
- 20 Hz sampling against the 0.15-0.30 s window. This is not a cause by itself. For a server-owned body, Falling is true about 0.10-0.15 s after a lift. The first airborne sample reads the lift as a rise (vy about +160) and starts AirSince at the last standing sample. One sample later the drop is still under MinDrop 0.5 (0.5 studs takes 0.093 s at 115). The sample after that meets all three tests. That 0.10-0.15 s adds to L, so the old 0.30 s cap fails whenever L is over about 0.15-0.2 s.
- Vy from replicated positions. Vy is (feet - lastFeetY) / dt between two samples of the server's copy (FallService:187). When that copy jumps from the stale floor to the client's lifted body, one sample reads a large positive vy and the 0.1 s air clock starts late. A sample with no new physics data since the last one reads the same feet, so vy = 0 and Falling is false until the next sample. Whether the second effect happens depends on the server's receive rate for the player's physics, which a static read cannot see. The patch's new "at swing" evidence prints vy. Holding the last vy on an unchanged sample is not a safe game fix: a player standing on a bot's head (the rays look past characters) would then read as falling and crit.
- The ray ignoring characters: not a cause here. The rays exclude every character (FallService:218). The lift is straight up from LANE_FROM, with the bot 3 studs away along +X. The 0.8-stud footprint rays never cross it, and nothing is above the lane. At 8 studs up, the 9-stud ray ends at the floor's top; whether it touches or misses, the body reads airborne.
- Other things in the code, none of them a cause. The stale-floor bounce can count as a "landing" from the lifted peak. 8 studs is 2.67 blocks, under SafeBlocks 3, so it deals 0 even though Duels' FallDamage row is true. It only restarts the fall count from the first lifted sample the server sees. Reach 12 + 3 covers the lifted 8.5 studs, so the swing is never refused (it dealt 18). isCrit reads the same Falling, in the same frame, as the harness's falling= value (CombatService:222-229, 276).
- Game bug in the Crit path (task item 4): none found. CombatService's crit decision (222-229, 276-288) and FallService.Falling (267-276) do what contract 2.4 and 2.11 say. A real jump has no server move, so it has no bounce. Its crit is judged from the same replicated root, with the same latency as the swing's remote.

KNOCKBACKHOLD DIAGNOSIS: CONFIRMED by the code
- The hold has five exits: MaxHoldSeconds (0.45), Died, Destroying, Clear, and the landing test `elapsed >= MinHoldSeconds and FloorMaterial ~= Air` (KnockbackHold:104-118). During a throw, Clear runs only from place(), which runs before the hit; Died and Destroying do not fire. A hold to 0.45 s would carry 30 x (1 - 0.15^0.45) / 1.897 = 9.1 studs (17.0 for a sprint). A hold of about 0.08 s carries 30 x 0.0767 = 2.3 (4.3 for a sprint) plus the braked rest. That matches 2.47, 2.79, 2.29 and 5.92.
- Why FloorMaterial still reads the floor 1.7 studs into the rise is engine behaviour and cannot be confirmed statically. The sibling task fix4-kh, ROOT\fix4\new\ReplicatedStorage\Shared\KnockbackHold.luau, found in progress, owns the fix. I did not review that file in this report.
- Switch rule: KnockbackHold.Apply runs only on the switched-on path. CombatService.heldKnockback runs only when kbOn = GAMEPLAY.Enabled and Knockback.Enabled and not broken.Knockback (CombatService:273, 294-297). Interact's held push needs `hold == true and GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled` (Interact:1235-1239). GameplayHarness's place() calls Clear, but GameplayHarness.Init returns at once with Gameplay.Enabled false (GameplayHarness:1695-1697).

ISSUES: 1 (CRITICAL 0, HIGH 1, MEDIUM 0, LOW 0)

#1 [HIGH]: Crit swings at most 0.30 s after a server lift of a client-owned root, before the server's copy can show the fall, and never waits out the spawn grace
Location: ServerStorage.VoxelTest.GameplayHarness critHit (new-r2 746-788; fix round 3 874-916), type Hit (89-97 / 96-104), CRIT_HIT_DEADLINE (108 / 119), hitText (790-800 / 918-928)   (mirror: ServerStorage/VoxelTest/GameplayHarness.luau)
Expected: the lifted swing comes while FallService (the server) sees the player falling, outside the spawn grace, and the evidence shows why when it does not (design.md C170 Crit row).   Actual: the swing is capped at 0.30 s after the lift. The server sees a client-owned root's fall L seconds late and needs 0.10-0.15 s of it, so for L over about 0.15-0.2 s the swing comes before Falling can be true. The grace is not waited for, and the evidence has no FallService state.
Impact: C170 Crit fails on a build whose crits work (measured: falling=false, after=0.32s, both hits 18), so the gate is shut for a harness reason.
Fix: luau-scripter (Tests owner, after fix round 3 lands its GameplayHarness). Apply the four exact-text edits 1a-1d below. Each old text occurs exactly once in ROOT\new-r2 and in fix round 3's current ROOT\new copy; I applied them in memory to both. StyLua 2.5.2 --check and Selene 0.29.0 (roblox std, checked live on a sample) are clean on both results. The results are LF, with no BOM and one final LF. The edit file I checked is C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\reviewer-crit-tmp\edits.txt ("@@@ name", "--- old", text, "+++ new", text).

1a. The band block: delete CRIT_HIT_DEADLINE. Its replacement is computed in critHit, where PLAYER_SETTLE_SECONDS is in scope.
Current code:
```lua
local CRIT_HIT_DELAY = 0.15 -- seconds from the lift to the swing, at the least
local CRIT_HIT_DEADLINE = 0.3 -- seconds from the lift by which it swings, falling or not (8 studs land at 0.37)
```
Replacement code (paste as-is):
```lua
local CRIT_HIT_DELAY = 0.15 -- seconds from the lift to the swing, at the least
```

1b. type Hit
Current code:
```lua
type Hit = {
	ok: boolean,
	reason: string,
	crit: boolean,
	dealt: number?,
	itemId: string?,
	falling: boolean,
	delay: number,
}
```
Replacement code (paste as-is):
```lua
type Hit = {
	ok: boolean,
	reason: string,
	crit: boolean,
	dealt: number?,
	itemId: string?,
	falling: boolean,
	delay: number,
	lifted: boolean,
	graceLeft: number?, -- FallService's spawn grace at the lift: nil on the grounded hit, or untracked then
	air: string, -- FallService.Debug at the swing
}
```

1c. critHit and its comment (the Crit section, identical in both trees). Replace from the comment line "-- The player's hit on the bot down the lane: standing, or lifted ..." through the function's final `end`.
Current code:
```lua
-- The player's hit on the bot down the lane: standing, or lifted CRIT_LIFT_STUDS and swinging on the way down, as
-- soon as FallService.Falling (CombatService's own air probe) says so, CRIT_HIT_DEADLINE at the latest.
local function critHit(session: Session, cap: Capture, lifted: boolean): Hit
	local match = session.Match
	local p = session.Player :: Player
	local bot = session.Bots[1]
	local fall = fallService()
	walkNow(p)
	place(p, match:StandOn(LANE_FROM.X, LANE_FROM.Y, LANE_FROM.Z, LANE_TO))
	place(bot, match:StandOn(LANE_TO.X, LANE_TO.Y, LANE_TO.Z, LANE_END))
	heal(p)
	heal(bot)
	task.wait(math.max(PLAYER_SETTLE_SECONDS, immunityWait()))
	local delay = 0
	if lifted then
		local character = Participant.Character(p)
		if character then
			character:PivotTo(character:GetPivot() + Vector3.new(0, CRIT_LIFT_STUDS, 0))
		end
		local liftedAt = os.clock()
		task.wait(CRIT_HIT_DELAY)
		waitFrames(math.max(0, CRIT_HIT_DEADLINE - (os.clock() - liftedAt)), function(): boolean
			return fall.Falling(p) == true
		end)
		delay = os.clock() - liftedAt
	end
	local falling = fall.Falling(p) == true
	local since = os.clock()
	local ok, reason = CombatService.Attack(p, bot)
	local rows = rowsSince(cap.Damage, since, function(row: Reading): boolean
		return row.attacker == p and row.victim == bot and row.source == MELEE_SOURCE
	end)
	local e = rows[1]
	return {
		ok = ok,
		reason = reason,
		crit = e ~= nil and e.crit == true,
		dealt = if e then e.dealt else nil,
		itemId = if e then e.itemId else nil,
		falling = falling,
		delay = round(delay),
	}
end
```
Replacement code (paste as-is):
```lua
-- Before a lift: until FallService tracks the player with its spawn grace spent, as the Fall mark waits. Inside the
-- grace every sample starts the fall over, so no swing there is falling.
local CRIT_GRACE_DEADLINE = GAMEPLAY.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK

-- The grace `who` has left once FallService tracks it with the grace spent, CRIT_GRACE_DEADLINE at the latest; nil
-- while it is still untracked.
local function critGraceLeft(fall: any, who: any): number?
	waitFor(CRIT_GRACE_DEADLINE, function(): boolean
		local d = fall.Debug(who)
		return d.tracked and d.graceLeft <= 0
	end)
	local d = fall.Debug(who)
	return if d.tracked then d.graceLeft else nil
end

-- What FallService holds for `who` now, for the evidence: which of Falling's tests a swing met.
local function airText(fall: any, who: any): string
	local d = fall.Debug(who)
	if not d.tracked then
		return "untracked"
	end
	return string.format(
		"airborne=%s air=%.2fs vy=%.1f drop=%.2f",
		tostring(d.airborne),
		d.airSeconds,
		d.vy,
		d.peakY - d.feetY
	)
end

-- The player's hit on the bot down the lane: standing, or lifted CRIT_LIFT_STUDS and swinging on the way down, as
-- soon as FallService.Falling (CombatService's own air probe) says so. The lift is the server's move of a client-owned
-- root, so the server can see its fall up to PLAYER_SETTLE_SECONDS late: the swing waits for Falling that long plus
-- the lift's own fall time at workspace.Gravity, then swings, falling or not.
local function critHit(session: Session, cap: Capture, lifted: boolean): Hit
	local match = session.Match
	local p = session.Player :: Player
	local bot = session.Bots[1]
	local fall = fallService()
	walkNow(p)
	place(p, match:StandOn(LANE_FROM.X, LANE_FROM.Y, LANE_FROM.Z, LANE_TO))
	place(bot, match:StandOn(LANE_TO.X, LANE_TO.Y, LANE_TO.Z, LANE_END))
	heal(p)
	heal(bot)
	task.wait(math.max(PLAYER_SETTLE_SECONDS, immunityWait()))
	local delay = 0
	local graceLeft: number? = nil
	if lifted then
		graceLeft = critGraceLeft(fall, p)
		local character = Participant.Character(p)
		if character then
			character:PivotTo(character:GetPivot() + Vector3.new(0, CRIT_LIFT_STUDS, 0))
		end
		local liftedAt = os.clock()
		local window = PLAYER_SETTLE_SECONDS + math.sqrt(2 * CRIT_LIFT_STUDS / workspace.Gravity)
		task.wait(CRIT_HIT_DELAY)
		waitFrames(math.max(0, window - (os.clock() - liftedAt)), function(): boolean
			return fall.Falling(p) == true
		end)
		delay = os.clock() - liftedAt
	end
	local falling = fall.Falling(p) == true
	local air = airText(fall, p) -- no yield from here to the swing: the sample Attack's probe reads
	local since = os.clock()
	local ok, reason = CombatService.Attack(p, bot)
	local rows = rowsSince(cap.Damage, since, function(row: Reading): boolean
		return row.attacker == p and row.victim == bot and row.source == MELEE_SOURCE
	end)
	local e = rows[1]
	return {
		ok = ok,
		reason = reason,
		crit = e ~= nil and e.crit == true,
		dealt = if e then e.dealt else nil,
		itemId = if e then e.itemId else nil,
		falling = falling,
		delay = round(delay),
		lifted = lifted,
		graceLeft = if graceLeft then round(graceLeft) else nil,
		air = air,
	}
end
```

1d. hitText
Current code:
```lua
local function hitText(h: Hit): string
	return string.format(
		"%s crit=%s dealt=%s item=%s falling=%s after=%.2fs",
		h.reason,
		tostring(h.crit),
		if h.dealt then string.format("%.2f", h.dealt) else "none",
		tostring(h.itemId),
		tostring(h.falling),
		h.delay
	)
end
```
Replacement code (paste as-is):
```lua
local function hitText(h: Hit): string
	local grace = if not h.lifted
		then "none"
		elseif h.graceLeft then string.format("%.2fs", h.graceLeft)
		else "untracked"
	return string.format(
		"%s crit=%s dealt=%s item=%s falling=%s after=%.2fs grace at lift=%s, at swing %s",
		h.reason,
		tostring(h.crit),
		if h.dealt then string.format("%.2f", h.dealt) else "none",
		tostring(h.itemId),
		tostring(h.falling),
		h.delay,
		grace,
		h.air
	)
end
```
What the patch changes in a run:
- The lifted swing waits for Falling for up to 0.6 + sqrt(16 / 115) = 0.97 s. It still swings at the first frame Falling is true. When Falling never comes, it swings at 0.97 s, after the landing, as a plain hit, and the mark fails honestly.
- The control (_Break("Crit")) still cannot crit, so the control still fails.
- MARKS.Crit, critJudge, the grounded hit and every other mark are untouched.
- Each lifted line now reads like "after=0.21s grace at lift=0.00s, at swing airborne=true air=0.16s vy=-19.4 drop=1.40".
Reading the next result:
- A PASS with after near L + 0.15 measures the lag.
- A FAIL showing grace at lift > 0 or "untracked" points to the grace.
- A FAIL showing airborne=false at about 0.97 s means the server never saw the fall. The fallback then is a server-owned attacker: lift the bot and let it hit the player. That needs a design.md C170 note, because the design names the player as the lifted attacker.

KID SAFETY:
- Paid grants: no purchase code in this change set. The mirror has its only grant path in ServerScriptService.Server.Services.ReceiptService (ProcessReceipt); the server's PromptGamePassPurchaseFinished in PassService re-checks ownership, and no client handler grants.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService (mirror, 2026-11-23T01:45Z)
- PolicyService: not applicable to this change set: no paid random item or trading is touched
- Free text between players: none; no TextBox or text path in GameplayHarness, KnockbackHold, FallService or CombatService
- Client-supplied amount/reward/position/outcome: none. The patch adds no remote. The crit is decided on the server from FallService's samples (CombatService:222-229, 276-288). Reliance on the client-owned root is the accepted LOW from review-security-r0 #1.

VERIFIED CORRECT:
- Security: Combat_Attack reaches CombatService.Attack only through the server, with its rate gate (233-236), state, team, reach, line-of-sight and immunity checks. isCrit runs in a pcall and an error means no crit (222-229). The crit is a server decision and the client sends nothing new.
- Data: no DataStore in scope.
- Memory and lifecycle:
  - The patch adds no connection. critGraceLeft and the wait for Falling are bounded by CRIT_GRACE_DEADLINE (3 s) and the 0.97 s window.
  - FallService's tracks clear on Spawned, OnRemoving and unsampled ticks (231-235, 320-328).
  - A mark error still reaches runMark's restoreAll and closeSessions (1442-1455).
- Cross-system:
  - Every Debug field the patch reads (tracked, airborne, airSeconds, vy, peakY, feetY, graceLeft) exists in both FallService versions (r2 279-301; fix round 3 left Debug unchanged).
  - GAMEPLAY, GRACE_WAIT_SLACK, waitFor, waitFrames and PLAYER_SETTLE_SECONDS are defined above the Crit section in both trees.
  - The new names (CRIT_GRACE_DEADLINE, critGraceLeft, airText) are unused in both.
  - Switch rule: GameplayHarness.Init returns with Gameplay.Enabled false (1695-1697), so nothing in the patch runs then.
- Conventions:
  - --!strict and the final return are kept.
  - No Config change. The only new numbers are rows (SpawnGraceSeconds), existing constants (GRACE_WAIT_SLACK, PLAYER_SETTLE_SECONDS, CRIT_LIFT_STUDS), and the free-fall formula that dropFrom and liftInGrace already use.
  - StyLua and Selene are clean in memory on both trees.
- Not confirmed (needs the Studio rerun of t170Mark { mark = "Crit" }):
  - the server's catch-up lag L for the player's root after a server PivotTo in this session;
  - whether stale client packets bounce the server's copy back to the floor;
  - the server's receive rate for the player's physics (vy=0 samples);
  - the player's LoadCharacter time s (the existing control ground reason bounds it);
  - why Humanoid.FloorMaterial still reads the floor 0.08 s into the rise (fix4-kh's area).

WAITING ON AIDEN:
- None

FIX ORDER: #1, applied onto fix round 3's GameplayHarness once that round lands. Its edits key on text that fix round 3 left unchanged, verified on its current copy. The Game Master then reruns C170 Crit with fix4-kh's KnockbackHold, and reruns KnockBot, KnockPlayer and SprintHit for the hold.

VERDICT: NEEDS FIXES
