# Cutscenes: domains, awakenings, finishers

Daniel's wish: *"cut scenes, modelled after the actual domain expansions in the animes"*. So these are directed scenes that fill the screen: a gesture, a
line, silence, the world folds away, the reveal, the guaranteed hit. The rhythm and the scale come from the anime; **every picture comes from chess**.

- The shot lists: [Rookie Coach](scenes/gotham.md) · [Knight Visitor](scenes/witty.md) · [Bored King](scenes/magnus.md) · [Quick Draw](scenes/hikaru.md) · [Cold Warrior](scenes/fischer.md) · [Wild Card](scenes/niemann.md) · [clash and Double King Walk](scenes/shared.md). They are final: what the
  viewer sees, hears and reads, per shot, with times.
- The cameras, lengths and places of the figures are data: `client/Characters/<Id>/Scenes.luau`, `client/Scenes/SharedScenes.luau`. What the server needs to know (length, marks) is in the character's data file under `Scenes`; a test keeps both in step.
- Building them: ARCHITECTURE.md, section 7.

## 1. How a domain is told

Nine beats. A scene may stretch or skip one, but never change the order, and never lose beats 3 and 6.

| # | Beat | Seconds | What makes it work |
|---|---|---|---|
| 1 | The gesture | 0.5 to 0.75 | One hand, large, in the middle. `HeroHand`. Nobody else has this gesture |
| 2 | The call | 0.5 | **"Set the board."** Same words for all, spoken in character. This is the moment to run |
| 3 | Silence | 0.3 to 1.4 | Everything off, music too. The most expensive thing in the scene |
| 4 | The world folds away | 0.2 to 1.2 | Each one differently: a lid closes, a line cuts, the ground sinks |
| 5 | Wrong place | 0.5 to 1 | Something small and exact that doesn't belong here |
| 6 | The reveal | 1.2 to 1.8 | Very wide, a tiny figure for scale, one landmark as big as a building. Title |
| 7 | The rule | 1 to 1.5 | The victim's face or hand: what this place does to them |
| 8 | The guaranteed hit | 0.3 to 1.2 | Lands, always, and is the domain's own rule, not plain damage |
| 9 | Hand back | 0.35 to 0.8 | Camera goes over the shoulder, music drops on the first beat, both can move on the same tick |

**Awakening:** 3.2 to 4.8 s, only the caster is locked: a small everyday thing (a clock, a yawn, a chair), then the change, then a look into the lens.
**Finisher:** 4 to 6.2 s: contact held still, a detour, the end lands late, the winner has already turned away. No blood, no broken bodies: kings fall over.

**Style of the camera:** hard cuts on the beat; a move only when it says something (arrive, reveal, close in). Few long shots rather than many short ones. Wide FOV 80 to 95 for scale, 25 to 45 for faces and hands. Never both a strong turn and a strong zoom.
Text sits calm. No lens flares, no slow-motion blood drops. Speed lines only where something is fast: they come from the point of contact or run along the way it flies.

## 2. All scenes

Seconds. "Free again": when those involved can act.

