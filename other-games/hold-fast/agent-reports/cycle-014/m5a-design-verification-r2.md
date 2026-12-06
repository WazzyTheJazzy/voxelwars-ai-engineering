# Cycle 14 M5a design verification, round 2 (workflow wf_24b547c5-e09, 2026-09-30)

Three verifiers reviewed the PATCHED architecture (round-1 patch list applied). The architect folded all 30 findings in R2 (roblox-architect-r2.md, 64 patches M1-M64). The Game Master applied R2 mechanically (64/64, each FIND once), re-ran the table and fence check (0 problems), confirmed the header markers and ARCHITECTURE COMPLETE, and read the ten M5a drill chunks for syntax.

## code-vs-mirror: VERDICT NEEDS FIXES (1 issues)

1. [LOW] architecture.patched.md 6015 and 6019 (ShipRegistry CHANGE d, the init berth-order loop); the claim at 5850 ("Every code line below fits in 100 columns"). After the patch these are src ShipRegistry.luau lines 307 and 311 (scratch copy r2/code/src/ServerScriptService/Services/ShipRegistry.luau).: Two warn() lines sit at 4 tabs of indent, which is 16 columns. They measure 102 and 103 columns, over StyLua's column_width 100. I applied every patch to scratch copies and ran the repo's vendored stylua.exe --check against gamemaster/stylua.toml. It exits 1 on ShipRegistry.luau and on no other file. Two things follow. The doc's claim at line 5850 that every code line fits in 100 columns is false. And the step 'Run stylua --check on the 8 files' fails, which mirror-gate reports as an F1 finding (low severity, non-blocking). Every other new line fits, and Selene is clean on all 8 files.
   FIX: In ShipRegistry CHANGE d, replace the two warn lines with StyLua's own output. The message text does not change:
		for _, index in order do
			if index % 1 ~= 0 or index < 1 or index > Balance.World.BerthCount or seen[index] then
				warn(
					"ShipRegistry: bad or repeated berth " .. tostring(index) .. " in a berth order"
				)
			end
			seen[index] = true
			if not findShipPivot(index) then
				warn(
					"ShipRegistry: Berth"
						.. index
						.. " has no Berth-tagged Bollard with a ShipPivot"
				)
			end
		end
With this change, stylua --check passes on all 8 files.

Verified:
- Anchors: I applied every block under Script Modifications 'Cycle 14' with exact-string replacement (script: r2/code/apply.js, output: r2/code/src/). All 36 anchors exist exactly once in mirror 13b and none edits the wrong place. Anchors: Balance x4 (OpenSeaBounds :36-43, World :88-90, Server :493-495, Dev comment :637-638); ShipRegistry x13 (header 7-8, RunService/ShipMath/SAFE_ZONE_TAG insert points, _preparingListeners declaration, serverMode :85-88, init first line, :285-292, :298, spawnFor comment, step 1, preferred branch, :360 loop, after berthPivot); Main x6 (header, DATA_STATE_LOADING, step 4 :120-121, devRespawn :371-375, 'return devRespawn(target)', the Cargo-family closing end at :465); ShipController publishMotion :105-109; CannonService x5 (HORIZONTAL, after inSparring, :152, :208, :211); AiShipService's deferred thread; HudController x5 (CANNON InSparringOnlyAttribute, CannonHud.inSparring :305, _cannon inSparring = false, :1409 'and not _cannon.inSparring then', refreshInSparring). The Main Mode branch is inserted as a sibling elseif of the Cargo family, after that branch's final return, which is valid Luau.
- Parsing and lint: StyLua (vendored T-Interactive/pipeline/vendor/stylua.exe, repo stylua.toml) parses all 8 patched files, and only the 2 ShipRegistry lines are off-format. Selene (vendored, std roblox) finds nothing on all 8. Compiling MatchmakingRules with loadstring in Studio Edit returns a function and no error.
- Top-level locals (mirror -> patched): Main 61->67, ShipRegistry 54->59, CannonService 41->43, ShipController 27->27, AiShipService 67->67, HudController 164->164 (mode and fireZone are locals inside the function), MatchmakingRules 4, Balance 5->5. Every file is far below 200, and the counts match the doc's figures.
- Names, types and Balance keys under --!strict: MatchmakingRules requires nothing, and ModeFacts takes all six fields as unknown. Main reads Balance.Server.OpenSeaEnabled, Balance.Dev.StudioServerMode and Balance.World.BerthCount; ShipRegistry reads HarborBerthOrder, OpenSeaBerthOrder, BerthCount and DefaultServerMode. All are defined exactly as the patched Balance defines them. A Studio-wide source scan of all 38 scripts shows World.BerthOrder is read only by Balance and ShipRegistry, so removing it is safe. ShipMath requires only Balance, so adding it to ShipRegistry creates no require cycle. RunService is new to ShipRegistry and does not shadow anything. countPlayerShips, BERTH_TAG, OPEN_SEA_MODE and findShipPivot are all in scope where the new code uses them. The type(x)=='number' refinements plus casts in devRespawn and the Mode branch type-check.
- Mode fixed at boot: Main step 4 sets ServerMode before any require of a service. ShipRegistry.init is the first init (Main:168) and caches _bootMode. No module calls serverMode() at require time. Every server reader goes through ShipRegistry.serverMode(): ShipController, BoardingService, CannonService, AiShipService, ChartService and ShipwrightService. No server script reads the attribute directly. The freeze handler writes only when the value differs, so it cannot loop. HudController is the only client reader, and it reads the replica the handler repairs.
- Live stays Harbor: on a live server Main passes devMode = nil (IsStudio false), and modeFor ignores devMode outside Studio. A reserved server returns Harbor ('Reserved'). Any openSeaEnabled other than exactly true returns Harbor ('Disabled'). Dev.StudioServerMode is read only under isStudio. Studio Edit has no DevServerMode attribute today.
- DevHooks Mode and Respawn: the BindableFunction exists only under RunService:IsStudio() in ServerStorage, which no client can reach. ShipRegistry.devState also errors outside Studio. devRespawn validates the berth before the despawn and refuses NaN and ±inf. A berth outside the mode's order falls back to the first free berth.
- Berths: HarborBerthOrder {1,2,3,4} keeps a solo player (and players 1-4) on Berth1-4, exactly as before. A sink respawn's held berth comes from the same order, so it is honoured. Init checks the Berth tag count against 8 in both modes (Studio has 4 today; the world build lands with the Balance change). The OpenSea order has 8 entries, no repeats, all in 1..8. GuideView (Berth<N> under HarborCove, which matches the layout), CourseService.laneExitPoint (berthPivot) and HudController's berth prompt filter are all generic in the berth index. No code loops over a hard-coded 4. Berth5-8 BoardPrompts are OwnerOnly: the HUD hides them and the server refuses them for any harbor ship.
- Cannon zone: in Harbor, inCannonZone and the HUD's fireZone reduce exactly to inSparring, so the M2 fight and the practice ship are unchanged. In OpenSea, Fire and CannonPrompt require the HullRoot outside every SafeZone. ShipMath.inBox covers HarborSafeZone's y -48..152, which includes a DevHooks (x,0,z) point. InSafeZone is written only for player ships in OpenSea, from attach onward. HullService rule 3 keeps a player's ball harmless to player ships.
- The practice ship is suppressed only when the cached mode is not Harbor. scheduleRespawn and respawnAtDuelPoint run only after an AI ship already existed.
- Buoy collision: no code depends on it. GuideView's pin rule is decided by low speed with sail set, and the buoys only choose the turn side. ProjectileService rays still see buoys because CanQuery stays true. CourseService gates use GateTrigger inBox. The pier-avoid overboard rule picks the nearest bollard: from Berth2's ship pivot, Berth2's own bollard is 15 studs away and Berth5's is about 46 (PierAvoidStuds is 40).
- The Pier2/3 guide trail crossing water in a harbor is already logged as 'LOW [cycle 14]: Pier2/3 in a harbor' (known issues, ~13432), so it is not reported again. PlayerSchema and the other files on the byte-identical list are not touched by any patch.

