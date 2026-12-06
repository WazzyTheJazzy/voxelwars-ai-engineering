=== REVIEW REPORT ===
Cycle: 1 (HYPE DROP Phase 0; review round 2, client core and HUD scope)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351; PlaceVersion 112)
Report path: T-Interactive/games/drop/reports/phase0/luau-reviewer-2-client-core.md
Architecture: as in round 1 — T-Interactive/games/drop/architecture.md (revision 2), amended by reports/06-roblox-architect-rev3-production-plan.md (revision 3) and reports/09-roblox-architect-rev3.1-fit.md (revision 3.1)
Task: Re-review round 1's 13 issues as fixed by luau-scripter-3-client-core-fix1.md (DropClient, ClientState, BeatInput, CameraRig, ButtonFeel, Hud, Content.Copy, StarterPlayer movement modes); judge round-1 #3 against the server fix (luau-scripter-2-server-fix1.md) and the fixer's note #1
Scope: FOCUSED — 6 changed client scripts (4,478 lines) diffed in full against round 1's reviewed base, with every changed hunk read in context; 2 Content.Copy rows; the StarterPlayer movement modes; 7 integration points checked. Out of scope: MusicSync, Notify, Panels and Sfx (byte-identical to round 1), the show modules and the server (parallel reviewers), read only where round-1 #3's contract is at stake.
Completeness: The base is proven: the scripter's fix1/before copies have round 1's byte sizes and hold all 18 code blocks round 1 quoted. The diffs show only the intended hunks; every other line is byte-identical to round 1's full read. All 8 scripts in play (the 6 client files, RateLimiter, RhythmService) have the same bytes and djb2 in Studio (418ef6e9) as in the mirror manifest, and each changed file starts with --!strict and ends on its return or boot line.
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: A quickly re-sent setting still settles against the stale published value and flashes the in-flight value for one round trip (the fixer's note #1, confirmed)
Location: StarterPlayer.StarterPlayerScripts.Client.ClientState:1166-1212 (mirror: StarterPlayer/StarterPlayerScripts/Client/ClientState.luau:1194)
Expected: the panel and the effective setting show the player's last choice the whole time.   Actual: take "On, Off, On" inside one round trip. Off goes out (_inFlight = Off). The second On is sent once claimSend allows, which sets _inFlight = On. On the next frame, the stale published On equals the request and _inFlight equals it, so the request settles. The server then echoes Off (shown for one RTT) and then On. Round-1 #4's real defect is gone: the server ends on On.
Impact: For a sub-second moment the toggle shows Off, and the effective value really is Off: Reduced Motion, the camera kick or the audio-offset shift of the ring flips for about one round trip. It is cosmetic and self-correcting, and the server state is right.
Fix: luau-scripter — client-only, with no server echo sequence needed. Remember whether a send went out while another value of that key was still unconfirmed (_overlap). Such a request settles only Ui.SendAckSeconds after its send, never on the first match. Until it settles, setting() keeps returning the request, so nothing flashes. A plain single change still settles on its first echo. A retry after the ack window clears the overlap, because by then the other value's echo has landed or been coalesced.
Current code:
```lua
-- The value last sent per key, until Set_<key> echoes the request or the request is dropped.
local _inFlight: { [string]: number } = {}

local function clearWanted(key: string)
	_wanted[key] = nil
	_wantedTries[key] = nil
	_wantedSentAt[key] = nil
	_inFlight[key] = nil
end

-- Sends requested settings one at a time (the server rate-limits Settings_Set per player), sends a
-- request again when Set_<key> has not echoed it within Ui.SendAckSeconds, and gives up after
-- Ui.SendRetries sends (the server refused: its own value shows again). A request is settled only
-- when Set_<key> equals it and no other value of that key is still on its way: after a quick
-- "On, Off, On" the published On is stale while Off is in flight, so On is sent again and lands
-- after Off (one client's remote events arrive in order).
local function pumpSettings()
	if next(_wanted) == nil then
		return
	end
	local now = os.clock()
	local dropped = false
	for key, wanted in table.clone(_wanted) do
		local row = Content.SettingByKey[key]
		local published =
			ClientState.whole(localPlayer:GetAttribute(Attr.SettingPrefix .. key), row.min, row.max)
		local inFlight = _inFlight[key]
		local sentAt = _wantedSentAt[key]
		if published == wanted and (inFlight == nil or inFlight == wanted) then
			clearWanted(key)
		elseif sentAt == nil or now - sentAt >= Ui.SendAckSeconds then
			local tries = _wantedTries[key] or 0
			if tries >= Ui.SendRetries then
				clearWanted(key)
				dropped = true
			elseif claimSend(REMOTE_SETTINGS_SET) then
				_wantedTries[key] = tries + 1
				_wantedSentAt[key] = now
				_inFlight[key] = wanted
				ClientState.Remotes.Settings_Set:FireServer(Content.SettingIndex[key], wanted)
			end
		end
	end
	if dropped then
		settingsChanged()
	end
end
```
Replacement code (complete block, paste as-is; requestSetting below it is unchanged):
```lua
-- The value last sent per key, until Set_<key> echoes the request or the request is dropped.
local _inFlight: { [string]: number } = {}
-- Keys whose last send went out while another of their values was still unconfirmed. The server
-- applies that other value first, so a Set_<key> equal to the request may still be the stale value
-- from before both sends: such a request settles only Ui.SendAckSeconds after its send, never on
-- the first match, or the in-flight value would flash on screen for one round trip.
local _overlap: { [string]: boolean } = {}

local function clearWanted(key: string)
	_wanted[key] = nil
	_wantedTries[key] = nil
	_wantedSentAt[key] = nil
	_inFlight[key] = nil
	_overlap[key] = nil
end

-- Sends requested settings one at a time (the server rate-limits Settings_Set per player), sends a
-- request again when Set_<key> has not echoed it within Ui.SendAckSeconds, and gives up after
-- Ui.SendRetries sends (the server refused: its own value shows again). A request is settled only
-- when Set_<key> equals it and no other value of that key is still on its way: after a quick
-- "On, Off, On" the published On is stale while Off is in flight, so On is sent again and lands
-- after Off (one client's remote events arrive in order), and it settles only once Off's echo has
-- had its round trip (_overlap), so the panel holds On throughout.
local function pumpSettings()
	if next(_wanted) == nil then
		return
	end
	local now = os.clock()
	local dropped = false
	for key, wanted in table.clone(_wanted) do
		local row = Content.SettingByKey[key]
		local published =
			ClientState.whole(localPlayer:GetAttribute(Attr.SettingPrefix .. key), row.min, row.max)
		local inFlight = _inFlight[key]
		local sentAt = _wantedSentAt[key]
		local echoed = inFlight == nil
			or (
				inFlight == wanted
				and (not _overlap[key] or (sentAt ~= nil and now - sentAt >= Ui.SendAckSeconds))
			)
		if published == wanted and echoed then
			clearWanted(key)
		elseif sentAt == nil or now - sentAt >= Ui.SendAckSeconds then
			local tries = _wantedTries[key] or 0
			if tries >= Ui.SendRetries then
				clearWanted(key)
				dropped = true
			elseif claimSend(REMOTE_SETTINGS_SET) then
				_wantedTries[key] = tries + 1
				_wantedSentAt[key] = now
				_overlap[key] = inFlight ~= nil and inFlight ~= wanted
				_inFlight[key] = wanted
				ClientState.Remotes.Settings_Set:FireServer(Content.SettingIndex[key], wanted)
			end
		end
	end
	if dropped then
		settingsChanged()
	end
end
```

#2 [LOW]: YouTag.YouLabel is TextScaled inside a BillboardGui (round-1 #11, carried; the Game Master routes it to ui-designer next)
Location: StarterGui.YouTag.YouLabel (TextLabel, TextScaled true, inside the 72x30 Offset BillboardGui)
Expected: a BillboardGui label has a fixed TextSize (luau-notes KNOWN GOTCHAS "TextScaled traps", #40).   Actual: unchanged from round 1; the text is static, so the trap may not fire, and that is not confirmed.
Impact: The wide-shot "YOU" tag could render as an empty pill.
Fix: ui-designer (step 4b) — YouLabel TextScaled false, TextWrapped false, a fixed TextSize that fits 72x30 (about 20); keep the accepted Offset sizing. Check TextBounds > 0 in a play session in the wide shot.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:464 (untouched this round). The client only prompts (Panels:672-690, rows only for real ids, none today), and no client code listens for a purchase finishing.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:464 (grep of the 30-script mirror, which equals Studio).
- PolicyService: not applicable. There are no paid random items and no trading (A:120).
- Free text between players: none. This round adds no UI and no TextBox anywhere. The only player string shown is still the server's DisplayName in ShoutVenue (Notify, unchanged).
- Client-supplied amount/reward/position/outcome: none. There are still six sends, all indices or intents: ClientState:1205 Settings_Set, :1273 Gear_Buy, :1305 Venue_Book, :1341 Style_SelectGlow and :1403 Boost_Use, plus BeatInput:107 Rhythm_TapBatch with its bounded tap times. Payloads are unchanged.

VERIFIED CORRECT:
- Round 1 fixes. Each diff hunk is round 1's replacement, verbatim unless noted.
  - #1 RESOLVED. DropClient:80-124: no cut-off; ChildAdded is disconnected once the controls are off. StarterPlayer DevTouchMovementMode and DevComputerMovementMode read Scriptable in Studio.
  - #2 RESOLVED. DropClient:304-324: each animation id is an unparented, named Animation; image ids stay strings.
  - #3 RESOLVED by the server fix; no client change is needed, and both halves are covered:
    - Bunching. RateLimiter:20-47 is a token bucket with Balance.RemoteBursts.Rhythm_TapBatch = 3 and a 0.1 s refill. The client's 0.15 s cadence (6.7 batches/s) sits under the 10/s refill, so the bucket stays full, and any 3 batches that jitter or a resent packet bunch together pass (about 0.3-0.45 s of stall). A longer stall still loses the batches past the third; RemoteBursts = 5 would match MaxTapAgeSeconds 0.8 at 0.15 s spacing (optional server tuning, not an issue). RhythmService's per-tap caps (MaxTapsPerSecond 12, MaxTapsPerBatch 8, t > lastTapTime) still bound a spammer.
    - Gap. RhythmService:722-727 dropped `not track.playing`. In a Gap, SetService.current() is already the next track, because startTrack ran onTrackStart (syncSerial, bossHits = 0) when the Gap began. So an early beat-0 tap scores slot 0: lastBeat is -1, so the slot is not closed, and it keeps its combo and boss hit. Any other Gap tap has a negative slot and is refused, FutureToleranceSeconds 0.05 still rejects fabricated future times, and canUseHypeShot keeps its own Playing check, matching ClientState.canUseBoost's refusal in the Gap.
  - #4 RESOLVED: the server ends on the last value pressed. The fixer's note #1 is real and is issue #1 here (LOW).
  - #5 RESOLVED. canAct (ClientState:726-731) and canSelectGlow (:1315-1317) need DataState Ready, exactly as PlayerData.canWrite does; Studio sessions are Offline-Ready, so the walkthrough is unaffected. The architect / server question of whether an Unsaved session should score in memory stays open on the server side.
  - #6 RESOLVED. CameraRig:269-289: a Reduced Motion cut still pending toward the other side is dropped; without Reduced Motion `_fadeTo` is always nil, so that path is unchanged.
  - #7 RESOLVED. BeatInput:202-232 and :286-296: the _blockers set is seeded from DropGui's descendants at init (Panels' rows already exist) and kept by DescendantAdded and DescendantRemoving. Active is still read at tap time.
  - #8 RESOLVED. ClientState:1345-1360: a drop stays busy until Meter.MinGapBeats past its end beat on rawBeatNow, within the same track.
  - #9 RESOLVED. BeatInput:81-83: a rest tap in the tutorial is None (not sent, slot untouched); after the tutorial a rest is a Miss. BeatInput's header comment was updated to match.
  - #10 RESOLVED. Hud:1145-1170: YouTag is adopted when PlayerGui receives it, and ChildAdded is disconnected after adoption.
  - #11 OPEN, now with ui-designer (issue #2 here).
  - #12 RESOLVED. ButtonFeel:15, 39-42, 94-101 and 142-151: _pressed has weak keys, and every MouseButton1 or Touch release springs the pressed scales back.
  - #13 RESOLVED. Copy.HeadlineBannerSolo is at Content:936 and Hud:743-748 picks it for one DJ. The Game Master's CrowdLabelSolo (Content:915, Hud:487-489) fills cleanly: ClientState.fill ignores the unused count, and the label only shows from 2 DJs anyway.
- Security: there are no new remotes, sends or listeners. Notify is still the only OnClientEvent, Panels:603 and :629 are still the only setPanel calls, and there is no loadstring, InvokeServer or TextBox anywhere in the mirror.
- Data: the client still has no DataStore access. The settings pump now tracks the value in flight, and issue #1 removes its last visible artifact.
- Memory and lifecycle: the new connections are bounded. DropClient's ChildAdded and Hud's PlayerGui.ChildAdded each disconnect once they have done their job. BeatInput's DescendantAdded and DescendantRemoving, and ButtonFeel's InputEnded, live for the session and keep a set or a weak table, not a growing list.
- Cross-system: the fixed code's contracts line up. States.DataReady is Content.Values "Ready", the same value canWrite tests. Meter.MinGapBeats is 8, as in canUseHypeShot. The two new Copy rows exist, and StarterPlayer's Scriptable modes leave CameraRig's Scriptable camera and the anchored DJ untouched.
- Conventions: all six changed files have --!strict as line 1 and use task.* only, every new tunable comes from Balance or Content, and StyLua and Selene are clean (mirror-gate: selene 0, stylua 0).
- Not confirmed (runtime; a static read cannot see these):
  - #1: in the phone emulator there should be no TouchGui and no DropClient PlayerModule warning.
  - #2: zero "Asset type does not match" lines.
  - #6: with reducedMotion = 2, a quick HOLD tap should return cameraMode to Booth within 0.3 s.
  - #10: YouTag should show in the wide shot.
  - #3: two batches in one frame should both score (the server fixer's TapsScored +2 check).
  - The Output still holds pre-fix lines (the fixer's note #2: 36 old "Asset type" lines, the old PlayerModule warning, an AssistantCommand RateLimiter probe line). Clear or mark it before the boot check.
  - The fixer also saw another account join live editing. The hashes in this report are as of this review; re-prove them before staging.

WAITING ON AIDEN:
- None

FIX ORDER: #1 (one ClientState block) at the scripter's next touch; #2 in ui-designer's step 4b. Neither blocks the cycle.

VERDICT: PASS
