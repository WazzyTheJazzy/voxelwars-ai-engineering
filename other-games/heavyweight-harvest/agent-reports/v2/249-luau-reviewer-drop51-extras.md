=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5.1 wave 3 review, the extras (fast build; Aiden: "Let's get Drop 5.1 published asap")
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/249-luau-reviewer-drop51-extras.md (repo root C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment). (filed verbatim by the Game Master from the hand-back)
Architecture: delta reports/v2/239-roblox-architect-drop51-delta.md with rulings 239b; handoff 243b; world-builder 241b; GM decisions 1-89 (architecture-v2-drop5.md)
Task: review luau-scripter 247 (S3 ride, S4 cheer on both halves plus the ghost race, S5 pennant pop, S6 keepsake loop, the CountrysideLife API, 247's Balance and Content rows) at mirror 8fcc4c1 against 7439f75
Scope: MEDIUM. 9 scripts read in full (7,168 lines): RegattaService 991, Main 700, Analytics 263, Client.Regatta 1712, Notify 411, PropLife 552, CountrysideLife 1148, Ducklings 923, PlotSigns 468. Also read: 247's rows in Balance and Content. 15 integration points checked:
- ActionBubble: providers, bestOffer, MODE_BUTTONS, the prompts, triggered, and who writes the Disc;
- FairPlay.offer's ride guard; Satchel's gift pop;
- ClientState: Remotes and the helpers used;
- RateLimiter and its clear; FairRoundService.inRound;
- FairCardService: the announce order and pennantTierOf; DucklingService.publishPlayer;
- Fx and Sfx; FairClient's step order;
- the world: the RideSpot, Trailer and TractorRoute (set-down sweep), PondCentre and the Mill Pond's shore, Remotes, the Assets and the rails' Pennants;
- Main's DevHooks gate.
Out of scope: 246's core client hunks (ActionBubble, FairPlay, ClientState, KiteHill, TractorPull, FairCard, Season, Sfx, FairClient, and 234b #10 in Client.Regatta). Review 248 covers them.
Completeness: every in-scope script was read to its last line. In Studio (Edit), the bytes and djb2 of all 20 scripts I touched or read equal the 8fcc4c1 manifest (Studio = mirror). Balance and Content were read at 247's rows and at every key the extras read, not the whole tables (config; each row confirmed).
Play session: running per get_studio_state (Client, Server) since partway through this review; I did not start it. My Edit reads and read-only spatial probes ran before it started. Later checks used the mirror, which is proven identical, and one script_read confirmed Balance:990-992.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- mirror-gate at 8fcc4c1 (gate-d51-wave3.json): 71 files, blocking 0, findings []; remote-audit 14 handlers, 15 callers.
- The fixes below add no remote, FireServer site, DataStore call or require.
- The predicted Satchel, Client.Regatta and Balance pass `stylua --check` (game stylua.toml) and Selene (exit 0).

247 ISSUES JUDGED:
- #1 (MEDIUM, ActionBubble had no mode Cheer): resolved in the mirror by 246. ActionBubble (70,459 B, djb2 2895731347) now has MODE.Cheer, MODE_BUTTONS.Cheer = { "CheerButton" }, WIDTH 58 and LABEL_COPY ButtonCheer; review 248 judges those hunks. Read statically, the S4 chain is intact (VERIFIED CORRECT). D37's client half is still to run (Not confirmed).
- #2 (LOW, the gift pop over a ride or a seat): real. Issue #1 below gives the exact Satchel fix.
- #3 (LOW, S5 triggers on the Pennant_<id> attribute): I agree with the acceptance. FairCardService.announce (962-977) writes the attribute, then row 33, then writeOwnRail, so the attribute is the earliest server fact and the flag hides before it shows.
- #4 (LOW, edits beyond the listed files): I agree. Notify.register asserts on an unregistered row, and D37 reaches the ghost race only through DevHooks. Both hunks are minimal.
- #5 (LOW, the pin sags at 15 fps): I agree; no fix. setupMover refuses any colliding mover part (Trailer, Bales, Body, Wheels and Trim all read CanCollide false), so the sag meets no geometry. At 60 fps it is about 0.03 stud.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#1 [LOW]: the daily-gift pop opens the satchel over a trailer ride or a bench seat (247 #2, routed to the fix round)
Location: StarterPlayer.StarterPlayerScripts.Client.Satchel:531-599   (mirror: StarterPlayer/StarterPlayerScripts/Client/Satchel.luau:543, 562, 587)
Expected: Satchel's own #73 rule: the pop comes "at the next idle moment with nothing offered", never over something the player is doing (36 s on the trailer, or a bench).
Actual: while seated or riding, the player is input-idle, and PropLife.offer returns nil while _seat or _ride is set, so offerUp() reads false. With GiftReady, past PopMinSessionSeconds and one sale, the satchel pops PopIdleSeconds (3 s) into the ride. chooseFocus then hides every provider offer under the open panel.
Impact: a returning player's first ride or seat of the session gets the Gift panel on top. One tap closes it and nothing is lost. Bench sitters see it live already (Drop 5's Sit is not 5.1-gated); with 5.1 open, riders see it too.
Fix: luau-scripter (or the GM, installing reviewed bytes):
- Hold the pop while Humanoid.Sit is true. PropLife sets Sit = true for both the bench and the ride, so Satchel reads the engine's fact rather than the PropSeated test hook, and needs no new require (it cannot require PropLife: PropLife → ActionBubble → Satchel).
- Apply three exact hunks over the current Satchel (29,942 B, djb2 3994249896) in one non-yielding chunk.
- Predicted result: 30,416 B, djb2 3374259572, 805 → 819 split lines.
Current code (hunk 1):
```lua
-- The gift pop may come PopAfterJoinSeconds after the welcome-back floats end (Notify).
```
Replacement code (hunk 1):
```lua
-- Drop 5.1 (report 247 #2): whether the character sits (Humanoid.Sit), on a bench's seat or on
-- the trailer ride: PropLife offers nothing meanwhile, so offerUp alone reads the rider as idle.
local function seated(): boolean
	local humanoid = ClientState.humanoid()
	return humanoid ~= nil and humanoid.Sit
end

-- The gift pop may come PopAfterJoinSeconds after the welcome-back floats end (Notify).
```
Current code (hunk 2):
```lua
-- idle moment with nothing offered.
function Satchel.onSecond()
```
Replacement code (hunk 2):
```lua
-- idle moment with nothing offered. Drop 5.1 (report 247 #2): it also waits while the character
-- sits (seated), so it never opens over the trailer ride or a bench's seat.
function Satchel.onSecond()
```
Current code (hunk 3):
```lua
	if ClientState.busy() or ClientState.openPanelName() ~= nil or cardUp or offerUp() then
		return
	end
```
Replacement code (hunk 3):
```lua
	if
		ClientState.busy()
		or ClientState.openPanelName() ~= nil
		or cardUp
		or offerUp()
		or seated()
	then
		return
	end
```
Verification (playtester): set GiftReady, one sale, and a session past PopMinSessionSeconds. Ride the full lap, then sit on a bench for 10 s: SatchelGui.Satchel stays hidden throughout. Then stand idle for 3 s with nothing offered: it pops once.

