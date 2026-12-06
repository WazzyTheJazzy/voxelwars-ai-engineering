=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 1 (one-shot folder mode), build step 4 (client half)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/11-luau-scripter-client.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2.md + architecture.md (v1); wiring per reports/v2/09-experience-handoff.md (sections 0-11)
Mode: E cross-cutting
Task: build the v2 client half (FairClient + 15 Client modules) on the experience-designer GUIs, remove StarterGui.GardenGui, make the Balance/Content edits, boot and play-test it

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.FairClient (LocalScript, 209 lines) — the client boot: waits for the game, config, the 8 remotes and the five ScreenGuis; makes Workspace.ClientFx (Proxies, Trail, Weigh, Pool); inits the 15 modules in B9 order (each pcall-guarded, test hook ModulesStarted); owns the one render-step dispatcher and the one once-per-server-second Heartbeat dispatcher; runs the frame steps on Heartbeat when no render step has fired for 0.5 s
- StarterPlayer.StarterPlayerScripts.Client.ClientState (ModuleScript, 657 lines) — read model: typed getters over the server's attributes, deferred section flush, the server's rules mirrored (canPlant/canWater/canBoost/canWeigh/canBuySlot, reach), moment lock, one-panel rule, clocks, copy/fill/format helpers, the RemoteSet
- StarterPlayer.StarterPlayerScripts.Client.Sfx (ModuleScript, 234 lines) — sound kit: per-key 2D pools, 4 SoundGroups, 6 pooled 3D spots, loops, trims, pitch jitter, min gaps, preload
- StarterPlayer.StarterPlayerScripts.Client.Fx (ModuleScript, 431 lines) — motion tokens, emitter bursts/attachments from Assets.Fx, screen flyers, pooled FloatText, Fx.hop, Fx.fadeLift (handoff 11.2)
- StarterPlayer.StarterPlayerScripts.Client.Trail (ModuleScript, 241 lines) — the sparkle trail (Pathfinding, straight-line fallback), hook Target
- StarterPlayer.StarterPlayerScripts.Client.FairLife (ModuleScript, 465 lines) — NPC names, idle/wave/cheer/point tracks, DisplayBubble lines, host greet/welcome-back/come-back beats, keeper beats, fairgoers watch and cheer, bunting, lanterns, leaves, ambience
- StarterPlayer.StarterPlayerScripts.Client.PatchView (ModuleScript, 747 lines) — binds the own patch; local pumpkin proxies (server model hidden locally); plant/water/boost/grow/ripe/unlock beats; plot invites; the next-plot sign glow + PlotSparkle; tags' compact/WaterDrop bits; spawn view and arrival
- StarterPlayer.StarterPlayerScripts.Client.ActionBubble (ModuleScript, 687 lines) — the action bubble: focus (nearest own slot in range, tie-break growing before buying, tapped slot with walk, else the stall), mode buttons, placement clear of touch zones, only the focused slot's prompts enabled, E/R/F routing, tap-in-world
- StarterPlayer.StarterPlayerScripts.Client.WeighIn (ModuleScript, 837 lines) — the weigh-in: fact buffering, full/quick decision and queue, flight, camera (Scriptable, back to Custom on every exit), ScaleCount count-up with ticks, ribbon pin, banners, plaque, confetti, coin flight, skip, every client's landing beat
- StarterPlayer.StarterPlayerScripts.Client.Stall (ModuleScript, 458 lines) — stall board: cards, stock dots, dimmed prices, sold out, restock refresh, cart road, counter crates rarest-first with hop, moon hint, ShopPrompt opening
- StarterPlayer.StarterPlayerScripts.Client.Satchel (ModuleScript, 662 lines) — the satchel: Seeds (plant/view mode), Index (28 cards + festival), Treats (prompt only), Gift (claim, once-per-session pop)
- StarterPlayer.StarterPlayerScripts.Client.GoalPicker (ModuleScript, 494 lines) — goal candidates, pick/hold/done lines, chip tap, come-back beat, onboarding trail (steps 0, 3, 4); hooks GoalKind/GoalProgress/GoalTarget
- StarterPlayer.StarterPlayerScripts.Client.Hud (ModuleScript, 412 lines) — purse (hidden until the first coins, exact-total count, held during moments), goal chip drawing and step-aside, seed bag
- StarterPlayer.StarterPlayerScripts.Client.SeedCart (ModuleScript, 268 lines) — the seed cart and pony from server time and NextRestockAt (RouteIndex order), phases Parked/Approach/Unload/Leave (hook Phase), crates, wheels, dust, restock beat
- StarterPlayer.StarterPlayerScripts.Client.Notify (ModuleScript, 308 lines) — the one Ui_Notify listener (v1 validation), placeholder fill, routing, welcome-back buffering, NoticeCard queue, WaitingCard
- StarterPlayer.StarterPlayerScripts.Client.ButtonFeel (ModuleScript, 126 lines) — hover/press feel for every button of the five ScreenGuis and their clones (v1 UIAnimations as one module)

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 366 -> 363 lines) — Visual.RosetteTopStuds 8 -> 4.5; WeighIn.CameraBaseStuds 16 -> 0 and CameraPerDiameterStuds 1.5 -> 0.5 (Game Master); Audio.Boost row added; Audio annotated `{ [string]: AudioRow }`; retired Audio.HarvestChimeId and Ui.ToastSeconds, HarvestCardSeconds, ShoutSeconds, ComeBackCueSeconds; header and Audio comments updated [rewrite: whole Source replaced only after asserting the Studio source still hashed 321331478 / 11318 bytes]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 698 -> 700 lines) — Copy.ButtonTreat = "+1 Plot", Copy.CardNew = "{crop}!" (Game Master) [surgical]

