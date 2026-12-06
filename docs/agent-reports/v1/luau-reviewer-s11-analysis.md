=== REVIEW REPORT ===
Cycle: VoxelWars Release 2, K3b step 0.1 (Script Analysis on the 17 Slice 11 scripts)
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704). Not called. The mirror stood in for Studio (digest 3902545831, per the Game Master).
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s11-analysis.md (returned as text; the Game Master files it)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-k3b-addendum.md, Build Order 0.1. Spec: reports/v1/luau-scripter-s11-step3-apply.md
Task: judge the luau-analyze 0.747 --!strict output (old solver in full, new solver as a cross-check) for the 17 Slice 11 scripts.
Scope: FOCUSED. I judged 147 old-solver lines (12 groups) and 436 new-solver lines, reading each at its mirror line together with its surrounding function. That is about 90 distinct sites in 12 of the 17 files.
- 7 integration points checked:
  - CrateService result payloads (for MetaHarness:953/956);
  - cloneEmitter's return type (for CosmeticFx:500);
  - rowsFor, ITEM_RIGS and Theme.Wardrobe.Turn (for WardrobeProbe and FxProbe);
  - WardrobeRules:906 (the Workshop case);
  - Hooks.BeginRoom and scan (the pcall group);
  - the MetaConfig Index.Rewards type;
  - walletOf's callers.
- Out of scope: a fresh review of the Slice 11 code (revision 2 was reviewed and applied). Theme, MetaConfig, Net, Main and ClientMain have no remaining old-solver lines.
Completeness: the 17 mirror files match .mirror-manifest.json (at 2026-11-20T18:07:25Z) by line count and byte count, and each starts with --!strict. Every cited line was read. Whole files were not reread, by design (this is a judging-only task).
Play session: not checked; no Studio call was made.

FOREMAN FINDINGS: none (no gate run in this task)

ANALYZER FINDINGS: old solver, remaining-old-solver.txt, 147 lines in 12 groups (the groups add up to 147)

