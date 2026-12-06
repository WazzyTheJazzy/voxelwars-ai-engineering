<!-- Drop 2 direction board (2026-10-12). experience-designer, Mode board; filed verbatim by the Game Master (subagents in
     this run cannot write report files). GM checks: the page (art/board-drop2/index.html, 529 KB) has one inline script
     (the touch-zone toggle), Google Fonts only, no data URIs, no secrets; its visible text was read in full; all 51
     referenced images exist (tools/board-drop2/refs.txt, CRLF). The spec (reports/v2/41) is 27 KB. -->
=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 2 (one-shot folder mode)
Studio: none (board)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/40-experience-designer-board.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2.md (Drop 1 as built and live; F, A5, A7, A2 read first) on T-Interactive/games/giant-pumpkin/architecture.md (v1 economy and data)
Mode: board

SUMMARY: Drop 2 shown as a player meets it, in Drop 1's fixed look (1A painted, 2A bubble, 3B satchel, 4B blend). Same in both directions:
- A round runs about every 10 minutes and your heaviest weigh-in enters by itself. Five lanterns over a new podium count the round down without numbers.
- About a minute before the end, the host rings a bell: "Weigh-off soon! Weigh your best, or grow it for the next one."
- The podium holds the round's live top three. Your weigh-in and your ripe pumpkin's tag show your place, which makes "harvest now or keep growing?" a two-sided choice.
- An 8 s ceremony gives numbered rosettes to 1st, 2nd and 3rd and thank-you coins to everyone else who entered. Nobody's camera is ever forced.

Four real choices are offered: A "Under the Lanterns" (lean) and B "Front Row".

BOARD:
- File: T-Interactive/games/giant-pumpkin/art/board-drop2/index.html (C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\art\board-drop2\index.html)
- Size and counts: 517 KB of HTML. 30 frames (28 phone at 844x390, 2 desktop at 1920x1080) plus 9 live captures. Directions A and B.
- Page contract: `<title>` "Weigh-Off Contest Board", no skeleton tags, dark-mode tokens (Drop 1 board CSS), Google Fonts only, one small inline script.
- QA: rendered in headless Chrome at a true 390 px (through an iframe) with no horizontal overflow, at 1200 px, in dark mode, and every frame at 1:1.
- Generator: tools/board-drop2/d2_page.py (`python -B d2_page.py`, needs Pillow). It rebuilds the page, the stand-ins and the WebP copies. It is a copy of tools/board/ plus new d2_* modules; tools/board/ is unchanged.
- Publish the folder: index.html plus these 52 files (list also in tools/board-drop2/refs.txt). About 505 KB of images; the largest is 34 KB.
  - img/s/128/blend/: patch_frosted, patch_golden, patch_moonlit, sugarpie_frosted, sugarpie_golden, sugarpie_moonlit (.webp)
  - img/s/128/items/: Basket, Coin, GiftBox, IndexBook, Rosette_Blue, Rosette_Gold, Rosette_Green, Rosette_Purple, Rosette_Red, Rosette_White, SeedBag, WateringCan_Tin (.webp)
  - img/s/128/pure/: atlantic_plain, cinderella_plain, jarrahdale_plain, lumina_plain, patch_jack, patch_plain, sugarpie_jack, sugarpie_plain (.webp)
  - img/s/256/items/: Rosette_Red, Rosette_White (.webp)
  - img/s/256/pure/: atlantic_plain, cinderella_plain, jarrahdale_plain, lumina_plain, patch_plain, peanut_plain, sugarpie_plain (.webp)
  - img/standin/: Contest_1st_128, Contest_1st_256, Contest_2nd_128, Contest_2nd_256, Contest_3rd_128, Contest_3rd_256, Entry_128, Entry_256 (.webp)
  - img/today/: 03-watered, 05-first-ribbon, 06-after-weigh, 08-stall, 10-replant-gift, 12-index, 14-fair, 17-green-ribbon, 21-next-goal (.webp, from reports/v2/review3)
