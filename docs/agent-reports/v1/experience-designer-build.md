=== EXPERIENCE REPORT ===
Run: voxelwars v1, hub build 1
Studio: 0024ab07-4008-44ca-a220-45f76f21806c (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-build.md
Architecture: T-Interactive/games/voxelwars/architecture-hub.md (rev 2 + rev 3 texture amendment)
Mode: build

SUMMARY: The hub now has a real HUD (wallet, 2x2 station grid, Shop/Crates column, goal chip, class strip, PLAY), seven
panels, eight moments, an in-match HUD, 12 FX templates and 20 block MaterialVariants plus the GrassTop face. Everything
uses the board's palette, the Arcade font, white price text with a black outline, and Names the scripter can wire. It
passes the mobile arithmetic check at 844x390 and 1920x1080 with no issues. 102 pixel-art icons are drawn into one atlas
with their rects already set on every ImageLabel; the atlas id is still needed. 27 sound keys are verified.

T3 TEXTURES (done first):
- art/textures/apply-materials.luau is written and was run: MaterialService has 20 VW_* MaterialVariants (created 20,
  updated 0) and ReplicatedStorage.Assets.BlockFaces.GrassTop exists (Texture, Face Top, StudsPerTileU/V 3, Color3 white).
  Each variant uses the BaseMaterial from manifest.json, ColorMap rbxassetid://<uploaded.json id>, StudsPerTile 3,
  MaterialPattern Regular, and no normal, roughness or metalness maps. The chunk is idempotent: it creates or updates.
- Console: right after the upload, all 21 texture ids logged "Asset content representation is being generated" (Roblox
  was still processing them). A later ContentProvider:PreloadAsync of all 21 ColorMaps and the GrassTop Texture returned
  Success 21/21, so this was transient.
- Tint question (issue #5): I put a test Part (Fabric, MaterialVariant "VW_Wool", Color (220,40,40)) in ServerStorage.
  It took the variant (MaterialVariant=VW_Wool, BaseMaterial Fabric, ColorMap set, StudsPerTile 3, Regular), and I
  deleted it (confirmed gone). ServerStorage is not rendered, so no capture could show the colour. From how Roblox custom
  materials work, a part's Color multiplies the MaterialVariant ColorMap (white shows the map's own colours), which is why
  Wool, Bed and Leaves are drawn pale. Conclusion: tinting should work. It is still unverified by eye: the first Bed Wars
  capture in the look pass must show team-coloured wool. If it does not, use the pre-coloured Wool<Team> fallback in spec 8b.

BUILT:
- ScreenGuis: HubHud (lobby HUD, CoreUISafeInsets, DisplayOrder 5), HubPanels (panels, CoreUISafeInsets, 10),
  Moments (moment overlays, CoreUISafeInsets, 20), MatchHud (in-match, CoreUISafeInsets, 4, Enabled=false)
  Elements: 732 GuiObjects (HubHud 66, HubPanels 518, Moments 40, MatchHud 108)   FX templates: 12 (14 emitters)
  Templates edited: none existed; new HubPanels.Templates.{ItemCard, IndexCell}, ReplicatedStorage.Assets.Fx.*,
  ReplicatedStorage.Assets.BlockFaces.GrassTop, MaterialService.VW_* (20)
- Mobile check: 844x390 issues 0, 1920x1080 issues 0, passes 3   Console clean: yes for my chunks. The only errors were
  my two deliberate failing probe ids and two missing engine sounds, all excluded from the kit. Other lines belong to the
  scripter's DataStore and the other tracks.
- The check (ui/99-mobile-check.luau) clones each ScreenGui into fixed 844x332 and 1920x1022 content frames (below the
  58 px top bar) and lets the engine lay them out. It asserts: every GuiButton is at least 44x44; every text box is at
  least 14 px tall and TextFits; nothing is outside the area; nothing drawn sits in the phone jump zone (bottom-right
  180x180). Panels and the CrateReveal dim are exempt from the jump zone because touch controls are off while they show.
  Pass 1 found 10 issues: label boxes at the screen edge, a goal-chip overflow, four class perk lines, one upgrade effect
  line and one bed-state line. All are fixed and re-checked to 0.
- Every Visible=false element stays hidden until MetaUI shows it: all panels, Scrim, TestPricesNote, LeaveQueueButton,
  BlockedNote, every Moment, Refund, BonusLine and XpBar.Gain. MatchHud is Enabled=false.
- Rules held: no TextBox anywhere; at most one UIStroke per element (verified 0 violations); min text 14 everywhere;
  Scale sizes with UISizeConstraint caps. Text on gold, gem or any coloured button is white (#f4f5fa) with a black
  2 px Contextual UIStroke.
- Replay chunks are in T-Interactive/games/voxelwars/ui/, run in name order: 00-prelude (helpers in _G.VWUI),
  01-hubhud, 02-hubpanels-shell (Scrim, PanelTemplate, ModePicker), 03-classes-upgrades, 04-locker-shop, 05-crates-index,
  06-moments, 07-fx (standalone), 08-matchhud, 09-icon-rects, 99-mobile-check. Each write chunk starts with the place
  guard. A ScreenGui chunk destroys and rebuilds its own gui, so replay it only before MetaUI holds references.
- One screen_capture (Edit viewport) taken for the record: the HubHud reads as on the board. No top-bar inset shows in
  Edit, and the icons are empty until the atlas id lands.

ICONS (drawn, NOT uploaded):
- T-Interactive/games/voxelwars/art/icons/atlas.png (1024x448, 102 icons at 64x64, 16 columns). It is the recommended
  single upload. art/icons/64/<IconKey>.png (one file each, if single uploads are preferred) and art/icons/16/ (sources)
  sit next to it. Generator: T-Interactive/games/voxelwars/tools/icons/make_icons.py (seeded geometry, our own art;
  nothing traced). The map is art/icons/icons.json (IconKey -> file + atlas rect).
- Every ImageLabel carries attribute IconKey. ui/09-icon-rects.luau has already set ImageRectOffset and ImageRectSize
  (64x64) on all 146 icon ImageLabels: set=146, missing=0. Once the Game Master uploads atlas.png, set ATLAS_ID in
  ui/09-icon-rects.luau and re-run it. That sets Image on all of them, so no per-icon wiring is needed. Meta.Icons can
  hold the single atlas id.
- IconKeys:
  - HUD and panels: Gold, Gems, Xp, Goal, Classes, Locker, Upgrades, Index, Shop, Crates, Play, Lock, Glow.
  - Match HUD: Heart, Armor, Res_Iron, Res_Gold, Res_Emerald.
  - FX textures: Fx_Leaf, Fx_Confetti (white, for tinting).
  - Classes: Class_<Brawler|Builder|Miner|Scout|Knight|Forager|Medic|Tank>.
  - Items: Item_<Steak|WoodSword|StoneSword|Wool|Wood|Shears|WoodPickaxe|Boots|ChainArmor|IronArmor|IronAxe|GoldenApple>.
  - Modes: Mode_<BedWars|SkyWars|Duels|TNTRun|Spleef|MurderMystery>.
  - Upgrades: Upgrade_<StartBlocks|StartIron|SharpStart|ToughSkin|ApplePouch|GoldRush>.
  - Locker slots: Slot_<Head|NameColor|Title|Frame|KillMessage|DropTrail|Cape>.
  - Crates and packs: Crate_<Wood|Gem>, Pack_<GemPouch|GemSack|GemChest|GemVault>.
  - Cosmetics: Cos_<every one of the 37 Cosmetics.Rows ids> (for example Cos_Head_Crown, Cos_Cape_Starfall,
    Cos_Title_Completionist).

AUDIO (verified, ids appended to content/assets.json verified: 22 -> 34; nothing removed):
- Every id returned ContentProvider:PreloadAsync Success and Sound.IsLoaded with a real TimeLength in this place (Edit).
  rbxassetid ids are Roblox-licensed library uploads (ProSoundEffects, APM Music). rbxasset://sounds/* are engine sounds
  and need no allow-list entry.
- Full table with seconds, suggested volume and speed: T-Interactive/games/voxelwars/ui/audio-kit.json.
- Balance.Audio keys:
  - UiOpen 9126266458, UiClose 9126266458 (speed 0.85), UiTab rbxasset://sounds/switch.wav, Equip rbxasset://sounds/snap.wav.
  - BuyGold 9126073001, BuyGems 9126073001 (speed 1.12), Deny rbxasset://sounds/button.wav,
    CoinTick rbxasset://sounds/clickfast.wav, LevelUp 9126073318.
  - Play rbxasset://sounds/electronicpingshort.wav, MatchFound rbxasset://sounds/victory.wav, CountTick 9113399918,
    CountGo rbxasset://sounds/electronicpingshort.wav (speed 1.25).
  - Hit rbxasset://sounds/hit.wav, Kill rbxasset://sounds/swordslash.wav, Death rbxasset://sounds/uuhhh.mp3,
    BedBroken 9120885006.
  - CrateShake 9126267413, CrateOpen 9126266712, RevealRare 9126073001, RevealEpic 9126073318,
    RevealLegendary 9126073011, RevealMythic 9126073011 (speed 1.15).
  - Victory 9040142241, Defeat 1840076509.
  - HubBed 9112749254 (36 s loop), ShopBell 9114556826 (spot sound).
- Pending: CrateHum (no verified candidate; leave the key out). RevealRelic is not needed (no Relic rarity in v1).
  BuyEmerald is renamed BuyGems.
- Rejected: rbxasset://sounds/swoosh.wav ("not approved for the requester") and rbxasset://sounds/pageturn.wav
  (missing). Neither is used.

PRINCIPLES CHECK:
- 1 World first: PASS — the HUD holds only a wallet, station shortcuts, one goal and PLAY. Panels open only for real
  lists, and every station also has a world prompt (world-builder).
- 2 Show, don't tell: RISK — every icon slot is built and drawn, but the icons stay empty until the atlas upload. Until
  then the station buttons read by colour and label only.
- 3 Every action answers back: PASS (by design) — every handoff row names a motion token, a verified sound key and,
  where it helps, a number or FX. It is not wired yet.
- 4 One clear goal: PASS — one GoalChip (icon, one line, bar); no instruction strip anywhere.
- 5 The fair is alive: PASS (templates) — LeafFall, PortalShimmer, StatueDust and HubBed are ready; placing them is
  the scripter's and world-builder's job.
- 6 Players' words: PASS — g, Gems, LV, "Bots fill in", "Chance per open", "not in this crate", "Gems never expire".
  "Gems" is used in every visible string and "Emerald" only as the Bed Wars ingot. The one percentage, "+5% gold from
  matches", is the upgrade's honest effect.
- 7 Phone first: PASS — the mobile check is 0/0 at 844x390 and 1920x1080. Targets are at least 44 px, nothing sits in
  the top band, and nothing is drawn in the jump zone (the hotbar ends at x 628 and the InfoPanel at y 148).
- 8 Calm, kind and honest: PASS — odds for all six rarities sit before the Open button, with pity and refund lines.
  The Gem Crate's BlockedNote is built. Gem packs say "Coming soon" (no fake Robux price before the pricing gate). The
  CloseButton (52x44) is as large as any buy button. No timers beside purchases. The defeat title reads "Good fight".
- 9 Test hooks never shape the UI: PASS — every hook is a stable Name or attribute (ClassId, UpgradeId, CrateId,
  PackKey, IconKey, Sample). No visible text is a hook.

HANDOFF:
- T-Interactive/games/voxelwars/reports/v1/experience-designer-build.md (this block, build): 61 named elements, 9 moments, 6 open questions
- Wiring conventions:
  - Every button is a TextButton (Text "") with a child TextLabel `Label`: set `<Button>.Label.Text`, never `.Text`.
  - Motion tokens: pop 0.18 Back Out, settle 0.35 Quad Out, leave 0.2 Quad In, count 0.6-1.2 Quad Out,
    float 2-3 s Sine InOut (<6% scale), ease-cam 0.6 Sine InOut.
  - Sound keys are Balance.Audio.<Key>.
  - Sample cards and cells carry attribute Sample=true: destroy them on the first fill. Clone
    HubPanels.Templates.ItemCard / IndexCell, then set Visible=true and the Name ItemCard_<ItemId> / IndexCell_<ItemId>.
  - Icons: once the atlas id lands, set Image on every ImageLabel with IconKey (ui/09). On a cloned card set the
    IconKey, ImageRectOffset and ImageRectSize from art/icons/icons.json (or a Meta.Icons rect table).
- HubHud and its toggles:
  - HubHud <- Player attribute Mode : Enabled=false while Mode is set, true in the hub (MatchHud is the inverse) | motion none | sound none | fx none
  - Wallet.Gold.Amount <- HubGold : "<n>g" with thousands commas; counts up after a reward | motion count | sound CoinTick (max 8/s) | fx none
  - Wallet.Gems.Amount <- Gems : "<n>" | motion count | sound CoinTick | fx none
  - Wallet.Gems.AddButton <- Activated : opens ShopPanel and scrolls to the packs | motion pop | sound UiOpen | fx none
  - Wallet.Level.Text <- AccountLevel : "LV <n>" | motion pop on change | sound none (LevelUp moment plays) | fx none
  - Wallet.Level.XpBar.Fill <- AccountXp / AccountXpNext : Size.X.Scale = ratio | motion count | sound none | fx none
- HubHud buttons:
  - LeftGrid.{Classes,Locker,Upgrades,Index}Button and RightColumn.{Shop,Crates}Button <- Activated : open the matching panel | motion pop (scale 0.94 -> 1) | sound UiOpen | fx none
  - <Button>.Badge (+ .Count) <- Badge_Classes / Badge_Upgrades / Badge_Index / Badge_Crates : Visible when > 0, Count text "n" (max 9). Locker and Shop never badge | motion pop on rise | sound none | fx none
  - LeftGrid.ReservedSlot <- none : stays empty (Quests later) | - | - | -
- HubHud goal, class strip and PLAY:
  - GoalChip (Icon, Text, Bar.Fill) <- GoalText, GoalProgress : Visible = GoalText ~= ""; Bar hidden when progress = -1; Fill = progress | motion settle on change | sound none | fx none
  - ClassStrip.ClassIcon / ClassName / KitSlot1..3.{Icon,Count} <- EquippedClass + Meta.Classes.Rows[id].Kit : class icon and name, three kit icons with counts | motion pop on equip | sound Equip | fx none
  - PlayButton (.Label) <- Activated : opens ModePicker. While queued, Label "IN QUEUE 0:12". Pulses (float scale 1.03) while Matches == 0 | motion float / pop | sound Play | fx none
- HubPanels shell:
  - HubPanels.Scrim <- any panel open : Visible with the panel; Activated closes it | motion settle (fade 0.55) | sound UiClose on close | fx none
  - HubPanels.TestPricesNote <- Meta.PricingPlaceholder and RunService:IsStudio() : Visible in Studio only | - | - | -
  - <Panel>.TitleBar.WalletPills.{Gold,Gems}.Amount <- HubGold, Gems : mirrors the wallet | motion count | sound none | fx none
  - <Panel>.TitleBar.CloseButton <- Activated / Esc / ButtonB : close; one panel at a time; GuiService.TouchControlsEnabled=false while open, restored on close | motion leave | sound UiClose | fx none
  - <Panel> (ModePicker, ClassesPanel, LockerPanel, UpgradesPanel, ShopPanel, CratesPanel, IndexPanel) <- open request : Visible=true, Position from y+0.04 to 0.5 | motion settle | sound UiOpen | fx none
- ModePicker:
  - ModePicker.Body.ModeCard_<ModeId> (Icon, ModeName, Players, Status, Tag) <- Lobby_Snapshot : Status "n in queue" or "Bots fill in"; tap = Queue_Request("Join", id); the queued card's Status reads "Finding players 0:12" | motion pop | sound Play | fx none
  - ModePicker.TitleBar.LeaveQueueButton <- queued state : Visible while queued; tap = leave | motion pop | sound UiClose | fx none
- ClassesPanel:
  - ClassesPanel.Body.ClassCard_<ClassId> (attr ClassId; Icon, Icon.Lock, ClassName, Perk, Kit.Kit1..3, BuyButton) <- snapshot Owned.Classes, Equipped.Class, AccountLevel :
    - BuyButton.Label: "EQUIPPED", "EQUIP", "1,000g", "500 Gems" or "Reach LV 10". Background: gold for Gold prices, gem for Gems prices, slate3 (#323a50) otherwise.
    - Lock is visible when not owned. Border is gold (3 px) on the equipped card.
    - Tap = Class_Unlock or Class_Equip.
    - motion pop | sound BuyGold / BuyGems / Equip / Deny | fx none
- UpgradesPanel:
  - UpgradesPanel.Body.UpgradeCard_<UpgradeId> (attr UpgradeId; Icon, UpgradeName, Pips.Pip1..5, Effect, BuyButton) <- snapshot Upgrades :
    - Pips are visible up to MaxLevel; filled gold up to the level.
    - Effect reads "Next: ...". At max level the button reads "MAX" in slate3.
    - motion pop (new pip) | sound BuyGold / Deny | fx none
- LockerPanel:
  - LockerPanel.Body.Tabs.<Slot>Tab (Icon, Label) <- tap : selected tab is gold with white outlined text, others slate3 | motion pop | sound UiTab | fx none
  - LockerPanel.Body.ItemGrid.ItemCard_<ItemId> (Icon, Icon.Lock, ItemName, Rarity, State) <- snapshot Owned.Cosmetics, Equipped :
    - State reads "Equipped" (gold, 3 px gold border), "Tap to wear" or the source ("Wood Crate" / "Gem Crate" / "Reach LV 5" / "#1 Top Kills").
    - Rarity is coloured. Tap = Locker_Equip(slot, id or false).
    - motion pop | sound Equip | fx none
  - LockerPanel.Body.SeenByOthers (ViewportFrame, Caption) <- equipped look : a clone of the local character, dressed | motion float (slow turn) | - | -
  - LockerPanel.Body.Footer.Hint / Footer.AccountLevel <- selected slot / AccountLevel : spec 4 hint line; "Account LV n" | - | - | -
- ShopPanel:
  - ShopPanel.Body.FeaturedCard (Header, Icon, ItemName, Rarity, Slot, EndsIn, BuyButton) <- snapshot Store : EndsIn reads "New item in 3d" from the real FeaturedEndsAt; BuyButton price, or "OWNED" in slate3 | motion pop | sound BuyGold / BuyGems / Deny | fx none
  - ShopPanel.Body.PackCard_<PackKey> (attr PackKey; Icon, Amount, BuyButton) <- Meta.Products.Packs :
    - BuyButton reads "Coming soon" in slate3 while Enabled=false. Once priced: "R$ <price>" on gem colour, and a tap sends Store_PromptProduct.
    - motion pop | sound UiOpen | fx none
  - ShopPanel.Body.Footer <- static "Gems never expire" | - | - | -
- CratesPanel:
  - CratesPanel.Body.CrateCard_<Wood|Gem> (attr CrateId; Picture, CrateName, OpenButton, BlockedNote, OddsTable.Header, OddsTable.Row_<Rarity>.{Rarity,Chance}, PityLine, RefundLine) <- Meta.Crates.Rows, Pity, PaidRandomAllowed :
    - Chance reads "62%" or "not in this crate". PityLine reads "Epic or better in <n> opens", counting down. RefundLine is static per crate.
    - On the Gem card, when PaidRandomAllowed == false, OpenButton is hidden and BlockedNote is visible.
    - Tap OpenButton = Crate_Open(id).
    - motion pop | sound Deny on refusal | fx none (the reveal plays the moment)
- IndexPanel:
  - IndexPanel.Body.Pages.<Page>Tab (Label, Count) <- snapshot : Count reads "found/total"; the selected tab is gold; opening a tab sends Index_MarkSeen(page) | motion pop | sound UiTab | fx none
  - IndexPanel.Body.Progress.{Text, Bar.Fill} <- page found / total : "Head: 2 / 5 found" | motion count | - | -
  - IndexPanel.Body.PageReward.{Icon, Text, ClaimButton} <- IndexClaimed + thresholds : "Find 3 of 5: +10 Gems"; ClaimButton active (gem colour) when claimable, else slate3; tap = Index_Claim(page, tier) | motion pop | sound BuyGems | fx Confetti (8, gold only)
  - IndexPanel.Body.IndexGrid.IndexCell_<ItemId> (Icon, ItemName, Where) <- owned ids : found = slate2 with a white icon; missing = dark with ImageColor3 #14161e and Where telling the player where to find it | - | - | -
- Moments, the crate reveal (2.0 s):
  - Moments.CrateReveal (Dim, Glow, Crate, Item, ItemName, Rarity, Refund, WearButton, NiceButton) <- Meta_Result("Roll") :
    - 0.0 s: Crate pops in (pop).
    - 0.0-1.2 s: three wobbles, slowing (rotation 8°, 5°, 3°); CrateShake plays on each. Glow takes ImageColor3 = the rarity colour and fades in.
    - 1.4 s: Crate hides and Item rises (settle); CrateOpen plus Fx.CrateBurst (30, tinted to the rarity).
    - 2.0 s: ItemName and Rarity pop with Reveal<Rarity>. Fx.RaritySparkle plays for Legendary and up.
    - Refund line shows on duplicates. WearButton sends Locker_Equip; NiceButton closes.
- Moments, level, rewards and notices:
  - Moments.LevelUp (Title, RewardLine) <- Meta_Result("Reward") with a level gain : banner 2 s after the RewardToast finishes | motion pop | sound LevelUp | fx Confetti (24) + LevelUpRing on the character
  - Moments.RewardToast (Title, GoldLine.Text, XpLine.Text, BonusLine) <- Meta_Result("Reward") in the hub : "+120g" and "+80 XP" count into the wallet; BonusLine "First win today +150g" when it applies; 5 s (UI.ToastSeconds) | motion settle in, count, leave | sound CoinTick | fx none
  - Moments.QueueFound (Text) <- queue -> match : 1.5 s, flashes once | motion pop | sound MatchFound | fx none
  - Moments.Notice (Text) <- Meta_Result("BigRoll") : "<DisplayName> unboxed <Item> (<Rarity>)!" in the rarity colour; 3 s. It shares the banner slot with RewardToast and QueueFound: queue them, one at a time | motion settle / leave | sound RevealRare | fx none
- Moments, match start and end:
  - Moments.Countdown (Number) <- match start : 3, 2, 1, GO, one second each | motion pop | sound CountTick, CountGo | fx none
  - Moments.Victory / Moments.Defeated (Title, GoldLine, XpLine) <- match end : title 3 s, lines count up | motion pop, count | sound Victory / Defeat | fx Confetti on Victory only
- MatchHud, bottom stack:
  - MatchHud.Hotbar.Slot1..9 (Swatch, Icon, Count, Key) <- the Hotbar controller (S13) : same roles as today's Slot frames; selected slot gets a white 3 px Border, others black 2 px | motion pop on select | sound UiTab | fx none
  - MatchHud.Hearts.Heart1..10 <- Humanoid.Health (10 HP per heart) : filled #e0433a, empty #0b0d12; shake on damage | motion pop | sound Hit | fx none
  - MatchHud.ArmorRow.Armor1..10 <- Armor attribute : filled #d8d8d8, empty dark | - | - | -
  - MatchHud.XpBar.{Fill, Level, Gain} <- AccountXp / AccountXpNext, AccountLevel; Gain "+12 XP" pops on a kill | motion pop, count | sound Kill | fx none
- MatchHud, top-right and top-centre:
  - MatchHud.InfoPanel.ModeTimer <- mode + timer : "Bed Wars · 12:41" | - | - | -
  - MatchHud.InfoPanel.Teams.TeamRow1..4.{Swatch, TeamName, BedState} <- the Hud_Scoreboard data : "Bed safe", "No bed · 2" or "Out" | - | sound BedBroken on change | fx none
  - MatchHud.InfoPanel.Stats <- "Kills n · Beds n" | - | - | -
  - MatchHud.InfoPanel.Resources.{Iron, Gold, Emerald}.Count <- Bed Wars Iron, Gold and Emerald attributes : shown in Bed Wars only; hub gold never appears here | - | - | -
  - MatchHud.InfoPanel.LobbyButton (.Label) <- LeaveMatch : desktop text "[L] Lobby" | motion pop | sound UiClose | fx none
  - MatchHud.KillFeed.Line1..3 <- Hud_Notice kill lines (CosmeticService.KillLine) : the newest on Line1; Visible when not empty; fixed TextSize 15 with truncation | motion settle | sound none | fx none
- FX templates:
  - ReplicatedStorage.Assets.Fx.<CrateBurst|RaritySparkle|Confetti|LevelUpRing|StatueDust> (bursts) <- moments : clone once into a pool, then emitter:Emit(emitter:GetAttribute("EmitCount")) | - | - | -
  - ReplicatedStorage.Assets.Fx.<LeafFall|PortalShimmer|DropTrail_Trail_<Leaves|Sparks|Emerald|Ember|Void>> (loops) <- hub trees, the portal face, the drop-in : clone and set Enabled=true; at most 2 LeafFall on screen; DropTrail only while falling into a match | - | sound HubBed (one ambient bed) | -
- Open questions for luau-scripter:
  1. DropTrail: the architecture has CosmeticService put a Trail instance on the HumanoidRootPart "always on". The board
     says the trail follows you as you drop into a match. I built emitter loops named DropTrail_<ItemId>. Please confirm
     which runs, or use both (the Trail in the hub, the emitter during the drop).
  2. PanelTemplate stays in HubPanels (hidden). The seven panels are already concrete clones, so MetaUI should not clone it again.
  3. TestPricesNote sits bottom-centre under the panel. Show it only in Studio while Meta.PricingPlaceholder is true.
  4. The wallet stays top-left on desktop too. The spec allowed a bottom-left stack on wide screens; one place reads
     better. If you want the stack, it is a Position swap on non-touch.
  5. Classes cards show a perk line (Perk) and the price only on the button. Fill Perk from a new Config string per
     class (Meta.Classes.Rows[id].Perk) or keep my samples.
  6. MatchFound uses the engine victory jingle (1.3 s). The APM "Spinning Around" candidate (1839881844) is 5.4 s, too
     long for a UI moment, so it is not in the kit.

ISSUES:
#1 [MEDIUM]: Icons and every station button are blank until the atlas is uploaded
Location: T-Interactive/games/voxelwars/art/icons/atlas.png; every ImageLabel with attribute IconKey (146)
Expected: pictures on every button, card, crate and slot   Actual: rects set, Image ""
Impact: the hub reads by colour and label only, which weakens principle 2
Fix: Game Master — upload atlas.png (one image, 1024x448), PreloadAsync it, add the id to content/assets.json, then set
ATLAS_ID in ui/09-icon-rects.luau and run it (or hand me the id and I run it)

#2 [MEDIUM]: The block-colour tint (Wool, Bed and Leaves over a MaterialVariant) is unverified by eye
Location: MaterialService.VW_Wool / VW_Bed / VW_Leaves; Bed Wars arena wool
Expected: team-coloured wool   Actual: the test part takes the variant and Color; no render was possible in ServerStorage
Impact: if the tint does not multiply, every team's wool looks the same pale grey
Fix: experience-designer (look) — judge the first Bed Wars capture; if it is grey, world-builder or luau-scripter
switches to the pre-coloured Wool<Team> variants (spec 8b fallback)

#3 [LOW]: Buttons have the black outline but not the separate 2 px offset shadow named in "Text on coloured buttons"
Location: every P.button Label (for example HubPanels.ClassesPanel.Body.ClassCard_Builder.BuyButton.Label)
Expected: white text, black UIStroke 2, plus a 2 px black offset shadow   Actual: white text with a black 2 px Contextual UIStroke only
Impact: none on readability (a full outline at Arcade 14+ reads on gold and gem); the shadow would need a second label kept in sync by code
Fix: ui-designer — add a `Shadow` TextLabel under each Label if Aiden wants the extra depth (look pass decides)

#4 [LOW]: No CrateHum spot sound yet
Location: Balance.Audio.CrateHum
Expected: soft hum at the crate stage   Actual: no verified candidate
Impact: the crate stage is quieter than the board says; the HubBed ambience still plays
Fix: experience-designer — next pass picks one; leave the key out until then

WAITING ON AIDEN:
- None

READY FOR REVIEW

---

FIX (look-1 round, 2026-10-29, Studio 1ba306bb-5704-4dfb-87aa-61820d347c2e after the power-cut restart; the place guard
held and all four ScreenGuis, the 20 variants and the Fx folder were intact)

New replay chunk: ui/10-fix-look1.luau. It runs after 00-09 and is standalone and idempotent. It changes only layout
and visual properties, never a Name or the nesting, because MetaUI reads card children with direct FindFirstChild.
ui/99-mobile-check.luau is updated: it is standalone, overscan-aware and gains an icon/text overlap test.

- #4 Glow and dims:
  - HubPanels.Scrim and Moments.CrateReveal.Dim now overscan to Position (-80,-100) and Size (1,+160 / 1,+200), so the
    top band and the side insets dim too. ScreenGuis do not clip, so this needs no reparenting and no ScreenInsets change.
  - CrateReveal.Glow is no longer an atlas cell: IconKey removed, rect zero, Image "".
  - Interim glow with no upload: a GlowRings child of four nested round white layers, fading outward.
  - Final glow: art/icons/glow-soft.png (256x256, white, smoothstep radial alpha, so ImageColor3 tints it to the rarity),
    drawn by me. GAME MASTER: upload it, then set Glow.Image to the id (or set attribute SoftGlowId and re-run chunk
    10), and delete Glow.GlowRings.
- #5 Card overlap:
  - Every card icon now sits in a Scale box with UIAspectRatioConstraint 1 (FitWithinMaxSize), replacing the RelativeYY
    icons that grew wider than their column on tall desktop cards. Text starts at the box's right edge plus padding.
  - ClassCard_*: Icon box 0.30x0.40; ClassName and Perk from x 0.36. Perk is a top-aligned box of 0.42 height (3 lines
    at 14 pt). Kit icons sit bottom-left beside a narrower BuyButton (0.54 wide, still 44 px or more).
  - UpgradeCard_*: Icon box 0.18x0.36; name and Pips from x 0.24, with the Pips under the name; Effect full width
    under the icon.
  - PackCard_*: Icon box 0.30x0.44; Amount from x 0.38.
  - FeaturedCard: Icon box 0.38x0.40; ItemName, Rarity and Slot from x 0.47.
- #6 CrateCard_*:
  - Picture is boxed to its column (0.32x0.42, aspect 1). CrateName sits under it. OddsTable runs from x 0.36 to 0.98.
  - PityLine and RefundLine are full width. OpenButton and BlockedNote are full width at the bottom (0.96x0.19, 48 px
    on phone), so "Open 100 Gems" stays on one line.
- #14 ModeCard_*:
  - Icon box 0.30x0.50 (about 50% of card height); ModeName and Players from x 0.36.
  - Players is one line in the sample ("2-8 · teams").
  - Status is at least 16 pt (UITextSizeConstraint 16-20) and Tag sits at the bottom.
  - LUAU-SCRIPTER: please make the Players string "1-8 · 0 playing" (drop the word "players"). The current text
    "1-8 players · 0 playing" wraps.
- #16 Rarity contrast:
  - The TextOutline on all 18 Rarity labels is now 2.5 (it was 2). The odds rows are darker (#171b26, was slate3), so
    the hues stand out.
  - Rarity colours come from Meta.Rarities. LUAU-SCRIPTER: set Rare to #5AA9FF and Epic to #C07BFF there (the look
    pass's values). I did not touch config.
- Mobile check (engine layout, 844x390 and 1920x1080): 0 issues.
  - Covered: HubHud, all 7 panels shown one at a time with the Scrim, the Gem Crate BlockedNote state, every Moment and
    MatchHud. TextFits, 44 px targets, 14 pt minimum, the area check (Scrim and Dim overscan exempt), the jump zone and
    the new icon/text overlap test all pass.
  - Exempt by design: the corner Count and Key labels that sit over hotbar and kit-slot icons (22 hits).
  - Passes: 2 (Classes needed a second pass to enlarge the icon box).
- Captures taken in Edit: ClassesPanel, CratesPanel and ModePicker after the fix. All panels and the Scrim are set
  back to Visible=false (verified: none visible).

FIX #33 (scripter ask): MatchHud.InfoPanel.Resources.Diamond added (ui/11-diamond-resource.luau), a clone of Iron with
Icon IconKey Res_Diamond (rect 384,384) and Count. The four entries are Iron, Gold, Diamond, Emerald at 0.25 steps,
with icons boxed (aspect 1) so they never overlap the counts. Res_Diamond is a NEW atlas cell, appended last; a pixel
diff confirms no other cell moved. New atlas to upload: art/icons/atlas.png. ReplicatedStorage.Shared.IconRects needs
Res_Diamond = { 384, 384 }. Mobile check with counts at "128": 0 issues at 844x390 and 1920x1080.
