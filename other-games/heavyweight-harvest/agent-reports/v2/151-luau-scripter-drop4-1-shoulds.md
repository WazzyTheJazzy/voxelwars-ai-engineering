=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", build step 3: the SHOULDs S1-S5 (decision 21), with report 152 #4 folded in
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/151-luau-scripter-drop4-1-shoulds.md (I did not write this file. This message is the report for you to file.)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (Scope cut, B2, B4, B5, Script Modifications, decision 21); handoff 143 sections 3.4, 3.5, 4-7; report 141 sections 2 and 9; architecture-v2-drop5.md's addProvider spec; buglist #63; report 152 #4
Mode: E cross-cutting
Task: Build S4 → S1 → S3 → S2 → S5, each complete and proved in play. S6 is not built. Also add report 152 #4 (the card's offset beyond the badge's reach).

Short version:
- All five SHOULDs are built, installed with byte checks, and proved in play.
  - S4: Halloween lantern faces and costume hats.
  - S1: the growers' rota and the TrolleyCard.
  - S3: fair-styled host and keeper bubbles.
  - S2: tap to chat, with buglist #63 folded in.
  - S5: walkers' head glances.
  - Also report 152 #4's FolkTalk offset fix.
  - S6 is not built.
- Only the 7 allowed scripts changed. The server is byte-identical. There is no new remote, and the schema stays v3.
- Studio equals the gated copy (53 scripts, djb2 sum 113343710292), and mirror-gate PASSED with 0 findings.
- One new Balance key: Folk.HeadTurnDegrees = 60.
- One new connection: FairFolk's RunService.PreSimulation, for S5. It is required because the head turn must go on after the Animator's pose, and every FairClient step runs before that. FairClient is untouched.
- Process slips from the earlier part of this step are reported honestly under ISSUES:
  - one session ran 6.6 minutes;
  - Dev attributes were left set in Edit between some sessions.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (base = the 93a04ac mirror; every write was a guarded execute_luau chunk: place assert, original bytes/djb2 check, plain-find hunks each found once, result checked against the draft, loadstring compile, write, read-back bytes/djb2)
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 663 -> 664 lines; 28775/419680584 -> 28865/2606335776) [surgical, 1 hunk]
  - S5: Folk.HeadTurnDegrees = 60.
  - The chunk also ran the module in the tool VM: it returned a table.
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 2247 -> 2254; 78519/2505268432 -> 78743/622163854) [surgical, 7 hunks]
  - S4: each FairFolk row's `face`, per handoff 143: pip kitty, fern smile, theo wow, mabel stars, rosie wink, bert sleepy.
  - A header note.
- StarterPlayer.StarterPlayerScripts.Client.GrowerBeds (ModuleScript, 587 -> 629; 20585/2349537474 -> 22846/2420559816) [surgical, 11 hunks]
  - S4: in the Halloween dressing (SeasonCalendar.dressingOn "halloween"), a giant wears a copy of its grower's Assets.LanternFaces piece in the plain face's place. This is how SeasonService wears a Prize's face.
  - Without a face, or with an unknown one, it gets the Jack face. Outside the dressing it gets the plain face.
  - A changed face rebuilds the giant.
  - The Face hook holds the LanternFaces index (0 for plain or Jack).
  - init warns on an unknown face id or a missing Assets.LanternFaces.
