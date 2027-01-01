# Polgar: Crown Taker

*No quiet moves.* Attack without a pause, on two cords. The bigger the one in front of her, the harder she hits.

## Who she is

Learned chess at a kitchen table, beat grown-ups before she could see over it, and never found a reason to defend. Friendly, calm,
curious about you. She smiles before she attacks, because that is the part she likes. When you beat her she tells you what was good about
it and means it.

- **Lore we use** (all of it true):
  - 1988, twelve years old: 12½ points out of 13 for the team that won gold by half a point. *Twelve and a Half*, the score sheet, the last
    half point.
  - 1993: beat a former world champion in a match. *Giant Slayer.*
  - 1999: in what she calls her best game she played one move only for what it does to a mind. *Mind Game.*
  - 2002: the number one of the world put up a famous wall of a defence against her, and lost. *Wall Breaker.*
  - Two sisters who play as well; games without looking at the board; always the king, never the pawn.
- **What we don't:** her face; who she beat (in public mode nobody is named, and no line laughs at them); her family's private life; that
  she is a woman as a joke, a surprise or a reason for anything. She is here because she attacks.

## Look

| | |
|---|---|
| Clothes | White shirt, short brown leather jacket with a paper collar, dark trousers, laced boots with folded tops |
| Props | A long red scarf; two reels at the belt, cut like the foot of a chess piece, wound with red thread; two slim blades with a bishop's slit in them |
| Hair and face | Long auburn hair, tied back low, one strand loose; warm brown eyes with a sharp upper line; the smile |
| Colours | Red scarf and thread, brass for what she wins, ink; brown leather only on her |
| Silhouette | Slim, weight forward, two ends of a scarf behind her. They say how fast she is before anything else does |
| Awakened | The scarf half as long again and never still, brass light in the reels, thirteen small arcs round her feet that fill up with the score |

The mood of a fighter on cables is old and belongs to nobody; the gear is ours: chess reels at the belt, sewing thread for cords, no tanks,
no straps over the chest, no cloak, no emblem.

## Body language

- **Idle:** on the balls of her feet, blades low and open, a breath, then a look at your king.
- **Walk and sprint:** always leaning into the next step. Sprinting, both arms trail and the scarf lies flat in the air.
- **Dashes:** a short pull on a cord, low over the ground; sideways she turns round her own shoulder.
- **Second jump, Cord Hop:** she throws a short cord up, pulls once, lets it go.
- **M1:** 1 cut, 2 back, 3 across with a turn, 4 both blades together. Uppercut: both up. Downslam: both down, scarf over her head.
- **Block:** blades crossed. Parry: a cord snaps tight between her hands.

## Numbers

<!-- numbers -->
**95 health, walks 17.5, sprints 28, difficulty 4 of 5.** Frames at 60 per second.

M1 string (startup/active/recovery, damage): 10/3/10, 3 · 10/3/10, 3 · 11/3/12, 3 · 15/4/24, 4

| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |
|---|---|---|---|---|---|---|---|
| 1 | **No Quiet Moves** `NoQuietMoves` | 13 / 22 / 14 | 4 + 6 | stun 44 | block, guard 30 | 14 s | moves 27 |
| 2 | **Wall Breaker** `WallBreaker` | 26 / 26 / 20 | 12 | down 50, 20 away, 5 up | breaks block | 17 s | moves 46; finisher |
| 3 | **Hook** `Hook` | 9 / 4 / 16 | - | - | - | 13 s | - |
| 4 | **Mind Game** `MindGame` | 24 / 10 / 26 | 14 | down 48, 12 away, 5 up | block, guard 30 | 16 s | moves 9; finisher |
| R | **Off with the Crown** `CrownOff` | 14 / 16 / 18 | 3 + 6 | down 46, 10 away, 7 up | block, guard 30 | 10 s | moves 9; finisher |
| awake 1 | **Thirteen Rounds** `ThirteenRounds` | 15 / 54 / 16 | 6 × 2 + 8 | down 52, 18 away, 7 up | block, guard 60 | 13 s | i-frames 16 to 60; moves 32; finisher |
| awake 2 | **No Wall Holds** `EveryWall` | 24 / 38 / 20 | 14 | down 56, 26 away, 8 up | breaks block | 16 s | moves 72; finisher |
| awake 3 | **The Whole Street** `WholeStreet` | 14 / 20 / 16 | 5 + 10 | down 50, 12 away, 10 up | block, guard 45, no parry | 12 s | - |
| awake 4 | **Everything Is a Threat** `WebOfThreats` | 20 / 46 / 16 | 17 | stun 50 | can't block | 17 s | - |
| awake R | **All the Crowns** `CrownsOff` | 14 / 28 / 18 | 4 + 4 + 8 | down 52, 16 away, 9 up | block, guard 49 | 10 s | moves 14; finisher |
| follow-up | **Off with the Crown (from above)** `CrownFall` | 8 / 40 / 16 | 9 | down 46, 10 away, 5 up | block, guard 28 | - | finisher |
| follow-up | **All the Crowns (from above)** `CrownsFall` | 8 / 40 / 16 | 14 | down 52, 14 away, 7 up | block, guard 35 | - | finisher |
| follow-up | **Hook (to a wall)** `HookPull` | 4 / 22 / 2 | - | - | - | - | moves 40 |
| follow-up | **Hook (swing)** `HookSwing` | 1 / 150 / 1 | - | - | - | - | - |
| follow-up | **Hook (to them)** `HookZip` | 7 / 26 / 14 | 8 | stun 40 | block, guard 18 | - | moves 48 |

