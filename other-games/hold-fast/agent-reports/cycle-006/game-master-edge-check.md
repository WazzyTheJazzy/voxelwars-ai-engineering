# Game Master: bug #18 runtime check (cycle 6, 2026-09-26)

Computer-player round 3 passed but took no Guide read while GuideMode was Edge, so the #18 fix (edge
track sized to the arrow's real height) had static evidence only: the scripter swept 6,240 cases, the
review lens swept 43,200, and the check chunk has edge cases 7-10. This is the runtime check.

**Setup.** A play session in Studio 0f455378 (Edit afterwards). AgentControl.teleport put the character
aboard at ship-local (0, 6, -6), which is a fallback, but boarding is not what is under test. The result
was TutorialStep 2, the character facing the bow, and the target (HelmPedestal) behind the camera.

| Case | GuideMode samples | Arrow top | Arrow bottom | Keep-out 0.255..0.615 |
|---|---|---|---|---|
| Desktop layer (1153 px), behind dock | Edge 45/45 | 0.4550 | 0.5450 | inside |
| 320-px layer (client-only test resize), camera low-right | Edge 18 | 0.4782 | 0.6089 | inside |
| 320-px layer, camera low-left | Edge 19 | 0.4782 | 0.6089 | inside |
| 320-px layer, camera right | Edge 19 | 0.4781 | 0.6042 | inside |
| 320-px layer, camera left | Edge 19 | 0.4781 | 0.6040 | inside |

- **Before the fix:** at 320 px the architecture computed the arrow's bottom at 0.6245, over the 0.62
  ActionButton/ReturnButton band. With the fix, the worst reading is 0.6089.
- **Render rate:** 30 fps, so the render-driven placement was live.
- **Cleanup:** the layer size and camera were restored before the session stopped. Studio is back in Edit.

**Verdict:** bug #18 is fixed at runtime.
