# Architecture

How the code is cut up so that it reads as if one person had written it. What belongs to which subject: [PLAN.md](PLAN.md).

## 1. Six rules

1. **One owner per thing.** One module decides walking speed, one the direction of the body, one health, one the camera. Everybody else asks it. The list is in FEEL.md, section 1; for the server in section 3 below.
2. **Nobody edits a list.** Systems, characters, districts and screens are found by name. Adding one means adding a file.
3. **The server decides, the client answers at once.** Hits, health, stuns, cooldowns: server. Poses, effects, own movement: client, started before the server knows.
4. **Rules are pure.** `shared/Core` and the data files know no Roblox objects and are tested in Lune. What touches Roblox is thin.
5. **Numbers live in data.** `shared/Config` for the game, `shared/Characters/<Id>.luau` for a character. A number in code that somebody might want to turn is a mistake.
6. **Whatever starts must end.** Everything that is created goes into a `Maid` (Trove) that belongs to a cast, a body, a shot or a domain.

## 2. The tree

```
src/shared/      -> ReplicatedStorage.Shared
  Types, Messages      the shapes everybody agrees on
  Net, Check           the only place with remotes; clients' messages are checked and limited here
  Boot, Names          starts systems; parody or real names
  Config/              Feel Fight Practice Game Goods Place Art Settings
  Characters/<Id>      one data file per character
  Combos               routes that always work
  Core/                pure rules, tested
  Vendor/              other people's code, unchanged
src/server/      -> ServerScriptService.Server
  Main.server          two lines
  Events               "this happened", for whoever wants to know
  Fight/               fighters, moves, hits, statuses, projectiles, minions, grabs, awakenings, domains, scenes
  Body/                input, history (lag compensation), pushes, ragdoll, slow motion, movement check
  Characters/<Id>/     the character's behaviour on the server
  Sparring/ World/ Modes/
src/client/      -> StarterPlayerScripts.Client
  Main.client, Events, Bodies, Vitals
  Control/             input, movement, motion, facing, shift lock, prediction
  View/                camera; the clear view: what hides a fighter is thinned out, the opponent's rim
  Anim/ Fx/ Sound/ Model/     shared tools for looks
  Moves/ Scenes/       plays moves and cutscenes for every body
  Characters/<Id>/     the character's looks
  Screens/ Modes/ World/
```

**Shared Kinds that take parameters** (data file → behaviour): `Barrage`: `Every`. `Grab`: `Params.HoldFrames`. `Counter`: `Counter`, `Params.CooldownWhenItLands`, `ProjectileDodge`, `SendsProjectilesBack`. `Projectile`: `Params.Speed`, `Range`, `Radius`, `Gravity`. `Strike`: `Hit` or `Hits`.

**Require** by path: `./Sibling`, `../Folder/Module`, `@game/ReplicatedStorage/Shared/...`. In an `init.luau`, `./` is the folder that contains the module's folder, `@self/` its own.
What a Lune test loads (`shared/Core`, `shared/Config`, `shared/Characters`, `Scenes.luau`) must not use `@game/` or Roblox globals.

## 3. Starting and running

**Boot.** `Main` calls `Boot.run`, which loads every ModuleScript whose name ends in `System`:

```lua
return {
	Needs = { "FightSystem" }, -- started before me; optional
	init = function() end,     -- connect things; never yield
	start = function() end,    -- own thread; may yield
}
```
A system that fails is reported and left out; the others run. Only `*System` modules may do something when they are loaded; all others return functions.

**Server, one loop, 60 steps a second** (`Fight/FightSystem`; the order is fixed):

| Step | Module | Does |
|---|---|---|
| 1 | Body/InputIntake | Due buttons → move, dash, block, escape |
| 2 | Fight/Fighters | Own time, statuses, regeneration, plug-ins' `Step` |
| 3 | Fight/Moves | Continues move threads whose frame has come. Hits happen here |
| 4 | Fight/Projectiles | |
| 5 | Fight/Minions | |
| 6 | Fight/Domains | |
| 7 | Body/History | Remembers where everybody is |
| 8 | Body/MoveBudget | Movement check |

**Client, one drawn frame:**

