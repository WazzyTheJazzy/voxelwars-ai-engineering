=== REVIEW REPORT ===
Cycle: 11
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-011/luau-reviewer-client.md
Architecture: gamemaster/architecture.md (M4 Treasure revision + U1-U12, commit 6a851ec)
Task: code review round 1 of cycle 11 (M4 Treasure), CLIENT AND GUIDE scope: HudController, GuideRules, GuideView, ShipwrightController and the new Edit UI instances, diffed against the pre-M4 mirror d12aecc.
Scope: MEDIUM — 4 scripts. I read every M4 hunk against d12aecc in context (diff sizes: GuideRules 170, GuideView 181, HudController 484, ShipwrightController 293 changed lines), plus the functions each hunk calls or is called by, and each file's tail. I checked 11 integration points: CourseService.treasureTarget (U2); TutorialService.tickFight/tickTreasure/start (write order); Main's join order (TutorialService.start at :214 before markReady at :230); PlayerData publishWallet before markReady; CargoService.makePickupPrompt (filter attributes set before parenting, and no server write to a prompt's Enabled); HelmService's carrier refusal (:281); BoardingService's berth and landing BoardPrompts; the Sloop template's prompt attributes; Content.TreasureSteps/Messages/LoadoutOptions; the Balance keys; and the 8+1 new Edit UI instances. Out of scope: the server, money and data code (the other two reviewers). Unchanged regions of the 4 scripts outside the hunks were reviewed in cycle 10 and not re-read line by line.
Completeness: every in-scope hunk read in context. Tails read: GuideRules 846-930, GuideView 1900-1940, HudController 1880-1955, ShipwrightController 697-899. The Studio djb2 of all 4 (plus GuideTrail, Balance and Content) equals .mirror-manifest.json (255527483 / 181630877 / 216713479 / 1523520435), so mirror line numbers are Studio line numbers. The lines cited in the issues were re-read with script_read.
Play session: none (get_studio_state: Edit only). Everything I ran was read-only in Edit: hashing, loadstring compiles, and the pure GuideRules/Balance/Content Sources run in private environments. I created, cloned, required or changed no instance.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- 36 scripts. remote-audit 0 (6/6 FireServer sites have handlers), exploit-lint 0, content-lint 0, schema-guard 0, Selene 0, StyLua 0. Nothing to judge. Both proposed fixes are StyLua/Selene-sensitive only in formatting, so the scripter re-runs `stylua --check` and Selene on the touched files.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 1)

#1 [MEDIUM]: A chest carried outside steps 3-4 is guided to the helm, which refuses a carrier, or on a swim to the ladder, never to the hatch or the jetty bollard
Location: ReplicatedStorage.Shared.GuideRules:457-467, resolveTreasure's U1 block (mirror: ReplicatedStorage/Shared/GuideRules.luau:457)
Expected:
- A kid holding a chest is guided to the verb that uses it: StowPrompt at the HoldHatch aboard, or ashore the IsleLanding "⚓ Board", which boards a carrier (Decision 1; Risk Areas: "The landing verb … never needs a swim").
- The helm cannot serve a carrier. HelmService refuses the helm while Carrying (HelmService.luau:281), and the template HelmPrompt carries WhenEmptyHanded, so HudController hides it.
Actual: resolveTreasure remaps only Stow and Chest. At steps 1, 2, 5 and 6, a carrier falls through to the ordinary rules. I ran the as-built Source pure and in memory, and it answered:
  - step 5, aboard at the isle, carrying → World:HelmPedestal. It still answers that while standing at the hatch with StowPrompt shown;
  - step 5, ashore on the isle, carrying → World:LadderPort. It still answers that while the IsleLanding BoardPrompt is the ActionButton's prompt, because resolveOffShip counts BoardPrompt only while `s.moored`, and a ship moored at the isle is not `moored`;
  - step 6, aboard in the harbor, carrying → World:HelmPedestal;
  - step 2, aboard, carrying → World:HelmPedestal.
