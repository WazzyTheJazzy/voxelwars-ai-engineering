=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build compressed into tonight (Aiden: "compress everything into tonight"), core games first (decision 81): step 3b-2, Client.GuessStand, Client.Ducklings and Client.PropLife, plus four small rulings
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/231c-luau-scripter-drop5-client-guess-ducks-props.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (A7, A8, A10, Scripts Detail, Data Flow, UI Brief, GM decisions 1-83) with reports/v2/185 (it wins where it differs: no grower in the guess, no offer that cannot start), 231a (the SHELL API), 229b/229c (GuessService, DucklingService) and 228b (the handoff)
Mode: E cross-cutting (three new client modules on 231a's shell, plus exact hunks in Balance, Content, Hud and GrowerBeds)
Task: GuessStand (the Local guess, the steelyard, the one literal Fair_Guess site, the reveal and the stake), Ducklings (hidden ducklings, peeps, followers, homecomings and parades, the nest count), PropLife (the Prop provider: Pat, Splash, Sit), and the rulings on 231a #2, #3 and #5

Outcome: all seven scripts are in Studio, written in ONE non-yielding execute_luau chunk (22:00 UTC, 25 Oct) that checked the four base hashes and the three staged texts first, compiled everything, wrote, read every Source back by bytes and djb2, and would have put every Source back and removed the new modules on any failure. It returned `INSTALL d5s3b2: PASS, one chunk, no yield`. Everything stays inert unless ReplicatedStorage FairOpen is true (closed: no offer, no duckling, no stake card, no story line). I did not save, publish, start a play session or commit. I touched no server module, FairPlay, FairCard, Client.Regatta, Config.Portraits, PlayerSchema, PlayerData, gamemaster/, the HOLD FAST place or .secrets.

A scratch mirror-gate (HEAD's mirror with my seven files laid over it, 66 files) PASSES with no finding at all: remote-audit 0 (handlers 13, callers 14: Fair_Guess's R1 is closed), exploit-lint 0, content-lint 0, schema-guard 0 (v4, hash caffd607e8eae291), Selene 0, StyLua 0.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Client.GuessStand (ModuleScript, 722 lines; 24,508 B, djb2 867084459; mirror src-mirror/StarterPlayer/StarterPlayerScripts/Client/GuessStand.luau) — Guess the Weight on the client.
  - FairPlay.register("guess", { kind = "Local", button = ButtonGuess, layout = "Guess", offerable/canStart = a guess can be made now (FairOpen, not paused, GuessOpen, no guess today and none waiting, the remote there), begin, finish }). Rebase 185: no offer that cannot start, so after a guess the bubble no longer offers Guess (ISSUES #3).
  - The panel (GameGui.Panel.Guess): Question "How heavy is this {crop}?" from GuessCrop; HintLabel RibbonsHeaviest from Heaviest/HeaviestCrop (hidden until something is weighed); the brass weight at TravelFrom + (TravelTo - TravelFrom) x lbs / 2000 from Guess.StartNotch; drag on the Weight or the beam (pointer x, clamped, snapped to 10 lbs); A/D, the D-pad and the left stick (ContextActionService at high priority, bound only while the panel shows); -10/+10 held repeat after Guess.RepeatDelaySeconds every Guess.RepeatEverySeconds; LbsLabel "{lbs} lbs" with a bump; UiTap every Guess.TickEveryLbs crossed; StatusLabel GuessHowTo, then LineGuessed.
  - Guess: the literal site `Remotes.Fair_Guess:FireServer(notch)` at line 342 (the remote found with FindFirstChild, never waited for), Buy, the button "Guessed" (new Copy.GuessSent) and dimmed. When GuessDay turns to today with a GuessRevealAt, FairPlay.showResult({ kind = "Guessed", mark = "420 lbs", best = "Revealed at the weigh-off in 6:10", again = false }), rewritten each second; Done or Leave ends it (FairPlay's). A guess not taken within Fair.StartWaitSeconds brings the button back with a wiggle.
  - The reveal: Notify.register("GuessReveal") keeps row 35 (a guess lbs, b true lbs, c band, d punched) until ClientState.busy() is false, then floats GuessReveal / GuessRevealExact over the guesser for Ui.NoticeSeconds (ISSUES #2), and within Guess.FlipWithinStuds of the stake folds the "?" (Size.X to 0, leave), unfolds RevealLabel (pop) and counts "402 lbs" up with WeighTick; then GoalDone for a punch, or PennantFlap and PennantBell for a pennant's band.
  - The stake: Assets.Ui.StakeGui cloned onto Map.FestivalField.GuessStand.Stake at init; Enabled for the guesser only: "Waiting" ("?") while the own guess on the pumpkin on show waits, "Revealed" (the weight) after a reveal here on that pumpkin's day, else off. Hook StakeState on the clone. The true weight comes only in row 35, so a rejoin after a reveal shows no weight.
- StarterPlayer.StarterPlayerScripts.Client.Ducklings (ModuleScript, 669 lines; 21,684 B, djb2 1060544826; mirror src-mirror/StarterPlayer/StarterPlayerScripts/Client/Ducklings.luau) — Lost Ducklings on the client; it only draws.
  - The local player's hidden ducklings: an Assets.Games.Duckling clone at each of today's spots (DuckSpot1..5 -> the DuckSpot mark's SpotIndex) not in DucksFound; one pooled Assets.Ui.DuckPeep per hidden duckling (Adornee the spot), within Ducks.PeepStuds every Ducks.PeepEverySeconds: pop, hold Ducks.PeepHoldSeconds, leave, DucklingPeep at the spot (rollOff PeepStuds).
  - Followers for every player within Fair.ParadeWithinStuds (their own DucksFound and not DucksHome): Ducks.FollowGapStuds apart along a breadcrumb path, facing their heading, a waddle of Ducks.WaddleDegrees every Ducks.WaddleSeconds while the leader moves, a hop while the leader is airborne, and a wait while the leader's FairRound is not "" (a game's edge). A leader first seen shows its line with no hop. One BulkMoveTo per frame.
  - A find (the mask, then row 36): the hidden duckling hops into line over Motion.SettleSeconds (DuckHop burst), DuckJoin, DuckCount "1 of 5" floats over it.
  - A homecoming (the home mask, then row 37): each follower hops to the MotherDuck in a Ducks.HomeHopSeconds arc and fades out; CountryQuack, WaterSplash 8 and PondRipple at the mother once per homecoming (keyed day:mask); a parade (b = 1) floats DuckParade over the nest with Claps and Confetti 12 once per homecoming however often row 37 repeats.
  - The nest sign: NestBox's SignGui.CountLabel (FairCardService's clone) <- Text.NestCount with the own home count and Ducks.Count, on this client's copy.
  - A new DuckDay clears everything; closing hides everything. No keepsake (S6 cut). Hook Ducklings (count drawn) on Workspace.ClientFx.Games.
- StarterPlayer.StarterPlayerScripts.Client.PropLife (ModuleScript, 342 lines; 11,211 B, djb2 374542412; mirror src-mirror/StarterPlayer/StarterPlayerScripts/Client/PropLife.luau) — the props that answer back; no remote, grants nothing.
  - ActionBubble.addProvider: the nearest ready PropReaction (Cow, Pond) or SitSpot mark within Ui.PromptDistanceStuds, while FairOpen, not busy and not seated; view { label = ButtonPat / ButtonSplash / ButtonSit, glyph = "Pat" / "Splash" / "Sit" }, prompt = the mark's ReactPrompt or SitPrompt, clearStuds = the prop's half-width from its model's extents (cow 2.25 in the test; a seat its part's), mode "Prop".
  - Pat: CountryMoo at the anchor (silent until a licensed row exists) and CountrysideLife.react(cow, "Cow", the player) when that hook exists. Splash: WaterSplash 12, CountryQuack and Water at the anchor, and react(nest box, "Pond", anchor). Each answers once per Prop.ReactCooldownSeconds. Scarecrows within Prop.HatTipStuds: react(model, "Scarecrow", player) at most once per Prop.HatTipEverySeconds. CountrysideLife has no react hook yet (ISSUES #1), so Pat and Splash are their sound and FX and the hats stay still.
  - Sit: Humanoid:MoveTo the mark; within Prop.SitReachStuds the root is held each frame on the mark's pose Prop.SitRootLiftStuds up with Humanoid.Sit; a jump, a move after Prop.SitGraceSeconds, a walk not arriving within Prop.SitWalkSeconds or the fair closing stands it up. Hook PropSeated (SitGroup, "" standing) on Workspace.ClientFx.Games. No Ride (S3 cut).

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 995 -> 1021 lines; 47,581 B djb2 1023199401 -> 48,924 B djb2 3007394514) — the header names step 3b-2's rows; Guess.RepeatDelaySeconds 0.4, RepeatEverySeconds 0.08, TickEveryLbs 100, StickDeadzone 0.5, RevealFloatStuds 3; Ducks.PeepHoldSeconds 1.2, JoinHopStuds 0.6, WaddleDegrees 6, WaddleSeconds 0.5, HomeHopSeconds 0.5 (handoff 228b 2.3, 6-8); Prop.SitReachStuds 2, SitRootLiftStuds 1.5, SitGraceSeconds 0.3, SitWalkSeconds 3; each block commented. LiveEnabled stays false. [surgical: 4 hunks]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 3,228 -> 3,231 lines; 119,166 B djb2 1868097763 -> 119,485 B djb2 957293220) — ruling #2: the regatta row's reachStuds 30 -> 60 (every lane's exit, 5-55 studs from the anchor, can start Again; FairRoundService reads it on the server); Copy.GuessSent "Guessed"; the header names both. Content's uniqueness asserts and FairRules' config check hold. [surgical: 3 hunks]
- StarterPlayer.StarterPlayerScripts.Client.Hud (ModuleScript, 1,472 -> 1,474 lines; 53,704 B djb2 3035400074 -> 53,812 B djb2 2868903747) — ruling #3: the chip's "done" beat skips GoalDone when goal.kind is "FairCard"; FairCard's own full-card GoalDone stays, so a full card chimes once. [surgical: 1 hunk]
- StarterPlayer.StarterPlayerScripts.Client.GrowerBeds (ModuleScript, 646 -> 676 lines; 23,653 B djb2 1456831618 -> 24,834 B djb2 3829529427) — ruling #5 (217 F1): writeStory(giant) sets Panel.StoryLabel.Text = ClientState.copy(person.story) and Visible = Text ~= "" while FairOpen (empty and hidden otherwise); build calls it, and onSecond rewrites every giant's story when FairOpen changes. Header and two constants. [surgical: 6 hunks]
- Ruling #4 (the purse at commit): nothing, as told (Drop 5.1).
- Line counts are Source-split counts. All seven start with `--!strict`, end with one newline and hold no CR.

REMOTES:
- Fair_Guess (RemoteEvent, client->server, payload: notch, a whole 0..Guess.MaxNotch; the server takes lbs = notch x 10) fired by StarterPlayer.StarterPlayerScripts.Client.GuessStand:342 `Remotes.Fair_Guess:FireServer(notch)` (on a Guess tap, while a guess can be made), handled by ServerScriptService.Services.GuessService (onGuess). This closes the last R1 (scratch remote-audit: 0 findings).
- Ui_Notify (RemoteEvent, server->client, numbers only) rows 35 GuessReveal -> GuessStand, 36 DuckFound and 37 DucksHome -> Ducklings, through Notify.register (231a's routing, unchanged).
- Ducklings and PropLife fire nothing (the server finds ducklings by distance; props and sitting are client-only).

INTERFACE CONTRACT:
- Attributes read (server-owned, absent = closed):
  - ReplicatedStorage: FairOpen, FairDay, FairPaused (FairCardService); GuessCrop, GuessOpen, GuessDayShown (GuessService); DuckDay, DuckSpot1..5 (DucklingService).
  - Player: GuessDay, GuessRevealAt (GuessService); DucksFound, DucksHome (DucklingService, the local player's and other players'); FairRound (FairRoundService: other leaders' wait at a game's edge); Heaviest, HeaviestCrop (GardenService).
  - Marks: DuckSpot (SpotIndex), DuckHome, GameSign GameId "ducks" (its SignGui.CountLabel), PropReaction (ReactKind), SitSpot (SitGroup), CountryMover MoverKind "Scarecrow"; Map.FestivalField.GuessStand.Stake; Map.Countryside.Near.DuckPond.MotherDuck.
- Client test hooks (one writer each): the Stake's StakeGui clone StakeState ("", Waiting, Revealed) by GuessStand; Workspace.ClientFx.Games Ducklings (count) by Ducklings and PropSeated by PropLife.
- Config keys: Balance.Guess.RepeatDelaySeconds = 0.4, RepeatEverySeconds = 0.08, TickEveryLbs = 100, StickDeadzone = 0.5, RevealFloatStuds = 3; Balance.Ducks.PeepHoldSeconds = 1.2, JoinHopStuds = 0.6, WaddleDegrees = 6, WaddleSeconds = 0.5, HomeHopSeconds = 0.5; Balance.Prop.SitReachStuds = 2, SitRootLiftStuds = 1.5, SitGraceSeconds = 0.3, SitWalkSeconds = 3; Content.FairGames regatta reachStuds = 60; Content.Copy.GuessSent = "Guessed". Existing keys read: Guess.*, Ducks.*, Prop.*, Fair.StartWaitSeconds/BellAfterFlapSeconds/ResultTickSeconds/ParadeWithinStuds, Motion.*, Ui.NoticeSeconds/PromptDistanceStuds, Text.NestCount, Copy GuessQuestion/GuessLbs/GuessHowTo/LineGuessed/StakeLbs/GuessReveal/GuessRevealExact/RibbonsHeaviest/ButtonGuess/DuckCount/DuckParade/ButtonPat/ButtonSplash/ButtonSit, Audio rows Buy/UiTap/WeighTick/GoalDone/PennantFlap/PennantBell/DuckJoin/DucklingPeep/CountryQuack/Water/Claps (CountryMoo absent: silent).
- Authority: the server owns the pumpkin, its weight and size, whether a guess is taken, the reveal and its band, the day's spots, every find and homecoming, the full days and the parades. The client sends one notch and nothing else; Ducklings and PropLife send nothing and change no saved value.
- Require graph (no cycle): GuessStand -> ClientState, FairPlay, Fx, Notify, Sfx; Ducklings -> ClientState, Fx, Notify, Sfx; PropLife -> ActionBubble, ClientState, CountrysideLife, Fx, Sfx. None of them is required by anything but FairClient's optionalModule.

INSTANCES CREATED:
- StarterPlayer.StarterPlayerScripts.Client.GuessStand, .Ducklings, .PropLife (ModuleScripts above). Nothing else in the DataModel.
- At runtime on each client only: the StakeGui clone under the Stake; Workspace.ClientFx.Games.Ducklings (Folder) with duckling and DuckPeep clones.

ASSETS USED:
- None new. The sounds are existing verified Balance.Audio rows (DucklingPeep and DuckJoin are CountryQuack's verified take, still UNHEARD: 231a #8).

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (relative to T-Interactive/games/giant-pumpkin/; unchanged, SCHEMA_VERSION 4; this step saves nothing)

FIXES APPLIED:
- #2 (231a) [MEDIUM] ReplicatedStorage.Shared.Config.Content — the regatta's reachStuds 30 -> 60 — VERIFIED: read back (119,485 B djb2 957293220); a fresh-Shared require gives FairGames[3].reachStuds == 60 and Content's asserts hold.
- #3 (231a) [LOW] StarterPlayer.StarterPlayerScripts.Client.Hud — GoalDone skipped in the "done" beat for kind "FairCard" — VERIFIED: the text holds `if goal.kind ~= "FairCard" then` once and `Sfx.play("GoalDone")` once; the clone requires with its API.
- #5 (231a) [LOW] StarterPlayer.StarterPlayerScripts.Client.GrowerBeds — StoryLabel from the grower's story while FairOpen — VERIFIED: read back (24,834 B djb2 3829529427); writeStory called from build and on a FairOpen change; the clone requires with its API.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - The install read every Source back by bytes and djb2. A census then showed all seven at the bytes, djb2 and line counts above, each `--!strict` first.
  - script_read, the last 20 lines: GuessStand 702-722 ends `renderStake()` / `end` / `return GuessStand`; Ducklings 649-669 ends `Players.PlayerRemoving:Connect(dropLeader)` / `end` / `return Ducklings`; PropLife 322-342 ends `PropLife.onSecond(0)` / `end` / `return PropLife`; Balance 1001-1021 (the Prop block with the four Sit rows) ends `return deepFreeze(Balance)`; Content 3211-3231 ends `FairInputIndex = FairInputIndex,` / `})`; Hud 1454-1474 ends `return Hud`; GrowerBeds 656-676 ends `return GrowerBeds`.
- [x] Remote cross-reference (R1): GuessStand:342 is Fair_Guess's one code caller with GuessService's payload (one whole notch). script_grep `Fair_Guess:FireServer%(` finds line 342 and line 15 (the header comment, which the gate strips). Scratch mirror-gate remote-audit: 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService, untouched). This step prompts nothing.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No server handler is added; Fair_Guess's (GuessService) already does all of it. The client's notch is validated by the server; the client also clamps it to 0..Guess.MaxNotch.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 4. No DataStore call; exploit-lint 0.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). The new tunables are Balance rows; the named locals are handoff visuals (LBS_BUMP 1.08, SENT_DIM 0.3, the burst counts 8/12/12) and protocol facts, each commented. script_grep `loadstring`: no match.
- [x] Instances proved with search_game_tree / inspect_instance: the census lists 66 scripts with the three new ModuleScripts under Client; the Stake has no children in Edit (the clone is runtime); no RS attribute; no AgentHelpers; IsEdit true; the staging (_G.__d5s3b2) cleared.
- [x] get_console_output clean (or: 0 lines from this step). The console's lines predate my run (AssistantCommand errors, 231a's Verify231a lines, PlayerData's v5 profile note).
- [x] script_grep `[^%.%w_:]wait%(`, `[^%.%w_]spawn%(`, `loadstring`, `TODO`: no match anywhere.
- [x] Lint: StyLua 2.5.2 --check clean and Selene 0 errors / 0 warnings / 0 parse errors on the seven texts (the game's stylua.toml and selene.toml); the scratch mirror-gate (66 files) PASSES with every gate at 0.
- [x] Sandboxed requires with fresh Shared clones (231a #6): 74 pass, 2 FAIL. Both failures were the check's own expectation ("exactly one Fair_Guess:FireServer( in the text"): the header comment names the site too; the code has exactly one (line 342). Balance's new rows, Content (reach 60, GuessSent, Messages 37, the Copy keys, NestCount, MessageIndex 35-37, Tags), FairRules loading, and GuessStand, Ducklings, PropLife, Hud and GrowerBeds each requiring beside stub siblings with their API.
- [x] Behaviour in 231a's fake world (its harness infrastructure; GUIs, assets and marks unparented clones; fake services, clock and scheduler; nothing in the DataModel changes), on the written Sources:
  - Run 1: 70 pass, 2 FAIL. Both were the fake player lacking Parent (Ducklings drops a leader whose Parent is not Players, as a real leaving Player's is), so the follower vanished; with the fake fixed, run 2 (GuessStand and Ducklings again): 53 pass, 0 FAIL. PropLife's 16 checks passed in run 1.
  - GuessStand: no offer while closed, paused or without Fair_Guess; the offer "Guess" / "Today: a punch"; the Local mode with no Fair_Start; the Guess layout; "How heavy is this Lumina?"; "Your heaviest: 320 lbs Lumina"; "500 lbs" with the weight at 0.27; D +10, hold-repeat to 530, release; the stick; A down to 490 with one UiTap at the 500 crossing; the stake "Waiting" once GuessDay/GuessRevealAt arrive; Leave ends the mode with no Fair_Leave and unbinds the steps; no offer after the guess; row 35 waits for a "Punch" moment, then the flip, the count to "402 lbs", WeighTick and GoalDone; the stake keeps the weight that day, goes off on the next pumpkin and when closed; no warnings.
  - Ducklings: nothing while closed; five hidden ducklings and five peeps at the day's spots; the hook; "0 of 5 home today"; a peep with DucklingPeep; a find with DuckJoin and "1 of 5"; the follower in line about 2 studs behind the walking player; the homecoming splash once and the parade once over three row-37s; the follower hops home and fades; "1 of 5 home today"; a new day hides five again; closing clears all; no warnings.
  - PropLife: no offer closed; the cow's Pat offer (glyph Pat, its ReactPrompt, clearStuds 2.25); CountryMoo asked; the cooldown and its end; the bench's Sit offer (clearStuds 3); MoveTo the seat; no offer while walking; seated with PropSeated "FieldBench1"; held on the pose 1.5 up; a move stands up; no offer once closed; no warnings.
- [x] Rollback proved: out\restore.luau's dry run returned `RESTORE DRY RUN, nothing written: Balance -> 47581 B djb2 1023199401 | Content -> 119166 B djb2 1868097763 | Hud -> 53704 B djb2 3035400074 | GrowerBeds -> 23653 B djb2 1456831618 | GuessStand -> removed | Ducklings -> removed | PropLife -> removed`.
- [ ] The type check (Script Analysis)
  Not readable through the MCP (231a #7); Selene, StyLua and the compiles are clean.
- [ ] Runtime behaviour in a play session
  Not run (Edit only, as told; the GM's play checks come next). Untestable in Edit: the drag's pointer math (unparented GUIs have no AbsoluteSize), the GuessButton tap itself (Activated cannot be fired from a sandbox), the real sit pose height, and DuckPeep/float legibility (ISSUES #5).

ROLLBACK:
- Set line 1 of out\restore.luau to `local DRY_RUN = false` and run it: it refuses unless all seven are this step's bytes, rebuilds the four bases by the reverse hunks (checked against the base hashes), writes them, destroys the three modules. Remove 3b-1's Client.Regatta separately if it must go too.
- The other way back: the four files at HEAD (0fba586's src-mirror) and deleting the three modules. Same bytes.
- Chunk files (C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0f8eab21-8a65-4353-814e-054003be0777\scratchpad\s231c\; src\ holds the seven final texts, base\ the four bases, tools\ the generators):

  | File | Bytes | djb2 |
  |---|---|---|
  | out\stage-1-GuessStand.luau | 18,510 | 417942276 |
  | out\stage-2-GuessStand.luau | 7,404 | 2997817821 |
  | out\stage-3-Ducklings.luau | 18,498 | 560424947 |
  | out\stage-4-Ducklings.luau | 4,577 | 3376597868 |
  | out\stage-5-PropLife.luau | 12,054 | 3515861756 |
  | out\install.luau | 9,135 | 3903656217 |
  | out\restore.luau | 7,865 | 1507221434 |
  | out\sandbox.luau | 13,777 | 2158425728 |
  | out\clear.luau | 120 | 1516790045 |
  | tools\hunks.json | 6,595 | 2898222084 |

  The install as run also refused if any of the four was open in a script editor (ScriptEditorService:FindScriptDocument); out\install.luau lacks that guard. out\test-3b2.luau is the behavioural harness (231a's infrastructure plus sections G, H2 and P).

STATE LEFT:
- Studio: Edit only; 66 scripts, djb2 sum 140,122,418,510. My seven are at the bytes above. No staging in _G, no attribute written, no AgentHelpers, no test instance. I did not save or publish (the MCP cannot). The place is safe to publish: the fair is closed on live servers (Fair.LiveEnabled false), and every new path waits for FairOpen.
- The census differs from HEAD's mirror plus my seven (140,599,202,252) by exactly one script I did not touch: ServerScriptService.Services.FairCardService is 39,498 B djb2 2852232710 live against 39,407 B djb2 3329016452 at HEAD (ISSUES #4).
- Repo: only this report. The next mirror should show three new files and four changed ones at the bytes above, plus the FairCardService change and whatever 3b-1 writes.

ISSUES:
#1 [MEDIUM]: CountrysideLife has no react hook, so Pat, Splash and the hat tips do not animate
Location: StarterPlayer.StarterPlayerScripts.Client.CountrysideLife (no `react`); Client.PropLife react()
Expected: the blueprint's Script Modifications give CountrysideLife `react(model, kind, towards)`: a cow turns its head to the player and nods, the pond's ducks scatter Prop.ScatterStuds and regroup, a scarecrow tips its hat.   Actual: no step built it (231a and 3b's lists did not include CountrysideLife), and it is outside my write list tonight. PropLife calls the hook only when it exists.
Impact: Pat plays nothing audible yet (CountryMoo has no take) and nothing moves; Splash shows WaterSplash with CountryQuack and Water; the hats stay still. Nothing breaks.
Fix: luau-scripter (a follow-up, the GM's call) — one CountrysideLife hunk adding `CountrysideLife.react(model: Instance, kind: string, towards: Vector3)` for "Cow" (the Head joint's turn and nod), "Pond" (the Duck movers' scatter) and "Scarecrow" (the Hat joint's tip), starting a mover that is not animating for its duration. PropLife needs no change.

#2 [MEDIUM]: the guess's reveal is a float over the guesser, not the calm notice card
Location: Client.GuessStand playReveal (Fx.float); Client.Notify (row 35 goes only to registered handlers; its notice() is local)
Expected: A7: "A notice card for you alone: It weighed 402 lbs. You guessed 420: 18 lbs off. Very close!"   Actual: Notify exposes no notice entry, so the sentence floats over the character (the 260 x 44 px FloatText) for Ui.NoticeSeconds; near the cart the stake flips too.
Impact: the ~60-character sentence will be small and may wrap or clip in the float; the stake and the punch card still carry the result.
Fix: luau-scripter — export Notify's existing `notice(text, image)` as `Notify.notice` (one hunk) and call it from GuessStand.playReveal in place of the float; or the GM accepts the float tonight. The ui-designer may also widen FloatText.

#3 [LOW]: no Guess offer after a guess, so the bubble's waiting lines are unused
Location: Client.GuessStand canGuessNow (offerable and canStart)
Expected: rebase 185: no offer that cannot start (a held "Guess" would mask Rosie's and Bert's Say hello on their lanes 6-8.5 studs away all day).   Actual: as ruled. LineGuessed and LineGuessTomorrow show nowhere in the bubble; the waiting shows on the stake (the guesser's "?"), the result card right after guessing, and FairCard's tile.
Impact: none functional; a guesser who comes back sees no bubble, only the "?" card.
Fix: architect or GM — if wanted, offerable true with canStart false while a guess waits (FairPlay wiggles the tap) and a line() giving LineGuessed or LineGuessTomorrow; a two-line change in GuessStand.

#4 [LOW]: FairCardService changed in Studio during this run, not by me
Location: ServerScriptService.Services.FairCardService
Expected: HEAD's mirror bytes (39,407 B djb2 3329016452), as at my first census (sum 135,017,438,503).   Actual: 39,498 B djb2 2852232710 at my verify (+91 B).
Impact: none on my work; the next mirror and review should account for it.
Fix: Game Master — confirm whose write it was (another step's fix) before mirroring.

#5 [LOW]: what only a play session can prove
Location: Client.GuessStand (pointerNotch, sendGuess), Client.PropLife (poseOf), Client.Ducklings (peeps, floats)
Expected: the drag follows the pointer; the Guess tap sends; the sitter's hips rest on the bench; the peep and the count float read well.   Actual: unparented GUIs have no AbsoluteSize, GuiButton.Activated cannot be fired from a sandbox, and the fake humanoid has no rig.
Impact: possible offsets: the drag's x against the beam (CoreUISafeInsets), and Prop.SitRootLiftStuds (1.5) may seat a little high or low.
Fix: Game Master's play check — FairTest "start" (or E at the GuessAnchor) opens the guess; PlayerGui.GameGui.Panel.Guess.PlusButton, MinusButton and GuessButton are clickable by instance path; tune Prop.SitRootLiftStuds (a Balance row) by eye.

#6 [LOW]: the Luau type check was not run
Location: the seven scripts (--!strict)
Expected: Script Analysis clean.   Actual: not readable through the MCP.
Impact: a type warning would only show in Script Analysis.
Fix: Game Master — a glance when a human is at the machine.

WAITING ON AIDEN:
- None. This step adds no product, price, paid random item, trading or live change; Fair.LiveEnabled stays false.

TOTAL: 7 scripts, 8,135 lines (1,733 in the new GuessStand 722, Ducklings 669 and PropLife 342; the four changed scripts total 6,402 lines, 61 of them added; 304,458 B)
READY FOR REVIEW
