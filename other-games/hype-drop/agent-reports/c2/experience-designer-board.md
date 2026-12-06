=== EXPERIENCE REPORT ===
Run: HYPE DROP cycle 2 "Showtime" (storyboards for Aiden's picked moments)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351). Read-only use only: one search_game_tree, one read-only execute_luau inventory of HeadlineGui and Assets, and five Edit-mode screen_captures. Nothing written.
Report path: T-Interactive/games/drop/reports/c2/experience-designer-board.md. I did not write this file: this run's harness forbids writing report files, so please file this text there.
Architecture: T-Interactive/games/drop/architecture.md (rev 2) + reports/06 (rev 3) + reports/09 (rev 3.1). Aligned at the end of the run to reports/c2/roblox-architect-showtime.md (the systems spec written in parallel) and to the clips recorded in art/meshy/credits.md on 2026-10-26.
Mode: board

SUMMARY: All eleven picks are storyboarded in 45 frames. The frames are drawn on real captures with the HUD painted out, plus Studio renders, and are timed to the systems spec's FD3. Four real calls are left for Aiden. The experience spec uses the systems spec's names and fills every [look: ...] hook it left open. The biggest risk to the feel is that every new sound key is still 0, so the shows would play silent.

BOARD:
- File: C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\art\board-showtime\index.html (1.06 MB, self-contained, images inlined once as CSS classes, dark Afterglow, checked headless at 1280 px and at 390 px)   Frames: 45 (44 phone at 844x390, 1 desktop)   Directions: single (Afterglow is fixed; the choices sit inside the moments)
- Top of page: the four calls, the rules, a first-time-only table and a new player's first set (0:15 to 20:00).
- Q1.1-Q1.6 Welcome to the Club: the booking line in the ticker. A (door rolls down, crane up, door up, the Club pops in piece by piece) or B (garage un-prints into a hologram, the Club prints from the floor up). Then lights snap on, the crowd runs in, and the title card THE CLUB · 60 FANS.
- Q2.1-Q2.5 DJ VOLT's entrance: wall glitch, cyan pixel shades, the finger-wag call-out (optional sky-rig beam), the YOU vs DJ VOLT card, the count-in with the tug bar.
- Q3.1-Q3.6 Boss result. Win: VOLT shorts out, the whole rig fires, spin + push-in + trophy rise, result card. Loss: VOLT's win dance and your bow, then "So close! Rematch in 3 songs".
- Q6 New gear close-up: A ticker with a pop-out close-up window, or B spotlight + world tag. Q6.3 shows the same close-up on your own LED Wall / Jumbotron screens once owned.
- Q7.1-Q7.3 Tier-ups: power ring, a glint that lasts and grows by tier, the first-time ticker.
- Q8.1-Q8.4 In the zone: three gold trailing rings, HEY every other beat, a 2-degree camera creep, winding down.
- Q10.1-Q10.4 Fan milestones: gold ticker, two fans run in and stay, the wave, phone lights.
- Q11 Between songs: A count lands in your ring (with hollow ghost rings and practice taps), or B the camera tilts up to the wall and drops back on 1.
- 12-14 Moves: 8 DJ key-pose sketches, plus the 6 Meshy clips already made, each with a preview link.
- QM.1 What others see when a neighbour moves; QD.1 the title card on desktop. Also: what stays the same, and the sound and motion kit table.

DIRECTIONS:
- Single "Afterglow" (Aiden's pick 2026-10-21, fixed by the task): no look direction offered. The A/B options are moment-level choices, listed below.

CHOICES FOR AIDEN:
- How does the new venue build itself?: A Door and crane (as the systems spec has it) | B Hologram print (my pick)
- How does a new piece get its close-up before your booth has screens?: A Ticker close-up (as specified; my pick) | B World only
- Where does the count-in happen?: A In your ring (as specified; my pick) | B On the wall
- Keep fan parties going past 10,000 (100,000 and 1,000,000)?: Yes (my pick) | No
- VOLT's clip picks are no longer open: the Game Master made all six clips on 2026-10-26 (18 credits). They are shown on the board with their previews.

SPEC: C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\experience-spec-showtime.md
- Uses the systems spec's names: ShowGui.Letterbox / ShowCard / VsCard / Ticker, BeatRing.CountLabel and ZoneTrail, HeadlineGui.ShowLayer, the Show close-ups, the five Fx templates, Content.Shots, and the FD7 sound and copy keys.
- Section 4 gives the exact look of every hook: colours, fonts, sizes, strokes, motion and Reduced Motion.
- Section 4.7 describes the character of each sound.
- Section 7 lists what each "B" answer changes, four look-level additions to accept or drop, the VenueCrane framing concern, and the Rival_Dance note.

PRINCIPLES CHECK:
- 1 World first: PASS — The venue builds itself in the world, VOLT lives on the wall, rings and glints sit on the gear, new fans join the pit for good, and close-ups move to the booth's own screens once owned. The only screen-edge pieces are a 2 s ticker and show cards that appear while the HUD is hidden.
- 2 Show, don't tell: PASS — Lights snap on piece by piece, the crowd runs in, the trophy lands on the name plate, and the glint grows by tier. Words only confirm.
- 3 Every action answers back: RISK — Every moment has a sound key, a motion and a number, but all Sfx keys (40 existing + 16 Showtime) are 0 today. Unless verified ids land, every show plays silent.
- 4 One clear goal: PASS — Booking no longer takes over the goal chip; the ticker says when the room opens. The count-in says exactly when to start. The only hint is "Tap with the count", shown until the first gear.
- 5 The fair is alive: PASS — The crowd claps the count, waves, raises phone lights, chants HEY and runs in. The DJ waves between songs. VOLT reacts to both outcomes.
- 6 Players' words: PASS — The copy uses FANS, LV, songs, NEXT, BPM (already used in the SongBar) and "Rematch in 3 songs". No seconds or config names appear on screen.
- 7 Phone first: PASS — Frames were checked at 844x390 with the top bar and the bottom-right zone ghosted in. The ticker clears both and the boost bar. VOLT's entrance looks up at the wall, and the count lands in the ring, because the phone's top bar and HUD row cover the wall in the booth camera.
- 8 Calm, kind and honest: PASS — VOLT's loss is comic (no fall, smoke or damage), his win dance never points at you, and the loss card is kind. The close-up is a showcase with no box or reveal. Glitches move instead of blinking, every brightness change goes through the governor, and there is no white flash.
- 9 Test hooks never shape the UI: PASS — Everything is reached by stable names (the FD6 names). Tests read ShowGui attributes (ShowtimeLast, ShowtimePlayed, CountInShown, ZoneOn and others) and the DevShowtime op, never visible text.

HANDOFF:
- none (board)

ISSUES:
#1 [MEDIUM]: VenueCrane looks down too steeply
Location: Content.Shots VenueCrane in reports/c2/roblox-architect-showtime.md FD7: eye (cx, 40, 4) looking at (cx, 8, −34), FOV 55
Expected: the build seen from above, with neighbouring crowds still reading as people   Actual: an Edit capture from y 38 (art/captures/c2/03-edit-crane.jpg) shows the impostor crowd cards reading flat
Impact: option A's big camera move would show cardboard crowds on every neighbouring booth
Fix: architect — eye (cx, 30, 18) looking at (cx, 8, −34), FOV 50 (only matters if Aiden picks A)

#2 [MEDIUM]: Every Showtime moment is silent until audio ids are verified
Location: Balance.Audio.Sfx (40 existing keys and FD7's 16 new keys, all 0)
Expected: each moment answers with its sound (spec 4.7)   Actual: all 0. content/audio-candidates.json (world-builder, cycle 2) already holds verified candidates for part of the kit.
Impact: the shows lose their stingers and crowd swells, and the count-in loses its audible tempo
Fix: Game Master — map verified candidates to the 16 Showtime keys using the characters in spec 4.7, CountTick first

#3 [LOW]: Rival_Dance may read as a famous meme dance
Location: art/meshy/credits.md, C2 row: 74 Gangnam Groove (Rival_Dance)
Expected: a cheeky dance that reads as VOLT's own   Actual: a recognisable meme choreography
Impact: VOLT's personality borrows a meme
Fix: Game Master — judge it in the first play-test; the fallback is 22 Funny Dancing 1 (3 credits, inside the existing approval, 127 left)

#4 [LOW]: The LED wall is mostly hidden on phones during play
Location: Workspace.Map.Arena.HeadlineScreen in the booth camera at 844x390 (the wall band projects at about 28-106 pt; the top bar and HUD row cover 0-113 pt)
Expected: wall content readable   Actual: readable only on desktop, in the wide shot, or when a show hides the HUD
Impact: anything shown only on the wall (VOLT during the Boss Set, the wall count) is decoration on phones
Fix: architect / experience-designer — keep player-critical information in the ring or the ticker (this spec does)

#5 [LOW]: The first gear lands under the phone's top bar
Location: Anchor_lightbars (cx, 34, −43) projects about 6-18 pt from the top at 844x390 (rev 3.1 FD1)
Expected: the player sees their first purchase   Actual: half under the Roblox top bar
Impact: the most important first-session purchase is nearly invisible without a close-up
Fix: Aiden's call 2 — A (ticker close-up) covers it; with B the world tag alone must carry it

WAITING ON AIDEN:
- board picks (his design gate, not one of the state.json gate types): the four calls above. The Game Master publishes the board.
- None of the questionnaire / pricing / spending / studio_ui kind from this run. The 18 Meshy credits were already spent inside his approval, and a Rival_Dance fallback would also fall inside it.

FILES (absolute):
- C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\art\board-showtime\index.html (the board)
- C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\art\board-showtime\build_board.py (regenerates index.html)
- C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\art\board-showtime\prep_images.py (makes the plates)
- C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\art\board-showtime\img\ (34 WebP: HUD-free plates, keyed VOLT and venues, hologram looks)
- C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\art\captures\c2\ (three Edit captures: wide, wall, crane; with captions.txt)
- C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\experience-spec-showtime.md
Nothing was committed. The place was not edited, saved or published.

READY FOR REVIEW
