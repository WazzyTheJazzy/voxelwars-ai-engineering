=== REVIEW REPORT ===
Cycle: 1 (HYPE DROP Phase 0: code and world build; review round 1, client show scope)
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase0/luau-reviewer-1-client-show.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2), amended by reports/06-roblox-architect-rev3-production-plan.md (revision 3) and reports/09-roblox-architect-rev3.1-fit.md (revision 3.1). An RB block beats rev 3, and rev 3 beats rev 2.
Task: Review the four new client show modules StarterPlayer.StarterPlayerScripts.Client.{StageFx, CrowdFx, AnimSync, HoloShop}. The server and the client core/HUD belong to the parallel reviewers; they are flagged here only where a contract with these four is at stake.
Scope: MEDIUM — 4 scripts read in full (5,296 lines), 14 integration points checked. Those are ClientState's clock, cue engine, signals, intents and helpers; DropClient's lifecycle and frame order; StageService's attribute order; the Config rows; and the Studio world, templates and HUD names. Out of scope: the server services and the client core/HUD (reviewed in parallel), read only where these four depend on them.
Completeness: every in-scope script read to its last line; counts matched (AnimSync 566, CrowdFx 977, HoloShop 617 and StageFx 3136 newlines). For these four modules and ClientState, the mirror equals Studio: same bytes and the same FNV-1a hash, computed in Studio and on the mirror files.
Play session: none (get_studio_state: Edit only); I only read the Edit datamodel.
Report file: not written, because the harness refuses report files from a subagent. Game Master: file this text at the Report path.
Fix patch: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\scratchpad\review-client-show\client-show-fixes.diff
- It holds all six fixes below, tab-exact, against the mirror. The patched copies are in ...\review-client-show\game\src\.
- Every "current" block below matched the file exactly once, and the patched copies pass StyLua 2.5.2 --check and Selene 0.29.0 (std roblox): 0 errors, 0 warnings.
- Indentation in every code block is tabs, as in the files.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- T-Interactive/games/drop/reports/last-gate.json: 30 files, 0 findings, 0 blocking. Nothing to judge.

ISSUES: 6 (CRITICAL 0, HIGH 1, MEDIUM 0, LOW 5)

