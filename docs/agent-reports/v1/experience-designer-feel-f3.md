=== EXPERIENCE REPORT ===
Run: VoxelWars Release 2, R2-S10-FEEL, F3 look (after the F1 check session, reports/v1/roblox-playtester-feel-f1.md)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-feel-f3.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (Parts 1-3, C153 Rows, Build Order (b)5, Ask F3); sound kit ui/audio-kit-wear.json, reports/v1/experience-designer-feel-audio.md
Mode: look

SUMMARY: Sounds: three of the four failing keys have a passing answer from measured, verified ids. WearRare should take its alternate 2. TakeOff should take the CapeFlap set's Cloth Flap 20 at Volume 0.2. Swish keeps its pick at Volume 0.4. Wear has no passing candidate among the seven bells measured, so it needs a decision (#5).
Stills: the cape unroll and the three reveal stands read. The hat drop and the outfit settle are not seen. On a first try-on the new piece is not drawn for 0.1-0.35 s, so its motion and its Epic-and-up sparkle play on empty air (#1). The hat and outfit lifts are also below one rig pixel (#2).
Rarity looks inverted in the room: a Common tap gets the big gold 2a burst, while Epic and up get small, faint WearSparkle dots (#3).
The class mannequin ends its turn with its back to the camera (#4).

Session record (for the Game Master)
- Pre-checks at 15:42 UTC, each in its own call:
  - Foreground: Roblox Studio "VoxelWars - Roblox Studio".
  - A RobloxPlayerBeta process (pid 49100, started 14:00 UTC) existed with no window (hwnd 0) and was idle: 0.08 s of CPU in 2 s. It was not a game in front.
  - Studio state: Edit. RenderStepped 47/s. Viewport 2554x1153. DevPlayLock nil. 147 scripts. No strays.
- Lock: claimed as the ServerStorage attribute "f3-look 1794757464" and cleared at the end.
- Display: PC idle was 73 s at 15:42:20 and 562 s at 15:50:29. Every frame step read RenderStepped above 0: Client 70 per 1.6 s on each reveal, 23 per 0.5 s at 15:55. The display never slept during the work, and the mouse was never moved.
- Play ran from about 15:44 to 15:56. t153Begin returned:
  {"ok":true,"locked":"Head_FlameHalo","granted":["Head_Beanie"],"wear":{"Cape":"Cape_Starfall","Head":""},"snapshot":{"ok":true,...}}
- t153End returned: {"ok":true,"restore":"ok","differences":[],"restored":true}.
- Transport:
  - Sounds: AudioProbe.Run "MeasureStart" / "MeasurePoll" / "MeasureRows".
  - Room: real clicks (user_mouse_input on HubHud.LeftGrid.LockerButton, the chips, the cards, StageControls Back/Front/Close) and one grid scroll.
  - Sprint: real keys (W, then LeftControl).
  - Reveals: CutsceneProbe.Run "Hold" / "Seek" / "Release".
  - Motion timing: a client chunk logged each frame's TryOnJoint and CapeRow Motor6D Transforms (instances only, no require) to _G.
  - WardrobeProbe exposes no hold-at-time hook for try-ons, so strips plus that log were used.
  - Client-only overrides, all cleared before the stop: LocalPlayer DevKitSale = true (to show the Outfit chip, as F1 did) and scratch attributes F3Pass1-3.
- Changed: no script, no Config row, no save.
- Console: only the BAD_ID control's "rbxassetid://1 ... not found" lines and the MCP's own camera-reset lines. No [Wardrobe], [WardrobeStage], [ChestCutscene] or [AnimationPlayer] warnings.
- End state: play stopped. Edit. DevPlayLock nil. 147 scripts. No CutsceneStand, WearSparkleBox, AudioProbeFeel, WardrobeClone or Measure_F3. No AgentHelpers. RenderStepped 47/s.

SPEC: none

PUNCH LIST:
#1 [HIGH]: A first try-on shows the motion and the Epic+ sparkle on empty air: the new piece is not drawn for 0.1-0.35 s
Location: dressing room, WardrobeStage.Apply(slot, id, true) and Sparkle. Stills f3-m02, m07, m12, s01, s05; part 2 sheet.
Expected: the piece appears at the tap and drops, unrolls or settles (W0, 0.2-0.5 s), with its sparkle round it.
Actual:
- In every strip the old piece vanishes at the tap and the new one is drawn one to three captures later:
  - Beanie: not drawn at 0.04 s, seated at 0.12 s.
  - Plaid Cloak: not drawn at 0.10 s, appears at 0.20 s with rows 1-2 already down.
  - Gambeson: not drawn at 0.03 s, in at 0.12 s.
  - Stargazer Hat: bare head and pink sparks round nothing for two captures, about 0.17-0.35 s.
  - Prism Halo: one bare-head capture.
- The frame log shows the motion was live from the tap frame (Beanie TryOnJoint lift 0.150 at t0; cape folds -36 at t0), so the piece was in the clone but not rendered.
- My reading is that the mesh or texture loads on first use. Since R2-S10-ROOMTEX the cards are flat, so nothing loads the 3D asset before the tap. This is a hypothesis, not proven.
Impact: most taps while browsing are first try-ons. The player sees a bare-head flash, then the piece pops in already at rest. The hat drop is never seen, and the outfit settle and the first half of the cape unroll are lost. The Epic+ sparkle bursts before the piece exists.
Fix: luau-scripter. In Apply with motion, keep the old piece until the new piece's MeshParts and textures report loaded (ContentProvider:PreloadAsync on the new piece, capped at about 0.5 s). Then swap, start TryOn and Sparkle in the same frame. Alternatively, preload a chip's kit MeshIds (meshes only, to respect the 150 MB texture cap) when the chip opens. Re-check with a frame strip. C153 Motion cannot see this: it reads transforms, not pixels.

#2 [MEDIUM]: The hat drop and the outfit settle are too small and too fast to read, even when loaded
Location: Theme.Wardrobe.WearFeel.Motion.Hat { LiftStuds 0.15, 0.18 s Back Out } and .Outfit { LiftStuds 0.2 }
Expected: a visible drop or settle (W0 "drops onto the head", "settles from the shoulders down").
Actual:
- Logged Beanie lifts by frame: 0.150, then 0.062 at +25 ms, 0.017 at +55 ms, then at rest. That is about 90% of the drop in three frames.
- 0.15 studs is 0.8 of a rig pixel (0.1875). The outfit's 0.2 studs is about 1 pixel; the legs held 0.200 until +167 ms, then 0.108 at +240 ms and 0.003 at +426 ms.
- By the Back Out formula the hat also dips about 0.015 studs into the head near 0.09 s. This was not seen in the stills.
- The cape (36 degrees per row, a 180-degree roll) does read: f3-m08 and m09.
Impact: on a phone the hat and outfit try-ons look like cuts, not motions.
Fix: architect then luau-scripter, Theme rows only:
- Hat: LiftStuds 0.45 (about 2.4 px), Duration 0.25, Quad Out (no dip into the head).
- Outfit: LiftStuds 0.35, the same timing.
- Both stay inside MaxSeconds 0.5.
- Then C153 Motion's fixture values move with them.

#3 [MEDIUM]: Rarity reads inverted: a Common try-on gets a bigger, golder burst than a Legendary one
Location: the room burst below Epic (2a RaritySparkle, ui/07-fx.luau: Size up to 0.5, Lifetime 1-1.6 s, colour #FFB02E to #FFF2C0) against Assets.Fx.WearSparkle (ui/34: Size up to 0.22, Lifetime 0.5-0.8 s)
Expected: Epic and up get the special sparkle; the spec's decision 4 calls the below-Epic burst "neutral".
Actual:
- Beanie (Common): twelve large gold four-point stars round the head (f3-m04, m05).
- Stargazer (Epic): small pink dots above the head (s01).
- Prism Halo (Mythic): small gold and green dots (s06, s07).
- Phoenix (Legendary), in the room's default 3/4-front cape shot: two or three orange dots at the collar at 0.10 s and none visible at 0.19 s (s03, s04). The box is behind the body, and the sparks are orange on an orange cape against a red curtain.
Impact: the room tells the player a Beanie is more special than a Legendary cape.
Fix:
- experience-designer: re-run ui/34 with Size peak about 0.5 and Lifetime 0.8-1.2 s. Count and colour stay as specified. The architect confirms, because the spec fixed 0.22.
- luau-scripter: tint the below-Epic room burst neutral (white or cream) in WardrobeStage.Sparkle's Room kind.
- Optional: emit the cape box's sparks from the cape's sides, so the cape shot sees them.

#4 [MEDIUM]: The class mannequin ends the reveal with its back to the camera
Location: ChestCutscene buildStand, Outfit row, and the outfit item's rest heading. Stills f3-r10, r11, r12; the detail sheet.
Expected: the outfit's front (buttons, belt), the face and the class badge face Cam_End at 4.3 s and after the turn.
Actual:
- At 4.3 s and 7.0 s the camera sees the back of the head and the shield on the far arm.
- The face and the Knight shield face the camera only at 5.5 s, half way through the turn.
- The Crown's head stand is symmetric, so it cannot show the same fault. The cape hanger correctly shows the star side at 4.3 s and 7.0 s.
- C153 Stands passed this: it checks torso = Handle, gear and band, not heading.
Impact: none in Release 2, because no chest rolls an outfit. A later outfit pool would show every outfit from behind.
Fix: luau-scripter, with the architect's row. Turn outfit rows (or the mannequin) 180 degrees in the reveal's rest heading. A likely cause is the kit-cape 180-degree rule from A3 issue #1 reaching the Outfit slot; check that. Add a heading test to C153 Stands: the rig torso's front toward Cam_End at 4.3 s and 7.2 s.

#5 [MEDIUM]: Wear has no measured pick that starts within 0.08 s
Location: Config.Audio.Rows.Wear (9126073064), AudioAlternates Wardrobe.Wear
Expected: onset of 0.08 s or less (C153 Rows).
Actual:
- Pick 0.154 / 0.154 / 0.133 s.
- Alternate 1: 0.154 / 0.155 / 0.155 s.
- Alternate 2: 0.62 s. Its first signal comes after StopAfter 0.6, so in play it would be silent.
- Five other ProSoundEffects bells, measured the same way: Ding 4 9126073001 (0.154 s) and Burst 3, 5, 7 and 12 (0.22-0.33 s).
- The only bell that starts at once is Bell Tone Burst 4 (9126071452), which is WearRare's recommended pick below.
Impact: Wear's bell lands 0.13-0.15 s after the press (Equip's own onset was not measured here). C153 Rows stays at fail on Wear's onset.
Fix (pick one): the architect exempts Wear from the onset rule, because it is layered behind Equip, which answers the press in the same frame. Or luau-scripter adds a per-row start offset to AudioMix (Sound.TimePosition before Play; Wear Start 0.12) and C153 Rows measures from it. Do not share Burst 4 with WearRare: the Epic try-on chime and the wear bell would then sound the same.

#6 [LOW]: The head stand reads as a plank crate at phone scale
Location: Assets.RevealStands.HeadStand.HeadForm (VW_Planks), world/40s. Stills f3-r02 to r04 and the detail sheet.
Expected: a head form (W0 "head stand").   Actual: at hat fit (about x2) the form is a large brown planked cube under the crown, so it reads as a crown on a crate.
Impact: small. The item still reads. The stand reads less like furniture made for a hat.
Fix: experience-designer, at Aiden's F3 call: re-run world/40s with HeadForm in a smooth material (light wood with no plank seams, or the tinted VW_Quartz) and a slightly narrower neck. Or accept as is.

#7 [LOW]: Stand detail is lost at phone size; the Crown's turn is invisible
Location: Cam_End, all three stands (f3-r02 to r12)
Expected/Actual: stand plus item span about 60x90 px of a 1040 px frame (about 6% of the width), so collars, trims and the hook do not read. A symmetric crown on a cube shows no turn.
Impact: the turn sells capes and outfits, not crowns.
Fix: none asked. Decision 7 keeps the camera with no push-in. This is a note for Aiden at F3.

#8 [LOW]: The room camera re-frames 0.1-0.5 s after a hat try-on, competing with the drop
Location: WardrobeStage shot fit (f3-m03 to m05: the head moves down and grows after the Beanie lands)
Fix: luau-scripter, optional: start the fit's ease after Motion.MaxSeconds, or keep the fit fixed per chip.

#9 [LOW]: Sound side notes
Location: Config.Audio.Rows
- TryOn's pick peaks at 0.465 s, after its StopAfter 0.4. C153 Rows judges the whole-file peak (71.9 x 0.35 = 25), so the heard part is quieter than the reading.
- WardrobeOpen's signal runs to its StopAfter (it falls at 0.60-0.62 s), so the cabinet's close may be inside the heard window. This is the audio report's open question 3, for Aiden's ears.
- WearRare's recommended pick is a single bell burst, not W0's "two-note chime". No fast-starting two-note chime was found.
Fix: Game Master at F3. Ears decide; nothing blocks.

#10 [LOW]: A translucent green ribbon trails from the cape hem to the ground during the sprint
Location: town, Cape_Starfall worn by t153Begin (raw frames 669112-669694; not in the delivered still)
Expected/Actual: probably the equipped Drop Trail cosmetic (C133Trail), not FEEL. Not verified: the session had ended when I saw it.
Fix: Game Master. Identify it on the next session. If it is a Starfall effect, it reads as a flat green slab.

PRINCIPLES CHECK:
- 1 World first: PASS. The stands put the won item on Vault furniture (r02-r12). The try-ons happen on the clone, and no panel was added.
- 2 Show, don't tell: RISK. Rarity is shown backwards by the sparkle (#3). The mannequin shows the outfit's back (#4). The first try-on hides the piece (#1).
- 3 Every action answers back: RISK. Every tap answers with a sound and a burst, but the motion is not seen for hats and outfits (#1, #2). Wear's bell lands about 0.15 s late (#5).
- 4 One clear goal: PASS. Nothing is added to the HUD or the reveal's text band. The stands stay under the title (r02-r12).
- 5 The fair is alive: PASS. The cape unrolls and swings down (m08, m09), the stand turns once, and the cape lifts at the sprint (s08).
- 6 Players' words: PASS. No new text; the reveal titles read "CROWN / LEGENDARY", "STARFALL CAPE / MYTHIC" and "SQUIRE'S GAMBESON / EPIC".
- 7 Phone first: RISK. The stand detail and the hat and outfit lifts are below what a phone shows (#2, #7). CapeFlap measured 35-49 (peak x Volume), so it should be audible.
- 8 Calm, kind and honest: PASS. Display only. The burst is one shot, not a strobe. The Phoenix card shows "Gem Chest: 0.93% per open" with a Gem Chest button.
- 9 Test hooks never shape the UI: PASS. Only Names and probes were used. DevKitSale is a client-only Studio flag, set and cleared.

HANDOFF:
- none (look); this block is the hand-off for the Game Master's Config swap and the F3 page: 4 sound keys, 35 stills plus 4 contact sheets, 10 findings.
- Sound method:
  - AudioProbe "MeasureStart" from item 195 measures the Wardrobe section of AudioAlternates: 12 picks plus 24 alternates.
  - It uses measureOne, the same function C153 Rows calls. That function plays the row's Sound and samples PlaybackLoudness every RenderStepped, with first signal above 1, 0.75 s of quiet ends it, and 3 s at most.
  - It ran three full passes at about 45 fps. Each pass read the controls first: BAD_ID never loaded, and the Victory row read peak 536.5.
  - PlaybackLoudness ignores Volume (audio-measure.md), so peak is the file's level and the Volume needed is 10 / peak.
  - Five extra bells were read with a plain Sound in a client chunk that copies measureOne. Parity check: Burst 4 read 127.47 by both paths.
- Room mix for reference (peak x Volume of passing picks): WearCloth 42.6, WearMetal 54.4, WardrobeOpen 40.4, TurnTick 47, CapeFlap 35-49, WardrobeClose 17.8.

| Key | Id | Onset s (pass 1/2/3) | Peak (pass 1/2/3) | Volume | Peak x Volume | Verdict |
|---|---|---|---|---|---|---|
| WearRare | 9114301515 (pick) | 0.199 / 0.177 / 0.184 | 84.6 / 84.6 / 87.1 | 0.3 | 25.4-26.1 | onset fails |
| WearRare | 9116394545 (alt 1) | 0.066 / 0.048 / 0.044 | 11.0 / 11.0 / 11.0 (at 0.75 s, after StopAfter 0.6) | 0.3 | 3.3 | quiet; needs Volume 0.91: no |
| WearRare | **9126071452 (alt 2)** | 0.065 / 0.049 / 0.044 | 127.5 / 120.3 / 123.9 | **0.3** (unchanged) | 36.1-38.2 | **PASS. Swap the row Id to alternate 2.** Heard 0.6 s of a 0.872 s file (ratio 1.2). Its signal ends at 0.47-0.51 s. One bell, not two notes (#9) |
| Wear | 9126073064 (pick) | 0.154 / 0.154 / 0.133 | 68.3 / 72.0 / 72.0 | 0.35 | 23.9-25.2 | onset fails; loudness passes |
| Wear | 9126073026 (alt 1) | 0.154 / 0.155 / 0.155 | 70.7 / 66.0 / 70.7 | 0.35 | 23.1-24.7 | onset fails |
| Wear | 9114557074 (alt 2) | 0.622 / 0.621 / 0.599 | 39.0 x3 | 0.35 | 13.7 | onset fails; silent inside StopAfter 0.6 |
| Wear | **keep 9126073064** | as above | as above | **0.35** | 23.9-25.2 | **No passing candidate (#5).** Keep the pick at 0.35 and either exempt its onset or add a start offset (Start 0.12). Unverified extras that also failed onset: 9126073001 (0.154), 9126072246 (0.286), 9126071469 (0.22), 9126072027 (0.309), 9126072453 (0.331) |
| TakeOff | 9113823745 (pick) | 0.177 / 0.177 / 0.176 | 22.7 / 20.2 / 22.7 | 0.35 | 7.1-7.9 | onset and loudness fail |
| TakeOff | 9113822269 (alt 1) | 0.088 / 0.088 / 0.090 | 7.9 x3 | 0.35 | 2.8 | onset just fails; quiet |
| TakeOff | 9113823265 (alt 2) | 0.554 / 0.556 / 0.564 | 31.1 x3 | 0.35 | 10.9 | onset fails; silent inside StopAfter 0.3 |
| TakeOff | **9113820124 (Cloth Flap 20, CapeFlap's alt 2; verified in A2)** | 0.043 / 0.043 / 0.043 | 248.3 x3 | **0.2** | 49.7 | **PASS. Swap the Id and set Volume 0.2.** At 0.35 it would read 86.9, 1.6 times the loudest room row, so 0.2 sits it between WearCloth and WearMetal. Heard 0.3 s of 0.613 s (ratio 1.2); the signal ends at 0.27-0.29 s, inside StopAfter. A cloth "whump", close to a pull. Move the old pick into TakeOff's alternates. Cloth Flap 11 (9113819586) read 0.088 once, so it is not safe |
| Swish | **9119703221 (pick)** | 0.043 / 0.043 / 0.043 | 26.4 / 27.4 / 27.0 (F1 27.4) | **0.4** (was 0.35) | 10.56-10.95 | **PASS on loudness at 0.4.** Needs 0.379 or more; 0.4 equals WearCloth's level, the top of the room band. The margin is 5.6% on the lowest of four reads, which varied by 2% |
| Swish | 9119702970 (alt 1) | 0.199 / 0.198 / 0.199 | 7.4 / 7.1 / 7.4 | 0.35 | 2.6 | onset fails; quiet |
| Swish | 9126014226 (alt 2) | 0.154 / 0.155 / 0.132 | 21.5 x3 | 0.35 | 7.5 | onset fails |
| RoomTone | 9112780212 | - | - | 0.15 | not judged | Judged on Loop and length only (Game Master decision). F1 proved Looped, TimeLength 36.01 and the wrap |

- Re-reads of the other picks confirm F1 (all pass onset and loudness): WearCloth 0.065-0.066, WearMetal 0.043-0.066, CapeFlap 0.065-0.071, WardrobeOpen 0.043, WardrobeClose 0.043-0.044, TryOn 0.043-0.045, TurnTick 0.042-0.043.
- Config change for the Game Master: WearRare Id 9126071452. TakeOff Id 9113820124, Volume 0.2. Swish Volume 0.4. Wear waits on #5. Then reorder AudioAlternates and the kit json, re-verify, and re-run C153 Rows and C104.
- Stills, in T-Interactive/games/voxelwars/reports/v1/wardrobe-art/feel-f3/:
  - All are 1040 px wide, 91-112 KB.
  - Motion strips are crops round the clone at about 11 captures a second, so a frame is within about 45 ms of its target. Frame times are measured from the tap frame in the per-frame log.
  - Reveal frames are the full viewport, on CutsceneProbe's hand-turned clock, about 0.4 s after each Seek.
  - **Part 2, try-on motions** (contact sheet f3-sheet-part2-tryon-motion.jpg):
    - f3-m01-hat-before: bare head, Head chip close-up.
    - f3-m02-hat-0.04s: no hat drawn yet; the 2a burst's first sparks at the seat (#1).
    - f3-m03-hat-0.12s: Beanie fully seated; the drop is already over (#2).
    - f3-m04-hat-0.20s: the camera re-frames (#8); big gold burst (#3).
    - f3-m05-hat-0.49s: at rest, gold stars round the head.
    - f3-m06-cape-before: Phoenix on the back (Back view).
    - f3-m07-cape-0.10s: no cape drawn; logged folds rows 1-5 about -10/-21/-36/-36/-36 (#1).
    - f3-m08-cape-0.20s: rows 3-5 flung out behind like a scroll. Reads as an unroll.
    - f3-m09-cape-0.29s: swinging down.
    - f3-m10-cape-0.50s: hanging at rest, gold burst. Logged: row 5 at -4.8 at 0.40 s, about 0 by 0.49 s.
    - f3-m11-outfit-before: Front view, the base clothes.
    - f3-m12-outfit-0.03s: Gambeson not drawn yet (#1).
    - f3-m13-outfit-0.12s: Gambeson in; legs still lifted (a blue sliver under the boots). The log keeps only the largest lift, 0.2 here.
    - f3-m14-outfit-0.22s: settled to the eye (log: 0.083 at 0.26 s).
    - f3-m15-outfit-0.51s: at rest. The "0 s" slots hold the first frame after the tap; the 0.10 s target for the cape shares its frame with 0 s (the captures fell at -0.016 and 0.100 s).
  - **Part 1, sparkle and flap** (f3-sheet-part1-sparkle-flap.jpg):
    - f3-s01-epic-stargazer-sparks-before-hat: pink Epic sparks high above a bare head (#1, #3).
    - f3-s02-epic-stargazer-hat-in: hat drawn, sparks almost gone.
    - f3-s03-legendary-phoenix-0.10s: no cape yet, two or three orange sparks at the collar.
    - f3-s04-legendary-phoenix-0.19s: cape in, flung out; no sparkle visible (#3).
    - f3-s05-mythic-prism-bare-frame: one capture with no hat between Stargazer and Prism (#1).
    - f3-s06-mythic-prism-sparks: halo in, gold and green gradient sparks above it.
    - f3-s07-mythic-prism-sparks-later: sparks drifting up and out.
    - f3-s08-capeflap-sprint: town, sprint start, Starfall's lower rows lift off the legs (the flap's visual; the CapeFlap sound measured 35-49).
  - **Part 3, reveal stands** (f3-sheet-part3-reveal-stands.jpg, plus f3-sheet-part3-stand-details.jpg, crops enlarged about 3.5 times and soft):
    - f3-r01-headstand-3.9s: Crown still gliding above the hands; the head form's top just in the chest mouth; nothing through the chest front.
    - f3-r02 to r04 (4.3, 5.5, 7.0 s): Crown seated on the planked head form with gold collar, post down into the chest; front, back, front (#6, #7).
    - f3-r05-hanger-3.9s: Starfall gliding; the post tip in the mouth.
    - f3-r06-hanger-4.3s: star side out, shooting star visible, hanger hidden, post into the chest (A3 issue #1 fixed).
    - f3-r07-hanger-5.5s: half turn; lining, end caps and the post in front of the lining (expected mid-turn).
    - f3-r08-hanger-7.0s: star side out again, still.
    - f3-r09-mannequin-3.9s: Gambeson gliding; the mannequin's head rising in the mouth.
    - f3-r10-mannequin-4.3s: mannequin from behind (#4).
    - f3-r11-mannequin-5.5s: face, buttons and the blue Knight shield toward the camera.
    - f3-r12-mannequin-7.0s: from behind again (#4).
  - No captured frame shows a stand through the chest front, the mannequin's feet sinking (A3 issue #3, at this resolution), or a stand before RarityPop.
  - A3 issue #2 (the head form through the chest's front wall in the first 0.23 s of the rise, 3.8-4.05 s) is not proven either way: the only rise frame captured is 3.9 s, and it shows the form's top inside the mouth.
- Raw strips (about 560 frames, uncommitted) are in the scratchpad: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\f3\raw\ (hat, cape, outfit, epic, legend, mythic, flap, standhead, standcape, standoutfit). Tools are in the same f3 folder (strip.ps1, sheet.ps1, final.ps1, all UTF-8 with BOM).
- Open questions for the Game Master: #5 (Wear: exemption or start offset), #1 (swap-on-load or chip preload, against the texture cap), and #3 (WearSparkle size, which the spec fixed at 0.22).

ISSUES:
- None beyond the PUNCH LIST (#1-#10). No new defect in safety, purchase or data paths: no purchase prompt appeared, and t153End restored the profile with differences [].

WAITING ON AIDEN:
- None new. The Ask F3 feel review (studio_ui) carries these stills and sheets.
  - Add the one-note WearRare (#9), the head stand's look (#6) and the stand size at phone scale (#7) to its questions.
  - Wear's onset choice (#5) is the Game Master's or the architect's call, not Aiden's.

READY FOR REVIEW
