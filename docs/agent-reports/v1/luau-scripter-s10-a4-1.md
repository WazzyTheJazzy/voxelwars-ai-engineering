=== SCRIPTER REPORT ===
Cycle: Release 2 "Wardrobe", Slice 10, spec step A4 part 1 of 5 (Edit mode only)
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-a4-1.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (amends architecture-kit.md 8a, architecture-wardrobe.md 2a, reports/v1/game-master-class-kits-amendments.md A3)
Mode: E cross-cutting (A4 steps 1-5: Theme, Config, KitArt, Wear, CosmeticService, MatchService)
Task: Theme and Config rows, the stricter KitArt.Validate, Wear's outfit/cape-hinge/hat-spin support, CosmeticService's outfit and context, MatchService's match context

Run start: list_roblox_studios returned the same id (bdf0a278-..., "VoxelWars (placeId: 102398406188704)"), get_studio_state Edit only. Every target's Studio Source equalled the mirror by size and djb2 before any write (Theme 74025/1713140608, Config 77400/919466868, KitArt 12328/3348732861, Wear 12272/2254300709, CosmeticService 16943/2494150656, MatchService 29521/2822707152). Each new file was prepared offline from the mirror copy, passed StyLua --check (voxelwars stylua.toml) and Selene (std roblox, 0 errors 0 warnings), and its djb2 was computed before the write; every Studio read-back equals that value.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Theme (ModuleScript, 2046 -> 2068 lines; 74025 B / djb2 1713140608 -> 75422 B / djb2 4294732898) — KitArt.Attributes adds Mesh "KitMesh", SpinAxis "KitSpinAxis", SpinPivot "KitSpinPivot", SpinSeconds "KitSpinSeconds"; new KitArt.Parts { Shell, Collar, Spin, RowPrefix "Row", RowCount 5, GlowSuffix "_Glow" }, KitArt.Joints { HingePrefix "CapeRow", Spin "HatSpin" }, KitArt.OutfitInMatch "OwnClass", KitArt.HingeTolerance 0.05; Voxel3D.BackOutSlots = { Cape = true }. Switch lines untouched (KIT_ART_ENABLED / WARDROBE_ENABLED = IS_STUDIO and the KitArt Enabled row still appear once each, as world/48 E2 counts by text). Deep freeze untouched; no override writes Theme [surgical, one multi_edit of 2 edits]
- ReplicatedStorage.Shared.Config (ModuleScript, 2414 -> 2470 lines; 77400 B / djb2 919466868 -> 79694 B / djb2 3336447993) — Anim.KitCape (HemRestDeg 0, HemWalkDeg 20, HemRunDeg 60, Exponent 1.6, PeakSeconds 0.25, Overshoot 0.1, MaxHz 3, RangeStuds 120, LowEndRate 0.5, IdleDeg 3, IdleSeconds 3), Anim.KitMythic (RangeStuds 60, PauseLowEnd true, Loops Head_FlameHalo / Cape_Starfall / Cape_Void exactly as the spec's Config table), Anim.KitOutfit (PhoneCullStuds 90); new export type KitMythicLoop types the Loops table. CapeJointName, CapeBaseDeg, CapeSwingDeg, CapeRefSpeed, CapeSmoothing unchanged [surgical, one multi_edit of 2 edits]
- ServerScriptService.Server.Services.KitArt (ModuleScript, 370 -> 540 lines; 12328 B / djb2 3348732861 -> 18385 B / djb2 799815528) — GLOW_SUFFIX = Theme.KitArt.Parts.GlowSuffix; shape rules in both modes (hat: exactly 1 Shell, at most 1 Shell_Glow, at most 1 Spin with a unit KitSpinAxis, a Vector3 KitSpinPivot and KitSpinSeconds > 0; cape: exactly 1 Collar, at most 1 Collar_Glow, Row1..Row5 all or none, each with a Vector3 KitHinge within Theme.KitArt.HingeTolerance of its row's top face and inside its Z extent grown by the tolerance, measured in the cape frame Handle * CapeJointC1, RowN_Glow only with RowN; outfit: the five slots once each as today plus each <Slot>_Glow at most once; any other part name is a problem); final mode adds "every visible part has a non-empty string KitMesh". Init, Armor, Debug, commonFaults and the existing checks unchanged [surgical, one multi_edit of 6 edits]
- ReplicatedStorage.Shared.Wear (ModuleScript, 372 -> 718 lines; 12272 B / djb2 2254300709 -> 24890 B / djb2 194694614) — Options { Context, ClassId, SkipSlots, HidePieces, Sway }; WornInfo gains Hinges (Cape) and Spin (Head); Wear.OutfitShows(id, opts) (Outfit row only; Hub (nil) and Room true; Match per the override or Theme.KitArt.OutfitInMatch: OwnClass = opts.ClassId == row.ClassId, Any, Never); Wear._SetOutfitInMatch(rule?) (assert Config.IsStudio; nil = the Theme row); Attach: an outfit OutfitShows hides returns nil before any clone, HidePieces destroys the named slots (and their glows); a cape with Sway ~= false keeps Collar and Collar_Glow welded to the Handle and hangs Row1..Row5 on Motor6Ds CapeRow1..5 (Part0 the row above, Row1 from the Collar; C0 = Part0.CFrame:ToObjectSpace(hinge), C1 = Row.CFrame:ToObjectSpace(hinge), hinge = Handle.CFrame * CapeJointC1 * CFrame.new(KitHinge); parented to the row; RowN_Glow welded to its row); the first missing row or KitHinge ends the chain and it and later rows are welded to the Handle; never named CapeJoint (the one CapeJoint stays on the Handle); a hat whose Spin part carries the three spin attributes (and Sway ~= false) gets Motor6D HatSpin, Part0 Head, Part1 Spin, C0/C1 from head * AttachOffset * KitSpinPivot, the rest welded to the head as today; Worn counts CapeRow* motors and HatSpin; Validate adds the Slice 10 attribute names, Parts and Joints rows (non-empty, none equal to Config.Anim.CapeJointName, CapeRow1..5 included), OutfitInMatch is a known rule, KitCape typed with the spring's damped frequency 1/(2*PeakSeconds) <= MaxHz and IdleSeconds >= 1/MaxHz, KitMythic typed with every Loops row's Seconds >= 1/MaxHz, 0 <= PhaseStep < 1, 0 <= DimTransparency < 1, ScaleMin <= 1 <= ScaleMax (nil = 1) and part names of the Theme.KitArt.Parts form, KitOutfit.PhoneCullStuds > 0. No yield; the only asserts are the Studio-only override's [rewrite, one execute_luau Source write guarded by bytes, djb2 and 40-line block hashes]
- ServerScriptService.Server.Services.CosmeticService (ModuleScript, 545 -> 568 lines; 16943 B / djb2 2494150656 -> 18172 B / djb2 1045301330) — WORN adds Wear.WornName("Outfit"); Dress(p, character, teamColor?, context?: Wear.Options?) with nil = Hub; attachHead and attachCape take and pass the context to Wear.Attach (kit-only branch only); new attachOutfit(character, id, context) = Wear.Attach(character, "Outfit", id, context) only when KitAssets.IsKitOnly(id), no voxel or plain-part path; Dress calls it after the cape when row(equipped.Outfit) (absent Equipped.Outfit gives row(nil) = nil); DressBotLook, equip, mirror, the remote handler and SLOT_SET unchanged [surgical, one multi_edit of 10 edits]
- ServerScriptService.Server.Services.MatchService (ModuleScript, 1001 -> 1015 lines; 29521 B / djb2 2822707152 -> 30187 B / djb2 2943401180) — requires Shared.KitAssets; WEAR_CONTEXT_MATCH = "Match"; Match.SpawnPlayer passes Dress a fourth argument { Context = "Match", ClassId = if LoadoutService.Applies(self, player) then LoadoutService.ClassOf(self, player :: any) else nil } while KitAssets.Enabled(), else nil (see DEVIATIONS 2). Real signatures checked: Applies(match: any, p: any): boolean (IsPlayer, Classes.Modes[mode], harness only with Data.Meta); ClassOf(match: any, player: Player): string (kitOf: pure profile reads, the same ApplySpawn makes two lines above) [surgical, one multi_edit of 3 edits]

REMOTES:
- None (no remote added, removed or changed; Locker_Equip's handler is byte-identical)

INTERFACE CONTRACT:
- Attributes (read, never written by this code): KitMesh (string, every Slice 10 template part), KitSpinAxis (Vector3), KitSpinPivot (Vector3), KitSpinSeconds (number) on a hat's Spin part, KitHinge (Vector3) on RowN; written by the filing chunks (world/46, 46a v2), read by KitArt.Validate and Wear.Attach (AnimationPlayer reads them in a later stage)
- Instances made at attach time: Motor6D CapeRow1..CapeRow5 (Part0 Collar/Row(n-1), Part1 RowN, parented to RowN), Motor6D HatSpin (Part0 Head, Part1 Spin, parented to Spin), WeldConstraints as before
- Config keys: Config.Anim.KitCape.{HemRestDeg 0, HemWalkDeg 20, HemRunDeg 60, Exponent 1.6, PeakSeconds 0.25, Overshoot 0.1, MaxHz 3, RangeStuds 120, LowEndRate 0.5, IdleDeg 3, IdleSeconds 3}; Config.Anim.KitMythic.{RangeStuds 60, PauseLowEnd true, Loops.Head_FlameHalo { Parts {"Shell_Glow"}, Seconds 1.6, DimTransparency 0.3, PhaseStep 0, ScaleMin 0.92, ScaleMax 1.08 }, Loops.Cape_Starfall { Parts Row1_Glow..Row5_Glow, Seconds 1.2, DimTransparency 0.5, PhaseStep 0.2 }, Loops.Cape_Void { Parts Row2_Glow..Row5_Glow, Seconds 2.4, DimTransparency 0.5, PhaseStep 0 }}; Config.Anim.KitOutfit.PhoneCullStuds 90; Theme.KitArt.Attributes.{Mesh, SpinAxis, SpinPivot, SpinSeconds}; Theme.KitArt.Parts; Theme.KitArt.Joints; Theme.KitArt.OutfitInMatch "OwnClass"; Theme.KitArt.HingeTolerance 0.05; Theme.Voxel3D.BackOutSlots { Cape = true }
- Wear API: Options type; OutfitShows(id, opts?): boolean; Attach(character, slot, id, opts?): Model?; Worn().<slot>.Hinges / .Spin; _SetOutfitInMatch(rule?) Studio only
- CosmeticService API: Dress(p, character, teamColor?, context?: Wear.Options?), nil = Hub; existing 3-argument callers (LobbyService, harnesses, the Locker re-dress) keep the hub context
- Authority: the server decides every outfit, position and joint; the client sends nothing new. The outfit-in-match decision is the server's (MatchService builds the context from LoadoutService; Wear.OutfitShows judges it)

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (StatsService untouched: 40407 B, djb2 1721791440 after every write; no saved shape changes in this step, Outfit is not yet in Meta.Slots)

FIXES APPLIED:
- N/A

KITASSETS.VALIDATEROWS: accepts the new keys, no change made. It reads only named fields (AssetsFolder, FallbackFolder, SourceFolder, ArmorSource, HandleName, HandleSize, Enabled, Seats, WearSlots, Attributes, Families) and never rejects an unknown top-level key, so Parts, Joints, OutfitInMatch and HingeTolerance pass; its Attributes loop requires every value to be a non-empty string, which KitMesh, KitSpinAxis, KitSpinPivot and KitSpinSeconds are.

V1 STAND-INS AGAINST THE STRICTER VALIDATE (Studio, Edit):
- ServerStorage.KitArt.Wearables holds 38 templates and 108 BaseParts (38 Handles + 70 visible parts). Their part names are already the final ones: every hat is Handle + Shell, every cape Handle + Collar, every outfit Handle + Torso, ArmL, ArmR, LegL, LegR; no Row, Spin or glow parts, no KitMesh attribute.
- An inline replica of the new shape rules over the live tree (it requires no module) gives 0 shape problems and 70 visible parts without KitMesh. So Validate(source, false) (C130 Templates) still finds 0 problems on v1; Validate(source, true) finds today's final failures (38 stand-ins, every visible part not a textured MeshPart) plus 70 "KitMesh is not a mesh name". No degraded state in non-final mode.
- C130 Templates' control (a Head_Beanie clone, its Handle destroyed, a Weld added) still flags at least 2 problems through unchanged code: "Weld is a Weld" (JointInstance) and "PrimaryPart is not its Handle"; the new shape rules add none to it (one Shell).
- KitArt.Init: unchanged; it never calls Validate. In a Studio play session it still copies ServerStorage.KitArt.Wearables (38 stand-ins kept in Studio) to ReplicatedStorage.Assets.Wearables and reports families.Wearables = 108. The only new module-scope work is building the per-slot part-name sets from Theme.KitArt.Parts, which exists, so requiring KitArt cannot error at Init. On a live server Main never requires KitArt (Theme.KitArt.Enabled is false), so nothing changes there.
- Wear on v1 stand-ins: hats have no Spin part, so every part is welded to the head as before; capes have no Row1, so the hinge chain stops at once and every part is welded to the Handle as before. Worn reports Hinges 0 and Spin false (new fields; both sides of C133 Parity run the same Wear).

LIVE (SWITCH OFF) BEHAVIOUR:
- Theme and Config gain data rows only. Wear's new code is reachable only through Attach, which needs Wear.Template (nil unless KitAssets.Enabled()); CosmeticService reaches Wear.Attach only through IsKitOnly (false when the switch is off), and attachOutfit is gated the same way; MatchService builds no context while KitAssets.Enabled() is false. Wear and KitArt read only rows that now exist at module scope. The one unconditional change is clearWorn's extra name "Cosmetic_Outfit": one more GetDescendants pass that finds nothing on a live server (nothing there creates that name).
- Publish-safety: every intermediate saved state was consistent, because the writes ran in dependency order (Theme, Config, then KitArt, Wear, CosmeticService, MatchService) and each file landed in one atomic call.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (Studio bytes and djb2 equal the locally prepared files for all six; last 20 lines read for each)
- [x] Remote cross-reference: no remote added or changed (R1 unaffected)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService untouched: 3331 B / djb2 2982299489, equal to the mirror)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): Locker_Equip's equip() is byte-identical; no new handler
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore code touched; StatsService 40407 B / djb2 1721791440)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2): every tunable is a Config.Anim or Theme.KitArt row; the literals left are enum strings (Hub/Match/Room, OwnClass/Any/Never as named constants), 0/1 bounds and the half-period 2 in the spring check; added lines grep clean of wait(, spawn(, delay(, loadstring, TODO, FIXME
- [x] Instances proved with search_game_tree / inspect_instance: no instance created; ServerStorage.KitArt.Wearables re-read (38 templates, 108 parts) by execute_luau
- [x] get_console_output clean (or: <n> lines, listed under ISSUES): no error or warning from these writes (Edit mode runs no script); the log holds 5 older lines from an earlier play session (harness ready lines, "Server ready with 6 modes", two "[KitAssets] no Wearables template Head_Beanie" warnings), none caused here
- [x] StyLua --check and Selene (std roblox) clean on all six files before writing
- [x] Untouchables unchanged after all writes: StatsService 40407/1721791440, ReceiptService 3331/2982299489, ClassKitService 9177/2058063052, StoreService 6501/1796087618, ReplicatedStorage.Shared.ClassKits 4540/1569207499, KitAssets 9768/4118523330, LoadoutService 5873/3109911495 (each equals the mirror manifest)
- [ ] Luau strict type check of the new code
  No luau-analyze in this environment and Script Analysis is not reachable through the MCP; the code was written to the strict rules (annotated tables, casts at the two any boundaries) but no type checker ran. luau-reviewer or Studio Script Analysis should confirm, in particular the refinement of `above`/`row` after the early `break` in Wear's hingeRows
- [ ] Runtime behaviour of the hinge, spin and outfit paths
  Edit mode only by this run's rules; no template has Row, Spin or outfit wear yet (stand-ins v2 arrive later), so these paths are proven by C152 and C133 in phase (b)

DEVIATIONS:
- 1. The task called the v1 stand-ins' part names "older"; in Studio they already use the final names (Shell, Collar, Torso/ArmL/ArmR/LegL/LegR). The stricter non-final Validate therefore reports 0 problems on them, not a degraded state; only final mode gains 70 KitMesh problems.
- 2. MatchService builds the wear context only while KitAssets.Enabled() (one new require of Shared.KitAssets, which requires only Theme; no cycle), so the extra LoadoutService.Applies/ClassOf reads never run on a live server. With the switch on it is exactly the spec's table. ClassOf is called with `player :: any` because SpawnPlayer's player is Participant (Player | Bot) and ClassOf takes Player; Applies is false for bots, so ClassOf only ever sees a Player.
- 3. Four files took more than two exact-string edits in one multi_edit (KitArt 6, CosmeticService 10, MatchService 3, plus Theme and Config 2 each) instead of a whole-Source rewrite: each call is atomic (one write per file), and the full-file djb2 after it equals the prepared, linted file, which proves no edit landed wrong. Wear was rewritten whole by one execute_luau that refused to write unless bytes, djb2 and every 40-line block hash matched.
- 4. Wear's HidePieces also destroys a hidden slot's <Slot>_Glow (a glow without its piece would float); the spec says "destroys the named parts". Slice 10 passes nil, so nothing runs it yet.
- 5. Wear.OutfitShows treats an unknown Options.Context string as hidden (fail closed); the spec names only Hub (nil), Match and Room.
- 6. Wear._SetOutfitInMatch also asserts that a non-nil rule is OwnClass, Any or Never (Studio only), so a typo in a control cannot silently read as Never.
- 7. Wear.Validate also checks the five Slice 10 attribute names and Config.Anim.KitOutfit.PhoneCullStuds > 0, beyond the spec's list. Wear's Spin path needs a non-zero axis (unit is KitArt.Validate's rule) and goes rigid otherwise.
- 8. KitArt applies "any other part name is a problem" to outfits too (allowed: the five slots and their glows, each glow at most once), as decision 6's table lists; the cape hinge-face frame falls back to the model pivot when the Handle is missing (already its own problem).
- 9. Config adds `export type KitMythicLoop` and types Loops as { [string]: KitMythicLoop } so readers can index it by Cosmetics id under --!strict.

BLOCKERS:
- None

ISSUES:
- None

WAITING ON AIDEN:
- None (this step adds no ask; the spec's asks are filed by the Game Master at A7)

Prepared copies of the six new files (byte-identical to Studio): C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work\ (same relative paths as src-mirror). The mirror at T-Interactive/games/voxelwars/src-mirror/ is now stale for these six files until the Game Master dumps it again.

TOTAL: 6 scripts, 7379 lines
READY FOR REVIEW
