=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), R2-S10-FEEL fix round 2 review (PREPARED, NOT APPLIED)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-feel-fix2.md (returned as text; the Game Master files it)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (FEEL spec, C153), plus luau-scripter-feel-fix1-prep.md, luau-reviewer-feel-fix1.md, luau-reviewer-feel-fix1-r2.md, roblox-playtester-feel-fix1-recheck.md and the prep under review, luau-scripter-feel-fix2-prep.md
Task: review the prepared fix round 2 (veiled copy, drawn-frame wait, per-visit cache, gear warm, PreloadAsync removed, WardrobeRules row checks) in feel-fix2/new against orig/ and the mirror
Scope: MEDIUM. 1 script read in full: new/WardrobeStage.luau, 2019 lines. Theme and WardrobeRules were reviewed by their diffs plus the changed functions' context (Theme 1440-1500 and the switch block 1-40; WardrobeRules 160-249); the rest of each is byte-equal to orig/, and orig/ equals the mirror (cmp). 24 integration points checked:
- Wardrobe: onCard, takeOff, backToMine, setChip, toggleMatchLook, classForLook.
- WardrobeProbe: motionDone, waitUntil, shows, kitPiece, voxelPieces, holders, tapDelta/c153Played, c133TryOn, c133KitOnly, c133Parity, c133Wear, c133Trail.
- CutsceneProbe: the camera-descendant scans and C130Worn.
- ClassGear: attach, Pieces, Validate.
- Wear: Template, Attach, placement, anchorPart.
- KitAssets.resolve.
- The MetaUI gates, the Theme switches, and the FeelHarness and WardrobeHarness ValidateRows controls.
Out of scope: the 144 scripts this round does not change.
Completeness: every in-scope script was read to its last line, and the counts matched.
- WardrobeStage was read 1-2019, ending `return WardrobeStage`.
- Theme and WardrobeRules: changed regions read in full; their tails were confirmed by hash and live-proof output.
- The bytes and djb2 of all 3 new/ files equal the prep's figures, and the scratch gate copies are identical.
Play session: none (get_studio_state: Edit only).
- Studio use: 4 read-only Edit chunks (3 asset audits and the read-back hash) and 1 script_grep. Nothing was created, changed or required.
- Read-back at 20:17:48Z: scripts=147, digest=470214779, DevPlayLock nil. The 3 targets equal orig/: 79983/1504418537/2162, 32616/3917665966/932 and 56143/3216035792/1798.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- The prep's scratch gate on gate/new is clean (147).
- I re-ran mirror-gate on copies of gate/new with each of my proposed WardrobeStage files (proposed-A, proposed-B). Both PASS: totals clean, 147, 0 blocking, written only to scratch.
- StyLua 2.5.2 `--check` (prep config) is clean on both.
- Selene 0.29.0 gives 0/0/0 on both. The prep's planted control still gives 1 error and 1 warning, so Selene is live.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 1)

