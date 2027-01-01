# The map: The Table

Numbers: `Config/Place.luau`. Built by `server/World` when the server starts; `client/World` does everything that only has to be seen.
Look: [ART.md](ART.md). x is east, z is south, y = 0 is the floor.

> Somebody left a chess set on a table in an old study, with books, a lamp, a clock and a half-full mug. During the night the pieces built themselves
> a town on it. Fighters are as big as a pawn. Beyond the rim there is no sky, there is a room.

![The ground plan](img/map_ground_plan.png)

Numbers: how high the roof is. A light frame: a room one runs through. Green diamonds: spawns. White dots: pawns to throw. M: stairs to the subway. Yellow: rulers from roof to roof.

## 1. What it has to do

The map is a place to fight in that happens to be a town, in this order.

1. **A fight can start anywhere, run in any direction and use what stands around it.** Nobody is stopped by a thing at their feet, by a narrow street or by a corner, and nobody loses the opponent from sight.
2. **It is a town, not a round.** Long straight streets with houses on both sides, blocks one can run around, squares, and a second storey of roofs. Daniel, 31-12: "multiple buildings and streets", "taller buildings", "larger rooms", but "authentic and our own", and in the middle "just like a chessboard".
3. **People still find each other:** the Board is in the middle, no spawn is farther than 106 studs from it (4 s at a sprint), partners, dummies, goals and boards stand around it. What draws people out to the rim is the Rook Express, the House of Cards, the riddles, the pawns to throw and the way over the roofs.
4. **Never lose your way:** the Tower with its king is higher than everything; every house has one shape and one colour; the rim carries the letters and numbers of a board.
5. **Give people something to hit each other into:** a big plain wall within one launch (40 studs) of nearly every open place, and it breaks.
6. **The fighters are the strongest thing in the picture:** calm colours, a light ground that is never grey, no pattern under the feet ([ART.md](ART.md), section 2).
7. Runs on a phone: ≤ 6000 parts, ≤ 2500 in view, 24 lights.

**The plan: 680 × 680, three streets one around the other, and all of them go right through from rim to rim** (`Place.Streets`). They cut the table into blocks.

| From the middle | What | Rule |
|---|---|---|
| 0 to 72 | The Board | Nothing stands on it, and nothing in its floor is higher than the rest |
| 72 to 112 | The Avenue, 40 wide | Flat and empty. The big walls of the inner houses look onto it |
| 112 to 192 | The inner ring: Playing Hall, Tower, Studio Row, Rotunda, Practice Bays, Park, Cold Room, Opening Theory | Blocks of 80, at least 32 free between any two houses |
| 192 to 232 | The Back Street, 40 wide; the Express drives through its eastern and its western side | Flat and empty |
| 232 to 308 | The outer ring: 17 houses and three squares | Blocks of 76 |
| 308 to 340 | The Rim Street, 32 wide, then the rim, 12 high | Flat and empty but for the riddles in its corners |

**Rules for everything that stands on the table.**
- **Few and large.** A thing on the ground is a wall (16 long, 8 high and more), or it is so flat that one walks over it. In between there are only the pawns to throw.
- **What is only charming stands on the rim, on a roof or on a wall**, where one sees it and nobody runs into it.
- **Two kinds of houses.** Either one great room (at least 56 × 56 free, 20 high and more, doorways of 24 × 16 on three sides, so that a fight goes in and out without noticing) or none at all: then the walls crack and lose their face, but nobody gets through.
- **Heights are steps of 8** (one jump and a pull). Most houses are 32 to 56 high, so that one looks up at them; the low ones (24) let light and the study into the streets.
- **Every roof is flat and a place to fight.** The way up stands behind the house, along its whole width: a ramp of 14 (30 degrees and less, one sprints up) or boxes of 8. The way down is a jump: falling costs nothing. Eight rulers, 9 wide, lead from roof to roof over the streets (`Place.Spans`), four more over the rails (section 3).

**Sizes:** a fighter is 5 high and 4 wide. A launch carries 40, a string with its knockback 26, a front dash 24: that is where 40 and 32 come from. Vault up to 4.5, climb up to 8.5. A jump from a sprint carries 12 studs on the level, with the second jump 23, and 9.1 up. The Walker of the live tests does the same, so nothing it finds may be a trap.

**Why 680.** At a sprint of 27 studs/s the table takes 25 s from rim to rim and the way from the middle to the outer ring 9 s: far enough for streets to be streets, near enough for twelve people to run into each other. The numbers of the old map and of this one are in section 9.

## 2. The houses

Order: the middle, the inner ring clockwise from the north, the outer ring clockwise from the north-west. Every one has one landmark, one big thing that breaks and at most one joke.

### The Board · middle, 144 × 144 · *where it happens*
- 8 × 8 squares of 16 studs in two soft tones, the only strong pattern on the ground of the map, and an 8-stud frame with letters and numbers (a–h, 1–8). Frame and squares lie level with the Avenue: no step, no edge.
- **It is empty.** The lone king, a dummy with a crown that every newcomer hits first, stands at home on e8, at the northern edge (`Place.BoardDummy`). Domains open and close here.
- **Four lamps** hang over it at (±36, ±36), 35 up, on long cords from a ceiling nobody sees, as over the tables of a chess club. Nothing bumps into them; they are there so that the Crown Taker can swing here too (`Config.Place.Board.Lamps`).
- **Four corner rooks**, 12 high, look in at it from the corners of the blocks (`Place.CornerRooks`); the one in the west is crooked. Breakable by awakened skills only.
- *Lights:* when somebody wears the Paper Crown, the square under them glows Brass; people see from far where to go.

