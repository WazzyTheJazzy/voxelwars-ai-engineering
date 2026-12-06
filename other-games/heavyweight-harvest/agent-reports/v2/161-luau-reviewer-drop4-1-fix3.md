=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", fix round 3 re-review (review 161, covering reports 160, 160b and 160c)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/161-luau-reviewer-drop4-1-fix3.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (decisions 28-32; inputs: report 154 #1-#2, report 155 #19-#20, report 159 section 6)
Task: Focused re-review of fix round 3 at e7ea24e, plus GM-1 (the Asked turn must hold for its line). The round covers:
- 160: the walk at Movement priority, the badge stepping aside under a bubble, the rim splash, the edge chains;
- 160b: walkers greet with their head;
- 160c: a tapped walker answers with its head; canAnswer.
Scope: MEDIUM — 6 scripts changed: FairFolk 1911, FairLife 1088, FolkTalk 573, GrowerBeds 646, Season 773 and Content 2277 lines (7,268 in all).
- Every hunk of `git diff 8c33996 e7ea24e` was read, with its whole function and the functions it calls or is called by.
- Content.FolkRoutes was parsed in full and compared by script.
- 11 integration points checked:
  1. ActionBubble's use of the provider (unchanged, 38873/3652959671);
  2. FolkTalk.talkTo's turnToward and play calls;
  3. every requestTurn and TURN_RANK caller (notice, gatherTurns, onWatch, turnToward);
  4. every emote caller (wave, gesture, cheerAll ×4, onTend, play);
  5. every writer of badge.Enabled (FairLife setVisible and badgeAside; FairFolk setAlpha);
  6. ClientState.PrizeBedRefs;
  7. GrowerBeds' Bed type;
  8. FolkRules.configProblems' route rules;
  9. the 83 FolkMarks in Edit;
  10. the camera occlusion mode;
  11. BubbleChatConfiguration in Edit.
- Out of scope: the server (byte-identical since 913f539: git diff empty) and the 47 unchanged scripts.
Completeness: every changed line was read, and every changed script to its last line: FairFolk 1910 `return FairFolk`, FairLife 1087, FolkTalk 572, GrowerBeds 645, Season 772, Content parsed through FolkRouteById. The rest of each file is byte-identical to the text reviewed in 147, 153 and 157 (the diff has no other hunk). The counts match:
- Studio's Edit inventory is 53 scripts with djb2 sum 110,374,718,578. That equals the mirror manifest at e7ea24e (53 files, 35,471 lines) and decision 32.
- Each changed file's bytes and djb2 equal decisions 30-32 (bytes/djb2):

  | File | Bytes | djb2 |
  |---|---|---|
  | FairFolk | 68261 | 735780735 |
  | FolkTalk | 22414 | 1726931828 |
  | FairLife | 39083 | 828428051 |
  | GrowerBeds | 23653 | 1456831618 |
  | Season | 28788 | 2823962431 |
  | Content | 79759 | 2980690801 |

- Balance is unchanged (28865/2606335776).
- `--!strict` is on line 1 of all seven.
Play session: none. get_studio_state read Edit, and I started no session.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (reports/v2/gate-d41-fix3c.json: 2026-10-17T04:44:52Z, 53 files, 0 findings, 0 blocking)

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 2)

