=== EXPERIENCE REPORT ===
Run: VoxelWars Release 2 (Wardrobe), Slice 11 F round 2 budgets, Build Order 1a, 2026-11-19
Studio: none (offline run; no Studio call was made)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-s11-f2-ladder.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-f2-budgets.md (D1-D3, approved by Aiden 2026-11-19), with reports/v1/experience-designer-s11-f2-redo.md (PARTICLE TABLE) and art/kit/fx/f2/f2-checks.json
Mode: build

SUMMARY:
- The Python twin of the ledger now exists, and it reproduces the spec exactly: 200 of 200 numbers, and the largest difference is 0.00 (the limit was 0.011). Those 200 cover:
  - every D3 number on both paths, with the tier counts per row;
  - the 200.38 no-ledger control;
  - MaxCrowd (Hub 49 / 26, MatchFight 55 / 27, MatchWin 34 / 12);
  - Room, D1's Min per template, the Overview's 83.87, and FxHarness's BUDGETS, CROWD, MAXCROWD and CONTROL_NOLEDGER rows.
- It counts from the real templates: the F2 plan (the frozen manifests plus f2-manifest.json), exactly as CosFx.TemplateLive counts them.
  - Witness: the counts match 43f + 43g read back for 34 of 34 templates.
  - That read-back's ALL is 2882248011, the value 48g read in Studio.
- No assumption had to differ, and no number was tuned. Every assumption is the spec's literal text. Scratch controls show which assumptions D3 actually pins, and the three it cannot see. One of those, break-on-fail, is now pinned by a reference vector.
- Every frozen file, 43f, 43g, 48g and 48 are byte-identical. `make_fx_filing.py --check` and `--f2 --check` both read "check ok", and `--frozen all` reads UNCHANGED for 73 / 70 / 83 files. Nothing was committed.

TOOL CHANGE: a small sibling tool, tools/kit/make_fx_ladder.py. make_fx_tex.py is untouched.
- Commands, run from T-Interactive/games/voxelwars:
  - `python -I tools/kit/make_fx_ladder.py` writes art/kit/fx/f2/ladder-checks.json and prints the reproduction table.
  - `python -I tools/kit/make_fx_ladder.py --check` exits 1 if the json on disk differs from a fresh run, and writes nothing.
  - `--out <file.json>` writes or checks another file instead (used for the scratch reruns).
  - Exit codes: 2 if a number does not reproduce or two inputs disagree (the json is still written, listing each difference); 3 if the target is a file frozen.json pins.
- Why a sibling rather than `make_fx_tex.py -- --f2 --ladder`:
  - The ledger is arithmetic on the filed templates, and make_fx_filing.py's plan already holds them in plain Python.
  - make_fx_tex.py needs Blender's Python (kitlib.paint imports bpy).
  - make_fx_tex.py's source is itself an input of 43f and 43g (make_fx_filing reads its tables and roblox_props by ast). Leaving it untouched keeps those proofs trivial.
- What it reads (all read-only):
  - Templates: `make_fx_filing.build_plans(f2=True)`, giving each emitter's attachment, Rate, Lifetime.Max and attributes, as 43f and 43g build them.
  - Witness: `canon_texts` of world/43f with world/43g's 10 redone templates. Its ALL and plan digest must equal 43g's expected line.
  - Today's Theme: the mirror's Theme.luau (Fx.Cos and MaxFlashesPerSecond), parsed as Luau table literals.
  - The approved Theme rows: the spec's Theme block (Caps, Quotas, Ladder, Item.PauseAtWin), parsed the same way, so the ladders are exactly the spec's rows.
  - The spec's own numbers: D1, D3, the Overview and the FxHarness line, read from the spec text as written.
  - Today's count quotas: f2-checks.json's quota record. It is also checked against my PARTICLE TABLE and crowd scenarios.
