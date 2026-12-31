# Cutscenes: domains, awakenings, finishers

Daniel's wish: *"cut scenes, modelled after the actual domain expansions in the animes"*. So these are directed scenes that fill the screen: a gesture, a
line, silence, the world folds away, the reveal, the guaranteed hit. The rhythm and the scale come from the anime; **every picture comes from chess**.

- The shot lists: [Rookie Coach](scenes/gotham.md) · [Knight Visitor](scenes/witty.md) · [Bored King](scenes/magnus.md) · [Quick Draw](scenes/hikaru.md) · [Cold Warrior](scenes/fischer.md) · [Wild Card](scenes/niemann.md) · [clash and Double King Walk](scenes/shared.md). They are final: what the
  viewer sees, hears and reads, per shot, with times.
- The cameras, lengths and places of the figures are data: `client/Characters/<Id>/Scenes.luau`, `client/Scenes/SharedScenes.luau`. What the server needs to know (length, marks) is in the character's data file under `Scenes`; a test keeps both in step.
- Building them: ARCHITECTURE.md, section 7.

## 1. How a scene is told

**Pace is everything.** Until 30-12 a domain had eight or nine shots in eight seconds and a few impact frames in each; Daniel couldn't read them, and neither could anybody else. A shot is one idea, and it stands until a person who has never seen it has had the idea.

| | Seconds | Shots | |
|---|---|---|---|
| Domain, ultimate | 7 to 9 | 4 to 6 | |
| Awakening | 4 to 5 | 3, 4 at most | |
| Finisher | 4 to 5.1 | 3, 4 at most | |
| Short version | 2.4 to 3.2 | 2, or the 1.25 s of the gesture and the landmark | It keeps the hit and the picture everybody remembers |
| Signature cut | 1 to 1.6 | 1 | |
| A shot that carries the story | 1 to 1.6 | | Under a second only the hand-back, and shots of a short version |
| The hero moment | 1.6 to 2.5 | 1 per scene | The picture people take a screenshot of: a tiny person, an enormous thing |

`tests/unit/scenes.spec.luau` holds everybody to these numbers.

**A domain**, in this order:

| # | Beat | Seconds | What makes it work |
|---|---|---|---|
| 1 | The gesture | 1.25 | One face, one hand, one thing. The camera comes slowly nearer and nothing else happens. **"Set the board."**, the same words for all. This is the moment to run |
| 2 | The world goes | 1.2 to 2 | Each one differently: a lid closes, things are traded off, a shadow slides over. The victim is in the picture: it happens round them |
| 3 | The reveal | 2 to 2.4 | One landmark as big as a building, one tiny figure in front of it. The camera flies back while it grows. Title, late: first look, then read |
| 4 | The rule and the hit | 1.75 to 2 | The victim. What this place does to them, once, with the only impact frames of the scene |
| 5 | Hand back | 0.5 to 0.7 | Behind the own shoulder, both can move on the same tick |

**An awakening:** a small sad or silly thing (an empty chair, one message, last place); the change; the hero stands there and looks at us. **A finisher:** a detour, the hit, and the winner has already turned away. No blood, no broken bodies: kings fall over.

**One blow.** A scene has one moment that is fast. Before it comes a wind-up that is too long, then a breath in which nothing moves and nothing sounds, then the snap, and then time to see what it did:

| | Seconds | In the kit |
|---|---|---|
| Wind-up | 0.5 to 1.2 | `Swell(from, hush)`: beats that come closer and closer |
| The breath | 0.1 to 0.3 | `Slow(at, seconds, rate)`: it hangs there. `Swell` ends here |
| The hit | 0.24 to 0.42 | `Impact(at, pictures)`: 0.09 s for each picture, the last one stands for 0.24. `Blow(sound, at)` |
| What it did | 0.5 to 1 | Things hang in the air and come down, the camera settles |

**Style of the camera:** one move per shot, slow in and slow out, or none. Hard cuts. Wide FOV 60 to 80 for scale, 25 to 45 for faces and hands. Never both a strong turn and a strong zoom. Text sits calm. No lens flares. Speed lines only where something is fast.
**For everybody else it is somebody else's scene.** Whoever isn't in it keeps their camera and goes on fighting. For them (`Stage.Close` is false) draw as little as tells them what happens, high up or on the floor;
the picture that fills the screen belongs to the people in the scene. What stands between an outsider and a fighter is thinned out like any other effect (`View/ClearView` watches what a scene builds, and the domes of domains), it is drawn paler, and tints, flashes and speed lines don't reach them.
**Watch it as a moving picture.** `tools/viewer/scene <Id> <Scene> --fps 10` lays ten pictures a second next to each other. If you can't tell from the strip where to look, nobody can.

