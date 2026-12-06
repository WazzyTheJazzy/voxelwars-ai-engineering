<!-- Filed by the Game Master from luau-reviewer's returned message (its harness forbids writing report files). 2026-11-12. Findings, locations and replacement code verbatim; the VERIFIED CORRECT list condensed. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", build step K2 (Class Kits, client half), review round 1, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Architecture: reports/v1/roblox-architect-class-kits.md + reports/v1/game-master-class-kits-amendments.md (A1-A4 win) + architecture-wardrobe.md (sections 4, 7, 8)
Task: review K2 (ui/32 chunk, MetaUI, Rewards, KitProbe, KitHarness, MetaConfig/Theme rows) against A1-A4 and the 2a API; judge the Foreman findings; return VERDICT.
Scope: MEDIUM. Read in full: KitProbe 737, ClassKits 110, ClassKitService 272 (1119 lines). Every changed line of the other five, from the mirror's git diff, which matches Studio byte for byte: MetaUI +616, Rewards +55/-5, MetaConfig +5, Theme +41, KitHarness +335/-7. 14 integration points:
- MetaUI: helpers 170-300, robuxPrice 380-420, closePanels/openPanelNamed 520-660, the ClassesPanel renderer 760-812, offer helpers 1060-1125, Init 2450-2780.
- Wardrobe: landOnto, resetOffer, finish, runAfter, TryOpen, Close, OpenOnto, ShowOffer, HideOffer, SetOfferHook, render.
- UIKit: ApplyPhoneRows, phoneTargets, WatchPhone, SetButtonState, SetIcon, Cards.
- StoreService promptFrom 80-165; RateLimiter.Guard and IsId; Main.server 200-225; WardrobeProbe 268-280 and Init; TrainingHarness 4535-4600; Theme.Wardrobe layout rows 1236-1290; MetaConfig Packs/ClassKits 880-1080.
Out of scope: StatsService, ReceiptService, CosmeticService, PolicyGate, Wardrobe internals and other 2a files (hashes unchanged; reviewed in K1 and 2a). The ui/32 and ui/99 Edit chunks were only skimmed.
Completeness: GAP: the pre-existing MetaUI lines outside the K2 hunks and those ranges, and the unchanged bodies of Rewards, MetaConfig, Theme and KitHarness, were not re-read. The hashes and the diff show no existing line changed. Tails checked live for all six files (`return <Module>`); each starts `--!strict`; every bytes/djb2 equals the scripter's report.
Play session: none (Edit only).

FOREMAN FINDINGS: master gate 0 findings (MIRROR GATE PASSED). Master remote-audit is blind to `Net.Get("X")` (handlers 0), so R1/R3 were done by hand; plus 1 preview finding from branch claude/youthful-engelbart-82f669 @ af6cdc2a.
- R1 (by hand) ClassKit_Buy — PASS.
  - Caller: MetaUI:1375 `buyKit`, the only FireServer. It sends a pack key from Products.ClassKitOrder or the open sheet's key.
  - Handler: ClassKitService:257 → `buy` 194-231. Checks in order:
    - RateLimiter.Guard(player, "ClassKit_Buy", true, true): gap Remote.Gaps.ClassKit_Buy 1 s, player present, loaded, not in a match;
    - RateLimiter.IsId (string, 1-32);
    - existence `rows[kitKey]` with Kind == "ClassKit", else silent;
    - GemRefusal: notloaded → owned → classfirst → disabled → funds.
  - The client never sends an amount, reward or class.
- R3 (by hand) ClassKit_Buy — PASS. `kitKey` indexes server Packs; price, contents and classes come from the row and the profile (GemOps, newClasses).
- R1/R3 (by hand) Store_PromptProduct("Bundle_Champion") — PASS.
  - Callers: MetaUI:1389 `promptBundle` (returns first on Preview, Owned, OnSale and IsOnSale), :1959 (Gem packs, Products.Order only), :1971 (Starter).
  - Handler: StoreService:156 → promptFrom 118-136. Checks: Guard (gap 2, loaded); IsId; `rows[packKey]` exists; PackRefusal notloaded → Kind ClassKit "disabled" (A4) → owned → classfirst → IsOnSale.
  - Then PromptProductPurchase only; the grant happens solely in ReceiptService:82 ProcessReceipt.
  - The bundle's A2 eligibility is display pacing only and the server does not re-check it. Acceptable: a prompt is the player's own purchase and sells exactly what the row says.
