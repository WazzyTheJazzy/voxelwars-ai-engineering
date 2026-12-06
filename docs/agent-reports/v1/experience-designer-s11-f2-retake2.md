=== EXPERIENCE REPORT ===
Run: VoxelWars Release 2 (Wardrobe), Slice 11 round 2 retake part 2 (the stills after the aura fix), 2026-11-19
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-s11-f2-retake2.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (D11 valid stills, D12 the retake list)
Mode: look

SUMMARY:
- The aura fix works. All five auras now draw in the town, in valid stills (level 13-14, 44-45 fps, 5-10 s after the wear):
  - the ring lies flat on the paving round the feet (cause 1);
  - leaves, stars, fireflies and snow show round the body, not inside it (cause 2).
- Frost Ring on the Shop's Carpet_Gold: no flicker in 17 valid frames, and the snow falls round the head under the roof.
- Only D12 item 1 (without the walk still) and item 2 are taken.
  - Studio was in front for about 4 minutes in all: 19:56:3x-19:57:32Z and 19:59:37-20:00:46Z.
  - After that Opera and the Claude app were in front, and at 20:08:42Z Overwatch was.
  - Because a game was in front, I closed cleanly at 20:08:58Z.
  - Not taken: the walk still, items 22 and 24-27, the trails, and the whole room half (laps, Starburst and Pumpkin Pop, the Thunderclap frame-step, the 4 win effects).
- Page rewritten with valid stills only: 17 images, all 5 auras. Part 1's 26 invalid images were moved out of img/ to the archive, with a manifest. The page is not published.

SESSION (UTC)
- Before play:
  - 19:51:28 re-listed Studio: same id, Edit only.
  - Game check: foreground "VoxelWars - Roblox Studio" (pid 34464), idle 2.9 s. No game with a window (RobloxPlayerBeta 10092, steam 58584 and EpicGamesLauncher 56008 had none).
  - 19:52:33 Edit reading:
    - scripts=155, digest=1876576668;
    - DevPlayLock nil (attribute, child and workspace);
    - KitArt.Fx 34; no AgentHelpers, no FxProbeRigs, 0 CosFx_*, no WardrobeClone;
    - render 46/s, AutoFRMLevel 14, viewport 2554x1153;
    - QualityLevel and EditQualityLevel Automatic, SavedQualityLevel Automatic (read only).
- 19:55:10 claimed ServerStorage DevPlayLock "s11-f2-retake2 1795118110", then started play.
- 19:55:36 client:
  - my helper went into `shared.F2R2`, inside the play session only:
    - a 0.25 s sampler of AutoFRMLevel, RenderStepped and Heartbeat over a 1 s window, and the viewport;
    - a CosFx_Kill_/Win_ watcher with the Thunderclap TimeScale freeze (armed, never used);
    - the RenderStep camera binding "F2R2Cam";
  - ProfileLoaded true; Workspace.CosFx_Volumes is a Folder.
- 19:55:45 Server t134Begin, decoded with JSONDecode:
  - ok true, granted 34, wear {DropTrail Trail_Void, Head Head_PrismHalo}, faults [].
- Transport:
  - metaGrant wear through HarnessCall (Aura, Head and Cape) and a server PivotTo for placing;
  - one real input walk: user_keyboard_input W held 2.2 s;
  - the scripted camera.
  - No Studio shortcut, OS input, computer use or open_application. No rendering setting was written.
- Frames: PrintWindow bursts (bcap.ps1 and cap.ps1 copied from f2r with the BOM kept), about 6 frames a second.
  - 19:56:35-19:57:17: town auras. Worn at 19:56:36.7 (Fireflies), +6.6 s each for Leaves, Frost and Ember, and 19:57:03.2 (Void).
  - 19:57:32 Studio went behind: the level fell 14 to 1 in 4.4 s, render 15/s.
    - 19:58:21: the walk (invalid).
    - 19:58:43: Frost worn and pivoted onto Carpet_Gold.
    - 19:58:57 game check: "Claude" in front.
  - 19:59:37 Studio was back at 45/s. The level reached 10 at 20:00:16.9 and 13 at 20:00:27.
    - 20:00:31-34: Carpet_Gold burst (valid).
  - 20:00:46 Studio went behind again, with Opera in front (a document page, not a game).
    - 20:01:11-27: the cape bursts (Starfall, Void) at level 1 (invalid).
