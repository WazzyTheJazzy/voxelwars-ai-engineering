=== SCRIPTER REPORT ===
Cycle: 11
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-011/luau-scripter-b-v.md
Architecture: gamemaster/architecture.md (commit 3d4bb0a, cycle 11 V patches; sections read: Script Modifications "Cycle 11 V", Scripts Detail rule 2b and "Ship finder [round 2]", PLAY-TEST WALKTHROUGH "M2 checks" and "GuideRules check")
Mode: B targeted fixes
Task: Fix round 2 of cycle 11 (M4 Treasure), scripter B's files. Apply the cycle 11 V fixes to ReplicatedStorage.Shared.GuideRules (review c11 client #1, MEDIUM) and StarterGui.ShipHud.HudController (review c11 client #2, LOW), then verify.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.GuideRules (ModuleScript, 930 -> 935 lines). In resolveTreasure, the U1 block (as built :457-467) is replaced by the V block (now :457-472). A chest in hand is now guided as Stow at every step (`if carrying then flow = FLOW_STOW elseif flow == FLOW_STOW and noChest then flow = FLOW_CHEST end`), and the Chest-to-Isle remap is unchanged. There is no new top-level local. [surgical: one plain-find replacement with a single match, done in-VM through execute_luau]
- StarterGui.ShipHud.HudController (LocalScript, 1955 -> 1964 lines). Three changes:
  - CARGO gains `StowChestStepId = "StowChest"` (:386);
  - `_cargo.hideFinder` is replaced by the V block (:489-502), so the finder also hides at StowChest with CargoCount < 1, not carrying, and MooredAt "Isle";
  - onOwnShipAttribute's CargoCount branch now calls `refreshMarker()` after `refilterAll()` (:1627).
  There is no new top-level local. [rewrite: three plain-find replacements with a single match each, applied in-VM to the whole Source in one execute_luau; the result is hash-verified]

REMOTES:
- None (no remote added, removed or changed; the HudController FireServer sites are untouched)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #1 [MEDIUM] ReplicatedStorage.Shared.GuideRules: resolveTreasure's U1 block is replaced by the architecture's Cycle 11 V block, pasted as-is. Before writing, patch.mjs checked that the block is byte-equal to the reviewer's replacement code (luau-reviewer-client.md:48-63), and that the as-built block is byte-equal to the reviewer's "Current code" (:34-44). VERIFIED:
  - The starting djb2 was 255527483, as expected.
  - After the write: djb2 709520287, 34114 bytes, 935 lines. This equals the locally built file that StyLua and Selene checked.
  - script_read :455-476 shows the new block. Line 1 is `--!strict`, and the tail :925-935 ends with `return table.freeze(GuideRules)`.
  - The M2 checks on a clone: 6 failed before the edit and 0 failed after it (see VERIFICATION).
- #2 [LOW] StarterGui.ShipHud.HudController: the CARGO field, hideFinder and the refreshMarker call, all from the architecture's V blocks, pasted as-is. Before writing, patch.mjs checked each block for byte equality with the reviewer's report (:93/:97-98, :102-108/:112-125, :129-131/:135-138). VERIFIED:
  - The starting djb2 was 216713479, as expected.
  - After the write: djb2 550033347, 69207 bytes, 1964 lines. This equals the locally built, lint-checked file.
  - script_read shows :385-388, :487-505 and :1580-1635. `refreshMarker` is declared at :1581, above onOwnShipAttribute (:1601), so it is in scope at the new call (:1627). No restructure was needed.
  - Line 1 is `--!strict`, and the tail :1954-1964 ends with `task.defer(startGuide, hud)`.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - GuideRules 935 lines; HudController 1964 lines.
  - Both final djb2 values equal the files built in scratch from the mirror (which is byte-identical to Studio at 11a) plus the architecture blocks.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - No remote was touched. The HudController diff is limited to the three hunks above (diff old/new: +1, +2/~7, +1 lines).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
  - Neither file has a purchase path. Nothing changed here.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - N/A: no server handler was changed.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A
  - Neither file writes a DataStore.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - Scan of the final Sources:
    - GuideRules: `wait(` 0, `spawn(` 0, `TODO` 0, `loadstring` 0.
    - HudController: `wait(` 1 and `spawn(` 3, all `task.` (0 bare); `TODO` 0; `loadstring` 0.
  - The new constant is a row in the frozen CARGO table. The step ids resolve through `Content.TreasureStepIndex` (StowChest is TreasureSteps row 4).