- R1 ServerStorage\VoxelTest\TrainingHarness.luau:4564 (preview branch) — FALSE POSITIVE.
  - `handlers.tUiWatch` (4560-4569) is a Studio-only counter: an extra OnServerEvent listener on an existing remote named by `args.remote`, which comes from the server-side HarnessCall BindableFunction, never from a client.
  - It reads no client arguments and changes no state; the remote's own game handler keeps its validation.
  - It loads only through MetaHarness under Main.server.luau:208-222 `if Config.IsStudio`.
  - GATE-CLEAN → issue #3.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 2)

#1 [MEDIUM]: A stale "Get Gems" return reopens an older offer sheet when the Shop closes, with no tap
Location: StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:1344-1356 (`openOffer`). Related: pendingReopen is set at :1548 (pressAltLink), consumed at :596-598 (closePanels) and :1561-1572 (reopenOffer), and cleared only by openPanelNamed(non-Shop) at :637-639. (mirror: StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau:1344)
Expected: "Nothing opens an offer by itself" (spec 5.5, MetaUI header, A4). The sheet comes back after Get Gems only for the Kit the player left it for.
Actual:
1. "Get Gems" on Kit X sets pendingReopen {X}, and the Shop opens.
2. In that Shop the player taps "Try on" on Kit Y. openOffer → Wardrobe.OpenOnto → BeginRoom leaves the Shop without closePanels, so {X} survives.
3. The player closes the room. runAfter (Wardrobe:1591-1596) reopens the Shop via openPanelNamed("ShopPanel"), which keeps the pending return.
4. The player presses Q. closePanels sees `was == "ShopPanel"` and calls reopenOffer, and the room cuts in again on Kit X's sheet.
KitProbe "Unprompted" cannot catch this: it exempts any surface within PROMPT_WINDOW of `reopenAt` (KitProbe:330-333).
Impact: once Kits are on sale (K3, or DevKitSale in Studio), closing the Shop can put a paid-offer sheet in front of a player. That breaks the no-unprompted-offer rule C150 is meant to prove. It is not exploitable, and not reachable live as shipped.
Fix: luau-scripter: clear pendingReopen at the top of openOffer. reopenOffer already clears it before its deferred openOffer, so the designed return still works.
Replacement code (complete function):
```lua
local function openOffer(source: string, key: string, from: string?)
	local pack = ClassKits.Pack(key)
	if not pack then
		return
	end
	-- A sheet the player asks for now replaces any Get Gems return still waiting for the Shop to close.
	pendingReopen = nil
	local origin = from or OFFER_FROM[openPanel or ""] or OFFER_FROM[ROOM_PANELS.Locker]
	if Wardrobe and Wardrobe.On() and Wardrobe.OpenOnto(source, key, origin) then
		return
	end
	openShopAt(
		if pack.Kind == KITS.Kind then KIT_CARD_PREFIX .. tostring(pack.ClassId) else CHAMPION_ROW
	)
end
```
Verification (play, after the fix):
1. kitBegin; kitGems { gems = 100 }.
2. Shop → KitCard_Knight.TryButton → sheet → PriceRow.AltLink "Get Gems"; the Shop opens at GemsTitle.
3. KitCard_Medic.TryButton → BackButton → the room's CloseButton; the Shop reopens.
4. Press Q. Expect, 1.5 s later, `Wardrobe.Debug().state == "Closed"` and `LockerPanel.WardrobeOffer.Visible == false`. Before the fix the room reopens on ClassKit_Knight.
5. Regression: Get Gems → Q with no other sheet between; the Knight sheet must still come back once.

