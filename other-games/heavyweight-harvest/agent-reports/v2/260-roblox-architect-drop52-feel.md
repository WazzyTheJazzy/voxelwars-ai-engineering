# HEAVYWEIGHT HARVEST DROP 5.2 — Architecture Document
Cycle: giant-pumpkin v2, Drop 5.2 "the player's feel" (TYPE C feature delta against the as-built Drop 5.1; 5.1 goes live before 5.2 builds) | Studio: not provided (no Studio call made; the as-built state is src-mirror at 7ebe12c, 71 scripts, Drop 5.1's release candidate) | Report path: T-Interactive/games/giant-pumpkin/reports/v2/260-roblox-architect-drop52-feel.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (GM decisions 1-91) with reports/v2/239 and 239b (Drop 5.1), read against src-mirror 7ebe12c, Aiden's three screenshots, reports 243b, 250, 253, 255, 256 and 259 | Task: design Drop 5.2 from Aiden's play notes of 2026-10-26 plus the polish that 5.1's checks carried; a fast build of a few days, with a cut rule so the best part ships first
Task type: C-HYBRID | Genre: as built (a cosy autumn fair where you grow a giant pumpkin, weigh it and play fair games; universe 10770294697, the live game "Heavyweight Harvest")
Feature: Drop 5.2 "the player's feel": the lantern faces, the hay-bale sit, Guess the Weight at every weigh-off, the sprint regatta, the player's own gestures and the carried clarity polish
Kits: T-Interactive/kits/README.md (petsim only; no tree fits a fair game) | Content label target: Minimal
HOOK: You can race a hollowed-out giant pumpkin across the Mill Pond, and every fair game you play punches your daily Fair Card toward a free prize.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle giant-pumpkin v2 drop 5.1 (report 239: online, apis.roblox.com omni-search 2026-10-25). 5.2 changes no loop, metadata or place structure: the regatta is the same race, faster; the guess keeps its rules on a new cadence.
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 886 (hard limit 1200, Map line 900; actual before this cycle 886)

## How to read this delta

- **It is a delta.** It changes 239 and 239b and the blueprint (decisions 1-91), and it wins where they differ. Everything it does not name still stands.
- **Sources.** Every code name comes from the mirror at 7ebe12c. Line numbers are Source lines in that mirror (`script_grep` numbers differ; locate by string).
- **Naming.** The brief calls this Drop 5.2. The earlier plan's "Drop 5.2" (Pumpkin Play's v5 save update, drill D27, `state.json` `pumpkin_play`) becomes **Drop 5.3**. Its LATER live_publish ask keeps its words under the new name. 5.2 itself stays on schema v4.
- **Drill numbers.** D42-D49 are new. D27-D34 stay Pumpkin Play's, D35 belongs to 217 P1, and D36-D41 are 5.1's.
- **Two release points.** **R-A** ships the two lit fixes early; **R-B** is the release write `DROP52_ENABLED = true`.

## 1. Overview: Aiden's notes and the findings, checked in the code

| # | Aiden's note | What the code shows | 5.2's answer | Id |
|---|---|---|---|---|
| 1 | "Guess the pumpkin... only able to play once" | **Confirmed.** `GuessService.onGuess` refuses `kept.day == today` (line 442). The day is `FairRules.dayOf` → `DayMath.utcDay`. The mystery pumpkin is drawn once per UTC day per server (`pass`, lines 480-484). Aiden's guess at 00:13 UTC Mon 26 Oct used Monday, so his next pumpkin came at 00:00 UTC Tue 27 Oct. | **One guess per pumpkin, and a new pumpkin at every weigh-off round (10 min), weighed at that weigh-off.** The punch stays the day's first clear, and pennants still pay once ever. | G1 |
| 2 | "Some of the pumpkin faces clip" | **Cause found (4.1).** It is not size, variety or growth stage. The lantern unions are flat slabs of full-depth columns, and the swap destroys the plain face, which leaves pits | Surface-following lantern cells, with the plain face kept underneath as body-coloured fill | F1 |
| 3 | Kite and tractor | They are 5.1's games, dark until 5.1's release | Nothing beyond the carried polish | — |
| 4 | Regatta: "I only move an inch" | **Confirmed.** A good stroke moves `Regatta.StrokeStuds` 1.28 studs (14 % of the 9-stud boat) on a 0.6-s Quad Out glide, so the boat averages 1.6 studs/s, a tenth of walking speed. The race camera is the dock's `GameCamera` at (80, 14, 102), carried along the course 22-36 studs behind the own boat and framing all six lanes | **The sprint.** Strokes of 2.25 studs on a lunge-and-glide curve make races of 21-25 s. Around them: a chase camera with a stroke kick, wind, rivals paddling beside you, a final sprint, drums and crowd, and a big finish | R1, R2, R3 |
| 5 | "When I try to sit on a hay bale my character keeps walking into it" | **Confirmed.** `PropLife.sit` sends the character with `Humanoid:MoveTo` to the SitSpot mark and seats it only within `Prop.SitReachStuds` 2 (flat).<br>- The Hub stacks' marks sit on their 4.25-stud tops (d5-23 lines 252-254).<br>- Stack03 also stands inside a 5 × 4.25 × 5 planner guard.<br>- Benches are 2 deep.<br>So the root stops about 2.2-3 studs out, pushes for `SitWalkSeconds` (3 s) and gives up | Walk to the seat's front, then hop (or, with A1, climb) onto its pose, then sit | B1 |
| 6 | "An animation the user does whenever they interact" | The universe forces R15. The NPCs already play Roblox's default R15 animations in this experience: `Balance.NpcAnimations` Wave 507770239, Cheer 507770677, Point 507770453 | `Client.Gestures`: the player's own tracks on its own Animator, the character's own Animate slots for climb and jump, and root-level hop and turn. No uploads | A1, A2 |

## 2. Scope, releases and the cut rule

### 2.1 Scope

