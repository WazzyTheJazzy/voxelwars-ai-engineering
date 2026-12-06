=== REVIEW REPORT ===
Cycle: voxelwars polish round, Slice 6 (match-map decor) review, plus the fold-in fixes
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-arenas.md
Architecture: T-Interactive/games/voxelwars/architecture-arenas.md (sections 2, 3, 7, Script Modifications, Config, Risk Areas)
Task: first review of Slice 6 (ArenaDecor, ArenaHarness C124, MatchService Dress hook, Main wiring, Meta.ArenaDecor, MetaHarness/TrainingHarness lines, world/90-97 and make_town_art.py --arenas) and the fold-ins (T33, T67, T68, vault-test LOWs)
Scope: MEDIUM — 4 scripts read in full (3,627 lines: ArenaDecor 1087, ArenaHarness 1821, AnimationCues 217, world/90_arena_art_lib 502), plus every changed hunk with its context (MatchService Start 624-762, Close 809-827, AddKill/End 443-556, types 63-165; Main 95-130 and 175-214; MetaConfig 2466-2683 and the Polish guard 1558/2761; MetaHarness 4132-4170; TrainingHarness 509-537; MurderMystery 50-60 and 355-473; HubLighting 15-25; WorldHarness and DressControls hunks; the make_town_art.py diff, 459 lines; generated 96_arena_murdermystery read, 91-95/97 same format); 17 integration points checked. Out of scope: Slice 7 (ClassGear, ClassService, GearHarness, CharacterSkin, CutsceneProbe, RigPreview, Icon3D, IconRects, MetaUI; C125), which is its own review.
Completeness: every in-scope script read to its last line, counts matched against the mirror (manifest 2026-11-07T18:55:59Z, complete, 126/126, placeVersion 255). Studio is in Aiden's play session, so the Edit datamodel is unavailable and script_read was not used: every line cited here is a mirror line, which the task states equals Studio.
Play session: running per get_studio_state (Play; Client and Server datamodels), not started by me and not touched. My only Studio call besides get_studio_state was one read-only search_game_tree (Server, instance_type TextBox): 0 found.

FOREMAN FINDINGS: 5 received (1 blocking)
- L1 src-mirror/ServerScriptService/Server/Services/ArenaDecor.luau:719 — FIX → issue #1. The logic is right (lines 712-720: Training first, then the newest), but branches 713 and 719 have the same body `best = entry`, and the gate is hard.
- L2 src-mirror/ServerStorage/VoxelTest/ArenaHarness.luau:161 — FALSE POSITIVE: `evidence` is a handle on MetaHarness's shared clientEvidence table. `ArenaHarness.Init` rebinds it at ArenaHarness.luau:1803 (`evidence = deps.Evidence`), so the field write at :258 is the variable's whole purpose. Selene sees only writes. GATE-CLEAN: read the row back once (t124Report returns it) → issue #4 (LOW)
- F1 src-mirror/ServerScriptService/Server/Services/ArenaDecor.luau — FIX → issue #3 (7 lines drift, all over 100 columns)
- F1 src-mirror/ServerStorage/VoxelTest/ArenaHarness.luau — FIX → issue #3 (35 lines drift)
- F1 src-mirror/ReplicatedStorage/Shared/MetaConfig.luau — FIX → issue #3 (1 line, 2484, in the Slice 6 block)
- remote-audit (R1-R3) 0, exploit-lint (E1-E5) 0, content-lint (C1-C3) 0, schema-guard (S0-S3) 0: nothing to judge. A grep of `git diff 9c5548ce -- src-mirror` for OnServerEvent, OnServerInvoke, FireServer, InvokeServer, RemoteEvent, RemoteFunction, PromptProductPurchase, DataStore, SetAsync, UpdateAsync and loadstring finds 0 added lines.

ISSUES: 5 (CRITICAL 0, HIGH 2, MEDIUM 0, LOW 3)