#2 [LOW]: a cheer pressed in the frame the CheerButton comes back can be dropped by the server's limiter
Location: StarterPlayer.StarterPlayerScripts.Client.Regatta:1549-1559 (cheer) and :49-50 (header)   (mirror: StarterPlayer/StarterPlayerScripts/Client/Regatta.luau:1555)
Expected: handoff 243b section 1: the Disc's dim is the signal that "a second press visibly waits", so a press made once it comes back is taken.
Actual:
- The client waits exactly RemoteCooldowns.Fair_Cheer (2 s) from its own send.
- RegattaService's RateLimiter needs 2 s between arrivals, timed on the server's clock.
- So a press within one jitter of the un-dim (a masher's next-frame press) arrives in under 2 s and is refused silently. No puff shows, and the Disc dims again.
Impact: an eager spectator loses some cheers with no feedback. Nothing is granted, so this is cosmetic.
Fix: luau-scripter:
- Wait the round trip too, using Regatta's own _ping (line 274, refreshed each second, sanitised).
- Apply two exact hunks over the current Client.Regatta (60,485 B, djb2 2776903099).
- Predicted with these hunks alone: 60,758 B, djb2 1641577899, 1713 → 1717 split lines.
- 248's 234b #10 hunks in the same file do not overlap these. Apply both sets in one chunk, then recompute the combined bytes.
Current code (hunk 1):
```lua
-- FireServer site, the remote found without waiting; the button's Disc then dims for
-- RemoteCooldowns.Fair_Cheer, and a press meanwhile sends nothing. Row 38 FairCheer
```
Replacement code (hunk 1):
```lua
-- FireServer site, the remote found without waiting; the button's Disc then dims for
-- RemoteCooldowns.Fair_Cheer plus the round trip (the server's limiter times arrivals), and a
-- press meanwhile sends nothing. Row 38 FairCheer
```
Current code (hunk 2):
```lua
	local cooldown = Balance.RemoteCooldowns.Fair_Cheer or Balance.RemoteCooldowns.Default
	_cheerReadyAt = now + cooldown
```
Replacement code (hunk 2):
```lua
	local cooldown = Balance.RemoteCooldowns.Fair_Cheer or Balance.RemoteCooldowns.Default
	-- the server's limiter times each press from its arrival, so the next one also waits the round
	-- trip: a press the frame the Disc comes back could otherwise land inside the 2 s and be lost
	cooldown += _ping
	_cheerReadyAt = now + cooldown
```

#3 [LOW]: Regatta.CheerStuds 40 reaches only a thin strip of the bank, not "the whole bank", and not the dock's start
Location: ReplicatedStorage.Shared.Config.Balance:990-992 (read by RegattaService.onCheer:792 and Client.Regatta.cheerable:1505)   (mirror: ReplicatedStorage/Shared/Config/Balance.luau:992)
Expected: delta 239 4.7: "Regatta.CheerStuds | 40 | ... | S4: the whole bank".
Actual, measured with read-only Edit rays from PondCentre (134, 0, 102):
- The water's edge is 36-40 studs out along the four sides and 49-51 studs at the four corners.
- The dock runs along the west side (x 90-96, z 70-134). Its StartPromptAnchor, where a race's crowd stands, is 50.9 studs out.
- Standable ground within 40 studs: 105 samples on a 2-stud grid, a strip 1-4 studs deep at the sides' water edge and the dock's inner edge. For comparison: 703 within 50 and 1,193 within 56.
Impact: spectators at the dock's start, at a corner, or a few steps back from the water get no Cheer offer. The code is correct to the value: both halves read the one key, and D37 passes as written.
Fix: architect rules on the reach. If "the whole bank" stands, about 52 covers the corners' edge and the dock's start. It is one row, and D37's "within 40" follows it. Example install for 52, an exact hunk over the current Balance:
- before: 58,935 B, djb2 3455765214;
- after: 59,012 B, djb2 1054350389 (StyLua clean).
Current code:
```lua
		-- Drop 5.1 (S4, report 239 section 4.4): a spectator cheers a race from within CheerStuds
		-- of the Mill Pond's PondCentre (the whole bank)
		CheerStuds = 40,
```
Replacement code:
```lua
		-- Drop 5.1 (S4, report 239 section 4.4): a spectator cheers a race from within CheerStuds
		-- of the Mill Pond's PondCentre (the whole bank: the water's edge is 36-51 studs out, the
		-- dock's start 50.9; review 249)
		CheerStuds = 52,
```
(The exact find/replace strings and predicted Sources are also saved in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0f8eab21-8a65-4353-814e-054003be0777\scratchpad\r249: hunks.json, balance.json, Satchel.after.luau, Regatta.after.luau, Balance.after.luau.)

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385, untouched. 247 adds no purchase path, and the cheer, ride, keepsake loop and pennant pop grant nothing.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385 (script_grep). No client PurchaseFinished handler.
- PolicyService: not applicable. No paid random items and no paid trading; S3-S6 sell nothing and randomise nothing.
- Free text between players: none. An Edit scan of every descendant in the place found no TextBox. Row 38 FairCheer is numbers only: text "", a = the cheerer's UserId, b = game index 3. No name and no FilterStringAsync on any 247 path.
- Client-supplied amount/reward/position/outcome: none. Fair_Cheer carries no argument, and onCheer(player) reads none (extras are ignored). The ride, the keepsake loop and the pennant pop send nothing.

VERIFIED CORRECT:
- Security:
  - RegattaService.onCheer (767-802), checks in order:
    - RateLimiter.allow(player, "Fair_Cheer") first: 2 s, per player, cleared at Main:443.
    - Drop51Open, _ready and FairCardService.isOpen().
    - PatchIndex is a whole number ≥ 1 (NaN and inf fail the `% 1` test).
    - The race is Racing with startsAt set and serverNow ≥ GO.
    - The player has no lane and FairRoundService.inRound is nil.
    - A live Humanoid's root is within CheerStuds of PondCentre.
    - Only then FireAllClients(38, UserId, 3) and Analytics FairCheer (task.spawn + pcall).
  - Every refusal is a silent return, and nothing is granted or saved.
  - There is no pause check, correctly: 239 4.4 lists none, and the finale pause "stops starts only", so a race running into the pause can still be cheered.
  - Spam: at most one accepted cheer per player per 2 s, on this server only. An exploiter's flood costs one table lookup per event. There is no MessagingService or DataStore, so nothing reaches another server. Nobody can cheer as someone else: the server sends the sender's own UserId.
  - The handler is bound once in init (guarded), on the literal site `cheerRemotes.Fair_Cheer.OnServerEvent` (R1 satisfied). On a dark live server the binding exists and refuses at the Drop51Open check.
  - The ghost race is Studio-only twice over: RegattaService.dev errors outside Studio (810-812), and DevHooks is created only under IsStudio (Main 685-694). For a non-ghost race, `ghost` only adds `and not race.ghost` guards, and raceOver reduces to everyPlayerDone, so the live regatta flow is unchanged.
  - Main: Fair_Cheer exists in the place (Remotes holds 15 RemoteEvents in Edit), so the boot assert, which sits outside the fair's pcall fence, passes on a dark live server. Cutting S4 later must remove Main's row in the same chunk as the remote. devFair passes `first` only to Race; nil keeps the old JSON answer.
  - ClientState.Remotes (414-425) lists 10 remotes and no Fair_*. Client.Regatta finds Fair_Cheer with FindFirstChild (1478-1489) and binds nothing at all while dark (1698).
- Data: no DataStore call and no schema change; PlayerSchema is untouched (v4). Analytics.Custom has 20 frozen names.
- Memory and lifecycle:
  - RegattaService adds no per-player state.
  - Client.Regatta adds one client-local Attachment and ProximityPrompt in Terrain, one reused Offer, a token-guarded dim delay, and one addProvider and one Notify.register.
  - PropLife holds one _ride. These end it with a set-down: lap end, jump, Sit lost, a move after the grace, the tractor no longer animating, and the fair closing (in stepRide 418 and onSecond 520). A respawn or death (humanoid changed, root nil, Health ≤ 0) ends it without moving anyone. No connection is added.
  - Ducklings keeps at most PatchCount (6) keepsakes. They drop on PlayerRemoving (917-920), when the owner leaves, moves patch or goes past ParadeWithinStuds (syncKeepsakes 617), and in clearAll. Per frame: at most 6 × three 4-corner loopPoints, inside the existing BulkMoveTo, drawn only within 150 studs of the camera.
  - PlotSigns.unbind restores every held PopScale to 1 (204-215). A pending pennant re-hides on the new rail and pops in view. Star home sizes are cached on first touch, so a star is never left at size 0. A first pennant pops, because pennantTierOf publishes 0, never nil. The tables are bounded by the rails' fixed frames.
  - CountrysideLife: setSailBoost clamps its value; _sailTurns stays in [0, 1); stepTractor's lap is the old formula through tractorLap.
- Cross-system:
  - The S4 chain is intact: provider → bestOffer (mode Cheer, 246's) → CheerButton or E on CheerPrompt (triggered takes the mode's first button) → cheer → the one literal `remotes.Fair_Cheer:FireServer()` (1557) → onCheer → row 38 → Notify (index 1..38, finite values) → dispatch → Regatta.onCheer → CheerPuff (12) 2 studs over the head, and Claps (minGap 4 s).
  - Both halves agree:
    - MessageIndex.FairCheer = 38, and gameIndex("regatta") = 3.
    - Both read Regatta.CheerStuds.
    - PondCentre is a single Attachment (Dock.Planks).
    - CheerPuff: BurstDefault 12, three emitters off.
    - Nothing but Regatta writes CheerButton.Disc's transparency.
    - No require cycle.
  - S3, the world and the ride's sources:
    - RideSpot at (19.5, 3.15, -153); RidePrompt Enabled false in Edit (E, ButtonX, 12 studs, no LOS, hold 0).
    - The Tractor model: MoverKind Tractor on TractorRoute (Loop false, W01 (26,0,-153) to W02 (68,0,-153), 42 studs), so lapSeconds = 2 × (14 + 4) = 36.
    - Render order: CountrysideLife (463) runs before PropLife (474).
    - FairPlay offers no game while PropSeated reads "Ride" (652-662).
    - The tractor stays in the 10 nearest of the 14 near movers while ridden; at most 2 are nearer the camera along the lap.
  - The set-down (rideOff 343), replicated read-only over all 36 s of the lap at 0.25-s steps (144 phases, both turnarounds):
    - every phase lands on the RideSpot's facing side;
    - on Terrain (LeafyGrass, Mud, Sand; never Water);
    - with a 2.2 × 5 × 1.2 character box clear of every collidable part;
    - no phase needs the far side or finds no ground;
    - StreamingEnabled is off.
  - S6:
    - KeepsakeLoop is 241b's final {{-1,3},{1,3},{1,7},{-1,7}}, read through PointToWorldSpace.
    - The floor rays include only Map and Terrain.
    - DuckFullDays and DuckKeepsake publish together (DucklingService 245-255), so a keepsake already held is not re-announced.
    - DucklingKeepsake is not built, so the Duckling union (no collision) is used, as specified.
  - Config: Balance has RemoteCooldowns.Fair_Cheer 2, OfferRank.Cheer 2 and Regatta.CheerStuds 40. Content has Messages[38] FairCheer "" (38 rows) and Copy.ButtonCheer "Cheer". DROP51_ENABLED is false.
  - Edit is clean: Balance has no attributes, and there is no DevHooks, AgentHelpers, cheer spot or ClientFx.
- Conventions:
  - All 71 scripts start with --!strict, and none has a generic name.
  - In the 9 scripts there is no bare wait/spawn/delay, loadstring, _G, TextBox, FilterString, InvokeClient/InvokeServer or DataStore call.
  - Tunables live in Balance; the new UPPER_SNAKE constants are presentation-only, as in Drop 5.
- Not confirmed (static read; for the playtester and the drills):
  - D37's client half now that 246's ActionBubble knows Cheer. In a ghost race, a spectator within reach sees the CheerButton. A tap and E (CheerPrompt) both cheer, and the Disc dims. A press while it is dim sends nothing. A second client sees the puff over the cheerer and hears Claps.
  - D38's untested ends: a stopped tractor, the fair closing, and a respawn mid-ride. Also a drawn look at the set-down spots north of the headland (z ≈ -158): non-collidable decor at standing height is invisible to my probes.
  - D39's mid-session grant notice (DuckKeepsake nil → true, with DuckJoin and DuckHop). D40's PennantFlap and PennantBell and the 0.12-s star cascade, in a drawn frame.
  - Crowd load: each active cheerer adds about 6 CheerPuff particles a second (12 per 2 s) to every client within 250 studs, plus one LogCustomEvent per accepted cheer. Test 7's all-at-once case has no cheering crowd. AnalyticsService's per-server custom-event allowance (about 120 + 20 × players a minute as I recall the docs; not confirmed) binds only if most of a full server cheers nonstop.

WAITING ON AIDEN:
- None. Report 239's live_publish gate stands unchanged; nothing here opens 5.1 on a live server.

FIX ORDER: n/a (three independent LOWs. #1 (Satchel) and #2 (Client.Regatta, alongside 248's hunks) can ride the wave-3 fix round's chunk. #3 waits on the architect's ruling.)

VERDICT: PASS

GAME MASTER (2026-10-26): #1, #2 and #3 installed by the GM as the reviewer's exact edits, one non-yielding chunk with every base and result asserted: Satchel 29,942/3994249896 -> 30,416/3374259572, Client.Regatta 60,485/2776903099 -> 60,758/1641577899, Balance 58,935/3455765214 -> 59,012/1054350389, each equal to the prediction and read back. #3 ruled by the GM (decision 90): Regatta.CheerStuds 52, "the whole bank" as 239 4.7 says; D37's reach follows it.
