# MVP spec: Gotham + Training Dummy

**Goal:** prove the combat *feels* good before building anything else. One character, one dummy, one room, done properly: tight i-frames, readable cutscenes, satisfying effects.

All frame numbers assume **60 fps** (1 frame ≈ 16.7 ms). They're starting values for tuning, not final balance.

---

## 1. Scope

**In**
- GothamChess: full kit (M1 combo, dashes, block/parry, 3 skills, passive, domain + finisher)
- Training dummy with tuning tools
- One practice arena ("the Studio")
- Core combat systems: hit detection, hitstun, hitstop, knockback, ragdoll, i-frames, cutscene lock

**Out**
- Other characters, multiplayer matchmaking, progression, shop, awakening (stretch goal only)

---

## 2. Core combat foundation

The game feels good or bad here. Build this first and tune it hardest.

### M1 combo (4 hits)
| Hit | Startup | Active | Recovery | Hitstun on target | Notes |
|---|---|---|---|---|---|
| 1 | 5f | 3f | 8f | 14f | Jab |
| 2 | 5f | 3f | 8f | 14f | Cross |
| 3 | 6f | 3f | 10f | 16f | Hook |
| 4 | 8f | 4f | 18f | Knockback | Launcher; breaks guard |

- Chain window: the next M1 must be pressed within **20f** of the last hit, or the combo resets.
- Hit 4 ends the string: knockback plus a short ragdoll. No infinite loops.

### Hitstop (the most important feel lever)
Both attacker and target freeze briefly on impact. This is what makes hits feel heavy.
| Hit type | Freeze |
|---|---|
| M1 1–3 | 3f |
| M1 4 | 6f |
| Skill hit | 8–12f |
| Finisher | 20f + slow-mo |

### Block and parry
- **Block** (hold): cuts damage by 80%. Fills a guard meter.
- **Guard break**: M1 hit 4 or a full guard meter, 60f stun.
- **Parry**: the first **6f** of a block press. A successful parry stuns the attacker for 30f and shows "!" Great.

### Knockback, ragdoll, get-up
- Ragdoll on launcher and big skill hits.
- **Wake-up i-frames: 30f** after getting up, so nobody can be juggled forever.

---

## 3. I-frame design

**Principle:** i-frames have to be *earned* and *readable*. A player should always be able to see why a hit whiffed.

### Visual tell
During any i-frame window, the character leaves a **translucent afterimage trail**, and their silhouette briefly desaturates. Players learn the timing by sight.

### I-frame table
| Action | I-frame window | Cooldown | Notes |
|---|---|---|---|
| Side dash | frames 3–12 (~0.15s) | 2.0s | The main defensive tool |
| Back dash | frames 2–9 | 2.5s | Shorter window, safer spacing |
| Front dash | **none** | 1.5s | Gap-closer, deliberately risky |
| En Passant (Move 2) | frames 2–14 | Skill CD | See capture rule below |
| Wake-up | 30f after get-up | n/a | Anti-juggle |
| Domain cast | Whole cast animation | n/a | Can't be interrupted during the cast |
| Cutscene (finisher) | Both players, whole cutscene | n/a | Also invulnerable to third parties later |

### Perfect dodge ("Brilliant dodge")
If a dodge's i-frames absorb a hit within the **last 4 frames** before it would have landed:
- 0.3s slow-motion for everyone
- "!!" Brilliant icon above Gotham
- Small refund on the dodge cooldown

This is the signature feel moment. It rewards precise timing and makes great defence look like great offence.

### Anti-abuse rules
- Side and back dash share a cooldown after two dashes in a row.
- Recovery frames are never invulnerable.
- No i-frames on any attack's startup, except the domain cast.

### Networking
- The server owns i-frames and hit validation. The client plays animations and effects immediately so it feels instant.
- Lag compensation: the server checks hits against where the target was up to **~100ms** ago, so dodges that looked clean on your screen count.

---

## 4. Gotham's kit: build spec

