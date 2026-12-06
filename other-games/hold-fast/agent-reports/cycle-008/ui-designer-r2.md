=== UI REPORT ===
Cycle: 8 (follow-up — re-taken captures)
Studio: not needed — judged entirely from saved rendered captures (PrintWindow, confirmed genuine
Studio frames by the Game Master and by computer-player-captures.md's own read-back).
Report path: gamemaster/reports/cycle-008/ui-designer-r2.md
Architecture: gamemaster/architecture.md (#27 "wing overlap" ~line 551; Balance.Guide.Trail row
~line 1848; Build Order "M1 LOW round (cycle 8)" step 4 ~line 3393)
Task: short follow-up now that real step 1/2/6/8 frames exist. Does 4/2.5/1 read worse edge-on than
5/3/1 (vs cycle-007 trail-r2-step2-toward-helm.png and trail-r2-step8-before-drop.png)? What does
the step-6 frame show, specifically the large pale-yellow glowing shape at the lower left — a
chevron near the camera, and does it read as an arrow or a glowing slab (NearCameraStuds=9)?

UI DESIGNED: 0 instances changed (judgement-only, no Studio session this cycle).

CAPTURES REVIEWED THIS FOLLOW-UP:
- Cycle 8 (new, 4/2.5/1): trail-c8-step1-spawn.png, trail-c8-step2-bow.png,
  trail-c8-step2-toward-helm.png, trail-c8-step6-capstan.png, trail-c8-step8-before-drop.png — all
  five opened directly and confirmed as real gameplay frames (HUD, character, world geometry all
  present and consistent with computer-player-captures.md's read-back values).
- Cycle 7 round 2 (old, 5/3/1), re-opened fresh for this specific comparison:
  trail-r2-step2-toward-helm.png, trail-r2-step8-before-drop.png.

QUESTION 1 — does 4/2.5/1 read worse edge-on than 5/3/1?

- Step 2, toward the helm (trail-c8-step2-toward-helm.png vs trail-r2-step2-toward-helm.png): NO
  REGRESSION. Both frames are the same tight, mast-occluded framing (the Camera yaw snippet aims at
  the same helm target both times, and the mast fills most of the right half of the shot in both).
  In both, the visible yellow chevron near the top of frame shows a clear stepped/notched left edge
  — a legible staircase silhouette, not a blob — and a second, smaller orange/red chevron is visible
  below it in both, also showing a stepped edge. The cycle-8 chevrons are very slightly narrower, as
  expected from WidthStuds 5→4, but the step notches are just as visible and the overall shape reads
  exactly as "chevron," not "smear," in both versions. The mast occlusion itself (a real yaw/geometry
  interaction, not a width question) is the same in both and is the dominant readability factor here,
  unchanged by #27.
- Step 8, before the drop (trail-c8-step8-before-drop.png vs trail-r2-step8-before-drop.png): NOT
  WORSE — if anything cycle 8 reads more clearly here, though I don't think that's a #27 effect.
  Re-opening trail-r2-step8-before-drop.png fresh for this comparison (rather than relying on my own
  earlier summary of it), I can now see it does NOT actually show a visible trail chevron at all —
  only the docked amber ▼ TargetMarker over the water. My cycle-7-round-2 follow-up report described
  a "chevron visible near the deck edge" there based on computer-player's caption; looking at the
  pixels again directly, I don't see one in that specific frame (it may be present but fully hidden
  behind the avatar/rail at that exact camera angle) — noting the correction for the record.
  trail-c8-step8-before-drop.png, by contrast, shows a bright, clearly-notched magenta chevron
  glowing right at the deck edge next to the character, with a legible stepped top silhouette, plus
  the amber ▼ marker further out over the water. Since NearCameraStuds, LiftStuds and the route logic
  are unchanged by #27, this difference is most likely just a slightly different exact stand
  position between the two captures, not a width effect — but on the direct evidence, cycle 8's
  version is the more legible of the two, not the worse one.
- Verdict on Question 1: 4/2.5/1 does NOT read worse edge-on than 5/3/1 in either available
  comparison. Combined with the earlier spawn (at-a-glance) comparison from my first cycle-8 report,
  I now have a full set of comparisons (spawn, toward-helm, before-drop) and none show a regression.

QUESTION 2 — the step-6 frame and the pale-yellow shape:

trail-c8-step6-capstan.png shows: "Walk the deck while sailing 5/8" HUD, heading 019°, Speed 12
(ship genuinely under way), the character standing near the mast facing aft-ish, a buoy and blue
flag visible on the water to the left, a "Take helm" E-prompt near the bottom centre, and — the
shape in question — a large, soft-edged, pale yellow-white glowing blob low-left of frame, roughly
pentagon-shaped, with no crisp internal detail: no visible row-steps, no directional point, no
banding. It looks nothing like the crisp, sharply-notched chevrons in every other capture reviewed
this cycle (compare directly to the clean stepped edges on the yellow/orange chevrons in
trail-c8-step2-toward-helm.png, opened moments earlier).

My read: this is most likely a real trail chevron, not a rendering artifact, but a badly-read one.
Reasoning:
- Position and colour logic fit: the Guide read at capture time was cue=World:Capstan, route
  Feet>HelmPedestalB>RampTop>RampFoot>MainMastA>MainMastB>Capstan, and the Camera yaw snippet aimed
  the camera AT the Capstan stand point — i.e., forward along the direction of travel, toward the
  far/yellow end of the window. A chevron that's both close to the camera and pale yellow is exactly
  what you'd expect to see close to your feet while you're already most of the way along this route,
  since "near/far" is banded by position in the window (feet=red, target=yellow), not by literal
  camera distance. A pale-yellow blob sitting on the deck near the bottom of frame, right where the
  player is walking, fits that far-band-but-close-to-camera case.
  - No tilt runs at step 6 (TiltSteps={1,2}), so the camera is at its normal walking pitch (15°,
    confirmed in the capture notes) rather than looking down — a much shallower, more edge-on angle
    on a near chevron than the tilted spawn/boarding views get, which is consistent with it reading
    as an oversized soft shape rather than a crisp arrow.
- Alternative explanation considered and thought less likely: a pure lens-flare/bloom artifact from
  the sun. I don't think that's the best explanation here because the shape is deck-attached (it
  sits on the walking surface, not floating independent of geometry) and has an irregular polygon
  outline rather than the round/radial look a sun flare usually has. I can't fully rule it out from a
  still image alone, though, and I want to flag that honestly rather than overstate certainty.
- Either way, the actionable answer to "does it read as an arrow or a glowing slab" is unambiguous:
  it reads as a glowing slab, not an arrow. Whatever it is, it fails the "clear ▲" bar at this
  camera angle.

This is a NearCameraStuds question, not a #27 (WidthStuds/RowNarrowStuds) question — the shape's
problem is size/bloom-at-close-range-without-tilt, not a stepped-edge legibility failure like the
one #27 fixed. I'm treating it as a separate, new LOW observation rather than folding it into the
#27 verdict.

PROPOSALS (Balance key / current / proposed / why):

| Key | Current | Proposed | Why |
|---|---|---|---|
| Guide.Trail.WidthStuds | 4 | 4 (no change) | Confirmed by this follow-up: reads as well as round 2's 5 in both the at-a-glance (spawn) and edge-on/occluded (toward-helm, before-drop) comparisons. No frame shows a stepped-edge legibility problem. |
| Guide.Trail.RowNarrowStuds | 1.5 | 1.5 (no change) | Same evidence — the 0.75-stud step reads as a clear staircase silhouette in every frame checked, including the mast-occluded and grazing-angle ones #27 was specifically written to protect. |
| Guide.Trail.NearCameraStuds | 9 | 12 (worth testing, not a firm request) | New LOW observation, not a #27 finding: at step 6 (no tilt, by design — TiltSteps={1,2}), a chevron that is likely close to the current 9-stud cutoff reads as a large, soft, detail-less glowing blob rather than a legible arrow from the normal 15° walking-camera pitch. Raising the cutoff would drop it from view sooner, trading "one fewer near chevron" for "no near-camera blob." I'm proposing this as a number worth trying, not asserting it's correct — it's based on one frame and a plausibility argument, not a confirmed measurement (I can't rule out the shape being a lighting artifact instead of a chevron). |

VERDICT FOR #27: CONFIRMED CLOSED on the visual side. Across all four comparisons now available
(spawn at-a-glance, step-2-toward-helm edge-on/occluded, step-8-before-drop grazing-angle, and the
original spawn side-by-side from my first cycle-8 report), the 4/2.5/1 arrowhead reads exactly as
well as round 2's 5/3/1 — no regression, at a glance or edge-on, anywhere. I'd sign off on #27 as
FIXED with this evidence. The pale-yellow blob at step 6 is a separate, new LOW finding (near-camera
bloom without a tilt) that doesn't block #27 — it's a NearCameraStuds question for a future cycle,
not a WidthStuds/RowNarrowStuds one.

MOBILE SAFETY: N/A in the GuiObject sense (world geometry, no touch target). 844x390 remains
unverified — no device emulator available this cycle either (same open item as every prior round).

KID SAFETY:
- No change from prior rounds: no free-text, no gambling look, no purchase nudges. Pink-red at the
  feet remains Aiden's own reference choice, never flashes. The step-6 glowing blob is a readability
  issue, not a safety one — it doesn't read as a hazard/flash, just as an indistinct soft shape.
  Minimal label reachable: yes.

ISSUES:
- #1 [LOW]: possible near-camera chevron bloom at step 6 (no tilt).
  Location: trail-c8-step6-capstan.png, lower-left of frame; Guide.Trail.NearCameraStuds (current 9)
  Expected: a legible stepped ▲, as seen in every other reviewed frame.
  Actual: a large, soft-edged, pale yellow glowing blob with no visible row-steps or point.
  Impact: at step 6 specifically (World:Capstan, walking under way, no tilt by TiltSteps={1,2}), a
  near chevron may read as a glowing slab rather than an arrow from the normal walking-camera pitch.
  Low priority: step 6 is a "walk the deck" beat with no critical navigation choice riding on the
  trail reading perfectly, and the ▼ marker / edge arrow are still available as backup cues in other
  steps with the same no-tilt limitation (see my cycle-7-round-2 report's step-8 note).
  Fix: luau-scripter/architect — worth a look at Guide.Trail.NearCameraStuds (try 11-12) in a future
  LOW-priority pass; not urgent and not part of #27's scope. My confidence this is a real chevron
  (vs. a lighting artifact) is moderate, based on position/colour-band reasoning, not a direct
  measurement — a computer-player Visibility-snippet read at this exact position/moment would
  confirm it definitively (Guide.Trail.OnScreenMinChevrons/GuideTrailDrawn would show whether a
  chevron is actually there).

VERIFICATION:
- Instances/properties changed: none (no Studio session this cycle).
- Images opened this follow-up: trail-c8-step1-spawn.png, trail-c8-step2-bow.png,
  trail-c8-step2-toward-helm.png, trail-c8-step6-capstan.png, trail-c8-step8-before-drop.png (all
  five, cycle 8); trail-r2-step2-toward-helm.png, trail-r2-step8-before-drop.png (cycle 7 round 2,
  re-opened fresh rather than relied on from memory). 7 of 7 opened successfully.
- Correction to my own prior report: my cycle-7-round-2 report described trail-r2-step8-before-drop
  as showing "a chevron visible near the deck edge," following computer-player's caption. Re-opening
  it directly for this comparison, I do not see a distinguishable chevron in that frame — only the
  ▼ marker. Noted under Question 1 above; doesn't change any proposal, since NearCameraStuds/route
  logic are untouched by #27 either way.

WAITING ON AIDEN:
- None. #27 is closeable on the evidence here; the new NearCameraStuds observation is a LOW,
  next-cycle candidate, not a gate question.

READY FOR REVIEW
