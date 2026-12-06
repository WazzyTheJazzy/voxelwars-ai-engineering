# Save-data preflight: schema baseline dry run and MIGRATIONS[2] on a real v2 save

Game Master, 2026-11-10. Publish-audit-v53.md preflight item 2. Read-only: nothing was written to any DataStore, and no baseline file was written.

## Schema baseline (dry run)
- Command: `schemaSnapshot` imported from `T-Interactive/pipeline/foreman.mjs` (FOREMAN_NO_MAIN=1) with the writer stubbed, `--stage-version 54` (a placeholder), `--staged-commit d1dfc910`.
- Result: it would write `releases/.schema-snapshot.json` with **v3, hash `ac396a5502ad4479`**, commit d1dfc91044664d8450c4718fb1724451754fc516. The gates, the clean-tree checks and schema-guard all let it through.
- Not written. The real baseline needs the Published version number, so it is taken right after Aiden's publish:
  `node T-Interactive/pipeline/foreman.mjs schema-snapshot T-Interactive/games/voxelwars --stage-version <published n> --staged-commit <commit published>`.
  It refuses if StatsService changed after that commit.

## Who has a v2 save
- The live store `VoxelWarsStats_v1` holds **0 keys** (ListKeysAsync, play-session server, 2026-11-10). The Edit datamodel was refused ("Access forbidden"), so this ran in play.
- `p_45671162` has no live record. v53 uses the same store name and key format (`git show 83ba1da0`), so no live player has ever saved a profile.
- **So no live save will need the v2 → v3 upgrade.** Every live save starts at v3, and the publish-audit risk "MIGRATIONS[2] never run on a stored live profile" is empty in practice.

## MIGRATIONS[2] on a real stored v2 save
- Source: Aiden's Studio save `VoxelWarsStats_Studio_v1 / p_45671162`, which has 147 versions (2026-10-29 to 2026-11-10).
- A binary search with GetVersionAsync found version index 5, `08DF35FD23970748.0000000062.08DF3621EA514A8E.01`, saved 2026-10-30T01:05:40Z, as the last v2 version. Index 6 (02:59:55Z) is already v3.
- The record is 1115 bytes of JSON, written by the v2 code before the bump.
- Code that ran: `ServerScriptService.Server.Services.StatsService` Source 40407 bytes, djb2 1721791440. This equals the mirror at d1dfc910.
- Ran on the copy, in memory:
  - `_Test.Migrate` (normalize(migrate)), and `_Test.Load` (the real load transform, lock check included).
  - Each result was then diffed against the v2 copy, and the upgrade was run again on the result.

| Run | Removed | Changed | Added | Second run |
|---|---|---|---|---|
| Migrate | 0 | SchemaVersion 2 → 3 | Equipped.Skin = "", Equipped.Eyes = "", Equipped.Hair = "" | no change (idempotent) |
| Load (status "ok") | 0 | SchemaVersion 2 → 3 | the same three, plus the session Lock {JobId, At} that every load adds | no change |

- The v2 copy was byte-identical after both runs (deepCopy holds).
- **Verdict: PASS.** A real v2 save keeps every key and value. It gains only the three empty look slots and the v3 stamp, and the step is idempotent. This replaces the synthetic-only proof (C21) that luau-reviewer-fidelity.md:193 flagged.

## Cleanup
- The `_G` scratch values were cleared and the play session stopped. No DataStore write was made.
