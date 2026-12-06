=== CYCLE 7 ROUND 3 PATCHES ===
### S1 — Round 2 record: what "still" and "move the camera" mean
<<<<<<< FIND
It stops for good the moment you move the camera.
=======
It stops for good the moment you move the camera.
    - The camera counts as still while its pitch stays within 0.75° of where the 0.4 s watch started.
    - The ease stops once your pitch input, summed since it began, passes 0.75°. So a slow drag stops it too (review round 3 #1).
>>>>>>> REPLACE
### S2 — validate: one line per failing non-negative key (decision e)
<<<<<<< FIND
- NearCameraStuds, TiltDelaySeconds or TiltMinZoomStuds below 0;
=======
- one line per NON_NEGATIVE key that is below 0: NearCameraStuds, TiltDelaySeconds, TiltMinZoomStuds (scripter decision e);
>>>>>>> REPLACE
### S3 — validate: one line per bad TiltSteps entry (decision e)
<<<<<<< FIND
- a TiltSteps entry that is not a whole number in 1..8;
=======
- one line per TiltSteps entry that is not a whole number in 1..8;
>>>>>>> REPLACE
### S4 — GuideTrail tick: re-find the Humanoid (decision d)
<<<<<<< FIND
- The Humanoid is cached when the root changes.
=======
- The Humanoid is cached, and found again when the root changes or the cached Humanoid leaves the character (scripter decision d).
>>>>>>> REPLACE
### S5 — destroy(): Off stays Off (decision b)
<<<<<<< FIND
- resets the tilt to Idle, ready for a tutorial restart.
=======
- resets the tilt to Idle, ready for a tutorial restart. An Off tilt stays Off for the session; Off comes from TiltEnabled = false or from a tilt error (scripter decision b).
>>>>>>> REPLACE
### S6 — Camera tilt: state gains drift
<<<<<<< FIND
lastSeenPitch, fromPitch, easeFrom, easeTo, startedAt, lastWritten and the bound camera.
=======
lastSeenPitch (the pitch the trigger's watch started at), fromPitch, easeFrom, easeTo, startedAt, lastWritten, drift (your pitch input summed over the running ease) and the bound camera.
>>>>>>> REPLACE
### S7 — Camera tilt: the watch, and early returns restart it (decision c)
<<<<<<< FIND
All of these must hold, and hiddenSince restarts whenever one fails or a frame is skipped:
=======
All of these must hold.
    - The watch stops when a check fails, when a frame is skipped, or when render returns early (not Shown, or no folder, root or HullRoot; scripter decision c).
    - It restarts on the next frame where all of them hold, with hiddenSince = now and lastSeenPitch = pitch.
>>>>>>> REPLACE
### S8 — Camera tilt: trigger check 5 (review round 3 #1)
<<<<<<< FIND
5. |pitch − lastSeenPitch| ≤ TiltInputDeg (you are not tilting the camera yourself);
=======
5. |pitch − lastSeenPitch| ≤ TiltInputDeg, where lastSeenPitch is the pitch the watch started at (review round 3 #1).
       - Failing this check restarts the watch from this pitch. So a slow drag (under TiltInputDeg per frame) never passes for a still camera.
       - Stillness is pitch only: a pure yaw orbit or a zoom does not restart the watch. The ease never touches the yaw, so there is no yaw fight.
>>>>>>> REPLACE
### S9 — Camera tilt: every ease starts drift at 0
<<<<<<< FIND
- fromPitch = easeFrom = lastWritten = pitch, and easeTo = TiltPitchDeg;
=======
- fromPitch = easeFrom = lastWritten = pitch, easeTo = TiltPitchDeg, and drift = 0. Every ease, the restore included, starts drift at 0.
>>>>>>> REPLACE
### S10 — Camera tilt: the ease's stop rule (review round 3 #1)
<<<<<<< FIND
- |pitchDeg(look) − lastWritten| > TiltInputDeg. That means you moved the camera, and it is yours from then on.
=======
- drift += pitchDeg(look) − lastWritten, then |drift| > TiltInputDeg: your pitch input, summed since the ease began, has passed TiltInputDeg (review round 3 #1).
          - A slow drag adds up and stops the ease like a fast one.
          - Engine recompute noise stays near 5e-4° over a whole ease, so a still camera eases exactly as before.
          - The camera is yours from then on.
>>>>>>> REPLACE
### S11 — Camera tilt: a helm sit mid-ease, and first person at the helm (decision a)
<<<<<<< FIND
- So the tilt never outlives the walk to the wheel.
=======
- A sit at the helm while the ease is still Tilting stops the ease where it is: the state becomes Tilted (scripter decision a). This rule then runs. So the tilt is never Tilting at the helm.
    - In first person at the helm, an eased restore stops at once (Done, no write), while the reduced-motion restore writes once. Both are harmless (review round 3).
    - So the tilt never outlives the walk to the wheel.
>>>>>>> REPLACE
### S12 — Camera tilt: a cancelled step-1 tilt
<<<<<<< FIND
- destroy() unbinds and resets to Idle, with no tiltedStep.
=======
- destroy() unbinds and resets to Idle, with no tiltedStep. An Off tilt stays Off (scripter decision b).
    - tiltedStep is per step. So a player who cancels the step-1 tilt can still get one at step 2, and never another (review round 3).
>>>>>>> REPLACE
### S13 — Camera tilt: the one write outside the ease
<<<<<<< FIND
only inside the ease, after the engine camera in that frame.
=======
inside the ease, after the engine camera in that frame, plus the one reduced-motion restore write at the helm tick.
>>>>>>> REPLACE
### S14 — Config: the TiltInputDeg wording
<<<<<<< FIND
a pitch change the tilt did not write is the player's, and the ease stops for good.
=======
the trigger's watch restarts whenever the pitch leaves TiltInputDeg of where the watch started, so a slow drag never passes for a still camera. The ease stops for good once your pitch input, summed since it began, passes TiltInputDeg (review round 3 #1).
>>>>>>> REPLACE
### S15 — Risk Areas: "the next leg" is step 2
<<<<<<< FIND
one more tilt at most, at the next leg.
=======
one more tilt at most, at step 2. The same holds for a player who cancels the step-1 tilt. After step 2 there is no tilt (TiltSteps = {1, 2}).
>>>>>>> REPLACE
### S16 — WAITING ON AIDEN note: {1, 2} is the setting, not an option
<<<<<<< FIND
`TiltSteps = {1, 2}` limits it to the first minute;
=======
`TiltSteps` is {1, 2}, his choice. Adding 5, 6 and 7 would extend it to the deck walk, the anchor and the jump;
>>>>>>> REPLACE
=== DECISION SUMMARY ===
Wording only, with no behaviour change; every FIND occurs once in the current `gamemaster/architecture.md`.
- **Review round 3 #1:** trigger check 5 now reads "within TiltInputDeg of the pitch the watch started at" (S8). The ease's stop rule now reads "your pitch input summed since the ease began passes TiltInputDeg", using a `drift` value reset at every ease start (S6, S9, S10). The same rule is also updated in the Config row (S14) and the round-2 record (S1).
- **Scripter decisions:**
  - (a) a helm sit mid-ease leaves the tilt Tilted, then the restore rule runs (S11);
  - (b) destroy keeps Off (S5, S12);
  - (c) render early returns restart the watch (S7);
  - (d) the Humanoid is found again when the root changes or the Humanoid leaves the character (S4);
  - (e) validate writes one line per failing key or entry (S2, S3);
  - (f) no remaining text implies a tilt at steps 5-7 (S15, S16). The Config row, Fix 2 header, Trail table and Build Order already say {1, 2}.
- **Reviewer notes** now recorded in the Camera tilt entry:
  - stillness is pitch only, and the ease never touches the yaw (S8);
  - a player who cancels the step-1 tilt can still get one at step 2 (S12);
  - in first person at the helm, an eased restore stops at once, while the reduced-motion restore writes once (S11).
  - S13 corrects the "Writes" line, which missed that one reduced-motion restore write.
- **ObstaclePadStuds:** the Config row already says what the new Balance comment says (route clearance; cannot grow because of the helm stand point; 5-wide wings may pass 0.5), so it needs no patch.
=== WAITING ON AIDEN ===
- None
PATCHES COMPLETE
