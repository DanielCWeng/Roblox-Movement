# Characters: the rules all of them share

One page per character, with its look, its moves shot by shot and its numbers:
[Gotham](characters/gotham.md) · [Witty](characters/witty.md) · [Magnus](characters/magnus.md) · [Hikaru](characters/hikaru.md) · [Fischer](characters/fischer.md) · [Niemann](characters/niemann.md) · [Polgar](characters/polgar.md) · [Tal](characters/tal.md) · [Gukesh](characters/gukesh.md) · [Botez](characters/botez.md) · [Pigeon](characters/pigeon.md) · [Anna](characters/anna.md)

The numbers live in `src/shared/Characters/<Id>.luau`. The tables on the pages are written from them by
`lune run scripts/kit_tables`; never edit a table by hand. Rules shared by everybody are in `Config/Fight.luau` and
`Config/Feel.luau`. Tests check every kit: combos connect, nothing unblockable comes out too fast, no real names in the
public version, all of them within 12 % of the middle on paper.

## 1. The cast

| Id in code | Public name | Real name (switched off) | Role | Archetype it follows | Difficulty |
|---|---|---|---|---|---|
| Gotham | **Rookie Coach** | GothamChess | Brawler | The straightforward fighter: in, hold, hit, and one press on the flash | 1 |
| Anna | **Cow and Company** | Anna Cramling | Rider | The friendly one for new players, whose depth is getting on and off a cow | 1 |
| Magnus | **Bored King** | Magnus Carlsen | Boss | The final boss: slow, heavy, walks through hits | 2 |
| Witty | **Knight Visitor** | Witty Alien | Summoner | Shadow summoner with one giant summon | 3 |
| Niemann | **Wild Card** | Hans Niemann | Showman | The showman who can't be killed while the applause lasts | 3 |
| Fischer | **Cold Warrior** | Bobby Fischer | Assassin | The man without a power: two weapons, a swap between them, and he walks into domains | 4 |
| Polgar | **Crown Taker** | Judit Polgár | Attacker | The one on cables: never on the ground, never waiting | 4 |
| Tal | **Night Magician** | Mikhail Tal | Trickster | The gambler: gives his things away, gets stronger for it, and calls them back through you | 4 |
| Gukesh | **Quiet Prodigy** | Gukesh Dommaraju | Calculator | The one who sits still, has seen your next blow, and is still there when it was lost | 4 |
| Botez | **Queen Sisters** | Alexandra and Andrea Botez | Tag team | The one who claps and has changed places with you | 4 |
| Pigeon | **The Pigeon** | the one from the old saying about arguing | Nuisance | It knocks over the pieces, makes a mess of the board and struts around as if it had won | 2 |
| Hikaru | **Quick Draw** | Hikaru Nakamura | Speed | The untouchable one: pulls you in, throws you, and is behind you | 5 |

- **Names.** `Names.Mode` in `shared/Names.luau` is `"Parody"`. Nothing shown to a player may contain an id or a real name
  while it is. Text with two versions is written `{ Parody = "...", Real = "..." }` and goes through `Names.text`.
- **Likeness.** We suggest a person through clothes, props, posture and attitude. Never a copy of a face, never a real
  logo, brand, channel name or club badge. Faces are three painted marks: brows, eyes, mouth.
- **One body.** Everybody is a standard blocky R15 body built by the game with the same proportions; only Magnus is 8 %
  bigger. Costumes are parts welded on by each client. Hit checks use one box for all, so costumes never change a fight.
- **"Wear my own hair and face"** is a setting. It swaps the head's hair, face and hat only; clothes and colours stay,
  because the others have to recognise the character.

## 2. The same controls for everybody

| Button | What it does |
|---|---|
| M1 | Four punches. Hit 4 on the ground sends them flying, holding jump turns it into an uppercut, falling into a downslam |
| F | Block. The first 9 frames are a parry |
| Q | Dash: forward ends in a strike, sideways and back dodge. While knocked down it is the clock escape |
| 1 to 4 | Skills: see the table below |
| R | The special: a tool that belongs to nobody else |
| G | Awaken when the meter is full. Awakened, G again opens the domain or the ultimate |

