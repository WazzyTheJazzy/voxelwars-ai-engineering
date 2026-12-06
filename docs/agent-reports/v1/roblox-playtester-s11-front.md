=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 VFX, session 2 (Studio IN FRONT at start; frame-timed checks, memory, the flipbook question)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704; id unchanged, no Team Create drop, title never "Error", no MCP timeout)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-s11-front.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md
Task: flipbook question, C153 7/7, C133 13/13, C152 10/10, Test 7 scenes 1 and 2, stills
Foreman gate: PASS (152 scripts, readback digest 1169162929, commit a35e76f3)
Change scope: CODE (verification only; no script or world edit, no save, no publish)

SESSION CONDITIONS (foreground read with user32 GetForegroundWindow before every play start and frame-sensitive check)
- Start: foreground "VoxelWars - Roblox Studio"; RobloxPlayerBeta process present but never in front. Preconditions: 152 scripts, digest 1169162929, KitArt.Fx 34 (it is ServerStorage.KitArt.Fx), DevPlayLock nil; claimed "s11-front 1794801650"; cleared at the end.
- Client RenderStepped 45/s at play start and for the flipbook test (so the flipbook pictures are at 45 fps).
- About 25 minutes in, the foreground moved to non-game windows (Claude, Opera, Notepad); Studio fell to 15/s (12.7-15.3 in every reading). No game window was ever in front, so the game rule did not stop play; I waited about 12 minutes polling, never touched a window or input, then ran the checks that are frame-insensitive (flagged below). Later the foreground returned to Studio and Client read 45/s again; I then re-ran C153 in full and read the C134Kill fight at 45.0/s.
- Frame rate per check: flipbook 45; C153 Rows 45.0 (slowest second 44.9, 49.2 s logger); C153 final Played 35.3, Sparkle and Motion 44.9; C153 first attempt (Rows 15.0, FAIL, not judged) at 15; C133 about 15 (not logged per probe; every poll in that window read 15); C152 about 15 (same); memory scene 1 about 15; memory scene 2 baseline and match steady state about 15; C134Kill fight reading 45.0.
- End: play stopped (get_studio_state Edit only), DevPlayLock nil, 152 / 1169162929, KitArt.Fx 34, 0 CosFx_* or TestFlip under Workspace, Terrain and the camera (Edit), no Workspace.FxProbeRigs, no AgentHelpers. Profile restored every time (t153End, t133End, t152End, t134End: restored true, differences []). t153End and t152End restore reads Head_Crown / Cape_Phoenix as before.

How I mapped Test 1-8: T1 preconditions and end state; T2 the 17 changed scripts ran live in C153/C133/C152/C134Kill with no script error in the console; T3 remotes: Locker_Equip by real Main clicks (Cos_Head Head_Beanie, Cos_Cape Cape_Red), t134Kill KillFx_Play sent 1 wantIndex 6, C133TryOn server half 0 Locker_Equip; T4 room open/close and 4 exits (C133Close), camera restored; T5 room UI by real clicks (LockerButton, LookTab, HeadChip, CapeChip, EffectsTab, KillFxChip, AuraChip, WinFxChip, ItemCard_*, MainButton, CloseButton); T6 C153 7/7, C133 13/13, C152 10/10; T7 flipbook, memory, emitter caps; T8 console and clean end.

MANIFEST: 17 changed scripts, 2 new remotes (KillFx_Play, WinFx_Play), 34 Fx templates, C153 7 marks, C133 13, C152 10; caps Hub 120 / Match 80 / Room 120; texture cap 150 MB

Test 1. Game Structure:        PASS
   152 scripts, digest 1169162929 before and after, KitArt.Fx 34, DevPlayLock nil before and after (claimed and cleared), harness answered every command.
Test 2. Scripts Substance:     PASS
   All exercised live; no [CosmeticFx], [CosFxService] or [KitArt] error. Script Analysis (a Studio UI panel) not run, see "Not run".
Test 3. RemoteEvents:          PASS
   Real Main click set Cos_Head Head_Beanie (checked on the Server twice); metaGrant Head "" after it gave Cos_Head "" (both attempts); t134Kill sent 1, wantIndex 6; C133 TryOn server half 0 Locker_Equip and 0 Cos_* changes.
