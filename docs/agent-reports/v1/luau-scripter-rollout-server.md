=== SCRIPTER REPORT ===
Cycle: voxelwars v1, cartoon UI round, server work
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-rollout-server.md
Architecture: C:\Users\aiden\.claude\plans\floofy-wobbling-hamming.md ("Passes and Starter Pack", "Rewards"), with the Game Master's task taking precedence
Mode: E cross-cutting
Task: PassService, pass perks in rewards, Starter Pack through the receipt path, VIP badge, chest names, world-label fonts, reward events, harness C44-C49.

The server work is in Studio and ready for your play check. Nothing has run in a play session. In Edit, 83 checks passed against the real source and rows with stand-ins for the services.

SCRIPTS CREATED:
- ServerScriptService.Server.Services.PassService (ModuleScript, 276 lines) — pass ownership, perk gate, Pass_<Key> attributes, Store_PromptPass

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 1348 -> 1402 lines, the 1348 includes the client scripter's edits) — pass and Starter rows, chest names, Cape_Starter and Title_Starter, VIP badge rows, BigRoll slack, Copy.Eliminated, Store_PromptPass gap, PassByPassId [surgical, 20 exact-string hunks]
- ReplicatedStorage.Shared.Net (ModuleScript, 100 -> 102 lines) — Store_PromptPass [surgical]
- ServerScriptService.Server.Main (Script, 172 -> 175 lines) — requires, clears and boots PassService after PolicyGate [surgical]
- ServerScriptService.Server.Kit (ModuleScript, 165 -> 169 lines) — hologram font from Theme [surgical]
- ServerScriptService.Server.Modes.BedWars (ModuleScript, 551 -> 556 lines) — FinalKill kind, breaker on the Bed line [surgical]
- Services.ClassService (268 -> 269), LeaderboardService (429 -> 430), LobbyService (443 -> 444) — fonts from Theme.Fonts.Body [surgical]
- Services.ShopService (219 -> 221) — catalog Item field; ITEM SHOP label in Theme.Fonts.Title [surgical]
- Services.CosmeticService (433 -> 471) — VipBadge; name and title fonts from Theme.Fonts.Body [surgical]
- Services.CrateService (161 -> 179) — header states the new Robux and Gold rule; BigRoll waits out the reveal [surgical]
- Services.MatchService (950 -> 950) — default headline reads Copy.Eliminated; Notice comment [surgical]
- Services.ReceiptService (67 -> 78) — GrantOps pays Gems plus Owns; richer Bought [surgical]
- Services.RewardService (230 -> 253) — goldPassMult, xpPassMult, passGold, matchId [surgical]
- Services.StoreService (110 -> 142) — PackRefusal, owned and notloaded refusals, prompt seam for the harness [surgical]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 2040 -> 2658 lines) — C44-C49 added, existing checks untouched apart from two defaults in input() [surgical]

StatsService was not edited. Its hash is still 1721791440, SCHEMA_VERSION stays 3.

