# Witty: Knight Visitor

*A full piece down. Perfect.* The summoner. Weak hands, many helpers, and stronger the worse it looks for him.

## Who he is

A cheerful visitor from very far away who has fallen in love with this game, and above all with giving pieces away in it.
He thinks a sacrificed knight is a present. He greets you politely, he is delighted by everything you do to him, and his one
great friend is a king far too big for any board. Never sad, never sarcastic, never quite here.

- **Lore we use:** the opening in which a knight is given up early; a stream persona from space; screaming without sound; an
  enormous king as a mascot; losing pieces with joy.
- **What we don't:** his face, his channel art, or anybody else's body used as a puppet. The giant is a **chess king**, never a person.

## Look

| | |
|---|---|
| Clothes | Silver-blue space tracksuit with green piping and too many pockets; a paper lanyard that says VISITOR; big soft moon boots |
| Props | A headband with two white pawns on springs as antennae; a white knight under the left arm, stroked while he idles |
| Hair and face | Messy hair over the band, round delighted eyes, an open smile |
| Colours | Alien green on night blue, silver grey |
| Silhouette | Two bouncing antennae, thick boots, a horse head sticking out at the side. The bounciest of the six |
| Awakened | Standing in the shadow of the Big King; his eyes and the king's glow the same green |

## Body language

- **Idle:** weightless. Rises half a stud and sinks again, looking at things nobody else sees; waves at one of them.
- **Walk and sprint:** moon steps, arms a little out. Sprinting he leans back, the legs run ahead of him.
- **Dashes:** forward he is pulled by the knight; sideways a cartwheel without hands; back he floats off, waving.
- **M1:** the knight does the work. 1 butts with it, 2 a boot, 3 butts from the other side, 4 a two-handed throw from the hip that comes back to him.
  Uppercut: both rise on a green ring. Downslam: sits down on them.
- **Block:** hides behind the knight. Parry: the knight neighs.

## Numbers

<!-- numbers -->
**95 health, walks 17, sprints 27, difficulty 3 of 5.** Frames at 60 per second.

M1 string (startup/active/recovery, damage): 11/3/10, 3 · 11/3/10, 3 · 12/3/12, 4 · 15/4/24, 4

| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |
|---|---|---|---|---|---|---|---|
| 1 | **Pawn Storm** `PawnStorm` | 16 / 1 / 12 | 2 | Slowed | block, guard 5 | 17 s | - |
| 2 | **Alien Gambit** `AlienGambit` | 20 / 1 / 14 | 11 | down 46, 10 away, 6 up | block, guard 35, no parry | 15 s | finisher |
| 3 | **Tractor Beam** `TractorBeam` | 18 / 24 / 10 | 3 | stun 52 | block, guard 15, no parry | 14 s | - |
| 4 | **Loyal Knight** `LoyalKnight` | 14 / 1 / 10 | 4 + 4 + 8 | down 45, 10 away, 6 up | block, guard 54 | 20 s | - |
| R | **Bonjour** `Bonjour` | 6 / 72 / 8 | - | - | - | 10 s | - |
| awake 1 | **Stomp!** `BigStomp` | 26 / 6 / 6 | 16 | down 55, 10 away, 6 up | block, guard 60, no parry | 9 s | finisher |
| awake 2 | **Sweep!** `BigSweep` | 30 / 10 / 10 | 14 | down 50, 24 away, 6 up | block, guard 50, no parry | 12 s | - |
| awake 3 | **Throw Me!** `Catch` | 24 / 24 / 14 | 15 | down 50, 12 away, 5 up | block, guard 45 | 12 s | i-frames 10 to 24; finisher |
| awake 4 | **Castling** `Castling` | 8 / 1 / 8 | - | - | - | 8 s | i-frames 6 to 14 |
| follow-up | **Bonjour (behind you)** `ComeUp` | 1 / 1 / 8 | - | - | - | - | - |
| follow-up | **Martian Gambit** `MartianGambit` | 14 / 24 / 18 | 14 | down 52, 12 away, 9 up | breaks block, no parry | - | finisher |
| follow-up | **Ride the Knight** `RideTheKnight` | 2 / 26 / 10 | - | - | - | - | i-frames 3 to 12; finisher |
| follow-up | **Pawn Storm (from below)** `StormSurf` | 8 / 6 / 16 | 12 | down 46, 14 away, 7 up | block, guard 30 | - | moves 20 |