#2 [LOW]: WardrobeOffer.Chips (and AltLink) run under the PriceRow on the phone's Collapsed sheet (scripter ISSUES #2)
Location: StarterGui.HubPanels.LockerPanel.WardrobeOffer.Chips: saved Position (0,8),(0,64), Size (1,-16),(0,194), with a UIListLayout. Theme.Wardrobe layout Elements (Theme:1256-1283) has Collapsed rows for BackButton, PriceRow (196x56, bottom right), GemButton, RobuxButton and AltLink (160x44, left of the PriceRow), but none for "WardrobeOffer.Chips". (mirror: ReplicatedStorage/Shared/Theme.luau:1256)
Expected: no overlap on the phone sheet (spec 5.7, board).
Actual: the full-width chip list under the 210 px Collapsed sheet passes under both the 196x56 price button and the 160x44 AltLink; Chip3's State label is covered.
Impact: none live as shipped. Once K3 turns a Kit on, phone players get a cramped sheet. The class chip's Label still carries the class line.
Fix: a layout data row, not logic.
- ui-designer decides the values in step 4b: chip height or columns that clear the bottom 56+16 px band, and the AltLink's 160 px left of the button. The scripter's (1,-228) width alone does not clear the AltLink.
- luau-scripter then writes one Elements entry `{ Path = "WardrobeOffer.Chips", Collapsed = { … } }` into Theme.Wardrobe (Theme is a ModuleScript Source).
- ui/99's room() block judges it with AltLink and PriceRow both visible.
- It must close before K3 sets GemEnabled true; at that point it becomes MEDIUM.

