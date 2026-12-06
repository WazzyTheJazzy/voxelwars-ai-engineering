=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 1 (one-shot folder mode), step 4 review, lens A: SERVER
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/12-luau-reviewer-server.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2.md (Drop 1 delta, read in full) + T-Interactive/games/giant-pumpkin/architecture.md (v1, read in full)
Task: Server-lens review of Drop 1 in the live game (real saves in GiantPumpkinPlayer_v1, real Robux): Main, GardenService, ShopService, MonetizationService, Analytics (new), RibbonLadder (new), PumpkinLook (new), Config Balance/Content/Products/Portraits. PlayerData, PlayerSchema, RateLimiter, ShopSecrets and DayMath were checked as unchanged.
Scope: FULL (server lens). 11 scripts read in full (5,358 lines). 10 integration points checked: PlayerData.update/canWrite/waitForWritable/saveNow contract (PlayerData:1051-1188); client Notify.onNotify; the 8 FireServer call sites; the Remotes inventory; patch/sign/display/board/stall world pieces; the WeightTag v2 template; Assets.Fx; the Products real-id rule; Balance key readers across the mirror; the Analytics engine members. Out of scope: the 16 client scripts (lens B), read only where a server contract meets them. PlayerData, PlayerSchema, RateLimiter, ShopSecrets and DayMath were not re-read: they are byte-identical to db7a338 (git diff) and to the v39 manifest (Studio djb2).
Completeness: every in-scope script read to its last line; line counts match the Studio inventory (Main 354, GardenService 2283, ShopService 453, MonetizationService 428, Analytics 193, RibbonLadder 150, PumpkinLook 226, Balance 364, Content 701, Products 115, Portraits 91). Studio equals the mirror by djb2 for all 32 scripts (execute_luau inventory against .mirror-manifest.json, 2026-10-12T03:28Z).
Play session: none (get_studio_state: Edit only; I started none). Every execute_luau chunk was read-only: inventories, loadstring compile checks, and pure-module tests through a private require with no DataModel writes.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- My own checks agree with a clean gate: 7 OnServerEvent handlers and 0 OnServerInvoke; 8 client FireServer call sites, every one a literal `Remotes.<Name>:FireServer`; 1 ProcessReceipt assignment; no PurchaseFinished handler on any client; no loadstring; no bare wait/spawn; no DataStore call in changed code; PlayerSchema hash 387829165 = v39.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#1 [LOW]: checkConfig does not parse the look data that the paid harvest path depends on
Location: ServerScriptService.Services.GardenService:1939-1952   (mirror: src-mirror/ServerScriptService/Services/GardenService.luau:1939)
Expected: the module header's promise holds ("a play session never stops on a decoration"), and config errors in the scale-show look fail at boot, the way B10.9's ribbon and blend asserts do.   Actual: checkConfig asserts each mutation's Index column, multiplier and blend. It does not check that fxKey and soundKey exist, and it does not parse any colour hex: the crop palettes and mutation body/ribs/faceHex (PumpkinLook asserts them), lightHex, or the ParticleStyles fallback colour. Today every value is valid: all 35 crop x look combinations compute, the 4 fxKeys and their Assets.Fx Attachments exist, and every soundKey has a Balance.Audio row. So there is no live bug.
Impact: if a future Content row has a typo (Content is edited weekly), startScaleShow (onHarvest:1595) throws after the harvest update has committed. The player is paid, but the whole WeighSlot..Harvest group, publish, board, shout and analytics are skipped. The pumpkin model is also orphaned on the slot: it has already left patch.grown, so releasePatch never destroys it. A bad crop palette hex throws inside refreshSlots on every 5 s tick and stops that tick for the players iterated after the owner. v1 had the same failure mode through Color3.fromHex. Parsing the colours at boot turns either case into one loud boot error in Studio, before Alt+P.
Fix: luau-scripter — replace the mutation loop in checkConfig with the block below. All of its locals are inside checkConfig, so the module-scope local count does not change. The block compiles in place (in-memory loadstring of the patched Source), passes on the current config, and is clean under the vendored Selene and StyLua with the game's configs.
Current code:
```lua
	for _, mutation in Content.Mutations do
		assert(
			columns[mutation.id],
			"GardenService: mutation " .. mutation.id .. " has no Index column"
		)
		assert(mutation.multiplier > 0, "GardenService: bad multiplier for " .. mutation.id)
		assert(
			mutation.blend <= 1
				and (if mutation.festival then mutation.blend >= 0 else mutation.blend > 0),
			"GardenService: mutation "
				.. mutation.id
				.. " needs a blend in 0..1 (above 0 unless festival)"
		)
	end
```
Replacement code (complete function or block, paste as-is):
```lua
	for _, mutation in Content.Mutations do
		assert(
			columns[mutation.id],
			"GardenService: mutation " .. mutation.id .. " has no Index column"
		)
		assert(mutation.multiplier > 0, "GardenService: bad multiplier for " .. mutation.id)
		assert(
			mutation.blend <= 1
				and (if mutation.festival then mutation.blend >= 0 else mutation.blend > 0),
			"GardenService: mutation "
				.. mutation.id
				.. " needs a blend in 0..1 (above 0 unless festival)"
		)
		assert(
			type(mutation.fxKey) == "string"
				and mutation.fxKey ~= ""
				and Balance.Audio[mutation.soundKey] ~= nil,
			"GardenService: mutation "
				.. mutation.id
				.. " needs an fxKey and a Balance.Audio soundKey"
		)
		-- Every colour the scale show and the fallback particles paint, parsed at boot: a bad hex stops
		-- the boot in Studio instead of throwing after a paid harvest has committed.
		local lightHex = mutation.lightHex
		if lightHex then
			local _light = Color3.fromHex(lightHex)
		end
		local style = Content.ParticleStyles[mutation.particles]
		if style then
			local _particles = Color3.fromHex(style.colorHex)
		end
		for _, crop in Content.Crops do
			PumpkinLook.colors(crop, mutation)
		end
	end
	for _, crop in Content.Crops do
		PumpkinLook.colors(crop, nil) -- the plain look every planted pumpkin is painted with
	end
```