**Whoever has played a game of this kind before must recognise a character by the hand.** Each kit follows one known way of fighting (the
archetype above), and the moves such a player looks for sit on the button where they look for them: which one pulls, which one is held, which
one wants a second press, which one swaps. That comes before any order that would look tidier across all twelve. Three rules follow from it:

- **One idea per button.** What needs a paragraph goes, or waits for the awakening.
- **One large picture per move** that shows what it did: a rook on a chain, a king that explodes, two people who have changed places.
- **Each button says what it is for in at most thirty letters** (`Does` in the data), each character in forty (`Plays`). The character select, the
  move list and the table below show the same words.

<!-- numbers -->
|  | How it plays | 1 | 2 | 3 | 4 | R |
|---|---|---|---|---|---|---|
| **Rookie Coach** | Charge in, punch a lot and grab blockers. | Dash in with seven quick hits | Grab and slam, or throw a rook | Two hits, or more if you time it | Counter: kick whoever hits you | Cancel your own attack |
| **Knight Visitor** | Let knights and pawns fight for you. | Send six pawns at an opponent | A knight jumps and explodes | Pull an opponent to you | A knight fights beside you | Sink down and come up behind |
| **Bored King** | Hit slowly but hard, and walk through hits. | Shockwave along the floor | Quick grab | Long walk that runs people over | Four quick hits in a row | Hold to charge your next skill |
| **Quick Draw** | Teleport around and kick very fast. | Pull an opponent in and kick them | Throw a king that explodes | 52 hits in about a second | Two kicks with a short pause | Teleport next to an opponent |
| **Cold Warrior** | Switch between a fast blade and a long chain. | Straight lunge with the blade / Pull in with the chain and kick | Two wide cuts with the blade / Slam the chain through a block | Throw a spear and follow it | Come out behind your opponent | Change your weapon |
| **Wild Card** | Bounce shots off walls and send hits back. | A shot that bounces off walls | Two boards shut on an opponent | A touch that hits later | Long flying kick | Counter that returns shots |
| **Crown Taker** | Swing on cords and attack from behind. | Pull yourself in and cut twice | Charge through blocks and walls | Pull yourself somewhere, or swing | Trick opponents who block | Spinning cut, best from behind |
| **Night Magician** | Leave pieces behind and call them back. | Throw a piece behind them | A hippo throws them to you | Swap places with a piece | Stun everyone who looks at you | All your pieces fly back to you |
| **Queen Sisters** | Play two sisters and swap between them. | Three quick punches / Throw all cards up close | Slow blast around you / Slow hit, or a grab | Three waves of sound / Cards that explode later | Throw a giant queen | Swap places and change sister |
| **Quiet Prodigy** | Guess the next move and hit there first. | Three blasts in a line | Hold to count, let go to hit | Counter: hit back at once | Send a king ahead and follow him | Three actions, then an explosion |
| **The Pigeon** | Peck, fly and make a mess on the floor. | Five quick pecks | Swing a wing and throw pieces | Crumbs that make people slip | Fly up and dive down | Walk through attacks |
| **Cow and Company** | Ride a cow and let her fight for you. | The cow runs people over / Long charge | Push everyone away from you | Knights hit on both sides | Put down milk that heals you | Ride the cow |

