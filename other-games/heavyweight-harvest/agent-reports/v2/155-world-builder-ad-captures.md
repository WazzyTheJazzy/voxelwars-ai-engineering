=== WORLD BUILT ===
Cycle: giant-pumpkin v2 drop 4.1, the ad mock-up capture run (world-builder; after report 148)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/155-world-builder-ad-captures.md (absolute: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\155-world-builder-ad-captures.md)
Task: real frames for the five capturable ad concepts of prompts/ad-mockups.md (1 Meet the growers, 2 Who's the champ?, 3 What will yours become?, 4 Lantern Nights, 5 One free giant, all autumn; the Regatta is Drop 5 and skipped): 2556 x 1153 PrintWindow JPEGs from the report 148 kit, no UI, two or three candidates each, the subject in the middle 16:9 cut, room for the captions above and below, no real user name, nothing the game does not have.
Other files written, all new and uncommitted: 25 JPEGs and one derived overview sheet in reports/v2/155-ad-captures/, and 43 files in world/ (d41-123 to d41-164: 41 Luau files and 2 PowerShell scripts; 39 Luau files and both scripts ran, d41-155 and d41-157 are drafts that did not run and say so in their headers; d41-162 and d41-163 record several small calls each). No tracked file was changed.

BUILD TYPE: detail (no world change: captures and reads only)
LIGHTING: skipped (not this task; untouched, and read again at the end by d41-159: ClockTime 16.5, Brightness 2.2, six children)

=====================================================================================================
AT A GLANCE (what the Game Master needs first)
=====================================================================================================
- 25 frames are saved in reports/v2/155-ad-captures/ (absolute: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\155-ad-captures\), each 2556 x 1153 (the whole 3D viewport, PrintWindow, JPEG quality 86, nothing resized or retouched), no HUD, core GUI or top bar. 00-overview-16x9.jpg is a derived contact sheet of all 25 cut to the 16:9 window (x 253 to 2303); it is a preview, not a capture. I viewed every frame whole.
- MY PICKS, one per concept: 1a (the three growers in a line, Mabel's card above her), 2c (Mabel's giant mid-hop over the podium, confetti, the host), 3b (Golden, Frosted and Moonlit side by side, from the north-west), 4b (Rosie's winking lantern-face giant between Rosie and Bert), 5a (Rosie's Gold giant in its named bed, "Tended 30 days - Gold"). Second choices: 1d, 2a, 3c, 4a, 5d. Every concept has at least three real candidates; Lantern Nights has the five growers' faces as a set (4b, 4d, 4e, 4f, 4g).
- REAL AND STAGED, stated per frame in section 2: the podium ceremony (2a-2d) is a real weigh-off at a real boundary; the Lantern Night frames (4a-4h) are the game's own faces and garland at the live season clock; Rosie's giant and its sign (5a, 5b) and the tend effects (5c, 5d) are the game's. Staged, client-side in the play session only and gone at stop: Mabel's speech card (a clone of Assets.Ui.FolkSay carrying the real Content.Lines.MabelHello), the three look pumpkins of concept 3, the camera, the hidden own character, the hidden own bed sign, the hidden Host in 3a to 3c, and the round-time warp that keeps the family away from the growers' row. Nothing was made up that the game lacks.
- WHERE THE FRAMES FALL SHORT OF THE BRIEF (each is a finding in section 4 and ISSUES):
  1. Concept 5 has NO water splash in any frame. The game bursts WaterSplash at the giant's foot (the soil-contact point under its body), so on any giant wider than about 7 studs the drops and mist stay inside it; the brief's "Tended N days - Gold, being tended (the water splash)" cannot be shown by this build at all. What does show on a Gold giant: the leaves-and-glints burst at the top, the "+760 LBS" float label and, when a medal is crossed, confetti (5c, 5d).
  2. Concept 2 has no frame of the crowd and no stem rosettes. The first take's capture stopped at its 70-frame cap 2.7 s into the ceremony, and the second take (d41-155, written, not run) never got a Studio window: a roblox-playtester session was running at each of the next four weigh-off boundaries (1792200750, 1792201350, 1792201950, 1792202550). The podium shows round "1 / 2 / 3" plates, not stem rosettes: the stem rosette shows from 2,000 lbs (Balance.Visual.StemRosetteFromLbs) and the podium's entries weigh 900, 350 and 120.
  3. The host's winners line is half hidden by her own name badge (2d): the line is a TextChatService bubble the engine puts where the badge is. A game finding, not a capture one (issue #19).
  4. Lantern Night is not dark. The sky stays full daylight (the base lighting is not touched by the event, only the warm grade and the glow), so 4a to 4h are golden hour with glowing faces, not night.
  5. The "Meet the growers" lineup of three at home holds in the live game only while the field is closed (before Fri 23 Oct 16:00 UTC) or at the very start and end of a round; after it opens one of the three walks a field trip for most of each round (section 3).
- NOT DONE: the Regatta (skipped as told); a clean crowd frame; a water-splash frame; no save, no publish (Alt+P is Aiden's).
- Seven play sessions, 3 min 28 s to 6 min 7 s each (29 minutes of lock in about 65), every one under the DevPlayLock protocol, each stopped by me, the Dev attributes and the lock removed by the very next call. At the end: Map 827 parts (unchanged), no Dev attribute of mine on any service, no WB* object in Workspace, no AgentHelpers, Studio in Edit. The Dev attributes standing on ServerStorage while I wrote this (DevPlayLock "roblox-playtester 1792202391" and its DevSeasonClock and DevSeedJson) are the roblox-playtester's; I left them alone.

=====================================================================================================
1. ZONES BUILT, TAGGED OBJECTS, ASSETS
=====================================================================================================
ZONES BUILT:
- None: no zone built or extended, no part added, nothing in Workspace.Map touched (captures and reads only).

TAGGED OBJECTS:
- None new. FairNpc 6 and FolkMark 79 (14 on Terrain) unchanged (read back by d41-159).

ASSETS INSERTED:
- None. The frames are files in the repo; nothing was generated, inserted or bought.

=====================================================================================================
2. THE FRAMES (reports/v2/155-ad-captures/)
=====================================================================================================
Cameras are in studs, eye -> target, vertical FOV. "S2" to "S7" are the play sessions of section 3. "Round time" is the folk clock (a 600 s round; section 3). The 16:9 window is the middle 2,050 px (x 253 to 2303); row 0 and column 0 of every frame are Studio's 1 px blue viewport border (a window that starts at y = 1 drops it). "Top fifth" is y 0 to 230, "bottom fifth" y 923 to 1153. [real] = the game's own state and effect; [staged] = placed or hidden client-side for the capture.

CONCEPT 1, MEET THE GROWERS (Fern, Theo and Mabel at their homes, the real badges, Mabel's line). All five: no season clock (the real clock, Sat 17 Oct 2026 between 00:55 and 01:13 UTC, before the field opens), round time 60 s.
| File | Camera | What it shows | Caption room |
|---|---|---|---|
| 1a-meet-growers-lineup-card.jpg (S3) PICK | (38, 3.5, 22) -> (58, 5.7, 20), FOV 42 | The three side by side, straight on: Fern (orange cap), Theo (green cap), Mabel (coral hat) with their FolkBadges ("Fern / Fair grower" and so on) [real]; Mabel's card "Forty autumns growing giants. Still a thrill!" over her badge [staged]; the windmill, hills and the walk's sand behind. | Top fifth clear sky (the card's top is at y 254); bottom fifth sand; a post at the right edge sits outside the cut. |
| 1b-meet-growers-low-three-quarter.jpg (S4) THIRD | (42, 2.6, 37.5) -> (58, 5.6, 22), FOV 38 | Low three-quarter from the south-west: Mabel nearest and tallest, Theo and Fern behind her on a diagonal, her card above; the stage deck, bunting and a hot-air balloon at the left. The far-left edge (outside the cut) shows one of concept 3's staged look pumpkins glowing pink. | The card straddles the top fifth (y 198 to 250) and the deck's post stands top left; bottom fifth sand. |
| 1c-meet-growers-low-wide-lineup.jpg (S2) | (33, 2.6, 20) -> (58, 5.9, 20), FOV 36 | The straight lineup low and farther back, smaller in frame; a hot-air balloon [real: FairLife's] floats above Theo's badge. | Top fifth clear but for the balloon (y 294 to 383); a post with bunting at the right edge reaches 120 px into the cut. |
| 1d-meet-growers-lineup-windmill.jpg (S4) SECOND | (35, 3.3, 21.5) -> (58, 5.7, 20), FOV 40 | The same lineup from mid distance with the windmill at the right. | Top fifth clear; the post at the right edge reaches into the cut; bottom fifth sand. |
| 1e-meet-growers-close-three-quarter.jpg (S2) | (44, 3.2, 32) -> (58, 5.6, 21), FOV 44 | A closer three-quarter from the south-west, balloon at the right. | Mabel's card sits INSIDE the top fifth (y 160 to 205); not for a caption layout. |
The growers' faces are neutral and mostly under their hats (Fern shows only a mouth, Theo and Mabel one brow line and a mouth); nothing changes while Mabel speaks. That is the cast as built.

CONCEPT 2, WHO'S THE CHAMP? A real weigh-off ceremony in session S5. A ~63 lb Patch Pumpkin was weighed in through the real Garden_Harvest remote from a seeded ripe slot (d41-129 CEREMONY seed, d41-144, d41-152) and entered the round below the three growers, so the podium shows Mabel 900, Theo 350 and Fern 120 and no player name anywhere; the host's line names growers. The boundary was 1792200150 (Sat 17 Oct 2026 01:22:30 UTC); the ceremony row reached the client about 0.75 s later; the beats come from it: 3rd place hops at +0.4 s, 2nd at +0.9 s, 1st at +1.4 s (confetti, claps, the cheer, a light pulse), the host's line at +1.6 s.
| File | Time from the boundary, camera | What it shows | Caption room |
|---|---|---|---|
| 2a-ceremony-wide-confetti.jpg PICK for layout | +1.71 s; (28, 4.0, -17) -> (48, 6.0, -19), FOV 52 | Wide: "THE WEIGH-OFF" arch with its garland of lanterns, bunting at the left; Mabel's pale giant on the top step above the "1 Mabel 900 lbs" plate, Theo's red giant on the 2nd step ("2 Theo 350 lbs"), Fern's orange one partly hidden behind the host ("3 Fer..."); the host, Hattie Marrow (badge "Hattie Marrow / Fair host"), at the right with her hands up; confetti over the lanterns; Rosie's badge peeks from behind Theo's pumpkin. [real] | Top fifth busy (arch sign, bunting); bottom fifth is sand, calm. |
| 2b-ceremony-wide-first-confetti.jpg | +1.40 s, same camera | 0.3 s earlier: the confetti falls at the right, the giants still. [real] | as 2a |
| 2c-ceremony-hero-first-hop.jpg PICK | +2.32 s; (33, 3.4, -16) -> (47.5, 6.6, -18), FOV 46 | Hero: Mabel's giant is in the air above the top step (the 1st-place hop) under the arch sign, confetti above it, the three plates "2 Theo 350 lbs", "1 Mabel 900 lbs", "3 Fern 120 lbs" large in the bottom third, the host at the right. [real] | Top and bottom fifths both busy (arch, plates): captions need a banner. |
| 2d-ceremony-hero-host-line.jpg | +2.62 s, same camera | 0.3 s later: the giant lands; the host's line "1st Mabel! ... ell grown," shows above her, but her own name badge covers the middle of it (issue #19). [real] | as 2c |
The two pale-grey and red giants are Mabel's Jarrahdale and Theo's Cinderella (Content.FairFolk crops); Fern's is a Sugar Pie. The Jarrahdale is blue-grey in the game and reads as a grey cauliflower in daylight at this size.

CONCEPT 3, WHAT WILL YOURS BECOME? All four: no season clock, round time 60 s, the three looks STAGED client-side: three clones of Assets.PumpkinPreview, 125 lb Patch Pumpkin each, scaled and looked exactly as WeighIn.copyFor renders a look (PumpkinLook.scaleFor, PumpkinLook.apply on the orange Patch crop, setRosette, the PointLight at Visual.MutationLightRange, the Assets.Fx emitter at Visual.ShowFxMaxRate), on the stage platform at (46, 4, 0), 5.4 studs apart, Golden at the left (looking east), Frosted in the middle, Moonlit at the right. On the Patch crop Golden is gold with sparkles, Frosted is cream with white flecks, Moonlit is pink with glowing ribs and a pink light. The real podium's three giants stand behind them.
| File | Camera | What it shows | Caption room |
|---|---|---|---|
| 3a-looks-stage-weigh-off-sign.jpg (S4) THIRD | (28, 3.6, 11) -> (46, 5.6, 0), FOV 32 | From the south-west: the three on the platform, the "THE WEIGH-OFF" sign and its lanterns at the left, the podium's grey giant behind and Mabel's plate. Host hidden [staged]. | Top fifth: arch post and lanterns at the left, sky at the right; bottom fifth the stage's striped front. |
| 3b-looks-stage-northwest.jpg (S4) PICK | (28, 3.6, -11) -> (46, 5.6, 0), FOV 32 | From the north-west: the three large in the middle of the frame, sparkles on the Golden, flecks on the Frosted, the Moonlit's glow; Mabel stands far at the right with her badge. Host hidden [staged]. | Top fifth: sky with the arch's posts in the middle; bottom fifth the stage front. |
| 3c-looks-stage-straight.jpg (S4) SECOND | (24, 3.8, 0) -> (46, 5.8, 0), FOV 34 | Straight on and symmetrical: the three in a row under the arch's frame, the podium's orange giant at the left, Fern and Theo at the right edge. Host hidden [staged]. | Top fifth the arch's posts; bottom fifth the stage front and the step. |
| 3d-looks-stage-with-host.jpg (S2) | (26, 5.2, -10) -> (46, 5.6, 0), FOV 34 | The same from higher up with the real host in frame at the right (not hidden), Theo behind the Moonlit. | Top fifth clear sky with a balloon; bottom fifth the stage. |
The set is staged, but each pumpkin is the game's own render of that look. The Lumina crop was tried (S3) and read paler and less distinct; none of it is delivered.

CONCEPT 4, LANTERN NIGHTS (the Prize Pumpkin Field's BedWalk, the growers' giants with their own lantern faces, the garland). The live season clock was set through the Studio-only hook (d41-133) to a Lantern Night evening; the people were at their anchors (round time 300 s: Rosie at T4W, Bert at T5W). At both clocks SeasonCalendar.fairEvent says "lanternnight" and the Halloween dressing is on. 4a to 4g: clock 1793477310 = Sat 31 Oct 2026 20:08:30 UTC, giants 7.8 to 9.7 studs wide. 4h: 1792973310 = Mon 26 Oct 2026 00:08:30 UTC (the clock you named), giants 4.7 to 6.0 wide.
| File | Camera | What it shows | Caption room |
|---|---|---|---|
| 4a-lantern-night-arch-hero-garland.jpg (S7) SECOND | (116, 3.2, -147.5) -> (172, 7.5, -147.5), FOV 62 | Standing on the walk looking east through the arches: the garland of lanterns hanging down the BedWalk, Bert (badge) at the left, a glowing-face giant on each side, "Bert's Prize Pumpkin" and "Fern's Prize Pumpkin" on the posts, windmill and hills. | Top fifth sky with the first lantern and its pole in the middle; bottom fifth the walk's sand. |
| 4b-lantern-night-rosie-wink-giant-with-growers.jpg (S7) PICK | (116, 3.4, -146) -> (116, 5.0, -162), FOV 48 | Head-on to Rosie's giant, which wears her "wink" lantern face (two bright eyes, a wide glowing smile): Rosie (pink hat, badge) at the left, Bert (badge) at the right, the cornfield and hills behind. The best single frame of the Lantern set. | Top fifth clear sky; bottom fifth soil and the bed's rail posts. |
| 4c-lantern-night-bedwalk-oblique-garland-rosie-sign.jpg (S7) THIRD | (92, 8.5, -141) -> (150, 4.0, -165), FOV 50 | Low along the north row, an arch in the foreground, the garland lanterns glowing, Rosie's sign "Rosie's Prize Pumpkin / Fair grower / Tended 9 days - Bronze" at the bottom left of the walk, three growers' faces glowing down the row, Rosie (badge) and Bert beyond. | Top fifth sky with the arch's beam crossing it; bottom fifth the walk and beds (busy). |
| 4d-lantern-night-face-mabel-stars.jpg (S7) | (176, 3.4, -146) -> (176, 5.0, -162), FOV 48 | Mabel's giant, the "stars" face (star eyes, a V mouth), head-on. | Top and bottom fifths calm (sky; soil). |
| 4e-lantern-night-face-bert-sleepy.jpg (S7) | (146, 3.4, -146) -> (146, 4.8, -162), FOV 48 | Bert's giant, the "sleepy" face (down-turned eyes, a small mouth); Bert (badge) at the left. | as 4d |
| 4f-lantern-night-face-fern-smile.jpg (S7) | (146, 3.4, -148) -> (146, 4.9, -132), FOV 48 | Fern's giant, the "smile" face, shot from the walk's north side looking south; Theo (badge) out in the field at the far left, wearing a Halloween jack-o'-lantern hat (the Halloween dressing is on at this clock; at the Hub's real-time clock he wears a green cap), the windmill behind him, the market stall with its bunting and lanterns at the right. | as 4d |
| 4g-lantern-night-face-theo-wow.jpg (S7) | (176, 3.4, -148) -> (176, 5.0, -132), FOV 48 | Theo's giant, the "wow" face (square eyes, a square mouth); windmill, a balloon, the market stall. | as 4d |
| 4h-lantern-night-arch-hero-gm-clock-small-giants.jpg (S7) | as 4a | 4a's camera at the clock you named: the giants are 4.7 to 6.0 studs wide and no medal yet (the arch posts' signs, too small to read here, say "Tended 2 days" and "Tended 3 days" at this clock). Nearly the same picture as 4a with smaller giants. | as 4a |
Five faces: Rosie wink (4b), Mabel stars (4d), Bert sleepy (4e), Fern smile (4f), Theo wow (4g) are the five growers' faces from Assets.LanternFaces as drawn on their own giants; the glow is the game's. The sky is full daylight in all eight (finding #21).

CONCEPT 5, ONE FREE GIANT, ALL AUTUMN. Session S6: DevSeasonClock 1795262400 (Sat 21 Nov 2026 12:00:00 UTC) at play start, and a returning player seeded with a planted Prize Pumpkin (14,500 lbs, 28 tend days, planted Sat 24 Oct; d41-149) so that the day's first tend is available and adds +760 lbs, crossing Gold.
| File | Clock, camera | What it shows | Caption room |
|---|---|---|---|
| 5a-grower-giant-tended-rosie-sign-gold.jpg PICK | Sat 21 Nov 13:00:00 UTC, 0.05 s after the growers' 13:00 tend (the live clock was set to 12:59:35 by d41-133, 25 s before the burst's zero); (128, 3.6, -146) -> (112, 7.5, -165), FOV 56 | Rosie's Gold giant (21,610 lbs, 16.7 studs wide at this clock by report 148's table) in its named bed with its sign "Rosie's Prize Pumpkin / Fair grower / Tended 30 days - Gold" [real]; Rosie (pink) behind it, her arm raised in her tend gesture; the farm buildings and a garland lantern at the left, balloon at the top right. No water is visible. | Top fifth clear sky but for the stem tip (y 102 to 256) and the lantern at the left edge; bottom fifth the bed's rail. |
| 5b-grower-giant-tended-rosie-points.jpg | the same camera, 0.78 s after 13:00:00 | 5a's twin: the arm slightly different. Not a separate candidate. | as 5a |
| 5c-own-giant-tend-confetti-760-lbs.jpg THIRD | Sat 21 Nov about 12:01 UTC; (116, 3.6, -147) -> (116, 8, -129), FOV 58; 0.75 s after Season_Tend was fired | The player's own Prize Pumpkin (15,260 lbs after the tend, Gold crossed) in its bed, tended through the real Season_Tend remote: medal confetti and the leaf-and-glint burst over the stem against a clear sky; Fern (badge) at the left; the own bed's sign is switched off [staged], so a blank board stands at the right. The "+760 LBS" label is already faint. | Top fifth confetti on clear sky; bottom fifth soil and rails. |
| 5d-own-giant-tend-plus-760-lbs-label.jpg SECOND | the same tend, 0.38 s after Season_Tend was fired | The "+760 LBS" float label crisp at the stem, the first confetti and leaves leaving it; the same bed and board. | as 5c |
No frame shows the water splash (finding #20). The giant swells only a few pixels in the first second.

=====================================================================================================
3. HOW THE FRAMES WERE MADE
=====================================================================================================
- Seven short play sessions, each under the DevPlayLock protocol: the lock taken by d41-129 (d41-149 for the late-season session) only when it was free or 600 s old and no other Dev attribute stood on ServerStorage; the play started by me, stopped by me, and the next call (d41-130) took off my DevSeasonClock only when it is one of my clocks, my DevSeedJson only when it is one of my three seeds, and the lock only when it is mine. Times are UTC.
| # | Lock taken | Clocks | About | Shot (delivered) |
|---|---|---|---|---|
| S1 | 00:42:46 | DevSeasonClock 1794312000, then live 1792324800 (Sun 18 Oct 12:00) | 6 min 7 s | scouting: five small calls, bursts a2 and a3, one single frame; none delivered. Learned: the family lingers beside the growers' row at round time 170 to 510, and a Hub grower walks away once the field is open (Theo did). |
| S2 | 00:54:21 | none (real clock) | 3 min 42 s | burst h2 (10 frames kept) (1c, 1e, 3d) |
| S3 | 01:04:17 | none | 3 min 37 s | burst h3 (9) (1a) |
| S4 | 01:09:06 | none; live 1793477310, then 1792973310 | 4 min 27 s | bursts h4 (7) (1b, 1d, 3a, 3b, 3c) and fa, fb (10; the first Lantern run, taken at ground level where the rails and posts hid the giants: superseded by S7, not delivered) |
| S5 | 01:20:26 (the chunk waited until 124 s before the boundary) | none; ceremony seed; boundary 1792200150 | 3 min 28 s | burst c1 (70 frames, capped) (2a to 2d) |
| S6 | 01:24:25 | 1795262400; live 1795265975 (Sat 21 Nov 12:59:35), then 1795348800 (Sun 22 Nov 12:00) | 4 min 7 s | bursts t1 (own tend: 5c, 5d), t2 (Rosie's 13:00 tend: 5a, 5b), t3 (the own tend again, started 1 s late: no effect in it, not delivered) |
| S7 | 01:44:22 | none; live 1793477310, 1792973310, then 1793019575 (Mon 26 Oct 12:59:35) | 3 min 36 s | bursts ga (16) and gb (6) (4a to 4h), t4 (Rosie's tend while her giant was small, to see the splash: the camera stood behind her bed's sign, unusable, not delivered) |
822 frames were kept in the session scratchpad (the h, f and g bursts took one frame per 2 to 7 s, the c and t bursts about 13 a second); 25 are delivered, the rest are not in the repo.
- Seeds: the Hub seed is the walkthrough's returning player `{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000}}`; the ceremony seed adds goldenDone:true and a Patch slot planted 600 s earlier with growthSec 60 (so the weigh-in is a light, plain pumpkin that cannot beat a grower); the late-season seed adds a season block (id 1, startDay 20750, lbs 14500, accruedDay and lastTendDay 20777, tendDays 28, tendsToday 1, lastTendAt the day before, so that the clock day's first tend is available).
- The kit (world/d41-127-play-capture-kit-ads.luau, client datamodel, report 148's with additions): every PlayerGui ScreenGui, the core GUI and the CoreGui top bar off; a render step at Last priority holds the Scriptable camera and runs a timeline of poses; the 16 trail dots hidden by Transparency and emitters off, never ClearAllChildren on anything under ClientFx (ClientFx.Growers and ClientFx.People stay visible and untouched); the own character hidden (LocalTransparencyModifier, nameplate off); the people's badges left on; WB.round(tau) sets the client-local DevRoundOffset on ClientFx.People so the folk are at a chosen round time; WB.say puts a FolkSay card on a speaker; WB.stage holds the staged objects in Workspace.WB155Stage, destroyed with the session.
- The people: FairFolk runs on the 10-minute weigh-off round. Round time 60 s keeps the family far from the growers' row. Before the field opens (Fri 23 Oct 2026 16:00 UTC) the three Hub growers stay home all round, which is the state of every concept 1 frame. After it opens, one of the three walks a field trip for round time 14 to 520 s, and the family and the field people gather round the podium at 520 to 614 s; so in the live game the lineup of three at home holds at the start and end of a round, and the card for it is honest at those moments. Round time 300 s puts Rosie at her bed T4W (tend 57 to 482 s) and Bert at T5W.
- Capturing: world/d41-128-capture-burst.ps1 fronts the Studio window (Studio stops redrawing while another window is in front), takes PrintWindow frames as fast as it can or every N seconds, crops the 2556 x 1153 viewport, and puts the previous window back; the frames are named by their time from a mark (server time and the machine's UTC clock agreed to 0.004 s). world/d41-137-contact-sheet.ps1 made the 16:9 previews I looked at.
- Why the Lantern frames are head-on: the first run was at ground level and the beds' rails and the arch posts hid much of each giant; the second run (d41-156) stands at the midpoint of two arches, on the centre line of each bed's row, so no post is in the way.

=====================================================================================================
4. WHAT LOOKED WRONG IN THE GAME WHILE I WAS THERE
=====================================================================================================
1. The host's line is covered by her badge (2d). The host's and the keeper's lines go through TextChatService:DisplayBubble (FairLife.speak), restyled by styleBubbles (colour, ink and font only); the engine puts the bubble at the head, and the badge (FairLife.makeBadge, StudsOffset = FairLife.badgeOffset) sits at the same height, drawn on top. The FolkSay cards avoid it because FolkTalk raises the card over the badge by the authored offset. Seen with the camera about 9 studs from her in 2d (about 15 in the wide pose), well inside the badge's 50-stud reach (Npc.NameDisplayStuds), so a player standing at the podium would see the same; the keeper's lines take the same path and I did not capture them. Issue #19.
2. No water splash on a giant (5a to 5d). GrowerBeds.tended (Fx.burst("WaterSplash", foot(giant))) and Season.prizeTended (foot = body.Position minus half the body's height) burst it at the soil-contact point under the body; the template's drops (3 to 8 studs high) and mist (2 studs wide) stay inside anything wider than about 7 studs (width = 0.6 x the cube root of the weight: 7 studs is about 1,600 lbs, roughly day 5 of the season). None shows in the frames I looked at from the own tend's 184-frame burst (t1) and Rosie's 186-frame burst (t2); the contact sheets cover the whole 14 s of each. The only visible beats are the leaf-and-glint burst at the top, the "+N LBS" label, the medal confetti and Rosie's gesture. Issue #20.
3. Lantern Night is not night. Lighting stays at ClockTime 16.5, Brightness 2.2 at 20:08 UTC and at 00:08 UTC; the event adds only a warm tint and the glow. The faces and the garland read well, but a "night" look would have to be an ad grade or an experience-designer change. Issue #21.
4. The ceremony shows round plates and no stem rosettes, and the crowd is thin (Rosie behind Theo's giant; the host). The stem rosette starts at 2,000 lbs and the podium's three entries weigh 900, 350 and 120. A player's giant over 2,000 lbs on the top step would carry one; that needs a Gold-weight entry and a player name on the podium, which I kept out. Issue #22.
5. The "+760 LBS" float label (Fx.float, 1.2 s, fading out from the first frame) is a white label about 100 px wide at the stem in a 2,556 px frame; crisp for about 0.3 s (5d), faint and half behind the confetti after (5c). At feed size it is hard to read. Noted, no fix asked.
6. The growers' faces are neutral and half under their hats (frames 1a to 1e). Not a defect; it is what Aiden's "faces with expression" comparison is about, and the cast refresh is recorded in the brief.
7. Mabel's champion giant on the podium is the blue-grey Jarrahdale and reads as a grey cauliflower in daylight at this size (2a to 2d). The orange and red giants beside it read as pumpkins. Noted for the board's choice of frame.
8. A hot-air balloon (FairLife's) drifts through the Hub and appears in 1c, 1e, 3d and 4g; it is real and harmless, and 1a and 1d avoid it.

=====================================================================================================
5. VERIFICATION
=====================================================================================================
- No UI in any delivered frame (viewed all 25 whole): no HUD, core GUI, top bar, gift page. What shows is world space: the people's badges, the podium's plates, the bed signs, the "+760 LBS" label, the speech card and the host's bubble.
- No real user name in any frame: the own character is hidden and its nameplate off; the own bed's sign (which reads the player's display name) is switched off in 5c and 5d and is not in any other frame; the podium shows only the three growers; the names that do show are the growers', "Hattie Marrow" and "Fair grower" / "Fair host".
- Nothing the game does not have: every object is a game object or a client-side clone of an Assets template used as the game uses it; no AI art, no retouching. The staged items are listed in section 2 per frame.
- Trail: no ClearAllChildren anywhere in this run's chunks; the Destroy calls in the kit and the staging chunks remove only my own Workspace.WB155Stage objects and cards, and the one pooled Fx copy of WB.burst (which no delivered frame uses).
- Dev attributes: none of mine anywhere after each session (d41-130 after every one) and at the end (d41-159 at os.time 1792202586: ServerStorage carries DevSeasonClock, DevSeedJson and DevPlayLock "roblox-playtester 1792202391", the roblox-playtester's, which I did not touch); no WB* object in Workspace; no AgentHelpers; Studio in Edit (running false). The place guard `assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, ...)` starts every chunk that writes; read-only client chunks that write nothing carry none and say so in their headers.
- The world is unchanged: d41-159 reads Map 827 parts, Hub 199, FairNpc 6, FolkMark 79 (14 on Terrain), Lighting 16.5 / 2.2 with six children, one SpawnLocation (Map.Hub.SpawnLocation, enabled).
- No script, no UI instance, no remote or setting was touched; Edit-mode calls were reads plus the attribute writes of d41-129, d41-149 and d41-130. Nothing was saved or published (Alt+P is Aiden's); the HOLD FAST place and universe 10767863521 were never opened; I stopped no session I did not start.
- Output: read once at the end, it holds only the PlayerData line of the roblox-playtester's session ("PlayerData: mode Memory"); I did not read it after my own sessions, and the kit's trail handling is report 148's, whose reads found no TrailDot error.
- Contention: the luau-reviewer read Studio in Edit and the roblox-playtester ran its own sessions throughout; from 01:28 to about 01:44 UTC (between S6 and S7) and again from about 01:49 (after S7) its lock stood or its play session ran, so I waited with Edit-mode polls (d41-160) and never took, cleared or touched a lock that was not mine. That wait cost the second ceremony take (it needs a window of two minutes before a boundary).
- Files: every chunk run is saved in world/ as d41-NN-<what>, the file equal to what ran, with the differences said in its header; d41-131, d41-145, d41-163 and d41-164 were saved in the closing pass from the calls as sent (the first two were read-only Edit chunks, the others client reads and one framing call); d41-155 and d41-157 are marked NOT RUN.

TOTAL PART COUNT: 827 / 880 (Map; 838 / 880 in the Halloween dressing; Hub 199; no part added by this run)
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), unchanged (the only SpawnLocation, enabled)

REMOVED: None

ROLLBACK:
- Nothing in Studio changed, so there is nothing to undo there: the Dev attributes were set and removed within each session, and the play sessions' client-local changes (camera, GUIs, trail dots, staged pumpkins and card, hidden host and bed sign) went when play stopped.
- Files: delete reports/v2/155-ad-captures/, reports/v2/155-world-builder-ad-captures.md and world/d41-123 to d41-164, or revert the commit that adds them. Report 148's files are unaffected.
- Lighting: unchanged. Nothing was saved or published.

ISSUES:
#19 [MEDIUM]: the host's winners line, and the keeper's lines, are covered by the speaker's own FolkBadge
Location: src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairLife.luau (speak: TextChatService:DisplayBubble(head, line.text); styleBubbles: OnBubbleAdded sets BackgroundColor3, TextColor3, FontFace only; makeBadge / badgeOffset); seen at Workspace.Map.Hub.People.Host.Head (her FolkBadge)
Expected: the line readable above the name plate, as FolkTalk's card is (it is raised over the badge by the authored offset)
Actual: "1st Mabel! [badge: Hattie Marrow / Fair host] ell grown," in frame 2d, camera about 9 studs from her (the badge's reach is 50)
Impact: the weigh-off's main announcement is partly hidden for any player within 50 studs of the host while she speaks (the keeper's lines take the same path); cosmetic
Fix: luau-scripter - raise the engine bubble clear of the badge (BubbleChatConfiguration.VerticalStudsOffset by the badge's height) or hide the speaker's badge while its bubble shows; I re-take 2d and the host-line frame afterwards (world/d41-155's plan)

#20 [LOW]: the tend's water splash is invisible on any giant wider than about 7 studs
Location: src-mirror/StarterPlayer/StarterPlayerScripts/Client/GrowerBeds.luau line 377 (Fx.burst("WaterSplash", foot(giant), nil)) and Season.luau lines 520 and 540 (foot = body.Position - Vector3.new(0, body.Size.Y / 2, 0))
Expected: "being tended (the water splash)" for a Prize Pumpkin "Tended N days - Gold" (the brief's concept 5)
Actual: the burst starts at the soil-contact point under the body; its drops (3 to 8 studs) and mist (2 studs) stay inside the body; none visible in the contact sheets of the own tend's 184-frame burst (t1) and Rosie's 13:00 tend's 186-frame burst (t2)
Impact: the daily tend, the game's one daily action, shows its water beat only on small giants (under about 1,600 lbs); on a Gold giant a player sees only the leaf-and-glint burst, the label and the swell; and the ad cannot show the splash on a Gold giant
Fix: luau-scripter (a position change, feature-sized, Game Master's call) - burst the splash at the giant's near rim toward the TendAnchor, or above its top; I re-take concept 5 afterwards. Or the ad shows 5a, 5c or 5d without it

#21 [LOW]: Lantern Night has no dusk, so "Lantern Nights" frames are golden hour
Location: Lighting (ClockTime 16.5, Brightness 2.2 at every clock) and the event's EventGrade tint
Expected: n/a (the brief says "Lantern Nights" and asks for the giants with glowing faces)
Actual: a blue sky, a low warm sun and glowing faces in all of 4a to 4h; at Mon 26 Oct 00:08 UTC and at Sat 31 Oct 20:08 UTC alike
Impact: none for play; the ad's "night" is only as dark as the grade over a real frame
Fix: Game Master - decide whether the card says "evenings" or asks the experience-designer for a darker evening grade; none for the builder

#22 [LOW]: the ceremony frames have no crowd and no stem rosettes (a gap in the brief's list, not a bug)
Location: concept 2 of prompts/ad-mockups.md ("the winner's pumpkin hopping up, rosettes, the host, the crowd cheering"); Balance.Visual.StemRosetteFromLbs = 2000; Content.FairFolk entries 900, 350, 120
Expected: rosettes and a cheering crowd
Actual: the hop, the confetti, the host cheering and round "1 / 2 / 3" plates; the gathered people (Rosie at C9, Bert at C10, the family at C5 and C6, behind and beside the podium) were never framed: the first take's burst stopped at its 70-frame cap 2.7 s in
Impact: concept 2 shows the moment but not the crowd
Fix: world-builder on request - a second take (world/d41-155, with the crowd pose and a 260-frame cap) when a Studio window is free; the host line waits for #19 or a client-side badge hide

WAITING ON AIDEN:
- None (nothing in Studio changed; no gate was hit)

READY FOR REVIEW