- Top of the page:
  - What you're choosing: the four choices side by side, how to answer ("A, but 3B"), the lean, and what is decided for both.
  - The weigh-off in one minute: the rules in players' words; a round-rhythm diagram (lanterns, carts at 2:30 and 7:30, bell at 9:00, weigh-off at 10:00); a "harvest now or keep growing?" worked example.
  - What the contest builds on: today's captures 17, 14 and 21.
- A1 Your patch, mid-round (wide): chip "Next ribbon: 500 lbs". The ripe 412 lb Lumina's tag shows [Red] Ripe [3]. The bubble shows Water "+31 lbs" and Weigh.
- A2 The stage between weigh-offs: podium with MapleMia's 2,310 lb Atlantic on 1st, and fair growers Mabel (900) and Theo (350) on straw-yellow plates. 3 of 5 lanterns lit; the host is on the stage.
- A gate: "SunnyGrower's Patch" with a rope rail under the sign: Red ribbon, 1st ×1, 2nd ×4, 3rd ×6.
- A ceremony at the stage, six timed frames:
  - -60 s: the host at the podium with the bell swinging.
  - 0.0 s: the lanterns pulse and the display reads THE WEIGH-OFF!.
  - 0.4-0.9 s: 3rd and 2nd hop and take their rosettes.
  - 1.4 s: 1st hops, confetti, and the host reads all three names.
  - 2.4 s, at the stage: "3rd place! +82 coins"; coins fly to the purse and the rosette into the bag.
  - 2.4 s, at another patch: a non-placer's "Thanks for entering! +12 coins" with a mini podium; the camera stays.
- A desktop: the ceremony at 1920x1080 with plates at world scale.
- B1 Your patch, mid-round: a round marker beside the chip (bell plus 3 of 5 lanterns). The tag shows a 2 (players only).
- B ceremony on your screen, six timed frames:
  - -60 s: the marker's last lantern lights and your 2 glows; "you hear the bell" note.
  - 0.0 s: the card drops in.
  - 0.4-0.9 s: pip_the_kid 3rd, you 2nd.
  - 1.4 s: MapleMia 1st, and the host's line in the card.
  - 2.4 s: your row "2nd place! +137 coins".
  - 4.5 s: the card tucks into the marker, which starts the next round.
- B Prize Wall: rows for MapleMia, SunnyGrower (outlined) and pip_the_kid, with rosette counts, beside a Records Board.
- B desktop: the card at 1920x1080.
- Choice 4 up close:
  - 4A, solo with the fair's growers: Mabel 900 on 1st, you 412 on 2nd, Theo 350 on 3rd.
  - 4B, solo with players only: you alone on 1st, two "Your giant could be here" plates, and "Just one grower this round: SunnyGrower, 1st place!".
- Same in both:
  - Your weigh-in at 2.0 s: a place tag "3rd so far" drops from the display.
  - 2.4-3.0 s: your pumpkin hops onto its podium step and Theo's hops off.
  - The quick-weigh stamp with a place medal.
  - Result pieces: A's cards (placed, thanks) and B's rows.
  - A new player's first weigh-off: the "Your first weigh-off!" card, the empty plot's button now "Seed stall", and stories for brand-new and mid-round joiners.
  - Goal chip strip: the best-so-far ghost and flag, the done line, and B's chip with the marker.
  - The satchel's new fifth tab, Ribbons: ladder, rosettes ×N, entries, your heaviest.
  - New-art grid with stand-ins labelled.
  - Sound and motion table, 10 rows.
- Small fixes folded in, today's capture next to the Drop 2 mock:
  - #19: stall "Fresh seeds coming", seed packets with "5 left", Water "+12 lbs", the free-patch sign, the Index line plus "Fill row: +100 coins", "Find seeds" becomes "Seed stall".
  - #20: the replant bar keeps a best-so-far ghost and flag.
  - #22: the host's line starts at 1.4 s and the bubble is larger and opaque.

DIRECTIONS:
- A "Under the Lanterns": The weigh-off is a place you walk to. Lanterns count the round, a bell calls it, the podium crowns it, and rosettes hang on your gate. The fair's three growers make quiet servers a real contest. Trade-off:
  - Players busy at their patch miss the show; entrants get a small result card.
  - Newcomers discover the contest by entering or walking past.
  - Fair growers can take podium places from real players in busy servers, and stop being a challenge for big growers.
  - The gate only shows off to people who walk past it.
