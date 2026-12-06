=== REVIEW REPORT ===
Cycle: 7
Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-007/luau-reviewer.md
Architecture: gamemaster/architecture.md
Task: review round 1 of cycle 7: the "Ember Path" client-only voxel chevron ground trail (GuideTrailRules, GuideTrail, GuideView hooks, Balance Guide.Trail, GuideRules key), plus LOW #19 (ATTR/MODE fold) and #20 (comments).
Scope: MEDIUM — 4 scripts read in full (3649 lines: GuideTrailRules 660, GuideTrail 1137, GuideView 1552, Balance 300), plus GuideRules by exact diff against the cycle-6 PASS copy and lines 455-530 in full; 10 integration points checked (GuideView start/update/render/destroy call sites and argument order, placeWorldCue's MODE.Trail branch order, HudController deps.hud and ShipHud.ResetOnSpawn, the GuideTrailRules and GuideRules APIs GuideTrail calls, the 39 Guide.Trail keys against the Config table, the Sloop template geometry, the pier, gangplank, bollard and hut-collider geometry the world rays meet); out of scope: the other 15 scripts, byte-identical to the cycle-6 PASS tree (djb2 and bytes re-checked in Studio this run).
Completeness: every in-scope script read to its last line, counts matched (Studio djb2/bytes/lines equal the task's figures: GuideTrailRules 642672398/21365/660, GuideTrail 3609523826/37811/1137, GuideView 160380790/50569/1552, GuideRules 2142716345/18225/530, Balance 2952691015/11926/300). GuideRules lines 1-454 were not re-read line by line: the git diff shows their only changes are the "Trail" key and two comment blocks.
Play session: none (get_studio_state: Edit only). Edit read only; the only requires were of GuideTrailRules and Balance, to table-test routes. Nothing was written.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- No gate ids to judge. remote-audit 0 (handlers 2, callers 2), exploit-lint 0, content-lint 0, schema-guard skipped (no data module), selene 0, stylua 0; blocking 0. Both replacement blocks below were run through the vendored StyLua (--check, gamemaster/stylua.toml: exit 0) and Selene (gamemaster/selene.toml: 0 errors, 0 warnings), so applying them keeps the gate clean.

ISSUES: 2 (CRITICAL 0, HIGH 1, MEDIUM 0, LOW 1)

#1 [HIGH]: Detour rule misroutes whenever the feet start inside a pad or the target lies across the box (swim trail leads away from the ladder; deck legs cut through the capstan and mast)
Location: ReplicatedStorage.Shared.GuideTrailRules:330-384 (mirror: gamemaster/src-mirror/ReplicatedStorage/Shared/GuideTrailRules.luau:330)
Expected: architecture, Scripts Detail GuideTrailRules "Detour rule" and the Trail table, step 8-9: a swim route to the ladder reads `Feet>LadderPort` (or with `HullA`), and no leg passes through an obstacle.
Actual: there are two faults.
(a) When A is at or past the near face (`pastNear`), the far-face corner is inserted straight from A. That leg is only valid when A already stands on the chosen side face. A swimmer 0.5 to 3 studs off the hull is inside the 3-stud pad. With pastNear true, the route goes to the far corner of a 70-stud box and back.
(b) The side is picked from A alone. When B sits on the opposite face, the last leg from the far corner to B goes through the box.
Measured in Edit, with the real module against the Sloop shape:
- `swimRoute(-12.5, 15 -> -13, 0)` gives `Feet>HullB(-13,-35)>LadderPort` at 85.0 studs, where the direct leg is 15.0.
- `(-11.5, -8)` gives 78.0 studs through `HullB(-13, 35)`.
- `(5, 34)`, just astern, gives `HullB(13,-35)` and a last leg through the hull: 113.1 studs.
- A 1-stud sweep of 4331 port-side swim positions found 293 routes over 25 studs longer (and 1.6x) than straight, and 80 with a leg through the hull.
- Aboard (0.5-stud sweep, 4484 deck positions), legs pass through the real capstan or mast for 145 positions to Capstan, 47 to HelmPedestal, 47 to BoardPoint and 50 to each jump. Example: `(-9, -16.5) -> Capstan` gives `Feet>CapstanA(-4,-16)>CapstanB(4,-16)>Capstan(0,-8)`, whose last leg crosses the capstan.
Impact: in tutorial steps 8-9 (overboard, swim back), a child who swims beside the hull toward the ladder (the trail itself runs along the pad face at x = -13, so drifting 0.5 studs inboard is normal) sees the chevrons flip and march 40-100 studs toward the bow or stern corner, sometimes through the hull. At the same time the ▼ marker points at the ladder. The new feature contradicts the guide in the one step where the player is in the water. Aboard, chevrons are drawn through the capstan and mast (Walk flow, jump).
Fix: luau-scripter — replace the whole `detour` block (the comment at line 330 through its `end` at line 384) with the three functions below. The rest of the file is unchanged. Then run the architecture's GuideTrailRules check (must stay `0 failed`) plus the three extra rows under the code. Architect: adopt this rule wording in Scripts Detail "Detour rule" and add the three rows to the Build Order check.
Current code:
```lua
-- The detour rule, for the first segment that passes through the box inflated by pad. The travel
-- axis is the segment's larger |delta|; the side is the sign of A minus the box centre on the
-- other axis (near the centre line: the sign of B, then +1). The near-face corner (nameA) goes in
-- unless A is already at or past the near face; then the far-face corner (nameB) goes in if the
-- leg from that corner (or from A) to B still passes through. Each box is detoured at most once.
local function detour(out: Route, box: Box, pad: number, nameA: string, nameB: string)
	local minX, maxX = box.minX - pad, box.maxX + pad
	local minZ, maxZ = box.minZ - pad, box.maxZ + pad
	local centreX, centreZ = (box.minX + box.maxX) * HALF, (box.minZ + box.maxZ) * HALF
	for index = 1, out.count - 1 do
		local ax, az = out.x[index], out.z[index]
		local bx, bz = out.x[index + 1], out.z[index + 1]
		if crossesOpenBox(ax, az, bx, bz, minX, maxX, minZ, maxZ) then
			local alongZ = math.abs(bz - az) >= math.abs(bx - ax)
			local offsetA = if alongZ then ax - centreX else az - centreZ
			local side = sign(offsetA)
			if math.abs(offsetA) < SIDE_TIE_STUDS then
				side = sign(if alongZ then bx - centreX else bz - centreZ)
				if side == 0 then
					side = 1
				end
			end
			local nearX, nearZ, farX, farZ
			local pastNear
			if alongZ then
				local sideX = if side > 0 then maxX else minX
				local forward = bz > az
				nearX, farX = sideX, sideX
				nearZ = if forward then minZ else maxZ
				farZ = if forward then maxZ else minZ
				pastNear = if forward then az >= nearZ else az <= nearZ
			else
				local sideZ = if side > 0 then maxZ else minZ
				local forward = bx > ax
				nearZ, farZ = sideZ, sideZ
				nearX = if forward then minX else maxX
				farX = if forward then maxX else minX
				pastNear = if forward then ax >= nearX else ax <= nearX
			end
			local insertAt = index + 1
			local fromX, fromZ = ax, az
			if not pastNear then
				if not insertVertex(out, insertAt, nearX, nearZ, nameA) then
					return
				end
				fromX, fromZ = nearX, nearZ
				insertAt += 1
			end
			if crossesOpenBox(fromX, fromZ, bx, bz, minX, maxX, minZ, maxZ) then
				insertVertex(out, insertAt, farX, farZ, nameB)
			end
			return
		end
	end
end
```
Replacement code (complete block, paste as-is in place of the lines above; StyLua- and Selene-clean):
```lua
-- True when a segment that starts at A (inside a detour box's pad) heads away from the part itself:
-- A's distance to the part only grows along it (the distance to a box is convex along a segment),
-- so there is nothing to go round. A swimmer beside the hull swimming to its ladder, a player beside
-- the helm pedestal walking off.
local function leavesBox(ax: number, az: number, bx: number, bz: number, box: Box): boolean
	local closestX = math.clamp(ax, box.minX, box.maxX)
	local closestZ = math.clamp(az, box.minZ, box.maxZ)
	return (bx - ax) * (ax - closestX) + (bz - az) * (az - closestZ) > 0
end

-- One side of a detour for segment A->B through the open box (minX, maxX) x (minZ, maxZ), on the
-- travel axis (alongZ) and a side (+1: the box's max face on the other axis, -1: its min face).
-- The first via is the near-face corner while A is before the near face; once A is at or past the
-- near face but not on this side's face (inside the pad), it is the exit straight out to this
-- side's face at A's travel coordinate. The second is the far-face corner when the leg from the
-- first via (or from A) to B still passes through. Returns the via count (0, 1 or 2), the two vias,
-- whether the first via is the near corner or exit (nameA) rather than the far corner (nameB), and
-- whether the leg into B is clear of the box. No allocation.
local function sideVias(
	ax: number,
	az: number,
	bx: number,
	bz: number,
	minX: number,
	maxX: number,
	minZ: number,
	maxZ: number,
	alongZ: boolean,
	side: number
): (number, number, number, number, number, boolean, boolean)
	local count, x1, z1, x2, z2 = 0, 0, 0, 0, 0
	local firstIsNear = false
	local farX, farZ = 0, 0
	if alongZ then
		local sideX = if side > 0 then maxX else minX
		local forward = bz > az
		local nearZ = if forward then minZ else maxZ
		farX, farZ = sideX, if forward then maxZ else minZ
		local pastNear = if forward then az >= nearZ else az <= nearZ
		if not pastNear then
			count, x1, z1, firstIsNear = 1, sideX, nearZ, true
		elseif ax > minX + TOUCH_STUDS and ax < maxX - TOUCH_STUDS then
			count, x1, z1, firstIsNear = 1, sideX, az, true
		end
	else
		local sideZ = if side > 0 then maxZ else minZ
		local forward = bx > ax
		local nearX = if forward then minX else maxX
		farX, farZ = if forward then maxX else minX, sideZ
		local pastNear = if forward then ax >= nearX else ax <= nearX
		if not pastNear then
			count, x1, z1, firstIsNear = 1, nearX, sideZ, true
		elseif az > minZ + TOUCH_STUDS and az < maxZ - TOUCH_STUDS then
			count, x1, z1, firstIsNear = 1, ax, sideZ, true
		end
	end
	local fromX, fromZ = ax, az
	if count == 1 then
		fromX, fromZ = x1, z1
	end
	if crossesOpenBox(fromX, fromZ, bx, bz, minX, maxX, minZ, maxZ) then
		if count == 0 then
			x1, z1 = farX, farZ
		else
			x2, z2 = farX, farZ
		end
		count += 1
		fromX, fromZ = farX, farZ
	end
	local clear = not crossesOpenBox(fromX, fromZ, bx, bz, minX, maxX, minZ, maxZ)
	return count, x1, z1, x2, z2, firstIsNear, clear
end

-- The detour rule, for the first segment that passes through the box inflated by pad. A segment
-- that starts inside the pad and heads away from the part (leavesBox) needs none. The travel axis
-- is the segment's larger |delta|; the side is the sign of A minus the box centre on the other axis
-- (near the centre line: the sign of B, then +1). sideVias gives that side's vias; when they cannot
-- reach B clear of the box (B lies across it), the other side is used if it reaches B and its first
-- leg keeps clear of the part itself. Each box is detoured at most once.
local function detour(out: Route, box: Box, pad: number, nameA: string, nameB: string)
	local minX, maxX = box.minX - pad, box.maxX + pad
	local minZ, maxZ = box.minZ - pad, box.maxZ + pad
	local centreX, centreZ = (box.minX + box.maxX) * HALF, (box.minZ + box.maxZ) * HALF
	for index = 1, out.count - 1 do
		local ax, az = out.x[index], out.z[index]
		local bx, bz = out.x[index + 1], out.z[index + 1]
		local startsInside = ax > minX + TOUCH_STUDS
			and ax < maxX - TOUCH_STUDS
			and az > minZ + TOUCH_STUDS
			and az < maxZ - TOUCH_STUDS
		if
			crossesOpenBox(ax, az, bx, bz, minX, maxX, minZ, maxZ)
			and not (startsInside and leavesBox(ax, az, bx, bz, box))
		then
			local alongZ = math.abs(bz - az) >= math.abs(bx - ax)
			local offsetA = if alongZ then ax - centreX else az - centreZ
			local side = sign(offsetA)
			if math.abs(offsetA) < SIDE_TIE_STUDS then
				side = sign(if alongZ then bx - centreX else bz - centreZ)
				if side == 0 then
					side = 1
				end
			end
			local count, x1, z1, x2, z2, firstIsNear, clear =
				sideVias(ax, az, bx, bz, minX, maxX, minZ, maxZ, alongZ, side)
			if not clear then
				local otherCount, otherX1, otherZ1, otherX2, otherZ2, otherFirstIsNear, otherClear =
					sideVias(ax, az, bx, bz, minX, maxX, minZ, maxZ, alongZ, -side)
				if
					otherClear
					and not crossesOpenBox(
						ax,
						az,
						otherX1,
						otherZ1,
						box.minX,
						box.maxX,
						box.minZ,
						box.maxZ
					)
				then
					count, x1, z1, x2, z2, firstIsNear =
						otherCount, otherX1, otherZ1, otherX2, otherZ2, otherFirstIsNear
				end
			end
			if count >= 1 then
				if
					not insertVertex(out, index + 1, x1, z1, if firstIsNear then nameA else nameB)
				then
					return
				end
				if count == 2 then
					insertVertex(out, index + 2, x2, z2, nameB)
				end
			end
			return
		end
	end
end
```
Verification rows (append to the architecture's GuideTrailRules check after the "swim" row; `lx, lz, cx, cz` are defined there):
```lua
T.swimRoute(r, shape, -12.5, 15, lx, lz, "LadderPort")
expect("swim beside hull", "Feet>LadderPort", 15)
T.swimRoute(r, shape, 5, 34, lx, lz, "LadderPort")
expect("swim astern", "Feet>HullA>LadderPort", 52)
T.shipRoute(r, shape, -9, -16.5, cx, cz, nil, "Capstan")
expect("bow>capstan", "Feet>CapstanA>Capstan", 13.9)
```
Pre-verified in Edit, with this exact logic inlined over the live Balance:
- The architecture's 8 route rows plus the 3 rows above: 0 failed.
- The same sweeps: 0 swim legs through the hull and 0 deck legs through any obstacle, for all five ship targets.
- The only long swim routes left (11 per side) start exactly on the hull face (|x| = 10). A character root cannot be there.
- The helm-exit, board, bow, walk and jump routes are unchanged.
- The detour still allocates nothing.

#2 [LOW]: The edge arrow can blink when the on-screen chevron count hovers at OnScreenMinChevrons
Location: StarterGui.ShipHud.GuideTrail:977-1008 and :1052, plus the TrailState type (:233), the _st initializer (:259-260) and hide() (:432-440) (mirror: gamemaster/src-mirror/StarterGui/ShipHud/GuideTrail.luau:977)
Expected: the cue stays steady ("one cue at a time"), the way the marker's own on-screen test uses a leave margin (OnScreenHysteresis).   Actual: countOnScreen re-counts every frame with the enter margin only (`false`) and no hold. When only 2 chevrons are in view and the target is ahead but off screen, one chevron marching off the screen edge or fading out at the window end drops the count to 1, which shows the edge arrow. The next chevron fading in hides it again, and this repeats every MarchSeconds.
Impact: cosmetic. The edge arrow can flash on and off about once a second at some camera angles. It does not affect progress.
Verification: in the step-2 play-test, with the pedestal ahead but off screen, pan the camera until 1-2 chevrons remain in view. Sample GuideMode at 10 Hz for 3 s: more than one Trail/Edge flip while the camera is still confirms it.
Fix: luau-scripter, at the next touch of GuideTrail, applies the five edits below (StyLua- and Selene-clean). Architect: add the hold to the GuideTrail render spec.
Current code (1, TrailState type, line 233):
```lua
	onScreen: boolean, -- GuideTrailOnScreen as last written
```
Replacement:
```lua
	onScreen: boolean, -- GuideTrailOnScreen as last written
	lastOnScreenAt: number, -- (render) when OnScreenMinChevrons last projected on screen
```
Current code (2, _st initializer, lines 259-260):
```lua
	onScreen = false,
	lastPhaseWrite = -math.huge,
```
Replacement:
```lua
	onScreen = false,
	lastOnScreenAt = -math.huge,
	lastPhaseWrite = -math.huge,
```
Current code (3, hide, lines 432-440):
```lua
function GuideTrail.hide()
	for slot = 1, #_pool.transparency do
		setSlotTransparency(slot, 1)
	end
	_st.count = 0
	_st.dirty = true
	setDrawn(0)
	setOnScreen(false)
end
```
Replacement:
```lua
function GuideTrail.hide()
	for slot = 1, #_pool.transparency do
		setSlotTransparency(slot, 1)
	end
	_st.count = 0
	_st.dirty = true
	_st.lastOnScreenAt = -math.huge
	setDrawn(0)
	setOnScreen(false)
end
```
Current code (4, countOnScreen, lines 977-1008):
```lua
-- True when at least OnScreenMinChevrons drawn Mid rows project inside GuideLayer (GuideRules'
-- enter margin), counted from the feet end outward; at most Chevrons projections.
local function countOnScreen(camera: Camera, layer: LayerGeometry): boolean
	if layer.width <= 0 or layer.height <= 0 then
		return false
	end
	local pool = _pool
	local chevrons, needed = Trail.Chevrons, Trail.OnScreenMinChevrons
	local kMin = _st.kMin
	local seen = 0
	for k = kMin + _st.count - 1, kMin, -1 do
		local slot = k % chevrons + 1
		if pool.transparency[slot] < 1 then
			local position = pool.cframes[(slot - 1) * ROWS + MID_ROW].Position
			local screenPoint, visible = camera:WorldToScreenPoint(position)
			if
				visible
				and GuideRules.isOnScreen(
					(screenPoint.X - layer.x) / layer.width,
					(screenPoint.Y - layer.y) / layer.height,
					false
				)
			then
				seen += 1
				if seen >= needed then
					return true
				end
			end
		end
	end
	return false
end
```
Replacement:
```lua
-- True when at least OnScreenMinChevrons drawn Mid rows project inside GuideLayer, counted from the
-- feet end outward; at most Chevrons projections. A chevron already counted last frame is judged by
-- GuideRules' leave margin, and the answer holds for one MarchSeconds after the count drops, so a
-- chevron marching off the screen edge or fading out at the window end cannot blink the edge arrow.
local function countOnScreen(camera: Camera, layer: LayerGeometry, now: number): boolean
	if layer.width <= 0 or layer.height <= 0 then
		return false
	end
	local pool = _pool
	local chevrons, needed = Trail.Chevrons, Trail.OnScreenMinChevrons
	local kMin = _st.kMin
	local seen = 0
	for k = kMin + _st.count - 1, kMin, -1 do
		local slot = k % chevrons + 1
		if pool.transparency[slot] < 1 then
			local position = pool.cframes[(slot - 1) * ROWS + MID_ROW].Position
			local screenPoint, visible = camera:WorldToScreenPoint(position)
			if
				visible
				and GuideRules.isOnScreen(
					(screenPoint.X - layer.x) / layer.width,
					(screenPoint.Y - layer.y) / layer.height,
					_st.onScreen
				)
			then
				seen += 1
				if seen >= needed then
					_st.lastOnScreenAt = now
					return true
				end
			end
		end
	end
	return now - _st.lastOnScreenAt < Trail.MarchSeconds
end
```
Current code (5, render, line 1052):
```lua
	local onScreen = countOnScreen(camera, layer)
```
Replacement:
```lua
	local onScreen = countOnScreen(camera, layer, now)
```

KID SAFETY:
- Paid grants: no purchases in place (script_grep "PurchaseFinished": 0 matches). The trail fires nothing and grants nothing.
- ProcessReceipt count: 0, no products sold (script_grep "ProcessReceipt": 0 matches).
- PolicyService: not applicable, no paid random items or trading.
- Free text between players: no game TextBox. search_game_tree TextBox finds only a Studio plugin's (RobloxPluginGuiService.MaterialPicker). The trail has no text. Its GuideTrail* attributes are client-local on PlayerGui.ShipHud.GuideLayer.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed (2 client fires, both HudController, match the 2 handlers; unchanged). The trail parts are client-only under the local Camera and are never replicated.
- Content (Minimal): no Beam, Decal, Texture, MeshPart, wedge or rbxassetid in either new module (Grep). The look is Neon boxes in pink-red #FF3B6B, orange #FF7A2F and yellow #FFD24A, with no coins, slots or gambling motif and no text. The only light change is a 3-step fade on single small chevrons at the window ends, about once per 0.9 s: no full-screen or high-rate flashing. Reduced motion stops the march.

VERIFIED CORRECT:
- Security:
  - Presentation only. GuideTrail's only Instance.new calls are the Folder and the Parts, in ensurePool at the tick. Its only SetAttribute calls are on GuideLayer. It has no remote, no task.*/wait, no loadstring and no server-visible write.
  - Balance.Guide.Trail holds tunables only; nothing sensitive sits in ReplicatedStorage.
- Isolation (focus 2):
  - GuideView.start reads Trail guarded (`(Balance.Guide :: any).Trail`, Enabled == true), then `pcall(require, …)`, then a table check, then `pcall(view.start, ui.layer)`. A missing module, a throw or a false start warns once ("trail") and leaves `_trail.view` nil.
  - applyCue's update and render's World-branch render are each in their own pcall. The first error sets `_trail.view = nil` (update also sets `onScreen = false`), warns once and runs `pcall(trailView.destroy)`. render resets `_trail.onScreen = false` every World frame before the call.
  - A trail error cannot reach the marker, edge, pointer or HUD. Both hooks sit inside the existing rebuild and render pcalls, after `updateWorldTarget` and before `renderWorld`.
  - Enabled=false or a missing module leaves only one table write per frame and a false branch in placeWorldCue: exactly the cycle-6 guide. GuideRules.validate is not called at runtime, so a missing Trail table cannot switch the guide off.
- One-cue rule (focus 4):
  - buildRoute draws only a World cue with a root, not at the helm, for Gangplank (off the ship, not in the water) or standing aboard with Ship/Jump or swimming with a Ladder target. Button, Wait, the helm (Gate), BoardPoint from off the ship and a ladder from dry land all hide in the same applyCue. Off destroys the pool.
  - MODE.Trail is reached only after the on-screen marker test and the `_atHelm` check, and only when `not behind and _trail.onScreen`. A target behind keeps the edge dock. renderWorld hides the marker and edge arrow for Trail.
- Memory and lifecycle (focus 3):
  - The pool is 1 Folder plus 8 x 3 Parts, built only in ensurePool at a Shown tick. Children are parented before the folder, and the folder is parented to CurrentCamera last.
  - Each part: Anchored, CanCollide/CanQuery/CanTouch false, CastShadow false, Locked, Neon, Transparency 1.
  - releasePool destroys the folder on Off and on a lost camera. onCameraChanged moves the folder, or releases it if the old camera took it. ensurePool rebuilds when the folder's Parent is nil.
  - ShipHud.ResetOnSpawn is false (inspected), so module state and the one session-long CurrentCamera connection never duplicate and no orphan folder is left on respawn.
  - Edit holds no GuideTrail folder (Camera children 0).
  - The ship cells clear on a new ship or HullRoot, and `_shipParams` is re-aimed there. The world filter list is rebuilt only when the character or Ships changes.
  - The world-cell cache is kept for the session per spec. It stays bounded because routes over MaxRouteStuds are dropped before any sampling.
- Per-frame cost (focus 1):
  - render → placeChevrons → countOnScreen: at most 8 chevrons, one `pcall(workspace.BulkMoveTo, …)` over the preallocated 24-entry arrays, at most 8 WorldToScreenPoint calls.
  - No raycast (surfaceAt reads the tick profile), no FindFirstChild or GetTagged, no Instance, table or string creation. Only CFrame values, which placement needs.
  - Color and Transparency are written only on change. debug.profilebegin/profileend enclose the body.
  - Skip condition (dirty, phase, feet in the route frame, HullRoot CFrame in the Ship frame):
    - Camera-only moves need no re-placement, and onScreen is still recomputed every frame.
    - A reduced-motion toggle changes the phase to 0, which forces a move.
    - Every update() on a Shown path and every hide() or pool rebuild set dirty.
    - A HullRoot or root that streams out or is replaced hits the early return. The next tick (at most 0.2 s at RefreshHz 5) hides the pool, or rebuilds against the new HullRoot.
  - Note for the architect: "a still player on a moored ship costs nothing" holds only under reduced motion. The march changes the phase every frame, so the single BulkMoveTo runs every frame, within the stated budget.
- Ride math (focus 7):
  - placeChevrons composes `hullCFrame * CFrame.lookAt(localP, localP + localDir)`, then the row offsets. It uses the same single `hullRoot.CFrame` read that converts the feet with PointToObjectSpace.
  - Profile heights are HullRoot-local: castShipCell uses PointToObjectSpace(hit).Y, and seaLocalY solves the sea plane in the HullRoot frame correctly.
  - Sloop template geometry, measured by corners in HullRoot space, matches the spec exactly:
    - hull x -10..10, z -32..32; ramp x -4..4, z 12..18 with tread tops 6/7/8; quarterdeck from z 18, top 8; deck 5;
    - MainMast x -1..1, z -3..-1; Capstan x -2..2, z -14..-10; HelmPedestal x -1..1, z 26..28; ladders x ±10..12, z -1..1;
    - BoardPoint (0, 8.5, 5).
  - The ship rays (from local y 14, Include {ship}) can only hit CanQuery parts: sails, AboardVolume, HelmWheel, HelmSeat and Bowsprit are CanQuery false. Rails at 7-8 and 10-11 are rejected by settle (rise over 1.5).
  - The jump route passes the rail gap at z 3 (rails stop at z -5..5), then drops to the water.
  - World: pier decks x -12..12, top 4, z 100..244, so PierEntry (0, 246) and PierHalfWidth 12 fit. Gangplank tops are 5 (a rise of 1 is accepted). The bollards (top 6) and hut colliders are rejected by settle.
- Cross-system:
  - The GuideView TrailView signatures and argument order match GuideTrail's start/update/render/destroy.
  - GuideTrail uses GuideRules.Kind.Off/World and GuideRules.isOnScreen, and the GuideTrailRules API (newRoute, zone, shipEnd, ship/swim/worldRoute, setFeet, pointAt, window, slots, slotU, fade, band, settle, validate).
  - Balance.Guide.Trail has 39 keys, each equal to the Config table (1554-1566). deepFreeze covers Trail and ObstacleNames. REQUIRED_GUIDE_KEYS is 47 with "Trail", and validate() checks presence only.
  - The scripter's departures (a)-(i) are accepted: (a) TOUCH_STUDS fixes real HullRoot-space noise, and #1 builds on it; (b) and (c) are harmless supersets; (d) adds stricter validate rules; (e) the seg cache avoids allocation; (f) NoShape for a half-streamed ship; (g) the spec's named BulkMoveTo fallback; (h) and (i) are debug-attribute timing. Architect: fold them into the spec wording.
  - Scripter LOW #3 (a height sample exactly on a cell edge) is accepted as reported: visual only and rare, and the Mid-row buried check covers it.
  - Scripter LOW #4 (other characters are not excluded from world rays) is accepted. settle() rejects a cached head height along the route, and samples 1-2 never sit under a chevron at the tick, so only GuideTrailEnd's y can read it. No change this cycle.
- Conventions:
  - `--!strict` is line 1 of all 20 scripts (inventory).
  - #19 is a pure rename. A sed rename of the cycle-6 GuideView diffed against the new one shows only the ATTR/MODE declarations, `_trail`, the three hooks, MODE.Trail and comments.
  - Counted top-level locals: 198 (HEAD) and 187 (now), matching the scripter's +13 compiles / +14 fails.
  - #20 is comments only in GuideRules and GuideView: resolve, rudderCoach, edgePlacement and isOnScreen are byte-identical in the diff.
  - Every tunable is a Guide.Trail row. The module constants are named structural or art constants.
- Not confirmed (static read only; for roblox-playtester and computer-player):
  - Trail load at boot with no "GuideView: trail" or "GuideTrail:" warning (Test 8).
  - GuideMode Trail against Edge, and #2's blink (step-2 camera pan).
  - The march, and BulkMoveTo on Camera children under a live camera.
  - The ride probe on the sailing deck (step 6).
  - A CurrentCamera replacement.
  - Streaming: a world cell sampled before its pier section streams in caches sea level for the session, so a chevron there would sit under the pier. The Trail snippet's buried=0 reads at spawn and on the pier (step 1) cover it.
  - The step 8-9 swim reads, which should give `Feet>LadderPort` or `Feet>HullA>LadderPort` only after #1.

WAITING ON AIDEN:
- None

FIX ORDER: #1 now (GuideTrailRules only; then re-run the GuideTrailRules check with the 3 added rows: 0 failed), then #2 at the scripter's next touch of GuideTrail (independent of #1). Architect: fold #1's rule, #2's hold and departures (a)-(i) into Scripts Detail.

VERDICT: NEEDS FIXES
