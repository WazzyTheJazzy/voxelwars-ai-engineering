=== EXPERIENCE REPORT ===
Run: VoxelWars Release 2 (Wardrobe), Slice 11 VFX, F captures for Aiden's F review (ask 63), before K3b, 2026-11-18
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-s11-f-review.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md (+ reports/v1/wardrobe-art/mythic-fx-spec.md sections 9 and 11.6)
Mode: look

SUMMARY: Every one of the 29 effects now has at least one real still: the 21 Slice 11 rows and the 8 Mythic and Legendary item effects, in the town or the dressing room. They are on one numbered review page (Good / Redo per effect, the WinFx framing question, and the 5 open calls). The worst finding is that no aura shows in the town. The aura ring is placed 3.4 studs under the root, but this character's root is 3.05 above the floor, so the ring sits about 0.23 studs under the floor (measured). Bubbles, Snow and Blossom read as the same white ribbon. Three Mythic bodies (Meteor Shower, Starwell, Ember Spiral's haze) wash out against the daylight town. The session was cut at 20:33Z: OpenFront came to the front, so the match stills and today's match readings were not taken.

PAGE
- File: T-Interactive/games/voxelwars/reports/v1/wardrobe-art/s11-f-review/index.html (47.7 KB), images in img/ next to it: 53 JPEGs, 6.04 MB total, largest 140 KB.
- Checked in the browser pane through a local server: all 57 image references load, no horizontal scroll at 375 px, light and dark themes, no console errors. The Good/Redo tally builds "all good except 7 and 12 (Redo)" as Aiden taps.
- Saving answers uses the same db pattern as s10-review (collections `verdicts` with doc ids e1..e29 holding {n, verdict "good"|"redo", note}, and `answers` with q ids mythic-match, two-mythic, names, crowd, void-pause). The Game Master publishes it with the `db` capability. Without it the page still reads and says "reply in chat". Not published by me.
- Real stills only: full frames scaled down. Captions marked "Close" are crops of the same frame. There are no drawings, overlays or edits.

SESSION CONDITIONS
- 20:15:42Z start. Game check 20:17:44Z: foreground "Claude" (claude.exe), idle 0 s, RobloxPlayerBeta pid 33160 with no window. Steam (58584) and Epic Games Launcher (56008) were running with no window. These are launchers, and no game process was running.
- Studio id 0623995e... unchanged all run (no Team Create drop). Edit before play: 155 scripts, digest 1850393607, DevPlayLock nil (ServerStorage and workspace), KitArt.Fx 34, Edit RenderStepped 16/s (Studio behind the Claude app), viewport 2554x1153.
- Claimed ServerStorage DevPlayLock "s11-f-review 1795033187", then started play. The Client read 46 RenderStepped a second; ProfileLoaded true; Assets.Fx.Cos 34. Server t134Begin: ok, granted 34, wear Trail_Void + Head_PrismHalo, snapshot taken.
- Transport: metaGrant `wear` (MetaHarness) to switch Aura, Head and Cape in the town; character_navigation to Workspace.Map.LockerBooth.PromptAnchor plus E (the Locker prompt); user_mouse_input clicks on PlayerGui Locker paths (EffectsTab, KillFxChip, WinFxChip, DropTrailChip, AuraChip, ItemCard_*, CloseButton). Town camera held by a client RenderStep binding (unbound and set back to Custom by task.delay before the room).
- Stills: a PrintWindow capture of Studio's viewport child window, from my scratch scripts. It takes no focus, moves no OS mouse and sends no input. Bursts were captured about 0.15 s apart, timed against a client-side log of each CosFx_Kill_/Win_ instance's start (DateTime ms). That gives the "x s in" times in the captions. No screen_capture was used and no Studio shortcut was sent.
- 20:33:14Z game check (about 13 minutes into play): foreground "OpenFront (ALPHA) - Opera", idle 0. The rule names OpenFront, so I stopped. I made one restore call first, in the hub: t134End returned ok, restored true, differences []. Then I stopped play; get_studio_state showed Edit only.
- End state (Edit): DevPlayLock cleared (read back nil). 155 scripts, digest 1850393607 (same as before). 0 CosFx_* under Workspace, Terrain and the camera; no FxProbeRigs, no CutsceneTrailWisp, no WardrobeClone, no AgentHelpers. No harness match was ever started. My client-only helpers (F11CamCfg, F11FxLog, DescendantAdded watchers) existed only inside the play session. Nothing saved or published; no script, instance or Theme row changed.
- 20:41:49Z: OpenFront still in front. I did not resume play.

