# Feel: how the game answers your hands

All numbers are in `src/shared/Config/Feel.luau`; this page explains them and says
how the pieces work together. f = frames at 60 per second. Where both give a number and they differ, the config is right.

**The three promises**
1. Something happens on the frame you press. Always, at any ping.
2. You hit where you look.
3. When you lose control of your body you can see why, and it comes back smoothly.

The old build broke all three; the causes, with measurements, are in the campaign's audit. The most important ones: walking speed came
from the server a round trip late, poses were written to joints that Roblox no longer uses, punches went where the legs pointed, and every speed jumped.

## 1. Who owns what

Every fault above came from two pieces of code moving the same thing. So each thing has exactly one owner, and
everybody else asks it.

| Thing | Owner (client) | Everybody else |
|---|---|---|
| The speed of the feet, jump | `Control/Movement`, by the rules of `Core/Gait` | the server says how fast (`server/Body/Pace`) |
| Which way the body points | `Control/Facing` | `Facing.push(reason, rule)` |
| The body's velocity | `Control/Motion`, through `shared/Mover` | `Motion.play(motion, direction)` |
| Camera place, FOV, shake | `View/Camera` | `Camera.shake`, `kick`, `take`, `give` |
| Joint `Transform` | `Anim/Animator`; right after it `Control/Overlay` for limp bodies, hitstop shake and other people's flights | `Animator.play(body, pose, layer)` |
| What this client knows about its own fighter | `Control/Own` | read it |
| What a press would do now | `Control/Tries` | `Tries.move(button)`, `dash`, `mayBlock` |
| `Humanoid.AutoRotate` | nobody: always off | |
| Anchoring a root part | nobody, never | hitstop holds speed near zero instead |

**Order in one drawn frame:** Roblox's input and camera (`Camera`) → our camera (`View`, `Camera` + 1): takes over the direction, adds shoulder,
head, shake and FOV → everything that controls the body (`Control`, `Camera` + 2: lock-on, presses, legs, facing), so that all of it sees
this frame's camera and not the last one → interface. Physics side, in `PreSimulation`: Motion sets the velocity, Animator writes the
poses, Overlay goes over them. Nothing that moves a body hangs on the render step alone.

**One mover.** `shared/Mover` holds one `LinearVelocity` per body and drives dashes, steps, throws **and walking** with it. The Humanoid gets the same
speed, so that its states are right, but left alone it takes its own time to reach a speed, and every handover from a dash to the legs would be
a jolt. The server moves dummies with the same module.

## 2. Walking, sprinting, jumping

| | Value | Why |
|---|---|---|
| Walk | 17 studs/s, away from where you face 14 | Characters override: Magnus 16, Hikaru and Fischer 18 |
| Sprint | 27; Magnus 24, Fischer 28, Hikaru 29 | |
| Standing to walking | 130 studs/s²: 0.13 s | At once, but not a jump cut |
| Walking to sprinting | after 0.25 s of walking forward, in another 0.25 s | No key. The setting "Sprint by itself" off: hold the stick fully, or double-tap W |
| Letting go | 0.09 s from walking; at a sprint a 0.1 s slide with a braking pose | Weight |
| Turning round | keeps 60 % of the speed and skids | |
| Turning the body, lock off | 720° per second | |
| Jump | 44 power: 4.9 studs, 0.45 s | Clears nothing by accident, dodges JUMP IT moves |
| Second jump, in the air | 40.5 power: 4.2 studs, 85 % of the first; both together 9.1 | High enough to change your mind, not to fly away |
| Forgiveness | 6f after an edge, 8f before landing; held, it jumps again on landing | |
| In the air | You keep your speed; the stick changes it by 45 studs/s² | Momentum from a sprint jump is the reward for sprinting |
| Landing from 14 studs or more | 10f crouch, or a roll without loss if you are moving | |
| Bodies | Fighters don't collide; closer than 2.2 studs they drift apart. Steps and slides stop 3.8 studs in front of somebody | A solid body in a brawl is a wall you can't see |
| Vault | A sprint into something up to 4.5 studs goes over it in 16f, up to 8.5 you pull yourself up in 28f | Off in duels and domains, and in the settings |

**Stairs and slopes.** Steps up to 1.4 studs are walked, not hopped. Going down, the feet stay on the floor over edges up to 1.3 studs deep and on
slopes up to 45 degrees; dashes on the ground follow it up and down as well and go as far as on the flat (`shared/Footing`). So a staircase never counts as
"in the air" and the top of a ramp is no ski jump. Over a real edge you fly on.

