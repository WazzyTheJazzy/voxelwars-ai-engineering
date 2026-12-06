<!-- Filed by the Game Master verbatim from luau-reviewer's returned message (its harness forbids writing report files). 2026-11-11. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", slice 2a (the dressing room), code review of parts 1 and 2
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-2a.md (not written: my harness forbids writing report files, so the Game Master files this text)
Architecture: T-Interactive/games/voxelwars/architecture-wardrobe.md (read in full, 1072 lines). Board: experience-designer-wardrobe-board.md (locked v9), not re-read. Its contract is carried by the architecture.
Task: review the 2a diff 72fd7788..5240ee77 (17 mirror files, +8715/-38) for correctness, exploits, kid safety, data loss, leaks, dead paths and contract conformance; rule on the scripter's deviations; judge the gate findings.
Scope: MEDIUM. This is a new client subsystem with no new remote, on a codebase reviewed before.
- Read in full: 7 new production scripts, 4849 lines (Wear 373, NameTag 134, ClassKits 110, WardrobeRules 670, WardrobeLayout 261, Wardrobe 1950, WardrobeStage 1351).
- Read every hunk of the 8 modified scripts, with context: Theme 776-1396 plus the switch at 17-28; MetaConfig 1225-1356; CosmeticService 1-140 and 300-420, plus the old 95-300 at 72fd7788; MetaUI 360-680 plus all its hunks; RigPreview 55-170; AnimationPlayer hunks plus AttachPreview; MetaHarness hunks.
- Integration points checked (16): KitAssets.Enabled/IsKitOnly/Model, ClientMain's explicit requires, Main.server's Studio gate for the harnesses, UIKit.WatchPhone, MetaUI sync3D/panelGone, AnimationPlayer.AttachPreview, CrateService.Pool/PickItem, PolicyGate's attribute, ClassKitService's handler, ReceiptService, and in Studio: script hashes, the stage, the room GUI, ServerStorage.KitArt.Wearables, HubPanels.ResetOnSpawn, IconKey and old-name census.
- Out of scope: ui/99, world/47 and world/47v (Edit chunks, not mirrored; their results are the scripter's evidence); visuals (ui-designer); the board.
Completeness: every production script was read to its last line, and the line counts match the manifest. GAP: WardrobeProbe (1470 lines) and WardrobeHarness (1343 lines) were read in targeted ranges, not line by line:
- WardrobeProbe: 1-140, 380-420, 705-730, 1095-1125, 1225-1469.
- WardrobeHarness: 1-145, 290-414, 636-690, 1140-1343, plus greps for every Connect, Destroy, SetAttribute, StatsService/_Test call, Kick and FireServer.
- Both are Studio-only test modules. Each asserts IsStudio at Init and is required only under Config.IsStudio (Main.server.luau:208, MetaUI M10), so the unread lines cannot reach a live server or client.
Play session: none. get_studio_state showed Edit only, and every read was in Edit.

FOREMAN FINDINGS: 0 received from master: MIRROR GATE PASSED (at 5240ee77). Plus 2 findings from the unmerged remote-audit fix (af6cdc2a, run read-only on a copy); 1 of them is HIGH class. Neither blocks master's gate.
- master mirror-gate (all gates 0, schema v3 ac396a5502ad4479): accepted. Master's remote-audit cannot see `Net.Get("X").OnServerEvent` (bug #21). That is a tooling gap, not a script defect, and it stays with the Game Master.
- R1 ServerScriptService/Server/Services/ClassKitService.luau:257 — FIX (deferred to K2) → issue #4. It is real: script_grep shows no FireServer site for ClassKit_Buy. It sits below HIGH for these reasons:
  - It is outside the 2a diff, was carried from K1 and reviewed PASS there with this note.
  - The handler is fully validated (ClassKitService.luau:194-230): RateLimiter.Guard, IsId, row Kind, and GemRefusal with the on-sale gate. MetaConfig.luau:852 keeps GemEnabled false until K3, so an exploiter can only get the refusal a button would get.
  - It becomes HIGH if K2 ships without the caller.
- R1 ServerStorage/VoxelTest/TrainingHarness.luau:4564 — FALSE POSITIVE. `tUiWatch` is a log-only counter (`uiCounts[name] += 1`) in a Studio-only module. It is loaded by MetaHarness.Init (MetaHarness.luau:4154), which asserts Studio (MetaHarness.luau:217) and is required only under `if Config.IsStudio` (Main.server.luau:208). The non-literal name is the harness's design. It is not blocking, so no GATE-CLEAN.

DIFF DISCIPLINE:
1. Insertions only (git numstat 72fd7788..5240ee77): MetaUI +110/-0, RigPreview +41/-0, AnimationPlayer +13/-0, all PASS. Also +N/-0: Theme +625/-0, MetaConfig +123/-0, MetaHarness +14/-0.
2. CosmeticService +31/-14 has 8 hunks, each mapped to the contract. There is no hunk without a letter. PASS.

   | Hunk | Lines | Letter | Change |
   |---|---|---|---|
   | H1 | 7-17 | (h) | header |
   | H2 | 30-37 | (a) | requires NameTag and Wear |
   | H3 | 107-117 | (d) | attachModel back to the pre-8a lookup |
   | H4 | 200-215 | (b) | IsKitOnly to Wear.Attach "Cape" after the guard; 8a guard deleted |
   | H5 | 227-242 | (c) | the same for "Head" |
   | H6 | 254-261 | (e) | attachTrail through Wear.AttachTrail under Wear.Enabled() |
   | H7 | 303-314 | (f) | refreshVipBadge through NameTag.SetVip |
   | H8 | 344-365 | (g) | AttachNameTag through NameTag.Build, then refreshVipBadge |

3. StatsService is byte-identical, PASS:
   - git diff of the file is empty.
   - Studio Source reads 40407 bytes, djb2 1721791440 (my own execute_luau read).
   - The schema hash cannot move on an identical file; the gate reports v3 ac396a5502ad4479.
4. Off path (live, Theme.Wardrobe.Enabled false) is inert. PASS; see VERIFIED CORRECT, Security.
5. Authority: the client sends only Locker_Equip(slot, id|false), and the server's equip() is unchanged. PASS; see VERIFIED CORRECT, Security.

ISSUES: 5 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 4)