CAPTURES (item -> file in img/ -> what it shows -> judgement)
Effects (page numbers):
- 1 Soap Bubbles -> e01-soap-bubbles-room -> room trail lap: a wide see-through white ribbon; no bubbles visible -> lean Redo (reads like 2 and 3)
- 2 Snow Flurry -> e02-snow-flurry-room -> plain white ribbon -> lean Redo (same)
- 3 Blossom -> e03-blossom-room -> pale ribbon, faint pink tail -> lean Redo (should read pink)
- 4 Starlight -> e04-starlight-room -> blue-violet ribbon with light streaks -> Good
- 5 Storm -> e05-storm-room, e05-storm-room-b -> grey-blue streaked ribbon, Legendary width -> Good
- 6 Poof -> e06-poof-room-0.26s (close), e06-poof-room-0.39s -> soft white cloud at the post's foot, about 3.4 x 2.3 studs, gone by 0.9 s -> Good
- 7 Confetti Pop -> e07-...-0.45s, e07-...-0.72s (close) -> confetti jumps up the post to head height and flutters down -> Good
- 8 Leaf Pile -> e08-...-0.69s, e08-...-0.85s (close) -> orange leaves swirl low round the post -> Good
- 9 Pumpkin Pop -> e09-...-0.24s, e09-...-0.39s (close) -> orange burst with gold sparks -> Good
- 10 Thunderclap -> e10-...-0.09s (close, blue floor ring), -0.26s (close, sparks), -0.60s -> no tall bolt in any frame -> look again (capture 2 not proven)
- 11 Starburst -> e11-...-0.68s, e11-...-0.85s (close) -> gold stars fan out to head height -> Good
- 12-15 Fireflies, Leaf Swirl, Frost Ring, Hearth Glow -> e12..e15-*-town -> nothing at the feet on the pale paving, by day -> lean Redo (placement fault, issue #1)
- 16 Void Ring -> e16-void-ring-town, -town-feet (low look: no ring), -room-today, -room-nov16 (faint ring) -> lean Redo (same fault)
- 17 Confetti Shower -> e17-...-0.25s, -0.72s, -nov16 -> pieces fall in from above the shot; only a few in frame -> Good effect, needs the taller shot
- 18 Fireworks -> e18-...-0.88s, -1.40s, -nov16 -> pink, blue and gold bursts over the head; top bursts touch the edge -> Good, taller shot
- 19 Gold Rush -> e19-...-0.53s, -0.82s -> coins burst round the body and drop -> Good (fits)
- 20 Victory Beam -> e20-...-0.33s, -0.80s -> white light column through the clone, then a gold glow -> Good (the beam leaving the top suits it)
- 21 Starfall Crown -> e21-...-0.55s, -0.88s, -nov16 -> gold star ring round the body; the big star lands on the head; its fall starts above the shot -> Good, taller shot
- 22 Ember Spiral (Flame Halo) -> e22-ember-spiral-town -> only a faint warm haze and one ember by day -> look again (weak by day)
- 23 Prism Rays (Prism Halo) -> e23-prism-rays-town, -town-close, -room -> wide rainbow corona behind the head, rays and glints; face and hat clear -> Good
- 24 Meteor Shower (Starfall Cape) -> e24-meteor-shower-town -> a meteor off the shoulder and cape stars; the band of sky is not visible against the town -> lean Redo (spec lever: band LightEmission toward 0.6)
- 25 Starwell (Void Cape) -> e25-starwell-town -> the cape's own rift glow only; the well does not show by day -> lean Redo (same lever)
- 26 Gilded Gleam (Crown) -> e26-gilded-gleam-town -> no gleam or dust in the frame -> look again (one frame, sparse effect)
- 27 Lantern Drift (Ember Lantern Crown) -> e27-lantern-drift-town -> no lanterns in the frame -> look again
- 28 Firefeathers (Phoenix Cape) -> e28-firefeathers-town -> a warm feather lifting off the hem -> Good (small accent by design)
- 29 Static Crackle (Thunder Cape) -> e29-static-crackle-town -> a blue-white spark arc along the hem, calm -> Good
- Extra: x-void-trail-room (Void trail and its stars, room), x-flipbook-cells-nov16 and x-flipbook-cells-later-nov16 (reused from s11-front for check 3).

Build Order step 5 captures 1-8:
1. Size scale -> e06-poof-room-0.26s -> I placed no 2-stud part (that would have added an instance), so the post is the reference. The scale comes from camera projection: the floor point at viewport (1253, 865) and 10 studs up at (1250, 111), at 2554 wide, so about 47 px a stud in the 1600-px frames. Fx_Puff cards (Size 1.6 -> 3.2, attachment 1 stud up) make a cloud about 3.4 studs wide and 2.3 tall at 0.26 s. Roblox draws Size as studs: keep Theme.Fx.Cos.SizeScale = 1. SHOWN.
2. Thunderclap's bolt -> e10-* -> Fx_Bolt (Size 10, lifetime 0.3, FacingCamera, LE 0.8) is absent at 0.09 s and 0.26 s; the ring and sparks are present. NOT PROVEN.
3. Flipbooks -> reused 16 Nov stills (one cell per particle, cells advance). The OneShot end is not shown. PARTLY.
4. LightEmission over grass and the warm floor (R5) -> the town spawn area is pale paving now, with no grass in the hub. Over it by day the auras and the Ember Spiral, Meteor Shower and Starwell bodies do not read; Prism Rays does. Over the warm room floor every KillFx and WinFx reads. Grass (a match) was not reached. PARTLY; R5 confirmed on bright ground.
5. Trails -> e01..e05 -> ribbons face the camera, taper and keep their widths in the lap; Bubbles, Snow and Blossom look alike. Sparks at 30 studs on a phone: NOT TAKEN.
6. ZOffset -> Prism Rays' corona sits behind the head with the face readable; Starfall Crown's ring passes behind the body. The other three Mythic bodies are too faint by day to judge. PARTLY.
7. C134 crowd -> not re-measured today (the session was cut before the match). On the page as the running-game readings of 15 Nov (roblox-playtester-s11-c134.md): hub 107.55/120 (low-end 38.84/60), fight 67.72/80, win 21/80, room 89.07/120; orbit moves 4.
8. Test 7 memory -> today, room open (Client GraphicsTexture): 112.87 MB on open, 113.68 after the KillFx cards, 114.09 after the WinFx cards, 110.11 on the trail and aura tabs. From 16 Nov: room peak 118.22, 8-dressed match 110.5. Cap 150: PASS. Not re-measured in a match today.
mythic-fx-spec section 9: item 1 point emission SHOWN (every part of a KillFx set logs the same x,z at the floor point). Item 2 PARTLY (one meteor head-first). Item 3 not judged (needs motion). Item 4 PARTLY (as capture 6). Item 5 SHOWN (as capture 1). Item 6 NOT TAKEN. Item 7 earlier readings. Item 8 NOT RUN (phone MicroProfiler). Item 9 SHOWN (15 Nov, 4 moves). Item 10 PARTLY (the corona stays put; the turn needs motion). Item 11 PASS (memory).
Section 11.6: item 1 not seen (26). Item 2 NOT TAKEN. Item 3 not seen (27). Item 4 PARTLY (calm arc, no strobe seen; the rate needs motion). Item 5 PARTLY (the feather lifts off the hem; direction needs motion).

WINFX FRAMING (R2-S11-WINFRAME): A TALLER SHOT IS NEEDED
- The WinFx chip uses ChipShots.WinFx = "Full" (Boxes.Full: Center y 4.4, Size y 7.4, top 8.1). Measured on today's desktop frame: a point 10 studs above the clone's feet projects to viewport y 89 of 1153, and 12 studs to y -70, so the frame top is about 11 studs up.
- Starfall Crown's falling star and the top Fireworks bursts start at 10.6-13 studs, and Confetti Shower falls from above. The player sees each effect's end but not its start, and the clone stands small and low with a lot of floor below it. Gold Rush and Victory Beam are fine as they are.
- Exact rows (Theme.Wardrobe; NOT applied):
  Boxes:     WinFx = { Center = Vector3.new(0, 6.9, 0), Size = Vector3.new(8, 13.8, 8) },
             WinFxPhone = { Center = Vector3.new(0, 6.9, 0), Size = Vector3.new(4, 13.8, 3) },
  Shots:     WinFx = { Box = "WinFx", Detail = "Upper", Yaw = 30, Pitch = -4, Fov = 50, Margin = 0.08, PhoneBox = "WinFxPhone" },
  ChipShots: WinFx = "WinFx",   -- was "Full"
- Condition: C133 Shots (WardrobeHarness) must solve the new box at Desk, Phone844 and Phone772 with the camera inside Room.CameraBox (Max Y 20.5). If it does not fit, raise Fov toward FovMax 60. R7 (Thunderclap's 10-stud bolt in Boxes.Fx, 8 high) stays open, because no bolt was seen.

PUNCH LIST:
#1 [HIGH]: Auras are buried under the floor in the town (all 5) and sit low in the room
Location: StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (feet frame `CFrame.new(0, -COS_FX.RootAboveFeet, 0) * source.CFrame`, and the WinFx feet frame) with ReplicatedStorage.Shared.Theme Fx.Cos.RootAboveFeet = 3.4
Expected: the ring flat on the floor round the feet, the motes rising from it.   Actual: town: root y 210.750, floor (SpawnLocation top) 207.700, a gap of 3.05. Aura ring attachment y 207.470 (0.23 under the floor), mote attachment 207.650 (0.05 under). Room clone: root 5004.25, aura attachments 5000.97 and 5001.15. No aura of the 5 is visible in any town still, the Void Ring included (e12-e16).
Impact: a bought or won aura shows nothing in the town, which is the only place auras play.
Fix: architect + luau-scripter — set Theme.Fx.Cos.RootAboveFeet to this rig's 3.05 (or place feet frames from a down-ray or HipHeight plus the root's half-height). Check that the WinFx feet parts and CosFxService's no-hit KillFx fallback (`fromRoot - RootAboveFeet`) still look right. Then retake 12-16 over the paving.

#2 [MEDIUM]: The WinFx room shot cuts the opening of Starfall Crown, Fireworks and Confetti Shower
Location: Theme.Wardrobe.ChipShots.WinFx = "Full" (Boxes.Full)
Expected: each win effect whole in the preview.   Actual: the frame top is about 11 studs above the feet; the effects start at 10.6-13.
Impact: the preview shows the end of the effect the player is choosing, not its start.
Fix: luau-scripter — the four Theme rows under WINFX FRAMING, then C133 Shots re-run (only if Aiden agrees on the page).

#3 [MEDIUM]: Soap Bubbles, Snow Flurry and Blossom read as the same white ribbon
Location: ServerStorage.KitArt.Fx.Fx_Trail_Bubbles / Fx_Trail_Snow / Fx_Trail_Petals (trail Color and texture contrast), fx-manifest "trails" rows
Expected: each trail recognisable in a glance (principle 2).   Actual: e01-e03 are near-identical white sweeps in the lap; no bubbles, flakes or petals are visible.
Impact: three different rows (Common, Uncommon, Rare) feel like one item.
Fix: experience-designer — propose a tint per trail (Bubbles pale aqua, Snow ice blue, Blossom clear pink) as manifest colour rows and regenerate the three templates. No new upload is needed if only Color changes; this applies only if Aiden marks 1-3 Redo.

#4 [MEDIUM]: Meteor Shower and Starwell bodies (and Ember Spiral's haze) do not read in the daylight town (R5)
Location: art/kit/fx/mythic/mythic-manifest.json body emitters (frozen.json pins them)
Expected: the band of sky, the well and the heat column read round the item (spec section 1).   Actual: e22, e24 and e25 show only the item's own glow plus a meteor or an ember.
Impact: two of the four Mythic effects look like no effect from behind in the town.
Fix: experience-designer — the spec's own lever (body LightEmission toward 0.6, or opacity), as a frozen change only after Aiden marks them Redo; then retake.

#5 [MEDIUM]: Thunderclap's bolt not seen (capture 2)
Location: Fx_KillFx_Thunder.Bolt_1.Fx_Bolt (Size 10, Lifetime 0.3)
Expected: one tall bolt flash.   Actual: absent at 0.09 s and 0.26 s; the ring and sparks are present.
Impact: the Legendary kill effect may look like a smaller Starburst.
Fix: Game Master (next session) — a frame-stepped look: a client watcher that reads the Bolt emitter at emit time, and a capture 30-60 ms after the start. If it never draws, luau-scripter checks its EmitAt and texture.

#6 [LOW]: Gilded Gleam and Lantern Drift not seen in single town frames
Location: e26, e27
Fix: Game Master — 2-3 frames each, closer, against a darker background; then Aiden judges.

#7 [LOW]: Not taken (session cut by a game in front)
Location: this run
Actual: KillFx and WinFx in a real match on grass; Sparks at 30 studs and the tier step at 15/30 studs on a phone-sized view; today's crowd and memory readings in a match; motion checks (LockedToPart, Prism Halo spin, VelocityParallel, Firefeathers direction, Static Crackle rate).
Fix: Game Master — a 25-minute follow-up when no game is in front, after #1 is fixed (it also retakes 12-16).

PRINCIPLES CHECK:
- 1 World first: PASS — every effect lives on the character, at the post or on the clone; no new panel; the review runs in the existing room.
- 2 Show, don't tell: RISK — auras invisible (#1); three trails look alike (#3); two Mythic bodies faint by day (#4).
- 3 Every action answers back: PASS — every card tap plays its effect at once on the post or clone (logged start within the click). The planned silence (decision 16, no verified sounds yet) is still a gap for the audio step.
- 4 One clear goal: PASS — no change to goals or onboarding in this slice.
- 5 The fair is alive: RISK — the auras, the town's main ambient effect, do not show; Prism Rays and the trails do.
- 6 Players' words: PASS — Soap Bubbles, Confetti Pop, Starfall Crown, "Trying on", "Shows in the town only"; no engine words on screen.
- 7 Phone first: RISK — desktop stills only (2554x1153); no phone-size or 30-stud look was possible this run.
- 8 Calm, kind and honest: PASS — friendly bursts, no gore, no strobe seen (Static Crackle calm); no paid path or odds in this slice.
- 9 Test hooks never shape the UI: PASS — readings through HarnessCall, attributes and client logs; nothing added to any GUI.

HANDOFF:
- none (look): no build. Theme rows for #2 and the RootAboveFeet lever for #1 are written above as proposals, not applied.

ISSUES:
- #1 [HIGH], #2-#5 [MEDIUM], #6-#7 [LOW]: as in the PUNCH LIST.

WAITING ON AIDEN:
- studio_ui: F review (ask 63). The page T-Interactive/games/voxelwars/reports/v1/wardrobe-art/s11-f-review/index.html is ready for the Game Master to publish (with db). Mark each of the 29 effects Good or Redo, answer the 5 calls (Mythic quiet in matches, hat over cape, the four names, 6 auras and 6 wearers in the town, Void stars pause at the win; Claude recommends yes to all five), and say yes or no to the taller Win Effect shot.
- studio_ui: a short follow-up session (about 25 minutes, no game open, display awake) after the aura fix: auras retaken, match stills on grass, phone and 30-stud looks, the Thunderclap bolt frame by frame, and today's match readings.

READY FOR REVIEW
