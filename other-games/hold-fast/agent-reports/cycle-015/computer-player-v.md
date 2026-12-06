=== TEST REPORT ===
Cycle: 15
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-015/computer-player-v.md
Architecture: gamemaster/architecture.md
Task: Call V (Build Order M5b step 7b): play "Voyages and friends walkthrough (M5b, cycle 15)" verbatim on seed G, friends F, DevTeleportScript "FailInit:GameFull,Succeed"
Walkthrough: open the VoyageBoard panel and see the friends' harbors; a failed voyage leaves the kid in place with everything intact; set sail for Tester A's harbor. Win signal: Players.<name> Handoff == "Sailing" plus the Voyage read "handoff=Sailing busy=true voyages=2 fake=n=2 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed"

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Players.<name> attribute Handoff = "Sailing", and Voyage read containing `handoff=Sailing busy=true voyages=2` and `fake=n=2 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed`
- Observed (Server, round 10, first read after the second click on Friend1 / Tester A; same batch as capture (d); the delta was not stamped, but both values were already at the win value):
  `Handoff=Sailing | live=true mode=Harbor harbor=- graduated=true handoff=Sailing busy=true voyages=2 list=3/3 hints=3 fake=n=2 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed units=24 friendCalls=15 refused=Failed`
- Step 4's Voyage read (Server, round 7, about 1-2 s after the failed two-click send):
  `live=true mode=Harbor harbor=- graduated=true handoff= busy=false voyages=1 list=2/3 hints=2 fake=n=1 last=OpenSea:-:code=-:attempts=1:result=FailInit:GameFull units=14 friendCalls=10 refused=Failed | Handoff=nil DataState=Ready pos=(20.3,7.6,247.9)`
- Match: yes
- Game responded: Client UI read in the same round `crew=false curtain=true beacon=false open=false handoff=Sailing wallet=true:🟡 100`. Capture (d) shows the blue curtain (navy gradient, sailboat glyph, three waves). Console: `[HF-M5] Handoff u=45671162 ok=true result=saved`, `[HF-M5] Claim u=45671162 ok=true`, `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`. The failed send logged `Teleport kind=Public attempt=1`, `InitFailed result=GameFull decision=final`, `Unfreeze why=GameFull`. No access code appears in any line.
- Pre-session state: fresh (join snapshot: Handoff unset, voyages=0, fake=n=0, VoyageOpen nil)

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (0.0, 8.6, 232.0) -> (0.0, 7.6, 245.5), 13.5 studs)
- user_keyboard_input: WORKS (round 2, W held 1 s: (0.0, 7.6, 245.5) -> (0.0, 8.4, 229.5), 16.0 studs)
- Mode used: BOTH. Navigation for position, keyboard for E (steps 2 and 5) and the camera turn.
- Rounds spent on movement diagnosis: 0
- AgentControl fallbacks: - None
- Transport note (reported as a transport, per the Game Master): at the stand point the board is behind the default camera (camDotBoard -0.03, looking -Z, ActionButton.Visible false). Holding the Left arrow 1 s (user_keyboard_input) turned the camera with no character movement (camDotBoard 0.96, pos unchanged at (20.3, 7.6, 247.9)). Then `ShipHud.ActionButton.Visible == true` with "⛵ Voyage" was confirmed before E. A kid walking up faces the board, so this is a test-camera note, not a bug. The panel opened on the first E.

ROUTE TAKEN:
- Planned: spawn (HarborSpawn) -> step 1 reads -> pier foot (0, 7.5, 246) -> stand point (21, 7.5, 248) -> E -> Layout read -> GoButton x2 (fail) -> wait 11 s -> E -> Friend2 x1 -> wait 3 s -> Layout -> Friend1 x2 -> stop
- Actual: every step ran in order, none skipped or time-boxed.
  - Step 1 (round 1): Render 36/s, reads matched.
  - Steps 2-3 (rounds 3-5): stand point reached at (20.3, 7.6, 247.9), 0.7 studs from target, via the pier foot and never the water corner. E opened the panel. Layout read matched.
  - Step 4 (rounds 6-7): the first pair expired (see below). The retried pair failed the voyage as designed.
  - Steps 5-6 (rounds 8-9): 11 s wait, E re-opened the panel, Friend2 was a no-op, and the Layout read matched again.
  - Step 7 (round 10): proof fired.
  - Step 8 (round 11): play stopped.

ROUND BUDGET:
- Rounds used: 11/30 | wall clock: about 6 min of play (bridge timestamp 1790802161 at join+3 s, stop at about 1790802505 by epoch), well inside 25 min | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 0. One round went to a self-inflicted expired arm (round 6, see WHAT WORKED).

DEATHS: 0 total
- None