SCRIPTS REMOVED:
- StarterGui.GardenGui (ScreenGui) with StarterGui.GardenGui.GardenController (LocalScript, 2,022 lines) and StarterGui.GardenGui.UIAnimations (LocalScript, 115 lines) — the v1 client, retired by this build. Before the destroy, both sources were asserted identical to the committed mirror (djb2 2427659865 / 66,890 bytes and 3684237162 / 4,415 bytes, T-Interactive/games/giant-pumpkin/src-mirror/StarterGui/GardenGui/). The ScreenGui's UI tree is not in git; published v39 holds it.

REMOTES:
- Garden_Plant (RemoteEvent, client->server, payload: slotIndex 1-5, cropIndex into Content.Crops) fired by StarterPlayer.StarterPlayerScripts.Client.ActionBubble:342 (one seed kind) and StarterPlayer.StarterPlayerScripts.Client.Satchel:140 (Seeds tab), handled by ServerScriptService.Services.GardenService (onPlant)
- Garden_Water (RemoteEvent, client->server, payload: slotIndex) fired by StarterPlayer.StarterPlayerScripts.Client.ActionBubble:348 (WaterButton, WaterPrompt R), handled by ServerScriptService.Services.GardenService (onWater)
- Garden_Boost (RemoteEvent, client->server, payload: slotIndex) fired by StarterPlayer.StarterPlayerScripts.Client.ActionBubble:354 (BoostButton, BoostPrompt F), handled by ServerScriptService.Services.GardenService (onBoost)
- Garden_Harvest (RemoteEvent, client->server, payload: slotIndex) fired by StarterPlayer.StarterPlayerScripts.Client.ActionBubble:360 (WeighButton, ActionPrompt E on a ripe pumpkin), handled by ServerScriptService.Services.GardenService (onHarvest)
- Shop_BuySlot (RemoteEvent, client->server, payload: none) fired by StarterPlayer.StarterPlayerScripts.Client.ActionBubble:366 (NewPlotButton, ActionPrompt E on the next plot), handled by ServerScriptService.Services.ShopService (onBuySlot)
- Shop_BuySeed (RemoteEvent, client->server, payload: cropIndex into Content.Crops) fired by StarterPlayer.StarterPlayerScripts.Client.Stall:238 (card BuyButton), handled by ServerScriptService.Services.ShopService (onBuySeed)
- Gift_Claim (RemoteEvent, client->server, payload: none) fired by StarterPlayer.StarterPlayerScripts.Client.Satchel:619 (GiftPage.ClaimButton), handled by ServerScriptService.Services.ShopService (onGiftClaim)
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex, a?, b?, c?, d?, displayName? on Shout rows only) fired by ServerScriptService.Services.GardenService / ShopService / PlayerData, handled by StarterPlayer.StarterPlayerScripts.Client.Notify:305 (index in range, a-d nil or finite, DisplayName string only on Shout* rows, else dropped)
- Payloads are identical to v1. Every call site is a literal `Remotes.<Name>:FireServer(...)` (Remotes = ClientState.Remotes). Purchases: Satchel:247/249 only call PromptGamePassPurchase/PromptProductPurchase (pcall); no client code connects to any purchase-finished signal.

