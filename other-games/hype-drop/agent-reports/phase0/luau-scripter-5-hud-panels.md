=== SCRIPTER REPORT ===
Cycle: 1 (HYPE DROP Phase 0: code and world build; scripter run 5 of 5)
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase0/luau-scripter-5-hud-panels.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2), as amended by T-Interactive/games/drop/reports/06-roblox-architect-rev3-production-plan.md (revision 3 delta) and T-Interactive/games/drop/reports/09-roblox-architect-rev3.1-fit.md (revision 3.1: RB1-RB16). Precedence: an RB block beats rev 3, rev 3 beats rev 2
Mode: A full build (the Game Master's "Mode create"; run 5 of 5: Hud and Panels on run 3's client core, which was required and never edited)
Task: Write StarterPlayer.StarterPlayerScripts.Client.Hud and Client.Panels against run 3's DropClient lifecycle, ClientState API and UI tree (wired, not rebuilt), honouring run 3's ownership list, so that every walkthrough UI expectation (steps 1-10) holds.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Client.Hud (ModuleScript, 1176 lines) — the play screen. It owns every DropGui.Hud child except HoloTagButton (HoloShop) and Notify's five cards, plus PlayerGui.YouTag.
  - BeatRing: centred on your DJ's UpperTorso, projected each frame with Camera:WorldToScreenPoint into the Hud's space. It uses DeckSpot + Stage.RingHeightOffset until the server has anchored your root on the deck. It eases (Motion.EaseCam) to (Ui.RingWideShotX, Ui.RingWideShotY) while the camera is Wide, Lineup or NoBooth.
    - The two pooled approach rings close from Ui.ApproachScale to 1 on every tap beat, and turn gold after a predicted Perfect.
    - The target ring pulses on tap beats: every other beat from Motion.BeatHalveFromBpm, never under Reduced Motion.
    - PatternTicks show the boss pattern while beatHelper is on. TAP shows until Tutorial.TapHintGoodTaps good taps.
    - JudgeLabel pops PERFECT (gold) or GOOD (chrome) and shows nothing off-beat. ComboLabel shows the Content.ComboTiers label from x2, in the tier colour.
    - DropBanner rides above JudgeLabel and DesktopHint sits under the ring, Ui.TagRingGapPx apart.
  - Top row:
    - HYPE fill, with DROP gold while DropArmed.
    - CROWD fill and "CROWD · n DJs".
    - GoalChip: renders ClientState's one goal, with a GearPreview ViewportFrame icon, or the 🎧/🎟 glyph for drop and venue goals. Its stroke is gold when affordable, and a tap opens the Gear or Venues panel.
    - Counters, Settings, and GEAR with its dot (ClientState.anyGearAffordable).
    - Boss rows swap HYPE for the TugBar (your glow vs the rival's tugHex, knot from RhythmMath.tugPosition) and CROWD for the SongBar.
  - Progressive reveal (A:1097-1103), boost bar (ClientState.useBoost), DROP!/HEADLINE banners, the Moving Day card, and YouTag in Wide and Lineup.
  - Sounds: ComboStep, ComboLost, CrowdHey.
- StarterPlayer.StarterPlayerScripts.Client.Panels (ModuleScript, 1039 lines) — the six panels. It is the only ClientState.setPanel caller and answers ClientState.PanelRequest: open the panel, or close it when it is the open one. One panel at a time: PanelOpen with Motion.Settle, PanelClose with Motion.Leave, no scale under Reduced Motion.
  - GearPanel: List.Row_<id> x11. Each row has its icon, words, "LV n / cap" with a bar, the price and ADD (ClientState.buyGear; CantAfford when refused). A locked row shows "At the <venue>"; a row at the level cap shows "ON STAGE".
  - VenuePanel:
    - Now and Next lines; the Fans bar.
    - Checklist icons Row_<id> with a check when on stage.
    - UnlockList lines Row_mult/cap/gear/crowd; KeepNote.
    - BOOK, Active only while ClientState.canBookVenue. It calls bookVenue, and the panel closes when VenueBooked confirms the booking.
  - StylePanel: Row_<id> x7. A swatch, then either a lock line (🏆 1 / Day 3 / Festival / VIP) or SELECT (selectGlow); the worn glow shows ✓.
  - StorePanel: rows only for Products with a real id (none today), so EmptyLabel shows. BUY only prompts (MarketplaceService).
  - SettingsPanel: every control goes through requestSetting.
    - HOLD holds CameraRig.setLineup, and the panel steps aside while it is held.
    - CALIBRATE opens CalibratePanel.
    - INVITE shows only if SocialService:CanSendGameInviteAsync allows it.
  - CalibratePanel (A:578-582): MusicSync.setCalibrating and the playClick metronome (Calibration.Clicks at Calibration.Bpm), with BeatInput.setCalibrationSink.
    - Nearest-click offsets, one tap per click, the first DiscardFirst dropped, then RhythmMath.offsetIndexFor.
    - APPLY calls requestSetting("audioOffset", i) and returns to Settings.
    - Closing always clears the sink and the quiet.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 496 -> 507 lines) — 6 keys (CONFIG ADDED) [surgical: one multi_edit, two edits inside Audio and Ui; read back from a fresh clone]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1128 -> 1134 lines) — 4 Copy keys at the end of Copy [surgical: one multi_edit; the 🎉 glyph survived]

