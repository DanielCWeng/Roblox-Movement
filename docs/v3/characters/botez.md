# Botez: Queen Sisters

*Oh no. My queen.* Two sisters, one player. The whole character is one question: who is out, and when do you clap.

## Who they are

A tag team that has never agreed on anything except that they are better than you. The big one plans, the little one is already
there. Loud, quick, bickering the whole time, never sorry. When something goes wrong it was the other one.

- **Lore we use** (each checked in two sources, 31-12-2026):
  - The two have streamed chess together for years, and losing the queen by accident and calling it a gambit is a joke the whole chess
    world knows by their name. *The Gambit; "Oh no. My queen."*
  - The younger one makes music and plays as a DJ since 2023. *Sound Check, The Drop, On the Beat.*
  - The younger one fought at a chess boxing event in Los Angeles in December 2022. *Round One, Gloves On.*
  - The elder one plays cards as seriously as chess. *Card Trick, The Bluff, Everything.*
- **What we don't:** faces; anything private; money of any kind; who beat whom; that two women play chess as a joke or a reason for
  anything. In public mode nobody is named and nobody else is meant.
- **Cards, but no gambling.** Their cards have a tower, a horse or a crown on them and nothing else: no suits, no numbers, no chips, no
  stakes, nothing to win or lose but the fight, and nothing in the kit is random. See [guardrails](../../guardrails.md).

## Look

| | Little Sis | Big Sis |
|---|---|---|
| Clothes | Pink hoodie, light grey joggers, white trainers with pink soles | Teal jacket over a white shirt, dark blue jeans, white trainers |
| Hair | Two brown braids with teal bands, fair strands in front | Long, nearly black, one heavy wave over the shoulder and one down the back, a dark band |
| The one thing | A big headset | A card, always |
| Silhouette | Low, wide, two braids and two ear cups | Tall, side on, one hand at her hip, one long mass of hair |
| On the back | An equaliser of three bars that is a crown | The same sign in pink |
| Colours | Pink, with a little teal | Teal, with a little pink |

Each wears a bit of the other one's colour: that is how you see that they belong together.
Effects follow the same rule. **Bars that jump** are hers, the little one's; **cards** are hers, the big one's; **a double ring, pink and
teal,** is both, and always means that somebody is about to stand somewhere else.

## Body language

- **Little Sis:** two bounces to a beat, fists at her chin, every eighth one she nods. Runs all elbows. Dashes low.
- **Big Sis:** hardly moves, looks at her card, looks at you, as if somebody were still explaining the rules to her. Long steps.
- **Second jump, Leg Up:** the other one is suddenly underneath, two hands under her foot, throws her up and falls away.
- **M1:** the little one boxes: jab, cross, hook, uppercut. The big one kicks: low, side, heel, and one from above. A step farther out, and slower.
- **Block:** both gloves up; or one arm with the cards fanned. Parry: slaps the fist away; or waves it off.
- **The one who rests** walks behind whoever you are fighting, never in the way. Nobody can hit her and she blocks nobody.

## Numbers

<!-- numbers -->
**100 health, walks 17, sprints 27, difficulty 4 of 5.** Frames at 60 per second.

M1 string (startup/active/recovery, damage): 11/3/10, 3 · 11/3/10, 3 · 12/3/12, 4 · 15/4/24, 4

