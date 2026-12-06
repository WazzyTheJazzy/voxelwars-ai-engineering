# HYPE DROP — Architecture Document
Cycle: 4 planning (the story build, starting tonight; cycle 2 closing, cycle 3 = the character plan) | Studio: not provided (paper only; place "music game", placeId 106505494394351, universe 10772403712; no Studio calls made) | Report path: T-Interactive/games/drop/reports/c4/roblox-architect-story.md
Architecture: T-Interactive/games/drop/architecture.md (rev 2) amended by reports/06 (rev 3), reports/09 (rev 3.1), reports/c2/roblox-architect-showtime.md (cycle 2), reports/c3/roblox-architect-characters.md (cycle 3 plan), all read from disk; code = src-mirror/ (32 scripts, 1,021,795 B); brief C:\Users\aiden\.claude\plans\indexed-wandering-wigderson.md read in full | Task: TYPE B (expansion) "Bring Back the Drop / The Forever Loop": a solo Story mode beside the Live Arena, story cutscenes with dialogue, a Tour Log, loop pressure, story save data (schema v2); tonight a playable Prologue in Studio
Task type: B | Genre: rhythm clicker / incremental (HYPE DROP)
HOOK: You're the DJ: tap on the beat to hype your crowd until the beat DROPS and the whole arena erupts, and every upgrade is new stage gear that joins the show.
ORIGINALITY CHECK: PASS
Originality source: online (WebSearch 2026-10-27: the villain plan, cast names, place names and title; sources under Originality Check), loop, metadata and place structure carried from cycle 2 (report 06; rev 2 online check 2026-10-21)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 900 (hard limit 3,000; actual before this cycle 340 static under Workspace.Map, Showcase 588 server / 692 client worst with Showtime; this expansion adds 0 static parts and at most 18 client-local parts, worst 710)

