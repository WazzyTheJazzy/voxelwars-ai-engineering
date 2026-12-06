=== SCRIPTER REPORT ===
Cycle: voxelwars v1, cartoon UI round, look slice Part B
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-look-slice.md
Architecture: C:\Users\aiden\.claude\plans\floofy-wobbling-hamming.md, with reports/v1/experience-designer-ui-art.md sections 4-6 and its SCRIPTER MUST KNOW changes
Mode: E cross-cutting
Task: wire the look slice in code: Shop, passes as UI only, crate reveal, hotbar and hearts.

The code is in Studio and ready for your play check. None of it has run in a real play session, so every client behaviour below is unverified until then. In Edit, on clones with stubbed player and remotes, the storyboard, Shop renderer and MatchHud rows all pass.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.Rewards (ModuleScript, 798 lines) — the crate reveal storyboard, Roll and BigRoll handling, Studio RewardPreview
- StarterPlayer.StarterPlayerScripts.Controllers.RewardFx (ModuleScript, 314 lines) — sprite pool, Flash token bucket, PostPulse under the camera, FlyToWallet, Drive
- StarterPlayer.StarterPlayerScripts.Controllers.WalletDisplay (ModuleScript, 170 lines) — shown wallet numbers: freeze, hold, release with a count; Format and Price moved here from MetaUI
- StarterPlayer.StarterPlayerScripts.Controllers.Sfx (ModuleScript, 59 lines) — plays and preloads Meta.Audio rows

SCRIPTS MODIFIED:
- Controllers.MetaUI (ModuleScript, 1519 -> 1490 lines) — real UIKit, old alias renamed UIHelpers; BindTree on HubPanels and Moments; new Shop renderer; reveal and BigRoll moved out; held wallet, CratesPanel and goal line; setText goes through UIKit.SetText [surgical]
- Controllers.MatchHud (ModuleScript, 669 -> 699 lines) — fillRow on images with a heart pop, hearts and armour through SetIcon, SelectScale on the hotbar, sound through Sfx [surgical]
- Controllers.UI (ModuleScript, 204 -> 207 lines) — LuckiestGuy and FredokaOne added to PreloadFaces [surgical]
- Controllers.UIKit (ModuleScript, 971 -> 975 lines) — `SpinRays(image, degreesPerSecond?)` takes a speed [surgical]
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 1303 -> 1353 lines) — Starter, Passes and PassOrder rows; RevealCommon and RevealUncommon; MatchHud stroke and heart rows; dead rows UI.RevealSeconds and UI.ItemRiseFraction removed [surgical]
- ReplicatedStorage.Shared.Theme (ModuleScript, 473 -> 610 lines) — Theme.Reveal storyboard rows, Fx sub-rows, Motion.Steady, CurrencyIcons, Art.LightBeamPivot [surgical]

REMOTES:
- None added. Existing Store_PromptProduct, Store_Buy, Crate_Open and Locker_Equip keep their payloads. The server's flow and the Roll payload are untouched.

INTERFACE CONTRACT:
- Attributes (Studio only, read on the client, set on the Player from a Client datamodel chunk):
  - `ShopPreview` (boolean) — true shows StarterPackRow, PassesTitle and PassRow inert at R$99, 199 and 299; read by MetaUI. No handler is wired to those buttons, so a click prompts nothing.
  - `RewardPreview` (string) — `"Gem:Mythic"`, `"Wood:Common"`, `"Gem:Rare:dup"`; read and cleared by Rewards. It plays a reveal with a real item, sends nothing to the server and moves no currency. Its WEAR only closes.
- Config keys:
  - Meta.Products.Packs.Starter (Enabled false, ProductId nil, PreviewRobux 99, not in Order)
  - Meta.Products.Passes.VIP and .Gold2x (Enabled false, PassId nil, PreviewRobux 199 and 299)
  - Meta.Products.PassOrder
  - Meta.Audio.RevealCommon and .RevealUncommon (id 9126073001 at Speed 0.9 and 1.05, Volume 0.5)
  - Meta.MatchHud: SelectedStroke #FFE24A at 4, IdleStroke #000308 at 3, SelectScale 1.08, FullImageColor, EmptyImageTransparency 0.25, HeartPopScale 1.25
- Authority: unchanged. The server rolls and pays. Everything here is display: only the real item and refund appear, and no pass or Starter code exists on the server.

INSTANCES CREATED:
- None saved. Test GUIs and clones were destroyed; StarterGui holds HubHud, HubPanels, Moments and MatchHud only. At run time the kit adds FxScale, PopScale and PressScale UIScales and RewardBloom and RewardGrade under the client camera, and Sfx adds Sfx_<key> Sounds under SoundService. All are client only.

ASSETS USED:
- rbxassetid://91950997458872 — LightBeamPivot, the crate beams. All 61 Theme ids and 10 MetaConfig ids are in content/assets.json verified.

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

BUILT AGAINST THE DESIGNER'S LATER CHANGES:
- Beams keep AnchorPoint (0.5, 0.5) and Position 0,0. Size at run time is width 0.38 x Crate width and height 2 x 0.97 x Crate width, growing Size.Y from 0. Read back at 460 px wide: height 892.
- Crate.Image is set from Theme.Art before the overlay shows. Rays spin through SpinRays at the rarity's speed.
- NICE stays at its saved position on a duplicate.
- SetPrice leaves the Icon position alone (checked). It still moves the Label, which is what the designer's Icon placement is computed from.

