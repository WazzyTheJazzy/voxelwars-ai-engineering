=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 ("Heavyweight Harvest" on Roblox; live v686 = Drop 4.1.3 "The fair's people"), Drop 4.1.4 "Marmalade's rounds", step 4: the code review (report 212)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/212-luau-reviewer-cat-rounds.md (this is the text for the GM to file. I wrote no report file and committed nothing.)
Architecture: reports/v2/206 (LUAU-SCRIPTER CONTRACT), art/board-cat/marks.json and index.html, reports/v2/209, 210 (read in full), 211, architecture-v2-drop5.md GM decisions 55-62, reports/v2/205c item 8a, buglist #110 and #111, reviews 202 and 202b
Task: review the eight scripts of Drop 4.1.4 and judge the gate. The mirror is at 80b5094, compared with d8dcbd3 (live v686's code). CatRules and StallCat are new; FairLife, FolkTalk, ActionBubble, FairClient, Content and Balance changed. The drop is client and config only.
Scope: MEDIUM — 6 scripts read in full (6,581 lines: CatRules 1,069, StallCat 845, FairLife 1,533, FolkTalk 1,205, ActionBubble 1,525, FairClient 404). Content (+248/−2) and Balance (+89/−5) were read as their whole 4.1.4 diffs, plus every consumer of the new keys and the asserts. 19 integration points checked. Out of scope: the other 47 scripts (byte-identical to d8dcbd3), the world and the heart's look (209, 211), and anything that needs a drawn viewport.
Completeness: every in-scope script read to its last line, and the counts match. Studio equals the mirror for all eight (Edit read, djb2 over Source). The place holds 55 scripts at a djb2 sum of 115,529,400,607, as 210 says.

| Script | Bytes | Lines | djb2 |
|---|---|---|---|
| Shared.CatRules | 40,879 | 1,069 | 2778274148 |
| Client.StallCat | 30,944 | 845 | 399725885 |
| Client.FairLife | 58,396 | 1,533 | 526752568 |
| Client.FolkTalk | 46,526 | 1,205 | 2779888715 |
| Client.ActionBubble | 58,181 | 1,525 | 3243313750 |
| FairClient (LocalScript) | 15,789 | 404 | 3260247166 |
| Config.Content | 91,557 | 2,554 | 3848063940 |
| Config.Balance | 36,648 | 793 | 4000302063 |

Play session: none.
- I made Edit reads only. get_studio_state read Edit, and DevPlayLock was nil at every check.
- I fronted and resized no window.
- Studio drew 0 RenderStepped frames in 1 s in Edit.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- reports/v2/gate-d414-code1.json: 55 files, blocking 0, findings []. Every family is at 0:
  - remote-audit: 9 handlers and 10 callers, unchanged;
  - exploit-lint;
  - content-lint: CatBell 9113849445 passes C3;
  - schema-guard: v3, unchanged;
  - Selene and StyLua.
- What the gate cannot see is runtime logic, timing and frame order. That is all this drop is: it holds no remote, DataStore write, purchase or unverified asset for a gate to flag. The three issues below are of that kind. None is a gate finding, and the fixes keep the gate clean: my trial build of all three passes StyLua 2.5.2 --check and Selene 0.29.0 with the game's configs.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 2)

#1 [MEDIUM]: Marmalade's slow blink can never happen
Location: StarterPlayer.StarterPlayerScripts.Client.StallCat
- :434-446 (stepBlink), :144-149 (its state) and :517-522 (restOverlays). Mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/StallCat.luau, same lines.
- The values involved: Balance.Cat.WatchSeconds = 4 (Balance:730) and BlinkEverySeconds = { 8, 14 } (Balance:749).
Expected:
- 206's contract: "Slow blink every 8-14 s while CatWatching".
- The board: he watches you within 12 studs, and "while he watches, a slow blink every 8 to 14 seconds".
- 210 #3 asks the playtester to see him blink while he watches.
Actual:
- stepBlink drops its timer on every frame where `watching` is false.
- `watching` comes from stepGlance's 4.1.3 spells: true for Cat.WatchSeconds (4 s), then false for LookAwaySeconds (3-6 s), and round again.
- Each watch spell sets `_blinkAt = now + 8..14`, and the spell ends 4 s later, which clears it. So `now >= blinkAt` is never reached.
- I replayed the same spell and blink logic at 60 Hz with the player standing in range for 300 s:
  - as shipped: 0 blinks;
  - with the replacement below: 24 blinks, one per 12.5 s on average.
  - The replay is scratchpad\r212\blink-sim.mjs.
Impact: the slow blink never shows. It is one of the board's answers to a player who stops by the stall (principle 3: "his glance and a slow blink"), and 210 #3's blink check will fail. Nothing else is affected.
Fix: luau-scripter — in StallCat only; Balance is unchanged. Three blocks:
- Run the blink timer while the player is in his glance range. That is `_inRange`, which stepGlance sets earlier in the same frame.
- Start a due blink only while he watches. A blink that comes due during a look-away waits for his next look.
- Let a started blink run its BlinkSeconds out.
- Clear the new `_blinkUntil` in restOverlays.
The indentation is tabs. The exact blocks also sit in my trial build (see FIX ORDER).
Current code (:144-149):
```lua
-- the glance, the blink, the flick and the yield (Near only)
local _glance = 0
local _inRange = false
local _watching = false
local _spellUntil = 0
local _blinkAt: number? = nil
```
Replacement code (complete function or block, paste as-is):
```lua
-- the glance, the blink, the flick and the yield (Near only)
local _glance = 0
local _inRange = false
local _watching = false
local _spellUntil = 0
local _blinkAt: number? = nil -- the next slow blink is due; its timer runs while you are in range
local _blinkUntil = 0 -- a blink under way keeps his eyes shut until this os.clock()
```
Current code (:434-446):
```lua
-- A slow blink every Cat.BlinkEverySeconds while he watches, his eyes shut for BlinkSeconds.
local function stepBlink(watching: boolean, now: number): boolean
	if not watching then
		_blinkAt = nil
		return false
	end
	local blinkAt = _blinkAt
	if blinkAt == nil or now >= blinkAt + Cat.BlinkSeconds then
		blinkAt = now + between(Cat.BlinkEverySeconds)
		_blinkAt = blinkAt
	end
	return now >= blinkAt
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- A slow blink every Cat.BlinkEverySeconds while you are in his range (the board: he watches you
-- within GlanceStuds, and while he does, a slow blink every 8 to 14 s), his eyes shut for
-- BlinkSeconds. The timer runs while _inRange (stepGlance's, this frame), not per watch spell: a
-- spell lasts Cat.WatchSeconds, shorter than the gap, so a timer restarted with each spell never
-- came due (review 212 #1). A blink shows only while he looks at you (one due while he looks away
-- waits for his next look), and one under way runs its BlinkSeconds out.
local function stepBlink(watching: boolean, now: number): boolean
	if now < _blinkUntil then
		return true
	end
	if not _inRange then
		_blinkAt = nil
		return false
	end
	local blinkAt = _blinkAt
	if blinkAt == nil then
		_blinkAt = now + between(Cat.BlinkEverySeconds)
		return false
	end
	if watching and now >= blinkAt then
		_blinkUntil = now + Cat.BlinkSeconds
		_blinkAt = _blinkUntil + between(Cat.BlinkEverySeconds)
		return true
	end
	return false
end
```
Current code (:517-522):
```lua
-- Off the Near tier the overlays rest at once.
local function restOverlays()
	_glance, _inRange, _watching, _blinkAt = 0, false, false, nil
	_swing, _flickFrom, _seated = 0, nil, false
	_yieldAxis, _yieldAmount = nil, 0
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- Off the Near tier the overlays rest at once.
local function restOverlays()
	_glance, _inRange, _watching, _blinkAt, _blinkUntil = 0, false, false, nil, 0
	_swing, _flickFrom, _seated = 0, nil, false
	_yieldAxis, _yieldAmount = nil, 0
end
```
Why this is safe:
- The only caller is unchanged: `setEyes(pose.eyesShut or stepBlink(watching, now))` (StallCat:772). It runs after stepGlance has updated `_inRange` for this frame.
- Pip's strokes still win, through `pose.eyesShut or ...`.
- The Mid tier, the Far tier and reduced motion all reach restOverlays, which ends a blink under way.

#2 [LOW]: CatBell plays in the Moments group (210 #5)
Location: StarterPlayer.StarterPlayerScripts.Client.Sfx:35-51 (GROUP_OF). Mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/Sfx.luau, same lines.
Expected: Sfx's own rule (Sfx:34) is that GROUP_OF holds "each key that is not a moment sound". The stall yard's other world-life one-shots, CartWheels and Restock, are in World, and so are Claps.
Actual: CatBell has no row, so it gets DEFAULT_GROUP "Moments" (volume 1.0), the group of the weigh-in, ribbon and goal sounds.
Impact: the bell follows the moments mix instead of the world mix (World is 0.9 today), and a later retune of either group moves it the wrong way. My answer to 210 #5 is yes: it belongs in World. Decision 55's audition and Balance volume 0 are unaffected.
Fix: luau-scripter — add one row to GROUP_OF straight after `	Claps = "World",`:
`	CatBell = "World", -- Drop 4.1.4: Marmalade's collar bell at the stall (StallCat), world life`
`	Claps = "World",` occurs once in Sfx, so the edit is a plain string-find. This puts Sfx in the change set (9 scripts).

#3 [LOW]: The outing-window check does not cover Pip's beat
Location: ReplicatedStorage.Shared.CatRules:659-692 (compileAll) and :734 (cycle's slack). Mirror: src-mirror/ReplicatedStorage/Shared/CatRules.luau, same lines.
Expected: 206 says "every outing lies in u 22..62", and its "With Pip" column counts Pip's part. StallCat's header promises that a config problem stops init with one warning.
Actual:
- compileAll's check and cycle's slack measure timeline.duration, which is the cat's timeline only.
- Pip's beat ends at landedAt + pipSeconds: today 8.571 s after the cat lands, 0.164 s before the cat's last segment ends at 8.736 s. 210 measured 8.59 and 8.76.
- His beat starts to outlast the cat once Pip.TurnSeconds plus the lane walk exceeds 2.0 s. At 3.5 studs/s over the 5.2-stud lane, that is TurnSeconds above 0.514.
- That is exactly the tuning 210 #1 and buglist #111 propose if the moved lane's longer steps look quick. Nothing would then check that his beat stays inside the window.
Impact:
- None today.
- After such a tuning, Pip could still be walking home past u 62, by the excess. The cart's yard time starts near u 67, so his wave at the cart would need more than 5 s of excess to be skipped.
- So this is an assert gap, not a visible fault.
Fix: luau-scripter — measure an outing as whichever ends later, the cat's timeline or Pip's walk home, in both compileAll's check and cycle's slack. With today's Balance every outingSeconds equals duration, so every client draws exactly today's schedule.
Current code (:659-692):
```lua
-- Every round's timelines over the marks (pet ones only while Pip can come), and every problem:
-- a round that does not compile, or an outing longer than Cat.OutingWindow.
function CatRules.compileAll(marks: { [string]: Mark }, withPip: boolean): (Plans, { string })
	local plans: Plans = {}
	local problems: { string } = {}
	local window = Cat.OutingWindow[2] - Cat.OutingWindow[1]
	for _, route in Content.CatRoutes do
		local plain, problem = CatRules.compile(route, false, marks)
		local withPet: Timeline? = nil
		if withPip and plain then
			withPet, problem = CatRules.compile(route, true, marks)
		end
		if plain == nil or problem then
			table.insert(problems, route.id .. ": " .. tostring(problem))
		else
			plans[route.id] = { plain = plain, pet = withPet }
			for _, timeline in { plain, withPet } :: { Timeline? } do
				if timeline and timeline.duration > window then
					table.insert(
						problems,
						string.format(
							"%s%s lasts %.2f s, more than Cat.OutingWindow's %.2f",
							route.id,
							if timeline.pet then " with Pip" else "",
							timeline.duration,
							window
						)
					)
				end
			end
		end
	end
	return plans, problems
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- The seconds from an outing's start until both are done: his timeline, or Pip's walk home when it
-- ends later (review 212 #3), so the window check and the draw cover Pip's beat too. With today's
-- Balance Pip is home 0.16 s before the cat sits, so this is the timeline's duration.
local function outingSeconds(timeline: Timeline): number
	return math.max(timeline.duration, timeline.landedAt + timeline.pipSeconds)
end

-- Every round's timelines over the marks (pet ones only while Pip can come), and every problem:
-- a round that does not compile, or an outing (Pip's beat included) longer than Cat.OutingWindow.
function CatRules.compileAll(marks: { [string]: Mark }, withPip: boolean): (Plans, { string })
	local plans: Plans = {}
	local problems: { string } = {}
	local window = Cat.OutingWindow[2] - Cat.OutingWindow[1]
	for _, route in Content.CatRoutes do
		local plain, problem = CatRules.compile(route, false, marks)
		local withPet: Timeline? = nil
		if withPip and plain then
			withPet, problem = CatRules.compile(route, true, marks)
		end
		if plain == nil or problem then
			table.insert(problems, route.id .. ": " .. tostring(problem))
		else
			plans[route.id] = { plain = plain, pet = withPet }
			for _, timeline in { plain, withPet } :: { Timeline? } do
				if timeline and outingSeconds(timeline) > window then
					table.insert(
						problems,
						string.format(
							"%s%s lasts %.2f s, more than Cat.OutingWindow's %.2f",
							route.id,
							if timeline.pet then " with Pip" else "",
							outingSeconds(timeline),
							window
						)
					)
				end
			end
		end
	end
	return plans, problems
end
```
Current code (:734):
```lua
	local slack = math.max(0, window[2] - window[1] - timeline.duration)
```
Replacement code (complete function or block, paste as-is):
```lua
	local slack = math.max(0, window[2] - window[1] - outingSeconds(timeline))
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385, unchanged. The drop touches no purchase path and adds no client PurchaseFinished handler; the only PurchaseFinished use in the place is the server's pass handler at MonetizationService:386.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:385
- PolicyService: not applicable, no paid random or trading. The round's draw is an invisible, cosmetic pick that pays nothing.
- Free text between players: none. The place holds 0 TextBoxes, and this drop adds no text: no Lines or Copy rows, and no label on the cat or the heart.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed; the drop is client-local presentation.

VERIFIED CORRECT:
- Security:
  - The diff from d8dcbd3 to 80b5094 touches 8 client and config files plus the manifest. It adds no remote, handler, server script, DataStore call or purchase path.
  - Every hook is a local attribute, written only on change (ClientState.setHook).
  - DevCatOffset and DevCatForce are read only when RunService:IsStudio() (StallCat:639, :656), from the client-made Workspace.ClientFx.Cat.
  - CatRules is pure, holds nothing sensitive, and no server script requires it.
- Data: no DataStore and no saved data. Schema v3 is unchanged (schema-guard 0).
- Memory and lifecycle:
  - StallCat makes no connection. Its only deferred work is each heart's two task.delay closures, guarded by a use counter (StallCat:573-586).
  - FairLife adds one PreSimulation connection and one walk track, once, at init (setupKeeperBeat :1246-1293). The step is pcall'd and warns once.
  - The clone, the two heart anchors and the track live for the session; StarterPlayerScripts never re-run. The drop has no player-keyed table.
  - The 4.1.3 cat is gone from FairLife: no findCat, stepCat, poseCat, CAT_PATH, GuiService, between or reducedMotion is left, and Selene's 0 rules out a dangling global.
- Cross-system:
  - The world:
    - Studio's 21 CatMarks are Attachments carrying MarkId.
    - Their positions and yaws equal marks.json.
    - None is also tagged FolkMark, and none sits under a ShowWhen dressing piece.
  - Every MarkId that the hops and Content.CatRoutes use exists in the world.
  - Content.CatRoutes equals marks.json's routes step for step, with weights 5/2/3.
  - Assets.People.Marmalade: 8 unions, PrimaryPart Body and the 7 pivots RIG names, with no tag. FairFolk.init asserts that the Assets.People templates carry no tag.
  - Assets.Ui.CatHeart has its Heart CanvasGroup and PopScale, and Assets.Fx.DirtPuff exists.
  - StreamingEnabled is false, so init sees every mark.
  - Only FairLife (Pip) and FairFolk write any `.Transform`. FairFolk.hubRigFor adopts Role Fairgoer only, and FairLife.release refuses the keeper, so nothing else writes Pip's joints.
  - Sfx.playAt and Fx.tween/burst match their call sites. Fx.tween returns a Tween; Fx.burst draws from Fx's own pool.
- Conventions:
  - `--!strict` is line 1 of all eight (read in Studio).
  - Only task.delay is used: no wait, spawn, delay, loadstring or TODO in the eight.
  - Instance.new comes before .Parent (the heart anchors, the KeeperWalk Animation).
  - Tunables live in Balance.Cat and Content rows; engineering constants are named UPPER_SNAKE.
  - One pure shared module (CatRules) and one client module (StallCat).
- Point 1, determinism:
  - n = floor(t/75) and u = t − 75n (CatRules:697-700), with t = GetServerTimeNow(). The offset is added in Studio only.
  - Random.new(Cat.Seed + n) makes three NextNumber() calls in a fixed order (:706-742). The seed is an integer, and Content says to append routes, never reorder them.
  - poseAt and pipAt are pure functions of u. The gait's phase is studs walked divided by the stride, not something integrated per frame, so a late joiner and any frame rate see the same cat.
  - Events fire on crossings (landing.at in (last, tau], at most 0.25 s late). Nothing is replayed after a join, a tier change, a new cycle or a clock that went back.
  - The local overlays ease with dt-exponentials, which do not depend on frame rate.
  - Floats: u can come out about −1e-7 just under a multiple of 75. That gives tau < 0, so the seat pose shows — the same as the cycle's start.
  - Outings end by u 62 (slack clamped at 0, plus compileAll's assert), so every cycle boundary falls in at least 13 s of seat.
  - Restocks (os.time() // 300, ShopService:96) and the weigh-offs (150 + 600k) both fall on cycle boundaries.
  - Bad keys:
    - The asserts at StallCat:793 and :814 throw inside FairClient.start's pcall (FairClient:149-157). That gives one warning ("FairClient: StallCat did not start: ..."), and steps() drops StallCat from the render list.
    - The asserts run before the clone, the hearts and any keeperPet call, so the result is no cat, no hearts, and Pip at home.
    - A Cat key that is nil fails inside the same pcall.
    - A nil key read only per frame fails inside runSteps' pcall: one warning, no spam.
    - One exception: a removed Balance.Cat.Pip table would fail FairLife's require at module scope (STROKE_JOINTS, FairLife:192-211) and stop FairClient's boot. Strict typing and the first boot would catch that edit, so it is not an issue.
- Point 2, cost:
  - Near (StallCat:767-774):
    - one poseAt a frame, plus one still look-ahead in stepYield when you are within 1.6 studs of his way;
    - one BulkMoveTo of 8 parts, only when a part moved more than 1e-4 (draw :386-398);
    - one WorldToViewportPoint;
    - 7 attribute reads.
  - Mid: a pose every frame, and one still-legged BulkMoveTo a second. A tier change draws at once.
  - Far: nothing is drawn, but one pose (with gait), one distance, keeperPet(nil) (a no-op once he is home) and 7 attribute reads still run each frame. That is bounded and small, about 5 tables and 30 CFrames a frame at most. I estimated it and did not measure it. Optional, not an issue: use still = true outside Near.
  - Nothing creates an Instance per frame:
    - 2 pooled hearts with 3 tweens per stroke;
    - Fx's pooled bursts;
    - Sfx's 6 pooled spots.
  - At most 2 hearts show at once: sendHeart takes a free entry, else the oldest.
  - Pip:
    - he is PivotTo'd only when his frame moved more than 1e-3 (FairLife:1189), and not at all during the 3.3-s stroke;
    - his 4 joint writes happen only while lean > 0, plus one restore frame.
- Point 3, degrading quietly:
  - No template: an early return (StallCat:796), nothing said, and onRender returns at its first line.
  - The legacy Hub.SeedStall.Marmalade: one warning, then he stays out (:799-805). It is absent in Studio now, parked in ServerStorage.D414Stage.
  - A missing hop or route mark: one warning. A MarkId tagged twice: one warning per id.
  - No KEEPER_ marks, or no keeper: no pet timelines, silently.
  - A missing part or pivot: the clone is destroyed, with one warning.
  - No CatHeart, or no CanvasGroup or UIScale in it: no hearts, or no fade or pop, silently.
  - No CatBell row: Sfx warns once.
  - A missing stroke joint: Pip walks to the cat but does not stroke, with one warning (FairLife:1279-1284).
  - Each FairClient init and render step is pcall'd on its own, so one failure never breaks the others.
- Point 4, Pip:
  - stepStroke (FairLife:1218-1244) is FairFolk.stepHead's bookkeeping (FairFolk:703-723), line for line:
    - base is the stored base while the joint still holds our last write, else the Animator's fresh Transform;
    - it writes base * turn, and stores the Transform as the joint holds it;
    - it skips EvaluationThrottled frames;
    - it restores base once when the lean returns to 0.
  - The lean eases in and out over Motion.SettleSeconds (CatRules:949-963). On the way, the shoulder and elbow pass through Lift (0.3) and Over (0.65) (leanTurn :1201-1211), continuous at both ends.
  - Being in PreSimulation costs the arm one frame of lag behind the PivotTo, while he stands still.
  - keeperBusy is `_keeperBeat ~= nil`, from his first turn until keeperPet(nil). The only thing it closes is keeperWave (:896-901). say and tryLine never check it, so his lines play, and their bubbles and headClear follow his Head.
  - Far and reduced motion send him home at once, and the beat resumes where it stands (no catch-up).
  - FolkBadge is parented to, and adorns, his Head.
  - StrawHat is an unanchored Handle on an AccessoryRigidConstraint to Head.HatAttachment.
  - The rig is one kinematic assembly: HumanoidRootPart is anchored and every AnimationConstraint has IsKinematic true (read in Edit). A client PivotTo therefore carries the hats along, and nothing replicates over it.
  - Halloween, traced in my head:
    - SeasonService re-parents SeasonParked.CostumeHat (ParkedFrom Map/Hub/People/Keeper) without moving it. It carries no joint while parked.
    - The engine attaches it to the Head on the server; 205c saw this in play.
    - It reaches the client with its joint, so the client's solver holds it to his Head wherever the beat has him, even if the flip lands mid-beat.
    - FairLife's DescendantAdded puts it in his fades and refits the badge 0.5 s later.
    - No dressing piece lies on the cat's routes; I read every SeasonParked box.
  - The ShopPrompt on the Counter and the host's logic are untouched.
  - 210 #1 / buglist #111: I see no code-side cause.
    - keeperPet stands his feet exactly on the marks.
    - pipAt faces him along the lane (yaw 180 going, 0 back), which puts a hand on the counter side by geometry.
    - He turns at both lane ends in his Idle (speed 0), and the walk is let go 0.2 s before each end.
    - With the lane 2.10 studs behind the counter and his 2.41-stud reach, the 0.31 overlap follows from the marks alone. At x −42.6, his step from home clears by about 0.19 at its end (geometry, his Idle reach).
    - The world fix is right. Apply #3 before raising Pip.TurnSeconds with it.
- Point 5, #110:
  - The start of a line:
    - say() runs in an input event (press, E, world tap), in a render step before ActionBubble (FairFolk's reactions), or on Heartbeat (onSecond).
    - The next ActionBubble.onRender therefore sees the card. offer() is nil for the speaker (`_current`), or for everyone after a request (`_currentRequested`).
    - So leaveHello marks `_leaving`. FolkTalk.onRender, the very next step, then runs yieldHello, which calls clearHelloFrom, which hides the holder at once where it meets the card. All of this happens before the frame is drawn.
    - The `largest` footprint is FolkSay's own maximum. Card is AutomaticSize XY around a 260-wide Label whose UISizeConstraint max is 260 x 60, with the padding inside the Label (read in Edit).
  - The end of a line:
    - Say hello returns for the speaker only after the leave's Completed sets Enabled false: cardShowsFor holds the speaker, and `_currentRequested` holds everyone after a request.
    - `_currentRequested` always clears, through the token-guarded Completed, a new say(), or the no-pop path.
    - A new say's popIn that cancels the leave fires Completed with an old token, so the cancelled leave changes nothing.
  - The silent returns are unchanged:
    - the line's first-frame noteAnswered;
    - activateOffer's `_answeredPrompt`;
    - tapped's noteAnswered.
  - All the listed cases hold:
    - TagHello on its Right, Left and Top docks. The Top dock sits inside a badged card's footprint, which reaches down to the plate's bottom.
    - HelloFloat at the tag's anchor.
    - A walker: yieldHello reruns every frame the card draws.
    - The world tap, the press and E.
    - A person with no line: a wave, no card, and the cooldown's quiet return.
  - clearHelloFrom bumps `_helloToken`, so the leave's pending hide does nothing, and popHello clears `_leaving`. helloRect stays nil while a holder leaves (H7).
  - 202 #1 holds: the render order runs FairFolk, then ActionBubble, then FolkTalk, then Hud. StallCat runs before all of them, so Pip's badge is projected where he stands this frame.
  - 202 #2 holds, and FolkTalk:735 extends it.
  - 207's observation 5 is unchanged.
- Point 6, FairClient:
  - CatRules is waited for before any require (SHARED_NAMES).
  - The "Cat" folder is made before init (CLIENT_FX_FOLDERS).
  - StallCat starts after FairLife (:210-212), and its render step runs after FairLife's (:343).
  - The Heartbeat fallback runs the same list (:395-398).
  - ModulesStarted counts 28 starts. The LoadingScreen only needs it above 0 (LoadingScreen:989-996).
- Point 7, Content:
  - CatRouteById asserts unique ids (:2487-2492).
  - The Attributes uniqueness assert (:2494-2505) covers all nine new names.
  - Tags has no uniqueness assert, and had none before. CatMark is unique among its 10 tags by inspection.
  - CatPoses uses the seven CatRules.JOINTS names, and CatGait names all four legs.
- Point 8, kid safety and the Minimal label:
  - No text is added.
  - Hearts come at about 0.9 a second, each rising and fading over 1.2 s. After #1, he blinks for 0.6 s every 8-14 s.
  - Nothing flashes near 3 Hz. The friendly pixel heart is affection for a petted cat.
  - Nothing is paid or timed.
- Point 9, CatBell: World. See #2.
- Not confirmed. These are for roblox-playtester with a drawn viewport; Studio drew 0 frames at my check.
  - 210 #3's Near list, plus #1 after its fix: within 12 studs of him on his seat, CatWatching should be true, and Eyes.UsePartColor true for 0.6 s within about 8-20 s.
  - 210 #4: 205c's K.geo at both ends of a line, for TagHello on each dock and for HelloFloat. 0 overlapping frames are expected.
    - One residual: the card's Back Out pop can exceed its unscaled footprint by about 5% for a frame or two.
    - If K.geo counts an edge frame, grow clearHelloFrom's test by Balance.RowYield.MarginPx (Hud's rule).
  - The Halloween flip during a beat: set DevHooks Season Clock past the boundary while KeeperPet is "Stroking", then check that the hat is on his Head and the badge refits.
  - Two look-pass notes, not faults:
    - In Mid (60-150 studs, on screen), he moves once a second and can hang mid-hop for up to a second.
    - Pip goes home in Far, so crossing 150 studs during a beat moves him at once.
  - Studio's strict Script Analysis of the eight; no analyzer is available here.
  - For the preflight: ServerStorage.D414Stage (209's parked cat, 7 descendants) is the GM's to clear. AgentHelpers is absent.

WAITING ON AIDEN:
- None

FIX ORDER:
1. #1, the MEDIUM: StallCat only.
2. #3: before anyone raises Pip.TurnSeconds for #111.
3. #2: any time.
After one install: mirror, gate, then a FOCUSED re-review of StallCat (plus CatRules and Sfx if they ride along).

My trial build applies exactly these blocks to 80b5094's files, in scratchpad\r212\build\src-mirror\:

| File | Before (bytes, djb2) | After (bytes, lines, djb2) |
|---|---|---|
| StallCat | 30,944, 399725885 | 31,726, 859, 4141766137 |
| CatRules | 40,879, 2778274148 | 41,344, 1,076, 2796896091 |
| Sfx | 7,476, 4177491668 (equal to Studio) | 7,571, 243, 3766431486 |

All three pass StyLua 2.5.2 --check and Selene 0.29.0. The scripter can compare the applied Sources against them.

VERDICT: NEEDS FIXES
