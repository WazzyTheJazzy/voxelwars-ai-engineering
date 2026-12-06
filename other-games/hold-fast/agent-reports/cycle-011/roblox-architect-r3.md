=== CYCLE 11 ROUND 3 PATCHES ===

### S1 — Gift timing summary (finding 20)
<<<<<<< FIND
- From the next day, a gift chest waits on your ship at your first join of each UTC day.
=======
- After your first bank, a gift chest waits on your ship at your first join of each UTC day after the last day you were given one (a rejoin on the day of your first bank counts).
>>>>>>> REPLACE

### S2 — Decision 7: a failed stow undoes the claim (finding 18)
<<<<<<< FIND
The chest is stowed in the same frame, and only when that update applied.
=======
The chest is stowed in the same frame, and only when that update applied. If the stow fails, the same frame undoes the claim (round 3; BankService.grantGift).
>>>>>>> REPLACE

### S3 — Decision 12: the scripter runs only T0 (findings 1, 23, 30)
<<<<<<< FIND
    - The luau-scripter runs T0, T1, T3, T6 and T11 in its verification. Those need no AgentControl.
=======
    - The luau-scripter runs only T0 (Edit, pure) in its verification. Its contract does not let it start a play session (luau-scripter.md:53 and :336). The boot check and drills T1, T3, T6 and T11 are the Game Master's: first in Build Order M4 step 3, before the review, then again in step 7a.
>>>>>>> REPLACE

### S4 — Content deferrals (finding 5)
<<<<<<< FIND
  - DailyCharts, RenownTiers and TideEvents wait for M5.
=======
  - DailyCharts waits for cycle 12 Charts, RenownTiers and TideEvents for M5, and HoldUpgrades for after M5. None of these tables exists in M4 (Test 3).
>>>>>>> REPLACE

### S5 — DevHooks signature and the SeedRaw result (findings 9, 28)
<<<<<<< FIND
    - `"Rejoin"` gains a fourth argument, `mode`. With `mode == "raw"`, the seed goes through `PlayerData.dev("SeedRaw", player.UserId, seedJson)` instead of Seed.
=======
    - `"Rejoin"` gains a fourth argument, `mode`. With `mode == "raw"`, the seed goes through `PlayerData.dev("SeedRaw", player.UserId, seedJson)` instead of Seed.
    - [round 3] The signature widens. It becomes `onDevInvoke(op, first, second, third)` (as built it is `op, first, second`, Main.server.luau:344), and `devRejoin(player, seedJson, mode)`.
      - Cargo, Bank, UpdateProbe, GiveChest and PopLid resolve the player with `findPlayer(first)`. GiveChest passes `(second, third)` as typeId and slot, PopLid passes `second` as slot, and UpdateProbe passes `second` as kind.
      - Rejoin passes `(second, third)` as seedJson and mode. devRejoin counts "seeded" (Seed) and "seeded raw" (SeedRaw) as success and returns "started". Any other seed result keeps the as-built return, "started (seed <result>)".
>>>>>>> REPLACE

### S6 — MIGRATIONS[1] in its StyLua form (finding 16; indentation is 4 spaces, then tabs)
<<<<<<< FIND
if p.dailyClaims.Streak == nil and type(p.loginDay) == "number" and p.loginDay == p.loginDay and p.loginDay > 0 then
=======
if
    		p.dailyClaims.Streak == nil
    		and type(p.loginDay) == "number"
    		and p.loginDay == p.loginDay
    		and p.loginDay > 0
    	then
>>>>>>> REPLACE

### S7 — The spec is pasted as is (finding 16)
<<<<<<< FIND
- It is StyLua-formatted (F1 clean) and carries only
=======
- It is StyLua-formatted (F1 clean). `gamemaster/stylua.toml` sets column_width 100, and the MIGRATIONS[1] block above is already in StyLua's form, so it is pasted as is (round 3). The file carries only
>>>>>>> REPLACE

### S8 — devGive Studio guard (finding 19)
<<<<<<< FIND
is for the Studio DevHooks "GiveChest" only.
=======
is for the Studio DevHooks "GiveChest" only. Its first line is `if not RunService:IsStudio() then error("CargoService.devGive is Studio only") end`, as in PlayerData.dev (round 3). It mints a bankable chest, so no live path may reach it.
>>>>>>> REPLACE

### S9 — CargoService.devState Studio guard (finding 19)
<<<<<<< FIND
  - `devState(player)` is for Studio DevHooks only. It returns JSON
=======
  - `devState(player)` is for Studio DevHooks only. It starts with the same `RunService:IsStudio()` error guard as devGive (round 3). It returns JSON
>>>>>>> REPLACE

### S10 — BankService Studio-only exports guarded (finding 19)
<<<<<<< FIND
- It exports `spend`, `grantGift`, and the Studio-only `devState` and `devPopLid`.
=======
- It exports `spend`, `grantGift`, and the Studio-only `devState` and `devPopLid`. Each Studio-only export starts with `if not RunService:IsStudio() then error("BankService.<fn> is Studio only") end` (round 3).
>>>>>>> REPLACE

### S11 — grantGift: the undo values (finding 18)
<<<<<<< FIND
local applied, streak, value = false, 0, 0
=======
local applied, streak, value = false, 0, 0
    local prevStreak: number?, prevDay: number, prevStreakDays: number = nil, 0, 0 -- [round 3] the undo values, set inside the mutator
>>>>>>> REPLACE

### S12 — grantGift: capture the old values (finding 18; the second line is 4 spaces + 1 tab)
<<<<<<< FIND
claims.Streak = today
=======
prevStreak, prevDay, prevStreakDays = claims.Streak, draft.loginDay, draft.loginStreak
    	claims.Streak = today
>>>>>>> REPLACE

### S13 — grantGift: stow under pcall, undo when nothing landed (finding 18; 4 spaces + tabs)
<<<<<<< FIND
CargoService.stowGift(player, value)
=======
local placed, stowed = pcall(CargoService.stowGift, player, value)
    	if not (placed and stowed == true) then
    		if CargoService.hasStreakItem(player) then
    			warn("BankService: gift stow errored after placing the chest; claim kept")
    		else
    			warn("BankService: gift chest not placed; claim undone")
    			PlayerData.update(player, function(undo)
    				undo.dailyClaims.Streak = prevStreak
    				undo.loginDay = prevDay
    				undo.loginStreak = prevStreakDays
    			end)
    		end
    		return
    	end
