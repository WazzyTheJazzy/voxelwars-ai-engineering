=== REVIEW REPORT ===
Cycle: voxelwars polish round, Slices 6-7, delta review after the review fix round and the REVISION 2 wiring (lens: ARENAS)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: none given. The workflow takes the structured output only, so no file was written.
Architecture: T-Interactive/games/voxelwars/architecture-arenas.md (REVISION 2 sections 1a, 2, 3a, 6, 7, Script Modifications and Config, plus revision-1 section 3, which still stands)
Task: delta eea6f622..2dd3c0b6, arenas lens. Covers ArenaDecor (pickVictim/shedsBefore, ValidateSet item 7, Report isles, Init fallback), the Meta.ArenaDecor.BlockIsle row, the ArenaHarness R2 controls (f)(g)(h)(i)(j) and ISLES_EXPECTED, and world/90 R.verify and make_town_art.py rule parity.
Scope: MEDIUM. What I read:
- ArenaDecor.luau in full, 1303 of 1303 lines.
- MetaConfig: Meta.Textures (1142-1163) and Meta.ArenaDecor (2550-2700) inside the Polish block (1559-2801), plus the whole MetaConfig diff.
- The ArenaHarness diff (1005 lines), plus the full regions 236-262, 415-940, 1250-1260, 1388-1395 and 1560-1620.
- The world/90_arena_art_lib.luau diff (501 lines) and lines 670-700 at 2dd3c0b6.
- The make_town_art.py diff (360 lines).
Integration points checked (12): VoxelService.SetBlock 161-215 and resolveTextures 92-138, Blocks.luau 1-40 and 185-213, MatchService dress call 729-731, Main 107-117, Config.Stance.MaxSpeed (505), Config.Character.JumpHeight (130), and real-set geometry and attributes read in Studio.
Out of scope (other lenses of this cycle): MatchService HeldKills, ClassGear, IconRects, AnimationDataCard, AnimationPlayer, MetaUI, CutsceneProbe, BotHarness, GearHarness, and the gear rows of MetaConfig. The generated world/91-97 chunks are covered only through the lib and the generator.
Completeness: every in-scope script was read to its last line. I checked the Studio Sources in Edit before the play session began, and all three match the mirror manifest exactly (bytes / lines / djb2):
- MetaConfig 96547 / 2804 / 3525702584
- ArenaDecor 41092 / 1303 / 3208761554
- ArenaHarness 74135 / 2313 / 3836112311
The world-tool working tree equals commit 2dd3c0b6.
Play session: running per get_studio_state (Play; Client and Server), not started by me. It began after my Edit reads. I made no Studio call after I saw it and touched nothing. All of my Studio calls before it were read-only Edit queries.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gate-s67-r2.json: 127 files, complete mirror (placeVersion 255), 0 findings, 0 blocking.
- Bug #21 (remote-audit misses Net.Get("X").OnServerEvent), audited by hand: the added lines of the whole src-mirror delta (1758 lines) contain 0 of OnServerEvent, OnServerInvoke, FireServer, InvokeServer, Net.Get, RemoteEvent, RemoteFunction, PromptProductPurchase, PurchaseFinished, ProcessReceipt, DataStore, SetAsync, UpdateAsync, loadstring, TextBox, FilterStringAsync and PolicyService. No remote handler exists in the arenas files.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: Edit-time WallSkin depth split and TopFace template test are looser than the boot rule
Location:
- T-Interactive/games/voxelwars/world/90_arena_art_lib.luau:677 (R.verify WallSkin) and :534 (R.verify isle TopFace)
- T-Interactive/games/voxelwars/tools/world/make_town_art.py:479 (_check WallSkin)
- Boot rule: ServerScriptService.Server.Services.ArenaDecor:273 and :538-545 (mirror ArenaDecor.luau:273, 538-545)
Expected: one rule at all three checkpoints (generator, R.verify, ValidateSet), as review #5 asked. ArenaDecor.WallFace picks LowDepth when `b.Min.Y < HighFrom`, and faceIssue requires the BlockFaces template to be a Texture.
Actual:
- The room-side EPS 0.01 fix landed in both tools, and it matches ArenaDecor:268-272 exactly.
- Both tools still pick the depth limit with `highFrom - 1e-3`. A box whose bottom lies in [6.199, 6.2) gets HighDepth 1.6 in Edit but LowDepth 0.25 at boot.
- R.verify's TopFace test omits `tpl:IsA("Texture")`.
- Every other comparison in the tools is equal to or stricter than ValidateSet:
  - depth, span and top use +-1e-6;
  - the isle corner tolerance is 0.001 studs against ArenaDecor's 0.003;
  - isle Transparency must match exactly.
