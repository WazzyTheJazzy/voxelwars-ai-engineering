=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), R2-PRICING-PASS check (ask 80), 2026-11-18
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-r2-pricing.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-pricing-pass.md
Foreman gate: PASS (mirror-gate on commit 9f5eb76c)
Change scope: CODE (verification only). MetaConfig R2_PRICING, MetaHarness C46 guard (e).

RESULT: PARTIAL. Steps 0-5 ran and passed. Steps 6-13 NOT RUN: Studio's viewport was 1x1 and Client RenderStepped read 0 (Heartbeat 119 per 2 s). Pressing E at the Shop did not open ShopPanel. No UI click, card read or Builder buy was possible. Nothing was woken, moved or restarted.

WALKTHROUGH AS RUN
0. Edit read of MetaConfig.Source: starter.Gems = 120 once; starter.Desc = "120 Gems, a cape and a title. One per account." once; both inside the R2_PRICING block under "if Theme.KitArt.Enabled then" (line ~2403); Starter row itself Gems = 100, Desc "100 Gems, ..."; "GemPrice = 220" x8; Bundle_Champion Gems = 250, ProductId 3730470072, Enabled false. Preconditions: scripts=155, digest=1850393607, DevPlayLock nil, no AgentHelpers/TestCall/WardrobeClone. PASS
1. Play start: studio state Client+Server; ProfileLoaded true; console clean (only the Assistant plugin version notice). Client RenderStepped = 0 (twice, viewport 1x1). PARTIAL (render condition fails)
2. metaPing: ok true, profileLoaded true, persistent true, schema 3. PASS
3. metaGrant snapshot: ok true (Gems 610, Xp 2015, HubGold 39796). PASS
4. check C46: pass true, evidence "ledger granted/already/granted live +120 race +240 prompts=0 wasOwned=true failed=[]"; Check_C46 attribute true. Restore ok true; Gems 850 after C46 back to 610. PASS
5. Pass_Starter true so ShopPreview set true. Done.
6. character_navigation to ShopStall.PromptAnchor (77,203,-55) succeeded (stood at 76.3,204.7,-54.8); E sent; ShopPanel.Visible stayed false. Prompts need a drawing client. NOT PASSED
7-11. NOT RUN (no panel). kitBegin was never called, so no Kit buy, no Gems change, no Robux prompt.
12. kitEnd not needed (kitBegin not run). ShopPreview cleared; Gems 610 = snapshot; DevKitSale nil; Mode nil.
13. Play stopped, Edit confirmed, DevPlayLock cleared. End state: scripts=155 digest=1850393607 lock=nil, no AgentHelpers/TestCall/WardrobeClone, profile at snapshot (610).

PROOF READ-BACK ("780 true true"): NOT OBTAINED. Only the C46 half is proven (Check_C46 true). Gems 780 / Pass_ClassKit_Builder true unproven.

Test 1. Game Structure:        PASS (preconditions and end state clean; 155 scripts, digest match)
Test 2. Scripts Substance:     PASS (MetaConfig R2_PRICING block exact; MetaHarness C46 guard (e) passes, Starter text and grant agree at 120)
Test 3. RemoteEvents:          FAIL: not run (ClassKit_Buy real click never happened; Store_PromptProduct not fired, as required)
Test 4. World/Spatial/Path:    FAIL: navigation to the Shop station worked; interaction did not (client not rendering)
Test 5. UI Structure:          FAIL: not run (ShopPanel never opened; pack cards, Starter description, Kit GemButtons unread)
Test 6. Tags/Config Wiring:    PASS for static config (Starter 120 gated, Kits 220 x8, Champion 250 unchanged); live UI side unread
Test 7. Performance/Content:   PASS (no reading needed)
Test 8. Server Boots Clean:    PASS (Server ready with 6 modes, harnesses ready; one console error came from my own chunk, GetPivot on a Folder, not a game script)

ISSUES FOUND: 1
#1 [HIGH]: Studio not drawing, steps 6-13 cannot run
Location: Studio window (viewport 1x1, RenderStepped 0; window not minimized, Chrome in front)
Expected: Client RenderStepped > 0 (precondition) so E prompts and GUI clicks work. Actual: 0 for over a minute.
Impact: Shop card text and the real Builder buy at 220 Gems are unverified.
Fix: Aiden/Game Master: wake the display or bring Studio to the front (I may not), then re-run steps 1 and 6-13 only (steps 0-5 already pass).

Session conditions: foreground Chrome at start, before play and after play; RobloxPlayerBeta 33160 stayed windowless; no game ran in front. Lock "pricing-check 1795032282" claimed and cleared. No OS mouse, power or process changes. Nothing saved or published.

WAITING ON AIDEN:
- None (studio_ui-style need: a drawing Studio window; this is for the Game Master to arrange)

VERDICT: NEEDS FIXES

---
# SECOND RUN (screen on, Studio drawing): full walkthrough, lock "pricing-check 1795032565"

Game check: foreground Opera (YouTube video, not a game), RobloxPlayerBeta 33160 windowless. Client RenderStepped 15 in 1 s, viewport 2554x1153.
1. PASS: Client+Server, ProfileLoaded true, console clean (Assistant plugin notice only).
2. PASS: metaPing ok, schema 3. 3. PASS: snapshot ok (Gems 610).
4. PASS (re-run this session): C46 pass true, "ledger granted/already/granted live +120 race +240 prompts=0 wasOwned=true failed=[]"; restore ok, Gems 610.
5. Pass_Starter true so ShopPreview set.
6. PASS: navigation to ShopStall.PromptAnchor, E, ShopPanel.Visible true.
7. PASS: Gem Handful 55 / Gem Pouch 115 / Gem Sack 240 / Gem Vault 500 Gems; BuyButton 40 / 80 / 160 / 320 = GetProductInfo 40 / 80 / 160 / 320 (ids 3723654605/827/956/3723655047). StarterPackRow visible, Description "120 Gems, a cape and a title. One per account.", BuyButton 49 (ShopPreview value; GetProductInfo(3727584925) reads 40 for this account, not compared under preview). Q pressed, ShopPreview cleared.
8. PASS: kitBegin ok, gems 1000, DevKitSale true.
9. PASS: E reopened Shop; KitsTitle and KitGrid visible, 8 KitCards, every GemButton "220 Gems"; KitCard_Tank inactive with "Needs the Tank class first".
10. PASS: wheel scroll (no CanvasPosition set), real click by user_mouse_input on KitCard_Builder.GemButton; 3 s later Server "780 true true" (Gems 780, Pass_ClassKit_Builder true, Check_C46 true from this session's step 4); GemButton Label "OWNED"; no Robux window.
11. PASS: Q; kitGemPath ok, pass true, evidence "...bought ClassKit_Knight for 220 Gems; control failed as expected"; Mode nil.
12. PASS: kitEnd ok, restore ok, DevKitSale nil, Builder and Knight passes false, Gems 610 = snapshot.
13. PASS: play stopped, Edit; lock cleared; scripts=155 digest=1850393607; no AgentHelpers/TestCall/WardrobeClone. Foreground after: Opera video, no game. Nothing saved or published.

Tests (whole check): T1 PASS, T2 PASS, T3 PASS (ClassKit_Buy by real click, charged 220 once; Store_PromptProduct not fired), T4 PASS, T5 PASS, T6 PASS, T7 PASS, T8 PASS (console clean).
Transports: none (scroll by wheel, buy by click, E by keyboard). First-run issue #1 resolved: ISSUES FOUND: 0.
WAITING ON AIDEN: - None
VERDICT: PASS
