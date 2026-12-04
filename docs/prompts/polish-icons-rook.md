# Prompt: polish the badges and the rook, and add a sparring dummy

Follow-up to `build-gotham.md`. Paste the box below into Claude Code from the repo root as **one message**. Effort: **high**. The badges and rook are simple visual work, but the sparring dummy needs real AI behaviour.

---

````
Three jobs in the Gotham MVP: polish the chess-annotation badges, rebuild the rook model, and split the training area into two dummies (an idle one and a sparring one that fights back). Don't change Gotham's combat timing, damage, hitboxes or any existing rule in src/shared/Core.

Read first: CLAUDE.md, docs/mvp.md (section 4, "UI language"), src/client/Effects/Annotations.luau, src/client/Visuals/Gotham/Pieces.luau, src/client/Visuals/Gotham/Rook.luau, the Annotations, Arena and Dummy sections of src/shared/Config.luau, and src/server/Dummy/ (DummyService, Brain).

## 1. Annotation badges

Match the look of Chess.com's Game Review move icons: a filled circle with a white symbol, using their colour for each category. This is a deliberate choice for the testing build. Log it in DECISIONS.md as "temporary: replace before public release".

Expand Config.Annotations to the full ten-badge set. Colours are approximate starting values; put them all in Config so they can be tuned by eye.

| Key | Symbol | Colour (approx.) | Fires when |
|---|---|---|---|
| Brilliant | !! | teal (28, 196, 190) | perfect dodge; THE ROOK lands |
| Great | ! | blue (92, 140, 220) | successful parry |
| Best | star icon | green (128, 182, 76) | full 4-hit M1 combo lands clean |
| Excellent | thumbs-up icon | green (118, 170, 70) | Knight Fork hits two targets |
| Good | tick icon | soft green (150, 175, 120) | a hit fully blocked |
| Book | book icon | tan (168, 136, 101) | first hit landed in a fight (an "opening" move) |
| Inaccuracy | ?! | yellow (240, 200, 60) | Gotham's passive tell (replaces "Dubious") |
| Mistake | ? | orange (240, 150, 50) | the attacker who got parried |
| Miss | cross icon | reddish orange (235, 100, 70) | a skill whiffs (Knight Fork hits no one, En Passant with no capture) |
| Blunder | ?? | red (225, 60, 60) | THE ROOK misses; getting guard-broken |

Rename existing call sites to the new keys (Good -> Great for parries, Dubious -> Inaccuracy). For the non-text symbols (star, thumbs-up, tick, book, cross), draw them from Frames or ImageLabels you build in code. Don't rely on emoji: they render differently on each device.

Fix these on every badge:
- Padding: the symbol must sit inside the circle with about 15% padding (UIPadding), never touching the edge.
- Contrast: symbols are white, except on Inaccuracy (yellow), where they're dark brown (65, 36, 2).
- Dark outer ring: a 2-3 px dark outline outside the white stroke so badges read against bright effects.
- Camera-relative position: use StudsOffset (camera space), not StudsOffsetWorldSpace, so the badge always sits up and to the right of the head on screen, whatever the camera angle.
- Readable size at distance: keep the pop-in, rise and fade, but clamp the badge so it never renders smaller than about 40 px on screen.
- Stacking: if two badges fire on the same character within 0.3s, stack them vertically instead of overlapping.

## 2. The rook