#1 [HIGH]: Selene if_same_then_else in pickVictim blocks mirror-gate (L1)
Location: ServerScriptService.Server.Services.ArenaDecor:707-724   (mirror: ServerScriptService/Server/Services/ArenaDecor.luau:719)
Expected: mirror-gate PASS, with no Selene error.   Actual: `if not current then best = entry ... elseif entry.Seq > current.Seq then best = entry` repeats one body in two branches. Selene treats if_same_then_else as an error (L1, high, blocking).
Impact: none for players, because the order is correct. But the gate stays FAILED, so Slice 6 cannot reach the playtester, the save or the commit.
Fix: luau-scripter — replace pickVictim with the two functions below (the same order, written as one predicate). I checked this on a scratch copy of the mirror file: Selene gave 0 errors and 0 warnings, and StyLua reported no drift in these lines.
Current code:
```lua
local function pickVictim(): Dressed?
	local best: Dressed? = nil
	for _, entry in dressed do
		if #entry.Left > 0 and entry.Decor.Parent ~= nil then
			local current = best
			if not current then
				best = entry
			elseif ROWS.Shed.TrainingFirst and entry.Training ~= current.Training then
				if entry.Training then
					best = entry
				end
			elseif entry.Seq > current.Seq then
				best = entry
			end
		end
	end
	return best
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- True when `entry` sheds before `current`: Training first (Shed.TrainingFirst), then the newest.
local function shedsBefore(entry: Dressed, current: Dressed): boolean
	if ROWS.Shed.TrainingFirst and entry.Training ~= current.Training then
		return entry.Training
	end
	return entry.Seq > current.Seq
end

local function pickVictim(): Dressed?
	local best: Dressed? = nil
	for _, entry in dressed do
		if #entry.Left > 0 and entry.Decor.Parent ~= nil then
			local current = best
			if not current or shedsBefore(entry, current) then
				best = entry
			end
		end
	end
	return best
end
```
Verify: C124 Shed (DecorShed starts with AlwaysExtra; ceiling 0 sheds every group) and a Training plus Bed Wars pressure case: Training's groups go first.