| When | Owner | Does |
|---|---|---|
| `BindToRenderStep` Input | Control/Input | Devices → buttons → Predict |
| Character + 1 | Control/ControlSystem | Movement (speed), then Facing (direction) |
| Camera (Roblox) | Roblox | Orbit, zoom |
| Camera + 1 | View/CameraSystem | Shoulder, follow, FOV, shake; or the scene that has taken the camera |
| Camera + 2 | Control/ControlSystem | Clocks, own presses, feet, direction |
| Camera + 3 | client/VitalsSystem | The numbers for the HUD |
| Camera + 4 | Screens | World tags, HUD |
| `PreSimulation` 1 | Control/Motion | Own velocity |
| `PreSimulation` 2 | Anim/AnimatorSystem | Every body's joints, on its own time |
| `PreSimulation` 3 | Moves/MovesSystem | Cues that wait for a frame, projectiles, minions |
| `Heartbeat` | client/WarmUpSystem | After joining: reads the characters' modules, at most 3 or 2 ms per frame, whoever is present first |

**Who owns what on the server:** health `Fight/Hits` · position and speed `Body/Push` and `Fighters.place` · who has jumped a second time `Body/AirJumps` · a fighter's time `Body/SlowMotion` · starting and stopping moves `Fight/Moves` · Arena and Safe `Fighters` (Modes and Domains ask) · saved data `Modes/Profiles` · how often a first combo has landed `Modes/Combos` · a lesson: when and for what `Modes/TutorialSystem`, the course of it `Modes/Lesson`, whether a step is done `Modes/LessonTry`, the king `Modes/LessonKing`.

**What the combo help is made of:** which combo `Core/FirstCombo` · how far it is `Core/Route` (the server counts with the same one) · what to press now `Core/ComboCue` · watching the own fight for all screens `Screens/Shared/ComboCoach` · what a newcomer doesn't see yet `Screens/Shared/Newcomer`.

**Time.** A fighter's own time (`Fighters.time`, `Bodies.time`) runs slower in slow motion and stops in hitstop. Moves, stuns, cooldowns, poses and effects follow it. `os.clock()` is only for things that concern nobody's body. Frames are 1/60 s.

**Arenas.** A fighter is in "Town", "Duel1" to "Duel4", "Lesson1" and so on (one for every learner) or "Domain1" to "Domain4". Two fighters meet only in the same one. `Fighters.canHurt` is the only place that asks.

## 4. A character on the server

`src/server/Characters/<Id>/init.luau` returns a `Kit` (`Fight/FightTypes`). Nothing else has to be registered. Large kits: one file per move beside it, required with `@self/`.

```lua
local Kit: FightTypes.Kit = {
	Moves = { -- by Move.Kind; Kinds not listed here come from Fight/Behaviours
		EnPassant = require("@self/EnPassant"),
	},
	BeforeHit = function(fighter, blow) ... end,
	Domain = { Opened = ..., Step = ..., Closed = ... },
}
```

**A behaviour is a function that runs from top to bottom.** The runner has already checked (cooldown, stun, cost, target), started the cooldown, set facing, speed, armour, i-frames and `Motion` from the data, and told the clients.

```lua
return function(cast)
	cast:Startup()                          -- until the first active frame
	local hit = cast:Sweep(cast.Move.Active) -- everyone at most once
	if #hit > 0 and cast:Again() then
		cast:Turn("EnPassantAgain")           -- goes on as another move of the data file
		cast:Startup()
		cast:Give(hit[1])
	end
	cast:Recover()
end
```

- When the fighter is interrupted, the thread is cancelled during the wait it is in and `cast.Maid` is cleaned. Therefore **nothing after a wait may be needed for tidying up**: what must happen in any case goes into the Maid.
- `cast.Aim` is the aim at the press, `cast.Fighter.Aim` the live one. Steerable things read the live one.
- Damage only through `cast:Strike/Sweep/Give/Shoot`, `Hits.deal` (minions, domains) or `Hits.hurt` (price, clock). Never `Humanoid.Health`.
- Moving somebody only through the data (`Motion`, `Launch`, `Push`), `Body/Push` or `Fight/Grabs`.
- `fighter.Memory` is free for the plug-in, and only for the plug-in of that character. A key beginning with "Keep" survives a K.O.
- `BeforeHit` may change the numbers of the blow; it's called for the attacker's kit, then for the victim's. `AfterHit` may start things. `Step` runs 60 times per second per fighter: compare a time, leave.
- **Shared behaviours** in `Fight/Behaviours`: `Strike`, `Barrage`, `Grab`, `Counter`, `Projectile`, `Domain`; from `server/Body/Moves`, through `Moves.register`: `M1`, `FrontDash`. They read everything from the data (`Every`, `Counter`, `Params.Hold` ...). Every other `Kind` in a data file is written by that character's lane in its own folder; a Kind there overrides a shared one of the same name.
- **Punches are moves too.** `Core/Punches` makes them from `Config.Feel.M1` and the character's `M1`: M1_1 to M1_4, M1_Uppercut, M1_Downslam, DashStrike. `Characters.move(id, moveId)` finds skills and punches alike, on both sides. Fischer's two pieces are `Styles` in his data: his plug-in writes `fighter.Style` and `fighter.Slots`, the ids become `M1_2:Rook`; poses, effects and sounds are looked up with, then without the part after the colon.
- Statuses `Statuses.give`, minions `Minions.add`, second kit automatic from `Awakening.Slots`, dynamic slots by writing `fighter.Slots` and nothing else (the runner tells the client).
- Titles: `Events.Deed:Fire(fighter, "RookDonor", 1)`.
- A blow that lands later, whatever becomes of the fighter (a rook that is already falling): `Fight/Delayed.strike`.
- Why a press was refused goes to the client as one word: Cooldown, Busy, Stunned, Airborne, Meter, NoTarget, Nothing, NotNow, Locked, Pinned, Zugzwang, Misfire, DomainUsed, NoDomain, NobodyNear, GotAway, DomainsFull, JustCameBack, FistsOnly, KingTooFar, and Missing for a Kind that nobody has written yet. Each has a sentence in `Words.Refused`. What closes a button for longer than a moment is answered by `Kit.Closed`: the player's screen then knows it before the press (`Vitals: Slots.Locked`) and dims the button. `Kit.CanStart` is for what changes from frame to frame.

**Order in one blow** (`Fight/Hits.deal`): canHurt → fifty-point rule → `Core/HitResolver` (dodged, blocked, parried, broken) → armour → domain rule → attacker's BeforeHit → victim's BeforeHit → damage → stun or ragdoll → push → hitstop → statuses → eval and clock → AfterHit (both) → `Events.HitLanded` → clients.
Every loss of health, also from a wall, the Express, a clause or a flag that fell, is `Events.Hurt:Fire(victim, amount, source, by?)`: that is what Modes counts and what the K.O. card tells. A cast that its own blow has ended (a counter, somebody leaving) stops at its next step; its blow may still be dealt again for a block that arrived late.

## 5. A character on the client

`src/client/Characters/<Id>/`, every file optional, shapes in `client/ClientTypes`. If something is missing, the shared version plays: a character is playable from the first file on.

| File | Returns | Called by |
|---|---|---|
| Costume | `Dress(model, maid, colors)` → named parts; `Skin`; `Piece`, what is left after a K.O.; `Awaken`, `Calm` | Model/Costumes |
| Meshes | The pieces of an outfit from Blender, written by a script ([MESHES.md](MESHES.md)) | Model/MeshOutfit, asked by the costume |
| Poses | Animations by name, written with `Anim/Clip` (time) and `Anim/Posture` (where hands and feet are). Standard names replace the shared ones: Idle, Walk, Sprint, M1_1 to M1_4, M1_Uppercut, M1_Downslam, DashFront, DashStrike, DashBack, DashSide, AirJump, AirJumpLand, Block, Parry, Domain, Win, Portrait | Anim/Animator |
| Effects | Functions by name, `(cue) -> ()`: `<Move>` at the start, `<Move>Hit` at each hit, `<Move>End`, `AirJump`, `Block`, `Aura` (while awakened), `Status<Id>`, plus any name that the server gives to `cast:Show`, `shot.Look` or a minion's `Look`, and `<Look>End` | Moves/MovePlayer |
| Sounds | Names → sound as in Sound/Library. `<Move>` and `<Move>Hit` are played by themselves | Sound/Sounds |
| Scenes | Camera data (exists already) | Scenes/ScenePlayer |
| Stage | Functions by scene and name of the shot | Scenes/ScenePlayer |
| World | The inside of the domain, its shell, its half for the clash | Scenes/ScenePlayer |
| Emotes | By id: pose, effect, sound | Modes/EmoteSystem, through `MovePlayer.emote(body, id, emote?)`, which returns the function that ends it |
| Habits | What the body does after standing around for a while, given to `Anim/Patience` by its costume (Hikaru, Niemann) | Anim/Patience, on the layer Habit |

**Saying something** without a move or a scene: `Moves/Speech.say(body, text)` or `.line(body, name)`; heard within 80 studs. **Outfits:** a costume colour with an `Outfit` (Config/Goods) may give the character other words, by the usual ones, in its data (`Outfits.<Name>`); everything said goes through `Model/Outfits.words`. **A blow that shakes tables** fires `Events.TableShook(at, reach?)`; pieces, pigeons and the cat listen.

**Step by step:** [HOW_TO_BUILD_A_CHARACTER.md](HOW_TO_BUILD_A_CHARACTER.md).

**Rules for effects.** They get a `Cue` and never yield except through `cue:Wait(frames)`, which follows the fighter's time. Everything goes into `cue.Maid`, which is cleaned with the cast (a cue without a cast: 2 s after its function is done); what should lie about longer goes on a `Fx/Timeline`. A model from `Build.model` has an anchored root and is moved with `PivotTo`; `Build.attach` hangs it on a body. Draw as much as `cue.Detail` allows. Own shapes with `Fx` and `Pieces` as building blocks. `LocalTransparencyModifier` of effects belongs to `View/ClearView`: an effect that wants to fade changes `Transparency`. An effect never moves a real body, never touches the camera except through `View/Camera`, never decides anything.

**What `Animator` promises.** Writes only `Transform`, on Motor6D and AnimationConstraint alike, never C0 or C1. Layers: Walk < Habit (standing around, `Anim/Patience`) < Stance < Action < Reaction < Scene. Action takes only the upper body as long as the fighter walks, unless the move has a `Motion` that isn't a Step or has speed 0. Fades from the current pose, never from rest.

**Prediction** (`Control/Predict` ↔ `Moves/MovePlayer`): which move a button means is decided by the same pure function on both sides (`Core/Buttons.meaning`, punches by `Core/ComboChain` and `M1Variant`). On the press Predict calls `Start(moveId, -seq)`. The server's `Start` with the same `Seq` renames this cast to the real id and changes nothing visible if they're less than 4 frames apart; otherwise it eases to the server's time.
`Refuse` with this `Seq` calls `Undo(-seq)`: 6 frames fade. That should stay rare: `Control/Tries` and `DashTries` ask `Control/Refusals` first, which says why a press can do nothing and how soon that may change; FEEL.md, section 9.
`Input.Meant` is the move that has begun on the player's screen. If the kit changed while the press was on its way, or the feet have left the floor on one side only, `Fight/Meaning` lets it be that move, within the limits of `Config.Feel.Network`. `Vitals: Longer` tells the player that a grab or a walk keeps their move going beyond its data, so that the next press waits for it here as it does there.

## 6. Messages

Channels are in `shared/Net.luau`, shapes in `shared/Messages.luau`. Nobody makes their own remote; new kinds of message are asked for (section 11).

| Channel | Direction | Sent by → heard by |
|---|---|---|
| Input, Aim | client → server | Control/Predict, Facing → Body/InputIntake |
| Fight | server → all within 250 studs in the same arena | Moves, Hits, Projectiles, Minions, Grabs, Awakenings, Statuses (KIT); Push, Ragdoll, SlowMotion, dashes, AirJumps (FEEL) → MovePlayer, Bodies, Animator (KIT); Control/OthersSystem (FEEL) |
| Fx | same, may get lost | Minions → MovePlayer |
| Body | server → one player | Push, Ragdoll, MoveBudget (FEEL); Fighters.place, Statuses, Grabs (KIT) → Control/ (FEEL) |
| Vitals | server → one player | Moves, Awakenings, Fighters (KIT); InputIntake: Confirm, Refuse, Clock (FEEL) → client/Vitals (KIT), Predict (FEEL) |
| Scene | server → involved and near | Scenes, Domains (KIT) → ScenePlayer (KIT) |
| World | server → all | World (MAP) → client/World (MAP) |
| Mode | server → one player or all | Modes → client/Modes |
| Ask | client → server | ClientState.ask → Modes; `Dummy` and `Sparring` are passed on to Sparring |

