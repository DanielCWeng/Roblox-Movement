# The Pigeon

*It has already won.* There is an old saying: arguing with some people is like playing chess with a pigeon. It knocks over the pieces,
makes a mess of the board, and struts around as if it had won. This is that pigeon.

## Who it is

A town pigeon as tall as the others. It got onto a chess table once because there was bread on it, everybody left, and it has considered
itself undefeated since. It isn't stupid in its own eyes and it isn't trying to be funny: **it takes itself completely seriously**. That is
the whole joke, and it only works if nobody in the game winks.

- **It never speaks.** It says "Coo." The subtitle translates, far too long and very sure of itself. No sentence is unkind: it doesn't look
  down on anybody, it simply doesn't know that the others are playing.
- **What people should send each other clips of:** it eats a whole opening, mates by accident, stares at you, and walks off.
- **What we don't:** droppings (crumbs, feathers, and nothing beyond that), dirt, disease, a hurt animal. Nobody eats it, nobody kicks it
  for fun. It loses like all the others: as a wooden piece that tips over. It isn't a person, and it is a picture of no player.

## Look

| | |
|---|---|
| Body | Plump, grey-blue, a chest it is proud of. The arms are wings with three long quills at the end that work like a hand; a tail that opens like a fan; thin orange legs with real toes |
| Head | A round skull, a dark beak with a pale lump on it, one eye on each side. **One of the two is always on you**: the head turns until it is |
| Neck | Two rings, green and purple, with small bright scales on them |
| Props | A crown that is too small, on a little crooked (it isn't its own); a scrap of a score sheet stuck to its left foot; the score that only it keeps, on paper beside its head |
| Colours | Feather grey, pale grey, one orange (eyes, legs, celebrations), green and purple only on the neck; bread |
| Silhouette | A ball on two sticks with a crown. Nobody else is round |
| Awakened | The quills and the crown catch light, eight friends walk about at its feet |

The faces are its own (`Bird.show`, by `Face.Own`): lids, pupils and beak do what brows and a mouth do for the others. All eight are there.

## Body language

- **The head stays where it is.** The body walks, the head waits, and then catches up with a jerk: real pigeons do that to see sharply.
  Worked out from each pose (`Poses/Steady`), so it holds in walking, in sprinting, in the idle and in the Strut.
- **Idle:** small steps on the spot, looks at you with one eye, then the other. After six seconds it finds a crumb.
- **Dashes:** two beats of the wings, a hop to the side, a flutter backwards. **Second jump, Flap:** five quick beats; they carry about as
  far as they look.
- **M1:** 1 left wing, 2 right wing, 3 the beak (a frame earlier than one expects), 4 a jump with both feet. Uppercut: headfirst.
  Downslam: it sits down.
- **Block:** both wings closed in front of it, one eye over the edge. Parry: the chest comes out.

## Numbers

<!-- numbers -->
**108 health, walks 17, sprints 27.5, difficulty 2 of 5.** Frames at 60 per second.

M1 string (startup/active/recovery, damage): 11/3/10, 3 · 11/3/10, 3 · 10/3/12, 3 · 16/4/24, 5

| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |
|---|---|---|---|---|---|---|---|
| 1 | **Peck** `Peck` | 13 / 30 / 14 | 5 × 2 | stun 34, pushed 1.4 | block, guard 40 | 13 s | moves 11 |
| 2 | **Knock Them Over** `KnockThemOver` | 19 / 5 / 20 | 11 | down 50, 15 away, 5 up | block, guard 30 | 15 s | finisher |
| 3 | **A Mess on the Board** `Mess` | 16 / 4 / 14 | - | - | - | 18 s | - |
| 4 | **Take Off** `TakeOff` | 9 / 45 / 2 | - | - | - | 14 s | moves 10; finisher |
| R | **Strut** `Strut` | 5 / 45 / 6 | - | - | - | 13 s | i-frames 8 to 22 |
| awake 1 | **Everybody Eats** `EverybodyEats` | 18 / 48 / 18 | 6 × 2 + 7 | down 52, 16 away, 7 up | block, guard 54 | 14 s | finisher |
| awake 2 | **Every Last Piece** `EveryLastPiece` | 26 / 6 / 24 | 16 | down 56, 24 away, 9 up | breaks block | 17 s | finisher |
| awake 3 | **Bread** `Bread` | 17 / 3 / 16 | 5 | stun 32 | block, guard 15, no parry | 15 s | - |
| awake 4 | **The Sky Is Ours** `TheSky` | 10 / 47 / 2 | - | - | - | 15 s | moves 12; finisher |
| awake R | **Victory Lap** `VictoryLap` | 5 / 60 / 6 | 7 | stun 34, pushed 8 | block, guard 18 | 13 s | i-frames 8 to 34 |
| follow-up | **Take Off (down again)** `Swoop` | 7 / 45 / 20 | 11 | down 46, 11 away, 5 up | block, guard 30 | - | finisher |
| follow-up | **The Sky Is Ours (down again)** `TheSkyFalls` | 8 / 48 / 22 | 17 | down 54, 16 away, 9 up | block, guard 45 | - | finisher |

| Combo | Steps | Damage | Spare frames | Note |
|---|---|---|---|---|
| First one to learn | M1 > M1 > M1 > Peck > M1 > M1 > M1 > Knock Them Over | 39 | 8 | Start with three punches. The next skill stuns your opponent, so you can land three more and finish with the last skill. |
| Off the board | Peck > M1 > M1 > M1 > Knock Them Over | 30 | 8 | Knock Them Over knocks your opponent down, so you celebrate and do 15% more damage for 5 seconds. |
| Awakened | M1 > M1 > M1 > Everybody Eats | 28 | 9 | Your three punches stun your opponent long enough for the flock to arrive. It pecks them seven times. |
<!-- /numbers -->

## The moves

| Move | Wind-up (the tell) | Contact | Effects, sound, camera | Afterwards, and the answer |
|---|---|---|---|---|
| **Peck** | It leans back at frame 7 and looks at you with one eye: a star at the eye, a short coo | Five pecks, six frames apart | Long orange points that get higher in pitch, a feather or two | The string goes on where it was. Block: 13 frames are enough |
| **Knock Them Over** | One wing goes far back, it turns away from you for 19 frames | All the way round; whoever is close is thrown | Everything on boards within 60 studs falls over; three pieces fly on as shots, five beside a board | 20 frames open. Block it, or jump: the pieces fly low |
| **A Mess on the Board** | It shakes itself, three times, and more bread comes out each time | A patch 18 studs wide for 7 s, with a rim of toast. The first half second the crumbs still roll: nobody slips yet | Slices, crumbs, three feathers | Only whoever **sprints or dashes** over it sits down, once for each mess. Walk, or jump |
| **Take Off** | It ducks, both wings up: 9 frames | No hit on the way up | Feathers fall from where it was; a square on the floor where it would land | Comes down by itself after 45 frames at most. It can't stay up |
| **down again** | Turns over in the air, 7 frames, a line of light from beak to floor | Beak first along the line you look | A ring, crumbs, a star | Lands badly, 20 frames open. Step aside, or block towards where it lands: from near it comes down behind you |
| **Strut** (R) | Chest out, 5 frames | None. From frame 8 to 22 nothing touches it | Three-toed prints, slow steps, the head like a clockwork | If it gets past you and nobody has hit it by the end, it has won the argument: 16 damage's worth of meter. **Hit it after the blink** |

**Awakened, The Flock.** Four new skills with friends in them.

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards, and the answer |
|---|---|---|---|---|
| **Everybody Eats** | It points for 18 frames, the place gets a frame of light | Seven courses, then they all leave through whoever is there | Thirty birds hop from crumb to crumb and are gone again | It stands there and watches. Dash out to the side |
| **Every Last Piece** | Both wings open as wide as they go, 26 frames | A whole set: breaks a block, nine pieces fly on | Everything on boards within 90 studs falls | Its slowest one. Parry doesn't help, distance does |
| **Bread** | A roll from under the wing, 17 frames | A throw. Whoever it hits has crumbs on them, and after 0.7 s nine pigeons | They hang round them for 4 s and peck for 2 | **A dash shakes the crumbs off**, so does a hit on the Pigeon |
| **The Sky Is Ours** | The flock comes up under it | Down with all of them, 24 studs wide | A shadow on the floor the size of the blow | Can be blocked. 22 frames open |
| **Victory Lap** (R) | As Strut | Longer out of reach, and whoever stands in the way is walked over | Twelve friends in two rows, each one doing what it did a moment ago | Hit it from behind: they don't mind |

## Passive: It Has Won

Every knockdown is a point: "1–0", "2–0", on a scrap of paper beside its head. It celebrates by itself for five seconds, wings open, orange
paper, and hits 15 % harder. **One hit on it and the party is over.** The score starts again when it gets up from a K.O.; it never says who
the nought belongs to.

Fair, because the bonus is seen from far away and goes with one punch. And it is the reason to play it bravely: the knockdown pays only if
you go straight on.

## Domain: The Park

Everybody is as small as a pigeon. Old paving, a bench as high as a house, a man on it who has bread and time, a stone table with a
game nobody finished, and round the floor some hundred and eighty others.

1. **When it opens**, everybody takes 6 and one bread for every two opponents falls on somebody's head. A loaf over the head and an orange
   ring say who has it.
2. **The flock runs to whoever has the bread** and pecks for 2 every half a second. It is faster than walking and slower than sprinting, and gets a
   little faster as long as nobody passes the bread on.
3. **Hit somebody and it is theirs.** The Pigeon too: its friends are glad to see it and peck for half.
4. **The floor gets smaller**, 46 to 34 studs, because the crowd takes a step closer.

18 seconds. The answer to it is the thing itself: run in a circle and give the bread back. It is tag, and everybody has played tag.

## Finisher: The Only Move It Knows

A real position: White Kg1, Re1, pawns f2 g2 h2; Black Kg8, Qb2, Nc3, pawns a7 f7 g7 h7. Black is winning. There is a crumb by the rook.
It pecks, the rook slides to e8, and that is mate: the pawns are in the king's way and nobody can step between. It looks at you. It has no idea.
Then it leaves.

## Scenes

Staging in [scenes/pigeon.md](../scenes/pigeon.md). Signature cuts: *All thirty-two* (Every Last Piece), *Chest out* (after a parry), *Everything it
weighs* (last hit), *Somebody was standing there* (entrance), *Let the record show* (victory), *A historic victory* (defeat).

## Win, defeat, emotes, first words

- **Win:** wings out, up on its toes, once to every side of the park.
- **Defeat:** exactly the same. There is no difference that it knows of. After a lost duel a board next to it says PIGEON LOST. It looks at the board,
  looks at you, turns the board round, and it says PIGEON WON.
- **Emotes:** Steady (the head stays in one place, the rest goes for a walk round it); On the Egg (sits on a king until it hatches); The
  Contract (takes the paper off its foot, reads all of it, eats it); Speech (turns round and round and explains everything).
- **First words** with everybody, both ways, in `Meets`. It has something kind to say to each of them about bread.

## Sounds

Nothing was recorded or uploaded. All ids are free and public in Roblox's own library, by Pro Sound Effects (Roblox user 7462895450), found by
name in Roblox's public catalogue; the licence line for that library is in THIRD_PARTY.md. **Nobody has listened to them in the game yet.**

| What for | Name in the library | Id |
|---|---|---|
| Wings, short | Pigeon Wing Flaps | 9113444620, 9113444618 |
| A squeak when it is hit | Pigeon Squeaks | 9113444803 |
| The flock arrives, turns, leaves | flock surge | 9125739054 |
| One beat | single wing beat | 9120778367, 9120779837, 9120778936 |
| "Coo" | owl hoots, played twice as fast: they are deeper and cleaner than the real ones | 9117181540, 9117181875 |
| The air of the park | doves cooing | 9116146941 |
| Pecking | eating chips | 9114224859 |
| It swallows something | comic gulp | 9113859745 |
| The bounce off its chest | slide whistle | 9119197913 |

## Playing it, playing against it

- **With it:** 108 health, no hurry, one good knockdown. String, pecks, string, wing. While the paper is orange, go on. Lay the mess behind
  somebody who likes to run, not in front of them. Strut when they have just missed: that is when nobody can hit you.
- **Against it:** touch it once and the bonus is gone. Walk over crumbs. Look up when it takes off and step to the side: it can't turn on the
  last stretch. When it struts, count to three frames after the light on its chest goes, and hit it.
- **Shift lock:** Take Off, the dive and Strut follow the camera. Look at their feet when you come down.
- **Touch and gamepad:** nothing needs aiming except the dive and Bread, and both are generous.
