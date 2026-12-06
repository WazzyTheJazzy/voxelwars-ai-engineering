=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 ("Heavyweight Harvest" on Roblox; live v686 = Drop 4.1.3), Drop 4.1.4 "Marmalade's rounds": the heart template. Report 211.
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697)
- Calls:
  - 1 list_roblox_studios, 1 get_studio_state, 2 search_game_tree, 3 script_grep, 2 inspect_instance.
  - 7 execute_luau (Edit): 3 writes, each starting with the place guard, and 4 reads.
  - 1 screen_capture, 1 get_console_output.
  - 2 script_read calls were refused for a missing parameter, so I read the same code in the mirror.
- DevPlayLock was nil. I ran no play session and wrote no script Source.
- I did not save or publish, front, resize or PrintWindow any window, or use computer-use.
- The capture's temporary camera went back to where it was, (-8, 5.5, 4).
Report path: T-Interactive/games/giant-pumpkin/reports/v2/211-experience-designer-cat-heart.md (this text is for you to file; I did not write it)
Architecture: none named. The spec is report 206 ("EXPERIENCE-DESIGNER (build mode, later)", the #kit row "A stroke", Pip's beat) and the board art/board-cat/index.html (#kit, #pip, #build).
Mode: build
Input note: the build inputs arrived in other shapes, and I used them as given:
- Board and pick: Aiden's "build it" (2026-10-22).
- Place guard: from Rules.
- Handoff out: the HANDOFF block below; no file was written.
- Portraits: none, because the heart is Frames by design.

SUMMARY: ReplicatedStorage.Assets.Ui.CatHeart is built: the board's 7 x 6 pixel heart (#e2526a with one #f7a1ae shine pixel) on a stud-sized BillboardGui, inside a CanvasGroup the scripter fades. It is a disabled template with no script; StallCat pools two clones on Terrain anchors and gives each stroke one heart that pops in, rises 1.2 studs over 1.2 s and fades. Studio drew at 15 frames a second, and one capture shows the heart over today's cat at the counter's end. A second heart at 50% faded evenly, so the CanvasGroup works inside a BillboardGui, the game's first CanvasGroup.

SPEC: none (report 206 and the board are the spec)

BUILT:
- ScreenGuis: none; this is world UI, one BillboardGui template.
- Elements: 11 (BillboardGui 1, CanvasGroup 1, UIScale 1, UIAspectRatioConstraint 1, Frame 7). FX templates: 0.
- Templates edited: ReplicatedStorage.Assets.Ui.CatHeart (new). Nothing else touched.
- Mobile check: 844x390 issues 0, 1920x1080 issues 0, passes 1. No ScreenGui was added, so I checked world-UI sizes instead (numbers under principle 7).
- Console clean: yes. Only Studio's own UIBlox FoundationProvider warnings appear.
- Template, read back property by property and with inspect_instance on CatHeart and Heart.Shine:
  - CatHeart (BillboardGui):
    - Enabled false, Active false, Adornee nil, ResetOnSpawn false.
    - Size {0.595,0},{0.51,0}: studs only, SizeOffset 0, so it is the same world size on a phone and a desktop.
      - This is the board's 0.085-stud voxel (heart.py), so it matches the renders Aiden approved.
    - LightInfluence 0, Brightness 1, as the other Ui templates are.
    - MaxDistance 60 = Balance.Folk.NearStuds (mirror Balance.luau:613).
    - StudsOffset, StudsOffsetWorldSpace, ExtentsOffset and ExtentsOffsetWorldSpace all 0.
    - ZIndexBehavior Sibling.
    - ClipsDescendants false, so the pop's Back Out overshoot is not cut for its frame or two.
    - AlwaysOnTop false, on purpose:
      - The heart belongs to the stall's world like the cat.
      - With true it would draw over Pip's face and show through the stall's closed back and sides.
      - Its column is clear: rays up from the counter's end hit StallSign at y 9.0 and StallBody at y 10.0. The rise tops out near y 7.8.
  - Heart (CanvasGroup):
    - GroupTransparency 0, GroupColor3 white, BackgroundTransparency 1.
    - AnchorPoint 0.5,0.5, Position {0.5,0.5}, Size {1,1}.
  - Heart.PopScale (UIScale): Scale 1. The house name, as on RibbonPin, PlaceTag and FolkSay. It scales about the centre.
  - Heart.UIAspectRatioConstraint: 7/6, FitWithinMaxSize, Width. It keeps the pixels square if a pixel offset is ever added to Size.
  - The pixels:
    - Six red Frames: LobeLeft, LobeRight, Band, Middle, Lower, Tip (ZIndex 1).
    - One Shine Frame at cell (1,1) (ZIndex 2).
    - They are overlapping blocks, not 27 single pixels. The CanvasGroup composites them before the fade, so overlaps never darken and no seam can open between rows.
    - The painted mask equals the board's row for row: .HH.HH. / HLHHHHH / HHHHHHH / .HHHHH. / ..HHH.. / ...H...
  - Scripts inside: 0. Nothing animates in the template.
- Capture: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\ea123f95-0d02-4ebf-ab54-bd3a1f5b2c0e\scratchpad\d211\catheart-capture.jpg (the source is tool-results\mcp-Roblox_Studio-blob-1792642485509-yh2r87.jpg).
  - Studio measured 15 RenderStepped frames in 1.00 s.
  - The setup:
    - The test part was invisible, Archivable false, with CanQuery, CanTouch and CanCollide false.
    - It sat at (-38.6, 7.15, 4.9), 0.35 above the top of today's cat's Head (6.80).
    - The camera was 6.00 studs away, toward the shop.
    - One clone was opaque; a second sat 0.6 higher at GroupTransparency 0.5.
    - The viewport was 296x481, so the heart was about 34 px wide.
  - What it shows:
    - The pink heart sits just over his ears and reads clearly against the stall's dark shelf.
    - The half-faded heart is even, with no darker overlaps.
  - The part and both clones were destroyed straight after. A whole-game scan finds no leftovers, and the only CatHeart is the template, Enabled false.

PRINCIPLES CHECK:
- 1 World first: PASS — the heart is world-space at the counter, with no panel and no ScreenGui. It is hidden by the stall the way the cat is.
- 2 Show, don't tell: PASS — it is a picture: pixels, colour and motion, with no text in the template.
- 3 Every action answers back: PASS — each of Pip's strokes gets one heart that pops, rises and fades. It is silent by design, because the purr stays out (report 206).
- 4 One clear goal: PASS — no HUD element is added and the goal chip is untouched.
- 5 The fair is alive: PASS — a small warm beat at the stall, about every 150 s on average.
- 6 Players' words: PASS — there are no words.
- 7 Phone first: RISK — on an 844x390 phone (FOV 70):
  - From the shop view (about 18 studs) the heart is about 9 x 8 px and rises about 19 px. That is about 1.3 px per heart pixel, so it reads as a small pink heart but the notch softens.
  - At 14.5 studs it is about 11 x 10 px; at 10 studs about 17 x 14 px.
  - In the shop view it is born near (388, 152) and ends near y 133. That keeps it clear of the 58 px top band, the HUD chips (bottom edge y 112) and the jump zone.
  - It ends about 9 px under Pip's name plate. I worked that out from his hat top (8.0) and the board's phone camera.
  - On a 1920x1080 desktop it is about 26 x 22 px from the shop view and about 46 x 39 px at 10 studs.
  - At MaxDistance (60) it is about 3 px on a phone, then hidden.
- 8 Calm, kind and honest: PASS — a friendly heart for a contented cat: affection for a pet, not romance. Three hearts come about 1.1 s apart, well under 3 a second, with no flashing. Nothing is paid or timed, and nothing looks like gambling.
- 9 Test hooks never shape the UI: PASS — tests use stable Names and readable state (Enabled, StudsOffsetWorldSpace, GroupTransparency). Nothing was added for tests.

HANDOFF:
- report (build): 11 elements, 1 moment (a stroke's heart), 0 open questions. This block is the handoff.
- Tree:
  - CatHeart (BillboardGui; Enabled, Adornee, StudsOffsetWorldSpace, MaxDistance)
    - Heart (CanvasGroup; GroupTransparency)
      - PopScale (UIScale; Scale)
      - UIAspectRatioConstraint
      - LobeLeft, LobeRight, Band, Middle, Lower, Tip, Shine (Frame; never touched by code)
- Init (StallCat, client only):
  - Find the template with ClientState.find(Assets.Ui, "CatHeart", "BillboardGui"). If it is missing, run without hearts and stay silent, as FairEvents does without its moon.
  - Make Cat.HeartsAtOnce (2) pool entries. Each is:
    - an Attachment CatHeartAnchor<i> under workspace.Terrain, which sits at the origin unrotated, so Position is the world point (the house's RipeBeacon, MoonBillboard and Sfx pattern);
    - a template clone with MaxDistance = Balance.Folk.NearStuds, Adornee = anchor, Parent = anchor, Enabled false.
  - Do not adorn the Head. It turns and lifts into Pip's hand, so a heart on it would sway with him and rise along his tilted head; a heart that has left him floats free.
- Each stroke:
  - Timing:
    - Spawn one heart at each stroke's start: 2.75, 3.85 and 4.95 s after his landing (report 206).
    - Spawn only while the cat is in the Near tier (within Folk.NearStuds and on screen); MaxDistance is the backstop.
    - Under ReducedMotionEnabled no stroke runs, so no heart spawns.
  - Picking an entry:
    - Take the free entry, otherwise the one shown longest. Cancel that entry's running tweens first.
    - Keep a use counter per entry, so an earlier end timer never hides a reused heart.
  - Setup, in this order:
    1. anchor.Position = (Head.X, Head.Y + Head.Size.Y/2 + Cat.HeartAboveStuds, Head.Z), using the clone's Head union at that frame. HeartAboveStuds 0.35 puts the heart's tip about 0.1 stud over his ears, as in the capture.
    2. heart.StudsOffsetWorldSpace = 0.
    3. Heart.GroupTransparency = 0.
    4. heart.Enabled = true.
    5. Start the pop and the rise.
  - Rise:
    - Tween StudsOffsetWorldSpace, the billboard's world-space offset, from 0 to (0, Cat.HeartRiseStuds = 1.2, 0) over Cat.HeartSeconds = 1.2, with settle easing (Quad Out). It is the same call shape as Fx.float.
    - Not StudsOffset: that is camera space, so when you look down at the counter the heart would slide toward the camera's up instead of rising.
  - Fade:
    - Hold Heart.GroupTransparency at 0 for HeartSeconds/2.
    - Then tween it to 1 over HeartSeconds/2 with leave easing (Quad In), using a TweenInfo delay or task.delay.
    - Why the hold: a heart that fades from its first frame is half gone before the eye finds a 9 px shape on a phone.
  - End: at HeartSeconds, set Enabled false and return the entry to the pool.
  - Two hearts overlap for 0.1 s at 3.85 s and 4.95 s, never three.
- Teardown: destroy both anchors; the hearts go with them.
- New Balance.Cat keys, beside report 206's HeartRiseStuds 1.2 and HeartSeconds 1.2: HeartPopFrom 0.6, HeartAboveStuds 0.35, HeartsAtOnce 2.
- Test hooks:
  - workspace.Terrain.CatHeartAnchor1.CatHeart and CatHeartAnchor2.CatHeart.
  - Enabled: at most 2 are true. A heart is true from its stroke's start for HeartSeconds, so the last one outlives KeeperPet "Stroking" by about 0.1 s.
  - StudsOffsetWorldSpace.Y climbs 0 to 1.2; Heart.GroupTransparency goes 0 to 1.
- Cost:
  - 3 tweens per heart, at most 2 hearts, so 6 tweens for 0.1 s.
  - Two CanvasGroup textures of about 10-60 px; no per-frame code.
- CatHeart <- StallCat, each of Pip's strokes (KeeperPet "Stroking") : a pooled clone on its Terrain anchor is enabled above Marmalade's Head, rises 1.2 studs (StudsOffsetWorldSpace) over 1.2 s, then is disabled | motion settle (Quad Out) at Cat.HeartSeconds | sound none | fx none
- CatHeart.Heart.PopScale <- the same spawn : Scale from Cat.HeartPopFrom (0.6) to 1 | motion pop (Motion.PopSeconds 0.18, Back Out; Fx.popIn) | sound none | fx none
- CatHeart.Heart <- the same spawn : GroupTransparency held at 0 for HeartSeconds/2, then to 1 over HeartSeconds/2 | motion leave easing (Quad In) over HeartSeconds/2 after a HeartSeconds/2 delay | sound none | fx none

ISSUES:
#1 [LOW]: The heart is small on a phone from the shop spot
Location: ReplicatedStorage.Assets.Ui.CatHeart.Size {0.595,0},{0.51,0}
Expected: a crisp pixel heart   Actual: about 9 x 8 px at about 18 studs on 844x390 (1.3 px per heart pixel)
Impact: phone players see a small pink heart whose notch softens. The stroke itself still reads.
Fix: experience-designer — if the first rendered phone capture shows a blob, set Size to {0.7,0},{0.6,0} (a 0.1-stud pixel, about 11 x 9 px). No code changes.

#2 [LOW]: The start height was set on today's cat, not Marmalade_Walk
Location: Cat.HeartAboveStuds 0.35; ReplicatedStorage.Assets.People.Marmalade (not in Studio yet, report 209)
Expected: the tip about 0.1 stud over his ears in the loaf, and the top of the rise under Pip's name plate   Actual: checked only over today's 3-part cat (Head top 6.80)
Impact: if the new head's box differs, the heart could start in his ears or float too high
Fix: luau-scripter — the start point is measured from the clone's Head box at runtime, so it follows the new model. In the first play capture, check the ear clearance and the plate gap, and tune HeartAboveStuds if needed.

WAITING ON AIDEN:
- None. No paid asset, no upload, no Studio UI action, and no maturity answer changes: a heart over a petted cat is pet affection.

READY FOR REVIEW
