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
| Hair and face | Side-swept light brown hair, half-closed eyes, one brow permanently up |
| Colours | Old ivory and dull gold on lacquer black. **No red** |
| Silhouette | Hands in pockets, weight on one leg, one shoulder lower. 8 % bigger than the rest |
| Awakened | Nothing glows. He stands straight, the blazer is buttoned, the eyes are open. The tint of the world around him goes cold |

## Body language

- **Idle:** slouches, looks away, rolls the king over his knuckles. Looks at his watch.
- **Walk and sprint:** hands in pockets, always. Sprinting is a long, annoyed stride, still one hand in the pocket.
- **Dashes:** forward two huge steps and a shoulder; sideways he simply leans and is elsewhere; back one step, as if letting somebody pass.
- **M1:** one hand, the other stays in the pocket. 1 back of the hand, 2 palm, 3 the same palm again without looking, 4 a push with one finger that
  sends them flying. Uppercut: lifts them by the collar. Downslam: a flat hand from above.
- **Block:** raises the free forearm, looks at his nails. Parry: catches it between two fingers.

## Numbers

<!-- numbers -->
**110 health, walks 16, sprints 24, difficulty 2 of 5.** Frames at 60 per second.

M1 string (startup/active/recovery, damage): 14/3/10, 3 · 14/3/10, 4 · 15/3/12, 4 · 18/4/24, 5

| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |
|---|---|---|---|---|---|---|---|
| 1 | **Table Slam** `TableSlam` | 24 / 10 / 22 | 14 | down 52, 10 away, 6 up | block, guard 45, no parry | 15 s | finisher |
| 2 | **Trade** `Trade` | 22 / 4 / 24 | 10 | down 44, 6 away, 2 up, Traded | can't block | 16 s | finisher |
| 3 | **King Walk** `KingWalk` | 10 / 100 / 18 | - | - | - | 18 s | armour 6 to 110 (4 hits) |
| 4 | **Squeeze** `Squeeze` | 18 / 41 / 10 | 4 × 2 | stun 40 | block, guard 36 | 14 s | moves 10 |
| R | **Matter of Principle** `MatterOfPrinciple` | 6 / 120 / 6 | - | - | - | 12 s | armour 1 to 126 (3 hits) |
| awake 1 | **Every Table** `TableQuake` | 24 / 12 / 20 | 18 | down 58, 12 away, 9 up | block, guard 60, no parry | 13 s | finisher |
| awake 2 | **Simplify** `Simplify` | 22 / 20 / 16 | 16 | down 50, 8 away, 5 up, Traded | block, guard 50, no parry | 12 s | - |
| awake 3 | **Queen Trade** `QueenTrade` | 20 / 20 / 20 | 20 | down 58, 10 away, 3 up | can't block | 15 s | moves 42; finisher |
| awake 4 | **Zugzwang** `Zugzwang` | 26 / 4 / 16 | 4 | stun 10, Zugzwang | block, guard 20, no parry | 18 s | - |
| follow-up | **Trade (from above)** `DivingTrade` | 14 / 8 / 26 | 11 | down 48, slammed down | can't block | - | - |
| follow-up | **King Bump** `KingBump` | 6 / 4 / 20 | 12 | down 48, 20 away, 4 up | block, guard 40 | - | finisher |

| Combo | Steps | Damage | Spare frames | Note |
|---|---|---|---|---|
| Small advantages | Squeeze > M1 > M1 > M1 > Table Slam | 33 | 7 | Ten threats on the way: their next skill slips. |
| Off the board | M1 > M1 > M1 > Trade | 21 | 9 | Less damage, but the skill they needed is gone for five seconds. |
<!-- /numbers -->

## The moves

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Table Slam** | A plain wooden table is suddenly in front of him. The fist goes up slowly | One fist. Everything on the table jumps | The shock runs out along the floor as squares tipping up and falling back, 26 studs; jump it. Low wood boom, then glasses | The table is split; "...sorry." |
| **Trade** | A hand reaches out, unhurried | Rests on their shoulder; with the other he lifts something out of their chest: a small carved piece, their skill | No impact flash: a soft click, `×` badge, the slot on their HUD drops into a box | He pockets it. After 5 s it hops back |
| **from above** | Falls feet first, bored | Lands standing on their back | Dust square, heavy thud | Steps off |
| **King Walk** | Hands in pockets, chin up, a small crown of light over him with four points | Walks at them through four hits; each hit puts out one point of the crown | Slow footsteps with a waltz under them. Bump: chest to chest, they fly | Doesn't look back |
| **Squeeze** | One finger draws a line towards them | Four tiny pushes, each one square further | Every push is a small ivory arrow; pitch goes down | Their guard hangs lower |
| **Matter of Principle** | Plants both feet, folds his arms | Hits land and nothing happens | Each hit rings like a fingertip on glass; a brass line round his outline gets thicker per beat | The next skill is visibly bigger |

**Awakened, Sits Up Straight**

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Every Table** | Both fists this time | Tables stand up in all four directions and split together | A square wave all round, one beat of silence before | Four halves rocking |
| **Simplify** | Lines five small pieces up in the air | He flicks them off, one after another, straight ahead | Five clicks, each cuts a slice of the picture to grey for two frames | Five bases on the ground |
| **Queen Trade** | Puts his own queen on the floor | He is across the board, lifts them by the collar, sets them down hard, exactly on a square | Camera goes low as he lifts | Two queens lying side by side |
| **Zugzwang** | Takes his hand off, leans back, waits | A quiet ring goes out 20 studs. Nothing else | Everything around goes a shade darker; a clock ticks for the ones inside | Whoever acts gets a `??` and a sting |

## Passive: Ten Threats

Hits on the same person set up tiny ivory pawns around their feet, one per hit. At ten the pawns take one step inwards and
the victim's next skill **misfires**: it slips out of their hands with a `?!`. A parry or a perfect dodge knows a way out and knocks them all over.
Awakened, every hit counts twice.

## Domain, scenes

The Endgame: rules in [CHARACTERS.md](../CHARACTERS.md#4-domains-in-play), staging in [scenes/magnus.md](../scenes/magnus.md). It is the only domain without a
dome: from outside you see a bare board spread over the ground and the tower of pieces across the whole map.

## Win, emotes, first words

- **Win pose:** already walking away; stops, comes back, straightens the fallen king, leaves again.
- **Emotes:** Yawn (whoever stands near yawns too), Board Game Night (loses at a children's game and flips it), Quiet Please, King Shuffle
  (for two: one step forward, one step back, until one of them laughs).

## Playing him, playing against him

- **With him:** you will not catch anybody. Make them come: King Walk eats four hits, Principle eats three and makes the next slam 30 %
  larger. Trade the skill they need, not the one they have just used.
- **Against him:** he is late, always. Jump the slam, dash when the crown appears, keep moving so that the ten threats
  run out. Throws don't work while he stands on principle, waiting does.
- **Shift lock:** King Walk turns at 90 degrees per second with the camera; circle him close and he can't follow.
