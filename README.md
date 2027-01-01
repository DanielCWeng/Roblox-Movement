# Chess Shenanigans (working title)

A Roblox battlegrounds game: anime fighting with chess personalities, on a table where a chess set has come to life. A cast of chess personalities to pick from, free roam, duels, shift lock, domains with full cutscenes.

**Core rule: copy the control feel, change the flavour.** Each character follows a type that anime players already know (brawler, summoner, untouchable speedster, final boss, assassin without powers, gambler). Buttons sit where they expect them. Names, pictures and jokes come from chess. Every move
tells something the person is really known for.

| Character | Role | Difficulty |
|---|---|---|
| [Rookie Coach](docs/v3/characters/gotham.md) | Brawler | 1 of 5 |
| [Cow and Company](docs/v3/characters/anna.md) | Rider | 1 |
| [Bored King](docs/v3/characters/magnus.md) | Boss | 2 |
| [Knight Visitor](docs/v3/characters/witty.md) | Summoner | 3 |
| [Wild Card](docs/v3/characters/niemann.md) | Showman | 3 |
| [Cold Warrior](docs/v3/characters/fischer.md) | Assassin | 4 |
| [Crown Taker](docs/v3/characters/polgar.md) | Attacker | 4 |
| [Night Magician](docs/v3/characters/tal.md) | Trickster | 4 |
| [Quiet Prodigy](docs/v3/characters/gukesh.md) | Calculator | 4 |
| [Queen Sisters](docs/v3/characters/botez.md) | Tag team | 4 |
| [The Pigeon](docs/v3/characters/pigeon.md) | Nuisance | 2 |
| [Quick Draw](docs/v3/characters/hikaru.md) | Speed | 5 |

## Playing it in Roblox Studio

1. On GitHub, open the branch `v3/main`, click `ChessShenanigans.rbxl`, then "Download raw file".
2. Double-click the file, or in Studio: File, Open from File.
3. Press **Play** (F5). The title appears; any key or click goes on.
4. The first time you choose who you want to play. One press chooses, one more begins, and a lesson of about a minute shows you that character by doing. You can skip it, step by step or as a whole.

You then stand in a town on a chess table. A lone king on the Board lets you hit it, more dummies stand in the training bays, and if you are alone two sparring partners come out who hit back, gently at first and harder the more often you win.
**With several players:** in Studio, tab Test, choose "Local Server" and 2 players, then Start. Each window is one player.
**Progress is only saved in a published game** with "Enable Studio Access to API Services" switched on. Without it everything works, but starts from zero each time.

**What is new** since the last draft: [CHANGELOG.md](CHANGELOG.md).
**What to try and to judge** in twenty-five minutes: [docs/STUDIO_CHECKLIST.md](docs/STUDIO_CHECKLIST.md).

## Controls

| | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Walk; run by keeping on | W A S D | Left stick | Left thumb |
| Jump; once more in the air | Space | A | Button |
| Punch (hold) | Left click | RT | Big button |
| Block; just before a hit: parry | F | LT | Button |
| Dash; when knocked down: escape | Q | B | Button |
| Skills | 1 2 3 4 | X, Y, LB, RB | Buttons |
| Special | R | D-pad up | Button |
| Awaken, then domain | G | D-pad down | Button when ready |
| Shift lock | Left Shift (or Ctrl: settings) | Press the right stick | Button |
| Use, pick up | E | Press the left stick | Tap the card |
| Change character | C | In the menu | In the menu |
| Emotes, menu, players | B, M, Tab | D-pad right, D-pad left, in the menu | Buttons |

## For people who write code

- Work happens on the branch `v3/main`. Where to look for what: [PLAN.md](docs/v3/PLAN.md).
- Design: [docs/v3](docs/v3/README.md). Start with [ARCHITECTURE.md](docs/v3/ARCHITECTURE.md).
- Content rules, before adding anything: [docs/guardrails.md](docs/guardrails.md).
- All checks: `scripts/check.sh` (needs lune, luau-lsp, stylua, rojo).
- Numbers: `src/shared/Config/` and `src/shared/Characters/`.
- Other people's code and its licences: [THIRD_PARTY.md](THIRD_PARTY.md).
