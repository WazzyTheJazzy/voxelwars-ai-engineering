<!-- Filed verbatim by the Game Master from roblox-architect's returned document (the architect has no Write tool). 2026-11-18. Verified: header, HOOK, ORIGINALITY CHECK PASS, CONTENT LABEL TARGET Mild, KITS USED, PART BUDGET, PLAY-TEST WALKTHROUGH, ARCHITECTURE COMPLETE present; StatsService facts checked against the mirror (SCHEMA_VERSION 3, MIGRATIONS [0]-[2], normalize stamps the version). -->

# VOXELWARS K3b ADDENDUM — Architecture Document
Cycle: VoxelWars Release 2 (Wardrobe), K3b addendum (the Release 2 switch-on), 2026-11-18 | Studio: not provided. I made no Studio calls. The code truth is T-Interactive/games/voxelwars/src-mirror: 155 scripts, mirror-gate PASS 2026-11-18T20:03Z at place version 666, 0 findings | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-k3b-addendum.md
Architecture: the prompt has no separate Architecture line. The Task names the document this addendum amends, so I used it, as the K3 spec did with its own inputs: reports/v1/roblox-architect-class-kits-k3.md ("Build Order" → "K3b", :522-557, and "Risk Areas", :752-782), together with the decisions the Task lists | Task: TYPE C feature spec. It is an addendum to the K3 spec's K3b part that folds in everything decided since, so luau-scripter can prepare ONE reviewed K3b change and the Game Master can run the proof chain and the preflight from it.
Task type: C-SYSTEMIC | Genre: VoxelWars (live; universe 10773531246, place 102398406188704; live version v620; no publish since 2026-11-15)
Feature: K3b, the Release 2 switch-on. One reviewed change holds the nine sale rows, the two Theme lines and save format v4. This document also gives its checks (new C154), the preflight, the release chain and the rollback.
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: carried from the K3 spec (roblox-architect-class-kits-k3.md), which carried it from hub v3. K3b changes no loop, no store metadata and no place structure. The game-level RISK against Easy.gg BedWars is still Aiden's call. Keep the word "kit" out of Release 2's title, description and keywords.
CONTENT LABEL TARGET: Mild (as declared; audience 16+). K3b adds no descriptor: Kits are Gems only, the bundle has fixed contents, odds and chests are unchanged and both chests close where PolicyService restricts paid random items, and there is no trading and no free text.
KITS USED: none (carried: petsim does not fit; "Class Kits" is a product name in this game)
PART BUDGET: 0 new parts (hard limit 5000; actual before this cycle: 2,012 Workspace parts). Also 0 new scripts (155 stay) and 0 GuiObjects.

What I read:
- luau-notes.
- The K3 spec in full.
- roblox-architect-wardrobe-s10.md decision 1.
- roblox-architect-pricing-pass.md sections 4-5 and Build Order.
- luau-reviewer-r2-pricing.md, the procedure note.
- luau-reviewer-k3a-r8.md, luau-reviewer-s10-a5-ui.md (D1, :158, :163), roblox-playtester-s12-reruns.md :45, luau-scripter-k3a-rerun.md.
- state.json: asks 45 and 53-81, R2-C52, R2-S10, R2-K3, R2-ROADMAP, R2-PRICING-PASS, R2-PRICING-REVIEW, the verification entries of 2026-11-16 and 2026-11-18.
- buglist.md (HIGH, MEDIUM, LOW, F8).
- In the mirror:
  - StatsService (all of it);
  - MetaConfig :1-200, :876-1045, :1600-1760, :1955-2183, :2395-2434;
  - Theme :1-60 and its switch rows;
  - ClassKitService and StoreService headers;
  - MetaHarness metaPing, C21, C40, C46, C47 and CHECK_IDS;
  - WearHarnessMarks header and Schema;
  - KitArtHarness outfitSchema and c114Kit;
  - KitHarness freshRecord;
  - Main's harness block.
- foreman.json, releases/.schema-snapshot.json, reports/last-gate.json.
- pipeline/lib/gates/schema-guard.mjs (all of it) and foreman.mjs (runGates, mirror-gate, schema-snapshot).
- world/48_kit_verify.luau, world/47v_wardrobe_verify.luau and world/README.md.

## Overview

- **K3b is one change, reviewed once, applied in two parts.**
  - **Part T:** Studio-only test code. It is applied first and is publish-safe.
  - **Part L:** the live switch-on: StatsService v4, Theme, MetaConfig and two comment-only headers. It is applied in a fixed order in one sitting.
  - Between T and L, one short session on today's v3 code (step K3b-0) proves the Release 1 half of the save-format round trip. It also closes R2-S10-C114OFF.
- **In Studio, K3b changes only the nine sale rows and the save stamp.** Theme's two lines are already true there (`= IS_STUDIO`). So every rerun after K3b tests exactly what live servers will run.
- **Save format v4 loses no purchase, currency or ownership in any case.** Only a Release 1 server can reset a worn item, and only one whose row exists only with Theme.KitArt on: a new hat or cape (Slice 10), or a new trail (Slice 11). The player still owns it. That can happen in the publish window or after a rollback. "Restart servers for updates" bounds the window to minutes.
- **What changes against the K3 spec's K3b text:**
  - a v4 step;
  - a new check C154;
  - the R2 pricing preflight lines;
  - the c114Kit switch-off readings move before K3b, because a switch-off boot after K3b would sell Kits with no art;
  - Theme's now-unused `IS_STUDIO` line goes, and world/48's E2 follows;
  - review before the apply;
  - the server restart placed before schema-snapshot.

## Feature Scope
- **Flavour:** C-SYSTEMIC. World changes: none. New UI: none. New remote: none.
- **Agents:**
  - luau-scripter: prepares T and L offline from the mirror, applies them byte-exact, runs the reruns.
  - luau-reviewer: reviews the whole diff before any apply, then confirms the applied mirror.
  - roblox-playtester: Tests 1-8.
  - computer-player: the Release 2 walkthrough.
  - Game Master: mirror, gate, the live-parity session, the preflight, Creator Hub reads, schema-snapshot.
  - Aiden: ask 63, the sessions, the saves, Alt+P, the restart (or Claude in his Chrome with his OK).
- **Not needed:** world-builder, ui-designer.
- **Current actuals:**
  - 155 scripts, place digest 1850393607 (saved 2026-11-18 20:12Z, ask 81).
  - StatsService 40407 bytes / djb2 1721791440; schema v3 hash ac396a5502ad4479, the baseline since stage v447 and unchanged since (every gate since reports no S2).
  - MetaConfig 130106 / 470334731. MetaHarness 137394 / 3999203366.
  - Workspace 2,012 parts.
  - Live v620, private (only Aiden and collaborators). Robux spent in the last 28 days: 0 (Creator Hub read, 2026-11-18).

## Decisions

**D1. MIGRATIONS[3] fills a fixed list of four slots, only where nil. defaultProfile and normalize do not change.**
- defaultProfile (StatsService :170-200) builds Equipped from Meta.Slots. That list holds Outfit, KillFx, Aura and WinFx once `KIT_ART_ENABLED = true` (MetaConfig :176-181). So a fresh v4 record already has all four, and no field is added to defaultProfile.
- The list is a literal in StatsService, not Meta.Slots. A migration step records what that version added, and it must not change meaning if a switch or a config row moves later.
- **Honest note:** on a Release 2 server, normalize already fills the four with "" and stamps 4. That was why v3 was safe (Slice 10 decision 1). MIGRATIONS[3] adds three things:
  - the v4 shape holds whatever Meta.Slots says;
  - schema-guard S3 gets its migration keyed 3;
  - the only-if-nil rule makes the trip through a Release 1 server lossless.
- Because normalize hides it on a Release 2 server, C154 reads the step on its own through a new Studio-only hook, `_Test.MigrateOnly`.

**D2. `_Test.MigrateOnly` goes in Part L, never in Part T.** Any byte change to StatsService while it is still at version 3 trips S2 (critical). The hash is the sha256 of the whole file (schema-guard.mjs :71).