REMOTES:
- Store_PromptPass (RemoteEvent, client->server, payload: key string) fired by StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:1023 (the client scripter's), handled by ServerScriptService.Server.Services.PassService. Checks in order: RateLimiter.Guard (2 s gap), IsId (string, 1-32 chars), row exists, Enabled and real id, region allowed, not already owned.

INTERFACE CONTRACT:
- Remote: `Net.Get("Store_PromptPass"):FireServer(key)`, key in Products.PassOrder.
- Results (Meta_Result):
  - Error `{ code = "disabled" | "policy" | "owned", passKey = key }` from Store_PromptPass
  - Error `{ code = "disabled" | "owned" | "notloaded", packKey = "Starter" }` from Store_PromptProduct
  - Bought `{ pass = key }` once Roblox confirms a pass
  - Bought `{ pack = productId, gems = n, key = "Starter", owns = { ... } }` for a pack
  - ERROR_TEXT needs "disabled", "policy", "owned" and "notloaded" if a toast should read well.
- Attributes on the Player, one writer (PassService):
  - Pass_VIP, Pass_Gold2x (boolean): owned AND the region allows. False until known. A restricted owner reads false.
  - Pass_Starter (boolean): owns Title_Starter, once the profile has loaded. Not policy-gated.
  - Hide the pass cards when PaidRandomAllowed is false (attribute already exists, from PolicyGate).
  - Studio only: ServerStorage attribute DevOwnedPasses ("VIP,Gold2x") applies live to the two passes.
- Config rows (Config.Meta):
  - Products.Packs.Starter: Gems 100, PreviewGems 100, PreviewRobux 49, Owns { Cape_Starter, Title_Starter }, OwnedFlag Title_Starter, Enabled false, ProductId nil. Not in Order.
  - Products.Passes.VIP: PreviewRobux 99, XpMult 1.1. Products.Passes.Gold2x: PreviewRobux 149, GoldMult 2. Both Enabled false, PassId nil.
  - Products.PassOrder, PassAttributePrefix, PassRetryAttempts 3, PassRetrySeconds 1, PassByPassId
  - NameTag.VipBadgeName, VipAttribute, VipText, VipColor, VipTextSize, VipSize, VipPositionWithTitle, VipPositionAlone
  - Crates.BigRollSlackSeconds 0.2; Crates.Rows names Wood Chest and Gem Chest (ids unchanged); Currencies.Premium.CrateName Gem Chest; Goals.OpenWoodCrate says Wood Chest (key unchanged)
  - MatchHud.Copy.Eliminated "ELIMINATED". MatchHud.EliminateTitles is the client scripter's table and I left it as it stands.
- Eliminate headlines: ELIMINATED (BedWars twice, plus the default for Duels and SkyWars), YOU DIED! (MurderMystery), SPLEEFED! (Spleef), YOU FELL! (TNTRun). All four are in EliminateTitles.
- Reward summary (Meta_Result Reward) adds matchId (number) and passGold (number).
- Hud_Notice:
  - A final kill with a killer now has kind "FinalKill" (the text still ends in " FINAL KILL!"). Client code to change, as of this report: MatchHud:566 popFor tests `kind == "Kill" and mine` and reads the suffix; MatchHud:600 `routeAll or kind == "Kill"`; Hud:473 `kind == "Kill"`.
  - A bed line has kind "Bed", with mine true for the breaker, so popFor's name match at MatchHud:570 can use mine. A final death with no killer stays "Kill".
- Shop_Toggle catalog entries add Item (item id string, nil for armour rows). Color stays, so armour keeps its swatch.
- BigRoll now reaches every hub player 2.5 s after the roll (Theme.Reveal.Times.End + BigRollSlackSeconds), together with the stage's LastBigRoll. Rewards' hold still works and rarely has anything to hold. The text ("X unboxed Y (Rarity)!") is built on the client and has no word "crate" in it.
- Icons: Cos_Cape_Starter and Cos_Title_Starter have no atlas cell. Locker, Reveal and Shop need a fallback or an art row.
- Client text still saying crate is the client scripter's. In the world, only the attribute Station = "Crates" on Map.CrateStage.PromptAnchor mentions it, which the client turns into any label.
- Authority: the server owns ownership, perks, every amount and the Starter one-per-account flag. No pass writes currency. Paid grants only in ProcessReceipt; the one assignment is ReceiptService:74.

INSTANCES CREATED:
- None saved beyond PassService. Test modules were never parented to the place. At run time: Remotes.Store_PromptPass (Net), Pass_* attributes, VipBadge TextLabel under Head.NameTag.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no shape change; Cape_Starter and Title_Starter use the existing Own op)

FIXES APPLIED:
- N/A

DECISIONS TO CHECK:
- Pass_<Key> means the perk is live, not raw ownership. The cards hide in restricted regions anyway, so the client never needs the raw value. PassService.Owns has it on the server.
- The VIP badge counts as a perk, so it is off in restricted regions.
- The title's display name "Pioneer", "Starter Cape", both Rarity Epic, and cape colour #F2A201 are my picks. They are rows, and Aiden has not seen them.
- Store_PromptPass does not need a loaded profile and works in a match, matching Store_PromptProduct's in-match rule. Store_PromptProduct does need a loaded profile.
- Owning an Enabled = false pass with a real id keeps its perks, so switching a row off stops sales without taking the perk from owners.
- Someone who earned pass Gold and then moves to a restricted region keeps that Gold. Only the perk stops.

