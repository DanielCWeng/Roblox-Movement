# Combat systems v2: matching Jujutsu Shenanigans

Decided after researching how Jujutsu Shenanigans (JJS) plays. These rules sit on top of docs/mvp.md and override it where they conflict.

## Adopt (core controls players already know)

1. **Kit layout:** 4 skills (keys 1–4), an R special, and G for awakening. The domain lives inside the awakening, not on its own key.
2. **Ragdoll escape.** A side dash escapes an ordinary knockdown, but only when the escape resource is ready (see "Clock" below). Some knockdowns and moves will be marked unescapable.
3. **M1 air versions.** Hit 4 knocks down on the ground, becomes an uppercut while jumping, and a downslam while falling.
4. **The forward dash ends in an attack.** If it's blocked, the dasher is open to a punish.
5. **Counters hit back.** About a 0.6s window, and the cooldown resets when the counter lands.
6. **Awakening meter.** Fills from damage dealt. A domain has a 1.25s wind-up and is cancelled if the caster is hit during it.
7. **One HP scale:** characters around 100 HP, skills roughly 8–20 damage. Rescale every damage number and the dummies to match.

## Don't copy (for now)

- Domain clashes (add once a second character has a domain).
- Instant-kill finishers or lethal domains.
- The full status-effect list (poison, concussion, damage reduction).
- Wall jumps, low-HP mobility loss, throwable map objects.
- Very long cooldowns (120s domains, 60s awakenings). Shorten them for 1v1s and testing.
- Keep what this game already does better: the parry window, frame data and the Brilliant perfect dodge.

## Chess-only additions

- **Clock (replaces the evasive bar).** Each fighter has a chess clock. A ragdoll escape spends time; landing hits adds time back (an increment). Low time triggers a ticking sound and faster music (a "time scramble").
- **Eval bar (the awakening meter).** It swings with the fight. When it reaches "M1" (mate in one), G awakens.
- **Takeback (Gotham's R special).** Cancels the wind-up of an M1 or skill with no end lag and keeps that skill off cooldown. Short cooldown, costs a sliver of Eval.
- **Touch-move (rule).** Once a skill's wind-up starts it's committed, unless you spend Takeback.
- **Zugzwang (the one status effect).** For 2 seconds the target can't block, so they have to act.
- **Checkmate finishers.** A KO plays a short king-topple; a double KO shows "Stalemate".
- **Easter egg: "En passant is forced."** If En Passant could have captured and wasn't used, a "?" pops up.
