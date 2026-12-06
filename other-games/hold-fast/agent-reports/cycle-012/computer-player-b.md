=== TEST REPORT ===
Cycle: 12
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-012/computer-player-b.md
Architecture: gamemaster/architecture.md
Task: computer-player call 2, Part B session 1 of "Charts walkthrough (cycle 12)": Part A steps 0-7 on the Studio DataStore (DevDataMode "Store", DevStoreTag "c12r1", seed S with today=20725), then stop play WITHOUT banking
Walkthrough: dig today's Chart chest at the X on Treasure Isle on the Studio store; win signal = Part A step 7 PROOF 1 (state=Done, spot= empty, cargo=1, value=150, chart=150/rack/ship, dev claim = today)

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Chart snippet fields `state=Done spot= cargo=1 value=150 chart=150/rack/ship`, and `dev=` JSON `"claim":<today>` where <today> is the snippet's own `today=` (20725); plus Treasure snippet `parts=181 welds=175`, recorder `ChartDug:nil`, Client ChartBeacon.Enabled=false; `data=Ready` (not Unsaved).
- Observed (Server snapshot, round 15, after the Dig hold on the ActionButton; the poll saw state=Done 2.18 s after the click), Chart snippet line verbatim:
  `waitedForDone=2.18 | today=20725 state=Done spot= point=nil mound=- | data=Ready tDone=true doubloons=0 banked=1 carrying=nil | moored=Isle cargo=1 value=150 compass=Home | chart=150/rack/ship | board=🏝 Treasure Isle / 🧰 Chart chest · 150 🟡 | dev={"state":"Done","rowSpot":"Dig3","today":20725,"claim":20725,"invited":true}`
  (`waitedForDone=2.18 |` is my poll timer prefixed to the snippet's output; every other field is the snippet's own.)
- Treasure snippet (same round, after the dig), fragment verbatim: `data=Ready tStep=7 tDone=true doubloons=0 banked=1 ... carrying=nil walk=16.0 | moored=Isle range=Isle anchor=true cargo=1 value=150 compass=Home | aboard= local=50.0,10.8,-90.6 world=-395.9,9.6,-721.8 | parts=181 welds=175 shipChests=1 owner=server ... chests=... Chart/150/rack/ship@91(-384,6,-632) ... | health=100/100`
- Recorder Log (Client), verbatim tail: `...;ChartDug:nil@1790690130.13;toast:A chart chest is on your ship! 🧰@1790690130.13`
- Client: `beacon=false glyph=X | action=⛏ Dig vis=false | digs=DigSpot1=false DigSpot2=false DigSpot3=false DigSpot4=false | state=Done spot= data=Ready`
- data= field: `data=Ready` at every read (round 0 step-0 read waited 0.0 s for Ready; never Unsaved).
- Match: yes
- Game responded: chest placed on the rack (chart=150/rack/ship, cargo 0 to 1, value 0 to 150, parts 179 to 181, welds 174 to 175), compass changed Isle to Home, beacon hidden, toast "A chart chest is on your ship! 🧰", DigPrompt/ActionButton hidden after the dig.
- Pre-session state: fresh (state=Open, cargo=0, doubloons=0, claim 0, no chart entry before round 1)
- Not covered by this session (Game Master session 2 proves it): the claim surviving the Stop.

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (0, 4.5, 232) spawn -> (5.7, 7.6, 222.5), about 11.5 studs)
- user_keyboard_input: WORKS (round 2: W held 1 s, (5.7, 7.6, 222.5) -> (5.7, 7.6, 206.1), 16.4 studs)
- Mode used: BOTH (character_navigation carried the world walks; E, mouse clicks on GUI buttons and the ship-deck walk chunk for the rest)
- Rounds spent on movement diagnosis: 0
- AgentControl fallbacks: - None

Designed transports used (reported per the architecture): the Fight recorder (Client, armed once at step 0, hooks toast=true fire=true counter=true); the steering chunk MODE "isle" (Client, 2 calls: 46 s "timeout (furled; call again)" at dist=133, then "isle reached TreasureStep=7" after 11 s at dist=14); the Under-way walk (Client, 2 uses: BoardPoint -> helm legs {(3,8,3),(0,8,14),(3,11,24)}; helm exit -> hatch legs {(3,11,24),(0,8,14),(3,8,3),(3,8,-2)}, all legs "ok"); the Chart snippet's one pure DevHooks read "Chart" (4 invocations: step 0, after take, pre-dig, post-dig). No other DevHooks op, no DataStoreService call, no Dev attribute or Edit property changed.

