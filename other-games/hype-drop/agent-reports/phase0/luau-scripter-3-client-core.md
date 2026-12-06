=== SCRIPTER REPORT ===
Cycle: 1 (HYPE DROP Phase 0: code and world build; scripter run 3 of 5)
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase0/luau-scripter-3-client-core.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2), as amended by T-Interactive/games/drop/reports/06-roblox-architect-rev3-production-plan.md (revision 3 delta) and T-Interactive/games/drop/reports/09-roblox-architect-rev3.1-fit.md (revision 3.1: RB1-RB16). Precedence: an RB block beats rev 3, rev 3 beats rev 2
Mode: A full build (the Game Master's "Mode create"; run 3 of 5: the client core and the whole UI tree, built on run 1's shared modules, which were required and never rewritten)
Task: TapGui and DropGui with every element of UI Brief A:1049-1138 + rev 3 A1 #12, built in execute_luau chunks; DropClient plus the Client modules ClientState, BeatInput, MusicSync, CameraRig, Notify, ButtonFeel and Sfx (the last two ported from Giant Pumpkin).

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.DropClient (LocalScript, 296 lines) — the client boot. It waits for the game, the config, the 7 remotes and TapGui/DropGui (15 s), turns off the PlayerModule controls and the touch controls, and hands every module one context. Then it runs the A4 lifecycle: require all, init(context) all, start() all. A module that is missing or throws is skipped with a warning, so the tap path always works. It owns the one frame dispatcher (BindToRenderStep at Camera+1, with a Heartbeat fallback after 0.5 s without a render) and preloads your booth first (Perf.PreloadOwnFirst), then the shared assets, then the other booths. Test hooks: ModulesStarted, ModulesSkipped.
- StarterPlayer.StarterPlayerScripts.Client.ClientState (ModuleScript, 2095 lines) — the hub that every module requires; it requires no module of its own folder. It holds:
  - the beat clock on run 2's rules: beatNow is the heard beat that visuals use, rawBeatNow is the server beat that audio uses;
  - the cue engine: Beat, Bar, Drop phases for every booth and the headline (carried drops included), Swap (a -1 booking applies at once), Track and SetState;
  - the attribute mirror, with 21 change sections flushed once per frame;
  - optimistic settings with acknowledgement and retry, quality, Reduced Motion, the camera mode and the open panel;
  - the copy, colour, font and motion helpers;
  - the one goal logic (goal, currentGoal, GoalChanged);
  - client copies of the server rules, and the only senders of Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow and Boost_Use.
- StarterPlayer.StarterPlayerScripts.Client.BeatInput (ModuleScript, 304 lines) — takes taps from:
  - TapZone (MouseButton1 and Touch), with a hit test so a visible, Active DropGui object never counts as a beat;
  - the ContextActionService action DropTap (Space, ButtonA, ButtonR2) at High priority;
  - the CalibratePad, while a calibration sink is set.

  G asks for the Gear panel. Each tap gets a strictly increasing server time and a local prediction with RhythmMath, judged exactly as the server judges it, and plays its tap sound. Taps are batched to Rhythm_TapBatch (Rhythm.BatchSeconds, at most MaxTapsPerBatch). Hooks: TapsSent, LastJudgement.
- StarterPlayer.StarterPlayerScripts.Client.MusicSync (ModuleScript, 406 lines) — runs DropMusic on the server clock and leaves a soundId 0 row silent. It corrects drift with a nudge or a resync. The BeatClick plays when the setting is on, or turns itself on after Sync.LoadTimeoutSeconds without music. For your drop and the headline it plays the BuildFilter riser and the hush dip. On the downbeat it plays DropHit + CrowdRoar (+ PyroWhoosh with Pyro Cannons), or HeadlineHit (+ StadiumRoar from the Stadium on). It also plays the CrowdBed at your venue's level.
- StarterPlayer.StarterPlayerScripts.Client.CameraRig (ModuleScript, 330 lines) — sets a Scriptable camera at your booth's CameraPoint, reading CFrame and Camera.Fov every frame, and frames Arena.WideShot when you have no booth. It runs the Intro ease, the drop punch and the pyro shake (when cameraKick is on), the headline wide shot (Camera.WideShotBeats), the Moving Day pull-back and the held Lineup. Under Reduced Motion every move becomes a cross-fade cut through TapGui.CameraFade.
- StarterPlayer.StarterPlayerScripts.Client.Notify (ModuleScript, 464 lines) — the only Ui_Notify listener. It validates every message and fills its text (a named placeholder takes the next free number slot), then fires ClientState.Message. It routes each message to one place:
  - PayoutCard (count-up, PERFECT DROP line), with PayoutChord and Applause;
  - BossResultCard, with CrowdChant, or CrowdAww then Applause;
  - FanMailCard;
  - ShoutBanner;
  - otherwise a toast in ToastStack.