>>>>>>> REPLACE

### S14 — grantGift prose (finding 18)
<<<<<<< FIND
and stowGift runs only when that update applied.
=======
and stowGift runs only when that update applied.
  - [round 3] stowGift runs under pcall. It can return false or throw (for example a missing `LootModels.ChestCaptain` or RackBase `SlotN`). If no Streak item is then on the player's ship, the same frame runs one compensating update that restores the old `dailyClaims.Streak`, `loginDay` and `loginStreak` (captured inside the mutator), and no GiftChest toast is sent. update never yields, so no snapshot holds the claim without its chest, and the gift comes again at the next join. If the Streak item landed before a throw, the claim stays. A broken stow therefore can never mint a chest on every rejoin.
>>>>>>> REPLACE

### S15 — HudController: call 3 reads the order from the recorder (finding 22)
<<<<<<< FIND
    - call 3 therefore reads 5/5 at the sink, then 1/6 within `Ui.ToastSeconds` + 1 s.
=======
    - call 3 therefore logs its first `counter:1/6` about `Ui.ToastSeconds` after `FightComplete:true` (Fight recorder, round 3). The panel already reads 5/5 from fight step 5.
>>>>>>> REPLACE

### S16 — resolveTreasure rule 5 covers a seated cannon occupant (finding 27)
<<<<<<< FIND
  5. **Standing aboard:**
=======
  5. **Aboard, not at the helm** (standing, or seated at a cannon: resolveTreasure never branches on `atCannon`, round 3):
>>>>>>> REPLACE

### S17 — Rule 6 Chest vs the ship finder (finding 3)
<<<<<<< FIND
     - Chest: World:<nearLadder> in the water, else Wait. The chest beacons and prompts lead, and the ship finder shows;
=======
     - Chest: World:<nearLadder> in the water, else Wait. The chest beacons and prompts lead. The ship finder shows, except on the isle: HudController hides it while TreasureStep == 3, you are not carrying, and `MooredAt == "Isle"` (round 2);
>>>>>>> REPLACE

### S18 — Rule 6 Stow names the bollard lookup (finding 2)
<<<<<<< FIND
through `TREASURE.LandingTarget`, and hides it while not streamed
=======
through `TREASURE.LandingTarget` and `_treasure.bollard()`, and hides it while not streamed
>>>>>>> REPLACE

### S19 — TREASURE.LandingTarget is the cue target string (finding 2)
<<<<<<< FIND
  - `TREASURE.LandingTarget` names the isle bollard's path, found with FindFirstChild at the moment of use;
=======
  - `TREASURE.LandingTarget = "IsleLanding"`: the target of the cue World:IsleLanding, compared in updateWorldTarget. `_treasure.bollard()` finds `Workspace.Map.TreasureIsle.IsleLanding.Bollard` with FindFirstChild at the moment of use (round 3);
>>>>>>> REPLACE

### S20 — Check F1 before recording the v2 baseline (finding 16)
<<<<<<< FIND
  - After cycle 11's v2 is STAGED, step 8 records the v2 baseline.
=======
  - After cycle 11's v2 is STAGED, step 8 records the v2 baseline. Before it does, mirror-gate must report no F1 for `src-mirror/ServerScriptService/Services/PlayerSchema.luau` (round 3). Once a file is baselined, a reformat is an S2 CRITICAL that only a v3 bump clears.
>>>>>>> REPLACE

### S21 — The next shape change is v3 (finding 7)
<<<<<<< FIND
From the first live join on, any shape change needs SCHEMA_VERSION 2 and `MIGRATIONS[1]`.
=======
From the first live join on, any shape change needs a SCHEMA_VERSION bump and its MIGRATIONS entry. (Cycle 11 used v2/`MIGRATIONS[1]` for the maps; the next shape change is v3/`MIGRATIONS[2]`.)
>>>>>>> REPLACE