## 2. All scenes

Seconds, before (measured on 30-12, without the hand-back) and now, and what somebody has to have understood who sees it for the first time. The words under "must understand" are the test for every change: one shot each.

| Scene | Before: length, shots, seconds per shot | Now: length / short, shots, seconds per shot | Must understand |
|---|---|---|---|
| Rookie Coach · Guess the Rating | 8.16, 8, 0.91 | 8.8 / 2.75, 5, 1.63 | He frames somebody. A lid closes over them. It is his show. It is huge, and full of people. They get a number, and it falls |
| Rookie Coach · Versus the World | 3.7, 4, 0.74 | 4.9 / 2.6, 3, 1.5 | He has given up. Everybody comes for him. He is back |
| Rookie Coach · Three Hundred?! | 6.2, 5, 1.03 | 5 / 2.6, 3, 1.53 | They are worth 300. Something is coming down. A rook as big as a house |
| Quick Draw · One Plus Zero | 8.6, 8, 0.96 | 8.5 / 2.85, 5, 1.58 | He takes off his headphones. The clock is hit. They fall into every line there is. A dial as big as a town. They can do everything and nothing: one move |
| Quick Draw · Half an Hour Late | 3.75, 4, 0.75 | 4.65 / 2.7, 3, 1.42 | His chair is empty and his clock runs. There he comes. He sees everything |
| Quick Draw · King Toss | 4.05, 4, 0.81 | 4.9 / 2.6, 3, 1.5 | He takes their king. He throws it over his shoulder. It lands in the crowd |
| Bored King · The Endgame | 8.19, 8, 0.91 | 8.3 / 2.85, 4, 1.9 | He sets up a king. The world is traded off, piece by piece. He sits down before everything he ever took. One of their skills goes into the box |
| Bored King · Sits Up Straight | 3.92, 4, 0.78 | 4.8 / 2.55, 3, 1.47 | He is bored. He sits up, and there is a crown. Everything bows, and falls over |
| Bored King · Resign | 5, 5, 0.83 | 5.05 / 2.6, 3, 1.55 | He hits the table, not them. All of it hangs in the air. Their king falls over |
| Knight Visitor · The Mothership | 8.5, 8, 0.94 | 8.65 / 2.85, 5, 1.6 | A small gift. It falls up. A shadow without an end. The ship. It takes them |
| Knight Visitor · The Big King | 4.25, 5, 0.71 | 5 / 2.75, 3, 1.53 | A scream without a sound. Something gets up behind the houses. It is his friend |
| Knight Visitor · My Gambit | 4.1, 4, 0.82 | 4.9 / 2.8, 3, 1.5 | A present. The present was a trap: up. And down |
| Wild Card · All the Stars Aligned | 7.45, 7, 0.93 | 8.7 / 2.9, 5, 1.64 | He makes them wait. A snap, and a whole show is there. Four rounds, he is last. They are in it. No comment |
| Wild Card · The near miss | 2.9, 4, 0.73 | 2.9 / 1.5, 2, 1.45 | It stands at the very top. Green, or not |
| Wild Card · Still Leading | 4.8, 5, 0.8 | 4.95 / 2.65, 3, 1.52 | Last place, and he laughs. The table counts itself again. The stars are a crown |
| Wild Card · Speaks for Itself | 3.95, 4, 0.79 | 5 / 2.7, 3, 1.53 | A tap on the nose. He goes. The microphone lands, and then it hits them |
| Cold Warrior · The Empty Chair | 5.59, 8, 0.62 | 8.2 / 3, 5, 1.54 | The lights go out and he is gone. An empty chair. He is behind you. One line. He has sat down again |
| Cold Warrior · Six-Nil | 3.25, 4, 0.65 | 4.8 / 2.7, 3, 1.47 | He sends the cameras away. The jacket comes off. 6 to 0 |
| Cold Warrior · Not My Board | 4.9, 5, 0.82 | 5.8 / 2.5, 4, 1.32 | A door in somebody else's world. Where he walks the floor is wood. The owner can't be heard. Nothing here applies to him |
| Cold Warrior · Standing Ovation | 4.8, 5, 0.8 | 5 / 2.65, 3, 1.53 | A queen, thrown like a spear. One stands up, then all. He nods |
| Crown Taker · The Hall of Kings | new | 8.4 / 2.85, 5, 1.53 | She is pulled up out of the street. Through a crown. Kings as tall as houses. She sits on one of them. You are on the floor |
| Crown Taker · Twelve and a Half | new | 4.4 / 2.7, 3, 1.33 | Thirteen against one. Twelve and a half of them. She is happy with that |
| Crown Taker · Check | new | 4.3 / 2.6, 3, 1.3 | A thread, and nobody there. She comes from above. Their crown is hers |
| Crown Taker · The thirteenth round | new | 5.1 / 2.8, 4, 1.18 | Half a point is missing. Every thread ends in you. One straight line. Gold |
| Night Magician · The Deep Dark Forest | new | 8.6 / 2.85, 5, 1.56 | Something looks out of his cape. He has the sun between two fingers, and puts it out. Trees that can't count. The number over your head can't be true |
| Night Magician · One Bright Year | new | 4.6 / 2.7, 3, 1.4 | A row of pieces that gets shorter. One pawn. He finds that funny. He burns |
| Night Magician · You Took Everything | new | 4.9 / 2.7, 3, 1.5 | On one knee: take her, please. She isn't the only one who has come. He shuts his hand |
| Quiet Prodigy · The First Board | new | 8.6 / 2.85, 5, 1.57 | He closes his eyes and lays a hand on the air. Down the steps of a well. A court at dusk, and he is small in it. Four arms are set down. The square is meant for you |
| Quiet Prodigy · I'll Bring It Back | new | 4.8 / 2.7, 3, 1.47 | A boy in the last row. His shadow is a man's. Eyes open |
| Quiet Prodigy · One Quiet Move | new | 4.8 / 2.7, 3, 1.47 | Everything they could do. One small piece. It hits them, and he puts it back |
| Queen Sisters · We Are Live | new | 8.55 / 2.85, 5, 1.57 | One clap. ON AIR. A set as big as a street, and two small figures on it. Hi chat. You are the guest |
| Queen Sisters · Both of Us | new | 4.7 / 2.7, 3, 1.43 | Me first. No, me. One clap: both |
| Queen Sisters · Oh No. Our Queen. | new | 5 / 2.7, 3, 1.53 | Much too high. Whose fault was that? There she is |
| Queen Sisters · Perfect Turns | new | 4.9 / 2.8, 4, 1.13 | One sends them up. The other is already there. Down, together |
| The Pigeon · The Park | new | 8.4 / 2.85, 5, 1.53 | It eats a crumb and looks up. A bigger one comes down. It is all as big as that: a park, and we are small. They all look at you. You have the bread |
| The Pigeon · The Flock | new | 4.4 / 2.7, 3, 1.33 | It says coo. On a wire far away the heads turn. All of them are here |
| The Pigeon · The Only Move It Knows | new | 4.8 / 2.9, 3, 1.47 | There is a crumb by the rook. It pecks, and that was mate. It looks at you. It has no idea |
| Cow and Company · The Meadow | new | 8.3 / 2.85, 5, 1.52 | She calls. A field is mown into a board. A sun that doesn't go down, and she is small in front of it. The cow looks at you. The squares under your feet turn yellow |
| Cow and Company · Full Herd | new | 4.8 / 2.7, 3, 1.47 | A hand from behind plays a better move. The two squares light up. Seven cows moo |
| Cow and Company · Good Game | new | 5 / 2.7, 3, 1.53 | A handshake, and both mean it. Something comes in backwards. She sits down |
| Two Boards | 4.22, 4, 0.84 | 5.55 / 2.6, 3, 1.7 | Both do it at once. Two worlds meet and neither gives way. Now fists |
| One Board | 1.95, 2, 0.65 | 3.1 / 2.55, 2, 1.38 | One gives. The other's world folds over it |
| Double King Walk | 5.55, 6, 0.79 | 6.85 / 2.9, 4, 1.61 | Two kings, very serious. Too serious. They dance. A draw |
| Two fists | 1.7, 3, 0.43 | 1.5, 1, 1.4 | Nobody gives way, the floor does |
| Signature cuts, section 9 | 1.2 to 2.4, 1 or 2, 0.5 to 0.9 | 1.2 to 1.55, 1, 1.1 to 1.4 | One thing, and who did it |

