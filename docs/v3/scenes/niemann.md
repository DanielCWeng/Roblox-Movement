# Niemann: scenes

Staging notes. Camera numbers and exact lengths are in `src/client/Characters/Niemann/Scenes.luau`; this page says what the viewer sees and hears. Rules for all scenes: [CUTSCENES.md](../CUTSCENES.md).

## Domain: All the Stars Aligned

**6.55 s full, 2.45 s short.** Colours: stage violet #181034, marquee gold #FFCE54, raspberry #BE4678, warm star white #FFF4D6.

- **Beat we borrow:** Idle Death Gamble (manga only so far): it opens almost instantly, tells you the rules, and then everybody is stuck watching a show that might make him unbeatable.
- **Our version:** No pachinko, no reels, no coins, no odds. A late-night tournament show with a rollercoaster running through the stars and four round lamps. He wins a round by landing two show moves; you win it by stopping him.
- **Everybody else sees:** A round tent in stripes of violet and gold, with a flag, bulbs along the edge and a marquee on four sides: "ROUND 1" and four lamps. The lamps are live, so people outside can follow the show. At the end it falls open like the petals of a flower.
- **The room afterwards:** a chequered stage floating among stars, a crown drawn on the floor, rows of seats, spotlights that follow him, and the results board (60 by 32 studs) at the far edge. In round 1 it shows the rules as if they were names on the table; from then on six names, his last. The clock runs in its headline. The coaster is the score everybody can read: the car stands higher the more show moves he has landed, goes over the top when he wins a round and rolls back when he loses one. Nobody can ride it.
- **Marks the server keeps (full / short):** the world changes 1.25 / 1.25, the guaranteed effect starts 3.9 / 2.05, everybody can move 5.75 / 2.05
- **Short version:** shot 1 (0.5 s), shot 2 (0.75 s), shot 4 (0.8 s), shot 8 (0.4 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 0.5 (wind-up) | Collar | Chin up, half smile. One hand flicks the collar. | Live map. | A single finger snap. |  |
| 2 | 0.5 to 1.25 (wind-up) | Name plate | Two fingers flip the blank name plate on a tournament table. The other side reads WILD CARD. | Dark background, one warm lamp. | Card flips: tk, tk, tk, slower and slower. | "Set the board." |
| 3 | 1.25 to 1.5 | Snap | Same pose, new world. No travelling, no tunnel: it is just there. That is the joke and the threat. | Full colour from the first frame. | Band hit. Audience gasp. |  |
| 4 | 1.5 to 3.05 | The show | He opens his arms to the seats. | Pull back over the victim: floating stage, results board, spotlights, a golden coaster track looping through a field of stars. This is the scale shot. | Brass and claps; a coaster car clatters past, left to right. | Title **ALL THE STARS ALIGNED** |
| 5 | 3.05 to 4 | The rules | Nobody. The rules land in the victim's head all at once; that is the only guaranteed hit and it does no damage. | Results board; four round lamps under it, all dark. His name is last. | Host's voice too fast to follow (synthetic babble), then a ding. | "Four rounds. Stop him." |
| 6 | 4 to 4.9 | In the spotlight | The victim turns, blinking. The podium they stand on lifts a stud and bolts shut round their shoes for this shot. | Half orbit; spotlights cross on them. | Applause for the victim. It is not kind. |  |
| 7 | 4.9 to 5.75 | No comment | He leans to the microphone, takes a breath, says nothing, smiles, and pushes it over. | Board glows behind. | Audience goes quiet for the breath. Mic thud, feedback squeal starts and is cut. | "..." |
| 8 | 5.75 to 6.55 | Hand back | Everyone settles into fighting idle on their marks, 16 studs apart. | World stays as revealed. | Domain music drops on its first bar. |  |

## A round is decided: The Round (near miss)

**2.6 s full, 1.2 s short.** Colours: as the domain.

- **Beat we borrow:** The pachinko near-miss: two signs already match, a little story plays, it looks lost, then it isn't (or it really is).
- **Our version:** The coaster car climbs to the top and stops. Everybody waits to see which way it rolls.
- **Everybody else sees:** The marquee lamp for the round blinks, then turns red or green.
- **Short version:** shot 2 (0.5 s), shot 4 (0.7 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 0.3 | Contact | Freeze on the second show move (or on the block that stopped it). | Stage lights cut to a single spot. | Drum roll starts. |  |
| 2 | 0.3 to 1.3 | The climb | A cardboard cut-out of him rides the car, arms up. The car slows... slower... stops at the crest. | Track glows gold ahead of the car, goes dark behind it. | Chain lift clicks slow down with the car. Then nothing. |  |
| 3 | 1.3 to 1.85 | The board | Nothing before shot 4 says how it went: no sound, no headline. Names on the results board start to turn, letter by letter. | Red light. It looks lost. | Letter flaps. Crowd groans. |  |
| 4 | 1.85 to 2.6 | Red or green | He doesn't look round; he already knows. Lost: a shrug. Won: a finger points up a beat before the lamp turns. | The lamp settles, the headline says WON or LOST. | Lost: wet trumpet. Won: bell. | Won: "Still leading." Lost: "Warm-up." |

A round he loses is a scene of its own in code (`RoundLost`): the same shots, another figure and other words.

## Awakening: Still Leading

**4.3 s full, 1.5 s short.** Colours: black, then marquee gold.

- **Beat we borrow:** The jackpot: after it looked lost, the numbers line up, the barrier drops and a cheerful song starts; from now on he heals faster than you can hurt him.
- **Our version:** Three lost rounds and still first on the table. The stars join up into a crown.
- **Who is in it:** everybody inside, so that nobody stands in a frozen room.
- **Marks the server keeps (full / short):** the tent is down 3.2 / 0.55, everybody is back on the map 3.9 / 1.2
- **After a round he has won** (`AwakeningEarly`, 3 s full, 1.5 s short): nothing looks lost, so it starts with shot 3, "One is enough." Marks: 1.9 / 0.55 and 2.6 / 1.2.
- **Everybody else sees:** The tent falls open like petals and gold paper flies out. His song plays in the world, fading over 80 studs.
- **Short version:** shot 3 (0.5 s), shot 4 (0.7 s), shot 6 (0.3 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 0.6 | Last lamp | Head down, hands on knees. | The last lamp goes red and everything else goes dark. | Power-down whine. Crowd starts to leave. |  |
| 2 | 0.6 to 1.3 | Alone | He doesn't move. Then the shoulders shift: he's laughing without a sound. | Nearly black, one rim light. | Silence. |  |
| 3 | 1.3 to 2.2 | Recount | No figures. | The board clatters by itself: his name climbs row by row, last to first. | Flaps faster and faster; one bell on the top row. | "Three lost. Still leading." |
| 4 | 2.2 to 3.15 | The stars line up | Back to us, arms open under it. | Stars slide into place, gold lines join them: a crown about a hundred studs wide. Stage lights all on. The blazer becomes a cape and the ring of bulbs lights up behind him. | The song's first bar, big. | Title **STILL LEADING** |
| 5 | 3.15 to 3.9 | Out | He walks out towards us and past, never looks back. | An empty field in daylight. Behind him the tent, its sign says STILL LEADING, falls open petal by petal; the ones in front fall inwards, so that none crosses the picture. Gold paper. | Song carries on in the world. | "It speaks. I don't." (real names: "Speaks for itself.") |
| 6 | 3.9 to 4.3 | Hand back | He is already in his swagger walk. | Live map, gold rim light on him. | Song continues. |  |

## Finisher: Speaks for Itself

**3.4 s full, 1.6 s short.** Colours: violet, marquee gold.

- **Beat we borrow:** The swordsman turns his back; the cut only opens afterwards.
- **Our version:** One tiny tap, a walk away, and a dropped microphone.
- **Where it plays:** shots 1 to 4 on a dark stage with a velvet curtain and one light, for the two who are in it.
- **Everybody else sees:** It happens on the map, where they stand: the spotlight, the walk, the gold square. The drop is heard within 60 studs.
- **Marks the server keeps (full / short):** the damage lands 2.2 / 0.9
- **Short version:** shot 1 (0.3 s), shot 3 (0.4 s), shot 4 (0.6 s), shot 5 (0.3 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 0.35 | Tap | One finger pokes the victim's chest. | Spotlight snaps on them. | Boop. A single pizzicato note. |  |
| 2 | 0.35 to 1.25 | He goes | Turns round and walks at us, hands in pockets. Behind him the victim checks: no wound. Puzzled. | Spotlight follows him, leaves the victim. | Slow footsteps. Audience holds its breath. |  |
| 3 | 1.25 to 1.85 | The mic | Arm out, fingers open. | The microphone falls in slow motion. | Air rushing past the microphone, heard from inside it. |  |
| 4 | 1.85 to 3 | Behind him | He doesn't look round. A small smile. | On the microphone's thud, 0.35 s in, the hit happens far behind him: gold ring, victim thrown. | Thud = impact. Feedback squeal, cut. Crowd. | "It speaks. I don't." (real names: "Speaks for itself.") |
| 5 | 3 to 3.4 | Hand back | Picks up a new microphone from nowhere. | Live map. | Fight sound returns over 0.2 s. |  |

## Coming back from another place

The last shots of the awakening and the finisher come from a set far away from the map. The camera must never fly from there to the player,
and there must be no empty picture in between: he is seen from the front once more and the camera goes round to his back, everybody else is
simply behind their own fighter again (`Props.rejoin`).