HARNESS:
- C44: pass math on six Compute cases, then the real pay path on a stand-in match. Each run adds a little Gold and Matches +1 to the Studio profile.
- C45: DevOwnedPasses on and off, unknown pass false. Gold, Gems, ledger and profile ops must not move.
- C46: ledger, retry and racing receipt on a record; pure refusals; real handlers on the live profile with a stand-in prompt; Pass_Starter. It then removes the two cosmetics from the session and the Studio store with its own UpdateAsync and takes the Gems back, so it can be re-run. Two test ids stay in the Studio ledger per run, as C31 leaves one.
- C47: every nil-id row and four junk keys through the real handlers, zero prompts, then a live Gem pack proving the stand-in is reached.
- C48: BigRoll silent at 90% of the reveal, then one notice and the stage flag; restricted perks, badge and prompt off; allowed perks on with the title untouched; a control prompt. Needs a player in the hub.
- C49: runs every mode's real OnDeath on a recording stand-in match and checks each headline against EliminateTitles. BedWars:325 is not run by it; it uses the same literal as :388.
- Expected total: no code holds a number. BotHarness.recount walks CHECK_IDS, which now reach C49, so ChecksPassed should read 49. Old docs still say 43: architecture-fidelity.md lines 713, 768, 980. I left those.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. djb2 of Studio Source equals the clean scratch copies:
  - PassService 3114500916, Net 1785340658, Main 2308383875, Kit 2900129050, BedWars 922024574
  - ClassService 3412309451, LeaderboardService 3314192732, LobbyService 1008520842, ShopService 3081057776
  - CosmeticService 2710675685, CrateService 3303191926, MatchService 1894648628
  - ReceiptService 527694706, RewardService 1570940683, StoreService 3259500792, MetaHarness 682273395
- [x] StyLua --check exit 0 and Selene exit 0, zero findings, on all 17 files with the game folder's configs.
- [ ] MetaConfig hash proof: not possible, because the client scripter edited the module during this run (Studio 633130497, my scratch of baseline plus hunks 2452390183).
  Instead: every old string was found exactly once before the edit, every new string is there exactly once after it, and the old words are gone. Lint ran on baseline plus hunks, not on the merged module. The mirror gate will lint the merged one.
- [x] Remote cross-reference: Store_PromptPass has one caller (MetaUI, payload key) and one handler (R1). remote-audit misses Net.Get, so this is by hand.
- [x] Purchase-finished handlers are UI-only (R2): PassService's is on the server and re-checks ownership; no client grant added. ProcessReceipt assignments in place: 1
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
- [x] Every DataStore write has a literal pcall( in its own statement (E4): the one new write is C46's Studio cleanup, a single attempt with no retry, and failure fails the check. SCHEMA_VERSION = 3
- [x] No magic numbers outside Config rows apart from the harness's test constants; no loadstring (E3); no permission flag false (E2); no zero ids (C1); every id nil and Enabled false for the three new rows
- [x] Instances proved: PassService read by path as a ModuleScript; no Arcade font left in any script (grep)
- [x] Edit checks, 83 passed, 0 failed, none needing a play session:
  - MetaConfig on a fresh clone: 44 total with Compute and refusals and the badge. Rows, names, ids, Index total 44.
  - Real Compute source: C22's nine cases and C44's six.
  - Real PackRefusal and GrantOps, real refreshVipBadge on real instances.
  - Real PassService body with stand-in services, 39 checks: unknown false, dev list, restricted perks, prompts and refusals, junk keys, test hook restores the prompt, Starter mirror, join retry after a failed call, closed prompt does nothing, unconfirmed purchase stays off, confirmed purchase on with Bought, dev list ignored outside Studio.
  - One first attempt overflowed the stack. That was my test: two live instances shared one attribute table and kept flipping it. The real service has one instance, and a Publish with no change does not Touch.
- [x] get_console_output: only other agents' AssistantCommand lines and mirror dump output. No line from these scripts. No play session, Save or Publish, no src-mirror writes.
- [ ] Run-time behaviour in a real play session, none of it run:
  - C44-C49, and regression on C01-C43 after the Compute, Notice and font changes
  - boot order with PassService in Main
  - a real pass prompt and PromptGamePassPurchaseFinished (no pass exists yet)
  - FredokaOne in BoardGui, pedestal and sign labels at their fixed sizes, and the badge's look on a real name tag
- [ ] --strict type check
  No analyzer on this machine.
- [ ] foreman.mjs mirror-gate
  Needs the mirror, which is yours this round.

ISSUES:
#1 [MEDIUM]: The FINAL KILL pop stops until the client reads the new kind
Location: StarterPlayer.StarterPlayerScripts.Controllers.MatchHud:566 (popFor), MatchHud:600, Controllers.Hud:473
Expected: "FinalKill" handled like "Kill".   Actual: all three test kind == "Kill". The client scripter's popFor was written before this kind existed and reads the " FINAL KILL!" suffix instead.
Impact: in Bed Wars the killer gets no pop on a final kill. The feed line still shows while routeAll is true (the modern UI), and is lost if it is false.
Fix: luau-scripter (client) — popFor plays the final pop on kind "FinalKill" and mine, and :600 and Hud:473 accept it too.

#2 [LOW]: Starter cosmetics have no icon
Location: IconRects, Theme.Icons
Expected: an icon for Cos_Cape_Starter and Cos_Title_Starter.   Actual: no row.
Impact: blank or fallback icon in Locker once someone owns them. Nothing owns them yet.
Fix: experience-designer — add atlas cells or Theme.Icons rows before the pack goes on sale.

WAITING ON AIDEN:
- pricing: perks and preview prices for VIP R$99 (+10% match XP, badge), 2x Gold R$149, Starter Pack R$49 (100 Gems, a cape and a title). Nothing is created; rows stay Enabled=false with nil ids. His OK also covers the names "Pioneer" and "Starter Cape".
- questionnaire: Robux value can now reach Gold through 2x Gold and VIP, and Gold buys random Wood Chests (odds shown, both passes hidden with perks off where restricted). This may change his answers.

TOTAL: 17 scripts, 8,775 lines
READY FOR REVIEW

=== FIX ROUND (after luau-reviewer-rollout.md and computer-player-cartoon.md) ===
SCRIPTS MODIFIED:
- Services.PassService (ModuleScript, 276 -> 300 lines) — review #2: confirmPurchase re-asks a false up to PassConfirmAttempts times, PassConfirmSeconds apart, then sends PassPending. Still under-credits; wasPurchased is not trusted. [surgical]
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 1402 -> 1414 lines) — review #3 server half: ProductOnly = true on Cape_Starter and Title_Starter, names kept as rows; PassConfirmAttempts 6, PassConfirmSeconds 5; CosmeticRow type. [surgical, 4 exact-string hunks]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 2658 -> 2789 lines) — metaGrant snapshot and restore; metaGrant cosmetics skips ProductOnly rows; C46 adds clause (d). ChecksPassed stays 49. [surgical]

