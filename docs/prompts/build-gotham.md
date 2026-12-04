# Prompt: build GothamChess + training dummy

A ready-to-paste prompt for Claude Opus 5.5 in Claude Code, run from the root of this repo.

## How to use it

1. Open Claude Code in this repo (`CLAUDE.md` loads automatically and sets the working rules).
2. Set effort to **high** for this job. Opus 5.5 defaults to medium, which is fine for small fixes; a whole combat system is worth more thinking. Only go to xhigh if high clearly falls short.
3. Paste everything in the box below as **one message**. Don't split it into steps: Opus 5.5 does better when it gets the whole task and plans the steps itself.
4. When it finishes, read the **"What I need from you"** section of its summary first. That's your Studio test checklist.

### Why the prompt is written this way
- **No "you are an expert" or "think step by step" lines.** They don't help on this model; effort controls thinking.
- **A concrete definition of done**, so it doesn't stop early or call half-finished work complete.
- **It's told what it can't see:** it can't open Roblox Studio or watch animations, so the prompt gives it checks it *can* run itself.
- **One escalation rule**, so it only stops to ask when it's genuinely stuck.
- **Specific things to avoid are named**, rather than vague "make it good" language.

---

## The prompt

````
Build the first playable slice of the game described in this repo: GothamChess as a fully playable character, a training dummy, and a practice arena, in Roblox (Luau).

Read these first, they are the spec:
- README.md (core design rule: copy the control feel of the anime archetype, change only the flavour)
- characters/gotham.md (his kit and lore)
- docs/mvp.md (frame data, i-frames, hitstop, cutscene shot lists, domain rules, dummy tools, effects and sound guide, milestones)
- docs/guardrails.md (content rules; follow them)

Where the spec gives numbers, use them as starting values and put every one of them in a single tunable config module so I can adjust feel without touching logic. Where the spec is silent, make a sensible call, write it down in DECISIONS.md, and keep going.

## Context you can't get from the code
- I'm not a programmer. I will open this in Roblox Studio, press Play, and tell you what feels wrong. Write everything so I can test it without editing code.
- You cannot run Roblox Studio or see animations, effects or camera shots. Design around that (see "Checks you can run").
- The old movement code that used to be in this repo has been deleted on purpose. Don't restore it.

## Scope
Build docs/mvp.md milestones 1 to 3, in order:
1. Combat foundation: movement, 4-hit M1 combo, side/back/front dash with the i-frame windows from the spec, block, parry, guard break, hitstun, hitstop, knockback, ragdoll, wake-up i-frames, the "Brilliant dodge" perfect-dodge slow-mo, and the training dummy with every behaviour mode and the debug overlay (frame-data bar with i-frames highlighted, hitbox visualiser, slow-motion toggle, reset).
2. Gotham's kit: passive (Internet's Chess Teacher), THE ROOOOK!, En Passant (including the capture counter), Knight Fork, and the chess-annotation feedback pop-ups (!!, !, ?!, ?, ??).
3. Domain: Guess the Elo, with the cast cutscene, the rating rules and per-second cap, the damage tiers, and the 300 finisher cutscene.

Out of scope: other characters, matchmaking, progression, the awakening.

## Architecture requirements
- Set the project up with Rojo so the repo is the source of truth and syncs into Studio.
- Server-authoritative combat: the server owns hits, damage, i-frames and cooldowns; the client plays animations and effects immediately for responsiveness. Add lag compensation for hit checks, as described in the spec.
- Keep the combat rules (frame data, combo chaining, i-frame state, cooldowns, guard meter, Elo rating maths, damage tiers, passive repeat-tracking) in pure Luau modules that don't touch Roblox APIs, so they can be tested outside Studio. Keep the Roblox-specific glue thin.
- Build characters as data plus move modules, so adding the next character (Witty Alien, a summoner) means adding files, not rewriting the combat core.
- Author animations as code-generated keyframe sequences on the standard R15 rig, with timing that matches the frame data. Put them where I can swap in hand-made animations later without code changes.
- Cutscenes go through one shared camera/lock system that enforces the spec's rules (under 4 seconds, both players locked and invulnerable).
- Voice lines and sounds use clearly named placeholder slots. Never use a real person's voice.

## Avoid
- Floaty hits: every hit needs hitstop and screen shake at the tier in the spec.
- Invisible i-frames: every invulnerable window must show the afterimage tell.
- Magic numbers scattered through the code.
- Any content that breaks docs/guardrails.md.

## Checks you can run
- Use Lune to run unit tests on the pure combat modules: combo chain windows, i-frame windows (including the perfect-dodge last-4-frames rule), dash cooldown sharing, guard break, parry window, Elo drop amounts and the per-second cap, damage tiers, the passive's third-repeat trigger, the Rook HP cost and refund.
- Run static analysis (selene or luau-lsp) and fix every error.
- Make sure Rojo builds the place file without errors.

## Done means
- Every item in Scope exists and is reachable in play.
- All tests pass, static analysis is clean, and the Rojo build succeeds.
- TASKS.md shows every item checked off.
- README has a short "How to run it in Studio" section for a non-programmer.
- Your final summary ends with a section called "What I need from you": a numbered Studio test checklist that walks me through each dummy mode and each move, with what I should see and feel, and which config values to change if something feels off.

## Working rules
- Keep a TASKS.md checklist and update it as you go. Take the next step rather than announcing it.
- Only stop and ask me if you hit a failure you can't explain or fix. Otherwise, decide, log it in DECISIONS.md, and continue.
- Commit in logical chunks with clear messages.
````
