=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5.1 wave 3, the extras (wave 3b)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/247-luau-scripter-drop51-extras.md (filed verbatim by the Game Master from the hand-back)
Architecture: reports/v2/239-roblox-architect-drop51-delta.md (1.1-1.2 S3-S6, 2, 4.2-4.9, 5.3, 5.6, 6.4-6.6, 7) + rulings 239b; handoff 243b; report 240's INTERFACE CONTRACT; 241b; architecture-v2-drop5.md where those are silent
Mode: A full build (wave 3b: Drop 5.1's SHOULD extras, each installed whole)
Task: S6 duckling keepsake (client), S4 cheer (both halves), S3 trailer ride, S5 rail pennant pop, CountrysideLife's API. Everything is dark unless Balance.Fair.Drop51Open.

Cuts: none. S6, S4, S3, S5 and CountrysideLife's API are each installed whole. Install order: step 1 CountrysideLife API, step 2 S6, step 3 S4 (one chunk), step 4 S3, step 5 S5. Each chunk did the following before writing:
- checked every base's bytes and djb2;
- rebuilt each final from exact hunks and compiled it (loadstring);
- required it in two unparented sandboxes made of fresh clones of Shared, Services and Client (one open; one dark, with DevD51Dark on the sandbox Balance).
Then it wrote the whole Source in one non-yielding pass and read every script back (bytes, djb2, lines). Every write chunk asserted GameId 10770294697 and PlaceId 94361761899405.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- game.StarterPlayer.StarterPlayerScripts.Client.CountrysideLife (ModuleScript, 1090 -> 1148 lines; 41,854 B djb2 808115060 -> 44,923 B djb2 2770898980): the 5.1 API.
  - setSailBoost(multiplier) is Client.KiteHill's guarded hook. It takes a finite value >= 0; anything else falls back to the sails' own speed. The extra turn builds up in onRender.
  - isAnimating(model) and lapSeconds(model) serve the ride. lapSeconds is the tractor's lap = 2 x (route / TractorStudsPerSecond + TractorPauseSeconds) = 36 s, and 0 for any other mover.
  - stepTractor now uses the same tractorLap. moverOf(model) finds the live mover. [rewrite: whole Source from exact hunks over the checked base, step 1]
- game.StarterPlayer.StarterPlayerScripts.Client.Ducklings (ModuleScript, 704 -> 923; 24,141 B djb2 3092777723 -> 33,200 B djb2 2939147654): S6, the keepsake loop.
  - Every holder of a patch whose DuckKeepsake is true gets Assets.Games.DucklingKeepsake (else Duckling) waddling round Ducks.KeepsakeLoop at Ducks.KeepsakeStudsPerSecond on server time.
  - The loop is laid in that patch's Gate.ArrivalPoint frame and set on the floor by one ray per corner. It is drawn while the gate is within Fair.ParadeWithinStuds of the camera.
  - A grant during the session (DuckKeepsake nil -> true after the join's publish) shows Copy.KeepsakeDuckling once, with DuckJoin and a DuckHop burst.
  - Keepsakes drop on PlayerRemoving and in clearAll. Nothing runs while dark. [rewrite from hunks, step 2]
- game.ReplicatedStorage.Shared.Config.Balance (ModuleScript, 1188 -> 1192; 58,606 B djb2 1362495718 -> 58,935 B djb2 3455765214): RemoteCooldowns.Fair_Cheer = 2, Bubble.OfferRank.Cheer = 2, Regatta.CheerStuds = 40, plus one header line.
  - The base in Studio at install was the 7439f75 text (57,853 / 39795008) plus 753 B of other agents' later edits.
  - My first step-3 try stopped on BASE MISMATCH with nothing written. I rebuilt the hunks over the fresh base, and they applied with the predicted +329 B. [surgical hunks, step 3]
- game.ReplicatedStorage.Shared.Config.Content (ModuleScript, 3376 -> 3381; 126,113 B djb2 3185345855 -> 126,444 B djb2 501532535): Messages row 38 { id = "FairCheer", text = "" } (numbers only), Copy.ButtonCheer = "Cheer", and the header. The base had 510 B of other agents' edits after 7439f75; same procedure as Balance. [surgical hunks, step 3]
- game.ServerScriptService.Main (Script, 698 -> 700; 27,705 B djb2 1475818065 -> 27,849 B djb2 2508466840): REQUIRED_REMOTES gets "Fair_Cheer" in the same chunk that made the RemoteEvent. The header now says 15 remotes. DevHooks "Fair Race <arg>" passes its argument on, so Race Ghost reaches RegattaService.dev. [surgical hunks, step 3]
- game.ServerScriptService.Services.Analytics (ModuleScript, 262 -> 263; 10,006 B djb2 1988887210 -> 10,113 B djb2 944039696): Custom.FairCheer, a counter (20 of 100). [surgical hunks, step 3]
- game.ServerScriptService.Services.RegattaService (ModuleScript, 859 -> 991; 28,787 B djb2 2461115415 -> 34,989 B djb2 3685218873): S4's server half.
  - onCheer (line 767) is bound to Fair_Cheer at init (line 967). If Fair_Cheer, Ui_Notify or PondCentre is missing, it warns once and the regatta keeps running.
  - Studio only: dev("Race", "Ghost") starts a racers-only race for drill D37. A ghost race is never dropped for having no player, and raceOver ends it once every lane is in. [rewrite from hunks, step 3]
- game.StarterPlayer.StarterPlayerScripts.Client.Notify (ModuleScript, 408 -> 411; 15,593 B djb2 1179119621 -> 15,807 B djb2 2004851509): REGISTRABLE.FairCheer, because register refuses unknown rows, plus two comment lines. [surgical hunks, step 3]
- game.StarterPlayer.StarterPlayerScripts.Client.Regatta (ModuleScript, 1488 -> 1681; 51,075 B djb2 2878762132 -> 59,473 B djb2 1148182761): S4's client half. Bound only while Drop51Open.
  - An ActionBubble provider for mode Cheer mirrors the server's rules for display.
  - E and ButtonX go through a client-local CheerPrompt that rides on the player. It is created disabled; ActionBubble enables it while the offer has focus.
  - The one literal `remotes.Fair_Cheer:FireServer()` is at line 1526, with a local cooldown of RemoteCooldowns.Fair_Cheer and the Disc dimmed meanwhile.
  - The row 38 handler bursts CheerPuff (12) two studs over the cheerer's head and plays soft Claps there, within Fair.RenderWithinStuds. [rewrite from hunks, step 3]
- game.StarterPlayer.StarterPlayerScripts.Client.PropLife (ModuleScript, 368 -> 552; 12,757 B djb2 2251864063 -> 20,372 B djb2 1394111978): S3, the trailer ride.
  - The RideSpot offers Prop with Glyphs.Ride, label ButtonRide and its RidePrompt, while CountrysideLife.isAnimating(tractor) and lapSeconds > 0.
  - The press seats the rider. It hops them onto the RideSpot pose (Prop.SitRootLiftStuds up) over Prop.RideHopSeconds, then pins them each render frame after CountrysideLife's step.
  - The ride ends on any of: the lap's end, a jump, movement after Prop.SitGraceSeconds, the tractor no longer animating, the fair closing, or 5.1 going dark.
  - On release, rideOff ray-casts the ground Prop.RideOffStuds beyond the trailer's side (the RideSpot's facing side first, else the other). It stands the rider at hip height, facing away. A respawn ends the ride without moving anyone.
  - PropSeated is set to "Ride" while riding. [rewrite from hunks, step 4]
- game.StarterPlayer.StarterPlayerScripts.Client.PlotSigns (ModuleScript, 338 -> 468; 12,447 B djb2 2204116157 -> 17,811 B djb2 3964151354): S5, the rail pennant pop.
  - A Pennant_<gameId> tier that rises this session holds that game's rail pennant (RailFront and RailBack Pennants.Pennant_<gameId>) at PopScale 0.
  - Once the rail is in view within Contest.RailInViewStuds, the pennant pops. Its shown stars grow in Fair.StarGapSeconds apart, PennantFlap plays, then PennantBell Fair.BellAfterFlapSeconds later, and the rosettes' sparkle bursts.
  - unbind restores any hidden PopScale. Nothing runs while dark. [rewrite from hunks, step 5]

REMOTES:
- Fair_Cheer (RemoteEvent, client->server, payload: none, an intent with no arguments)
  - Fired by: StarterPlayer.StarterPlayerScripts.Client.Regatta (line 1526, the one literal FireServer site, from the CheerButton or from E on CheerPrompt through ActionBubble's activate).
  - Handled by: ServerScriptService.Services.RegattaService (onCheer). Checks, in order:
    1. RateLimiter.allow(player, "Fair_Cheer") first (2 s).
    2. Balance.Fair.Drop51Open, module ready, FairCardService.isOpen().
    3. PatchIndex is a whole number >= 1.
    4. The race is Racing and serverNow >= RaceStartsAt.
    5. The player has no lane in the race and no FairRoundService round.
    6. A live HumanoidRootPart within Regatta.CheerStuds (40) of the Mill Pond's PondCentre.
  - On success: Ui_Notify:FireAllClients(38, player.UserId, regatta game index 3) and Analytics.custom FairCheer. Every refusal is silent. Nothing is granted or saved.
- Ui_Notify (existing RemoteEvent, server->client; new row 38 FairCheer, payload: (38, cheerer UserId, game index 3); no words, no name)
  - Fired by: ServerScriptService.Services.RegattaService (FireAllClients).
  - Handled by: StarterPlayer.StarterPlayerScripts.Client.Notify, which passes it to Client.Regatta's registered row handler.

INTERFACE CONTRACT:
- Attributes:
  - Workspace.ClientFx.Games PropSeated (string: "Ride" while riding, the SitGroup while sitting, "" standing). Set by Client.PropLife; read by drills.
  - Player DuckKeepsake (bool, only while Drop51Open). Set by DucklingService (240's); read by Client.Ducklings.
  - Player Pennant_<gameId> (number tier). Set by FairCardService; read by Client.PlotSigns.
  - Player PatchIndex. Read by RegattaService.onCheer, Client.Regatta and Client.Ducklings.
  - Mill Pond race attributes (RaceState, RaceStartsAt, Lane<k>UserId). Set by RegattaService; read by Client.Regatta's cheerable().
  - Balance ModuleScript DevD51Dark (Studio only). Read by Balance (Drop51Open).
- Config keys added:
  - Balance.RemoteCooldowns.Fair_Cheer = 2
  - Balance.Bubble.OfferRank.Cheer = 2
  - Balance.Regatta.CheerStuds = 40
  - Content.Messages[38] = FairCheer
  - Content.Copy.ButtonCheer = "Cheer"
  - Analytics.Custom.FairCheer
- Existing keys read: Ducks.KeepsakeLoop, Ducks.KeepsakeStudsPerSecond, Fair.ParadeWithinStuds, Prop.SitRootLiftStuds, Prop.RideHopSeconds (0.3), Prop.RideOffStuds, Prop.SitGraceSeconds (0.3), Country.TractorStudsPerSecond, Country.TractorPauseSeconds, Country.SailTurnSeconds, Contest.RailInViewStuds, Fair.StarGapSeconds, Fair.BellAfterFlapSeconds, Fair.RenderWithinStuds, Copy.KeepsakeDuckling, Copy.ButtonRide, Tags.RideSpot.
- CountrysideLife API:
  - setSailBoost(multiplier: number)
  - isAnimating(model: Instance): boolean
  - lapSeconds(model: Instance): number (0 when the model is not the tractor)
- Authority:
  - The server owns every cheer rule, the race, the lanes and rounds, DuckKeepsake and the pennant tiers. The cheer grants and saves nothing.
  - The ride, the keepsake loop and the pennant pop are client-only visuals with no remote.
  - ClientState.Remotes lists no Fair_* remote (0 mentions).

INSTANCES CREATED:
- ReplicatedStorage.Remotes.Fair_Cheer (RemoteEvent): S4's remote, made in the same chunk that added it to Main's REQUIRED_REMOTES. Proven in Edit: it is a RemoteEvent under ReplicatedStorage.Remotes, which now holds 15 children.
- Runtime only (client-local, never in the place, only while Drop51Open):
  - Workspace.Terrain.RegattaCheerSpot (Attachment) with CheerPrompt (ProximityPrompt, Style Custom, E / ButtonX, disabled until focused).
  - Workspace.ClientFx.Games.Ducklings.Keepsake_<UserId> (Part clone).

ASSETS USED:
- None. Assets.Fx.CheerPuff, Assets.Games.DucklingKeepsake and PropButton.Glyphs.Ride are 243's builds. The sounds are existing Balance.Audio rows. No new rbxassetid.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (relative to T-Interactive/games/giant-pumpkin/, its foreman.json's dataSchemaFile). Untouched: SCHEMA_VERSION 4, schema-guard hash caffd607e8eae291 unchanged.

FIXES APPLIED:
- N/A. No review fix was routed to my files: review 244's four findings went to 246; for review 245, the GM installed #1 itself and sent #2 and the wave-3 keep-list to 246. No message arrived for CountrysideLife, PropLife or Ducklings.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. All 11 install read-backs were OK, and a final Edit probe matched every bytes/djb2 above, with --!strict first and the expected `return` / `end` / `})` last lines.
- [x] Remote cross-reference (R1): Fair_Cheer has one client fire (Client.Regatta:1526) and one handler (RegattaService), both with no payload. Row 38 has one sender and one registered handler. Scratch mirror-gate details are below.
- [x] Purchase-finished handlers are untouched. ProcessReceipt assignments in place: 1 (MonetizationService:385, untouched).
- [x] onCheer checks RateLimiter first, then typeof / whole / range on PatchIndex, then existence (root, PondCentre, remote, message index), then state (Racing after GO, no lane, no round). There are no client arguments, so R3 has nothing to judge.
- [x] No DataStore call added (E4: none); SCHEMA_VERSION = 4, untouched.
- [x] Every gameplay tunable (cooldown, reach, lap, hop, set-down, loop, gaps) is a Balance key. The remaining UPPER_SNAKE constants are presentation-only (FX counts, ray lengths, dim alpha), as PropLife's POND_SPLASH / OFFER_LIFT_STUDS already were. No loadstring, no _G, no bare wait / spawn / delay, no TextBox, no FilterStringAsync, no InvokeClient in the 9 wholly owned scripts.
- [x] Instances proved (Fair_Cheer RemoteEvent, 15 remotes).
- [x] get_console_output clean in the OPEN and DARK play sessions. The only lines were the server's "PlayerData: mode Memory", the engine's UIBlox FoundationProvider warnings, and my own probe lines.
- [x] Scratch mirror-gate (foreman.mjs mirror-gate) on a scratch folder: the 7439f75 mirror (69 scripts) plus my 11 installed sources. Result: 0 findings in all six gates; blocking 0.
  - remote-audit handlers 14, callers 15 (Fair_Cheer's R1 satisfied); exploit-lint, content-lint and selene 0; stylua 0 dirty; schema-guard v4, hash caffd607e8eae291.
  - Caveat: Studio's Balance and Content also carry the 753 B and 510 B of other agents' post-7439f75 edits, which this run did not see. Your mirror re-take is the gate of record. The repo was not touched.
- [x] Play-tested under the DevPlayLock ("luau-scripter-247 2026-10-26T05:49:06Z", with DevSeedJson seeding a DuckKeepsake player). OPEN results:
  - S6: Keepsake_45671162 drawn at the Patch1 gate (-46.2, 2.0, -77.4). Sampled in the ArrivalPoint frame it walks the loop (local x ±1.00, z 4.15 -> 7.00, turning at the corner), feet on the floor (Y 1.00).
  - Ghost race: DevHooks Fair Race Ghost started it. It went Racing, Done at 53.2 s, then Idle. A second Ghost call while one ran answered busy.
  - S4 server half (fired directly from the client; see issue #1):
    - Accepted at 39.3 studs while Racing: 2 Analytics FairCheer lines, CheerPuff at head + 2.
    - Refused: a third fire within 2 s, at 74.1 studs, while Idle, while Gathering, and while racing in a lane (Analytics stayed at 2).
  - S3:
    - At the moving trailer the bubble offered Prop with Glyphs.Ride and label "Ride", with RidePrompt enabled.
    - E seated the rider (PropSeated "Ride", Sit true). The pin held within 0.03-0.52 studs of the pose at a 15-fps background render.
    - The lap ended the ride 37.4 s after the press. That figure includes input latency and 1-s polling; lapSeconds is 36.
    - The rider was set down on the Terrain (root Y 3.65 = ground 0.02 + hip and half root 3.64) beside the trailer.
    - A jump in a second ride released at once (PropSeated "", Sit false, set 5 studs off the trailer's side, landed Running), and the Ride offer came back.
  - S5: Pennant_regatta went 0 -> 1. With the camera 195 studs away, both faces' pennant waited at PopScale 0. At the gate (37 studs) it popped (1.07 -> 1.00) and the star grew from Size 0 to 0.27 within 1.8 s.
  - Not exercised in play:
    - S6's grant notice (a mid-session nil -> true).
    - S5's flap and bell audio.
    - S3's ends on the tractor stopping, the fair closing, and respawn.
- [x] DARK (Balance DevD51Dark = true, fresh session):
  - Server and client Drop51Open were false. DuckKeepsake stayed absent despite the seed, and no Keepsake_ model was drawn.
  - No RegattaCheerSpot or CheerPrompt existed.
  - Fair_Cheer fired twice at 16.1 studs during a Racing ghost race: no Ui_Notify row, no CheerPuff, Analytics log empty.
  - At the animating trailer: no offer for 6 s and RidePrompt never enabled. The KiteBench still offered Prop (Sit).
  - All twelve rail Pennants rows (6 patches x 2 faces) stayed hidden. Console clean.
- [x] Clean-up: I stopped only my own sessions. DevPlayLock, DevSeedJson and DevD51Dark are cleared (read back nil). Studio is in Edit, with no sandbox, cheer spot, keepsake or DevHooks left over. Nothing saved or published.

ISSUES:
#1 [MEDIUM]: S4's CheerButton cannot show until 246's ActionBubble knows mode Cheer
Location: StarterPlayer.StarterPlayerScripts.Client.ActionBubble (still 242's 67,863 B djb2 3954738180): MODE_BUTTONS has no Cheer row, and there is no CheerButton LABEL_COPY row.
Expected: Client.Regatta's Cheer offer (rank 2) gets the bubble's focus, the CheerButton shows, and E on CheerPrompt fires Fair_Cheer.
Actual: bestOffer skips any offer whose mode has no MODE_BUTTONS row. So no Cheer button appears and CheerPrompt stays disabled. Nothing errors.
Impact: in Studio (where 5.1 is open) a spectator has no Cheer button until 246 lands; live is dark anyway. The server half and row 38 are verified by a direct FireServer.
Fix: luau-scripter 246 — add MODE_BUTTONS.Cheer -> CheerButton and its LABEL_COPY row (ButtonCheer), as the task gives it. Then re-run D37's client half: ghost race; a spectator within 40 studs sees Cheer; E cheers; the Disc dims for 2 s; a press during the cooldown sends nothing.

#2 [LOW]: the daily-gift pop opens the satchel over a trailer ride, and over a bench seat
Location: StarterPlayer.StarterPlayerScripts.Client.Satchel:578-598, with Balance.Gift.PopIdleSeconds = 3.
Expected: a 36-s ride runs without a panel popping over it.
Actual: while seated or riding, the player is input-idle and PropLife offers nothing. So with GiftReady, after 60 s in the session and one sale, the satchel pops on the Gift tab 3 s in (once per session). This was the "bubble offers nothing" I saw after a ride and after a regatta join/leave. Diagnosis:
- canAct and busy were fine: slot 1 still focused EmptyPlot.
- SatchelGui.Satchel was Visible, and chooseFocus skips providers while a panel is open (by design).
- Closing it restored the Prop offer at once.
The ride carries on under the satchel.
Impact: a returning player's first ride or seat of a session gets the gift satchel on top; one tap closes it, nothing is lost.
Fix: architect ruling, then Satchel's owner. For example, also hold the pop while Workspace.ClientFx.Games PropSeated ~= "". Not done here because Satchel is outside my files.

#3 [LOW]: S5 triggers on the Pennant_<gameId> attribute rising, not on row 33
Location: Client.PlotSigns onPennants (Section.Fair).
Expected: the delta's 4.3 reads the pop as following the new pennant's notice.
Actual: the tier rising this session is the trigger. FairCardService's announce writes the attribute, then row 33, then the rail's Visible, so the pennant is held at 0 before it ever shows, and it pops when the rail is in view (verified above).
Impact: none seen; the attribute is the server's one fact.
Fix: architect — accept this, or name row 33 as the trigger.

#4 [LOW]: edits beyond the listed files and scope
Location: Client.Notify (REGISTRABLE.FairCheer plus 2 comment lines), and Main beyond REQUIRED_REMOTES (the "15 remotes" header and devFair passing `first` for Race Ghost).
Why: Notify.register refuses an unknown row, and drill D37's ghost race is reached only through Main's DevHooks. Both are exact hunks over the 7439f75 base, listed above.
Fix: Game Master — accept, or route them.

#5 [LOW]: the ride's pin sags up to ~0.5 stud at a low render rate
Location: Client.PropLife stepRide (FairClient's render step).
Actual: with Studio in the background, RenderStepped ran at 15/s against Heartbeat at 60/s, so the seated character fell between pins: 0.03-0.52 studs off the pose. That fits a 66-ms fall; at 60 fps it is about 0.03 stud.
Impact: invisible on a real client.
Fix: none needed. If a review wants it, also pin on Heartbeat.

WAITING ON AIDEN:
- None new. Drop 5.1's live_publish gate from report 239 stands as filed. Nothing here opens 5.1 on a live server; DROP51_ENABLED stays false.

TOTAL: 11 scripts (0 created, 11 modified), 11,710 lines (10,779 before, +931)
READY FOR REVIEW

GAME MASTER (2026-10-26): verified in Studio: the 8 scripts only 247 wrote equal their after bytes and djb2; Client.Regatta 59,473 / 1148182761 with its literal Fair_Cheer site; Balance 58,935 and Content 126,444 carry 247's rows; Fair_Cheer is a RemoteEvent, 15 remotes, Main requires it; 69 scripts; no Dev attribute; DROP51_ENABLED false. Rulings: #1 routed to 246 (ActionBubble mode Cheer); #2 (the gift pop over a ride or a seat) to the wave-3 fix round (Satchel); #3 accepted (the Pennant_<id> attribute is the server's one fact); #4 accepted (Notify's REGISTRABLE row and Main's header and devFair argument); #5 accepted (the pin at 60 fps is about 0.03 stud).
