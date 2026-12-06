=== REVIEW REPORT ===
Cycle: 5 (HYPE DROP), review 5a
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351, GameId 10772403712)
Report path: T-Interactive/games/drop/reports/c5/luau-reviewer-5a-cast-actors.md (returned as text; the Game Master files it, as the prompt asked)
Architecture: T-Interactive/games/drop/reports/c5/roblox-architect-cast-actors.md over reports/c4/roblox-architect-story.md, with the GM's accepted overrides from reports/c5/world-builder-6-cast-fit.md (facing 180, visorFront through buildVisor's 6th arg, DeckLeft/DeckRight at z -29.5, HooplaClose/KnoxClose/StoryWide retuned)
Task: review of run S7 (story cast actors): Content, Assets, Balance, AnimSync, ClientState, StoryCast (rewrite), Showtime (one call), Main (boot warning)
Scope: MEDIUM. 2 scripts read to their last line (AnimSync 694 and StoryCast 889 split lines, 1,583 lines). The other 6 were reviewed through complete before/after diffs against the c4 mirror, every hunk, plus the functions around each change. 16 integration points checked. Out of scope: server services, remotes, StoryClient, StageFx and UI modules. They are unchanged: only these 8 files differ from c4, and the official mirror shows 36/36 FNV equal to Studio.
Completeness: AnimSync and StoryCast read to their last line, and the counts match Studio. All 8 changed Sources match live by FNV-1a (Content cc0816f5, Assets 6cfcda2a, Balance 662a4977, AnimSync f77baf7c, ClientState 4f99daea, StoryCast 807b1712, Showtime 7c3387bb, Main bd4efda9). The diff baselines CrowdFx (b310744c) and DropClient (e4c67f19) are unchanged from c4. Cited lines were confirmed with script_read.
Play session: none (get_studio_state: Edit only). Edit was only read.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (official run, reports/c5/gate-1-pre-review.json: 0 findings, 0 blocking. remote-audit 0 (9 handlers, 11 callers), exploit-lint 0, content-lint 0 (C3 clean), schema-guard 0 (v2, hash b8868fce6b91e958 unchanged), selene 0, stylua 0)

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: An explicit "talk" actor step is treated as a line's Talk, so a later line can cut it
Location: StarterPlayer.StarterPlayerScripts.Client.StoryCast:434-457, 556-559, 686-692   (mirror: T-Interactive/games/drop/src-mirror/StarterPlayer/StarterPlayerScripts/Client/StoryCast.luau:434)
Expected: M3 says a move arg ("gasp, hype, block, yes, talk") is explicit, and "Talk never cuts an explicit move". Content's checkStep accepts "talk" as an actor-step arg.   Actual: playMove sets `explicit = stateId ~= Values.StateTalk`. A scene-authored talk step is therefore not explicit and does not update talkAt. The next line's speak() restarts it once TalkMinSeconds has passed since the last line Talk.
Impact: none today, because no scene has a talk actor step. This is a latent contract gap for the next scene author.
Fix: luau-scripter — give playMove an explicit flag set by its caller, and stamp talkAt inside playMove for any talk.
Current code (line 434):
```lua
local function playMove(actor: Actor, stateId: string): boolean
```
```lua
	actor.acting = chosen.key
	actor.actingTrack = track
	actor.explicit = stateId ~= Values.StateTalk
	logPlayed(actor, stateId, track)
	return true
end
```
Current code (startArg, line 558):
```lua
			playMove(actor, arg)
```
Current code (speak, lines 690-692):
```lua
	if playMove(actor, Values.StateTalk) then
		actor.talkAt = now
	end
```
Replacement code (complete function, paste as-is over lines 433-457):
```lua
-- A move state played once over the stance (M3, M4, M8); false when nothing can play. explicit: a
-- scene's actor step (Talk never cuts it); false for a line's Talk (speak).
local function playMove(actor: Actor, stateId: string, explicit: boolean): boolean
	local binding = actor.binding
	local chosen = if binding then pick(actor.castId, stateId) else nil
	if binding == nil or chosen == nil then
		return false
	end
	stopActing(actor)
	-- Reduced Motion may play another row, from 0: the rest pose, so the short fade
	local row = Content.AnimByKey[chosen.key]
	local mapped = ClientState.reducedMotion() and row ~= nil and row.rmKey ~= chosen.key
	local fadeIn = if chosen.restStart or mapped
		then Story.ActFadeSeconds
		else Story.ActNoRestFadeSeconds
	local track =
		AnimSync.act(binding, chosen.key, chosen.fromSeconds, fadeIn, Story.ActFadeSeconds)
	if track == nil then
		return false
	end
	actor.acting = chosen.key
	actor.actingTrack = track
	actor.explicit = explicit
	if stateId == Values.StateTalk then
		actor.talkAt = os.clock() -- a talk step counts toward TalkMinSeconds like a line's Talk
	end
	logPlayed(actor, stateId, track)
	return true
end
```
Replacement for line 558 (startArg):
```lua
			playMove(actor, arg, true)
```
Replacement for lines 690-692 (speak; `now` stays, the TalkMinSeconds check above still uses it):
```lua
	playMove(actor, Values.StateTalk, false)
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:464 (untouched this run). No client purchase-finished handler; Panels:757 is a comment, and the pass handler at MonetizationService:270/465 is server-side.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:464.
- PolicyService: not applicable. No paid random items or paid trading (no GetPolicyInfoForPlayerAsync in the place, none added).
- Free text between players: none. The DataModel holds 0 TextBoxes; the only search hit is a Studio plugin GUI (RobloxPluginGuiService). No line, Copy key or text input was added.
- Client-supplied amount/reward/position/outcome: none. No remote or handler changed (remote-audit 0). The actors are client-local and the server never sees them.
- The moves as used (addendum Kid Safety):
  - Gasp starts at 1.0 s (row fromSeconds 1.0). It plays only on "...Who did that?!" (P2_Hoopla1) and "...He's looped too?!" (C1_3_Hoopla1).
  - Hype plays on the welcome lines.
  - Block plays only on freed KNOX: C1_3 3.4, after free at 2.6. startArg:557 refuses moves while looped, and speak:680 refuses Talk while looped.
  - Yes is fists overhead, on "Can I say YES now?".
  - Looped KNOX keeps the still pose plus the unlit cyan band (buildVisor, LightInfluence 0), never glowing eyes.
  - Under Reduced Motion, Gasp and Hype play Hoopla_Talk at 0.5 from 0.
  - The deck marks at z -29.5 keep swept limbs at least 1.2 studs clear of the deck (run 6). No contact path in code.

VERIFIED CORRECT:
- Security:
  - No server path, remote or handler added.
  - Main.server.luau 912-940 only adds a boot warn() when a speaker template has no Animator. The guard is `elseif template:FindFirstChildWhichIsA("Animator", true) == nil` after the nil check, and it fires for nothing today (Rigs.Hoopla, Rigs.Knox and FanRig_B all have Animators).
- Data: no DataStore code changed. PlayerSchema v2 hash unchanged (schema-guard 0).
- Memory and lifecycle:
  - AnimSync hold tracks:
    - hold() loads its own track and drops the previous one first (589).
    - dropHold (271-285) always destroys it: at once on unbind (293), after the fade on unhold/stopAll (330, 602).
  - AnimSync act tracks:
    - They are the binding's cached tracks, destroyed in unbind (294-298).
    - act() removes any shot on the same track before inserting (548-552), so shots never grow.
    - Natural shots leave on !IsPlaying (672-673) after the one-time Stop(fade) at Length - fadeOut (674-680).
  - StoryCast:
    - Every exit goes through destroyActor (199-209: unbind, rig count, Destroy): leave (606-612), clear (615-620), StoryActive change (825-831), booth change (832-837), and Showtime's clear for client plays (finishStory 2556-2561).
    - The _rigs increment and decrement are symmetric (288 / 205, both keyed on binding).
    - _moveLog is bounded by Story.MoveLogEntries (355-357).
    - pendingArg/pendingMove are consumed exactly once in firstClip (571-584).
    - setLooped is idempotent (526-528), so the C1_2/C1_3 re-places change nothing.
  - Arena regression (crowd, DJ, VOLT):
    - act, hold and unhold are called only from StoryCast (script_grep).
    - The new onRender branches run only for natural shots and a holdTrack (674-689).
    - dropHold returns at once with no hold (273-275).
    - cue, startShot, freeze, stopShot, playLoop, onTrack and onReducedMotion are byte-identical to c4 (diff).
  - Reduced Motion replays: they touch only loopKey bindings, so started acts and holds are left alone, as M10 says.
  - CrowdFx visors: buildVisor with nil args gives the same Size and StudsOffsetWorldSpace, and StudsOffset (0,0,0) is the default. CrowdFx:608 still passes 3 args, so fan visors are unchanged.
  - Low cap (M9):
    - DropClient's dispatcher order is AnimSync(53), CrowdFx(55), StageFx(56), StoryCast(58), Showtime(63).
    - An actor spawns in Showtime's step, after StoryCast's frame, and counts at once (spawnActor 286-289).
    - CrowdFx reassigns on StoryRigs (1654-1659) at the next frame's start: near cap = NearRigsLow - storyRigs on Low (1299-1301), and demoted rigs are unparented by parkRig (667-679).
    - Only after that does StoryCast.firstClip (850-852) start the rig's first clip.
    - ActorMax 3 is enforced at spawn (254-257).
  - Rules M1-M9 map to code:
    - M1: firstClip/standIn/stand/holdStill (462-509).
    - M2: speak (678-693).
    - M3: stopActing then act (440-448).
    - M4: fades (444-448) plus AnimSync's natural fade-out.
    - M5: setLooped/holdStill, with the Crowd_Groove frozen fallback (469-472).
    - M6: setFree (538-542).
    - M7: applyArg drops pending moves when instant (590-593), startArg drops moves when instant (557), and Showtime's instant path never runs line steps, so no Talk (2523-2524).
    - M8: pick (382-405).
    - M9: pendingArg, where "" keeps the pending state (594).
  - Per frame: no table or closure allocation was added to StoryCast.onRender or AnimSync.onRender. logPlayed's table.concat runs only when a clip starts.
- Cross-system:
  - Scene steps match the addendum tables with overrides, in order and seconds: P2 (Content 2216-2235), P3 (2251-2259), C1_1 (2277-2293), C1_2 (2310-2312), C1_3 (2336-2362). No scene's seconds changed.
  - Copy has no hunk in the diff: no new key, and the 60-character cap is untouched.
  - Rows are appended: Anims +6 at the table end, StoryMarks +2, Shots +1 at the end. KnoxClose and StoryWide were retuned in place, and DeckLeft/DeckRight z changed in place. Values match run 6's FINAL rows: KnoxClose look {5.6, 8.4, -29.5}, HooplaClose {-5.6, 7.2, -29.5}, StoryWide look y 2. The visors are 1.25/1.1/1.2 (HOOPLA) and 0.8/1.0/1.2 (KNOX).
  - Every load assert the addendum names exists:
    - unique ids via buildIndex (2818);
    - kinds and fallbacks (3088-3094) and the four required states (3095-3108);
    - clip cast/state/key/fromSeconds/phaseBeats (3109-3120) and the duplicate pair (2568);
    - facing in -360..360, visorDrop, visorWidth and visorFront (3050-3068);
    - the actor-arg rule that excludes the pose (3155-3163).
  - deepFreeze covers the new exports (3263).
  - Values adds no colliding string, and nothing iterates Values.
  - Assets: 6 full rbxassetid literals, all in content/assets.json `verified`. The header comment is updated.
  - Balance: RigYawOffset removed with no reader left (grep: only the comment at 223). The 4 new Story keys are all read by StoryCast.
  - Showtime: StoryCastApi.speak is typed (133) and called inside showLine (2295-2298). No new module-scope local.
  - Facing: markCFrame (213-220) is now mark.yaw + actor.facing for rigs and props alike. The Edit read of the templates shows Rigs.Hoopla and Rigs.Knox with pivot yaw -180 and headfront ahead of Head in +Z (0.557 / 0.655), so facing 180 turns them to the camera, as run 6 found. Props keep 0 as in c4.
  - Templates: Rigs.Hoopla (6.50) and Rigs.Knox (7.21) are Models with a Body MeshPart and an Animator.
- Conventions:
  - All 8 files start with --!strict.
  - All 8 compile: an Edit chunk compiled each Source with loadstring without running it. That proves the register limit holds: Content adds 7 module-scope locals; Showtime, ClientState, AnimSync and StoryCast's public surface add none.
  - task.delay only; Instance.new then .Parent.
  - Tunables live in Balance.Story; the named constants are technical (ACT_SPEED, HOLD_SLACK_SECONDS, separators).
  - Selene and StyLua are clean in the official gate.
- Not confirmed (a static read cannot see these):
  - (a) Runtime behaviour. The scripter's walkthrough steps 0-10 were not re-run by me; that is roblox-playtester Tests 4/6/7 and the computer-player walkthrough.
  - (b) The scripter's own LOW: Knox_Talk's Reduced Motion weight. With Reduced Motion on, read the talk track's WeightTarget by track identity at C1_3:7.
  - (c) A skip during a move leaves that move running into the next track. finishStory runs only the unreached steps, and nothing stops an act already playing. Example: skip C1_3 at about 25 s, and HOOPLA's Gasp runs about 3 s into the groove anthem. M7 is silent on this. Show it by skipping there and reading Story_hoopla's Animator:GetPlayingAnimationTracks(). If it should stop, that is the architect's call.
  - (d) Prologue to Chapter 1 carry-over. If actors persist from P3 into C1_1 without a menu idle (which clears), PIP would slide from DeckRight to PitCheer on camera at C1_1 0.0. Confirm Booth4.ClientFx has no Story_* child just before C1_1 starts in the normal flow.
  - (e) A spawned looped KNOX blends from bind pose into the held still over Anim.FadeSeconds on the C1_1 StoryWide cut. This is visual only, far under the 1 s abort line.
  - (f) ServerStorage.AgentHelpers is present: Studio tooling, not reviewed. It must be uninstalled before any stage (GM step 8); it is not a finding for this review.

WAITING ON AIDEN:
- None new. Already open and unchanged: studio_ui, save the music game place (architect, 2026-10-27). The 8 Sources, Rigs.Hoopla/Knox and the 6 moves exist only in the open session until it is saved.

FIX ORDER: n/a (one LOW; apply it at the scripter's next touch of StoryCast)

VERDICT: PASS