**Floors that move** carry you: whoever stands on a part that a script moves goes with it, walks and dashes on it, and keeps its speed in a jump.
Whoever moves a floor faster than people sprint tells the movement check so (`MoveBudget.allow` or `forgive`) for the ones on it.

**Nobody gets caught on an edge.** Before a hop or a climb starts, `Control/Clearance` sweeps a body the whole way: up, over, down. Only
if it fits, and can stand or fall on behind the edge, does it go; close beside a corner it goes 20° to the side where there is room. A roof may
stick out up to 3 studs over its wall (`Feel.Vault.EavesStuds`); under a low ceiling the feet pass closer to the edge. A way that
turns out to be blocked is given up after 1.2 studs and that edge is left alone for 1.5 s. Whoever falls into a gap narrower than a body, and has neither a floor
nor got a stud away after 0.4 s, hops out to the nearest free side (`Control/Release`); if that fails too, they are put there. Roblox's own climbing state is off:
it takes stacked boxes and thin edges for ladders. So a gap in the map should be at least 2.5 studs wide or closed.

**One shoulder at an edge.** Whoever runs into a post, a door frame or the corner of a house and has room beside it within 2.75 studs is moved over at 16 studs/s and runs on (`Control/Slip`,
`Feel.Slip`). It only adds steps to the side, which walls stop like any others; not in a move, not while blocking or stunned. A flat wall stays a wall.

**The net under everything.** Whoever has pressed a direction for 1.5 s without getting a stud away, and has things around them instead of a mere wall in front, is let out to the nearest free
place within 5 studs (`Feel.Release.PushedSeconds`). The way is looked at from the middle of the body and ends at the first wall, so it leads through none. The count starts again with every hit, hold and scene: it is no way out of a combo.

**Rolls, hops and climbs** are seen by everybody without a message: each client reads them off the bodies (`Control/Stunts`): a fall that ended,
a rise faster than a jump with a wall in front. Their animations are in `Control/StuntPoses`; dust and a thud come with a high landing.

**Sprint ends** when you attack, block, are hit, or move more than 55° away from forward with the lock on. After an attack it builds up again
from the walk, 0.25 s later.

**In the air.** Everything works, with these rules: one dash each time you are in the air, it stops a rise and you fall as usual afterwards; the front dash strikes the same way. M1s hit in the air and don't hold you up; hit 4 becomes the uppercut or the downslam (section 4). You can block, but not walk. A skill with an air version
(`Air` in its data) becomes that one, every other can be used and falls with you. Awakening, domain and King Walks need ground under your feet: pressed in the air they wait in the buffer for the landing.

**The second jump.** Jump again in the air, at any height, once each time you leave the floor (falling off an edge counts as leaving it). The press is on
your screen in the same frame. It ends a fall as well: what is counted for a hard landing starts again where you jumped. With the stick held, 70 % of
your speed goes where it points (`Feel.Jump.Air.TurnShare`); without it you fly on as you were. It is never faster than you already are.
- **The button.** Only a fresh press counts: holding it from the first jump on spends nothing and hops on at the floor, as before. A press in the last 5f
  before the feet are down is a jump from the ground, not a wasted second one; if the ground goes away meanwhile, it is the second one after all.
- **When not:** stunned, thrown, held, in a scene, in hitstop, blocking, in a dash, during a move. In the recovery of a move only if its data says
  `AirJump = true`: punches 1 to 3 do, the last punch, the slam and all skills don't, so what ends in the air can be punished. The press waits its 8f, then it is gone.
- **What gives it back:** standing. Not a hit, not a hop off a wall, not the dash.
- **With the dash:** one of each per time in the air, in any order. A press during the dash waits for its end.
- **What it is for:** another way out over somebody's head, a wave along the floor that comes twice, a roof opposite, the last punch from twice as high (the
  slam reaches the floor from there: it dives at 90 studs/s). It is no way to run: a flight with both jumps from a sprint takes 0.86 s for 23 studs, which is
  sprinting speed, and nobody in the air can block and walk or roll away. The front dash and the chase dash are faster, and shots follow.
- **Look.** Everybody has their own: pose `AirJump`, something under the feet, a sound, some a landing (`AirJumpLand`). Others see it when the body really
  goes up, not when the message comes. FOV +3; the camera comes after softly, up to a third of the way late, and is there again before the landing.

| | Their second jump |
|---|---|
| Gotham | Stamps on a brass rook, throws his arms up, looks after it: it breaks on the floor |
| Hikaru | He stays behind as an afterimage over a lit square; he is a line, and then already up there. An arrow shows where he meant to go |
| Magnus | Two steps on two marble squares, hands in the pockets, looking elsewhere |
| Knight Visitor | The ship has him by the belt for a quarter of a second; he hangs in the light, then swims |
| Fischer | One step from a white square with dark neighbours. Then the lamp is switched off |
| Niemann | A somersault over a spotlight and a flashbulb, arms open, paper; lands like a gymnast |
| Crown Taker | A short cord straight up, one pull, one turn, and she lets it go |
| Night Magician | One step on a pawn that wasn't there a moment ago; the cape opens to its lining, the pawn looks up after him and is gone |
| Quiet Prodigy | His shape in light already stands up there; he rises into it with folded hands, like a piece somebody lifts |
| Queen Sisters | The other one is suddenly underneath, two hands under her foot, and falls away again |
| Cow and Company | A thin moon is there under her foot; she steps off it. In the saddle the cow jumps over it |

**Slowdowns** are shares of walking speed, eased in over 0.08 s and out over 0.18 s: M1 55 %, skills 35 % unless the move says otherwise,
recovery 55 %, block 45 %, hitstun and counters 0. The client applies them at the press; the server only confirms.

**Legs.** Attacks own the upper body. The legs keep walking in four directions at the speed the body really has, so feet don't
skate. Only leaps, dives, falls and rooted moves (speed 0) take the whole body.

## 3. Dashes

Speed over time: `(Distance / T - Exit) × 2 × (1 - u) + Exit`, u from 0 to 1. The first frame is the fastest, the last one is
already walking or sprinting speed, and the distance is exact at any frame rate (`Core/DashCurve`, tested).

| Dash | Distance | Time | Fastest | Ends at | Can't be hit | Cooldown |
|---|---|---|---|---|---|---|
| Side | 17 | 18f | 96 studs/s | 17 | frames 2 to 12 | 2 s, shared with back |
| Back | 15 | 16f | 99 | 14 | frames 2 to 9 | 2 s, shared with side |
| Front | 24 | 20f | 117 | 27, sprinting | never | 5 s |
| Chase (front dash not ready, somebody runs within 60 studs and 15° of your view) | 20 | 18f | 106 | 27 | never | 1.2 s |

- **Direction** comes from the stick or keys, seen from the camera: within 50° of forward is front, within 50° of back is back, the rest is
  side. Nothing held: front. What counts is the stick at the press, also when the press has to wait in the buffer: a flick of D and Q is a side dash.
- **It bends.** When the camera turns, the path turns with it, at up to 180° per second (front 120°, chase 200°) during the first three quarters.
  A strafe stays a strafe: with the camera on an enemy you circle them.
- **It passes people.** Side and back dashes go through a crowd; front and chase dash stop in front of the first one in their way.
- **The front dash ends in a strike**: at a fighter in its path it stops 4 studs short and hits (not before frame 6, so it can be seen): 5
  damage, stun 36. Blocked, you are open for 30f; missed, 22f. It is a way in, not a free hit.
- **The chase dash has no strike.** It exists so that running away is not a plan.
- **Cancel.** A side or back dash may cancel the first 6f of your own M1 or skill. Front dashes and later frames may not.
- **Perfect dodge.** An attack meets your i-frames within 9f of the dash's arrival at the server: both of you go to 35 % speed for 0.35 s,
  the dash comes back, your next hit within 2 s does 50 % more (at most 8 more). Everybody else sees two people in
  slow motion and is not slowed.
- **Look.** Two afterimages in the character's colour, FOV +9 front, +3 side. No i-frames without an afterimage; no afterimage without
  i-frames (Hikaru's ghost and Fischer's edge are the character versions of the same tell).

## 3b. On a cord (Polgar)

Only she has it, but the paths are the kit's: `Zip` and `Swing` in `Core/Paths`, the arithmetic of the pendulum in `Core/Rope`, where a cord may
catch in `Core/HookChoice` and `shared/Cords`. Numbers: `Params.Rope` of her Hook.

- **One button, decided on her own screen.** The throw takes 9 frames. Is the button still down then, and is there something to hold on to: a
  swing. If not: to the person in the sights, else to the wall. The marker shows beforehand which place it would be.
- **The answer is at once.** Her screen starts the swing by itself; the server checks the place (sight, length, height, what it is), the number per time
  off the ground and the time, and corrects only what it would never allow. Letting go is a message; until it is answered her own flight goes on.
- **Curve:** gravity 118 studs/s² (the town has more), a kick of 16 towards the view when it catches, 58 studs/s² from the stick, 66 studs/s at most. The
  cord is reeled in to 84 % so that the lowest point stays 5 studs over the floor.
- **Leaving it:** let go: all of the speed, 8 up if she is rising. Jump: 34 up. Dash: its own speed or nine tenths of the swing's, whichever is more.
- **Not for ever:** 2.5 s on a cord, two swings per time off the ground (awakened four), 4 s after landing, and any hit cuts it.

## 4. M1s

| Hit | Startup / active / recovery | Damage | Stun | Hitstop | Then |
|---|---|---|---|---|---|
| 1 | 11 / 3 / 10 | 3 | 36 | 3 | |
| 2 | 11 / 3 / 10 | 3 | 38 | 3 | |
| 3 | 12 / 3 / 12 | 4 | 42 | 4 | |
| 4 ground | 15 / 4 / 24 | 4 | down 50 | 7 | 14 studs away |
| 4 holding jump | same | 4 | down 62 | 7 | 12 up, you rise with them |
| 4 falling | same | 4 | down 56 | 9 | you hang in the air for the wind-up, then slam; breaks block, reaches the floor from 9 studs up (active 12f: longer than the way down, so that it also lands on a bad line; recovery 16f) |

- **It is a real combo.** From contact to contact the attacker needs 24 to 30f; the stun is always at least 10f longer. That is 160 ms of
  spare for bad connections. A test checks it for every character.
- **Chain window:** 36f after a swing's active frames: time enough to jump after hit 3 and come down with hit 4. Holding the button keeps going (setting). After hit 4, 120f until the next string: a full string is a decision, and whoever only hammers stands there for two seconds.
- **A skill starts the string afresh.** Whatever comes out as a skill and can hit (`MoveClass.startsAfresh`), the next punch is punch 1. So every combo reads the same: three punches, a skill, three punches, a skill. The lock after hit 4 stays. A change of piece, a takeback or a walk leave the count alone.
- **The step** (2.2 studs over 8f) is **added** to your speed. A punch never brakes a running attacker.
- **The pull:** a landed hit draws the victim up to 1 stud towards 4 studs of distance, so strings don't drift apart.
- **Blocked:** no damage, and your recovery doubles.
- **A skill that gets through to nobody costs.** Blocked, dodged or thrown at the air, a blow of one's own body recovers twice as long, by 24f at most (`Config.Feel.Miss`, `MoveClass.missed`). What flies, burns or walks by itself may miss, and so may moves marked `Loose`. The client adds the same frames, so nothing jumps.
- **A skill out of three punches is back sooner.** Three punches on somebody set them up. A skill that lands on them before they are out of it has only 60 % of its cooldown left (`Config.Fight.SetUp`, `Moves.landed`; the blind on its tile drops at that moment). Thrown out blindly, the same skill costs all of it.
- **A combo that lands** (`Screens/Combo`): the word "Combo" with its damage and, the first time, what four punches do; the picture closes in by 5 degrees for 0.35 s, a brass flash, three notes (`Config.Feel.ComboMoment`). For the first combo of a character always, for any other from 34 damage on (`Config.Game.Coach.StampDamage`). A K.O. has the bigger word and goes first.
- **Sprinting M1** is not a separate move. Your speed carries into the step; that is enough.

## 5. Being hit

- **Hitstop** freezes the two fighters involved, nobody else: 3f for a punch, 7 to 9 for enders and skills, 12 to 14 for signature moves,
  60 % of that when blocked or in a crowd. The attacker's pose creeps on at 6 %. The victim's picture shakes by up to 0.35 studs;
  its body doesn't. Speed is held and given back.
- **Hitstun** takes your legs and your turning: you can't spin to change your block side. Buffered presses are kept.
- **Knockdown.** The body becomes a ragdoll and flies on a plain throw curve that lands exactly where the data says. You can steer the landing by
  up to 5 studs with the stick. On the floor at least 6f before you may act. Then 16f getting up, safe but helpless, and 30f of
  protection that ends the moment you attack.
- **Walls** stop a throw, on every screen; the rest of it is a fall along the wall. `Body/WallHits` tells the server who hits what, where and when;
  what that does (cracks, damage, breaking through) is the map's: MAP.md, section 5.
- **Clock escape** (dash while down, from 10f after the hit): up at once, 14f protected, a dash's length in your direction.
- Hits on a falling body don't lengthen the fall.
- **Knocked out:** your body leaves the screen as a chess piece. It stays where it fell, and no button does anything until the next body
  is there. A direction you are holding by then counts at once, and the lock is as it was.
- **Ragdolls** are a picture, and every client works it out for itself: `Core/Limp` holds thirteen points together with sticks, `Control/LimpBody`
  bends the joints after them. For the rules, the server and the physics the fighter stays one upright box. So a fall needs no
  network ownership, looks the same for everybody, works on both kinds of Roblox joints, and getting up is a blend back into the
  animation in 16f.

## 6. Block and parry

- The guard is up on the frame it arrives and covers the front half, seen from where your **camera** looks.
- **Whoever teleports behind a block goes through it,** with lag as without (Daniel, 2 January 2027). What counts is where both really stand when the
  blow lands (`Fighters.stand`, section 10), not where a slow line last had them. So En Passant!!, the second press of The Queen, Mind Game and King Toss
  from behind beat a block at any ping, and whoever comes out in front of it is blocked at any ping. Turning round in time is the answer. Live test without a kit: `feel_teleports`.
- **Parry:** the blow lands within 9f of the press, **as you see it on your own screen**. Your ping neither shortens nor stretches it (section 10,
  late defence). Attacker 42f stunned, 8f hitstop, `!` badge. Letting go and pressing
  again within 24f gives a block without a parry. Projectiles can be blocked, not parried.
- Skills through a block do 25 %. The meter (100) starts to drain after 1.5 s, 30 per second. Full: 60f open, guard-break crack, `??`.
- On screen the guard is a thin arc of squares that lose their colour one after another; no bar needed.

## 7. Which way you face

**One rule: attacks go where the camera looks, with the lock on or off.** The lock only changes how you walk. Everything is
one `AlignOrientation` on the root (yaw only, responsiveness 60 to 200), always the same one.

The five rules a move can ask for:

| Rule | Meaning |
|---|---|
| Camera | Follows the camera |
| Locked | Keeps the direction it has; may still turn with the camera at up to 180° per second |
| Target | Turns to the fighter the move is about |
| Travel | Looks where the body goes |
| Free | The move turns the body itself |

### The full table

"Attack direction" is explained below. Ease between rules takes 6f, never a snap.

| State | Lock ON (also first person) | Lock OFF |
|---|---|---|
| Standing | Camera | Keeps its direction |
| Walking | Camera; legs in four directions; backwards 14 | Travel, 720° per second |
| Sprinting | Camera, only within 55° of forward; otherwise walking speed | Travel, any direction |
| Jumping, falling | Camera | Travel, half the turning speed |
| M1 and skill wind-up | Camera, there within 3f, up and down included for aimed moves | Attack direction, there within 3f, follows it until the first active frame |
| Active frames | Locked: turns with the camera, at most 180° per second | same |
| Recovery | Camera | Keeps the attack direction for 0.25 s, then Travel |
| Held moves (block, counter, barrage, King Walk) | Camera, with the move's own limit | Camera, with the move's own limit |
| Block | Camera; you may walk in any direction | Camera, for as long as you hold it. Walking back never opens your back |
| Side dash | Camera: a strafe. The path bends with the camera | Camera during the dash, then Travel |
| Back dash | Camera: you keep looking at them | Camera during the dash, then Travel. Never turns its back |
| Front and chase dash | Path and body steer with the camera, 120° and 200° per second | same |
| Hopping over, climbing | The way it goes | same |
| Dash strike | Target if there is one, else Locked | same |
| Hitstop | Locked | Locked |
| Hitstun, guard break, held, ragdoll | Locked, no input | Locked, no input |
| Getting up | Camera | Keeps its direction |
| Cutscene | The scene decides; afterwards the camera looks the way the body does | same |
| Emote | Free; the camera goes round you | Free |
| Menu open | Keeps its direction; the mouse is released | same |

### The attack direction with the lock off
Checked at the press and again on the first active frame, on the client; the server checks that it is possible.
1. An enemy within 10 studs and within 60° of the direction you **hold**: towards that one. (Holding W and A means you want the one there.)
2. Otherwise an enemy within 10 studs and 60° of the middle of the **screen**.
3. Otherwise the way the camera looks, flat.

Touch uses 80° for both. Skills never turn to an enemy on the mouse; gamepad gets 10° of pull and touch 16°, less with the setting
"Aim help". Moves labelled TARGET take the enemy nearest to the middle of the screen in their own range and cone, and show a square under
that fighter while they are ready.

### Switching in the middle of a move
The lock can be switched at any moment. The move goes on with its direction; only what happens **after** it (recovery, walking) uses the
new rule. The shoulder offset eases in 0.2 s. A dash keeps its kind.

### First person
Zoomed in all the way counts as locked: same column. No shoulder offset, arms stay visible, head and hats of your own body are hidden, own shake halved.

## 8. The camera

- Roblox's camera does orbit, zoom (0.5 to 26 studs, start 12.5), touch and right stick. We add to it afterwards and never replace it, so
  nothing breaks when Roblox changes its scripts. `EnableMouseLockOption` is off; the lock is ours and works on every device.
- **Lock on:** 2.4 studs right and 1.1 up, eased, with a sphere test so it never enters a wall. Reticle: a small open square; it closes when
  somebody is in M1 range. Mouse in the middle. Left Shift by default; Left Ctrl can be added in the settings, R3 on gamepad, a button on touch.
  The state is remembered. When a menu opens or the window loses focus, the mouse is free; the lock comes back by itself.
- **Walls:** whatever solid stands between the head and the eye, the view comes in front of it at once and goes back gently (`View/Walls`). So the camera is
  never inside a house while the body is outside, whatever shoulder, saddle and head have added to Roblox's camera.
  A statue counts as well, by its unseen body (attribute `Hides`). Roblox's own camera leaps back out; ours walks (`WallLeapStuds`).
- **Follow:** 50 % of the head's movement (setting 0 to 1), so that leaps and falls are felt without making anyone sick.
- **FOV:** the player's own value plus: sprint 6 (0.25 s), front dash 9, side dash 3, a hit of yours or on you -3 (last punch), -6 (skill), -7 (signature) for 0.18 s, a K.O. of yours -10 for 0.45 s. In within 2f, out eased. The largest
  counts; never more than 12 in all.
- **Shake** is place and roll only, never pitch or yaw: those would turn your aim. Tiny for punches, Light for enders, blocks and parries, Medium for skills,
  Heavy for signature moves. 30 % for bystanders, nothing beyond 60 studs. Never more than 1.1 studs together. Scaled by the setting; off with reduced motion.
- **White flash.** Whoever you hit, and you when you are hit, is white for 0.09 s (`Fx.struck`, `Config.Feel.HitFlash`), dimmer with bright
  flashes off. Nobody else's fights flash. Each punch of a string sounds 7 % higher than the one before.
- After a cutscene or a teleport the camera looks the way the body looks.

## 8b. A clear view

**At every moment of a fight you see yourself, your opponent and what is coming at you.** Effects are strong because of their shape, the pose
behind them, one bright accent, their timing and the hitstop. Not because they are large.

| Limit | Value |
|---|---|
| A fighter behind effects | never more than a third for longer than 0.1 s. Copies of the body itself (the white of a hit) don't count, nor what another body hides already |
| The first moment of a blow | 0.04 s: the star of a hit is seen whole. Won back slowly, so a barrage doesn't get it again and again |
| Near the lens | whatever is large and closer than 6 studs to the camera thins out |
| Other people's fights | 60 % as opaque, 60 % as much paper and chips |
| The whole picture | flashes, speed lines and tints only for one's own fight; a flash is never brighter than half and gone after 0.2 s |
| Lights | an eighth of ink is mixed into every glowing colour (`NeonInk`) |
| Cutscenes | may fill the screen of the people in them, nobody else's |

- **How:** `View/ClearView` looks from the camera at ten places on each of the fighters that matter (oneself, the opponent, then the nearest; two on phones,
  four on a good computer). It finds the effects in between and thins them all by the same share until 82 % of the body can be seen, and no more than that takes, down to 1.5 % of one part at the least (a tower is five of them one behind the other, a herd of cows twenty-five). That happens after an effect has been drawn and without its
  knowledge, so it holds for every move of every character, also for those nobody has written yet, and for rubble and craters.
- **What it can't do** is make a bad picture good: a move that is thinned out all the time looks weak. So **build moves that need no thinning.** Big pictures
  stand behind or beside the fighters, over their heads or on the floor; or they are outlines, arcs and thin shapes. What someone holds in front of themselves is small or see-through in the middle.
- **Thin and the whole picture:** Crown Taker's cuts keep three quarters of their opacity whatever stands behind them (`Pool.keeping`, `Keep` in a style of
  `Moves/Swings`). They are lines one sees past anyway, and thinned like a tower they were gone. Only for effects that narrow.
- **Whose fight it is** follows from the blows of the last 6 s (`Moves/Rivals`). What an effect draws belongs to whoever's cue it runs in (`Fx/Whose`); nobody has to say so.
- **The opponent has a rim:** a thin ivory line round the one I traded blows with last. It is drawn over effects and over my own back, never through the map, and never round somebody who has made themselves unseen. One Highlight at most, none on Low.
- **Past one's own shoulder.** What hides an opponent most at arm's length is one's own back. With the lock on the camera stands far enough right and up to look past it.
- **Test:** `lune run tests/live/run cover` watches moves through the eyes of three people. All of them: `tests/stress/cover`, with pictures if one names the seconds, and the table of the worst from `tests/stress/cover_table`.

Numbers: `Config.Art.ClearView`.

## 9. Input

**Buttons**

| | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Punch | Left click (hold) | R2 | Big button, low right |
| Block, parry | F | L2 | Beside it |
| Dash, escape | Q | B | Beside it |
| Skills 1 to 4 | 1 2 3 4 | X, Y, L1, R1 | Arc above |
| Special | R | D-pad up | Smaller, end of the arc |
| Awaken, domain | G | D-pad down | Appears when ready |
| Jump | Space | A | Roblox's place, ours to draw |
| Lock | Left Shift | R3; with an enemy near the middle: lock on to them | Small button over the arc |
| Emotes | B | D-pad right | Small, top right |
| Players and duels | Tab | in the menu | Small, top right |
| Menu | M | D-pad left | Small, top right |
| Use | E | hold X at a prompt | Tap the prompt |

- Lock-on for gamepad: strength 6, range 85, lets go at 100 studs, when they are hidden for 1 s, or on R3. Right stick flicks to the next enemy.
- **One buffer for everything: 12f.** A press that can't happen yet is kept and done at the first possible frame: end of a move, of a stun, of a
  cooldown, of getting up, of a scene. Only the last press is kept. Block is never buffered; it simply counts while held, also through a scene.
- Priority if two are due on the same frame: escape, block, dash, skill, M1.
- **A press does the whole move or says no at once.** The client knows cooldowns, stuns, statuses, the meter and how long the running move still
  takes. If that can't change within the buffer, the button shakes, there is a short knock and a word ("Not ready yet"), and the press isn't
  sent at all: nothing comes of it later (`Control/Refusals`). Otherwise it waits, here and on the server. Punches hammered in the middle of a
  punch stay quiet, because that is how one plays a string.
- **A move that has begun is ended only by a blow.** A signature cut in the middle of it holds its time still; when the cut is over the blow
  lands and the move goes on where it was. Two moves that collide are both given back.
  When the awakening runs out in the middle of a move, that move is still finished awakened, and only then the buttons change; a press that was on
  its way counts for the old buttons (0.4 s), and Witty's Big King waits that long for it.
- **After a scene the buttons work from the first frame with the player's own camera**: the start of the last shot (CUTSCENES.md, *Return*).
- Vibration: Light 0.1 s when you hit, Medium when you are hit, Heavy for domains.

## 10. Prediction and the server

Your body belongs to your client; hits, health and stuns belong to the server. What each side does when you press:

| At | Client | Server |
|---|---|---|
| 0 | Can I? Pose, slowdown, facing, motion, swing sound, first effect. Sends button, look, point, stick, target | |
| half the ping | | Can they? Starts the move, keeps the press for the buffer and 6f more (it may have overtaken what it waits for), or refuses with a reason |
| first active frame | Flash and sound at the contact point if the client's own test touches someone ("expected hit"), no numbers, no stun, own hitstop at most 3f | |
| first active frame + half the ping | | Rewinds everybody to what the attacker saw, tests, decides, tells everyone near |
| whole ping later | Real hit: victim reacts, damage number, badge. Nothing there: the small flash stays unanswered | |

- **Rewind** is ping + 0.1 s (how far behind others are drawn), at most 0.35 s. A target counts as hit if the box touches it there **or** now.
- **Late defence.** The server decides a blow half a ping before the defender sees it, and their button takes the other half to come back. So a press
  that was in time on their screen comes too late here. Then the blow is taken back (health, stun) and dealt again against the block or
  the dash, and the usual rules say what it is: `Body/LateDefence`. Up to 0.25 s of ping, 3f of slack, only for plain hits on somebody who was
  free to act; a throw or a knockdown stays. If the attacker has teleported in between, the blow still comes from where it was struck. The defender's client doesn't let the hit interrupt the block or dash until it has the answer.
  Dash i-frames count from arrival as well, so a dash is never worse at a high ping.
- **Teleports** (Blinks, scenes) start the server's record of a body afresh: nobody is hit where they stood before, or on a way nobody walked.
  The body of a player is still heard of from the old place until the news has gone there and back (the ping and 0.08 s). For so long
  `Fighters.stand` says the new place, for their blows, for blows on them and for the side a block covers. Afterwards only where their own screen has them counts.
