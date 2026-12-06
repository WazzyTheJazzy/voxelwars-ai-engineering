<!-- Drop 2 build step 2 review (2026-10-12): luau-reviewer, focused parity review of the StageService split; filed verbatim
     by the Game Master from its handback. VERDICT: PASS, 0 issues. Its "Next step" notes 1-6 are passed to the contest
     server step (reports/v2/47). -->
=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), focused review of build step 2 (the StageService split)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/46-luau-reviewer-stage-split.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (B2, B9, B10 GardenService change 1 and Main, Risk Areas, Game Master decisions at acceptance)
Task: Focused parity review of the StageService split: the new ServerScriptService.Services.StageService, plus the modified GardenService and Main. There is no contest code.
Scope: FOCUSED.
- Read in full in Studio: 2 scripts, 1,036 lines (StageService 679, Main 357).
- GardenService (1,840 lines): read in Studio at every changed region (1-60, 120-240, 400-440, 600-650, 1115-1240, 1390-1430, 1488-1665, 1780-1840), then compared as a whole file against v99 (3758dd8) through the mirror, which is byte-identical to Studio.
- 12 integration points checked.
- Out of scope:
  - the other 30 scripts: their Studio hashes equal the 21976b3 baseline;
  - the client presenters (WeighIn, Notify): unchanged, and the code that writes what they read is byte-identical.
Completeness: every in-scope script was read to its last line and the counts match: StageService 679/679, Main 357/357, GardenService 1840/1840. My own Edit hash run shows all 33 Studio scripts equal mirror 4868657 by class, bytes and djb2, so the whole-file diffs against v99 also cover the GardenService lines I did not read in Studio.
Play session: none (get_studio_state shows Edit, with only the Edit datamodel); I read Edit only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Services.MonetizationService:385 (processReceipt at 301).
  - The only PurchaseFinished handler is the server's PromptGamePassPurchaseFinished (MonetizationService:386).
  - MonetizationService is unchanged this step (djb2 2016259987, the same as the baseline).
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading.
  - Products: the passes Growth2x, ExtraSlot and BrassCan, and the products CoinsS/M/L and InstantGrow.
  - Mutations are free harvest rolls.
- Free text between players: none.
  - The game has no TextBox. The only one in the DataModel is Studio's own RobloxPluginGuiService MaterialPicker search bar.
  - The shouts and the board carry player.DisplayName exactly as v99 did.
- Client-supplied amount/reward/position/outcome: none. StageService has no remote handler, and the four Garden handlers are unchanged (Garden_Harvest still takes only slotIndex).

VERIFIED CORRECT:
- Parity (question 1). Method: I extracted every moved function with its doc comment from v99 GardenService (3758dd8, which equals 21976b3) and from StageService, and compared them byte for byte.
  - Byte-identical, comments included (StageService lines, v99 lines in brackets):
    - fxTemplate 204-213 [578-587], enableEmitters 215-232 [589-606], addFallbackParticles 234-250 [608-624], addMutationEffects 252-286 [626-660];
    - kindName 290-298 [988-996], refreshBoard 300-316 [998-1014], considerBoard 318-354 [1016-1052];
    - runShouts 356-379 [1054-1077], queueShout 381-391 [1079-1089], pickShout 393-414 [1091-1112];
    - writeDisplay, writeIdleDisplay, scheduleIdleDisplay, landingCFrame, endShow and fly 416-488 [1114-1186];
    - writeStaticSigns 655-659 [2272-2276].
  - Different only on the lines the scripter lists:
    - startShow 490-542 [1188-1240]: L493 (the name) and L522 (`local parts = tag`);
    - resolveHub 612-653 [2202-2243]: L616, L628 and L644 (prefix);
    - warnOnce 123-129: L128 (prefix);
    - warnMissingPieces 136-145: L143 (prefix), and its comment at L135 is shorter;
    - remoteEvent 82-89: L88 (prefix).
  - Identical declarations:
    - the 17 stage state locals, _warned, _missingPieces;
    - the types BoardEntry, Shout and Show;
    - SHOW_NAME_FORMAT, ARC_SHAPE, MIN_LOOK_DISTANCE, NO_INDEX;
    - the Visual, Attr and Text aliases.
    StageService's NAME (21 keys) and MESSAGE (4 keys) hold v99's values.
  - The copied helpers noteMissing, formatWhole, findLabel, childFolder, setText and bodyPart are byte-identical to v99 and to GardenService's own copies, which are unchanged.
  - StageService.clear 580-584 equals v99 GardenService.clear 1809-1813.
  - recordWeigh 565-575 equals v99 onHarvest 1628-1638, apart from the two recomputed fields.
  - Every free name the moved bodies use resolves to the same binding in StageService: the same services, the same Balance, Content and PumpkinLook tables, and the same Ui_Notify instance through StageService's own remoteEvent lookup. Selene (std roblox, undefined_variable on by default) reported 0 on both files.
  - GardenService's diff against v99 contains only:
    - the header and the require at 47;
    - the removal of the moved code, types, constants and state, 18 NAME rows and 3 MESSAGE rows;
    - the call sites at 1200, 1211, 1233 and 1404;
    - resolveRuntime's ScaleShow lookup (1654-1660);
    - checkConfig's Moonlit assert;
    - init's four hub calls;
    - comments.
  - Main's diff contains only the header, the dependency comment, the require at 109, StageService.init at 115 and the comment at 116.
  - Nothing was lost or doubled:
    - no moved name still appears in GardenService code (I scanned every moved identifier, comments excluded);
    - all 26 NAME and 12 MESSAGE rows in GardenService are referenced, and every key it references exists;
    - GardenService's public API is the same 17 functions.
  - Runtime corroboration (not my evidence): D7 matched Drop 1 in 4/4 cases (drills-d2.md), and the scripter's log (report 44) shows the landing, the idle display and the ShoutRecord.