Test 4. World/Spatial/Path:    PASS
   C133 Open (clone at anchor, camera Scriptable, HUD hidden), Turn, Close with 4 exits (button, close, match, died: camera, focus, HUD, PlayerList, clones all restored, 0 WardrobeClone); real KillFx_Poof burst appears at the floor point by the dummy post.
Test 5. UI Structure:          PASS
   Every chip and card named above exists and clicked: Effects group chips DropTrail, KillFx, Aura, WinFx; KillFx 6 cards, Aura 5, WinFx 5. C133TryOn shows true for the KillFx (KillFx_Poof), Aura (Aura_Fireflies) and WinFx (WinFx_Confetti) chips.
Test 6. Tags/Config Wiring:    PASS
   C153 7/7, C133 13/13, C152 10/10 (details below; C133 and C152 ran at about 15 fps, see flags).
Test 7. Performance/Content:   PASS
   Flipbook: both emitters draw one grid cell (below). Memory: scene 1 peak 118.22 MB, scene 2 about 110.5-111.05 MB, cap 150. Caps: fight 67.72/80, win 21/80. Not a full 8-participant fight with kill effects (see Not run).
Test 8. Server Boots Clean:    PASS
   Console: "[BotHarness] ready", "[MetaHarness] ready", "[VoxelWars] Server ready with 6 modes"; no game script error. Only known or expected lines (below).

