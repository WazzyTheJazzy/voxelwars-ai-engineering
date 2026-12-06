# Memo: Drop 5, the fair's games and a living map
I read these sources on 15 Oct 2026. "Guide" means a community guide site, not a primary source. "Inference" means my own reasoning. This memo builds on memo 100 and does not repeat it. I changed no repository files.

## Summary: five findings that matter most
1. **Top games tie their side games into the main loop.** The rewards are things the main loop needs, the entries are things it produces, and the games run on timers or cooldowns while players wait (§1). No public data shows how much a minigame changes retention.
2. **Real giant-pumpkin festivals already run our games.** They have regattas in 1,000-lb pumpkins, guess-the-weight booths and pumpkin bowling. County fairs add pedal tractor pulls, sheaf tosses and pig races (§2).
3. **Our coins make any random prize a paid one.** Roblox bans playable simulated gambling at every content label. Its paid-random-items rules cover items bought with paid in-game currency, and we sell coins for Robux. Every fair game must be free, decided by skill, and pay a published reward (§3).
4. **Co-op must work with no chat at all.** Chat has needed an age check since January 2026. Roblox Kids accounts start with communication off, and users who skip the check have none (§3).
5. **Design for one thumb.** About 80% of Roblox's daily users were on mobile in 2024. Each game should use one gesture with generous timing, and nothing should sit in the bottom corners or at the screen edges (§4).

## 1. Side activities in top Roblox games
No source says which feature moved retention. The evidence is what top games keep shipping.

**Short windows while players wait**
- Grow a Garden's Summer Harvest (2025) opened for 10 minutes every hour ([esports.gg](https://esports.gg/news/roblox/how-to-get-more-points-in-grow-a-gardens-summer-harvest-event/), guide).
  - Everyone's fruit went into one server total, and that total set the reward tier.
  - There was no ranking of players.
