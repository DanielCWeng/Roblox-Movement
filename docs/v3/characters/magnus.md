# Magnus: Bored King

*Is it my move? Fine.* The final boss, who would rather be somewhere else. Slow, heavy, hard to interrupt, and he takes things
away until there is nothing left to play with.

## Who he is

The best there is, and it has stopped being interesting. He arrives late, sits crooked, yawns at your attack and is right
anyway. No anger, no speeches. What makes him frightening is how little he does. When he finally sits up straight, everybody
in the room does too.

- **Lore we use:** winning small advantages for hours, slouching, playing the king up the board as a joke, a fist on the table
  after a lost game, jeans at an event with a dress code and the sentence "a matter of principle".
- **What we don't:** any game or event that touches an accusation, any interaction with Niemann beyond the fight
  itself (no first words, no special scene, no joke), his face, sponsors on the blazer.

## Look

| | |
|---|---|
| Clothes | Dark blazer over an open ivory shirt, plain blue jeans, brown shoes. The jeans are the point: they must read as jeans |
| Props | A captured black king in the right hand, turned between the fingers. Later the whole tower of them |
| Hair and face | **A big tousled wave** of light brown hair that rises from a side parting, darker and close at the sides; heavy brows, half-closed eyes, a square jaw. No glasses |
| Colours | Old ivory and dull gold on lacquer black. **No red** |
| Silhouette | The wave over the forehead, hands in pockets, weight on one leg, one shoulder lower. 8 % bigger than the rest |
| Awakened | He stands straight and the eyes are open. Over his head a thin crown, drawn as if with a ruler; it doesn't shine. Whoever stands within 14 studs of him sees the world go pale |

## Body language

- **Idle:** slouches, looks away, rolls the king over his knuckles. Looks at his watch.
- **Walk and sprint:** hands in pockets, always. Sprinting is a long, annoyed stride, still one hand in the pocket.
- **Dashes:** forward two huge steps and a shoulder; sideways he simply leans and is elsewhere; back one step, as if letting somebody pass.
- **M1:** one hand, the other stays in the pocket. 1 back of the hand, 2 palm, 3 the same palm again without looking, 4 one finger, a pause, and
  they fly. Uppercut: lifts them by the collar. Downslam: a flat hand from above.
- **Block:** raises the free forearm, looks at his nails. Parry: catches it between two fingers.

## Numbers

<!-- numbers -->
**110 health, walks 16, sprints 24, difficulty 2 of 5.** Frames at 60 per second.

M1 string (startup/active/recovery, damage): 14/3/10, 3 · 14/3/10, 4 · 15/3/12, 4 · 18/4/24, 5

| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |
|---|---|---|---|---|---|---|---|
| 1 | **Table Slam** `TableSlam` | 24 / 10 / 22 | 14 | down 52, 10 away, 6 up | block, guard 45, no parry | 13 s | finisher |
| 2 | **Trade** `Trade` | 16 / 4 / 22 | 10 | down 44, 6 away, 2 up | can't block | 15 s | moves 7; finisher |
| 3 | **King Walk** `KingWalk` | 20 / 24 / 20 | - | - | - | 18 s | armour 6 to 44 (2 hits); moves 46 |
| 4 | **Squeeze** `Squeeze` | 18 / 41 / 10 | 4 × 2.5 | stun 40 | block, guard 36 | 14 s | moves 10 |
| R | **Matter of Principle** `MatterOfPrinciple` | 6 / 120 / 6 | - | - | - | 12 s | armour 1 to 126 (3 hits) |
| awake 1 | **Every Table** `TableQuake` | 24 / 12 / 20 | 14 | down 58, 12 away, 9 up | block, guard 60, no parry | 15 s | finisher |
| awake 2 | **Simplify** `Simplify` | 22 / 20 / 16 | 12 | down 50, 8 away, 5 up | block, guard 50, no parry | 14 s | - |
| awake 3 | **Queen Trade** `QueenTrade` | 20 / 20 / 20 | 14 | down 58, 10 away, 3 up | can't block | 18 s | moves 42; finisher |
| awake 4 | **Zugzwang** `Zugzwang` | 26 / 4 / 16 | 4 | stun 10, Zugzwang | block, guard 20, no parry | 22 s | - |
| follow-up | **Trade (from above)** `DivingTrade` | 14 / 8 / 26 | 11 | down 48, slammed down | can't block | - | - |
| follow-up | **King Bump** `KingBump` | 3 / 46 / 18 | 4 + 4 + 7 | down 46, slammed down | can't block | - | moves 16; finisher |

| Combo | Steps | Damage | Spare frames | Note |
|---|---|---|---|---|
| First one to learn | M1 > M1 > M1 > Squeeze > M1 > M1 > M1 > Table Slam | 46 | 7 | Start with three punches. The next skill stuns your opponent, so you can land three more and finish with the last skill. |
| Small advantages | Squeeze > M1 > M1 > M1 > Table Slam | 35 | 7 | This combo gives you eight of the ten hits for Ten Threats. Hit your opponent twice more and their next skill fails. |
| Off the board | M1 > M1 > M1 > Trade | 21 | 13 | Trade is fast enough to hit right after your third punch, and it can't be blocked. |
<!-- /numbers -->

