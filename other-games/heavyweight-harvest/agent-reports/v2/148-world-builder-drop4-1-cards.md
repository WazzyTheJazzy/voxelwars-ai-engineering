=== WORLD BUILT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", loading-card frames with the real giants (world-builder; the Game Master's second follow-up, after e37a648 and decision 15)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/148-world-builder-drop4-1-cards.md (absolute: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\148-world-builder-drop4-1-cards.md)
Task: Two loading-card frames made of what the client now draws (Client.GrowerBeds' giants under ClientFx.Growers, GrowerSign overlays, FairFolk's people under ClientFx.People), each framed so that the 16:9 cut works with no UI, two or three candidates each: 1. Finale, the BedWalk with the five growers' giants at their biggest, DevSeasonClock 1795262400; 2. Field, the same field earlier in the season with its "Fair grower" signs, DevSeasonClock 1794312000 (replaces 140/01b). Capture kit: ClientFx.Growers and ClientFx.People stay visible, no ClearAllChildren on ClientFx.Trail, the walkthrough's returning DevSeedJson, nothing left behind.
Other files written, all new and uncommitted: 14 JPEGs in reports/v2/148-world-captures/ and 13 files in world/ (d41-110 to d41-122: 11 Luau chunks and 2 PowerShell scripts, every chunk this run sent to Studio saved as run or with the difference said in its header). No tracked file was changed.