| Button | Move | Startup / active / recovery | Damage | On hit | Defence | Cooldown | Also |
|---|---|---|---|---|---|---|---|
| 1 | **Sound Check** `SoundCheck` | 16 / 34 / 12 | 3 + 3 + 5 | stun 34, pushed 6 | block, guard 35, no parry | 11 s | - |
| 2 | **The Drop** `TheDrop` | 36 / 6 / 26 | 13 | down 58, 5 away, 14 up | can't block | 18 s | finisher |
| 3 | **Round One** `RoundOne` | 14 / 24 / 15 | 3 + 3 + 6 | down 46, 12 away, 5 up | block, guard 40 | 12 s | i-frames 3 to 11; moves 14; moves 2.4; finisher |
| 4 | **The Gambit** `Gambit` | 34 / 2 / 28 | 21 | down 64, 26 away, 9 up | block, guard 70, no parry | 22 s | finisher |
| Big Sis 1 | **Card Trick** `CardTrick` | 13 / 6 / 13 | 1 (12 in all) | stun 14 | block, guard 3, no parry | 11 s | - |
| Big Sis 2 | **The Bluff** `TheBluff` | 40 / 8 / 20 | 13 | down 52, 16 away, 6 up | block, guard 30, no parry | 15 s | moves 10; finisher |
| Big Sis 3 | **Everything** `EveryCard` | 24 / 8 / 26 | 9 | down 54, 18 away, 6 up | block, guard 35 | 16 s | moves 11; finisher |
| R | **Clap** `Clap` | 4 / 9 / 3 | - | - | - | 5 s | - |
| awake 1 | **From Both Sides** `BothSides` | 22 / 26 / 16 | 4 + 4 + 7 | down 52, 8 away, 12 up | block, guard 60 | 13 s | moves 24; finisher |
| awake 2 | **Catch Her!** `CatchHer` | 22 / 10 / 14 | 11 | stun 50 | block, guard 35, no parry | 12 s | finisher |
| awake 3 | **Remix** `Remix` | 26 / 30 / 14 | 4 | stun 20 | can't block | 17 s | - |
| awake 4 | **Double Gambit** `DoubleGambit` | 34 / 26 / 22 | 15 + 15 | down 60, 24 away, 9 up | block, guard 100, no parry | 19 s | finisher |
| awake R | **Your Turn** `YourTurn` | 4 / 9 / 3 | - | - | - | 2.4 s | - |
| follow-up | **The Bluff (the other one)** `BluffOther` | 40 / 8 / 20 | - | - | - | - | - |
| follow-up | **Clap (with them)** `ClapOther` | 34 / 2 / 9 | - | - | - | - | - |

| Combo | Steps | Damage | Spare frames | Note |
|---|---|---|---|---|
| First one to learn | M1 > M1 > M1 > Sound Check > M1 > M1 > M1 > Round One | 43 | 7 | Three punches, a skill that holds them, three more, and the skill that ends it. |
| In time | Sound Check > M1 > M1 > M1 > Round One | 33 | 7 | The waves come a beat apart, and so can your punches: watch the ring at her feet. |
| Change places | M1 > M1 > M1 > Clap > Everything | 19 | 7 | Clap the moment the third punch lands. She comes in from the other side. |
| Both of us | Catch Her! > M1 > M1 > M1 > From Both Sides | 36 | 5 | Every hit by the other one of the two lights a lamp. |
<!-- /numbers -->

M1s of Little Sis: one frame less wind-up, reach 7.5, guard 9. Of Big Sis: reach 9.1, guard 12.

## The clap

R is the heart of them.

- **Tapped:** one clap, 10 frames, and the other one stands there. No gap in the string: the next punch is hers. It cuts into your own
  blow the moment that blow has landed, so "her last punch, clap, my first kick" is one combo. The skills that belong to the one who left
  go on counting down while she rests. Nobody heals, nothing is refilled.
- **Held, 9 frames:** the clap is for *them*. A double ring closes round your feet and round theirs for 34 frames; then you two have
  changed places, and you both look at each other. Up to 46 studs. **The answer:** a dodge as the ring shuts. On their screen it shuts earlier by
  their ping, so that the picture is right at 200 ms, too. Then nobody goes anywhere and her clap is gone for 12 s.
- **In time:** a clap as the ring at her feet shuts costs 2.5 s instead of 5.

What it is for: getting out of a corner by putting them into it; pulling somebody off a friend; being where their queen was going to land.

## On the Beat

A ring round her feet closes twice a second, 120 to the minute. It is drawn on her own screen ahead by half her ping, so that what she sees
is what the server counts. The little one's punches, Sound Check and Round One do a quarter more (3 at most) and hold 6 frames longer when
they land within 5 frames of it. A clap starts the beat anew: whoever claps well always has it. **Together:** the big one's cards go off on that beat.

## The moves

| Move | Wind-up | Contact | Effects, sound, camera | The answer |
|---|---|---|---|---|
| **Sound Check** | Her decks unfold in front of her, one hand at the headset | Three waves, a quarter of a second apart | Arches of bars that fly; each one a drum | Block, or go round: they fly straight |
| **The Drop** | Everything goes quiet: the ring opens as far as it will reach, bars in it sink to nothing, 36 frames | The bass. Everybody on the floor in it flies up | Bars shoot up all round; the picture drops with them | Be in the air. A block doesn't help |
| **Round One** | Slips low under your punch, untouchable for 9 frames | Left, right, hook | Gloves' stars, short and dry | Block; hit her after the hook |
| **Card Trick** | Draws from the other shoulder | Three cards that stick where they hit, body or wall | They blink with the beat, twice, and go off together | Block as they go off; or don't stand by the wall |
| **The Bluff** | A sign goes up over her, as big as she is: **tower** or **horse** | Tower: a blow you can block. Horse: she takes hold of whoever just stands there | The sign; the corner of her mouth for 12 frames when it lies | **Tower: block. Horse: step in.** Called right, she stands open for 54 frames |
| **Everything** | All her cards at once in both hands. They glow the brighter, the less health she has | One blow, 9 to 22 | A wall of cards | Block, dash. After it she is open, and the extra is gone until she falls |
| **The Gambit** | Both hold a queen of nine studs over their heads for 34 frames | The hardest blow in the game that isn't a scene | She turns as she flies; the ground jumps | Step aside. Then she is **yours**: hold the button at her and throw her back, once |

