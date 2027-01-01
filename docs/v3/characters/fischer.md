# Fischer: Cold Warrior

*I don't play on your board.* The assassin. No bar, no light, no world of his own. He walks into yours.

## Who he is

A tall young man in a grey suit in the summer of 1972 who wanted a certain chair, certain lamps, no cameras and no noise, and then
simply played the best move. Everything around him is ordinary: that's the unsettling part. He hates being watched, he is polite in
the way of somebody who isn't listening, and he never does anything that isn't correct.

- **Lore we use, 1972 and earlier only:** the empty chair of the game he didn't show up for, the back room without cameras, the chair he
  had flown in, the lamps, the orange juice, a queen given away at thirteen in the game of the century, six wins to nil twice,
  "best by test", an audience on its feet; the picture of him sitting on the floor under a blackboard, tired of all of it; twenty
  games won in a row; the bishop that took a pawn which wasn't free; and the idea, not the history, of a back row in another order.
- **What we don't:** anything after 1972. No later interview, statement, arrest, comeback match or appearance, not even as a hint. See
  [guardrails](../../guardrails.md), section 4.

## Look

| | |
|---|---|
| Clothes | Grey suit, slightly too short in the sleeves, white shirt with the long collar of 1972, **a broad dark tie with a pattern of diamonds**, polished brown leather shoes, a player's badge that says 72 |
| Props | A worn leather briefcase in the left hand; in it the two pieces he fights with. A swivel chair that turns up when he needs it |
| Hair and face | Short brown hair with a side parting, combed across the forehead; a long serious face, a straight nose, big ears, deep shadows under the brows. No glasses, no beard: he is the one of 1972 |
| Colours | Wool grey, leather brown, one cold white. **He never glows.** His effects are light and shadow, never colour |
| Silhouette | Long vertical line with a box at one side. The tallest looking of them all, although he isn't |
| Awakened | No jacket, no tie: a pale long-sleeved shirt, open at the collar, over grey trousers; both pieces out. The lamps near him flicker off. Under his blackboard he sits in the same shirt (attribute `InShirt`) |

## Body language

- **Idle:** absolutely still. Every 8 s he looks at the nearest light source and moves half a step out of it.
- **Walk and sprint:** long even steps, leather on wood; the only character whose steps are heard clearly at 40 studs. Sprinting he leans
  forward like someone late for a train.
- **Dashes:** he is seen through a gap, as if a door had closed in between, with one frame of plain white edge. The faint copy that every
  dash leaves (the sign for "can't be hit") stays: without it nobody could read his dash.
