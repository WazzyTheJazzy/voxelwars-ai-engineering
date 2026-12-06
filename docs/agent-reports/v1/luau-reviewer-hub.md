=== REVIEW REPORT ===
Cycle: voxelwars v1, hub + meta build review
Studio: 1ba306bb-5704-4dfb-87aa-61820d347c2e (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-hub.md
Architecture: T-Interactive/games/voxelwars/architecture-hub.md (rev 2 + rev 3 texture amendment), with architecture.md (bots)
Task: full review of the hub/meta build (20 new scripts, 14 modified) with money and randomness first, plus a hand audit of every client->server handler and a hand review of the v1->v2 save migration.
Scope: MEDIUM, from the on-disk mirror (`git diff 1234fe7`). Studio was called once only, for a TextBox inventory.
- Read in full: StatsService (1131 lines), ReceiptService, PolicyGate, RateLimiter, CrateService, StoreService, RewardService, LoadoutService.
- Read at every handler, op and money path: ClassService, UpgradeService, CosmeticService, IndexService, LeaderboardService.
- Read in MetaConfig: the Profile, Remote, Rarities, Crates, Store, Products, Leaderboards and pack-index rows.
- Read every diff hunk of MatchService, Main, BotService, VoxelService, LobbyService and Interact.
- Read MetaUI's odds, pity and remote-call sites (13 FireServer sites).
- 52 integration points checked.
Out of scope: MetaUI layout and motion (ui-designer and experience-designer); the MetaHarness and BotHarness check logic beyond their Studio guards; S13 MatchHud wiring (not built).
Completeness: every security- and data-relevant module read to its last line. MetaUI was read at its 13 FireServer sites and the odds/pity renderer only, which is its whole client-trust surface. Mirror manifest complete (60/60).
Play session: none started by me. Harness evidence (C01-C38 across two sessions) is taken as reported.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- remote-audit is still blind (#21): handlers 0, callers 17. Same cause as before: `Net.Get("X").OnServerEvent` receivers. All 18 client->server handlers are audited by hand below.
- schema-guard had no baseline, so S2/S3 compared nothing. I reviewed the v2 schema and migration by hand (the Data section and #25, #26). After this round's fixes, the Game Master should take the baseline with `foreman.mjs schema-snapshot` once a staged version exists.

Hand audit of the client->server handlers (the 7 match handlers are unchanged since r2 and the bots review; the 11 new hub handlers are below):

| Remote | Handler | Rate / guard | Type and range | Server-side authority | Client sends |
|---|---|---|---|---|---|
| Profile_Ready | StatsService.luau:1050 | RateLimiter.Guard (2 s gap, present) | none | sends the player's own view only | nothing |
| Class_Unlock | ClassService unlock | Guard: gap, present, loaded, not in a match | IsId ≤ 32 | row exists; UnlockBlocker: owned / funds (HubGold or Gems) / level; ops Add −Amount + Own | class id |
| Class_Equip | ClassService equip | Guard (full) | IsId | row; owned; Set Equipped.Class | class id |
| Upgrade_Buy | UpgradeService buy | Guard (full) | IsId | row; NextCost from Config (nil at max); HubGold ≥ cost; Add −cost + Max level+1 | upgrade id |
| Locker_Equip | CosmeticService equip | Guard (full) | slot ∈ the 7 slots; id via IsId, or `false` to unequip | row.Slot == slot; owned; Set Equipped.<slot> | slot + id |
| Crate_Open | CrateService open | Guard (0.8 s, full) | IsId ≤ 16 | row Enabled; PaidRandom → PolicyGate (fail closed); balance; server roll with pity; dupes refund in the same currency | crate id |
| Store_Buy | StoreService buy | Guard (full) | IsId | must equal this week's featured offer; not owned; balance; Add −price + Own | offer id |
| Store_PromptProduct | StoreService prompt | Guard (2 s, loaded; allowed in a match) | IsId | pack exists, Enabled, ProductId > 0, else "disabled"; prompts only and never grants | pack key |
| Index_Claim | IndexService claim | Guard (0.5 s, full) | IsId; tier is an integer, not NaN, in 1..MAX_TIER | tier == NextTier; found ≥ threshold (both server-computed); Max claimed + Gems / Own from Config | page id + tier |
| Index_MarkSeen | IndexService markSeen | Guard (0.5 s, full) | IsId | page exists; marks only ids the server finds owned | page id |
| (Queue_Request, ModePicker) | unchanged | | | | |

C35's fuzz evidence (70 junk calls, 0 server errors, only the valid calls produced ops) is consistent with this table. No handler takes an amount, price, reward, roll or position from the client.

ISSUES: 7 (CRITICAL 0, HIGH 2, MEDIUM 0, LOW 5)

#25 [HIGH]: Two overlapping saves of one session apply the same pending ops twice
Location: ServerScriptService.Server.Services.StatsService:742-768 (save), 107-114 (Session type), 866-873 (session init)   (mirror: ServerScriptService/Server/Services/StatsService.luau:742)
Expected: each queued op is written to the store exactly once.
Actual: save() deep-copies `session.Pending` into `applying`, yields in UpdateAsync (plus up to 3 retries with 1 s and 2 s backoff), and only then subtracts `applying`. Nothing stops a second save of the same session in that window. Second callers include:
- the 60 s autosave loop;
- PlayerRemoving ("release");
- BindToClose.
The second save copies the same pending set and applies it again. For example, a player who leaves while the autosave UpdateAsync is in flight gets every pending Add (HubGold, Gems, Xp, Wins, Kills, and spends as negative Adds) written twice.
A second race exists before the profile loads. An unloaded session is also saved by autosave (mode "none"). If tryLoad's UpdateAsync reads the record after that save wrote but before it subtracted, finishLoad replays the same pending ops on top. The in-memory balance then runs ahead of the store, and those phantom funds can be spent: the store clamps at 0, so the spend is free.
Impact: duplicated or lost soft currency and duplicated lifetime stats (Wins/Kills feed the leaderboards). Robux receipts are not affected; CommitReceipt is a separate, ledgered path.
Fix: luau-scripter — serialize saves per session, and do not autosave a session that has not loaded (its pending ops are written by the release save, after `sessions[player]` is cleared, so finishLoad can no longer run).
Current code:
```lua
local function save(player: Player, session: Session, lockMode: string): boolean
	local s = getStore()
	if not s or not session.Persistent then
		return false
	end
	if pendingEmpty(session.Pending) and lockMode == "none" then
		return true
	end
	-- An unloaded session must not touch the lock another server may own.
	local mode = if session.Loaded then lockMode else "none"
	inFlight += 1
	local applying = deepCopy(session.Pending) :: Pending
	local ok = withRetry("save " .. player.UserId, function()
		return pcall(s.UpdateAsync, s, key(player), function(old: any)
			return saveTransform(old, applying, os.time(), mode)
		end)
	end)
	if ok then
		subtractPending(session.Pending, applying)
		local snapshot = deepCopy(session.Profile)
		for _, fn in table.clone(savedListeners) do
			task.spawn(fn, player, snapshot)
		end
	end
	inFlight -= 1
	return ok
end
```
Replacement code (also add `Saving: boolean,` to `type Session` after `Leaving: boolean,`, add `Saving = false,` to the session table in onPlayerAdded after `Leaving = false,`, and add `local SAVE_WAIT_POLL_SECONDS = 0.1` beside `SHUTDOWN_POLL_SECONDS`):
```lua
local function save(player: Player, session: Session, lockMode: string): boolean
	local s = getStore()
	if not s or not session.Persistent then
		return false
	end
	-- An unloaded session is written only when it ends (release or shutdown),
	-- so a save can never race the load that would replay the same ops.
	if not session.Loaded and lockMode == "refresh" then
		return false
	end
	-- One save at a time per session: the same pending ops are never applied twice.
	inFlight += 1
	while session.Saving do
		task.wait(SAVE_WAIT_POLL_SECONDS)
	end
	if pendingEmpty(session.Pending) and lockMode == "none" then
		inFlight -= 1
		return true
	end
	session.Saving = true
	-- An unloaded session must not touch the lock another server may own.
	local mode = if session.Loaded then lockMode else "none"
	local applying = deepCopy(session.Pending) :: Pending
	local ok = withRetry("save " .. player.UserId, function()
		return pcall(s.UpdateAsync, s, key(player), function(old: any)
			return saveTransform(old, applying, os.time(), mode)
		end)
	end)
	if ok then
		subtractPending(session.Pending, applying)
		local snapshot = deepCopy(session.Profile)
		for _, fn in table.clone(savedListeners) do
			task.spawn(fn, player, snapshot)
		end
	end
	session.Saving = false
	inFlight -= 1
	return ok
end
```
`inFlight` is raised before the wait, so BindToClose also waits for a save that is queued behind another one.
Verification: add a MetaHarness case. With a persistent session (Studio API access on), Apply `{Add HubGold 100}`, start `save(..., "refresh")` and `save(..., "release")` in the same frame, then read the store: HubGold must rise by exactly 100.

#26 [HIGH]: normalize() permanently deletes owned items whose Config row is missing
Location: ServerScriptService.Server.Services.StatsService:235-241 (idSet), 247-249 (isCosmetic), 285-291 (normalize calls)   (mirror: ServerScriptService/Server/Services/StatsService.luau:285)
Expected: owned items, which are non-additive state, survive config changes. A union field must never shrink.
Actual: normalize runs on the stored record inside every save, load and receipt UpdateAsync (saveTransform, loadTransform, receiptTransform). Its idSet removes every Owned.Classes, Owned.Cosmetics and IndexSeen id that has no row in Config.Meta at that moment. The next write then stores the pruned set. Any of these silently wipes items from every player who loads or saves:
- renaming a placeholder cosmetic id;
- retiring a seasonal item;
- a partial or failed MetaConfig deploy.
Those items include anything bought with Gems, and Gems become Robux-purchasable once packs are enabled. The Own op is a union, but the union is applied to an already pruned set, so nothing restores the deleted ids.
Impact: irreversible loss of purchased cosmetics and classes on a routine config edit.
Fix: luau-scripter — keep every well-formed owned id. Only the equip checks consult Config, and no code iterates the owned sets (grep: lookups only), so unknown ids are inert.
Current code:
```lua
local function idSet(t: { [string]: any }, valid: (string) -> boolean)
	for id, v in t do
		if type(id) ~= "string" or v ~= true or not valid(id) then
			t[id] = nil
		end
	end
end

local function isClass(id: string): boolean
	return META.Classes.Rows[id] ~= nil
end

local function isCosmetic(id: string): boolean
	return META.Cosmetics.Rows[id] ~= nil
end
```
Replacement code:
```lua
-- Keeps every well-formed owned id, known to Config or not: an id whose row
-- is missing today (renamed, retired, a bad deploy) must survive the next
-- save, because ownership is never re-derivable. Only junk entries go.
local function idSet(t: { [string]: any })
	for id, v in t do
		if type(id) ~= "string" or v ~= true then
			t[id] = nil
		end
	end
end

local function isClass(id: string): boolean
	return META.Classes.Rows[id] ~= nil
end
```
Current code (inside normalize):
```lua
	idSet(classes, isClass)
	classes[PROFILE.DefaultClass] = true
	idSet(cosmetics, isCosmetic)
	local seen = tableField(data, "IndexSeen", fresh.IndexSeen)
	idSet(seen, function(id)
		return isClass(id) or isCosmetic(id)
	end)

	local equipped = tableField(data, "Equipped", fresh.Equipped)
	if type(equipped.Class) ~= "string" or not classes[equipped.Class] then
```
Replacement code:
```lua
	idSet(classes)
	classes[PROFILE.DefaultClass] = true
	idSet(cosmetics)
	local seen = tableField(data, "IndexSeen", fresh.IndexSeen)
	idSet(seen)

	local equipped = tableField(data, "Equipped", fresh.Equipped)
	if
		type(equipped.Class) ~= "string"
		or not classes[equipped.Class]
		or not isClass(equipped.Class)
	then
```
The Equipped slot loop below already checks the row, so it needs no change.
Verification: in C21's migrate cases, add a record with `Owned.Cosmetics = { Retired_Hat = true }`. After `_Test.Migrate` and `_Test.Merge`, `Retired_Hat` must still be true and no Equipped slot may hold it.

#27 [LOW]: A player who leaves while the profile is loading leaves the session lock behind for up to 150 s
Location: StatsService tryLoad (813-842) and the PlayerRemoving save (1041-1048)
Expected: lock released on leave.
Actual: loadTransform writes `Lock = {JobId}`. If the player leaves before finishLoad runs, the release save sees `session.Loaded == false` and uses mode "none", so the lock stays until LockStaleSeconds (150 s). A quick rejoin then waits LockWaitSeconds (15 s) before stealing it, with spends off meanwhile.
Fix: luau-scripter — in tryLoad, when `status == "ok"` but `sessions[player] ~= session`, run one release write: `withRetry("unlock " .. player.UserId, function() return pcall(s.UpdateAsync, s, key(player), function(old: any) return saveTransform(old, emptyPending(), os.time(), "release") end) end)`.

#28 [LOW]: Level-up rewards can repeat when a match ends before the profile loads
Location: RewardService.pay (lines 164-178)
Actual: an unloaded profile is the default (Xp 0, LevelRewarded 1). Its level-up Adds (Gold and Gems for levels 2..n) are queued and replayed on the real record at load. The guarding `Max LevelRewarded` op does not undo the Adds.
Impact: duplicated level rewards, but only when a load is late or failing (rare on live).
Fix: luau-scripter — wrap the level-up block in `if StatsService.IsLoaded(player) then ... end`. A late load then pays those levels on the next match that crosses them, as the rewardedTo loop already allows.

#29 [LOW]: Hub bots do not re-assert server network ownership
Location: BotService tickBot hub branch
Actual: the match branch re-asserts `SetNetworkOwner(nil)` every tick; the hub branch does not. Ownership is set once in Bot.LoadCharacter, which is sufficient today.
Fix: luau-scripter — before HubBrain.Tick, add `if root:GetNetworkOwner() ~= nil then root:SetNetworkOwner(nil) end` inside the existing pcall, for parity.

#21 [LOW, carried]: remote-audit is blind to Net.Get-wired handlers (Game Master, pipeline).
#22 [LOW, carried]: strict Script Analysis output is still unseen; now 60 scripts.

KID SAFETY:
- Paid grants:
  - Only in MarketplaceService.ProcessReceipt → ReceiptService.Process (ReceiptService.luau:63).
  - The grant and the ledger entry are written in one UpdateAsync (StatsService.CommitReceipt / receiptTransform). A retried PurchaseId returns "already" and makes no write.
  - PurchaseGranted is returned only after the commit; any failure, unloaded profile or absent player returns NotProcessedYet.
  - The ledger is trimmed to the newest 200 entries.
  - There is no PurchaseFinished handler anywhere.
  - Store_PromptProduct only prompts, and only when a pack is Enabled with a ProductId. All 4 packs ship Enabled=false with no ProductId (C1-clean).
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:63 (mirror grep: one assignment).
- PolicyService and paid random items:
  - PolicyGate.Load is pcall'd. An error, or a player not yet loaded, means "no" (cache nil → false).
  - CrateService checks `CanBuyRandomItem` on the server before every Gem Crate roll.
  - The roll is on the server, from Config odds (Wood 62/26/9/3 = 100; Gem 35/38/19/6.5/1.5 = 100).
  - MetaUI shows exactly those Config odds, normalised, per rarity. It also shows the pity line ("<rarity> or better in N opens, n left"), which matches RollRarity's forced tier at `pity + 1 >= PityAt` and NewPity's reset.
  - Duplicates refund in the crate's own currency, so Robux-derived Gems never reach HubGold.
  - The Gem Crate is declared PaidRandom ahead of Gem packs going live; that declaration is Aiden's questionnaire gate.
- Free text between players: none. No TextBox anywhere in the place (search_game_tree, Studio 1ba306bb).
  - Kill lines are Config templates filled with DisplayNames through function replacement.
  - BigRoll announcements and leaderboards show DisplayNames or Roblox usernames only.
- Client-supplied amount/reward/position/outcome: none. Every handler takes an id or an index (table above). The training dummy's damage number is client-only, with no remote and no reward.
- [BOT] labelling in the hub: hub bots get the [BOT] Humanoid DisplayName and a server NameTag via Participant.DisplayName. They are never in Players, leaderstats or boards, and are never paid (RewardService pays only IsPlayer and IsPresent).

VERIFIED CORRECT:
- Security:
  - Every hub handler starts with RateLimiter.Guard: per-remote gap from Config, present, loaded, not in a match.
  - Ids are length-capped, and every price and cost comes from Config on the server.
  - The match handlers are unchanged since the bots review (#20 fix intact).
- Data:
  - Migration v1 → v2 is lossless:
    - MIGRATIONS[0] stamps v0.
    - MIGRATIONS[1] fills only missing v2 fields from defaults, so Wins, Kills and unknown keys stay.
    - A v2 record touched by an older v1 server (stamped back to 1, fields kept) re-migrates without loss.
  - The non-additive state is handled correctly by the op model:
    - Own is a union; Max and Min are monotone.
    - Set is last-write, applied once, and protected by subtractPending's equality check.
    - Spends are negative Adds against a balance checked in memory, behind the session lock and IsLoaded.
    - Set ops are dropped before load.
    - Two remaining defects: #25 (overlapping saves) and #26 (pruning).
  - Session lock: claimed at load, refreshed by autosave, released on leave. Steal happens after LockWaitSeconds; a lock older than LockStaleSeconds counts as stale.
  - Retry: 3 tries with backoff on every UpdateAsync, each with a literal pcall.
  - BindToClose saves every session and waits on inFlight for up to 25 s.
  - Studio fallback never writes live:
    - Studio resolves `StudioDataStoreName` and `StudioStoreNames` for the boards.
    - An in-memory (non-persistent) session never saves.
    - Every `_Test` hook asserts IsStudio.
- Bots never earn or save:
  - RewardService pays only IsPlayer, IsPresent, non-quit players.
  - OnStat is gated as in the bots review.
  - LeaderboardService submits only from StatsService.OnSaved for Players.
  - LoadoutService applies only to IsPlayer, and only in Bed Wars and Sky Wars; harness matches only with Data.Meta, so C01-C19 are unaffected.
- Match balance:
  - LoadoutService clamps MaxHealth to MaxHealthCap and WalkSpeed to [WalkSpeedMin, WalkSpeedMax].
  - The armour floor never lowers armour.
  - Sharp Start replaces the Bed Wars sword, or adds one only if the player has none.
  - Iron Purse is added after BedWars Start zeroes currencies.
  - ApplyStart is pcall'd in MatchService.Start, and onMatchEnded (rewards) is pcall'd in End.
  - Class and upgrade advantages are pay-for-advantage, which the 2026-10-26 policy allows. Prices remain Aiden's pricing gate.
- Currency names: the meta layer uses HubGold and Gems attributes only. LobbyService's RESET_ATTRIBUTES (match Gold/Emerald/...) is unchanged and never touches HubGold or Gems. ClassService's `Kind = "Gold"` is a Config label that maps to HubGold.
- Leaderboards:
  - Stores are resolved lazily under pcall.
  - GetSortedAsync and SetAsync are pcall'd and gated by GetRequestBudgetForRequestType ≥ MinBudget.
  - Refresh runs every 120 s, staggered.
  - Submits happen on save only, and only when a value changed.
  - The statue is pcall'd (CreateHumanoidModelFromUserId), with a stone rig fallback using UserId 0.
- Textures:
  - resolveTextures runs once.
  - A missing MaterialVariant or TopFace falls back to today's Material+Color, with one warn line.
  - ColorMap is read under pcall.
  - Team wool keeps its tint through o.Color.
- Cosmetics:
  - There are 7 slots.
  - Hats and capes are cloned from ServerStorage.Cosmetics, with a part fallback.
  - Cos_<Slot> attributes are server-written.
  - Locker_Equip validates the slot and the owned row.
  - Dress happens on spawn and on hub re-dress.
- MetaUI client trust: it reads Profile_Sync and attributes for display only, and fires only ids (13 sites).
- Not confirmed (static read only):
  - (a) Real DataStore behaviour: the lock, steal, receipt ledger and seasonal boards. Every Studio run used the in-memory fallback (Persistent false). This needs Studio API access, Aiden's studio_ui gate.
  - (b) Odds as shown versus as rolled over a live sample: C28 matched within 1.0 percentage point over 20,000 rolls per crate, which is good evidence.
  - (c) The single-session C01-C38 proof (computer-player).
  - (d) S13 MatchHud wiring has slipped. Matches still use the legacy HUD, so there is no defect, only missing polish.

WAITING ON AIDEN:
- pricing: every price, odds row, refund, pack size and currency reward in Config.Meta is a flagged placeholder; Gem packs stay Enabled=false with no ProductId until Robux prices and developer products exist.
- questionnaire: declare paid random items (Gem Crate; Gems sold for Robux once packs are enabled; odds shown; PolicyService fails closed) and pay-for-advantage (class and upgrade stat bonuses), alongside the existing PvP violence item.
- studio_ui: turn on Studio API access so the v2 profile, the session lock, the receipt ledger and the seasonal boards can be tested against real DataStores before any pack is enabled.

FIX ORDER: #25, then #26 (both StatsService, one rewrite pass), then #27 and #28 in the same pass. #29 at the next BotService touch. After the fixes, the Game Master re-mirrors and takes the schema-guard baseline. #21 and #22 per r2.

VERDICT: NEEDS FIXES

=== R2 (hub fix round 1) ===
Source: on-disk mirror only, as asked; I did not call Studio.
Diff: `git diff 450dea0` (3cc2926). It touches StatsService, RewardService, BotService and MetaHarness; the manifest also changed.
Scripter evidence: FIX ROUND 1 section of reports/v1/luau-scripter-hub.md.
Gate: PASS with 0 findings. Schema hash 70e910bc5e450745, still v2, with no baseline. remote-audit is still blind (#21). No handler changed, so the hand audit above still holds.

- #25 FIXED. StatsService save() (lines 750-787):
  - An unloaded session skips autosave ("refresh").
  - `inFlight` is raised before the per-session `while session.Saving` wait.
  - The pending-empty early return lowers `inFlight` again.
  - `Saving` is set before the copy and UpdateAsync, and cleared after the subtract.
  - Session type and init carry `Saving = false`.
  - Deadlock check (asked): none is possible.
    - `Saving` is only ever set and cleared inside save(). Every statement between the set and the clear is non-throwing: withRetry wraps UpdateAsync in a literal pcall, so an error inside the transform is caught too; subtractPending and deepCopy are pure; listeners run via task.spawn. So `Saving` is always cleared.
    - A waiter is bounded by one save: 3 tries with 1 s and 2 s backoff, plus UpdateAsync time.
    - PlayerRemoving only yields its own handler thread.
    - BindToClose waits on `inFlight` with its 25 s deadline, and queued waiters are counted in it, so shutdown waits for them instead of exiting early.
  - Scripter evidence: SaveRace, two concurrent saves after +100 → stored +100 exactly once, in two sessions.
- Never-loaded session (asked): writes correctly.
  - Autosave skips it.
  - PlayerRemoving and BindToClose "release" run with mode "none", because Loaded is false, so they never touch a lock another server holds. They write the queued Add/Own/Max/Min ops; Set ops were already dropped at Apply. This is the intended behaviour: earnings kept, nothing derived from defaults.
  - #27 covers the lock this server claimed itself.
- #26 FIXED.
  - idSet keeps every well-formed id (string key, value true) in Owned.Classes, Owned.Cosmetics and IndexSeen.
  - isCosmetic is removed (no references left).
  - The equipped class must be owned and known to Config (isClass).
  - Equipped slots still check the row.
  - Scripter evidence: Retired_Hat is kept through save and reload.
  - SCHEMA_VERSION 3 (asked): not warranted.
    - The saved shape is unchanged: same fields, same types, same maps of string to true. Only the normalisation rule changed, from pruning to keeping. No record needs a migration step to be read correctly by either rule.
    - A version bump would add a MIGRATIONS[2] no-op and nothing else.
    - Keep v2. The Game Master should now take the schema-guard baseline (`foreman.mjs schema-snapshot` on the next staged version), so later shape changes are compared against it.
    - Ids already pruned by the old rule are not recoverable. That affects only Studio and the in-memory fallback, because no persistent v2 profile has been written yet (every run so far was Persistent false).
- #27 FIXED: tryLoad, when status is "ok" but the player already left, runs one release write (`saveTransform(old, emptyPending(), …, "release")`), which clears only our own lock.
- #28 FIXED: RewardService pays level-up rewards only when `loaded`. An unloaded profile adds no level Adds and no LevelRewarded op. The next match after the load pays any level it crosses.
- #29 FIXED: the hub branch of tickBot re-asserts `SetNetworkOwner(nil)` inside the same pcall as HubBrain.Tick.
- Regressions: none found in game code. RewardService still computes and reports the summary for unloaded players (levelGold 0); C23 gold 201 is unchanged per the evidence.

ISSUES (R2): 3 open (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)
- #30 [LOW]: Studio-only. `_Test.SaveRace` (StatsService 1151-1208) sets the module-level `testStore` and resets it only at the end. If the hook errors midway (e.g. `afterSave` nil), every later save in that Studio session goes to the stand-in store.
  - Fix: luau-scripter — run the body after `testStore = fake` inside `local ok, result = pcall(function() ... end)`, set `testStore = nil` and restore `session.Persistent` unconditionally after it, and return `result` or `{ ok = false, error = tostring(result) }`.
  - It is unreachable on live: assertStudio guards the hook, and testStore is nil unless the hook runs.
- #21 [LOW, carried]: remote-audit blind (Game Master, pipeline).
- #22 [LOW, carried]: strict Script Analysis output unseen (60 scripts).

KID SAFETY (R2): unchanged and clean. The receipt, PolicyGate, odds, crate, store and handler paths were not touched by this diff.

WAITING ON AIDEN:
- pricing, questionnaire, studio_ui: unchanged from above. The studio_ui item still matters: real-DataStore behaviour of the lock, ledger and boards has only been proven against stand-ins.

FIX ORDER: #30 at the next StatsService touch; #21 and #22 per r2; Game Master takes the schema-guard baseline.

VERDICT: PASS

=== S13 (MatchHud wiring + #30) ===
Source: on-disk mirror only, as asked; I did not call Studio.
Diff: `git diff 0bdb476` (5af2d2e). The new file is Controllers/MatchHud.luau (626 lines, read in full). Changed: MetaConfig (MatchHud and Audio rows), Net (header only), BedWars, MatchService, StatsService (#30), ClientMain, Hotbar and Hud; all read.
Gate: PASS with 0 findings. remote-audit is still blind (#21). No client->server handler was added or changed: MatchHud fires only the existing Queue_Request "LeaveMatch", and Hud_Notice gained optional server->client args only.

Checks the coordinator asked for:
- Client trusts nothing new: verified.
  - MatchHud is display only. Every input it reads is type-checked before use: Hud_Scoreboard lines (strings only, tags stripped), Hud_Notice (`kind == "Kill"`, `mine == true`), Hud_Title (must be an EndTitles key), Meta_Result "Reward", and attributes (Mode, MatchStartedAt, Armor, AccountXp*, Iron/Gold/Emerald).
  - The server's `kind` and `mine` only route a line and pick a sound. `mine` is computed on the server (`killer == player`).
- Two HUDs or none: verified.
  - If PlayerGui.MatchHud is missing, Init returns before touching Hotbar or Hud (warns once), so the legacy HUD stays fully in charge.
  - If it is present, a single onModeChanged sets `gui.Enabled`, `Hotbar.SetLegacyVisible(not active)` and `Hud.SetMatchHudActive(active)` together, on every Mode change and once at Init.
  - The legacy notice feed stays on for non-kill notices.
  - Hud.Init runs before `task.spawn(MatchHud.Init)` in ClientMain, so `sidebar` and `leaveButton` exist when MatchHud calls in.
  - One gap: Moments missing while MatchHud is present loses the end title (#32, LOW).
- KillFeed RichText injection: no exploitable path.
  - Kill lines are built on the server from a Config template plus Participant.DisplayName via function replacement (CosmeticService.KillLine), with a fixed suffix in BedWars.
  - Roblox display names and usernames cannot contain `<`, `>` or `&`, and bot names are Config constants, so no tag can reach the line.
  - MatchHud's setText does not escape, and the KillFeed labels are designer-built (their RichText setting is not in the mirror). Defence in depth is #31 (LOW).
- Countdown vs clock skew: safe.
  - Both ends use `workspace:GetServerTimeNow()` (server stamp `MatchStartedAt`, client difference), which the engine keeps in sync.
  - Grace comes from shared Config.Modes.
  - It is display only (the server enforces grace in CanDamage and CanBreak).
  - The loop exits on a token change or when the time runs out.
  - Modes without Grace (Bed Wars, Sky Wars, Murder Mystery) show nothing.
- LobbyButton and L key fire only `Queue_Request("LeaveMatch")`. The server handler applies its 0.25 s per-player gap first and leaves only when the player is in a match.
  - The key handler ignores input the game already processed (`processed`, e.g. while chat is focused).
  - It only runs while `gui.Enabled`, which means in a match.
- Connections on respawn or leave: clean.
  - The one per-character connection (healthConn) is disconnected before every rebind.
  - A stale WaitForChild resolve is dropped by the `character ~= player.Character` check.
  - Every other connection is made once in Init.
  - Countdown, kill-feed expiry and end moment are token-guarded, and leaving a match bumps the countdown token and hides it.
- #30 FIXED.
  - SaveRace runs its body under pcall, then restores `session.Persistent` and sets `testStore = nil` on every path. It returns `{ ok = false, error }` on failure.
  - A save still running past the hook's 10 s wait keeps the store it captured at entry, so resetting `testStore` cannot redirect it. Studio only.
- MatchStartedAt cleared: yes.
  - LeaveMatch clears it with Mode and TeamColor whenever the participant is not leaving the game. Close routes every remaining participant through LeaveMatch, and a leaving player's attributes go with the Player.
  - Start sets a fresh stamp for every participant, so a new match always fires the change signal.
- Server diff: no regressions.
  - Match.Notice gained `(kind?, killer?)` and sends `kind` and `killer == player` through Participant.FireClient, so bots are still skipped.
  - The death notices in HandleDeath and BedWars are tagged "Kill".
  - Every other Notice caller is unchanged (`kind` nil, so it shows in the legacy feed).

ISSUES (S13): 4 open (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

#31 [LOW]: KillFeed lines are assigned as text without forcing plain rendering
Location: StarterPlayer.StarterPlayerScripts.Controllers.MatchHud:411-422 (renderKillFeed)
Expected: server text that contains player names renders as plain text whatever the designer's label settings are.
Actual: if a KillFeed Line label has RichText on, a name containing markup would be parsed. That cannot happen with today's name rules, so this is defence in depth only.
Fix: luau-scripter — force plain text on the lines the feed writes.
Current code:
```lua
	for i = 1, MH.KillFeedLines do
		local line = feed:FindFirstChild("Line" .. i)
		local text = killLines[i]
		setText(line, text or "")
		setVisible(line, text ~= nil)
	end
```
Replacement code:
```lua
	for i = 1, MH.KillFeedLines do
		local line = feed:FindFirstChild("Line" .. i)
		local text = killLines[i]
		if line and (line:IsA("TextLabel") or line:IsA("TextButton")) then
			line.RichText = false -- kill lines carry player names: always plain text
		end
		setText(line, text or "")
		setVisible(line, text ~= nil)
	end
```

#32 [LOW]: Moments missing while MatchHud is present loses the match-end title
Location: Controllers.Hud (Hud_Title handler) and Controllers.MatchHud:552-560 (Init), 497-525 (showEnd)
Actual: Hud suppresses "VICTORY!", "GAME OVER" and "DRAW" whenever MatchHud is active. showEnd returns silently when `moments` or its Victory/Defeated frames are missing, so the player sees no end title at all.
Fix: luau-scripter — suppress the legacy end title only when the end moments exist:
- In Hud, change the signature to `function Hud.SetMatchHudActive(active: boolean, endMoments: boolean?)`, store `endMomentsActive = active and endMoments == true`, and in the Hud_Title handler test `endMomentsActive` instead of `matchHudActive`.
- In MatchHud.onModeChanged, call `Hud.SetMatchHudActive(active, moments ~= nil and moments:FindFirstChild("Victory") ~= nil and moments:FindFirstChild("Defeated") ~= nil)`.

#21 [LOW, carried]: remote-audit blind (Game Master, pipeline).
#22 [LOW, carried]: strict Script Analysis output unseen (61 scripts).

KID SAFETY (S13): unchanged and clean.
- No new remote, TextBox, purchase or random path.
- Kill-feed names are server-built from DisplayNames and [BOT] names.
- The new sounds are listed in content/assets.json (content-lint 0).

VERIFIED CORRECT (S13): see the checks above.
Not confirmed:
- (a) The KillFeed Line labels' RichText property and the Moments frame names in the built UI. Both are designer-owned and not in the mirror; a playtester UI pass can read them.
- (b) The countdown's look on a laggy client. It is display only.

WAITING ON AIDEN: unchanged (pricing, questionnaire, studio_ui).

FIX ORDER: #31 and #32 at the next client touch; #21 and #22 per r2.

VERDICT: PASS

=== LOOK FIX (legacy HUD retirement, routing, crate reveal, HubFx, #31/#32) ===
Source: on-disk mirror only, as asked; I did not call Studio.
Diff: `git diff 55c2531` (e1b0e5d, 9a1b987, 12e676b), 17 files. I read in full: the new Controllers/HubFx.luau (202 lines) and every hunk of Config, IconRects, MetaConfig, Kit, BedWars, ClassService, LeaderboardService, LobbyService, MatchService, ClientMain, Hotbar, Hud, MatchHud, MetaUI and UI.
Gate: PASS with 0 findings. remote-audit is still blind (#21). No client->server handler was added or changed: the new client code fires only the existing Locker_Equip (WEAR) and Queue_Request, and Hud_Notice gained the server->client kind "Bed".

Checks the coordinator asked for:
- Legacy-HUD retirement can't strand a player.
  - ClientMain sets `modernUi` only when StarterGui ships both HubHud and MatchHud. Only then are the legacy sidebar, titles, notice strip and legacy hotbar UI skipped (`Hud.Init(cb, false)`, `Hotbar.Init(false)`).
  - Hotbar state, keys, wheel and Inventory_SelectSlot still run.
  - The Leave path survives every combination:
    - Hud.buildMenu always builds `leaveButton`. Its visibility is `inMatch and not matchHudActive`, so it shows whenever MatchHud did not bind (SetMatchHudActive is never called then).
    - When MatchHud binds, its LobbyButton and the L key fire `Queue_Request("LeaveMatch")`. The server gate is unchanged (0.25 s gap, in-match only).
  - If HubPanels fails to bind, `Hud.SetLegacyMenu(true)` restores PLAY.
  - The one degraded case is narrow: StarterGui ships both GUIs, but the PlayerGui copy fails to arrive within BindWaitSeconds (10 s). The player then keeps a Leave button and the PLAY path but has no hotbar visuals, titles or notices (#35, LOW).
- Notice routing.
  - In a match with modernUi, every Hud_Notice and every non-end Hud_Title goes to MatchHud's KillFeed (`routeAll`). Titles are joined with `Copy.TitleJoin`.
  - In the hub, MetaUI's Notice banner takes notices while `Mode` is nil.
  - Without modernUi, the legacy strip shows everything except Kill lines while MatchHud is up (S13 behaviour).
  - Each notice is shown in exactly one place; none is dropped or duplicated.
- Crate reveal.
  - The overlay now stays until NICE (hides) or WEAR (fires Locker_Equip, which the server validates for slot and ownership). `RevealHoldSeconds = 30` only clears a forgotten overlay.
  - A second roll during a reveal re-stamps `RevealToken` and `ShowToken`, so the earlier beats and the earlier 30 s close can't hide the newer reveal early.
  - Input is not trapped: the overlay is a Moments frame, NICE closes it at once, and the server rate-limits Crate_Open (0.8 s) whatever the UI shows.
- Price-button affordability is display only. priceColor reads the client's synced view and only picks a colour (slate when short). Class_Unlock, Upgrade_Buy, Store_Buy and Crate_Open still check funds on the server and answer "funds".
- HubFx.
  - Client-only, with no remotes and no server reads beyond the replicated map, tags and the server-written `StatueChanged` attribute.
  - Templates are cloned from ReplicatedStorage.Assets.Fx, and a missing one warns once.
  - Emitter counts are bounded: 1 portal shimmer, `LeafEmitters = 2` leaf emitters moved among canopies within 90 studs, and one dust burst per statue slot (3), using each template's EmitCount and only within 150 studs of the camera.
  - It is streaming-aware (Map.DescendantAdded, canopies streamed out are pruned), with one defect: #34 (LOW).
- Leaderboard, lighting, config.
  - LeaderboardService text sizes moved to Config, and the season number was dropped from the header copy. Display only; budgets and pcalls are untouched.
  - LobbyService adds Atmosphere.Offset. Both presets (GoldenHour 0.5, BrightNoon 0.25) define it, in separate tables.
  - ClassService plate text is grouped ("4,500g" / "500 Gems") using defined Currencies rows.
  - Rarity colours, the 17.2 golden hour, the icon atlas v2 (C3-clean per the gate) and Diamond added to MatchHud.Resources (display only) were all checked.
- Kit floating label.
  - `Kit.Hologram(..., size?)` keeps its old offset-sized path when `size` is nil.
  - BedWars generators are the only caller (grep), passing GeneratorLabel and a per-resource LabelHeight that all four Generators rows define.
  - The bot harness does not use Kit.Hologram, so its labels and checks are unaffected.
- Honest bot copy.
  - The start notice is now "%d bot(s) joined" plus "Wins vs bots don't count", which is still truthful and still says bots.
  - Name tags keep the "[BOT] " prefix (unchanged).
  - It no longer mentions that kills on bots aren't saved. That is acceptable; adding "Kills/wins vs bots don't count" to BotNote would restore it.
- #31 CONFIRMED: renderKillFeed sets `RichText = false` on every Line before writing (MatchHud.luau:423-425).
- #32 CONFIRMED:
  - `Hud.SetMatchHudActive(active, endMoments)` suppresses the legacy end title only when the Victory and Defeated moments exist.
  - With routeAll, showEnd falls back to a feed line when the moment is missing, so the result is always on screen.

ISSUES (LOOK FIX): 4 open (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

#34 [LOW]: A leaf emitter destroyed with a streamed-out canopy stops the leaf loop
Location: StarterPlayer.StarterPlayerScripts.Controllers.HubFx:99-156 (swapLeaves / startLeaves)
Actual: swapLeaves parents a pooled Attachment to a canopy. When that canopy streams out, locally created children are destroyed with it. The next `att.Parent = pick.part` then throws ("Parent property is locked"), and the error ends the `while true` thread in startLeaves, so leaves stop for the rest of the session. Cosmetic only.
Fix: luau-scripter — replace a destroyed emitter and protect the loop.
Current code (in swapLeaves):
```lua
	for i, att in leafPool do
		local pick = near[i]
		if pick then
			if att.Parent ~= pick.part then
				att.Parent = pick.part
			end
			setLooping(att, true)
		else
			setLooping(att, false)
		end
	end
```
Replacement code:
```lua
	for i = 1, #leafPool do
		local att = leafPool[i]
		local pick = near[i]
		if pick and att.Parent ~= pick.part then
			if not pcall(function()
				att.Parent = pick.part
			end) then
				-- Destroyed with a canopy that streamed out: make a fresh emitter.
				local fresh = clone("LeafFall")
				if not fresh then
					return
				end
				fresh.Name = att.Name
				fresh.Parent = pick.part
				leafPool[i] = fresh
				att = fresh
			end
		end
		pcall(setLooping, att, pick ~= nil)
	end
```
Current code (in startLeaves):
```lua
		while true do
			swapLeaves()
			task.wait(FX.LeafSwapSeconds)
		end
```
Replacement code:
```lua
		while true do
			local ok, err = pcall(swapLeaves)
			if not ok then
				warnOnce("LeafFall swap: " .. tostring(err))
			end
			task.wait(FX.LeafSwapSeconds)
		end
```

#35 [LOW]: With modernUi, a PlayerGui MatchHud or HubHud that fails to bind leaves no legacy info HUD
Location: ClientMain (modernUi decision), Controllers.MatchHud.Init, Controllers.Hud, Controllers.Hotbar
Actual: modernUi is decided from StarterGui contents. If the PlayerGui copy does not arrive within BindWaitSeconds (CharacterAutoLoads is off, so PlayerGui fills on the first LoadCharacter), MatchHud.Init returns, but the legacy sidebar, titles, notices and hotbar visuals were never built. The Leave button and PLAY path remain (see above), so nobody is stranded, but the match is played without a visible hotbar or messages.
Fix: luau-scripter — make the fallback late-bindable:
1. Have `MatchHud.Init` and `MetaUI.Init` return whether they bound.
2. Expose `Hotbar.EnableLegacy()` (calls buildLegacy once, guarded by `legacyBuilt`).
3. Expose `Hud.EnableLegacy()` (sets `legacyBuilt = true` and runs buildSidebar, buildTitles and buildFeed once).
4. In ClientMain, replace `task.spawn(MatchHud.Init, modernUi)` with:
```lua
task.spawn(function()
	if not MatchHud.Init(modernUi) and modernUi then
		-- MatchHud never reached PlayerGui: bring the legacy HUD back.
		Hotbar.EnableLegacy()
		Hud.EnableLegacy()
	end
end)
```

#21 [LOW, carried]: remote-audit blind (Game Master, pipeline).
#22 [LOW, carried]: strict Script Analysis output unseen (62 scripts).

KID SAFETY (LOOK FIX): unchanged and clean.
- No new remote, TextBox, purchase, random or pricing path.
- Unaffordable prices are display only.
- Crate odds and pity text are unchanged.
- Feed lines are forced to plain text (#31).
- Bot copy stays honest.

VERIFIED CORRECT (LOOK FIX): see the checks above.
Not confirmed (static read only):
- (a) The designer UI's Moments.Victory/Defeated, CrateReveal children and KillFeed Line names in the built StarterGui; the scripter's evidence says Victory and Defeated were verified.
- (b) Particle visual load on low-end clients (bounded counts as above).
- (c) Font preload timing (pcall'd and harmless).

WAITING ON AIDEN: unchanged (pricing, questionnaire, studio_ui).

FIX ORDER: #34 and #35 at the next client touch; #21 and #22 per r2.

VERDICT: PASS

=== PRODUCTS (Gem packs priced, 4 developer products) ===
Source: on-disk mirror only, as asked; I did not call Studio.
Diff: `git diff HEAD~1` (1c2b250): MetaConfig Products and the MetaUI pack cards. No server script changed.
Gate: PASS with 0 findings. remote-audit is still blind (#21), so I traced the purchase path by hand below.

Checks the coordinator asked for:
- The ByProductId map builds from the new rows.
  - MetaConfig's tail loop indexes every pack whose `ProductId` is a number > 0.
  - The four distinct ids map to their rows:
    - 3723654605 → GemPouch "Gem Handful" 55 Gems
    - 3723654827 → GemSack "Gem Pouch" 115
    - 3723654956 → GemChest "Gem Sack" 240
    - 3723655047 → GemVault "Gem Vault" 500
  - No zero id is written.
- ReceiptService grants exactly the row's Gems, once.
  - `Process` looks the receipt up in `Config.Meta.Products.ByProductId[receipt.ProductId]`, and the grant op is `{ Add Gems = pack.Gems }` taken from that row. The amount never comes from the client or the receipt.
  - The grant goes through `StatsService.CommitReceipt`: one UpdateAsync that writes the Gems and `Receipts[PurchaseId]` together.
  - A Roblox retry of the same PurchaseId finds the ledger entry and returns "already", with no write, and then PurchaseGranted.
  - `PurchaseGranted` is returned only after that write commits. Each of these returns `NotProcessedYet`, so Roblox retries later:
    - a failed write;
    - an unloaded profile;
    - a player who is not in the server.
  - The ledger keeps the newest 200 ids.
  - A pack later set `Enabled = false` is still honoured, which is correct: a paid receipt must always be granted.
  - Your evidence: the real-DataStore run (f29709e) proved C31 and cross-session persistence against real stores.
- Unknown product id: safe. `ByProductId` misses → `pack == nil` → `NotProcessedYet`. There is no grant and no ledger write; the receipt stays pending with Roblox. The universe has no other developer products today. Any added later need a row here (or their own branch) before they are sold.
- Enabled packs can only be prompted, never granted client-side.
  - The MetaUI BuyButton fires `Store_PromptProduct(packKey)`.
  - StoreService checks the guard (gap 2 s, loaded), the pack row, Enabled and `ProductId > 0`, then calls `MarketplaceService:PromptProductPurchase` and nothing else.
  - A whole-mirror grep finds no `PromptProductPurchaseFinished` or other `PurchaseFinished` handler, and no other Prompt* call.
- The only grant path is ProcessReceipt (confirmed by hand).
  - Exactly one assignment: `MarketplaceService.ProcessReceipt = ReceiptService.Process` (ReceiptService.luau:63).
  - The other `Add Gems` sites are free rewards: Index claims (IndexService:116) and level-ups (RewardService:180, loaded profiles only).
  - ClassService:100 is a Gems spend.
  - The MetaHarness sites are Studio-only and guarded by assertStudio.
  - No client code writes currency.
- GetProductInfo display is safe.
  - `robuxPrice` runs `MarketplaceService:GetProductInfo(id, Enum.InfoType.Product)` in a task.spawn under pcall, at most one fetch in flight per id, and caches `PriceInRobux` per id.
  - On failure it clears the in-flight flag, so the next Shop render retries. Renders are event-driven, not a loop, so retries are bounded.
  - The price only fills the button text (`R$%d`, else "Buy"). It is never sent to the server and never read by any grant. The grant uses only the server's Config row.
- The PolicyService gate on the Gem Crate is unaffected (CrateService and PolicyGate are untouched).
  - Gems can now be bought with Robux, so the Gem Crate is a live paid random item. The gate fails closed, is checked on the server before every roll, and the odds and pity shown come from the Config the server rolls from.
  - The Tank class (500 Gems) is now pay-for-advantage with real money; the 2026-10-26 policy allows it, but it must be declared.

ISSUES (PRODUCTS): 2 open (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2): #21 and #22 (carried); #34 and #35 from LOOK FIX remain open. No new issue.

KID SAFETY (PRODUCTS):
- Paid grants: only in ProcessReceipt → ReceiptService.Process (ReceiptService:63). Idempotent ledger written with the grant in one UpdateAsync. Never from the client; no PurchaseFinished handler.
- ProcessReceipt count: 1.
- PolicyService: the Gem Crate (paid random, now real-money) is gated on the server and fails closed; odds and pity are shown from Config.
- Free text between players: none (unchanged).
- Client-supplied amount/reward/position/outcome: none. The client sends a pack key; Gems come from the server row; the shown Robux price is display only.

WAITING ON AIDEN:
- questionnaire: now urgent before any public release. Declare paid random items (the Gem Crate, bought with Robux-purchasable Gems; odds shown; PolicyService fails closed) and pay-for-advantage (the Tank class for 500 Gems, plus Gold upgrades), alongside the PvP violence item.
- live_publish: the first real Robux sale happens only after a publish; your note says a Studio test purchase is pending Aiden.
- pricing: resolved for the Gem packs and Gem prices (2026-10-29). Rows still flagged Placeholder (Gold prices, odds, refunds) remain his call.

FIX ORDER: n/a for this change; #34 and #35 at the next client touch; #21 and #22 per r2.

VERDICT: PASS