- Waiting: polled every 30-50 s from 20:00:46.
  - Render reached 45/s once, at 20:07:04, but the level never got back to 10.
  - Game checks: 20:01:33 Opera; 20:04:39 Claude, idle 164 s; 20:08:42 Overwatch.
  - Overwatch is a game in front (the no-play-while-a-game-is-in-front rule), so I closed at once, at 8 of the 10 minutes.
- I messaged the Game Master twice: at 19:58 and 20:01.

END STATE
- Close, in play:
  - samples dumped first;
  - client helpers removed: camera binding unbound, CameraType Custom, FOV 70, connections cut, `shared.F2R2` nil;
  - Server t134End: ok true, restored true, restore "ok", recovered false, differences [] (20:08:58).
  - Your Cos_* were read back: Head_Crown, Cape_Phoenix, Trail_Emerald, Aura "", KillFx "", WinFx "".
  - Then I stopped play.
- Edit, after stop (20:09):
  - list_roblox_studios: the same id, Edit only. No Team Create drop.
  - The DevPlayLock read "s11-f2-retake2 1795118110" (mine), was cleared, and reads back nil; no lock child.
  - scripts=155, digest=1876576668 (unchanged). RunService:IsRunning false.
  - No FxProbeRigs. 0 CosFx_* under Workspace (Terrain included) and the camera. No WardrobeClone, no AgentHelpers. KitArt.Fx 34.
- 20:09:18 Overwatch was still in front.
- Nothing saved or published. No script, Theme row, template or setting was changed.

CAPTURES
- Capture folder (scratch): C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\f2r2\
  - Raw folders:

    | Folder | Frames | Validity |
    |---|---|---|
    | raw\town-auras | 250 | valid at level 13-14 |
    | raw\town-walk | 71 | level 1, invalid |
    | raw\shop-carpet-frost | 17 | valid at level 13 |
    | raw\town-capes | 110 | level 1, invalid |
    | raw\test\t1.jpg | 1 | framing test, no effect worn |

  - Other files:
    - samples.txt: 3030 client samples, 0.25 s apart;
    - wears.json and quality.json;
    - stills.py (the validity rules) and build_img.py;
    - page-images.json (each page image, its source frame and its readings).
- stills.jsonl (the same folder) has 449 lines, one per frame. Fields:
  - the D11 fields: file, unixMs, level, levelAfter, renderPerSec, heartbeatPerSec, viewport, quality;
  - plus wear, wearMs, secAfterWear, valid and label.
  - Rules:
    - level is the lowest reading in the 2 s before the frame, levelAfter the lowest in the 2 s after;
    - renderPerSec is the lowest 1 s count within ±1 s;
    - valid needs both levels >= 10, render >= 40, a viewport over 1x1, and the frame at least 4 s after its wear.
- Summary: 140 valid, 309 invalid. Level range 1-14 overall; valid frames are level 13-14 at 44-45 fps.
  - Invalid labels: "level 1, 15 fps: not judged" (135) and "level 1, 14 fps" (46): the walk and the capes.
  - "level 13/14, 44-45 fps (wear<4s)" (127): the first 4 s after each wear.
  - 1 framing test.
