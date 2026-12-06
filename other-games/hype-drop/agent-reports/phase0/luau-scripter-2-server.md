=== SCRIPTER REPORT ===
Cycle: 1 (HYPE DROP Phase 0: code and world build; scripter run 2 of 5)
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase0/luau-scripter-2-server.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2), amended by reports/06-roblox-architect-rev3-production-plan.md (revision 3) and reports/09-roblox-architect-rev3.1-fit.md (revision 3.1: RB1-RB16, F1-F11); an RB block beats rev 3, rev 3 beats rev 2
Mode: A full build (the Game Master's "Mode create"; run 2 of 5: the five gameplay services and Main, built on run 1's modules, which were required and never rewritten)
Task: SetService, RhythmService, StageService, ProgressionService, MonetizationService (the Giant Pumpkin port) and Main (boot asserts per rev 3 A3 + RB14, lightFloor, DevHooks incl. AssetAudit), complete to the PLAY-TEST WALKTHROUGH.

SCRIPTS CREATED:
- ServerScriptService.Main (Script, 1148 lines) — boot: 16 build checks (store name, 7 remotes, track windows, gear/venue templates with BaseParts and footprint, A2 part flags, RB13 sockets, Neon contract, screens with RB14, pulse parts with TextureID read only on MeshParts, asset id format, Content.Anims rows, 12x12 rival pixels, 12 Assets.Fx and Booth1..8, grade-tint luma, top gear cost; the first failure errors the boot) and A3's three warnings; Studio lightFloor() warning; ScreenOrientation LandscapeSensor; init order PlayerData -> Analytics -> StageService -> SetService -> RhythmService -> ProgressionService -> MonetizationService; join (leaderstats, assignBooth, CharacterAdded -> placeAtDeck, joinData through safeCall) and leave in the A:280 order; ServerStorage.DevHooks (Studio only) with every A:290-298 op plus AssetAudit
- ServerScriptService.Services.StageService (ModuleScript, 721 lines) — booths by tag: assignBooth (Stage.AssignOrder, StageFull), placeAtDeck (DeckSpot + Stage.RootHeightOffset, anchored, WalkSpeed 0, JumpPower 0, DJHeadphones through AddAccessory in pcall, no tint), applyProfile, applyGear (PivotTo the anchor WorldCFrame, LightCone<n>/LaserBeam<n> wired by name, Level/SpawnBeat, markLanded), applyVenue (SwapBeat then Venue at once; Backdrop clone at (cx, 4, -42) with VenueId, CrowdField strips, pit fans and plate at the SwapBeat's server time), applyGlow, setFans (impostor Decal rule), writeNamePlate (all four labels), clear, dev Showcase
- ServerScriptService.Services.SetService (ModuleScript, 529 lines) — the set (rows in order, a boss row every Set.BossEveryTracks, availability windows), the time-derived beat clock driving RhythmService once per crossed beat, track attributes, Crowd meter, headline arming (music drop, phrase, carry), start (HeadlineDrops, bonus) and end, ActivePlayers, DailyRequestTrack, shouts with Ui.ShoutMinGapSeconds, nextDownbeat, dev Track and FillCrowd
- ServerScriptService.Services.RhythmService (ModuleScript, 1064 lines) — Rhythm_TapBatch handler (A:604 validation), scoring (offset, slot, first tap per slot, rests, Easy/Normal/slot windows), combo and missedRun, meter, drop arming/carry/start/payout, passive pay, headline co-op bonus, boss win/loss with ShoutBoss, one PlayerData.update per batch or beat with the cheers carry, analytics funnel and economy events, publish, AutoGroove/Window/Snapshot dev
- ServerScriptService.Services.ProgressionService (ModuleScript, 736 lines) — Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow, Boost_Use handlers; fan mail and glow checks on join; Gig Days streak; boss glows; publish (the spec's refreshVenueReady: VenueReady edge toast + analytics, LevelCap, CapReached); play-time clock; dev Cheers/Fans/Gear/Venue
- ServerScriptService.Services.MonetizationService (ModuleScript, 506 lines) — the Giant Pumpkin port: the only ProcessReceipt (ledger + boost tokens in one update, then saveNow), pass checks with Pass_<Key>, pass activation (VipBooth adds the Gold glow), Price_<Key> for real ids only, Studio DevOwnedPasses, dev Receipt and PassGrant

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 495 -> 496 lines; run 3 had already added its own rows) — CONFIG ADDED: Stage.CharacterWaitSeconds = 10, the WaitForChild timeout placeAtDeck needs (no other key was missing) [surgical: one multi_edit inside Stage, re-read once, head and tail intact]

CONFIG ADDED:
- Balance.Stage.CharacterWaitSeconds = 10 (StageService.placeAtDeck waits this long for a new character's HumanoidRootPart)

REMOTES:
- Rhythm_TapBatch (RemoteEvent, client->server, payload: taps {number}, 1..Rhythm.MaxTapsPerBatch client workspace:GetServerTimeNow() times) fired by StarterPlayer.StarterPlayerScripts.Client.BeatInput (run 3; not in Studio yet), handled by ServerScriptService.Services.RhythmService
- Gear_Buy (RemoteEvent, client->server, payload: gearIndex number 1..#Content.Gear) fired by Client.HoloShop and Client.Panels (runs 3-4; not in Studio yet), handled by ServerScriptService.Services.ProgressionService
- Venue_Book (RemoteEvent, client->server, payload: none) fired by Client.Panels (run 3; not in Studio yet), handled by ServerScriptService.Services.ProgressionService
- Settings_Set (RemoteEvent, client->server, payload: settingIndex number 1..#Content.Settings, valueIndex whole number row.min..row.max) fired by Client.Panels (run 3; not in Studio yet), handled by ServerScriptService.Services.ProgressionService
- Style_SelectGlow (RemoteEvent, client->server, payload: glowIndex number 1..#Content.Glows) fired by Client.Panels (run 3; not in Studio yet), handled by ServerScriptService.Services.ProgressionService
- Boost_Use (RemoteEvent, client->server, payload: boostIndex number 1..#Content.Boosts) fired by Client.Hud BoostBar (run 3; not in Studio yet), handled by ServerScriptService.Services.ProgressionService
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex number, a number?, b number?, c number?, displayName string?) fired by StageService, SetService (shouts, FireAllClients), RhythmService, ProgressionService, MonetizationService and PlayerData, handled by StarterPlayer.StarterPlayerScripts.Client.Notify (run 3); no server handler, by design

INTERFACE CONTRACT:
- N/A (mode A; the contract for runs 3-5 is API FOR LATER RUNS below)

INSTANCES CREATED:
- None at edit time. At run time only: ServerStorage.DevHooks (BindableFunction, Studio play sessions only, made by Main), Players.<name>.leaderstats (Folder; IntValue Cheers, IntValue Venue), gear clones in Booth<i>.Gear, venue clones as Booth<i>.Backdrop, a DJHeadphones Accessory on each booth owner's character

ASSETS USED:
- None (no asset id appears in any script of this run; the headphones, templates and impostor images are referenced by instance, never by id)

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  Each Source's bytes, line count and FNV-1a hash in Studio equal the local StyLua-formatted, Selene-clean file: Main 36994 B / 1148 / d1e8d9b9; StageService 25215 / 721 / f522ab23; SetService 17104 / 529 / 9b123efd; RhythmService 35841 / 1064 / 7f67aa4e; ProgressionService 25697 / 736 / 2e050f1d; MonetizationService 16777 / 506 / 402cfd3c. Written in 18 execute_luau chunks (each returned the running byte count, all matching), then one 2-edit multi_edit on RhythmService (payDrop keeps the booth's drop beats; old text absent, new text present after it). script_read of the last lines of Main and RhythmService ends at the module's last statement. All six start "--!strict".
- [ ] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  Not verifiable in this run: the callers are run 3's client scripts, which are not in Studio yet (script_grep "FireServer": no match), so a mirror-gate today shows R1 x6 (HIGH). Server side proven: script_grep "OnServerEvent" finds exactly one handler per client->server remote (Rhythm_TapBatch in RhythmService, the other five in ProgressionService) and none for Ui_Notify. Pairing proven: the gate preview with a probe client file calling Remotes.<Name>:FireServer(...) for all six returned remote-audit 0 findings and MIRROR GATE PASSED. Run 3 must fire with the remote name as the last segment (API below).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1
  script_grep "ProcessReceipt%s*=" finds exactly one: MonetizationService.init. The only purchase-finished connection is the server's PromptGamePassPurchaseFinished (it confirms ownership with UserOwnsGamePassAsync, Studio excepted); no client code exists yet. Products rows carry no ids, so nothing can be prompted or granted live.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  All six follow A:585-593: RateLimiter.allow first, then typeof/whole/finite, range, BoothIndex > 0 (Rhythm_TapBatch, Gear_Buy, Venue_Book, Boost_Use; the Data Flow table gives Settings_Set and Style_SelectGlow none), PlayerData.canWrite, state, one PlayerData.update, publish; silent failure everywhere. Client arguments are indices or tap times only (gearIndex, settingIndex, valueIndex, glowIndex, boostIndex, taps); prices, levels, caps and rewards come from Balance, Content and RhythmMath.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1
  No DataStore call in any run 2 script; PlayerData (run 1) is unchanged; no profile field was added (no schema change).
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  Every tunable reads Balance; named constants are unit facts or sentinels (NO_BEAT -1, CROWD_PER_HIT 1, TRAILING_SECONDS 1, HALF_BEAT 0.5, PIXEL_GRID 12) and Content ids/keys validated at init. No loadstring, no wait(/spawn(/delay(, no TODO.
- [x] Instances proved with search_game_tree / inspect_instance
  search_game_tree ServerScriptService: Main (Script) and Services.{PlayerSchema, RateLimiter, Analytics, PlayerData, StageService, SetService, RhythmService, ProgressionService, MonetizationService} (ModuleScripts). Balance's new row present exactly once.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  No line from any write or test of this run. The log holds only asset-generation notices, world-builder's ClubDanceTiles2 NetFail, another agent's 'Technology' read and run 1's harness lines.
- [x] Load test: a clone of the Services folder (parented to nil) requires all five new modules without error; each returns a frozen table with the API listed below.
- [x] StageService.init on that clone against the live world: no error, 8 booths resolved, and a fingerprint of every booth attribute, part/decal transparency and colour, label text, backdrop VenueId and gear count is identical before and after (the empty-Garage reset is a no-op on the authored booths).
- [x] Boot rehearsal: Main's own check code (its Source above "-- Boot") loaded into a nil-parented ModuleScript and run read-only: all 16 build checks pass (2.6 ms); lightFloor() = "ok"; AssetAudit = "ok" + {"mapBaseParts":340,"mapMeshParts":91,"mapLightsEnabled":20,"gearModels":0,"ownedBooths":0,"warnings":["animation ids not published yet (their fallback motion plays): DJ_GrooveRm"]}. The DJ_GrooveRm warning is A3 #12 and prints once per boot as a warning, not an error.
- [x] Live Booth4 (world-builder run 2's booths exist): every name StageService and RhythmService touch is present with the expected class (11 Anchor_<id>, ConeTarget1..5, LaserTarget1..6, FillAtt.FrontFill, HushAtt.HushSpot, DJDeck.DeckLights, NamePlate.PlateGui with NameLabel/VenueLabel/FansLabel/TrophyLabel, GlowStrip, DeckSpot, Gear, Backdrop, 18 CrowdPit cards each with Decal Impostor, 4 CrowdField rows each with Texture Strip; PrimaryPart AnchorRoot). placeAtDeck's target root CFrame is (-12, 7.5, -28) facing +Z (walkthrough step 1). Templates carry LightCone1..5 and LaserBeam1..6 for the wiring.
- [x] Foreman gate preview on a scratch tree (the 16 scripts, foreman.json, selene.toml, stylua.toml, content/assets.json): exploit-lint 0, content-lint 0, schema-guard 0 (version 1), selene 0, stylua 0; remote-audit R1 x6 only, which a client probe clears (see R1 above). The real mirror and gate are the Game Master's step; nothing was written to games/drop/src-mirror.
- [ ] Runtime behaviour in a play session
  Not run by design (the Game Master boot-checks after this run). Everything static is proven above.

ISSUES:
#1 [MEDIUM]: Walkthrough step 8 can exceed 12 s when FillCrowd lands late in a track
Location: ServerScriptService.Services.SetService (armHeadline); architecture A:1281
Expected: HeadlineDrops >= 1 within 12 s of the two clicks after FillCrowd   Actual: per A:336-338 a headline armed when fewer than Headline.MinBeats beats would remain (any arm in roughly the last 19 beats of a track) carries to beat Headline.CarryStartBeat of the next track, about 15-20 s later
Impact: the computer-player can mark step 8 failed although the headline works as specified
Fix: Game Master / computer-player — call FillCrowd when (TrackLengthBeats - current beat) > 24, or wait up to 25 s; architect only if the 12 s promise should hold in every case

#2 [LOW]: Each track runs Rhythm.ScoreLagBeats closing beats before the next Gap
Location: ServerScriptService.Services.SetService (onHeartbeat)
Expected: A:333 "At lengthBeats it calls RhythmService.onTrackEnd(row) and starts the next track"   Actual: the clock keeps processing beats lengthBeats..lengthBeats + 1 (ScoreLagBeats 2) so the last two slots close (A:644, late batches still score) before onTrackEnd; then the Gap starts
Impact: the gap between tracks is about 1 s longer; boss hits and drop payouts on the last beats are counted instead of lost
Fix: architect — accept, or name another rule

#3 [LOW]: VIP Booth's "gold NamePlate trim" has no instance to colour
Location: StageService.writeNamePlate; architecture A:858
Expected: a gold NamePlate trim for VipBooth owners   Actual: not built: neither the booth spec (A:1001, rev 3 C4) nor world-builder's PlateGui names a trim instance, and the pass has no id (gate #5)
Impact: none until the pass exists; VipBooth already grants the Gold glow
Fix: architect / ui-designer — name the trim instance; then luau-scripter colours it for Pass_VipBooth owners

#4 [LOW]: Choices made where the spec is silent (for the architect to confirm)
Location: SetService, RhythmService, ProgressionService
Expected: spec wording   Actual: (a) the Gig Days streak stays on day 7 while it holds and a missed day restarts it at day 1; (b) the RequestTrack toast goes out once per join; (c) the VenueReady toast's {venue} is the next venue (the one that "wants you"), its analytics venue the current one; (d) Boost_Use needs a booth (generic handler order), Settings_Set and Style_SelectGlow do not (Data Flow table); (e) a Hype Shot is refused, token kept, while the meter is already full; (f) a tap batch with any non-number entry is dropped whole; (g) dev Cheers and Fans set the balance to n; (h) the drop payout and its DropPayout notify come when the drop's last slot closes (DropEndBeat - 1 + Rhythm.ScoreLagBeats), and the booth keeps DropStartBeat/DropEndBeat after the payout until the next drop arms or the track changes; (i) the meter is frozen (no gain, no miss loss) from arming to the payout; (j) the venue backdrop swaps at the SwapBeat's server time, gear clones at once with SpawnBeat in the future
Impact: none expected; each is documented in the module headers and below
Fix: architect — confirm or amend

#5 [LOW]: A3 #2's MeshPart reads may be refused to a game script
Location: ServerScriptService.Main (partFlagFailure)
Expected: DoubleSided, RenderFidelity and CollisionFidelity checked at every boot   Actual: each read is in pcall; a property a server script may not read is skipped instead of failing the boot (in Edit all 91 MeshParts pass every flag)
Impact: a wrong flag on one of those three would go unnoticed at boot only
Fix: roblox-playtester — confirm DevHooks AssetAudit returns "ok" in a play session (Test 7.2)

WAITING ON AIDEN:
- pricing: already open as gate #5 (do not duplicate): the 2 pass and 2 developer product ids. Until then MonetizationService prompts, checks and grants nothing live and publishes no Price_<Key>.
- studio_ui: already open as gate #4 (do not duplicate): Studio API access (PlayerData plays Memory in Studio, so this run does not depend on it) and R15-only (placeAtDeck and the headphones also work on R6).
- studio_ui: save the place (Ctrl+S in the open "music game" session): the six scripts of this run and the Balance row exist only in the open session; world-builder run 2's booths need the same save, so one save covers both.

API FOR LATER RUNS:

Server modules (runs 3-5 do not call them; listed for the reviewer and later server work). Every module returns a frozen table; Main inits them in this order and calls the rest.
- StageService: init(); assignBooth(player); placeAtDeck(player, character); applyProfile(player); applyGear(player, gearId: string, level: number, spawnBeat: number); markLanded(player, gearId); applyVenue(player, venue: number, swapBeat: number, swapAt: number); applyGlow(player); setFans(player); writeNamePlate(player); boothIndexOf(player): number; boothModel(player): Model?; boothModels(): {Model}; clear(player); dev("Showcase", bool): string
- SetService: init(); current(): Track? ({serial, rowIndex, row, startTime, length, playing, isBoss, isRequest, lastBeat}); isPlaying(); isHeadlineSlot(serial, slot): boolean; isHeadlineArmed(); crowdTarget(); dailyRequestRow(); addCrowd(n); nextDownbeat(): (beat, serverTime) or (-1, now); shout(messageId, a?, b?, c?, displayName?); dev("Track", trackId) / dev("FillCrowd"): string
- RhythmService: init(); onJoin(player); clear(player); publish(player); onBeat(k); onTrackStart(); onTrackEnd(row); onHeadlineStart(); activeCount(): number; canUseHypeShot(player): boolean; useHypeShot(player): boolean; dev("Window" | "AutoGroove" | "Snapshot", player, arg): string. Cheers and Fans are credited through one internal PlayerData.update per batch, beat or payout (the spec's credit/creditFans); the fraction of per-hit pay carries in memory.
- ProgressionService: init(); onJoin(player); publish(player) (the spec's refreshVenueReady); onHeadline(player); onBossClear(player); clear(player); dev("Cheers" | "Fans" | "Gear" | "Venue", player, a, b): string
- MonetizationService: init(); onJoin(player); ownsPass(player, key): boolean; processReceipt(receiptInfo); clear(player); dev("Receipt" | "PassGrant", player, a, b): string
- Lazy requires (cycle breakers): SetService -> RhythmService; RhythmService -> ProgressionService; MonetizationService -> ProgressionService.

Remote firing rule (Foreman R1 pairs by the last name segment): fire as Remotes.Rhythm_TapBatch:FireServer(taps), Remotes.Gear_Buy:FireServer(gearIndex), Remotes.Venue_Book:FireServer(), Remotes.Settings_Set:FireServer(settingIndex, valueIndex), Remotes.Style_SelectGlow:FireServer(glowIndex), Remotes.Boost_Use:FireServer(boostIndex), where Remotes is ReplicatedStorage.Remotes. A local alias like `local tap = Remotes.Rhythm_TapBatch; tap:FireServer()` breaks the pairing (leaf "tap"). Payloads are exactly run 1's; the server ignores extra arguments, drops a whole tap batch with a non-number entry, and reads at most Rhythm.MaxTapsPerBatch taps.

The beat clock (all clients): beat k of the current track is at TrackStartTime + k x 60 / TrackBpm (workspace:GetServerTimeNow() time base); playable beats are 0..TrackLengthBeats - 1; scoring slot = round to the nearest beat. TrackStartTime changes at every track start (TrackIndex may repeat). After the last beat, SetState stays "Playing" for Rhythm.ScoreLagBeats more beats (the closing beats), then the next track's attributes are written with SetState "Gap" until its TrackStartTime (Set.GapSeconds, Set.BossGapSeconds before a boss row). Server judgement: tap time minus offsetSeconds(Set_audioOffset); Easy windows while TutorialStep < Tutorial.DoneStep, else the row's difficulty; DevWindow "slot" widens Good to half a period.

Player attributes (writer, type, when):
- DataState (string "Loading" | "Ready" | "Unsaved"), DataSaving (boolean): PlayerData (run 1)
- BoothIndex (number 1..8, 0 = no booth): StageService.assignBooth, at join before the profile loads (StageFull toast with 0)
- TutorialStep (number 0..3): RhythmService.publish; 0 -> 1 on the first scored hit, 1 -> 2 on the first drop's first beat (RhythmService), 2 -> 3 on a gear purchase (ProgressionService writes the profile, then calls RhythmService.publish)
- Difficulty (string "Easy" | "Normal"): RhythmService.publish, on every publish (track start, tutorial change)
- Cheers (number, whole): RhythmService.publish, after every committed batch, beat (passive), payout, purchase, fan mail, streak reward and dev grant; leaderstats.Cheers (IntValue) mirrors it (same writer)
- Fans (number, whole, only grows): ProgressionService.publish, after drop, headline and boss payouts and dev
- VenueIndex (number 1..5), LevelCap (number), VenueReady (boolean): ProgressionService.publish; leaderstats.Venue (IntValue) mirrors VenueIndex (same writer)
- Combo (number): RhythmService.publish, after every judged tap and when two skipped tap beats break it
- HypeMeter (number 0..Meter.Max): RhythmService.publish; frozen from arming to the payout, 0 at the drop's first beat
- DropArmed (boolean): RhythmService.publish; true from arming until the drop's first beat (also while a drop carried to the next track waits)
- Hits, PerfectHits, Drops, Headlines, BossClears, BestCombo (numbers, the lifetime profile stats): RhythmService.publish
- TapsScored (number, this session's judged taps, misses included), BossHits (number, this boss track's hits; 0 at every track start): RhythmService.publish
- Gear_<id> (number 0..25, all 11 rows, 0 = not owned), GlowSelected (string glow id), Glow_<id> (boolean, all 7: owned or pass-owned), StreakDays (number 0..7), Set_<key> (number, all 8 settings), HypeShots, CrowdPushes (numbers): ProgressionService.publish, at join and after every change
- Pass_DoubleCheers, Pass_VipBooth (boolean): MonetizationService, at join (after markReady) and on activation
- DevWindow (string "slot" | "normal"): RhythmService.dev, Studio only, absent until the Window op

Booth attributes (Workspace.Map.Booths.Booth<i>; an empty booth reads OwnerUserId 0, Venue 1, SwapBeat -1, FansVisible 4, Glow "magenta", DropStartBeat -1, DropEndBeat -1, Combo 0):
- OwnerUserId (number): StageService, at assignBooth and clear
- SwapBeat (number) then Venue (number 1..5): StageService.applyVenue, written together at booking (SwapBeat first). SwapBeat >= 0: the backdrop, CrowdField strips, FansVisible and NamePlate change at the server time of that beat of the current track (Moving Day). SwapBeat -1: applied at once (join, a booking in a Gap or past the last bar line, dev Venue, Showcase)
- FansVisible (number 4..18): StageService, after gear purchases, at the venue swap, at join and clear
- Glow (string glow id): StageService.applyGlow (Style_SelectGlow, join, clear)
- DropStartBeat, DropEndBeat (number, -1 = none): RhythmService. Written at arming for the current track (DropStartBeat = nextBar(k + Meter.RiserBeats), so at least 4 beats of riser and hush), or at the next track's start for a carried drop (Meter.CarryStartBeat). They stay after the payout (in the past) until the next drop arms; every track start without a carried drop resets them to -1. The drop runs [DropStartBeat, DropEndBeat); the DropPayout notify arrives at beat DropEndBeat - 1 + Rhythm.ScoreLagBeats
- Combo (number): RhythmService.publish (the owner's combo, for every client's aura)
- Gear model Booth<i>.Gear.<id> (a clone of Templates.Gear.<id> pivoted to AnchorRoot.Anchor_<id>, LightCone<n>.Attachment1 = ConeTarget<n>, LaserBeam<n>.Attachment1 = LaserTarget<n>): Level (number), written at the clone and on every later level; SpawnBeat (number), written once at the clone: the next bar line of the current track when bought while Playing (the client drops it on its cable at that beat), -1 when bought in a Gap or past the last bar line, restored at join or granted by dev; StageService.markLanded sets it to -1 at that beat's time + Stage.GearDropSeconds, so a late joiner never replays a landing
- Backdrop (Booth<i>.Backdrop, a clone of Templates.Venues.<id>): VenueId (string), written on every swap

ReplicatedStorage attributes (SetService; written at a track start in this order: SetState "Gap", TrackIndex, TrackBpm, TrackLengthBeats, TrackKind, TrackRival, TrackClearHits, BossActive, DailyRequestTrack, TrackStartTime, then HeadlineStartBeat, HeadlineEndBeat, HeadlineArmed; then each booth's DropStartBeat/DropEndBeat):
- SetState (string "Gap" | "Playing"); TrackIndex (Content.Tracks index); TrackStartTime (server time of beat 0); TrackBpm; TrackLengthBeats; TrackKind ("set" | "boss"); TrackRival (rival index, 0 = none); TrackClearHits; BossActive (boolean, the whole boss row, its Gap included); DailyRequestTrack (Content.Tracks index of today's request: set row (UTC day % set rows) + 1; recomputed at every track start)
- ActivePlayers (number of players who scored a tap within Rhythm.ActiveWindowSeconds; refreshed every beat)
- CrowdMeter (number; +1 per hit, + ceil(CrowdTarget x Boosts.CrowdPushFraction) per Crowd Push; frozen at the target while a headline is armed or running; 0 when it ends), CrowdTarget (number; Headline.BaseTarget + Headline.PerPlayerTarget x ActivePlayers, fixed when a build starts; 80 at server start)
- HeadlineArmed (boolean, armed or running), HeadlineStartBeat, HeadlineEndBeat (numbers, -1 when none or while the headline is carried to the next track): the headline runs [HeadlineStartBeat, HeadlineEndBeat) and every hit inside it pays x Headline.Mult
- HeadlineDrops (number since server start; +1 on each headline's first beat, together with the HeadlineBonus to contributors)
- Price_<Key> (number): MonetizationService, real ids only (none today)

Ui_Notify messages fired by run 2 (messageIndex = Content.MessageIndex[id]; slots per run 1's contract):
- StageFull (no slots): StageService, a player with no booth
- GearLanded (a = gear index): ProgressionService, when a first level lands (SpawnBeat time + Stage.GearDropSeconds)
- DropPayout (a = Cheers, b = Fans, c = 1 Perfect Drop else 0): RhythmService, when the drop's last slot closes (the payout card)
- VenueReady (a = the next venue's index): ProgressionService, once per venue per session on the false -> true edge
- VenueBooked (a = the new venue): ProgressionService, to the booker
- ShoutVenue (a = venue, displayName = the booker's DisplayName): SetService.shout to all
- HeadlineBonus (a = Cheers, b = Fans): RhythmService, on the headline's first beat, to each contributor (Headline.MinHits hits since the last headline)
- BossCleared (a = Cheers, b = Fans, c = rival index) / BossLost (a = rival index): RhythmService, at the boss track's end (a loss needs at least 1 boss hit)
- ShoutBoss (a = number of winners, b = rival index): SetService.shout to all, when at least one player won
- FanMail (a = Cheers): ProgressionService, at join after FanMail.MinAwaySeconds away
- StreakDay (a = day 1..7, b = Cheers): ProgressionService, the first headline of a UTC day
- GlowUnlocked (a = glow index): ProgressionService (boss clears, streak days, venues, join) and MonetizationService (pass)
- RequestTrack (a = DailyRequestTrack index): ProgressionService, once per join
- PurchaseThanks (a = Products.DevProducts index), PassActive (a = Products.Passes index): MonetizationService
- Shouts: at most one per Ui.ShoutMinGapSeconds server-wide; one inside the gap is dropped

DevHooks (ServerStorage.DevHooks, a BindableFunction made by Main only in Studio play sessions; call `return game.ServerStorage.DevHooks:Invoke("<Op>", ...)` with datamodel_type "Server"; every op returns a string, an error inside comes back as "error: <op>: <message>", an unknown op as "unknown op", a missing player as "no player"):
- MathCheck() -> "ok <n>" (RhythmMath.selfTest; "ok 213" today) or the first failing case
- LightFloor() -> "ok" or the first failing check (e.g. "Lighting.Brightness 0.80 < 1.00")
- AssetAudit() -> two lines: "ok" or the first failing build check; then a JSON {mapBaseParts, mapMeshParts, mapLightsEnabled, gearModels, ownedBooths, warnings[]}
- Window(name, "slot" | "normal") -> "ok slot" | "ok normal" (also sets the DevWindow attribute) | "bad arguments" | "not ready"
- AutoGroove(name, bool) -> "ok true" | "ok false": a Perfect on every tap beat through the real scoring
- Snapshot(name) -> JSON of the rhythm state (serial, lastScoredSlot, combo, missedRun, meter, drop, cheersCarry, headlineHits, bossHits, tapsScored, devWindow, autoGroove)
- FillCrowd() -> "ok <meter>/<target>" (CrowdMeter = CrowdTarget - 1, so the next hit arms) | "armed"
- Track(trackId) -> "ok <trackId>": ends the current track now (its boss result and drops settle) and starts that row after its Gap | "no track <id>" | "bad arguments"
- Cheers(name, n) -> "ok cheers <n>"; Fans(name, n) -> "ok fans <n>" (each sets the balance, capped at Economy.CheersCap); Gear(name, gearId, level) -> "ok gear <id> <level>" (clamped to the venue's cap; the piece appears at once); Venue(name, n) -> "ok venue <n>" (moves at once, gear kept, venue glows unlocked); each also "bad arguments" | "refused" | "not ready"
- Showcase(bool) -> "ok showcase true" | "ok showcase false": every booth gets every gear at the last venue's cap, the last venue's skin, 4 rows and 18 fans; false re-applies every owner's profile and empties the rest
- Rejoin(name, seedJson?, "raw"?) -> "started" | "started (seed <result>)" | "busy" | "left": leave (awaiting the release), Seed or SeedRaw, join again, re-place the character
- Seed(userId, json), SeedRaw(userId, json), SeedLock(userId, ageSeconds | -1 | -2), FailNext(n), PeekStore(userId), SaveNow(name), Session(name), UpdateProbe(name, kind) -> PlayerData.dev strings (run 1)
- Receipt(name, key, purchaseId) -> "PurchaseGranted" | "PurchaseGranted (already in ledger)" | "NotProcessedYet" | "no product <key>"; PassGrant(name, key) -> "granted <key>" | "no pass <key>"
- Analytics(n?) -> the newest n lines of the Studio analytics log, or "empty"

Walkthrough notes for the computer-player: step 1's DJ root target is exactly (-12, 7.5, -28); step 3 returns "ok slot"; step 5's DropStartBeat/DropEndBeat stay readable after the drop (they no longer reset at the payout); step 8 see ISSUES #1; step 9's Booth4.Venue changes at once and the Backdrop's VenueId within one bar (at most 2.4 s at 100 BPM).

TOTAL: 6 scripts, 4704 lines
READY FOR REVIEW
