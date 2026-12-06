=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 F round 2 budgets (R2-S11-F2), PREP ONLY (offline), 2026-11-19
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704). I made no Studio call in this run, not even a read. The repo mirror equals Studio: 155 scripts, digest 2884464183.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-f2-budgets-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-f2-budgets.md (D1-D6, Script Modifications, the C134 marks table, Data Flow and Config, Build Order 1b/1c, the walkthrough). Asks 90-93 were approved 2026-11-19. Oracle: art/kit/fx/f2/ladder-checks.json (experience-designer's Python twin, tools/kit/make_fx_ladder.py).
Mode: E cross-cutting (Theme, CosFx, CosmeticFx, FxProbe, FxHarness), prepared offline; nothing applied
Task: prepare the spec's Script Modifications for review, exactly as specified, and report every choice I made and every point where the spec conflicts with the code.

SUMMARY
- All five files are prepared. The mirror-gate passes on a copy (0 findings). StyLua and Selene are clean.
- A JavaScript port of Allocate, SceneSum, MaxCrowd and TemplateLive reproduces every D3 number exactly (0.00 difference against a 0.011 limit). It runs over the real templates (43f with 43g's 10 redone templates swapped in).
- The port also agrees with the Python twin on 69 of 69 checks:
  - every crowd row: spent, tier counts and `granted` per step;
  - the 200.38 control;
  - MaxCrowd, checked on the ledger at n and at n + 1;
  - Min for all 34 templates;
  - the break-on-fail vector (117.60, grants 3/1/2/2/11/0/0);
  - both tight edges.
- One part is stopped (SPEC GAPS #1): C134 Kill's flash duck cannot pass as written, because your own Head_PrismHalo uses 2 of the 3 flashes first.
- Two spec readings would break under the flash pass. I prepared a minimal isolation for them and flagged it (SPEC GAPS #2).
- FxMarks stays 12. Every guard and switch line is byte-identical. The live game (v620) is unchanged.

DECISIONS (where the spec left the detail to me; each kept minimal)
1. Min rate, one rule. Min is the lead emitter alone at its low-end Quiet rate: LowRate if it has one, else (RateQuiet, else Rate) x Item.LowEndRate. The rate is the same on both paths. Every other emitter, and any burst, counts 0.
   - This one rule gives exactly both of the spec's cases: an item lead counts RateQuiet x 0.5 x Lifetime.Max, and an aura ring counts LowRate x Lifetime.Max.
   - It keeps Luau's `or` semantics, so a LowRate of 0 stays 0.
   - CosmeticFx's MinRate is the same rule (`lowRate or quiet * LowEndRate`), and applyRates never halves it again on low-end.
2. TemplateFlashes. It counts loop emitters only: the sum of ceil(Flash x the tier's rate - 1e-9).
   - A one-shot's flashes are its FxFlashes, which D6 counts for KillFx and WinFx.
   - An emitter adds to the sum only when Flash x rate is above 0, so the result never comes out as -0.
3. Validate's Min rule: "Min below the next tier up" on both paths. That is Quiet for an item and Full for an aura.
   - The spec says "Min below Quiet for items". I added the aura case and the low-end path.
   - Reason: the hold's proof (applied rank at or under the ledger's, so applied cost at or under the ledger's) needs cost to rise with tier on every path. All 34 templates pass.
4. SceneSum's synthetic crowd. You stand at 0 and the others are 2 studs apart.
   - When the last wearer would be past Range (only above 31 players), the spacing shrinks to Range / (crowd - 1), so every wearer stays in range.
   - Every DesignCrowd keeps the spec's 2-stud spacing, and so does the oracle.
5. MaxCrowd uses the formula: reserve + your own Full + (n - 1) x the floor per player, within the cap, with 1e-9 of slack. It returns math.huge if nothing floors.
   - It is proved equal to the ledger's hard stop in all 6 scene and path pairs: hardStop is 0 at n and 1 at n + 1 (port and oracle).
6. A candidate carries a Quiet cost only for items. D1 says Quiet is "not used" for auras and "none" for streams.
7. Debug().live prices each town and room entry by the cached TemplateLive cost at every tier, the same numbers the ledger spent. The spec named only Min for this.
   - So live <= ledger.spent holds exactly, with no Fx* rounding drift.
   - On today's templates, Fx* equals TemplateLive for 34 of 34 (port). Shots keep their Fx* budget.
8. The hold.
   - A rise waits UpgradeHoldSeconds after the ledger first wants that tier. If the wanted tier changes, the wait restarts.
   - A fall applies at once. Your own entries skip both the hold and the attach budget.
   - An entry the attach budget turns away keeps the hold it already served. I fixed a bug in my first draft here: it reset the hold, so each batch of 8 would have waited another second.
9. The flash pass is first-fit ("it fits or it is flash-muted"; a muted entry does not end the walk).
   - Order: yours first, then by distance; one character's entries in Ladder.FlashKinds order (the trail, then the hat or cape).
   - Under NoFlashGuard nothing is muted, and `used` reports the unguarded sum. That is the control's "used > 3".
10. One-shots. A flashing, non-preview shot is registered, then `pcall(scan, os.clock())` runs, then it emits. Its endShot sets nextScan = 0.
    - Why the pcall: the scan runs inside a remote handler. A throw there would leave a registered shot holding the KillFx cap.
11. Debug's town rows gain `distance`, `flashes` and `muted`, so the probe can re-walk the flash pass ("exactly the walk's first fitting sources unmuted").
    - `inRange` counts characters with a candidate in range.
    - `largeCards` sums Rate x Lifetime.Max over the enabled lead emitters whose template lead has a Size key of at least LargeCardStuds (after SizeScale).
    - When the switch is off, scan also clears the last ledger, so Debug never shows a stale one.
12. Theme. I added casts so a scene string can index the tables in strict mode, as Quotas already does: Floor `:: { [string]: boolean }` and DesignCrowd `:: { [string]: { number } }`. The rest is the spec's literal rows.
    - CosFx.Worst reads a non-number field as 0, so the module stays throw-free as its contract says.
13. FxHarness.
    - MIN is the 5th BUDGETS column, checked on both paths. The 5 trails without a stream default to { 0, 0, 0, 0, 0 }.
    - CROWD's Room row is keyed [1] (the room shows one wearer, the clone).
    - capsMark also requires C134Caps' own `ok`. Its new client checks (shown counts, the far rig, the Min leads, the mixed ring, the flash walk) live only there.
    - resetOverrides resets `_SetLedger(nil)` in place of the Hub/Aura quota. No `_SetQuota` call is left in the harness or the probe, and CosFx._SetQuota stays for Room, KillFx and WinFx, as the spec says.
14. C134 Caps crowd n. It is you plus (n - 1) HUB_WORST rigs on rings at 5-55 studs (spread round you by a 137.5-degree step), plus one rig at 61.
    - So the 24 crowd is "24 rigs", and `shown.aura == 24` counts you.
    - The reading first checks that you wear an aura and an item, and says why if not.
15. The C134 Caps mixed ring, added at the Game Master's request. It is the break-on-fail vector for your in-play wear.
    - Rigs: 23 rigs at 5, 7, ..., 49 studs, alternating Head_FlameHalo and Cape_Thunder, each with Aura_Fireflies and Trail_Void.
    - Real path: some item rig is at Min, and the item tiers never rise with distance.
    - Control: `_SetLedger(false)` leaves no item at Min, so the check fails.
    - Port, with you in PrismHalo: break-on-fail puts everything from 29 studs at Min (117.60 is the oracle's own-FlameHalo case; this ring gives 119.93). Skipping would make Thunder at 31, 35 and 39 Quiet behind Min wearers, and the reading fails.
16. Field renames forced by mark 9 (items keep their tiers at a win).
    - C134Kill's win part now reports `streamsOff` and `itemsKept`. The NoWinPause control reads your stream ("the streams keep playing"), and `resumed` waits for your stream.
    - FxHarness winMark and itemsMark read the new fields (see SPEC GAPS #3).
17. The probes settle before they read a fixture's tier: they scan every frame until Debug().held == 0 and attachWaiting == 0, for up to UpgradeHoldSeconds + 2 s.
    - The sampler also tracks ledger.spent and flashes.used, and "within" now needs spent <= cap as well.
18. C134Frames and C134CrowdHold. CrowdHold's 23 rigs plus one at 61 wear every aura, trail and item in turn.
    - Frames reads the switch off (the same rigs, no effects), 8 spread, 24 spread, and 24 dense (rings at 3-15 studs).
    - It records dt mean and p95 in ms, and Stats under pcall. It has no pass or fail, and returns "RenderStepped is 0" if no frame comes within 1 s.

SPEC GAPS
#1 [STOPPED, not implemented] C134 Kill's flash duck (mark 7's addition and its NoFlashGuard control) cannot pass as written.
- The cause: t134Begin dresses you in Head_PrismHalo, and it is Full in a match: Spark RateFull 2 x Flash 1 = 2 flashes. The walk counts yours first.
- A Trail_Storm rig's bolts need 3 (ceil 2.5). So they are muted before the Thunderclap (3 - 2 = 1 left), during it (2 - 2 = 0) and after it. They never "come back".
- Port (port/duck-output.txt): `before (budget 3): you:PrismHalo@Full=2, 6:Storm@Full=3 MUTED`; and the same during the Thunderclap.
- Prepared instead: mark 7 is as today, plus live <= 106 fighting and at the win (the Debug cap is now 106). The NoFlashGuard break exists and is exercised by C134 Caps.
- Options for the architect, either one a few lines in C134Kill:
  - (a) put a Cape_Thunder rig at 4 (the nearest wearer, Full, muted) and a Head_Crown rig at 6 (Quiet, 1 flash). The port shows the Crown fits before the Thunderclap (2 + 1 = 3), is muted during it (budget 2), and comes back after.
  - (b) make the duck read "the budget drops by 1, and the muting equals the walk's, then the budget comes back", as C134 Caps does.

#2 [RESOLVED IN THE PROBE, please confirm] The flash pass changes rates that two readings pin.
- C134 Trail's "rates 2.5 and 3": in the hub your PrismHalo (2 flashes) comes first, so a Trail_Storm rig's bolts (3) read Rate 0.
- C134 Items' "rates as today": the port's walk mutes the 5-stud Head_FlameHalo (Full, 2) and the 45-stud Head_Crown (Quiet, 1).
- Prepared: those rate readings run with `_Break("NoFlashGuard", true)`, cleared after them and in resetAll. C134 Caps tests the pass itself.
- Alternative: flash-aware rate checks (Flash emitters at 0 when Debug's row is `muted`). They are weaker for Trail_Storm, because its bolt Rate 2.5 would never be read.

#3 [A READER THE SPEC MISSED, handled] FxHarness winMark and itemsMark both required C134Kill's `itemsOff == true` (items paused at a win). Mark 9 now keeps the items, so they read `streamsOff` and `itemsKept` instead (decision 16).

#4 [A NUMBER THAT DOES NOT REPRODUCE, note only] D4 says "a crowd of 24 arriving attaches over about 0.75 s".
- AttachPerScan counts entries, and a player has up to 3 (aura, stream, item). So 24 HUB_WORST arrivals settle at 2.25 s with 0.25 s scans (1 s hold, then about 1.25 s of attaching), or 1.08 s when the probes scan every frame (port/scan-sim-output.txt).
- No code was stopped. If 0.75 s matters, the lever is AttachPerScan 24 (a Theme row).

THE PORT (offline; JavaScript, not Luau)
- What it is, all in s11-f2b\port\:
  - templates.mjs parses the 34 templates from world/43f with world/43g's 10 swapped in.
  - cosfx-port.mjs ports emitterLive, TemplateLive (Full, Quiet, Min), IsLead, TemplateFlashes, Worst, Allocate, SceneSum and MaxCrowd line for line from new/CosFx.luau. It carries one port-only `skip` option to show the vector.
  - scan-sim.mjs ports CosmeticFx's scan core: candidates, Allocate, the D4 hold and attach budget, and the D6 flash pass.
- run.mjs gives 161 ok and 0 MISS (port/run-output.txt), against the spec's D1 and D3, the FxHarness tables and the client scenes:

| Scene | Players | Normal: spec / port | Items F/Q/Min, auras F/Min, streams | Low-end: spec / port | Items F/Q/Min, auras F/Min |
|---|---|---|---|---|---|
| Hub | 6 | 108.22 / 108.22 | 2/4/0, 6/0, 6 | 39.18 / 39.18 | 2/4/0, 6/0 |
| Hub | 8 | 118.46 / 118.46 | 2/6/0, 6/2, 6 | 45.30 / 45.30 | 2/6/0, 6/2 |
| Hub | 12 | 118.94 / 118.94 | 2/10/0, 4/8, 4 | 57.54 / 57.54 | 2/10/0, 6/6 |
| Hub | 16 | 119.94 / 119.94 | 2/10/4, 3/13, 4 | 59.51 / 59.51 | 2/10/4, 3/13 |
| Hub | 24 | 117.34 / 117.34 | 2/5/17, 3/21, 3 | 59.47 / 59.47 | 1/0/23, 3/21 |
| MatchFight | 8 | 104.22 / 104.22 | 2/4/2, -, 8 | 45.24 / 45.24 | 2/6/0 |
| MatchFight | 12 | 105.10 / 105.10 | 2/3/7, -, 8 | 52.42 / 52.42 | 2/9/1 |
| MatchWin | 8 | 104.22 / 104.22 | 2/4/2, -, 0 | 52.68 / 52.68 | 1/4/3 |
| MatchWin | 12 | 105.10 / 105.10 | 2/3/7, -, 0 | 52.44 / 52.44 | 1/0/11 |
| Room | - | 89.87 / 89.87 | quotas | 46.45 / 46.45 | quotas |

- More results:
  - Control (`_SetLedger(false)`, Hub 24, normal): 200.38 / 200.38, granted 3/1/2/2/22/3/3.
  - MaxCrowd, normal / low-end: Hub 49 / 26, MatchFight 55 / 27, MatchWin 34 / 12. Every one reproduces, with hardStop 0 at n and 1 at n + 1.
  - hardStop is 0 in every D3 row.
  - `Allocate([])` returns no tiers and spent = reserve.
  - 3000 random crowds: max(spent - cap) is -0.0088 whenever reserve plus your own Full fits.
- Templates: Fx* equals the emitters' TemplateLive on all four paths for 34 of 34.
  - Min, the same on both paths: auras 1.0; FlameHalo 0.96; PrismHalo 0.9; Starfall 1.0; Void 1.0; the 4 Legendary 0.5; every trail, KillFx and WinFx 0.
  - Leads: one per aura and item template (AuraRing_1, or the Body or Accent role), none elsewhere.
  - TemplateFlashes Full / Quiet / Min: Storm 3/3/0, Crown 3/1/0, Thunder 3/1/0, FlameHalo 2/0/0, PrismHalo 2/0/0, Starfall 3/0/0, Lantern 2/0/0, Phoenix 2/0/0; the rest 0.
- Against the oracle, oracle.mjs gives 69 of 69 (port/oracle-output.txt):
  - 18 crowd rows (spent, `granted` per step, hardStop, reserve, floor, all tier counts per kind), the control, 6 MaxCrowd pairs (with ledger live at n and n + 1), and 34 templates' min/minLow/full/quiet/low/lowQuiet/lead;
  - vectors.breakOnFail: 117.60 with 3/1/2/2/11/0/0 and every tier equal. The port-only skip gives 119.60 with 3/1/2/2/13/0/0. Static Crackle at 28 and 32 is Min with break-on-fail and Quiet with skipping;
  - edges: Hub 16 normal refuses the 11th Quiet item at 24 studs by 0.06, and spends 119.94 (0.06 under). MatchWin low-end MaxCrowd is exactly 12, with 0.56 to spare.
- What the client readings should show in play (port, with your wear: PrismHalo, Aura_Void, Trail_Void):
  - C134 Aura hub: 5-25 Full, 40 and 55 Min, 61 Off.
  - C134 Items, hub and match, both paths: yours and 5 Full, 20-50 Quiet, 70 Off.
  - C134 Caps HUB_WORST crowds, spent normal / low-end: 8: 117.79 / 44.96; 12: 118.27 / 57.20; 16: 119.27 / 59.01; 24: 119.15 / 59.67. In every crowd, n of n show their aura and item, and 61 is Off. The client control at 24 with the ledger off: 199.71 > 120.
  - Flash crowd: used 3 (your PrismHalo 2, then the 10-stud Crown Quiet 1); unguarded 31.
  - Mixed ring: Min from 29 studs.
- scan-sim.mjs: invariants hold at every scan in 5 scenarios.
  - The scenarios: 24 arriving, at 0.25 s scans and at frame scans; 40 wearers moving with low-end flipping for 200 s; 12 in a match with kills, a win and low-end flipping; and the flash crowd.
  - The invariants: applied cost <= ledger.spent - reserve (max over all scans 0.000000), no applied tier above the ledger's, and flashes used <= budget.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (prepared offline in the scratchpad; not applied in Studio)
- ReplicatedStorage.Shared.Theme (ModuleScript, 2268 -> 2307 lines): what changed:
  - Caps.Match 80 -> 106;
  - Quotas Hub/Match keep only KillFx/WinFx; Room unchanged;
  - new Ladder (Hub 7 steps, Match 4, Floor, KindOrder, FlashKinds, LeadRoles, LeadAttachments, UpgradeHoldSeconds 1, AttachPerScan 8, LargeCardStuds 3, DesignCrowd);
  - Item.PauseAtWin = false;
  - comments.
  [surgical]
- ReplicatedStorage.Shared.CosFx (ModuleScript, 675 -> 1064 lines): Tiers.Min, IsLead, the Min branch in TemplateLive, TemplateFlashes, Worst (public), Allocate, SceneSum(scene, lowEnd, crowd?) on the ledger, MaxCrowd, Validate's lead, Min and crowd rules (the quota-only scene loop dropped), `_SetLedger`. Rank and RankEntry are removed. [rewrite]
- StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (ModuleScript, 1261 -> 1605 lines): what changed:
  - the per-template cache (Costs, Flashes, Large);
  - one candidate list and Allocate a scan, with the match reserve;
  - the D4 hold and the attach budget;
  - the D6 flash pass, with FlashMuted;
  - Min rates;
  - orbits on Full and Quiet only;
  - the flashing one-shot runs the scan before it emits, and its end rescans;
  - the Debug additions;
  - `_Break` accepts "NoFlashGuard".
  SyncPreview, PlayPreview, ClearPreview, Strip, Init and every Studio setter are byte-identical. [surgical, 28 hunks]
- StarterPlayer.StarterPlayerScripts.Controllers.FxProbe (ModuleScript, 1276 -> 1924 lines): what changed:
  - C134Caps rewritten (crowds, mixed ring, flash crowd, the ledger-off control);
  - C134Trail with STREAMS;
  - C134Aura's hub tiers and Min leads;
  - C134Items for the hub and match alike, with orbit moves equal to the wanted count;
  - C134Kill's win part (streamsOff, itemsKept);
  - settle and watch;
  - C134Frames and C134CrowdHold;
  - resetAll also clears `_SetLedger` and NoFlashGuard.
  [surgical plus one section rewrite]
- ServerStorage.VoxelTest.FxHarness (ModuleScript, 1230 -> 1293 lines): what changed:
  - BUDGETS gets the F2 rows and the MIN column;
  - SCENES becomes CROWD and MAXCROWD;
  - CONTROL_NOLEDGER 200.38;
  - capsMark on crowds;
  - winMark and itemsMark read itemsKept and streamsOff;
  - the reset calls `pcall(CosFx._SetLedger, nil)`.
  [surgical]
- Line counts follow the mirror manifest's convention (split on newline); wc -l is one less.

THE NUMBERS (summary.json)
| Script | Old bytes / djb2 | New bytes / djb2 |
|---|---|---|
| ReplicatedStorage.Shared.Theme | 86179 / 1738746139 | 88584 / 1406261756 |
| ReplicatedStorage.Shared.CosFx | 22632 / 2649558527 | 36591 / 3949760175 |
| StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx | 38570 / 3421878540 | 51201 / 467402423 |
| StarterPlayer.StarterPlayerScripts.Controllers.FxProbe | 45937 / 1660042331 | 68947 / 1333301907 |
| ServerStorage.VoxelTest.FxHarness | 40339 / 1455563822 | 42621 / 3792016887 |
- Place digest, with s11-aura1\tools\digest.mjs (copied to s11-f2b\tools):
  - It reproduces 2884464183 from the unchanged src-mirror/.mirror-manifest.json (mirrored 2026-11-18T22:13:52.756Z), and again with the five orig files swapped in. All five orig files equal the mirror byte for byte.
  - Expected after the apply: 3737216605 (155 scripts, 5 rows changed).
  - Schema v3 is unchanged (hash ac396a5502ad4479).
- The largest new Source is 88,584 characters (Theme), under Studio's 200,000-character write limit.

THE DIFF (3024 lines in all, over the ~1500 limit, so here are the paths and the key hunks)
- Files, all under C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-f2b\ :
  - f2b.diff (all five); Theme.diff 90, CosFx.diff 712, CosmeticFx.diff 722, FxProbe.diff 1233, FxHarness.diff 267 lines;
  - new\ (the complete new files; LF, StyLua-formatted) and orig\;
  - summary.json, digest.txt, checks.txt (98 of 98), stylua-check.txt, selene.txt;
  - gate-copy-output.txt and gate-rows.txt;
  - port\ (with its outputs) and tools\ (edit_fxprobe.py, edit_fxprobe2.py, edit_fxharness.py, put-new.mjs, checks.mjs, summary.mjs, digest.mjs).
- Theme (the whole data change):
```diff
-			Caps = { Hub = 120, Match = 80, LowEndShare = 0.5 }, -- live particles; the room uses Hub's
+			Caps = { Hub = 120, Match = 106, LowEndShare = 0.5 }, -- live particles; the room uses Hub's
-				Hub = { Aura = 6, Stream = 6, ItemFull = 2, ItemQuiet = 4, KillFx = 0, WinFx = 0 },
-				Match = { Aura = 0, Stream = 8, ItemFull = 0, ItemQuiet = 2, KillFx = 2, WinFx = 1 },
+				Hub = { KillFx = 0, WinFx = 0 },
+				Match = { KillFx = 2, WinFx = 1 },
+			Ladder = {
+				Hub = {
+					{ Who = "Own", Kind = "All", Tier = "Full", Count = 0 },
+					{ Who = "Other", Kind = "Item", Tier = "Full", Count = 1 },
+					{ Who = "Other", Kind = "Aura", Tier = "Full", Count = 2 },
+					{ Who = "Other", Kind = "Stream", Tier = "Full", Count = 2 },
+					{ Who = "Other", Kind = "Item", Tier = "Quiet", Count = 0 },
+					{ Who = "Other", Kind = "Aura", Tier = "Full", Count = 3 },
+					{ Who = "Other", Kind = "Stream", Tier = "Full", Count = 3 },
+				},
+				Match = {
+					{ Who = "Own", Kind = "All", Tier = "Full", Count = 0 },
+					{ Who = "Other", Kind = "Item", Tier = "Full", Count = 1 },
+					{ Who = "Other", Kind = "Stream", Tier = "Full", Count = 7 },
+					{ Who = "Other", Kind = "Item", Tier = "Quiet", Count = 0 },
+				},
+				Floor = { Hub = true, Match = true } :: { [string]: boolean },
+				KindOrder = { "Item", "Aura", "Stream" },
+				FlashKinds = { "Stream", "Item" },
+				LeadRoles = { "Body", "Accent" },
+				LeadAttachments = { "AuraRing_" },
+				UpgradeHoldSeconds = 1,
+				AttachPerScan = 8,
+				LargeCardStuds = 3,
+				DesignCrowd = { Hub = { 6, 8, 12, 16, 24 }, Match = { 8, 12 } } :: { [string]: { number } },
+			},
 				DetachSeconds = 5,
+				PauseAtWin = false,
```
- CosFx.Allocate (the cap proof: floor, then hard stop, then break-on-fail):
```lua
	ledger.spent = reserve + ledger.floor
	-- 4. The hard stop: while your own Full would not fit, the farthest other character goes Off entirely.
	while ledger.spent + ownUp > cap and #hosts > 0 do
		local far = table.remove(hosts)
		stopped[far] = true
		ledger.hardStop += 1
		for index, c in order do
			if not c.Own and c.Host == far then
				local base = costAt(c.Cost, tiers[index]) or 0
				ledger.floor -= base
				ledger.spent -= base
				tiers[index] = OFF
			end
		end
	end
	local capOn = ledgerOverride ~= false
	for stepIndex, step in steps do
		...
				local target = costAt(c.Cost, want)
				if target then
					local delta = target - (costAt(c.Cost, current) or 0)
					if capOn and ledger.spent + delta > cap then
						break
					end
					tiers[index] = want
					ledger.spent += delta
					count += 1
					if step.Count > 0 and count >= step.Count then
						break
					end
				end
```
- CosFx's Min branch:
```lua
local function tierRate(e: ParticleEmitter, tier: Tier, lowEnd: boolean): number
	if tier == MIN then
		return if CosFx.IsLead(e) then loopRate(e, QUIET, true) else 0
	elseif tier == FULL or tier == QUIET then
		return loopRate(e, tier, lowEnd)
	end
	return 0
end
```
- CosmeticFx.scan, the hold and the flash pass (applied tiers are never above the ledger's):
```lua
		if not entry.Own and (TIER_RANK[want] or 0) > (TIER_RANK[entry.Tier] or 0) then
			if entry.DueTier ~= want then
				entry.DueTier = want
				entry.DueSince = now
			end
			if now - (entry.DueSince or now) < LADDER.UpgradeHoldSeconds then
				tier = entry.Tier
				held += 1
			end
		end
		if tier ~= OFF and not entry.Own and not attached(entry) then
			if attaching < LADDER.AttachPerScan then
				attaching += 1
			else
				tier = OFF -- next scan, its hold already served
				waiting += 1
			end
		end
	...
	local playing = playingFlashes()
	local budget = MAX_FLASHES - playing
	for _, entry in all do
		local tier = applied[entry]
		local cost = entry.Flashes[lowEnd][tier] or 0
		local mute = false
		if cost > 0 then
			if breaks.NoFlashGuard or used + cost <= budget then
				used += cost
			else
				mute = true
				muted += 1
			end
		end
		setTier(entry, tier, lowEnd, now, mute)
	end
```
- CosmeticFx.startShot, where the flash pass counts the shot before its first Emit:
```lua
	table.insert(shots, shot)
	if shot.Flashes > 0 and not shot.Preview then
		local scanned, scanError = pcall(scan, os.clock())
		if not scanned then
			warn("[CosmeticFx] the flash pass before a one-shot failed: " .. tostring(scanError))
		end
	end
	for _, row in emitters do
```
- CosmeticFx.applyRates, Min with no further low-end factor:
```lua
		if tier == MIN then
			rate = row.MinRate
		elseif tier == FULL or tier == QUIET then
			...
		end
		if muted and row.Flash then
			rate = 0
		end
```

REMOTES:
- None. No remote was added, changed or handled. KillFx_Play and WinFx_Play payloads and the server checks are untouched, and CosmeticFx sends nothing.

INTERFACE CONTRACT:
- Attributes: none new.
- Config keys:
  - Balance-equivalent Theme rows: Theme.Fx.Cos.Caps.Match = 106; Quotas.Hub = { KillFx 0, WinFx 0 }; Quotas.Match = { KillFx 2, WinFx 1 }.
  - Ladder.Hub and .Match as above; Ladder.Floor = { Hub true, Match true }; KindOrder { Item, Aura, Stream }; FlashKinds { Stream, Item }; LeadRoles { Body, Accent }; LeadAttachments { AuraRing_ }.
  - UpgradeHoldSeconds 1, AttachPerScan 8, LargeCardStuds 3, DesignCrowd { Hub { 6, 8, 12, 16, 24 }, Match { 8, 12 } }.
  - Item.PauseAtWin = false; Theme.Fx.MaxFlashesPerSecond 3 (existing).
- CosFx API added: Tiers.Min, IsLead, TemplateFlashes, Worst, Allocate, MaxCrowd, SceneSum's crowd argument, `_SetLedger`. Removed: Rank and RankEntry.
  - A grep of all 155 mirror files (harnesses and probes included) finds no caller of either.
- CosmeticFx.Debug added: ledger, tiers, flashes, emittersOn, largeCards, inRange, held, attachWaiting, counts.Min, and town rows' distance, flashes and muted. Every existing field is kept: WardrobeProbe and LootProbe read entries, live, cap, paused and room.
- Probe evidence read by FxHarness: C134Caps real.crowds["8"/"12"/"16"/"24"](.low), .mixed, .flash, .previews, .orders; C134Kill real.win.streamsOff and .itemsKept.
- Authority: none changes. Display only on the client; the server's CosFxService is untouched.

INSTANCES CREATED:
- None (FxProbe's rigs are Studio-only, client-side, and destroyed by every reading; C134CrowdHold leaves them until C134Reset)

ASSETS USED:
- None

SCHEMA MODULE: N/A. Nothing touches data. StatsService is untouched (schema v3; src-mirror/ServerScriptService/Server/Services/StatsService.luau, as in foreman.json).

FIXES APPLIED:
- N/A (Mode E; spec findings #4 and #5 are carried out by the new BUDGETS, MIN and STREAMS rows)

GATE RESULT (on a copy)
- The copy: the voxelwars foreman.json, selene.toml, stylua.toml, content\, releases\ and src-mirror\ copied to s11-f2b\gate-copy\, with the five new files put in and their manifest rows set to the new bytes, hashes and lines.
- `node T-Interactive/pipeline/foreman.mjs mirror-gate <scratchpad>\s11-f2b\gate-copy` exits 0: MIRROR GATE PASSED, 155 scripts.
  - remote-audit 0 (handlers 28, callers 55); exploit-lint 0; content-lint 0; schema-guard 0 (v3, ac396a5502ad4479 unchanged); selene 0; stylua 0; blocking 0.
- The gate wrote last-gate.json inside the copy only. `git status` is clean.
- StyLua 2.5.2 (the voxelwars stylua.toml) --check exits 0 on new\ and on orig\. A copy with one line's spacing broken exits 1, so the check is live.
- Selene 0.29.0 (std roblox) reports 0 errors, 0 warnings and 0 parse errors on the five files. A control file gives 1 error and 1 warning.
- The five files have no CR bytes.

APPLY NOTES (for the Game Master: Edit, DevPlayLock nil, no game in front)
- Apply all five in one Edit pass, before any play session. A partial apply breaks the town scan:
  - The new CosFx without the new CosmeticFx: the old scan calls the removed CosFx.Rank. That is one warning a frame, inside step's pcall, and no effects.
  - The new Theme without the new CosFx: the old Rank sees quotas of 0, so every town effect is Off.
- Then check each row's bytes and djb2 against the table, and the place digest 3737216605.
- Play: the walkthrough is unchanged in shape. C134Caps waits for each crowd to settle, which takes about 20-25 s. The other readings' durations:
  - C134Trail about 6 s more than today (5 stream rows, a 1 s hold each);
  - C134Items about 4 s;
  - C134Kill 1 s more;
  - C134Frames about 17 s.
  If an execute_luau call times out on C134Caps, rerun it; nothing is kept between calls except `parts`.
- Expect FxMarks 12 of 12. Mark 7 runs as today, without the duck, which is not built (SPEC GAPS #1).

VERIFICATION: (offline only; nothing applied in Studio; no Studio call made)
- [ ] Every script read back after writing in Studio
  Not applied. The Game Master applies new\ in Edit and checks bytes, djb2 and the digest 3737216605. Offline, all five new files start with --!strict, are LF only, and end with their `return <Module>` (checks.txt).
- [x] Remote cross-reference (R1): no remote touched; remote-audit is 0 on the copy
- [x] Purchase-finished handlers UI-only (R2): none touched; the ProcessReceipt count is unchanged (remote-audit 0)
- [x] Every handler rate-limited and validated (E5, R3): no handler touched
- [x] DataStore writes (E4): none touched; SCHEMA_VERSION = 3 (unchanged)
- [x] No magic numbers outside Theme rows; no loadstring (E3); no permission flag set to false (E2).
  - The only literals are float slacks (1e-9) and SceneSum's synthetic 2-stud spacing, each a named constant.
  - The probe's crowd, ring and timing values are test constants, as its others are.
- [x] Guards and switches. Every Config.IsStudio guard, `*_ENABLED` switch and KitArt/Wardrobe.Enabled line is byte-identical and in order in all five files (checks.txt).
  - The only new guard line is CosFx._SetLedger's own `assert(Config.IsStudio, ...)`.
- [x] Live is unaffected (Theme.KitArt is off on live servers):
  - CosmeticFx loads only under Theme.KitArt.Enabled.
  - Allocate, SceneSum, MaxCrowd and Validate are called only by CosmeticFx and the Studio-only FxProbe and FxHarness.
  - CosFxService and Wear use only unchanged CosFx functions.
- [x] Rank removed: a grep of all 155 gate-copy files finds no CosFx.Rank, RankEntry or `.Rank(`. No reader of the removed Hub/Match quota rows is left.
- [x] The port reproduces every D3 number, the control, MaxCrowd and Min to within 0.011 (in fact 0.00). It agrees with ladder-checks.json on 69 of 69 checks. scan-sim's invariants hold.
- [ ] Strict types checked by the analyzer
  No luau-analyze exists offline. I reviewed strict hazards by hand: sealed-table writes became `{ [string]: any }`, number? was refined before math, and ParticleEmitter casts are explicit. Studio's script analysis reads them on the apply.
- [ ] Instances proved with search_game_tree / inspect_instance
  I created no instance and made no Studio call.
- [ ] get_console_output
  No Studio call in this run.

ISSUES:
#1 [MEDIUM]: Mark 7's flash duck cannot pass as specified
Location: roblox-architect-s11-f2-budgets.md, C134 marks table, row 7 (KillClient)
Expected: the Storm bolts are muted during the Thunderclap and come back after it.   Actual: your Head_PrismHalo (2 flashes, walked first) leaves 1, so the bolts (3) are muted before, during and after.
Impact: none on players. If it is built as written, C134 reads 11 of 12.
Fix: architect. Pick SPEC GAPS #1 (a) or (b); luau-scripter then adds it to C134Kill and killClientMark.

#2 [LOW]: The flash pass versus the pinned rates in C134 Trail and C134 Items
Location: FxProbe c134Trail (Trail_Storm) and c134Items (rigs 5 and 45)
Expected: the template rates.   Actual: the flash pass mutes those Flash emitters while your PrismHalo is first.
Impact: none on players.
Fix: architect or luau-reviewer. Confirm the prepared NoFlashGuard isolation, or ask for flash-aware checks.

#3 [LOW]: D4's "about 0.75 s" for 24 arriving
Location: roblox-architect-s11-f2-budgets.md D4
Expected: about 0.75 s.   Actual: 2.25 s at 0.25 s scans (AttachPerScan counts up to 3 entries a player).
Impact: in a crowd arriving, far effects appear over about 2 s instead of under 1 s.
Fix: architect. Accept it, or set AttachPerScan 24.

WAITING ON AIDEN:
- None. Asks 90-93 are resolved; ask 89, the session, is already open.

TOTAL: 5 scripts, 8193 lines (Theme 2307, CosFx 1064, CosmeticFx 1605, FxProbe 1924, FxHarness 1293), prepared offline, nothing applied
READY FOR REVIEW

=== REVISION 2 (2026-11-19, the Game Master's decisions on SPEC GAPS #1-#3; offline, no Studio call) ===
Mode: B targeted fixes on the revision-1 prep. Only FxProbe and FxHarness change; Theme, CosFx and CosmeticFx are byte-identical to revision 1.

DECISIONS TAKEN (by the Game Master; recorded as its amendment to roblox-architect-s11-f2-budgets.md)
- SPEC GAPS #1, the flash duck: option (a) is built. In C134Kill's match part, a new flashDuck() runs between the win part's resetAll and C134Win's baseline.
  - Rigs: a Cape_Thunder rig at DUCK_THUNDER = 4 studs (the nearest wearer, Full, expected muted) and a Head_Crown rig at DUCK_CROWN = 6 studs (Quiet, 1 flash).
  - Before the Thunderclap: the Crown is Quiet, not muted, and every one of its Flash emitters is on (2 + 1 = 3 fits). The Thunder rig is Full and muted.
  - During it (a `_Receive` of KillFx_Thunder, read with no yield in between, so in the same frame): flashes.budget is the earlier budget less 1, and the Crown is muted with 0 Flash emitters on.
  - Back: within FxSeconds + ClearPad + DUCK_SLACK (1 + 0.2 + 0.5 = 1.7 s) of the receive, the Crown is unmuted with all its Flash emitters on, and the budget is back.
  - Control, run first: `_Break("NoFlashGuard", true)` keeps the Crown's Flash emitters on through the Thunderclap. NoKillCap stays as today.
  - C134Kill's `ok` needs duck.ok, and its control.failed needs control.duck.failed.
  - killClientMark requires real.duck.ok == true and control.duck.failed == true.
  - live <= 106 fighting and at the win is the existing fight and win samples (the Debug cap is 106).
- SPEC GAPS #2: the NoFlashGuard isolation is accepted, unchanged.
  - It is set and cleared within the C134Trail stream loop and within C134Items (after its low-end rates), and resetAll clears it.
  - The duck and C134 Caps set and clear it for their controls.
- SPEC GAPS #3: D4's real timing is accepted (about 2.25 s at 0.25 s scans for 24 arriving; 1.08 s when the probes scan each frame). AttachPerScan stays 8. This is now decision 19:
  - "AttachPerScan counts entries, up to 3 a player; a 24 crowd attaches over about 1.25 s after its 1 s hold."

THE PORT'S WALK FOR THIS LAYOUT (port/duck.mjs; match, you in Head_PrismHalo and Trail_Void; first-fit, yours first)
```
spec as first written: a Trail_Storm rig at 6
  before (budget 3): you:PrismHalo@Full=2, 6:Storm@Full=3 MUTED
  Thunderclap (budget 2, KillFx_Thunder FxFlashes 1): you:PrismHalo@Full=2, 6:Storm@Full=3 MUTED
  after FxSeconds 1 + ClearPad 0.2 = 1.2 s (budget 3): you:PrismHalo@Full=2, 6:Storm@Full=3 MUTED
  control, NoFlashGuard (nothing muted; budget ignored): you:PrismHalo@Full=2, 6:Storm@Full=3
revision 2 (option a): a Cape_Thunder rig at 4, a Head_Crown rig at 6
  before (budget 3): you:PrismHalo@Full=2, 4:Thunder@Full=3 MUTED, 6:Crown@Quiet=1
  Thunderclap (budget 2, KillFx_Thunder FxFlashes 1): you:PrismHalo@Full=2, 4:Thunder@Full=3 MUTED, 6:Crown@Quiet=1 MUTED
  after FxSeconds 1 + ClearPad 0.2 = 1.2 s (budget 3): you:PrismHalo@Full=2, 4:Thunder@Full=3 MUTED, 6:Crown@Quiet=1
  control, NoFlashGuard (nothing muted; budget ignored): you:PrismHalo@Full=2, 4:Thunder@Full=3, 6:Crown@Quiet=1
```
- The KillFx_Thunder shot ends at FxSeconds + ClearPad = 1.2 s. Its endShot sets nextScan = 0, so the next Heartbeat scan unmutes the Crown: about 1.2 s plus one frame, inside the 1.7 s limit.

CHANGED HUNKS (the whole revision-2 delta against revision 1: rev2.diff, 204 lines)
```diff
--- rev1/FxProbe.luau
+++ rev2/FxProbe.luau
@@ -47,8 +47,12 @@
 	               low-end bursts emit LowCount, malformed payloads dropped; a WinFx (_Receive) turns the streams off and
 	               clears them until FxSeconds + PauseExtra while the items keep their win-ledger tiers (yours Full), and
 	               drops a later kill effect and a second WinFx; live particles within the match cap with 8 fixture Void
-	               trails and 2 Mythic wearers, fighting and at the win; controls _Break("NoKillCap") (4 play) and
-	               _Break("NoWinPause") (the streams keep playing)
+	               trails and 2 Mythic wearers, fighting and at the win; the flash duck (D6): a Cape_Thunder wearer at
+	               DUCK_THUNDER (Full, muted behind your item) and a Head_Crown wearer at DUCK_CROWN (Quiet, its Flash
+	               emitters on: 2 + 1 fits), then a _Receive of KillFx_Thunder lowers flashes.budget by 1 and mutes the
+	               Crown in the same frame, and it comes back within DUCK_SLACK of FxSeconds + ClearPad; controls
+	               _Break("NoKillCap") (4 play), _Break("NoWinPause") (the streams keep playing) and
+	               _Break("NoFlashGuard") (the Crown keeps its rate through the Thunderclap)
 	  "C134Win"    after t134Win: the server's WinFx_Play arrived and played on your own character, with your row's index
 	  "C134Off"    in the hub: KitAssets._SetEnabled(false): within 1 s no town entry and no new CosFx_ instance, a flat
 	               Wear.AttachTrail and CosFx.Template nil; control: the same readings with the override nil (entries > 0)
@@ -173,6 +177,11 @@
 local CONTROL_RIG = 40 -- the rig ItemFullEveryone must make Full
 local MATCH_TRAILS = 8
 local MATCH_MYTHICS = { "Head_FlameHalo", "Cape_Void" }
+-- C134 Kill's flash duck (D6; the Game Master's amendment, option a): studs from you, and the kill effect that flashes.
+local DUCK_THUNDER = 4 -- a Cape_Thunder wearer: the nearest, Full, 3 flashes, muted behind your item's 2
+local DUCK_CROWN = 6 -- a Head_Crown wearer: Quiet, 1 flash, fits (2 + 1 = 3) until the Thunderclap takes 1
+local DUCK_KILL = "KillFx_Thunder"
+local DUCK_SLACK = 0.5 -- seconds past FxSeconds + ClearPad for the Crown to come back
 
 local FxProbe = {}
 
@@ -1431,6 +1440,101 @@
 	return (myRoot() :: BasePart).Position + Vector3.new(4, 0, 0)
 end
 
+-- A rig's item effect emitters that flash (their template source carries Flash), and how many of them are on.
+local function flashEmitters(rig: Instance, id: string): (number, number)
+	local template = CosFx.Template(id)
+	local count, on = 0, 0
+	for _, holder in prefixed(rig, PREFIX .. "Item") do
+		for _, e in holder:GetChildren() do
+			if e:IsA("ParticleEmitter") then
+				local source = if template then template:FindFirstChild(e.Name, true) else nil
+				local flash = if source then source:GetAttribute("Flash") else nil
+				if type(flash) == "number" and flash > 0 then
+					count += 1
+					on += if e.Enabled and e.Rate > 0 then 1 else 0
+				end
+			end
+		end
+	end
+	return count, on
+end
+
+-- C134 Kill's flash duck (D6): a flashing KillFx counts against the screen's flash budget before its first Emit, so the
+-- Crown that fit before it is muted in the same frame and comes back when it ends. Control first: NoFlashGuard keeps
+-- the Crown's rate through the Thunderclap.
+local function flashDuck(): ({ [string]: any }, { [string]: any })
+	local thunder = makeRig("FxDuckThunder", DUCK_THUNDER, 60, { Cape = "Cape_Thunder" })
+	local crown = makeRig("FxDuckCrown", DUCK_CROWN, 200, { Head = "Head_Crown" })
+	local index = CosFx.IndexOf("KillFx", DUCK_KILL)
+	local template = CosFx.Template(DUCK_KILL)
+	if not thunder or not crown or not index or not template then
+		return { ok = false, why = "no duck rigs, or no " .. DUCK_KILL }, { failed = false }
+	end
+	local crownRig, thunderRig = crown :: Model, thunder :: Model
+	local function now(): { [string]: any }
+		local d = CosmeticFx.Debug()
+		local rows = townRows(d)
+		local crownRows, thunderRows = rows[crownRig.Name], rows[thunderRig.Name]
+		local row = if crownRows then crownRows.Item else nil
+		local thunderRow = if thunderRows then thunderRows.Item else nil
+		local count, on = flashEmitters(crownRig, "Head_Crown")
+		return {
+			budget = d.flashes.budget,
+			tier = if row then row.tier else "none",
+			muted = if row then row.muted == true else nil,
+			flashEmitters = count,
+			flashOn = on,
+			thunderTier = if thunderRow then thunderRow.tier else "none",
+			thunderMuted = if thunderRow then thunderRow.muted == true else nil,
+		}
+	end
+	-- The control: no guard, so the Thunderclap mutes nothing.
+	CosmeticFx._Break("NoFlashGuard", true)
+	settle()
+	CosmeticFx._Receive("KillFx", index, spotNear())
+	local unguarded = now()
+	CosmeticFx._Break("NoFlashGuard", false)
+	CosmeticFx._ResetPlays()
+	local control = {
+		failed = unguarded.flashEmitters > 0 and unguarded.flashOn == unguarded.flashEmitters,
+		during = unguarded,
+	}
+	-- The duck: read before, then in the same frame as the receive, then until the Crown is back.
+	local settled = settle()
+	local before = now()
+	local receivedAt = os.clock()
+	CosmeticFx._Receive("KillFx", index, spotNear())
+	local during = now()
+	local limit = CosFx.Budget(template).Seconds + COS_FX.ClearPad + DUCK_SLACK
+	local back = waitUntil(function()
+		local reading = now()
+		return reading.muted == false
+			and reading.flashOn == reading.flashEmitters
+			and reading.budget == before.budget
+	end, limit)
+	local seconds = math.floor((os.clock() - receivedAt) * 1000 + 0.5) / 1000
+	local ok = settled
+		and before.tier == "Quiet"
+		and before.muted == false
+		and before.flashEmitters > 0
+		and before.flashOn == before.flashEmitters
+		and before.thunderTier == "Full"
+		and before.thunderMuted == true
+		and during.budget == before.budget - 1
+		and during.muted == true
+		and during.flashOn == 0
+		and back
+		and seconds <= limit
+	return {
+		ok = ok,
+		settled = settled,
+		before = before,
+		during = during,
+		back = { ok = back, seconds = seconds, limit = limit },
+	},
+		control
+end
+
 local function c134Kill(): string
 	if scene() ~= "Match" then
 		return encode({ ok = false, why = "C134Kill runs in a match (t134Match, then t134Kill)" })
@@ -1583,6 +1687,8 @@
 		live = win,
 	}
 	resetAll()
+	local duck, duckControl = flashDuck()
+	resetAll()
 	-- C134Win counts the server's WinFx_Play from here (this reading's own receives are behind it).
 	baseline =
 		{ received = CosmeticFx.Debug().received.WinFx, played = CosmeticFx.Debug().played.WinFx }
@@ -1603,15 +1709,18 @@
 	return encode({
 		ok = control.failed
 			and winControl.failed
+			and duckControl.failed
 			and killOk
 			and malformedOk
 			and winOk
+			and duck.ok
 			and fight.within
 			and win.within,
 		control = {
-			failed = control.failed and winControl.failed,
+			failed = control.failed and winControl.failed and duckControl.failed,
 			kill = control,
 			win = winControl,
+			duck = duckControl,
 		},
 		real = {
 			kill = {
@@ -1625,6 +1734,7 @@
 			},
 			malformed = { dropped = malformed, played = malformedPlayed },
 			win = winPart,
+			duck = duck,
 			live = { fight = fight, win = win },
 		},
 	})
--- rev1/FxHarness.luau
+++ rev2/FxHarness.luau
@@ -762,6 +762,7 @@
 	end
 	local kill = e.real and e.real.kill or {}
 	local malformed = e.real and e.real.malformed or {}
+	local duck = e.real and e.real.duck or {} -- the flash duck (D6; the Game Master's amendment, option a)
 	local hubDropped = caps and caps.real and caps.real.killInHub and caps.real.killInHub.dropped
 	local positions = kill.positions or {}
 	local pass = kill.played == 2
@@ -773,15 +774,22 @@
 		and malformed.dropped == 5
 		and malformed.played == 0
 		and hubDropped == 1
+		and duck.ok == true
 	local control = e.control and e.control.kill
+	local duckControl = e.control and e.control.duck
 	return mark(
 		pass,
-		type(control) == "table" and control.failed == true,
-		"KillClient %s malformed %s hub dropped %s | control %s",
+		type(control) == "table"
+			and control.failed == true
+			and type(duckControl) == "table"
+			and duckControl.failed == true,
+		"KillClient %s malformed %s hub dropped %s duck %s | control %s duck %s",
 		brief(kill),
 		brief(malformed),
 		tostring(hubDropped),
-		brief(control)
+		brief(duck),
+		brief(control),
+		brief(duckControl)
 	)
 end
```

SCRIPTS MODIFIED (revision 2; against the mirror, and the revision-1 prep in brackets)
- StarterPlayer.StarterPlayerScripts.Controllers.FxProbe (ModuleScript, 1276 -> 2034 lines [rev 1: 1924]): the C134 Kill flash duck (flashEmitters, flashDuck, the DUCK_* test constants, the header), wired into C134Kill's ok, control and real. [surgical]
- ServerStorage.VoxelTest.FxHarness (ModuleScript, 1230 -> 1301 lines [rev 1: 1293]): killClientMark requires real.duck.ok and control.duck.failed, and its evidence names the duck. [surgical]
- ReplicatedStorage.Shared.Theme, ReplicatedStorage.Shared.CosFx, StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx: unchanged from revision 1.

THE NUMBERS (summary.json, now "revision": 2)
| Script | Mirror (old) bytes / djb2 | Revision 2 bytes / djb2 | (revision 1) |
|---|---|---|---|
| ReplicatedStorage.Shared.Theme | 86179 / 1738746139 | 88584 / 1406261756 | same |
| ReplicatedStorage.Shared.CosFx | 22632 / 2649558527 | 36591 / 3949760175 | same |
| StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx | 38570 / 3421878540 | 51201 / 467402423 | same |
| StarterPlayer.StarterPlayerScripts.Controllers.FxProbe | 45937 / 1660042331 | 73721 / 3222484895 | 68947 / 1333301907 |
| ServerStorage.VoxelTest.FxHarness | 40339 / 1455563822 | 42924 / 1212937827 | 42621 / 3792016887 |
- Place digest: 2884464183 still reproduces, from the unchanged manifest and with the orig files swapped in.
  - Expected after the apply: 2344621373. This supersedes revision 1's 3737216605.
  - 155 scripts, 5 rows changed; schema v3 unchanged.
- The largest Source is still Theme at 88,584 characters. FxProbe is 73,721.

VERIFICATION (revision 2, offline only)
- [x] StyLua 2.5.2 --check exits 0 on new\ and on orig\; the broken control copy exits 1.
- [x] Selene 0.29.0 reports 0 errors, 0 warnings and 0 parse errors on the five files; the control file gives 1 error and 1 warning.
- [x] No CR bytes.
- [x] checks.txt: 112 of 112. That is revision 1's 98 plus 14 for the duck: its constants; its single run between the win part's resetAll and the baseline; the ok, control and real wiring; killClientMark's three new lines.
  - Every guard and switch line is still byte-identical and in order.
- [x] mirror-gate on a fresh copy: MIRROR GATE PASSED, 155 scripts, 0 findings.
  - remote-audit 0 (28 handlers, 55 callers); exploit-lint 0; content-lint 0; schema-guard 0; selene 0; stylua 0; blocking 0.
  - The gate wrote inside the copy only. `git status` shows only this report.
- [x] The port is unchanged and still passes: run.mjs 161 ok, 0 MISS; oracle.mjs 69 of 69; scan-sim invariants hold. duck.mjs shows the before, during, after and control walks above.
- [ ] Applied in Studio and read back: not done. The Game Master applies new\ (all five, one Edit pass) and checks the bytes, djb2 and the digest 2344621373.
- [ ] Strict types checked by the analyzer: no luau-analyze exists offline.
  - The new code casts the rigs explicitly (`crown :: Model`, `thunder :: Model`) because its closure cannot see the nil check.
  - Its readings are `{ [string]: any }`.

APPLY NOTES (revision 2)
- These supersede revision 1's digest and its mark-7 note. Apply all five files from new\ in one Edit pass, before any play session. Expect the place digest 2344621373.
- C134Kill takes about 4 s more: two settles of about 1.1 s each, the control's receive, and up to 1.7 s for the Crown to come back.
- Expect FxMarks 12 of 12, with mark 7 now requiring the duck and its NoFlashGuard control.
- In C134Kill's evidence, look for:
  - real.duck.before: tier Quiet, muted false, flashOn = flashEmitters = 1, thunderTier Full, thunderMuted true, budget 3;
  - real.duck.during: budget 2, muted true, flashOn 0;
  - real.duck.back: ok true, with seconds about 1.2 against a limit of 1.7;
  - control.duck: failed true.

ISSUES (revision 2)
- #1 (the duck): fixed as the Game Master decided (option a).
- #2 (the isolation): accepted.
- #3 (D4 timing): accepted.
- No new issues.

WAITING ON AIDEN:
- None

TOTAL: 5 scripts, 8311 lines (Theme 2307, CosFx 1064, CosmeticFx 1605, FxProbe 2034, FxHarness 1301), prepared offline, nothing applied
READY FOR REVIEW

=== REVISION 3 (2026-11-19, GAME MASTER AMENDMENT G5-G7 after luau-reviewer-s11-f2-budgets.md NEEDS FIXES; offline, no Studio call) ===
Mode: B targeted fixes on the revision-2 prep. Theme is unchanged. CosFx takes G7. CosmeticFx takes G5. FxProbe and FxHarness take the mark-11 proof.

WHAT CHANGED
1. G5 (HIGH): the dressing room joins the screen-wide flash pass.
   - The reviewer's five edits are taken as prepared in s11-f2b-review\try\:
     - roomFlashPass(now) after setTier;
     - startShot runs it for a flashing preview before its first Emit;
     - endShot runs it after a flashing preview ends;
     - SyncPreview runs it at its end;
     - Debug's room rows gain flashes and muted.
   - The one change you asked for is the order. The slot the player tried on last goes first, then Ladder.FlashKinds.
     - noteTryOn(model, dress) runs in SyncPreview before the entries are made.
     - On the same clone, the one effect slot (SLOT_KINDS: Aura, DropTrail, Head, Cape) whose id changed since the last call becomes the slot tried on last.
     - A new clone starts a new session. ClearPreview (the room's close, WardrobeStage line 1716) clears it.
     - WardrobeStage is unchanged; it passes its live s.Dress, so noteTryOn copies it.
   - Debug gains roomFlashes { budget, used, muted, recent }.
2. Mark 11's flash proof is a new FxProbe reading, "C134RoomFlash", in the hub. FxHarness's roomMark now requires both C134Room (WardrobeProbe, unchanged) and C134RoomFlash, and both their controls. PROBES lists it, so t134Begin clears its evidence. FxMarks stays 12.
   - The reading dresses a scratch clone in Trail_Storm and Cape_Thunder through CosmeticFx.SyncPreview, as the room does, and forces the normal path (`_SetLowEnd(false)`).
   - Cape tried on last: the cape's crackle shows (3), and the Storm bolts are muted.
   - Trail tried on last (the session starts in Trail_Void, then Trail_Storm): the reverse.
   - Each order is read three times: with no preview; in the frame a KillFx_Thunder preview starts (roomFlashes.budget is 3 less its ceil(FxFlashes) = 2, and the unmuted room flashes are within it); and once it has ended, within FxSeconds + ClearPad + 0.5 s, when the slot tried on last shows again.
   - Control: `_Break("NoFlashGuard")` gives 6, which is over 3.
3. G7 (LOW): the reviewer's Validate block is folded into CosFx exactly: an item's Quiet live at or under its Full live, on both paths. new\CosFx.luau is byte-identical to the review's try\CosFx.luau.
4. G6 is wording only; nothing is coded.

DECISIONS (revision 3)
- 19. D4 timing (G3): AttachPerScan counts entries, up to 3 a player, so a 24 crowd attaches over about 1.25 s after its 1 s hold. It stays 8.
- 20. The slot tried on last counts effect slots only. A KillFx, WinFx or title try-on leaves it unchanged; a KillFx preview is its own one-shot, and when it ends the cape the player was looking at flashes again.
  - Several effect slots changing in one call (an outfit) leave none, so the order falls back to Ladder.FlashKinds.
  - The first SyncPreview of a session sets none (it is the clone's starting dress, not a try-on).
- 21. Head and Cape both map to the Item entry (the hat or cape effect CosFx.Pick plays).
- 22. Mark 11's proof lives in FxProbe as C134RoomFlash, driving the same CosmeticFx room API (SyncPreview, PlayPreview, ClearPreview) on a scratch clone in the hub.
  - Why: WardrobeProbe is outside this prep's five files, and its C134Room drives the real room through the UI.
  - The walkthrough gains one Client step in the hub, after C134Caps: `C134RoomFlash` (expect ok true, control.failed true).
  - If you want it inside C134Room on the real clone instead, it is a WardrobeProbe change for a later round.
- 23. With the KillFx_Thunder preview playing, the budget is 2, under either slot's 3, so both slots are muted then.
  - "The slot tried on last is the unmuted one" therefore holds with no preview playing and again once it ends.
  - "Unmuted room flashes <= 3 less the preview's" holds in the frame it starts (0 <= 2).
  - That is the G5 wording read against the numbers (below); nothing was stopped.

THE PORT (port/room.mjs ports roomFlashPass and noteTryOn over the real templates: the room pass as C134RoomFlash expects)
```
cape tried on last: recent Cape
  no preview (budget 3): Item:Thunder=3, Stream:Storm=3 MUTED; used 3
  KillFx_Thunder preview playing (budget 2): Item:Thunder=3 MUTED, Stream:Storm=3 MUTED; used 0
  preview ended (budget 3): Item:Thunder=3, Stream:Storm=3 MUTED; used 3
  ok   C134RoomFlash expects: Item unmuted, Stream muted; during: used <= 2; after: Item back
trail tried on last: recent DropTrail
  no preview (budget 3): Stream:Storm=3, Item:Thunder=3 MUTED; used 3
  KillFx_Thunder preview playing (budget 2): Stream:Storm=3 MUTED, Item:Thunder=3 MUTED; used 0
  preview ended (budget 3): Stream:Storm=3, Item:Thunder=3 MUTED; used 3
  ok   C134RoomFlash expects: Stream unmuted, Item muted; during: used <= 2; after: Stream back
cape tried on last (low-end): recent Cape
  no preview (budget 3): Item:Thunder=2, Stream:Storm=0; used 2
  KillFx_Thunder preview playing (budget 2): Item:Thunder=2, Stream:Storm=0; used 2
  preview ended (budget 3): Item:Thunder=2, Stream:Storm=0; used 2
an outfit (trail and cape at once): recent null; Stream:Storm=3, Item:Thunder=3 MUTED; used 3
then a KillFx chip tried: recent Cape; Item:Thunder=3, Stream:Storm=3 MUTED
control NoFlashGuard: Item:Thunder=3, Stream:Storm=3; used 6 (> 3: true)

ROOM PASS AS C134RoomFlash EXPECTS
```
- G7 (port): item Quiet <= Full on both paths: 16 of 16 (G7 holds on today's templates).
- run.mjs (161 ok), oracle.mjs (69 of 69) and scan-sim.mjs (invariants hold) are unchanged and still pass. The town ledger and pass are untouched.

CHANGED HUNKS (the whole revision-3 delta against revision 2: rev3.diff, 416 lines)
```diff
--- rev2/CosFx.luau
+++ rev3/CosFx.luau
@@ -800,6 +800,20 @@
 				)
 			)
 		end
+		-- the hold's proof needs every tier's cost to rise with it: an item's Quiet at or under its Full too
+		local full = CosFx.TemplateLive(template, FULL, lowEnd)
+		if upper > full then
+			add(
+				string.format(
+					"%s %s %s%s, above its Full %s",
+					key,
+					above,
+					tostring(upper),
+					if lowEnd then " (low-end)" else "",
+					tostring(full)
+				)
+			)
+		end
 	end
 end
 
--- rev2/CosmeticFx.luau
+++ rev3/CosmeticFx.luau
@@ -36,7 +36,12 @@
 	Every instance it makes is named Theme.Fx.Cos.Prefix .. something.
 	  Init()                         once (see above); loads Controllers.FxProbe in Studio
 	  Strip(model)                   destroys every descendant named Prefix..*; the count
-	  SyncPreview(model, dress)      the room's clone: its aura, trail stream and item effect at Full (dress: slot -> id)
+	  SyncPreview(model, dress)      the room's clone: its aura, trail stream and item effect at Full (dress: slot -> id),
+	                                 then the room's flash pass (G5): MaxFlashesPerSecond less the playing previews'
+	                                 FxFlashes, spent first-fit on the clone's entries, the slot tried on last first
+	                                 (the one effect slot whose id changed since the last call on this clone; cleared
+	                                 with the room by ClearPreview or a new clone), then Ladder.FlashKinds; a flashing
+	                                 preview takes its share before its first Emit and gives it back when it ends
 	  PlayPreview(slot, id, at)      the room's KillFx at a CFrame (on Terrain) or WinFx on a Model; replaces that slot's
 	                                 previous preview at once; true when it played
 	  ClearPreview()                 every room preview gone; the instances destroyed
@@ -46,7 +51,8 @@
 	                                 tier (the TemplateLive numbers the ledger spends) and each shot's Fx* budget (Low on
 	                                 a low-end device), so live <= ledger.spent + the shots, within cap; ledger { cap,
 	                                 reserve, floor, spent, hardStop, granted } and flashes { budget, used, muted,
-	                                 playing } are the last scan's; a town row adds distance, flashes and muted
+	                                 playing } are the last scan's; a town row adds distance, flashes and muted, a room
+	                                 row flashes and muted; roomFlashes { budget, used, muted, recent } is the room pass's
 	Studio only: _Break(name, on) (AuraInMatch, ItemFullEveryone, NoKillCap, NoWinPause, NoFlashGuard), _SetLowEnd(on?),
 	_AddFixture(model, dress), _ClearFixtures(), _Receive(kind, ...) (the remote's own handler), _SetFeet(above?) (every
 	Feet frame that many studs under the root; nil: the rig's own).
@@ -85,6 +91,10 @@
 local FULL, QUIET, MIN, OFF = CosFx.Tiers.Full, CosFx.Tiers.Quiet, CosFx.Tiers.Min, CosFx.Tiers.Off
 local TIER_RANK: { [string]: number } = { Off = 0, Min = 1, Quiet = 2, Full = 3 }
 local AURA, STREAM, ITEM_KIND = "Aura", "Stream", "Item"
+-- A dress slot's entry kind: the room's try-ons that move its flash order (G5); other slots (KillFx, WinFx, a title)
+-- leave it.
+local SLOT_KINDS: { [string]: string } =
+	{ Aura = AURA, DropTrail = STREAM, Head = ITEM_KIND, Cape = ITEM_KIND }
 local KILL_SLOT, WIN_SLOT = "KillFx", "WinFx"
 local NAME_AURA = PREFIX .. "Aura"
 local NAME_STREAM = PREFIX .. "Stream"
@@ -199,6 +209,12 @@
 local lastLedger: CosFx.Ledger? = nil
 local lastFlashes = { budget = MAX_FLASHES, used = 0, muted = 0, playing = 0 }
 local lastHeld, lastWaiting, lastInRange = 0, 0, 0
+-- The room session (G5): the clone SyncPreview last dressed, that dress, and the effect slot tried on last; the room
+-- pass's last reading.
+local roomModel: Model? = nil
+local roomDress: { [string]: string } = {}
+local roomRecent: string? = nil
+local lastRoomFlashes = { budget = MAX_FLASHES, used = 0, muted = 0 }
 
 -- ─── Helpers ───────────────────────────────────────────────────────────────
 
@@ -653,6 +669,80 @@
 	return n
 end
 
+-- The room's flash pass (D6 on the room's screen, G5: the town is off there, so the clone and its previews are all of
+-- it): MaxFlashesPerSecond less the playing previews' FxFlashes, spent on the clone's entries, the slot the player
+-- tried on last first, then Ladder.FlashKinds order (the trail, then the hat or cape); an entry that does not fit
+-- keeps its tier with its Flash emitters at 0. Studio's NoFlashGuard mutes none.
+local function roomFlashPass(now: number)
+	local budget = MAX_FLASHES
+	for _, shot in shots do
+		if shot.Preview then
+			budget -= shot.Flashes
+		end
+	end
+	local kinds = LADDER.FlashKinds
+	local recentKind = if roomRecent then SLOT_KINDS[roomRecent] else nil
+	local position: { [Entry]: number } = {}
+	for index, entry in roomEntries do
+		position[entry] = index
+	end
+	local function rankOf(entry: Entry): number
+		if recentKind ~= nil and entry.Kind == recentKind then
+			return 0
+		end
+		return table.find(kinds, entry.Kind) or (#kinds + 1)
+	end
+	local ordered = table.clone(roomEntries)
+	table.sort(ordered, function(a: Entry, b: Entry): boolean
+		local ka, kb = rankOf(a), rankOf(b)
+		if ka ~= kb then
+			return ka < kb
+		end
+		return position[a] < position[b]
+	end)
+	local used, muted = 0, 0
+	for _, entry in ordered do
+		local cost = entry.Flashes[entry.LowEnd][entry.Tier] or 0
+		local mute = false
+		if cost > 0 then
+			if breaks.NoFlashGuard or used + cost <= budget then
+				used += cost
+			else
+				mute = true
+				muted += 1
+			end
+		end
+		setTier(entry, entry.Tier, entry.LowEnd, now, mute)
+	end
+	lastRoomFlashes = { budget = budget, used = used, muted = muted }
+end
+
+-- A room session's try-on (G5): on the clone SyncPreview dressed last, the one effect slot (SLOT_KINDS) whose id
+-- changed since that call is now the slot tried on last; several at once (an outfit) leave none; a new clone starts
+-- a new session. The dress is copied (WardrobeStage passes its live table).
+local function noteTryOn(model: Model, dress: { [string]: string })
+	if model ~= roomModel then
+		roomModel = model
+		roomRecent = nil
+		roomDress = table.clone(dress)
+		return
+	end
+	local changed: string? = nil
+	local count = 0
+	for slot in SLOT_KINDS do
+		if (dress[slot] or "") ~= (roomDress[slot] or "") then
+			changed = slot
+			count += 1
+		end
+	end
+	if count == 1 then
+		roomRecent = changed
+	elseif count > 1 then
+		roomRecent = nil
+	end
+	roomDress = table.clone(dress)
+end
+
 -- Whether an entry is the ledger's candidate now: never in the room; a stream neither on a low-end device nor at a win;
 -- an aura in the hub (in a match only with Studio's AuraInMatch); an item unless Item.PauseAtWin holds it at a win.
 local function isCandidate(kind: string, scene: string, lowEnd: boolean, paused: boolean): boolean
@@ -894,6 +984,8 @@
 	end
 	if shot.Flashes > 0 and not shot.Preview then
 		nextScan = 0 -- its flashes go back to the town's flash pass at once
+	elseif shot.Flashes > 0 then
+		roomFlashPass(os.clock()) -- a room preview's go back to the clone's
 	end
 end
 
@@ -907,6 +999,8 @@
 		if not scanned then
 			warn("[CosmeticFx] the flash pass before a one-shot failed: " .. tostring(scanError))
 		end
+	elseif shot.Flashes > 0 then
+		roomFlashPass(os.clock()) -- a flashing room preview takes its share before its first Emit
 	end
 	for _, row in emitters do
 		local source = row.Source
@@ -1304,6 +1398,7 @@
 	if not root then
 		return
 	end
+	noteTryOn(model, dress)
 	local lowEnd = isLowEnd()
 	local wants = wantsOf(model, nil, dress)
 	local now = os.clock()
@@ -1332,6 +1427,7 @@
 		wants.ItemTemplate,
 		worn
 	)
+	roomFlashPass(now)
 end
 
 function CosmeticFx.PlayPreview(slot: string, id: string, at: CFrame | Model): boolean
@@ -1362,6 +1458,9 @@
 		endShot(shot)
 		previews[slot] = nil
 	end
+	-- the room is over: its session's try-ons go with it (G5)
+	roomModel, roomRecent = nil, nil
+	table.clear(roomDress)
 	return count
 end
 
@@ -1447,6 +1546,8 @@
 			host = entry.Host.Name,
 			own = false,
 			attached = #entry.Holders,
+			flashes = entry.Flashes[entry.LowEnd][entry.Tier] or 0,
+			muted = entry.FlashMuted,
 		})
 	end
 	for _, shot in shots do
@@ -1498,6 +1599,12 @@
 			else nil,
 		tiers = tiers,
 		flashes = table.clone(lastFlashes),
+		roomFlashes = {
+			budget = lastRoomFlashes.budget,
+			used = lastRoomFlashes.used,
+			muted = lastRoomFlashes.muted,
+			recent = roomRecent,
+		},
 		emittersOn = emittersOn,
 		largeCards = math.floor(largeCards * 100 + 0.5) / 100,
 		inRange = lastInRange,
--- rev2/FxProbe.luau
+++ rev3/FxProbe.luau
@@ -56,6 +56,12 @@
 	  "C134Win"    after t134Win: the server's WinFx_Play arrived and played on your own character, with your row's index
 	  "C134Off"    in the hub: KitAssets._SetEnabled(false): within 1 s no town entry and no new CosFx_ instance, a flat
 	               Wear.AttachTrail and CosFx.Template nil; control: the same readings with the override nil (entries > 0)
+	  "C134RoomFlash" in the hub (mark 11's flash part, G5): a scratch clone in Trail_Storm and Cape_Thunder dressed
+	               through CosmeticFx.SyncPreview as the room does. With the cape tried on last, the cape's crackle
+	               shows and the Storm bolts are muted; with the trail tried on last, the reverse; in the frame a
+	               KillFx_Thunder preview starts, roomFlashes.budget is MaxFlashesPerSecond less its FxFlashes and the
+	               unmuted room flashes are within it; when it ends the slot tried on last shows again; control
+	               _Break("NoFlashGuard"): over MaxFlashesPerSecond
 	Readings that are not marks (no control; ok means they were read):
 	  "C134Frames" in the hub, with RenderStepped above 0 (else why): RenderStepped's dt mean and p95 over
 	               FRAME_SECONDS, with Stats' RenderCPUFrameTime, RenderGPUFrameTime and SceneDrawcallCount (each under
@@ -182,6 +188,12 @@
 local DUCK_CROWN = 6 -- a Head_Crown wearer: Quiet, 1 flash, fits (2 + 1 = 3) until the Thunderclap takes 1
 local DUCK_KILL = "KillFx_Thunder"
 local DUCK_SLACK = 0.5 -- seconds past FxSeconds + ClearPad for the Crown to come back
+-- C134RoomFlash (G5): the scratch clone's two flashing slots and the flashing preview.
+local ROOM_TRAIL = "Trail_Storm"
+local ROOM_CAPE = "Cape_Thunder"
+local ROOM_OTHER_TRAIL = "Trail_Void" -- a trail with no flash, worn first so the Storm trail is the one tried on last
+local ROOM_KILL = "KillFx_Thunder"
+local FLASH_CEIL_SLACK = 1e-9 -- as CosmeticFx's ceil of FxFlashes
 
 local FxProbe = {}
 
@@ -1740,6 +1752,127 @@
 	})
 end
 
+-- ─── C134RoomFlash (G5) ────────────────────────────────────────────────────
+
+-- The room's flash pass now, from Debug's room rows: the unmuted flashes, the budget and the slot tried on last, and
+-- each kind's tier, flashes and muted flag.
+local function roomFlashNow(): { [string]: any }
+	local d = CosmeticFx.Debug()
+	local out: { [string]: any } = {
+		used = 0,
+		budget = d.roomFlashes.budget,
+		recent = d.roomFlashes.recent,
+	}
+	for _, e in d.entries do
+		if e.room == true and e.token == nil then
+			local flashes = e.flashes or 0
+			out[e.kind] = { tier = e.tier, flashes = flashes, muted = e.muted == true }
+			if flashes > 0 and e.muted ~= true then
+				out.used += flashes
+			end
+		end
+	end
+	return out
+end
+
+-- One try-on order on the scratch clone: a new room session dressed `first`, then `last` (the slot tried on last is
+-- `recentKind`'s); read with no preview, in the frame a ROOM_KILL preview starts, and once it has ended.
+local function roomOrder(
+	clone: Model,
+	first: { [string]: string },
+	last: { [string]: string },
+	recentKind: string,
+	otherKind: string
+): { [string]: any }
+	CosmeticFx.ClearPreview() -- a new room session
+	CosmeticFx.SyncPreview(clone, first)
+	if last.Cape and not first.Cape then
+		Wear.Attach(clone, "Cape", last.Cape)
+	end
+	CosmeticFx.SyncPreview(clone, last)
+	local quiet = roomFlashNow()
+	local template = CosFx.Template(ROOM_KILL)
+	local fx = if template then template:GetAttribute("FxFlashes") else nil
+	local previewFlashes = if type(fx) == "number" and fx > 0
+		then math.ceil(fx - FLASH_CEIL_SLACK)
+		else 0
+	CosmeticFx.PlayPreview("KillFx", ROOM_KILL, (rootOf(clone) :: BasePart).CFrame)
+	local during = roomFlashNow()
+	local limit = (if template then CosFx.Budget(template).Seconds else 0)
+		+ COS_FX.ClearPad
+		+ DUCK_SLACK
+	local back = waitUntil(function()
+		local r = roomFlashNow()
+		local row = r[recentKind]
+		return row ~= nil and row.muted == false and r.budget == MAX_FLASHES
+	end, limit)
+	local after = roomFlashNow()
+	local recentRow, otherRow = quiet[recentKind], quiet[otherKind]
+	local ok = quiet.budget == MAX_FLASHES
+		and recentRow ~= nil
+		and recentRow.flashes > 0
+		and recentRow.muted == false
+		and otherRow ~= nil
+		and otherRow.flashes > 0
+		and otherRow.muted == true
+		and quiet.used <= quiet.budget
+		and previewFlashes > 0
+		and during.budget == MAX_FLASHES - previewFlashes
+		and during.used <= during.budget
+		and back
+	return {
+		ok = ok,
+		quiet = quiet,
+		during = during,
+		after = after,
+		back = { ok = back, limit = limit },
+		previewFlashes = previewFlashes,
+	}
+end
+
+local function c134RoomFlash(): string
+	if scene() ~= "Hub" then
+		return encode({
+			ok = false,
+			why = "C134RoomFlash runs in the hub (a scratch clone, as C134Caps' previews)",
+		})
+	end
+	local rig = makeRig("FxRoomFlash", 8, 0, { DropTrail = ROOM_TRAIL })
+	if not rig then
+		return encode({ ok = false, why = "no character" })
+	end
+	local clone = rig :: Model
+	CosmeticFx._ClearFixtures() -- the room's entries only, not a town wearer
+	CosmeticFx._SetLowEnd(false) -- the normal path's flashes (Storm 3, Static Crackle 3)
+	local capeLast = roomOrder(
+		clone,
+		{ DropTrail = ROOM_TRAIL },
+		{ DropTrail = ROOM_TRAIL, Cape = ROOM_CAPE },
+		"Item",
+		"Stream"
+	)
+	local trailLast = roomOrder(
+		clone,
+		{ DropTrail = ROOM_OTHER_TRAIL, Cape = ROOM_CAPE },
+		{ DropTrail = ROOM_TRAIL, Cape = ROOM_CAPE },
+		"Stream",
+		"Item"
+	)
+	-- The control: no guard, so both slots flash.
+	CosmeticFx._Break("NoFlashGuard", true)
+	CosmeticFx.SyncPreview(clone, { DropTrail = ROOM_TRAIL, Cape = ROOM_CAPE })
+	local unguarded = roomFlashNow()
+	CosmeticFx._Break("NoFlashGuard", false)
+	CosmeticFx.ClearPreview()
+	resetAll()
+	local control = { failed = unguarded.used > MAX_FLASHES, used = unguarded.used }
+	return encode({
+		ok = control.failed and capeLast.ok and trailLast.ok,
+		control = control,
+		real = { capeLast = capeLast, trailLast = trailLast },
+	})
+end
+
 -- ─── C134Win ───────────────────────────────────────────────────────────────
 
 local function c134Win(): string
@@ -1990,6 +2123,7 @@
 	C134Kill = c134Kill,
 	C134Win = c134Win,
 	C134Off = c134Off,
+	C134RoomFlash = c134RoomFlash,
 	C134Frames = c134Frames,
 	C134CrowdHold = c134CrowdHold,
 	-- Forget the kept parts (a fresh C134 run), and C134CrowdHold's rigs.
--- rev2/FxHarness.luau
+++ rev3/FxHarness.luau
@@ -80,6 +80,7 @@
 	"C134Win",
 	"C134Off",
 	"C134Room",
+	"C134RoomFlash",
 }
 -- The spec's 21 rows (Feature Design, Rows): Id, Slot, Name, Rarity, Set ("" for none), in table order.
 local ROWS = {
@@ -923,7 +924,20 @@
 	if not e then
 		return missing("C134Room")
 	end
-	return mark(e.ok == true, controlOf(e), "Room ok=%s | %s", tostring(e.ok), brief(e.real))
+	-- G5: the room's flash pass (FxProbe C134RoomFlash), the slot tried on last first, within the screen's budget
+	local flash = clientEvidence("C134RoomFlash")
+	if not flash then
+		return missing("C134RoomFlash")
+	end
+	return mark(
+		e.ok == true and flash.ok == true,
+		controlOf(e) and controlOf(flash),
+		"Room ok=%s flash ok=%s | %s | flash %s",
+		tostring(e.ok),
+		tostring(flash.ok),
+		brief(e.real),
+		brief(flash.real)
+	)
 end
 
 local function switchOffMark(): Mark
```

SCRIPTS MODIFIED (revision 3; against the mirror, with revision 2 in brackets)
- ReplicatedStorage.Shared.Theme (ModuleScript, 2268 -> 2307 lines [same]): unchanged from revision 1.
- ReplicatedStorage.Shared.CosFx (ModuleScript, 675 -> 1078 lines [1064]): G7, the reviewer's block. [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (ModuleScript, 1261 -> 1712 lines [1605]): G5. [surgical]
  - The reviewer's roomFlashPass and its three calls, plus the room rows' flashes and muted;
  - the slot-tried-on-last order (SLOT_KINDS, noteTryOn, the session state);
  - ClearPreview clears the session;
  - Debug.roomFlashes;
  - the header lines.
  - SyncPreview and ClearPreview are now the originals plus exactly 2 and 3 lines (checks-rev3.txt). Every other public function and Studio setter is byte-identical to the mirror.
- StarterPlayer.StarterPlayerScripts.Controllers.FxProbe (ModuleScript, 1276 -> 2168 lines [2034]): C134RoomFlash (roomFlashNow, roomOrder, c134RoomFlash, and the ROOM_* test constants), the header, READINGS. [surgical]
- ServerStorage.VoxelTest.FxHarness (ModuleScript, 1230 -> 1315 lines [1301]): roomMark requires C134RoomFlash and its control; PROBES lists it. [surgical]

THE NUMBERS (summary.json, "revision": 3)
| Script | Mirror bytes / djb2 | Revision 3 bytes / djb2 | Revision 2 |
|---|---|---|---|
| ReplicatedStorage.Shared.Theme | 86179 / 1738746139 | 88584 / 1406261756 | same |
| ReplicatedStorage.Shared.CosFx | 22632 / 2649558527 | 36964 / 245151654 | 36591 / 3949760175 |
| StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx | 38570 / 3421878540 | 55490 / 1910220828 | 51201 / 467402423 |
| StarterPlayer.StarterPlayerScripts.Controllers.FxProbe | 45937 / 1660042331 | 78789 / 783524440 | 73721 / 3222484895 |
| ServerStorage.VoxelTest.FxHarness | 40339 / 1455563822 | 43280 / 1080840626 | 42924 / 1212937827 |
- Place digest: 2884464183 still reproduces, from the unchanged manifest and with the orig files swapped in.
  - Expected after the apply: 2032816716. This supersedes revision 2's 2344621373 and revision 1's 3737216605.
  - 155 scripts, 5 rows changed; schema v3 unchanged.
- The largest Source is still Theme at 88,584 characters (under the 200,000 limit). FxProbe is 78,789.

VERIFICATION (revision 3, offline only)
- [x] StyLua 2.5.2 --check exits 0 on new\ and on orig\; the broken control copy exits 1.
- [x] Selene 0.29.0 reports 0 errors, 0 warnings and 0 parse errors on the five files; the control file gives 1 error and 1 warning.
- [x] No CR bytes.
- [x] checks.txt: 110 of 110.
  - It is revision 2's set less the SyncPreview and ClearPreview byte-identity checks, which G5 changes and checks-rev3 now checks.
  - Every guard and switch line is still byte-identical and in order.
- [x] checks-rev3.txt: 12 of 12:
  - SyncPreview and ClearPreview are the originals plus exactly the G5 lines;
  - roomFlashPass has 3 calls;
  - the slot tried on last ranks first;
  - SLOT_KINDS;
  - Debug.roomFlashes;
  - the reviewer's two shot lines;
  - CosFx is byte-identical to try\CosFx.luau;
  - C134RoomFlash is wired in FxProbe and FxHarness.
- [x] mirror-gate on a fresh copy: MIRROR GATE PASSED, 155 scripts, 0 findings.
  - remote-audit 0 (28 handlers, 55 callers); exploit-lint 0; content-lint 0; schema-guard 0; selene 0; stylua 0; blocking 0.
  - The gate wrote inside the copy only.
- [x] Port: room.mjs passes. run.mjs (161 ok), oracle.mjs (69 of 69) and scan-sim.mjs still pass. G7 holds for 16 of 16 item/path pairs.
- [ ] Applied in Studio and read back: not done. Apply all five files from new\ in one Edit pass, then check the bytes, djb2 and the digest 2032816716.
- [ ] Strict types checked by the analyzer: no luau-analyze exists offline.
  - The new tables are typed (`{ [Entry]: number }`, `{ [string]: string }`), and `clone :: Model` is explicit.

APPLY NOTES (revision 3)
- These supersede revision 2's digest.
- Walkthrough: add a Client step in the hub after C134Caps: `C134RoomFlash`. It takes about 3 s: two orders, each waiting about 1.2 s for its preview to end.
- Expect FxMarks 12 of 12, with mark 11 now requiring C134RoomFlash.
- In its evidence, look for:
  - real.capeLast.quiet: Item flashes 3 not muted, Stream flashes 3 muted, used 3, budget 3, recent "Cape";
  - real.capeLast.during: budget 2, used 0;
  - real.trailLast: the reverse, with recent "DropTrail";
  - control: failed true, used 6.

ISSUES (revision 3)
- The review's #1 (G5), #2 (G7) and #3 (G6, wording) are done as amended. No new issues.

WAITING ON AIDEN:
- None

TOTAL: 5 scripts, 8580 lines (Theme 2307, CosFx 1078, CosmeticFx 1712, FxProbe 2168, FxHarness 1315), prepared offline, nothing applied
READY FOR REVIEW
