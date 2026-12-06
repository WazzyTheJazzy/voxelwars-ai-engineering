=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 VFX build step 3 review, HALF A: shared and server (PREPARED, NOT APPLIED)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s11-step3-a.md (not written by me; the Game Master files this text verbatim)
Architecture: reports/v1/roblox-architect-slice11-vfx.md + reports/v1/experience-designer-s11-step2.md (HANDOFF, ISSUES #1-#7) + world/43f_file_fx.luau as built; prep: reports/v1/luau-scripter-s11-step3-prep.md
Task: review scratch s11-step3/new/ against orig/ (= src-mirror at 8f33b4ae) for apply steps 1-9: Theme, MetaConfig, Net, CosFx (new), Wear, WardrobeRules, KitArt, CosFxService (new), Main
Scope: MEDIUM — 2 new scripts read in full (CosFx 674 + CosFxService 547 = 1221 lines); 7 modified scripts reviewed as complete diffs (+472 lines: Theme +78, MetaConfig +92, Net +8, Wear +41, WardrobeRules +14, KitArt +224, Main +15), each with the functions and tables its hunks touch and its tail; 22 integration points checked. Out of scope: the half-B client files (CosmeticFx and WardrobeStage read only for the remote contract and the kill-window ledger).
Completeness: every new script read to its last line (`return CosFx`, `return CosFxService`). GAP (deliberate): the untouched bodies of Theme, MetaConfig, Wear, WardrobeRules, KitArt and Main were not re-read beyond each hunk's context. They are byte-identical to the reviewed base: Studio's djb2 for all 7 equals summary.json `before` (Theme 80986/1710031355, MetaConfig 116600/2384904828, Net 4937/4239559536, Wear 25870/1486922534, WardrobeRules 33824/3729675930, KitArt 18385/799815528, Main 8414/3011824103). The new/ hashes equal summary.json `after`.
Play session: none (get_studio_state: Edit only). DevPlayLock nil, no AgentHelpers, 147 scripts. I made 5 read-only execute_luau calls and no writes.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (scratch gate on gate/new, 152 scripts, totals clean)
- Spot-check: I reran `foreman.mjs mirror-gate` on a copy of gate/new (review-s11a/gate-new). It passed with 152 scripts and remote-audit at handlers 28 and callers 53, the base numbers. The 9 half-A files in the gate copy are byte-equal to new/. The repo is unmodified.
- Control: gate/ctl's R1 HIGH at CosFxService.luau:461 is the planted `Net.Get("KillFx_Play").OnServerEvent:Connect(...)`, and new/ has no such line. The gate does flag a server handler on the new remote, so its PASS on new/ means something.
- StyLua and Selene: clean in the prep (calc/), and clean again on my two fixed copies.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

Proven copies of both fixes are in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-s11a\:
- new\CosFxService.luau: 18560 bytes, djb2 249251842, 548 lines, ends `return CosFxService`. Was 18380 / 2904968662 / 547.
- new\CosFx.luau: 22632 bytes, djb2 2649558527, 675 lines, ends `return CosFx`. Was 22525 / 2884313707 / 674.
- edits\CosFxService.json and edits\CosFx.json: exact-string lists against s11-step3/new/, unique at each turn (make_fixes.mjs asserts this). Both files are creates (steps 4 and 8), so accepting a fix means using the fixed file as the create content.
- Checks on the fixed copies: StyLua --check exit 0; Selene 0 errors, 0 warnings, 0 parse errors (the game's configs); `--!strict` on line 1; LF only. A mirror-gate run with both overlaid (gate_fixed.mjs → gate-fixed) passes: 152 scripts, totals clean.
- Read-back digests with both fixes (digest_fixed.mjs; it reproduces the prep's base and steps 1-3 exactly):
  - base 2384208247; after 1: 728584294; after 2: 1666977466; after 3: 575763795;
  - after 4: 486801032; after 5: 2754342177; after 6: 626936948; after 7: 1908453642; after 8: 3480008114; after 9: 761454927;
  - after 10: 2748460602; after 11: 1401984242; after 12: 2416931611; after 13: 408857214; after 14: 601058913;
  - after 15: 282516482; after 16: 2087114284; after 17: 2646554521.
  - The header of calc/readback-hash.luau would need these values.
- Both fixes are LOW and optional. Taking or deferring them does not change the verdict.

#1 [LOW]: The server's kill-effect window ends ClearPad earlier than the client's hold
Location: game.ServerScriptService.Server.Services.CosFxService:286-288 (killDecision send) and header lines 26-30   (mirror: ServerScriptService/Server/Services/CosFxService.luau:287)
Expected: the server sends to a recipient only while it has fewer than KillFx.MaxPlaying (2) effects playing, by the same measure the client uses.   Actual:
- The server window is `now + FxSeconds`.
- Controllers.CosmeticFx keeps each shot in its cap ledger until `receive time + FxSeconds + ClearPad` (CosmeticFx.luau:660 `Ends = now + budget.Seconds + COS_FX.ClearPad`; activeShots counts until endShot).
- So for 0.2 s plus network latency, the server sees a free slot that the client still counts, sends, and the client drops the send as "Cap".
Impact: cosmetic only. In a busy fight a kill effect the server sent and logged sometimes does not play, and CosFxService.Debug().sent over-counts what clients showed. Nothing unsafe: the client cap is the real guard. With the fix the server's window still ends before the client's, never after, so the server never holds back an effect the client could play.
Fix: luau-scripter — add ClearPad to the window and say so in the header (or use review-s11a\new\CosFxService.luau). The half-B reviewer may prefer the mirror fix: count a shot only until Ends - ClearPad.
Current code:
```lua
	A recipient is a player of that match whose root is within range: for a kill, one with fewer than KillFx.MaxPlaying
	of its kill effects still inside their template's FxSeconds; for a win, the nearest eligible winner's effect, or its
	own when it is one (each gets at most one). A winner is eligible when it is in e.winners, a present player still
	alive in the match (AnimationCues' rule), with an owned Equipped.WinFx whose template resolves and
	RateLimiter.Allow(winner, "WinFx_Play").
```
```lua
			local windows = killWindows[recipient] or {}
			table.insert(windows, now + seconds)
			killWindows[recipient] = windows
```
Replacement code (paste as-is):
```lua
	A recipient is a player of that match whose root is within range: for a kill, one with fewer than KillFx.MaxPlaying
	of its kill effects still inside their template's FxSeconds plus ClearPad (as long as the client holds one); for a
	win, the nearest eligible winner's effect, or its own when it is one (each gets at most one). A winner is eligible
	when it is in e.winners, a present player still alive in the match (AnimationCues' rule), with an owned
	Equipped.WinFx whose template resolves and RateLimiter.Allow(winner, "WinFx_Play").
```
```lua
		local remote = killRemote
		if remote and Participant.IsPlayer(recipient) then
			remote:FireClient(recipient, index, spot)
			sent.KillFx += 1
			local windows = killWindows[recipient] or {}
			-- Controllers.CosmeticFx holds a kill effect until FxSeconds + ClearPad after it arrives; so does this window
			table.insert(windows, now + seconds + COS_FX.ClearPad)
			killWindows[recipient] = windows
			remember({
				kind = KILL_SLOT,
				index = index,
				to = (recipient :: Player).UserId,
				spot = spot,
				host = nil,
				at = now,
			})
		end
```

#2 [LOW]: CosFx's glow check borrows the trail-width tolerance
Location: game.ReplicatedStorage.Shared.CosFx:76 and :539 (templateFaults)   (mirror: ReplicatedStorage/Shared/CosFx.luau:539)
Expected: each constant is named for what it measures.   Actual: the LightEmission limit compares against `WIDTH_TOLERANCE`, which the file declares as "studs: world/48 E6's trail tolerance". The value 0.001 is right; the name and comment are wrong for this use.
Impact: none at run time. A later change to the width tolerance would silently move the glow rule too.
Fix: luau-scripter — add a GLOW_TOLERANCE constant and use it in the LightEmission comparison (or use review-s11a\new\CosFx.luau).
Current code:
```lua
local WIDTH_TOLERANCE = 0.001 -- studs: world/48 E6's trail tolerance
```
```lua
		if light and glow and light > glow + WIDTH_TOLERANCE then
```
Replacement code (paste as-is):
```lua
local WIDTH_TOLERANCE = 0.001 -- studs: world/48 E6's trail tolerance
local GLOW_TOLERANCE = 0.001 -- LightEmission: how far over its GlowStep an emitter, trail or beam may read
```
```lua
		if light and glow and light > glow + GLOW_TOLERANCE then
```

KID SAFETY:
- Paid grants: no purchase path touched in half A. Paid grants stay only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService (unchanged). The added lines contain no MarketplaceService, Prompt*Purchase, PurchaseFinished, DataStore or ProcessReceipt.
- ProcessReceipt count: 1 assignment, in ReceiptService (mirror grep), unchanged.
- PolicyService: not applicable. All 21 new rows have Crates = NONE, InIndex = false and no price, so there is no paid random item and no trading. Slice 12's pools will need PolicyGate plus odds, and the questionnaire.
- Free text between players: none. Half A adds no TextBox and sends no text. Copy.ItemFx is a server-authored format string.
- Client-supplied amount/reward/position/outcome: none.
  - KillFx_Play and WinFx_Play are server-to-client only. Nothing in new/ or the mirror connects OnServerEvent to them, so a client FireServer reaches nothing (remote-audit handlers 28, unchanged; the planted control fails).
  - Locker_Equip is the unchanged handler: Guard (rate, present, loaded, hub), SLOT_SET from Meta.Slots, IsId, `row.Slot == slot`, owned or Free.
  - Flashes: Validate caps FxFlashes at 3. The real maximum is 2.8 (Static Crackle). Thunderclap flashes once, at most 2 at a time per recipient on the server, and the client caps it too.

VERIFIED CORRECT:
- Security:
  - DecideKill runs, in order:
    - KitAssets.Enabled ("off");
    - match.Mode.HideKiller ("hidekiller", the same field AnimationCues reads);
    - killer is a present Player (Participant.IsPlayer and IsPresent; bots and nil killers give "notplayer");
    - killer is not the victim ("self");
    - Equipped.KillFx read from the server profile: the row exists, its Slot is KillFx and Owned.Cosmetics[id] is true ("noitem");
    - CosFx.Template resolves ("notemplate");
    - the shared RateLimiter.Allow(killer, "KillFx_Play") with the gated gap 0.5 ("gap");
    - the server raycast spot. A void death uses lastHit within Config.KillCreditWindow, else "nospot". I confirmed that void kills come from CharacterService.Kill (Health = 0) and fire no Damage event, so lastHit stays the last real hit.
  - Recipients are match.Players that are Players, present, InMatch and have a root within 120 studs, with fewer than 2 playing.
  - WinFx eligibility: in e.winners, present Player, Humanoid.Health > 0 and match:IsAlive (the AnimationCues rule), owned Equipped.WinFx with a template, and RateLimiter.Allow(winner, "WinFx_Play") with gap 5. Each candidate gets its own effect, else the nearest eligible winner's within 120, at most one. Team wins with several winners give A<A and C<nearest. Bot winners are skipped.
  - Payloads are a server-made index into CosFx.Order plus a server spot or Model. The client checks the same shape: integer in 1..#Order, finite spot under MaxSpotMagnitude (CosmeticFx onKill).
  - Positions are server reads of character roots. A player's own root is client-simulated, so an exploiting victim could only move where its own death's cosmetic plays.
  - The Studio-only API (_Break, _TestDeath, _TestEnd, _ClearFixture, CosFx._SetQuota) asserts Config.IsStudio.
- Data:
  - StatsService is untouched (schema v3; S2 quiet). normalize and defaultProfile iterate META.Slots, so Equipped.KillFx, Aura and WinFx are derived exactly like Outfit: "" when unowned or the wrong slot.
  - mirror writes Cos_KillFx, Cos_Aura and Cos_WinFx from Meta.Slots.
  - No DataStore code was added.
  - Ask 53 widens and stays Aiden's.
- Memory and lifecycle:
  - lastHit and killWindows are cleared on Participant.OnRemoving, which fires for leaving players and released bots (BotService.Release → FireRemoving). lastHit is also cleared on each Death.
  - killWindows is pruned and bounded by MaxPlaying. The Debug log is bounded by DebugLog (20). Fixtures live only inside withFixtures.
  - Init is idempotent (`initialized`). No yield in any MatchEvents listener (Read, Raycast and FireClient only), and each listener runs in MatchEvents' pcall.
- Live safety, every prefix of the apply order (live: Theme.KitArt, Theme.Wardrobe and KitAssets.Enabled() all false):
  - After 1, Theme: data only, inside the deep-frozen literal. No code iterates Theme.Fx keys (RewardFx reads FX.<name> only). The switch lines are untouched, and world/48 E2 counts only those lines.
  - After 2, MetaConfig: every addition sits inside `if Theme.KitArt.Enabled`. The only ungated change is two optional type fields. Gaps is typed `{ [string]: number }`, so the inserts are strict-clean. The Rows/List loop is still last. The 26 template keys, the 8 ItemFx wear rows and the 5 trails' colours match the manifests.
  - After 3, Net: gated, so live has today's 41 remotes. In Edit, Remotes is absent, as expected.
  - After 4, CosFx: nothing requires it yet, and it loads cleanly anyway.
  - After 5, Wear: this is the one hard edge, and it is real. Wear's `Shared:WaitForChild("CosFx")` would yield forever without CosFx, and CosmeticService requires Wear, so Main's boot would stall. No prefix produces that state.
    - CosFx at load reads only Config.Meta.Cosmetics, Theme.Fx.Cos (present from step 1) and Theme.KitArt.Attributes, plus three Enum items. I proved Grid2x2, Grid4x4 and Grid8x8 resolve in Studio.
    - It creates no instance, makes no connection and never yields.
    - No require cycle: Config → MetaConfig → Theme, and KitAssets → Theme.
  - After 6, WardrobeRules: a new function only.
  - After 7, KitArt: required only by Main (gated) and the Studio harnesses. Its new module-level read is Theme.Fx.Cos.StandInTexture, present from step 1.
  - After 8, CosFxService: nothing requires it until step 9.
  - After 9, Main: gated, FindFirstChild plus pcall.
  - Other publish hazards checked, none found:
    - no code enumerates ReplicatedStorage.Shared or Assets.Fx children (HubFx, RewardFx, ChestCutscene and WardrobeStage look up by name);
    - Assets.Fx.Cos exists only at run time, made by KitArt.Init (gated);
    - ServerStorage.KitArt.Fx is server-only;
    - the rollback order Wear → CosFx → Theme is correct.
- Templates against the code (read-only chunks in Studio that require no game module, re-implementing KitArt.fxFaults with its commonFaults Fx branch, and CosFx.templateFaults with SceneSum):
  - 34 of 34 templates, 80 emitters, 10 Trails (all Enabled), 0 stand-ins.
  - fxFaults reports 0 problems. Every attribute seen is on the allow-lists: Folder 13 keys including FxFlashes on all 34; Attachment Parent 24, Orbit* 4, Stream 1; emitter Shape 31, ShapeSize 31, Aspect 1, Flash 8, Card 16, Animated 8; Beam Fade and FadeSeconds.
  - Every FxLive, FxQuiet, FxLow and FxLowQuiet equals TemplateLive within 0.011.
  - The CosFx rules all hold: Card 1 on each KillFx, Aura and WinFx; Animated 1 on each Mythic row and item and none below; LightEmission at or under GlowStep; every EmitCount ≤ 40 and every effect's live total ≤ 40; FxFlashes ≤ 3; trail gap, TextureLength (4W) and Lifetime per rarity; TrailA and TrailB have no children.
  - Scene sums equal the spec: Hub 108.22/120 and 39.18/60; Room 89.87/120 and 46.45/60; MatchFight 68.24/80 and 24.12/40; MatchWin 60/80 and 35/40.
  - So KitArt.Validate's Fx family and CosFx.Validate() should both report 0, and C130 Templates is no longer broken by the Fx folder once step 7 lands.
- Wear.AttachTrail's template branch runs only when CosFx.Template returns a KitSlot DropTrail folder. It clones TrailA and TrailB as CosmeticTrailA and CosmeticTrailB (the names CosmeticService.clearWorn removes) and the Trail as Cosmetic_Trail, rewires Attachment0 and Attachment1, and never clones Stream. Otherwise it builds today's flat ribbon. Worn().Trail gains Width (1.6 flat) and Texture ("" flat) on both sides.
- CosFx pure rules:
  - Order is cached from COS.List order, which is identical on server and client (same MetaConfig, same IS_STUDIO-derived switch). No code mutates COS.List or an Order result.
  - IndexOf and IdAt type-check, and NaN, inf and fractions return nil.
  - Budget defaults to 0. Quota uses the Studio override first and never writes into frozen Theme.
  - Rank puts Own first, then nearest within Range; Full up to the scene's full quota, Quiet up to ItemQuiet for items. A NaN Distance sorts as "equal" and comes out Off.
  - Pick: Mythic over Legendary, then hat over cape. TrailLook and CardImage (Grid4x4 gives 128 px frame 0; a trail gives its left 128 px) are consistent with the templates.
- Cross-system:
  - MatchEvents payloads match their sources: Damage.victim (CombatService:125); Death {match, victim, killer, cause} (MatchService:894, fired only while Playing); MatchEnded {match, winners} (MatchService:595, before Close, so Players and PlayerStates are intact).
  - Participant API: IsPlayer, IsPresent, IsBot, Is, Root, Character, Humanoid, OnRemoving.
  - Net.Get names match the CosmeticFx listeners, and the Theme.Fx.Cos keys read all exist.
  - CrateService.Pool skips the new rows (Crates NONE), IndexService skips them (InIndex false), and ChestCutscene's preload resolves no Fx folder.
  - All 37 uploaded FX texture ids are in content/assets.json "verified".
- Conventions: `--!strict` line 1 on all 9 files; LF only; task.* only; no deprecated API; Instance usage is clone-then-parent; remotes named Domain_Action; the shared RateLimiter is used; every tunable is in Theme.Fx.Cos or MetaConfig (named module constants for contract names and tolerances).
- Not confirmed:
  - Strict Script Analysis: no analyzer is available offline (prep #9). Read it on the 9 scripts after the apply; it cannot stop a script at run time.
  - The real KitArt and CosFx modules running on the templates: my chunks re-implemented their rules. C134 Rows and C130 Templates in the session prove them.
  - Runtime sends and receives: C134 marks 4-9 and 12.
  - A Team Create drop between steps: compare readback-hash after each step, as the re-check plan says.

WAITING ON AIDEN:
- None new. Still open and unchanged:
  - live_publish: ask 53, widened to Equipped.KillFx, Aura and WinFx; not decided here.
  - studio_ui: the Slice 11 session.
  - studio_ui: the save after review.
  - studio_ui: the F review page.
  - pricing: Slice 12's pool table.

FIX ORDER: n/a (both LOW and independent; apply either at the scripter's next touch, or swap in the proven creates at steps 4 and 8 with the digests above)

VERDICT: PASS
