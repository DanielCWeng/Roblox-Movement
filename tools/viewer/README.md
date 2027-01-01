# The offline viewer

Runs the game's real Luau (client, shared and server) in a stand-in for Roblox and draws what it builds, so that
somebody without Roblox Studio can look at a picture and improve it. Nothing in here ships with the game.

```
tools/viewer/viewer <command> ...      from the root of the repo
```

It needs `lune`, `rojo` and `g++`. The renderer is compiled the first time (about half a minute) into
`tools/viewer/.build`, which git ignores. Pictures go to `out/` unless you say `--out path.png`. **Open every picture
you make**: the commands only fail when a script fails, never because something looks bad.

## Commands

| Command | What you get | Example |
|---|---|---|
| `model` | A model from six sides | `viewer model TrainingDummy` |
| `pose` | A pose from a few sides, or an animation as a strip with its hitbox | `viewer pose M1_1` |
| `lineup` | Every character beside the others: from the front, from behind, black and far away, with the number of parts drawn | `viewer lineup --only Gotham,Magnus` |
| `move` | A move or cutscene, frame by frame, from the player's camera and from the side | `viewer move KnightFork` |
| `map` | The arena from named cameras | `viewer map spawn above` |
| `plan` | The town from above as a fight sees it: how wide every way is, what is in the way, and the numbers for it | `viewer plan --out plan.png` |
| `contrast` | All characters before every floor and wall, from the player's camera, and how well they stand out | `viewer contrast Board Avenue` |
| `screen` | The whole screen on a device | `viewer screen --device phone --core` |
| `fight` | Two clients fighting over a network, with a trace | `viewer fight trade --ping 120` |
| `scene` | Every shot of a cutscene, first, middle and last picture, or all of it as a film strip | `viewer scene Gotham.Finisher` |
| `run` | Your own scene script | `viewer run my_scene.luau` |
| `smoke` | Players mashing every key; lists every script error | `viewer smoke --seconds 60 --ping 200 --loss 5 --bay` |
| `list` | Every name the other commands accept | `viewer list` |

A still takes 2 to 5 seconds, a 16-frame strip 10 to 20, `--quick` strips a third of that.

### model

```
viewer model Player                          the character a joining player gets
viewer model Rook --turn 8                   an entry of scenes/models.luau, from 8 angles round
viewer model Arena.RookTower --views front,top   anything in Workspace
viewer model Gotham                          a character id, once Costumes.mannequin exists
viewer move Emote --emote Whiteboard --character Gotham   an emote with its props
viewer model Gotham --faces                  his head with every expression
viewer model any --call Pieces.rook --args "2, Color3.new(1, 0, 0), Enum.Material.Neon"
```

`--call Module.function` draws whatever a function returns, so a new prop or piece can be seen before anything uses it. `--size 768` for bigger pictures, `--fit 0.6` to go closer.

### pose

```
viewer pose Stance                     a still pose
viewer pose M1_1 --frames 10           an animation; the hitbox is drawn on its active frames
viewer pose all                        every pose on one sheet (in v3 each at the middle of its animation)
viewer pose animations                 every animation, one row each
viewer pose KnightFork --character Gotham --on TrainingDummy
```

The game's own animation code plays the pose on the real rig: the old `Poses`/`Library`/`AnimPlayer`, or the new
`Animator.apply(model, character, pose, time)` with `Characters/<Id>/Poses` and `SharedPoses`.

### move

```
viewer move Rook                                          a recipe from scenes/moves.luau
viewer move M1 --length 0.5 --frames 24 --quick           slower, rougher, sooner
viewer move Rook --times 0.25 --views player --still      one full-size picture
viewer move "0 One, 0.5 Q+D" --distance 12                any keys
viewer move Block --hitboxes                              with the game's own hitbox display
```

In a game with several characters (v3) say who does it to whom; the opponent is built through `Fighters.spawn`:

```
viewer move "0 One" --character Witty --against Magnus --distance 10
viewer move "0 G" --character Hikaru --meter            with a full Eval bar
viewer move "0 One" --character Gotham --awake          the awakened moves, without the cutscene first
```

Views: `player` (what they see, HUD included), `side`, `front`, `close`, `top` and others in `viewer list`.
`--target none`, `--distance 8`, `--ping 120`, `--device phone`, `--lock` (shift lock), `--core` (Roblox's own
buttons).

**Keys** are `"<seconds> <action>"`, separated by commas:

