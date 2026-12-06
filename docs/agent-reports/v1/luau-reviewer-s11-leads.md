<!-- Filed verbatim in substance by the Game Master from luau-reviewer's returned message (its harness writes no report files). 2026-11-20. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW cause 3 = R2-S11-QUALITYTHIN, option (b) "driven leads", review of a prepared change, 2026-11-20
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704). Offline review from files; no Studio call made
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s11-leads.md (returned here; the Game Master files it)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (D7, D8, D9, every (b) line, Checks, Build Order step 2, walkthrough, Risk Areas; G8 and G9 win where they differ)
Task: review the offline (b) delta (Theme, CosmeticFx, FxProbe, WardrobeProbe) plus my LOW #1 from luau-reviewer-s11-auradraw.md (startShot), before the apply
Scope: MEDIUM. I read the new CosmeticFx in full (2092 lines). For the other three I read the full diff, every enclosing function and the tail: Theme 1 hunk, FxProbe 20 hunks (plus settle, watch, resetAll, entriesFor, holdersOf, crowdReading, c134Aura, itemRates, run, Init), WardrobeProbe 5 hunks (plus waitUntil, clone, fxApi, the c134Room call site, Init). I checked 17 integration points:
- ClientMain:81-84; Theme:24-28, 848 and 940.
- MetaUI:79-80, 3051-3052 and 3089.
- ChestCutscene fxModulesNow and fxSlotOf (733-777) and Stop (1914-1918); Rewards:55-57.
- KitAssets.Enabled and _SetEnabled (108-113, 280-283).
- LootProbe:64; WardrobeStage:83 and 1543 (Strip); CosFx IsLead (326-335) and leadFaults (853-875).
- Every `.Rate` reader in the mirror: only FxProbe's streamOf and flashEmitters touch CosFx emitters; HubWorldFx and WorldProbe are their own system.
- Every `_Break` caller; ProcessReceipt and PurchaseFinished sites.
Out of scope: CosFx and FxHarness, which are unchanged (orig\ is byte-equal to the mirror).
Completeness: every in-scope script read to its last line, and the counts match:
- CosmeticFx line 2091 is `return CosmeticFx`, then a final LF (2092 split lines).
- FxProbe ends at `return FxProbe` (2627), WardrobeProbe at `return WardrobeProbe` (3605), Theme at `return Theme` (2336).
- The four orig\ files and CosFx/FxHarness are byte-equal to the committed mirror.
Play session: none

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (the scripter's gate copy: 155 scripts, 0 findings).
- My own re-run, on a copy I built myself (scratchpad\rv-leads\gate: the committed voxelwars content, foreman.json, releases with .schema-snapshot.json, selene.toml, stylua.toml and src-mirror, with the four new files and their manifest rows rewritten by my own rv.mjs):
  - MIRROR GATE PASSED, 155 mirrored scripts, exit 0;
  - remote-audit 0 (28 handlers, 55 callers), exploit-lint 0 (155 files), content-lint 0, schema-guard 0 (v3, ac396a5502ad4479, equal to the staged snapshot), selene 0, stylua 0 (dirty 0); blocking 0.
- My manifest rows equal the scripter's gate-copy rows (0 of 155 differ).
- new\ is byte-equal to lint\ and to gate-copy\.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Each rise from Off fires a lead card at once, so a crossing at the Off line adds cards beyond the ledger's model
Location: StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx:537-546 (applyRates, driven branch) and 1567-1572 (driveEntry)   (mirror after the apply: the same lines)
Expected: the prep's R-L4 text says the clock keeps the model "an upper bound", apart from one first card.
Actual: the code matches D8 as written: leaving rate 0 sets Carry = MaxCarry. Within DetachSeconds (5 s) the emitter is kept, so its earlier cards are still alive. Under the scan's hold (UpgradeHoldSeconds 1, the fall at once), an entry that crosses Range (60 studs) or the ledger's Off line about every 1.25 s or slower fires one card per rise. For a Min ring (0.25/s, Lifetime.Max about 4 s, 1 live modelled) that is up to about 3 live.
Impact: cosmetic. It is bounded to about 1 card per 1.25 s per crossing entity, and it only happens while you move along the 60-stud edge. Leads never flash, so D6 is untouched. The frame cost is a few cards against Caps.Hub 120. It does not happen in the room, because SyncPreview destroys the emitters.
Fix: architect. Decide whether the first card at once should wait for one interval since the lead's last card. No change is needed for this delta. If you adopt it, luau-scripter makes four edits: add `LastCard: number,` to `type Emitter`; add `LastCard = -math.huge,` after `Carry = 0,` in attach's row; and the two blocks below.
Current code (applyRates):
```lua
		if row.Driven then
			if row.DrivenRate <= 0 and rate > 0 then
				row.Carry = LEAD.MaxCarry
			end
```
Replacement code (applyRates, only if adopted):
```lua
		if row.Driven then
			if row.DrivenRate <= 0 and rate > 0 then
				-- Leaving rate 0: the first card at once, unless this lead's last card is
				-- younger than one interval at the new rate (a crossing keeps its rhythm).
				local since = os.clock() - row.LastCard
				row.Carry = math.min(math.max(row.Carry, since * rate), LEAD.MaxCarry)
			end
```
Current code (driveEntry):
```lua
			if cards >= 1 then
				row.Emitter:Emit(cards)
				row.Carry -= cards
```
Replacement code (driveEntry, only if adopted):
```lua
			if cards >= 1 then
				row.Emitter:Emit(cards)
				row.Carry -= cards
				row.LastCard = os.clock()
```
- A fresh row (attach, RateLeads flip, SyncPreview) has LastCard -math.huge, so C134's first-card readings are unchanged.

#2 [LOW]: Pulling the Aura lever makes C134 mark 8 impossible to pass
Location: StarterPlayer.StarterPlayerScripts.Controllers.FxProbe:1487-1551 (leadReadings)
Expected: R-L2 names Theme.Fx.Cos.Lead.Driven.Aura as a slow-phone lever (a Theme row and a publish).
Actual: with the lever false, real.lead.ok is false by design (`lever and ...`). Its RateLeads control cannot fail either: pathOk(off, true, "Aura") then expects the Rate path and returns true, so `offPath == false` fails. Mark 8 then fails both ways and FxMarks stays below 12, the K3b precondition. The Item lever is supported: itemRates' pathOk and itemLeadReading's driven-false branch follow it.
Impact: none today. It is a trap for a later lever change.
Fix: architect. Add one line to R-L2 / D8: pulling Lead.Driven.Aura is a reviewed change that also changes mark 8's lead reading and its control in the same write. No code now.

KID SAFETY:
- Paid grants: none touched. These are display-only client modules: CosmeticFx sends nothing. PurchaseFinished appears only in the server's PassService and ReceiptService, which are unchanged.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:82, untouched.
- PolicyService: not applicable; no paid random items or trading.
- Free text between players: none. No TextBox or text path in the four files. WardrobeProbe's Studio-only Locker_Equip:FireServer is pre-existing and unchanged.
- Client-supplied amount, reward, position or outcome: none. No remote, handler or payload changed; onKill and onWin are byte-identical.

VERIFIED CORRECT:
- Security and publish safety (item 6). Nothing a live player sees changes after any of the four writes:
  - Theme:25 KIT_ART_ENABLED = IS_STUDIO; Theme:848 KitArt.Enabled = KIT_ART_ENABLED and POLISH and VOXEL3D; Theme:940 Wardrobe.Enabled adds WARDROBE_ENABLED = IS_STUDIO.
  - ClientMain:81-84 requires and Inits CosmeticFx only under Theme.KitArt.Enabled.
  - MetaUI:79-80 requires Wardrobe (and through it WardrobeStage:83, which requires CosmeticFx at module scope, never Init) only under Theme.Wardrobe.Enabled.
  - MetaUI:3051 loads WardrobeProbe under Config.IsStudio, and MetaUI:3089 loads LootProbe under Config.IsStudio and KitArt.
  - ChestCutscene requires CosmeticFx lazily, only after `KitAssets.Enabled()` (fxSlotOf:771). KitAssets.Enabled = ROWS.Enabled unless the override is set, and _SetEnabled asserts IsStudio.
  - Init returns before `running`, the Heartbeat and the Folder when the switch is off, so live there is no clock, no Emit and no attribute.
  - The probes assert Config.IsStudio (FxProbe:2617, WardrobeProbe:3594), and every CosmeticFx Studio API calls assertStudio.
  - CosmeticFx's module scope only reads tables (`LEAD = COS_FX.Lead`).
  - Theme.Fx.Cos.Lead is frozen data (deepFreeze), and no code iterates Fx.Cos keys.
- Each intermediate state (item 7) is safe:
  - After Theme: an unread row.
  - After CosmeticFx with the old probes: leads are driven in Studio. The old FxProbe reads e.Rate, so C134 marks 2, 8 and 10 fail, in Studio only. The old WardrobeProbe, LootProbe and CutsceneProbe read no Rate.
  - After FxProbe: marks read the driven path, and mark 11 passes without itemLead.
  - Live, every step is inert. Theme must go first: with an old Theme, LEAD is nil and attach errors inside step's pcall.
- D8 (item 2):
  - Attach flag: `Driven = lead and LEAD.Driven[entry.Kind] == true and not breaks[RATE_LEADS]` (617). It is read at attach for town, fixture and room rows. Stream is no Driven key. Validate's leadFaults guarantees exactly one lead per Aura or Item template, none on KillFx, WinFx or DropTrail, and no lead that flashes, bursts or orbits.
  - applyRates (537-547): the rate is computed exactly as before (Full, Quiet, Min = MinRate on both paths, low-end LowRate or x LowEndRate, flash mute). For a driven row:
    - leaving 0 sets Carry = MaxCarry;
    - DrivenRate = rate, SetAttribute(RateAttribute, rate), Rate 0, Enabled = rate > 0;
    - any other change keeps Carry.
  - applyRates runs only on a real tier, low-end or mute change (setTier's early return), so there is no per-frame SetAttribute. The only writes to `.Rate` in the file are these two lines.
  - Off: DrivenRate 0, so no clock; the live cards finish, so nothing pops. Detach, dropAll, host gone, _ClearFixtures and room clear go through destroyHolders, which destroys the emitters (and their attribute) and clears the rows. No leak.
  - driveLeads and driveEntry (1562-1587) walk `entries` and `roomEntries` only, never `shots`.
    - The guard is `row.Driven and row.DrivenRate > 0 and row.Emitter.Parent`. A destroyed emitter has Parent nil; a host only parented to nil is dropped by the next scan within 0.25 s.
    - Carry is clamped to [0, MaxCarry]. `Emit(floor(Carry))` equals D8's Emit(1) at MaxCarry 1.
    - A hitch, sleep or breakpoint fires at most 1 card. The loop allocates nothing per frame.
  - step (1589-1606): dt = now - lastStep, 0 on the first step, with lastStep kept. The order is scan, orbitAll, driveLeads, followVolumes, fadeBeams, all inside the pcall. A row attached by this frame's scan fires its first card in the same frame.
  - The hold delays a rise, so the lead runs at the held tier's rate. Min runs at MinRate. Low-end runs at the low-end rate. A Rate-0 Enabled emitter emits only through Emit, which is P-EMIT's B configuration.
  - Single-threaded: probes calling _ScanNow between Heartbeats change only Carry or DrivenRate, which the next step reads.
  - No new Connect, no yield, no instance created.
- D9 (item 3):
  - infoOf, costAt, entryLive, scan (ledger, hold, AttachPerScan, flash pass), roomFlashPass, setTier, CosFx and FxHarness are byte-unchanged.
  - largeCards = (driven ? DrivenRate : Rate) x Lifetime.Max, under the same Enabled, Parent, Lead and Large guards, so the numbers are the same for the same tiers.
  - emittersOn still counts Enabled; Enabled semantics are unchanged.
  - New readings: rows gain leadRate and leadEmits; top level gains leads { driven, emits, off }.
- RateLeads (item 4): the break restores today's path exactly.
  - _Break on a real change calls dropAll and sets nextScan = 0, so every town and fixture entry reattaches with Driven false.
  - The else branch is the old `Rate = rate; Enabled = rate > 0`. No attribute is written, the clock skips every row, and emitterReading reads e.Rate.
  - Only the additive Debug fields and the unrelated startShot change differ.
  - resetAll and run's error path reset the break. `changed` stops a needless dropAll.
- Probes (item 5):
  - rateOf, pathOk and fullRateOf (436-463) mirror CosmeticFx's ratesOf. pathOk follows Lead.Driven[kind], and requires a non-lead (or a lead of a non-driven kind) to carry no DrivenRate.
  - minOk, ownAura and itemRates add rateOf and pathOk; itemRates checks pathOk for every emitter at every non-Off tier.
  - leadReadings runs its control first: RateLeads on, settle (synchronous via _ScanNow), and the ring must read Rate == fullRateOf, DrivenRate nil and pathOk false. Then off: settle, LEAD_BEATS Heartbeats, Rate 0, Enabled, DrivenRate within EPSILON of fullRateOf, `before >= 1`, and a rise within 3 +- 1 over task.wait(6).
  - Because settle attaches synchronously, `first` really discriminates: without the MaxCarry start the card would come about 2 s later, not within 2 beats.
  - Mark 8's control is the AND of OLD_FEET, AuraInMatch, PointMotes and RateLeads. Mark 2's crowd rows gain `leads` (informational). The controls of marks 2, 10 and 11 are unchanged.
  - WardrobeProbe itemLeadReading (3174-3223):
    - _HoldersOf(clone, "Item") falls back to the room entry, because the clone is never a town host;
    - exactly 1 lead, Enabled, on its lever's path, DrivenRate equal to fullRateOf within RATE_EPSILON;
    - the room row's leadEmits >= 1 within PREVIEW_WAIT;
    - it is called once, while Head_PrismHalo is tried on, before TrayRemove. KeepFx is untouched.
  - Marks 1, 3-7, 9 and 12 are unchanged: streamOf (streams are never driven), flashEmitters (leads never flash) and the Trail, Kill, Win and Off readings have no hunk.
  - LEAD_BEATS 2, LEAD_WINDOW 6, LEAD_SLACK 1 and RATE_EPSILON 0.001 are named test constants under the test headers.
  - Every new local function is defined before use, and Selene reports 0 undefined or unused.
- LOW #1 block (item 8): my 1114-byte replacement block occurs exactly once (CosmeticFx line 1179), verbatim, and the old `shot.Token == token and e.Parent then` test is gone.
  - In context: addShotVolumes runs before startShot in both playKillAt and playWinOn. A volume part holds exactly one emitter (makeVolume). KillFx has no volumes, and a holder emitter has anchor nil, so both keep the old test.
- Data: no DataStore, schema or remote code. schema-guard is v3, ac396a5502ad4479.
- Memory and lifecycle (item 9):
  - The DrivenRate attribute dies with each emitter. Room entries are cleared by ClearPreview and SyncPreview, so the room clone leaves nothing behind (WardrobeStage Strip(clone) at 1543 strips the copied town holders).
  - task.delay closures in startShot are bounded by FxSeconds. No new connection.
- File identity (my rv.mjs):
  - manifest against disk: 0 mismatches over 155 rows;
  - the four new files match 90770/2264698217, 72431/2744569665, 97308/880669183 and 123409/3625568162;
  - digest chain 1876576668 -> 2477229168 -> 2215151028 -> 3169336016 -> 3902545831, exact;
  - all four are LF, no BOM, `--!strict` on line 1, with a final LF and 0 trailing-whitespace lines. WardrobeProbe is 121,031 characters, under the 200,000 limit.
- Conventions: every tunable is a frozen Theme.Fx.Cos.Lead row. Strict annotations are on the new types and functions (`lastStep: number?` is refined in the same pattern as the existing `lowOverride`). StyLua and Selene are clean.
- Not confirmed (for the Build Order step 4 session):
  1. real.lead in play: rose within 2-4, first >= 1, and its control (Rate 0.5, DrivenRate nil, pathOk false).
  2. Walkthrough step 5: Fx_AuraRing reads Rate 0, DrivenRate 0.5, Enabled.
  3. Marks 2, 10 and 11 green on the driven path; itemLead.leads == 1 for Head_PrismHalo.
  4. No "[CosmeticFx] a frame failed" over the session.
  5. C134Aura's hub part takes about 7 s longer; it must still fit the Client invoke.
  6. C135 rerun: the chest reveal's aura lead driven, and room 0 after Stop.
  7. D12 item 8, the slow-device pair.
  8. No Luau type checker ran; strict-mode warnings show only in Script Analysis.
  9. Issue #1's crossing behaviour was not observed.

RULINGS:
- SPEC GAP 1 (the break folded into Driven at attach): accepted. It is better than testing inside applyRates, because a row is wholly on one path for its life and a flip can never leave Rate 0 with no clock.
- SPEC GAP 2 (Emit(floor(Carry))): accepted. It is identical at MaxCarry 1 and keeps Theme's comment true. A MaxCarry below 1 would silently stop the leads, but mark 8 would catch it.
- SPEC GAP 3 (the expected rate from the template, through fullRateOf): accepted. It reads 0.5 today.
- SPEC GAP 4 (pathOk follows the lever; non-leads must carry no DrivenRate; real.lead needs the Aura lever): accepted. Issue #2 records the lever trap.
- SPEC GAP 5 (first and LEAD_BEATS, WardrobeProbe's first card, the control's pathOk test, crowd `leads`): all kept.
  - first and LEAD_BEATS discriminate, because settle is synchronous.
  - WardrobeProbe's first card proves room entries are on the clock, not "at once"; that is how it is worded, so it is fine.
- SPEC GAP 6 (the nominal LEAD_WINDOW target): accepted. A measured-seconds target turns rose 2 against 3.02 into a false fail.
- Scripter LOW #1 (the held carry runs a lead slightly under rate): accepted, no change.
  - The loss per card is at most DrivenRate x dt (on average half that): at 0.5/s, at most 0.83% at 60 Hz and 3.3% at 15 Hz.
  - It is on the ledger's safe side, and the clamp is what prevents bunching.
  - driver_sim.py models the probe sequence faithfully: 15,000 runs, first card 15,000/15,000, at most 1 card per step, 0 fails against 3 +- 1.
- Scripter LOW #2 (a room entry keeps its mode until the next SyncPreview): accepted. Studio only, and no reading flips RateLeads with a room open.
- Scripter LOW #3 (make_fx_ladder --check): accepted. Game Master: regenerate ladder-checks.json after the mirror.
- Scripter LOW #4 (not proven offline): accepted; see Not confirmed.

WAITING ON AIDEN:
- None. The existing save ask (studio_ui, with ask 88) covers these four files.

FIX ORDER: n/a; nothing blocks. Issues #1 and #2 are architect decisions for later. Apply notes:
- DevPlayLock nil. Confirm Studio's before values first: 90107/385087891, 66770/2073703289, 89927/3028550420, 120000/3603604762.
- One write per file, in this order (Theme must go first):
  1. Theme -> 90770/2264698217, digest 2477229168
  2. CosmeticFx -> 72431/2744569665, digest 2215151028
  3. FxProbe -> 97308/880669183, digest 3169336016
  4. WardrobeProbe -> 123409/3625568162, digest 3902545831
- Read each back by bytes and djb2; re-list the studio_id and recheck the hashes if Team Create drops.
- Then the mirror, mirror-gate (0 findings), the ladder-checks refresh, and the C134 session.

VERDICT: PASS
