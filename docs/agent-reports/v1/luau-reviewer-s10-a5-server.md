=== REVIEW REPORT ===
Cycle: Release 2 "Wardrobe", Slice 10, spec step A5 (code review), server scope
Studio: not called (read-only mirror review; src-mirror at 154cc85e equals Studio by hash, manifest at 2026-11-13T05:56:08Z, placeVersion 459, place "VoxelWars", placeId 102398406188704)
Report path: none written (the task makes this run read-only; the report is returned through StructuredOutput)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decisions 1-23, Script Modifications, Config table 495-545, Checks, Build Order, Risk Areas)
Task: A5 review of the A4 server-side code (Theme, Config, Wear, MetaConfig, IconRects data side, KitArt, CosmeticService, MatchService) against the Slice 10 spec, plus a judgement on every deviation in stage reports A4-1, A4-3 (IconRects) and A4-4 (MetaConfig)
Scope: MEDIUM. 3 scripts read in full: Wear (718 lines), KitArt (540) and CosmeticService (568), 1826 lines in all. For Theme, Config, MetaConfig, IconRects and MatchService I read every changed hunk of `git diff 69653079 154cc85e` with its surrounding code. 16 integration points checked. Out of scope: the client controllers (AnimationPlayer, CharacterSkin, Icon3D, WardrobeStage, UIKit, WardrobeProbe, CutsceneProbe), the VoxelTest harness (WearHarness, WearHarnessMarks, KitArtHarness, WardrobeHarness, GearHarness, MetaHarness) and the tools (make_wear.py, make_atlas.py). Other review scopes cover those.
Completeness: the 3 full reads reached their last lines. GAP: the unchanged parts of Theme (2068 lines), Config (2470), MetaConfig (3409) and MatchService (1015) were not re-read; the diff proves they did not change since 69653079. IconRects was read at its head, its diff and its tail (216 lines).
Play session: none checked; no Studio MCP call made (mirror only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (remote-audit, exploit-lint, content-lint, schema-guard v3 hash ac396a5502ad4479 unchanged, selene, stylua: 0 findings)

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: CosmeticService adds the Outfit name to clearWorn's list without the switch check
Location: ServerScriptService.Server.Services.CosmeticService:56   (mirror: ServerScriptService/Server/Services/CosmeticService.luau:56)
Expected: the task's rule for publishing is that every new Slice 10 path sits behind Theme.KitArt.Enabled, and that a live server takes exactly today's branches.   Actual: WORN gains "Cosmetic_Outfit" on every server. A live server's clearWorn therefore makes a fourth `character:GetDescendants()` pass on every Dress, and the pass finds nothing (nothing live creates that name: grep of src-mirror).
Impact: no visible change for players. Each respawn or redress on a live server does one extra descendant scan, and the path departs from the "same branches" rule. The spec's own line ("WORN adds Wear.WornName") did not gate it.
Fix: luau-scripter — gate the extra name on Theme.KitArt.Enabled (Theme is already required at line 41). This keeps live at today's three passes. In Studio the list stays the same even under KitAssets._SetEnabled(false), so an outfit worn before a rollback is still cleared.
Current code:
```lua
local WORN = { HAT_NAME, "Cosmetic_Cape", "Cosmetic_Trail", Wear.WornName("Outfit") :: string }
```
Replacement code (complete block, paste as-is):
```lua
local WORN = { HAT_NAME, "Cosmetic_Cape", "Cosmetic_Trail" }
-- Slice 10: a kit class outfit can be worn only while Theme.KitArt is on (Studio until K3b), so only then does
-- clearWorn look for one; a live server keeps today's three passes.
if Theme.KitArt.Enabled then
	table.insert(WORN, Wear.WornName("Outfit") :: string)
end
```

#2 [LOW]: IconRects has no v6-only set, so the KIT_CELLS keys have nothing to fall back to when atlas-v6 fails (carry-forward from A4-3 ISSUES #1, to be done at E3)
Location: ReplicatedStorage.Shared.IconRects:65-66, :79, :207-214   (mirror: ReplicatedStorage/Shared/IconRects.luau:65)
Expected: a key whose cell exists only in v6 should fall back to its text mark or its caller's swatch when the v6 image fails, as a V4Only key does (UIKit showIcon, UIKit.luau:491).   Actual: KIT_CELLS is merged into Rects only. Once E3 fills it, UIKit's failure branch draws such a key from AtlasV3 at a cell v3 does not have.
Impact: none today. KIT_CELLS is empty and ATLAS_V6 is "", so KIT_ATLAS_ON is false everywhere. From E3, a client whose v6 atlas fails would show a blank tile on the 34 new wear and Kit title cards.
Fix: luau-scripter at E3, in the same change that sets ATLAS_V6 and fills KIT_CELLS. Expose V6Only in IconRects (data side, below) and make UIKit's failure test read it: `if rect and not (atlasFailed and (IconRects.V4Only[rectKey] or IconRects.V6Only[rectKey])) then`. That UIKit half belongs to the client scope. Do not apply this before E3; today's code is correct as it stands.
Current code:
```lua
	V4Only = if Theme.Voxel3D.Enabled then V4_ONLY else {},
```
```lua
if KIT_ATLAS_ON then
	for key, rect in KIT_CELLS do
		IconRects.Rects[key] = rect
	end
end
```
Replacement code (complete blocks, paste as-is at E3):
```lua
	V4Only = if Theme.Voxel3D.Enabled then V4_ONLY else {},
	-- Cells only atlas v6 has, while v6 is the atlas (empty otherwise). Like V4Only, UIKit drops such a key to its
	-- mark or its caller's swatch when the v6 image fails, since v3 has no pixels there.
	V6Only = if KIT_ATLAS_ON then KIT_CELLS else {},
```
```lua
for key, rect in IconRects.V6Only do
	IconRects.Rects[key] = rect
end
```

KIT SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82, which this change leaves untouched. No new purchase path; the outfits are still granted by ClassKit_Buy (Gems-only, A4).
- ProcessReceipt count: 1 at ReceiptService:82 (grep of src-mirror).
- PolicyService: not applicable. The 16 SLICE10_WEAR rows have Crates = NONE (CrateService.Pool:69-72 skips them), there is no new paid random item and no trading.
- Free text between players: none. The scope has no TextBox or text path.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed. Locker_Equip's equip() (CosmeticService:504-546) is byte-identical; in Studio its SLOT_SET gains Outfit, with the ownership and row.Slot checks unchanged. The outfit's visibility in a match is decided on the server (MatchService builds the context from LoadoutService; Wear.OutfitShows judges it).

VERIFIED CORRECT:
- Security: no new OnServerEvent or OnServerInvoke, FireServer or Net.Get in the diff (grep of the added lines). Locker_Equip keeps RateLimiter.Guard, the string type check, SLOT_SET, RateLimiter.IsId, `COS.Rows[id]` with `r.Slot == slot`, the Owned/Free check and the same-value check. Studio-only override: Wear._SetOutfitInMatch (Wear:520-527) asserts Config.IsStudio, rejects an unknown rule and resets with nil (decision 21).
- Data: StatsService is byte-identical (40407 B, no diff, SCHEMA_VERSION 3). Equipped.Outfit enters only through MetaConfig:150-153, `if Theme.KitArt.Enabled then table.insert(SLOTS, "Outfit") end`, placed before `Slots = SLOTS` (:699) and carrying the spec's comment. defaultProfile (:171) and normalize (:321-327) derive the slot and reset an unowned or wrong-slot id to "". FIELDS.Set allows "Equipped.*" (:87). Under v3 or v4 the code is the same.
- MetaConfig decision 16: SLICE10_WEAR has exactly 16 rows inside `if Theme.KitArt.Enabled` (:2066-2104), before the Rows/List build (:2106). Ids, names and rarities match spec 525-542 one for one. Every row has Crates = NONE (:1526), InIndex = false and Color = Meta.Rarities[R].Color; none is ProductOnly. Each id appears once in the file (no clash with an existing row). IndexService:43 skips InIndex false. The comment says rarities are provisional (P gate). The comment at :1923-1924 was updated.
- Theme (publish safety): the switch lines are untouched (`KIT_ART_ENABLED = IS_STUDIO` :25, `WARDROBE_ENABLED = IS_STUDIO` :28, and the Enabled rows at :710 and :801; the diff hunks are only at 770 and 1442). Theme adds Attributes Mesh/SpinAxis/SpinPivot/SpinSeconds, Parts {Shell, Collar, Spin, RowPrefix "Row", RowCount 5, GlowSuffix "_Glow"}, Joints {HingePrefix "CapeRow", Spin "HatSpin"}, OutfitInMatch "OwnClass", HingeTolerance 0.05 and Voxel3D.BackOutSlots {Cape = true}, exactly as spec 261-266 and 515-520. KitAssets.ValidateRows (:164-255) reads only named fields, and the new attribute values are non-empty strings.
- Config rows: KitCape (all 11 rows at the spec's values), KitMythic (RangeStuds 60, PauseLowEnd true, Loops Head_FlameHalo, Cape_Starfall and Cape_Void exactly as spec 511-513) and KitOutfit.PhoneCullStuds 90 match the Config table. CapeJointName and the other rigid-cape rows are unchanged. No live code iterates Config.Anim generically (grep).
- Live module load: Main requires KitArt only `if Theme.KitArt.Enabled` and inside a pcall (Main:96-106). KitArt's new module-scope work (PART_NAMES from Theme.KitArt.Parts) reads rows that exist. MatchService's new `require(KitAssets)` adds no new first-load: InventoryService loads KitAssets at Main:28, before MatchService at :32, and KitAssets has no module-scope side effects (KitAssets:27-46). Wear's new module locals read existing rows only. IconRects: KIT_ATLAS_ON is false live and also in Studio until E3, so Atlas, V4Only and Rects keep today's values; the only addition is the field AtlasV6 = "".
- KitArt.Validate: the shape rules hold in both modes. Hat (:344-351): exactly 1 Shell, at most 1 Shell_Glow, at most 1 Spin, and Spin needs a unit axis (±0.001), a Vector3 pivot and seconds > 0. Cape (:352-360, rowFaults :287-327): exactly 1 Collar, at most 1 Collar_Glow, Row1..5 all or none, each with a Vector3 KitHinge where |hinge.Y − box top| ≤ HingeTolerance and the Z gap ≤ HingeTolerance. The box is measured by boxIn (:258-268, a correct oriented-box extent) in the cape frame `handle.CFrame * CapeJointC1`, the same seat frame Wear hinges in. RowN_Glow is allowed only with RowN. Outfit: 5 slots once each (:455-462) and each glow at most once. Strangers are flagged for every family (decision 6 and spec 341). Final mode adds a non-empty KitMesh on every visible non-Handle part (:442-445).
- v1 stand-ins: world/46a_wear_standins.luau has 16 Shell, 14 Collar and 8×(Torso, ArmL, ArmR, LegL, LegR) = 70 visible parts and no rows, Spin or glows. So non-final Validate adds 0 problems and only final mode adds 70 KitMesh problems. KitArt.Init (:125-191) is unchanged, never calls Validate, returns early while KitAssets.Enabled() is false, and keeps the non-Studio KitStandIn strip (:169-183).
- Wear.Attach, cape (:340-347, hingeRows :165-186): the seat is `handle.CFrame * COS.CapeJointC1`, and the handle is placed at torso·CapeJointC0·CapeJointC1⁻¹, so seat·KitHinge = torso·CapeJointC0·KitHinge, matching C152 Hinge's wiring. motorAt (:151-159) sets C0 = Part0.CFrame:ToObjectSpace(world) and C1 = Part1.CFrame:ToObjectSpace(world), parented to the row, so the rows hold their place at an identity Transform. Part0 runs Collar→Row1→…→Row4. The motors are named HingePrefix..n ("CapeRow1".."CapeRow5"), never CapeJoint, and the single CapeJoint stays on the Handle (:347). The chain stops at the first missing Collar, row or Vector3 KitHinge, and that row and the later rows and glows are welded to the Handle (`not joined[part]`). RowN_Glow is welded to its row and the Collar and Collar_Glow to the Handle. Sway = false makes the cape fully rigid.
- Wear.Attach, hat (:327-339): spinPart (:190-208) returns the Spin part only with a non-zero Vector3 axis, a Vector3 pivot and seconds > 0. HatSpin goes from the Head to Spin at `anchor.CFrame * offset * CFrame.new(pivot)`, where offset is the AttachOffset from placement, matching spec 318. The Spin part is excluded from the head welds and the rest are welded as before.
- Wear.Attach, outfit: OutfitShows (:273-294) shows in Hub (nil or non-string Context) and Room; in Match per the override or Theme row (OwnClass requires a string ClassId equal to row.ClassId; Any; Never); an unknown Context is hidden. Each of the 8 Outfit rows has a ClassId that matches a Classes.Order id (MetaConfig:1926-2013). HidePieces (:349-356) destroys the named slots and their glows before welding and never the Handle. Wear.Remove and clearWorn destroy the model, and its motors and welds go with it. Wear has no connections, yields or per-frame work.
- Wear.Worn (:475-501): Hinges counts the CapeRow* Motor6Ds on a cape and Spin flags a HatSpin on a hat; the CapeJoint does not match the "CapeRow" prefix.
- Wear.Validate (slice10Problems :555-688): attribute names; Parts (RowCount a whole number ≥ 1); Joints non-empty and differing from CapeJointName including CapeRow1..5; OutfitInMatch a known rule; KitCape numeric with the damped frequency 1/(2·PeakSeconds) ≤ MaxHz (2.0 ≤ 3 Hz, ζ 0.59 as spec 503) and IdleSeconds ≥ 1/MaxHz; every Loops row has Seconds ≥ 1/MaxHz, PhaseStep in [0,1), DimTransparency in [0,1), ScaleMin ≤ 1 ≤ ScaleMax and part names of the Parts form; PhoneCullStuds > 0. Today's rows pass. The only caller is WardrobeHarness:262 (Studio).
- CosmeticService: Dress(p, character, teamColor?, context?) with nil = Hub. attachHead and attachCape pass the context only on their IsKitOnly branch. attachOutfit (:259-263) calls Wear.Attach only when KitAssets.IsKitOnly(id) ("Outfit_" routes to the Wearables family with Fallback = false, Theme:722-729) and has no off path. Dress calls it after the cape and only for a player (bots never get an outfit). DressBotLook, mirror, equip and Init are unchanged. The 3-argument callers (LobbyService:231, CosmeticService:543 and :559) get the Hub.
- MatchService (:394-411): the context is built only while KitAssets.Enabled() as `{ Context = "Match", ClassId = Applies and ClassOf or nil }`. Applies(match: any, p: any) returns false for bots (Participant.IsPlayer) and for harness matches without Meta, so ClassOf (match: any, player: Player) only ever sees a Player and the `:: any` cast is safe. kitOf only reads the profile and clones a table for a trial, with no yield. ApplySpawn, two lines above, already runs the same Applies and kitOf, so this adds no error path. The context is re-read on every respawn. ClassService.dressSpawned (:277-286) dresses the gear after Dress with the same ClassOf, so the gear sits over the outfit of the same class.
- Conventions: --!strict on line 1 of every file; no wait, spawn, delay or loadstring; Instance.new followed by Parent last; named constants for the context and rule strings; every tunable in Config.Anim or Theme.KitArt.
- R11 re-grep: no added line uses a recursive FindFirstChild, and no file looks up Torso or a limb recursively (grep of src-mirror).
- Not confirmed (a static read cannot show these): (1) the Luau strict type check of Wear's `above` refinement after the `break` in hingeRows (Wear:173-183), of MatchService's `wearContext` table literal passed as Wear.Options? (MatchService:397-411) and of CosmeticService's `Wear.WornName(...) :: string`. No luau-analyze is available and Script Analysis is not reachable through the MCP. Confirm with Studio Script Analysis on Wear, KitArt, CosmeticService, MatchService and MetaConfig at B1/B2; type errors do not change runtime behaviour. (2) The runtime CapeRow chain and HatSpin: Studio still holds the v1 stand-ins (world/46a is unchanged in this commit range), so C152 Hinge and Mythic on stand-ins v2 are what prove them. (3) Wear finds rows and Spin as direct children of the template (FindFirstChild), while KitArt.Validate counts descendants. A nested Row would pass Validate and hang rigid. 46 and 46a build flat Models, and C152 Hinge's "5 CapeRow motors" reading on Starfall catches the case for that cape. (4) C152 Context's "Harness Bed Wars as Knight: worn" needs a harness match with Data.Meta = true, or Applies is false and the reading is "none" (harness scope). (5) The live switch-off boot: B2's c114Kit readings prove that Meta.Slots has no Outfit and that no SLICE10_WEAR row loads.

DEVIATIONS JUDGED (A4-1 all; A4-3 IconRects only; A4-4 MetaConfig only):
- A4-1 D1 (the v1 stand-ins already carry the final part names): accepted. World/46a_wear_standins.luau confirms Shell ×16, Collar ×14 and the five outfit pieces ×8, so the stricter non-final Validate adds 0 problems.
- A4-1 D2 (the MatchService context is built only while KitAssets.Enabled()): accepted. It is stricter for publish safety and equals the spec with the switch on. KitAssets is already loaded by InventoryService (Main:28), so the first-load order is unchanged. `player :: any` is safe because Applies is false for bots.
- A4-1 D3 (more than two exact-string edits per multi_edit): accepted. Each file landed in one atomic call, its full-file djb2 equals the prepared, linted file, and mirror-gate is clean.
- A4-1 D4 (HidePieces also destroys the slot's _Glow): accepted. A glow left without its piece would float; Slice 10 passes nil.
- A4-1 D5 (an unknown Context string hides the outfit): accepted. Only server code builds contexts, and failing closed is the A3-safe side; a typo shows up in C152 Context instead of leaking an outfit into a match.
- A4-1 D6 (_SetOutfitInMatch asserts OwnClass, Any, Never or nil): accepted. It is Studio only and stops a typo from silently reading as Never.
- A4-1 D7 (extra Wear.Validate checks; the Spin path needs a non-zero axis): accepted. These are defensive checks, today's rows pass them, and KitArt keeps the unit-axis rule.
- A4-1 D8 (the stranger rule applies to outfits; the cape frame falls back to the pivot without a Handle): accepted. Spec 341 "any other part name is a problem" is listed for all three families, and a missing Handle is already its own problem.
- A4-1 D9 (Config `export type KitMythicLoop`): accepted. It is types only, with no runtime effect.
- A4-3 D3 (KIT_CELLS merged into Rects only, not V4Only): accepted. It keeps MetaHarness V4_ONLY_CELLS = 31 and the meaning of V4Only. The resulting failure gap is tracked as LOW issue #2, to be done at E3.
- A4-3 D4 (multi_edit of exact-string edits): accepted (same proof as A4-1 D3).
- A4-3 D1 and D2 (UIKit and Icon3D): not judged here; they are client scope.
- A4-4 D1 (MetaHarness not edited for Outfit): accepted. metaGrant (MetaHarness:411) only queues `Set Equipped.<slot> = ""`, which StatsService allows (FIELDS "Equipped.*" :87), and C40 (:1641) reads Equipped with a "" fallback. Neither looks up a chest row, so the Outfit slot cannot make either error. A4-5 later edited MetaHarness only to load WearHarness under a pcall.
- A4-4 D9 (multi_edit of exact-string edits): accepted (same proof).
- A4-4 D2-D8 (c114Kit fixtures, atlas reading, SLICE10_WEAR_IDS list, C133 KitOnly/Parity, C130 Templates/WearOnly): not judged here; they are harness scope.

WAITING ON AIDEN:
- None new. The v3/v4 save-format flag (decision 1, filed at A7 as the schema ask) stays open, and this code is correct under either answer.

FIX ORDER: #1 at the scripter's next touch of CosmeticService (independent); #2 at E3, together with the UIKit failure-test change and the ATLAS_V6 id.

VERDICT: PASS

---
GAME MASTER: ADVERSARIAL VERIFICATION (workflow wf_dd0414cf-b1f, 2 luau-reviewer skeptics per MEDIUM+ finding)
- No finding above LOW to verify.

DEVIATIONS JUDGED:
- A4-1 D1 (the v1 stand-ins already carry the final part names): ACCEPTED. world/46a_wear_standins.luau has Shell x16, Collar x14 and 8x Torso/ArmL/ArmR/LegL/LegR, so non-final Validate adds 0 problems.
- A4-1 D2 (MatchService builds the wear context only while KitAssets.Enabled()): ACCEPTED. Stricter for publish safety and equal to the spec with the switch on. KitAssets is already first-loaded by InventoryService (Main:28), so load order is unchanged. The player :: any cast is safe because Applies is false for bots.
- A4-1 D3 (more than two exact-string edits per multi_edit): ACCEPTED. One atomic write per file, the full-file djb2 equals the prepared linted file, and mirror-gate is clean.
- A4-1 D4 (HidePieces also destroys the slot's _Glow): ACCEPTED. A glow without its piece would float; Slice 10 passes nil.
- A4-1 D5 (an unknown Options.Context hides the outfit): ACCEPTED. Only server code builds contexts, and failing closed is the A3-safe side; a typo shows in C152 Context.
- A4-1 D6 (_SetOutfitInMatch asserts OwnClass/Any/Never/nil): ACCEPTED. Studio only; it stops a typo from silently reading as Never.
- A4-1 D7 (extra Wear.Validate checks; the Spin path needs a non-zero axis): ACCEPTED. Defensive checks that today's rows pass; KitArt keeps the unit-axis rule.
- A4-1 D8 (the stranger-name rule applies to outfits; the cape frame falls back to the pivot without a Handle): ACCEPTED. Spec 341 lists the rule for all families, and a missing Handle is already its own problem.
- A4-1 D9 (Config export type KitMythicLoop): ACCEPTED. Types only, no runtime effect.
- A4-3 D3 (KIT_CELLS merged into Rects only, not V4Only): ACCEPTED. It keeps V4_ONLY_CELLS = 31 and the meaning of V4Only. The fallback gap is tracked as LOW finding #2, to be done at E3.
- A4-3 D4 (multi_edit of exact-string edits): ACCEPTED, same proof as A4-1 D3.
- A4-3 D1/D2 (UIKit and Icon3D): not judged here, client scope.
- A4-4 D1 (MetaHarness not edited for Outfit): ACCEPTED. metaGrant (:411) only queues Set Equipped.<slot> = "" (FIELDS Equipped.* allowed) and C40 (:1641) reads with a "" fallback; neither looks up a chest row.
- A4-4 D9 (multi_edit of exact-string edits): ACCEPTED, same proof.
- A4-4 D2-D8 (c114Kit fixtures, atlas reading, SLICE10_WEAR_IDS, C133 KitOnly/Parity, C130 Templates/WearOnly): not judged here, harness scope.