#1 [MEDIUM]: A veiled copy is orphaned on the cached stage if the swap (putOn) or the tap's gear warm (warmGear) throws
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage, prepared new/WardrobeStage.luau: stepPending :1008-1029, TryOnPiece :1592-1599, Leave :1425-1432   (mirror after apply: StarterPlayer/StarterPlayerScripts/Controllers/WardrobeStage.luau)
Expected: every TryOnWarm Folder is reachable from s.Pending or s.Spent from the moment it is parented. Then supersede, Apply, stepSpent or Leave always destroys it.
Actual:
- In stepPending the pending leaves s.Pending, and then `putOn(s, pending)` runs. The copy is handed to s.Spent only after putOn. If putOn throws (Wear.Attach, CharacterSkin.Apply, Sparkle, AnimationPlayer.TryOn), step's pcall catches it and the Folder is referenced by nothing.
- In TryOnPiece, `warmPiece` parents the Folder to c.Model. Then `warmGear` runs, and only after it is `s.Pending[slot] = pending` set. A throw in warmGear leaks the copy the same way.
- c.Model is the cached stage, reused by every later visit, and Leave only destroys what the two tables hold.
- Both throws are unlikely (ClassGear.Pieces never throws; the rows are validated). So this is a missing guard on an unlikely path.
Impact: a leaked veiled copy stays on the stage for the rest of the session and every later visit:
- it is drawn at 0.99, so it costs draw calls and texture memory;
- Debug().load.warmCopies does not count it;
- one warnOnce line is the only trace.
Fix: luau-scripter — make 3 changes:
- hand the copy to s.Spent before putOn;
- register the pending before warmGear;
- in Leave, sweep any Folder named Load.WarmName off the cached stage.
The byte-exact blocks are in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-fix2\blocks.json (`proposedA`). The proven Source is review-fix2\proposed-A\WardrobeStage.luau: **65960 bytes, djb2 3185543680, 2030 lines**, last line `return WardrobeStage`, `--!strict` first, LF only. The read-back digest after all 3 steps becomes **472778791**.
Current code (stepPending, :1008-1029):
```lua
			local reading = loadReading(pending, false, timedOut, now - pending.TapAt, counts)
			lastLoad = reading
			putOn(s, pending)
			if ready then
				piecesReady[pending.Id] = true
				local gearFor = pending.GearFor
				if gearFor then
					gearReady[gearFor] = true
				end
			end
			local warm = pending.Warm
			if warm then
				table.insert(s.Spent, {
					Warm = warm,
					Ids = pending.Ids,
					SwapRender = renderFrames,
					SwapAt = now,
					Reading = reading,
					LastRead = read,
				})
			end
		end
```
Replacement code (paste as-is):
```lua
			local reading = loadReading(pending, false, timedOut, now - pending.TapAt, counts)
			lastLoad = reading
			-- The copy goes to stepSpent before the swap, so a swap that fails still leaves it where stepSpent or Leave
			-- destroys it (review fix2 #1).
			local warm = pending.Warm
			if warm then
				table.insert(s.Spent, {
					Warm = warm,
					Ids = pending.Ids,
					SwapRender = renderFrames,
					SwapAt = now,
					Reading = reading,
					LastRead = read,
				})
			end
			if ready then
				piecesReady[pending.Id] = true
				local gearFor = pending.GearFor
				if gearFor then
					gearReady[gearFor] = true
				end
			end
			putOn(s, pending)
		end
```
Current code (TryOnPiece, :1592-1599):
```lua
	if template and clone and (not piecesReady[id] or gearCold) then
		pending.Warm = warmPiece(c, clone, slot, template)
		if heldLook then
			warmGear(pending, clone, heldLook)
		end
		s.Pending[slot] = pending
		return
	end
```
Replacement code (paste as-is):
```lua
	if template and clone and (not piecesReady[id] or gearCold) then
		-- Registered before its gear is warmed, so a failure there still leaves the copy where Apply, the swap or Leave
		-- destroys it (review fix2 #1).
		pending.Warm = warmPiece(c, clone, slot, template)
		s.Pending[slot] = pending
		if heldLook then
			warmGear(pending, clone, heldLook)
		end
		return
	end
```
Current code (Leave, :1429-1432):
```lua
		for _, spent in s.Spent do
			spent.Warm:Destroy()
		end
	end)
```
Replacement code (paste as-is; `c` is Leave's existing `local c = cache` two lines above this safely block):
```lua
		for _, spent in s.Spent do
			spent.Warm:Destroy()
		end
		-- And any copy a failed step left on the cached stage: none outlives the visit (review fix2 #1).
		local model = if c then c.Model else nil
		for _, child in if model then model:GetChildren() else {} do
			if child.Name == LOAD.WarmName and child:IsA("Folder") then
				child:Destroy()
			end
		end
	end)
```
Why this order is safe:
- putOn reads neither s.Spent nor piecesReady, so moving them before it changes nothing on the normal path.
- stepSpent runs right after stepPending in the same Heartbeat, as before.

#2 [LOW]: A cached outfit re-tapped under a match look of another class swaps before the look changes, so its sparkle is skipped (Epic and up) or lands on the head (below Epic). This existed in round 1 too, and the per-visit cache makes it rarer.
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage, new/WardrobeStage.luau TryOnPiece :1585-1592; the caller is Wardrobe.onCard :1062-1068 (TryOnPiece, then SetMatchLook(classForLook()))
Expected: under the match look, the outfit, its class gear and its sparkle go on in one frame, as the pending path's HeldLook does.
Actual: a piece in piecesReady whose class gear is in gearReady takes the immediate path:
- putOn wears the outfit under the old s.MatchLook. Wear.OutfitShows refuses another class's outfit, so the outfit is not attached.
- Sparkle finds no worn outfit: Wear kind returns false, and the neutral kind uses the Head.
- Wardrobe's SetMatchLook then applies the new look in the same frame. The final picture is right; only the sparkle is lost or misplaced.
Impact: a cosmetic miss on a second tap in the same visit, only with "In a match as" on and a class change.
Fix: luau-scripter — also send an Outfit tap whose class differs from the look now on (held or applied) through the pending path. Wardrobe's SetMatchLook right after then becomes HeldLook, and the swap comes after MinFrames with outfit, gear and sparkle together, at about 50 ms cost.
- If both #1 and #2 are applied, apply #2 first. #1's TryOnPiece block then starts with `if template and clone and (not piecesReady[id] or gearCold or lookChange) then`.
- Byte-exact: blocks.json `proposedB`, 4 blocks in order.
- Proven Source: review-fix2\proposed-B\WardrobeStage.luau, **66308 bytes, djb2 2802254436, 2033 lines**. The read-back digest after all 3 steps becomes **1903650589**.
Current code (TryOnPiece, :1585-1592):
```lua
	local lookOn = s.MatchLook ~= nil or heldLook ~= nil
	local gearCold = slot == "Outfit"
		and lookOn
		and GEAR ~= nil
		and classId ~= nil
		and not gearReady[classId]
	local clone = s.Clone
	if template and clone and (not piecesReady[id] or gearCold) then
```
Replacement code (paste as-is):
```lua
	local lookNow = if heldLook then heldLook else s.MatchLook
	local gearCold = slot == "Outfit"
		and lookNow ~= nil
		and GEAR ~= nil
		and classId ~= nil
		and not gearReady[classId]
	-- Review fix2 #2: an outfit of another class than the look now on waits too, so the SetMatchLook that Wardrobe
	-- sends right after the tap is held for the swap, and the outfit, its gear and its sparkle go on together.
	local lookChange = slot == "Outfit" and lookNow ~= nil and classId ~= nil and classId ~= lookNow
	local clone = s.Clone
	if template and clone and (not piecesReady[id] or gearCold or lookChange) then
```
`lookNow ~= nil` is exactly the old `lookOn`, so gearCold is unchanged.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService (script_grep: one `MarketplaceService.ProcessReceipt = ReceiptService.Process`, line 82). This round touches no purchase code.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService.
- PolicyService: not applicable. No paid random or trading path is touched.
- Free text between players: none. No TextBox, remote or text path is added. The 3 files and my proposals have 0 `TextBox`, `FireServer`, `InvokeServer`, `MarketplaceService`, `PurchaseFinished` or `PolicyService` tokens.
- Client-supplied amount/reward/position/outcome: none. No remote, handler or fire is added or changed, and a try-on still sends 0 Locker_Equip. All of it is client display.

VERIFIED CORRECT:
- Security / live safety (confirmed by reading):
  - The Theme switch block (lines 1-40) is byte-identical: `IS_STUDIO`, `KIT_ART_ENABLED = IS_STUDIO`, `WARDROBE_ENABLED = IS_STUDIO`.
  - Theme.Wardrobe.Enabled (:802) is derived from them.
  - MetaUI:67-69 requires Wardrobe only `if Theme.Wardrobe.Enabled`, and MetaUI:2762 requires WardrobeProbe only `if Config.IsStudio`.
  - WardrobeStage is required only by Wardrobe and WardrobeProbe; WardrobeLayout only by Wardrobe.
  - WardrobeRules' other requirers are FeelHarness and WardrobeHarness (ServerStorage.VoxelTest). The new checks sit inside wearFeelProblems, reached only through ValidateRows.
  - `WearFeel.Load` is read in code only by WardrobeStage, WardrobeRules and WardrobeProbe.
  - The Theme change is 5 literal rows inside Wardrobe.WearFeel.Load. Live, Theme loads them and nothing reads them.
  - The prep's LIVE PROOF (44 checks) agrees with all of this.
- The state machine (judged hardest):
  - **Supersede:** `s.Pending[slot] = nil; dropWarm(waiting)` destroys the old Folder, gear included, before the new copy is built. HeldLook carries over and is re-warmed (`warmGear(pending, clone, heldLook)`). A second tap on the waiting id returns early and keeps the wait.
  - **Apply:** drops the slot's pending and its Folder, then applies the held look (round 1's block). takeOff, backToMine and the worn-card branch all go through Apply, then SetMatchLook(classForLook()). With no pending left, that applies in the same Lua frame: block K's Tank outfit and Tank gear land together, and block J's base body gets EquippedClass gear.
  - **SetMatchLook while an outfit waits:** a class sets HeldLook and warms that class's gear (old gear folder replaced; WarmFrame reset, so MinFrames counts again; TapAt is not reset, so the cap still holds). nil clears HeldLook and the look-off goes on at once, as in round 1.
  - **warmGear:** ClassGear's own seat math, `part.CFrame * CFrame.new(row.Offset) * PivotOffset:Inverse()` (ClassGear.attach :127-129). It draws every Pieces row, a superset of Dress's HatSkips and MaxPerRig. It is a no-op with GEAR nil or the same class.
  - **Leave mid-wait or mid-spent:** every pending Folder and spent Folder is destroyed, both tables and both caches are cleared, and Heartbeat and RenderStepped are disconnected under safely. `session = nil` comes first, so step, TryOnPiece and SetMatchLook no-op afterwards. Enter calls Leave if a session is open, and Enter's failure path calls Leave.
  - **RenderStepped counter:** exactly one connection, made at the end of Enter's pcall beside Heartbeat and broken in Leave. renderFrames is only ever compared as differences. No thread is started; round 1's PreloadAsync thread and its `Loaded` race are gone.
  - **Swap twice:** impossible. The pending leaves s.Pending before putOn, the immediate path never stores it, and putOn calls nothing that adds to s.Pending during stepPending's iteration (only assigning nil to the current key, which is legal).
  - **Spent:** lives SettleFrames drawn frames, or MaxSeconds with none drawn. stepSpent iterates backwards with table.remove. afterSwap appends to the same reading table that lastLoad and Debug return.
  - **Per-visit cache:** a piece and its gear count as settled only on a ready swap, never on a timeout. gearCold makes an outfit under a look wait unless its class gear settled this visit. Both caches are cleared on Leave.
  - **Never stalls:** a fetch read of Failure, TimedOut or "Error" (pcall) counts as done. Only Loading and None hold, so the cap is the only outcome of a stuck read.
