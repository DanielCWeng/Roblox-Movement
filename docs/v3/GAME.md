# The game around the fight

From joining to leaving. Rules: `server/Modes` and `client/Modes`; screens: `client/Screens`; numbers: `Config/Game.luau`, `Config/Goods.luau`, `Config/Settings.luau`.
How screens look: [ART.md](ART.md), section 7.

## 1. In one paragraph

You land on a table full of people who are fighting, as a character that is easy, next to a dummy. No menu stands in front of it. Beat somebody, get a streak, get a paper crown, get hunted. If you like somebody,
shake hands and settle it on a board of your own. All characters are free, from the first second. What you earn is for show: titles, emotes, colours. Nothing makes you stronger, nothing is random.

**The three loops:** 20 to 40 s: one fight. 10 min: a streak, three tasks, a duel. Weeks: ranks, titles for each character, duel rating, secrets.

## 2. States

`ClientState.State.Phase` says which; each has a screen.

| Phase | What you see | What you can do | How it ends |
|---|---|---|---|
| Loading | The logo (a chess clock ticking), a line of advice, a bar that is honest | Wait. Never longer than 8 s, then in with what is there | Body and profile are ready |
| Title | *First visit only:* 2.5 s flight over the Table to your body, the logo, "Press anything" | Skip at once | Any button |
| Introduction | *First visit only:* "Who do you want to play first?" Everybody in person | Choose, begin; or play without a lesson | The choice |
| Choosing | Character select over a live picture of the stage; the world goes on | Look at characters, play | Fight or Back |
| Playing | HUD | Everything | |
| KnockedOut | K.O. card over a slow camera around where you fell | Again, change character, watch | 3 s, or "Again" from 1.2 s |
| Watching | Somebody else's back, their name and vitals | Next, previous, back in | Back in |

Duel, training and tutorial are not phases; they're fields next to it (`Duel`, `Training`, `Tutorial`) and add their own strips to the HUD.

## 3. Joining and choosing

1. The server accepts, loads the profile (at most 20 s; you play meanwhile) and puts you on the map **right away** with your last character. First time: Rookie Coach at the edge of the Board, tower ahead, the lone king 28 studs in front of you.
2. First time: the flight and the logo, then **one calm question: "Who do you want to play first?"** (`Screens/Introduction`, figures: `Shared/Cabinet`). All twelve stand on two shelves and move, each with name, the one line on how they play (`Plays`) and a plain word: easy, medium, hard (Difficulty 1 to 2, 3, 4 to 5; `Core/FirstChoice`). The first press chooses: the figure comes forward into the light. The second press on the same card, now "Begin", starts that character's lesson (section 8). "Play without a lesson" is a small button in the corner. Nothing waits there longer than the curtain of half a second, and behind it nobody can hit the body that is already standing in town.
   *Good to start with* (`Config.Game.Introduction.GoodToStart`): Rookie Coach, Bored King, Cow and Company. They are easy by their data, each has one idea one sees at once, and on the bench (`tests/stress/mashing`, against the first partner) hands that only hammer, and hands that know one combo, both won every fight with them. The Pigeon is easy too, but took twice as much damage.
   Whoever leaves before the choice is asked again the next time. Whoever has fought already never is.
3. Returning: a line "Welcome back, Knight" with today's tasks for 6 s.
4. Safe for 4 s after each spawn, a thin paper frame around the body; ends at your first attack.

**Character select** (from the menu, the K.O. card, a bust in the Rotunda, or before a duel). Not during a fight: 5 s without a hit; in between the button counts down.
- All of them stand side by side on a shelf in the light of the lamp, drawn as their figures. The chosen one steps forward, does its pose, says one line as subtitle.
- Right: name, one short line on how it plays (`Plays`), difficulty in one to five pawns, the four skills + special + passive with sign, name and what it is for in a few words (`Does`); the hint and the labels of the one that is pointed at. Pointing at a skill plays it on the figure (`MovePlayer.preview`). Tab "Awakened" shows the second kit.
- Below: your K.O.s and titles with them, their other costumes if owned.
- **Fight** changes at once: in town you reappear at the nearest free spot; in a duel it counts for the next round.
- Order: `Order` in each character's data file, from Rookie Coach on, who is the easiest to begin with. Nothing is locked, no "coming soon".

## 4. In town

