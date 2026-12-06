<!-- Drop 2 build step 5b (2026-10-13): client part 2 (WeighIn contest beats, ContestCard, Hud marker and purse holders,
     GoalPicker ghost, PatchView ripe medal, ActionBubble water gain and #15, Stall, Satchel and RibbonsPage). luau-scripter;
     filed verbatim by the Game Master from its handback. -->
=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), build step 5b: the client, part 2 (the weigh-in additions, the result card, the HUD marker, the Ribbons tab, the small fixes)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/54-luau-scripter-client-2.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md
Mode: E cross-cutting
Task: Client part 2. WeighIn's contest beats (host line 1.4 s, place tag 2.0 s, podium hop 2.4 s, return 3.4 s). The full ContestCard. Hud's round marker, named purse holders and the chip ghost. The ripe medal, the water gain, the stall's stock left and the Ribbons tab. The last deferred Balance keys. Part 1's ISSUE #1.

All 12 task items are written. The gated copy passes the gate with 0 findings, and the n/n proof is 40/40. Every "prove in play" item was proven in play, and so were part 1's ISSUE #1 fix, all three card forms, the entry tag, the panel wait and the drop, and the marker tap. I ran four short play sessions and stopped each one.

Captures drew this time: front.ps1 restored the window, and the ceremony and re-fill frames are on disk. No human has looked at them yet. A few paths I could only check by reading; they are listed under VERIFICATION.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Client.RibbonsPage (ModuleScript, 201 lines, 7,426 bytes, djb2 3445521295)
  - What it is: the Ribbons tab's page (A10; handoff 4; decision 15).
  - init(page): sets the titles (RibbonsBest, RibbonsContest) and the ladder and rosette pictures from Portraits. It re-renders on sections Heaviest, Sold, Ribbons and Data.
  - render(), the ladder: earned rungs are ink #4a2e1a. The next rung's picture is at 0.64. Later rungs' weights are #9a8268. White's weight label is "". Gold shows a count once it reaches 2 or more.
  - render(), the rosettes: First, Second and Third read RibbonsCount "×{n}"; Entry reads RibbonsEntered "Entered ×{n}". A count of 0 shows the picture at 0.64 and the text in #9a8268.
  - render(), the Heaviest row: it appears once a pumpkin has been weighed, with the crop/mutation portrait and RibbonsHeaviest.

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Client.ContestCard (ModuleScript, 84 -> 672 lines; 2,646 -> 24,070 bytes; djb2 1165301700 -> 2359433003) [rewrite]
  - API: the stub's API is kept (noteCeremony, firstEntry, result, calls, onSecond, init). New: placeTag(rank, instant?): BillboardGui?, settleTag(tag), tagKind(rank) (1-3, else 4).
  - The card queue: each row 28 queues one card. It is due ResultAtSeconds after its row 26 if that row arrived within CEREMONY_TIE_SECONDS (3 s); otherwise 2.4 s after the result itself.
  - Waits: it waits for the moment lock (ClientState.busy). With the stall or satchel open it waits up to CardPanelWaitSeconds; after that it is dropped (releasePurse, bagPop, revealMarker).
  - Three forms:
    - Placed: CardPlaced "{place} place!", the place rosette, the Prize sound.
    - First: CardFirst, the Thanks sound.
    - Thanks: CardThanks, the Thanks sound.
    - Face, stroke and title colours are set per form.
  - Motion:
    - It slides in from X -0.5 with settle and a 0.94 -> 1 pop.
    - After SettleSeconds, 8 coins (CoinFlyCount) fly into Hud.purseIcon() if the "Contest" holder still holds the purse; the holder is released when they land. Then the rosette flies into Hud.bagButton() and calls Hud.bagPop.
    - It holds CardHoldSeconds, then its centre tweens into Hud.markerIcon()'s centre while PopScale goes to 0.2. Then it hides and calls Hud.revealMarker.
    - A full weigh-in that starts while a card shows sends the card off at once.
  - Mini podium: built from Podium.snapshot() of the same closed round. It is added beyond CardMiniPodiumBeyondStuds. On a touch screen where it would meet ActionBubble's move zone it flips to grow upward (decision 14 #1).
  - Purse holder "Contest" is taken at row 28. Hooks: CardKind and CardCount.
  - Place tag:
    - A clone of Assets.Ui.PlaceTag, adorned to the ScaleDisplay.
    - Ranks 1-3 show the medal (Disc colour by place) with PlaceSoFar. Other ranks show the entry icon with PlaceEntered.
    - Motion: SizeOffset goes from 0.4 of its home Y to its home (0, -0.5), and the Size grows from 0.85 -> 1 with settle. The PlaceTag sound plays, then one Sine float swing of SizeOffset.X: 0.03, -0.03, 0.
    - settleTag ends a running drop.
