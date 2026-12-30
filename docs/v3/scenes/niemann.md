# Niemann: scenes

Staging notes. Camera numbers and exact lengths are in `src/client/Characters/Niemann/Scenes.luau`; this page says what the viewer sees and hears. Rules for all scenes: [CUTSCENES.md](../CUTSCENES.md).

## Domain: All the Stars Aligned

**8.7 s full, 2.9 s short.** Colours: stage violet #181034, marquee gold #FFCE54, raspberry #BE4678, warm star white #FFF4D6.

- **Beat we borrow:** Idle Death Gamble (manga only so far): it opens almost instantly, tells you the rules, and then everybody is stuck watching a show that might make him unbeatable.
- **Our version:** No pachinko, no reels, no coins, no odds. A late-night tournament show with a rollercoaster running through the stars and four round lamps. He wins a round by landing two show moves; you win it by stopping him.
- **Everybody else sees:** A round tent in stripes of violet and gold, with a flag, bulbs along the edge and a marquee on four sides: "ROUND 1" and four lamps. The lamps are live, so people outside can follow the show. At the end it falls open like the petals of a flower.
- **The room afterwards:** a chequered stage floating among stars, a crown drawn on the floor, rows of seats, spotlights that follow him, and the results board (60 by 32 studs) at the far edge. In round 1 it shows the rules as if they were names on the table; from then on six names, his last. The clock runs in its headline. The coaster is the score everybody can read: the car stands higher the more show moves he has landed, goes over the top when he wins a round and rolls back when he loses one. Nobody can ride it.
- **Marks the server keeps (full / short):** the world changes 1.25 / 1.25, the guaranteed effect starts 5.75 / 2.55, everybody can move 8.2 / 2.55
- **Short version:** shot 1 (1.25 s), shot 2 (1.3 s), shot 6 (0.35 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.25 (wind-up) | Collar | Two fingers at his collar, for as long as it takes. He knows that you are looking. A flick, a snap. | The street, out of focus. | Swell, one snap. |  |
| 2 | 1.25 to 3.55 | The show | A man under the stars, with his back to nobody. Then he opens his arms. The victim stands beside us. | It is dark. Then every lamp of the place at once: stage, rails, stars, and a train goes over the top. | Nothing. Then a band. | ALL THE STARS ALIGNED |
| 3 | 3.55 to 4.9 | The rules | Nobody. | A results board as big as a house. Four lamps count to four, the flaps turn, and his name stays where it is: last. | A host in the loudspeakers whom nobody understands. Ding. | "Four rounds. Stop him." |
| 4 | 4.9 to 6.9 | In the spotlight | The victim stands in the dark. A light looks for them and finds them, a podium comes up under them, and bolts shut round their shoes. | Gold dust in the light. | A lamp; swell, silence; a thud; applause. |  |
| 5 | 6.9 to 8.2 | No comment | He leans in to the microphones. He takes a breath. He pushes them over. | A table with far too many microphones. | A breath. Something metal falls over, for a long time. | "..." |
| 6 | 8.2 to 8.7 | Hand back | Both stand on the stage. | The car waits at the foot of the rails. | Music of the domain. |  |

## Round: The near miss

**2.9 s full, 1.5 s short.** Colours: as the domain.

- **Beat we borrow:** The pachinko near-miss: two signs already match, a little story plays, it looks lost, then it isn't (or it really is).
- **Our version:** The coaster car climbs to the top and stops. Everybody waits to see which way it rolls.
- **Everybody else sees:** The marquee lamp for the round blinks, then turns red or green.
- **Short version:** shot 1 (0.5 s), shot 2 (1 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.25 | The climb |  | Everything goes dark except for the rails. The car climbs, slower and slower, and stands still at the very top. | A chain, click by click. Then nothing. |  |
| 2 | 1.25 to 2.9 | Red or green | He holds his collar and looks up. Then he knows. | Four lamps over him. The next one goes green, and gold paper flies. | Swell, silence, the band. | "Still leading." |

A round he loses is a scene of its own in code (`RoundLost`): the same shots, another figure and other words.

## Awakening: Still Leading

**4.95 s full, 2.65 s short.** Colours: black, then marquee gold.

- **Beat we borrow:** The jackpot: after it looked lost, the numbers line up, the barrier drops and a cheerful song starts; from now on he heals faster than you can hurt him.
- **Our version:** Three lost rounds and still first on the table. The stars join up into a crown.
- **Who is in it:** he alone. The domain is over by then: he does it on the map, and nobody else has to stand still.
- **Marks the server keeps (full / short):** everybody can move 4.55 / 2.35
- **Everybody else sees:** gold paper where he stands, and he does it on the spot. His song plays in the world, fading over 80 studs.
- **Short version:** shot 2 (0.75 s), shot 3 (1.6 s), shot 4 (0.3 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.35 | Last place | He sits in the dark with his hands on his knees. His shoulders shake. He isn't crying. | Over him a results board as big as a house, his name in the last row. | A spotlight; a groan from the stands. |  |
| 2 | 1.35 to 2.7 | Recount | With his back to us he shrugs. | Nobody touches it. Row by row, faster and faster, his name goes from last to first. | Flaps, a ding. | "Recount." |
| 3 | 2.7 to 4.55 | The stars line up | He opens his arms. | The stars slide together over the board. For a moment they stand still. Then they are a crown, and it is his. | Glass; swell, silence; a band. | STILL LEADING |
| 4 | 4.55 to 4.95 | Hand back | He is already walking. | The map. | Music of his awakening. |  |

## Finisher: Speaks for Itself

**5 s full, 2.7 s short.** Colours: violet, marquee gold.

- **Beat we borrow:** The swordsman turns his back; the cut only opens afterwards.
- **Our version:** One tiny tap, a walk away, and a dropped microphone.
- **Where it plays:** shots 1 to 3 on a dark stage with a velvet curtain and one light, for the two who are in it.
- **Everybody else sees:** It happens on the map, where they stand: the spotlight, the walk, the gold square. The drop is heard within 60 studs.
- **Marks the server keeps (full / short):** the damage lands 3.34 / 1.54
- **Short version:** shot 1 (0.6 s), shot 3 (1.8 s), shot 4 (0.3 s)

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.15 | Tap | One finger on their nose. Boop. That was it. | An empty theatre, one light. | Boop. A lamp. |  |
| 2 | 1.15 to 2.4 | He walks | He walks off, straight at us. Behind him they look for the wound. | The light stays with them. | Steps. |  |
| 3 | 2.4 to 4.6 | Behind him | Past him we see them, small. He holds out a microphone and lets go of it. It falls slower than anything falls. It lands, and nothing happens. Then it does. | Everything round them breaks. He doesn't look round. | Swell, silence, a microphone, a thud. | "Speaks for itself." |
| 4 | 4.6 to 5 | Hand back | There is always another microphone. | The map. |  |  |

## Strike: Turn it up

**1.5 s.** A signature cut: plays only for the two people in it, when **Louder** goes off. Dark stage, one light. Colours: gold and raspberry on ink.

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.35 | Turn it up | He points upwards: louder. They are blown out of the picture. | Two towers of loudspeakers, which have always stood there. | A thud. |  |
| 2 | 1.35 to 1.5 | Hand back |  |  |  |  |

## Answer: Next question

**1.45 s.** When he parries (caster and attacker only). Colours: gold, ivory.

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.3 | Next question | He shrugs, and their fist goes past him into a wall of flashbulbs. | The press. | A snap. | "Next question." |
| 2 | 1.3 to 1.45 | Hand back |  |  |  |  |

## Last hit: Last act

**1.55 s.** The blow that ends a duel. Dark stage. Colours: raspberry velvet, gold.

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.4 | Last act | One blow, and they leave the show upwards. The curtain is shut before they come down. | A stage. | Swell, thud, curtain, applause. |  |
| 2 | 1.4 to 1.55 | Hand back |  |  |  |  |

## Entrance: In person

**1.5 s.** Before a duel. Played by the duel mode.

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.35 | In person | One light, on nobody. Another one. And then he has been there all the time. | Dark stage. | Two lamps, a band. | "You can start now." |
| 2 | 1.35 to 1.5 | Hand back |  |  |  |  |

## Victory: Any comment

**1.5 s.** After a duel he won. Played by the duel mode.

| # | Time | Shot | Figures | World | Sound | Words |
|---|---|---|---|---|---|---|
| 1 | 0 to 1.35 | Any comment | He leans in to the microphones, takes a breath, and pushes them over. That was the comment. | The press. | A breath, metal. | "..." |
| 2 | 1.35 to 1.5 | Hand back |  |  |  |  |

## Notes on the cut

- **Dark stage:** the finisher and four of the cuts play in `World.Sets.Spot`, for the two who are in them. The camera cuts there and back.
- **Nothing about the man himself:** stage, press and microphones only. See [guardrails](../../guardrails.md).