- A client's message is checked by `Net` for shape and rate. The handler then only asks: may this player do this now?
- **A message never waits for a body, so the body may come later.** With streaming, models arrive after the messages sent beside them. What concerns one's own new fighter carries its id (`Fighter`) and goes through `Control/OwnMail`, which keeps it until that body is there. A scene starts with whoever is there and takes in the others as they come.
- Broken messages are dropped silently, never answered, never an error.
- Everything that happens is sent as an event with its server time. State that somebody who comes later must know too stands as an **attribute** on the model:

| Attribute on the fighter's model | Type | Written by |
|---|---|---|
| FighterId, Character, Arena, Safe | number, string, string, boolean | Fighters |
| Health, MaxHealth, Eval, Awake | number, number, number, boolean | Fighters, Hits, Awakenings |
| Blocking, Downed | boolean | InputIntake, Ragdoll |
| Title, TitleColor, Streak, Crown, Rank, KnockoutEffect, WalkTrail, CostumeColors | string or number | Modes |
| Emote | "id/serial/place/room": who began it has place 1; so many more can join | Modes |
| `Roams` | boolean, true or absent | `Sparring/Partner`: a partner that walks about the town, not one of the bays |

The model lies in `workspace.Fighters`, has a normal R15 build with a `Humanoid` (`BreakJointsOnDeath` off, `RequiresNeck` off, health always 100: real health is ours), is `Persistent` for its owner.

## 7. The cutscene system

Data (`Types.Scene`) → camera, titles, subtitles by themselves. Staging (`Stage.luau`) → figures, scenery, sound. Server (`Fight/Scenes`) → who is locked, marks, end.

**Camera path.** Each shot has `From` and `To` with position, look point, FOV, roll in the scene's own coordinates: origin = floor under `Cast[1]`, who faces negative z; the mark of `Cast[2]` is (0, 0, -16) facing back. Position and look point are eased separately with `Ease`; FOV and roll too. `Out`: *Cut*, *Through* (the next shot starts from the current camera) or *Blend* (to the live camera).
A shot without `From` is the hand-back.
On the clash and the break-in the same coordinates hold: `Cast[1]` is the first owner (clash) or the owner of the domain (break-in), `Cast[2]` the second owner or the intruder, `Cast[3]` in the break-in whoever the owner is fighting.