- StarterPlayer.StarterPlayerScripts.Client.ButtonFeel (ModuleScript, 137 lines) — ported from Giant Pumpkin. Every DropGui button and every later clone gets a hover lift on its Face, Disc or glass colour, a PressScale press and the UiTap sound. It skips RowTemplate prototypes, UiSkipAnim and TapGui. A button with UiSkipHover keeps only the press and the sound.
- StarterPlayer.StarterPlayerScripts.Client.Sfx (ModuleScript, 220 lines) — ported from Giant Pumpkin. It plays pooled 2D one-shots per Audio.Sfx key in SoundService.DropSfx, which the client creates at init, under one SoundGroup that follows the sfxVolume setting. It adds pitch jitter, per-key gaps, combo-step pitch, loops and playThen. Every key is silent (0) today.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 474 -> 495 lines; 496 now, because run 2 added Stage.CharacterWaitSeconds after this run) — 14 keys inside Ui, Audio, Audio.Sfx, Fx and Motion (CONFIG ADDED) [surgical: small multi_edits inside each section; a fresh clone-require read every key back]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1077 -> 1128 lines) — 49 Copy keys under a 2-line comment at the end of Copy (lines 950-1000), the words the UI tree carries [surgical: one multi_edit; UTF-8 bytes of the emoji glyphs checked]