### The streets
- All streets have one quiet tone, all blocks another; nothing on them but thin joints. Along the Board the Avenue is four rulers with marks every 2 studs and numbers every 10: one sees how far a launch went.
- Two pairs of dominoes, 24 high, stand like two walls between Avenue and Park. One goes through them, and they grow back.
- **The squares** (north-east and south-west corner, west between Pencil Pot and Digital Clock) are open lawns between houses, with pawns to throw. In the north-eastern one stands the House of Cards.

### Flagfall Tower · north, 26 × 26, roof 56, king 104 · *the landmark*
- A chess clock as big as a church, upright, two pairs of dials of 12.6 studs (south and north). They show the **real** time in the server's time zone on the left, and the time to the next Rook Express on the right. A red flag of 5 studs falls when the Express comes. On the bell frame stands an ivory king of 38 studs: one sees him from every street.
- Through its foot runs an arch of 14 × 14. Inside hangs the pendulum: swings across the arch every 4 s, 8 damage and a push of 14 studs. It never swings back within the same second, and it pushes out of the arch, never from wall to wall. Around the Tower there are more than 40 studs on every side: nobody has to go through.
- **The climb:** seven piles of two books each around the outside, every ledge 8 above the last: west 8 and 16, north 24, east 32 and 40 (the terrace), behind the clock 48 and 56, then the roof (36 × 14; the brass along its edge is only drawn, one goes over it). Before and behind the clock the terrace is a balcony, 8 deep. A ledge must have free air above its front edge, or nobody can pull themselves up on it:
  `tests/live/map_ways` walks the whole way. Brass gears turn beside it for the eye only.
- Up there: a telescope (interact: slow look across the map), a bell (interact: rings, everybody hears it; once per 60 s), a perfect place for photos. Falling deals no damage in this game.

### Studio Row · north-east, 78 × 62, roofs 24, 32 and 40 · *up and down*
- Three boxes in one row without alleys, each a storey higher than the last. Below, all three are one room of 76 × 60, 23 high, open to the Avenue over its whole length. What they are stands along the back wall: **a café** with its counter, **a studio** with a ring light and an "ON AIR" sign that lights up when someone inside is fighting, **a streaming corner** with three screens showing the K.O. feed.
- The roofs are a staircase of three steps; a ramp behind leads to the first.
- *Breaks:* walls, boxes, the café's roof, awning. *Joke:* a sign "Today's guest: you". *Neon* is allowed here, small.
- A marker board for the Coach hangs in the café, a landing mark with a small VISITORS PARK HERE sign lies on the highest roof for the Visitor.

### The Trophy Rotunda · east, 76 × 76, 24 high · *the round one*
- A round hall under a ring one can fight on: 10 wide, at 24, open in the middle. Marble floor with a star and nothing on it, 56 across. Five ways in.
- Around it 7 niches with the busts (chess pieces with one typical thing each) of the first seven characters; outside, the back of each niche shows the same bust half sunk in the marble, with the name on brass. Standing in front of one shows a card with your numbers and titles for them. That is also a place to change character without the menu. Everybody from the eighth character on stands on a low pillar, two of them between the niches and five close before a column, and is drawn by each client (`client/World/Props/Busts`: seven places, eleven to thirty parts each, no card).
- Outside in the north the winners' podium (12, 8 and 16 high) leads up to the ring. *Joke:* the cup, 14 high, slightly dented, stands on the second step: "2nd place".

### The Practice Bays · south-east, 80 × 80, flat · *learning*
- Four fields of 38 × 38, painted on the ground, without walls: ruled every 5 studs, with distances, so ranges can be seen.
- **Stand**, **Block**, **Hit back**, **Sparring**: big words on the ground. A board at the outer edge of every field (hold E): what the dummy does, how strong the partner is, "endless awakening", "no cooldowns", "show hit boxes and frames".
- Inside the Bays players can hurt each other only if both have hit each other's dummy board "Practise together". Practice K.O.s count for nothing.
- The move list of your character stands behind them in large print (the same page as in the menu), and beside it the *joke*: the cookie tin that the block dummy has its lid from.

### Stone Table Park · south, 144 × 80 · *the soft one*
- One lawn, as wide as the Board and open to it: the second place for a fight of many.
- In its middle a low hill of coasters (5 high, one walks up from any side) with a bandstand 40 wide. Two bottle-brush trees, 26 high, stand beside it; they break.
- The big stone table is at the southern rim, with its position and the sign "White to move and worry". Two pigeons made from folded paper sit on it. They fly away when you come and return.
- **Pieces on the boards** of tables and of the hall are drawn by each client (`World/BoardPieces`), and only within 45 studs. When a table is slammed nearby (`Events.TableShook`, numbers in `Place.Shaken`) they jump, fall, one king rolls on, and after five seconds somebody puts them up again one by one. A table that breaks drops them. A board asks for pieces with `Carpentry.inPlay`.

