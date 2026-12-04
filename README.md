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

- 1 passive (some characters have 2)
- 3 skills
- 1 domain (Fischer's ultimate replaces this)
- 1 awakening where defined

## Open questions

See [docs/open-questions.md](docs/open-questions.md).

## Content guardrails

See [docs/guardrails.md](docs/guardrails.md). Read this before adding any new character or move.

## Next step

Build a playable MVP: **Gotham only, one arena, a training dummy.** Full spec (i-frames, cutscenes, effects, dummy tools, milestones) in [docs/mvp.md](docs/mvp.md). Build prompt for Claude Code: [docs/prompts/build-gotham.md](docs/prompts/build-gotham.md).