### S22 — PriceLabel's text goes back on its own line (findings 8, 31)
<<<<<<< FIND
BackgroundTransparency 0.2, Visible false (round 2)
      Check (resized, round 2)  Pos (0.6,0) Size (0.4,0.3)   (PriceLabel and Check never show together)
    Options.OptionTemplate Size: set per tab by ShipwrightController to UDim2.fromScale(1 / math.max(#rows, 4), 1) (round 2; 7 HullStripes tiles fill Options exactly, UIListLayout Horizontal, Padding 0)
                "
=======
BackgroundTransparency 0.2, Visible false (round 2)   "
>>>>>>> REPLACE

### S23 — Check and the tile Size move after SelectedRing (findings 8, 31)
<<<<<<< FIND
      SelectedRing Frame Size (1,1), BackgroundTransparency 1, Active false, Visible false; one UIStroke (Border)
=======
      SelectedRing Frame Size (1,1), BackgroundTransparency 1, Active false, Visible false; one UIStroke (Border)
      Check (resized, round 2)  Pos (0.6,0) Size (0.4,0.3)   (PriceLabel and Check never show together)
    Options.OptionTemplate Size: script-owned; ShipwrightController sets UDim2.fromScale(1 / math.max(#rows, 4), 1) per tab (round 2; 7 HullStripes tiles fill Options exactly; Options.UIListLayout stays Horizontal, Padding 0)
>>>>>>> REPLACE

### S24 — ui-designer label check is arithmetic (finding 25)
<<<<<<< FIND
    - checks the wallet and cargo labels at 844x390 with
=======
    - checks the wallet and cargo labels at 844x390 by arithmetic in Edit (round 3; the MCP has no device emulation). `TextService:GetTextSize` at 14 px in each label's Font, less any UIPadding, must fit DoubloonLabel's 0.085 × 844 = 72 px and CargoLabel's 0.14 × 844 = 118 px, with
>>>>>>> REPLACE

### S25 — The GuidePointer overlap is read at runtime (finding 25)
<<<<<<< FIND
, and with the AnchorButton GuidePointer showing (the pointer sits above AnchorButton, in CargoLabel
=======
. The AnchorButton GuidePointer exists only at runtime (a Button cue parents it into the button), so its overlap with CargoLabel is read in Part A step 9 (round 3; the pointer sits above AnchorButton, in CargoLabel
>>>>>>> REPLACE

### S26 — Tab check by arithmetic (finding 25)
<<<<<<< FIND
    - checks the HullStripe tab with 7 tiles at 844x390: every tile inside the panel (x 0.31..0.79), and every NameLabel at MinTextSize 14 or larger.
=======
    - checks the tabs by arithmetic in Edit (round 3). The tiles are runtime clones, so Edit holds only the invisible OptionTemplate.
      - A tile is 0.48 × 844 / max(#rows, 4) px wide: 57.9 px for the 7 HullStripes rows, 81 px for the 5 SailPatterns rows, and 101 px for the 4-row tabs.
      - For every row, `TextService:GetTextSize(DisplayName, 14, NameLabel.Font, Vector2.new(10000, 10000)).X` must fit its tab's tile width less any UIPadding. The same goes for its PriceLabel text ("🪙 <price>"; the longest per tab is "🪙 150" in HullStripes and "🪙 400" in Figureheads).
>>>>>>> REPLACE

### S27 — DisplayName changes are routed, not made (finding 25)
<<<<<<< FIND
That is a Content text change; the Id stays Midnight;
=======
That is a Content text change, which the ui-designer never makes because it never changes Text. It reports the failure under MOBILE SAFETY, and the Game Master routes it to the luau-scripter as a Content edit. The Id stays Midnight. The rendered proof is Part A step 12's layout read;
>>>>>>> REPLACE

### S28 — Captures are named PNGs (finding 24)
<<<<<<< FIND
The Game Master attaches both from drills T10 and T12, because the ui-designer cannot carry, stow or bank.
=======
The Game Master names both PNGs in the ui-designer's Task (Build Order M4 step 4b, from drills T10 and T12), because the ui-designer cannot carry, stow or bank.
>>>>>>> REPLACE

### S29 — Capstan yaw target, M1 step 6 (finding 15)
<<<<<<< FIND
toward the Capstan stand point (0, 5, -8), then the ride probe.
=======
toward the Capstan stand point (0, 6, -8) (Y 6 from cycle 11; the yaw ignores Y), then the ride probe.
>>>>>>> REPLACE

### S30 — m4d expected line gains emptyHanded (finding 32)
<<<<<<< FIND
slots=6 prompts=3 | 0 problems
=======
slots=6 prompts=3 emptyHanded=5 | 0 problems
>>>>>>> REPLACE

### S31 — Scripter step 4 names the resized Check (finding 8)
<<<<<<< FIND
and the OptionTemplate's PriceLabel and SelectedRing (UI Brief, M4).
=======
and the OptionTemplate's PriceLabel, SelectedRing and the resized Check (UI Brief, M4, round 2).
>>>>>>> REPLACE

### S32 — Scripter Verify: T0 only (findings 1, 23)
<<<<<<< FIND
       - after the world-builder's step 1, a play session boots with no error, BankService.init's asserts pass, and within 10 s:
         - `Workspace.Loot` exists and holds 6 `Chest`-tagged spawn chests, each with a PickupPrompt whose ObjectText carries its value;
         - the player reads DataState Ready, TreasureStep 0 and Doubloons 0;
         - your ship has 179 BaseParts, `MooredAt = "Harbor"` (anchored at its berth inside the BankZone) and `CargoCount = 0`;
         - `Ai_1` has 179 parts and no prompt;
       - drills T0, T1, T3, T6 and T11 (PLAY-TEST WALKTHROUGH, Treasure walkthrough) each read as written. These need no AgentControl, and the scripter never installs the scripts/ helpers (its contract). T2, T4, T5, T7-T10 and T12-T14 are the Game Master's (step 7a). The scripter reports each drill's line;
=======
       - drill T0 (Edit; PLAY-TEST WALKTHROUGH, Treasure walkthrough) returns its exact line, and the scripter reports that line. Round 3: the scripter starts no play session (luau-scripter.md:53 and :336). The boot check and drills T1, T3, T6 and T11 are the Game Master's, in step 3 below. Every drill is the Game Master's again in step 7a;
>>>>>>> REPLACE

### S33 — Game Master step 3: runtime checks before the review (findings 1, 23)
<<<<<<< FIND
     - Step 4.9 must read `VoxelKit gone, 0 stray`.
     - Run the mirror and mirror-gate against the committed schema snapshot.
=======
     - Step 4.9 must read `VoxelKit gone, 0 stray`.
     - **Runtime checks before the review** (round 3, moved from the scripter's Verify because its contract starts no play session). After the world-builder's step 1 and the scripter's report, start a play session on the Memory store with no Dev attribute, and arm the Fight recorder:
       - the server boots with no error, BankService.init's asserts pass, and within 10 s:
         - `Workspace.Loot` exists and holds 6 `Chest`-tagged spawn chests, each with a PickupPrompt whose ObjectText carries its value;
         - the player reads DataState Ready, TreasureStep 0 and Doubloons 0;
         - your ship has 179 BaseParts, `MooredAt = "Harbor"` (anchored at its berth inside the BankZone) and `CargoCount = 0`;
         - `Ai_1` has 179 parts and no prompt;
       - drills T1, T3, T6 and T11 (Treasure walkthrough), which need no AgentControl, each read as written;
       - stop play and confirm `get_studio_state` reads Edit. A miss goes back to the luau-scripter before the review.
     - Run the mirror and mirror-gate against the committed schema snapshot.
>>>>>>> REPLACE

### S34 — Reviewer: PlayerSchema F1 (finding 16)
<<<<<<< FIND
         - PlayerData refuses a migration that returns a non-table;
=======
         - `MIGRATIONS[1]` is the spec's StyLua form, and mirror-gate reports no F1 for PlayerSchema.luau (round 3; once v2 is baselined, a later reformat would be an S2 CRITICAL);
         - PlayerData refuses a migration that returns a non-table;
>>>>>>> REPLACE

### S35 — Reviewer: grantGift undo and the Studio-only guards (findings 18, 19)
<<<<<<< FIND
         - grants and claims nothing on a full rack.
=======
         - grants and claims nothing on a full rack;
         - [round 3] runs stowGift under pcall. When the stow fails and no Streak item landed, it undoes the claim in the same frame and sends no GiftChest toast.
       - [round 3] `CargoService.devGive`, `CargoService.devState`, `BankService.devState` and `BankService.devPopLid` each start with a `RunService:IsStudio()` error guard, as PlayerData.dev does;
>>>>>>> REPLACE

### S36 — Build Order 4b: the Game Master's captures; ui-designer step 5 (findings 11, 24, 25)
<<<<<<< FIND
  5. **ui-designer:**
     - Style the M4 elements per the UI Brief at 1651x1153, and at 844x390 if the emulator allows. This includes the 7-tile HullStripes tab and the moved CargoLabel.
     - Judge `Cargo.CarryOffset` and the Gilded middle-slot lid on the captures the Game Master attaches from drills T10 and T12. The ui-designer cannot carry, stow or bank itself, and R6 is recorded as untested.
=======
  4b. **Game Master: captures for the ui-designer** (round 3; after the reviewer's PASS, before the ui-designer):
     1. Install the helpers with `node scripts/build-install.mjs --out <scratch>/install.luau`, run the output through `execute_luau` (Edit), and verify that `ServerStorage.AgentHelpers` holds both modules. The mirror never holds them, because dump-scripts.luau excludes AgentHelpers.
     2. Start play on the Memory store with no Dev attribute.
     3. Run T12 bullets 1-4: GiveChest Gilded 2, board, PopLid 2, then aim and take a screen_capture of the open lid.
     4. Run T10 bullets 1-2 on any `Holder=spawn` chest. Then aim at the carrier's 3/4 front with one Client chunk: `local r = game.Players.LocalPlayer.Character.HumanoidRootPart; workspace.CurrentCamera.CFrame = CFrame.lookAt(r.Position + r.CFrame.LookVector * 7 + r.CFrame.RightVector * 4 + Vector3.new(0, 2, 0), r.Position)`. The default camera keeps a written orientation about its focus, as with the Camera yaw snippet. The chest, held at `Cargo.CarryOffset` in front of the root, then faces the camera. Take a screen_capture.
     5. Stop play and confirm that `get_studio_state` reads Edit.
     6. Run `scripts/Uninstall.luau` (Edit) and verify that `ServerStorage.AgentHelpers` is gone; otherwise Test 1 counts 38 scripts. The Game Master installs the helpers again before step 7a (CLAUDE.md step 6), and step 8 removes them.
     7. Save the frames as `gamemaster/reports/cycle-011/c11-gilded-lid-slot2.png` and `gamemaster/reports/cycle-011/c11-carry-r15.png`. Use `T-Interactive/tools/capture-studio.ps1` when screen_capture yields no file. Name both paths in the ui-designer's Task line. If a frame cannot be saved, report "capture missing", and the ui-designer records that judgement as untested.
  5. **ui-designer:**
     - Style the M4 elements per the UI Brief at 1651x1153. The 844x390 checks are arithmetic in Edit (UI Brief, M4; the MCP has no device emulation). This includes the 7-tile HullStripes tab and the moved CargoLabel.
     - Judge `Cargo.CarryOffset` and the Gilded middle-slot lid on the two PNGs named in its Task (step 4b). The ui-designer cannot carry, stow or bank itself, and R6 is recorded as untested.
>>>>>>> REPLACE

### S37 — Step 7a: the early captures point to 4b (finding 24)
<<<<<<< FIND
carry capture and T12 also run earlier: after the review passes and before step 5, so the ui-designer has the captures.
=======
carry capture and T12 also ran earlier, in step 4b (the ui-designer's captures; the helpers were installed and removed there). Here they run again as drills.
>>>>>>> REPLACE

### S38 — Part A round budget (finding 29)
<<<<<<< FIND
     - c. **computer-player call 1: Part A.** Round budget 75, wall clock 50 min.
=======
     - c. **computer-player call 1: Part A.** Round budget 79 (the round-1 plan of 75, plus 2 for step 12b's clicks, 1 for step 9's overlap read (round 3) and 1 of slack; the step-6 and step-12 reads ride existing rounds), wall clock 50 min.
>>>>>>> REPLACE

### S39 — Call 3 round budget (finding 29)
<<<<<<< FIND
Round budget 120, wall clock 80 min. A miss is a HIGH finding.
=======
Round budget 121 (120, plus one Log read after the sink for `counter:1/6`; the M1 steps 1-3 ActionButton reads ride those steps' rounds), wall clock 80 min. A miss is a HIGH finding.
>>>>>>> REPLACE

### S40 — Step 8 pre-flight: no F1 on PlayerSchema (finding 16)
<<<<<<< FIND
       - no `DevDayOffset`, `DevSeedJson`, `DevDataMode` or `DevStoreTag` attribute;
=======
       - no `DevDayOffset`, `DevSeedJson`, `DevDataMode` or `DevStoreTag` attribute;
       - mirror-gate reports no F1 for `src-mirror/ServerScriptService/Services/PlayerSchema.luau` before the v2 baseline is recorded (round 3);
>>>>>>> REPLACE

### S41 — m4c: count the prompts before step 0 (finding 32; 4 spaces + tabs)
<<<<<<< FIND
    assert(workspace:FindFirstChild("TemplateBuild") == nil, "stale Workspace.TemplateBuild")
=======
    assert(workspace:FindFirstChild("TemplateBuild") == nil, "stale Workspace.TemplateBuild")
    local promptCount = 0 -- [round 3] counted before step 0, so a wrong template stops before anything moves
    for _, d in sloop:GetDescendants() do
    	if d:IsA("ProximityPrompt") and (d.Name == "HelmPrompt" or d.Name == "CannonPrompt") then
    		promptCount += 1
    	end
    end
    assert(promptCount == 5, "expected 1 HelmPrompt and 4 CannonPrompts before patching, found " .. promptCount)
>>>>>>> REPLACE

### S42 — m4c step 6 keeps its loop without the assert (finding 32)
<<<<<<< FIND
    assert(emptyHanded == 5, "expected 1 HelmPrompt and 4 CannonPrompts, found " .. emptyHanded)
=======
    -- [round 3] the count (5) is asserted before step 0; chunk m4d reads WhenEmptyHanded back (emptyHanded=5)
>>>>>>> REPLACE

### S43 — m4d counts WhenEmptyHanded (finding 32; 4 spaces + tabs)
<<<<<<< FIND
    return string.format("parts=%d rootWelds=%d motors=%d unions=%d badWeld=%d noPrimary=%d badShape=%d interactable=%d %s %s %s %s slots=%d prompts=%d | %d problems %s",
=======
    local emptyHanded = 0 -- [round 3] also Test 6's WhenEmptyHanded read
    for _, d in sloop:GetDescendants() do
    	if d:IsA("ProximityPrompt") and (d.Name == "HelmPrompt" or d.Name == "CannonPrompt") and d:GetAttribute("WhenEmptyHanded") == true then
    		emptyHanded += 1
    	end
    end
    return string.format("parts=%d rootWelds=%d motors=%d unions=%d badWeld=%d noPrimary=%d badShape=%d interactable=%d %s %s %s %s slots=%d prompts=%d emptyHanded=%d | %d problems %s",
>>>>>>> REPLACE

### S44 — m4d format arguments (finding 32)
<<<<<<< FIND
s1, s2, s3, s4, slots, prompts, #problems
=======
s1, s2, s3, s4, slots, prompts, emptyHanded, #problems
>>>>>>> REPLACE

### S45 — Hold reserve (finding 14)
<<<<<<< FIND
from the 254 reserve);
=======
from the 252 reserve);
>>>>>>> REPLACE

### S46 — Walkthrough preamble drill set (findings 4, 30)
<<<<<<< FIND
drills T1-T11;
=======
drill T0 (Edit), then drills T1-T14 (T10's carry capture and T12 also run earlier, in Build Order M4 step 4b, for the ui-designer);
>>>>>>> REPLACE

### S47 — Capstan yaw target, Trail ride probe (finding 15)
<<<<<<< FIND
aim first: run the Camera yaw snippet toward the Capstan stand point (0, 5, -8).
=======
aim first: run the Camera yaw snippet toward the Capstan stand point (0, 6, -8) (Y 6 from cycle 11; the yaw ignores Y).
>>>>>>> REPLACE

### S48 — Capstan yaw target, Camera yaw snippet (finding 15)
<<<<<<< FIND
run it toward the Capstan stand point (0, 5, -8), just before the ride probe.
=======
run it toward the Capstan stand point (0, 6, -8) (Y 6 from cycle 11; the yaw ignores Y), just before the ride probe.
>>>>>>> REPLACE

### S49 — Capstan yaw target, M1 row 6 (finding 15)
<<<<<<< FIND
after the Camera yaw snippet toward (0, 5, -8) (cycle 8, #26)
=======
after the Camera yaw snippet toward (0, 6, -8) (cycle 8, #26; Y 6 from cycle 11, the yaw ignores Y)
>>>>>>> REPLACE

### S50 — Capstan yaw target, M1 step 6 text (finding 15)
<<<<<<< FIND
toward the Capstan stand point (0, 5, -8), then the Trail ride probe.
=======
toward the Capstan stand point (0, 6, -8) (Y 6 from cycle 11; the yaw ignores Y), then the Trail ride probe.
>>>>>>> REPLACE

### S51 — Fight recorder description (findings 22, 26)
<<<<<<< FIND
Its return reports both hooks (`toast=true fire=true`). If either reads false, that path is missing: report it.
=======
Its return reports its hooks (`toast=true fire=true counter=true`). If any reads false, that path is missing: report it. [M4, round 3] It also logs `TreasureStep:<n>`, and `counter:<text>` on each `TutorialPanel.StepCounter` text change. The Treasure drills arm it too (Drills header).
>>>>>>> REPLACE

### S52 — Fight recorder logs TreasureStep (finding 22)
<<<<<<< FIND
for _, name in { "PracticeHits", "ShipsSunk", "FightStep", "FightComplete", "AtCannon" } do
=======
for _, name in { "PracticeHits", "ShipsSunk", "FightStep", "FightComplete", "AtCannon", "TreasureStep" } do
>>>>>>> REPLACE

### S53 — Fight recorder logs StepCounter (finding 22)
<<<<<<< FIND
local panel = hud and hud:FindFirstChild("CannonPanel")
local fire = panel and panel:FindFirstChild("FireButton")
=======
local tp = hud and hud:FindFirstChild("TutorialPanel") -- [M4, round 3] the TutorialPanel order read
local sc = tp and tp:FindFirstChild("StepCounter")
if sc and sc:IsA("TextLabel") then sc:GetPropertyChangedSignal("Text"):Connect(function() log("counter:" .. sc.Text) end) end
local panel = hud and hud:FindFirstChild("CannonPanel")
local fire = panel and panel:FindFirstChild("FireButton")
>>>>>>> REPLACE

### S54 — Fight recorder return (finding 22)
<<<<<<< FIND
return "recorder armed, run " .. run .. " toast=" .. tostring(toast ~= nil) .. " fire=" .. tostring(fire ~= nil)
=======
return "recorder armed, run " .. run .. " toast=" .. tostring(toast ~= nil) .. " fire=" .. tostring(fire ~= nil) .. " counter=" .. tostring(sc ~= nil)
>>>>>>> REPLACE

### S55 — M2 step 6 [M4] read (findings 10, 22, 27)
<<<<<<< FIND
   - [M4, cycle 11] Within 2 s: GuideChain Treasure, GuideStep 1, and GuideCue not Off (World:HelmPedestal once standing aboard). TutorialPanel shows 5/5, then 1/6 within Ui.ToastSeconds + 1 s. (Before M4, the guide read Off within 1 s and the panel hid within 4 s.)
=======
   - [M4, cycle 11] Within 2 s: GuideChain Treasure, GuideStep 1, and GuideCue not Off. Seated at the cannon, GuideCue reads World:HelmPedestal, or Button:ActionButton while HelmPrompt is in reach (resolveTreasure rules 3 and 5; rule 5 covers seated). Round 3: judge these from the recorder's log timestamps:
     - `TreasureStep:1` within 1 s of `FightComplete:true`;
     - the first `counter:1/6` entry `Ui.ToastSeconds` (3) −0.5/+1 s after `FightComplete:true`;
     - no other `counter:` entry between the two.
     - The panel reads 5/5 from fight step 5, so its text does not change at FightComplete. The late 1/6 proves that 5/5 showed first. (Before M4, the guide read Off within 1 s and the panel hid within 4 s.)
>>>>>>> REPLACE

### S56 — M2 Guide reads row 7-9 (finding 27)
<<<<<<< FIND
| 7-9 | Treasure 1 [M4] | standing: World:HelmPedestal; at the helm: the sail prep (Button:AnchorButton, then Button:SailUpButton) | the fight is complete and the treasure chain runs (before M4: Off) |
=======
| 7-9 | Treasure 1 [M4] | aboard, standing or seated at a cannon (9.1): World:HelmPedestal, or Button:ActionButton while HelmPrompt is in reach (resolveTreasure rules 3 and 5); at the helm: Button:AnchorButton, then Button:SailUpButton, then Wait once the sail is set (rule 4); while your ship is Sinking or missing (9.5 until ShipBack): Wait (rule 2); aboard again after ShipBack: as aboard. Never Off (round 3) | the fight is complete and the treasure chain runs (before M4: Off) |
>>>>>>> REPLACE

### S57 — Proof names the module-local credit (finding 13)
<<<<<<< FIND
PlayerData sets the attribute, from BankService.credit.
=======
PlayerData sets the attribute, from BankService's module-local `credit` (the BankPrompt handler).
>>>>>>> REPLACE

### S58 — Drills header: who runs what, and the transients (findings 1, 23, 26, 28, 30)
<<<<<<< FIND
**Drills (Game Master; the luau-scripter runs them first, in its verification).** They are play sessions on the Memory store. Dev calls go through `ServerStorage.DevHooks:Invoke(...)` (Server), as in M3. `AgentControl` (scripts/, Studio helpers) is allowed for the Game Master's drills only.
=======
**Drills (Game Master; round 3: the luau-scripter runs only T0, in Edit, in its verification. The Game Master runs the boot check and T1, T3, T6 and T11 first, in Build Order M4 step 3, then T0-T14 in step 7a).** They are play sessions on the Memory store. Dev calls go through `ServerStorage.DevHooks:Invoke(...)` (Server), as in M3. `AgentControl` (scripts/, Studio helpers) is allowed for the Game Master's drills only.
- **Transients (round 3).** After each start_stop_play, the Game Master arms the Fight recorder (Client, verbatim from the Fight walkthrough). ShipHud has ResetOnSpawn false, and a DevHooks Rejoin keeps the client, so one arming lasts the session. Toasts are judged by the recorder's Ui_Notify entries, never by a Toast read:
  - T3: `GiftChest:1`;
  - T8 and T14: `NotSavingBank:nil`, with no `Banked:` entry after it;
  - T11: `CargoSaved:nil`.
- A "within N s" read of a persistent state (an attribute, a count, or a Session or PeekStore field) passes if a read taken no later than N s after the triggering call returns shows it. Repeat the read until N s have passed. Only a transient is judged from log timestamps.
- A Rejoin returns "started", with mode "raw" too. Any other return is a finding for the luau-scripter.
>>>>>>> REPLACE

### S59 — T0: a fresh clone and a real idempotency test (findings 12, 17, 21)
<<<<<<< FIND
  - `execute_luau` (Edit) requires `ServerScriptService.Services.PlayerSchema` and runs `MIGRATIONS[1]` on three fresh tables:
    - (a) the v1 sample `{SCHEMA_VERSION=1, doubloons=120, loginDay=20000, loginStreak=2, ownedCosmetics={HarborBlue=true, Mint=true}, stats={chestsBanked=3}}`;
    - (b) the output of (a), run again;
    - (c) sample (a) with `dailyClaims = "junk"`.
  - Expect:
    - each call returns a table, and the three maps are tables;
    - (a) has `dailyClaims.Streak = 20000`, and every v1 field keeps its value: doubloons 120, loginDay 20000, loginStreak 2, Mint true, and SCHEMA_VERSION still 1 (the migration never writes the version);
    - (b) equals (a) field by field (idempotent);
    - (c) has `dailyClaims` as a table with Streak 20000;
    - the module reads `SCHEMA_VERSION == 2`, and `#MIGRATIONS == 1`.
=======
  - Run this chunk with `execute_luau` (Edit). It requires a fresh clone of `ServerScriptService.Services.PlayerSchema`, because an Edit-mode require of a just-edited module can return the cached v1 table (luau-notes, KNOWN GOTCHAS, cycle 4). PlayerSchema requires nothing, so the unparented clone loads. The chunk tests idempotency on a deep copy, because `MIGRATIONS[1]` changes its argument in place and returns it (round 3):
    ```lua
    local S = require(game:GetService("ServerScriptService").Services.PlayerSchema:Clone())
    local function copy(t) if type(t) ~= "table" then return t end local c = {} for k, v in t do c[k] = copy(v) end return c end
    local function same(a, b) if type(a) ~= type(b) then return false end if type(a) ~= "table" then return a == b end for k, v in a do if not same(v, b[k]) then return false end end for k in b do if a[k] == nil then return false end end return true end
    local function sample() return { SCHEMA_VERSION = 1, doubloons = 120, loginDay = 20000, loginStreak = 2, ownedCosmetics = { HarborBlue = true, Mint = true }, stats = { chestsBanked = 3 } } end
    local m = S.MIGRATIONS[1]
    local aIn = sample()
    local a = m(aIn)
    local b = m(copy(a))
    local cIn = sample(); cIn.dailyClaims = "junk"; local c = m(cIn)
    return string.format("v=%d n=%d a=%s inPlace=%s maps=%s/%s/%s streakA=%s idem=%s c=%s streakC=%s doub=%s day=%s streak=%s ver=%s mint=%s", S.SCHEMA_VERSION, #S.MIGRATIONS, type(a), tostring(rawequal(a, aIn)), type(a.dailyClaims), type(a.upgrades), type(a.records), tostring(a.dailyClaims.Streak), tostring(same(a, b)), type(c.dailyClaims), tostring(c.dailyClaims.Streak), tostring(a.doubloons), tostring(a.loginDay), tostring(a.loginStreak), tostring(a.SCHEMA_VERSION), tostring(a.ownedCosmetics.Mint))
    ```
  - Expect exactly `v=2 n=1 a=table inPlace=true maps=table/table/table streakA=20000 idem=true c=table streakC=20000 doub=120 day=20000 streak=2 ver=1 mint=true`.
    - `idem=true` recursively compares (a) with the migration run again on a deep copy of (a).
    - `ver=1` shows that the migration never writes the version; reconcile stamps it.
    - An error (for example `MIGRATIONS[1]` nil) is a miss.
>>>>>>> REPLACE

### S60 — T2 cues and timing (findings 10, 26)
<<<<<<< FIND
  - Round 2, the restored post-fight snapshot: within 3 s of the Rejoin, the Client Guide snippet reads GuideChain "Treasure" and GuideStep 1.
  - Once aboard, GuideCue is not "Wait": World:HelmPedestal while standing, Button:AnchorButton or Button:SailUpButton at the helm.
=======
  - Round 2, the restored post-fight snapshot: a Client Guide snippet read taken within 3 s after the Rejoin call returns reads GuideChain "Treasure" and GuideStep 1. The Rejoin returns only after join completes (round 3).
  - Once aboard, GuideCue is not Off (round 3):
    - standing: World:HelmPedestal, or Button:ActionButton while HelmPrompt is in reach (resolveTreasure rule 3);
    - at the berth helm: Button:AnchorButton, then Button:SailUpButton once the anchor is up (rule 4).
    - T2 does not sail, so Wait does not arise.
>>>>>>> REPLACE

### S61 — T3 toast through the recorder (finding 26)
<<<<<<< FIND
and the Toast "A gift chest is on your ship! Day 1
=======
and the recorder logs `GiftChest:1` (round 3), for the Toast "A gift chest is on your ship! Day 1
>>>>>>> REPLACE

### S62 — T6 early run owner (findings 1, 23)
<<<<<<< FIND
In the scripter's own run, which skips T4,
=======
In the Game Master's early run (Build Order M4 step 3), which skips T4,
>>>>>>> REPLACE

### S63 — T8 refusal through the recorder (finding 26)
<<<<<<< FIND
Trigger BankPrompt as in T7. Expect the Toast
=======
Trigger BankPrompt as in T7. The recorder logs `NotSavingBank:nil`, with no `Banked:` entry after it (round 3). Expect the Toast
>>>>>>> REPLACE

### S64 — T11 toast through the recorder (finding 26)
<<<<<<< FIND
and the Toast reads "Your crew saved your treasure!
=======
and the recorder logs `CargoSaved:nil` (round 3), for the Toast "Your crew saved your treasure!
>>>>>>> REPLACE

### S65 — T13 Rejoin return (finding 28)
<<<<<<< FIND
with `<today>` computed in the same Server call.
=======
with `<today>` computed in the same Server call. The Rejoin returns "started" (round 3; "seeded raw" counts as seeded).
>>>>>>> REPLACE

### S66 — T14 Rejoin return (finding 28)
<<<<<<< FIND
"stats":{"chestsBanked":1}}`.
=======
"stats":{"chestsBanked":1}}`. The Rejoin returns "started".
>>>>>>> REPLACE

### S67 — T14 refusal through the recorder (finding 26)
<<<<<<< FIND
and trigger BankPrompt. Expect the Toast
=======
and trigger BankPrompt. The recorder logs `NotSavingBank:nil`, with no `Banked:` entry after it (round 3). Expect the Toast
>>>>>>> REPLACE

### S68 — Part A step 9: the GuidePointer overlap read (finding 25)
<<<<<<< FIND
   - Click AnchorButton. Within 6 s: `moored=Harbor tStep=6`.
=======
   - Before that click (round 3), take one Client read while GuideLayer's GuideCue reads "Button:AnchorButton" and `CargoLabel.Visible` is true:
     - Find the GuidePointer with `ShipHud:FindFirstChild("GuidePointer", true)`; it is parented into AnchorButton.
     - Its rect and CargoLabel's rect (AbsolutePosition, AbsoluteSize) must not intersect. Record the screen size with the read.
     - A collision is a MEDIUM finding for the ui-designer's recorded fallback (hide CargoLabel while AtHelm or AtCannon), not an abort.
     - If the cue is not Button:AnchorButton at that moment, record "overlap not read".
   - Click AnchorButton. Within 6 s: `moored=Harbor tStep=6`.
>>>>>>> REPLACE

### S69 — Part A step 12: which tiles are counted (finding 33)
<<<<<<< FIND
Options holds 7 tiles, and for each tile:
=======
Options holds exactly 7 Visible TextButtons other than OptionTemplate, named HarborBlue, CoralRed, KelpGreen, SunGold, Mint, Plum and Midnight in LayoutOrder (round 3). For each of them:
>>>>>>> REPLACE

### S70 — Call 3 reads judged from the recorder (finding 22)
<<<<<<< FIND
- at the Fight's live FightComplete: `TreasureStep = 1` within 1 s, with no `ShipwrightReady` toast within 8 s;
- `PlayerGui.ShipwrightBeacon.Enabled == false` at Fight steps 7, 8 and 9 (M3 read true there);
- `TutorialPanel.StepCounter.Text` reads "5/5" at the sink, then "1/6" within `Ui.ToastSeconds` + 1 s. The fight row shows first (HudController, TutorialPanel order);
- M2 step 6 reads as patched in the Fight walkthrough: within 2 s, GuideChain Treasure, GuideStep 1, and GuideCue not Off. TutorialPanel shows 5/5, then 1/6;
=======
- at the Fight's live FightComplete, judged by the recorder's log timestamps (round 3): `TreasureStep:1` within 1 s of `FightComplete:true`, and no `ShipwrightReady` entry within 8 s after it;
- `PlayerGui.ShipwrightBeacon.Enabled == false` at Fight steps 7, 8 and 9 (M3 read true there);
- the TutorialPanel order, judged by the recorder (round 3): the first `counter:1/6` entry comes `Ui.ToastSeconds` (3) −0.5/+1 s after `FightComplete:true`, with no other `counter:` entry between them. The panel reads 5/5 from fight step 5, so the late 1/6 proves that the fight row showed first (HudController, TutorialPanel order). One Log read, taken at least 4 s after the sink, carries this read;
- M2 step 6 reads as patched in the Fight walkthrough (round 3): within 2 s, GuideChain Treasure, GuideStep 1 and GuideCue not Off, with the panel order judged from the log as above;
>>>>>>> REPLACE

### S71 — Call 3 helm cue (finding 27)
<<<<<<< FIND
- at the helm, GuideCue reads `Button:AnchorButton` or `Button:SailUpButton` (the treasure sail prep), never Off;
=======
- at the helm, GuideCue reads `Button:AnchorButton` or `Button:SailUpButton` (the treasure sail prep), or Wait once the sail is set (rule 4), never Off;
>>>>>>> REPLACE

### S72 — Stale reserve in Risk Areas (own find, same class as finding 14)
<<<<<<< FIND
and a 254 reserve (257 before cycle 9).
=======
and a 252 reserve (254 before cycle 11's IsleLanding, 257 before cycle 9).
>>>>>>> REPLACE

### S73 — M4 prices would need v3 (finding 7)
<<<<<<< FIND
  - Pricing an M3 row later would need SCHEMA_VERSION 2 with a one-time `MIGRATIONS[1]` grant, never a rule in reconcile.
=======
  - Pricing an M3 row later would need the next bump (SCHEMA_VERSION 3 with a one-time `MIGRATIONS[2]` grant), never a rule in reconcile.
>>>>>>> REPLACE

### S74 — Money risk: update rule (finding 6)
<<<<<<< FIND
    - update refuses non-finite, negative and fractional numbers;
=======
    - update commits only a reconcile-clean draft; spend and credit refuse a non-positive or fractional amount themselves;
>>>>>>> REPLACE

### S75 — Money risk: the gift and its claim (findings 6, 18)
<<<<<<< FIND
a spend and its grant, or a bank and its gift claim, share one snapshot
=======
a spend and its grant, or a gift and its claim, share one snapshot (a failed gift stow undoes its claim in the same frame, round 3)
>>>>>>> REPLACE

### S76 — Stale reserve in Mobile Checklist (own find, same class as finding 14)
<<<<<<< FIND
The full game is 2800 including a 254 reserve
=======
The full game is 2800 including a 252 reserve (254 before cycle 11)
>>>>>>> REPLACE

=== DECISION SUMMARY ===
**Findings folded**
- **Findings 1 and 23 (the scripter's contract): I chose option (a).**
  - luau-scripter.md:53 and :336 say the scripter starts no play session. I cannot edit agent files, and cycle 10 got around this only by overriding the contract in its prompt.
  - The scripter now runs only T0 in Edit. The Game Master runs the boot check and T1, T3, T6 and T11 in Build Order M4 step 3, before the review (S3, S32, S33, S58, S62).
  - No agent file changes, so check-agents does not need to run.
- **Finding 2:** folded. LandingTarget is now the string "IsleLanding", and `_treasure.bollard()` does the lookup (S18, S19).
- **Finding 3:** folded (S17).
- **Findings 4 and 30:** folded (S46, S58).
- **Finding 5:** folded (S4).
- **Finding 6:** folded (S74, S75).
- **Finding 7:** folded (S21, S73).
- **Findings 8 and 31:** folded. I joined the orphan `"🪙 50"` line back onto PriceLabel without matching the emoji, then moved Check and the Size line after SelectedRing (S22, S23, S31).
- **Findings 9 and 28:** folded. I checked them against Main.server.luau:309-344: `onDevInvoke` takes three parameters, and devRejoin succeeds only on "seeded" (S5, S65, S66).
- **Findings 12, 17 and 21:** folded into one T0 chunk (S59).
  - It requires a clone, which the luau-notes cycle-4 gotcha endorses.
  - It tests idempotency on a deep copy, and adds `rawequal` and the three map types.
  - The expected line is exact.
- **Finding 13:** folded (S57).
- **Finding 14:** folded (S45). I also fixed the same stale 254 in two places nobody reported (S72, S76).
- **Finding 15:** folded. The yaw snippet flattens Y, so this is a consistency fix only (S29, S47-S50).
- **Finding 16:** folded. I confirmed the `if` line is 120 columns against `column_width = 100`.
  - Rewrapped to StyLua's form (S6, S7).
  - Added an F1 check to the reviewer list, the step-8 pre-flight and the schema-guard note (S20, S34, S40).
- **Finding 18:** folded with one change (S2, S11-S14, S35, S75).
  - The undo runs only when `CargoService.hasStreakItem(player)` is false.
  - Without that guard, a stow that throws after placing the chest would undo the claim every time. Each rejoin would then mint another chest, which is worse than the lost-day bug being fixed.
- **Finding 19:** folded (S8-S10, S35). PlayerData.dev's guard is confirmed at PlayerData.luau:1243.
- **Finding 20:** folded as a reword (S1).
- **Finding 22:** folded (S15, S51-S55, S70). The recorder now logs TreasureStep and StepCounter, and call 3 judges the order from log timestamps.
- **Finding 26:** partly folded (S58, S60, S61, S63, S64, S67).
  - The recorder is armed once per session, and toasts are judged by Ui_Notify entries.
  - **Rejected:** re-arming after T10's resetCharacter. ShipHud has ResetOnSpawn false and the recorder hooks LocalPlayer, so one arming survives a reset.
  - **Changed:** a persistent "within N s" read may be repeated until N s pass. Reading it only once, right after the call, would fail T3's PeekStore read, which waits on the 6 s save-soon.
- **Finding 27:** folded (S16, S55, S56). Rule 5 now covers a player seated at a cannon, and the M2 Guide reads row lists every allowed cue.
- **Finding 29:** folded with a small change. Part A's budget is 79, not 78, because S68 adds one read. Call 3's budget is 121 (S38, S39).
- **Finding 32:** folded (S30, S41-S44). The prompt count is asserted before step 0, and m4d prints `emptyHanded`.
- **Finding 33:** folded. The seven Ids are confirmed against Content, lines 3716 and 3726 (S69).

**Findings folded with a correction**
- **Findings 11 and 24:** folded as the new Build Order step 4b (S28, S36, S37).
  - I run T12 before T10 so that the carried chest does not block the rack shot.
  - Helpers are installed, then uninstalled before Test 1; capture-studio.ps1 exists.
- **Finding 25:** folded (S24-S27, S36, S68), with two corrections.
  - The longest price is per tab: "🪙 400" is in the 4-row Figureheads tab, not "🪙 150".
  - No pointer rect is documented anywhere, so the GuidePointer overlap becomes a runtime read at Part A step 9.

**Nothing rejected outright.**

**Patch file notes**
- S6, S12, S13, S41 and S43 contain lines indented with 4 spaces followed by literal tabs, matching the document's code blocks.
- No FIND contains an emoji or a curly apostrophe. I confirmed that the document uses straight apostrophes.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE