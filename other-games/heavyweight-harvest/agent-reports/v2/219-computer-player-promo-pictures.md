=== TEST REPORT ===
Cycle: giant-pumpkin v2 ("Heavyweight Harvest" on Roblox; live v723 = Drop 4.1.4), the picture run for Aiden's store thumbnails and the ad refresh (report 219). A capture run, not a test.
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697). Every Edit chunk that wrote began with the place assert.
Report path: T-Interactive/games/giant-pumpkin/reports/v2/219-computer-player-promo-pictures.md (I did not write it; the GM files this text and the pictures)
Architecture: architecture-v2-drop4.md and -drop4-1.md for the paths; reports 214 and 172 for the cat hooks and the clock method; prompts/ad-mockups.md for the concepts
Task: 10 to 14 clean pictures of the live build for thumbnails and the ad frames: no HUD, no avatar, warm light, subject clear, fair behind
Walkthrough: the shot list in the brief (Session A opening day, B Halloween week, C late season, plus up to 4 extras); no win signal (capture run)

Level completed: no (capture run: no goal was tested)

SHORT VERSION
- All 10 listed shots are captured, plus the 4 extras (seed cart arriving, fair from above, stage with the host, a walk among the giants). Every shot has one pick and one or more alternates. 60 play captures and 9 Edit scouting captures; 0 timed out.
- Shot 1 deviates: no fair folk walk under or near the arch (see FALLBACKS). The arch frames have the seed cart and Turnip the pony coming through it instead.
- Nothing is saved to the repo. Every picture is a jpg in the GM session's tool-results folder, 1546 x 1080 (the 1651 x 1153 viewport scaled by 0.9364). The 16:9 band at that scale is y 105 to 975 (1546 x 870).
- D below = C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\ea123f95-0d02-4ebf-ab54-bd3a1f5b2c0e\tool-results\

GOAL VERIFICATION:
- Win signal (Walkthrough): none named (capture run)
- Observed: not applicable
- Match: not applicable
- Game responded: not tested
- Pre-session state: fresh at every start (DevPlayLock nil or my own; no ClientFx in Edit; no Dev attribute anywhere)

DRAW CHECK (every one passed)
- Edit before the first start (23:01:31): RenderStepped 27 in 1.01 s, ViewportSize 1651 x 1153.
- Play Client right after each start: A 26 in 1.01 s, B 26 in 1.01 s, C 26 in 1.01 s, all 1651 x 1153. Edit after the last stop (23:41:41): 26 in 1.00 s.

