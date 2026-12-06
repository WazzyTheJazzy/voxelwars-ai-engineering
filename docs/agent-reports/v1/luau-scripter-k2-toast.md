<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed; line references verbatim. -->

=== SCRIPTER REPORT === (DIAGNOSIS ONLY)
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits pre-K3, the missing Kit toast, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Architecture: roblox-architect-class-kits.md (section 6 "After a purchase", :229; walkthrough step 7, :618) + game-master-class-kits-amendments.md (no toast rule in A1-A4)
Mode: diagnosis only; no edits, no play, no save, no publish, no commit.

VERDICT: (a). The toast shows at once, over the open Shop, for 2.2 s. The slow reads almost certainly missed it, and the player's search could not have matched it even inside that window. Nothing holds it back while the Shop is open and nothing drops it. No game fix is needed.

THE PATH (src-mirror line numbers; the mirror is byte-identical to Studio):
Server:
1. ClassKitService.luau:194-231 `buy`; the success path is 221-229. It calls `StatsService.Result(player, "Bought", { classKit = row.Key, spend = row.GemPrice, currency = GEMS, owns = row.Owns, classes = if #classes > 0 then classes else nil })`.
   - For the Builder: owns { "Outfit_Builder_SiteOveralls", "Title_SiteBoss" }; classes nil, since the Builder is owned.
   - A refusal (213-218) sends "Error" { code, classKit, short, currency }.
2. StatsService.luau:1014-1039 `Apply` calls `changed` (779-781), which sets attributes at once and queues Profile_Sync after `PROFILE.SyncCoalesceSeconds` = 0.25 s (766-777; MetaConfig:414).
3. StatsService.luau:1109-1115 `Result` sends `resultRemote:FireClient` (1112) in the same server frame. The client gets Meta_Result "Bought" with the Pass flip, about 0.25 s before Profile_Sync.
Client:
4. Meta.luau:34-38 passes Meta_Result to `Meta.Result` unchanged.
5. Rewards.luau:1737 connects `Meta.Result:Connect(onResult)`; onResult (1459) sends "Bought" to `onBought` (1476-1477).
6. Rewards.luau:1370-1380, the K2 branch `if data.classKit then`, calls `queueMedium`:
   - Title `pack.Name` ("Builder Kit");
   - Subtitle `kitContents(data.owns, data.classes)` (1338-1353), "Site Overalls, Site Boss", plus "the <Class> class" when the buy added one;
   - Icon "Class_Builder", Sound "BuyGems", Spend 220.
7. Rewards.luau:1012-1019 `queueMedium` → `queueHub` (912-915) → `pumpHub` (889-910). pumpHub waits only on `hubBusy or current or player:GetAttribute("Mode") ~= nil` (890): another hub moment, a chest reveal, or a match. There is no panel, Shop, modal or dressing-room condition. The entry runs under pcall (899); a throw logs "[Rewards] hub moment failed".
8. Rewards.luau:964-1009 `playMedium`: `momentPart("MediumBanner")` (972); Title and Subtitle set (977-978); `banner.Visible = true` (987); `task.delay(tokens.Seconds, …)` hides it with no fade (988-993).
9. Lifetime: Theme.luau:574-576 `Theme.Moments.Medium` Seconds 2.2, GapSeconds 0.2.
10. Where it draws: PlayerGui.Moments.MediumBanner (MetaUI:2469 and 2510). Studio (Edit, read only): Moments DisplayOrder 20 and Enabled; HubPanels DisplayOrder 10, so the banner draws above the open Shop. MediumBanner is a Frame, ZIndex 6, Position (0.5, 0.3), Size (0.46, 0.3). Its Title is LuckiestGuy with RichText false; its Subtitle is FredokaOne.
11. The on-screen text is "BUILDER KIT": UIKit.luau:286-287 upper-cases a Title-font label (`if isTitle and not target.RichText then string.upper(value) else value`).