| Combo | Steps | Damage | Spare frames | Note |
|---|---|---|---|---|
| First one to learn | M1 > M1 > M1 > No Quiet Moves > M1 > M1 > M1 > Off with the Crown | 37 | 12 | Start with three punches. The next skill stuns your opponent, so you can land three more and finish with the last skill. |
| No quiet moves | No Quiet Moves > M1 > M1 > M1 > Off with the Crown | 28 | 12 | Walk around your opponent while you punch. Off with the Crown does 7 more damage if you hit them from behind. |
| From far away | Hook (to them) > M1 > M1 > M1 > M1 | 21 | 12 | Tap 3 to pull yourself to your opponent. Hold jump on the last punch to send them into the air, and then swing after them. |
| Awakened | M1 > M1 > M1 > Thirteen Rounds | 29 | 12 | All nine hits count, so this gives you about 5 of the 12½ points you need for your last blow. |
<!-- /numbers -->

## The moves

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **No Quiet Moves** | A flick of the wrist: the cord is out before she is. It leads to them, up or down as well; without anybody it is level | One cut as she arrives, one as she turns | Two long thin cuts that cross on them; the reel sings | Stands in range: your next punch goes on where the string was |
| **Wall Breaker** | Both cords shoot out to the left and right and go tight; she leans back into them for 26 frames | Shoulder first, both blades ahead | Dust along the way, bricks fly **away** from her, a ring at every wall | Slides, one hand on the ground |
| **Hook**, tapped | The marker sits on whom it will take | The cord is seen on its way to them; she arrives with a kick | Short bright line, a click when it holds | The string goes on |
| **Hook**, held | The marker sits on the wall, roof or branch | Swings as long as she holds, 150 frames at most | The cord hangs, tightens, hums with her speed; the scarf stands straight back | Let go and keep the speed; jump off for more height; dash; R |
| **Mind Game** | Looks exactly like a dive. **The tell:** both blades glint at frame 12, two bells, and her cord runs *past* you, to the ground behind you | If you block or dash: she is behind you and cuts | A cut from behind with a still picture of you looking the wrong way | If you stand still or walk, she lands in front of you, open for 26 frames, and says "Hm. Good." |
| **Off with the Crown** | Blades out, one turn on the toes | A round cut, then a second one that throws | From behind a paper crown flies off them, whoever they are | It falls to the ground with a small sound |
| **from above** | In the air she tips over | Spins down along the line of the camera | Red spiral, a cracked tile | The best end of a swing |

**Awakened, Twelve and a Half.** A score sheet at the edge of the screen; every hit is written down. A blow of 8 or more is a point, a
smaller one a half.

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Thirteen Rounds** | Six cords go off at once | She goes through them six times, from six sides | Between the cuts only the thread is seen; it stays in the air as a star | One throw |
| **No Wall Holds** | As Wall Breaker, brass in the cords | Longer, can turn, and ends in a blow all around | Everything in front of her opens | |
| **The Whole Street** | Cords to up to four people and the walls behind them | They come to her, and she turns once | A star of thread with her in the middle | Held: four swings in one jump |
| **Everything Is a Threat** | Lays a net of thread over the floor. It trembles for 40 frames and nobody is hurt | It closes on whoever moves, blocks or dashes in the last 9 frames | One low note while it lies, one sharp one when it shuts | Whoever stood still sees the threads fall |
| **All the Crowns** | As R, three turns | | Crowns fly off everybody who had their back to her | |