- Page: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\reports\v1\wardrobe-art\s11-f2-retake\index.html
  - 33.9 KB, LF, sha1 c8ad41c23c8679363b16c766c57d07014d552242.
  - img\ holds 17 JPEGs, 2.0 MB, the largest 151 KB. Every one is from a valid frame:
    - e12-fireflies-town, -close-a, -close-b;
    - e13-leaf-swirl-town, -close-a, -close-b;
    - e14-frost-ring-town, -close-a, -close-b;
    - e14-frost-ring-shop-carpet, -shop-carpet-close;
    - e15-hearth-glow-town, -close-a, -close-b;
    - e16-void-ring-town, -close-a, -close-b.
  - 19 cards in the F review's numbering, with the same Good/Redo controls and save pattern (db collection `verdicts`, doc ids e<n>, {n, verdict, note}): 1, 2, 3, 5, 11, 12-16, 17, 19, 20, 21, 22 and 24-27.
  - Every card has a level and fps line under its stills. Cards with no valid still say "Not filmed", or "Filmed, but at graphics level 1 and 15 frames a second: not judged" (24 and 25).
  - Checked through a local server in the browser pane: 17 of 17 images load, the script parses, no console errors, and there is no horizontal scroll at 375 px.
- Part 1's 26 images (all taken at about level 1) were moved out of img\ to C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\_archive\2026-11-19\voxelwars-s11-f2-retake-part1-img\, with move-manifest.csv (from, to, bytes, sha1, why).
  - I moved them rather than deleting them, because they are tracked repo files. Their raw frames also stay in scratchpad\f2r\raw.

READINGS (client, frame-free)
- Void Ring worn: your root's CosFx_Aura.Fx_AuraRing reads Speed 0.010-0.010, VelocityPerpendicular, Rate 0.5, Enabled, at y 207.620 (floor 207.5). That is cause 1, read on a live clone.
- Volume CosFx_Volume_Star_2 in Workspace.CosFx_Volumes:
  - Size 3.6 x 0.05 x 3.6 at y 207.80, under the root;
  - Model ancestor nil; Anchored, Transparency 1, CanQuery false;
  - Fx_Star: Shape Disc, ShapePartial 0, ShapeStyle Volume, ShapeInOut Outward, EmissionDirection Top, Rate 2, LockedToPart true.
  - All of it matches D2.
- Mid-walk (Leaf Swirl): CosFx_Volume_Leaf_2, Size 3.8 x 0.05 x 3.8, ShapePartial 0.8. It sat at (-10.85, 207.80, 70.46), the root's own x and z, after a 34-stud walk. Model ancestor nil.
- At the close (no aura worn) the Folder held 0 parts.
- Carpet_Gold is a Model: bounding top 201.62 at (69, -55). An upward raycast from the carpet hit nothing within 40 studs, and walls lie 11 studs away (+X) and 19 studs away (-Z).

PER-EFFECT FINDINGS (valid stills only; a lean for every card)
- 12 Fireflies: lean Redo, meaning apply the ready lever. Worn at 19:56:36.7; stills at +5.4 and +6.1 s, level 13, 44 fps.
  - A soft yellow ring of dashes round the feet.
  - One to three small yellow fireflies drift from ankle to waist height round the body, outside it. That is the cylinder fill, thin.
  - It works, but it is the faintest of the five on the pale paving.