#2 [HIGH]: Murder Mystery still names the murderer: the lifetime Kills leaderstat rises live at every kill (T33 is incomplete)
Location: ServerScriptService.Server.Services.MatchService:63-76 (PlayerState), 150-165 (newPlayerState), 443-468 (Match.AddKill), 478-484 (Match.End head)   (mirror: ServerScriptService/Server/Services/MatchService.luau:466)
Expected: Mode.HideKiller (MurderMystery.luau:56) means no cue that every client sees may name the killer. T33's goal: "every client sees who the murderer is" must not happen.
Actual: MurderMystery.OnDeath (MurderMystery.luau:361-362) calls `match:AddKill(killer, true, player)`. For a real killer and a real victim, AddKill calls `MatchService.OnStat(killer, "Kills", 1)` at once (MatchService.luau:461-467). That reaches StatsService.Add, then Apply, then changed, then setAttributes (StatsService.luau:1042-1046, 1037, 755-762), which sets `leaderstats.Kills.Value` on the spot. The Roblox player list is on (ClientMain.client.luau:41-42 disables only Backpack and Health), so every client in the server sees the murderer's Kills go up by one the moment a real player dies. AnimationCues.onDeath (the Kill_Flex part of T33) is fixed correctly, and the other channels are clean: AudioEvents sends the attacker only to the attacker (AudioEvents.luau:72-80), MM posts no kill line, Eliminate names only the victim's own role, and Scoreboard shows Kills only to the murderer. This leak is not gated by Voxel3D or Polish, and it predates this slice. It is not live (state.json `public: false`).
Impact: in any Murder Mystery with two or more real players, the round's secret is out after the first real kill: innocents read the player list and know the murderer. No exploit is needed.
Fix: luau-scripter — hold the lifetime Kill for HideKiller modes in a new PlayerState field and grant it in Match.End: four exact-string edits in MatchService. I checked these on a scratch copy of the mirror file: Selene gave 0 errors, and StyLua reported no drift for the file.
Current code (1 of 4, PlayerState type):
```lua
	BotKills: number,
	Deaths: number,
	Data: { [string]: any },
}
```
Replacement code (1 of 4):
```lua
	BotKills: number,
	HeldKills: number, -- lifetime Kills a HideKiller mode holds back until End
	Deaths: number,
	Data: { [string]: any },
}
```
Current code (2 of 4, newPlayerState):
```lua
		BotKills = 0,
		Deaths = 0,
```
Replacement code (2 of 4):
```lua
		BotKills = 0,
		HeldKills = 0,
		Deaths = 0,
```
Current code (3 of 4, Match.AddKill, the whole function with its comment):
```lua
-- Match-local counters always count; lifetime Kills only for a real killer, and
-- only on a real victim unless Config.Bots.KillsOnBotsCount.
function Match.AddKill(self: Match, killer: Participant, final: boolean?, victim: Participant?)
	local ps = self.PlayerStates[killer]
	if ps then
		ps.Kills += 1
		if final then
			ps.FinalKills += 1
		end
		if victim ~= nil and Participant.IsPlayer(victim) then
			ps.RealKills += 1
			if final then
				ps.RealFinalKills += 1
			end
		elseif victim ~= nil then
			ps.BotKills += 1
		end
	end
	if
		not self.Mode.NoRewards
		and Participant.IsPlayer(killer)
		and (victim == nil or Participant.IsPlayer(victim) or Config.Bots.KillsOnBotsCount)
	then
		MatchService.OnStat(killer :: Player, "Kills", 1)
	end
end
```
Replacement code (3 of 4, paste as-is):
```lua
-- Match-local counters always count; lifetime Kills only for a real killer, and
-- only on a real victim unless Config.Bots.KillsOnBotsCount. A mode whose rules hide
-- the killer (Mode.HideKiller: Murder Mystery) holds the lifetime Kill until End:
-- leaderstats show in every client's player list, so a live +1 would name him.
function Match.AddKill(self: Match, killer: Participant, final: boolean?, victim: Participant?)
	local ps = self.PlayerStates[killer]
	if ps then
		ps.Kills += 1
		if final then
			ps.FinalKills += 1
		end
		if victim ~= nil and Participant.IsPlayer(victim) then
			ps.RealKills += 1
			if final then
				ps.RealFinalKills += 1
			end
		elseif victim ~= nil then
			ps.BotKills += 1
		end
	end
	if
		not self.Mode.NoRewards
		and Participant.IsPlayer(killer)
		and (victim == nil or Participant.IsPlayer(victim) or Config.Bots.KillsOnBotsCount)
	then
		if self.Mode.HideKiller and ps then
			ps.HeldKills += 1
		else
			MatchService.OnStat(killer :: Player, "Kills", 1)
		end
	end
end
```
Current code (4 of 4, top of Match.End):
```lua
	self.State = "Ended"
	self.EndedAt = os.clock()
	self.Winners = winners
```
Replacement code (4 of 4, paste as-is):
```lua
	self.State = "Ended"
	self.EndedAt = os.clock()
	self.Winners = winners
	-- The lifetime Kills a HideKiller mode held back (Match.AddKill) land now, once the round is over.
	for p, ps in self.PlayerStates do
		if ps.HeldKills > 0 and Participant.IsPlayer(p) then
			MatchService.OnStat(p :: Player, "Kills", ps.HeldKills)
		end
		ps.HeldKills = 0
	end
```
Notes: every Murder Mystery ending goes through End (CheckWin, OnTimeout, endIfNoRealPlayers), so the held kills land exactly once. A murderer who quits the game mid-round loses those lifetime kills, because StatsService has no session for him. A match Closed without End (failed build, harness stop) grants none. The match-local counters, RewardService's RealKills and the murderer's own Scoreboard line are unchanged. Kill_Flex stays fixed. The T30 exploit-client inference from Swing cues is a separate open item.
Verify: two real players in one Murder Mystery (Studio local server, 2 players). After the murderer kills the other player, the player list Kills column is unchanged during play and rises at the end screen. Re-run C13-C15 and C03 (Kills snapshot).

