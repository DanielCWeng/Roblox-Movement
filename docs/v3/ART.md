# Art direction: Toy Box Grandmaster

> **A chess set came to life in the night and it fights like an anime.** Everything you see is something a very good toymaker would have
> made from painted wood, felt, brass and paper. Everything that moves fast is ink and cut paper. Nothing glows without a reason.

Ten people must be able to work from this page and make one game. When in doubt, ask: *is it carved, sewn, cast, printed or cut out?*
If it is none of these, it doesn't belong here.

![Palette, type, badges](img/palette_type_badges.png)

## 1. The five rules

1. **Big, plain, readable.** Three sizes in every object: one large shape, two medium, a few small. No noise in between.
2. **Dark line, flat colour, hard shadow.** Objects are separated by an edge (a darker trim, a bevel), not by outlines everywhere.
   Interface panels have a real ink line and a hard shadow down right.
3. **Squares.** Our dust, sparks, badges, screens and health are square. A circle is a tool of last resort. That one rule makes a screenshot ours.
4. **Quiet world, loud fight.** The map stays in wood, felt and paper. Full saturation belongs to fighters, effects and danger.
5. **Straight face.** It is funny because the world takes itself seriously. The gag is the scale and the timing, never a winking object.
   At most one written joke in view at any place.

**Not ours:** neon grids and sci-fi panels, purple energy balls, swirling orbs, gradients on buttons, drop-shadow blur, emoji, generic low-poly
trees, rarity colours, 3D bevelled logos, gold coins raining down, "epic" particles without direction.

## 2. Colour

| Name | Hex | Where | Never |
|---|---|---|---|
| Ivory | `#F2E8D5` | Paper, light squares, white pieces, text on dark | Pure white anywhere except a flash |
| Ebony | `#1E1B22` | Ink lines, dark pieces, text | Pure black anywhere |
| Felt | `#2F5D50` | Table cloth, calm panels, grass in the park | Text on it in anything but Ivory |
| Brass | `#D9A441` | Focus, reward, clocks, bells, the one precious thing in view | Large areas |
| Walnut | `#6B4430` | Dark squares, furniture, frames | |
| Maple | `#C99A62` | Floors, tiles, buttons | |
| Flag | `#D9483B` | Danger, low health, a clock running out, defeat | Decoration. If it is Flag, somebody is in trouble |
| Ink | `#27304A` | Shadow, night, quiet text | |
| Mint | `#5CB88E` | Ready, healed, your health | |
| Sky | `#7EB2CE` | Distance, water, blocked hits | |

- **Shares of any picture of the world:** 60 % Maple, Walnut and Ivory, 25 % Felt and Ink, 10 % the colour of the district, 5 % Brass and Flag.
- **The map has the same colours in softer tones** (`Config.Place.Paints`; `MapKit/Paint` knows no others). Daniel, 31-12: "slightly more muted as well so the characters are visible". The table above holds in full strength for fighters, effects, panels and danger. On the map:
  - *The ground* is one calm range: `Street` for all streets and the floors of all rooms, `Lawn` for all blocks, both light (L 78 to 84 of 100) and a little warm or green, smooth, with nothing on them but thin joints. Only the Board has a pattern: `Light` and `Dark`, softer than Ivory and Walnut and 25 to 30 apart, so that it stays a chessboard. **Never grey, never of a middle brightness:** most clothes are dark or grey, and in the shade they vanish on exactly that. Measured on 31-12 (new town, sixteen views, all twelve characters; hard to see: less than 55 % of the body is clearly apart from what is behind it): old strong colours 25 % hard to see, calm but grey ones 31 %, these 20 %. On `Lawn` 90 % of a body stands out, on the Board 80 %, in the streets 57 to 71 %, before shaded fronts and in rooms about 50 %: that is the weakest place, and dark suits before dark wood are the weakest pair. So the walls of rooms are light or have a colour, too.
  - *Houses* keep one colour each, by which one knows them, but no large face is as strong as a character (chroma 32 at most). No large face in full red, gold or white; Flag at full strength only warns (rails, lamps).
  - *No grain and no weave under the feet:* what one fights on is `SmoothPlastic`.
  - *The study* behind it all stands in a haze that takes its colours back.
  - Shade is where people get lost, so it is not deep: `Lighting.Ambient` and `OutdoorAmbient` in `default.project.json`.
  - Whoever changes a tone or adds a large face measures it: `tools/viewer/viewer contrast` puts all twelve characters before every floor and front, 15, 40 and 80 studs from the player, and says how much of each body is clearly apart from what is behind it. `tests/specs/paint.spec.luau` keeps the limits.