**D3. The switch-off readings run before K3b, in a live-parity boot.** The boot sets `KIT_ART_ENABLED = false` and `WARDROBE_ENABLED = false` with Polish on, which is exactly what live v620 reads.
- After K3b, no v3 code is left in the place. A Polish-off or KitArt-off boot would then put the Kits and the bundle on sale with no models (K3 D1).
- A Polish-off boot before K3b is not publish-safe either, because Polish is on for live servers since Gate C.
- So R2-S10-C114OFF ("at the Release 2 preflight's Polish-off boot") moves to step K3b-0, and C154Old runs in the same boot.

**D4. Theme drops `local IS_STUDIO = game:GetService("RunService"):IsStudio()`.**
- After the two lines turn true, nothing in Theme reads it. If it stays, Selene's unused_variable lint reports it (L2 LOW).
- world/48's E2 today counts that line once even with EXPECT_RELEASE2 on, so its expectation follows (L6).

**D5. Prepare and review before the apply; confirm after.** Aiden publishes on sight. The session must never hold unreviewed live-path code. This is the R2 pricing pattern: prepared offline, reviewed, applied byte-exact.

**D6. Restart servers right after the published-versions read, before schema-snapshot.** The restart bounds the mixed-version window: v4 records stamped back to 3, and Starter receipts paying 100. schema-snapshot is offline and can wait.

**D7. Comments are refreshed only in the five live files K3b already changes.** Six other live files still say "until K3b" or "until Release 2" in comments: ClientMain, Main, CosmeticService, KitAssets, Net and MetaUI. File them as R2-K3B-COMMENTS (LOW), fixed at each file's next edit. Every extra file in the release change is one more byte-exact write.

## Feature Design

### 1. The v4 step

**1a. Code (StatsService, `ServerScriptService.Server.Services.StatsService`)**

Replace `local SCHEMA_VERSION = 3` with:
```lua
local SCHEMA_VERSION = 4
-- MIGRATIONS[3]'s slots (save format v4, Release 2, Aiden's ask 53). A fixed list, not Meta.Slots: a step records
-- what its version added, whatever a switch says later.
local V4_EQUIPPED_SLOTS = { "Outfit", "KillFx", "Aura", "WinFx" }
```
Add after the `[2]` entry of MIGRATIONS:
```lua
	-- v3 -> v4: the four wardrobe slots, "" where absent. Only where nil: a v4 record that a Release 1 (v3) server
	-- saved back still carries them (its normalize reads Meta.Slots only) and keeps what they hold.
	[3] = function(data)
		local equipped = data.Equipped
		if type(equipped) ~= "table" then
			equipped = {}
			data.Equipped = equipped
		end
		for _, slot in V4_EQUIPPED_SLOTS do
			if equipped[slot] == nil then
				equipped[slot] = ""
			end
		end
		data.SchemaVersion = 4
		return data
	end,
```
Add in `StatsService._Test`, after `Migrate`:
```lua
	-- The migration steps alone, without normalize (C154): what MIGRATIONS does whatever Meta.Slots holds.
	MigrateOnly = function(record: Profile): Profile
		assertStudio()
		return migrate(deepCopy(record))
	end,
```
Header comment changes:
- :5 → `Owns the saved player profile (SCHEMA_VERSION 4): lifetime Wins/Kills on the`
- :25 → `Saved record (SCHEMA_VERSION 4):`
- :29-30 → the Equipped list gains `Outfit, KillFx, Aura, WinFx` after `Eyes`.
- After the MIGRATIONS[2] sentence (:35-37), add: `MIGRATIONS[3] (Release 2, Aiden's ask 53) adds Equipped.Outfit/KillFx/Aura/WinFx = "" where absent and never overwrites one: a Release 1 (v3) server that loads a v4 record runs no step, keeps those four (its Meta.Slots lacks them) and stamps 3, and the next v4 load keeps what they hold.`

**Hard rule for the reviewer.** No comment above `local SCHEMA_VERSION = 4` may contain `SCHEMA_VERSION` followed by `=` and a digit. schema-guard reads the first `/SCHEMA_VERSION\s*=\s*(\d+)/` in the raw text, comments included (schema-guard.mjs :72). A stray "was SCHEMA_VERSION = 3" would be read as version 3 and fire S2. Keep the form "(SCHEMA_VERSION 4)", as today.

Unchanged: defaultProfile, normalize, migrate, the MIGRATIONS entries [0]-[2] (byte-identical), FIELDS (`Equipped.*` already allows Set on any slot), PeekLook and lookOf (they read LookSlots only).

**1b. The four cases, along the real code paths (mirror line numbers today)**