- Changed lines (question 2).
  - `tag or tagParts(model)` became `tag` (StageService:522). The argument that the fallback could never fire holds for every caller:
    - startScaleShow had one caller in v99 (onHarvest 1595-1603). It is now GardenService:1200-1208, and script_grep finds no other caller.
    - That caller passes model and tag from the same `grown` record. When grown is nil, model is nil and startShow returns at 515-517, before 522.
    - grown.tag is written once, when the record is created in renderGrown (GardenService:636 `tag = tagParts(model)`), on that same model. Nothing else assigns `.tag`.
    - tagParts (GardenService:423-438) depends only on a BillboardGui named WeightTag under the model's Body.
      - No server code creates, renames or reparents one (repo-wide grep).
      - PumpkinLook.apply and setRosette only paint and set Transparency.
      - ScaleTo and PivotTo add nothing.
    - So at harvest, tagParts(model) is non-nil exactly when grown.tag is.
      - When tag was set, v99 short-circuited to it.
      - When tag was nil, v99's fallback recomputed nil.
      - A WeightTag destroyed after spawn leaves a stale non-nil tag in both versions.
    - In this place the template's Body (a UnionOperation) carries a WeightTag BillboardGui (read in Studio), so v99 always took `tag`.
    - The reason for the change also holds: keeping the fallback would need StageService to require GardenService (a cycle) or a third copy of tagParts.
  - recordWeigh's cropIndex and mutationIndex (570, 572) give the same values:
    - the expressions are character-for-character onHarvest's (GardenService:1209-1210);
    - onHarvest passes its own crop and mutation, which are never reassigned after 1132 and 1142;
    - Content is deep-frozen at load (Content.luau:678), with CropIndex and MutationIndex built once at 648-660;
    - NO_INDEX is 0 in both modules.
  - The "StageService:" prefixes (lines 88, 128, 143, 593, 598, 608, 616, 628, 644) change text only. No tool, drill, prompt or manifest in the repo matches the old "GardenService:" strings (grep outside src-mirror and reports).
  - checkConfig split: the two MESSAGE tables together hold exactly v99's 15 ids (GardenService 12 plus StageService 4, with ShoutRecord in both). Each module's checkConfig asserts its own ids against Content.MessageIndex.
  - The Moonlit assert (StageService:596-599) moved with pickShout, its only reader, and still runs at boot before any remote binds.
  - Keeping FairRecord in GardenService's MESSAGE is correct:
    - it is a per-player fact that GardenService.notify sends inside the harvest group (1220-1222), where B4's group order keeps it;
    - StageService never sends it;
    - B2's "the Shout* and FairRecord MESSAGE ids it needs" is met, because StageService needs only the four Shout* ids.