#1 [MEDIUM]: GM-1 — a standing person's own notice glance replaces the Asked turn, so it turns away about 3 s before its line ends
Location: StarterPlayer.StarterPlayerScripts.Client.FairFolk:212-214 (TURN_RANK), 1218-1221 (notice's guard), 1525-1534 (turnToward)   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairFolk.luau:213)
Expected: decision 32 says the Asked turn holds for its line. FolkTalk.talkTo (381-401) asks turnToward for holdSeconds(text), or for Folk.GlanceSeconds with its Wave.   Actual: TURN_RANK gives Asked and Glance the same rank, 1, and requestTurn (571-595) lets a request replace any turn of its own rank. The chain:
1. The Asked turn faces the person toward the player.
2. On the next onSecond, notice() sees the player inside GlanceStuds and the cone.
3. Its guard (1219) only stops a turn ranked above Glance, so it requests a Glance (1223).
4. That Glance replaces the Asked turn and holds only GlanceSeconds (1.8 s).
5. notice also plays wave() (1224), sets LastNotice (1225) and calls sayNotice (1226) while the person is still answering.
160c (c) shows it on bert: his notice fired 0.8 s after the press, his notice Wave played at 99.25, and his 5.95-s Asked hold was replaced.
Impact: a person the player spoke to looks away mid-line. A tap with no line to give (its Wave goes through FairFolk.play, which sets neither lastWaveAt nor the fair-wide _lastFolkWave) can also get a second Wave a second later. This is the player's one direct interaction with the fair's people.
Fix: luau-scripter — make three edits, all in FairFolk:
- rank Asked above Glance (Glance 1, Asked 2, Watch 3, Gather 4), so the notice's existing guard skips the whole notice while an Asked turn runs;
- have turnToward count the tap as the person's glance (lastGlanceAt), so the notice does not re-greet the player right after the answer;
- update the guard's comment.
Current code, edit A (lines 212-214):
```lua
local TURN_GLANCE, TURN_WATCH, TURN_GATHER, TURN_ASKED = "Glance", "Watch", "Gather", "Asked"
local TURN_RANK: { [string]: number } =
	table.freeze({ Asked = 1, Glance = 1, Watch = 2, Gather = 3 })
```
Replacement code, edit A (paste as-is):
```lua
local TURN_GLANCE, TURN_WATCH, TURN_GATHER, TURN_ASKED = "Glance", "Watch", "Gather", "Asked"
-- A turn request replaces a turn of its rank or below: the player's own request (Asked) holds over
-- the person's notice glance for its line (review 161 #1); a landing and the gathering still win.
local TURN_RANK: { [string]: number } =
	table.freeze({ Glance = 1, Asked = 2, Watch = 3, Gather = 4 })
```
Current code, edit B (lines 1218-1221, in notice):
```lua
	local turn = person.turn
	if turn and TURN_RANK[turn.kind] > TURN_RANK[TURN_GLANCE] then
		return -- the gathering and a landing keep their faces
	end
```
Replacement code, edit B (paste as-is):
```lua
	local turn = person.turn
	if turn and TURN_RANK[turn.kind] > TURN_RANK[TURN_GLANCE] then
		return -- the player's request (its line), the gathering and a landing keep their faces
	end
```
Current code, edit C (lines 1525-1534):
```lua
-- Turns a standing person to face point for seconds, then back (another module's beat). A walker
-- answers with its head toward the player instead (decision 31), held for Motion.SettleSeconds +
-- seconds and past Folk.GlanceRepeatSeconds.
function FairFolk.turnToward(person: Person, point: Vector3, seconds: number)
	if walksNow(person) then
		answerHead(person, os.clock(), seconds)
		return
	end
	requestTurn(person, TURN_ASKED, point, seconds, nil)
end
```
Replacement code, edit C (complete function, paste as-is):
```lua
-- Turns a standing person to face point for seconds, then back (another module's beat): an Asked
-- turn, which outranks the person's own notice glance, so it holds for the line (review 161 #1),
-- and counts as that glance: Folk.GlanceRepeatSeconds runs from it, so no notice re-greets the
-- player right after the answer. A walker answers with its head toward the player instead
-- (decision 31), held for Motion.SettleSeconds + seconds and past Folk.GlanceRepeatSeconds.
function FairFolk.turnToward(person: Person, point: Vector3, seconds: number)
	local now = os.clock()
	if walksNow(person) then
		answerHead(person, now, seconds)
		return
	end
	person.lastGlanceAt = now
	requestTurn(person, TURN_ASKED, point, seconds, nil)
end
```
Why the rank and not a notice() condition: the rule then lives where turns compete (requestTurn), so a later Glance source cannot break an Asked turn either. notice's existing guard (1219) then covers Asked with no new branch. TURN_RANK's only readers are requestTurn (579) and that guard.
Safe for every other turn kind:

| Turn or beat | After the fix | Same as before? |
|---|---|---|
| Gather (rank 4, gatherTurns 1290, the ceremony's facing) | replaces Asked, Glance and Watch; Asked cannot replace it | yes |
| Watch (rank 3, onWatch 1482, a landing) | replaces Asked and Glance; Asked cannot replace it | yes |
| Glance (notice 1223, including a tender's look-up) | can no longer replace Asked; Asked still replaces a Glance | changed, as intended |
| Asked over Asked (a second tap after TapCooldownSeconds) | replaces | yes |
| Cheers, tend points, the ceremony's hop | emotes, not turns | untouched |

The notice during an Asked turn: no, its Wave and LastNotice should not happen. With edit A, notice() returns at its guard for the whole Asked turn (waiting for a slot, turning in, held, turning back). It returns before lastGlanceAt, the Glance, wave(), LastNotice and sayNotice. The reasons:
- the person is already answering, with its line or the tap's own Wave, so a notice Wave is a second greeting that nothing else gates;
- LastNotice is the hook for an unprompted notice;
- sayNotice would re-arm FolkTalk's notice for a speaker whose notice talkTo just reset (noticedAt = -math.huge, FolkTalk 397).
Edit C carries the same rule to GlanceRepeatSeconds after the tap. The person's next unprompted glance, wave and line then come on the usual B4/B5 cadence.

#2 [LOW]: the player's tend can pick a walking grower to cheer, and its Cheer no longer shows over the Movement walk
Location: StarterPlayer.StarterPlayerScripts.Client.FairFolk:1487-1504 (onPrize)   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairFolk.luau:1499)
Expected: no reaction should assume the walk and Idle share a priority (task item 1). The header (60-61) says the player's tend "cheers a grower within Folk.TendCheerStuds".   Actual: onPrize takes the nearest grower among shownPeople() (1499), walkers included. Since line 466, a walker's Cheer (Core) sits fully under its Movement walk; 160 #1 measured the same for Wave. So a rota grower walking within 30 studs of the player's bed takes the tend's one cheer and shows nothing, while a standing grower in reach would have shown it.
Record (1463) and Best's grower (1468) also reach walkers, but there only the walker's own cheer is lost, as decision 30 accepted for walkers' waves. Best's grower still says its line, so those two stay as they are.
Impact: now and then the daily tend gets no visible grower cheer. Cosmetic.
Fix: luau-scripter — pick the tend's grower from standers() (1431-1440) and say so in the comment. In the header, line 61's "cheers a grower" becomes "cheers a standing grower".
Current code:
```lua
-- The player's tend (PrizeTendsToday rising): a grower within Folk.TendCheerStuds cheers.
local function onPrize()
	if not ClientState.prizePublished() then
		return
	end
	local tends = ClientState.prize().tendsToday
	local before = _lastTends
	_lastTends = tends
	local root = ClientState.root()
	if before < 0 or tends <= before or root == nil then
		return
	end
	local grower = nearest(growers(shownPeople()), root.Position, 1, Folk.TendCheerStuds)[1]
	if grower then
		setHook(Attr.LastCheer, CHEER_TEND)
		cheerAll({ grower })
	end
end
```
Replacement code (complete function, paste as-is):
```lua
-- The player's tend (PrizeTendsToday rising): a standing grower within Folk.TendCheerStuds cheers
-- (a walker's Cheer, Core, would not show over its Movement walk; review 161 #2).
local function onPrize()
	if not ClientState.prizePublished() then
		return
	end
	local tends = ClientState.prize().tendsToday
	local before = _lastTends
	_lastTends = tends
	local root = ClientState.root()
	if before < 0 or tends <= before or root == nil then
		return
	end
	local grower = nearest(growers(standers()), root.Position, 1, Folk.TendCheerStuds)[1]
	if grower then
		setHook(Attr.LastCheer, CHEER_TEND)
		cheerAll({ grower })
	end
end
```

#3 [LOW]: badgeAside hides the badge even when bubble chat is off
Location: StarterPlayer.StarterPlayerScripts.Client.FairLife:370-375 (badgeAside)   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairLife.luau:373)
Expected: the badge steps aside only while a bubble shows (155 #19).   Actual: a missing BubbleChatConfiguration is already safe: 373 returns and the badge stays. A configuration with Enabled false is not covered. That is the state FairLife.init warns about ("the fair's people stay silent", 1075-1078). There, a DisplayBubble that does not error draws nothing, yet the badge goes for BubbleDuration + 0.5 s per line. This place has Enabled true and BubbleDuration 15 (Edit), so the bug is latent.
Impact: none in this place now. A fair whose bubble chat is off would also lose its name badges for 15.5 s per line.
Fix: luau-scripter — return early when `not config.Enabled` as well.
Current code:
```lua
local function badgeAside(npc: Npc)
	local badge = npc.badge
	local config = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
	if badge == nil or config == nil then
		return
	end
```
Replacement code (block, paste as-is):
```lua
local function badgeAside(npc: Npc)
	local badge = npc.badge
	local config = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
	if badge == nil or config == nil or not config.Enabled then
		return -- no bubble chat draws no bubble, so the badge stays
	end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385. The server is byte-identical. All three PurchaseFinished hits are in MonetizationService (9, 188, 386), and no client handler exists (Edit sweep).
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading (MonetizationService:13), and this round does not change that.
- Free text between players: none. The place has 0 TextBoxes (Edit sweep). This round adds no word players see: Content changed only FolkRoutes steps and one comment. S3's player bubbles are untouched.
- Client-supplied amount/reward/position/outcome: none. No remote and no handler (remote-audit 9 handlers, 10 callers), and a tap still sends nothing to the server.

VERIFIED CORRECT:
- 1. FairFolk, the walk (154 #1):
  - ensureTracks (444-469) loads the walk for template clones and adopted Hub rigs alike; adopted rigs skip only the NpcAnimations loop (449-462).
  - It sets AnimationPriority.Movement once, at load (466). That is the only Priority write in the place (grep), so Idle, Wave, Point and Cheer stay Core.
  - Starts and stops still fade: stepWalk (860-875) plays and stops the walk with TRACK_FADE_SECONDS (0.2), and Idle keeps looping underneath (startIdle 471-478). The brief ~0.15 dip during the fade is 160 #2, accepted in decision 30.
  - Nothing else assumes the two share a priority:
    - stopTracks (491-500) keeps Idle and the walk together;
    - wave() is called only in notice's standing branch (1224);
    - gesture (1230-1271) acts only on a person who is not moving;
    - onTend (1507-1513) acts only on a Tend pose;
    - FairFolk.play refuses a walker (1538-1543);
    - only the cheers reach walkers (#2).
- 2. FairFolk, walkers and taps (160b, 160c):
  - notice()'s walker branch (1206-1211) only calls glanceHead: no wave, no LastNotice and no sayNotice; the branch never had the last two.
  - walksNow (661-664) and headReaches (668-673) are headTarget's own tests, lifted out unchanged.
  - headTarget (678-691) returns what it did at 8c33996: its four early-out terms cover the old six (no player, the glance's end, not walking, not Near, beyond GlanceStuds, behind), still with `headUntil = 0`, and the bearing and the clamp are the same lines.
  - answerHead (653-657) is the tap's override of GlanceRepeatSeconds. glanceHead (642-649) cannot cut it short, because its 20-s gate starts at the answer's lastHeadAt.
  - On a walker, turnToward (1528-1534) gives answerHead, and play returns false. play's only caller is FolkTalk.talkTo (400).
  - canAnswer (1548-1554) is true for a standing person. For a walker it needs a neck, walksNow (which implies an Animator, since the walk track only plays when loaded) and headReaches against the character.
  - The glance state never sticks. A stop (walksNow false), leaving Near, the player going behind or out of GlanceStuds, and the end of the glance all make headTarget return 0 and clear headUntil. stepHead (697-717) then eases headYaw to exactly 0 (approach clamps to the target), writes the bare pose and clears neckBase and neckWritten.
  - Parking stops the walk (park → stopTracks(false), walking = false at 498), so the head eases back the same way; the joint is written harmlessly out of the workspace.
  - A fade or a route switch keeps the walk, so the glance runs out normally. No person is ever destroyed, and lastHeadAt and lastGlanceAt are only repeat clocks.
- 3. FairLife, the badge (155 #19):
  - It always comes back:
    - badgeAside (370-387) stamps bubbleUntil = now + BubbleDuration + 0.5 s and disables the badge;
    - its restore runs only if no later line re-armed bubbleUntil (383), so a second line keeps the badge aside for its own bubble, and the last restore wins;
    - the restore uses the speaker's fade alpha. visuals[1].LocalTransparencyModifier is the value setVisible writes, and DevCameraOcclusionMode is Zoom, which writes no one else's. So a speaker hidden or faded out mid-bubble stays hidden, and one faded back in shows.
  - Every Enabled writer keeps the rule:
    - setVisible (577-591) writes `alpha < 1 and os.clock() >= npc.bubbleUntil` on every fade and greet path (greetAt 631, comeBackStroll 674, stepNpc 862);
    - badgeAside writes false, then `alpha < 1` at bubbleUntil;
    - FairFolk.setAlpha (519-528) writes `alpha < 1` only on the four released fairgoers' badges, whose bubbleUntil stays 0, because only the host and the keeper speak (npcOf 358-365).
  - A failed DisplayBubble never hides the badge: badgeAside runs only after a successful call (397-398).
  - The player's own chat neither adds nor ends the speaker's bubble, and the badge returns at bubbleUntil whatever the bubble did.
  - There is one task.delay per spoken line and no connection. The Npcs are Map rigs that are never destroyed (StreamingEnabled false), and a write to a destroyed badge would not error.
  - A missing configuration is safe; a disabled one is #3. Player bubbles are untouched: OnBubbleAdded is unchanged, and badgeAside follows only the NPC's own DisplayBubble.
- 4. The splash (155 #20):
  - GrowerBeds.splashAt (297-307):
    - Bed.soil and Bed.anchor are non-optional (48-55), and init builds a bed only with both (586-590);
    - with no Body, or a zero offset, it returns the foot on the soil's top (289-292);
    - the radius is max(Body.Size.X, Body.Size.Z) / 2, read at the tend. Model:ScaleTo scales the Body's Size about the soil-top pivot, so it fits a giant of any size;
    - it is called only in tended() (390-410), once per shown tend near the camera.
  - Season.splashPoint (144-159):
    - a missing prize bed returns the body's foot;
    - PrizeBedRefs.anchor is non-optional (ClientState 129-135);
    - the y is the body's bottom;
    - it runs once per tend (prizeTended 510), and the planting DirtPuff keeps the foot (520-522).
  - Both points come from the instances, with no world constant. A Vector3 is a value, and neither function runs per frame.
- 5. Content.FolkRoutes (154 #2), parsed and compared by script:
  - rosie (31 steps), bert (40), trip_fern (47), trip_theo (49) and trip_mabel (57) equal report 159 section 6, mark for mark;
  - every other step is unchanged and in order, and the 20 added steps are bare `{ mark, kind = "walk" }`;
  - every route still opens and closes on its anchor;
  - family, rosie_away, bert_away and board are unchanged (36, 13, 12 and 7 steps);
  - nothing outside FolkRoutes changed except the comment.
  - FolkRules.configProblems' route rules pass: at least 2 steps, closes on the first mark, anchors only at the ends, and a walk step needs nothing (stepProblem 189-210).
  - The four marks exist in Edit at decision 29's positions: X_B1e on BedWalk (94.83, 1.00, -150.99), X_B1t on Terrain (95.12, 0.02, -152.03), X_V2ae on FieldPath (93.99, 1.00, -85.00) and X_V2at on Terrain (95.02, 0.02, -85.00). FolkMark count: 83.
- 6. FolkTalk:
  - offer() (406-431) and tapTargets() (445-463) both require FairFolk.canAnswer at the character's position. So review 153 #1's rule holds: only a person who can answer is offered or on the tap ray.
  - A walker walking away is passed by, and a world tap through it reaches what is behind it (decision 32's accepted edge).
  - talkTo's code (381-401) and tapped() (467-481) are unchanged; ActionBubble re-renders when the offer changes.
- 7. GM-1: covered in #1, with the rank chosen over a notice() condition and the per-kind safety table.
- 8. Kid safety and conventions:
  - no new word, remote, instance or Balance key. BUBBLE_FADE_SECONDS is a measured engine fade, named beside FairLife's other timing locals;
  - `--!strict` is on all six scripts;
  - Enum.AnimationPriority, task.delay and os.clock are current API;
  - there is no wait(, spawn(, delay( or loadstring (gate E3).
- Earlier reports:
  - 160 #1 was fixed by 160b; 160 #2 is accepted (decision 30); 160 #3 and #4 are information only;
  - 160b #1 was fixed by 160c;
  - 160c #1 is #1 here (GM-1); 160c #2 is accepted (decision 32).
- Not confirmed:
  - #1 after the fix needs a play proof. Tap a standing speaker with a line due while standing inside its glance cone (bert in Linger, the player 6 studs in front) and trace its root yaw. It should:
    - hold toward the player until the card closes, plus Motion.SettleSeconds;
    - start no Wave after the tap's;
    - leave LastNotice unchanged during the turn;
    - get no Glance turn within GlanceRepeatSeconds of the tap.
  - #2 is optional to prove: a tend while a rota grower walks within 30 studs.
  - A touch tap (decision 25; playtester Test 5).

WAITING ON AIDEN:
- None

FIX ORDER:
1. #1 (GM-1, required this round): edits A, B and C in FairFolk.
2. #2 in the same FairFolk write, and #3 in FairLife; they are independent.
3. Then mirror, mirror-gate, my focused re-check and the playtest re-check.

VERDICT: NEEDS FIXES
