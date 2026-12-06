=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", review of build steps K1 (Class Kits, server half) and 8a (kit art resolver)
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-k1-8a.md
Architecture: K1 reports/v1/roblox-architect-class-kits.md + reports/v1/game-master-class-kits-amendments.md (A1-A4 win); 8a architecture-kit.md
Task: Review commit ad48b5ef: 5 new scripts, 18 modified scripts, world/46a, world/48 and tools/kit/make_filing.py. Hunt list items 1-8 from the Game Master.
Scope: MEDIUM. The change set is wide on a codebase I have reviewed before, and the risk is HIGH (a new remote, a receipt-path change, a boot lifecycle step). I read the 5 new scripts in full (3,688 lines) and all 18 modified scripts as complete diffs with their enclosing functions; StoreService and ReceiptService I read whole. That is about 6,500 lines, plus 26 integration points (StatsService Apply/Read/IsLoaded/Result/OnChanged/AddViewField/CommitReceipt/normalize/validOp/FIELDS, RateLimiter, PassService.Publish, Net, ClassService unlock, CosmeticService equip, CrateService.Pool, IndexService, MetaUI Locker/Index/Shop/packOf, Meta view cache, Rewards.onBought, ChestCutscene Preload, Main harness gate, MetaUI probe gate, BotHarness.Extend, Config store names). Out of scope: K2 (not built yet), the place's unchanged scripts (reviewed in earlier cycles), and TrainingHarness beyond the gate's line.
Completeness: I read every in-scope script to its last line. Studio bytes equal the mirror's for all 23 scripts (134 scripts in the place, 0 without --!strict). For world/46a, lines 80-169 are generated data rows: make_filing.py --check returned exit 0 ("match 38 templates") and I did not read them row by row.
Play session: none (get_studio_state: Edit only). I read the Edit datamodel only.
Filed: I did not write the report file, because the caller's rule was to edit neither Studio nor the repo. The Game Master files this text at Report path.
(Filed by the Game Master from the reviewer's returned message, 2026-11-11.)

FOREMAN FINDINGS: 0 received from the gate of record: MIRROR GATE PASSED (master, 134 scripts). 2 advisory findings received from the unmerged remote-audit fix (claude/youthful-engelbart-82f669 af6cdc2a), 1 of them blocking in that run.
- R1 ServerScriptService/Server/Services/ClassKitService.luau:257 — FIX → issue #1. The finding is real: script_grep shows no client FireServer for ClassKit_Buy. It is judged LOW for now, with this reason: the gate of record passes; live, every key is refused with "disabled" after full validation; K2 is the next build step and adds the callers; and C150 cannot pass before K2 (the Hidden and RoomSource marks). Nothing in K1's code has to change now. Condition: once af6cdc2a is merged into master, this finding blocks the gate until K2 lands. So K2 merges before or with af6cdc2a, and before K3 sets GemEnabled and before any stage. No override.
- R1 ServerStorage/VoxelTest/TrainingHarness.luau:4564 — FALSE POSITIVE. tUiWatch (TrainingHarness.luau:4560-4568) is a HarnessCall command. BotHarness.invoke asserts Studio (BotHarness.luau:120-121), and TrainingHarness is required only from MetaHarness:4152, which Main requires only under `if Config.IsStudio` (Main:208). It lives in ServerStorage, so no client reaches it. It attaches a count-only listener to an existing remote named by the Game Master's argument; Net.Get asserts that the remote exists, and nothing changes state. The finding is non-blocking (MED), so no GATE-CLEAN is needed.
- R3 (ClassKit_Buy): none received. I checked it by hand (VERIFIED CORRECT, Security): kitKey is an index into Products.Packs, and the server owns the price, contents and classes.
- Gate tooling (not a script defect; owner Game Master): master's remote-audit counts 0 handlers on VoxelWars (the leaf regex cannot see `Net.Get("X").OnServerEvent`), so R1 and R3 have never audited this game. The advisory run (27 handlers, 49 callers, only the two findings above) is the first real audit. Land af6cdc2a after K2.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

#1 [LOW]: ClassKit_Buy is half-built until K2: no client caller, and no Kit branch in the client's Bought toast
Location: ServerScriptService.Server.Services.ClassKitService:257-259   (mirror: ServerScriptService/Server/Services/ClassKitService.luau:257); StarterPlayer.StarterPlayerScripts.Controllers.Rewards:1362-1373
Expected: every server handler has a client caller (R1). A Kit purchase shows the spec's toast ("Knight Kit", "Squire's Gambeson, Squire, the Knight class"; architect spec, Rewards section).   Actual: no client file fires ClassKit_Buy. Rewards.onBought has no `data.classKit` branch, so a Studio buy with DevKitSale on falls into the pack branch: `Packs[data.key]` is nil and the toast reads "0 Gems".
Impact: none live, because every key is refused with "disabled". Studio only: a K1 test buy shows a wrong toast.
Fix: luau-scripter in K2. Fire the remote by its literal name at both K2 call sites, `Net.Get("ClassKit_Buy"):FireServer(kitKey)` (MetaUI KitCard_<Class>.GemButton and LockerPanel.WardrobeOffer's Gem button), with no local alias so remote-audit sees the caller. Add Rewards' `data.classKit` branch and `packContents` skipping "0 Gems", exactly as the architect spec's Rewards section specifies. Order: before K3 sets GemEnabled true, before af6cdc2a merges, before any stage.
Current code:
```lua
	Net.Get("ClassKit_Buy").OnServerEvent:Connect(function(player: Player, kitKey: unknown)
		buy(player, kitKey, PRODUCTS.Packs)
	end)
```
Replacement code: none in ClassKitService. The handler stays as it is; the fix is K2's callers and Rewards branch above.

#2 [LOW]: MetaHarness loads KitHarness through WaitForChild inside a pcall that is meant only to warn
Location: ServerStorage.VoxelTest.MetaHarness:4173-4181   (mirror: ServerStorage/VoxelTest/MetaHarness.luau:4173)
Expected: a missing or broken KitHarness warns and MetaHarness.Init finishes, as with KitArtHarness on the next lines (4182-4193).   Actual: if KitHarness is missing, WaitForChild yields forever inside the pcall. MetaHarness.Init then never reaches the watchFirstLife hookup, mark() or "[MetaHarness] ready", and Main never prints "Server ready" (Studio only).
Impact: Studio only. One renamed or missing module stalls the whole harness silently instead of warning.
Fix: luau-scripter — replace the block with the FindFirstChild + IsA form KitArtHarness already uses.
Current code:
```lua
	local kitStarted, kitError = pcall(function()
		(require(script.Parent:WaitForChild("KitHarness")) :: any).Init({
			Evidence = clientEvidence,
			Mark = mark,
		})
	end)
	if not kitStarted then
		warn("[MetaHarness] KitHarness failed to start", kitError)
	end
```
Replacement code (paste as-is):
```lua
	local kitHarness = script.Parent:FindFirstChild("KitHarness")
	if kitHarness and kitHarness:IsA("ModuleScript") then
		local kitStarted, kitError = pcall(function()
			(require(kitHarness) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not kitStarted then
			warn("[MetaHarness] KitHarness failed to start", kitError)
		end
	else
		warn("[MetaHarness] KitHarness is missing; C150 is not registered")
	end
```

#3 [LOW]: Literal poll interval in both new harnesses' waitFor
Location: ServerStorage.VoxelTest.KitHarness:301 and ServerStorage.VoxelTest.KitArtHarness:156   (mirror: same paths, same lines)
Expected: named constants, as every other harness tunable here.   Actual: `task.wait(0.1)`.
Impact: cosmetic.
Fix: luau-scripter — in each file add `local POLL_SECONDS = 0.1 -- waitFor's test interval` beside the other constants, and change `task.wait(0.1)` to `task.wait(POLL_SECONDS)`.

#4 [LOW]: KitHarness opsLog and resultLog grow for the whole Studio session
Location: ServerStorage.VoxelTest.KitHarness:125-126 and 1306-1313 (subscribe), 1173-1196 (kitBegin)   (mirror: same paths)
Expected: a bounded harness log.   Actual: every ProfileOps and MetaResult of every player is appended for the whole play session and never cleared.
Impact: Studio only and discarded when play stops. In a long session the log just grows.
Fix: luau-scripter — in handlers.kitBegin, directly after `table.clear(marks)`, add `table.clear(opsLog)` and `table.clear(resultLog)`. This is safe because every reader takes its `from = #log` index after kitBegin.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82, through StatsService.CommitReceipt (grant plus ledger in one UpdateAsync). A Kit is a Gem spend through StatsService.Apply, not a Robux grant. Reconcile re-derives cosmetics from a flag that only the ledger path (bundle) or the Gem path (Kit) can set; it never gives currency or a class and takes no client input. No client grant exists: "PurchaseFinished" appears only in PassService's server-side handler, which re-checks game-pass ownership.
- ProcessReceipt count: 1, at ReceiptService:82 (script_grep "ProcessReceipt =").
- PolicyService: not applicable. Kits and the Champion Bundle have fixed, listed contents, are not random and are not tradable. PolicyGate is untouched (not in the commit).
- Free text between players: none. The only TextBox in the DataModel is Studio's own MaterialPicker plugin GUI, and no script creates a TextBox. The 8 new titles are config strings.
- Client-supplied amount/reward/position/outcome: none. ClassKit_Buy takes a Packs key; GemPrice, Owns, OwnedFlag and OwnsClasses come from the server's row.

VERIFIED CORRECT:
- Security:
  - ClassKit_Buy (ClassKitService:194-231):
    - Validation order: RateLimiter.Guard ("ClassKit_Buy", loaded, hub), which covers the 1 s gap (MetaConfig:426), the player still in Players, "notloaded" and "inmatch". Then IsId (string, 1-32). Then `rows[kitKey]` must be a table with Kind "ClassKit", else silent: junk, the Gem packs, Starter and Bundle_Champion all answer nothing. Then GemRefusal: notloaded → owned → classfirst → disabled → funds (with short and currency).
    - There is no yield between the refusal and the single StatsService.Apply (only GetAttribute, Read and table work).
    - Apply validates every op against FIELDS (Add Gems, Own Cosmetics/Classes) before changing anything.
    - A second buy answers "owned", because the flag lands in the same Apply. Gems cannot go negative (the funds check plus the currency clamp).
    - The Tank cannot be obtained (NeedsClass, no OwnsClasses). A granted class is the same `Own Classes` op as Class_Unlock (ClassService:109), and HubGold is untouched.
  - Live, ClassKit_Buy refuses every key: all 8 rows have GemEnabled false and Config.IsStudio is false, so GemOnSale is false (ClassKitService:70-78). DevKitSale is a player attribute that only the server can set (a client SetAttribute does not replicate), and it is read only under Config.IsStudio. A crafted client can learn at most its own owned or classfirst state.
  - Store_PromptProduct (StoreService:101-136): every Kind "ClassKit" row answers "disabled" before any ownership check. The Starter Pack and the 4 Gem packs give the same answers as in Release 1 (no pack outside the Kits has NeedsClass). The bundle (Enabled false) answers "disabled" and is never prompted.
  - ReceiptService.GrantOps (30-41):
    - Starter: same 3 ops (its flag Title_Starter is in Owns).
    - Gem packs: one Add.
    - Bundle: Add 250, hat, cape and Bundle_Champion.
    - Product 3730470072 is in ByProductId while Enabled is false. A self-prompt, which only an injected client script can make (no game code prompts it), pays R$199 and is granted once. That is the honest outcome: no Robux is eaten.
  - Harnesses are unreachable live:
    - KitHarness, KitArtHarness, MetaHarness and GearHarness live under ServerStorage, reached only via Main's `if Config.IsStudio` (Main:208). Each Init asserts Studio, and the commands run only through BotHarness.invoke (assertStudio).
    - CutsceneProbe is required only under `Config.IsStudio` (MetaUI:1988).
    - Every Studio hook asserts: ClassKitService:235/245, StoreService:146, KitAssets:271-289, BotService:552, ChestCutscene:1564, Rewards:1557.
    - No new harness command name collides with an existing one.
- Data:
  - The commit adds no DataStore call to game code. StatsService is byte-identical (40,407 bytes; schema v3).
  - The new owned ids (8 Kit flags, Bundle_Champion, 18 rows) are strings in the existing Owned.Cosmetics set, and normalize keeps them (StatsService:261-267). The shape is unchanged.
  - Equipped.Outfit cannot be written: Locker_Equip refuses any slot outside Meta.Slots (CosmeticService:43-46, 468), and normalize walks Meta.Slots only.
  - Reconcile (ClassKitService:136-192, 260-264):
    - It runs only on reason "load", only for rows with Reconcile true whose flag the profile owns.
    - It emits only `Own Cosmetics` ops, and only for ids whose row is ProductOnly, has empty Crates, is not Free and has Source equal to the row's Key.
    - It gives no Gems or classes and nothing to a non-owner.
    - Zero ops means no Apply and no write. Its own Apply carries the reason "ClassKit_Reconcile", so it cannot recurse, and owned ids are never pruned, so it cannot re-add on every load.
    - The spec's open judgement ("Reconcile grants outside ProcessReceipt"): acceptable, because it is an entitlement sync from a ledger-backed flag.
  - KitHarness writes the store only with a literal `pcall(store.UpdateAsync, ...)` in a RetryAttempts loop, on Config.StudioDataStoreName "VoxelWarsStats_Studio_v1" (Config:77), never on the live "VoxelWarsStats_v1".
- Memory and lifecycle:
  - ClassKitService has no player-keyed table. Its one OnServerEvent, one OnChanged listener and one view field live as long as the module, and Init is called once (Main:197).
  - KitArt.Init:
    - It runs once (the Report is cached) and asserts IsServer and IsRunning, so it refuses Edit.
    - It copies only the ROWS.Families sources, so Armor is never copied, and it destroys only its own leftover target.
    - A non-Studio server strips KitStandIn templates.
    - A saved family folder cannot reach ReplicatedStorage. Init is the only run-time writer and 46a writes only ServerStorage.
  - I read the Edit place this run:
    - Assets holds BlockFaces, Character, Fx, ItemSkins, Models and Vault. There is no Fx.Cos, and 0 Kit attributes under ReplicatedStorage or Workspace.
    - ServerStorage.KitArt.Wearables holds 38 stand-ins (16 hats, 14 capes, 8 outfits, 108 parts). Each is a Model with an invisible Handle PrimaryPart and KitKey equal to its Name, hats carry an AttachOffset CFrame, every part has the template flags, and there are no scripts and no non-part children.
    - No harness fixture or control part is left, there are no VoxelTest attributes, and there is no Remotes folder or AgentHelpers in Edit.
  - KitAssets caches no instances, and its warned set is bounded by the kit keys.
  - Probes:
    - KitArtHarness plants probes only in a running session. It clears them after Sites and in t130End, which also destroys the fixture and the control part and counts KitProbe left.
    - CutsceneProbe clears its client probes in runC130Client (under pcall) and in C130ArrowRead, and restores the renamed template after pcall.
- Cross-system:
  - All 10 lookup sites are identical with the switch off: Icon3D templateFor, InventoryService voxelHeld, CosmeticService filedMesh, ChestCutscene newChest, itemTemplate and Preload (two sites), RigPreview AddProp, BotService AttachKeeperProps, BowRig Build (two files) and ArrowFlight newArrow.
    - Each replaced exactly `FindFirstChild("Assets")` → `FindFirstChild("Models")` → `FindFirstChild(key)`, and KitAssets.Model off is those same three calls (KitAssets:80-83).
    - The `models` guards are kept (BotService:425-429, ChestCutscene:407-410 and Preload's warm block).
    - CosmeticService's attachModel branch and both kit-only returns are inert while IsKitOnly is false (KitAssets:129-135).
  - The switch: Theme source holds the IS_STUDIO line once, `KIT_ART_ENABLED = IS_STUDIO` once, `= true` 0 times, and the Enabled row once. Main requires KitArt only inside `if Theme.KitArt.Enabled` (Main:96), with FindFirstChild and pcall, before StatsService.Init.
  - Switch on (Studio):
    - every Head, Cape and Outfit row (6, 8 and 8) carries its family prefix and has a stand-in;
    - filedMesh accepts only a BasePart, so there is no voxel fallback;
    - a missing template or a missing Handle wears nothing;
    - worn-hat consumers check by name, not class (ClassGear:198, CharacterSkin:135/277, MetaUI:1629).
  - What a live player sees, by surface:
    - Locker: shows a ProductOnly row only when owned (MetaUI:925-927).
    - Index: skips InIndex false (IndexService:43-44, MetaUI:1177-1178).
    - Shop: renders Products.Order, Starter and the passes only (MetaUI:1080).
    - Crate pools: need the crate in Crates (CrateService:67-74).
    - Cutscene preload: finds no template, because none of the new ids or their Cos_/CapeMesh_ keys exist in Assets.Models or ServerStorage.Cosmetics (read this run).
    - Profile_Sync: the client only caches the view (Meta.luau:28-31) and no client iterates its keys.
    - PassService.Publish adds 9 Pass_<key> attributes, all false, and nothing reads them yet.
    - All three pack loops are safe (MetaConfig:1933, PassService:121, MetaUI:222).
  - Net:85 adds ClassKit_Buy to the remotes the server creates.
  - Builder deviations judged: K1 (1)-(7) accepted. (1) titles with Source is consistent with A1's show rule and required by MissingOps' guard; (3) is what A4 asks for. 8a (1)-(8) accepted; BlockFaces and Character are confirmed as saved Assets children.
- Conventions: --!strict on all 134 scripts. The added lines use only task.* and add no wait/spawn/delay/loadstring, no two-argument Instance.new and no rbxassetid. Tunables live in MetaConfig (Remote.Gaps, GemPrice, Offers, ClassKits) and Theme.KitArt; harness constants are named except #3.
- Not confirmed:
  - The play marks: C150 Live, the GemPath live part (one real buy, inmatch) and Reconcile's live part (the real "load" listener), with KitMarks expected at 6 of 8 until K2; and C130 Boot, Rollback, Sites, WearOnly, ServerOnly, Templates' copy part and KitArtMarks 8. Plus the regression set (C30, C31, C33, C40, C46, C47, C50-C53, C62, C81, C87, C89, C125, C127). Steps: luau-scripter-k1.md play list 1-10 and luau-scripter-8a.md steps 1-16 (roblox-playtester or the Game Master).
  - Studio Script Analysis (strict type warnings) for the 16 8a scripts, which the MCP cannot read. Runtime is unaffected.
  - C52 will report the 18 new ids (K1's issue #2, routed to architect and experience-designer).
  - A client-local Bow_Arrow probe stays if C130ArrowArm runs without C130ArrowRead (Studio only; gone when play stops).

WAITING ON AIDEN:
- None new from K1 or 8a. Carried, so the Game Master does not drop them:
- studio_ui: Save the VoxelWars place once 8a passes review and its play proof (KitAssets, KitArt, KitArtHarness, the ten lookups, CosmeticService's guards, the 38 stand-ins in ServerStorage.KitArt.Wearables).
- studio_ui: ask 45, one Studio test purchase of the Champion Bundle after K3 turns its row on (it should grant once, then read OWNED).

FIX ORDER: #1 in K2: before K3 sets GemEnabled, before af6cdc2a merges into master, and before any stage. #2, #3 and #4 at the scripter's next touch of MetaHarness, KitHarness and KitArtHarness. None depends on another.

VERDICT: PASS