| Awakened | 1 | 2 | 3 | 4 | R |
|---|---|---|---|---|---|
| **Rookie Coach** | A long storm of messages | Throw one rook and drop another | Long run that holds your opponent | Step aside and shoot a bishop | Cancel your own attack |
| **Knight Visitor** | The king jumps on your opponent | The king swings his cross | The king throws you | Swap places with the king | Sink down and come up behind |
| **Bored King** | Shockwave all around you | Five blows in a straight line | Long run that ends in a grab | Opponents pay for every action | Hold to charge your next skill |
| **Quick Draw** | Throw a big king and steer it | Hits from every side | A huge beam of arrows | Teleport away and leave a bomb | Teleport next to an opponent |
| **Cold Warrior** | Up to three lunges in a row | Break through walls and blocks | Spin and mix up their skills | Turn invisible for a moment | Change your weapon |
| **Wild Card** | Five bouncing shots | Shut an opponent in a box | A touch that hits everyone near | Run people over in a car | Make your next skills faster |
| **Crown Taker** | Six cuts from six sides | Long charge that you can steer | Pull in four people, or swing | A trap for everyone who moves | Three spinning cuts all around |
| **Night Magician** | Throw a huge queen | Three hippos in a line | Teleport and leave a bomb | Stun all who look, on all sides | A ring of pieces flies to you |
| **Queen Sisters** | Attack from two sides at once | Throw your sister | Four rings to jump over | Throw two giant queens | Swap places and change sister |
| **Quiet Prodigy** | Blasts where they are going | Hold to count up to seven | Counter that hits everyone near | Send a huge king and follow him | Three lights over everyone near |
| **The Pigeon** | The flock attacks in front of you | Break blocks with both wings | Throw bread to the flock | The whole flock dives down | Walk over your opponents |
| **Cow and Company** | Seven cows run side by side | Three rings, each one wider | Knights hit on four sides | A wave of milk that heals you | The cow lands on your opponent |
<!-- /numbers -->

## 3. Rules of the fight

**Damage and combos**
- M1s do 3 or 4 each. A string is about 14, a skill 8 to 16, an awakened skill up to 23. A clean fight lasts 20 to 40 s.
- **The fifty-point rule.** A combo that has done 50 damage ends itself: the victim drops and can't be hurt until they
  stand. The combo counter turns into a small flag when it happens, so it reads as a rule and not as a bug.
- A blocked M1 does nothing and makes the attacker recover twice as slowly: the blocker gets a turn.
- A skill that gets through to nobody recovers up to twice as long: 24 frames more at most.
- Three punches set somebody up: a skill that lands on them right after is back after 60 % of its cooldown.
- Blocked skills do a quarter of their damage and fill the guard meter. At 100 it breaks: 60 frames open.
- Someone on the floor can only be hit by moves with HITS FLOOR, once per fall.

**Getting out**
- **The chess clock** shows ten seconds. Pressing dash while knocked down costs six and gets you up with protection. It
  refills at 0.3 s per second and half a second for every move you land. THE ROOOOK! can't be escaped.
- **Simul burst.** Two different enemies hit you within 1.75 s: for 1.5 s you may press dash even while stunned. You are
  up, healed by 10, your clock is full and everybody within 12 studs is pushed back. Once per 12 s. This is what
  keeps free-roam fair.

**The Eval bar**
- 0.625 for each point of damage you do, 0.25 for each you take. It stays after a K.O.
- Shown as an evaluation from `0.0` to `+9.9`; full is **MAX**. Fischer has six score pips instead.

**Awakening** (G, 40 s, heals 20): four other skills, 25 % shorter cooldowns, a new look, own music in the world. G cuts into your own punch, at any
moment of it, but not into a skill: whoever hammers on the punch button isn't told to wait. No meter
is gained while it runs. **Domain** (G again): once per awakening; the awakening's clock stands still inside.

**Statuses.** A small drawing over the fighter, and a line in the HUD of whoever has it.

| Status | What it does | Drawn as |
|---|---|---|
| Zugzwang | For 2.5 s, attacking, dashing or blocking costs 10 health and a stagger. Walking and waiting are free | A question mark that ticks |
| Pinned | 1.2 s: no dashes, half speed | A brass pin through the shadow |
| Slowed | 2 s: 30 % slower | Pawns hanging on the ankles |
| Misfire | Your next skill slips out of your hands and is on cooldown for 3 s | A cracked `?!` tile |
| Traded | 5 s: one skill slot is gone. Never M1, block or dash | The slot tile lies in a box |
| Shuffled | 3.5 s: the four skills lie on each other's buttons and all work. With the setting off they rest for 1.4 s instead | Four small squares that hop over each other |

