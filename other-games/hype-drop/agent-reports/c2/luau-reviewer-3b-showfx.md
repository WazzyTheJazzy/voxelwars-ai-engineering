=== REVIEW REPORT ===
Cycle: 2 (HYPE DROP: sound, polish and "Showtime" moments), review round 3b
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c2/luau-reviewer-3b-showfx.md
Architecture: T-Interactive/games/drop/reports/c2/roblox-architect-showtime.md (FD1, FD3, FD6, FD8, Risk Areas); T-Interactive/games/drop/reports/c2/experience-designer-build.md (BUILT, HANDOFF); T-Interactive/games/drop/experience-spec-showtime.md (principles, looks, 7.1); base T-Interactive/games/drop/architecture.md by reference (the Showtime document wins for this feature)
Task: round 3b: Client.ShowFx (new in run S4, 2,149 lines) in full, its callees, the instances it expects, and its API as Client.Showtime calls it; fix #2 re-checked
Scope: MEDIUM — 2 scripts read in full (Client.ShowFx 2,149 lines; DropClient 367 lines) plus targeted reads of StageFx (governor 690-754, venue lights 1750-1904, arena flashes 2225-2275 and 3120-3160, lifecycle and onRender 3800-3927), ClientState (signals, readers, wallDockX, countInStart), CrowdFx.backRowHands, Sfx.play, Showtime (ShowFxApi, fx(), endPlay, setLetterbox, onTap and every ShowFx call site) and StageService.setBackdrop/flushSwaps; 31 integration points checked; 19 read-only Studio calls. Out of scope: Showtime's own logic and the config rows (round 3a); StageFx, CrowdFx and Hud internals beyond the contracts ShowFx uses (round 2).
Completeness: ShowFx read 1-2150 in the offline tree (2,149 lines plus the final newline; "return ShowFx" also read in Studio at 2149). The tree is byte-identical to Studio (Game Master's FNV proof) and every line cited below was re-read in Studio with script_read (ShowFx 877-889, 1312-1323, 1582-1614, 1664-1692, 1826-1849, 2132-2150; Showtime 1700-1712). The callees in the S4 tree match run S3's final tree byte for byte (StageFx, ClientState, CrowdFx, Sfx, CameraRig, DropClient: cmp).
Play session: none (get_studio_state: Edit only); Edit reads only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- remote-audit 0 (6 handlers, 6 callers), exploit-lint 0, content-lint 0, schema-guard 0 (v1), selene 0, stylua 0; 32 files. ShowFx adds no remote, DataStore call, asset id or product, so no gate id applies to it. The issues below are the ones the gates cannot see.

ISSUES: 8 (CRITICAL 0, HIGH 1, MEDIUM 2, LOW 5)

#1 [HIGH]: A skipped Boss Victory never lands its trophy on the plate
Location: StarterPlayer.StarterPlayerScripts.Client.ShowFx:1829-1849 (landTrophy), with placeTrophy 1822-1827 and onRender 2139-2146   (mirror: StarterPlayer/StarterPlayerScripts/Client/ShowFx.luau:1836)
Expected: FD3.3 plus the skip rule (FD1 "end state at once", spec "Any tap skips to the end state"): after a skip the trophy stands on the NamePlate until the count-in. Showtime's finish (Showtime 1706-1710) calls trophy() and then ShowFx.trophyFinish(booth) for exactly that.
Actual: landTrophy moves the trophy only by queueing its parts in _moveParts/_moveCFrames (placeTrophy). Those lists are applied only by moveAll at the end of ShowFx.onRender, and onRender clears them first (2139-2140). trophyFinish always runs outside that window:
- a skip comes from Showtime.onTap (2578), which runs synchronously when BeatInput publishes a tap (ClientState.publishPrediction), in the input phase before the render step;
- a window close runs in Showtime.onRender, after ShowFx's.
So the next ShowFx.onRender clears the queued move, and `landed = true` stops stepTrophies from placing the trophy again. Outside Reduced Motion the trophy stays where it was:
- skip before t.trophy 1.8 s: the finish first builds the trophy at `from` (plate top − TrophyRiseStuds = y 2.7 on Booth4). Studio check: its cup centre (y 3.25) is inside Workspace.Map.Arena.StageDeck, so it is never seen;
- skip from 1.8 to 2.8 s: it freezes half-risen inside the plate.
TrophiesRisen still counts +1. That counter is the only thing W9's "the trophy stood on the plate" measured.
Impact: A skip arms about 1.15 s into the moment (the bars' Settle 0.35 s plus SkipArmSeconds 0.8; W9 saw SkipHint at 1.29 s), and any tap skips. A player who keeps tapping through the Gap therefore usually skips inside the 1.15-2.8 s window, so the first boss win's lasting reward visual is missing for the rest of the Gap. Reduced Motion is not affected (that trophy is built at `to` and only fades in).
Fix: luau-scripter — in landTrophy, place the model directly with PivotTo instead of queueing a BulkMoveTo entry. A landing happens once per trophy; the per-frame rise keeps using placeTrophy.
Current code:
```lua
local function landTrophy(trophy: Trophy)
	trophy.landed = true
	for _, part in trophy.parts do
		if part.LocalTransparencyModifier ~= SHOWN then
			part.LocalTransparencyModifier = SHOWN
		end
	end
	placeTrophy(trophy, trophy.to)
	local emitter = trophy.burst
	if emitter == nil or trophy.burstBase <= 0 then
		return
	end
	local factor = ClientState.qualityScale() * (if trophy.rm then Fx.RmBurstFactor else 1)
	local count = math.min(Fx.MaxBurstParticles, math.ceil(trophy.burstBase * factor))
	local burst: ParticleEmitter = emitter
	StageFx.flashSoon(boothKey(trophy.booth), function()
		if burst.Parent and count > 0 then
			burst:Emit(count)
		end
	end)
end
```
Replacement code (complete function, paste as-is):
```lua
local function landTrophy(trophy: Trophy)
	trophy.landed = true
	for _, part in trophy.parts do
		if part.LocalTransparencyModifier ~= SHOWN then
			part.LocalTransparencyModifier = SHOWN
		end
	end
	-- placed at once, not through the frame's BulkMoveTo list: a skip lands it from outside onRender
	-- (Showtime.onTap, Showtime.onRender), and onRender clears that list before it moves anything
	trophy.model:PivotTo(trophy.to)
	local emitter = trophy.burst
	if emitter == nil or trophy.burstBase <= 0 then
		return
	end
	local factor = ClientState.qualityScale() * (if trophy.rm then Fx.RmBurstFactor else 1)
	local count = math.min(Fx.MaxBurstParticles, math.ceil(trophy.burstBase * factor))
	local burst: ParticleEmitter = emitter
	StageFx.flashSoon(boothKey(trophy.booth), function()
		if burst.Parent and count > 0 then
			burst:Emit(count)
		end
	end)
end
```
Verify (playtester): walkthrough step 9 (Showtime BossVictory long, then Track). Press Space as soon as SkipHint shows (about 1.3 s). On the Client, Workspace.Map.Booths.Booth4.ClientFx.ShowTrophy:GetPivot().Y should read the NamePlate top, 6.0. Today it reads 2.7.

#2 [MEDIUM]: A skip's end state bypasses the flash governor (VOLT's black cut, the venue build's finish)
Location: StarterPlayer.StarterPlayerScripts.Client.ShowFx:877-889 (wallFinish), 1312-1323 (finishBuild); callers 1490-1493, 1765-1769, 1804   (mirror: StarterPlayer/StarterPlayerScripts/Client/ShowFx.luau:884, 1313)
Expected: every switch a player could read as a flash goes through StageFx.flashSoon, at most one extreme per 1 / Fx.MaxFlashHz (0.333 s) per key. Sources: ShowFx's own header (32-37), FD1 (E7, RB15), the spec ("Light that never strobes") and Risk Areas ("Photosensitivity"). StageFx already governs its half of the same skip (holdVenueLights false → releaseHold → flashSoon).
Actual:
- (a) wallFinish, which Showtime's VOLT finish runs on a skip (Showtime 1591), hides Glitch, the slices and the eyes in one frame. Glitch is NightInk #0b0716 at BackgroundTransparency 0 over the whole 0.18 × 1 section (34.6 × 24 studs). A skip from about 1.15 s to 1.9 s therefore cuts from black to the lit wall in one frame, under the VoltWall shot (FOV 42, aimed at the wall), where that section fills most of the view. From 1.6 s the cut also lands within 1/3 s of wallReveal's governed onset.
- (b) finishBuild runs on a skip through venueFinish, and also on the owner-change, replaced, Playing and dropped-pending paths. In one ungoverned frame it shows every part still hidden (the Neon parts come last in build order, e.g. the club's NeonArch and BackGlow) and destroys the ScanPlane (Neon LaserCyan, 24 × 0.15 × 8, Transparency 0.35), the ForceField holograms and the old copy. A skip during the rise can land that switch within a frame of a governed piece reveal.
Impact: the photosensitivity guarantee breaks on the common skip path: VOLT Entrance long plays every session until the first win, and every Venue Unlock long can be skipped. Each change is single and not full-screen white or red, so this is a contract breach, not a strobe.
Fix: luau-scripter — wallFinish fades the glitch, slices and eyes out over Motion.Leave, as wallClear already does (a fade is not an extreme). finishBuild takes the build out of _builds at once and lands its end state through the governor, with an at-once path for three callers: the booth is gone, a step failed, a Dev replay.
Current code (1), wallFinish:
```lua
-- Showtime (a skip): VOLT's glitch, shades and sparks end at once.
function ShowFx.wallFinish()
	local wall = bindWall()
	if wall == nil then
		return
	end
	_glitchStepAt = math.huge
	setGroup(wall.glitch, HIDDEN)
	setGroup(wall.slices, HIDDEN)
	setGroup(wall.eyes, HIDDEN)
	restSlices(wall)
	restSparks(wall)
end
```
Replacement code (1), complete function:
```lua
-- Showtime (a skip, or the moment's end): VOLT's glitch, shades and sparks go. The black, the slices
-- and the shades fade out over Motion.Leave as wallClear's do: a one-frame cut from black to the lit
-- wall would be a brightness extreme the governor never saw (under the VoltWall shot it fills the view).
function ShowFx.wallFinish()
	local wall = bindWall()
	if wall == nil then
		return
	end
	_glitchStepAt = math.huge
	restSlices(wall)
	for _, group in { wall.glitch, wall.slices, wall.eyes } do
		if groupShowing(group) then
			fadeGroup(group, HIDDEN, Motion.Leave.seconds, Motion.Leave)
		end
	end
	restSparks(wall)
end
```
Current code (2), finishBuild:
```lua
-- The build ends at once: the stand-ins go and every new part shows as built.
local function finishBuild(build: Build)
	destroyShutter(build)
	destroyPlane(build)
	destroyCopy(build)
	for _, piece in build.pieces do
		showPiece(piece)
	end
	if _builds[build.booth] == build then
		_builds[build.booth] = nil
	end
end
```
Replacement code (2), complete block (two functions in place of the one):
```lua
-- The build's stand-ins go and every new part shows as built.
local function settleBuild(build: Build)
	destroyShutter(build)
	destroyPlane(build)
	destroyCopy(build)
	for _, piece in build.pieces do
		showPiece(piece)
	end
end

-- The build ends: it leaves _builds at once, and its end state (the rest of the room on; the plane,
-- the holograms, the shutter and the copy gone) lands as one governed switch: now, or at the latest
-- 1 / Fx.MaxFlashHz later. now: at once, for a booth that is gone, a step that failed, or a Dev
-- replay that hides the same parts again next.
local function finishBuild(build: Build, now: boolean?)
	if _builds[build.booth] == build then
		_builds[build.booth] = nil
	end
	if now then
		settleBuild(build)
		return
	end
	StageFx.flashSoon(build.key, function()
		local ok, err = pcall(settleBuild, build)
		guard("a venue finish", ok, err)
	end)
end
```
Current code (3), the three callers that stay at once (venueReplay 1490-1493, stepBuild 1765-1769, stepBuilds 1804):
```lua
	local existing = _builds[boothIndex]
	if existing then
		finishBuild(existing)
	end
```
```lua
	local model = build.model
	if model.Parent == nil then
		finishBuild(build)
		return
	end
```
```lua
			pcall(finishBuild, build)
```
Replacement code (3):
```lua
	local existing = _builds[boothIndex]
	if existing then
		finishBuild(existing, true)
	end
```
```lua
	local model = build.model
	if model.Parent == nil then
		finishBuild(build, true)
		return
	end
```
```lua
			pcall(finishBuild, build, true)
```
Verify (playtester): two skips.
- VoltEntrance long at about 1.3 s: Glitch.BackgroundTransparency climbs 0 → 1 over 0.2 s instead of jumping.
- VenueUnlock long at about 2.5 s: the rest of the room, the plane's removal and StageFx's light release land in one frame. W8, X1, X5 and W10 do not change: their finish comes after the build has completed.

#3 [MEDIUM]: The default Print build makes three ungoverned switches in every Venue Unlock
Location: StarterPlayer.StarterPlayerScripts.Client.ShowFx:1657-1693 (stepPlane: the old copy's swap to the hologram look 1679-1685, the plane's removal 1687-1691), 1582-1614 (venueBuild: destroyCopy at 1587), OldPart 127-128, copyOld 1233-1238   (mirror: StarterPlayer/StarterPlayerScripts/Client/ShowFx.luau:1681, 1690, 1587)
Expected: as #2. The header names "the scan plane, a hologram" among the governed switches, and fix #2 already routes the rise's reveals through flashSoon.
Actual: three switches skip the governor.
- (a) On the down sweep, each old part switches to ForceField Ultraviolet in the frame the plane passes its centre. By the template geometry, a club → festival build swaps the club Shell (22 × 15.2) at about 0.82 s and the Neon NeonArch (10.9 × 13.2) at about 0.92 s, 0.1 s apart.
- (b) At the end of the rise, destroyPlane removes the Neon plane at once, about 0.05 s after the last governed reveal: the festival's FestoonLights are asked for 1.94 s into the rise and held to 1.95 s; the plane goes at 2.0 s.
- (c) venueBuild destroys what is left of the old copy at once (its last part is still in its 0.2 s fade at 1.6 s), while the governor may hold the holograms' arrival. For up to 1/3 s the facade then shows neither the copy nor the holograms.
Impact: in the default style every Venue Unlock has these ungoverned switches on your booth. How close they land depends on the rooms' geometry: club → festival puts two extremes 0.1 s apart, and the plane's removal comes 0.05 s after a reveal. The facade can also go empty for a few frames.
Fix: luau-scripter — three changes:
- the down sweep counts each part and lands its swap through flashSoon (fix #2's pattern; swaps in the same frame are one flash);
- the plane's removal goes through flashSoon with an identity check;
- venueBuild hands the old copy over to the holograms inside one governed callback.
Current code (type and copy constructor, 127-128 and 1233-1238):
```lua
-- One part of the old Backdrop's client copy.
type OldPart = { part: BasePart, faces: { Decal }, centreY: number, fadeAt: number }
```
```lua
			table.insert(build.oldParts, {
				part = descendant,
				faces = faces,
				centreY = descendant.Position.Y,
				fadeAt = math.huge,
			})
```
Replacement code (type and copy constructor):
```lua
-- One part of the old Backdrop's client copy.
type OldPart = {
	part: BasePart,
	faces: { Decal },
	centreY: number,
	fadeAt: number, -- os.clock its fade began (math.huge: not yet)
	swapping: boolean, -- the plane passed it: its swap to the hologram look waits on the governor
}
```
```lua
			table.insert(build.oldParts, {
				part = descendant,
				faces = faces,
				centreY = descendant.Position.Y,
				fadeAt = math.huge,
				swapping = false,
			})
```
Current code (stepPlane, 1657-1693):
```lua
local function stepPlane(build: Build, now: number)
	local plane = build.plane
	if plane == nil or not build.planeMoving then
		return
	end
	local u = if build.planeSeconds > 0 then (now - build.planeAt) / build.planeSeconds else 1
	local y = build.planeFrom + (build.planeTo - build.planeFrom) * math.clamp(u, 0, 1)
	table.insert(_moveParts, plane)
	table.insert(_moveCFrames, CFrame.new(build.cx, y, build.centreZ))
	if build.planeUp then
		for _, piece in build.pieces do
			if not piece.shown and y >= piece.centreY then
				-- counted now; the governor may hold its flash a few frames, and the part turns
				-- real whenever it lands (showPiece is idempotent; a finish may have done it first)
				piece.shown = true
				StageFx.flashSoon(build.key, function()
					showPiece(piece)
				end)
				popSound(build)
			end
		end
	else
		for _, old in build.oldParts do
			if old.fadeAt == math.huge and y <= old.centreY and old.part.Parent then
				holoLook(old.part)
				table.clear(old.faces) -- holoLook took its Decals off
				old.fadeAt = now
			end
		end
	end
	if u >= 1 then
		build.planeMoving = false
		if build.planeUp then
			destroyPlane(build)
		end
	end
end
```
Replacement code (stepPlane, complete function):
```lua
local function stepPlane(build: Build, now: number)
	local plane = build.plane
	if plane == nil or not build.planeMoving then
		return
	end
	local u = if build.planeSeconds > 0 then (now - build.planeAt) / build.planeSeconds else 1
	local y = build.planeFrom + (build.planeTo - build.planeFrom) * math.clamp(u, 0, 1)
	table.insert(_moveParts, plane)
	table.insert(_moveCFrames, CFrame.new(build.cx, y, build.centreZ))
	if build.planeUp then
		for _, piece in build.pieces do
			if not piece.shown and y >= piece.centreY then
				-- counted now; the governor may hold its flash a few frames, and the part turns
				-- real whenever it lands (showPiece is idempotent; a finish may have done it first)
				piece.shown = true
				StageFx.flashSoon(build.key, function()
					showPiece(piece)
				end)
				popSound(build)
			end
		end
	else
		for _, old in build.oldParts do
			if not old.swapping and y <= old.centreY and old.part.Parent then
				-- counted now; the swap to the hologram look is a colour switch, so it lands
				-- through the governor (one flash with the others of that frame), then fades
				old.swapping = true
				StageFx.flashSoon(build.key, function()
					if old.part.Parent then
						holoLook(old.part)
						table.clear(old.faces) -- holoLook took its Decals off
						old.fadeAt = os.clock()
					end
				end)
			end
		end
	end
	if u >= 1 then
		build.planeMoving = false
		if build.planeUp then
			-- the Neon plane going is a brightness switch too: governed, after every reveal it passed
			StageFx.flashSoon(build.key, function()
				if build.plane == plane then
					destroyPlane(build)
				end
			end)
		end
	end
end
```
Current code (venueBuild, 1582-1614):
```lua
function ShowFx.venueBuild(boothIndex: number, seconds: number, stepSeconds: number)
	local build = _builds[boothIndex]
	if build == nil or build.state ~= STATE_SWAPPED then
		return
	end
	destroyCopy(build)
	if build.style == Values.VenueBuildPrint and not build.rm and _fx[FX.ScanPlane] ~= nil then
		local holos: { { piece: Piece, holo: BasePart } } = {}
		local folder = clientFx(build.model)
		for _, piece in build.pieces do
			local copy = if not piece.shown and piece.holo == nil then piece.part:Clone() else nil
			if copy then -- nil too for a part that is not Archivable: it turns real as the plane passes
				holoLook(copy)
				copy.Name = NAME.Hologram
				copy.LocalTransparencyModifier = SHOWN
				piece.holo = copy
				table.insert(holos, { piece = piece, holo = copy })
			end
		end
		StageFx.flashSoon(build.key, function()
			for _, item in holos do
				if item.piece.holo == item.holo then
					item.holo.Parent = folder
				end
			end
		end)
		startPlane(build, Stage.DeckTopY, build.newTop, seconds, true)
		return
	end
	build.stepSeconds = math.max(stepSeconds, 0)
	build.stepAt = os.clock()
	build.nextPiece = 1
end
```
Replacement code (venueBuild, complete function):
```lua
function ShowFx.venueBuild(boothIndex: number, seconds: number, stepSeconds: number)
	local build = _builds[boothIndex]
	if build == nil or build.state ~= STATE_SWAPPED then
		return
	end
	if build.style == Values.VenueBuildPrint and not build.rm and _fx[FX.ScanPlane] ~= nil then
		local holos: { { piece: Piece, holo: BasePart } } = {}
		local folder = clientFx(build.model)
		for _, piece in build.pieces do
			local copy = if not piece.shown and piece.holo == nil then piece.part:Clone() else nil
			if copy then -- nil too for a part that is not Archivable: it turns real as the plane passes
				holoLook(copy)
				copy.Name = NAME.Hologram
				copy.LocalTransparencyModifier = SHOWN
				piece.holo = copy
				table.insert(holos, { piece = piece, holo = copy })
			end
		end
		-- one governed switch: what is left of the old room's copy goes in the frame the holograms
		-- come, so the facade is never empty while the governor holds them
		local oldCopy = build.copy
		StageFx.flashSoon(build.key, function()
			if oldCopy ~= nil and build.copy == oldCopy then
				destroyCopy(build)
			end
			for _, item in holos do
				if item.piece.holo == item.holo then
					item.holo.Parent = folder
				end
			end
		end)
		startPlane(build, Stage.DeckTopY, build.newTop, seconds, true)
		return
	end
	destroyCopy(build)
	build.stepSeconds = math.max(stepSeconds, 0)
	build.stepAt = os.clock()
	build.nextPiece = 1
end
```
Notes: stepCopy needs no change. A part whose swap is still waiting keeps the copy alive (its amount stays 0, so `remaining` is true) until its swap and fade, or until the handover destroys it in the holograms' frame. Verify (playtester): rerun X5 with a frame watcher on Booth4.ClientFx.ShowOldBackdrop and ShowScanPlane. Hologram swaps and the plane's removal should land at least 0.33 s from the previous governed change, and some ShowHologram or ShowOldBackdrop part should show in every frame from 1.6 s until the first reveal.

#4 [LOW]: VOLT's second spark pass starts 0.3 s after the first, inside the governor's 1/3 s
Location: StarterPlayer.StarterPlayerScripts.Client.ShowFx:867 (wallSparks) and stepSparks 910-938; Balance.Showtime.SparkPassGapSeconds   (mirror: StarterPlayer/StarterPlayerScripts/Client/ShowFx.luau:867)
Expected: spark passes at least 1 / Fx.MaxFlashHz apart (the first pass is governed).   Actual: stepSparks switches pass 2 on by itself at the first pass + 0.3 s, ungoverned. The sparks are 0.6-stud squares (0.017 × 0.025 of the section) at constant colour.
Impact: small; it is one more ungoverned onset on the wall.
Fix: luau-scripter — in ShowFx.wallSparks replace `spark.at = now + pass * Showtime.SparkPassGapSeconds` with `spark.at = now + pass * math.max(Showtime.SparkPassGapSeconds, 1 / Fx.MaxFlashHz)`, and set Balance.Showtime.SparkPassGapSeconds = 0.34 so the row says what plays.

#5 [LOW]: Under Reduced Motion the Shutter's ribs and pink glow switch on and off in one frame, ungoverned
Location: StarterPlayer.StarterPlayerScripts.Client.ShowFx:1648-1651 (stepShutter), 1565-1571 (venueShutterUp)   (mirror: StarterPlayer/StarterPlayerScripts/Client/ShowFx.luau:1650, 1569)
Expected: Reduced Motion is fades only, and every switch is governed.   Actual: the Ribs SurfaceGui (LightInfluence 0, with BottomGlow #ff3da8 across the door's bottom) turns on in one frame when the door has faded in, and off in one frame when the roll-up starts. Only the Shutter style is affected; Print is the default.
Impact: two small emissive pops per Reduced Motion Venue Unlock, if Aiden picks Shutter.
Fix: luau-scripter — route both switches through flashSoon. The door's fade-out starts in the frame the ribs go.
Current code (stepShutter):
```lua
	local ribs = build.ribs
	if ribs and not ribs.Enabled then
		ribs.Enabled = true
	end
```
Replacement code (stepShutter):
```lua
	local ribs = build.ribs
	if ribs and not ribs.Enabled then
		-- the ribs and their BottomGlow (LightInfluence 0) come on: one governed switch
		StageFx.flashSoon(build.key, function()
			if build.ribs == ribs and not build.shutterUp then
				ribs.Enabled = true
			end
		end)
	end
```
Current code (venueShutterUp):
```lua
	if build.rm then
		build.shutterFrom, build.shutterTo = SHOWN, HIDDEN
		local ribs = build.ribs
		if ribs then
			ribs.Enabled = false
		end
	else
```
Replacement code (venueShutterUp):
```lua
	if build.rm then
		build.shutterFrom, build.shutterTo = SHOWN, HIDDEN
		local ribs = build.ribs
		if ribs and ribs.Enabled then
			-- the ribs and their glow go first, as one governed switch; the door fades from that frame
			build.shutterAt = math.huge
			StageFx.flashSoon(build.key, function()
				ribs.Enabled = false
				if build.ribs == ribs then
					build.shutterAt = os.clock()
				end
			end)
		end
	else
```

#6 [LOW]: A governed change runs unguarded inside StageFx's frame, and a failing step leaves its clones up
Location: StarterPlayer.StarterPlayerScripts.Client.ShowFx: the 15 `StageFx.flashSoon(` calls (763, 806, 831, 843, 861, 1053, 1120, 1435, 1523, 1601, 1672, 1740, 1844, 2004, 2025), guard 324-330, onRender 2132-2147; StageFx flushDeferred 721-730 and onRender 3888-3894   (mirror: StarterPlayer/StarterPlayerScripts/Client/ShowFx.luau:2134)
Expected: "onRender is guarded part by part", and a step that errors inside its guard takes its clones down.
Actual:
- A deferred ShowFx change runs from StageFx.onRender's flush, after flushDeferred has already cleared that key's queue. A throw there would end StageFx's frame (no glow writes, no gear BulkMoveTo, no `_frame += 1`). It would also drop every later change waiting on the key, including StageFx's must-happen ones: endHush's restore and releaseHold.
- No current callback throws on any path I could build: each checks identity or Parent first. This part is defence.
- Separately, a failing stepWall, stepScreens, stepTrophies or stepPhones only warns, so the black, a close-up, a trophy or the phones would stay up. Only builds are finished on a fault (1801-1807).
Impact: none seen today; it is fault isolation for the module that shares StageFx's queue.
Fix: luau-scripter — three steps, in this order:
- first replace every `StageFx.flashSoon(` in ShowFx with `governed(` (15 today, 20 after #2, #3 and #5);
- then insert the helper below directly after `guard`. The helper itself calls StageFx.flashSoon, so it must go in after the replace;
- replace onRender.
Current code (insert after this function):
```lua
-- A failed part of a frame is reported once; the other parts keep running (review round 2).
local function guard(label: string, ok: boolean, err: unknown)
	if not ok and not _warned[label] then
		_warned[label] = true
		warn("ShowFx: " .. label .. " failed: " .. tostring(err))
	end
end
```
Replacement code (helper to insert after guard):
```lua
-- A change handed to the flash governor, guarded here: StageFx runs a deferred one inside its own
-- onRender, where a throw would end StageFx's frame and drop every change still queued on that key
-- (a hush's restore among them).
local function governed(key: string, apply: () -> ())
	StageFx.flashSoon(key, function()
		local ok, err = pcall(apply)
		guard("a governed change", ok, err)
	end)
end
```
Current code (onRender):
```lua
-- Every frame (after StageFx, before Showtime): the swap hiding first, then every running effect,
-- and one BulkMoveTo for the plane, the trophies and the phones. Each part runs on its own guard.
function ShowFx.onRender(_dt: number)
	if not (_ready and _started) then
		return
	end
	local now = os.clock()
	table.clear(_moveParts)
	table.clear(_moveCFrames)
	stepBuilds(now)
	guard("the wall", pcall(stepWall, now))
	guard("the screens", pcall(stepScreens, now))
	guard("the trophies", pcall(stepTrophies, now))
	guard("the phones", pcall(stepPhones, now))
	guard("the moves", pcall(moveAll))
end
```
Replacement code (onRender, complete function):
```lua
-- Every frame (after StageFx, before Showtime): the swap hiding first, then every running effect,
-- and one BulkMoveTo for the plane, the trophies and the phones. Each part runs on its own guard,
-- and a part that fails takes its clones down (a failing build is finished in stepBuilds).
function ShowFx.onRender(_dt: number)
	if not (_ready and _started) then
		return
	end
	local now = os.clock()
	table.clear(_moveParts)
	table.clear(_moveCFrames)
	stepBuilds(now)
	local ok, err = pcall(stepWall, now)
	if not ok then
		guard("the wall", ok, err)
		_glitchStepAt = math.huge
		local wall = _wall
		if wall then
			wall.layer.Visible = false
		end
	end
	ok, err = pcall(stepScreens, now)
	if not ok then
		guard("the screens", ok, err)
		for index in table.clone(_screens) do
			pcall(stopScreens, index)
		end
	end
	ok, err = pcall(stepTrophies, now)
	if not ok then
		guard("the trophies", ok, err)
		for index in table.clone(_trophies) do
			pcall(destroyTrophy, index)
		end
	end
	ok, err = pcall(stepPhones, now)
	if not ok then
		guard("the phones", ok, err)
		pcall(ShowFx.phonesStop)
	end
	guard("the moves", pcall(moveAll))
end
```

#7 [LOW]: The trophy's emitter relies on FindFirstChildWhichIsA's return being typed (strict, not confirmed)
Location: StarterPlayer.StarterPlayerScripts.Client.ShowFx:1884, read at 1898 (`burst = emitter` into `ParticleEmitter?`)   (mirror: StarterPlayer/StarterPlayerScripts/Client/ShowFx.luau:1884)
Expected: no strict-mode error.   Actual: if the checker types FindFirstChildWhichIsA as `Instance?`, 1898 is "Type 'Instance?' could not be converted into 'ParticleEmitter?'". No Luau analyzer exists on this machine (none on PATH, none in pipeline/vendor), so this is a read, not a run. It has no runtime effect.
Fix: luau-scripter — replace `local emitter = if burstPoint then burstPoint:FindFirstChildWhichIsA("ParticleEmitter") else nil` with the two lines `local found = if burstPoint then burstPoint:FindFirstChildWhichIsA("ParticleEmitter") else nil` and `local emitter: ParticleEmitter? = if found then found :: ParticleEmitter else nil`. The change is a no-op if the checker already types the call.

#8 [LOW]: ShowFx.venueSwapped is never called
Location: StarterPlayer.StarterPlayerScripts.Client.ShowFx:1502-1506; StarterPlayer.StarterPlayerScripts.Client.Showtime:90 (ShowFxApi field)   (mirror: StarterPlayer/StarterPlayerScripts/Client/ShowFx.luau:1503)
Expected: no dead API.   Actual: no script calls venueSwapped (grep over all 32 files); Showtime finds swaps through its own backdropOf.
Fix: luau-scripter — delete the five lines from `-- Showtime: whether the booth's new Backdrop has arrived (hidden, waiting to build).` to the `end` of ShowFx.venueSwapped, and the line `venueSwapped: (boothIndex: number) -> boolean,` in Showtime's ShowFxApi type.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService (script_grep: one `MarketplaceService.ProcessReceipt =` assignment); ShowFx grants nothing. The only PurchaseFinished handler is the server's game-pass handler in MonetizationService; the Panels hit is a comment.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService
- PolicyService: not applicable, no paid random items or trading (Products.luau: "Nothing random is sold"). Gear Unbox presents the known piece the player bought with Cheers (ProgressionService Gear_Buy) after the server's GearLanded. The close-up shows that one piece turning at 0.15 rev/s with a "NEW" caption and a hard cut in and out: no roulette, spin-through, rarity or suspense.
- Free text between players: none; no TextBox in the place (search_game_tree: only a Studio plugin's TextBox under RobloxPluginGuiService). ShowFx writes only Content copy (ShowNext, ShowBpm through Showtime; ShowScreenNew) and count digits.
- Client-supplied amount/reward/position/outcome: none; ShowFx has no remote (no FireServer or InvokeServer), and it presents only what the server decided on this client's copy of the world.

VERIFIED CORRECT:
- Security: ShowFx is presentation only, with no remote, no server state, no DataStore, no purchase and no PolicyService path. Every instance it touches is this client's copy.
- Data: not applicable (no DataStore; schema-guard v1 untouched).
- Memory and lifecycle:
  - Connections: two module-lifetime connections (ClientState.BoothAttribute → onOwnerChanged; ClientState.SetState → finish swapped builds at Playing). There is no per-moment Connect and no task.* thread, so nothing needs cancelling.
  - Where clones live: only under Booth<i>.ClientFx (ShowOldBackdrop, ShowHologram, ShowShutter, ShowScanPlane, ShowTrophy, ShowPhone1..12) or a ShowView (Preview, PreviewCamera).
  - No duplicates: at most one build, one trophy and one screen show per booth (destroyTrophy and stopScreens run before a new one); one phone pool of 12, reused (phonesStop runs first); one plane per build (the down sweep's plane is reused for the rise); one hologram per piece (`piece.holo == nil`); one copy per build.
  - What removes them:
    - venueFinish: skip, normal end, card version, dropped pending;
    - an owner change: build, trophy, screens and phones;
    - a Backdrop replaced again, or 10 s after the swap;
    - the next track playing;
    - a build step error;
    - the booth model gone.
  - What winds down by itself: trophies fade at the count-in and are destroyed; phones are unparented; Show frames hide after UnboxScreenSeconds.
  - _views keeps one Preview per ShowView it served. A destroyed own-booth viewport stays referenced, which is bounded by the number of GearUnbox calls.
- Fix #2 and deferred calls:
  - Fix #2 is correct and idempotent: shown is set before scheduling, the callback runs showPiece unconditionally, and repeat calls re-assert the same state with the hologram destroyed once.
  - None of the 15 flashSoon sites sets a flag after scheduling. The other deferred calls guard by identity: openShutter (build.shutter), startPlane (build.plane), venueBuild (piece.holo), screenShow (_screens[booth]), phones and phonesStop (_phones); stepPieces sets shown before scheduling.
  - wallFinish and wallClear run at once and could overtake a deferred wall callback. That cannot happen today: StageFx flashes "booth0" only for headline drops, which never start in a Gap.
- Cross-system:
  - API and gating:
    - Showtime's ShowFxApi (Showtime 70-99) matches all 22 ShowFx signatures by name, parameter order and return type.
    - Every call site (1394, 1434-1531, 1582-1647, 1696-1749, 1837-1853, 1920-1959, 1974-2028, 2195-2256, 2332-2339) goes through fx(), which checks ShowFx.ready(), and `if showFx`.
    - ready() is `_ready` (set at the end of init) and `_started` (set at the end of start), and onRender returns until both are set.
    - DropClient pcalls require, init, start and onRender per module (ShowFx optional), so a failed ShowFx leaves Showtime's card versions running. The swap then simply shows, with no wall, screens, build, trophy or phones.
    - Quality and motion gates: Low skips the screen close-up and ShowPhone parts (Showtime 1852, 1958; X6). Reduced Motion gives fades only, with no slices, sparks, pops, turns, plane, roll or rise (the #5 ribs excepted).
  - Callee contracts:
    - StageFx.flashSoon(key, apply) (752): ShowFx's keys "booth0" and "booth<i>" equal StageFx's boothKey (558); per-key FIFO; same-frame changes merge into one flash.
    - ClientState readers exist with the shapes used: find and need return any; finite, color, ease (clamped), tweenInfo, booth, boothCentreX, headlineScreen, wallDockX, trackIndex (0 without a track), serverNow, qualityScale, playing, the Context type. Signals pcall each handler.
    - CrowdFx.backRowHands returns a pooled list that ShowFx reads in the same frame.
    - Sfx.play(key, {speed, noJitter}) matches PlayOptions, and BuildPop and BuildPopAlt are in Audio.Sfx.
    - ShowFx makes no CameraRig call; Showtime owns the shots.
  - Config keys present:
    - Balance.Fx: HologramMaterial, HologramTransparency, HologramFallbackTransparency, RmBurstFactor, MaxBurstParticles, MaxFlashHz.
    - Balance.Motion: Pop, Settle, Leave, Beat.
    - Balance.Showtime: GlitchMaxStepHz 2, SparkPasses 2, SparkPassGapSeconds, ShutterGapStuds, TrophyRiseStuds 3.3, TrophyRiseSeconds, PhoneLightsMax 12, PhoneLiftStuds.
    - Other Balance rows: Stage.DeckTopY and VenuePivotZ, Audit.VenueHalfDepth and VenueMaxY, Audio.BuildPopSpeedStep and BuildPopSpeedMax, Ui.IconFov, IconFill, IconPitchDegrees and PopFromScale, Set.ShowtimeGapSeconds.
    - Assets: Fx (ScanPlane, VenueShutter, TrophyRise, PhoneLight), ScreenGuis, ShowLayer.
    - Content: Values.VenueBuildPrint and VenueBuildShutter, Attributes.SpawnBeat and OwnerUserId, Palette.Ultraviolet and LaserCyan, Copy.ShowScreenNew.
  - Instances in Studio (Edit), the ShowLayer:
    - ShowLayer: z 6, Visible false. HeadlineGui uses ZIndexBehavior Sibling and PixelsPerStud 10 on a 1920 × 240 canvas (192 × 24 studs).
    - NextPlate with an Edge UIStroke.
    - Glitch (StepHz 2, StepScale 0.06) with Slice1..6, each with a RestX attribute and a 2 px LaserCyan Edge Frame, so SHADE_BACKGROUND fades it.
    - Eyes (FadeSeconds 0.3): GlintH and GlintV fade; the Glint holder stays clear.
    - Sparks: 1 × 1 of the layer, so layerScalePerStud's per-layer scale holds; DriftMinStuds 1, DriftMaxStuds 2, DriftSeconds 0.6; Spark1..8.
    - Title, Sub, and Count with PopScale and Stroke.
  - Other instances in Studio:
    - Show frames: Show, ShowView (TurnRevPerSecond 0.15) and ShowCaption ("NEW") on ScreenL and ScreenR of the ledpanels and jumbotrons in both Templates.Gear and Assets.GearPreview, 8 of 8.
    - Fx templates:
      - ScanPlane: Part, Neon #2ef2ff, 24 × 0.15 × 8, Transparency 0.35, anchored, no collide, query or touch.
      - VenueShutter: Door 22 × 18 × 0.2, Ribs on the Back face, RolledStuds 0.4.
      - TrophyRise: Base (primary part), Cup, Handles; Base.Burst.Sparkles with BurstCount 16, Enabled false.
      - PhoneLight: Neon, AltEvery 3, AltPalette LaserCyan.
    - Venue templates: 3-6 parts each, all Archivable, no nested parts, no SurfaceGui or Beam.
    - Workspace.StreamingEnabled is false.
  - The swap is hidden before its first rendered frame, for Print and Shutter alike:
    - the server destroys the old Backdrop and parents the new one in one frame (StageService 289-308);
    - stepBuild runs in DropClient's render step (Camera + 1), before the frame renders;
    - it hides every new BasePart and its Decal and Texture children with LocalTransparencyModifier, with the copy shown in the same frame;
    - Showtime's step 0 (venueDown) always comes later in that frame.
- Photosensitivity (beyond #2-#5):
  - Governed: the wall count, the glitch onset, the eyes, the reveal, the sparks' first pass, the screen cut in and out, the shutter onset, the plane onset, the hologram onset, every piece reveal and pop onset, the trophy burst, and the phones on and off.
  - Glitch slices step at most twice a second (min of StepHz 2 and GlitchMaxStepHz 2), sideways at steady brightness.
  - Count digits are at least 0.41 s apart (the fastest track is 145.13 BPM).
  - No full-screen white or red: the glitch is NightInk, and the white phones are small parts.
- Performance:
  - One BulkMoveTo per frame (plane, trophies, phones), and its lists are cleared, not created.
  - An idle frame allocates nothing.
  - Loops are bounded: at most 8 booths × 6 parts, 6 groups, 8 sparks, 4 views, 8 trophies × 3 parts, and 12 phones.
  - Properties are written only on change (setHidden, applyShades, setRoots, docking X).
- Conventions:
  - --!strict on line 1; no wait, spawn, delay or task.*; Instance.new then Parent; typed public API.
  - Every tunable comes from Balance, Content or the built attributes; descriptive clone names.
  - StyLua (column_width 100, tabs) and Selene are clean per the gate.
- Replacement code dry run: in a scratch copy of ShowFx (C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\scratchpad\review3b\patched\ShowFx.luau), every Current code block of #1-#8 matched exactly once. With all fixes applied together, including #6's replace-all (20 calls), the result is 2,238 lines. pipeline/vendor stylua.exe --check with the game's stylua.toml exits 0, and selene.exe with the game's selene.toml (std roblox) reports 0 errors, 0 warnings, 0 parse errors.
- Not confirmed:
  - Strict typing: read only, since no analyzer is available. The early-return IsA refinements (594-598, 978, 996, 1220, 1398, 1487, 1510, 1862-1866, 1962) and the generic Clone are fine as far as I know. Run Studio's Script Analysis on Client.ShowFx (or luau-lsp analyze with the Roblox definitions) to close S4 issue #1.
  - Runtime: #1, #2 and #3 each have a playtest step in their Verify line.
  - Space venue: its Fx_Stars emitter (enabled by StageFx at bind) keeps emitting while ShowFx hides the room, because LocalTransparencyModifier does not hide emitters. This is cosmetic, it only shows on the last venue swap, and it is StageFx's emitter rule.
  - Studio-only corner: if a DevShowtime replay re-hides the same Backdrop while a reveal is still queued in the governor, that part can show up to 1/3 s early.

FOR THE OTHER REVIEW (Client.Showtime, round 3a):
1. [suggest HIGH] In the Gap after a boss row, the Between Songs NEXT plate covers VOLT's whole reaction.
   - What Showtime does: Showtime's Between Songs calls wallNext whenever `not bossGap` (Showtime 1978-1991) and keeps the plate under the count (`wallCount(count, not bossGap, ...)`, 2020). gap.bossGap is BossActive and TrackRival > 0 of the coming track (2362), so it is false in the Gap after a boss row.
   - What Studio shows: ShowLayer (z 6) draws over RivalPanel (z 3; 0.075 × 0.6 at the same docked X) under ZIndexBehavior Sibling. NextPlate spans (1, −12) × (1, −12) of the layer in NightInk at BackgroundTransparency 0.10.
   - The result: from the Gap's start to beat 0, VOLT's win spin, wobble and bow and his loss dance play behind a 90 % opaque plate. That is the reaction FD3.3 held the panel up to show, and the Boss Victory sparks fizz on top of the plate. Walkthrough step 7 passes anyway because it reads RivalPanel.Visible.
   - Suggested fix: carry gap.afterBoss into the count's detail and treat it like a boss Gap on the wall (no wallNext; count with plate false), following the HANDOFF's boss-Gap rule ("VOLT owns the visible band").
2. S4 #3 (the trophy rose 0.4 s late in session 2): ShowFx adds no delay there. It builds and parents the trophy within the step's own call; only the landing burst is governed. The likely cause is DropClient's Heartbeat fallback after a 0.5 s render stall (RENDER_STALL_SECONDS) while Studio was not rendering. Not confirmed.
3. S4 #2 (tween-based hides): ShowFx's hides are frame-driven (stepGroup). Its only tween is the count's PopScale (scale only), so nothing changes on the ShowFx side.
4. holdVenueLights is called at play.open (Showtime 1488, −1 beat), while FD3.1 puts it at 0.0.
   - Effect: the old room's lights and pulse parts go dark a beat before the swap, then ShowFx's copy (taken at booking, while lit) stands in lit at the swap. That dark → lit switch never passes the governor.
   - In Print it lands in the ScanPlane's governed frame; in Shutter it shows below the half-rolled door.
   - Decision needed: whether StageFx should hold only the arriving venue's glows, or the early hold should stay as an accepted look.
5. Remove ShowFxApi.venueSwapped (Showtime 90) together with #8.

WAITING ON AIDEN:
- None

FIX ORDER:
- First: #1, #2 and #3, which are independent. #2 changes finishBuild's signature and its three callers in one edit.
- Then: #4, #5, #7 and #8.
- Last: #6. Its replace-all also converts the flashSoon calls that #2, #3 and #5 add, and its helper goes in only after that replace.

VERDICT: NEEDS FIXES

----------------------------------------------------------------------------------------------------

=== REVIEW REPORT ===
Cycle: 2 (HYPE DROP), review round 3b re-check (after the fix round)
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c2/luau-reviewer-3b-showfx.md (addendum)
Architecture: as round 3b
Task: confirm round 3b's eight fixes in Studio, and judge the scripter's FIX ROUND 3 issue #5 (an empty facade before the hologram handover)
Scope: FOCUSED — one read-only hash-and-marker chunk over Client.ShowFx, plus 3 greps/reads (StageFx.flashSoon, holdVenueLights and its callers); no full re-read, as asked.
Completeness: the Studio Source hashes to my dry-run file, so every line of my blocks is there byte for byte.
Play session: none (Edit only)

FOREMAN FINDINGS: none received for the fix-round tree. The Game Master runs mirror-gate before step 5. For ShowFx itself, these exact bytes already passed StyLua --check and Selene in my dry run (0 errors, 0 warnings, 0 parse errors).

LANDED (Studio, read-only):
- Client.ShowFx: FNV-1a 1b25171c, 68,793 B, 2,237 newlines. That equals C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\scratchpad\review3b\patched\ShowFx.luau (Node FNV-1a: same hash, bytes and newline count). So all eight blocks are in, and nothing else changed.
- Markers counted in the Studio Source:
  - #1: trophy.model:PivotTo(trophy.to) ×1;
  - #2: local function settleBuild ×1, and finishBuild(build, true) ×1 (the other at-once callers carry their own text);
  - #3: old.swapping ×2;
  - #4: the spark clamp ×1;
  - #6: governed( ×21 (20 calls and the helper), with StageFx.flashSoon( ×1 left, inside the helper; the onRender cleanup ×1;
  - #7: the emitter cast ×1;
  - #8: venueSwapped ×0.
- Callee contract unchanged: StageFx.flashSoon(key: string, apply: () -> ()) at StageFx 752.
- 3a's StageFx.holdVenueLights(boothIndex, held, currentRoom?) (StageFx 1847) resolves my FOR THE OTHER REVIEW item 4:
  - at open, Showtime 1523 passes `late`;
  - the room on stage now keeps its light until the swap, so ShowFx's lit copy matches it at the swap frame (no dark → lit switch);
  - only the gear and the arriving room are held.
- The scripter's play checks match each round 3b verify line: W9 trophy pivot 6.00; the VOLT skip fades over about 0.2 s; the Venue skip lands its end state in one frame, 0.35 s after the last governed reveal; X5 spacing ≥ 0.33 s; W8 0 empty frames after 1.6 s.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)
Round 3b's #1-#8 are resolved.

#1 [LOW]: Print build: the facade shows nothing for 0.13-0.15 s before the hologram handover (scripter FIX ROUND 3 #5)
Location: StarterPlayer.StarterPlayerScripts.Client.ShowFx stepCopy (the old part's Motion.Leave fade) and ShowFx.venueBuild (the governed handover)
Expected (my round 3b #3 verify line): a copy or hologram part in every frame from 1.6 s.
Actual: the last old part swaps at about 1.4-1.6 s (governed). It fades out over Motion.Leave 0.2 s. The handover waits 1/3 s after that swap. So the facade is empty for 0.13-0.15 s (X5: 1.81-1.94 s and 1.62-1.77 s).
Judgement: LOW, deferred to the buglist; no code this round. Reasons:
- (1) No photosensitivity cost. A fade, then one governed frame: no extreme is added and no switch goes ungoverned. That was #3's point, and X5 shows the handover 0.33 s after the last swap.
- (2) It sits inside the spec's own sequence. Spec 7.1: the old clone is "faded out" by 1.6, then the new backdrop appears as a hologram. The gap is the governor's 1/3 s spacing showing through, now that the swaps are governed.
- (3) The suggested hold is not a complete fix. It only covers a last fade still running at 1.6 s. The booth key is shared: StageFx's own flashes and CrowdFx's impostor decal swaps (flashAllowed("booth" .. i)) can also hold the handover after the old room has long faded. The fix that removes the gap is a crossfade instead: holograms parented hidden at 1.6 s, fading in (LocalTransparencyModifier 1 → 0 over Motion.Settle) while the copy fades out. A fade needs no governor. That changes the look ("appears as a hologram"), so it belongs to the look/polish pass, not a re-check.
- My round 3b verify line was the error: it ignored that the copy's parts fade out on their own (0.2 s < 0.333 s).
Fix: luau-scripter — buglist (LOW): "Venue Unlock Print: facade empty 0.13-0.15 s between the old copy's fade-out and the governed hologram handover; consider a crossfade (holograms fade in over Motion.Settle) in the polish pass".

KID SAFETY: unchanged from round 3b (ShowFx: no remote, no text input, Content copy and digits only; 1 ProcessReceipt; no paid random items or trading).

VERIFIED CORRECT:
- Round 3b's eight fixes are byte-identical in Studio.
- The play-check evidence matches each verify line, except the over-strict one above.
- ShowFx's callee contract is unchanged.
- 3a's holdVenueLights change is consistent with ShowFx's copy.
- Not confirmed:
  - Studio Script Analysis on Client.ShowFx (round 3b, Not confirmed) still has not run.
  - FOR THE OTHER REVIEW item 1 (the NEXT plate over VOLT after a boss row) is 3a's and was not re-checked here.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