**Marks** are in the character's data file and in the scene pages. *Swap*: bodies move to the domain slot, always while the picture is covered. *Rule*: the guaranteed effect starts. *Hit*: the damage. *Return*: everybody can act (the last blend runs on): always the start of the hand-back shot, so that the buttons work from the first frame with the player's own camera. It only has to be written down where that shot isn't as long as usual (`Config.Fight.Scenes.HandBack`: 0.4 s, short 0.3, cuts 0.15) or is missing; a test compares it with the shots. The server acts on its own clock at the marks, whatever a client shows.
Lengths and marks count on the clock. What happens inside a shot counts in the shot's own time, which stands still during a hold or an impact frame (`shared/Core/ShotTime`, section 10); whoever moves a blow has to move its mark.

**The Double Bongcloud** is called **Double King Walk** in the game (the usual name comes from drug equipment). It's played as the most serious stand-off of the game until one of the two starts laughing.

## 3. Full, short, off

The first time somebody sees a scene in a session they get it in full, later the short one. The server picks one version for everybody involved, because everyone has to be free on the same tick (`shared/Core/SceneRules`):

| | |
|---|---|
| One of those locked has chosen Short or Off | Short |
| It is new to everybody locked, or they have chosen Always | Full |
| It is the finisher that decides a duel | Full |
| It is new to one of them, and the caster's last full one of this scene is more than 180 s ago | Full |
| Everything else | Short |

