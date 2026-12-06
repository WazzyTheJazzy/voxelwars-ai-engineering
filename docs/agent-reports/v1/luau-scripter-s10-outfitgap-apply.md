<!-- Filed by the Game Master from luau-scripter's hand-back (its harness forbids report files), 2026-11-14. Condensed; evidence strings verbatim. -->
# R2-S10-OUTFITGAP applied and verified; the remaining Slice 10 stills and checks

- Aiden said "I'm out, go ahead" at 01:43 UTC. Each PC check ran in its own call (Studio in front, no game).
- Session A ran 01:46-01:48 (lock "s10-fix-a 1794620793"). The apply ran in Edit 01:48-01:50. Session B ran 01:51-03:01 (lock "s10-fix-b 1794621056").
- The display slept about 01:58:30-01:58:59 and 02:14-02:50:38; no input was sent.
- Nothing was saved or published.

## 1. Cause confirmed (before applying)
- Setup: t152Begin { stills = true } (Knight outfit). In the Client, the Torso's VW_Skin Left/Right/Back were set to Transparency 1 ("outfit=true hidden=3").
- fix-confirm-before.jpg: garment colour (maroon quilt) fills the strip where the cyan was.
- t152End restored, with differences [].

## 2. Apply (Edit)
- All six bases equaled the run sheet before any write. Each edit list went in by multi_edit, in order.
- Each file read back at its new hash:

| File | New bytes / djb2 |
|---|---|
| Theme | 75538 / 2277711711 |
| SkinLayout | 5353 / 133498875 |
| AnimationPlayer | 75530 / 602696350 |
| CharacterSkin | 15312 / 1246779321 |
| WardrobeStage | 41215 / 2138928853 |
| WardrobeProbe | 81972 / 541958523 |

- After the apply: 146 scripts; the console showed no error.
- The Game Master re-verified at 03:05 UTC: all six OK, StatsService 40407/1721791440, 146 scripts, Workspace 2012, 38 real templates, lock nil.

## 3. Session B (after the fix)

**Stills** (reports/v1/wardrobe-art/s10-w/):
- fix-after-scout-walk-rear34-1..4 and fix-after-tank-walk-rear34-1..3.
- fix-after-tank-pc-100studs, plus a zoom: no z-fighting.
- All 16 W3 outfit stills retaken; the old ones are in scratchpad/frames/w3-prefix/.
- W4 for all 8 classes: front, back, Run, Sprint, Jump_New and the named worst frames. Brawler, Knight front/back and Forager back were retaken from a second match.
- w5-teams: 8 rigs at about 30 studs.
- Result: no cyan on a torso side or arm top; no blue line between the Knight's legs.

**C, face reading on the local rig:**
- No outfit: 37 Textures.
- Knight worn: 21 in total, with no duplicate face/ZIndex:
  - Torso empty;
  - Right Arm Back1, Bottom1, Front1, Right1;
  - Left Arm Back1, Bottom1, Front1, Left1;
  - legs Bottom1.
- Controls:
  - wear "": back to 37;
  - re-wear: 21;
  - respawn (Health 0): the pattern once, 21;
  - room clone: pattern, then all faces, then pattern.

**D, C152Cull:**
```
{"ok":true,"id":"C152Cull","control":{"failed":true,"values":[0,0,0,0,0,0],"skin":0},"real":{"near":[0,0,0,0,0,0],"culled":{"far":true},"far":[1,1,1,1,1,1],"cullStuds":90,"probe":"WearProbe_3","skin":{"far":4,"near":0,"localRig":0},"localRig":[0,0,0,0,0,0]}}
```

**E, streamed pieces on WearProbe_3:** before 0, streaming 4, arrived 0.

**Checks:**
- check C152:
  ```
  {"ok":true,"evidence":"WearMarks 10 of 10; controls=10/10 failed as expected; pending 0; Final=pass | Hinge=pass | Mythic=pass | Hair=pass | Context=pass | Equip=pass | Schema=pass | Cards=pass | Cull=pass | Leftovers=pass","pass":true,"id":"C152"}
  ```
- check C133:
  ```
  {"ok":true,"evidence":"WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=pass | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass","pass":true,"id":"C133"}
  ```
- check C130:
  - with the sale switches on and real Locker clicks: "KitArtMarks 8 of 8; controls=8/8 failed as expected", pass;
  - again with the switches nil: 8 of 8, pass.
- check C125 (C125Cards under RoomOff accepted):
  ```
  {"ok":true,"evidence":"GearMarks 9 of 9; Rows=pass | Mannequins=pass | Hub=pass | Cards=pass | Trial=pass | Hat=pass | FirstPerson=pass | Redress=pass | Match=pass","pass":true,"id":"C125"}
  ```
- C53 panel half (RoomOff): accepted. Judged locally against CHECKS.C53's panel rules: fails []. The full C53 needs the Hotbar and match Shop halves, which were not run.

**Restore:** metaGrant restore ok, forgotten true; player attributes at the baseline.

## 4. world/48 FINAL true
```
{"E3":{"problems":[],"templates":38,"final":true,"standIns":0,"pass":true,"parts":204},...,"E5":{"faults":0,"problems":[],"pass":true,"real":38},"pass":true,"controls":{"E3":true,"E2":true,"E1":true,"E4":true,"E5Part":true,"E5Digest":true,"E5Texture":true}}
```

## 5. End state (Edit, 03:02)
- Lock nil; no strays; VoxelTest has WardrobeUi99 only.
- Workspace 2012; 38 real templates, 0 stand-ins.
- 146 scripts: 140 equal the mirror, and exactly the six fixed files differ (the mirror at base, Studio at new).
- Mirror and mirror-gate not yet run.

## Issues

**#1 MEDIUM: cyan band on the hand end (R2-S10-HANDEND).**
- A cyan band shows on the hand end, which is the arm's Bottom face skin, of rigs in outfits, in close-ups and raised-arm poses.
- Clearest in w4-Forager-worst-leftsleeve-idle.jpg. Also in the w4-Builder, w4-Miner and w4-Tank worst frames, and in w3-Outfit_Scout_TrailRanger-back.jpg.
- It is pre-existing: already in fix-confirm-before.jpg. The fix leaves the arm Bottom texture as it was.
- Filed as R2-S10-HANDEND; diagnose first.

**#2 LOW (method): the run sheet's LoadCharacter control.**
- A raw server LoadCharacter gives an undressed rig: CharacterAutoLoads is off, and dressing runs in CharacterService.
- The respawn route (Health 0) was used instead: the pattern once, 21.

**#3 INFO:** "the default" was read as the TryOnTray RemoveButton with no outfit.

**#4 INFO:** two display sleeps; C130 was rerun after the wake.

**#5 INFO:** t133End read clientState false, because no State reading was forwarded after the hand-back. C133 had already passed 13/13.

**#6 INFO (self-caused):**
- "[Bots] brain error BedWars Network Ownership API cannot be called on Anchored parts" appeared while the match-2 bot roots were anchored for W4 and W5. They were restored before t152End.
- A first grid placed Bot_1 off the island; it respawned undressed and its frames were retaken.

**#7 INFO:** "In a match as" on the worn outfit's card uses the equipped class. The worn outfit was set to "" for the W3 stills.