- **Up to 20 players**, everybody against everybody. Friends can hurt each other. Safe only: right after spawning, in menus that cover the picture (max. 30 s, not within 5 s after a hit), in scenes.
- **K.O.:** goes to whoever did the most damage in the last 15 s; 20 damage or more is an assist. Leaving or resetting within 10 s of a hit is a K.O. for them.
- **What the winner gets:** the word "K.O." slammed onto the picture with the name below ("Even" if they had taken you last), a push of the camera, three rising notes (`Screens/KnockoutStamp`, `Config.Feel.KnockoutMoment`), the `#` badge, +1, Pawns and XP small at the edge, 25 health. No forced pause. A finisher scene only if the K.O. move is one.
- **What the loser gets:** 3 s. The K.O. card: by whom, how much health they had left (35 or less: "That was close!"), how much damage each move did (three lines), one useful sentence (section 5). *Get revenge* (big; *Fight again* if nobody did it), *Change character*, *Watch*. Back in town the strip at the top and a sign on the edge of the screen lead to whoever it was, for 90 s (`Screens/Shared/Avenge`). After 3 s it's *Fight again* by itself; the setting isn't needed because the other two stop the clock.
- **Spawn:** of twelve points the one nearest to the next fighter that is still 70 studs away from everybody; on a full server the farthest.
- **Streaks:** 3, 5, 10, 15, 25 are announced to all, once each. From **5** the Paper Crown: a crown over your head, a gold square under your feet, a sign on the edge of everyone's screen. Whoever ends it gets 5 Pawns per K.O. in it, up to 100. The crown gives **no** strength.
- **Third parties** are answered by the Simul burst and the fifty-point rule (CHARACTERS.md, section 3), not by forbidding.
- **Running away:** the chase dash. Healing starts after 6 s without a fight, 5 health a second: from 30 to 100 in 20 s.
- **Alone on the server?** After 3 s with fewer than 3 players two sparring partners come out (names "Clockwork Bishop" and "Clockwork Rook") and look for you: they see 90 studs far, one of them at a time has a go at you, and after one of you has gone down the other waits 4 s. Hit the second and it joins in. They leave when the fourth player arrives.
  How strong they are depends on you alone (`server/Modes/Ladder`, `Config.Practice.Sparring.Ladder`): everybody starts at First, a K.O. on one makes them a step stronger for you, a K.O. by one a step weaker. K.O.s on them count for tasks and pay 3 Pawns and 25 XP, less after five in ten minutes like everybody else; not for ranks, streaks or rating. They only go for people they may hurt: nobody in a lesson or still choosing. One that somebody is hitting stays until they have left it alone for 4 s.

## 5. After a K.O.: one useful sentence

Picked by the server from what happened, first match wins: guard broken → "Your block broke because it was hit too often. Dash to the side before that happens." · hit from behind while blocking → "You were hit from behind. A block only protects your front, so turn around." · hit by CAN'T BLOCK → "You can't block {Move}. Dash away from it instead." · escape not used with ≥ 6 s → "You still had {n} s on your clock. Dash while you are knocked down to get up at once." · awakening ready and unused → "Your awakening bar was full. Press G to awaken next time." · big move whiffed right before → "Your {Move} missed, and your opponent used that moment to hit you." · two attackers → "Two opponents hit you at once. In that case you can dash even while you are stunned." · otherwise nothing. Never the same twice in a row; none after 50 K.O.s against you with this character.
The words are in `Config.Game.KnockoutCard.Tips`; `{Awaken}` and the like become the key of the reader's own device on the client. The card counts every loss of health (`Events.Hurt`), so the Rook Express, the pendulum, a wall and Zugzwang have a line and a name too.
**Last words** stand on the card under the name of whoever took you: one of `Words.LastWords`, never the same twice in a row, or three times in ten the character's own `Lines.Knockout`.
Roblox's own *Reset* button gives up: a K.O. for whoever did the most damage in the last 15 s, otherwise nobody's. In a duel it does nothing; there one shakes hands on it.

## 6. Duels

One against one, on a board of your own, in the same server.

**Asking.** Hold E for 0.4 s next to somebody (12 studs; at 25 the hint would be on the screen all the time; not in a fight, not where a card of the map wants the same key), or the player list → *Duel*. The other gets a card at the edge with your name, character, rating: **Accept** / **Not now**, 15 s. It never covers the middle and never takes the mouse. Ask again after 8 s. If the other one is asking you, asking is a yes. A setting decides who may ask. Whoever is in a fight sees the card only once the fight is over.
Gamepad: while the card is visible, D-pad left accepts instead of opening the menu; on touch the card is a button.

