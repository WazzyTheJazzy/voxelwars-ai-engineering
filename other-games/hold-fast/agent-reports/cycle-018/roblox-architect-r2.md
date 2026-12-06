=== CYCLE 18 PATCHES R2 ===

### M1 — Header: StealView's dark gate waits for game.Loaded first (F34)
<<<<<<< FIND
- StealView returns before any wait, connection, bind or GUI write, and its three GuiObjects stay hidden.
=======
- StealView waits only for `game.Loaded`, then returns before any other wait, connection, bind or GUI write unless ServerMode is "OpenSea", and its three GuiObjects stay hidden.
>>>>>>> REPLACE

### M2 — PART BUDGET: an R15 rig is 16 parts (F33)
<<<<<<< FIND
an R15 of about 15 parts, or a 1-part fallback rig
=======
an R15 of 16 parts (15 body parts and HumanoidRootPart), or a 1-part fallback rig
>>>>>>> REPLACE

### M3 — Changelog: the lead point applies only to a player aboard his own ship (F26)
<<<<<<< FIND
each root plus its deck's velocity × `Boarding.LagLeadSeconds`. A victim on a moving deck is then not refused because the server's copy of a root lags. A Studio dummy has no lead.
=======
each root plus, for a player aboard his own ship (AboardShipId, server-written), that ship's velocity at the root × `Boarding.LagLeadSeconds`. A player on another ship's deck, a swimmer and the Studio dummy get no lead, because AboardShipId names only your own ship. A victim on his own moving deck is then not refused because the server's copy of a root lags.
>>>>>>> REPLACE

### M4 — Changelog: shots at a graced ship do nothing and give no feedback (F7)
<<<<<<< FIND
So a graced player never deals hits while immune, and nobody's "shots do nothing".
=======
So a graced player never deals hits while immune. Shots at a graced ship do nothing, with no feedback, for up to `Steal.RespawnGraceSeconds`. L14 decides whether that needs a cue.
>>>>>>> REPLACE

### M5 — Changelog: "never refused" overstates the floor (F6)
<<<<<<< FIND
That is the fastest an honest body moves (walking on a sailing deck), so an honest kid is never refused.
=======
That is the fastest an honest body moves (walking on a sailing deck), so an honest kid is never refused for more than about a second. The hatch reach plus the grab stand point can exceed the 16-stud slack only while both decks sail flat out. That refusal is silent, and a re-hold passes.
>>>>>>> REPLACE

### M6 — Changelog: the floor at 250 studs is 6.73 s (F2)
<<<<<<< FIND
2.99 s at the 120-stud drill rival and 6.7 s at 250 studs.
=======
2.99 s at the 120-stud drill rival and 6.73 s at 250 studs.
>>>>>>> REPLACE

### M7 — Changelog: ProtectedShot goes only to a present, writable, Protected shooter (F3)
<<<<<<< FIND
It goes to the shooter only, only on `refused shooter`, and at most once per `Steal.ProtectedShotToastSeconds` (30).
=======
It goes to the shooter only, only on `refused shooter`, and only while that shooter is in the server and Protected in his own view (a writable profile with voyages left). A departed shooter whose ball lands late, or a veteran whose session cannot write, is still refused (fail closed) but never told and never stored. It is sent at most once per `Steal.ProtectedShotToastSeconds` (30).
>>>>>>> REPLACE

### M8 — Live-safety contract point 4 names the `splash` local (F27)
<<<<<<< FIND
are two config asserts and the `Remotes.Crew_Splash.OnServerEvent:Connect(onSplash)` line.
=======
are two config asserts, `local splash = Balance.Splash` (read by the second assert) and the `Remotes.Crew_Splash.OnServerEvent:Connect(onSplash)` line.
>>>>>>> REPLACE

### M9 — Content Label: gate #7 is resolved (F25)
<<<<<<< FIND
Questionnaire gate #7 (ships only) must be answered before M5g.
=======
Questionnaire gate #7 (ships only) was RESOLVED by Aiden on 2026-10-07: "cannons only damage ships". Aiden enters the declaration in Creator Hub himself. M5c2 keeps it true: the splash moves only a chest, and the respawn grace only blocks hits.
>>>>>>> REPLACE