### The Cold Room · south-west, 64 × 60, 24 high · *the quiet one*
- A fridge: icicles over the lettering, a thermometer that has given up beside each door, one word on the wall ("QUIET."). Inside, a bare white hall of 60 × 56 with nothing in the middle: one table and two chairs at the northern wall, one of them a swivel chair that turns away from you when you come in. Four lamps hang from the ceiling; one flickers. A slope of snow in the west leads up to the roof.
- Sound: outside goes quiet, a fan, your own steps. Light: cold; the only place where a shadow is hard. No windows; two doors opposite each other, 20 wide.
- *Breaks:* walls, and the lamps (each one makes it darker, they return with the rest). *Joke:* a paper on the door with 14 demands about lighting, chairs, distance and crisps. Invented, about a tournament hall, never about people.

### Opening Theory · west, 56 × 96, 12, 24 and 36 high · *terraces*
- Three terraces of giant books, each 56 × 32 and one book of 12 higher than the last, joined by ramps of open pages, 16 wide. Their backs are the big wall on the western side of the Avenue.
- They carry invented titles: *1.e4 and Apologise*, *My System, Your Problem*, *How to Lose in 200 Moves*, *Endgames for People Who Resign*. No real book, no real author.
- A reading lamp of 30 studs hangs over the top terrace and gives the warmest light on the map.
- *Come back:* a ribbon, 8 wide, leads from the top terrace over the street onto the roof of the Playing Hall.

### The Playing Hall · north-west, 80 × 60, roof 36 · *the big fight indoors*
- A tournament hall out of a cigar box, open to the south between four columns, two side doors 16 wide. Inside one hall of 76 × 54, 34 high, with nothing in the middle: four tables with boards and clocks stand along the side walls. A stage one step high at the north end with the demonstration board.
- **SILENCE** in big letters over the door. If anybody hits anybody inside, a small paper arbiter (a sign on a spring) shoots up from the floor and holds up "SHH", or one of the other sentences an arbiter has to say all day (`Words.Arbiter`). That's the joke; it does nothing.
- Three panes of glass in the roof, which one can crash through. A ramp behind the hall leads up.
- *Come back:* the leaderboards of all time hang here (K.O.s, streak, duel rating).

### The outer ring

Things that lie about on such a table, each one box with one colour (`server/World/Districts/Houses`, made of `MapKit/House`). They stand with their front to the Back Street and their way up to the rim.

| House | Where | Roof | Inside |
|---|---|---|---|
| The Card Index | NW corner | 72 | Three floors (0, 24, 56) with a hole of 26 in the middle of each. Its pulled-out drawers are the stairs, around two sides |
| The Radio | north | 40 | One room, 76 × 58, 39 high. A ruler leads from its roof to that of the Playing Hall |
| The Tea Tin | north | 56 | Solid. Boxes of tea bags as stairs |
| The Tissue Box | north | 24 | Solid. The next tissue looks out |
| The Typewriter | north | 24 | One room. The keys are painted on the roof, the letter in it is a wall that breaks |
| *Square*: The House of Cards | NE corner | 58 | Three storeys of leaning cards in the middle of a lawn, there to be knocked down: with three of the six cards at its foot gone all of it falls, and builds itself again |
| The Chess Computer | east | 32 | One room. A board on the roof |
| The Second Place Case | east | 40 | Solid. Cups nobody asks about, behind glass |
| The Globe | east | 16, ball to 72 | A stand of two steps to fight on, all the way round the ball |
| The Suitcase | east | 40 | One room with a hole in the roof |
| The Biscuit Tin | SE corner | 32 | One room with a hole in the roof. There are no biscuits |
| The Pairings Printer | south | 40 | Two floors (0, 24) |
| The Shoebox | south | 32 | Solid |
| The Prize Fund | south | 40 | Solid. All of it, in coins, is the stairs |
| The Fair Play Camera | south | 48 | One room with a hole in the roof |
| *Square* | SW corner | | Open |
| The Digital Clock | west | 40 | One room |
| *Square* | west | | Open |
| The Pencil Pot | west | 40, pencils to 90 | A bowl to fight in, between five pencils |
| The Encyclopedia | west | 56 | Two floors (0, 24); one volume is on loan, that is the way in |

## 3. The Rook Express

A tram shaped like a rook on its side, 12 wide, 14 high, 30 long. It runs in a circle: southwards on the track at x = 212, and the next time back northwards on the one at x = -212, through both sides of the Back Street and four tunnels in the rim. Its rails lie level with the floor.

- Every 45 s, on one track after the other. 3 s before: two strokes of its bell at the point of its track nearest to you, the rails of that side light up in Flag from the end it comes from. Then 680 studs at 90 studs/s: 7.6 s.
- It hits once per person and ride: 25 damage, launched 40 studs sideways and 14 up. A K.O. belongs to whoever hit the victim within the last 5 s. Block doesn't help, i-frames do, a jump on its roof (14) with a leap does too.
- **You can ride it:** the roof is flat. Standing on it carries you the length of the town; at the end the tunnel sweeps you off without damage.
- Four stops, painted on the ground (`Place.Express.Stations`). Over each lies a ruler on two books, 32 up: a bridge from block to block, one jump from the roofs beside it. Under it hang a timetable ("sometimes") and the seconds until something comes on this track.
- Moved on the server by time alone (`Core/Clockwork`: position = function of server time), drawn by each client from the same function. No physics.