## How to read this
- **Format.** A TYPE B plan written as a delta, following the rev 3 and cycle 3 precedent. Rewriting the 1,343-line rev 2 document plus three amendments into one file tonight would risk drift in the parts that work. Precedence: this document beats cycle 3, which beats cycle 2, then rev 3.1, rev 3 and rev 2. Everything not named here stays in force word for word.
- **What changes.** Schema v1 becomes v2 (approved). There are 3 new remotes (7 become 10) and 4 new scripts (32 become 36). The SetState gains the value "Scene". The arena join changes: the booth is now claimed after a choice. Content and Balance gain new rows.
- **Notation.** "Booth-relative" means { x offset from the booth's centre x, world y, world z }, which is the Content.Shots convention. Booth 4 has cx = −12. Line numbers are src-mirror Source lines, all verified in this run.
- **Verified seams.**
  - SetService:304-313 (the track publish).
  - Main:1006 (PlayerData.init) and Main:1075-1081 (join → assignBooth).
  - StageService:526-579 (assignBooth, placeAtDeck, applyProfile).
  - PlayerData:123 (SET_FIELDS), 127 (WHOLE_MAP_FIELDS), 141 (SEED_NESTED_FIELDS), 334-354 (reconcileContent), 719-739 (the migration loop).
  - Showtime:772-811 (buildPortrait), 1353-1411 (BUILDERS / startPlay / walkPlay), 2129 and 2161 (countInStart windows), 2629-2634 (onTap), 2901-2922 (stepSafety).
  - CameraRig:298-304 (shotOverdue).
  - Hud:1429-1437 (cinematicHides, also a countInStart reader).
  - MusicSync:255-260 (a song plays on to TimeLength).
  - StageFx:2325-2389 (buildVolt / RivalView) and 2574-2592 (refreshBoss).
  - Balance:169-176 (Set) and Main:229-247 (the BPM window check).
  - **Found in this run:** Hud:1436 also reads countInStart, and the stage safety, camera and HUD all treat a playing beat as tap time even for a booth-less player. Both are fixed below (ClientState.windowEnd and ClientState.tapDue).

## Core Concept
**Bring Back the Drop.** DJ VOLT's Forever Loop has frozen the city's dancers. Your DJ deck can still make a real DROP, and a DROP is the only thing that can free them. Story mode tells that tale venue by venue in a solo reserved server: scenes with pixel-portrait dialogue play between songs, and while you play, a LOOP bar shows how much of your pit is still frozen.

**Why this angle.** The game's loop already is a drop. The story gives a reason for it without changing it: every hit frees a little and every drop frees a wave. The pressure is server-proven from the same judgements, with no new remote. The Live Arena keeps today's loop and becomes "the Resistance": the shared Boss Set is VOLT trying to loop the arena.

## Originality Check
Searched 2026-10-27:
- "Forever Loop" roblox game;
- "MC Hoopla";
- robot DJ villain loop freeze rhythm;
- "Loop Tower(s)";
- "Bring Back the Drop";
- "Pip", "Knox" bouncer, "DJ Frost" / "DJ Plume", "DJ Volt";
- the Trolls World Tour plot, the Space Channel 5 plot, and FNF / Funky Friday story structure.

| Similar work | Its loop / plot | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Funky Friday (Roblox, FNF-style; 2.0B visits) | 4-lane arrow battles, no story campaign found | One button, per beat, co-op; story chapters free looped people instead of beating opponents | Never "week", "vs", "battle", "FNF" in copy or metadata | Solo reserved story servers on the same 8-booth stage; no battle pads |
| Friday Night Funkin' (story "Weeks" of 3 songs) | Week-by-week opponents with cutscenes | Chapters are venues. Your "opponents" are friends you free (LoopHold), and only VOLT is beaten | Chapter names are venues, never "Week n" | — |
| Space Channel 5 (Sega) | Aliens force hostages to dance; Ulala frees them by copying moves | The inverse premise: the villain stops people dancing; a drop frees them; no command copying | No "rescue", "report", alien words | — |
| Trolls World Tour (film) | Queen Barb's power chord turns trolls into rock zombies; Branch jumps in front to protect Poppy | The loop freezes; it never converts anyone to a genre. **Revised beat:** HOOPLA's capture (end of Ch.2) was "jumps in front of VOLT's beam", a near copy of Branch's beat. He is now looped while out-shouting the loop on the mic so the crowd can get away (C2-3 outline) | No "zombie", "power chord", "strings" | — |
| ROBOBEAT (rhythm shooter vs a robot showman) | Shoot to the beat | No weapons or shooting; VOLT glitches away into static | — | — |
| Monstercat DJ Simulator (Roblox) | Unlock songs, mix 3 tracks | No mixing or unlock store; story plus loop pressure | No "simulator", "mix" | — |

| Name | Closest found | Verdict |
|---|---|---|
| DJ VOLT | "Volt" board game (robot arena), generic Volt characters; no "DJ Volt" | Keep |
| MC HOOPLA | MC Ballyhoo (Mario Party 8 carnival host with a hat partner); Hoopla (SpongeBob background fish) | Keep (LOW). Ours is a street MC with no hat partner and no carnival. The name veto is in WAITING ON AIDEN |
| PIP | Generic name; no Roblox character found | Keep |
| KNOX | Fortnite Save the World's Guardian Knox (a constructor hero) | Keep: unrelated role |
| DJ FROST, DJ PLUME | Palworld's "Frostplume" is the two names joined | Keep (LOW): they never appear as one name |
| Forever Loop / Loop Towers | itch.io "Loop Tower" (an incremental tower defence), unrelated | Keep |
| Bring Back the Drop | No game or song by that title | Keep |

**Verdict: PASS.** The villain plan and every name stay apart from chart games and known characters once the C2-3 capture beat is revised (done above). Loop, metadata and place structure are unchanged from cycle 2.

Sources:
- [Trolls World Tour (Wikipedia)](https://en.wikipedia.org/wiki/Trolls_World_Tour)
- [Queen Barb (Trolls wiki)](https://trolls.fandom.com/wiki/Queen_Barb)
- [Space Channel 5 (fandom)](https://spacechannel5.fandom.com/wiki/Space_Channel_5)
- [Space Channel 5 (Giant Bomb)](https://www.giantbomb.com/games/3030-7466/)
- [Friday Night Funkin' (Wikipedia)](https://en.wikipedia.org/wiki/Friday_Night_Funkin%27)
- [MC Ballyhoo (MarioWiki)](https://mariowiki.com/MC_Ballyhoo)
- [Hoopla (SpongeBob wiki)](https://breezewiki.discard.no/spongebob/wiki/Hoopla)
- [Guardian Knox (Fortnite wiki)](https://fortnite-archive.fandom.com/wiki/Guardian_Knox)
- [Frostplume (Palworld)](https://palworld.gg/es/pal/frostplume)
- [ROBOBEAT (Xbox)](https://www.xbox.com/is-IS/games/store/robobeat/9MWZ22CMZP3N/0010)
- [Monstercat DJ Simulator (MoguraVR)](https://www.moguravr.com/?p=253084)
- [Loop Tower (itch.io)](https://jnttzck.itch.io/loop-tower/devlog/878181/end-of-jam-update)

## Content Label
**Minimal, with "occasional mild fear".** Aiden approved it; the questionnaire update is gate #30, already open.

What we will not put in:
- **Violence or harm:** no weapons, beams that hurt, falls or injury. Looped people freeze and nod calmly and are freed happy at once.
- **Defeat:** VOLT is defeated by a drop and glitches into static. He is never destroyed, hurt or killed.
- **Fear and horror:** no horror imagery and no scary faces.
  - The "loop" look is VOLT's cyan visor band across the eyes, the same shades he wears. It is never glowing eyes or blank stares.
  - Looped portraits keep a small calm mouth.
  - No darkness: the light floor stays in force.
- **VOLT is menacing, never cruel.** He issues orders and claims control ("Obey the beat"). He never insults or threatens harm.
- **Gambling look, romance, crude humour:** none.
- **Free-form text:** none. There is no TextBox anywhere. Every line is a Content.Copy key with no placeholder. The player is never named, and the story never shows a DisplayName.
- **Media feed with rewards:** none. The Tour Log is a menu of scenes you already saw. It has no autoplay chain, and watching gives no reward.
- **Music:** sung anthems arrive later and go through the lyric review (gates #30 and #31). Tonight the stand-ins are today's instrumentals.

PolicyService descriptors Aiden declares: none. There are no paid random items and no trading.

**Per-scene kid-safety notes** sit under each scene below. Photosensitivity: every story brightness change goes through `StageFx.flashSoon`, nothing changes faster than 3 Hz, and nothing flashes white or red.

## Kit Composition
Base: none (unchanged). The petsim kit does not fit a rhythm clicker; `kits/README.md` and `kit-hazards.md` were read and the hazards are unchanged.
- **One ProcessReceipt:** MonetizationService only.
- **No custom chat.**
- **No client grants.**
- **The store name never changes:** `HypeDropPlayer_v1` stays.
- **Unauthorized audio:** every new Sfx key is 0 (silent) until verified.

## Retention Design
- **First 60 s (bounce), new player:**
  - 0:00 the Cold Open P0 (20 s, any tap advances a line, SKIP after 0.8 s): frozen pits under VOLT's face on the wall.
  - Then the title: STORY · START or LIVE ARENA.
  - The Story Prologue's first line arrives at about 0:25. Lines advance on taps, so the first beat comes at about 0:45-0:60.
  - The arena path reaches the first beat at 0:03 after LIVE ARENA, as today.
  - Risk Areas covers the bounce cost.
- **Returning player:** the title at once (one tap), or a reconnect in the same server goes straight back to the arena booth.
- **Visible progress every 30 s (Story):**
  - the LOOP bar shrinks on every hit;
  - a drop frees a wave of fans on its downbeat;
  - each freed fan unfreezes on a beat and hops;
  - a scene every 1-2 songs.
- **D1 return reasons:**
  - The next chapter opens when you book its venue (the shared economy). CONTINUE resumes at your checkpoint.
  - Records freed (one anthem per chapter) and `leaderstats.Tour`.
  - The Season 2 hook: "Every loop... comes back... around."
- **Weekly live-ops slot:** Saturday 16:00 UTC, unchanged. A story beat can be a Scenes row plus Copy rows, with no new code.

## Core Loop
1. **Title** → `Mode_Choose`.
   - LIVE ARENA claims a booth: today's loop, unchanged.
   - STORY moves you to a solo server (Studio converts the running server).
2. **Chapter start** → `Story_Begin` (or automatic from the teleport hint).
   - The server holds a Scene: SetState "Scene" with SceneIndex, SceneSerial and SceneUntil.
   - The client plays it with dialogue. Taps advance lines; SKIP ends it.
   - `Story_SceneDone` (or the server timeout) releases it.
3. **A goal track** plays with the usual Gap and count-in.
   - Every judged hit frees `FreePerHit`, a drop frees `FreePerDrop`, and every missed tap beat lets the loop creep back (capped).
   - The goal decides the next step:
     - **drop:** the song ends at the bar after your first drop;
     - **free:** the pit reaches LoopHold 0, and the song ends at the next phrase;
     - **win:** beat the rival;
     - **song:** play the anthem through, with at least `FreeMinHits` hits.
   - A failed goal plays a retry scene and the same track again. A lost boss also re-loops the pit (LoopHold 1).
4. **Chapter clear** → cleared +1, the record is freed, the ChapterCard plays, and you return to the chapter menu.
   - The next chapter is open once you have booked its venue; meanwhile FREE PLAY loops the venue's setlist with the pit free.
5. **Server checks at every step:** the client only ever sends a mode index, a chapter index, or a scene index plus the live hold serial plus a skipped flag. Outcomes come from RhythmService judgements.

## Service Architecture
36 scripts (+4). The tree shows only what is new or changed; everything else is as built.
```
ServerScriptService
  Main (Script)                         CHANGED: ModeService.detect, init order, join/leave, Tour leaderstat, boot checks, DevHooks ops
  Services (Folder)
    ModeService (ModuleScript)          NEW: modes, the deferred booth claim, teleports, the Studio path
    StoryService (ModuleScript)         NEW: the only writer of story state; flows, LoopHold, scene acks, records
    SetService (ModuleScript)           CHANGED: story clock (Scene state, queue/hold/release/play/idle/cutAt), arena shuffle, NextTrackIndex/NextBossIn
    RhythmService (ModuleScript)        CHANGED: judge hook, beatRival, bossHitsOf
    StageService (ModuleScript)         CHANGED: assignBoothAt
    PlayerSchema (ModuleScript)         CHANGED: SCHEMA_VERSION 2, story, MIGRATIONS[1]
    PlayerData (ModuleScript)           CHANGED: field lists, seed fields, story clamps, schema check
    Analytics (ModuleScript)            CHANGED: Custom ChapterClear, StoryEntered
    ProgressionService, MonetizationService, RateLimiter: unchanged
ReplicatedStorage
  Shared.Config: Balance, Content, Assets CHANGED (rows below); Products unchanged
  Remotes (Folder, made at edit time): + Mode_Choose, Story_Begin, Story_SceneDone (10 RemoteEvents)
  Assets.Story (Folder) NEW, world-builder: DeckTarp, StreetSpeaker, GarageTV, LoopTower (Models)
StarterGui
  TitleGui (ScreenGui) NEW, built by luau-scripter from the UI Brief
  ShowGui.Dialogue (Frame) NEW
  DropGui.Hud.LoopBar (Frame) NEW
StarterPlayer.StarterPlayerScripts
  DropClient (LocalScript)              CHANGED: boot order, TitleGui context, Mode_Choose fallback
  Client: ClientState, Showtime, CameraRig, MusicSync, CrowdFx, StageFx, Hud, Notify CHANGED
          StoryClient (ModuleScript) NEW; StoryCast (ModuleScript) NEW
SoundService (client-local, MusicSync creates): StoryBed, DropMusicPrefetch (Sounds)
ServerStorage (Studio only): attribute DevServerMode = "Arena" | "Story"
Workspace.Map: unchanged (no new static part)
```

### Scripts Detail
**ModeService (ModuleScript) — ServerScriptService.Services.ModeService**
- **Purpose:** decide what this server is, and get each player to the arena booth, the solo story booth or a story server.
- **Key functions:**
  - `detect(): string`. Studio reads `ServerStorage:GetAttribute("DevServerMode")` ("Story" → Story, anything else → Arena). Live: `game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0` → Story, else Arena (a player-bought VIP server stays an arena). Writes RS `ServerMode`. Main calls it before `PlayerData.init`.
  - `mode(): string`, `isStory(): boolean`.
  - `init()`: binds `Mode_Choose`, connects `TeleportService.TeleportInitFailed`, and asserts `Content.Modes`.
  - `onJoin(player)` (Main.join, replacing assignBooth):
    - **Arena:** if `_chosen[userId] == Arena` (a reconnect or DevHooks Rejoin in this server), `claimArena` at once. Otherwise `AwaitingMode = true` and `task.delay(Story.ChooseTimeoutSeconds)`, which claims the arena booth if the player is still awaiting and not teleporting.
    - **Story:** the first player becomes the owner (RS `StoryOwnerUserId`), gets `StageService.assignBoothAt(player, Story.SoloBooth)`, and `AwaitingMode = false`. The chapter hint is read once with `pcall(player.GetJoinData)`: `TeleportData.chapter` if it is a whole number in 0..#Chapters; StoryService still validates it. A non-owner gets BoothIndex 0 plus the StageFull toast and a best-effort `goArena`.
  - `claimArena(player)`:
    - `StageService.assignBooth(player)`;
    - `StageService.placeAtDeck(player, player.Character)` when there is a character;
    - `StageService.applyProfile`, `ProgressionService.publish`, `RhythmService.publish`;
    - `AwaitingMode = false`, `_chosen[userId] = Arena`.
  - `goStory(player, chapterIndex)`. In Studio: `convertToStory`. Live:
    1. `PlayerData.saveNow(player)` must return true, or TeleportFailed;
    2. `TeleportOptions` with `ShouldReserveServer = true` and `SetTeleportData({ chapter = chapterIndex })`;
    3. `pcall(TeleportService.TeleportAsync, TeleportService, game.PlaceId, { player }, options)`, up to `Story.TeleportRetries` attempts, `Story.TeleportRetrySeconds` apart;
    4. on the last failure: Ui_Notify TeleportFailed and `_teleporting[player] = nil`.
  - `convertToStory(player, chapterIndex)`: Studio only, and only when `#Players:GetPlayers() == 1`, else TeleportFailed.
    1. RS `ServerMode` = Story, `StoryOwnerUserId` = player.UserId.
    2. `SetService.enterStory()`.
    3. If the player holds a booth other than SoloBooth: `StageService.clear(player)`. Then `assignBoothAt(player, Story.SoloBooth)`, place, apply and publish as in claimArena.
    4. `AwaitingMode = false`, then `StoryService.begin(player, chapterIndex)`.
  - `goArena(player)` (story server): `saveNow`, then `TeleportAsync(game.PlaceId, { player })` with the same retries (Studio: TeleportFailed).
  - `takeHint(player): number?` (consumed once by StoryService); `clear(player)`; `dev(op, player, first, second)`.
- **Sole writer of** RS `ServerMode` and `StoryOwnerUserId`, and the player attribute `AwaitingMode`.
- **Depends on:** Balance, Content, PlayerData, StageService, SetService, RateLimiter, StoryService (lazy require: StoryService requires ModeService), ProgressionService, RhythmService, Remotes.Ui_Notify.

**StoryService (ModuleScript) — ServerScriptService.Services.StoryService**
- **Purpose:** the story's only writer: the chapter flow, LoopHold, scene acks, records and the chapter open rule. One `Session` per story server (the owner).
- **Session:** `{ player, chapter (0 = free play), flowIndex, retrying, loopHold, holdSerial, holdScene, trackSerial, goal, hits, dropSeen, cut, won, freeCursor, openedSeen: {[number]: boolean} }`.
- **Key functions:**
  - `init()`:
    - binds `Story_Begin` and `Story_SceneDone`;
    - `RhythmService.setJudgeHook({ onHit = onHit, onMiss = onMiss, onDropStart = onDropStart })`;
    - `SetService.setStoryHooks({ onTrackEnd = onTrackEnd, onBeat = onBeat, onSceneTimeout = onSceneTimeout })`.
  - `onJoin(player)` (Main joinData, after RhythmService.onJoin): `publish(player)`. On a story server for the owner: `hint = ModeService.takeHint(player)`. If `hint ~= nil and (hint == 0 or isOpen(profile, hint))`, then `begin(player, hint)`; else `SetService.idle()`.
  - `isOpen(profile, i): boolean` = `Chapters[i].ready and profile.venue >= Chapters[i].venue and profile.story.cleared >= i - 1`.
  - `defaultChapter(profile): number` = active if > 0, else the lowest ready, open, uncleared chapter, else 0 (free play).
  - `begin(player, chapterIndex): boolean`:
    - Index 0 means `defaultChapter` when called from Mode_Choose, and free play when called from Story_Begin. Free play: the Setlists row whose venue equals profile.venue, LoopHold 0.
    - A chapter: if `profile.story.active == i and checkpoint > 0`, flowIndex = checkpoint; else 1.
    - Write `story.active = i, story.checkpoint = flowIndex`. LoopHold = `Story.ChapterStartHold`. Then `run()`.
  - `run()`: runs `flow[flowIndex]`.
    - scene → `holdScene(sceneIndex, extraSeconds)`;
    - track → `startGoalTrack(step)`: `SetService.play(rowIndex)`, resetting hits, dropSeen, cut and won;
    - none → `clearChapter()`.
  - `holdScene(i, extra)`: `serial = SetService.hold(i, Scenes[i].seconds + extra)`. `extra = Content.MomentById.VenueUnlock.longSeconds` when this track end landed a venue swap.
  - `finishScene(serial, skipped)`:
    - Only for the live hold. Marks `story.scenesSeen[id] = true`.
    - If retrying: `retrying = false`, then `SetService.queue(row of flow[flowIndex])` and `SetService.release(serial)`.
    - Else: flowIndex += 1, save the checkpoint, then:
      - if the next step is a track: queue it, then release (a Gap, then Playing);
      - if it is a scene: `SetService.release(serial)` (to idle), then `holdScene`;
      - if there is none: `SetService.release(serial)`, then `clearChapter()`.
  - `onTrackEnd(row, serial, swapped)` (SetService story hook, after endTrack):
    - **Free play:** if any ready chapter became open since the session began, `SetService.idle()`; else `SetService.play(next setlist track)`.
    - **Chapter:** success by goal:
      - drop = dropSeen;
      - free = loopHold == 0;
      - win = `RhythmService.beatRival(player, serial)`;
      - song = hits >= `Story.FreeMinHits`;
      - ring = won.
    - **Success:** flowIndex += 1, save the checkpoint, `run()`, passing `swapped` so a scene hold is lengthened.
    - **Failure:** for win or ring, loopHold = ChapterStartHold, then `retrying = true` and `holdScene(R_Boss)`; otherwise `retrying = true` and `holdScene(R_Free)`.
  - `onSceneTimeout(serial)` → `finishScene(serial, false)`.
  - `onHit(player, inDrop)`: owner, chapter active, a goal track playing.
    - `loopHold = max(0, loopHold - Story.FreePerHit)`, hits += 1.
    - If goal == free, loopHold == 0 and not cut: `SetService.cutAt(RhythmMath.nextPhrase(k, 1) + 0)`, where the cut lands on the next `Story.FreeCutPhraseBeats` line, at least 1 beat ahead (SetService clamps). cut = true.
  - `onMiss(player)`: `loopHold = max(loopHold, min(loopHold + Story.LoopCreepPerMiss, Story.LoopCreepMax))`.
  - `onDropStart(player)`:
    - `loopHold = max(0, loopHold - Story.FreePerDrop)`, dropSeen = true.
    - If goal == drop and not cut: `SetService.cutAt(RhythmMath.nextBar(dropEnd))`, where `dropEnd` = the owner's booth attribute `DropEndBeat`. cut = true.
    - Then the free-goal check as in onHit.
  - `onBeat(k, serial)` (ring goal only, the C4 finale):
    - if `RhythmService.bossHitsOf(player) >= row.clearHits` and not won: won = true, `cutAt(nextBar(k + 1))`;
    - elseif `serverNow >= BroadcastEnd` and not won: `cutAt(k + 1)` (the ring completed).
    - `BroadcastStart` and `BroadcastEnd` are written at the finale track's beat 0: `TrackStartTime` and `+ Story.BroadcastSeconds`.
  - `clearChapter()`:
    1. One update: `cleared = max(cleared, chapter)`, `records[setlist.anthemKey] = os.time()` if absent, `active = 0`, `checkpoint = 0`.
    2. `task.spawn(PlayerData.saveNow, player)`.
    3. Ui_Notify `ChapterCleared(chapter)`, plus `RecordFreed(setlistIndex)` when the record is new.
    4. Analytics Custom ChapterClear (value: playSeconds, venue: the chapter's venue).
    5. `SetService.idle()`.
  - `publish(player)`: StoryIntroSeen, StoryCleared, StoryActive, StoryCheckpoint, `Scene_<id>` = true for each seen scene, `Record_<key>` = os.time, `leaderstats.Tour` = cleared, LoopHold (rounded to `Story.LoopPublishStep`; 0 outside an active chapter).
  - `clear(player)`: the owner leaves → session nil.
  - `dev(...)`: see DevHooks.
- **Sole writer of** `profile.story`; the player attributes StoryIntroSeen, StoryCleared, StoryActive, StoryCheckpoint, LoopHold, `Scene_*`, `Record_*`; `leaderstats.Tour`; and RS `BroadcastStart` / `BroadcastEnd`.
- **Depends on:** Balance, Content, RhythmMath, PlayerData, SetService, RhythmService, StageService (booth lookup), ModeService (mode, takeHint), RateLimiter, Analytics, Remotes.

**StoryClient (ModuleScript) — StarterPlayer.StarterPlayerScripts.Client.StoryClient**
- **Purpose:** the title, the chapter menu and the Tour Log. It owns `PlayerGui.TitleGui` and toggles `DropGui.Enabled` while a menu shows.
- **Key functions:** `init(context)`, `start()`, `onRender(dt)`.
- **The cold open.** onRender checks once per session: DataState Ready, StoryIntroSeen 0, `ClientState.showtimeReady()`, not yet requested. It then calls `ClientState.requestScene(P0 index, 0, true)`. It requests from onRender because DropClient marks Showtime ready only after every start returns, so a request from start() would be dropped.
- **Title** (TitleState "Title"): ServerMode Arena, AwaitingMode true, Ready, and no ColdOpen on stage.
- **Menu** (TitleState "Menu"): ServerMode Story, you are the owner, SetState "Scene", SceneIndex 0, no story play on stage, and `os.clock() >= _menuHoldUntil`. The hold is `Moments.ChapterCard.longSeconds` after a ChapterCleared message.
- **Tour** (TitleState "Tour"): the Tour Log is open. TitleState is "Connecting" after STORY until a TeleportFailed message or a mode change.
- **Sends** (only through ClientState): `chooseMode`, `beginChapter`. Replays use `ClientState.requestScene(i, 0, false)`.
- **Hook:** TitleGui attribute `TitleState`.

**StoryCast (ModuleScript) — StarterPlayer.StarterPlayerScripts.Client.StoryCast**
- **Purpose:** the story's actors and props, client-local, in `Booth<own>.ClientFx`, named `Story_<castId>`. There are at most `Story.ActorMax` rig actors.
- **Key functions:**
  - `place(castId, markId, arg)`:
    - Clone `ReplicatedStorage.Assets[actor.folder][actor.asset]`; an asset of "" or a missing template means warnOnce and skip.
    - `ScaleTo(template scale × actor.scale)`; tint `pcall` on `Body.SurfaceAppearance.Color` (skip on error).
    - Pivot so the bounding-box bottom sits at the mark's y, at `CFrame.new(cx + x, y, z) * CFrame.Angles(0, rad(yaw + Story.RigYawOffset), 0)`. Props use yaw only: prop templates face +Z.
    - If the actor already stands elsewhere, lerp over `Story.ActorMoveSeconds` (a cut under Reduced Motion).
    - The arg:
      - an Anims key: `AnimSync.playLoop`;
      - "loop": `playLoop(Crowd_Groove)` + `AnimSync.freeze(binding, true)` + the LoopVisor + a rigid nod;
      - "free": unfreeze, visor off, `playLoop(Crowd_Dance)`, one hop of `Crowd.JumpStuds`;
      - "leave": remove.
  - `leave(castId)`.
  - `fx(op, targetId, arg)`: tvOn/tvOff (build or clear the 12×12 portrait of the `arg` cast id in `GarageTV.Screen.TvGui.Face`), loopPulse, towerPulse, towerFlicker, towerDown, free. Every brightness or Transparency change goes through `StageFx.flashSoon`.
  - `clear()`, `onRender(dt)`.
- **The rigid nod and the visor:** a vertical offset of `Story.LoopNodStuds` on each beat of `Story.LoopBpm` (os.clock based, so it is VOLT's tempo, not the song's; none under Reduced Motion). The visor is the BillboardGui `LoopVisor` (studs 1.1 × 0.25 at bounding-box top − 0.75 × scale, LightInfluence 0, one rounded Frame in LaserCyan, BackgroundTransparency 0.15).
- **Clears itself** when StoryActive changes or the menu idles (SceneIndex 0). **Depends on:** ClientState, AnimSync, StageFx, Content, Balance, Assets.

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Mode_Choose | RemoteEvent | C→S | `(modeIndex: number, chapterIndex: number)` | `RateLimiter.allow(player, "Mode_Choose")` (2 s); both whole numbers; `modeIndex` 1..#Content.Modes; `chapterIndex` 0..#Content.Chapters; `PlayerData.canWrite`; not teleporting. **Arena server:** mode 1 needs `AwaitingMode` true; mode 2 needs chapterIndex 0 or `StoryService.isOpen` (ready, venue, cleared); in Studio, `#Players == 1`. **Story server:** only mode 1 is accepted | Arena: `claimArena`. Story: Studio `convertToStory`, live `goStory` (saveNow, reserve, teleport with retries). From a story server, mode 1 → `goArena` |
| Story_Begin | RemoteEvent | C→S | `(chapterIndex: number)` | Rate limit 1 s; whole number 0..#Chapters; `ServerMode == "Story"`; player is `StoryOwnerUserId`; canWrite; at the menu (SetState "Scene", SceneIndex 0, no session flow running); 0 (free play) or `isOpen` | `StoryService.begin` |
| Story_SceneDone | RemoteEvent | C→S | `(sceneIndex: number, holdSerial: number, skipped: boolean)` | Rate limit 0.5 s; sceneIndex whole 1..#Scenes; holdSerial whole ≥ 0; skipped boolean; canWrite. **Intro branch (any server):** sceneIndex == the P0 index, holdSerial == 0, StoryIntroSeen == 0. **Hold branch (story server):** owner, SetState "Scene", RS SceneIndex == sceneIndex and SceneSerial == holdSerial (the live hold) | Intro: `story.introSeen = 1`. Hold: `finishScene(holdSerial, skipped)` |

The handler shape for the trickiest one (luau-notes SERVER AUTHORITY PATTERNS):
```lua
Remotes.Story_SceneDone.OnServerEvent:Connect(function(player: Player, sceneIndex: unknown, holdSerial: unknown, skipped: unknown)
	if not RateLimiter.allow(player, "Story_SceneDone") then return end
	if typeof(sceneIndex) ~= "number" or sceneIndex % 1 ~= 0 or sceneIndex < 1 or sceneIndex > #Content.Scenes then return end
	if typeof(holdSerial) ~= "number" or holdSerial % 1 ~= 0 or holdSerial < 0 then return end
	if typeof(skipped) ~= "boolean" or not PlayerData.canWrite(player) then return end
	if sceneIndex == INTRO_INDEX and holdSerial == 0 then
		markIntroSeen(player) -- no-op once StoryIntroSeen is 1
		return
	end
	local session = _session
	if session == nil or session.player ~= player then return end
	if ReplicatedStorage:GetAttribute(Attr.SetState) ~= Values.SetScene then return end
	if ReplicatedStorage:GetAttribute(Attr.SceneIndex) ~= sceneIndex or ReplicatedStorage:GetAttribute(Attr.SceneSerial) ~= holdSerial then return end
	finishScene(holdSerial, skipped)
end)
```
Handlers fail silently.

**Grep check.** No existing client fires these remotes. The only senders will be `ClientState.chooseMode`, `beginChapter` and `sceneDone`, plus the DropClient fallback for `Mode_Choose(1, 0)`. Foreman R1 is satisfied once the S6 senders exist; in S5, the DropClient fallback covers Mode_Choose. Story_Begin and Story_SceneDone have no client sender until S6, so an R1 finding during S5 is expected and judged "sender lands in S6" by the reviewer.

**Server → client pushes:**
- **Ui_Notify:** `ChapterCleared` (a = Chapters index), `RecordFreed` (a = Setlists index), `TeleportFailed` (no slots).
- **RS attributes (SetService):** `SetState` ("Gap" | "Playing" | "Scene"), `SceneIndex`, `SceneSerial`, `SceneUntil`, `NextTrackIndex`, `NextBossIn`.
- **RS attributes (ModeService and StoryService):** `ServerMode`, `StoryOwnerUserId` (ModeService); `BroadcastStart`, `BroadcastEnd` (StoryService).
- **Player attributes:** `AwaitingMode` (ModeService); the StoryService set listed above.

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Mode_Choose / Story_Begin / Story_SceneDone | number | 2 / 1 / 0.5 | RateLimiter | the plan's rates |
| Set.NoRepeatTracks | number | 4 | SetService | arena shuffle: no set row repeats within this many set tracks (recent list size min(N − 1, #setRows − 1)) |
| Set.OpenerMaxBpm | number | 110 | SetService | a fresh arena's first track (Warm-Up 100) |
| Story.SoloBooth | number | 4 | ModeService | the story booth (centre stage) |
| Story.ChooseTimeoutSeconds | number | 120 | ModeService | an idle title still gets an arena booth |
| Story.TeleportRetries / TeleportRetrySeconds | number | 3 / 2 | ModeService | teleport attempts |
| Story.SceneGraceSeconds / SceneHoldMaxSeconds | number | 5 / 90 | SetService, Main | hold = min(seconds + grace, max); Main asserts seconds ≤ max − grace |
| Story.ChapterStartHold | number | 1 | StoryService | the pit is fully looped at a chapter start and after a lost boss |
| Story.FreePerHit | number | 0.009 | StoryService | about 100 hits by an 80% player per 128-beat song |
| Story.FreePerDrop | number | 0.15 | StoryService | 2 drops a song: 0.3 |
| Story.LoopCreepPerMiss | number | 0.006 | StoryService | about 26 missed tap beats: −0.16 |
| Story.LoopCreepMax | number | 0.85 | StoryService | misses never raise LoopHold above this (the plan's "LoopFloor", renamed for what it does) |
| Story.FreeMinHits | number | 8 | StoryService | a "song" goal (anthem) needs real play |
| Story.FreeCutPhraseBeats | number | 16 | StoryService | a freed pit ends the song at the next phrase |
| Story.BroadcastSeconds | number | 36 | StoryService | the finale ring (stand-in; the boss1 audio is steady for only 44 s; retune with the real finale) |
| Story.LoopPublishStep | number | 0.001 | StoryService | LoopHold attribute rounding |
| Story.SceneMusicFadeSeconds / SceneBedVolume / ColdOpenMusicVolume | number | 1 / 0.35 / 0.25 | MusicSync | the song fades in a scene; the bed level; the arena music under P0 |
| Story.LineCharsPerSecond / TapAdvanceArmSeconds | number | 40 / 0.25 | Showtime | typing; a double tap never skips two lines |
| Story.ActorMax / ActorMoveSeconds / RigYawOffset | number | 3 / 0.8 / 180 | StoryCast | ≤ 3 rigs; mark-to-mark moves; FanRig templates face −Z at identity (verify, Risk Areas) |
| Story.LoopBpm / LoopNodStuds / FreedHopBeats / VisorMax | number | 100 / 0.12 / 1 / 24 | CrowdFx, StoryCast | VOLT's four-beat nod; a freed fan's hop; visors on near rigs only |
| Story.LoopBarSmoothSeconds | number | 0.25 | Hud | LOOP bar tween |
| Audio.Sfx.LoopPulse / TarpPull / FreedChime / DoorBurst / TowerDown / DialogueBlip / SceneSkip | number | 0 each | Showtime, StoryCast | silent until a verified licensed id |

Two of the plan's keys are not used: `FinaleMinHits` (the finale row's `clearHits` decides) and `ArenaCardSeconds` (it is `Moments.ChapterCard.longSeconds`).

**Tuning check, a 128-beat set song with pattern "1":**
- **80% player:** 92 × 0.009 + 2 × 0.15 − 23 × 0.006 ≈ 0.99, so the pit is free about 90% of the way through.
- **95% player with 3 drops:** free at about 60%.
- **50% player:** about 0.34 per song. Two retries; progress carries over.

### Content rows (Config.Content; append only, never reorder)
**Palette** (+3): `HairBrown = "#5A3A22"`, `SunsetOrange = "#FF9A3D"`, `LoopTint = "#9FEFFF"`.

**Values** (+):
- `SetScene = "Scene"`, `ModeArena = "Arena"`, `ModeStory = "Story"`;
- `FlowScene = "scene"`, `FlowTrack = "track"`;
- `GoalDrop = "drop"`, `GoalFree = "free"`, `GoalWin = "win"`, `GoalSong = "song"`, `GoalRing = "ring"`;
- `StepShot = "shot"`, `StepLine = "line"`, `StepActor = "actor"`, `StepDj = "dj"`, `StepCrowd = "crowd"`, `StepWall = "wall"`, `StepFx = "fx"`, `StepSfx = "sfx"`, `StepWait = "wait"`;
- `ActorLoop = "loop"`, `ActorFree = "free"`, `ActorLeave = "leave"`, `LineLooped = "looped"`, `ShotCut = "cut"`, `CrowdAll = "all"`;
- `ShotBooth = "booth"`, `ShotWorld = "world"`, `CastSpeaker = "speaker"`, `CastProp = "prop"`;
- `MoodUpNever = "never"`, added to Content's moodUps check; CrowdFx's slotUp returns false.

**Attributes** (+):
- **Player:** `StoryIntroSeen`, `StoryCleared`, `StoryActive`, `StoryCheckpoint`, `LoopHold`, `AwaitingMode`, `ScenePrefix = "Scene_"`, `RecordPrefix = "Record_"`.
- **RS:** `ServerMode`, `StoryOwnerUserId`, `SceneIndex`, `SceneSerial`, `SceneUntil`, `NextTrackIndex`, `NextBossIn`, `BroadcastStart`, `BroadcastEnd`.
- **ServerStorage, Studio:** `DevServerMode`.
- **leaderstats:** `LeaderTour = "Tour"`.
- **Test hooks:** ShowGui `StoryScene`, `StoryLine`, `LoopedFans`, `FreedFans`, `StoryCameraInPlay`; TitleGui `TitleState`.

**RemoteNames** (+3, in this order after Ui_Notify): `"Mode_Choose"`, `"Story_Begin"`, `"Story_SceneDone"`.

**Messages** (+3, appended):
- `{ id = "ChapterCleared", text = "{chapter} cleared! A record is free 🎉" }`;
- `{ id = "RecordFreed", text = "Record freed: {setlist} 🎵" }`;
- `{ id = "TeleportFailed", text = "The stage door stuck. Try again! 🎧" }`.

Notify `NAMED_LISTS` adds `chapter = Content.Chapters` and `setlist = Content.Setlists`; both rows have `displayName`.

**Types** (exact):
```lua
export type Mode = { id: string, label: string } -- id a Values.Mode*; label a Copy key
export type FlowStep = { kind: string, ref: string, goal: string } -- scene: ref Scenes id, goal ""; track: ref Tracks id, goal Values.Goal*
export type Chapter = {
	id: string, displayName: string, label: string, venue: number, setlist: string,
	boss: number, ready: boolean, flow: { FlowStep },
}
export type Setlist = {
	id: string, displayName: string, venue: number, tracks: { string }, anthem: string,
	anthemKey: string, standIn: boolean, boss: string,
}
export type CastActor = { asset: string, folder: string, scale: number, tint: string }
export type Cast = {
	id: string, displayName: string, kind: string, rival: number,
	pixels: { string }, loopedPixels: { string }, letters: { [string]: string },
	accent: string, actor: CastActor,
}
export type SceneStep = { at: number, kind: string, ref: string, speaker: string, arg: string }
export type Scene = {
	id: string, chapter: number, moment: string, seconds: number, bed: string, title: string,
	steps: { SceneStep },
}
export type StoryMark = { id: string, x: number, y: number, z: number, yaw: number }
-- Track gains: arena: boolean? (false = story only), standIn: string? (the row it borrows audio from)
-- Shot gains: frame: string (Values.ShotBooth | ShotWorld); the 5 existing rows get frame = "booth"
```

**Load asserts** (Content, like the existing cross-reference block):
- **Scene steps:**
  - steps are sorted by `at` and the last `at` ≤ seconds;
  - kind is a Step value;
  - line: the ref is a Copy key with `utf8.len ≤ 60` and no "{", and the speaker is a speaker Cast row;
  - actor: the speaker is a Cast row, and the ref is a StoryMarks id or "" (with arg "leave");
  - shot: the ref is a Shots id or "";
  - crowd: the ref is a CrowdMoods id or "";
  - dj: the ref is an Anims key;
  - wall: the ref is "" or a Cast id with rival > 0.
- **Ready chapters:** flow refs exist, goals are valid, and a win or ring goal points at a boss row.
- **Setlists:** tracks and anthem exist.
- **Cast:** pixels (or the rival's) are 12 rows of 12 known letters, as are loopedPixels when present, and every letter maps to a Palette key.
- **Moments:** each scene's moment is ColdOpen or StoryScene.

Sfx keys are checked by Main (Content requires nothing).

**Modes:**
```lua
{ { id = "Arena", label = "TitleArena" }, { id = "Story", label = "TitleStory" } }
```

**Moments** (+3, appended):
```lua
{ id = "ColdOpen", kind = "cutscene", priority = 110, longSeconds = 20, shortSeconds = 0, camera = true, skippable = true },
{ id = "StoryScene", kind = "cutscene", priority = 95, longSeconds = 0, shortSeconds = 0, camera = true, skippable = true },
{ id = "ChapterCard", kind = "flourish", priority = 70, longSeconds = 6, shortSeconds = 3, camera = false, skippable = false },
```
**CrowdMoods** (+2):
```lua
{ id = "Still", nearKey = "Crowd_Groove", upOn = "never", hop = false },
{ id = "Looped", nearKey = "Crowd_Groove", upOn = "never", hop = false },
```
CrowdFx special-cases `Looped` by id.

**Tracks** (+4, story only; stand-ins of boss1's audio, flagged):
- Each row: `kind "boss"`, difficulty "Normal", soundId 1842788821, bpm 145.13, audioOffset 0.026, lengthBeats 96, pattern "1101", musicDrops {64}, clearHits 54, rewardHits 150, fansReward 200, availableFrom 0, availableUntil 0, `arena = false`, `standIn = "boss1"`.
- `frostset`: displayName "Frozen Field", rival 2.
- `plumeset`: "Band in a Loop", rival 3.
- `voltset`: "VOLT Live", rival 1.
- `voltfinale`: "The Broadcast", rival 1.

**Rivals** (+2; pixel portraits only, `rigKey = ""`; clips = VOLT's five keys, unused without a rig):
```lua
{ id = "frost", displayName = "DJ FROST", tugHex = "#9FEFFF", rigKey = "",
  pixels = { "...FFFFFF...", ".FFFFFFFFFF.", "CFFFFFFFFFFC", "CFWWWWWWWWFC", "CFWKWWWWKWFC", "CFWWWWWWWWFC",
             ".FWWWWWWWWF.", ".FWKWWWWKWF.", ".FWWKKKKWWF.", ".FFFFFFFFFF.", "..MMMMMMMM..", ".MMMMMMMMMM." },
  letters = { F = "ChromeShade", C = "LaserCyan", W = "ChromeWhite", K = "NightInk", M = "AuraMagenta", ["."] = "" },
  clips = { intro = "Rival_Challenge", loop = "Rival_Groove", win = "Rival_Spin", lose = "Rival_Dance", bow = "Rival_Bow" } },
{ id = "plume", displayName = "DJ PLUME", tugHex = "#FF3DA8", rigKey = "",
  pixels = { ".....GG.....", "....GGGG....", "...UUUUUU...", "...UUUUUU...", "..UUUUUUUU..", "..GGGGGGGG..",
             "..SSSSSSSS..", "..SKSSSSKS..", "..SMSSSSMS..", "..SSMMMMSS..", "..GSSSSSSG..", ".CCCCCCCCCC." },
  letters = { G = "PerfectGold", U = "Ultraviolet", S = "SkinLight", K = "NightInk", M = "AuraMagenta", C = "LaserCyan", ["."] = "" },
  clips = { intro = "Rival_Challenge", loop = "Rival_Groove", win = "Rival_Spin", lose = "Rival_Dance", bow = "Rival_Bow" } },
```
**Cast** (+10). Empty `pixels` on a row with `rival > 0` means the portrait is that Rivals row's pixels.
```lua
{ id = "volt", displayName = "DJ VOLT", kind = "speaker", rival = 1, pixels = {}, loopedPixels = {}, letters = {}, accent = "LaserCyan",
  actor = { asset = "", folder = "", scale = 1, tint = "" } }, -- wall only tonight (a 3D actor may follow)
{ id = "hoopla", displayName = "MC HOOPLA", kind = "speaker", rival = 0, accent = "PerfectGold",
  pixels = { "..UUUUUUUU..", ".UUUUUUUUUU.", "UUUUUUUUUUUU", ".DDDDDDDDDD.", ".DDDDDDDDDD.", ".DKWDDDDKWD.",
             ".DDDDDDDDDD.", ".DDDDDDDDDD.", ".DWWWWWWWWD.", "..DWWWWWWD..", "...DDDDDD...", "..GGGGGGGG.." },
  loopedPixels = { "..UUUUUUUU..", ".UUUUUUUUUU.", "UUUUUUUUUUUU", ".DDDDDDDDDD.", ".DDDDDDDDDD.", ".DCCCCCCCCD.",
                   ".DDDDDDDDDD.", ".DDDDDDDDDD.", ".DDDDDDDDDD.", "...DDKKDD...", "...DDDDDD...", "..GGGGGGGG.." },
  letters = { U = "Ultraviolet", D = "SkinDeep", K = "NightInk", W = "ChromeWhite", G = "PerfectGold", C = "LaserCyan", ["."] = "" },
  actor = { asset = "", folder = "", scale = 1, tint = "" } }, -- portrait only until Aiden picks the Meshy look
{ id = "pip", displayName = "PIP", kind = "speaker", rival = 0, accent = "SunsetOrange",
  pixels = { "...HHHHHH...", "..HHHHHHHH..", ".HHHHHHHHHH.", ".HSSSSSSSSH.", ".SSSSSSSSSS.", ".SSKKSSKKSS.",
             ".SSKWSSKWSS.", ".SSSSSSSSSS.", ".SSMSSSSMSS.", "..SSMMMMSS..", "...SSSSSS...", "..OOOOOOOO.." },
  loopedPixels = { "...HHHHHH...", "..HHHHHHHH..", ".HHHHHHHHHH.", ".HSSSSSSSSH.", ".SSSSSSSSSS.", ".SCCCCCCCCS.",
                   ".SSSSSSSSSS.", ".SSSSSSSSSS.", ".SSSSSSSSSS.", "...SSKKSS...", "...SSSSSS...", "..OOOOOOOO.." },
  letters = { H = "HairBrown", S = "SkinLight", K = "NightInk", W = "ChromeWhite", M = "AuraMagenta", O = "SunsetOrange", C = "LaserCyan", ["."] = "" },
  actor = { asset = "FanRig_B", folder = "Crowd", scale = 0.85, tint = "SunsetOrange" } },
{ id = "knox", displayName = "KNOX", kind = "speaker", rival = 0, accent = "Ultraviolet",
  pixels = { "..KKKKKKKK..", ".KKKKKKKKKK.", ".KKKKKKKKKK.", ".DDDDDDDDDD.", ".DDDDDDDDDD.", ".DKKDDDDKKD.",
             ".DDDDDDDDDD.", "CDDDDDDDDDD.", ".DDDKKKKDDD.", ".DDDDDDDDDD.", "..DDDDDDDD..", "PPPPPPPPPPPP" },
  loopedPixels = { "..KKKKKKKK..", ".KKKKKKKKKK.", ".KKKKKKKKKK.", ".DDDDDDDDDD.", ".DDDDDDDDDD.", ".DCCCCCCCCD.",
                   ".DDDDDDDDDD.", "CDDDDDDDDDD.", ".DDDKKKKDDD.", ".DDDDDDDDDD.", "..DDDDDDDD..", "PPPPPPPPPPPP" },
  letters = { K = "NightInk", D = "SkinDeep", C = "LaserCyan", P = "DeckPurple", ["."] = "" },
  actor = { asset = "FanRig_D", folder = "Crowd", scale = 1.35, tint = "DeckPurple" } },
{ id = "frost", displayName = "DJ FROST", kind = "speaker", rival = 2, pixels = {}, accent = "ChromeShade",
  loopedPixels = { "...FFFFFF...", ".FFFFFFFFFF.", "CFFFFFFFFFFC", "CFWWWWWWWWFC", "CFCCCCCCCCFC", "CFWWWWWWWWFC",
                   ".FWWWWWWWWF.", ".FWWWWWWWWF.", ".FWWWKKWWWF.", ".FFFFFFFFFF.", "..MMMMMMMM..", ".MMMMMMMMMM." },
  letters = { F = "ChromeShade", C = "LaserCyan", W = "ChromeWhite", K = "NightInk", M = "AuraMagenta", ["."] = "" },
  actor = { asset = "", folder = "", scale = 1, tint = "" } },
{ id = "plume", displayName = "DJ PLUME", kind = "speaker", rival = 3, pixels = {}, accent = "AuraMagenta",
  loopedPixels = { ".....GG.....", "....GGGG....", "...UUUUUU...", "...UUUUUU...", "..UUUUUUUU..", "..GGGGGGGG..",
                   "..SSSSSSSS..", "..CCCCCCCC..", "..SSSSSSSS..", "..SSSKKSSS..", "..GSSSSSSG..", ".CCCCCCCCCC." },
  letters = { G = "PerfectGold", U = "Ultraviolet", S = "SkinLight", K = "NightInk", M = "AuraMagenta", C = "LaserCyan", ["."] = "" },
  actor = { asset = "", folder = "", scale = 1, tint = "" } },
{ id = "tarp", displayName = "", kind = "prop", rival = 0, pixels = {}, loopedPixels = {}, letters = {}, accent = "",
  actor = { asset = "DeckTarp", folder = "Story", scale = 1, tint = "" } },
{ id = "streetspeaker", displayName = "", kind = "prop", rival = 0, pixels = {}, loopedPixels = {}, letters = {}, accent = "",
  actor = { asset = "StreetSpeaker", folder = "Story", scale = 1, tint = "" } },
{ id = "garagetv", displayName = "", kind = "prop", rival = 0, pixels = {}, loopedPixels = {}, letters = {}, accent = "",
  actor = { asset = "GarageTV", folder = "Story", scale = 1, tint = "" } },
{ id = "looptower", displayName = "", kind = "prop", rival = 0, pixels = {}, loopedPixels = {}, letters = {}, accent = "",
  actor = { asset = "LoopTower", folder = "Story", scale = 1, tint = "" } },
```
The faces show warm smiles. The looped faces swap only the eyes for VOLT's cyan band and keep a small calm mouth: no scary faces.

**Setlists** (anthem slots point at stand-in rows, `standIn = true`; `anthemKey` is the real song's future Tracks id, and records use it so they survive the swap):

| id | displayName (the anthem) | venue | tracks | anthem (stand-in) | anthemKey | boss |
|---|---|---|---|---|---|---|
| prologue | Bring Back the Drop | 1 | warmup, groove | bounce | bringbackthedrop | "" |
| club | Everybody's On the List | 2 | neon, bounce | groove | everybodysonthelist | "" |
| festival | Wake Up the Field | 3 | neon, bounce | warmup | wakeupthefield | frostset |
| stadium | Louder Than the Loop | 4 | groove, bounce | bounce | louderthantheloop | plumeset |
| space | Break the Loop | 5 | neon, groove | groove | breaktheloop | voltfinale |

Main warns (never fails) at boot with the list of stand-in slots. **Swap when the song arrives:**
1. Add the Tracks row with `id = anthemKey`.
2. Point `anthem` at it.
3. Set `standIn = false`.

**Chapters** (flow written as `kind:ref:goal`):

| # | id | displayName | label (Copy) | venue | setlist | boss | ready | flow |
|---|---|---|---|---|---|---|---|---|
| 1 | prologue | The Garage | ChapterPrologue | 1 | prologue | 0 | true | scene:P1 · track:warmup:drop · scene:P2 · track:groove:free · scene:P3 · track:bounce:song |
| 2 | club | The Club | Chapter1 | 2 | club | 0 | true | scene:C1_1 · track:neon:drop · scene:C1_2 · track:bounce:free · scene:C1_3 · track:groove:song |
| 3 | festival | The Festival | Chapter2 | 3 | festival | 2 | false | scene:C2_1 · track:neon:drop · track:bounce:free · track:frostset:win · scene:C2_2 · track:warmup:song · scene:C2_3 |
| 4 | stadium | The Stadium | Chapter3 | 4 | stadium | 3 | false | scene:C3_1 · track:groove:drop · track:plumeset:win · scene:C3_2 · track:voltset:win · scene:C3_3 · track:bounce:song |
| 5 | space | The Space Stage | Chapter4 | 5 | space | 1 | false | scene:C4_1 · track:neon:free · track:voltfinale:ring · scene:C4_2 · track:groove:song |

Chapters 3-5 are `ready = false`: their flows are validated only when they become ready, and the menu shows COMING SOON. Retry scenes are shared: `R_Free` (drop, free and song goals) and `R_Boss` (win and ring goals).

**StoryMarks** (booth-relative; y = the feet; yaw 0 faces +Z, the booth camera). They were checked against reports/phase0/world-builder-2-booths.md and the rev 3.1 gear boxes.

| id | x | y | z | yaw | Checked against |
|---|---|---|---|---|---|
| PitFront | 0 | 0 | −15.5 | 180 | front pit row at z −14, cards x ±2 (0.7..3.3), clear by 1.5; stage front edge z −18 |
| DeckLeft | −5.6 | 4 | −27 | 0 | DeckBody x ±4, z −26..−23 (clear in z by 0.3); StackL x −11.25..−6.75, z −23.2..−19.3 (no z overlap); the camera ray at z −21 passes x −4.7, clear of StackL; haze (x −6.7..−5.3, z −20.25..−18.25) cleared by the ray (x −4.4, y 5.4) |
| DeckRight | 5.6 | 4 | −27 | 0 | mirror of DeckLeft; KNOX at scale 1.35 (≈3.5 wide) still clears the deck in z |
| TarpDeck | 0 | 4 | −24.5 | 0 | DJDeck pivot (cx, 4, −24.5) |
| StreetSpeaker | −10.5 | 4 | −37.5 | 0 | Garage backdrop front face z −39.5; ledpanels anchor (cx, 4, −36) is venue 2+ (absent in the Garage) |
| GarageTV | 8.5 | 9.5 | −38.8 | 0 | TV back face z −39.05, in front of the backdrop's −39.5 |
| TowerBack | 10 | 4 | −38.5 | 0 | Club backdrop x ±11.5, front −39.5; LED Wall gear at z −36: world-builder confirms ≥ 1 stud of clearance in the Showcase skin |

**Shots** (+10; `frame` added; starting values; world-builder tunes them by projection to these targets):
- the speaker's head within screen y 0.25..0.45 at 16:9 and 844×390;
- nothing important below y 0.70 (the dialogue);
- no part within 1 stud of the eye in the Showcase skin;
- report the final rows.

| id | frame | eye | look | fov | Frames |
|---|---|---|---|---|---|
| StoryWide | booth | {0, 13, 20} | {0, 7, −30} | 55 | the booth, both deck marks, the front pit row, the backdrop |
| PitHero | booth | {3, 8.5, −21} | {0, 2.5, −13} | 50 | PitFront from the stage edge (clear of confetti x 2.8..4.2, stacks x ≥ 6.75, plate z −22.75) |
| DeckClose | booth | {0, 10, −14} | {0, 6.5, −24.5} | 45 | your deck and tarp |
| SpeakerClose | booth | {−3, 11, −21} | {−10.5, 10, −37.5} | 45 | the street speaker |
| GarageTV | booth | {5, 10, −27} | {8.5, 9.5, −38.8} | 40 | the TV (no DeckRight actor in P2) |
| KnoxClose | booth | {2, 10, −15} | {5.6, 9.5, −27} | 40 | KNOX's face (scale 1.35, head ≈ y 10.5) |
| TowerClose | booth | {2, 12, −18} | {10, 10, −38.5} | 45 | the Loop Tower |
| StreetWide | world | {0, 26, 80} | {0, 14, −40} | 50 | all 8 booths, frozen pits, the LED wall |
| WallCentre | world | {0, 20, 2} | {0, 22, −47.5} | 46 | the wall's middle, where RivalPanel docks with no booth |
| PitSweep | world | {−22, 8, 6} | {−12, 2, −12} | 55 | Booth4's frozen pit from the front left |

Existing VoltWall (booth) is reused for VOLT in story scenes.

**Copy (+), UI strings** (each ≤ 60 characters; no {name}):
- **Title:** TitleLogo "HYPE DROP" · TitleStory "STORY" · TitleStoryStart "STORY · START" · TitleStoryContinue "STORY · CONTINUE · {chapter}" · TitleStorySub "Bring back the drop" · TitleArena "LIVE ARENA" · TitleArenaSub "Play with up to 8 DJs" · TitleTour "TOUR LOG" · TitleConnecting "Heading backstage..." · TitleTeleportFailed "The stage door stuck. Try again!"
- **Chapter labels:** ChapterPrologue "PROLOGUE" · Chapter1 "CHAPTER 1" · Chapter2 "CHAPTER 2" · Chapter3 "CHAPTER 3" · Chapter4 "CHAPTER 4"
- **Menu:** MenuTitle "THE TOUR" · MenuPlay "PLAY" · MenuReplay "REPLAY" · MenuFreePlay "FREE PLAY" · MenuArena "LIVE ARENA" · MenuCleared "CLEARED ✓" · MenuLocked "Book the {venue} · {have} / {need} 👥" · MenuSoon "COMING SOON" · MenuOpen "CHAPTER OPEN!"
- **Tour Log:** TourTitle "TOUR LOG" · TourWatch "WATCH" · TourWatchInStory "WATCH IN STORY MODE" · TourRecords "RECORDS FREED" · TourNoRecords "Free a venue to save its record" · TourUnseen "Not seen yet" · TourBack "BACK"
- **Dialogue:** DialogueTap "TAP" · DialogueSkip "SKIP"
- **HUD:** LoopLabel "LOOP" · LoopFreed "FREE!"
- **Cards:** CardCleared "CLEARED" · CardRecord "🎵 Record freed: {setlist}" · AnthemNow "NOW PLAYING · {setlist}"
- **Arena story touches:** ShowChapterOpen "STORY: {chapter} IS OPEN" · ShowVoltTaunt "DJ VOLT: Obey the beat."
- **Scene titles:** SceneTitleP0 "The Forever Loop" · SceneTitleP1 "The Old Deck" · SceneTitleP2 "First Free" · SceneTitleP3 "Garage Gig" · SceneTitleC1_1 "Velvet Rope" · SceneTitleC1_2 "Crack in the Loop" · SceneTitleC1_3 "Tower Down" · SceneTitleRFree "One More Song" · SceneTitleRBoss "Again!"

## Scenes (FULL steps: P0, P1, P2, P3, C1_1, C1_2, C1_3, R_Free, R_Boss)
Each table row is one `{ at, kind, ref, speaker, arg }` entry; an empty cell is "".

**Step semantics** (BUILDERS.StoryScene):
- **shot:** ref = Shots id (eases over `Motion.EaseCam`; arg "cut" cuts). ref "" = home (`releaseShot`).
- **line:** ref = Copy key, speaker = Cast id. arg "looped" uses `loopedPixels`.
- **actor:** speaker = Cast id, ref = StoryMarks id. arg = an Anims key, "loop", "free", "leave" or "" (props).
- **dj:** ref = Anims key, through `StageFx.djPlay`.
- **crowd:** ref = CrowdMoods id or "" (clear). arg "all" = every booth, else your booth.
- **wall:** ref = Cast id with rival (VOLT on the LED wall) or "" (hide). arg = a RivalClips slot.
- **fx:** ref = op, speaker = target Cast id, arg = extra (tvOn: whose face).
- **sfx:** ref = Audio.Sfx key.
- **wait:** marks the end.

### P0 · Cold Open
Moment ColdOpen · chapter 1 · seconds 20 · bed "" (the arena music ducked to Story.ColdOpenMusicVolume) · title SceneTitleP0. Plays booth-less, client-only, on the first join in any mode.

| at | kind | ref | speaker | arg |
|---|---|---|---|---|
| 0.0 | shot | StreetWide | | cut |
| 0.0 | crowd | Looped | | all |
| 0.0 | sfx | LoopPulse | | |
| 1.2 | wall | volt | | intro |
| 1.5 | shot | WallCentre | | |
| 2.5 | line | P0_Volt1 | volt | |
| 6.5 | line | P0_Volt2 | volt | |
| 10.5 | wall | volt | | loop |
| 11.0 | shot | PitSweep | | |
| 11.2 | wall | | | |
| 12.0 | line | P0_Hoopla1 | hoopla | |
| 16.0 | line | P0_Hoopla2 | hoopla | |
| 19.5 | crowd | | | all |
| 20.0 | wait | | | |

Lines: P0_Volt1 "Four beats. Forever. No more drops." · P0_Volt2 "Stay still. Stay looped. Obey the beat." · P0_Hoopla1 "Unless somebody out there still has one..." · P0_Hoopla2 "One real DROP. That's all it takes."

Kid safety: the frozen fans nod calmly behind cyan visors. VOLT gives orders but never threatens harm.

### P1 · The Old Deck
StoryScene · chapter 1 · seconds 36 · bed "" · title SceneTitleP1.

| at | kind | ref | speaker | arg |
|---|---|---|---|---|
| 0.0 | shot | StoryWide | | cut |
| 0.0 | crowd | Still | | |
| 0.0 | actor | PitFront | pip | Crowd_Dance |
| 0.0 | actor | TarpDeck | tarp | |
| 0.0 | actor | StreetSpeaker | streetspeaker | |
| 0.8 | line | P1_Pip1 | pip | |
| 4.8 | shot | SpeakerClose | | |
| 5.6 | fx | loopPulse | streetspeaker | |
| 5.6 | sfx | LoopPulse | | |
| 6.2 | line | P1_Volt1 | volt | |
| 10.2 | crowd | Looped | | |
| 10.2 | actor | PitFront | pip | loop |
| 10.2 | shot | PitHero | | |
| 11.0 | line | P1_Volt2 | volt | |
| 15.0 | line | P1_Pip2 | pip | looped |
| 19.0 | shot | DeckClose | | |
| 19.6 | fx | deckGlow | | |
| 20.0 | line | P1_Pip3 | pip | looped |
| 24.0 | actor | | tarp | leave |
| 24.0 | sfx | TarpPull | | |
| 24.4 | dj | DJ_Point | | |
| 25.0 | line | P1_Pip4 | pip | looped |
| 29.0 | shot | | | |
| 29.0 | crowd | | | |
| 29.4 | line | P1_Pip5 | pip | looped |
| 34.0 | wait | | | |

Lines: P1_Pip1 "This garage is the last place in town that still dances!" · P1_Volt1 "Attention, garage. You are now on the Forever Loop." · P1_Volt2 "Nod along. Four beats. No more dancing. Ever." · P1_Pip2 "Can't... stop... nodding..." · P1_Pip3 "Hey... your old deck... it's glowing..." · P1_Pip4 "One button still works. It says... DROP." · P1_Pip5 "Tap on the beat. Fill the HYPE. Then DROP it!"

Kid safety: PIP freezes mid-dance with a calm face. He is not hurt and asks for help rather than showing fear.

### P2 · First Free
StoryScene · chapter 1 · seconds 26 · title SceneTitleP2. It plays right after the cut at the first drop.

| at | kind | ref | speaker | arg |
|---|---|---|---|---|
| 0.0 | shot | PitHero | | cut |
| 0.0 | actor | PitFront | pip | loop |
| 0.3 | fx | free | pip | |
| 0.3 | actor | PitFront | pip | free |
| 0.3 | sfx | FreedChime | | |
| 1.0 | line | P2_Pip1 | pip | |
| 4.6 | sfx | DoorBurst | | |
| 4.8 | line | P2_Hoopla1 | hoopla | |
| 9.0 | line | P2_Hoopla2 | hoopla | |
| 13.0 | actor | GarageTV | garagetv | |
| 13.0 | shot | GarageTV | | |
| 13.6 | fx | tvOn | garagetv | volt |
| 14.0 | line | P2_Volt1 | volt | |
| 18.0 | line | P2_Volt2 | volt | |
| 22.0 | fx | tvOff | garagetv | |
| 22.0 | actor | | garagetv | leave |
| 22.0 | actor | DeckLeft | pip | Crowd_Groove |
| 22.0 | shot | | | |
| 22.6 | line | P2_Pip2 | pip | |
| 26.0 | wait | | | |

Lines: P2_Pip1 "I... I can MOVE! I can DANCE again!" · P2_Hoopla1 "Nobody's DROPPED in five years! Who did that?!" · P2_Hoopla2 "Name's MC HOOPLA. I broke out of the loop, too." · P2_Volt1 "An unauthorized drop. Find that DJ." · P2_Volt2 "Every drop will be looped. Every last one."

Kid safety: freed means happy at once. VOLT's hunt is a broadcast order and nobody is chased on screen.

### P3 · Garage Gig
StoryScene · chapter 1 · seconds 27 · title SceneTitleP3. The anthem follows.

| at | kind | ref | speaker | arg |
|---|---|---|---|---|
| 0.0 | shot | StoryWide | | cut |
| 0.0 | crowd | Celebrate | | |
| 0.0 | actor | DeckLeft | pip | Crowd_Dance |
| 0.5 | line | P3_Pip1 | pip | |
| 4.5 | line | P3_Hoopla1 | hoopla | |
| 8.5 | line | P3_Hoopla2 | hoopla | |
| 12.5 | line | P3_Hoopla3 | hoopla | |
| 16.5 | line | P3_Pip2 | pip | |
| 20.5 | line | P3_Pip3 | pip | |
| 24.5 | crowd | | | |
| 24.5 | shot | | | |
| 25.0 | fx | anthemCard | | |
| 27.0 | wait | | | |

Lines: P3_Pip1 "Everybody's FREE! Look at them go!" · P3_Hoopla1 "Five years I waited for a DJ like you." · P3_Hoopla2 "VOLT built his first Loop Tower at the Club." · P3_Hoopla3 "That's where the loop is strongest." · P3_Pip2 "Then that's where we go next!" · P3_Pip3 "But first, one song for the garage. Play it LOUD!"

### C1_1 · Velvet Rope
StoryScene · chapter 2 · seconds 35 · title SceneTitleC1_1.

| at | kind | ref | speaker | arg |
|---|---|---|---|---|
| 0.0 | shot | StoryWide | | cut |
| 0.0 | crowd | Looped | | |
| 0.0 | actor | DeckRight | knox | loop |
| 0.0 | actor | DeckLeft | pip | Crowd_Groove |
| 0.0 | actor | TowerBack | looptower | |
| 0.5 | line | C1_1_Hoopla1 | hoopla | |
| 4.5 | shot | KnoxClose | | |
| 5.0 | line | C1_1_Knox1 | knox | looped |
| 9.0 | line | C1_1_Pip1 | pip | |
| 13.0 | shot | TowerClose | | |
| 13.4 | fx | towerPulse | looptower | |
| 14.0 | line | C1_1_Hoopla2 | hoopla | |
| 18.0 | line | C1_1_Hoopla3 | hoopla | |
| 22.0 | wall | volt | | intro |
| 22.0 | shot | VoltWall | | |
| 23.0 | line | C1_1_Volt1 | volt | |
| 27.0 | line | C1_1_Volt2 | volt | |
| 31.0 | wall | | | |
| 31.0 | shot | | | |
| 31.0 | crowd | | | |
| 31.4 | line | C1_1_Knox2 | knox | looped |
| 35.0 | wait | | | |

Lines: C1_1_Hoopla1 "The Club. Best dance floor in the city. Once." · C1_1_Knox1 "Not on the Loop List. Nobody dances in here." · C1_1_Pip1 "KNOX? He used to let EVERYBODY in!" · C1_1_Hoopla2 "That tower keeps the whole club looped." · C1_1_Hoopla3 "Free the dance floor and it goes dark." · C1_1_Volt1 "The little garage DJ. How very loud of you." · C1_1_Volt2 "My Loop Warden will keep you quiet." · C1_1_Knox2 "Rope stays closed. Four beats. Forever."

Kid safety: KNOX never pushes or blocks anyone physically; he just stands still and deadpan. The tower glows steadily with no flashing.

### C1_2 · Crack in the Loop
StoryScene · chapter 2 · seconds 20 · title SceneTitleC1_2.

| at | kind | ref | speaker | arg |
|---|---|---|---|---|
| 0.0 | shot | StoryWide | | cut |
| 0.0 | actor | DeckRight | knox | loop |
| 0.4 | fx | towerFlicker | looptower | |
| 1.0 | line | C1_2_Pip1 | pip | |
| 5.0 | shot | KnoxClose | | |
| 5.4 | line | C1_2_Knox1 | knox | looped |
| 9.6 | wall | volt | | loop |
| 9.6 | shot | VoltWall | | |
| 10.4 | line | C1_2_Volt1 | volt | |
| 14.4 | line | C1_2_Volt2 | volt | |
| 18.4 | wall | | | |
| 18.4 | shot | | | |
| 20.0 | wait | | | |

Lines: C1_2_Pip1 "The front row's moving! It's WORKING!" · C1_2_Knox1 "My foot is... tapping. That's not on the list." · C1_2_Volt1 "You're making noise in MY club." · C1_2_Volt2 "Loop them tighter. Every last one."

The tower flicker is two governed dips 0.5 s apart (2 Hz, under 3 Hz).

### C1_3 · Tower Down
StoryScene · chapter 2 · seconds 36 · title SceneTitleC1_3. The anthem follows.

| at | kind | ref | speaker | arg |
|---|---|---|---|---|
| 0.0 | shot | TowerClose | | cut |
| 0.0 | crowd | Celebrate | | |
| 0.5 | fx | towerDown | looptower | |
| 0.5 | sfx | TowerDown | | |
| 2.4 | shot | KnoxClose | | |
| 2.6 | fx | free | knox | |
| 2.6 | actor | DeckRight | knox | free |
| 3.4 | line | C1_3_Knox1 | knox | |
| 7.4 | line | C1_3_Knox2 | knox | |
| 11.4 | line | C1_3_Pip1 | pip | |
| 15.4 | wall | volt | | lose |
| 15.4 | shot | VoltWall | | |
| 16.0 | line | C1_3_Volt1 | volt | |
| 20.0 | line | C1_3_Volt2 | volt | |
| 24.0 | wall | | | |
| 24.0 | shot | StoryWide | | |
| 24.4 | line | C1_3_Hoopla1 | hoopla | |
| 28.4 | line | C1_3_Knox3 | knox | |
| 32.4 | line | C1_3_Pip2 | pip | |
| 35.6 | crowd | | | |
| 35.6 | shot | | | |
| 35.6 | actor | | looptower | leave |
| 35.8 | fx | anthemCard | | |
| 36.0 | wait | | | |

Lines: C1_3_Knox1 "Five years I've been saying no." · C1_3_Knox2 "Can I say YES now? YES! Everybody's in!" · C1_3_Pip1 "KNOX is free! And he's DANCING!" · C1_3_Volt1 "One tower. I have three more." · C1_3_Volt2 "Fine. FROST will freeze you out." · C1_3_Hoopla1 "FROST? The Festival DJ? He's looped too?!" · C1_3_Knox3 "You're on MY list now, DJ. For life." · C1_3_Pip2 "Now give the Club its song back!"

Kid safety: "towerDown" is a 1.5 s governed fade to dark. Nothing breaks or falls.

### R_Free · One More Song (chapter 0, seconds 8, title SceneTitleRFree) and R_Boss · Again! (chapter 0, seconds 9, title SceneTitleRBoss)
| Scene | at | kind | ref | speaker | arg |
|---|---|---|---|---|---|
| R_Free | 0.0 | shot | StoryWide | | cut |
| R_Free | 0.4 | line | R_Free1 | pip | |
| R_Free | 4.4 | line | R_Free2 | pip | |
| R_Free | 8.0 | shot | | | |
| R_Free | 8.0 | wait | | | |
| R_Boss | 0.0 | shot | StoryWide | | cut |
| R_Boss | 0.0 | crowd | Looped | | |
| R_Boss | 0.4 | line | R_Boss1 | pip | |
| R_Boss | 4.4 | line | R_Boss2 | pip | |
| R_Boss | 8.6 | crowd | | | |
| R_Boss | 8.6 | shot | | | |
| R_Boss | 9.0 | wait | | | |

Lines: R_Free1 "So close! They're slipping out of the loop!" · R_Free2 "One more song, DJ. Hit every beat!" · R_Boss1 "Aw, he looped everyone again!" · R_Boss2 "Shake it off. We go AGAIN, louder!"

PIP speaks the retries because HOOPLA is absent from Ch.2's end.

### Outlines (C2-C4; rows written when each chapter becomes ready)
- **C2_1 Frozen Field** (booked, ~40 s): a festival field frozen under a tower; FROST, looped, on the wall: "Stay... still."; HOOPLA: FROST used to make this field jump.
- **C2_2 Thaw** (FROST beaten, ~30 s): freed FROST, warm and goofy, warns that VOLT is building the last tower on the Space Stage.
- **C2_3 Hold the Mic** (after the anthem, ~40 s; the beat revised for originality):
  - VOLT takes every speaker for a field-wide loop pulse.
  - HOOPLA grabs the mic and out-shouts the loop so the crowd can get away ("Keep DROPPING, DJ!").
  - The loop catches HOOPLA instead: he freezes calm, unhurt, mid-cheer. VOLT's light-rail lifts him off to the Space Stage as his "host".
  - PIP: "We'll get him back. I promise."
  - No beam weapon, no fall.
- **C3_1 March in Circles** (booked): PLUME marches a looped stadium in circles; KNOX: "That's not a parade. That's a loop."
- **C3_2 Band... HALT!** (PLUME beaten): PLUME freed. VOLT appears live on the wall: "You want your friend? Win."
- **C3_3 Countdown** (VOLT beaten; VoltEntrance plays in the boss Gap; the scene replaces BossVictory): VOLT short-circuits and retreats: "The broadcast goes out at midnight. Come watch." His wall taunts show the countdown from here on.
- **C4_1 The Broadcast** (booked, ~45 s): HOOPLA frozen at VOLT's console; the broadcast ring charging on the wall. Then the `voltfinale` ring goal:
  - BroadcastStart and BroadcastEnd fill the ring over `Story.BroadcastSeconds`;
  - the win comes at clearHits before the ring completes;
  - the final drop shatters the tower into light.
- **C4_2 Break the Loop** (~60 s): HOOPLA and the world freed; VOLT glitches into static: "Every loop... comes back... around." (the Season 2 hook). He is defeated, not befriended.

## Player Data
Store: `HypeDropPlayer_v1` (unchanged; Main asserts it).

Schema v2:
- every v1 field as it is;
- `story: { introSeen: number = 0, cleared: number = 0, active: number = 0, checkpoint: number = 0, scenesSeen: { [string]: boolean } = {}, records: { [string]: number } = {} }`.
- Field meanings: `introSeen` 0 or 1; `cleared` = chapters cleared in order (0..#Chapters); `active` = the chapter in progress, 0 = none; `checkpoint` = the flow index to resume at, 0 = none; `scenesSeen` = scene id → true; `records` = anthemKey → os.time() freed.

**PlayerSchema** (exact):
```lua
local SCHEMA_VERSION = 2

export type Story = {
	introSeen: number, -- 0 or 1: the Cold Open was seen (or skipped)
	cleared: number, -- chapters cleared in order, 0..#Content.Chapters
	active: number, -- the chapter in progress, 0 = none
	checkpoint: number, -- the flow index active resumes at, 0 = none
	scenesSeen: { [string]: boolean }, -- Content.Scenes id -> true
	records: { [string]: number }, -- a Setlists anthemKey -> os.time() it was freed
}
-- Profile gains: story: Story

-- DEFAULTS gains:
	story = {
		introSeen = 0,
		cleared = 0,
		active = 0,
		checkpoint = 0,
		scenesSeen = {},
		records = {},
	},

-- MIGRATIONS[v] turns a v profile into a v + 1 profile and returns it (PlayerData runs them in order
-- inside the load transform; a non-table return fails the load and writes nothing).
-- v1 -> v2 (story build, approved by Aiden 2026-10-27): adds the story table with its defaults and
-- keeps every v1 field exactly as stored (reconcile checks the types afterwards). A v1 player has
-- seen no story, so introSeen starts at 0 and the Cold Open plays once (skippable).
local MIGRATIONS: { [number]: (any) -> any } = {
	[1] = function(old: any): any
		if type(old) ~= "table" then
			return nil
		end
		if type(old.story) ~= "table" then
			old.story = {
				introSeen = 0,
				cleared = 0,
				active = 0,
				checkpoint = 0,
				scenesSeen = {},
				records = {},
			}
		end
		old.SCHEMA_VERSION = 2
		return old
	end,
}
```

**PlayerData changes:**
- **Line 123:** `SET_FIELDS = { glowsOwned = true, scenesSeen = true }`. reconcileTable checks set keys at every depth, so `story.scenesSeen` keeps only `string → true` entries, unknown ids included.
- **Line 127:** `WHOLE_MAP_FIELDS = { gear = true, records = true }`, giving whole, non-negative os.time values. These key names are unique in the profile.
- **Line 141:** `SEED_NESTED_FIELDS = { "stats", "settings", "streak", "boosts", "story" }`, so Studio seeds can set `story.introSeen` and the rest.
- **reconcileContent (334-354)** adds:
  - `story.introSeen` clamped 0..1;
  - `story.cleared` and `story.active` clamped 0..#Content.Chapters;
  - `story.checkpoint` clamped 0..#Content.Chapters[active].flow (0 when active is 0).
  - Each clamp adds a warning, so `update` refuses an out-of-range draft, exactly like venue.
- **checkSchemaAgainstContent:** errors if `DEFAULTS.story` lacks any of the six fields.
- **Migration:** existing saves (only Studio test stores; nothing shipped) load through MIGRATIONS[1]. A seeded raw v1 profile (DevHooks Rejoin with mode "raw") must load with every v1 field equal and `story` at its defaults (Walkthrough L4).
- **Unsure:** none. The shape was approved by Aiden. schema-guard has no baseline yet, so the reviewer and the seeded drill prove the migration.

## Monetization (design only)
| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| — | — | no change: the story sells nothing, and chapters grant no currency | — | none |

No pricing gate is raised.

## World Layout
**No new zone.** The story plays at `Workspace.Map.Booths.Booth4` of the existing map; a story server uses booth 4 only. Ground planes, lighting and streaming are unchanged. In a story server the other seven booths stay empty, and CrowdFx keeps their fans looped (VOLT's city), so the frozen world is visible around you.

**Props** (`ReplicatedStorage.Assets.Story`, world-builder, voxel on a 0.5-stud grid, SmoothPlastic in palette hex, Neon only for lights):
- Every part is Anchored, with CanCollide, CanQuery, CanTouch and CastShadow false, and a descriptive name.
- Every prop has PrimaryPart = Base at the pivot (the feet centre), and its front faces +Z.
- StoryCast clones each prop client-locally at its mark.

| Model | Parts (size, local position from the feet, colour) | Count |
|---|---|---|
| DeckTarp | TarpTop 9×0.4×3.6 at (0, 4.2, 0) #4A4066 · TarpFront 9×1.6×0.2 at (0, 3.4, 2.2) #4A4066, in front of DeckLights (z ≤ −22.5) and above the NamePlate (top y 6) · DropGlow Neon 1.2×0.2×0.8 at (2.5, 4.45, 0.6) #FFD34D, Transparency 0.4. PrimaryPart TarpTop; pivot = the deck base centre (cx, 4, −24.5) | 3 |
| StreetSpeaker | Base = Pole 0.6×10×0.6 at (0, 5, 0) #3A2860 · Box 2.4×2×1.6 at (0, 10.6, 0.4) #2A1C4A · Grille 1.8×1.4×0.2 at (0, 10.6, 1.25) #0B0716 · LoopRing Neon 2.6×2.2×0.1 at (0, 10.6, 1.4) #2EF2FF, Transparency 1 | 4 |
| GarageTV | Base = Body 4×2.6×0.5 at (0, 0, 0) #2A1C4A · Screen 3.6×2.2×0.1 at (0, 0, 0.3) #0B0716 with SurfaceGui `TvGui` (Face Front, PixelsPerStud 50, LightInfluence 0, Brightness 1.2) > Frame `Face` (Size 1,1, NightInk). The pivot is the body centre; the mark's y is the centre for this prop | 2 |
| LoopTower | Base 2×1×2 at (0, 0.5, 0) #2A1C4A · Mast 1×10×1 at (0, 6, 0) #4A4066 · Ring1 Neon 2.4×0.4×2.4 at (0, 5, 0) #2EF2FF · Ring2 Neon 2.4×0.4×2.4 at (0, 8.5, 0) #2EF2FF · Top Neon 1.4×1.4×1.4 at (0, 11.7, 0) #2EF2FF | 5 |

**Lighting:** no new Light instance. The tower and the speaker ring glow through Neon only; the governor owns their brightness.

**Life.** Ambient: the looped fans nod to VOLT's four beats (100 BPM) out of time with your song. Reactive: every hit frees a little, every drop frees a wave on its downbeat, and each freed fan hops once.

**Tags:** no new tag. Props and actors are client-local and found by name (`ClientFx.Story_<castId>`).

**SpawnLocation:** unchanged, `Workspace.Map.Arena.SpawnLocation` at (0, 0.5, 0) facing the LED wall. Players now wait there booth-less behind the title until they choose.

## UI Brief
Everything below is Scale-sized (844×390 reference) with UISizeConstraint caps.
- **Style:** the glass style (`Ui.GlassColor` #0B0716 at 0.22, UIStroke `Ui.GlassStroke` #8A5CFF 1.5 px, UICorner 12, text #F2EEFF). Fonts: Michroma for the logo and numbers, Sarpanch for labels.
- **Rules:** TextSize ≥ 14 with TextScaled false; every button has a UISizeConstraint MinSize of 44×44; no TextBox.
- **Reserved zones:** the top 58 px band and the bottom-right 180×180 zone (x ≥ 0.787 and y ≥ 0.538).
- **Split of work:** luau-scripter builds the trees and wires them; ui-designer polishes them in N6. No experience-designer build is needed.

**StarterGui.TitleGui** (ScreenGui, DisplayOrder 5, ResetOnSpawn false, ScreenInsets DeviceSafeInsets, Enabled false; StoryClient enables it):
- `Backdrop` (Frame 1×1, NightInk, transparency 0.35, Active true: it eats taps so none reach the TapZone).
- `Title` (Frame 1×1, transparent, Visible false):
  - `Logo` (TextLabel): anchor (0.5, 0.5), position (0.5, 0.24), size (0.6, 0.14), Michroma 40, ChromeWhite, UIStroke AuraMagenta 2.
  - `StoryButton` (TextButton): (0.5, 0.47), size (0.42, 0.16), max 460×72, PerfectGold stroke. Children: `Label` (TitleStoryStart or TitleStoryContinue, Sarpanch Bold 24) and `Sub` (TitleStorySub, Sarpanch 14).
  - `ArenaButton` (TextButton): (0.5, 0.66), size (0.42, 0.16). Children: `Label` (TitleArena) and `Sub` (TitleArenaSub).
  - `TourButton` (TextButton): (0.5, 0.82), size (0.22, 0.11), label TitleTour.
  - `Status` (TextLabel): (0.5, 0.93), size (0.6, 0.06), Visible false. Shows TitleConnecting or TitleTeleportFailed.
- `StoryMenu` (Frame, glass, Visible false): anchor (0.5, 0.5), position (0.43, 0.5), size (0.7, 0.62); x 0.08..0.78, clear of the reserved corner.
  - `Heading` (MenuTitle).
  - `Cards` (Frame with a horizontal UIListLayout, padding 0.01) > `CardTemplate` (Frame 0.18 × 0.78, Visible false). Card children: `ChapterLabel`, `NameLabel`, `StateLabel`, `PlayButton` (MenuPlay or MenuReplay; hidden when locked or COMING SOON). Clones are named `Card_<chapterId>`.
  - `Footer`: `FreePlayButton`, `TourButton`, `ArenaButton`.
- `TourLog` (Frame, glass, Visible false; same place and size as StoryMenu):
  - `Heading`, `BackButton`, `Tabs` (horizontal list) > `TabTemplate`.
  - `Pages` (vertical ScrollingFrame) > `PageTemplate`, with children `SceneTitle`, `WatchButton` (story menu only), `WatchNote` (TourWatchInStory, arena only), and `Panels` (UIGridLayout, up to 6) > `PanelTemplate` (`Portrait` 12×12 + `Line`).
  - `Records` with `RecordsTitle` and `RecordsList`.
  - Unseen scenes show only `SceneTitle` + TourUnseen.
  - The comic page is built from pixel portraits and Copy lines; no new images.

**StarterGui.ShowGui.Dialogue** (Frame, Visible false, Active false, ZIndex 8; y ≥ 0.70):
- **Frame:** anchor (0, 0), position (0.03, 0.70), size (0.74, 0.205), UISizeConstraint MaxSize 920×190, glass. UIStroke `Stroke` takes the speaker's accent.
- `Portrait` (Frame): anchor (0, 0.5), (0.012, 0.5), size (0.84, 0.84), SizeConstraint RelativeYY, UIAspectRatioConstraint 1, StagePurple, UICorner 8, UIStroke `Ring` 2 px in the accent. Child `Grid` (CanvasGroup 0.86, centred), built in code like buildPortrait (Showtime:772-811) and cached per cast id and looped flag.
- `NameTag` (Frame): (0.19, 0.08), size (0.36, 0.26), filled with the accent, UICorner 6. Child `NameLabel`: Sarpanch Bold 18 in NightInk, the Cast displayName.
- `LineLabel` (TextLabel): (0.19, 0.38), size (0.6, 0.56), Sarpanch 18, ChromeWhite, TextWrapped, left and top aligned, RichText false. Typing uses `MaxVisibleGraphemes` (−1 when done; the whole line at once under Reduced Motion).
- `TapHint` (TextLabel, DialogueTap): anchor (1, 1), (0.985, 0.92), size (0.12, 0.26), Sarpanch Bold 16, PerfectGold. It shows once the line is typed and pulses softly (not under Reduced Motion).
- `SkipButton` (TextButton, DialogueSkip): anchor (1, 0), (0.985, 0.08), size (0.13, 0.34), MinSize 44×44, StagePurple, UIStroke ChromeShade, Sarpanch Bold 16, Active true. It shows `Showtime.SkipArmSeconds` after the play starts. ButtonFeel wires it.
- **At 844×390:** the panel is 625×80 px, the portrait 67 px, and a 60-character line wraps to 2 lines. The letterbox's bottom bar (y 0.92) stays clear. The ticker queue waits while a story play holds the stage.

**DropGui.Hud.LoopBar** (Frame, Visible false):
- **Frame:** anchor (0.5, 0), (0.5, 0.251), size (0.237, 0.044), max 300×24. This is the CrowdMeter's slot, which is always hidden in a solo story server. The background is LaserCyan at transparency 0.6 (the looped remainder); glass stroke.
- `Fill` (Frame): PerfectGold, X size = 1 − LoopHold, tweened over `Story.LoopBarSmoothSeconds`.
- `LoopLabel`: Sarpanch Bold 14, LoopLabel text, or LoopFreed in gold at LoopHold 0.
- **Visible when:** ServerMode Story, StoryActive > 0, SetState not "Scene", and not a boss row (the TugBar carries bosses). It joins the cinematic fade list.

**ChapterCard:** Showtime's ShowCard, style "Venue". Title = the chapter label · displayName; subtitle CardCleared; detail CardRecord. Shown for 6 s at the menu while StoryClient holds the menu back.

## Signature Moments
1. **The First Free** (about 0:45-1:10 into the Prologue).
   - Your first drop's downbeat frees a wave of the pit (gold hop, visors off) and the song ends at the next bar.
   - P2 opens on PIP unfreezing in front of you: "I can MOVE!"
   - Built by: StoryService (cut), CrowdFx (wave), StoryCast and Showtime (PIP), MusicSync (fade).
2. **The Tower Goes Dark** (end of Ch.1).
   - The tower's Neon fades over 1.5 s (governed), KNOX unfreezes and says YES, and VOLT plays his lose clip on the wall.
   - Built by: StoryCast fx, StageFx storyRival.
3. **The Cold Open** (first join).
   - Every pit in the arena frozen and nodding to four beats, VOLT on the wall, then HOOPLA's voice: "One real DROP."
   - Built by: Showtime ColdOpen with world shots, CrowdFx Looped on every booth, MusicSync duck.

## Connection Point
- **From:** the arena title `TitleGui.Title.StoryButton`, which sends `Mode_Choose(2, 0)`.
- **To:**
  - **Live:** a reserved solo server of the same place (`TeleportOptions.ShouldReserveServer`, TeleportData `{chapter}`). There you spawn at `Booth4.DeckSpot` (cx −12, 4.5, −28), facing the booth camera.
  - **Studio:** the running server converts itself (ServerMode → Story, booth 4).
- **Back:** `StoryMenu.Footer.ArenaButton` → `Mode_Choose(1, 0)` → a public server.
- **Trigger:** the player's choice, or the 120 s default to the arena.

## Script Modifications
| Script | CURRENTLY | CHANGE | READS | EDGE CASES / INTERACTION |
|---|---|---|---|---|
| Main (S5) | init PlayerData→…→Monetization; join assigns a booth (1075-1081); 17 boot checks; DevHooks | `ModeService.detect()` before PlayerData.init; `SetService.init(ModeService.mode())`; then StoryService.init and ModeService.init after MonetizationService. Join: ensureLeaderstats (+ `Tour` IntValue) → `ModeService.onJoin` (replaces assignBooth) → joinData; joinData adds `StoryService.onJoin` after RhythmService.onJoin. Leave adds StoryService.clear and ModeService.clear before StageService.clear. New check `checkStory`: Cast grids 12×12, scene seconds ≤ HoldMax − Grace, every sfx ref in Audio.Sfx. Warnings: Assets.Story props, Cast rig templates, stand-in anthem list. DevHooks ops (below) | Content, Balance, Assets | Rejoin re-runs ModeService.onJoin: `_chosen` reclaims the arena booth at once, so the base walkthrough drills keep working |
| ModeService (S5, new) | — | Scripts Detail | — | teleport failure; second player in a story server; Studio with 2 players |
| StoryService (S5, new) | — | Scripts Detail | — | owner leaves mid-hold; a client that never acks (timeout); venue swap during a chapter (+VenueUnlock seconds to the hold); resume at a track checkpoint |
| SetService (S5) | arena rotation in order; Gap/Playing | **Arena:** opener ≤ `Set.OpenerMaxBpm`; recent list (`NoRepeatTracks`); boss cursor starts random; only `arena ~= false` rows; `_upcoming` picked at each startTrack → RS `NextTrackIndex`, `NextBossIn` (1 = the upcoming track is the boss; else `BossEveryTracks − setsSinceBoss + 2`; 0 = no boss rows). **Story:** `_mode`; init idles (SetState "Scene", SceneIndex 0, SceneUntil 0); `setStoryHooks`, `queue(row)`, `hold(scene, seconds): serial`, `release(serial)`, `play(row)`, `idle()`, `cutAt(beat)` (clamps to ≥ lastBeat + 2 and ≤ length; rewrites TrackLengthBeats), `enterStory()` (Studio). In story mode: endTrack calls `hooks.onTrackEnd(row, serial, swapped)` and, if nothing started, `idle()`; story gaps are GapSeconds or BossGapSeconds (no AfterBoss rule); the heartbeat fires `onSceneTimeout(serial)` once at SceneUntil and `onBeat(k, serial)` per beat; `lastClosingBeat()` returns −1 in a Scene, so a booking lands at once; `dev Track` is refused in story mode | Balance.Set, Balance.Story | a cut never lands in the past; the hook throws → warn + idle; arena gaps unchanged |
| RhythmService (S5) | scoring only | `setJudgeHook(hook)`: pcall'd `onHit(player, inDrop)` in applyHit, `onMiss(player)` in applyMiss and the unscored closing tap beat (beatFor step 1), `onDropStart(player)` where `drop.started = true`. `state.lastBoss = {serial, won}` set in trackEndFor for boss rows; `beatRival(player, serial): boolean`; `bossHitsOf(player): number` | — | a hook error never breaks scoring (pcall, warnOnce) |
| StageService (S5) | assignBooth by AssignOrder | `assignBoothAt(player, index)`: that booth if free (StageFull toast otherwise), same writes as assignBooth | Stage | already booth-holding player → no-op |
| PlayerSchema / PlayerData (S5) | v1 | Player Data section | Content.Chapters | — |
| Analytics (S5) | 6 custom events | + `ChapterClear`, `StoryEntered` | — | — |
| Content / Balance / Assets (S5) | rows | Config section; Assets + `StoryFolder = "Story"`, `StoryProps = { "DeckTarp", "StreetSpeaker", "GarageTV", "LoopTower" }`, `StoryActorName = "Story_%s"` | — | the old client loads the new rows (asserts pass) |
| DropClient (S5 fallback, S6 boot) | 15 modules | **S5:** after the starts, if `ServerMode == "Arena"` and no StoryClient started, `Remotes.Mode_Choose:FireServer(1, 0)` once (arena players get their booth with the old client). **S6:** BOOT_ORDER adds StoryCast after ShowFx and StoryClient after Showtime (StoryCast is optional, like ShowFx); context gains `titleGui` (an optional 2 s wait, like ShowGui) | Content.RemoteNames (waits for 10) | StoryClient fails → the fallback still fires |
| ClientState (S6) | hub | Remotes type +3; SECTION_ORDER + "Story"; SHARED/PLAYER maps for the new attributes and prefixes (Scene_, Record_). Getters: serverMode, isStory, sceneIndex, sceneSerial, sceneUntil, inScene, loopHold, awaitingMode, storyCleared, storyActive, sceneSeen(id), recordFreed(key), chapterOpen(i), defaultChapter(). `windowEnd()` (SceneUntil in a Scene, math.huge when idle; else countInStart − HudReturnSeconds); `tapDue()` (booth > 0, Playing, heard beat in [0, length)). Signals `Scene(sceneIndex, serial)` (fired from onRender when SetState/SceneIndex/SceneSerial change) and `SceneRequest(sceneIndex, serial, client)`. Senders `chooseMode`, `beginChapter`, `sceneDone` via claimSend cooldowns | Balance.Story | — |
| Showtime (S6) | moments director | MOMENT +StoryScene/ColdOpen/ChapterCard. A `Scene` handler: SceneIndex > 0 with a new serial → a story play (version long, or rm; waits while another stage holds, then starts). `SceneRequest` → client plays. `newStoryPlay(scene, index, serial, client)` (Play gains scene, sceneIndex, serial, client, lineAt, lineNo, typedAt); startPlay uses `BUILDERS[play.row.id]` for story plays; `BUILDERS.StoryScene` (= ColdOpen) maps steps (semantics above). Dialogue: show, type, TapHint, SkipButton → `endPlay(play, true)`. onTap for story plays: first tap finishes typing, the next (≥ TapAdvanceArmSeconds after the line showed) shifts `play.anchor` so the next line step runs now. skipOffered is false for story plays. takeStage writes ShowtimeState = row id and StoryScene = scene id. At the end: `ClientState.sceneDone(index, serial, skipped)` for server holds and the Cold Open (not replays); StoryCast.clear on the menu idle. Lines 2129 and 2161 → `ClientState.windowEnd()`. stepSafety: `ClientState.tapDue()` replaces the inline beat test. newPlay's cameraOk: the booth test is waived for ColdOpen. ChapterCard on ChapterCleared. Arena touches (optional tonight): the VenueUnlock card detail adds ShowChapterOpen when a chapter opened; one ShowVoltTaunt ticker line in boss Gaps | Content.Scenes/Cast/Shots/Copy, Balance.Story | StoryCast absent → actor and fx steps skip; ticker cards wait under a story stage |
| CameraRig (S6) | booth shots only | `shotPose` honours `frame == "world"` (absolute x); `shotAllowed` drops the booth test for world shots; shotOverdue → `if playing then return tapDue() end; return serverNow >= windowEnd()`; hook `StoryCameraInPlay` (+1 the first frame a Showtime shot is held while `tapDue()`) | Content.Shots | booth-less Cold Open keeps its shots |
| MusicSync (S6) | music on the clock | In a Scene with SceneIndex > 0: DropMusic fades to 0 over SceneMusicFadeSeconds, then stops; `StoryBed` loops `Tracks[bed]` at SceneBedVolume × the music step (none when bed is ""). ColdOpen on stage → factor ColdOpenMusicVolume. `DropMusicPrefetch` (Volume 0) preloads `NextTrackIndex`'s soundId | Balance.Story | a bed of "" = silence plus the crowd bed |
| CrowdFx (S6) | tiers and moods | Show mood `Looped` → every fan looped; any other show mood → all free. With no show mood, a story server's own booth uses LoopHold: freed = floor((1 − LoopHold) × visible + 0.5) in FanIndex order; other booths in a story server are all looped. A looped slot: near clip frozen (AnimSync.freeze), rigid nod (LoopNodStuds at LoopBpm), no up/hop/tilt/sway, LoopVisor on near rigs (≤ VisorMax), impostor Decal.Color3 = LoopTint; looped beats drop moods. Newly freed → visor off, unfreeze, one hop + hands up for FreedHopBeats. `upOn "never"` → no hands. Hooks LoopedFans/FreedFans on ShowGui | Balance.Story, ClientState.loopHold | Low quality: visors only on near rigs that exist; Reduced Motion: no nod or hop |
| StageFx (S6) | VOLT on boss rows | `storyRival(index?)`: shows RivalPanel (pixel grid or rig) outside boss rows; refreshBoss never hides it while set; rivalPlay works while shown. `deckGlow(booth)`: DeckLights to PerfectGold for 2 beats, governed | Content.Rivals | a boss row during a story wall step: the boss wins |
| Hud (S6) | HUD | LoopBar; cinematicHides → `if playing then return booth <= 0 or beatNow >= lengthBeats end; return serverNow < windowEnd()`; LoopBar in the fade list; hidden in boss rows | Balance.Story | booth-less ColdOpen hides the HUD |
| Notify (S6) | messages | NAMED_LISTS + chapter, setlist; ChapterCleared → Showtime when ready (toast otherwise); RecordFreed and TeleportFailed → toasts | — | — |
| StoryClient, StoryCast (S6, new) | — | Scripts Detail | — | — |

**DevHooks** (Studio only; Main routes; each returns a short string):
- `Mode(name, "Story" | "Arena", chapter?)` → ModeService.dev. "Story" runs convertToStory (requires 1 player; the chapter defaults to 0). "Arena" runs claimArena when awaiting. Story→Arena returns "restart play".
- `Scene(name, sceneId)` → StoryService.dev. Story mode only: cut any playing track at the next bar, then hold that scene as a one-off (ends at the menu). Returns "ok <id>".
- `LoopHold(name, value 0..1)`.
- `Chapter(name, index, begin?)`: sets `story.cleared = max(cleared, index − 1)`, active 0, checkpoint 0. With begin true it runs `begin` (returns "locked venue" if the venue is short; call `Venue` first).
- `BossTest(name)`: plays `frostset` as a one-step win goal with R_Boss retries, then returns to the menu.
- `StoryState(name)`: JSON `{chapter, flowIndex, goal, loopHold, hits, dropSeen, cut, holdSerial, retrying}`.

## Progression Arc
| Area | Venue | Escalation |
|---|---|---|
| Prologue | Garage (4 friends) | VOLT's broadcast; PIP looped in front of you; your first drop frees him; first villain contact (the TV) |
| Ch.1 | Club (60) | a Loop Tower and a looped friend-turned-warden (KNOX); free the floor, the tower goes dark; VOLT names a lieutenant |
| Ch.2 | Festival (2,000) | first story boss (FROST, freed by winning); the mentor is taken (cliffhanger) |
| Ch.3 | Stadium (40,000) | two bosses in a row (PLUME, then VOLT live, must win); the deadline starts |
| Ch.4 | Space Stage (everyone) | the finale ring: win before the broadcast completes; the world is freed; the Season 2 hook |

The arena alongside is the Resistance, with VOLT's shared Boss Set every 3 tracks (unchanged mechanics).

## Build Order
1. **Game Master:** file this document; record the decisions (schema v2, the C2-3 revision, the renamed LoopCreepMax, the removed FinaleMinHits and ArenaCardSeconds) in state.json and decisions.md. No Studio change.
2. **luau-scripter S5 (foundation; server, rows, remotes):**
   - **a. Edit-time:** create `ReplicatedStorage.Remotes.Mode_Choose`, `Story_Begin`, `Story_SceneDone` (RemoteEvents).
   - **b.** Content (every row in Config), Balance, Assets.
   - **c.** PlayerSchema v2 with MIGRATIONS[1]; PlayerData.
   - **d.** StageService.assignBoothAt; RhythmService hooks, beatRival, bossHitsOf; SetService story and arena changes.
   - **e.** ModeService, StoryService (new).
   - **f.** Analytics; Main (init order, join and leave, Tour, checkStory, DevHooks).
   - **g.** DropClient's Mode_Choose fallback only.
   - **Proof in a play session (server side, the old client):**
     - Arena: the player gets BoothIndex 4 within 2 s through the fallback; 4 arena tracks play with no repeat and `NextTrackIndex` matches each next start.
     - `Mode(name, "Story", 1)` → ServerMode Story, SceneIndex = P1, SceneUntil > now.
     - With `AutoGroove true` and no client acks, the Prologue completes through scene timeouts in ≤ 6 min with StoryCleared 1.
     - `Rejoin` with a raw v1 seed migrates (Walkthrough L4).
   - Then luau-reviewer (server scope; R1 for the two S6-only remotes judged), and mirror-gate (schema-guard sees SCHEMA_VERSION 2 + `[1]`).
3. **world-builder (parallel with S6):**
   - the 4 `Assets.Story` props per World Layout;
   - project and verify the StoryMarks clearances and the 10 story Shots against the Showcase skin, and report the final rows (the GM patches Content or hands them to S6);
   - confirm FanRig_B's facing for `Story.RigYawOffset`.
4. **luau-scripter S6 (client: title, dialogue, scenes, cast, crowd, LOOP bar):**
   - **a.** Build `StarterGui.TitleGui`, `ShowGui.Dialogue` and `DropGui.Hud.LoopBar` exactly per the UI Brief.
   - **b.** ClientState.
   - **c.** StoryCast (new), CameraRig, MusicSync, CrowdFx, StageFx, Hud.
   - **d.** Showtime (story plays, BUILDERS.StoryScene, Dialogue, ColdOpen, ChapterCard, seams).
   - **e.** StoryClient (new), Notify, DropClient boot order.
   - **Proof:** the Story walkthrough S1-S9 and arena regression A1-A4 below.
   - Then luau-reviewer (client core and show), mirror-gate.
5. **N6:** ui-designer (story UI plus the deferred cycle 2 ShowGui pass; glyph captures for ✓ 🎵 🎉 🎧 · and the Dialogue fonts), roblox-playtester (Tests 1-8; Test 7 with 3 actors), computer-player (the walkthrough below). Then commit and push.
6. **N7, if time remains:** Chapter 1 (C1 rows are already in S5; it needs the LoopTower prop and a C1 run of the walkthrough).

## Part Budget
| Zone or agent | Parts | Notes |
|---|---|---|
| Workspace.Map static | 340 (actual) | unchanged |
| Showcase worst before this cycle | 588 server / 692 client | reports/c2 FD8 |
| Story props (client-local) | ≤ 14 | DeckTarp 3, StreetSpeaker 4, GarageTV 2, LoopTower 5 (only the scene's props exist at once) |
| Story actors (client-local) | ≤ 4 | PIP and KNOX FanRig clones (Root + Body each); max 3 rigs |
| Total worst | 710 of 900 | reserve 190; hard limit 3,000 |

Animated rigs: +2 (story actors) against the Low Animator cap of 8, so Test 7 runs with 3 actors.

## PLAY-TEST WALKTHROUGH
**Goal:** a fresh player sees the Cold Open, enters Story from the title, plays the whole Prologue (loop pressure, the first free, the garage gig, the anthem) and clears it. Then, in a second session, LIVE ARENA still plays every cycle 2 moment.

**Proof (Story):** `Players.<name>` attributes `StoryCleared` = 1 and `Record_bringbackthedrop` > 0, and `leaderstats.Tour.Value` = 1, read with execute_luau (Server) within 10 s of the anthem's last beat.
**Proof (Arena):** the c2 walkthrough proof (VenueIndex 2, BossClears ≥ 1, Booth4 BossWins ≥ 1, Backdrop "club", ShowtimePlayed ≥ 7) after LIVE ARENA.

**Controls:**
- Space taps (Space or ButtonA advance dialogue lines).
- Click paths:
  - `PlayerGui.ShowGui.Dialogue.SkipButton`;
  - `PlayerGui.TitleGui.Title.StoryButton` / `ArenaButton` / `TourButton`;
  - `PlayerGui.TitleGui.StoryMenu.Cards.Card_prologue.PlayButton`, `StoryMenu.Footer.FreePlayButton`.
- DevHooks on the Server: `return game.ServerStorage.DevHooks:Invoke("<Op>", "<name>", ...)`.

**Hazards per zone:** Workspace.Map.Arena, Booths, Wings: none (no damage; the DJ is anchored). Story props are client-local and untouchable.

**Setup:** Studio, DevDataMode Memory (fresh profile each session), `ServerStorage.DevServerMode` unset (Arena). Start play. Use `Window(name, "slot")` once the booth exists.

**Steps (Story):**
1. **Cold Open.** Within 10 s of `DataState` "Ready", ShowGui `ShowtimeState` = "ColdOpen", `StoryScene` = "P0", `ShowtimeLast` = "P0:long". Player `BoothIndex` = 0, `AwaitingMode` = true.
2. **Dialogue taps.** Press Space twice: `StoryLine` advances "P0:1" → "P0:2" (or "P0:3"). Click `Dialogue.SkipButton`. Within 2 s: `ShowtimeLast` = "P0:long:skipped", player `StoryIntroSeen` = 1, TitleGui `TitleState` = "Title".
3. **Enter Story.** Click `TitleGui.Title.StoryButton`. Within 3 s:
   - RS `ServerMode` = "Story", `StoryOwnerUserId` = your UserId;
   - `BoothIndex` = 4, `AwaitingMode` = false, `StoryActive` = 1, `LoopHold` = 1;
   - RS `SetState` = "Scene", `SceneIndex` = the index of P1, `SceneUntil` > GetServerTimeNow;
   - ShowGui `StoryScene` = "P1";
   - Client: `Booth4.ClientFx.Story_pip` and `Story_tarp` exist.
4. **Scene release.** Press Space three times: `StoryLine` advances each time. Let P1 finish. Within `Set.GapSeconds` + 1 s of `ShowtimeState` → "Idle": `SetState` = "Gap", then "Playing", with `TrackIndex` = warmup's index.
5. **Loop pressure.** Server `AutoGroove(name, true)`. Within 8 beats `LoopHold` < 1. Then `AutoGroove(name, false)` for 16 beats: `LoopHold` rises but stays ≤ max(its value before, 0.85). Then `AutoGroove(name, true)`.
6. **The first free.** At the first drop's downbeat (`Drops` = 1), `LoopHold` falls by ≥ 0.15 in that beat. RS `TrackLengthBeats` changes to a bar line ≥ Booth4 `DropEndBeat`. After it: `SetState` "Scene", `SceneIndex` = P2, ShowGui `ShowtimeLast` = "P2:long", `Story_pip` exists, and its `LoopVisor` is gone after 0.3 s.
7. **Free the pit.** After P2, "groove" plays (AutoGroove on). `LoopHold` reaches 0; within 16 beats the track is cut (TrackLengthBeats drops to a multiple of 16), then `SceneIndex` = P3, ShowGui `FreedFans` = the visible pit fans (4 in the Garage), `LoopedFans` = 0.
8. **Anthem and clear.** After P3, "bounce" plays (AutoGroove on) to its end. Within 10 s: **Proof (Story)**; also `StoryActive` = 0, `SetState` "Scene" with `SceneIndex` 0, `ShowtimeLast` = "ChapterCard:long", and after 6 s TitleGui `TitleState` = "Menu" with `Card_club` showing MenuLocked.
9. **Free play and the Tour Log.** Click `Footer.FreePlayButton`: `SetState` → "Playing", `LoopHold` = 0, LoopBar hidden. Open the Tour Log from the menu after the track (or `TourButton`): `Page_P1` shows 6 panels and WATCH. Click WATCH: `StoryScene` = "P1" with no `SceneSerial` change (a client-only replay).

**Checks (loop retries and the schema):**
- **L1:** `Rejoin(name)` then `Mode(name, "Story", 1)`, with `AutoGroove false` through "groove". At its end `SceneIndex` = R_Free, then "groove" plays again with LoopHold carried (≤ 0.85).
- **L2:** `BossTest(name)` with AutoGroove false. After frostset: `LoopHold` = 1, then `SceneIndex` = R_Boss, then frostset again. AutoGroove true wins and the session returns to the menu.
- **L3:** `LoopHold(name, 0.5)` → ShowGui `FreedFans` = floor(0.5 × visible + 0.5) within one bar.
- **L4:** `Rejoin(name, '{"SCHEMA_VERSION":1,"cheers":1234,"fans":2600,"venue":2,"gear":{"lightbars":3},"tutorialStep":3}', "raw")` → after Ready, `Cheers` 1234, `Fans` 2600, `VenueIndex` 2, `Gear_lightbars` 3, `StoryIntroSeen` 0, and `PeekStore` shows SCHEMA_VERSION 2 with `story` at its defaults.
- **C1 (N7):** `Venue(name, 2)`, `Chapter(name, 2, true)` → `SceneIndex` = C1_1, `Story_knox` and `Story_looptower` exist, and the chapter clears like steps 6-8 with `Record_everybodysonthelist`.

**Steps (Arena regression, a new play session):**
- **A1.** Skip P0 (SkipButton), click `TitleGui.Title.ArenaButton`. Within 2 s: `BoothIndex` 4, `AwaitingMode` false, RS `ServerMode` "Arena", TitleGui `TitleState` "Hidden", DropGui enabled.
- **A2.** Run the cycle 2 walkthrough W1-W10 (reports/c2/roblox-architect-showtime.md steps 1-10 after base steps 1-3): every expectation as written there.
- **A3.** Over 10 min of arena play: ShowGui `StoryCameraInPlay` stays 0; no Gap lasts longer than 10.5 s (TrackStartTime minus the Gap's start); RS `NextTrackIndex` equals the next `TrackIndex` at each start; no set row repeats within any 4 consecutive set tracks.
- **A4.** `Rejoin(name)`: the booth comes back at once (no title).

**Abort if:**
- a Scene hold passes `SceneUntil` + 2 s without a release;
- `SetState` stays "Scene" with SceneIndex 0 while StoryActive > 0;
- `ShowtimeState` is not "Idle" at heard beat 0 of any track for a booth-holding player;
- `TapsScored` stops rising while taps are sent in a track;
- any error from StoryService, ModeService, SetService or Showtime;
- an arena player has no booth 5 s after ArenaButton.

## Risk Areas
- **New-player bounce (HIGH).** About 45-60 s pass before the first beat on the Story path. Mitigations:
  - P0 is skippable from 0.8 s and lines advance on taps;
  - the arena path is one tap;
  - the 120 s default lands in the arena.
  - Measure the bounce and D1 (Analytics StoryEntered vs Spawn) and shorten P1 first if needed.
- **Teleports untested in Studio (HIGH).** The live transport, the reserved-server detection and the save handover are proven only by gate #32. The Studio conversion runs the same StoryService, so everything after the move is tested tonight.
- **Save lock between servers (MEDIUM).** `saveNow` must succeed before a teleport. The story server's load waits `Data.LockWaitSeconds` (12 s) for the arena's release; a slow release is visible as a longer "Loading".
- **Script size (MEDIUM).** Showtime (99 KB) gains about 500 lines and CrowdFx about 150. Keep the mirror's byte-range reads (#17). The reviewer reads the full story paths.
- **R1 between S5 and S6 (LOW).** Story_Begin and Story_SceneDone have no sender until S6. The reviewer judges it with the S6 plan; S6 must land before staging.
- **Rig facing and tint (LOW).** `RigYawOffset` 180 assumes FanRig faces −Z (world-builder confirms). `SurfaceAppearance.Color` is pcall'd; on failure PIP keeps FanRig_B's colours.
- **Stand-in music (LOW).** The same 5 songs repeat across chapters, and boss stand-ins reuse boss1 (stable only 44 s). Every slot is flagged and Main lists them at boot.
- **Photosensitivity (MEDIUM).** Loop pulse, tower flicker and towerDown all go through flashSoon, at no more than 3 Hz. The reviewer checks every new brightness write.
- **Tone (MEDIUM).** Mild peril depends on the per-scene notes. The reviewer and Aiden (gate #30) read all lines. The visor look, not glowing eyes, is mandatory.
- **Headline drop in solo story (LOW).** It still arms with one player (target 180 hits). Kept as a bonus.

## Mobile Checklist
- [x] every action has a touch path (title and menu buttons, dialogue tap anywhere, SKIP 44 px)
- [x] UI Scale-based with 44 px targets; dialogue y ≥ 0.70; nothing in the top 58 px band or the bottom-right 180×180 zone
- [x] parts under budget (710 of 900 worst)

## WAITING ON AIDEN
Already open, not repeated here:
- #30, the questionnaire amendment for mild cartoon peril and sung anthems;
- #31, YuE2 rights;
- #32, play STORY once in the Roblox app after a Private publish;
- #4, Max Players 8;
- #25-#27, the Meshy cap raises.

The new entries:
- { "gate": "studio_ui", "ask": "After the story build is verified overnight, save the music game place (File > Save to Roblox): the 4 new scripts, TitleGui, the Dialogue, the LOOP bar, the 3 new remotes and the story props exist only in the open session until then. Saving is not publishing; the experience stays Private.", "since": "2026-10-27" }
- { "gate": "genre", "ask": "Optional veto (silence means go): the story names MC HOOPLA, PIP, KNOX, DJ FROST, DJ PLUME, the Forever Loop and Loop Towers passed a name search (MC HOOPLA is near Mario Party's MC Ballyhoo; FROST and PLUME together spell Palworld's Frostplume). Also one story change: at the end of Chapter 2, HOOPLA is now looped while out-shouting the loop on the mic to let the crowd escape, instead of jumping in front of a beam (too close to Trolls World Tour).", "since": "2026-10-27" }

ARCHITECTURE COMPLETE
