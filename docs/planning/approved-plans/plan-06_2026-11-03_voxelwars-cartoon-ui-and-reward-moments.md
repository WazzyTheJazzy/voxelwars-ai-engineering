# VoxelWars: cartoon UI and reward moments

## Context
Aiden sent eight references: a glossy icon sheet, four shop layouts, a modal, and a chest bursting with beams, a rainbow and flying items. He wants "the ui fully implemented" in that look, and the reward system "cleaned up with animations and colorful text/lighting".

Today the UI is pixel-font panels with no central theme, and every reward is a panel that shows and hides, with no tween, particle or flash anywhere.

**His decisions**
- The cartoon look goes everywhere, including the match HUD. The pixel font goes away.
- The Shop adds VIP, 2x Gold and a Starter Pack. Nothing is created on Creator Hub until he OKs perks and prices. Coils, Server Luck and Offline Earnings are out.
- Crates open with a chest burst only: no reel, no slot look.
- Icons come from his Simulator Icon Pack by id, with the missing few drawn to match.

**Publish timing:** the finished fidelity build is saved as v91, not published. Once this work starts, Studio holds half-converted UI until step 3 ends. If he wants the fidelity build live first, he publishes v91 before I start.

## Look
- **Text:** LuckiestGuy for titles and FredokaOne for everything else, white with thick black outlines. Rarity text gets gradients, rainbow for Mythic.
- **Panels:** gradient header with a stud pattern and glossy stripes, thick black border, red rounded X.
- **Cards:** bright gradient, ray burst behind a big icon, lime price button with the Robux icon.
- **Icons:** glossy for currencies, navigation, locks, hearts, packs and crates. Item, class and cosmetic icons stay pixel art inside a glossy well, because they match the Minecraft world.

## Approach
**Theme and kit**
- New `ReplicatedStorage/Shared/Theme.luau`: palette, fonts, stroke and corner tokens, rarity gradients, motion tokens, FX budgets, art ids, `Theme.Icons`. It is shared because server world labels need the fonts too.
- New `Controllers/UIKit.luau`, on top of `UI.Make`: `StudHeader`, `Banner`, `Card`, `PriceButton`, `CloseX`, `RayBurst`, `ThickText`, `SetButtonState`, `SetIcon`.

**Converting the 744 existing GUI objects**
- Restyle in place by name, because scripts find instances by name and the old replay chunks are incomplete. `ui/20-restyle.luau` is an idempotent walker that first clones the four ScreenGuis to `ServerStorage.UIBackup_Pixel`.
- Rebuild only ShopPanel, CrateReveal and the Item Shop from the kit.
- Run-time colour writes move to Theme states: `priceColor` and `setButtonColor` in MetaUI, plus pips, tabs, hearts and slot borders.
- `SnapPixelText` becomes `UI.FitText`.
- Hard-coded fonts in UI, Hud, Hotbar and the world labels (Interact, Kit, ClassService, CosmeticService, LeaderboardService, LobbyService, ShopService) read Theme.
- Old chunks 00-06, 08 and 10-13 move to `T-Interactive/_archive/<date>/` with a manifest.

**Art**
- `tools/ui-art/make_ui_art.py` (PIL, numpy) makes the stud tile, diamond halftone, glossy stripe, ray burst, rainbow arc, beam and sparkle, plus minus, purple gem, redo, revise and armor icons.
- The chest is a Blender toon render, closed and open, in wood and gem colourways, used as 2D sprites. No Meshy credits. A 3D chest in a ViewportFrame can't show particles, and parts in front of the camera would sit behind the dim and rays.
- New ids go in `art/uploaded-ui.json`. New ids and the pack ids in use go in `content/assets.json`.
- `UIKit.SetIcon` replaces `MetaUI:158` and `MatchHud:114`. A row with a pack id sets the full image; anything else falls back to the atlas, so a vanished pack id never leaves a blank.