## 4. Edges and backdrop

- **Rim** 12 high, 8 wide, plain wood: the wall at the end of every street. North and south carry the letters a to h, west and east the numbers 1 to 8, so that one always knows where one is. On top stands what was taken off the ground: captured pieces in two rows as beside any board, pencils, spools, a few books. Behind it the invisible wall, 160 high. Nobody falls off by walking; launched fighters bounce off the wall (that counts as a wall hit).
- Whoever still gets off the map (3 studs behind the rim, or below y = -10 and in none of the rooms under the table) is knocked out and comes back like after any K.O.; dummies and partners are put back. Outside the rim that takes half a second (`Place.Rescue.GoneSeconds`): whoever comes home from a domain is in town before their own client knows it. Under the table there are rooms (section 10, the drawer): whoever slips through a wall of one comes back into it after half a second, without a K.O. Whoever stands on top of a staircase's ceiling is in none of the rooms (`WaysDown.stepsAt`).
- **The study around it**, only on clients, about 600 parts (most of them books on shelves), no collision, no shadows. It is built for a table of 408 studs and grows with the table (`Backdrop.Scale`): a table edge and a carpet far below, a bookshelf wall over 1100 studs away, a window in the west with the low sun (this is the "sky": dusty light), a table lamp in the north-east,
  a mug in the south-east with steam, two notebooks and a pencil as hills in the south, four pieces of the real size in the north, and the cat, asleep on the notebooks. Once in ten minutes it walks past above and only its tail hangs into the picture. When somebody hits a table with all his heart (The Slam) it goes straight up and then stares at the town until it is bored (`World/Cat`). The haze takes its colours back, so that it never competes with the town.
- Between the houses there is nothing: empty ground is what a fight needs.

## 5. Things that break and things to throw

The town gives way where it is hit, and grows back. No statics, no loose physics: the server only knows which panels are missing.

**Three kinds**