## The moves

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Table Slam** | A plain wooden table is suddenly in front of him. The fist goes up slowly | One fist. Everything on the table jumps | The shock runs out along the floor as squares tipping up and falling back, 26 studs; jump it. Low wood boom, then the pieces come down | The table lies there in two halves; "...sorry." |
| **Trade** | One long step, a hand reaches out, unhurried | Rests on their shoulder, and a square of marble rises under them; with the other he lifts something out of their chest: a small carved piece in their colour, on a gold thread that snaps | No impact flash: a soft click, `×` badge, and the piece falls over beside them. A block doesn't help | He pockets it. (Only awakened, in Simplify, does it cost them a skill) |
| **from above** | Falls feet first, bored | Lands standing on their back | Dust square, heavy thud | Steps off |
| **King Walk** | Hands in pockets, chin up, a small gold crown over him: 20 frames to see it | 46 studs in one go, straight, and two hits don't stop him. Whoever is in the way gets a shoulder, goes up on a square, and comes down with a king on top | Every step lays one marble square. Shoulder, tock, and then the heaviest knock he has | Doesn't look back |
| **Squeeze** | Steps up to them, one finger draws a line | Four tiny pushes, each one square further | Every push is a pair of small ivory arrows, a frame around them and a marble square that rises under it, each a little further and bigger, the last one gold; pitch goes down | They are held: he goes straight on with M1 |
| **Matter of Principle** | Plants both feet, arms crossed, chin down | Hits land and nothing happens | Each hit rings like a fingertip on glass; every beat draws a larger gold square around him, and a thin one stays at his height for each beat he has in hand | The next skill is visibly bigger |

**Awakened, Sits Up Straight**

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Every Table** | Four tables, one after the other, as a waiter sets them | Both fists; all four split together | The wave runs all round, 20 studs; jump it | Eight halves sink away |
| **Simplify** | Five small pieces stand on his open hand | He flicks them off, one after another, straight ahead | Each lands at full size on its own square with a click, each click higher, and falls over | Five feet of pieces on the ground |
| **Queen Trade** | Puts his own queen on the floor | He is across the board, lifts them by the collar, sets them down hard, exactly on a square | A gold square shows where they will land | Two queens lie there, his and theirs |
| **Zugzwang** | A chair and a chess clock are there; he sits down. Three ticks | A quiet square goes out 20 studs. Nothing else | For a moment there is little colour left. Around everybody inside stand eight arrows, and each one is blocked | Whoever attacks, dashes or blocks is hurt; whoever waits is not |

## Passive: Ten Threats

Hits on the same person set up tiny ivory pawns around their feet, one per hit. At ten the pawns take one step inwards and
the victim's next skill **misfires**: it slips out of their hands with a `?!`. A parry or a perfect dodge knows a way out and knocks them all over.
Awakened, every hit counts twice.

## Domain, scenes

The Endgame: rules in [CHARACTERS.md](../CHARACTERS.md#4-domains-in-play), staging in [scenes/magnus.md](../scenes/magnus.md). It is the only domain without a
dome: from outside you see a bare board spread over the ground and the tower of pieces across the whole map.

## Win, emotes, first words

- **Win pose:** already walking away; stops, comes back, straightens the fallen king, leaves again. It is played like an emote
  (`Emotes.Win`), because the king belongs to it; it is not sold and not in the wheel.
- **The Slam:** a table, a board in the middle of a game, and his fist. All pieces jump and fall, one king rolls on, half a second in
  which nobody breathes, then he stands that king up again: "...sorry." Pieces on every board within 90 studs jump along, the pigeons
  are in the air, and the cat of the study stares at the town (`Events.TableShook`). Table Slam and Every Table shake boards within 60 studs.
- **Yawn:** whoever stands within 14 studs yawns a moment later.
- **Board Game Night:** a children's board on a crate. He slides, thinks, and flips it.
- **Quiet, Please:** finger to the lips; bars of noise around him go flat.
- **King Shuffle:** for two, one step forward, one step back. Alone he does it with an ivory king.

## Decided while building

- **The wave** of Table Slam and Every Table starts 8 studs out (nobody can react to the fist itself) and runs at 120 studs a second.
  Whoever has their feet off the floor when it passes is safe. For players the server waits up to 0.25 s, so that a jump
  made in time on a slow line counts.
- **The tables are his**, not the map's: one is simply there, as if it had been all the time.
- **Skills are traded off in The Endgame and nowhere else.** Trade and Simplify only hurt: one idea per button.
- **King Walk** bumps by itself on the first one it meets within 6 studs; there is no second press. It is aimed when it starts and can't turn. It can't be blocked: step aside.
- **Threats** are hits, one for one. Squeeze, three punches and a slam are eight.
- **Awakened skills** wear armour for one hit, which still hurts in full. Punches don't.
- **Matter of Principle:** three beats of 40 frames. Each beat gives the next skill 2 damage and 15 % size, for five seconds, once.
- **Own chair** (`Chair.luau`): the shared one is as high as a bar stool. **Clothes and face** grow with him (`Costume.sizeOf`),
  because he is 8 % larger than what the shared builder expects.
- **Two of him:** the second one's pawns stand in a wider circle, and each counts his own threats.

## Playing him, playing against him

- **With him:** 1 for everybody in front of you, 2 when they hide behind a block, 3 to get there: it eats two hits on the way. 4 holds them for your punches.
  Principle eats three hits and makes the next slam 30 % larger.
- **Against him:** he is late, always. Jump the slam. When the crown appears, step out of the line: he can't turn. A hand that reaches out wants a dash, not a block.
  Throws don't work while he stands on principle, waiting does.
- **Shift lock:** King Walk goes where the camera looks when it starts, with 12 degrees of help towards whoever is there.