- The veil and the probes (confirmed by Studio reads of ServerStorage.KitArt.Wearables, which become Assets.Wearables at run time):
  - **The templates:** 38 (Head 16, Cape 14, Outfit 8). Every PrimaryPart is a `Handle` Part at Transparency 1 with no children. All 166 MeshParts are at Transparency 0, RenderFidelity Automatic, each with a TextureID. 25 are Neon `_Glow` parts in 15 templates.
  - **What they hold:** no ParticleEmitter, Light, Fire, Smoke, Sparkles, Trail, Beam, Sound, Highlight, BillboardGui, SurfaceGui, SelectionBox, script, Decal, SurfaceAppearance, SpecialMesh, joint or constraint. So the copy emits, plays, lights and labels nothing, and contentIds' MeshId and TextureID set is complete.
  - **The gear kit:** ClassGearKit holds 23 SmoothPlastic MeshParts, and ClassGear.Validate refuses effects under a template.
  - **Lookups:** the copy sits under the stage, never under the clone.
    - Every clone lookup is non-recursive: Wear.anchorPart, childPart, partOf, ClassGear `rig:FindFirstChild`, CharacterSkin and AnimationPlayer on the tagged rig, `shows`, `kitPiece`, Wear.Worn.
    - Wear.Remove is recursive but scans the clone only.
    - setShellShadows reads the stage's direct child `Shell`, and the Folder is named TryOnWarm.
    - So the template parts named Torso, ArmL, ArmR, LegL, LegR, Shell and Collar reach no rig or stage lookup.
  - **Stage scans:**
    - C133KitOnly `voxelPieces()` finds 0 matches: no template part is named Head_* or CapeMesh_*, or shares a MeshId with Assets.Models' voxel heads and capes.
    - `holders()` matches only WearSparkleBox.
    - C130Worn and CutsceneProbe's camera scan match other names.
  - **Sparkle bounds:** use the worn model on the clone. **Camera fit:** comes from rows.
  - **Raycasts:** CanQuery false with CanCollide false on every veiled part.