#1 [MEDIUM]: The expanded-phone Drop Trail "Follow" camera leaves Room.CameraBox and passes behind the front wall for about 40% of every lap
Location: StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage:752-757 (stepCamera) (mirror: StarterPlayer/StarterPlayerScripts/Controllers/WardrobeStage.luau:752). Also ReplicatedStorage.Shared.WardrobeRules:18 and 393-398, and ServerStorage.VoxelTest.WardrobeHarness:143 and 370-372.
Expected: the camera stays inside Room.CameraBox (Min Z -16.5) on every shot. The architecture (SolveShot step 4) clamps every solved camera into the cage.
Actual:
- On the expanded sheet, stepCamera adds the whole lap offset `LapPoint(angle) - LapPoint(0)` to the camera with no clamp. That offset is up to (0, 0, -12) at angle pi.
- I re-ran SolveShot's exact math off-Studio for the Trail row, Follow on the Upper box, Phone844 and Phone772 expanded (free 774x106 and 702x106). It solves to FOV 52 (matching the scripter's census) with d 18.46 and the camera at (-8.36, 11.79, -9.70) at lap angle 0.
- Across the lap the camera's Z reaches -21.70. 165 of 360 sampled angles fall outside the cage.
- The saved stage's WallFront has its centre at Z -18.05 and is 0.9 thick, so its inner face is at -17.6 (inspected in Edit). The camera is past that face whenever cos(angle) < -0.32, which is about 40% of the lap.
- C133 Shots judged Follow only at lap angle 0, as the contract asked, so it could not see this.
Impact: on phones, Drop Trail chip, sheet expanded, the 106 px strip shows the plaster back of the front wall for about 1 s of every 2.4 s lap. It is Studio-only until Release 2 turns the room on, and then it ships to every phone player.
Fix: luau-scripter — do these four edits together:
- add WardrobeRules.FollowCamera (lap offset, then the existing clampToBox);
- call it from stepCamera;
- add a lap sweep to the Shots mark;
- fix the two stale "Full box" comments.
The architect may later prefer a pan; this is the minimum that keeps the camera inside the room.
Current code (WardrobeRules.luau:18):
```lua
	  LapPoint(angle), FollowBox(angle)  the clone's spot on the Drop Trail lap, and the Full box there
```
Replacement code:
```lua
	  LapPoint(angle), FollowBox(angle)  the clone's spot on the Drop Trail lap, and the Follow box (Solve.FollowBox) there
	  FollowCamera(cf, angle)          the Follow shot's camera at a lap angle, kept inside Room.CameraBox
```
Current code (WardrobeRules.luau:393-398):
```lua
local function clampToBox(cf: CFrame): CFrame
	local cage = ROOM.Room.CameraBox
	local p = cf.Position
	local clamped = p:Max(cage.Min):Min(cage.Max)
	return cf.Rotation + clamped
end
```
Replacement code (paste as-is):
```lua
local function clampToBox(cf: CFrame): CFrame
	local cage = ROOM.Room.CameraBox
	local p = cf.Position
	local clamped = p:Max(cage.Min):Min(cage.Max)
	return cf.Rotation + clamped
end

-- The expanded strip's Follow camera at a lap angle: the shot solved at lap angle 0, moved with the clone, then kept
-- inside Room.CameraBox. The lap carries it up to 2 * Lap.Radius toward the front wall, past the cage's Z.
function WardrobeRules.FollowCamera(cf: CFrame, angle: number): CFrame
	return clampToBox(cf + (WardrobeRules.LapPoint(angle) - WardrobeRules.LapPoint(0)))
end
```
Current code (WardrobeStage.luau:752-757):
```lua
	if s.Lap and free and free.Detail and not reduced() then
		local _, row = WardrobeRules.ShotFor(s.Chip)
		if row.Detail == "Follow" then
			cf = cf + (WardrobeRules.LapPoint(s.LapAngle) - WardrobeRules.LapPoint(0))
		end
	end
```
Replacement code (paste as-is):
```lua
	if s.Lap and free and free.Detail and not reduced() then
		local _, row = WardrobeRules.ShotFor(s.Chip)
		if row.Detail == "Follow" then
			cf = WardrobeRules.FollowCamera(cf, s.LapAngle) -- moves with the lap, never past the cage
		end
	end
```
Current code (WardrobeHarness.luau:143):
```lua
local PARITY_EPSILON = 0.002
```
Replacement code:
```lua
local PARITY_EPSILON = 0.002
local FOLLOW_SAMPLES = 8 -- lap angles at which the Shots mark checks the Follow camera
```
Current code (WardrobeHarness.luau:370-372):
```lua
							if not inCage(cf.Position) then
								table.insert(fails, where .. " camera outside the cage")
							end
```
Replacement code (paste as-is):
```lua
							if not inCage(cf.Position) then
								table.insert(fails, where .. " camera outside the cage")
							end
							if free.Detail and row.Detail == "Follow" then
								for k = 0, FOLLOW_SAMPLES - 1 do
									local angle = 2 * math.pi * k / FOLLOW_SAMPLES
									local followed = WardrobeRules.FollowCamera(cf, angle)
									if not inCage(followed.Position) then
										table.insert(
											fails,
											string.format("%s follow at %.2f rad outside the cage", where, angle)
										)
									end
								end
							end
```
Current code (Theme.luau:830):
```lua
		-- Detail: the box for the expanded phone strip; Follow: the Full box on the clone as it laps.
```
Replacement code:
```lua
		-- Detail: the box for the expanded phone strip; Follow: Solve.FollowBox (Upper) on the clone as it laps.
```
Verification: run WardrobeHarness.PureMarks() in Edit (Shots stays 0 failing), then the frames session. In the frames session, take a phone Expanded Drop Trail still near lap angle pi: the clone, not a wall. Also check whether the clamped, closer camera keeps the upper body inside the strip.

