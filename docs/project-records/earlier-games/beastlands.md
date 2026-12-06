# Beastlands ("Hatch a Beast Army!")

Universe 10339875630, root place 87321991437812. PetSimulator v1.3 kit reskin, live and
monetized (10 gamepasses, 21 developer products, Managed Pricing on all). Live version
52, published 2026-08-28. Admin is gated to Aiden alone (`Permissions.UsePermissions =
true`, `ADMIN_USER_IDS = { 45671162 }`).

**Source of truth is the cloud place in Studio.** There is no Rojo tree. `place/` holds
the only on-disk copy, the 6/16 snapshot, which predates monetization wiring (ShopConfig
ids all 0). Whenever Studio has the game open, export a fresh copy (File > Save to File
As) to `place/beastlands-<yyyymmdd>.rbxl`.

## Contents

- `notes/2026-06-16-reskin-control-sheet.md`: what the reskin renamed
- `notes/2026-08-28-reach-plan.md`, `notes/2026-08-28-storefront-kit.md`
- `notes/2026-08-28-retention-fixes-unpublished.md`: changes to re-apply if not live
- `releases/2026-08-28-v52/`: the four server files shipped in v52

## Rules

- Publishing is Aiden's call. The CI key never points here.
- Before adding a server-side gate to any remote, grep the client for who fires it:
  both paid flows grant from the client after `PromptPurchaseFinished`.
- Never change `Data` line 17 `PROFILE_KEY` (wipes all progress). Line 19 is the
  Studio-only key and is safe for tests.
- Rollback: Creator Hub > Places > Version History > restore, then publish from Studio.

See `../../docs/policies/kit-hazards.md`.
