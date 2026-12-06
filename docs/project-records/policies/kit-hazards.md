# Kit hazards

Applies to every purchased kit in the vault, and most of all to PetSimulator v1.3 (the
Beastlands base). Audited 2026-08-28 across all 275 scripts.

## Destructive one-line edits (never make these on a live game)

- `Data` line 17 `PROFILE_KEY`: changing it wipes all player progress. Line 19 is the
  Studio-only key and is safe for tests.
- `LeaderboardService` line 17 store name and `CountryLeaderboard` line 9: renaming
  resets leaderboards.
- `Permissions.UsePermissions` and `ADMIN_USER_IDS`: if the flag is false, every player
  gets the admin suite (AddCoins, AddGems, every pet, Cmdr, and `TestBuy`, which
  purchases without spending Robux). Ships fail-closed (`true`, `{0}`).
- Kits ship their own `ProcessReceipt`. Adding a second handler (a donation board, a
  new shop) silently steals receipts: the Beastlands Donation Board collision.
- The `Characters` folder must stay in ReplicatedStorage. Unconfigured product ids throw
  expected errors on first launch.
- Kit audio is often not granted to your experience ("not authorized to access asset").
  Replace with ids already authorized, or the ProSoundEffects range.

## The client-driven payment trap

Both PetSim paid flows granted from the CLIENT after `PromptPurchaseFinished`
(Premium eggs via `Remotes.Hatch`, wheel spins via `Remotes.BuyWheelSpin`). A server
gate on those remotes rejects real purchases and eats real Robux. **Grep the client for
who fires a remote, and when, before gating it.** The fix is moving the grant into
`ProcessReceipt`, which `kits/petsim/working` does. Foreman's R2 rule catches the shape.

## Fixed in the patches (see `kits/README.md`)

Free Robux eggs; negative-amount item minting; client-named spin rewards; free paid
spins and the Spins receipt that never resolved; no receipt idempotency (ledger trims
oldest-first); unbounded boosts and the free InfinitePack ladder; self-trade; no
PolicyService (PolicyGate fails closed); coin pickup without an owner check; any pet as
starter.

## Known and NOT fixed

- Golden/Rainbow duplication: a repeated UUID satisfies the count and locked pets
  survive deletion, so the conversion grants a copy while the original stays.
- `Eggs.Hatch` ignores `UnlockedEggs` and `Worlds` (any egg from any world, including
  VIP). Adding the check without seeding Spawn's eggs soft-locks every new player; see
  `games/beastlands/notes/2026-08-28-retention-fixes-unpublished.md`.
- Trading inflates the cross-server `ExistsModule` rarity counter players price on.
- Seasonpass task tables are shared by reference across all players.
- `InfinitePack.GetSlotData` seeds `Random.new(index)` in ReplicatedStorage, so jackpot
  slots are precomputable by clients.
- `EggsConfig` line ~902 never finds a product id for Robux eggs (`No productId found
  for egg: Premium`): the egg-stand Robux path has never worked. The shop UI path does.

## Questionnaire risk inside the kit

`Trade.server.lua` `HandleChatMessage` is a custom, filtered, player-to-player text
channel. That is a Free-Form User Creation risk, the one descriptor that forces 16+.
Recommendation: remove it and rely on Roblox's built-in chat. `Remotes.RenamePet` is
dead code (nothing fires it), so there is no pet-renaming input.

## Steal kits: StealAPet 2.1 and StealAGolem 1.1.1

Read 2026-09-23 from the vault's `.rbxl` files with `tools/rbxl-dump.py` (182 and 221
scripts). Same author, same `CharacterManager` steal flow; the Golem kit is the newer one.

How stealing works (the reusable pattern): a 2 s hold on the pet's ProximityPrompt removes
it from the victim's base and welds a clone to the thief's hand; touching the thief's own
`Center1` pad transfers it. The thief's death or leaving returns it. Golem adds: any
damage while carrying drops it, and an optional night-only steal window
(`GameSettings.EnableDayNightCycle`, off by default). Owners lock their base for 60 s
(60 s cooldown) from a `Close` pad; while locked, laser doors kill non-owners. The victim
gets a "<name> is stealing your <pet>" notice and must be online to be robbed.

- **Duplication (both kits, unfixed):** if the victim leaves while the pet is being
  carried, delivery skips removing it from the victim's save
  (`CharacterManager` StealAPet line 365, Golem line 459) but still grants it to the thief
  (lines 377 / 471). Two friends can copy any pet repeatedly. Fix: take the pet out of the
  victim's data at pickup (escrow) and restore it on every failure path, or refuse
  delivery and restore when the victim is gone.
- **Avatar violence:** laser doors and the HyperlaserGun set `Health = 0`; the Baseball
  Bat deals damage. Expect Mild at least on the questionnaire.
- Deprecated `spawn` / `wait` / `tick` in `BaseController`; Touched-based pads.