#1 [HIGH]: The flash governor drops the hush restore, so a booth with the LED Wall stays at 40% with the white HushSpot on after every drop
Location: StarterPlayer.StarterPlayerScripts.Client.StageFx:388, 599-608, 2528, 2558-2559, 2587, 3098-3105   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/StageFx.luau, same lines)
Expected:
- Rev 3 E4 and A:1145: the hush starts Hush.Seconds (0.4 s) before the downbeat, dims in Hush.DimSeconds, and is restored on the downbeat.
- E7 (RB15): the governor refuses a brightness extreme less than 1 / Fx.MaxFlashHz after the previous one. Beat pulses are bounded on their own: at most one per pulse beat, with amplitude at most Fx.EmissivePulseMax.
- The module's own comment (599): a deferred restore is "a change that must happen".
Actual:
- onBeat (2528) calls StageFx.flashAllowed(key) on every pulse beat for every full booth, so every pulse records an extreme.
- ClientState fires the Hush at heardTime(D) - 0.4 s (ClientState:1724-1730) and Beat(D-1) at heardTime(D) - period (ClientState:1823-1840). At every set-track tempo the hush therefore comes 0.2 s (100 BPM), 0.1 s (120), 0.084 s (124) or 0.069 s (128) after a recorded pulse.
- So startHush's flashSoon (2286) is deferred. The dim lands 0.27, 0.17, 0.15 or 0.14 s before the downbeat instead of 0.4 s.
- At the downbeat, endHush (2296-2305) clears hushUntil and calls flashSoon. That call is refused again, because the late dim was less than 1/3 s ago, so _deferred[key] holds the restore.
- dropFx then calls flashSoon for the LED Wall burst (2351-2361). flashSoon keeps a single slot per key (606, "the latest request per key wins"), so the burst overwrites the restore and the restore never runs.
- The onRender safety net (3106-3111) cannot recover it, because hushUntil is already nil.
- The same recorded pulses also block testGear's landing flare (1064). A landing finishes at SpawnBeat + 0.8 s, which is 0.2-0.33 s after the pulse on SpawnBeat + 1, so at every set tempo a landing never flares.
Impact:
- From the first drop after a player buys the LED Wall (Club gear, venueMin 2), their booth stays at Hush.LightFraction. FrontFill reads 0.48 instead of 1.2, and every Neon part, beam and screen sits at 40%.
- The white HushSpot (Brightness 6) stays on through the drop, the payout and the whole gap until the next drop, and the next drop loses its restore the same way.
- A headline does the same to every full booth that owns the LED Wall.
- Without the LED Wall, the restore comes 0.07-0.20 s after the downbeat, the downbeat's pulse is skipped, and no gear landing ever flares.
- At 150 BPM pulses run every other beat, so the timing works there, but the boss row has no personal drops.
Fix: luau-scripter — make beat pulses check the governor without recording (pulseAllowed). Keep every deferred change of a key in a queue and apply the queue in request order. Record the DeckLights colour step as the extreme. Flush the queue in onRender. This is six exact-string edits, (a)-(f) below.
Verification (roblox-playtester):
1. In a Studio play session, run DevHooks Venue("<name>", 2), Gear("<name>", "ledpanels", 1) and Track("groove") (120 BPM), then AutoGroove("<name>", true) until a drop.
2. One beat after Booth4's DropStartBeat, Client read: Booth4.AnchorRoot.HushAtt.HushSpot.Enabled == false and Booth4.AnchorRoot.FillAtt.FrontFill.Brightness == 1.2. Today they read true and 0.48.
(a) Current code (line 388):
```lua
local _deferred: { [string]: () -> () } = {}
```
Replacement code (paste as-is):
```lua
local _deferred: { [string]: { () -> () } } = {} -- key -> its deferred changes, oldest first
```
(b) Current code (lines 599-608, flashSoon; flashAllowed above it is unchanged):
```lua
-- A change that must happen (a restore): now when allowed, else in the first allowed frame (the
-- latest request per key wins).
local function flashSoon(key: string, apply: () -> ())
	if StageFx.flashAllowed(key) then
		_deferred[key] = nil
		apply()
	else
		_deferred[key] = apply
	end
end
```
Replacement code (paste as-is):
```lua
-- True when a beat pulse may run now. Pulses are bounded on their own (E7: at most one per pulse
-- beat, between base / pulseRatio() and base), so they never land within 1 / Fx.MaxFlashHz after
-- an extreme of key, but they record nothing: the hush, its restore and a landing flare keep their
-- own times.
local function pulseAllowed(key: string): boolean
	if _flashFrame[key] == _frame then
		return true
	end
	local last = _flashAt[key]
	return last == nil or os.clock() - last >= MIN_FLASH_GAP
end

-- Applies every deferred change of key, oldest first (one flash).
local function flushDeferred(key: string)
	local pending = _deferred[key]
	if pending == nil then
		return
	end
	_deferred[key] = nil
	for _, apply in pending do
		apply()
	end
end

-- A change that must happen (the hush dim, its restore, a colour back): now when allowed, else in
-- the first allowed frame. Every deferred change of a key is kept and applied in request order, so
-- a later request (the LED burst) never drops an earlier one (the restore).
local function flashSoon(key: string, apply: () -> ())
	if StageFx.flashAllowed(key) then
		flushDeferred(key)
		apply()
		return
	end
	local pending = _deferred[key]
	if pending then
		table.insert(pending, apply)
	else
		_deferred[key] = { apply }
	end
end
```
(c) Current code (onBeat, lines 2528-2529):
```lua
			if pulseBeat and StageFx.flashAllowed(key) then
				for _, glow in booth.venueGlows do
```
Replacement code (paste as-is):
```lua
			if pulseBeat and pulseAllowed(key) then
				for _, glow in booth.venueGlows do
```
(d) Current code (onBeat, lines 2558-2559):
```lua
					local deckLights = booth.deckLights
					if deckLights and #Fx.DeckCycle > 0 then
```
Replacement code (paste as-is):
```lua
					local deckLights = booth.deckLights
					-- the colour step is an extreme, so it is recorded (a pulse is not)
					if deckLights and #Fx.DeckCycle > 0 and StageFx.flashAllowed(key) then
```
(e) Current code (onBeat, line 2587):
```lua
	if pulseBeat and StageFx.flashAllowed(boothKey(ARENA)) then
```
Replacement code (paste as-is):
```lua
	if pulseBeat and pulseAllowed(boothKey(ARENA)) then
```
(f) Current code (onRender, lines 3098-3105):
```lua
	if next(_deferred) ~= nil then
		for key, apply in table.clone(_deferred) do
			if StageFx.flashAllowed(key) then
				_deferred[key] = nil
				apply()
			end
		end
	end
```
Replacement code (paste as-is):
```lua
	if next(_deferred) ~= nil then
		for key in table.clone(_deferred) do
			if StageFx.flashAllowed(key) then
				flushDeferred(key)
			end
		end
	end
```