No StatsService change was needed. Its hash is still 1721791440.

CLIENT CONTRACT ADDITIONS:
- Meta_Result PassPending `{ pass = key }` after the re-checks fail. The review's client half: Theme PassPending copy and Rewards.onResult. Until it lands the message shows nothing, and the pass still waits for the next join.
- Cosmetics.Rows[id].ProductOnly == true: hide in the Locker unless owned or the pack is Enabled.

#3 SERVER FINDING: no path existed to change. Equip refuses an unowned row (CosmeticService.equip), normalize un-equips one, and Crates = NONE keeps them out of chests. No store offer or Index reward names them. The only grant is ReceiptService through Owns. C46 (d) now proves each of these, so a later row that breaks it fails the check.

HARNESS COMMANDS (Studio only):
- metaGrant { snapshot = true }: run it in the hub before metaGrant { reset = true }. It deep-copies the live profile into memory and to key harness_snapshot_<userId> in the Studio store. It refuses while one is kept; { overwrite = true } allows it.
- metaGrant { restore = true }: hub only. It saves what is queued, overwrites the Studio record (keeping Lock), resets the session, copies the snapshot in, re-dresses, then forgets the snapshot. The kept key means it works from a later session or after a crash.
- Both return { ok, HubGold, Gems, Xp, AccountLevel }; restore adds forgotten.
- Not put back: the Studio leaderboard stores.

VERIFICATION:
- [x] djb2 of Studio Source equals the clean copies: PassService 2588774752, MetaHarness 694160095. StyLua and Selene exit 0 on all 17.
- [ ] MetaConfig hash proof: the client's edits are in it (Studio 35613583). All four old strings were found once before the edit. The length moved by exactly my 301 bytes. Lint ran on baseline plus hunks.
- [x] Edit checks, 62 passed plus 2 re-run scenarios, real source with stand-in services. All false gives six asks, PassPending and no perk. False twice then true confirms on the third ask with no PassPending. Closed prompt is silent.
  - One check failed first and was my test: a direct call yielded the test thread, so the player only left after all six asks. Re-run on its own thread, as a real signal does: leaving mid-wait stops after 2 asks with no message, and a session cleared mid-wait sends no message.