| Scene | Full | Short | Locked in full | Marks (full / short) |
|---|---|---|---|---|
| Rookie Coach · Guess the Rating | 8.0 | 2.35 | 6.75 | Swap 1.25 / 1.25 · Rule 6.7 / 1.6 · Return 7.2 / 1.95 |
| Quick Draw · One Plus Zero | 8.6 | 2.85 | 7.35 | Swap 1.45 / 1.45 · Rule 7.25 / 2.45 · Return 7.8 / 2.45 |
| Bored King · The Endgame | 8.0 | 2.85 | 6.75 | Swap 3.15 / 1.75 · Rule 6.0 / 2.45 · Return 7.2 / 2.45 |
| Knight Visitor · The Mothership | 8.5 | 2.85 | 7.25 | Swap 2.95 / 1.65 · Rule 5.7 / 2.45 · Return 7.7 / 2.45 |
| Wild Card · All the Stars Aligned | 7.45 | 2.45 | 6.2 | Swap 1.25 / 1.25 · Rule 4.2 / 2.05 · Return 6.65 / 2.05 |
| Wild Card · The Round (each round) | 2.9 | 1.2 | 2.9 | Always short after the first of a domain |
| Crown Taker · The Hall of Kings | 8.4 | 2.85 | 7.15 | Swap 1.75 / 1.45 · Rule 6.5 / 2.4 · Return 7.8 / 2.45 |
| Crown Taker · Twelve and a Half (the thirteenth round) | 4.9 | 2.8 | both | Hit 3.35 / 1.55 |
| Cold Warrior · Not My Board (walks into a domain) | 4.8 | 1.0 | 4.8 / nobody | Short locks only him |
| Cold Warrior · The Empty Chair | 5.2 | 2.7 | 3.95 | Hit 3.5 / 1.95 |
| Awakenings: Versus the World · Half an Hour Late · Sits Up Straight · The Big King · Still Leading · Six-Nil · Twelve and a Half | 3.7 · 3.75 · 3.92 · 4.25 · 4.8 · 3.25 · 4.4 | 1.9 · 1.7 · 2 · 1.8 · 1.5 · 1.75 · 2.7 | caster only | |
| Finishers: Three Hundred?! · King Toss · Resign · My Gambit · Speaks for Itself · Standing Ovation · Check | 6.2 · 4.05 · 5 · 4.1 · 3.95 · 4.8 · 4.3 | 2.15 · 2.2 · 1.9 · 2.1 · 1.95 · 1.8 · 2.6 | both | Hit, see data |
| Two Boards (clash) | 4.0 | 1.4 | 4.0 | Swap 1.8 / 0.4 |
| One Board (clash ends) | 1.7 | 1.7 | 1.7 | Rule 0.95 |
| Double King Walk | 5.3 | 1.6 | 5.3 | Hit 4.2 / 0.6 |
| Signature cuts, section 9 | 0.5 to 2.4 | none | both | |

**Marks:** *Swap*: bodies move to the domain slot, always while the picture is covered. *Rule*: the guaranteed effect starts. *Hit*: the damage. *Return*: everybody can act (the last blend runs on). The server acts on its own clock at the marks, whatever a client shows.

**The Double Bongcloud** is called **Double King Walk** in the game (the usual name comes from drug equipment). It's played as the most serious stand-off of the game until one of the two starts laughing.

## 3. Full, short, off

The server picks one version for everybody involved, because everyone has to be free on the same tick. **Full** if all of these hold, otherwise **short**:
1. none of those locked has chosen Short or Off;
2. at least one victim hasn't seen this scene in this session (awakenings and scenes without victims: skip this rule);
3. the caster's last full version of this scene is more than 180 s ago;
4. finishers: the caster's last full finisher is more than 60 s ago;
5. it isn't a duel. Exception: the finisher of the deciding round.

Setting **Cutscenes**: *Full* (default) · *Short* · *Off*: your own live camera stays, no bars; you stand still for the short time because the others need the same start. Titles and lines still come.
**Skipping:** only when no other player is involved (dummies, training, own awakening): hold jump for 0.4 s jumps to the last shot.
**Three domains in a row** may lock the same victim only once per 20 s; the following one is refused with "They just came back".

## 4. Who sees what

| | Caster | Victims | Others |
|---|---|---|---|
| Wind-up (1.25 s) | Scene camera, rooted; a hit cancels and leaves half the meter | Own camera, free. Warning: ring on the floor, sign at the edge of the screen, the call. 40 studs to get out | Own camera |
| Scene | Locked, safe | Join with the first shot after the wind-up, locked, safe | **Never lose their camera.** They see the shell and hear the call within 80 studs |
| Awakening | Locked, safe | Nobody is locked; within 12 studs nudged away | See the figure do it, small version of the effect |
| Finisher | Locked, safe | Locked, safe from others | See both figures and the last picture (the king falls) |

