=== REVIEW REPORT ===
Cycle: not given (workflow run: Release 2 "Wardrobe", Slice 10, spec step A5 code review, harness scope)
Studio: not used (read-only run on the committed mirror at 154cc85e, equal to Studio by hash per the task; place "VoxelWars", placeId 102398406188704)
Report path: not written (the task makes this run read-only; the report is returned through StructuredOutput)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decisions 1-23; Harness :424-450; Checks :546-598; walkthrough :746-797; Risk Areas :798-851)
Task: A5 review, harness scope: WearHarness, WearHarnessMarks, WardrobeHarness, KitArtHarness, GearHarness, MetaHarness, WardrobeProbe, CutsceneProbe; stage reports luau-scripter-s10-a4-4 and -5, every deviation judged
Scope: MEDIUM. I read WearHarness (1058 lines) and WearHarnessMarks (909) in full. In the other 6 files I read every diff hunk from 69653079 to 154cc85e, plus the functions those hunks sit in or call: WardrobeProbe :860-1060 and :1478-2371; KitArtHarness t130Begin/t130End/wornFault/templatesMark/c114Kit; WardrobeHarness parityServer/wornFaults/allMarks; MetaHarness metaGrant/snapshot/restore/clientEvidence/C40/Init. About 3,900 lines in all. I checked 24 integration points: KitArt.Validate; StatsService._Test (Migrate, Grant) and Result; MatchEvents; CosmeticService equip/_TestEquip/Dress; MatchService Start/SpawnPlayer; BedWars.Respawn; ClassService dressSpawned; LoadoutService; CharacterService.Spawn; BotHarness start/Extend; AnimationPlayer AttachPreview/DebugWear/overrides/wearView/applyCapeRows/applyOutfitCull; CharacterSkin.Apply; Icon3D Release/Destroying/_SetBackOutSlots; Wear.Worn/_SetOutfitInMatch; Main.server harness gate; MetaUI probe gate; the Theme switch lines; the Config rows; the MetaConfig chest Head rows; the three wear manifests. Out of scope: the game-side A4 code (Wear, AnimationPlayer, WardrobeStage and the rest; other scopes), world/46a, 46, 48 and the Python tools.
Completeness: GAP: the unchanged parts of WardrobeProbe (:1-859, :1061-1477), MetaHarness (all but the hunks and the functions named), KitArtHarness, WardrobeHarness, GearHarness and CutsceneProbe were not re-read, because the diff is the change set. Every changed line was read.
Play session: none (no Studio call made)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (remote-audit, exploit-lint, content-lint, schema-guard v3 hash ac396a5502ad4479 unchanged, selene, stylua)

ISSUES: 6 (CRITICAL 0, HIGH 0, MEDIUM 3, LOW 3)
Code note: the mirror indents with tabs. The blocks below show each tab as 4 spaces. Locate each block by its first distinctive line without its leading whitespace, and let StyLua re-indent.

#1 [MEDIUM]: C152 Context can read the hub character instead of a match life (the Any control and Duels none)
Location: ServerStorage.VoxelTest.WearHarness:569-609, :114, after :519-523   (mirror: T-Interactive/games/voxelwars/src-mirror/ServerStorage/VoxelTest/WearHarness.luau:569)
Expected: spec Checks :560. The control (_SetOutfitInMatch("Any"): worn as the Brawler) and "Harness Duels: none" must both be read on a life that the harness match spawned.
Actual: r.control polls outfitOn(p.Character) as soon as api.start returns, and these steps lead to a wrong read:
- BotHarness.start returns once the match State is "Playing".
- MatchService.Start sets "Playing" right after task.spawn(mode.Respawn, ...) (MatchService.luau:770-778). Its Player:LoadCharacter (CharacterService.luau:146) can still be yielding at that point.
- Until it finishes, p.Character is the hub character, which wears the Knight outfit (the hub always shows it: contextMark :557-562).
- So the control can read true from the hub before any match life exists. Then _SetOutfitInMatch(nil) lands before the real spawn's Dress.
- Duels none (`alive(p) and not outfitOn(p.Character)` after DUELS_SETTLE) has no witness that it read a dressed match life.
- The Knight reading is safe, because class gear comes only from the Spawned listener (ClassService.luau:278-287).
Impact: Studio harness only. Context's control can count as "failed as expected" without the Any rule ever reaching a match spawn. The Brawler-none reading can then land on the first match life (already under nil) instead of a respawn. So a broken OwnClass wiring in Match.SpawnPlayer could pass C152. Not confirmed statically: whether LoadCharacter swaps the character before its yield. The fix removes the dependency, and B3's Context evidence shows the result.
Fix: luau-scripter — add startLife, which keeps the character p holds when Match.SpawnPlayer fires MatchEvents "Spawned" (that fires after Dress and the class gear). Read every Context match reading on that life, and delete DUELS_SETTLE.
Current code (:114):
```lua
local DUELS_SETTLE = 1
```
Current code (:569-609):
```lua
    local ok, err = pcall(function()
        -- The control first: a Bed Wars as the Brawler under the "Any" rule wears the Knight's outfit.
        Wear._SetOutfitInMatch(RULE_ANY)
        local match, why = startMatch(p, "BedWars")
        r.brawlerStart = why or "ok"
        r.control = match ~= nil
            and waitFor(SPAWN_WAIT, function()
                return outfitOn(p.Character)
            end)
        Wear._SetOutfitInMatch(nil)
        -- The real rule: after a death the Brawler's next life wears none.
        r.brawlerNone = match ~= nil
            and respawned(p, function(character: Model): boolean
                return character:FindFirstChild(HAT_NAME) ~= nil and not outfitOn(character)
            end)
        closeMatch(match)
        -- As the Knight: worn, its gear over it, no head piece under the hat; and again after a death.
        grant(p, { { Op = "Set", Path = "Equipped.Class", Value = IDS.OutfitClass } })
        match, why = startMatch(p, "BedWars")
        r.knightStart = why or "ok"
        r.knight = match ~= nil
            and waitFor(SPAWN_WAIT, function()
                return outfitOn(p.Character) and gearFaults(p.Character, IDS.OutfitClass) == ""
            end)
        r.knightGear = gearFaults(p.Character, IDS.OutfitClass)
        local character = p.Character
        r.hatOverHead = character ~= nil and character:FindFirstChild(HAT_NAME) ~= nil
        r.knightRespawn = match ~= nil
            and respawned(p, function(life: Model): boolean
                return outfitOn(life)
            end)
        closeMatch(match)
        -- A mode without classes.
        match, why = startMatch(p, "Duels")
        r.duelsStart = why or "ok"
        if match then
            task.wait(DUELS_SETTLE)
        end
        r.duelsNone = match ~= nil and alive(p) and not outfitOn(p.Character)
        closeMatch(match)
    end)
```
Replacement code (delete line :114; insert startLife right after closeMatch; replace the pcall block):
```lua
-- Starts `mode` and waits for the first life it spawns for `p`: the character p holds when Match.SpawnPlayer fires
-- MatchEvents "Spawned", after CosmeticService.Dress with this life's wear context and ClassService's gear. Nil when
-- no life came, so no reading is taken from the hub character a start can still leave in place.
local function startLife(p: Player, mode: string): (any, Model?, string?)
    local life: Model? = nil
    local disconnect = Marks.Live().MatchEvents.Connect("Spawned", function(e: { [string]: any })
        if life == nil and e.participant == p then
            life = p.Character
        end
    end)
    local started, match, why = pcall(startMatch, p, mode)
    if started and match then
        waitFor(SPAWN_WAIT, function(): boolean
            return life ~= nil
        end)
    end
    disconnect()
    if not started then
        error(match, 0)
    end
    return match, life, why
end
```
```lua
    local ok, err = pcall(function()
        -- The control first: a Bed Wars life as the Brawler under the "Any" rule wears the Knight's outfit.
        Wear._SetOutfitInMatch(RULE_ANY)
        local match, life, why = startLife(p, "BedWars")
        r.brawlerStart = why or "ok"
        r.control = life ~= nil and outfitOn(life)
        Wear._SetOutfitInMatch(nil)
        -- The real rule: after a death the Brawler's next life wears none.
        r.brawlerNone = life ~= nil
            and respawned(p, function(character: Model): boolean
                return character:FindFirstChild(HAT_NAME) ~= nil and not outfitOn(character)
            end)
        closeMatch(match)
        -- As the Knight: worn, its gear over it, no head piece under the hat; and again after a death.
        grant(p, { { Op = "Set", Path = "Equipped.Class", Value = IDS.OutfitClass } })
        match, life, why = startLife(p, "BedWars")
        r.knightStart = why or "ok"
        local knightLife = life
        r.knight = knightLife ~= nil
            and waitFor(SPAWN_WAIT, function(): boolean
                return outfitOn(knightLife) and gearFaults(knightLife, IDS.OutfitClass) == ""
            end)
        r.knightGear = gearFaults(knightLife, IDS.OutfitClass)
        r.hatOverHead = knightLife ~= nil and knightLife:FindFirstChild(HAT_NAME) ~= nil
        r.knightRespawn = knightLife ~= nil
            and respawned(p, function(nextLife: Model): boolean
                return outfitOn(nextLife)
            end)
        closeMatch(match)
        -- A mode without classes: its first life is dressed (the hat is on) and wears no outfit.
        match, life, why = startLife(p, "Duels")
        r.duelsStart = why or "ok"
        local duelsLife = life
        r.duelsNone = duelsLife ~= nil
            and duelsLife:FindFirstChild(HAT_NAME) ~= nil
            and not outfitOn(duelsLife)
        closeMatch(match)
    end)
```

