=== SCRIPTER REPORT ===
Cycle: Release 2 "Wardrobe", Slice 10, spec step A4 part 4 of 5 (Edit mode only)
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-a4-4.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decisions 1, 15, 16, 17, 22; Script Modifications MetaConfig and Harness; Content rows; Checks c114Kit and Existing checks that change; Config table; Existing System Interactions; Risk Areas), amending architecture-kit.md 8a, architecture-wardrobe.md 2a and reports/v1/game-master-class-kits-amendments.md A3
Mode: E cross-cutting (A4 step 12 and the existing-harness part of step 13; each file with Mode D discipline)
Task: make the harness Outfit-safe, add the gated Outfit slot and the 16 SLICE10_WEAR rows to MetaConfig, then extend C133 Parity/KitOnly, C130 Templates/WearOnly, c114Kit, C125 Cards and the CutsceneProbe atlas evidence

Run start: list_roblox_studios returned the same id (bdf0a278-..., "VoxelWars (placeId: 102398406188704)"), and get_studio_state showed Edit only. Every target's Studio Source equalled the mirror by size and djb2 before any write: MetaHarness 134744/1393927827, MetaConfig 113696/1910526095, WardrobeHarness 46375/34391982, KitArtHarness 47098/3195068781, GearHarness 51583/2709154679, CutsceneProbe 83104/1053142382. The A4-1..A4-3 outputs read back at the values those stages reported. I prepared each new file offline from the mirror copy and checked it with `stylua --check` (stylua 2.5.2, voxelwars stylua.toml) and Selene (0.29.0, std roblox): 0 errors, 0 warnings, 0 parse errors; the six base files are also clean. I computed each file's djb2 before writing, and every Studio read-back equals it. I listed the studio id again just before the first write, and it had not changed.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 3365 -> 3409 lines; 113696 B / djb2 1910526095 -> 115960 B / djb2 1325207721). Changes:
  - Right after SLOTS: `if Theme.KitArt.Enabled then table.insert(SLOTS, "Outfit") end`, with the spec's comment "Studio until K3b; Equipped.Outfit derived by normalize; v3 recommended, Aiden's schema flag (Slice 10 decision 1)". Theme is already required at the top of the file.
  - The class-outfit comment no longer says "Outfit is not in Meta.Slots yet". It now says Outfit is in Meta.Slots only while Theme.KitArt is on, so a live server wears none.
  - Before the Rows/List build (`for _, row in COSMETICS do`), the Theme.Cutscene.Enabled precedent: `if Theme.KitArt.Enabled then` builds a local SLICE10_WEAR list of 16 rows (the spec's ids, names and rarities) and appends `{ Id, Slot, Name, Rarity, Crates = NONE, InIndex = false, Color = Meta.Rarities[Rarity].Color }` for each. No row is ProductOnly. Its comment says "rarities provisional (P gate)".
  - The ids match the key map (architecture-kit.md:326-329), and the names and rarities match w0-spec.md section 6. All 16 have a stand-in template in ServerStorage.KitArt.Wearables (38 templates; read by execute_luau, nothing required). [surgical, one multi_edit of 3 edits]
- ServerStorage.VoxelTest.WardrobeHarness (ModuleScript, 1404 -> 1454 lines; 46375 B / djb2 34391982 -> 48365 B / djb2 2906087145). Changes:
  - PARITY_SLOTS adds "Outfit", so the town character is dressed in the outfit the clone was read under. Its comment moved to its own line to stay within 100 columns.
  - New PARITY_WORN = { "Head", "Cape", "Outfit" }: the Wear.Worn slots Parity compares (was the inline { "Head", "Cape" }).
  - New motionFaults(server, client, slot, fails) compares Wear.Worn's Hinges (a cape's CapeRow motors) and Spin (a hat's HatSpin) exactly. It runs in the real comparison only. The control (the client's scratch cape with a lower joint) is still judged by wornFaults alone, so the control is unchanged.
  - KitOnly: new rowsTried(e) counts the client reading's real.worn ids by their Cosmetics slot. The mark now passes only when the client tried at least one Head, one Cape and one Outfit row (KIT_ONLY_SLOTS), and its evidence starts with "rows tried Head n, Cape n, Outfit n". The control (a renamed Head_Beanie) is unchanged.
  - Header lines for KitOnly and Parity updated.
  - Still 13 marks. [surgical, one multi_edit of 9 edits]
