# The map: The Table

Numbers: `Config/Place.luau`. Built by `server/World` when the server starts; `client/World` does everything that only has to be seen.
Look: [ART.md](ART.md). x is east, z is south, y = 0 is the floor.

> Somebody left a chess set on a table in an old study, with books, a lamp, a clock and a half-full mug. During the night the pieces built themselves
> a town on it. Fighters are as big as a pawn. Beyond the rim there is no sky, there is a room.

![The ground plan](img/map_ground_plan.png)

## 1. What it has to do

The map is a place to fight in that happens to be a town, in this order.

1. **A fight can start anywhere, run in any direction and use what stands around it.** Nobody is stopped by a thing at their feet, by a narrow street or by a corner, and nobody loses the opponent from sight.
2. **Find a fight in 8 seconds** from any spawn: the Board is in the middle, every spawn looks at it along open ground.
3. **Never lose your way:** from every open place you see the Tower and the names on the big walls; the rim carries the letters and numbers of a board.
4. **Give people something to hit each other into:** a big plain wall within one launch (40 studs) of every open place, and it breaks.
5. Runs on a phone: ≤ 6000 parts, ≤ 2500 in view, 24 lights.

**The plan: three squares, one around the other** (`Place.Avenue`, `Place.Street`).

| From the middle | What | Rule |
|---|---|---|
| 0 to 72 | The Board | Nothing stands on it, and nothing in its floor is higher than the rest |
| 72 to 112 | The Avenue, 40 wide, all the way round | Flat and empty. The houses' big walls look onto it |
| 112 to 168 | The houses, on the west, north and east side; open ground in the south and at the corners | At least 32 free between any two of them |
| 168 to 204 | The Back Street, 36 wide, all the way round, then the rim, 12 high | Flat and empty; the Express drives through the eastern one |

**Rules for everything that stands on the table.**
- **Few and large.** A thing on the ground is a wall (16 long, 8 high and more), or it is so flat that one walks over it. In between there are only the pawns to throw, and they stand at the corners of the houses.
- **What is only charming stands on the rim, on a roof or on a wall**, where one sees it and nobody runs into it.
- **Heights are steps of 8** (one jump and a pull): 8, 16, 24, 32. Every roof is flat, at least 16 wide in both directions, has no rail, and can be reached in steps of 8 from the street without looking for the way.
- **Indoors** there is room for a whole string in every direction (at least 40 × 40, 14 high) and an open side or doors of 14, or one doesn't get in at all.

**Sizes:** a fighter is 5 high and 4 wide. A launch carries 40, a string with its knockback 26, a front dash 24: that is where 40, 36 and 32 come from. Vault up to 4.5, climb up to 8.5. A jump from a sprint carries 12 studs on the level, with the second jump 23, and 9.1 up. The Walker of the live tests does the same, so nothing it finds may be a trap.