#2 [MEDIUM]: t152Begin's decision-22 refusal counts ids it is about to own, so it can fail after the snapshot and the grants
Location: ServerStorage.VoxelTest.WearHarness:209-223, :664-666, :727-729   (mirror: .../VoxelTest/WearHarness.luau:209)
Expected: decision 22 (spec :208) and this file's header (:11-12, "Refuses, changing nothing"). t152Begin returns ok = false, changing nothing, unless a chest Head row and Outfit_Brawler_ScrappersGi stay unowned through the session.
Actual: the pre-check takes the first unowned chest Head row. That can be Head_Beanie, Head_Crown or Head_FlameHalo (chest rows, MetaConfig.luau:1538-1568), and all three are in GRANTS (:78-86). If the player owns Head_PumpkinHat and Head_KnightHelm, the pre-check passes and then:
- the snapshot is taken;
- the session opens;
- the grants land.
Only the post-check (:723-726) then returns ok = false, and the result does not say that t152End must restore.
Impact: Studio test profile drift (R21). The walkthrough's "Abort if t152Begin returns ok false" (spec :794) leaves the grants and the kept Studio-store snapshot in place, so the next t152Begin refuses with "a snapshot is already kept".
Fix: luau-scripter — skip the ids GRANTS will own in the pre-check, and name t152End in the result of a begin that has already changed the profile.
Current code (:209-223):
```lua
-- A Head row a chest can drop that this player does not own (C133's locked try-on uses one).
local function lockedChestHead(profile: any): string?
    for _, row in COS.List do
        if
            row.Slot == "Head"
            and not row.Free
            and not row.ProductOnly
            and #(row.Crates or {}) > 0
            and profile.Owned.Cosmetics[row.Id] ~= true
        then
            return row.Id
        end
    end
    return nil
end
```
Replacement code:
```lua
-- A Head row a chest can drop that this player does not own and `skip` does not name (C133's locked try-on uses
-- one). t152Begin skips the ids GRANTS will own, so its refusal reads what stays unowned through the session.
local function lockedChestHead(profile: any, skip: { [string]: boolean }?): string?
    for _, row in COS.List do
        if
            row.Slot == "Head"
            and not row.Free
            and not row.ProductOnly
            and #(row.Crates or {}) > 0
            and profile.Owned.Cosmetics[row.Id] ~= true
            and not (skip and skip[row.Id])
        then
            return row.Id
        end
    end
    return nil
end
```
Current code (:664-666):
```lua
    -- Decision 22: refuse before anything changes.
    local lockedHead = lockedChestHead(profile)
    local unowned = profile.Owned.Cosmetics[IDS.Unowned] ~= true
```
Replacement code:
```lua
    -- Decision 22: refuse before anything changes, counting only what stays unowned once GRANTS are owned.
    local granting: { [string]: boolean } = {}
    if not stills then
        for _, id in GRANTS do
            granting[id] = true
        end
    end
    local lockedHead = lockedChestHead(profile, granting)
    local unowned = profile.Owned.Cosmetics[IDS.Unowned] ~= true
```
Current code (:727-729):
```lua
    return {
        ok = #faults == 0 and stillLocked,
        stills = stills,
```
Replacement code:
```lua
    local ok = #faults == 0 and stillLocked
    return {
        ok = ok,
        -- From the snapshot on the session is open: a begin that failed here is undone by t152End.
        error = if ok then nil else "t152Begin changed the profile: run t152End to restore it",
        stills = stills,
```