- 13 Leaf Swirl: lean Good. Stills at +5.4 and +6.2 s, level 13.
  - An amber dashed ring, with solid orange leaves lifting beside the legs to knee height.
  - The leaves start at about 1.5-1.9 studs out, just clear of the legs (R-V1's Top disc and the RingInner band both behave).
  - The clearest of the five.
- 14 Frost Ring: lean Good. Town stills at +5.0 and +6.4 s, Shop stills at +108 s, level 13.
  - A pale ice-blue ring. Large white flakes fall from above the head down past the shoulders on both sides.
  - R-V1 (a Bottom-facing disc falls across the disc) is PASS for Frost.
  - Now and then a flake crosses the face (the full disc; issue #3).
  - Carpet_Gold: the ring is a frosty band across the red carpet. Over 17 frames and 2.5 s there was no speckle or flicker, so reviewer #5 is judged: no flicker seen.
  - R-V5: the snow falls round the head indoors; no ceiling is in the way.
- 15 Hearth Glow: lean Good. Stills at +5.0 and +6.0 s, level 13-14.
  - A warm gold ring of glowing dashes that lights the paving like a hearth.
  - The sparks show only as small glints by day.
  - The less-glow lever (ring LightEmission 0.7 to 0.2) is not needed: the ring reads. The sparks are worth a look at night or indoors.
- 16 Void Ring: lean Good. Stills at +9.0 and +10.6 s, level 14.
  - A lilac ring, with small white stars rising at the feet and shins on both sides, outside the legs.
  - No dark fringe on the ring or the stars.
- 1 Soap Bubbles, 2 Snow Flurry, 3 Blossom, 5 Storm: look again (no valid still). Not filmed in the town or the room. Part 1's stills are withdrawn.
- 11 Starburst: look again. Not taken (the room was not reached).
- 17 Confetti Shower, 19 Gold Rush, 20 Victory Beam, 21 Starfall Crown: look again. Not taken.
  - R-V1 for Confetti and Starfall, the Gold, Starfall and Beam cylinder fills, and the Beam ring's brightness: NOT JUDGED.
- 22 Ember Spiral, 26 Gilded Gleam, 27 Lantern Drift: look again. Not filmed.
- 24 Meteor Shower, 25 Starwell: look again. Filmed at level 1, 14-15 fps: not judged. Part 1's stills are withdrawn.
- Thunderclap frame-step (R7): NOT TAKEN. The watcher was armed in the session and never fired.
- Dark fringe (redo ISSUE #3): PARTLY. There is none on the 5 aura rings or the Void stars; the kill rings were not filmed.
- The Hearth Glow and Fireflies lever, now judgeable:
  - Fireflies: yes, apply the brighter ring (#F2B630, peak transparency 0.5 to 0.3).
  - Hearth Glow: no.
- The follow: proven by reading only (the volume stayed under the root mid-walk). The walk still was invalid.

PUNCH LIST:
#1 [MEDIUM]: Most of D12 is still not filmed (Studio in front for about 4 minutes, then a game in front)
Location: this run. Taken: D12 items 1 (without the walk still) and 2.
Expected: items 1-7 in valid stills.   Actual:
- not taken: the walk still, item 3 (22 and 24-27), the trails 1, 2, 3 and 5;
- not taken, the whole room half: the laps, 11 Starburst beside Pumpkin Pop, the Thunderclap frame-step, and win effects 17, 19, 20 and 21.
Impact:
- 14 of the 19 cards cannot be judged.
- R-V1 for Confetti and Starfall, the win cylinder fills, and the Thunderclap and Beam ring brightness stay unjudged.
Fix: Game Master. A session of about 15 minutes with Studio in front, uncovered, and no game running.
- Ask Aiden to leave Studio uncovered (a second monitor is fine), rather than only to click it to the front once.
- Order: room first (win effects, Starburst plus Pumpkin Pop, Thunderclap, laps), then the town items and trails, then the walk.

#2 [LOW]: Fireflies (12) is the faintest aura by day
Location: Fx_Aura_Fireflies ring and motes on Terrace_Top paving (e12 stills)
Expected: the ring reads at a glance.   Actual: a faint pale-yellow ring, and 1-3 small fireflies.
Impact: a bought Uncommon aura barely reads in the bright town.
Fix: luau-scripter, after Aiden's verdict on 12. Apply the ready lever: Fireflies ring colour #F2B630, peak transparency 0.5 to 0.3. It is a template or Theme change already specified, so it goes through review and the 43f/43g filing if it touches the template.

#3 [LOW]: Frost Ring (14) flakes sometimes cross the face
Location: CosFx_Volume_Snow_2 (Disc 4.8, ShapePartial 0, y 6.5)
Expected: snow falling round the body.   Actual: about one flake in four falls through the head's footprint and passes over the face for about a second.
Impact: small; the face is briefly covered.
Fix: architect. Only if Aiden notes it: give Frost's snow a ring-shaped disc (for example ShapePartial about 0.4 through a per-template Volume override). No change now.

#4 [LOW]: Hearth Glow (15) sparks are only glints by day
Location: Fx_Aura_Ember Spark_2 on its 3.2 disc
Actual: the ring reads well; the sparks are tiny glints.
Fix: experience-designer. Look again at night or indoors in the next session, before any change.

#5 [LOW]: The aura follow has no valid still
Location: the walk burst (raw\town-walk, level 1)
Actual: the follow was proven by a client read (the volume stayed under the root after 34 studs); there is no picture.
Fix: Game Master. One mid-walk still in the next session.

PRINCIPLES CHECK:
- 1 World first: PASS. Every aura is on the character and the floor; no panel was touched.
- 2 Show, don't tell: PASS for auras. All five now show their identity (ring plus motes) by day. Fireflies is faint (#2). The rest is not judged.
- 3 Every action answers back: PASS for auras. Putting an aura on now gives a visible ring and motes within the first seconds. Slice 11 still has no sounds (decision 16).
- 4 One clear goal: PASS. No goal or onboarding text was touched.
- 5 The fair is alive: PASS for auras. The town's main ambient effect now shows round its wearer; crowd density was not filmed today.
- 6 Players' words: PASS. The page uses the effect names and plain words. The graphics-level line under each card is a reviewer reading, not game UI.
- 7 Phone first: RISK. Desktop window only (2554x1153); there are no phone-distance stills this round. The page itself checks at 375 px.
- 8 Calm, kind and honest: PASS. Calm motion, no strobe, no flash seen, nothing paid touched. The page says plainly what was not filmed and why part 1's pictures were withdrawn.
- 9 Test hooks never shape the UI: PASS. Readings came through HarnessCall, client reads and the sampler. The camera binding and helpers lived only in the play session and were removed.

HANDOFF:
- none (look): nothing was built and nothing in Studio changed.
- Page <- Game Master : publish reports/v1/wardrobe-art/s11-f2-retake/index.html with the db capability (`verdicts`, doc ids e1..e27, 19 cards). Cards 12-16 are markable now; the rest wait for filming | motion n/a | sound none | fx Fx_Aura_*
- Retake part 3 <- Game Master (with experience-designer) : #1's list, Studio uncovered, no game running. Room first: 17, 19, 20, 21; 11 beside Pumpkin Pop; the Thunderclap frame-step; laps of 1, 2, 3 and 5. Then the town: 22 and 24-27, the trails from behind, and one mid-walk aura still | motion n/a | sound none | fx Fx_WinFx_*, Fx_KillFx_Star, Fx_KillFx_Thunder, Fx_Trail_*, Fx_Mythic_*, Fx_Legendary_*
- Fireflies lever <- luau-scripter (after Aiden's 12 verdict) : the ring colour and transparency rows from the redo spec | motion n/a | sound none | fx Fx_Aura_Fireflies
- Close-out of RINGSPEED and MOTEPOINT for auras <- Game Master : the stills and readings above prove causes 1 and 2 on all five auras. The WinFx volumes are still unseen.

ISSUES:
- #1 [MEDIUM], #2-#5 [LOW]: as in the PUNCH LIST.
- Carried:
  - Redo ISSUE #3 (dark fringe): PARTLY. Aura rings are clean; the kill rings are open. LOW.
  - Reviewer #5 (Carpet_Gold coplanar): JUDGED, no flicker seen. It can close.
  - R7 (the Thunderclap bolt): open.
  - Part 1's #4 (short streams behind the follow camera): open, not refilmed.
  - Part 1's #5: the console was not re-read this run, because the trails and items were not worn at a valid level.

WAITING ON AIDEN:
- studio_ui: the retake page has the five auras ready to mark Good or Redo (12 to 16). The other 14 cards say they are not filmed yet.
- studio_ui: about 15 more minutes with Studio left uncovered in front and no game running (Overwatch counts), for the rest of the retake: the dressing room (the 4 win effects, Starburst, Thunderclap, the trail laps), then the hats, capes and trails in the town. Today Studio was in front for about 4 minutes before other windows covered it. Nothing to click in Studio.
- Carried, not mine: studio_ui save the place (ask 88 and the aura fix save); live_publish ask 53; pricing (the Slice 12 pool).

READY FOR REVIEW
