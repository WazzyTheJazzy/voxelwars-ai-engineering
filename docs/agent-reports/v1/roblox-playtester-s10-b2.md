=== PLAYTEST REPORT ===

Cycle: Release 2 "Wardrobe", Slice 10 phase (b), B2 structural playtest on stand-ins v2
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704), re-listed at start, same id
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-s10-b2.md
Architecture: reports/v1/roblox-architect-wardrobe-s10.md (Build Order (b), Checks 546-598, walkthrough 746-797) plus reports/v1/game-master-s10-amendments.md (wins; G1, G4, G5)
Task: B2 structural Tests 1-8 on the 38 stand-ins, world/48 FINAL false, switch-off boot readings (c114Kit)
Foreman gate: not supplied for this run (no Foreman line in the task); not argued with, not counted
Change scope: CODE + CONTENT (Slice 10 code and stand-ins v2 already in Studio; no edit this run)

MANIFEST: 146 scripts (143 ModuleScript, 1 Script, 2 LocalScript), 0 new remotes (Locker_Equip, ClassKit_Buy existing), 38 templates / 204 parts, 0 new tags, 16 SLICE10_WEAR rows (Studio-gated), 5 ScreenGuis (no UI change), part budget 5000 (Workspace 2012)

Test 1. Game Structure:        PASS
   146 scripts, per-script hashes (bytes/djb2, sorted path lines) aggregate 1218626115 over 9320 chars, equal to the committed mirror manifest's aggregate (146 entries). Studio before and after the run: identical. Classes: ModuleScript 143, Script 1, LocalScript 2 (ServerStorage 14, StarterPlayer 53, ServerScriptService 55, ReplicatedStorage 24). 1 SpawnLocation. Theme switch lines: "local KIT_ART_ENABLED = IS_STUDIO" 1, "local WARDROBE_ENABLED = IS_STUDIO" 1. MetaConfig: the Outfit insert sits under `if Theme.KitArt.Enabled then table.insert(SLOTS, "Outfit")`; SLICE10_WEAR defined at :2070 and consumed at :2093. IconRects: `KIT_ATLAS_ON = Theme.KitArt.Enabled and ATLAS_V6 ~= ""`, Atlas picks ATLAS_V6 only then, AtlasV6 field present. Remotes folder is absent in Edit by design (created at boot).
Test 2. Scripts Substance:     PASS
   0 NEAR-EMPTY, 0 NO-STRICT, 0 TODO/FIXME/PLACEHOLDER across all 146 (flags list empty). WearHarness and WearHarnessMarks present under ServerStorage.VoxelTest.
Test 3. RemoteEvents:          PASS
   No new remote. Locker_Equip: Net lists it (Net:78), handler CosmeticService:560 (RateLimiter.Guard at :510), callers MetaUI:1058, Rewards:1697, Wardrobe:359, WardrobeProbe:754. ClassKit_Buy unchanged from K3a. ProcessReceipt assigned exactly once (count 1). PromptProductPurchaseFinished appears only in a ReceiptService comment ("nothing runs on PromptProductPurchaseFinished"); PromptPurchaseFinished 0 hits. Payload shapes not re-read (no remote changed).
