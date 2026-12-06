=== EXPERIENCE REPORT ===
Run: giant-pumpkin ad mock-ups (2026-10-17), the board for Aiden
Studio: none (board)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/158-experience-designer-ad-board.md (not written by me; the Game Master files this text)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (the cast, badges, lines, decisions 1-26) and architecture-v2-drop4.md (the season, Lantern Nights, the Grand Weigh-Off on Sat 28 Nov)
Mode: board

SUMMARY: The board holds five ads cut from report 155's real Studio frames and the Regatta's empty slot. Each ad has captions in Luckiest Guy and Aiden's logo top left. Every caption word traces to the game's own copy, and you can tap a small frame to see it under the same captions. The pumpkins carry the set: Rosie's wink lantern face, the three looks and the Gold giant beside Rosie. The growers' lineup is the weak ad, and it is the one the cast refresh would lift most. Two of the brief's lines were made honest (ad 3) or shorter (ads 1 and 5).

BOARD:
- File: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\art\ads\board\index.html   Frames: 15 (5 hero mock-ups, 9 alternates, 1 placeholder) plus a 6-tile feed-size strip   Directions: single
- Top: what Aiden is choosing (4 numbered items), status chips (nothing spent, nothing public, your OK first).
- The set at a glance: the five heroes and the Regatta slot at about 170 px wide. At that size only the top line reads, and the board says so.
- Ad 1 Meet the growers (1a, cut a little closer): MEET THE GROWERS / CAN YOU BEAT MABEL?, with Mabel's real greeting "Forty autumns growing giants. Still a thrill!" drawn larger over her real card. A toggle switches between the larger card and true size. Alternates 1b and 1e.
- Ad 2 Who's the champ? (2a): WHO'S THE CHAMP? sits above the in-world THE WEIGH-OFF sign, with A WEIGH-OFF EVERY 10 MINUTES on the sand. Alternate 2c.
- Ad 3 What will yours become? (3b, cut closer): GROW IT. WEIGH IT. / WILL YOURS COME OUT GOLDEN?. Alternates 3d (with the host) and 3c.
- Ad 4 Lantern Nights (4b, moved left so all of Rosie is in): LANTERN NIGHTS / FROM MON 26 OCT, with a toggle to PICK A FACE FOR YOUR GIANT. Alternates 4f (smile) and 4d (stars).
- Ad 5 One free giant (5a, giant centred): ONE FREE GIANT / TEND IT ALL AUTUMN. Alternates 5d (+760 LBS) and 5c (medal confetti).
- Ad 6 The Pumpkin Regatta: a labelled empty slot reading "Drop 5 · Thu 5 Nov · Shot when it is built", with the caption idea RACE YOUR PUMPKIN BOAT. No art.
- Every mock-up has one real/staged line under it (taken from report 155), which updates when an alternate is tapped. Each also has "The words" (the source), "Why this frame" and "Good to know" (honesty and run windows).
- Aiden's reference: the Gemini board, small. Kept: one idea per ad, a character speaking, bold top and bottom captions, warm colour. Left out: its art and everything the game lacks.
- Next: the cast refresh would lift ad 1 most; nothing spent or public; Aiden approves first (spending gate on HQ); a 9-ad rotation; re-takes that would help.

DIRECTIONS:
- Single "Real frames, the game's own words": every ad is a real Studio frame with one idea and two short lines in the fair's type, and every word comes from the game's copy. Trade-off: honesty costs some drama. Lantern Night has no dark sky, the tend has no splash, the weigh-off has no crowd, and the growers' faces stay neutral until the cast refresh.

