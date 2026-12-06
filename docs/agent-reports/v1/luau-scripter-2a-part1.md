=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", build step 2a (the dressing room), code part 1: Build Order steps 3, 5 and 6
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-2a-part1.md
Architecture: T-Interactive/games/voxelwars/architecture-wardrobe.md (the 2a code contract, read in full)
Mode: E cross-cutting
Task: Build Order steps 3 (Theme, MetaConfig Meta.Wardrobe, Shared Wear/NameTag/ClassKits/WardrobeRules, CosmeticService (a)-(h)), 5 (RigPreview.CloneForStage, AnimationPlayer reads) and 6 (WardrobeLayout, WardrobeStage, Wardrobe, WardrobeProbe, MetaUI M1-M11), in that order; stop after step 6.

Baseline: list_roblox_studios re-listed (same id). Before any write, the Studio Source of Theme, MetaConfig, CosmeticService,
RigPreview, AnimationPlayer, MetaUI, MetaHarness and StatsService matched the mirror at 72fd7788 byte for byte (bytes and
djb2 equal to src-mirror/.mirror-manifest.json); none of the 8 new script names existed; 134 scripts.
The writes went in step order. Each one was checked against the local file by bytes and djb2 straight after it landed.

SCRIPTS CREATED:
- ReplicatedStorage.Shared.Wear (ModuleScript, 371 lines, 12037 bytes, djb2 3731242725) — the kit hat/cape/outfit attach and the drop trail (contract section 2), the same placement math 8a's attachModel kit branch used; Enabled, WornName, Template, Attach, Remove, AttachTrail, RemoveTrail, Worn, Validate
- ReplicatedStorage.Shared.NameTag (ModuleScript, 134 lines, 4079 bytes, djb2 3983323972) — Build, SetVip, Describe: the tag AttachNameTag built, property for property
- ReplicatedStorage.Shared.ClassKits (ModuleScript, 110 lines, 4103 bytes, djb2 120114624) — A1/A2: Pack, ChampionEligible, OfferAvailable, ShowsInRoom, SourceLine (Flags { DevSale, Rule })
- ReplicatedStorage.Shared.WardrobeRules (ModuleScript, 670 lines, 21782 bytes, djb2 3463171280) — the pure room decisions: ValidateRows, GroupOf, ChipShown, Wearable, ShotFor, FreeRect, BoxFor, SolveShot, Project, BoardRowPx, LapPoint, FollowBox, Pool, PerItem, ActionCase
- StarterPlayer.StarterPlayerScripts.Controllers.WardrobeLayout (ModuleScript, 261 lines, 7461 bytes, djb2 1329744869) — Theme.Wardrobe.Layout rows on LockerPanel; keeps every touched property and restores it exactly at Leave
- StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage (ModuleScript, 1351 lines, 39500 bytes, djb2 2800143044) — the 3D half: stage load, wipe, camera save and Scriptable, clone, turntable, lap, cape sway, ring, sparkle, board, lights, idle variety, the Leave pcall chain
- StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe (ModuleScript, 1950 lines, 54289 bytes, djb2 2099471197) — the room's flow: TryOpen, Close (wipe or instant), list, cards, tray, action bar, paced Locker_Equip, input, phone sheet, offer frame, Debug and the Studio controls
- StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript, 1392 lines, 44781 bytes, djb2 446934820) — Studio-only C133 client evidence (Run:Invoke): C133Off, C133Off114, C133Open, C133Turn, C133TryOn, C133KitOnly, C133Parity, C133Wear, C133Trail, C133Phone, C133CloseArm, C133Close, State

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Theme (ModuleScript, 1346 -> 1953 lines, 70024 bytes, djb2 3559778054) — the WARDROBE_ENABLED local after KIT_ART_ENABLED, and the Wardrobe block after KitArt (+607, -0). The contract's rows are unchanged, Layout is filled in, and there are new rows for the code (ISSUES #13). KitArt, Voxel3D, Cutscene and Phone are byte-identical [surgical, 4 edits, all insertions]
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 3232 -> 3355 lines, 113308 bytes, djb2 1759945614) — Meta.Wardrobe after SeenCamera (+123, -0); no sound rows (the room stays silent, as asked) [surgical, 1 insertion]
- ServerScriptService.Server.Services.CosmeticService (ModuleScript, 529 -> 546 lines, 16943 bytes, djb2 2494150656) — exactly the contract's (a)-(h): the requires; attachCape and attachHead kit branches through Wear.Attach after their guards, with 8a's two kit-only guards deleted; attachModel back to the pre-8a lookup; attachTrail, refreshVipBadge and AttachNameTag through Wear/NameTag under Wear.Enabled(); header lines 11-13 (+31, -14) [surgical, 10 edits]
- StarterPlayer.StarterPlayerScripts.Controllers.RigPreview (ModuleScript, 257 -> 298 lines, 9773 bytes, djb2 2695443977) — STAGE_STRIPPED, CloneForStage() after Clone, three header lines (+41, -0) [surgical, insertions only]
- StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer (ModuleScript, 1603 -> 1616 lines, 52256 bytes, djb2 4167222909) — PREVIEW_SPEED/PREVIEW_CAPE constants, the PreviewSpeed read after the speed line in updateBase, the PreviewCapeDeg add after the goal in applyCape, three header lines (+13, -0) [surgical, insertions only]
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, 2055 -> 2165 lines, 69386 bytes, djb2 3183157612) — M1-M11 plus two header lines (+110, -0). M1 after the RigPreview require; M2 in openPanelNamed after the Mode/cutscene guard; M3 at the top of closePanels; M4 at the top of renderers.LockerPanel; M5 in sync3D after the SeenByOthers block; M6 inside renderHud's ScreenGui if; M7 and M8 at the top of setRevealOpen and setCutsceneHidden; M9 after Rewards.Init (BeginRoom/EndRoom/OpenPanel/OpenIndex/View/RenderHud/SetStageAway/Busy); M10 as its own `if Config.IsStudio` block right after the CutsceneProbe block, so the probe loads with the room on or off; M11 in _Test [surgical, 12 edits, all insertions]
Not touched: StatsService (byte-identical, schema v3), MetaHarness (step 7), Net, KitAssets, KitArt, ChestCutscene, HubLighting, PhoneLayout, TouchActions, ClientMain, UIKit, Icon3D and every other script.