- A stage can tell apart `Viewer` = Caster, Victim, Watcher. Only two uses: the victim gets the close-up of their own hands where the notes say so, and subtitles are addressed to the right person.
- **More than one victim:** the one the caster last hit, otherwise the nearest, plays the victim's role (`Cast[2]`); the others stand in an arc on the same 16-stud circle and are in the wide shots.
- **`OnVictim`:** a shot about the victim shows each of several victims themselves: for that one shot they change places with `Cast[2]` on their own screen.
- Costumes, titles and colours are those of the real players.

## 5. The five insides, and the clash

Every slot: floor of radius 60, wall; server only. The rest is built by `World.luau` on the clients inside, during the wind-up, a few parts per frame. Budget: about 400 parts with the Effects setting on Low (phones), up to 1000 above it, half of that for one side of a clash, 6 emitters, 2 lamps. They stand still, are anchored, throw no shadow and nobody else's world is in view, so they cost less than the town outside. The studio has 416 on Low, 953 above, 209 to 309 as half of a clash [measured in the viewer]. Whoever has no World gets a plain one in their colours (`Scenes/PlainWorld`), so every pairing of a clash works.

| World | Built from | Moves during the fight | Leaves by | Outside (shell, 100 health, breakable) |
|---|---|---|---|---|
| Guess the Rating | Violet checker floor, five rings of glowing windows, ring light, chat wall, rating over each victim | Windows flash with each hit; the wall leans in 1 stud per 100 points lost; under 600 all windows show the same face palm | Windows go dark in blocks, ON AIR off, lid opens | A box lid with ON AIR; the rating in big digits |
| One Plus Zero | Black mirror floor, dial of 150 studs, eight trees of arrows, a small clock over each head | Acting stops your clock and starts the others'; trees lose branches | The amber flag falls, the dial cracks from the middle, hard cut | Glossy black dome, one giant second hand |
| The Endgame | Marble board to the horizon, tower of captured pieces, one chair, four pieces beside each victim | Every 4 s a line shows the next piece to go; it snaps; the outer squares fall: 60 → 35 studs | Dark squares fall first, then light ones, the tower last | No dome: the board lies open on the map, figures as still silhouettes |
| The Mothership | Silver grass, crop circle board, ship disc with 8×8 lamps, ghost knights | A beam of 14 studs wanders; its squares glow 0.8 s before; low gravity only in the beam | Lamps out row by row, the ship tilts away, gravity returns with a thump | The ship hangs low over the place, its light a cylinder |
| All the Stars Aligned | Show stage, results board, coaster track of 60 pieces, lamps, star dots | The car's position is his progress; the board mixes names; the spotlight follows whoever leads | Win: the tent opens. Loss: work light on | Striped show tent; the score in lamps |

**Fischer inside:** a circle of 4 studs of plain wooden floor goes with him, in which nothing of the domain applies.