### M10 — Data Flow Crew_Splash row: lead point wording (F26)
<<<<<<< FIND
(each root plus its deck's velocity × `Boarding.LagLeadSeconds`; the dummy has none)
=======
(each root plus, for a player aboard his own ship (AboardShipId), that ship's velocity at the root × `Boarding.LagLeadSeconds`; a player on another ship's deck, a swimmer and the dummy get none)
>>>>>>> REPLACE

### M11 — Steal rules header points at both code sections (F28)
<<<<<<< FIND
Cycle 17 builds them as M5c1, and the splash and chase follow as M5c2. The code is in Script Modifications, "Cycle 17".
=======
Cycle 17 builds them as M5c1, and cycle 18 builds the splash and chase as M5c2. The code is in Script Modifications, "Cycle 17" (M5c1) and "Cycle 18" (M5c2).
>>>>>>> REPLACE

### M12 — Steal rules: safe water shelters both sides of a splash (F24)
<<<<<<< FIND
    - Safe water (grown by 40) shelters neither side's splash.
=======
    - Neither side may be in safe water. A caller whose root is inside a SafeZone grown by `Steal.SafeZoneMarginStuds` (40) gets `refused zone`. A carrier whose root is inside one is a `zone` miss (StealRules.splashMiss).
>>>>>>> REPLACE

### M13 — Balance row StowTravelSlackStuds: 6.73 s, and "never refused" qualified (F2, F6)
<<<<<<< FIND
is the fastest a body moves, so an honest kid is never refused. The floor is 0.69 s at 40 studs, 2.99 s at 120 and 6.7 s at 250 |
=======
is the fastest a body moves, so an honest kid is never refused for more than about a second (only while both decks sail flat out; a re-hold passes). The floor is 0.69 s at 40 studs, 2.99 s at 120 and 6.73 s at 250 |
>>>>>>> REPLACE

### M14 — Player Data: cycle-18 no-schema-change entry (F29)
<<<<<<< FIND
- **[cycle 17, M5c1] No schema change, and I am sure.**
=======
- **[cycle 18, M5c2] No schema change.** PlayerSchema and PlayerData are byte-identical, and there is no new `PlayerData.update` writer. StealService reads `stats.protectedVoyagesLeft` through `PlayerData.canWrite` and `PlayerData.get` for Steal_State, ProtectedVoyages and the ProtectedShot guard only. grabbedAt, the grace, the splash cooldowns, the sent views, the toast tokens and the RivalCarrier are all server memory.
- **[cycle 17, M5c1] No schema change, and I am sure.**
>>>>>>> REPLACE

### M15 — UI Brief: a ShieldFill that can be seen on a phone (F10)
<<<<<<< FIND
    ShieldFill    Frame AnchorPoint (0,1) Pos (0,1) Size (1,0.12), BackgroundColor3 #FFB43B, Active false, Visible false   (drains with the raid shield; no digits)
=======
    ShieldFill    Frame AnchorPoint (0,1) Pos (0,1) Size (1,0.22), BackgroundColor3 #FFB43B, Active false, Visible false   (drains with the raid shield; no digits; StealView writes only its X scale; the ui-designer owns the final height)
      Corner      UICorner (0.5,0)
      MinBar      UISizeConstraint MinSize (0,4)
>>>>>>> REPLACE

### M16 — UI Brief: ReadyRing measures from the chest model's pivot (F9)
<<<<<<< FIND
It measures to the carrier (the chest's Base × CarryOffset⁻¹).
=======
It measures to the carrier (the chest model's pivot × CarryOffset⁻¹, the inverse of CargoService's PivotTo).
>>>>>>> REPLACE

### M17 — UI Brief: say what bug #61 is (F32)
<<<<<<< FIND
    It never changes Text or Visible, and never edits UIAnimations. Bug #61 is not part of this pass.
=======
    It never changes Text or Visible, and never edits UIAnimations. Bug #61 (at the helm, HelmPanel.AnchorButton's GuidePointer overlaps CargoLabel at 1651x1153) is not part of this pass. It stays open because any fix changes the live Harbor HUD. SplashButton never shows at the helm, so #61 does not touch it.
>>>>>>> REPLACE

### M18 — Script Modifications order note: StyLua (F35)
<<<<<<< FIND
chunked at function boundaries. Every line not named here stays byte-identical. StyLua is the formatter of record.
=======
chunked at function boundaries. Every line not named here stays byte-identical. StyLua is the formatter of record. The code in this section is written the way StyLua (gamemaster/stylua.toml) prints it. The scripter still formats each changed Source before the mirror, and the reviewer judges the live-safety diffs on the formatted mirror.
>>>>>>> REPLACE

### M19 — R5 comment: a NaN position or facing misses (F4)
<<<<<<< FIND
-- vectors throughout; a target closer than MIN_FLAT is in the cone.
=======
-- vectors throughout; a target closer than MIN_FLAT is in the cone; a NaN position or facing always misses.
>>>>>>> REPLACE

### M20 — R5 splashMiss fails closed on NaN and is StyLua-clean (F4, F1)
<<<<<<< FIND
if distance > range then
		return "range"
	elseif distance < MIN_FLAT then
		return nil
	end
	local look = Vector3.new(t.callerLook.X, 0, t.callerLook.Z)
	if look.Magnitude < MIN_FLAT or look.Unit:Dot(offset.Unit) < math.cos(math.rad(coneDeg / 2)) then
		return "cone"
	end
=======
if distance ~= distance or distance > range then
		return "range" -- a NaN position never splashes
	elseif distance < MIN_FLAT then
		return nil
	end
	local look = Vector3.new(t.callerLook.X, 0, t.callerLook.Z)
	if look.Magnitude < MIN_FLAT then
		return "cone"
	end
	local inCone = look.Unit:Dot(offset.Unit) >= math.cos(math.rad(coneDeg / 2))
	if not inCone then
		return "cone" -- a NaN facing fails closed too
	end
>>>>>>> REPLACE

### M21 — C12 synth row in StyLua form (F1)
<<<<<<< FIND
since = if item.grabbedAt then math.floor((os.clock() - item.grabbedAt) * 10) / 10 else nil, -- [cycle 18]
=======
since = if item.grabbedAt
    				then math.floor((os.clock() - item.grabbedAt) * 10) / 10
    				else nil, -- [cycle 18]
>>>>>>> REPLACE

### M22 — S11 tellProtectedShot: no toast or table entry for a departed or non-writable shooter (F3)
<<<<<<< FIND
-- target's state), at most once per Steal.ProtectedShotToastSeconds.
local function tellProtectedShot(shooter: Player)
	local clock = os.clock()
=======
-- target's state), at most once per Steal.ProtectedShotToastSeconds. A departed shooter (his ball still lands,
-- HullService) and a session that cannot write (refused, failing closed, but not Protected in his own view)
-- get no toast and no table entry, so nothing is kept after StealService.clear.
local function tellProtectedShot(shooter: Player)
	if shooter.Parent ~= Players then
		return
	end
	local protected = protectionOf(shooter)
	if not protected then
		return
	end
	local clock = os.clock()
>>>>>>> REPLACE

### M23 — S13 splashLead: accurate comment and StyLua form (F26, F1)
<<<<<<< FIND
-- [cycle 18] A client-owned root's server copy trails a moving deck (bug #14): the root plus its deck's
-- velocity x Boarding.LagLeadSeconds (inStealReach's rule). The root itself for no player (the Studio dummy) or
-- a player aboard nothing.
local function splashLead(player: Player?, root: BasePart): Vector3
	local aboard = if player then player:GetAttribute("AboardShipId") else nil
	local deck = if type(aboard) == "string" and aboard ~= "" then ShipRegistry.getShipById(aboard) else nil
	local hullRoot = if deck then findPart(deck, HULL_ROOT_NAME) else nil
	return if hullRoot
		then root.Position + hullRoot:GetVelocityAtPosition(root.Position) * Balance.Boarding.LagLeadSeconds
		else root.Position
end
=======
-- [cycle 18] A client-owned root's server copy trails a moving deck (bug #14): for a player aboard his own ship
-- (AboardShipId, server-written), the root plus that ship's velocity at the root x Boarding.LagLeadSeconds
-- (inStealReach's rule). The root itself for the Studio dummy, a swimmer and a player on another ship's deck
-- (AboardShipId names only your own ship).
local function splashLead(player: Player?, root: BasePart): Vector3
	local aboard = if player then player:GetAttribute("AboardShipId") else nil
	local deck = if type(aboard) == "string" and aboard ~= ""
		then ShipRegistry.getShipById(aboard)
		else nil
	local hullRoot = if deck then findPart(deck, HULL_ROOT_NAME) else nil
	return if hullRoot
		then root.Position
			+ hullRoot:GetVelocityAtPosition(root.Position) * Balance.Boarding.LagLeadSeconds
		else root.Position
end
>>>>>>> REPLACE

### M24 — S13 onSplash: first splashMiss call in StyLua form (F1)
<<<<<<< FIND
local miss = StealRules.splashMiss(
			facts,
			splash.Range,
			splash.ConeDeg,
			splash.TargetImmunitySeconds
		)
=======
local miss =
			StealRules.splashMiss(facts, splash.Range, splash.ConeDeg, splash.TargetImmunitySeconds)
>>>>>>> REPLACE

### M25 — S13 pushStates: FireClient call in StyLua form (F1)
<<<<<<< FIND
Remotes.Steal_State:FireClient(player, view.shieldUntil, view.protected, view.left, view.chase)
=======
Remotes.Steal_State:FireClient(
				player,
				view.shieldUntil,
				view.protected,
				view.left,
				view.chase
			)
>>>>>>> REPLACE

### M26 — S19 devRead readyIn in StyLua form (F1)
<<<<<<< FIND
readyIn = math.max(0, math.ceil(((_splashReadyAt[player] or 0) - os.clock()) * 10) / 10),
=======
readyIn = math.max(
				0,
				math.ceil(((_splashReadyAt[player] or 0) - os.clock()) * 10) / 10
			),
>>>>>>> REPLACE

### M27 — S20c anchor: the branches go inside the if-chain (F23)
<<<<<<< FIND
  - In the same if-chain, after the `StealRay` branch and before 
=======
  - In the same if-chain, directly after `return devRay(player)` (the StealRay branch) and before the chain's closing `end`, never after it (that `end` is the line just above 
>>>>>>> REPLACE

(The rest of that line is unchanged. It now reads: "…never after it (that `end` is the line just above `	return "unknown op"`, add:". Selene had reported `unexpected token elseif` when the branches landed after the `end`.)

### M28 — StealView lined(): measure from the chest model's pivot (F9)
<<<<<<< FIND
measured to the carrier (the chest's holder
-- root, recovered from the carry pose); the server decides.
local function lined(root: BasePart, chest: BasePart): boolean
	local holder = (chest.CFrame * CARRY_INVERSE).Position
=======
measured to the carrier (the chest model's
-- pivot x CarryOffset^-1, the inverse of CargoService's PivotTo); the server decides.
local function lined(root: BasePart, chest: BasePart): boolean
	local model = chest.Parent
	local pivot = if model and model:IsA("Model") then model:GetPivot() else chest.CFrame
	local holder = (pivot * CARRY_INVERSE).Position
>>>>>>> REPLACE

### M29 — StealView findChaseBase in StyLua form (F1, F8)
<<<<<<< FIND
if current and current:IsDescendantOf(workspace) and current:GetAttribute(UID_ATTRIBUTE) == uid then
=======
if
		current
		and current:IsDescendantOf(workspace)
		and current:GetAttribute(UID_ATTRIBUTE) == uid
	then
>>>>>>> REPLACE

### M30 — StealView press() in StyLua form (F1, F8)
<<<<<<< FIND
attachment.WorldPosition = root.Position + root.CFrame.LookVector * (Balance.Splash.Range / 2)
=======
attachment.WorldPosition = root.Position
				+ root.CFrame.LookVector * (Balance.Splash.Range / 2)
>>>>>>> REPLACE

### M31 — StealView applyHint in StyLua form (F1, F8)
<<<<<<< FIND
local text = if view ~= nil and view.protected then Content.StealHints.EndsProtection else NO_HINT
=======
local text = if view ~= nil and view.protected
		then Content.StealHints.EndsProtection
		else NO_HINT
>>>>>>> REPLACE

### M32 — Terms carry the Dev attributes rule (F18)
<<<<<<< FIND
Toast log arm and read, cannon controls, the render gates and the helpers rule. New and changed terms:
=======
Toast log arm and read, cannon controls, the render gates, Dev attributes (set in Edit before start_stop_play, cleared after play stops; step 8's D0 expects dev=0) and the helpers rule. New and changed terms:
>>>>>>> REPLACE

### M33 — Step 0b: a fresh dump first (F19)
<<<<<<< FIND
- `git diff --stat a4da3e6 -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing;
=======
- a fresh dump (MCP REFERENCE, Script mirror steps 1-3) equals the committed mirror 17b: after it, `git diff --stat a4da3e6 -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing;
>>>>>>> REPLACE

### M34 — Step 0f: the exact template read (F17)
<<<<<<< FIND
- List every CanCollide part of `ServerStorage.ShipTemplates.Sloop` whose HullRoot-local X/Z box contains (-4, 2), (-4, -4) or (-4, -9). Expect hull voxels with tops ≤ 5 (deck top 5) and no CanCollide part with any extent in y 5..12. MainYard (top about 39), the sails and AboardVolume (CanCollide false) are expected.
=======
- List every CanCollide part of `ServerStorage.ShipTemplates.Sloop` whose HullRoot-local X/Z box contains (-4, 2), (-4, -4) or (-4, -9). Expect hull voxels with tops ≤ 5 (deck top 5) and no CanCollide part with any extent in y 5..12. MainYard (top about 39), the sails and AboardVolume (CanCollide false) are expected. The read (Edit, read-only):
         ```lua
         local S = game:GetService("ServerStorage").ShipTemplates.Sloop
         local hr, out = S.HullRoot, {}
         for _, p in S:GetDescendants() do
         	if p:IsA("BasePart") and p.CanCollide then
         		local cf, s = hr.CFrame:ToObjectSpace(p.CFrame), p.Size
         		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
         		for _, x in { -1, 1 } do for _, y in { -1, 1 } do for _, z in { -1, 1 } do
         			local c = cf:PointToWorldSpace(Vector3.new(x * s.X, y * s.Y, z * s.Z) / 2)
         			lo, hi = lo:Min(c), hi:Max(c)
         		end end end
         		for _, q in { Vector2.new(-4, 2), Vector2.new(-4, -4), Vector2.new(-4, -9) } do
         			if q.X >= lo.X and q.X <= hi.X and q.Y >= lo.Z and q.Y <= hi.Z then
         				out[#out + 1] = string.format("%s y%.1f..%.1f", p.Name, lo.Y, hi.Y)
         			end
         		end
         	end
         end
         return table.concat(out, "; ")
         ```
         Expect only HullBody voxels whose range ends at y 5.0 or lower, and MainYard at y 37.0..39.0. The cycle-18 survey read HullBody_Voxel057 and HullBody_Voxel060 at y 4.0..5.0, and MainYard at y 37.0..39.0. Any other hit, or any range overlapping y 5..12, stops the build.
>>>>>>> REPLACE

### M35 — Step 0f: StreamingTargetRadius cannot be read through the MCP (F13)
<<<<<<< FIND
- Read StreamingEnabled and StreamingTargetRadius with inspect_instance on Workspace → true / 1024. execute_luau cannot read the radius.
=======
- Read `workspace.StreamingEnabled` with execute_luau (Edit) → true. StreamingTargetRadius cannot be read through the MCP: inspect_instance returns no Workspace properties, and execute_luau says it is not a valid member. Carry the recorded 1024; Balance.Splash.ChaseMarkerMaxStuds stays 1000 under it. This read is a note, never a stop.
>>>>>>> REPLACE

### M36 — S1c18: NaN rows for splashMiss (F4)
<<<<<<< FIND
check("immuneBeforeRange", miss({ sinceGrab = 1, targetPos = Vector3.new(0, 0, -50) }), "immune")
=======
check("immuneBeforeRange", miss({ sinceGrab = 1, targetPos = Vector3.new(0, 0, -50) }), "immune")
       check("nanPos", miss({ targetPos = Vector3.new(0 / 0, 0, -5) }), "range") check("nanLook", miss({ callerLook = Vector3.new(0 / 0, 0, -1) }), "cone")
>>>>>>> REPLACE

### M37 — Step 4b U2 names both Dev attributes (F16)
<<<<<<< FIND
     - **U2** (DevSeedJson = GV):
=======
     - **U2** (Edit: DevServerMode = "OpenSea", DevSeedJson = GV; set after U1's play stops and U1's attributes are cleared):
>>>>>>> REPLACE

### M38 — Step 4b: say what bug #61 is (F32)
<<<<<<< FIND
within the UI Brief's scope. Bug #61 is not in this pass.
=======
within the UI Brief's scope. Bug #61 (at the helm, HelmPanel.AnchorButton's GuidePointer overlaps CargoLabel) is not in this pass: any fix changes the live Harbor HUD, and SplashButton never shows at the helm.
>>>>>>> REPLACE

### M39 — Playtester Test 2: a size that tells the slice from 17b (F14)
<<<<<<< FIND
     - Test 2: StealService is over 30 KB.
=======
     - Test 2: StealService is over 45 KB (mirror 17b: 30,156 bytes; the patched source is about 52 KB).
>>>>>>> REPLACE

### M40 — Playtester Test 5: the ShieldFill children are in the name list (F10)
<<<<<<< FIND
names (Corner, MinTouchSize, TextLimits, ReadyStroke, DiscStroke)
=======
names (Corner, MinTouchSize, TextLimits, ReadyStroke, DiscStroke, ShieldFill.Corner, ShieldFill.MinBar)
>>>>>>> REPLACE

### M41 — Playtester Test 5: a check that can be run (F30)
<<<<<<< FIND
       - Every other ScreenGui matches the cycle-17 mirror.
=======
       - Every other GUI is unchanged from cycle 17. ShipHud has exactly 18 children: the 16 of cycle 17 (ActionButton, CannonPanel, CargoLabel, CompassBar, DoubloonLabel, DropButton, GuideLayer, GuideTrail, GuideView, HelmPanel, HudController, HullGauge, ReturnButton, Toast, TutorialPanel, UIAnimations) plus SplashButton and ShieldBadge. StarterGui's only new child is ChaseMarker. Every StarterGui LayerCollector keeps ResetOnSpawn false. (The mirror holds scripts only, so it cannot be the reference for GUI trees.)
>>>>>>> REPLACE

### M42 — SP3: rival names and keys after a re-run (F21)
<<<<<<< FIND
the row is VOID. Re-run from SpawnRival.
=======
the row is VOID. Re-run from SpawnRival. After a re-run, every later rival name and key in SP is one higher (Rival_n+1, key -100(n+1)), and SP6's `-1004` becomes the far rival's key. Read them from the SpawnRival replies.
>>>>>>> REPLACE

### M43 — SP4: clear the FX before the click (F15)
<<<<<<< FIND
         - Push read A;
         - SplashButton click;
=======
         - Push read A;
         - Client `local a = workspace.Terrain:FindFirstChild("StealSplashFx") if a then a:Destroy() end return "fx cleared"` → `fx cleared`. StealView rebuilds it on the next press, because burstEmitter tests `Parent == nil`;
         - SplashButton click;
>>>>>>> REPLACE

### M44 — SP6 chunk: drop only when the server has you aboard your own ship (F12)
<<<<<<< FIND
local aboard = lp:GetAttribute("AboardShipId")
           game.ReplicatedStorage.Remotes.Cargo_Drop:FireServer()
=======
local aboard = lp:GetAttribute("AboardShipId")
           local own = workspace.Ships["Ship_" .. lp.UserId]
           if aboard ~= "" and aboard == own:GetAttribute("ShipId") then
           	game.ReplicatedStorage.Remotes.Cargo_Drop:FireServer()
           end
>>>>>>> REPLACE

### M45 — SP6 VOID clause (F12)
<<<<<<< FIND
With `aboard=""` the row is VOID: carry on, and the floor then rests on S1c18's `t*` rows and the reviewer;
=======
If `aboard` is not your ship's ShipId, the chunk does not drop and the row is VOID: the floor was never asked. You still carry the chest, so carry on with the `since ≥ 4` stow below. The floor then rests on S1c18's `t*` rows and the reviewer;
>>>>>>> REPLACE

### M46 — Step-8 ROLLBACK reverts only cycle-18 commits (F22)
<<<<<<< FIND
"git revert --no-edit a4da3e6..<last cycle-18 commit>. This reverts every cycle-18 commit after a4da3e6, which holds the cycle-17 STAGED v210 record. In Studio (Edit):
=======
"git revert --no-edit <each cycle-18 commit, newest first, from `git log --format=%h --grep='^cycle 18' a4da3e6..HEAD`>. Never revert an Aiden-resolution or engine-defaults commit that landed in that range (in cycle 17, 7654e15 'Aiden resolves #7' landed mid-range). a4da3e6 holds the cycle-17 STAGED v210 record and stays. In Studio (Edit):
>>>>>>> REPLACE

### M47 — Part Budget: an R15 rig is 16 parts (F33)
<<<<<<< FIND
(an R15 of about 15 parts, or a 1-part rig)
=======
(an R15 of 16 parts, 15 body parts and HumanoidRootPart, or a 1-part rig)
>>>>>>> REPLACE

### M48 — SC setup: give the computer-player the Render snippet (F20)
<<<<<<< FIND
TurnTo, the StealView read, the SplashButton click, and the Toast log arm and read.
=======
TurnTo, the StealView read, the SplashButton click, the Toast log arm and read, and the Render snippet (PLAY-TEST WALKTHROUGH, Guide checks).
>>>>>>> REPLACE

### M49 — SC step 6: cycle 17's proven route, plus the bug #62 ladder behaviour (F31)
<<<<<<< FIND
6. Board your ship:
   - character_navigation over `Workspace.Map.HarborCove.Berth3.Gangplank` to own-local (6, 8, 0);
   - walk to own-local (-9, 8, 0) and jump;
   - navigate to `Workspace.Ships.Rival_1.LadderStarboard` and press E.
=======
6. Board your ship, then climb the rival:
   - character_navigation onto the pier (Workspace.Map.HarborCove.Pier, "Pier1") near (-2, 7.5, 106), then across `Workspace.Map.HarborCove.Berth3.Gangplank` onto your deck at own-local (6, 8, 0);
   - walk to your port rail at own-local (-9, 8, 0) and jump (Space) into the water;
   - character_navigation to `Workspace.Ships.Rival_1.LadderStarboard` and press E (ClimbPrompt). Walking into the ladder can leave you on its top ledge, not aboard (bug #62). If that happens, drop back into the water and press E again.
>>>>>>> REPLACE

### M50 — SC step 8: render gate in the same round as the click (F20)
<<<<<<< FIND
8. At least 4 s after step 5, click `LocalPlayer.PlayerGui.ShipHud.SplashButton`, or press F.
=======
8. At least 4 s after step 5, re-run the Render snippet and expect RenderStepped > 0. Then, in the same round, click `LocalPlayer.PlayerGui.ShipHud.SplashButton`, or press F. With RenderStepped 0, do not click. Report it as a test-environment note (never a player miss), wait 5 s and re-run the snippet once.
>>>>>>> REPLACE

### M51 — SC abort list: the climb (F31)
<<<<<<< FIND
- step 5's reply lacks `carrier=RivalCarrier`;
=======
- step 5's reply lacks `carrier=RivalCarrier`;
- step 6 never shows `onRival=true` after two climbs;
>>>>>>> REPLACE

### M52 — L14 splash step needs a fresh grab (F11)
<<<<<<< FIND
**The splash (cycle 18, M5c2).** While B carries a chest grabbed from A (more than 4 s after the grab, outside safe water), A comes within 10 studs, faces B, and taps "🌊 Splash" (F on a keyboard). Repeat it once with both on sailing decks.
    - PASS:
      - the chest returns to A's rack ("Your chest is back on your ship! 🧰"), and B sees "The chest slipped away 🌊";
      - B's avatar does not move, fall or lose health;
      - only A saw the gold 🧰 disc over the chest, and B's screen shows none;
=======
**The splash (cycle 18, M5c2).** It needs a fresh grab from A, after A's 5-min shield ends. C can do it as soon as the shield ends; B can do it 15 min after B's last grab from A (the pair lock). While that carrier holds the chest (more than 4 s after the grab, outside safe water), A comes within 10 studs, faces the carrier, and taps "🌊 Splash" (F on a keyboard). The repeat on sailing decks needs one more grab, after the next shield, by an account whose last grab from A is at least 15 min old. Record it as "not run" when no account is free.
    - PASS:
      - the chest returns to A's rack ("Your chest is back on your ship! 🧰"), and the carrier sees "The chest slipped away 🌊";
      - the carrier's avatar does not move, fall or lose health;
      - only A saw the gold 🧰 disc over the chest, and the carrier's screen shows none;
>>>>>>> REPLACE

### M53 — Risk HIGH cycle 18: StealView's gate wording (F34)
<<<<<<< FIND
    - StealView returns before any wait, connection, bind or write unless ServerMode is "OpenSea";
=======
    - StealView waits only for `game.Loaded`, then returns before any other wait, connection, bind or write unless ServerMode is "OpenSea";
>>>>>>> REPLACE

### M54 — Risk LOW lead point: only your own ship leads (F26)
<<<<<<< FIND
That is intended: it matches what the victim's own screen shows. A moving-deck splash is L14 evidence only.
=======
That is intended: it matches what the victim's own screen shows. Only a player aboard his own ship (AboardShipId) gets a lead point. A carrier on another ship's deck, a swimmer and the Studio dummy get none. So a second try against a thief on the victim's own deck leads only the victim's root, which stays inside the same bound. A moving-deck splash is L14 evidence only.
>>>>>>> REPLACE

### M55 — Risk Areas: a mutual sink can lose a stolen chest (F5)
<<<<<<< FIND
- **LOW [cycle 18]: a sunk owner idling in the harbor keeps his armed grace until he leaves the zone.** This is intended (a safe exit). It ends at his first grab or cannon contact.
=======
- **LOW [cycle 18]: a sunk owner idling in the harbor keeps his armed grace until he leaves the zone.** This is intended (a safe exit). It ends at his first grab or cannon contact.
- **LOW [cycle 18]: a mutual sink can lose a stolen chest.** Suppose the first victim's ship has already despawned (its respawn pending) when the thief's sinking ship despawns. The stolen rack chest, now held data, has no victim rack and no victim hull to float beside, so releaseStolen forgets it ("lost"). Nothing is duplicated and nobody is credited; in cycle 17 the chest stayed on the thief's rack. Accepted for this dark slice. M5e revisits it: hand the chest to the victim's `_held` list so onShipPreparing restores it.
>>>>>>> REPLACE

### M56 — Risk LOW cycle 17 r2: 6.73 s and "never refused" qualified (F2, F6)
<<<<<<< FIND
A teleporter waits up to 6.7 s on his own deck while his carry is still answerable, and an honest kid is never refused.
=======
A teleporter waits up to 6.73 s on his own deck while his carry is still answerable. An honest kid is never refused for more than about a second: the hatch reach plus the grab stand point can exceed the 16-stud slack only while both decks sail flat out, and that refusal is silent and a re-hold passes.
>>>>>>> REPLACE

### M57 — Risk HIGH M2: gate #7 resolved (F25)
<<<<<<< FIND
- **HIGH [M2]: cannon combat and the Minimal label (gate #7).**
=======
- **HIGH [M2]: cannon combat and the Minimal label (gate #7, resolved 2026-10-07: "cannons only damage ships").**
>>>>>>> REPLACE

### M58 — WAITING ON AIDEN, cycle 18: record that #7 is resolved (F25)
<<<<<<< FIND
- The splash is cargo-only and needs no questionnaire change, so #6 stays "not needed".
=======
- The splash is cargo-only and needs no questionnaire change, so #6 stays "not needed".
- #7 is RESOLVED (2026-10-07, "cannons only damage ships"; it stays in state.json as resolved). Nothing in M5c2 harms, pushes or knocks back an avatar, so the answer stands unchanged.
>>>>>>> REPLACE

=== DECISION SUMMARY R2 ===
I have no Studio access, so the Studio measurements below come from the verifiers' quoted reads: StyLua output, the Sloop template, StreamingTargetRadius, ShipHud children and LootModels pivots. I checked the mirror and the patched document myself with Read and Grep.
1. FOLD (M21, M23-M26, M29-M31). These are the verifier's StyLua forms. R5 is not taken verbatim: M20 rewrites it for F4, and the new cone test is short enough that StyLua keeps it on one line.
2. FOLD (M6, M13, M56). 234/34.8 = 6.724 s, so the figure is 6.73. I also fixed the same 6.7 in the Balance row, which the verifier did not list.
3. FOLD (M22, M7). Confirmed in the mirror: isPlayerProtected fails closed when canWrite is false (StealService.luau:129-135), and protectionOf (S6) is defined above pvpAllowed (:417). I split the guard into two statements. The server's refusal is unchanged.
4. FOLD, extended (M19, M20, M36). A NaN distance now returns "range", and a NaN facing now fails the cone (`not inCone`), which the verifier's fix did not cover. Two drill rows were added.
5. FOLD the Risk row (M55). REJECT the optional C10 code fix for this round. It would add a new held-list path that has to pick a slot (and handle a full rack) inside a dark slice. The loss is LOW, nobody gains from it, and the row defers the fix to M5e.
6. FOLD (M5, M13, M56).
7. FOLD (M4).
8. FOLD. It is the same edit as finding 1's StealView part (M29-M31).
9. FOLD (M28, M16). The pivot inverse matches CargoService's PivotTo, the IsA refinement keeps strict typing, and no top-level local is added.
10. FOLD (M15, M40). StealView writes only the X scale, so no code changes. The Test 5 name list now includes the new children.
11. FOLD (M52).
12. FOLD the chunk guard (M44). REJECT the verifier's re-drop sentence: after a 2 s wait the grab is already more than 3.3 s old, past the 2.99 s floor, so that drop cannot test the floor. M45 uses a VOID clause that keeps the chest for the later stow.
13. FOLD (M35).
14. FOLD (M39).
15. FOLD (M43). burstEmitter rebuilds the attachment when its Parent is nil (StealView V1).
16. FOLD (M37).
17. FOLD (M34). The chunk is reflowed for readability; the logic is unchanged.
18. FOLD (M32). "Dev attributes" is the cycle-17 term (Build Order line "Dev attributes. Set them in Edit…").
19. FOLD (M33).
20. FOLD, modified (M48, M50). The computer-player cannot bring Studio to the front, so with RenderStepped 0 it reports the round and retries once, instead of reading it as a miss. The SC setup now hands over the Render snippet.
21. FOLD (M42).
22. FOLD (M46). Quoting is adjusted so it nests inside the ROLLBACK string.
23. FOLD (M27). Confirmed: in the mirror (StealService.luau:805-808) the chain closes with `end` on the line before `return "unknown op"`. The edit is a prefix-only FIND, so the tab in the line is never typed by hand.
24. FOLD (M12). It now distinguishes `refused zone` (the caller is in safe water) from a `zone` miss (the carrier is).
25. FOLD (M9, M57, M58). Confirmed in state.json waiting_on_aiden id 7: "RESOLVED 2026-10-07 by Aiden". Historic cycle-9 and cycle-17 lines stay as records.
26. FOLD (M3, M10, M23, M54). Confirmed: BoardingService.updatePlayer (:332-344) sets AboardShipId only for your own ship. The code is unchanged; only the comments and docs change. M54 also records the one-sided lead when the thief stands on the victim's deck, which stays inside the documented bound.
27. FOLD (M8). It is written against the doc's own wording of the Harbor return line.
28. FOLD (M11).
29. FOLD (M14). It also names the ProtectedShot guard's read from M22.
30. FOLD (M41).
31. FOLD (M49, M51). Bug #62 is confirmed in buglist.md.
32. FOLD (M17, M38). Bug #61 is described as in buglist.md.
33. FOLD (M2, M47).
34. FOLD (M1, M53).
35. FOLD, reworded (M18). The code in the doc is now written as StyLua prints it, and the scripter still formats before the mirror.
Slice constraints still hold:
- PlayerSchema and PlayerData stay byte-identical.
- The slice stays dark on live servers. No patch adds a statement above the Harbor return or a Harbor-reachable write.
- Rule #7 holds: no patch touches an avatar.

=== WAITING ON AIDEN ===
- None. Gate #7 is already resolved (2026-10-07). M5c2 raises no new entry, and the cycle-18 step-8 annotations of #6 and #35 are unchanged.

PATCHES COMPLETE