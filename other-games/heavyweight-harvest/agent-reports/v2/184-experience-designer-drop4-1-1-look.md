=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 4.1.1 "the top row yields" (buglist #89), experience-designer, Mode look (report 184)
Studio: c434c83a-6f50-40f8-93a5-aefc0a7f4dea (place "Giant Pumpkin Weigh-Off", placeId 94361761899405), not opened in this pass
Report path: T-Interactive/games/giant-pumpkin/reports/v2/184-experience-designer-drop4-1-1-look.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md
Mode: look

SUMMARY: The yield does what Aiden picked, and nothing needs changing for 4.1.1.
- In all five phone frames, every line reads whole and the card's tail and the speaker's name tag show.
- The faint pieces still read as present: the purse's "2,000" stays legible, and the goal chip keeps its shape with faint words.
- My calls: keep Opacity 0.2, BubbleMaxWidthPx 330 and BubbleWrapPx 258.
- What a player still misses is mostly the crowd: overlapping name tags at the trolleys, and the Say hello button covering the person it greets. Both are for a later drop, not this one.

SPEC: none

FRAMES: (each 844x390, judged before reading any numbers, against the live v570 frame of the same moment)
- 1 case1-arrival-plus3s (live: 03):
  - The host's whole "Welcome to the fair! This patch is yours." reads under a faint goal chip; live showed only "...tch is yours.".
  - Next step is clear: the seed bag glows with a red "1".
  - The goal is still there, but only as a ghost ("WEIGH YOUR FIRST PUMPKIN").
  - Rewarding: you are greeted and given a patch.
  - Hurts: the goal's words read only faintly while she talks (#3).
- 2 case2-call (live: 07):
  - The host's two-line call reads whole over a faint purse (whose "2,000" is still legible) and chip; live showed only "...for the next one.".
  - The gathering feels hosted.
  - Rosie's tag also appears at the left. That is harmless, and nothing hurts.
- 3 case3-rosie-card (live: 11):
  - "Morning! My giant's drinking well today." with its tail landing on "Rosie / Fair grower", so you know who spoke. Live hid the tail and the name.
  - Hurts: the Say hello button sits over Rosie (#2), and the faint chip's "PUMPKIN" crosses her name faintly (#4).
- 4 case3-fern-card (live: 06):
  - "Shh, my pumpkins are napping. Hello!" reads, and the tail touches Fern's tag.
  - But four tags (Mabel, Theo, Fern, and the host's behind them) overlap in one heap (#1), and the purse's ghost "2,000" crosses "Mabel".
- 5 case4-fern-badge (live: 05, 13):
  - With Say hello offered for Fern, the row fades and the tags appear; live hid them all under the HUD.
  - "Fern" reads, but "Fair" of "Fair grower" sits under Theo's tag (#1).
- Record frames (not evidence):
  - The +0.5 s frame shows the chip faint about half a second before the engine's bubble finishes fading in. It reads as making room, so no change.
  - The collapsed-camera frame is a test-setup artifact.

CALLS:
- Opacity: keep 0.2.
  - At 0.2 no faint piece crosses a line's words; they overlap only padding, corners and tails.
  - Names under the faint chip stay legible at phone size.
  - The purse and the goal still read as there.
  - 0.15 would only thin the light haze over the wooden name tags, and would make the coin count hard to find during a 15-s host line.
  - 0.25 would push the ghost words toward competing with names in a crowd (frames 4 and 5).
- BubbleMaxWidthPx 330: keep.
  - HostCall drew exactly 330 px wide (x 338-668), so 330 is the widest bubble seen. Lowering it would cut the widest bubble.
  - Nothing yet justifies raising it (#5).
- BubbleWrapPx 258: keep.
  - HostWelcome drew one 30-px line inside a 61-px estimate, whose top is about 29-31 px higher than the drawn bubble's.
  - So the row may fade slightly early when her bubble sits just below it, never late.
  - Tightening it to 314 would match the device view's drawing, but it could miss a whole line for HostWelcome and HostWelcomeBack on a screen that draws 20-px text in a narrower column. The frames cannot rule that out.
- MarginPx 6 and HoldSeconds 0.6: keep.
  - The camera-turn test cleared the fade once, with no flicker.
  - In case 2 the purse faded for a real 22 x 21 px corner overlap, which is right during the call.

PUNCH LIST:
- #1 [MEDIUM]: In a group, name tags overlap each other, so the speaker's or the Say hello target's name is partly covered
  Location: case3-fern-card.png and case4-fern-badge.png (the trolley group: Mabel, Theo, Fern, and the host's tag behind them)
  Expected: the person speaking, or offered Say hello, shows their whole tag under the tail. Actual: Theo's tag is drawn over the left of Fern's ("Fair" hidden), and four tags plus two faint HUD ghosts share about 300 x 60 px.
  Impact: in a crowd, "who said that?" is answered only by a careful look. This is not a 4.1.1 regression: the yield is what made these tags visible at all.
  Fix: experience-designer + luau-scripter in a later drop — while a person speaks or is the Say hello target, other tags whose drawn rect overlaps theirs step aside (Enabled false, as FairLife's badgeAside does for the host). They come back 0.6 s after the line or the offer ends.
- #2 [LOW]: The Say hello button still covers the person it greets
  Location: case3-rosie-card.png (Rosie hidden behind "SAY HELLO"); the trolley group in frames 4 and 5 (ActionBubble.place)
  Expected: the button beside the person. Actual: it sits over Rosie's body and the avatar.
  Impact: the player greets someone they cannot see. Fresh eyes flagged it in 05 and 11; it is outside 4.1.1 (handoff 179 section 0).
  Fix: luau-scripter + experience-designer in a later drop — offset the Talk bubble past the rig's shoulder, with its tail toward the head.
- #3 [LOW]: At the arrival, the first goal reads only as a ghost while the welcome bubble overlaps it
  Location: case1-arrival-plus3s.png, HudGui.GoalChip; up to 15.5 s (182b: back at 16.15-16.50 s)
  Expected and actual: as designed ("comes back when the line ends").
  Impact: a new player standing still sees "WEIGH YOUR FIRST PUMPKIN" only faintly for up to 15 s. The bag's glow and "1", and the host herself, carry the next step.
  Fix: none now. experience-designer watches the next fresh-eyes read; if needed, the lever is a per-line cap.
- #4 [LOW]: The faint chip's ghost words and icon cross name tags
  Location: case3-rosie-card.png ("PUMPKIN" over "Rosie"), case3-fern-card.png ("2,000" over "Mabel", the chip's left end over Fern's tag)
  Expected: clean names. Actual: a light haze and ghost letters; the names still read at phone size.
  Impact: a little visual noise; no word lost.
  Fix: none (Opacity stays 0.2, see CALLS).
- #5 [LOW]: The bubble estimate has not been checked at desktop size
  Location: Balance.RowYield.BubbleMaxWidthPx 330; only phone-size frames were measured
  Expected: every drawn bubble inside its estimate at 1920x1080 too. Actual: unmeasured. On desktop the engine may draw full 20-px text, possibly wider than 330.
  Impact: at worst a few pixels of a long host line at a piece's edge. On desktop, bubbles rarely reach the top row (row band y 77-144).
  Fix: roblox-playtester — one desktop frame of HostCall with RowYieldRects in the next routine pass; raise 330 only if a drawn bubble pokes out of its estimate.

STILL MISSED: (what a player still would not see or know)
- In a crowd, whose line it is, and the full name of the person they are about to greet (#1).
- The person behind the Say hello button (#2).
- The names of people who are neither speaking nor offered Say hello. They stay under the row by design, and show only when the row is already faint for someone else, as Mabel's and Theo's do in frame 5.
- The first goal's words during the 15-s welcome (#3).
- Anything under Roblox's own top-corner buttons (frame 09's card corner), which the game cannot move.

PRINCIPLES CHECK:
- 1 World first: PASS — the fair's people now speak and are named in the world on a phone; no panel added.
- 2 Show, don't tell: PASS — the tail and tag show who speaks (Rosie, frame 3); in a crowd the tags overlap (#1).
- 3 Every action answers back: PASS — the purse goes full for its coin gain (182b negative b), a faint chip still presses (negative e), and the fade has one calm motion each way.
- 4 One clear goal: RISK — the goal chip is a ghost for up to 15.5 s under the arrival welcome (#3); the bag's glow carries the next step. Aiden accepted this.
- 5 The fair is alive: PASS — whole lines from the host, Rosie and Fern; tags appear for Rosie, Bert, Mabel, Theo and Fern.
- 6 Players' words: PASS — no new copy.
- 7 Phone first: PASS — five 844x390 frames in the unmodified tools/device-view-v2.luau; nothing moves; the touch zones are clear.
- 8 Calm, kind and honest: PASS — one soft fade each way, a single clear on a camera turn, silent; the satchel keeps the row solid.
- 9 Test hooks never shape the UI: PASS — the RowYield attributes leave no trace on screen.

HANDOFF:
- none (look)
- Erratum appended at the end of T-Interactive/games/giant-pumpkin/reports/v2/179-experience-handoff-drop4-1-1.md (2026-10-18; decision 56, report 182 #1). The earlier text is unchanged.
  - It says AbsolutePosition already shares WorldToScreenPoint's space for every ScreenGui, IgnoreGuiInset ones included.
  - It withdraws section 3.0's subtraction rule and section 6's "58 px too low" claim.
  - It records that guiRect (180b) subtracts nothing, and that players were never affected.

ISSUES:
- None (every finding is in the punch list)

WAITING ON AIDEN:
- None

READY FOR REVIEW