Hold rules: none applies. MetaUI's bannerQueue (300-363) serves only RewardToast, QueueFound and Notice (75), and holds only during a chest cutscene (308). MediumBanner never goes through it. No other script touches MediumBanner except Rewards and TrainingProbe (a watcher), and none disables Moments.
Other purchases behave the same: Gem packs and the Starter pack (the Bought else-branch, 1412-1423), offers, upgrades and passes (1381-1411), and Gold class unlocks (onUnlocked, 1427-1442) all show the same 2.2 s MediumBanner at once with the panel open. The cartoon play-test saw this (computer-player-cartoon.md:82: a MediumBanner 0.89 s after the click, lasting 2.3 s).
Why the Medic notice was caught: a refusal goes `notice(errorText(data))` (Rewards:1484-1486) → MetaUI notice (365-373) → `showFor("Notice", UI.BigRollNoticeSeconds, …)`, which is 4 s plus a slide (MetaConfig:1369). And the frame is named "Notice", one of the search words.
Nothing drops the toast:
- The field names match.
- `META.Products.Packs["ClassKit_Builder"]` exists, and "Bought" is a kind the client handles.
- There is no dedupe against Profile_Sync.
- The only early returns are the pumpHub gates, all clear in the hub.
- No "[Rewards] hub moment failed" line appeared in either run or in Studio's retained log.
Why it was missed: the toast appears with the Pass flip, which the player saw only "on a re-read a few seconds later". None of the words "Kit", "Builder", "Toast" or "Notice" is in the name "MediumBanner", and a case-sensitive search cannot match "BUILDER KIT".

HOW TO CATCH IT: the watcher, kept at T-Interactive/games/voxelwars/tools/checks/k2-toastwatch-arm.luau (145 lines; StyLua and Selene clean with gamemaster's configs; not run, since no play was allowed).
- Arm it (Client) with the Shop open, KIT set to the class id. It returns at once: `armed`, `button` true, `shopOpen` true, `passBefore` false.
- Make the real click.
- Read 3 s or more later: `return game:GetService("Players").LocalPlayer:GetAttribute("ToastWatch")`.
- Pass: clickAt ≥ 0, passAt ≥ 0; exactly one `shows` entry with matches true, title "BUILDER KIT", subtitle "Site Overalls, Site Boss", shopOpen true, shownAt within about 0.3 s of passAt, lifetime about 2.2 (2.1-2.4); on the Medic step, `notices` holds "120 more Gems needed".
- It fires nothing. Its two attributes are client-only and vanish at stop. Never arm it across a room close.

SCRIPTS CREATED / MODIFIED: none.
REMOTES (traced): ClassKit_Buy (MetaUI:1382 → ClassKitService:257-259); Meta_Result (StatsService.Result:1112 → Meta:34-38 → Rewards.onResult:1459); Profile_Sync (StatsService.queueSync:774, not read by the toast path).
VERIFICATION: the whole toast path read in the mirror. Studio read (one read-only chunk): Moments, HubPanels and MediumBanner as above. Console: no game-code line; two AssistantCommand errors from execute_luau chunks and the camera-reset line; no [Rewards] or [ClassKit] warning.

ISSUES:
#1 [LOW]: the Kit toast lives 2.2 s, and the play-test read it too late, by the wrong name and case. Impact: none for players; a false "not seen" in the test. Fix: Game Master and architect: use the ToastWatch arm and read around the real Kit click; R2-K2-STEP9's rewrite replaces "a toast within 3 s"; close R2-K2-TOAST once one watcher reading passes.
#2 [LOW]: design question only: is 2.2 s enough for a Kit's two-part subtitle? It is shared by every Medium purchase banner. Fix: experience-designer, only if wanted (a Kit-only seconds row); the default is no change; not a K2 or K3 defect.
WAITING ON AIDEN: none.
TOTAL: 0 scripts (diagnosis only)
READY FOR REVIEW

---
GAME MASTER VERIFICATION AND DECISION (2026-11-12):
- Read the mirror: Rewards:1370-1380 (`if data.classKit then … queueMedium`), Rewards:890 (pumpHub's only gates: hubBusy, current, Mode), Rewards:987-990 (Visible true, then a `task.delay` hide), Theme:574-576 (Medium.Seconds 2.2). Confirmed.
- DECISION: verdict (a) accepted; no code change. R2-K2-TOAST becomes UNVERIFIED until one ToastWatch reading passes in the next play check. The watcher is in the repo (tools/checks/k2-toastwatch-arm.luau), and the architect folds it into the rewritten walkthrough's Kit-buy step.
- #2 is an optional experience-designer note (buglist LOW R2-KIT-TOASTTIME).