INTERFACE CONTRACT:
- Attributes the client writes (client-local test hooks, never read by gameplay): FairClient.ModulesStarted (number); ActionGui.Bubble SlotIndex (number), Mode (string); HudGui.GoalChip GoalKind (string), GoalProgress (number 0-100), GoalTarget (string | number); SatchelGui.Satchel OpenTab (string), PlantSlot (number); StallGui.Stall Restocking (boolean); MomentGui.WeighIn MomentKind ("Full" | "Quick" | ""), MomentCount (number), LastRibbons (number); Workspace.ClientFx.Trail Target (string); Workspace.Map.FairPaths.SeedCart Phase (string, local); FairNpc models LastLineKey (string, local); Proxy_S<n> AwayGainLbs (number)
- Attributes the client reads (server-owned): player DataState, PatchIndex, Coins, Heaviest, PumpkinsSold, GrowTokens, TutorialStep, SlotsUnlocked, GiftReady, GiftTile, ShopWindowSeen, Seeds_<id>, ShopBought_<id>, Idx_<id>_<column>, Pass_<Key>; slot models Unlocked, Crop, WeightLbs, Ripe, WaterReadyAt, InstantGrows, SlotIndex, PatchIndex; ReplicatedStorage ShopWindow, NextRestockAt, Stock_<id>, Price_<Key>; ScaleShow models LandAt, OwnerUserId; FairNpc Role; CartRoute parts RouteIndex (world-builder)
- Config keys: Balance.Visual.RosetteTopStuds = 4.5; Balance.WeighIn.CameraBaseStuds = 0; Balance.WeighIn.CameraPerDiameterStuds = 0.5; Balance.Audio.Boost = { id = 9116394876, volume = 0.4, speed = 1.15, regionEnd = 1.0, looped = false }; Balance.Audio typed `{ [string]: AudioRow }`; retired: Balance.Audio.HarvestChimeId, Balance.Ui.ToastSeconds, Balance.Ui.HarvestCardSeconds, Balance.Ui.ShoutSeconds, Balance.Ui.ComeBackCueSeconds (script_grep: only GardenController and Balance referenced them); Content.Copy.ButtonTreat = "+1 Plot"; Content.Copy.CardNew = "{crop}!"
- Authority: the server owns every outcome, weight, coin, price, stock, unlock, gift, ribbon, mutation and tutorial step. The client sends only a slot index and/or a Content.Crops index. Its rule mirrors only decide which buttons show, and it shows a result only when the server's attribute or notify arrives.

INSTANCES CREATED:
- StarterPlayer.StarterPlayerScripts.Client (Folder) — holds the 15 ModuleScripts
- Runtime only, client-local, never in the saved place: Workspace.ClientFx (Folder: Proxies, Trail, Weigh, Pool), SoundService.FairSfx (SoundGroups Ui/Moments/World/Ambience + pooled Sounds), Workspace.Terrain.FairSfxSpot1-6 (Attachments) and Fx burst pools on Terrain
- Removed: StarterGui.GardenGui (see SCRIPTS REMOVED)

ASSETS USED:
- None new. No rbxassetid literal in any client script. Every id comes from config and is already in content/assets.json "verified": Balance.Audio rows (Boost reuses Moon's 9116394876), Balance.NpcAnimations 507766388 / 507770239 / 507770677 / 507770453 (Roblox's default R15 Idle/Wave/Cheer/Point, first used by this client), Config.Portraits images.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A: no server script changed; the wiring proved no server bug. This build resolves the server half's report issues #1 (RosetteTopStuds, now 4.5) and #4 (interim v1 toasts; GardenController removed, Notify routes rows 18-24).