#2 [LOW]: A death inside the 0.12 s open cover builds the room on a dead character
Location: StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe:1374-1377 (cut) (mirror: .../Controllers/Wardrobe.luau:1374)
Expected: the room never opens on a dead character (whyNot's rule at TryOpen).   Actual: watchRoom (the Died, CharacterAdded and Mode listeners) connects only inside cut(), and cut() does not re-check. A death during the cover clones a dead rig whose limbs fall until the respawn's CharacterAdded closes the room. A Mode change in that window is already caught by MetaUI's closePanels.
Impact: rare in the hub (no combat). A few seconds of a broken clone, then the close.
Fix: luau-scripter — re-check at the top of cut().
Current code:
```lua
local function cut(myToken: number, onto: Onto?)
	if myToken ~= sequence or roomState ~= "Opening" then
		return
	end
```
Replacement code (paste as-is):
```lua
local function cut(myToken: number, onto: Onto?)
	if myToken ~= sequence or roomState ~= "Opening" then
		return
	end
	-- The cover takes Times.Cut, and the room's own Died and Mode listeners connect only below (watchRoom).
	if player:GetAttribute("Mode") ~= nil then
		closeNow("match")
		return
	elseif aliveHumanoid() == nil then
		closeNow("died")
		return
	end
```

#3 [LOW]: Two per-session lists in WardrobeStage only grow
Location: StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage:689-694 (stepTurn TickTimes) and 1255-1260 (Sparkle s.Temp) (mirror: .../Controllers/WardrobeStage.luau:689)
Expected: bounded per-frame state.   Actual: TickTimes gains up to 4 entries a second while the clone turns, and Debug() scans it in O(n²). s.Temp keeps every finished sparkle's reference. Both are freed only at Leave.
Impact: a long session holding a turn key grows the list, and the probe's Debug gets slow. There is no player-visible effect.
Fix: luau-scripter — trim both lists.
Current code:
```lua
		if not last or now - last >= 1 / turnRows.TicksPerSecondMax then
			table.insert(times, now)
			for _, key in ROOM.Sounds.Tick do
				Sfx.Play(key)
			end
		end
```
Replacement code (paste as-is):
```lua
		if not last or now - last >= 1 / turnRows.TicksPerSecondMax then
			table.insert(times, now)
			-- Debug reads the busiest second; two seconds of ticks are all it needs.
			if #times > 2 * turnRows.TicksPerSecondMax then
				table.remove(times, 1)
			end
			for _, key in ROOM.Sounds.Tick do
				Sfx.Play(key)
			end
		end
```
Current code:
```lua
	local live = 0
	for _, inst in s.Temp do
		if inst.Parent then
			live += 1
		end
	end
```
Replacement code (paste as-is):
```lua
	local live = 0
	for index = #s.Temp, 1, -1 do
		if s.Temp[index].Parent then
			live += 1
		else
			table.remove(s.Temp, index) -- a finished burst, destroyed by its delay
		end
	end
```

#4 [LOW]: ClassKit_Buy has a server handler and no client caller (gate R1, carried from K1)
Location: ServerScriptService.Server.Services.ClassKitService:257 (mirror: ServerScriptService/Server/Services/ClassKitService.luau:257)
Expected: every handler has a caller (R1).   Actual: no FireServer site in the place (script_grep), by design until K2.
Impact: none live. The Gem path is off until K3, and every refusal is server-side.
Fix: luau-scripter (K2) — wire `WardrobeOffer.PriceRow.GemButton` to `Net.Get("ClassKit_Buy"):FireServer(pack.Key)` per architecture-wardrobe.md section 8. If K2 drops the Gem path, delete the handler instead.

#5 [LOW]: The Kill Message feed line formats its sample with gsub patterns
Location: StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe:860-865 (renderFeed) (mirror: .../Controllers/Wardrobe.luau:860)
Expected: literal token replacement.   Actual: `string.gsub(text, ROOM_META.Feed.Killer, ...)` treats "{killer}" as a Lua pattern. It works today because `{` and `}` are not pattern characters. A future token with `-`, `.` or `%` would silently fail.
Impact: none today.
Fix: luau-scripter — on the next touch, escape the token (`string.gsub(token, "%p", "%%%0")`) or reuse whatever helper MatchHud uses for the kill line.

RULINGS:
- Part 2 #3 (the Close mark judges the match exit by the character swap): ACCEPT.
  - The contract's literal rule (restore the saved CameraSubject) would hand the camera to a destroyed Humanoid.
  - WardrobeStage.Leave (1011-1019) correctly falls back to the current character's Humanoid when the saved subject left the workspace or the character changed.
  - The probe then checks the outcome independently: `cam.CameraSubject == humanoid` of the new character.
  - Excusing root anchoring when the character swapped or died is right: the old root is gone, or is the server's to keep anchored. thawCharacter (519-529) never thaws a dead root.
- Part 2 #4 (Parity ±0.002): ACCEPT.
  - At Y 5000 a float32 coordinate's step is 2^-11 (about 0.0005 stud), and a relative offset taken from two world CFrames compounds to about 0.001. The measured 0.7505 against 0.750 fits that.
  - ±0.002 is about 4 steps, and the control's gap of 0.1 is 50 times that.
  - Lowering StagePosition.Y would move the stage next to the cutscene's chests (Y 4940), so it is not the better fix.
- Part 2 #5 (Wear.Worn reads a jointed cape at rest, C0 * C1:Inverse()): ACCEPT.
  - Only checks call Wear.Worn: WardrobeHarness.luau:890 and WardrobeProbe.luau:938/950 (grep of the whole mirror). No run-time path depends on it.
  - At run time the Motor6D drives the Handle, so its rest pose is the joint. Joint C0/C1 are compared separately, and the scratch-rig control still differs.
- Part 2 #8 (probe equip() waits the Locker_Equip gap first): ACCEPT. The gap is (Gaps.Locker_Equip or Default) + GapMargin, 0.35 s, the same pacing as the room. Without the wait, the server's RateLimiter.Guard silently drops a restore that lands inside 0.25 s.
- Part 2 #6 (the locked hat is the first unowned Head row): ACCEPT; the walkthrough wording goes to the architect. Part 2 #7 (LapPhone frames the lap's middle band): ACCEPT for 2a; frames session.
- Part 1 deviations:
  - #1 (9 shots did not fit): resolved by the Game Master's binding rows (part 2: 105 cases, 0 failing). Note that #1 above is a separate Follow defect.
  - #2: Margin is a fraction of the size, half each side (WardrobeRules.luau:353-359 and 373-375); MinRowPx applies only on the collapsed phone sheet with its PhoneBox (440-457); Follow uses Solve.FollowBox "Upper"; LapPoint(0) is at +Z, behind the podium (236-239). All implemented as decided: ACCEPT.
  - #3 (idle variety played by WardrobeStage): ACCEPT, verified at stepClips 800-806 (not low-end, not reduced, not during the lap or the flex).
  - #4 (47v's W3 string): ACCEPT. The scripter reports W3 metaUI count 1.
  - #5 (On() written with `if override ~= nil`): ACCEPT. The contract's `a and b or c` form ignores false; Wardrobe.luau:1643-1648 is correct.
  - #6 (StudOverlay, TitleBarFill and HeaderLine hidden as Enter rows): ACCEPT. All three exist under LockerPanel in Studio. WardrobeLayout keeps them before the first change and restores them at Leave (keep/restore, 94-110 and 158-166).
  - #7 (Kit titles show with their Kit): ACCEPT, per amendment A1. ClassKits.ShowsInRoom shows any row whose Source is on offer.
  - #8 (ActionCase precedence offer, Shop, chests, Index, rarity; the Index page owns the row): ACCEPT. No chest line is ever hidden behind a paid button, and the Crates panel remains where chests are sold.
  - #9 (tray chips built in code): ACCEPT (no TrayChip template). The chip is 44 tall and RemoveButton is 44x44.
  - #10 (sparkle in place of a scale pop): ACCEPT.
  - #11: ACCEPT. Studio confirms WardrobeList has no UIListLayout; its children are listed in Studio.
  - #12: ACCEPT. One "[KitAssets] no Wearables template Head_Beanie" line is allowed after C133KitOnly.
  - #13 (rows and Studio-only extras beyond the contract): ACCEPT. Every extra is a Theme or Meta row, a Studio-asserted function, or a Debug field, and no contract signature changed.
  - #14: done in part 2.
- The Game Master's binding decisions are implemented as stated:
  - CameraBox X ±15, Z -16.5..9.5, FovMax 60 (Theme.luau:812, 936).
  - PhoneBox FullPhone on Full, Back and Outfit; FxPhone on Fx; LapPhone on Trail; Board on Frame (840-899).
  - Frame box shrunk to S(13, 7.4, 6) (823).
  - Margin as a fraction, MinRowPx on the collapsed sheet only, Follow on Upper, LapPoint(0) behind the podium.
  - Titles show with their Kit.
  - No TrayChip template.
  - TurnHint AnchorPoint (0.5, 1) with FreeAt (0.5, 1) on Side and Collapsed, hidden on Expanded (1349-1360).
  - WardrobeList holds no UIListLayout.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82 (unchanged). 2a adds no prompt, no grant and no purchase wiring; WardrobeOffer is empty and unwired (saved attributes "" / "" / true / ""). The only remote 2a fires is Locker_Equip.
- ProcessReceipt count: 1, at ReceiptService:82 (script_grep "ProcessReceipt =" in Studio). PurchaseFinished appears only in server-side PassService, unchanged.
- PolicyService: not applicable, because 2a sells nothing. The room's chest lines read the server's PaidRandomAllowed attribute (PolicyGate.luau:27). If that is not true, a paid chest drops out of the line, and a row with no chest left reads "<Chest>: not available here" with no button (WardrobeRules.lockedCase 582-621). Odds = Crates.Rows[c].Odds[rarity] / #Pool, the same rule the server rolls with (CrateService.luau:67-83).
- Free text between players: none.
  - There are 0 TextBoxes under LockerPanel (Studio), in Templates.WardrobeCard, or created by any 2a script.
  - The clone's tag is player.DisplayName plus Meta NameColor and Title rows.
  - The feed sample is a Cosmetics row's Text, with {killer} = DisplayName and {victim} = "Practice Dummy".
  - The easel's names are Meta.Wardrobe.Board rows.
  - Locked items show their source as a chest line with % per open, a Shop price, "Comes with the <Kit>", or the Index. Nothing in the room spins or reveals.
- Client-supplied amount/reward/position/outcome: none new. Locker_Equip carries a slot and an id or false (intent). The server checks SLOT_SET, IsId, row.Slot == slot, ownership or Free, and the Guard (CosmeticService.luau:481-509, unchanged).

VERIFIED CORRECT:
- Security:
  - Locker_Equip is unchanged: RateLimiter.Guard(player, "Locker_Equip", true, true), slot in Meta.Slots, IsId, the row exists with a matching slot, owned or Free, and a no-op if already equipped.
  - Try-on fires nothing. Wardrobe.onCard fires only under breaks.TryOnEquips, and _Break asserts Config.IsStudio.
  - The room sends exactly one thing, fire() at Wardrobe.luau:354, reached only through sendPaced. sendPaced waits the gap plus 0.1 s, refuses a second fire while one is pending, and re-checks roomState after the wait.
  - Wear is offered only for an owned, Wearable slot (ActionCase). Outfit is not in Meta.Slots, so Equipped.Outfit is never written.
  - No new remote: Net is unchanged, and the only new OnServerEvent listener is the Studio harness's log listener, which stopWatching disconnects.
  - DevKitSale is read only under Config.IsStudio in Wardrobe.flags. The probe asserts Studio at Init.
  - Every Studio control asserts Config.IsStudio: _SetEnabled, _Break, _SetSourceRule, _OnClose, _Act and WardrobeStage._SetBreak.
  - Off path (live, Theme.Wardrobe.Enabled false), nothing 2a adds can run:
    - Theme.luau:28 reads `local WARDROBE_ENABLED = IS_STUDIO`, and the Enabled row is at :781.
    - MetaUI requires Wardrobe only under Theme.Wardrobe.Enabled. Every M-line starts `Wardrobe and` or `if Wardrobe`. M10 is under Config.IsStudio, and M11 returns nil.
    - ClientMain requires controllers by name only, so Wardrobe, WardrobeStage, WardrobeLayout and WardrobeProbe are never loaded live.
    - CosmeticService's new branches are reached only under KitAssets.IsKitOnly(id) or Wear.Enabled(), and both are false when KitArt is off (KitAssets.luau:99-104 and 129-135). Requiring Wear and NameTag runs only local table reads.
    - AnimationPlayer's two reads are nil-guarded `type(...) == "number"` on rig.Preview rigs only.
    - RigPreview.CloneForStage has no caller off the room.
    - The saved instances are inert (see Cross-system).
- Data: no DataStore code touched; StatsService is byte-identical (see DIFF DISCIPLINE 3).
  - The harness writes only through StatsService._Test (Grant, SaveNow) in Studio, as the contract states. t133End restores the snapshot of Equipped. The granted rows stay owned, as C40's do, per the architecture.
- Memory and lifecycle (Wardrobe and WardrobeStage):
  - Room connections: Died, CharacterRemoving and CharacterAdded; the Mode, Cos_*, VIP, PaidRandomAllowed and DevKitSale attribute signals; UIS InputBegan/Changed/Ended and TouchPinch. All go in roomConnections and are disconnected in finish().
  - ContextActionService's four actions are unbound in unbindInput.
  - WardrobeStage's Heartbeat is disconnected in Leave.
  - Wipe drive() connections disconnect on a token change or on completion.
  - AttachPreview anchors the clone's root and untracks on Destroying.
  - Leave is idempotent with a pcall per step: camera type, FOV, CFrame, Focus and subject restored; root thawed only if alive; clone, Temp, grade, stage attributes and parent cleared.
  - Every exit (close, panel, source, match, died, reveal, error, an Opening close, a close during Closing) ends in finish(), and instant closes destroy the wipe.
  - M7 and M8 close the room before ChestCutscene saves its camera.
  - WardrobeLayout's kept table is cleared at Leave.
  - The stage cache is a single client clone, by design.
  - Late callbacks are harmless: WearAll and TakeOff continuations after a close hit WardrobeStage's `if not session` no-ops.
- Cross-system:
  - Hashes: Studio Source bytes and djb2 match the scripter's part-2 table for all 17 touched scripts, and the place has 143 scripts.
  - Wear.Attach math against 8a's attachModel kit branch:
    - Head: PivotTo(anchor * offset * handle:ToObjectSpace(pivot)) and every part welded to the head, the same as before.
    - Cape: offset CapeJointC0 * C1:Inverse(), parts welded to the Handle, Motor6D C0/C1 from Config, the same as before.
    - Trail: the same names, positions and sequences through Theme.Wardrobe.Wear rows. Tag rows equal the old literals (0.3 stroke, anchor (0,1), sizes 0.55/0.45).
    - Every one of the 38 ServerStorage.KitArt.Wearables templates is a Model with PrimaryPart "Handle" and KitKey == its name. All 16 heads carry AttachOffset (0, 0.75, 0).
    - So the new default seat (Seats.Head 0.75 against the old COS.HeadOffset 0.85) is unreachable with today's templates, and on-path placement is identical.
  - Room names: no collision with the old Locker's recursive names inside WardrobeList, StageControls or WardrobeOffer.
  - Inert saved instances:
    - IconKey and Sample attributes: 0 inside the room containers (the 22 found sit in today's Locker).
    - TextBoxes: 0.
    - The containers are saved hidden, and WardrobeCard is a hidden TextButton.
    - HubPanels.ResetOnSpawn is false, so the WardrobeWired attribute and panel references stay valid.
  - The stage: 153 BaseParts, all Anchored, with CanCollide, CanQuery, CanTouch and CastShadow false; no scripts or Sounds; PrimaryPart Origin.
- Conventions:
  - --!strict on line 1 of every touched script; task.* only (no wait/spawn/delay).
  - No loadstring. Per-frame work is on Heartbeat only (the one "RenderStepped" hit is a header comment).
  - Tunables are Theme.Wardrobe or Meta.Wardrobe rows, and test tolerances are named constants.
- Not confirmed (a static read cannot see these):
  - #1's visual: frames session, phone Expanded Drop Trail still near lap angle pi.
  - The real input path, walkthrough steps 4-10 and 12 (scripter part 2 #2, frames session).
  - The regression set. Not run: C30, C50-C53, C57, C60, C62, C81, C87, C89, C125, C127. C130 ran 6/8 and C150 3/8. C162's id is unknown. Run them under WardrobeProbe RoomOff.
  - C133 Frames: Light, Test 7 memory, the glyphs `›` `×` `·`, Look stills.
  - Whether Escape reaches the room or the Roblox menu.
  - The LapPhone band (part 2 #7).
  - The room header's wallet pills refresh only on render, not on WalletDisplay.Changed: a look item for ui-designer.

WAITING ON AIDEN:
- None new from this review. The architecture's two studio_ui asks stand as filed: the place save once 2a passes review and its play proof, and the display-awake frames session.

FIX ORDER: #1. Its WardrobeRules.FollowCamera edit goes first, because the WardrobeStage and WardrobeHarness edits call it. Then #2, then #3; #5 on the next touch; #4 in K2. Then mirror, mirror-gate, and WardrobeHarness.PureMarks() in Edit. The re-review will be FOCUSED on WardrobeRules, WardrobeStage, Wardrobe.cut and the WardrobeHarness Shots mark.

VERDICT: NEEDS FIXES

---
GAME MASTER DECISION (2026-11-11): rework. #1, #2, #3 to luau-scripter now with the reviewer's replacement code; #5 now too, since #2 already touches Wardrobe.luau (the "next touch"); #4 stays with K2 (buglist #21 note and R2-K2). Cited code confirmed in the mirror at 5240ee77 (WardrobeStage 752-757, WardrobeRules 393-398, Wardrobe 1374-1377 and 858-866).