#3 [LOW]: StyLua drift in ArenaDecor (7 lines), ArenaHarness (35) and MetaConfig (1) (F1)
Location: ServerScriptService.Server.Services.ArenaDecor:34, 61, 219, 297, 468, 811, 953; ReplicatedStorage.Shared.MetaConfig:2484; ServerStorage.VoxelTest.ArenaHarness (35 lines)   (mirror: same paths)
Expected: `stylua --check` clean with T-Interactive/games/voxelwars/stylua.toml (column_width 100, tabs).   Actual: those lines exceed 100 columns.
Impact: none for players. The gate shows LOW noise and the diffs are noisy.
Fix: luau-scripter — after #1, #2 and #4, run `T-Interactive/pipeline/vendor/stylua.exe --config-path T-Interactive/games/voxelwars/stylua.toml` on copies of the three mirror files, then write the formatted Source back into Studio (ArenaHarness: take the formatter's whole output). For ArenaDecor and MetaConfig, these exact edits are all StyLua wants:
Current code:
```lua
export type GroupInfo = { Name: string, Tier: string, MinTeams: number?, Parts: number, Tris: number }
local ROWS: any = assert((Config.Meta :: any).ArenaDecor, "ArenaDecor needs Config.Meta.ArenaDecor (Polish)")
		reach = { Min = Vector3.new(cx - h, b.Min.Y, cz - h), Max = Vector3.new(cx + h, b.Max.Y, cz + h) }
			if z.Class == class and table.find(z.Groups, group) and ArenaDecor.Inside(b, z.Box, SLACK) then
		elseif class == "Underside" and rows.BoundsFromBuild and ArenaDecor.Overlaps(b, keepOut) then
			warn("[ArenaDecor] build bounds differ from KeepOutCells, so it is not dressed:", modeId)
				warn(string.format("[ArenaDecor] %s refused (%d issues): %s", modeId, #issues, issues[1]))
		local function face(axis: string, at: number, into: number, top: number, gaps: { { number } })
```
Replacement code (in the same order; each block replaces the one line above it):
```lua
export type GroupInfo =
	{ Name: string, Tier: string, MinTeams: number?, Parts: number, Tris: number }
local ROWS: any =
	assert((Config.Meta :: any).ArenaDecor, "ArenaDecor needs Config.Meta.ArenaDecor (Polish)")
		reach = {
			Min = Vector3.new(cx - h, b.Min.Y, cz - h),
			Max = Vector3.new(cx + h, b.Max.Y, cz + h),
		}
			if
				z.Class == class
				and table.find(z.Groups, group)
				and ArenaDecor.Inside(b, z.Box, SLACK)
			then
		elseif
			class == "Underside"
			and rows.BoundsFromBuild
			and ArenaDecor.Overlaps(b, keepOut)
		then
			warn(
				"[ArenaDecor] build bounds differ from KeepOutCells, so it is not dressed:",
				modeId
			)
				warn(
					string.format(
						"[ArenaDecor] %s refused (%d issues): %s",
						modeId,
						#issues,
						issues[1]
					)
				)
		local function face(
			axis: string,
			at: number,
			into: number,
			top: number,
			gaps: { { number } }
		)
```

#4 [LOW]: GATE-CLEAN for the L2 false positive: read the C124Server row back once
Location: ServerStorage.VoxelTest.ArenaHarness:1749-1767 (t124Report)   (mirror: ServerStorage/VoxelTest/ArenaHarness.luau:161)
Expected: L2 quiet without changing what the harness does.   Actual: `evidence` is only written (258), so Selene calls it unused, although it aliases MetaHarness's store (1803).
Impact: none. One LOW stays on the gate.
Fix: luau-scripter — have t124Report return the row tally() leaves, which also helps the walkthrough read C124Server in one call. Checked on a scratch copy: Selene gave 0 errors and 0 warnings for the file.
Current code:
```lua
	return {
		ok = true,
		marks = tally(),
		notes = notes,
		starts = lines,
```
Replacement code (complete block, paste as-is; the rest of the table is unchanged):
```lua
	local marks = tally()
	return {
		ok = true,
		marks = marks,
		server = evidence.C124Server, -- the row tally() left in MetaHarness's shared evidence store
		notes = notes,
		starts = lines,
```