AMBIGUITIES RESOLVED:
- Handoff 11.2 (run 2), adopted: PriceSign Glow pulses BackgroundTransparency 0 to 0.45 on the float token; PlotSparkle sits at local (0, 0, -0.6) on the sign; the unlock lift is a local clone rising 3 studs over 0.4 s while the part and every painted piece fade (Fx.fadeLift), plus a 20-particle PlotSparkle at the sign; crate pictures hop Position Y 0.5 to 0.44 and back (Fx.hop), never Size.
- Cart crates: the handoff says the "cart load" crop portraits. The next window's stock is the server's (ShopSecrets) until the restock, so crates show seed bags on the approach, this window's stock rarest-first during the 8 s unload (hop on the Restock notify), and nothing on the way home.
- Bubble focus tie-break (new, from the play test): the spawn stands exactly between Slot1 and Slot2 (5.4 studs each), and v1-style nearest-wins picked the 300-coin plot. Within 1 stud, an own plot to plant or tend beats a plot or pass to buy, then the lower slot.
- Render-stall fallback (new): FairClient runs the frame steps on Heartbeat when no render step fired for 0.5 s (a minimized client, or a Studio viewport nobody draws). It never runs while rendering.
- Timer-based hides (new): the satchel, stall, bubble, step-aside chip and "+N" gain label hide after the leave duration on a token-checked task.delay, not on Tween.Completed. Same timing in production; they no longer stay visible where tweens stall. A panel reopened mid-close restores its scale.
- Purse text is always exact (new, a production bug found in play): the label was left on the template's sample "4,860" until a count tween stepped, so the first weigh-in showed "4,860" for about 0.5 s. It is now set to 0 at init, set at once on every change, and set to the exact total when the count's time is up. The chip's sample goal text and bar are blanked until the first goal.
- WeighIn.ShowWaitSeconds is the moment-lock tail: nothing new starts until a full moment ends plus 0.5 s.
- Presentational numbers from the handoff (pixels, degrees, shares, pulse ranges) are named, commented module constants; tunables stay in Balance (v1 precedent).
- Gift TodayLabel: the gift's own line when ready, Copy.GiftTomorrow otherwise. NotSaved notice portrait: Items.SeedBag (handoff open question 5).
- StallMoonHint: once per visit, under the first stocked moon card's name, restored on close. The stall closes by CloseButton, another panel or a moment; walking away leaves it open (walkthrough step 6).
- Module split vs the B9 sketch: world taps and prompt routing live in ActionBubble, welcome-back buffering in Notify, the shop-rule mirrors in Stall.
- The skip hint is evaluated at LandAt (PumpkinsSold publishes after the harvest notifies). PurchaseThanks: a coin bag reveals the purse, other products pop the bag. IndexNew highlights that Index row the next time the page shows. The come-back beat waits for the player within 40 studs of the own ArrivalPoint. Welcome back is the host at the own gate's HostMark with HostWelcomeBack.
- Button pictures from Portraits: WaterButton WateringCan_Tin, BoostButton Product_InstantGrow, NewPlotButton Pass_ExtraSlot + Coin, StallButton and FindSeedsButton SeedBag, TreatButton Pass_ExtraSlot.
- Game Master decisions applied as given: ButtonTreat "+1 Plot", CardNew "{crop}!", the Boost row, RosetteTopStuds 4.5, camera 0 / 0.5, CartRoute ordered by RouteIndex (never by name), all prompts Style Custom with the bubble and stall bubble as their face.