- ServerStorage.VoxelTest.KitArtHarness (ModuleScript, 1417 -> 1513 lines; 47098 B / djb2 3195068781 -> 50837 B / djb2 1842486776). Changes:
  - Templates: `KitArt.Validate(source, false)` first gives the stand-in count. The mark then runs `KitArt.Validate(source, final)` with `final = (count == 0)`, so final mode starts once no stand-in is left. The control (a Head_Beanie clone with a Weld and no Handle) runs in the same mode, and its evidence says "(final)" when it applies. With today's 38 stand-ins this is exactly today's non-final run.
  - WearOnly: wornFault on the player's `Theme.Wardrobe.Wear.OutfitName` ("Cosmetic_Outfit") against `equipped.Outfit`, the same rule as hat and cape: a Model with KitKey == id when an outfit is equipped. The evidence starts with "outfit <id | none>".
  - c114Kit gains four readings, each added to fails when it reads the switch-on way:
    - `table.find(META.Slots, "Outfit")` is nil (outfitSlot).
    - 0 of the 16 SLICE10_WEAR ids are in META.Cosmetics.Rows (slice10Rows).
    - IconRects.Atlas ~= IconRects.AtlasV6 when AtlasV6 is set (atlas: "unset" | "not v6" | "v6").
    - outfitSchema(): through StatsService._Test.Migrate, a v3 record with an owned Equipped.Outfit (Outfit_Knight_SquiresGambeson), and one with an unowned Outfit_Brawler_ScrappersGi, both come back at SchemaVersion 3 with the key exactly as written. The reading is pcall-wrapped, so an error becomes a fail entry.
    - The return gains outfitSlot, slice10Rows, atlas and schema { version, owned, unowned, untouched }.
  - The switch-on run is the readings' control: Outfit is in Slots, 16 of 16 ids are present, the atlas reads "v6" after E3, and the unowned fixture is reset to "".
  - New requires and constants: Shared.IconRects (it requires only Theme; no cycle), OUTFIT_NAME, SLICE10_WEAR_IDS, OUTFIT_SLOT, OUTFIT_OWNED, OUTFIT_UNOWNED, and OUTFIT_SCHEMA = 3 (decision 1).
  - Header lines for WearOnly and Templates updated. [surgical, one multi_edit of 15 edits]
- ServerStorage.VoxelTest.GearHarness (ModuleScript, 1523 -> 1527 lines; 51583 B / djb2 2709154679 -> 51802 B / djb2 784779635). Change: C125 Cards' `wantAtlas = if IconRects.AtlasV6 ~= "" and IconRects.Atlas == IconRects.AtlasV6 then IconRects.AtlasV6 elseif IconRects.AtlasV5 ~= "" then IconRects.AtlasV5 else IconRects.AtlasV4`, with a one-line comment (v6 keeps v5's Class_ cells). The low-end card reading uses the same wantAtlas. The c114Gear rule ("atlas v5 in use") stays byte-identical. [surgical, one multi_edit of 1 edit]
- StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe (ModuleScript, 2525 -> 2530 lines; 83104 B / djb2 1053142382 -> 83143 B / djb2 29578712). Change: the C125 atlas evidence adds `v6 = IconRects.AtlasV6`. StyLua splits the table over several lines because it no longer fits in 100 columns. [surgical, one multi_edit of 1 edit]
- ServerStorage.VoxelTest.MetaHarness: NOT modified (134744 B / djb2 1393927827, byte-identical). It is already Outfit-safe (see OUTFIT SLOT READERS and DEVIATIONS 1).