Test 4. World/Spatial/Path:    PASS
   Workspace unchanged: 2012 BaseParts, 0 unanchored, 1 SpawnLocation; Lighting Brightness 3, ClockTime 14.5. Stand-ins v2 read in Edit under ServerStorage.KitArt.Wearables: 38 templates (16 Head_, 14 Cape_, 8 Outfit_; KitSlot Head 16, Cape 14, Outfit 8), 204 BaseParts (166 visible + 38 Handles), KitStandIn on 38, 0 joints, 0 SurfaceAppearance, every template a Model with PrimaryPart Handle, KitFamily "Wearables", KitKey = template name, no KitDigest on a stand-in. Decision-6 names: hats Shell (+Shell_Glow on Antler, ChampionHat, Crown, EmberLantern, FlameHalo, PrismHalo, Stargazer) and Spin on Head_PrismHalo only; capes Collar plus Row1..Row5 on all 14 (Collar_Glow on Champion, Emerald, Starter; RowN_Glow on Frost 2-4, Phoenix 5, Starfall 1-5, Thunder 2-3, Void 2-5); outfits Torso, ArmL, ArmR, LegL, LegR. Per-template part counts agree with the spec (Starfall 12, Prism Halo 4, outfits 6). All 166 visible parts carry KitPart, KitOffset and KitMesh (a W0/W0B/W1 mesh name), Transparency 0; all _Glow parts are Neon. Handles are Transparency 1, Anchored, CanCollide/CanQuery/CanTouch false, Massless, CastShadow false and carry no KitPart/KitOffset (the invisible seat part; KitArt.Validate is the authority and 48 E3 reads them). Hat AttachOffset on the Handles = CFrame.new(0, 0.75, 0) (all 16, no deviation reported). KitHinge: Vector3 on 70 of 70 cape rows (14 x 5); Cape_Starfall Row1..Row5 = (0, 0, 0.02), (0, -0.6, 0.0536), (0, -1.2, 0.1087), (0, -1.8, 0.1765), (0, -2.4, 0.2541), matching the spec's Starfall example. Hinge-face rule (HingeTolerance 0.05) over all 14 capes: worst gap 0.0145, 0 failures. Prism Halo Spin: KitSpinAxis Vector3 (0,1,0), KitSpinPivot Vector3 (0,0,0), KitSpinSeconds number 18. KitHidesHair false on Crown, FlameHalo, PrismHalo, AntlerCrown, EmberLanternCrown; true on the other 11. Handle PivotOffset of Cape_Starfall (0, 1.5, 0), CFrame (0, -1.5, 0), the CapeJointC1 inverse. Judgement geometric (Edit), not observed in play.