**Figures.** Whoever watches a scene sees **doubles** (`Bodies.double`), not the real bodies: ScenePlayer makes one per member of the cast, hides the real ones on this client only (`LocalTransparencyModifier`, emitters off) and shows them again in the hand-back shot. So a stage can put a figure anywhere without asking who controls its physics, and the server moves nobody for a picture. People outside the scene see the real bodies all along.
Where the doubles stand is data: `Stand` of each shot, one entry per member of the cast, feet and turn, with an optional way to go. `false` or nothing: not in the picture (that's how close-ups of a hand stay free of the body). A shot without `Stand`: everybody on their mark. ScenePlayer applies it before the stage of the shot runs; `stage:Place` is only for paths it can't describe.
Where the **real** bodies are: in domains on their marks from *Swap* on, 16 studs apart; in finishers, awakenings and on the map exactly where they were, with `Origin` under the caster, turned towards the victim. Only the Double King Walk moves them: at *Hit* both stand `KingWalk.EndApart` from each other, the middle between them stays where it was.

**Stage.** One function per shot name. It gets a `Stage` with cast, folder, length, viewer; builds, then `stage:Each(function(t) ... end)` puts everything where it belongs **at time t**, without memory of the frame before. That's how a late client can join in the middle and the viewer can draw any moment.
`stage.Memory` is only for handles on things built earlier in the scene. `stage:Lens(t)` says where the camera is at that time, `stage:World(name)` moves one shot into a private set (`World.Sets`, or all black), `stage.Close` is false for whoever only watches from outside: no hands in front of a lens then.

**World swap.**

| When | Server | Client |
|---|---|---|
| Wind-up starts | Reserves a slot, floor and wall exist; ring check 40 studs | `World.Build` a few parts per frame in the slot, invisible from the map; streaming asked for the slot |
| Mark *Swap* | `Fighters.place` on marks, Arena = "DomainN" | `World.Lighting`, own sky; the shell appears for those outside |
| Mark *Rule* | `Domain` rules begin | |
| *Return*: start of the hand-back shot | Unlocked, 0.3 s safe; `scene.Returned` | Buttons and camera are the player's again, the blend runs on |
| End | Back to the old places or `Place.freeSpot` | The shell falls at once, `World.Break` 0.6 s, everything cleaned |

**No cover without a domain.** Messages get lost and people arrive in the middle, so what stands is not a matter of messages: for every
slot in use the server keeps a folder `workspace.Interiors.Slot<n>` with the attributes `Cover` (where it stands), `Character` and,
in a clash, `Against`. Four times a second `client/Scenes/DomainWatch` compares it with what this screen shows. After a second of
disagreement the server is right: covers and rooms go or appear. On the server a mistake in a character's `Domain` rules is
caught, reported, and closes the domain; it can't leave the room taken or people inside.

**Letterbox, titles, subtitles** go as `Events.LetterboxChanged`, `Titled`, `Said` to the interface; ScenePlayer draws nothing itself. **Sound:** `Sounds.hush("Scene", true)` for silences. **Restore list:** CUTSCENES.md, section 7.
**`Scenes.play` on the server** returns at once; `scene:Mark("Hit")` yields until the mark. If the scene is stopped, the waiting thread is cancelled with its Maid. What has to happen when everybody can act again goes into `scene.Returned`, tidying up into `scene.Ended`. `Holds` names the one fighter whose running move the scene only pauses (`SlowMotion.hold`); everybody else's is over.

## 8. Dummies, sparring, minions

- The modes ask for them through `Sparring/Sparring`.
- `setDummy(bay, mode)` (modes: `Config.Practice.Modes`), `setBayPartner(bay, character, difficulty)`, `addPartner({ Character, Difficulty, At, Name?, Arena?, Target?, StaysDown? })` → fighter, `removePartner(fighter)`. A partner that is knocked out comes back as a new fighter (`Events.FighterSpawned`) unless `StaysDown`.
- Dummies and partners are normal fighters without a `Player`. They press buttons through `InputIntake.press` (`Sparring/Driver`), so nobody writes special cases. `Driver.lead(fighter)` gives the buttons of one without a plan of its own to somebody else: the double of a lesson, the bench. What a partner does is decided by `Core/SparringBrain` from what a player could see, late by `Config.Practice.AimLagSeconds`, and from the character's `Sparring` data; that it is out of breath stands on its model (attribute `Winded`); how far a move reaches it reads from the move (`Core/MoveReach`).
- The training dummy is a character too (`shared/Characters/Dummy`), without `Order`, so nobody can choose it. The one on the plaza is the Lone King: the same dummy, called `Config.Practice.KingName`. The server moves their bodies (`Push`, `Humanoid:MoveTo`), and Facing has a server version in `Body/`.
- Minions are not fighters: a point, a radius, some health. Drawn by clients. They hit through `Hits.deal` in the name of their owner.

## 9. Data and tests

- `scripts/check.sh` runs everything: Lune tests, tables in the docs, luau-lsp, stylua, rojo build. Green before every push.
- `tests/specs/*.spec.luau` are found by themselves. Existing ones check data: characters, combos, balance, scenes, words, place, goods.
- After changing numbers of a character: `lune run scripts/kit_tables` writes the tables in its page.
- **The viewer** (`tools/viewer`) runs server and clients in a pretend Roblox and draws pictures and clips. Everything that is supposed to look like something is looked at there before it's called done.

## 10. Style

- Small modules, one job, 300 lines at most; `--!strict` (data files `--!nonstrict`). Names say what a thing is in the game: `Push`, not `PhysicsManagerService`.
- A file begins with what it is. Comments only for the why. No dead code, no TODO, no version history in comments.
- Events for "this happened", calls for "do this". No global tables, no `_G`, no `wait()`, `spawn()`, `delay()`; `task` instead.
- Errors: a plug-in that fails must not take the game along; the runner catches, warns once with character and move, ends the cast.
- Text a player reads goes through `Names.text` or a data file.

## 11. If something shared doesn't do what you need

1. Look whether it can be done with what's there (`Params`, `Memory`, own behaviour, own effect).
2. If only one character needs it, build it in that character's folder.
3. If a second one needs it, too, it belongs into the shared module, and the first one's version goes.

Never copy a shared module to change the copy.