#3 [MEDIUM]: C130 WearOnly's new outfit reading never runs on the walkthrough
Location: ServerStorage.VoxelTest.KitArtHarness:84-85, :1200-1207, :1305-1315 (wornFault :843-846, wearOnlyMark :893)   (mirror: .../VoxelTest/KitArtHarness.luau:1200)
Expected: spec :575 says "WearOnly: adds the worn outfit". Walkthrough step 11 runs check C130 after t152End.
Actual: wornFault returns nil when Equipped.Outfit is "" (A4-4 deviation 8), and nothing in C130's run wears an outfit:
- t130Begin only owns REAL_HAT and REAL_CAPE.
- t152End's restore returns the profile to its pre-C152 state, which owns and wears no class outfit.
So the mark passes with "outfit none".
Impact: C130 8/8 is recorded without ever exercising the Slice 10 outfit reading.
Verification: the B3 C130 evidence must start "outfit Outfit_Knight_SquiresGambeson". Rollback and C130Worn now see one more worn kit Model; read both in the same run.
Fix: luau-scripter — while Meta.Slots has Outfit, t130Begin saves Equipped.Outfit and wears the Knight outfit by a Set op (never an Own, which is a permanent union). t130End puts the saved value back.
Current code (:84-85):
```lua
local REAL_HAT = "Head_Beanie"
local REAL_CAPE = "Cape_Red"
```
Replacement code:
```lua
local REAL_HAT = "Head_Beanie"
local REAL_CAPE = "Cape_Red"
local REAL_OUTFIT = "Outfit_Knight_SquiresGambeson" -- WearOnly's worn outfit (Slice 10): worn by a Set, never owned
```
Current code (:1200-1207):
```lua
    if saved.Head == nil then
        saved.Head = profile.Equipped.Head or ""
        saved.Cape = profile.Equipped.Cape or ""
    end
    deps.StatsService._Test.Grant(p, {
        { Op = "Own", Set = "Cosmetics", Id = REAL_HAT },
        { Op = "Own", Set = "Cosmetics", Id = REAL_CAPE },
    })
```
Replacement code:
```lua
    local outfitSlot = table.find(META.Slots, OUTFIT_SLOT) ~= nil
    if saved.Head == nil then
        saved.Head = profile.Equipped.Head or ""
        saved.Cape = profile.Equipped.Cape or ""
        if outfitSlot then
            saved.Outfit = profile.Equipped.Outfit or ""
        end
    end
    local ops: { any } = {
        { Op = "Own", Set = "Cosmetics", Id = REAL_HAT },
        { Op = "Own", Set = "Cosmetics", Id = REAL_CAPE },
    }
    -- Slice 10: WearOnly reads the worn outfit, so one is worn (a Set: nothing is owned); t130End puts it back.
    if outfitSlot then
        table.insert(ops, { Op = "Set", Path = "Equipped." .. OUTFIT_SLOT, Value = REAL_OUTFIT })
    end
    deps.StatsService._Test.Grant(p, ops)
    if outfitSlot and p.Character and inHub(p) then
        deps.CosmeticService.Dress(p, p.Character, nil)
    end
```
Current code (:1305-1309):
```lua
    if p and saved.Head ~= nil then
        deps.StatsService._Test.Grant(p, {
            { Op = "Set", Path = "Equipped.Head", Value = saved.Head },
            { Op = "Set", Path = "Equipped.Cape", Value = saved.Cape or "" },
        })
```
Replacement code:
```lua
    if p and saved.Head ~= nil then
        local ops: { any } = {
            { Op = "Set", Path = "Equipped.Head", Value = saved.Head },
            { Op = "Set", Path = "Equipped.Cape", Value = saved.Cape or "" },
        }
        if saved.Outfit ~= nil then
            table.insert(ops, { Op = "Set", Path = "Equipped." .. OUTFIT_SLOT, Value = saved.Outfit })
        end
        deps.StatsService._Test.Grant(p, ops)
```
Current code (:1315):
```lua
        restored = { Head = saved.Head, Cape = saved.Cape }
```
Replacement code:
```lua
        restored = { Head = saved.Head, Cape = saved.Cape, Outfit = saved.Outfit }
```

#4 [LOW]: C133 KitOnly's client-only DevSale flag is not put back if the pass errors
Location: StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe:917-954   (mirror: .../Controllers/WardrobeProbe.luau:917)
Expected: no leaked DevSale or other attributes. The flag goes back on every exit.
Actual: player:SetAttribute(devSale, true) is restored only on the normal path. An error in act or kitPiece reaches run()'s pcall (:2344) with the flag still true on this client.
Impact: Studio only. After a failed KitOnly, this client's room keeps showing Kit outfits as on sale, and KitProbe's flag reading (KitProbe.luau:178) skews C150 until a server write or a rejoin.
Fix: luau-scripter — run each slot's pass in a pcall, restore the flag, then re-raise.
Current code (:917-954):
```lua
    local worn: { [string]: boolean } = {}
    local all = true
    local devSale = META.ClassKits.DevSaleAttribute
    for _, slot in { "Head", "Cape", "Outfit" } do
        -- A Kit outfit shows in the room only to an owner or under the Studio DevSale flag: with no Outfit row
        -- showing, the flag goes on for this pass, on this client only, and back as it was after.
        local wasDevSale = player:GetAttribute(devSale)
        local forced = false
        if slot == "Outfit" then
            forced = true
            for _, row in COS.List do
                if row.Slot == slot and ClassKits.ShowsInRoom(row, view(), flags()) then
                    forced = false
                    break
                end
            end
        end
        if forced then
            player:SetAttribute(devSale, true)
            task.wait(TRY_WAIT)
        end
        act("Chip", slot)
        task.wait(TRY_WAIT)
        for _, row in COS.List do
            if row.Slot == slot and ClassKits.ShowsInRoom(row, view(), flags()) then
                act("Card", row.Id)
                task.wait(TRY_WAIT)
                local ok = kitPiece(slot, row.Id)
                worn[row.Id] = ok
                all = all and ok
            end
        end
        act("TrayRemove", slot)
        if forced then
            player:SetAttribute(devSale, wasDevSale)
            task.wait(TRY_WAIT)
        end
    end
```
Replacement code:
```lua
    local worn: { [string]: boolean } = {}
    local all = true
    local devSale = META.ClassKits.DevSaleAttribute
    for _, slot in { "Head", "Cape", "Outfit" } do
        -- A Kit outfit shows in the room only to an owner or under the Studio DevSale flag: with no Outfit row
        -- showing, the flag goes on for this pass, on this client only, and back as it was after (an error too).
        local wasDevSale = player:GetAttribute(devSale)
        local forced = false
        if slot == "Outfit" then
            forced = true
            for _, row in COS.List do
                if row.Slot == slot and ClassKits.ShowsInRoom(row, view(), flags()) then
                    forced = false
                    break
                end
            end
        end
        if forced then
            player:SetAttribute(devSale, true)
            task.wait(TRY_WAIT)
        end
        local passed, passError = pcall(function()
            act("Chip", slot)
            task.wait(TRY_WAIT)
            for _, row in COS.List do
                if row.Slot == slot and ClassKits.ShowsInRoom(row, view(), flags()) then
                    act("Card", row.Id)
                    task.wait(TRY_WAIT)
                    local ok = kitPiece(slot, row.Id)
                    worn[row.Id] = ok
                    all = all and ok
                end
            end
            act("TrayRemove", slot)
        end)
        if forced then
            player:SetAttribute(devSale, wasDevSale)
            task.wait(TRY_WAIT)
        end
        if not passed then
            error(passError, 0)
        end
    end
```

#5 [LOW]: t152End after a lost session reports ok false although it restored the kept snapshot
Location: ServerStorage.VoxelTest.WearHarness:983-991   (mirror: .../VoxelTest/WearHarness.luau:983)
Expected: the R21 recovery path is readable. After a play session stops mid-C152, the Studio-store snapshot (MetaHarness :297-347) is put back by t152End in the next session, and the result says so.
Actual: in a new server the session is nil, so restored is false and ok is false. The result still reads restore "ok".
Impact: an operator following "Expect the snapshot restored" sees a failure after a successful recovery, and may retry or abort.
Fix: luau-scripter — report recovered.
Current code (:983-991):
```lua
    local restored = restore.ok == true and open ~= nil and #differences == 0
    if restored then
        session = nil
    end
    local n = tally()
    markBaseline()
    return {
        ok = restored and left == 0,
        restored = restored,
```
Replacement code:
```lua
    local restored = restore.ok == true and open ~= nil and #differences == 0
    if restored then
        session = nil
    end
    -- No session in this server (a play session stopped mid-C152): the snapshot kept in the Studio store went back.
    local recovered = open == nil and restore.ok == true
    local n = tally()
    markBaseline()
    return {
        ok = (restored or recovered) and left == 0,
        restored = restored,
        recovered = recovered,
```