| Id | Item | Level | Switch | Server / shared | Client | World / UI (owner) | Wave |
|---|---|---|---|---|---|---|---|
| M0 | The switch and the config plumbing (section 3) | **MUST** | — | Balance, Content | FairClient (the Gestures slot) | — | W1a |
| F1 | The lantern faces sit on the pumpkin (4.1) | **MUST, R-A** | **lit** | SeasonService | GrowerBeds | world-builder: 6 unions in Templates and 6 copies in Assets | W1b |
| B1 | The sit: walk to the front, hop, sit (4.2) | **MUST, R-A** | **lit** | Balance.Prop | PropLife | — | W1c |
| G1 | Guess the Weight at every weigh-off (4.3) | **MUST, R-B** | dark | GuessService, FairRules | GuessStand, FairCard | experience-designer: StakeGui.TimeLabel | W2 |
| R1 | The sprint: stroke, glide, racers, marks, bests carried (4.4) | **MUST, R-B** (by the board's pick) | dark | FairRules, FairCardService, Balance, Content | — (FairRules drives the client) | — | W2 |
| R2 | The race's feel core: chase camera, kick, surge spray, wind, rivals' strokes, "Final sprint!" (4.5) | **MUST, R-B** | dark | — | Regatta, FairPlay (`fov`) | experience-designer: Panel.Regatta.Callout, Assets.Fx.RaceWind | W3 |
| A1 | The gestures core: Client.Gestures, the wave on Say hello, the climb and hop onto seats (4.6) | **MUST, never holds R-B** | dark | Balance, Content | Gestures (new), FolkTalk, PropLife | — | W3 |
| R3 | The race's extras: wake, overtake / lead / photo-finish callouts, drums and crowd, finish cam, banner sway (4.5) | SHOULD | dark | Balance.Audio | Regatta, Sfx | experience-designer: Assets.Fx.BoatWake | W3 |
| A2 | More gestures: pat, splash, cheer, the ride's jump, tend, water, wave back (4.6) | SHOULD | dark | — | PropLife, Regatta, Season, ActionBubble, FairFolk, FolkTalk | — | W3 |
| G2 | The public weigh: the weighed pumpkin's weight on the stake for everyone during the hold (4.3) | SHOULD | dark | GuessService | GuessStand | — | W2/W3 |
| P1 | Clarity polish, tier M (4.7) | SHOULD | lit | — | TractorPull, KiteHill, FairPlay, FairCard, GoalPicker | experience-designer: GameGui.Dial.Word; ui-designer: the needle | W3 |
| P2 | Polish, tier L (4.7) | COULD | lit | — | Hud, FairEvents, Stall, FairCard | ui-designer; experience-designer: the evening chip tag; world-builder: the seat check | W3 |
| H1 | Haptics on a good stroke (gamepad) | COULD | dark | — | Regatta | — | W3 |

**Totals.**
- Scripts: 72 (71 plus `Client.Gestures`).
- RemoteEvents: 15 (no new remote).
- Schema: v4 (PlayerSchema byte-identical).
- Analytics: 20 custom events, unchanged.
- Map parts: 886 (+0).

### 2.2 Releases

- **R-A (target Tue 27 to Wed 28 Oct).** M0 (dark), F1 and B1, each reviewed and drilled (D42, D43, D45), then a preflight and the ready message.
  - It is a normal mid-build publish: whatever 5.2 code is installed by then is dark.
  - **It is time-critical.** The faces are worn only in Halloween week (`Content.Seasons[1].dressing.halloween`, to Mon 2 Nov 00:00 UTC, 1793577600).
- **R-B (target Fri 30 Oct, before the Halloween weekend; latest Mon 2 Nov).** The release write `DROP52_ENABLED = true`.
  - It ships G1, R1, R2 and A1, plus every SHOULD and COULD item that passed review and its drill.
  - It holds for M0, G1, R1 and R2 only.
  - **A1 never holds R-B.** If A1 is not through review and D47 on the release day, its hunks stay uninstalled and it follows as 5.2.1, under the same gates. Its code is lit at install then, because 5.2 is open.

### 2.3 Cut order (first cut first)

A cut item's hunk is not installed, or is put back to its reviewed previous bytes in one chunk, and moves to `state.json` `v2.drop5_2.cut`. The GM makes cuts at W3's review, or as soon as an item would hold R-B.

1. H1, haptics.
2. P2, item by item: the seat leg check, the stall walk-up, #88, the tile copy, the punch card's start, the bag badge, the panel offset.
3. G2, the public weigh. The guesser still gets the stake flip and the notice, as live.
4. A2b: tend, water and the wave-back.
5. R3b: the finish cam and the banner sway.
6. A2a: pat, splash, cheer and the ride's jump.
7. R3a: the wake, the overtake / lead / photo-finish callouts, and the drums and crowd.
8. P1, item by item: first the kite's minimum size, then the card's scroll, the chip spotlight, the best line, the total line, the punch-goal line, the how-to lines, and last the dial word.

**Never cut:** M0, F1, B1, G1, R1, R2, and every check: the reviews to PASS, mirror-gate, the ui-designer finisher, the playtester's 8/8, the drills of every shipped item, the walkthrough, blind play and fresh eyes.

### 2.4 Not in 5.2

- #44 (the podium plates' text from the weigh-in camera): a world and camera job for a later polish drop.
- 5.1's switch retirement (the dead DROP51 branches): later. 5.2 touches no 5.1 conditional except where it already edits that line.
- Pumpkin Play (Drop 6) and its v5 save update (now Drop 5.3).
- Two players on one seat: unchanged (they overlap, as live).

## 3. The switch and what stays lit

### 3.1 One switch in Balance, read once per VM (5.1's pattern)

```lua
local DROP52_ENABLED = false -- Drop 5.2's release switch: R-B's LAST write sets it true
-- Studio opens 5.2 unless this ModuleScript carries the attribute DevD52Dark = true (drill D45);
-- a live server opens it only once DROP52_ENABLED is true. Read once, at load, on every VM.
local DROP52_OPEN = DROP52_ENABLED or (RunService:IsStudio() and script:GetAttribute("DevD52Dark") ~= true)
-- Fair = { ..., Drop52Enabled = DROP52_ENABLED, Drop52Open = DROP52_OPEN, ... }
```

- **Every dark value equals today's.** A row that changes is written `if DROP52_OPEN then <new> else <shipped>`, so a dark VM runs 5.1's numbers exactly.
- **Client sites** read `Balance.Fair.Drop52Open == true` (absent reads false).
- **The attribute rides on the Balance ModuleScript.** Client and server always agree, and a live server never reads it.

### 3.2 What a server shows dark (live until R-B) and open

| Piece | Dark | Open |
|---|---|---|
| F1 lantern faces | **lit**: surface cells and FaceFill, as soon as installed | the same |
| B1 sit | **lit**: walk to the front, hop, sit | plus the climb track and the jump track (A1) |
| Guess | one guess a UTC day; the pumpkin drawn once a day | one guess per pumpkin; a new pumpkin every weigh-off round; the 20-s hold |
| Regatta numbers | StrokeStuds 1.28, glide 0.6 s Quad Out, paces 39-53 s, marks 50/44/40 s, best under `bests.regatta` | 2.25, 0.75 s Cubic Out, paces 22-30 s, marks 28/25/22.5 s, best under `bests.regatta2` carried ×0.5655 |
| Race camera and FX | the dock camera, the 2° surge, sprays of 8 and 10 | the chase camera with kick, wind, the 5° surge, sprays of 14 and 12, rivals' strokes, callouts, drums and crowd |
| Gestures | none: `Gestures.play` returns false | played |
| P1, P2 polish | **lit** at install (reviewed fixes to shipped screens; no data, remote or rule changes) | the same |
| New hidden GUI and FX | built Visible false and Enabled false; untouched by dark code | shown by their code |

### 3.3 Why F1, B1 and the polish ship lit

- **F1 and B1 are broken features made to work as designed.**
  - F1 restores the template's own rule ("Face replaces body voxels... no holes and no protrusion", design-brief).
  - B1 makes the shipped Sit offer seat the player.
  - Neither adds a rule, a reward, a remote or saved data. Dark, they would leave the bug live through Halloween week.
- **The polish items are copy and layout fixes to live screens**, installed complete in one reviewed chunk each, as 5.1 did. An early publish shows only the fix.

### 3.4 Install rules (whatever an early Alt+P catches is reviewed and dark)

1. **The switch hunk lands first** (W1a): Balance's DROP52 lines and Fair rows, the lit Prop rows (B1), and Content's Attributes names, in one non-yielding chunk.
2. **The new module may be written directly.** `Client.Gestures` runs only once FairClient's reviewed hunk requires it.
3. **Live modules follow decision 88's ruling.** The scripters write them directly in Studio, with every 5.2 path behind `Drop52Open` and every chunk boot-clean. Bytes and djb2 are recorded before and after. The reviewer reviews every change against the 5.1 release mirror before R-A (its hunks) and R-B (all).
4. **UI and FX a hunk finds exist, hidden, before the hunk:** Panel.Regatta.Callout, StakeGui.TimeLabel, GameGui.Dial.Word, Assets.Fx.RaceWind and Assets.Fx.BoatWake.
5. **F1's order is code first, unions second.** The code handles both kinds of union (4.1), so a publish between the two still pairs old unions with the old swap.
6. **No remote is added.**
7. **The board says "Not yet: building"** from W0 until each ready message (memory note aiden-publishes-on-gates-passed).

### 3.5 The release's last write (R-B)

- **The edit:** in `ReplicatedStorage.Shared.Config.Balance`, `local DROP52_ENABLED = false` becomes `true`.
- **How it is applied:** a plain find on a string that occurs once. The reviewer computes the resulting bytes and djb2 first.
- **Undo:** restore R-A's version. Saves stay v4:
  - `bests.regatta2` is ignored there, and `bests.regatta` was never written by 5.2;
  - a pending guess (`revealAt`) is revealed there as usual;
  - a guess made today blocks that day's guess there, which is that build's own rule.

## 4. Feature design

### 4.1 F1 — the lantern faces sit on the pumpkin (lit; MUST, R-A)

**The cause, from screenshot 1, `world/d4-31-lanternfaces.luau`, `world/01a-template-pumpkin.luau`, `SeasonService.buildPrize` (lines 659-671) and `GrowerBeds.build` (lines 244-260):**

1. **Flat slabs on a curved front.** d4-31 builds every lit cell of a design as a 0.5 × 0.5 × **1.5** column, z −3.5..−2.0, on a flat 8 × 5 grid at the template's front.
   - The template body's front is a voxel curve: depth 0 (z −3.5) at the centre columns, and 1-2 voxels back (to z −2.5) at the sides and top.
   - So the outer and top cells stand up to 1 stud proud of the body, and seen at an angle their glowing sides show past the pumpkin's outline (the left eye in screenshot 1).
2. **Pits.** Both swaps destroy the plain `Face`, whose 11 voxels are holes carved out of `Body` ("Face replaces body voxels").
   - Every plain-face cell a design does not light becomes a pit. The smile leaves 4: (x5, y6), (x8, y6), (x3, y6) and (x10, y6).
3. **Not size, variety or stage.**
   - `Model:ScaleTo` is uniform.
   - The Prize, the growers' giants and every crop clone one template; Pumpkin.json's variants are colours only.
   - So the error is the same at every size.

**The fix, world-builder** (new file `world/d52-01-lanternfaces-surface.luau`, with apply and undo):

Rebuild the six unions `ServerStorage.Templates.LanternFaces.Face_<id>` and their copies `ReplicatedStorage.Assets.LanternFaces.Face_<id>`, keeping d4-31's six designs:

- **Position.** A lit cell (row r 1..5, column i 1..8 of the design string) becomes the surface voxel x = 11 − i, y = 8 − r, z = DEPTH[y][x].
- **Box.** Its centre is (−3.5 + 0.5x + 0.25, 0.5y + 0.25, −3.5 + 0.5z + 0.25) in the template frame (pivot = the base centre at identity). Its size is 0.54 × 0.54 × 0.54: one voxel plus a 0.02 proud margin on every side, so the lit cell wins over the surface voxel it covers and never z-fights.
- **Union.** One union per face: Neon #ffd35c; CanCollide, CanQuery and CanTouch false; CastShadow as the template's Face.
- **Attribute.** `FaceFit = "Surface"` (`Content.Attributes.FaceFit`).
- **Its CFrame stays as authored in the template frame.**
- **Cell counts:** smile 12, wink 12, stars 14, kitty 12, wow 12, sleepy 8.
- **Undo.** The d4-31 unions are parked in `ServerStorage.Undo52.LanternFaces` and `.AssetsLanternFaces`; undo moves them back.

**DEPTH** is the template's own front surface: the smallest voxel z of any Body, Ribs or Face box at each (x, y). The world-builder re-derives it from Pumpkin.json's boxes and must get exactly this table:

```
voxel z from the front (0 = z -3.5 studs), the face's 8 x 5 cells
            x:  3  4  5  6  7  8  9  10
y7 (3.5-4.0):   2  2  2  1  1  2  2  2
y6 (3.0-3.5):   2  1  1  0  0  1  1  2
y5 (2.5-3.0):   1  1  1  0  0  1  1  1
y4 (2.0-2.5):   1  1  1  0  0  1  1  1
y3 (1.5-2.0):   2  1  1  0  0  1  1  2
```

**The code, luau-scripter** (one lit hunk: `SeasonService.buildPrize` lines 659-666 and `GrowerBeds.build` lines 244-252):

```lua
-- Drop 5.2 (report 260 F1): a lantern built on the body's surface (attribute FaceFit "Surface") keeps the
-- frame it was authored in (the template's, pivot at identity) and the plain face stays under it, body-
-- coloured, as FaceFill: no cell floats off, none sinks in, no pit opens. An older union swaps as before.
if lantern:GetAttribute(Attr.FaceFit) == FACE_FIT_SURFACE then
	worn.CFrame = model:GetPivot() * lantern.CFrame
	plainFace.Name = NAME.FaceFill -- "FaceFill"
	paint(plainFace, bodyColor, Enum.Material.SmoothPlastic) -- GrowerBeds: the row's prizePalette.body
else
	worn.CFrame = plainFace.CFrame
	plainFace:Destroy()
end
worn.Name = NAME.Face
worn.Parent = model
```

- **SeasonService** swaps before `ScaleTo` and `PivotTo`, so the pivot is the template's identity.
- **GrowerBeds** pivots first, which the `model:GetPivot() *` term covers.
- **Nothing else moves:**
  - `Season.onFace` still finds `Face` for its JackGlow;
  - the Jack face (FACE_JACK) still paints the plain face Neon, flush as before;
  - a Prize model is 6 parts in Halloween week (the "6 parts per pumpkin" line holds).

**Proof:** D42.

### 4.2 B1 — the sit: walk to the seat's front, hop, sit (lit; MUST, R-A)

**`PropLife.sit` and `stepSeat` (lines 277-328) become a three-phase flow:**

- **Walk.** The goal is the seat's **approach point**.
  - Take `look` = the SitSpot's LookVector, flattened: the way a sitter faces.
  - Take `out` = the host part's half-extent along `look` (`reach(host, look)`, lines 333-338) minus the mark's offset from the host's centre along `look`, at least 0.
  - The approach point is `mark + look × (out + Prop.SitApproachStuds)`, on the ground under it (a ray from 3 studs up, 12 down, collidable, excluding the character and ClientFx). With no hit, the root's height.
  - A seat whose top is within `Prop.SitWalkOnStuds` of that ground (the Orchard blankets) uses the mark itself as the approach.
  - The walk ends when:
    - the root is within `Prop.SitArriveStuds` (flat) of the approach; or
    - it has made less than `Prop.SitStallStuds` of progress in `Prop.SitStallSeconds` while within `Prop.SitHopFromStuds` (flat) of the mark. Stack03's planner guard is the case this covers.
  - A press within `SitHopFromStuds` of the mark skips the walk.
  - A move input (the PlayerModule controls' move vector, FairPlay's `controls()` pattern), a jump, or `Prop.SitWalkSeconds` without arriving cancels it. Nothing happens and the player is free.
- **Hop.**
  - `humanoid:MoveTo(root.Position)` stops the walk.
  - The root is set each frame to `from:Lerp(pose, ease(share)) + up × Prop.SitHopArcStuds × sin(π × share)` over `Prop.SitHopSeconds + max(0, pose.Y − from.Y) × Prop.SitHopPerStudSeconds`, with zero velocity. `pose` = `poseOf` (unchanged: the mark lifted `SitRootLiftStuds`, facing `look`).
  - The ride's hop (`stepRide`, lines 442-447) moves into the same helper `hopFrame(from, to, share, arc)`.
  - Inputs are ignored during the hop, which lasts 0.6 s or less; a respawn still ends it.
- **Seated.** `Humanoid.Sit = true` and the pin follow, as shipped: a jump, or a move after `SitGraceSeconds`, stands up.

**Hook:** `SitPhase` on `Workspace.ClientFx.Games` ("", "Walk", "Hop", "Seated"; and "Climb" with A1).

**Numbers (Balance.Prop, lit):**
- SitApproachStuds 1.25, SitArriveStuds 1.0, SitHopFromStuds 5.5, SitStallSeconds 0.4, SitStallStuds 0.25;
- SitHopSeconds 0.35, SitHopPerStudSeconds 0.05, SitHopArcStuds 1.0, SitWalkOnStuds 0.8;
- SitWalkSeconds 3 → **4**; SitReachStuds **removed** (PropLife was its only reader).

**What it does to the 21 SitSpots (from d5-23):**

| Seats | Approach |
|---|---|
| Hub stacks (top y 4.25) | about 2.75 studs of rise: a 0.49-s hop up, or the A1 climb |
| Mill Pond, Prize Field and Kite benches (top 1.75-2) | a 0.35-0.4-s hop |
| Green picnics | a short hop |
| Orchard blankets | a walk-on and a settle |

The KiteBench's approach is x 331.75, inside the open summit corridor (x 330..336).

**Others see it:** the client owns its character, so the root's path and the Seated state replicate, as sitting does today.

**Proof:** D43.

### 4.3 G1 — Guess the Weight at every weigh-off (dark; MUST, R-B) and G2 (SHOULD)

**The new rhythm.** Each weigh-off round (Contest.RoundSeconds 600, `ContestEndsAt`) has its own mystery pumpkin on this server, weighed at that round's end. For round R = [S, E):

| Time | The stand |
|---|---|
| S + Guess.HoldSeconds (20) | A new pumpkin rolls in: a new weight and the round's crop. Guessing opens: GuessOpen true, `GuessRoundEndsAt` = E |
| until E − Guess.MinRevealSeconds (30) | One guess per player per pumpkin. A guess waits for this pumpkin's weigh-off (revealAt = E) |
| E − 30 → E | Guesses closed: "Weighed in 0:24" |
| E (the weigh-off bell) | Every guess on it is revealed: row 35, the notice card and the guesser's stake flip, as shipped. G2: everyone at the stand sees its weight |
| E → E + 20 | The weighed pumpkin stays on the cart (the hold); GuessOpen false; "New pumpkin in 0:12" |

**What stays.**
- The punch is the day's first clear (FairCardService step 2 reads `fair.guess.day`, which is the guess's own day).
- The pennants (10/5/2 %) pay once ever.
- The bests are lbs off, and "Today's best here" keeps its rule.
- Guessing closes when the weigh-off a guess would wait for falls on the next UTC day (as built).
- No guess is offered in the finale pause (5.1).

