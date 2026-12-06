=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 12 Loot, build step 4: review of build step 3 half B (client, UI, probes), PREPARED OFFLINE, NOT applied
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704; GameId 10773531246; Edit, 152 scripts, read-only chunks only)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s12-step3-b.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md (read whole)
Task: review half B's 9 prepared files (IconRects, UIKit, HubShowpieces, ChestCutscene, Wardrobe, MetaUI, LootProbe [new], WorldProbe, ui/36 chunk) and the half A/B contract from half B's side; nothing is applied.
Scope: MEDIUM — 2 files read in full (LootProbe 1070 lines, ui/36 367 lines) plus every changed hunk of the 7 modified scripts (837 changed diff lines) with its enclosing function and every callee it reaches; 24 integration points checked; out of scope: half A's 11 files except where half B calls them or reads their data (the other reviewer owns them)
Completeness: GAP: the unchanged regions of the 7 modified scripts were not reread, by design (a diff review: my own Node replay of every edits\ list rebuilds new\ from orig\ byte for byte, and orig\ equals summary.json's before bytes and djb2, i.e. the HEAD mirror = Studio); LootProbe and ui/36 read to their last line, counts matched
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- No gate id to judge (remote-audit 0 with handlers 28 / callers 55, exploit-lint 0, content-lint 0, schema-guard 0, selene 0, stylua 0 on the both-halves copy, calc\gate-ab-gm.txt).
- Re-run by me on a copy of calc-b\gate\ab with my three proposed files and half A's current new\PolicyGate.luau overlaid (review-s12b\gate, 155 scripts): MIRROR GATE PASSED, all six gates 0 (review-s12b\gate-review.txt).

ISSUES: 7 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 5)

#1 [MEDIUM]: A Workshop purchase's moment shows the weekly offer's currency and spend, not what was paid
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.Rewards:1381-1390, onBought   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau:1381; confirmed in Studio with script_read)
Expected: Data Flow: Store_Buy's Workshop path answers `Meta_Result Bought { offerId, workshop = true, currency, spend }` (half A StoreService.workshopBuy sends exactly that), and the client's moment shows what was spent.   Actual: Rewards.onBought takes Currency, Spend and the sound only from `offerOf(offerId)`, the weekly Store.Rotation row; nothing on the client reads `workshop`, `currency` or `spend`. Rewards is in neither half's change set (the architecture names no reader).
Impact: under the restricted (Workshop) case, Trail_Sparks and Cape_Knight (rotation rows Gems 150 and Gems 200) fly Gems to the wallet for a 1,500 Gold Workshop buy; the other 65 Workshop items show no spend at all, and the 30 Gems-priced ones play BuyGold. The server charges correctly; the player is shown the wrong currency or nothing.
Fix: luau-scripter — add Rewards to half B's change set (no apply edge; with Theme.KitArt off `workshop` never arrives, so the branch is today's to the byte of behaviour) and read the Workshop fields first. Proven copy: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-s12b\proposed\Rewards.luau — 50953 bytes, djb2 2474255021, 1765 lines (base: the mirror/Studio Rewards, 50417 bytes, djb2 3295405079, 1753 lines); LF, --!strict line 1, StyLua --check and Selene clean with the voxelwars tomls, gate clean. Two exact-string edits make it from the base:
Current code (edit 1, header):
```lua
	its outfit, its title and, when the buy added one, its class. A Gem shortfall reads "120 more Gems needed".
```
Replacement code (edit 1):
```lua
	its outfit, its title and, when the buy added one, its class. A Gem shortfall reads "120 more Gems needed".
	A Workshop item (Slice 12: Bought with workshop, currency and spend) flies the currency and spend the server sent.
```
Current code (edit 2):
```lua
	elseif data.offerId then
		local row = META.Cosmetics.Rows[data.offerId]
		local offer = offerOf(data.offerId)
		queueMedium({
			Title = if row then row.Name else tostring(data.offerId),
			Icon = "Cos_" .. tostring(data.offerId),
			Sound = if offer and offer.Currency == "Gems" then "BuyGems" else "BuyGold",
			Currency = if offer then offer.Currency else nil,
			Spend = if offer then offer.Price else nil,
		})
```
Replacement code (edit 2, paste as-is):
```lua
	elseif data.offerId then
		local row = META.Cosmetics.Rows[data.offerId]
		local offer = offerOf(data.offerId)
		-- Slice 12: a Workshop sale names its own currency and spend (StoreService), which can differ from the
		-- weekly rotation's row for the same id; every other Bought keeps the rotation's.
		local workshop = data.workshop == true
		local currency = if workshop and type(data.currency) == "string"
			then data.currency
			elseif offer then offer.Currency
			else nil
		local spend = if workshop and type(data.spend) == "number"
			then data.spend
			elseif offer then offer.Price
			else nil
		queueMedium({
			Title = if row then row.Name else tostring(data.offerId),
			Icon = "Cos_" .. tostring(data.offerId),
			Sound = if currency == "Gems" then "BuyGems" else "BuyGold",
			Currency = currency,
			Spend = spend,
		})
```
Live parity: without `workshop`, currency = offer.Currency (nil when no offer) and spend = offer.Price, so Currency, Spend and `Sound = currency == "Gems"` equal the old expressions in every case. Verification: walkthrough step 8 (buy Head_PrismHalo at 500 Gems) shows a Gems spend and BuyGems; Cape_Knight bought under t135Policy false shows 1,500 Gold.