- StarterPlayer.StarterPlayerScripts.Client.Hud (ModuleScript, 419 -> 850; 13,167 -> 28,057; 2224547753 -> 501942686) [rewrite]
  - Named purse holders: holdPurse(holder), releasePurse(holder) and isHolding(holder), for Weigh, Quick and Contest. Each holder is a token that clears itself after PurseHoldMaxSeconds. The purse counts only once no holder is left.
  - layoutTop:
    - The purse, chip and marker are centred as one row from their unscaled sizes (AbsoluteSize / scale), with a gap of 10 × purse height / 50.
    - The marker is anchored at its centre (AnchorPoint 0.5, 0.5), so pops pivot in place and the card can aim at it.
    - A running move is cancelled before a new one. relayout runs only on a real resize (> 1 px).
  - Round marker, when it shows: it is hidden until the first result. It is staged at PopScale 0.01 so the card can aim at it, and revealMarker pops it on. At a join it shows if ContestEntered >= 1 (the kept counts are read once per join).
  - Round marker, what it draws:
    - The bell, the place medal, or the entry icon. MarkerPlace is 0, 1-3 or 4, with a bump on change.
    - Five pips that follow ContestRound.lanternsLit on server time, once per second (hook LanternsLit).
    - On the 4 -> 5 transition: Glow for MarkerGlowSeconds, plus a bump.
    - weighOffPulse: PulseScale 1.15, called at row 26.
  - Round marker, behaviour: a tap plays UiTap, bumps it, and starts Trail.show(Podium.viewMark(), "Podium"). It steps aside and back with the chip. It hides while the satchel shows Treats, and the row re-lays.
  - New public functions: markerIcon, revealMarker, weighOffPulse, bagPop (icon wiggle and badge bump), bagButton.
  - Chip: the Ghost (a pale fill at 0.45) and the Flag sit at goal.ghost when the ghost is more than 0.01 above the bar (Ribbon goals only).
  - The purse reveal pops from 0.01.
- StarterPlayer.StarterPlayerScripts.Client.WeighIn (ModuleScript, 825 -> 937; 27,969 -> 32,906; 1571421698 -> 3145096377) [rewrite, piece rebuild: unchanged lines are byte-identical]
  - Beats:
    - The host line moved to HostLineAtSeconds (FirstWeighIn, HostRibbon or HostBest).
    - PlaceTagAtSeconds: ContestCard.placeTag(rank). There is none on the first weigh-in or without a rank. LastPlaceTag is set by tagKind (1-3 or 4).
    - PodiumHopAtSeconds: for ranks 1-3 outside a ceremony, Podium.hopFrom(userId, copy pivot) is called. If it returns true, handOver runs: the copy and the pin are destroyed, returnSeconds becomes max(itself, ReturnAtPlacedSeconds), and LastHop is set to the rank.
  - The return loop re-reads run.returnSeconds, and the watchdog uses it too.
  - Skip: shows the tag at rest and hops at once.
  - Cleanup, the startFull failure path and hideOwnShow's delayed unhide all skip shows that Podium.ownsShow owns.
  - BANNER_FROM_X is -0.5. Purse holder "Weigh". beginFull and init reset LastPlaceTag and LastHop to 0.
  - ISSUE #1 fix (see FIXES APPLIED).
- StarterPlayer.StarterPlayerScripts.Client.WeighQueue (ModuleScript, 298 -> 297; 10,580 -> 10,641; 1796072406 -> 1110436343) [surgical]
  - The quick moment holds and releases only its own "Quick" holder (releaseIfIdle became releaseQuick).
  - Part 1's stamp medal and width rule are unchanged.