DECISIONS TO CHECK:
- The goal line also waits while the wallet is held, which the brief did not list. Its text can quote gold ("187 / 1,000g"), so a refund would show through it.
- Low-end means a saved graphics level of 3 or under. Automatic counts as not low-end, so a phone on Automatic gets the full sparkle count and spinning rays.
- MetaUI and MatchHud `sound()` both moved to Sfx.Play, since it was one line each. MetaUI's local setIcon stays for the panels not yet rebuilt.
- The roller's BigRoll is matched by display name. Another player with the same name is only delayed to the end of my reveal.
- An unanswered Open releases the wallet after 3 s (Theme.Reveal.HoldTimeoutSeconds). A Roll arriving later than that holds from the moment it arrives, so a very slow connection could show the price drop early.
- A reveal still open when a match starts closes at once.
- Preview picks a row of that rarity from the chosen crate when one exists, otherwise any row of that rarity (Wood has no Mythic items).

HARNESS: no check changed. C27's 1 s gap relies on the jump, and C43 reads only Lighting; neither has been run.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. djb2 of Studio Source equals the clean copies:
  - Rewards 2693902902, RewardFx 1725283150, WalletDisplay 3860529776, Sfx 1117185229
  - MetaUI 3478632620, MatchHud 2377795541, UI 2898716879, UIKit 62485503
  - MetaConfig 2814941922, Theme 1120218057
- [x] StyLua --check exit 0 and Selene exit 0, zero findings, on all ten files with the game folder's configs.
- [x] Remote cross-reference: no remotes added; the only FireServer in the new modules is the existing Locker_Equip with its existing payload (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no server handlers added or changed
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = unchanged, no data code touched
- [x] No magic numbers outside Theme and MetaConfig apart from structural 0, 0.5, 1 and 2; no loadstring (E3); no permission flag false (E2); no zero ids (C1)
- [x] Instances proved: all four new modules exist under Controllers as ModuleScripts (hash chunk read them by path).
- [x] Storyboard, 54 checks on clones of the real modules and the designer's real CrateReveal: 53 passed. The other read a deferred signal before it ran; re-run after the signal, the interrupted reveal's sound count is 1. Covered:
  - Uncommon and Mythic identical at t=0.6 and t=1.15, including shake size and sound list
  - sound times measured at 0.47, 1.27 and 1.96
  - chest colourway, beams, rays near 30 deg/s, rainbow, atlas item
  - duplicate, tap ignored at 0.05 s and jumping at 0.3 s, reveal sound once
  - new Roll keeping the wallet held, roller's BigRoll held to the end and another player's immediate
  - refused and unanswered Open, wallet count, 40-sprite cap, 3-flash bucket, effects under the camera
- [x] Shop and MatchHud, 29 checks passed on clones with a stubbed view:
  - offers hidden by default and shown at 99, 199, 299 in preview
  - button states Short, AffordableGold, Owned, Normal
  - live pack price through GetProductInfo (read 40; the row is R$49, likely Aiden's Plus discount)
  - hearts dark and popping, armour icons, stroke rows, SelectScale 1.08 moving with selection
- [x] Captures in Edit: Mythic end frame and Shop in preview, both read as intended. Common's values were read back, not captured.
- [x] get_console_output: LogService history has 0 error lines. No Sfx_ Sounds or camera effects left behind by tests. No play session, Save or Publish. src-mirror untouched.
- [ ] Run-time behaviour in a real play session, none of it run:
  - MetaUI.Init with the real PlayerGui: BindTree, Rewards.Init, wallet and goal hold, CratesPanel re-render on release
  - a real Open press, real Roll and BigRoll order, C27's 1 s gap
  - tap to skip through real InputBegan (the handler was called with a stand-in input) and Dim's input sink; WEAR, NICE and press feedback from real clicks
  - hearts, armour and hotbar in a match; Hotbar.Changed driving SelectScale
  - PostPulse's visible effect, RayBurst and sparkle look in motion, FlyToWallet to a real wallet pill
  - sound: nobody has heard any reveal row, including the two new ones
  - phone sizes and touch
- [ ] --strict type check
  No analyzer on this machine; read only.

ISSUES:
#1 [LOW]: Kit buttons elsewhere keep the icon at the far left
Location: UIKit.PriceButton; ui/22-shop.luau places the Icon beside the Label's centre
Expected: one price-button layout.   Actual: the Shop's centred pair lives in the designer's chunk, not the kit.
Impact: a button built from the kit in the rollout will look different from the Shop's.
Fix: luau-scripter — move that Icon placement into UIKit.PriceButton before the rollout builds more of them.

#2 [LOW]: Edit-mode require may serve an older kit
Location: Controllers.UIKit and Shared.Theme, edited in place after the designer's run
Expected: an Edit build chunk sees the current kit.   Actual: Edit's require caches by instance, so a chunk in this Studio session may get the earlier UIKit. Play sessions get the current Source.
Impact: none for play; only a further Edit build this session.
Fix: experience-designer — call UIKit.ReloadTheme() as before; if a chunk needs SpinRays' speed in Edit, require a clone of UIKit.

WAITING ON AIDEN:
- pricing: perks and proposed prices for VIP R$199, 2x Gold R$299 and Starter Pack R$99. Nothing is created, and the rows stay Enabled=false with nil ids.
- questionnaire: the plan's Wood Crate policy change for pass owners may change its answers. It goes to him with the prices at the look gate.

TOTAL: 10 scripts, 6675 lines
READY FOR REVIEW
