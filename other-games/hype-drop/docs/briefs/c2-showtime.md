# HYPE DROP cycle 2 brief: "Showtime" moments (Aiden's picks, 2026-10-26)

Aiden: "I want to include more animations and cutscenes for the user whenever something exciting happens."
From the Game Master's list he picked **1, 2, 3, 6, 7, 8, 10, 11, 12, 13 and 14** (not 4, 5 or 9).

## What already exists (Phase 0, playable and saved)

The six signature moments of architecture.md A:1140-1177 and rev 3 E4-E5 are built: your drop (riser, hush, punch,
lasers, pyro, confetti, LED burst, DJ arms up, payout card), gear arriving on its cable with its test effect, the
headline drop wide shot (SkyRig fan, every booth fires), the DJ VOLT boss on the LED wall (RivalView, tug bar), Moving Day
(a 3 s pull-back and push-in, then the gear roll call), and the combo tier-up fist pump. Captures:
`art/captures/p0/` (with captions). Systems to build on: ClientState cues and signals, CameraRig modes (Booth, Intro,
Wide, Lineup, MovingDay, NoBooth), StageFx (the flash governor `flashAllowed`, gear drivers, RivalView), CrowdFx (tiers,
BulkMoveTo), AnimSync (beat-locked clips, Priority, Reduced Motion), Hud and Notify cards
(`reports/phase0/luau-scripter-3-client-core.md` and `-4-client-show.md`, API FOR LATER RUNS).

## The picked moments

**Big cinematic moments: 3-8 s, played in the gap between songs so they never cost a beat**
1. **Venue unlock, "Welcome to the Club."** The garage door rolls shut, the camera rises through the roof, the new venue
   builds itself piece by piece, its lights snap on one by one, the new crowd floods in from the back, then a title
   card ("THE CLUB · 60 FANS") and the DJ strikes a pose. Replaces or extends Moving Day for your own booth.
2. **DJ VOLT entrance.** The giant LED wall glitches to black, VOLT's visor eyes light up, he points straight at you,
   a "YOU vs DJ VOLT" card with both faces, a 3-2-1 count-in on the beat.
3. **Boss victory.** VOLT does a comic short-circuit spin (silly, not violent), every piece of your gear fires at once,
   your DJ does a victory move, a gold trophy rises onto your nameplate, the camera pushes in. A loss gets a shorter
   cheeky VOLT dance with "Rematch in 3 songs".

**In-the-moment animations: no camera takeover, the player keeps tapping**
6. **Gear unboxing on your jumbotrons.** Your booth's own screens show a close-up of the new piece arriving, a spotlight
   sweeps it, a "NEW GEAR · Laser Rig" stinger, your DJ points at it.
7. **Gear tier-ups** (levels 5, 10, 15, 20, 25): a power-up ring around the piece; it visibly gains beams or sparkle.
8. **"In the zone" at max combo:** a gold trail on the beat ring, the crowd chants HEY on the beat, the DJ head-bangs,
   the camera creeps in slightly.
10. **Fan milestones** (100, 1,000, 10,000): new fans run in from the sides, the pit does a wave, the back rows sway
   phone lights.
11. **Between songs:** the LED wall counts 3-2-1 into the next song with its name and BPM, the DJ waves, the crowd
   claps; this also helps players catch the new beat.

**More moves for the characters**
12. **New DJ moves for the player's avatar** (R15 clips written in code, published to Aiden's account by the Game Master
   through the Clip Editor as in Phase 3): scratching, head-bang, spin, crowd pump, victory pose, bow, plus the owed
   DJ_GrooveRm (Reduced Motion groove at weight 1, report 10). Aiden approved publishing them.
13. **More crowd moves** (Meshy library clips on the FanRig rigs, 3 credits each from the 145 left in his cap):
   clapping, a side-to-side wave, phone-light sway.
14. **VOLT reactions** (Meshy library clips on the Volt rig, 3 credits each): pointing the challenge at you, a cheeky
   dance when he wins, a glitchy defeat spin when he loses.

Meshy library candidates (free lookup, 2026-10-26; previews are GIFs at
`https://cdn.meshy.ai/webapp-assets/feature-demo/animation/preview/biped/<key>.gif`):
- crowd: 405 Joyful Dance with Hand Sway, 415 Happy Sway Standing (base for a phone-light sway with a code-attached
  light), 303 Cheer with Both Hands, 301 Cheer with Both Hands 1, 49 Motivational Cheer, 306 Cheer with One Hand Up
  (no standing clap loop exists: 35 Clapping Run and 299 Stand Clap and Sit Down move or sit);
- VOLT: 72 Dont You Dare (a playful challenge), 79 OMG Groove, 22-24 Funny Dancing 1-3, 74 Gangnam Groove (cheeky win
  dance), 397 360 Power Spin Jump, 384 Quick Step and Spin Dodge (defeat spin, with glitch sparks added in code).
- Already published: Crowd_Groove (65), Crowd_Cheer (298), Crowd_Dance (78), Crowd_FistPump (403), Crowd_Jump (460),
  Rival_Groove (65), Rival_Wave (28), Rival_Bow (41).
- Excluded for the Minimal label: every clip in the Fighting "Dying" and "GettingHit" groups (shot, electrocuted,
  strangled falls).

## The rules (from the brainstorm, Aiden agreed)

- Never take the camera while the player must tap: the big cutscenes play in the gap between songs (SetState "Gap"),
  or on the booth's own screens; a moment that happens mid-track waits for the gap or plays without the camera.
- Long version the first time, a short version after; any tap skips.
- Reduced Motion: camera flights become fades; no shake; the flash governor and the photosensitivity caps (rev 3 E7,
  RB15) hold for every new light, flash and sweep.
- Phone performance: the rev 3 B budgets; nothing new per frame without pooling; Low quality keeps it light.
- Multiplayer: your cutscenes are yours (other players see a light version on your booth, never a camera takeover);
  shared moments (headline, boss) stay shared.
- Kid safety, Minimal: VOLT's defeat is comic (sparks, a dizzy spin), never a fall, injury or explosion; no free text;
  the DisplayName only where the server already shows it.