#2 [MEDIUM]: C135 mark 8's "Rewards claimed" leg is never set up, so it can pass without being exercised
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.LootProbe c135Index (new\LootProbe.luau:510-640, the tail at 622-639) and game.ServerStorage.VoxelTest.LootHarness t135Begin (new\LootHarness.luau:2320-2323, half A)
Expected: mark 8 passes when "IndexClaimed.Head 2 at 5 / 15 shows 'Rewards claimed'" (Checks table), the proof of MetaUI's new RewardsClaimed copy.   Actual: no command or walkthrough step claims the Head tiers (t135Begin grants only Gold and Gems; t135Owned only owns; LootHarness indexMark reads only ok and real.counts), and c135Index only matches each PageReward text to the rule for whatever the profile holds. On a profile with Head tier 2 unclaimed the RewardsClaimed branch is never shown, and C135 still reaches 12 / 12.
Impact: a K3b precondition (C135 12 / 12) can pass with the new "Rewards claimed" path unproven.
Fix: luau-scripter — both halves, landed together: half A's t135Begin claims both Head tiers (restored by t135End's snapshot like every other IndexClaimed key); half B's c135Index fails unless the Head page actually read Copy.RewardsClaimed. The half B part is in the proven LootProbe copy: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-s12b\proposed\LootProbe.luau — 39153 bytes, djb2 2992131798, 1085 lines (base new\LootProbe.luau 38041 / 2674465517 / 1070; it also carries issues #3, #4 and #5); LF, --!strict line 1, StyLua and Selene clean, gate clean.
Current code (LootHarness, half A):
```lua
	local granted = grant(p, {
		{ Op = "Add", Path = "HubGold", Amount = GRANT_GOLD },
		{ Op = "Add", Path = "Gems", Amount = GRANT_GEMS },
	})
```
Replacement code (LootHarness, half A; StatsService's Max op as IndexService uses it; also make header line 11 read "then HubGold +10,000, Gems +3,000 and IndexClaimed.Head 2"):
```lua
	local granted = grant(p, {
		{ Op = "Add", Path = "HubGold", Amount = GRANT_GOLD },
		{ Op = "Add", Path = "Gems", Amount = GRANT_GEMS },
		-- Mark 8's "Rewards claimed" leg (LootProbe C135Index): both Head tiers claimed while the 15-entry page is
		-- short of found. t135End puts IndexClaimed back with the rest of the profile.
		{ Op = "Max", Path = "IndexClaimed.Head", Value = 2 },
	})
```
Current code (LootProbe):
```lua
local UNLISTED_PAGES = { "Outfit" } -- O1: no Outfit page
```
```lua
	t.IndexPage(INDEX.Order[1])
	if opened then
		t.Close()
	end
	return encode({
```
Replacement code (LootProbe):
```lua
local UNLISTED_PAGES = { "Outfit" } -- O1: no Outfit page
local CLAIMED_PAGE = "Head" -- the page whose tiers t135Begin claims short of every entry (Copy.RewardsClaimed)
```
```lua
	t.IndexPage(INDEX.Order[1])
	if opened then
		t.Close()
	end
	-- Mark 8's "Rewards claimed" leg must have been read, not only matched where it never applied.
	if not table.find(claimedShown, CLAIMED_PAGE) then
		table.insert(
			fails,
			CLAIMED_PAGE
				.. ": Rewards claimed never shown (t135Begin claims both tiers; fewer than all entries found)"
		)
	end
	return encode({
```
(The proven copy also rewrites header lines 29-30 to say the Head leg is always exercised.) Verification: after t135Begin, Server `profile.IndexClaimed.Head` = 2; C135Index real.rewardsClaimed contains "Head"; t135End restored = true.

#3 [LOW]: C135Sheet's control counts a row that never built as a "difference"
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.LootProbe:447-460 (new\LootProbe.luau, c135Sheet)
Expected: the control proves the check catches a wrong chance format.   Actual: `not row or text ~= Percent` adds a missing row to `differs`, so a sheet that never built "fails" the control (53 differences) without proving anything; the real half then fails too, so there is no false PASS, only a misleading control line.
Impact: evidence honesty only.
Fix: luau-scripter — take the proven LootProbe copy (issue #2). Replacement code:
```lua
	local _, controlRows = sheetRows()
	local differs, missingRows = 0, 0
	for _, entry in LootRules.Table("Gem") do
		local row = controlRows[entry.Id]
		if not row then
			missingRows += 1 -- a row that never built proves nothing about the format
		elseif textOf(row:FindFirstChild("Chance")) ~= string.format(PERCENT, entry.Chance) then
			differs += 1
		end
	end
	test.SetSheetBreak("OneDecimal", false)
	test.CloseItems()
	local control =
		{ failed = missingRows == 0 and differs > 0, differs = differs, missing = missingRows }
```

#4 [LOW]: C135Reveal's trail case seeks the hand-turned clock backwards
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.LootProbe:905 (new\LootProbe.luau, revealCase)
Expected: a manual cutscene clock only moves forward.   Actual: trailRead has already sought startedAt + WISP_GAP (0.5 s), but a trail has no ReplaySeconds, so `endAt = startedAt + 0.05` and the final `_Seek(endAt)` turns the scene back 0.45 s (advance re-poses drivers and the wisp at an earlier t). Harmless today, but a reading that rewinds the scene is not the scene a player sees.
Impact: probe fidelity only.
Fix: luau-scripter — take the proven LootProbe copy. Current code:
```lua
	local endAt = startedAt + (every or 0) + REPLAY_SLACK
```
Replacement code:
```lua
	-- Never behind the clock: a trail's reading has already sought WISP_GAP past startedAt.
	local endAt = math.max(seekAt, startedAt + (every or 0) + REPLAY_SLACK)
```

#5 [LOW]: LootProbe's header claims a server cross-check the harness never makes
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.LootProbe:23-24 (new\LootProbe.luau header)
Expected: the header states what is proven.   Actual: it says real carries each chest's chances and prices "for the harness to hold against the server's Table and APPROVED_WORKSHOP", but LootHarness's Sheet mark is `clientMark("C135Sheet")`: only ok and control.failed. (Judged acceptable as a proof: the client's LootRules is the server's module over the same MetaConfig, and marks 2 and 7 hold the server's answers against APPROVED_ODDS and APPROVED_WORKSHOP.)
Impact: a reader trusts a check that does not exist.
Fix: luau-scripter — take the proven LootProbe copy, which replaces those two lines with:
```lua
	                button, and no Chance. The control counts only rows that exist, so a sheet that never built cannot
	                pass for it. real carries each chest's ids and chances and each row's Workshop price as the record;
	                the harness's Sheet mark takes ok and the control (the client's LootRules is the server's module
	                over the same Config, and marks 2 and 7 hold the server's answers against APPROVED_ODDS and
	                APPROVED_WORKSHOP)
```

#6 [LOW]: SeeItemsButton covers the right of the card's PityLine (scripter ISSUE #2: FIX)
Location: ui/36-crate-items.luau:157-169 (new\ui-36-crate-items.luau; target StarterGui.HubPanels.CratesPanel.Body.CrateCard_<Id>.SeeItemsButton)
Expected: "It covers the OddsTable" (UI section).   Actual: the spec's (0.62, 0.64) predates ui/10; in Studio the OddsTable is (0.36, 0.03) / (0.62, 0.55) and the PityLine starts at y 0.60, so the button's bottom 0.07 lies over the PityLine.
Impact: a tap on that strip opens the sheet; harmless.
Fix: luau-scripter — size the button from the OddsTable itself (still 268 x 267 px on the 900 px panel, far over 44). Proven copy: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-s12b\proposed\ui-36-crate-items.luau — 12429 bytes, djb2 3738265905, 369 lines (base 12296 / 2574713669 / 367); StyLua and Selene clean. Current code:
```lua
	local card = cardOf[id]
	make("TextButton", {
		Name = SEE_ITEMS,
		Text = "",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Position = UDim2.fromScale(0.36, 0.03),
		Size = UDim2.fromScale(0.62, 0.64),
```
Replacement code:
```lua
	local card = cardOf[id]
	-- The OddsTable's own box (ui/10 made it 0.55 high), so the tap target ends above the card's PityLine.
	local odds = card:FindFirstChild("OddsTable") :: GuiObject
	make("TextButton", {
		Name = SEE_ITEMS,
		Text = "",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Position = odds.Position,
		Size = odds.Size,
```
(The chunk already asserts each card's OddsTable exists.)

#7 [LOW]: Found Index cells force white over card art (scripter ISSUE #3: OK for now, fix at the next touch)
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:2160-2163 (new\MetaUI.luau, renderers.IndexPanel; unchanged line)
Expected: a found effect entry shows its tinted card art.   Actual: after UIKit.SetIcon tints CosFx.CardImage, the renderer sets ImageColor3 white. It matters only under the ATLAS_V7 = "" rollback (atlas-v7 is uploaded, so the 21 keys have cells; on a failed v7 load watchIcon's repaint tints after the renderer, so that case is right).
Impact: none while v7 stands; an untinted texture under the rollback.
Fix: luau-scripter — at MetaUI's next touch (no proposed copy: one condition). Live-identical: the IndexCell template's Icon is white (read in Studio), cells are fresh clones each render, and showIcon never writes ImageColor3. Current code:
```lua
			if icon and icon:IsA("ImageLabel") then
				-- Missing entries show as a dark silhouette until found.
				icon.ImageColor3 = if have then Color3.new(1, 1, 1) else UI.SilhouetteColor
			end
```
Replacement code:
```lua
			if icon and icon:IsA("ImageLabel") and not have then
				-- Missing entries show as a dark silhouette until found. A found one keeps the template's white, or the
				-- tint UIKit.SetIcon gave its card art (Slice 12, under the ATLAS_V7 = "" rollback).
				icon.ImageColor3 = UI.SilhouetteColor
			end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82 (unchanged); half B adds no Robux path. The Workshop and the featured offer are Gold/Gems buys decided by StoreService on the server; nothing runs on a PurchaseFinished signal on the client (script_grep: PurchaseFinished only in server PassService and a ReceiptService comment).
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:82 (script_grep in Studio).
- PolicyService: gated on the server (half A: CrateService Blocked with PolicyGate.CanBuyRandomItem, failing closed for restricted, error and still-loading; the Workshop only on PolicyGate.IsKnown and not CanBuyRandomItem); half B mirrors it: Workshop UI only on PaidRandomAllowed == false, nil never the Workshop (MetaUI workshopMode, Wardrobe PolicyKnown = attribute ~= nil); every item's exact chance shown before a roll (ItemsSheet from LootRules.Table, "%.2f%%") beside the card's tier odds.
- Free text between players: none. No TextBox in the place (search_game_tree: only a Studio plugin's own); ui/36 creates none and asserts it on read-back.
- Client-supplied amount/reward/position/outcome: none; Store_Buy carries only a cosmetic id (MetaUI buyWorkshop, Wardrobe onMain), Index_MarkSeen a page id; prices, ownership and grants are server-derived.

VERIFIED CORRECT:
- Security: half B adds no handler. The two new Store_Buy callers send an id only: MetaUI buyWorkshop returns unless sheetOn() and the attribute is false, and always under the Studio WorkshopView; Wardrobe fires only for WardrobeRules' Main.Kind "Workshop", which needs state.PolicyKnown and not allowed. Server path (half A, read): RateLimiter.Guard + IsId, featured offer first, then StoreService.WorkshopOffer (Meta.Workshop, IsKnown, not CanBuyRandomItem, LootRules.WorkshopOffer(row, false, os.time())), owned, funds with short/currency. Cloned Index tabs fire Index_MarkSeen(pageId), refused server-side unless IndexListed. LootProbe sends nothing: Rewards._TestApi Preview is local, the IndexPage tool renders without MarkSeen, Buy is inert under WorkshopView. MetaUI._Test asserts Config.IsStudio.
- Live safety, switches off: IconRects FX_ATLAS_ON = KIT_ATLAS_ON and ... is false, Atlas falls through to today's chain, V7Only = {} and Rects unchanged. UIKit: showCardArt returns at the Cos_ prefix for other keys; for a Cos_ key that shows nothing it requires only KitAssets (already loaded live; MetaUI now requires it at load too), whose Enabled() is false, so CosFx is never required; FindFirstChild + require never yields or errors. ChestCutscene: fxSlotOf returns nil at KitAssets.Enabled() before any lazy require; Stop's ClearPreview only with FxSlot; chestKey = crateId (Model nil); the warm de-dupe keeps Wood and Gem; FX_REVEAL and Theme.Fx.Cos.Prefix are in the unswitched Theme literal. MetaUI: CRATE_COPY nil, so sheetOn() false: SeeItemsButton stays hidden, header untouched, closeItems a no-op, policy re-render skipped, sourceText unchanged, "Page complete" kept; LootRules over live rows equals the old inline rules (Blocked = PaidRandom and not allowed; IsOpen = Enabled; PityOf = floor of Pity[Id] with Ids present on both rows; IndexEntries: live ProductOnly rows are all InIndex = false, so All stays 44); IndexListed true for all 9 live pages, so no tab hides; LootProbe spawns only under IsStudio and KitArt. HubShowpieces: PolicyBlocked nil live. Wardrobe and WorldProbe/LootProbe do not load live.
- Hard apply edges, all respected by summary.json's order: (a) 1 Theme before 13 ChestCutscene (FX.FxReveal.Slots/ReplaySeconds/Trail read at module load; an old Theme errors the require and takes Rewards and MetaUI down, live too); (b) 3 LootRules before 15 MetaUI (WaitForChild with no timeout at load; without it the hub UI never loads, live too); (c) 10 IconRects before 11 UIKit (showIcon indexes IconRects.V7Only for every atlas key not in V4Only/V6Only; nil errors, live too); (d) 1, 3, 13 and 15 before 17 LootProbe (Studio only). Soft: 9 before 14 (Workshop case needs both; Theme.Wardrobe only), 16 after 15 (FindFirstChild/onActivated are nil-safe and wire at play Init), 17 after 15 (bounded WaitForChild, then skipped), MetaConfig reads nil-safe in every half B file. Proposed Rewards has no edge; proposed LootProbe needs half A's t135Begin line only to pass C135Index (Studio). Every prefix k >= 10 is publish-safe.
- Data: half B writes no DataStore and changes no schema (StatsService v3 untouched; schema-guard 0).
- Memory and lifecycle: sheet rows are built once per chest and mode, refreshed in place, and destroyed by clearGrid on close, panel change and rebuild (their Buy connections die with them); Icon3D.BindGrid is idempotent (grids[scroller]); cloned tabs are made once per page (found by name afterwards) and hiddenTabs only toggles them. ChestCutscene: the wisp goes into s.Temp before it is parented; Stop runs ClearPreview in its own safely step before Temp and the stage go, and ClearPreview ends the Kill/Win preview shots and the Aura/Stream room entries (CosmeticFx 1062-1069); lookup, start and replay are each pcall'd, and the unguarded wisp step is property math on a part it owns; the Heartbeat driver keeps advancing after End, so replays and the lap continue while the end frame holds; reduced motion: no replays, the wisp still laps. UIKit tintedLabels is weak-keyed. LootProbe: run() pcalls each reading and resetAll() clears OneDecimal, WorkshopView, the sheet, NoFxReveal, the reveal and SetProbe; success paths reset what they set and close what they opened.
- Cross-system: every LootRules call matches half A's signatures (IsOpen, Blocked, PityOf, Table, WorkshopOffer(row, false, now), IndexEntries, IndexListed); every Config key half B reads exists in half A's MetaConfig (Crates.Copy's 10 keys, Rows.Wood.PolicyBlocked, Workshop, Index pages and SeasonPagePrefix, Wardrobe.Copy.Percent (live literal), WorkshopLine/WorkshopButton) and Theme (FxReveal rows; new\Theme.luau 86032 / 3772120740 = summary step 1, so the scripter's ISSUE #1 repair holds on half B's side); WardrobeRules CaseState PolicyKnown/Now and Main { Kind = "Workshop", Key } match Wardrobe; CosmeticFx wantsOf reads dress.Aura and dress.DropTrail, the trail stream needs Wear.AttachTrail's ribbon on HumanoidRootPart (newMarker: Transparency 1, Anchored, no collide, query or touch); FX_CELLS 21 of 21 equal art/icons/icons-v7.json; ATLAS_V7 = art/kit/fx/uploaded-fx.json IconAtlasV7 and is in content/assets.json; Studio (read-only): IndexPanel.Body.Pages is a vertical ScrollingFrame with AutomaticCanvasSize Y (12 tabs x 44 px scroll inside 485 px), HubPanels ZIndexBehavior Sibling (sheet z 4 over Body z 1 and TitleBar z 3), DropTrailTab carries KitPress (a clone gets BindPress through BindTree's DescendantAdded), OddsTable.Header is a TextLabel, place ids match ui/36's asserts, 152 scripts; LootHarness evidence shapes match (clientMark: ok and control.failed; indexMark: ok, control.failed, real.counts vs IndexService.Entries). My Node replay: all 10 half B lists (and both whole alternates) rebuild new\ byte for byte; new\ and orig\ match summary.json for every step except PolicyGate (below).
- Contract gaps (scripter's numbering): #1 Percent from Wardrobe.Copy: OK (the same "%.2f%%" row, so the sheet and the room read alike). #2 local "Workshop" word: OK (a display word, not a tunable; Crates.Copy.WorkshopSource is a one-line move if wanted). #3 WorkshopView: OK (Studio-only inside the asserted _Test, Buy inert, cleared by WorkshopView(nil) and resetAll, not called by LootHarness). #5 evidence shapes: OK for what the harness reads; the header overclaim is issue #5. #7 replay timing: OK (from the RarityPop cue's clock: about RarityPop + one frame in play; the probe's endAt accounts for its seek). #8 client clock: OK (display only; the server decides on os.time(); S0 has no season boundary).
- PolicyGate contract (half A, read where half B reads its attribute): new\PolicyGate.luau changed on disk at 09:31 during this review (now 3213 bytes, djb2 2879037427, 94 lines); its _TestClear now sets PaidRandomAllowed to nil, as a live client before the first answer, so the Studio "pending" fixture shows no Workshop. The version summary.json chains (3111 / 1733114409) published false, which would show a "pending" player the Workshop sheet and the Wardrobe Workshop button (Store_Buy then refused "rotation"). Keep the 09:31 version; summary.json's digest chain from step 4 on is stale.
- Conventions: --!strict on line 1 of all nine files and the three proposed copies; task.* only, no wait/spawn/delay/loadstring; LF only; new tunables come from Theme and MetaConfig; probe tolerances are named test constants and ui/36 geometry is chunk geometry (precedent); StyLua and Selene clean.
- Not confirmed (static read): the 53-row sheet's texture and frame cost (Test 7 hub), reveal placement, replay timing and the Room cap in real play (C135Reveal, walkthrough step 7), tab scrolling and sheet text truncation on a phone (ui-designer 4b, Test 5), the Workshop buy moment after issue #1 (walkthrough step 8). Note for S1: a Crate_Open "closed" answer reads Rewards' "Not right now" and Crates.Copy.Closed is read by nothing; unreachable under S0 (closed cards are hidden).

WAITING ON AIDEN:
- None new from this review (asks 73 session and 74 save stand as filed).

FIX ORDER: #2 lands as a pair (half A's t135Begin line with the proposed LootProbe, which also carries #3, #4 and #5); #1 any time (Rewards: new step, no edge; after step 15 suggested); #6 by running the proposed ui-36 chunk as step 16; #7 at MetaUI's next touch. Game Master: re-chain summary.json from step 4 (PolicyGate 3213 / 2879037427), replace steps 16 and 17 with the proposed bytes, add the Rewards step, re-run mirror-gate, then call me again.

VERDICT: NEEDS FIXES
