# Computer player: voxel round sign-off

Filed by the Game Master from the agent's report, 2026-11-03. Build: commit 2423e26, AnimationData ac61bd2f7e1c. Followed the tester's run sheet at the end of `luau-scripter-voxel-slice3.md`.

Level completed: yes

GOAL VERIFICATION: `ServerStorage.VoxelTest` attributes ChecksPassed = 57, ChecksFailed = 0, read on the Server datamodel after the restore step. All 57 `Check_C##` attributes true. No evidence string contained "kept earlier pass". One session: started once, stopped once.

PLAY SESSION STOPPED: yes

## Attempts other than a clean first pass

- **C23, 2 attempts.** Attempt 1 passed vacuously: gold=0 computed=0, because the kill finished under the 10 s reward floor. Attempt 2 after 12+ s: gold=252 computed=252.
- **C50, 2 attempts.** Attempt 1 failed with "no client evidence": a hand-pasted 5.7 KB JSON did not decode, a transport error. ChecksFailed read 1 until the retry. Attempt 2: samples=440, times=10, failed=[], no difference.
- C05 and C06: the bots=2 SkyWars match ended when the killer also fell, restarted with bots=3 as the sheet allows.

## Evidence for the new checks

| Check | Evidence |
|---|---|
| C50 | samples=440 times=10 failed=[] |
| C51 | exits=8 fallback2D=true failed=[] |
| C52 | keys=131 mesh=80 cube=16 head=20 rig=8 atlas=7 v3Live=0 v4Only=31 onAtlas=31 noCell=[] missing=[] |
| C53 | limit=6; Hotbar live 2, loop 0/90, filled=2 changed=true; Shop open=true mounted=6; failed=[] |
| C54 | firstLifeJump=4.30 expected=4.30 |
| C55 | items=37 failed=[] |
| C56 | clips=34 data=ac61bd2f7e1c hits=3 smallestGap=0.505 failed=[] |
| C57 | frames=4 lines=9 failed=[] |

C01-C49: all PASS. C02 attacks=1 dealt 18. C27 rolls=5 pity=2 badRows=0. C28 within 1.0pp over 20000 rolls per crate. C29 sequence=[Error:policy,Roll]. C35 70 calls, server errors=0, no purchase prompt opened or confirmed (junk ids only on the paid remotes). C41 near=ok far=reach wall=los. C42 attack=ok flinch=HitFlinch. C48 bigRoll at 4.57 s (reveal 4.30 s), early=0.

## Disclosed

- During the fidelity UI step the agent ran a probe chunk on the Client that pcall-required CharacterSkin. No side effects found, Remotes stayed at 27, and every later check passed. It did not restart.
- W1, W2, W4 (client module numbers) not run; W3 equivalents captured.

## Issues

1. MEDIUM: C23 passes vacuously when the match is shorter than the reward floor. Third report to hit this. Fix: fail or report vacuous when a winning Duels match with a bot kill computes 0. luau-scripter
2. LOW: `H("stop")` says ok for a stale match id while a queue match is live. luau-scripter
3. LOW: client evidence is hand-copied through the tester. A bad copy gave a false failure. A Studio-only channel would remove the copy. luau-scripter
4. LOW: Swing_2 at 0.28 s: arm level forward, blade straight up. It may read as holding a sword up while punching. Judge in motion. experience-designer
5. LOW: walkthrough documents out of date (Skin_Ember, ItemCard_Skin_Dune, schema 2, old totals). architect

## Console

Only C51's two planned lines, three camera-type lines from `screen_capture`, and two errors from the agent's own malformed probe chunks. No game error or warning.

## The new moments, by eye (stills)

- Hub keeper with prop and HUD: right. The wide shot hides the Upgrades keeper behind his counter.
- Chest reveal end frame, Gem Mythic: right, the best shot of the set. NICE closed it and the HUD returned.
- Panels: Upgrades, Classes, Locker, Index, Shop, Chests render legibly. Chests shows the odds, and the pity counts agree with C27 and C29. Nits: Index and Classes body text is small; the Locker's preview leaves a large empty area under it.
- Match: hotbar and Item Shop right. Held sword almost hidden from behind, clear from the side.
- End of match: PlayLog showed Bot_33 Win_Dance1, Partydude896 and Bot_34 Lose_Slump at the same instant. Held poses read right.

25 screenshots, 0 timed out.

## Restore

Step 1 and `metaGrant restore` both returned AccountLevel 3, HubGold 37322, Gems 3600, Xp 577. Look after restore: Tank, Cape_Starter, Head_KnightHelm, Eyes_Amber, Hair_LongBrown, Frame_Diamond, Name_Emerald, Trail_Sparks, Kill_Thunder, Title_Starter. Hub bots removed. Studio in Edit.

## Not tested

A real second client, a real phone, a real low-end device, first person, a real server. Motion in real time and sound by ear belong to Aiden.
