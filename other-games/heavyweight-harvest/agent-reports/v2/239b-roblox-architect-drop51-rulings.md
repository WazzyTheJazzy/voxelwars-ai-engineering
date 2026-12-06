# DROP 5.1 — Architecture Document
Cycle: giant-pumpkin v2, Drop 5.1, rulings on report 240 #1 and #2 (an addendum to delta 239, accepted as GM decision 88) | Studio: not provided (no Studio call made) | Report path: T-Interactive/games/giant-pumpkin/reports/v2/239b-roblox-architect-drop51-rulings.md (filed verbatim by the Game Master)
Architecture: reports/v2/239-roblox-architect-drop51-delta.md, read against mirror 7439f75 (TractorPullService, KiteService, FairRules' pull and kite rules, Balance Pull.* and Kite.*) and report 240 | Task: rule on 240 #1 (the pull loses full pulls to network jitter) and 240 #2 (a parked kite slider earns the punch) before wave 3
Task type: C-HYBRID | Genre: the live game's (Heavyweight Harvest, a cosy autumn pumpkin-growing fair; giant-pumpkin v2)
Feature: Drop 5.1 "The Tractor Pull and Kite Hill": two design rulings
HOOK: You can race a hollowed-out giant pumpkin across the Mill Pond, and every fair game you play punches your daily Fair Card toward a free prize.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle giant-pumpkin v2 drop 5.1 (report 239; these rulings change no loop, metadata or place structure)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 886 (hard limit 1200, Map line 900; actual before this cycle 868)

## Ruling 1 (240 #1, HIGH): publish the server's needle and anchor the client's dial to it

**Why the option, not the lag window.** The server's needle drifts from the client's prediction in a way a lag window cannot correct.
- **Constant latency is harmless.** It delays every pedal change equally, so the server's needle is the client's needle shifted in time, with the same shape and no offset.
- **Jitter is not.** It changes each held and released stretch by the difference between two arrivals' jitter, so the error builds up as a random walk. It grows with the square root of the number of changes, and nothing pulls it back.
- **A lag window is the kite's tool for a time shift.** It cannot remove a lasting offset.
- **The fix is to close the loop:** the dial shows the server's needle, and the player's own corrections then cancel the drift. Report 240's run confirms it: 0 of 20 full pulls lost once the client eased to the server's needle.

**Exact changes:**

| Where | Change | Owner |
|---|---|---|
| Content.Attributes | Add `PullNeedle = "PullNeedle"` and `PullNeedleAt = "PullNeedleAt"` | luau-scripter (W3 chunk, first) |
| Balance.Pull | Add `NeedleEaseSeconds = 0.12` (the client dial's easing time constant). `GraceShare` stays 0.04 | luau-scripter (W3 chunk) |
| TractorPullService | See the list below | luau-scripter (W3 chunk, the same chunk as the Content names) |
| Client.TractorPull | See the list below | luau-scripter (W3) |

**TractorPullService (server):**
- `PullNeedle` is the run's needle at its last grid step, rounded to hundredths with `math.floor(n * 100 + 0.5) / 100`.
- `PullNeedleAt` is that step's server time, `round.startsAt + run.step * Pull.StepSeconds`.
- They are written every `Fair.PublishSeconds` together with PullFt.
- They are also written at once when a wheel spin starts, so the dial shows the drop to 0.50 promptly.
- startRun writes them as 0 and `startsAt`.
- Both are added to ROUND_ATTRIBUTES, so they clear with the round. TractorPullService is their one writer.

**Client.TractorPull (dial):**
- **Target needle.** The last `(PullNeedle, PullNeedleAt)` sample is carried forward to now with `FairRules.needleAfter`, applied piece by piece over the client's own pedal changes after `PullNeedleAt`.
  - Each change takes effect at its send time on the server clock (`workspace:GetServerTimeNow()` when sent) plus half of `LocalPlayer:GetNetworkPing()`.
  - The result is clamped to 0..1.
- **Before a pull's first sample,** carry forward from 0 at `PullStartsAt`.
- **Easing.** The displayed needle eases toward the target over `Pull.NeedleEaseSeconds`.
- **The wheel spin** shows from `PullStallUntil` (server truth).
- **The red sway** follows the displayed needle.
- **The green ticks** come from `greenBand(load, displayed ft, 0)`.

**Unchanged:** the server's judge (arrival stamps, `pullAdvance`, grace 0.04), Fair_Input, FairRoundService and the remote count. There is no grant or exploit surface: the needle comes from the player's own intents, and a script could compute it already.

**Drills:**
- **D20.6 is replaced** by a closed-loop test. A bot reads the displayed dial and feathers toward the band's centre, at +200 ms constant and ±80 ms uniform jitter, over 20 seeds. PASS: **60 of 60 full pulls** (loads 1-3).
- **D20.6b, open-loop with no jitter** (the walkthrough's rhythm), must still give full pulls, as 240 measured (8.70 s).
- **New D20.11.** At +200 ± 80 ms, the displayed needle is within `Pull.GraceShare` (0.04) of the server's `PullNeedle`, sampled at the same server time, in at least 95 % of the samples.

## Ruling 2 (240 #2, MEDIUM): fix the band, keep the marks

**The cause.** As built, `BandSwing` (0.12) equals `BandHalfWidth` (0.12). So outside the gusts the band's swing never leaves a slider parked at the base: |0.35 − (0.35 + 0.12 sin)| ≤ 0.12 at all times. Only the gusts take the band away. That gives the measured 192 ft from a single input. It is not a "gentle punch by design": A6's game is following the swing and riding the gusts.

**The ruling: five Balance rows. The clear mark and the pennants stay 100 / 200 / 300 / 400 ft, and Content and the Economy table are unchanged.**

| Balance.Kite row | Built | Ruling | Reason |
|---|---|---|---|
| BandSwing | 0.12 | **0.24** | the swing leaves a parked slider |
| BandHalfWidth | 0.12 | **0.10** | the band is 4 notches (about 47 px on the 234-px phone track; the thumb is 44 px) |
| GustRise | 0.35 | **0.30** | keeps the band inside the slider |
| GustAtShare | 0.55 | **0.18** | the gust now starts 2.025 s into the period, so it rises from the swing's crest, clear of the trough-side band, and its 2-s warning still fits without wrapping |
| SinkFtPerSecond | 6 | **8** | a slider parked in the gust band cannot bank height across periods |

Unchanged: BandBase 0.35, WindPeriodSeconds 11.25, GustSeconds 3, ramps 0.5 / 0.8, GustWarnSeconds 2, GustFrom 0.5, LagWindowSeconds 0.3, Climb 8, GustClimb 20, Notches 20, StartNotch 0 and RoundSeconds 45.

**configProblems with these values:**
- base − swing − hw = 0.01, which is ≥ 0. Exactly 0 would fail in floating point, which is why the swing is 0.24 and not 0.25.
- base + swing + rise + hw = 0.99, which is ≤ 1.
- The gust starts 0.025 s after the warning window begins at the period's start.
- The gust ends at 6.325 s, inside the 11.25-s period.

**What it gives** (my hand calculation over the band's path; the scripter confirms it with `FairRules.kiteAdvance` across every start phase):

| Way of flying | Expected final height | Against the marks |
|---|---|---|
| Perfect follower | **535 ft**, unchanged (the gust time per period is unchanged) | ★★★ |
| Any parked notch 0-20 | **≤ about 75 ft** (worst near notch 16, in the gust band; most notches end under 45) | **no punch** |
| Follow the swing, ignore the gusts | about 100-165 ft, depending on the start phase | the punch, usually |
| Plus each gust ridden | about +90 ft each | ★ needs about 1 gust, ★★ about 2, ★★★ about 3 |
| Linear rule of thumb | 535 − about 20 ft for each second out of the band | 400 ft needs about 85 % in the band (the blueprint's figure); 100 ft about 52 % |

**Economy: unchanged.** The marks are unchanged, so the coins are too: one punch a day, and pennants of 100 / 250 / 500 once ever.

**Who changes what:**
- **luau-scripter:** the five rows (W3 chunk, or earlier). They are dark on a live server, because the kite row is disabled there. Then run the simulation checks below. If the parked maximum exceeds 85 ft, set `SinkFtPerSecond` to 9 and run them again.
- **experience-designer and ui-designer:** no build change. Slider.Band's height follows 2 × BandHalfWidth in code. Judge the band against the thumb in W4's 844x390 and 667x375 frames.

**D21 additions:**
- **D21.8 (simulation).** Every notch 0..20 held fixed, at 45 start phases (every 0.25 s): the maximum final height is ≤ 85 ft.
- **D21.9 (simulation).** A follower of `BandBase + BandSwing · sin` that ignores the gusts: median final height ≥ 100 ft.
- **D21.10 (simulation).** A follower of the full centre that reacts 0.3 s late at each gust edge: ≥ 400 ft.
- **D21.1 stands:** the perfect script ends at 535 ± 4 ft and in the same tier at four phases.
- **D21.2 stands:** a 250-ms delay loses no tier.

## WAITING ON AIDEN

- None. These rulings raise no new gate; 239's live_publish ask stands.

ARCHITECTURE COMPLETE