- Its Fall Market ran 19 Sep to 10 Oct 2026 ([RBLX Guide](https://rblxguide.com/games/grow-a-garden/updates/grow-a-garden-fall-market-event-guide), guide).
  - Every half hour, five acorns landed across the map for five minutes.

**Repeats limited by cooldowns, with bigger rewards behind longer cooldowns**
- Bee Swarm's Memory Match is a 16-tile board with 8 tries ([Natro docs](https://mintlify.wiki/NatroTeam/NatroMacroDev/guides/memory-match)).
  - The cooldown is 2, 4 or 8 hours, depending on the variant.
- Pet Simulator 99 mixes free, cooldown, token-gated and daily-limited minigames ([Bloxodes](https://bloxodes.com/wiki/pet-simulator-99/minigames), guide).

**Rewards that the main loop needs**
- Bubble Gum Simulator Infinity's minigames cost tickets and pay dice for its board game ([Sportskeeda](https://www.sportskeeda.com/roblox-news/bubble-gum-simulator-infinity-world-2-guide), guide).

**Entries that the main loop produces**
- In the Fall Market, the Harvest Spirit asks players for crops of a given trait ([Pro Game Guides](https://progameguides.com/roblox/complete-grow-a-garden-fall-market-update-guide/), guide).
  - Every submission fills a server meter.
  - A full meter triggers the "Fall Bloom", which restocks the shops and can mutate crops.
- That meter is Grow a Garden's signature mechanic, so we should not copy it.

**Daily finds for each player**
- Bee Swarm hides stickers that respawn every day ([Sportskeeda](https://www.sportskeeda.com/roblox-news/how-get-stickers-bee-swarm-simulator), guide).
  - Each player sees different ones, up to seven.
- Dress to Impress hid 30 eggs in its lobby at Easter 2025 ([Pro Game Guides](https://progameguides.com/roblox/all-dress-to-impress-easter-egg-and-emoji-locations/), guide).
  - Finding them all unlocked a pose.

**A new game in each week of an event**
- Adopt Me's Halloween 2025 opened with Tile Hop ([Destructoid](https://destructoid.com/?p=612462), guide).
  - A fall only respawns you, and finishing first pays more.
- Sleep or Treat followed on 17 Oct ([Sportskeeda](https://www.sportskeeda.com/roblox-news/when-next-adopt-me-update), guide).

**Shared goals instead of chat**
- Fisch kept its Cults Curse fishing pool locked until all players together had caught 285.7M fish ([Sportskeeda](https://www.sportskeeda.com/roblox-news/cults-curse-event-bestiary-fisch-guide), guide).
- Roblox's LiveOps guide names Overlook Bay 2's fishing tournament as a side event that drives engagement ([Roblox](https://create.roblox.com/docs/production/game-design/liveops-planning)).

**Few leaderboards**
- These side games mostly reward reaching a threshold, a personal speed or a server total.
- I found no documented side activities for Theme Park Tycoon 2.

**How a minigame can feed the loop instead of competing with it (inference)**
1. Pay in the loop's own currency, capped below what growing earns in the same time.
2. Use what the loop produces as the game piece, such as your pumpkin as a boat or a ball, without using it up.
3. Put the games on the paths players already walk, and time them for the waits: the 3 hours between extra tends and the 10 minutes between weigh-offs.

## 2. Fair activities that translate

| Activity | Real basis | Round | Alone / with six | Prop or place it uses |
|---|---|---|---|---|
| Pumpkin regatta | Paddling hollowed 1,000-lb pumpkins, since Windsor, Nova Scotia, 1999 ([Wikipedia](https://en.wikipedia.org/wiki/Pumpkin_regatta)) | 45-60 s | NPC lanes / race | a new pond |
| Guess the weight | Closest-guess booths ([Wilsonville](https://www.wilsonvilleoregon.gov/parksrec/page/guess-weight-pumpkin)); growers estimate weight from tape measurements ([BigPumpkins](https://m.bigpumpkins.com/ViewArticle.asp?id=57)) | 15 s | yes / group reveal | growers' show pumpkins |
| Pedal tractor pull | A weighted sled, distance measured from the line, stay in the lane, 2-3 tries ([Wayne County Fair](https://waynecountyfair.org/wp-content/uploads/2025/04/Pedal_Tractor_Pull.pdf)) | 20-30 s | personal best / board | the tractor and its field |
| Sheaf toss | Pitchfork a straw sack over a rising bar, 3 tries per height ([Wikipedia](https://en.wikipedia.org/wiki/Sheaf_toss)) | 30-60 s | personal best / elimination | hay bale stacks |
| Pumpkin bowling | At the 2025 Tualatin regatta ([Tualatin Life](https://tualatinlife.com/featured/city-of-tualatin-announces-the-2025-west-coast-giant-pumpkin-regatta/)) | 30-45 s | yes / turns | pumpkin piles |
| Pig race | Crowds split into cheering sections; callers say louder cheering makes the pigs faster ([Daily Herald](https://www.dailyherald.com/20180725/news/pig-races-are-a-reason-to-squeal-at-the-dupage-county-fair-in-wheaton/)) | 30 s | NPC sections / best with others | farm animals, the barn |
| Corn maze | Punch stations with unique shapes; a full card wins ([Seven Days](https://www.sevendaysvt.com/guides/conquering-the-corn-maze-at-sam-mazzas-36446190/)) | 1-3 min | yes / together | the south corn field |
| Kite flying | An autumn tradition on harvested stubble fields ([Tagesspiegel](https://www.tagesspiegel.de/wirtschaft/windspiele-928255.html)) | 45 s | yes / side by side | the windmill hill, stubble |
| Punkin chunkin | Launching pumpkins for distance, with youth classes, since 1986 ([Wikipedia](https://en.wikipedia.org/wiki/Punkin_chunkin)) | 30 s | yes / turns | an open field |
| Lantern walk | Children's lantern processions around 11 Nov ([Wikipedia](https://en.wikipedia.org/wiki/Laternelaufen)) | a walk | together | the lantern posts, after Halloween |

**Weak fits**
- Apple bobbing.
- Seed spitting. The record is 75 ft 2 in ([Guinness](https://www.guinnessworldrecords.com/world-records/66309-watermelon-seed-spitting-farthest-distance)), but it reads as bodily-function humor, and Roblox labels crude humor Mild at the least (§3).
- A hay ride is transport, not a game. It is a cheap way to carry players to far props.
- A barn dance (a one-button rhythm game) could use the barn later.

**Judged displays need a published rubric, not a vote**
- Scarecrow contests judge entries by category and theme, on fixed posts ([Belbroughton](https://belbroughtonscarecrow.co.uk/competition.asp)).
- Stardew Valley's fair pays tokens for skill booths and judges a farm display on quality and variety ([wiki](https://stardewvalleywiki.com/Stardew_Valley_Fair)).

## 3. Kid safety and policy

**The gambling line**
- Roblox allows no playable gambling, simulated gambling included, at any label ([content maturity](https://create.roblox.com/docs/production/promotion/content-maturity)).
  - Showing gambling that can't be played is rated Moderate.
- The Community Standards, as quoted on the DevForum, bar exchanging Robux or items of value in connection with gambling ([DevForum](https://devforum.roblox.com/t/free-to-play-slot-machines-allowed/3909513)).
- Wheels, reels, scratch cards and pick-a-prize booths are therefore out, whatever they cost.

**Our coins make random prizes count as paid**
- Paid random items include those bought with paid in-game currency ([Roblox](https://create.roblox.com/docs/production/monetization/paid-random-items)).
  - Roblox's own example is spin tickets for a prize wheel.
- We sell coins for Robux (Coins S/M/L). A game that costs coins or seeds to enter and pays a random prize would need published odds and PolicyService handling.
  - It would still look like gambling.
- Make every game free to enter, with its prize shown before play.

**A borrowed skill test (UK guidance: not Roblox policy, but precise)**
- A game counts as gaming if chance affects the outcome to any appreciable extent.
- A genuine skill game:
  - publishes its rules before play;
  - rewards skill (playing with your eyes closed should mostly fail);
  - keeps every prize winnable in every game;
  - never needs a reaction faster than about 225 ms;
  - avoids gambling presentation such as chips or predicting a winner.
- Source: [Osborne Clarke on the 2010 Gambling Commission and HMRC guidance](https://marketinglaw.osborneclarke.com/marketing-techniques/new-official-guidance-on-skill-with-prizes-games/).
- UK fairs may only offer prize games where every player has an equal chance ([Gambling Commission](https://www.gamblingcommission.gov.uk/guidance/guidance-to-licensing-authorities/part-30-introduction)). In other words, a random-prize booth is gambling even at a real fair.
- What this means for us:
  - no random wind;
  - where physics scatter could decide a prize, pay for reaching a threshold rather than for ranking.

**Cheer, never bet**
- In law, a duck race sold by ticket is a raffle. Wisconsin needed a 2014 statute to allow them ([MPR News](https://www.mprnews.org/story/2014/02/13/wisconsin-ready-to-legalize-rubber-duck-races)).
- Picking a pig to win a reward is a prediction game.
- Pay each player for their own cheering instead.

**Daily caps**
- Roblox has no rule on caps (memo 100 §4).
- Repeatable minigames attract macros: the open-source Natro macro plays all five Memory Match boards.
- An uncapped game also out-earns the patch.
- Pay a reward once for the first clear of the day, pay each threshold once, and after that track personal bests only.

**Co-op without chat**
- Chat has needed an age check worldwide since January 2026 ([Roblox](https://about.roblox.com/newsroom/2026/01/roblox-age-checks-required-to-chat)).
- Kids accounts start with communication off, and self-declared Select accounts start with chat off ([Kids and Select](https://create.roblox.com/docs/en-us/production/publishing/kids-and-select)).
- Users who haven't age-checked have no communication at all ([newsroom](https://about.roblox.com/newsroom/2026/04/introducing-roblox-kids-and-select-accounts)).
- Use shared goals, cheering sections, side-by-side lanes and preset cheer buttons.

**Catalog traps**
- The Kids and Select catalogs leave out social hangouts and free-form drawing by default (newsroom).
- Assembling 3D pieces is not free-form creation (content maturity).
  - A scarecrow dressed from preset pieces is fine; a carving drawn by hand is not.
- Never describe the fair as a hangout.

## 4. Mobile controls

**Facts**
- Mobile was about 80% of Roblox daily users in 2024 ([PocketGamer.biz](https://www.pocketgamer.biz/80-of-roblox-users-are-on-mobile-contributing-46-of-robux-revenue)).
- Roblox's own guidance ([Roblox](https://create.roblox.com/docs/ui/cross-platform-design)):
  - the default controls fill the bottom corners;
  - most players use two thumbs;
  - place custom buttons relative to the jump button.
- Touch players tap ProximityPrompts directly ([Roblox](https://create.roblox.com/docs/ui/proximity-prompts)).
- Roblox's GuiService example shows the top bar taking 58 px ([GuiService](https://create.roblox.com/docs/en-us/reference/engine/classes/GuiService)).
- One DevForum measurement found a 70×70 px jump button on small screens ([DevForum](https://devforum.roblox.com/t/figuring-out-where-the-jump-button-placement/3915124)).
- Apple asks apps not to take over the system's screen-edge gestures and to leave space around the home indicator ([Apple HIG](https://developer.apple.com/design/human-interface-guidelines/touchscreen-gestures)).

**What works**
- A study of 77 popular one-touch games found five gestures: tap, hold, drag, swipe and slide ([arXiv](https://arxiv.org/pdf/2106.14505)).
  - Hold is used for the precise actions.
  - Releasing at the wrong moment is where players fail.
- Good patterns:
  - one tap on a beat;
  - hold-and-release meters with wide sweet spots;
  - drag back and release to aim;
  - steering with the default stick;
  - a vertical thumb slider.

**What frustrates**
- Virtual sticks give no tactile feedback, thumbs slide off them and cover the screen, and two sticks at once are worst ([Carleton study](https://www.csit.carleton.ca/~rteather/pdfs/ec2017.pdf)).
- Also avoid (inference):
  - rapid tapping, which tires players and invites autoclickers;
  - moving and aiming at the same time;
  - pinch gestures;
  - swipes that start at a screen edge;
  - small moving targets;
  - controlling the camera during a timing task.

**At 667×375 (inference)**
- Once the top bar and the corner controls are taken out, about 440×220 px is comfortable to use.
- During a round:
  - lock the camera to the booth;
  - hide the jump button and put the game's one action button in its place;
  - show the meter at the top centre;
  - keep text at 14 px or larger.

## 5. Making props purposeful, cheaply
From cheapest to most costly:
1. **Tap reactions with no reward** (ProximityPrompt, about 0 parts):
   - cows turn to look, ducks scatter and regroup, the scarecrow tips its hat;
   - the windmill's sails speed up, and a picnic blanket seats two.
2. **Life that notices you** (inference): birds lift as you pass, reusing CountrysideLife.
3. **Daily finds for each player:** one template part, hiding spots seeded per UTC day, and a distance check on the server.
4. **One NPC request a day that takes what the loop produces.**
   - For example, the host asks for a Frosted Sugar Pie over 200 lbs.
   - Each player gets their own request; never a server meter.
5. **Rare surprises in the world**, like Animal Crossing's drifting gift balloons ([Nintendo Life](https://nintendolife.com/guides/animal-crossing-new-horizons-balloons-spawn-rate-hunting-colour-guide)), but with a fixed reward.
6. **A ride to far props:** the hay trailer turns the 375-stud walk to the windmill into an event.

## What this means for Drop 5

**One frame for all the games: the Fair Card**, modelled on corn-maze punch cards.
- **Daily card.** Each game's first clear of the UTC day punches your card. Four punches pay a known daily prize: coins or a seed.
- **Ribbons.** Each game has three personal-best ribbons, paid once, that hang on your gate's RibbonRail.
- **Weekly feature.** One game is featured each week, matching the weekly race.
- **Fairness.** There are no streaks, and no game adds Prize lbs, so neither buying nor grinding affects the Prize race.
- **Schema.** v4 adds the card, personal bests and ribbon flags.
- **Parts.** The costs below are measured against today's 824-835 parts, the 880 cap and the 75-part slice each district gets.

Ranked by fit:

**1. Guess the Weight**
- **Play:**
  - Each day, one grower's show pumpkin hides its weight tag.
  - You walk round it (your avatar is as tall as a 125-lb pumpkin) and set your guess on a three-step dial.
  - You see your result privately at the next weigh-off.
- **Where:** the growers' row by the stage.
- **Feeds the loop:**
  - trains the eye behind "sell now or keep growing";
  - keeps players around for the ceremony;
  - a new pumpkin every day.
- **Kid safety:**
  - the weight is fixed before guessing opens, and each player gets one guess a day;
  - within 10% earns a punch, within 2% a ribbon, and every player who reaches a threshold gets its reward;
  - keep the pumpkin under 1,728 lbs, where its size still shows its weight.
- **Cost:** small (5 parts or fewer, plus the dial). No copy found.

**2. Lost Ducklings**
- **Play:**
  - Five ducklings wander off each day to seeded spots.
  - Each one you find follows you, and you lead the parade home.
- **Where:**
  - home is the Farmstead pond, with hiding spots across every district and the windmill hill;
  - option: tether the balloon by the pond as a spotting ride (adds a medium cost).
- **Feeds the loop:**
  - walks players past every patch between tends;
  - a season count earns a pond keepsake.
- **Kid safety:**
  - each player has their own ducklings, so there is nothing to steal;
  - two parades arriving together earn a small bonus, with no chat needed.
- **Cost:** small to medium (client-side ducklings, plus a server position check). The nearest analogue is Bee Swarm's daily stickers; this is not a copy.

**3. Pumpkin Regatta**
- **Play:**
  - Tap the left and right paddles in turn.
  - Your tempo sets the speed, and uneven paddling steers.
  - A 45-60 s race, with the NPC growers filling empty lanes.
- **Where:** a pond carved into GlasshouseGarden (Terrain water costs no parts).
- **Feeds the loop:**
  - your boat wears your best pumpkin's variety and look;
  - entry needs a 500-lb pumpkin you have grown, as at real regattas.
- **Kid safety:**
  - separate lanes, so no ramming;
  - boat weight never changes speed, so passes can't affect the board;
  - capsizing is slapstick.
- **Cost:** large. It is the drop's headline and ad shot. No Roblox copy found.

**4. Tractor Pull**
- **Play:**
  - Hold to throttle and keep the needle in a sweet zone that narrows as the load slides forward.
  - Reaching the end of the lane is a full pull, in three weight classes.
- **Where:** TractorField; its 52-stud lap becomes the lane.
- **Feeds the loop:**
  - your record pumpkin weight unlocks the Giant class's look;
  - scores are ranked within each class.
- **Kid safety:** pure skill.
- **Cost:** medium (about 8 parts, plus the meter).
- **Copy flag:** holding a needle inside a zone resembles Fisch's reel bar. The moving sled and the distance score must make it feel different.

**5. Sheaf Toss**
- **Play:**
  - Hold to swing the pitchfork and release in the marked band.
  - You get 3 tries per height as the bar rises.
  - With other players present it is an elimination; alone, you chase your personal best.
- **Where:** Market Lane, opened as the fair's midway beside the hay stacks.
- **Feeds the loop:** ribbons at three heights, plus a punch.
- **Kid safety:** no wind and no randomness; the release window stays wide.
- **Cost:** small (about 6 parts). No copy found.

**6. Pig Race**
- **Play:**
  - Five minutes after each weigh-off, four piglets run a 30 s race.
  - You join a cheering section and tap on the caller's beat.
  - Cheering on the beat makes your pig faster.
- **Where:** the Farmstead paddock by the barn, or Plot 7.
- **Feeds the loop:**
  - a shared moment inside the 10-minute rhythm;
  - the winning section gets a pig-nose keepsake, a real fair prize.
- **Kid safety:**
  - nobody picks a winner;
  - everyone is paid for their own accuracy;
  - NPC sections fill the empty places.
- **Cost:** medium. It uses one button, not Funky Friday's arrow lanes.

**7. Kite Hill**
- **Play:**
  - Drag your thumb up and down and the kite follows.
  - Keep it inside the lift band.
  - The windmill's sails speed up 2 s before each gust.
  - Your height after 45 s is the score.
- **Where:** the windmill hill, or the south stubble field with the mill in view.
- **Feeds the loop:**
  - kites in the four looks (Frosted, Golden, Moonlit, Jack-o'-Lantern) as keepsakes;
  - gives the windmill a job.
- **Kid safety:** gusts are announced in advance, so reaction decides the score, not chance.
- **Cost:** small to medium (the kite exists only on the client). It is position control, not Fisch's bar.

**8. Pumpkin Bowling**
- **Play:** drag back to aim and release; 3 rolls at 10 gourd pins.
- **Where:** a lane in Market Lane, with balls from the pumpkin piles by the arch.
- **Feeds the loop:** you roll a variety you have grown (its look only).
- **Kid safety:** ribbons at 6, 9 and 10 pins, so random pin scatter never decides a ranked prize.
- **Cost:** medium (about 14 parts, plus a pin reset). Generic bowling, not a copy.

**9. Scarecrow Row**
- **Play:**
  - Dress the scarecrow at your gate in keepsakes won at the games.
  - Each week the host awards a theme rosette against a published checklist.
- **Where:** beside each patch gate.
- **Feeds the loop:** where every game's keepsakes are used and shown off.
- **Kid safety:** preset 3D pieces only, no player votes, cute rather than scary.
- **Cost:** medium.
- **Copy flag:** stay clear of Grow a Garden's Shady Scarecrow, which takes a seed and gives a random reward.

**Held back**
- Punkin chunkin: it needs a long, empty range outside the weigh-in cone.
- A corn maze: its walls use many parts, and the camera struggles in narrow paths.
- A lantern walk: better as a re-skin of the ducklings around 11 Nov.

**Two directions for the design board**
- **A, "The Midway":** compact and cheap, with guess the weight, sheaf toss, bowling and the pig race.
- **B, "Country Games":** spread across the map, with the regatta, the tractor pull, the kites and the ducklings.

## Open questions
1. Turning Plot 7/8 into game space closes the option of 8-player servers. That is Aiden's call.
2. Should GlasshouseGarden become a pond or a glasshouse?
3. Would moderation read a free weight guess as a prediction game? I found no guidance. I judge it estimation, because the weight is fixed before anyone guesses.
4. There is no public data on minigame retention. We should measure punches per player per day and how many players return on days 2-7.
5. The numbers from guide sites are unconfirmed.