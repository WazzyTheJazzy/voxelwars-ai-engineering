=== REVIEW REPORT ===
Cycle: 2 (HYPE DROP: sound, polish and "Showtime" moments), review round 1: server + config scope
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c2/luau-reviewer-1-server-config.md (I did not write this file because this run writes nothing. The Game Master files this text.)
Architecture: T-Interactive/games/drop/reports/c2/roblox-architect-showtime.md (FD2, FD7, Data Flow and Config), over reports/09 rev 3.1, reports/06 rev 3 and architecture.md rev 2. Built names come from reports/c2/experience-designer-build.md.
Task: review of luau-scripter S2 Phase 1 and Phase 2a (SetService, StageService, ProgressionService, Main, Balance, Content, Assets), plus the Balance and Content parts of fix round 3
Scope: MEDIUM — 7 scripts read in full (5,937 lines), 14 integration points checked. Out of scope: client modules (fix round 3's ClientState, Hud and Panels changes go to the client round with S3; I read client code only where this round's contracts land), S1's DJ KeyframeSequences, and runtime behaviour (S2 Phase 2b).
Completeness: every in-scope script read to its last line, and the counts match (SetService 575, StageService 755, ProgressionService 768, Main 1296, Balance 733, Content 1543, Assets 274 lines, each including the final empty line). The Studio FNV-1a hashes equal the scripter's reported ones (7b98ac80, a9876f62, 530bea9a, ea1af9c4, f110479d, 7cbb0464, a558c91c). Per-line hash diffs against the committed repo mirror show every changed line inside the areas the reports describe. Nothing else changed in Balance, Content, SetService, StageService, ProgressionService or Main.
Play session: none (get_studio_state showed Edit, and every Studio call was a read)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- I checked the areas the gates cannot see by hand and found nothing wrong beyond issues #1-#6:
  - Content-lint C3 reads only rbxassetid literals. So I checked the 54 numeric Audio.Sfx ids and the 5 Content.Tracks soundIds against content/assets.json. All are in "verified", each with a Pro Sound Effects or APM detail row, and no id repeats.
  - No Epic Score "Horror Tools" id remains: script_grep "9043" finds 0 hits in Studio, and none of those ids is in assets.json.
  - PlayerSchema in Studio is byte-equal to the committed mirror (FNV 30860893, SCHEMA_VERSION 1).

ISSUES: 6 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 6)

