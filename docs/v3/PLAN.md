# Working on the game

What belongs together, when something is finished, what can go wrong. How the code is cut up: [ARCHITECTURE.md](ARCHITECTURE.md).

## 1. Where to look for what

| Subject | Its numbers | Its code | Its page | Its tests |
|---|---|---|---|---|
| How it feels: walking, dashes, punches, block, camera, lock | `Config/Feel` | `server/Body`, `client/Control`, `client/View` | [FEEL.md](FEEL.md) | specs `feel*`, `core_*`; live `feel_*` |
| Fighting: moves, hits, statuses, grabs, helpers, domains | `Config/Fight` | `server/Fight`, `client/Moves` | [CHARACTERS.md](CHARACTERS.md) | live `moves`, `domains` |
| A character | `shared/Characters/<Id>` | `server/Characters/<Id>`, `client/Characters/<Id>` | [characters/](characters) | spec `char_<id>`, live `<id>` |
| Cutscenes | the character's `Scenes` module | `server/Fight/Scenes`, `Cuts`, `client/Scenes` | [CUTSCENES.md](CUTSCENES.md), [scenes/](scenes) | live `scene_kit`, `scenes` |
| The place, the train, what breaks | `Config/Place` | `server/World`, `client/World`, `shared/MapKit` | [MAP.md](MAP.md) | live `map_*` |
| Duels, practice, lesson, progress, shop | `Config/Game`, `Goods`, `Settings` | `server/Modes`, `client/Modes` | [GAME.md](GAME.md) | specs `modes_*`, `route`; live `modes_*`, `lesson`, `lesson_double`, `lesson_around`, `first_combo` (every character's first combo, done by following the lights) |
| What one reads and presses | `Config/Art` | `client/Screens` | [GAME.md](GAME.md), section 11 | specs `screens_*`; live `screens`, `visit` |
| Looks and sounds shared by all | `Config/Art` | `client/Anim`, `Fx`, `Model`, `Sound` | [ART.md](ART.md) | live `animation` |
| Bots | `Config/Practice` | `server/Sparring`, `shared/Core/SparringBrain` | ARCHITECTURE.md, section 8 | live `sparring` |

`shared/Vendor`, `server/Vendor` and `licences/` are other people's work: never changed, every new one with a line in `THIRD_PARTY.md`.

## 2. Tools

| | |
|---|---|
| `scripts/check.sh` | Rules, tables in these pages, types, format, build. Green before every push |
| `lune run tests/live/run <spec> [words of a test's name]` | The real server and real clients in a pretend Roblox. A whole file takes minutes |
| `lune run tests/stress/fights 4 1 all Hard 0.5` | Every character against every character, played by the sparring brain: who wins, how fast, with what |
| `lune run tests/stress/mashing 2 3 Gotham,Hikaru 1` | Somebody who hammers against somebody who knows one combo: both against the first partner and against each other |
| `lune run tests/stress/presses share=9` | Every button of everybody in 37 awkward moments on four connections: what the screen began against what the server did |
| `lune run tests/stress/breaking 120` | Twenty fighters who break the town |
| `lune run tools/viewer/cli help` | Pictures and clips of anything ([its page](../../tools/viewer/README.md)) |
| `rojo build default.project.json --output ChessShenanigans.rbxl` | The file one opens in Studio. Built again after every change on this branch |

## 3. When is something finished?

1. `scripts/check.sh` is green, with new tests for the new rules.
2. It runs in the viewer with two clients at 200 ms without an error in the log.
3. Somebody has looked at the pictures and compared them with ART.md, section 11.
4. It works with keyboard, gamepad and touch, with the lock on and off.
5. Nothing is left over: no stub, no TODO, no placeholder shape, no unused file, no `print`.
6. Nothing in it breaks [guardrails.md](../guardrails.md).
7. What was measured, what was only seen in the viewer and what a person must judge in Studio is told apart. Never "feels good".

## 4. Known risks

| Risk | What to do |
|---|---|
| R15 bodies with `AnimationConstraint` behave differently in Roblox than in the viewer | Accept both kinds of joint, write `Transform` only; first item on the Studio checklist |
| Costumes made of parts cost frames with 20 people | 25 to 45 parts, 8 beyond 80 studs |
| Domain worlds built in 1.25 s hitch on phones | A few parts per frame, ready-made pieces parked and reused |
| Sound ids nobody has heard | Names in `client/Sound/Library`, pick by ear in Studio |
| Too many rules for beginners | Rookie Coach first, one line at a time, no wall of text |
| The movement check hits honest players | FEEL.md, section 10; false alarms are worse than cheaters |
| A real person feels hurt or a company objects | guardrails.md; when in doubt take it out |