| G | Where (src-mirror path:line) | Lines | Message | Verdict | Why |
|---|---|---|---|---|---|
| 1 | Wear:180; WardrobeRules:473, 475-478, 480, 481, 507, 517 (x4), 553, 554, 646, 661, 677, 678; CosFxService:142, 148; KitArt:281, 306, 310, 313, 323, 341, 355, 358, 362, 589, 594, 605, 608, 613, 617, 625, 632, 636, 641, 648, 651, 663, 668; CosmeticFx:468, 488, 1267, 1347 (x2); Wardrobe:1315, 1386; WardrobeProbe:236, 2377; MetaHarness:1449, 3682 | 55 | Unknown type used in + - * / .. | NOISE | The operands are CFrame, Vector3, Vector2, InputObject or Instance.Name values, which have no type without the Roblox definitions. With them, every one of these operations is defined. |
| 2 | KitArt:584, 657 | 2 | structural type t1 cannot be compared with t1 | NOISE | `inst == template` and `inst.Parent ~= template` compare Instance identity; both sides are Instances once the definitions load. |
| 3 | KitArt:343 | 1 | Expected to return 2 values, but 1 is returned here | NOISE | boxIn returns `relative.Position, Vector3.new(...)` (KitArt:343-348), which is two values. The unknown `Vector3` global turns the second value into an error pack. The caller at KitArt:387 (`local centre, half = boxIn(frame, row)`) receives both. |
| 4 | CosmeticFx:1292, 1294 (plus the 3 unparsed continuation lines, which are 1294's GetScale body); FxProbe:1274, 1389 (x2); MetaHarness:338; FxProbe:956, 957 (x2) | 9 | Value of type '*error-type*?' could be nil / Expected this to be ... / 'unknown' has no key Time, Value | NOISE | A Model or Player parameter of unknown type is widened to `*error-type*?` when it is passed to a helper that takes `Instance?` (rootOf, auraVolumes). Each site is guarded at run time: CosmeticFx:1287 returns before line 1292 whenever root is nil, and a nil character always gives a nil root; FxProbe's volumeSpot returns at `if not r`; followReading is only called under `if first and firstId` (FxProbe:1437); walletOf's callers (MetaHarness:356, 396) pass a checked player. FxProbe:956/957 come from NumberSequence.Keypoints being untyped. |
| 5 | CosmeticFx:1172 `pcall(scan, os.clock())`; WardrobeStage:306 and Wardrobe:201 `pcall(step)`; Wardrobe:1868 `pcall(h.BeginRoom)`; MetaHarness:2257 `pcall(body)` | 5 | Function only returns 1 value, but 2 are required here | TYPE-ONLY, not worth annotating | Each wrapped function returns nothing (scan uses a bare return; step and BeginRoom are typed `() -> ()`). The built-in pcall type `(boolean, R...)` does not model the error message the VM returns as the second value on failure, so at run time `err` is the message exactly when `ok` is false. Studio's panel shows the same five lines, because it uses the same built-in. |
| 6 | FxProbe:2110; Wardrobe:1128; Wardrobe:1876 | 3 | "Off" vs "Full"; "Offer" \| *error-type* vs "Workshop"; "Closed" vs "Opening" | TYPE-ONLY, not worth annotating | All three are old-solver refinement bugs; each comparison can be true, and no branch is hidden. See the notes below the table. |
| 7 | CosFx:1246; CosFxService:496; CosmeticFx:1952; WardrobeStage:2301; Wardrobe:2068; FxProbe:1791, 1792 | 7 | Expected 'number'/'boolean'/'string', got the optional type | TYPE-ONLY, not worth annotating | Assigning nil deletes the key, and that is the intent: `over[kind] = n` resets a quota, `breaks[name] = if on then true else nil` turns a break off, and `dress.Head = row.Head` leaves the slot undressed. Every one is a Studio-only setter (`assert Config.IsStudio`) or probe code. |
| 8 | FxProbe:1561-1721 (26 "Key ... is missing from '{\| \|}'" and 11 "Expected type table") and FxProbe:1809 | 38 | Key missing / Expected type table in `{ [string]: any } \| {\| \|}` | TYPE-ONLY, worth annotating (LOW #1) | `local mine = parts.C134Aura or {}` (1555) and `parts.C134Items or {}` (1779). The empty literal is a sealed table, so the union refuses every field. At run time `mine` is a plain table (`parts: { [string]: { [string]: any } }`, FxProbe:233). |
| 9 | WardrobeRules:144, 337; FxProbe:996; MetaHarness:1659 (x2), 1660, 2128, 2129; WardrobeProbe:905, 913 (x2), 2110 (x2), 2112, 2114, 682 | 16 | Expected 'number \| string', got 'unknown' / 'unknown' has no key 'Id' / Expected type table, got 'unknown' / WardrobeProbe:682 Expected 'number', got 'string' | TYPE-ONLY, not worth annotating | The keys and values come from iterating a table literal and are all strings or rows at run time. In WardrobeRules, FIXED_HINTS (line 68) and the `{ RareFrom, ["Sparkle.From"] }` literal have string keys. In WardrobeProbe:905/913 the rows from rowsFor are COS.List rows; a nil row just never becomes a key of the literal, so nothing indexes nil. WardrobeProbe:682: `{ "Side", ROOM.Turn.Side }` is typed `{ string }` from its first element, but Turn.Side, Back and Front are numbers (Theme:1119-1121). |
| 10 | CosFx:285 | 1 | Expected '{any}', got 'nil' | TYPE-ONLY, not worth annotating | After `if not cached then cached = {}`, the old solver keeps `cached` refined to nil; at run time it is the new table that `orders[slot]` stores. |
| 11 | MetaHarness:1210; MetaHarness:3878 (x3) | 4 | Table type not compatible (missing Amount, Path) / Expected 'string', got number, boolean, {\| \|} | TYPE-ONLY, optional (LOW #2) | Line 1210: two op shapes in one literal, and the first element fixes the type. Line 3878: the deliberately mixed junk list is fed to `ask(value: any)` (MetaHarness:3824). Studio only. |
| 12 | FxHarness:1206 (x3), 1243 (x3) | 6 | Value of type '{ [string]: any }?' could be nil | TYPE-ONLY, optional (LOW #2) | `open.kill.sent` and `open.win.sent` are read straight after `open.kill = {...}` and `open.win = {...}`. Session.kill and Session.win are optional (FxHarness:52-53), and the old solver does not narrow a field when it is assigned. markBaseline is MetaHarness's mark (FxHarness:1309) and does not touch the session, so the field is never nil at these lines. Studio only. |

Notes on G6, the string-literal comparisons:
- **FxProbe:2110.** `if e.kind == "Stream" and e.tier ~= "Off" then ... elseif e.kind == "Item"`: in the else branch the old solver narrows e.tier to "Off", but every non-Stream entry reaches that branch. An Item entry arrives with any tier, so `e.tier == "Full"` is a real comparison (your own item is kept at Full). Studio only.
- **Wardrobe:1128.** It is the same else-of-`and` narrowing, after `main.Kind == "Offer" and main.Source and main.Key`. WardrobeRules:906 builds `{ Kind = "Workshop", ..., Key = row.Id }`, every earlier test fails for it, and the branch fires Store_Buy, which StoreService:156 guards. Live file; the Workshop exists only with Theme.KitArt on.
- **Wardrobe:1876.** The early `if roomState ~= "Closed" then ... return end` (line 1845) narrows the upvalue to "Closed". The old solver keeps that narrowing inside the task.defer closure even though line 1865 sets `roomState = "Opening"`. At run time the closure reads the current value, which is the intended stale-token guard. This is the Studio-only NoCut control.

NEW-SOLVER CROSS-CHECK: remaining-new-solver.txt, 436 lines. None of them points at a real defect missing from the old list.
- **MetaHarness:1479, "Argument count mismatch. Function expects 2 arguments, but 3 are specified": NOISE.** The line is `model:FindFirstChild(name, true)`. Instance:FindFirstChild(name, recursive?) takes that boolean. Without the definitions, the solver built `model`'s type from its first call at MetaHarness:1452 (`FindFirstChild("HumanoidRootPart")`, one argument). This is rigIssues, code from before Slice 11.
- **MetaHarness:953/956, "Key 'code' / 'refund' not found in table '{ read crateId: "Gem" }'": NOISE.** The test `e.data.crateId == "Gem"` narrows `data` (Entry = `{ [string]: any }`, MetaHarness:216) to a one-key table. Both keys are real:
  - CrateService:142, 147 and 151 send `{ code = "closed"|"policy"|"funds", crateId = id }`;
  - CrateService:180-187 send `refund = refund`;
  - MetaHarness:2271 reads `.code` the same way.
- **CosmeticFx:500, "Cannot add property 'Parent'": NOISE.** cloneEmitter is annotated `: ParticleEmitter` and returns `source:Clone()`. Without the definitions, the solver typed `e` from the three fields cloneEmitter writes (Enabled, Speed, Size). makeVolume (CosmeticFx:469) parents its emitter the same way.
- **"Type 'nil' / 'never' does not have key ..." at Wear:130, 480, 545; WardrobeProbe:1779, 1995, 1996, 3136; KitArt:354: NOISE.** Without the definitions, a `typeof(x) == "Instance"` or `"Vector3"` refinement of an untyped value resolves to never or nil. Every one of these accesses sits behind its typeof check.
- **TYPE-ONLY; the shapes match at run time:**
  - Wear:529 and 549 (the WornInfo literals carry the WornInfo fields).
  - MetaConfig:2337 and 2377: SEASON_REWARDS `{ [1] = { Gems = 10 }, [2] = { Gems = 40 } }` is assigned into `{ [number]: { Gems: number?, Own: string? } }` (MetaConfig:157, 1188); IndexService:75 and 135 read it by tier.
  - CosFxService:270 and 374 (`{Candidate}` vs table, after a `type(...) == "table"` check on an `any` value); CosFxService:312 and WardrobeProbe:280 (a call that `type(...) == "function"` guards).
  - The handler return-shape lines in MetaHarness (463, 479, 490, 2938/2948, 3451/3465, 3468/3496, 3559/3566, 3572/3594, 3670/3713, 3717/3731): each handler's first `return { ok = false, error = ... }` fixes its return type.
  - MetaHarness:4126-4132; FxProbe:352, 1699-1709, 1856, 1883; the FxHarness `~(false?)` lines; WardrobeProbe:466, 1920, 3141, 3301.
  - "Cannot iterate over a table without indexer" (WardrobeRules:142, 335; FxProbe:994; WardrobeProbe:904, 2103; MetaHarness:1658, 2125).
- **NOISE from generic or type-function failures over untyped engine values:**
  - CosFx (213 lines), WardrobeRules (50), KitArt (38), and CosmeticFx:321, 322, 411, 413 and 498.
  - Theme:281 and MetaHarness:1831, 3705: table.insert overloads made ambiguous by error-typed values.
  - MetaHarness:3268-3286 and 3458.
  - WardrobeRules:106 has no operator at all; it is a table.freeze of two string constants, so the constraint was reported at the wrong line.
- **131 "Expected this to be" lines lost their message body to the filter.** I judged each at its code line:
  - CosFx: 114 lines (numberAttr and TemplateLive generics), NOISE;
  - MetaHarness: 12 lines (handler return shapes), TYPE-ONLY;
  - MetaConfig: 2 lines (SEASON_REWARDS, above), TYPE-ONLY;
  - WardrobeStage:1213, 2224 and CosmeticFx:498, NOISE.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Two `or {}` tables in FxProbe produce 38 of the 147 panel lines
Location: StarterPlayer.StarterPlayerScripts.Controllers.FxProbe:1555 and :1779   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/FxProbe.luau:1555, 1779)
Expected: a Script Analysis panel that reads clean where that costs one annotation.   Actual: the old solver types `mine` as `{ [string]: any } | {| |}` and flags every field access.
Impact: none at run time. The 38 lines (FxProbe:1561-1721, 1809) bury real warnings. FxProbe is Studio only; CosmeticFx.Init loads it by FindFirstChild. Not a K3b blocker: do it at the next FxProbe edit.
Fix: luau-scripter — annotate both locals.
Current code:
```lua
	local mine = parts.C134Aura or {}
```
```lua
	local mine = parts.C134Items or {}
```
Replacement code (complete function or block, paste as-is):
```lua
	local mine: { [string]: any } = parts.C134Aura or {}
```
```lua
	local mine: { [string]: any } = parts.C134Items or {}
```

#2 [LOW]: Harness quiets (FxHarness, 6 lines; MetaHarness, 4 lines)
Location: ServerStorage.VoxelTest.FxHarness:1199-1206 and :1236-1243; ServerStorage.VoxelTest.MetaHarness:1208-1211 and :3878   (mirror: ServerStorage/VoxelTest/FxHarness.luau, MetaHarness.luau)
Expected: no panel lines from Studio-only harness code.   Actual: an optional field is read straight after it is assigned, and two literals mix element types.
Impact: none at run time. Studio only. Optional.
Fix: luau-scripter — read the fresh table through a local, and cast the two mixed literals the way CosFx:1025 and FxProbe:2076 already do (`:: { any }`).
Current code (FxHarness, t134Kill):
```lua
	open.kill = {
		sent = debug.sent.KillFx - before,
		rows = rows,
		floor = floor,
		wantIndex = CosFx.IndexOf("KillFx", if type(own) == "string" then own else nil),
	}
	markBaseline()
	return { ok = open.kill.sent == 1, sent = open.kill.sent, wantIndex = open.kill.wantIndex }
```
Replacement code:
```lua
	local kill = {
		sent = debug.sent.KillFx - before,
		rows = rows,
		floor = floor,
		wantIndex = CosFx.IndexOf("KillFx", if type(own) == "string" then own else nil),
	}
	open.kill = kill
	markBaseline()
	return { ok = kill.sent == 1, sent = kill.sent, wantIndex = kill.wantIndex }
```
Current code (FxHarness, t134Win):
```lua
	open.win = {
		sent = debug.sent.WinFx - before,
		rows = rows,
		host = host,
		wantIndex = CosFx.IndexOf("WinFx", if type(own) == "string" then own else nil),
	}
	markBaseline()
	return { ok = open.win.sent == 1, sent = open.win.sent, wantIndex = open.win.wantIndex }
```
Replacement code:
```lua
	local win = {
		sent = debug.sent.WinFx - before,
		rows = rows,
		host = host,
		wantIndex = CosFx.IndexOf("WinFx", if type(own) == "string" then own else nil),
	}
	open.win = win
	markBaseline()
	return { ok = win.sent == 1, sent = win.sent, wantIndex = win.wantIndex }
```
Current code (MetaHarness, C36):
```lua
	local merged = T.Merge(base, {
		{ Op = "Add", Path = "HubGold", Amount = 30 },
		{ Op = "Own", Set = "Cosmetics", Id = "Title_Rookie" },
	})
```
Replacement code:
```lua
	local merged = T.Merge(base, {
		{ Op = "Add", Path = "HubGold", Amount = 30 },
		{ Op = "Own", Set = "Cosmetics", Id = "Title_Rookie" },
	} :: { any })
```
Current code (MetaHarness, C59):
```lua
	for _, junk in { "Fly", "sprint", "", 5, true, {}, Vector3.zero } do
```
Replacement code:
```lua
	for _, junk in { "Fly", "sprint", "", 5, true, {}, Vector3.zero } :: { any } do
```

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService/Server/Services/ReceiptService.luau:82. The only `PurchaseFinished` hits are on the server (PassService:294 re-checks game-pass ownership; ReceiptService:12 is a comment). Nothing in Slice 11 prompts a purchase.
- ProcessReceipt count: 1, at ReceiptService.luau:82.
- PolicyService: PolicyGate.luau exists (GetPolicyInfoForPlayerAsync); CrateService answers a policy refusal with code "policy" (CrateService:147). No analyzer finding touches it, and I did not re-audit it in this task.
- Free text between players: no TextBox in any mirrored script; Slice 11 adds no text channel.
- Client-supplied amount/reward/position/outcome: none. Slice 11 adds no client-to-server path; KillFx_Play and WinFx_Play run server to client only (CosFxService:8 is a comment saying nothing here listens to a client).

VERIFIED CORRECT:
- Security: CosFx, CosFxService, CosmeticFx, FxProbe and FxHarness contain no FireServer, InvokeServer, OnServerEvent, OnServerInvoke, purchase prompt or loadstring. No analyzer line sits in a remote handler.
- Data: no analyzer line touches a live DataStore call. MetaHarness's Studio-store calls (323, 353, 394, 2353) are each inside pcall.
- Memory and lifecycle: no finding points at a connection, a player table or a teardown (not re-reviewed in this task).
- Cross-system:
  - The keys the new solver doubted exist (CrateService:142-151, 185).
  - boxIn returns two values to a caller that takes two (KitArt:343/387).
  - cloneEmitter returns a ParticleEmitter (CosmeticFx:500).
  - The Workshop branch is reachable (WardrobeRules:906 feeds Wardrobe:1128).
  - The row shapes behind G9 hold (Theme:1119-1121, FxProbe:194, FxProbe:233).
  - The unknown-global lines the Game Master filtered name only real Roblox globals (summary-old-solver.txt: Enum, Vector3, CFrame, UDim2, task, Vector2, script, game, workspace, Instance, warn, Color3, ColorSequence, NumberSequence, RaycastParams, ColorSequenceKeypoint, NumberSequenceKeypoint, Font, UDim, Random, TweenInfo, NumberRange, DateTime). So no misspelled global or missing `local` hid in the filter. The deprecated wait, spawn, delay and tick globals are absent from that list and from a grep of the 17 files.
- Conventions: all 17 files have `--!strict` on line 1, and the mirror equals the manifest by lines and bytes.
- Live paths: no finding is REAL, so nothing live players reach today, or after K3b turns the switches on, changes at run time. The TYPE-ONLY lines in live files (Wardrobe 201/1128/1868/1876/2068, WardrobeStage 306/2301, WardrobeRules 144/337, CosFx 285/1246, MetaConfig 2337/2377 on the new solver only) should be left as they are before K3b. Any edit to those files reopens the 0.1 checks (C134, C133, C152, C153, Test 7 scene 1) for no runtime gain.
- Not confirmed: what Studio's own panel shows with the Roblox definitions and resolved requires (see LIMITS). To confirm, Aiden would open View > Script Analysis on these 17 scripts once, or the Game Master would run a definitions-aware analyzer.

LIMITS: Running without the Roblox definitions or require resolution, this pass cannot see four kinds of finding Studio's panel would report:
1. wrong engine members, wrong method arities and wrong Enum items (these sink into the filtered unknown-global and unknown-type lines or the error-type cascades);
2. cross-module keys, arities and return shapes (183 unresolved requires, so every Config, Theme, MetaConfig and CosFx row read, and every call between these modules, goes unchecked);
3. misspelled type names (filtered with the 663 unknown-type lines; these are type-only and erased at run time);
4. lints that need the definitions (DeprecatedApi on engine members).

It can also report old-solver lines that Studio would word differently or not report at all (G6, MetaHarness:1210). The closest stand-alone equivalent of the panel is luau-lsp analyze with Roblox's globalTypes definitions and a Rojo sourcemap. That would be a second tool download, needing the same kind of approval Aiden gave for this one.

WAITING ON AIDEN:
- None

FIX ORDER: n/a (#1 and #2 are independent and optional; apply them at the next edit of FxProbe, FxHarness or MetaHarness, not before K3b unless that file is being edited anyway)

Inputs read (absolute): C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\reports\v1\s11-analysis\remaining-old-solver.txt, remaining-new-solver.txt, summary-old-solver.txt, summary-new-solver.txt; code under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\src-mirror\

VERDICT: PASS