- Order (question 3).
  - onHarvest (GardenService:1194-1237) differs from v99 1589-1642 only at its three call sites. It runs v99's sequence:
    1. the update commits and patch.grown is cleared (1198);
    2. StageService.startShow (1200);
    3. the cropIndex and mutationIndex locals;
    4. StageService.pickShout (1211), against the record before this weigh;
    5. the harvest group from WeighSlot to RowComplete, then Harvest (1232);
    6. StageService.recordWeigh (1233): considerBoard, then the record is raised, then the shout is queued;
    7. publish, logHarvest and the never-stuck check.
    Nothing yields between pickShout and recordWeigh, as in v99.
  - clear (1395-1411) keeps v99's order: settle, _ready, the waiting list, StageService.clear (1404), releasePatch, promoteWaiting.
  - Boot (Main:114-118) is PlayerData → StageService → GardenService → ShopService → MonetizationService, which is B10's order without ContestService. Leave (Main:189-199) is unchanged.
  - The stage's boot writes (stall label, board title and rows, idle display) now come before the patch reset instead of after. They touch only hub instances, nothing yields, and PlayerAdded connects at Main:352 after every init, so no player can see the difference.
  - Nothing reaches StageService before its init:
    - its callers are the Garden_Harvest handler (bound at GardenService:1834) and GardenService.clear (reached from Main.leave through PlayerRemoving at 353, or through DevHooks made at 341-350), all after the inits;
    - at module scope it touches only the Ui_Notify RemoteEvent, which Main asserts at 71-79 before the require at 109.
  - GardenService no longer needs the hub: its NAME table has no hub key, its init (1818-1837) resolves no hub piece, and it touches the stage only through the four calls.
- Module boundary (question 4).
  - There is no require cycle:
    - StageService requires Balance, Content and PumpkinLook (lines 21-23), and finds Remotes.Ui_Notify itself (91-93);
    - PumpkinLook requires Balance, Content and RibbonLadder; RibbonLadder requires Balance and Content; none of them requires a service;
    - only Main and GardenService name StageService (script_grep).
  - The copied helpers equal the originals (see Parity).
  - No mutable state is split across the two modules:
    - GardenService has no `_serverRecordLbs` and reaches the record only through StageService.pickShout;
    - the scale show's model is handed off, because patch.grown[index] is set to nil at 1198 before startShow, so StageService alone owns it;
    - the two _missingPieces tables are each module's own boot-warning list.
- Register limit (question 5): GardenService has 127 top-level locals (house limit 150, Luau limit 200). Three methods agree:
  - the scripter's column-0 count;
  - my own token scanner, which tracks blocks by keyword and handles if-expressions: v99 167, GardenService 127, StageService 65, Main 51;
  - the Luau compiler itself. In Studio I compiled the Source with loadstring (compile only; nothing ran and nothing was written). With 73 extra locals before the final return it compiles. With 74 it fails: "Out of local registers when trying to allocate _pad74: exceeded limit 200", so the count is 200 - 73 = 127. The same probe gives StageService 65 and Main 51.
- Security:
  - StageService adds no handler and no input path. Its one remote call is Ui_Notify:FireAllClients in runShouts (367-374), sending server values as v99 did.
  - onHarvest's validation prefix (RateLimiter.allow at 1123, slotRequest, isUnlocked, cropOf, withinReach, isRipe) and its single PlayerData.update are unchanged.
  - The gate's remote-audit shows 7 handlers, 8 callers and 0 findings.
- Data: no DataStore code, schema or saved field changed. PlayerSchema (djb2 387829165) and PlayerData (4214509215) equal the baseline.
- Memory and lifecycle:
  - StageService keeps no Player reference and no Player-keyed table. Board rows and shouts store userId and name; _show stores model, userId and token.
  - The one per-player object, the scale show, is destroyed by StageService.clear, called from GardenService.clear (1404) at v99's point.
  - The token checks in endShow and fly are unchanged.
  - StageService makes no Connect call, uses only task.spawn, task.wait and task.delay, and its init is guarded by _initialized.