**Two Boards.** Both halves side by side, the seam between them is the score: 3.75 studs per hit, 16 hits. At a lead of 8 the loser's landmark leans. Two drums, one side asks, the other answers; last 3 s in double time, and the seam grows wider, not brighter. The winner's world folds the other over (`One Board`), then his domain runs in full. Tie: both halves fall open, **ADJOURNED**.
Each owner builds only his own half (`World.Side`): five halves make all ten pairings. The seam itself and the two half shells outside belong to the shared layer (`Scenes/TwoShells`): one bright arch in Ivory, the same for everybody, because it is the score and has to be read at a glance. An owner may dress their own edge of it (`Side` is told where it is); the studio puts a row of window frames there.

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
| Hit during the wind-up | Gesture breaks, a wooden "clack", one square falls. Half the meter stays, again after 4 s |
| The caster leaves or falls during the scene | It ends at once; everybody back, 1 s safe, no damage |
| ... during the domain | The world breaks in 0.6 s with live cameras, everybody returns |
| A victim leaves | The scene goes on without them (`Cast[2]` is nil). Nobody left: end, 75 % of the meter back |
| A client is late | Joins in the middle (server start time). More than 1 s too late: straight to the last shot |
| A client says nothing | The server doesn't wait. Marks and the end follow its clock |
| Something in a stage throws an error | That shot shows only its camera. Everything else goes on. The error is logged once |
| Reset, duel ends, server closes | Like leaving; cameras are returned before any other screen appears |
| Camera hangs | Watchdog: 0.5 s after the planned end the client restores everything whatever happened |
| A wall in the way (scenes on the map) | If the line from the subject to the camera is blocked: mirror the shot left-right; if still blocked: move closer along the line |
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
| Fighters on cables among giants | Uniform, gas, tanks, straps, walls round a town, names, poses | Thread on two chess reels, a scarf, kings as tall as houses |
| The intruder nobody senses | Chains, worm, scar, bare torso | A door, a grey suit, an empty chair |

Names from the anime appear nowhere, not even in names of files that reach the client. Nothing in the Wild Card's or Bored King's scenes refers to the 2022 affair, "for no reason" least of all. No gambling machine, no imitation of a real voice.
**Look twice:** One Plus Zero, shots 5 and 6, and The Endgame, shots 5 and 7: they are closest to their models. If a person thinks "that's just that scene", make the chess object bigger and the dark space smaller.

## 9. Signature cuts

Scenes of 0.5 to 2 seconds that interrupt a fight at its best moment (`server/Fight/Cuts.luau`, numbers in `Config.Fight.Cuts`).

| Name | When | Hero (`Cast[1]`) |
|---|---|---|
| `Strike` | An awakened move with `Cut = true` lands and doesn't kill. The cut plays first, then the blow lands with all its force | Attacker |
| `Answer` | A parry. The stagger of the attacker comes after it | Who parried |
| `LastHit` | The blow that decides a duel, if the finisher doesn't play | Attacker |
| `Collide` | Two awakened fighters hit each other within 6 frames. Shared scene; nobody is hurt, both are thrown back | Whoever was first |
| `Entrance`, `Victory` | Before and after a duel, called by the modes: `Cuts.entrance(hero, other)`, `Cuts.victory(winner, { loserPlayer })`. Pictures only, nobody is locked by them | |

- **Only for the people in it, and seldom:** 40 s between two cuts of a player, 100 s for the same one, never if a third fighter is within 35 studs, never for somebody with cutscenes on Short or Off, in duels only `LastHit`. If a cut doesn't play, the blow lands as always.
- **To give a character one:** shots in `Scenes.luau` under that name (a last shot `Hand back` of 0.1 to 0.2 s), the length in the data file (`Strike = { Full = 1.2, Cut = true, Marks = {}, ShortMarks = {} }`), a table of that name in `Stage/`. No short version. For `Strike` also `Cut = true` on the move. A name that isn't there never plays.

## 10. The kit: how to make a shot hit

Everything here is a function of the `Stage` (`client/ClientTypes.luau`), made by `Scenes/ShotTools`. **All times count in the shot's own time**, and that stands still during a `Hold` or an `Impact`: after an impact at 0.3 that lasts 0.2 s, 0.4 is still 0.1 after the blow. The shot has to be longer by the time it stands still; `stage.Seconds` is what is left. Say `Hold` and `Impact` first.

```lua
local function theBlow(stage: Stage)
	stage:Impact(0.3, Impacts.hit(1, "RightHand"))        -- 2 to 4 drawn pictures; everything stands still meanwhile
	stage:Strike(1, "M1_4", 0.3)                          -- the contact pose of an attack falls on 0.3
	stage:Twos(0, 0.22)                                   -- the wind-up moves 12 times a second
	stage:Smear(1, "RightHand", 0.2, 0.15, SKIN)          -- the fast limb leaves a pointed smear
	stage:Shake(0.3, Vector3.new(0.4, 0.2, 0), 0.25, 4)   -- a jolt to the right and up, 4 degrees of roll, swings out
	stage:Rim(1, BRASS, { Side = -1 })                    -- hard light along his left edge
	stage:Grade({ Saturation = -0.3, Contrast = 0.2 })    -- the colours of this shot
	Air.dust(stage, 0.3, Vector3.new(0, 0, -3), 6)
	Air.shatter(stage, 0.3, Vector3.new(0, 0, -3), 5)     -- the floor tilts up, pieces hang in the air
end
```

| | |
|---|---|
| `Impact(at, pictures)` | Impact frames, see below |
| `Hold(at, seconds)` | Hitstop, or the silence before the blow: figures, camera and everything drawn with `Each` stand still |
| `Strike(index, pose, at, options?)` | An attack that makes contact at `at` |
| `Twos(from, to, perSecond?)` | Poses in steps, for a wind-up. Never for the camera |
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
{ Paper = CREAM, Ink = INK, Edge = BRASS, Point = { Of = 1, Part = "RightHand" }, Zoom = 1.2, Roll = -6, Seconds = 0.07,
	Draw = Marks.all({ Marks.lines(INK), Marks.burst({ INK, BRASS, CREAM }, 0.8) }) }
```
- `Close = { Of = 1, Part = "Head", Studs = 2, Fov = 34, Side = 20 }` gives a picture its own camera: an eye, a fist. The same faces and hands as always, only huge and flat. Only parts within `Around` studs (default 1.2) of that part are drawn, so that a raised hand can't cover an eye.
- For a close-up of a face, give the picture a thin `EdgeWidth` (0.035): that near, the usual outline of brows and hair covers the face.
- A shot with a `Title` and an impact frame at its start: `TitleAt` (seconds into the shot) lets the picture go first, so that no word lies across a face.
- Marks: `lines`, `burst`, `cracks`, `streaks`, `squares` (our halftone is a chessboard), `slash`, `slit`. Your own shapes: a function `(canvas, x, y, random, u)` with `Spike`, `Block` and `Disc`; `Gotham/Stage/Impacts.luau` draws a "!!" and an analysis arrow.
- **Rules.** Two to four pictures, each clearly different: light, then dark, then your colour. 0.05 to 0.1 s each. One sequence per shot, and not in every shot: two or three in a full scene, one in a cut. The pose under it must be the contact, not the way there. Each character has their own shapes and colours; `Scenes/Blows` makes a plain set from the data's colours.
- **Light-sensitive people:** a bright picture counts as a flash. The two per second are shared with `Fx.flash`; one more is shown as its negative. Reds are toned down. With "Bright flashes" off, shake at 0, effects on Low or Roblox's reduced motion, the whole sequence is one soft dark still.

**After a scene** the kit does everything: the doubles are gone, the camera eases back to where the player looked before (or cuts, if the last shot was in a set, far away or facing the other way) and goes round their head. A hand-back shot needs no `Stand`; `stage:Pose` in it plays on the real body.

## 11. How it's checked

**Machine:** times and marks match the data; each scene ends with a hand-back; short < full; breaking off at any shot, with any participant leaving, leaves nothing behind (camera, lighting, sound, parts, controls compared before and after); flashes per second counted.
**Viewer:** first, middle and last picture of every shot, with the real costumes and poses, with 1 and with 5 victims, beside a wall; looked at one by one.
**Live test:** `tests/live/scenes.live.luau` does the breaking off, every 0.9 s of a scene, as caster and as victim, and compares camera, light, body, locks and arena.
**A person in Studio:** rhythm with sound; whether 8 s are right the first time and the short one still pleases the fifth time; FOV above 85; the step back into the shift-lock camera; frame rate on a cheap phone while the world is being built.