Test 5. UI Structure:          PASS
   5 ScreenGuis under StarterGui, 1482 GuiObjects (same as K3a's baseline 1,482), 0 TextBox anywhere in StarterGui. No new UI this slice.
Test 6. Tags/Config Wiring:    PASS
   Game tags unchanged (HubStation 15, ClassPedestal 8, LeaderboardStatueSlot 3, HubWaypoint 12, CrateDisplay 2, HubNpcSpot 3, TrainingDummy 4, CameraPoint 16, LeaderboardBoard 3); the other tags returned are Studio tag-editor/stylesheet tags, not the game's. No tag added or orphaned by Slice 10. Slice 10 attributes (KitMesh, KitHinge, KitSpin*) are written on every template and read by Wear/KitArt/AnimationPlayer per the spec (reads not re-traced this run). ReplicatedStorage.Assets children in Edit: BlockFaces, Fx, Character, ItemSkins, Vault, Models, Wardrobe; no Items, Wearables or Chests child (48 E1).
Test 7. Performance/Content:   PASS
   Parts 2012 / 5000. 0 sounds, 0 emitters (combined Rate 0 / 80, max 0 / 20) in Workspace. world/48 FINAL false returned (verbatim): {"E3":{"problems":[],"templates":38,"final":false,"standIns":38,"pass":true,"parts":204},"E2":{"expectRelease2":false,"pass":true,"counts":{"switch":1,"otherSwitch":0,"isStudio":1,"row":1}},"E1":{"pass":true,"problems":[]},"E4":{"leftovers":0,"pass":true,"problems":[]},"E5":{"faults":0,"problems":[],"pass":true,"real":0},"pass":true,"controls":{"E3":true,"E2":true,"E1":true,"E4":true,"E5Part":true,"E5Digest":true,"E5Texture":true}} (pass true, E1-E5 pass, all 7 controls true). How it was run: the chunk was a comment-stripped transcription of world/48_kit_verify.luau (the whole file does not fit a tool call with its comments); logic, constants and the WEAR KEYS block copied as read from the file, FINAL false, EXPECT_RELEASE2 false; I did not hash it against the file. Not measured, play needed: the three-scene GraphicsTexture caps, measured triangles, join time (not run, see Test 8). Asset-id scan: StarterGui has at least 25 Image properties that are empty strings (list capped at 25, first hits StarterGui.HubHud.ClassStrip.KitSlot2.Icon.Image, ClassCard_*.ClassKitButton.Icon.Image, HubPanels.Templates.ItemCard/IndexCell/WardrobeCard.Icon.Image, WardrobeOffer.Chips.Chip1-4.Icon.Image, ShopPanel KitCard_*.TryButton/GemButton.Icon.Image); these are icon slots that UIKit fills at runtime from IconRects (judged from names, not traced); see issue #2. No rbxassetid://0 found. Workspace MeshPart ids and Decal textures: none flagged.
Test 8. Server Boots Clean:    FAIL
   NOT RUN: the PC check failed, so no play session was started. get_studio_state Edit, DevPlayLock nil (Workspace and ServerStorage, and every other service read; no lock set anywhere). PowerShell user32 GetForegroundWindow, read 4 times over about 6 s: foreground "claude" window "Claude" every time, not RobloxStudioBeta "VoxelWars - Roblox Studio". Studio is running (handle 460806, not minimized) behind it. No deadlock, project8 or Bodycam process; RobloxPlayerBeta present with MainWindowHandle 0 (not a visible game). The run's hard rule needs Studio to be the foreground window before play, I may not move windows or send OS input, so I did not start play. Consequently not read: KitArt.Debug().ran, Assets.Wearables 204 parts, console after boot, and all four c114Kit switch-off readings with their controls (no Outfit in Meta.Slots; no SLICE10_WEAR row in Cosmetics.Rows; IconRects.Atlas ~= AtlasV6; a v3 record with an owned Equipped.Outfit migrates with the key untouched at SchemaVersion 3). Static Source reading only, which is not the reading: MetaConfig inserts "Outfit" in SLOTS and consumes SLICE10_WEAR only under Theme.KitArt.Enabled (Studio-only switch); IconRects.Atlas is V6 only when KIT_ATLAS_ON; KitArtHarness has the c114Kit handler (:1409) with the SLICE10_WEAR_IDS reading (:1454-1460). The migration reading and every control need the harness. Session stopped: not applicable (never started); get_studio_state Edit before and after.

STATS:
- Parts: 2012 / 5000
- Scripts: 146 (Script 1, LocalScript 2, ModuleScript 143)
- Remotes: 2 existing checked (0 new) / 0 new expected
- Zones: unchanged (no world change) / 0 new expected
- Tags: 0 new applied, 0 orphan, 0 phantom
- Sounds: 0   Emitters: 0, combined Rate 0 / 80, max Rate 0 / 20   Bad asset ids: 0 rbxassetid://0; at least 25 empty Image strings in StarterGui icon slots (issue #2)
- Console at boot: not read (no play session)
- Studio calls used: 14 (plus 3 PowerShell PC checks)

END STATE (proved): get_studio_state Edit (never started play); DevPlayLock nil (never claimed, because no session started; the lock tag s10-b2 was not set); no AgentHelpers, TestCall, WardrobeClone, WearProbe, E4Control or VW_*Scratch instance; ServerStorage.VoxelTest attributes = WardrobeUi99 only (as before); no service attribute; all 146 scripts equal the mirror (aggregate 1218626115 before and after, unchanged); parts 2012; world/48's fixtures were detached and destroyed. No script edit, no world edit, no save, no publish.

ISSUES FOUND: 2

#1 [HIGH]: Test 8 and the c114Kit switch-off readings not run (PC check)
Location: PC foreground window (user32 GetForegroundWindow); ServerStorage.VoxelTest.HarnessCall (needs a play session)
Expected: RobloxStudioBeta "VoxelWars - Roblox Studio" in front before a play session
Actual: foreground process "claude", window "Claude", 4 readings over about 6 s; Studio running behind it, not minimized; no game process in front
Impact: the server-boots-clean check (KitArt.Debug().ran, Assets.Wearables 204 parts, console) and the four Slice 10 switch-off readings have no result, so the stand-in session cannot move to B3 on this report
Fix: Game Master (not a build defect) — bring Studio to the front (Aiden or his handover), re-run the PC check in its own call, then run only Test 8 and c114Kit; everything else in this report stands

#2 [LOW]: empty Image strings in StarterGui icon slots
Location: StarterGui.HubHud.ClassStrip.KitSlot2.Icon.Image and the other slots listed in Test 7 (list capped at 25 of an unknown total)
Expected: an image id, or a slot UIKit fills at run time
Actual: Image = "" on template and card slots (names suggest runtime-filled; not traced, not seen in K3a's reports, which did not scan this)
Impact: none known if UIKit fills them (K3a's card clicks and C150 ran with these slots); a card whose fill fails shows an empty icon (R2-K3-ICONFAIL's guard covers that)
Fix: luau-reviewer — confirm at the next UIKit read that every listed slot is filled by watchIcon or bindSaved; no action if so

Notes (not issues): WardrobeRules.luau header comment at :11 still reads "Outfit is try-on only in 2a" while the slot is now wearable under the switch (Wearable() at :204); comment drift, LOW, luau-scripter at the next touch. The Test 4 Handle attribute reading (no KitPart/KitOffset on a Handle) is by design and not a finding.

WAITING ON AIDEN:
- None new from this run (the stand-in session ask S already covers a clear PC; Studio needs to be the front window for the remaining play steps).

---

SECOND ATTEMPT (lock tag "s10-b2b", Studio in front)

Studio: bdf0a278-d263-42d3-86b0-806352972559, re-listed, same id. Scope: Test 8 and the c114Kit readings only; Tests 1-7 stand from attempt 1.

Pre-flight. Script hashes re-run in Edit (path, bytes, djb2 per script, sorted, joined with newlines; the same recipe over the committed .mirror-manifest.json gives the same result): 146 scripts, 9320 chars, aggregate 2940672907 in Studio and in the mirror manifest: equal. (Attempt 1 quoted 1218626115 from a different line format; this run's recipe is stated here and matches on both sides.) get_studio_state Edit, DevPlayLock nil on Workspace and ServerStorage; VoxelTest attributes = WardrobeUi99 only. DevPlayLock claimed on Workspace as "s10-b2b 1794572905". PC check, own call, right before play: foreground RobloxStudioBeta "VoxelWars - Roblox Studio"; deadlock/project8/Bodycam processes 0; RobloxPlayerBeta windows with a handle 0. The PC check one call earlier read the same. No retry needed.

Test 8. Server Boots Clean:    PASS
   start_stop_play start returned "Request timed out", but get_studio_state then read Play with datamodels Client and Server. Client RenderStepped 27/s (display awake, no frame-free restriction). Server chunk, verbatim: {"players":1,"assets":true,"ping":"{\"ok\":true,\"activeBots\":0,\"version\":1,\"templateReady\":true,\"players\":1}","templates":38,"wearables":true,"remotes":true,"harnessCall":true,"parts":204}. So ReplicatedStorage.Remotes exists, Assets.Wearables is present with 38 templates and 204 BaseParts (the stand-ins v2 count), HarnessCall answers. KitArt.Debug().ran true: read through c114Kit's own fail "the boot copy ran" (it is a fail only when ran is true; the harness reads Debug() itself, and a require from execute_luau is forbidden). Game console lines: "[BotHarness] ready (Studio only)", "[MetaHarness] ready (Studio only)", "[VoxelWars] Server ready with 6 modes"; no line from a game script is an error or warning. The console also holds 15 Roblox-internal lines (CorePackages UGCValidation, CoreGui CoreScripts, Script Context.StarterScript: "Script timeout: exhausted allowed execution time", "Requested module experienced an error while loading", one "Infinite yield possible on CoreGui.RobloxGui:WaitForChild(SendNotificationInfo)", one Assistant plugin gate line). None names a manifest or game script; they came with the play start that timed out (Studio's own core scripts starved at startup). Judged engine noise, MEDIUM note #3, not a boot failure. No new line after the c114Kit call. Session stopped: yes; get_studio_state Edit.

c114Kit readings. Honest scope: the switch constants (Theme KIT_ART_ENABLED = IS_STUDIO, WARDROBE_ENABLED = IS_STUDIO) are true in every Studio session, and flipping them is a script edit I may not make. So the SWITCH-OFF readings could not be taken here. What ran is the handler's switch-ON state, which the handler documents as "the readings read the other way: their control". HarnessCall("c114Kit", {start=false}) returned verbatim: {"ok":true,"fails":["KitAssets.Enabled","the boot copy ran","Assets has Wearables","kit Models in Workspace 1","Meta.Slots has Outfit","16 SLICE10_WEAR rows","Equipped.Outfit not kept as written"],"outfitSlot":true,"pass":false,"enabled":true,"wornKit":1,"atlas":"unset","slice10Rows":16,"schema":{"owned":"Outfit_Knight_SquiresGambeson","untouched":false,"version":3,"unowned":""},"polish":true}
   Reading 1, no Outfit in Meta.Slots: off NOT RUN; control: outfitSlot true (Outfit is in Meta.Slots with the switch on), as expected.
   Reading 2, no SLICE10_WEAR row: off NOT RUN; control: slice10Rows 16 of 16 (the harness list matches MetaConfig, no drift).
   Reading 3, Atlas not V6: off NOT RUN; control NOT EXERCISED: atlas "unset" (IconRects.AtlasV6 is empty in this build), so neither state can show "v6". See #2.
   Reading 4, v3 record with an owned Equipped.Outfit migrates with the key untouched at SchemaVersion 3: schema.version 3; the owned fixture Outfit_Knight_SquiresGambeson is kept as written; the unowned fixture Outfit_Brawler_ScrappersGi reads "" (cleared), which is why untouched is false and "Equipped.Outfit not kept as written" is in fails. This is the switch-ON behaviour the reviewer's A4-4 #2 and amendment G1 describe (only the unowned fixture reads the other way with the switch on). The switch-off half (unowned kept too) NOT RUN.
   Other control readings: polish true, enabled true, wornKit 1 (one worn kit Model in Workspace in the hub; the off state requires 0), pass false: the on state, as the architecture expects ("polish = true, pass = false"). No "schema reading error" in fails: the handler runs clean.
   Verdict on the readings: the control side is as designed. The switch-off side is not reachable in a Studio session without editing Theme, so it stays for the release preflight's Polish-off boot, where architecture-kit.md puts it.

End state (proved, Edit chunk after stop): get_studio_state Edit; DevPlayLock nil (cleared); no TestCall, AgentHelpers, WardrobeClone, WearProbe or VW_*Scratch (strays 0); ReplicatedStorage.Remotes nil again; VoxelTest attributes = WardrobeUi99 only; no attribute on Workspace or ReplicatedStorage; parts 2012; all 146 scripts equal the mirror (146 / 9320 / 2940672907 after, same as before). Profile: c114Kit's schema reading works on a deep copy (StatsService._Test.Migrate) and no Grant ran, so no profile write happened; no metaGrant snapshot taken because nothing was written. No script edit, no world edit, no save, no publish. Studio calls this attempt: 12 (plus 2 PC checks).

Issues from this attempt:

#1b [MEDIUM]: c114Kit's four switch-off readings cannot run in Studio (replaces attempt 1's #1, whose Test 8 half is resolved)
Location: ReplicatedStorage.Shared.Theme (KIT_ART_ENABLED / WARDROBE_ENABLED = IS_STUDIO); ServerStorage.VoxelTest.KitArtHarness c114Kit
Expected: the off state read with each reading's control
Actual: only the control (switch-on) state exists in Studio; all four off readings NOT RUN, control states read as designed
Impact: no result yet that Outfit, SLICE10_WEAR and V6 stay out and the v3 Outfit key is kept at the publish build
Fix: Game Master — run c114Kit at the release preflight's Polish-off boot (architecture-kit.md), as already planned; not a B2/B3 blocker

#2 [LOW]: IconRects.AtlasV6 is empty, so the atlas reading is "unset" in both states (control not exercised); attempt 1's #2 (empty Image strings in StarterGui icon slots) stands. luau-reviewer / luau-scripter at the V6 atlas upload.

#3 [MEDIUM]: 15 Roblox-internal console errors and timeouts at play start (CorePackages UGCValidation, CoreGui CoreScripts, Script Context.StarterScript). Not game scripts; they coincide with the play start timing out. Watch whether they recur; no action.

WAITING ON AIDEN:
- None new.

FINAL VERDICT, Tests 1-8 (attempt 1's PASS for 1-7, this attempt's PASS for 8): Test 1 PASS, Test 2 PASS, Test 3 PASS, Test 4 PASS, Test 5 PASS, Test 6 PASS, Test 7 PASS, Test 8 PASS. No CRITICAL or HIGH open. The switch-off c114Kit readings are NOT RUN (MEDIUM #1b) and are not claimed.

VERDICT: PASS