- StarterPlayer.StarterPlayerScripts.Client.FairFolk (ModuleScript, 1534 -> 1860; 51383/1410754578 -> 65863/3814924210) [surgical, 4 writes]
  - S4: 51383/1410754578 -> 56198/3565829255 (10 hunks).
    - In the dressing each clone wears its template's <template>CostumeHat, using report 141 section 2's recipe: the Handle at head.CFrame * HeadOffset, then AccessoryRigidConstraint.Attachment1 set to the head's HatAttachment.
    - Meanwhile its everyday hats are set aside (Parent nil). When the dressing ends they swap back.
    - The badge refits through FairLife.fitBadge. The adopted rigs keep SeasonService's hats, and FairLife refits their badges.
  - S1: -> 60658/544301867 (15 hunks).
    - Each round FolkRules.rotaFor(roundIndex) picks the grower that walks its rota route, while the field is open and its bed is free. The other two stay home.
    - Routes switch only at the anchor. If the bed is taken mid-trip, the grower fades home.
    - A TrolleyCard_<id> clone of Assets.Ui.TrolleyCard is placed on Hub.GrowerTrolleys.TrolleyN.Cart, matched by GrowerIndex. Face Left comes from the template. The Label reads Copy TrolleyAway, "Back for the bell".
    - The card is enabled only while that grower is off its anchor.
  - S2: -> 60804/3732421692 (1 hunk). A clone's HumanoidRootPart gets CanQuery true. It is still CanCollide false.
  - S5: -> 65863/3814924210 (10 hunks).
    - A Near-tier walker that sees the player ahead within Folk.GlanceStuds (notice's walker branch, beside its wave) starts a head glance. This happens at most once per Folk.GlanceRepeatSeconds, on its own timer, so the standing glance and the lines (M5) are unchanged.
    - Every frame in PreSimulation (after the Animator): the head's yaw eases toward the player's bearing, at most HeadTurnDegrees, at HeadTurnDegrees per Motion.SettleSeconds.
    - It is written as neck.Transform = pose * CFrame.Angles(0, yaw, 0) on Head.Neck, an AnimationConstraint from UpperTorso to Head.
    - The glance lasts SettleSeconds + Folk.GlanceSeconds while the player stays within GlanceStuds in front of the walker's shoulders, then eases back to rest.
    - A frame with animator.EvaluationThrottled is skipped.
    - If no playing track keys the neck, the turn goes over the pose under the last turn: it is stored as the read-back Transform, so it never compounds.
    - It runs only for persons with a neck and an Animator that walk, animate (not `still`), and are in the Near tier.
    - init warns once for a rig without an AnimationConstraint neck. All 10 rigs have one, verified in Edit: Attachment0 UpperTorso.NeckRigAttachment, Attachment1 Head.NeckRigAttachment.
    - The PreSimulation step runs inside a pcall and warns once.
- StarterPlayer.StarterPlayerScripts.Client.FairLife (ModuleScript, 1029 -> 1057; 36246/2936846105 -> 37684/1940760833) [surgical, 5 hunks]
  - S3: TextChatService.OnBubbleAdded returns BubbleChatMessageProperties only for a message with no TextSource: the host's and the keeper's DisplayBubble lines.
  - Those bubbles take the Assets.Ui.FolkSay card's BackgroundColor3, the Label's TextColor3 and the FontFace.
  - Player bubbles get nil, which keeps Roblox's look. BubbleDuration is not touched.
  - FairLife is the only owner of the callback (script_grep "OnBubbleAdded": FairLife only).
- StarterPlayer.StarterPlayerScripts.Client.FolkTalk (ModuleScript, 406 -> 548; 15385/3342959356 -> 21069/1451551520) [surgical, 2 writes]
  - S2: -> 20387/2263802451 (9 hunks).
    - FolkTalk is ActionBubble's Talk provider. Its offer is the nearest shown person with words within Ui.PromptDistanceStuds (12), at the person's head.
    - Each speaker gets a client-made TalkPrompt on its root: Style Custom, E, HoldDuration 0, MaxActivationDistance PromptDistanceStuds, RequiresLineOfSight false, Enabled false until its offer has the focus.
    - The speakers' rigs are the tap targets.
    - talkTo enforces TapCooldownSeconds (5), one line at a time, no repeats and the quiet start (QuietAfterJoinSeconds, MinTutorialStep). It skips LineGapSeconds and SpeakerGapSeconds.
    - With no line to give, the person waves. A standing person turns to the player.
  - Report 152 #4: -> 21069/1451551520 (3 hunks).
    - say() checks per line whether the speaker's badge is drawn. The badge must exist and be Enabled, and the camera must be within badge.MaxDistance of the head. That MaxDistance is Npc.NameDisplayStuds, set by FairLife.makeBadge.
    - If the badge is not drawn, the card uses NO_BADGE_OFFSET (-8).
    - This is a second FolkTalk write: your note arrived after S2's FolkTalk write was already installed.
    - Load-bearing line: `local offset = if badgeShown(person, head) then _badgeOffset else NO_BADGE_OFFSET`.
- StarterPlayer.StarterPlayerScripts.Client.ActionBubble (ModuleScript, 899 -> 1060; 32543/3859963217 -> 38873/3652959671) [surgical, 21 hunks]
  - S2: exported types Offer { distance, point, mode, view: { label: string? }?, prompt: ProximityPrompt? } and Provider { offer, activate, tapTargets?, tapped? }, and ActionBubble.addProvider(provider), per Drop 5's spec.
  - MODE.Talk shows MODE_BUTTONS { TalkButton }, with view.label or Copy ButtonTalk.
  - A provider's offer ranks after the own slots, the Prize bed and the stall (PROVIDER_FOCUS). Only the focused offer's prompt is on.
  - The button, the prompt's trigger or a tap on a provider's tap target activates the offer. The tap is checked before the slot and stall logic, and tapped() can claim it.
  - A provider that errors is dropped for the session.
  - Buglist #63: while a panel is open, chooseFocus skips both the Prize focus and the providers.

Gated copy: C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/0b16eaeb-709a-42a2-a23b-600d78c66e29/scratchpad/d41s3/gate
- src-mirror/: the 93a04ac mirror plus the 7 drafts, with an updated .mirror-manifest.json. 53 scripts, 35305 lines, djb2 sum 113343710292. All 7 files equal d41s3/new (cmp).
- mirror-gate on that folder: PASSED (gate/reports/last-gate.json, 2026-10-16T23:23:39Z).
  - 53 files, 0 findings, 0 blocking.
  - remote-audit: 9 handlers / 10 callers.
  - exploit-lint, content-lint, schema-guard (v3, 63511b45536c0867, same as the snapshot), selene and stylua: all clean.
- Studio equals it:
  - the final Edit inventory gives 53 scripts with djb2 sum 113343710292;
  - compare-inventory: 0 problems;
  - 7 scripts differ from the base mirror, all on the allowed list;
  - server scripts changed: 0.
- I did not touch the repo or src-mirror/. git status in the worktree is clean.

REMOTES:
- None added or changed. Every S item is client-local presentation, and remote-audit still reads 9 handlers / 10 callers.

INTERFACE CONTRACT:
- ActionBubble (provider API):
  - `ActionBubble.addProvider(provider: Provider)`.
  - `Provider = { offer: () -> Offer?, activate: (Offer) -> (), tapTargets: (() -> { Instance })?, tapped: ((BasePart) -> boolean)? }`.
  - `Offer = { distance, point, mode, view: { label: string? }?, prompt: ProximityPrompt? }`. The mode must be a MODE_BUTTONS key (Talk -> TalkButton).
  - Providers rank after the own slots, the Prize bed and the stall. No provider focus while a panel is open.
- FolkTalk is the Talk provider:
  - TalkPrompt (ProximityPrompt) on each speaker's HumanoidRootPart, created at runtime.
  - The tap rules are Balance.FolkTalk.TapCooldownSeconds (5), QuietAfterJoinSeconds, MinTutorialStep and Ui.PromptDistanceStuds (12).
- Runtime instances (client-local, never in Edit):
  - TrolleyCard_fern / _theo / _mabel (SurfaceGui) in Workspace.ClientFx.People, written by FairFolk;
  - the clones' costume hat copies;
  - the giants' LanternFaces copies, made by GrowerBeds.
- Attributes:
  - Face (number) on Workspace.ClientFx.Growers.Grower_<id>. GrowerBeds already wrote this hook; it now carries the lantern index (1-6) in Halloween week. Read by tests.
  - No new attribute names.
- Config keys:
  - new: Balance.Folk.HeadTurnDegrees = 60;
  - read: Folk.GlanceStuds 15, GlanceSeconds 1.8, GlanceRepeatSeconds 20, GlanceConeDegrees 75, GrowerRota {"mabel","theo","fern"}, Motion.SettleSeconds 0.35, Npc.NameDisplayStuds 50, FolkTalk.ReactSayStuds 60, FolkTalk.TapCooldownSeconds 5, Ui.PromptDistanceStuds 12.
  - Content.FairFolk rows: field `face` (6 rows).
- Authority:
  - The server decides nothing new and sees none of this.
  - Lines remain fixed Content rows with no player text.
  - The tap sends nothing to the server.

INSTANCES CREATED:
- None in Edit. The runtime clones are listed under the contract above. Each final Edit sweep found no Dev*/Probe* attribute and no Workspace.ClientFx.

ASSETS USED:
- None. The lantern faces are the existing Assets.LanternFaces unions, and no rbxassetid was added.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED: (folded into this mode E step, as you asked)
- #63 [MEDIUM] ActionBubble.
  - While a panel is open, the Prize bubble and every provider's bubble hide.
  - VERIFIED (session E): Mode=Prize at the own Prize bed; with the Satchel open, Mode="" and the bubble was hidden; after CloseButton, Mode=Prize again.
  - VERIFIED (P4): the daily Gift pop opened the Satchel on its own at session 59.2, and the Talk bubble hid (Mode=""); after closing it, Mode=Talk.
- 152 #4 [LOW] FolkTalk. Beyond the badge's reach the card drops to -8. VERIFIED by the card pieces' Position.Y.Offset in play:
  - TheoBeaten from the ViewMark at camera distance 56.8 (the badge Enabled but its MaxDistance 50, so not drawn): Card/Tail/TailCover = -8, twice (P1, P3);
  - with the badge drawn, the authored lift stays: FernBest at 45.8 = -66 (P3); RosieHello, a tap at 6.4 studs, = -66 (P1);
  - a speaker with no badge: FamilyHello1 at 8.0 = -8 (P4).

PLAY PROOFS: (screen_capture renders white this run, so every proof is by numbers; see ISSUES #3)
- S4 (sessions A and B):
  - Boot at DevSeasonClock 1793277000 (Thu 29 Oct 12:30 UTC), Giants 5. Faces: fern 1 smile, theo 5 wow, mabel 3 stars, rosie 2 wink, bert 6 sleepy, all Neon UnionOperations at the Prize scale.
  - All four clones wore their CostumeHat, each Attachment1 = <clone>.Head.HatAttachment. The everyday hats were set aside.
  - The badges sit within 0.05 of the 0.35 target:
    | person | badge StudsOffset.Y | hat top + 0.35 |
    |---|---|---|
    | Rosie | 3.34 | 3.39 |
    | Bert | 2.29 | 2.31 |
  - The Hub rigs wore SeasonService's CostumeHat, and their badges sat 2.27-3.30 against targets of 2.30-3.30.
  - After the DevHooks clock jump to 1794312000 (Tue 10 Nov 12:00 UTC):
    - every face is 0 (plain, SmoothPlastic #f5a43a);
    - the everyday hats are back: SunHat, FlatCap, Beret, KnitHat;
    - the badges refit: Rosie 2.21 against 2.17, Bert 1.68 against 1.65.
  - Pip's kitty could not be seen solo (ISSUES #4).
- S1 (session C, DevSeasonClock 1794312000, field open; round index 2986984 -> rota theo, next round fern):
  - Theo was on Tend 179 studs from home, card on, at τ 404-445, then walked home from 446.
  - At 519 he was 3 studs out with the card on. At 520 he was Home, the card off, and home=3. That is 20 s before the bell.
  - Next round, fern was on Walk from τ 15 with the card on (5 -> 62 studs by τ 28), while theo and mabel were home.
  - "home" (Home within 0.5 studs of the H_ mark) never fell below 2 in the session.
  - The compiled trips: trip_fern walks at 14, tends at 86, walks at 449; trip_theo 14/90/445; trip_mabel 14/104/431. All three are at the anchor from 520.
  - What I saw directly were the trip's two ends across a round boundary (τ 404 -> 28). The 5-minute cap kept me from watching one unbroken 600 s round; the middle of the trip comes from the compiled timeline.
- S3:
  - Session D:
    - a DisplayBubble probe on the host: text #4a2e1a, Nunito, ChatBubbleFrame #fbf3df;
    - the real KeeperHello ("Fresh seeds, straight off the cart!"): the same look;
    - a player chat bubble (SendAsync on RBXGeneral): #393b3d, BuilderSans, #fafafa, which is Roblox's own.
  - The real HostCall at the bell (540.3), read 0.6 s and 2 s later in P1 and in P3: #4a2e1a, Nunito, ChatBubbleFrame #fbf3df.
- S2:
  - Session E, at Rosie's bed:
    - Mode=Talk, TalkButton visible with "Say hello", and only Rosie's TalkPrompt on.
    - E during the quiet start made her wave (31.8, 46.1). A second E 1.5-2 s later did nothing (the cooldown).
    - E at 59.2 after the quiet start: RosieHello.
    - E at 74.3: RosieTip1. That is 15 s after the last line, so inside both LineGapSeconds (25) and SpeakerGapSeconds (90).
    - A world click on Rosie's rig at 172.6 gave RosieTip3, 7.6 s after her natural RosieTip2.
    - Her root read CanQuery true, CanCollide false.
  - P4, the TalkButton itself (clicked by instance path):
    - a click during the quiet start: Theo waved (23.2); a second click 1.5 s later did nothing;
    - after the quiet start, a click gave FamilyHello1 from the family's parent, the nearest person with words at that moment.
  - P1: TalkPrompt InputHoldBegin on Rosie (walking) gave RosieHello.
- S5:
  - P2, Bert walking at 5.4 studs/s, sampled at Heartbeat over 6 s (270 frames, 0 with EvaluationThrottled). Head yaw from the UpperTorso against the player's bearing:
    | t (s) | head yaw | bearing | note |
    |---|---|---|---|
    | 0.00 | -1.1° | | the walk's own yaw |
    | 0.43 | 18.2° | 19.1° | Near tier |
    | 0.63 | 52.5° | 54.4° | |
    | 0.83-1.27 | 59.6-60.0° | 72-86° | held at the clamp |
    | 1.49 | 43.5° | 92.8° | the player is behind its shoulders |
    | 1.72 | 5.9° | | |
    | 1.92 | -1.1° | | at rest |
  - When the walker turned and the player was ahead again (bearing 50 -> 0 -> 80 over 2.5-4.4 s), the yaw stayed between -1° and -2.5°. That is GlanceRepeatSeconds: no stare.
  - P1, Rosie: max -61.5° at 1.71 s (60° plus her walk's -1.5°), end -2.0°, 174 frames, 0 throttled. The player was on her right, and the head turned right.
- Test 7 (P1 and P3, seen from the ViewMark at Studio's 2554x1153 viewport): maxima over the gathering, the ceremony and the dispersal, on the real date (Fri 16 Oct, not Lantern Night):
  | count | measured max | limit |
  |---|---|---|
  | client-local BaseParts under Workspace.ClientFx | 112 | 205 |
  | Animated | 8 | 12 |
  | Walking | 5 | 6 |
  | folk roots moved in one frame | 5 | 32 (5 + B8's 23 = 28) |
  | Shown | 8 | |
- Console:
  - P2, P3 and P4 show only "PlayerData: mode Memory".
  - P4 also has three of the harness's own "VirtualInput::SendMousePosition ... hits CoreGUI" notes, from mouse moves.
  - P3's client LogService capture recorded no warning or error.
  - Sessions A-E: only the PlayerData print.
  - P1's console was flooded by my own probe's error (ISSUES #6).

PLAY SESSIONS: 9, all under DevPlayLock. Each session set its own seed (tutorialStep 6, plus a ripe Patch slot for the weigh-in runs), and A-E also set DevSeasonClock.
| session | proved | length |
|---|---|---|
| A | S4 | 6.6 min, over the cap (ISSUES #2) |
| B | S4 on/off | 1.3 min |
| C | S1 | 4.4 min |
| D | S3 | 1.9 min |
| E | S2 | 3.2 min |
| P1 | badge offset, HostCall, S5 (Rosie), Test 7 | 4.1 min |
| P2 | S5 (Bert), using a client-only DevRoundOffset on the People folder, gone at stop | 1.4 min |
| P3 | the clean-console round: Best, HostCall, ceremony, TheoBeaten, Test 7 | 3.2 min |
| P4 | the TalkButton click | 2.8 min |
- Since P1, every session was cleared in Edit right after its stop: the lock, DevSeedJson and DevSeasonClock.
- Final sweep: no Dev*/Probe* attribute anywhere, no ClientFx in Edit, Studio in Edit, not running.

VERIFICATION:
- [x] Every script read back after writing. Bytes and djb2 match the draft, and --!strict is on line 1. The last lines of FairFolk (1840-1860) were read with script_read.
- [x] Remote cross-reference unchanged: 9 handlers / 10 callers, and no new FireServer or InvokeServer (R1).
- [x] Purchase-finished handlers untouched (R2). ProcessReceipt assignments in place: 1 (MonetizationService:385).
- [x] No handler touched; the server is byte-identical (E5, R3).
- [x] No DataStore change (E4). SCHEMA_VERSION = 3.
- [x] No magic numbers outside Balance (the one new tunable is Folk.HeadTurnDegrees). No loadstring in game code (E3), no permission flag (E2), no TODO, no wait(/spawn(/delay(.
- [x] Instances proved: the inventory of 53 equals the gated copy, and the Edit sweep is clean. The TrolleyCard template reads Face Left; Trolley1-3 carry GrowerIndex 1-3 and Carts.
- [x] get_console_output clean in P2, P3 and P4 and in A-E. P1 is unreadable because of my own probe, as listed under ISSUES.

ISSUES:
#1 [LOW]: Dev attributes left set in Edit between the earlier sessions
Location: ServerStorage DevPlayLock / DevSeedJson / DevSeasonClock, sessions A-E
Expected: cleared right after each stop.   Actual: they stayed set between sessions:
| gap | how long | lock age |
|---|---|---|
| A to B | ~70 s | 75 s |
| C to D | ~2.8 min | 433 s at D |
| D to E | ~8.8 min | past 600 s for the last ~45 s before E's setup |
| after E | ~3.5 min, until 1792192417 | |
Impact: none seen. Another builder starting play in those windows would have inherited my seed and clock.
Fix: luau-scripter — done since P1: every stop is followed at once by the clear and the sweep.
#2 [LOW]: Session A ran 6.6 minutes
Location: S4 proof session, 22:31:48-22:38:27Z
Expected: ≤ 5 min.   Actual: a screen_capture hung for 5 minutes ("Request timeout") with play running.
Impact: a longer hold on the shared place.
Fix: luau-scripter — no captures during play from then on. All later sessions were 1.3-4.4 min.
#3 [LOW]: screen_capture renders white this run (Edit and play)
Location: Studio viewport. The Edit camera is Scriptable at (107,150,-248), not set by me.
Expected: frames of the faces, hats, TrolleyCard, Talk bubble and head turns.   Actual: white images.
Impact: no human eye has seen S1-S5. Every proof is numeric.
Fix: Game Master or experience-designer — take the look frames once captures render (Halloween at DevSeasonClock 1793277000; the rota card at τ 15-30 on a field-open date; a walker passing within 12 studs).
#4 [LOW]: Pip's kitty face cannot be seen in a solo session
Location: GrowerBeds, Bed 1
Expected: kitty (LanternFaces 4) on Pip's giant in the dressing.   Actual: a solo Studio player owns Patch 1, so Bed 1 is its own Prize bed and Pip's giant is hidden (Giants 5).
Impact: none in code. pip's face resolved at init (no unknown-face warning), on the same path the other five proved.
Fix: roblox-playtester or computer-player — a two-player Team Test (player 2 gets Patch 2) shows Pip's giant at 1793277000.
#5 [INFO]: FolkTalk took a second write
Location: StarterPlayer.StarterPlayerScripts.Client.FolkTalk
Expected: report 152 #4 inside S2's write.   Actual: S2's write was already installed when the note arrived, so #4 is its own guarded 3-hunk write (20387/2263802451 -> 21069/1451551520).
Impact: none.
Fix: none.
#6 [INFO]: P1's console was flooded by my own probe
Location: AssistantCommand:78, my Heartbeat sampler, which read `.t` off a string sample
Expected: a readable console.   Actual: the buffer was truncated with that error, so P1's game-script lines cannot be read.
Impact: none on the game. P3 repeated the same round with a clean console and a LogService capture, and P2 sampled S5 with a fixed sampler.
Fix: none.
#7 [INFO]: Edit-mode require cache is stale
Location: Studio
Expected: a fresh module after a Source edit.   Actual: Edit-mode require returned the old version, so the static checks ran through a fresh loadstring loader.
Impact: none. It is already in luau-notes.
Fix: none.
#8 [INFO]: The TalkButton speaks for the nearest person with words
Location: FolkTalk offer()
Expected: the person the player stood at.   Actual: in P4, standing 6 studs from Theo, the click went to the family's parent, who was nearer at that moment.
Impact: none. This follows the spec: the bubble's focus is the nearest offer, and the bubble points at that head.
Fix: none.
#9 [INFO]: MCP latency of 10-25 s per call this run
Location: the Studio MCP
Expected: calls returning in a few seconds.   Actual: 10-25 s per call. Timed play steps ran inside the Client with their own waits; placing S5 needed one retry.
Impact: none on the build.
Fix: none.

WAITING ON AIDEN:
- None

TOTAL: 7 scripts changed (7365 -> 8072 lines); Studio 53 scripts, 35305 lines
READY FOR REVIEW