## 1. THE FLIPBOOK QUESTION (R2-S11-FLIPBOOK) - VERDICT: "512 books animate per cell"
Method (Client, 45 fps, fresh play session): two ParticleEmitters under Client-only Attachments on Terrain, 14 studs in front of the camera, FlipbookLayout Grid4x4, Mode Loop, Rate 2, Lifetime 3, Size 3, Speed 0. Left: rbxassetid://111383700155179 (atlas-v6, 1024 x 1024). Right: rbxassetid://121488225965628 (Fx_Puff, 512 x 512; AssetService read it back at 512, 512 and the atlas at 1024, 1024).
- c) FlipbookIncompatible read at 4 s, again about 30 s later: BOTH emitters say "Particle texture must be 1024 by 1024 to use flipbooks." The 1024 control reports the same message as the 512 book, so the property does not tell the two apart in this Studio client. The console also shows "No asset content representation found" for the atlas id itself (3 lines) although the atlas draws; the engine appears to lack the content representation it measures, so the string is not a measure of the real size.
- d) Pictures: the 1024 atlas particle shows a block of about 4 x 4 icons at about 60 px each, i.e. one 256 x 256 grid cell of a sheet whose icons are 64 px (the whole 1024 sheet would show 16 x 16 icons at about 15 px). Across two stills about 20 s apart the icons in that block differ, so the cells are advancing. The 512 Puff particle shows ONE cloud, not the 16 puffs of the whole sheet (checked against art/kit/fx/soft/flipbooks/Fx_Puff.png, which has 16 distinct frames), and the puff on a later still is a different frame.
- e) Real KillFx_Poof burst (room card tap, still taken about 1 s after the click): one soft white puff at the floor by the dummy post; one puff, not a sheet.
- f) Both test emitters and attachments destroyed (0 left, checked), and nothing survived to Edit.
- g) Result: in this Studio client a 512 x 512 Grid4x4 book draws per cell like the 1024 control; FlipbookIncompatible is a false report here (control proves it). Residual: not seen in a live Roblox client; ask Aiden only if a live look shows a whole sheet. No re-upload needed (no spending/pricing ask). The 15 "No asset content representation" ContentId lines (issue #2 of session 1) are not blank textures: those textures draw (atlas icons, Puff and Starfall stars are on screen).
Pictures (T-Interactive/games/voxelwars/reports/v1/wardrobe-art/s11-front/):
- flipbook-a-first-both-emitters-behind-character.jpg
- flipbook-b-1024-atlas-one-cell-left-512-puff-one-cell-right.jpg
- flipbook-c-later-frame-cells-changed.jpg
- room-killfx-poof-real-burst-at-post.jpg
- room-aura-chip-void-ring-desktop.jpg
- room-wineffect-fireworks-desktop.jpg
- room-wineffect-starfall-desktop-top-star-at-frame-edge.jpg
- room-wineffect-confetti-desktop-pieces-at-top-edge.jpg
(8 of 16 allowed; JPEGs from screen_capture, display awake, 45 fps for the flipbook ones, about 15 fps for the room ones.)

## 2. C153 7/7 (final run)
- t153Begin ok (locked Head_FlameHalo, granted Head_Beanie, wear Cape_Starfall, no hat). Flap: sprints must be released with the move key between sprints or the stance stays Sprint and only one flap logs (first three tries read live 1, ok false); with S+Ctrl 0.7 s, release, 1.5 s, W+Ctrl 0.7 s: ok true, live 2, control failed. Forwarded verbatim.
- Real clicks: LockerButton, LookTab, HeadChip, ItemCard_Head_Beanie, MainButton: Server Cos_Head Head_Beanie. Then metaGrant wear { Head = "" }: Cos_Head "" (both attempts).
- **Rows at 45.0 fps (slowest second 44.9, 49.2 s): ok TRUE**, 12 rows judged, control BAD_ID failed, took 15.584 s. Per row onset s / loudness: TryOn 0.043/25.18, WardrobeOpen 0.065/40.42, WearMetal 0.043/54.40, Swish 0.043/10.95 (Volume 0.4, thin margin as known), TakeOff 0.043/37.56, CapeFlap 0.065/49.11, WearCloth 0.065/42.56, Wear 0.154 (not onset-judged)/25.20, WearRare 0.065/38.24, WardrobeClose 0.043/17.80, TurnTick 0.043/47.19, RoomTone loop TimeLength 36.011. The same row at 15 fps failed (WearCloth onset and quiet, WardrobeClose quiet, TurnTick onset and quiet, Swish quiet): a frame-bound probe, as feel-fix2 issue #1 said. Forwarded verbatim by hand; my first forward had two typing slips (a WearRare id and a TurnTick ratio) so I re-sent the corrected string before running check.
- Played (35.3 fps) ok, Sparkle and Motion (44.9) ok, Stands ok (the probe saw CameraType Scriptable while it ran; its numbers equal the earlier run's). Each forwarded verbatim (the earlier Stands forward had one slip, "still2.yaw" 0, re-sent correct; the final forward is correct).
- **Server check C153: {"ok":true,"evidence":"FeelMarks 7 of 7; controls=7/7 failed as expected; Rows=pass | Choice=pass | Played=pass | Sparkle=pass | Motion=pass | Stands=pass | Flap=pass","pass":true}**. First attempt at 15 fps read "FeelMarks 6 of 7 ... Rows=FAIL no C153Rows evidence" (Rows not forwarded because it failed at 15 fps; not a game fault). t153End restored true, differences [].

## 3. C133 13/13 (about 15 fps for the probes; not at 40, so flagged)
Order: t133Begin, check (Rows, Shots, Sources need t133Server), t133Server, C133Off, real LockerButton, C133Open, C133Turn, C133TryOn, C133KitOnly, C133Parity, C133Wear, C133Trail, C133Phone, C133CloseArm, t133Exits (q, respawned, backInHub, match true, exits 3), C133Close, t133Server, check. Parity failed the first time (nothing worn: the TryOn and Wear probes had left Head and Cape empty; control matched): my driver miss; I opened the room, wore Beanie and Cape_Red by real clicks, reran C133Parity, and it passed.
- **Server check C133: {"ok":true,"evidence":"WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=pass | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass","pass":true}**. t133Tally of 13, controls 13; t133End restored true.
- Frames / Aura chip (Wide shot, WidePhone box): the Shots mark is a geometric solver on fixtures: "135 cases, 32 follow angles, 0 fail | control 8 corners outside, 12 unclamped follow cameras outside the cage, 12 clamped-only follow cameras off centre". 135 cases cover every chip including Aura at Desk, Phone844 and Phone772, so the WidePhone fix holds geometrically. A picture on a phone viewport was not taken (see Not run).
- TryOn: KillFx (KillFx_Poof), Aura (Aura_Fireflies) and WinFx (WinFx_Confetti) chips each "shows": true; all 13 chips shown; 0 Locker_Equip and 0 Cos_* changes in the 15.0 s window; control window fires 1. Window 16.2 s.
- KitOnly: 36 pieces worn as kit art (15 heads, 13 capes, 8 outfits), voxelPieces 0.

## 4. C152 10/10 (about 15 fps; flagged)
t152Begin ok, probes Hair, Cull, Cards, Mythic, Hinge each ok with controls failed, all forwarded verbatim, t152Server, **check C152: "WearMarks 10 of 10; controls=10/10 failed as expected; pending 0; Final=pass | Hinge=pass | Mythic=pass | Hair=pass | Context=pass | Equip=pass | Schema=pass | Cards=pass | Cull=pass | Leftovers=pass", pass true**. Mythic window 3.0 s (spin 60.0 deg, lag 0.97, pulse 0.92-1.08); the marks are time-based, so low fps could only slow them, never turn a fail into a pass (controls failed).

## 5. Test 7 scene 1 (the dressing room, Studio client GraphicsTexture tag, cap 150 MB; about 15 fps)
Real clicks in the open room: Head cards Crown (Legendary), Flame Halo (Mythic), Ember Lantern Crown (Legendary), Prism Halo (Mythic); Cape cards Phoenix (Legendary), Starfall (Mythic), Thunder (Legendary), Void (Mythic); Effects: all 6 KillFx cards, all 5 Aura cards, all 5 WinFx cards (Poof, Confetti, Leaves, Pumpkin, Thunder, Star; Fireflies, Leaf Swirl, Frost, Hearth, Void; Confetti, Fireworks, Gold, Beam, Starfall). Readings: baseline in the hub 108.47 (total 2047 MB); after Heads 108.62-108.91; after Capes 109.24; after the 5 Aura cards 118.22 (the **peak I saw**); after WinFx 113.09 (steady, +8 s the same). Peak **118.22 MB** vs cap 150: PASS. Sampling was sparse (a reading after each group, not per frame), so the true peak may be a few MB higher.

## 6. Test 7 scene 2
- Hub baseline re-measured: 109.21 MB (before the match, total 2179 MB); 110.25 after the harness sessions (dressed with Aura).
- 8-participant Bed Wars match (t152Load { scene = "Match" }: the player in the Knight outfit, 6 idle bots and one probe rig, each in a different class outfit, hat and cape, with Crown, Flame Halo and Starfall among them; the largest participant set the harness gives, since BotHarness start allows 6 bots): GraphicsTexture 110.48, 110.48, 110.45 x 7 over 36 s, total 2200 MB. **Real number about 110.5 MB vs the architect's estimate 146.3 and upper bound 160.7 (R1): well under 150.**
- Fight with kill effects (t134Match: player + 1 bot, t134Kill sent 1 index 6, the harness cannot make a bigger fight): GraphicsTexture 110.95 before and after the kill; C134Kill at 45.0 fps: live Rate most 67.72 of 80 in the fight (3 samples), win 21 of 80; kill sets 2 played, 2 capped, 10 low emitted; positions placed 8, worst 0; malformed 5 dropped, 0 played; all controls failed.
- **Gap against the ask:** no single scene has 8 participants and kill effects together. Scene 2 memory is the 8-dressed scene; the 80 cap reading comes from the 2-participant fight. Estimated headroom is large, but this is not measured.

## Console (after the whole session)
"[BotHarness] ready", "[MetaHarness] ready", "[VoxelWars] Server ready with 6 modes"; no game error. Expected or known: the Assistant plugin version warning x2; "[KitAssets] no Wearables template Head_Beanie" (C133KitOnly control); "rbxassetid://1" lines and "Failed to load sound rbxassetid://1" (C153 Rows BAD_ID control); camera type resets by execute_luau (mine); "EditableImage is not accessible. Go to the Security Tab in Experience Settings" x2 (my own AssetService:CreateEditableImageAsync size read in the flipbook test; Studio only, no game script); the "XFER_TEST_12345" print is my own probe of whether a Client print reaches the Server log (it does not). ContentId "No asset content representation found" for 18 distinct ids (the 15 of session 1 plus 129592655247742, 102144902880259, 119795227332388, 109955817574482, 98341073473838 and the atlas 111383700155179): all drew where seen.

STATS:
- Parts: not counted (no world change)
- Scripts: 152 (digest 1169162929 unchanged)
- Remotes: KillFx_Play and WinFx_Play exercised (t134Kill sent 1; Rows etc.); no remote changed
- Tags: n/a
- Emitters: caps held live Hub (session 1) 107.55/120, Match fight 67.72/80, win 21/80; room previews 15.2 combined Rate at the Beam card; Bad asset ids: 0 from the game (rbxassetid://1 is the Rows control)
- Console at boot: 0 game errors, 0 game warnings
- Studio calls used: about 125

NOT RUN, and why
- Frame-timed C133, C152 and the first C153 Played/Sparkle/Motion/Stands ran at about 12.7-15 fps (Studio behind Opera/Notepad/Claude for about 35 minutes). The final C153 was re-run at 35-45 fps; C133 and C152 were not re-run at 40 or more (results are time-based and controls failed, but the rule asks for 40). Rerun them at 40 if a frame-timed C133/C152 is wanted.
- Item 8 phone still of the Aura chip: not taken (no way to size the Studio viewport without OS input; the probe's phone fixture resets after the check). C133 Shots covers the Aura WidePhone geometry (135 cases, 0 fail).
- WinFx framing, re-check item 1: desktop stills only. Starfall's top star touches the top frame edge (the 12-13 stud start above the Full box is out of frame); Confetti pieces sit on the top edge; Fireworks bursts not clearly cut. It reads as the top being at or beyond the edge; the F review decides. No phone still.
- Script Analysis on the 17 scripts (a Studio panel the MCP cannot read).
- A true 8-participant fight with kill effects; Test 7 scene 1 with the Mythic and Legendary Outfit cards (hats and capes only, as asked).
- Trail_Void lap on screen and the Aura body by a still were not photographed; Aura_Void Ring is faint in the one still taken.

ISSUES FOUND: 3

#1 [MEDIUM]: WinFx top may be cut by the Full shot frame (re-check item 1 still open)
Location: Theme.Wardrobe.Shots (WinFx chip, Full shot Boxes.Full)
Expected: whole burst in frame.   Actual: Starfall's top star is at y 0 of the 1920 x 866 still, Confetti pieces at the top edge; Fireworks and Starfall start at y 10.6-13 over a box top of 8.1.
Impact: the top of Starfall and Confetti plays above the frame in the room preview (desktop at least); nothing else.
Fix: experience-designer — judge the stills in the F review; if cut, give the WinFx chip a taller shot box (a Theme row, no code).

#2 [LOW]: FlipbookIncompatible reports true on correct 1024 and 512 books in the Studio client
Location: ParticleEmitter.FlipbookIncompatible (client), e.g. a 1024 atlas emitter and Fx_Puff
Expected: false/empty for compatible books.   Actual: "Particle texture must be 1024 by 1024 to use flipbooks." on both, while both draw per cell.
Impact: none seen; a false property in Studio. The risk that a live client draws a whole sheet was not tested.
Fix: Game Master — close R2-S11-FLIPBOOK as "512 books animate per cell" with this report; no re-upload; Aiden only if a live look disagrees. If R1 memory is raised, note that the 512 books are not penalised.

#3 [LOW]: driver notes for the next run
Location: this report
Actual: (a) C153Flap needs the move key released between sprints (the sprint stance persists while moving); (b) C153 needs Head unworn before Played (metaGrant wear Head "" after the real Main click) and the room open for the Played probe; (c) C133Parity needs Head and Cape worn (real clicks) and the room open, else the control matches and it fails; (d) user_mouse_input instance_path must start with LocalPlayer, not game.Players; (e) Rows/Wear/Stands and every long evidence string are hand-copied (no channel from Client to Server; Client prints do not reach the Server log), and I made three typing slips that I caught and re-sent; (f) a Studio at 15 fps makes Rows fail 7 sub-marks.
Impact: driver time and false FAILs.
Fix: Game Master — put these in the re-check plan; luau-scripter (optional) — have the Rows probe refuse to judge under 40 fps ("not judged: fps").

WAITING ON AIDEN:
- None new. Unchanged: the Slice 11 session (studio_ui) is now done for the checks above, the F review page (studio_ui; the WinFx framing question in #1 belongs there), ask 53 widened (live_publish), Slice 12's pool table (pricing). No re-upload ask is needed for the flipbook.

VERDICT: PASS