#2 [LOW]: The downbeat's aura flare bypasses the flash governor
Location: StarterPlayer.StarterPlayerScripts.Client.StageFx:2364-2367 (dropFx)   (mirror: StageFx.luau:2364)
Expected: E7 (RB15): every brightness change goes through the one governor. The aura flare raises a light above full over Motion.Settle.
Actual: dropFx sets aura.glow.flareAt and bursts the wisps without asking flashAllowed. On another booth's drop that is an extreme the governor never saw.
Impact: one ungoverned flare per drop per booth. After #1, your own flare shares the restore's frame; other booths' flares still bypass the governor.
Fix: luau-scripter — gate the flare and its wisp burst with StageFx.flashAllowed(boothKey(booth.index)). Apply after #1.
Current code:
```lua
	local aura = booth.aura
	if aura then
		local wisps = aura.wisps
		if wisps and not rm and wisps.Enabled then
```
Replacement code (paste as-is):
```lua
	local aura = booth.aura
	if aura and StageFx.flashAllowed(boothKey(booth.index)) then -- the flare is an extreme (E7)
		local wisps = aura.wisps
		if wisps and not rm and wisps.Enabled then
```

#3 [LOW]: The laser fan treats Fx.MaxSweepHz as sine cycles, but one cycle is two sweeps
Location: StarterPlayer.StarterPlayerScripts.Client.StageFx:277-278, 2728-2729 (stepBooth), 2796 (stepSky)   (mirror: StageFx.luau, same lines)
Expected: A:114 and rev 3 E7: lasers and sky heads sweep at most Fx.MaxSweepHz (2.5) times per second.
Actual:
- hz is clamped to Fx.MaxSweepHz but drives sin(2 pi hz t), which sweeps out and back: 2 x hz sweeps per second.
- The fan runs at bps / 2 cycles. That is 2.5 sweeps per second at 150 BPM (Midnight Rush), already at the cap.
- Any row above 150 BPM goes over the cap. The Easy assert allows up to 166 BPM, and Q14 names 165.
Impact: none on today's rows (all at or below 150 BPM). A faster licensed track would push the laser sweeps past the photosensitivity cap with no code change.
Fix: luau-scripter — clamp the cycle rate to Fx.MaxSweepHz / SWEEPS_PER_CYCLE in both places. Nothing changes at 150 BPM or below.
(a) Current code (lines 277-278):
```lua
local FULL_TURN = 2 * math.pi
local MIN_FLASH_GAP = 1 / Fx.MaxFlashHz
```
Replacement code (paste as-is):
```lua
local FULL_TURN = 2 * math.pi
local SWEEPS_PER_CYCLE = 2 -- a sine sweep goes out and back: two sweeps per cycle (a math fact)
local MIN_FLASH_GAP = 1 / Fx.MaxFlashHz
```
(b) Current code (stepBooth, lines 2728-2729):
```lua
				local hz =
					math.min(Fx.MaxSweepHz, if fan then bps / 2 else bps / (2 * Meter.BarBeats))
```
Replacement code (paste as-is):
```lua
				local hz = math.min(
					Fx.MaxSweepHz / SWEEPS_PER_CYCLE,
					if fan then bps / 2 else bps / (2 * Meter.BarBeats)
				)
```
(c) Current code (stepSky, line 2796):
```lua
	local hz = math.min(Fx.MaxSweepHz, bps / Meter.BarBeats)
```
Replacement code (paste as-is):
```lua
	local hz = math.min(Fx.MaxSweepHz / SWEEPS_PER_CYCLE, bps / Meter.BarBeats)
```

