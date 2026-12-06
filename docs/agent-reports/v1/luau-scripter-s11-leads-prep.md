=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW cause 3 = R2-S11-QUALITYTHIN, option (b) "driven leads", offline prep, 2026-11-20
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704, universe 10773531246)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-leads-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (D7, D8, D9, every (b) line; amendments G8 and G9)
Mode: E cross-cutting, OFFLINE PREP (nothing written to Studio)
Task: prepare the (b) delta (D8's lead driver and every (b) item) plus reviewer LOW #1, one write per file, gate-clean on a copy, with the digest chain, for luau-reviewer before the apply

Scratch folder: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-leads
- orig\: the six base files copied from the committed mirror (CosFx and FxHarness are there only to prove they are unchanged).
- new\: the four files to apply. lint\ holds the same bytes. gate-copy\ holds them with their manifest rows.
- diffs\<file>.orig-new.diff for the four changed files.
- lint.txt, lint-control\, gate-copy-output.txt, summary.json (bytes, djb2 and lines per file, plus the digest after each write).
- tools\: make_gate.mjs (gate copy, chain, diffs, summary), theme_parse.py (the ladder tool's own Theme reader), driver_sim.py with its output in driver-sim.txt.

BASE (checked before building):
- Committed mirror: 155 rows, manifest at 2026-11-19T19:49:09.990Z. Every row matches its file on disk (bytes, djb2, lines). Digest 1876576668.
- The six orig\ files are byte-equal to the mirror. They are also byte-equal to the reviewed s11-auradraw2\new\ (causes 1+2 as applied).
- One read-only Studio call (execute_luau, Edit, no require, no write) at about 17:15Z:
  - scripts 155, digest 1876576668, DevPlayLock nil, AgentHelpers absent, not running.
  - The six targets read in Studio: Theme 90107/385087891, CosFx 44041/64495891, CosmeticFx 66770/2073703289, FxProbe 89927/3028550420, WardrobeProbe 120000/3603604762, FxHarness 43950/3009686574.
  - So Studio still equals the mirror.

FILES (bytes / djb2 / lines; lines = split on "\n", the manifest's count):
| Script | orig (Studio = mirror) | new | Diff |
|---|---|---|---|
| ReplicatedStorage.Shared.Theme (ModuleScript) | 90107 / 385087891 / 2327 | 90770 / 2264698217 / 2336 | 1 hunk |
| StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (ModuleScript) | 66770 / 2073703289 / 1990 | 72431 / 2744569665 / 2092 | 23 hunks |
| StarterPlayer.StarterPlayerScripts.Controllers.FxProbe (ModuleScript) | 89927 / 3028550420 / 2463 | 97308 / 880669183 / 2627 | 20 hunks |
| StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript) | 120000 / 3603604762 / 3525 | 123409 / 3625568162 / 3605 | 5 hunks |
| ReplicatedStorage.Shared.CosFx | 44041 / 64495891 / 1261 | unchanged | none |
| ServerStorage.VoxelTest.FxHarness | 43950 / 3009686574 / 1328 | unchanged | none |

- Format on all four: LF only, no BOM, `--!strict` on line 1, `return <Module>` last, a final LF.
- No line starts with a space and none has trailing whitespace. No new line is wider than the file's existing widest line.
- Every Source is under the 200,000-character limit. WardrobeProbe is now 123,409 bytes (121,031 characters; it was 120,000). FxProbe is 97,308 bytes and Theme 90,770.

APPLY ORDER AND EXPECTED DIGESTS (one write per file; read each back by bytes and djb2 against new\):
| Step | Script | Before | After | Place digest before / after |
|---|---|---|---|---|
| 1 | ReplicatedStorage.Shared.Theme | 90107 / 385087891 | 90770 / 2264698217 | 1876576668 / 2477229168 |
| 2 | StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx | 66770 / 2073703289 | 72431 / 2744569665 | 2477229168 / 2215151028 |
| 3 | StarterPlayer.StarterPlayerScripts.Controllers.FxProbe | 89927 / 3028550420 | 97308 / 880669183 | 2215151028 / 3169336016 |
| 4 | StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe | 120000 / 3603604762 | 123409 / 3625568162 | 3169336016 / 3902545831 |

- Expected end state: 155 scripts, digest 3902545831, 4 rows changed.
- The digest is djb2 over the sorted "GetFullName|ClassName|#Source|djb2(Source)" rows, joined with "\n".
- make_gate.mjs and the earlier prep's independent s11-auradraw2\tools\digest.mjs agree on every step.
- Why this order:
  - Theme goes first: CosmeticFx reads Theme.Fx.Cos.Lead at attach. With an old Theme, a Studio frame would fail inside step's pcall. Its module scope only stores the table, so loading never throws.
  - FxProbe goes after CosmeticFx: it reads the DrivenRate attribute and Debug().leads.
  - WardrobeProbe can go last or third.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED (prepared offline in new\; not written to Studio):
- ReplicatedStorage.Shared.Theme (ModuleScript, 2327 -> 2336 lines) [rewrite, one write]
  - Adds Theme.Fx.Cos.Lead right after the Volume block, inside the frozen literal: Driven { Aura = true, Item = true }, MaxCarry 1, RateAttribute "DrivenRate".
  - The rows are the spec's. The comment says P-EMIT, that the leads are driven and that the rest keep Rate, and that false is the slow-phone lever.
  - No other row and no switch line changed.
  - The ladder tool's own reader (make_fx_ladder.theme_today) parses it: 25 keys (was 24), Lead added, 0 other rows changed.
- StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (ModuleScript, 1990 -> 2092 lines) [rewrite, one write]
  - D8's driver, D9's Debug readings, the RateLeads break, and LOW #1.
  - Details are in the (b) checklist below.
- StarterPlayer.StarterPlayerScripts.Controllers.FxProbe (ModuleScript, 2463 -> 2627 lines) [rewrite, one write]
  - New helpers: rateOf, pathOk and fullRateOf.
  - minOk, ownAura and itemRates now read rates through rateOf, and each emitter's path through pathOk.
  - C134Aura gains the real.lead reading and its RateLeads control. resetAll also resets RateLeads.
  - Test constants LEAD_BEATS, LEAD_WINDOW and LEAD_SLACK. The C134Caps crowd rows gain `leads`. The header is updated.
- StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript, 3525 -> 3605 lines) [rewrite, one write]
  - C134Room gains itemLeadReading for Head_PrismHalo's Corona on the clone, reported as real.itemLead.
  - New: RATE_EPSILON, fullRateOf, and LEAD = Theme.Fx.Cos.Lead. The header is updated.

(b) ITEM CHECKLIST (where each one landed):
D7 (option b for the leads only, gated by P-EMIT):
- P-EMIT PASS (Aiden's choice: run 2's L1 with run 4's L10) and Aiden's yes on ask 95 are the preconditions. Both are given in the brief, so (b) is prepared.
- Only leads are driven. CosFx.IsLead is unchanged: Role Body or Accent, or an attachment that starts with AuraRing_. Only entry kinds with Lead.Driven true are driven (Aura, Item).
- Motes, signatures, details and trail streams keep the Rate path. Stream is not a driven kind.
- KillFx and WinFx shots are never driven. They have no Emitter rows and stay bursts.

D8 (the lead driver):
- Emitter row type: gains Driven, DrivenRate and Carry (CosmeticFx `type Emitter`).
- Attach (CosmeticFx attach):
  - `Driven = lead and LEAD.Driven[entry.Kind] == true and not breaks[RATE_LEADS]`, with DrivenRate 0 and Carry 0.
  - Town and room entries both go through attach, so the room clone and the chest reveal are driven too.
- applyRates (CosmeticFx applyRates):
  - The rate is computed exactly as before: Full, Quiet, Min (MinRate), low-end and the flash mute.
  - For a driven row:
    1. If DrivenRate <= 0 and rate > 0, then Carry = Lead.MaxCarry (the first card comes at once).
    2. DrivenRate = rate.
    3. `Emitter:SetAttribute(Lead.RateAttribute, rate)`.
    4. Emitter.Rate = 0 and Enabled = rate > 0.
  - Any other change keeps Carry.
  - A row that is not driven runs the old two lines unchanged.
- driveLeads(dt) and driveEntry (new, CosmeticFx):
  - They cover every town entry and every room entry.
  - For a driven row with DrivenRate > 0 and a parented emitter:
    - Carry = min(Carry + DrivenRate x dt, MaxCarry);
    - cards = floor(Carry); if cards >= 1, then Emit(cards), Carry -= cards, entry.LeadEmits += cards and leadEmits += cards.
  - At MaxCarry 1 this is exactly the spec's Emit(1). See SPEC GAPS #2.
- step():
  - `dt = now - lastStep`, 0 on the first step, and lastStep is kept.
  - Order: scan, orbitAll, driveLeads, followVolumes, fadeBeams, all inside step's pcall.
  - So a tier applied by this frame's scan emits its first card in the same frame.
- Studio `_Break("RateLeads", on)`:
  - It is in BREAKS and the assert text.
  - A real change calls dropAll() and sets nextScan = 0, like PointMotes and _SetFeet, so the town reattaches on today's path.
- Lever: setting Lead.Driven.Aura or .Item to false sends that kind back to the Rate path at its next attach. It is a Theme row, so it needs a publish once live.

D9 (the ledger and driven leads):
- Ledger counts unchanged:
  - CosFx is not touched: Allocate, SceneSum, MaxCrowd, TemplateLive, TemplateFlashes and IsLead are byte-identical.
  - In CosmeticFx, infoOf, costAt, entryLive, the scan, the hold, the attach spread and the flash pass are not touched.
  - Debug().live, ledger and flashes read as before. FxHarness's BUDGETS, MIN, CROWD, MAXCROWD and CONTROL_NOLEDGER are unchanged (the file is unchanged).
- Debug().largeCards (emitterReading) now reads a driven lead's DrivenRate x Lifetime.Max. DrivenRate is the same tier rate the old Rate held, so the number is the same for the same tiers; only its source changed.
- emittersOn still counts Enabled. A driven lead is Enabled while its rate is above 0.
- New readings:
  - town and room rows: `leadRate` (the driven lead's DrivenRate, 0 when there is none) and `leadEmits`;
  - top level: `leads = { driven, emits, off }`. driven counts the driven leads with a DrivenRate above 0, town and room together; emits is the module total; off is `breaks.RateLeads == true`.

Script Modifications, the (b) lines:
- Theme Lead rows: done.
- CosmeticFx:
  - 1. Types: Emitter gains Driven, DrivenRate and Carry; Entry gains LeadEmits. Done.
  - 2. Locals: LEAD = COS_FX.Lead, leadEmits = 0, `lastStep: number? = nil`, and BREAKS gains RateLeads. Done.
  - 8. Driver: done.
  - 9. Debug: leadRate, leadEmits, leads, and emitterReading's driven rate. Done.
  - 10. _Break takes RateLeads and calls dropAll on a change. Done.
  - 11. The header covers the driver and the new Debug fields. Done.
- FxProbe:
  - rateOf(e): the Lead.RateAttribute attribute if it is a number, else e.Rate. Done.
  - minOk and itemRates compare through rateOf and require a lead's Rate == 0 when its kind is driven (pathOk). ownAura does the same. Done.
  - C134Aura gains the `lead` sub-reading with the RateLeads control. Done.
  - resetAll resets RateLeads. Done.
  - LEAD_WINDOW 6 and LEAD_SLACK 1 are test constants. Done.
  - The header covers the new readings. Done.
- WardrobeProbe: Head_PrismHalo's lead (Fx_Corona, Role Body, RateFull 0.45) on the clone has Rate 0 and its RateFull as DrivenRate. Done (itemLeadReading).
- FxHarness: no (b) line in the spec. It judges each client mark by ok and control.failed, so it is unchanged.
- CosFx: no (b) line. Unchanged.

Data Flow and Config, the (b) rows: Lead.Driven, Lead.MaxCarry and Lead.RateAttribute are in Theme, and each has the reader the spec names:
- CosmeticFx: all three;
- FxProbe and WardrobeProbe: RateAttribute and Driven.

Checks (C134, 12 marks), the (b) parts: listed under C134 MARKS below.

Build Order, the (b) lines:
- Step 1 (prepare offline, gate-clean on a copy, bytes, djb2 and lines): this report.
- Step 2 (reviewer focus for (b)), with where to look:
  - Carry held at MaxCarry: driveEntry.
  - Rate 0 with DrivenRate only on driven leads: applyRates' driven branch, entered only when row.Driven, which is a lead of a driven kind.
  - RateLeads restores today's path exactly: below.
  - No shot is driven: driveLeads walks only `entries` and `roomEntries`; shots have no Emitter rows.

PLAY-TEST WALKTHROUGH, the (b) lines:
- Step 5: "the ring has Rate 0 and DrivenRate 0.5" is a direct Client read.
  - The ring is Fx_AuraRing on CosFx_Aura, and the attribute is "DrivenRate".
  - Every aura ring files Rate=0.5 LowRate=0.25 (world/43f), so it reads 0.5 at Full on the normal path.
- Step 7: real.lead ok. It reports emits, wantEmits (3 at 0.5/s), seconds, first and the slack.
- Proof line: real.lead emits within 3 +- 1.

Risk Areas:
- R-L1 (Emit thinned): P-EMIT passed. The game's own paths are proven by C134 mark 8 and retake D12 item 8 after the apply.
- R-L2 (slow devices draw full leads): accepted by Aiden (ask 95). The levers are unchanged Theme rows: Lead.Driven.Aura / .Item, Ladder.Floor.Hub and Caps.Hub.
- R-L3 (an off-screen emit is skipped): not changed by code; accepted as LOW.
- R-L4 (the model against the live count): the first card at once can briefly add one card. The clock's held carry otherwise runs a lead at or a little under its rate (ISSUES #1), so the model stays an upper bound.
- R-Q (details still thin): by design.

LOW #1 (luau-reviewer-s11-auradraw.md, CosmeticFx startShot):
- The reviewer's replacement code is in new\CosmeticFx.luau verbatim: the 1115-byte block, found exactly once by a script compare.
- (b) does not touch startShot, so no adaptation was needed.
- KillFx shots have no volumes, so anchorOf is empty and they behave as before.
- WinFx holder emitters have no anchor entry, so they keep the old `e.Parent` test. Only a volume emitter's delayed EmitAt now also needs its anchor holder parented.

RATELEADS RESTORES TODAY'S PATH EXACTLY (the control for C134 mark 8):
- With the break on, every row attached after the change has Driven false. _Break's dropAll makes the whole town reattach, and SyncPreview remakes room entries.
- applyRates then runs exactly the old code: `Emitter.Rate = rate; Emitter.Enabled = rate > 0`.
- No DrivenRate attribute is written. driveEntry skips every row. emitterReading reads e.Rate. Carry is never used.
- What stays different with the break on:
  - the Debug fields exist (leadRate 0, leadEmits not rising, leads.off true);
  - LOW #1, which concerns one-shots and not leads.
- A row is wholly driven or wholly on Rate for its life. The break is read at attach, not inside applyRates, so a flip can never leave a lead at Rate 0 with no clock (SPEC GAPS #1).

C134 MARKS AND CONTROLS ADDED FOR (b) (FxMarks stays 12; FxHarness unchanged):
| # | Mark | (b) reading | Control (must fail first) |
|---|---|---|---|
| 2 | Caps | at 24 (normal and low-end): each Min entry's one enabled emitter is its lead, rateOf = MinRate, and pathOk (Rate 0 with a DrivenRate). Crowd rows report `leads` | unchanged: _SetLedger(false) 200.38 > 120, the 24 crowd over the cap, the mixed ring, NoFlashGuard |
| 8 | Aura, hub part: lead | your ring after RateLeads off and settle. ok needs every one of the conditions listed under this table | new part leads: _Break("RateLeads", true), then settle. It fails as expected when your ring's Rate equals its Full rate (0.5), DrivenRate is nil, and pathOk(ring, true, "Aura") is false (the readers' own test rejects the Rate path). Mark 8's control.failed is now the AND of OLD_FEET, AuraInMatch, PointMotes and RateLeads. The control runs first inside leadReadings |
| 8 | Aura, hub part: tiers, Min rigs and ownAura | minOk (Min rigs at 40 and 55) and ownAura read rates through rateOf, and every emitter must pass pathOk | as above |
| 10 | Items | itemRates: every Full, Quiet or Min emitter's rateOf equals the tier rate (x 0.5 on low-end; Min the MinRate), with Enabled = want > 0. Each lead has Rate 0 and its DrivenRate; every other emitter has no DrivenRate | unchanged: ItemFullEveryone |
| 11 | Room | itemLeadReading on the clone. ok needs every one of the conditions listed under this table | unchanged: KeepFx (the spec keeps it) |

ok conditions for mark 8's lead reading (your ring after RateLeads off and settle):
- Lead.Driven.Aura is on;
- Rate 0 and Enabled;
- DrivenRate equals the ring's Full rate within 0.001;
- leadEmits >= 1 after LEAD_BEATS (2) Heartbeats: the first card comes at once;
- leadEmits rise by rate x LEAD_WINDOW = 3 +- LEAD_SLACK (1) over task.wait(LEAD_WINDOW = 6 s).

ok conditions for mark 11's itemLeadReading on the clone:
- exactly 1 lead among `_HoldersOf(clone, "Item")`, and it is Enabled;
- Rate 0 and DrivenRate equal to RateFull within RATE_EPSILON 0.001 (expected 0.45);
- the room row's leadEmits >= 1 within PREVIEW_WAIT, which proves room entries are on the clock.

- Marks 1, 3-7, 9 and 12 are unchanged by (b).
- Offline check of the clock against the reading (tools\driver_sim.py, output in driver-sim.txt):
  - 15,000 simulated runs at 0.5/s, at 60, 45, 40, 15 and 10 Heartbeats a second, with frame jitter of +-30% and hitches of 0, 0.5 and 2 s;
  - the first card came within 2 beats in 15,000 of 15,000 runs, and no step fired more than 1 card;
  - the window rose by 2 in 5548 runs, 3 in 9450 and 4 in 2: 0 fail 3 +- 1.
  - An earlier draft compared against rate x the measured seconds. It failed about 15% of runs, so the target is the nominal rate x LEAD_WINDOW (ISSUES #1).

PUBLISH SAFETY (Aiden may press Alt+P at any point, so every intermediate state was checked):
- (b) changes nothing a live player sees today. Every path is behind the Release 2 switches, which stay off until K3b:
  - CosmeticFx is required on a client only behind Theme.KitArt.Enabled. That is KIT_ART_ENABLED (IS_STUDIO) AND POLISH AND VOXEL3D, read at ClientMain:83.
  - Its other requirers are gated too:
    - WardrobeStage, via Wardrobe, only when Theme.Wardrobe.Enabled (WARDROBE_ENABLED = IS_STUDIO) at MetaUI:80;
    - ChestCutscene only with KitAssets.Enabled(), which is Theme.KitArt.Enabled unless the Studio override is set;
    - LootProbe is Studio-only.
  - Init returns before `running` when the switch is off, so no Heartbeat runs, no lead is driven and no attribute is written.
  - FxProbe is loaded only by CosmeticFx.Init under Config.IsStudio. WardrobeProbe is loaded only by MetaUI under Config.IsStudio. Both assert IsStudio.
- Theme.Fx.Cos.Lead is data. No live client or server code reads it; the server loads Theme and CosFx, and CosFx is unchanged.
- No remote, payload, DataStore, schema, template, manifest, asset or Workspace change.
- Intermediate states between the four writes are all inert live. In Studio:
  - New Theme with the old others leaves an unused row.
  - New CosmeticFx with the old FxProbe makes C134 marks 2, 8 and 10 read Rate 0 on leads and fail, in Studio only, until FxProbe lands.
  - The old WardrobeProbe ignores rates.
- No new switch was invented. The only lever is the spec's Theme row, Lead.Driven.
- When K3b turns Theme.KitArt on live, slow devices draw leads at the approved rate. That is the behaviour Aiden approved (ask 95) and R-L2's frame cost.

SPEC GAPS (how each was resolved):
1. "applyRates for a driven row (unless breaks.RateLeads)".
   - The break is folded into Driven at attach, not tested inside applyRates.
   - Otherwise a lead made driven before a flip would sit at Rate 0 with no clock until its tier changed.
   - _Break's dropAll (the spec's rule) makes the town reattach. A room entry reads the break when SyncPreview makes it. ISSUES #2 covers a room open during a flip.
2. D8's "Emit(1), Carry -= 1" is written as Emit(floor(Carry)), Carry -= that.
   - At MaxCarry 1 the two are identical.
   - With this form, Theme's MaxCarry comment ("the most cards one clock step fires") stays true for any later MaxCarry.
3. "DrivenRate 0.5" is not hard-coded.
   - The probes compute the expected rate from the ring's template the way CosmeticFx does (fullRateOf: RateFull, else Rate; on low-end LowRate, else x Item.LowEndRate).
   - It reads 0.5 for every aura ring today.
4. The probe readers follow Lead.Driven[kind] (pathOk).
   - A lever set false expects the Rate path, with no DrivenRate.
   - Every emitter that is not a lead must carry no DrivenRate. That is stronger than the spec, and catches a non-lead driven by mistake.
   - real.lead itself requires Lead.Driven.Aura on. With the lever off it fails, with a `why`, rather than pass on nothing.
5. Additions beyond the spec's words, which the reviewer may strike:
   - real.lead.first and LEAD_BEATS 2: D8's "first card at once";
   - WardrobeProbe's first card within PREVIEW_WAIT: room entries are on the clock;
   - the RateLeads control also requires pathOk false;
   - C134Caps crowd rows report `leads`.
6. The 3 +- 1 target uses the nominal LEAD_WINDOW, not the measured seconds (ISSUES #1). The measured seconds are reported.

REMOTES:
- None (no remote, payload, handler or caller touched; CosmeticFx sends nothing)

INTERFACE CONTRACT:
- Attributes:
  - ParticleEmitter "DrivenRate" (number), the value of Theme.Fx.Cos.Lead.RateAttribute.
  - Its one writer is CosmeticFx applyRates, on cloned lead emitters of driven rows only.
  - Readers: FxProbe (rateOf, pathOk, leadReadings) and WardrobeProbe (itemLeadReading).
- Config keys:
  - Theme.Fx.Cos.Lead.Driven = { Aura = true, Item = true }
  - Theme.Fx.Cos.Lead.MaxCarry = 1
  - Theme.Fx.Cos.Lead.RateAttribute = "DrivenRate"
- Studio API:
  - CosmeticFx._Break("RateLeads", on);
  - Debug() rows gain leadRate and leadEmits; the top level gains leads { driven, emits, off }.
- Authority: display only. The server owns nothing new.

INSTANCES CREATED:
- None (offline). The driver creates no instance; it writes one attribute on emitters CosmeticFx already clones.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no data change; schema-guard on the gate copy reads v3, ac396a5502ad4479, equal to the staged snapshot)

FIXES APPLIED:
- #1 [LOW] luau-reviewer-s11-auradraw.md #1, StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx startShot. The reviewer's replacement emit loop is used verbatim: a volume emitter's delayed EmitAt bursts only while its anchor holder is parented. VERIFIED: the 1115-byte block occurs exactly once in new\CosmeticFx.luau (script compare); prepared offline, not applied.

GATE RESULT (node T-Interactive/pipeline/foreman.mjs mirror-gate <scratch>\s11-leads\gate-copy; the copy is the committed voxelwars mirror folder with the four new files and their manifest rows, built like the earlier prep's make_gate.mjs):
```
remote-audit 0 (28 handlers, 55 callers) | exploit-lint 0 (155 files) | content-lint 0 (155 files)
schema-guard 0 (v3, ac396a5502ad4479) | selene 0 | stylua 0 (dirty 0) | totals: clean | blocking 0
MIRROR GATE PASSED - 155 mirrored script(s), place "VoxelWars" mirrored 2026-11-19T19:49:09.990Z. exit 0
```
- StyLua 2.5.2 --check on the four files: exit 0. Its control, a mis-formatted copy, exits 1.
- Selene 0.29.0 (std roblox): 0 errors, 0 warnings, 0 parse errors. Its control, an unused local, gives 1 warning and exit 1.
- new\ = lint\ = gate copy (cmp).
- The real src-mirror, state.json and buglist.md were not touched. After the gate run, `git status` shows only this report (untracked; nothing committed).

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  No Studio write was made this run. The offline files are checked instead:
  - bytes, djb2 and lines are in summary.json;
  - --!strict is on line 1 of all four, with LF, no BOM and a final LF;
  - new\ = lint\ = gate copy.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). No remote touched; remote-audit 0 on the gate copy.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1. Untouched (ReceiptService); no money code in these files.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No handler added or changed: onKill and onWin are byte-identical, and E5 and R3 are 0.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 3, unchanged. No DataStore code in these files.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
  - The game tunables are Theme.Fx.Cos.Lead rows, this project's effects config.
  - LEAD_BEATS, LEAD_WINDOW, LEAD_SLACK and RATE_EPSILON are test constants under the probes' test headers.
- [ ] Instances proved with search_game_tree / inspect_instance
  No instance was created. The Studio base was proved read-only instead: 155 / 1876576668, the six targets' bytes and djb2, no DevPlayLock, no AgentHelpers.
- [ ] get_console_output clean
  Not read. I made one read-only execute_luau and no write; nothing of mine could print.

ISSUES:
#1 [LOW]: The clock's held carry runs a driven lead a little under its rate
Location: StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx driveEntry (D8 as written: clamp at MaxCarry, then subtract)
Expected: exactly DrivenRate cards a second.   Actual: each card loses up to DrivenRate x dt of the next one. At 0.5/s that is about 0.8% at 60 Heartbeats a second and about 3% at 15.
Impact: none visible. It is on the safe side of the ledger: the count stays at or under rate x Lifetime.Max. It is the reason C134's lead reading compares against rate x LEAD_WINDOW (3 +- 1, 0 fails in 15,000 simulated runs) rather than rate x the measured seconds, which flaked in about 15% of runs.
Fix: luau-reviewer: judge it. No change proposed; the clamp is what stops catch-up bunching after a hitch.
#2 [LOW]: A room entry made before a RateLeads change keeps its mode until the next SyncPreview
Location: CosmeticFx _Break (RateLeads), roomEntries
Expected/Actual: the town reattaches at once; an open room's entries flip on their next SyncPreview.
Impact: Studio only; no probe flips RateLeads with a room open (only C134Aura's hub part uses it).
Fix: luau-reviewer: judge it; none proposed.
#3 [LOW]: make_fx_ladder --check differs after the apply
Location: T-Interactive/games/voxelwars/art/kit/fx/f2/ladder-checks.json (inputs: Theme.luau sha1)
Expected: --check ok.   Actual: Theme's sha1 goes from 7df1997d6228d960e2089a103e092937dbb83606 to 924783e48472f2df5961694c7e2e0265bcd4a362. The ladder numbers are unchanged: the parse shows only Lead added.
Impact: none in game; a tooling check reads red until refreshed.
Fix: Game Master: regenerate ladder-checks.json after the mirror, as in 6f272bb2.
#4 [LOW]: Not proven offline: the driver in play, the slow-device look and the frame cost
Location: CosmeticFx in a play session; retake part 2, D12 item 8 (Void Ring and Starwell at level 2 or below)
Expected: C134 12/12 with real.lead; a slow-device pair that shows ring and well with thinned motes.   Actual: not observable without a session. No Luau type checker ran; strict-mode warnings show only in Studio's Script Analysis.
Impact: a slip would show only when the modules load, in Studio.
Fix: Game Master: review, then the apply in the order above, the mirror, mirror-gate, and the Build Order step 4 session. Aiden's phone run after the Release 2 publish decides R-L2.

WAITING ON AIDEN:
- None new. The save ask (studio_ui, ask 88 and the spec's save ask) covers these four files once they are applied; saving publishes nothing.

TOTAL: 4 scripts prepared offline (0 written in Studio), 10660 lines (Theme 2336, CosmeticFx 2092, FxProbe 2627, WardrobeProbe 3605); 155 -> 155 scripts, digest 1876576668 -> 3902545831
READY FOR REVIEW