#5 [LOW]: The Edit-time WallSkin room-side slack (0.05) is looser than the boot rule (0.01)
Location: T-Interactive/games/voxelwars/world/90_arena_art_lib.luau:424 and 426; T-Interactive/games/voxelwars/tools/world/make_town_art.py:492 and 494
Expected: one rule. ArenaDecor.WallFace accepts a face only when the box stays on the room side within OverlapEpsilon (`normalLo >= f.At - EPS`, ArenaDecor.luau:256-258, EPS 0.01).   Actual: R.verify and the generator accept up to 0.05 into the wall.
Impact: a WallSkin row 0.02-0.05 into its wall passes both the generator and R.verify, then fails ValidateSet at boot. The whole Murder Mystery set is then refused and the match starts undressed, with one warning. The match itself is safe. Today's set has 0 issues (C124 Sets).
Fix: world-builder — at those four lines, replace `- 0.05` with `- EPS` and `+ 0.05` with `+ EPS` (EPS is 0.01 in both files), rerun `make_town_art.py --arenas` and the 96 chunk, and confirm R.verify still returns [].

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74. This change adds no purchase code. The only PurchaseFinished handler is server-side PassService.luau:225/294, which re-checks ownership; it is unchanged and was reviewed before.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74 (grep of the mirror for `ProcessReceipt =`).
- PolicyService: not touched by this change. PolicyGate and CrateService are not in the diff. The decor adds no paid random item or trade.
- Free text between players: none. No TextBox exists in the Server tree (search_game_tree, 0), and no script names a TextBox, FilterStringAsync or TextChatService. Decor has no text, signs or GUIs (SurfaceGui and BillboardGui are refused classes).
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed. The decor is chosen and placed from server rows and the arena's OriginCell.

VERIFIED CORRECT:
- Security:
  - ArenaDecor has no remote surface.
  - `_SetCeiling`, `_SetMaxDressed`, `_SetMaxTraining`, `_SetReact` and `_SetShed` each `assert(Config.IsStudio)` (1060-1085) and are reachable only from server code (ArenaHarness).
  - Every decor BasePart is validated at boot as Anchored with CanCollide, CanQuery and CanTouch false, and CastShadow false for Backdrop, Underside and Inlay (partIssue 390-408). Refused classes include scripts, lights, emitters, sounds, ProximityPrompt, ClickDetector, Seat, SpawnLocation, Humanoid, GUIs, constraints and joints (MetaConfig RefuseClasses, inspectSet 509-519). Tags are refused (506-512).
  - Parts outside the group folders fail the set (563-565).
  - Dress clones only validated template groups and parents the Decor to the arena folder alone (857). It is never under Blocks or Props, and C124 Dressed checks both folders (665-672).
  - BedOut writes only Transparency, Material and Color, and only on the matched names.
- Data: no DataStore, schema or receipt code touched. #2 moves when an existing StatsService.Add call happens, not what it writes.
- Memory and lifecycle:
  - Each `dressed` entry is removed by its Decor's Destroying handler, guarded by `entry.Decor == decor` (874-879), and by prune (654-660) on every Dress, Report and shed.
  - The Decor is destroyed with the arena folder on Close (MatchService:823).
  - Init is idempotent (927-930) and connects DescendantAdded, DescendantRemoving and BedDestroyed once.
  - The shed is deferred at most once per step (shedQueued, 754-760). Its excess is taken once and lowered by each group's own part count (734-751), so deferred Removing events cannot make it over-shed in one step.
  - Reclaim sheds whole Training sets newest-first and clears each entry before Destroy (683-703).
  - Harness: BedOut's temporary MatchEvents listener is disconnected (1436). Probes, the door, scratch copies and overrides are undone on the same path (985, 1292, 476/485, 1310, 1546).
- Match start safety:
  - Dress runs only after a successful Build and Setup, in its own pcall, and only warns on a fault (MatchService:713-720). Spawning follows unconditionally.
  - Dress never yields: one Workspace count, at most 160 parts cloned, one PivotTo before parenting.
  - It refuses a closed or unparented arena (`state`, 805-807).
  - A bounds mismatch refuses with one warning per mode (808-814).