Setting **Full cutscenes**: *First time* (default) · *Always* · *Short* · *Off*: your own live camera stays, no bars; you stand still for the short time because the others need the same start. Titles and lines still come.
**Skipping:** holding jump for 0.4 s asks to skip. As soon as every player in the scene has asked, it jumps to the last shot; alone that is at once. During a domain's wind-up nobody can skip: the others aren't in it yet.
A victim remembers a scene only if they were in it in full. Whoever has seen it only as a bystander hasn't seen it.
**Three domains in a row** may lock the same victim only once per 20 s; the following one is refused with "They just came back".

## 4. Who sees what

| | Caster | Victims | Others |
|---|---|---|---|
| Wind-up (1.25 s) | Scene camera, rooted; a hit cancels it, again after 4 s | Own camera, free. Warning: ring on the floor, sign at the edge of the screen, the call. 40 studs to get out | Own camera |
| Scene | Locked, safe | Join with the first shot after the wind-up, locked, safe | **Never lose their camera.** They see the shell and hear the call within 80 studs |
| Awakening | Locked, safe | Nobody is locked; within 12 studs nudged away | See the figure do it, small version of the effect |
| Finisher | Locked, safe | Locked, safe from others | See both figures and the last picture (the king falls) |

- A stage can tell apart `Viewer` = Caster, Victim, Watcher. Only two uses: the victim gets the close-up of their own hands where the notes say so, and subtitles are addressed to the right person.
- **More than one victim:** the one the caster last hit, otherwise the nearest, plays the victim's role (`Cast[2]`); the others stand in an arc on the same 16-stud circle and are in the wide shots.
- **`OnVictim`:** a shot about the victim shows each of several victims themselves: for that one shot they change places with `Cast[2]` on their own screen.
- Costumes, titles and colours are those of the real players.

## 5. The insides, and the clash

Every slot: floor of radius 60, wall; server only. The rest is built by `World.luau` on the clients inside, during the wind-up, a few parts per frame. Budget: about 400 parts with the Effects setting on Low (phones), up to 1000 above it, half of that for one side of a clash, 6 emitters, 2 lamps. They stand still, are anchored, throw no shadow and nobody else's world is in view, so they cost less than the town outside. The studio has 416 on Low, 953 above, 209 to 309 as half of a clash [measured in the viewer]. Whoever has no World gets a plain one in their colours (`Scenes/PlainWorld`), so every pairing of a clash works.

