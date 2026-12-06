=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3, fix round 2 (offline, the Game Master's Workflow B3), review round 0, lens: security and text
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). I made no Studio call of any kind, not even a read, as instructed: a Studio agent is applying fix round 1's calls there.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\review-fix2-security-r0.md
Architecture: r3w2\design.md, r3w2\contract.md (1230 lines: sections 0, 1.1, 1.2, 2.7, 3.1, 3.2.8, 6.1.1, 8, 9 and 11.4 read), r3w2\prep-report.md (728 lines), r3w2\reports\critic-fix1.md, the plan published-i-am-testing-rippling-moon.md ("The line we keep")
Task: Fix round 2 through the security lens. Checked: no new remote, server authority unchanged, every player string added or changed in our own words with no other game's names, and a Studio guard on every Studio hook. The delta route's writer is included.
Scope: MEDIUM. Four game files changed this round (`diff -rq new-fix1 new`): Blocks, ShopService, MatchHud and LoopHarness.
  - Read in full: ShopService (274 lines), the delta lib 00-dlib-1 (454) and 00-dlib-2 (450), all 16 other delta calls, the changed full-chain calls (00-lib-1, W01, W11, W15, U06, U16, and SL, SE, CL, P1L, P0E), apply-delta-fix2.md, testplay-checklist-w23.md, critic-fix1.md, the three review-fix1 reports and the five fix2/integrate reports. That is 1,178 lines of script plus the calls and documents.
  - Read by their round-1 to round-2 diffs plus context: Blocks (1 line), MatchHud (370-470, the head and the tail), and LoopHarness (6 hunks, plus its constants, Init and the loaders).
  - 17 integration points checked (listed under VERIFIED CORRECT).
  - Out of scope: the correctness of the C171 assertions and of the phone fit (correctness lens), and the publish safety of each prefix and the chain mechanics beyond what authority needs (publish lens).
Completeness: GAP, by design. MatchHud (805 lines), LoopHarness (2339) and Blocks (213) were not reread end to end.
  - Their unchanged bytes equal round 1's reviewed files. `ROOT\new-fix1` hashes to round 1's sha256 for all 16 files: Blocks 6f7356b3, ShopService 62b4b32f, MatchHud 0e4b4bad, LoopHarness f28e44d8. `diff -u new-fix1 new` shows only the hunks I read. The round-1 security lens read those files in full.
  - The other 12 files are byte-identical to round 1 (sha256).
  - ShopService and both delta lib chunks were read to their last lines (`return ShopService`, `return "LIB PART 1 OF 2 LOADED ..."`, `return table.concat(t, " | ")`).
Play session: none. No Studio call was made.