#4 [LOW]: Moving Day never plays CrowdChant
Location: StarterPlayer.StarterPlayerScripts.Client.StageFx:371-372 (SFX), 2614-2616 (onSwap)   (mirror: StageFx.luau, same lines)
Expected: A:1174: on the SwapBeat, VenueDoors and CrowdChant play.
Actual: onSwap plays VenueDoors only, and no module plays CrowdChant on a swap (Notify plays it on BossCleared only). The scripter's report flags this as its issue #3.
Impact: silent today, because every Sfx id is 0. Once the ids land, Moving Day has no crowd chant.
Fix: luau-scripter — add CrowdChant to SFX and play it beside VenueDoors on your booth. Balance.Audio.Sfx.CrowdChant exists (Balance:361).
(a) Current code (lines 371-372):
```lua
	VenueDoors = "VenueDoors",
	FogHiss = "FogHiss",
```
Replacement code (paste as-is):
```lua
	VenueDoors = "VenueDoors",
	CrowdChant = "CrowdChant",
	FogHiss = "FogHiss",
```
(b) Current code (onSwap, lines 2614-2616):
```lua
	if ownBooth(booth) then
		Sfx.play(SFX.VenueDoors)
	end
```
Replacement code (paste as-is):
```lua
	if ownBooth(booth) then
		Sfx.play(SFX.VenueDoors)
		Sfx.play(SFX.CrowdChant) -- A:1174: Moving Day plays VenueDoors and CrowdChant
	end
```

#5 [LOW]: CrowdFx builds up to 16 CueInfo tables and id strings every frame
Location: StarterPlayer.StarterPlayerScripts.Client.CrowdFx:157, 225-227, 246-247 (moodOf), 736-737 (onDrop), 801-803 (onBeat), 881-884 (Track)   (mirror: CrowdFx.luau, same lines)
Expected: rev 3.1 F5 and the per-frame rule: no allocation in a hot path for values that change only on events.
Actual:
- onRender calls moodOf for all 8 booths every frame. Each call runs ClientState.dropCue(booth) and ClientState.headlineCue().
- Each of those returns a new table.freeze({...}) with a string.format id (ClientState:1752-1770) whenever that cue exists, which is from arming until the next track start.
- With 8 active DJs that is up to 16 tables and 16 strings per frame: about 1,000 of each per second.
Impact: steady garbage on the 2 GB phone baseline (rev 3 B1), for values that change only on drop events, beats and track changes.
Fix: luau-scripter — cache the CueInfo per cue index, and clear the cache on every Drop event, beat and track change. A cue cancelled before it starts fires no Drop event, so it is at most one beat stale.
(a) Current code (line 157):
```lua
local _moveCFrames: { CFrame } = {}
```
Replacement code (paste as-is):
```lua
local _moveCFrames: { CFrame } = {}
local _cueCache: { [number]: ClientState.CueInfo | false } = {} -- cue index -> this beat's cue
```
(b) Current code (lines 225-227):
```lua
local function liveCue(info: ClientState.CueInfo?): ClientState.CueInfo?
	return if info ~= nil and info.current then info else nil
end
```
Replacement code (paste as-is):
```lua
local function liveCue(info: ClientState.CueInfo?): ClientState.CueInfo?
	return if info ~= nil and info.current then info else nil
end

-- A booth's drop cue (or the headline's, HEADLINE), read once per beat, drop event or track:
-- ClientState builds a new CueInfo on every call, so the per-frame moods read this cache.
local function cachedCue(index: number): ClientState.CueInfo?
	local cached = _cueCache[index]
	if cached == nil then
		local info = if index == HEADLINE
			then ClientState.headlineCue()
			else ClientState.dropCue(index)
		cached = if info then info else false
		_cueCache[index] = cached
	end
	return if cached then cached else nil
end
```
(c) Current code (moodOf, lines 246-247):
```lua
	local cue = liveCue(ClientState.dropCue(booth))
	local headline = liveCue(ClientState.headlineCue())
```
Replacement code (paste as-is):
```lua
	local cue = liveCue(cachedCue(booth))
	local headline = liveCue(cachedCue(HEADLINE))
```
(d) Current code (onDrop, lines 736-737):
```lua
local function onDrop(event: DropEvent)
	local key = if event.headline then HEADLINE else event.boothIndex
```
Replacement code (paste as-is):
```lua
local function onDrop(event: DropEvent)
	table.clear(_cueCache) -- a phase changed: the moods read the cues again
	local key = if event.headline then HEADLINE else event.boothIndex
```
(e) Current code (onBeat, lines 801-803):
```lua
local function onBeat(k: number)
	local now = os.clock()
	for _, slot in _slots do
```
Replacement code (paste as-is):
```lua
local function onBeat(k: number)
	table.clear(_cueCache) -- once a beat: a cue cancelled before it starts fires no Drop event
	local now = os.clock()
	for _, slot in _slots do
```
(f) Current code (init, lines 881-884):
```lua
	ClientState.Track:Connect(function()
		_bossWin = false
		table.clear(_hushUntil)
	end)
```
Replacement code (paste as-is):
```lua
	ClientState.Track:Connect(function()
		_bossWin = false
		table.clear(_hushUntil)
		table.clear(_cueCache)
	end)
```