| World | Built from | Moves during the fight | Leaves by | Outside (shell, 100 health, breakable) |
|---|---|---|---|---|
| Guess the Rating | Violet checker floor, five rings of glowing windows, ring light, chat wall, rating over each victim | Windows flash with each hit; the wall leans in 1 stud per 100 points lost; under 600 all windows show the same face palm | Windows go dark in blocks, ON AIR off, lid opens | A box lid with ON AIR; the rating in big digits |
| One Plus Zero | Black mirror floor, dial of 150 studs, eight trees of arrows, a small clock over each head | Acting stops your clock and starts the others'; trees lose branches | The amber flag falls, the dial cracks from the middle, hard cut | Glossy black dome, one giant second hand |
| The Endgame | Marble board to the horizon, tower of captured pieces, one chair, four pieces beside each victim | Every 4 s a line shows the next piece to go; it snaps; the outer squares fall: 60 → 35 studs | Dark squares fall first, then light ones, the tower last | No dome: the board lies open on the map, figures as still silhouettes |
| The Mothership | Silver grass, crop circle board, ship disc with 8×8 lamps, ghost knights | A beam of 14 studs wanders; its squares glow 0.8 s before; low gravity only in the beam | Lamps out row by row, the ship tilts away, gravity returns with a thump | The ship hangs low over the place, its light a cylinder |
| All the Stars Aligned | Show stage, results board, coaster track of 60 pieces, lamps, star dots | The car's position is his progress; the board mixes names; the spotlight follows whoever leads | Win: the tent opens. Loss: work light on | Striped show tent; the score in lamps |
| The Deep Dark Forest | A clearing that is a board of 8 × 8, three rings of straight trees, each paler than the one before, sums cut into the bark, a low moon, four pieces as high as houses, eyes | A sum changes its mind; eyes blink; the trees step aside for a lit path with a 1 over its end, and close again | The trees sink into the ground, all at once | A cape as high as a house with nobody in it, and two eyes over the collar |
| The First Board | Sandstone and marble board of 8 × 8, water, double flights of steps, arcade, four pavilions, dusk; four carved arms | The floor shows the next blow in gold; one arm after the other is set down; the owner alone sees three outlines | The lamps go out row by row, squares fall from the edge | A pyramid of steps in sandstone with a lamp on every step |
| We Are Live | Dance floor of light, a ring of lamps and a ring light, three walls of chat, decks as big as a house, three giant cards | The chat runs; every 6 s two rules and their bars go up on three walls; the light goes after the guests; the floor freezes with the music | Lamps out one by one, ON AIR goes dark, the last message says bye | A drum of dark screens that flicker, ON AIR over it |
| The Park | A square of old paving seen from a pigeon's height: a bench like a house, a man on it with a bag of bread, a stone chess table with a game nobody finished, trees; some 180 others round the floor | A loaf over the head of whoever has the bread, a ring at their feet, the flock behind them; the crowd is the edge, and it comes closer | They all fly up at once | A pigeon as big as a house, sitting on everybody |
| The Meadow | A meadow in Midsummer light, mown into a board of eight by eight; red cottages with white corners, birches, a lake with the sun on its edge, a pole with a wreath | A lane jumps and turns yellow for 1.25 s, then a cow runs along it; from the third time on two at once, crossing; she alone is picked up by them | It is rolled up from the edge like turf | A green hill mown in squares, a cottage with smoke, a cow on the very top |

**Fischer inside:** a circle of 4 studs of plain wooden floor goes with him, in which nothing of the domain applies.

**Two Boards.** Both halves side by side, the seam between them is the score: 3.75 studs per hit, 16 hits. At a lead of 8 the loser's landmark leans. Two drums, one side asks, the other answers; last 3 s in double time, and the seam grows wider, not brighter. The winner's world folds the other over (`One Board`), then his domain runs in full. Tie: both halves fall open, **ADJOURNED**.
Each owner builds only his own half (`World.Side`): one half from each makes every pairing. The seam itself and the two half shells outside belong to the shared layer (`Scenes/TwoShells`): one bright arch in Ivory, the same for everybody, because it is the score and has to be read at a glance. An owner may dress their own edge of it (`Side` is told where it is); the studio puts a row of window frames there.

## 6. Comfort and phones

- **Flashes:** at most two full-screen flashes per second (safe line is three), never saturated red; impact frames and `Fx.flash` count together. "Bright flashes" off: impact frames, white fades and slaps become a quiet dark hold.
- **Reduced motion** or shake at 0: no roll, no shake, FOV changes of at most 10°, flights become cuts.
- **Text:** at least 5 % of the height of the picture, inside the safe area, at least 1.2 s; stays over the hand-back if needed.
- Letterbox 11 % at top and bottom, in 0.12 s. On phones wider than 2:1 none at the sides.
- Works without bloom and depth of field and at the lowest graphics level; the important thing of each shot is inside the middle 4:3.
- Music of other people's awakenings has its own slider.