- StarterPlayer.StarterPlayerScripts.Client.GoalPicker (ModuleScript, 586 -> 592; 20,902 -> 21,234; 1995272980 -> 3175614744) [surgical]
  - Goal gains ghost.
  - The Ribbon goal's ghost equals its standing: clamp(max(growing, Heaviest) / rung, 0, 1).
  - A ghost change refreshes the chip.
- StarterPlayer.StarterPlayerScripts.Client.PatchView (ModuleScript, 591 -> 659; 20,215 -> 23,334; 3974910048 -> 2333673278) [rewrite, piece rebuild]
  - Each ripe tag gets a Details.PlaceMedal. It shows only when all of these hold: ContestEntered >= 1, the contest is not frozen (so it is hidden during a ceremony), the pumpkin is ripe, its lbs beat ContestEntryLbs, and ContestRound.rankFor(lbs, the published podium, own id) is 3 or better.
  - The Disc colour comes from Content.ContestRibbons, with a PlaceLabel.
  - It is written on change only and pops to 1.15. It refreshes every second and on sections Slots, Contest and Ribbons.
- StarterPlayer.StarterPlayerScripts.Client.ActionBubble (ModuleScript, 688 -> 738; 23,254 -> 25,179; 23484327 -> 3103787523) [rewrite, piece rebuild]
  - WaterButton.GainLabel reads Copy.WaterGain "+{lbs} lbs" when watering is ready and the gain is above 0. It is hidden while the can refills.
  - #15 clamp: after the edge clamps, a bubble that overlaps the HUD row (whichever of Purse, GoalChip and RoundMarker show) in X is pushed below the row's bottom plus EdgeMarginPx. The touch zones still win after that.
- StarterPlayer.StarterPlayerScripts.Client.Stall (ModuleScript, 459 -> 483; 14,966 -> 15,923; 2547822837 -> 938330828) [rewrite, piece rebuild]
  - A packet still in stock is tan #d9b878 with its red Band. A packet gone is ink #4a2e1a at 0.84, without the band.
  - Card.StockLeft reads StallLeft "{n} left" with the real stock left. It is hidden at 0, where Sold out takes over.
- StarterPlayer.StarterPlayerScripts.Client.Satchel (ModuleScript, 675 -> 717; 24,188 -> 25,810; 3726311006 -> 1332011498) [rewrite, piece rebuild]
  - TABS gains "Ribbons", which draws through RibbonsPage.
  - currentTab() returns the open tab, or "" while the satchel is closed.
  - A tab change marks section Panel, which drives the marker's Treats rule.
  - noteRosette() sets the Ribbons tab's Dot, or re-renders the page if that tab is open. Opening the tab clears the dot.
  - IndexPage.LooksNote is set to IndexLooksNote at init.
  - The Rows list's new Y needs no code: the designer's structure already has it at Y 0.31 with height 0.67 (checked in Edit). The canvas is still sized from the list's own content, and highlightRow scrolls by AbsolutePosition differences.
- StarterPlayer.StarterPlayerScripts.Client.Notify (ModuleScript, 324 -> 329; 10,880 -> 11,086; 4275346196 -> 2983341139) [surgical]
  - Row 26 also calls Hud.weighOffPulse().
  - Row 28 with a >= 1 calls Satchel.noteRosette().
- StarterPlayer.StarterPlayerScripts.Client.Podium (ModuleScript, 1,232 -> 1,247; 41,790 -> 42,494; 4012786499 -> 2108350307) [surgical]
  - hopFrom now returns a boolean. It returns false, taking nothing, during a ceremony or when the shown podium has no entry for that player.
- StarterPlayer.StarterPlayerScripts.FairClient (LocalScript, 231 -> 237; 8,274 -> 8,602; 162409891 -> 4197579595) [surgical]
  - RibbonsPage is required and started between Stall and Satchel, with SatchelGui.Satchel.Pages.RibbonsPage. It now starts twenty modules.
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 427 -> 439; 15,419 -> 16,408; 1922973172 -> 459288354) [surgical]
  - The 10 deferred keys (see KEYS).