Impact:
- This is M4's core multi-chest loop. A kid moored at the isle at step 5 goes ashore again (AshorePrompt shows: not carrying, MooredAt Isle, not bankable) to take a second chest. The rack holds 6, and about 11 chests buy every look.
- Ashore, the arrow sends that kid off the jetty to swim to the ship's ladder, although the bollard's Board prompt is right there. The ReturnButton is hidden while carrying.
- Aboard, the arrow sends them to the helm pedestal, where no prompt appears: HelmPrompt is hidden, and the server refuses a carrier. The cue points at something the kid cannot use.
- Progress is not blocked, because StowPrompt and DropButton still work unguided. But a 5-8-year-old following the arrow stands at an empty wheel.
Fix: architect → luau-scripter. The architect adds one clause to rule 2b in Scripts Detail: "a chest in hand is guided as Stow at every step", the same principle as U1. It also adds the 8 check rows below to the U3 block of the M2 checks. The luau-scripter then replaces GuideRules:457-467 with the block below. There is no new top-level local (GuideRules peak stays 90), and GuideView, HudController and CourseService stay unchanged. GuideFlow still shows the step's own Guide (applyCue reads `_treasure.flowOf()`), so only the cue changes, as U1 requires.
Current code:
```lua
	-- [U1] A step whose precondition the kid undid is guided as the step that restores it; the step
	-- itself never goes back. No chest in hand or on the rack: Stow is guided as Chest, and Chest
	-- while your ship is not moored at the isle as Isle (CourseService points "Isle" on this test).
	local carrying = s.carrying == true
	local noChest = not carrying and (s.cargoCount or 0) < 1
	if flow == FLOW_STOW and noChest then
		flow = FLOW_CHEST
	end
	if flow == FLOW_CHEST and noChest and s.mooredAt ~= LANDING_ISLE then
		flow = FLOW_ISLE
	end
```
Replacement code (complete block, paste as-is):
```lua
	-- [U1] A step whose precondition the kid undid is guided as the step that restores it; the step
	-- itself never goes back. No chest in hand or on the rack: Stow is guided as Chest, and Chest
	-- while your ship is not moored at the isle as Isle (CourseService points "Isle" on this test).
	-- [review c11 #1] A chest in hand is guided as Stow at every step: the helm refuses a carrier
	-- (HelmPrompt is WhenEmptyHanded), and ashore the IsleLanding bollard boards a carrier with no
	-- swim. So a second chest at steps 5-6 is taken to the hatch, never to the helm or the ladder.
	local carrying = s.carrying == true
	local noChest = not carrying and (s.cargoCount or 0) < 1
	if carrying then
		flow = FLOW_STOW
	elseif flow == FLOW_STOW and noChest then
		flow = FLOW_CHEST
	end
	if flow == FLOW_CHEST and noChest and s.mooredAt ~= LANDING_ISLE then
		flow = FLOW_ISLE
	end
```
Check rows for the U3 block (append after the row `{ w({ treasureStep = 4, atHelm = true, anchorDown = true }), "Button:AnchorButton" },`). Before the fix, the first four rows and rows 6-7 fail; after it, all 8 pass:
```lua
	-- [review c11 #1] a chest in hand outside steps 3-4 is guided as Stow
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:HoldHatch" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", actionPrompt = "StowPrompt" }), "Button:ActionButton" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:IsleLanding" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", actionPrompt = "BoardPrompt" }), "Button:ActionButton" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, inWater = true, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:LadderPort" },
	{ w({ treasureStep = 6, carrying = true, cargoCount = 1, anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor" }), "World:HoldHatch" },
	{ w({ treasureStep = 2, carrying = true }), "World:HoldHatch" },
	{ w({ treasureStep = 5, cargoCount = 1, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:HelmPedestal" }, -- empty-handed: unchanged
```
Proof I ran (Edit, read-only):
- I applied the replacement block to an in-memory copy of the Source (plain find, unique match), then loadstring-ran it in a private environment with the live Balance and Content Sources.
- It returns `0 failed` on the M2 fight rows, all 20 U3 rows, the treasure loop check and the 8 rows above; validate() is empty.
- The as-built Source returns `0 failed` on the U3 rows and the 4 wrong cues quoted under Actual.

