# Gotham: Rookie Coach

*Gives up the rook. Every time.* The beginner's character: every button does what it looks like, and one of them rewards timing.

## Who he is

A chess teacher who shouts because he cares. He streams, he teaches, he despairs over other people's games, and he will
give up a rook for a joke. Warm, loud, theatrical, always a bit too close to the camera. The strongest thing about him is
that people like him: awakened, his whole chat fights along.

- **Lore we use:** guess-the-rating shows, "THE ROOOOK", en passant as a running gag, taking moves back, head in hands
  after a blunder, being a master who never quite made the last title and jokes about it.
- **What we don't:** a portrait of his face, his logo, or channel name in the public version.

## Look

| | |
|---|---|
| Clothes | Varsity coach jacket: ink-violet body, ivory sleeves, brass knit cuffs, a brass rook on the chest. Under it a lavender hoodie; dark trousers, white trainers |
| Props | Headset round the neck with a coiled cord, whistle on a string, a rolled lesson sheet in the back pocket |
| Hair and face | A tuft of black curls over shaved sides and a high forehead; **round dark glasses**, strong brows above them that do all the acting; a full short beard with a moustache |
| Colours | Brass and stream violet on ink violet |
| Silhouette | The tuft of curls on a narrow head, headset ring at the neck, square shoulders, wide stance. The widest of them all |
| Awakened | Headset on, jacket open and flying, a halo of chat bubbles circling at chest height |

## Body language

- **Idle:** bounces on the balls of his feet, hands up like a trainer holding pads; every 6 s he looks at his sheet and shakes his head.
- **Walk and sprint:** chest first, elbows wide. Sprinting, the whistle flies behind him.
- **Dashes:** forward a shoulder barge; sideways a boxer's slip; back he skids with both palms up ("wait, wait").
- **M1:** all six are his own. A teacher who acts everything, and the hand that doesn't hit gestures. 1 a left jab like a finger at the
  board; 2 a right cross that takes him off his back foot, left arm flung out behind; 3 the rolled sheet in his right hand comes down
  like on a fly, from his toes; 4 a two-handed push off the chest that he sinks into like a spring and ends on one leg. Uppercut: from
  the floor to the ceiling, the free hand pressed down. Downslam: both fists, like slamming a board shut.
- **Block:** the lesson sheet held up in both hands. Parry: he snaps it flat, crisp paper crack.

## Numbers

<!-- numbers -->
**100 health, walks 17, sprints 27, difficulty 1 of 5.** Frames at 60 per second.

M1 string (startup/active/recovery, damage): 11/3/10, 3 · 11/3/10, 3 · 12/3/12, 4 · 15/4/24, 4

| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |
|---|---|---|---|---|---|---|---|
| 1 | **Knight Fork** `KnightFork` | 14 / 16 / 12 | 2 + 2 + 5 | stun 44 | block, guard 35 | 12 s | moves 12 |
| 2 | **THE ROOOOK!** `TheRook` | 18 / 3 / 24 | 14 | down 55, 6 away, 2 up | can't block | 14 s | finisher |
| 3 | **En Passant** `EnPassant` | 8 / 34 / 12 | 5 + 6 | down 42, 9 away, 3 up | block, guard 36 | 14 s | i-frames 5 to 15; moves 13 |
| 4 | **Counter-Gambit** `CounterGambit` | 4 / 36 / 22 | - | - | - | 18 s | catches melee, grab, summon |
| R | **Takeback** `Takeback` | 0 / 1 / 3 | - | - | - | 2.5 s | - |
| awake 1 | **Chat Storm** `ChatStorm` | 16 / 48 / 14 | 9 × 2.1 + 2 | down 45, 12 away, 4 up | block, guard 63, no parry | 11 s | - |
| awake 2 | **THE ROOOOKS!** `DoubleRook` | 22 / 30 / 20 | 11 + 16 | down 60, 8 away, 6 up | block, guard 85, no parry | 12 s | finisher |
| awake 3 | **Discovered Attack** `DiscoveredAttack` | 18 / 6 / 18 | 18 | down 48, 16 away, 4 up | block, guard 40, no parry | 10 s | i-frames 6 to 16 |
| awake 4 | **The Pin** `ThePin` | 20 / 4 / 14 | 8 | stun 72, Pinned | can't block | 10 s | moves 10 |
| follow-up | **Fork Stomp** `ForkStomp` | 12 / 6 / 18 | 9 | down 45, slammed down | block, guard 30 | - | - |
| follow-up | **Gambit Accepted** `GambitAccepted` | 7 / 4 / 14 | 10 | down 50, 12 away, 7 up | can't block | - | i-frames 1 to 11; finisher |
| follow-up | **THE ROOOOK! (thrown)** `RookThrow` | 0 / 1 / 22 | 15 | down 52, 14 away, 5 up | block, guard 45, no parry | - | finisher |
| follow-up | **En Passant!!** `Stunner` | 6 / 26 / 14 | 7 | stun 44 | block, guard 20 | - | blinks behind; finisher |

| Combo | Steps | Damage | Spare frames | Note |
|---|---|---|---|---|
| First one to learn | M1 > M1 > M1 > Knight Fork > M1 | 23 | 12 | The fork keeps your count, so the fourth punch is still there. Hold jump for the uppercut. |
| The donation | Knight Fork > M1 > M1 > M1 > THE ROOOOK! | 33 | 9 | The rook can't be blocked and can't be escaped. |
| Awakened | The Pin > M1 > M1 > M1 > Discovered Attack | 36 | 9 | Pinned, they can't dash out between the punches. |
<!-- /numbers -->