| Combo | Steps | Damage | Spare frames | Note |
|---|---|---|---|---|
| Come here | Tractor Beam > M1 > M1 > M1 > M1 | 17 | 7 | The only sure way from far away into a string. |
| Come back | M1 > M1 > M1 > Tractor Beam > M1 > M1 > M1 > M1 | 27 | 7 | The beam starts your count again. Close to the fifty-point rule when you are nearly down yourself. |
<!-- /numbers -->

## The moves

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Pawn Storm** | Blows a small horn made of a pawn | Six knee-high pawns with antennae run in a wedge, jump on ankles, hang on | Tiny feet on wood. Each pops into squares when hit: any M1 clears one | Survivors salute him and run home |
| **from below** | (inside the pool) bubbles rise | The pawns lift him out as a fountain | Green ring, splash of squares | He stands on their shoulders for a moment |
| **Alien Gambit** | Kisses the knight on the head and throws it like a paper plane | The ghost knight jumps in an L through the air, lands, looks at them, goes off | Three clicks speeding up, then a soft WHUMP and a green dome. From behind: `!!` | One horseshoe spinning on the floor |
| **Ride the Knight** | Grabs the tail | Sits backwards on it, one arm up | The camera swings low along the jump | A small hop off, bow |
| **Tractor Beam** | Points at the sky, then at them | A narrow green cone from above drags them on tiptoe towards him | Wavering tone going up; grass and dust lift in the beam | The mark fades: a crop circle the size of a plate |
| **Martian Gambit** | Both hands: beam in one, knight in the other | They are pulled into the jump | "Second idea!" Two effects cross in an X at the point of contact, FOV punch | A smoking L on the floor |
| **Loyal Knight** | Whistles, pats his leg | A waist-high ghost knight trots beside him; on order it charges, the third time it does not come back | Order 1 hoof kick, 2 head butt, 3 it looks back at him, bows, jumps | "Still... a good sacrifice." A small wreath of squares |
| **Bonjour** | Tips an invisible hat | Sinks into a flat pool of green light; only the antennae stick out and travel | Muffled underwater sound for him; the antennae are the tell for everybody else | Comes up behind someone, "Bonjour." |

**Awakened, The Big King.** A dark wooden king, 15 studs tall, brass cross, two green eyes. In the scene it is as tall as the sky; then it
squeezes itself down with a cork-pop to fit the board. It is a body in the world: 150 health, walks to where he points at 13
studs per second with a step every 0.55 s that everyone near feels. Small hits do less to it if you repeat them (25 %
less each time the same move hits, at most 60 %): use different moves. If it is destroyed the awakening ends. It does not like
its owner at its feet: 6 damage if he stands there.

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Stomp!** | The king rocks back on its rim | The base comes down | A round shadow grows for 26 frames; Heavy shake by distance; plates and glasses jump all over town | A ring of cracked squares, 3 s |
| **Sweep!** | Takes the cross off its head like a hat | One slow swing at knee height | Air bends in front of it; jump it | Puts the cross back on, crooked |
| **Throw Me!** | Bends down, he climbs into the hand | He flies, arms spread, screaming without sound | The silence is the joke: 20 frames with no sound, then the hit | He gets up first and is thrilled |
| **Castling** | Both turn to each other | They have swapped places | A clean double "tock" | Two squares glow where they stood |

## Passive: A Piece Down

Up to 25 % more damage the closer he is to nothing, full at a fifth of his health. The antennae show it: they stand up
straighter and glow. Things that belong to him go on when he is hit; that is his whole defence. Every knight that gives itself up adds a
wreath (at most three) under his health bar; in his domain they count towards the finisher.

## Domain, scenes

The Mothership: rules in [CHARACTERS.md](../CHARACTERS.md#4-domains-in-play), staging in [scenes/witty.md](../scenes/witty.md). Squares the
beam will cross glow 0.8 s before. Gravity is low only inside the beam.

## Win, emotes, first words

- **Win pose:** offers the knight to the loser with both hands, then to the camera. Nobody takes it. He is happy anyway.
- **Emotes:** Silent Scream (total silence within 10 studs for its two seconds, music included), Feed the Knight, Beam Me Up (hovers), A
  Present (holds out a knight; another player can take it with E and gets a small bow).

## Playing him, playing against him

- **With him:** never fight alone. Pawns first, then the beam while they shake them off. Loyal Knight's third order behind their back.
- **Against him:** he has nothing up close. Hit the pawns with one M1 each, dash sideways when he points up, watch for two antennae
  moving through the floor. Fight the Big King by mixing moves, or fight the small man under it.
- **Shift lock:** all aimed moves go to the middle of the screen; the ground marker shows the landing square before you let go.
