# Chess Shenanigans (working title)

A Roblox battlegrounds game: anime fighting with chess personalities, on a table where a chess set has come to life. Six characters, free roam, duels, shift lock, domains with full cutscenes.

**Core rule: copy the control feel, change the flavour.** Each character follows a type that anime players already know (brawler, summoner, untouchable speedster, final boss, assassin without powers, gambler). Buttons sit where they expect them. Names, pictures and jokes come from chess. Every move
tells something the person is really known for.

| Character | Role | Difficulty |
|---|---|---|
| [Rookie Coach](docs/v3/characters/gotham.md) | Brawler | 1 of 5 |
| [Bored King](docs/v3/characters/magnus.md) | Boss | 2 |
| [Knight Visitor](docs/v3/characters/witty.md) | Summoner | 3 |
| [Wild Card](docs/v3/characters/niemann.md) | Showman | 3 |
| [Cold Warrior](docs/v3/characters/fischer.md) | Assassin | 4 |
| [Quick Draw](docs/v3/characters/hikaru.md) | Speed | 5 |

## Where things stand

Version 3 is a new start. This branch holds the complete design, all numbers of all six characters, the tested rules and the frame of the code; the parts that move, hit and look good are being built on it. **Pressing Play here shows a bare floor and a body that can't fight yet.**
The last playable version (one character, two dummies) is `ChessShenanigans.rbxl` on the branch `main`.

## Opening it in Roblox Studio

1. On GitHub, click `ChessShenanigans.rbxl`, then "Download raw file".
2. Double-click the file, or in Studio: File, Open from File.
3. Press **Play** (F5).

## Controls

| | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Punch (hold) | Left click | R2 | Big button |
| Block; just before a hit: parry | F | L2 | Button |
| Dash; when knocked down: escape | Q | B | Button |
| Skills | 1 2 3 4 | X, Y, L1, R1 | Buttons |
| Special | R | D-pad up | Button |
| Awaken, then domain | G | D-pad down | Button when ready |
| Shift lock | Left Shift | R3 | Button |
| Change character | C | In the menu | In the menu |
| Emotes, menu, players | B, M, Tab | D-pad right, D-pad left, in the menu | Buttons |

## For people who write code

- Work happens on the branch `v3/main`; who builds what, on which branch: [PLAN.md](docs/v3/PLAN.md).
- Design: [docs/v3](docs/v3/README.md). Start with [ARCHITECTURE.md](docs/v3/ARCHITECTURE.md) and [PLAN.md](docs/v3/PLAN.md).
- Content rules, before adding anything: [docs/guardrails.md](docs/guardrails.md).
- All checks: `scripts/check.sh` (needs lune, luau-lsp, stylua, rojo).
- Numbers: `src/shared/Config/` and `src/shared/Characters/`.
- Other people's code and its licences: [THIRD_PARTY.md](THIRD_PARTY.md).
