=== REVIEW REPORT ===
Cycle: voxelwars v1, fidelity build 1, look-pass fix round
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-look-fixes.md
Architecture: T-Interactive/games/voxelwars/architecture-fidelity.md (not needed for this diff)
Task: one change set, commit 363ca50 against ceed8ee (10 scripts, 139 lines added, 61 removed outside the manifest): look-pass issues #2, #3, #4, #5, #8, #9, #11 from reports/v1/experience-designer-look-2.md, as built in reports/v1/luau-scripter-look-fixes.md.
Scope: FOCUSED — 10 scripts. ShopService (218 lines), CharacterSkin (349) and UI (204) read in full; MetaConfig, CosmeticService, StatsService, MetaHarness, MatchHud, Hotbar and MetaUI read in every changed hunk with 20+ lines of context plus the code each hunk calls. About 20 integration points checked: BotService (CloneRig, MakeStatic, StandRig, whole file 479 lines), Bots.Commands requires and kiosk list, BedWars Mode.Build and its bot buy step, LobbyService.spawnNpcs, MatchService (AddProp, build pcall, Close), Participant (whole file 291), CombatService (attack, shoot, hasClearSwing), VoxelService.cellOccupiedByCharacter, Interact hover raycast, AnimationPlayer (track, updateBase, step), SkinLayout.Region, CharacterRig (whole file 220), MetaHarness C39 and C40, Main load order, LeaderboardService store naming, schema-guard.mjs. Out of scope: the unchanged remainder of the large files, visuals (the Count label height, the lighting look), and everything not in the diff.
Completeness: GAP: MetaConfig 1302 lines, StatsService 1310, MetaHarness 2022, MetaUI 1519, MatchHud 669, CosmeticService 432 and Hotbar 425 were read only in the changed ranges and the code those ranges call; the remainder is unchanged since luau-reviewer-fidelity-2 and was not re-read. The three scripts read in full ended on their return line and matched their line counts. The mirror is clean at HEAD 363ca50, and the byte size of all ten files equals the Studio size the scripter reported (36975, 6844, 13153, 40407, 61698, 20875, 11609, 47746, 5400, 10224), so the disk copy is the Studio copy.
Play session: running per the task, not started by me. I called no Studio MCP tool; everything was read from disk.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (remote-audit 0, exploit-lint 0, content-lint 0, selene 0, stylua 0, schema-guard 0)
- Not a finding, judged because you asked: schema-guard hash ff1fb61c3664db37 -> ac396a5502ad4479 with SCHEMA_VERSION 3. NOT a saved-shape change. The gate hashes the whole text of StatsService.luau (sha256 of the file, first 16 hex characters, comments and test hooks included; schema-guard.mjs:70-71), not the shape. I recomputed both: git show HEAD~1 gives ff1fb61c3664db37 and HEAD gives ac396a5502ad4479. The diff of that file is exactly one hunk of 6 added lines at StatsService.luau:1227-1232, the Studio-only _Test.SaveNow. defaultProfile, normalize, migrate, FIELDS, Pending and SCHEMA_VERSION are untouched, so the version stays 3 correctly. With no baseline snapshot, S2 and S3 cannot fire yet.
- Note for the Game Master, not a defect in this diff: because the hash covers the whole file and dataSchemaFile is StatsService.luau (a 1300-line service, not a pure schema module), once `schema-snapshot` records a baseline, ANY later edit of that file, even a comment, trips S2 (critical) until the version is bumped. Record the baseline at the staged commit (it will include SaveNow, so this change raises nothing), and when you next touch StatsService expect S2; the clean fix is to move the saved shape into its own module and point dataSchemaFile at it.
- remote-audit cannot see Net.Get handlers: confirmed not relevant. I grepped the diff for Net.Get, OnServerEvent, OnServerInvoke, FireServer, FireClient and InvokeServer on every added or removed line: no hits. No remote was added, removed or changed.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: C40 leaves its test picks in the Studio profile, so the look-2 #5 reset is undone by the next harness run
Location: ServerStorage.VoxelTest.MetaHarness:1412-1415 and :1490-1493 (mirror: ServerStorage/VoxelTest/MetaHarness.luau, same lines)
Expected: a harness check leaves the profile as it found it, or the reset does not depend on call order.   Actual: C40 equips Skin_Tan, Hair_ShortBlack, Eyes_Green, Head_Beanie and Cape_Red through CosmeticService._TestEquip, which saves through the real Equipped Set path into the Studio store, and never restores them. The scripter's fix (metaGrant { clearEquipped = true }, "run it last") works once; any later C40 run puts Aiden's test picks back, which is how #5 arose.
Impact: Studio only (store VoxelWarsStats_Studio_v1, see KID SAFETY note below). Aiden's next look in Studio can show the darkest skin or black hair as "the default" again after any full harness run. No player and no live data are affected.
Fix: luau-scripter — in C40, record the worn slots right after `equip` is defined and restore them (memory, character, store) just before the final `return result(`. Two exact-string edits in MetaHarness.
Edit A, current code:
```lua
	local function equip(slot: string, id: string | boolean)
		CosmeticService._TestEquip(p, slot, id)
		task.wait(LOCKER_GAP)
	end
```
Edit A, replacement code:
```lua
	local function equip(slot: string, id: string | boolean)
		CosmeticService._TestEquip(p, slot, id)
		task.wait(LOCKER_GAP)
	end
	-- C40 saves its picks through the real equip path; remember what was worn so the end can put it back.
	local worn: { [string]: string } = {}
	local startProfile = profileOf(p)
	for _, slot in META.Slots do
		local id = if startProfile then startProfile.Equipped[slot] else nil
		worn[slot] = if type(id) == "string" then id else ""
	end
```
Edit B, current code:
```lua
	if indexTotal ~= INDEX_ALL_TOTAL then
		table.insert(fails, "index total " .. indexTotal)
	end
	return result(
```
Edit B, replacement code:
```lua
	if indexTotal ~= INDEX_ALL_TOTAL then
		table.insert(fails, "index total " .. indexTotal)
	end
	-- Put the player's own look back in memory, on the character and in the Studio store.
	local restore: { StatsService.Op } = {}
	for slot, id in worn do
		table.insert(restore, { Op = "Set", Path = "Equipped." .. slot, Value = id })
	end
	StatsService._Test.Grant(p, restore)
	if p.Character and p:GetAttribute("Mode") == nil then
		CosmeticService.Dress(p, p.Character, nil)
	end
	StatsService._Test.SaveNow(p)
	return result(
```
Notes for the scripter: `p` is non-nil at both points (the early `return result(false, "no character")` at line 1410 comes first). The restore sets slots the player already held, so no ownership or validity question arises. The C30 steps (Cape_Red, Title_Rookie) are walkthrough steps, not a CHECKS function, so they still need `metaGrant { clearEquipped = true }` as the last call of a session; keep that line in the walkthrough.