- Cross-system:
  - The Ui_Notify payload (messageIndex, cropIndex, lbs, 0, mutationIndex, name) and the show attributes are written by byte-identical code. The attributes are OwnerUserId, CropIndex, MutationIndex, Lbs and LandAt, named from Content.Attributes, on Show_<UserId> in Workspace.Runtime.ScaleShow. So the unchanged Client.Notify and Client.WeighIn read what they read on v99.
  - Every piece resolveHub looks for exists exactly once under Workspace.Map:
    - ScalePlatform;
    - ScaleDisplay, with NameLabel, KindLabel and WeightLabel;
    - BoardFace.BoardGui, with Title and Row1-3;
    - SeedStall.StallSign.StallLabel.
    ReplicatedStorage.Assets.Fx holds 14 templates, so the boot prints no missing-piece line.
  - Every NAME and MESSAGE key either module references is defined.
  - Only Main, GardenService and the new StageService differ from 21976b3.
  - last-gate.json at 4868657 shows 33/33 mirrored, complete, 0 blocking, no findings.
- Conventions:
  - `--!strict` is on line 1 of all three scripts.
  - Only task.* is used, and no new number appears outside the moved constants.
  - StageService is one ModuleScript under ServerScriptService.Services and returns table.freeze(StageService).
  - The headers are updated and accurate: GardenService 2-29, Main 2-16, StageService 1-16.
- Not confirmed. These paths are byte-identical v99 code, so static parity covers them; each item says what to check in a playtest. They are confidence items, not blockers.
  - A player leaving while their pumpkin is on the scale (StageService.clear with a live show): harvest, then run DevHooks Rejoin within 6.6 s. Workspace.Runtime.ScaleShow should be empty at once, with no error at the endShow time.
  - Shout pacing: after two shout-worthy weighs within 15 s, the second shout should arrive at least Shouts.MinGapSeconds after the first. Shouts beyond QueueSize (3) waiting should be dropped.
  - ShoutMoonlit, ShoutMutation and ShoutHeavy, and a Moonlit or Jack-o'-Lantern PointLight on the scale.
  - A second weigh inside 30 s should keep the display on the newer weigh until 30 s after it.
  - The fallback particles. They cannot run in this place, because all 14 Fx templates exist.
  - Studio's type analysis of the narrowed `type TagParts = { tag: BillboardGui }`. Luau allows a table with extra fields where a sealed table type with fewer fields is expected, and the check has no runtime effect.
- Next step (question 6). These are notes only, with no fix asked; nothing in the split makes B10 harder than planned.
  1. Harvest hook placement:
     - call it after the cropIndex and mutationIndex locals (1209-1210), which ContestService.enter needs, and before the first notify (1213);
     - then the Show_<UserId> model and its LandAt exist before the standings attributes change (B9's Podium hops a new entry from the show's LandAt);
     - ContestEntry goes between RowComplete (1229-1231) and Harvest (1232), as B4 orders.
  2. showWeighOff: scheduleIdleDisplay (436-445) hard-codes Visual.DisplayIdleAfterSeconds.
     - showWeighOff(seconds) needs the same token rule with its own delay, either as a parameter or as a sibling function.
     - That change ends this function's byte-identical baseline, so the contest review should diff it against 4868657.
  3. The FairRecord fact now depends on two equal strings in two modules. GardenService compares its MESSAGE.ShoutRecord (181) at 1220 with what StageService.pickShout returns (StageService's MESSAGE.ShoutRecord at 76).
     - Both ids are checked against Content.Messages, but nothing checks that they match each other.
     - If the contest step touches shouts, one assert or one exported id would close this.
  4. resolveHub finds ScalePlatform, ScaleDisplay, BoardFace and SeedStall by recursive name search under Workspace.Map.
     - Each name is unique today. The podium being built (Workspace.Map.Hub.Podium; world/v2-21-podium.luau) adds a TitleBoard and none of these names.
     - C1 must keep it that way, or the contest step should use exact paths, like the planned Hub.Podium.TitleBoard.TitleGui.TitleLabel.
  5. GardenService.checkConfig (1551-1563) still parses the mutation colours that StageService paints (lightHex, ParticleStyles).
     - That guard protects StageService only because GardenService.init runs in the same boot, before any remote binds.
     - B10's Main order keeps that true.
  6. Sizes:
     - StageService is already 679 lines before showWeighOff and PodiumTitle are added; B9 expected about 600 or fewer.
     - GardenService has 23 locals of headroom under 150 for B10 changes 2-6 (the hook, writeRail).

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS