# How to build a character

Written after building Rookie Coach (`Gotham`), who is the example to copy from: whenever this page says "see", open his file.
The design of your character is in [characters/](characters) and [scenes/](scenes); the rules for all are in [CHARACTERS.md](CHARACTERS.md),
[CUTSCENES.md](CUTSCENES.md) and [ART.md](ART.md). Who calls whom: [ARCHITECTURE.md](ARCHITECTURE.md), sections 4 to 7.

**You don't register anything.** A file with the right name in the right folder is found and used. If a file is missing, the shared version plays, so
the character can be played from the first file on. If a file throws an error, that one thing is left out, the error is logged once, and the fight goes on:
read the log.

## 1. The files

| File | What is in it | How big his is |
|---|---|---|
| `shared/Characters/<Id>.luau` | The data: every number, every name. No code | 400 lines |
| `server/Characters/<Id>/init.luau` | What the moves *do*: one function per `Kind` of your own, hooks for the passive, rules of the domain | one file per move beside it |
| `client/Characters/<Id>/Costume.luau` | Clothes on a standard body | 1 file |
| `.../Poses/` | Animations by name | 5 files |
| `.../Effects/` | What moves look like, by name of the move | 3 files |
| `.../Sounds.luau` | What they sound like, by name of the move | 1 file |
| `.../Scenes.luau` | Cameras of the cutscenes (exists already) | data |
| `.../Stage/` | What happens in front of those cameras | one file per scene |
| `.../World/` | The inside of the domain, its shell, its half for the clash, private sets for scenes | 4 files |
| `.../Emotes.luau` | Four emotes or five; `Win`; `Lose` (after a lost duel), or instead of it the scene `Defeat`, never both and `Portrait` (a second portrait with things around it) | 1 file |
| `client/Screens/Signs/<Id>.luau`, and a head in `Signs/Heads` | The drawings on the buttons, and what they are known by in every list | 1 file, 12 lines |

A folder with an `init.luau` works like a file; inside an `init.luau` its neighbours are `require("@self/Name")`. Files over 300 lines get split.

## 2. The order that works

1. **Data**, until `lune run tests/run` is green. It tells you in words what is missing.
2. **Server moves**, each with a live test (section 9), without looking at anything yet.
3. **Costume** and **stance**. Idle, Walk, Sprint, Block. From here on you recognise somebody.
4. **Poses of all moves**, contact pose first. Look at each one before you write its effect: a weak pose can't be rescued by sparks.
5. **Effects and sounds** together, move by move.
6. **World, then scenes.** The domain's scene is played in the finished world, so build the world first.
7. Emotes, win pose, first words, titles.
8. Play against the partner in the viewer, read the log, fix.

**The measure for clean is Crown Taker** (`Polgar`), whom Daniel called neat, tidy and clean. Not a template: a loud character stays loud. What to
hold a new kit against:

- One idea runs through every button. Hers is the cord: it pulls her in, through, up, behind. If a move would fit any other character as well, it isn't yours yet.
- Each button is clear from seeing it once: in, through, along, behind, round. Nobody has to know a rule to know what hit them.
- Whatever a rule needs, it shows in the picture (the line on the floor, the sign, the lamp). A rule that only the move list tells is one to take out.
- Effects are thin: lines and arcs in one colour, with one bright point. Between the player and the opponent there is air.

## 3. The data

Shapes are in `shared/Types.luau`. Frames are 60 a second and count from 1; offsets are { right, up, back }, so in front is negative z.

- A move with `Startup = 14` hits for the first time on frame 15. Your contact pose and your effect belong exactly there.
- `Kind` chooses the behaviour. Try the shared ones first (`server/Fight/Behaviours`), the head of each file lists the data it reads:

| Kind | Does | Reads |
|---|---|---|
| Strike | wind up, hit (or several `Hits` one after the other), recover | Hit, Hits, Params.MissRecovery (longer if nobody was touched) |
| Barrage | the same hit many times, then a last one | Every, Params.Hits, Params.Last |
| Projectile | throws one thing where the camera looks | Params Speed, Range, Radius, Gravity, Bounces, SteerDegreesPerSecond, Pierces |
| Grab | catches the nearest, holds, then does the damage | Params HoldFrames, HoldOffset, HoldPose |
| Counter | stands open and answers whoever hits it | Counter, Params |
| Domain | the gesture that opens your domain | Domain |

- Movement, armour, i-frames, facing and speed are carried out by the runner from the data. Don't write them again.
- `Air`, `Again` (second press in a window), `With` (another button during the wind-up), `Chain` (what it may be cancelled into) change what a button means. Both sides read them, so the player's screen is right before the server has answered.
- Labels: a skill that can't be blocked must say so on its button. A test checks.
- `Plays` (10 to 46 letters) says how the character plays, `Does` (6 to 33) what a button is for. If you can't say it in 33 letters, the move has two ideas: take one out. Both stand in the character select and in the table in CHARACTERS.md, section 2.
- `Hint` (up to 240 letters) explains the move in two to four whole sentences: what it does, then when to use it or what a second press does, then how the other one gets out of it. "Dash forward and hit your opponent seven times. They are still stunned at the end, so you can keep punching afterwards. It can be blocked." How we write: GAME.md, section 12. After changing either, run `lune run scripts/kit_tables`.
- `Lesson` is what the character's own lesson can't read from the numbers (GAME.md, section 8). `Awakened`: the one skill of the second kit it ends with. `Moves`: for each of the four skills, R and that one
  a sentence, `Say`, that stands under "Press 1 to use <the move>" and says what the move does or when to use it. Write it as tutorials do: one or two whole sentences, "you", who is hit by name ("your opponent"), no riddle and no joke. For the button write `{press} {key}` ("{Press}" at the start), never a key. `tests/specs/lesson.spec.luau` knows the limits. The rest only where the plan guesses wrong:
  `King` (what he does: Stand, Block, Strike, Away, Run, Busy), `Studs` (how far away), `Counts` ("Hit" or "Use"), `Needs` (the follow-up that has to land), `Times`, `Back` (the move the button has the second time), `First` (another skill before it), `Again` (press again after so many seconds; a move with a window of its own uses that), `Hold`, `Wait` (it strikes only so many seconds later), `Hurt` (it heals).
  Then `ONLY=<Id> TELL=1 lune run tests/live/run lesson_double`: the double has to manage every step. And `ONLY=<Id> TELL=1 lune run tests/live/run lesson.live`: so does somebody who only follows the screen.
- Start from a way of fighting people know ("the archetype"), and keep its buttons where they are: the pull, the counter, the second press. What is new about your character is how it looks and what it says, and one rule of its own.
- `Params` is yours. Every number of a behaviour of your own goes there, none into the code.
- After changing data run `lune run scripts/kit_tables`: it writes the tables in `docs/v3/characters`.
- `Sparring` tells the partner how to play you: `Range` (studs it likes to keep), `Openers` (thrown out to start something), `Punishes` (when the other one has missed), `Finishers` (when somebody is stunned or nearly down), `Avoids` (never, e.g. a move that needs a second human), `Reach` (studs, for moves whose way is not in `Motion` or a `Shape`: otherwise it thinks they reach 5). It presses the same buttons a player has, so if it can't use a move, look at the data first.

**What Polgar's cords brought with them** (free for everybody):

| In the data | What it does |
|---|---|
| `Hold = "Move"` with `Params.Rope` | The button held: goes on as that move, if there is something to hold on to. `Params.Tap`, `TapWall`, `MissCooldown`, `Swings`, `BetweenSeconds`, `SwingCooldown` |
| `Motion = { Kind = "Zip", Speed, Distance, Short, Exit }` | Straight to the target or the point of the cast, up and down as well, stops `Short` studs before it |
| `Motion = { Kind = "Swing" }` | A pendulum round the point of the cast |
| `Loose = true` | Jump and dash end the move, and the speed goes with them |
| `StopAtTarget = true` on a `Leap` or a `Rush` | Comes down in front of the one it is aimed at, not behind. A rush out of a jump stops over whoever stands beneath it (`RoomAhead.FROM_A_JUMP`) |
| `blow.Scene = "Name"` (server) | This blow plays that scene of the character instead of the finisher |
| tag `Grip` on a part | A cord catches here although the part isn't solid map (crowns in her hall) |
| `Data.Stun` in `<Move>Hit` | How many frames the victim is held |