Write method:
- Six execute_luau chunks (scratchpad\d2-build\c2\chunks\c2-01 .. c2-06). Each one, before writing:
  1. asserts the place IDs;
  2. checks Studio's current Source against the pristine djb2 and bytes;
  3. rebuilds the Source from Studio's own lines plus the new text;
  4. checks the result's djb2 and bytes;
  5. compile-checks it (MCP-side only; nothing runs).
- After writing, each chunk reads back the path, class, lines, bytes, djb2 and the first and last lines.
- RibbonsPage was created the same way: it first asserts the path was free.
- Locally, before the chunks: stylua --check exit 0 and selene exit 0.

REMOTES:
- Ui_Notify (RemoteEvent, server->client, payload: (row: number, a?, b?, c?, d?), unchanged): fired by the ServerScriptService services (unchanged), handled by StarterPlayer.StarterPlayerScripts.Client.Notify. Only its routing changed: row 26 also pulses the marker, and row 28 with a place also calls noteRosette.
- No remote was created or changed. The 8 client FireServer sites are textually identical; only their line numbers moved:
  - ActionBubble 358/364/370/376/382: Garden_Plant, Garden_Water, Garden_Boost, Garden_Harvest, Shop_BuySlot.
  - Satchel 147/669: Garden_Plant, Gift_Claim.
  - Stall 251: Shop_BuySeed.
- remote-audit still counts handlers 7 and callers 8.

