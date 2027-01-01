# Niemann: Wild Card

*Lost three in a row. Still first.* The showman. Everything he does is a number, and the audience decides how it went.

> Read [guardrails](../../guardrails.md), section 2, before touching this page. He is a confident young showman who lets his moves do the
> talking. Nothing in his kit, words, props or badges may hint at an accusation, at devices, or at gambling: no reels, coins, chips, dice or odds.

## Who he is

He enters like someone whose music is already playing. He answers no questions. He is loud with everything except his voice, and the more
people are against him the better his evening gets. Funny because he means it.

- **Lore we use:** a post-game interview of one sentence, walking off from questions, big fashion at the board, playing the crowd against
  him, winning the standings after losing games.
- **What we don't:** see the box above. No first words between him and Magnus, no shared scene, no item that could be read as a hint.

## Look

| | |
|---|---|
| Clothes | At rest a young player at the board, not a showman: a charcoal blazer with a breath of violet, an ivory shirt open to the third button, dark trousers. The show leaks out at the edges: raspberry on the cuffs and in the lining, the gold lanyard, brass tips on black boots. It comes out when he awakens |
| Props | A gold lanyard with a tournament pass: WILD CARD, and under it PLAYER until he draws a card (never dots or a question mark there: people read an accusation into them), folding demonstration boards, a stand microphone that is always where he needs it |
| Hair and face | **A mop of brown curls** that covers the ears and falls into his forehead, wide rather than round; low brows, half-lowered lids, a small sullen mouth, two days of stubble. No glasses |
| Colours | Marquee gold and raspberry on deep violet |
| Silhouette | The mop, wide collar, one hand out as if presenting something. The most open pose of them all |
| Awakened | Blazer over the shoulders like a cape, a ring of marquee bulbs behind him, gold rim light wherever he goes |

## Body language

- **Idle:** adjusts a cuff, checks who is watching, one shoulder forward. If nobody is within 40 studs he yawns and practises his bow.
- **Walk and sprint:** a runway walk, heel first. Sprinting is the entrance run, blazer flying.
- **Dashes:** forward a slide on his knees; sideways a full turn; back a moonwalk. A trail of square gold confetti.
- **M1:** 1 finger flick, 2 back of the hand, 3 a spin with the elbow, 4 a bow into a head butt. Uppercut: tosses an invisible hat. Downslam: a stage dive.
- **Block:** a folding board, held like a menu. Parry: snaps it shut, a flashbulb goes off.
- **What he adds by himself** (`Habits.luau`): the bored idle with its bow, the gold confetti of the dashes, the card over his head and in
  the lanyard. They are seen by everybody and need no message from the server.

## Numbers

<!-- numbers -->
**100 health, walks 17, sprints 27, difficulty 3 of 5.** Frames at 60 per second.

M1 string (startup/active/recovery, damage): 11/3/10, 3 · 11/3/10, 3 · 12/3/12, 4 · 15/4/24, 4

| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |
|---|---|---|---|---|---|---|---|
| 1 | **Flicked Pawn** `FlickedPawn` | 14 / 1 / 14 | 9 | stun 48, pushed 4 | block, guard 18, no parry | 10 s | - |
| 2 | **Folding Boards** `FoldingBoards` | 20 / 6 / 14 | 9 | stun 50 | block, guard 30, no parry | 13 s | - |
| 3 | **Speaks for Itself** `SpeaksForItself` | 22 / 4 / 16 | 11 | down 52, 16 away, 6 up | can't block | 13 s | finisher |
| 4 | **Grand Entrance** `GrandEntrance` | 14 / 14 / 18 | 11 | down 48, 18 away, 5 up | block, guard 35 | 14 s | moves 30; finisher |
| R | **No Comment** `NoComment` | 4 / 36 / 20 | - | - | - | 15 s | catches melee, projectile, summon |
| awake 1 | **Rapid Fire** `RapidPawns` | 12 / 25 / 10 | 5 × 2.6 | stun 34, pushed 2 | block, guard 60, no parry | 12 s | - |
| awake 2 | **Curtain Call** `CurtainCall` | 20 / 30 / 12 | 5 + 11 | down 54, 12 away, 9 up | block, guard 70, no parry | 14 s | - |
| awake 3 | **Louder** `Louder` | 20 / 4 / 14 | 16 | down 60, 20 away, 9 up | can't block | 14 s | finisher |
| awake 4 | **Rollercoaster** `Rollercoaster` | 24 / 32 / 14 | 15 | down 56, 20 away, 10 up | block, guard 60, no parry | 15 s | armour 20 to 56 (9 hits); moves 5; moves 0.5; moves 38; finisher |
| awake R | **Swagger** `Swagger` | 4 / 40 / 4 | - | - | - | 7 s | - |
| follow-up | **Mic Drop** `MicDrop` | 12 / 6 / 20 | 9 | down 46, 6 away, 5 up | block, guard 35 | - | - |
| follow-up | **Next Question** `NextQuestion` | 6 / 4 / 14 | 7 | down 44, 22 away, 4 up | can't block | - | i-frames 1 to 10 |

| Combo | Steps | Damage | Spare frames | Note |
|---|---|---|---|---|
| First one to learn | M1 > M1 > M1 > Grand Entrance | 21 | 12 | Land three punches, and then finish the combo with the skill. |
| Through the boards | Folding Boards > Grand Entrance | 20 | 4 | Stand about 20 studs away, hit your opponent with Folding Boards and kick through them with Grand Entrance. Together they do 27 damage. |
| Long distance | Flicked Pawn > Grand Entrance | 20 | 5 | Flick the pawn from more than 12 studs away so that it stuns your opponent. Then follow it with Grand Entrance. |
| Say it | M1 > M1 > M1 > Speaks for Itself | 21 | 5 | After the touch, don't attack until the hit comes. This gives you 3 more damage. |
<!-- /numbers -->

## The moves

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Flicked Pawn** | Pawn on the thumb, one eye closed | It flies in straight lines, off walls up to three times, +1.5 damage per bounce | On its first studs it leaves four square frames, so that he sees its way past his own back. A bright ping per bounce, each a bit higher | The pawn spins like a top |
| **Folding Boards** | Claps his hands over his head | Two demonstration boards stand up 25 studs out and shut on them | CLAP. Two halves of a square meet | Missed: they stand for 7 s. A pawn bounces off them at any angle, he bounces off them too |
| **Speaks for Itself** | Raises one finger, long enough to see | One tap on the chest. **Nothing happens.** He turns round and walks | 44 frames of silence, then the hit lands where they stand, `!!`. If he didn't attack in between: +3 | He is adjusting his cuff |
| **Mic Drop** (air) | Holds the microphone out | Lands with it | Feedback squeal, square dust. From high up much harder | The microphone rolls |
| **Grand Entrance** | Two steps back, points at the ground: there | A flying kick, 30 studs | Spotlight switches on where he lands. Through the boards they burst into gold squares: +7, breaks block | Holds the landing pose for 8 frames |
| **No Comment** | Holds a board up in front of him: it says "?" | Whatever hits it goes back | Camera-shutter noise. Shots return with his colour | The board now says "Next." |

**Awakened, Still Leading** (first G)

| Move | Wind-up | Contact | Effects, sound, camera | Afterwards |
|---|---|---|---|---|
| **Rapid Fire** | A hand full of pawns | Five in a fan, four bounces each | Pinball-like pings, no two alike | |
| **Curtain Call** | Pulls a rope that isn't there | Four boards make a box round them; the box bows and bursts upwards | Curtain swish, drum | Four boards lying open like petals |
| **Louder** | The finger again, and two speakers rise from the floor | The tap; then everybody within 14 studs gets it too | Bass drop of one note, square rings | The speakers sink with a whine |
| **Rollercoaster** | A bar comes down over his lap | The car from the show climbs 14 studs, stops, and runs 50 studs through whatever is there. The blow reaches down to the street, so nobody is safe under the hill | Chain clicks, a breath of silence, wheels | He steps out as it falls apart |
| **Swagger** (R) | Three steps with nowhere to be | | The next two skills wind up a quarter faster | Bulbs brighter |

