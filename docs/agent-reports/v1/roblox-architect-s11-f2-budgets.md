<!-- Filed by the Game Master from roblox-architect's returned document (the architect has no Write tool). 2026-11-18. Verbatim in substance; tables and code blocks kept exactly. -->

# VOXELWARS WARDROBE SLICE 11 F2 BUDGETS — Architecture Document
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 F round 2 budgets (R2-S11-F2), 2026-11-18 | Studio: not provided (read-only run, no MCP; src-mirror at HEAD = Studio after R2-S11-AURAFEET, 155 scripts, place digest 2884464183 per luau-scripter-s11-aurafeet-apply.md) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-f2-budgets.md
Architecture: reports/v1/roblox-architect-slice11-vfx.md (named in Task; amended here), with wardrobe-art/mythic-fx-spec.md sections 6, 7, 9 and 11.3 | Task: TYPE C (feature spec, an amendment to reports/v1/roblox-architect-slice11-vfx.md): the particle budgets, quotas, tiers and C134 marks that carry out two of Aiden's 2026-11-18 decisions without breaking phones.
Task type: C-SYSTEMIC | Genre: VoxelWars (live; universe 10773531246)
Feature: R2-S11-F2 budgets: Mythic full in matches, and everyone in range in the town
HOOK: Your effects finally show: a kill throws a heroic ring along the ground and a rising column where the foe fell, a quiet ring of motes follows you round the town, a win showers you in confetti, fireworks, coins, a beam or a starfall crown, every trail is a picture that gets wider and lasts longer with rarity, and a Mythic or Legendary hat or cape carries its own effect.
ORIGINALITY CHECK: PASS
Originality source: carried from Slice 11 (roblox-architect-slice11-vfx.md, itself carried from Slice 10); this amendment changes no loop, metadata or place structure
CONTENT LABEL TARGET: Mild (as declared)
KITS USED: none
PART BUDGET: 2012 Workspace BaseParts, unchanged (+0; hard limit 5000; actual before this cycle 2012, the K3b addendum preflight "Map 2,012 parts")

Paths are relative to T-Interactive/games/voxelwars/ unless they start with `src-mirror/`. Find code by string, never by line number.

## Overview

**What Aiden decided** (ask 63, resolved 2026-11-18, state.json):
1. "Mythic effects FULL in matches". He chose it over "quiet strength, on you and the nearest wearer only, pausing while a win effect plays".
2. Town crowd: "Everyone in range". There is no 6-aura / 6-wearer count limit: every player within 60 studs shows its aura and its hat or cape effect. The question told him the budget then scales and low-end phones may drop frames.
3. Also decided, with no code change: the hat's effect plays when a Mythic hat and cape are both worn (`CosFx.Pick`, as built); the names are kept; the trail stars pause at a win (this now covers all 5 stream trails, the same code path); the Win Effect shot is kept (R2-S11-WINFRAME closed as declined).

**Where physics and phones force a limit:**
- **Town.** Showing everyone at the approved strengths (every aura full, you and the nearest item full, the rest quiet, the streams) costs 380.38 live particles at 24 players. That is 3.2 times the town limit of 120. On low-end it costs 130.44, 2.2 times 60. Everyone at full strength would cost 572.88 (f2-checks.json "scenarios").
  - So every player in range still shows, but the strength steps down as the crowd grows.
  - With 6 players or fewer the town looks exactly as it does today.
- **Match.** Full strength on every wearer costs 162.96 at 8 players and 214.44 at 12, about twice the 106 the page promised.
  - So full strength goes to you and the nearest wearer; the next wearers step down; every wearer in range shows at least its body.
  - The limit has to rise to 106: at 80, even your own effect alone cannot stay full at a 12-player win (60 reserved + 12 + 11.87 = 83.87).
- **Flashes.** A crowd breaks the 3-flashes-a-second rule when the whole screen is counted. That is true under today's quotas too: 6 Storm streams make 15 a second.
- **Phones.** The crowd cannot be put on a phone before the publish, because the stand-in crowd is Studio-only and bots wear nothing.