OUTFIT SLOT READERS (the Meta.Slots loops, read in Studio's source before MetaConfig gained the slot; locations found by string):
- MetaHarness metaGrant (`for _, slot in META.Slots do` under clearEquipped, mirror :409). It only queues `{ Op = "Set", Path = "Equipped." .. slot, Value = "" }`. StatsService allows any `Equipped.*` Set path (FIELDS.Set), so `Equipped.Outfit = ""` is a valid op. It looks up no chest row, so nothing can error. Clearing the outfit along with every other cosmetic slot matches the comment's intent ("empties every cosmetic slot"). No edit.
- MetaHarness C40 (mirror :1639). It records `worn[slot]` from `startProfile.Equipped[slot]` with a "" fallback and restores each slot with a Set op at the end. For Outfit it reads "" or an owned id and puts it back. No row lookup and no error. The migrate reading (v2 to v3, Head_Crown, Skin "") is unaffected: normalize adds Outfit "" and C40 does not read it. The unowned-Head pick takes the first unowned Head row in List order; the 10 new Head rows come after the 6 old ones, and any unowned row is refused the same way. INDEX_ALL_TOTAL stays 44: 36 rows with InIndex ~= false plus 8 classes, counted offline in both the base and the new Source. The 16 new rows are all InIndex = false and none is Free, so C40's free-row rule is unaffected. GearHarness's own index total (also 44) is unaffected for the same reason. No edit.
- KitHarness forget (mirror :2156). It sets Equipped.<slot> = "" when the slot holds a Kit id it forgets. With Outfit in Slots it now also takes a forgotten Kit outfit off Equipped.Outfit, which is correct. No edit.
- WardrobeHarness t133Begin (mirror :1145). It snapshots `profile.Equipped[slot] or ""` for every slot, and t133End restores every snapshotted slot with Set ops, Outfit included. No edit. Its chest-row grant (firstChestRow over GRANT_SLOTS) already skips a slot with no chest row.
- WardrobeProbe cosSnapshot (mirror :731). It reads Cos_<slot>, and CosmeticService.mirror writes Cos_Outfit for every Meta.Slots slot, so Parity's `equipped` now carries Outfit (PARITY_SLOTS uses it). No edit.
- Wardrobe (mirror :1329). It listens to Cos_Outfit and calls WardrobeStage.Apply("Outfit", wornId), whose wearSlot handles Outfit through Wear.WornName (A4-3). No edit.
- WardrobeRules.Wearable (mirror :205). It returns true for Outfit while the switch is on, which is the intended change (an owned outfit card gets Wear). No edit. Its header line 11 still says "Outfit is try-on only in 2a" (ISSUES #3).
- StatsService needs no change and is byte-identical (40407 B / djb2 1721791440 after every write, decision 1). defaultProfile and normalize iterate Meta.Slots, so a Studio record gains Equipped.Outfit = "" or keeps an owned outfit. SCHEMA_VERSION stays 3. The one live behaviour is unchanged, because the slot exists only while Theme.KitArt is on.

REMOTES:
- None (no remote added, removed or changed; none of these files fires or handles one beyond the existing harness command path)

INTERFACE CONTRACT:
- Attributes: none new. The readings use ServerStorage.VoxelTest's WardrobeMarks and KitArtMarks as before, the worn Model's KitKey (Theme.KitArt.Attributes.Key) and the player's Cos_Outfit (CosmeticService.mirror).
- Config keys and rows:
  - Meta.Slots gains "Outfit" only while Theme.KitArt.Enabled.
  - Meta.Cosmetics.Rows and List gain 16 rows only while Theme.KitArt.Enabled. Hats: Head_AcornCap Common, Head_StrawSunHat Common, Head_Nightcap Uncommon, Head_BoleteCap Uncommon, Head_TrapperHat Rare, Head_CaptainsTricorn Rare, Head_StargazerHat Epic, Head_AntlerCrown Epic, Head_EmberLanternCrown Legendary, Head_PrismHalo Mythic. Capes: Cape_PlaidCloak Uncommon, Cape_Thunder Legendary, Cape_Void Mythic, Cape_Patchwork Common, Cape_Banner Rare, Cape_Frost Epic.
  - Each new row has Crates = NONE, InIndex = false, Color = Meta.Rarities[Rarity].Color, and no ProductOnly, Source or Free field.
  - Nothing reads a new Theme or Config row.
- Harness readings (for the next stages and phase (b)):
  - C133 Parity's client reading must carry Outfit, Hinges and Spin (ISSUES #1).
  - C133 KitOnly's client reading must try at least one Outfit row (ISSUES #2).
  - c114Kit's return gains outfitSlot (boolean), slice10Rows (number), atlas ("unset" | "not v6" | "v6") and schema ({ version, owned, unowned, untouched }).
  - CutsceneProbe's C125 atlas evidence gains v6.
- Authority: unchanged. The server owns every equip and every saved slot (CosmeticService.equip's SLOT_SET comes from Meta.Slots, so Locker_Equip accepts "Outfit" only while the switch is on, with its ownership and row-slot checks unchanged). The harness changes are Studio-only readings.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved-data module touched; StatsService 40407 B / djb2 1721791440 unchanged. The saved shape in Studio gains Equipped.Outfit through MetaConfig, which schema-guard does not read; decision 1 and the c114Kit schema reading cover it.)

FIXES APPLIED:
- N/A

LIVE (SWITCH OFF) BEHAVIOUR:
- MetaConfig: both new blocks sit under `if Theme.KitArt.Enabled`, which is false on a live server and client (KIT_ART_ENABLED = IS_STUDIO, untouched). A live boot builds the same SLOTS and the same COSMETICS as today. The other differences are comments. No SLICE10_WEAR table is built live.
- WardrobeHarness, KitArtHarness and GearHarness live under ServerStorage.VoxelTest. They load only in Studio: MetaHarness loads them, and KitArtHarness.Init asserts IsStudio. CutsceneProbe is required only under Config.IsStudio (MetaUI). Nothing on a live server or client reaches them.
- Publish safety:
  - MetaHarness was confirmed Outfit-safe before MetaConfig was written.
  - Each file landed in one atomic multi_edit, in the task's order.
  - Every saved intermediate state is consistent, because each harness write reads only rows that already existed: Wear.Worn's Hinges/Spin and IconRects.AtlasV6 from A4-1/A4-3, and Theme.Wardrobe.Wear.OutfitName.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - The Studio Source bytes and djb2 equal the prepared files: MetaConfig 115960/1325207721, WardrobeHarness 48365/2906087145, KitArtHarness 50837/1842486776, GearHarness 51802/784779635, CutsceneProbe 83143/29578712.
  - I read the last 20 lines of each with script_read (MetaConfig 3390-3409, WardrobeHarness 1435-1454, KitArtHarness 1496-1513, GearHarness 1508-1527, CutsceneProbe 2511-2530). Each ends in its `return <Module>`.
  - A plain-find census in Studio found the new text present and the old text gone:
    - the insert line once;
    - "is not in Meta.Slots yet" 0 times;
    - SLICE10_WEAR twice;
    - `Id = "Head_` 17 times (7 before: 6 rows plus the store's OfferId);
    - the old `{ "Head", "Cape" }` Parity loop 0 times;
    - `KitArt.Validate(root, false)` 0 times;
    - `v6 = IconRects.AtlasV6` once.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). No remote added or changed.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService untouched, 3331/2982299489).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No handler added. Locker_Equip's equip() is byte-identical; its SLOT_SET gains Outfit only in Studio, under the unchanged ownership and slot checks.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 3 (unchanged; no DataStore code touched).
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
  - The new literals are data rows (ids, names, rarities) and named harness constants: OUTFIT_SCHEMA = 3 with its reason, the fixture ids, the slot names, and the atlas reading's three words.
  - The added lines grep clean of wait(, spawn(, delay(, loadstring, TODO and FIXME.
- [x] Instances proved with search_game_tree / inspect_instance. No instance created. The 16 new ids' stand-in templates were read from ServerStorage.KitArt.Wearables by execute_luau (16 of 16 found, KitSlot Head or Cape, KitStandIn true), and nothing was required.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES). No line from these writes. The log holds the same 5 older lines A4-1 and A4-3 saw: 3 harness and server-ready lines and two "[KitAssets] no Wearables template Head_Beanie" warnings from an earlier play session.
- [x] StyLua --check and Selene (std roblox) clean on all five prepared files (and the six bases).
- [x] Untouchables unchanged after all writes, each equal to the run-start value:
  - StatsService 40407/1721791440, ReceiptService 3331/2982299489, ClassKitService 9177/2058063052, StoreService 6501/1796087618, ReplicatedStorage.Shared.ClassKits 4540/1569207499.
  - Theme 75422/4294732898 (switch lines not touched), KitAssets 9768/4118523330.
  - The A4-1..A4-3 outputs: Config, IconRects, Wear, KitArt, CosmeticService, MatchService, CharacterSkin, AnimationPlayer, Icon3D, WardrobeStage, UIKit.
  - The read-only loop files: KitHarness 102420/2339749719, WardrobeProbe 49186/1101680677, Wardrobe 56595/3203633868, WardrobeRules 24139/1877051182.
- [ ] Luau strict type check of the new code
  No luau-analyze in this environment, and Studio Script Analysis is not reachable through the MCP. The code follows the strict rules: typed tables, the SLICE10_WEAR row type, `{ [string]: number }` counts, pcall results narrowed before use. luau-reviewer or Script Analysis should confirm, in particular `Meta.Rarities[wear.Rarity].Color` under the Rarities cast and the pcall'd outfitSchema result.
- [ ] Runtime behaviour (c114Kit on and off, C133 Parity and KitOnly, C130 Templates and WearOnly, C125 Cards, C40)
  Edit mode only by this run's rules, and MetaConfig cannot be required from execute_luau (the run's rule). These run in phase (b): B2's switch-off boot for c114Kit, then B3.

DEVIATIONS:
- 1. MetaHarness was not edited. The spec asks for metaGrant (:409) and C40 (:1639) to be made Outfit-safe ("a slot with no grantable chest row is skipped"). In the code, neither loop looks up a chest row:
  - metaGrant queues a valid `Set Equipped.<slot> = ""`.
  - C40 reads Equipped[slot] with a "" fallback and sets it back.
  - So an Outfit slot can only produce valid ops, and no edit was needed (OUTFIT SLOT READERS). The file stays byte-identical, which is also the most publish-safe outcome. The only chest-row picker in the harness is WardrobeHarness's firstChestRow over GRANT_SLOTS, which already skips a slot with no row.
- 2. c114Kit's schema reading uses two v3 fixtures, not one. An owned Equipped.Outfit is kept in both switch states (the slot rule keeps an owned row), so the spec's literal reading alone cannot read the other way with the switch on. The second fixture, an unowned Outfit_Brawler_ScrappersGi, is kept as written with the switch off and reset to "" with it on. That makes the switch-on run a real control, as C152 Schema's control does with its wrong-slot fixture. Both must come back at SchemaVersion 3 with the key as written.
- 3. c114Kit's atlas reading reads "unset" in both switch states until E3, because ATLAS_V6 is "" (A4-3). It can read the other way only after the v6 id is set. The evidence says so instead of claiming a control that cannot yet fail.
- 4. KitArtHarness keeps its own SLICE10_WEAR_IDS list, because with the switch off MetaConfig has no such rows to read the ids from. The switch-on control proves the list: it must find 16 of 16 in Cosmetics.Rows, so drift from MetaConfig shows there.
- 5. C133 KitOnly is a client-only mark today (WardrobeProbe c133KitOnly's `{ "Head", "Cape" }` loop). The server half cannot try an Outfit row itself, so "KitOnly adds an Outfit row" is realised here as a server-side coverage rule: the client reading must include at least one tried Head, Cape and Outfit row. The client loop change belongs to WardrobeProbe, which another stage owns (ISSUES #2).
- 6. C133 Parity compares Hinges and Spin in the real reading only, in a new motionFaults beside wornFaults. The control's scratch cape is still judged by wornFaults alone, per "controls unchanged". The client reading does not yet carry Outfit, Hinges or Spin (ISSUES #1).
- 7. C130 Templates' control runs in the same mode as the real run (final once 0 stand-ins), so it exercises the check the mark makes. It still flags at least 2 problems in final mode (the Weld and the missing Handle).
- 8. C130 WearOnly checks the outfit only when one is equipped, the same rule as the hat and cape (wornFault returns nil for ""). The evidence names the worn outfit or "none", so a run that never wore one shows it. The worn name is read from Theme.Wardrobe.Wear.OutfitName, Wear's own row, not a literal.
- 9. Each file was written by one atomic multi_edit of exact-string edits (MetaConfig 3, WardrobeHarness 9, KitArtHarness 15, GearHarness 1, CutsceneProbe 1), not a whole-Source rewrite. The edits were generated from the prepared file and proven offline to be unique at each step and to rebuild it exactly. Each Studio read-back's full-file djb2 equals the prepared, StyLua- and Selene-clean file.

BLOCKERS:
- None

ISSUES:
#1 [MEDIUM]: C133 Parity's client reading carries no Outfit, Hinges or Spin
Location: StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe, wornJson and c133Parity (mirror :933-1012)
Expected: `real.Outfit = wornJson(worn.Outfit)`; wornJson also returns `Hinges = info.Hinges, Spin = info.Spin`; the TrayRemove loop and the tray-restore condition (both `"Head", "Cape", "NameColor", "Title"`) include "Outfit", so a tried-on outfit does not stand in for the equipped one.   Actual: Head and Cape only, without Hinges and Spin.
Impact: none for players (Studio harness). From this stage on, WardrobeHarness's server half reports "Head hinges nil/nil spin false/nil" (and "Outfit worn on one side only" when an outfit is worn), so C133 Parity fails until the probe sends them.
Fix: luau-scripter, at the stage that owns WardrobeProbe (A4 part 5). Make the three changes above. The control's `wornJson(scratchWorn)` may carry Hinges too; the server judges the control by wornFaults only, so it stays unchanged.
#2 [MEDIUM]: C133 KitOnly's client reading tries no Outfit row
Location: StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe, c133KitOnly (mirror :875-929), `for _, slot in { "Head", "Cape" } do`
Expected: the loop includes "Outfit", and at least one Outfit card shows while it runs.   Actual: Head and Cape only. As shipped, a Kit outfit (ProductOnly, Source ClassKit_*) shows in the room only to an owner or under DevSale (ClassKits.ShowsInRoom; C133 Sources).
Impact: none for players. The server half now requires an Outfit row tried, so KitOnly reads "rows tried Head n, Cape n, Outfit 0" and fails until the probe covers one.
Fix: luau-scripter (WardrobeProbe owner). Add "Outfit" to that loop. For a player who owns no outfit, run the Outfit pass under the Studio DevSale flag (player attribute Meta.ClassKits.DevSaleAttribute, read by the probe's flags() and the room) and restore it after. Do not use a permanent grant (decision 22: keep Outfit_Brawler_ScrappersGi unowned). The try-on of a locked outfit wears it on the clone, which is what kitPiece reads.
#3 [LOW]: WardrobeRules header still says "Outfit is try-on only in 2a"
Location: ReplicatedStorage.Shared.WardrobeRules:11 (header comment)
Expected: Wearable(Outfit) is true while Theme.KitArt is on (Slice 10: Outfit is in Meta.Slots in Studio until K3b).   Actual: the comment describes 2a.
Impact: none (comment only).
Fix: luau-scripter, at the next WardrobeRules edit. Update the comment. This stage may not touch the file.

WAITING ON AIDEN:
- None (this step adds no ask; the spec's asks are filed by the Game Master at A7)

Prepared copies (byte-identical to Studio) are in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\a4-4\prepared\ (MetaConfig, WardrobeHarness, KitArtHarness, GearHarness, CutsceneProbe .luau). The bases are in ...\a4-4\base\ (MetaHarness included, unchanged), the edit lists in ...\a4-4\edits\ and the diffs in ...\a4-4\*.diff. The mirror at T-Interactive/games/voxelwars/src-mirror/ is now stale for these five files until the Game Master dumps it again.

TOTAL: 5 scripts, 10433 lines
READY FOR REVIEW