#1 [LOW]: In flushSwaps, one booth's failed swap stops the booths after it and leaves its SwapBeat set
Location: ServerScriptService.Services.StageService:619-638   (mirror: ServerScriptService/Services/StageService.luau:619, in the gate's copy, which is hash-equal to Studio)
Expected: SetService's own contract, "a swap that fails never blocks the rest" (SetService:323-324), and SwapBeat -1 on every booth after a flush (S2 interface contract).
Actual: nothing guards each booth. If setBackdrop or refreshCrowd throws on booth k, flushSwaps aborts, and booth k's pendingVenue is already nil. Three things follow:
- Booth k keeps a SwapBeat >= 0 with nothing pending: Venue is new, the backdrop is old, until a rejoin.
- Booths k+1..8 swap one track late.
- SetService.endTrack's pcall (SetService:331-336) gets an error instead of the count, so the swaps that did land get a 3 s Gap instead of Set.ShowtimeGapSeconds.
Impact: this needs a broken venue template (a Clone that returns nil) to happen. When it does, Venue Unlock degrades, and S3/S4 read a SwapBeat that never resolves.
Fix: luau-scripter — replace flushSwaps with the block below. Each booth's swap runs in its own pcall, a failure warns, and SwapBeat always returns to -1. The `local ok, err = pcall(f, ...)` form already exists at RhythmService:845 and :919.
Current code:
```lua
-- SetService, at every track end: each pending swap lands (backdrop, rows, fans, plate), then its
-- booth's SwapBeat goes back to -1. Returns how many booths swapped; under the Showcase skin a
-- pending swap is dropped without a swap (dev Showcase(false) re-applies every profile).
function StageService.flushSwaps(): number
	local swapped = 0
	for index = 1, Stage.BoothCount do
		local booth = _booths[index]
		local venue = if booth then booth.pendingVenue else nil
		if booth and venue then
			booth.pendingVenue = nil
			if booth.owner and not _showcase then
				setBackdrop(booth, venue)
				refreshCrowd(booth)
				swapped += 1
			end
			setIfChanged(booth.model, Attr.SwapBeat, NO_BEAT)
		end
	end
	return swapped
end
```
Replacement code (paste as-is; clean under StyLua 2.5.2 with the drop's stylua.toml):
```lua
-- SetService, at every track end: each pending swap lands (backdrop, rows, fans, plate), then its
-- booth's SwapBeat goes back to -1. Returns how many booths swapped; under the Showcase skin a
-- pending swap is dropped without a swap (dev Showcase(false) re-applies every profile). A swap that
-- throws is warned about and only that booth misses it: its SwapBeat still goes back to -1 and the
-- booths after it still swap.
function StageService.flushSwaps(): number
	local swapped = 0
	for index = 1, Stage.BoothCount do
		local booth = _booths[index]
		local venue = if booth then booth.pendingVenue else nil
		if booth and venue then
			booth.pendingVenue = nil
			if booth.owner and not _showcase then
				local ok, err = pcall(setBackdrop, booth, venue)
				if ok then
					ok, err = pcall(refreshCrowd, booth)
				end
				if ok then
					swapped += 1
				else
					warn(
						"StageService: the venue swap on Booth"
							.. index
							.. " failed: "
							.. tostring(err)
					)
				end
			end
			setIfChanged(booth.model, Attr.SwapBeat, NO_BEAT)
		end
	end
	return swapped
end
```

#2 [LOW]: Balance.Showtime.VenueBuildStyle has no boot check (this is the scripter's Phase 2a #10)
Location: ServerScriptService.Main:692-695, the end of checkShowtimeRows (659-695)   (mirror: ServerScriptService/Main.server.luau:692)
Expected: a typo in a Showtime config row fails in Studio, like every other Showtime row that checkShowtimeRows covers.
Actual: VenueBuildStyle is a free string that nothing checks. "print" or "Shuter" would boot fine and leave S4 to guess the style.
Impact: none until S4 reads the value; after that, a silent wrong build style.
Fix: luau-scripter — insert the check before checkShowtimeRows' final return. Also extend the comment at Main:660 so the milestone sentence ends with ", and a venue build style Showtime knows (Content.Values.VenueBuildPrint or VenueBuildShutter)".
Current code:
```lua
		lastFans = row.fans
	end
	return nil
end
```
Replacement code (StyLua clean inside the full function):
```lua
		lastFans = row.fans
	end
	local buildStyle = Balance.Showtime.VenueBuildStyle
	if
		buildStyle ~= Content.Values.VenueBuildPrint
		and buildStyle ~= Content.Values.VenueBuildShutter
	then
		return "Balance.Showtime.VenueBuildStyle must be "
			.. Content.Values.VenueBuildPrint
			.. " or "
			.. Content.Values.VenueBuildShutter
	end
	return nil
end
```

#3 [LOW]: Rival_Challenge plays at 0.60x in the only place it ever plays (the scripter's Phase 2a #9, corrected)
Location: ReplicatedStorage.Shared.Config.Content:980-988   (mirror: ReplicatedStorage/Shared/Config/Content.luau:980)
Expected: VOLT's challenge plays at about natural speed inside FD3.2's 3.6 s long version.
Actual: b 7 was chosen as "nearest 1x at 120 BPM", but clips.intro only plays in a boss Gap. There AnimSync.speedFor applies half time, because 145.13 >= Motion.BeatHalveFromBpm (145). So 7 doubles to 14 beats, the speed is 0.597x (AnimSync:151-176), and the clip lasts 5.8 s.
Correction to #9: S4 can still land the point at 2.0 s (long) or 1.0 s (short). AnimSync.cue starts a late one-shot by seeking: startAt = heardTime(beat) - hitSeconds / speed, then TimePosition = late x speed (AnimSync:377-389, 395-429). What remains is a slow-motion wag whose tail runs to about 4.8 s, into the count-in.
With b 4, the boss Gap plays 8 beats at 1.046x. Cued with its hit on 2.0 s, the clip ends at 3.6 s, exactly with the long version.
Crowd_HandWave (0.51x) and Crowd_Sway (0.56x) on the boss row are Anim's designed half time and should stay.
Impact: cosmetic; the entrance gesture looks sluggish.
Fix: luau-scripter, once the Game Master confirms, because this overrides Phase 2a decision 6 for one row — replace the row with the block below (one value plus its comment).
Current code:
```lua
	{
		key = "Rival_Challenge", -- Finger Wag No (3.458 s): clips.intro; the hit is its forward point
		beatsPerLoop = 7,
		hitSeconds = 1.792,
		looped = false,
		priority = "Action",
		rmKey = "Rival_Challenge",
		rmDamped = false,
	},
```
Replacement code (StyLua clean):
```lua
	{
		-- Finger Wag No (3.458 s): clips.intro; the hit is its forward point. It plays only in
		-- a boss Gap, at half time (Motion.BeatHalveFromBpm), so b is the one nearest 1x there:
		-- 4 doubles to 8 beats at 145.13 BPM = 1.046x, the point 1.71 s after the clip starts.
		key = "Rival_Challenge",
		beatsPerLoop = 4,
		hitSeconds = 1.792,
		looped = false,
		priority = "Action",
		rmKey = "Rival_Challenge",
		rmDamped = false,
	},
```

#4 [LOW]: FD3.3 has VOLT bow at 1.4 s, but the chosen Rival_Spin runs 4.6-6.0 s
Location: ReplicatedStorage.Shared.Config.Content:989-997 (Rival_Spin: 4.833 s clip, b 10, hit 2.79), against roblox-architect-showtime.md FD3.3 and experience-spec-showtime.md 3.3
Expected: one victory timeline that S4 can build.
Actual: in the post-boss Gap, the spin plays on the next set row's clock (100-129 BPM). That gives 0.81-1.04x, a length of 4.65-6.0 s, and its hit (the fastest arm swing) at 2.69-3.46 s. The two specs disagree on when the bow comes:
- FD3.3 bows "after the spin" at 1.4 s. That cuts the spin before its hit; S4 would need AnimSync.stopShot first, or the two Action clips blend.
- The experience spec and the Phase 2a contract bow after the clip ends, at 4.65-6.0 s. That is past the 5.0 s long version and close to rivalHold's release at countStart (about 5.8-6.2 s into the Gap).
Impact: cosmetic; S4 would have to choose between the two.
Fix: architect — choose one and amend FD3.3 (and the experience spec if needed) before run S4. Nothing in this round's code changes.

#5 [LOW]: BossWins cannot tell a join from a win
Location: ServerScriptService.Services.StageService:205-221 (writePlate), with ServerScriptService.Main:1056-1057 (joinData)
Expected: other players see the light victory on "Booth<i>.BossWins +1 during the post-boss Gap" (FD2, FD3.3).
Actual: BossWins jumps from 0 to the lifetime count whenever a profile loads (ProgressionService.onJoin → publish → writeNamePlate). A profile with exactly 1 clear that loads during a post-boss Gap therefore reads as a win on every other client. The two cases can still be told apart by timing:
- A real win is always written in the same server frame as SetState "Gap": SetService.endTrack → RhythmService.onTrackEnd → finish → ProgressionService.publish → writeNamePlate, then startTrack. Nothing yields along the way; PlayerData.update is synchronous (PlayerData:1164-1180).
- A join never lands in that frame.
Impact: a stray trophy and gear burst on a joining player's booth; rare and cosmetic.
Fix: luau-scripter (run S4; no server change) — count a BossWins rise as a win only when it arrives in the same client frame as ReplicatedStorage SetState changing to "Gap" after a boss row, and only if the booth's OwnerUserId has not changed since that boss track started.

#6 [LOW]: The crowd bed switches to the new room at booking, up to a song before the room itself changes
Location: StarterPlayer.StarterPlayerScripts.Client.MusicSync:134-156 (applyBed, bound to Section.Venue at MusicSync:384). This is client code; it is listed here because this round's deferred swap moved what triggers it.
Expected: the room's sound changes together with its look. FD2 #1 defers the backdrop, pit and plate, and StageFx already keys the grade tint and pulse parts on Backdrop.VenueId (StageFx:1517-1560).
Actual: applyBed scales by ClientState.venueRow().crowdBedMult, which follows VenueIndex. VenueIndex changes at booking, so the bed switches one song early, or two songs early when the booking happens in a Gap.
Impact: the Garage's crowd bed jumps to the Club's level (x0.6 → x0.8 of CrowdBedVolume) in the middle of a song; cosmetic.
Fix: luau-scripter (run S3, MusicSync) — take crowdBedMult from the own booth's Backdrop VenueId, the way StageFx.applyTint does, and re-apply the bed when the swap lands.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService (untouched, FNV 402cfd3c). No client handler reacts to a finished purchase: Panels:755 is a comment, and PromptGamePassPurchaseFinished is connected on the server (MonetizationService:465).
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:464.
- PolicyService: not applicable. Nothing sold is random or tradable (MonetizationService:18-19), and Showtime adds no paid item.
- Free text between players: there is no TextBox in the game (the only one found is Studio's MaterialPicker plugin GUI). DevShowtime is built by the server from a Moments id. Every new Copy row is fixed, friendly text ("So close!", "Rematch in {count} songs 🎧", "YOU BEAT {rival}!"), and every glyph is from Emoji 12 or older.
- Client-supplied amount/reward/position/outcome: none. No handler changed, Venue_Book carries no payload, and there is no new remote.

VERIFIED CORRECT:
- Security:
  - Venue_Book (ProgressionService:399-438) runs these checks in order: RateLimiter.allow (Venue_Book, 1 s), BoothIndex > 0, PlayerData.canWrite, venueReady on the profile, then one PlayerData.update that re-checks the venue and venueReady. It then calls applyVenue with the server's own SetService.lastClosingBeat(). Against the committed mirror, only line 429 changed (it was nextDownbeat plus the 4-argument applyVenue). The other four ProgressionService handlers are line-identical to the mirror, and RhythmService is unchanged (FNV 25430b65).
  - DevHooks exists only when RunService:IsStudio() is true (Main:1280-1289), and it is a BindableFunction that no client can reach.
  - devShowtime (Main:1170-1194) replies:
    - "bad arguments" for a non-string id, or for a version other than long, short, rm or card;
    - "no moment" for an unknown id;
    - "no player" from the dispatcher.
  - devShowtime requests a Gap only for moments of kind cutscene.
  - SetService.requestShowtimeGap and SetService.dev (SetService:505-510, 515-518), StageService.dev and ProgressionService.dev all error outside Studio. A DevShowtime attribute set by a client never replicates to the server.
- Data:
  - None of the 7 scripts makes a DataStore call. Balance.Data.StoreName is still "HypeDropPlayer_v1" (diff) and Main's checkStoreName asserts it.
  - PlayerSchema and PlayerData are byte-equal to the committed mirror (FNV 30860893 and 677e66b3). There is no shape change, so no migration is due.
  - A booking saves venue + 1 in its single update before anything visual happens. A leave or rejoin with a swap pending loses nothing: resetBooth drops the pending swap (StageService:351-361), and applyProfileTo lands the saved venue at once (StageService:378-396).
- Memory and lifecycle:
  - pendingVenue lives on the booth. It is cleared by resetBooth (leave, init), applyProfileTo (join, Showcase off), applyVenue(-1) and flushSwaps.
  - The old task.delay swap and swapToken are gone.
  - _showtimeGapPending is consumed by the next startTrack (SetService:287-290).
  - No new connection, task or player-keyed table.
  - flushSwaps, the boss result (BossWins via finish → publish → writeNamePlate) and startTrack's SetState "Gap" / TrackStartTime all run inside one Heartbeat callback (SetService:388-394) with no yield. PlayerData.update is synchronous, and MonetizationService.ownsPass is a cache read (MonetizationService:154-157).
  - Booking in a Gap books the coming track's end, because lastClosingBeat reads the new _length (SetService:476-483). The swap lands a full song later, as FD2 #1 says.
  - Booking twice in one track keeps SwapBeat (setIfChanged fires no event) and moves Venue and pendingVenue to the last venue booked; one flush lands it. S4 must re-read Venue while SwapBeat >= 0.
  - Dev Venue and Showcase swap at once and clear the pending swap. Under Showcase, a flush drops the pending swap and counts 0, so no long Gap.
  - DevHooks Track ends the current track through endTrack, so its swaps land. During a Gap, the swaps booked for the coming track land early; this is Studio-only and walkthrough step 8 relies on it.
  - Gap rule (SetService:281-291): 3 s; 6 s before a boss row; at least 8 s after a boss row; at least 10 s after a landed swap or a Studio request. It never exceeds 10 s, inside the walkthrough's 12 s abort limit.
- Cross-system:
  - Each new entry point has exactly one caller:
    - applyVenue (now 3 arguments): ProgressionService:429 and :731
    - flushSwaps: SetService:331
    - lastClosingBeat: ProgressionService:429
    - requestShowtimeGap: Main:1191
  - The require graph is SetService → StageService → PlayerData → PlayerSchema, with no cycle.
  - SwapBeat = L - 1 + ScoreLagBeats = L + 1 (matching walkthrough step 8), and it returns to -1 in the flush. The current client still plays its Moving Day fallback at the end of the song: within one onRender, applyTrack fires the pending swap cue before readSwapCue drops it on SwapBeat -1 (ClientState:1915-1923, 2156-2173).
  - BossWins = stats.bossClears, written in writePlate (StageService:209, 220), which is the TrophyLabel's number. It reads 0 on an empty booth, because assignBooth and the reset write the plate with no profile.
  - Pit fans: fansFor = min(FansMax 18, pitBase + floor(levels / 2) + the pitBonus of every row whose fans <= the profile's fans) (StageService:259-277). It uses appliedVenue, so the pit changes at the swap. publish calls setFans (ProgressionService:315). Every booth has 18 FanIndex cards.
  - FansVisible written twice at join (the scripter's #7): accepted, no server fix needed.
    - Both writes land in one server frame (Main:1056-1057, no yield), and no client reads FansVisible yet.
    - A join is a rise from the empty booth's 4 anyway, so S3's CrowdFx must not treat a join as a milestone; #7 stays with S3.
    - If S3 wants a single write, swapping Main lines 1056 and 1057 is safe: fan mail touches only cheers, lastSeen and owned glows.
  - Main's boot runs 17 checks:
    - checkShowtimeRows (Main:659-695) errors only on a malformed Moments, Shots or FanMilestones row.
    - The 6 Showtime Fx, the 3 Show sockets and ShowLayer only warn (SHOWTIME_OPTIONAL in checkSockets at :376-379 and checkFxAndBooths at :621; showtimeNote at :730-772).
    - Empty animation ids only warn (:812-825), so boot never depends on the 8 unpublished DJ clips.
  - In Studio right now, all 6 Fx, ShowLayer, Assets.Rigs.Volt and Assets.Crowd.FanRig_A exist; Phase 2a #8 is resolved and Workspace is clean.
  - Config matches the spec and the Game Master's decisions:
    - Content: the 14 FD4/FD5 Anims rows (Meshy rows per decision 6); Rivals row 1 clips plus bow (decision 8); 9 Moments matching FD7 exactly; 5 Shots (VenueCrane and VenueFront per decision 10); 5 FanMilestones (decision 9); 5 CrowdMoods; 5 showTitles.
    - Copy: the 13 FD7 Show* rows, plus 13 build rows identical to experience-designer-build.md line 65 (ShowBossLossSub with 🎧).
    - Balance: Set 3/6/8/10; 34 Showtime keys (decision 5); Anim.MinSpeed 0.59; Ui.ApproachFadeInFraction 0.3; HipBobStuds 0.036/0.041/0 (decision 4); BeatHalveFromBpm 145 (decision 3).
    - Assets: the 6 Meshy literals, 8 DJ keys at "", and the Fx list plus ScanPlane (decisions 7 and 12).
  - Audio:
    - Sfx has 58 keys: 54 with ids and 4 silent. The five Horror Tools replacements and the 16 Showtime ids plus 2 extras follow decision 1.
    - SfxShape has 17 rows, all within the stated volume rule.
    - Its load assert (Balance:716-728) rejects an unknown key, NaN, a negative seek, and a volume outside (0, 2].
  - Fix round 3: Stage.FirstBoothX, Stage.BoothSpacing and Motion.FloatScaleMax have no reader in Studio or in any ui/ or world/ chunk. Copy.ButtonSettings is "≡".
- Conventions:
  - --!strict is line 1 in all 7 scripts.
  - A scan of the 7 found no wait/spawn/delay, loadstring, TODO, two-argument Instance.new or DataStore call.
  - New literals are named constants (MAX_FIELD_OF_VIEW, SHOT_COORDINATES, DEV_SHOWTIME_SEPARATOR).
  - New strings are Content.Values or Content.Attributes entries, and every new tunable is a Balance row.
- Not confirmed:
  - Runtime behaviour, owed to S2 Phase 2b:
    - Gap lengths of 3/6/8/10 s.
    - A swap landing in the same server frame as SetState "Gap" (poll at Heartbeat).
    - BossWins +1 at a win.
    - The pit bonus at 99/100/1,000/100,000/1,000,000 Fans, capped at 18.
    - DevHooks Showtime replies.
    - A boot whose only warnings are the 8 DJ ids.
    - The 54-key Sfx preload.
    - The 6 Meshy ids playing on clones of Volt and FanRig_A.
  - Audio content by ear: no person has heard CrowdRoar ("Bar Crowd Yelling 2"), FansArrive ("Wrestling Crowd 8"), CrowdAww, Applause or CrowdBed. Speech-to-text found no words in them (world-builder runs 1 and 3). The first human listen will be at the staged build.
  - The six Meshy clips' looks: kid-safe according to the Game Master's previews; this cannot be seen from the code.

WAITING ON AIDEN:
- None

FIX ORDER: #3 after the Game Master's call and #4 after the architect's amendment, both before run S4; #1 and #2 any time (independent); #5 goes into run S4 and #6 into run S3

VERDICT: PASS
