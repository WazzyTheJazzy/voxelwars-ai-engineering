=== SCRIPTER REPORT ===
Cycle: voxelwars v1, fidelity build 1, look-pass fix round
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", universe 10773531246, placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-look-fixes.md
Architecture: T-Interactive/games/voxelwars/architecture-fidelity.md (rev 2 over rev 1)
Mode: B targeted fixes
Task: code items of look pass 2: issues #2, #3, #4, #5, #8, #9, #11 from experience-designer-look-2.md

SUMMARY: All seven items are written in Studio, and every script's bytes and djb2 hash match the linted scratch copy. Nothing has run: no play session was started, so every behaviour below is unverified at run time until you run the game. Two findings need you: run the Studio reset last, because C40 itself re-equips test picks; and the arena keeper is no longer solid.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 1291 -> 1302 lines) — GoldenHour values (#3); new rows Character.HatName, Character.HairHiddenUnderHat, NameTag.TitleColor, UI.PixelTextMaxAttribute, UI.ChipTextMax, MatchHud.ResourceCountColor, MatchHud.ResourceCountMaxText [surgical]
- ServerScriptService.Server.Services.ShopService (ModuleScript, 221 -> 218 lines) — CreateKiosk stands a real rig; label is "ITEM SHOP" only (#2) [surgical]
- ServerScriptService.Server.Services.CosmeticService (ModuleScript, 431 -> 432 lines) — title text white (#11); the hat name comes from Config (#9) [surgical]
- ServerScriptService.Server.Services.StatsService (ModuleScript, 1304 -> 1310 lines) — Studio-only _Test.SaveNow; no change to the saved shape, SCHEMA_VERSION stays 3 (#5) [surgical]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 2003 -> 2022 lines) — metaGrant clears Equipped in the store too (#5) [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.MatchHud (ModuleScript, 654 -> 669 lines) — Count labels forced white and one size up at run time (#4) [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.Hotbar (ModuleScript, 425 -> 425 lines) — legacy currency labels white; colour rows removed (#4) [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, 1511 -> 1519 lines) — no "g" on the wallet numbers (#4); chip cap (#8); Locker preview refreshes on a hat change (#9) [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.UI (ModuleScript, 194 -> 204 lines) — SnapPixelText honours PixelTextMax (#8) [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.CharacterSkin (ModuleScript, 339 -> 349 lines) — no hair on Head Left and Right under a hat; repaints when a hat arrives or goes (#9) [surgical]

Why multi_edit and not a full rewrite on scripts with 3+ edits: MetaUI and MetaConfig are 1300-1500 lines and other agents are in Studio, so atomic exact-string edits were safer than re-sending whole Sources. The hash check below gives the same proof a rewrite's read-back would.

REMOTES:
- None (no remote added, removed or changed)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None. No GUI instance or world part was touched. MatchHud changes TextColor3 and MaxTextSize only on the PlayerGui clones at run time, so it cannot collide with the designer's StarterGui work.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau

FIXES APPLIED:
- #2 [HIGH] ShopService.CreateKiosk — Two boxes replaced by BotService.CloneRig(), then CharacterRig.ApplyLook with NpcLooks.Shop, AnimIdle = Hub.KeeperIdleClip, BotService.StandRig(rig, cframe.Position, cframe.LookVector). Model name Shopkeeper, ShopPrompt on HumanoidRootPart, ShopTag on Head, label "ITEM SHOP", Kiosks now stores the root position. — VERIFIED: hash; an Edit-mode temporary rig using StandRig's formula has its legs on the ground (50.000) and faces the requested direction (not the real function, and not run in a match).
  - Load cycle: BotService requires Bots.Commands, which requires ShopService, so a top-level require would kill the server at load. CreateKiosk requires BotService inside the function, at match build, when everything is loaded.
  - Modes: only Modes.BedWars calls CreateKiosk (script_grep, 1 caller). It passes CFrame.lookAt(shopPos, islandCentre), with shopPos on top of the ground block, so the keeper's feet and facing are right.
  - Fallback: if the rig template is missing, CreateKiosk builds the rig from Config, so a team still has a shop.
  - Cost: was 2 parts; now 8 parts, 6 Motor6D, 1 Weld and 1 Humanoid per keeper, at most 4 per arena (32 parts). On the client, 37 Textures per keeper (31 skin, 5 hair, 1 eyes), only within SkinDistance 120. Islands sit 30 cells (about 90 studs) from the arena centre, so usually one or two are painted. AnimationPlayer's existing limits apply (on-screen, within 120 studs, MaxFullRateRigs 24). Reasonable.
  - Cleanup: the rig lives in Arena.PropFolder, and MatchService.Close destroys Arena.Folder. Both client modules untrack on the tag's removal.
  - Harness: nothing depends on the old shape. No script in the mirror reads Body, Shopkeeper, ShopPrompt or ShopTag by name (Interact doesn't either). Kiosk code reads only the Kiosks position list (Bots.Commands, ShopService.nearKiosk), and C39's loop over VW_Rig reads Animator tracks only, so I changed no check.
- #3 [HIGH] MetaConfig GoldenHour — ClockTime 16.2, Brightness 1.6, ExposureCompensation 0, Ambient #6E645C, OutdoorAmbient #AA9E91, EnvironmentDiffuseScale 0.8. BrightNoon is unchanged. — VERIFIED: require of a fresh clone returned these values.
  - C43 compares Lighting against the active preset read from Config, with no literals. C38 does not look at lighting. Only LobbyService writes Lighting properties.
- #4 [HIGH] MatchHud, Hotbar, MetaUI — VERIFIED: hash.
  - No script was overwriting the Count colours: MatchHud had no TextColor3 write at all. The colours were baked into StarterGui by ui/08-matchhud.luau (#e6e6e6, #ffc828 and so on). Hotbar's rows feed only the legacy labels, which show when MatchHud fails to bind.
  - MatchHud now sets TextColor3 white on each render, so it holds whatever the saved GUI says. The black outline is the existing TextOutline UIStroke. Icons are untouched.
  - "One size up" is MaxTextSize 16 -> 24, the next crisp step in PixelTextSizes. TextScaled stays on and MinTextSize stays 14.
  - Hotbar's legacy labels now use the same white.
  - The "g" is gone from Wallet.Gold.Amount. I also dropped it from TitleBar.WalletPills Gold.Amount, which you did not list: it has the same coin icon, and "187g" beside "187" would look like a mistake. Prices and reward toasts keep the "g".
  - No script writes a colour to the wallet Amount labels. The designer's white is already in StarterGui (read as #ffffff).
- #5 [MEDIUM] MetaHarness.metaGrant, StatsService._Test.SaveNow — VERIFIED: hash; not run, as instructed.
  - Why reset alone was not enough: _Test.Reset replaces the profile in memory only, and saves are ops, so the store kept the picks and they came back on the next join.
  - Now { clearEquipped = true } or { reset = true } queues Set Equipped.<slot> = "" for all 10 Meta.Slots (Head, NameColor, Title, Frame, KillMessage, DropTrail, Cape, Skin, Hair, Eyes), re-dresses the character when in the hub, and saves at once. The return value gains saved and equipped. Class and owned items stay; no op removes ownership, by design.
  - How to run it: during a play session, execute_luau with datamodel_type "Server":
    return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("metaGrant", { clearEquipped = true })
    Expect ok=true, saved=true, and every slot in equipped set to "".
  - saved=false means the profile had not loaded, the session has no store (Persistent false), or the write failed after its retries. Check with metaPing, then re-run.
  - Use clearEquipped for Aiden. { reset = true } also clears the store, but it shows a zero wallet and level 1 for the rest of that session.
  - Run it last. C40 equips Skin_Tan, Hair_ShortBlack, Eyes_Green, Head_Beanie and Cape_Red through the saved path, and C30's steps equip Cape_Red and Title_Rookie. C40 is the likely source of Aiden's Hair_ShortBlack and Eyes_Green. Any harness run after the reset puts picks back.
  - Store separation, from the code, not from a live read: yes, these picks cannot reach the published game.
    - StatsService.getStore is the only GetDataStore call in the place. It opens VoxelWarsStats_Studio_v1 when Config.IsStudio (RunService:IsStudio()) is true, else VoxelWarsStats_v1.
    - PeekLook, which reads statue looks, goes through the same getStore.
    - LeaderboardService picks VW_Studio_* or VW_* by the same flag.
    - There is no GetGlobalDataStore or MemoryStore in the mirror. MetaHarness and StatsService._Test are Studio-gated.
- #8 [MEDIUM] UI.SnapPixelText, MetaUI.renderHeadSections — snapNow stops at the label's PixelTextMax. MetaUI sets it to 16 on the four chip labels at run time. SnapPixelText listens for the attribute, so the order of setting it does not matter. — VERIFIED: hash.
- #9 [MEDIUM] CharacterSkin, MetaUI, CosmeticService — VERIFIED: hash.
  - With a Cosmetic_Head child on the rig, the Hair layer skips Head Left and Right. Back, Front and Top stay.
  - ChildAdded and ChildRemoved for that name use the same deferred repaint as the look attributes, and connections sit in entry.Connections, so untrack clears them.
  - The Locker preview paints its clone with the same paint(), so it follows the rule. MetaUI's watchLook now also refreshes the open Locker when the hat changes.
- #11 [LOW] CosmeticService.AttachNameTag — TitleLabel uses Meta.NameTag.TitleColor (#FFFFFF). The outline is unchanged and the same as NameLabel's. C30 reads only the title's Text. — VERIFIED: hash.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  Bytes and djb2 from Studio equal the linted scratch copy for all 10, and each ends in its return line:
  MetaConfig 36975 / 3244158588; ShopService 6844 / 1478642043; CosmeticService 13153 / 882529480; StatsService 40407 / 1721791440; MetaHarness 61698 / 4048978104; MatchHud 20875 / 3229934402; Hotbar 11609 / 1358674875; MetaUI 47746 / 542214653; UI 5400 / 1841345096; CharacterSkin 10224 / 978393613.
  Before editing, 9 of the 10 matched the mirror. MetaConfig matched once the known SelectedText #FFFFFF change was applied.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  No remote touched.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1
  ReceiptService only; not touched.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  No handler added or changed.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 3
  No new write; SaveNow calls the existing save().
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  New values are MetaConfig rows. The kiosk tag's existing literals (200x50, 2.2, 60) were left as they were.
- [x] Instances proved with search_game_tree / inspect_instance
  No instance created. Temporary objects in the Edit checks were unparented and destroyed.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  Nothing from these writes. The log holds other work's lines: ContentId "being generated", a TexturePack 429, and AssistantCommand "AnvilBase is not a valid member of Workspace.Map.UpgradesStall" (not one of my scripts).
- [x] Foreman mirror-gate on a scratch copy (current mirror with these 10 sources over it): PASS, 0 findings on every gate, Selene and StyLua clean. Your real mirror and gate run are still to do; src-mirror was not written.
- [ ] Run-time behaviour
  Not verified: no play session this round, by instruction. All of these are unverified until you run the game:
  - Server boots with the new CreateKiosk; a Bed Wars arena builds. The load-cycle fix is correct by reading only.
  - Keeper stands, wears Skin_Tan, Hair_CurlyBlack and Eyes_Hazel, idles, and faces the island centre.
  - ShopPrompt opens the shop; the bot wool buy still gets "Buy|ok|wool"; the rigs leave when the match closes.
  - The new lighting in the hub (re-capture shots 01 and 02) and in arenas.
  - Count labels white at 24 and fitting the box; wallet numbers without "g".
  - Chips at 16 px, including at phone size.
  - Hair wedge gone, hat on and off repaints, Locker preview agrees.
  - White title on the name tag.
  - metaGrant clearEquipped has never executed.
  No Luau type-checker ran; only StyLua, Selene and the gate.

ISSUES:
#1 [LOW]: The arena keeper is not solid
Location: ServerScriptService.Server.Services.ShopService, CreateKiosk (BotService.MakeStatic)
Expected: same as hub keepers, as asked.   Actual: players and bots pass through him; the old green box blocked them.
Impact: a player can walk through the shopkeeper. Bots stop at Range - 2, so bot buying should be unaffected.
Fix: Game Master / experience-designer — look at it in play. If it reads wrong, luau-scripter sets Torso.CanCollide = true after MakeStatic.

#2 [LOW]: Three-digit resource counts shrink off the crisp size
Location: StarterPlayer.StarterPlayerScripts.Controllers.MatchHud, styleResourceCount; Count box about 32 px wide by Edit-mode measure
Expected: crisp 24.   Actual (arithmetic from the measured 9 px digit at 16): "128" needs about 40 px at 24, so TextScaled drops to about 19, which is not on the pixel grid. One and two digits fit at 24.
Impact: slightly soft numbers past 99.
Fix: experience-designer — widen Count in the GUI, or luau-scripter uses 16 for three digits. Judge in play first.

WAITING ON AIDEN:
- None

TOTAL: 10 scripts, 8450 lines
READY FOR REVIEW