**What was wrong before** (measured on draft 8 with `viewer plan`, the same numbers for today's map in section 9): 308 small things stood on 6 % of the floor, so that half of all places had less than 9 studs of free ground around them, and more than one front dash in four and one string in three ended at a sugar cube, a bench or a hedge instead of at a wall. The streets around the Board were 14 to 18 wide, less than half a launch.

## 2. The districts

Order: middle, then clockwise from the north. Every one has: one landmark, one big thing that breaks, one joke, one reason to come back.

### The Board · middle, 144 × 144 · *where it happens*
- 8 × 8 squares of 16 studs, Ivory and Walnut, and an 8-stud frame in Maple with letters and numbers (a–h, 1–8). Frame and squares lie level with the Avenue: no step, no edge.
- **It is empty.** The lone king, a dummy with a crown that every newcomer hits first, stands at home on e8, at the northern edge (`Place.BoardDummy`). Domains open and close here.
- **Four lamps** hang over it at (±36, ±36), 35 up, on long cords from a ceiling nobody sees, as over the tables of a chess club. Nothing bumps into them; they are there so that the Crown Taker can swing here too (`Config.Place.Board.Lamps`).
- **Four corner rooks**, 12 high, look in at it from the corners of the houses (`Place.CornerRooks`); the one in the west is crooked. Breakable by awakened skills only.
- *Lights:* when somebody wears the Paper Crown, the square under them glows Brass; people see from far where to go.

### The Avenue and the Back Street
- The Avenue is four wooden rulers laid around the Board, with marks every 2 studs and numbers every 10: one sees how far a launch went. The Back Street is dark planks. Between the houses lies green felt.
- Two pairs of dominoes, 24 high, stand like two walls between Avenue and Park. One goes through them, and they grow back.

### Flagfall Tower · north, 26 × 26, 56 high · *the landmark*
- A chess clock as big as a church, upright, two pairs of dials of 12.6 studs (south and north). They show the **real** time in the server's time zone on the left, and the time to the next Rook Express on the right. A red flag of 5 studs falls when the Express comes.
- Through its foot runs an arch of 14 × 14. Inside hangs the pendulum: swings across the arch every 4 s, 8 damage and a push of 14 studs. It never swings back within the same second, and it pushes out of the arch, never from wall to wall. Around the Tower there are more than 40 studs on every side: nobody has to go through.
- **The climb:** seven piles of two books each around the outside, every ledge 8 above the last: west 8 and 16, north 24, east 32 and 40 (the terrace), behind the clock 48 and 56, then the roof (36 × 16, rail 1 high). A ledge must have free air above its front edge, or nobody can pull themselves up on it:
  `tests/live/map_ways` walks the whole way. Brass gears turn beside it for the eye only.
- Up there: a telescope (interact: slow look across the map), a bell (interact: rings, everybody hears it; once per 60 s), a perfect place for photos. Falling deals no damage in this game.

### The Playing Hall · north-west, 80 × 60, roof 24 · *the big fight indoors*
- A tournament hall out of a cigar box, open to the south between four columns, two side doors 16 wide. Inside one hall of 76 × 54, 22 high, with nothing in the middle: four tables with boards and clocks stand along the side walls. A stage one step high at the north end with the demonstration board.
- **SILENCE** in big letters over the door. If anybody hits anybody inside, a small paper arbiter (a sign on a spring) shoots up from the floor and holds up "SHH", or one of the other sentences an arbiter has to say all day (`Words.Arbiter`). That's the joke; it does nothing.
- The roof is the largest one in town, three panes of glass in it one can crash through. Up by three tins on the east side, 8, 16, 24.
- *Come back:* the leaderboards of all time hang here (K.O.s, streak, duel rating).

### Studio Row · north-east, 74 × 44, roofs 16, 24 and 32 · *up and down*
- Three boxes in one row without alleys, each a storey higher than the last. Below, all three are one room of 72 × 42, 14 high, open to the Avenue over its whole length. What they are stands along the back wall: **a café** with its counter, **a studio** with a ring light and an "ON AIR" sign that lights up when someone inside is fighting, **a streaming corner** with three screens showing the K.O. feed.
- The roofs are a staircase of three steps: up over the matchbox of the subway (8), then 16, 24, 32.
- *Breaks:* walls, boxes, the café's roof, awning. *Joke:* a sign "Today's guest: you". *Neon* is allowed here, small.
- A marker board for the Coach hangs in the café, a landing mark with a small VISITORS PARK HERE sign lies on the highest roof for the Visitor.

### The Trophy Rotunda · east, 56 × 56, 16 high · *the round one*
- A round hall under a ring one can fight on: 12 wide, at 16, open in the middle. Marble floor with a star and nothing on it, 44 across. Five ways in.
- Around it 7 niches with the busts (chess pieces with one typical thing each) of the first seven characters; outside, the back of each niche shows the same bust half sunk in the marble, with the name on brass. Standing in front of one shows a card with your numbers and titles for them. That is also a place to change character without the menu. Everybody from the eighth character on stands on a low pillar between the niches and is drawn by each client (`client/World/Props/Busts`: seven places, eleven to thirty parts each, no card).
- Outside in the north the winners' podium leads up to the ring. *Joke:* the cup, 14 high, slightly dented, stands on the second step: "2nd place".

### Opening Theory · west, 56 × 96, up to 24 · *terraces*
- Three terraces of giant books, 8, 16 and 24 high, each 56 × 32, joined by ramps of open pages, 16 wide. Each step is also one jump and a pull. Their backs are the big wall on the western side of the Avenue.
- They carry invented titles: *1.e4 and Apologise*, *My System, Your Problem*, *How to Lose in 200 Moves*, *Endgames for People Who Resign*. No real book, no real author.
- A reading lamp of 30 studs hangs over the top terrace and gives the warmest light on the map.
- *Come back:* a ribbon, 8 wide, leads from the top terrace over the street onto the roof of the Playing Hall.

### The Cold Room · south-west, 56 × 44, 16 high · *the quiet one*
- A fridge: icicles and snow over the lettering, a thermometer that has given up beside each door, the cooling pipes on the northern side, one word on the wall ("QUIET."). Inside, a bare white hall with nothing in the middle: one table and two chairs at the northern wall, one of them a swivel chair that turns away from you when you come in. Four lamps in the ceiling; one flickers.
- Sound: outside goes quiet, a fan, your own steps. Light: cold; the only place where a shadow is hard. No windows; two doors opposite each other, 14 wide.
- *Breaks:* walls, and the lamps (each one makes it darker, they return with the rest). *Joke:* a paper on the door with 14 demands about lighting, chairs, distance and crisps. Invented, about a tournament hall, never about people.

### Stone Table Park · south, 128 × 92 · *the soft one*
- One lawn of felt, as large as the Board and open to it: the second place for a fight of many.
- At its southern edge a low hill of coasters (5 high, one walks up from any side) with a bandstand 40 wide. Festoon lights around it. From up there one gets onto the rim. Two bottle-brush trees, 26 high, stand beside it; they break.
- The big stone table is in the south-west, at the rim, with its position and the sign "White to move and worry". Two pigeons made from folded paper sit on it. They fly away when you come and return.
- **Pieces on the boards** of tables and of the hall are drawn by each client (`World/BoardPieces`), and only within 45 studs. When a table is slammed nearby (`Events.TableShook`, numbers in `Place.Shaken`) they jump, fall, one king rolls on, and after five seconds somebody puts them up again one by one. A table that breaks drops them. A board asks for pieces with `Carpentry.inPlay`.

### The Practice Bays · south-east, 92 × 70, flat · *learning*
- Four fields of 44 × 34, painted on the ground, without walls: ruled every 5 studs, with distances, so ranges can be seen.
- **Stand**, **Block**, **Hit back**, **Sparring**: big words on the ground. A board at the outer edge of every field (hold E): what the dummy does, how strong the partner is, "endless awakening", "no cooldowns", "show hit boxes and frames".
- Inside the Bays players can hurt each other only if both have hit each other's dummy board "Practise together". Practice K.O.s count for nothing.
- The move list of your character stands against the rim in large print (the same page as in the menu), and beside it the *joke*: the cookie tin that the block dummy has its lid from.

## 3. The Rook Express

A tram shaped like a rook on its side, 12 wide, 14 high, 30 long, on a dead straight line at x = 186, in the eastern Back Street, from the north rim to the south rim, through two tunnels in the rim. Its rails lie level with the floor.

- Every 45 s. 3 s before: two strokes of its bell at the point of the line nearest to you, rails light up in Flag from the side it comes from. Then 408 studs at 90 studs/s: 4.5 s.
- It hits once per person and ride: 25 damage, launched 40 studs sideways and 14 up. A K.O. belongs to whoever hit the victim within the last 5 s. Block doesn't help, i-frames do, a jump on its roof (14) with a leap does too.
- **You can ride it:** the roof is flat. Standing on it carries you; at the end the tunnel sweeps you off without damage.
- Two stops, painted on the ground at (174, 100) and (174, -100). Across the rails hang a timetable ("sometimes") and a sign of the remaining seconds, large, on the rim.
- Moved on the server by time alone (position = function of server time), drawn by each client from the same function. No physics.

## 4. Edges and backdrop

- **Rim** 12 high, 8 wide, plain wood: the wall at the end of every street. North and south carry the letters a to h, west and east the numbers 1 to 8, as tall as a fighter, so that one always knows where one is. On top stands what was taken off the ground: captured pieces in two rows as beside any board, pencils, spools, a few books. Behind it the invisible wall, 160 high. Nobody falls off by walking; launched fighters bounce off the wall (that counts as a wall hit).
- Whoever still gets off the map (3 studs behind the rim, or below y = -10 and in none of the rooms under the table) is knocked out and comes back like after any K.O.; dummies and partners are put back. Outside the rim that takes half a second (`Place.Rescue.GoneSeconds`): whoever comes home from a domain is in town before their own client knows it. Under the table there are rooms (section 10, the drawer): whoever slips through a wall of one comes back into it after half a second, without a K.O. Whoever stands on top of a staircase's ceiling is in none of the rooms (`WaysDown.stepsAt`).
- **The study around it**, only on clients, about 600 parts (most of them books on shelves), no collision, no shadows: a table edge and a carpet far below, a bookshelf wall 700 studs away, a window in the west with the low sun (this is the "sky": dusty light), a table lamp of 180 studs in the north-east,
  a mug in the south-east with steam, two notebooks and a pencil as hills in the south, four pieces of the real size in the north, and the cat, asleep on the notebooks. Once in ten minutes it walks past above and only its tail hangs into the picture. When somebody hits a table with all his heart (The Slam) it goes straight up and then stares at the town until it is bored (`World/Cat`).
- Between the districts there is nothing: empty ground is what a fight needs.

## 5. Things that break and things to throw

The town gives way where it is hit, and grows back. No statics, no loose physics: the server only knows which panels are missing.

**Three kinds**

| Kind | What | How it breaks |
|---|---|---|
| Things (tag `Breakable`) | Crates, lamps, statues, stands, tables | As a whole. `Strength` 1 (skills, launched bodies) or 2 (awakened skills, domains). `Flimsy` ones also give way to a punch, and to a dash or a run at 45 studs/s without slowing down (the own screen doesn't wait for the server) |
| Walls (made on `bench:brittle`) | Walls, columns, roofs, rails, fences, gallery floors: 240 parts of the Hall, Studio Row, Cold Room, Rotunda, Bandstand, Bays, tower terrace, tram stops, and the tiles and bridge rails of the subway | In panels, about 3.5 studs wide, where they are hit |
| Floor | Any level ground | Never opens. A crater: a few tilted tiles around a dark patch for 16 s, at most 14 of them |

**What it takes.** A blow counts 1 (a skill, a slow body), 2 (a skill with 14 damage or 18 studs of launch; anything while awakened; a body at 42 studs/s or thrown 18 studs), 3 (a domain) or 4 (a falling roof). A wall holds 2. A panel that is hit too weakly is cracked for 18 s and then takes one less: two ordinary skills on the same place go through. The bite has a radius of 3.5, 4.8 or 7 studs. A wall behind another is safe, unless the first one already has a hole there.

**A thrown body** takes a doorway along (4.6 wide, from the feet to over the head), through at most three walls, loses 4 health once and flies on as far as the throw goes. If the wall holds: a crack, 3 damage, 12f longer down. Once per launch.
The server works out the whole flight when it begins (`Body/WallHits`, `GivesWay`), and tells the thrown player's own machine which panels will open. Their body, which arrives half a ping before the news, therefore never bumps into a wall that is already a hole for everybody else.

**Sections** (`Config.Place.Sections`): a front or a roof that has lost what carries it creaks for 0.8 s and comes down once, as a whole. The Hall's front needs 3 of 6 columns, the Bandstand's roof 4 of 8 beams, the café's roof 2 of 3 walls. It returns after its supports.

**Growing back.** 24 s after the last blow, or 9 s if nobody is within 70 studs, one panel every 0.3 s, from below, each seen coming for 0.9 s. A panel waits as long as somebody is in its place or will be there in 0.35 s. If one appears at a body all the same (its owner is always a little ahead), that body can walk out of it. Things return after 25 s with a pencil outline 1.5 s before.

**What never breaks:** ground, rim, Board, tower and its clock, spawns, benches and stairs, duel boards; and every panel that carries a leaderboard, a screen, a dial or something one can use (tags in `World/WallBook`, `FIRM`).

**No lag.** Whole, a wall is one part like any other: the town has as many parts as before. A hole replaces it by a few blocks; all open holes together may add 300 parts, after that the oldest one closes or the blow only cracks. The truth is in attributes of the model tagged `Holes`, so whoever joins or streams in later sees the same. All that breaks in one step is one `Break` message on the World channel. Everything that flies is made on the client: pooled, steered by our own few lines instead of the physics engine, no collision, at most 150 pieces on High, 90 on Medium, 40 on Low, the oldest goes first; cracks and torn edges at most 240, 130, 60 (`Config.Art.Limits`).

**Look and sound** go by material (attribute `Look`): wood splinters along the grain and creaks, paper tears and flutters, stone falls in few heavy lumps with a little dust, glass goes in slivers, metal bends in strips and rings.

**For builders:** `bench:brittle({ Look = "Wood", Strength = 2?, Section = "HallFront"?, Role = "Support" | "Load" })` gives a bench; every solid part made on it breaks. `Backed = true` says that something firm stands right behind: the face breaks, but no throw goes through. What is only decoration needs nothing: signs, frames and lamps that touch a wall go and come with it. **For other lanes:** `Place.breakAt(at, radius, power, by)`, `Place.breakIn(at, shape, power, by)` and `Place.powerOf(by, hit)`; moves with a shape and shots break things by themselves.

**Throwing:** 17 pawn bollards on the map, three of them on the platforms of the subway. Within 6 studs a card offers "Pick up" (E, L3 on a gamepad, a tap on the card on a phone) when no enemy is within 5 studs. Carry: over the head at half speed; being hit makes you drop it. Any punch throws it, or the same button again. Throw: 10 damage, 85 studs/s, 70 range, can be blocked and thrown back by No Comment. It stands there again after 25 s.

## 6. Secrets

Each gives 200 Pawns once, a card and a line in the album; all nine: the badge and the title "Looked Under the Table".

| Id | Where | How |
|---|---|---|
| UnderTheTable | Under the largest stone table in the park a hatch leads into the drawer below: a tiny room with lost pieces and one sock | "Lift" at the hatch; the ladder leads out again |
| TowerWeights | Behind the pendulum, up inside the tower to the weights | Every Express sets one of the two weights going: stand on it when the tram passes. Down again through the opening |
| WrongRook | The crooked rook at the southern end of Opening Theory | Straighten it: hit it four times from the south, then it stands straight for a minute and all others are crooked |
| ColdLight | The Cold Room with all four lamps broken: something is written on the wall that can only be read in the dark: "Good. Now we can play." | |
| LastPage | The highest book in Opening Theory: the last page can be opened. It's empty, except for a small drawing of pieces holding hands, one for each character, drawn while you watch | Hold E for 3 s, during which someone will usually hit you |
| Promotion | The Board | Walk one file from the first rank to the last without leaving it, at the pace of a pawn (5 to 40 s: a sprint is too fast, stop now and then) |
| MateInOne | A table in the north-west corner, behind the Playing Hall | "White to move": play the rook to the last rank, and the black king tips over |
| Stalemate | A table at the southern rim, beside the large stone table | Black has no move and isn't in check: shake hands |
| Resigned | A king lying on his side in the south-west corner, behind the Cold Room | Stand him up. Nobody should resign that early |

## 7. Duel boards and domain slots

- **Duel boards** (4, far east at y = 60): a floor of 96 × 96 squares in the colours of the two characters, frame, invisible walls 60 high which show cracks of light when hit; round it stands of dark wood with paper spectators (6 repeated silhouettes that cheer at K.O.s), one big clock over it with the round time. Two starting marks 36 apart. No breakables, no Express, no vaulting.
  Same light as the town. ≤ 350 parts, built when a duel starts, reused.
- **Domain slots** (4, y = 1200) are not part of the town: `Fight/Domains` makes them. The server has only floor (radius 60) and walls. Everything visible is built by `World.luau` of the character on the clients of those inside.

## 8. Building it

| File | What |
|---|---|
| `server/World/PlaceSystem.luau` | Calls the builders, all at once before anybody is there; keeps the model `workspace.Place`. `Config.Place.Empty` leaves only table and Board, for tests of the fight |
| `shared/MapKit/*.luau` | How things are made: `Paint` (colours by name and shade: "Maple-"), `Bench` (blocks, discs, rods at a place; what breaks), `Carpentry`, `Signs`, `Stationery`. Shared, because the client builds backdrop, tram and gears with it |
| `server/World/Standing.luau` | Chess pieces that stand on the map, from the outlines of `client/Model/Pieces` |
| `server/World/Districts/<Key>.luau` | One file per district, returns `function(folder, at: CFrame)`. Named like the keys in `Config.Place.Districts`; `Ground`, `Rim`, `Tracks`, `Fill`, `Drawer`, `Riddles` belong to none |
| `shared/Core/Clockwork.luau` | Where Express, pendulum and weights are at a given server time. Server and client ask the same function |
| `shared/Core/Regions.luau` | Which district a point is in |
| `shared/Core/Panels.luau` | How a block is cut into panels, which hang on, what is left of it. Pure; the same for everybody, from the number of the wall |
| `server/World/WallBook.luau`, `WallDress.luau`, `Walls.luau`, `Bites.luau`, `Blows.luau`, `Collapse.luau`, `Craters.luau`, `People.luau`, `Nearby.luau` | Section 5: which walls there are; how they stand in the world; what breaks them and how they grow; which panels a blow or a body reaches; what a move does to the map; roofs; craters; who stands where something grows; finding what is near |
| `client/World/WallBook.luau`, `Walls.luau`, `LetThrough.luau` | What this client knows about the walls; what it opens ahead of the server; what grows around our own body lets it out |
| `client/World/Shards.luau`, `Chunks.luau`, `Rubble.luau`, `Scars.luau`, `Tears.luau`, `CraterSystem.luau`, `BreakSounds.luau` | What a blow looks and sounds like: which pieces by material, how they fly and lie; cracks and torn edges, panels on their way back; craters |
| `server/World/Breaks.luau`, `Throwables.luau`, `FreeSpot.luau`, `DuelBoards.luau`, `Prompts.luau` | What there is and what may be done with it; `Place.luau` is the door for everybody else |
| `server/World/*System.luau` | One thing each: Break, Throw, Express, Pendulum, Secret, Rescue |
| `client/World/*System.luau` | Backdrop (the study), Clockwork (hands, gears, pendulum), Props (`Props/*`: pigeons, arbiter, chair, festoon, crown square), Break (flying pieces), Express (tram), Boards (lists, screens), Prompt (cards), Crowd (spectators), Cue (what one hears and sees when something answers), Ambience (sound beds, dust, `Events.RegionEntered`) |
| `client/World/FarDetailSystem.luau`, `Hidden.luau` | From far away small parts aren't drawn: a cube up to 112 studs for each stud of its side, on phones up to 45 (`Config.Place.FarDetail`). `Hidden` keeps the reasons why a part isn't seen, so that "far" and "broken" don't undo each other |
| `server/World/Districts/Subway/*`, `shared/Core/{WaysDown,Underground}.luau`, `server/World/{SubwaySystem,RunOver}.luau`, `client/World/{SubwaySystem,SubwayCar,Lamplight,Gloom}.luau` | The subway: section 10 |
| `client/World/MapSounds.luau` | Every sound of the map by id, and how loud it is in which district |

**Cards that open a page:** `Hands.on("Bust", fn)` and `Hands.on("Bay", fn)` (`client/World/Hands`) say what the card at a bust and at a board of the Bays does; the screens Characters and Training answer them. `Overlook.at(seconds)` is a camera flight over the town for a title screen. The label `Time` on a part tagged `DuelClock` (attribute `Board`) belongs to whoever runs the round.

- Server parts: anchored, `CanTouch` off, `CanQuery` only where bodies or shots should be stopped, `CastShadow` off below 2 studs. What moves is made by the client and doesn't count for the server.
- Floors overlap by nothing and differ in height by at least 0.05: no flickering surfaces. One collision group `Place`; decoration doesn't collide.
- Everything is deterministic: fixed seed 64. Same place on each server.
- Streaming on: 192 studs at least, 640 desired. Tower, Express and Board are `Persistent`.
- `Place.spawnPoint`, `freeSpot`, `breakAt`, `districtAt`, `duelStarts`, `openDuelBoard`, `closeDuelBoard` are what the fight and the modes call.

**Parts, measured on the built map** (budget 6000): Board 168, Tower 333, Hall 445, Studio Row 288, Rotunda 517, Opening Theory 215, Cold Room 223, Park 337, Bays 102, Ground 496, Rim 114, Tracks 210, Fill 854, Drawer 129, Subway 1390, riddles 121: 5942. A duel board 311. That leaves 58 for everybody: whoever builds more takes something away first, larger pieces before fewer things. On each client up to 983 more (limit 1000), without the subway train, which adds 76 while it runs: the study 504, props 233 (111 of them the busts from the eighth character on, section 4), pieces on the boards near the camera 107, clockwork 84, tram 48. The lowest row of books on the north wall, which the table hides, is one dark block: that paid for the busts. 16 lamps, two of them with shadows (reading lamp, Cold Room); under the table seven more that go along with the eye, and one on the train: 24, the most there may be. A phone may have 2500 in its picture at once; `map_view` looks from every spawn and platform and names the worst.

## 9. How it is checked

1. `tests/specs/place.spec.luau`: the plan (streets, rails, spawns) and the clockwork.
2. `lune run tests/live/run map_build`: budget, lamps, palette, nothing loose. `map_ways`: a walker looks for every floor a body fits on: all spawns clear, every promised height reachable, a way back to the Board from everywhere. `map_stairs`: a player's own body walks all six stairs down and up. `map_dash`: front dashes from 70 random places, wherever a walker has a free lane, go their full way. `map_view`: parts in the picture of a phone. `map_life`: things that break, throwing, Express, pendulum, secrets, duel boards, falling off. `map_subway`: the train from every spot of the track, its roof, rescue, what breaks (section 10). `map_crowd`: twenty people fighting in the hall while it comes through. `map_break`: section 5, at 200 ms as well. `lune run tests/stress/breaking`: twenty fighters for two minutes, in numbers.
3. Pictures: `viewer map <camera>`, cameras in `tools/viewer/scenes/cameras.luau`; `viewer run tests/screens/breaking.luau --out <folder>` for everything that breaks.
4. By a person: does the climb feel good, is the Express fair, frame rate on an old phone.

## 10. The Bishop Line

One hall under the whole table, from rim to rim, with a track through the middle and one train that comes through every once in a while. Not a row of stations: one platform, one look, no station names. Daniel, 30-12: "Do the entire map edge to edge. Make it much taller, much wider. But don't make a bigger train. It should be just like one massive platform." Numbers: `Place.Subway`; how the stairs run: `Core/WaysDown`.

| | Studs |
|---|---|
| The hall | 400 long (x), 172 wide (z), floor at y = -60, 51.5 high over the track, 46 over the outer half of the platforms |
| Platforms | One on each side of the track, 77 deep, without a step from end to end |
| Columns | A row of nine on each side, 40 apart, 44 from the middle of the track: 34 of free floor before them, 38 behind them |
| Track | 16.8 wide, 4 deep: one hops out of it anywhere |
| Bridges | Four, 12 wide, deck at 15: at x = -60 and 60 from platform to platform, at x = -139 and 168 from the landing of a staircase |

**Why like this.** People fight in a place like this for three reasons: a floor that never ends, something overhead, and a danger that comes by the clock. So nothing stands between the track and the columns; the height is enough for every uppercut and for the camera behind it; and the track lies in the middle of everything instead of at the edge.

**Six ways down**, 18 wide, none farther than 151 studs from a spawn (6 s at a sprint). In front of every hole stands a sign over the whole width and two pawns whose heads are the lamps.

| | From | How |
|---|---|---|
| West | Street between the Board and Opening Theory, (-76, 29) | Hangs free in the hall; halfway a landing with a bridge over the track |
| East | Street between the Rotunda and the Bays, (105, 29) | The same |
| Northeast | Between Studio Row and the Rotunda, (172, -70) | Hangs free |
| North | The northern street, between the Playing Hall and the Tower, (-36, -152) | Through the table, out of the northern wall |
| Southwest | South of the Cold Room, (-100, 169) | Down, round a corner, down, a corridor to the southern wall |
| Southeast | South of the Practice Bays, (92, 181) | The same |

- **Stairs** rise 1.25 over 1.5: 40 degrees, a step just low enough to be walked and dashed over (`Walk.StepUp`). They and the bridges' decks never break.
- **What breaks:** the tiles of all walls up to 16, the tiles of the columns up to 13, the bridges' rails (one skill, or a body thrown at them), kiosks, benches, sugar machines, luggage. Behind the tiles is the wood that carries the table: it holds. Three pawns to throw.
- **The look:** ivory tiles over green, a chequered floor, dark wood, a chess piece as tall as a house on the wall of every bay, a clock over both tunnels. Large parts instead of many: squares, sleepers, stripes and pieces are painted on (`SurfaceGui`), a bay of the vault is three boards.

**The train** (`Clockwork.subway`, the same function on server and clients) has the size it always had: 56 long, 15 wide, 12.4 high.
- Every 64 s, by turns from the west and from the east, 100 studs/s: 5.7 s from tunnel to tunnel. The rest of the time the track is a trench to fight in.
- 5 s before: three strokes of a bell, two lights far down the tunnel that grow, the rails turn red from that end on, the lamps at the mouths blink, the rails hum, the floor trembles, the clocks say "stand back, it won't".
- It doesn't stop. Whoever is in its way: 25 damage and a throw onto the nearer platform, once per ride, by the rule of the Express (`server/World/RunOver`). Block doesn't help, i-frames do. Everybody is judged by where they saw the train themselves (half their ping ago), so a jump at the last moment counts with a bad line, too.
- **Its roof can be ridden**, like that of the Express: it lies 2.6 under the bridges, so one steps down onto it. The next bridge sweeps off whoever doesn't jump, and the gate at the end everybody, back into the hall: a ride goes from bridge to bridge, 120 studs in the middle.
- Nobody gets farther than 5 studs into the tunnels.

**Not drawn, not lit**
- **Light:** `client/World/Gloom` takes the afternoon away between y = -5 and -26 of the camera. The hall has no lamp of the server's: some thirty strips glow, and `client/World/Lamplight` hangs seven real lights (four on phones) on those nearest to the eye.
- **From above** nothing of the hall is drawn (attribute `Deep` on its models), stairs only within 50 studs or so (`FarDetail.Below`), and a curtain of dark (`Curtain`) hangs in every stairwell. **From below** nothing of the town and of the study is drawn, except near the stairs.
- **Sound:** in the hall everything echoes (`MapSounds.Echo`).
- **A small secret**, not on the list of section 6: behind loose boards in the southern wall (x = 20) is the lost property, and in it the other sock. Whoever takes it finds the pair together in the drawer for two minutes.
- `Place.districtAt` and `Events.RegionEntered` say "Subway" down there. A new room under the table must be added to `Core/Underground`, or whoever is in it counts as fallen off the map.