INTERFACE CONTRACT:
- Attributes (client-written hooks; read by the playtester, computer-player and the drills):
  - MomentGui.WeighIn: LastPlaceTag (number: 0, 1-3, or 4 for the entry ribbon) and LastHop (number: 0 or 1-3), set by Client.WeighIn. Both reset to 0 at each full weigh-in and at init.
  - MomentGui.ContestCard: CardKind (string: "" | "Placed" | "Thanks" | "First") and CardCount (number of cards shown this session), set by Client.ContestCard.
  - HudGui.RoundMarker: LanternsLit (0-5) and MarkerPlace (0 = none, 1-3 = the entry's place, 4 = entered outside the top three), set by Client.Hud.
  - Workspace.ClientFx.Trail: Target (existing, set by Client.Trail). After a marker tap it is "Workspace.Map.Hub.Podium.ViewMark".
  - SatchelGui.Satchel: OpenTab (existing) can now be "Ribbons".
- Attributes (server-written, read by the client): unchanged from part 1, plus the slot's WaterGainLbs, Ripe and WeightLbs, which ClientState already exposes.
- Client module API (new or changed):
  - Hud: holdPurse, releasePurse, isHolding, markerIcon, revealMarker, weighOffPulse, bagPop, bagButton.
  - ContestCard: placeTag, settleTag, tagKind.
  - Satchel: currentTab, noteRosette.
  - Podium: hopFrom now returns a boolean.
  - RibbonsPage: init(page), render().
  - GoalPicker: Goal gains ghost.
- Config keys: see KEYS.
- Authority:
  - The server owns entries, places, prizes, coins, ribbons, rounds and ceremonies; the client only draws them.
  - The ripe medal's rank is a display estimate from the server's published podium (ContestRound.rankFor). Nothing is sent.
  - The client sends nothing new.

INSTANCES CREATED:
- None at Edit time: no GUI structure was changed, and the designer's PlaceTag, WeighStamp.Medal, PlaceMedal, RoundMarker, RibbonsPage, GainLabel and StockLeft were used as built.
- At runtime on each client:
  - one PlaceTag clone under PlayerGui per placed or entered full weigh-in, destroyed with the moment;
  - Fx.fly sprites (an existing helper) for the card's coins and rosette.
- ServerStorage.DevContestRoundSeconds (120, Studio only) was set for play sessions 2, 3 and 4 and removed after each.
  - Afterwards 0 Dev* attributes remain, across game, the services and all their descendants.
  - The 40 scripts' djb2 sum is still 610005972, the same as the inventory.

ASSETS USED:
- None. No new asset id. The only sounds and portraits used are existing rows: Balance.Audio (Prize, Thanks, PlaceTag, Coins, UiTap) and Portraits (Contest_1st..3rd, Contest_Entry, crop portraits).

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

KEYS:
- Added (B12 values; each is read):
  - Contest.ResultAtSeconds 2.4 (ContestCard:480).
  - Contest.CardHoldSeconds 4 (ContestCard:412).
  - Contest.CardPanelWaitSeconds 20 (ContestCard:437).
  - Contest.CardMiniPodiumBeyondStuds 60 (ContestCard:261).
  - Contest.PurseHoldMaxSeconds 3.5 (Hud:305, 310).
  - Contest.MarkerGlowSeconds 1.2 (Hud:543).
  - WeighIn.HostLineAtSeconds 1.4 (WeighIn:599).
  - WeighIn.PlaceTagAtSeconds 2.0 (WeighIn:607).
  - WeighIn.PodiumHopAtSeconds 2.4 (WeighIn:611).
  - WeighIn.ReturnAtPlacedSeconds 3.4 (WeighIn:547).
- No deferred key remains. Content is unchanged (825 lines, djb2 253993608).
- Static checks:
  - Balance: 146 distinct Balance.<Section>.<Key> reads across the 12 changed client modules and FairClient, all checked against a fresh require; 0 missing.
  - Content: 74 Copy keys, including the built ones (Place1-3, Tab*, RibbonsEntered/Count), all present in Content.Copy.
- New module constants carry handoff values that B12 does not list. Examples: CEREMONY_TIE_SECONDS 3, SLIDE_FROM_X -0.5, POP_FROM 0.94, LEAVE_SCALE 0.2, TAG_FROM_SHARE 0.4, TAG_POP_FROM 0.85, TAG_SWING 0.03, MARKER_PEAK 1.12, PULSE_PEAK 1.15, ROW_GAP_PX 10, MEDAL_POP_PEAK 1.15, and the Stall and RibbonsPage colours.

PLAY LOGS (client recorder; times are server time mod 1000):
- Session 1 (probe before any write; real 600 s rounds; about 5 min):
  - Decision 14 #2: with SizeOffset (0, -0.5), the tag's anchor sat at viewport y 646.3 against the display's bottom edge at 649.1, so the tag hangs under the display. No sign flip is needed.
  - A UIScale (PopScale 0.5) under the BillboardGui left the tag at 184×48, so the tag grows by its Size.
  - A UIScale pivots on its AnchorPoint, so the marker uses (0.5, 0.5).
- Session 2: walkthrough and features (DevContestRoundSeconds 120; about 19.7 min):
  - Join: round length 120, Entrants 0, Podium growers 3/2/1 with UserIds 0, ContestEntered 0, EntryLbs 0. RoundMarker.Visible false.
  - Plant: WaterGainLbs 40, and GainLabel shows "+40 lbs".
  - Water: GainLabel hidden while the RefillRing shows.
  - First harvest at 864.77 (73 lbs): rows 18, 22, 23, 25 (4, 73), 4.
    - LastPlaceTag 0 and LastHop 0: the first weigh-in is quiet.
    - The marker stayed hidden (MarkerPlace 4 underneath). The weigh-in ended at +3.02.
  - First weigh-off at 870.27 (rows 26, 27 and 28 (0, 10, 73, 1)):
    - The pulse ran.
    - At 872.69 (+2.42) the First card showed: "Your first weigh-off!" / "Thanks for entering · +10 coins", with sfx Thanks and the mini podium.
    - The coins landed at 873.58 and the purse counted 73 -> 83.
    - The card left at 877.28. The marker was staged at 877.04, then popped and bumped to 1 by 877.47, with LanternsLit 1.
    - Server: ContestEntered 1, Coins 83.
  - Stall:
    - Card_patch StockLeft "6 left", with 6 tan packets and their bands.
    - After the buy: "5 left", packet 6 is #4a2e1a at 0.84 with no band.
  - Replant, then the ghost: the chip shows Ribbon "Next ribbon: 100 lbs", Fill 0.25, Ghost 0.730 (73/100) in #4fa84a at 0.45, and the Flag at 0.730.
  - Ripe medals (seeded with entered 6, Heaviest 1000, ripe pumpkins of 126, 200 and 402 lbs): S1 "3" #e3699b, S2 "3" #e3699b, S3 "2" #2aa89c. The podium was 900/350/120 and not frozen.
  - Placed weigh-in (136 lbs, rank 3; started at 91.71):
    - The tag dropped at 93.72 (+2.01): 156×40 -> 184×48, offset -0.2 -> -0.5, medal "3rd so far", sfx PlaceTag.
    - The hop came at 94.15 (+2.44): LastHop 3, PodiumPumpkin3 is 136 lbs with my UserId, and the copy and pin are gone.
    - The tag swung (SizeOffset.X 0.030 -> 0.021).
    - The weigh-in ended at 95.12 (+3.41), and the camera was back to Custom at 95.74.
  - Results for that round and the next:
    - At 111.07 the ribbonsDot turned on. The card "3rd place!" / "+27 coins · 136 lbs Patch Pumpkin" showed at 113.48 (+2.41).
    - Result at 350.82: "2nd place!" / "+143 coins · 430 lbs Cinderella" at 353.24 (+2.42).
  - Glow on 4 -> 5: on with a bump at 98.06, off at 99.23. The same ~1.17 s on four more rounds.
  - Quiet boundary at 710.92 (no entrant): no row 26 and no pulse. The lanterns went dark at once.
  - Ribbons tab:
    - The Dot was cleared. Ladder: white "", green 100, red 250, blue 500, purple 1,000 lbs; gold is next at 0.64 with "2,000 lbs".
    - Rosettes: First ×1, Second ×0 (0.64, #9a8268), Third ×3, "Entered ×7".
    - Heaviest row: "Your heaviest: 1,000 lbs Patch Pumpkin". Index LooksNote is filled.
    - All match the attributes Firsts 1, Seconds 0, Thirds 3, Entered 7.
  - Treats tab: the marker hid and the row re-laid as two pieces (purse X -294, chip -70). After closing: purse -375, chip -151, marker 301, with 13 px gaps.
  - Skip (202 lbs, rank 3): at the press (388.92) the tag showed at rest (184×48, -0.5) and the hop ran in the same frame (LastHop 3). The camera was back to Custom at 390.06.
  - Boundary harvest at T + 0.12 (470.12):
    - Rows arrived in the order 26, 28 (3, 40, 202, 3), 18, 22, 25 (3, 255), 4 (5,100 coins).
    - The Weigh and Contest holders gave one count-up from 473.74, covering sale and prize.
    - The ceremony was running, so there was no hop. The tag dropped at +2.02, the weigh-in ended at +3.03, and the scale show was un-hidden; the re-fill took the pumpkin later, at 477.63.
    - The card showed at 474.36, after the moment lock.
  - Quick weigh-in (300 lbs seeded; 301 at harvest; entry 0):
    - Rows 18, 25 (3, 301), 4. The WeighStamp went from 112×29 to 186×48: w("301 lbs") = 83, and max(186, 94 + 83) = 186.
    - Medal visible, "3", Disc #e3699b. MarkerPlace 3 with a bump. The stamp was gone after 1.24 s.
    - Its weigh-off result showed "3rd place!" with the mini podium, from about 100 studs away.
  - The same seed again, then a walk to Podium.ViewMark (9.0 studs from the podium): card 7 showed with mini=false.
  - #15 clamp: at camera pitches of 25° and 35° (pumpkin at viewport y 193 and 0), the bubble overlapped the row in X (row 450-1201, bottom 87.4) with its top at 95.0, below the row.
  - Water gain also read "+8", "+11", "+5" and "+6 lbs" when ready.
- Session 3: the Thanks form, the entry tag and the panel wait (about 3 min):
  - Seed: entered 3, Heaviest 50, patch 103 lbs. A full weigh-in at rank 4: the tag dropped at +2.02 with the medal hidden, EntryIcon shown and "In the weigh-off". LastPlaceTag 4, LastHop 0, and the weigh-in ended at +3.03.
  - The satchel opened itself on Gift at 705.06 (the once-per-session gift pop) and stayed open.
  - Rows 26 and 28 (0, 10, 103, 1) arrived at 790.40. The holder cleared itself at 793.90 (+3.50), and the purse counted the 10 coins.
  - The card waited 15.1 s past its due time and showed when the satchel closed (807.93 -> 807.94): Thanks, "Thanks for entering!" / "+10 coins · 103 lbs Patch Pumpkin".
  - The card left at 812.51. The marker was staged at 812.31 and popped by 812.70.
- Session 4: the drop and the tap (about 3.5 min):
  - A rank 3 weigh-in: tag +2.03, hop +2.42, end +3.43.
  - The satchel was opened on Seeds at 261.82 and kept open.
  - Rows 26 and 28 (3, 40, 201, 1) arrived at 270.66, and the purse counted at 274.20.
  - The card was dropped at 294.04, 20.98 s past its due time at the next second's check. CardCount stayed 0, and the drop revealed the marker (popping, bump, 1).
  - After closing the satchel, a click on RoundMarker at 322.03: sfx UiTap, marker bump, Trail Target "Workspace.Map.Hub.Podium.ViewMark", 16 dots visible.

WALKTHROUGH (steps 1-8, DevContestRoundSeconds 120): PASS
- Step 1: as logged above.
- Step 3: GainLabel visible.
- Step 5: ContestEntryLbs 73 = Heaviest, ContestPlace 4, Entrants 1, LastPlaceTag 0 and LastHop 0. T = 1791867870.
- Step 6: StockLeft visible.
- Step 7: TutorialStep 5, then 6 after 4.08 s.
- Step 8: ContestEntered 1 at the grant (row 28 at T + 0.27). Coins went from 73 to 83 (+10). CardKind "First" at T + 2.69. RoundMarker visible with LanternsLit 1 right after the card left.
- The result came before steps 6-7, as the walkthrough allows.
- Blind-play fail checks held: no contest UI before the first weigh-in, no tag on the first weigh-in, and no marker before the first result.

CAPTURES (front.ps1 restored the window: wasIconic True -> False, foreground True; PrintWindow frames under scratchpad\d2-build\c2\frames\):
- probe2\at-1791866274101-late4ms.png: the place tag "3rd so far" hanging under the scale display (decision 14 #2).
- issue1\at-1791868233100-late4ms.png:
  - the "3rd place!" card with its mini podium (Mabel 900, Theo 350, Partydude896 212);
  - the HUD row: purse, chip with ghost and flag, and the marker with five pips.
- issue1\at-...236800: one pumpkin on the scale, the podium cleared, and the host's winners line.
- issue1\at-...237600: my pumpkin mid-arc onto place 2, the scale empty, and the tag "2nd so far".
- issue1\at-...238400: Cinderella on step 2 ("Partydude896 430 lbs") with the tag, and the purse showing "+15,050".
- placed1\ (3 frames) fired 1.9-2.5 s late because of PowerShell start-up. They show the scene after the placed weigh-in and are not used as evidence.

GATE AND N/N PROOF:
- Inventory: scratchpad\d2-build\studio-after-c2.txt, 40 rows.
  - Only the 14 rows above differ from studio-after-c1.txt.
  - All 11 server scripts and the other 15 modules are byte-identical.
  - The 40 djb2 values sum to 610005972, the same as Studio's after the last session.
- Sync into gp\src-mirror: c2\tools\sync-gp.mjs copied each of the 14 files only after its lines, bytes and djb2 matched its Studio row.
- Gate: MIRROR GATE PASSED, 40 mirrored scripts, 0 findings, 0 blocking.
  - remote-audit handlers 7, callers 8. exploit-lint and content-lint 40 files. schema-guard version 2. selene 0, stylua 0.
  - Outputs: scratchpad\d2-build\gate-c2.txt and gp\reports\last-gate.json (2026-10-13T05:27:02Z).
- mirror-from-copy into scratchpad\d2-build\mirror-input-c2: 40 Studio scripts, 40 local matches, 0 problems.
- gp\src-mirror\.mirror-manifest.json still describes the c1 mirror (count 39). The gate reads only its complete flag and counts the files on disk (40). Running write-mirror from mirror-input-c2 rewrites it.
- The repo mirror was not written. The repo working tree is clean at d4812c6.

FIXES APPLIED:
- #1 [LOW] (report 53 ISSUE #1, Game Master decision 17) StarterPlayer.StarterPlayerScripts.Client.WeighIn (onRender) and Client.Podium (hopFrom)
  - Change: WeighIn.onRender hands over (destroys the copy and pin, return at 3.4 s, LastHop) the first frame in which its own show is owned by the podium (Podium.ownsShow) with the same Lbs. hopFrom no longer takes a pumpkin during a ceremony or when the player has no listed entry.
  - VERIFIED, test setup: Harvest(3) 4.52 s into the ceremony, 430 lbs, rank 2.
  - VERIFIED, log: the re-fill took my show at 237.45, and the copy and pin were gone at 237.49 (0.04 s later; LastHop 2). The weigh-in ended at +3.42.
  - VERIFIED, frames: one pumpkin at 236.8 (on the scale), 237.6 (mid-arc, scale empty) and 238.4 (on step 2).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. Each chunk's readback row and the inventory match the out files.
- [x] Remote cross-reference (R1): no remote added or changed. The 8 FireServer sites are textually unchanged. remote-audit: 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); none exist in client or shared code. ProcessReceipt assignments in place: 1 (MonetizationService:385, untouched).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No server handler was touched, and the client sends nothing new.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4): none touched; SCHEMA_VERSION = 2.
- [x] No magic numbers outside Balance: module constants are only the handoff values listed under KEYS. No loadstring in game code (E3); the chunks' compile check runs MCP-side. No permission flag false (E2).
- [x] Instances proved:
  - no Edit-time instance;
  - IndexPage.Rows is at Y 0.31 with height 0.67, and LooksNote exists;
  - the runtime hooks were read in play;
  - 0 Dev* attributes.
- [x] get_console_output clean in all four sessions. Only these lines appeared: the Memory-mode PlayerData line, the Assistant's camera-reset notes, and its VirtualInput "hits CoreGUI" notes.
- [ ] Proven by reading only, not isolated in play:
  - The host line at 1.4 s: no hook records the chat line.
  - A result with no row 26 in the last 3 s using its own 2.4 s: every result in play arrived with its row 26.
  - The touch flip of the mini podium: PC only.
  - bagPop on a drop: my recorder watched the button's own Rotation and PressScale, not the inner icon and badge that bagPop animates.
  - The watchdog path: no run reached it.
  - The plain (unplaced) stamp width: every quick weigh-in in part 2 placed.

ISSUES:
#1 [LOW]: WaterButton's KeyHint "R" covers the start of the GainLabel on keyboard devices
Location: StarterGui.ActionGui.Bubble.Buttons.WaterButton (KeyHint ZIndex 6 over GainLabel); capture issue1\at-1791868233100-late4ms.png shows "8 LBS" with the "+" hidden.
Expected: the gain fully readable.   Actual: the key hint sits over its left end.
Impact: a cosmetic overlap on PC; the gain still reads.
Fix: ui-designer — move GainLabel clear of the KeyHint, or the KeyHint clear of it, on keyboard layouts.

NOTES FOR THE GAME MASTER, REVIEWER AND PLAYTESTER:
- In Edit, require(Balance) returned a stale table: from before Drop 2, with no Contest section. A fresh require of a clone (made and destroyed at once) returned all keys.
  - A playtester reading config in Edit should require a clone.
- After a DevHooks "Rejoin" mid-session, the marker stays hidden until the first result. This is by design: the kept counts are read once per join, and a real join with ContestEntered >= 1 shows it.
- An Assistant camera-reset artifact left the camera Scriptable from 245.23 to 390.06 in session 2. The game's next weigh-in end restored it. The cause is the MCP's camera reset, not game code.
- The harness logged "VirtualInput ... hits CoreGUI" at the satchel CloseButton positions. Every click there landed (UiClose, satchel closed).
  - The designer may want a phone check of that corner against the chat window.
- The place was not saved or published (the MCP can't). The edits live in the open Studio session.
- Work files are under scratchpad\d2-build\c2:
  - out\ = the final sources, equal to Studio;
  - orig\ = the part 1 base;
  - chunks\ = the six write chunks;
  - play\recorder.luau;
  - frames\;
  - tools\ = gen-chunks.mjs and sync-gp.mjs.

WAITING ON AIDEN:
- None

TOTAL: 14 scripts, 8,398 lines (1 created, 13 modified; the place holds 40 scripts, 19,676 lines)
READY FOR REVIEW