## 7. When something goes wrong

| Case | What happens |
|---|---|
| Hit during the wind-up | Gesture breaks, a wooden "clack", one square falls. The domain is not used up, again after 4 s |
| The caster leaves or falls during the scene | It ends at once; everybody back, 1 s safe, no damage |
| ... during the domain | The world breaks in 0.6 s with live cameras, everybody returns |
| A victim leaves | The scene goes on without them (`Cast[2]` is nil). Nobody left: it ends, and the owner may open another |
| A client is late | Joins in the middle (server start time). More than 1 s too late: straight to the last shot |
| A client says nothing | The server doesn't wait. Marks and the end follow its clock |
| Something in a stage throws an error | That shot shows only its camera. Everything else goes on. The error is logged once |
| Reset, duel ends, server closes | Like leaving; cameras are returned before any other screen appears |
| Camera hangs | Watchdog: 0.5 s after the planned end the client restores everything whatever happened |
| Something in the way (scenes on the map) | Asked about the people in the picture, not about the point the lens looks at: as it is; mirrored left-right around the people; nearer, at least 4.5 studs from them; and what still stands in between isn't drawn for this shot (`Scenes/ClearView`). Shots in a set of their own or in a domain are never touched |
| A narrow screen | The pictures are made for 16:9. If somebody who would be in one is cut off, the lens gets wider, up to 100°, and only then the camera steps back (`Core/SceneFrame`) |
| Somebody who isn't in the scene in front of the lens | They are hidden for this viewer as long as they stand there. During a domain's wind-up that includes the later victims |

**A clean end always restores:** camera (blend, looks where the body looks), FOV, lighting, colours, volume, letterbox, controls, facing, speed, poses, HeroHand, the world, streaming focus, gravity. Everything a scene creates is in its `Maid`; there is no second list.

## 8. What was borrowed, what is ours

| The beat | Not taken | Ours |
|---|---|---|
| Eyes uncovered, no sound, endless space | Blindfold, crossed fingers, black hole, "Infinite", "Void" | Headphones, tournament clock, dial, tree of moves |
| Calm master, monument, the world is cut away | Shrine, skulls, mouths, slashes, red-black | Trades, tower of captured pieces, a chair |
| Mad laughter, flooded ground, creatures | Shadows, dogs, frogs, ink | Ship, crop circle, ghost knights |
| Fast opening, rules, near miss, unstoppable music | Gambling machines, trains, dancing | Tournament show, coaster, four rounds |
| A friendly place that judges you | Railway station, home town | The stream studio |
| Someone who sees what comes next | Glowing eyes, a pointed finger, a clock of light | Closed eyes, a table, the pieces of the oldest form of the game |
| A bird that fights | A superhero with wings, talons, a scream | A plump one with a crown that isn't its own, a wing like a hand, and coo |
| Fighters on cables among giants | Uniform, gas, tanks, straps, walls round a town, names, poses | Thread on two chess reels, a scarf, kings as tall as houses |
| Two who fight as one and change places with a clap | Names, poses and signs of the hands, stitched wounds, a red glove | One plain clap on a beat, a double ring in two colours, two sisters who can't agree |
| The intruder nobody senses | Chains, worm, scar, bare torso | A door, a grey suit, an empty chair |

Names from the anime appear nowhere, not even in names of files that reach the client. Nothing in the Wild Card's or Bored King's scenes refers to the 2022 affair, "for no reason" least of all. No gambling machine, no imitation of a real voice.
**Look twice:** One Plus Zero, shots 3 and 4, and The Endgame, shot 3: they are closest to their models. If a person thinks "that's just that scene", make the chess object bigger and the dark space smaller.

## 9. Signature cuts

Scenes of 1.2 to 1.6 seconds, one shot and one blow, that interrupt a fight at its best moment (`server/Fight/Cuts.luau`, numbers in `Config.Fight.Cuts`).