FOREMAN FINDINGS: 2 received (1 blocking), both only in the integrator's planted control copies.
- Applied states: S0-S16, FL and FA (19 states) and the five delta states D0-D4 each print MIRROR GATE PASSED with 0 findings, exit 0 and schema-guard v4 b9bec3aff5c16421 (ROOT\gate\<state>-output.txt, all read). remote-audit reads 28/55 handlers/callers to S6, 29/55 from S7 and 29/56 from S14. It reads 1 unresolved handler and 1 unresolved caller in every state, S0 (BASE) included.
- F1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau (CTL-F1 copy) — FALSE POSITIVE: apply\gate.mjs plants it to prove StyLua is live. It is the copy's line 59 `local ExplosionService={}`. `diff` against gate\FA shows that one line, and gate\FA's ExplosionService equals ROOT\new byte for byte (cmp). It is LOW and non-blocking (CTL-F1 prints MIRROR GATE PASSED), and no applied state carries it, so there is no GATE-CLEAN.
- L1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau:320 (CTL-L1 copy) — FALSE POSITIVE: the planted `print(undefinedControlGlobal)` is CTL-L1's line 320, and `diff` against gate\FA shows only that line. ROOT\new ExplosionService:320 is `return ExplosionService`. The finding blocks only that control copy (MIRROR GATE FAILED, as planned) and no applied or delta state. No GATE-CLEAN is needed: every state that ships passes mirror-gate.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Duels' mode description still says "golden apples" (carried from review-fix1-security-r0 #1; deferred by contract 11.4 #4)
Location: ServerScriptService.Server.Modes.Duels:27   (mirror: ServerScriptService/Server/Modes/Duels.luau:27)
Expected: player text in our own words that matches the item's display name "Glow Apple" (contract 0.9 and 2.7).   Actual: the BASE string is unchanged. Duels is in no owner table this round.
Impact: only the legacy hub list draws it (Hud.luau:269), when the live hub fails to bind. It has no safety or authority effect.
Fix: luau-scripter — at Duels' next owned touch (the Game Master records it in next_planned), change the one display string. No id, number or switch moves.
Current code:
```lua
Mode.Description = "Classic 1v1. Iron sword, iron armor, golden apples."
```
Replacement code (complete function or block, paste as-is):
```lua
Mode.Description = "Classic 1v1. Iron sword, iron armor, glow apples."
```

#2 [LOW]: The hub panels' StarterGui template text still says "Golden apple" until the first snapshot (carried from review-fix1-publish-r0 #4 and critic-fix1 #5; deferred by contract 11.4 #5, buglist R3-HUB-TEMPLATE-APPLE)
Location: T-Interactive\games\voxelwars\ui\03-classes-upgrades.luau:19 and :51. These build StarterGui.HubPanels ClassCard_Medic.Perk and UpgradeCard_ApplePouch.Effect, which are not in the mirror.
Expected: no retired name in player text.   Actual: MetaUI overwrites both labels from the Desc rows at every render (MetaUI 844, 889-890). Until then a panel drawn before the first snapshot shows the template.
Impact: cosmetic, brief, and switch-independent. It is not in this round's owner table.
Fix: ui-designer — at the next StarterGui touch, change both replay rows and set the same Text on the two template labels. Not confirmed in Studio (not read, by instruction).
Current code:
```lua
	{ "Medic", "Medic", "Golden apple", "6,000g", "gold", false, { "Item_GoldenApple", "Item_Steak", "Item_Wool" } },
	{ "ApplePouch", "Apple Pouch", 1, 1, "Golden apple at start", "MAX", "slate3" },
```
Replacement code (complete function or block, paste as-is):
```lua
	{ "Medic", "Medic", "Glow Apple", "6,000g", "gold", false, { "Item_GoldenApple", "Item_Steak", "Item_Wool" } },
	{ "ApplePouch", "Apple Pouch", 1, 1, "Glow Apple at start", "MAX", "slate3" },
```

KID SAFETY:
- Paid grants: no purchase flow is touched. The one paid-grant site is still `MarketplaceService.ProcessReceipt` in ServerScriptService.Server.Services.ReceiptService (mirror). The shop whose notice moved sells only for in-match Iron, Gold, Diamond and Emerald, debited in ShopService.purchase on the server (:194-208) before the notice. The new lines (:214-221) only build the notice's words after the grant.
- ProcessReceipt count: 1 place-wide, at ServerScriptService.Server.Services.ReceiptService (mirror; `grep "ProcessReceipt\s*="`). There are 0 in ROOT\new and 0 in any delta or full-chain call.
- PolicyService: not applicable. No paid random item or paid trading is added. The only "PolicyService" hits in ROOT\new are BASE comments in MetaConfig.
- Free text between players: none. ROOT\new has 0 files with a TextBox. The notice is a server-built string from server rows (`entry.Name`, `Items[entry.Item].Name`, `entry.Id`) and goes only to the buyer (`Participant.FireClient(noticeRemote, p, ...)`). MatchHud's phone form drops the mode name and adds no word. "Fired Clay" is a fixed Blocks Name.
- Client-supplied amount/reward/position/outcome: none. The Shop_Purchase handler still takes one `entryId` string (`type(entryId) ~= "string"` return, :263-268). purchase() matches it only against server rows (ShopCatalog, then ExtraCatalog) behind PurchaseGap, state, range, CanBuy and funds. `itemId` is `entry.Item` from that server row. MatchHud fires nothing new.

VERIFIED CORRECT:
- Security:
  - **No new remote.** Net.luau is byte-identical to round 1 (sha256 71e71026). prep-report says Net's code without comments is 1920 = 1920 characters, with NAMES identical.
  - **Remote and Studio tokens.** Across all 16 files, the per-file counts of FireServer, InvokeServer, OnServerEvent, OnServerInvoke, FireClient, FireAllClients, OnClientEvent, Net.Get, Instance.new, TextBox, SetAttribute, IsStudio, loadstring, HttpService, DataStore, MarketplaceService, TeleportService and require( are identical between ROOT\new-fix1 and ROOT\new (my count). remote-audit shows 0 findings in every state, and the counts match round 1's gate-fix1\S16 (29/56).
  - **ShopService notice, server authority intact.** The only change is the comment, `local item = if itemId then Items[itemId] else nil`, and the expression `entry.Name or (item and item.Name) or itemId or entry.Id` (:214-221). It is catalogPayload's own expression (:52-56).
    - `Items` was already required at :24, and BASE has the same require.
    - Items is a plain table with no metatable (Items.luau:38-46; my grep for setmetatable and __index finds none), so the read cannot yield or throw for any row.
    - The notice still fires after the debit and grant, to the buyer only. No return value, order, rate gap, remote or argument moved.
  - **MatchHud phone form, display only.** `eventOnly = timerEvent ~= nil and UIKit.IsPhone()` short-circuits, so IsPhone is never called without an event. nextEventOf returns nil unless `Config.Loop.Enabled and Config.Loop.Tiers.Enabled` (:380-383).
    - UIKit is required at :40. UIKit.IsPhone is BASE (mirror UIKit:200), and its only override, `UIKit._SetPhone`, asserts `RunService:IsStudio()` (mirror UIKit:2960-2961).
  - **Studio guards on every Studio hook (ROOT\new, grep).**
    - `Mode._Break` (BedWars:850-851), `CombatService._Break` (:576-577), `ExplosionService._Break` (:315-316), `Rewards._TestApi` (:1785-1786) and `Rewards._PlayAgainFired` (:1831-1832) each assert `Config.IsStudio`.
    - The `_PlayAgainFired` BindableFunction is created only `if Config.IsStudio` (Rewards:1965).
    - The LoopPreview and ExplosivesPreview attributes are read only inside `if IS_STUDIO then` (Config:1550-1556), and GameplayPreview only under `IS_STUDIO and` (:1541-1542).
    - `tierAt` trusts `match.Data.TierAt` only `if Config.IsStudio` (BedWars:141).
    - Main requires the harnesses only under `if Config.IsStudio` (Main:256 and the block at 261-277).
    - MetaHarness asserts `RunService:IsStudio()` (:248) and is the only loader of LoopHarness (:4898).
    - `LoopHarness.Init` asserts `Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest")` (:2311-2314) and returns at once with both switches off.
    - None of these lines moved this round.
  - **LoopHarness change.** It adds one fixture row, `{ Block = END_STONE, Offset = Vector3.new(0, 1, 0) }` (:239), where END_STONE is the string constant "EndStone" (:193). The rest is comments and two Studio-only format strings. The harness sits in ServerStorage (never replicated), and its module scope still creates and connects nothing (my grep).
  - **Delta writer (Studio tooling).**
    - L.TARGETS holds exactly the four scripts of contract 6.1.1, each with round 1's before and this round's after (00-dlib-1:38-43). L.ON.k is 0, so no loopon or loopoff route exists, and Config is never a target.
    - Its only place writes are: `inst.Source` of a resolved target after full pre-state, live-hash and staged-hash checks (00-dlib-2:63, :248); the DevPlayLock attribute on ServerStorage.VoxelTest (00-dlib-1:419, 00-dlib-2:409); and a preview attribute in setPreview or revert (00-dlib-2:254, :383), which no delta call invokes.
    - The create and destroy paths exist but no delta call reaches them (TARGETS has no `create`). The self-test's bad specs refuse before any write (00-dlib-2:429-432).
    - L.env refuses the wrong game or place, a running DataModel, any foreign lock spot, AgentHelpers, the ui/99 leftovers and any set preview.
    - My own Python applier gave these results:
      - D01-D04's hunks turn each round-1 file into ROOT\new byte for byte.
      - DU01-DU04 turn ROOT\new back into round 1's files byte for byte.
      - The W07 parts p1-p4 reassemble to LoopHarness sha256 b1697c6c.
  - **Switch calls.** SL, SE and CL each write only their one master-switch line: Config:1295 for Loop and :1385 for Explosives. EE and EL are byte-identical to round 1's (cmp). P1L and P0E call only setPreview under lib-2.
  - **Full-chain calls.** With digits and the lib version normalized, only 00-lib-1, W01, W07 p1-p4, W11, W15, U06 and U16 changed against calls-fix1, and each carries exactly this round's hunk text.
- Text (every player string this round adds or changes):
  - **Blocks:46 `Name = "Fired Clay",`** (id `Clay` unchanged). `diff orig new` shows only lines 46 and 60. "Fired Clay" is a plain material phrase, clay hardened in a kiln. A web search found no game item named exactly "Fired Clay": the nearest hits are Vintage Story's generic "fired" clay wares and Minecraft's clay and brick items (sources below). No "Hardened Clay", "End Stone" or "Golden Apple" is left in Blocks, Items or MetaConfig (crosscheck 6b; my grep of r3w1\new, the mirror's other files and ROOT\new).
  - **The purchase notice.** "You purchased <card words>." now shows the shop card's existing display Names. Eleven rows move: Fired Clay, Bastion Stone, Oak Planks, Stone Sword, Iron Sword, Diamond Sword, Wooden Pickaxe, Iron Pickaxe, Diamond Pickaxe, Iron Axe and Glow Apple. All but "Fired Clay" have been on the card since BASE.
    - "Oak Planks" and the tool and sword names are plain descriptive English, common to the whole block-game genre. critic-fix1 #6 and contract 2.7 judged them the same way, so this round introduces no borrowed name.
    - The fixed words "You purchased" are BASE. No harness pins the text: `grep "You purchased"` over the mirror, r3w1\new and ROOT\new finds only ShopService.
  - **MatchHud.** It adds no literal word. Its phone form is the same Config words ("Tier II", "Tier III", "Sudden Death") without "<mode> · ".
  - **Not player text.** These were not flagged: LoopHarness's "End Stone" header, comment and evidence strings (Studio-only, ServerStorage), the `@Ub7x1@` escapes in the calls (they expand to the BASE "·" and are hash-checked), and the documents.
  - **No other game's name appears in any string this round adds or changes.** Also checked: the delta's middle states D1-D2 show "Fired Clay" on the card with the notice "You purchased Clay.", a plain word. integrate-fix2 ISSUES #5 and the run sheet already say to finish the delta before any publish.
- Data: no DataStore call in any changed file. schema-guard reads v4 b9bec3aff5c16421 with 0 findings in all 24 gated states. No saved shape holds a display name (inventories store ids).
- Memory and lifecycle (in lens): ShopService's `lastPurchase` is still cleared in `Participant.OnRemoving` (:269-271). The new local `item` is per call. The harness row adds no connection.
- Cross-system (17 integration points):
  1. ShopService's require of Items (:24).
  2. Items' plain-table shape (no metatable).
  3. catalogPayload's identical expression.
  4. The Shop_Purchase handler, unchanged.
  5. Hud_Notice goes only to the buyer.
  6. MatchHud's UIKit require (:40).
  7. UIKit.IsPhone and its Studio-only override.
  8. nextEventOf's gate.
  9. END_STONE's definition (:193).
  10. LoopHarness.Init's assert.
  11. The loaders: Main's IsStudio gate and MetaHarness's assert.
  12. Every _Break and Studio hook guard.
  13. The preview reads under IS_STUDIO.
  14. Net, unchanged.
  15. The delta lib's targets and write sites.
  16. The delta and W07 rebuilds (my Python).
  17. The gate copies: gate\D4 equals gate\S16 file for file and gate\D0 equals gate-fix1\S16 (`diff -rq`). The S16 copies of the four moved files equal ROOT\new (cmp). gate\S16's Config differs from ROOT\new only at :791 (Wave 1 on). FA differs from S16 only at :1295 and :1385.
- Conventions: checked on the four changed files.
  - Each has `--!strict` on line 1 and its final `return` as the last line, with 0 CR, no BOM, one final LF, and no file over 82,358 characters.
  - StyLua 2.5.2 `--check` (games/voxelwars/stylua.toml) exits 0, and Selene 0.29.0 (games/voxelwars/selene.toml) gives 0 errors, 0 warnings and 0 parse errors. Both are my runs on scratch copies, since removed. Both live controls fired: StyLua exit 1, and Selene 1 error and 1 warning.
  - The documents tests.md, testplay-checklist-w23.md and apply-delta-fix2.md are LF, with no BOM and one final LF.
  - The owner table holds: 16 files are in ROOT\new and none is frozen. Config's sha256 is round 1's (4bfda344), so Config.Gameplay is untouched.
- Not confirmed (a static read cannot see these):
  - On screen: "Fired Clay" on the shop card, the hotbar and Training's Give_Clay; the card-word notices ("You purchased Fired Clay." and "You purchased Glow Apple."); and the phone ModeTimer ("Tier II 3:5x"). Checklist W2-3, W2-5, W2-10, W3-4 and W3-11 cover them by real input after either route.
  - The delta writer's runtime in Studio. replay-delta.mjs ports it and its three tamper controls fail as designed, but a port is not Studio.
  - Strict Script Analysis after the last write (contract 6.2).

Sources for the "Fired Clay" search:
- [Vintage Story wiki: Ceramic Blocks](https://wiki.vintagestory.at/index.php/Ceramic_Blocks/en)
- [Vintage Story wiki: Fire clay](https://wiki.vintagestory.at/Fire_clay)
- [Minecraft Wiki: Clay ball](https://minecraft.wiki/w/Clay_ball)
- [Minecraft Wiki: Clay block](https://minecraft.wiki/w/Clay_block)

WAITING ON AIDEN:
- questionnaire: TNT adds player-damaging explosives to Bed Wars. Confirm that the current maturity-questionnaire violence answer still holds before Config.Explosives.Enabled goes live (SE, step 10d). This is carried unchanged (state.json id 102). This round adds nothing new: the renames and the notice are fixed text in our own words, with no price, product, odds or saved data.

FIX ORDER: n/a. Both LOWs are carried, deferred items for next_planned (#1 luau-scripter at Duels' next owned touch, #2 ui-designer at the next StarterGui touch). Neither blocks either apply route.

VERDICT: PASS
