=== REVIEW REPORT ===
Cycle: voxelwars v1, cartoon UI round, rollout fix round (one-shot game in T-Interactive/games/voxelwars/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-rollout-2.md
Architecture: not supplied in this prompt; the contract is the one reports/v1/luau-reviewer-rollout.md reviewed against (C:\Users\aiden\.claude\plans\floofy-wobbling-hamming.md, with state.json's newest decisions)
Task: narrow re-check of commit 4e554be against reports/v1/luau-reviewer-rollout.md issues #1 to #8, plus the metaGrant snapshot and restore, the bed-break feed change and Theme.AffordableStates.HubGold = Normal.
Scope: FOCUSED — 12 changed files (336 lines added), every hunk read with its surrounding code; PassService (299 lines), WalletDisplay (199) and RewardService (252) read in full; 14 integration points checked (Mode attribute writer and the Bed Wars Mode.Id; every elimination and respawn headline in Modes; MatchService Title, Notice and Eliminate; the Hud_Notice and Hud_Title handlers; StatsService Read, Reset, SaveNow, Session, save and key; Config store names; Main's harness require; BotHarness HarnessCall; CosmeticService equip; CrateService Pool; ReceiptService GrantOps; IndexService, StoreService and CrateService Own sites; content/assets.json for the 13 Item_ ids; ItemShop catalog ids). Out of scope: unchanged scripts beyond those points; visuals and phone layout (ui-designer).
Completeness: every hunk of the 12 files read; the three full reads end on the last line of the mirror file. Read from the hash-checked mirror at 4e554be (git status clean), as the Game Master ordered.
Play session: running per the Game Master, not started by me; no Studio MCP call made.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (77 scripts)
- Nothing to judge. remote-audit is still blind to Net.Get handlers; Store_PromptPass was audited by hand last round and this commit does not touch it.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: C49 has no respawn case, so the Bed Wars fix is only a table
Location: ServerStorage.VoxelTest.MetaHarness CHECKS.C49   (mirror: src-mirror/ServerStorage/VoxelTest/MetaHarness.luau:2665-2722)
Expected: the harness fails if Bed Wars' respawn headline stops being listed in MatchHud.RespawnTitles (my first #1 asked for this case).   Actual: C49's stand-in has no team, so BedWars.OnDeath always takes the final branch and only Eliminate is read; the respawn Title at BedWars.luau:396 is never run. The fix works today (see VERIFIED CORRECT), but a rename of that string would bring back the Defeated-on-respawn bug and C49 would still pass.
Impact: none today. The deviation from my first fix (a client rule by mode instead of a server-side rename) is sound; this only closes the regression gap that rule leaves.
Fix: luau-scripter — add the case before the loop that restores the resources.
Current code (MetaHarness.luau:2704-2706):
```lua
	for _, name in hud.Resources do
		p:SetAttribute(name, saved[name])
	end
```
Replacement code (paste as-is; the original three lines stay at the end, `noop` is the local the loop above already uses):
```lua
	-- A death that respawns is not an elimination: Bed Wars' respawn headline must be listed in
	-- RespawnTitles, or the client opens Defeated for it.
	local bedWars: any = require(Server:WaitForChild("Modes"):WaitForChild("BedWars"))
	local respawnTitle = "none"
	local eliminated = 0
	local alive: any = setmetatable({}, {
		__index = function(_, method: string): any
			if method == "GetTeam" then
				return function()
					return { Data = { BedAlive = true } }
				end
			elseif method == "Title" then
				return function(_self: any, _who: any, headline: string)
					respawnTitle = headline
				end
			elseif method == "Eliminate" then
				return function()
					eliminated += 1
				end
			end
			return noop
		end,
	})
	local respawnOk, respawnErr = pcall(bedWars.OnDeath, alive, p, nil)
	local listed = hud.RespawnTitles.BedWars
	if not respawnOk then
		table.insert(fails, "respawn error " .. tostring(respawnErr))
	elseif eliminated > 0 or respawnTitle == "none" then
		table.insert(fails, "respawn eliminated or sent no title")
	elseif not (listed and listed[respawnTitle]) then
		table.insert(fails, "respawn title not in RespawnTitles: " .. respawnTitle)
	end
	for _, name in hud.Resources do
		p:SetAttribute(name, saved[name])
	end
```

KID SAFETY:
- Paid grants: unchanged and only in ProcessReceipt (ReceiptService:74, via StatsService.CommitReceipt). PassService still grants nothing but a multiplier; its PromptGamePassPurchaseFinished handler is on the server and re-checks ownership through UserOwnsGamePassAsync. No client PurchaseFinished handler.
- ProcessReceipt count: 1 at ReceiptService:74 (this commit adds none).
- PolicyService: PassService:77-81 (perks) and :179 (prompt) still gate through PolicyGate.CanBuyRandomItem; the new PassPending path sits behind the same checks and grants nothing.
- Free text between players: none. No TextBox in the diff; the new strings are fixed copy (Theme, MetaConfig).
- Client-supplied amount/reward/position/outcome: none. No remote added or changed; Store_PromptPass(key) and the others still carry ids into server tables. The client's new rules (RespawnTitles, FeedRepeatTitles, ProductOnly) only decide what is drawn.

VERIFIED CORRECT:
- Previous issues:
  - #1 respawn deaths (resolved; deviation sound):
    - Rewards.ShowEliminated:1094-1097 reads the local Mode attribute. MatchService:678 writes mode.Id and BedWars.luau:51 says "BedWars", the key of MatchHud.RespawnTitles. A respawn "YOU DIED!" falls to MatchHud:630, where FeedRepeatTitles has no row for it, so it becomes one feed line "YOU DIED! · You will respawn in 5 seconds!" with no dim, no Defeat sound and no "Rewards arrive when the match ends".
    - Murder Mystery (Mode "MurderMystery", Eliminate "YOU DIED!" at :373), Spleef, TNTRun and every "ELIMINATED" (BedWars :326 and :393, the MatchService default) still open Defeated.
    - Every headline in Modes was grepped: no other mode sends a respawn title that is in EliminateTitles. The attribute is stable when the title arrives (set at match start, cleared on leave).
    - The server-side rename I asked for was not made; the client rule is equivalent and needs no server change. The coverage gap is #1 above.
  - #2 PassPending (resolved; under-crediting kept):
    - confirmPurchase asks up to 6 times, 5 s apart (5 waits, about 25 s plus checkOwnership's own error retries), stops when the player leaves, and a clean true is the only thing that turns the pass on. wasPurchased is still not trusted.
    - The pending[passId] guard blocks a second run for the same pass; Clear drops it with the cache. A leave or Clear mid-wait sends no message (`owned[player]` nil → return); a false sends PassPending.
    - Client half: Theme.Moments.Copy.PassPending is in the same table as PassBonus (COPY = MOMENTS.Copy) and Rewards.onResult:1263 shows it; StatsService.Result takes any kind.
  - #3 ProductOnly (resolved; deviation sound):
    - The Locker hides a ProductOnly row until it is owned (MetaUI:620), stricter than my "or the pack is on sale", and matching "nothing shows until Aiden's OK". The only other client lists skip it: Index (InIndex ~= false, MetaUI:861), Crates (Crates = NONE), Store (Rotation).
    - sourceText's pack branch is now unreachable for these two rows, which is harmless.
    - No grant or equip path: the Own sites are ClassService, CrateService:150 (Pool needs the crate id in Crates), IndexService:119 (only Title_Completionist), StoreService:76 (Rotation offers) and ReceiptService:30 (the pack). CosmeticService.equip:426 refuses an unowned non-Free row with "notowned". C46 clause (d) proves the offer, Index, pool and equip cases; its helpers (errorCodeSince:2121, CrateService.Pool, CosmeticService._TestEquip:451, META.Store.Rotation, META.Index.Pages[].Rewards[].Own) all exist with those shapes.
    - metaGrant's cosmetics loop skips ProductOnly rows (MetaHarness:371-372). It is the harness's only Own op built from a caller-supplied id; the others use fixed ids (Title_Rookie, Head_Beanie, Cape_Red).
  - #4 2x Gold copy (resolved): "Doubles match gold, not bonuses or level rewards" matches RewardService:57-94. earnedGold = floor(baseGold × goldPassMult) covers participation, kills, final kills, win gold and (capped) bot gold; the first-win bonus is added after (:84) and level rewards are separate ops (:199-203). The only bonus line the player sees is First win. Fit on a phone card was measured by the scripter and is not mine to judge.
  - #5 (resolved): showFor runs the banner setup under pcall, warns, and schedules the hide with 0 seconds on a throw, so the slot and the queue go on, including a banner started from the queue (the delay's nextBanner). playMedium and playLevelUp schedule the hide before the effects; playLevelUp's `seconds` is declared once, before the delay. pumpHub's pcall still covers the effects.
  - #6 (resolved): releaseSoon (:787) and the pumpHub throw branch (:743) skip the release while an Open is unanswered, and HoldMinus leaves holdToken alone while awaitingOpen. Traced: Freeze starts the only valid timer; a reward during the wait neither supersedes it nor releases early; Hold, Release and a second Freeze each bump the token and clear or restart awaitingOpen, so awaitingOpen cannot stay true without a live timer; a dropped Open still lets go after Theme.Reveal.HoldTimeoutSeconds.
  - #7 (resolved): the CratesPanel renders the odds, refund line, blocked note and button visibility whatever the hold; only the pity line (:818) and the price button state (:838) wait for the reveal. Nothing else in the renderer reads the player's inventory or ownership.
  - #8 (resolved): both deferred visitors (UIKit.BindTree :646-652, UI.FitTree) check IsDescendantOf(root) first.
- metaGrant snapshot and restore (Studio-only, cannot reach the live store):
  - MetaHarness is required only inside `if Config.IsStudio` (Main.server:152) and Init asserts RunService:IsStudio(); its commands are reachable only through ServerStorage.VoxelTest.HarnessCall, a BindableFunction (BotHarness:1378). No remote reaches them, and ServerStorage does not replicate.
  - Both paths name Config.StudioDataStoreName ("VoxelWarsStats_Studio_v1", Config:77) directly; the live name ("VoxelWarsStats_v1") appears nowhere in the harness, so there is no branch that can pick it. The store is used only when the session is Persistent.
  - Writes: SetAsync and the later GetAsync, UpdateAsync and RemoveAsync each have a literal pcall in the same statement. Restore refuses inside a match, saves what is queued, writes the kept profile with the session's own Lock kept, then Reset, copies it into the live profile (Read returns session.Profile itself, so the in-place copy takes), Touches and re-dresses. Reset empties Pending, so no queued op replays on top. A failed store write returns before anything changes. Snapshot refuses while one is kept unless overwrite is passed.
  - The snapshot key holds a copy of one Studio profile and is removed on restore; a stale key blocks the next snapshot by design (documented in the header).
- Bed-break feed change: BedWars:291-304 sends non-owners "BED DESTROYED!" with "<Team>'s bed was destroyed by <name>!", and :311 sends everyone in the match the Notice "<Team> bed broken by <name>!" (kind Bed); both loops use the same InMatch set, so every player who loses the title line still gets the notice line. FeedRepeatTitles matches "bed was destroyed by" in that subtitle. The owner's "You will no longer respawn!" does not match and stays. If the subtitle wording is edited, the duplicate line returns, which is harmless. Non-routeAll behaviour is unchanged.
- Theme.AffordableStates.HubGold = "Normal": priceState (MetaUI:154-161) still returns "Short" (ButtonDisabled gradient, tappable) whenever the balance is under the price, and Normal is ButtonLime, so cannot-afford and can-afford still differ. ItemShop uses Normal or Short directly. AffordableGold is read nowhere now (the row is left in ButtonStates), which is dead config, not a fault.
- Other changes in the commit: the 13 Item_ ids are all in content/assets.json `verified`; ItemShopIcons keys match Config's chainarmor, ironarmor and diamondarmor ids and IconRects has the two atlas cells; UIKit.showIcon draws an Item_ key Pixelated whichever source it uses; MatchHud sets slot ZIndex from MH.SelectedZIndex and IdleZIndex (same MatchHud table as SelectScale); the new MetaConfig fields are in the typed tables and PassConfirmAttempts and PassConfirmSeconds are read from Products.
- Conventions: --!strict on every changed script; task.* only; every new number is a Config row (PassConfirm*, ZIndex pair, Desc) or a Theme row.
- Not confirmed (a static read cannot see these; none has run in play):
  - Die with the bed alive in Bed Wars: expect no dim and one feed line, and that the longer line "YOU DIED! · You will respawn in 5 seconds!" fits a KillFeed line at phone width.
  - PassPending and confirmPurchase cannot run in Studio (it trusts the signal); only a real pass purchase proves them, and Roblox's cache timing after a purchase is still unproven (6 asks at 5 s is a bound, not a measured window).
  - The metaGrant snapshot then restore round trip, C46 clause (d), and C44-C49 with C01-C43 in one session.
  - The selected hotbar slot drawing over its neighbour (depends on the ScreenGui's ZIndexBehavior being Sibling and on the saved children's ZIndex), the 13 pixel icons' look, and the Gold2x card text at phone width.
  - --strict analyzer: none on this machine (buglist #22).

WAITING ON AIDEN:
- None new this round. From reports/v1/luau-reviewer-rollout.md, still open: pricing (perks, preview prices, the names "Pioneer" and "Starter Cape", now also the 2x Gold wording of #4), questionnaire (real money can reach Gold through 2x Gold and VIP, and Gold buys random Wood Chests), spending (one real pass purchase to prove the live confirmation path and PassPending).

FIX ORDER: #1 only; it can wait for the next time MetaHarness is touched.

VERDICT: PASS