### UI language: chess annotation symbols
Feedback across the kit uses chess annotation badges, so it reads as "chess" instantly. The testing build styles
them after Chess.com's Game Review icons (a filled circle with a white symbol); that look is **temporary** and
must be replaced before any public release (see DECISIONS.md). Colours live in `Config.Annotations`.
| Badge | Symbol | Colour | Fires when |
|---|---|---|---|
| Brilliant | !! | Teal | perfect dodge; THE ROOK lands; En Passant capture |
| Great | ! | Blue | successful parry |
| Best | star | Green | full 4-hit M1 combo lands clean |
| Excellent | thumbs-up | Green | Knight Fork hits two targets |
| Good | tick | Soft green | a hit fully blocked |
| Book | book | Tan | first hit landed in a fight |
| Inaccuracy | ?! | Yellow | Gotham's passive tell |
| Mistake | ? | Orange | the attacker who got parried; THE ROOK blocked |
| Miss | cross | Reddish orange | a skill whiffs (Knight Fork hits no one, En Passant with no capture) |
| Blunder | ?? | Red | THE ROOK misses; getting guard-broken |

### Passive: Internet's Chess Teacher
- Track the last moves the enemy used against Gotham.
- If the same move is used **twice in a row**, the third time the enemy gets a yellow outline and a "?!" icon **0.4s before** the move fires.
- Dummy test: "Repeat" mode (see section 5).

### Move 1: THE ROOOOK!
| Field | Value |
|---|---|
| Startup | 18f (deliberately slow and punishable) |
| Cost | 10% of current HP on cast |
| Projectile | Medium speed, straight line, 1 target |
| On hit | Knockdown, hitstop 12f, "!!" Brilliant, HP cost refunded |
| On miss | Rook shatters, "??" Blunder, no refund |

**Cutscene beats (on hit, ~1.2s):**
1. Gotham winds up, voice line "THE ROOOOOK!", and a gold rook forms from particles in his hand.
2. Throw. The camera tracks the rook for 6 frames.
3. Impact: hitstop, screen shake (medium), FOV punch, chessboard-square shockwave decal on the floor.
4. Green heal particles stream from the target back into Gotham (the refund), and "!!" pops up.

**On miss:** the rook hits the ground and cracks, Gotham facepalms, "??" in red.

### Move 2: En Passant
| Field | Value |
|---|---|
| Motion | Diagonal sidestep |
| I-frames | Frames 2–14 |
| Normal use | Dodge only, no damage |
| Capture | If an enemy dash or projectile passes through Gotham during the i-frames, he gets an automatic counter |

**Capture cutscene (~0.8s):**
1. 0.2s slow-mo; the camera snaps to the side.
2. A ghost pawn afterimage strikes the enemy from behind.
3. "HOLY HELL" text pop and voice line; hitstop 10f.

### Move 3: Knight Fork
| Field | Value |
|---|---|
| Motion | L-shaped leap: up and forward, then a sharp sideways cut |
| Armour | None (not an escape tool) |
| Landing | AoE that hits up to 2 targets |
| Effect | 45f stun on each target |

**Effects:** a knight-shaped motion trail during the leap. On landing, forked lightning links the two targets, with an "Excellent" (thumbs-up) badge if it hits two.

### Domain: Guess the Elo
| Field | Value |
|---|---|
| Duration | 20s |
| Cooldown | Long (one per fight) |
| Sure-hit | Every enemy inside gets an Elo rating, starting at 2000 |

**Rating rules**
- Each hit taken: −50 to −150 depending on the move.
- Each attack the enemy whiffs: −75.
- **Cap:** at most −250 per second, so it can't collapse in one combo.

**Damage tiers (Gotham vs the rated enemy)**
| Rating | Damage multiplier |
|---|---|
| 2000–1500 | ×1.0 |
| 1499–1000 | ×1.15 |
| 999–500 | ×1.3 |
| Under 500 | ×1.5 |

**Cast cutscene (~1.5s, i-frames throughout):**
1. Gotham puts on a headset. A digital glitch ripples across the screen.
2. The arena dissolves into a stream layout: a webcam frame in the top corner showing Gotham's face, a chat column scrolling pre-written joke messages (no real usernames), and a "LIVE" badge.
3. "2000" appears over the enemy's head with a chess-clock click.

**During the domain:** every rating drop plays a click, and the number flashes. The chat reacts to big hits ("??", "he's 400 bro").

