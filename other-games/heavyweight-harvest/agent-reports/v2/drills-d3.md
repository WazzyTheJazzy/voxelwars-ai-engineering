# Giant Pumpkin drill D9 for v2 Drop 3: result (Game Master, 2026-10-14)

Architecture-v2-drop3 C6 and F: "D9 (signs, free decor, welcome back) re-runs in the Drop 3 state because the signs and decor moved." No other drill re-runs, because no data or purchase code changed.

- **Procedure:** `drills/drills-v2.md` D9 with the `drills.md` server prelude.
- **Session:** one local Studio Play, in the Drop 3 layout applied by the world-builder (reports/v2/90, decision 49: Layout "Drop3", 761 parts, Terrain 1,513,098 cells).
- **Profile:** a new Memory profile, with no Dev attribute set in Edit.
- **Build:** the repo mirror at 9643817 (41 scripts, sum 93,515,017,124).
- **Test account:** the creator, so it owns all three passes (2x growth, +1 slot, Brass Can).

**Verdict: D9 PASS** (the same results as Drop 2's D9 in reports/v2/drills-d2.md).

| Check | Result |
|---|---|
| Signs before any harvest | PASS. Own Patch1: slot 1 open, slot 2's sign SHOWN (the next bought slot), slots 3 and 4 hidden, slot 5 open by the pass (sign hidden). The OwnerSign reads "Partydude896's Patch". |
| A patch nobody owns | PASS. Patches 2-6 each hold their FreeDecor (FreePatchDecor idx 2-6), show no price sign, and their OwnerSign reads "Waiting for a grower / the next player to join gets it". The claimed patch's FreeDecor (idx 1) left for ServerStorage.FreePatchDecor. |
| After 1 weigh-in | PASS. The weigh-in went through the real remotes (Garden_Plant, Garden_Water, Garden_Harvest from the Client; 73 lbs, TutorialStep 3, Coins 73, ContestEntryLbs 73). The signs are the same. The gate rail is enabled (RailFront and RailBack) with the ladder Ribbon item; First, Second and Third are hidden at count 0. 5 FreeDecor remain in Workspace. |
| Welcome back (1 h away, DevHooks Rejoin) | PASS. Ui_Notify row 24 for slot 1 with +330 lbs. The slot-1 proxy `Workspace.ClientFx.Proxies.Proxy_S1` has AwayGainLbs 330. `Workspace.Map.Hub.People.Host` LastLineKey is "HostWelcomeBack". |
| The pass-plot sign's not-owned branch | Not run: this account owns ExtraSlot, as in Drops 1 and 2. `GardenService.signShownFor` is unchanged since v173 (byte-identical). |
| Console | One line, the designed Studio-only "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)". |

After the session: play stopped, get_studio_state shows Edit, Layout "Drop3", no Dev attribute.