CHOICES FOR AIDEN:
- Ad 1, Mabel's card: A drawn larger so it reads on a phone (drawn) | B true size, as in the game
- Ad 2's frame: A 2a, the whole stage with the grey Jarrahdale small (drawn) | B 2c, the winner's hop, where the Jarrahdale fills the frame and reads as a cauliflower
- Ad 4's second line: A FROM MON 26 OCT, the date (drawn) | B PICK A FACE FOR YOUR GIANT, the action
- Changed lines (ad 1 cut to MEET THE GROWERS; ad 3 WHAT WILL YOURS BECOME? -> WILL YOURS COME OUT GOLDEN?; ad 5 cut to ONE FREE GIANT / TEND IT ALL AUTUMN): A keep the board's | B the brief's drafts
- Each ad: approve as drawn | swap in an alternate | rewrite a line

SPEC: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\art\ads\ad-spec.md
It covers the caption system in shares of the width, the crop box of every frame, the source of every word, the run windows, the rotation, the export steps and the open questions.

PRINCIPLES CHECK:
- 1 World first: PASS — every ad is a world frame (stage, podium, field, bed) with no HUD, menu or panel; only world-space signs, badges and plates show.
- 2 Show, don't tell: RISK — the pictures carry ads 2-5 (podium and confetti, three looks, a glowing face, a giant that dwarfs Rosie). In ad 1, the captions and the enlarged card do the work because the growers' neutral faces carry little.
- 3 Every action answers back: RISK — the payoffs shown are real (confetti and the host's cheer, +760 LBS, medal confetti). No frame shows the tend's water splash on a giant (report 155 #20).
- 4 One clear goal: PASS — one idea per ad, and each second line names one thing: beat Mabel, a weigh-off every 10 minutes, a Golden look, Lantern Nights from Mon 26 Oct, one free giant all autumn.
- 5 The fair is alive: RISK — no crowd at the weigh-off (#22); the lineup stands still; 4b and 5a show one grower each. The warmth comes from bunting, lanterns, balloon and windmill, not from many people.
- 6 Players' words: PASS — lbs, dates, "free" and "10 minutes" only; no seconds and no system names on any ad. Section 3 of the spec traces each line to Content.luau (MabelHello, BertTip3, IndexLooksNote, LoadLanternName/Lead, LoadOpeningLead).
- 7 Phone first: RISK — every line sits between 18% and 82% of the ad's width, clear of the logo. I checked this in the Browser pane at 376 px and 1000 px, light and dark, with no horizontal scroll and no console errors. At feed size (about 170 px) only the top line reads, and ad 1's card is a blob.
- 8 Calm, kind and honest: PASS — no price, Robux, pass, countdown or pressure words; dates only. Lantern Night is called golden hour on the board and no caption says dark. Ad 3's line no longer suggests every pumpkin changes, and no odds appear. Ad 4 runs until Sun 1 Nov and ad 5 until tends close on Sat 28 Nov. Nothing looks like gambling.
- 9 Test hooks never shape the UI: PASS — no test hook, Dev attribute or player name appears in any frame. Every staged item is named under its mock-up.

HANDOFF:
- none (board). Files and what each mock-up uses:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\art\ads\board\index.html <- the page:
  - title "Pumpkin Ad Mockups"; ASCII only, with no doctype, head or body tags (the Artifact skeleton adds them);
  - colours as :root tokens, with both dark blocks; body background set;
  - Google Fonts only, and one small inline script for the frame and line toggles.
  - Publish it with the 16 files under img/ as supporting files at img/<name>.
- art\ads\board\img\ <- 16 files, 1.3 MB in total:
  - 14 frames at 1280 x 720, JPEG q85, 64-114 KB each: ad1-1a, ad1-1b, ad1-1e, ad2-2a, ad2-2c, ad3-3b, ad3-3d, ad3-3c, ad4-4b, ad4-4f, ad4-4d, ad5-5a, ad5-5d, ad5-5c;
  - logo.png: Aiden's icon with its white outside cut away, 288 px;
  - reference-gemini.jpg: 560 px.
- Ad 1 <- img/ad1-1a.jpg (box 322,1 1956x1100) : MEET THE GROWERS 6.2% W / CAN YOU BEAT MABEL? 4.6% W, plus Mabel's card at 34% W | alternates 1b, 1e | logo top left
- Ad 2 <- img/ad2-2a.jpg (box 254,1 2048x1152) : WHO'S THE CHAMP? 5.8% W at 2.4% H / A WEIGH-OFF EVERY 10 MINUTES 4.4% W | alternate 2c
- Ad 3 <- img/ad3-3b.jpg (box 330,60 1800x1012) : GROW IT. WEIGH IT. 6.2% W / WILL YOURS COME OUT GOLDEN? 4.4% W | alternates 3d, 3c
- Ad 4 <- img/ad4-4b.jpg (box 120,1 2048x1152) : LANTERN NIGHTS 7.8% W / FROM MON 26 OCT 5.6% W, or PICK A FACE FOR YOUR GIANT 4.6% W | alternates 4f, 4d
- Ad 5 <- img/ad5-5a.jpg (box 380,1 2048x1152) : ONE FREE GIANT 6.8% W / TEND IT ALL AUTUMN 5.6% W | alternates 5d, 5c (box 150,1 2048x1152)
- Ad 6 <- no image : labelled slot only, no invented art
- art\ads\tools\make-board-crops.py and make-board-logo-ref.py <- the scripts that made img/. They hold every crop box for the 1920 x 1080 export, which must re-cut from the 2556 x 1153 sources and never upscale the web copies.

ISSUES:
#1 [LOW]: Ad 1 is the weakest ad of the set
Location: art/ads/board/index.html #ad1 (frame 1a; report 155 frames 1a-1e)
Expected: a character with an expressive face talking to the viewer (what Aiden liked in the Gemini board)   Actual: three small, still, neutral-faced growers; Mabel's line needs an enlarged card to read
Impact: a viewer scrolling past sees three small figures, so the hook rests on the captions
Fix: Game Master — when Aiden says go on his cast refresh pick (storybook farmers + Marmalade), the world-builder re-shoots 1a. Until then, run ad 1 last in the rotation and drop it if its click-through trails.

#2 [LOW]: At feed size only the top line reads
Location: board, "The set at a glance" (tiles about 170 px wide)
Expected: both lines readable in a phone feed (brief)   Actual: top lines render about 10-13 px tall, bottom lines about 7-9 px
Impact: the second line (the date, "10 minutes", "all autumn") may be lost in a small tile
Fix: experience-designer — nothing now, since the top lines are already 14-18 characters. If the ad test's click-through is under 1%, test variants with only a top line that carries the key word.

#3 [LOW]: No crowd and no stem rosette in the weigh-off frames (already report 155 #22)
Location: reports/v2/155-ad-captures/2a-2d
Expected: the brief's "the crowd cheering, rosettes"   Actual: podium, confetti, host only
Impact: ad 2 shows the moment but a thin fair
Fix: world-builder — the second take per world/d41-155 (crowd pose, 260-frame cap) when a Studio window is free

#4 [LOW]: No water splash on a Gold giant (already report 155 #20)
Location: GrowerBeds.luau line 377, Season.luau lines 520/540 (the burst sits at the giant's foot)
Expected: the brief's "being tended (the water splash)"   Actual: only the leaf burst, the +LBS label and confetti show
Impact: ad 5 cannot show the tend itself
Fix: luau-scripter (Game Master's call) moves the burst to the near rim or the top; then the world-builder re-takes ad 5

#5 [LOW]: The host's winners line is hidden by her badge (already report 155 #19)
Location: FairLife.luau speak/styleBubbles; frame 2d
Expected: a readable host line for a "character speaking" variant of ad 2   Actual: the badge covers the middle of the bubble
Impact: ad 2 can't show the host speaking
Fix: luau-scripter per #19, then a world-builder re-take

WAITING ON AIDEN:
- spending: approve or change the five creatives and the four choices on this board before the launch ad test (gp-d4-ads on HQ). Nothing is spent, uploaded or public.

READY FOR REVIEW
