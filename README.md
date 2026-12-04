# Chess Shenanigans (working title)

A Roblox battlegrounds game in the style of *Jujutsu Shenanigans*, but the roster is chess personalities. Each character's moveset is mapped onto a Jujutsu Kaisen archetype, so anime players can pick up the controls without learning anything new. Every move is named after something the person is actually known for.

## Core design rule

**Copy the control feel, change the flavour.** Anime players learn a character by archetype (brawler, summoner, zoner, assassin) and by where the inputs sit. Each character keeps the input layout and the feel of each move from its anime counterpart. Only the names, visuals and voice lines change. If the controls drift away from the archetype, the game stops feeling intuitive.

Every move needs **lore**, not trivia. A move should tell the story of a real moment, not just reference a fact.

## Launch roster

| Character | Anime base | Role | File |
|---|---|---|---|
| GothamChess (Levy Rozman) | Yuji Itadori | Beginner-friendly brawler | [gotham.md](characters/gotham.md) |
| Witty Alien (Volen Dyulgerov) | Megumi Fushiguro | Summoner, comeback character | [witty-alien.md](characters/witty-alien.md) |
| Magnus Carlsen | Ryomen Sukuna | Final boss, attrition | [magnus.md](characters/magnus.md) |
| Hikaru Nakamura | Satoru Gojo | Speed, highest skill ceiling | [hikaru.md](characters/hikaru.md) |
| Bobby Fischer | Toji Fushiguro | Rule-breaking assassin, anti-domain | [fischer.md](characters/fischer.md) |
| Hans Niemann | Kinji Hakari | Villain, RNG/jackpot | [niemann.md](characters/niemann.md) |

## Roster lore links

- **Gotham vs Magnus/Hikaru:** the underdog teacher (Yuji) looking up at the real monsters.
- **Witty summons "BIG MAGNUS":** Megumi's Mahoraga summon is a giant Magnus. Megumi's body hosting Sukuna in the anime mirrors this.
- **Hikaru vs Magnus:** Gojo vs Sukuna, the anime's biggest fight, matches the biggest rivalry in chess.
- **Fischer is Megumi's dad's archetype:** Toji sits in the same lore as Witty.
- **Double Bongcloud:** Magnus and Hikaru both have Bongcloud. If both use it at the same moment, a special clash cutscene triggers (based on the real 2021 game).

## Kit structure (every character)

Combat systems v2 ([docs/combat-systems.md](docs/combat-systems.md)) sets the layout:

- 1 passive (some characters have 2)
- Skills on **1-4** (one of them can be a counter)
- A special on **R** (Gotham: Takeback)
- An awakening on **G**, unlocked when your Eval bar reaches "M1"; the domain lives inside the awakening
  (press G again while awakened). Fischer's ultimate replaces the domain.
- Shared by everyone: M1 string (with air versions), block/parry, dashes (forward dash ends in an attack),
  ragdoll escape paid with your chess clock, one HP scale (100 HP, skills 8-20 damage)

## Open questions

See [docs/open-questions.md](docs/open-questions.md).

## How to run it in Studio

The playable slice (GothamChess with combat systems v2, two practice dummies, a practice arena) is ready to open.

**Quick way (no tools needed)**
1. Get the latest `ChessShenanigans.rbxl` from this repo (on GitHub: click the file, then "Download raw file").
2. Double-click it, or in Roblox Studio use File > Open from File and pick it.
3. Press **Play** (F5). You spawn as GothamChess on a chessboard arena with two dummies in front of you: the
   **Training dummy** (left, takes hits; the M menu changes what it does) and the **Sparring dummy** (right; walk
   up and hold **E** to make it fight back, hold E again to stop).

**Live-sync way (for when Claude keeps changing the code)**
1. Install the Rojo plugin in Studio (Plugins tab > search "Rojo" in the Creator Store).
2. On a computer with the repo, run `rojo serve` in the repo folder.
3. In Studio, open the Rojo plugin and click **Connect**. Changes now appear in Studio automatically.

**Controls**
| Key | Action |
|---|---|
| Left click | M1 combo (hold to keep chaining, 4 hits). In the air: rising = uppercut, falling = downslam |
| F | Block (hold). Tap it just before a hit lands to parry |
| Q | Dash. Q alone or Q+W = front dash (ends in a strike; if it's blocked you're open), Q+A / Q+D = side dash, Q+S = back dash |
| Q+A / Q+D while knocked down | Ragdoll escape: costs 6 s of your chess clock (refused below 6 s, or on an "unescapable" knockdown) |
| 1 | THE ROOOOK! (aim with the camera) |
| 2 | En Passant (A/D picks the side) |
| 3 | Knight Fork (A/D picks the side of the L); puts whoever it hits in Zugzwang (no blocking for 2 s) |
| 4 | Counter-Gambit: a 0.6 s counter stance. A melee hit in that window is countered and Gotham hits back |
| R | Takeback: cancel your current M1 or skill during its wind-up; the skill stays off cooldown |
| G | Awaken when your Eval bar shows "M1" (fill it by dealing damage). While awakened, G again opens Guess the Elo |
| M | Dummy menu (training dummy modes, sparring difficulty, reset, developer tools) |
| E (hold) | Start / stop the sparring dummy (gamepad: X, touch: tap and hold the prompt) |
| P | Frame-data bar on/off |

Every number (damage, frames, cooldowns, ratings) lives in one file: `src/shared/Config.luau`
(in Studio: ReplicatedStorage > Shared > Config). Change a number there and press Play again. If you use
live sync, change it in the repo file instead (Rojo overwrites edits made inside Studio).

## Content guardrails

See [docs/guardrails.md](docs/guardrails.md). Read this before adding any new character or move.

## Next step

The playable MVP (**Gotham only, one arena, a training dummy and a sparring dummy**) is built, with combat
systems v2 on top (chess clock, Eval bar + awakening, counters, Takeback, Zugzwang, checkmate finishers); see
"How to run it in Studio" above. Full spec (i-frames, cutscenes, effects, dummy tools, milestones) in [docs/mvp.md](docs/mvp.md). Build prompt for Claude Code: [docs/prompts/build-gotham.md](docs/prompts/build-gotham.md).