BOOT AND PLAY TESTS (three short sessions; reports 07 and 10 confirmed present by Glob before each start; play stopped after each, Studio in Edit):
- Boot: FairClient ModulesStarted = 15 in every session; DataState Ready about 1.5 s after join; HudGui/ActionGui/MomentGui/SatchelGui/StallGui present; GardenGui absent. Console clean apart from the server's "PlayerData: mode Memory" line (and, in session 2, the error of one of my own probe commands). The shipped GardenService loads: patch assigned, slot attributes live, harvests paid, no "Out of local registers".
- Environment: Studio's viewport is not rendering (client RenderStepped 0/s, ViewportSize 1x1). Keyboard input from user_keyboard_input never reached UserInputService, ProximityPromptService showed and triggered no prompt (E and InputHoldBegin/End both tried), and TweenService did not step (a 0.3 s tween still at 0 after 0.8 s). The loop was therefore driven by firing the remotes with ActionBubble's exact payloads from the client datamodel; every client reaction below is the real code answering the server.
- HUD at spawn: purse hidden (0 coins), chip FirstRibbon "Your first ribbon", bag badge 1, onboarding trail to Patch1.Slot1, host greeting (HostWelcome at the gate).
- Bubble at Patch1.Slot1: SlotIndex 1, Mode EmptyPlot, PlantButton only; only Slot1's ActionPrompt enabled (Style Custom). In session 3 this holds at the spawn point itself after the tie-break.
- Plant: Crop patch, TutorialStep 1, seed spent; Proxy_S1 drawn, server model P1_S1 hidden locally (LocalTransparencyModifier 1); bubble switched to Pumpkin with WaterButton; WaterPrompt on, ActionPrompt off.
- Water: +37 lbs, WaterReadyAt +57.6 s, TutorialStep 2, the watering can shown, the RefillRing showing.
- Ripe at 69 lbs: glow ring and RipeHalo, proxy sway, WeighButton with glow, ActionPrompt on.
- Weigh (full first weigh-in): MomentKind Full, camera Scriptable, skip button; ScaleCount overlay counting 32 then 75 lbs; RibbonPin at 2.0 s; purse revealed at 2.4 s; MomentKind "" at 3.0 s; camera Custom by 4.3 s; TutorialStep 3. Session 3 repeat after the fixes: purse label "210" = Coins 210, gain label cleared, chip back.
- Stall: walking to the CustomerMark at step 3 auto-opened it (bubble Mode Stall). It showed 4 stocked cards with buy buttons and the rest Sold out, and 4 counter crates with crop portraits. Buy patch: Seeds_patch 1, Coins 75 -> 55, TutorialStep 4, stock dots 5 of 6, trail back to Slot1.
- Replant: TutorialStep 5 at +0.1 s, 6 at +4.1 s. Chip then picked an Index goal (Idx_patch_frosted, 25%).
- Second weigh-in, 83 lbs, a personal best: full moment with Plaque "Personal best!", host HostBest, camera back to Custom.
- Restock: the keeper's KeeperCart line fired, then the cart's Leave phase with empty crates, moving by BulkMoveTo.
- People: Hattie Marrow (host) and Pip Furrow (keeper) named; idle tracks on all six NPCs; KeeperHello on approach.
- Satchel: 7 Index rows, "1 of 28 found", patch plain card 75 lbs; Treats show 3 owned passes plus 4 products with Price_ prices; gift tile 1 ready with the tab dot. In session 3 the gift pop opened it on Gift; arriving at the stall at step 3 opened the stall and closed the satchel (Visible false, OpenTab "").
- Walking 15 studs off the stall closed the bubble and left no slot prompt enabled.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. All 18 written sources hash identical (djb2 + bytes) to the gated local copies; every write chunk began with the place guard assert and refused to write on a hash mismatch; script_read tails of FairClient and WeighIn; 16 of 16 client scripts start with --!strict
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). remote-audit: 7 handlers, 8 call sites, 0 findings; Ui_Notify has the one client listener
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService:385, untouched; the client has no purchase-finished handler at all)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). Server handlers are unchanged (server half, accepted); the client's Ui_Notify listener validates index range, finite numbers and the Shout-only string
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1 (unchanged; the client has no DataStore code)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). Tunables in Balance; handoff presentation numbers are named module constants (see AMBIGUITIES RESOLVED)
- [x] Instances proved with search_game_tree / inspect_instance: an execute_luau inventory shows Client (Folder) with 15 ModuleScripts and FairClient (LocalScript, Enabled); StarterGui holds only the five new ScreenGuis and no scripts; no temporary instance remains (the require-test folder and probes are gone)
- [x] get_console_output clean (final session: only the server's "PlayerData: mode Memory" line)
- [x] Foreman mirror-gate on a scratch copy of the game folder (32 scripts, every Studio script): PASSED, 0 findings (remote-audit, exploit-lint, content-lint, schema-guard, Selene, StyLua). The game's own src-mirror was not touched
- [x] Edit-mode require of fresh clones of all 15 modules: every module loads and exposes its API (re-run for the run-2 patch); the final sources started 15 of 15 in play session 3
- [ ] Strict type-check of the 16 client scripts
  Not machine-checked: the repo vendors no luau-analyze/luau-lsp, and Studio's Script Analysis is not readable through the MCP. The scripts compiled and ran in all three sessions with no error.

ISSUES:
#1 [MEDIUM]: Real input and tweens could not be exercised in this Studio
Location: Studio session 03036d08 (place 94361761899405), client datamodel
Expected: E/R/F prompts, bubble buttons, world taps and tween motion running in a play session   Actual: the viewport does not render (RenderStepped 0/s, ViewportSize 1x1); keyboard input never reaches UserInputService, ProximityPromptService shows no prompt, TweenService does not step
Impact: the prompt routing (ActionBubble PromptTriggered), button and tap paths and every pop/slide/pulse are unseen in-engine; logic and server answers were verified through the remotes
Fix: Game Master — once Aiden brings the Studio window forward (no computer-use), run the computer-player walkthrough with real input (E at Slot1, the bubble's buttons, the stall's CloseButton) and capture screens for experience-designer look mode

#2 [LOW]: Five modules exceed the ~600-line guide
Location: Client.WeighIn 837, Client.PatchView 747, Client.ActionBubble 687, Client.Satchel 662, Client.ClientState 657
Expected: about 600 lines or fewer   Actual: as listed; the other 10 modules and FairClient are under
Impact: none at runtime; longer reviews
Fix: architect — if wanted, name two more modules for Drop 2 (for example WeighQueue for WeighIn's fact buffer and quick path, PlotSigns for PatchView's invites, glow and unlock lift); the GM's 15-module list was kept

#3 [LOW]: The gift pop can open the satchel during onboarding step 3
Location: Client.Satchel onSecond (A4: session >= Gift.PopMinSessionSeconds 60, PumpkinsSold >= 1, idle >= 3 s)
Expected: the first session's step 3 sends the player to the stall   Actual: standing still 3 s after the first weigh-in pops the gift satchel; reaching the stall then closes it (one-panel rule), as seen in session 3
Impact: a moment of competing guidance for a brand-new player
Fix: architect — accept, or hold the pop until TutorialStep 6 in a player's first session (one condition in Satchel.onSecond)

#4 [LOW]: Cart crates' unload pictures and welcome back not seen live
Location: Client.SeedCart (Phase Unload), Client.Notify / PatchView.floatAway (WelcomeBack)
Expected: crop portraits on CartCrate1-3 during the 8 s unload; "+N lbs while you were away" floats after a rejoin   Actual: the restock fell between two probes (KeeperCart and the Leave phase were seen); welcome back needs a rejoin with offline growth
Impact: unverified in-engine (code paths reviewed)
Fix: roblox-playtester — watch Workspace.Map.FairPaths.SeedCart at NextRestockAt (Phase "Unload", CartCrate1-3.CrateGui.Enabled true with crop images); drill welcome back with ServerStorage.DevHooks "Rejoin" and a seeded profile away >= 300 s

WAITING ON AIDEN:
- studio_ui: Studio's viewport is not rendering (RenderStepped 0/s), so no real-input play test or capture is possible; please bring the Studio window to the front when convenient (no computer-use requested). Same ask as experience-designer run 2.
- live_publish: this client half is unpublished work in the live game's Studio (Public v39); only your Alt+P publishes it, after the Game Master's quality gate.
- pricing: (carried from the server half, unchanged here) the Treats page shows the three coin bags' word-form blurbs from Products ("+3,000 coins" and so on); keep them or revert to the glyph form.

TOTAL: 18 scripts, 8,299 lines (16 created, 7,236 lines; 2 modified, 1,063 lines); 2 v1 scripts removed
READY FOR REVIEW