| Kind | What | How it breaks |
|---|---|---|
| Things (tag `Breakable`) | Lamps, statues, tables, trees | As a whole. `Strength` 1 (skills, launched bodies) or 2 (awakened skills, domains). `Flimsy` ones also give way to a punch, and to a dash or a run at 45 studs/s without slowing down (the own screen doesn't wait for the server) |
| Walls (made on `bench:brittle`) | Walls, columns, roofs, upper floors, rails: some 700 parts of all houses, the Bandstand, the tower terrace, and the tiles and bridge rails of the subway | In panels, about 3.5 studs wide, where they are hit |
| Floor | Any level ground | Never opens. A crater: three rings of slabs, few and large, each in the colour of the floor it came out of, around a dark patch; 18 s, at most 14 of them, 4 to 12 studs in radius (`Place.Craters`). One walks over all of it |

**What it takes.** A blow counts 1 (a skill, a slow body), 2 (a skill with 14 damage or 18 studs of launch; anything while awakened; a body at 42 studs/s or thrown 18 studs), 3 (a domain) or 4 (a falling roof). A wall holds 2. A panel that is hit too weakly is cracked for 18 s and then takes one less: two ordinary skills on the same place go through. The bite has a radius of 3.5, 4.8 or 7 studs. A wall behind another is safe, unless the first one already has a hole there.

**A thrown body** takes a doorway along (4.6 wide, from the feet to over the head), through at most three walls, loses 4 health once and flies on as far as the throw goes. If the wall holds: a crack, 3 damage, 12f longer down. Once per launch.
The server works out the whole flight when it begins (`Body/WallHits`, `GivesWay`), and tells the thrown player's own machine which panels will open. Their body, which arrives half a ping before the news, therefore never bumps into a wall that is already a hole for everybody else.

**Sections** (`Config.Place.Sections`): a front or a roof that has lost what carries it creaks for 0.8 s and comes down once, as a whole. The Hall's front needs 2 of 4 columns, the Bandstand's roof 3 of 6 posts, the café's roof 2 of 3 walls, the House of Cards 4 of 6 cards. It returns after its supports.

**Growing back.** 24 s after the last blow, or 9 s if nobody is within 70 studs, one panel every 0.3 s, from below, each seen coming for 0.9 s. A panel waits as long as somebody is in its place or will be there in 0.35 s. If one appears at a body all the same (its owner is always a little ahead), that body can walk out of it. Things return after 25 s with a pencil outline 1.5 s before.

**What never breaks:** ground, rim, Board, tower and its clock, spawns, ramps, stairs and the rulers over the streets, duel boards; and every panel that carries a leaderboard, a screen, a dial or something one can use (tags in `World/WallBook`, `FIRM`).

**No lag.** Whole, a wall is one part like any other: the town has as many parts as before. A hole replaces it by a few blocks; all open holes together may add 300 parts, after that the oldest one closes or the blow only cracks. The truth is in attributes of the model tagged `Holes`, so whoever joins or streams in later sees the same. All that breaks in one step is one `Break` message on the World channel. Everything that flies is made on the client: pooled, steered by our own few lines instead of the physics engine, no collision, at most 150 pieces on High, 90 on Medium, 40 on Low, the oldest goes first; cracks and torn edges at most 240, 130, 60 (`Config.Art.Limits`).

**Look and sound** go by material (attribute `Look`): wood splinters along the grain and creaks, paper tears and flutters, stone falls in few heavy lumps with a little dust, glass goes in slivers, metal bends in strips and rings.

**For builders:** `bench:brittle({ Look = "Wood", Strength = 2?, Section = "HallFront"?, Role = "Support" | "Load" })` gives a bench; every solid part made on it breaks. `Backed = true` says that something firm stands right behind: the face breaks, but no throw goes through. What is only decoration needs nothing: signs, frames and lamps that touch a wall go and come with it. **For other lanes:** `Place.breakAt(at, radius, power, by)`, `Place.breakIn(at, shape, power, by)` and `Place.powerOf(by, hit)`; moves with a shape and shots break things by themselves.

**Throwing:** 18 pawns on the map, three of them on the platforms of the subway. Within 6 studs a card offers "Pick up" (E, L3 on a gamepad, a tap on the card on a phone) when no enemy is within 5 studs. Carry: over the head at half speed; being hit makes you drop it. Any punch throws it, or the same button again. Throw: 10 damage, 85 studs/s, 70 range, can be blocked and thrown back by No Comment. It stands there again after 25 s.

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
| `shared/MapKit/*.luau` | How things are made: `Paint` (colours by name and shade: "Maple-", from `Place.Paints`), `Bench` (blocks, discs, rods at a place; what breaks), `House`, `Carpentry`, `Signs`, `Stationery`, `Cut`. Shared, because the client builds backdrop, tram and gears with it |
| `server/World/Standing.luau` | Chess pieces that stand on the map, from the outlines of `client/Model/Pieces` |
| `server/World/Districts/<Key>.luau` | One file per district, returns `function(folder, at: CFrame)`. Named like the keys in `Config.Place.Districts`; `Ground`, `Rim`, `Tracks`, `Corners`, `Spans`, `Drawer`, `Riddles` belong to none |
| `server/World/Districts/Houses/<Key>.luau` | The houses of the outer ring, one file each: a plan for `MapKit/House` (walls, lid, doors, floors, way up) and what makes it a radio or a tin. A new one: an entry in `Config.Place.Districts` (`At`, `Size`, `Top`, `Turn`: which way its front looks) and a file of that name |
| `shared/Core/Clockwork.luau` | Where Express, pendulum and weights are at a given server time. Server and client ask the same function |
| `shared/Core/Regions.luau` | Which district a point is in |
| `shared/Core/Panels.luau` | How a block is cut into panels, which hang on, what is left of it. Pure; the same for everybody, from the number of the wall |
| `server/World/WallBook.luau`, `WallDress.luau`, `Walls.luau`, `Bites.luau`, `Blows.luau`, `Collapse.luau`, `Craters.luau`, `People.luau`, `Nearby.luau` | Section 5: which walls there are; how they stand in the world; what breaks them and how they grow; which panels a blow or a body reaches; what a move does to the map; roofs; craters; who stands where something grows; finding what is near |
| `client/World/WallBook.luau`, `Walls.luau`, `LetThrough.luau` | What this client knows about the walls; what it opens ahead of the server; what grows around our own body lets it out |
| `client/World/Shards.luau`, `Chunks.luau`, `Rubble.luau`, `Scars.luau`, `Tears.luau`, `CraterSystem.luau`, `BreakSounds.luau` | What a blow looks and sounds like: which pieces by material, how they fly and lie; cracks and torn edges, panels on their way back; craters |
| `server/World/Breaks.luau`, `Throwables.luau`, `FreeSpot.luau`, `DuelBoards.luau`, `LessonBoards.luau` (behind them, one for every learner; `FarBoard.luau` is the floor both stand on), `Prompts.luau` | What there is and what may be done with it; `Place.luau` is the door for everybody else |
| `server/World/*System.luau` | One thing each: Break, Throw, Express, Pendulum, Secret, Rescue |
| `client/World/*System.luau` | Backdrop (the study), Clockwork (hands, gears, pendulum), Props (`Props/*`: pigeons, arbiter, chair, festoon, crown square), Break (flying pieces), Express (tram), Boards (lists, screens), Prompt (cards), Crowd (spectators), Cue (what one hears and sees when something answers), Ambience (sound beds, dust, `Events.RegionEntered`) |
| `client/World/FarDetailSystem.luau`, `Hidden.luau` | From far away small parts aren't drawn: a cube up to 90 studs for each stud of its side, on phones up to 36 (`Config.Place.FarDetail`). `Hidden` keeps the reasons why a part isn't seen, so that "far" and "broken" don't undo each other |
| `server/World/Districts/Subway/*`, `shared/Core/{WaysDown,Underground}.luau`, `server/World/{SubwaySystem,RunOver}.luau`, `client/World/{SubwaySystem,SubwayCar,Lamplight,Gloom}.luau` | The subway: section 10 |
| `client/World/MapSounds.luau` | Every sound of the map by id, and how loud it is in which district |

**Cards that open a page:** `Hands.on("Bust", fn)` and `Hands.on("Bay", fn)` (`client/World/Hands`) say what the card at a bust and at a board of the Bays does; the screens Characters and Training answer them. `Overlook.at(seconds)` is a camera flight over the town for a title screen. The label `Time` on a part tagged `DuelClock` (attribute `Board`) belongs to whoever runs the round.

- Server parts: anchored, `CanTouch` off, `CanQuery` only where bodies or shots should be stopped, `CastShadow` off below 2 studs. What moves is made by the client and doesn't count for the server.
- Floors overlap by nothing and differ in height by at least 0.05: no flickering surfaces. One collision group `Place`; decoration doesn't collide (section 11).
- Everything is deterministic: fixed seed 64. Same place on each server.
- Streaming on: 192 studs at least, 960 desired: the whole town from everywhere but its corners. Tower, Express and Board are `Persistent`.
- `Place.spawnPoint`, `freeSpot`, `breakAt`, `districtAt`, `duelStarts`, `openDuelBoard`, `closeDuelBoard` are what the fight and the modes call.

**Parts, measured on the built map** (budget 6000; `map_build` prints them): Board 88, Tower 315, Hall 223, Studio Row 184, Rotunda 407, Opening Theory 88, Cold Room 196, Park 120, Bays 45, the outer houses 1057 (from Card Index 138 to House of Cards 17), corners of the blocks 244, bridges 31, Ground 320, Rim 363, Tracks 538, Drawer 125, Subway 1396, riddles 121: 5861. A duel board 312. That leaves 139 for everybody: whoever builds more takes something away first, larger pieces before fewer things. On each client 901 more (limit 1000), without the subway train, which adds 76 while it runs: the study 529, props 233 (111 of them the busts from the eighth character on, section 4), clockwork 84, Express 48. The lowest row of books on the north wall, which the table hides, is one dark block: that paid for the busts. 15 lamps on the server; the lamps of the great rooms and of the subway are drawn by each client, and only the nearest ones (`Place.Lamplight`), so that there are never more than 24. A phone may have 2500 in its picture at once; `map_view` looks from every spawn and platform and names the worst.

## 9. How it is checked

1. `tests/specs/place.spec.luau`: the plan (streets free from rim to rim, blocks, bridges, rails, spawns) and the clockwork. `tests/specs/paint.spec.luau`: the colours.
2. `lune run tests/live/run map_build`: budget, lamps, palette, nothing loose. `map_ground`: how wide the ways are, what lies in them, how far one sees, how near the spawns are. `map_ways`: a walker looks for every floor a body fits on: all spawns clear, every promised height reachable, a way back to the Board from everywhere. `map_stairs`: a player's own body walks all stairs down and up. `map_dash`: front dashes from 70 random places, wherever a walker has a free lane, go their full way. `map_stuck`: runs, jumps and dashes at ledges, corners and gaps. `map_snags`: section 11. `map_view`: parts in the picture of a phone. `map_life`: things that break, throwing, Express, pendulum, secrets, duel boards, falling off. `map_subway`: the train from every spot of the track, its roof, rescue, what breaks (section 10). `map_crowd`: twenty people fighting in the hall while it comes through. `map_break`: section 5, at 200 ms as well. `polgar_town`: the cord among houses. `lune run tests/stress/breaking`: twenty fighters for two minutes, in numbers. `lune run tests/stress/places`: partners fight at twenty places of the town, and what the place did to them.
3. Pictures: `viewer map <camera>`, cameras in `tools/viewer/scenes/cameras.luau` (streets, and every house from the street, from behind, inside and on the roof); `viewer plan` for the ground; `viewer contrast` for the colours; `viewer run tests/screens/breaking.luau --out <folder>` for everything that breaks.
4. By a person: does the climb feel good, is the Express fair, frame rate on an old phone.

**In numbers** (`viewer plan`, 3000 random places, sixteen directions each; draft 8 is the map before this one):

| | Draft 8 | Now |
|---|---|---|
| Table | 408 × 408 | 680 × 680 |
| Open flat ground | 87.0 % | 87.4 % |
| Small things one stumbles over | 295, on 6.4 % of the table | 96 (pawns to throw, most of them), on 0.4 % |
| Open ground in a way at least 20 / 28 / 44 wide | 80 / 67 / 43 % | 96 / 95 / 77 % |
| Free circle around a place: a quarter / half / three quarters are under | 4 / 9 / 14 studs | 8 / 14 / 23 studs |
| A front dash (24) is caught by something small | 26.2 % | 2.5 % |
| ... ends at something big | 14.4 % | 19.5 % |
| A string with its knockback (26): small / big | 27.7 / 15.2 % | 2.7 / 21.1 % |
| A launch (40): small / big | 15.4 / 22.8 % | 2.6 / 31.5 % |
| A dive comes down on or against something | 17.1 % | 7.5 % |
| Two people see each other at 25 / 45 / 80 studs | 90 / 78 / 66 % | 91 / 78 / 61 % |
| From a spawn to the Board | 44 to 147 studs | 23 to 97 studs |
| The longest detour on that way | 1.07 | 1.05 |

"Small" ends a move without anybody having wanted it; "big" is a wall, and a wall is what one throws people at. Two people 80 studs apart see each other a little less often than before: that is the price of streets with houses.
Chance moves a share by about 0.02.

Partners fought for a minute at twenty places of either map (`lune run tests/stress/places 60`):

| All twenty together | Draft 8 | Now |
|---|---|---|
| Pushing against something without getting on | 3.6 % of the time (0.2 % without the one place in the Park where a pair hung for half a minute) | 0.0 % |
| Something between them, so that they don't see each other | 4.5 % (3.0 % without that place) | 0.1 % |
| One of them stands higher | 5.7 % | 3.3 % |
| Hits a minute | 72 | 82 |
| Thrown against a wall, a minute | 1.7 | 1.2 |

Fewer throws end at a wall than in the narrow lanes of draft 8. That is meant: walls are for whoever aims at them.

## 10. The Bishop Line

One hall under the middle of the table, from one side of the Back Street to the other, with a track through the middle and one train that comes through every once in a while. Not a row of stations: one platform, one look, no station names. Daniel, 30-12: "Do the entire map edge to edge. Make it much taller, much wider. But don't make a bigger train. It should be just like one massive platform." It was as long as the table of that day; when the town above grew to 680 it stayed at 400, and got one bay more at each end when the floor went down, because the stairs need the length.
Daniel, 01-01: "Make the subway station higher." The ceiling can't rise, the table lies on it; so the floor went down by 25. From the floor a launch, both jumps and the camera over them end more than 25 studs under it; in draft 10 the highest throw left 2. Numbers: `Place.Subway`; how the stairs run: `Core/WaysDown`.

| | Studs |
|---|---|
| The hall | 480 long (x), 172 wide (z), floor at y = -85, 76.5 high over the track, 71 over the outer half of the platforms. Draft 10 had 400, -60, 51.5 and 46 |
| Platforms | One on each side of the track, 77 deep, without a step from end to end |
| Columns | A row of eleven on each side, 40 apart, 44 from the middle of the track: 34 of free floor before them, 38 behind them |
| Track | 16.8 wide, 4 deep: one hops out of it anywhere |
| Bridges | Four, 12 wide, deck at 15: at x = -140, -60, 60 and 140, from platform to platform |
| Lamps | Hang on cords at 52 over the track and 46 over the platforms, so that the floor is as light as before |

**Why like this.** People fight in a place like this for three reasons: a floor that never ends, something overhead, and a danger that comes by the clock. So nothing stands between the track and the columns; the height is enough for every uppercut and for the camera behind it; and the track lies in the middle of everything instead of at the edge.

**Four ways down**, 18 wide, none farther than 155 studs from a spawn (6 s at a sprint). In front of every hole stands a sign over the whole width and two pawns whose heads are the lamps.

| | From | How |
|---|---|---|
| West | Between Opening Theory and the Playing Hall, (-116, -60), down to the west | Hangs free in the hall, one flight |
| East | Between the Rotunda and the Bays, (116, 62), down to the east | The same |
| North | Beside the Tower, (56, -152), down to the south | Through the table, out of the northern wall |
| Southwest | South of the Cold Room, (-116, 182), down to the west | Down, round a corner, down, a corridor to the southern wall |

- **Stairs** rise 1.25 over 1.25: 45 degrees, the steepest the feet follow downwards (`shared/Footing`), a step just low enough to be walked and dashed over (`Walk.StepUp`). At 40 degrees they would have run out of hall. A sprint takes 3.7 s down and 3.9 to 4.1 s up (Cold Room 4.1 and 4.5); in draft 10, 25 studs less deep, 3.2 (3.6) both ways. Under the last steps lies a wedge, so that nobody gets in between them and the floor. They and the bridges' decks never break.
- **What breaks:** the tiles of all walls up to 16, the tiles of the columns up to 13, the bridges' rails (one skill, or a body thrown at them), kiosks, benches, sugar machines, luggage. Behind the tiles is the wood that carries the table: it holds. Three pawns to throw.
- **The look:** ivory tiles over green, a chequered floor, dark wood, a chess piece as tall as a house on the wall of every bay, a clock over both tunnels. Large parts instead of many: squares, sleepers, stripes and pieces are painted on (`SurfaceGui`), a bay of the vault is three boards.

**The train** (`Clockwork.subway`, the same function on server and clients) has the size it always had: 56 long, 15 wide, 12.4 high.
- Every 64 s, by turns from the west and from the east, 100 studs/s: 5.7 s from tunnel to tunnel. The rest of the time the track is a trench to fight in.
- 5 s before: three strokes of a bell, two lights far down the tunnel that grow, the rails turn red from that end on, the lamps at the mouths blink, the rails hum, the floor trembles, the clocks say "stand back, it won't".
- It doesn't stop. Whoever is in its way: 25 damage and a throw onto the nearer platform, once per ride, by the rule of the Express (`server/World/RunOver`). Block doesn't help, i-frames do. Everybody is judged by where they saw the train themselves (half their ping ago), so a jump at the last moment counts with a bad line, too.
- **Its roof can be ridden**, like that of the Express: it lies 2.6 under the bridges, so one steps down onto it. The next bridge sweeps off whoever doesn't jump, and the gate at the end everybody, back into the hall: a ride goes from bridge to bridge, 120 studs in the middle.
- Nobody gets farther than 5 studs into the tunnels.

**Not drawn, not lit**
- **Light:** `client/World/Gloom` takes the afternoon away between y = -5 and -26 of the camera. The hall has no lamp of the server's: some thirty strips glow, and `client/World/Lamplight` hangs seven real lights (four on phones) on those nearest to the eye. Over the table the same lights go along through the rooms of the houses (`Place.Lamplight`).
- **From above** nothing of the hall is drawn (attribute `Deep` on its models), stairs only within 50 studs or so (`FarDetail.Below`), and a curtain of dark (`Curtain`) hangs in every stairwell. **From below** nothing of the town and of the study is drawn, except near the stairs.
- **Sound:** in the hall everything echoes (`MapSounds.Echo`).
- **A small secret**, not on the list of section 6: behind loose boards in the southern wall (x = 20) is the lost property, and in it the other sock. Whoever takes it finds the pair together in the drawer for two minutes.
- `Place.districtAt` and `Events.RegionEntered` say "Subway" down there. A new room under the table must be added to `Core/Underground`, or whoever is in it counts as fallen off the map.

## 11. Nothing sticks out

Daniel, 01-01: "Reduce the amount of sticking out edges. Because we keep on getting stuck on some like bugs or the clock tower." A body in Roblox is a box, 2 wide, 3 high and 1 deep, with a flat underside. It hangs on every lip it comes down on and stops at every edge it meets with a shoulder. So:

1. **What sticks out less than a fighter is wide doesn't collide.** Trims, skirtings, frames of doors, feet and heads of columns, rails, signs, hanging lamps, chairs, covers of books, treetops: `Drawn`. Behind them stands one smooth block from the floor to the top, which is what one runs along. What one sees and what one hits are at most 0.2 apart.
2. **A ledge is for feet or it isn't there.** Ledges of a climb are 8 deep. Everything else is flush with its wall or goes up to the next ceiling (the niches of the Rotunda).
3. **No gap between 0.6 and 2.5 studs.** What stands at a wall stands against it; a remaining gap is filled (between Opening Theory and the subway, behind the leaning pencils) or wide enough for a fight.
4. **What is lower than a step (1.4) may lie about:** benches, buttons, the foot of the cup. Higher things are one block: a table has a cloth down to the floor, a counter and a desk are solid.
5. Things in nobody's way, such as what lies on the rim, are made on a bench of their own where everything is only looked at: `bench:shown()`.

Books (`Stationery.book`) follow it by themselves: the pages are the block, 0.15 smaller than the covers.

**Movement helps** (`Config.Feel.Slip`, `Release`; docs/v3/FEEL.md, section 2): whoever meets an edge with a shoulder is moved past it, and whoever presses a direction for 1.5 s in vain is let out.

**How it is measured.** `lune run tests/live/run map_snags`: a body with the size and the underside of the real one (`tools/viewer/lib/BodyBox`) and the game's own movement runs along, runs at, dashes, jumps, falls and is thrown at the walls of every house and every thing, 40 times each, at street level, on the climbs and on the roofs. It counts who stands still beside a free way, lands on a ledge under 5.5 studs, hangs in the air or can't leave within a second. The test fails above 2 % of all runs, or 4 of the 40 at one place. `SNAGS_AT=ClockTower SNAGS_SAY=1` tells where.

Stuck or caught, out of 40 runs at each place, before (draft 10b) and now:

| Place | Before | Now |
|---|---|---|
| Pencil Pot | 12 | 2 |
| Drawer | 9 | 0 |
| Rim | 7 | 0 |
| Playing Hall | 6 | 0 |
| Flagfall Tower | 5 | 0 |
| Corners of the blocks | 4 | 1 |
| Practice Bays | 4 | 0 |
| Studio Row | 3 | 0 |
| Tracks | 3 | 0 |
| Rotunda | 2 | 3 |
| Opening Theory | 2 | 2 |
| Cold Room | 2 | 1 |
| Encyclopedia | 2 | 1 |
| Riddles | 2 | 1 |
| Subway | 2 | 1 |
| Digital Clock | 2 | 0 |
| Radio | 2 | 0 |
| Biscuit Tin | 1 | 1 |
| Card Index | 1 | 1 |
| Park | 1 | 1 |
| Tea Tin | 1 | 1 |
| Camera | 1 | 0 |
| House of Cards | 1 | 0 |
| Printer | 1 | 0 |
| Shoe Box | 1 | 0 |
| Suitcase | 1 | 0 |
| Chess Computer | 0 | 1 |
| Typewriter | 0 | 1 |
| Cash Box, Globe, Ground, Spans, Tissue Box, Trophy Case | 0 | 0 |
| **All 1360 runs** | **78 (5.7 %)** | **18 (1.3 %)** |

A few runs more or less are chance: any change to the town or to the movement deals them anew, and five full walks on the day of this page gave 18 to 26. What is left are mostly dashes and runs that end at a post or at the edge of a door, and tops of walls one comes down on and falls off again.