**What Gukesh brought with him** (free for everybody):

| Where | What it does |
|---|---|
| Nothing counts the characters | Texts, the last page in town and the shelf work with any number. Write "all characters", never a number |

**What Botez' sisters brought with them** (free for everybody):

| Where | What it does |
|---|---|
| `Styles.X.Name` in the data | What the move list calls this way of fighting. Its skills are listed under it |
| `Styles.X.M1.LastShape` in the data | Another shape for the last punch in that style, e.g. all the way round |
| `Idle:X`, `M1_1:X` in `Poses`, `Effects`, `Sounds` | The pose, effect or sound of that name in the style X only; without it the plain name counts |
| `Beside = "X"` in the data | On the shelf of the character select a second figure stands next to the first, in the style X, and shows the skills only X has |
| Cue `"Owner/Effect"` | An effect that belongs to another character: whoever throws the sisters' queen back plays theirs |

**What the Pigeon brought with it** (free for everybody):

| Where | What it does |
|---|---|
| `Face.Own` | A head that isn't a head: put a function in there under your id and set the attribute `FaceOf` on the head; every expression goes to it instead of to brows, eyes and mouth |
| `Poses/Steady` (Pigeon) | A head that stays where it is in the air while the body moves under it, worked out from the pose itself |
| `Flock` (Pigeon) | Many small animals from few parts, one call for each picture. Lent from the pool, so a domain full of them costs nothing on the server |

**What the Night Magician brought with him** (free for everybody):

| Where | What it does |
|---|---|
| `domain:LetOut(fighter)` (server) | One of those inside goes home before the domain ends; it goes on with the rest |
| `Report.judged(seconds)` (client) | A move asks where a player looks: for so long the server hears of every turn of their camera, also from somebody standing about. Call it on the wind-up |
| Label `LOOK AWAY` | On the button of a skill that turning the camera beats |
| `Kit/Numbers.write(number)` | Every number of health or damage on a screen goes through it, so that they can lie where he says so (`Numbers.confuse`) |
| Expression `Laugh` | Eyes shut, mouth open. `Grin` is wary, this one isn't |
| `Heartbeat` of a costume | Doesn't run on the doubles in a scene. Cloth that hangs by its own sums must be laid by the stage in every shot (`Tal/Stage/Props.cape`) |

**What Anna's cow brought with it** (free for everybody):

| Where | What it does |
|---|---|
| `Styles.X.Stature = { Girth, TurnDegrees, NoBlock, EyeStuds }` | What a style does to the body itself: how wide it is to be hit, how fast it turns, that it can't block (the button says why), how high the camera sits. Server and client read the same table (`shared/Core/Stature`) |
| `Motion.SteerDegrees`, `Motion.Exit` on a slide | It can be steered a little while it lasts; the speed that is left over at its end |
| `Own.expectStyle(style, slots, special)` | The buttons of a new style count on the own screen with the move that brings it; taken back if the server says nothing about it |
| `Hitbox.find(..., true)` as the fifth argument | For something that runs by itself and that everybody sees coming: only where people are now counts, not where the attacker saw them |
| `Double(double)` in `Costume.luau` | Called for each double of theirs in a scene, for whatever comes along with them |
| `Animator.playing(body, layer)` | The name of the clip on a layer, for something that moves with its owner |

## 4. A move on the server

A behaviour is a function that runs from top to bottom. When the fighter is hit, it simply never comes back from the wait it is in.

```lua
return function(cast: FightTypes.Cast)
	cast:Say("TheRook")                       -- subtitle, a name in Lines
	cast:Startup()                            -- until just before the first active frame
	local struck = cast:Sweep(cast.Move.Active) -- everybody in the shape, each once; who was really hit
	if #struck == 0 then
		cast:Turn("RookThrow")                -- goes on as another move of the data
		cast:Startup()
		cast:Shoot({ From = cast:Muzzle(), Speed = 90, Range = 90, Radius = 2, Look = "RookThrowShot" })
	end
	cast:Recover()
end
```

See `Rooks.luau` (grab or throw), `EnPassant.luau` (timing), `Takeback.luau` (going back), `DiscoveredAttack.luau` (something that stays and strikes later).

