# HYPE DROP — Architecture Document
Cycle: drop-rev3 (design only, no Studio) | Studio: not provided (paper-only; no Studio calls) | Report path: T-Interactive/games/drop/reports/03-architecture-rev3.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2, read in full; also concept.md, experience-spec.md, docs/retention-research.md, kits/README.md, kit-hazards.md, audience-gate.md, luau-notes.md) | Task: TYPE B revision 3 of HYPE DROP. Applies retention rules R1-R8 and Aiden's 2026-10-26 policy (gacha, pay-for-advantage, streak-loss and filtered chat allowed with guardrails). Adds: first-minute win proof; Balance.Assist dynamic difficulty with a server tracker; gate-adjacent generosity; a staged retention ladder; a daily streak with a saver and a floor; a gear gacha (Record Crates) with odds, pity, duplicates and a PolicyService gate; pay-for-advantage rows with separate skill boards; filtered crowd chat and reaction presets; a telemetry list; updated gates; a diff from revision 2. Nothing is priced.
Task type: B | Genre: rhythm clicker / incremental (interface-driven, visually intense), Aiden's, unchanged
HOOK: You're the DJ: tap on the beat to hype your crowd until the beat DROPS and the whole arena erupts, and every upgrade is new stage gear that joins the show.
ORIGINALITY CHECK: PASS
Originality source: online (apis.roblox.com omni-search: revision 1-2's 16 phrasings plus on 2026-10-26 "DJ simulator", "rhythm clicker", "DJ crates", "hype drop", "rhythm spin crates")
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 700 (hard limit 3,000; actual before this cycle 0: no place exists yet)

## CHANGES FROM REVISION 2
Locked by Aiden and not reopened: the title HYPE DROP, the Afterglow look, and keeping gear when you book a venue. The hook, world, part budget (700, worst case 526) and lights budget are unchanged.

1. **Policy (Aiden, 2026-10-26).**
   - Paid random items, pay-for-advantage, streak loss, countdown offers and filtered chat are now in the design.
   - Experience-spec §13 ("no crates, nothing random for Robux, no timers") and revision 2's "Never sold" list are superseded.
   - The content itself stays at Minimal level. Descriptors are declared (Content Label), and the audience is 16+.
2. **R1 first-minute win.**
   - New player attribute `FirstCheersSeconds`: seconds from `DataState = "Ready"` to the first Cheers credit.
   - The walkthrough proves it is ≤ 60. Its steps are reordered so the taps come before any screenshot.
3. **R2 dynamic difficulty.**
   - New `AssistService` and a `Balance.Assist` table: fail streak, a quietly widened Good window, softer meter loss, a drop-quality bonus and a boss clear scale.
   - The tracker counts low-accuracy 32-beat windows, missed drops (meter collapse) and boss losses. It steps back down on recovery.
   - The level is saved. It is never announced.
4. **R3 gate-adjacent generosity.** New `RetentionService` gifts, each once per venue:
   - Encore Tip on a gear stall;
   - Fan Rush plus a free crate on a venue stall;
   - a Hype Shot after 2 boss losses in a row.
   - Each gift is followed by a highlighted next convenience in the Store, never a timer.
5. **R4 ladder.** A table in Retention Design: minutes 0-5, day 1, week 1, and later social.
6. **R5 Gig Days streak (replaces the revision 2 streak).**
   - The first personal drop of each UTC day claims the day.
   - Missing a day drops you to the last 7-day milestone (the floor), never below it.
   - A banked Streak Saver covers up to 2 missed days automatically. One free saver is earned per completed week, and more are a dev product.
   - A broken streak can be restored with a saver within a real 48 h server window.
   - Fan Mail stays as the capped bank.
7. **Gacha: Record Crates.**
   - Each crate rolls a gear Finish: 11 gear × 4 finishes = 44 mods. A finish recolours that gear and adds a % bonus to its effect. No new parts.
   - Odds 70/22/7/1 are shown before every purchase. Pity guarantees Epic+ by the 10th crate and Legendary by the 60th.
   - Duplicates rank a mod up to rank 3, then turn into Vinyl. Vinyl crafts any chosen finish, a deterministic path.
   - Free crates come from play: day 2, day 7, booking a venue, first boss win per venue, and gifts.
   - Paid crates are rolled inside ProcessReceipt. New `PolicyGate` fails closed: the server refuses to prompt, and a race at grant time pays a stated Vinyl amount instead.
   - Restricted players get a non-random Vinyl Pack.
   - New `CrateService`, `CrateFx`, and the `Crate_Open`, `Mod_Equip`, `Mod_Craft` and `Crate_Reveal` remotes.
8. **Pay-for-advantage.**
   - New passes: Fan Club (+25% Fans).
   - New products: Cheers Pack, Hype Hour (a real 30 min timer, ×2 Cheers), Starter Bundle (a real 48 h countdown from first join), Streak Saver, Record Crate ×1 and ×10+1, Vinyl Pack.
   - Every price is a `Balance.Prices` row set to 0 (R$ TBD).
   - All server-side prompts go through one new remote, `Store_PurchaseRequest`.
   - Auto-tap (AutoGroove) is listed as a disabled option; the recommendation is still no.
9. **Separate boards.**
   - New `BoardService` with weekly skill boards, Groove (accuracy) and Boss (hits). Only unassisted runs count, and purchases cannot raise them.
   - An open all-time Headliners board ranks lifetime Fans.
   - The boards show on the wing towers (SurfaceGuis, no parts) and in a BoardsPanel.
10. **Crowd chat.**
    - TextChatService only: bubble chat over the DJs, the chat window docked bottom-right, and a client-side venue tag prefix ("[CLUB]") taken from server data.
    - New `CrowdService` and `Crowd_React`: 8 server-defined reaction presets shown over your booth. Your fans act them out.
    - No custom TextBox, and reactions and chat earn nothing.
11. **R7 telemetry.** The full event list is in Analytics: session length, time-to-first goals, return day, fail streak and assist, gate stalls, first purchase day, crates, streak, offers and social.
12. **Structure.**
    - Remotes: 7 → 14.
    - Scripts: 28 → 36 (new server modules PolicyGate, AssistService, RetentionService, CrateService, BoardService, CrowdService; new client modules CrateFx, ChatDock).
    - Fx templates: 12 → 13 (`FinishSheen`); new `Assets.CratePreview`.
    - Settings: 8 → 10.
    - HUD re-flow: the left column holds SHOP, CRATES, VENUES and STYLE; BOARDS sits under GEAR; the boost buttons and REACT move to a bottom-centre BottomBar; chat docks bottom-right.
    - Schema: still v1 (nothing shipped), with new fields listed in Player Data.
    - The onboarding funnel is unchanged.
13. **Gates.**
    - Pricing is now one entry per product (13).
    - The questionnaire entry is rewritten: paid random items, built-in chat, audience 16+.
    - `studio_ui` adds the TextChatService fallback.
    - Revision 2's pricing entry (state id 5) and questionnaire entry (state id 6) are superseded by the entries below.

## Core Concept
Up to 8 players stand behind DJ decks in a row of booths on one neon club stage after dark, under one giant shared LED wall.

**The beat.** You tap anywhere on the screen in time with the server's DJ set, and a ring closes around your DJ on every beat. On-beat taps earn Cheers, build a combo (which grows a magenta-ultraviolet aura) and fill your HYPE bar.

**Your drop.** A full bar builds a riser. Then comes the hush: 0.4 s of near silence and one white spotlight on you. Then your booth DROPS: lasers, sparks, confetti, the crowd jumping. It pays Cheers and Fans.

**The shared drop.** Every on-beat tap from every player also fills a shared Crowd meter on the LED wall. When it fills, the whole stage gets a HEADLINE DROP.

**Gear and venues.**
- Cheers buy stage gear: voxel models that drop onto your booth on a cable and join the show.
- Fans open the next venue: Garage → Club → Festival → Stadium → Space Stage.
- You keep every piece of gear, so your stage only ever gets louder.

**Record Crates.** They add a collection layer: rare finishes (Ice Laser Rig, Afterglow Bass Stacks) that recolour a piece and boost it.

**Why this angle.**
- Roblox clickers pay per click; here pay comes per beat, so spam fizzles and auto-clickers cannot break the economy.
- Roblox rhythm games are solo or 1v1 lane charts. This is a one-button co-op crowd game with a visible incremental economy.
- Revision 3 keeps the beat as the fun. Crates, passes and the streak sell identity and convenience around it (R6). Skill boards stay pay-neutral, so the competitive layer cannot be bought.

## Originality Check
**Searches.**
- Revisions 1-2: "DROP", "rhythm clicker", "DJ simulator", "beat drop", "hype clicker", "concert simulator", "DJ tycoon", "drop the beat", "bass drop", "hype drop", "crowd hype stage", "hype DJ", "beat drop DJ", "phonk aura DJ", "neon club DJ", "DJ battle rival".
- 2026-10-26 re-check: "DJ simulator", "rhythm clicker", "DJ crates", "hype drop", "rhythm spin crates".

None returned a beat-timed clicker with a shared drop.

**New clusters seen on 2026-10-26.**
- A "spin a card" gacha cluster: Spin a Soccer Card ~834 online / 128K upvotes; Spin Anime Cards ~129; Spin a Form ~34 / 86K; Spin A Pet ~806.
- RoBeats! 🎧 Music + Rhythm + RPG: ~229 online / 441K upvotes.
- Rhythm Wall: ~525 online, new.
- "hype drop" returns only dropper and fall games (DROPPER HELL, Realistic Phone Drop Test ~6.0K, Ball Drop). Our title is the only rhythm result.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Funky Friday (~2.0K online, 1.98M upvotes) | FNF 4-lane arrow charts, 1v1 battles | One button, tap anywhere on the beat; no charts; a friendly computer rival on a shared wall; co-op shared drop; visible gear | Never "Friday", "FNF", "battle", "vs", "arrows"; icon is a voxel DJ under lasers | 8 booths facing one crowd under one LED wall, not battle pads |
| RoBeats! Music + Rhythm + RPG (~229 online, 441K upvotes) | 4-key note charts with song unlock and RPG progression | No lanes or keys; the economy is stage gear you watch build; shared crowd meter | Never "RPG", "beats" in the title, "keys" | Booth row stage show, not a song-select menu |
| [🔥AURA] Phonk Edit Tower (~5.9K online) | Tower obby with phonk music and aura cosmetics | No climbing; the aura is a combo light, never bought or rolled | Never "aura", "phonk", "edit", "mog", "tower" | Locked-camera booth, not a vertical tower |
| [🎃] +1 Aura Per Click (~3.0K online, 407K upvotes) | Click for aura, treadmills, rebirth | Pay only on the beat; no rebirth; venues keep everything | Never "+1", "per click", "aura" | Stage booth, not an obby map |
| Spin a Soccer Card / Spin Anime Cards (gacha cluster) | The roll is the game: spin, collect, sell | Crates are a side layer: finishes for gear you already earned by playing; a deterministic Vinyl craft path; no selling, no trading | Never "spin", "card", "crate", "unbox", "lucky", "roll" in title, description line 1, keywords or icon | No spinner or reel world object; the crate reveal is a 2 s UI card |
| Phonk Clicker (~123 online) / ClickBeats (~74) | Click for cash, upgrades, rebirth; Lucky Blocks | Timing is the skill; one shared server set; boss sets | Never "phonk" or "clicker" in the title | A 3D stage show, not a single button |

**Metadata** (the title is final):
- Description line 1: "Tap on the beat to hype the crowd. Fill the meter and the beat DROPS, and every upgrade adds lasers, sparks and screens to your stage."
- Keywords: rhythm, DJ, beat drop, stage, concert, tap, music, co-op, light show.
- Icon: a voxel DJ with arms up behind a glowing deck in magenta and cyan light.
- Thumbnail: a dim garage booth on the left against a full Space Stage on the right.
- Never in any metadata field: aura, phonk, edit, mog, battle, vs, tower, dropper, spin, card, crate, unbox, lucky, roll.

**Verdict: PASS.** No listed hit shares our loop: per-beat pay, a personal drop plus a shared headline drop, and visible gear. The crate layer borrows the gacha cluster's mechanics only as a side system around gear, with none of its words, so neither metadata nor place structure reads as a reskin.

## Content Label
**Declaration.** The content stays Minimal-grade, as below. It is declared honestly with descriptors, and the audience is 16+ (Aiden's questionnaire gate). The marker line keeps "Minimal" as the content-level target.

**What we will not put in:**
- **Blood or violence:** none. No Health changes, no weapons. Pyro is a spark column and a warm glow.
- **Fear:** none. The night club is always readable (LightFloor). The hush is a single 0.1 s dim before a celebration, never darkness.
- **Romance, crude humour, alcohol, smoking:** none. DJ VOLT is a friendly robot who grins and bows. It is an all-ages dance venue with no bar or bottles, and the fog is stage fog.
- **Music:** instrumental only, licensed Roblox library, no vocal samples.
- **Free-form creation:** no TextBox anywhere, no drawing, no player-written signs.
- **Media feed with rewards:** none.
- **Shame mechanics or fake scarcity:**
  - A broken streak reads "Your streak is at day 7. Restore 5 days?", never "You lost!".
  - Every countdown is a real server timer.
  - Crate reveals never show a fake near-miss (no Legendary sliding past).
  - Close is as visible as Buy.

**Features that raise the label or need a descriptor** (all allowed by Aiden's 2026-10-26 policy):
- **Paid random items:** Record Crate ×1 and ×10, and the Starter Bundle, which contains crates.
  - Odds are shown before purchase, and the server rolls from `Balance.Crates`.
  - A PolicyService gate fails closed (`ArePaidRandomItemsRestricted`). Restricted players see the Vinyl Pack instead.
- **Free text:** Roblox built-in chat through TextChatService only. It is filtered per recipient by Roblox. Bubbles appear over the DJs. A client-side venue prefix comes from server data, never from text. Nothing stores or forwards text.
- **Pay-for-advantage:** 2× Cheers, Fan Club, Cheers Pack, Hype Hour, Hype Shot, Crowd Push, and crate finishes with bonuses. Skill boards exclude all of it.
- **Streak-loss pressure and countdown offers:** the Gig Days floor and repair window; the Starter Bundle's 48 h.
- **Paid trading:** none. No trading of any kind, so `IsPaidItemTradingAllowed` is never needed.

**PolicyService descriptors Aiden declares:** paid random items. Fail closed on error, on missing cache, and inside the grant.

**Photosensitivity** (required, not a questionnaire item):
- No light or UI brightness change faster than `Fx.MaxFlashHz` (3 Hz); lasers sweep at most `Fx.MaxSweepHz` (2.5/s).
- No full-screen white or saturated red flash; no strobes.
- Beat pulses halve above `Motion.BeatHalveAboveBpm`.
- The crate reveal has one glow pulse.
- Reduced Motion follows the device by default.

## Kit Composition
Base: none.
- The petsim kit is built around eggs and trading. It carries a custom trade chat, its own ProcessReceipt and the PROFILE_KEY trap, and `hardened/` is still unbuilt.
- Our crate layer is about 300 lines of new code built on the luau-notes PolicyGate and ProcessReceipt templates. That is cheaper than deleting 250 kit scripts and inheriting their exploits.

Reused studio code (read-only from `T-Interactive/games/giant-pumpkin/src-mirror/`, not a kit):
- `RateLimiter` and `DayMath`: verbatim.
- `PlayerData` port (new field lists).
- `MonetizationService` port: the one ProcessReceipt, receipt ledger, pass cache, `Price_<Key>`.
- `Analytics` port.
- `ButtonFeel` and `Sfx` client ports.

Lessons taken from kit-hazards.md:
- Paid rolls happen inside ProcessReceipt, the shape `kits/petsim/working` gave `Remotes.Hatch`.
- Rolls use a server `Random.new()` that is never seeded from an index or visible state. This is the `InfinitePack` precomputable-slot lesson.

Rewritten: none (no kit).

Hazards to avoid:
- **Second `ProcessReceipt`:** exactly one assignment, in `MonetizationService.init`. Crates and bundles grant through its dispatch table.
- **Client-grant trap:** nothing runs on PromptPurchaseFinished except closing UI. Prompts are issued by the server after `Store_PurchaseRequest`.
- **Custom trade chat:** none. Chat is TextChatService only.
- **PROFILE_KEY:** `Data.StoreName` and the `Boards.StorePrefix` never change after launch.
- **Unauthorized audio:** verified ids only (`content/assets.json`); 0 = silent.
- **`Permissions.UsePermissions`:** not applicable.

## Retention Design
**First 60 s (bounce; R1):**
- **0:00 Spawn.** You spawn behind your deck in a dim purple garage. String bulbs breathe on the beat and 4 friends stand in the pit. The camera eases in from the garage door (`Camera.IntroSeconds`). The 100 BPM Warm-Up plays.
- **On screen** from second one: only the HYPE bar (the visible progress bar), the goal chip "Next: First drop / Tap on the beat" and the beat ring with "TAP" inside. Desktop also gets "SPACE or CLICK on the beat".
- **Windows:** Easy (±0.18 s Good) until the first gear.
- **About 0:03 first tap.** PERFECT in gold, the friends nod, and the first Cheers appear. `FirstCheersSeconds` is recorded; the target is under 10 s and the proof is ≤ 60. After 8 good taps "TAP" fades.
- **About 0:08** combo x2 and a faint aura.
- **About 0:12-0:18 first drop.** The first meter fills ×2. Riser, hush, spotlight, DROP. The Taste: every gear piece shows as a hologram for 8 beats. The payout card follows. Today's Gig Day is claimed: "Gig day 1!".
- **About 0:25-0:40 first gear.** The Light Bar hologram appears at half price. At 50 Cheers its tag turns gold; one tap and it drops in on a cable.
- **About 0:50** second drop.
- Nothing in the first minute mentions crates, prices or offers. The Store, Crates and the Starter Bundle appear at TutorialStep 3.

**Visible progress every 30 s:**
- Cheers tick on every hit; combo steps grow the aura.
- A personal drop comes every 20-40 s early and every 10-20 s with meter gear.
- Fans and the venue bar never go backward.
- The shared Crowd meter brings a headline drop about every 70-110 s.
- The goal chip always names the next thing.
- A gear buy comes every 30-90 s early in each venue.
- Gear level tiers fill at 1/5/10/15/20; the crowd pit fills.
- A DJ VOLT Boss Set comes every 3 tracks.
- The crate collection counter ("Finishes 6/44") moves when crates are opened.

**D1 return reason:** Gig Day 2 pays a free Record Crate. The end-of-drop streak card and the Crates panel say "Tomorrow: free Record Crate". Fan Mail adds offline Cheers, capped at 8 h. Today's Request Track gives ×1.5. The venue bar shows "1,840 / 2,500 👥". Nothing is ever lost.

**Weekly live-ops slot:** Saturday 16:00 UTC (Home traffic peaks on Saturday).
- A "Weekend Headliner" `Content.Tracks` boss row with a guest `Content.Rivals` row, live `availableFrom` Sat 16:00 to `availableUntil` Mon 00:00. Beating it unlocks a limited `Content.Glows` row.
- A `Content.Featured` row: one gear's finishes get `Crates.FeaturedWeight` within their rarity for the same window. The odds table shows the changed per-item odds.
- The weekly boards reset Monday 00:00 UTC.
- All of it is config rows, never a new system.

**R4 staged retention ladder:**

| Stage | Player need (evidence) | Lever in HYPE DROP | Mechanic and config | Telemetry that judges it |
|---|---|---|---|---|
| Minutes 0-5 | Instant progress (papers 1, 3, 7) | HYPE bar from second one; first Cheers < 10 s; first drop < 20 s; first gear < 40 s; Easy windows; Assist | `Meter.FirstDropMult`, `Rhythm.Windows.Easy`, `Assist.*`, goal chip, hologram | Onboarding funnel 1-5, `TimeToFirstCheers`, `TimeToFirstDrop`, `TimeToFirstGear`, `Session1Length` |
| Minutes 5-60 | Goals near the gate (paper 1) | Goal chip ladder; venue bar; Club at about 20 min with a free crate on booking; boss sets; gate gifts | `Content.Venues`, `Generosity.*`, `Content.StreakDays` | `VenueReady`, `CapReached`, `GateStall`, `GenerosityGift`, `AssistStep` |
| Day 1 | A return reason (papers 3, 7) | Gig Day 2 free crate; Fan Mail; Request Track; streak card "Tomorrow: …" | `Streak.*`, `FanMail.*` | `ReturnDay` (D1 bucket), `StreakClaimed` |
| Week 1 | Collection and mastery (paper 2) | 44 finishes with pity and Vinyl craft; 5 venues; boss trophies; Groove personal best; 7-day ladder with Aurora glow and a banked saver | `Content.Finishes`, `Crates.*`, `Boards.*` | `CrateOpened`, `StreakBroken`/`StreakSaved`/`StreakRepaired`, `BossClear`, D2-7 returns |
| Weeks 2-4+ (social) | Ties beat goals late (paper 2) | Weekly Groove and Boss boards on the wing towers; Headliners board; headline co-op bonus; friends bonus; reactions; invites; weekend rival | `Headline.Coop*`, `Social.FriendHeadlineMult`, `Content.Reactions`, `Content.Featured` | `HeadlineCoop`, `FriendsOnServer`, `ReactionSent`, `BoardViewed`, D8-28 returns |

**R5 daily reward decision: a streak with a floor and a saver, plus Fan Mail as the bank.**
- R5 asked for a capped bank. Aiden's 2026-10-26 policy allows streak-loss pressure and asks for a streak with a saver, so Gig Days is a streak. The pre-scale phase tests whether loss aversion lifts D2-7 returns (paper 5's 95% prevalence).
- Harm is limited three ways:
  1. **A floor:** a break drops to the last completed 7-day milestone, never to 0 after week one. Glows, crates and Fan Mail are never taken back.
  2. **Automatic savers:** a banked saver covers up to `Streak.MaxAutoSaveGap` (2) missed days with no click. One saver is earned free per completed week.
  3. **A real 48 h repair window:** a free or bought saver restores the lost days.
- Fan Mail remains the capped bank (8 h of offline income) that never zeroes. A returning player always gets something, even after a break.
- Telemetry `StreakBroken` vs `ReturnDay` tells Phase 3 whether the pressure helps or churns players.

## Core Loop
1. **Tap on the beat.** `Rhythm_TapBatch` sends tap times. The server bounds them, scores the first tap per beat, and judges with your difficulty window plus your quiet Assist bonus. Feeling: in the groove.
2. **Feedback.** The client predicts with the shared `RhythmMath` (same windows, from the `Difficulty` and `AssistLevel` attributes); the server verdict lands about 0.2 s later.
3. **Climb.** Combo, aura, HYPE and Cheers rise, and every hit feeds the Crowd meter. AssistService watches accuracy windows and missed drops.
4. **Your drop.**
   - Riser, hush, DROP; hits pay ×3+ for 8-16 beats.
   - At the end the server pays the burst (×2 for a Perfect downbeat, + the Assist drop bonus) and Fans (×Fan Club, ×Fan Rush).
   - The first drop of the day claims the Gig Day. Feeling: payoff.
5. **Buy gear.** The hologram tag or Gear panel sends `Gear_Buy(index)`. The server checks the venue, the cap and Cheers, and the gear lands on the next downbeat (with its equipped finish). Feeling: my show grows.
6. **Headline drop.** The shared meter fills, the hush plays for everyone, and the camera eases to the lineup. Contributors earn the co-op bonus (+friends bonus). Feeling: we did it together.
7. **DJ VOLT Boss Set** every 3 tracks. A patterned faster track; win at `clearHits` (× the Assist boss scale). Unassisted runs post to the Boss board. Feeling: mastery.
8. **Book the next venue.** `Venue_Book` (intent). Everything is kept; you get ×2 Cheers, cap +5, new gear and a free Record Crate. Feeling: status.
9. **Open a crate** (free from play, or paid). `Crate_Open` sends an intent; the server rolls (pity, rarity, gear); the reveal shows the finish; equip it with `Mod_Equip`. Feeling: my rig is unique.

## Service Architecture
36 scripts.
```
ServerScriptService
  Main (Script)
  Services (Folder)
    PlayerSchema, PlayerData, RateLimiter, Analytics, PolicyGate (ModuleScripts)
    SetService, RhythmService, AssistService, StageService, ProgressionService (ModuleScripts)
    RetentionService, CrateService, BoardService, CrowdService, MonetizationService (ModuleScripts)
ReplicatedStorage
  Shared (Folder)
    Config (Folder): Balance, Content, Products (ModuleScripts)
    RhythmMath (ModuleScript)  DayMath (ModuleScript)
  Remotes (Folder, made at edit time; 14 RemoteEvents):
    Rhythm_TapBatch, Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow, Boost_Use, Ui_Notify,
    Store_PurchaseRequest, Crate_Open, Mod_Equip, Mod_Craft, Streak_Repair, Crowd_React, Crate_Reveal
  Boards (Folder; attributes only, written by BoardService)
  Assets (Folder)
    GearPreview (11 Models), CratePreview (Model "RecordCrate")
    Fx (13 templates: TapSpark, FizzleSpark, AuraWisp, Confetti, PyroBurst, PyroGlow, FogPuff, LaserBeams,
        LightCones, HologramShimmer, GearLand, HeadlineBurst, FinishSheen)
ServerStorage
  Templates (Folder): Gear (11 Models), Venues (5 Models)
  DevHooks (BindableFunction, created by Main only when RunService:IsStudio())
SoundService: DropMusic (+ BuildFilter EqualizerSoundEffect), BeatClick, CrowdBed
Lighting: NightSky (Sky), Atmosphere, StageBloom (BloomEffect), VenueGrade (ColorCorrectionEffect)
TextChatService: ChatVersion TextChatService; BubbleChatConfiguration; ChatWindowConfiguration; ChatInputBarConfiguration
StarterPlayer.StarterPlayerScripts
  DropClient (LocalScript)
  Client (Folder of ModuleScripts): ClientState, BeatInput, MusicSync, CameraRig, StageFx, CrowdFx, HoloShop,
    Hud, Panels, Notify, ButtonFeel, Sfx, CrateFx, ChatDock
StarterGui: TapGui (ScreenGui): TapZone | DropGui (ScreenGui): Hud, panels, cards (UI Brief)
Workspace.Map (Folder): Arena, Wings, Booths (Booth1..Booth8)
```

### Scripts Detail
**Main (Script) — ServerScriptService.Main**
- **Purpose:** boot and the player lifecycle.
- **Boot asserts:**
  - Track windows: every `Content.Tracks` row has `Rhythm.Windows.Easy.good < 30/bpm` and `Windows[row.difficulty].good < 30/bpm`.
  - Store and remotes: `Data.StoreName == "HypeDropPlayer_v1"`; the 14 remotes exist.
  - Templates and assets:
    - every gear row has its `Templates.Gear.<id>`, with BaseParts ≤ `row.parts` and every `row.accentParts` name present as a BasePart;
    - every venue row has its `Templates.Venues.<id>`, with ≤ 6 BaseParts;
    - the 13 Fx names, `CratePreview.RecordCrate` and Booth1..8 exist.
  - Venue tints: every `gradeTint` luma ≥ `LightFloor.MinTintLuma`.
  - Gear cost: `gearCost(row, lastCap−1) < Economy.CheersCap`.
  - Rivals: pixel rows are 12×12.
  - Crates:
    - `Crates.Odds` sum to 1 ± 1e-9;
    - `PityEpicAt < PityLegendaryAt`;
    - `#Content.Finishes == #Crates.Odds`.
  - Products:
    - every `Products.Catalog` row key has a `Balance.Prices` row;
    - a dev-product row has a MonetizationService grant;
    - a pass row has a pass handler.
  - Settings: every `Assist.GoodBonusPerLevel × Assist.MaxLevel` row is finite.
- **Studio:** `lightFloor()` warns on the first failure.
- **Orientation:** sets `StarterGui.ScreenOrientation` LandscapeSensor.
- **Init order:**
  1. PlayerData.init
  2. Analytics
  3. PolicyGate
  4. StageService.init
  5. SetService.init
  6. AssistService.init
  7. RhythmService.init
  8. ProgressionService.init
  9. RetentionService.init
  10. CrateService.init
  11. BoardService.init
  12. CrowdService.init
  13. MonetizationService.init, last, so ProcessReceipt is assigned after every grant target exists.
- **Join** (PlayerAdded, then existing players):
  - leaderstats: IntValue `Cheers`, IntValue `Venue`.
  - Booth: `StageService.assignBooth`; CharacterAdded → `placeAtDeck`.
  - `task.spawn(PolicyGate.load, player)`: non-blocking; false until loaded.
  - `task.spawn(joinData)`, each step through safeCall:
    1. PlayerData.load
    2. markReady (sets `ReadyAt` in memory for `FirstCheersSeconds`)
    3. MonetizationService.onJoin
    4. ProgressionService.onJoin
    5. RetentionService.onJoin
    6. CrateService.onJoin
    7. StageService.applyProfile
    8. AssistService.onJoin
    9. RhythmService.onJoin
    10. BoardService.onJoin
    11. Analytics step Spawn and `ReturnDay`
- **Leave:**
  1. RateLimiter.clear
  2. RhythmService.clear
  3. AssistService.clear
  4. RetentionService.clear (`SessionLength`)
  5. ProgressionService.clear
  6. BoardService.clear (flush)
  7. CrowdService.clear
  8. PolicyGate.clear
  9. MonetizationService.clear
  10. StageService.clear
  11. PlayerData.release last
- **`lightFloor()`:** unchanged from revision 2.
  - `Lighting.Brightness ≥ MinBrightness`.
  - luma(Ambient) ≥ `MinAmbientLuma` and luma(OutdoorAmbient) ≥ `MinOutdoorLuma`, with luma = 0.2126R + 0.7152G + 0.0722B on 0..1 channels.
  - Exposure within [MinExposure, MaxExposure].
  - `VenueGrade.Brightness ≥ 0` and `Contrast ≤ MaxGradeContrast`.
  - `StageBloom.Threshold ≥ MinBloomThreshold`.
  - `Atmosphere.Density ≤ MaxAtmosphereDensity`.
  - Every FrontFill is Enabled with Brightness ≥ MinFillBrightness.
  - Every Garage backdrop light is Enabled.
- **DevHooks ops** (Studio only; each returns a short string):
  - Rhythm and set:
    - Window(name, "slot"|"normal"), AutoGroove(name, bool), Snapshot(name), FillCrowd(), Track(trackId);
    - MathCheck(), LightFloor(), Showcase(bool).
  - Studio grants:
    - Cheers(name, n), Fans(name, n), Gear(name, gearId, level), Venue(name, n): unchanged.
  - Data:
    - Rejoin, Seed, SaveNow, PeekStore, FailNext.
  - Purchases:
    - Receipt(name, key, purchaseId): runs the real ProcessReceipt path with a fake receipt.
    - PassGrant(name, key).
  - Analytics:
    - Analytics Log.
  - **New:**
    - `Crates(name, n)`: free crates.
    - `Vinyl(name, n)`.
    - `Policy(name, "allow"|"deny"|"reload")`: overrides the PolicyGate cache.
    - `Assist(name)`: returns `level/failStreak/recoverStreak/windowHits/windowBeats`.
    - `Assist(name, level)`: forces a level.
    - `Streak(name, days, lastDayOffset, savers)`: seeds a streak to test break, save and repair.
    - `Offer(name, "expire"|"reset")`.
    - `Stall(name, "gear"|"venue"|"boss")`: zeroes the stall timer threshold so the gift fires on the next check.
    - `Boards("flush"|"read")`.

**PlayerSchema (ModuleScript) — ServerScriptService.Services.PlayerSchema** (the foreman.json dataSchemaFile)
- `SCHEMA_VERSION = 1`, `DEFAULTS` (Player Data), `MIGRATIONS = {}`, `export type Profile`. Requires nothing.

**PlayerData (ModuleScript) — ServerScriptService.Services.PlayerData** (Giant Pumpkin port)
- **Field lists:**
  - `SET_FIELDS = { glowsOwned = true, gifts = true }`;
  - `WHOLE_MAP_FIELDS = { gear = true, mods = true, equipped = true }`;
  - nested tables (stats, settings, streak, boosts, crates, pity, offers, assist, best) merge field by field.
- **Public:** init, load, failSession, markReady, update, get, today, canWrite, saveNow, release, dev. Publishes `DataState`.
- **Depends on:** PlayerSchema, Balance, Content.Messages, DayMath, `Remotes.Ui_Notify`.

**RateLimiter (ModuleScript) — ServerScriptService.Services.RateLimiter**: verbatim. `allow(player, key)`, `clear(player)`; gaps from `Balance.RemoteCooldowns`.

**Analytics (ModuleScript) — ServerScriptService.Services.Analytics** (port; R7)
- **Onboarding funnel** (`LogOnboardingFunnelStepEvent`; fixed forever once shipped): 1 Spawn, 2 FirstHit, 3 FirstDrop, 4 FirstGear, 5 SecondGear, 6 FirstHeadline, 7 FirstVenue.
- **Store funnel** (`LogFunnelStepEvent`, funnel "Store", session id = player session GUID): 1 StoreOpened, 2 ProductViewed, 3 PromptShown, 4 PurchaseGranted.
- **Economy events** (`LogEconomyEvent`), four currencies:
  - Cheers: sources Hit, Drop, Headline, Boss, FanMail, Streak, CheersPack, Gift; sink Gear.
  - Fans: sources Drop, Headline, Boss; no sinks, ever.
  - Vinyl: sources Duplicate, Fallback, VinylPack, Streak; sink Craft.
  - Crates: sources Streak, Venue, Boss, Gift, Paid, Starter; sink Open.
- **Custom events** (`LogCustomEvent(player, name, value, customFields)`), defined in the Telemetry table under Data Flow.
- **Privacy:** never logs chat text or any player string except the event name; numbers and enum strings only.
- **Studio:** a ring buffer of `Analytics.StudioLogSize`.
- **API:** `step(player, n)`, `funnel(player, step)`, `economy(...)`, `event(player, name, value, fields?)`.

**PolicyGate (ModuleScript) — ServerScriptService.Services.PolicyGate** (new; the luau-notes template)
- `load(player)`:
  - `pcall(PolicyService.GetPolicyInfoForPlayerAsync)`;
  - `paidRandom = info.ArePaidRandomItemsRestricted ~= true`; any error gives false;
  - sets player attribute `PaidRandomAllowed`.
- `canBuyRandomItem(player)`: false when the cache is missing.
- `clear(player)`. `dev(player, "allow"|"deny"|"reload")`.
- No trading API, because the design has no trading.

**SetService (ModuleScript) — ServerScriptService.Services.SetService**
- **Purpose:** the server's DJ set, the shared Crowd meter and the Boss Set.
- **Beat clock:** beat k is at `TrackStartTime + k×60/bpm` (`workspace:GetServerTimeNow()` time base).
- **`startTrack(rowIndex)`:** gap of `Set.BossGapSeconds` (boss) or `Set.GapSeconds`; SetState "Gap" → "Playing"; publishes track attributes including `TrackRival` and `TrackClearHits`.
- **`nextRow()`:** set rows in order; after every `Set.BossEveryTracks` tracks, the next active boss row; rows outside `availableFrom/Until` are skipped.
- **`onHeartbeat()`:**
  - The beat is computed from time, so a hitch catches up beat by beat.
  - Calls `RhythmService.onBeat(k)` per crossed beat.
  - At `lengthBeats`: calls `RhythmService.onTrackEnd(row)` and then `BoardService.onTrackEnd(row)`, then starts the next track.
- **Crowd and headline:**
  - `addCrowd(n)`.
  - `armHeadline()`: the track's own drop within `Headline.MusicDropWindowBeats`, else the next `Headline.PhraseBeats` multiple ≥ `CountdownBeats` ahead; carry to beat `Headline.CarryStartBeat` of the next track if fewer than `MinBeats` remain.
  - `startHeadline()` / `endHeadline()`.
  - `crowdTarget()` = `BaseTarget + PerPlayerTarget × activePlayers`, fixed when a build starts.
- **Daily and weekly rows:**
  - `dailyRequestRow()` = (DayMath today % set rows) + 1.
  - **New:** `featuredRow()`: the active `Content.Featured` row (by `availableFrom/Until`), published as RS attribute `FeaturedGear` ("" if none).
- `dev(op, ...)`.
- **Depends on:** Balance, Content, DayMath, RhythmService (lazy), BoardService (lazy), Analytics.

**RhythmService (ModuleScript) — ServerScriptService.Services.RhythmService**
- **Purpose:** scoring and per-player rhythm state.
- **In-memory state per player:** lastTapTime, lastScoredSlot, combo, missedRun, meter, dropArmed, dropStart/dropEnd, lastDropEnd, dropHits, dropPerfectDownbeat, cheersCarry, recentTaps, headlineHits, bossHits, lastActiveAt, devWindow, autoGroove.
  - **New:** `trackPerfects`, `trackGoods`, `trackTapBeats`, `trackAssisted` (any AssistLevel > 0 or DevWindow during the track), `firstCreditDone`.
- **`onTapBatch(player, taps)`:** the handler; validation in Data Flow.
- **`scoreTap(player, t)`:**
  - tAdj = t − offsetSeconds(audioOffset); k = slotOf; first tap per slot only.
  - A rest beat is a miss (except while tutorialStep < DoneStep).
  - Judged with `RhythmMath.windows(difficulty, AssistService.level(player), row.bpm)`.
  - **Hit:** combo +1; meter + `meterGain × AssistService.gainScale(player)` unless armed, in a drop, or in a boss after tutorial step 2; `credit(perHit)`; crowd +1; drop, boss and headline hit counters; track counters.
  - **Miss:** combo 0; meter − `Meter.LossPerMiss × AssistService.missLossScale(player)`.
  - Every judged tap beat: `AssistService.onBeatResult(player, hit, meterFraction)`.
- **`onBeat(k)`:**
  - **Per active player:** slot k − ScoreLagBeats closes; a tap beat with no scored tap → missedRun +1 and `AssistService.onBeatResult(player, false, …)`. Passive `credit(passivePerBeat)`.
  - **Drop scheduling:** unchanged; start = `nextBar(k + Meter.RiserBeats)`, end = start + `dropBeats(sums)`, carry to the next track if needed.
  - **At drop start:** meter 0, stats.drops +1, tutorial 1→2, Analytics FirstDrop, `RetentionService.onDrop(player)` (Gig Day claim), `AssistService.onDrop(player)`.
  - **At drop end, the payout:**
    - burst = `perHitBase × Meter.DropBurstHits × (perfect and PerfectDropBurstMult or 1) × (1 + AssistService.dropBonus(player))`;
    - Fans = `RhythmMath.fansForDrop(venueRow, dropHits, hasFanClub, fanRushActive)`, with `RetentionService.consumeFanRush(player)` when active;
    - one update; `Ui_Notify` DropPayout.
  - **AutoGroove (Studio):** scores a Perfect at `beatTime(k)` for every tap beat through `scoreTap`.
- **`onTrackEnd(row)`:**
  - **Boss win:** bossHits ≥ `ceil(row.clearHits × AssistService.bossClearScale(player))` pays Cheers and Fans; `ProgressionService.onBossClear`; `CrateService.grantFree(player, 1, "Boss")` on the first win per venue (`gifts` key `boss_<venue>`).
  - **Boss loss:** `AssistService.onBossLost`, `RetentionService.onBossLost`.
  - **Every row:** hands `{perfects, goods, tapBeats, assisted, bossHits, isBoss}` to `BoardService.submit(player, row, stats)`, then resets the counters.
- **`onHeadlineStart(contributors)`:**
  - coop = `min(CoopMax, 1 + CoopStep×(n−1))`.
  - friend = `Social.FriendHeadlineMult` if a Roblox friend also contributed (`BoardService.friendsHere`), else 1.
  - Each contributor gets Cheers `perHitBase × BonusHits × coop × friend` and Fans `venue.fanMult × PerHeadline × coop × friend × (FanClub)`, floored.
  - Analytics `HeadlineCoop`.
- **`credit(player, amount, source)`:**
  - carry → whole; a single update (clamped at `CheersCap`).
  - The first non-zero credit of the session sets player attribute `FirstCheersSeconds` = os.clock() − ReadyAt (rounded, once per session) and logs `TimeToFirstCheers`.
- `creditFans`, `useHypeShot`, `publish`, `onJoin`, `clear`, `dev`: as revision 2.
- **Writes:** tutorialStep 0→1 and 1→2; booth DropStartBeat, DropEndBeat, Combo (sole writer).
- **Depends on:** PlayerData, RateLimiter, RhythmMath, SetService, StageService, AssistService, RetentionService (lazy), CrateService (lazy), BoardService (lazy), ProgressionService (lazy), MonetizationService.ownsPass (lazy), Analytics, Balance, Content.

**AssistService (ModuleScript) — ServerScriptService.Services.AssistService** (new; R2)
- **State per player:** `level` (0..`Assist.MaxLevel`, loaded from `profile.assist.level`), `failStreak`, `recoverStreak`, `windowHits`, `windowBeats`, `meterPeak`.
- **`onBeatResult(player, hit, meterFraction)`:**
  - Counts tap beats only while the player is active.
  - At `Assist.WindowBeats` beats, evaluates rate = hits / beats:
    - rate < `Assist.LowHitRate` → fail event;
    - rate ≥ `Assist.RecoverHitRate` → success event;
    - then resets the window.
  - **Missed drop:** tracks `meterPeak`. When the meter falls below `Assist.CollapseFraction` after a peak ≥ `Assist.NearDropFraction` without a drop, that is a fail event (`MissedDrop` analytics) and the peak resets.
- **Events:**
  - `onDrop(player)`: a success event; peak reset.
  - `onBossLost(player)`: a fail event.
- **Fail and success events:**
  - **Fail:** failStreak +1, recoverStreak 0. At `Assist.FailsPerStep`, level +1 (cap), failStreak 0, Analytics `FailStreak` and `AssistStep`.
  - **Success:** recoverStreak +1, failStreak 0. At `Assist.RecoversPerStep`, level −1 (floor 0), `AssistRecover`.
  - A level change saves `assist.level` (one update) and sets player attribute `AssistLevel`.
- **Getters** (read by RhythmService):
  - `level(player)`;
  - `gainScale(player)` = `Assist.GainScale[level+1]`;
  - `missLossScale(player)` = `Assist.MissLossScale[level+1]`;
  - `dropBonus(player)` = `Assist.DropBonus[level+1]`;
  - `bossClearScale(player)` = `Assist.BossClearScale[level+1]`.
- **Never announced:** no Ui_Notify, no UI. The attribute exists only so client prediction matches the server.
- Applies to spenders and free players alike (R3: do not hide generosity from spenders).
- `onJoin`, `clear`, `dev`.

**StageService (ModuleScript) — ServerScriptService.Services.StageService**
- **Purpose:** booths and everything physical on them.
- **Unchanged from revision 2:**
  - `assignBooth` (`Stage.AssignOrder`; none free gives BoothIndex 0 plus StageFull);
  - `placeAtDeck`: pivot to `DeckSpot.CFrame + (0, RootHeightOffset, 0)`, anchor HumanoidRootPart, WalkSpeed 0, JumpPower 0;
  - `applyProfile`, `applyVenue` (backdrop swap at pivot (cx, 4, −42), Venue, SwapBeat, setFans, writeNamePlate; gear untouched), `applyGlow`, `setFans`, `writeNamePlate`, `clear`, `dev("Showcase")`.
- **`applyGear(player, gearId, level, spawnBeat)`:** the first level clones `Templates.Gear.<id>` at the anchor; it sets `Level` and `SpawnBeat`, then calls `applyFinish`.
- **New `applyFinish(player, gearId)`:** reads `equipped[gearId]` (0..4).
  - Sets gear model attribute `Finish`.
  - Recolours each `row.accentParts` BasePart to `Content.Finishes[f].hex`, or back to the glow or template colour at 0.
  - Emitter, beam and light colour swaps are done client-side by StageFx from the attribute.
  - Parts never change.
- **Sole writer:** booth OwnerUserId, Venue, SwapBeat, FansVisible, Glow; gear `Finish`.

**ProgressionService (ModuleScript) — ServerScriptService.Services.ProgressionService**
- **Purpose:** what you spend or unlock with Cheers and Fans.
- **Handlers:** Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow, Boost_Use.
- **`refreshVenueReady`:** `VenueReady` and `LevelCap`; Analytics VenueReady and CapReached (once per venue).
- **`onJoin`:** fan mail, glows, settings, boosts, venue, Fans, LevelCap, VenueReady; the play clock.
- **`onBossClear`:** glow unlocks.
- **`clear`:** lastSeen, playSeconds.
- **Writes:** tutorialStep 2→3.
- **Change:** the streak moved to RetentionService.
- **Venue_Book** now also calls `CrateService.grantFree(player, Crates.VenueBookFree, "Venue")` and `RetentionService.onVenueBooked` (resets stall timers).
- **Gear_Buy** calls `RetentionService.onGearBought` (stall timer).
- **Depends on:** as revision 2, plus RetentionService and CrateService (lazy).

**RetentionService (ModuleScript) — ServerScriptService.Services.RetentionService** (new; R3, R5, offers, session telemetry)
- **`onJoin(player)`:**
  - First visit: `firstJoinAt = os.time()`, `firstJoinDay = today`.
  - `sessions += 1`; Analytics `ReturnDay` (today − firstJoinDay) when this is the first session of a new day.
  - `resolveStreak(player)`.
  - Publishes streak, offer and boost-timer attributes.
  - Schedules the `HypeHourEndsAt` end notify.
- **`resolveStreak(player)`:** runs once per UTC day, at join and on a claim that crosses midnight. With gap = today − `streak.lastDay` (and lastDay > 0):
  - gap ≥ 2 with missed = gap − 1:
    - if missed ≤ `Streak.MaxAutoSaveGap` and `savers ≥ missed`: savers −= missed, lastDay = today − 1 (the chain continues), Ui_Notify StreakSaved, Analytics `StreakSaved`;
    - else: floor = `floor(days / Streak.FloorEveryDays) × FloorEveryDays`; `lostDays = days − floor`; days = floor; lastDay = today − 1; `repairUntil = os.time() + Streak.RepairWindowHours×3600`; Ui_Notify StreakBroken(floor, lostDays); Analytics `StreakBroken` (lostDays).
  - Glows, crates and Vinyl already granted are never removed.
- **`onDrop(player)`:** the Gig Day claim, if `streak.lastDay ~= today`.
  - `days += 1`, `lastDay = today`, `best = max`.
  - The reward row is `Content.StreakDays[((days−1) % 7) + 1]`, scaled by `min(Streak.WeekBonusMax, 1 + Streak.WeekBonusStep × floor((days−1)/7))`:
    - Cheers `perHitBase × rewardHits × weekMult`;
    - crates via `CrateService.grantFree` (inside the same update through `CrateService.addFreeInto(profile, n)`);
    - the glow (first week only);
    - on the day-7 row, savers + `Streak.WeeklyFreeSavers` if `savers < Streak.MaxEarnedSavers`.
  - One update. Ui_Notify StreakDay; Analytics `StreakClaimed`.
- **`repair(player)`:** the Streak_Repair handler; validation in Data Flow.
- **Gate-adjacent generosity (R3)**, checked every `Generosity.CheckSeconds` for active players. Each gift fires once per venue (`gifts` set key `<kind>_<venue>`), then the Store's next-convenience highlight shows (`StoreHighlight` attribute = product key):
  - **Gear stall:** no Gear_Buy for `Generosity.GearStallSeconds` of active play and the goal gear is unaffordable. Gift: Cheers = `min(shortfall, cost × Generosity.TipMaxFraction)`, card EncoreTip. Highlight HypeHour.
  - **Venue stall:** CapReached reached and VenueReady false for `Generosity.VenueStallSeconds`. Gift: `fanRushDrops = Generosity.FanRushDrops` and 1 free crate, card FanRush. Highlight FanClub.
  - **Boss stall:** `Generosity.BossLossesForGift` consecutive boss losses (counter in memory, reset on a win). Gift: `boosts.hypeShots + 1`, card BossGift. Highlight HypeShot.
  - Analytics `GateStall` (seconds, gate) and `GenerosityGift` (kind).
- **Offers:**
  - `StarterEndsAt = firstJoinAt + Offers.StarterHours×3600`, a real timer from the saved Unix time. Shown from TutorialStep 3 until it expires or is bought. Analytics `OfferShown` once, `OfferExpired`.
  - `HypeHourEndsAt` from `boosts.hypeHourEndsAt`.
- **Other functions:** `consumeFanRush(player)` (returns true and decrements inside the caller's update), `onGearBought`, `onVenueBooked`, `onBossLost`.
- **`clear(player)`:** Analytics `SessionLength` (seconds), plus `Session1Length` when sessions == 1.
- **Depends on:** PlayerData, DayMath, RhythmMath, CrateService, Analytics, Balance, Content, Remotes.Ui_Notify.

**CrateService (ModuleScript) — ServerScriptService.Services.CrateService** (new; the gacha)
- **State:** `_rng = Random.new()`, created once, never seeded from player or game state.
- **`rollOne(profile, venue, featuredGear) → (gearIndex, finishIndex)`:**
  1. Pity: `pity.sinceLegendary + 1 ≥ Crates.PityLegendaryAt` → Legendary; else `pity.sinceEpic + 1 ≥ Crates.PityEpicAt` → Epic; else a weighted draw over `Crates.Odds`.
  2. Gear: uniform among `Content.Gear` rows with `venueMin ≤ venue`. The featured gear's weight is `Crates.FeaturedWeight` when a featured row is active.
  3. Counters: Legendary resets both; Epic resets sinceEpic and increments sinceLegendary; otherwise both increment.
- **`applyRollInto(profile, gearIndex, finishIndex) → (dupe, vinylGained)`:**
  - modId = `<gearId>_<finishId>`.
  - Unowned → rank 1.
  - rank < `Crates.MaxRank` → rank +1 (dupe = true).
  - At max rank → vinyl += `Crates.DupeVinyl[finishIndex]`.
  - The first copy of a finish auto-equips only when nothing is equipped on that gear.
- **`rollInto(profile, player, n, source) → results`:** a pure profile mutation, used inside ProcessReceipt and Crate_Open updates; `stats.cratesOpened += n`.
- **Free crates:**
  - `addFreeInto(profile, n)`: crates.free += n (inside another service's update).
  - `grantFree(player, n, source)`: an update plus a CrateEarned notify.
- **Handlers:** `Crate_Open`, `Mod_Equip`, `Mod_Craft` (Data Flow).
- **After a successful update** (here or from MonetizationService):
  - `Crate_Reveal:FireClient(player, results)`;
  - publish `FreeCrates`, `Vinyl`, `CratesOpened`, `PityEpic`, `PityLegendary`, `ModRanks`, `Equipped_<gearId>`, `LastReveal`;
  - StageService.applyFinish for changed gear;
  - Analytics `CrateOpened` per result (value rarity; fields source, pityHit 0/1).
- **`onJoin`:** publish. `dev`.
- **Depends on:** PlayerData, RateLimiter, StageService, SetService (featuredRow), Analytics, Balance, Content.

**BoardService (ModuleScript) — ServerScriptService.Services.BoardService** (new; separate boards)
- **Stores:** OrderedDataStores, resolved lazily in pcall:
  - `Boards.StorePrefix .. "Groove_w" .. week`;
  - `.. "Boss_w" .. week`;
  - `.. "Headliners"`.
  - week = `floor((DayMath.today() + Boards.WeekOffsetDays) / 7)`.
  - Studio: in-memory boards.
- **`submit(player, row, stats)`:**
  - Ignored when `stats.assisted` is true or tapBeats < `Boards.MinTapBeats`.
  - Groove: score = `floor(10000 × (2×perfects + goods) / (2×tapBeats))` (set rows only).
  - Boss: score = bossHits (boss rows only).
  - Keeps the weekly best in `profile.best` and marks a pending write.
  - Hype Shot cannot be used in boss rows; no pass, crate or boost changes judgement, so both boards are pay-neutral.
- **Headliners:** lifetime `fans`, open to every bonus. The UI labels it "All bonuses count".
- **Flush:** every `Boards.WriteSeconds`, `UpdateAsync` keeps the max (`pcall(` in the same statement; withRetry).
- **Read:** every `Boards.ReadSeconds`, `GetSortedAsync(false, Boards.TopN)`. DisplayNames come from `UserService:GetUserInfosByUserIdsAsync` (pcall; fallback "DJ").
  - Writes `ReplicatedStorage.Boards` attributes `<Board>_<rank>_Name`, `<Board>_<rank>_Score`, and `BoardWeek`.
  - Also writes the WingL and WingR `BoardGui` texts.
- **`friendsHere(player)`:** `player:IsFriendsWith` (pcall), cached at join for each other player. Sets player attribute `FriendsHere`; Analytics `FriendsOnServer`.
- **`onTrackEnd`:** no-op hook (submissions come from RhythmService).
- `onJoin`, `clear` (final flush for that player), `dev`.

**CrowdService (ModuleScript) — ServerScriptService.Services.CrowdService** (new; reactions and chat setup)
- **`init`:** asserts `TextChatService.ChatVersion == Enum.ChatVersion.TextChatService` (warns otherwise; studio_ui fallback). No custom channels, no OnIncomingMessage on the server, no text handling of any kind.
- **The Crowd_React handler:**
  - sets booth attributes `Reaction` (index) and `ReactionBeat` (the current beat);
  - Analytics `ReactionSent`.
  - No reward.
- `clear`.

**MonetizationService (ModuleScript) — ServerScriptService.Services.MonetizationService** (port)
- **ProcessReceipt:** the only `MarketplaceService.ProcessReceipt` assignment in the place.
  - Looks up `Products.ById[receipt.ProductId]`, then one `PlayerData.update` that:
    1. returns unchanged if `receipts[purchaseId]` exists (idempotent);
    2. runs `_grants[row.key](profile, player, ctx)`;
    3. writes the ledger entry.
  - After success: saveNow, side effects (Crate_Reveal, publish, StageService), Analytics `FirstPurchase` when `stats.firstPurchaseDay == 0` (value = day index since first join), Store funnel 4, PurchaseThanks.
  - Player missing or update failed → NotProcessedYet.
- **Grants table:**
  - HypeShot: `boosts.hypeShots + 1`.
  - CrowdPush: `boosts.crowdPushes + 1`.
  - RecordCrate1 and RecordCrate10: if `PolicyGate.canBuyRandomItem(player)`, `CrateService.rollInto(profile, player, row.crates, "Paid")`; else vinyl += `row.crates × Crates.FallbackVinylPerCrate` and ctx.fallback = true (Ui_Notify PolicyFallback, Analytics `PolicyFallback`).
  - StreakSaver: `streak.savers + 1`.
  - CheersPack: cheers += `floor(perHitBase(profile) × Offers.CheersPackHits)` (clamped).
  - HypeHour: `boosts.hypeHourEndsAt = max(now, endsAt) + Offers.HypeHourSeconds`.
  - StarterBundle: crates rolled as RecordCrate (same policy branch) × `Offers.StarterCrates`, `hypeShots + Offers.StarterHypeShots`, `savers + Offers.StarterSavers`, `offers.starterBought = true`.
  - VinylPack: `vinyl + Offers.VinylPackAmount`.
  - Grants never refuse money: a race past an offer window or a cap still grants.
- **`Store_PurchaseRequest` handler:** validation in Data Flow. The server calls `PromptProductPurchase` or `PromptGamePassPurchase`.
- **Passes:** DoubleCheers, VipBooth, FanClub (AutoGroove only if enabled). ownsPass cache plus `Pass_<Key>` attributes. VipBooth adds the Gold glow.
- **Prices:** publishes `Price_<Key>` from `GetProductInfo` (pcall). In Studio it warns when a non-zero `Balance.Prices` row differs from the live price.
- Publishes `CheersPackAmount` (on publish ticks).
- `dev(Receipt, PassGrant)`.

**Balance / Content / Products (ModuleScripts) — ReplicatedStorage.Shared.Config.\*:** frozen tables (Config section).

**RhythmMath (ModuleScript) — ReplicatedStorage.Shared.RhythmMath**: pure; requires only Balance and Content.
- **Timing:** `period`, `beatTime`, `slotOf`, `isTapBeat`, `judge`, `nextBar`, `nextPhrase`.
- **Changed `windows(difficulty, assistLevel, bpm)`:**
  - perfect = `Rhythm.Windows[d].perfect`, unchanged by assist;
  - good = `min(Windows[d].good + Assist.GoodBonusPerLevel × assistLevel, 30/bpm − Assist.EdgeMarginSeconds)`.
- **Combo:** `comboTier`, `comboMult`.
- **Gear:**
  - **Changed `sums(gearLevels, equipped, mods)`:** each row's perLevel × level × (1 + `modBonus(row, equipped, mods)`).
  - `modBonus` = `Content.Finishes[f].bonus × (1 + Crates.RankStep × (rank − 1))`, or 0 when nothing is equipped.
  - Meter stays capped by `Meter.MaxGainMult`; length by `Meter.MaxDropBeats`.
  - `levelTier`, `gearCost`.
- **Pay:**
  - **Changed `perHitBase(sums, venueRow, hasDoubleCheers, isRequestTrack, hypeHourActive)`:** adds × `Offers.HypeHourMult` when active.
  - `perHit`, `passivePerBeat` (same multipliers).
- **Meter and drops:** `meterGain`, `dropBeats`.
  - **Changed `fansForDrop(venueRow, dropHits, hasFanClub, fanRush)`** = floor(venueRow.fanMult × (`Fans.PerDrop` + `PerDropHit` × dropHits) × (FanClub and `Economy.FanClubMult` or 1) × (fanRush and `Generosity.FanRushMult` or 1)).
- **Venues and boss:** `venueReady`, `tugPosition`.
- **Other:** `offsetSeconds`, `fanMail`, `formatNumber`.
- **New:**
  - `crateOdds(venue, featuredGear)` → per-rarity and per-item probabilities for the odds UI;
  - `modId(gearIndex, finishIndex)`;
  - `parseModRanks(s)`.
- `selfTest()`: now also covers the window clamp at 150 BPM, odds sum, pity and the mod bonus.

**DayMath (ModuleScript) — ReplicatedStorage.Shared.DayMath**: verbatim from Giant Pumpkin.

**DropClient (LocalScript) — StarterPlayer.StarterPlayerScripts.DropClient**
- Boot order: ClientState → Sfx → MusicSync → CameraRig → CrowdFx → StageFx → HoloShop → Hud → Panels → Notify → CrateFx → ChatDock → BeatInput.
- Disables PlayerModule controls; `GuiService.TouchControlsEnabled = false`.

**ClientState**: caches attributes; `beatNow()`, `reducedMotion()`, `quality()`. Adds `assistLevel()` and `serverNow()` (`workspace:GetServerTimeNow()` for countdowns).

**BeatInput**:
- Inputs: TapZone InputBegan; CAS "DropTap" (Space, ButtonA, ButtonR2; sinks Space); G opens Gear.
- Predicts with `RhythmMath.windows(Difficulty, AssistLevel, TrackBpm)` and queues.
- `Rhythm_TapBatch` every `Rhythm.BatchSeconds`, at most `MaxTapsPerBatch`.
- Calibration mode routes taps to Panels.

**MusicSync**: unchanged.
- Start: SoundId per row (0 skipped); TimePosition from server time.
- Drift: nudge at `Sync.NudgeDriftSeconds`, resync at `ResyncDriftSeconds`.
- Riser: BuildFilter plus `Sfx.Riser`. Hush: volume to `Hush.MusicVolume` plus HushKick. Downbeat: restore.
- BeatClick: when set, or automatically on load timeout. Volumes from settings.

**CameraRig**: unchanged.
- Scriptable camera at `Booth<i>.CameraPoint`; intro ease; drop punch; pyro shake.
- Headline wide shot; Moving Day push.
- Reduced Motion: cross-fade.
- The HUD never moves.

**StageFx**: as revision 2.
- **Per-gear behaviour:** lightbars chase; haze rate × tier; speakers pulse; lasers fan; LED panels equaliser; sparks; mirrorball; fireworks; jumbotrons; hologram.
- **Effects:** aura; drop phases; DJ nod; headline; HeadlineGui and the RivalPanel; gear landing; Moving Day roll call; quality tiers; venue tint.
- **New:**
  - **Finish:** on gear `Finish` > 0, recolour that gear's ParticleEmitter, Beam and Light colours to the finish hex. Legendary clones `Fx.FinishSheen` onto the gear's PrimaryPart (Low quality: own booth only).
  - **Reaction:** on booth `Reaction`/`ReactionBeat` change, show the booth's `NamePlate.ReactionBillboard` with the preset text for `Ui.ReactionSeconds`, and tell CrowdFx to play `row.fanMove`. Others' reactions are hidden when the showReactions setting is 0.

**CrowdFx**: `BulkMoveTo` bob, combo hands-up, drop jumps; Reduced Motion halves the amplitude.
- **New:** reaction moves "jump", "wave", "clap", "sway" for `Ui.ReactionSeconds`.

**HoloShop**: unchanged; the hologram shows the gear's equipped finish colour when present.
- Next-gear hologram at half price; projected tag; tap to buy.
- The Taste on the first drop; removed on landing.

**Hud / Panels / Notify / ButtonFeel / Sfx**: wire the UI Brief.
- Panels adds CratePanel, BoardsPanel and StreakCard actions.
- Notify adds the new messages.
- Sfx reads `Balance.Audio.Sfx` (0 = silent); new keys CrateOpen, RevealCommon, RevealRare, RevealEpic, RevealLegendary, ReactPop.

**CrateFx (ModuleScript)** (new):
- On `Crate_Reveal` (results array): queues cards.
- **Each card,** in `DropGui.CrateReveal` (a ViewportFrame with a client clone of `Assets.CratePreview.RecordCrate`):
  1. the crate lid lifts;
  2. a record sleeve slides out in the rarity colour;
  3. the GearPreview clone appears in the finish colour;
  4. RarityLabel, NameLabel ("Ice Laser Rig"), RankLabel ("Rank 2" / "NEW") and VinylLabel ("+15 Vinyl") appear.
- **Timing:** `Crates.RevealSeconds` per card; a tap skips to the result; the quickReveal setting shows a results grid at once for 10-packs.
- **Honesty:** one glow pulse, no near-miss.
- Equip and Close buttons.

**ChatDock (ModuleScript)** (new):
- At boot, sets the client TextChatService config:
  - `ChatWindowConfiguration`: HorizontalAlignment Right, VerticalAlignment Bottom, WidthScale `Chat.WindowWidthScale`, HeightScale `Chat.WindowHeightScale`, BackgroundTransparency `Chat.WindowTransparency`;
  - `BubbleChatConfiguration`: Enabled true, MaxDistance `Chat.BubbleMaxDistance`.
- `TextChatService.OnIncomingMessage` returns a `TextChatMessageProperties` whose `PrefixText` = `"<font color=\"" .. venue.accentHex .. "\">[" .. venueTag .. "]</font> " .. message.PrefixText`, where the venue comes from the speaker's `VenueIndex` attribute.
- It never reads, alters, stores or forwards `message.Text`.
- No TextBox is created by the game.

## Data Flow
**Handler order:** every C→S handler runs these steps and fails silently.
1. `RateLimiter.allow(player, "<Remote>")`
2. types (`typeof`, integer, finite)
3. range
4. `BoothIndex > 0` (where noted)
5. `PlayerData.canWrite`
6. state
7. one `PlayerData.update`
8. publish

**The timestamp payload.** `Rhythm_TapBatch` carries the only non-index payload: tap times. A time is a measurement, bounded to receive time, one score per beat, judged by the server. A fabricated perfect stream earns what a perfect human earns, capped by BPM. Judging by receive time minus ping was rejected as unfair under mobile jitter.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Rhythm_TapBatch | RemoteEvent | C→S | `taps`: array of 1..`Rhythm.MaxTapsPerBatch` numbers (client `GetServerTimeNow()`) | rate; table, `ipairs` up to the cap; each finite; BoothIndex > 0; canWrite; per tap `recv − t` in [−`FutureToleranceSeconds`, `MaxTapAgeSeconds`]; `t > lastTapTime`; ≤ `MaxTapsPerSecond` in the trailing 1 s; in the current track; `slot > lastScoredSlot`; rest → miss (not in tutorial); judge `RhythmMath.windows(Easy while tutorialStep < DoneStep else row.difficulty, AssistLevel, bpm)` (DevWindow slot in Studio) | hit: combo, meter × assist gain, cheers, crowd, counters, first-credit timer; miss: combo 0, meter − loss × assist scale; AssistService.onBeatResult; `TapsScored` |
| Gear_Buy | RemoteEvent | C→S | gearIndex 1..#Content.Gear | rate; integer in range; BoothIndex > 0; canWrite; `venue ≥ row.venueMin`; `level < LevelCap`; `cheers ≥ gearCost(row, level)` | cheers − cost; level + 1; applyGear at the next downbeat; refreshVenueReady and CapReached; tutorial 2→3; RetentionService.onGearBought; Analytics |
| Venue_Book | RemoteEvent | C→S | none (intent) | rate; BoothIndex > 0; canWrite; `venue < #Venues`; `RhythmMath.venueReady` | venue + 1; nothing resets; + `Crates.VenueBookFree` free crates in the same update; applyVenue at SwapBeat; LevelCap; Ui_Notify VenueBooked, ShoutVenue; Analytics |
| Settings_Set | RemoteEvent | C→S | settingIndex 1..#Content.Settings, valueIndex integer | rate; integers; in range; `row.min ≤ v ≤ row.max`; canWrite | `settings[key] = v`; `Set_<key>` |
| Style_SelectGlow | RemoteEvent | C→S | glowIndex 1..#Content.Glows | rate; integer in range; canWrite; owned or pass-owned | glow; applyGlow |
| Boost_Use | RemoteEvent | C→S | boostIndex 1..#Content.Boosts | rate; integer in range; canWrite; token ≥ 1; SetState Playing; HypeShot: not armed, not in a drop, gap ok, **not a boss row**; CrowdPush: HeadlineArmed false | token − 1; HypeShot → useHypeShot; CrowdPush → addCrowd(ceil(target × `Boosts.CrowdPushFraction`)) |
| Store_PurchaseRequest | RemoteEvent | C→S | catalogIndex 1..#Products.Catalog | rate; integer in range; canWrite (DataState Ready); `row.enabled`; id ≠ 0; pass rows: not owned; `row.random` rows: `PolicyGate.canBuyRandomItem` (fail closed); StarterBundle: `not offers.starterBought` and `os.time() < firstJoinAt + Offers.StarterHours×3600` and TutorialStep ≥ 3; StreakSaver: `savers < Streak.MaxSaversPrompt`; VinylPack: shown and allowed only when `PaidRandomAllowed == false` | server `PromptProductPurchase` / `PromptGamePassPurchase`; Store funnel 3; no grant here (grants only in ProcessReceipt) |
| Crate_Open | RemoteEvent | C→S | countIndex 1..#`Crates.OpenCounts` ({1, 10}) | rate; integer in range; canWrite; n = min(OpenCounts[i], crates.free) ≥ 1 | crates.free − n; `CrateService.rollInto(n, "Free")` in one update; Crate_Reveal; publish; Analytics (free crates are not paid, so no policy gate) |
| Mod_Equip | RemoteEvent | C→S | gearIndex 1..#Content.Gear, finishIndex 0..#Content.Finishes | rate; integers in range; canWrite; finishIndex 0 or `mods[modId] ≥ 1` | `equipped[gearId] = finishIndex` (0 removes); StageService.applyFinish; republish sums |
| Mod_Craft | RemoteEvent | C→S | gearIndex 1..#Content.Gear, finishIndex 1..#Content.Finishes | rate; integers in range; canWrite; `row.venueMin ≤ venue`; `vinyl ≥ Crates.CraftCost[finishIndex]`; `mods[modId] < Crates.MaxRank` | vinyl − cost; applyRollInto(gear, finish) (rank + 1 or new); Crate_Reveal (one card, source "Craft"); Analytics economy sink Craft |
| Streak_Repair | RemoteEvent | C→S | none (intent) | rate; canWrite; `os.time() < streak.repairUntil`; `streak.lostDays ≥ 1`; `streak.savers ≥ 1` | savers − 1; days += lostDays; lostDays 0; repairUntil 0; Ui_Notify StreakRepaired; Analytics `StreakRepaired` |
| Crowd_React | RemoteEvent | C→S | reactionIndex 1..#Content.Reactions | rate (`Crowd_React` 2 s); integer in range; BoothIndex > 0 | booth `Reaction`, `ReactionBeat`; Analytics; no reward, no save |
| Ui_Notify | RemoteEvent | S→C | (messageIndex, a?, b?, c?, displayName?) numbers plus a DisplayName in shouts; content placeholders as indices | client: index in Content.Messages, numbers typed, indices in range, else ignored | toast, card, payout card, shout |
| Crate_Reveal | RemoteEvent | S→C | array of up to 11 `{gearIndex, finishIndex, rank, dupe 0/1, vinyl, source 1..5}` (all numbers) | client: array length ≤ 11, each field an integer in range, else ignored | CrateFx cards |

**Server → client pushes:**
- **Player attributes:**
  - Session and booth: `DataState`, `BoothIndex`, `TutorialStep`, `Difficulty`, `AssistLevel`, `FirstCheersSeconds`.
  - Economy and venue: `Cheers`, `Fans`, `VenueIndex`, `LevelCap`, `VenueReady`.
  - Rhythm: `Combo`, `HypeMeter`, `DropArmed`.
  - Gear and finishes: `Gear_<id>`, `Equipped_<id>`, `ModRanks` (string "g.f.r,g.f.r"), `LastReveal` ("gearId:finishIndex").
  - Stats: `Hits`, `PerfectHits`, `TapsScored`, `Drops`, `Headlines`, `BossClears`, `BossHits`, `BestCombo`, `CratesOpened`.
  - Crates and policy: `FreeCrates`, `Vinyl`, `PityEpic`, `PityLegendary`, `PaidRandomAllowed`.
  - Streak: `StreakDays`, `StreakSavers`, `StreakClaimedToday`, `StreakLostDays`, `StreakRepairUntil`.
  - Offers and boosts: `StarterEndsAt`, `StarterBought`, `HypeHourEndsAt`, `FanRushDrops`, `CheersPackAmount`, `StoreHighlight`, `HypeShots`, `CrowdPushes`.
  - Passes: `Pass_DoubleCheers`, `Pass_VipBooth`, `Pass_FanClub`.
  - Style and settings: `GlowSelected`, `Glow_<id>`, `Set_<key>`, `FriendsHere`.
  - `DevWindow` (Studio).
- **Booth attributes:**
  - StageService: OwnerUserId, Venue, SwapBeat, FansVisible, Glow.
  - RhythmService: DropStartBeat, DropEndBeat, Combo.
  - CrowdService: Reaction, ReactionBeat.
- **Gear model attributes:** Level, SpawnBeat, Finish. **Backdrop:** VenueId.
- **ReplicatedStorage attributes:**
  - SetService: SetState, TrackIndex, TrackStartTime, TrackBpm, TrackLengthBeats, TrackKind, TrackRival, TrackClearHits, BossActive, DailyRequestTrack, ActivePlayers, CrowdMeter, CrowdTarget, HeadlineArmed, HeadlineStartBeat, HeadlineEndBeat, HeadlineDrops, `FeaturedGear`.
  - MonetizationService: `Price_<Key>`.
  - `ReplicatedStorage.Boards` (BoardService): `<Board>_<1..TopN>_Name/_Score`, `BoardWeek`.
- **Ui_Notify** fires on: drop payout, fan mail, streak day, saved, broken, repaired, gear landed, venue ready, booked, headline bonus, boss result, glow, crate earned, gifts (EncoreTip, FanRush, BossGift), Hype Hour start and end, PolicyFallback, purchase thanks. Shouts use `Ui.ShoutMinGapSeconds`.

**Telemetry (R7; `Analytics.event` names; value plus customFields; no text ever):**

| Event | Value | Fields | Fired by | Paper question it answers |
|---|---|---|---|---|
| SessionLength | seconds | sessionBucket (1, 2-5, 6+) | RetentionService.clear | session 1 vs later length |
| Session1Length | seconds | — | RetentionService.clear | first-session bounce |
| ReturnDay | days since first join | bucket (D1, D2-7, D8-28, D29+) | RetentionService.onJoin | D1 / D7 returns |
| TimeToFirstCheers | seconds | — | RhythmService.credit | R1 |
| TimeToFirstDrop / TimeToFirstGear | seconds | — | RhythmService / ProgressionService | R1 |
| FailStreak | failStreak at step | cause (window, missedDrop, boss) | AssistService | R2 thresholds |
| AssistStep / AssistRecover | new level | — | AssistService | R2 |
| MissedDrop | meter peak ×100 | — | AssistService | R2 |
| GateStall | seconds | gate (gear, venue, boss) | RetentionService | R3 |
| GenerosityGift | venue | kind (tip, fanRush, boss) | RetentionService | R3 |
| VenueReady / VenueBooked / CapReached | playSeconds | venue | ProgressionService | no-reset pacing |
| BossClear / BossLost | venue | assisted 0/1 | RhythmService | mastery |
| FirstPurchase | day index since first join | product | MonetizationService | first-purchase day |
| OfferShown / OfferExpired | — | offer | RetentionService | countdown offer |
| PolicyFallback | crates | product | MonetizationService | policy races |
| CrateOpened | rarity 1-4 | source (Free, Paid, Craft), pityHit | CrateService | gacha health |
| StreakClaimed / StreakBroken / StreakSaved / StreakRepaired | days / lostDays / missed / restored | — | RetentionService | R5 harm vs help |
| HeadlineCoop | contributors | friends 0/1 | RhythmService | social |
| FriendsOnServer | count | — | BoardService | social |
| ReactionSent | reaction index | — | CrowdService | social |
| BoardViewed | — | board | Panels → (no remote; logged as UI-only on the client is impossible, so it is skipped unless a later TYPE C adds it) | — |
| CalibrationApplied | offset index | — | ProgressionService | audio latency |

BoardViewed is listed and deliberately not fired: client-only events cannot reach AnalyticsService, and no remote is added just for telemetry.

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Default / Rhythm_TapBatch / Gear_Buy / Venue_Book / Settings_Set / Style_SelectGlow / Boost_Use | number | 0.25 / 0.1 / 0.2 / 1 / 0.2 / 0.5 / 1 | RateLimiter | as revision 2 |
| RemoteCooldowns.Store_PurchaseRequest / Crate_Open / Mod_Equip / Mod_Craft / Streak_Repair / Crowd_React | number | 1 / 1 / 0.3 / 0.5 / 2 / 2 | RateLimiter | new remotes |
| Data.StoreName / StudioStoreSuffix | string | "HypeDropPlayer_v1" / "_Studio_" | PlayerData, Main | never renamed |
| Data.RetryAttempts / RetryBaseSeconds / BudgetWaitSeconds / AutosaveSeconds / CloseBudgetSeconds / LockStaleSeconds / LockWaitSeconds / LockPollSeconds / SaveNowWaitSeconds | number | 3 / 1 / 1 / 60 / 25 / 1800 / 12 / 3 / 10 | PlayerData | Giant Pumpkin values |
| Dev.StudioDataMode / StudioStoreTag | string | "Memory" / "hd1" | PlayerData, BoardService | Studio never touches live stores |
| Rhythm.Windows | {[string]: {perfect, good}} | Easy {0.10, 0.18}; Normal {0.07, 0.15} | RhythmMath, RhythmService, BeatInput, Main | as revision 2 |
| Rhythm.BatchSeconds / MaxTapsPerBatch | number | 0.15 / 8 | BeatInput, RhythmService | batching |
| Rhythm.MaxTapAgeSeconds / FutureToleranceSeconds / MaxTapsPerSecond | number | 0.8 / 0.05 / 12 | RhythmService | plausibility, auto-clicker cap |
| Rhythm.ComboGraceBeats / ScoreLagBeats / ActiveWindowSeconds | number | 2 / 2 / 30 | RhythmService, SetService, AssistService, RetentionService | grace; active play |
| Meter.Max / PerPerfect / PerGood / LossPerMiss | number | 1000 / 90 / 60 / 40 | RhythmMath, RhythmService, Hud | 12-16 hits per drop early |
| Meter.FirstDropMult / MaxGainMult | number | 2 / 3 | RhythmMath | first drop about 15 s; no chaining |
| Meter.BarBeats / RiserBeats / DropBeats / MaxDropBeats / MinGapBeats / CarryStartBeat | number | 4 / 4 / 8 / 16 / 8 / 4 | RhythmService, RhythmMath, MusicSync | drop shape |
| Meter.DropBaseMult / DropBurstHits / PerfectDropBurstMult | number | 3 / 10 / 2 | RhythmMath, RhythmService | drop pay |
| Hush.Seconds / MusicVolume / LightFraction / SpotBrightness / DimSeconds | number | 0.4 / 0.08 / 0.4 / 6 / 0.1 | MusicSync, StageFx | the hush |
| Fans.PerDrop / PerDropHit / PerHeadline | number | 10 / 3 / 50 | RhythmMath, RhythmService | Club in about 20 min |
| Headline.BaseTarget / PerPlayerTarget | number | 80 / 100 | SetService | 70-110 s |
| Headline.PhraseBeats / CountdownBeats / Beats / MinBeats / CarryStartBeat / MusicDropWindowBeats | number | 16 / 4 / 16 / 8 / 8 / 16 | SetService, MusicSync, StageFx | landing |
| Headline.Mult / MinHits / BonusHits / CoopStep / CoopMax | number | 2 / 10 / 20 / 0.1 / 1.5 | RhythmMath, RhythmService | co-play |
| Economy.BaseCheersPerHit / PerfectMult / GoodMult / MaxStackMult | number | 1 / 1.5 / 1 / 20 | RhythmMath | per-hit pay |
| Economy.DoubleCheersMult / RequestTrackMult / CheersCap | number | 2 / 1.5 / 1e15 | RhythmMath, RhythmService, Main | pass, request, < 2^53 |
| Economy.FanClubMult | number | 1.25 | RhythmMath | Fan Club pass; drops and headlines only, never boss |
| Set.GapSeconds / BossGapSeconds / BossEveryTracks / MaxLengthBeats | number | 3 / 5 / 3 / 160 | SetService | set cadence |
| Boss.TugSpanHits / IntroSeconds | number | 12 / 2.5 | RhythmMath, Hud, StageFx | tug bar |
| FanMail.MinAwaySeconds / CapSeconds / OfflineFraction / BeatsPerHour | number | 600 / 28800 / 0.05 / 7200 | RhythmMath, ProgressionService | the capped bank |
| Boosts.CrowdPushFraction | number | 0.25 | ProgressionService | Crowd Push |
| Assist.MaxLevel | number | 2 | AssistService, RhythmMath | two quiet steps |
| Assist.WindowBeats / LowHitRate / RecoverHitRate | number | 32 / 0.5 / 0.8 | AssistService | the accuracy window that defines a fail or a recovery |
| Assist.NearDropFraction / CollapseFraction | number | 0.6 / 0.2 | AssistService | a missed drop: built 60%, fell under 20% |
| Assist.FailsPerStep / RecoversPerStep | number | 2 / 2 | AssistService | step up after 2 fails in a row, down after 2 successes |
| Assist.GoodBonusPerLevel / EdgeMarginSeconds | number | 0.02 / 0.02 | RhythmMath | grace window; never reaches half a beat |
| Assist.GainScale / MissLossScale / DropBonus / BossClearScale | {number} (index level+1) | {1, 1.15, 1.3} / {1, 0.5, 0.25} / {0, 0.25, 0.5} / {1, 0.9, 0.8} | AssistService | meter help, the drop-quality bonus, boss help |
| Generosity.CheckSeconds | number | 15 | RetentionService | stall check cadence |
| Generosity.GearStallSeconds / TipMaxFraction | number | 240 / 0.5 | RetentionService | Encore Tip |
| Generosity.VenueStallSeconds / FanRushDrops / FanRushMult | number | 300 / 3 / 2 | RetentionService, RhythmMath | Fan Rush at the venue gate |
| Generosity.BossLossesForGift | number | 2 | RetentionService | free Hype Shot |
| Streak.FloorEveryDays / MaxAutoSaveGap / RepairWindowHours | number | 7 / 2 / 48 | RetentionService | the gentle floor, auto saver, real repair window |
| Streak.WeeklyFreeSavers / MaxEarnedSavers / MaxSaversPrompt | number | 1 / 1 / 3 | RetentionService, MonetizationService | one free saver a week; bought savers prompt only below 3 |
| Streak.WeekBonusStep / WeekBonusMax | number | 0.25 / 2 | RetentionService | later weeks pay more |
| Crates.Odds | {number} by finish index | {0.70, 0.22, 0.07, 0.01} | CrateService, RhythmMath, Panels | shown before purchase |
| Crates.PityEpicAt / PityLegendaryAt | number | 10 / 60 | CrateService, Panels | guaranteed Epic+ by the 10th crate, Legendary by the 60th |
| Crates.MaxRank / RankStep | number | 3 / 0.25 | CrateService, RhythmMath | duplicates rank up to ×1.5 bonus |
| Crates.DupeVinyl | {number} | {5, 15, 50, 200} | CrateService | duplicates past max rank |
| Crates.CraftCost | {number} | {40, 120, 400, 1600} | CrateService, Panels | deterministic path (about 8 max-rank dupes per craft) |
| Crates.FallbackVinylPerCrate | number | 15 | MonetizationService | a policy race pays more than the crate's expected Vinyl (about 12.3) |
| Crates.OpenCounts | {number} | {1, 10} | CrateService, Panels | open one or up to 10 free |
| Crates.VenueBookFree / RevealSeconds / FeaturedWeight | number | 1 / 2.2 / 3 | ProgressionService, CrateFx, CrateService | free crate on booking, reveal length, weekend rate-up |
| Offers.StarterHours / StarterCrates / StarterHypeShots / StarterSavers | number | 48 / 3 / 2 / 1 | RetentionService, MonetizationService, Panels | countdown bundle (real timer from first join) |
| Offers.HypeHourSeconds / HypeHourMult | number | 1800 / 2 | MonetizationService, RhythmMath | timed boost; stacks with 2× Cheers to ×4 |
| Offers.CheersPackHits / VinylPackAmount | number | 600 / 150 | MonetizationService | pack scales with your current pay; Vinyl Pack is about 10 crates of Vinyl |
| Prices.DoubleCheers / VipBooth / FanClub / AutoGroove / HypeShot / CrowdPush / RecordCrate1 / RecordCrate10 / StreakSaver / CheersPack / HypeHour / StarterBundle / VinylPack | number (Robux) | 0 each (R$ TBD, pricing gate) | MonetizationService (Studio mismatch warning), Main | prices as rows; 0 = not priced |
| Boards.StorePrefix | string | "HypeDropBoard_v1_" | BoardService | never renamed |
| Boards.WeekOffsetDays / TopN / WriteSeconds / ReadSeconds / MinTapBeats | number | 3 / 5 / 60 / 120 / 48 | BoardService | Monday 00:00 UTC weeks; budget-safe |
| Social.FriendHeadlineMult | number | 1.1 | RhythmService | play with friends |
| Chat.WindowWidthScale / WindowHeightScale / WindowTransparency / BubbleMaxDistance | number | 0.75 / 0.6 / 0.35 / 120 | ChatDock | bottom-right dock; bubbles reach neighbouring booths |
| Stage.BoothCount / FirstBoothX / BoothSpacing / DeckTopY / RootHeightOffset / RingHeightOffset | number | 8 / −84 / 24 / 4 / 3 / 2 | StageService, Main, Hud | world shape |
| Stage.AssignOrder | {number} | {4, 5, 3, 6, 2, 7, 1, 8} | StageService | solo is centre stage |
| Stage.FansMax / LevelsPerFan / GearDropStuds / GearDropSeconds | number | 18 / 2 / 12 / 0.8 | StageService, StageFx | crowd, landing |
| Camera.Fov / WideFov / PunchFovDelta / PunchInSeconds / PunchOutSeconds / ShakeStuds / ShakeSeconds | number | 45 / 60 / 6 / 0.1 / 0.25 / 0.35 / 0.25 | CameraRig | juice |
| Camera.WideShotBeats / IntroSeconds / IntroBackStuds / MovingDaySeconds | number | 16 / 1.5 / 14 / 3 | CameraRig | moves |
| Camera.UseOrthographic | boolean | false | CameraRig | never a dependency |
| Fx.QualityLowMax / QualityHighMin | number | 3 / 8 | ClientState | tiers |
| Fx.ScaleLow / ScaleMid / ScaleHigh | number | 0.3 / 0.6 / 1 | StageFx, CrowdFx | particles |
| Fx.MaxFlashHz / MaxSweepHz / MaxBurstParticles | number | 3 / 2.5 / 40 | StageFx, CrateFx | photosensitivity |
| Fx.NeighbourBoothsMid / TasteBeats | number | 1 / 8 | StageFx, HoloShop | perf, preview |
| Fx.MaxLightsLow / MaxLightsMid / MaxLightsHigh | number | 10 / 24 / 60 | StageFx | lights budget |
| Fx.LevelTierAt | {number} | {1, 5, 10, 15, 20} | RhythmMath, StageFx | louder by level |
| Fx.BloomIntensity / BloomIntensityLow / HologramTransparency | number | 0.6 / 0.3 / 0.55 | StageFx, HoloShop | look |
| Motion.Pop / Settle / Leave / Float / EaseCam / Beat | {seconds, style, direction} | {0.18, Back, Out} / {0.35, Quad, Out} / {0.2, Quad, In} / {2.5, Sine, InOut} / {0.6, Sine, InOut} / {0.12, Quad, Out} | Hud, Panels, StageFx, CrowdFx, CameraRig, CrateFx | tokens |
| Motion.CountMinSeconds / CountMaxSeconds | number | 0.6 / 1.2 | Hud | count-up |
| Motion.BeatScaleMax / FloatScaleMax / BeatHalveAboveBpm / NodDegrees | number | 0.04 / 0.06 / 150 / 6 | StageFx, CrowdFx, Hud | limits |
| Sync.CheckSeconds / NudgeDriftSeconds / ResyncDriftSeconds / NudgeSpeed / LoadTimeoutSeconds | number | 0.5 / 0.03 / 0.12 / 0.02 / 5 | MusicSync | sync |
| Sync.FilterLowGainDb / FilterMidGainDb | number | −30 / −12 | MusicSync | riser filter |
| Audio.MusicVolumeSteps / SfxVolumeSteps | {number} | {0, 0.2, 0.4, 0.6, 0.8, 1} each | MusicSync, Sfx | volumes |
| Audio.BeatClickContent / BeatClickVolume | string / number | "rbxasset://sounds/electronicpingshort.wav" / 0.5 | MusicSync, Panels | built-in click |
| Audio.CrowdBedVolume | number | 0.25 | MusicSync | bed |
| Audio.ComboStepPitch | {number} | {1, 1.12, 1.26, 1.41} | Sfx | pluck |
| Audio.Sfx | {[string]: number} | every key 0 | Sfx, MusicSync, StageFx, CrateFx | keys: revision 2's 40 (TapPerfect … SpeakerHum) + CrateOpen, RevealCommon, RevealRare, RevealEpic, RevealLegendary, ReactPop; 0 = silent until verified |
| Calibration.Clicks / Bpm / DiscardFirst / OffsetStepMs / OffsetCenterIndex | number | 10 / 100 / 2 / 10 / 21 | Panels, RhythmMath | calibration |
| Tutorial.DoneStep / TapHintGoodTaps | number | 3 / 8 | RhythmService, ProgressionService, Hud | tutorial |
| Ui.ToastSeconds / CardSeconds / ShoutSeconds / ShoutMinGapSeconds / ApproachScale / JudgePopSeconds / PayoutCardSeconds / ReactionSeconds | number | 4 / 3 / 5 / 10 / 2.2 / 0.35 / 2 / 2.5 | Hud, Notify, StageFx, CrowdFx | timing |
| Ui.HologramShowFraction | number | 0.5 | HoloShop | anticipation |
| Ui.NumberSuffixes | {string} | {"K", "M", "B", "T", "Qa"} | RhythmMath | big numbers |
| Ui.FontNumbers / FontLabels / FontFallback | string | Michroma / Sarpanch / GothamSSm family paths | Hud, Panels | type |
| Ui.GlassColor / GlassTransparency / GlassStroke / GlassStrokeThickness / CornerPx / TextColor / MinTextPx / MinTargetPx | string / number | "#0B0716" / 0.22 / "#8A5CFF" / 1.5 / 12 / "#F2EEFF" / 14 / 44 | Hud, Panels | glass |
| LightFloor.MinBrightness / MinAmbientLuma / MinOutdoorLuma / MinExposure / MaxExposure / MaxGradeContrast / MinBloomThreshold / MaxAtmosphereDensity / MinFillBrightness / MinTintLuma | number | 1 / 0.28 / 0.33 / 0 / 0.6 / 0.2 / 1.2 / 0.3 / 1 / 0.85 | Main, playtester | never black |
| Monetization.ReceiptLedgerSize / PassRetryAttempts / PassRetrySeconds | number | 100 / 3 / 2 | MonetizationService | port |
| Analytics.StudioLogSize | number | 50 | Analytics | ring buffer |

**Content tables** (rows, not systems; array order is the remote index):
- **`Content.Palette`:** NightInk #0B0716, StagePurple #1E1236, AuraMagenta #FF3DA8, LaserCyan #2EF2FF, Ultraviolet #8A5CFF, PerfectGold #FFD34D, ChromeWhite #F2EEFF. World shades: DeckPurple #2A1C4A, EdgePurple #3A2860, TrussViolet #4A4066, ChromeShade #C9C2E6. Crowd skin #E8B98F / #A86B44. File: `shared-assets/voxel/src/drop/palette.mjs`.
- **`Content.Tracks`:** `{id, displayName, kind, difficulty, rival, soundId, bpm, audioOffset, lengthBeats, pattern, musicDrops, clearHits, rewardHits, fansReward, availableFrom, availableUntil}`; soundId 0 = silent and playable.

| # | id | displayName | kind | rival | bpm | lengthBeats | pattern | clearHits | rewardHits | fansReward |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | warmup | Warm-Up | set | 0 | 100 | 112 | "1" | 0 | 0 | 0 |
| 2 | groove | Groove Line | set | 0 | 120 | 128 | "1" | 0 | 0 | 0 |
| 3 | neon | Neon Rush | set | 0 | 128 | 128 | "1" | 0 | 0 | 0 |
| 4 | bounce | Big Bounce | set | 0 | 124 | 124 | "1" | 0 | 0 | 0 |
| 5 | boss1 | Midnight Rush | boss | 1 | 150 | 96 | "1101" | 54 | 150 | 200 |

- **`Content.Rivals`:** row 1 is volt, "DJ VOLT", tugHex #2EF2FF. Pixels: `"....GGG.....", "...GGG.GG...", "..WWWWWWWW..", ".WWWWWWWWWW.", ".WKKKKKKKKW.", ".WKCCKKCCKW.", ".WKKKKKKKKW.", ".WWWWWWWWWW.", ".WWMWWWWMWW.", ".WWWMMMMWWW.", "..WWWWWWWW..", "...UUUUUU..."`. Letters: G PerfectGold, W ChromeWhite, K NightInk, C LaserCyan, M AuraMagenta, U Ultraviolet.
- **`Content.Gear`:** `{id, displayName, icon, effect, perLevel, words, baseCost, costGrowth, venueMin, parts, accentParts}`.

| # | id | displayName | effect | perLevel | words | baseCost | growth | venueMin | parts | accentParts |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | lightbars | Light Bar 💡 | hit | 1 | "+1 👏 per tap" | 50 | 1.6 | 1 | 4 | Bar1, Bar2, Bar3 |
| 2 | haze | Fog Machine ☁️ | meter | 0.05 | "Hype fills faster" | 150 | 1.6 | 1 | 2 | (emitter only) |
| 3 | speakers | Bass Stacks 🔊 | hit | 3 | "+3 👏 per tap" | 400 | 1.6 | 1 | 4 | ConeL, ConeR |
| 4 | confetti | Confetti Cannon 🎉 | length | 0.4 | "Drops last longer" | 1,000 | 1.65 | 1 | 2 | (emitter only) |
| 5 | lasers | Laser Rig 🔦 | drop | 0.25 | "Drops pay more" | 6,000 | 1.6 | 2 | 2 | Heads |
| 6 | ledpanels | LED Wall 📺 | passive | 5 | "+5 👏 every beat" | 15,000 | 1.6 | 2 | 4 | (PanelGui bars) |
| 7 | mirrorball | Mirror Ball ✨ | meter | 0.05 | "Hype fills faster" | 40,000 | 1.6 | 2 | 2 | (light and emitter) |
| 8 | sparks | Pyro Cannons 🎇 | hit | 25 | "+25 👏 per tap" | 250,000 | 1.6 | 3 | 1 | (emitter only) |
| 9 | fireworks | Firework Rack 🎆 | drop | 0.5 | "Drops pay more" | 800,000 | 1.65 | 3 | 1 | (emitter only) |
| 10 | jumbotrons | Jumbotrons 🎥 | passive | 150 | "+150 👏 every beat" | 15,000,000 | 1.6 | 4 | 4 | (JumboGui accent) |
| 11 | hologram | Hologram DJ 👾 | hit | 400 | "+400 👏 per tap" | 400,000,000 | 1.6 | 5 | 1 | Figure |

- **`Content.Finishes`** (new; the gacha rarity is the finish): `{id, displayName, rarity, hex, bonus, sheen}`.

| # | id | displayName | rarity | hex | bonus | sheen | odds (Crates.Odds) |
|---|---|---|---|---|---|---|---|
| 1 | pastel | Pastel | Common | #FFB3DA | 0.05 | no | 70% |
| 2 | ice | Ice | Rare | #9BF6FF | 0.10 | no | 22% |
| 3 | ultra | Ultra | Epic | #B79CFF | 0.20 | no | 7% |
| 4 | afterglow | Afterglow | Legendary | #FFD34D | 0.35 | FinishSheen | 1% |

  Mod id = `<gearId>_<finishId>`; 44 mods. Display name: "<finish> <gear>" ("Ice Laser Rig"). Per-item odds = rarity odds ÷ unlocked gear rows (featured gear × `FeaturedWeight`). The panel shows both numbers.
- **`Content.Featured`** (new; weekly live-ops): `{gearId, availableFrom, availableUntil}`; empty at launch.
- **`Content.Venues`:** `{id, displayName, fansRequired, mult, fanMult, levelCap, pitBase, crowdLabel, accentHex, gradeTint, chatTag}`.

| # | id | fansRequired | mult | fanMult | levelCap | pitBase | crowdLabel | accent | gradeTint | chatTag |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | garage | 0 | 1 | 1 | 5 | 4 | "4 friends" | #FFD34D | #FFF4E6 | GARAGE |
| 2 | club | 2,500 | 2 | 3 | 10 | 8 | "60" | #FF3DA8 | #FFEFF8 | CLUB |
| 3 | festival | 25,000 | 4 | 8 | 15 | 12 | "2,000" | #8A5CFF | #F6F0FF | FEST |
| 4 | stadium | 250,000 | 8 | 20 | 20 | 15 | "40,000" | #2EF2FF | #EEF8FF | STADIUM |
| 5 | space | 2,000,000 | 16 | 50 | 25 | 18 | "Everyone" | #F2EEFF | #F0F0FF | SPACE |

  Pacing targets (untested; Fan Club shortens each by about 20%): Garage 0; Club ~20 min; Festival ~75 min; Stadium ~4 h; Space ~14 h (D8-28). Fans are earned by drops, which skill bounds.
- **`Content.ComboTiers`:** {0, 1, "x1", #F2EEFF, 0}, {8, 2, "x2", #2EF2FF, 1}, {24, 3, "x3", #8A5CFF, 2}, {48, 4, "x4", #FF3DA8, 3}.
- **`Content.Glows`:**
  - magenta (free), cyan (free);
  - lime (boss 1), sunset (streak 3), aurora (streak 7), chrome (venue 3);
  - gold (pass VipBooth).
- **`Content.StreakDays`** (7, repeating; `{rewardHits, crates, glowId?}`): day 1 20; day 2 30 + 1 crate; day 3 40 + sunset; day 4 60; day 5 80; day 6 100; day 7 150 + 1 crate + aurora (+ the weekly free saver). Glows apply in the first week only.
- **`Content.Settings`:**
  - 1 reducedMotion 0..2 (0); 2 effects 1..4 (1); 3 audioOffset 1..41 (21); 4 musicVolume 0..5 (4); 5 beatClick 0..1 (0);
  - 6 sfxVolume 0..5 (4); 7 beatHelper 0..1 (1); 8 cameraKick 0..1 (1);
  - **9 showReactions 0..1 (1); 10 quickReveal 0..1 (0).**
- **`Content.Boosts`:** hypeshot "Hype Shot" ⚡ hypeShots; crowdpush "Crowd Push" 📣 crowdPushes.
- **`Content.Reactions`** (new; server-defined strings, no player text): `{id, text, fanMove}`.
  1. fire "FIRE! 🔥" jump
  2. encore "ENCORE! 👏" clap
  3. handsup "HANDS UP 🙌" wave
  4. love "LOVE IT 💜" sway
  5. dropit "DROP IT! ⚡" jump
  6. wow "WOW ✨" wave
  7. gg "GG 🏆" clap
  8. hey "HEY! 🎧" sway

  Every glyph is Emoji 12 or older.
- **`Content.Messages`** (`{id, text}`):
  - **Revision 2 rows:** NotSaved, StageFull, GearLanded, DropPayout, VenueReady, VenueBooked, ShoutVenue, HeadlineBonus, BossCleared, BossLost, ShoutBoss, FanMail, StreakDay ("Gig day {a}! +{b} 👏"), GlowUnlocked, RequestTrack, PurchaseThanks, PassActive.
  - **New:**
    - CrateEarned "Free Record Crate! Open it in CRATES 📦"
    - StreakTomorrow "Tomorrow: {a} 🎧"
    - StreakSaved "Your Streak Saver kept your {a}-day streak 🎧"
    - StreakBroken "Your streak is at day {a}. Restore {b} days in CRATES ▸ Streak 🎧"
    - StreakRepaired "Streak restored: day {a} 🎉"
    - EncoreTip "The crowd tipped you: +{a} 👏"
    - FanRush "Fan Rush! Your next {a} drops pay ×2 👥"
    - BossGift "The crowd wants a rematch: +1 ⚡ Hype Shot"
    - HypeHourOn "Hype Hour: ×2 👏 for 30 minutes ⏱"
    - HypeHourOff "Hype Hour ended"
    - PolicyFallback "Random items aren't available for your account, so you got +{a} Vinyl instead 💿"
    - ModEquipped "{mod} is on stage ✨"
- **`Products`** (`Catalog` array is the `Store_PurchaseRequest` index):

| # | key | kind | id | random | enabled | gives |
|---|---|---|---|---|---|---|
| 1 | DoubleCheers | pass | gamePassId 0 | no | yes | ×2 Cheers, never Fans |
| 2 | VipBooth | pass | 0 | no | yes | Gold glow, gold nameplate trim |
| 3 | FanClub | pass | 0 | no | yes | ×1.25 Fans from drops and headlines |
| 4 | AutoGroove | pass | 0 | no | **no** | not built (see Monetization) |
| 5 | HypeShot | product | productId 0 | no | yes | hypeShots + 1 |
| 6 | CrowdPush | product | 0 | no | yes | crowdPushes + 1 |
| 7 | RecordCrate1 | product | 0 | yes | yes | 1 crate roll |
| 8 | RecordCrate10 | product | 0 | yes | yes | 11 crate rolls (10 + 1) |
| 9 | StreakSaver | product | 0 | no | yes | savers + 1 |
| 10 | CheersPack | product | 0 | no | yes | `CheersPackAmount` Cheers (600 hits at your current rate) |
| 11 | HypeHour | product | 0 | no | yes | ×2 Cheers for 30 min (real timer) |
| 12 | StarterBundle | product | 0 | yes | yes | 3 crate rolls + 2 Hype Shots + 1 saver; 48 h from first join; once |
| 13 | VinylPack | product | 0 | no | yes | 150 Vinyl; only when PaidRandomAllowed is false |

  Plus `ById` and `PassByKey`, built at load and skipping 0.

## Player Data
**Store:** `HypeDropPlayer_v1`, key `u_<UserId>`, UpdateAsync only. Studio: Memory, or `HypeDropPlayer_v1_Studio_<tag>`. **Boards:** OrderedDataStores `HypeDropBoard_v1_*`.
```
SCHEMA_VERSION = 1   MIGRATIONS = {}
DEFAULTS = { cheers = 0, fans = 0, venue = 1, lifetimeEarned = 0,
  gear = {},                                  -- whole map: gearId -> level 1..25
  mods = {},                                  -- whole map: "<gearId>_<finishId>" -> rank 1..3
  equipped = {},                              -- whole map: gearId -> finishIndex 1..4 (absent = none)
  vinyl = 0,
  crates = { free = 0 },
  pity = { sinceEpic = 0, sinceLegendary = 0 },
  tutorialStep = 0, lastSeen = 0, firstJoinAt = 0, firstJoinDay = 0, sessions = 0,
  stats = { hits = 0, perfects = 0, drops = 0, headlines = 0, bossClears = 0, bestCombo = 0,
            playSeconds = 0, cratesOpened = 0, purchases = 0, firstPurchaseDay = 0 },
  settings = { reducedMotion = 0, effects = 1, audioOffset = 21, musicVolume = 4, beatClick = 0,
               sfxVolume = 4, beatHelper = 1, cameraKick = 1, showReactions = 1, quickReveal = 0 },
  glow = "magenta", glowsOwned = { magenta = true, cyan = true },   -- set
  streak = { lastDay = 0, days = 0, best = 0, savers = 0, lostDays = 0, repairUntil = 0, resolvedDay = 0 },
  boosts = { hypeShots = 0, crowdPushes = 0, hypeHourEndsAt = 0 },
  offers = { starterBought = false },
  assist = { level = 0 },
  gifts = {},                                 -- set: "<kind>_<venue>" (tip, fanRush, boss, bossCrate)
  fanRushDrops = 0,
  best = { week = 0, groove = 0, boss = 0 },  -- weekly personal bests for BoardService
  receipts = {} }                             -- purchaseId -> time, newest 100
```
- **Integer rule:**
  - Per-hit Cheers accumulate in RhythmService's in-memory `cheersCarry`; only `floor` reaches `update`, because reconcile refuses fractions.
  - Fans, Vinyl, crates and ranks are always whole numbers.
  - Cheers are clamped at 1e15.
- **Times:** `repairUntil`, `hypeHourEndsAt` and `firstJoinAt` are `os.time()` integers (real server timers).
- **Migration:** none. Still schema v1 because nothing has shipped. The first staged build becomes the S2/S3 baseline.
- **Unsure:** none.

## Monetization (design only)
| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| 2× Cheers | pass | ownsPass → `Economy.DoubleCheersMult` on Cheers (never Fans) | R$ TBD (`Prices.DoubleCheers`) | — |
| VIP Booth | pass | Gold glow, gold nameplate trim (cosmetic) | R$ TBD | — |
| Fan Club | pass | ownsPass → `Economy.FanClubMult` on drop and headline Fans | R$ TBD | — |
| Auto Groove | pass, disabled | not built; if Aiden says yes, a TYPE C: Good-only hits at combo x1, no meter, no Fans, capped at 40% of manual income, excluded from boards | R$ TBD | — |
| Hype Shot | dev product | `boosts.hypeShots + 1` + ledger, one update, saveNow | R$ TBD | — |
| Crowd Push | dev product | `boosts.crowdPushes + 1` + ledger | R$ TBD | — |
| Record Crate | dev product | PolicyGate allows → `CrateService.rollInto(1, "Paid")`; else + `FallbackVinylPerCrate` Vinyl; + ledger | R$ TBD | paid random item |
| Record Crate ×10 (+1) | dev product | same with 11 rolls (or 11 × fallback Vinyl) | R$ TBD | paid random item |
| Streak Saver | dev product | `streak.savers + 1` | R$ TBD | — |
| Cheers Pack | dev product | + floor(perHitBase(profile) × `Offers.CheersPackHits`) Cheers | R$ TBD | — |
| Hype Hour | dev product | `hypeHourEndsAt = max(now, endsAt) + Offers.HypeHourSeconds` | R$ TBD | — |
| Starter Bundle | dev product (countdown) | `Offers.StarterCrates` rolls (policy branch) + `StarterHypeShots` + `StarterSavers`; `starterBought = true` | R$ TBD | paid random item |
| Vinyl Pack | dev product (restricted players only) | + `Offers.VinylPackAmount` Vinyl | R$ TBD | — |

All prices are R$ TBD (pricing gate). Every id stays 0, rows with 0 stay hidden, and Foreman C1 stays HIGH until Aiden's ids arrive.

**Store rules (R8):**
- Every card shows the Robux price and exactly what it gives.
- Crate cards and the bundle show the odds table and your pity counters before Buy ("Epic+ in ≤ 7 · Legendary in ≤ 52").
- Close is as visible as Buy.
- The only timers are real ones: the Starter Bundle countdown and the Hype Hour remaining time.
- Nothing runs on PromptPurchaseFinished but closing UI.

**How free players progress and compete:**
1. Every venue, gear piece, glow except Gold, and finish is reachable without paying. Free crates come from day 2, day 7, every venue booking, the first boss win per venue and gate gifts, and the pity counters are shared. Vinyl crafts any chosen finish.
2. Assist and gate gifts apply to everyone.
3. The two weekly skill boards (Groove accuracy, Boss hits) count only unassisted runs, and no purchase changes judgement, so a free player competes on equal terms there. The Headliners board (lifetime Fans) is openly labelled "All bonuses count".
4. Headline drops pay every contributor, so a paying neighbour's Crowd Push helps free players too.

**Never sold:** venue skips, Fans directly, judgement or window changes, board placement, trading.

## World Layout
**Unchanged from revision 2 except** the Wing BoardGuis, the NamePlate ReactionBillboard, the gear `Finish` attribute, and the new `Assets.CratePreview` / `Fx.FinishSheen`. None of these add parts under `Workspace.Map`.

**Ground and streaming.** Ground plane Y=0 (`Arena.Floor` top); deck top Y=4. Streaming off: a small single stage where every client renders every booth.

**Movement.** Players never walk: the camera is locked and the character anchored on its deck, so the walkway and doorway rules do not apply. The only connection is the server pivot from SpawnLocation to DeckSpot.

**Lighting global** (night; readable):
- `Lighting`: ClockTime 23, Brightness 1.2, ExposureCompensation 0.3, Ambient #5A4A80 (luma 0.32), OutdoorAmbient #6E5C9C (luma 0.39), EnvironmentDiffuseScale 0.2, EnvironmentSpecularScale 0.5, GlobalShadows true, FogColor #1E1236, FogStart 300, FogEnd 900. Technology stays the place default.
- `NightSky`: StarCount 3000, CelestialBodiesShown false.
- `Atmosphere`: Density 0.25, Offset 0, Color #1E1236, Decay #3A2860, Glare 0, Haze 1.
- `StageBloom`: Intensity 0.6, Size 24, Threshold 1.6.
- `VenueGrade`: Brightness 0.05, Contrast 0.12, Saturation 0.2, TintColor #FFF4E6. Clients retint per venue; every tint luma ≥ 0.85.
- Every DJ has a FrontFill.

**Palette:** floor #1E1236; deck #2A1C4A; deck edge #3A2860; truss #4A4066; screens #0B0716. Neon accents are the five swatches; glows come from `Content.Glows` and finishes from `Content.Finishes`.

**Voxel rules:**
- World pieces on the 1-stud grid; props under 6 studs on 0.5-stud; SmoothPlastic, Neon only for lights.
- Decor is VoxelBuilder unions. Script-touched parts are single-colour Parts with the exact names here. Assets go in `shared-assets/voxel/src/drop/` → `models/drop/`.
- Named exceptions:
  - HologramDJ is Neon at 0.35 transparency.
  - Client-local holograms use ForceField material.
  - The `RecordCrate` preview renders only inside a ViewportFrame.

**Camera frame acceptance** (world-builder `screen_capture` per CameraPoint at 16:9 and 844x390):
- Your booth fills ≥ 40% of the width.
- The DJ torso projects inside x 0.45..0.55, y 0.45..0.62.
- The HeadlineScreen top band is visible; crowd heads run along the bottom edge.
- **New:** a capture with the chat window open (bottom-right) shows the GEAR and BOARDS buttons and the ring uncovered.

### Templates (ServerStorage and ReplicatedStorage; not in the static budget)
`ServerStorage.Templates.Gear.<id>`: Models with WorldPivot at the anchor; parts Anchored, CanCollide/CanQuery/CanTouch false. `ReplicatedStorage.Assets.GearPreview.<id>` is an identical copy. The part count is fixed; level, venue and finish change only colours, emitters, beams, lights and SurfaceGui content.

| id | Parts (names) | Notes |
|---|---|---|
| lightbars | Mount (union 16x1x1, #4A4066, 0.5-stud), Bar1..Bar3 (Neon Parts 4x0.5x0.5 at x −6/0/6) | 5 LightCones Beams (by tier); bars take the glow or the finish |
| haze | HazeL, HazeR (unions 2x1.5x1.5, #3A2860, x ±6) | `Fx_Haze` emitters (smoke_main.dds, #8A5CFF→#1E1236); Sound FogHiss |
| speakers | StackL, StackR (unions 4x8x4, #2A1C4A, x ±9), ConeL, ConeR (Parts #0B0716, 3x3x0.5) | cones pulse; `Fx_Ripple`; Sound SpeakerHum |
| confetti | CannonL, CannonR (unions 1x2.5x1, #4A4066, x ±3.5) | `Fx_Confetti` |
| lasers | Body (union 6x2x3, #2A1C4A), Heads (Neon Part 5x0.5x0.5, #2EF2FF) | 6 Attachments Beam1..6 → LaserTarget1..6; SpotLight |
| ledpanels | FrameL, FrameR (unions 4.5x8.5x1), ScreenL, ScreenR (Parts #0B0716 4x8x0.5, x ±7) | `PanelGui` (Back, LightInfluence 0, Brightness 1.2, 12 Bar Frames) |
| sparks | Bases (union of 4 1x1x1 boxes at x −9, −1.5, 1.5, 9; #4A4066) | 4 `Fx_Spark` |
| mirrorball | Ball (union 3x3x3 staircase sphere, #F2EEFF/#C9C2E6), Chain (union 0.5x6.5x0.5) | PointLight, `Fx_Sparkle` |
| fireworks | Rack (union 8x2x2, #2A1C4A) | 3 `Fx_Shell` |
| jumbotrons | FrameL, FrameR (unions 4.5x7.5x1), ScreenL, ScreenR (Parts 4x7x0.5 at x ±9.5) | `JumboGui` |
| hologram | Figure (Neon union 6x10x1, #2EF2FF, Transparency 0.35) | |

**`ReplicatedStorage.Assets.Fx.<Name>`** (13; built-in textures; bursts ≤ 40): TapSpark, FizzleSpark, AuraWisp, Confetti, PyroBurst, PyroGlow, FogPuff, LaserBeams, LightCones, HologramShimmer, GearLand, HeadlineBurst, **FinishSheen** (new: Attachment with a slow sparkle emitter, sparkles_main.dds, #FFD34D→#F2EEFF, Rate 6, LightEmission 1; no light).

**`ReplicatedStorage.Assets.CratePreview.RecordCrate`** (new; to author at 0.5-stud):
- Crate (union 3x2.5x3, #2A1C4A with #8A5CFF slats);
- Lid (union 3x0.5x3, #3A2860);
- Sleeve (Part 2.5x2.5x0.5, single colour, recoloured to the rarity).
- 3 parts, ViewportFrame only.

**`ServerStorage.Templates.Venues.<id>`:** WorldPivot (cx, 4, −42), ≤ 6 BaseParts, attribute VenueId, footprint x ±11, z −44..−40, y 4..22.
- garage: DoorFrame, FoldingTable, SmallSpeakers, Toolboard, StringBulbs (Neon #FFD34D) with PointLight BulbLight (Range 18, Brightness 2).
- club: Walls, NeonArch #FF3DA8, FloorTiles, Speakers, BackGlow #8A5CFF.
- festival: Flats, Flags, Scaffold, FestoonLights.
- stadium: SteelFrame, SpotLamps (+2 SpotLights), Banner.
- space: ChromeArch, Planet, Stars.

### Arena  (Workspace.Map.Arena)
- Position: Vector3(0, −1, −20) centre (Floor) | Dimensions: 256x2x200 floor; structures up to y 40.
- Floor #1E1236 / Deck #2A1C4A / Truss #4A4066 / Accent Neon #FF3DA8, #2EF2FF, #8A5CFF, #FFD34D.
- Lighting: SkyRig 2 SpotLights at (±48, 35, −44) (Brightness 2, Range 60, #8A5CFF left, #FF3DA8 right).
- Part count: ~25 | Voxel assets (to author, 1-stud): Truss 2x32x2, TopBeam 4×49x2x2, Barricade 4×50x3x1, HeadlineFrame 194x26x1 border, SkyRigBody 192x1x2 | Assets: none.
- Connections: none walkable; every booth front is the StageDeck edge at z −18.
- Key objects:
  - `Floor` (256x2x200 at (0, −1, −20)).
  - `StageDeck` (200x4x30 at (0, 2, −33), top Y=4).
  - `Barricade` ×4 (x −100..100, y 0..3, z −17..−16).
  - `Trusses.Truss0..8` (centre (−96 + 24j, 20, −45)).
  - `TopBeam` (196x2x2 at (0, 37, −45)).
  - `HeadlineScreen`:
    - Part 192x24x1 at (0, 22, −47.5), #0B0716, tag HeadlineScreen.
    - `HeadlineGui` on Back, LightInfluence 0, Brightness 1.2.
    - Children: CrowdBar+Fill #2EF2FF, CrowdLabel, TrackLabel, SongBar+Fill #FFD34D, RivalPanel (144 pixel Frames by StageFx), VisualiserBars ×24.
    - Readable content in Scale y 0..0.35.
  - `HeadlineFrame`, `SkyRigBody` (0, 38.5, −45).
  - `SkyRigHeads` (Neon 190x0.5x0.5 at (0, 35.75, −43.75)) with Sky1..16 → SkyTarget1..16 at (x, 0, 20) Beams (Enabled false).
  - `WideShot` (CFrame lookAt((0, 30, 100), (0, 16, −40)), tag CameraPoint, BoothIndex 0).
  - `SpawnLocation`.
- Character: a neon club main stage after dark under one giant LED wall | Life: the visualiser bounces on every beat (ambient); VOLT appears and the HeadlineBurst plays on a headline (reactive).

### Wings  (Workspace.Map.Wings)
- Position: WingL Vector3(−108, 12, −30), WingR Vector3(108, 12, −30) | Dimensions: 8x24x8 each.
- Tower #2A1C4A / Grille #0B0716 / accent Neon #2EF2FF.
- Lighting: `WingLights` PointLight each (Range 20, #2EF2FF).
- Part count: ~6 | Voxel assets: WingTower (to author, 1-stud, 8x24x8) | Assets: none.
- Connections: none.
- **Board surfaces (new):**
  - Each `Grille` is a single-colour Part (#0B0716) at least 6x16 on its +Z (crowd) face, carrying `BoardGui` (SurfaceGui, Face Back, LightInfluence 0, Brightness 1.2) with `Title`, `Row1..Row5` (NameLabel, ScoreLabel) and `WeekLabel`.
  - WingL shows "GROOVE · THIS WEEK" (skill), WingR "HEADLINERS" (all bonuses count).
  - Fixed TextSize, no TextScaled (cycle 12 gotcha). Written by BoardService.
  - If the Grille is a union, world-builder makes it a Part (same part count).
- Character: PA towers framing the lineup and showing the boards | Life: WingLights pulse on the beat (ambient); they turn gold on a headline, and the board rows update when someone sets a best (reactive).

### Booths  (Workspace.Map.Booths.Booth1 .. Booth8)
Booth i centre x: cx = −84 + 24·(i − 1).

Each Booth is a Model, tag Booth, with attributes BoothIndex, OwnerUserId 0, Venue 1, SwapBeat −1, DropStartBeat −1, DropEndBeat −1, FansVisible 4, Glow "magenta", Combo 0, **Reaction 0, ReactionBeat −1**.

- Position: Vector3(cx, 4, −30) centre | Dimensions: 24x36x48 (z −46..2) including the pit.
- Deck #2A1C4A / Trim: venue accent / Accent: glow Neon.
- Lighting:
  - FrontFill SpotLight (always on);
  - HushSpot (hush only);
  - backdrop light;
  - gear lights (lasers SpotLight, mirrorball PointLight);
  - client aura light.
- Part count: ~31 static: DeckBody, DeckLights, NamePlate, DeckSpot, CameraPoint, AnchorRoot, GlowStrip, Backdrop ≤ 6, 18 fans.
- Voxel assets (to author):
  - DJDeck (1-stud, 8x4x3, #3A2860 / #0B0716).
  - CrowdFan (0.5-stud, 2x4.5x1, arms up; body #2A1C4A, hair #0B0716, skin alternating; FanA..FanD shirts #FF3DA8 / #2EF2FF / #8A5CFF / #FFD34D).
  - The venue backdrops.
- Assets: none.
- Connections: none walkable.
- Key objects (world positions):
  - `DJDeck.DeckBody` (x cx−4..cx+4, y 4..8, z −26..−23); `DJDeck.DeckLights` (Neon 7x0.5x0.5 at (cx, 7.75, −22.75)).
  - `NamePlate`:
    - Part 8x2x0.5 at (cx, 5, −22.75), #0B0716.
    - `PlateGui` on Back: NameLabel, VenueLabel, FansLabel, TrophyLabel. Fixed TextSize, Sarpanch.
    - **New `ReactionBillboard`:** BillboardGui, Adornee NamePlate, StudsOffset (0, 10, 4), Size UDim2(0, 220, 0, 60), AlwaysOnTop false, Enabled false. Child `ReactionLabel`: TextLabel, Sarpanch Bold, fixed TextSize 28, glass background.
  - `GlowStrip` (Neon 22x0.5x0.5 at (cx, 3.75, −17.75)).
  - `DeckSpot` (2x1x2, invisible, at (cx, 4.5, −28), Orientation (0, 180, 0); tag AgentMarker).
  - `CameraPoint` (lookAt((cx, 13, 10), (cx, 13, −40)); tag CameraPoint).
  - `AnchorRoot` (1x1x1 invisible at (cx, 4, −30)) with Attachments:

    | Attachment | World position |
    |---|---|
    | Anchor_lightbars | (cx, 34, −43) |
    | Anchor_haze | (cx, 4, −19.25) |
    | Anchor_speakers | (cx, 4, −21) |
    | Anchor_confetti | (cx, 4, −19) |
    | Anchor_lasers | (cx, 30, −41) |
    | Anchor_ledpanels | (cx, 4, −36) |
    | Anchor_mirrorball | (cx, 28, −45) |
    | Anchor_sparks | (cx, 4, −18.5) |
    | Anchor_fireworks | (cx, 38, −45) |
    | Anchor_jumbotrons | (cx, 22, −43.5) |
    | Anchor_hologram | (cx, 4, −33) |
    | LaserTarget1..6 | (cx − 10 + 4n, 0.5, −8), n = 0..5 |
    | FillAtt | lookAt((cx, 16, −8), (cx, 8, −27)); SpotLight `FrontFill` Face Front, Brightness 1.2, Range 30, Angle 70, #FFE6F4, Shadows false, Enabled true |
    | HushAtt | lookAt((cx, 30, −22), (cx, 6, −28)); SpotLight `HushSpot` Brightness 6, Range 36, Angle 28, #F2EEFF, Enabled false |

  - `Backdrop` (Garage template at build).
  - `Gear` (Folder, empty).
  - `ClientFx` (client runtime).
  - `CrowdPit.Fan01..Fan18`:
    - tag CrowdFan, attributes BoothIndex and FanIndex; base y 0, facing −Z;
    - rows at z −14, −10, −6; x = cx − 10 + 4j, middle row shifted −1;
    - variants FanA..D; fans 5..18 start at Transparency 1.
- Character: your DJ booth, a dim purple garage at first, a light show by the Space Stage | Life: string bulbs breathe and fans sway on every beat (ambient); gear lands, pumps and erupts on your drops; reactions pop over the booth and the fans act them out (reactive).

### SpawnLocation
`Workspace.Map.Arena.SpawnLocation`:
- Vector3(0, 0.5, 0), 6x1x6, #3A2860, Neutral true, Duration 0, Orientation (0, 0, 0): LookVector −Z, facing the stage. Verify `dot(LookVector, (HeadlineScreen.Position − spawn.Position).Unit) > 0`.
- The server pivots each booth owner to their DeckSpot at once. A player with no booth (Studio only) keeps the WideShot.

### Tags  (one row per tag)
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| Booth | Model | Booths | 8 | BoothIndex: number = 1..8; OwnerUserId: number = 0; Venue: number = 1; SwapBeat: number = −1; DropStartBeat: number = −1; DropEndBeat: number = −1; FansVisible: number = 4; Glow: string = "magenta"; Combo: number = 0; Reaction: number = 0; ReactionBeat: number = −1 | booth lookup | world-builder (initial), StageService / RhythmService / CrowdService (runtime) |
| CrowdFan | UnionOperation (a Model if a union failed) | Booths (Booth<i>.CrowdPit) | 144 | BoothIndex: number = 1..8; FanIndex: number = 1..18 | CrowdFx | world-builder |
| CameraPoint | Part | Booths (8) and Arena (WideShot, 1) | 9 | BoothIndex: number = 1..8, WideShot 0 | CameraRig | world-builder |
| AgentMarker | Part | Booths (Booth<i>.DeckSpot) | 8 | BoothIndex: number = 1..8 | GameStateBridge.markers() | world-builder |
| HeadlineScreen | Part | Arena | 1 | none | HeadlineGui, StageFx | world-builder |
| BoardScreen | Part | Wings (WingL.Grille, WingR.Grille) | 2 | Board: string = "Groove" (L) / "Headliners" (R) | BoardService writes BoardGui | world-builder |

## UI Brief
**Two ScreenGuis**, ResetOnSpawn false, ZIndexBehavior Sibling.
- **Sizing:** all Scale with UISizeConstraint caps; every button MinSize 44x44; text MinTextSize 14; `RowTemplate` prototypes. **No TextBox anywhere.**
- **Glass style:** `Ui.GlassColor` at `GlassTransparency`, UIStroke `GlassStroke` at `GlassStrokeThickness` px, UICorner `CornerPx`, text `TextColor`.
- **Fonts:** Michroma numbers, Sarpanch labels.
- **Reserved:** nothing in the top 58 px band. The bottom-right region (x ≥ 0.62, y ≥ 0.55 at 844x390) is the chat dock; no HUD element sits there.

**`TapGui`** (DisplayOrder 0, IgnoreGuiInset true): `TapZone` (TextButton, Size 1,1, transparent, Text "", AutoButtonColor false, Selectable false).

**`DropGui`** (DisplayOrder 1, ScreenInsets DeviceSafeInsets). Hud Frames are Active false, so taps fall through to TapZone. Buttons and panels take their taps, which never count as beats.

- **`Hud`** (Scale of the 844x390 reference):
  - **Top centre:**
    - `HypeMeter`: (0.5, 0.164) anchor (0.5, 0), Size (0.355, 0.072), max 420x40. Children: Fill (UIGradient #FF3DA8→#8A5CFF), HypeLabel, DropTag. **The R1 progress bar, visible from second one.**
    - `CrowdMeter`: (0.5, 0.251), Size (0.237, 0.056). Visible when ActivePlayers ≥ 2 and not in a boss.
  - **Top left:** `GoalChip` (TextButton): (0.019, 0.164), Size (0.28, 0.123). Icon, GoalTitle, GoalProgress; gold stroke when affordable.
  - **Top right:**
    - `Counters`: (0.687, 0.164), Size (0.213, 0.123): CheersLabel, FansLabel.
    - `SettingsButton`: (0.91, 0.164), Size (0.071, 0.123).
    - **New `TimerChip`** under Counters: (0.687, 0.297), Size (0.213, 0.08), shown while Hype Hour runs ("×2 👏 23:41").
  - **Right column:**
    - `GearButton` "GEAR": (0.905, 0.308), Size (0.076, 0.123), with a dot when affordable.
    - **New `BoardsButton` "BOARDS"**: (0.905, 0.405), Size (0.076, 0.123); bottom at 0.528, clear of the chat dock.
  - **Left column:** `LeftColumn` at (0.019, 0.308), Size (0.076, 0.54), UIListLayout vertical, padding 0.012. Four buttons, each UIAspectRatioConstraint 1.33 (64x48):
    - `StoreButton` "SHOP" (gold dot when `StoreHighlight` ≠ "" or the Starter Bundle is live);
    - **`CratesButton` "CRATES"** (badge = FreeCrates);
    - `VenueButton` "VENUES" (pulses when VenueReady);
    - `StyleButton`.
  - **Bottom centre (new `BottomBar`):** anchor (0.5, 1), Position (0.5, 0.975), Size (0.26, 0.13), horizontal.
    - `HypeShotButton` "⚡ n" and `CrowdPushButton` "📣 n": hidden at 0, disabled in Gap.
    - **`ReactButton` "🙌"**: shown from TutorialStep 3.
    - Replaces revision 2's bottom-left BoostBar.
  - **New `ReactionTray`:** above BottomBar, (0.5, 0.83) anchor (0.5, 1), Size (0.52, 0.12), hidden until ReactButton is tapped. 8 buttons `React_<id>` (UIAspectRatioConstraint 1, ≥ 44 px) showing each reaction's emoji. A tap fires `Crowd_React(index)` and closes the tray. A 2 s cooldown greys the tray.
  - **`BeatRing`:** Size (0.267, 0.267) RelativeYY, max 148, positioned on the DJ projection. TargetRing, ApproachRing, PatternTicks, TapHint, JudgeLabel, ComboLabel.
  - `DesktopHint`; `HoloTagButton`; Boss HUD (`TugBar`, `SongBar`).
  - **Cards:** PayoutCard, DropBanner, HeadlineBanner, MovingDayCard, BossResultCard, FanMailCard, ToastStack, ShoutBanner.
  - **New `StreakCard`:** after the day's claim, about 3 s: "Gig day 3 · +40 👏" + "Tomorrow: free Record Crate" (the next row's best reward).
  - **New `GiftCard`:** EncoreTip, FanRush, BossGift, each with a secondary "See SHOP" button (the R3 next convenience; no timer).
- **Progressive reveal:**
  - Minute one: HypeMeter, GoalChip and BeatRing only.
  - Counters at the first Cheers; GearButton when gear is first affordable.
  - LeftColumn, BoardsButton and ReactButton at TutorialStep 3; CrowdMeter at ActivePlayers ≥ 2; boost buttons when a token is owned.
  - The Starter Bundle never shows before TutorialStep 3.
- **Goal logic:** unchanged; player words only.
  1. No drop: "Next: First drop".
  2. Affordable gear: chip gold, hologram shown.
  3. The cheapest unowned gear.
  4. All owned: "Next: <venue>" with Fans progress.
  5. The cheapest level-up.
- **Panels** (glass, centred, Size 0.6x0.72, MinSize 300x260; `Title`, `CloseButton`, `List` ScrollingFrame; Motion Settle and Leave):
  - **`GearPanel`:** `Row_<id>` with Icon (ViewportFrame), NameLabel, LevelLabel and LevelBar, EffectLabel (row.words; + "Ice +12%" when a finish is equipped), CostLabel, BuyButton, StatusLabel.
  - **`VenuePanel`:** CurrentLabel, NextLabel, FansBar, GearChecklist, UnlockList (+ "Free Record Crate"), KeepNote, BookButton.
  - **`StylePanel`:** glow swatches (`SelectButton`, `LockLabel`).
  - **`StorePanel`:**
    - Rows `Row_<Key>`: NameLabel, BlurbLabel (exactly what it gives), PriceLabel from `Price_<Key>`, BuyButton ("Owned ✓").
    - Crate and bundle rows add an `OddsButton` that opens CratePanel's odds view.
    - Starter row: `CountdownLabel` from `StarterEndsAt` (real time).
    - The highlighted row (StoreHighlight) gets a gold stroke.
    - Random rows are hidden when `PaidRandomAllowed` is false; VinylPack shows only then.
  - **`CratePanel` (new):**
    - Tabs: `CratesTab`, `CollectionTab`, `CraftTab`, `StreakTab`.
    - **CratesTab:**
      - `FreeCountLabel` "📦 2 free".
      - `OpenFreeButton` "OPEN" and `OpenTenButton` "OPEN ALL (up to 10)".
      - `OddsList` (4 rows: rarity colour, name, % from `Crates.Odds`, "each item ≈ x%").
      - `PityLabel` "Epic+ in ≤ 7 · Legendary in ≤ 52".
      - `FeaturedLabel` when FeaturedGear ≠ "".
      - `BuyOneButton` and `BuyTenButton` (prices; hidden if PaidRandomAllowed is false).
      - `VinylLabel`.
      - The odds are always visible before Buy.
    - **CollectionTab:** a grid of 44 cells (gear × finish), owned cells coloured with rank pips, `EquipButton` per owned cell → `Mod_Equip`, and "Finishes 6/44".
    - **CraftTab:** pick gear and finish, `CraftCostLabel`, `CraftButton` → `Mod_Craft`.
    - **StreakTab:**
      - `DaysLabel` "Gig day 12 · best 14";
      - a 7-cell ladder with today's cell;
      - `SaversLabel` "🛡 1 saver";
      - `RepairBox`, visible when StreakLostDays > 0 and now < StreakRepairUntil: "Restore 5 days · ends in 31:12:05", `RepairButton` (uses a saver) and `BuySaverButton`;
      - `FloorNote` "A missed day never drops you below your last full week".
  - **`CrateReveal` (new):**
    - Full-screen glass overlay with a ViewportFrame centred at 0.5x0.55.
    - `RarityLabel`, `NameLabel`, `RankLabel`, `VinylLabel`, `EquipButton`, `NextButton`, `CloseButton`; a tap skips.
    - `ResultsGrid` for 11-packs.
  - **`BoardsPanel` (new):**
    - Tabs Groove · Boss · Headliners; rows from `ReplicatedStorage.Boards`.
    - `SkillNote` "Skill boards: boosts, passes and finishes don't count" on Groove and Boss; "All bonuses count" on Headliners.
    - `YourBestLabel` and `WeekResetLabel`.
  - **`SettingsPanel`:** revision 2's controls, plus `ShowReactionsToggle` and `QuickRevealToggle`. `InviteButton` (`SocialService:PromptGameInvite`). `LineupButton`.
  - **`CalibratePanel`:** CalibratePad, ResultLabel, ApplyButton.
- **Chat:** Roblox TextChatService UI only (ChatDock config). Docked bottom-right at Scale; no game TextBox. Bubbles over the DJs. The venue prefix is coloured with the venue accent.
- **Split of work:**
  - **Scripter:** names, Visible, Text, handlers, prompts via `Store_PurchaseRequest`, projection, reveal, countdown math (`StarterEndsAt − serverNow`). Every value comes from attributes.
  - **ui-designer:** glass, strokes, fonts, glyphs, 44 px targets, contrast; rarity colours ChromeWhite, LaserCyan, Ultraviolet, PerfectGold; and a check that the CrateReveal glow is one pulse below 3 Hz.
- **Gacha look rules:**
  - The reveal is a record pulled from a crate, not reels or a wheel.
  - No coin cascade, slot jingle or ticking under a purchase.
  - No fake near-miss.
  - The odds view is one tap from every Buy.

## Signature Moments
Times at 120 BPM.

1. **Your Drop** (first at about 0:15).
   - **Build:** meter full → DropTag gold, Riser and BuildFilter. The hush (downbeat − 0.4 s): music to 8%, HushKick, booth to 40%, HushSpot.
   - **DROP:** DropHit + CrowdRoar, camera punch, lasers fan, PyroBurst, Confetti, LED burst, the DJ's cheer emote, the aura flare, "DROP! x3".
   - **Eruption:** 8-16 beats. **Payout** at DropEndBeat: PayoutChord + Applause, and the PayoutCard counts up.
   - **First of the day:** StreakCard. **First ever:** the Taste.
   - **Reduced Motion:** no punch or shake, fixed lasers, PyroGlow.
   - **Builders:** scripter (RhythmService, MusicSync, StageFx, CameraRig, Hud, HoloShop, RetentionService); world-builder (HushSpot, Fx, emitters).
2. **Gear Arrives** (about 1.2 s).
   - The hologram tag is tapped → on the next downbeat the piece drops on a Beam cable, settles, plays GearLand and GearCable, then its test effect.
   - It wears its equipped finish colour.
   - **Builders:** world-builder (templates, GearPreview); scripter (StageService, StageFx, HoloShop).
3. **The Headline Drop** (about every 70-110 s).
   - The crowd bar fills → riser and hush for all → wide lineup shot for 16 beats, HeadlineBurst, the SkyRig fan, every booth fires, WingLights turn gold. Banner "HEADLINE DROP · 6 DJs on beat · everyone x2".
   - The co-op card follows, with "+friends" when a friend contributed.
   - **Builders:** scripter (SetService, StageFx, CameraRig); world-builder (SkyRig, HeadlineScreen).
4. **DJ VOLT** (every 3 tracks, about 38 s).
   - Intro: BossRewind, BossToms, VOLT slides onto the wall; the tug bar and song bar appear, plus pattern ticks.
   - Win: CrowdChant, VOLT bows, trophy; a free crate on the first win per venue. Loss: CrowdAww then Applause.
   - **Builders:** scripter (SetService, RhythmService, StageFx, Hud); world-builder (HeadlineGui).
5. **Moving Day** (Venue_Book).
   - SwapBeat: the camera pulls and pushes over 3 s, the backdrop swaps, the pit fills, the tint changes, then the roll call of every gear's test effect.
   - MovingDayCard ("CLUB · ×2 👏 · gear up to LV 10 · free Record Crate"); ShoutVenue to all.
6. **Crate Dig** (new; about 2.2 s per card).
   - Tapping OPEN (or a paid grant) brings the CrateReveal overlay: the crate lid lifts (CrateOpen), a sleeve slides out glowing in the rarity colour (one pulse; RevealCommon…RevealLegendary).
   - The gear spins into view in its finish: "ICE LASER RIG · RARE · NEW".
   - EQUIP puts it on stage at once: the booth's gear recolours and a Legendary gains its FinishSheen.
   - Everyone else sees your booth change colour.
   - **Builders:** scripter (CrateService, CrateFx, StageService.applyFinish); world-builder (RecordCrate preview, FinishSheen).

## Connection Point
No new zone. Revision 3 attaches only to existing surfaces:
- **WingL and WingR `Grille`** ((−108, 12, −30) and (108, 12, −30)): `BoardGui` on the +Z face, tag BoardScreen.
- **Each `Booth<i>.NamePlate`** ((cx, 5, −22.75)): `ReactionBillboard` at StudsOffset (0, 10, 4).
- **Gear models:** `Finish` attribute and recolourable `accentParts`.
- **ReplicatedStorage:** `Boards` folder, `Assets.CratePreview`, `Assets.Fx.FinishSheen`.
- **TextChatService** configuration (ChatVersion TextChatService).

Mechanism: attribute and remote driven; no movement, no doors, no streaming change.

## Script Modifications
Nothing is built yet, so "CURRENTLY" means revision 2's specification.

- **Main.** CURRENTLY: boot, 7 remotes, 28 scripts, init order without the new services. CHANGE: 14 remotes; new asserts (odds, pity, prices, accentParts, CratePreview, FinishSheen); the init order above with PolicyGate and the new services; join and leave steps; new DevHooks ops. READS: Balance (Crates, Prices, Assist), Products. EDGE CASES: PolicyGate.load must never block the join (task.spawn; false until loaded). INTERACTION: MonetizationService init stays last.
- **PlayerSchema / PlayerData.** CURRENTLY: revision 2 DEFAULTS. CHANGE: the new fields in Player Data; field lists for mods, equipped and gifts. READS: —. EDGE CASES: whole-map `mods` and `equipped` must save deletions (unequip); reconcile refuses fractional vinyl and crates. INTERACTION: schema v1 is unchanged because nothing has shipped.
- **Analytics.** CURRENTLY: onboarding funnel, two economies, 7 custom events. CHANGE: the Store funnel, Vinyl and Crates economies, the full telemetry table. EDGE CASES: never log text; value must be a number. INTERACTION: called by every service.
- **SetService.** CURRENTLY: set, crowd, boss. CHANGE: `featuredRow()` and the `FeaturedGear` attribute; at track end, calls RhythmService.onTrackEnd then BoardService. EDGE CASES: no featured row → "". INTERACTION: CrateService reads featuredRow.
- **RhythmService.** CURRENTLY: scoring with `windows(difficulty)`. CHANGE:
  - assist-aware windows, gain, loss, drop bonus and boss clear;
  - `FirstCheersSeconds`;
  - track counters for boards;
  - streak claim on drop;
  - Fan Club and Fan Rush in Fans;
  - free crate on the first boss win per venue;
  - friend multiplier on headlines;
  - Hype Hour in perHitBase.

  READS: AssistService, RetentionService, Products/pass cache, `boosts.hypeHourEndsAt`. EDGE CASES:
  - The Hype Hour end is checked by time on every credit, never by a timer callback alone.
  - The assist level used is the one at judgement time.
  - A track is "assisted" if any beat was judged at level > 0 or with DevWindow.

  INTERACTION: client prediction must use the same `AssistLevel`.
- **StageService.** CURRENTLY: gear, venue, glow, fans. CHANGE: `applyFinish`; applyGear calls it; glow recolour skips accent parts with a finish. EDGE CASES: equipping a finish on gear not yet owned is stored and applied when the gear lands. INTERACTION: StageFx recolours emitters from `Finish`.
- **ProgressionService.** CURRENTLY: handlers plus the streak. CHANGE: the streak moves to RetentionService; Venue_Book grants `Crates.VenueBookFree` in the same update; stall hooks. EDGE CASES: Showcase and Venue DevHooks must not grant crates (dev path passes `noGift`). INTERACTION: RetentionService, CrateService.
- **MonetizationService.** CURRENTLY: 2 products, 2 passes. CHANGE: 13 catalog rows, the grants table, server-side prompts via `Store_PurchaseRequest`, PolicyGate inside crate grants, FirstPurchase, CheersPackAmount, Studio price warnings. EDGE CASES:
  - A grant always pays: an expired offer, savers at the prompt cap, or policy denial → fallback Vinyl.
  - An update failure → NotProcessedYet; the rolls are discarded and rerolled on retry, which is safe because nothing was granted.

  INTERACTION: exactly one ProcessReceipt.
- **RhythmMath.** CHANGE: `windows(d, assist, bpm)` with the clamp; `sums` with mods; `perHitBase` with Hype Hour; `fansForDrop` with Fan Club and Fan Rush; `crateOdds`, `modId`, `parseModRanks`; selfTest cases. EDGE CASES: the clamp keeps Good < half a beat at 150 BPM (0.15 + 0.04 = 0.19 < 0.2 − 0.02 → clamped to 0.18).
- **Balance / Content / Products.** CHANGE: every new row above.
- **DropClient.** CHANGE: boot adds CrateFx and ChatDock.
- **ClientState.** CHANGE: `assistLevel()`, `serverNow()`.
- **BeatInput.** CHANGE: prediction with AssistLevel and bpm.
- **StageFx / CrowdFx.** CHANGE: finish colours, FinishSheen, reactions.
- **Hud / Panels / Notify / Sfx.** CHANGE: the new HUD layout, CratePanel, CrateReveal hosting, BoardsPanel, StreakCard, GiftCard, TimerChip, ReactionTray, Store changes, new messages and SFX keys.
- **Unchanged:** RateLimiter, DayMath, MusicSync, CameraRig, HoloShop (finish colour only), ButtonFeel.
- **New scripts** (8): PolicyGate, AssistService, RetentionService, CrateService, BoardService, CrowdService (server); CrateFx, ChatDock (client).

## Progression Arc
- **Garage (0-20 min):** learn the beat, first drop, Light Bar → Confetti Cannon; first Gig Day; Assist catches early stumbles.
- **Club (~20 min):** ×2 Cheers, cap 10, lasers, LED Wall and mirror ball, the first free Record Crate on booking (the first finish on stage); D1 brings the day 2 crate.
- **Festival (~75 min):** ×4, cap 15, pyro and fireworks; collection goals (Finishes x/44), Vinyl crafting starts; weekly Groove board attempts.
- **Stadium (~4 h):** ×8, cap 20, Jumbotrons show your name; boss mastery for trophies; Boss board.
- **Space Stage (~14 h, D8-28):** ×16, cap 25, Hologram DJ; Afterglow Legendary finishes; Headliners board; weekend rivals and featured gear keep the late game social.

Each venue escalates screen intensity and adds one new layer (crates → craft → boards → social) rather than repeating.

## Build Order
1. **world-builder, first:**
   - the drop palette and voxel assets;
   - the 11 Gear and 5 Venue templates (with exact accentParts names), GearPreview copies;
   - the 13 `Assets.Fx` (incl. FinishSheen) and `Assets.CratePreview.RecordCrate`.

   The scripter's visuals depend on these names.
2. **In parallel:**
   - **world-builder:** Arena, Wings (Grille as a single Part with `BoardGui`, tag BoardScreen), Booth1..8 (incl. `NamePlate.ReactionBillboard`, FrontFill, HushSpot, CrowdPit), SpawnLocation; Lighting values; tags; StreamingEnabled false; SoundService objects; TextChatService ChatVersion = TextChatService (if the MCP cannot set it, report it and the studio_ui gate covers it); camera-frame captures incl. the chat-open capture.
   - **luau-scripter:**
     1. Remotes (14).
     2. Config (Balance, Content, Products), RhythmMath (+ selfTest), DayMath.
     3. PlayerSchema, RateLimiter, PlayerData port, Analytics, PolicyGate.
     4. StageService, SetService, AssistService, RhythmService, ProgressionService, RetentionService, CrateService, BoardService, CrowdService, MonetizationService.
     5. Main with DevHooks and lightFloor.
3. **luau-scripter:** TapGui and DropGui (incl. CratePanel, CrateReveal, BoardsPanel, ReactionTray, StreakCard, GiftCard, TimerChip), DropClient and the 14 client modules. Then:
   - cross-check every FireServer path and payload against its handler;
   - `DevHooks MathCheck` = "ok", `LightFloor` = "ok";
   - `script_grep "ProcessReceipt"` returns exactly one assignment;
   - grep that no client code runs anything but UI on `PromptPurchaseFinished` / `PromptProductPurchaseFinished`.
4. **Music** (can trail): 4 instrumental tracks + 1 boss track from the licensed library. The Game Master verifies them with PreloadAsync into `content/assets.json`; the scripter measures BPM, offset and drops with the AudioAnalyzer probe; same for SFX.
5. **Then:**
   - review: Foreman C1 stays HIGH until product ids exist (13 rows); R2 must find no client grant.
   - UI polish.
   - playtester: Test 4 LightFloor; Test 6 tags incl. BoardScreen 2; Test 7 Showcase ≤ 700 parts, lights ≤ `Fx.MaxLightsLow` on Low, FPS.
   - computer-player.

## Part Budget
| Zone or agent | Parts | Notes |
|---|---|---|
| Arena | 25 | Floor, StageDeck, Barricade ×4, Trusses ×9, TopBeam ×4, HeadlineScreen, HeadlineFrame, SkyRigBody, SkyRigHeads, WideShot, SpawnLocation |
| Wings | 6 | 2 × (Tower, Grille, WingLights); BoardGui adds no parts |
| Booths (static) | 248 | 8 × 31; ReactionBillboard adds no parts |
| Gear (runtime, worst case) | 216 | 8 × 27; finishes recolour, never add parts |
| Taste preview (client-local) | 27 | once per player |
| Next-gear hologram (client-local) | 4 | one at a time |
| Crate reveal | 0 | ViewportFrame in PlayerGui, outside Workspace |
| Reserve | 174 | |

Total 700 of 700, hard limit 3,000.
- **Worst case under `Workspace.Map`:** 495 server (Showcase) + 31 client = 526.
- **Outside the count:** characters, templates, GearPreview, CratePreview, Fx.
- **Lights budget** (unchanged; FinishSheen has no light): SkyRig 2, WingLights 2, FrontFill 8, backdrops ≤ 16, lasers + mirrorball 16, aura 8, HushSpot 8 (0.4 s). That is ≤ 52 steady vs 60 High; Low ≤ 10, Mid ≤ 24.
- **Particles on Low:** your drop ≤ about 110; others Confetti only; steady ≤ about 250. FinishSheen is own-booth only on Low.

## PLAY-TEST WALKTHROUGH
Goal: as a new player, earn your first Cheers inside 60 s, tap to your first drop (claiming Gig Day 1), buy your first gear from its hologram, take part in a headline drop, book the Club with your gear kept, open the free Record Crate it gives, prove a paid crate grant is idempotent and fails closed under policy, and send a crowd reaction.

**Proof:** execute_luau, `datamodel_type: "Server"`, within 20 seconds of the last step:
- Progress: `Players.<name>` attributes `VenueIndex = 2`, `Gear_lightbars >= 1`, `TutorialStep = 3`; ReplicatedStorage `HeadlineDrops >= 1`.
- R1: `FirstCheersSeconds <= 60`.
- R5: `StreakDays >= 1`.
- Crates: `CratesOpened = 2` exactly (1 free + 1 paid; the duplicate receipt did not double-grant); `Vinyl >= 15` (the fallback grant under the denied policy).
- Reaction: `Workspace.Map.Booths.Booth4` attribute `Reaction = 1`.

Backup: `Drops >= 1`, `Fans >= 1`.

**Rhythm transport:** computer-player cannot hit beats through MCP latency, so it uses Studio-only `Window "slot"`. The server then judges the first tap per slot as at least Good, while taps still go TapZone → BeatInput → `Rhythm_TapBatch` → RhythmService.

**Controls:**
- Tap: click `Players.<name>.PlayerGui.TapGui.TapZone` (`user_mouse_input` with the instance path) or Space.
- Buttons (under `Players.<name>.PlayerGui.DropGui`):
  - `Hud.HoloTagButton`, `Hud.GearButton`;
  - `Hud.LeftColumn.VenueButton`, `VenuePanel.BookButton`, `VenuePanel.CloseButton`;
  - `Hud.LeftColumn.CratesButton`, `CratePanel.CratesTab.OpenFreeButton`, `CrateReveal.CloseButton`, `CratePanel.CloseButton`;
  - `Hud.BottomBar.ReactButton`, `Hud.ReactionTray.React_fire`.
- DevHooks: `return game.ServerStorage.DevHooks:Invoke("<Op>", ...)` (Server).
- No chat typing is required.

**Hazards per zone:** Workspace.Map.Arena: none | Workspace.Map.Booths: none | Workspace.Map.Wings: none. There is no damage anywhere; the character is anchored, so "cannot walk" is expected.

**Steps** (solo, so BoothIndex 4, cx −12). Steps 1-3 run back to back with no screenshot in between: the R1 clock runs from `DataState = "Ready"`.
1. **Start play and spawn** at `Workspace.Map.Arena.SpawnLocation`. Within 10 s expect:
   - `DataState = "Ready"`, `BoothIndex = 4`, `TutorialStep = 0`, `Cheers = 0`, `VenueIndex = 1`, `LevelCap = 5`, `Difficulty = "Easy"`, `AssistLevel = 0`, `StreakDays = 0`, `FreeCrates = 0`;
   - `PaidRandomAllowed` is a boolean within 15 s;
   - HumanoidRootPart within 4 studs of (−12, 7.5, −28); `Booth4.OwnerUserId` = your UserId;
   - `SetState = "Playing"` within 6 s; Client: `CurrentCamera.CameraType == Scriptable`;
   - Client: `DropGui.Hud.HypeMeter.Visible = true` (the R1 progress bar is on screen from the start).

   If `BossActive` is true, wait for the next track (and note the time; the R1 proof then allows the boss gap).
2. **Slot window.** Server `DevHooks:Invoke("Window", "<name>", "slot")` → "ok slot"; `DevWindow = "slot"`.
3. **First Cheers (R1).** Click TapZone 3 times about 1 s apart. Within 2 s expect `TapsScored >= 1`, `Hits >= 1`, `TutorialStep = 1`, `Cheers >= 1`, and **`FirstCheersSeconds` set and `<= 60`**.
4. **Lighting floor.** `DevHooks:Invoke("LightFloor")` → "ok". `screen_capture` once: the DJ, deck, four fans and the HYPE bar are distinguishable (note it either way).
5. **First drop and Gig Day.** Click TapZone every 0.6-1.5 s until `Drops >= 1` (≤ 12 clicks). Expect `DropEndBeat > DropStartBeat`, `TutorialStep = 2`, **`StreakDays = 1`, `StreakClaimedToday = true`**. After the drop ends, `Fans >= 10`.
6. **Hologram.** Click until `Cheers >= 50`, then stop. Expect `Hud.HoloTagButton.Visible = true` (Text contains "Light Bar" and "50"); Client `Booth4.ClientFx.Hologram_lightbars` exists.
7. **First gear.** Note Cheers C1. Click `Hud.HoloTagButton`. Within 3 s expect:
   - `Gear_lightbars = 1`, `Cheers = C1 − 50`, `TutorialStep = 3`;
   - `Booth4.Gear.lightbars` with 4 BaseParts;
   - `Hud.LeftColumn.Visible = true` and `Hud.BottomBar.ReactButton.Visible = true`.
8. **Headline.** `DevHooks:Invoke("FillCrowd")` → `CrowdMeter = CrowdTarget − 1`. Click TapZone twice. Expect `HeadlineArmed = true`, then `HeadlineDrops >= 1` within 12 s.
9. **Venue, gear kept, free crate.**
   1. `DevHooks:Invoke("Fans", "<name>", 2500)`; Gear haze, speakers and confetti at 1 → `VenueReady = true`.
   2. Note Cheers C2.
   3. Click `Hud.LeftColumn.VenueButton`, then `VenuePanel.BookButton`.
   4. Within 3 s expect:
      - `VenueIndex = 2`, `LevelCap = 10`, `Booth4.Venue = 2`, `Booth4.Backdrop` VenueId "club";
      - `Cheers >= C2`, `Gear_lightbars = 1`, `Booth4.Gear` holds 4 Models;
      - **`FreeCrates = 1`**.
   5. Click `VenuePanel.CloseButton`.
10. **Open the free crate.** Click `Hud.LeftColumn.CratesButton` → `DropGui.CratePanel.Visible = true`, and `CratePanel.CratesTab.OddsList` has 4 visible rows. Click `CratePanel.CratesTab.OpenFreeButton`. Within 3 s expect:
    - `FreeCrates = 0`, `CratesOpened = 1`;
    - `LastReveal` matches "<gearId>:<1-4>" with gearId one of the 7 gear with venueMin ≤ 2;
    - `ModRanks` non-empty; `PityEpic` is 1 (or 0 if the roll was Epic+);
    - `DropGui.CrateReveal.Visible = true`.

    Click `CrateReveal.CloseButton`, then `CratePanel.CloseButton`.
11. **Paid crate: idempotent and fail-closed.**
    1. `DevHooks:Invoke("Policy", "<name>", "allow")` → "ok allow".
    2. `DevHooks:Invoke("Receipt", "<name>", "RecordCrate1", "wt-1")` → expect `CratesOpened = 2`.
    3. Again with the same id "wt-1" → `CratesOpened` still 2 (ledger).
    4. Note Vinyl V1. `DevHooks:Invoke("Policy", "<name>", "deny")`, then `Receipt ... "wt-2"` → expect `CratesOpened` still 2, `Vinyl >= V1 + 15`, `PaidRandomAllowed = false`.
    5. `Policy ... "reload"`.
12. **Crowd reaction.** Click `Hud.BottomBar.ReactButton`, then `Hud.ReactionTray.React_fire`. Within 2 s expect `Workspace.Map.Booths.Booth4` attributes `Reaction = 1` and `ReactionBeat >= 0`. Client: `Booth4.NamePlate.ReactionBillboard.Enabled = true` and `ReactionLabel.Text` contains "FIRE".
13. **Optional, report only:**
    - **Assist.** `Window normal`, then click TapZone every ~1.5 s for 40 s → `AssistLevel >= 1` (read `DevHooks:Invoke("Assist", "<name>")`). Then `Window slot`, click every beat-ish for 40 s → AssistLevel steps down.
    - **Boss.** `Track boss1` + `AutoGroove true` → `Hud.TugBar.Visible`, then `BossClears >= 1`, and `FreeCrates` +1 (first boss win at venue 2).
    - **Streak.** `DevHooks:Invoke("Streak", "<name>", 12, -3, 0)` then `Rejoin` → `StreakDays = 7`, `StreakLostDays = 5`, `StreakRepairUntil > os.time()`.
    - **Chat.** Client: `TextChatService.ChatVersion == Enum.ChatVersion.TextChatService` and `BubbleChatConfiguration.Enabled == true`.

**Abort if:**
- `BoothIndex` is not set within 15 s, or `SetState` never reaches "Playing" within 15 s;
- `DevHooks LightFloor` ≠ "ok";
- `TapsScored` is 0 after 5 clicks with slot, or `FirstCheersSeconds` > 60 with the steps run as written;
- `Drops` is 0 after 30 scored hits, or `VenueReady` stays false after step 9's grants;
- `CratesOpened` rises twice for receipt "wt-1" (a CRITICAL ledger bug), or a denied-policy receipt rolls a crate (a CRITICAL policy bug);
- the camera is not Scriptable, or any error appears from Main or a Service.

## Risk Areas
- **Dark scene goes muddy or black: HIGH, mitigated.** Ambient floor, FrontFill, near-white tints, `lightFloor()` at boot, playtester and computer-player.
- **Paid random items fail open or double-grant: HIGH, mitigated.**
  - Server-side prompts only after PolicyGate.
  - The roll happens inside the single ProcessReceipt with the ledger in the same update.
  - A policy denial at grant time pays stated Vinyl, never a roll, never a refusal.
  - The walkthrough step 11 proves both; the reviewer greps for exactly one ProcessReceipt and no PromptPurchaseFinished grant (R2).
- **Pay-for-advantage sours the co-op feel: MEDIUM.**
  - Skill boards exclude every purchase and assist.
  - Headline drops share boosts.
  - Bonuses are capped (MaxStackMult, MaxGainMult, MaxDropBeats).
  - Telemetry FirstPurchase vs ReturnDay lets Phase 3 see whether payers or non-payers churn.
- **Streak loss harms more than it helps: MEDIUM.** Floor at 7-day milestones, auto savers, a free weekly saver, a real 48 h repair, nothing ever revoked. Track `StreakBroken` → `ReturnDay`; if D7 falls, switch the floor to "never drops" with a config row (`Streak.FloorEveryDays = 1`).
- **Assist inflates scores or feels patronising: LOW.** Never announced; perfect windows are untouched; boards exclude assisted runs; the Good window is clamped below half a beat.
- **Client prediction disagrees with the server:** both read the same RhythmMath with `AssistLevel`; the attribute replicates before the next batch.
- **Chat dock overlap on small phones: MEDIUM.**
  - Bottom-right dock at Scale; the HUD keeps that region clear.
  - The world-builder's chat-open capture at 844x390 checks it.
  - If TextChatService ignores alignment on a device, ui-designer moves BoardsButton, never the ring.
- **TextChatService ChatVersion cannot be set through the MCP:** a studio_ui fallback (below). CrowdService warns at boot.
- **Free text:** Roblox filters per recipient; the game never reads `message.Text`. Reactions are server strings. No TextBox (ui-designer and luau-reviewer check).
- **OrderedDataStore budget:** writes ≤ 1/min per player, reads every 2 min per server, all in pcall with retry; Studio uses memory.
- **The no-reset economy plus mod bonuses can explode: MEDIUM.** Bonus ≤ +52.5% per gear, MaxStackMult, CheersCap; the CapReached and VenueBooked telemetry.
- **Audio latency, unmeasured BPM, unauthorized audio:** as revision 2 (calibration, Easy windows, silent rows until verified, BeatClick fallback).
- **The timestamp payload:** bounded, monotonic, one per beat, rate-capped; reviewer R3 check.
- **Metadata drift into the phonk/aura, battle or spin/crate clusters: MEDIUM.** The forbidden-word list covers title, description, keywords, badges, update names and product names shown in the Creator Hub.
- **Low-end phones:** fixed parts, lights caps, particle scale, FinishSheen own-booth only on Low, Test 7 Showcase.
- **Photosensitivity:** flash and sweep caps; the reveal is one pulse; Reduced Motion.
- **R15 and emotes:** pcall; the studio_ui gate. **Max Players 8:** the studio_ui gate.
- **Script count 36:** one module per system; new content is a config row.

## Mobile Checklist
- [x] every action has a touch path (tap anywhere; HUD, hologram tag, panel buttons, BottomBar, ReactionTray; chat through Roblox's own touch UI; touch controls disabled because the avatar never moves)
- [x] UI Scale-based, 44 px MinSize on every button, text ≥ 14 px, DeviceSafeInsets, LandscapeSensor, top band and chat dock kept clear
- [x] parts under budget (526 worst case of 700; hard limit 3,000)

## WAITING ON AIDEN
- { "gate": "universe", "ask": "When HYPE DROP is scheduled (after Giant Pumpkin's Drop 5), create its universe once in Studio (Baseplate > Publish to Roblox as a new experience, Private).", "since": "2026-10-21" }
- { "gate": "studio_ui", "ask": "Experience Settings for the new universe: Places > Max Players 8; Avatar > R15 only; Security > Enable Studio Access to API Services; and, only if the MCP cannot set it, Explorer > TextChatService > ChatVersion = TextChatService.", "since": "2026-10-26" }
- { "gate": "questionnaire", "ask": "Answer the maturity questionnaire honestly for HYPE DROP revision 3: Minimal-grade content (neon DJ stage show, instrumental licensed music, friendly robot rival; no violence, blood, fear, romance, crude humour, alcohol or smoking); declare Paid Random Items (Record Crates and the Starter Bundle, odds shown, PolicyService gated); Roblox built-in chat via TextChatService (no custom free-text input); no paid trading; audience stays 16+ until the highly-engaged gate.", "since": "2026-10-26" }
- { "gate": "questionnaire", "ask": "Confirm the 16+ audience and label plan: keep content at Minimal-grade so the label can stay low with Paid Random Items declared as a compliance descriptor, accepting that ages 5-8 may be excluded in some regions by the descriptor.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price game pass 2x Cheers (doubles Cheers, never Fans) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price game pass VIP Booth (Gold glow and gold nameplate trim, cosmetic) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price game pass Fan Club (+25% Fans from drops and headline drops) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Decide whether an Auto Groove pass exists at all (architect still recommends no; if yes: Good-only hits at combo x1, no meter, no Fans, capped at 40% of manual income, excluded from boards) and, if yes, its price.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price developer product Hype Shot (fills your HYPE meter once) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price developer product Crowd Push (+25% of the server's Crowd meter, helps everyone) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price developer product Record Crate (one random gear finish; odds 70/22/7/1 shown; pity Epic+ by 10, Legendary by 60) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price developer product Record Crate x10 (+1 bonus, 11 rolls) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price developer product Streak Saver (one saver; restores a broken Gig Days streak within 48 h or covers a missed day automatically) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price developer product Cheers Pack (Cheers equal to 600 hits at your current pay rate, shown before purchase) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price developer product Hype Hour (x2 Cheers for 30 real minutes, stacks with 2x Cheers) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price developer product Starter Bundle (3 Record Crate rolls + 2 Hype Shots + 1 Streak Saver; once per player; available 48 h from first join on a real server timer) and send its id.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Price developer product Vinyl Pack (150 Vinyl to craft a chosen finish; shown only to players whose region restricts paid random items) and send its id.", "since": "2026-10-26" }

ARCHITECTURE COMPLETE