REMOTES:
- None new. Locker_Equip (RemoteEvent, client->server, payload: slot: string, cosmeticId: string | false) is unchanged. It is fired by StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (today's Locker) and now also by Controllers.Wardrobe (Wear, Wear all, Take off, paced past Gaps.Locker_Equip or Default plus WearAll.GapMargin). In Studio only, Controllers.WardrobeProbe fires it once to put back what the TryOnEquips control equipped. It is handled by ServerScriptService.Server.Services.CosmeticService (equip(), unchanged).

INTERFACE CONTRACT:
- Attributes:
  - CutsceneHidden (boolean, player): written by MetaUI only, through Hooks.SetStageAway; read by HubLighting, AudioMusic, InteriorFade, HubWorldFx, HubShowpieces, ModeStatues, Stance, ViewModel, TouchActions (unchanged readers).
  - Shot, Chip, Turn (string, string, number; on the stage model under CurrentCamera): set by WardrobeStage. TryOns (number) is set by Wardrobe. All are read by WardrobeProbe and the harness.
  - Layout ("Side"|"Sheet") and Sheet ("Collapsed"|"Expanded"|nil) on LockerPanel: set by WardrobeLayout and cleared at Leave.
  - OfferSource, OfferId, OpenedFrom (string) and Prompted (boolean) on WardrobeOffer: set by Wardrobe.ShowOffer and reset to "" by every exit.
  - PreviewSpeed and PreviewCapeDeg (number, on the WardrobeClone): set by WardrobeStage only; read by AnimationPlayer, preview rigs only.
  - Cos_<slot> (string, player): server-written, unchanged. The room reads it as the confirmation of a Wear.
  - C133Exit ("Q", player): Studio only. The step-7 harness writes it; WardrobeProbe reads it.
- Config keys:
  - Theme.Wardrobe: every contract row (Enabled = WARDROBE_ENABLED and KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED; AssetName; CloneName; StagePosition (0, 5000, 600); Required; Attributes; Rig; Room.CameraBox; Boxes; Shots; ChipShots; Camera; Turn; Lap; Cape; Clips; Times; Wipe; Grade; Lights; Sparkle; Ring; WearAll; Edges; Board; Sounds; Budgets).
  - Theme.Wardrobe.Layout (ListShare 0.31, ListMin 380, ListMax 560, SheetCollapsed 120, SheetExpanded 210, ActionColumn 196, Free margins, Enter rows and per-element Side/Collapsed/Expanded rows).
  - Theme.Wardrobe extra rows: Solve, Feel, Cards, Tray, Input, Wear, Tag.
  - Meta.Wardrobe: every contract row, plus GroupTabSuffix, ChipSuffix, Panels, OfferSources and the Copy rows SourceKitLine, MatchLookOn and MatchLookOff.
- Authority:
  - The server owns every equip: Locker_Equip validates slot, id, ownership and gap as today.
  - Try-ons, turning, shots, the lap and the layout are client-local display.
  - No new remote. No schema change (S2 clean). Equipped.Outfit is never written: Outfit is not in Meta.Slots, so Wearable("Outfit") is false and the room shows no Wear for it.
- Off path: Theme.Wardrobe.Enabled is false on every live server and client, because WARDROBE_ENABLED = IS_STUDIO.
  - MetaUI never requires Wardrobe, and every M-line is guarded by `Wardrobe and`.
  - CosmeticService's new branches are reached only under KitAssets.IsKitOnly / Wear.Enabled() (= KitAssets.Enabled()), false live. What runs is the pre-8a text: filedMesh keeps 8a's KitAssets.Model(name), which is Assets.Models[name] with kit art off.
  - The AnimationPlayer reads are nil live. RigPreview.CloneForStage is never called live.

INSTANCES CREATED: (non-script instances)
- None saved. At run time only: PlayerGui.WardrobeWipe (ScreenGui, while a wipe runs); CurrentCamera.Wardrobe (the cached stage clone, while open); CurrentCamera.WardrobeGrade (ColorCorrectionEffect, while open); WardrobeClone (under the stage, while open); ItemCard_<Id> cards and TrayChip_<Slot> chips (while open); WardrobeProbe.Run (BindableFunction, Studio). During one Edit check I made a temporary ReplicatedStorage.Assets.Wearables with 3 stand-in clones, and destroyed it inside the same chunk (verified gone).

ASSETS USED:
- None (no new rbxassetid; the wipe uses the existing Theme.Art.StudTile; the room's sound keys have no rows yet, so they play nothing).

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (unchanged, SCHEMA_VERSION 3, hash ac396a5502ad4479)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each write was checked by bytes and djb2 against the local StyLua-formatted file (the long ones in two parts, then whole).
  - A final whole-set pass: all 14 touched scripts equal the local tree, and each starts with --!strict and ends with its `return`.
  - StatsService and MetaHarness are unchanged. 142 scripts.
  - All 14 compile: a loadstring compile in Edit, never executed.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - Wardrobe's Locker_Equip fires match equip(slot, cosmeticId | false). No handler was added.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService, untouched)
  - 2a adds no prompt: WardrobeOffer is an empty frame until K2's hook.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - No new handler. Locker_Equip keeps RateLimiter.Guard and its checks.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 3
  - No DataStore code was touched.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - Tunables are Theme.Wardrobe or Meta.Wardrobe rows. The probe's waits and tolerances are named UPPER_SNAKE test constants, as in CutsceneProbe.
- [x] Instances proved with search_game_tree / inspect_instance
  - No saved instances were created. The temporary Wearables copy was checked gone.
- [x] get_console_output clean, except lines my own Edit checks caused:
  - one "[KitAssets] no Wearables template Head_Beanie" warning, from my Wear.Template probe with no Assets.Wearables in Edit;
  - "attempt to index nil with 'Solve'/'Tag'" and an infinite-yield line on Remotes, from a clone-require compile check that hit the Edit VM's cached pre-edit Theme and Net's run-time Remotes (luau-notes gotcha). That check timed out; the loadstring compile check replaced it.
  - Nothing from game code.
- Pure checks run in an Edit sandbox (fresh clones of Shared, so the Edit module cache could not answer):
  - WardrobeRules.ValidateRows() = {} and Wear.Validate() = {}. The Rows control (Head in two groups and a 70 degree Fov) gives 2 problems.
  - FreeRect matches the contract's examples:
    - Phone772 collapsed {96, 66, 650, 196} = (60, 8, 650, 196) plus the content origin (36, 58);
    - expanded 702x106;
    - Side at 1920 is 1320 wide (W - L - 40, L = 560).
  - PerItem: Crown on the Gem Chest 0.93; Knight Helm Wood 1.50 and Gem 6.33.
  - ActionCase lines:
    - "Gem Chest: 0.93% per open";
    - "Wood 1.50% · Gem 6.33% per open | Chests ›";
    - "Wood Chest: 8.86% per open";
    - "Index reward: find every item | Index ›";
    - "Epic · Comes with the Knight Kit" (no button without an offer hook), with the note "Shows in matches when you play the Knight";
    - "Gem Chest: not available here" with paid random items off;
    - Owned "Common · owned"; on you gives TakeOff.
  - ClassKits, Sources fixtures:
    - Rows as shipped, no DevSale: 0 of the 18 sourced product-only rows show.
    - DevSale: 8 outfits plus 8 Kit titles show (16), with "Comes with the Brawler Kit".
    - Release1 rule under DevSale: 0 outfits. SourceAlways: 18.
    - Champion: Level 9 false; Level 10, Starter owned or a purchase all true.
  - Shots: 41 of 50 chip/fixture pairs fit with all 8 corners inside the free rect less Margin, Fov in [40, 60] and the camera in the cage. The 9 that do not are ISSUES #1. The Shots control (Head row, a box twice as tall, Phone772 expanded) puts a corner outside.
  - The phone Frame shot reads 19.2 px rows collapsed (>= 14) and 11.1 px expanded (ISSUES #2).
  - Wear on a scratch CharacterRig with 8a stand-ins:
    - Head_Beanie's Handle lands at its AttachOffset;
    - Cape_Red's Handle at CapeJointC0 * CapeJointC1:Inverse() with the CapeJoint Motor6D;
    - Outfit_Knight_SquiresGambeson: 5 of 5 pieces welded on the limb their KitPart names;
    - the trail is built and read by Worn; Remove counts 1, 1 and 3.
  - NameTag.Build plus SetVip: VipBadge at VipPositionWithTitle; Enabled true.
  - WardrobeLayout on a detached LockerPanel fixture with the contract's names:
    - Side: list (0.31,0,1,-16); FrontButton at the free rect's bottom centre (524, 962 at 1920x1022); panel full-size; Border off; TitleBar hidden.
    - Collapsed: (1,0,0,120), AnchorPoint (0,1), Handle shown, Header hidden, cells 134x56, scrolling X, Front at (8, 8).
    - Expanded: (1,0,0,210), tray pill at (1,-204,0,8), Secondary shown, Main at y 148, cells (0.25,-6,0,64).
    - Leave restored all 92 kept properties: 0 differences against a full before-snapshot, and the attributes were cleared.
- Diff discipline:
  - `git diff --no-index` against the 72fd7788 mirror shows 0 removed or changed lines in Theme, MetaConfig, RigPreview, AnimationPlayer and MetaUI.
  - CosmeticService's diff is exactly (a)-(h). The -14 lines are the header's three, attachModel's three-line lookup, and 8a's two four-line kit guards.
- Gate: StyLua --check and Selene ran on every file before its write (0 dirty, 0 findings). The Foreman mirror-gate ran on a scratch copy of the game folder holding the final 142-script tree, with the manifest regenerated for it: MIRROR GATE PASSED.
  - remote-audit 0 (handlers 0, callers 30);
  - exploit-lint 0;
  - content-lint 0;
  - schema-guard 0 (v3, hash ac396a5502ad4479, same as the snapshot at stage v447);
  - selene 0;
  - stylua 0;
  - blocking 0.
  - It wrote only the scratch copy's reports/last-gate.json; nothing in the repo changed.
- No play session was started. Nothing was saved, published, uploaded or committed.

Local scratch tree (final, 142 files, hash-matched to Studio; .mirror-manifest.json regenerated for the 142):
C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work2a\src-mirror\
Baseline copy (72fd7788): ...\scratchpad\work2a\base-mirror\. Gate copy and gate JSON: ...\scratchpad\work2a\gamecopy\ (reports\last-gate.json). MetaUI's 12 edit pairs, proven to reproduce the final file from the base: ...\scratchpad\work2a\metaui.edits.json.

ISSUES:
#1 [MEDIUM]: Nine C133 Shots rows cannot fit inside Room.CameraBox at FovMax
Location: Theme.Wardrobe.Boxes/Shots/Room.CameraBox; WardrobeRules.SolveShot
Expected: every chip shown fits at Desk, Phone844 and Phone772, Collapsed and Expanded (the Shots mark).   Actual: 41/50 fit.
  - Phone844 and Phone772 Collapsed: Skin (Full), Cape (Back), Kill Message (Fx) and Drop Trail (Trail).
  - Desk Side: Frame (Frame box 14x8x9).
  - Each needs the camera beyond z = -16.5 even at FOV 60, so the solver clamps it into the cage and returns fits = false.
  - With DevSale on, Outfit (the Full box) would add two more on the phones.
Impact: on phones those shots crop the box past its margin. The C133 Shots mark as written fails on these rows.
Fix: architect. Give the collapsed phone sheet its own boxes for Full/Back/Fx/Lap (as Frame has PhoneBox), or a smaller Frame box on desktop, or a wider cage or FovMax; then the harness asserts that. My code already reads any row's PhoneBox on the collapsed sheet.
#2 [LOW]: Contract readings I had to choose
Location: WardrobeRules
Expected: one reading of each rule.   Actual: I chose these:
  - "Shrunk by Margin" means the rect's size times (1 - Margin), half each side. Taking Margin per side failed 15 rows, not 9.
  - The MinRowPx cap applies on the collapsed phone sheet only. In the expanded 106 px strip the Board's rows cannot reach 14 px with the 3.4-stud board inside the strip; they read 11.1 px. ui/99's "Frame shot's rows >= 14 px" should be read on the collapsed sheet.
  - Follow uses the Upper box (Solve.FollowBox). The Full box cannot follow the clone in a 106 px strip.
  - LapPoint(0) is behind the podium (+Z). At -Z the camera leaves the cage.
Impact: none for players; the step-7 harness must use the same readings.
Fix: architect to confirm, or amend the rows.
#3 [LOW]: Idle variety needs WardrobeStage, not just the removed AnimIdle
Location: AnimationPlayer.chooseIdle (unchanged)
Expected: removing AnimIdle plays the pack's idle variety.   Actual: chooseIdle fidgets only the local character's rig, so a preview clone gets plain Idle.
Impact: none. WardrobeStage plays Config.Anim.Voxel.Idles itself through AnimationPlayer.Play, every IdleAfterMin..IdleAfterMax seconds, not on low-end or under reduced motion, and not during the lap or the flex. AnimationPlayer keeps its two-insertion diff.
Fix: none needed.
#4 [LOW]: world/47v W3's MetaUI string
Location: MetaUI M1
Expected: W3 finds `local Wardrobe = if Theme.Wardrobe.Enabled then` once.   Actual: StyLua wraps M1 over three lines ("...Enabled\n\tthen require(...)\n\telse nil").
Impact: a W3 written to the contract's string would fail.
Fix: luau-scripter (step 4). W3 matches `local Wardrobe = if Theme.Wardrobe.Enabled` once.
#5 [LOW]: The contract's On() formula
Location: Wardrobe.On
Expected: `override ~= nil and override or (...)`.   Actual: that expression ignores an override of false. I wrote it as `if override ~= nil then override else (Theme.Wardrobe.Enabled and KitAssets.Enabled())`, so _SetEnabled(false) works (C133 OffPath).
Impact: none.
Fix: none.
#6 [LOW]: LockerPanel's own dressing
Location: Theme.Wardrobe.Layout.Enter
Expected: the contract keeps TitleBar and Body.   Actual: LockerPanel also has StudOverlay (ImageLabel), TitleBarFill and HeaderLine (Frames). Once the panel fills the screen they would draw over the stage.
Impact: none now. They are Enter rows (Visible false), kept and restored byte-identical like the rest.
Fix: none; the reviewer should know.
#7 [LOW]: "Kit titles never without ownership" in the Sources mark
Location: MetaConfig Kit title rows (K1)
Expected: Kit titles never show to a non-owner.   Actual: the shipped title rows carry Source = ClassKit_<Class>. A1 shows them, with the outfits, whenever the Kit is on offer: under DevSale, 16 of 18.
Impact: none live (Kits are not on sale). The step-7 Sources mark must assert A1's answer.
Fix: architect or GM. Confirm A1 (titles show with their Kit), or drop Source from the title rows (a K1 row change).
#8 [LOW]: Rule choices inside ActionCase
Location: WardrobeRules.ActionCase
Expected: the section 6 table.   Actual: the table does not order the cases or name the Index page, so:
  - A locked row's precedence is offer (Source), then this week's Shop, then chests, then the Index, then its rarity alone.
  - The Index button opens the page whose reward owns the row (Title_Completionist -> "All"), not the slot.
  - A locked try-on has no Secondary, per the table; it leaves by its tray chip.
Impact: none.
Fix: none.
#9 [LOW]: Tray chips are built in code
Location: Wardrobe.trayChip
Expected: a saved template.   Actual: the contract names no TrayChip template, so chips are made at run time from Theme.Wardrobe.Tray rows: TextButton with Label and a 44x44 RemoveButton, painted with UIKit.SetButtonState.
Impact: ui-designer cannot restyle them in Studio.
Fix: experience-designer, later and optional. A HubPanels.Templates.TrayChip would let me clone it instead.
#10 [LOW]: The pop-on is a sparkle burst
Location: WardrobeStage.Sparkle
Expected: the piece pops on (0.18 s, Back Out).   Actual: 12 sparkles (6 on low-end) at the piece's Handle, and the card pops. A scale tween on a jointed cape fights its Motor6D.
Impact: cosmetic.
Fix: Slice 10, if wanted, with the hinge work.
#11 [LOW]: What the saved GUI must hold for my layout rows
Location: LockerPanel.WardrobeList (ui/33)
Expected: n/a.   Actual: the rows position WardrobeList's children themselves, so WardrobeList must not hold a UIListLayout. The CardGrid must hold a UIGridLayout, and TryOnTray a UIListLayout (contract).
Impact: a UIListLayout under WardrobeList would stack the phone sheet's row 1.
Fix: experience-designer (ui/33), plus world/47v W2 in step 4.
#12 [LOW]: One expected KitAssets warning in step 8
Location: WardrobeProbe C133KitOnly control
Expected: a console clean of [KitAssets] lines.   Actual: the control renames Head_Beanie's template on purpose, so it prints one "[KitAssets] no Wearables template Head_Beanie".
Impact: none.
Fix: the step-8 console check allows exactly that line after C133KitOnly.
#13 [LOW]: Additions beyond the contract's list (for the reviewer)
Location: listed by module below
Expected: the contract's rows and signatures.   Actual: rows the code needed, and Studio-only or optional extras that break no contract signature:
  - Theme.Wardrobe:
    - new rows Solve, Feel, Cards, Tray, Input, Wear (the trail and worn names CosmeticService used), Tag (NameTag's layout);
    - new fields Times.SparkleSeconds, Wipe.Name, Lights.KeyName/RimName, Ring.CubePrefix, Edges.Thickness, Board.Rows, Turn.StickDeadZone, Camera.ZoomGlideSeconds, Sounds.Offer, Sounds.RoomFadeSeconds;
    - Layout filled with concrete rows.
  - Meta.Wardrobe: the extras under INTERFACE CONTRACT.
  - Wardrobe:
    - a close reason "button": the CloseButton closes from the offer sheet too, while Q, Backspace, B and Escape go back from the sheet first;
    - _OnClose(fn);
    - Debug fields fires, pending and wearAll.
  - WardrobeStage: SetShot, YouStroke, ZoomLevel, SetTurnInput.
  - WardrobeRules: BoxFor, LapPoint, FollowBox; Rect flags Detail and Phone; CaseState.PriceText.
  - ClassKits: Flags.Rule (the _SetSourceRule control).
  - WardrobeLayout: Apply's optional content size, and Kept().
Impact: none.
Fix: none.
#14 [LOW]: Handoffs to step 7 (the harness)
Location: WardrobeHarness / t133Exits (not written yet)
Expected: n/a.   Actual: what the harness has to know:
  - The Q exit is driven by the server writing the player attribute C133Exit = "Q". C133CloseArm watches it and calls MetaUI's closePanels, the Q key's own path.
  - A match start reports reason "match" (normalised, since closePanels hears the Mode first). A reset reports "died".
  - C133TryOn reports Wardrobe.Debug().fires before and after, so the harness can tell its own Locker_Equip events from the control's.
Impact: none.
Fix: luau-scripter (step 7).

WAITING ON AIDEN:
- None new from this part. The architecture's two studio_ui asks stand: the place save after 2a passes review and play proof, and the display-awake frames session. The Game Master holds them.

TOTAL: 14 scripts (8 created, 6 modified), 6239 new lines in the created scripts, +925/-14 lines in the modified ones
READY FOR REVIEW
