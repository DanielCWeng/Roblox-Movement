# Prompt: polish the annotation badges and the rook

Follow-up to `build-gotham.md`. Paste the box below into Claude Code from the repo root as **one message**. Effort: **medium** is enough (visual polish, two or three files).

---

````
Polish two visuals in the Gotham MVP: the chess-annotation badges and the rook model. This is visual work only. Don't change combat timing, damage, hitboxes or any rule in src/shared/Core.

Read first: CLAUDE.md, docs/mvp.md (section 4, "UI language"), src/client/Effects/Annotations.luau, src/client/Visuals/Gotham/Pieces.luau, src/client/Visuals/Gotham/Rook.luau, and the Annotations and Arena sections of src/shared/Config.luau.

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

## Checks you can run
- All Lune tests still pass, luau-lsp is clean, and the Rojo build succeeds.
- Add a test that every annotation key used anywhere in src exists in Config.Annotations.

## Done means
- Every badge and the rook render as described.
- The checks pass.
- DECISIONS.md logs the Chess.com-style choice as temporary.
- Your summary ends with "What I need from you": Studio steps to see each of the ten badges (which dummy mode and which action triggers each one) and the rook from the gameplay camera, plus the Config values to tune if the gold or any badge colour looks off.
````