- Counting (TemplateLive with the spec's Min branch):
  - Min counts only the lead: Role Body or Accent, or an attachment named `AuraRing_*`.
  - An item lead counts RateQuiet x Item.LowEndRate x Lifetime.Max; a loop lead counts LowRate x Lifetime.Max. The same value on both paths, never a burst.
  - Rounding is Luau's round2. Luau's `a or b` keeps a 0, so every fallback tests for a missing value.
- The ledger: D2 steps 1-7 as written (in range, order, floor, hard stop, the ladder steps with break-on-fail, the tier rank). `ledger=false` is `_SetLedger(false)`.
- The crowds: SceneSum 7's synthetic crowd (you at 0, the others at 2, 4, ...). Each player carries the slot's worst cost per tier. Full and Quiet come from the Budget attributes (CosFx.Worst), proved equal to TemplateLive; Min is the worst TemplateLive at Min.
- MaxCrowd is computed two ways:
  - by the formula (reserve + n x the floor per player + your own Full upgrades within the cap);
  - on the ledger itself, with a crowd spread inside 60 studs: hard stop 0 at n and 1 at n + 1, in all 6 scene-path pairs.
- After Build Order 1b lands in the mirror, `--check` also compares the mirror's Caps, Quotas, Ladder and PauseAtWin with the spec's. A scratch post-1b Theme read "equal"; one with a wrong Ladder count was flagged.

REPRODUCTION TABLE (spec / computed / diff; every diff is 0)
Town, normal path (cap 120):

| Players | This design | Items F/Q/Min | Auras F/Min | Streams | Today's 6/6 (shown) | Approved strength | Everyone full |
|---|---|---|---|---|---|---|---|
| 6 | 108.22 / 108.22 / 0 | 2/4/0 = | 6/0 = | 6 = | 108.22 (6) = | 108.22 = | 143.22 = |
| 8 | 118.46 / 118.46 / 0 | 2/6/0 = | 6/2 = | 6 = | 108.22 (6) = | 138.46 = | 190.96 = |
| 12 | 118.94 / 118.94 / 0 | 2/10/0 = | 4/8 = | 4 = | 108.22 (6) = | 198.94 = | 286.44 = |
| 16 | 119.94 / 119.94 / 0 | 2/10/4 = | 3/13 = | 4 = | 108.22 (6) = | 259.42 = | 381.92 = |
| 24 | 117.34 / 117.34 / 0 | 2/5/17 = | 3/21 = | 3 = | 108.22 (6) = | 380.38 = | 572.88 = |

Town, low-end path (cap 60):

| Players | This design | Items F/Q/Min | Auras F/Min | Approved strength | Everyone full |
|---|---|---|---|---|---|
| 6 | 39.18 / 39.18 / 0 | 2/4/0 = | 6/0 = | 39.18 = | 56.7 = |
| 8 | 45.30 / 45.30 / 0 | 2/6/0 = | 6/2 = | 49.32 = | 75.6 = |
| 12 | 57.54 / 57.54 / 0 | 2/10/0 = | 6/6 = | 69.6 = | 113.4 = |
| 16 | 59.51 / 59.51 / 0 | 2/10/4 = | 3/13 = | 89.88 = | 151.2 = |
| 24 | 59.47 / 59.47 / 0 | 1/0/23 = | 3/21 = | 130.44 = | 226.8 = |

Match (cap 106, low-end 53; reserves 36 / 20 fighting, 60 / 35 at the win, each = the spec):

| Players | Fight (items, streams) | Win (items) | Low-end fight (items) | Low-end win (items) | Today fight / win | Full on every wearer |
|---|---|---|---|---|---|---|
| 8 | 104.22 (2/4/2, 8) = | 104.22 (2/4/2) = | 45.24 (2/6/0) = | 52.68 (1/4/3) = | 68.24 / 60 = | 162.96, low-end 71.52 = |
| 12 | 105.10 (2/3/7, 8) = | 105.10 (2/3/7) = | 52.42 (2/9/1) = | 52.44 (1/0/11) = | 68.24 / 60 = | 214.44 (all streams 226.44), low-end 97.28 = |

("=" means computed equal to spec, diff 0. Every number above is its own row in ladder-checks.json "reproduction".)

| Other spec number | Spec | Computed | Diff |
|---|---|---|---|
| Control, `_SetLedger(false)`, Hub 24 normal | 200.38 > 120 (116.38 items + 66 auras + 18 streams) | 200.38, over the cap (116.38 + 66 + 18) | 0 |
| MaxCrowd Hub normal / low-end | 49 / 26 | 49 / 26 (ledger: hard stop 0 at 49 and 26, 1 at 50 and 27) | 0 |
| MaxCrowd MatchFight normal / low-end | 55 / 27 | 55 / 27 (ledger proved) | 0 |
| MaxCrowd MatchWin normal / low-end | 34 / 12 | 34 / 12 (ledger proved) | 0 |
| D3 worst rows: aura Full / Min; stream; item Full / Quiet / Min; KillFx; WinFx | 8 / 1.0; 3; 12.87 / 4.12 / 1.0; 18 (10); 24 (15) | the same | 0 |
| Room normal / low-end | 89.87 / 46.45 | 89.87 / 46.45 | 0 |
| Overview: MatchWin 12 at the old cap 80 | 83.87 | 83.87 | 0 |
| D1 Min (both paths): 5 auras; FlameHalo; PrismHalo; Starfall; Void; 4 Legendary; 10 trails | 1.0; 0.96; 0.9; 1.0; 1.0; 0.5; 0 | the same, for all 34 templates on both paths | 0 |
| FxHarness BUDGETS: Starfall; Void; Crown; Bubbles, Snow, Petals; Storm | {11.6, 3.92, 5.8, 1.96}; {10.75, 3.95, 5.38, 1.98}; {5.63, 1.7, 2.81, 0.85}; {3, 3, 0, 0}; {2.8, 2.8, 0, 0} | the same | 0 |
| FxHarness CROWD (18 values), MAXCROWD (6), CONTROL_NOLEDGER | as D3 | as D3 | 0 |

Also proved (ladder-checks.json "summary", all PASS):
- every design crowd is within its cap with hard stop 0, and every in-range aura and item is non-Off;
- the hard stop never fires in any mode (each match MaxCrowd is at least 12, the largest mode);
- the hub holds every design crowd (MaxCrowd is at least 24);
- the lead rules (Validate change 9): exactly 1 lead per Aura and ItemFx and 0 elsewhere, no lead with Flash or EmitCount, no lead on an orbit, Min above 0, and Min below Quiet on both paths;
- f2-checks.json's PARTICLE TABLE equals TemplateLive for 34 of 34 effects, and its crowd scenarios for 28 of 28 values.

Where it does not reproduce: nowhere. These assumptions were needed, and each is the spec's text, not a tuning:
- (a) the worst cost is taken per tier on its own: item Full 12.87 from Ember Spiral, item Min 1.0 from Meteor Shower and Starwell;
- (b) the aura ring's Min is LowRate 0.25, not Rate 0.5;
- (c) Min is not halved again on low-end;
- (d) the Floor is on in the hub and in matches;
- (e) Item.PauseAtWin is false;
- (f) a stream has no Min, so it starts Off.
Each was checked by a control (below).

CONTROLS (a scratch harness, not filed: one assumption changed at a time; does D3 catch it?)
- Caught, as rows failing:

  | Changed assumption | Rows failing |
  |---|---|
  | a spec number moved by 0.02 | 1 (0.01 passes, inside 0.011) |
  | a tier count moved | 1 |
  | Floor off in the hub | 30 |
  | Floor off in matches | 21 |
  | PauseAtWin true | 16 |
  | Caps.Match 80 | 34 |
  | no WinFx reserve | 19 |
  | hub steps 3 and 5 swapped | 17 |
  | step 2 Count 2 | 35 |
  | the aura ring not a lead | 44 |
  | the Legendary accent not a lead | 8 |
  | Min halved again on low-end | 38 |
  | aura Min at Rate instead of LowRate | 45 |
  | item Min from the worst-Full template (0.96) | 36 |

- Not visible in D3 (0 rows fail):
  - No hard stop: caught by the MaxCrowd ledger proof (summary FAIL).
  - Ladder.KindOrder: your own entries always fit (the hard stop guarantees it), and every other step names one kind, so it cannot matter here.
  - Skipping past a refusal instead of break-on-fail: every candidate in a uniform crowd costs the same, so skipping changes nothing. The vector below catches it.
- The reference vector (ladder-checks.json "vectors.breakOnFail"): a 24-player town, normal path. You wear Ember Spiral, Aura_Void and Trail_Void; the others wear Ember Spiral and Static Crackle in turn, with Fireflies and Trail_Void.
  - With break-on-fail: 117.60, step grants 3/1/2/2/11/0/0.
  - With skipping: 119.60. The Static Crackle wearers at 28 and 32 studs go Quiet; the spec keeps them at Min, because the nearer Ember Spiral did not fit.
  - The per-candidate tiers are in the json, ready for CosFx.Allocate's review.
- Margins worth knowing (json "edges"): the 16-player town is the tightest row. The 11th quiet item is refused by 0.06, and the 4th stream is granted with 0.06 to spare. That is far above float error, so the Luau sum order cannot flip it, but any worst-row change of 0.006 or more per quiet item moves that row.

FILES WRITTEN (LF, ASCII, nothing committed)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\tools\kit\make_fx_ladder.py (new): 65,001 B, 1,170 lines, sha1 33c1b1a1c527e2b70df33b8b00fe8180a95e4101; pyflakes clean.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\kit\fx\f2\ladder-checks.json (new): 81,841 B, sha1 efb0e6205cb0cd7b48ee1553ef5e0e60881096fe.
  - `--check` reads "check ok", and a rerun into scratch is byte-equal.
  - It records the sha1 of every input, including the spec, the mirror's Theme, 43f, 43g, the manifests, uploaded-fx.json and the three tools.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\reports\v1\experience-designer-s11-f2-ladder.md (this report).
- Scratch only: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\ladder\ holds:
  - the trial runs;
  - controls.py;
  - post1b.py, with its simulated Theme files;
  - before.sha1 and after.sha1.

BYTE-IDENTICAL PROOF
- I hashed all 1,174 files under art/kit/fx, tools/kit, world and src-mirror, plus the spec, before the work and again after.
- The only difference is the 2 new files. git status shows only those 2 as untracked, and __pycache__ is untouched (newest file from 2026-11-18).
- Unchanged sha1s, before = after:

  | File | sha1 |
  |---|---|
  | world/43f_file_fx.luau | e8095ddbb56334d6adaab3a65862d64be417813a |
  | world/43g_redo_fx.luau | 3d976fde429b8b56eb1998e745cd3ff42bdcfb03 |
  | world/48g_redo_verify.luau | 7ffb535c58358fc65648fbeca17bf8cd032ca187 |
  | world/48_kit_verify.luau | be27e1c69b074a432c7facaa51a45d38fcc9aa81 |
  | art/kit/fx/frozen.json | 5f9efca2cd69edff19a4782d5327a8fd6653aaf2 |
  | art/kit/fx/uploaded-fx.json | 24038fbcd7ee2bb5b0a30cb0cef78b34b33e3b89 |
  | art/kit/fx/f2/f2-manifest.json | c6287d4b0fa238b6839541147de3ef03f43cb567 |
  | art/kit/fx/f2/f2-checks.json | e4d8b2423e5ebfd4aaef7d5fadf4bc963cecb8e2 |
  | art/kit/fx/fx-manifest.json | 372c7687671e908c9a6cc0ae8293328b37a7b882 |
  | art/kit/fx/fx-checks.json | 81fbd1e7abb9370692e5d49351308a26bb65a610 |
  | tools/kit/make_fx_tex.py | d7dfe885b4562133e6461068cfece10c50ea6554 |
  | tools/kit/make_fx_filing.py | 18a2c6c0f2ccea71028b9ca15a78ecb34e2d1ced |
  | tools/kit/make_filing.py | fc6fee13e033f0f876404beb196cd6b14170707a |

- `python -I tools/kit/make_fx_filing.py --check`: exit 0, "check ok". 43f matches, and 48's FX KEYS block is the F2 plan's.
- `python -I tools/kit/make_fx_filing.py --f2 --check`: exit 0, "check ok". 43g and 48g match, and 48's block is the F2 plan's.
- `blender --background --python tools/kit/make_fx_tex.py -- --frozen all` (headless): mythic 73, legendary 70 and f0 83 files UNCHANGED, exit 0. An independent hash pass over frozen.json's pins gives the same result.

BUILT:
- ScreenGuis: none   Elements: 0   FX templates: 0   Templates edited: none (an offline tool and its checks only)
- Mobile check: n/a (no GUI)   Console clean: n/a (no Studio run)

PRINCIPLES CHECK:
- 1 World first: PASS. Only budgets were touched. Effects stay on the characters, and no panel was added.
- 2 Show, don't tell: RISK.
  - Proved on paper: every in-range wearer keeps its aura ring and its item's body or accent in every design crowd (0 Off at 6-24 in the town; every item non-Off in matches).
  - Not yet seen: how Min reads on the pale paving (spec R-D; Hearth Glow and Fireflies are ring-only at Min). That waits for the stills.
- 3 Every action answers back: RISK. Unchanged by this run: Slice 11 effects still have no sound (decision 16).
- 4 One clear goal: PASS. No goal or onboarding text was touched.
- 5 The fair is alive: PASS on paper.
  - With 6 or fewer players the town is exactly today's look (108.22, the same tiers).
  - "Everyone in range" holds up to 49 players (26 on low-end) with nobody Off.
  - The look is still to be judged in the merged session.
- 6 Players' words: PASS. No player-facing text was touched.
- 7 Phone first: RISK.
  - The caps hold in every design crowd, and the tightest margin is 0.06.
  - The 12-player low-end win has no MaxCrowd headroom (ISSUES #2).
  - Phone frame cost and overdraw are unmeasured (spec R-A, R-B; Aiden accepted that risk, ask 4).
- 8 Calm, kind and honest: PASS for this run. No price, odds, timer or flash value was touched. The screen flash pass (D6) is not modelled by this twin; C134 Caps' flash crowd proves it.
- 9 Test hooks never shape the UI: PASS. The twin reads attributes, attachment names and canonical values only. The vector is data, not UI.

HANDOFF:
- inline (no Handoff out): 0 elements, 0 moments, 2 open questions (ISSUES #1 and #2).
- CosFx.Allocate / SceneSum / MaxCrowd <- luau-scripter (Build Order 1b):
  - Reproduce ladder-checks.json "crowds" for every scene, path and DesignCrowd: spent within 0.011, the same tier counts and the same `granted` per step.
  - Reproduce "control" (200.38) and "maxCrowd".
  - Reproduce "vectors.breakOnFail" (117.60, its per-candidate tiers).
  - | motion n/a | sound none | fx n/a
- CosFx.TemplateLive at Min <- luau-scripter: per template, "templates.<key>.min" and "minLow" (equal on both paths; the lead named in "lead"). Never halve Min again on low-end. Keep Luau's `or` (a 0 stays 0) | motion n/a | sound none | fx Fx_*
- FxHarness BUDGETS, MIN, CROWD, MAXCROWD, CONTROL_NOLEDGER <- luau-scripter: the spec's values already equal ladder-checks.json's, so type them from either | motion n/a | sound none | fx n/a
- Allocate review <- luau-reviewer (1c):
  - Break-on-fail is invisible to D3 and to C134 Caps' uniform HUB_WORST rigs; check it against the vector.
  - KindOrder is inert while the hard stop holds.
  - The hard stop is proved only by MaxCrowd crowds (n vs n + 1 inside 60 studs).
  - | motion n/a | sound none | fx n/a
- Rerun <- Game Master: `python -I tools/kit/make_fx_ladder.py --check` after 1b lands in the mirror (it then compares the mirror's Theme rows with the spec's), and after any template or manifest change. Exit 0 = still the spec | motion n/a | sound none | fx n/a

ISSUES:
#1 [LOW]: No spec number or C134 reading can catch a skip-past-refusal bug in Allocate
Location: spec D3 (uniform worst rows); FxProbe C134Caps (HUB_WORST rigs, also uniform)
Expected: a check that fails if a refused candidate is skipped and the walk goes on.   Actual: under skipping, 0 of 200 rows fail (scratch control).
Impact: a wrong rule would let a farther wearer with a cheaper effect upgrade before a nearer one, against "the nearest always comes first", and nothing would show it.
Fix: luau-reviewer, then luau-scripter. Compare CosFx.Allocate with ladder-checks.json "vectors.breakOnFail": the town at 24, Ember Spiral and Static Crackle in turn, 117.60, with the Static Crackle rigs at 28 and 32 studs at Min (skipping gives 119.60 with them Quiet). Optionally FxProbe could add a mixed-wear ring.
#2 [LOW]: The 12-player low-end win has zero MaxCrowd headroom
Location: CosFx.MaxCrowd("MatchWin", true) = 12 = the largest mode (TNTRun, Spleef, MurderMystery 12)
Expected: some slack.   Actual: reserve 35 + floor 12 x 1.0 + your Full upgrade 5.44 (6.44 - 1.0) = 52.44 of 53, so 0.56 is left.
Impact: the sum is 35 + 11 x the worst item Min + the worst low-end item Full, and it must stay at or under 53. So a future item effect with Min above 1.05, or a low-end Full above 7.0 (Full above about 14.0), would hard-stop the farthest player at a low-end 12-player win. Validate's "MaxCrowd >= max DesignCrowd" makes C134 Rows fail loudly, so this cannot slip through silently.
Fix: roblox-architect. Record those two numbers as the ceiling for any new Mythic effect, or lift Caps.Match low-end if one must exceed them. No change is needed now.

WAITING ON AIDEN:
- None. This run raises no gate. The open asks in state.json (the save, ask 88; the merged 70-minute session, ask 89; and the others) are unchanged.

READY FOR REVIEW