- Display asleep (RenderStepped 0, Heartbeat 60): acceptable for Studio test sessions.
  - Every try-on there swaps at the cap (1.2 s) and is never cached. Round 1 already did the same at 0.5 s, because PreloadAsync never answers without frames (prep X3b).
  - C133 TryOn, KitOnly and Parity pass: the swap comes at +1.2 s and the motion ends by +1.7 s. motionDone starts TRY_WAIT (0.4 s) after the tap with a bound of 1.2 + 0.5 + 0.1, so its deadline is about +2.2 s.
  - C153 Played, Sparkle, Motion, Rows, Stands, Flap and Choice do not depend on the wait. Played's taps are dropped by TrayRemove (Apply), and putOn plays no sound.
  - C133 Wear and Trail read only server Cos_ and the card labels.
  - The re-check's first-tap readings (timedOut false, drawnFrames 3 or more) need the display on, and the plan already gates on RenderStepped of at least 30.
- Render assumptions: the design degrades safely.
  - If a 0.99 part is not drawn or not fetched, or if GetAssetFetchStatus does not show the renderer's requests: the reads stay Success, as X4 showed for an undrawn copy. The swap comes after 3 drawn frames, about 50 ms, with the same render-side first-draw flash as today and never a longer one. The old piece holds until then, as today.
  - If a read stays Loading or None: the cap ends it at 1.2 s. Supersede, Apply and Leave still drop it at once. Nothing waits beyond the cap.
  - **The one way it could be worse than today: a visible veil.** A 1% ghost or a Neon glow (Starfall 5, Void 4, Frost 3 `_Glow` parts) would show before the swap. The pre-apply check must look for it (below).