#2 [LOW]: The ship finder shows beside the chest beacon at StowChest after the chest was dropped ashore
Location: StarterGui.ShipHud.HudController:385 (CARGO), :488-494 (`_cargo.hideFinder`), :1616-1618 (onOwnShipAttribute CargoCount branch) (mirror: StarterGui/ShipHud/HudController.client.luau:488)
Expected: U1 guides "step 4 with no chest" as FindChest. So, as at step 3 (round 2: "On the isle the chest beacons are then the only cue"), the amber finder hides while the kid is ashore on the isle looking for the chest they dropped.
Actual:
- hideFinder keys on TreasureStep == 3 only.
- At step 4, after DropButton ashore, the guide answers Wait, as intended.
- OwnShipMarker is then enabled, so the finder over MastFlag competes with the dropped chest's beacon and invites the kid back aboard empty-handed.
Impact: This is a second competing cue on a rare path (a drop ashore). It is cosmetic, and the kid is never stuck.
Fix: architect (the U1 note said HudController stays byte-identical) → luau-scripter, at the next touch of HudController. Add the CARGO field, replace hideFinder, and refresh the marker on the CargoCount edge. There is no new top-level local: the patched Source compiles with loadstring plus 34 extra, as before. Run StyLua on the result.
Current code (CARGO, line 385):
```lua
	FindChestStepId = "FindChest", -- the TreasureSteps row where the chest beacons lead
```
Replacement code:
```lua
	FindChestStepId = "FindChest", -- the TreasureSteps row where the chest beacons lead
	StowChestStepId = "StowChest", -- [review c11 #2] with no chest, rule 2b guides it as FindChest
```
Current code (lines 488-494):
```lua
	-- On the isle, looking for a chest: the chest beacons are the only cue, so the finder hides.
	hideFinder = function(): boolean
		return localPlayer:GetAttribute(CARGO.TreasureStepAttribute)
				== Content.TreasureStepIndex[CARGO.FindChestStepId]
			and not _cargo.carrying()
			and _cargo.shipText(CARGO.MooredAtAttribute) == CARGO.LandingIsle
	end,
```
Replacement code:
```lua
	-- On the isle, looking for a chest: the chest beacons are the only cue, so the finder hides.
	-- [review c11 #2] Also at StowChest once the chest has left your hands and none is on the rack
	-- (dropped ashore): GuideRules rule 2b guides that as FindChest.
	hideFinder = function(): boolean
		local step = localPlayer:GetAttribute(CARGO.TreasureStepAttribute)
		local lookingForChest = step == Content.TreasureStepIndex[CARGO.FindChestStepId]
			or (
				step == Content.TreasureStepIndex[CARGO.StowChestStepId]
				and _cargo.shipNumber(CARGO.CargoCountAttribute) < 1
			)
		return lookingForChest
			and not _cargo.carrying()
			and _cargo.shipText(CARGO.MooredAtAttribute) == CARGO.LandingIsle
	end,
```
Current code (lines 1616-1618):
```lua
	elseif name == CARGO.CargoCountAttribute then
		_cargo.refreshCargo() -- [M4]
		refilterAll() -- the WhenBankable and WhenAshore edge
```
Replacement code:
```lua
	elseif name == CARGO.CargoCountAttribute then
		_cargo.refreshCargo() -- [M4]
		refilterAll() -- the WhenBankable and WhenAshore edge
		refreshMarker() -- [review c11 #2] the finder's StowChest test reads CargoCount
```