| Name | When | Hero (`Cast[1]`) |
|---|---|---|
| `Strike` | An awakened move with `Cut = true` lands and doesn't kill. The cut plays first, then the blow lands with all its force and the move goes on | Attacker |
| `Answer` | A parry. The stagger of the attacker comes after it | Who parried |
| `LastHit` | The blow that decides a duel, if the finisher doesn't play | Attacker |
| `Collide` | Two awakened fighters hit each other within 6 frames. Shared scene; nobody is hurt, both are thrown back and get their moves back | Whoever was first |
| `Entrance`, `Victory` | Before and after a duel, called by the modes: `Cuts.entrance(hero, other)`, `Cuts.victory(winner, { loserPlayer })`. Pictures only, nobody is locked by them. Who also has a `VictoryOther` gets that one three times in ten | |
| `Defeat` | After a duel, when the winner's victory is over, for a character that has one (`Cuts.defeat`): Magnus, Hikaru, Tal, the sisters, the Pigeon. Everybody else has the emote `Lose` for this moment; nobody has both | Who lost |

- **Only for the people in it, and seldom:** 40 s between two cuts of a player, 100 s for the same one, never if a third fighter is within 35 studs, never for somebody with cutscenes on Short or Off, in duels only `LastHit`. If a cut doesn't play, the blow lands as always.
- **To give a character one:** shots in `Scenes.luau` under that name (a last shot `Hand back` of 0.1 to 0.2 s), the length in the data file (`Strike = { Full = 1.5, Cut = true, Marks = {}, ShortMarks = {} }`), a table of that name in `Stage/`. No short version. For `Strike` also `Cut = true` on the move. A name that isn't there never plays.

- **Skits:** `Skit = true` in the timing lets an entrance or a defeat tell a small story: up to 4.2 s and three shots. Only before and after a duel, where nobody is waiting to press anything.

## 10. The kit: how to make a shot hit

Everything here is a function of the `Stage` (`client/ClientTypes.luau`), made by `Scenes/ShotTools`. **All times count in the shot's own time**, and that stands still during a `Hold` or an `Impact` and creeps during a `Slow`: after an impact at 0.3 that lasts 0.33 s, 0.4 is still 0.1 after the blow (`shared/Core/ShotTime` turns one into the other). The shot has to be longer by what it loses; `stage.Seconds` is what is left. Say `Hold`, `Slow` and `Impact` first.

```lua
local HITS_AT = 0.7

local function theBlow(stage: Stage)
	stage:Slow(HITS_AT - 0.08, 0.2, 0.12)                 -- the fist is up there, and nobody breathes
	stage:Impact(HITS_AT, Impacts.hit(1, "RightHand"))    -- 2 or 3 drawn pictures; everything stands still meanwhile
	stage:Strike(1, "M1_4", HITS_AT)                      -- the contact pose of an attack falls on this moment
	stage:Swell(0, HITS_AT - 0.08)                        -- beats, closer and closer, and then not a sound
	stage:Blow("SceneSlam", HITS_AT)                      -- the hit and its tail
	stage:Shake(HITS_AT, Vector3.new(0.4, 0.2, 0), 0.25, 4) -- a jolt to the right and up, 4 degrees of roll, swings out
	stage:Rim(1, BRASS, { Side = -1 })                    -- hard light along his left edge
	Air.shatter(stage, HITS_AT, Vector3.new(0, 0, -3), 5) -- the floor tilts up, pieces hang in the air
end
```

| | |
|---|---|
| `Impact(at, pictures)` | Impact frames, see below |
| `Hold(at, seconds)` | Everything stands still: figures, camera and all that is drawn with `Each` |
| `Slow(at, seconds, rate)` | Everything creeps at this rate. The breath before a blow: 0.15 to 0.3 s at 0.1 to 0.2 |
| `Swell(from, hush)` | The sound of a wind-up: low beats, faster and louder, that stop at `hush`. Leave 0.05 to 0.1 s of silence until the blow |
| `Blow(sound, at)` | The sound of the hit, and a long low tail under it |
| `Strike(index, pose, at, options?)` | An attack that makes contact at `at` |
| `Twos(from, to, perSecond?)` | Poses in steps, for a fast wind-up. Never for the camera |
| `Smear(index, part, at, seconds, color, wide?)` | Along the way that part has just come. Only 0.1 to 0.2 s around the contact |
| `Rim(index, color, { Side, Width, At, To }?)` | Light from behind, on one side. One colour per shot; about 40 parts, so two figures at most |
| `Shake(at, way, seconds, turn?)` | `way` is the direction of the blow in the picture: a slam shakes down, a cross sideways |
| `Whip(at, seconds, turn?)` | Blur and streaks while the camera is fast. Move it with `Keys` in the same time |
| `Draw(at, seconds, drawing, point?)` | `Marks` over the running picture: focus lines around a face, streaks behind a flying body |
| `Grade`, `Focus(studs, radius, far?, near?)` | Colours and depth of field of this shot. Both are gone with it |
| `After(draw)` | Like `Each`, but the figures are placed and posed and the camera stands. For things on a hand |
| `Once(at, act)` | For `Fx`, which runs by itself |