#3 [LOW]: GATE-CLEAN for the preview R1 (TrainingHarness:4564); remote-audit still blind on master
Location: ServerStorage.VoxelTest.TrainingHarness:4560-4569 (mirror: ServerStorage/VoxelTest/TrainingHarness.luau:4564); T-Interactive/pipeline/lib/gates/remote-audit.mjs (master).
Expected: the gate pairs every live handler with a client caller and stays quiet on Studio-only test listeners.
Actual: master sees 0 handlers on VoxelWars. af6cdc2a fixes that, but flags this test listener as an unresolved handler.
Impact: none to players. Until the merge, every VoxelWars review needs the hand cross-reference.
Fix: Game Master (pipeline): merge af6cdc2a, and in the same change exempt Studio-only harness roots from the unresolved-handler R1 medium. Use a foreman.json list (e.g. `remoteAudit.testRoots: ["ServerStorage/VoxelTest"]`, justified by Main.server.luau:208's `if Config.IsStudio`), then re-run gates.test.mjs. No game code changes.

KID SAFETY:
- Paid grants only in ProcessReceipt (ReceiptService:82, count 1). Kits are Gem spends granted server-side by ClassKitService.buy (StatsService.Apply), not Robux grants.
- The client grants nothing and has no PurchaseFinished handler (only server-side PassService:294, for passes).
- PolicyService: not applicable (fixed contents, no roll, no trading; PolicyGate unchanged).
- Free text: none (0 TextBox live; ui/32 builds none).
- Client-supplied amount, reward, position or outcome: none (both remotes take a pack key).

VERIFIED CORRECT (condensed):
- A4:
  - The 8 KitCards have Title, Contents, ClassLine, TryButton and GemButton only. There is no BuyButton, no Kit is in Products.Order, and none has a ProductId.
  - The Kit sheet shows GemButton only; RobuxButton is bundle-only.
  - The bundle price is live GetProductInfo only: hidden until it loads, and `robux <= 0 → nil`.
  - No client reaction to purchase-finished; Owned flips only through renderAll on Meta.Changed (Profile_Sync).
- Data:
  - No DataStore code in K2; StatsService is unchanged (v3, schema-guard hash = previous).
  - The Studio harness store is separate (StatsService:652 `Config.StudioDataStoreName`).
- Lifecycle:
  - Every K2 connection is one-time (wirePanels, initClassKits, Meta.Changed→reopenOnGems, two Studio-only attribute signals); no per-open or per-sync connection.
  - perkBase is bounded to 8.
  - offerShown is cleared on every exit (resetOffer → hook.Clear from HideOffer and finish), and landOffer's task.delay is identity-guarded.
  - reopenOffer refuses in a match, a reveal, a cutscene or a portal queue.
- Cross-system:
  - The 2a API is used as specified (SetOfferHook Fill/Clear, OpenOnto → TryOpen/landOnto → ShowOffer, HideOffer, LeaveTo(Classes); _SetSourceRule and _Act from KitProbe only).
  - Every Config key K2 reads exists.
  - Rewards errorText matches ClassKitService's Error payload. The toast lists only the classes a buy added, and packContents skips "0 Gems".
  - Render cost per Profile_Sync is the open panel only (at most 8 cards, 8 class buttons and 4 chips).
- A1 live trace (IsStudio false):
  - DevSale false; ShopPreview false. OfferAvailable(Kit) is false (GemEnabled false) and OfferAvailable(Bundle) is false (Enabled false).
  - So KitsTitle, KitGrid, the KitCards, ChampionBundleRow and the ClassKitButtons stay hidden, and ShowsInRoom is false for every unowned product-only row.
  - The saved tree is all Visible false, and nothing else sets their Visible.
- Studio-only switches:
  - DevKitSale is read under `Config.IsStudio and` at MetaUI:1147, KitProbe:160, ClassKitService:74 and Wardrobe:210; the re-render connects inside `if Config.IsStudio` (:2582-2587).
  - KitProbe is required only at MetaUI:2716 under IsStudio, and its Init asserts it.
  - KitHarness lives under ServerStorage.VoxelTest via MetaHarness (Main:208).
  - WardrobeProbe:275 needs no literal guard: it is reachable only after an Init that asserts IsStudio, and is required only under IsStudio. Scripter ISSUES #4 is closed with no change.
- 2a regressions: the K2 edits to 2a paths are no-ops without an offer or a pending reopen.
- Deviation (ClassKitButton on the Perk row): accepted; ui/99 shows no overlap at 772, 844 or desk; ui-designer should watch the Perk text fit at 0.26 width.
- Honest selling: no timers, streaks, "limited", "% off", "last chance" or gambling look. Contents, class line and "220 Gems" are stated plainly.
- Conventions: `--!strict` on all six; task.* only; Instance.new then Parent; descriptive names; tunables in Theme and MetaConfig (OFFER_CHIPS = 4 is a structure count).
- Not confirmed (static read; needs play):
  - C150 KitMarks 8/8 with controls, and C133 13/13, C46, C47, C31 in play;
  - whether the Disabled Tank GemButton still fires Activated and shows the local "Needs the Tank class first" notice;
  - the bundle's live price fetch after K3;
  - the phone readability of the narrowed Perk and the KitCard rows;
  - the #1 repro.

WAITING ON AIDEN:
- None (ask 45 stays open as filed).

FIX ORDER: #1 (luau-scripter, then re-review and the C150 play run); #2 (ui-designer values in 4b, written into Theme by luau-scripter, before K3); #3 the Game Master's (pipeline) at any time.

VERDICT: NEEDS FIXES

---
GAME MASTER VERIFICATION AND DECISIONS (2026-11-12, Edit):
- #1 confirmed in the code:
  - pendingReopen is a file-level local (MetaUI:159).
  - Only openPanelNamed(non-Shop) (:637-639) and reopenOffer (:1563) clear it.
  - closePanels calls reopenOffer whenever the Shop closes (:596-598).
  - openOffer (:1344) did not clear it.
- The fix is a one-line insert, so the Game Master applied it with multi_edit (CLAUDE.md one-line fixes):
  - Pre-hash checked live: 92007/1135844125, DevPlayLock nil.
  - Inserted the reviewer's comment plus `pendingReopen = nil` after the `if not pack` return.
  - Post 92130/2208404615 live, equal to the local copy made from the mirror file.
- Fresh no-yield dump GMk2f1794498165 (144 scripts, 18 pages, all hashes ok) → write-mirror (exit 0; the mirror's MetaUI is byte-identical to the local copy).
- mirror-gate: MIRROR GATE PASSED, 0 findings (reports/v1/gate-k2-fix1.json).
- Sent back to the same reviewer for round 2 (luau-reviewer-k2-r2.md).
- #2 → ui-designer in step 4b (buglist R2-K2-CHIPS, MEDIUM, must close before K3).
- #3 → buglist #21. The merge of af6cdc2a plus a test-roots exemption waits on Aiden's OK.
- Scripter ISSUES #4 closed with no change (buglist R2-K2-WPGUARD).
