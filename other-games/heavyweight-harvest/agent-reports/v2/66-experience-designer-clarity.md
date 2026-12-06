=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 2, the contest clarity pass after fresh eyes failed (experience-designer, Mode build)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/66-experience-designer-clarity.md (returned here only; the Game Master files it)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (A2, A3, A6, A12, C4; GM decisions 13-15, 20-21, 25, 30)
Mode: build
Pick (unchanged, from "Aiden's pick (2026-10-12)" via decision 30): "1A at the stage, 2A rosettes on the patch gate, 3B a marker on the HUD, 4A fair growers too"

SUMMARY: The contest now explains itself in four steps, in order:
- The first weigh-in: the host says the player is in the weigh-off contest.
- The first result card: it states the rule, then the player's standing, and names the growers.
- The marker: the card flies into it, and a hanging tag says what it counts.
Most of the fix is copy. There is one new small GUI element (the marker's caption) and a longer, two-beat First card. Nothing changes in the first minute, there is no new remote or server row, and no rank below 3 is needed. Nothing moves until luau-scripter wires the handoff below.

DESIGN (one paragraph per problem):

05, the first weigh-in reads as a solo weigh-in.
- I picked the host's line, not the entry tag. Reasons:
  - The judge read the bubble in 05 and quoted it. Nobody saw a tag (15 was taken at about 1.85 s, before the 2.0 s tag).
  - The line lands alone at 1.4 s. The tag would land at 2.0 s together with the "First ribbon!" banner, the pinned ribbon and confetti, as the third new thing in one beat.
  - The line can say "contest". "In the weigh-off" doesn't say what a weigh-off is.
  - A person says it (principle 4): the same host who calls the weigh-off and reads its winners.
  - The bubble sits in the same shot as the podium's "THE WEIGH-OFF" board at the left, so her word matches the sign the judge read.
  - Dropping "{b} pounds" also removes the mismatch the judge saw in 05 (she said 70 while the board read 56; buglist #36).
- The tag keeps its meaning (a place or an entry, from the second weigh-in on), and the marker caption reuses its words.
- Before: "Your first pumpkin! 70 pounds!"
- After: "Your first pumpkin! You're in the weigh-off contest!" (two bubble lines at TextSize 20, like HostCall).

13, the first result card reports a contest the player didn't know about.
- The card stays in the ribbon banner's slot, and its one detail line stays one line. The First form gets a longer hold (decision 30's second option) with two beats: the title and the detail turn once.
- Why not a second line: the card can't grow.
  - Down: its bottom with shadow is at y 162.5 at 844x390 against the thumbstick zone at 167.6 (156.4 vs 162.6 at 667x375). Another 15 px line would enter the zone.
  - Up: the card's top is 5 px under the HUD row.
- Why not text on the mini podium: its three 83 px columns (80.2 at 667x375) have no free row, and "Mabel · grower" is already 80 px at 14 px.
- Beat 1 (the rule), 4 s:
  - Before: "Your first weigh-off!" / "Thanks for entering · +10 coins"
  - After: "Your first weigh-off!" / "Top 3 win rosettes every 10 minutes"
  - The coin and entry-ribbon flights run here exactly as today. The purse shows "+10".
- Beat 2 (where they stood, kindly), 4 s, after a pop with the PlaceTag sound:
  - "Thanks for entering!" / "+10 coins · the fair's growers took top 3" when all three snapshot places are growers (the usual quiet-server first weigh-off);
  - otherwise "Thanks for entering!" / "+10 coins · not top 3 this time".
- Neither line needs a rank below 3. Both come from row 28 and Podium.snapshot().
- On the First card the mini podium shows at any distance, not only beyond 60 studs: the phone can't read the plates (decision 13), and the top three's portraits and lbs are the rule made visible (Fern 120 beside "Top 3").
- A first weigh-off that placed keeps the Placed beat 1 ("3rd place!" / "+25 coins · 126 lbs Patch Pumpkin"), then turns its detail to the rule. A winner's celebration shouldn't wait 4 s behind a rule.
- A full weigh-in or a panel that interrupts the First card before beat 2 has had half its time sends it into the marker as today (decision 20). It then comes back for beat 2 when the lock frees or the panel closes. That keeps decision 25's "never lost", and also covers buglist #34 (the gift pop-up shortening it).

14 and 16, the marker has no label.
- The one new element is HudGui.RoundMarker.Caption: a paper tag hanging on a short cord under the pill, in the PlaceTag's kit and words.
- It shows only to contest newcomers (kept ContestEntered below 3), for 4 s each time:
  - when a result card leaves into the marker, and at a join where the marker appears: "Next weigh-off";
  - at the call (lantern 5): "Weigh-off soon!";
  - when the marker's place changes: "3rd so far" with the medal, or "In the weigh-off" with the entry ribbon. These are the place tag's own words, so the pink 3 on the pill is named by the same words the scale display just used.
- Before: an unlabelled bell (it reads as a gourd) and five boxes.
- After: the same pill with "Next weigh-off" under it the first time, then "3rd so far" after a placing weigh-in.
- It is a child of the marker, so it hides on Treats, steps aside in a full weigh-in, and never affects the HUD row's layout.

Growers: no sign whether Mabel, Theo and Fern are players.
- Before: the card named nobody. The mini podium listed "Mabel 900 lbs / Theo 350 lbs / Fern 120 lbs" like player names, and only the unreadable plates had the sun hat.
- After: beat 2 says "the fair's growers took top 3" right beside the mini podium that lists them. That names them as the fair's own (not visitors) and states the player's standing without a rank. The mini podium now shows on every First card, so Fern's 120 lbs is the visible bar.
- Unchanged: the plates (straw face, sun hat), the FairGrowers names (Aiden's defaults) and HostWinners.
- Limit: in a mixed podium (a player in the top 3), the card says "not top 3 this time" and doesn't name the growers (issue #5).

CONTENT (exact strings; luau-scripter writes them; I wrote no Content rows):
- Messages.FirstWeighIn (row 23, index unchanged):
  - Before: "Your first pumpkin! {b} pounds!"
  - After: "Your first pumpkin! You're in the weigh-off contest!"
  - The server still sends b; the text ignores it, and ClientState.fill passes a text with no placeholder.
- Copy.CardFirstDetail (changed):
  - Before: "Thanks for entering · +{coins} coins"
  - After: "+{coins} coins · not top 3 this time"
- Copy.CardFirstRule (new): "Top 3 win rosettes every 10 minutes"
- Copy.CardFirstGrowers (new): "+{coins} coins · the fair's growers took top 3"
- Copy.MarkerCaptionNext (new): "Next weigh-off"
- Copy.MarkerCaptionCall (new): "Weigh-off soon!"
- Reused unchanged:
  - CardFirst "Your first weigh-off!" and CardThanks "Thanks for entering!" (beat 2's title);
  - CardPlaced and CardPlacedDetail;
  - Place1..3 with PlaceSoFar "{place} so far";
  - PlaceEntered "In the weigh-off".
- Attributes (new constants): CardBeat = "CardBeat", CaptionKind = "CaptionKind".
- Balance.Contest (new):
  - CardFirstBeatSeconds = 4 (each First beat);
  - MarkerCaptionSeconds = 4 (the caption's hold);
  - MarkerCaptionEntries = 3 (captions while the kept ContestEntered is below this).
- Counts: Copy goes from 93 to 97 rows. Messages stays 28 and Lines stays 10.
- Measured one line at 14 px or more:
  - Card, 844x390: titles 18.5-19.2 px; details 14.4-14.7 px, 166-224 px wide in a 234 px box.
  - Card, 667x375 and 812x375: titles 17.5-18.2 px; details 14.0 px, 161-213 px wide in a 225 px box. That includes the worst case "+12,345 coins · not top 3 this time".
  - 896x414 to 1920x1080: 15.6-17.2 px.
  - Caption: "In the weigh-off" is 119 px at 14 px in a 123.5 px label at 667x375.

SPEC: none (no separate spec this pass; design, content and handoff are inline)

BUILT:
- ScreenGuis: no new ScreenGui; edited HudGui (HUD, CoreUISafeInsets) only. Elements: 5 GuiObjects + 5 modifiers (10 instances). FX templates: 0. Templates edited: none.
- The new instance: StarterGui.HudGui.RoundMarker.Caption.
  - Caption (Frame): ships Visible false; attribute CaptionKind ""; Position {0.5,0,1,2}, AnchorPoint (0.5,0), Size {1.4,0,0.66,0} of the marker; ZIndex 6.
  - Children:
    - PopScale (UIScale);
    - Cord (Frame #4a2e1a, {0,2,0.26,0});
    - Shadow (Frame #4a2e1a at +2 px, UICorner 8);
    - Face (Frame #fbf3df, {1,0,0.74,0} at Y 0.26, UICorner 8, Stroke #6e4527 2 px);
    - Face.CaptionLabel (TextLabel, Luckiest Guy, ink #4a2e1a, TextScaled with UITextSizeConstraint 14-18, Text "", {1,-12,1,-6}).
- Every existing Name, scripted Visible, Text and Parent is untouched.
- Measured with device frames and the Hud's row rule. Face rects:
  - 844x390: x 568.0-722.0, y 123.6-148.0 (154 x 24.4). Text 16.2-18.0 px. 40 px left of the bag; clear of the chip, whose shadow ends at y 117.
  - 667x375: x 453.7-589.3, y 117.3-138.8 (135.5 x 21.5). Text 14.0-15.2 px. 12.9 px left of the bag (602.2).
  - Also clear at 844x390 with 47 px notch insets, 812x375 (44), 896x414 (48), 1024x768 and 1920x1080 (text 14.0-18.1 px).
  - Nothing sits in the 58 px band, the jump zone or the thumbstick zone.
- Mobile check: 844x390 issues 0, 1920x1080 issues 0 (667x375 0, plus 4 more screens), passes 1. Console clean: yes; the only lines are older, PlayerData's Memory line and Assistant lines.
- Verification:
  - ui/v2-d2-99-verify.luau, extended with 6 caption checks: checked 288 | missing 0 | wrong 0 | not empty 0 | dupes 0 | banners X 0.450/0.450 | static issues 0.
  - inspect_instance read back Caption and CaptionLabel.
  - No Dev* attribute is anywhere. No ZZ_ rig is left. Studio is in Edit with no play session taken, and nothing was saved or published.
- Files:
  - C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\ui\v2-d2-10-marker-caption.luau: the write chunk exactly as run, place-guarded, refuses to run twice.
  - C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\ui\v2-d2-99-verify.luau: 6 checks added; it now expects 288.
  - Captures in C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\reports\v2\66-clarity-captures\ (Edit previews of clones with sample content, not play captures):
    - 01: beat 1 and beat 2 with the mini podium, the "Next weigh-off" tag at 844x390 and "3rd so far" at 667x375;
    - 02: the tag at 2.5x.
- Rollback: destroy StarterGui.HudGui.RoundMarker.Caption and revert the verify edit.

PRINCIPLES CHECK:
- 1 World first: PASS — The podium, the host and the plates stay the contest's home. Step 1 is a person at the stage, beside the "THE WEIGH-OFF" board. The card keeps its slot, and the only new UI is a newcomer-only 4 s tag under the existing pill.
- 2 Show, don't tell: PASS — The First card's mini podium now shows at any distance, so the top three's portraits and lbs show what "Top 3" means. The card still flies into the marker, so the result becomes the pill. The tag's words match the place tag at the scale. The words confirm a rule a picture cannot carry. Open note: the bell picture reads as a gourd (#2).
- 3 Every action answers back: RISK — The turn pops with PlaceTag, the tag settles in and leaves, and the host line keeps its 1.4 s beat. None of it moves until step 5 wires it.
- 4 One clear goal: PASS — The goal chip is untouched. The captions are statuses ("Next weigh-off", "3rd so far"), never goals, for newcomers only, 4 s each.
- 5 The fair is alive: PASS — No life is removed. The host now speaks the entry, and the call has a visible "Weigh-off soon!" for newcomers alongside the bell.
- 6 Players' words: PASS — The copy says "contest", "top 3", "rosettes", "every 10 minutes", "+10 coins" and "so far". There are no seconds, no rank below 3, and no config words.
- 7 Phone first: PASS — Every new line is one line at 14 px or more at 844x390 and 667x375 (measured above). There is no new target, and the tag is clear of the bag, the chip, the band and both touch zones on 7 screens.
- 8 Calm, kind and honest: PASS —
  - "Thanks for entering!" and "not top 3 this time".
  - "Every 10 minutes" is a rule, never a ticking number, and the lanterns stay numberless.
  - The tag is a child of the marker, so it hides on Treats.
  - The First card still leaves when any panel opens, and comes back only after the panel closes, so nothing sits beside Robux.
- 9 Test hooks never shape the UI: PASS — CaptionKind on the Caption, CardBeat on the card, and the host model's existing LastLineKey ("FirstWeighIn"). No visible text is a hook.

HANDOFF:
- reports/v2/66-experience-designer-clarity.md (build; inline here, no separate file): 1 new element, 3 changed behaviours, 7 moments, 4 open questions
- Messages.FirstWeighIn line <- WeighIn.hostLine (first weigh-in, WeighIn.HostLineAtSeconds 1.4 s) : the host says "Your first pumpkin! You're in the weigh-off contest!" | motion bubble | sound none | fx none
- MomentGui.ContestCard (First form) <- rows 27 + 28 : beat 1 (the rule) for 4 s, a turn, then beat 2 (the standing) for 4 s; it comes back for beat 2 after an interruption | motion settle, pop at the turn, leave | sound Thanks or Prize at show, PlaceTag at the turn, Coins on landing | fx coin and ribbon or rosette flights (unchanged)
- MomentGui.ContestCard.MiniPodium <- Podium.snapshot() : on a First card at any distance; others beyond 60 studs as today | motion none | sound none | fx none
- HudGui.RoundMarker.Caption <- Hud (captionNext at a card's final leave and at the join reveal; renderPlace; the call in renderPips), while ContestEntered < Contest.MarkerCaptionEntries : a hanging tag for 4 s | motion settle in, leave | sound none | fx none

Wiring, by module and function:
1. Content and Balance: the rows and keys in CONTENT above.
2. WeighIn.hostLine:
   - No code change is required; the row's text changed.
   - Should: speak it through a new FairLife.hostTextNow(key, text). It calls speak() at once: no line-gap check and no head-clear wait, since the moment frames its own shot. A waiting priority line keeps its pending slot.
   - Today a host shout, or a pending HostCall, in the previous 6 s silently drops the line, and with it step 1 (#1).
3. ContestCard:
   - Result gains `resume: boolean`. Add state `_current: Result?`, `_beat` (0, 1 or 2) and `_beatAt` (os.clock() when beat 2 began).
   - dress(card, kind, result, beat):
     - First beat 1: CardFirst / CardFirstRule.
     - First beat 2: CardThanks / (allGrowers(result) ? CardFirstGrowers : CardFirstDetail), filled with {coins}.
     - Placed beat 1, or any non-first: as today.
     - Placed first, beat 2: CardPlaced / CardFirstRule.
     - Thanks: as today. Colours by form, as today.
   - allGrowers(result): Podium.snapshot() exists, its endsAt equals result.endsAt, it has 3 places, and every place has grower > 0.
   - miniPodium: `shown = (far or result.first) and snapshot ~= nil and snapshot.endsAt == result.endsAt`.
   - show(result):
     - Not first: unchanged (CardHoldSeconds).
     - First: beat 1, flights at Motion.SettleSeconds as today; turn(token) at SettleSeconds + CardFirstBeatSeconds (4.35 s); leave at SettleSeconds + 2 x CardFirstBeatSeconds (8.35 s).
     - Resume: slide in (settle, PopScale 0.94 to 1); dress beat 2 at once; Sfx PlaceTag; no flights; leave after SettleSeconds + CardFirstBeatSeconds; CardCount not incremented.
   - turn(token): skip if the token is stale or the card has left. Otherwise dress beat 2, Fx.bump(_cardPop, 1.06), Sfx.play("PlaceTag"), set the CardBeat hook to 2, and set `_beatAt = os.clock()`.
   - leave(token, early):
     - The Section.Moment and Section.Panel handlers pass early = true.
     - If early and `_current.first` and (`_beat < 2` or os.clock() - `_beatAt` < CardFirstBeatSeconds / 2), insert at the front of _queue a copy with resume = true, first = true and showAt = os.clock(). tryShow then shows it when the lock frees, or when the panel closes however long it stays open (decision 25's rule).
     - In the delayed end: Hud.revealMarker() as today. If no resume was queued, call Hud.captionNext(). Set CardBeat to 0.
   - drop(): add Hud.captionNext() after revealMarker().
4. Hud:
   - Init:
     - `_caption = ClientState.find(_marker, "Caption", "GuiObject")`, plus its PopScale and Face.CaptionLabel;
     - Visible false; CaptionKind "".
   - newcomer(): `ClientState.ribbons()` exists and `.entered < Tuning.MarkerCaptionEntries`.
   - showCaption(kind):
     - Return unless `_markerOn` and newcomer().
     - If the marker isn't visible (aside or Treats), keep one pending kind (the newest wins) and stop.
     - Text by kind:
       - "Next": MarkerCaptionNext;
       - "Call": MarkerCaptionCall, only while lanterns lit = 5;
       - "Place": from the current MarkerPlace. 1-3 gives PlaceSoFar with Place1..3 (hook "Place"); 4 gives PlaceEntered (hook "Entered"); 0 shows nothing.
     - Show: Position {0.5,0,1,-4} to {0.5,0,1,2} and PopScale 0.85 to 1, both "settle". Bump the token. After SettleSeconds + MarkerCaptionSeconds: PopScale to 0.85 ("leave"), then Visible false and CaptionKind "". A newer caption replaces the text with Fx.bump 1.06 and restarts the hold.
   - Triggers:
     - public Hud.captionNext(): fire "Next" Motion.PopSeconds after the call, so the marker's own pop finishes first;
     - onRibbons(): when the join turns the marker on, "Next" after its pop;
     - renderPlace(): on a change after the first draw to a place of 1 or more, "Place" after 1 s, so a full weigh-in for the same harvest can step aside first and the caption waits for its step back;
     - renderPips(): beside glowAtCall(), "Call".
   - syncMarker(): when the marker becomes visible with a pending kind, show it (after Motion.PopSeconds) and clear the pending kind.
5. FairLife.hudBottom and ActionBubble.hudRow (LOW, #3): count Caption.Face's bottom while both Caption.Visible and RoundMarker.Visible are true.
6. Not touched: Notify, Podium, Satchel, WeighQueue, the server, the remotes and data.

Timings, from the round boundary (row 26):
- card at 2.4 s;
- turn at 6.75 s;
- leave at 10.75 s;
- marker pop at 10.95 s;
- tag from about 11.1 s to about 15.5 s.

How to prove it in play (Studio, Memory profile, which is brand-new each session; DevContestRoundSeconds 90 set in Edit; never DevStoreTag d10; stop play and remove DevContestRoundSeconds after):
- (a) First weigh-in:
  - At about 1.5 s the host model's LastLineKey is "FirstWeighIn", and a capture shows the new bubble.
  - MomentGui.WeighIn LastPlaceTag stays 0.
  - HudGui.RoundMarker.Visible stays false.
- (b) The boundary:
  - CardKind "First", CardBeat 1 and MiniPodium.Visible true. Check this once standing within 60 studs of the podium too.
  - At +4.4 s, CardBeat 2 and DetailLabel "+10 coins · the fair's growers took top 3".
  - At about +8.6 s, the card is hidden, RoundMarker.Visible is true, CaptionKind is "Next" and CaptionLabel reads "Next weigh-off". About 4.2 s later, Caption.Visible is false.
- (c) A new session:
  - Weigh a ripe pumpkin during beat 1: the card leaves, and after the return it comes back with CardBeat 2. CardCount is unchanged by the resume.
  - Open the bag during beat 1: it returns after the bag closes.
- (d) A weigh above 120 lbs (seed it with the dev path the drills use, not d10): after the return, MarkerPlace is 3 and CaptionKind is "Place", reading "3rd so far".
- (e) At lantern 5, CaptionKind is "Call".
- (f) The satchel on Treats hides the pill and the tag.
- (g) Seed contest.entered 3: no captions at all.
- (h) Console clean.

FRESH EYES SHOULD NOW SEE (the old timeline, phone 844x390):
- Arrival (00:00), unchanged:
  - the chip reads "Weigh your first pumpkin", with the Plant bubble;
  - no contest UI anywhere.
- First weigh-in (00:45, at 1.4-3.0 s):
  - the host's bubble "Your first pumpkin! You're in the weigh-off contest!" beside the podium's "THE WEIGH-OFF" board at the left;
  - the display counting to 70 LBS, then "First ribbon!";
  - no tag and no pill.
- 01:00 to 03:55: unchanged, with no contest UI.
- The first result (03:57):
  - [entry ribbon] "Your first weigh-off!" / "Top 3 win rosettes every 10 minutes";
  - the mini podium beside it: 1 Mabel 900 lbs, 2 Theo 350 lbs, 3 Fern 120 lbs;
  - "+10" flies into the purse and the ribbon into the bag;
  - at 04:01 the card turns to "Thanks for entering!" / "+10 coins · the fair's growers took top 3".
- The marker (about 04:06):
  - the card flies into a new pill beside the chip: a bell and five lanterns, one lit;
  - a paper tag hangs under it reading "Next weigh-off", until about 04:10.
  - After the 125 lb weigh-in at 04:51:
    - "3rd so far" hangs from the scale display at 2.0 s;
    - the pumpkin hops onto step 3;
    - back at the patch the pill shows the pink 3 with the tag "3rd so far" for 4 s.
  - At 9:00 of a later round the fifth lantern lights, the pill glows, the bell rings, and the tag reads "Weigh-off soon!".
- Capture tip: take the second weigh-in at 2.2-3.0 s (the tag) and again 0.5 s after the return (the caption). 15 was taken at 1.85 s and missed both.

ISSUES:
#1 [MEDIUM]: The contest's first word can be dropped by the host's line gap
Location: StarterPlayerScripts.Client.FairLife (request/tryLine, Npc.LineGapSeconds 6) via WeighIn.hostLine
Expected: the first weigh-in always says "You're in the weigh-off contest!"   Actual: a host shout, or a pending HostCall, in the 6 s before the 1.4 s beat drops this non-priority line
Impact: step 1 is lost for that newcomer, mostly in busy servers; quiet servers are almost never affected
Fix: luau-scripter — FairLife.hostTextNow(key, text), called from WeighIn.hostLine for the first weigh-in (handoff item 2)

#2 [LOW]: The bell picture reads as a gourd at HUD size
Location: Portraits.Items.Bell (art/portraits/items/Bell.png) on HudGui.RoundMarker.Bell
Expected: a bell at about 34 px   Actual: a narrow yellow body the judge called "a gourd icon"
Impact: with the "Next weigh-off" tag the pill is now named, but the icon alone still misleads
Fix: Game Master — optional new bell art (wider mouth, visible clapper) under the same key; otherwise accept

#3 [LOW]: NPC bubbles and the action bubble don't clamp under the caption
Location: FairLife.hudBottom, ActionBubble.hudRow (HUD_ROW Purse, GoalChip, RoundMarker)
Expected: bubbles stay below the HUD row, the tag included   Actual: while the tag shows (4 s), a bubble can rise over it; ActionGui draws on top, so the tag can be covered
Impact: a rare 4 s overlap of a newcomer caption
Fix: luau-scripter — count Caption.Face's bottom while both it and the marker are Visible (handoff item 5)

#4 [LOW]: The First card holds about 8.4 s in the banner slot
Location: MomentGui.ContestCard (First form)
Expected: no covered world UI   Actual: as in 13 (buglist #36), it can cover a ripe pumpkin's weight tag at the screen's left for twice as long, once per player
Impact: minor; the tag is readable again after the card leaves
Fix: none (accept); Game Master notes it on buglist #36

#5 [LOW]: Growers are named only when they hold all three places
Location: Copy.CardFirstGrowers selection (ContestCard.dress, allGrowers)
Expected: every first result says who the growers are   Actual: in a mixed podium the card says "not top 3 this time"
Impact: a newcomer whose first weigh-off has a player in the top 3 learns the growers only from the plates' sun hats and the host's winners line
Fix: architect — accept for Drop 2 (quiet servers are most of today's first weigh-offs), or later a grower mark on the mini podium

#6 [LOW]: Counts and wording that tests and the architecture carry
Location: B12 and Test 6 (Copy 93 rows); A2 ("no words" on the marker); A6 (First form); ui/v2-d2-99-verify.luau
Expected: manifests match the build   Actual:
- Copy becomes 97 rows; Balance.Contest gains 3 keys; Attributes gains CardBeat and CaptionKind; the verify script now expects 288.
- A2 now has newcomer-only captions.
- A6's First form now has two beats, the mini podium at any distance, and the resume.
Impact: a stale manifest would fail the structural test
Fix: Game Master / architect — record the amendments as a decision; roblox-playtester updates Test 6

WAITING ON AIDEN:
- None

READY FOR REVIEW