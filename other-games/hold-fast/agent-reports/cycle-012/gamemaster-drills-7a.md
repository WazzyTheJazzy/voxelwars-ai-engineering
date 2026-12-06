=== GAME MASTER DRILLS 7a (cycle 12 Charts, Build Order "Charts (cycle 12)" step 7a) ===
Studio c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST), 2026-09-29. Run by a general-purpose agent acting as the Game Master's hands.
Player Partydude896 / 45671162, Ship_45671162 at Berth1. Memory store throughout (no DevDataMode, no DevStoreTag, no DevSeedJson set in Edit).
Session 1 (C1-C14): recorder armed at server time 1790686951.96 (about 09:02 EDT), stopped after 1790688013 (about 09:20 EDT).
Session 2 (T1, T3, T7, T11): recorder armed at 1790688101.50, stopped after 1790688302 (about 09:25 EDT).
Today = 20725 (os.time day; DayMod 1, so today's spot is Dig3 at (-399, 6.75, -723)).

TRANSPORTS USED (designed; reported)
- AgentControl.teleport 16 times (session 1: 14; session 2: 2). Each adds +3 Y. AgentControl.resetCharacter once (C3b).
- Steering chunk, MODE "isle", verbatim, 1 call: `steer isle: isle reached TreasureStep=7 after 48 s, presses=22, recoveries=0, close=0 dist=14, ...`.
- Camera yaw snippet, world-target variant, rotated per the #40 brief: once at the harbor (Board, -30 deg) and once at the isle (mound, -22 deg). Pitch 15 in both.
- Fight recorder, verbatim, armed once after each start_stop_play: `recorder armed, run 1 toast=true fire=true counter=true` (both sessions). Toasts judged by its Ui_Notify entries.
- DevHooks ops (Server): Chart (pure read, many), Rejoin 8 (C2 S, C4 none, C6 S; T3 seed, T3 none, T7 none, T11 seed, T11 none), SeedLock 1 (-1), SaveNow 1, GiveChest 6 (C12 slots 2-6, T7 slot 1), Respawn 2 (C14, T11), PeekStore (C10, T3, T7), Session (T3, T7 x2), Cargo (T3, T7, T11), Bank (T7).
- Client prompt holds (InputHoldBegin/End): ChartPrompt, DigPrompt, Berth1 BoardPrompt, HelmPrompt, PickupPrompt, BankPrompt, AshorePrompt. Helm_Command from the Client (AnchorToggle x2, SailUp, LeaveHelm), as the HelmPanel buttons fire it. Client Humanoid:MoveTo for the deck legs and the pier walk to the bollard. Cargo_Drop fired once (C11).
- Drill-only writes, all inside the play session and all undone: ChestCaptain rename in C9 and C12a (renamed back at once, confirmed each time); the C5b anchor/pin chunks (twice); the client override's ChartSpot write (C5b x2, C7, C11; restored by the chunk); DrillDigArm/DrillDigSeen (cleared by chunk 3 every time); DevDayOffset in the Server datamodel (C12: 1; C13: 3, 0, nil).
- Captures: T-Interactive/tools/capture-studio.ps1 (PrintWindow).

SETUP
- Helpers: install12.luau run verbatim (Edit): `AgentHelpers installed: GameStateBridge (10061 bytes), AgentControl (5242 bytes)`.
- Pre-check (Edit): `ssAttrs=[] AgentHelpers=[AgentControl:ModuleScript,GameStateBridge:ModuleScript] devHooks=false chestCaptain=true parts=222 scripts=40 glyph TextScaled=false TextSize=48` (40 = 38 game scripts + the 2 helpers; the Glyph carries the #40 fix).

------------------------------------------------------------------
C0. Config, pure (Edit): PASS
- `rows=4 mods=0,1,2,3 spots=Dig1/TreasureIsle/Chart,Dig3/TreasureIsle/Chart,Dig2/TreasureIsle/Chart,Dig4/TreasureIsle/Chart isles=1 chart=Chart chest/150/0/ChestCaptain messages=30 types=5 payout=true cool=0.5/1.2` (exact match).

C1. Fresh boot: PASS (timing note)
- Chart snippet: `today=20725 state= spot= point=nil mound=- | data=Ready tDone=false doubloons=0 banked=0 carrying=nil | moored=Harbor cargo=0 value=0 compass= | chart= | board=🏝 Treasure Isle / 🧰 Chart chest · 150 🟡 | dev={"state":"","rowSpot":"Dig3","today":20725,"claim":0,"invited":false}`
- Client: `ChartPrompt.ObjectText=Chart chest · 150 🟡 Enabled=false ActionText=🗺 Take map | ChartBeacon.Enabled=false TextBounds=0, 48`
- Beacon snippet: `beacon=false glyph= color=ffffff stroke=false points=1 pointPos=0.0,0.0,0.0 adornee=true maxDist=2000 | take=false | digs=DigSpot1=false DigSpot2=false DigSpot3=false DigSpot4=false | data=Ready state= spot= | action=`
- Server prompt read: `DigSpot1=true DigSpot2=true DigSpot3=true DigSpot4=true | take=true`
- Console: `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)` only; no `ChartService:` warning.
- Timing note: the reads ran at 1790686975.33, 23 s after the recorder armed (MCP round trips). The boot states are persistent and held at the first read; the 5 s window itself cannot be timed through the MCP.

C2. Invitation (Rejoin with S): PASS
- `today=20725 rejoin=started called=1790687010.90 returned=1790687011.10`, `+0.00 data=Loading state=`, `+0.08 data=Ready state=Open`.
- Beacon snippet: `beacon=true glyph=🗺 color=ffffff stroke=false points=1 pointPos=10.0,14.0,222.0 adornee=true maxDist=2000 | take=true | digs=DigSpot1=false DigSpot2=false DigSpot3=false DigSpot4=false | data=Ready state=Open spot= | action=`; `TextBounds=44, 48 TextScaled=false TextSize=48 AbsSize=56, 56`.
- Step 0a case: a map glyph (🗺) was chosen, so ChartBeacon.Enabled = true with the map glyph.
- Recorder: `ChartReady:nil@1790687019.22;toast:A treasure map is waiting at the board! 🗺@1790687019.22` = 8.12 s after the return; no second ChartReady before the next Rejoin.

C3. Take: PASS
- Teleport (6, 7.5, 222): root 3.8 from the Board. Pre: `enabled=true action=🗺 Take map state=Open`.
- Take at 1790687075.92: `+0.16 state=Held spot=Dig3 glyph=X`; `+2.0 TextBounds=29, 48 TextScaled=false AbsSize=0, 0 beacon=true` (#40 read; the billboard was off-screen, TextBounds non-zero).
- Chart snippet: `state=Held spot=Dig3 point=-399, 6.75, -723 mound=-399.0,6.8,-723.0 | ... | moored=Harbor cargo=0 value=0 compass=Isle | ... | dev={"state":"Held","rowSpot":"Dig3","today":20725,"claim":0,"map":{"day":20725,"spotId":"Dig3"},"invited":true}` (spot = rowSpot; point = mound; compass=Isle).
- Second take at 1790687098.91: `state=Held spot=Dig3 glyph=X TextBounds=29, 48`.
- Recorder: `ChartTaken:nil@1790687076.08;toast:Map taken! Sail to the X 🏝@1790687076.08;ChartTaken:nil@1790687099.02`. No ChartReady in the 10 s after the first take (none until the C4 Rejoin).
- Beacon snippet: `beacon=true glyph=X color=ff3b6b stroke=true points=1 pointPos=-399.0,10.8,-723.0 adornee=true maxDist=2000 | take=true | digs=DigSpot1=false DigSpot2=false DigSpot3=true DigSpot4=false | data=Ready state=Held spot=Dig3 | action=🗺 Take map`; `TextBounds=29, 48`. pointPos = point + (0, 4, 0).

C3b. A reset keeps the map: PASS
- `reset called 1790687121.04 returned 1790687121.28`; `+1.0 state=Held dev={...,"map":{"day":20725,"spotId":"Dig3"},...}`; `+2.5 ... root=0, 8.64, 232.0` (HarborSpawn).
- Beacon snippet: `beacon=true glyph=X color=ff3b6b stroke=true ... state=Held spot=Dig3 ...`; `TextBounds=29, 48`.

C4. The map is session-only (Rejoin, no seed): PASS
- `rejoin=started called=1790687145.91 returned=1790687146.02`, `+0.08 data=Ready state=Open spot=`, `+3.0 dev={"state":"Open","rowSpot":"Dig3","today":20725,"claim":0,"invited":true}` (no map).
- First Beacon snippet read after the return caught `data=Ready`: `beacon=true glyph=🗺 color=ffffff stroke=false ... pointPos=10.0,14.0,222.0 ... state=Open spot=`; `TextBounds=44, 48`.
- Recorder: exactly one `ChartReady:nil@1790687154.14` (8.12 s after the return).
- Take again: `+0.12 state=Held spot=Dig3 glyph=X`, `TextBounds=29, 48`; recorder `ChartTaken:nil@1790687176.43`.

C5. Not moored: PASS
- Teleport to the Dig3 stand point (root -397.19, 9.64, -722.10; 3.5 from the mound), 3 s wait. `moored=Harbor`.
- Server prompt read: `DigSpot1=true DigSpot2=true DigSpot3=true DigSpot4=true | take=true`.
- Beacon snippet: `... digs=DigSpot1=false DigSpot2=false DigSpot3=true DigSpot4=false | data=Ready state=Held spot=Dig3 | action=⛏ Dig`; `TextBounds=29, 48`.
- Dig hold (1.5 s) at 1790687205.46, clientTriggered=true. Recorder: `ChartAnchorFirst:nil@1790687207.09;toast:Anchor by the jetty, then dig ⚓@1790687207.09`.
- `state=Held spot=Dig3 cargo=0 moored=Harbor dev={"state":"Held",...,"claim":0,"map":{"day":20725,"spotId":"Dig3"},...}`.

C6. Unsaved (+ the token void): PASS
- `SeedLock=unlocked SaveNow=refused at 1790687225.65 data=Unsaved`; `+0.74 data=Unsaved state= spot=`; `+2.0 dev={"state":"","rowSpot":"Dig3","today":20725,"claim":0,"invited":true}` (map dropped).
- Client: `ChartBeacon.Enabled=false data=Unsaved state= spot= prompt.Enabled=true`. Take at the board: `-> state= spot= beacon=false`. Recorder: `NotSaved:nil@1790687225.65`, `NotSavingChart:nil@1790687244.69;toast:Maps are paused: your progress isn't saving@1790687244.69`.
- Rejoin with S: `rejoin=started called=1790687276.35 returned=1790687276.46`, `+0.08 data=Ready state=Open`, root still at the board (6.0, 7.64, 222.0).
- Token void (Client chunk, verbatim, run next): `took at +0.4 s`. Recorder: `added:Ship_45671162@1790687276.51;ChartTaken:nil@1790687279.93` (3.47 s after the return); read at 1790687288.86 (12.4 s after the return): no ChartReady followed. Client: `state=Held spot=Dig3 glyph=X TextBounds=29, 48 beacon=true`.

Sail: PASS
- Teleport to (-4, 5.6, 192), 6.6 from the Berth1 bollard; BoardPrompt: `aboard=Ship_45671162 local=0.0,8.6,5.0`. Legs to the helm: `local=3.1,11.6,24.3`, HelmPrompt: `AtHelm=true anchor=true sail=0`.
- AnchorToggle: `anchor up after 2.2 s`; 3 s; SailUp: `anchor=false sail=1 compass=Isle gateArrow=true moored=`.
- Steering chunk (isle), one call: `steer isle: isle reached TreasureStep=7 after 48 s, presses=22, recoveries=0, close=0 dist=14, CourseGate=4 CourseComplete=true NextGateRelDeg=-7.3 RudderNotch=0 Speed=0.3`.
- AnchorToggle: `+0.4 anchor=true moored=Isle range=Isle compass='' speed=0.003`.
- Chart snippet: `state=Held spot=Dig3 point=-399, 6.75, -723 mound=-399.0,6.8,-723.0 | ... | moored=Isle cargo=0 value=0 compass= | chart= | ...`. Treasure snippet: `... moored=Isle range=Isle anchor=true cargo=0 value=0 compass= | aboard=Ship_45671162 ... | parts=179 welds=174 shipChests=0 owner=server ... | health=100/100`.

#40 PROOF (the X beacon on the real path): PASS
- LeaveHelm (`AtHelm=false`), AgentControl.teleport to (-380, 9, -710), 3 s: root (-379.99, 8.64, -710.01), `aboard=`.
- Before the aim: `beacon=true glyph=X TextBounds=29, 48 AbsSize=56, 56`.
- Camera variant rotated -22 deg toward the mound (-399.0, 6.8, -723.0), 0.7 s: `post-aim: beacon=true glyph=X color=ff3b6b TextBounds=29, 48 AbsSize=56, 56 beaconVp=662,322,33.0 onScreen=true viewport=1651, 877 renderFrames(0.3s)=8`.
- gamemaster/reports/cycle-012/c12-x-isle-fixed.png: a red X with a dark rim at viewport (662, 322), left of a palm, over the IsleStep. The pixel at (662, 322) reads R255 G59 B107 (= ff3b6b). Enlarged: c12-x-isle-fixed-zoom.png. Compare c12-x-isle.png (no X, TextBounds 0, 0).
- Harbor (step c, during C2, beacon = map glyph): variant rotated -30 deg toward the Board (10, 8, 222): `renderFrames=19 in 0.7s viewport=1651, 877 beacon=true glyph=🗺 TextBounds=44, 48 AbsSize=56, 56 beaconVp=636,253,23.3 on=true boardVp=648,411 on=true`. gamemaster/reports/cycle-012/c12-board-beacon-fixed.png shows the 🗺 beacon at (636, 253) over the ChartBoard, the character right of it, not hiding it.
- TextBounds after every take and client read: C3 take 1 29,48; C3 take 2 29,48; C3 snippet 29,48; C3b 29,48; C4 take 29,48; C5 29,48; C6 void take 29,48; isle 29,48; C7 29,48; C12 take 29,48. Map glyph: C2 44,48; C4 44,48. The only 0 width was C1 at boot (Text "", beacon off).
- Capture note: the Studio viewport is 1651x877 because an Asset Manager panel is docked below it; the 1652x1153 crop shows that panel in its bottom rows. The crop is top-left aligned, so crop pixels = viewport coordinates, as the brief states.

C5b. The anchor is read fresh: NOT A MISS; LOW test-transport note (freshness not proven by the pin)
- Pre: teleport to the Dig3 stand point: `state=Held cargo=0 moored=Isle anchor=true dev={...,"claim":0,"map":{"day":20725,"spotId":"Dig3"},...}`.
- Attempt 1: chunk 1 `armed 167958.8137627`; chunk 2 `clientTriggered=true`; chunk 3 `seen=45671162@Dig3 moored= anchor=false | now moored=Isle anchor=true`. Recorder `ChartAnchorFirst:nil@1790687549.85`. After 2 s: `state=Held cargo=0 moored=Isle anchor=true dev={...,"claim":0,...}`.
- Attempt 2 (retry once from chunk 1, per the rule): `armed 167995.9376837`; `clientTriggered=true`; `seen=45671162@Dig3 moored= anchor=false | now moored=Isle anchor=true`. Recorder `ChartAnchorFirst:nil@1790687586.93`. After: `state=Held cargo=0 moored=Isle anchor=true ssDrill=nil/nil dev={...,"claim":0,...}`.
- Both triggers were refused (no ChartDug, claim 0, cargo 0), so there is no HIGH miss. Both `seen=` reads show an empty `moored=`, so the pin did not prove freshness. By the architecture's rule a second such read is a LOW test-transport note, not a miss.
- Why (read-only look): BoardingService writes MooredAt from its own Heartbeat at 10 Hz (BoardingService Source 343-357, setShipAttributeIfChanged). The pin is also a Heartbeat connection, and it apparently runs before BoardingService's in the frame, so after each 10 Hz tick MooredAt stays "" until the next Heartbeat. Two of two is more than the one-frame-in-six chance, so the order looks systematic. The code under test reads the anchor fresh: ChartService Source 303 `if BoardingService.landingOf(ship) ~= LANDING_ISLE then`.
- Suggested for the architect: pin with `ship:GetAttributeChangedSignal("MooredAt")` (restore on the write) instead of Heartbeat.

C7. Wrong mound (Dig1): PASS; one MEDIUM sub-read (action=) misses as written, a read-design gap
- Teleport to the Dig1 stand point, 3 s. Mounds (flat): `DigSpot1:Dig1@2.0 DigSpot2:Dig2@16.2 DigSpot3:Dig3@13.6 DigSpot4:Dig4@27.1`.
- Beacon snippet: `beacon=true glyph=X color=ff3b6b stroke=true ... | take=true | digs=DigSpot1=false DigSpot2=false DigSpot3=true DigSpot4=false | data=Ready state=Held spot=Dig3 | action=⛏ Dig`; `ActionButton.Visible=false TextBounds=29, 48`.
- Server prompt read: `DigSpot1=true DigSpot2=true DigSpot3=true DigSpot4=true | take=true`.
- Client override: chunk 1 `armed 168076.6095967`; chunk 2 `clientTriggered=true`; chunk 3 `seen=45671162@Dig1`. After 2 s: `state=Held spot=Dig3 cargo=0 moored=Isle dev={...,"claim":0,"map":{"day":20725,"spotId":"Dig3"},...}`; recorder tail unchanged (last entry `ChartAnchorFirst:nil@1790687586.93`, no Chart entry).
- The `action=` sub-read reads the dig text, but ActionButton.Visible is false. HudController.refreshActionButton (Source 1551-1564) hides the button when no prompt is shown and writes Text only when a prompt exists, so the text is stale from the Dig3 stand point. Nothing is shown, so there is no flash of another spot's dig. The read expects `action=` not to be the dig text, so it misses as written (MEDIUM line: "the Beacon snippet's fields and action="). The pre-routing check found no defect: see the findings.

C8. A carry never blocks the dig: PASS
- Chest Small/50 at (-410, -760), ChestSpawn stand point (-407.18, 9, -755.57), 38.4 flat from the nearest mound. PickupPrompt: `pre: enabled=true action=🧰 Pick up visible=true`, `carrying=true after 0.00 s walk=12.8`.
- Teleport to the Dig3 stand point while carrying. Client: `action=⛏ Dig visible=true carrying=true digPrompt.Enabled=true`.
- Chart snippet: `state=Held spot=Dig3 ... carrying=true | moored=Isle cargo=0 value=0 compass= | chart= | ... "claim":0 ...`.

C9. A failed stow undoes the claim: PASS
- `renamed: ChestCaptain=false ChestCaptainOff=true` at 1790687736.34; dig hold at 1790687736.50 (`clientTriggered=true`); `renamed back: ChestCaptain=true ChestCaptainOff=false` at 1790687738.80.
- After 2 s: `state=Held spot=Dig3 cargo=0 carrying=true dev={"state":"Held","rowSpot":"Dig3","today":20725,"claim":0,"map":{"day":20725,"spotId":"Dig3"},"invited":true}`.
- Console: `CargoService: no LootModels chest for the TreasureTypes row Chart` then `BankService: chart chest not placed; claim undone`. No Chart toast in the recorder.

C10. The grant, while carrying: PASS
- Dig hold at 1790687788.66. Recorder: `ChartDug:nil@1790687790.29;toast:A chart chest is on your ship! 🧰@1790687790.29`. Client at once: `state=Done spot= point=nil carrying=true`.
- Follow-up Chart snippet at 1790687790.45 (0.16 s after ChartDug): `today=20725 state=Done spot= point=nil mound=- | data=Ready tDone=true doubloons=0 banked=1 carrying=true | moored=Isle cargo=1 value=150 compass=Home | chart=150/rack/ship | ... | dev={"state":"Done","rowSpot":"Dig3","today":20725,"claim":20725,"invited":true}` (no map, claim = today).
- Orphan snippet: `1/1`.
- PeekStore at 1790687796.95 (6.66 s after ChartDug, no SaveNow): `dailyClaims={"Streak":20725,"Chart":20725}`.
- Beacon snippet: `beacon=false glyph=X color=ff3b6b stroke=true ... | digs=DigSpot1=false DigSpot2=false DigSpot3=false DigSpot4=false | data=Ready state=Done spot= | action=⛏ Dig`.

C11. Same day, again: PASS
- Teleport to the chest's own stand point: `minFlatToMound=33.6 carrying=true`. Cargo_Drop: `carrying=false after 0.15 s walk=16.0`.
- At the Dig3 stand point: `state=Done cargo=1 carrying=false dev={...,"claim":20725,...}`. Client override: `armed 168256.6392105`, `clientTriggered=true`, `seen=45671162@Dig3`.
- After 2 s: `state=Done spot= cargo=1 value=150 chart=150/rack dev={"state":"Done","rowSpot":"Dig3","today":20725,"claim":20725,"invited":true}` (no map, claim unchanged); recorder tail unchanged after `ChartDug`.
- Board: `pre: enabled=true action=🗺 Take map visible=true state=Done` -> `state=Done spot= doubloons=0`. Recorder `ChartDone:nil@1790687873.46;toast:Today's treasure is found! ⭐@1790687873.46`.

C12. A new day, and a full rack: PASS
- `DevDayOffset=1 set at 1790687884.41`, `+0.16 state=Open spot=`, `dev={"state":"Open","rowSpot":"Dig2","today":20726,"claim":20725,"invited":true}`.
- Recorder: exactly one ChartReady after the offset, `ChartReady:nil@1790687892.63` (8.22 s).
- Take: `+0.12 state=Held spot=Dig2 glyph=X`; `TextBounds=29, 48 beacon=true point=-371, 6.75, -717`; `ChartTaken:nil@1790687899.17`.
- Teleport to the Dig2 stand point: `dMound2=3.5 | state=Held spot=Dig2 cargo=1 chart=150/rack/ship moored=Isle dev={...,"today":20726,"claim":20725,"map":{"day":20726,"spotId":"Dig2"},...}`.
- (C12a ran here; below.)
- `GiveChest 2=given 3=given 4=given 5=given 6=given`; `+0.07 compass=Home cargo=6`; `state=Held value=400`.
- Dig hold at 1790687962.03: recorder `RackFull:nil@1790687963.63;toast:Hold full, bank first@1790687963.63`. After: `state=Held spot=Dig2 cargo=6 compass=Home dev={...,"claim":20725,"map":{"day":20726,"spotId":"Dig2"},...}`.

C12a. A failed stow with a Chart chest already aboard: PASS
- Console before: 1 `BankService: chart chest not placed; claim undone` line (C9's).
- `renamed: ChestCaptain=false ChestCaptainOff=true` at 1790687930.14; dig hold at 1790687930.30 (`clientTriggered=true`); `renamed back: ChestCaptain=true ChestCaptainOff=false` at 1790687932.59.
- After 2 s: `state=Held spot=Dig2 cargo=1 chart=150/rack/ship dev={...,"claim":20725,"map":{"day":20726,"spotId":"Dig2"},...}`.
- Console after: exactly one new `CargoService: no LootModels chest for the TreasureTypes row Chart` + `BankService: chart chest not placed; claim undone` pair (2 claim-undone lines in all); no `claim kept` line. Recorder: no Chart toast after `ChartTaken:nil@1790687899.17`.

C13. Grace: PASS
- `DevDayOffset=3 at 1790687974.37`, `+0.32 state=Open spot=`, `dev={"state":"Open","rowSpot":"Dig1","today":20728,"claim":20725,"invited":true}`.
- `DevDayOffset=0 at 1790687976.90`, `+0.82 state=Done spot=`, `dev={"state":"Done","rowSpot":"Dig3","today":20725,"claim":20725,"invited":true}`.
- Cleared: `DevDayOffset now=nil`, state stays Done.

C14. A respawn keeps the Chart chest: PASS
- Character ashore at the Dig2 stand point (`aboard=`). `Respawn=Ship_45671162 called 1790687992.91 returned 1790687992.92`; `+0.00 newShip=Ship_45671162 sameInstance=false cargo=6 value=400 chart=150/rack/ship orphan=6/6`.
- Recorder: `CargoSaved:nil@1790687993.03;added:Ship_45671162@1790687993.03;toast:Your crew saved your treasure! 🧰@1790687993.03`.
- Orphan snippet (verbatim): `6/6`.
- Console, whole session: the Memory mode line, 14 `[AgentControl] teleport` lines and 1 `resetCharacter`, `PlayerData: lock missing or taken for Partydude896; this session stops saving` (C6), and the two C9/C12a pairs. No `ChartController:` line, no `Infinite yield`, no HudController error, exactly two `claim undone` lines.
- Stop: `Game Stopped`; get_studio_state `Current Studio Mode: Edit`. Server ServerStorage before the stop: `PlayerDataMode=Memory` only. Edit ServerStorage: no attributes; ChestCaptain present.

C15. Greps and schema (Edit, mirror at 111cfb2 = mirror 12b, the reviewed tree): PASS
- `rg -F "PlayerData.update" gamemaster/src-mirror`, code references (comments excluded): BankService :133 credit, :159 spend, :304 grantGift, :331 its undo, :373 grantChart, :399 its undo; ShipwrightService :157; TutorialService :87 `pcall(PlayerData.update, player, mutator)`; HullService :419 as a pcall argument; PlayerData :1171 definition and :1518 devUpdateProbe. ChartService and CargoService carry it only in comments (lines 5 and 6). At a8accf9 BankService's four were :125/:151/:296/:323; the offsets are grantChart's insertion.
- dailyClaims writes: BankService :317 `claims[STREAK_CLAIM_ID] = today`, :332 its undo, :380 `claims[CHART_CLAIM_ID] = today`, :400 its undo; PlayerSchema :79 DEFAULTS and :93-98 MIGRATIONS; PlayerData :112 (reconcile map set) and :1504 (dev Session read). ChartService only reads (:156, :259, :409).
- `git diff --stat a8accf9 -- .../PlayerSchema.luau` printed nothing (exit 0).
- mirror-gate (reports/cycle-012/gate.json = last-gate.json, 2026-09-29T12:47Z, 38 files): `"blocking": 0, "findings": []`, so no S2 or S3.

------------------------------------------------------------------
T1. Fresh boot (session 2, no Dev attribute): PASS (timing note as in C1; read 20 s after the recorder armed)
- `data=Ready tStep=0 tDone=false doubloons=0 banked=0 owned=Canvas,Crew,Gull,HarborBlue carrying=nil walk=16.0 | moored=Harbor range=Harbor anchor=true cargo=0 value=0 compass= | aboard= local=25.0,8.4,32.1 world=0.0,8.6,232.0 | parts=179 welds=174 shipChests=0 owner=server stripe=HarborBlue port=2e6fb5 | chests=Gilded/400/spawn/loot@1035(-359,6,-739) Small/50/spawn/loot@1089(-401,6,-781) Captain/150/spawn/loot@1050(-401,6,-739) Small/50/spawn/loot@1034(-380,6,-730) Captain/150/spawn/loot@1052(-350,6,-760) Captain/150/spawn/loot@1090(-380,6,-790) | health=100/100`
- `spawnChests=6 chestTagsInLoot=6 allOk=true spawnPoints=8 [ChestSpawn5 bottom=6.000 d=0.25; ChestSpawn8 ...; ChestSpawn7 ...; ChestSpawn3 ...; ChestSpawn1 ...; ChestSpawn4 bottom=6.000 d=0.25]`
- `Shipwright_Buy=RemoteEvent Cargo_Drop=RemoteEvent devHooks=true`.

T3. The gift chest: PASS
- `today=20725 Rejoin=started called 1790688134.96 returned 1790688135.15`; `snap=+0.08 tDone=true doubloons=120 cargo=1 value=100 data=Ready`.
- Recorder: `GiftChest:1@1790688139.28;toast:A gift chest is on your ship! Day 1 ⭐@1790688139.28` (4.13 s after the return).
- Cargo: `{"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":100,"typeId":"Streak","slot":1}]}`.
- Session: `"loginDay":20725 ... "outcome":"Loaded" ... "dailyClaims":{"Streak":20725} ... "loginStreak":1`.
- PeekStore `peekHit=+6.59`: `"SCHEMA_VERSION":2`, `"upgrades":[]`, `"records":[]`, `"dailyClaims":{"Streak":20725}`, `"doubloons":120`, `_lock.at` 1790688141.
- Rejoin, no seed: `ready=+0.08 read=+5.09 data=Ready cargo=0 value=0 doubloons=120 tDone=true moored=Harbor`, Cargo `rack:[]`.

T7. Bank at the berth, and board from land (read relative): PASS
- `pre: moored=Harbor anchor=true cargo=0 value=0`; `GiveChest=given cargo=1 value=50`.
- Teleport to `HullRoot.BoardPoint`: `local=-0.0,8.6,5.0 aboard=Ship_45671162`; legs `local=2.6,8.6,3.3` then `local=3.0,8.6,-1.8`; `action=🟡 Bank visible=true`.
- D0 (Server, just before): `doubloons=120 cargo=1 value=50 banked=1 moored=Harbor`; client D0 120.
- BankPrompt hold: `holdBegin=1790688203.65 holdEnd=1790688204.76 events=[holdBegan@1790688203.69,triggered@1790688204.68]`.
- At 1790688205.23: `doubloons=170 cargo=0 value=0 banked=2 (shipChests=1 parts=181 welds=175)` = D0 + 50. `Bank={"lastBankPops":1}`. `+0.12 shipChests=0 parts=179 welds=174 owner=server`. Recorder `Banked:50@1790688204.76;toast:+50 🟡 banked!`.
- Session before/after: `loginDay 20725, loginStreak 1, dailyClaims {"Streak":20725}` unchanged; after `doubloons 170, chestsBanked 2, valueBanked 170, voyagesBanked 2`.
- PeekStore: `"doubloons":170`, `"chestsBanked":2`, `_lock.at` 1790688211 (6.3 s after the trigger; the store write is dated by `_lock.at`, as in cycle 11).
- AshorePrompt: `ashore=+0.00 world=0.0,8.6,232.0 d=0.59`.
- Walk to the Berth1 bollard (6.5 studs), BoardPrompt: `pre: action=⚓ Board enabled=true aboard=` -> `board=+0.00 aboard=Ship_45671162 local=0.0,8.6,5.0`.
- Rejoin: `ready=+0.08 read=+5.11 data=Ready cargo=0 value=0 doubloons=170 banked=2 moored=Harbor`, rack [].

T11. A sink or respawn keeps the rack: PASS
- DevDayOffset nil. Character teleported to the pier (0, 8.6, 232), `aboard=''`. Rejoin with the claims-clearing seed: `gift=+0.08 cargo=1 value=100`, Cargo rack Streak/100/slot 1; recorder `GiftChest:1@1790688271.90`.
- `Respawn=Ship_45671162 called 1790688280.90 returned 1790688280.91`; `+0.00 new ship cargo=1 value=100 chest Streak/100 holder=rack dSlot1=0.25`.
- Recorder: `CargoSaved:nil@1790688281.02;added:Ship_45671162@1790688281.02;toast:Your crew saved your treasure! 🧰@1790688281.03`.
- Rejoin: `ready=+0.08 read=+5.10 data=Ready cargo=0 value=0 doubloons=120`, rack [].
- Session-2 console: the Memory mode line and 2 `[AgentControl] teleport` lines only.

------------------------------------------------------------------
SUMMARY
| Drill | Verdict | Severity if missed |
|---|---|---|
| C0 | PASS | - |
| C1 | PASS (5 s window not timeable) | - |
| C2 | PASS | - |
| C3 | PASS | - |
| C3b | PASS | MEDIUM |
| C4 | PASS | - |
| C5 | PASS | HIGH |
| C6 + token void | PASS | HIGH / void MEDIUM |
| Sail | PASS (transport step) | - |
| #40 proof | PASS | HIGH (#40) |
| C5b | not a miss; LOW transport note (freshness unproven, refusal proven twice) | HIGH |
| C7 | PASS; action= sub-read misses as written (MEDIUM, read gap) | HIGH |
| C8 | PASS | HIGH |
| C9 | PASS | HIGH |
| C10 (+ follow-up, orphan 1/1, PeekStore) | PASS | HIGH |
| C11 | PASS | HIGH |
| C12 | PASS | HIGH |
| C12a | PASS | HIGH |
| C13 | PASS | - |
| C14 (+ orphan 6/6, console) | PASS | orphan/HudController HIGH |
| C15 | PASS | HIGH |
| T1 | PASS | - |
| T3 | PASS | - |
| T7 | PASS | HIGH |
| T11 | PASS | - |

DRILLS: 22 PASS, 0 MISS, 0 INCONCLUSIVE (23 drills: 19 C-drills and T1, T3, T7, T11). The 23rd, C5b, is not a miss and not a pass: the LOW test-transport note under its own rule. C7 counts as a PASS, with one MEDIUM sub-read that misses as written (below). The Sail step and the #40 proof are not drills; both passed.

FINDINGS
1. MEDIUM, read design (owner: roblox-architect; not the scripter). C7's R6 sub-read "`action=` is not the dig text" read `action=⛏ Dig` at the Dig1 stand point while `ActionButton.Visible=false`. HudController.refreshActionButton (Source 1551-1564) hides the button and keeps its last Text by design, so no dig text was shown; the read is stale text from the Dig3 stand point. Pre-routing check done: the ChartSpot edge (Source 1762-1763, `elseif name == "CrewShipId" or name == CARGO.ChartSpotAttribute then refilterAll()`) and the ForChartSpot rule in `_cargo.promptAllows` (Source 570-573) read correctly, and the four override runs behaved (the prompt re-enabled and the server saw the trigger). No defect to route. Suggested fix: the Beacon snippet prints `action=` only while ActionButton.Visible, or adds `visible=`.
2. LOW, test transport (owner: roblox-architect). C5b's pin cannot hold `moored=Isle` at the trigger. Two of two `seen=` reads were `moored= anchor=false`, because BoardingService's 10 Hz Heartbeat write lands after the pin's Heartbeat. The refusal itself is proven (ChartAnchorFirst x2, claim 0, cargo 0), and ChartService Source 303 reads `BoardingService.landingOf` fresh. Suggest pinning on `ship:GetAttributeChangedSignal("MooredAt")`.
3. INFO. The C1 and T1 "within 5/10 s of start" windows cannot be timed through the MCP. The first reads came 23 s and 20 s after the recorder armed. Every boot state is persistent and read as expected.
4. INFO. The Studio layout has an Asset Manager panel docked under the viewport, which is 1651x877. capture-studio.ps1 still crops 1652x1153, so the PNGs carry the panel in their bottom rows. The viewport-to-crop pixel mapping holds, since the crop is top-left aligned.
5. INFO. Beacon `take=true` at the isle, about 1,000 studs from the ChartBoard, although StreamingEnabled=true and ModelStreamingMode Atomic: the board never streamed out in this session. No drill read depends on it.

#40 PROOF: PASS
- TextBounds: C3 after the take 29,48 (AbsSize 0,0, off-screen); at the isle after the teleport and 3 s 29,48; after the aim 29,48 with beaconVp (662, 322) on screen; map glyph at the harbor 44,48 with beaconVp (636, 253). No read after any take was 0,0.
- PNGs: gamemaster/reports/cycle-012/c12-x-isle-fixed.png (+ c12-x-isle-fixed-zoom.png): a red X (ff3b6b at the viewport point) with a dark rim at (662, 322). gamemaster/reports/cycle-012/c12-board-beacon-fixed.png: the 🗺 beacon over the ChartBoard at (636, 253). Earlier failure: c12-x-isle.png.

FINAL EDIT STATE
- `parts=222 scripts=40 spawns=1 ssAttrs=[] AgentHelpers=[AgentControl:ModuleScript(5242),GameStateBridge:ModuleScript(10061)] devHooks=false ChestCaptain=true ChestCaptainOff=false Glyph TextScaled=false TextSize=48 Text='' clock=14.5 brightness=2.50`
- DevSeedJson, DevDayOffset, DevDataMode and DevStoreTag were cleared with nil in Edit (none was set). ServerStorage has no attribute.
- AgentHelpers LEFT INSTALLED for the computer-player calls, as instructed. 40 scripts = 38 game scripts + the 2 helpers.
- No script edited, no Edit-world change, no Team Test, no DataStoreService call, nothing committed.
- get_studio_state: `Current Studio Mode: Edit`, only Edit available.

DRILL SESSION STOPPED: yes
