=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2, K3b step 4, reruns part 2 (rest of the reruns table, real rows, no switch)
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704), re-listed after play start, same id all run
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-k3b-reruns2.md (NOT written to disk: the tool rules for this run say return the findings as the final message; the Game Master files this text)
Architecture: roblox-architect-k3b-addendum.md, "Reruns after K3b and their expectations"
Foreman gate: PASS (per brief)
Change scope: CODE/CONTENT, runtime checks only; nothing edited, saved or published

PRE-PLAY: gamecheck clean (Studio in front pid 34464, no game window, RobloxPlayerBeta 50832 has no window). Edit: 155 scripts, the 8 K3b scripts equal the brief's bytes/djb2 (StatsService 41693/3849873045, ClassKitService 9212/1647312000, StoreService 10126/1276912941, Theme 90857/437820519, MetaConfig 130178/502287948, MetaHarness 158027/65626952, WearHarnessMarks 32085/2199169854, KitArtHarness 52103/3689983399). My own whole-place digest (path+Source djb2) read 3082593185 and read the same at the end. The same 8 were re-read in the play Server (equal). DevPlayLock was nil, claimed "k3b-reruns2 1795235477", cleared and read back nil. Client RenderStepped 45 to 46/s. Session-only ReplicatedStorage.TestCall (client to server relay for clientEvidence) created in the play server, destroyed before stop. One play session, studio_id never changed.

RESULTS (verbatim check lines):

C133 FAIL 12 of 13 (expected 13/13):
"WardrobeMarks 12 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=FAIL product-only 20 (sourced 18, kit 16): shipped 16, DevSale 16; Champion {"purchased":true,"level10":true,"starter":true,"level9":false}; PerItem 96 on CrateService.Pool, Head_Crown 0.50; cases one=Head_PumpkinHat two=Head_KnightHelm shop=Head_PumpkinHat index=Title_Completionist | 16 product-only rows show as shipped | control Release1 outfits 0, SourceAlways 18 | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass"
(All 12 client and server marks pass, controls 13/13. Sources fails because the mark still expects "as shipped no product-only row shows"; with K3b the 16 kit rows show on the real rows.) t133End {"ok":true,"clones":0,"clientState":false,"listener":false,"marks":12,"restored":true}.
C133Parity Outfit (R2-S10-PARITYOUTFIT): the equipped set it read the clone under has "Outfit":"" (empty), Head Head_Beanie, Cape Cape_Red, Frame Frame_Diamond; the clone Head KitKey Head_Beanie, Cape KitKey Cape_Red; check mark Parity pass ("server: worn, tag and TagParity equal; redressed 0 slots"). No outfit was worn in the parity run.

C130 PASS: "KitArtMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Families=pass | Boot=pass | Rollback=pass | Sites=pass | WearOnly=pass | ServerOnly=pass | Templates=pass" (no switch; real clicks LockerButton, HeadTab, HatChip, ItemCard_Head_Beanie, CapeTab, ItemCard_Cape_Red; C130Client rollback offDiff 0 differ 60 keys 307; C130Worn head Head_Beanie, cape Cape_Red, bots kit 4 worn 4; t130End restored Cape_Phoenix, Outfit "", Head Head_Crown, probesLeft 0).

C134 PASS: "FxMarks 12 of 12; controls=12/12 failed as expected; Rows=pass | Caps=pass | Trail=pass | KillRange=pass | KillRate=pass | KillWho=pass | KillClient=pass | Aura=pass | WinFx=pass | Items=pass | Room=pass | SwitchOff=pass" (t134Kill {ok,sent 1,wantIndex 6}, t134Win {ok,sent 1,wantIndex 5}; t134End {"ok":true,"restore":"ok","differences":[],"restored":true}). Order note: my first t134Begin was refused because my own metaGrant snapshot was held; I restored it, then ran t134Begin, wear KillFx_Star / Aura_Void / WinFx_Starfall, and all evidence was taken after that. C134Aura and C134Items read ok false in the hub before the match (phases incomplete) and ok true after the full hub/match/back run.

C135 PASS: "LootMarks 12 of 12; controls=12/12 failed as expected; Pools=pass | Odds=pass | Rolls=pass | Pity=pass | Season=pass | Policy=pass | Workshop=pass | Index=pass | Reveal=pass | Sheet=pass | Sources=pass | LiveParity=pass". Sources (Unsourced() = {}) = pass. Pools Wood 43 / Gem 53. t135End restore ok, differences [].

C153 PASS 7/7 at 45 fps, with a flaky mark: "FeelMarks 7 of 7; controls=7/7 failed as expected; Rows=pass | Choice=pass | Played=pass | Sparkle=pass | Motion=pass | Stands=pass | Flap=pass". fps: C153Rows 45.0 in every run, Played/Sparkle/Motion 43.9, Client 45 to 46. t153End restore ok, differences []. C153Rows failed twice before it passed on the third run at the same fps: run 1 "WearCloth onset, TryOn quiet", run 2 "WearCloth onset" (WearCloth onset 0.088 s, two frames at 45 fps), run 3 pass (WearCloth onset 0.066). Only the passing run was forwarded last, so the check reads pass. See issue #3.

K3a rehearsal list on the real rows (no switch):
- C53 PASS: "limit=6 ClassesPanel live 8 moving 6 rigs 6, CratesPanel live 2 moving 2 rigs 0, Hotbar live 7 loop 0/68, Shop live 13 of 6 cells, Index cards 81 live 20 of 24, IndexPanel live 8 moving 6 rigs 0, LockerPanel live 10 moving 6 rigs 1, ModePicker live 6 moving 6 rigs 0, ShopPanel live 3 moving 3 rigs 0, UpgradesPanel live 6 moving 6 rigs 0 failed=[]" (panels half under RoomOff; match halves in a harness BedWars match: C53Hotbar after giving WoodSword and IronAxe, filled 3 changed true; C53Shop with ItemShop opened by a real E at the Shopkeeper, 6 cells 6 mounted).
- C57 PASS: "frames=4 lines=9 failed=[]" (C57Cards Frame_Iron d8d8d8, Frame_Oak a8743f, Frame_Diamond 5ae6e6, Frame_Ember ff7a2e; frameFeed in the match).
- C94 PASS: "C94Clicks clean | C94Client clean | C94Menus clean" (real clicks on the 7 openers Upgrades, Crates, Classes, Play/ModePicker, Locker, Index, Shop and each TitleBar.CloseButton; no BuyButton clicked; C94Menus in Training fails []).
- C97 PASS: "C97Client clean". C100 PASS: "C100Client clean". C101 PASS: "C101Client clean | C101Idle clean" (C101Idle 45.25 fps).
- C125 Cards FAIL (client reading ok, harness mark fails): Cards: "cards=8 worstMs=0.283 controlFailed=true knightClip=Class_Knight_Card clipControl=Class_Knight/true locker=0 closedRigs=0 failed=[atlas; low-end Brawler; low-end Builder; low-end Miner; low-end Scout; low-end Knight; low-end Forager; low-end Medic (+1)]". Client reading: atlas rbxassetid://74498086087950 (same as C52), atlas record {"v5":"rbxassetid://131432723560294","v4":"rbxassetid://130037767510864","atlas":"rbxassetid://74498086087950","v6":"rbxassetid://111383700155179"}, lowEnd Knight {"viewport":false,"image":"rbxassetid://74498086087950","x":512,"y":64}, names true, closed {"live":0,"rigs":0}. GearHarness cardsMark only accepts AtlasV6, V5 or V4 as wantAtlas, so the v7 atlas of the real rows fails it. t125Begin Rows also failed "failed=[index total 81]" (expects the old 44). Mannequins pass. Check C125 here is only 1 of 9 (the rest is the computer-player's walkthrough, not run). t125End {"ok":true,"marks":1}.

ABORT-RULE CHECKS: no Roblox purchase window seen (no screenshot taken; ChampionBundleRow.BuyButton, Gem packs and every BuyButton never clicked; Shop opened and closed by its opener and CloseButton only); no [Stats] "rejected op" line and no migrate/normalize error in the console; Theme and MetaConfig bytes/djb2 equal the L files (Edit before and after, play Server); no "mixed" sale mode seen (this part ran no shelf probe; DevKitSale and DevBundleSale nil on the player throughout and at the end). Console: three ready lines, two Assistant plugin-version notes, "[KitAssets] no Wearables template Head_Beanie" x2 (C130/C133 control), "[ChestCutscene] no 3D model for ..., showing its icon" (C135 reveal, informational), C153 Rows BAD_ID control lines (rbxassetid://1 not found, expected), and two errors that are my own chunks' (AssistantCommand "invalid argument #2 to insert" and "attempt to iterate over a nil value"). No game error.

END STATE (Edit, after stop): play stopped, state Edit only; 155 scripts, the 8 K3b scripts equal, my digest 3082593185 (same as before play); DevPlayLock set nil; 0 TestCall, AgentHelpers, WardrobeClone, FxProbeRigs; 0 CosFx_ under Workspace and Terrain; 0 children under the camera; no Dev* or Check_* attribute on VoxelTest. Profile at the start values (AccountLevel 6, HubGold 39858, Gems 1120, EquippedClass Tank, Head_Crown, Cape_Phoenix, Title_Mythic; DevKitSale/DevBundleSale nil). WardrobeProbe RoomOn restored (room on). Nothing saved or published; no Source changed. Side note: the harness profile keeps t133Begin's and t130Begin's grants (Head_Beanie, Cape_Red, Title_Rookie, Frame_Oak, Kill_Bonk, Trail_Leaves) as in every earlier run; Studio store only.

STATS:
- Scripts: 155 (Edit). Console at play: 0 game errors.
- Studio calls used: about 115. Chunks kept under a minute. Camera held Custom with task.delay(4) after room closes.

ISSUES FOUND: 3

#1 [HIGH]: C133 Sources mark fails on the real rows (12/13)
Location: ServerStorage.VoxelTest.WardrobeHarness, Sources mark (sourcesMark; its first leg reads "product-only 20 ... shipped 16, DevSale 16 ... | 16 product-only rows show as shipped")
Expected: C133 13/13 (K3b reruns table). Actual: WardrobeMarks 12 of 13, Sources=FAIL, every other mark and all 13 controls pass.
Impact: C133 cannot read 13/13 on the K3b rows; no player-visible fault seen. Cause read from the evidence text: the mark still asserts the K3a "as shipped no product-only row shows to a non-owner", but with the kit rows on the 16 kit rows now show as shipped. I did not read the harness source.
Fix: luau-scripter — update the Sources mark's shipped expectation to the K3b state (16 kit rows shown as shipped to a non-owner, bundle/Starter rules unchanged) with a control that still fails; luau-reviewer to read; rerun C133.

#2 [HIGH]: C125 Cards mark (and t125Begin Rows) fail on the real rows
Location: ServerStorage.VoxelTest.GearHarness cardsMark (wantAtlas from IconRects AtlasV6/V5/V4, lines about 669-690) and rowsMark's index total
Expected: C125 Cards pass. Actual: "failed=[atlas; low-end Brawler ... (+1)]"; client atlas and every card's lowEnd image read rbxassetid://74498086087950 (the v7 atlas C52 proves); Rows "failed=[index total 81]".
Impact: the K3a rehearsal item C125 Cards cannot pass on the K3b build; the client cards themselves read fine (8 mounted, clips right, locker rig 0, closed rigs 0, names true). No player-visible fault seen.
Fix: luau-scripter — make wantAtlas accept the current atlas (v7) and the index total 81 (KitArt on), keep the controls failing; luau-reviewer; rerun C125 Cards (computer-player's C125 9/9 is still due).

#3 [MEDIUM]: C153Rows is flaky at 45 fps (R2-FEEL-AUDIOPROBE)
Location: Controllers.AudioProbe C153Rows (WearCloth onset, TryOn quiet judgements)
Expected: 7/7 at 40 fps or more. Actual: C153 reached 7/7, but C153Rows failed twice then passed on the third run at the same 45 fps ("WearCloth onset, TryOn quiet", then "WearCloth onset" at onset 0.088, then pass at 0.066); the onset is quantised to the 22 ms frame, so one extra frame fails it.
Impact: a runner can read a false C153 6/7. No game fault.
Fix: luau-scripter (optional) — tolerance on the onset in frames, or retry in the probe; or the run sheet says "rerun C153Rows up to 3 times".

WAITING ON AIDEN:
- None

VERDICT: NEEDS FIXES