MOVEMENT AUDIT:
- character_navigation: not used (capture run). Keyboard and mouse: not used.
- The avatar never moved: it stood hidden at the spawn (-44, 4.64, -72) in Patch 1. It was never in a kept frame.
- Mode used: camera only (a Client RenderStep sets CameraType Scriptable, CFrame and FieldOfView every frame, priority Last; it survived the plugin's camera reset after each execute_luau).
- AgentControl fallbacks: - None. No teleport, no moveTo, no resetCharacter, no InputHoldBegin.

SESSIONS (UTC, 22 Oct 2026; each at most 10 min; 23.0 min of play in all)
- A: DevSeasonClock 1792771800 = Fri 23 Oct 16:10:00, play 23:17:30 to 23:26:45 (9.3 min). The brief said 1792772400 (16:20:00); see FALLBACKS.
- B: DevSeasonClock 1793275800 = Thu 29 Oct 12:10:00, play 23:27:20 to 23:35:55 (8.6 min). Halloween dressing on (costume hats, lantern faces); Lantern Night runs 12:07:30 to 12:27:30.
- C: DevSeasonClock 1795266600 = Sat 21 Nov 13:10:00, play 23:36:15 to 23:41:15 (5.1 min). The brief said 12:30; see FALLBACKS. Giants 11,200 to 25,380 lbs.
- Whole run 23:01 to 23:42 (41 min).

PICTURES
How to read a line: file | shot | session | camera (x, y, z) -> look-at (x, y, z), FOV | what is in frame | note. All paths are D + the file name.

THE 14 PICKS
1. D mcp-Roblox_Studio-blob-1792712138372-drb00h.jpg | shot 1 (arch) | B, Lantern Night, capture 23:35:38 | (-229.0, 3.4, 19.5) -> (-200.0, 10.5, 15.0), FOV 62 | the arch sign "HEAVYWEIGHT HARVEST" full and legible; Turnip the pony and the seed cart rolling through the arch toward the camera, pony first; the avenue of yellow trees at left, the road and the fair at the far end | best arch frame; the sign reads fully; the left yellow tree fills a third of the left edge (framing, not clutter). The cart pass is timed (see FALLBACKS)
2. D mcp-Roblox_Studio-blob-1792712459909-flgc9j.jpg | shot 2 (Pip and Marmalade) | C (cat clock hooks, not season-bound), capture 23:40:59 | (-29.0, 5.9, 1.3) -> (-40.2, 6.0, 4.9), FOV 44 | Pip leaning in with his straw hat, smiling; Marmalade lying on the counter's end, eyes shut; a fresh pink heart rising between hat and name plate; plate "Pip Furrow / Seed stall" fully clear; seed cards at right | cleanest of 6 tries; the heart is young and clear of the plate
3. D mcp-Roblox_Studio-blob-1792711363487-fbwmos.jpg | shot 3 (Marmalade mid-walk) | A, capture 23:22:43; cat pinned at tau 2.2 of the lantern + pet outing | (-26.2, 2.2, 11.1) -> (-35.0, 2.5, 8.2), FOV 40 | Marmalade walking toward the camera, green eyes, red collar and gold bell; Pip peeking over the counter behind him with his plate; "SEED STALL" cards; yard, lantern posts and the fair's arch at left | low and close; everything inside the band
3b. D mcp-Roblox_Studio-blob-1792711875964-hdtbhx.jpg | shot 3 (Marmalade mid-hop) | B, capture 23:31:15; cat pinned at tau 1.13 (hop down, in the air) | (-29.4, 2.7, 2.5) -> (-37.6, 4.1, 5.9), FOV 44 | Marmalade leaping off the counter in profile, tail up, legs out; the yard, bunting and a scarecrow behind | his right ear tip touches the band's top edge (y about 105): crop from y 100 or accept a 5 px clip
4. D mcp-Roblox_Studio-blob-1792711448552-mm4s2m.jpg | shot 4 (growers' row) | A, folk clock tau 538, capture 23:24:08 | (44.5, 6.6, 32.5) -> (58.0, 5.8, 20.2), FOV 50 | Fern (orange beret), Theo (green cap), Mabel (grey hair, yellow top) in a row with plates "Fern / Fair grower", "Theo / Fair grower", "Mabel / Fair grower"; trolleys behind, the stage and the "PRIZE PUMPKIN FIELD" sign at left, golden sky | the family (parent and child) is hidden client-side in this frame only: they stood between the camera and the row (see FALLBACKS)
5. D mcp-Roblox_Studio-blob-1792711476798-ks7w36.jpg | shot 5 (Prize Field from the BedWalk) | A, capture 23:24:36 | (87.0, 6.6, -146.9) -> (140.0, 3.2, -147.0), FOV 58 | the first garland arch framing the BedWalk; beds with signs ("Rosie's Prize Pumpkin", "Prize bed"); the growers' golden giants (opening day: 200 lbs, small); a hanging lantern; corn and dusk sky | on the opening day the giants are 3.5 studs (200 lbs each): the beds read as sparse. The Prize board is in alternate 5b
6. D mcp-Roblox_Studio-blob-1792711490932-zidzqb.jpg | shot 6 (patch, show pumpkins) | A, capture 23:24:50 | (-3.0, 4.3, -80.0) -> (4.0, 5.6, -50.0), FOV 62 | an unclaimed patch's three show pumpkins (pale gold, orange, red-orange), the gate, bunting, lantern posts, the fair's gates and lawn behind in evening light | the show pumpkins are one size, three colours; "pumpkins of different sizes" is covered better by pick 9. The "NEW PLOT 300 coins" signs are out of frame or illegible (Issue #2)
7. D mcp-Roblox_Studio-blob-1792711683053-st8szg.jpg | shot 7 (fair folk in costume hats) | B, folk clock tau 538, capture 23:28:03 | (33.0, 8.6, 41.0) -> (51.5, 5.6, 21.5), FOV 54 | six people in costume hats: the host Hattie Marrow in a purple witch hat on the stage, the parent in a green witch hat, the child in a blue pumpkin cap, Fern in fox ears, Theo in an orange pumpkin beret, Mabel in an orange witch hat; plates for the host and the three growers; a glowing lantern prop in the foreground, the Records board above; Lantern Night orange light | the foreground lantern's lower half falls in the cropped bottom
8. D mcp-Roblox_Studio-blob-1792711824386-jx3b0q.jpg | shot 8 (lantern-faced giant) | B, capture 23:30:24 | (112.6, 2.8, -145.6) -> (116.8, 4.7, -162.0), FOV 50 | Rosie's 2,520-lb giant, its jack-o'-lantern face glowing, stem and leaf, framed by the bed fence posts; the corn and the sky behind | a single giant, centred, subject fully in the band. The other four giants are in 8b to 8e
9. D mcp-Roblox_Studio-blob-1792712217615-7ifk6r.jpg | shot 9 ("one free giant, all autumn") | C, capture 23:36:57 | (70.0, 21.0, -120.0) -> (150.0, 7.0, -150.0), FOV 58 | the five growers' giants (11,200 to 25,380 lbs, 13 to 18 studs) in their beds along the glowing lantern walk; Rosie with her plate at left; the empty Bed 1 in the middle and the board "TOP PRIZE PUMPKINS ... Your pumpkin could be here" in the foreground | the story of the picture is the empty bed; the board's bottom edge is cropped by the band, its text is not
10. D mcp-Roblox_Studio-blob-1792712257506-msqn31.jpg | shot 10 (Mabel's giant and sign) | C, capture 23:37:37 | (175.5, 2.0, -146.2) -> (171.0, 6.2, -156.5), FOV 76 | a low wide-angle hero: the sign "Mabel's Prize Pumpkin / Fair grower / Tended 30 days · Gold" fully legible at left; Mabel's 25,380-lb giant towering at right against a deep blue sky | the "Tended N days · Gold" sign is ad concept 5's text; a lot of calm sky for a caption
E1. D mcp-Roblox_Studio-blob-1792712402593-d8807m.jpg | extra 1 (seed cart arriving) | C, capture 23:40:02 (server 1792712402.6, 2.6 s after the restock) | (-24.0, 5.4, 25.0) -> (-45.0, 3.2, 14.0), FOV 56 | the cart (striped canopy, crates, wheel) with Turnip the pony at the stall; Pip with the bubble "Cart's here! Fresh seeds!"; Marmalade on the counter; "SEED STALL" sign; lantern post, yellow trees, the road | the foreground pumpkin pile is cut by the band's bottom; a sparkle glint over the pony (Issue #4)
E2. D mcp-Roblox_Studio-blob-1792711913826-kdwbgd.jpg | extra 2 (fair from above) | B, Lantern Night, capture 23:31:53 | (-24.0, 50.0, -106.0) -> (6.0, 0.0, -8.0), FOV 56 | the hub from the north-west: patches with coloured giants in the foreground, the lawn, the stage with the host, the stall tent, folk in witch hats; amber light | the foreground bunting lines and a gate beam cut across the frame; haze brown at the top; the spawn pad marker is visible at bottom right (a world object, not HUD)
E3. D mcp-Roblox_Studio-blob-1792711888442-41awkh.jpg | extra 3 (the host) | B, capture 23:31:28 | (33.5, 6.0, 11.6) -> (42.3, 6.8, 8.0), FOV 50 | Hattie Marrow in her purple witch hat on the stage, the lantern-lit field behind, a "Back for the bell" trolley card at right | a portrait; her name plate is above the frame. The wide stage frame is E3b
E4. D mcp-Roblox_Studio-blob-1792712323495-3sq5gf.jpg | extra 4 (a walk among the giants) | C, capture 23:38:43 | (89.0, 3.2, -146.9) -> (150.0, 8.0, -147.0), FOV 66 | the first garland arch framing the BedWalk lined by golden giants (13 to 18 studs), signs "Rosie's Prize Pumpkin ... Gold" and "Prize bed", a hanging lantern, sunset sky | symmetric; reads at thumbnail size

ALTERNATES KEPT (all usable)
- 1a  D mcp-Roblox_Studio-blob-1792711537349-cthxdx.jpg | shot 1 | A, Golden Hour, 23:25:37 | same camera as pick 1 | the cart and pony 15 studs beyond the arch coming toward the camera; warm peach arch | cart smaller than pick 1
- 1b  D mcp-Roblox_Studio-blob-1792711174565-0cczsl.jpg | shot 1 | A, 23:19:34 | same camera | the arch with the cart's back just past it heading east into the fair | pony not visible
- 1c  D mcp-Roblox_Studio-blob-1792711096171-ivf5gt.jpg | shot 1 clean | A, 23:18:16 | (-238.0, 4.2, 15.0) -> (-201.0, 11.0, 15.0), FOV 60 | the arch, no cart | the left yellow tree fills a third of the frame
- 1d  D mcp-Roblox_Studio-blob-1792711966407-3ek0cf.jpg | shot 1 clean | B, Lantern Night, 23:32:46 | same camera as pick 1 | the arch, no cart, deep blue sky
- 1e  D mcp-Roblox_Studio-blob-1792711147144-e2rm71.jpg | shot 1 | A, 23:19:07 | (-258.0, 3.3, 21.5) -> (-201.0, 10.5, 15.0), FOV 55 | the arch at the end of an avenue of yellow canopies | the canopies are a heavy yellow wall; weaker
- 2a  D mcp-Roblox_Studio-blob-1792711309860-efqful.jpg | shot 2 | A, 23:21:49 | same camera as pick 2 | the heart young but touching the right end of the plate
- 3a  D mcp-Roblox_Studio-blob-1792711862619-4sqazc.jpg | shot 3 hop | B, 23:31:02 | (-29.3, 2.7, 6.2) -> (-37.7, 4.2, 5.8), FOV 44 | the cat mid-hop seen from the front against the stall; his head touches the post and the counter fills the bottom
- 4a  D mcp-Roblox_Studio-blob-1792711400511-mtwb6b.jpg | shot 4 | A, 23:23:20 | (50.0, 6.4, 4.5) -> (58.0, 5.9, 20.2), FOV 52 | the row with the family's child (teal hat) and parent at the right; Theo hides Mabel
- 5a  D mcp-Roblox_Studio-blob-1792711462250-2jedvd.jpg | shot 5 | A, 23:24:22 | (95.5, 7.4, -146.8) -> (142.0, 2.8, -147.0), FOV 62 | the BedWalk under a garland beam (a dark band across the top); signs readable
- 5b  D mcp-Roblox_Studio-blob-1792711552908-vo4xdi.jpg | shot 5 | A, 23:25:52 | (84.0, 6.0, -134.0) -> (101.0, 4.2, -112.0), FOV 62 | the Prize board "TOP PRIZE PUMPKINS / Boosts and passes never count here / Your pumpkin could be here" and the weekly board; a lantern post fills the right edge
- 6a  D mcp-Roblox_Studio-blob-1792711577434-b1gfqt.jpg | shot 6 / extra | A, Golden Hour, 23:26:17 | (-18.0, 62.0, -112.0) -> (8.0, 0.0, -4.0), FOV 55 | the fair from above with the patch pumpkins in many colours in the foreground | bunting lines cross the frame; a "New plot 300 coins" sign is in the bottom-right corner, in the cropped zone
- 6b  D mcp-Roblox_Studio-blob-1792711566924-s4c4fj.jpg | extra | A, 23:26:06 | (-62.0, 36.0, -78.0) -> (12.0, 2.0, 6.0), FOV 58 | a lower oblique over the hub; busier than 6a
- 6c  D mcp-Roblox_Studio-blob-1792712000601-5wxl0u.jpg | shot 6 in Halloween week | B, 23:33:20 | same camera as pick 6 | near-identical to pick 6 with tiny witch-hat folk at the far gates
- 7a  D mcp-Roblox_Studio-blob-1792711670066-8sl924.jpg | shot 7 | B, 23:27:50 | (38.0, 8.0, 36.0) -> (52.5, 5.4, 21.0), FOV 56 | the same group closer: the parent's back in the foreground (green witch hat), the child, Fern, Theo, Mabel, the host at left
- 8a  D mcp-Roblox_Studio-blob-1792711752017-02wnvw.jpg | shot 8 | B, 23:29:12 | (101.0, 3.3, -146.6) -> (150.0, 6.6, -164.0), FOV 50 | Rosie's sign "Rosie's Prize Pumpkin / Fair grower / Tended 7 days · Bronze" large at left, her glowing giant above it cut by the frame, three more giants down the row
- 8b  D mcp-Roblox_Studio-blob-1792711953041-35we6u.jpg | shot 8 | B, 23:32:33 | (103.0, 6.4, -146.4) -> (141.0, 4.4, -163.5), FOV 52 | Rosie's glowing face at left (cut), Bert with his plate tending his giant, a big hanging lantern, the BedWalk
- 8c  D mcp-Roblox_Studio-blob-1792711735946-riozty.jpg | shot 8 | B, 23:28:55 | (146.0, 22.0, -118.0) -> (146.0, 5.5, -165.0), FOV 62 | the three south-row giants' glowing faces seen from above-north behind the lantern garland; busy
- 8d  D mcp-Roblox_Studio-blob-1792711775203-fhlidt.jpg | shot 8 | B, 23:29:35 | (128.0, 3.4, -149.0) -> (161.0, 6.2, -131.0), FOV 52 | "Fern's Prize Pumpkin / Fair grower / Tended 7 days" sign with Fern's glowing giant behind and Theo's beyond; lantern string overhead
- 8e  D mcp-Roblox_Studio-blob-1792711790747-cfkrom.jpg | shot 8 | B, 23:29:50 | (124.5, 3.1, -149.4) -> (158.0, 5.4, -131.0), FOV 56 | the same with two jack-o'-lantern piles at right; an arch post stands in the middle (weaker)
- 9a  D mcp-Roblox_Studio-blob-1792712204765-6eyixm.jpg | shot 9 | C, 23:36:44 | (76.0, 36.0, -104.0) -> (148.0, 5.0, -148.0), FOV 60 | the same field from higher; the upper third is hazy peach-brown
- 10a D mcp-Roblox_Studio-blob-1792712238491-evamxq.jpg | shot 10 | C, 23:37:18 | (176.0, 2.3, -145.6) -> (173.0, 7.2, -158.0), FOV 66 | Mabel's giant filling the frame, the sign cut at the left edge
- X1  D mcp-Roblox_Studio-blob-1792712311441-ba2hhd.jpg | extra | C, 23:38:31 | (125.6, 2.4, -146.4) -> (133.0, 6.8, -164.0), FOV 64 | Bert, small, with his plate between Rosie's giant (left) and his own (right), tend sparkle; an arch post stands at the right
- X2  D mcp-Roblox_Studio-blob-1792711900084-bv3bhm.jpg | extra 3b | B, 23:31:40 | (21.0, 7.5, 26.0) -> (42.5, 7.4, 5.0), FOV 56 | the weigh stage wide: striped deck, scale display, "THE WEIGH-OFF" gate with lit lanterns, the host small at the back, Theo at right, Records board | the host is small and off-centre; pumpkin bits in the bottom corners
- X3  D mcp-Roblox_Studio-blob-1792711927978-q4pywg.jpg | extra | B, Lantern Night, 23:32:07 | (90.0, 3.4, -36.0) -> (90.0, 9.0, -62.0), FOV 58 | the Prize Pumpkin Field gate "PRIZE PUMPKIN FIELD" in the Halloween purple and orange garland with lit lanterns, the path in, the Top Prize boards; deep blue dusk | a green hedge block at the bottom right
- X4  D mcp-Roblox_Studio-blob-1792712346575-bvgvlr.jpg | extra | C, 23:39:06 | (70.0, 30.0, 52.0) -> (30.0, 4.0, -6.0), FOV 60 | the hub from the south-east with the stall (Pip and Marmalade visible), lawn, stage, growers, barn and silo | bunting beam diagonal and two people in the bottom right
- X5  D mcp-Roblox_Studio-blob-1792712368828-684ym8.jpg | extra | C, 23:39:28 | (-24.0, 5.4, 25.0) -> (-45.0, 3.2, 14.0), FOV 56 | the stall with Marmalade mid-stride in the foreground at right and the seed cart a small speck far down the road; cut at the right edge
- X6  D mcp-Roblox_Studio-blob-1792712428140-wapu65.jpg and ...-ziw0hr.jpg and ...-exh0bs.jpg | shot 2 retakes 1 to 3 | C, 23:40:28 / 23:40:47 / 23:40:53 | same camera as pick 2 | a fading heart over the plate; a ghost of one; no heart with the cat's eyes opening

NOT KEPT (failed or duplicates): ...1792711210021-x9s5i1, ...1792711224877-s60hrl, ...1792711240676-s2x894 (shot 2 too tight or heart over the plate), ...1792711263337-1txxyx (view from the south blocked by the stall's side panel), ...1792711322731-oc5ylv (hop, camera too close), ...1792711348739-k0wm6r (walk, too close), ...1792711378585-l8bpz7 (the child blocks Fern), ...1792711692858-kzlegd and ...1792711706739-j9lsf3 and ...1792711836362-p75s5u (shot 8: sign and arch post, the giant's back, a post dead centre), ...1792711848345-p966io (camera below ground, cat read stale while Far), ...1792712017832-ykvtly and ...1792712035681-red27m (jack piles; a failed follow-cam), ...1792712112552-zqy0h3 (cart still far), ...1792712289392-uw1eab (post and sign), ...1792712357614-w5vfmb (no cart yet). Edit scouting (carry the Edit HUD, not candidates): ...1792710353750-l7vm6h (arch at 42 studs: the S of HARVEST missing, Issue #3), ...1792710384864-sqwsvy, ...1792710393649-liwnx1, ...1792710416250-7nd6ul, ...1792710553352-ae5gxv, ...1792710563834-ghx0l4, ...1792710662437-wiq3no, ...1792710675437-4ililz, ...1792710761216-5weig2.
Files from 22:32 to 22:45 in that folder are earlier runs', not mine.

THE BEST THREE FOR A THUMBNAIL
1. flgc9j (shot 2, Pip, Marmalade and the heart): two faces and a heart read at thumbnail size; warm colours; Marmalade's shut eyes and Pip's smile say "a gentle fair"; the plate and the heart are clean.
2. msqn31 (shot 10, Mabel's giant and sign): the hook in one glance, a giant pumpkin beside a legible "Tended 30 days · Gold" sign, low angle, deep blue sky for the caption (also ad concept 5).
3. drb00h (shot 1, the arch with Turnip and the cart): the title in the world, a character coming toward you, the fair behind; runners-up: d8807m (the cart at the stall), 7ifk6r ("Your pumpkin could be here"), st8szg (the costume group).

FALLBACKS AND DEVIATIONS (everything beyond the brief)
- Shot 1, fair folk: no folk walks under or near the arch. The arch is at (-200.5, 9.5, 15.0); the westmost folk marks are X_N1W (-44, 1, -41.5) and X_S1W (-44, 1, 41.5), 156 studs east, and folk beyond Folk.FarStuds (150) are parked. I gave the arch real life with the seed cart: it passes the arch at 30.7 s before each 5-minute restock and 38.7 s after it (pony first on the way home). I timed the camera with workspace:GetServerTimeNow and the replicated NextRestockAt.
- Clocks: A 1792771800 (16:10:00) instead of 1792772400 (16:20:00), so the whole 10-minute session sits inside Golden Hour (:07:30 to :27:30); B Thu 29 Oct 12:10:00, chosen as a Lantern Night (the brief left the hour to me; costume hats are on all day); C Sat 21 Nov 13:10:00 instead of 12:30, a Golden Hour (12:30 has no evening). The dates and the season state (Open) are the brief's.
- Studio-only hooks (client-made, gone with each session): on Workspace.ClientFx.Cat DevCatForce "lantern,pet" and DevCatOffset (a per-frame pin at tau 1.11 / 1.13 / 2.2 and a loop over 20.75 to 24.55 for the strokes); on Workspace.ClientFx.People DevRoundOffset (tau 538 for the gather in A and B; tau 215 in B for a walking-family try that failed because folk outside 150 studs of the camera are parked).
- Client-only changes: every PlayerGui ScreenGui Enabled false each frame and CoreGui off; the avatar's parts LocalTransparencyModifier 1 and its name display off; in frame A04 try3 (pick 4) the family's two clones (FolkParent, FolkChild) set LocalTransparencyModifier 1 because they stood in the camera's way; no other person or object was hidden, moved or cloned. No DepthOfField or colour change was used.
- Writes to the place: only ServerStorage attributes DevPlayLock ("computer-player 1792711044", refreshed to 1792711624 and 1792712168) and DevSeasonClock; both cleared at 23:41:41 and read back nil. Nothing saved or published; no repo file written.
- The 214 hook arithmetic worked as written (cat clock = server time + DevCatOffset; he only updates while the camera is within 150 studs, so move the camera near before pinning him).
- One execute_luau timed out (a 47 s wait loop); harmless. Edit-mode require(CatRules) fails in Edit (stale module cache), so I computed the cat timeline in the play Client: lantern + pet: HopDown 0.35 to 1.47 (air 0.90 to 1.32), Walk 1.47 to 3.10, Sniff to 4.65, Rub to 6.48, Look 9.42 to 14.41, HopUp 17.02 to 18.27, Loaf to 25.01; strokes at 21.01, 22.11, 23.21.

WHAT WORKED
- Draw: 26 frames a second at 1651 x 1153 in every session and in Edit before and after.
- HUD off: ScreenGuis enabled read 0 on every status read; no HUD in any kept frame. Avatar never visible.
- Name plates are camera-based (BillboardGui MaxDistance 50), so they show wherever the camera is within 50 studs, with no avatar near.
- The Edit-mode screen_capture with camera_position and look_at_position is a free scouting tool for static geometry (it carries the Edit HUD, 1546 x 1080).
- The cat, Pip's lean, the heart, the seed cart's pass and the growers' giants all behaved to their code; no game error.

BUGS FOUND:
- None that block anything; cosmetic observations below.

Issues Found:
#1 [LOW]: Pip's name plate and the cat's heart overlap from the customer side
Location: Workspace.Map.Hub.People.Keeper.Head.FolkBadge (the plate) and the pooled CatHeart BillboardGuis from Client.StallCat
Expected: the heart rises clear of the keeper's plate
Actual: seen from east of the counter the heart rises through the plate's right half; 4 of 6 stroke frames show the heart on or behind the plate (A02 try3, try5; C02 retakes 1 and 2); only retake 4 is clean
Impact: the picture of the game's most charming beat needs a lucky frame; a player sees the same overlap
Fix: experience-designer or luau-scripter: offset the heart's start or lift the plate while a heart is up (cosmetic)
#2 [LOW]: an in-world "NEW PLOT 300 coins" sign stands beside the show pumpkins of every unclaimed patch
Location: each unclaimed patch's slot sign (visible in Edit scouting ...5weig2 and in the bottom-right corner of alternate 6a)
Expected: ad frames have no price (ad-mockups.md: no price, no Robux, no pass)
Actual: it is an in-game coin price; none of the 14 picks shows it legibly
Impact: any patch frame from the gate side must be cropped or avoided in an ad
Fix: none needed; a note for the ad board (architect decides if a coin price counts)
#3 [LOW]: one Edit-mode capture of the arch sign drew "HARVE T" (the S missing)
Location: Workspace.Map.FairPaths.FairArch.SignBoard.SignGui.TitleLabel (LuckiestGuy, TextSize 70, 50 px a stud), capture ...1792710353750-l7vm6h at 42 studs
Expected: "Heavyweight Harvest" at every distance
Actual: the S dropped once in Edit; 9 play and Edit captures at 29 to 58 studs drew it fully (Text and TextBounds read right)
Impact: a thumbnail could ship with a missing letter; view each arch pick at 100 % before it goes up
Fix: world-builder only if it reproduces; none now
#4 [LOW]: a four-point sparkle glint drifts over the stall and the cat in about half the Golden Hour frames
Location: ClientFx particles in sessions A and C (Golden Hour); seen in A02 try2, C02 retakes 1 and 2, C14 try3
Expected: an even frame
Actual: a bright star lands on Marmalade's cheek, on a post or over the pony, at random
Impact: a stray star on a thumbnail looks like a smudge; the picks avoid it except E1 (over the pony)
Fix: none; it is the evening's Sparkle effect (a feature); retake a frame if one lands badly

Console: clean for the game. Each session: "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)", the engine's 5 UIBlox "FoundationProvider not found" blocks, and the plugin's "execute_luau changed camera type. Resetting from Scriptable back to Custom" lines; no game-script error or warning.
Screenshots: 69 taken (9 Edit scouting, 60 play), 0 timed out, 0 white or stale. Every pick was viewed after capture.
WAITING ON AIDEN:
- None. The window drew for the whole run.
AgentHelpers still installed: yes (ServerStorage.AgentHelpers: GameStateBridge, AgentControl; left for the GM to remove). 57 scripts in the place (55 + the 2 helpers).

NOTES FOR THE GM AND luau-notes (not issues)
1. execute_luau waits over about 40 s time out; keep waits at 25 s or less and re-issue.
2. The garland arches along the BedWalk have posts at about x = 91 + 10k (one stood dead centre at x 131); clean views across the walk come from x about 106 + 10k.
3. The cart passes the arch at restock minus 30.7 s and plus 38.7 s; with the camera at (-229, 3.4, 19.5) a capture 0.7 s after the release lands the cart at the arch.
4. The hub's growers are home for tau 520 to 614 (the gather) and again before 14; outside that one of the three is away on its trip, so a "growers in a row" frame needs DevRoundOffset to about 538. The family (parent and child) stands at (46.5, 22) and (49, 25.5) then, right where a west camera wants to stand.
5. The harness text (HUD off, hidden avatar, Scriptable camera, cat pin and loop, folk clock) exists only in this run's chunks; I can save it to a file if you want it kept.

PLAY SESSION STOPPED: yes (three sessions, each stopped by me with start_stop_play false, "Game Stopped"; get_studio_state then listed only Edit). Final Edit state at 23:41:41: ServerStorage DevPlayLock nil, DevSeasonClock nil; a sweep of every instance and every service found no Dev* or SeasonClockOffset attribute (only the two engine attributes on Lighting, RBX_OriginalTechnologyOnFileLoad and RBX_LightingTechnologyUnifiedMigration, which are not mine); no Workspace.ClientFx; Edit drawing 26 frames a second.