**The design in five lines:**
1. A fourth tier, **Min**: an effect's lead emitter alone (the aura's ring, the Mythic body, the Legendary accent) at its low-end rate. It is derived from attributes every template already carries, so there is no new template, manifest row, upload or frozen-tier change.
2. The count quotas are replaced by **one nearest-first ledger** per 0.25 s scan, the HubWorldFx `choose(from, lowEnd, ParticleCap)` precedent. Everyone in range starts at Min; a Theme ladder then upgrades you first, then the nearest, while the scene's cap holds.
3. **Caps:** Hub 120 (60 on low-end) is unchanged. Match goes from 80 to 106 (53 on low-end). The Room is unchanged.
4. **At a win** the streams still pause (Aiden's yes). The item effects keep playing: `Item.PauseAtWin = false`, because the pause was part of the option he declined.
5. **A screen flash pass:** at most 3 flash events in any second across the whole screen, yours first. A flashing KillFx or WinFx takes its share first.

**Findings:**
- #1 [HIGH] Screen-level flashes. Location: CosmeticFx has no screen pass; CosFx.Validate checks each template alone. Actual: up to 6 Storm streams in the hub (8 in a match) at 2.5 a second each, plus Static Crackle, Gilded Gleam and the Mythic sparkles. Impact: photosensitivity; Studio-only today because the switch is off live. Fix: luau-scripter, the flash pass in D6.
- #2 [MEDIUM] Count quotas cannot express "everyone in range". Location: CosFx.Rank and the Theme Quotas Hub and Match rows. Fix: luau-scripter, the ledger in D2.
- #3 [MEDIUM] Match cap 80 cannot hold "full" at a 12-player win. Fix: Caps.Match 106 (D3).
- #4 [MEDIUM] FxHarness BUDGETS will fail C134 Rows after 43g (it still holds Starfall 11.4, Void 11.5 and Crown 5.87, and has no rows for Bubbles, Snow, Petals or Storm). Fix: luau-scripter in this prep, with the values in Script Modifications.
- #5 [MEDIUM] FxProbe C134Trail expects Trail_Void's stream only (`STREAM_RATE = 6`), so it fails after 43g. Fix: the STREAMS table in Script Modifications.
- #6 [LOW] The server's Max Players is not in the repo. Found per mode in src-mirror/ReplicatedStorage/Shared/Config.luau `Modes`: BedWars 8, SkyWars 8, Duels 2, TNTRun 12, Spleef 12, MurderMystery 12; Training 1 (Modes/Training.luau `Mode.MaxPlayers = 1`). Missing: the place's Max Players (Game Settings). Fix: the Game Master reads `maxPlayers` read-only from the public games API and records it in state.json. The design holds up to 49 players in range (26 on low-end) whatever that number is.
- #7 [LOW] Large soft cards (overdraw) grow with the crowd: in the worst town 58 against today's 24; in a 12-player match 17 against 4. Not measured on a phone (R-A).

**Today's readings, for calibration:** running game 15 Nov: hub 107.55 / 120 (low-end 38.84 / 60), fight 67.72 / 80, win 21 / 80, room 89.07 / 120. Texture memory 16 Nov: room peak 118.22 MB, 8-dressed match 110.5 MB.

## Feature Scope
- **Flavour:** C-SYSTEMIC. Client code, shared rules, Theme rows and the C134 harness. No world, server or remote change, and no template change.
- **Agents:** luau-scripter (Theme, CosFx, CosmeticFx, FxProbe, FxHarness); luau-reviewer; experience-designer (the optional Python twin of the ledger, Build Order 1a); roblox-playtester (Tests 6, 7 and 8); computer-player (real input and the stills); Game Master (the Max Players read, the session, the record). Not needed: world-builder, ui-designer.
- **World changes:** no.
- **Current actuals:** Workspace 2012 BaseParts; scripts 155 (AURAFEET apply, 2026-11-18); schema v3 in Studio (v4 is K3b's L step; nothing here touches data).

## Feature Design

### D1. Tiers (one new tier, no new template)

| Kind | Full | Quiet | **Min (new)** | Off |
|---|---|---|---|---|
| Aura (5) | template Rate: 8 (low-end: the LowRate set, 3.01; Hearth 3.0) | not used by the ladder | the ring alone (the attachment whose name starts `AuraRing_`) at its LowRate 0.25/s × 4 s = **1.0** on both paths | beyond 60 studs; in matches; while your room is open |
| Stream (Bubbles, Snow, Petals, Void, Storm) | Rate: 3 (Storm 2.8); low-end LowRate 0, so no candidate | none | none: Min is Off for a stream, and the ribbon (a Trail, no particles) still shows on everyone at any distance | as Min, plus paused at a win |
| Item (4 Mythic, 4 Legendary) | RateFull: Mythic ≤ 12.87, Legendary ≤ 5.95 (low-end × 0.5: 6.44 / 2.97) | RateQuiet: ≤ 4.12 / ≤ 1.91 (low-end × 0.5) | the lead alone (`Role` Body for Mythic, Accent for Legendary) at RateQuiet × Item.LowEndRate (0.5): Mythic **0.9-1.0**, Legendary **0.5**, on both paths | beyond 60 studs; while your room is open; at a win only if `Item.PauseAtWin` |

Min live per template (FxHarness MIN column): Aura_Fireflies, Leaves, Frost, Ember, Void 1.0 each; Mythic_FlameHalo 0.96 (plume 0.6 × 0.5 × 3.2); Mythic_PrismHalo 0.9 (corona 0.45 × 0.5 × 4); Mythic_Starfall 1.0 (band 0.5 × 0.5 × 4); Mythic_Void 1.0 (well 0.5 × 0.5 × 4); the 4 Legendary 0.5 each (accent 0.35 × 0.5 × 2.85); every trail 0.

Why Min still shows: it is the low-end body look shipping today. The Mythic body is the big soft card "that fills the effect's space" (mythic-fx-spec section 1), with its card interval at most about 0.44 s longer than its life, so it breathes and does not blink. The aura ring is the 5-stud ground ring.

Is a new tier template needed? No. The `Role`, `RateQuiet` and `LowRate` attributes and the `AuraRing_<n>` attachment names are already in all 34 templates; 43f, 43g, the manifests and frozen.json are untouched. A "minimal" row in the manifests would have changed the canonical hashes of 15 templates and stalled 43g's KEEP guard.

### D2. The ledger (replaces the Hub and Match count quotas)

`CosFx.Allocate(list, scene, cap, reserve)` is pure and deterministic. CosmeticFx calls it once per scan with every aura, stream and item entry.

```lua
export type Candidate = {
	Key: any, Host: any, Kind: string, -- Kind "Item" | "Aura" | "Stream"; Host = the character
	Distance: number, Own: boolean, Index: number, -- Index: a stable tie-break
	Cost: { Full: number, Quiet: number?, Min: number }, -- this device's live particles per tier
}
export type Ledger = { cap: number, reserve: number, floor: number, spent: number, hardStop: number, granted: { number } }
CosFx.Allocate(list: { Candidate }, scene: string, cap: number, reserve: number): ({ [any]: Tier }, Ledger)
```

1. In range: a candidate is in range when it is your own or its Distance is within `Range` (60). Everything else is Off.
2. Order: your own entries first, then by Distance, then by `Ladder.KindOrder` (Item, Aura, Stream), then by Index.
3. Floor: a candidate starts at Min when `Ladder.Floor[scene]` is true and its Cost.Min is above 0; otherwise at Off. `spent = reserve + Σ floor costs`.
4. Hard stop: while spent plus your own Full upgrades would pass the cap and another in-range character remains, the farthest character goes Off entirely, and `hardStop` goes up by 1. This only happens above 49 in range (26 on low-end) in the town, and never in any mode.
5. Steps, in the order of `Ladder[scene]`: walk `order`; a candidate qualifies when it matches the step's Who and Kind ("All" matches every kind), ranks below the step's tier, and has a cost for that tier; `delta = Cost[step.Tier] - Cost[tier]`; if `spent + delta > cap`, the step ends (no skipping, so the nearest always comes first); otherwise grant it; the step also ends after `Count` grants (0 = no limit).
6. Tier rank: Off 0 < Min 1 < Quiet 2 < Full 3.
7. Studio: `CosFx._SetLedger(false)` makes step 5 ignore the cap. It is the control.

The ladder (Theme rows; Count 0 = every other one):

| # | Hub | Match |
|---|---|---|
| 1 | Own, all kinds, Full | Own, all kinds, Full |
| 2 | Item Full ×1 (the nearest wearer) | Item Full ×1 (the nearest wearer) |
| 3 | Aura Full ×2 | Stream Full ×7 (8 with yours) |
| 4 | Stream Full ×2 | Item Quiet ×every other |
| 5 | Item Quiet ×every other | |
| 6 | Aura Full ×3 more (6 with yours) | |
| 7 | Stream Full ×3 more (6 with yours) | |

The tier by rank and distance (worst rows; a cheaper real crowd climbs further): you: aura, stream and item Full, always (in the Room everything is Off, as today); the nearest wearer: item Full (on low-end the biggest crowds can drop it: 24 in the town; at a win in a match); every other wearer within 60 studs: item Quiet while the budget lasts, nearest first, otherwise Min; auras: you and the 2 nearest Full, then 3 more while the budget lasts, every other aura in range Min (the ring); streams: yours and the 2 nearest, then 3 more in the hub or 7 more in a match while the budget lasts, beyond those the ribbon only; beyond 60 studs Off, as today (no separate distance rule is needed; `Range` stays the only distance cut); Legendary follows the Mythic rule in the same list (approved 2026-11-11), so Mythic full in matches covers Legendary too.

### D3. Worst cases (worst row per tier: aura 8 / 1.0 Min; stream 3; item 12.87 / 4.12 / 1.0 Min; KillFx 18 (10); WinFx 24 (15))

Town, normal path (cap 120; players in range include you):

| Players | This design | Items F / Q / Min | Auras F / Min | Streams | Today's 6/6 guard (shown) | Everyone at approved strength | Everyone full |
|---|---|---|---|---|---|---|---|
| 6 | **108.22** | 2 / 4 / 0 | 6 / 0 | 6 | 108.22 (6) | 108.22 | 143.22 |
| 8 | **118.46** | 2 / 6 / 0 | 6 / 2 | 6 | 108.22 (6 of 8) | 138.46 | 190.96 |
| 12 | **118.94** | 2 / 10 / 0 | 4 / 8 | 4 | 108.22 (6 of 12) | 198.94 | 286.44 |
| 16 | **119.94** | 2 / 10 / 4 | 3 / 13 | 4 | 108.22 (6 of 16) | 259.42 | 381.92 |
| 24 | **117.34** | 2 / 5 / 17 | 3 / 21 | 3 | 108.22 (6 of 24) | 380.38 | 572.88 |

Town, low-end path (cap 60; streams off):

| Players | This design | Items F / Q / Min | Auras F / Min | Approved strength | Everyone full |
|---|---|---|---|---|---|
| 6 | **39.18** | 2 / 4 / 0 | 6 / 0 | 39.18 | 56.7 |
| 8 | **45.30** | 2 / 6 / 0 | 6 / 2 | 49.32 | 75.6 |
| 12 | **57.54** | 2 / 10 / 0 | 6 / 6 | 69.6 | 113.4 |
| 16 | **59.51** | 2 / 10 / 4 | 3 / 13 | 89.88 | 151.2 |
| 24 | **59.47** | 1 / 0 / 23 | 3 / 21 | 130.44 | 226.8 |

Match, Mythic full (cap 106, low-end 53; no auras). Reserve while fighting: KillFx MaxPlaying 2 × the worst KillFx (36 / 20). Reserve at the win: + 1 WinFx (60 / 35); streams paused; items not paused.

| Players | Fight | Items F / Q / Min, streams | Win | Items at the win | Low-end fight | Low-end win | Today (quiet ×2) fight / win | Full on every wearer |
|---|---|---|---|---|---|---|---|---|
| 8 | **104.22** | 2 / 4 / 2, 8 | **104.22** | 2 / 4 / 2 | **45.24** (2 / 6 / 0) | **52.68** (1 / 4 / 3) | 68.24 / 60 | 162.96 (low-end 71.52) |
| 12 | **105.10** | 2 / 3 / 7, 8 | **105.10** | 2 / 3 / 7 | **52.42** (2 / 9 / 1) | **52.44** (1 / 0 / 11) | 68.24 / 60 | 214.44 (226.44 with all streams; low-end 97.28) |

Limits (`CosFx.MaxCrowd`: the largest crowd whose floor plus your own Full fits): Hub 49 / 26 low-end; MatchFight 55 / 27; MatchWin 34 / 12. The largest mode is 12, so every mode holds. The town holds "everyone in range" literally up to 49 players within 60 studs (26 on low graphics); past that, the farthest turn off (ask 1).
Control (`_SetLedger(false)`, Hub 24, normal): every step granted regardless of the cap gives 116.38 items + 66 auras + 18 streams = **200.38 > 120**.
Room: unchanged at 89.87 / 46.45.

### D4. Pauses, hysteresis and attach
- Win: `pauseForWin` keeps switching the streams off and clearing them (all 5 stream trails). The items stay, and the ledger re-runs with the WinFx reserve, so on the normal path nothing changes; on low-end some items step down at once.
- Upgrade hold: `Ladder.UpgradeHoldSeconds = 1`. A tier rises only after the ledger has wanted it for 1 s (your own entries exempt); a tier falls at once, so applied tiers are never above the ledger's and the applied sum stays within the cap. Tier changes only set Rate, so nothing pops or flashes.
- Attach spread: `Ladder.AttachPerScan = 8`. At most 8 entries attach their emitters per scan (yours at once), so a crowd of 24 arriving attaches over about 0.75 s.
- Orbits move only on Full and Quiet entries. A Min entry's orbit emitters are at rate 0, and no lead emitter sits on an orbit attachment (checked by Validate).

### D5. Phone cost

| Worst scene | Path | Cosmetic live (cap) | Beside it | Enabled emitters (today) | Large soft cards live: Mythic bodies + aura rings (today) | Screen flashes | Texture upper bound (measured) |
|---|---|---|---|---|---|---|---|
| Town, 24 in range | normal (graphics Automatic or 4+, so most phones, R4) | 117.34 (120) | HubWorldFx ≤ 250 (hub only) | ~66 (~37) | 58 (24) | ≤ 3 in any second | 123.2 MB (hub 107.17 measured) |
| Town, 24 in range | low-end (saved graphics ≤ 3) | 59.47 (60) | HubWorldFx LowEnd rows | ~54 (~28) | 48 (12) | ≤ 3 | same |
| Match, 12 | normal | 105.10 (106), fight and win | none | ~41 (~24) | 17 (4) | ≤ 3 | 161.7 bound (110.5 measured at 8) |
| Match, 12 | low-end | 52.42 / 52.44 (53) | none | ~35 (~12) | 12 (2) | ≤ 3 | same |

- Particles: the town's cosmetic cap is unchanged, so its particle exposure is today's (up to 370 live with HubWorldFx, +12 over today's 358). The match rises by 26 but stays under the town's 120, and HubWorldFx does not run there.
- Overdraw (mythic-fx-spec section 9 item 8, never run): every Mythic wearer in range keeps its body, at half rate beyond the nearest few. Estimate: one card covers about s² ÷ (3.49 d²) of a 16:9 screen at FieldOfView 70 (7% at 10 studs, 1.8% at 20, 0.45% at 40 for a 5-stud card). Spread town (24 within 60 studs): the 34 extra cards add about 0.1-0.2 screen layers. Dense cluster (24 within 15 studs): about 1.3 layers against about 0.5 today (low-end about 1.0 against 0.26). This is where a phone can drop frames: the cost Aiden accepted.
- Draws: about +29 enabled emitters in the worst town and about +17 in a 12-player match.
- Texture memory: hub bound 119.4 + 3.75 MB with mips = 123.2, under 150; "everyone in range" adds no texture past the bound. The match bound is 161.7 (R1, unchanged in kind).
- How it is proven (no MicroProfiler): (1) ledger readings from `CosmeticFx.Debug()` (live, cap, ledger, tiers, flashes, emittersOn, largeCards) sampled every 0.1 s on Heartbeat (the C134 Caps marks); (2) FxProbe "C134Frames" (not a mark; needs RenderStepped > 0): RenderStepped dt mean and p95 over 3 s for the switch off, 8 spread, 24 spread and 24 dense, plus `Stats.RenderCPUFrameTime`, `RenderGPUFrameTime` and `SceneDrawcallCount` under pcall (the dev PC's relative cost, not a phone); (3) Test 7 GraphicsTexture in scenes 1, 2 and the new scene 4; (4) Aiden's phone right after the Release 2 publish, with the levers as Theme rows (ask 4).

### D6. Kid safety and photosensitivity

| Source | Per effect (house rule ≤ 3/s) | Crowd, no screen guard | This design |
|---|---|---|---|
| Thunderclap, Starburst (KillFx) | 1 per play | ≤ 2 a second whatever the crowd (the client plays ≤ 2, each lasts ≥ 1.2 s; the server sends ≤ 2 per recipient window) | same; ambient flashes give way while one plays |
| Storm trail bolts | 2.5/s (3 in a worst second) | today's 6 streams: 15/s; the ladder's 6 (hub) or 8 (match): 15-20/s | one flashing source at a time |
| Static Crackle, Gilded Gleam, Mythic sparkles | 2.8 / 2.5 / ≤ 2.4 at Full; Crackle and Gleam 1 at Quiet; 0 at Min | 2 Full + 10 Quiet in a 12-player crowd: about 15/s | ≤ 3 total |

Guard (CosmeticFx flash pass, after the tiers): budget = `Theme.Fx.MaxFlashesPerSecond` (3) minus Σ ceil(FxFlashes) of the KillFx and WinFx playing (not previews); walk the entries, yours first (`Ladder.FlashKinds`: the trail, then the hat or cape), then by distance; each entry's `CosFx.TemplateFlashes(t, tier, lowEnd)` is Σ ceil(Flash × rate) over its Flash emitters; it fits or it is flash-muted (its Flash emitters go to rate 0, the rest keep its tier); a flashing KillFx or WinFx re-runs the pass with itself counted before its first Emit, and its end sets nextScan = 0. Result: no 1-second window holds more than 3 flash events on screen; tier changes never flash; no other content changes.

## Script Modifications
One write per file, on top of the AURAFEET sources (155 / 2884464183). Read every Studio source first.

**Theme** (src-mirror/ReplicatedStorage/Shared/Theme.luau)
- CURRENTLY: `Caps = { Hub = 120, Match = 80, LowEndShare = 0.5 }`; `Quotas.Hub/Match` carry Aura, Stream, ItemFull and ItemQuiet; there is no ladder.
- CHANGE, inside the frozen literal (the switch lines are untouched):

```lua
Caps = { Hub = 120, Match = 106, LowEndShare = 0.5 },
Quotas = {
	Hub = { KillFx = 0, WinFx = 0 },
	Match = { KillFx = 2, WinFx = 1 },
	Room = { Aura = 1, Stream = 1, ItemFull = 1, ItemQuiet = 0, KillFx = 1, WinFx = 1, Sparkle = 24 },
} :: { [string]: { [string]: number } },
Ladder = {
	Hub = {
		{ Who = "Own", Kind = "All", Tier = "Full", Count = 0 },
		{ Who = "Other", Kind = "Item", Tier = "Full", Count = 1 },
		{ Who = "Other", Kind = "Aura", Tier = "Full", Count = 2 },
		{ Who = "Other", Kind = "Stream", Tier = "Full", Count = 2 },
		{ Who = "Other", Kind = "Item", Tier = "Quiet", Count = 0 },
		{ Who = "Other", Kind = "Aura", Tier = "Full", Count = 3 },
		{ Who = "Other", Kind = "Stream", Tier = "Full", Count = 3 },
	},
	Match = {
		{ Who = "Own", Kind = "All", Tier = "Full", Count = 0 },
		{ Who = "Other", Kind = "Item", Tier = "Full", Count = 1 },
		{ Who = "Other", Kind = "Stream", Tier = "Full", Count = 7 },
		{ Who = "Other", Kind = "Item", Tier = "Quiet", Count = 0 },
	},
	Floor = { Hub = true, Match = true },
	KindOrder = { "Item", "Aura", "Stream" },
	FlashKinds = { "Stream", "Item" },
	LeadRoles = { "Body", "Accent" },
	LeadAttachments = { "AuraRing_" },
	UpgradeHoldSeconds = 1,
	AttachPerScan = 8,
	LargeCardStuds = 3,
	DesignCrowd = { Hub = { 6, 8, 12, 16, 24 }, Match = { 8, 12 } },
},
-- Item gains: PauseAtWin = false
```
- READS: none (data). EDGE CASES: Room rows are unchanged; the KillFx and WinFx counts stay where onKill and onWin read them.

**CosFx** (src-mirror/ReplicatedStorage/Shared/CosFx.luau)
- CURRENTLY: `Rank` gives per-kind count quotas; `SceneSum` gives quota × worst; `TemplateLive` knows Full and Quiet only.
- CHANGE: (1) `Tiers.Min = "Min"`. (2) `CosFx.IsLead(e)`: true when `Role` is in LeadRoles, or the parent Attachment's name starts with a LeadAttachments prefix. (3) `emitterLive` at Min: a lead item emitter RateQuiet × Item.LowEndRate × Lifetime.Max; a lead loop emitter LowRate × Lifetime.Max; anything else 0, on both paths, so `TemplateLive(t, "Min", lowEnd)` works. (4) `CosFx.TemplateFlashes(t, tier, lowEnd)` as in D6 (math.ceil(x − 1e-9)). (5) `CosFx.Worst(slot, field)`: today's local `worst`, made public. (6) `CosFx.Allocate` exactly as in D2; `Rank` is removed (CosmeticFx.scan was its only caller). (7) `SceneSum(scene, lowEnd, crowd?)`: for Hub, MatchFight and MatchWin it runs Allocate on a synthetic crowd (you at distance 0, others at 2, 4 and so on, each with the worst Aura, Stream and Item costs per tier; matches have no aura; on low-end there is no stream; MatchWin has no stream, and no item when PauseAtWin; reserve MatchFight = Quota(Match, KillFx) × Worst("KillFx"), MatchWin adds Quota(Match, WinFx) × Worst("WinFx"); the default crowd is the largest DesignCrowd; Room as today). (8) `CosFx.MaxCrowd(scene, lowEnd)`. (9) `Validate` adds: exactly 1 lead per Aura and ItemFx template and 0 elsewhere; no lead with Flash or EmitCount; no lead under an attachment with OrbitR; Min > 0 for every Aura and ItemFx, and Min below Quiet for items; every SceneSum at each DesignCrowd within its cap, and MaxCrowd ≥ max DesignCrowd; it drops today's quota-only scene loop. (10) Studio: `_SetLedger(on?)` (nil resets); `_SetQuota` stays for Room, KillFx and WinFx.
- READS: Theme.Fx.Cos (Ladder, Caps, Range, Item, Quotas), Theme.Fx.MaxFlashesPerSecond.
- EDGE CASES: the module stays pure (no yield, no throw); an empty list returns `{}` and `spent = reserve`; the tie-break by Index keeps a reading reproducible.

**CosmeticFx** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/CosmeticFx.luau)
- CURRENTLY: per-kind `CosFx.Rank`; the room and the win force Off (`paused and kind ~= AURA`); `budgetAt` covers Full and Quiet; every not-Off item orbits.
- CHANGE: (1) newEntry caches per template key (a module table): Costs[lowEnd] = { Full, Quiet, Min } from TemplateLive; Flashes[lowEnd][tier]; Large = the lead's largest Size key ≥ LargeCardStuds; it adds `FlashMuted`, `DueTier` and `DueSince`; the emitter rows gain `Lead`, `Flash` and `MinRate`. (2) scan: builds one Candidate list across kinds (a stream is no candidate on low-end; an aura is none in a match unless `_Break("AuraInMatch")`); in the Room scene everything is Off; during a win streams are Off, items only if `Item.PauseAtWin`; reserve = 0 in the hub, in a match KillFx quota × Worst("KillFx", Live or Low) plus the WinFx share while `now < winUntil`; cap = `capOf(scene, lowEnd)`; then Allocate, the D4 hold and attach budget, the D6 flash pass, then `setTier`. (3) applyRates: Min gives a lead its MinRate and every other emitter 0, with no further low-end factor; FlashMuted gives Flash emitters 0; `Enabled = Rate > 0` as today. (4) budgetAt returns the cached Min cost for Min. (5) orbitAll moves only Full and Quiet entries. (6) onKill and onWin: a shot whose template FxFlashes > 0 is registered, `scan(now)` runs, then it emits; its endShot sets `nextScan = 0`. (7) Debug adds `ledger = { cap, reserve, floor, spent, hardStop, granted }`, `tiers = { Aura, Stream, Item → { Full, Quiet, Min, Off } }`, `flashes = { budget, used, muted, playing }`, `emittersOn`, `largeCards`, `inRange`, `held`, `attachWaiting`. (8) Studio: `_Break` accepts "NoFlashGuard".
- READS: CosFx (Allocate, TemplateLive, TemplateFlashes, Worst, IsLead), Theme.Fx.Cos, RewardFx.IsLowEnd.
- EDGE CASES: the hold keeps applied ≤ desired, so Debug().live ≤ ledger spent + playing shots ≤ cap; after a downgrade, live particles age out within their lifetime (≤ 4 s; R-E); SyncPreview and the room are unchanged (Full on the clone).

**FxProbe** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/FxProbe.luau): the readings in the C134 table below. Test constants (not game tunables): `CROWDS = { 8, 12, 16, 24 }` with rigs on rings at 5-55 studs plus one at 61; a dense variant within 15 studs for C134Frames; `STREAMS = { Trail_Bubbles = {2.5}, Trail_Snow = {2}, Trail_Petals = {2}, Trail_Void = {6}, Trail_Storm = {2.5, 3} }`; `FLASH_RIGS`: 6 rigs with Trail_Storm and Cape_Thunder, 6 with Head_Crown. New Studio-only readings, not marks: "C134Frames" (D5) and "C134CrowdHold" (builds the 24 crowd for captures; C134Reset clears it). `resetAll` also calls `CosFx._SetLedger(nil)` and `_Break("NoFlashGuard", false)`.

**FxHarness** (src-mirror/ServerStorage/VoxelTest/FxHarness.luau): BUDGETS changes (finding #4): Fx_Mythic_Starfall { 11.6, 3.92, 5.8, 1.96 }; Fx_Mythic_Void { 10.75, 3.95, 5.38, 1.98 }; Fx_Legendary_Crown { 5.63, 1.7, 2.81, 0.85 }; Fx_Trail_Bubbles, Fx_Trail_Snow and Fx_Trail_Petals { 3, 3, 0, 0 }; Fx_Trail_Storm { 2.8, 2.8, 0, 0 }; a new MIN column as in D1. `SCENES` becomes `CROWD`: Hub { 6 = 108.22 / 39.18, 8 = 118.46 / 45.30, 12 = 118.94 / 57.54, 16 = 119.94 / 59.51, 24 = 117.34 / 59.47 }; MatchFight { 8 = 104.22 / 45.24, 12 = 105.10 / 52.42 }; MatchWin { 8 = 104.22 / 52.68, 12 = 105.10 / 52.44 }; Room { 89.87 / 46.45 }; MAXCROWD { Hub 49 / 26, MatchFight 55 / 27, MatchWin 34 / 12 }. `CONTROL_HUB` 156.22 becomes `CONTROL_NOLEDGER = 200.38`. The reset calls `pcall(CosFx._SetLedger, nil)`.

### C134 marks (12, unchanged in number; FxMarks = 12 stays the K3b precondition)

| # | Mark | Change | Control (must fail first) |
|---|---|---|---|
| 1 | Rows | BUDGETS as above; each template's TemplateLive(t, "Min", false and true) equals MIN within 0.011; Validate 0 (with the lead and crowd rules) | unchanged: the Fx_KillFx_Leaves fixture with EmitCount 41, LE 0.8 and FxLive 99 gives ≥ 3 problems |
| 2 | Caps | Server: the CROWD and MAXCROWD tables within 0.011, each ≤ its cap. Client (C134Caps), at 8, 12, 16 and 24 HUB_WORST rigs, normal and `_SetLowEnd(true)`: every sample has live ≤ cap and ledger.spent ≤ cap; every rig within 60 is non-Off for Aura and Item; the rig at 61 is Off; at 24 each Min entry has exactly 1 enabled emitter (its lead at MinRate) and 0 orbit moves. Flash crowd (FLASH_RIGS): flashes.used ≤ 3 at every sample, and exactly the walk's first fitting sources unmuted. Room previews as today; a hub KillFx dropped | `CosFx._SetLedger(false)`: SceneSum("Hub", false, 24) = 200.38 > 120, and the client's 24-rig live > 120; then `_Break("NoFlashGuard")`: used > 3 |
| 3 | Trail | each of the 10 rows as today, but streams per STREAMS (Storm 2 emitters, rates 2.5 and 3; the other four 1 emitter each; Leaves, Sparks, Emerald, Ember and Starlight none), all Rate 0 and disabled on low-end | unchanged: KitAssets off gives a flat 1.6 ribbon |
| 4-6 | KillRange, KillRate, KillWho | unchanged (server) | unchanged |
| 7 | KillClient | as today, plus the flash duck: with a Trail_Storm rig at 6 studs in the match, a `_Receive` of KillFx_Thunder lowers flashes.budget by 1 and mutes the Storm bolts in the same frame; they come back within 0.5 s of FxSeconds + ClearPad; live ≤ 106 fighting and at the win | NoKillCap (4 play), then NoFlashGuard (the bolts keep Rate 2.5 during the Thunderclap) |
| 8 | Aura | hub with AURA_RING 5-61: you, 5, 10, 15, 20 and 25 Full (6); 40 and 55 **Min**, each with 1 enabled emitter (AuraRing_) at LowRate 0.25; 61 Off; the Feet frame as AURAFEET; match and back phases as today | unchanged: `_SetFeet(3.4)` and AuraInMatch |
| 9 | WinFx | client part (in C134Kill): at the win the streams are Off and cleared, the items keep their win-ledger tiers (yours Full), a later KillFx is dropped, the streams resume after FxSeconds + PauseExtra; server part unchanged | NoWinPause: the streams keep playing |
| 10 | Items | hub and match alike: you and the 5-stud rig Full; the 20, 30, 35, 40, 45 and 50 rigs **Quiet**; 70 Off; the same plays-ids as today; rates as today; orbit moves equal the orbit attachments of Full and Quiet entries | unchanged: ItemFullEveryone makes the 40-stud rig Full |
| 11 | Room | unchanged | unchanged |
| 12 | SwitchOff | unchanged | unchanged |

Reruns: C133 13/13, C152 10/10, C153 7/7, C130 8/8, world/48 E1-E6 and 48g. roblox-playtester: Test 6 (34 templates; CosFx.Validate 0); Test 7 scene 1 (the room peak); scene 2 (an 8-player Bed Wars match, the player and 7 bots carrying 8 distinct fixture trails including the 5 streams and the 8 item effects, plus all 6 KillFx and 1 WinFx; Debug().live ≤ 106 throughout); new scene 4 (the town with 24 C134CrowdHold rigs wearing every aura, trail and item effect among them: ≤ 150 MB; live ≤ 120, ≤ 60 low-end); Test 8. computer-player: the Slice 11 room steps by real input (unchanged), plus stills.

## Data Flow and Config (new rows only)
Remotes: none new; no payload changes. KillFx_Play and WinFx_Play and their server checks are untouched; nothing is sent by CosmeticFx.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Theme.Fx.Cos.Caps.Match | number | 106 (was 80) | CosFx, CosmeticFx | Mythic full in matches with every wearer shown; holds the 12-player win (D3); the page's ~106 |
| ...Quotas.Hub / .Match | table | Hub { KillFx 0, WinFx 0 }; Match { KillFx 2, WinFx 1 } | CosmeticFx onKill/onWin, the reserve | the Aura, Stream, ItemFull and ItemQuiet counts move into the ladder |
| ...Ladder.Hub / .Match | list of { Who, Kind, Tier, Count } | as in Theme above | CosFx.Allocate | the upgrade order; at 6 players or fewer the hub is exactly today's look |
| ...Ladder.Floor | table | { Hub = true, Match = true } | CosFx.Allocate | everyone in range shows at least Min (false gives the old Off) |
| ...Ladder.KindOrder | list | { "Item", "Aura", "Stream" } | CosFx.Allocate | one character's entries, in order |
| ...Ladder.FlashKinds | list | { "Stream", "Item" } | CosmeticFx flash pass | on one character the trail's bolts come before the hat's or cape's sparkle |
| ...Ladder.LeadRoles | list | { "Body", "Accent" } | CosFx.IsLead | what Min keeps on an item effect |
| ...Ladder.LeadAttachments | list | { "AuraRing_" } | CosFx.IsLead | the aura's ring; Validate fails loudly on a rename |
| ...Ladder.UpgradeHoldSeconds | number | 1 | CosmeticFx | no flicker at the budget's edge; downgrades at once keep the cap |
| ...Ladder.AttachPerScan | number | 8 | CosmeticFx | a crowd arriving attaches over about 0.75 s, not in one frame |
| ...Ladder.LargeCardStuds | number | 3 | CosmeticFx.Debug | which leads count as large soft cards (the overdraw reading) |
| ...Ladder.DesignCrowd | table | { Hub = { 6, 8, 12, 16, 24 }, Match = { 8, 12 } } | CosFx.Validate, FxHarness | the crowds C134 proves |
| ...Item.PauseAtWin | boolean | false | CosmeticFx | Aiden chose Full over "quiet and pause"; true restores the pause |
| Theme.Fx.MaxFlashesPerSecond (existing) | number | 3 | now also CosmeticFx's screen pass | one rule, screen-wide |

Studio-only overrides: `CosFx._SetLedger(on?)` and `CosmeticFx._Break("NoFlashGuard", on)`, both `assert(Config.IsStudio)`, nil resets.

## Existing System Interactions
- CosFxService (server): unchanged; its 2-per-recipient window and 120-stud range are why the KillFx reserve (2) is safe.
- HubWorldFx: unchanged; the same nearest-first-within-cap pattern, keeping its own 250.
- Room and WardrobeStage: unchanged; the Room scene still turns every town effect off; previews run at Full on the clone.
- AURAFEET (applied): this edit sits on its Feet code; C134 Aura keeps its Feet control.
- The F2 build (43g, 48g): this spec reads no new attribute; after 43g, Rows passes only with this spec's BUDGETS (finding #4).
- The item body prewarm (experience-designer handoff, not built): Emit(1) on leaving Off applies at Min too.
- RewardFx.IsLowEnd: unchanged (R4).
- Foreman: no remote (R1-R3 none), no data (S2 quiet), no asset id (C3).
- K3b: "C134 12/12" stays the step 0.1 precondition.
- frozen.json: the Mythic "open" items (match rule, two-Mythic, names) are now decided; the Game Master records them at the f2 freeze; no pinned file changes.

## Build Order
Rules for every step: each save is publish-safe (every path behind `Theme.KitArt` / `KitAssets.Enabled()`); no "PASS" or "ready" line before a step ends; no play session while a game is in front.
0. R2-S11-AURAFEET is applied (155 / 2884464183); its save is pending (Aiden). This spec is prepared on those sources.
1. Offline, in parallel with the F2 texture uploads: 1a experience-designer: a Python twin of the ledger, `tools/kit/make_fx_tex.py -- --f2 --ladder`, writing `art/kit/fx/f2/ladder-checks.json` (new; f2-checks.json untouched), reproducing D3 exactly (every table, the 200.38 control and the MaxCrowd values). 1b luau-scripter: prepares Theme, CosFx, CosmeticFx, FxProbe and FxHarness, gate-clean on a copy. 1c luau-reviewer, focus: the cap proof (floor + hard stop + break-on-fail); the hold keeps applied ≤ desired; the flash pass counts playing shots before the first Emit; Min rates not double-halved on low-end; Rank's removal leaves no caller; strict types. Loop until VERDICT: PASS.
2. The F2 template build, as planned: uploads recorded in uploaded-fx.json; `make_fx_filing.py --f2 --file` and `--check`; 43g, then 48g (pass true), then 48 (E6).
3. Apply 1b (Edit, DevPlayLock nil, one write per file, read back by bytes and djb2). Mirror and mirror-gate: 0 findings.
4. One session (about 70 minutes, no game in front, display awake; merged with the F2 retake session): the walkthrough below; roblox-playtester Tests 6, 7 (scenes 1, 2, 4) and 8; computer-player: real-input room steps, and stills of the 24 crowd (you, the nearest Full, a Min wearer at about 45 studs) at desktop and phone size, and a match with two Mythic wearers Full; the F2 retakes.
5. Aiden re-reviews the redone effects and answers the asks below, then saves. The Game Master freezes f2 and records the decisions.
6. K3b step 0.1 closes: C134 12/12, the reruns, Test 7 and the save. Then 0.2 onward.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Workspace (actual 2012) | +0 | nothing saved in Workspace |
| Run time | +0 | effects attach to existing parts and Terrain attachments; FxProbe's rigs are client-only and Studio-only, destroyed by every reading |
| Scripts | 155 → 155 | no new script |

Total Workspace: 2012 of 5000; reserve 2988.

## PLAY-TEST WALKTHROUGH
**Goal:** in Studio, the ledger carries out both decisions within the caps: town, everyone within 60 studs shows aura and item at 8, 12, 16 and 24 players, ≤ 120 (≤ 60 on low-end); match, Mythic full on you and the nearest, ≤ 106 (≤ 53), fighting and at the win; never more than 3 flashes on screen in any second; the 5 stream trails as F2 built them.
**Proof:** `ServerStorage.VoxelTest` attribute `FxMarks` = 12, read with execute_luau datamodel "Server" within 10 s of `check C134`: `return game:GetService("ServerStorage").VoxelTest:GetAttribute("FxMarks")`. The evidence reads `controls=12/12 failed as expected`. The Caps evidence shows `crowds["24"].live <= 120` with `shown.aura == 24` and `shown.item == 24`.
**Controls:** in-game input as in the Slice 11 walkthrough: W, LeftControl, E at the Locker, Q; clicks on `PlayerGui.HubPanels.LockerPanel.WardrobeList...` paths. Harness (Server): `game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("<cmd>", {})`. Probes (Client): `game.Players.LocalPlayer.PlayerScripts.Controllers.FxProbe.Run:Invoke("<id>")`, then Server `call:Invoke("clientEvidence", { id = id, json = <string> })`.
**Hazards per zone:** Workspace.Map (the town): none. The t134Match arena: the bot is passive, so dying here is not expected; rerun t134Match. The room: none.
**Steps:**
1. Edit: `get_studio_state` is Edit, DevPlayLock nil, no game in front; scripts 155 and the place digest is the post-apply value from step 3; 48g pass true; world/48 E6 pass; AgentHelpers installed.
2. start_stop_play. Expect Server and Client; ProfileLoaded true within 30 s; no `[CosmeticFx]` warning.
3. Server `t134Begin`. Expect `{ ok = true, granted = 34 }`.
4. Slice 11 walkthrough steps 4-8 unchanged: open the room, the KillFx, Aura, WinFx and Trail chips, wear Aura_Void, C134Room, close. Expect Cos_Aura "Aura_Void".
5. Client `C134Trail`. Expect `ok = true` and `real.streams.Trail_Storm.emitters == 2`.
6. Client `C134Aura` (hub part). Expect `real.hub.tiers` = 5-25 "Full", 40 and 55 "Min", 61 "Off".
7. Client `C134Items` (hub part). Expect 5 "Full", 20-50 "Quiet", 70 "Off".
8. Client `C134Caps`. Expect `ok = true`, `control.failed = true` (NoLedger 200.38, and NoFlashGuard used > 3), every crowd `within = true`, and `flashes.used <= 3`.
9. Client `C134Frames`, only if RenderStepped > 0. Record the readings (no pass/fail).
10. Client `C134CrowdHold`: screen_capture, then `C134Reset`.
11. Server `t134Match`. Then Client `C134Aura` (match part) and `C134Items` (match part: the same tiers as step 7).
12. Server `t134Kill`. Then Client `C134Kill`. Expect `ok = true`, and the flash duck muted then restored.
13. Server `t134Win`. Then Client `C134Win`.
14. Back in the hub. Client `C134Aura` (back) and `C134Off`.
15. Server `check { id = "C134" }`. Expect pass true, FxMarks 12, `controls=12/12 failed as expected`.
16. Test 7 scenes 2 and 4. GraphicsTexture ≤ 150 MB; Debug().live ≤ cap at every sample.
17. Server `t134End`. Expect `{ ok = true, restored = true }`. Then the reruns; stop play. In Edit expect DevPlayLock nil, no FxProbeRigs, no `CosFx_*` and no WardrobeClone.
**Abort if:** any control did not fail; any in-range rig shows Off for Aura or Item in a hub crowd of 24 or fewer; Debug().live is over its cap, or flashes.used over 3, at any sample; a KillFx plays in the hub; t134Begin returns ok false; RenderStepped stays 0 (skip only C134Frames and the stills, and ask Aiden to wake the display).

## Risk Areas
- R-A MEDIUM, overdraw in a dense crowd (about 1.3 screen layers of soft cards, an estimate). Not measurable on a phone before the publish; Aiden accepted possible frame drops. Levers, all Theme rows (each needs a publish once live): Caps.Hub, the ladder counts, `Ladder.Floor.Hub = false`.
- R-B MEDIUM, R4 carried: "Automatic" graphics never takes the low-end path, so most phones run the 120 / 106 path. Lever, not built: treat touch plus Automatic as low-end inside CosmeticFx (one rule, one row). Decide after the phone check.
- R-C MEDIUM, look: far effects step between Min and Quiet as people move. The 1 s hold limits it to once a second per entry; rate-only, so it never flashes.
- R-D LOW, Min reads weakly: Hearth Glow and Fireflies at Min are ring-only, and the ring may not read on the pale paving. The F2 lever is ready (Hearth ring LE 0.2; Fireflies #F2B630).
- R-E LOW, the ledger is a model: after a downgrade, live particles age out within their lifetime; worst case low-end at a 12-player win, about 14 over 53 for about 2 s, while the model stays within.
- R-F LOW, the aura lead is found by the `AuraRing_` attachment name. Validate requires exactly 1 lead per aura, so a filer rename fails C134 Rows.
- R-G LOW, Max Players unknown. Past 49 in range (26 on low-end) the farthest go Off. The Game Master reads maxPlayers.
- R-H LOW, the match draws more than any reading so far (106 against 67.72 measured); it stays under the town's 120.
- R1 HIGH-until-measured, unchanged: the match texture bound is 161.7 MB (110.5 measured at 8 dressed). Test 7 scene 2 re-measures it.

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "Town crowd as you chose ('everyone in range'): every player within 60 studs shows its aura and hat or cape effect with no count limit, and to stay inside the town's particle limit (120, or 60 on low graphics; full strength for everyone would need 380 at 24 players) the strength steps down as the crowd grows (you and the nearest wearer full, up to six auras and six trails full, the rest quieter, and in a big crowd the farthest show a lighter version: the aura's ring alone, the Mythic's big soft glow alone); with 6 players or fewer it looks exactly as now, and only past 49 players within 60 studs (26 on low graphics) would the farthest turn off. OK? Claude recommends yes.", "since": "2026-11-18" }
- { "gate": "studio_ui", "ask": "Mythic full in matches as you chose (Legendary follows the Mythic rule): full strength on you and the nearest wearer, the next wearers a step quieter, every wearer within 60 studs showing at least its glow, and the effects keep playing through the win (only the trail stars pause), which raises the match particle limit from 80 to 106 as the page said; full strength on every wearer would need 163 with 8 players and 214 with 12. OK? Claude recommends yes.", "since": "2026-11-18" }
- { "gate": "studio_ui", "ask": "Flash safety: the 3-flashes-a-second rule will count the whole screen, not each effect, so in a crowd only your own and the nearest flashing effect (Storm bolts, Static Crackle, sparkles) flash at a time, and a Thunderclap briefly stills the others; a crowd of Storm trails would otherwise reach 15 flashes a second. OK? Claude recommends yes.", "since": "2026-11-18" }
- { "gate": "studio_ui", "ask": "Phones: the crowd's frame cost can only be measured on the PC before release (the stand-in crowd runs in Studio only and bots wear nothing), so OK to accept the PC reading from the Slice 11 session, look at the town and a match on your phone right after the Release 2 publish, and lower the limits (one-line settings, a new publish) if it stutters? Claude recommends yes.", "since": "2026-11-18" }
- { "gate": "studio_ui", "ask": "About 70 minutes with no game open and the display awake, merged with the redone-effects retake session: crowd checks at 8 to 24 stand-ins, a test match, the frame and memory readings, and stills of the crowd and of Mythic full in a match. Claude drives Studio; nothing for you to click.", "since": "2026-11-18" }

ARCHITECTURE COMPLETE

---
GAME MASTER NOTE (2026-11-18): completeness checked (header, HOOK, ORIGINALITY PASS, CONTENT LABEL TARGET, KITS USED, PART BUDGET, PLAY-TEST WALKTHROUGH with FxMarks proof, ARCHITECTURE COMPLETE). Build Order step 2 (uploads, --f2 --file, 43g, 48g, 48) is already done (experience-designer-s11-f2-redo.md BUILD AND RETAKE). Findings #4 and #5 mean C134 Rows and Trail fail on the built templates until this change lands, so no C134 check runs before it.

---
GAME MASTER AMENDMENT (2026-11-19, from luau-scripter-s11-f2-budgets-prep.md SPEC GAPS; test design only, no Aiden gate):
- G1 (mark 7, KillClient flash duck): as written it cannot pass (your Head_PrismHalo, walked first, uses 2 of the 3 flashes, so a Trail_Storm rig's bolts at 3 stay muted before, during and after). Replaced by: a Cape_Thunder rig at 4 studs (nearest wearer, Full, expected muted) and a Head_Crown rig at 6 studs (Quiet, 1 flash). Before the Thunderclap the Crown flashes (2 + 1 = 3); a `_Receive` of KillFx_Thunder lowers flashes.budget by 1 and mutes the Crown in the same frame; it comes back within 0.5 s of FxSeconds + ClearPad; live <= 106 fighting and at the win. Controls: NoFlashGuard (the Crown keeps its rate during the Thunderclap) and NoKillCap.
- G2 (marks 3 and 10, pinned rates): the C134 Trail and C134 Items rate readings run with `_Break("NoFlashGuard", true)`, cleared after each reading and in resetAll; C134 Caps tests the flash pass itself.
- G3 (D4 timing): AttachPerScan counts entries (up to 3 a player), so 24 arriving settle in about 2.25 s at 0.25 s scans, not 0.75 s. Accepted; AttachPerScan stays 8.
- G4 (a reader the spec missed): FxHarness winMark and itemsMark read C134Kill's `streamsOff` and `itemsKept` (items keep their tiers at a win).
- G5 (from luau-reviewer-s11-f2-budgets.md #1, HIGH): the dressing room joins the screen-wide flash pass (Aiden's ask 92 counts the whole screen). In the Room scene the clone's entries and its previews are the whole screen: budget = MaxFlashesPerSecond less the playing previews' FxFlashes, spent first-fit on the clone's entries. Order: the slot the player most recently tried on first (the slot whose id changed last in SyncPreview's dress, kept per room session), then Ladder.FlashKinds (trail, then hat or cape). A flashing preview takes its share before its first Emit; its end gives it back. Proof folded into mark 11 (C134Room), FxMarks stays 12: a clone in Trail_Storm and Cape_Thunder with a KillFx_Thunder preview keeps unmuted room flashes <= 3 less the preview's, the most recently tried slot unmuted; control `_Break("NoFlashGuard")` gives > 3.
- G6 (luau-reviewer #3, LOW): D6's guarantee is stated as a rate: at every scan the flashing sources on screen sum to at most 3 a second (ceil per source), yours first. At a transition (a Thunderclap arriving, a wearer stepping nearer) one already-emitted small particle flash can carry over into the next second; never a sustained rate above 3, and every flashing source is a small particle, not a full-screen flash.
- G7 (luau-reviewer #2, LOW): Validate also requires an item's Quiet live at or under its Full live on both paths (the hold's cost proof).
