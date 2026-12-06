# Giant Pumpkin v2 Drop 4.1.1 "The top row yields" (buglist #89): experience handoff

Run: giant-pumpkin v2 drop 4.1.1 "the top row yields" (buglist #89), experience-designer, Mode build, 2026-10-17.
Studio: c434c83a-6f50-40f8-93a5-aefc0a7f4dea (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697), confirmed with list_roblox_studios.
Architecture: `T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md`, section "Drop 4.1.1", GM decision 54 (Studio rules: decisions 51 and 53).
Shipped language: handoffs 09, 49, 84, 108 and 143 (motion tokens, Names, the FolkSay and FolkBadge templates).

Aiden's pick (AskUserQuestion, 2026-10-17), verbatim: "Top row fades (Recommended)": "While a person's line, or the name of the person you're about to talk to, sits under the coin pill or goal chip, that part of the top row fades to faint and comes back when the line ends. Nothing moves, and it works for every line, the host's and keeper's included. Smallest change, least risk before Friday's opening."

**What this run changed in Studio: nothing that stays.**
- No GUI structure is needed (section 9 says why), so nothing was built and there is nothing to mirror from this run.
- One play session of about 3 minutes read the engine's bubble (section 11), under the attribute lock. The lock was set and cleared.
- Studio was left in Edit, with no Dev* or SeasonClockOffset attribute anywhere. Nothing was saved or published.

**This is the contract luau-scripter wires.**
- It is client only: Hud, FairLife, FolkTalk, ActionBubble (one accessor), ClientState (one helper), FairClient (two lines), Balance (one new table) and Content.Attributes (four keys).
- It needs no new remote, no new instance and no server script change.
- Each item below says what drives it, what it does, its motion token, its sound and its test hook. Section 12 holds the open questions: ask them, do not guess.

---

## 0. Read first

- **Nothing moves.** The yield changes transparencies only. It never touches Position, Size, Visible, Active, ZIndex or any UIScale.
- **Names are unchanged.** HUD_ROW `{ "Purse", "GoalChip", "RoundMarker" }` and CAPTION_PATH keep working in Hud, FairLife and ActionBubble.
- **Motion:**
  - `leave` (Motion.LeaveSeconds 0.2 s, Quad In) to faint;
  - `settle` (Motion.SettleSeconds 0.35 s, Quad Out) back to full;
  - a hold of 0.6 s before any return.
- **Sound:** none. The row is stepping back for a person, so it must not draw the ear to itself, and the fair's lines are quiet by design.
- **Out of scope, unchanged:**
  - #15, the action bubble over a giant;
  - the Say hello bubble covering a person (frames 05, 11);
  - the name tags of people you are not about to talk to (frame 12's "Hattie Marrow / host", frame 13);
  - Roblox's own menu pill over a card at the top left (frame 09);
  - other players' chat bubbles.

## 1. What the player sees

- **Arrival (frame 03):**
  - The host stands at the gate and says "Welcome to the fair! This patch is yours." As her bubble appears, the goal chip fades to faint over 0.2 s, and her whole line reads through it.
  - While her bubble overlaps the chip, the chip stays faint. That is at most 15.5 s, her bubble's life.
  - When the bubble ends, or the camera turns it off the chip, the chip settles back in 0.35 s, 0.6 s later.
- **The call (frame 07):** the host's "Weigh-off soon! Weigh your best, or grow it for the next one." Every piece of the row her bubble reaches goes faint (here the goal chip and the right end of the purse). The rest stays.
- **A grower's card (frames 06, 11):** the pieces under the card, its tail or the speaker's name tag go faint. The tail and "Rosie / Fair grower" now show who is speaking.
- **The talk target's name (frames 05, 13):** while "Say hello" is offered for Fern, the piece over Fern's name tag goes faint. The other growers' tags stay under the row.
- **Unchanged:**
  - A coin gain and a finished goal still pop at full strength, even mid-line.
  - Panels keep the row solid.
  - A faint chip still takes its tap.

## 2. Which pieces yield

Four units, each deciding on its own. A footprint that touches only the chip fades only the chip ("that part of the top row").

| Unit | Its rect | Pieces faded (rest below 1) | Not faded |
|---|---|---|---|
| `HudGui.Purse` | its own | 7: Shadow, Shadow.Stroke, Face, Face.Stroke, CoinIcon, CoinsLabel, CoinsLabel.Outline | `GainLabel` and its Outline (section 4.4) |
| `HudGui.GoalChip` | its own | 17: DoneGlow, DoneGlow.Stroke, Shadow, Shadow.Stroke, Face, Face.Stroke, Icon, GoalLabel, Progress, Progress.Fill, Progress.Ghost, Flag.Pole, Flag.Pennant, Pips.Pip1-4 | |
| `HudGui.RoundMarker` with its `Caption` | the marker's rect, joined with `Caption`'s while Caption.Visible | 43: the marker's own image, Glow (+Stroke), Shadow (+Stroke), Face (+Stroke), Bell, Medal.Disc (+Stroke), Disc.Centre, PlaceLabel, EntryIcon, Lanterns.Lantern1-5 (each: itself, CapTop, CapBottom, Flame, Flame.Core), Caption.Cord, Caption.Shadow, Caption.Face (+Stroke), CaptionLabel | |
| `HudGui.EventChip` | its own | 10: its own image, Shadow (+Stroke), Face (+Stroke), Accent (+Stroke), Icon, NameLabel, TimeLabel | |

These are the counts read in Studio today. Build the list at Hud.init from each unit's descendants, so a later piece joins by itself.

**Never yields:**
- `BagButton`: a thumb control at the right edge, not part of the row.
- Anything in ActionGui, MomentGui, SatchelGui, StallGui or SeasonGui.

## 3. Triggers and their footprints

### 3.0 One space for every rect

- **The space:** every rect is in **GUI space**, the space `Camera:WorldToScreenPoint` returns: screen pixels, with y counted from the bottom of the 58-px top bar.
  - A world point projects with `local p = camera:WorldToScreenPoint(world)`.
  - Skip it when `p.Z <= 0` (behind the camera).
- **A GuiObject's rect:** from `AbsolutePosition` to `AbsolutePosition + AbsoluteSize`. Subtract `GuiService:GetGuiInset()` (its top-left: (0, 58) in Studio, read today) **when the object's own ancestor ScreenGui** (`FindFirstAncestorWhichIsA("ScreenGui")`) has `IgnoreGuiInset` true.
  - On a device the row lives in HudGui (CoreUISafeInsets, IgnoreGuiInset false), so nothing is subtracted.
  - In `tools/device-view-v2.luau` the row lives in ZZ_DeviceView (IgnoreGuiInset true), so 58 is subtracted, and the device view computes what a phone computes.
  - Suggested: one helper, `ClientState.guiRect(element): (Vector2, Vector2)`.
- **Camera-space offsets:** a BillboardGui's StudsOffset runs along the camera's axes:
  `world = adornee.Position + cf.RightVector * o.X + cf.UpVector * o.Y - cf.LookVector * o.Z` (with `cf = camera.CFrame`).
  StudsOffsetWorldSpace adds along the world axes.
- **Never read** a billboard child's AbsolutePosition as a screen position. Project the anchor and add the pixel geometry below.

### 3.1 A FolkSay card (FolkTalk's one pooled card in Workspace.ClientFx.People)

- **Live:**
  - from `say()` (Enabled true) until its leave ends (Enabled false);
  - only while the camera is within `card.MaxDistance` of the head (FolkTalk.SayStuds 40; a reaction's ReactSayStuds 60). Beyond that the engine does not draw the card.
- **Anchor:** the head's position plus `card.StudsOffset` (FairLife.badgeOffset, camera space), giving `(ax, ay)`.
- **The card:**
  - It is centred on `ax`. Its bottom is at `ay + offY`, where offY is the Y offset `say()` gave `Card`, `Tail` and `TailCover`: −66 over a drawn badge, or −8 (NO_BADGE_OFFSET) without one.
  - Its size is `Card.AbsoluteSize / PopScale.Scale`, the unscaled card: 260 px wide, and 29 px tall for one line up to 51 px for two (template: Label 260, padding 12/12/6/7, Nunito Heavy 16, max 260 x 60).
- **Footprint:**
  - x: `ax ± cardW/2`;
  - y: from `ay + offY − cardH` down to:
    - `ay − 4` when the speaker's badge is drawn. That takes in the tail and the name plate (FolkBadge.Plate spans `ay − 44` to `ay − 4`); the hidden tail and name were the complaint in 06 and 11;
    - otherwise `ay + offY + 10`, the tail's tip (a 14-px square turned 45°).
- **Speaker:** `person.id`, the FolkId ("rosie", "fern", ...).
- **Checked on frame 11 (844x390, screen px):** the card spans y 14-60, which puts its tail tip at 70 and the plate at 82-122. Both sit under the purse and chip (62-118), exactly as the frame shows.

### 3.2 The host's or keeper's bubble (TextChatService:DisplayBubble on the Head)

The engine draws it in CoreGui, which a game LocalScript cannot read, so the scripter computes an estimate.

**What the play session read** from `CoreGui.ExperienceChat.bubbleChat.BubbleChat_<id>` (plugin security can read it):

| Piece | Value |
|---|---|
| BillboardGui | Size 500 x 200 px, SizeOffset (0, 0.5) (its bottom sits on the anchor), Adornee the Head, StudsOffsetWorldSpace (0, Head.Size.Y / 2, 0) (0.591 on the host), StudsOffset (0, 1, 0.1) camera space, AlwaysOnTop false |
| BubbleChatList | UIPadding "CaretPadding" bottom 8 px; a vertical UIListLayout, centred, bottom-aligned, padding 6 (BubblesSpacing) |
| One bubble | ChatBubbleFrame (UIPadding 8 all round, UICorner 12), then a Caret ImageLabel 9 x 6 px, layout padding −1 |
| Text | BubbleChatConfiguration.TextSize 20. FairLife's OnBubbleAdded gives the FolkSay label's FontFace (Nunito Heavy) |
| The HostWelcome bubble frame | 274 px wide (the session's own bubble, frozen mid-animation: see section 11) |

**What the phone frames show** (fresh-eyes-d41, 844x390 at 1:1, screen px, read by the pixel colour of the paper):

| Frame | Line | Drawn | Note |
|---|---|---|---|
| 03 | HostWelcome | about 270-274 x 30 px, one line, at x 368-638, y 97-127 | its bottom about 13 px above the anchor that the host's head implies |
| 07 | HostCall | about 325 x 46 px, two lines of about 16 px, at x 350-675, y 93-139 | the bubble covers her witch hat's tip: the engine anchors on the Head part, not on accessories |

So the drawn text is smaller than 20 px, and the widest bubble is wider than 274. The estimate below covers both frames.

**The estimate (per speaker, per frame):**
- anchor = project(`head.Position + Vector3.new(0, head.Size.Y / 2, 0) + cf.UpVector * 1 − cf.LookVector * 0.1`), giving `(ax, ay)`;
- for each live bubble k:
  - `W_k = min(textWidth_k + 16, BubbleMaxWidthPx 330)`;
  - `H_k = wrapHeight_k(BubbleWrapPx 258) + 16`;
  - each text measured once with `TextService:GetTextBoundsAsync` (the FolkSay Label's FontFace, at BubbleChatConfiguration.TextSize), cached by text, inside `task.spawn`. Until the measure returns, use W 330 and H 56;
- the stack:
  - bottom = `ay − 13` (CaretPadding 8 + caret 6 − 1);
  - top = `bottom − ΣH_k − 11 × (n − 1)` (6 spacing plus each older bubble's caret);
- footprint: x `ax ± max(W_k)/2`; y from `top` to `ay − 8` (the caret's tip);
- **live:**
  - from `speak()` until `os.clock() + BubbleDuration + 0.5`, the same window as badgeAside's `bubbleUntil`;
  - the newest `MaxBubbles` (3) kept: a fourth line pushes out the oldest;
- **none:**
  - when the camera is farther than BubbleChatConfiguration.MinimizeDistance (40) from the head (beyond that the engine draws a small "..." with nothing to read);
  - when the configuration is disabled.

**The estimate against the two frames:**
- **03:** W = min(297 + 16, 330) = 313 against 274 drawn; H = 40 + 16 = 56 against about 30. The drawn bubble sits inside, the estimate reaching about 26 px higher.
- **07:** W 330 against about 325; H 56 against about 46.
- The extra height errs on the side of yielding (a row fading slightly early), never of hiding a line.

**Estimates for every fixed line** (Nunito Heavy 20, measured in Studio today):

| Line | Single-line width | Wrapped at 258 | Footprint W x H |
|---|---|---|---|
| HostWelcome | 297 | 248 x 40 | 313 x 56 |
| HostWelcomeBack | 300 | 244 x 40 | 316 x 56 |
| HostComeBack | 428 | 237 x 40 | 330 x 56 |
| HostCall | 456 | 250 x 40 | 330 x 56 |
| HostSeasonIntro | 522 | 251 x 60 | 330 x 76 |
| HostWinners (three long names) | 640 | 236 x 60 | 330 x 76 |
| KeeperHello | 251 | 251 x 20 | 267 x 36 |
| HostBest | 134 | 134 x 20 | 150 x 36 |
| KeeperThanks | 118 | 118 x 20 | 134 x 36 |

### 3.3 The name of the person you are about to talk to

- **Live:** for that one person only, and only while both hold:
  - ActionBubble shows mode Talk for FolkTalk's offer (the bubble's `Mode` hook reads "Talk");
  - their FolkBadge is drawn (`badge.Enabled`, and the camera within `badge.MaxDistance` 50).
- **Anchor:** the head plus `badge.StudsOffset` (camera space).
- **Footprint:** the billboard's whole 150 x 62 rect, bottom on the anchor: x `ax ± 75`, y from `ay − 62` to `ay`. That covers the plate, its nails and a grower's sun hat.
- **Which person:** ActionBubble asks its providers only when no slot, Prize bed or stall has the focus (chooseFocus), so FolkTalk's `_offerSpeaker` can be stale. Take the person from the offer that has the focus.
  - Suggested: `ActionBubble.focusedOffer(): Offer?` returns `_offer` while the focus is a provider's.
  - FolkTalk then compares it with its own reused `_offer` table.
- **Speaker:** `person.id`.

### 3.4 Never a trigger

- **The tag of anyone you are not about to talk to:** walkers, other growers, the host's and the keeper's tags. This is the Game Master's default, kept.
  - Names cross the row all the time as people walk and the camera turns, and a row that blinks for every passer-by is the opposite of calm.
  - A name alone is not a line.
- **Not a line of the fair's people:**
  - other players' chat bubbles;
  - the action bubble;
  - podium plates, weight tags, signs and cards in the world.

## 4. The yield

### 4.1 The rule, per unit, every render frame (after the people and the action bubble have moved)

1. Blocked (section 5): the unit is full.
2. Overlap: the unit is Visible, and its rect meets any footprint grown by `MarginPx` (6) on every side.
3. On overlap, the unit goes **faint**:
   - it starts the `leave` fade, unless it is already faint or fading there;
   - it records the first overlapping footprint, in the order Bubble, Card, Badge, for the hooks.
4. Clear of every footprint for `HoldSeconds` (0.6) in a row: the unit goes **full** (`settle`).

- **A fade reverses** from wherever it is; it never jumps.
- **A unit that turns Visible** while a footprint overlaps it takes the faint level at once, without a fade, so it never shows full and then fades. That covers:
  - the marker's first result;
  - stepBack;
  - the event chip popping in;
  - Treats closing.
  - The purse's first coins come with a gain beat, which keeps it full (4.4).

### 4.2 Faint

- `Opacity` 0.2. Each faded piece is drawn at `1 − (1 − rest) × m`, where m runs from 1 (full) to Opacity (faint). This applies to:
  - BackgroundTransparency (every GuiObject);
  - ImageTransparency (ImageLabel, ImageButton);
  - TextTransparency (TextLabel, TextButton);
  - `UIStroke.Transparency` (every stroke: a border stroke does not follow its frame's background, and writing a text stroke as well is harmless).
- `rest` is the authored value, captured at Hud.init. Pieces whose rest is 1 are skipped.
- **The one script writer of a rest** inside a unit is renderChip's pips (0 found, 0.78 missing). Route it through the yield (for example `setRest(pip, "BackgroundTransparency", v)`), so a pip drawn during a yield is faint.
- **What a test reads:**

| Piece | Full | Faint |
|---|---|---|
| Purse.Face.BackgroundTransparency | 0 | 0.80 |
| GoalChip.Face.BackgroundTransparency | 0 | 0.80 |
| GoalChip.Progress.BackgroundTransparency | 0.78 | 0.956 |
| CoinsLabel.TextTransparency | 0 | 0.80 |

### 4.3 Motion

- **To faint:** `leave` (0.2 s, Quad In). **Back:** `settle` (0.35 s, Quad Out).
- **One driver per unit** (for example a NumberValue tweened with `Fx.tween`). It writes the unit's pieces only while it moves; nothing runs per frame once settled.
- **ReducedMotion** (`GuiService.ReducedMotionEnabled`): set the level at once. The hold stays.
- **The fastest possible cycle** (0.2 + 0.6 + 0.35 s) comes less than once a second, inside "nothing flashes faster than 3 times a second".

### 4.4 Beats that win (the player's own action answers back, principle 3)

- **The purse's gain beat:** the purse is full, settling in if it was faint:
  - while a holder holds it (Weigh, Quick, Contest);
  - from a gain's count start until the later of its count (Motion.CountMinSeconds-CountMaxSeconds, 0.6-1.2 s) and the "+N" float (0.9 s).
  - A spend's silent count-down is not a beat.
- **The chip's done beat:** for `Goals.DoneShowSeconds` (2) from a "done" render, the chip is full, so the glow, the 1.12 bump and GoalDone read at full strength.
- **After a beat** the rule runs again: if a footprint still overlaps, the unit goes faint with `leave`.
- **`GainLabel`** (and its Outline) is never written by the yield. Its float owns its TextTransparency, and the beat keeps the purse full whenever it shows.
- **Not beats:** these show at the unit's level:
  - a new goal settling in;
  - the marker's caption (the countdown keeps counting, "Weigh-off soon!" shows);
  - the marker's glow and pulse;
  - the event chip's pop.

### 4.5 Taps

**Unchanged.** A faint chip, marker or event chip still takes its tap (GoalPicker.tap, the trail to the podium, the Season page), with ButtonFeel's press.

Reason: the line underneath takes no tap, so passing taps through gains nothing, and what the player sees, faintly, is what they tap.

### 4.6 Cost

- **Per frame:**
  - at most 4 footprints (two bubble stacks, the card, one badge) against 4 units: 16 rect tests and at most 4 projections;
  - reuse one footprint list, so no table is built per frame.
- **Text:** measured once per line.
- **Fades:** at most 4 drivers. They write only while a unit fades: 7, 17, 43 and 10 properties.
- **Six players by five pumpkins** changes nothing here: the footprints come only from the fair's people.

## 5. Precedence (the first rule that applies wins)

1. **Hidden:** a unit that is not Visible is not tested. That covers:
   - stepAside's hidden chip and marker during a full weigh-in;
   - the marker before its first result, and while the satchel shows Treats;
   - the purse before the first coins;
   - the event chip while FairEvents hides it.
2. **A panel is open** (`ClientState.openPanelName() ~= nil`): nothing yields, and a faint unit settles back. The player is reading the panel, and while buying at the stall the purse must read (the keeper's "Happy growing!" at a purchase would otherwise fade it).
3. **The beats** (4.4): that unit is full.
4. **The yield** (4.1).

How it meets what already moves the row:

| What | How it meets the yield |
|---|---|
| The moment lock (`ClientState.busy()`) and a running moment | No rule of its own. During a full weigh-in, rules 1 and 3 already keep the row as it is (the chip and marker aside, the purse held). A line that comes during another moment, like the season intro's host line, yields the row as anywhere else. |
| stepAside and stepBack | The slide (Position) and the yield (transparency) are separate channels. A unit sliding back while a footprint overlaps it comes back faint (4.1's appear rule). |
| ActionBubble's HUD-row clamp | Unchanged. A faint unit still counts (it is Visible and still takes taps), so the action bubble never covers it. |
| The event chip | It yields on its own rect, like the other three. FairEvents' show, hide, pop and tint are unchanged. |
| FairLife.hudBottom (the head rule) | Unchanged, apart from R7 in section 6. It counts faint units, since they are Visible. |

## 6. The wait-for-the-head rule: keep it

**Recommendation:** keep FairLife.tryLine and headClear, and FolkTalk's quiet rules, as they are:
- a line waits while its speaker's head is behind the row: FairLife up to Npc.LineDeferMaxSeconds (4 s), FolkTalk until the head is clear;
- a showing card still closes when its head goes behind the row.

**Reason:**
- A line stands above its speaker's head. When the head is behind the row, the card or bubble is above the row, in the 58-px top-bar band or off the top of the screen, where no yield can help.
- At 844x390, with a speaker 10 studs away, a card's top is about 190 px above the head's centre. So for any head behind the row (screen y 64-114), the card is off the screen.
- FolkTalk's lines are each said once a session, so a line started there is lost for good.
- The yield covers exactly what the rule lets through: a head below the row whose card, tail, name or bubble reaches up into it (frames 03, 06, 07, 11).

**R7, one small change in the same commit:** `hudBottom` converts each piece by its own ScreenGui's inset (the 3.0 helper) instead of by HudGui's.
- On a device the result is identical (HudGui's IgnoreGuiInset is false).
- In `tools/device-view-v2.luau` the row sits in ZZ_DeviceView (IgnoreGuiInset true). So today hudBottom reads 58 px too low there: lines are held back, and a card closes within a second, for heads up to 58 px below the row, which a phone would let through.
- The playtester's phone frames need the device view to behave like the phone.

## 7. Screens (the rule is geometric, so it runs on every screen)

GUI space; screen y = GUI y + 58. The sizes come from each unit's Scale size, UIAspectRatioConstraint (FitWithinMaxSize) and UISizeConstraint, as read in Studio.

| | 844 x 390 (GUI 844 x 332) | 667 x 375 (GUI 667 x 317) | 1920 x 1080 (GUI 1920 x 1022) |
|---|---|---|---|
| Purse | 156 x 50 | 123 x 40 (no minimum) | 211 x 68 (maximum) |
| GoalChip | 270 x 50 | 238 x 44 (its minimum) | 365 x 68 (maximum) |
| RoundMarker | 110 x 50 | 97 x 44 (minimum) | 149 x 68 (maximum) |
| Gap / row top | 10 / 6 (screen 64) | 7.9 / 5.7 (screen 64) | 13.5 / 18.5 (screen 77) |
| Row band (screen y) | 64-114 | 64-108 | 77-144 |
| Chip alone (new player) | x 287-557 | x 215-452 | x 778-1143 |
| Purse + chip | x 204-360, 370-640 | x 149-272, 280-518 | x 665-876, 890-1255 |
| All three | x 144-300, 310-580, 590-700 | x 97-220, 228-466, 473-570 | x 584-795, 809-1174, 1187-1336 |
| Marker's caption | 170 x 33, screen y 116-149 | 152 x 29, screen y 110-139 | 224 x 45, screen y 146-191 |
| EventChip | 172 x 44 at x 16-188, screen y 120-164 | 172 x 44 at x 13-184, screen y 112-156 | 234 x 60 at x 37-271, screen y 152-212 |
| px per stud at depth d (FOV 70) | 278.5 / d | 267.8 / d | 771 / d |

**How often lines meet the row:**
- **844 x 390:** for a card over a hatted grower 10 studs away, the anchor stands about 74 px above the head's centre and the card's bottom about 140 px. So the footprint spans from about 140 + cardH to 78 px above the head, and any head between screen y about 140 and 305 puts a card, tail or name into the row band (64-114). That is nearly every talk at that distance, which is what frames 05-13 show. For a head higher than about screen y 140, the line stands in the top-bar band or off the top, where no yield helps; section 6's head rule holds back the lines whose heads are behind the row itself.
- **667 x 375:** the row spans 71% of the width (all three units), so lines meet it more often. The rule is the same.
- **1920 x 1080:** stud offsets grow 2.8 times in pixels, while cards stay 260 px. Lines meet the row only for heads in the top third of the screen. The rule is the same.

**Safety:**
- No unit sits in the 58-px band, the jump zone (bottom-right 180 x 180) or the thumbstick zone, at any of the three sizes.
- Nothing moves during a yield, so this holds throughout.
- ui-designer's step-8 check on HudGui (read-only, today): 0 issues.

## 8. Test hooks and the four cases

New `Content.Attributes` keys (client-written; gameplay never reads them):

| On | Name | Values |
|---|---|---|
| `HudGui.Purse`, `HudGui.GoalChip`, `HudGui.RoundMarker`, `HudGui.EventChip` | `RowYield` | "" (full), "Bubble", "Card" or "Badge": what holds it faint (the first overlapping footprint in that order). Set when its fade to faint starts and updated when another footprint takes over; kept through the hold; "" when its return starts. Written on change only. |
| the same four | `RowYieldSpeaker` | "", "Host", "Keeper" or a FolkId |
| `PlayerGui.HudGui` | `RowYieldUnits` | the units faint now, in row order, comma-separated ("Purse,GoalChip"; "" for none) |
| `PlayerGui.HudGui` | `RowYieldRects` | every footprint now, refreshed once a second (Hud.onSecond), e.g. "Bubble Host 312,22,642,121; Card rosie 284,14,546,122" (GUI px x0,y0,x1,y1); "" for none |

- **Faint also reads directly on the pieces:** `<Unit>.Face.BackgroundTransparency` is 0.8 when faint and 0 when full.
- **For a phone frame:** phone px = (x − x0, y + 58 − y0), where (x0, y0) is the phone area's place that device-view-v2 prints. This lets the look pass draw each footprint on the frame.

**The four cases** (roblox-playtester; phone frames through `tools/device-view-v2.luau` and `python tools/crop-device.py --device phone --min-hits 12`):

| Case | Setup | Expected |
|---|---|---|
| 1. Arrival (frame 03) | Fresh profile, no input. | Within 2 s of the host's HostWelcome (her `LastLineKey`): GoalChip `RowYield` "Bubble", `RowYieldSpeaker` "Host", `GoalChip.Face.BackgroundTransparency` 0.8. The frame shows the whole line under a faint chip. After her bubble ends (15.5 s), or a camera turn takes it off the chip: `RowYield` "" and Face 0 within about 1 s (HoldSeconds + SettleSeconds). |
| 2. The call (frame 07) | At the Podium ViewMark with coins (purse and chip; the marker too once an entry exists). | At HostCall, every unit her bubble reaches reads "Bubble" / "Host", and `RowYieldUnits` lists them. The line reads whole. |
| 3. A grower's tip (frame 11) | Say hello to Rosie (E). | The purse and/or chip read `RowYield` "Card", `RowYieldSpeaker` "rosie". The card's tail and "Rosie / Fair grower" show under them. |
| 4. The talk target's name (frames 05, 13) | Stand 9-11 studs from Fern with Say hello offered (bubble `Mode` "Talk"). | The unit over Fern's tag reads "Badge" / "fern". Another grower's tag under the chip does not yield it. |

**Negatives:**

| Check | Expected |
|---|---|
| (a) The satchel open over a host line | `RowYieldUnits` stays "" |
| (b) A weigh-in's coins landing while the purse is faint | Purse.Face 0 through the count, then 0.8 again |
| (c) A walker's tag under the row (no Say hello for them) | No yield |
| (d) The host more than 40 studs from the camera | No yield |
| (e) A tap on the faint chip | GoalPicker's tap still runs |

## 9. Why no GUI structure

A CanvasGroup per unit would fade with one property (GroupTransparency), but it fails here on four counts:

- **The units are buttons.** GoalChip (TextButton), RoundMarker and EventChip (ImageButtons) cannot be CanvasGroups.
- **A wrapper breaks the lookups.** It would stand between each unit and the children that Hud.luau finds as direct children (Icon, GoalLabel, Progress, Pips, DoneGlow, PressScale, Caption, Lanterns, CoinsLabel, GainLabel, PopScale). That breaks those lookups, plus FairLife's and ActionBubble's HUD_ROW and CAPTION_PATH.
- **A CanvasGroup clips to its own rect.**
  - The Caption hangs 2 px under the marker.
  - DoneGlow and Glow overhang their pills by 7 px.
  - "+N" drifts below the purse.
- **It renders to a texture,** with a per-device memory budget.

The script-side fade touches 7-43 existing properties per unit, and only while it moves.

## 10. Wiring map (a suggestion; the scripter decides the code)

- **Balance**, one new table (suggested):
  ```lua
  -- Drop 4.1.1 (buglist #89, handoff 179): the HUD's top row yields to the fair's lines.
  RowYield = {
      Opacity = 0.2, -- a yielded piece shows at this share of its own opacity ("faint")
      HoldSeconds = 0.6, -- clear this long before a piece comes back
      MarginPx = 6, -- a line's footprint counts this far past its edges
      BubbleMaxWidthPx = 330, -- the engine bubble at its widest (phone frames 03 and 07, handoff 179 3.2)
      BubbleWrapPx = 258, -- the text column its height is estimated in (CoreGui read: 274 - 2 x 8)
  },
  ```
  The engine bubble's fixed geometry (lift 1 stud, 0.1 toward the camera, bottom 13 px, caret tip 8 px, padding 8 px, stack gap 11 px) belongs as named constants in FairLife, with a "handoff 179 3.2" comment, like Hud's handoff constants.
- **Content.Attributes:** `RowYield`, `RowYieldSpeaker`, `RowYieldUnits`, `RowYieldRects`.
- **ClientState:** `guiRect(element)` (3.0).
- **FairLife:**
  - each Npc keeps its live bubbles (text, untilAt, measured size), appended in `speak()` when DisplayBubble succeeds;
  - `FairLife.footprints(out)`;
  - R7 in hudBottom.
- **FolkTalk:** `FolkTalk.footprints(out)`, for the card (it knows offY, whether the badge is drawn, and person.id) and for the talk target's badge.
- **ActionBubble:** `ActionBubble.focusedOffer()`.
- **Hud:**
  - the four units, their rest tables and `setRest` (the pips);
  - one fade driver per unit;
  - the two beats;
  - `Hud.addYieldSource(fn)`;
  - the step `Hud.onRender()`;
  - the hooks.
- **FairClient:**
  - after FolkTalk starts, `Hud.addYieldSource(FairLife.footprints)` and `Hud.addYieldSource(FolkTalk.footprints)` (each only if live);
  - `{ "Hud", Hud.onRender }` appended **last** to renderSteps, so it runs after ActionBubble and FairFolk.
- **No new require cycle:** Hud requires neither FairLife nor FolkTalk; FairClient registers them.

## 11. Calibration record

**The session:**
- **Lock:** `DevPlayLock = "experience-designer 1792258823"`, set when the lock was free. The session ran about 3 minutes (well inside the 5-minute rule) and was stopped in the batch of its last probe; the lock was cleared in the next Edit call.
- **Studio was not rendering:**
  - The Client read RenderStepped 0 a second against Heartbeat 60, and `ViewportSize` 1 x 1.
  - The Edit viewport is 1651 x 1153.
  - So `tools/device-view-v2.luau`, run unmodified after the wait for the five screens, stopped at its own assert ("viewport narrower than the phone"). At 1153 px tall it would have refused anyway: it needs 965 or less.
  - No frame could be drawn, and no screen_capture was taken (it would have been white).
  - Window-fronting and resizing scripts are not allowed (decision 51).
- **The engine bubble:**
  - Its CoreGui structure (3.2) was read from the host's HostWelcome bubble. It was frozen mid-animation (text "", TextTransparency 1, height 0), because the bubble chat animates on render steps.
  - So its structure and offsets are exact, but its drawn size comes from the phone frames.
- **Text:** measured in Edit with `TextService:GetTextBoundsAsync` (Nunito Heavy and BuilderSans Medium at 20, single-line and wrapped at 258, 284 and 300). The table in 3.2 uses Nunito Heavy, the font OnBubbleAdded sets; BuilderSans widths are within about 3% of it.

**The frames:**
- 03 and 07 were measured by colour runs of the bubble's paper (about RGB 212-221, 191-206, 155-183 as drawn).
- The FolkSay card model was checked on frame 11 (3.1).
- The host's head position on the frames agrees with the bubble's anchor rule within a few pixels.

**Console after the session:** no game-script warning or error. It held only PlayerData's Memory line, the engine's UIBlox FoundationProvider warnings, and the device view's own assert.

## 12. Open questions

1. **The arrival chip** stays faint while the host's bubble overlaps it, up to 15.5 s (BubbleDuration 15 + 0.5) if the player stands still. That is Aiden's "comes back when the line ends", and the host is the guide at that moment. If the look pass finds the faint goal too long there, the lever is a per-line cap (not built).
2. **The bubble estimate's 330 and 258** come from two phone frames and one CoreGui read, in a session where Studio did not render. The look pass compares `RowYieldRects` with the drawn bubbles in the playtester's frames. If a bubble falls outside its rect, raise BubbleMaxWidthPx or lower BubbleWrapPx.
3. **Balance is a shared module:** the new table changes `ReplicatedStorage.Shared.Config.Balance`, though no server script. If "the server stays byte-identical" includes shared modules, the five numbers can live as constants in Hud and FairLife instead (not recommended).
4. **R7** is a one-line change to a reviewed rule, and it changes nothing on a device. If the Game Master defers it, the playtester's device-view frames will hold lines back, and close cards, for heads within 58 px below the row.
5. **Opacity 0.2** is a first value. The look pass may tune it, within 0.15-0.25, on real frames.

## 13. Rollback

Revert the scripter's 4.1.1 commit (Hud, FairLife, FolkTalk, ActionBubble, ClientState, FairClient, Balance, Content). Nothing from this run stays in Studio.

## Erratum, 2026-10-18 (GM decision 56; report 182 #1)

Sections 3.0 and 6 (R7) rest on an inverted premise.
- **The fact:** `AbsolutePosition` is already in the space `Camera:WorldToScreenPoint` returns, for every ScreenGui, IgnoreGuiInset ones included. Report 182 measured it: GetGuiInset (0, 58); the device view's Device frame at Position y 243 reads AbsolutePosition y 185; WorldToScreenPoint minus WorldToViewportPoint is −58.
- **What is withdrawn:**
  - Section 3.0's rule to subtract `GuiService:GetGuiInset()` for a piece in an IgnoreGuiInset ScreenGui. Nothing is subtracted, ever.
  - Section 6's claim that hudBottom "reads 58 px too low" in tools/device-view-v2.luau. Before R7 it read the right values there.
- **The code is right since fix round 1 (report 180b):** `ClientState.guiRect` returns `AbsolutePosition` and `AbsolutePosition + AbsoluteSize` unchanged, and the IgnoreGuiInset branch is gone. hudBottom computes what it did before R7, on every screen.
- **No player impact:** HudGui's IgnoreGuiInset is false, so the wrong branch never ran on a device or in normal play.
- The text above is left as written; this note supersedes it.