Rebuild Pieces.rook as a proper Staunton-style rook. Keep the same function signature, scale behaviour and pivot (base at the model's pivot), so every caller (hand-forming rook, thrown projectile, ghost trail, shards) keeps working.

Silhouette, bottom to top, in units before scale:
1. Base plate: wide, thin (diameter ~2.8, height ~0.3)
2. Base flare: a tapered ring from ~2.6 down to ~2.0
3. Collar ring: a thin ring (diameter ~2.1)
4. Body: tapered, narrower at the bottom (~1.6) and wider at the top (~1.9). Build the taper from stacked cylinders or a wedge ring. No visible stepping from the gameplay camera distance.
5. Neck ring: a thin ring under the crown (~2.2)
6. Crown: diameter ~2.5, height ~0.55
7. Battlements: 6 merlons evenly spaced around the crown's rim with clear gaps between them. Cut a shallow recess into the crown's top so it reads as hollow.

Materials and colour:
- Use a brighter, warmer gold than Config.Arena.Gold. Add Config.Rook.Color (start around 240, 190, 70) so it can be tuned.
- Thrown rook: Foil (or SmoothPlastic with high Reflectance) instead of Metal, plus a soft gold Highlight (low fill, solid outline) or a PointLight so it reads against the dark arena.
- Hand-forming rook: keep Neon, fading in.
- Shards on impact: same gold and material as the thrown rook.

Keep the existing Trail, but match its colour to the new gold.

## 3. Two training dummies

Replace the current dummy setup with two dummies side by side in the arena, each with its own name plate.

### Dummy 1: "Training dummy" (idle)
- Stands still and takes hits. Idle is its default.
- The existing dummy menu (M) and all six behaviour modes (Idle, Block, Counter, DashSpam, Repeat, Projectile) now control this dummy only, so the testing tools keep working.
- Keeps the HP bar, damage numbers, combo counter, DPS and auto-heal.

### Dummy 2: "Sparring dummy" (fights back)
- **Off by default:** it stands still with a dim, neutral look.
- **Hold E to activate:** a ProximityPrompt on it reading "Hold E: start sparring" (HoldDuration about 1 second, range about 12 studs). This works with keyboard, gamepad and touch.
- **When active:** its eyes and outline glow red, its name plate reads "Sparring dummy (active)", and it fights the player who activated it.
- **Hold E again** ("Hold E: stop sparring") to turn it off. It also turns off by itself if that player dies, resets, leaves, or moves more than about 60 studs away. When it turns off, it walks back to its spot and refills its HP.

How it fights. It goes through the same server combat system as a player (Combat.handle and the same move data), so every rule applies to it: hitstop, i-frames, block, parry and guard break.
- **Kit:** the 4-hit M1 combo, side/back/front dash and block. No skills or domain.
- **Spacing:** walks into range, swings, and backs off. It doesn't stand glued to the player.
- **Reactions are human, not perfect:** there's a reaction delay (start around 0.25s, with random jitter) before it responds to anything the player does. It never reacts on the first frame.
- **Defence by chance:** when the player attacks, it sometimes blocks (around 30%), sometimes side-dashes (around 15%), and rarely parries (around 5%). Otherwise it takes the hit.
- **Fair offence:** it never attacks during its own stun, hitstop or ragdoll, it respects the player's wake-up i-frames, and it pauses briefly (around 0.6s) after finishing a combo so the player can fight back.
- **Difficulty presets** in Config (Easy, Normal, Hard) that scale the reaction delay, block, dash and parry chances, and aggression. Default to Normal. Add a difficulty picker to the dummy menu.

Put the sparring brain's decisions (reaction timing, choosing block, dash or parry, when to attack, when to pause, when to turn itself off) in a pure Luau module under src/shared/Core, so it can be tested with Lune. The Roblox side (movement, the ProximityPrompt, visuals) stays thin.

## Checks you can run
- All Lune tests still pass, luau-lsp is clean, and the Rojo build succeeds.
- Add a test that every annotation key used anywhere in src exists in Config.Annotations.
- Add Lune tests for the sparring brain: it never acts before its reaction delay, never attacks while stunned or during the player's wake-up i-frames, pauses after a combo, its block/dash/parry choices roughly match the configured chances over many runs, and it turns off in each stop condition.

## Done means
- Every badge and the rook render as described, and both dummies work as described.
- The checks pass.
- DECISIONS.md logs the Chess.com-style choice as temporary.
- Your summary ends with "What I need from you": Studio steps to see each of the ten badges (which dummy mode and which action triggers each one) and the rook from the gameplay camera, how to start and stop the sparring dummy and what it should feel like on each difficulty, plus the Config values to tune if the gold, a badge colour or the sparring difficulty feels off.
````