**Finisher at 300 (~4s cutscene, both players locked):**
1. Everything freezes. The camera snaps to Gotham's webcam.
2. Gotham screams "IT'S **THREE HUNDRED**?!"
3. The camera whips up to the sky: a giant rook falls.
4. Impact: hitstop 20f, white flash, the board shatters like glass.
5. Back to the arena. The enemy takes heavy damage (not an instant kill; that's tunable).

---

## 5. Training dummy

The dummy is a **tuning tool**, not just a punching bag. Two stand side by side:
- **Training dummy** (left): idle by default; the menu's behaviour modes below drive it.
- **Sparring dummy** (right): off by default. Hold E on it to make it fight you with the M1 combo, dashes and
  block, through the same combat rules as a player, with human reaction times and Easy / Normal / Hard presets
  (`Config.Sparring`). Hold E again, die, reset, leave or walk 60+ studs away to stop it.

### Display
- HP bar with floating damage numbers
- Combo counter and damage per second
- Elo rating (shown in domain tests)

### Behaviour modes (toggle in a menu; training dummy only)
| Mode | What it tests |
|---|---|
| Idle | Combos, damage |
| Block | Guard break, parry timing |
| Counter on hit 3 | I-frames, perfect dodge |
| Dash spam | En Passant capture |
| Repeat same move | Gotham's passive tell |
| Projectile | Dodge timing at range |

### Debug overlay (developer only)
- **Frame-data bar:** colour-coded startup / active / recovery, with i-frame windows highlighted in blue.
- **Hitbox visualiser:** shows attack and hurt boxes.
- **Slow-motion toggle** (0.25x) to review i-frames frame by frame.
- **Reset button** to restore HP and cooldowns.

---

## 6. Cutscene system rules

- **Combat cutscenes stay under 4s.** Longer kills the pace of the fight.
- Both players are locked and invulnerable during a cutscene.
- Camera: scripted shots with tweens, letterbox bars for domain and finisher cutscenes only.
- Not skippable in combat. Effects play on each client and stay in sync with the server's timing.
- Later, for multiplayer, bystanders can't hit locked players.

---

## 7. Effects and sound style guide

### Visual identity
- **Palette:** gold, black and white (chessboard). Gotham's accent is gold.
- **Motifs:** board squares (shockwaves, floor decals), chess pieces (projectiles, afterimages), annotation symbols (feedback).

### Screen shake tiers
| Tier | Used on |
|---|---|
| Light | M1s |
| Medium | Skills |
| Heavy | Domain cast, finisher |

### Sound
- **M1 impacts:** layered punch plus the "thock" of a piece placed on a board. Small, satisfying, unmistakably chess.
- **Rating ticks:** chess-clock click.
- **Perfect dodge:** whoosh, then silence during the slow-mo.
- **Voice lines:** use sound-alike placeholders. Don't use a real person's voice without permission (see guardrails).

---

## 8. Asset list

**Animations (~17)**
idle, run, M1 ×4, side/back/front dash, block, parry, guard-break stun, hitstun, ragdoll, get-up, Rook throw, En Passant, Knight Fork, domain cast, finisher reaction

**Models**
rook projectile, ghost pawn, studio overlay frame, training dummy, arena

**Effects**
afterimage trail, impact sparks, board-square shockwave, heal stream, glitch transition, forked lightning, glass shatter, annotation pop-ups

**Sounds**
M1 thocks, dash whoosh, block/parry, Rook cast/impact/shatter, clock clicks, chat ping, voice line placeholders

**UI**
HP bars, cooldown icons, annotation pop-ups, Elo counter, dummy menu, debug overlay

---

## 9. Milestones

1. **Feel prototype:** movement, M1s, dashes with i-frames, block/parry, hitstop, dummy with frame-data overlay.
   *Exit test:* the dashes and hits feel good with placeholder animations.
2. **Gotham skills:** Rook, En Passant, Knight Fork, passive.
3. **Domain:** Guess the Elo with the cast and finisher cutscenes.
4. **Polish:** effects, sound and camera pass.

**Success test:** hand it to someone who plays *Jujutsu Shenanigans*. If they pick up Gotham without being told the controls, and they say "ooh" on a perfect dodge, the MVP has done its job.

---

## 10. Reality check

- **Claude can author animations, but it can't see them.** It can write scripts that generate keyframe animations (poses on the rig's joints, with timing and easing), procedural motion, particle effects and camera shots. Fast, snappy moves (M1s, dashes, throws) suit this well.
- **The bottleneck is the feedback loop.** Claude works blind, so every animation is: generate → preview in Studio → screen-record → describe or show what's off → regenerate. Budget time for several rounds per move.
- **Hardest to get right this way:** weight and follow-through on big cinematic moments (the finisher, the domain cast). If those still feel stiff after a few rounds, that's when to bring in Moon Animator or a commissioned animator, and only for those moments.