**Your sign.** Press The Bluff with the stick pulled back and the sign is the horse; otherwise the tower. Press it a second time before frame
32 and she plays the one that isn't shown. So the liar decides late, and whoever watches her face has 8 frames more.

**Awakened, Both of Us.** Two figures, one of them steered.

| Move | What happens | The answer |
|---|---|---|
| **From Both Sides** | One from the front, one from behind, then both together | A block holds one side. Get out before frame 22 |
| **Catch Her!** | Throws her sister. She lands on her feet beside you and stays there | Block or step aside |
| **Remix** | Four rings over the floor in time, cards riding on them | Jump, four times |
| **Double Gambit** | A queen each, from two places | Both can come back |
| **Your Turn** | R: now you are the other one, there where she stands. Held: as before | |

- **The other one fights along.** One plain blow every 2.6 s with a wind-up of 28 frames, a kick from near, a card from afar. Nothing she
  does alone ends a string or knocks anybody down.
- **Two bars.** Over each of them is a small bar of 32. A blow on the one you steer costs their health nearly all of it (95 %), a blow on the other one half. At nothing she sits down for 6 s, a
  countdown over her, and the other one gets her up with 60 %. If the one you steer goes down, you are the other one from now on. **If both are down, the awakening is over.**
- **Perfect turns.** Eight lamps. Each blow that comes from the *other* sister than the last one lights a lamp. With all eight lit, the next
  big hit is **Perfect Turns**: one throws them up, the other is already there, and the last one is for both. 34 damage. Both players see the lamps.

## Domain: We Are Live

A stage in the middle of the dark, lamps in a ring over it, screens all round and a wall of messages.

1. **The first wave** of messages goes over the floor when it opens: 8 for everybody who isn't blocking.
2. **Every 6 s the chat votes** between two rules, shown on three walls with the bars moving while they vote. The left one helps the sisters,
   the right one the guests. The rule holds for as long as the next vote runs. The same rule for everybody, seen by everybody.
3. **Every hit is a vote** for whoever landed it: 30 of the 100 the chat starts with. A draw goes left; it's their channel.

| Vote | Left | Right |
|---|---|---|
| 1 | **Encore:** the sisters' punches a quarter harder | **Guest star:** everything the guests do a quarter harder |
| 2 | **Freeze dance:** twice the music stops, with a warning of 0.8 s. Whoever moves then gets 7 | **Fast forward:** the guests run a third faster |
| 3 | **Spot on:** a light follows the guests, slower than they run; hits in it count for a third more | **Tea break:** the guests get 2 health a second |

The chat is written by us, says nothing about anybody, and has no names, no logos and no colours of any platform.

## Scenes

Staging in [scenes/botez.md](../scenes/botez.md).

## Win, defeat, emotes, first words

- **Win pose:** both, arms crossed, back to back; then each points at herself. "I did that." "No, I did."
- **Defeat:** the little one sits on the floor, the big one stands beside her, and each points at the other. Behind them the queen thinks about it and falls over.
- **Emotes:** Your Fault (they argue for as long as you let them); Gloves On (the little one laces up, the big one folds her arms until the cross);
  High Five (on the third try); Lost Queen (both look for her. She stands behind them).
- **First words** with everybody, both ways, in the data.

## Playing them, playing against them

- **With them:** Little Sis to get in, Big Sis to keep them out. Start with 1 or three punches, clap in time, finish with hers. Never throw the
  queen at somebody who is looking at you, unless you want her back. Under a third of your health, clap to the big one: Everything is the reason.
- **Against them:** count the claps: 5 s, 12 after a big one. Walk up to the horse, block the tower, and if she has lied to you twice watch her
  mouth. The big one hates it when you stand close; the little one when you don't. Awakened: always the same sister, until she sits.
- **Touch and gamepad:** the same buttons; the horse is the stick pulled back.