**Details that are easy to get wrong**

- Boards that stand are solid for everybody, him too, and anybody can break them. Only his own kick goes through them.
- The blow after the tap follows the victim: wherever they are after the 44 frames, that is where it lands. It is lost if he is knocked out
  first. The silence is longer than the stun of the tap, so they can walk, and they know it is coming.
- Swagger counts for two moves, whatever they are, and is gone after 7 s at the latest.
- Two Wild Cards share nothing: boards, bounce bonus, cards and waiting blows all belong to the one who made them.

## Passive: Wild Card

When he appears and after every K.O. he draws a card: Big Entrance (10 % faster), Louder (10 % harder), Encore (cooldowns 15 % faster),
Thick Skin (12 more health), Comeback (1 health back per hit). All five come up once before any repeats, in an order the
server shuffles: variety, not luck. The card is stuck in his lanyard, everyone can read it: FAST, LOUD, AGAIN, TOUGH or BACK. After a
K.O. of his own he draws as well, and the order goes on where it was.

## Still Leading, and the show

G with a full bar awakens him where he stands, like everybody else: his scene, the bulbs behind him, and all five awakened moves on the
buttons. Until v3/domainfix the first G opened the show and the awakening was its prize. Daniel played it and thought the awakening was
broken: none of its moves ever turned up. So now the show is his domain, on the second G, and what it pays is *more* of the awakening.

- **Still Leading:** 30 seconds. He heals 1 a second, about a third of what one opponent takes from him on average (100
  health last 37 seconds in the simulated fights): it helps, it doesn't save him. Behind him glow twelve bulbs, and everybody sees them going out: 120 damage taken in
  total, whoever deals it, ends it early.
- **All the Stars Aligned:** four rounds of ten seconds. He wins one by landing **two different** skills. Somebody inside wins it by
  stopping two: block, parry, counter, or hit him out of the wind-up. Rules in [CHARACTERS.md](../CHARACTERS.md#4-domains-in-play),
  staging in [scenes/niemann.md](../scenes/niemann.md).
- **The clock stands still on his stage,** and so do the bulbs and the healing: what happens there decides about the show and nothing else.
- **He wins a round:** the show is over. 10 seconds more, 6 health a second instead of 1, all twelve bulbs lit again.
- **He loses all four:** 5 seconds more and 3 health a second. He always gets something; the enemies decide how much.
- A tap is no hit yet. The blow after it is. A blocked, parried, countered or interrupted skill is a stop; one that simply misses is
  neither, the clock already punishes it.
- His four cooldowns start fresh with every round, so each round can be won.
- If he knocks out everybody inside he has won. If they all left ("No audience."), if he is knocked out in his own show, or if the tent is
  broken from outside, nothing is paid and his own time goes on where it was.
- Nobody outside can hit him while the show runs, but everybody can follow it: the lamps on the tent are the real ones.

## Win, emotes, first words

- **Win pose:** a bow that is longer than the applause; one eye opens to check whether it is still going.
- **Emotes:** Is This On (tap, tap, and then he says nothing), Long Bow (the spotlight goes out before he is done), Autograph (signs the air;
  it flies to whoever is nearest within 14 studs and stays in their hand for 5 s), Collar Flick.
- **Portrait:** palm up beside his head as if presenting himself, the other hand at the lapel.

## Playing him, playing against him

- **With him:** stay at the length of a kick. Boards first, then through them. Awaken when somebody is near enough for the second G: a round won is worth
  more than the thirty seconds you start with. In the show use the two moves they aren't looking at.
- **Against him:** the finger means: get away or hit him now, not later. In his domain don't fight, **interrupt**. While he glows, two of you
  together get through 120 faster than he likes; alone, leave.
- **Shift lock:** boards appear where the middle of the screen meets the ground, at most 25 studs out. The pawn goes exactly to the reticle.