| Stage | Seconds | What happens |
|---|---|---|
| Asked | ≤ 15 | Asker sees "Waiting for {name}" and can take it back |
| Waiting | until a board is free | Both go on playing in town: "Board free in about {n}" |
| Countdown | 1.2 + 3 | A tile curtain closes, both stand 36 studs apart, they bow to each other (first round; for a handshake they stand too far apart), 3, 2, 1 on the big clock, **"Start the clocks."** Both can turn, not move |
| Fighting | ≤ 99 | Full health, cooldowns ready, clocks full. Eval 0 in the first round and carried over later |
| (time over) | ≤ 20 | **Sudden death:** both lose 5 % of their full health per second, blocking doesn't matter |
| BetweenRounds | 3 | Winner of the round poses, score on the board. Changing character is possible |
| Result | ≤ 12 | Whoever has lost stands on the board again and shows once what they think of it: their picture `Defeat`, or else their emote `Lose` (Fischer sits down under his blackboard, the coach hides his face, Polgár plays it through again). "1-0" / "0-1" / "½-½", change in rating, *Rematch*, *Back to town*. Both press rematch: at once again, at most 5 in a row |

- Best of 3. Both fall on the same tick: the round is a draw and is played again; after two of those the duel is ½-½.
- **Pictures:** while 3, 2, 1 runs, each fighter's entrance (2.25 s); after the last K.O. the winner's victory, and only then the result card. Characters without them, and players who have switched scenes off, see the bow and the win pose. A loser with a `Defeat` has the last word after that. The countdown gets as long as the entrance of the first side needs: 1 s or so more when Magnus arrives late.
- Cutscenes are always short (CUTSCENES.md). The K.O. of the last round is shown in full to both.
- A blow within the last 3 s, a scene or a menu: the start waits until both are free. After a K.O. the round ends when a finisher has played out, at most 12 s later.
- Leaving: loss, nobody waits. Disconnect in the countdown: no result. If the server closes: no result.
- **Watching:** from the player list or the big board in the Playing Hall: the camera circles around either one; the stick turns it.
- **Rating** starts at 1000, floor 100, K 32 (16 after 30 games), normal Elo formula, at most 3 rated duels against the same player per day. In the interface it's called "Duel rating". Not rated: private servers with changed rules, sparring partners.
- After it: back to where you were, 4 s safe. Nobody loses a second time in town: the defeat was shown beside the result.
- A duel with a sparring partner: `DuelPartner` in a Bay, three strengths, same rules, no rating. It plays whom the Bay's partner is set to.
- **Music:** `client/Modes/DuelMusicSystem`: the duel's own, double time in the last 15 s of a round and in sudden death, a fanfare for whoever won.

## 7. Training

The place is described in MAP.md. Rules here:
- Board at each bay, hold E: *Dummy does:* Stand, Block, Block after first hit, Hit back, Dash, Throw, Jump. *Partner:* Easy, Normal, Hard, any character. *For me:* no cooldowns, full meter, endless awakening. *Show:* frame bar (client `Events.CastSeen`, `CastOver`, `HitSeen`), hit boxes (`MovePlayer.showHitboxes`), damage and stun numbers. All only valid inside the bay and only for you.
- Frame bar: the last two moves as coloured strips (wind-up, active, recovery), with "you're free {n} frames earlier/later".
- **Combo lessons:** the verified routes of each character (`shared/Combos.luau`; also on the move page). Each shows the buttons, lights them up when it's time, and says at which step it broke. No reward except a tick.
- Dummies heal when left alone for 5 s. K.O.s here count for nothing.
- **Whose Bay:** whoever has been in it longest sets the dummy and the partner; the others are told so. 15 s after the last one has left it goes back to what its sign says.
- **Whom you can hurt there:** the dummy and the partner. Another player only when both have asked to practise together. Running in from a fight protects nobody: it counts once others have left you alone for 5 s.
- The three options belong to the player, not to the Bay, and end at its edge.

## 8. Learning to fight

**The first combo.** Each character has one combo that somebody new learns first: three punches, a skill that holds, three punches, a skill that ends it. `Core/FirstCombo` finds it in the character's numbers: the skill in the middle must leave time for the next punch, the last one knocks down hardest, and neither may need a second press, a target, a guess or patience. Without a skill that holds it is the short one: three punches and the skill that ends it. Change a kit and the combo follows; a field `FirstCombo = { "P1", ... }` in the character's data says it by hand. It stands first on the page of moves too.

**Coach** (`Screens/Coach`, `Shared/ComboCoach`, `Core/ComboCue`; numbers: `Config.Game.Coach`). Over the health bar lie the pieces of that combo with their keys. What has landed is green with a tick, and **at the moment the next press would land, its picture and the button itself turn red**: the tile on the skill bar, on a phone the round button, with a frame and an arrow. It lights 12 frames early, since a press is held that long, and never when the blow would come too late or reach nobody.
It is there with each character until the combo has landed three times or ten fights are over, not in duels, not while awakened. The server counts (`Modes/Combos`, profile field `Combos`). "Show me my first combo" in the settings switches it off.