**Camera stops.** Instead of `To` a shot may have `Keys = { { At = 0.3, Pos, Look, Fov, Roll, Ease }, ... }`: stops at seconds of the shot. `Ease` is how it gets there (`In` for a crash zoom, `Out` for a whip that arrives, `Hold` for a jump cut inside the shot, `Over` goes a little too far).

**Air** (`client/Scenes/Air.luau`): `motes` (dust in the light, or embers with `Glow`), `dust` (a cloud from the floor, or along `Way`), `shatter` (slabs and lifted pieces), `shock` (a ring of pressure). Computed from the shot's time, so they freeze with it.

**Impact frames** (`Scenes/Pictures`, strokes in `Scenes/Marks`). A picture is a sheet of coloured paper with everybody in it as an ink silhouette (`Ink`, `Edge` around it, `Eyes`) and a drawing around the point of contact:
```lua
{ Paper = CREAM, Ink = INK, Edge = BRASS, Point = { Of = 1, Part = "RightHand" }, Zoom = 1.2, Roll = -6,
	Draw = Marks.all({ Marks.lines(INK), Marks.burst({ INK, BRASS, CREAM }, 0.8) }) }
```
- `Close = { Of = 1, Part = "Head", Studs = 2, Fov = 34, Side = 20 }` gives a picture its own camera: an eye, a fist. The same faces and hands as always, only huge and flat. Only parts within `Around` studs (default 1.2) of that part are drawn, so that a raised hand can't cover an eye.
- For a close-up of a face, give the picture a thin `EdgeWidth` (0.035): that near, the usual outline of brows and hair covers the face.
- `TitleAt` and `CaptionAt` (seconds of the shot's own time) let the picture go first: nobody can look and read in the same second.
- Marks: `lines`, `burst`, `cracks`, `streaks`, `squares` (our halftone is a chessboard), `slash`, `slit`. Your own shapes: a function `(canvas, x, y, random, u)` with `Spike`, `Block` and `Disc`; `Gotham/Stage/Impacts.luau` draws a "!!" and an analysis arrow.
- **Rules.** One to three pictures, each clearly different: light, then dark, then your colour. 0.09 s each, five frames, and the last one stands for 0.24 s (`Seconds` in a picture says otherwise), so that people see what it is. **One sequence per scene**: the hit and nothing else. The pose under it must be the contact, not the way there. Each character has their own shapes and colours; `Scenes/Blows` makes a plain set from the data's colours.
- **Light-sensitive people:** a bright picture counts as a flash. The two per second are shared with `Fx.flash`; one more is shown as its negative. Reds are toned down. With "Bright flashes" off, shake at 0, effects on Low or Roblox's reduced motion, the whole sequence is one soft dark still.

**After a scene** the kit does everything: the doubles are gone, the camera eases back to where the player looked before (or cuts, if the last shot was in a set, far away or facing the other way) and goes round their head. A hand-back shot needs no `Stand`; `stage:Pose` in it plays on the real body.

## 11. How it's checked

**Machine:** times and marks match the data; every scene keeps to the pace of section 1; each scene ends with a hand-back; short < full; breaking off at any shot, with any participant leaving, leaves nothing behind (camera, lighting, sound, parts, controls compared before and after); flashes per second counted.
**Viewer:** strips of ten pictures a second over the whole scene, with the real costumes and poses, looked at one by one; then the short version, the victim's view, several victims, a phone, and flashes off.
**Live test:** `tests/live/scenes.live.luau` does the breaking off, every 0.9 s of a scene, as caster and as victim, and compares camera, light, body, locks and arena.
**A person in Studio:** rhythm with sound; whether 8 to 9 s are right the first time and the short one still pleases the fifth time; FOV above 85; the step back into the shift-lock camera; frame rate on a cheap phone while the world is being built.