## The moves

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Knight Fork** | Drops low, one knee up: a horse about to jump. An L lights up on the floor: two squares ahead, one across | Three quick strikes from the new side: palm, elbow, both fists apart like a fork | The L is drawn as brass squares; every strike throws paper squares. Hoof-clack, clack, CLACK. Small push-in on the third | The three squares fade one after another |
| **Fork Stomp** (air) | Knees to the chest at the top | Both feet on them | Ring in the floor along the squares; can catch two people, each under one foot | Cracked square, dust |
| **THE ROOOOK!** | Reaches back over his head with both hands; a brass rook as tall as he is unfolds from squares into them. His mouth is the biggest thing in the frame | Slams it down on them like a stamp | Subtitle shakes. Low bell plus stone impact, Heavy shake, dust in a square, not a circle | The rook lies there for 2 s on its side. Teammates cannot use it, but it is something to jump over |
| **thrown** | Same pose, then a hammer throw turn | The rook flies end over end | Whoosh per turn. On a miss his line is "...oh no." and the `?` badge pops over him | Rolls 6 studs and breaks into squares |
| **En Passant** | A half turn past their shoulder, one hand trailing | Backhand from behind | Two diagonal lines show the capture. At the timed moment a thin brass flash on his fist (8 frames, also as a ring on the button) | He looks over his shoulder at them |
| **En Passant!!** | Gone; a violet outline where he was | He is on the other side already | `!!` badge, chord one step higher each time, FOV push. The third knocks down | Three outlines stay for 0.4 s: a triangle around the victim |
| **Counter-Gambit** | Arms wide, chin out, sheet dropped: come on then. He stands in a brass square | Catches the wrist | Colours drain for 6 frames, "You took it?!" | The dropped sheet floats down |
| **Gambit Accepted** | Coils under their arm | A rising kick, body in one line | `×` badge, upward streaks | He picks his sheet out of the air |
| **Takeback** | Any | Both palms out, everything he was doing runs backwards for 6 frames | Tape-rewind squeak, the pose really plays backwards | A tiny hourglass over the button |

**Awakened, Versus the World**

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Chat Storm** | Takes a breath and points with the whole arm | A stream of white and violet bubbles 9 studs wide and 34 long | Messages from our own list ("!!", "forced", "ROOK?", "book move", "gg", "no way"). Hundreds of soft pops becoming a roar | Loose bubbles drift up and burst |
| **THE ROOOOKS!** | One rook on each shoulder | The first is thrown flat, the second falls from the sky where the first one hit | A square shadow grows for 24 frames where it will land | Two rooks lying crossed |
| **Discovered Attack** | He sidesteps, bows, one arm presenting | A giant paper bishop was standing behind him and shoots down the line | One long diagonal of light, 60 studs; everything on it is cut out as a silhouette for 3 frames | The bishop's outline is left in the far wall as a hole of squares if it is breakable |
| **The Pin** | Winds up a whiteboard pointer like a javelin | Drives it through their shadow into the floor | The pin is brass, the line behind them lights up; metallic ring | The pin quivers until the status ends |

## Passive: Seen It Before

After the third use of the same skill on him he "has seen it": 40 % less damage and a longer parry against it until 12 s
pass without it. On screen: a small lesson card flips up beside him with a picture of the move and a tick. The attacker
sees the `?!` badge, so they know why it hurt less.

## Domain, scenes

Guess the Rating: rules in [CHARACTERS.md](../CHARACTERS.md#4-domains-in-play), staging in [scenes/gotham.md](../scenes/gotham.md).
During the domain every victim has their number over their head in clock type; it falls in steps like a scoreboard. Under 600 all the
windows show the same face-in-hands silhouette. At 300 he may use the finisher.

- **At 300** his next hit, whichever it is, becomes the reveal: "It's THREE HUNDRED?!", at least 25 damage, a rook topples onto the spot. Once per victim, and it never knocks anybody out: a rule may not end a fight on its own.
- **A miss** counts when the active frames are over and nobody was touched, not when a move is broken off early.

## Rules the code decides

- **En Passant** on somebody who has dashed a moment ago takes them "in passing": the first hit counts as a Stunner by itself. If nobody is there at all, he doesn't look back and is free sooner.
- **Pressing again** too early is as good as not pressing; the flash is the only moment.
- **Discovered Attack**: the line lies where he stood when he pressed and doesn't turn with him. Everybody sees it on the floor for its 18 frames.
- **THE ROOOOK!** costs 8 % of his health and gives it back when it lands, held or thrown. When it lands on somebody his whole chat writes at once, and the pieces on the boards nearby jump.

## Win, emotes, first words

- **Win pose:** closes an invisible laptop, points at the camera, then the hands go to the face because he saw the score.
- **Emotes:** Face in Hands (loop; his chat tries to comfort him: `Words.Comfort`), Whiteboard Lesson (a board unfolds, he draws one arrow and underlines it twice), Headset Throw
  (throws it, the cord brings it back into his neck), Read the Board (a sign that says ROOK; he taps it).

In his domain the wall of messages guesses the rating of whoever is in there (`Words.Guesses`).

## The evil coach

A second costume, earned with the title for catching 25 hits with Counter-Gambit: black jacket, red lining, slicked hair, a thin smile.
Only colours, a few parts of the costume and the words change (`Outfits.Evil` in his data): he says the opposite of what a coach would.
No number is different. An outfit replaces a line by what the character would otherwise have said, so a new line without an evil
version is simply said as it is.

## Playing him, playing against him

- **With him:** Fork keeps your count, so weave it in after the third punch. Save the Rook for people without a clock. Takeback a
  Rook that will miss; it costs a little eval and no cooldown.
- **Against him:** the Rook's arms go up for 18 frames: dash. The fork always lands two ahead and one across, so step
  the other way. Never swing into open arms.
- **Shift lock:** the fork's side follows A or D, otherwise the side nearer to the target. En Passant passes on the side you look towards.