#2 [LOW]: MetaHarness still hard-codes the hat name that Meta.Character.HatName now owns
Location: ServerStorage.VoxelTest.MetaHarness:1451 (mirror: ServerStorage/VoxelTest/MetaHarness.luau:1451)
Expected: the one name lives in Config (look-2 #9 moved CosmeticService, CharacterSkin and MetaUI to it).   Actual: `character:FindFirstChild("Cosmetic_Head")` is the last literal in the place.
Impact: renaming HatName in Config would make C40's "hat height" check fail with no hint why.
Fix: luau-scripter — replace `local hat = character:FindFirstChild("Cosmetic_Head")` with `local hat = character:FindFirstChild(META.Character.HatName)` (META is defined at MetaHarness:52).

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:63; "PurchaseFinished" appears once in the place, in a comment (ReceiptService:10); no client handler fires a remote or grants after a purchase. Nothing in this diff touches purchases (no Receipt, Crate, Policy or Store file changed).
- ProcessReceipt count: 1 assignment, at ServerScriptService.Server.Services.ReceiptService:63 (grep over the mirror; the other hits are comments: ReceiptService.luau:5, Net.luau:23, MetaUI.luau:1089).
- PolicyService: not touched. Paid random is gated at CrateService:113 (`crate.PaidRandom and not PolicyGate.CanBuyRandomItem(player)`) and HubStatusService:78; unchanged.
- Free text between players: none; no TextBox, no FilterStringAsync, no TextChatService anywhere in the mirror. The new ShopLabel text is "ITEM SHOP" or the mode's own label (BedWars passes none), a server constant, never player text.
- Client-supplied amount/reward/position/outcome: none; no handler is in the diff. The shop buy path still takes only an entry id string, validated against the mode catalog, with a rate gap, a state check and a server range check (ShopService.purchase).

VERIFIED CORRECT:
- Security:
  - Item 1, the keeper cannot be attacked, blocked or counted as a participant. Combat_Attack resolves its victim through Participant.FromInstance (Participant.luau:193-204), which accepts a Player or a Model whose server-set numeric BotId names a registered bot (Participant.luau:168-185). The keeper clone has no BotId (the RigTemplate is built by CharacterRig.Build with none, BotService.luau:294-304) and is not a player character, so it resolves to nil. A client cannot add a replicated attribute. The shot path (CombatService.shoot:266-290) raycasts with Exclude {shooter}; BotService.MakeStatic sets CanQuery false on every part of the keeper including its Hitbox, so the ray goes through it, and even a hit would resolve to nil through FromCharacter. The client hover ray (Interact:123-153) also skips it, and its target test needs a Player or a BotId.
  - Item 1, placement: VoxelService.cellOccupiedByCharacter (VoxelService:307-326) Includes only Participant.AllCharacters(), so a keeper never blocks a block placement. The old two-box kiosk did not either (it was not a participant), so this is no regression; a block can be placed inside the keeper's cell, as it could inside the old box.
  - Item 1, movement: MakeStatic sets CanCollide false everywhere, so players and bots walk through him (the known, accepted item). Bots do not path around props (BotNav.CanSee Includes BlockFolder only, BotNav:337-346).
  - Item 2, StatsService._Test.SaveNow and metaGrant: `assertStudio()` asserts Config.IsStudio (= RunService:IsStudio(), Config.luau:12 and 72), so SaveNow throws on a live server. `_Test` is a field of a ServerScriptService module: no remote routes to it (grep of `_Test` outside the harness finds only its definition), clients cannot require server modules, MetaHarness lives in ServerStorage (not replicated), and Main requires it only under `if Config.IsStudio` (Main.server.luau:148-170) while MetaHarness.Init asserts IsStudio again (MetaHarness:152). SaveNow calls the same save(player, session, "refresh") the autosave uses (StatsService:1167); no new write path, so E4 stays clean.
  - Item 2, store separation, read myself: getStore (StatsService:644-659) opens Config.StudioDataStoreName "VoxelWarsStats_Studio_v1" when Config.IsStudio, else Config.DataStoreName "VoxelWarsStats_v1" (Config.luau:76-77). It is the only GetDataStore call in the mirror (grep: StatsService:654). The only other store access is LeaderboardService:68-71, GetOrderedDataStore, which picks LB.StudioStoreNames under the same flag. There is no GetGlobalDataStore and no MemoryStoreService. So no pick written by metaGrant, SaveNow or C40 can reach VoxelWarsStats_v1 or the live boards.
  - Item 2, metaGrant ops: `Set Equipped.<slot> = ""` passes validOp (kind Set, FIELDS.Set holds "Equipped.*", a string value; StatsService:67-90 and :380-398). "" is the canonical empty slot that normalize itself writes (StatsService:321-326). The ten slots are META.Slots, which does not include Class, so the class and owned items stay. The write happens only when clearEquipped or reset is requested.
- Data:
  - No saved-shape change: SCHEMA_VERSION stays 3, MIGRATIONS untouched, no new Set path or field; the hash change is the 6-line SaveNow (see the Foreman section). SaveNow returns false rather than writing when there is no session, no store, Persistent is false or the profile is not loaded (save(), StatsService:792-801), and yields only inside the existing withRetry/UpdateAsync pcall.
  - metaGrant { reset = true } now also clears Equipped in the Studio store; the wallet and level reset stay memory only, which the scripter documents (a zero wallet for the session while the store keeps its balance). Later saves are relative ops, so the zeroed memory profile never overwrites the stored wallet.
- Memory and lifecycle:
  - Item 1, CreateKiosk lifecycle: the rig goes into Arena.PropFolder through match:AddProp (MatchService:298-300) and MatchService.Close destroys Arena.Folder (MatchService:807), which destroys the rig, its ProximityPrompt and its Triggered connection. On the client, AnimationPlayer and CharacterSkin both listen to GetInstanceRemovedSignal(VW_Rig): untrack disconnects every connection and clears the table entry (AnimationPlayer:578-586, CharacterSkin:270-278). No player-keyed table is added.
  - Item 1, tracking is intended and safe: the keeper carries the VW_Rig tag from the clone, so both client modules track it like a hub keeper. AnimationPlayer.updateBase takes `AnimIdle` first (AnimationPlayer:358-363), so a static rig plays Idle and never Fall or Run. The AnimIdle, Look and Shop attributes are all set before the rig is parented, so the first replication already carries them.
  - Item 1, the VW_Rig tag loops: AnimationPlayer, CharacterSkin (both client, both intended) and MetaHarness C39 (MetaHarness:1331-1338, which counts playing server Animator tracks only; the keeper plays none, its pose is client Motor6D writes). Nothing on the server iterates the tag or the PropFolder for rigs: the only PropFolder loop is MurderMystery's gold search (MurderMystery.luau:143-148), which filters BasePart named GoldPickup, and the keeper is a Model in BedWars only.
  - Item 1, kiosk position: Data.Kiosks now holds the HumanoidRootPart position, 3.25 studs above the ground instead of 2.6 (Rig RootSize 2, R6LegLength 2.25, HipHeight 0; Config.luau:121-127). The three users (ShopService.nearKiosk, Commands.nearestKiosk, the BedWars brain `buy`) compare 3D distance to a player or bot root that also sits 3.25 up, so the match is slightly better than before. Ranges unchanged (reach 14 for bots, 20 for the server check, prompt 14).
  - Item 3, CharacterSkin: the ChildAdded and ChildRemoved connections are inserted into entry.Connections, so untrack disconnects them. The handler filters on the hat name before doing anything. queueRepaint repaints only when entry.Built, and the Dirty flag collapses a Dress (remove then add, or attribute plus hat) into one deferred rebuild; a rebuild parents Textures to the body parts, never to the model, so it cannot raise its own ChildAdded: no loop and no storm. A hat that arrives while the rig is stripped (far away) is picked up by paint() when it is built (`model:FindFirstChild(LOOKS.HatName)`, CharacterSkin:135). The hat is a direct child of the character: attachModel parents to `anchor.Parent` (CosmeticService:149) and the fallback to `character` (CosmeticService:190).
  - Item 3, the skip is hair on the Head only: SkinLayout.Region returns nil for Hair on any part but Head (SkinLayout:84-88), so passing Left and Right as skipped faces to paintLayer cannot drop hair or skin anywhere else; Skin, Eyes and the team band take no skip list.
  - Item 3, Locker preview: renderSeenByOthers clones the character with its hat child and calls CharacterSkin.Apply(copy), which runs the same paint(), so the preview follows the rule. watchLook is connected once per character (CharacterAdded plus the existing character, MetaUI:1417-1419); the new ChildAdded and ChildRemoved connections live on that character and die with it. queueLookRefresh is guarded by lookRefreshQueued and by `openPanel == "LockerPanel"`; the clone does not raise events on the original, so there is no refresh loop.
  - Item 4, MatchHud.styleResourceCount: runs inside renderResources, which fires on a change of Iron, Gold, Diamond or Emerald and on mode and bind events (four label writes per call). Assigning an unchanged TextColor3 or MaxTextSize is a no-op in the engine: no relayout, no change event. No other writer touches these labels: TextColor3 appears once in MatchHud (line 290), setText writes only Text, and UI.SnapPixelText returns at once for TextScaled labels (UI:82), which the Count labels are, so the snap cannot fight the UITextSizeConstraint. Hotbar's legacy labels are separate instances, built only when MatchHud fails to bind, and Hotbar's updateCurrency no longer reads the removed Color field (Hotbar:167-178).
  - Item 5, wallet text without "g": nothing reads the wallet text back. grep for Gold.Amount in the mirror, harnesses, ui/ and tools/ finds only the two setText writers (MetaUI:487, :1124) and ui/13-wallet-white.luau, a one-off builder. MetaHarness reads only the NameTag TitleLabel text (C30) and event headers ("days", "ends in"), none of the wallet. fmt is the same function price() already called, so a nil balance behaves as before. price() keeps the "g" for prices and toasts.
  - Item 5, UI.SnapPixelText and PixelTextMax: snapNow stops at the first size above the cap (sizes ascend) and keeps the last that fit; a non-number cap is ignored; GetAttributeChangedSignal is connected once per label under the existing `snapped` guard, and snapNow writes only TextSize, so no loop. MetaUI sets the attribute on the Label child inside the `label:IsA("TextLabel")` branch, and in MetaUI `UI` is `META.UI`, so UI.PixelTextMaxAttribute and UI.ChipTextMax resolve to the new Config rows. The chip labels are TextScaled false (ui/12-fidelity-locker.luau:57), so they are the labels the snap handles.
- Cross-system:
  - CreateKiosk lazy require: the load cycle is real and the fix is correct. Main requires ShopService before BotService (Main.server.luau:35 and 36); BotService requires Bots.Commands (BotService.luau:35), and Commands requires ShopService at its top (Commands.luau:22). A top-level `require(BotService)` in ShopService would be the recursive require that kills the server at boot. Inside CreateKiosk it runs at match build, after Main has loaded everything; `Services = script.Parent` is the same Services folder every other require uses, and a loaded module returns from cache. ShopService is the only lazy require in the place. Modes.BedWars is the only caller (BedWars.luau:170).
  - Rig-template fallback: `BotService.CloneRig() or CharacterRig.Build()` gives a tagged Model either way; MakeStatic then anchors only the root and clears CanCollide, CanQuery and CanTouch on every part (BotService:350-359). CloneRig calls MakeStatic itself, so the second call is a harmless repeat on the clone and is what covers the fallback. The Build() rig has no parent and is never parented anywhere but PropFolder.
  - StandRig placement is the hub's code path: bounding box with the Hitbox, feet on cframe.Position, yaw from the flattened LookVector. BedWars passes CFrame.lookAt(shopPos, facing) with shopPos on top of the ground block and facing at the same height, so the look is horizontal and aimed at the island centre. PivotTo runs on the unparented model before the root is read for Kiosks, so root.Position is the placed position. The Humanoid's role is cosmetic only: the root is anchored, DisplayDistanceType is None.
  - Config rows exist: NpcLooks.Shop (MetaConfig:239), Hub.KeeperIdleClip (:221), Character.HatName, HairHiddenUnderHat, NameTag.TitleColor, UI.PixelTextMaxAttribute, UI.ChipTextMax, MatchHud.ResourceCountColor and ResourceCountMaxText (all in the diff). Nothing reads the old Body or Head parts: grep of the mirror, the harnesses, ui/, tools/ and world/ for Body, Shopkeeper, ShopPrompt, ShopTag, ShopLabel and "PRESS E" finds only ShopService itself. No script read the "Shop" attribute either.
  - Item 6 lighting: LobbyService.applyLighting and applyPostFx read the preset values and write them (LobbyService:253-322); ExposureCompensation goes through setProps(Lighting, postFx.Lighting). The only other mentions of these properties are in MetaConfig, and no script outside MetaConfig holds a copy of the old GoldenHour values (grep for 17.2 finds nothing; the 2.4 hits are unrelated part sizes).
- Conventions: all ten still start with --!strict; no wait(, spawn( or delay( on any added line (diff grep); the new tunables are MetaConfig rows (HatName, HairHiddenUnderHat, TitleColor, PixelTextMaxAttribute, ChipTextMax, ResourceCountColor, ResourceCountMaxText); Instance.new then Parent last in CreateKiosk; the kiosk tag's literals (200x50, 2.2, 60) were already there.
- Not confirmed (a static read cannot see these; each is a playtest step):
  - Server boot and a Bed Wars build: console shows no "[Match] failed to build" (mode.Build runs inside a pcall, MatchService:692, so a CreateKiosk error would abort the build after the first island); then under VoxelArenas.<slot>.Props there are four Shopkeeper models, root Anchored, the other parts unanchored with CanCollide false, tag VW_Rig.
  - ShopPrompt on a CanQuery-false, fully transparent root: it should show and trigger within 14 studs, press E should open Shop_Toggle, and the bot wool buy should still report "Buy|ok|wool". The hub keepers have no prompt of their own (their prompts are on HubStation parts), so this combination has no precedent in the place.
  - Keeper pose: AnimationPlayer.DebugState shows base "Idle" for the Shopkeeper; he faces the island centre; his feet touch the ground block; skin Skin_Tan, hair Hair_CurlyBlack, eyes Eyes_Hazel paint within 120 studs.
  - Count labels at MaxTextSize 24: TextScaled fits both axes, and the Count label's height is not in any file (scale sized, ui/08-matchhud.luau:81), so whether 24 is reachable depends on a label height this read could not see. Read TextBounds and TextSize on Iron.Count for 1, 2 and 3 digits in play. The three-digit softness is accepted.
  - Chips at 16 px including phone size; Head tab chips use the Label child (the TextButton fallback branch at MetaUI:653 sets no cap, but the shipped GUI always has the Label).
  - Hair wedge gone under a hat; hat on and off repaints; Locker preview agrees; white title on the name tag.
  - metaGrant { clearEquipped = true } has never executed: run it with execute_luau datamodel_type "Server" in a play session (`return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("metaGrant", { clearEquipped = true })`) and expect ok=true, saved=true, every slot "" in `equipped`.
  - Studio Script Analysis may flag the lazy require at ShopService:69 as a cyclic module dependency (the checker follows requires inside functions). Runtime is unaffected; if the warning bothers, the alternative is to pass BotService into ShopService.Init from Main, which already holds both.
  - No Luau type-checker ran (the scripter says so too); the gate's Selene and StyLua passes are the only static proof.

WAITING ON AIDEN:
- None. Nothing in this diff changes saved data, prices, paid random items or free text. (The questionnaire and pricing entries already open for VoxelWars are unchanged by this change set.)

FIX ORDER: #1, then #2 (independent, both in MetaHarness; apply in one pass). Neither blocks PASS.

VERDICT: PASS