Impact: latent and Studio-only (Polish off live, so ArenaDecor is never required there). Today no WallSkin bottom is in that window; the nearest, measured in Studio, is the Shelf_Wall_MM at 6.318. If a re-laid piece lands at a 6.2 design bottom that float32 reads as 6.1995, with a depth over 0.25, it passes the generator and R.verify. The whole Murder Mystery set is then refused at boot, with one warning, and Studio MM matches start undressed: fail closed, the match itself unaffected.
Fix: world-builder. Drop the `- 1e-3` from the HighFrom split in both tools, and add the Texture-class test to R.verify's TopFace check. Then rerun `python -I tools/world/make_town_art.py --arenas` and the 90 → 96 chunks, and confirm R.verify returns [] for every set.
Current code (world/90_arena_art_lib.luau:677):
```lua
						local limit = (b[2] < ws.highFrom - 1e-3) and ws.lowDepth or ws.highDepth
```
Replacement code:
```lua
						local limit = (b[2] < ws.highFrom) and ws.lowDepth or ws.highDepth -- the boot rule: ArenaDecor.WallFace, b.Min.Y < HighFrom
```
Current code (tools/world/make_town_art.py:479):
```python
            limit = ws["lowDepth"] if b[1] < ws["highFrom"] - 1e-3 else ws["highDepth"]
```
Replacement code:
```python
            limit = ws["lowDepth"] if b[1] < ws["highFrom"] else ws["highDepth"]  # the boot rule: ArenaDecor.WallFace, b.Min.Y < HighFrom
```
Current code (world/90_arena_art_lib.luau:534):
```lua
						if #faces ~= 1 or not tpl or not f:IsA("Texture") or f.Name ~= "TopFace" or f.Face ~= Enum.NormalId.Top or f.Texture ~= tpl.Texture
```
Replacement code:
```lua
						if #faces ~= 1 or not tpl or not tpl:IsA("Texture") or not f:IsA("Texture") or f.Name ~= "TopFace" or f.Face ~= Enum.NormalId.Top or f.Texture ~= tpl.Texture
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74 (mirror grep; the Studio grep was cut short by the play session). The delta adds no purchase code. PurchaseFinished appears only in server-side PassService and ReceiptService, which are unchanged.
- ProcessReceipt count: 1 assignment, at ReceiptService:74 (mirror, which equals Studio per the hash check).
- PolicyService: not applicable to this lens. The delta adds no paid random item or trade, and no PolicyGate code is in it.
- Free text between players: none. No TextBox in any mirror script, none added. Decor refuses SurfaceGui and BillboardGui (RefuseClasses), and isles carry only Texture TopFaces.
- Client-supplied amount, reward, position or outcome: none. No remote was added or changed. Decor placement comes from server rows and Arena.OriginCell. Isles are validated server-side at boot.

VERIFIED CORRECT:
- Security:
  - ArenaDecor has no remote surface.
  - The _Set* overrides each `assert(Config.IsStudio)` (1275-1300).
  - Item 7 adds no runtime writer; it reads properties only.
  - Isle parts must carry neither `Block` nor `Key` (lookIssue 482-484, harness MAP_BLOCK_ATTRIBUTES), so no game code takes them for map blocks.
- Shed order (#1 of the last review):
  - shedsBefore (908-914) plus pickVictim (916-927) is logically identical to the old branches: Training first under ROWS.Shed.TrainingFirst (MetaConfig 2564: true), then the highest Seq. With TrainingFirst false, the newest is picked regardless.
  - Seq is set on every Dress, after `seq += 1` (1064, 1075), so it is never nil and never tied.
  - prune runs before every pick (936). The loop ends because each pass removes one Left entry. The Selene if_same_then_else error is gone (gate L1 0).
- ValidateSet item 7 against section 3a and REVISION 2:
  - a: isle class in BlockIsle.Classes; IsleId, IsleShape and IsleTheme are strings (555-562).
  - b: a direct child of ClassName Part with Shape Block, IsleBlock in BlockIsle.Blocks and a Shared.Blocks key, IsleRole in Roles, and the name `^Isle_<block>_%d+$` (574-585). The blockId is validated before it enters the pattern, and Blocks is a plain table with no __index.
  - c (gridIssue 459-478): RightVector.X and UpVector.Y at least 0.9999. Each size is 3n within GridSlack studs with n odd and n >= 1. The corner terms (min.X+1.5)/3, min.Y/3 and (min.Z+1.5)/3 are whole within GridSlack. This is the literal 3a text; float32 positions at <= 420 studs are 1e-5 exact.
  - Measured in Studio: all 268 isle parts have a corner deviation of 0.0 cells and a size deviation of 0.0 studs.
  - d (lookIssue 481-499): Material = def.Material, MaterialVariant = def.Variant, Color = def.Tint or white within ColorSlack per channel, and Transparency. This matches VoxelService.SetBlock 180-203. All six allowed blocks carry VW_<id> (Blocks 195-203).
  - e (faceIssue 502-549): a top-role part of a TopFace block with GrassTopOverlay on holds exactly one Texture named TopFace. It must sit on Face Top, with Texture equal to Assets.BlockFaces.<TopFace>.Texture and StudsPerTileU/V = Meta.Textures.StudsPerTile. The template is found with FindFirstChild only, and a missing one gives one issue per box. Other parts hold no Texture or Decal. Non-face children are left to RefuseClasses, so a planted light is one issue.
  - f: no strict overlap within OverlapEpsilon (594-600).
  - At most one item-7 issue per part (b exclusive, then the `or` chain). It runs after the part flags (646-656).
- No item-7 path errors on art data:
  - `.Shape` is read only after the ClassName check, and found[1] only after #found == 1.
  - Every config key it reads exists: Textures.StudsPerTile 3, FacesFolder "BlockFaces", GrassTopOverlay true (MetaConfig 1147-1149).
  - The BlockIsle row (MetaConfig 2584-2610) equals the architecture's Config block key for key, inside Meta.ArenaDecor and inside the Polish block.
- Report and fail-closed:
  - Report().sets[mode].isles = { count, parts } (1228).
  - Both SetEntry literals carry Isles: inspectSet 729 and Init's fallback 1157, so a missing or non-Model set reports 0/0 instead of throwing.
  - A refused set warns once at Init (1159-1168), and Dress returns `none:set` (1004-1006) without building anything.
  - Dress is called inside `pcall(dress, match)` (MatchService 729-731), and Main requires ArenaDecor under Polish inside a pcall (107-117). A missing BlockIsle row (assert at 85) therefore fails closed as one "[Main] ArenaDecor failed" warning, and matches start undressed.
- Performance:
  - Item 7 runs only in Init. Per isle it does one GetDescendants, about 15 property reads and one PartBox per part, and at most 15 overlap pairs (IsleL has 6 boxes): about 268 parts and under 400 pair tests across the 7 sets, well under a millisecond.
  - Per match, Dress is unchanged: one clone of the chosen groups, at most 160 parts. In Bed Wars that is 36 isle Parts plus 16 TopFace Textures, as section 3a budgets (16 = 12 Home tops + 4 Diag tops, measured).
- Harness controls can fail and test what they claim:
  - (f) (ITEM7_CONTROLS 654) moves the only top-role part of Diag@0, an IsleS whose S1 is Isle_Grass_2 (measured), 1 stud in x. Item 7c must report it. S1 and S2 sit on different layers, so no overlap issue is added. Without gridIssue the control reads 0 issues and Sets fails.
  - (g) destroys a TopFace on Team1.Home (IsleL; its three tops carry TopFace). Without faceIssue it reads 0 issues and Sets fails.
  - ISLES_EXPECTED (148) equals architecture section 7, and Studio reads the same: BW 8/36, SW 16/68, Duels 7/28, TNT 14/54, Spleef 14/54, MM 0/0, Training 7/28.
  - Control (h), a Diag isle removed, proves the count check can fail.
  - (i) moves the Quarry inside Reach; (j) gives an isle part a Block attribute.
  - Reach uses Config.Stance.MaxSpeed 24, Config.Character.JumpHeight 4.3 and workspace.Gravity, against the keep-out box with REACH_TOP 0 for TNT Run and Spleef. These match the 1a reachable-box table: BW ±145.5/72, SW top 90, Training top 48, TNT ±40.5/0, Spleef ±34.5/0.
  - Sets also cross-checks Report isles against the harness's own read (806).
  - Dressed fails "no isle sampled" (988).
  - Inert requires the two isle boxes in Bed Wars (1618) and keeps sample[1] for the queryable control.
  - The Slab check and its 1-stud control (1252, 1393) are required by the Clear mark. A missing Slab leaves the control nil, which fails the mark (fails closed).
- Rule parity:
  - WallSkin room side is EPS 0.01 in ValidateSet (268-272), R.verify (680-682) and the generator (481-483).
  - The R.verify isle rules (isleCheck) cover a-f with equal or stricter tolerances, except #1.
  - The generator works in integer cells: merge proof, odd extents, 0.01 strict overlap, Reach, and Seat.
- Polish off (live v53): Main requires ArenaDecor only under Theme.Polish.Enabled. Meta.ArenaDecor, including BlockIsle, sits inside `if Theme.Polish.Enabled then` (MetaConfig 1559-2801). ArenaHarness is Studio-only. The 268 isle Parts sit in ServerStorage, are never replicated, and nothing clones them with Polish off. No arenas change in this delta is reachable by players.
- Conventions: `--!strict` on line 1. task.* only. The new tunables are BlockIsle rows. Named constants: ISLE_AXIS_DOT, FACE_CLASSES, WHITE, and the harness ISLE_* and REACH_*. StyLua and Selene are clean per the gate.
- Not confirmed:
  - C124 has not run in play on the final code. The real-checks run passed ArenaMarks 9 before item 7 landed, and (f) and (g) were proven only on Edit clones.
  - Roblox-playtester or the Game Master should run C124. The Sets evidence must read "controls 5/5, item 7 controls 2/2 and isle controls 3/3", with no "Report isles" fail and ArenaMarks 9.
  - Dress cost (max 9.22 ms in a 4-team Bed Wars, over the 5 ms target, which the architect accepted earlier) is unchanged by this delta.

WAITING ON AIDEN:
- None. The carried studio_ui ask (the C114 Polish-off Theme flip) stands as filed.

FIX ORDER: n/a. #1 is independent; world-builder can apply it at its next touch of world/90 or make_town_art.py, then rerun --arenas and R.verify.

VERDICT: PASS