- [x] Instances proved with search_game_tree / inspect_instance
  - No instance was created. Both scripts are proven at their paths by the djb2 scan (GetFullName) and by script_read.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - 11 lines, none from these writes. They are PlayerData Memory-mode lines from an earlier play session, and `SignalBehavior is not a valid member of Workspace` from 'AssistantCommand' (another agent's execute_luau). No error or warning mentions GuideRules or HudController.
- M2 checks: the architecture's chunk, verbatim, run in Edit against an UNPARENTED CLONE of ReplicatedStorage.Shared, with the live Balance and Content inside the clone.
  - Changes to the chunk: `Shared` is `...Shared:Clone()`, destroyed after the run. Row counters and the validate() counts were added to the return string. No assertion was changed.
  - POST-EDIT: `fightRows=21 treasureRows=28 R.validate=0 T.validate=0 | 0 failed`. This covers the fight rows, the 28 treasure rows (20 U3 + 8 V), the treasure loop, coach, cannonSide, CannonMath (range, aimAt, muzzleCFrame), the cannon stand point, the inboard route and both validate() calls.
  - PRE-EDIT proof (same chunk, a clone of the as-built Source, before the write): `6 failed treasure 21: World:HelmPedestal ~= World:HoldHatch; treasure 22: World:HelmPedestal ~= Button:ActionButton; treasure 23: World:LadderPort ~= World:IsleLanding; treasure 24: World:LadderPort ~= Button:ActionButton; treasure 26: World:HelmPedestal ~= World:HoldHatch; treasure 27: World:HelmPedestal ~= World:HoldHatch`. These are exactly V rows 1-4, 6 and 7, as the reviewer predicted. V rows 5 and 8 and every other row passed before the edit too.
- M1 GuideRules check: the architecture's chunk, verbatim, on a fresh unparented clone of Shared. Result: `cases=32 | GuideRules.validate()=0 {} GuideTrailRules.validate()=0 {} | 0 failed`.
- loadstring compile checks (compile only, never run). Method: N `local _xN = nil` lines inserted after line 1 of the live Source, then loadstring on the result.
  - GuideRules: +0 ok, +110 ok, +111 fails (`:813: Out of local registers when trying to allocate edgeTrackY: exceeded limit 200`). The peak stays 90.
  - HudController: +0 ok, +34 ok, +35 fails (`:1928: Out of local registers when trying to allocate button: exceeded limit 200`). The peak stays 166.
- script_grep on the live place:
  - `refreshMarker%(%) %-%- %[review c11 #2%]` finds exactly 1 hit (HudController).
  - `StowChestStepId` finds 2 hits (the declaration and its use in hideFinder).
  - A plain-find count on the Source agrees: 1 and 2.
- StyLua and Selene ran on both final Sources: the scratch files new/GuideRules.luau and new/HudController.client.luau, whose djb2 and byte counts equal Studio's.
  - Binaries: T-Interactive/pipeline/vendor. They are the lint.mjs resolveBin fallback, because $STYLUA_BIN and $SELENE_BIN are unset and ~/.local/bin has neither.
  - `stylua 2.5.2 --config-path stylua.toml --check`: exit 0, no diff, on both new files and on the old ones.
  - `selene 0.29.0` (selene.toml std roblox): 0 errors, 0 warnings, 0 parse errors, on both new files and on the old ones.
  - The configs are copies of gamemaster/stylua.toml and gamemaster/selene.toml. The scratch folder is outside the repo, and gamemaster/src-mirror was not touched (git status clean).
- Byte-identical, djb2 before and after:
  - GuideView 181630877 -> 181630877
  - ShipwrightController 1523520435 -> 1523520435
  - GuideTrail 2405616272 -> 2405616272
  - GuideTrailRules 590110417 -> 590110417
- FINAL djb2: GuideRules 709520287 (34114 bytes, 935 lines); HudController 550033347 (69207 bytes, 1964 lines).
- Note: at first I used the shared scratch folder `scratchpad/c11v/`, and found another agent (scripter A: CourseService, TreasureSpawner) already working there.
  - Before I noticed, I had copied the pre-edit GuideRules.luau and HudController.client.luau into its `old/`, and stylua.toml/selene.toml into it. The toml copies are byte-identical to what was there, checked with cmp.
  - All my work then moved to `scratchpad/c11v-b/`. I deleted nothing in `c11v/`.

ISSUES:
- None

WAITING ON AIDEN:
- None

TOTAL: 2 scripts, 2899 lines
READY FOR REVIEW