| Action | Meaning |
|---|---|
| `One`, `Q`, `Space`, `M1` | tap a key |
| `Q+D` | together; movement keys go down first |
| `F:0.5` | hold for half a second |
| `tap:Leave` | press the on-screen button of that name (a finger or the mouse, as the device has) |
| `!Dummy:Hitboxes:true` | fire a RemoteEvent with arguments |
| `look:90`, `tilt:-20`, `zoom:8`, `lock:on` | the camera |

### map

```
viewer map                                          every camera of scenes/cameras.luau on one sheet
viewer map --from "0,10,40" --to "0,3,0" --clock 18  from anywhere, at six in the evening
```

### plan

```
viewer plan --out plan.png                          red to green: how wide the way is; dark: walls; magenta: small things
viewer plan --tries 6000 --project ../other         more places; another checkout, to compare
```

Reads the ground of the built map stud by stud (`lib/Ground`) and tries dashes, strings, launches and dives from random
places in random directions: how much is open, how wide the ways are, how often something is hit and what, how far one
sees somebody else. `scenes/places.luau` names twenty places that `tests/stress/places.luau` lets partners fight at.

### contrast

```
viewer contrast --out out/contrast                  every surface of scenes/surfaces.luau, 15, 40 and 80 studs away
viewer contrast Board "in the Hall"                 only these; older pictures in the folder count for the rest
```

Every picture is drawn with and without the characters; `lib/contrast.py` compares each body with what is behind it (CIE
Lab) and prints the share of it that is clearly apart, and for the ground its brightness, colour and pattern. Needs numpy.

### screen

```
viewer screen --device all                      phone, small phone, portrait, tablet, laptop, desktop, TV
viewer screen --device phone --script "0 M" --at 0.5 --core
viewer screen --device 1024x768touch,1280x720  any size, held in the hands or with a mouse
```

`--core` draws Roblox's menu buttons, jump button and thumbstick on top, to see what they cover. Under each picture's
name comes a list of slips: cut off by the edge or the notch, panels over panels, writing over writing, text that
doesn't fit, is under 10 px or hardly differs from its background, anything under Roblox's buttons, buttons under 48 px
on touch, buttons a gamepad can't reach. An empty list doesn't mean the screen looks good.

### fight

```
viewer fight trade --ping 80
viewer fight --a "0 W:0.5, 0.6 M1:1" --b "0.4 F:0.8" --distance 12 --pingA 40 --pingB 200 --jitter 20
viewer fight clash --ping 200 --jitter 40 --loss 5 --lock      a bad line, five packets in a hundred lost; shift lock on
```

`--characterA Gotham --characterB Hikaru` choose who they are. Writes `fight-….png` (what each player saw at the same
moments), `-chart.png` (positions, speeds, states), `-trace.csv` (every frame, facing included) and `-summary.txt`
(presses, hits, dashes, corrections, how far screens disagree). The same command always gives the same fight.

### scene

```
viewer scene Gotham.Domain                                 three pictures of every shot, as the caster sees it
viewer scene Gotham.Domain --as Victim --victims 5         through a victim's eyes, with four more beside them
viewer scene Witty.Finisher --shots "Drop" --frames 16     one shot, closely
viewer scene Shared.ClashOpen --short --quick
viewer scene Magnus.Finisher --against Gotham --fps 10     the whole scene as a moving picture, ten a second
```

For the cutscenes of v3. Names of shots and their lengths come from `client/Characters/<Id>/Scenes`. The scene is
started the way the game does it (`Awakenings.give`, `Awakenings.press` or `Scenes.play`). If the server doesn't start it,
or with `--short` or `--direct`, the player gets only the message on the `Scene` channel: then the pictures are right
but nobody is moved to their marks. `--against Magnus` chooses the victims, `--device phone` the screen. Judge the pace of a scene by `--fps`, never by three pictures per shot.

### run

A scene file returns `function(Stage, args)`; `lib/Stage.luau` explains what a stage can do.

```lua
return function(Stage)
	local stage = Stage.new({ players = { "Alice" } })
	local alice = stage:player("Alice")
	alice:stand(Vector3.new(0, 3, 10), stage:model("TrainingDummy"))
	alice:script("0 M, 0.5 One")
	stage:sheet("out/mine.png", alice:strip({ 0.5, 0.7, 0.9 }, { view = "player" }), { columns = 3 })
	stage:draw()
	stage:report()
end
```

(Scene files run in Lune, not in the game: `local Vector3 = require("@lune/roblox").Vector3`.)

## Options every command takes

| Option | Meaning |
|---|---|
| `--set "Dummy.MaxHealth=14, Feel:Dash.Speed=90"` | Change numbers in `Config` (or `Module:`) for this run only |
| `--project ../OTHER` | Use another checkout of the game; nothing is written into it |
| `--meshes Polgar,Tal` | These characters' outfits from Blender count as uploaded (`assets/blender/export/<Id>.json`) |
| `--joints motor6d` | The character joints from before May 2026. The default is what players get now: `AnimationConstraint`s, which are **not** `Motor6D`s |
| `--signals deferred` | Event handlers run at the end of the step, as new places do. Default: what the place file says |
| `--studio` | `RunService:IsStudio()` is true |
| `--echo` | Print the game's own output as it runs |
| `--assets folder` | Pictures for asset ids: `folder/<id>.png` |

## When the game changes

`scenes/` is meant to be edited along with the game: a new move gets a recipe in `moves.luau`, a new piece an entry in
`models.luau`, a new corner of the map a camera. Everything else finds what it needs in the game itself.

If a script uses something the stand-in lacks, the run ends with `used but not modelled: Class.Member` and carried on
with an empty value there. Add it in `lib/Services.luau` or its neighbours; `lib/ClassDb.luau` explains how members are declared.
Check with `lune run tools/viewer/tests/run` (half a minute).

## How it works

- `lib/World.luau` runs one server and any number of clients, each a `Machine` with its own Instance tree, clock and
  scheduler. Instances replicate, RemoteEvents travel and character physics is owned the way Roblox does it, with
  latency and jitter. Time only moves when asked, so everything is repeatable.
- `lib/ClassDb.luau` takes classes, properties, types and defaults from Lune's reflection database and `api.json`
  (which `gen_api.py` makes from luau-lsp's Roblox types). Behaviour is added per class in the files beside it.
- `lib/Export*.luau` writes each moment to a scene file; `render/` is a small C++ ray tracer with a 2D painter for
  the interface.
- A picture shows the moment after RenderStepped and before physics, which is when Roblox draws.

## What to believe

Built from the documentation and checked by `tests/run.luau`: task and event order, tweens, attributes, tags, cloning
and replication, remotes and latency, R15 part sizes and joints, raycasts and overlap queries on blocks, balls,
cylinders and wedges, interface layout (scale, offset, lists, grids, constraints, text wrapping and scaling),
Input Action System contexts, sinks and modifiers.

Approximations: near enough to judge shape, size, timing, layout and colour, not to match pixel for pixel.

- **Light.** Sun shadows, sky, ambient, bloom, colour correction, fog, exposure, neon glow and reflections are the
  viewer's own maths. Overall brightness can differ from Studio. No SunRays.
- **Materials** are procedural look-alikes of the common ones; MaterialVariants and SurfaceAppearance are ignored.
- **Meshes.** Outfits from Blender are drawn as they are (`--meshes`), all other MeshParts and FileMeshes as their bounding shape, unions as boxes. The head is a rounded cylinder.
  Accessories and layered clothing from the catalogue don't exist.
- **Images** by asset id draw nothing unless `--assets` has them; default particle textures are imitated.
- **Text** uses the same typefaces from Google Fonts (Gotham becomes Montserrat, as in Roblox). Widths can differ by a
  pixel or two. Emoji are plain symbols.
- **Physics** is gravity, ground and wall contact, velocity, `LinearVelocity`, `VectorForce`, `AlignPosition` and the
  like for whole assemblies. Ragdolls hang and topple believably but aren't Roblox's; loose parts don't roll. Do not
  tune knockback or ragdolls to the last stud here.
- **Humanoid.** Walking, jumping, falling, landing, PlatformStand, death. Climbing, swimming, seats and slopes are
  not modelled, and there is no pathfinding.
- **Roblox's own scripts** (camera, controls, Animate, chat) are replaced by short equivalents. The default idle and
  walk are look-alikes. The camera is pulled in by walls but never fades them.
- **Blockcast** is approximated by a sphere. `BindToSimulation` runs once a frame. `GetNetworkPing` returns the round
  trip, as documented.
- **Joints.** `AnimationConstraint` rigs follow the documentation. The name of the ball sockets beside them
  (`<Joint>BallSocket`) is a guess, and forces on them are not simulated.
- **Input Action System.** Keys, mouse buttons, pad buttons and `UIButton`; no analog sticks, triggers or drags.
- **Network.** Ping, jitter and loss as asked for; a lost reliable message comes one round trip and 50 ms later and holds
  back those behind it. No bandwidth limit, no throttling of remotes.
- **Sound** is silent, but loading, `TimeLength` and `Ended` work. DataStores and MessagingService live in memory.
- **Old effects** (`Fire`, `Smoke`, `Sparkles`, `ForceField`, `Explosion`) draw nothing.

And it can't tell you how anything feels.
