# Tal: Night Magician

*Take it. Please. It's a present.* He gives his own pieces away, one after the other, and laughs, and then it turns out who has been winning.

## Who he is

A stage magician and a gambler in a black cape. Risky, laughing, never safe. Everybody else gets weaker by losing things; he is the one who
has to lose them first. For players who like to win from behind, and who can remember where they have put something. The opposite of
Bored King (who takes) and of Quiet Prodigy (who waits).

- **Lore we use** (each looked up in two places, sources at the end of this page):
  - He gave away pawns, knights, rooks and queens, and people couldn't find the way out before their clock ran out. The row on his watch
    chain, the present with a bow, *They All Come Back*, the finisher *You Took Everything*.
  - The forest: "take your opponent into a deep dark forest where 2 + 2 = 5, and the path leading out is only wide enough for one". The
    saying is told of him everywhere; nobody has found where he said it first, so we never write that he did. It is his whole domain.
  - His stare at the board and at people. Somebody came to a game in dark glasses because of it, and he put on a pair that was even bigger.
    *The Stare*, Rookie Coach's first words ("Sunglasses: on. I've read about those eyes.") and the answer to them, the emote *Bigger Glasses*.
  - In the middle of a game he thought for a long time about how one gets a hippopotamus out of a marsh: jacks, levers, a helicopter, a rope
    ladder. Then he gave up on the hippopotamus and gave away a knight, and the paper wrote how deeply he had calculated. *Out of the Marsh*, the emote *Forty Minutes*.
  - Champion at 23, the youngest until then; he lost the return match a year later and called himself the youngest former champion there
    had ever been. *One Bright Year* burns brighter than anybody's awakening and is the shortest; the scene he plays when he has lost.
  - He was called the Magician from Riga. The cape, the cards, the empty cape that goes on standing there.
- **What we don't:** his health, his hand, drink, smoking: none of it is here, not as a joke and not as an ailment. Nobody he played is named.
  "Riga" isn't said in public mode. Three hats and a rabbit were left out because every magician has them.

## Look

| | |
|---|---|
| Clothes | A dark suit the colour of aubergines, late 1950s, one button; ivory shirt, collar open, an ember-orange tie pulled loose. Over it a cape to the calves: dark fir outside, a **chessboard** inside, a thin ember seam along the hem, collar turned up |
| Props | A brass watch chain across his waistcoat with four small pieces on it: pawn, knight, bishop, rook. Whatever he has given away is missing there, and everybody can see it |
| Hair and face | Black hair that goes where it wants, one lock on the forehead, heavy brows, dark deep eyes, a smile with one corner |
| Colours | Fir black, ivory, ember. The moon's pale green only in his forest |
| Silhouette | A bell with a wild head on it. When he turns round, the bell opens and is a chessboard |
| Awakened | The hem and the light squares of the lining burn like the last inch of a candle, square embers rise from him, and the glow on the floor gets smaller as the time runs out |

No white gloves: against the punches everybody else throws they looked like the hands of a mouse. The cape does the work.
At a glance from Cold Warrior (grey 1972 suit, no colour) and Bored King (open blazer): cape, lining and hair.

## Body language

- **Idle:** one hand holds the edge of the cape, weight on one leg, his head goes to one side as if you had said something interesting.
- **Walk:** strolls, and the cape is a moment late. **Sprint:** leans in and lets it fly.
- **Dashes:** a turn on the heel, the cape goes round him; backwards it is a bow.
- **Second jump** (The Pawn Step): he steps on a pawn that wasn't there. It looks surprised, sinks and is gone.
- **M1:** 1 and 2 flicks of the wrist, as if dealing cards; 3 the back of the hand with the hem behind it; 4 the whole cape. Uppercut: whips the cape up. Downslam: throws it over them.
- **Block:** the cape held up to his chin, only the eyes look over it. **Parry:** a snap of the fingers.

## Numbers

<!-- numbers -->
**100 health, walks 17, sprints 27, difficulty 4 of 5.** Frames at 60 per second.

M1 string (startup/active/recovery, damage): 11/3/10, 3 · 11/3/10, 3 · 12/3/12, 4 · 15/4/24, 4

| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |
|---|---|---|---|---|---|---|---|
| 1 | **A Small Present** `SmallPresent` | 13 / 4 / 15 | 6 | stun 42 | block, guard 16, no parry | 9 s | - |
| 2 | **Out of the Marsh** `Hippo` | 32 / 6 / 24 | 13 | down 54, 0 away, 10 up | breaks block | 16 s | - |
| 3 | **Vanishing Trick** `Vanish` | 13 / 5 / 13 | 6 | stun 38 | block, guard 16 | 13 s | i-frames 9 to 18 |
| 4 | **The Stare** `Stare` | 32 / 6 / 20 | 4 | stun 58 | can't block | 17 s | - |
| R | **They All Come Back** `ComeBack` | 14 / 30 / 12 | 4 | stun 36 | block, guard 14, no parry | 8 s | finisher |
| awake 1 | **There Goes the Queen** `QueenGoes` | 18 / 6 / 18 | 13 | down 46, 10 away, 6 up | block, guard 40, no parry | 11 s | finisher |
| awake 2 | **The Whole Family** `HippoFamily` | 28 / 30 / 20 | 16 | down 58, 0 away, 12 up | breaks block | 15 s | - |
| awake 3 | **Nobody There** `NobodyThere` | 11 / 5 / 12 | 11 | stun 42 | block, guard 24 | 12 s | i-frames 7 to 17 |
| awake 4 | **Everybody, Look** `EverybodyLook` | 30 / 6 / 18 | 7 | stun 66 | can't block | 16 s | - |
| awake R | **The Whole Board** `WholeBoard` | 24 / 34 / 14 | 5 | stun 34 | block, guard 14, no parry | 11 s | finisher |

| Combo | Steps | Damage | Spare frames | Note |
|---|---|---|---|---|
| First one to learn | M1 > M1 > M1 > A Small Present > M1 > M1 > M1 > M1 | 30 | 12 | Start with three punches. The next skill stuns your opponent, so you can land three more and finish with the last skill. |
| There and back | M1 > M1 > M1 > A Small Present > They All Come Back | 22 | 12 | A Small Present lands behind your opponent. When you call your pieces back, they hit your opponent on the way. |
| Nobody here | M1 > M1 > M1 > Vanishing Trick > M1 > M1 > M1 > M1 | 30 | 12 | Look at a piece behind your opponent when you use Vanishing Trick. You appear behind them, where they can't block. |
| Look me in the eye | The Stare > M1 > M1 > M1 > A Small Present > M1 > M1 > M1 > M1 | 34 | 12 | This only works if your opponent is looking at you. Walk up to them while they are stunned. |
<!-- /numbers -->

## The row

Everything else hangs on this, so it has to be understood in one minute.

1. A skill leaves a piece on the floor: present 1, vanish 3, and the queen. **Each piece that isn't on his chain makes every hit 4 % harder**, four of them 16 %.
   The little boxes over his buttons show it.
2. **A piece on the floor is his.** He can stand where it stands (3), and he can call it back through people (R). After 16 s it comes home by itself.
3. **It is yours too:** step on one and you have it. 4 health for you, and it stays away from him for 12 s. He gets nothing for that one but the 4 %.
4. **Row empty?** Then the oldest one simply goes again.

So he stands on 100 health like most and is a little stronger for as long as his things lie about in the street, which is exactly as long as others can
pick them up.

## The moves

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **A Small Present** | Out of the cape comes a box of chessboard paper with an ember bow, held up as if for a birthday | It flies straight; whoever gets it is stopped | The paper bursts, a piece rolls out behind them | Your string goes on; the piece lies 7 studs behind them |
| **Out of the Marsh** | He rolls up his sleeves. **The tell:** the floor under them turns to mud, two ears, bubbles, for half a second | A hippopotamus as wide as a car stands up under them, mouth open, bored | Mud, a very low note | They come down 6 studs in front of him. Breaks a block |
| **Vanishing Trick** | Takes the hem and turns | He is where a piece of his lay, and the piece is where he was. Without one: 17 studs ahead, and one stays | A puff of squares at both ends | Whoever stands close is stopped, the string goes on |
| **The Stare** | He lowers his head. **The tell:** two eyes as wide as a cart open in the air over him, and whoever is looking sees the picture go orange | Whoever looks towards him is held for a second | Two bells that don't agree | Look away and nothing happens. Whoever did wears dark glasses for a moment |
| **They All Come Back** | A snap of the fingers, a hand held out | Every piece on the floor flies home, through whoever stands in between; three on one person knock them down | Tails of light and dark squares, a knock on the chain for each | 2 health for each. Nothing on the floor? One goes 17 studs and turns round |