**The lesson of a character.** Somebody who has read nothing should know after a minute what is fun about this one and how to do it. So every character has a lesson of its own, learnt by doing, in 45 to 60 seconds: straight after the first choice, and later as often as one likes ("Learn <name>" on the character's page, in the practice bays, and the Lesson tile of the menu).

| Step | The prompt says | Done when |
|---|---|---|
| Walk | "Use W A S D to walk to the king" | 6 studs from him, or after 30 s |
| Punch | "Left click to punch the king" | 3 punches land |
| The four skills and R, one by one | "Press 1 to use Knight Fork", and under it the character's own sentence: what the move does, or when to use it | It did what it is for: it hit, the counter was hit and answered, somebody pressed again at the right moment |
| Combo | "Press these buttons in order to land a combo", with the buttons in a row | The whole first combo (Coach, above) |
| Guard | "Hold F to block the king's attack" | One blow blocked. This step teaches one thing: whoever dashes away is neither praised nor told off, the sentence stays and the king strikes again |
| Awaken | "Press G to awaken" | Awake; the bar is a gift |
| Awakened | "Press 2 to use ...": one skill of the second kit, what they'll want again | It was done |

Then "You've finished the tutorial!", and out into the town beside the first partner; after a repeat, back to where one was.

- **It follows the data** (`Core/LessonPlan`): slots, R, first combo, reach and counter decide the steps, where the king stands and what he does. What the numbers can't say stands under `Lesson` in the character's file (HOW_TO_BUILD_A_CHARACTER.md, section 3).
- **The king behaves** (`Modes/LessonKing`): he stands near for a grab and far for a pull, blocks against what breaks a block, strikes at a counter, runs into what lies on the floor, and hops back to his place.
- **One prompt** (`Screens/Lesson`, texts `Shared/LessonText` and `Words.Lesson`): below the fighters, where one looks anyway, a large red picture of the button (`Kit/BigKey`) and one sentence with what to press. Under it at most one smaller line. Draft 10 had a strip at the upper edge with what the move was good for and a small yellow key; the first person who played it didn't know that he was to press something.
- **The same button on the bar** is red, larger, and has a frame and an arrow (`Shared/Beacon`); the others are dark, and time, purse, tasks and toasts wait. Exactly one thing asks to be pressed (`ComboCoach.Lit`). The camera sits 2.5 studs lower meanwhile, so that the prompt stands under the feet of the fighters and not over them.
- **When** (`Core/LessonCue`): while there is nothing to press the key is pale. "Press 3 again now!" takes the whole prompt 0.22 s before its time, or nobody could be quick enough. What is held fills a frame around the key, then "Let go of 2 now!".
- **It answers.** What worked turns the prompt green ("Nice!"). What didn't gets its reason (`Modes/LessonTry`) in the second line: "You were too far away. Walk closer and press 1 again." After two such tries, or 14 s, a clockwork double shows it once (`Modes/LessonDouble`): "Watch how it's done, then try it yourself." It plays by the same plan, light and judgement as the learner, so what it can do can be done. After that the move alone will do, without the second press at the right moment; and after 14 s more it goes on.
- **How it talks:** like the tutorials people know. "You", the name of the button, the name of the move, whole sentences. No riddles, no jokes, nobody called "them" before it is clear who that is. `tests/specs/lesson.spec.luau` checks every sentence of every character on every device.
- **Skip this step** (N, D-pad right), **End the tutorial** (Y, D-pad left). Both always work, also in the middle of the awakening.
- **Nobody disturbs it, and it is in nobody's way:** every learner has a board of their own, in the colours of the character, far behind the duel boards (`World/LessonBoards`), in an arena of its own. Any number learn at once. A fight with a player has to be over before one starts, a fight with clockwork doesn't. Whoever falls off, or is knocked out, stands there again at the same step; that isn't a K.O. Whoever leaves the game takes board, king and double with them.
- No cooldowns while it lasts. Nothing in it counts for titles, ranks or first steps. The domain stays shut: it would take both of them away.
- **150 Pawns and a badge, once**, for the first lesson in which somebody has done at least half of the steps themselves. Skipping through it pays nothing.
- **Another character:** the first time somebody plays one, a single line offers the lesson for 12 s, once per character, and never after a K.O. with them. The first blow sends it away.

**The first partner** (difficulty First, `Core/SparringBrain`). After its string it is out of breath: it stands bent over where it is for 1.6 s from the moment you are on your feet, and "Your turn" hangs over it. Somebody who throws one string after the other without a skill that lands gets blocked more and more often (8 %, up to 68 % from the eighth punch on), and the answer is a short string of two punches. A skill that lands makes it forget that. Easy does the same, less of it.

**What isn't on the screen yet** (`Screens/Shared/Newcomer`). Until the first K.O. of one's life these stay away: the chess clock, the dash tile, the Eval bar, the special and the passive, the lock button on touch, the tiles Players and Emotes, good news, the purse. Each comes the moment it first matters: the clock when one lies on the floor, the bar when it is a third full, the special once a combo has landed.

## 9. What stays

- **First steps** (`Config.Game.FirstSteps`, `server/Modes/FirstStepsSystem`): land one combo on somebody who fights back 50 Pawns, knock somebody out 50 Pawns, awaken 50, open your inside or play your ultimate 100, win as somebody else 50, beat a partner on the last step of the ladder 150. Each once, in any order; not in the lesson, a bay or a private server with changed rules. The strip at the top (`Screens/NextStep`) shows the first one that is open and points to the nearest partner. Today's tasks stay out of sight until four are done.
- **Rank** from K.O.s: Pawn 0, Knight 50, Bishop 200, Rook 500, Queen 1000, King 2500, Grandmaster 10 000. Shown as a piece next to the name.
- **Level** from XP; each one 100 Pawns. Level n → n + 1 costs 200 + 40 n: level 10 after about an evening. XP per K.O. 50, assist 20, duel 120 / 40, task 150. The same victim counts fully 5 times in 10 minutes, then a tenth.
- **Three tasks a day**, the same for all, new at 00:00 UTC. 50 Pawns and 150 XP each, counted by the server, paid at once. K.O.s on the partners in town count, those in the Bays don't. No streak for coming back daily, no punishment for being away.
- **Titles:** four per character in their data files, plus the ranks and the four of `Config.Game.Titles`. One is worn over the name, in its colour.
  A character's plug-in reports with `Events.Deed`; those with `Duel = true` are counted by `server/Modes/Titles`.
- **Boards in the Playing Hall and in the menu:** K.O.s, longest streak, duel rating, top 50 of all time, refreshed every 90 s; plus "this server".
- **Roblox badges:** `Config.Game.Badges`, eight. They work without ids as cards of our own; when the owner enters an id, the Roblox badge is given too.

**Pawns:** K.O. 5, assist 2, duel 15 / 5, task 50, level 100, secret 200, tutorial 150, first visit of the day 100. That's about 600 on a good evening: two emotes, or one thing with weight.

## 10. The Pawn Shop, emotes

- Five shelves: emotes, title colours, K.O. effects, trails, costume colours. Everything can be tried on the figure first. A price, a button, no countdown, no "only today", no random boxes.
- **Earned costumes:** a good with `Earned` isn't sold; it belongs to whoever has that title (`Modes/Goods`). The shop and the character select show the task instead of a price. First one: Evil Coach. With `Outfit` the character also says other things in it (`client/Model/Outfits`).
- **The Queen Blunder** (shared emote): puts the queen where a pawn can take her, is proud, sees it, and turns slowly to the camera. Everybody sees them turn to themselves: each client picks the turn that faces its own camera.
- Robux: products (three sizes of Pawns) and passes are prepared. **Without an id they aren't shown at all.** `server/Modes/Purchases` handles `ProcessReceipt` exactly once per receipt, stored in the profile; Roblox is told "done" only after the profile has really been saved, otherwise it asks again.
- **Emotes:** hold B (gamepad D-pad right, touch the button): wheel with 8 fields; let go on a field to play. Fields left empty show the own emotes of the character being played (`OwnEmotes.fill`). Moving, attacking, jumping or being hit ends it. Shared emotes are free or in the shop. Of a character's own four or five the last two come at 10 and at 25 K.O.s with them, the others are free (`CharacterLocks`, `Core/OwnEmotes`).
  Two-person emotes (Handshake, Curtain Call, King Shuffle, A Present, Autograph) show the other a small "E": a tap joins. Who stands how far apart: `Config.Game.Emotes.Joinable`. A character's own emote comes before the shared one of the same id.
- K.O. effects take the wooden piece the loser has become and do something else with it than let it topple (`Cosmetics/Endings`, entered into `Knockouts.Endings`). `Cosmetics.preview(body, kind, id)` shows them in the shop.
- K.O. effects and trails are drawn by `client/Modes/Cosmetics` from the profile's `Worn`, which the server puts on the model as attributes. They're never larger than 8 studs and never last longer than 1.5 s, and stay off in duels for the opponent if they chose Effects Low.
- **Win pose:** after a streak announcement or a won round the character's `Win`.

## 11. Screens

Each is one module in `client/Screens/`; the frame of the interface (`Screens/Kit`) gives panels, tiles, lists, sliders, focus for gamepad, sizes. All work with mouse, gamepad and touch. Backspace, gamepad B or the key that opened a screen always goes one step back. **Esc and the gamepad's Start and View buttons belong to Roblox's own menu; nothing of ours may depend on them.**
When it starts, `ScreensSystem` switches off Roblox's player list, health bar, backpack and emote wheel (`StarterGui:SetCoreGuiEnabled`); the chat stays, moved so that it covers nothing of ours, and Roblox's menu button top left stays free.

| Screen | Opens with | Contains |
|---|---|---|
| Loading | by itself | Logo, bar, advice |
| Title | first visit | Logo, "Press anything". Whoever presses goes on at once; the server hears of it meanwhile |
| Introduction | after the title, first visit | Section 3. Two rows of six, on an upright phone four rows of three |
| Curtain | start and end of a duel or a lesson, before the first choice | The picture closes square by square and opens again |
| Hud | Playing | ART.md, section 7 |
| Touch | device Touch | Buttons, and the editor for moving them |
| Reticle | lock, gamepad | Reticle, sign over the lock-on target |
| WorldTags | always | Name plates, health, badges, damage numbers, edge arrow to the crown |
| Nearby | somebody one could ask or join | The key E over them: tap joins the emote, hold asks for a duel. On touch two tiles. With a gamepad one asks in the list of players |
| Subtitles | always | Lines, scene titles, letterbox bars |
| NextStep | Playing, until the first steps are done | One line: get even, or the next of the first steps; a sign on the edge of the screen shows the way |
| KnockoutStamp | you knock somebody out in town | "K.O." or "Even", for 1.5 s; other big words wait |
| Announce | events | Streaks, district names (first time only), Express warning, ends of domains |
| Toasts | events, not over the title | Pawns, XP, level, title, badge, secret. At most two at once, right edge |
| KnockoutCard | KnockedOut | Section 4 |
| Characters | menu, card, bust | Section 3 |
| Menu | M / D-pad left | Tiles: Keep fighting, Players, Characters, Moves, Tasks, Titles, Shop, Boards, Settings, Lesson, Private server (owner only) |
| Moves | menu, Bays | Every move of everybody with its numbers, straight from the character files; combos as rows of signs; labels explained; statuses |
| ComboTry | "Try it" beside a combo, in a bay | The combo as a strip: what comes next has a brass frame, what landed is green, and it says at which step it broke |
| Players | Tab, menu | Everybody: rank, name, title, character, K.O.s, streak, rating. Row: Duel, Watch, Mute duel requests |
| DuelCard | request | Accept / Not now |
| DuelHud | duel | Two health bars at the top, score as squares, big clock, countdown |
| DuelResult | end | Section 6 |
| Watch | Watching | Name, vitals small, next/previous, Back in |
| Training | board in the bay, menu | Section 7. FrameBar: the last two moves as strips of wind-up, hits and recovery, and who is free first |
| Lesson | tutorial | The prompt: the button that is wanted now and one sentence; skip this step, end the tutorial |
| LessonOffer | the lesson of somebody new to you | The one-line offer |
| Coach | the first fights with a character | Section 8: its first combo, and what to press now |
| Combo | two hits and more | Hits and damage on the right; the big word for a combo that landed |
| Tasks, Titles, Boards | menu | Lists |
| Shop | menu | The shelf with your own figure. Everything can be tried on before buying; one brass button does whatever can be done with the thing now. Prices in Robux appear only for products that have an id |
| EmoteWheel | B | Nine squares with you as the king in the middle. Hold B, point, let go; or tap and choose in peace |
| Emotes | menu, wheel | Pick a square, then what goes on it; what isn't yours yet says what it takes |
| MoveButtons | settings, touch | The touch buttons as they lie, to be dragged; it counts at once |
| Settings | menu | Four pages from `Config/Settings`; every change works at once; "Back to normal" per page |
| PrivateServer | menu, owner | `Config.Game.PrivateServer.Options` |
| Problem | trouble | One sentence and what you can do: profile not loaded ("Nothing will be saved this time"), server closing, lost connection |

**Two kinds of modules.** Pages (`page`) are opened, lie on each other and go one step back; overlays (`build`, `Shows`) come and go by themselves with what is going on (`Shared/Now`). `ScreensSystem` explains both at its top; to add a screen, add a file.

**Nobody waits for the server.** Whoever has a body counts as playing even if the server hasn't said so, and nobody sees the loading screen for more than 8 s. A press that needs the server waits 3 s for the answer, then says "No answer from the server"; after several of those the card "The line went quiet" comes.

**Shapes of screens.** Designed for 1280×720 and 844×390; everything also works on a tablet (1024×768), in **portrait** (390×844) and on a TV (1920×1080, scale 1.5, nothing within 5 % of the edge). In portrait: HUD strip (health, Eval lying down above it, clock) in the middle third above the buttons, buttons as in landscape but M1 at the
bottom right and skills in a row of four above it, stick bottom left; menus take the full width and become one column, lists scroll, the main action sticks to the bottom; character select shows the figure on top and the text below. Cutscenes in portrait: no bars, the camera's FOV is widened so that the middle 4:3 of the shot fits the width.
Nothing may need a mouse: with a gamepad alone every screen can be opened, used and left.

**Rule for menus in a running fight:** the menu covers the right 60 % at most; you keep standing there and can be hit within 5 s of the last blow. Characters, Shop, Settings protect you after that, for 30 s at most.

## 12. Words

**We write the way the tutorials of other games speak:** whole, connected sentences that a twelve-year-old understands the first time. First what something does, then when to use it or how to get out of it. "Dash forward and hit your opponent seven times. You can keep punching afterwards." No rows of clipped fragments ("Hits twice. Press on the flash."), no riddles, and no story in place of an explanation. Jokes have their own places: emotes, the names of titles, what a character calls out, the chat in a domain, posters.

Who reads is "you", the other one is "your opponent", or "they"; "he", "she" and "it" are only the king, the cow and the queen one sends. The same thing has the same word everywhere:

| We say | not |
|---|---|
| K.O., "knocked out" | kill, killed, dead |
| your opponent | them, him, somebody, whoever |
| Press 3 again, hold R, let go of R (Kit/KeyCap puts in the button of the device) | press again, when the button is known |
| your awakening bar | Eval, the tall bar, meter, ultimate |
| Awaken | transform; any call from an anime |
| Domain | domain expansion; the inside |
| stunned; "so you can keep punching afterwards" | held, kept |
| can be blocked, can't be blocked, breaks blocks | goes through, no block helps |
| lying on the floor, knocked down | down |
| combo, "four punches in a row" | string, M1 string |
| your clock; "dash to get up" | evasive |
| practice partner | sparring partner, clockwork |
| Pawns | cash, coins |
| Tutorial | lesson |
| Fight again, Get revenge | respawn |
| Accept | shake hands (that is an emote) |

Buttons are verbs in sentence case. Numbers as digits. Exclamation marks are rare. Errors say what you can do. All text in English for now, collected in data files and `Screens/Words.luau` so that it can be translated.

## 13. Between client and server

**Fields of `ClientState.State`** (server → client, channel `Mode`: `{ Field = name, Value = value }`, or `{ Toast = kind, Data = {...} }`). `ClientState.Changed` fires with the field's name. Always the entire field, never parts of it.

| Field | Contents |
|---|---|
| Phase | Section 2 |
| Profile, ProfileSafe | What this player may see of `Config.Game.NewProfile`; false = nothing is saved |
| Players | One row per player; sent on change, at most once a second |
| Character | The one played now or next |
| Knockout | Last K.O. against me: By (user id, nil if it wasn't a player), Fighter (id), ByName, Left (their health), Move, Damage, ReadyAt, `Moves` (three lines), `Tip` |
| Rung | How strong the partners in town are for me: a step of `Config.Practice.Sparring.Ladder` |
| FreeAt | Server time from which one isn't in a fight any more: changing, watching, menus that protect |
| Duel, Requests | Section 6; Duel also has OpponentName, Board, Round, Rated, SuddenDeath, Partner. Requests: incoming, oldest first, with Character and Rating |
| Muted | User ids whose requests I don't want to hear, for this visit |
| Training | InBay, Mine (I set this Bay), Dummy, Difficulty, Character, Options, TogetherWith and Together (practising with another player) |
| Tutorial | Character, Step (names of `Core/LessonPlan`, "Over" for the last line), Index, Of, Progress, Goal, King (his fighter id), Why (the last try came to nothing: Far, Aside, Missed, Again, Early, Back, LetGo, Late, Order), Watch (it is being shown), Done, GaveUp; nil when not running |
| Tasks | Today's three |
| Boards | `Knockouts`, `Streak`, `Rating`: up to 50 lines each |
| Watching | Fighter id |
| Nearby | Made on the client: whom E would ask for a duel (user id), whose emote it would join (fighter id) |
| PrivateServer | Only there: Mine, Options, Counts (false: with these options nothing is earned) |
| Passes | Those that exist, bought or not |
| Closing | Server time at which this server stops |

Toast kinds: `Rewards` {Pawns, Xp, Reason}, `Level` {Level}, `Title` {Character?, Id, Name}, `Secret` {Id, Found, Of}, `Badge` {Id, Name}, `Streak` {Name, Count}, `Crown` {Name, On}, `Offer` {Character} (the lesson of a character who is new to you), `Error` {Text}. Reasons of `Rewards`: Knockout, Partner, FirstStep, Assist, Bounty, DuelWin, DuelLoss, Task, LevelUp, Secret, Tutorial, FirstDay, Bought. `Streak` and `Crown` also carry UserId.

**Requests with `ClientState.ask(name, value)`.** The server answers with changed fields or an `Error` toast. Unknown names and impossible wishes are ignored.

| Name | Value | Allowed when |
|---|---|---|
| Ready | | Once, when the client has drawn its first picture |
| Begin | | Title: any button. Goes on by itself after 12 s, to the first choice |
| Reset | | Roblox's reset button. Not in a duel or a scene |
| Shield | true / false | A menu that covers the picture was opened or closed (section 11) |
| OpenChoosing / CloseChoosing | | Not in a fight |
| Play | character id | Choosing, KnockedOut, between rounds |
| Again | | KnockedOut, after 1.2 s |
| Watch | user id, 0 = stop | KnockedOut, Watching, or 5 s without a fight |
| WatchNext | 1 or -1 | Watching |
| Duel | user id | Both in town, setting of the other allows it |
| DuelAnswer | true / false (oldest request) | A request is open |
| DuelCancel | | I asked |
| DuelRematch | true / false | Result |
| DuelPartner | "Easy", "Normal", "Hard" | In a bay |
| Mute | user id | Switches their duel requests off, and on again |
| Dummy | mode of `Practice.Dummy.Modes` | In a bay |
| Sparring | "Easy", "Normal", "Hard", "Stop" | In a bay or at a board there |
| SparringCharacter | character id | same |
| TrainingOption | "NoCooldowns", "FullMeter", "EndlessAwakening" (switches) | In a bay |
| PracticeTogether | | In a bay with another player |
| Learn | character id: begins their lesson, as them | First choice, K.O., or in town and out of a fight with players |
| JustPlay | character id | The first choice only |
| Lesson | "Next" (this step), "Stop" (all of it) | In a lesson |
| Emote | id | Alive, owned, not in a fight move |
| JoinEmote | fighter id | Within 8 studs |
| WheelSet | "slot:id", e.g. "3:Think" | Owned |
| Buy | id from `Config.Goods` | Enough Pawns, not owned |
| Wear | "kind:id", empty id takes off; costume colours "CostumeColors/Gotham:ColorsGotham" | Owned |
| TitleSet | title id or "" | Earned |
| Setting | "id=value" with the value as JSON, at most 64 characters | Id exists, value within its range |
| ButtonPlace | "Button:x:y" in thousandths of the safe area | Known button |
| PrivateOption | "id=value" | Owner of the private server |

## 14. Saved data

- **What a message may be:** `Net` checks shape and rate of every message, `Asks` the kind of value, and whoever answers whether it is possible right now. A wish that makes no sense is dropped without an answer; one a person could have had gets a sentence.
- `ProfileStore` with session lock, store "Players", key = user id, version 1. New fields come from `NewProfile` by `Reconcile`; old ones are never renamed. Changes in shape are done by numbered steps in `server/Modes/Profiles`.
- Only `server/Modes` writes. Everything a player gets goes through `Profiles.give(player, reward)`, which also writes the toast.
- Could not be loaded within 20 s: an empty profile that never saves, and `ProfileSafe = false`. In Studio without API access: a mock store, no warning, no waiting.
- Personal data: user id only. On a deletion request the entry under this key is removed (`Profiles.erase`, run from the server console).
- Boards: three `OrderedDataStore`s, written when somebody leaves and every 5 minutes.

## 15. Servers

- 20 players, preferred 16. Private servers free of charge, options for the owner; with changed options nothing is earned.
- Kicked are only clients with 1500 refused messages in 10 s.
- Before a shutdown: a card for 10 s, everything saved, duels end without result.
- Nobody writes free text anywhere. Names of players appear as Roblox gives them (display name), hidden by the streamer setting ("Player 3").
- Nobody is kicked for lag.
- No links out, no codes from outside, no chat commands.

## 16. How it's checked

1. **Machine:** profile (load, lock, reconcile, erase), duel run-through with two fake players including leaving at every stage, each Ask with wrong values and at the wrong time, tasks and titles counted once, rating formula, payout limits. Pure parts in Lune. `tests/live/modes_*.live.luau`: `town`, `duel`, `around` (choosing, watching, practice, shop), `safe` (saving, purchases, outages, lying clients), `client` (three real clients, 200 ms away), `crowd` (2, 6, 12 and 20 people who do everything at once, leave and come back; after every second nobody may be stuck, doubled or left over). The lesson: `lesson` (a real client at 100 ms, every character, whose fingers follow nothing but the prompt), `lesson_double` (the double can do every step of everybody), `lesson_around` (skipping at every step, several at once, falling, leaving, the reward, the offer).
2. **Viewer:** every screen at 1280×720, 844×390, 390×844, 1024×768 and 1920×1080 with the longest names and in the setting for colour blindness; no overlap, nothing under 48 px on touch, everything reachable by gamepad focus.
3. **By a person in Studio:** the first five minutes as a stranger; a duel with a friend; buying with test products as soon as ids exist.