#6 [LOW]: AnimSync copies its binding list every frame
Location: StarterPlayer.StarterPlayerScripts.Client.AnimSync:547-549   (mirror: AnimSync.luau:547)
Expected: no allocation per frame.
Actual: onRender iterates table.clone(_bindings) every frame (up to 26 bindings: 24 near rigs, VOLT and your DJ), although nothing in the loop binds or unbinds.
Impact: one table of garbage per frame.
Fix: luau-scripter — iterate _bindings directly.
Current code:
```lua
function AnimSync.onRender(_dt: number)
	local now = workspace:GetServerTimeNow()
	for _, binding in table.clone(_bindings) do
```
Replacement code (paste as-is):
```lua
function AnimSync.onRender(_dt: number)
	local now = workspace:GetServerTimeNow()
	for _, binding in _bindings do -- nothing below binds or unbinds: no copy per frame
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:464. The four modules prompt nothing and grant nothing. Their one intent is HoloShop's tag tap, which calls ClientState.buyGear(gearIndex) (an index), which sends Gear_Buy at ClientState:1257.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:464 (script_grep "ProcessReceipt%s*="). No client script connects a PurchaseFinished signal; the only hits are the server's PromptGamePassPurchaseFinished and a comment in Panels.
- PolicyService: not applicable. There are no paid random items and no trading (A:120).
- Free text between players: none. The game tree has no TextBox; the only hit is Studio's own RobloxPluginGuiService.MaterialPicker. The jumbotrons show the booth owner's Roblox DisplayName (platform-moderated; A:109, RB10), never typed text.
- Client-supplied amount/reward/position/outcome: none. The four modules fire no remote. The only FireServer sites in the place are ClientState:1192/1257/1289/1325/1379 and BeatInput:103, and the tag sends a gear index through ClientState.buyGear.
- Minimal label: nothing violent, scary or gambling-like. The effects are confetti, spark columns, fog, lasers, a mirror ball, the hologram, a cheering and jumping crowd, and VOLT waving or bowing. There are no spins, reels, odds or reveal delays: the Taste shows every piece at once, and the equaliser's Random only draws bar heights.

VERIFIED CORRECT:
- Security:
  - AnimSync, CrowdFx, HoloShop and StageFx contain no FireServer, InvokeServer, OnServerEvent or OnClientEvent.
  - HoloShop's Activated handler (HoloShop:529-545) only calls ClientState.buyGear(goal.gearIndex), which checks canBuyGear and claimSend spacing; the server validates Gear_Buy. A refusal plays CantAfford and a nudge.
  - Every instance these modules create is made on the client and never replicates: ClientFx folders, holograms, Taste, crowd clones, cables and CableTopPoints, Fx clones, the aura, PixelGrid, and the WorldModel and Camera under RivalView.
- Data: none in scope (no DataStore, profile or schema code in these modules).
- Memory and lifecycle:
  - StageFx:
    - Per-gear Level connections are disconnected in removeGear (1453-1455).
    - Owner connections are dropped in setOwner (2074-2077).
    - The aura is destroyed on CharacterRemoving or an owner change (2078, 2088-2093), and its light leaves the gate (1546-1551).
    - Your DJ's binding is unbound on CharacterRemoving (3080-3084), and the rebind waits safely (1690-1709).
    - Cables (1139-1148) and PyroGlow attachments (1460-1465) are removed with the gear; burst clones are destroyed after their Lifetime (527-529); VOLT's rig and binding are replaced only per rival (1899-1908).
    - Removed lights leave the gate (3014-3019, 836-837).
  - CrowdFx: clones are pooled with Parent nil (368-385) and capped by Crowd.NearRigsHigh and Crowd.MidPoolHigh (351, 362); per-card connections are disconnected in removeCard (583-585).
  - HoloShop: holograms and the Taste are destroyed in onRender (573-593); a shimmer clone is destroyed on its delay or lives inside its hologram (210-214).
  - AnimSync: unbind stops and destroys the tracks (254-272); one-shots cued on an old clock are dropped on Track (495-504).
  - Owner leaving mid-drop: the hush safety net (StageFx:3106-3111), CrowdFx's hush expiry (moodOf:254, onDrop:740), and End or Track closing every cue (ClientState:1601-1607, 1803-1810). A booth changing owner resets its aura, jumbotrons and thumbnail. Gear the server adds or removes is bound by Gear.ChildAdded and ChildRemoved (2207-2218).
  - Venue swap: StageService names the backdrop "Backdrop" and sets VenueId before parenting, and destroys the old one first (StageService:280-287). bindVenue (1504-1528) rebinds pulseParts, lights and Fx_Stars and re-tints your grade.
  - Track change: onTrack (2639-2649) and AnimSync's re-timing.
- Photosensitivity and Reduced Motion:
  - No white or red full-screen flash. The colours used are DeckCycle (AuraMagenta, LaserCyan, Ultraviolet, PerfectGold), EqBurstColor PerfectGold, gold WingLights and the gold BurstLayer. The HushSpot is a booth spotlight, not full-screen.
  - Pulses run only on ClientState.pulseBeat (every other beat from 150 BPM). Their ratio is Fx.EmissivePulseMax, or EmissivePulseMaxRm under Reduced Motion (pulseRatio:667-669, glowFactor:673-695).
  - Decal swaps (CrowdFx:431-446), the hush (2283-2305), the EQ colour (2352-2360, 2516-2527), the sky and gold (1813-1850) and the headline ring (2456-2459) all ask the governor.
  - Every E6 row was checked: no cone pulse, spins x RmSpinFactor, fixed laser and sky fans, fade-in landings with GearLand x RmBurstFactor, the roll call every RmRollCallBeats, PyroGlow instead of sparks, an EQ and headline cross-fade, a light-only aura flare, VOLT fading in, no hologram float or Figure scale, a fade-only Taste, RmBobFactor for the crowd, static field rows, and the nod x RmNodFactor.
- Light gate and quality:
  - refreshGate (830-870) ranks your booth's lights, then the SkyRig, then WingLights (not on Low), then the full booths by distance, and switches off everything past Fx.MaxLightsLow, Mid or High.
  - Lights that ship Enabled true are registered with want = Enabled and gated: the garage BulbLight, the stadium SpotLightL/R (read in Templates.Venues) and both WingLight. HushSpot is forced off until the hush; LaserSpot and BallLight are wanted; auras are registered.
  - Worst case on Low: 7 lights on your booth plus 2 on the SkyRig = 9, under the cap of 10.
  - fullBooth (463-470) follows A:550-553: non-full booths fire only the popper, keep their pieces still and drop their emitters, and Bloom uses Fx.BloomIntensityLow on Low.
- Per-frame cost:
  - One BulkMoveTo per frame in each of StageFx (3118-3120), CrowdFx (972-974) and HoloShop (594-596).
  - Screens are written on change only: writeJumbos (964-997), the EQ on its beats (2571-2582), the wall on beats (2592-2602), the crowd and track labels on section change.
  - Crowd clones are pooled, not created or destroyed per bar. The crowd LOD (reassign:649-721) reassigns on bar lines and camera-mode changes, with hysteresis (pick:627-647), Crowd.NearRigsLow/Mid/High, Crowd.MidPool*, your booth first, and impostors only in Wide and Lineup.
- AnimSync and the crowd:
  - speedFor (151-176) implements E2: half time from Motion.BeatHalveFromBpm and never halved back, b doubling above Anim.MaxSpeed and halving below Anim.MinSpeed when even.
  - The phase is ((beatNow - phase) mod b) / b x L (180-183), resynced on bar lines once more than Anim.ResyncToleranceBeats off (217-227, 521-527).
  - One-shots land their hitSeconds frame on the heard beat (406).
  - Each track's Priority comes from Content.Anims (136-140); the rows were read: Movement, Action, Action2 and Action3 as in E3.
  - Reduced Motion plays the row's rmKey at Anim.RmWeight when rmDamped (83-96).
  - The "" id (DJ_GrooveRm) returns nil (104-106), so StageFx.startGroove falls back to stepNod (2899-2914).
  - CrowdFx.pelvisOffset (399-415) adds Crowd.JumpHopCurve only while the asked and played clip is Crowd_Jump, else the Crowd.HipBobStuds dip on the clip's own beats (x RmBobFactor).
- HoloShop:
  - RB16 placement (289-336): it projects the bounding-box centre with WorldToScreenPoint, which shares Hud.AbsolutePosition's inset space; clamps to Ui.TagBand*; lifts the tag clear of BeatRing by Ui.TagRingGapPx, never above TagBandMinY; uses the band centre for a point behind the camera; and hides the tag outside Booth mode. HoloTagButton's AnchorPoint is (0.5, 0.5), read in Studio.
  - F4 (holoLook:140-188): before parenting it strips SurfaceAppearance, lights, emitters, beams, sounds and decals; sets every SurfaceGui Enabled false; clears TextureID; applies ForceField with a Neon fallback; and makes every part non-collidable.
  - The hologram is retired when its gear lands (retire:379-390, stepRetiring:495-513).
  - Walkthrough step 6: Booth4.ClientFx.Hologram_lightbars appears at Cheers >= 25, and the tag fills Copy.HoloTagReady as "Light Bar · TAP TO ADD · 50" (Content:927).
- Cross-system:
  - These names were read in Studio and match the code: HeadlineGui's children (CrowdLabel, CrowdBar.Fill, TrackLabel, SongBar.Fill, RivalPanel.RivalView with no children, VisualiserBars Bar01-24, BurstLayer and BurstStroke); SkyRig Head<n>.Sky and SkyBeam<n>; Floor.SkyTarget<n>; WingLights and WingLight.
  - The templates match too: FanRig_A-D (Root at the feet, Body centre 2.25 up, AnimationController.Animator, 23 bones), FanPose_A-D (Body only, pivot at its centre) and Assets.Rigs.Volt (AnimationController and Animator).
  - StageService sets Level and SpawnBeat before parenting a gear clone (324-328). The Balance keys, the Content rows (Anims, Copy, Palette, Rivals) and the Assets keys these modules read all exist.
  - Humanoid:PlayEmoteAsync exists (read on ServerStorage.AuthoringRigs.DJ_R15Rig.Humanoid).
  - DropClient boots and renders in the rev 3 A4 order (38-52, 192-214). StageFx increments _frame at the end of its onRender (3133), so ClientState's signals and the onRender passes share one frame number.
- Conventions: --!strict on line 1 of all four; task.spawn and task.delay only; Instance.new, then Parent last (an Attachment's WorldPosition is set after parenting, as it must be); named constants; every tunable comes from Balance; one module per system; Selene and StyLua clean per the gate.
- Not confirmed (static read; roblox-playtester or computer-player):
  - (a) A pooled FanRig's cached AnimationTracks play again after its model goes from Parent nil back to ClientFx. Check: switch the effects setting Low, then High, then Client read that every Fan<NN>_Near Animator has a playing track.
  - (b) The ForceField hologram fades by LocalTransparencyModifier and reads as a hologram. Check: a capture at walkthrough step 6.
  - (c) VOLT animates inside RivalView.WorldModel. Check: walkthrough step 11.
  - (d) After #1, the hush lands 0.4 s before the downbeat and the restore lands on it. Check: #1's verification read.
  - (e) The governor is keyed per booth ("booth<i>", "booth0"), while E7 says "the previous one". Effects are beat-aligned, so the only off-beat extremes are landings (bar + 0.8 s) and your own hush. Architect: confirm the per-booth scope.

WAITING ON AIDEN:
- None

FIX ORDER: #1 first, then #2 (it relies on #1's restore recording the downbeat frame), then #3, #4, #5 and #6 in any order.

VERDICT: NEEDS FIXES