Facts the cases use:
- **F1.** Every path runs `normalize(migrate(stored))` on the stored record, then replays queued ops: load (tryLoad → loadTransform :587-595), save (saveTransform :597-608), receipt (receiptTransform :627-636) and leave or shutdown (save "release"). A save is an op replay, never a whole-profile overwrite (header :9-19).
- **F2.** migrate (:236-247) only climbs (`while version < SCHEMA_VERSION`). A record above the server's version runs no step and raises no error.
- **F3.** normalize (:275-352) does the following:
  - stamps `SchemaVersion = SCHEMA_VERSION` (:298);
  - keeps every well-formed owned id in Owned.Classes, Owned.Cosmetics and IndexSeen, whether or not its row exists (idSet :261-267; C21's "retired" case proves it);
  - only clamps HubGold and Gems at 0;
  - keeps Receipts (:347), the IndexClaimed, Upgrades and FastestWin number entries, unknown Pity keys and unknown top-level keys;
  - in Equipped, writes only Class and the Meta.Slots keys (:313-327). It resets a slot to "" when the row is missing, in another slot, or neither owned nor Free. Other Equipped keys are left alone.
- **F4.** Meta.Slots holds Outfit, KillFx, Aura and WinFx only while Theme.KitArt is on (MetaConfig :176-181). That is off on v620 live servers and on everywhere after K3b.
- **F5.** These rows exist only with Theme.KitArt on: the 16 Slice 10 hats and capes (SLICE10_WEAR, :2122-2157) and the Slice 11 effect rows, including 5 new drop trails (:2165-2197). These are base rows, always present: Head_ChampionHat (:1623), Cape_Champion (:1965), the 8 Kit titles and the 8 outfit rows.
- **F6.** Today's StatsService is byte-identical to v620's (hash ac396a5502ad4479 since v447).

**(a) A v3 profile loaded by a v4 server.**
- loadTransform runs migrate: 3 < 4, so MIGRATIONS[3] sets the four keys to "" where nil and stamps 4.
- normalize (Meta.Slots now 14 keys) keeps the four at "", keeps every other Equipped value (each Release 1 row exists in v4) and stamps 4.
- The lock is claimed and the record is written back in the same UpdateAsync.
- Live records never had these keys, because no live server had the slots. Each live record gains exactly four "" fields and the new stamp.
- Studio records (VoxelWarsStats_Studio_v1) already hold the four at v3: normalize has filled them since 8a. MIGRATIONS[3] keeps whatever they hold; Aiden's Studio profile is this case.
- Nothing is reset.

**(b) A v4 profile loaded and saved back by a still-running v620 server in the publish window.**
- migrate: 4 < 3 is false, so no step runs.
- normalize (Meta.Slots 10 keys):
  - **Stamps 3** at load and at every autosave or leave.
  - **Keeps** Outfit, KillFx, Aura and WinFx exactly as they are (outside its Meta.Slots).
  - **Keeps** Class (class rows are base rows).
  - **Keeps** a worn Head, Cape, Title or DropTrail whose row exists on v620 and is owned: Champion Hat, Champion Cape, Kit titles, Release 1 items.
  - **Resets to ""** a worn Head, Cape or DropTrail whose row exists only with KitArt (F5).
  - **Drops nothing.** Owned sets, Gems, HubGold, Xp, Receipts, IndexClaimed (the new pages' entries included) and IndexSeen are all kept.
- On that server the player sees:
  - no outfit or effect;
  - the Kits and the bundle not on sale;
  - a Starter receipt pays 100.
- A pending Champion Bundle receipt still grants there. `ByProductId[3730470072]` has been in the live rows since K1, and C151 proved a grant with the row off.
- The next v4 load: migrate 3 → 4 runs MIGRATIONS[3]; the four keys are present, so they are kept and the record is stamped 4. normalize keeps them (they are owned). A hat or trail that was reset stays "" until the player wears it again.
- A Release 1 player moved over by the restart: their new server waits out the old lock (LockWaitSeconds), then steals it. A late "release" save from the old server is an op replay stamped 3, and the next v4 save migrates it again. Nothing is lost.

**(c) A rollback to v620 after Release 2.** Every player who loads while v620 is live goes through (b):
- the same items kept, the same stamp 3, the same resets;
- outfits and effects dormant;
- the Champion Hat and Cape stay equipped but draw nothing (8a made wearables kit-only, and KitArt is off);
- Kit classes stay owned and usable.

When Release 2 returns, MIGRATIONS[3] runs on each record stamped 3 and keeps everything. Nothing is lost beyond the resets made while v620 ran.

**(d) A fresh player.**
- On a v4 server, loadTransform(nil) builds defaultProfile: stamp 4, Class, and every Meta.Slots key "" (the four included). No step runs. normalize runs and the record is written.
- A fresh player whose first server is a v620 server in the window gets a v3 default and becomes case (a) at their next v4 load.

**Plainly:**
- No case loses a purchase, currency or ownership.
- (a) and (d) reset nothing.
- (b) and (c) can reset a worn new hat, cape or trail to "". It stays owned and can be worn again on Release 2. Outfits and effects are kept but not shown on v620.

**No v3-side guard is possible.** Old servers run old code: v620 knows nothing of v4 and stamps 3 without complaint (F2). The guard is procedural:
- Restart servers for updates right after the publish is verified. That closes every v620 server, so (b) lasts minutes.
- A rollback (c) is a deliberate decision, made with the reset stated.

Today's exposure is small: the game is private and has had 0 Robux spent, so (b) most likely involves no player at all.

## Script Modifications (deliverable 2: the one K3b change)

**How it is built and applied.**
- Every file is prepared offline as a whole new Source from the mirror at the pre-K3b commit, then reviewed as ONE diff (Part T and Part L together).
- Each file is applied byte-exact and read back (bytes and djb2 equal the reviewed file) before the next one.
- Locate edits by string, never by line number. Line numbers below are mirror lines. Edit-mode require caches, so check edits by `.Source` text.

**Part T: Studio-only test code (applied first, step K3b-0)**

Every T edit passes on v3 and on v4.

**MetaHarness (`ServerStorage.VoxelTest.MetaHarness`)**
- C40: find `migrated.SchemaVersion ~= 3` → `migrated.SchemaVersion ~= StatsService.SCHEMA_VERSION`.
- New CHECKS.C154, the handler `c154Old`, the fixtures and the helpers `diffPaths` and `v3BackOf` ("Gates and checks").
  - C154 writes `SchemaMarks` (0-5) on ServerStorage.VoxelTest.
  - c154Old writes `C154Old` (boolean) there.
- CHECK_IDS gains "C154" only when `StatsService.SCHEMA_VERSION >= 4`, the same way the Polish block adds C58-C62. So a run of every check on v3 does not list it as failing.
- Read `_Test` through an `any` local and check `type(T.MigrateOnly) == "function"`, so T type-checks on v3, where the hook does not exist yet.
- C154 never writes a DataStore: every call is a pure `_Test` transform on a deep copy.

**WearHarnessMarks (`ServerStorage.VoxelTest.WearHarnessMarks`)**
- Find `local OUTFIT_SCHEMA = 3 -- decision 1 (recommended v3): Release 2 keeps SCHEMA_VERSION 3` → `local OUTFIT_SCHEMA = 3 -- the fixtures' stamp: Release 1 (v3) records; they load at StatsService.SCHEMA_VERSION`.
- Find `if out.SchemaVersion ~= OUTFIT_SCHEMA then` → `if out.SchemaVersion ~= stats.SCHEMA_VERSION then`.
- Header: find `SchemaVersion 3. Control: a Head id in Outfit` → `the server's SCHEMA_VERSION. Control: a Head id in Outfit`.

**KitArtHarness (`ServerStorage.VoxelTest.KitArtHarness`)**
- Find `local OUTFIT_SCHEMA = 3 -- decision 1: Equipped.Outfit rides on schema v3 (Aiden's schema flag)` → `local OUTFIT_SCHEMA = 3 -- the fixtures' stamp: Release 1 (v3) records (they load at v4 since K3b, ask 53)`.
- In outfitSchema: `owned.SchemaVersion == OUTFIT_SCHEMA` → `owned.SchemaVersion == stats.SCHEMA_VERSION`, and `unowned.SchemaVersion == OUTFIT_SCHEMA` → `unowned.SchemaVersion == stats.SCHEMA_VERSION`.
- Why: in the on state after K3b, the reading must be false because the slot rule ran, not because the stamp moved. Today the version term alone would make it false, and the control would lose its power.

**Part L: the live switch-on (one sitting, this order)**

**L1. StatsService:** the v4 step (section 1a): the constant, V4_EQUIPPED_SLOTS, MIGRATIONS[3], `_Test.MigrateOnly`, the header lines.

**L2. ClassKitService (comment only):** find `player while the rows ship with GemEnabled false; a live server never reads it.` → `player even where a row is off (C150's switch; every Kit row is on sale since K3b); a live server never reads it.`

**L3. StoreService (comment only):**
- Find `(K3a) the player attribute` → `(K3a; since K3b the Bundle row is on sale by itself) the player attribute`.
- Find `(Meta.Workshop, Theme.KitArt on only)` → `(Meta.Workshop; Theme.KitArt, on for live servers since K3b)`.

**L4. Theme:**
- Value lines:
  - `local KIT_ART_ENABLED = IS_STUDIO` → `local KIT_ART_ENABLED = true`;
  - `local WARDROBE_ENABLED = IS_STUDIO` → `local WARDROBE_ENABLED = true`;
  - delete `local IS_STUDIO = game:GetService("RunService"):IsStudio()` (D4).
- Comment :15-16 becomes: "Gate C (Aiden, 2026-11-10): on for live servers, as in Studio. Since K3b (Release 2) they stay true: off, Theme.KitArt and Theme.Wardrobe go off while MetaConfig keeps the Kits and the Champion Bundle on sale, so a buyer would get items with no model. To undo Release 2, restore the previous Published version in Version History."
- Comment :21-23 says KitArt is "on for live servers since K3b (the Release 2 publish), as Gate C did the three above", and ends "Saves are not affected (StatsService v4 keeps the Equipped slots either way)".
- Comment :26-27 says the Wardrobe is "on for live servers since K3b, with KIT_ART_ENABLED".
- Untouched: VOXEL3D_ENABLED, CUTSCENE_ENABLED and POLISH_ENABLED stay `true`.

**L5. MetaConfig: the 9 values and their comments**
- Value lines:
  - `GemEnabled = false,` → `GemEnabled = true,` in each of the 8 `ClassKit_<Class> = {` blocks (Brawler, Builder, Miner, Scout, Knight, Forager, Medic, Tank). The count goes 8 → 0 for false and 0 → 8 for true.
  - In the `Bundle_Champion = {` block only: `Enabled = false,` → `Enabled = true,`.
- Comments:
  - header :14-16 ("Both ship disabled until build step K3b" → "Both are on sale since build step K3b (Release 2 …)") and :20;
  - SLOTS :174-175: v4 replaces "v3 recommended": "Equipped.<slot> comes from normalize and, in saves, StatsService MIGRATIONS[3] (v4, ask 53)";
  - Kits :891-894;
  - Bundle :1026-1028 (keep "its real id stays, so a pending receipt always finds this row (ByProductId)");
  - the "Studio until K3b" mentions at :1977, :2119-2120, :2160-2161, :2248 and :2403-2405 become "on for live servers since K3b".
  - After L5, `until K3b` occurs 0 times in MetaConfig.
- **Untouched:**
  - every `GemPrice = 220`;
  - every Kit's `Enabled = false` and the absence of a Kit ProductId;
  - the Bundle row's `Gems = 250`, Desc, `ProductId = 3730470072` and `PreviewRobux = 199`;
  - the Starter row (`Gems = 100`, its Desc), because R2_PRICING overrides it under Theme.KitArt;
  - the R2_PRICING block.

**L6. Repo tools (not in the place; committed with the L mirror)**
- world/48_kit_verify.luau:
  - `local FINAL = false` → `true`;
  - `local EXPECT_RELEASE2 = false` → `true`;
  - in E2's switchCounts, `counts.isStudio == 1` → `counts.isStudio == (if EXPECT_RELEASE2 then 0 else 1)`.
- world/47v_wardrobe_verify.luau: `local EXPECT_RELEASE2 = false` → `true`.
- These follow world/README.md :97 ("At the Release 2 preflight set FINAL = true and EXPECT_RELEASE2 = true") and D4. They change only after L, because with them true a pre-K3b run fails. `make_filing.py --check` still passes, since only hand-written lines change.

**Why this order is publish-safe mid-apply.** Every state between writes is safe to ship:
- **After L1:** v4 with Release 2 still off. This is data-safe: on KitArt-off servers MIGRATIONS[3] adds "" keys that normalize ignores.
- **After L4:** the Release 2 surfaces are on and nothing new is on sale. The Starter's 120 Gems with Desc 120 while Creator Hub still says 100 understates the grant, which is harmless.
- **L5 comes last.** Only L5 puts the rows on, and only after Theme. The one unsafe state (rows on, art off) cannot exist in this order.
- The preflight's all-or-none set stops every other not-the-release state from being called ready.

**"Same apply" means:**
- L1-L5 are written in one sitting, with no play session, no save request, no mirror dump and no pause between them. Read-backs are fine.
- DevPlayLock "k3b-apply <os.time()>" is claimed before L1 and cleared after L5's read-back, so no side session starts play on a half state.
- No metaGrant snapshot may be kept across the apply.
- On a Team Create drop: write nothing, re-list the studio_id, re-check every hash in T and L, and resume at the first file that differs.

**Not changed:** ReceiptService, ClassKits, MetaUI, Wardrobe, KitProbe, KitHarness, CrateService, PolicyGate, Net, Main and every other script. There is still exactly one ProcessReceipt and nothing on PromptProductPurchaseFinished.

**Expected post-K3b mirror diff against the pre-K3b commit:** 8 files. T: MetaHarness, WearHarnessMarks, KitArtHarness. L: StatsService, ClassKitService, StoreService, Theme, MetaConfig. 155 scripts.

## Gates and checks (deliverable 3)

### schema-guard (how the bump passes legitimately)
- **Baseline:** `releases/.schema-snapshot.json` = { version 3, hash ac396a5502ad4479, stageVersion 447 }.
- **After L1:**
  - version 4 is read and the hash is new;
  - **S2** fires only when the version is unchanged (`prev.version === version`), so it stays quiet;
  - **S3** (4 > 3) needs a migration keyed 3. `hasMigrationFrom` strips comments, finds the `MIGRATIONS ... = {` table and matches its `[3] = function` entry, so S3 stays quiet;
  - S0 and S1 pass;
  - expected: 0 findings, stats `{ version: 4, previous.version: 3 }`.
- **The only ways it fails:**
  - a comment `SCHEMA_VERSION = <n>` above the constant (S2, critical);
  - MIGRATIONS[3] present only inside a comment (S3, critical).
- No force flag exists. Fix the text.
- **Between K3b and the snapshot,** a further StatsService edit stays invisible to S2 (4 > 3). The reviewer is the guard there.
- **After the v4 snapshot,** any byte change to StatsService, a comment included, trips S2 until there is a v5 or F8's split.
- **After verified publish, the snapshot:**
  - Command: `node T-Interactive/pipeline/foreman.mjs schema-snapshot T-Interactive/games/voxelwars --stage-version <the Published version> --staged-commit <the preflight mirror commit>`.
  - It requires: a committed, clean mirror and StatsService; a staged commit that is an ancestor of HEAD with the same StatsService blob; no blocking finding and no schema-guard finding.
  - Expected: `SCHEMA SNAPSHOT WRITTEN — v4 <hash> (stage v<n>, commit …, staged commit …), replacing v3 ac396a5502ad4479`. Commit `releases/.schema-snapshot.json` afterwards.
- **The rest of the gate:**
  - remote-audit 0 findings (no remote changed);
  - E and C rules unchanged;
  - Selene clean (D4);
  - StyLua formatted.

### C154 (new; MetaHarness; SchemaMarks 5; Check_C154)

**Fixtures**, each built at run time in the normal form for its build:
- Pity is taken from META.Crates.Order with all values 0.
- Season.Id is StatsService.CurrentSeason().
- There is no Lock.
- So normalize changes nothing but what a mark names.

| Fixture | Contents |
|---|---|
| **R4** (a Release 2 save) | SchemaVersion 4 and the Release 1 fields below. Owned.Classes { Brawler, Knight }; Owned.Cosmetics { Outfit_Knight_SquiresGambeson, Title_Squire, ClassKit_Knight, Head_ChampionHat, Cape_Champion, Bundle_Champion, Head_AcornCap, Trail_Petals, KillFx_Confetti, Aura_Fireflies, WinFx_Confetti }; Equipped { Class Knight, Head Head_AcornCap, Title Title_Squire, DropTrail Trail_Petals, Cape Cape_Champion, Outfit Outfit_Knight_SquiresGambeson, KillFx KillFx_Confetti, Aura Aura_Fireflies, WinFx WinFx_Confetti; the other slots "" }; Gems 123; HubGold 4567; Xp 2000; Receipts { ["C154-R0"] = 1794700000 }; IndexClaimed { Head = 1 }; IndexSeen { Brawler, Knight, Head_AcornCap } |
| **R3v = v3BackOf(R4)** (what a Release 1 server saves from R4) | a copy of R4 with SchemaVersion 3, `Equipped.Head = ""` and `Equipped.DropTrail = ""` (their rows are KitArt-only, F5). Everything else, the four keys included, unchanged |
| **R3** (a Release 1 save as live servers hold it) | R3v without the four Equipped keys |

**`diffPaths(a, b)`** lists every leaf path that differs (added, removed or changed). **The stand-in `overwriteStep`** is harness-local: it sets the four slots to "" unconditionally and stamps 4.

| Mark | Proves (K3b build, SCHEMA_VERSION 4) | Control that must fail first |
|---|---|---|
| Step | `_Test.MigrateOnly` (migrate without normalize). R3 → exactly 5 paths differ: SchemaVersion 3→4 and Equipped.Outfit, KillFx, Aura and WinFx nil→"". R3v → exactly 1 path differs (SchemaVersion), so the values are kept. A v3 record whose Equipped is not a table → Equipped gets the four "" and the stamp 4. R4 → 0 paths (no step runs) | overwriteStep on R3v must be flagged: its 4 slot paths differ from the real step's output |
| Fresh | `_Test.Load(nil, now)` → "ok", SchemaVersion 4. Equipped's keys are exactly { Class } plus Meta.Slots, every slot "". Meta.Slots contains the four | the comparator on a copy with Equipped.WinFx removed must report it |
| Paths | On R3: Load → diff = Step's 5 paths + Lock.JobId and Lock.At. Merge with { Add Gems 1 } → the 5 + Gems. Receipt("C154-R1", { Add Gems 10, Own Cosmetics Cape_Red }) → "granted", the 5 + Gems + Owned.Cosmetics.Cape_Red + Receipts.C154-R1. Replaying C154-R1 → "already" | Receipt("C154-R2") over the granted record must show a second +10 Gems |
| Keep | `_Test.Migrate(R4)` → 0 paths (owned outfit, kill effect, aura, win effect, KitArt-only hat and trail, Champion Cape, Kit title all kept) | R4 with Outfit set to Outfit_Brawler_ScrappersGi (not owned) → Migrate must report Equipped.Outfit, reset by the slot rule |
| Back | `_Test.Migrate(R3v)` against R4 → exactly 2 paths (Equipped.Head and Equipped.DropTrail, the documented Release 1 resets). Stamp 4; the four values, every Owned id, currency, receipt and Index entry equal R4's. The evidence cites C154Old for "R3v is the real Release 1 output" | overwriteStep on R3v, then Migrate: must be flagged (the four "" against R4) |

**Evidence line:** "SchemaMarks 5 of 5; controls=5/5 failed as expected; Step=pass | Fresh=pass | Paths=pass | Keep=pass | Back=pass".

**C154Old** (a one-time reading on the v3 build, run only in step K3b-0's live-parity boot):
- It refuses unless `StatsService.SCHEMA_VERSION == 3` and `Theme.KitArt.Enabled == false`.
- It checks `_Test.Migrate(R4)` against R3v: 0 paths must differ. That means stamp 3, the four keys as written, Head and DropTrail "", and Owned.Cosmetics.Head_AcornCap and Trail_Petals still true.
- **Control:** a stand-in rule that keeps Head must be flagged.
- It writes `C154Old` true.
- C154Old plus C154 Back together close the round trip: v4 → Release 1 server → v4 loses nothing but the two resets.

### Reruns after K3b and their expectations

| Check | Harness | K3b expectation |
|---|---|---|
| C154 | MetaHarness | SchemaMarks 5 of 5. Run first; any fail stops the chain |
| metaPing | MetaHarness | ok, profileLoaded, schema 4 |
| C21 | MetaHarness | "migrate cases failed=[] of 5" (v0 and v1 records now climb to 4) |
| C40 | MetaHarness | pass, "schema=4 … indexAll=81 failed=[]" |
| C31, C46, C47 | MetaHarness | C46 "ledger granted/already/granted live +120 race +240 … failed=[]". C31 and C47 pass as before |
| C52 | MetaHarness | noCell [], missing [] on atlas rbxassetid://74498086087950 |
| C152 | WearHarness | WearMarks 10 of 10; Schema `none="" v4, owned="Outfit_…" v4, unowned="" v4`; the control "a Head id in Outfit loads """ |
| c114Kit | KitArtHarness | on state, so pass false by design. Its four readings read the on way: Outfit in Meta.Slots, SLICE10_WEAR rows present, Atlas not V5. Schema: version 4, owned kept, unowned "" (untouched false because the slot rule ran). The off readings ran in K3b-0 |
| C150 (Part 1, real input) | KitHarness, KitProbe | KitMarks 8 of 8; C150ShelfShipped and C150ShelfSale both mode "on" (kitsGemOnSale 8, bundleOnSale true); all 8 ClassKitButtons visible with no switch. Live: with the switch off "none" and 1 prompt to 3730470072; prompts 2 of 2. Rows: one sale state, all on. GemPath on the stand-in row. Prices: "220 Gems", Gems 780 after the Builder buy, "120 more Gems needed", "bought ClassKit_Knight for 220 Gems" |
| K3a rehearsal list, on the real rows, no switch | probes | C53 panels half (plus its match halves), C57, C94, C97, C100, C101, C125 Cards, C130, C133: all pass |
| C130 | KitArtHarness | KitArtMarks 8 of 8 with no switch |
| C133 | WardrobeHarness | 13/13. Read C133Parity's Outfit (R2-S10-PARITYOUTFIT) |
| C134 | FxHarness | FxMarks 12 of 12 |
| C135 | LootHarness | LootMarks 12 of 12; Unsourced() = {} |
| C153 | FeelHarness | 7/7 at 40 fps or more (R2-FEEL-AUDIOPROBE) |
| C125 | GearHarness (computer-player) | GearMarks 9 of 9 |
| Tests 1-8 | roblox-playtester | 8 PASS. Manifest deltas: 155 scripts; rows on and both Theme lines true in Edit; schema 4; 2,012 parts; 0 TextBox; no new remote. Test 7: the room open and an 8-participant match, 150 MB or less. Test 8: the server boots clean |
| Release 2 walkthrough | computer-player | Level completed: yes (PLAY-TEST WALKTHROUGH Part B) |
| C151 | KitHarness | not required. An optional real-row Studio purchase with no switch is allowed |

## Preflight text assertions (deliverable 4: all or none)

**How they run.**
- On the committed mirror after L, as the K3 spec's guard, and again at the read-only preflight.
- JavaScript-style regexes in multiline mode over the raw file text.
- Line-anchored, so a comment line can never count. Blocks run from the `^\t+<Key> = \{$` line to its first `^\t+\},$` line.

| # | File | Assertion | Expected |
|---|---|---|---|
| P1 | MetaConfig | `^\t+GemEnabled = true,$` | 8 |
| P2 | MetaConfig | `^\t+GemEnabled = false,$` | 0 |
| P3 | MetaConfig | `^\t+GemPrice = 220,$` | 8 |
| P4 | MetaConfig, each `ClassKit_<Class>` block (8) | `^\t+Enabled = false,$` 1; `^\t+Enabled = true,$` 0; `ProductId` 0; `^\t+GemEnabled = true,$` 1; `^\t+GemPrice = 220,$` 1 | each, in all 8 blocks |
| P5 | MetaConfig, `Bundle_Champion` block | `^\t+Enabled = true,$` 1; `^\t+Enabled = false,$` 0; `^\t+ProductId = 3730470072,$` 1; `^\t+Gems = 250,$` 1; `^\t+Desc = "250 Gems, the Champion Hat and the Champion Cape\. One per account\.",$` 1 | as listed |
| P6 | MetaConfig, R2_PRICING | `^\tstarter\.Gems = 120$` 1 and `^\tstarter\.Desc = "120 Gems, a cape and a title\. One per account\."$` 1, both inside the `if Theme.KitArt.Enabled then` that follows `-- R2_PRICING`. The Starter block keeps `^\t+Gems = 100,$` 1 and `^\t+ProductId = 3727584925,$` 1 | as listed |
| P7 | Theme | `^local KIT_ART_ENABLED = true$` 1; `^local WARDROBE_ENABLED = true$` 1; `IS_STUDIO` 0; `^local (VOXEL3D\|CUTSCENE\|POLISH)_ENABLED = true$` 3 | as listed |
| P8 | StatsService | the first `SCHEMA_VERSION\s*=\s*(\d+)` (the gate's own reading) = 4; `^local SCHEMA_VERSION = 4$` 1 | as listed |
| P9 | StatsService, comments stripped as the gate strips them | one `[3] = function` entry in the MIGRATIONS table, whose body holds `data.SchemaVersion = 4` and `if equipped[slot] == nil then`; `^local V4_EQUIPPED_SLOTS = \{ "Outfit", "KillFx", "Aura", "WinFx" \}$` 1; `MigrateOnly = function` 1, followed by `assertStudio()` | as listed |
| P10 | reports/last-gate.json | blocking 0, findings [] | as listed |
| P11 | world/48 and world/47v (Edit chunks) | 48 pass true with FINAL and EXPECT_RELEASE2 true; 47v pass true with EXPECT_RELEASE2 true | as listed |

**Read before K3b (any earlier publish read), the opposite set:**
- P1/P2 reversed (false 8, true 0);
- P5 with `Enabled = false`;
- P7 with both lines `= IS_STUDIO` and the IS_STUDIO line once;
- P8 = 3 and no `[3] =` entry.
- P3, P6 and the rest of P5 hold in both sets.

**Any other combination: STOP.** That means no "ready" line and no board "ready" line. A mixed state found in the session goes to the Game Master as CRITICAL: the session is not publish-safe.

The standard read-only items also run:
- 155 of 155 scripts equal the preflight mirror commit by hash;
- no AgentHelpers, TestCall or WardrobeClone;
- DevPlayLock nil, and no Dev* or Check_* attributes in Edit;
- 0 TextBox;
- Map 2,012 parts.

## Build Order: the release chain (deliverable 5)

**Publish-on-sight rule.** Aiden may press Alt+P whenever something looks ready. From step 1 on, every saved state is the release candidate.

**0. Before K3b.** Every step here is publish-safe: Studio-only code, or what live already reads.
- 0.1 **Ask 63, the Slice 11 F review, comes first.**
  - Aiden's verdicts and the three Mythic calls are answered.
  - Every Redo it returns is applied, reviewed, checked (C134 12/12 and the checks its files touch: C133, C152, C153, Test 7 scene 1) and saved.
  - R2-S11-WINFRAME is judged there.
  - Script Analysis on the 17 Slice 11 scripts is done.
  - Why first: a Redo after K3b would be a live-path change inside the release candidate and would restart the chain from step 2.
- 0.2 **Champion product icon:** uploaded (ask 58) and read back through the developer-products API. IconImageAssetId must not be 88963008124478 and must equal the uploaded image.
- 0.3 **Offline prep and review:** luau-scripter prepares T and L. luau-reviewer reviews the whole diff, using the focus list below. PASS comes before any apply.
- 0.4 **Apply T** (Edit) and read it back. Mirror and mirror-gate: 0 findings, schema still v3. Commit.
- 0.5 **Live-parity session** (PLAY-TEST WALKTHROUGH Part A; ask below): c114Kit's switch-off readings (closes R2-S10-C114OFF), C154Old, and optionally R2-OLDLOCKER-CLICK. Theme is restored byte-identical.

**1. K3b apply:** L1-L5 in order, each read back, under DevPlayLock. Then ask Aiden to save, worded as "not a publish; not ready" (ask below).

**2. Mirror and mirror-gate.**
- Expect 0 findings, with schema-guard at version 4 and previous 3.
- `git diff` against 0.4's commit must show exactly the L lines.
- Run P1-P10.
- Commit, with L6.

**3. Review confirm:** luau-reviewer confirms that the applied mirror equals the reviewed files byte for byte, and judges the gate output.

**4. The reruns**, in the order of the table, with C154 first.

**5. roblox-playtester Tests 1-8.**

**6. The Release 2 computer-player walkthrough** (Part B): Level completed: yes. Phone stills come from Studio device emulation (R2-2a), or from Aiden's phone right after the publish.

**7. The board.** It shows:
- the pricing pass's section 5 content;
- "save format v4: nothing owned or paid is lost";
- the restart line and the rollback line.

No "passed" or "ready" wording appears before step 9.

**8. The one-chunk clean-up.**

**9. The read-only preflight:** P1-P11 plus the standard items. Only now does the board say "ready for Alt+P".

**10. Aiden presses Alt+P** (live_publish).

**11. Confirm what shipped:** read published-versions, then compare .rbxl PROP chunk sizes with Studio. This proves the Published version is the preflight build.

**12. Restart servers for updates** (Creator Hub > VoxelWars > ⋯ > Restart servers for updates; Aiden, or Claude in his Chrome with his OK). This closes every v620 server and ends case (b) and the 100/120 Starter mix (the reviewer's procedure note). It moves ahead of the snapshot: D6.

**13. schema-snapshot v4** (the command above). Commit it.

**14. Starter description edit** (ask 79, "120 Gems, a cape and a title. One per account.") and its read-back. This comes after step 12, so the description never promises more than a running server grants.

**15. R2-PRICING-REVIEW** at 2 and 4 weeks: developer-product sales, read-only.

**If Alt+P comes early** (any time after step 1):
- Read published-versions and chunk sizes to learn which build shipped.
- If it is the full L state: restart servers at once. Steps 4-9 still run on the same code, and their results cover live (as with v561).
- If a mid-apply state shipped (L1 to L4 only, which is safe by the order): finish the apply and ask for a second Alt+P after the chain.
- Snapshot whatever v4 build is the Published one.
- Never run a Theme or Polish switch-off boot after step 1.

**Reviewer focus list (step 0.3):**
1. MIGRATIONS[3] fills only where nil, from the fixed list, stamps 4, and guards a non-table Equipped. MIGRATIONS[0]-[2], migrate, normalize and defaultProfile are byte-identical.
2. The constant is 4, and no comment above it has the form `SCHEMA_VERSION = <n>`.
3. MigrateOnly asserts Studio and works on a deep copy.
4. The nine values are exactly as specified. There is no Kit Enabled flag and no Kit ProductId. The Bundle row's Gems, Desc and id are unchanged. GemPrice is 220 on all 8.
5. Theme: the two lines are true, IS_STUDIO is gone and nothing else read it; the round switches are unchanged.
6. ClassKitService and StoreService change in comments only.
7. The T edits are version-agnostic, C154's controls are real, and c154Old is guarded.
8. Kid safety is unchanged: one ProcessReceipt, nothing on PromptProductPurchaseFinished, PolicyGate untouched, no new remote, no TextBox.
9. The comment refresh is complete in MetaConfig (`until K3b` 0).

## K3b preconditions status (deliverable 6)

| K3 spec precondition | Status | Evidence | Left |
|---|---|---|---|
| R2-S10 filed and saved | MET | D5 2026-11-13: all 38 wear templates final; C152 10/10 on the final art (E1); ask 57 "Everything looks good" (2026-11-15); atlas-v6 E3; R2-S10-FEEL fix2-final PASS (ask 59); saves 55 and 60 (and 65, 74, 75, 81 since) | the Game Master closes the R2-S10 next_planned entry. Its open LOWs (C81BARE, VMCOMMENT, DEBUGHEADER, PARITYOUTFIT, C127CAPES, C150WORDING, BEANIE, RULESDOC) are not blockers. R2-S10-C114OFF moves to 0.5 |
| R2-C52 closed (C52 reports 0 of the 18) | MET, not recorded | C52 PASS: noCell [], missing [], atlas rbxassetid://74498086087950, keys 186 (roblox-playtester-s12-reruns.md :45, 2026-11-18); earlier on v6 (roblox-playtester-s10-e3.md) | the Game Master moves buglist R2-C52 to FIXED |
| R2-K3-ICONFAIL (rides with R2-C52) | MET in code, not closed | keepLocked is at mirror UIKit.luau :379, :477 and :2189, gated KEEP_LOCKED = Theme.KitArt.Enabled, so it goes live with K3b. Re-review accepted (luau-reviewer-s10-a5-ui.md D1). With noCell [] the "no fallback" case is reachable only if atlas v7 itself fails to load | closes with K3b's C150 run (RoomHead and RoomCape locked, Icon.Lock visible on the real rows), as the reviewer's :163 says. A runtime probe of the failure branch stays unproven: LOW, not a blocker |
| The product icon is set | APPROVED, NOT SET | ask 58 resolved 2026-11-18, "OK, upload it" (file sha1 856c5bb5516a40d059ac9c46139f5d83fe1cefe0); at K3a, IconImageAssetId read 88963008124478 | step 0.2: upload and read back |
| Every other Release 2 slice complete, reviewed, saved | NOT YET | 8a, 2a, K1, K2, A5 and K3a are saved (asks 46, 49, 51, 52). Slice 10 and FEEL are done. Slice 12 is complete (C135 12/12, C134 12/12 recheck; saved, ask 75). R2 pricing passed its check run 2 and is saved (ask 81). Slice 11: code reviewed, sessions 1-2 PASS (C134, C153, C133, C152, Test 7), saved (ask 65) | Slice 11: ask 63 (F review) and any Redo; R2-S11-WINFRAME; Script Analysis on the 17. Ask 62's entry has no resolved line although its sessions ran on 2026-11-16 (roblox-playtester-s11-c134.md, -s11-front.md): record it |
| The K3a rehearsal is green | MET (historical) | R2-K3-REHEARSAL closed (buglist :237; luau-scripter-k3a-rerun.md: C133, C94, C97, C100, C101, C125 Cards, C130, C53 panels, C57) | re-proven on the real rows in step 4 |
| New: ask 53 (v4) | DECIDED | Aiden, "Move to v4", 2026-11-18 | the step is in L1 |
| New: c114Kit off readings and C154Old on v3 code | OPEN | none yet | step 0.5 |

Also open, though not a K3 precondition:
- **PH-1 (HIGH):** the phone layout bug, live since v451; Release 1 shipped with it. The house quality gate allows no open HIGH, so the Game Master records whether Release 2 waives it.
- **R2-OLDLOCKER-CLICK (LOW):** rides optionally in 0.5.
- **R2-2a phone and Follow stills.**

## Rollback (deliverable 7)

**The line for the live_publish ask:**
> Rollback: in Creator Hub > VoxelWars > Version History, restore v620 (the last Published version before Release 2), then Restart servers for updates. Players keep everything they own or paid for (Gems, Gold, Kits and their classes, the Champion Bundle, receipts). Their save format steps back to 3 at their next save and returns to 4, losing nothing, when Release 2 comes back. Only a worn new hat, cape or trail resets to empty (still owned), and outfits and effects do not show until then. On Team Create the restore also puts the Studio place back to v620 (the Release 2 work stays in Version History), so it is your call.

**After a rollback, the Game Master:**
- reads published-versions;
- keeps the v4 snapshot and never re-snapshots (schema-snapshot refuses a lower version anyway);
- knows that a mirror of the reverted place shows SCHEMA_VERSION 3 with **no** schema-guard finding. No rule covers a version below the baseline (R2-SCHEMA-DOWNGRADE, LOW below), so "gate clean" proves nothing there;
- goes forward again with the same v4 file (same hash, no finding) or with v5.

**Alternative that keeps the Studio place:** a switch-off build. Reverse L4 and L5 (rows off; the Theme lines back to `= IS_STUDIO`, with the IS_STUDIO line restored) and keep L1, so the stamp stays 4. Review it, gate it, publish it, restart servers. Players see the same effects as in (c), but no record is re-stamped. It is slower: an edit, a review and a publish.

## Existing System Interactions
- **ReceiptService:** unchanged.
  - Receipts on v3 records stamp 4 (receiptTransform).
  - A receipt pending across the publish is paid by whichever server processes it, at that server's row: the Starter pays 100 on v620 and 120 on Release 2; the bundle is granted on both.
- **ClassKitService.Reconcile, CosmeticService equips (Set `Equipped.*`), PeekLook:** unchanged and indifferent to the version.
- **MetaHarness metaGrant:** a snapshot is a full replace. A pre-K3b snapshot restored after K3b is a v3 record that migrates at its next load. No snapshot may be kept across the L apply.
- **Studio store `VoxelWarsStats_Studio_v1`:** every check here touches Studio data only. C154 touches no store at all.
- **F8:** schema-guard still fingerprints all of StatsService, and the saved shape still depends on MetaConfig's Meta.Slots, which the guard does not read. C152, C154 and c114Kit are the proof of the shape.

## Data Flow and Config (new rows only)
- No remote is added, changed or exercised differently. Store_PromptProduct, ClassKit_Buy and ProcessReceipt work as built: the Kits are Gems only; the bundle prompts 3730470072 and is granted only in ProcessReceipt with the ledger.
- No Balance or config row is added. V4_EQUIPPED_SLOTS is a frozen schema constant in StatsService, not a tunable.
- Value changes only: `Products.Packs.ClassKit_<Class>.GemEnabled` false → true (8 rows); `Products.Packs.Bundle_Champion.Enabled` false → true; Theme `KIT_ART_ENABLED` and `WARDROBE_ENABLED` → true.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| all | 0 | 0 GuiObjects, 0 scripts (155); only Studio test code grows (MetaHarness) |

Total: 2,012 of 5,000, unchanged.

## PLAY-TEST WALKTHROUGH

**Goals**
- **Part A (step 0.5, before L; Game Master or luau-scripter, frame-free except A7):** on today's v3 code with live's switches, prove two things:
  - a Release 2 save read by a Release 1 server keeps everything owned and the four slots, stamps 3, and resets only a worn KitArt-only hat and trail;
  - c114Kit's switch-off readings.
- **Part B (after L; scripter for B2-B5, computer-player for B6-B7):** prove two things:
  - every kind of record migrates to v4 with nothing lost;
  - the client shows exactly the on-sale state on the real rows.

**Proof** (read with execute_luau, datamodel "Server")
- **Part A:** ServerStorage.VoxelTest attribute `C154Old` = true, within 10 s of A5. Read with `local t = game:GetService("ServerStorage").VoxelTest; return tostring(t:GetAttribute("C154Old"))`. Expect "true".
- **Part B:** `SchemaMarks` 5 and `Check_C154` true within 10 s of B3, and `KitMarks` 8 and `Check_C150` true within 10 s of K3 step 17. Read with `local t = game:GetService("ServerStorage").VoxelTest; return tostring(t:GetAttribute("SchemaMarks")) .. " " .. tostring(t:GetAttribute("Check_C154")) .. " | " .. tostring(t:GetAttribute("KitMarks")) .. " " .. tostring(t:GetAttribute("Check_C150"))`. Expect "5 true | 8 true".
- Who writes them: MetaHarness writes C154Old and SchemaMarks; KitHarness writes KitMarks; BotHarness writes Check_<id>.

**Controls**
- E on a StationPrompt, by user_keyboard_input.
- Q or Backspace closes a panel.
- Left click by user_mouse_input with `instance_path` "LocalPlayer.PlayerGui.…"; A7 takes its card path from ClientUiQuery.
- The mouse wheel over `…ShopPanel.Body.Scroll`.
- Harness call: `local call = game:GetService("ServerStorage").VoxelTest.HarnessCall; return game:GetService("HttpService"):JSONEncode(call:Invoke("<command>", <args or {}>))`.
- No Studio shortcuts.

**Hazards per zone**
- **Workspace.Map (the hub town):** none. Falling respawns you at the terrace; dying here is not expected.
- **The dressing room:** CameraType Scriptable while it is open is expected. Never run a chunk across a room open or close.
- **The kitGemPath match:** leaving and returning is expected. Send no input during the call.

**Preconditions**
- No game in front on Aiden's PC, unless he says "Run it anyway".
- Client RenderStepped > 0 for any real-input step.
- DevPlayLock nil, then claimed ("k3b0-parity <os.time()>" for Part A, "k3b-chain <os.time()>" for Part B) and cleared in Edit after stopping.
- No TestCall, AgentHelpers or WardrobeClone.
- No metaGrant snapshot kept.

**Part A steps (before L)**
1. **A1 (Edit).**
   - Theme Source bytes and djb2 equal the mirror's.
   - MetaHarness has `c154Old`; StatsService reads 40407 / 1721791440.
   - Claim DevPlayLock.
2. **A2 (Edit).** Plain find, exactly once each: `local KIT_ART_ENABLED = IS_STUDIO` → `local KIT_ART_ENABLED = false` and `local WARDROBE_ENABLED = IS_STUDIO` → `local WARDROBE_ENABLED = false`. Read back. This is the Theme live servers already read; a publish now ships the same switched-off build every save since v620 holds.
3. **A3. Start play.**
   - get_studio_state lists Server and Client.
   - ProfileLoaded true within 30 s.
   - The console is clean.
4. **A4.** metaPing: ok, schema 3.
5. **A5.** `c154Old` → `{ ok = true, pass = true, version = 3, kitArt = false, diff = {}, control = { flagged = true } }`. Read the Part A proof.
6. **A6.** `c114Kit` → pass true, with:
   - no Outfit in Meta.Slots;
   - no SLICE10_WEAR row;
   - Atlas not V6;
   - schema untouched true at version 3.
   If a reading turns out to need Polish off, report it and do not turn Polish off.
7. **A7 (optional, frames; computer-player transport).** R2-OLDLOCKER-CLICK: open the Locker by E, then really click `ItemCard_Cape_Red`. Expect player attribute Cos_Cape "Cape_Red", then put the cape back as it was.
8. **A8. Stop play; Edit.**
   - Restore both lines to `= IS_STUDIO`.
   - Theme bytes and djb2 equal the mirror's.
   - Clear DevPlayLock. No strays.

**Part B steps (after L, steps 4-6 of the chain)**
1. **B1. Start play.** As K3 step 1: DevKitSale and DevBundleSale nil, ProfileLoaded, console clean, `Remotes.ClassKit_Buy` is a RemoteEvent.
2. **B2.** metaPing: ok, profileLoaded, schema 4.
3. **B3.** `check { id = "C154" }` → pass true, with the evidence "SchemaMarks 5 of 5; controls=5/5 failed as expected; …". Read the first half of the Part B proof.
4. **B4.** `check` C21, C40, C31, C46, C47, C52 → the values in the reruns table.
5. **B5.** WearHarness C152 and KitArtHarness c114Kit (on state) → the values in the reruns table.
6. **B6. The K3 spec's Part 1 steps 2-18, with the K3b column.**
   - Step 2 reads schema 4.
   - Steps 3 and 8: mode "on".
   - Step 4: all 8 ClassKitButtons visible.
   - Step 16: "prompts=2 of 2".
   - Prices at 220 Gems.
   - Never click ChampionBundleRow.BuyButton.
   - Read the second half of the Part B proof at step 17; kitEnd at step 18.
7. **B7.** C125, by the computer-player (architecture-gear.md; read R2-C125-STEP11 first).
8. **B8. Stop play; Edit.** Clear DevPlayLock. No strays. 155 scripts equal the L mirror.

**Abort if:**
- **Part A:**
  - Theme does not read back equal at A8. That is CRITICAL: fix it before anything else, because the session holds a Theme that is not in the mirror.
  - C154Old's diff is not empty. The Release 1 model is wrong: stop and re-spec before L.
- **Part B:**
  - C154 fails: StatsService is wrong. Stop the chain.
  - Any mode other than "on" in a Shelf reading, or "mixed" anywhere.
  - A Roblox purchase window appears.
  - A `[Stats]` "rejected op" line, or a migrate or normalize error, in the console.
  - Theme or MetaConfig differs from the L files.
  - Any of the K3 spec's abort rules.

**Not an abort:**
- a lagging read (re-read for up to 5 s);
- a ToastWatch miss (R2-K2-TOAST);
- C153 Rows below 40 fps (R2-FEEL-AUDIOPROBE).

## Risk Areas
- **[HIGH if wrong] Rows on with the art off.** A buyer gets items with no model. Mitigations:
  - the L order (rows last);
  - P1-P7 all-or-none;
  - no Theme or Polish switch-off boot after K3b;
  - Theme's new comment;
  - C150 Rows' one-sale-state check.
  - A later option, not taken now: tie isOnSale and isGemOnSale to Theme.KitArt. It would change the K3 oracle.
- **[HIGH if wrong] schema-guard misreads the version.** A comment of the form `SCHEMA_VERSION = <n>` above the constant would be read as version 3 and fire S2 (critical). Mitigations: the review rule and P8.
- **[MEDIUM] The publish window, case (b).** A v4 record can be stamped back to 3, and a worn new hat or trail reset; ownership is never lost. Mitigations: step 12 right after step 11; the game is private with 0 Robux spent.
- **[MEDIUM] The rollback also reverts the Team Create working place.** The Release 2 work then exists only in Version History. Mitigations: it is Aiden's call, the line says so, and the switch-off alternative keeps the place.
- **[MEDIUM] Early Alt+P after step 1.** Mitigations: the L order, P1-P11, no "ready" wording before step 9, and the early-publish procedure in the chain.
- **[MEDIUM] F8.** After the v4 snapshot, any StatsService edit trips S2 until there is a v5 or the shape gets its own module. Plan post-release fixes accordingly.
- **[LOW] R2-SCHEMA-DOWNGRADE.** schema-guard has no finding for a SCHEMA_VERSION below the baseline; only schema-snapshot refuses. Owner: Game Master. A possible S4 gate change would come with its tests.
- **[LOW] MIGRATIONS[3] cannot be seen at run time on a Release 2 server,** because normalize fills the same keys. Mitigation: C154 Step reads it alone through MigrateOnly.
- **[LOW] world/48's E2 contract changes** (the IS_STUDIO line is gone). Mitigation: L6 and P11.
- **[LOW] R2-K3B-COMMENTS:** stale "until K3b" comments in six live files (D7).
- **[LOW] R2-K3-ICONFAIL's failure branch is proven only statically.** C150 RoomHead and RoomCape cover the locked cards on the real rows.

## WAITING ON AIDEN (deliverable 8)
- { "gate": "studio_ui", "ask": "About 20 minutes with Studio free (no game in front; the display awake only for one optional click at the end) for the Release 2 save-format check on today's build, before the switch-on: Claude sets the Studio copy of the two Release 2 switches to the values live already uses, reads how today's live code handles a Release 2 save (it must keep everything owned) and runs the switch-off kit readings, then puts the switches back byte for byte. Nothing goes live; a save or publish during it would ship the same switched-off build every save since v620 holds.", "since": "2026-11-18" }
- { "gate": "studio_ui", "ask": "After the Release 2 switch-on change (K3b) is applied and read back: save the VoxelWars place (File > Save to Roblox). This is not a publish and Release 2 is not ready yet: the checks, the board, the clean-up and the preflight still follow, and Claude will say when they are done.", "since": "2026-11-18" }
- { "gate": "studio_ui", "ask": "About 2.5 hours of PC time (it can be split in two sittings) with no game open and the display awake, after K3b is applied, for the Release 2 proof chain: the save-format check, the Kit and Champion checks on the real on-sale rows, the dressing-room, wear, effects, chest and icon checks, the structural playtest and the Release 2 walkthrough. Claude drives Studio; nothing to click; nothing is bought with Robux.", "since": "2026-11-18" }
- { "gate": "live_publish", "ask": "New text for the existing Release 2 publish ask (keep its id): Release 2 publish (Alt+P), only after Claude says the board, the clean-up and the preflight are done. It puts the eight Class Kits (220 Gems each) and the Champion Bundle (R$199) on sale with the real outfits and icons, turns on the dressing room, the new hats, capes, trails and effects, the new chest pools and Index pages, makes the Starter Pack 120 Gems, and moves the save format to version 4 (nothing owned or paid is lost). Right after the publish, restart servers for updates (Creator Hub > VoxelWars > ... > Restart servers for updates, or say 'you do it' and Claude does it in your Chrome with your OK), so no Release 1 server keeps running. Rollback: restore v620 in Version History and restart servers for updates; players keep everything they own or paid for, and only a worn new hat, cape or trail resets to empty; on Team Create that also reverts the Studio place, so it is your call.", "since": "2026-11-12" }

No pricing, questionnaire or spending ask opens: prices are settled (A4, R2 pricing option A), and no descriptor changes. The schema change is Aiden's ask 53 decision, applied exactly, so no new schema flag is needed. Nothing suggests live v620 is exploitable.

Game Master bookkeeping (no asks):
- close R2-C52;
- record ask 62's sessions;
- close the R2-S10 entry;
- move R2-S10-C114OFF to K3b-0;
- close R2-K3-ICONFAIL after K3b's C150 run;
- file R2-K3B-COMMENTS (LOW, luau-scripter) and R2-SCHEMA-DOWNGRADE (LOW, Game Master);
- decide PH-1 for the Release 2 quality gate.

ARCHITECTURE COMPLETE