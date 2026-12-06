# Giant Pumpkin release checklist (A3 and A4)

The Game Master runs the preflight first and tells Aiden when the build is frozen. Nothing here goes
live until the last step; every step can be undone (rollback at the bottom).

## Game Master preflight (before Aiden starts)

- All gates green: reviewer PASS (reports/09, reports/12), mirror-gate PASS (latest gate-full-*.json),
  playtester PASS (reports/13), drills D1-D6 PASS (reports/drills.md), computer-player Level completed: yes.
- Studio in Edit; `ServerStorage.AgentHelpers` removed (`scripts/Uninstall.luau`); no `Dev*` attributes on
  ServerStorage; GardenGui carries no attributes; exactly one ProcessReceipt; no TextBox; one SpawnLocation.
- Studio scripts equal the committed mirror (rows hash); commit pushed.
- Product ids resolve (GetProductInfo): 3 passes and 4 developer products for sale.
- Icon (512x512) and thumbnails (1920x1080) in this folder; description.md; questionnaire.md.

## A3: Aiden (about 20 minutes)

1. **Studio:** with Pumpkin Game open and in Edit, press **File > Publish to Roblox** (Alt+P). Wait for
   "Successfully published".
2. **Creator Hub** (create.roblox.com > Creations > Pumpkin Game):
   - **Name and description:** pick a title (Giant Pumpkin Weigh-Off recommended) and paste the description
     from `description.md`.
   - **Icon and thumbnails:** upload `icon-512.png` and the `thumb-*.png` files.
   - **Genre:** Simulation. **Devices:** phone, tablet, computer, console.
   - **Max players:** 6 (one patch per player).
   - **Avatar:** R15 only (Experience Settings > Avatar).
   - **Questionnaire** (Configure > Questionnaire): answer from `questionnaire.md`; the expected label is
     Minimal.
   - **Public:** set the experience Public.
   The Game Master can do the Creator Hub items in your Chrome, confirming each with you, as with the
   storefront. The questionnaire answers and the Public switch stay your explicit yes.
3. Tell the Game Master "published".

## A4: Aiden's live check (about 3 minutes)

Open the game from its Roblox page, plant and harvest a pumpkin (the guide arrow shows the way), leave,
then rejoin. The coins, the seed bag and the planted pumpkins must be the same as when you left.

## Game Master live verification (read-only)

- `games.roblox.com/v1/games?universeIds=10770294697`: name, maxPlayers 6, updated time; visits move after A4.
- `apis.roblox.com/universes/v1/places/94361761899405/universe` = 10770294697.
- Thumbnails API reports the icon Completed; the game-pass list shows the 3 passes and prices.
- The logged-out page `roblox.com/games/94361761899405` shows Play.
- Creator Hub Version History marks the version Published (read-only).
- `node T-Interactive/pipeline/foreman.mjs schema-snapshot T-Interactive/games/giant-pumpkin --stage-version <n> --staged-commit <sha>`.

## Rollback

- Not public yet: nothing to undo.
- Public, but broken: set the experience Private again in Creator Hub (one switch), or restore the
  previous version in Version History.
- Code: `git revert <release commit>`; Studio: re-run the world chunks in `world/` and the UI chunks in
  `ui/` only if the place itself is lost (Team Create keeps it in the cloud).