CONFIG ADDED:
- Balance.Audio.CrowdHeyEvery = 4 (Hud plays CrowdHey on every 4th Perfect tap; experience spec 3.1)
- Balance.Ui.DisabledTransparency = 0.5 (text and stroke transparency of a button the server would refuse now)
- Balance.Ui.PulseStrokeThickness = 3 (VENUES' stroke swells to this on a pulse beat while VenueReady)
- Balance.Ui.IconFov = 30, Balance.Ui.IconFill = 1.15, Balance.Ui.IconPitchDegrees = 15 (the ViewportFrame camera for every gear icon: field of view, the share of the frame the piece's bounding sphere fills, and the pitch above the piece's front +Z)
- Content.Copy.VenueNow = "Now: {venue}"; VenueTop = "You play the biggest stage there is! 🎉"; StorePrice = "{price} Robux"; CalibrateAgain = "Tap the pad to try again"

REMOTES:
- Neither module adds a remote, connects a remote or calls FireServer. Every send goes through run 3's ClientState intents, so Foreman R1 still pairs on ClientState's FireServer lines:
- Gear_Buy (RemoteEvent, client->server, payload: gearIndex 1..#Content.Gear) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState.buyGear (called by Panels GearPanel BuyButton), handled by ServerScriptService.Services.ProgressionService
- Venue_Book (RemoteEvent, client->server, payload: none) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState.bookVenue (called by Panels VenuePanel BookButton), handled by ServerScriptService.Services.ProgressionService
- Settings_Set (RemoteEvent, client->server, payload: settingIndex, valueIndex) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState.requestSetting (called by Panels SettingsPanel controls and CalibratePanel ApplyButton), handled by ServerScriptService.Services.ProgressionService
- Style_SelectGlow (RemoteEvent, client->server, payload: glowIndex 1..#Content.Glows) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState.selectGlow (called by Panels StylePanel SelectButton), handled by ServerScriptService.Services.ProgressionService
- Boost_Use (RemoteEvent, client->server, payload: boostIndex 1..#Content.Boosts) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState.useBoost (called by Hud BoostBar buttons, attribute BoostIndex), handled by ServerScriptService.Services.ProgressionService

INTERFACE CONTRACT: (modes C and E; "- N/A" otherwise)
- N/A (mode A; the boundaries for later runs are under NOTES FOR LATER RUNS)

INSTANCES CREATED: (non-script instances; "- None" if none)
- None at edit time: no UI element was missing, so no p0-s5 chunk was needed.
- At run time only, on the client, inside PlayerGui:
  - RowTemplate clones: DropGui.GearPanel.List.Row_<gearId> x11, DropGui.VenuePanel.GearChecklist.Row_<gearId> x11, DropGui.VenuePanel.UnlockList.Row_mult/Row_cap/Row_gear/Row_crowd, DropGui.StylePanel.List.Row_<glowId> x7, DropGui.StorePanel.List.Row_<Key> (none until real product ids).
  - In each gear icon ViewportFrame (GoalChip.Icon, the GearPanel rows, the checklist cells): a "Preview" clone of ReplicatedStorage.Assets.GearPreview.<id> and an "IconCamera".

ASSETS USED:
- None. No rbxassetid appears in either module; the icons are clones of the place's GearPreview models.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED: (mode B; "- N/A" otherwise)
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Both modules were written locally, then StyLua-formatted and Selene-clean (vendored stylua 2.5.2 and selene 0.29.0, the drop folder's stylua.toml and selene.toml).
  - Each was pushed in 3 execute_luau chunks with a byte count and FNV-1a prefix hash after every chunk:
    - Hud: 13374/9b341436, 25707/5257df6e, 38683/24943c42.
    - Panels: 12101/decec1b5, 23064/0b233ed0, 34570/1b2399d5.
  - Then 2 surgical edits (Hud: the TAP fade cancel; Panels: onPanelRequest typed string).
  - Final Studio Source equals the final local file:
    - Hud 38934 B / 1176 lines / 7571207f.
    - Panels 34541 B / 1039 lines / 1d2430b6.
  - script_read before the edits: Hud 1155-1168 ended "return Hud"; Panels 1025-1039 ended "return Panels"; both line 1 "--!strict".
  - After the edits, an execute_luau read-back shows line 1 "--!strict" and last lines "return Hud" (1176 lines) and "return Panels" (1039 lines).
  - After each edit the old text is absent and the new text present.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  script_grep "FireServer" still finds exactly run 3's 6 sites: ClientState x5 (1192, 1257, 1289, 1325, 1379) and BeatInput x1 (103). Neither new module fires, connects or adds a remote.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1
  script_grep "ProcessReceipt%s*=" finds only MonetizationService:464. "PurchaseFinished" in the new code is one comment line in Panels; the only connection is the server's (MonetizationService:465). Panels' Store only calls PromptGamePassPurchase / PromptProductPurchase for rows with a real id (none today).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  No server handler in this run. Every client action is an index or intent through ClientState, which checks the server's rule first (canBuyGear, canBookVenue, canSelectGlow, canUseBoost, the setting row's min..max).
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1
  No DataStore call and no profile field in this run; schema unchanged.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - Every tunable reads Balance (the 6 new keys plus Ui, Motion, Tutorial, Calibration, Stage, Headline, Meter and Economy).
  - The named constants are structural or unit facts: APPROACH_BEATS 1 (each pooled ring owns one beat), FIRST_TIER 1, CROWD_MIN_PLAYERS 2 ("another DJ"), DECIMAL_SCALE 10, ROUND_HALF 0.5, NEAREST_CLICK 0.5 (a tap counts for its nearest click).
- [x] Instances proved with search_game_tree / inspect_instance
  search_game_tree StarterPlayer.StarterPlayerScripts: Client {ClientState, Sfx, ButtonFeel, BeatInput, MusicSync, CameraRig, Notify, Hud, Panels (ModuleScript)}, DropClient (LocalScript). The new Config keys were read back from fresh clones (Balance.Ui x5, Audio.CrowdHeyEvery, Copy x4).
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  Nothing logged between the BEGIN/END markers of the three load tests, and no line came from a write. The rest of the log predates this run: an earlier play session before Hud and Panels existed ("Client.Hud is missing; skipped" etc.), and DropClient's animation-id preload notices (ISSUES #1).
- [x] Edit-mode load test against cloned config (scratch file, not in the repo)
  - Setup: a nil-parented sandbox of clones (Config, RhythmMath, DayMath, ClientState, Sfx, MusicSync, CameraRig, BeatInput, Hud, Panels) with ReplicatedStorage.Shared rewritten to the sandbox, a fake player and a fake ReplicatedStorage for attributes, and clones of DropGui, TapGui and YouTag. Both modules were required fresh; init, Hud.start and onRender ran; signals and every panel were driven; everything was destroyed afterwards.
  - Run 1 (54 checks): 53 pass:
    - rows 11/11/4/7/0; the minute-one reveal; the goal lines; the counters, GEAR and dot; LeftColumn at step 3;
    - PERFECT, combo x3, "DROP! x3", the HEADLINE banner, the Moving Day card "CLUB · ×2 👏 · gear up to LV 10 · 3 new gear";
    - every panel's texts; BOOK Active only when ready; the calibration run ending in "Tap the pad to try again"; closing clears the sink;
    - the boss swap with "DJ VOLT" / "Midnight Rush · 150 BPM".
  - The 1 miss was the TAP fade's end state. A probe proved tweens never step in the Edit datamodel (PlaybackState stays Playing, values unchanged), so it needs play mode (ISSUES #5). It also exposed a re-show race, now fixed.
  - Runs 2 (11 checks) and 3 (6 checks), after the edits: all pass. They include TAP back on mid-fade, VenueBooked closing the panel, an unknown panel name ignored, and switching away from calibration clearing the sink.
- [x] Foreman gate preview: node T-Interactive/pipeline/foreman.mjs mirror-gate on a scratch tree (the two final files plus a one-line ProcessReceipt server stub, content/assets.json, the drop selene.toml and stylua.toml)
  remote-audit 0 {handlers 0, callers 0, purchaseRegions 0}, exploit-lint 0 (E1 satisfied), content-lint 0, selene 0, stylua 0 — MIRROR GATE PASSED. Nothing was written to games/drop/src-mirror.
- [x] Kid safety
  No TextBox and no player-written text. Every label comes from Content rows and Copy. The Store is plain (name, blurb, price, BUY; none today), with no gambling look, no timers and nothing random. Invite is Roblox's own PromptGameInvite, shown only when CanSendGameInviteAsync allows it.
- [ ] Runtime behaviour in a play session
  Not run by design: this agent starts no play sessions, and the Game Master boot-checks after runs 4 and 5. Checks for that session:
  - (a) Client read: BeatRing centre = Hud.BeatRing.AbsolutePosition + AbsoluteSize/2 equals workspace.CurrentCamera:WorldToScreenPoint(character.UpperTorso.Position) within a few px, in Booth mode.
  - (b) DropClient.ModulesSkipped no longer lists Hud or Panels.
  - (c) No "Hud" or "Panels" warn in the output.

ISSUES:
#1 [LOW]: Animation ids are preloaded as plain content ids and log "Asset type does not match requested type"
Location: most likely StarterPlayer.StarterPlayerScripts.DropClient (run 3): its preload passes the Assets.Animations content-id strings to ContentProvider:PreloadAsync. Seen in this session's console from earlier play sessions.
Expected: a quiet output   Actual: 32 "ContentId: rbxassetid://<id> failed due to: Asset type does not match requested type" lines in the current log, every id an Assets.Animations id
Impact: console noise only (not from Main or a Service); it can hide a real error during a play-test
Fix: luau-scripter (fix round, run 3's file) — preload Animation instances (Instance.new("Animation") with AnimationId) or leave animations to AnimSync's LoadAnimation; never pass raw animation ids to PreloadAsync

#2 [LOW]: The LineupButton can stay at ButtonFeel's pressed scale after a HOLD
Location: StarterGui DropGui.SettingsPanel.List.LineupRow.LineupButton (Panels hides the panel while HOLD is held; ButtonFeel owns PressScale)
Expected: the button springs back on release   Actual: the release lands while the panel is hidden, so ButtonFeel never sees MouseButton1Up; PressScale stays 0.94 until the pointer next leaves the button
Impact: cosmetic
Fix: luau-scripter — ButtonFeel resets PressScale when a button becomes visible again (or on UserInputService.InputEnded); Panels must not tween PressScale itself

#3 [LOW]: "HEADLINE DROP · 1 DJs on beat" with a single active DJ
Location: ReplicatedStorage.Shared.Config.Content Copy.HeadlineBanner (run 1's wording), filled by Hud.onDrop with max(1, ActivePlayers)
Expected: singular wording for one DJ   Actual: "1 DJs"
Impact: wording only, mostly in solo play
Fix: architect / ui-designer — add a singular Copy line if wanted (Hud would pick it when count is 1)

#4 [LOW]: Choices made where the spec is silent (for the architect to confirm)
Location: Client.Hud, Client.Panels
Expected: spec wording   Actual:
  - (a) Settings reveals with the Counters, at the first Cheers: minute one shows only HYPE, the chip and the ring, and the brief names no reveal for Settings.
  - (b) GEAR stays revealed once anything was affordable. A returning player with gear on stage or at TutorialStep 3 sees it at once.
  - (c) The DROP banner holds from your drop's downbeat to its end and steps aside while the HEADLINE banner shows. The HEADLINE banner holds from the headline downbeat to its end. Both have a backstop timer: the drop's beats in seconds + Ui.CardSeconds.
  - (d) Ring placement:
    - The ring also parks on the wide-shot spot during the Lineup hold and with no booth.
    - It follows UpperTorso only once HumanoidRootPart is Anchored (placeAtDeck); R6 uses Torso.
    - The target ring pulses on tap beats only.
  - (e) Approach and ticks:
    - Each approach ring closes over the beat before its tap beat.
    - PatternTicks show an 8-beat window aligned to multiples of 8: gold for tap beats ahead, hollow for rests and passed beats.
  - (f) ComboLabel shows the tier label (x2..x4) from tier 2. ComboLost plays only when a shown combo breaks. CrowdHey counts this session's Perfects.
  - (g) GearPanel:
    - A locked row shows "At the <venue>" and its price, but no ADD.
    - A row at the cap shows "ON STAGE", with no price and no ADD.
    - A short row's ADD stays Active but dimmed, so a refused tap answers with CantAfford.
  - (h) VenuePanel and Lineup:
    - The VenuePanel closes itself on VenueBooked, so Moving Day plays in the open.
    - HOLD hides the SettingsPanel while held, so the wide shot can be seen.
  - (i) Calibration:
    - A run starts when the panel opens, and a pad tap after a run starts another.
    - A run with no counted taps shows "Tap the pad to try again".
    - Volume steppers show "Off" at 0 and the step number otherwise; the offset shows signed ms.
  - (j) The GoalChip:
    - It hides for the None goal (every gear at the Space Stage cap).
    - A tap during the first-drop goal opens nothing.
Impact: none expected
Fix: architect — confirm or amend

#5 [LOW]: Animated end states cannot be checked in Edit mode
Location: the MCP's Edit datamodel (TweenService)
Expected: an Edit-mode check sees a fade or leave finish   Actual: Edit tweens stay Playing and never step, so Visible = false after a fade (TAP hint, closing panels, leaving cards) happens only in play
Impact: none at run time
Fix: roblox-playtester — check animated end states (TapHint hidden after 8 hits, a closed panel Visible false) in a play session, not in Edit

WAITING ON AIDEN:
- pricing: already open as gate #5 (do not duplicate). StorePanel lists only Products rows with a real id, so today it shows EmptyLabel ("The shop opens soon 🎧"). When the ids arrive, BUY only prompts, and every grant stays in MonetizationService's ProcessReceipt.
- studio_ui: the place save already open (do not duplicate). One Ctrl+S in the open "music game" session also keeps Client.Hud, Client.Panels and this run's 10 Balance/Content rows; until then they exist only in the open session.

WALKTHROUGH UI MAP (steps 1-10 -> the function that satisfies each UI expectation):
- Step 1, spawn:
  - Hud.start then refresh() shows minute one: HypeMeter, GoalChip with "Next: First drop" / "Tap on the beat" and the 🎧 glyph, and BeatRing with TAP once DataState is Ready. Every other Hud element is hidden.
  - stepRing centres the ring on your DJ.
  - The Scriptable camera is CameraRig's (run 3).
- Step 2, lighting capture: refresh keeps HypeMeter Visible outside boss rows.
- Step 3, slot window: no UI.
- Step 4, first hits:
  - TapZone clicks fall through, because every Hud frame and label stays Active false; Hud never activates them.
  - onPrediction pops PERFECT or GOOD.
  - refresh reveals Counters (👏 n / 👥 n) and Settings at the first Cheers.
  - renderGoal shows "Fill the HYPE bar" after the first hit.
- Step 5, first drop:
  - refreshHype turns DROP gold while DropArmed.
  - onDrop shows "DROP! x3" on your drop's Start; stepRing keeps it above the ring, and it hides at End.
  - The PayoutCard is Notify's.
  - renderGoal moves the chip to "Next: Light Bar".
- Step 6, hologram:
  - HoloTagButton is HoloShop's (run 4).
  - renderGoal shows "Next: Light Bar" / "50 / 50 👏" with the Light Bar icon and a gold stroke.
  - refresh reveals GEAR with its dot.
- Step 7, first gear:
  - DropGui.Hud.LeftColumn.Visible = true comes from refresh: TutorialStep >= Content.TutorialSteps.FirstGear (3), applied on the next frame.
  - The panel path also works: GearButton calls requester(GearPanel), then Panels.onPanelRequest and openPanel. DropGui.GearPanel.List.Row_lightbars.BuyButton (buildGear, refreshGear) calls onBuyGear, which calls ClientState.buyGear(1).
- Step 8, headline:
  - onDrop shows HeadlineBanner from the headline's Start to its End.
  - stepRing eases the ring to (0.5, 0.62) while the camera is Wide.
  - applyYouTag turns YouTag on over your head.
- Step 9, venue with gear kept:
  - While VenueReady, refreshVenueButton turns VENUES gold and onBeat swells its stroke.
  - 9.3: DropGui.Hud.LeftColumn.VenueButton calls requester(VenuePanel), then openPanel and refreshVenue. That sets DropGui.VenuePanel.Visible = true and BookButton.Active = ClientState.canBookVenue(), which is true with VenueReady.
  - 9.4: DropGui.VenuePanel.BookButton calls onBookVenue, then ClientState.bookVenue(), which sends Venue_Book.
  - VenueBooked closes the panel through onMessage, so a later DropGui.VenuePanel.CloseButton click does nothing. In any other state, CloseButton closes the panel.
  - onSwap shows the MovingDayCard on your swap beat.
- Step 10, boss (optional):
  - DropGui.Hud.TugBar.Visible = true comes from refresh while ClientState.isBossTrack() is true (TrackKind boss, or BossActive including its Gap). The SongBar replaces CROWD.
  - stepBoss moves YouFill, VoltFill and Knot and the song fill.
  - refreshBoss writes "DJ VOLT" and "Midnight Rush · 150 BPM" ("BOSS SET · Midnight Rush" in the Gap).
  - stepTicks shows the pattern while beatHelper is on.

NOTES FOR LATER RUNS:
- Ownership held exactly as run 3 listed it:
  - Hud never writes HoloTagButton, PayoutCard, BossResultCard, FanMailCard, ToastStack or ShoutBanner.
  - Panels is the only setPanel caller.
  - Neither module tweens ButtonFeel's PressScale or sets a button's BackgroundColor3, so ButtonFeel's hover keeps working.
- ui-designer: these properties are written at run time; restyling them is overwritten:
  - GoalChip.Stroke.Color; LeftColumn.VenueButton.Stroke Color and Thickness; HypeMeter.DropTag.TextColor3.
  - ComboLabel Value/Word TextColor3; TugBar YouFill/VoltFill BackgroundColor3 and Size, and Knot.Position.
  - The approach rings' Stroke Color and Transparency and UIScale "Scale"; PatternTicks Tick<n>.BackgroundTransparency.
  - TextTransparency and Stroke.Transparency on the boost buttons, steppers, BOOK, SELECT, BUY, ADD and APPLY (dim).
  - The setting options' and toggles' TextColor3 and Stroke.Color (picked).
  - CostLabel.TextColor3; the StylePanel Swatch BackgroundColor3; the checklist Icon.ImageTransparency.
  - The Position of BeatRing, DropBanner and DesktopHint.
  - Everything else (fonts, sizes, glass, corners) is free to polish.
- Sounds played (every key is silent today):
  - Hud: ComboStep via Sfx.playComboStep(tier), ComboLost, CrowdHey.
  - Panels: PanelOpen, PanelClose, and CantAfford on a refused buy or booking.
- Lifecycle: init only binds the tree and subscribes, with no player reads and no service connections. start reads the player and connects CharacterAdded (Hud) and UserInputService.InputEnded (Panels). Both modules are therefore safe to require and init in an Edit sandbox.

TOTAL: 2 scripts, 2215 lines (plus 17 lines added inside Balance and Content)
READY FOR REVIEW