- [ ] Not run in play: snapshot and restore, C46 clause (d), metaGrant's skip. confirmPurchase cannot run in Studio at all, because Studio trusts the signal.
- [ ] The Roblox cache behaviour after a purchase is still unconfirmed, as the review says. 6 attempts at 5 s is a bound, not a proven window.

WAITING ON AIDEN:
- pricing: unchanged, including the placeholder names "Pioneer" and "Starter Cape".

=== LIVE PRODUCTS ROUND (Game Master's message: Aiden approved, products created on Creator Hub) ===
Aiden's approval reached me through the Game Master; I did not see it myself. GetProductInfo did confirm that the ids exist, are for sale and have the right names.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 1420 -> 1423 lines) — VIP 2068698703, 2x Gold 2066832819, Starter 3727584925, all Enabled. Starter stays Gems 100 and out of Order. "Until Aiden OKs" comments and PreviewGems gone. PreviewRobux kept because ShopPreview reads it. New Products.IsOnSale(row). [surgical]
- ReplicatedStorage.Shared.Theme (ModuleScript, 710 -> 711 lines) — Cos_Cape_Starter and Cos_Title_Starter icon rows; Autumn and Rookie borrowing removed; PixelIconPrefixes { Item_, Cos_ } replaces PixelIconPrefix. [surgical]
- Controllers.UIKit (ModuleScript, 990 -> 998 lines) — showIcon reads the prefixes. [surgical]
- Controllers.MetaUI (ModuleScript, 1465 -> 1475 lines) — offers and clicks ask IsOnSale. ShopPreview now comes first, because real ids would otherwise have made it live: it shows PreviewRobux unowned, asks Roblox nothing, and its clicks do nothing. [surgical]
- Services.StoreService (142 -> 149) — PackRefusal uses IsOnSale; the handler takes rows through a wrapper, so a client's extra argument cannot reach them; _TestPrompt takes stand-in rows. [surgical]
- Services.PassService (300 -> 312) — refusal uses IsOnSale; Studio-only _TestSwapOwned. [surgical]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 2789 -> 2842 lines) — C47 on temporary rows; C49 respawn case as the review wrote it; withPasses sets the join check's answers aside; C48's badge check follows Pass_VIP; C46 drops PreviewGems. C46 otherwise unchanged. ChecksPassed stays 49. [surgical]

BEHAVIOUR THE PLAY CHECK WILL SEE:
- Ids being real, PassService asks Roblox at join. Aiden's own account has read as owning its passes in earlier games, so in Studio he may see OWNED on both cards, the VIP badge, doubled match Gold and +10% XP. Not seen yet. Use ShopPreview for the unowned look. C44, C45 and C48 no longer depend on this, because withPasses masks real answers. C23 carries the real multipliers in its input.
- GetProductInfo read VIP 80, 2x Gold 120, Starter 40 for Aiden's account. The rows say 99, 149, 49; those read as his 80% Roblox Plus prices, not as a pricing error. Confirm on Creator Hub if in doubt.
- The Locker still hides Starter items until they are owned, though the pack is now on sale. That is the client scripter's rule; review #3 had asked for "on sale or owned". I left it.
- Each new icon has no fallback now: an image that fails to load hides the icon.

VERIFICATION:
- [x] djb2 of Studio Source equals the clean copies built from the mirror, MetaConfig included this time: MetaConfig 2362476998, Theme 742520877, UIKit 1394910639, MetaUI 3675517734, StoreService 2416002978, PassService 3246889215, MetaHarness 1645324869. StatsService unchanged at 1721791440.
- [x] StyLua --check exit 0 and Selene exit 0 on all 7 files. 53 Edit checks passed, 0 failed, on the real source with stand-in services and UI: rows and maps, icon keys, the Shop render in live, owned, restricted and preview states, refusals, the ownership mask, and every harness prompt going through a stand-in.
- [ ] Not run in play: C01-C49 after this round, real join ownership answers, real prices on real cards, the real icons on screen.
- [ ] --strict type check, mirror-gate.

WAITING ON AIDEN:
- questionnaire: the answers for paid random items and the Robux-to-Gold route remain his. Nothing here answers them.
- live_publish: nothing saved or published.