**Why it stays fair and not a lottery:**
- the weight is fixed before guessing and the same for everyone on the server;
- the size shows the weight (±2 % jitter, as shipped);
- nothing is staked or bought;
- coins come only from the pennants, once ever, and the punch, once a day.

Every other game already allows retries until its clear, so this aligns the guess with them. A full card still pays once a day (Economy unchanged).

**Server: `GuessService` (open only; dark is byte-for-byte today's rule):**
- **`Draw`** gains `roundEndsAt` (os.time of its weigh-off, from ReplicatedStorage `ContestEndsAt`). `drawFor(day, roundEndsAt, lbs?)` picks the crop with the new `FairRules.guessCropForRound(day, roundEndsAt)`: the crops released at the day's start, indexed `(roundEndsAt // Balance.Contest.RoundSeconds) % #released + 1`. The weight is server-random as shipped.
- **`pass`**, with `endsAt = ContestEndsAt` and `now = os.time()`:
  - while `_draw.roundEndsAt <= now < _draw.roundEndsAt + Guess.HoldSeconds`, keep it (the hold);
  - else, when `_draw == nil or _draw.roundEndsAt ~= endsAt`, draw for `endsAt` and rebuild `Workspace.Runtime.Guess.Mystery`.
  - Reveals are unchanged.
- **`guessWindow`** is open when all hold:
  - `_draw.roundEndsAt == endsAt` (not in a hold);
  - `now + Guess.MinRevealSeconds <= endsAt`;
  - the season-clock reveal falls before the next 00:00 UTC.

  The guess's `revealAt` = `endsAt`.
- **`onGuess`** loses the `kept.day == today` refusal (line 442). `kept.revealAt ~= NO_REVEAL` still refuses, so one guess waits at a time: one per pumpkin, also across servers.
- **`showStand`** writes `GuessRoundEndsAt` (`_draw.roundEndsAt`), GuessOpen (the window and not paused) and, for G2, `GuessShownLbs` (`_draw.lbs` during the hold, nil otherwise). `GuessDayShown` stays.
- **`configProblems`:** `Guess.HoldSeconds + Guess.MinRevealSeconds <= Balance.Contest.RoundSeconds / 4`, with a warning only for Studio's DevContestRoundSeconds.

**Client: `GuessStand` (open):**
- `canGuessNow` (lines 193-203) drops `guess.day ~= shared.day`; `checkSent` (line 421) accepts on `guess.revealAt > 0 and guess.revealAt == GuessRoundEndsAt`.
- `_sentRound` (GuessRoundEndsAt at send) replaces `_sentDay` in `onReveal`, `stakeState` and `playReveal`. A reveal flips the stake only for the guess this session sent on the pumpkin still on the cart, which the hold guarantees.
- **The stake** shows to everyone within Guess.FlipWithinStuds while the fair is open:
  - the "?" with `StakeGui.TimeLabel` "Weighed in {time}" (StakeWeighIn) while the pumpkin is open or waiting;
  - "New pumpkin in {time}" (StakeNext) in the closed window and the hold;
  - G2: during the hold, `GuessShownLbs` counts up as "It weighed 640 lbs!" (StakeWeighed) with WeighTick for anyone near.
  - The guesser's own flip and notice are unchanged.
- The panel's how-to (open): GuessHowTo "One guess per pumpkin · weighed at every weigh-off".

**Client: `FairCard.tileStatus`** (lines 371-376, open): the guess tile waits while `guess.revealAt > serverNow` (the day check goes).

**Remote:** Fair_Guess, changed validation only (section 6.1).

**Proof:** D46.

### 4.4 R1 — the sprint: the numbers, the results and the records (dark; MUST, R-B)

**The judge is unchanged:**
- the gap between arrivals, with the windows: splash < 0.45, rushed < 0.70, good ≤ 0.95, late;
- J's graded rush, `RushedGapSeconds` 1;
- the 0.8-s ring;
- the first stroke at GO is good.

**What changes is how far a stroke carries and its shape:**

| Balance.Regatta | Dark (shipped) | Open | Why |
|---|---|---|---|
| StrokeStuds | 1.28 | **2.25** | a stroke is a quarter of the boat, not a seventh |
| StrokeGlideSeconds | 0.6 | **0.75** | the glide lasts to the next beat, so the boat never stands still |
| GlidePower (new) | 2 (Quad Out) | **3** (Cubic Out) | the lunge: 0.49 of the stroke in its first 0.15 s; peak speed 9 studs/s (it was 4.3) |
| OldBestScale (new) | — | **0.5655** | the carry (below) |
| RacerSurge (new) | — | **0.85** | the racers paddle in surges (R2) |

**FairRules.glide** (lines 477-480) becomes `1 − r^GlidePower` with `r = 1 − u`, computed by **repeated multiplication** for a whole power. So the dark race stays bit-identical to today (D19's 371-372 ds holds).

**Content (open values):**
- FairRacers paces: Mabel 22.0, Theo 24.5, Rosie 26.0, Fern 27.5, Bert 30.0 s (were 39, 43.5, 46, 49, 53);
- `Text.SignRacers` "Mabel 22 s · Theo 24.5 s · Rosie 26 s · Fern 27.5 s · Bert 30 s" (configProblems checks it prints each pace);
- the regatta row's `marks` { 279, 249, 224 }: under 28, 25 and 22.5 s (were 499, 439, 399);
- `clearMark` 1500 and `RaceMaxSeconds` 150 unchanged: a slow, steady child still finishes.

**What a rhythm gives** (FairRules; the scripter re-computes the table before D44, and the drill matches it ±1 ds):

| Paddling | Dark (today) | Open | Tier open (was) |
|---|---|---|---|
| good, every 0.80 s (the ring meets the button) | 37.19 s (371) | **21.03 s (210)** | ★★★ (★★★) |
| good, every 0.85 s | 39.49 s (394) | 22.33 s (223) | ★★★ (★★★) |
| good, every 0.90 s | 41.79 s (417) | 23.63 s (236) | ★★ (★★) |
| good, every 0.95 s | 44.09 s (440) | 24.93 s (249) | ★★ (★: it missed ★★ by 0.01 s) |
| rushed, every 0.45-0.69 s | about 46 s | about 26.1 s | ★ (★) |
| late, every 1.2 s | 69.71 s (697) | 39.62 s (396) | clear only (clear only) |

- **Rhythm still beats speed:** rushing moves 2.25 studs/s at any gap, below every good rhythm (2.37 studs/s and up).
- **The racers keep their places against the marks:**
  - Mabel (22.0) is a ★★★ pace;
  - Theo (24.5) just makes ★★;
  - Fern (27.5) just makes ★;
  - Bert (30.0) misses.

  A solo player in lane 3 races between Mabel (lane 4) and Theo (lane 2): the two closest rivals sit right beside them.

**Results, records and pennants:**
- **The same race, faster.** Every time scales by about 0.5655 (26 strokes against 46; within 0.5 % across all rhythms).
- **Bests stay comparable through a carry.**
  - The FairGames row gains `bestKey` ("regatta2" while open) and `bestCarry` (Balance.Regatta.OldBestScale while open).
  - FairCardService reads the kept best as `bests.regatta2`, or, while that is empty, `ceil(bests.regatta × 0.5655)`.
  - It writes new results only under `bests.regatta2`; `bests.regatta` is never rewritten.
  - Examples: 372 carries as 211 (the new 0.80 rhythm gives 210), and Aiden's kind of 38.5 s carries as 21.8 s. A new race must beat the carried best to read "Personal best!".
  - A rollback reads the untouched old key. `Best_regatta` (the attribute) keeps its name.
- **Pennants keep their ids** (`regatta_1..3`). One already won stays won and is not paid again, and each tier asks the same rhythm as before.
- **"Today's best here"** lives in server memory and starts empty on the new servers.
- **Top tier under ±80 ms jitter:** modelled at about 0.8 % misses for a perfect 0.80 rhythm (27 bigger strokes leave less slack than 47 small ones).
  - D44.4 must show ≤ 1 %.
  - If not, ★★★ becomes "under 23 s" (229): one Content value.

**Sites:**
- **FairCardService:**
  - onJoin's `Best_` publish (line 424);
  - applyResult step 5 (lines 907-914: `kept` from the carry, written to `bestKeyOf(row)`);
  - `Applied.best` (line 941);
  - announce (line 963);
  - the dev JSON (lines 1163-1168).
- **FairRules:** `glide`; `racerProgress` (open: section 4.5); configProblems:
  - GlidePower is 2 or 3;
  - `(CourseStuds / StrokeStuds) % 1` is at least 0.05 from whole, so no finish lands on a glide's last instant;
  - bestKey is no other row's id, and bestCarry is in (0, 1];
  - RacerSurge is in [0, 1].
- **RegattaService: no change.** It reads progressAt, finishTime and the paces through FairRules and Content.

**Proof:** D44 (and D45 dark).

### 4.5 R2 — the race's feel core (dark; MUST, R-B) and R3 extras (SHOULD)

Everything here is client presentation in `Client.Regatta`, apart from FairPlay's `fov` handler. **None of it changes a result.**

**R2 (MUST):**

1. **The chase camera** (`cameraNow`, lines 1297-1304).
   - Gathering: the dock camera, as shipped.
   - **Countdown:** it swoops from the dock frame to the chase frame over the 3 s (sineInOut).
   - From GO: **behind the own boat**:
     - the eye at `laneStart + forward × camShown − forward × Regatta.ChaseBackStuds (14) + up × ChaseUpStuds (6.5)`;
     - looking at `laneStart + forward × (shown + ChaseLookAheadStuds (10)) + up × ChaseLookUpStuds (1.5)`.
   - `camShown` follows the boat's shown progress with `ChaseLagSeconds` (0.22). Each surge pulls the boat away, then the camera catches up: the felt lunge.
   - The neighbouring lanes (±10 studs) stay in frame. The lane ropes pass close below.
   - After the own finish, it holds on the stopped boat (the 234b #10 keep stays).
   - Hook `RaceCam` ("Dock", "Swoop", "Chase", "Finish", "").
2. **The stroke's kick and spray** (`onStroke`, lines 1213-1268; the constants at lines 184-201 become rows read only while open).
   - A good stroke lifts the bow `Regatta.SurgeDegrees` (5; 2 dark).
   - Bursts: WaterSplash `BowSplash` (14) at the bow and `BladeSplash` (12) at the blade.
   - **FOV kick:** the race FOV `RaceFov` (72) plus `FovKickDegrees` (4), decaying over `FovKickSeconds` (0.3), never above `FovMax` (80).
3. **Wind.** A client-local emitter `ClientFx.Games.Regatta.Wind`, `WindAheadStuds` (10) ahead of the camera, shows `Assets.Fx.RaceWind` streaks (`Assets.Fx.GustStreaks` without it).
   - The streaks fly past toward the camera at `WindStreaksPerSecond × clamp(ownSpeed / (StrokeStuds / RingSeconds), 0.3, 1)` (8 at most).
   - CountryGust plays at GO.
4. **The rivals paddle.** `FairRules.racerProgress` (open) draws a racer as `CourseStuds × S(x)` with `S(x) = x + RacerSurge × sin(2πn·x)/(2πn)`, where x = elapsed/pace and n = round(CourseStuds/StrokeStuds) = 27.
   - It is monotone, surges once a stroke, and reaches the line at exactly its pace (the server still places racers by pace).
   - `paddleRhythm` (lines 604-625) swings a racer's paddle and lifts its bow at each stroke start (period pace/27).
   - Other players' boats surge from their eased 5-Hz Progress, as shipped.
5. **"Final sprint!"**: once the own boat passes `FinalSprintShare` (0.75) of the course.
   - The callout is `GameGui.Panel.Regatta.Callout`: pop, held `CalloutSeconds` (1.2), with copy RaceFinalSprint.
   - The FOV base rises `FovSprintDegrees` (4); wind runs at its maximum; CountryGust plays.
   - Hook `RaceCallout`.
6. **FairPlay owns the FOV.** A game's new optional handler `fov: (() -> number?)?` is applied in `renderCamera` (lines 1154-1173) while scripted. FairPlay keeps the round start's FieldOfView, eases back to it with the camera, and sets it in `finishEnd`.
7. **Comfort.** With `GuiService.ReducedMotionEnabled` (read through pcall, as StallCat does): no FOV kick, no chase lag (a fixed chase), wind at half. Nothing flashes, and the FOV pulse is 1.25 Hz.

**R3 (SHOULD):**
- **Wake.** An attachment at each drawn boat's stern (pivot − forward × 4.5, at the water) emits `Assets.Fx.BoatWake`: the own boat at `min(WakeOwnRate 16, speed × 4)`; others at `WakeOtherRate` 5 within `WakeWithinStuds` 80.
- **Callouts**, at most one per `CalloutGapSeconds` (1.0); a lost place gets no callout (the PlaceLabel just changes):
  - RacePassed "You passed {name}!": the own boat ahead of a racer's mean progress by `PassGapStuds` (1.5) for `PassHoldSeconds` (0.4), once per racer per race; {name} is the racer's FairFolk name;
  - RaceLeading "You're in front!": first place `LeadAfterSeconds` (3) after GO, once;
  - RacePhotoFinish "Photo finish!": the own finish within `PhotoFinishSeconds` (0.3) of another lane's.
- **Drums and crowd.**
  - `Audio.RegattaDrums` loops from GO to the own finish, 2D; volume `DrumVolume` {0.12 → 0.3} and speed `DrumSpeed` {1.0 → 1.12} by own progress, at the maximum in the final sprint.
  - `Audio.RegattaCrowd` loops 3D at the FinishBanner; volume `CrowdVolume` {0.05 → 0.3} by the leading boat's progress², swelling at the own finish.
  - Both are the GM's licensed picks; a key without a take plays silent.
- **The finish cam.** At the own finish the camera swings to the banner's side (`FinishCamSideStuds` 12, `FinishCamUpStuds` 4) for `FinishCamSeconds` (1.5), looking at the boat crossing, then holds. The result card comes Fair.ResultAfterSeconds after its row, as shipped.
- **The banner sway.** `FinishBanner.Banner` sways ±`BannerSwayDegrees` (2) at 0.5 Hz, client-local, while a race runs.
- **The finish** keeps Claps and Confetti (40) at the banner, and the PlaceLabel's pop.
- **H1 (COULD):** HapticService Small motor at `HapticStrength` 0.4 for `HapticSeconds` 0.08 on a good stroke, gamepad only, when supported.

**Budgets:** the worst-case race (six boats) is own wake 16 + 5 × 5 + wind 8 = 49 per second, plus bursts, within the 60/s phone line. Parts: 0 (emitters and attachments).

**Proof:** D48 (feel) and D44 (numbers).

### 4.6 A1 — gestures core (dark; MUST, never holds R-B) and A2 (SHOULD)

**`Client.Gestures` (new ModuleScript) makes the local character act out its interactions.**
- **Client only.** No remote. Tracks played on the character's own Animator by its owner replicate to the server and every client, so others see each gesture; the root's hop and climb replicate as normal movement.
- **No uploads:**
  - the emotes use Roblox's default R15 ids, which the NPCs already load here (`Balance.PlayerAnimations`);
  - the climb and jump use the character's own `Animate.climb.ClimbAnim` and `Animate.jump.JumpAnim`, so avatar packs apply, with default-id fallbacks.
- Nothing is ever played on another player's character.

| Moment | Who calls | Track | Faces | Notes |
|---|---|---|---|---|
| **Say hello (A1)** | FolkTalk.talkTo, once the request is taken (line 710 area) | Wave | the person's head | the folk answer with their line or wave, as shipped |
| **Climb onto a tall seat (A1)** | PropLife, phase Climb: a rise of `Gesture.ClimbFromStuds` (2.0) or more (the Hub stacks) | the character's climb | the seat (−look) | the root rises from the approach to the seat's front edge top, `ClimbOffStuds` (0.6) out, over `ClimbSeconds` (0.45); then the Hop turns it to face `look` and settles it on the pose |
| **Hop onto a low seat (A1)** | PropLife, phase Hop | the character's jump (one-shot) | `look` | then Seated: the Animate's own sit |
| Pat a cow (A2a) | PropLife.use Cow (5.1 H) | Point | the cow's head | the cow turns and nods (5.1) |
| Splash at the pond (A2a) | PropLife.use Pond | Laugh (Cheer if Laugh fails W0's check) | the water | the ducks scatter (5.1) |
| Cheer a race (A2a) | Regatta.cheer, once Fair_Cheer is sent | Cheer | PondCentre | the CheerPuff shows to everyone (5.1) |
| The ride's hop (A2a) | PropLife.startRide | jump | the RideSpot's facing | — |
| Tend the Prize (A2b) | Season.tend, after Season_Tend fires (line 373) | Point | the bed's soil centre | — |
| Water a plot (A2b) | ActionBubble.water, after Garden_Water fires (line 761) | Point | the slot's soil centre | — |
| Wave back (A2b) | a FairFolk reaction "Wave" (FairFolk line 1230: `if wave(person, now) then sayNotice(person, REACT_WAVE) end`; FolkTalk ignores unknown kinds) | Wave | the person's head | only when standing still and idle (no move input) for `WaveBackIdleSeconds` (1.0), within `WaveBackWithinStuds` (15), once per person per session, `WaveBackEverySeconds` (20) apart |

**API:**
- `Gestures.play(id, toward?) -> boolean`, for a `Content.Gestures` row.
  - It turns the root's yaw toward `toward` over `Gesture.TurnSeconds` (0.2) when the row `faces`.
  - It then plays the row's track at Action priority, fading `FadeSeconds` (0.15), held at most the row's `holdSeconds`.
  - It returns false, and plays nothing, when:
    - 5.2 is dark;
    - the player is seated, in a round or a moment (`ClientState.busy`), or dead;
    - the same id ran within `RepeatSeconds` (4);
    - the root is still moving faster than `StillSpeed` (1 stud/s) after `StartWaitSeconds` (0.6).
- `Gestures.track(name) -> AnimationTrack?`: the character's own Animate slot, else `PlayerAnimations[name]`, loaded once per character. PropLife uses it for the climb and jump.
- `Gestures.stop(reason)`, `Gestures.moveInput() -> boolean`, `Gestures.onRender(dt)`, `Gestures.init(games)`. Hook: `Gesture` ("" or the playing id).

**What cancels:**
- A move input past `MoveDeadzone` (0.1), a jump, `Humanoid.Sit`, FreeFall, a round or moment starting, death or respawn: the track fades out within 0.15 s.
- A new gesture replaces the last.
- **In the sit flow:** a move or jump cancels the walk; nothing cancels the climb or hop (0.6 s or less) except a respawn; once seated, a jump, or a move after the grace, stands up (shipped).
- The Animate script's own animations take over when a gesture stops.

**Content.Gestures rows (new content is a row):**

| id | track | faces | holdSeconds |
|---|---|---|---|
| hello | Wave | true | 2.0 |
| pat | Point | true | 1.4 |
| splash | Laugh | true | 1.6 |
| cheer | Cheer | true | 1.8 |
| tend | Point | true | 1.2 |
| water | Point | true | 1.2 |

**Proof:** D47.

### 4.7 P1 and P2 — the carried polish (lit at install)

| Item (source) | Owner | Fix | Site | Tier |
|---|---|---|---|---|
| The pull teaches nothing (256 #1, 259) | luau-scripter | During the countdown of a round, while `Best_pull` is absent, `Panel.Pull.GoalLabel` reads PullHowTo "Hold to rev · keep the needle in the green". Likewise KiteHowTo "Slide to keep your kite in the green wind" (no Best_kite) and RaceHowTo "Tap Paddle as the ring turns green" (no Best_regatta) | TractorPull.goalLine, KiteHill.goalLine, Regatta.goalLine | M |
| The dial reads only as a colour (259 E) | experience-designer (build `GameGui.Dial.Word`, a TextLabel under the dial, 14 px or more); ui-designer (`Needle.Bar` 1.6× wider); luau-scripter | Word by the displayed needle: DialMore "More!" below the band, DialGood "Good!" in it, DialHot "Too much!" at RedFrom or above, DialSpin "Wheel spin!" while stalled; each word holds `Pull.DialWordHoldSeconds` (0.3) at least | TractorPull.renderDial | M |
| What a punch is and whether one was earned (256 #2, 259 J) | luau-scripter | When a round's mark did not clear and today's punch is open, the PunchLine shows the game's `Text.SignClear_<id>` ("A full pull for a punch"). After a punch, GoalPicker spotlights the card on the chip for one hold (`GoalPicker.spotlightCard()`, called from FairCard.notePunch; a tap opens it) | FairPlay.renderPunchLine (lines 1312-1333), GoalPicker, FairCard | M |
| The card's 150 ft against the panel's 50 ft (256 #3, 259 10) | luau-scripter | While the pull's result shows, FeetLabel shows the total and PullLabel PullTotal "Total of {n} pulls" | TractorPull.onResult | M |
| The best line before it updates (259 10) | luau-scripter | `FairPlay.showResult` clears the panel's goal line (`setLine("")`), so no stale "best 145 ft" sits beside a new 150 | FairPlay.showResult (line 1400) | M |
| The card strip opens on three of five tiles (253 #2, 255 #5) | luau-scripter | `openPanel` sets `Panel.Games.CanvasPosition` so the first unpunched enabled tile is whole on screen | FairCard.openPanel (lines 901-919) | M |
| The kite is a 40-px speck (255 #3) | luau-scripter | The own kite is scaled (ScaleTo when the need changes by 5 % or more) so its height on screen is at least `Kite.MinScreenShare` (0.06) of the viewport; others' kites unchanged (backdrop rule) | KiteHill.drawKites / kiteFrame | M |
| The round chip covers the coin counter's end (255 #4) | ui-designer | Shift or narrow `GameGui.Panel` layouts' `PanelPosition` and `PanelSize` (Pull, Kite, Regatta, Guess) about 40 px clear of the purse, still clear of the Slider column, at 844x390 and 667x375 | GameGui attributes | L |
| The Slider's knob near Leave (259 14) | ui-designer | Re-measure on both phones; no change at 8 px clear or more | — | L |
| "Punched · 150" wraps (250 #4) | luau-scripter | `FairCardTilePunched` becomes "{mark}" alone (the Tick already says punched) | Content | L |
| Leave touches the bag badge (250 #5) | luau-scripter | Hud hides the BagButton's badge while a fair round shows | Hud | L |
| The punch card shows 40 px before its slide (250 #6) | ui-designer | `CardGui.Punch` FromPosition X −0.52 | CardGui | L |
| #88 the evening chip says nothing (250 #1) | experience-designer (build the `HudGui.EventChip.Reason` tag, the RoundMarker.Caption pattern, hidden); luau-scripter | `FairEvents.renderChip` writes EventLook "More {look} pumpkins" | FairEvents | L |
| The stall opens on a walk-past (256 #4) | luau-scripter; ui-designer (the "5 seeds →" hint) | Opens only after the player stands within `Stall.OpenStuds` for `Stall.OpenStillSeconds` (0.5) | Stall | L |
| Sitters' legs inside a seat | world-builder | A seated capture on each of the 21 SitSpots; move a mark toward its front edge where the shins sit inside the seat | d5-23 rows | L |
| 250 #7 "Peanut Pump..." at 360 pt | — | accepted (below the phone contract) | — | — |
| #44 the podium plates | — | not in 5.2 (section 2.4) | — | — |

## 5. Script Modifications

Each entry is CURRENTLY / CHANGE / READS / EDGE CASES. Scripts not named here are unchanged, among them: Main, FairRoundService, RegattaService, TractorPullService, KiteService, ContestService, DucklingService, PlayerData, PlayerSchema, MonetizationService (still the one ProcessReceipt) and GardenService.

**Balance (ReplicatedStorage.Shared.Config.Balance)**
- CURRENTLY: 1,194 lines; the DROP51 switch.
- CHANGE:
  - W1a: the DROP52 switch, Fair.Drop52Enabled and Drop52Open, the lit Prop rows (4.2).
  - W2: the Regatta, Guess, Gesture, PlayerAnimations, Kite, Pull, Stall and Audio rows of section 6.4.
- READS: RunService and its own attribute DevD52Dark. It requires nothing.
- EDGE CASES: a dark VM sees exactly 5.1's values; the attribute is never read live.

**Content**
- CURRENTLY: requires Balance; FairGames, FairRacers, Text, Copy, Attributes.
- CHANGE:
  - the FairGame type gains `bestKey: string?` and `bestCarry: number?`;
  - the regatta row's marks, bestKey and bestCarry, and FairRacers' paces, by Drop52Open;
  - Text.SignRacers by Drop52Open;
  - a new `Gestures` table and type;
  - the Copy and Attributes of section 6.4.
- EDGE CASES: dark values are the shipped ones, so FairRules.configProblems holds in both states.

**FairRules**
- CURRENTLY: pure; glide Quad Out; racerProgress eased constant speed; guessCropFor by day.
- CHANGE:
  - glide by GlidePower (by multiplication);
  - racerProgress's open surge;
  - `guessCropForRound(day, roundEndsAt)`;
  - the configProblems lines of 4.3 and 4.4;
  - the header.
- READS: Balance.Regatta, Guess, Contest; Content.
- EDGE CASES: GlidePower 2 is bit-identical to the shipped curve; a non-finite elapsed gives 0.

**FairCardService**
- CURRENTLY: bests under `bests[gameId]` (lines 424, 907-914, 941, 963, 1163-1168).
- CHANGE: `bestKeyOf(row)` and `keptBest(bests, row)` (the carry, `math.ceil(old × bestCarry − 1e-9)`) at those five sites.
- READS: Content.FairGames.
- EDGE CASES:
  - bestKey nil (dark, and every other game) behaves as today;
  - a profile with only `bests.regatta` publishes the carried value;
  - an unwritable profile still shows the mark (as built).

**GuessService**
- CURRENTLY: one draw per UTC day; `kept.day == today` refuses.
- CHANGE (open): as 4.3 (Draw.roundEndsAt, the hold, guessWindow, onGuess, showStand, configProblems).
- READS: ContestEndsAt and ContestStartsAt, Guess.HoldSeconds and MinRevealSeconds.
- EDGE CASES:
  - ContestEndsAt absent: the stand stays shut, as built;
  - a boot inside a hold draws the current round at once;
  - a pending guess from another server blocks until its weigh-off;
  - a reveal still not recorded retries each pass (as built).

**SeasonService** (lit): CHANGE: `buildPrize` FaceFit branch (4.1). EDGE CASES: an old union swaps as before.

**Client.GrowerBeds** (lit): CHANGE: `build` FaceFit branch (4.1). EDGE CASES: no Assets.LanternFaces means the Jack face, as built.

**Client.PropLife**
- CURRENTLY: sit = MoveTo the mark within 2 studs; the ride's hop.
- CHANGE:
  - lit: the Walk / Hop / Seated flow, `hopFrame` shared with the ride, the SitPhase hook;
  - dark: the Climb phase and the climb and jump tracks (A1), and the pat, splash and ride gestures (A2a).
- READS: Balance.Prop and Gesture; Gestures.track.
- EDGE CASES:
  - a blocked approach hops from the stall point;
  - the fair closing or 5.1 dark ends a ride as shipped;
  - a respawn mid-hop ends it with no move.

**Client.GuessStand**: CHANGE (open): 4.3. EDGE CASES: a reveal for a guess from another server or round shows in words only (as built).

**Client.FairCard**: CHANGE: tileStatus (G1, open); the openPanel scroll (P1); the tile copy (P2).

**Client.Regatta**: CHANGE (open): 4.5 (`cameraNow`, `onStroke`, `paddleRhythm`, `drawBoats`, `drawPanel`, `updateRound`, `finishMoment`, `cheer`; the `fov` handler; hooks RaceCam and RaceCallout). EDGE CASES: a spectator gets none of it; Again returns to the dock frame.

**Client.FairPlay**: CHANGE:
- the optional `fov` handler and its restore (R2);
- `showResult` clears the line (P1);
- `renderPunchLine`'s goal branch (P1).

**Client.Sfx**: CHANGE: GROUP_OF gains RegattaDrums and RegattaCrowd (World) (R3).

**Client.Gestures (new, about 350 lines)**: 4.6. Depends on Balance, Content and ClientState. Called by FolkTalk, PropLife, Regatta, Season and ActionBubble.

**Client.FolkTalk**: CHANGE: talkTo's wave (A1); the "Wave" reaction handler for the wave-back (A2b).

**Client.FairFolk**: CHANGE: one line at line 1230 (REACT_WAVE) (A2b).

**Client.Season / Client.ActionBubble**: CHANGE: the tend and water gestures (A2b).

**FairClient**: CHANGE: `optionalModule("Gestures")`, initialised after FairPlay with `folders.Games`; its render step right after PropLife and its second step with PropLife's (A1).

**Client.TractorPull, Client.KiteHill, Client.GoalPicker**: CHANGE: P1. **Client.Hud, Client.FairEvents, Client.Stall**: CHANGE: P2.

## 6. Data Flow and Config (new and changed rows only)

### 6.1 Remotes

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Fair_Guess (changed while open) | RemoteEvent | C→S | notch (whole 0..Guess.MaxNotch) | As built:<br>- RateLimiter "Fair_Guess" (1 s);<br>- a whole notch in range;<br>- PatchIndex > 0;<br>- PlayerData.canWrite;<br>- FairCardService.isOpen();<br>- not isPaused();<br>- within the guess row's reachStuds (16) of the GuessAnchor.<br>**Open:**<br>- the pumpkin on show is this weigh-off round's (`_draw.roundEndsAt == ContestEndsAt`, not in its hold);<br>- `now + MinRevealSeconds ≤ its round end`, which falls before the next 00:00 UTC (season clock);<br>- no guess waiting for its reveal (`fair.guess.revealAt == 0`).<br>**Dark:** also no guess today, as live | ONE PlayerData.update: `fair.guess = { day = today, lbs = notch × StepLbs, trueLbs = the draw's, revealAt = its round end }`; GuessDay and GuessRevealAt; Analytics GuessMade |
| Fair_Input | RemoteEvent | C→S | unchanged | unchanged (RateLimiter 0.08 s, kind and value by Content.FairInputs, in a round of that game, stamped) | a stroke's distance and glide are Balance's (R1) |

**Unchanged:** Fair_Start, Fair_Leave, Fair_Cheer, and Ui_Notify (row 35 GuessReveal now arrives at each weigh-off). No new remote: there are still 15 RemoteEvents and 15 literal FireServer sites.

### 6.2 Attributes (one writer each)

| Attribute | On | Writer | Value |
|---|---|---|---|
| GuessRoundEndsAt (new, open) | ReplicatedStorage | GuessService | os.time of the weigh-off that weighs the pumpkin on show |
| GuessShownLbs (new, G2) | ReplicatedStorage | GuessService | the weighed pumpkin's lbs during its hold; nil otherwise |
| Best_regatta (changed source, open) | Player | FairCardService | `bests.regatta2`, or the carry |
| FaceFit (new) | Templates and Assets LanternFaces unions | world-builder (static) | "Surface" |
| DevD52Dark (new, Studio only) | the Balance ModuleScript | the GM in Edit | true darkens 5.2; the preflight removes it |
| SitPhase, Gesture, RaceCam, RaceCallout (new client hooks) | Workspace.ClientFx.Games | PropLife, Gestures, Regatta | test hooks |

### 6.3 Server-to-client pushes

None new.

### 6.4 Config

**Balance (new and changed rows):**

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Fair.Drop52Enabled | boolean | false; R-B's last write sets true | Balance, preflight | the release switch |
| Fair.Drop52Open | boolean | Drop52Enabled, or Studio without DevD52Dark | every 5.2 site | one load-time truth per VM |
| Prop.SitApproachStuds / SitArriveStuds / SitHopFromStuds | number | 1.25 / 1.0 / 5.5 | PropLife | B1 (lit) |
| Prop.SitStallSeconds / SitStallStuds | number | 0.4 / 0.25 | PropLife | a blocked walk hops from where it stopped |
| Prop.SitHopSeconds / SitHopPerStudSeconds / SitHopArcStuds / SitWalkOnStuds | number | 0.35 / 0.05 / 1.0 / 0.8 | PropLife | the hop |
| Prop.SitWalkSeconds | number | 3 → 4 | PropLife | the walk to the front is longer |
| Prop.SitReachStuds | — | removed | — | replaced by Arrive and HopFrom |
| Regatta.StrokeStuds / StrokeGlideSeconds | number | open 2.25 / 0.75; dark 1.28 / 0.6 | FairRules, Regatta | R1 |
| Regatta.GlidePower | number | open 3; dark 2 | FairRules | the lunge |
| Regatta.OldBestScale | number | 0.5655 | Content (bestCarry) | the carry |
| Regatta.RacerSurge | number | 0.85 | FairRules | the racers' strokes |
| Regatta.ChaseBackStuds / ChaseUpStuds / ChaseLookAheadStuds / ChaseLookUpStuds / ChaseLagSeconds | number | 14 / 6.5 / 10 / 1.5 / 0.22 | Regatta | R2 camera |
| Regatta.RaceFov / FovKickDegrees / FovKickSeconds / FovSprintDegrees / FovMax | number | 72 / 4 / 0.3 / 4 / 80 | Regatta | R2 kick |
| Regatta.SurgeDegrees / BowSplash / BladeSplash | number | open 5 / 14 / 12; dark 2 / 8 / 10 | Regatta | R2 surge |
| Regatta.WindStreaksPerSecond / WindAheadStuds / FinalSprintShare / CalloutSeconds / CalloutGapSeconds | number | 8 / 10 / 0.75 / 1.2 / 1.0 | Regatta | R2 |
| Regatta.WakeOwnRate / WakeOtherRate / WakeWithinStuds | number | 16 / 5 / 80 | Regatta | R3 wake |
| Regatta.PassGapStuds / PassHoldSeconds / PhotoFinishSeconds / LeadAfterSeconds | number | 1.5 / 0.4 / 0.3 / 3 | Regatta | R3 callouts |
| Regatta.DrumVolume / DrumSpeed / CrowdVolume | {number} | {0.12, 0.3} / {1.0, 1.12} / {0.05, 0.3} | Regatta | R3 sound |
| Regatta.FinishCamSeconds / FinishCamSideStuds / FinishCamUpStuds / BannerSwayDegrees | number | 1.5 / 12 / 4 / 2 | Regatta | R3 |
| Regatta.HapticStrength / HapticSeconds | number | 0.4 / 0.08 | Regatta | H1 |
| Guess.HoldSeconds | number | 20 | GuessService, GuessStand | G1's hold (MinRevealSeconds 30 now closes guessing before the weigh-off) |
| Gesture.TurnSeconds / FadeSeconds / MoveDeadzone / StillSpeed / StartWaitSeconds / RepeatSeconds | number | 0.2 / 0.15 / 0.1 / 1.0 / 0.6 / 4 | Gestures | A1 |
| Gesture.ClimbFromStuds / ClimbSeconds / ClimbOffStuds | number | 2.0 / 0.45 / 0.6 | PropLife | A1 climb |
| Gesture.WaveBackWithinStuds / WaveBackIdleSeconds / WaveBackEverySeconds | number | 15 / 1.0 / 20 | Gestures | A2b |
| PlayerAnimations.Wave / Cheer / Point / Laugh / Climb / Jump | number | 507770239 / 507770677 / 507770453 / 507770818 / 507765644 / 507765000 | Gestures | Roblox default R15. Laugh, Climb and Jump are verified at W0; Climb and Jump are fallbacks behind the character's own Animate slots |
| Kite.MinScreenShare | number | 0.06 | KiteHill | P1 |
| Pull.DialWordHoldSeconds | number | 0.3 | TractorPull | P1 |
| Stall.OpenStillSeconds | number | 0.5 | Stall | P2 |
| Audio.RegattaDrums / RegattaCrowd | AudioRow | the GM's licensed picks, looped; absent without a take | Sfx, Regatta | R3 |

**Content (append only):**
- **FairGame type:** `bestKey: string?`, `bestCarry: number?`.
- **FairGames regatta row:**
  - `marks = if Balance.Fair.Drop52Open then { 279, 249, 224 } else { 499, 439, 399 }`;
  - `bestKey = if open then "regatta2" else nil`;
  - `bestCarry = if open then Balance.Regatta.OldBestScale else nil`.
- **FairRacers paceSeconds:** open 22.0 / 24.5 / 26.0 / 27.5 / 30.0; dark 39.0 / 43.5 / 46.0 / 49.0 / 53.0.
- **Text.SignRacers:** open "Mabel 22 s · Theo 24.5 s · Rosie 26 s · Fern 27.5 s · Bert 30 s"; dark as shipped.
- **Gestures:** type `{ id: string, track: string, faces: boolean, holdSeconds: number }`, with the six rows of 4.6.
- **Copy:**
  - the race: RaceFinalSprint "Final sprint!", RacePassed "You passed {name}!", RaceLeading "You're in front!", RacePhotoFinish "Photo finish!", RaceHowTo "Tap Paddle as the ring turns green";
  - the pull and kite: PullHowTo, KiteHowTo, PullTotal "Total of {n} pulls";
  - the dial: DialMore "More!", DialGood "Good!", DialHot "Too much!", DialSpin "Wheel spin!";
  - the stake: StakeWeighIn "Weighed in {time}", StakeNext "New pumpkin in {time}", StakeWeighed "It weighed {lbs} lbs!";
  - GuessHowTo (open) "One guess per pumpkin · weighed at every weigh-off";
  - FairCardTilePunched "{mark}" (P2).
- **Attributes:** FaceFit, DevD52Dark, GuessRoundEndsAt, GuessShownLbs, SitPhase, Gesture, RaceCam, RaceCallout.

**Data:** schema v4 with no shape change. `bests` is a whole map, and "regatta2" is a new key, as 5.1 added "pull" and "kite". No migration.

## 7. Existing system interactions

| System | How 5.2 touches it | Edge cases |
|---|---|---|
| FairCardService (bests, card, pennants) | the regatta's bestKey and carry; G1's more frequent guesses | the punch stays once a day, pennants once ever; a rollback ignores regatta2 |
| ContestService (the weigh-off) | G1 rides on its published ContestStartsAt and ContestEndsAt; nothing in ContestService changes | a weigh-off card and a guess reveal at one bell queue as shipped (the notice waits for the card) |
| RegattaService | unchanged code; results follow FairRules and Balance | servers on old builds keep 1.28-stud boats until "Restart servers" |
| FairPlay (rounds, camera, result) | the `fov` handler; the result line; the punch-goal line | FOV restored on Done, Leave, respawn and a fair close |
| PropLife (seats, ride, react) | B1's flow; A1's climb; A2's gestures | inputs ignored only during the hop or climb (0.6 s or less) |
| FairFolk and FolkTalk | the wave on Say hello; the "Wave" reaction | FolkTalk ignores unknown kinds; no line changes |
| SeasonService and GrowerBeds (faces) | FaceFill kept; lantern in the template frame | Halloween week only; an old union still works |
| PlayerSchema and PlayerData | untouched | `bests.regatta2` is a whole number; `fair.guess` keeps its fields and meaning |
| MonetizationService | untouched; still the one ProcessReceipt | nothing sold, no pass read in 5.2 code |
| Analytics | untouched (20 custom events) | GuessMade counts more often |

## 8. UI and FX for the experience-designer (build mode, all hidden; then the handoff)

**Rules:**
- Scale sizing; 44 px targets; 14 px text at 844x390 and 667x375; CoreUISafeInsets.
- No TextBox; nothing that looks like gambling.
- Never change a shipped GUI's size or position, except the L items the ui-designer owns.

| Path | What | Read by |
|---|---|---|
| `StarterGui.GameGui.Panel.Regatta.Callout` (+ `PopScale`) | a Luckiest Guy line under the Standings strip, "Final sprint!" at its widest; Visible false | Regatta (R2) |
| `ReplicatedStorage.Assets.Fx.RaceWind` | ParticleEmitter template: thin cream streaks, Lifetime 0.4-0.6, Speed 30-40 along the attachment's −Z, Rate 0, Enabled false | Regatta (R2) |
| `ReplicatedStorage.Assets.Fx.BoatWake` | ParticleEmitter: flat foam quads on the water, Lifetime 1.0-1.4, Size 0.6 → 1.4, Transparency 0.3 → 1, Rate 0, Enabled false | Regatta (R3) |
| `ReplicatedStorage.Assets.Ui.StakeGui.TimeLabel` | a 14 px or larger line under the "?" card; Visible false | GuessStand (G1) |
| `StarterGui.GameGui.Dial.Word` | a TextLabel under the dial's foot, clear of the BigButton (243b 2.3's measured gap) | TractorPull (P1) |
| `StarterGui.HudGui.EventChip.Reason` (+ Cord, Shadow, Face, CaptionLabel, PopScale) | the hanging tag of 250 #1, 172 × 29 px (two lines for "Jack-o'-Lantern") | FairEvents (P2) |

**Look calls (W3-W4 captures):**
- the chase camera's numbers at both phones (the own boat within the middle third, both neighbours in frame);
- the FOV kick's feel;
- the climb path on a Hub stack (no limb inside the bale at the top);
- the wind's density.

## 9. Build order and waves

| Wave | Who | What | Why first |
|---|---|---|---|
| W0 (Mon 26 Oct) | GM | File this report.<br>Board line "Not yet".<br>Rename the old Drop 5.2 (v5 saves) to 5.3 in state.json and HQ.<br>Pick and verify RegattaDrums and RegattaCrowd (licensed library, preload Success, `content/assets.json` verified).<br>In one play window of 2 minutes or less, LoadAnimation and Play 507770818, 507765644 and 507765000 on a player's Animator, recording loaded or failed; a failed id switches its row (splash → Cheer; climb and jump → the Animate slot only).<br>Add the animation ids to `content/assets.json` verified (C3) | the picks feed W2 and W3 |
| W1a | luau-scripter A | The switch hunk, one non-yielding chunk: Balance's DROP52 lines, Fair rows and the lit Prop rows; Content's new Attributes names | nothing 5.2 lands before it |
| W1b | luau-scripter A, then world-builder | F1: SeasonService and GrowerBeds' FaceFit branch (one chunk), **then** `world/d52-01` (six unions, six copies, the undo) | code first (rule 5) |
| W1c (parallel) | luau-scripter B | B1: PropLife's lit flow | — |
| W1 end | luau-reviewer (lit lens); GM | Review of W1's hunks; mirror and mirror-gate; D42, D43, D45; playtester Test 8 (boot clean); preflight; **R-A ready message** | Halloween week |
| W2 (Wed 28 Oct) | luau-scripter A | Balance (Regatta, Guess, Gesture, PlayerAnimations, Kite, Pull, Stall, Audio), Content (rows of 6.4), FairRules, FairCardService | every config row lands before W3's client code |
| W2 (parallel) | luau-scripter B | GuessService, GuessStand (G1, G2), FairCard.tileStatus | — |
| W2 (parallel) | experience-designer (build) | Section 8's GUIs and FX, hidden; handoff with sizes and measures | W3 reads them |
| W2 end | luau-reviewer (server lens) | G1, R1, the carry | — |
| W3 (Thu 29 Oct) | luau-scripter A | Regatta (R2, R3, H1), FairPlay (`fov`, P1 lines), Sfx, TractorPull, KiteHill, GoalPicker (P1) | — |
| W3 (parallel) | luau-scripter B | Gestures (new), PropLife (A1, A2a), FolkTalk, FairFolk, Season, ActionBubble, FairClient; Hud, FairEvents, Stall (P2) | — |
| W3 (parallel) | ui-designer; world-builder | The L layout items; the seat leg check | — |
| W3 end | luau-reviewer (client lens); GM | Reviews; the cut decisions (2.3) | — |
| W4 (Fri 30 Oct) | GM and agents | Mirror and gate.<br>The ui-designer finisher (the phone sweep of every new element).<br>Playtester 8/8 (section 15).<br>Drills D44-D49 and the re-runs.<br>The walkthrough; captures for both regatta directions; blind play; fresh eyes.<br>**The board v1 "Not yet"** (section 14) | — |
| W5 | GM | Aiden's picks applied (a reviewed config swap only).<br>Then **one Edit chunk**: helpers out, every Dev* attribute cleared (DevD52Dark included), and last `DROP52_ENABLED = true`.<br>Then the mirror, mirror-gate, the read-only preflight and census, and the **ready message** | — |

**Studio is shared with Aiden's video session (DevPlayLock).**
- **Edit-mode writes (W1-W3)** need Studio in Edit. While a play session holds `DevPlayLock`, the agent waits (polling every 5 minutes) and does paper or review work meanwhile. It never stops, joins or alters another holder's session.
- **Each play window (drills, captures, walkthrough):**
  1. Read DevPlayLock; it must be nil.
  2. Assert the place.
  3. Record every Dev* attribute present. Aiden's filming may leave DevD51Dark (inert once 5.1's switch is true) or DevD52Dark.
  4. Set our lock and only the attributes the session needs.
  5. Run 5 minutes or less.
  6. In the next Edit call, restore exactly the recorded set, clear our lock, and scan for leftovers.
- If Aiden's session needs 5.2 dark for filming, he keeps DevD52Dark. Our drills then wait for a window, or ask the GM, who asks him.
- Team Create saves can catch attributes (v740). A Dev* attribute is inert live by design, and the W5 chunk clears them before R-B.

## 10. Part budget impact

| Line | Before | 5.2 | Cap |
|---|---|---|---|
| Map | 886 | **886** (+0) | 900 (hard limit 1,200) |
| Runtime Prize model | 5 parts | 6 in Halloween week (FaceFill + lantern) | 6 per pumpkin |
| Client-local | at most 210 (5.1's estimate) | +6 at most (the growers' FaceFill, Halloween week) | 290 |
| Per-frame movers | at most 86 | +0 (camera, emitters and attachments are not parts) | 86 |
| Emitters, worst race | — | 49/s plus bursts | 60/s |

The faces live in ServerStorage and ReplicatedStorage resources; the FX are templates. **Reserve:** 14 on the Map line.

## 11. Drills (solo Studio play under the DevPlayLock protocol, sessions of 5 minutes or less)

- **D42, the faces** (Edit and play, lit). PASS when:
  - **.1** In each of the six unions, a ray from z −6 toward +Z through each lit cell's centre, in the template frame, with only Body, Ribs, FaceFill and the union in the filter, first hits the union at z = −3.5 + 0.5·DEPTH − 0.02 (±0.01). The cell counts are 12, 12, 14, 12, 12 and 8.
  - **.2** No lit cell's front is more than 0.03 in front of the body's surface at its column.
  - **.3** A seeded Prize (DevSeasonClock in Halloween week, face 1..6) has `Face` (FaceFit "Surface") and `FaceFill`, the latter painted prizePalette.body and SmoothPlastic, at lbs giving 3, 10 and 20 studs.
  - **.4** A growers' giant with a face does the same (client).
  - **.5** JackGlow fires at `Face` on a pick.
  - **.6** With an old d4-31 union put back (the undo), the old swap still works.
  - **.7** Front three-quarter captures at the three sizes show no cell past the outline and no pit.
- **D43, the sit** (lit). PASS when:
  - **.1** For each of the 21 SitSpots, from 10 studs in front, left, right and behind: seated within SitWalkSeconds + 0.6 s, with Sit true, the root within 0.3 studs of the pose, and PropSeated equal to the SitGroup.
  - **.2** Stack03 seats from inside its guard's shadow (the stall rule).
  - **.3** A move input during the walk cancels, with Sit false and no pin.
  - **.4** A jump during the walk cancels.
  - **.5** Seated, a jump stands up; a move after the grace stands up.
  - **.6** The ride is unchanged (D38's figures).
  - **.7** No FireServer during any of it.
- **D44, the sprint** (open; FairTest and a Node model). PASS when:
  - **.1** A 0.80 rhythm from GO gives finishDs 210 (±1), place by the paces, Pennant_regatta 3.
  - **.2** The 4.4 table holds ±1 ds for 0.70, 0.85, 0.90, 0.95, rushed 0.60 and late 1.20.
  - **.3** Every steady rushed rhythm from 0.45 to 0.69 is slower than every good one.
  - **.4** 10,000 model runs at 0.80 ± 80 ms miss ★★★ in 1 % or fewer; a constant +200 ms changes no tier.
  - **.5** The carry: seeded `bests.regatta` 372 gives Best_regatta 211 at join. A 210 race writes `bests.regatta2` 210 (PeekStore), leaves `bests.regatta` 372, and reads "Personal best!". A 215 race keeps 210.
  - **.6** On the client, each racer's drawn bow reaches the line at its pace ±0.1 s and never moves backward.
- **D45, 5.2 dark** (DevD52Dark on Balance, both VMs). PASS when:
  - Drop52Open is false;
  - the regatta's 0.80 rhythm reads 371-372 ds with marks 499/439/399, Best_regatta read from `bests.regatta`, the dock camera (RaceCam "Dock" all race), and FieldOfView 70;
  - a second guess the same UTC day is refused;
  - `Gestures.play` returns false and no track plays on Say hello;
  - F1 and B1 work (they are lit);
  - Fair_* remotes behave as 5.1.

  Then clear the attribute.
- **D46, the guess per round** (open; DevContestRoundSeconds 120). PASS when:
  - **.1** A guess in round R is taken (GuessRevealAt = GuessRoundEndsAt), and a second in R is refused.
  - **.2** Guessing closes 30 s before R's end (GuessOpen false).
  - **.3** At R's end, row 35 arrives, the pumpkin stays for the 20 s hold with GuessOpen false (G2: GuessShownLbs = the weight), and then a new pumpkin is drawn (the round's crop, a new weight) with GuessOpen true.
  - **.4** A guess in R + 1 on the same UTC day is taken.
  - **.5** Only that day's first clearing reveal punches; the pennants pay once.
  - **.6** A seeded pending `revealAt` (another server's guess) refuses until it passes.
  - **.7** No guess whose weigh-off falls after 00:00 UTC.
  - **.8** The finale pause refuses.
- **D47, the gestures** (open). PASS when:
  - **.1** Each Gestures row plays its track (the client's Animator lists it), and the **server's** Animator lists the same AnimationId within 1 s (replication).
  - **.2** It faces its target within 0.25 s.
  - **.3** It stops within 0.2 s of a move input, a jump or a sit.
  - **.4** Nothing plays during a round, a moment, seated, or within RepeatSeconds.
  - **.5** The Hub stack shows SitPhase "Walk" → "Climb" → "Hop" → "Seated" with the climb track during Climb; a bench shows "Hop" with the jump track.
  - **.6** The wave-back fires at most once per person per session and never while moving.
  - **.7** No remote fires.
- **D48, the race's feel** (open; client). PASS when:
  - RaceCam reads "Swoop" in the countdown and "Chase" from GO;
  - the own boat stays in the middle third of the width all race, with both neighbours in frame at 844x390;
  - FieldOfView stays between 72 and 80, and is back to its pre-round value within 0.7 s of Done, Leave or respawn;
  - each good stroke lifts the bow 5° and bursts the sprays;
  - wind is at most 8/s and the total emitter rate at most 60/s with six boats;
  - RaceCallout reads "RaceFinalSprint" once, past 45 studs;
  - R3: passes are called once per racer, and drums and crowd play if their takes exist;
  - nothing changes faster than 3 Hz;
  - with ReducedMotion, no kick and no lag.
- **D49, the polish shipped.** One check per P1 or P2 item, against its row in 4.7 (for example, the dial's word changes on the needle with a hold of 0.3 s or more; the card opens with the first unpunched tile whole).
- **Re-runs:**
  - D19 (the regatta) dark;
  - D37 (the cheer) with the cheer gesture;
  - D38 (the ride) with the jump;
  - D41 (react) with pat and splash;
  - D20.5 and D21.4 (the signs' marks and results) after P1;
  - D24 (featured) unchanged.

  D25b (5.1 dark) is retired once 5.1's switch is true.

## 12. PLAY-TEST WALKTHROUGH

**Goal:** as a returning player on a 5.2-open server in Halloween week:
- see the Prize Pumpkin's lantern face sit on its body;
- climb onto a Hub hay stack and sit;
- wave hello to a fair person (the wave seen by the server);
- guess the mystery pumpkin's weight in two weigh-off rounds of one day;
- win the sprint regatta's three-star pennant with the chase camera.

**Proof** (read with `execute_luau`, `datamodel_type: "Server"`, within 5 seconds of the last step):
- `Players.<name>` attribute `Best_regatta` expected ≤ 224 (210 ± 1 for the 0.80 rhythm) and `Pennant_regatta` expected 3, both written by FairCardService. The profile then holds `bests.regatta2` = Best_regatta and `bests.regatta` = 372 (DevHooks PeekStore).

**Proof for each feel point:**

| Feel point | Proof | Expected |
|---|---|---|
| Faces | `Workspace.Runtime.Prize.Prize_<UserId>.Face` attribute FaceFit, plus a sibling `FaceFill` (SeasonService) | "Surface" |
| Sit | client hook `Workspace.ClientFx.Games.PropSeated`, and the SitPhase trace | "Stack01"; the trace includes "Climb" then "Seated" |
| Wave | the server's `Character.Humanoid.Animator:GetPlayingAnimationTracks()` | a track with AnimationId `rbxassetid://507770239` within 1.5 s of Say hello |
| Guess | `Players.<name>.GuessRevealAt` | equals the **second** round's `ReplicatedStorage.GuessRoundEndsAt`, with `GuessDay` 20754 both times (two guesses, one day) |
| Race feel | `RaceCam` | "Chase" from GO |
| Race feel | `RaceCallout` | "RaceFinalSprint" once |
| Race feel | the client's `workspace.CurrentCamera.FieldOfView` | between 72 and 80 during the race; 70 after Done |

**Prep** (GM, Edit; all removed at clean-up):
- `DevSeasonClock` 1793188800 (Wed 28 Oct 2026 12:00 UTC: day 20754, Halloween week, the Regatta featured, no evening);
- `DevContestRoundSeconds` 120;
- Memory mode;
- `DevSeedJson`:

  ```json
  {"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000},"bests":{"regatta":372},"season":{"id":1,"startDay":20750,"lbs":1800,"accruedDay":20753,"tendDays":3,"lastTendDay":20753,"tendsToday":1,"lastTendAt":1793102400,"face":1,"finaleAt":0,"finaleLbs":0}}
  ```

  If the seed path does not take the season block, plant and pick Face1 in play instead.
- **no** DevD52Dark on Balance;
- the helpers installed;
- RenderStepped above 0 checked just before play.

**Controls:**
- E: the focused offer's prompt (Sit, Say hello, Guess, Race). Space: jump.
- The in-round transport is the Studio-only `Workspace.ClientFx.Games.FairTest` (`execute_luau`, Client): `Fire("tap")`, `Fire("done")`, `Fire("leave")`.
- Buttons by path:
  - `PlayerGui.ActionGui.Bubble.Buttons.GameButton` and `.PropButton`;
  - `PlayerGui.ActionGui.TagHello.Button` or `PlayerGui.ActionGui.HelloFloat.Button` (Say hello);
  - `PlayerGui.GameGui.Panel.Guess.MinusButton`, `.PlusButton`, `.GuessButton`;
  - `PlayerGui.GameGui.Result.DoneButton`.
- `character_navigation` at speed 1.

**Hazards per zone:**
- `Workspace.Map.GlasshouseGarden`: the Mill Pond's water; wading is harmless.
- `Workspace.Map.Countryside.Middle`: the summit edge; a slip slides down unharmed.
- Every other zone: none. Dying is not expected anywhere.

**Steps** (solo, PatchIndex 1):
1. **Start play.** Within 18 s, LoadingPhase reads "Done".
2. **Server state.** Within 10 s:
   - `Balance.Fair.Drop52Open` true; `Balance.Regatta.StrokeStuds` 2.25; `Content.FairRacers[1].paceSeconds` 22;
   - `Best_regatta` 211 (carried);
   - `GuessRoundEndsAt` > 0.
3. **Faces.**
   - Read `Workspace.Runtime.Prize.Prize_<UserId>`: `Face` FaceFit "Surface", `FaceFill` present, model attribute Face 1.
   - Run D42.1's ray chunk on it.
   - Capture the front three-quarter view.
4. **Sit.**
   - Navigate to 10 studs in front of `Workspace.Map.Hub.Decor.HayBaleStack_01` (its seat faces +Z: stand at about (0, ground, −14)).
   - Press E.
   - Within 4.5 s expect SitPhase "Walk" → "Climb" → "Hop" → "Seated", PropSeated "Stack01", Humanoid.Sit true, and the root within 0.3 studs of the pose (Client).
   - Press Space: Sit false.
5. **Wave.**
   - Navigate within 8 studs of a fair person whose Say hello shows (find "Fern" with GameStateBridge.find; any Talk offer works).
   - Click Say hello, or press E.
   - Within 1.5 s: Client hook Gesture "hello", and the Server Animator lists 507770239.
6. **Guess 1.**
   - Navigate to `Workspace.Map.FestivalField.GuessStand.GuessSign`.
   - If GuessOpen is false, wait for it (60 s at most).
   - Press E. Click PlusButton 20 times, then GuessButton.
   - Within 3 s: GuessRevealAt = GuessRoundEndsAt, GuessDay 20754, and the stake's TimeLabel reading "Weighed in m:ss".
7. **Regatta.**
   - Navigate to `Workspace.Map.GlasshouseGarden.MillPond.RegattaSign` and press E.
   - Expect RaceCam "Dock", then "Swoop" in the countdown.
   - From `RaceStartsAt` (server time), `Fire("tap")` every 0.80 s, 28 times. Expect RaceCam "Chase" within 0.2 s of GO, FieldOfView 72-80, and RaceCallout "RaceFinalSprint" once.
   - Within 5 s of the own finish:
     - the own lane's FinishDs 210 ± 1;
     - `Best_regatta` 210, `Pennant_regatta` 3, CardHoles ≥ 1;
     - the result card showing.
   - Click DoneButton: within 1 s, FieldOfView 70 and CameraType Custom.
8. **Guess 2.**
   - Back at the stand: the first round has ended (row 35 shown; GuessRevealAt 0).
   - After the hold, GuessOpen is true and GuessRoundEndsAt has moved on.
   - Guess again as in step 6. Expect GuessRevealAt = the new GuessRoundEndsAt, and GuessDay 20754.
9. **Final reads** (the proof above), then stop play and run the clean-up.

**Abort if:**
- Drop52Open is not true within 20 s (DevD52Dark was left on);
- SitPhase is still "Walk" 5 s after E with the root pressed against the stack;
- GuessOpen does not return within GuessRoundEndsAt + HoldSeconds + 5 s;
- RaceCam is still "Dock" 2 s after GO;
- the camera is still Scriptable 5 s after Done;
- there is any error from Main, a Service, FairClient or a Client module.

## 13. Blind play and fresh eyes

**Blind play** (computer-player, no walkthrough, real input, no transport; 10 minutes or 30 rounds).
- It PASSes on Drop 3's gates plus one of:
  - (a) a regatta finished with a result card;
  - (b) a guess accepted;
  - (c) seated on a hay stack or bench by E.
- Informational: whether it noticed a gesture, the chase camera, or "New pumpkin in" at the stand.

**Fresh eyes** (a judge with no context):
- **Frames:**
  - the Prize's smile and wink faces at two sizes (front three-quarter);
  - the climb onto a Hub stack (approach, climb, seated);
  - the wave to a fair person;
  - the regatta mid-race (chase, both rivals beside), at the final sprint, and at the finish;
  - the guess stand in three states (open "Weighed in 6:10", closed "New pumpkin in 0:12", G2's "It weighed 640 lbs!");
  - the pull's dial with its word;
  - the kite at 300 ft;
  - a pull result with the punch-goal line;
  - the Fair Card opened (the first unpunched tile whole).
- **Questions:**
  - A. Is the main loop unclear?
  - B. Is the next goal unclear?
  - C. In the race frames, does the boat look fast? Does the race look close and exciting, and who are you racing?
  - D. At the guess stand, when can you guess again, and what happens at the weigh-off?
  - E. Do the character's moves (climbing on, waving, cheering) look natural or odd? Would a ten-year-old like them?
  - F. Does the lantern face look carved into the pumpkin, or stuck on?
  - G. Does anything look like gambling? In particular, does guessing at every weigh-off read as betting?
  - H. Is there pressure to pay or hurry?
  - I. Would an older teen or adult keep playing the regatta, and why?
  - J. What would most confuse a ten-year-old?
  - K. Would the race camera be comfortable to watch on a phone?
- **PASS needs** A no, B no, G no and H no, and C saying the race looks fast.

## 14. The board (experience-designer, board mode, W4; v1 "Not yet", v2 after the preflight)

**Should Aiden pick first?** Yes, for two directions. But the board does not hold the build:
- both regatta directions share all of R2's code and differ only in R1's config rows;
- the gestures are rows.

The board shows real Studio captures of both. His pick is a reviewed config swap in W5. With no answer, the build ships the recommended options, and his Alt+P after the board is his OK.

**It must show:**
1. **The regatta, A "Sprint" (recommended) against B "Same race, more show"**, both with R2's camera, wind and rivals:
   - per option, four frames: a stroke mid-lunge with the chase camera, the rivals beside, the final sprint, the finish;
   - a 15-s clip of each if the video pipeline can (tools/video);
   - the numbers table:

     | | A | B |
     |---|---|---|
     | A race | 21-25 s | 37-44 s |
     | Pennants | under 28 / 25 / 22.5 s | under 50 / 44 / 40 s |
     | Racers | 22-30 s | 39-53 s |
     | Your best of 38.5 s | becomes 21.8 s | stays 38.5 s |

   - "pennants you have stay yours".
2. **The gestures:** a frame per moment (wave, the climb's three frames, pat, splash, cheer, tend, water).
   - Ask: keep all, or name any to drop.
   - Splash: Laugh or Cheer?
3. **Information only:** the lantern face before and after (R-A may already be live); the guess stand's new rhythm (three frames).

## 15. Playtester manifest deltas

| Test | Must now find |
|---|---|
| 1 | 72 scripts (`Client.Gestures` new); 15 RemoteEvents; section 8's paths; six `Templates.LanternFaces` and six `Assets.LanternFaces` unions with FaceFit "Surface"; `ServerStorage.Undo52` |
| 2 | `--!strict`; byte-identical to the 5.1 release mirror except the modified list (section 5); PlayerSchema byte-identical; one ProcessReceipt; DROP52_ENABLED false until the last write; no pass or product read in 5.2 code |
| 3 | no new remote; Fair_Guess's handler holds the open rules (code read); one literal FireServer site per remote, unchanged |
| 4 | Map 886; Prize models 6 parts in Halloween week; the SitSpots unchanged in count (21) |
| 5 | 44 px and 14 px on every new element at both phones; no TextBox; nothing reads as gambling |
| 6 | Content.Gestures 6 rows with tracks in PlayerAnimations; FairRules.configProblems empty open and dark; the regatta row's bestKey "regatta2" open and nil dark; SignRacers matches the paces in both states; audio rows verified or absent |
| 7 | a six-boat race: server Heartbeat 20 ms or less; client emitters 60/s or less; movers 86 or less |
| 8 | clean boots open and dark (D45), in Halloween week, and across a weigh-off boundary (the guess hold) |

## 16. Risk Areas

- **HIGH: a few days against this scope.** Mitigation: the cut rule (2.3); R-A apart; two scripters on split files; A1 never holds R-B.
- **HIGH: a mid-build publish.** Mitigation: the switch, install rules 1-7, and lit items only as complete chunks.
- **MEDIUM: live records change meaning** ("my best went from 38.5 to 21.8 s"). Mitigation: the carry keeps bests comparable, pennants are kept, the old key is never written, the board asks first, and option B exists.
- **MEDIUM: the top tier under jitter with bigger strokes.** Mitigation: D44.4's 1 % bar, with the fallback of ★★★ under 23 s.
- **MEDIUM: the chase camera's comfort.** Mitigation: kick 4° or less, FOV 80 or less, ReducedMotion respected, fresh eyes K; every value is a Balance row (a kick of 0 turns it off).
- **MEDIUM: animation ids that do not load, or avatar packs.** Mitigation: W0's check, the character's own Animate slots first, verified fallbacks, and a row swap.
- **MEDIUM: a gesture fighting the sit pin or the Animate script.** Mitigation: Action priority, stop on Sit, PropLife owns the root in sit flows, D47.
- **MEDIUM: the guess's punch becomes easier with retries.** By design, as every other game allows retries; the prize stays once a day and the Economy table is unchanged.
- **LOW: F1 lands after Halloween.** It is still correct next October; R-A is the earliest publish.
- **LOW: mixed-build servers after Alt+P.** Old servers keep 1.28-stud boats and daily guesses; "Restart servers for updates" ends it. Bests never mix (different keys).
- **LOW: a blocked seat approach.** The stall rule hops from where the walk stopped.
- **LOW: the naming collision with the old Drop 5.2.** W0 renames it Drop 5.3.

## Mobile Checklist

- [ ] Every action has a touch path: E prompts as bubble buttons; the regatta's BigButton; gestures play from those same presses.
- [ ] UI is Scale-based with 44 px targets: the Callout, StakeGui.TimeLabel, Dial.Word and the EventChip tag are measured at 844x390 and 667x375.
- [ ] Parts are under budget: Map 886 of 900.

## WAITING ON AIDEN

- { "gate": "live_publish", "ask": "Drop 5.2 R-A, two fixes that ship on their own: the Prize Pumpkin's lantern faces sit on the pumpkin (no floating eyes or holes), and the hay bales and benches seat you instead of walking you into them. After the Game Master's ready message, press Alt+P, choose Restart servers for updates, and say 'published'. Every other 5.2 change stays off. Halloween week ends Mon 2 Nov 00:00 UTC, so sooner is better. Undo: restore the previous published version (saves unchanged).", "since": "2026-10-26" }
- { "gate": "live_publish", "ask": "Drop 5.2 R-B: the sprint regatta (bigger strokes, a chase camera, wind, rivals beside you, a final sprint), Guess the Weight at every weigh-off, your character waving, climbing and cheering, and the clarity polish. Once every gate passes, look at the board: pick the regatta (A Sprint recommended, or B same race) and the gestures. After the ready message, press Alt+P, choose Restart servers for updates, and say 'published'. Regatta bests carry over at x0.5655 (38.5 s becomes 21.8 s), and pennants you have stay yours. Undo: restore R-A's version (saves unchanged; the new regatta bests are kept apart and ignored there).", "since": "2026-10-26" }

No pricing, spending, questionnaire, universe or studio_ui gate is raised. The audio takes come from Roblox's free licensed library, and the animations are Roblox's default R15 ids, so there is no upload and no spend. The board's picks are design choices, not gates. Pumpkin Play's LATER live_publish entry stays as recorded, renamed Drop 5.3 (W0).

ARCHITECTURE COMPLETE