KID SAFETY:
- Paid grants: no purchases in the place (script_grep MarketplaceService, PurchaseFinished and ProcessReceipt: 0 hits). Doubloons are earned only, and the client never grants.
- ProcessReceipt count: 0; no products are sold.
- PolicyService: not applicable. There are no paid random items and no paid trading. Chest tiers are fixed and shown before pickup, and nothing is tradeable.
- Free text between players: none. The place has no TextBox (the only hit is Studio's own MaterialPicker under RobloxPluginGuiService). The Shipwright is pick-from-list.
- Client-supplied amount/reward/position/outcome: none. The 6 FireServer sites send nothing or indices only: `Cargo_Drop()`, `Shipwright_Buy(slotIndex, optionIndex)`, `Shipwright_Equip(slotIndex, optionIndex)`, `Helm_Command(commandIndex)`, `Cannon_Command(commandIndex)`, `Ship_ReturnRequest()`. Price, ownership and affordability on the client are display gates only.

VERIFIED CORRECT:
- Security:
  - Exactly 2 new FireServer sites: `Remotes.Cargo_Drop:FireServer()` (HudController:738, only while `_cargo.carrying()`) and `Remotes.Shipwright_Buy:FireServer(slotIndex, optionIndex)` (ShipwrightController:666). Both are written exactly so, so R1 matches them by leaf name.
  - Both remotes are resolved with waitRemote/waitFor, and no client script connects OnServerEvent.
  - isOwned (ShipwrightController:215) is display only, by exact token: `table.find(string.split(OwnedCosmetics, ","), row.Id)`, never string.find, plus Default or price 0. onBuyPressed's own gates (open, Ready, one in flight, not owned, wallet ≥ price) only stop useless sends; the server decides.
- Guide (GuideRules/GuideView):
  - The one-cue rule holds: resolveTreasure returns exactly one Cue, and `_guideActive` hides the finder while a World or Button cue shows.
  - resolveFight dispatches first: `if s.fightComplete == true then return resolveTreasure(s) end` (GuideRules:505-507), and the old Off term is gone. The M2 row `s({fightComplete=true}) → Off` still passes through rule 1 (treasureStep nil).
  - Rule 2b's test equals CourseService U2 (CourseService.luau:184-191) for steps 3-4: not Carrying, CargoCount < 1, MooredAt ~= "Isle", TreasureComplete not true, and both skip a Sinking ship. So every helm Wait at steps 3-4 has CompassTarget "Isle".
  - treasurePromptServes and resolveTreasureAtHelm match Scripts Detail rules 3-4, and rules 5-6 match as written.
  - GuideView round-2 items 1-7 are present (:1160-1175, :1231-1232, :1407-1415, :1443-1445, :1682-1698, :1752-1757).
  - TREASURE sits above SHIP_TARGETS (:221 < :264). The Landing kind gives FRAME_NONE in GuideTrail.buildRoute, and GuideTrail and GuideTrailRules are byte-unchanged.
  - The bollard is found with FindFirstChild at the moment of use (:914-923).
- Local budgets (loadstring compile of the live Source with N extra top-level locals after line 1, never run):
  - GuideView +9 compiles and +10 fails ("Out of local registers … exceeded limit 200"), so the peak is 191 as specified;
  - HudController headroom +34 (peak 166);
  - GuideRules +110;
  - ShipwrightController +88.
- Memory and lifecycle:
  - No per-frame allocation. HudController's onHeartbeat adds one GetAttribute and `_cargo.tick`, which returns at once unless a 1-second count-up runs; while it runs, it formats a string only when the shown number changes.
  - GuideView's per-frame worldPoint for the Landing kind returns a Vector3 value. `_treasure.update` and `bollard()` run at the 5 Hz tick and allocate no table.
  - ShipwrightController has no per-frame work.
  - Tracked PickupPrompts are forgotten on AncestryChanged (disconnect, and cleared from _hiddenPrompts and _shownPrompts). DropButton and BuyButton are each connected once, because both ScreenGuis have ResetOnSpawn false.
- Prompt filters: the 6 filters (WhenCarrying, WhenBankable, WhenAshore incl. FightComplete, WhenMooredAt, WhenEmptyHanded, ForUserId) only hide.
  - applyFilter (HudController:1419-1429) re-enables only prompts in `_hiddenPrompts`.
  - The server never writes a prompt's Enabled; the only server `.Enabled` writes are the chest beacon BillboardGui (CargoService.luau:170, :292).
  - PickupPrompt gets WhenEmptyHanded and ForUserId before it is parented (CargoService.luau:326-333), so considerPrompt sees them.
  - The edges match the spec: Carrying, FightComplete, own-ship CargoCount and MooredAt, plus setOwnShip.
  - The template's prompt attributes (read in Edit) match: HelmPrompt and 4 CannonPrompts WhenEmptyHanded, Stow WhenCarrying, Bank WhenBankable, Ashore WhenAshore, IsleLanding BoardPrompt WhenMooredAt=Isle (no OwnerOnly).
- Wallet and cargo:
  - DoubloonLabel is visible only while DataState is Ready or Unsaved.
  - At join it jumps. PlayerData publishes the wallet during load, before markReady, and the first refresh sees the label hidden.
  - A spend jumps. An increase on a shown label counts up over Ui.CountUpSeconds (1).
  - Reduced motion jumps: it is checked at the start and on every tick, so a mid-count change ends the count.
  - Under Unsaved the colour is #9AA0A6, with no suffix.
  - CargoLabel shows while CargoCount > 0 or carrying: "🧰 n/6 · 🪙 V" in amber.
  - DropButton shows while carrying and not AtHelm, not AtCannon and with the Shipwright shut, refreshed on each of those edges. ReturnButton is hidden while carrying (onHeartbeat), so the two never share the slot.
  - GateArrow also shows while CompassTarget ~= "" (:945) and refreshes on a CompassTarget change.
- TutorialPanel order:
  - A live FightComplete sets liveFight, so refreshTreasureRow defers to refreshFightRow, which shows 5/5. Its delayed hide sets fightRowDone and hands the panel to 1/6.
  - Steps 2..6 show n/6. A live TreasureComplete shows 6/6, then hides after Ui.ToastSeconds.
  - A restore at join sets fightRowDone and treasureRowDone at the first loaded read. TutorialService.start runs before markReady, so there is no 5/5 or 6/6 at join under either signal behaviour; under deferred signals the whole join batch settles before a frame renders.
  - TreasureStep=7 arrives before TreasureComplete in the same server frame (TutorialService:309-312). The hide-then-show happens inside one batch, with no visible gap.
  - The DataState branch includes `or _cargo.treasureRunning()`.
  - TreasureStepDone pulses with the no-overwrite rule, and `{treasuresteps}` is filled.
- Scripter deviation (the fight row's delayed hide calls `_cargo.refreshTreasureRow()` in place of `refreshTutorial()`, HudController:883-886): ACCEPTED as equivalent.
  - Once fightRowDone is set, refreshTreasureRow returns false only while FightComplete ~= true, and that needs a Rejoin. Any Ready refresh bumps `_tutorialHideToken`, so the stale timer is a no-op.
  - In the Loading window both versions hide the panel.
  - A direct call would be an unknown global under --!strict, because refreshTutorial is declared at :893, below it.
- Shipwright buy flow:
  - One buy in flight: `_buy` plus a token.
  - PendingRing shows on the buying tile and snaps back after Shipwright.PendingSeconds (1.5) through the token check. It clears when OwnedCosmetics names the row (settleBuys).
  - BuyButton reads "Buy 🪙 N" when affordable and "Find N more 🪙" when short. Interactable is false and Dim is visible when short, when not Ready, or while a buy is in flight. It is hidden when there is no selection or the row is owned.
  - The selection clears when the row is owned and equipped, on close, and when DataState leaves Ready.
  - Tile width is `tile.Size = UDim2.fromScale(1 / math.max(#rows, 4), 1)` (:726). 7 HullStripes tiles come to 57.9x70 px at 844x390, which is at least the template MinTouchSize of 44x44.
  - The preview recolour touches only the clone's HullStripePort/Starboard, SailFull/Half/Furled and MastFlag, all plain Parts.
  - The beacon needs Ready, TreasureComplete, a shut panel, the Shipwright not yet opened, not waiting, and (allDefaults() or canAffordNewLook()). The M3 live-edge hold moved unchanged to onTreasureComplete.
  - Wording is 🪙 numbers only, with no sale, timer, lock, odds or "?".
- Cross-system:
  - Content.TreasureStepIndex, MessageIndex.TreasureStepDone and Balance.Ui.CountUpSeconds, ToastSeconds, Cargo.MaxSlots, Shipwright.PendingSeconds and Guide.TreasureEnabled all exist.
  - GuideRules.validate() is empty on the live Sources, and FLOWS holds 15 rows.
  - The attribute names the client reads have their server writers: Doubloons, ChestsBanked and OwnedCosmetics (PlayerData); Carrying and CargoCount/Value (CargoService); TreasureStep and TreasureComplete (TutorialService); MooredAt and LandingInRange (BoardingService); CompassTarget (CourseService).
  - The UI instances exist as specified: DoubloonLabel (0.71,0.02)/(0.085,0.05); CargoLabel (0.84,0.195)/(0.14,0.06) #FFB43B; DropButton in the ReturnButton slot with MinTouchSize 44; WalletLabel; BuyButton (0.52,0.02)/(0.46,0.18) with Dim at Z4 and Active false; OptionTemplate PriceLabel (1,0.26) Z3; SelectedRing with RingStroke; Check (0.6,0)/(0.4,0.3). All new visuals start Visible false, except WalletLabel.
- M1/M2/M3 for a new player: unchanged, with one change that is in the spec.
  - The new filters pass for anyone not carrying. AshorePrompt waits for FightComplete; Bank and Stow need cargo or a carry.
  - CompassTarget is "" during the course and the fight. hideFinder needs TreasureStep 3, and refreshTreasureRow returns false before FightComplete. The guide's early-return guard is unchanged while `not s.complete`.
  - The spec'd change: GuideView's `s.moored` also reads MooredAt == "Harbor" (:952-955). An M1 kid ashore while their ship is anchored anywhere in the cove is now cued to the gangplank and berth Board, not the ladder. That matches BoardingService's harbor-moored berth board (BoardingService.luau:393-394).
- Conventions: `--!strict` is line 1 of all 4. Only task.* is used. New constants live in the frozen CARGO and TREASURE tables and in the ShipwrightController UPPER_SNAKE constants, and every tunable comes from Balance. Selene reports no undefined names.
- Not confirmed (static read). Checks for the Game Master:
  - (a) #1 in play, after the fix. Part A state at step 5, moored at the isle: AshorePrompt, pick up a second chest. Client `ShipHud.GuideLayer:GetAttribute("GuideCue")` must read "World:IsleLanding"; the as-built code reads "World:LadderPort". Then trigger IsleLanding.Bollard.BoardPrompt; GuideCue must read "World:HoldHatch"; the as-built code reads "World:HelmPedestal".
  - (b) Panel order: in the Fight recorder log, call 3 must show `counter:5/5`, then `counter:1/6` about 3 s later. After Part A's bank it must show `counter:6/6`, with TutorialPanel.Visible false about 3 s later. Also check a DevHooks Rejoin on the Memory store: if Loading→Ready lands in one client frame, deferred handlers read "Ready" at both events, and a seeded fightComplete could log `counter:5/5`. That would be a drill-only artifact (a real join always starts before Ready). Report it as LOW if seen.
  - (c) Count-up: sample `ShipHud.DoubloonLabel.Text` every 0.2 s after the bank. It must show intermediate values and reach "🪙 V" within about 1.2 s. The reduced-motion jump cannot be forced through the MCP and stays untested.
  - (d) Buy flow: tap `Panel.Options.Mint`: SelectedRing.Visible true, BuyButton "Buy 🪙 50" with Interactable true. Tap BuyButton: Mint.PendingRing is visible, then BuyButton.Visible false and Mint.Check visible within 1.5 s. With 20 🪙, select Midnight: "Find 130 more 🪙" with Interactable false.
  - (e) The scripter's LOW #2: no Luau type-checker ran. The MCP exposes no Script Analysis and there is no luau-analyze on this machine. Types never change runtime behaviour, and Selene's undefined-variable lint is clean.

WAITING ON AIDEN:
- None

FIX ORDER: #1 first: the architect adds the rule 2b clause and the 8 U3 rows, then the luau-scripter replaces GuideRules:457-467 and runs the patched M2 checks (expect `0 failed`). #2 (LOW) can ride the same round or the next touch of HudController. The playtester's GuideRules and M2 checks then re-run unchanged.

VERDICT: NEEDS FIXES