- B "Front Row": The weigh-off comes to you: a round marker on the HUD, a short card on every screen, and a Prize Wall at the fair. Players only. Trade-off:
  - A card covers every screen for about 4 s every ten minutes.
  - The marker is a fourth always-on HUD element.
  - A solo round gives 1st for any harvest, so there's no reason to grow bigger alone.
  - The wall looks sparse when the server is quiet.
  - On 16:9 phones no gap between the touch zones fits the card.

CHOICES FOR AIDEN:
- How is the weigh-off shown?: A at the stage, in the world; entrants elsewhere get a small result card | B a short card on every screen, plus the podium
- Where are rosettes shown off?: A on your patch gate, under your name | B on a Prize Wall beside the Records Board
- How present is the contest between ceremonies?: A quiet (podium lanterns and the bell) | B a round marker beside the goal chip
- Who weighs in besides you?: A the fair's three growers with fixed pumpkins (about 120 / 350 / 900 lbs) | B players only (a solo round crowns its only grower)
- Lean: all four A. Also asked (spec section 19):
  - 4A fair growers' names and weights (placeholders: Fern, Theo, Mabel).
  - The contest colours: pumpkin orange, teal and rose for 1st, 2nd and 3rd.
  - The free-patch sign: "Waiting for a grower" / "the next player to join gets it".

SPEC: T-Interactive/games/giant-pumpkin/reports/v2/41-experience-spec-drop2.md (C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\reports\v2\41-experience-spec-drop2.md). It holds:
- the round rhythm and lantern schedule;
- the weigh-in additions (place tag at 2.0 s, podium hop 2.4-3.0 s, 3.4 s return when placing, a quiet first weigh-in);
- the tag place mark;
- the ceremony timeline T-60 to T+7, with A's and B's presentation rules (moment lock, panels, 60-stud skip, 16:9 behaviour);
- host line templates, rewards (placeholders), quiet-server rules, joiners, and the A5 interplay;
- the Ribbons tab, gate rail and Prize Wall;
- sound keys (2 new: WeighOffBell, WeighOffFanfare; the rest reuse Drop 1), effects and motion tokens;
- the new art with exact colours, the #19/#20/#22 fixes with copy, data needs in player terms, performance, kid safety, and open questions.