- Data: none touched. Schema-guard is unchanged (version 3, hash ac396a5502ad4479).
- Cross-system:
  - The new Theme rows exist for every read in the new code (MaxSeconds, MinFrames, SettleFrames, VeilTransparency, WarmName).
  - WardrobeRules' new checks pass the real rows. They are guarded by `type(load) == "table"`. The harness controls compare with `>=` (`#slow >= 1`, CONTROL_PROBLEMS_MIN 2), so they still fail as designed.
  - Wear.Template guarantees a PrimaryPart named Handle, so warmPiece's PivotTo always has a handle.
  - The old WardrobeStage reads only Load.MaxSeconds, so the prep's order and rollback edges hold.
- Conventions:
  - `--!strict` is the first line of all 3 files, which end in `return <Name>`, LF only.
  - task.* only (no new task call at all); no deprecated API. Instance.new then Parent last (`folder.Parent = c.Model` after its copy).
  - All new tunables are Theme rows. GEAR_FOLDER is a named constant, and the literals are bounds and counters.
  - All logic runs on Heartbeat; RenderStepped only increments a counter.
  - Strict typing reads clean by hand: IsA refinement in `and` chains, `Clone()` keeping its type (Wear.luau uses the same form), and `if x then list else {}` as elsewhere.
- Fix-round records: the prep's ISSUES #1-#6 are correctly filed, and I agree with each (#4's stale comments in Wardrobe :31 and :1061 and in WardrobeProbe :64 and :239-242 stay LOW for the next touch).
- **The pre-apply veil check (prep section 6) is sound as a gate for applying, with 4 additions:**
  - (a) Accept a run only if its own JSON shows `fps` of 30 or more and a viewport larger than 1x1. Run strips 1-3 before the Locker, the room or a chest reveal opens in that session (Icon3D cards and the reveal stands draw pieces). Discard any test with `wornBefore` true.
  - (b) During each 2.5 s warm window, the frames at every veiled test's `screen` point must show nothing: no ghost and no glow. Emerald (flip_veil) and Void (veil_fresh) carry Neon rows. If one shows, do not apply; the lever is VeilTransparency nearer 1.
  - (c) **Calibrate MinFrames from veil_fresh's and cold's logs.** The gate cannot see a Loading read that first appears later than MinFrames drawn frames after the copy is parented: it would already have swapped. If the first non-Success read comes later than frame 3, raise MinFrames to that frame plus 1 (a Theme row) before applying.
  - (d) The hub check runs at 12 studs (hats 7), not at the stage's distance. So a clean veil_fresh is necessary, not sufficient, and the room strips stay the proof. The chunks have no pcall, so stop play afterwards (the plan does): a missing template would leave its copies and RenderStepped connection until the stop.
  - The prepared decision rules stand as written: veil_fresh blank like cold means do not apply; both clean is inconclusive, so apply and judge by the room strips.