**Awakened, One Bright Year.** 27 seconds, the others have more. Whatever he gives away comes back by itself a second later, through them.

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **There Goes the Queen** | He holds the cape aside like a door | She goes through everybody in the line | The biggest piece there is, burning | A second later she comes home the same way: 9 more. A cut of its own |
| **The Whole Family** | As the hippo | Three in a line, one after the other, the little one last | | Breaks a block. Step to the side |
| **Nobody There** | As the trick | He is gone; the cape still stands there, and half a second later it bites | An empty cape that turns its collar to you | Two blows, one at each end |
| **Everybody, Look** | As the stare | All the way round him, 46 studs | | Only the direction you look in counts |
| **The Whole Board** | Both arms go up; eight pieces rise in a ring of 24 studs | All of them come home at once | | Three on one person knock them down. Outside the ring and right beside him it is quiet |

## What beats each of them

| | The fair answer |
|---|---|
| A Small Present | Block, or step to the side: it doesn't steer. Then fetch the piece, before he does |
| Out of the Marsh | A dash off the mud. Walking isn't enough for somebody with a slow line, so don't wait. Blocking doesn't help |
| Vanishing Trick | He can only go where a piece lies, and you see it lying there. Stand on it, or take it |
| The Stare | Turn the camera away. That is all. Blocking doesn't help |
| They All Come Back | Don't stand between him and his pieces; count them on his chain |
| The Whole Board | Go right up to him, or out of the ring |

## Domain: The Deep Dark Forest

A clearing at night. The floor is a chessboard, the trees stand round it as straight as rooks, and there are sums cut into them, all of them wrong. Between the trunks stand the
pieces he has given away, as tall as houses. There are eyes.

1. **Two and two are five:** every blow in there does a quarter more, his and theirs.
2. **No number is true.** Health and damage say something else than what is so, up to a third off and different every second. A wrong number is brass and has a **?** behind it, so
   nobody is really fooled, and the *length* of the health bars never lies. For everybody inside, for him as well.
3. **One path leads out.** After 4 s the trees step aside somewhere and a round of light lies at the end of a lit path, for 6 s. It is wide enough for one: whoever stands in it
   **alone** for 1.1 s is out, with 10 health for it. With two in it nothing happens, so everybody fights for it. Then it shuts and opens elsewhere.
4. **He sees it 1.4 s before the others.** If it is he who walks out, everybody he leaves behind loses 14, and the forest is over.
5. 18 seconds. When it opens everybody inside loses 5.

From outside it is a cape as high as a house with nobody in it, and two eyes that look at whoever hits it.

**Fair?** The one thing in the game that lets a victim leave a domain on foot. It gives the others something to do besides surviving, and three of them can't leave together, which is the joke.

## Scenes

Staging in [scenes/tal.md](../scenes/tal.md).

## Win, emotes, first words

- **Win pose:** a deep bow, then he throws a pawn up and waits for it. It doesn't come down. He shrugs.
- **Defeat** is a scene: he had a crown for a year, hands it on, scratches his head and laughs.
- **Emotes:** Bigger Glasses (three pairs, the last one too heavy for his head); Pick a Card (it was a bishop all along); Forty Minutes (over his head a hippopotamus in a marsh, a jack, a lever, a helicopter; it stays where it is); Gone.
- **First words** with everybody, both ways. Queen Sisters: "He gives his queen away on purpose? Show-off."

## Playing him, playing against him

- **With him:** 1 in the middle of your punches, it keeps the string. Now something lies behind them: 3 and you are there, or R and it comes through them. Give away the whole row early,
  live on the 16 %, and keep 2 for people who hide behind a block. Awaken when you are behind; it isn't long, so go to them.
- **Against him:** pick things up. A Tal without his pieces on the floor has no 3 worth the name and an R that hardly tickles. When his eyes open, look at the floor behind you.
- **A partner who plays him** leaves things about, comes back through you when at least two lie there, vanishes to a piece behind you, and stares when you come running (`Characters/Tal/Habits`).
  Partners turn away from the stare two times in five.
- **Shift lock, touch, gamepad:** 3 goes to the piece nearest to the middle of the picture, 30 degrees to each side; without one, a step ahead. Same buttons everywhere. On touch the stare is beaten by
  turning the camera with the thumb.

## Sources

- Champion, age, return match, "youngest ex-champion", Magician from Riga, dark glasses: [Wikipedia](https://en.wikipedia.org/wiki/Mikhail_Tal), chessbase.com on the match sixty years ago, chessgames.com game 1139441.
- The hippopotamus: his own book *The Life and Games of Mikhail Tal*, quoted at chess.com ("Can Michael Tal get a hippopotamus out of a swamp", "A rare case of twin games").
- The forest: Wikiquote and chess.com ("11 Classic Chess Sayings"), both only as attributed to him.