**Labels on buttons.** Only exceptions are labelled (`shared/Core/Labels.luau`). A move without a label can be blocked, does
not reach the floor and starts your string afresh. If a skill can't be blocked its button must say so; a test checks.

**Outnumbered, assists, regeneration.** A K.O. belongs to whoever did the most damage in the last 15 s; 20 damage is an
assist. After 6 s without a fight you regain 5 health a second; a K.O. heals 25.

## 4. Domains in play

Staging is in [CUTSCENES.md](CUTSCENES.md); these are the rules.

1. G while awakened: a wind-up of 1.25 s with the character's gesture and the call **"Set the board."** A ring of 40 studs
   shows who is in reach. A hit on the caster cancels it: again after 4 s. **With nobody in the ring it doesn't begin:** the button
   says "Nobody near" and nothing is spent. A dummy or a sparring partner is somebody. Bots ask the same question before they try.
2. Everyone still inside the ring is taken along, at most six. Nobody else on the map is locked. If they have all got away by
   then, nothing opens and nothing is spent ("They got away"); G works again at once.
3. The scene plays, full or short. Then everybody can move on the same tick, 0.3 s protected.
4. **The guaranteed effect** is the domain's own rule and never a plain death. Every domain gives the victim something to do.
5. It ends with its time, when the owner falls, or when people outside break the shell (100 health). When nobody but the owner
   is left it falls within 1.5 s (`EmptySeconds` + `CloseSeconds`), for the people outside too. Only if the owner is still in the
   picture of a finisher does the room wait for its last frame; the street outside is free all the same.
   The awakening's clock stands still from the first move of the gesture until the owner is home. If a domain ends before anybody
   could move in it, it doesn't count, and the owner may open another.
6. A victim can't be taken into another domain for 20 s.

| Domain | Owner | Time | The rule | What the victim can do |
|---|---|---|---|---|
| Guess the Rating | Gotham | 20 s | Everyone starts at 2000. Whiffs, eaten strings and broken guards cost points. Below 1500 you take 15 % more, below 1000 30 %, below 500 50 %. The owner's finisher at 300 does 25 | Play clean: parries give 120 back, blocks 25 |
| The Mothership | Witty | 16 s | A beam wanders, lifts and burns; knights fall where it was. Every knight given up counts towards a finisher | Read the glowing squares, knock him into the beam |
| The Endgame | Magnus | 20 s | Every 4 s a skill is traded off; the floor shrinks from 60 to 35 studs | Hit him with a finisher, a skill or a parry to win one back; use a skill before it is taken |
| One Plus Zero | Hikaru | 12 s | Everybody has a one-minute clock running six times too fast. Acting stops yours and starts theirs. At zero you freeze for 1.5 s and lose 12, once | Act, always. Standing still for 1.5 s freezes you for half a second |
| All the Stars Aligned | Niemann | 40 s | Four rounds of 10 s. Two different skills win him one, and with it the show: a longer, stronger awakening. Two stops win you one. Four lost still pay him a little | Stop his show moves: block, parry, hit him out of them |
| The Hall of Kings | Polgar | 14 s at most | Seven giant kings with threads from crown to crown: she swings, the others stay on the floor. Each hit of hers fells a king and makes the floor smaller (48 to 22 studs); the last one falls into the middle for 9 and ends it | Parry: one king stands up again. Block the last one. Fight on the ground: she has to come down to hit |
| The Deep Dark Forest | Tal | 18 s | Two and two are five: every blow does a quarter more, and no number is true (a **?** says so; the bars are honest). A lit path leads out, wide enough for one: 1.1 s alone in the light and you are outside with 10 health. If he is the one, it costs the rest 14 | Fight for the light. Keep the others out of it, him most of all |
| The First Board | Gukesh | 16 s | The old game and its four arms take turns, always foot, horse, elephant, chariot. The floor shows everybody where the next one strikes; he alone sees the next three | Read the floor and walk. Dash out from under the elephant. Parry him and the arm stays where it is |
| We Are Live | Botez | 24 s | A stream. Every 6 s the chat votes between two rules, one for the sisters, one for the guests; the rule holds until the next vote is counted. Every hit is 30 votes | Hit them: the vote is yours. Read the wall: stand still when the music stops, stay out of the light |
| The Park | Pigeon | 18 s | Everybody is as small as a pigeon. One bread for every two opponents, over their heads; the flock runs after whoever has it and pecks for 2. The floor gets smaller (46 to 34 studs) | Hit somebody and it is theirs, the owner too. Sprint: the flock is slower. Drop back in line behind them |
| The Meadow | Anna | 18 s | Every 3.2 s a cow runs along a lane of the big board, always one a guest is standing in, shown for 1.25 s; from the third on two at once. A hit is 7 and a flight. She alone can jump on: faster, shorter cooldowns, a harder next blow | Leave the yellow lane: sideways, one square is enough. Hit her when she has just been picked up and is running straight |
| (none) | Fischer | | He walks into other people's | |