ROUTE TAKEN:
- Planned: start + arm recorder; board (6, 7.5, 222) take map; Berth1.Gangplank, Board, helm, anchor up, sail up; steering chunk isle; anchor; leave helm, hatch (3, 8, -2), Go ashore; Dig3 stand point (-397.2, 9, -722.1); Dig; PROOF 1; stop play without banking.
- Actual (all as planned, no detours):
  - Step 0 (round 0): started play, armed recorder, `data=Ready tDone=true state=Open doubloons=0 cargo=0`, no `chart=` entry, `dev={"state":"Open","rowSpot":"Dig3","today":20725,"claim":0,"invited":true}`, Client `ChartBeacon.Enabled=true` glyph 🗺 color ffffff, all four DigPrompts Enabled=false, take=true.
  - Step 1 (rounds 1-2): board at (5.7, 7.6, 222.5); ActionButton "🗺 Take map", ChartPrompt.ObjectText "Chart chest · 150 🟡"; click; within 2 s `state=Held spot=Dig3 point=-399, 6.75, -723 mound=-399.0,6.8,-723.0`, recorder `ChartTaken:nil@1790689833.27`, Glyph "X" color ff3b6b stroke true.
  - Step 2 (rounds 3-8): Gangplank, ActionButton "⚓ Board", E, aboard at local (0, 8.6, 5.0); helm legs ok; ActionButton "Take helm", E, `AtHelm=true`; AnchorButton (anchorDown false, unmoored), 3 s, SailUpButton once; `SailNotch=1 compass=Isle GateArrow.Visible=true`.
  - Step 3 (rounds 9-11): steering chunk twice (57 s of steering), "isle reached"; Treasure snippet `range=Isle`.
  - Step 4 (round 12): AnchorButton; within 2.5 s `moored=Isle anchor=true compass=` (empty).
  - Step 5 (round 13): LeaveHelmButton, hatch legs ok, ActionButton "👣 Go ashore", click; `aboard=""` world (-380.0, 7.6, -697.0), 0.1 studs from (-380, 7.5, -697).
  - Step 6 (rounds 14-15): navigated to (-397.2, 9, -722.1), arrived (-395.9, 9.6, -721.8); ActionButton "⛏ Dig"; DigSpot3 DigPrompt Enabled=true (ActionText "⛏ Dig", HoldDuration 1.5), DigSpot1/2/4 Enabled=false; pre-dig `cargo=0 value=0`; no isle chest touched (nearest spawn chest 18 studs away); click.
  - Step 7 (round 15): PROOF 1 as above. Stopped play without banking or sailing home.

ROUND BUDGET:
- Rounds used: about 24/60 (tracker rounds 0-15 plus reads) | wall clock: about 12/50 (server timestamps: recorder armed 1790689781, last read 1790690146, about 6 min of play) | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 0

DEATHS: 0 total

WHAT WORKED:
- The Studio DataStore path: console `PlayerData: mode DataStore (store HoldFastPlayer_v1_Studio_c12r1)`; `data=Ready` on the first read (no 35 s wait needed) and at every later read.
- Seed S applied: `tDone=true`, `doubloons=0`, `banked=1`, no gift chest (`cargo=0` at every read until the dig), `state=Open`, rowSpot Dig3 for today=20725.
- ChartBoard (Take map), beacon glyph switch 🗺 to X, DigPrompt filter (only the held spot's prompt enabled), dig hold, chest placement on the rack, beacon off and ActionButton hidden after the dig, compass Isle to Home once the chest was aboard.
- Boarding, helm, anchor toggles, the steering chunk in isle mode (bug #39 recall protocol worked: timeout, furled, second call reached), ashore, health 100/100 at every read, no death.
- No abort condition tripped: one Chart chest only, holder "rack", claim 20725 written together with the chest and a logged `ChartDug:nil`, doubloons 0 throughout, no DigPrompt shown while `spot=` was empty, no `data=Unsaved`.

BUGS FOUND:
- None

Issues Found:
- None

Notes (not issues):
- ChartReady:nil was not caught (the recorder was armed after the join; the spec says never fail on its absence). The log started with `armed`.
- At the board with `state=Held` (after the take), ActionButton.Text still read "🗺 Take map" (round 2 read). Not specified for Part A; a second same-day take is only drilled at step 11 of Part A, which this session does not run.
- After Stop, the Edit console shows only the `PlayerData: mode DataStore ...` line and one Studio Assistant `VirtualInput::SendMousePosition ... hits CoreGUI` line (tooling, from the mouse tool); no `release cut by close` line was present at my read. The Game Master's Edit-console check for session 2 is still the authority.
- The first `screen_capture` call failed input validation (capture_id is required); the retry with `capture_id: ScreenCapture_1` worked.

Console: clean (no game errors or warnings at rounds 0, 15 or after Stop; only the Studio Assistant VirtualInput line noted above)
Screenshots: 1 taken, 0 timed out (plus one call rejected for a missing capture_id)
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes

PLAY SESSION STOPPED: yes (get_studio_state after Stop reads Edit only; Dev attributes unchanged: DevDataMode=Store, DevStoreTag=c12r1, DevSeedJson=S)