- **Nothing after a wait may be needed for tidying up.** What must happen in any case goes into `cast.Maid` before the wait.
- Something that should still happen when he has been interrupted (a rook already in the sky) goes through `Fight/Delayed.strike`, not through a wait.
- `cast.Landed[victim]` is the outcome per victim: "Hit", "Blocked", "Parried", "Dodged" ...
- Damage only through the cast, `Hits.deal` or `Hits.hurt`; healing `Hits.heal`; never `Humanoid.Health`.
- `cast:Show("Name", data)` runs the effect `Name` on every screen nearby. Send ids and numbers, no instances.
- `fighter.Memory` is your notebook. It is emptied on a K.O. unless the key starts with "Keep". Never keep a fighter in a module variable without weak keys: two of the same character must not share anything.
- `Starting(fighter, cast)` may change numbers of this one use (`cast.Move` is a copy). That's how his awakened punches get longer.
- `CanStart` returns `false, "Reason"`. The reason is one word that the interface has text for. Used today: Cooldown, Busy, Stunned, Airborne, Meter, NoTarget, Nothing, NotNow, Locked (slot traded away), Pinned, Zugzwang, Misfire, DomainUsed, NoDomain, and Missing: nobody has written this Kind yet.
- A passive that changes damage goes into `BeforeHit`; one that remembers goes into `AfterHit`. Both are called for the attacker and for the victim: ask who you are first.
- The domain's rules are the table `Domain`: `Opened` (the guaranteed effect, while everybody is still locked), `Step`, `Acted`, `Hit`, `Closed`. Multiply what you do by `domain:Affects(fighter)`: Fischer's character is partly immune. Pure arithmetic belongs into `shared/Core/<Name>` with unit tests, see `GuessRating`.
- Titles: `Events.Deed:Fire(fighter, "TitleId", 1)`.

## 5. Poses

You don't write joint angles. You say where hands and feet are (studs from the floor under the body, x right, y up, z back), how the body leans, and where the head looks.
`Anim/Posture.luau` works out the joints.

```lua
local HIT = {
	Root = { -14, -40, 0, 0, -0.5, -0.5 },  -- lean (forward is negative), turn (left is positive), tilt, then x, y, z of the hips
	Waist = { -8, -20, 0 },                 -- the chest on top of that
	Look = { -2, 0, 0 },                    -- the head, whatever the body does
	LeftHand = { -0.05, 4.1, -2.7, -1, -0.4, 0.1 }, -- where, and which way the elbow points
	LeftWrist = { 72, 0, 0 },
	RightHand = { 1, 3.4, -0.2, 0.8, -0.3, 1 },
	LeftFoot = { -0.65, -1.35, 0, 0, 6 },   -- x, z, how high, up on the toes (negative), turned
	RightFoot = { 0.7, 0.85, 0, -40, -20 },
}
Jab = Clip.new(24, { { 0, GUARD }, { 7, WINDUP, "Out" }, { 11, HIT, "In" }, { 14, PAST, "Out" }, { 24, GUARD, "InOut" } },
	{ Contact = 11, Faces = { { 0, "Fierce" }, { 11, "Shout" } } })
```

- `LeftLeg = { x, y, z, knee, ankle }` and `LeftArm` in degrees are for limbs that touch nothing (in the air). Knees are negative.
- **`Contact`** is the frame of the hit. If the move's timing changes later, the animation is bent so that Contact still falls on the first active frame.
- `Clip.new` counts frames, `Anim.Length` is in seconds.
- `Anim.play(..., { Time = function() return seconds end })`: an animation that follows something else than the clock, e.g. the angle of a cord.
- Whole turns must be said: `Spin = { 360, 0 }` in a key.
- Reach: the middle of a hand gets about 1.7 studs from the shoulder. Ask for more and the arm is only stretched. For a longer blow move the hips (`Root` z) and put the front foot out.
- **What makes it look alive:** the wind-up goes the other way and is held; "Out" into it, "In" into the contact; two or three frames past the contact; hips first, then chest, then hand (give them different keys). A pose where both arms do the same thing looks like a doll.
- **Faces:** Calm, Fierce, Shout, Hurt, Shock, Smug, Grin, Laugh, Shut. Brow slant above 0 is angry, below 0 worried.
- Names that replace the shared ones: Idle, Walk, Sprint, M1_1 to M1_4, M1_Uppercut, M1_Downslam, DashFront, DashStrike, DashBack, DashSide, AirJump, AirJumpLand, Block, Parry, Domain, Win, Portrait. At least Idle, the four punches, AirJump, Block and Win should be yours. Everything else is found by the name of the move.
- **The second jump** (`AirJump`, FEEL.md, section 2) is a must: a test looks for `Poses/AirJump.luau`, `Effects/AirJump.luau` and `AirJump` in `Sounds`, and
  `SecondJump = { Name, Hint }` in the data. Until you have them a plain one plays. It is the smallest place in which to say who somebody is, so one idea:
  what lifts them? About 30 frames; the body is up after 12. The outline must be yours by frame 5. Bring the legs to something like falling at the end, because the
  flight may go on. `AirJumpLand` (upper body only, 18 to 24 frames) if the landing is part of the joke. In the effect `cue.At` is where the feet were, looking
  the way of the flight, and `cue.Data.Direction` the stick. The body has left by then: draw what stays behind. Keep it out of the player's own view upwards.
  `viewer move AirJump --character <Id> --views side,player --frames 9` shows it in play.
- `Anim/Shared/*` has poses for being hit, thrown, stunned, frightened, walking: use them for victims (`LookUp`, `LookAround`, `NoseToNose`, `SlidesBack` ...) rather than writing them again.
- The Animator leaves the legs to walking while he moves, except when the move carries him. Don't put anything important only into the legs of a move one can walk with.

## 6. Effects

`Effects` returns functions by name; each gets a `Cue` (`client/ClientTypes.luau`).

| Name | Played |
|---|---|
| `<Move>` | when the move starts, on the player's own screen at the press |
| `<Move>Hit` | per victim, at the hit. The general impact is drawn already; add only what is yours |
| `<Move>End` | when the cast is over |
| `<Look>` and `<Look>End` | a shot or minion with that `Look`. `cue.Data.Each(function(at, dt) end)` gives you its place in every frame, `cue.Data.Said(function(cue, data) end)` what the server says to a minion |
| any other name | `cast:Show("Name", data)` on the server |
| `AirJump` | at a second jump, on every screen when that body goes up |
| `Block`, `Aura`, `Status<Id>` | while blocking, while awakened, while a status lasts |

- `cue:Wait(frames)` is the only waiting allowed: it follows the fighter's own time, so hitstop and slow motion hold your effect too. For things drawn in every picture use `Hands.draw(body, frames, function(frame, t) end)`, same clock.
- For things that no longer belong to a body (dust, a rook lying about) `Timeline.add(seconds, draw, over)`. **Same t, same picture**: no adding up from frame to frame.
- Everything goes into `cue.Maid`. A cast's maid is cleaned when the cast ends, so what should stay longer (cracks, a fallen rook) goes on a Timeline of its own.
- Building blocks: `Fx` (impact, star, ring, streaks, squares, debris, crack, dust, square and arrow on the floor, afterimage, trail, flash, tint), `Ink` (flat spikes, stars, frames), `Paper` (squares and chips that fall), `Pool` (single parts), `Pieces` (six chess pieces, ten props), `Digits` (glowing numbers), `Hands` (where hands and feet are).
- Take parts from `Pool` and give them back. A model from `Pieces` or `Build.model` has an anchored root: move it with `PivotTo`, hang it on a body with `Build.attach`, destroy it when done.
- Multiply counts by `cue.Detail`. It is 1 close by on a computer, less for people far away, on phones, and when the picture is full. A big skill may use about 250 parts at once; Gotham's are between 104 and 433 [measured].
- `cue.Mine`: full shake and sound only for the two people involved.
- **One idea per move.** His Knight Fork draws the L on the floor, and that is what people remember. Decide what the picture is and give it a clear shape; then add at most two small things.
- **Nothing between the two of them.** The straight way from the one to the other, and from each to their camera behind them, belongs to the fighters (FEEL.md, section 8b).
  A big picture goes beside, behind, over or under them: tables at the four corners, not in front; a cut that goes round somebody at 6 studs, thin, not over them at 4.
  Light that has to stand there is see-through with a solid edge (`Clear` in `Pieces.piece`). Whatever is in the way all the same is thinned out by the shared layer and then
  looks weaker than you drew it. `lune run tests/live/run cover "<Id> keeps"` tells you who doesn't see whom, when and for how long.
- **Colours carry meaning:** brass is the hit of everybody, mint a parry, red danger and mate. Your own two colours are for the rest. Dark things need a light edge against the green floor.

## 7. Sounds

`Sounds` maps names to layers of sounds; `<Move>` and `<Move>Hit` are played by themselves, others with `Sounds.play(name, at, { Character = Id })`. `Voice` are the knocks under the subtitles,
`Awakening` is a small score for the `Sequencer`. **Never write down an id from memory.** Take the ones in `Sound/Library.luau` or one from a public page that says it's free, and write the source
beside it. Nobody has heard any of it yet, so every mix is a guess on paper: say so in the report.

## 8. Costume

See `Costume.luau`. `Dress(model, maid, colors)` welds parts to a standard body and returns the ones others need by name (a cap that flies off, headphones that get put on).

- Colours from `colors` (Main, Accent, Ink), because players can buy others. Skin and hair are your own.
- 25 to 45 parts. The big shapes first: the outline in black must be enough to tell all of them apart.
- `Face.build(model, look)` paints brows, eyes and mouth. Never a likeness, a logo or a club badge.
- `Piece` is what is left of him after a K.O.
- `Awaken(body)` and `Calm(body)` change it and change it back.
- Hands need room: check the block, the walk and the face palm with the costume on. Sleeves and shoulders are where things cut into each other.
- Put the parts into a `Folder` in the model, not straight beside the limbs (`Gukesh/Costume.luau`): an afterimage copies every part that lies directly in the body, and with the clothes that was 90 instead of 15. Twenty of him went over the limit for effects that way.

## 9. Scenes

Camera first (`Scenes.luau`, data), then the stage. Coordinates: the floor under `Cast[1]` is 0, 0, 0 and he faces negative z; `Cast[2]` stands at 0, 0, -16 facing back.

```lua
["The rook"] = function(stage: ClientTypes.Stage)
	stage:Pose(1, "Winces")                       -- who, which pose; { At, From, Speed, Mirror }
	stage:Pose(2, "LookUp", { From = 0.6 })
	stage:Sound("SceneHouse", 0.35)               -- seconds into the shot
	local rook = Pieces.piece("Rook", 24, LOOK)
	rook.Parent = stage.Folder
	stage.Maid:Add(rook)
	stage:Each(function(t)                        -- where is everything at t seconds?
		rook:PivotTo(spot * CFrame.new(0, 60 * (1 - (t / 0.35) ^ 1.6), 0))
	end)
end
```

- **Always ask for `stage.Cast[2]` before touching it.** People leave.
- `Stand` in the camera data puts the doubles; `false` leaves somebody out (close-ups of a hand). If the audience should fear for somebody, keep them in the picture until it happens.
- `stage:World("Name")` puts this shot into one of your `World.Sets`, or `"Void"` for black. The set is far away from the map, so nothing of the map shines in.
- `stage.Close` is false for people who only watch from outside: draw nothing in front of a lens there.
- `stage:Lens(t)` is where the camera is: hang things that fill the frame on it. `HeroHand` is a hand with fingers for close-ups.
- Things that stay for the next shots go into `stage.SceneMaid` and `stage.Memory`, but a shot must survive if the one before never ran: that happens to everybody who joins late and in the short version.
- `OnVictim = true` on a shot: with several victims each sees themselves in it.
- **What gave his scenes weight:** hard cuts, not flights. One black, silent shot before the reveal. Something tiny in a very wide shot. The thing that falls lands *late*. A face lit from the front. Never more than one moving thing plus the camera.
- Text that belongs to the scene goes into `Title` and `Caption`; the interface draws it.
- Every shot needs an answer to "what does one learn here?". If there is none, cut it.

**Many parts at once** (`Stage.Ahead`): a frame that makes hundreds of parts can be felt. What a shot needs from its first picture on (a set, a row of
kings, a dome) is named there by scene, and `Scenes/Shelf` makes it beforehand, 26 parts a frame: as soon as G is ready, or during the gesture of a domain. The
shot takes it with `Shelf.thing(name, maker, maid)`; whoever was quicker gets it made on the spot. The ink of impact frames and the light round a body are
spread over frames by themselves, for everybody. `tests/stress/hitches` shows the frames that make most, with `MAKERS=1` who it was.

**The world** (`World/init.luau`): `Build` runs during the wind-up, a few parts per frame (yield between groups). `Lighting` is a table; `Shell` what outsiders see, and it may return a function that is told how whole the shell still is;
`Side` half of the room for a clash, on the side it is told, and it may return a function that is told where the seam is; `Break` 0.6 s at the end; `Cues` answer `domain:Show`. What isn't there is filled in from `PlainWorld` in your colours.
Budget: about 400 parts when `Quality.limits().Detail` is under 0.6, up to 1000 above it, `Side` half of that. One long slab is cheaper than ten squares: his dark squares are one slab on phones.

## 10. Looking and checking

```
tools/viewer/viewer model <Id>                    the costume from six sides;  --faces  every expression
tools/viewer/viewer pose <Move> --character <Id> --frames 10
tools/viewer/viewer move "0 One" --character <Id> --against Gotham --distance 5 --views side,player --quick
tools/viewer/viewer move "0 One" --character <Id> --awake          an awakened move
tools/viewer/viewer move Emote --emote <EmoteId> --character <Id>
tools/viewer/viewer scene <Id>.Domain --quick     every shot;  --as Victim  --as Watcher  --short  --victims 5
tools/viewer/viewer scene Shared.ClashOpen --character <Id> --against Gotham
tools/viewer/viewer smoke --seconds 60 --ping 200 --loss 5 --characters <Id>,Gotham
lune run tests/live/run <Id>                      your live test
scripts/check.sh                                  before you say that anything is done
```

- **Open every picture.** The commands only fail when a script fails, never because something looks bad. Look at it small first: if you can't read the move at the size of a stamp, the pose is wrong.
- Look from the player's own camera too. From the side everything looks good; from behind, his back covers half of it.
- Live test: `tests/live/gotham.live.luau` is the example. `Arena.new()` starts the real server with one watching client, `arena:fighter(id, x, z)`, `arena:cast(fighter, move, target)`, `arena:frames(n)`. Test every rule on your page and end with "nothing went wrong on the way" (`arena:errors()`).
- `tests/live/scenes.live.luau` breaks scenes off everywhere. Add yours to its list.

## 11. Things that cost me time

| What happened | Why |
|---|---|
| A rook sank into the floor while it was being moved | Loose parts fall a little between two frames. Roots are anchored now; if you build something without `Build.model`, anchor it |
| The worried face looked furious | The slant of a brow: above 0 is angry |
| Parts of an effect disappeared for good | Parked far *below* the map, where the engine destroys what falls. `Pool.Away` is far above |
| An effect stopped in the middle of its move | It was in the cast's maid and the cast was over |
| Everything ran on during hitstop | `task.wait` instead of `cue:Wait` |
| Nothing at all was drawn, without an obvious error | A wrong `require` path in one file takes the whole module with it. Look for the first warning in the log, not the last |
| A tiny thing in a data file crashed the unit tests | Files in `shared/Core`, `shared/Config`, `shared/Characters` and `Scenes.luau` run without Roblox: relative requires only, no `Vector3`, no `Color3` |
| The loser of a clash stood over nothing for a moment | The new room was only built when the scene was over. Build the next thing before you take the old one away |
| A victim was missing from the picture at the best moment | The shot's `Stand` listed only the caster |

## 12. When is it done?

- [ ] Every move: wind-up, contact, follow-through and aftermath can be told apart in a still picture in black
- [ ] No two moves share a wind-up, the idle is nobody else's
- [ ] Air versions, awakened kit, block, dashes, win pose, four emotes
- [ ] Domain: world, shell, break, `Side`, all scenes full and short, as caster, victim and watcher, with one and with five victims
- [ ] Every rule on your page has a test; a K.O., a stun and somebody leaving in the middle of each move leave nothing behind
- [ ] The partner uses all of it (`viewer smoke`, `tests/live/run sparring`)
- [ ] No real name, no id and no picture that belongs to somebody else anywhere a player can see it
- [ ] The report says what only a person can judge