## world-and-drills: VERDICT NEEDS FIXES (14 issues)

1. [MEDIUM] patched 10696-10700 (O5a/O5b) and 13371-13384 (Force-hold chunk): O5a's force-hold sets CannonPort1's CannonPrompt.Enabled = true and never restores it. HudController.applyFilter (HudController.client.luau:1450-1461) re-enables only prompts it hid and runs only on a zone change, so CannonPort1 stays Enabled. O5b's check 'the prompt read shows CannonPort1=true (the filter follows InSafeZone)' therefore passes even if fireZone or the InSafeZone filter is broken. O5b's 'hold with InputHoldBegin/End and no force' also has no chunk to run.
   FIX: Replace the Force-hold chunk with:
```lua
local lp = game:GetService("Players").LocalPlayer
local FORCE = true -- O5a; set false for O5b's plain hold
local prompt
for _, d in workspace.Ships["Ship_" .. lp.UserId].CannonPort1:GetDescendants() do
	if d:IsA("ProximityPrompt") and d.Name == "CannonPrompt" then prompt = d end
end
local was = prompt.Enabled
if FORCE then prompt.Enabled = true end
prompt:InputHoldBegin()
task.wait(prompt.HoldDuration + 0.1)
prompt:InputHoldEnd()
if FORCE then prompt.Enabled = was end -- leave the HUD filter's state untouched
return "was=" .. tostring(was)
```
In O5a, after "Run the force-hold", add: "It returns `was=false`."
In O5b, replace "the prompt read shows `CannonPort1=true` (the filter follows InSafeZone). Hold the prompt with InputHoldBegin/End and no force:" with: "the prompt read shows all four `=true` (the filter follows InSafeZone). Then run the force-hold chunk with `FORCE = false`: it returns `was=true`, and"
2. [MEDIUM] patched 10518-10588 (W1 chunk and its Expect line); World Layout 5325-5369: W1 proves the Berth5-8 pivots, the apron, the steps and stubs, and the lanes. It proves the other new pieces only through the total parts=306. A Pier2 or Pier3 section, a LampPost5-8 or a BeachUnderPier2/3 moved by the wrong dx, or left Anchored false, CanTouch true or without its LampLight, still reads parts=306 | … | lanes=clear. Playtester Test 4 counts PierSections but checks no positions. Checked read-only today: the clone sources (Pier.PierSection07..12 at pivots (0,0,178..238), LampPost1/2 at (∓11,4,238), BeachUnderPier (24,51,6) at (0,-22.5,244)) are exactly as the offsets assume.
   FIX: In W1, insert this block just before `local params = OverlapParams.new()` (it compiles in Studio; on today's build it reads `new=0 loose=0 | placed=Pier2:count,…`):
```lua
local newParts, loose = 0, 0
local function scan(root: Instance?)
	if not root then return end
	local list = root:GetDescendants()
	table.insert(list, root)
	for _, d in list do
		if d:IsA("BasePart") then
			newParts += 1
			if not d.Anchored or d.CanTouch then loose += 1 end
		end
	end
end
for _, name in { "Pier2", "Pier3", "HarborSafeZone", "Berth5", "Berth6", "Berth7", "Berth8", "LampPost5", "LampPost6", "LampPost7", "LampPost8" } do
	scan(cove:FindFirstChild(name))
end
for _, name in { "BeachUnderPier2", "BeachUnderPier3", "ShoreStubWest1", "ShoreStubWest2", "ShoreStubWest3", "ShoreStubEast1", "ShoreStubEast2", "ShoreStubEast3" } do
	scan(shore:FindFirstChild(name))
end
table.insert(out, string.format("new=%d loose=%d", newParts, loose))
local placeBad = {}
for _, spec in { { "Pier2", 80 }, { "Pier3", -80 } } do
	local folder = cove:FindFirstChild(spec[1])
	if not folder or #folder:GetChildren() ~= 6 then table.insert(placeBad, spec[1] .. ":count") end
	for k = 1, 6 do
		local s = folder and folder:FindFirstChild(string.format("PierSection%02d", k))
		local want = Vector3.new(spec[2], 0, 178 + 12 * (k - 1))
		if not (s and s:IsA("Model") and (s:GetPivot().Position - want).Magnitude < 0.01) then
			table.insert(placeBad, spec[1] .. "." .. k)
		end
	end
end
for _, spec in { { 5, 69 }, { 6, 91 }, { 7, -69 }, { 8, -91 } } do
	local l = cove:FindFirstChild("LampPost" .. spec[1])
	if not (l and l:IsA("Model") and (l:GetPivot().Position - Vector3.new(spec[2], 4, 238)).Magnitude < 0.01 and l:FindFirstChild("LampLight", true)) then
		table.insert(placeBad, "LampPost" .. spec[1])
	end
end
for _, spec in { { 2, 80 }, { 3, -80 } } do
	local b = shore:FindFirstChild("BeachUnderPier" .. spec[1])
	if not (b and b:IsA("BasePart") and b.Size == Vector3.new(24, 51, 6) and (b.Position - Vector3.new(spec[2], -22.5, 244)).Magnitude < 0.01) then
		table.insert(placeBad, "BeachUnderPier" .. spec[1])
	end
end
table.insert(out, "placed=" .. (if #placeBad == 0 then "ok" else table.concat(placeBad, ",")))
```
Change the Expect line (10586), and the step-3 and step-8 references to it, to: `parts=306 | Berth=8 Gangplank=8 Interactable=21 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | berths=ok | courseBuoysColliding=0 | safe=true | steps West1=-130,20/-40,4 West2=-130,20/-40,4 West3=-130,20/-40,4 East1=130,20/40,4 East2=130,20/40,4 East3=130,20/40,4 | new=85 loose=0 | placed=ok | lanes=clear`. Add to the bullets after it: "`placed=` names a misplaced piece; `loose` above 0 is a world-builder miss (Anchored false or CanTouch true on a new part)."
3. [MEDIUM] patched 13277 (Open Sea walkthrough Setup) and 10733 (Build Order 7b): The computer-player starts and stops its own play session (cycle 13's render gate: the hold stops after the call 'reports PLAY SESSION STOPPED: yes'). So "whoever started the session runs the ball watcher (Server)" hands the computer-player a Server-side write: a ServerStorage attribute plus a ChildAdded connection. Its rule is read-only apart from play input and the named transports. As written, the agent may refuse the watcher or run it unsure whether it is allowed, and the proof (ballsFired) depends on it.
   FIX: Replace line 13277 with: "- right after join, before step 1, the computer-player runs the ball watcher (Server) once and expects `watching 0`. It is a designed drill instrument and the only non-input chunk in this call apart from the steering chunk. It writes only the ServerStorage attribute `DrillBalls` and one ChildAdded connection in the play datamodel, and stopping play discards both;". In 10733, after "clears both after `PLAY SESSION STOPPED: yes`", add: "The call's prompt names the ball watcher as the computer-player's one permitted instrument write."
4. [LOW] patched 10731, 11249, 13405 (pin-read triage); Shore table 4910: The new ShoreStubWest/East1..3 sit at |x| 38..42, 1 stud outside the Berth1/2 lanes (|x| 13..37). The old shore steps started at |x| 40, 3 studs out. A ship at the tutorial berth that yaws before it moves swings its stern toward a stub, and ShoreStub*3 (z 232..236) sits beside the stern (z <= 236). The triage makes a course-buoy name HIGH but sends a stub or step name to the architect "as a note". A cycle-14 geometry regression on the kid tutorial path would then be only a note.
   FIX: In all three places, replace "A course-buoy name in its output is HIGH for the world-builder; any other name goes to the architect as a note." with: "A course-buoy name in its output is HIGH for the world-builder. A ShoreStub or ShoreStep name is HIGH for the architect (cycle-14 geometry beside the Berth1/2 and Berth6/8 lanes). Any other name goes to the architect as a note."
5. [LOW] patched 10729-10730, 10890, 13428 (call H as buoy proof): Call H is a regression. On the current build Berth1's lane is already clear of every buoy (read-only sweep: lanes 1-4 empty), and a pin on a passed buoy is rare, so recoveries=0 can read the same before and after the change. Only W1's courseBuoysColliding=0 (16 today) tells the two builds apart. The text calls call H the proof.
   FIX: 10729 and 10890: "It proves the course with non-colliding buoys" → "It is the regression for the course with non-colliding buoys (W1's courseBuoysColliding=0 is the proof of the change)". 13428: "Proof: call H, with `recoveries=0` …" → "Proof: W1 `courseBuoysColliding=0`; regression: call H, with `recoveries=0` and the pin read on any recovery."
6. [LOW] patched 10678 and 10738 (helpers lifecycle): The M5a block installs the helpers at 4b but never says when they come out. The step-8 D0 re-run expects helpers=false, which holds only after scripts/Uninstall.luau (CLAUDE.md step 8), so the order is left implicit.
   FIX: 10678: after "verify that `ServerStorage.AgentHelpers` holds both modules" add "They stay installed through step 7 (playtester Test 8, calls H and O)." 10738: "re-run D0:" → "run scripts/Uninstall.luau (Edit), then re-run D0:".
7. [LOW] patched 4680 and 13427: "CanQuery true (raycasts still see them)" is only half true. ProjectileService's cast sets RespectCanCollide = true (ProjectileService.luau:184), and so does DeckFollow (DeckFollow.client.luau:52), so from cycle 14 cannonballs pass through course buoys. Plain raycasts and spatial queries still see them.
   FIX: 4680: "CanCollide false, CanQuery true (spatial queries and plain raycasts still see them; ProjectileService's and DeckFollow's casts respect CanCollide, so cannonballs pass through)." 13427: "…The GateTriggers still count gates; spatial queries still see the buoys, and cannonballs pass through them."
8. [LOW] patched 4631 (Streaming): Stale count: Shore goes from 30 to 38 parts in cycle 14 (BeachUnderPier2/3 and the six stubs are parented to the Persistent Shore model), but the Streaming line still says 35 Persistent parts.
   FIX: "- `Workspace.Map.Shore` (a Model) and `HarborCove.Lighthouse` are `Persistent`: 43 parts from cycle 14 (Shore 38 including ShoreCamera, 30 before; Lighthouse 5)."
9. [LOW] patched 10769 (step-8 decisions.md) and 1256: In architecture.md, "Rejected: listed in this report's DECISION SUMMARY" has no referent: the DECISION SUMMARY lives in the architect's report, not in this document. The Game Master could leave the decisions.md entry empty.
   FIX: 10769: "- Rejected (with reasons from gamemaster/reports/cycle-014/roblox-architect.md, DECISION SUMMARY): floating the rack on an open-sea sink; avatar knockback; reusing the pickup order for the grab (originUserId stays the victim's); releasing the lock before a teleport; tagging the BankZone as the SafeZone; a runtime SetServerMode DevHook; routing as the first slice."
10. [LOW] patched 10744-10756 (step-8 next_planned): The step-8 list does not say what happens to the open next_planned row "Doc sync (architect, cycle 13 follow-ups): …" (state.json next_planned[14]). M5a folds none of it; the cycle-13 ROLLBACK text at 10465 is still the old form. The Game Master has to guess whether to keep it.
   FIX: Add under **next_planned:** "- Keep the \"Doc sync (architect, cycle 13 follow-ups)\" row unchanged: M5a folds none of it."
11. [LOW] patched 10696 (O5 transport): "Then, aboard, run AgentControl.teleport(…)" is ambiguous. O3 ends with the character on the pier, not aboard, and nothing between O3 and O5 boards. CannonService.onCannonPrompt needs no AboardShipId, only reach, so the teleport itself is the boarding.
   FIX: "Then, from the pier (not seated), run `AgentControl.teleport(\"<name>\", hull.CFrame:PointToWorldSpace(Vector3.new(-5.5, 8, -5)))`, the CannonPort1 stand point on your Berth1 ship (4 studs from its CannonSeat, inside the prompt's 8-stud reach). This is a reported transport and also the boarding."
12. [LOW] patched 5325-5336 (HarborCove and Shore additions): The text says "Pier1" throughout, but no instance has that name: the existing pier is the Folder `Workspace.Map.HarborCove.Pier` (read today). A world-builder could rename it to Pier1, which would break the playtester's and GuideTrailRules' PierSection reads.
   FIX: After "Built in cycle 14: …306." add: "- \"Pier1\" in this document is the existing Folder `HarborCove.Pier` (PierSection01..12); it keeps its name."
13. [LOW] patched 5359 and 10507 (stub construction): The stubs are the only new Parts that are not clones. The spec gives size, centre, colour and material, but not Anchored, CanCollide or CastShadow, and no build recipe.
   FIX: 5359: "- The shore steps narrow (Size and CFrame writes only), and six stubs are added (Shore block, key objects). Each stub is a clone of the same-numbered ShoreStep, taken before the resize and then given its own Size, CFrame and name, so it keeps Anchored, CanCollide true, CanQuery true, CanTouch false, SmoothPlastic and #E8D39A. 6 new parts."
14. [LOW] patched 7762, 7764, 7768 (Scripts Detail, ShipRegistry): After cycle 14, Scripts Detail still says ShipRegistry uses `World.BerthOrder` and `#World.BerthOrder`, although Balance removes it and M2 and Test 6 assert it is nil.
   FIX: 7762: "Step 1 takes the first free berth in the mode's order (`World.HarborBerthOrder` or `World.OpenSeaBerthOrder`, cycle 14)." 7764: "The init check reads `World.BerthCount` and both berth orders (cycle 14)." 7768: replace "Balance.World.BerthOrder" with "Balance.World.HarborBerthOrder, Balance.World.OpenSeaBerthOrder [cycle 14]".

Verified:
- Studio Edit read (c87ff585): D0 as written prints exactly `parts=221 prompts=24 | Berth=4 Gangplank=4 Interactable=17 SafeZone=0 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false`. ServerStorage has no attributes; 38 scripts, 7 remotes, no MatchmakingRules; Players.MaxPlayers 60.
- Zone part counts: HarborCove 107, Shore 30, BuoyCourse 27, SparringWaters 3, TreasureIsle 54, 0 outside Map (221). Adds: Pier2 18 + Pier3 18 + Berth5-8 28 + LampPost5-8 12 + HarborSafeZone 1 = 77, and Shore 2 + 6 = 8, so 85 and 306. prompts 24+4 = 28 and Interactable 17+4 = 21 are exact (Berth models carry only BoardPrompt; lamps and piers carry none).
- Pier.PierSection07..12: Models with pivots (0,0,178..238) step 12; unions Deck 24x1x12, PilingPort/Starboard 2x9x2 at x ±11; CanTouch false, no tags. With dx ±80 the decks sit at x 68..92 and -92..-68, z 172..244, top 4.
- Berth1/2 match the table: ShipPivot (∓25,0,200), Bollard (∓10,5,192) cc=false cq=true, tags Berth+Interactable, BerthIndex, InteractKind Board, BoardPrompt '⚓ Board' OwnerOnly true, dist 10; Gangplank (∓11.5,4.5,200) 6x1x8 group Gangplanks, tag Gangplank; GangplankTrim cc=false; BollardTrim 3x3x3 cc=true; BerthSign Board/Post cc=false; BerthGui Face Right on Berth1/3, Left on Berth2/4; labels '1'-'4'. Berth5-8 pivots, bollard, plank and sign x, and faces in the table are the correct ±80 shifts, and each sign faces its own pier's centreline.
- LampPost1-4: pivots (∓11,4,238)/(∓11,4,124); Post 2x5x2, LanternFrame, Lamp and LampLight. LampPost5-8 at (69/91/-69/-91,4,238) land on the new decks.
- Shore: ShoreStepWest/East1..3 are (100,51|50|49,4) at (∓90,-22.5|-23|-23.5,242|238|234), so the ROLLBACK restore values are exact. BeachUnderPier (24,51,6) at (0,-22.5,244). BeachMain x -140..140 from z 244. Arm ledges x ±(132..140).
- BuoyCourse: 16 Float/Lamp parts, all cc=true cq=true today (so W1 prints courseBuoysColliding=16 now). Flags and GateTriggers are already non-colliding.
- Lane sweep run read-only on today's world with W1's box and filters: lanes 1-4 clear. Lanes 5-8 hit only the Gate1/Gate2/FinishGate buoys and ShoreStep2/3 (touching faces count). Both clear with the specified changes, and every new piece keeps at least 1 stud from the lanes (Pier2/3 pilings at 68-70/90-92, stubs at 38-42, steps from 120).
- HarborSafeZone (520,200,560) at (0,52,120) = x ±260, y -48..152, z -160..400. The O4 points give true at (0,200), (0,-150), (259,-159) and false at (0,-170), (-25,-300), (-360,-360) through ShipMath.inBox (3D, y 0 inside). The 12-degree reach of about 198 studs checks out, and the arms block low shots.
- M1: all 14 rows match modeFor as written; output '0 failed ' with a trailing space. M2: the Expect line matches the specified Balance. Both fail on today's build (module missing; HarborBerthOrder nil).
- Sessions H and O: DevHooks arg order Invoke(op, first, second) matches Main.server.luau:394. H2 prints 'Ship_<id> berth=1' after the change but a bare 'Ship_<id>' today. Respawn 9 and 0.5 print 'bad berth'. Mode and devState strings match H1/O1. The Sea snippet field order matches H3, O2, O3 and walkthrough step 1. The Cannon prompt read sorts CannonPort1/2 and CannonStarboard1/2 (all hold 0, dist 8). The CannonPort1 stand point is 4 studs from the seat. O6's freeze warn fires once.
- D0c: HudController compiles with loadstring plus 33 extra top-level locals and fails at plus 34 ('Out of local registers … 200').
- Every D0/W1/M1/M2/H1-H3/O1-O6/call-O pass line fails on today's build, except the designed regressions (D0 at step 0, H4, call H).
- Step-8 lists: next_planned rows 0, 10, 11 and row 6's 'per-player practice ships (M5)' exist verbatim in state.json. Six M5b-M5g rows. Buglist unchanged (open #46-#52). ROLLBACK range 716aa20..<last cycle-14 commit> starts at the first cycle-14 commit (716aa20 is HEAD). The Studio undo lists exactly the 85 parts, the six step restores, 16 CanCollide writes and MatchmakingRules. Stage rollback v158 is Aiden's call.
- Part Budget: the table sums to 2800 with reserve 210 (246 − 8 + 1 − 24 − 5). Runtime peaks 1,365 and 1,982 recompute exactly.

## document-executability: VERDICT NEEDS FIXES (15 issues)

1. [MEDIUM] patched 6015 and 6019 (Script Modifications, Cycle 14, ShipRegistry d); claim at 5850: Two new warn lines are wider than StyLua's 100 columns at their real depth: four tabs inside init > for order > for index > if. They measure 102 and 103. I wrapped the block in `function X.init()` and ran the vendored T-Interactive/pipeline/vendor/stylua.exe with gamemaster/stylua.toml: `--check` reports a diff on both lines. The mirror-gate would therefore raise F1 on ShipRegistry.luau, but step 3 expects 'no F1', and line 5850 claims that every code line fits. Every other cycle-14 code block passed stylua --check in context.
   FIX: 6015: `				warn("ShipRegistry: bad or repeated berth " .. tostring(index) .. " in an order")`
6019: `				warn("ShipRegistry: Berth" .. index .. " has no Berth-tagged Bollard or ShipPivot")`
I ran the block with both lines replaced: stylua --check is CLEAN, and the lines measure 96 and 99 columns.
2. [MEDIUM] patched 1601, 1732, 1733, 1735, 1675-1677 (Scripts Detail Main/ShipRegistry), 2138-2139 (HudController), 2998 (AiShipService): The Scripts Detail entries still describe the pre-cycle-14 code and do not point to Script Modifications:
- Main step 4 still sets ServerMode from DefaultServerMode.
- ShipRegistry's init warns on `#World.BerthOrder` (the key is removed), and spawnFor still takes from `World.BerthOrder`.
- DevHooks Respawn has no berth argument, and there is no Mode op.
- The HudController filter still reads `_cannon.inSparring`.
- AiShipService still spawns practice ships in every mode.
The reviewer and the scripter will find two contradictory specs.
   FIX: 1601: `  4. Set the ReplicatedStorage attribute ServerMode. From cycle 14 it comes from MatchmakingRules.modeFor, is fixed for the server's life, and ServerModeReason records why (Script Modifications, "Cycle 14", Main c); before cycle 14 it was Balance.World.DefaultServerMode.`
1732: `... That count is 4 before cycle 14 and 8 from cycle 14 (M5a), in every ServerMode, because the map is the same place.`
1733: `  - [cycle 14] a bad, repeated or pivot-less index in World.HarborBerthOrder or World.OpenSeaBerthOrder, #OpenSeaBerthOrder ~= BerthCount, or no SafeZone-tagged Part (Script Modifications, "Cycle 14", ShipRegistry d).`
1735: `  1. Take the first free berth in the mode's order (World.HarborBerthOrder in Harbor, World.OpenSeaBerthOrder in OpenSea; cycle 14). A preferred berth is taken only when it is in that order. Each berth is a Berth-tagged Part, ...` (rest unchanged)
After 1677 add: `    - [cycle 14] "Respawn", playerName, berth?: berth must be a whole number in 1..World.BerthCount, else "bad berth", checked before the despawn. It is passed to spawnFor as the preferred berth, and the op returns "<ShipName> berth=<n>". "Mode" and "Mode", x, z are pure reads (Script Modifications, "Cycle 14", Main d-e).`
2138: `    - InSparringOnly == true (CannonPrompt, cycle 9 delta) hides a prompt unless _cannon.fireZone (cycle 14: inSparring in Harbor mode; your ship's InSafeZone == false in OpenSea). The server refuses CannonPrompt and Fire outside CannonService.inCannonZone.`
2139: replace `and the _cannon.inSparring edge` with `and the _cannon.inSparring or _cannon.fireZone edge`.
2998: `- **init.** After every init, task.defer spawns Ai.MaxShips ships with ShipRegistry.spawnAi("Sparring"), in Harbor mode only; from cycle 14 an open-sea server spawns none.`
3. [MEDIUM] patched 10697 and 10706 (Build Order step 4b, O5a/O5d): O5a's negative proof (`atCannon=false` after the force-hold) cannot tell a zone refusal from a dropped hold. The force-hold comes right after an AgentControl.teleport, and luau-notes #32 records that holds get dropped after AgentControl moves. O5c proves the Fire refusal durably, but the prompt refusal is proven only by O5a.
   FIX: Append to O5d (10706): `Then run the O5 teleport to the CannonPort1 stand point again, with the apron back at (0, 52, 120), and run the force-hold: after 2 s the Sea snippet still reads atCannon=false. O5b's plain hold seated you from this same point, so this refusal is the zone's.` Add to 10710: `a miss in O5d is HIGH for the luau-scripter.`
4. [MEDIUM] patched 1157, 4293, 5961 (comment), 7878, 10784; WAITING ON AIDEN 13896-13905; state.json waiting_on_aiden #30: 'live_publish can be asked only after that test passes' contradicts the open live_publish ask #30 for v158, which is already waiting on Aiden. The Game Master may not remove #30, and it cannot tell whether the rule suspends a Harbor-only build. The rule is meant for builds with the switch on.
   FIX: 1157: `   - live_publish of a build with the switch on can be asked only after that test passes. A build with the switch off (every build before M5g, v158 included) is Harbor-only, so the open live_publish ask (#30) stays valid for it, with the cycle-14 precondition Max Players <= 4.` In WAITING ON AIDEN, after the new entry, add: `- The open live_publish ask #30 (v158, Harbor-only) is unchanged; the Max Players <= 4 addendum above is its precondition.`
5. [MEDIUM] patched 10565-10566 and 10586 (W1); 10721 (playtester Test 4): W1 proves the berths, apron, steps, stubs and lanes. It does not check 32 of the 85 new parts: the Pier2/Pier3 sections and the LampPost5-8 positions. The only checks on BeachUnderPier2/3 are the total count and the lane sweep. A clone shifted by the wrong dx, or given the wrong name, would pass parts=306.
   FIX: Insert after 10565:
```
local extra = {}
for _, s in { { "Pier2", 80 }, { "Pier3", -80 } } do
	for k = 1, 6 do
		local f = cove:FindFirstChild(s[1])
		local sec = f and f:FindFirstChild(string.format("PierSection%02d", k))
		if not (sec and sec:IsA("Model") and (sec:GetPivot().Position - Vector3.new(s[2], 0, 166 + 12 * k)).Magnitude < 0.01) then table.insert(extra, s[1] .. "." .. k) end
	end
end
for name, pos in { LampPost5 = Vector3.new(69, 4, 238), LampPost6 = Vector3.new(91, 4, 238), LampPost7 = Vector3.new(-69, 4, 238), LampPost8 = Vector3.new(-91, 4, 238) } do
	local m = cove:FindFirstChild(name)
	if not (m and m:IsA("Model") and (m:GetPivot().Position - pos).Magnitude < 0.01 and m:FindFirstChild("LampLight", true)) then table.insert(extra, name) end
end
for name, x in { BeachUnderPier2 = 80, BeachUnderPier3 = -80 } do
	local p = shore:FindFirstChild(name)
	if not (p and p.Size == Vector3.new(24, 51, 6) and (p.Position - Vector3.new(x, -22.5, 244)).Magnitude < 0.01) then table.insert(extra, name) end
end
table.insert(out, "extra=" .. (if #extra == 0 then "ok" else table.concat(extra, ",")))
```
In 10586 insert ` | extra=ok` between `East3=130,20/40,4` and ` | lanes=clear`. In Test 4 (10721) add `the Pier2/Pier3 section pivots (±80, 0, 178..238), LampPost5-8 and BeachUnderPier2/3 (W1 extra=ok)`. The PierSection07-12 pivots at z 178..238 and the LampPost1/2 pivots at (∓11, 4, 238) were confirmed in Studio (Edit read).
6. [LOW] patched 4631 and 13485: The Persistent part count is stale. From cycle 14 the Shore Model (Persistent) holds 38 parts (4892, Part Budget 10806), so 43 parts are Persistent, not 35.
   FIX: 4631: `- Workspace.Map.Shore (a Model) and HarborCove.Lighthouse are Persistent: 43 parts from cycle 14 (Shore 38 including ShoreCamera, BeachUnderPier2/3 and the six stubs; Lighthouse 5); 35 before.`
13485: `    - Persistent streaming for only 43 parts (35 before cycle 14);`
7. [LOW] patched 13486, 13866, 5402, 10811: The reserve and the AI-ship counts are stale or contradict one another:
- 13486 and 13866 still say the reserve is 246. It is 210 from cycle 14.
- 5402, 10811 and 13486 say `Ai.MaxShips = 2 (M5)`. Config 4223 says 1, with M5f deciding a second, and from cycle 14 an open-sea server has no practice ship.
   FIX: 13486: `    - OpenSeaMaxShips = 8 with Pier1-3, Ai.MaxShips 1 (up to 2 if M5f's Convoy Day decides; budgeted at 2), and a 210 reserve (246 before cycle 14, 252 before cycle 12's ChartBoard and DigSpots, 254 before cycle 11's IsleLanding, 257 before cycle 9).`
13866: replace `including a 246 reserve (252 before cycle 12's ChartBoard and DigSpots, 254 before cycle 11)` with `including a 210 reserve (246 before cycle 14, 252 before cycle 12's ChartBoard and DigSpots, 254 before cycle 11)`.
5402 count cell: `0 in Edit; 1 at run time on a Harbor server (Ai.MaxShips 1; up to 2 if M5f decides Convoy Day); none on an open-sea server (cycle 14)`.
10811 notes: `2 x 180 (budgeted for Ai.MaxShips up to 2, M5f's Convoy Day decision; practice ships are Harbor-mode only from cycle 14; an AI ship carries no emblem, so 179 fits)`.
8. [LOW] patched 13528: The Risk 'harbor lanes' line still names the removed `World.BerthOrder` and says Harbor servers are solo. That contradicts 13420: every live server is a 4-berth Harbor, and a 5th player gets HarborFull.
   FIX: `  - World.HarborBerthOrder fills 1, 2, 3, 4 on a Harbor server (every live server until M5g; up to 4 players, Pier1 only), and World.OpenSeaBerthOrder fills 1, 2, 5, 6, 7, 8, 3, 4 (cycle 14), so up to 6 open-sea ships share no lane.`
9. [LOW] patched 4927 and 13634: 4927 still gives HarborBounds as z -860..360. It has been -900 since cycle 11, and since cycle 14 OpenSeaBounds equals these values. 13634 describes OpenSeaBounds as it will be from M5e as if it were already current.
   FIX: 4927: `  - HarborBounds (x ±560, z -900..360 from cycle 11, and z ≤ 160 beyond |x| 260) ...`
13634: `  - M5e: OpenSeaBounds sits 200 studs inside the M5e walls on the west, east and north, and uses the same south cap. Until M5e (from cycle 14) it equals HarborBounds.`
10. [LOW] patched 257 (Voxel re-spec, cycle 3) and 54 (header): Two stale statements:
- The cycle-3 plan line still reads as the M5 plan: 'shore steps shrink to x ±(118..140), and the BankZone widens to 260'. Cycle 14 decided ±(120..140) plus stubs, and a separate HarborSafeZone, with the BankZone unchanged.
- The header's 'No web check was run this cycle.' (the cycle-11 sentence) now contradicts cycle 14's online re-check, which the same line reports.
   FIX: 257: `  - The shore steps shrink to x ±(118..140), and the BankZone widens to 260. (Superseded in cycle 14: steps x ±(120..140) plus six stubs; the BankZone keeps its box and the separate HarborSafeZone is the safe water.)`
54: replace `No web check was run this cycle. Cycle 12` with `No web check was run in cycle 11. Cycle 12`.
11. [LOW] patched 1440-1441, 1478-1480, 4281, 4288, 4290; Tags rows 5401-5409 (+M5): Several rows for later slices still carry a bare [M5] label, so they read as current or ambiguous. In Data Flow, Crew_Splash is [M5c], but the Remotes tree lists it as [M5]. Voyage_Request is [M5b] but shares a [M5] cooldown row with the crew remotes.
   FIX: 1440: `[M5d]`; 1441: `[M5c]`; 1478-1479: `[M5d]`; 1480: `[M5c]`. Split 4281 into `RemoteCooldowns.Voyage_Request [M5b] | number | 2 | RateLimiter (MatchmakingService)` and `RemoteCooldowns.Crew_Invite / Crew_Respond [M5d] | 1 / 0.5` and `RemoteCooldowns.Crew_Splash [M5c] | 0.3`. 4288 and 4290: `[M5c]`. In the Tags table, change `(+Outposts M5)`, `(+isles M5)` and `+1 at M5` to M5e.
12. [LOW] mirror ServerScriptService/Services/CannonService.luau:79-80, StarterGui/ShipHud/HudController.client.luau:1786-1787 (Script Modifications CannonService and HudController, patched ~6195-6207 and ~6258): The patch keeps `inSparring` as the Harbor-mode zone. Two as-built comments still say it is replaced by M5's SafeZone rules, and that the edge refreshes 'the InSparringOnly filter'. Both are false after cycle 14.
   FIX: CannonService, add to the change list: `the inSparring comment (:79-80) becomes: -- The ship's HullRoot within Sparring.RadiusStuds (flat) of Sparring.Center: the Harbor-mode / -- cannon zone (inCannonZone). No cannon fire over the berths where new players spawn.` HudController, add: `the comment above refreshInSparring (:1786-1787) becomes: -- [M2] Your ship inside SparringWaters (flat distance), and [cycle 14] the InSparringOnly / -- filter's fireZone: either edge refreshes the GateArrow and refilters.`
13. [LOW] patched 10727-10731 (Build Order 7a) and 13277 (walkthrough O setup): Subagents see only their prompt. Call H relies on the pin read and call O on the ball watcher, but both snippets live in the M5a walkthrough section. Call H is 'cycle 13's call 3', so nothing tells the Game Master to pass the pin read. The call-O setup says 'whoever started the session' will run the watcher, and that is the computer-player.
   FIX: After 10731 add: `       - The Game Master passes the pin read (Open Sea foundations walkthrough) verbatim in call H's prompt.` 13277: `- right after join, before step 1, the computer-player (which starts the session) runs the ball watcher (Server) once and reports its "watching 0" line;`
14. [LOW] patched 10716-10726 (playtester manifest): The manifest gives expectations for Tests 1, 3, 4, 6 and 8 only. Tests 2 (script substance), 5 (UI) and 7 (performance/content) have none, so the playtester has to guess.
   FIX: Add: `     - **Test 2:** MatchmakingRules holds modeFor, with no require, engine call or yield; the 7 changed scripts keep --!strict, with no TODO or deprecated wait/spawn.` `     - **Test 5:** UI unchanged: no new ScreenGui, button, label or TextBox.` `     - **Test 7:** 306 Workspace parts, under the 320 slice; Content and the kid-safety greps unchanged; no new text channel.`
15. [LOW] patched 5364 (HarborSafeZone block): The claim 'an open-sea ship cannot fire over the berths from outside the zone' holds only at the north edge. Beyond the arms (|x| > 260) HarborBounds allows ships up to z 160 (OutsideArmsMaxZ). A ship at about (265, 0, 150) is outside the apron and about 156 studs from Berth6's lane, which is inside the 198-stud reach. There, only the arm rock and grass (tops 16 and 20) shield the berths. This is harmless in M5a, because no player-ship damage exists yet.
   FIX: Append to 5364: ` This holds at the north edge. On the east and west edges (x ±260) a ship beyond the arms may sit at z ≤ 160, within reach of Berth6/Berth8, and only the cove arms (tops 16/20) shield the berths; M5c, which adds player-ship damage, re-proves this or widens the apron's sides.`

Verified:
- check_md.py on a scratch copy (r2/chk/architecture.patched.md): problems: 0.
- All markers are present:
- the header '# Hold Fast — Architecture Document' (line 1);
- HOOK:, ORIGINALITY CHECK: PASS (with the Sea of Pirates row), CONTENT LABEL TARGET: Minimal and KITS USED: none;
- PART BUDGET: 2800 (under 5000);
- a remotes table with validation in every row;
- world positions and sizes in studs;
- the M5a PLAY-TEST WALKTHROUGH, whose proof is ServerStorage.DrillBalls/ballsFired with atCannon=true and inSafe=false;
- ARCHITECTURE COMPLETE as the last line (14043).
- Studio (Edit, read-only; c87ff585…) confirms D0's start state exactly: parts=221 prompts=24 | Berth=4 Gangplank=4 Interactable=17 SafeZone=0 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false. Players.MaxPlayers is 60.
- Studio confirms the geometry the clone rule depends on:
- PierSection01-12 pivots at (0,0,106+12(k-1)), 3 parts each, so Pier2 = sections 07-12 at z 178..238 +80;
- LampPost1-4 at (∓11,4,238/124);
- Berth1-4 ShipPivots at (∓25,0,200/110), 7 parts each, with BerthGui Face Right/Left and labels 1-4;
- ShoreStep sizes (100,51|50|49,4) at ∓90 (so the ROLLBACK line is correct);
- BeachUnderPier (24,51,6) at (0,-22.5,244);
- the Sloop HullRoot is at its pivot, so pos=55,200 and pos=-105,200 are right;
- course buoys: 8 Float and 8 Lamp colliding and queryable, everything else non-colliding (16 writes);
- CannonPrompt HoldDuration 0 on CannonPort1.CannonSeat;
- TreasureIsle x -450..-310, clear of every lane.
- Before the build, the Berth5-8 and stub footprints hit only the old ShoreSteps, which the narrowing removes. Pier2/3 touch only BeachMain at z 244.
- Part arithmetic:
- the Part Budget table sums to 2800;
- 221+85=306;
- the HarborCove additions row is 5+1+2+77+5=90;
- the runtime peaks are 1,365 and 1,982;
- the reserve goes 246→210 = Shore +8, additions −1, isle chests +24, walls +5.
- Script counts: the mirror has 38 scripts. 7 changed + 31 byte-identical = 38, and 39 with MatchmakingRules. The top-level local counts match the mirror: Main 61, ShipRegistry 54, CannonService 41, ShipController 27, AiShipService 67. The +6/+5/+2 deltas match the patch.
- The line anchors cited in Script Modifications match the mirror:
- Main 120-121 step 4, 371-375 devRespawn, and the Cargo-family elseif end;
- ShipRegistry 7-8, 85-88, 276-292, 360;
- CannonService 152, 198, 208, 211;
- AiShipService 32, 345, 658-665;
- HudController 283, 305, 328, 975, 1409, 1789-1803;
- ShipController 19, 105-109; publishMotion runs at AttributeHz in every state, so InSafeZone updates while anchored.
- Every cycle-14 code block parses and formats under the vendored stylua.exe with gamemaster/stylua.toml, checked in context, except the two ShipRegistry warn lines (issue 1).
- MatchmakingRules.modeFor, traced by hand through all 14 drill-M1 rows, gives the expected (mode, reason) each time. Row 7 is the stray-devMode live case.
- No circular require: ShipRegistry gains ShipMath, which requires only Balance. ShipController, CannonService and AiShipService already require ShipRegistry.
- Only ShipRegistry reads World.BerthOrder (mirror grep). Every other ServerMode reader goes through ShipRegistry.serverMode(): BoardingService, ChartService, ShipwrightService, AiShipService, ShipController. The boot cache therefore covers them.
- Consistency checks that pass:
- the header, changelog, Script Modifications, Config and Tags agree on BerthCount 8 and both berth orders;
- OpenSeaBounds equals HarborBounds;
- HarborSafeZone is (520,200,560) at (0,52,120), SafeZone only, not a BankZone;
- InSafeZone is OpenSea only;
- Interactable is 21, prompts 24→28;
- 0 remotes and a byte-identical PlayerSchema;
- OpenSeaEnabled is false, with the M5g order;
- WAITING ON AIDEN matches the DECISION SUMMARY.
- The next_planned rows that step 8 drops or rewrites exist verbatim in state.json: row 0 'M5 Open Sea: StealService with releasePart…', row 10 'M5: per-isle charts…', row 11 'M5: AI patrol avoidance (bug #29)…', and row 6 '…per-player practice ships (M5).'
- The W1 lane sweep geometry clears for all 8 berths once the buoys stop colliding. Pier2/3 pilings sit 1 stud outside the Berth5-8 lanes, and the stubs sit 1 stud clear of both neighbouring lanes. O4's six points give the stated inSafe values under the apron's x ±260, z -160..400 box.