#6 [LOW]: MANIFEST_MESHES is a second copy of the manifests' mesh list, and its comment names a world/48 table that does not exist yet
Location: ServerStorage.VoxelTest.WearHarnessMarks:73-75 (list :75-242)   (mirror: .../VoxelTest/WearHarnessMarks.luau:73)
Expected: one source of truth (buglist R2-S10-MESHLIST). Actual: 166 names, equal to the three manifests' pieces[].meshes in order (an extracted diff gives 0 lines). world/48_kit_verify.luau still has EXPECTED_PARTS = 108 (:78) and no EXPECTED_MESHES (A4 step 14 is still pending).
Impact: none today. A renamed mesh in a D4 redo would drift Leftovers' count and its control.
Fix: luau-scripter — have make_filing --check compare MANIFEST_MESHES with the manifests and 48's EXPECTED_MESHES (A3 / A4 step 14), and reword the comment to "world/48's EXPECTED_MESHES once A4 step 14 regenerates it".

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82, untouched. The harness's Own ops are Studio _Test.Grant calls, taken back at t152End. No purchase-finished handler was added.
- ProcessReceipt count: 1 at ReceiptService:82.
- PolicyService: not applicable. No paid random item or trade is touched, and the 16 SLICE10_WEAR rows are Crates NONE.
- Free text between players: none. No TextBox in the change; WardrobeProbe creates only a ScreenGui and ImageLabels (c152Cards).
- Client-supplied amount/reward/position/outcome: none. No remote was added. The client readings only report to the Studio harness, which judges them. The client-local DevSale flag changes only that client's room; the server's ClassKitService reads its own copy (ClassKitService.luau:75).

VERIFIED CORRECT:
- Security / publish safety:
  - Main.server.luau:207-228 requires BotHarness and MetaHarness only under Config.IsStudio.
  - MetaHarness loads WearHarness in a pcall, FindFirstChild-guarded (:4215-4226).
  - WearHarness.Init asserts Config.IsStudio and VoxelTest (:1034-1037) and returns before registering anything while Theme.KitArt is off (:1040-1042).
  - WearHarnessMarks is required only by WearHarness (:49-54).
  - MetaUI requires WardrobeProbe and CutsceneProbe only under Config.IsStudio (MetaUI.luau:2736, :2762); MetaUI is unchanged.
  - WardrobeProbe adds no top-level require: AnimationPlayer, RewardFx, CharacterSkin and Icon3D are required inside the readings, so the client load order is unchanged.
  - Theme.luau:25 `KIT_ART_ENABLED = IS_STUDIO` and :28 `WARDROBE_ENABLED = IS_STUDIO` are untouched. StatsService is 40407 bytes, with no diff.
  - No remote added. Equip drives the real Locker_Equip path through _TestEquip (asserts IsStudio, CosmeticService.luau:549-552; Guard, type, existence and ownership checks unchanged, :504-546).
  - Every Studio override asserts Config.IsStudio and is reset with nil on the normal and the error path: Wear._SetOutfitInMatch (Wear.luau:520-527; WearHarness :578, :610, :970), AnimationPlayer._SetCapeIdle and _SetMythicRange (:2147-2161; after each pcall), Icon3D._SetBackOutSlots (:802-803; after the pcall), UIKit._SetPhone (after the pcall).