WHAT WORKED:
- Step 1: Voyage read `live=true mode=Harbor harbor=- graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0` (the expected line plus the extra fields units/friendCalls/refused). UI read `live=true board=2 prompt=true crew=false curtain=false beacon=true open=nil handoff= graduated=true wallet=true:🟡 100`. `ShipwrightBeacon.Enabled=false`, `ChartBeacon.Enabled=false`.
- Step 2: after E, `open=true crew=true beacon=false` and `ActionButton.Visible=false` in the first read, about 0.8 s after the key.
- Step 3: Layout read `go=🌊 goOn=true badge=false friends=Friend1:Tester A,Friend2:Tester B,Friend3:Tester C dim=Friend2 minButtonPx=156 textboxes=0`. Exactly three tiles: Tester D (no harbor) and Tester E (errors list) are not shown. No free-text box.
- Step 4, the arm window works as designed: click 1 armed the GoButton (capture (b) shows the ring). A second click arriving after the 3 s arm window (my capture call was in between) did not send (`voyages=0`, `fake=n=0`). The panel-open re-hint ran (`hints=2`). A fresh pair 400 ms apart then sent: `voyages=1 fake=n=1 last=OpenSea:-:code=-:attempts=1:result=FailInit:GameFull`, `handoff=` empty, `busy=false`, `DataState=Ready`, wallet visible "🟡 100", root 0.7 studs from step 2's point (inside 2), `crew=false curtain=false`.
- Step 4 Toast: `PlayerGui.ShipHud.Toast.Text` reads exactly "Couldn't set sail. You're still here ⚓". It had already faded (Visible false) when I read it, because my capture call came after the toast window. The text and the `Unfreeze why=GameFull` log are the evidence that it showed. Capture (c) is a MISS for the toast (panel closed, no toast in frame). It cannot be redone in this session, because the fake's next result is "Succeed".
- Step 5: after the wait, E re-opened the panel (`open=true crew=true`). Friend2 read `Tester B interactable=false dimVisible=true`. One click changed nothing: `voyages=1 fake=n=1`, `handoff=` empty.
- Step 6: Layout read again after 3 s, identical (Friend1 Tester A, dim=Friend2).
- Step 7: two clicks 400 ms apart on Friend1. `Handoff=Sailing`, `curtain=true`, `voyages=2`, `fake=n=2`, `result=Succeed`. The proof fired.
- Render gate: 36/s at join, 35-36/s in every capture round.
- Step 1's `fake=`, friend, voyage and handoff counters were consistent on every read. No friend id outside 9000000001-9000000099 appeared (the only ids seen were the replicated `DevFriendNames` list, 9000000001-9000000005).

CAPTURES (6 taken, ids in this report; notes for the ui-designer's step 7c):
- (a) `V_a_panel_three_friend_tiles`, Render 36. Translucent dark panel about 740 px wide on a 1546 px capture; X close button top right (about 150 px square); big "Open sea" (wave glyph) and "Stay" (anchor glyph) buttons; three tiles (Tester A "⚓ 2", Tester B dimmed "⚓ 0", Tester C "⚓ 3"). Observations: the tiles sit left of centre (x about 577-1052 of a panel spanning 480-1222), leaving the right third of the row empty, with a small two-person glyph at the far left; the panel is translucent enough that the character and board show through. All labels were legible.
- (b) `V_b_armed_gobutton_ring`, Render 36 that round. Armed GoButton: orange outline around the Open sea button plus a ✓ left of the wave glyph. Clear.
- (c) `V_c_voyagefailed_toast`: MISSED, toast already faded (see step 4). Shows the closed panel and the world.
- (d) `V_d_curtain`, Render 36 that round. Full-screen navy vertical gradient, ⛵ at upper centre, three waves at lower centre, no text. Covers the whole viewport.
- (e) `V_e_beacon_over_board` and the recapture `V_e2_beacon_recapture` (Render 35 that round). See Issues #1.

BUGS FOUND:
- #1 [LOW] (unconfirmed by eye): the VoyageBeacon glyph does not show in either capture.

Issues Found:
#1 [LOW]: VoyageBeacon glyph not visible in captures although every read says it is on screen
Location: PlayerGui.VoyageBeacon (BillboardGui, Adornee Workspace.Terrain.VoyageBeaconPoint at (21, 15, 252)); Glyph TextLabel "⛵"
Expected: from the stand point with the camera on the board (camDotBoard 0.96), the ⛵ glyph is drawn above the board at about (553, 170) on the 1651x1153 viewport (about (518, 159) in the 1546x1080 capture).
Actual: reads are healthy: Enabled true, Glyph Visible true, TextTransparency 0, TextBounds 44x48, Size {0,56},{0,56}, AlwaysOnTop true, MaxDistance 400, WorldToViewportPoint onScreen true at z 12.0, RenderStepped 35-36. But both captures (`V_e_beacon_over_board`, `V_e2_beacon_recapture`) show plain sky at that point and no glyph. This is not the #40 signature (TextBounds is not 0x0). It may simply be that screen_capture does not draw BillboardGuis, so no eye has confirmed it.
Impact: if the glyph is really not drawn, a kid gets no invitation to the board (the only beacon for graduated kid G); if it is a capture limitation, there is no impact.
Fix: ui-designer — judge the beacon by eye (a human look, or a capture that is known to include BillboardGuis); if it is really missing, check the Glyph label's render path (Size and ZIndex). The Game Master can also decide whether to re-capture in a later session. No script change is indicated by the reads.

Console: no game errors. Non-game lines seen:
- round 4: `GetPivot is not a valid member of Attachment "Workspace.Terrain.VoyageBeaconPoint"` was MY OWN probe chunk (AssistantCommand line 4), not the game.
- rounds 6-7 and 9-10: four `[Roblox][...AssistantUI...TestAutomationUtils] VirtualInput::SendMousePosition: position (151.6, 182.0) / (227.5, 244.1) / (299.4, 302.9) / (393.4, 379.9) hits CoreGUI` lines: the Studio test-automation mouse path crossing the top-left CoreGUI before it reached the target. Harness noise, no effect on the game.
- Game prints, all as designed: `PlayerData: mode Memory`, `[HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=-`, `Join ... route=Stay/StudioOff`, three `Hint ids=5 listed=3`, `Handoff ok=true result=saved` x2, `Teleport kind=Public attempt=1`, `InitFailed result=GameFull decision=final`, `Unfreeze why=GameFull`, `Claim ok=true`, `Teleport kind=Reserved attempt=1`.
Screenshots: 6 taken, 0 timed out
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes

PLAY SESSION STOPPED: yes
(start_stop_play is_start false returned "Game Stopped"; get_studio_state then read "Current Studio Mode: Edit, Available DataModels: Edit". No Dev attribute or Edit property was touched. The Game Master clears the Dev attributes now.)