- **Light and dark versions:** mix towards Ivory for light (15 or 30 %) and towards Ink for dark (20 or 40 %). Never towards grey.
- **Character colours** are in each data file: Main (effects, name), Accent (second effect colour), Ink (dark part of effects). An effect uses these three and
  Ivory, nothing else. That is how you know whose it is.
- **Badges over the head** are the one exception to our own colours and to the rule about squares: round discs with the names, signs and colours of
  Chess.com's game review (Brilliant teal, Great blue, Best and Excellent green, Good soft green, Book tan, Inaccuracy yellow, Mistake orange, Miss pink,
  Blunder red), because every player knows them. Daniel asked for this on 30-12. Numbers in `Config.Art.Badges`; the signs are drawn by us. One's own stands beside the head and is smaller: in the middle it would hide whom one is hitting.
- **Words over a hit** (`Fx/Shout`) only where everybody quotes the word anyway: "takes, takes, TAKES!", "PREMOVED", and what the king says who walks through your punches. Texts in `Words.Shouts`. Whoever adds one asks first whether a badge wouldn't do.
- **Colour is never the only sign.** Good and bad also differ by shape and symbol. The setting for colour blindness changes Flag to `#D55E00`
  and Mint to `#0072B2`.

## 3. Materials

Only these. Roblox names in brackets.

| Material | Use | Colour variation |
|---|---|---|
| Painted wood (`SmoothPlastic`) | Pieces, fighters' things, small props. The default | None: clean toy paint |
| Grained wood (`Wood`, `WoodPlanks` for small floors) | Rim, furniture, trim, the older houses. Never what a fight stands on | Neighbouring boards ±4 % brightness |
| Felt (`Fabric`) | Undersides of pieces, curtains, the study | |
| Brass (`Metal`, reflectance 0.12) | Trim, bells, clock faces, handles | |
| Paper (`SmoothPlastic`, 0.2 thick, edge slightly darker) | Signs, books, posters, notes | |
| Plaster (`Plaster` or `SmoothPlastic`) | The Cold Room only | Cold white |
| Marble (`Marble`) | The Rotunda floor, Magnus's domain | |
| Glass (`Glass`, 0.4 transparent) | Clock faces, studio windows. At most two layers in view | |
| Neon (`Neon`) | Effects, lamps, signs at Studio Row. Never larger than 12 studs in the world | |

No other materials, no texture pictures on walls, no `ForceField` outside effects. No slab larger than 40×40 without a joint, a frame or a
change of material.

## 4. Shapes: the pieces

One set for the entire game (`client/Model/Pieces.luau`, server copies through the same proportions), from a 1.2-stud pawn in a hand to the 40-stud ones in a
domain. Stacked discs, balls and blocks. Numbers are shares of the total height; w = diameter.

| Part (from below) | Pawn | Knight | Bishop | Rook | Queen | King |
|---|---|---|---|---|---|---|
| Felt sole | 0.02, w 0.50 | 0.02, w 0.46 | 0.02, w 0.42 | 0.02, w 0.48 | 0.02, w 0.38 | 0.02, w 0.36 |
| Foot, two steps | 0.12, w 0.52 → 0.44 | 0.11, w 0.48 → 0.42 | 0.10, w 0.44 → 0.36 | 0.12, w 0.50 → 0.44 | 0.09, w 0.40 → 0.33 | 0.09, w 0.38 → 0.32 |
| Body, three discs, narrower in the middle | to 0.55, w 0.32 → 0.22 | none | to 0.62, w 0.28 → 0.17 | to 0.68, w 0.36 → 0.32 | to 0.70, w 0.26 → 0.15 | to 0.70, w 0.25 → 0.16 |
| Collar (trim colour) | 0.05, w 0.36 | 0.04, w 0.40 | 0.05, w 0.32 | 0.05, w 0.44 | 0.05, w 0.30 | 0.05, w 0.29 |
| Head | Ball w 0.38 | Horse: 9 blocks and wedges, see below | Ball 0.26 stretched ×1.35, a slit at 35°, small ball on top | Drum w 0.46 with 6 blocks as battlements | Cup w 0.32 with 8 small balls, one ball on top | Cup w 0.28, cross of two blocks 0.16 high |
| Parts, normal / simple | 9 / 5 | 15 / 8 | 11 / 6 | 14 / 8 | 19 / 8 | 13 / 7 |

- **The horse** is seen from the side: neck block leaning 18° forward, chest wedge, head block pointing down 25°, muzzle block, jaw wedge, two ear wedges, mane of 3
  thin blocks in the trim colour, one round eye per side. Always a little too proud.
- White set: Ivory with Brass trim. Black set: Ebony with Walnut trim and a 15 % lighter upper edge, or it disappears in shadow.
- Bevel everything over 3 studs with a trim of 4 % of its size. Pieces taller than 20 studs get a worn edge: 3 to 5 chips in Maple.
- **Other shapes that return:** the chess clock (a long box, two faces, two buttons, always one pressed), the folding board, the scoresheet, the round table with one leg.
  The clock is the logo of the game: two faces, one brow raised by the position of the hands (10:08 and 1:52).

## 5. Effects

**Ink and paper.** An effect is a drawing made in the air for a moment: a hard bright core, one dark shape (the character's Ink), the character's
colour, then paper squares that fall down.

**Anatomy of a hit** (`Fx.impact`), times after contact:

| At | What | Weight Tiny / Light / Medium / Heavy |
|---|---|---|
| 0 | **Core:** a four-pointed ink star in Ivory with an Ebony edge, 2 frames, then gone | 2 / 3 / 4.5 / 7 studs |
| 0 | **Lines:** thin wedges along the direction of the hit, not a sphere of them; 5 frames | 3 / 5 / 8 / 14 |
| 0 | Hitstop, victim shake, camera | see FEEL |
| 2f | **Frame:** a square ring, flat across the direction, grows and thins in 8 frames | none / 4 / 7 / 14 studs |
| 3f | **Paper:** squares 0.15 to 0.5, spinning, falling, lying on the floor for 1 s | 3 / 6 / 12 / 24 |
| 3f | Near the floor: dust (low, wide, floor colour) and from Medium on a crack along the **squares** of the floor | none / dust / 6 / 12 studs |
| 6f | Badge if earned | |

- **Blocked:** no star; four square plates slide apart, Sky and Ivory, a wooden knock.
- **Trails** are flat ribbons with a sharp end, 0.12 to 0.2 s, in Main with an Ivory core. One per limb, never on both hands all the time.
- **Arcs** (`Moves/Swings`, `Fx.crescent`): every punch also leaves an arc as wide as it reaches, 0.13 to 0.22 s, along the way the fist or foot went. The ribbon on a hand is hidden behind one's own back; the arc is what the player sees. Its outer edge is turned up, because a flat one is only a line from behind. For everybody else it is thinner, so that it hides nobody. Each character has a style: marble and gold and slow, thin and mint and gone at once, a hammer's broad grey. The Pigeon (feathers), Quiet Prodigy (frames of light) and Queen Sisters (bars, long heel ribbons) have shapes of their own instead.
- **Afterimage:** a copy of the pose in Main, 45 % to 100 % transparent in 0.25 s, no costume detail.
- **Telegraphs on the floor:** squares light up. Lines around a square area in the caster's Main, filling from the middle outward exactly as long as the wind-up. Danger to
  *you* has an additional Flag edge. No red circles.
- **Arrows** like in an analysis board: flat, 1 stud over the floor, with a proper head. They say where something will go.
- **Awakening aura:** no flames. Each character's own thing (table below), below chest height or behind the back, so that poses stay visible.
- **A K.O.:** the defeated fighter turns into a wooden piece of their character's kind, tips over, `#` badge, and falls apart into squares within 1.2 s.

**Whose effect is it?**

| | Shapes | Movement | Colours | Aura | Never |
|---|---|---|---|---|---|
| Rookie Coach | Marker strokes, arrows, chat bubbles, notebook lines, big wooden rooks | Snappy, overshoots, like a signature | Brass, violet, violet-black | Chat bubbles in a circle, words of cheer | Blood and lightning |
| Knight Visitor | L-shapes, rings of light with a flat underside, hoof prints, small stars like stickers | Floats up first, then falls hard | Alien green, indigo, night blue | A shadow of a giant king on the floor | Realistic space |
| Bored King | Almost nothing: a hairline, falling dust, straight cracks, long marble lines | Late and complete. Nothing, and then everything at once | Ivory, dull gold, lacquer black | The world around him loses 25 % of its colour within 14 studs | Red, glow, sparks |
| Quick Draw | Thin horizontal lines, clock hands, digits, thin duplicated edges | Already over. Sharp in, no fade | Cyan mint, amber | Three lines from hands and feet, seconds ticking by | Clouds, smoke |
| Cold Warrior | A white edge, a door of light, cut-out shadows, flying paper sheets | One frame, then silence | Greys, leather, one white | Lamps go out near him, his shadow becomes longer | Any colour, any glow |
| Wild Card | Square confetti, bulbs, playing boards that open, spotlights, flashbulbs | Opens like a show: ta-da, held a moment too long | Marquee gold, raspberry, deep violet | A ring of bulbs behind him, running light | Dirt, subtlety |
| Night Magician | The lining of a cape: squares, light and dark, in a fan or a puff; boxes with a bow; his own pieces lying about; two eyes in the dark | A swing that is over late, and then somebody is somewhere else | Fir black, ivory, ember | The hem burns, square embers rise, the glow on the floor shrinks with the time that is left | Card suits, a rabbit, a top hat, a wand; smoke; blood on anything |
| Quiet Prodigy | Lines on the floor with a woven border, squares that stand up as boxes of light, a king of light who walks | Drawn from him outward, waits, then all at once and gone | Marigold on ink; ghost blue for what only he sees | Three small lanterns at his feet, thin lines leading away | Anything that sprays, swings or shouts; signs of any religion |
| Queen Sisters | Equaliser bars that jump (the little one), cards with a tower, a horse or a crown (the big one), a double ring (both) | Two of everything, a moment apart | Pink and teal on night plum | The other one, always a step away; awakened, bars round both | Suits, numbers, chips, coins; the logo or colours of any platform |
| The Pigeon | Quills in a fan, long and pointed; square crumbs; other pigeons; anything that was standing up, lying down | Bursts up as if somebody had clapped, and settles slowly, turning | Feather grey and pale, a shine of green and purple, one orange | Eight friends at its feet; a scrap of paper with the score | Dirt of any kind, sparks, anything that looks as if it knew what it was doing |
| Cow and Company | Patches and rings in black and white, turf, dust from hooves, milk that lies round and flat, a thin moon | Heavy and in no hurry: rises late, comes down once, and everything near it jumps | Sky blue and a little pink; black and white for the cow | Awakened: two more of the herd walk behind her with their bells, and daisies come up where they have been | Anything elegant, sparks, jokes about the cow's body; the flag or colours of any country as a sign |

**Limits** (`Config.Art.Limits`). At most 24 emitters and 400 loose squares in view on a computer, 10 and 120 on a phone. Effects aim for 1000 parts at once on a computer and 300 on a phone: the closer it gets, the smaller every new effect is drawn (`Fx/Quality`); first the paper goes, then dark edges, then small limbs of afterimages, never the afterimage itself. With more than 8 fighters within 60 studs (`CrowdFrom`) every new effect shrinks further. Twenty people who all use a skill in the same moment reach about 1800 for an instant [measured]; `tests/live/scenes.live.luau` fails above 2000. Small effects are dropped beyond 150 studs, all Tiny ones beyond 60. Pieces of the map (`Rubble`) and cracks, torn edges and craters (`Scars`) have limits of their own, by the same setting: 150 and 240 on High, 40 and 60 on Low; see [MAP.md](MAP.md), section 5.
Two full-screen flashes per second at most, never over 70 % strength; with "Bright flashes" off: 20 %. Everything pooled. No effect hides more than a third of a fighter for longer than 6 frames
outside a cutscene. Every effect must work without its texture: the shapes are parts; textures only improve them.

**Textures we may use** (inside every Roblox client, nothing to upload): `rbxasset://textures/particles/` + `SquareParticle.png` (paper squares, the main one),
`explosion01_implosion_main.dds` (soft light), `explosion01_shockwave_main.dds`, `explosion01_smoke_main.dds`, `smoke_main.dds`, `sparkles_main.dds`, `fire_sparks_main.dds`. Not
`forcefield_glow_main.dds`: it has drawn nothing for others.

## 6. Bodies and costumes

![Line-up](img/line_up.png)

- The body is Roblox's blocky R15 with the standard proportions: 5 studs high. The picture shows clothes and outlines, not exact proportions.
- A costume is built from parts by `client/Characters/<Id>/Costume.luau` and welded on: 25 to 45 parts for clothes and hair as an aim, never more than 120 drawn parts for the whole body with limbs, face and what is in the hands (`viewer lineup` counts them; 31-12: 98 to 120), no collision, massless, no shadow for anything under 0.4 studs.
  Beyond 80 studs only its 8 largest parts stay.
- **The silhouette test:** at 60 studs, all black, everyone must recognise every character. So the headset stands out over the shoulders, the antennae are really
  long, Magnus's hand really carries a king.
- **Faces** are three painted parts: brows, eyes, mouth, moved by the Animator (`Animator.face`: Calm, Fierce, Shout, Hurt, Shock, Smug, Grin, Shut). A brow whose inner end is lower is angry, higher is worried. They all share the
  expressions; `Face.build` gives each their own brows (width, height, tilt), lids and mouth width. The face is never a portrait: who it is, one sees by hair, glasses, beard and clothes.
- **Hair is the first thing one recognises:** curls are balls (Gotham's tuft, Niemann's mop), waves and strands are turned blocks (Magnus, Hikaru, Fischer, Witty). Give it height or width that shows in black.
- **The back** is what a player sees of their own fighter all evening, so it gets as much as the front: hair in locks that lie over each other like tiles (`Model/HairBack`), and one sign on the jacket that says who it is: a rook, a king in one gold line, a star, a newspaper under the belt.
- **Glasses** come from `Model/Glasses`: the eyes are painted on the lenses, so every expression stays readable. A face behind them takes `Glasses.EyeOut` and `Glasses.BrowUp`.
- **Hands** matter: closed for blows, open for commands, one finger for Magnus. `HeroHand` is the detailed hand for close-ups.
- **Movement style.** Strong poses, few in-betweens: anticipation 3 to 6f, one or two frames of smear, held contact, overshoot, settle. Strikes start where the last one ended. A pose must be
  readable as a black shape. The hips lead, the head stays on the opponent.
- Toy humour in small things: a wooden click when somebody lands, felt under the soles.

## 7. Type and interface

**Everything is on the table:** panels are scoresheets, buttons are wooden tiles, counters are chess clocks, choices are squares. No floating glass.

- **Fonts:** Denk One for names of moves, titles and results (from 18 px, never whole sentences). Titillium Web Bold for everything one reads (from 14 px, 16 on phones). Roboto Mono Bold for everything that counts. Builder Sans ExtraBold, Roblox's own, for everything written on the map, as large as the sign allows.
  `Config.Art.Fonts`. Text over the world: Ivory with an Ebony edge of 2 px.
- **Panel:** Ivory, 3 px Ebony line, corners square, hard shadow 4 px down right in Ebony at 25 %, thin ruled lines like a scoresheet. Title top left in Denk One, close tile top right.
- **Tile (button):** Maple with a lighter upper edge. Pointed at: rises 2 px. Pressed: sinks 3 px, shadow gone, click. Chosen: Brass and a second line around it. Not possible: flat, no shadow, reason in one line below.
- **Main action** of a screen: one, Brass, right or bottom right. "Back" is always bottom left and Backspace / gamepad B; on a phone held sideways, where the height is precious, it is a tile in the title line.
- **Movement:** panels slide in 0.18 s from the edge they belong to and overshoot a little (`Spr`, damping 0.8, frequency 5). Numbers count up. Nothing loops except the running clock. With reduced motion everything only fades, 0.1 s.
- **Sizes:** designed for 1280×720 and 844×390, one `UIScale` from the shorter side, 0.7 to 1.5. Touch targets at least 48 px, 8 px apart. Everything inside the safe area.
- **Signs** are drawings of twelve by twelve squares, written as text (`Screens/Signs`): pieces, buttons, statuses, and one for every move of every character. They are painted from as few frames as possible and shown at 24, 36 or 48 px so that every square stays sharp. No image needed anywhere.
- **Words:** short, dry, from chess. The full list of terms is in GAME.md, section 12. Buttons are verbs: Fight, Again, Shake hands, Back.

**The HUD**

![HUD on a computer](img/hud_desktop.png)

| # | | Behaviour |
|---|---|---|
| 1 | Health | Mint; the part just lost stays pale for 0.5 s, then drains. Under 30 %: Flag, a slow tick, the edge of the screen darkens a little |
| 2 | Skills | Sign, key, name. Cooldown: a dark blind that rises, seconds in the middle; when ready one quick shine and a quiet click. Labels like CAN'T BLOCK appear as a strip above when you point at it, and in a training bay for five seconds over the skill used last |
| 3 | Special | Same, smaller. Character-specific state is drawn in the tile: number of knights, stack height, Bishop or Rook |
| 4 | Eval bar | Vertical like in every chess app, `+0.0` to `M1`. Full: Brass, breathes slowly, key G on it. Awakened: it becomes the time left and then "G: domain". The number stands on an ivory foot plate |
| 5 | Chess clock | Ten seconds in escapes. Runs visibly while you're down, "Q dash up" appears when it's enough |
| 6 | Today's tasks | Folds away after 6 s and when a fight starts; comes back with progress |
| 7 | Pawns | Only shown when it changes and in menus |
| 8 | Players, menu, emotes | Small, always there |
| 9 | K.O. list | Four lines (two on phones), 6 s each: who, with what, whom. Bottom left with a keyboard or gamepad, top left on touch, where the thumb is below |
| 10 | Announcements | One at a time, 1.6 s, never while you are being hit |
| 11 | Name plate, badge, damage | Health of others only in fights within 60 studs. Damage numbers on your hits only, added up per combo |
| 2b | Coach | Over the health bar, in the first fights with a character: the first combo as squares. Landed: Mint. Next: a brass frame. Press now: the picture of the button and the button itself are Flag red and breathe (`Kit/BigKey`, `Shared/Beacon`); the button also gets a frame and an arrow. This red means "press this" and is used for nothing else down there. It grows and shrinks, it doesn't flash. Nothing lies on it: statuses stand to its right, a refusal and what somebody says above it |
| 12 | Reticle | Small open square, only with the lock on or on gamepad; closes when a punch would reach |

The top left corner belongs to Roblox (menu button, chat): nothing of ours goes there.

**Who may be where.** One place for each kind of thing, so that nothing ever lies on something else:
- *Top middle* (`Shared/TopPlace`): one strip at a time: the duel's score, the frame bar, a combo being tried, on phones a duel request. On an upright phone it lies under the three buttons. Toasts and today's tasks give way to it.
- *Right edge*: today's tasks, toasts. *Left edge*: a duel request (computer), K.O. list.
- *A menu* takes the right 60 % (two thirds on a phone held sideways, all of an upright one) and the HUD moves to what is left, smaller. On phones the HUD goes, and the column that is left at the side carries toasts and subtitles.
- *A card in the middle* (K.O., result of a duel, trouble) has the picture to itself: HUD, touch buttons and tiles go, the mouse is free.
- Cards that come by themselves during a fight never take the mouse: they have keys (Y and N, left and right on the D-pad) printed on their tiles.

**The shelf** (`Shared/Booth`). Character select and shop show the figures themselves: all of them on a shelf of squares under a lamp, the chosen one a step in front. It stands 2,600 studs over the table, exists only while it is looked at, and takes the light and the camera.

Status signs sit directly over the health bar, at most four, with a ring of remaining time. Victims of a trade see the tile lie in a box.
During cutscenes everything goes except subtitles and, for the person who may skip, "hold to skip".

![HUD on a phone](img/hud_phone.png)

Red lines: safe area. M1 is Brass and biggest. The HUD's own information sits in the middle at the bottom because thumbs cover the corners.

## 8. Light and picture

- **Golden hour, always.** Sun from the west, through the window of the study: `ClockTime 16.3` (24° high; lower, and the walls of the houses put every street in the shade), latitude 35, brightness 2.6, warm `ColorShift_Top`, ambient lifted towards Ink so shadows are blue, never black. `LightingStyle`
  is Realistic, set in `default.project.json`; on weak devices Roblox falls back by itself, and it must look good then, too.
- **Atmosphere:** density 0.24, colour warm Ivory, haze 1, so the giant study behind the table is only a silhouette in warm dust.
- **Post effects:** Bloom 0.25 / threshold 1.6; colour correction contrast +0.1, saturation +0.1; no depth of field while playing; sun rays 0.05.
- **Lights:** at most 24 in the entire place, two with shadows (reading lamp over the books, Cold Room).
- A district may only change local lamps, never the global light. Global tint belongs to `Fx.tint` and the scenes and always goes back.
- In every picture of a fight the fighter is the brightest **or** the darkest thing, never in the middle of it.

## 9. Sound

**A wooden set in a quiet room, and a brass band when it gets serious.** Names in `client/Sound/Library.luau`.

- **Signature: the clock click.** Every state change that matters (skill ready, round start, K.O., title in a cutscene) has it. Never louder than the hit.
- **Hits:** three layers: crack, body, wood. Lower and later the heavier. Parry is the one bright metallic sound in the game.
- **Silence is a sound.** Before every signature move 4 to 10 frames of nothing (`Sounds.hush`), in domains up to 0.7 s.
- **Music:** a slow double bass and brushes in the town, quiet enough to hear steps. From the third fighter within 70 studs a hi-hat comes in, from the sixth a drum (`Sound/MusicSystem`). Duels: ticking clock, walking bass, last 15 s in double time. Character select: the same tune on a toy piano.
- **Who starts what:** the town, awakenings and the clash start themselves. `client/Modes` starts `Duel`, `DuelEnd` and `Fanfare`, the character select starts `Select`, with `Sounds.music(reason, name, priority)` and later `Sounds.music(reason)`.
- **Awakening music** is played at the fighter, 90 studs, one at a time (the nearest wins). A style per character: Coach marching drums and stream synth; Visitor theremin and tuba; Bored King one cello note and a ticking; Quick Draw
  breakbeat from clock ticks; Cold Warrior a radio through a wall, then nothing; Wild Card game-show brass.
- **We have no licensed music files yet.** Use only pieces found in Roblox's own free music library with a page we have seen, noted in THIRD_PARTY.md; until then the pieces are made of single sounds in code (a sequencer
  in `Sounds`, wood blocks, bells, bass hits). It must not sound empty without them.
- **Voices:** none recorded. Lines are subtitles with a character-specific scribble sound (short pitched knocks, two per word).
- Volumes: hits 0.7, own swing 0.45, others' swing 0.25, interface 0.4, music 0.35. Never more than 24 sounds at once; the least important one goes: noise around, then the usual, warnings about somebody's blow, what one does and what is done to one, and last a K.O. (`Sound/Speakers`, ranks in `Sound/Library`).
- **The sounds in the Library were chosen by title and nobody has heard them.** Whoever can listen must go through them once.

## 10. Places for better files later

A hand-made mesh, animation or sound must replace ours without a change of code elsewhere: `Pieces.piece` looks for `ReplicatedStorage/Assets/Meshes/<Kind>` first; `Animator` for `Assets/Animations/<Character>/<Pose>`;
`Sounds` for a value in `Library`. If it's missing or doesn't load, ours are used. Nobody may leave a hole that waits for a file.

## 11. The check before anything is called finished

1. A picture at 60 studs in the smallest quality: do you know who it is and what they are doing?
2. The same in greyscale: does the fighter stand out from the ground?
3. Cover the characters: is it still recognisable as this game?
4. Is there one thing in it that makes you smile, and only one?