- **Rising or falling** decides hit 4 in the air. A body reaches the server 1 to 3 frames after its button, so the server counts it as 0.03 s further on.
- **Refused:** the pose fades out in 6f, motion stops, speed comes back. Position is not pulled back unless it is more than 8 studs wrong;
  smaller errors are eased away over 0.12 s. What the client can know it doesn't start: with Zugzwang or a misfire on them the player
  hears so at once, and the server, which is asked all the same, makes them pay. A cooldown that was only shown here goes away again with the move.
- **Knockback** is sent once, with its starting place. The victim's client flies it from the moment it hears of it, whole: skipping what the message took
  would be a jump at the hit, which is the moment everybody looks at. It aims at the landing place the server worked out, so all agree on that.
- **Other people's dashes, steps and knockback** are drawn from the order, not from the positions that follow a tenth of a second later:
  `Core/FlightView` runs the same path and shifts the picture (the root joint) ahead of the body; when the body has come, the rest is worn off
  at 5 studs per second or 18 % of its speed, whichever is more.
- **The movement check** is a bucket of studs that every permitted movement fills (walk, dash, push, scene) and real movement empties, with 15 % slack.
  Late packets can't empty it. Too fast: put back to the last good place, softly. It takes 25 studs more than everything allowed, so
  a burst after lost packets is no reason. The server moves the body itself, and whoever goes on as if nothing had been said is put back to
  the same place every 0.5 s or so until they stay. Nobody is kicked and nobody is punished for lag.
- **How high** is an account of its own (`Core/RiseAllowance`): since the last floor one jump, a second one once the client has said so, what we threw or
  lifted them, and 2 studs. Beside a wall also a climb, until the feet are 2 studs over its edge. The button and the body come separately, so too high is a debt for 0.6 s first; a landing doesn't
  wipe it out. A third jump is put back, at any ping, and nobody else ever sees it.
- **Hanging in the air:** 4 s without coming down 6 studs, outside of casts and holds, and one is set on the floor below (`Feel.MoveBudget.Hang`).
- **The second jump** is made by the client at once (`Control/Movement`), said (`AirJump`), counted by the server (`Body/AirJumps`) and told to everybody near.
  A claim that comes a little before the end of a stun is asked again for 0.3 s.

## 11. Slow motion

Every fighter has their own clock (`Fighters.time`, `Bodies.time`): 1 normally, 0 in hitstop, 0.35 in a perfect dodge, 0.45 for the two
people of a K.O. Moves, stuns, cooldowns, poses and effects of that fighter follow it. Projectiles and minions follow their owner's.
**The world and everybody else never slow down.** A third person who walks into a slow pair simply is faster than them; that is allowed.

## 12. How it is checked

Automatic (viewer, two clients at 0, 80 and 200 ms, lock on and off):
`lune run tests/live/run feel_` plays all of this with the real game code; the rules themselves are in `tests/specs/feel_*`.
- `feel_airjump`: the second jump at 0 ms, at 200 ms and at 200 ms with 40 of jitter and 5 % lost: same frame, how high, once, held, just before landing,
  with the dash in both orders, stunned, blocking, and a client that cheats.
- Frame of the first visible reaction after any press: 1. Time from M1 press to the attacker's own hit feedback: 11f at any ping.
- Dash distance within 0.5 studs, speed never rising inside a dash, final speed equal to walk or sprint.
- Every direction in the table of section 7, within 5°, including a lock switch in each phase of a move.
- A string at 200 ms with 40 ms of jitter: hits 2 to 4 can't be blocked or dodged. A parry pressed 4f before contact on the victim's screen works at 200 ms.
- Knockback: landing place within 1 stud on all three machines; for spectators no step more than a third of a stud off the pace
  between two drawn frames (that one frame is when the late body starts to move under the picture).
- Front dash hit, blocked and missed; chase; dash cancels; downslam through a block and onto the floor; guard break; Simul burst; buffer;
  held and placed by the server; the camera at the shoulder, at a wall and in first person; gamepad, touch, menus.
- Dashes, the string and its throw between machines with 30 and 144 frames per second; a K.O. in the middle of something and the next
  body; every setting that changes the controls.
- Sprints and front dashes up and down stairs and ramps, and over an edge.
- 60 s of random fighting: no corrections above 2 studs at 80 ms; no movement flags at 200 ms with 5 % loss.

By a person in Studio: whether the sprint feels fast without feeling loose, the weight of hitstop, the strength of shake, whether the
soft targeting ever picks the wrong one, touch button places, vibration.