- Data (decision 22):
  - t152Begin takes metaGrant { snapshot = true }, which is kept in memory and in the Studio store and refuses a second snapshot (MetaHarness :332-347).
  - t152End goes back to the hub, removes and counts the probes, restores in the hub (:349-389), then compares Owned.Cosmetics, Owned.Classes and every Equipped slot with its own copy (keptFaults :172-207). It keeps the session open on any difference.
  - The only Own ops are GRANTS (exactly the spec's 7 ids, :78-86), the Knight class, and Equip's control Own of ScrappersGi. Everything else is a Set.
  - Stills mode equips only through metaGrant's wear (Set ops, MetaHarness :432-439), and t152Server refuses a stills session (:889-891).
  - Schema uses _Test.Migrate, which deep-copies (StatsService.luau:1191-1194), so "other Equipped keys unchanged" is a real comparison. c114Kit's outfitSchema is pcall-wrapped.
  - Equip's refusal capture is synchronous (StatsService.Result to MatchEvents.Fire, :1109-1115 and MatchEvents.luau:44-55), and the listener is disconnected after the pcall.
- Memory and lifecycle:
  - removeProbes sweeps the Workspace by the WearProbe attribute and the WearProbe_ name, at t152Begin (stale probes) and at t152End, then counts 0. dressRig marks every worn Model and ClassGear piece.
  - Scratch rigs are destroyed: HingeServer :722-726, both c152Hinge rigs, the c152Hair rig, and the c152Cards gui on the error path too.
  - AnimationPlayer untracks a preview on Destroying (:1880-1882), Icon3D releases on host.Destroying (:454), and CharacterSkin.Apply keeps no state (:336-338).
  - The camera's RenderStepped hold is disconnected after each pcall (holdCamera(nil)).
  - The Leftovers and Final control folders are destroyed before the real reading.
- Cross-system:
  - Every mark runs its control first, except Equip (accepted below): Final, Hinge (server and client), Mythic (client), Hair, Schema, Cards, Cull, Leftovers, and Context (#1 fixes its reading).
  - The Hinge server frame and boxIn equal KitArt.Validate's (KitArt.luau:258-268, :450-452).
  - Hinge client bands match the spec: walk 20±4, run 60±6, bottom row w5·(want±band), stop in (-8, 0), idle peak-to-peak ≥ IdleDeg and |θ| ≤ IdleDeg + 1. The weights are computed from KitHinge depths independently of AnimationPlayer.
  - Mythic: spin 360·3/KitSpinSeconds ±6; Flame span ≥ 0.25 with the size ratio at ScaleMin/ScaleMax ±0.01; Starfall lag (n−1)·PhaseStep·Seconds ±0.1, taken mod Seconds; Void span ≥ 0.4. The control _SetMythicRange(0) reads every part at rest.
  - Cull: 100 studs reads 1, 60 reads 0, the local rig reads 0; the control is _SetPhone(false), and each reading waits two scan periods (refreshWearFlags :1153-1159).
  - Cards: dot > 0, and all 8 corners checked against the vertical FOV and the viewport aspect.
  - MANIFEST_MESHES equals the manifests.
  - clientEvidence accepts any id whose JSON carries it (MetaHarness :2924-2935), and WardrobeProbe.run stamps the id.
  - api.metaGrant and api.start resolve at call time on BotHarness's shared handlers table.
  - GearHarness's wantAtlas is the spec line verbatim, and the c114Gear rule is untouched.
  - CutsceneProbe's atlas evidence adds only v6.
  - WardrobeHarness Parity: PARITY_SLOTS drive Set+undo, and motionFaults compares Wear.Worn Hinges and Spin (Wear.luau:476-501) in the real reading only. KitOnly coverage counts real.worn by Cosmetics slot.
  - MetaHarness's metaGrant clearEquipped (:409-414) and C40 (:1641-1644) are Outfit-safe without an edit (StatsService FIELDS `Equipped.*`, :87).
- Conventions: --!strict on line 1 everywhere; task.* only; no wait, spawn or delay; test bands are named constants; Instance.new, then Parent last.
- Not confirmed:
  - The strict type check: no analyzer here; Script Analysis in B3.
  - Every mark and control at runtime (B3), especially:
    - Context's spawn timing (#1);
    - Hinge on the town character's velocity path (only the preview path runs the bands; the W7 hub walk shows it);
    - WardrobeStage's clone building the same CapeRow and HatSpin motors as the server (C133 Parity in B3);
    - the C130 side effects of #3 (Rollback, C130Worn).
  - On v1 stand-ins C152 reads Hinge, Mythic and Leftovers as failed until 46a v2 runs (A4-5 ISSUES #1).
  - The world/48 regeneration (A4 step 14) is outside this scope.

WAITING ON AIDEN:
- None (harness only. The schema flag for Equipped.Outfit under v3 is the spec's own ask, filed by the Game Master at A7.)

FIX ORDER: write #1, #2 and #5 together in WearHarness (one write); then #3 (KitArtHarness); then #4 (WardrobeProbe); then #6 with make_filing --check (A3 / A4 step 14). Re-mirror, run mirror-gate, then re-review.

VERDICT: NEEDS FIXES

---
GAME MASTER: ADVERSARIAL VERIFICATION (workflow wf_dd0414cf-b1f, 2 luau-reviewer skeptics per MEDIUM+ finding)

#2 [MEDIUM] t152Begin's decision-22 refusal counts ids it is about to own, so it can fail after snapshot and grants: CONFIRMED
- skeptic 1: refuted=false severityIfReal=MEDIUM replacementOk=true
  The defect is real, and the current Studio profile probably triggers it.
  
  1. Which rows count. lockedChestHead (WearHarness.luau:210-223) returns the first Head row in COS.List that is not Free, not ProductOnly, has Crates and is unowned. In MetaConfig.luau:1529-1568 those rows are, in order, Head_PumpkinHat (W), Head_Beanie (W), Head_KnightHelm (WG), Head_Crown (G) and Head_FlameHalo (G). Head_ChampionHat is ProductOnly, and the Slice 10 rows have Crates NONE, so neither counts. Three of the five (Beanie, Crown, FlameHalo) are in GRANTS (:78-86).
  
  2. What t152Begin does. The pre-check at :665-674 never excludes GRANTS. On a profile where only GRANTS rows are unowned, it passes, and then each of these runs before the post-check:
     - metaGrant { snapshot = true } (:675). This persists the snapshot to the Studio store under SNAPSHOT_KEY_PREFIX (MetaHarness.luau:331-345).
     - `session` is set (:679).
     - _Test.Grant owns the GRANTS ids, sets Equipped.Cape and Equipped.Outfit, and Dress runs (:695-707).
     - The probe rigs are built (:708-720).
     Only then does the post-check at :723-726 make stillLocked false. The function returns ok = false with no `error` field and `faults` empty, so nothing points to t152End. That breaks the header's "Refuses, changing nothing" (:11-12), the code's own comment "Decision 22: refuse before anything changes" (:664), and decision 22's hygiene intent (spec :204-208).
  
  3. Why it likely fires now. computer-player-2a.md:23, computer-player-2a-rerun.md:23 and luau-scripter-k2-play.md:61 (2026-11-12) show t133Begin's lockedHead = Head_FlameHalo, and 2a-part2.md:214 says Aiden's account owns Head_Crown. t133Begin's loop (WardrobeHarness.luau:1223-1234) uses the same List order, so PumpkinHat, Beanie, KnightHelm and Crown are owned. Own ops are a permanent union, so this has not changed. FlameHalo is the only unowned chest Head row, and it is in GRANTS. Walkthrough step 3 (spec :768) will therefore take the snapshot and grant, then return ok = false. The walkthrough's "Abort if t152Begin returns ok false" (:794) leaves the grants and the stored snapshot behind.
  
  Severity: MEDIUM is right. The harness is Studio-only with no live path, and it is recoverable: t152End calls metaGrant restore even when no session is open (:967-975). But it is wrong behaviour, not cosmetic, and it is likely to fire.
  
  One inaccuracy in the finding's impact text. The next t152Begin does not refuse with "a snapshot is already kept":
     - in the same play session it refuses with "a C152 session is open: t152End first" (:656-658);
     - in a new play session the decision-22 pre-check refuses first, because all five rows are then owned.
  The drift and the kept snapshot are real either way.
  replacement note: The replacement is correct and complete.
  
  What it changes:
  - The optional `skip` parameter and the `not (skip and skip[row.Id])` condition are clean under --!strict.
  - `granting` is filled from GRANTS only when not stills. That is right, because the stills path uses metaGrant's wear, which only Sets Equipped and owns nothing (MetaHarness.luau:429-434).
  - With the skip, a row that passes the pre-check cannot be owned by the grants, so the post-check fails only on real faults.
  - The new `error` string on a post-snapshot failure correctly names t152End, which works in every case.
  - The code is under ServerStorage.VoxelTest, which is Studio-only, so live behaviour, the gating, StatsService and the schema are untouched.
  
  What it leaves open: on the current Studio profile, where FlameHalo is the only unowned chest Head row and it is in GRANTS, the fixed t152Begin will refuse cleanly at walkthrough step 3, so C152 still cannot run. That is a decision-22 / spec gap (route it to the architect or the Game Master). For example, require an unowned chest Head row outside GRANTS, or drop the in-session chest-Head requirement, since C133 runs only after t152End's restore. It is not a defect in this fix.
- skeptic 2: refuted=false severityIfReal=MEDIUM replacementOk=true
  The defect is real. On the current Studio profile it is not just possible: it is what will happen.
  
  Code at 154cc85e:
  - lockedChestHead (WearHarness.luau:210-222) returns the first Head row in COS.List order that is not Free, not ProductOnly, has a crate and is unowned.
  - The rows that qualify are Head_PumpkinHat, Head_Beanie, Head_KnightHelm, Head_Crown and Head_FlameHalo (MetaConfig.luau:1530-1568). Head_ChampionHat is ProductOnly, and the Slice 10 rows have Crates NONE (MetaConfig.luau:2088-2096).
  - GRANTS (:78-86) owns Beanie, Crown and FlameHalo. So after the grants, a chest Head row stays locked only if PumpkinHat or KnightHelm is unowned.
  - The pre-check (:665-666) does not exclude GRANTS. The order is:
    1. The snapshot is taken (:676). MetaHarness takeSnapshot (MetaHarness.luau:333-348) writes it to the Studio store as well as memory.
    2. session is set (:680).
    3. The Own grants land (:692-704). They are a permanent union.
    4. Only then does stillLocked (:723-726) turn ok false. The result carries no error and faults is empty.
  - The header (:11-12) says "Refuses, changing nothing", and the walkthrough says "Abort if t152Begin returns ok false" (spec :794). An operator who follows it leaves these owned until a restore:
    - Cape_Starfall, Head_PrismHalo, Head_FlameHalo, Cape_Void, Outfit_Knight_SquiresGambeson and the Knight class;
    - Equipped.Cape and Equipped.Outfit;
    - the kept snapshot.
  
  Evidence on the real profile:
  - computer-player-final.md:138 says PumpkinHat, Beanie and KnightHelm are still owned in VoxelWarsStats_Studio_v1.
  - computer-player-k3a.md:27 (2026-11-13) shows the HeadChip with PumpkinHat, Beanie, KnightHelm and Crown unlocked and only FlameHalo locked.
  - So the pre-check today returns Head_FlameHalo, which is in GRANTS. Walkthrough step 3 takes exactly this snapshot-then-fail path.
  
  One correction to the finding's impact text:
  - In the same play session, the next t152Begin refuses at :658-660 with "a C152 session is open: t152End first". That message does name t152End.
  - In a new session, the pre-check refuses with the decision-22 error (:667-673), because all five chest Head rows are now owned.
  - It never reaches "a snapshot is already kept". Recovery is t152End in the same session, or metaGrant { restore = true } later, since the snapshot persists in the store. Nothing tells the operator either one.
  
  Severity: MEDIUM is right. The harness is ServerStorage.VoxelTest, Studio-only, with no player or live impact. The drift can be recovered from, but nothing says how.
  replacement note: The replacement is correct and complete for its goal: refuse before anything changes.
  - `skip: { [string]: boolean }?` with `and not (skip and skip[row.Id])` type-checks under --!strict.
  - The post-check call `lockedChestHead(after)` still passes nil for skip.
  - `granting` is filled only when not stills. That is right, because metaGrant wear only Sets Equipped and owns nothing (MetaHarness.luau:429-434).
  - IDS.Unowned (Outfit_Brawler_ScrappersGi) is not in GRANTS, so that check is unaffected.
  - The returned lockedHead becomes the row that actually stays locked.
  - The new `error` on a failure after changes names t152End.
  - It is Studio-only code, so live behaviour and gating are unchanged.
  
  Two caveats:
  1. On today's profile (PumpkinHat and KnightHelm owned), the fixed pre-check finds no chest Head row outside GRANTS. t152Begin then refuses on every run, so walkthrough step 3 stays blocked until an architect decision. Either option below unblocks it:
     - Leave PumpkinHat or KnightHelm unowned by snapshot/restore, which is not possible: Own is a permanent union.
     - Narrow decision 22's "chest Head row stays unowned" to the restored profile. C133 runs only after t152End, and its t133Begin locked-head rule (WardrobeHarness.luau:1222-1240) accepts any non-Free, non-ProductOnly Head row, including the never-owned Slice 10 rows.
     Flag this to the Game Master as an architect follow-up, next to the fix.
  2. Optional: change the refusal message at :670 to name the rows that must stay unowned, PumpkinHat or KnightHelm, so the operator knows what blocks the run.

#3 [MEDIUM] C130 WearOnly's new outfit reading never runs on the walkthrough: CONFIRMED
- skeptic 1: refuted=false severityIfReal=LOW replacementOk=true
  The defect is real, but I would grade it LOW, not MEDIUM. I checked it against the mirror at 154cc85e.
  
  Why it is real:
  - `wornFault` (KitArtHarness.luau:843-846) returns nil when `wantKey` is "" or nil. So the outfit fault at :893 is skipped unless `Equipped.Outfit` is set.
  - Nothing in the C130 path sets it:
    - `t130Begin` (:1200-1207) only owns Head_Beanie and Cape_Red.
    - The architecture-kit C130 walkthrough (architecture-kit.md:604-624) equips only the Beanie and the Cape in the Locker.
    - Slice 10 step 11 (spec :787) runs `check C130` right after `t152End`.
  - `t152End` calls `restoreSnapshot` (MetaHarness.luau:347-387). That deep-copies the whole profile back as it was before step 3, so `Equipped.Outfit` goes back to its earlier value. Before Slice 10, Outfit was never in `Meta.Slots` and `Equipped.Outfit` was never written (architecture-wardrobe.md:48 and :718). In practice it is "" or absent.
  - So WearOnly reports "outfit none" and passes. Spec :439 and :575 ("WearOnly adds the worn outfit") are never exercised.
  - Deviation 8 in the A4-4 report says "a run that never wore one shows it". That makes the gap visible but does not close it: the walkthrough always produces "none".
  - The cape has the same conditional rule, but it is enforced elsewhere: C130Client and C130Worn require `REAL_CAPE` at :1025-1033 and :1071-1072. Nothing in C130 enforces the outfit.
  
  Why LOW, not MEDIUM:
  - The harness is Studio-only and has no effect on live behaviour.
  - The same B3 session already proves the reading. C152's Context mark (WearHarness.luau:539-567) sets `Equipped.Outfit` to Outfit_Knight_SquiresGambeson, dresses in the hub, and asserts the outfit is on. `outfitOn` checks that `KitKey` equals the id (:473-474), and the mark also checks 6 parts.
  - `attachOutfit` (CosmeticService.luau:259-263) has no voxel or plain-part path, so C130's "kit-only" framing adds almost nothing.
  - What is missing is duplicate coverage that the spec asked for, not an untested behaviour.
  replacement note: The replacement is correct and safe as written.
  - `StatsService.Apply` (:1014-1038) applies ops to the memory profile synchronously. A Set on "Equipped.Outfit" passes `validOp` through the "Equipped.*" Set allowlist (StatsService.luau:87), and neither the Set nor `Dress` checks ownership. So the `Dress` call right after the Grant wears the outfit, and it needs no `LOCKER_GAP` wait.
  - `Wear.OutfitShows` returns true in the hub context (Wear.luau:273-283). The worn `Cosmetic_Outfit` is the template clone, whose KitKey equals the id, so `wornFault` really runs.
  - `inHub` (:760) and `OUTFIT_SLOT` (:134) are both defined before `t130Begin`.
  - Gating on `table.find(META.Slots, OUTFIT_SLOT)` keeps the switch-off run untouched.
  - Equipping without an Own op is the right choice: it matches metaGrant's `wear` and decision 22's no-permanent-grant rule. `t130End` restores `saved.Outfit`.
  - `{ any }` converts to `{ Op }` under --!strict.
  
  Nits:
  1. Reuse the existing `OUTFIT_OWNED` (:135, the same id) instead of adding a duplicate `REAL_OUTFIT`.
  2. Update the header lines :41-43 to say `t130End` also puts the Outfit slot back.
  3. Add `Outfit = saved.Outfit` to `t130Begin`'s returned `saved` table (:1216).
  4. An aborted run can leave an unowned outfit equipped. That is the same hygiene class as the existing Head and Cape restore, and acceptable for a Studio-only harness.
- skeptic 2: refuted=false severityIfReal=MEDIUM replacementOk=true
  The finding is real; I could not refute it. I read the code at 154cc85e.
  
  **Why WearOnly passes without testing the outfit**
  - `wornFault` (KitArtHarness.luau:843-846) returns nil when `wantKey` is "" or nil.
  - `wearOnlyMark` (:893) passes `equipped.Outfit` to `wornFault`. Unlike the hat, nothing makes it non-empty. The hat is forced: :932-933 fails with "equip Head_Beanie in the Locker first", and `sitesMark` (:781-791) requires REAL_HAT and REAL_CAPE.
  - `t130Begin` (:1200-1207) saves and grants only Head and Cape (two Own ops). Nothing sets Equipped.Outfit.
  
  **Why the walkthrough has no outfit on at step 11**
  - Spec :786-787 runs check C130 at step 11, after `t152End` at step 10. Decision 22 (:153-159) says C133, C130 and C125 run only after `t152End`. `t152End` restores the snapshot of "Owned and Equipped as before step 3".
  - Before step 3 the profile could not have had an outfit equipped:
    - Before Slice 10, Outfit was not in `Meta.Slots`, so Locker_Equip's SLOT_SET refused it (CosmeticService.luau:508).
    - In Studio now, normalize resets any unowned outfit to "" (StatsService.luau:321-326).
    - No A4 stage ran a play session.
  - C133, which runs just before C130, restores every slot at `t133End`.
  - So Equipped.Outfit is "" and WearOnly reports "outfit none" while passing.
  - This misses spec :439 ("WearOnly adds the worn outfit as a kit Model") and :575. The harness header (:27-28) also claims the outfit is checked.
  - Deviation 8 of A4-4 only makes the gap visible in the evidence; it does not close it. Rejecting that deviation is correct.
  
  **Severity: MEDIUM is defensible, borderline LOW**
  - There is no player or live impact. KitArtHarness is Studio-only (:1490 asserts `IsStudio`, and the handlers are registered only when `ROWS.Enabled`).
  - C152 Context already checks the hub-worn outfit's KitKey (WearHarness.luau:472-474 `outfitOn`), so the behaviour is covered elsewhere.
  - What is wrong is the evidence: "C130 8/8" would be recorded as covering the Slice 10 outfit reading when it does not.
  
  **The replacement is correct and publish-safe, with small notes**
  - It follows WearHarness's existing pattern at :448-451: a Set on `Equipped.Outfit`, then Dress if in the hub.
  - `_Test.Grant`, through `StatsService.Apply` (:1014-1039), accepts Set on `Equipped.*` without an ownership check (`validOp` :385-389). Nothing is owned for good, which keeps decision 22's hygiene.
  - Locker_Equip only rewrites the slot it is given (CosmeticService.luau:503-541), so equipping Beanie and Cape later does not clear the outfit.
  - `Wear.OutfitShows` returns true in the hub (Wear.luau:281-282).
  - `OUTFIT_PIECES` (Torso, ArmL, ArmR, LegL, LegR; KitArt.luau:75) has no Head_ or CapeMesh_ names, so `voxelFaults` is unaffected.
  - With the KitAssets switch off, the control resolves no template and attaches nothing (it warns), and the hidden-Beanie check runs before it.
  - Strict typing holds: `saved` is `{ [string]: string }` (:149), and `ops: { any }` is fine.
  - `t130End` restores "" and calls SaveNow. If the run is aborted, the next Studio load normalizes the unowned outfit back to "".
  
  **Nits for the replacement**
  1. Reuse the existing `OUTFIT_OWNED` (:135, the same id) instead of adding a duplicate `REAL_OUTFIT`.
  2. `outfitSlot` is always true inside `t130Begin`, because the handlers exist only when `Theme.KitArt.Enabled`, which is exactly when MetaConfig adds Outfit. The guard is harmless.
  3. Also update the `t130Begin` return at :1216 (`saved = { Head, Cape, Outfit }`) and header lines 41-43 ("t130End puts the Head, Cape and Outfit slots back").
  4. Optional hardening, so a `t130Server` run without `t130Begin` cannot pass silently: in `wearOnlyMark` add `if table.find(META.Slots, OUTFIT_SLOT) and (equipped.Outfit or "") == "" then table.insert(fails, "no class outfit worn (t130Begin wears one)") end`.
  replacement note: The fix is correct and stays Studio-only. Use the existing OUTFIT_OWNED (KitArtHarness.luau:135, "Outfit_Knight_SquiresGambeson") rather than a new duplicate REAL_OUTFIT constant. Also put Outfit in the t130Begin return at :1216 and update header lines 41-43 to say t130End restores Head, Cape and Outfit. Optionally add a WearOnly fail entry for when the Outfit slot exists but no outfit is worn, so the mark cannot pass with nothing checked again. The Set without an Own matches WearHarness.luau:448-451. Apply has no ownership check (StatsService.luau:1014-1039), Locker_Equip leaves other slots alone, and the next Studio load's normalize clears an unowned outfit if t130End never runs.

#1 [MEDIUM] C152 Context can read the hub character instead of a match life (Any control, Duels none): REFUTED
- skeptic 1: refuted=true severityIfReal=LOW replacementOk=false
  The finding depends on one premise: that `api.start` can return while `Player:LoadCharacter` is still yielding and `p.Character` is still the hub character. In this place that premise is contradicted by the code and by a recorded trace.
  
  1. **`LoadCharacter` does not yield here.** `CharacterService.Init` (:219) runs `CharacterRig.InstallStarterCharacter`, which sets `StarterPlayer.LoadCharacterAppearance = false` and installs a StarterCharacter (CharacterRig.luau:142-156). With no appearance to fetch, `LoadCharacter` returns without yielding. The place's own trace shows this: luau-scripter-voxel-slice1.md:374-376 printed "LoadCharacter before ... nil / LoadCharacter after ... Partydude896" before the next PlayerAdded handler ran, under deferred signals. That is the cause it records for the first-life bug, and the comment at CharacterService.luau:147 ("with no yield") follows from it.
  
  2. **The whole spawn finishes before State is "Playing".** Nothing else on the player's spawn path yields:
     - `InventoryService.Clear` (:365-370) only syncs.
     - The BedWars loadout, `LoadoutService.ApplySpawn` and `CosmeticService.Dress` (:430-458) have no wait, Async call or WaitForChild.
     - So `task.spawn(mode.Respawn)` (MatchService.luau:775) runs the player's whole `Match.SpawnPlayer` (:383-411) before it returns: the new character, the Dress under the "Any" rule, and Spawned.
     - Only after that does :778 set State "Playing".
     - `BotHarness.start` can return only after it sees "Playing" (BotHarness.luau:538-541).
     - So when WearHarness.luau:575-577 reads `outfitOn(p.Character)`, it is reading the dressed match life.
  
     Even if some later step did yield, `p.Character` would already be the new life, and the `waitFor` polls with the "Any" rule still set. That gives a correct reading or a false FAIL, never a hub reading.
  
  3. **Duels:** a hub reading gives a false FAIL, not a false pass, because the hub character wears the Knight outfit and :607 requires `not outfitOn`.
  
  4. **The stated impact does not hold.** If the control were ever vacuous, the Knight-worn reading (:589-592) together with Brawler-none (:580-583) already tells OwnClass wiring apart. The "Any" control adds nothing toward catching a broken OwnClass in `SpawnPlayer`. Studio harness only. Severity if real: LOW.
  
  5. **The replacement is not acceptable as written.**
     - It deletes `DUELS_SETTLE` and reads Duels-none the moment Spawned fires. A negative reading needs that settle so a late or deferred re-dress can show up, so this weakens the check.
     - Its one real gain, a hat witness for the Duels life, is a one-line addition at :607 (`and p.Character:FindFirstChild(HAT_NAME) ~= nil`) and keeps the settle.
     - It does compile in intent and keeps the gating.
  replacement note: The `startLife` wrapper is type-sound and correctly scoped (it disconnects, rethrows with `error(match, 0)`, and `Wear._SetOutfitInMatch(nil)` still resets after the pcall). It fixes a window this place does not have. It also deletes `DUELS_SETTLE` and reads Duels-none at Spawned time, so a late wrong dress would pass. If a witness is wanted, keep the current flow and the 1 s settle and change only :607 to: `r.duelsNone = match ~= nil and alive(p) and p.Character ~= nil and (p.Character :: Model):FindFirstChild(HAT_NAME) ~= nil and not outfitOn(p.Character)`. That proves Dress ran on the Duels life.
- skeptic 2: refuted=true severityIfReal=LOW replacementOk=true
  The window the finding needs does not exist. For it, Player:LoadCharacter would have to yield before it changes Player.Character, so that MatchService.Start sets State "Playing" (MatchService.luau:778) while p.Character is still the dressed hub character. The code and the project's own evidence say otherwise.
  
  (1) The player's spawn path does not yield before LoadCharacter. MatchService.luau:775 starts mode.Respawn with task.spawn, which runs it at once. BedWars.luau:218-225 and Duels.luau:65-70 go to Match.SpawnPlayer (MatchService.luau:372-411). That calls InventoryService.Clear (InventoryService.luau:365-370, no yield), then CharacterService.Spawn (CharacterService.luau:129-146: token, IsPresent, then LoadCharacter, no yield before it).
  
  (2) In this place's Studio, LoadCharacter finishes without yielding. luau-scripter-voxel-slice1.md:375-376 recorded a trace: "LoadCharacter after <player> <player>" printed before CharacterService's own PlayerAdded handler ran. That handler is the next one in the same event dispatch, so the call never handed control back to the scheduler. CharacterService.luau:147-148 is the fix built on that fact. So SpawnPlayer's whole tail runs inside that task.spawn, before line 778: ApplySpawn, then Dress with { Context = Match } (which reads Wear's override at Wear.luau:286), then Fire("Spawned"). BotHarness.start (BotHarness.luau:536-541) only polls for "Playing" every 0.1 s. When it returns, p.Character is the match life, already dressed under the "Any" rule.
  
  (3) Suppose LoadCharacter did yield. Roblox's documented load order sets Player.Character first and returns last, so p.Character would be the new, undressed rig. outfitOn(p.Character) would read false, and waitFor (WearHarnessMarks.luau:316-325) would keep polling until Dress runs. The hub character cannot be read in either case.
  
  (4) The impact claim is also wrong. "A broken OwnClass wiring in Match.SpawnPlayer could pass C152" does not hold, because the real readings catch a broken wiring in both directions:
  - Context missing or passed as nil means the hub rule applies and the outfit shows on the Brawler. Then brawlerNone fails. That check needs a new life (character ~= before), alive, with the hat as its dressed witness (:580-583).
  - ClassId missing means the Knight's outfit is hidden. Then r.knight fails, because it needs outfitOn and gearFaults == "". The hub character can never pass that check, since it wears no ClassGear (:589-592).
  The control only proves the reading can fail. The Knight reading already proves outfitOn detects an outfit on a match life.
  
  (5) Duels: after DUELS_SETTLE (1 s), p.Character is the Duels life whatever the LoadCharacter timing. Dress is the same SpawnPlayer call for every mode, so a missing hat witness there is at most a LOW strength nit, not this defect. GearHarness.luau:1314-1316 uses the same settle pattern.
  
  This is Studio harness code only. It has no live effect and leaves the publish gating alone.
  replacement note: The replacement is correct in intent but not needed. It is harness-only, so live behaviour and gating are unchanged.
  - It should pass --!strict. Model? locals are narrowed with `x ~= nil and`, and the closures pass Model? to outfitOn and gearFaults, which both take Model?.
  - MatchEvents.Connect returns a disconnect function (MatchEvents.luau:18-32). The inner pcall guarantees that disconnect runs, and error(match, 0) re-raises the failure to the outer pcall.
  - Capturing the character at Spawned time is sound. Spawned fires only from Match.SpawnPlayer, after Dress (MatchService.luau:405-411).
  - The listener does not filter on e.match, but that is harmless: a closed match returns before Fire (MatchService.luau:384).
  - Removing DUELS_SETTLE is safe. Its only use in WearHarness is :605, and GearHarness has its own local constant.
  - The Duels reading drops alive(p), which is harmless because the life is captured on spawn. It adds the hat as a dressed witness, and Dress attaches the hat in every context (CosmeticService.luau:443-445).
  If it is applied at all, it belongs at LOW.

DEVIATIONS JUDGED:
- A4-4 #1 (MetaHarness not edited): ACCEPT. metaGrant's clearEquipped loop only queues Set Equipped.<slot> = '' (MetaHarness :409-414), FIELDS allows Equipped.* (StatsService :87), and C40 reads with a '' fallback (:1641-1644); no chest-row lookup.
- A4-4 #2 (c114Kit, two v3 fixtures): ACCEPT. The owned outfit is kept in both switch states, so only the unowned fixture can read the other way with the switch on.
- A4-4 #3 (atlas reads 'unset' until E3): ACCEPT. The spec's own '(when set)'; the evidence says so.
- A4-4 #4 (KitArtHarness's own SLICE10_WEAR_IDS): ACCEPT. MetaConfig builds all 16 rows in one gated block, so any id leaking means the block leaks; the switch-on run reads 16.
- A4-4 #5 (KitOnly server coverage rule): ACCEPT. The client loop landed in A4-5.
- A4-4 #6 (Parity motionFaults in the real reading only): ACCEPT. The control stays judged by wornFaults, as the spec says ('controls unchanged').
- A4-4 #7 (Templates' control in the same mode): ACCEPT. Final-mode Validate still flags the Weld and the missing Handle (≥2).
- A4-4 #8 (WearOnly outfit only when equipped): the rule is accepted, but the reading is vacuous on the walkthrough -> finding #3 (MEDIUM).
- A4-4 #9 (exact-string multi_edit writes): ACCEPT. Process only; the read-backs equal the prepared files.
- A4-5 #1 (WearHarness split into two files): ACCEPT. Transport-size precedent; each file is written in one call, and Marks is FindFirstChild-guarded.
- A4-5 #2 (Equip control after the real refusal): ACCEPT. An Own op is a permanent union that only the t152End restore undoes, so the refusal can only be read first; the spec's control text itself says 'the snapshot removes it at t152End'. Result: t152Server is single-shot per session, and equipMark refuses a re-run with a clear message.
- A4-5 #3 (Match: 6 bots plus 1 probe rig): ACCEPT. Config.Bots.MaxBotsPerMatch = 6 (Config.luau:1059) and BotHarness MAX_BOTS_PER_START = 6 (:77), with 8 classes; the probe carries the same gear, outfit, hat and cape for the Test 7 counts and W4 (poses by DebugViewClip, as for the idle bots).
- A4-5 #4 (client Hinge bands on a preview rig): ACCEPT. Same applyCapeRows path (AnimationPlayer :1296-1326), with PreviewSpeed for velocity (:763), and an unparented preview is near and on screen (:1137-1138). The town character's velocity path is Not confirmed (W7).
- A4-5 #5 (Cutscene and Room return the client calls): ACCEPT. The server cannot drive client scenes; the Hold arguments match CutsceneProbe's signature (:15).
- A4-5 #6 (MANIFEST_MESHES embedded): ACCEPT with LOW finding #6. Verified equal to the manifests.
- A4-5 #7 (Hinge requires Row1..Row5): ACCEPT. Validate's all-or-none rule would pass the v1 stand-ins vacuously.
- A4-5 #8 (Brawler none after a death in the same match): ACCEPT. Start and respawn both run BedWars Mode.Respawn -> Match.SpawnPlayer, which computes the wear context per life (MatchService :372-410, :770-777). The first-life reading itself is finding #1.
- A4-5 #9 (C133 Parity and KitOnly probe edits taken from A4-4's issues): ACCEPT. WardrobeProbe is this stage's file; the controls are unchanged.
- A4-5 #10 (refusal in stills mode too): ACCEPT. Read-only, and it keeps the C133 and Equip ids available.
- A4-5 #11 (_Test.Grant, restore and t152End's own comparison): ACCEPT. Decision 22 as written; keptFaults covers Owned both ways and every Equipped slot.