- **M1 with the Bishop** (a long thin brass-edged blade shaped like a bishop's slit): 1 a straight cut, 2 back, 3 a diagonal, 4 a lunge through them.
  **With the Rook** (a rook of iron on a chain): 1 and 2 swing it out in front of him, 3 brings it over the shoulder, 4 lets it go all the way round him.
- **Block:** the briefcase. Parry: he opens it, the blow goes in, he shuts it.

## Numbers

<!-- numbers -->
**90 health, walks 18, sprints 28, difficulty 4 of 5.** Frames at 60 per second.

M1 string (startup/active/recovery, damage): 11/3/10, 3 · 11/3/10, 3 · 12/3/12, 4 · 15/4/24, 4

| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |
|---|---|---|---|---|---|---|---|
| 1 | **Best by Test** `BestByTest` | 13 / 9 / 16 | 9 | stun 44, pushed 6 | block, guard 28 | 12 s | moves 26; finisher |
| 2 | **Long Diagonal** `LongDiagonal` | 20 / 14 / 18 | 5 + 6 | down 46, 12 away, 4 up | block, guard 38 | 14 s | finisher |
| 3 | **The Queen** `TheQueen` | 18 / 1 / 18 | 9 | stun 50, pushed 8 | block, guard 35, no parry | 16 s | finisher |
| 4 | **The Back Room** `BackRoom` | 10 / 34 / 10 | - | - | - | 18 s | i-frames 11 to 40 |
| Rook 1 | **Back Rank** `BackRank` | 20 / 22 / 16 | 4 + 6 | down 52, 24 away, 6 up | can't block | 14 s | finisher |
| Rook 2 | **Crush the Mind** `CrushTheMind` | 26 / 5 / 20 | 9 | down 46, slammed down | breaks block | 15 s | finisher |
| R | **Swap Piece** `SwapPiece` | 14 / 1 / 4 | - | - | - | 4 s | - |
| awake 1 | **Best, Best, Best** `BestAndBest` | 10 / 11 / 13 | 6 | stun 44 | block, guard 22 | 12 s | moves 22; finisher |
| awake 2 | **Fortress Breaker** `FortressBreaker` | 24 / 8 / 20 | 16 | down 56, 22 away, 5 up | breaks block | 14 s | armour 10 to 32 (2 hits); moves 16; finisher |
| awake 3 | **Windmill** `Windmill` | 20 / 56 / 18 | 7 × 2.4 + 4 | down 54, 16 away, 6 up, Shuffled | block, guard 77 | 17 s | finisher |
| awake 4 | **No Cameras** `NoCameras` | 14 / 1 / 6 | - | - | - | 16 s | - |
| awake G | **The Empty Chair** `EmptyChair` | 75 / 1 / 0 | 24 | down 60, 12 away, 4 up | can't block | - | - |
| follow-up | **The Queen (again)** `AfterTheQueen` | 8 / 5 / 16 | 4 | down 44, 10 away, 5 up | block, guard 20 | - | i-frames 4 to 8; finisher |
| follow-up | **Best, Best, Best (second)** `BestAgain` | 9 / 11 / 13 | 6 | stun 44 | block, guard 22 | - | moves 22; finisher |
| follow-up | **Best, Best, Best (third)** `BestLast` | 10 / 11 / 15 | 6 | down 50, 14 away, 4 up | block, guard 22 | - | moves 22; finisher |

| Combo | Steps | Damage | Spare frames | Note |
|---|---|---|---|---|
| First one to learn | M1 > M1 > M1 > Best by Test > M1 > M1 > M1 > Long Diagonal | 40 | 7 | Start with three punches. The next skill stuns your opponent, so you can land three more and finish with the last skill. |
| Correct | Best by Test > M1 > M1 > M1 > Long Diagonal | 30 | 7 | This combo only uses the Bishop, so you don't have to change your weapon. |
| Change of piece | Best by Test > M1 > M1 > M1 > Swap Piece > Crush the Mind | 28 | 12 | Swap Piece takes almost no time right after a punch. Use Crush the Mind at once, because your opponent is only stunned for a moment. |
<!-- /numbers -->

M1s with the Rook: +2 frames wind-up, reach 10.5 instead of 9.5, guard 12 instead of 8, and the last one hits everybody within 8.5 studs around him.

## The moves

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Swap Piece** | The case clicks open and shut | One piece in, the other out | Two latch clicks. Right after a hit: one click, a white edge round him | The HUD tile turns over like a card |
| **Best by Test** (Bishop) | Blade back, body one straight diagonal | A lunge, 26 studs in nine frames | One thin white line, no sparks: the picture is cut and closes again | He stands with his back to them, blade down |
| **Long Diagonal** (Bishop) | Draws a slow diagonal in the air | Two cuts crossing 20 studs out; the second one knocks down | An X of white lines on the floor, with a gap of a few studs between the two cuts | The lines stay as scratches |
| **Back Rank** (Rook) | The rook turns twice over his head, the chain hums | It flies 30 studs. Whoever it catches is pulled in and gets his shoe: 4, then 8 | The chain is a straight line for as long as it holds; one flat hard knock | They fly the way they came from. A miss: he has to haul it in |
| **Crush the Mind** (Rook) | The rook goes up behind him, both hands, long pause | The whole chain comes down in front of him, 22 studs of it | Guard bursts into wooden splinters, a crack runs along under the chain | He breathes out |
| **The Queen** | Looks at his queen, then lets her go | She flies like a spear and stays in whatever she hits | One bell note | She stands there, 1.5 s |
| **again** (3 once more, while she stands) | Is behind whoever she hit, or where she landed | Turns once with her in his hand | Seven small checks as ticks | |
| **The Back Room** | A door stands beside him. He opens it, goes in, closes it | A knock. Another door, behind them | No sound at all between the doors except a corridor hum. The knock comes 16 frames before he does: that is the tell. With nobody in sight the second door stands 20 studs ahead of him | The door falls flat like a stage set |

**Awakened, Six-Nil**

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Best, Best, Best** | As before, faster | Up to three lunges, each with its own press while the one before runs out; they go through people, so that he can turn and come back | Three white lines that form a triangle, a square, whatever you drew | They close one by one |
| **Fortress Breaker** | Sets the rook on the floor, drags it by its chain | Through guard, wall and all | The breakable behind them goes too. Heavy shake | A straight row of rubble |
| **Windmill** | Throws the queen away over his shoulder | Bishop and Rook turn around him: check, check, check. The last one leaves them **Shuffled** | A `+` badge per hit, ticks like a clock being slapped by both sides | He catches the queen |
| **No Cameras** | Puts a hand over the lens (the screen edge darkens for everyone near) | Gone for 2.5 s or until his next hit lands, which does 6 more. While he strikes he is a shadow, so that there is something to block. He himself sees himself half | Lamps within 30 studs click off. Steps go on, and dust shows where | The lamps come back when he hits |
| **The Empty Chair** (G) | Looks at his watch, turns away, leaves | See the scene | Leaves them with 1 health, never kills | The chair turns until somebody touches it |

## Passive: One Against All

- **Score instead of Eval.** Six pips. A clean knockdown is 1, a K.O. is 2. Six points and G awakens him. The display is a chess score sheet: 1, 1, 1...
- **No board of his own.** Domains can't find him for 12 s after he enters, then work at half strength. From outside he can open a door in
  the shell. Around his feet is always a circle of plain wooden floor, four studs, whatever world he stands in.
- **Walking in** through the shell leaves a door in it that shuts behind him; from the twentieth on he has the title Back Room.

### Shuffled

3.5 seconds in which the victim's four skills lie on each other's buttons. Their own icons slide to their new places, with a mark on each and
the sound of pieces being put down, and back again at the end. Everything works, cooldowns included, only elsewhere; none is ever on
its own button. Punches, block, dash, R and G stay. A second Windmill refreshes the time and keeps the order that has just been learnt. Four small squares hop
over each other before the feet, so that others see it, too.
A press counts for what the player saw when they pressed: the server keeps the old order for what is still on its way.
**Setting:** Controls, "Skills may change buttons". Off, nothing moves; the four skills rest for 1.4 s instead, so that nobody gets out of it for free.
Bots press the old places for 1.8 s and get what lies there. Code: `shared/Core/Shuffle`, read only by `shared/Core/Buttons`.

## Scenes

Break-in, ultimate, awakening, finisher: [scenes/fischer.md](../scenes/fischer.md). The first break-in per session and domain owner plays in full for all
inside; later ones are a door, a step and one second of nothing.

## Win, emotes, first words

- **Win pose:** shakes a hand that nobody is holding out, closes the case, asks for the lights to be turned down with one gesture. It is an extra emote called `Win`, because
  his hands have to be empty for it: whoever shows the winner plays `MovePlayer.emote(body, "Win")`.
- **Under the Blackboard**, his signature: a white wall opens behind him from one line, with a long blackboard on it, one half plain, the
  other with a faint grid, a white ledge along its foot, a dark carpet before it. His back finds the wall, he slides down and sits: head just
  under the ledge, legs stretched out, one a little bent, a paper cup beside him, the other hand in his lap, his face turned away. A
  sip; a look at nothing; after seven seconds "I hate chess." The line is ours, a joke and not a quotation; don't give it a source. For whoever has
  their camera within 13 studs the picture is black and white, from 30 studs on it isn't, softly in between. It goes on until he moves.
  The player's own body first turns to its camera, or they would look at the back of a wall (`FacesCamera` in Emotes).
  - **After a lost duel** he sits there, on the mark farther from the winner (`Lose`).
  - **After a won one**, three times in ten instead of "Next.": the scene `VictoryOther`.
  - **In the character select**, one time in three (`Portrait`).
  - Built from the description of a picture, in our own shapes: `Blackboard` (the room), `Poses/Blackboard`, `SitsDown`. The photograph isn't in the repository
    and nobody should put it there.
- **First words, to an interviewer** (Gotham): "That's a very good question. Is this my chair?"
- **Emotes:** Under the Blackboard, The Good Chair, Move the Cameras, Three Glasses (orange juice, three in a row), Too Bright (looks at every lamp, is not happy with any).

## Playing him, playing against him

- **With him:** hit, swap, hit. The swap is the whole character: after every hit it is free. Bishop to start, Rook to
  finish. Look for domains to walk into.
- **The Rook** is for somebody who keeps away or blocks: 1 fetches them, 2 opens them.
- **Against him:** listen. Shoes, latch, knock. He has no way out except the Back Room, so keep count of it. Don't gather around him. When you hear the chain turn, step out of the line.
- **Shift lock:** the Back Room takes whoever is nearest to the middle of the screen; the second half of The Queen always faces her.