**Hub Shop:** blue stud header, red X, scrolling sections in this order:
1. Starter Pack row
2. Gamepasses: `PassCard_VIP` (yellow), `PassCard_Gold2x` (green), ghosted big icons
3. Gems: the four `PackCard_*`, lime to yellow with ray bursts
4. `FeaturedCard`

**Bed Wars Item Shop:** a saved `StarterGui.ItemShop` above MatchHud, with new `Controllers/ItemShop.luau` taking over `Hud:397-595`. Scale-sized, phone-safe, 44 px targets, real item icons (`ShopService.catalogPayload` adds `Item`).

**Passes and Starter Pack (proposed, nothing created until his OK)**

| Item | Proposed price | What it does |
|---|---|---|
| Starter Pack | R$99 | 150 Gems plus an exclusive cape and title, one per account. No Gold. |
| VIP | R$199 | VIP badge on the name tag, +10% match XP |
| 2x Gold | R$299 | Doubles match gold; level rewards and refunds excluded |

- New `Services/PassService.luau` ports `giant-pumpkin/.../MonetizationService.luau`: join ownership check with retries, server-side `PromptGamePassPurchaseFinished` re-check, `Pass_<Key>` attributes, Studio `DevOwnedPasses`. Passes are ownership read from Roblox, so no pass grants currency directly. New remote `Store_PromptPass`.
- Starter Pack is a developer product through `ReceiptService`, so its grant stays in `ProcessReceipt` with the ledger. Owning its title is the permanent one-per-account flag, and `StoreService.prompt` refuses after that.
- 2x Gold goes in `RewardService.Compute`; VIP's XP in the same place.
- **Policy catch:** `CrateService` currently promises no Robux value can reach Gold, and Gold buys random Wood Crates. Both passes break that, 2x Gold directly and VIP through level rewards, which pay Gold. So where paid random items are restricted, both passes hide and their perks stay off, and `PolicyGate` applies to Wood Crates for pass owners. Free players keep Wood Crates unchanged. This may change the questionnaire answers, so it goes to him with the prices.
- No schema change: existing ops cover it, `StatsService.luau` stays untouched, and SCHEMA_VERSION stays 3.
- Until he OKs: `Enabled = false` and nil ids. Cards render only with a real id and live price; a Studio-only `ShopPreview` shows inert cards. No "limited time" wording or struck-through prices.

**Rewards**
- New controllers: `Rewards.luau` (queue and tiers, taking `MetaUI:252-384`, `:1330-1369`, `MatchHud:505-548`), `RewardFx.luau` (sprite pool, `FlyToWallet`, `CountUp`, `PopText`, `Flash`, `PostPulse`), `WalletDisplay.luau` (truth minus held), `Sfx.luau` (preloads the `Meta.Audio` rows).

| Tier | Moments | What the player gets |
|---|---|---|
| Big | Crate, Victory, level-up | Rays, rainbow or rarity text, coins flying to the wallet, count-ups, bloom pulse, confetti or ring |
| Big, calm | Defeat | Same staging, no celebration |
| Medium | Purchase, class unlock, upgrade, Index claim | Banner pop, 16-sprite burst, currency flies to the wallet |
| Small | Kill, final kill, bed destroyed, pickups | Colourful pop text, count bump |

- **Chest sequence:** dim, chest drops and shakes, lid opens, beams and rainbow by rarity, the real item arcs out with a name pop. A tap skips. Common and Uncommon get sounds for the first time.
- **No spoilers:** the wallet display freezes on Open, Glow stays neutral until the lid opens, shake and length match for all rarities, and the `BigRoll` announcement waits for the reveal to end.
- **Honesty:** only the real item and real refund appear. No fake items, no rarity ladder. Odds stay on the card before buying. The server roll and C27's 1 s gap are unchanged; a new Roll jumps the current reveal to its end.
- **Lighting:** Bloom and ColorCorrection under `workspace.CurrentCamera`, client only, so C43 is unaffected.
- **Budgets:** at most 3 flashes a second, bursts at most 40 and pooled, a reduced tier for low-end devices, and no flash or shake under `GuiService.ReducedMotionEnabled`.
- **Eliminated players:** they leave after 3 s and miss Defeated today. They get an ELIMINATED title and "Rewards arrive when the match ends", and the later Reward plays as a Medium hub moment. `pendingReward` becomes a queue.
- **Reuse:** existing `Assets.Fx` emitters stay in the world: `LevelUpRing` on the character, `Confetti` at Victory, `CrateBurst` at CrateStage.