- Budget:
  - Admit is pure and matches section 2's order: Full, Full with reclaim, Core, Core with reclaim, none (587-625).
  - Dress counts Workspace fresh (822), because signals are deferred in this place and the counter has not yet seen the map Build just made. The counter only drives the shed.
  - Training-first then newest is correct (712-720, kept by #1).
  - The count caps are separate for Training and competitive matches (817).
- Cross-system:
  - Main (106-121) requires ArenaDecor only under Theme.Polish.Enabled with FindFirstChild and a pcall, then passes `Dress` to MatchService.Init (127). MatchService stores it (892-897) and calls it at 714-720.
  - BedWars fires BedDestroyed with `{ match, team = team.Name }` (BedWars.luau:334). Teams are keyed by Name and carry `Index = i` (MatchService:231), which matches decor groups Team1..Team4 at turns 0/180/270/90.
  - The Death payload carries `match` (MatchService:846), so AnimationCues reads Mode.HideKiller (166-174). Kill_Flex has no other cue site (grep).
  - Every ROWS key ArenaDecor reads exists in the Meta.ArenaDecor block (MetaConfig 2550-2681).
  - Client watchers of Workspace.Arenas read only Props and Blocks (AudioWorld 261-282, AudioBlocks 350-358). Spatial queries skip non-queryable parts (VoxelService:331, rays, PathSame).
- Polish off (the C114 proof by code):
  - Main's require is inside `if Theme.Polish.Enabled` and the hook is nil otherwise.
  - Meta.ArenaDecor sits inside `if Theme.Polish.Enabled then` (MetaConfig 1558-2761).
  - ArenaHarness is initialised only inside MetaHarness's Polish branch (4142-4160).
  - TrainingHarness's `out.decor` runs inside that branch and `parts(nil)` returns 0 (513-521).
  - ServerStorage.ArenaDecor is inert data that nothing clones.
- Fold-ins:
  - DressControls' `pcall(dress.Hide, ...)` plus the reassignment produces "Hide threw: <message>", and the fixture is destroyed on both paths.
  - WorldHarness outermost and kitCopies are as reviewed in luau-reviewer-vault-tests.md #1 (VAULT_KIT_ATTRIBUTE "KitArt", line 208).
  - HubLighting:21 is a comment change only.
  - MurderMystery:56 adds the one flag line.
- World tools:
  - 90_arena_art_lib asserts GameId and PlaceId, Studio Edit and no DevPlayLock (11-16).
  - It strips Collision_*, refused classes and tags before placing (92-120), sets the flags on every BasePart (199-215), and swaps the set in one parenting step (249-254).
  - The generator refuses any class breach and any set over 160 parts or 60,000 triangles, and validates both the real and the stand-in variant.
- Conventions: `--!strict` is line 1 of ArenaDecor and ArenaHarness. They use task.* only, Instance.new then Parent, and named constants, and every tunable is a Meta.ArenaDecor row.
- Not confirmed:
  - Dress cost was measured at 3.8-10.2 ms (scripter #1), over the 5 ms target, because of the synchronous Workspace count. It does not yield, so a start is delayed by one server slice at most. Accepting it is the architect's call.
  - Rendering checks were not run (captures, GraphicsTexture, FrameTime, SceneTriangleCount). The code would not fail them structurally: no lights, Neon panes only, CastShadow false on Backdrop, Underside and Inlay, and at most 160 parts a set. Risks remain: 0.02-stud Inlays may shimmer, and box stand-ins look plain until Track B. Steps 2, 4, 5, 7 and 8 of the walkthrough show it.
  - The blocky-island rework (Aiden's request): the code keys on names and counts BaseParts. Keep the keys KitArt/StandInFor, Shrine_Ring (Footprints), `^Banner_%a+_Cloth$`, `^Lantern_Post_A_Pane$` and the Skin_ prefix. If a blocky island base is built from many Parts instead of one mesh, Bed Wars (14 isles) and Sky Wars (12) pass the 160-part cap, and ValidateSet refuses the whole set at boot (566-568): fail closed, undressed, one warning. Each base must stay one MeshPart (or a few), or the architect re-plans PartsPerArena and the admission numbers.
  - #2 needs a two-player Murder Mystery to show the player list.
  - The C114 Polish-off boot was not run (Theme flip is Aiden's). The proof above is by code.

WAITING ON AIDEN:
- None. No new gate. The architecture's existing studio_ui ask (one Theme-flip session for C114, or accept the review proof) stands as filed, and "Polish off" under VERIFIED CORRECT is that review proof.

FIX ORDER: #1 (unblocks mirror-gate on its own), then #2 and #4 (independent), then #5 (world-builder, any time), then #3 last, so StyLua formats the final ArenaDecor, ArenaHarness and MetaConfig Sources. Then mirror the place, run mirror-gate, and re-review #1, #2 and #4.

VERDICT: NEEDS FIXES
