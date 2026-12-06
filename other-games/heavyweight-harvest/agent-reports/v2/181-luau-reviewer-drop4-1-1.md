=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 4.1.1 "the top row yields" (buglist #89), review 181 of step 2 (report 180)
Studio: c434c83a-6f50-40f8-93a5-aefc0a7f4dea (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/181-luau-reviewer-drop4-1-1.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md, section "Drop 4.1.1" (GM decisions 54-55). The contract is reports/v2/179-experience-handoff-drop4-1-1.md.
Task: First review of the yield wiring at fc97449. The purse, the goal chip, the round marker with its caption, and the event chip fade to 0.2 where a fair line's footprint overlaps them. The beats win, panels keep the row solid, and R7 is in. Client only.
Scope: MEDIUM — 8 scripts:
- Hud (1458 lines), FairLife (1250), FolkTalk (696), ClientState (1135), ActionBubble (1069), FairClient (384), Balance (692) and Content (2295).
- I read every hunk of `git diff e925dcb fc97449` (+783/−38), with each new or touched function in full.
- I also read Hud.init to the tail (1375-1458), countTo/floatGain, renderChip's pips and done beat, initMarker, FairClient's start/steps/runSteps/BindToRenderStep, and Fx.tween and its tokens.
Integration points:
- every Transparency writer in the client (grep, cross-checked against report 180's inventory);
- every reader of the HUD-row names;
- ClientState.setHook and openPanelName;
- StarterGui.HudGui's settings and the four units' pieces (Edit);
- the existing unparented NumberValue tween in Hud (_count);
- Balance.Goals.DoneShowSeconds and Motion;
- the gate file and the manifest.
Out of scope: the 45 unchanged scripts. ServerScriptService is byte-identical (`git diff --quiet` exits 0).
Completeness: every changed line was read, and each changed script's tail confirmed (Hud `return Hud` at 1457). Studio's Edit inventory matches:
- 53 scripts with djb2 sum 109,257,557,768, equal to the manifest at fc97449 (53 files, 36,388 lines);
- the eight files are at report 180's bytes and djb2 (Hud 52928/270975396, FairLife 46164/1969798427, FolkTalk 27966/1688957960, ClientState 42794/505138431, ActionBubble 39406/3348170167, FairClient 14718/456813011, Balance 30963/1886358767, Content 80986/3692904096);
- all have `--!strict`;
- the mirror has no local changes;
- there is no DevPlayLock, no Dev* attribute and no AgentHelpers.
Play session: none. Studio was in Edit and no lock was held. Studio does not render, so no Client read was attempted.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (reports/v2/gate-d411-step2.json: 2026-10-17T19:01:30Z, 53 files, 0 findings, 0 blocking; schema v3 63511b45536c0867 unchanged)

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385. The server is byte-identical.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385 (Edit sweep).
- PolicyService: not applicable. There are no paid random items and no trading, and this drop does not change that.
- Free text between players: none. The yield only reads fixed Content lines' bounds. The new hooks are client-local attributes that carry footprint kinds and speaker ids. Player chat bubbles are never a footprint.
- Client-supplied amount/reward/position/outcome: none. There is no remote, no handler and no server change.

VERIFIED CORRECT:
- The state machine against handoff 4.1-5. stepUnit (387-415) checks the cases in this order:

  | Order | Case | What stepUnit does | Lines |
  |---|---|---|---|
  | 1 | hidden | untested; goes full at once (a snap) when it hides | 388-393 |
  | 2 | a panel (openPanelName) or the unit's beat | settles back | 398-401 |
  | 3 | the first overlap | goFaint | 402-404 |
  | 4 | clear for HoldSeconds (0.6) in a row | goFull with settle | 405-413 |

  - firstOverlap (361-385) tests the marker's rect joined with its caption's while the caption shows. It walks YIELD_KINDS, so Bubble wins, then Card, then Badge.
  - meets (351-359) grows the footprint by MarginPx (6), and touching does not count.
  - The appear rule: a unit that turns Visible gets appearUntil = now + SettleSeconds (394-397). An overlap inside that window snaps to faint (goFaint 322), so stepBack, Treats closing, the marker's first result and the event chip's pop never show full and then fade. The purse's first coins come with its gain beat, then fade with leave.
  - Fades reverse and never jump: moveLevel (283-295) cancels the running tween and tweens the driver from where it stands. The only snaps are a hiding unit, the appear rule and ReducedMotion; ReducedMotion snaps but keeps the hold (pcall'd read, 273-279).
  - The hooks are set through ClientState.setHook, which writes only on change (ClientState 362-366). RowYieldUnits is written only on a transition (297-312), and RowYieldRects once a second (439-457).
- Transparency restore:
  - The rests come from capture (221-249) at Hud.init (initYield 1424), on a fresh clone of StarterGui. In Edit the counts are Purse 7, GoalChip 17, RoundMarker 43 and EventChip 10.
  - GainLabel's subtree is skipped, and the chip's own TextTransparency is not a piece (its Text is "").
  - No unit uses legacy TextStrokeTransparency, so every outline is a UIStroke piece.
  - drawPiece (205-210) writes the exact rest at level 1, else 1 − (1 − rest) × level. So settle ends exactly on the authored values, and faint is 0.8 / 0.956 / 0.89 as the handoff's table says.
  - Only one other script writer touches a rest: renderChip's pips, which now go through setRest (251-271, called at 819). setRest updates the rest and draws it at the current level; without a unit it writes directly.
  - My greps agree with report 180's inventory:
    - Hud's other transparency writes are GainLabel (excluded) and BagButton.Glow (not a unit);
    - FairEvents' transparency writes are only its MoonBillboard's;
    - ButtonFeel has none;
    - Fx's are its own clones and floats;
    - Satchel only reads CoinIcon as a fly target;
    - the marker's Glow and the chip's DoneGlow toggle Visible only.
  - Nothing can leave a unit faint or at a wrong value:
    - stepAside hides the chip and marker, which snap full;
    - stepBack and Treats closing take the appear rule;
    - a panel or a beat settles the unit;
    - a dropped source means no footprints, so the unit returns after the hold;
    - a respawn changes nothing, because StarterGui.HudGui has ResetOnSpawn false (Edit), so HudGui is never re-created.
  - The unparented RowYieldLevel tween is the same pattern as Hud's live `_count` coin count-up (156, 679).
- Per-frame cost:
  - Hud.onRender (1307-1321) resets _footprintCount and calls each source with pcall(source, addFootprint), so no closure is built.
  - The sink reuses the _footprints records (417-437) and grows only up to the most footprints ever seen (at most 4).
  - stepUnit builds no table, and once settled it writes nothing; tables are built only on a transition or once a second.
  - A failing source is dropped with a warn, and FairClient's runSteps pcalls each step (356-364), so renderSteps survive.
  - stepUnit, firstOverlap and moveLevel read only keys that exist (RowYield, Motion, Goals.DoneShowSeconds), so they add no error path.
  - While a fade runs it writes 7-43 properties a frame for 0.2-0.35 s.
- The bubble estimate (FairLife):
  - Measuring: measure (420-450) runs once per text, deduplicated by _measured and _measuring, inside task.spawn. It uses pcall around GetTextBoundsParams and TextService:GetTextBoundsAsync, single-line and then wrapped at BubbleWrapPx, in FolkSay's font (captured at 497) or config.FontFace, at config.TextSize.
  - On failure, _measuring is cleared and the bubble keeps the unmeasured 330 × (2 lines + 16) estimate; the next time that line is spoken, it is measured again.
  - The cache holds at most 64 entries and then starts afresh.
  - noteBubble (452-464) runs only after a successful DisplayBubble (476), with the configuration Enabled. Each bubble lives BubbleDuration + 0.5 s (badgeAside's window), and the newest MaxBubbles are kept (at least 1).
  - bubbleFootprint (964-1001) and FairLife.footprints (1003-1018):
    - expired bubbles drop first;
    - nothing is produced beyond MinimizeDistance, behind the camera, with no Head, with the chat disabled, or when nobody is speaking (an early return);
    - the anchor is the head top + UpVector·1 − LookVector·0.1;
    - the stack and caret geometry are named constants with handoff comments, and match 3.2 exactly.
- FolkTalk's footprints (593-603) produce only two things:
  - the card (cardFootprint 551-571), while it is Enabled, within its MaxDistance and in front. It uses the unscaled size (the PopScale floor is 0.01) or the Label's max before it is drawn, from the top down to the tail tip, or down to the plate bottom while the badge is drawn. say() records the person and the offset (190).
  - the talk target's badge (badgeFootprint 573-591), only while `ActionBubble.focusedOffer() == _offer` (ActionBubble 928-930) and badgeShown. So a stale _offerSpeaker never yields the row, and nobody else's tag does either.
  - Neither allocates a table.
- R7: hudBottom (518-541) reads each piece through ClientState.guiRect (532-542), which subtracts GetGuiInset only when the piece's own ScreenGui ignores the inset. On a device, HudGui (IgnoreGuiInset false, ScreenInsets CoreUISafeInsets, Edit) gets nothing subtracted, which matches the old code exactly.
- No new require cycle:
  - Hud adds only GuiService, FairLife adds TextService, and ClientState adds GuiService;
  - FairClient registers the two sources (219, 222), each only if its module is live and before renderSteps is built;
  - FairClient appends Hud.onRender last (333), and steps() keeps it only while Hud is live.
- Config:
  - the five tunables are in Balance.RowYield and the four hook names in Content.Attributes;
  - the only literals in the added code are named constants with handoff comments, and the halving and doubling in the geometry;
  - all eight scripts have `--!strict`.
- Not confirmed (Studio does not render: RenderStepped 0/s, TweenService does not step; report 180):
  - the timed leave and settle fades, and ReducedMotion's snap, in a rendering client;
  - the four cases and the negatives (a)-(e) on phone frames through tools/device-view-v2.luau, including R7 there;
  - the beats in play;
  - the bubble estimate against drawn bubbles (the look pass tunes 330/258);
  - the live card and badge footprints in play.
  These go to roblox-playtester on a rendering Studio. That needs the Game Master's two studio_ui asks to Aiden (decision 55, report 180).

WAITING ON AIDEN:
- None new. The studio_ui asks for a rendering, maximised Studio are already the Game Master's (decision 55, report 180).

FIX ORDER: n/a

VERDICT: PASS