## Build order and gates
1. **Foundation:** Theme, UIKit, art and uploads.
2. **Look slice, then stop and show Aiden:** ShopPanel, chest reveal at Common and Mythic, hotbar and hearts, captured at desktop and 844x390. **Gate: he approves the look, perks and prices, and the Wood Crate change.**
3. **Rollout:** restyle walker, run-time overwrites, fonts, world labels, map signs.
4. **Features:** rewards, then Item Shop, then passes (nil ids until he OKs). Then, with his OK at each save, I create the three products in his Chrome.
5. **Sign-off:** review, gate, structural test, full play-through, look pass.

**Who does what:** experience-designer owns art and GUI chunks; luau-scripter is the only script writer; world-builder touches map signs only; ui-designer does a phone pass per slice; luau-reviewer reads per slice. Writers work in Edit in parallel; play sessions run only at slice ends with writers stopped.

**Saving:** I press Save in Studio at each slice end, never Publish, if he OKs that with this plan. I confirm each save in Studio's log and `saved-versions`.

## Critical files
Under `T-Interactive/games/voxelwars/`:
- `src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/`: MetaUI, MatchHud, Hud, Hotbar, UI (edit); UIKit, Rewards, RewardFx, WalletDisplay, Sfx, ItemShop (new)
- `src-mirror/ServerScriptService/Server/Services/`: RewardService, CrateService, ReceiptService, StoreService, ShopService (edit); PassService (new)
- `src-mirror/ReplicatedStorage/Shared/`: MetaConfig, Config, IconRects (edit); Theme (new)
- `src-mirror/ServerStorage/VoxelTest/MetaHarness.luau`: new checks
- `ui/`: 20-restyle (new), 99-mobile-check (extend), 98-theme-lint (new)
- `tools/ui-art/make_ui_art.py` (new), `content/assets.json`, `state.json`, `buglist.md`

## Verification
- **Regression:** C01-C43 in one session. Harness checks read no PlayerGui, only `Head.NameTag.TitleLabel` and `BoardGui`, so those names stay. C34's Map part cap and C43's Lighting check must still pass.
- **New checks:** C44 pass math; C45 `DevOwnedPasses` moves no currency; C46 Starter Pack ledger and refusal; C47 nil-id rows refused; C48 `BigRoll` delay and Wood gating; C49 every `Eliminate` headline has a title row.
- **New tools:** `ui/98-theme-lint.luau` finds no Arcade or PressStart2P. A Studio-only `rewardPreview` plays all rarities and checks sprite counts, flash rate and the final wallet. Check 99 extends to ItemShop.
- **Gates and review:** `foreman.mjs mirror-gate` clean, `Store_PromptPass` hand-audited (remote-audit misses `Net.Get`), look pass with captures of every panel and reward at desktop and 844x390, texture memory re-measured against the 160 MB budget (79.9 MB now, pack image sizes unknown).
- **Cannot be verified here:** sounds need his ears (no one has confirmed hearing them yet) and phone checks are simulated sizes, so both are on his play list.

## Risks
- **Pack rights:** images belong to other uploaders, the pack credits "DevJoob" and no licence is stated. He accepted this. Ids can vanish, which is why the atlas fallback exists. Raised once more at publish.
- **Text fit:** LuckiestGuy may run wide; check 99's TextFits covers it.
- **Big-diff risk:** MetaUI is 1,519 lines and loses its reward code in this round, so each slice is reviewed before the next starts.