- Not confirmed (needs frames; roblox-playtester or Game Master):
  - the two render assumptions, and that the veil is invisible (pre-apply check, with (a)-(d));
  - the trail's first-Loading frame against MinFrames, and afterSwap empty (re-check strips);
  - the veiled cape and hat seat at the Torso and Head centre, not at Wear's seat (Cape: C0 * C1⁻¹; Head: AttachOffset). It overlaps the body, which is probably harmless for the fetch. If a strip shows a late texture with the trail all Success, the exact seat is the prep's listed lever.
  - KitOnly's total run time with the display asleep: about 38 rows at about 1.7 s each, against the MCP's call timeout.
  - Before Release 2 turns the room on live: one cold tap at a phone's lowest graphics quality, to confirm 0.99 stays invisible there.
  - C133 13/13, C104, C130 8/8 and C125 are still open from round 1.

WAITING ON AIDEN:
- None new. After the apply, the usual Studio save and the display-awake request for the strips are the Game Master's, as the prep says.

FIX ORDER:
1. #1, the minimum for PASS: proposed-A. Or #1 with #2: proposed-B, recommended, since the lists are being regenerated anyway; in blocks.json `proposedB` order, #2 then #1a, #1b, #1c.
2. luau-scripter regenerates edits/WardrobeStage.json and WardrobeStage.whole.json from the chosen file.
3. Update summary.json:
   - proposed-A: WardrobeStage after 65960/3185543680/2030, digestAfterAll3 472778791;
   - proposed-B: 66308/2802254436/2033, digestAfterAll3 1903650589.
   - Theme and WardrobeRules are unchanged.
4. Re-run replay, StyLua, Selene, the scratch mirror-gate and the live proof.
5. Re-review for byte equality.
6. With the display on, run the pre-apply veil check with (a)-(d).
7. Apply in the prep's order (Theme, WardrobeRules, WardrobeStage).
8. Run the re-check plan.

VERDICT: NEEDS FIXES
