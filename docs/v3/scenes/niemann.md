# Niemann: scenes

Staging notes. Camera numbers and exact lengths are in `src/client/Characters/Niemann/Scenes.luau`; this page says what the viewer sees and hears. Rules for all scenes: [CUTSCENES.md](../CUTSCENES.md).

## Domain: All the Stars Aligned

**7.45 s full, 2.45 s short.** Colours: stage violet #181034, marquee gold #FFCE54, raspberry #BE4678, warm star white #FFF4D6.

- **Beat we borrow:** Idle Death Gamble (manga only so far): it opens almost instantly, tells you the rules, and then everybody is stuck watching a show that might make him unbeatable.
- **Our version:** No pachinko, no reels, no coins, no odds. A late-night tournament show with a rollercoaster running through the stars and four round lamps. He wins a round by landing two show moves; you win it by stopping him.
- **Everybody else sees:** A round tent in stripes of violet and gold, with a flag, bulbs along the edge and a marquee on four sides: "ROUND 1" and four lamps. The lamps are live, so people outside can follow the show. At the end it falls open like the petals of a flower.
- **The room afterwards:** a chequered stage floating among stars, a crown drawn on the floor, rows of seats, spotlights that follow him, and the results board (60 by 32 studs) at the far edge. In round 1 it shows the rules as if they were names on the table; from then on six names, his last. The clock runs in its headline. The coaster is the score everybody can read: the car stands higher the more show moves he has landed, goes over the top when he wins a round and rolls back when he loses one. Nobody can ride it.
- **Marks the server keeps (full / short):** the world changes 1.25 / 1.25, the guaranteed effect starts 4.2 / 2.05, everybody can move 6.65 / 2.05
- **Short version:** shot 1 (0.5 s), shot 2 (0.75 s), shot 4 (0.8 s), shot 8 (0.4 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 0.5 (wind-up) | Collar | From below, tilted. Chin up, half smile. One hand flicks the collar, on twos, with a gold smear; the lens jumps to his face with it. | Live map in violet evening light, out of focus. Gold dust, a gold edge on him. | A single finger snap. |  |
| 2 | 0.5 to 1.25 (wind-up) | Name plate | Two fingers flip the blank name plate on a tournament table, seen along its edge. When the other side comes up, WILD CARD, the lens is straight in front of it. | Dark background, one warm lamp. | Card flips: tk, tk, tk, slower and slower. | "Set the board." |
| 3 | 1.25 to 1.7 | Snap | Same pose, new world. No travelling, no tunnel: it is just there. **Two impact frames**, a poster of him: rays, a frame of light bulbs, ink on gold and then gold on ink. | Full colour from there on. | Band hit. Audience gasp. |  |
| 4 | 1.7 to 3.35 | The show | He opens his arms to the seats, seen from the floor; then a whip backwards over the whole stage. | Pull back over the victim: floating stage, results board, spotlights, a golden coaster track looping through a field of stars. This is the scale shot. | Brass and claps; a coaster car clatters past, left to right. | Title **ALL THE STARS ALIGNED** |
| 5 | 3.35 to 4.3 | The rules | Nobody. The rules land in the victim's head all at once; that is the only guaranteed hit and it does no damage. | Results board, from the floor and tilted, then a push into it; four round lamps under it, all dark. His name is last. | Host's voice too fast to follow (synthetic babble), then a ding. | "Four rounds. Stop him." |
| 6 | 4.3 to 5.5 | In the spotlight | From the floor: the podium lifts the victim a stud and bolts shut round their shoes. **Two impact frames**: a black figure in three cones of light; ink strokes on gold. Then from above: they try to hide behind their arms. | Half orbit; spotlights cross on them. | Applause for the victim. It is not kind. |  |
| 7 | 5.5 to 6.65 | No comment | Long lens, closer and closer: he leans to the microphone, takes a breath, says nothing, smiles, and pushes it over. | Board glows behind. | Audience goes quiet for the breath. Mic thud, feedback squeal starts and is cut. | "..." |
| 8 | 6.65 to 7.45 | Hand back | Everyone settles into fighting idle on their marks, 16 studs apart. | World stays as revealed. | Domain music drops on its first bar. |  |

## A round is decided: The Round (near miss)

**2.9 s full, 1.2 s short.** Colours: as the domain.

- **Beat we borrow:** The pachinko near-miss: two signs already match, a little story plays, it looks lost, then it isn't (or it really is).
- **Our version:** The coaster car climbs to the top and stops. Everybody waits to see which way it rolls.
- **Everybody else sees:** The marquee lamp for the round blinks, then turns red or green.
- **Short version:** shot 2 (0.5 s), shot 4 (0.7 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 0.5 | Contact | The second show move (or the block that stopped it), and it stands still. **Two impact frames**, as if somebody took photographs. | Stage lights cut to a single spot. Low, tilted. | Drum roll starts. |  |
| 2 | 0.5 to 1.5 | The climb | A cardboard cut-out of him rides the car, arms up. The car slows... slower... stops at the crest. | The track glows gold ahead of the car, goes dark behind it. The camera climbs with it and tilts back when it stands. | Chain lift clicks slow down with the car. Then nothing. |  |
| 3 | 1.5 to 2.05 | The board | Nothing before shot 4 says how it went: no sound, no headline. Names on the results board start to turn, letter by letter. | Red light. It looks lost. The camera falls towards the board. | Letter flaps. Crowd groans. |  |
| 4 | 2.05 to 2.9 | Red or green | He straightens his collar and doesn't look round; he already knows. A beat before the lamp turns he moves. Lost: a shrug. Won: a finger points up. **One impact frame**: his poster, gold if he won, violet if not. | The lamp settles, the headline says WON or LOST. | Lost: wet trumpet. Won: bell. | Won: "Still leading." Lost: "Warm-up." |

A round he loses is a scene of its own in code (`RoundLost`): the same shots, another figure and other words.

## Awakening: Still Leading

**4.8 s full, 1.5 s short.** Colours: black, then marquee gold.

- **Beat we borrow:** The jackpot: after it looked lost, the numbers line up, the barrier drops and a cheerful song starts; from now on he heals faster than you can hurt him.
- **Our version:** Three lost rounds and still first on the table. The stars join up into a crown.
- **Who is in it:** everybody inside, so that nobody stands in a frozen room.
- **Marks the server keeps (full / short):** everybody can move 4.4 / 1.2
- **After a round he has won** (`AwakeningEarly`, 3 s full, 1.5 s short): nothing looks lost, so it starts with shot 3, "One is enough." Marks: 1.9 / 0.55 and 2.6 / 1.2.
- **Everybody else sees:** The tent falls open like petals and gold paper flies out. His song plays in the world, fading over 80 studs.
- **Short version:** shot 3 (0.5 s), shot 4 (0.7 s), shot 6 (0.3 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 0.7 | Last lamp | Head down, hands on knees. | The last lamp goes red, the picture jolts, and everything else goes dark. | Power-down whine. Crowd starts to leave. |  |
| 2 | 0.7 to 1.5 | Alone | He doesn't move. Then the shoulders shift: he's laughing without a sound. **One impact frame**: only a thin raspberry line and two gold eyes. | Nearly black, one edge of raspberry light. | Silence. |  |
| 3 | 1.5 to 2.4 | Recount | No figures. | From the floor, tilted. The board clatters by itself: his name climbs row by row, last to first, and the lens rushes in with the last one. | Flaps faster and faster; one bell on the top row. | "Three lost. Still leading." |
| 4 | 2.4 to 3.55 | The stars line up | Back to us, from the floor, arms open under it; then very wide. | Stars slide into place, gold lines join them: a crown about a hundred studs wide. When it closes, **two impact frames**: the crown on his head, on ink, on gold. Stage lights all on. The blazer becomes a cape and the ring of bulbs lights up behind him. | The song's first bar, big. | Title **STILL LEADING** |
| 5 | 3.55 to 4.4 | Out | He walks out towards us, never looks back; from the grass, then up to his face. | An empty field in daylight. Behind him the tent, its sign says STILL LEADING, falls open petal by petal; the ones in front fall inwards, so that none crosses the picture. Gold paper. | Song carries on in the world. | "It speaks. I don't." (real names: "Speaks for itself.") |
| 6 | 4.4 to 4.8 | Hand back | He is already in his swagger walk. | Live map, gold rim light on him. | Song continues. |  |

## Finisher: Speaks for Itself

**3.95 s full, 1.95 s short.** Colours: violet, marquee gold.

- **Beat we borrow:** The swordsman turns his back; the cut only opens afterwards.
- **Our version:** One tiny tap, a walk away, and a dropped microphone.
- **Where it plays:** shots 1 to 4 on a dark stage with a velvet curtain and one light, for the two who are in it.
- **Everybody else sees:** It happens on the map, where they stand: the spotlight, the walk, the gold square. The drop is heard within 60 studs.
- **Marks the server keeps (full / short):** the damage lands 2.45 / 1.1
- **Short version:** shot 1 (0.35 s), shot 3 (0.4 s), shot 4 (0.9 s), shot 5 (0.3 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 0.5 | Tap | One finger pokes the victim's chest. **One impact frame** with nearly nothing in it: two figures on white and a small gold star. Then the lens is close, and still nothing has happened. | Spotlight snaps on them. | Boop. A single pizzicato note. |  |
| 2 | 0.5 to 1.4 | He goes | Turns round and walks at us, hands in pockets, seen from the floor. Jump cut to the victim, who checks: no wound. Puzzled. | Spotlight follows him, leaves the victim. | Slow footsteps. Audience holds its breath. |  |
| 3 | 1.4 to 2.1 | The mic | Arm out, fingers open, seen from below. | The microphone falls past him towards the lens in slow motion. | Air rushing past the microphone, heard from inside it. |  |
| 4 | 2.1 to 3.55 | Behind him | He stands close to the lens and doesn't look round. A small smile. | The microphone's thud, 0.08 s of nothing, and the hit happens far behind him: **three impact frames** (ink burst on ivory; gold on ink with the rings of a loudspeaker; a star on raspberry), gold ring, tiles, dust, victim thrown. | Thud = impact. Feedback squeal, cut. Crowd. | "It speaks. I don't." (real names: "Speaks for itself.") |
| 5 | 3.55 to 3.95 | Hand back | Picks up a new microphone from nowhere. | Live map. | Fight sound returns over 0.2 s. |  |

## Strike: Louder

**1.8 s.** A signature cut: plays only for the two people in it, when **Louder** goes off. Dark stage, one light. Colours: gold and raspberry on ink.

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 0.45 | Testing | Close from the side: one finger on somebody's chest. Nothing happens. | Dust in the light. | A breath. |  |
| 2 | 0.45 to 1.65 | Turn it up | He has turned his back to them and points up: louder. Behind him the victim is lifted off their feet. | Two towers of loudspeakers have been standing there all the time. Their cones draw in, 0.09 s of nothing, **three impact frames**; then they don't stop. | One thud for all of it. |  |
| 3 | 1.65 to 1.8 | Hand back |  | Live map. |  |  |

## Answer: Next question

**1.3 s.** When he parries (caster and attacker only). Colours: gold, ivory.

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.15 | Next question | The punch arrives on twos while he straightens his collar. The flick at the end of it happens to meet the fist. Then a shrug. | **Two impact frames**: photographs, with a star at the fist. Flashbulbs go off behind them. | One finger snap. | "Next question." |
| 2 | 1.15 to 1.3 | Hand back |  | Live map. |  |  |

## Last hit: Last act

**2.15 s.** The blow that ends a duel. Dark stage. Colours: raspberry velvet, gold.

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 0.95 | Last act | The last blow goes upwards: from the side, on twos, 0.1 s of nothing. The other one leaves the picture at the top. | **Three impact frames**, the camera is thrown to the other side. | Drum roll, thud. |  |
| 2 | 0.95 to 2 | Curtain | He bows. The one who lost is on the other side of it. | A velvet curtain slams shut from both sides behind him. Confetti, flashbulbs. | Applause. |  |
| 3 | 2 to 2.15 | Hand back |  | Live map. |  |  |

## Entrance: In person

**2.25 s.** Before a duel. Played by the duel mode.

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.25 | In person | A light comes on, on nobody. Another one, on nobody. And then he has been standing there all the time, arms open. | Dark stage. **Two impact frames**, his poster. Flashbulbs, confetti. | Click, click, band. | "You can start now." |
| 2 | 1.25 to 2.1 | The other one | Whip pan over his shoulder to the other one, small at the far end. |  | Ding. |  |
| 3 | 2.1 to 2.25 | Hand back |  | Live map. |  |  |

## Victory: No comment

**2.4 s.** After a duel he won. Played by the duel mode.

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.05 | Any comment | He leans to the microphone, breathes in, says nothing, and pushes it over. | Dark stage, flashbulbs in the back, out of focus. | A breath. Thud. | "..." |
| 2 | 1.05 to 2.25 | That is all | He walks out towards us. | **Two impact frames**: the crown. Confetti from both sides, flashbulbs. | Applause, band. |  |
| 3 | 2.25 to 2.4 | Hand back |  | Live map. |  |  |

## What was flat before 30-12, and what changed

Seen in the strips of 28-12: straight pushes from the front in one height, the figure in the middle; nothing shook, nothing was tilted. The stage itself was good.

| Scene, shot | What was flat | Now |
|---|---|---|
| Domain, Collar / Name plate | Both dead centre and level. | From below and along the edge; both end with a jump on the beat. |
| Domain, Snap | A still for a quarter of a second. | It is a poster, twice, before it is a place. |
| Domain, The show | One long even pull back. | From the floor; a whip; then slowly round the stage. |
| Domain, In the spotlight | An orbit at one height while the bolts did the work. | Low until they shut, two pictures, then from above. |
| Round, Contact | Two people leaning at each other for 0.3 s. | Taken as two photographs. |
| Round, Red or green | The lamp changed colour far behind him. | The answer fills the screen once. |
| Awakening, Alone | A dark still for 0.7 s. | The grin is a picture: two eyes in the dark. |
| Awakening, The stars line up | The crown was there when the lines had been drawn. | It closes with a blow, on his head. |
| Finisher, Tap | A star on a fingertip, level side view. | Nearly empty white, and then close, waiting. |
| Finisher, The mic | The microphone fell in the middle distance. | From below, it comes at the lens. |
| Finisher, Behind him | A gold star shape covered the victim. | A breath of silence, three pictures, then the throw in full view. |

## Notes on the cut

- **Dark stage:** the finisher and four of the cuts play in `World.Sets.Spot`, for the two who are in them. The camera cuts there and back.
- **Nothing about the man himself:** stage, press and microphones only. See [guardrails](../../guardrails.md).