## Hook: how the swing works

- **Where it holds.** Anything solid of the map that isn't somebody and isn't see-through: walls, columns, roofs, bridges, lamp posts, trees.
  At least 9 studs over her, at most 62 away. To be pulled there (tap) it only has to be hip-high: never the floor. The marker shows the very point before the button is pressed: a small ring on people, a square
  on stone, nothing at all when there is nothing. The search is generous (`client/Control/Grip`): it looks along the camera first and then above
  it, so nobody has to aim at a cornice.
- **Over the open Board** four lamps hang for it: they are caught by looking roughly at one.
- **How it feels.** Long arcs with less gravity than usual, reeled in to 84 % of the length so that she never scrapes the ground, up to 66
  studs a second. The stick pushes. She turns with the travel, not with the camera.
- **What carries over.** Letting go keeps the speed. A jump on the cord adds height. A dash keeps up to nine tenths of it. R comes down along
  the camera.
- **Limits.** 2.5 seconds on one cord, two swings for each time off the ground (four awakened), then 4 s after landing. A miss costs 5 s
  instead of 13. Any hit cuts the cord.
- **Who decides.** Her own screen draws the swing at once; the server checks point, sight, length, time and number, and watches the speed.
  The roof over the map, its edge and closed places hold for her as for everybody: a cord doesn't open a way.
- **Against it.** The cord to a person takes 7 frames to leave and is visible all the way: block, or dash early.

## Passive: Giant Slayer

Every point of health you have more than she has makes her blows 0.4 % harder, up to 20 %. A small crown over your head says how much, on
her screen only. It never makes a blow weaker. The answer to it: don't let her stay behind; a fight at equal health is a fight without a passive.

## Domain: The Hall of Kings

A dark hall of tiles, seven giant kings in a ring, threads from crown to crown.

1. **Her:** a cord holds on every crown, as often as she likes (0.35 s in between).
2. **You:** the floor. You can dash, block, jump and hit as always. Shadows and threads show where she is.
3. **Every hit of hers fells a king**, never two within 0.8 s. The first one falls when the hall opens. Whoever took the blow takes 3 more.
   With every king the floor gets smaller, from 48 to 22 studs, and she has one crown less.
4. **A parry puts one up again**, with a voice of its own.
5. **The last one falls into the middle**: 9 damage to everybody who isn't blocking, a line on the floor tells where. Then the hall ends, even
   if there was time left. 14 s are the most.

So her best hits end her own domain sooner: she can go for a quick end or keep the kings and fly.

## At twelve and a half

The next No Quiet Moves, Hook or R (awakened: 1, 3 or R) that lands is the thirteenth round: a scene of its own, 38 damage, and the end if they
have no more than that. Then the sheet starts again at nothing. Both players see the sheet; the circle at her feet turns brass; that is the
moment to block, run or hit her first. It is gone with the awakening.

## Scenes

Staging in [scenes/polgar.md](../scenes/polgar.md).

## Win, emotes, first words

- **Win pose:** throws the end of the scarf over her shoulder and looks for the next one.
- **Emotes:** Scarf; Without Looking (five moves with the scarf over her eyes, then she looks: yes, all there); One Crown More (spins one on
  a finger, puts it on, takes it off again: not hers); Kitchen Table (sits down, and there is a chair for you).

## Playing her, playing against her

- **With her:** 95 health and no way of waiting. 1, two or three punches, R. Fly over, let go above them, R down. Use 4 on people who
  dash as soon as you move. Stay on their back.
- **Against her:** stand still when the blades ring twice. Watch the reel hand: the cord is there before she is. Hit her on the cord. Keep
  your back to a wall, and when she leans into two cords, step aside: the wall won't hold.
- **Shift lock:** the camera aims everything. Look up a little, hold 3, look where you want to go, let go at the bottom of the arc for
  distance and after it for height.
- **Touch and gamepad:** the same button. The marker shows what a tap or a hold will take, and it searches wider than with a mouse.