PRINCIPLES CHECK:
- 1 World first: PASS — Standings are the podium itself, the round is five lanterns on its beam, and the call is a bell and the host stepping over. The ceremony plays in the world and A's rosettes hang on your gate. The only panel change is a fifth satchel tab, for a real list. B's everyone-card and HUD marker are listed as B's cost.
- 2 Show, don't tell: PASS — Crop portraits stand on the podium and appear in every card, rosettes carry their number, and place medals sit on tags and stamps. Lanterns replace a clock. #19 swaps unexplained squares for seed packets and shows the Water gain as a number.
- 3 Every action answers back: PASS — The kit covers each lantern lighting, the call, the fanfare, each hop, your place, a thank-you, the place tag, the gate rail and the card. Coins count up in the purse and rosettes fly into the bag.
- 4 One clear goal: PASS — The contest never takes the goal chip and writes no done line, so the 60 s hold and one-goal rule (A5) stand. The best-so-far ghost and flag fix the replant drop (#20). B's marker is a status, not a second goal.
- 5 The fair is alive: PASS — The podium is always populated (A: by the fair's growers), the host moves to the podium for the call, fairgoers cheer, claps play, and the bell is heard across the fair. The display reads THE WEIGH-OFF! during the ceremony.
- 6 Players' words: PASS — Player copy uses lbs, coins, "3rd so far", "Weigh-off soon!", "Fresh seeds coming", "5 left" and "Fill row: +100 coins". No seconds, percentages, slots, round numbers or shares; place coins appear as amounts only.
- 7 Phone first: RISK — A is clean: the result card uses the ribbon banner's slot, plates are world text, and the satchel's five tabs fit at 14 px. B's card fits between the touch zones at 844x390 only with about 10 px of overlap, and it can't fit on 16:9 phones (issue #3).
- 8 Calm, kind and honest: PASS — No entry fee, no bets, no countdown numbers and nothing ticks. Nothing contest-related sits near a Robux price. Places are by weight only and the ceremony reveals nothing. Solo copy is honest, fair growers' weights are fixed and shown, and DisplayNames appear only in fixed templates. No questionnaire answer changes.
- 9 Test hooks never shape the UI: PASS — No visible text is a hook. The spec asks for round, standings, entry and counts as published state, plus per-slot water gain. Build mode gives stable Names after the pick.

HANDOFF:
- none (board)

ISSUES:
- #1 [MEDIUM]: The podium spot suggested in architecture-v2 F would block the weigh-in shot
  Location: architecture-v2.md F ("the plaza strip between the stage steps and the spawn pad stays clear of fairgoers for the podium"). The stage steps are at z 9..11, the spawn pad at (0, 0), and WeighCameraMark is in front of the stage.
  Expected: the podium inside the weigh-in camera's view without covering the scale   Actual: a podium there stands between WeighCameraMark and ScalePlatform
  Impact: every weigh-in, the title moment, would frame a podium in front of the scale
  Fix: architect + world-builder — place the podium on the plaza beside the stage, Records Board side (screen-left in the weigh-in shot), facing the plaza and clear of walk lines. Prove it with an 844x390 weigh-in capture of a 12-stud pumpkin that shows the scale and display unobstructed.
- #2 [MEDIUM]: Players-only rounds (4B) reward any harvest with 1st when alone
  Location: board choice 4B; spec section 8
  Expected: the contest makes "harvest now or keep growing?" more interesting (brief, Drop 2 design limits)   Actual: alone, any weigh-in wins 1st, so the best play is to weigh small pumpkins every round
  Impact: in quiet servers, the common case today, rosettes mean little and the contest pushes against growing big
  Fix: Aiden — pick 4A. If 4B, architect — add a "places need a rival" rule, or accept it and say so.
- #3 [LOW]: B's weigh-off card has no safe gap on phones
  Location: board B ceremony frames; spec 6.3
  Expected: nothing important under the move or jump zones   Actual: at 844x390 the gap below y 210 is about 326 px against a 336 px card; at 667x375 it is about 227 px
  Impact: the card overlaps a touch zone on 16:9 phones
  Fix: experience-designer (build) + luau-scripter, only if B is picked — keep the card non-interactive, route the tuck tap outside the zones, and size it to the gap where it fits.
- #4 [LOW]: The satchel needs a fifth tab
  Location: SatchelGui.Satchel.Tabs (as built: four tabs with about 15 px labels and 28 px icons)
  Expected: five tabs with 44 px targets at 844x390   Actual: the current tab size fits four
  Impact: "Ribbons" would collide with the close button
  Fix: experience-designer (build) — re-lay the tab row with 14 px labels and 24 px icons (the board's Ribbons-tab frame shows the fit), then re-run the mobile check.
- #5 [LOW]: Long DisplayNames on podium plates, cards and the mini podium
  Location: podium plates, B card columns, A mini podium
  Expected: text 14 px or larger and readable   Actual: names near 20 characters don't fit a step at 14 px
  Impact: long names clip
  Fix: experience-designer (build) — fixed 14 px with an ellipsis, never scaled below 14. The host's line carries the full names.
- #6 [LOW]: The Water button's "+N lbs" (#19) needs a server number
  Location: ActionGui.Bubble.Buttons.WaterButton; slot attributes
  Expected: the projected gain of the next watering   Actual: no attribute holds it
  Impact: the fix can't show a true number without it
  Fix: architect + luau-scripter — add a per-slot replicated attribute, not saved, written on change.
- #7 [LOW]: Two "top three" displays near each other
  Location: plaza: the Records Board (all-time) and the podium (this round), both on the east side if #1's fix is used
  Expected: each reads at a glance   Actual: both show three names and weights
  Impact: a newcomer may mix them up
  Fix: world-builder — keep the podium's "THE WEIGH-OFF" board and place colours, keep the Records Board's red "Fair Records" header, and leave clear space between the two.

WAITING ON AIDEN:
- None

READY FOR REVIEW