BUILD TYPE: detail (no world change: captures and reads only)
LIGHTING: skipped (not this task; untouched and verified again: ClockTime 16.5, Brightness 2.2, six children, the baseline's values)

AT A GLANCE (what the Game Master needs first)
- 14 frames are saved, each 2556 x 1153 (the whole 3D viewport, PrintWindow, JPEG quality 88, nothing resized or retouched), no HUD, core GUI or top bar. I looked at the 16:9 window of every one (the middle 2,050 px, x 253 to 2303, as tools/loading_pictures.py cuts it): nothing essential is cut.
- FINALE, two clocks, because the one you named gives smaller giants than you expected. At 1795262400 (Sat 21 Nov 12:00 UTC) the five giants are 13.4 to 17.6 studs wide (12.5 to 16.3 tall): Bert 13.4, Fern 14.7, Theo 15.8, Rosie 16.7, Mabel 17.6. "About 15 to 20" is the finale's own day: at 1795867200 (Sat 28 Nov 12:00 UTC) they are 15.0, 16.5, 17.7, 18.8 and 19.7 wide, and Mabel and Rosie wear Champion. So 01a to 01d are at the clock you named and 01e to 01h are the same cameras on Nov 28. My pick for "at their biggest": 01e (the lawn view with all five and Rosie beside her giant), then 01g (the gateway).
- FIELD (Tue 10 Nov 12:00 UTC): 02a is the 140/01b view with real giants (through the first garland arch, a "Rosie's" sign on the left, the free bed's "Prize bed / Plant it here" on the right); 02b is the gateway with Rosie and the free bed's sign; 02c the lawn view; 02d Rosie tending. My pick for "Tend your free giant once a day": 02b (a grower, her giant and the free bed that says "Plant it here"), with 02a as the match for the old card's look.
- THE SIGNS ARE TRUNCATED, and it is a game defect, not a capture one: every GrowerSign label reads its first word and an ellipsis ("Rosie's...", "Fair...", "Tended 19..."). Cause measured in play (section 4): the overlay is a child of the giant model, so Model:ScaleTo scales its PixelsPerStud (80 / the giant's scale: 40 to 54), shrinking its canvas to 243 to 322 px, below what its labels (authored for 800 x 600) need; 0 of 15 labels fit. Setting each Sign's PixelsPerStud to 800 / 6 = 133.3 (client-side only) makes 15 of 15 fit. Frames 03a and 03b show the sign before and after. This is issue #16 for the luau-scripter; until it is fixed, prefer frames where the signs are small (01a, 01c, 01d, 01e, 01g, 02b, 02c, 02d) over the arch heroes (01b, 01f, 01h, 02a).
- Kit rules kept: ClientFx.Growers and ClientFx.People were never touched; the trail's 16 dots were hidden by Transparency 1 with their emitters off (never ClearAllChildren); the Output, read after the fourth and fifth sessions, holds only the PlayerData line and the Assistant's "execute_luau changed camera type" note: no TrailDot error. Five short play sessions under the lock, each stopped by me, everything removed after each (ServerStorage attributes: none); the world is unchanged (Map 827 / Hub 199 / FairNpc 6).
- Everyone in the frames is Rosie: nobody walks the BedWalk, and at round time 300 s the people who are in the field stand beside their beds (Rosie at T4W west of Bed 4, Bert at T5W between Beds 4 and 5, mostly behind giants). The player's own Bed 1 is empty in every BedWalk frame ("Prize bed / Plant it here"): Pip's giant is not drawn because the player holds Bed 1.

=====================================================================================================
1. ZONES BUILT, TAGGED OBJECTS, ASSETS
=====================================================================================================
ZONES BUILT:
- None: no zone built or extended, no part added, nothing in Workspace.Map touched (captures only).

TAGGED OBJECTS:
- None new. FolkMark 79 and FairNpc 6 unchanged (read back by d41-92 at the end).

ASSETS INSERTED:
- None. The frames are files in the repo; nothing was generated, inserted or bought.

=====================================================================================================
2. THE FRAMES (reports/v2/148-world-captures/, absolute: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\148-world-captures\)
=====================================================================================================
Cameras are in studs, eye -> target, vertical FOV; every frame has the people's badges on, the signs as installed unless the row says "sized", the folk clock set so that the round time was 300 s when the first camera went up and counting (section 3).
| File | Clock | Camera | What it shows |
|---|---|---|---|
| 01a-finale-nov21-lawn-view-rosie.jpg | Nov 21 12:00 | (74, 20, -168) -> (140, 3, -140), FOV 58 | From the west lawn, high: Rosie beside her Prize bed with her Gold giant (16.7 wide) in front of her, Bert's and Mabel's behind it, Fern's and Theo's across the walk at the right, the lantern string down the BedWalk, the two race boards ("Top Prize Pumpkins / Your pumpkin could be here"), the free bed's "Prize bed" sign, the hills and the windmill. All five giants and one person. The second race board is cut by the right edge of the 16:9 window. |
| 01b-finale-nov21-arch-hero.jpg | Nov 21 12:00 | (121, 4.0, -147.5) -> (178, 9, -148), FOV 66 | Standing on the walk under the second garland arch: Bert's giant on the left and Fern's on the right fill the frame, Mabel's and Theo's beyond, the hanging lantern in the middle. No person. The two signs at the arch's posts read "Bert's... Fair... Tended 25..." and "Fern's... Fair... Tended 30...". |
| 01c-finale-nov21-gateway-rosie.jpg | Nov 21 12:00 | (84, 4.5, -147) -> (142, 7, -147), FOV 70 | The walk from its west end through the first arch: Rosie (badge "Rosie / Fair grower") at the left, her giant, the free bed's sign at the right, giants beyond the arch, windmill and hills. |
| 01d-finale-nov21-lawn-low-rosie.jpg | Nov 21 12:00 | (80, 14, -178) -> (150, 4, -150), FOV 60 | A lower aerial from the north-west: Rosie's giant and the north row receding behind it, Fern's and Theo's at the right, the lantern string. The free bed's sign is cut at the right edge. |
| 01e-finale-nov28-lawn-view-rosie.jpg | Nov 28 12:00 | as 01a | The finale day's giants (15.0 to 19.7 wide; Rosie's is 18.8 and nearly fills her bed). RECOMMENDED. |
| 01f-finale-nov28-arch-hero.jpg | Nov 28 12:00 | as 01b | Bert's (15.0) and Fern's (16.5) giants crowd the arch; signs "Bert's... Fair... Tended 31..." and "Fern's... Fair... Tended...". |
| 01g-finale-nov28-gateway-rosie.jpg | Nov 28 12:00 | as 01c | The gateway with Rosie waving at the left and her Champion giant. SECOND CHOICE. |
| 01h-finale-nov28-east-pair.jpg | Nov 28 12:00 | (150, 3.2, -147) -> (186, 10, -147), FOV 66 | The two biggest, Mabel's (19.7, Champion) at the left and Theo's (17.7) at the right, flank the east end of the walk; their signs read "Mabel'... Fai... Tended..." and "Theo's... Fai... Tended...". Dramatic, but the cut text sits in the middle of the picture. |
| 02a-field-nov10-arch-signs.jpg | Nov 10 12:00 | (90, 4.4, -147) -> (140, 7.5, -147), FOV 70 | The old card's view (140/01b) with real giants: the first arch frames the walk, Rosie's giant at the left, Bert's, Fern's and Theo's beyond; "Rosie's... Fair... Tended 19..." on the left, "Prize bed / Plant it here" on the right. |
| 02b-field-nov10-gateway-rosie-plant-it-here.jpg | Nov 10 12:00 | (86, 4.5, -150) -> (140, 7, -150), FOV 68 | Rosie (badge) beside her giant, the lantern string, the first arch, and the free bed's sign "Prize bed / Plant it here" at the right. RECOMMENDED for "Tend your free giant". |
| 02c-field-nov10-lawn-view-rosie.jpg | Nov 10 12:00 | as 01a | The lawn view with the earlier, smaller giants (10.4 to 13.8 wide): the soil shows more, the five beds read as a field. |
| 02d-field-nov10-rosie-tending.jpg | Nov 10 12:00 | (88, 3.8, -171) -> (112, 7.5, -165), FOV 62 | Rosie from behind, tending in front of her giant (state "Tend"), Bert's smaller giant behind, the free bed's sign at the right edge. A person-and-giant frame. |
| 03a-sign-as-installed-field-nov10.jpg | Nov 10 12:00 | (98, 3.5, -149.5) -> (118, 4, -138), FOV 64 | EVIDENCE, not a candidate: Rosie's sign as installed ("Rosie's... / Fair... / Tended 19...") beside the free bed's "Prize bed / Plant it here", which reads in full. |
| 03b-sign-sized-by-signfix-field-nov10.jpg | Nov 10 12:00 | (124, 3.8, -146) -> (142, 5.5, -154), FOV 62, signs sized | EVIDENCE: Bert's and Fern's signs with PixelsPerStud 133.3 set client-side (d41-121): "Bert's Prize Pumpkin / Fair grower / Tended 15 days - Bronze" and "Fern's Prize Pumpkin / Fair grower / Tended 19 days - Bronze". A picture of the sized overlay, not of the game as installed; no other frame uses the patch. |
Cutting: tools/loading_pictures.py takes the middle 2,050 px by default. Row 0 of every frame is Studio's 1 px blue viewport border (average RGB 54, 105, 196 against the sky's 104, 164, 192; the left column too): a window that starts at y = 1 and is 2,048 wide drops it (the earlier captures carry the same border). Suggested rows for the tool: "Field": ("reports/v2/148-world-captures/02b-field-nov10-gateway-rosie-plant-it-here.jpg", None) or 02a to match the old look; "Weighoff" is untouched; a finale card from 01e, or 01g.

What the giants are in each clock (read in play from ClientFx.Growers: lbs, tend days, medal on the sign; width = the diameter in studs from the model's extents, height likewise):
| Giant (bed) | Nov 10 12:00 | Nov 21 12:00 | Nov 28 12:00 |
|---|---|---|---|
| Fern (Bed 2) | 7,220 lbs, 11.6 wide x 10.8 tall, Bronze, 19 days | 14,700, 14.7 x 13.6, Silver, 30 | 20,720, 16.5 x 15.3, Gold, 37 |
| Theo (Bed 3) | 8,835, 12.4 x 11.5, Silver, 19 | 18,130, 15.8 x 14.6, Gold, 30 | 25,620, 17.7 x 16.4, Gold, 37 |
| Mabel (Bed 6) | 12,205, 13.8 x 12.8, Silver, 19 | 25,185, 17.6 x 16.3, Gold, 30 | 35,650, 19.7 x 18.3, Champion, 37 |
| Rosie (Bed 4) | 10,500, 13.1 x 12.2, Silver, 19 | 21,610, 16.7 x 15.5, Gold, 30 | 30,570, 18.8 x 17.4, Champion, 37 |
| Bert (Bed 5) | 5,250, 10.4 x 9.7, Bronze, 15 | 11,200, 13.4 x 12.5, Silver, 25 | 15,750, 15.0 x 14.0, Gold, 31 |
The Prize bed holds 20. The last second before the finale (Sat 28 Nov 17:59:59 UTC) is 15.3, 16.5, 17.7, 18.8 and 19.8 wide (d41-122). No giant is drawn in Bed 1 (Pip's): it is the player's.

=====================================================================================================
3. HOW THE FRAMES WERE MADE
=====================================================================================================
- Five play sessions, each under the DevPlayLock (taken by d41-112 only when the lock was free and no other Dev attribute stood on ServerStorage; taken off by d41-115, which removes the DevSeasonClock only when it is one of my three clocks, the DevSeedJson only when it is my seed, the lock only when it is mine). Each was stopped by me; none was over 4 minutes and 10 seconds:
| # | Clock | About | Frames shot (delivered) |
|---|---|---|---|
| 1 | Nov 21 12:00 | 3 min 33 s | 8 (01c) |
| 2 | Nov 21 12:00 | 3 min 29 s | 10 (01a) |
| 3 | Nov 10 12:00 | 4 min 5 s | 8 (02a, 02b, 02c, 02d, 03a, 03b) |
| 4 | Nov 21 12:00 | 2 min 25 s | 5 (01b, 01d) |
| 5 | Nov 28 12:00 | 1 min 54 s | 4 (01e, 01f, 01g, 01h) |
35 frames were shot, 14 are delivered; the rest stayed in the session scratchpad, not in the repo.
- Seed and clocks: ServerStorage.DevSeedJson was the walkthrough's returning player, `{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000}}`, and ServerStorage.DevSeasonClock the clock of the row. The client had the five giants (ClientFx.Growers Giants 5) by the time play started, with the player on Patch 1 (so Bed 1 is hers and no Grower_ has BedIndex 1).
- The kit (world/d41-113-play-capture-kit-cards.luau, client datamodel): d41-66's with the one change ordered. It disables every PlayerGui ScreenGui, the core GUI and the two ScreenGuis in the CoreGui.TopBarApp folder (ScreenGuis enabled: []), and never empties a folder under ClientFx. The 16 trail dots were hidden by Transparency 1 and their emitters switched off and cleared by a render step every frame (info: "trail dots 16 (16 hidden)"). The camera is held at Last priority (the game sets it back to Custom after joining); the camera's distance also drives FairFolk's tiers, so the people near the field are drawn.
- The folk clock: FairFolk runs on the weigh-off round (600 s). The kit's round(300) sets the client-local DevRoundOffset on ClientFx.People so that the round time is 300 s and counting (natural round time at the call: 473.8, 336.0, 83.5, 408.1 and 103.7 s in the five sessions). At 300 to about 470 s Rosie stands at T4W (tend 57 to 482 s) and Bert at T5W (tend 210 to 468 s). Read in session 1 at the end: rosie (102.0, 3.2, -165.0) state Tend, bert (132.0, 3.2, -165.0) state Tend, the three Hub growers at their homes (state Home: no rota trip was due) and the board regular lingering at H_BOARD.
- Capturing: world/d41-114-capture-frame.ps1 fronts the Studio window (Studio stops redrawing its viewport behind another window), captures the viewport with d4-62-capture-jpg.ps1 -Crop "10,174,2566,1327" (2556 x 1153; the layout was confirmed with a full-window capture first: only the command bar open) and puts the previous window back. In this Studio the window title reads empty for about 2 s after the fronting, so each frame logs two "window not found" attempts before it saves; that is the retry working, about 9 s a frame. d41-116-crop-preview.ps1 makes the 16:9 previews I looked at.

=====================================================================================================
4. THE GROWER SIGNS (issue #16)
=====================================================================================================
Seen in every frame where a sign is near. Measured in play (d41-120, the Field clock, signs as installed; label sizes are AbsoluteSize in px):
| Sign | Giant scale | SurfaceGui PixelsPerStud | Sign canvas | OwnerLabel (text 52 px) | GrowerMark (32 px) | DaysLabel (44 px) | TextFits |
|---|---|---|---|---|---|---|---|
| Fern | 1.66 | 48.3 | 290 x 145 | 266 x 36 | 81 x 22 | 266 x 28 | false x3 |
| Theo | 1.77 | 45.1 | 271 x 135 | 248 x 34 | 76 x 20 | 248 x 26 | false x3 |
| Mabel | 1.97 | 40.5 | 243 x 122 | 223 x 30 | 68 x 18 | 223 x 23 | false x3 |
| Rosie | 1.87 | 42.6 | 256 x 128 | 234 x 32 | 72 x 19 | 234 x 24 | false x3 |
| Bert | 1.49 | 53.7 | 322 x 161 | 295 x 40 | 90 x 24 | 295 x 31 | false x3 |
- Cause: GrowerBeds.build parents each Sign (a clone of ReplicatedStorage.Assets.Ui.GrowerSign, SizingMode PixelsPerStud 80) to the giant model, and Model:ScaleTo scales a SurfaceGui's PixelsPerStud: 80 / scale gives the 48.3, 45.1, 40.5, 42.6 and 53.7 above to the decimal. The template's labels are authored for an 800 x 600 canvas (text 52, 32 and 44 px; a label is 0.98 x 0.29 of a panel that is 0.93 x 0.87 of the board), so on the shrunken canvas each label is shorter than its text, TextFits is false for all 15, and TextTruncate AtEnd leaves the first word and an ellipsis. (Even at scale 1 the 6 x 3 stud BedSign at 80 px per stud is a 480 x 240 canvas, which is smaller than 800 x 600.) The server's own sign on the player's bed is not under the model, so "Prize bed / Plant it here" reads in full.
- Fix, tested client-side (d41-121, nothing written to the place): PixelsPerStud = 800 / 6 = 133.3 on each Sign makes the 6 stud board carry the template's 800 px width: the labels become 733 x 99, 223 x 59 and 733 x 76 px, their text needs 396 to 425, 132 and 360 to 378 px, and 15 of 15 labels fit (before: 0 of 15). The line has to run after every ScaleTo (GrowerBeds.setScale), or the Sign must live on the BedSign instead of the scaled model. A first try that scaled the text sizes by 0.6 (d41-119) still truncated and is superseded.
- The scripter's report 146 read the labels' Text properties ("Rosie's Prize Pumpkin" / "Tended 7 days - Bronze" / "Fair grower"), which are right; nobody had looked at the rendered sign.

=====================================================================================================
5. VERIFICATION
=====================================================================================================
- No UI in any delivered frame (viewed): no HUD, no core GUI, no top bar, no gift page. What does show is world space: the bed signs and race boards (SurfaceGuis), the people's name badges (BillboardGuis, left on in every delivered frame), the lantern strings.
- Trail: no ClearAllChildren or Destroy in any chunk of this run (the one mention is a comment in d41-113's header). Output read after the fourth and the fifth session (the first three were not read afterwards; the kit and the trail handling were the same in all five): "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" and the Assistant's "The execute_luau changed camera type. Resetting from Enum.CameraType.Scriptable back to Enum.CameraType.Custom" (from the kit's look calls); no TrailDot error, no game warning. The error of report 145 came from the kit emptying ClientFx.Trail, as stated there.
- Dev attributes left: none anywhere (ServerStorage, Workspace, ReplicatedStorage, Lighting, StarterGui, StarterPlayer, ServerScriptService; d41-115 after every session and d41-92 at the end); DevPlayLock cleared after each session; no WB* object in Workspace (the kit's stand-ins and probes: none were made); no AgentHelpers; Studio in Edit.
- The world is unchanged: d41-92 at the end reads Map 827 / Hub 199 / FairNpc 6 / FolkMark 79 (14 on Terrain), torsos and the six hat Handles false/false (no dressing pass was run in this task), Lighting 16.5 / 2.2, one SpawnLocation (Map.Hub.SpawnLocation, enabled).
- No script, no UI instance, no luau-scripter or experience-designer instance was touched; Edit-mode calls were reads only (d41-110, d41-111, d41-118, d41-122, d41-92) plus the attribute writes of d41-112 and d41-115. The luau-reviewer was reading in Edit: each session was under 4 min 10 s and none ran while another held the lock.
- The saved chunk files equal what ran, with the differences said in their headers: d41-112 and d41-115 (the third clock and notes were added after the first sessions; the Field session ran d41-112 with its CLOCK line replaced, as the header says), d41-117 (description lines added when saved), d41-119 (superseded by d41-121; its one frame is not delivered).

TOTAL PART COUNT: 827 / 880 (Map; 838 / 880 in the Halloween dressing; Hub 199; no part added by this run)
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), unchanged (the only SpawnLocation, enabled)

REMOVED: None

ROLLBACK:
- Nothing in Studio changed, so there is nothing to undo there: the Dev attributes were set and removed within each session, and the play sessions' client-local changes (camera, GUIs, trail dots, signfix) went when play stopped.
- Files: delete reports/v2/148-world-captures/ and world/d41-110 to d41-122, or revert the commit that adds them. Report 145's install (world/d41-90-install.luau MODE "undo") is unaffected.
- Lighting: unchanged. Nothing was saved or published; Alt+P is Aiden's.

ISSUES:
#16 [MEDIUM]: the growers' bed-sign overlay shows only its first word and an ellipsis on all five signs
Location: src-mirror/StarterPlayer/StarterPlayerScripts/Client/GrowerBeds.luau (build: sign.Parent = model; setScale: model:ScaleTo) and ReplicatedStorage.Assets.Ui.GrowerSign (labels OwnerLabel 52 px, GrowerMark 32 px, DaysLabel 44 px authored for 800 x 600); seen at Workspace.ClientFx.Growers.Grower_<id>.Sign
Expected: "Rosie's Prize Pumpkin" / "Fair grower" / "Tended 30 days - Gold" (the labels' Text, as report 146 read them)
Actual: "Rosie's..." / "Fair..." / "Tended 19..." (TextFits false on 15 of 15 labels; PixelsPerStud 40.5 to 53.7 because ScaleTo shrinks it with the giant)
Impact: every player near the field sees cut text, and the "Fair grower" mark that the overlay exists to show reads "Fair..."; any card frame with a sign near the camera shows it
Fix: luau-scripter - run `sign.PixelsPerStud = 800 / bedSign.Size.X` (133.3) after every ScaleTo in GrowerBeds.setScale and when the sign is built, or parent the Sign to the BedSign instead of the giant model (tested client-side: 0 of 15 -> 15 of 15 fit, d41-121); experience-designer - or re-author the template's label sizes for a 6 x 3 stud board instead of 800 x 600. I re-take the sign frames after the fix on request (the kit is in world/d41-113)

#17 [LOW]: the Finale clock's giants are smaller than expected
Location: DevSeasonClock 1795262400 and Content.Seasons[1] (openAt 1792771200, finaleAt 1795888800); FolkRules.growerLbs
Expected: "giants about 15-20 studs" at Sat 21 Nov 12:00 UTC
Actual: 13.4 to 17.6 studs wide (Bert 13.4, Fern 14.7, Theo 15.8, Rosie 16.7, Mabel 17.6); 15.0 to 19.7 on Sat 28 Nov 12:00 UTC, 15.3 to 19.8 at the last second before the finale
Impact: none for the game; the Finale card at the clock named shows a field of 13 to 18 stud giants and Bert's is the smallest
Fix: Game Master - choose 01a to 01d (the clock named) or 01e to 01h (the finale's day); I took both. If the finale card is for the finale's own day, Nov 28 is the clock

#18 [LOW]: Bed 1 is empty in every BedWalk frame
Location: Workspace.Map.FestivalField.PrizeBeds.Bed1 (the player's bed) and the "pip" row of Content.FairFolk (bed 1)
Expected: n/a (as designed: a player holds Patch 1's bed, so the keeper's giant is not drawn there)
Actual: bare soil with the sign "Prize bed / Plant it here" at the near right of every walk-level frame
Impact: the "five giants" frames show five giants and one empty bed, which suits the Field card's "free giant" and is odd for the Finale's "every Prize Pumpkin is weighed"; it sits at the near right under the arch in 01c, 01g, 02a and 02b, and beside the race boards in 01a, 01e and 02c
Fix: none needed; with the walkthrough's seed and one player this is what the field looks like. A seed that plants the player's own Prize pumpkin would fill it, if the Game Master wants six giants

WAITING ON AIDEN:
- None (nothing in Studio changed; the studio_ui gate of reports 141 and 145 stands as recorded)

READY FOR REVIEW