#2 [LOW]: Config.Portraits is frozen only one level deep
Location: ReplicatedStorage.Shared.Config.Portraits:90   (mirror: src-mirror/ReplicatedStorage/Shared/Config/Portraits.luau:90)
Expected: B9 says "data, frozen", and every other Config module (Balance, Content, Products) deep-freezes.   Actual: `table.freeze(Portraits)` freezes only the top table. Portraits.Crops, each Crops[cropId] row and Portraits.Items stay writable; an Edit-mode require confirms Items and Crops are not frozen.
Impact: none today (no code writes to it). A stray write in any server or client module would silently change the portrait or rosette image that every later reader on that side shows.
Fix: luau-scripter (or the Game Master, who writes this file) — replace the last line with the deep freeze below. Checked: the patched Source compiles; Crops, Crops.patch and Items come back frozen; Portraits.image still returns "rbxassetid://88928224188100" for Rosette_Gold and "" for nil; Selene and StyLua are clean.
Current code:
```lua
return table.freeze(Portraits)
```
Replacement code (complete function or block, paste as-is):
```lua
local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

return deepFreeze(Portraits)
```

#3 [LOW]: Two Balance.Motion keys have no reader
Location: ReplicatedStorage.Shared.Config.Balance:226 and :231   (mirror: src-mirror/ReplicatedStorage/Shared/Config/Balance.luau:226)
Expected: every Balance key has a reader. B12 names PatchView as the reader of Motion.FloatScaleMax ("idle under 6%") and PatchView/Fx as the readers of Motion.MaxFlashHz, and playtester Test 6 requires "none unused".   Actual: no other mirrored script mentions either name (word-boundary search of all 31 other scripts). The other 217 checked keys all have a reader.
Impact: no player impact. Test 6 will fail on it, and the 6% float and 3 Hz flash caps are not enforced through config.
Fix: luau-scripter (client half) — if the client-lens report has the two keys read where the float and pulse motion is built, drop this item. Otherwise retire them by replacing the Motion block below.
Current code:
```lua
	-- Motion tokens (architecture-v2 A3).
	Motion = {
		PopSeconds = 0.18,
		SettleSeconds = 0.35,
		LeaveSeconds = 0.2,
		CountMinSeconds = 0.6,
		CountMaxSeconds = 1.2,
		FloatSeconds = 2.5,
		EaseCamSeconds = 0.6,
		FloatScaleMax = 0.06,
		SwayDegrees = 2,
		SwellOvershoot = 0.06,
		SwellMinStepFraction = 0.03,
		PlotInvitePulseSeconds = 2.2,
		MaxFlashHz = 3,
	},
```
Replacement code (complete function or block, paste as-is):
```lua
	-- Motion tokens (architecture-v2 A3).
	Motion = {
		PopSeconds = 0.18,
		SettleSeconds = 0.35,
		LeaveSeconds = 0.2,
		CountMinSeconds = 0.6,
		CountMaxSeconds = 1.2,
		FloatSeconds = 2.5,
		EaseCamSeconds = 0.6,
		SwayDegrees = 2,
		SwellOvershoot = 0.06,
		SwellMinStepFraction = 0.03,
		PlotInvitePulseSeconds = 2.2,
	},
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:237-282 (grantReceipt, reached from processReceipt:301-310). Pass effects turn on only after the server-side PromptGamePassPurchaseFinished is confirmed with UserOwnsGamePassAsync (:188-210, v1, unchanged). No client connects to any purchase-finished signal.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385 (script_grep "ProcessReceipt").
- PolicyService: not applicable. There are no paid random items: mutations are free and rolled from real age, the products grant fixed coins or tokens, and ribbons are deterministic. There is no paid trading.
- Free text between players: none. A DataModel scan finds no TextBox anywhere. Server-written text comes from Content rows. A DisplayName appears only as an argument of a fixed template (OwnerSign, BoardRow, DisplayIdleHolder, Shout* rows) and alone on the scale display's NameLabel, as in v1. Ui_Notify sends a string only in Shout* rows (GardenService:1065-1072).
- Client-supplied amount/reward/position/outcome: none. The 7 handlers take slotIndex (1..5), seedIndex or stockIndex (1..#Crops), or nothing. Weights, mutations, coins, ribbon rungs and bonuses, facts and the show attributes are all computed on the server.

VERIFIED CORRECT:
- Security:
  - Every handler starts with RateLimiter.allow: onPlant (GardenService:1294), onWater (:1357), onBoost (:1403), onHarvest (:1518), onBuySeed (ShopService:204), onBuySlot (:255), onGiftClaim (:296).
  - After the rate limit, each handler keeps v1's order: wholeInRange type and range check; patch, canWrite and profile (slotRequest :1284-1291); unlocked; state; reach (:1266-1273); one update that re-checks inside the mutator; then publish. A per-function diff against db7a338 shows only analytics lines and TOKENS_PER_BOOST (= 1, v1's literal).
  - No new remote: ReplicatedStorage.Remotes holds exactly the 8 RemoteEvents, and the Edit DataModel has no other remote or bindable.
  - Facts cannot be forged: WeighSlot, RibbonEarned, PersonalBest, FairRecord, IndexNew and FirstWeighIn come from the committed outcome and from pickShout over server state (:1604-1627). They go only to the owner through FireClient. Nothing listens to Ui_Notify on the server.
  - Rows 18-24 carry numbers only (GardenService.notify:397-410). Client Notify.onNotify (Client.Notify:240-273) accepts every new layout: finite numbers or nil, and a string only on Shout* rows.
  - MonetizationService against db7a338 adds only: the header comment, the Analytics require, endingCoins and endingTokens (reset at the mutator top :250-251, set after the grant lines :257-258), and Analytics.purchase inside `if paid`, after publish and the PurchaseThanks notify (:272-279). The decision, returns, ledger check, trimLedger, the saveNow-before-publish order and the pass effects are byte-identical.
  - Analytics never yields or throws into a caller. run (Analytics:63-71) is task.spawn plus pcall: the caller only builds a closure, a yield inside AnalyticsService suspends only the spawned thread, and a failure warns once per server. Amounts of 0 or less are skipped (:98).
  - Require-time risk, judged acceptable. Analytics's module scope is one GetService and two Enum lookups. AnalyticsService (with LogEconomyEvent and LogOnboardingFunnelStepEvent) and all 6 Enum items GardenService, ShopService and Analytics use resolve on Studio 0.742. Main requires Analytics first (Main:105), so a failure would stop the whole boot loudly in Studio (Test 8), not silently drop ProcessReceipt alone. GardenService and ShopService resolve the same Enums at module scope, so wrapping Analytics alone would not reduce the risk.
- Data:
  - PlayerSchema, PlayerData, RateLimiter, ShopSecrets and DayMath are byte-identical to db7a338 (git diff) and to the v39 hashes (Studio djb2 387829165 / 4214509215 / 2139290368 / 3512674738 / 3223637575). Schema-guard 89926e7981727ccb is unchanged.
  - The ribbon grant is inside the harvest's single PlayerData.update (:1544-1588). The outcome resets at the mutator top (:1545). previousHeaviest is read from records.heaviestLbs in the same draft (:1552). Rungs are paid only when lbs exceeds that record (:1556-1566), through RibbonLadder.crossed(previous, lbs), which takes only rungs above the previous record.
  - Bonuses are floor(lbs x CoinsPerRungLb) (RibbonLadder:30-32), so drafts stay whole and reconcile-clean. coinsEarned counts the sale only (:1555).
  - Rungs at or below a pre-Drop-1 record never pay: crossed starts strictly above records.heaviestLbs, which only rises.
  - RibbonLadder.crossed, tierFor and nextAbove matched a brute-force rung list on 4,000 random (old, new) pairs. D7 cases: 90->126 pays Green +100; 300->260 pays nothing; 2,500->3,100 pays ordinal 6, +3,000. Also: 0->2,000 pays 3,850; 2,999->3,000 and 3,000->4,000 each pay one repeat; a jump to 1e9 is capped at 40 rungs.
  - No new saved field: every draft write in the three services is a v1 field.
  - Welcome back only reads: it compares the as-loaded and settled snapshots and sends notifies (:1747-1773, :1782-1795). Unsaved or Failed sessions get none, because settle returns false.
- Memory and lifecycle:
  - No new player-keyed table. _patchOf, _ready and _waiting are cleared in GardenService.clear (:1800-1820); _owned and _confirming in MonetizationService.clear (:372-375).
  - New threads are token-guarded: scheduleIdleDisplay (:1135-1143); fly and endShow are v1.
  - takePatch and releasePatch are symmetric (:1667-1690): owner, OwnerUserId, owner sign text and SubLabel, FreeDecor parent, slot attributes and signs. setDecorShown checks the parent first, so it is idempotent (:1657-1665).
  - init connects once, behind the _initialized guard. No server script writes a CFrame on an NPC, the cart, the pony or bunting (B1 reviewer check; the only server PivotTo calls are on pumpkins and the owner's character).
- Cross-system:
  - The harvest group order (:1608-1627) is B3's: WeighSlot, RibbonEarned per rung ascending, PersonalBest, FairRecord, IndexNew, FirstWeighIn, RowComplete, then Harvest last. Nothing yields between them: they are FireClient calls only, and startScaleShow's fly is task.spawn and yields inside its own thread.
  - The show attributes are set before the reparent into ScaleShow (:1225-1234), the tag is turned off (:1220-1223), and LandAt = GetServerTimeNow + FlightSeconds. The idle display is written at init and 30 s after the last weigh.
  - Sign rules (signShownFor :806-814): only the next bought slot shows a sign. The pass slot shows one only while locked, after at least one harvest, and while Products.PassByKey has ExtraSlot (Products skips id 0). Unowned patches hide every sign. Title and PriceLabel are written once (:2223-2246).
  - Every world piece the server looks up exists in this place:
    - 6 FreeDecor tagged with PatchIndex 1-6, and no stale ServerStorage.FreePatchDecor;
    - 24 PriceSign + PriceSignStakes + SignGui Title/PriceLabel;
    - 6 OwnerSign OwnerLabel + SubLabel;
    - one each of DisplayGui NameLabel, KindLabel and WeightLabel;
    - BoardGui Title and Row1-3, and the StallLabel;
    - WeightTag v2: WeightLabel, GrowBar, Fill, RipeBadge (TextLabel), TierRosette (ImageLabel);
    - the template Rosette;
    - Assets.Fx FrostFlecks, GoldSparkle, MoonMotes and JackGlow as Attachments, all Archivable.
    Every piece also has a warn-and-skip path (noteMissing, warnOnce or a nil-safe setter). ScaleTower is never looked up: ScaleDisplay is found by a recursive search under Map.
  - Content.Messages 1-17 are unchanged in order, with 18-24 appended. Crops and GiftTiles are identical to v1, and Mutations shares and multipliers are unchanged (fields only added). Balance's economy groups (RemoteCooldowns, Data, Garden, Mutation, Shop, Slots, Index, Records, Shouts, Tutorial, Monetization) are identical to v1, except the added Slots.PassSignAfterHarvests. Products ids are unchanged; only the 7 blurbs changed. Every server Text key has a reader.
  - Analytics matches B6. Funnel steps: Spawn (Main:170-172), FirstPlant and Replant (:1347-1353), FirstWater (:1396-1398), FirstHarvest (:1508-1510) and FirstSeedBought (ShopService:247-249), each after its transition commits. Harvest economy events are logged in order (sale, each rung, row) with a running balance (:1476-1511). Seed and plot Sinks and the gift TimedReward are in ShopService; the Boost Sink is at :1441-1448.
- Conventions:
  - --!strict is the first line of all 32 scripts. task.* only. Every in-scope script compiles (loadstring compile check in Studio).
  - GardenService's main chunk has 167 module-scope locals by my parser (the scripter counted 166; v1 had 170), 33 under Luau's 200. Drop 1's names and constants went into the NAME, ECONOMY and MESSAGE tables. Future reviews of GardenService should re-count.
- Not confirmed (runtime only; play sessions are not mine):
  - D4/D5: a CoinsS and an InstantGrow receipt, with the Analytics line present.
  - D7: ribbon payouts and RibbonEarned notifies from seeded records.
  - D8: DevHooks Analytics 50 shows funnel 1-6 once and in order, Sale_patch, Seed_patch, Gift_Day1 and CoinsS with endingBalance = Coins.
  - D9: WelcomeBack floats after seeding lastSeen = now - 3600; Slot5's sign appears after the first harvest; FreeDecor leaves when a patch is claimed and returns when it is freed.
  - Test 8: the server boots with no "not built yet" or "Analytics:" warning.
  - A second client sees Show_<UserId> carry Lbs and LandAt, and the scale display goes idle 30 s after a weigh.
  - Live AnalyticsService acceptance of the string transactionType can only show after release (Creator Hub funnels). A rejection would stay inside Analytics's pcall and warn once.

WAITING ON AIDEN:
- pricing: (carried; already in state.json v2) the coin-bag store lines read "+3,000 coins" / "+15,000 coins" / "+60,000 coins" instead of the coin glyph (same items, amounts, ids and prices). Keep them, or revert the three Products blurbs?
- live_publish: (carried; already in state.json v2) the Drop 1 release. Only Aiden's Alt+P publishes this unpublished work, after the full quality gate.

FIX ORDER: n/a (three independent LOW items for the scripter's next touch; #3 waits on the client-lens report)

VERDICT: PASS