**Two Boards, the clash.** Two owners finish a cast within 1.25 s and 40 studs of each other. 15 s, fists only, no
effects. The seam between the two worlds is the score: 3.75 studs per hit, 16 hits clear the loser's half. The winner's
domain then runs its normal time, the loser gets 75 % of the meter back. A tie: both halves fall open, **ADJOURNED**.
Whoever opens theirs *inside* somebody else's domain breaks it: everybody is back on the map, and the two owners go into the clash.

**Fischer against all of it.** The effect of a domain ignores him for 12 s after he enters and works at half strength after
that. He may walk through a shell from outside. A clash can't be cast by him, only visited.

## 5. The Double King Walk

If Magnus's King Walk and Hikaru's King Walk (or two of the same) run into each other within 20 studs and 1.5 s, neither
bumps. The scene *Double King Walk* plays: the most serious stand-off in the game until it can't be. Result **½ - ½**: both
heal 15, neither can hurt the other for 3 s, people within 14 studs are knocked over without damage. It is a badge, and
the reason two people who don't know each other will start walking at each other with their hands in their pockets.

## 6. How a move has to look

Every move has four readable moments. A move isn't done until all four can be told apart in a still picture,
in black, from 60 studs.

1. **Wind-up.** One pose held long enough to be read; the weight goes away from the target. The slower the move, the bigger
   the pose. Unblockable moves show their **tell**: a brass outline that closes in on the hand that will hit.
2. **Contact.** The body at full reach, on the frame of the hit. Hitstop holds this one, so it is the pose people
   will remember. Draw it first.
3. **Follow-through.** Past the target, off balance, then back. Never stop at the contact pose.
4. **Aftermath.** Something stays for a second or two: a rook lying on its side, cracked squares, a chair still turning.

No two moves of one character may share a wind-up silhouette, and no two characters an idle. Signature moves say their
line in a subtitle; there are no imitated voices.

## 7. Balance

- Aim: everybody wins 45 to 55 % against the field with equal players; no pairing worse than 40 to 60.
- Easy characters win by being reliable, hard ones by having answers. Difficulty never buys more damage.
- On paper (`tests/specs/balance.spec.luau`) everybody is within 10 % of the middle. That only catches a number that got out of hand:
  the worth of pulls and dodges in it is a guess.
- Simulated: `lune run tests/stress/fights 3 21 all Hard 0` lets the sparring brain play every pairing. Last run, 45 fights with
  empty meters: Hikaru and Fischer won 60 %, Witty 53, Gotham 47, Niemann 40, Magnus 33; half of the K.O.s came within 37 s, nine
  tenths within 48 s; the hardest combo took 31 of 90 to 110 health. Fifteen fights a character are few (give or take 13 %), and
  the brain combines little, so it shows which kit is easy to win with, not which one is strongest in good hands. Run more rounds
  before turning a number because of it.
- What to turn first if somebody is too strong: cooldown, then recovery, then damage. Startup last, because
  people learn it by heart.
- Known tensions to watch: Magnus in free-roam (armour against crowds), Hikaru's Time Edge against Fischer's
  single hard hits, Witty's Big King in small duels, Niemann healing through two attackers (the 120 damage cap is there for that).