CONFIG ADDED:
- Balance.Ui.ButtonHoverLift = 0.06 (ButtonFeel adds this to the R, G and B of a hovered face)
- Balance.Ui.ButtonPressScale = 0.94, Balance.Ui.ButtonHoverSeconds = 0.12, Balance.Ui.ButtonPressSeconds = 0.08 (ButtonFeel)
- Balance.Ui.PopFromScale = 0.85 (cards, banners and toasts pop in from this scale with Motion.Pop and leave to it with Motion.Leave)
- Balance.Ui.ToastMax = 3 (toasts on screen at once; a fourth pushes the oldest out)
- Balance.Ui.SendGapMarginSeconds = 0.1 (ClientState spaces two sends of one remote by RemoteCooldowns[name] + this, so the server's RateLimiter never drops one)
- Balance.Ui.SendAckSeconds = 1, Balance.Ui.SendRetries = 3 (requestSetting re-sends when Set_<key> has not echoed within 1 s, then gives up after 3 sends and shows the server's value again)
- Balance.Audio.PitchJitter = 0.04 (ported: Sfx playback-speed spread)
- Balance.Audio.Sfx.UiTap = 0 (ported: ButtonFeel's press sound; silent until a verified id)
- Balance.Fx.AutoQualityTouch = "Low", Balance.Fx.AutoQualityOther = "Mid" (the quality tier while the device's graphics level reads Automatic: touch-only devices vs everything else)
- Balance.Motion.CountFullDigits = 6 (a payout count-up to a number this many digits long takes Motion.CountMaxSeconds; one digit takes CountMinSeconds)
- Content.Copy (49 keys):
  - ButtonGear, ButtonShop, ButtonVenues, ButtonStyle, ButtonSettings, ButtonClose, ButtonOk, ButtonAdd, ButtonBuy, ButtonBook, ButtonSelect, ButtonCalibrate, ButtonApply, ButtonLineup, ButtonInvite
  - TitleGear, TitleVenues, TitleStyle, TitleShop, TitleSettings, TitleCalibrate
  - SetReducedMotion, SetCameraKick, SetMusic, SetSfx, SetBeatHelper, SetEffects, SetOffset, SetCalibrate, SetBeatClick, SetLineup, SetInvite
  - OptAuto, OptOff, OptOn, OptLow, OptMid, OptHigh, StepDown, StepUp
  - CalibratePad, StoreEmpty, GoalDropGlyph, GoalVenueGlyph
  - CounterCheers ("👏 {n}"), CounterFans ("👥 {n}"), BoostCount ("{icon} {count}"), CheckMark, BossWinTitle ("You beat {rival}!")

REMOTES:
- Rhythm_TapBatch (RemoteEvent, client->server, payload: taps {number}, 1..Rhythm.MaxTapsPerBatch strictly increasing workspace:GetServerTimeNow() times) fired by StarterPlayer.StarterPlayerScripts.Client.BeatInput (ClientState.Remotes.Rhythm_TapBatch:FireServer(batch)), handled by ServerScriptService.Services.RhythmService
- Gear_Buy (RemoteEvent, client->server, payload: gearIndex number 1..#Content.Gear) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState.buyGear (HoloShop and Panels call it), handled by ServerScriptService.Services.ProgressionService
- Venue_Book (RemoteEvent, client->server, payload: none) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState.bookVenue (Panels' BookButton calls it), handled by ServerScriptService.Services.ProgressionService
- Settings_Set (RemoteEvent, client->server, payload: settingIndex = Content.SettingIndex[key], valueIndex whole number row.min..row.max) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState (requestSetting's pump), handled by ServerScriptService.Services.ProgressionService
- Style_SelectGlow (RemoteEvent, client->server, payload: glowIndex number 1..#Content.Glows) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState.selectGlow (Panels calls it), handled by ServerScriptService.Services.ProgressionService
- Boost_Use (RemoteEvent, client->server, payload: boostIndex number 1..#Content.Boosts) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState.useBoost (Hud's BoostBar calls it), handled by ServerScriptService.Services.ProgressionService
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex number, a number?, b number?, c number?, displayName string? on ShoutVenue/ShoutBoss only) fired by PlayerData, StageService, SetService (FireAllClients), RhythmService, ProgressionService and MonetizationService, handled by StarterPlayer.StarterPlayerScripts.Client.Notify (the only OnClientEvent in the place)

INTERFACE CONTRACT:
- N/A (mode A; the contract for runs 4 and 5 is API FOR LATER RUNS below)

INSTANCES CREATED:
- StarterPlayer.StarterPlayerScripts.Client (Folder) — the Client modules (runs 4 and 5 add AnimSync, CrowdFx, StageFx, HoloShop, Hud and Panels here under exactly those names)
- StarterGui.TapGui (ScreenGui; DisplayOrder 0, IgnoreGuiInset true, ResetOnSpawn false) — TapZone (TextButton, ZIndex 2, transparent, full screen) over CameraFade (Frame, ZIndex 1, NightInk, transparency 1)
- StarterGui.DropGui (ScreenGui; DisplayOrder 1, ScreenInsets DeviceSafeInsets, ResetOnSpawn false) — the Hud frame with 21 children and the six panels. TapGui and DropGui hold 183 GuiObjects, 43 buttons and 107 text objects, plus their UICorner, UIStroke, UIGradient, UISizeConstraint, UITextSizeConstraint, UIScale, UIListLayout and UIAspectRatioConstraint modifiers. The full listing is under VERIFICATION.
- StarterGui.YouTag (BillboardGui; Enabled false, AlwaysOnTop, ResetOnSpawn false, Offset 72x30, StudsOffset (0, 2.5, 0)) — YouLabel (TextLabel, PerfectGold)
- StarterGui.ScreenOrientation = LandscapeSensor (the value Main also sets at boot)
- Build files: T-Interactive/games/drop/ui/p0-s3-1-screenguis.luau through p0-s3-11-calibrate.luau (rebuild order 1..11, each starting with the place assert) and the read-only check p0-s3-12-verify.luau
- At run time only, made on the client: SoundService.DropSfx (Folder + SoundGroup) by Sfx.init; a PressScale UIScale on each button by ButtonFeel; "Toast" clones of ToastStack.RowTemplate by Notify

ASSETS USED:
- None. No rbxassetid with digits appears in any script or UI chunk of this run. Sfx and MusicSync only format "rbxassetid://%d" from ids already in Balance and Content, and all of those are 0 today. The BeatClick's built-in rbxasset://sounds/electronicpingshort.wav is run 1's Balance.Audio.BeatClickContent.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  Each Source's bytes, newline count and FNV-1a hash in Studio equal the local StyLua-formatted, Selene-clean file:
  - ClientState 66820 B / 2095 / 6a4eabee
  - Sfx 6739 / 220 / 792cdf3c
  - ButtonFeel 4694 / 137 / b461b444
  - BeatInput 9645 / 304 / a8ab555a
  - MusicSync 12876 / 406 / 68db2b86
  - CameraRig 10676 / 330 / 0214cb33
  - Notify 14414 / 464 / 8242432f
  - DropClient 9933 / 296 / 474a00dd

  ClientState was pushed in 4 chunks with a byte check after each; the others went in one execute_luau each, and the hash was taken in Studio after each write. script_read tails: ClientState 2080-2095 ends with "return ClientState", and DropClient 284-296 ends with "end)". All 8 files start with "--!strict".
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - script_grep "FireServer" finds 6 fires, each written ClientState.Remotes.<Name>:FireServer(...): ClientState x5 (lines 1192, 1257, 1289, 1325, 1379) and BeatInput x1 (line 103).
  - script_grep "OnServerEvent:Connect" finds the 6 handlers: RhythmService 1061 and ProgressionService 729-733. Payloads match run 2's handlers.
  - Ui_Notify has 6 server fire sites and 1 client listener (Notify:443).
  - Gate preview on a scratch tree (this run's 8 files plus a stub carrying the six handler lines verbatim): remote-audit 0 findings {"handlers":6,"callers":6,"purchaseRegions":0}, exploit-lint 0, content-lint 0, selene 0, stylua 0, "MIRROR GATE PASSED". This closes run 2's open R1 x6. Nothing was written to games/drop/src-mirror.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1
  The one assignment is run 2's MonetizationService:464. This run adds no ProcessReceipt, no Prompt*Purchase call and no purchase-finished connection; a grep of the 8 files finds none of them, no TextBox, no InvokeServer and no InvokeClient.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  No server handler in this run. Notify, the client's only remote listener, accepts a messageIndex that is a whole number in 1..#Messages, a, b and c that are nil or finite, a DisplayName string only on the two Shout rows, and a named index only when it is in range; it drops anything else silently. Every client send is an index or an intent, checked first by ClientState's copies of the server rules and spaced by RemoteCooldowns + Ui.SendGapMarginSeconds.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1
  There is no DataStore call and no profile field in this run, so the schema is unchanged.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  Every tunable reads Balance. Against fresh clones of Shared, these were checked and none is missing:
  - 169 Balance, Content, Products and Assets paths the 8 files read;
  - 17 Audio.Sfx keys;
  - 4 Copy keys with their placeholders;
  - 9 message ids;
  - every row field read (Gear, Venues, Tracks, Boosts, Glows, Settings, Rivals, Messages);
  - all 17 Messages fill under Notify's slot rule.

  Named constants are sentinels, names and unit facts only (NO_BEAT -1, MONOTONIC_STEP 0.001, FADE_MIDPOINT 0.5, RENDER_STALL_SECONDS 0.5). The grep finds no wait(, spawn(, delay(, loadstring, _G, TODO or FIXME.
- [x] Instances proved with search_game_tree / inspect_instance
  search_game_tree StarterPlayer.StarterPlayerScripts: Client (Folder) {ClientState, Sfx, ButtonFeel, BeatInput, MusicSync, CameraRig, Notify (ModuleScript)}, DropClient (LocalScript).

  search_game_tree StarterGui (GuiBase, depth 10):
  - TapGui (ScreenGui) {CameraFade (Frame), TapZone (TextButton)}
  - YouTag (BillboardGui) {YouLabel (TextLabel)}
  - DropGui (ScreenGui) {Hud, GearPanel, VenuePanel, StylePanel, StorePanel, SettingsPanel, CalibratePanel (Frames)}
  - DropGui.Hud:
    - HypeMeter {Fill, HypeLabel, DropTag}
    - CrowdMeter {Fill, CrowdLabel}
    - GoalChip (TextButton) {Icon (ViewportFrame), IconGlyph, GoalTitle, GoalProgress}
    - Counters {CheersLabel, FansLabel}
    - SettingsButton (TextButton)
    - GearButton (TextButton) {Dot}
    - LeftColumn {StoreButton, VenueButton, StyleButton}
    - BoostBar {HypeShotButton, CrowdPushButton}
    - HoloTagButton (TextButton)
    - DesktopHint (TextLabel)
    - BeatRing {TargetRing, ApproachRing {Ring1, Ring2}, PatternTicks {Tick1..Tick8}, TapHint, JudgeLabel, ComboLabel {Value, Word}}
    - TugBar {YouFill, VoltFill, Knot, YouLabel, VoltLabel}
    - SongBar {Fill, SongLabel}
    - PayoutCard {CheersLine, FansLine, PerfectLine}
    - DropBanner (TextLabel), HeadlineBanner (TextLabel)
    - MovingDayCard {CardLabel}
    - BossResultCard {TitleLabel, DetailLabel, CloseButton}
    - FanMailCard {MailLabel, CloseButton}
    - ToastStack {RowTemplate {ToastLabel}}
    - ShoutBanner {ShoutLabel}
  - GearPanel {Title, CloseButton, List (ScrollingFrame) {RowTemplate {Icon (ViewportFrame), NameLabel, EffectLabel, LevelLabel, LevelBar {Fill}, StatusLabel, CostLabel, BuyButton}}}
  - VenuePanel {Title, CloseButton, CurrentLabel, NextLabel, FansBar {Fill, FansLabel}, GearChecklist {RowTemplate {Icon, CheckLabel}}, UnlockList {RowTemplate (TextLabel)}, KeepNote, BookButton}
  - StylePanel {Title, CloseButton, List {RowTemplate {Swatch, NameLabel, LockLabel, SelectButton}}}
  - StorePanel {Title, CloseButton, List {RowTemplate {NameLabel, BlurbLabel, PriceLabel, BuyButton}}, EmptyLabel}
  - SettingsPanel {Title, CloseButton, List} with these rows:
    - ReducedMotionRow {Label, ReducedMotionButtons {Auto, Off, On}}
    - CameraKickRow {Label, CameraKickToggle}
    - MusicRow {Label, MusicDown, MusicLabel, MusicUp}
    - SfxRow {Label, SfxDown, SfxLabel, SfxUp}
    - BeatHelperRow {Label, BeatHelperToggle}
    - EffectsRow {Label, EffectsButtons {Auto, Low, Mid, High}}
    - OffsetRow {Label, OffsetDown, OffsetLabel, OffsetUp}
    - CalibrateRow {Label, CalibrateButton}
    - BeatClickRow {Label, BeatClickToggle}
    - LineupRow {Label, LineupButton}
    - InviteRow {Label, InviteButton}
  - CalibratePanel {Title, CloseButton, CalibratePad (TextButton), ResultLabel, ApplyButton}

  p0-s3-12-verify.luau (read-only, re-run at the end) returned "ok: 117 named paths, 183 GuiObjects, 43 buttons with 44x44, 107 texts with MinTextSize 14, minute one shows BeatRing,GoalChip,HypeMeter". It also checks: no TextBox; no Offset size in TapGui or DropGui; every panel hidden and Active; every RowTemplate hidden; YouTag disabled; TextScaled on every text.
- [x] get_console_output clean (or: 1 line, listed under ISSUES)
  No line from any write. The one line from this run came from a read-only load probe, not a write: "TweenInfo.new first argument expects a number for time" at Client.ButtonFeel line 30 (ISSUES #5). The probe required ButtonFeel against Studio's Edit-mode cached Balance, which predates this run's keys: Ui.ButtonHoverSeconds reads nil there and 0.12 in a fresh clone. Re-run against fresh config clones, all 7 modules load and run their top level without error, and DropClient compiles. The rest of the log is other agents' noise: asset "representation is being generated" notices, ClubDanceTiles2 NetFail, another agent's 'Technology' read and run 1's harness lines.
- [x] StyLua 2.5.2 --check and Selene 0.29.0 (roblox std) on the 8 files: clean, 0 errors, 0 warnings, 0 parse errors (the local files are byte-identical to Studio).
- [x] Kid safety: no TextBox and no player-to-player text. The only player string shown is the server's DisplayName on the two Shout rows. Nothing looks like gambling; StorePanel rows are a plain name, blurb and price, and nothing random is sold.
- [ ] Runtime behaviour in a play session
  Not run by design: this agent starts no play sessions, and the Game Master boot-checks after this run. Everything static is proven above.

ISSUES:
#1 [MEDIUM]: A computer-player click on TapGui.TapZone by instance path lands at the screen centre, where a visible DropGui button can take it
Location: StarterGui.TapGui.TapZone; StarterGui.DropGui.Hud.HoloTagButton (authored at Position (0.5, 0.44), Size (0.25, 0.1); HoloShop moves it over the projected hologram); architecture A:1253
Expected: every walkthrough tap counts as a beat   Actual: TapZone covers the screen, so user_mouse_input on its path clicks the centre. A visible Active DropGui button there (the HoloTagButton, an open panel) takes the click, and BeatInput's hit test then deliberately does not count it, because a button press is never a beat.
Impact: walkthrough taps can silently not score, or buy gear while the tag is up, so steps that need hits run slow
Fix: Game Master / computer-player — tap with Space (user_keyboard_input). The DropTap action takes Space at High priority whatever is on screen. Confirm each tap with PlayerGui.TapGui attributes TapsSent (count) and LastJudgement.

#2 [LOW]: Another booth's carried drop with the same beats as its previous carried drop is missed on other clients
Location: ClientState cue engine (readDropCue, fed by booth AttributeChanged); server side RhythmService (writes carried-drop beats at the track start)
Expected: every booth's drop fires its Drop phases on every client   Actual: a carried drop always gets the same Meter.CarryStartBeat beats. When that booth's previous drop was also carried, DropStartBeat/DropEndBeat are rewritten with unchanged values, no AttributeChanged reaches other clients, and they skip that drop. Your own booth is covered (DropArmed forces a re-read), and so is the headline (HeadlineArmed).
Impact: cosmetic: that booth's riser, hush and downbeat FX sometimes do not play on other screens
Fix: luau-scripter (server fix round) — publish a per-booth DropSeq counter attribute (or write -1 one frame before the carried beats); ClientState then forces a re-read on DropSeq, a one-line change in onBoothAttribute. I rejected a client-only forced re-read at every track change: if the server's -1 resets arrive a frame after TrackStartTime, it would cue stale drops.

#3 [LOW]: Five Hud cards are driven by Notify, not by Hud
Location: DropGui.Hud.PayoutCard, BossResultCard, FanMailCard, ToastStack, ShoutBanner
Expected: the Game Master's note said Hud (run 5) owns every Hud element except HoloTagButton   Actual: Notify (this run) is the only Ui_Notify listener and already drives these five (Visible, Text, PopScale, their CloseButtons), because they show nothing but Ui_Notify messages
Impact: if Hud also writes them, the two modules fight over Visible and Text
Fix: Game Master — brief run 5 with the ownership list under API FOR LATER RUNS: Hud reacts to messages through ClientState.Message and never writes these five.

#4 [LOW]: Choices made where the spec is silent (for the architect to confirm)
Location: ClientState, MusicSync, Notify, DropClient, StarterGui.YouTag
Expected: spec wording   Actual:
  - (a) While the device graphics level reads Automatic, quality is Fx.AutoQualityTouch "Low" on touch-only devices and Fx.AutoQualityOther "Mid" elsewhere.
  - (b) The BeatClick turns itself on after Sync.LoadTimeoutSeconds without playable music and stays on until music plays. Every Tracks row has soundId 0 today, so the set runs on the BeatClick until licensed music is verified.
  - (c) At most Ui.ToastMax 3 toasts show, newest at the bottom.
  - (d) The payout count-up takes longer the more digits it counts, up to Motion.CountFullDigits 6.
  - (e) ButtonFeel joins the A4 boot order after Panels, so their buttons exist, and before Notify and BeatInput.
  - (f) YouTag is the one Offset-sized UI element (72x30), on purpose: a world tag keeps its pixel size at every distance. ui-designer should keep it Offset.
  - (g) TapGui follows A:1057 (IgnoreGuiInset true = DeviceSafeInsets). On a notched phone in landscape the strip outside the safe area takes no taps; ScreenInsets None on TapGui alone would make it tappable.
Impact: none expected
Fix: architect — confirm or amend

#5 [LOW]: Studio's Edit-mode require cache holds a stale Balance
Location: the Edit datamodel's execute_luau VM
Expected: require(ReplicatedStorage.Shared.Config.Balance) in an execute_luau returns the current Source   Actual: it returns a copy cached before this run's keys landed. Ui.ButtonHoverSeconds reads nil there and 0.12 in a fresh clone. The console's ButtonFeel TweenInfo line came from my probe against that cache.
Impact: none at run time (a play session requires everything fresh), but an Edit-mode check that requires the live config modules sees old values
Fix: roblox-playtester / Game Master — in Edit-mode checks require clones (module:Clone(), parented to nil), as the UI chunks do

WAITING ON AIDEN:
- studio_ui: the place save run 2 already asked for (do not duplicate): one Ctrl+S in the open "music game" session also keeps this run's 8 scripts, the TapGui/DropGui/YouTag tree and the Balance and Content rows. Until then they exist only in the open session.
- pricing: already open as gate #5 (do not duplicate): StorePanel is built, but with no product ids it shows only EmptyLabel ("The shop opens soon 🎧"). Panels adds rows only for products with real ids.

API FOR LATER RUNS:

Lifecycle (DropClient):
- Each Client module is a ModuleScript in StarterPlayer.StarterPlayerScripts.Client that returns a table with optional init(context), start() and onRender(dt).
- Boot order: ClientState, Sfx, MusicSync, AnimSync, CameraRig, CrowdFx, StageFx, HoloShop, Hud, Panels, ButtonFeel, Notify, BeatInput. DropClient requires all of them, then calls init(context) on each in order, then start() on each. Every frame it calls onRender(dt) in the same order: BindToRenderStep "DropClient" at RenderPriority.Camera + 1, with Heartbeat running the steps after 0.5 s without a render.
- A module missing or throwing in require, init or start is skipped with a warn naming it. An onRender error is warned once per module and the step keeps running.
- Hooks on Players.<name>.PlayerScripts.DropClient: ModulesStarted (number), ModulesSkipped (comma list). Runs 4 and 5 add AnimSync, CrowdFx, StageFx, HoloShop, Hud and Panels under exactly these names; DropClient needs no change.
- context = ClientState.Context { player, playerGui, tapGui: ScreenGui?, dropGui: ScreenGui?, hud: Frame? (DropGui.Hud), youTag: BillboardGui? (PlayerGui.YouTag) }. ClientState.context() returns it after boot.
- Subscribe in init (ClientState.on and the signals). ClientState.start() marks every section dirty, so every on() handler runs once with the current state on the first frame.
- Modules talk through ClientState (signals, requestPanel/setPanel, setCameraMode). Direct requires are fine for Sfx (anyone), Notify.toast (local toasts), CameraRig.shake/punch/setLineup (StageFx, Panels), and MusicSync.playClick/setCalibrating with BeatInput.setCalibrationSink (Panels' calibration).
- Remotes: only ClientState (the five intents below) and BeatInput (Rhythm_TapBatch) fire, written ClientState.Remotes.<Name>:FireServer(...); that leaf name is what Foreman R1 pairs. Later runs call the intents and never add a FireServer of their own.

ClientState, types (export type):
- Connection, Signal
- Context
- Prediction {judgement, slot, offset, time, rest}
- DropEvent {boothIndex (0 = headline), own, headline, phase, startBeat, endBeat, late}
- CueInfo {id, boothIndex, startBeat, endBeat, current, running, late}
- Goal {kind, gearIndex, gearId, venueIndex, level, have, need, affordable, hit}
- Values
- Remotes

ClientState, frozen enums:
- Section: Data, Booth, OwnBooth, Economy, Venue, Rhythm, Gear, Stats, Tutorial, Boosts, Pass, Style, Settings, Dev, Track, Crowd, Headline, Price, Camera, Panel, Motion
- Judgements: Perfect, Good, Miss, Extra, None
- Phases: Armed, Riser, Hush, Start, End
- CameraModes: Booth, Intro, Wide, Lineup, MovingDay, NoBooth
- Qualities: Low, Mid, High
- GoalKinds: FirstDrop, Gear, Level, Venue, None
- Refusals: Ok, NotReady, Range, Locked, AtCap, Cheers, Fans, Gear, NotOwned, Selected, Empty, Gap, Busy, Cooldown
- SettingKeys: ReducedMotion "reducedMotion", Effects "effects", AudioOffset "audioOffset", MusicVolume "musicVolume", BeatClick "beatClick", SfxVolume "sfxVolume", BeatHelper "beatHelper", CameraKick "cameraKick"
- Fonts: Numbers, Labels

ClientState, signals (signal:Connect(fn) -> Connection; synchronous; a throwing handler is warned once and never stops the others):
- Beat(k), Bar(k)
- Drop(event)
- Swap(boothIndex, swapBeat): -1 means a booking applied at once
- Track(trackIndex), SetState(state)
- CameraMode(mode, previous)
- Viewport(size)
- Panel(name?), PanelRequest(name)
- Prediction(p)
- Message(id, a?, b?, c?, text): every valid Ui_Notify, after Notify has filled it
- Setting(key, value), Quality(q), ReducedMotion(on)
- OwnBooth(index, model?), BoothAttribute(index, name)
- GoalChanged(goal, previous?)

ClientState, sections for on(section, handler) (the handler runs once per frame after a change):
- Data: DataState, DataSaving
- Booth: BoothIndex
- OwnBooth: any attribute of your booth, or the booth binding
- Economy: Cheers, Fans
- Venue: VenueIndex, LevelCap, VenueReady
- Rhythm: Difficulty, Combo, HypeMeter, DropArmed
- Gear: Gear_*
- Stats: Hits, PerfectHits, TapsScored, Drops, Headlines, BossClears, BossHits, BestCombo
- Tutorial: TutorialStep
- Boosts: HypeShots, CrowdPushes
- Pass: Pass_*
- Style: GlowSelected, StreakDays, Glow_*
- Settings: Set_* and optimistic changes
- Dev: DevWindow
- Track: SetState, TrackIndex, TrackStartTime, TrackBpm, TrackLengthBeats, TrackKind, TrackRival, TrackClearHits, BossActive, DailyRequestTrack
- Crowd: ActivePlayers, CrowdMeter, CrowdTarget
- Headline: HeadlineArmed, HeadlineStartBeat, HeadlineEndBeat, HeadlineDrops
- Price: Price_*
- Camera: setCameraMode
- Panel: setPanel
- Motion: quality or Reduced Motion changed

ClientState, getters:
- dataState, loaded, boothIndex, canAct, tutorialStep
- cheers, fans, venue, venueRow, levelCap
- gearLevel(gearId), gearLevels, venueReady
- combo, comboTier, hypeMeter, hypeFraction, dropArmed, difficulty, devSlot
- hits, drops, bossHits, bossClears
- boostCount(boostIndex), passOwned(key), glowSelected, glowOwned(glowId), streakDays, price(key)
- setState, playing, trackIndex, trackRow, lengthBeats, trackKind, isBossTrack, trackRival, trackClearHits, dailyRequestTrack
- activePlayers, crowdMeter, crowdTarget, headlineArmed, headlineDrops

ClientState, clock (run 2's rules):
- beat k sits at TrackStartTime + k * 60 / TrackBpm on GetServerTimeNow; the playable beats are 0..TrackLengthBeats-1; the ScoreLagBeats closing beats fire no Beat; the clock is kept through the Gap (beatNow is negative during the count-in)
- serverNow, hasClock, bpm, trackStart, period, audioOffsetSeconds
- rawBeatNow (audio), beatNow (every visual: server time minus the audio offset)
- heardTime(k), secondsUntilBeat(k)
- halfTime (from Motion.BeatHalveFromBpm), pulseBeat(k), isBar(k)

ClientState, settings:
- setting(key): the effective value; a requested value until echoed, else Set_<key>, else the default
- toggle(key)
- quality(), qualityScale(), reducedMotion()
- requestSetting(key, value) -> boolean: applies at once, then sends Settings_Set(settingIndex, value) with acknowledgement and retry

ClientState, intents (the only senders; each returns (ok, Refusals value) and sends only what the server would accept):
- buyGear(gearIndex) sends Gear_Buy
- bookVenue() sends Venue_Book
- selectGlow(glowIndex) sends Style_SelectGlow
- useBoost(boostIndex) sends Boost_Use (Busy while armed, in your drop, in a boss row or with the meter full for hypeshot; Busy while HeadlineArmed for crowdpush)
- requestSetting(key, value) sends Settings_Set
- Checks without sending: canBuyGear, gearCost, canBookVenue, canSelectGlow, canUseBoost, anyGearAffordable

ClientState, goal (one source for Hud's GoalChip and HoloShop):
- goal() -> Goal (computed now); currentGoal() -> Goal (frozen, the one GoalChanged last carried); GoalChanged(goal, previous?) fires at most once per frame when any field moved.
- Rule (A:1104-1109; the first match wins):
  1. FirstDrop: no drop yet; hit turns true after the first scored hit or TutorialSteps.FirstHit.
  2. Gear: a new piece affordable now.
  3. Level: a level-up affordable now.
  4. Gear: the cheapest piece not on stage.
  5. Venue: the next venue; affordable = VenueReady; have = Fans, need = fansRequired.
  6. Level: the cheapest level-up.
  7. None.
- For gear goals have = Cheers and need = the price.

ClientState, world:
- booth(index), ownBooth(), boothNum(index, name), boothOwner(index)
- cameraPoint(index) (0 = Arena.WideShot), wideShot(), deckSpot(index), headlineScreen()
- viewportSize()

ClientState, state with a single writer:
- cameraMode() / setCameraMode: CameraRig only
- panel() / setPanel(name?): Panels only
- requestPanel(name): anyone (GoalChip, LeftColumn, SettingsButton, the G key). Panels listens to PanelRequest.
- publishPrediction: BeatInput only; lastPrediction() for anyone

ClientState, cues:
- dropCue(index) -> CueInfo? for booths 1..8
- headlineCue()
- inDrop(index)

ClientState, helpers:
- finite, whole(value, low, high)
- num, pnum, snum, pbool, sbool, pstring, sstring (attribute reads)
- hookAttribute(instance, name, value) (test hooks)
- rowAt(list, index)
- markDirty, markAll
- need(parent, name, class) (errors with the path), find(parent, name, class)
- fill(template, values) -> string?, copy(key, values) -> string, formatNumber
- color(palette key or hex), font(Fonts.*), tweenInfo(motionToken, seconds?), ease(motionToken, alpha)

UI paths and owners (StarterGui at edit time, PlayerGui at run time; ResetOnSpawn false everywhere; minute one shows only HypeMeter, GoalChip and BeatRing):
- TapGui: TapZone (BeatInput reads it; nobody writes it); CameraFade (CameraRig).
- HoloShop (run 4) owns DropGui.Hud.HoloTagButton entirely (TextButton, hidden, Active): position, text, visibility and its Activated, which calls ClientState.buyGear(goal.gearIndex).
- Notify (this run) owns these Hud children (see ISSUES #3):
  - PayoutCard {CheersLine, FansLine, PerfectLine}
  - BossResultCard {TitleLabel, DetailLabel, CloseButton}
  - FanMailCard {MailLabel, CloseButton}
  - ToastStack {RowTemplate.ToastLabel}
  - ShoutBanner {ShoutLabel}
- Hud (run 5) owns every other Hud child:
  - HypeMeter {Fill (UIGradient), HypeLabel, DropTag}
  - CrowdMeter {Fill, CrowdLabel}
  - GoalChip (TextButton) {Icon (ViewportFrame), IconGlyph, GoalTitle, GoalProgress}: click -> requestPanel by goal kind
  - Counters {CheersLabel, FansLabel}
  - SettingsButton
  - GearButton {Dot}: Dot = anyGearAffordable
  - LeftColumn {StoreButton, VenueButton, StyleButton}
  - BoostBar {HypeShotButton, CrowdPushButton}: attribute BoostIndex 1 or 2 -> ClientState.useBoost
  - DesktopHint
  - BeatRing {TargetRing (UIStroke, UIScale PulseScale), ApproachRing {Ring1, Ring2, each UIScale "Scale"}, PatternTicks {Tick1..Tick8}, TapHint, JudgeLabel (UIScale PopScale), ComboLabel {Value, Word} (UIScale PopScale)}
  - TugBar {YouFill, VoltFill, Knot, YouLabel, VoltLabel}
  - SongBar {Fill, SongLabel}
  - DropBanner, HeadlineBanner, MovingDayCard {CardLabel}
  - PlayerGui.YouTag (BillboardGui {YouLabel}): Hud sets Adornee to your Head and Enabled while cameraMode is Wide or Lineup.
- Panels (run 5) owns GearPanel, VenuePanel, StylePanel, StorePanel, SettingsPanel and CalibratePanel. Each is a Frame (hidden, Active, UIScale PopScale) with a Title and a CloseButton. Panels is the only setPanel caller.
- Rows: clone List.RowTemplate (a Visible false prototype), name the clone Row_<id>, set Visible true and parent it to List (UIListLayout). For example, the computer-player's path is GearPanel.List.Row_lightbars.BuyButton.
  - GearPanel.List.RowTemplate {Icon (ViewportFrame), NameLabel, EffectLabel, LevelLabel, LevelBar.Fill, StatusLabel (hidden), CostLabel, BuyButton}
  - VenuePanel {CurrentLabel, NextLabel, FansBar {Fill, FansLabel}, GearChecklist.RowTemplate {Icon, CheckLabel (hidden)}, UnlockList.RowTemplate (TextLabel), KeepNote, BookButton -> ClientState.bookVenue()}
  - StylePanel.List.RowTemplate {Swatch, NameLabel, LockLabel (hidden), SelectButton -> ClientState.selectGlow(i)}
  - StorePanel.List.RowTemplate {NameLabel, BlurbLabel, PriceLabel, BuyButton}; EmptyLabel (hidden; show it while no product has an id)
- SettingsPanel.List rows (LayoutOrder 1-11; a setting row carries the attribute SettingKey = its Content.Settings key):
  - ReducedMotionRow {Label, ReducedMotionButtons {Auto, Off, On}, each with attribute Value 0/1/2}
  - CameraKickRow {CameraKickToggle}
  - MusicRow {MusicDown, MusicLabel, MusicUp}
  - SfxRow {SfxDown, SfxLabel, SfxUp}
  - BeatHelperRow {BeatHelperToggle}
  - EffectsRow {EffectsButtons {Auto, Low, Mid, High}, Value 1-4}
  - OffsetRow {OffsetDown, OffsetLabel, OffsetUp}
  - CalibrateRow {CalibrateButton -> requestPanel("CalibratePanel")}
  - BeatClickRow {BeatClickToggle}
  - LineupRow {LineupButton "HOLD": CameraRig.setLineup(true) on press, false on release}
  - InviteRow (hidden) {InviteButton}
  - Every value change goes through ClientState.requestSetting(key, value).
- CalibratePanel {CalibratePad (UiSkipAnim = true), ResultLabel, ApplyButton}:
  - Start: MusicSync.setCalibrating(true), a metronome of MusicSync.playClick() at Calibration.Bpm, and BeatInput.setCalibrationSink(fn(t)), where t is the tap's server time.
  - Apply: requestSetting("audioOffset", v).
  - On close: always clear the sink and call setCalibrating(false).
- Attributes on the tree: SettingKey (rows), Value (option buttons), BoostIndex (boost buttons), UiSkipAnim (CalibratePad). Set UiSkipHover = true on a button whose colour you own, and ButtonFeel then keeps only the press and UiTap.
- UIScale names: PopScale x16, PulseScale (TargetRing), Scale (Ring1, Ring2). ButtonFeel adds PressScale to every button at run time; never tween PressScale.

Module functions:
- Sfx:
  - play(key, opts? {speed, volume, minGap, noJitter}) -> Sound?
  - playComboStep(tier), playThen(first, second)
  - loop(key, parent?) -> Sound?, stop(sound)
  - contentId(key) -> string?, isSilent(key), group() -> SoundGroup?
  - All 40 Audio.Sfx keys are 0 today, so every call returns at once until a verified id lands in Balance.
- Notify: toast(text) for a local toast; everything else reacts to ClientState.Message by id (for example StageFx on GearLanded).
- ButtonFeel: automatic. init wires the DropGui buttons and every later clone through DescendantAdded; there is nothing to call.
- CameraRig: mode(), shake() (StageFx on a PyroBurst; does nothing under Reduced Motion or with cameraKick off), punch(), setLineup(held).
- BeatInput: setCalibrationSink(fn?), calibrating(), tapsSent(). Hooks on PlayerGui.TapGui: TapsSent (number), LastJudgement (string).
- MusicSync: musicReady(), clicking(), playClick(), setCalibrating(on).

Sound allocation (who plays which Audio.Sfx key):
- Played by this run:
  - BeatInput: TapPerfect, TapGood, TapOff
  - MusicSync: Riser, HushKick, DropHit, CrowdRoar, PyroWhoosh, HeadlineHit, StadiumRoar, plus SoundService.BeatClick and CrowdBed
  - Notify: PayoutChord, Applause, CrowdChant, CrowdAww
  - ButtonFeel: UiTap
- Left for runs 4 and 5:
  - Hud: ComboStep (Sfx.playComboStep(tier)), ComboLost, CrowdHey
  - Panels: PanelOpen, PanelClose
  - HoloShop: HologramShimmer, CantAfford (Panels also plays CantAfford on a refused buy)
  - StageFx: GearCable, GearTest_<gearId> x11, BossRewind, BossToms, VenueDoors, FogHiss, SpeakerHum

TOTAL: 8 scripts, 4252 lines
READY FOR REVIEW
