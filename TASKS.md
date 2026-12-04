# TASKS

Build of docs/mvp.md milestones 1-3 (GothamChess + training dummy + practice arena).

## Setup
- [x] Install toolchain (Rojo, Lune, luau-lsp) under /home/ubuntu/side/tools
- [x] Rojo project, single Config module, check script (tests + analysis + build)

## Milestone 1: combat foundation
- [x] Pure modules: frames, move timeline (hitstop pauses), fighter state, cooldowns, combo chain, dash rules,
      guard/parry, hit resolver, lag-comp history, scaled clock, cutscene rules, combo meter
- [x] Lune tests: chain windows, i-frame windows, perfect-dodge last-4-frames rule, dash shared cooldown,
      guard break, parry window, move-data anti-abuse rules
- [x] Code-generated keyframe animations timed from frame data + override slots
- [x] Server: fighters, registry, move runner, hit service, hitboxes with lag compensation, projectiles,
      ragdoll/knockback/hitstop, cutscene service, arena, player setup
- [x] Movement, 4-hit M1 combo, side/back/front dash with i-frames, block, parry, guard break, hitstun,
      hitstop, knockback, ragdoll, wake-up i-frames, Brilliant-dodge slow-mo
- [x] Client: input, prediction, animation driver, afterimage i-frame tell, shake, sparks, sounds, annotations
- [x] Training dummy: all 6 behaviour modes, HP bar, damage numbers, combo counter, DPS
- [x] Debug overlay: frame-data bar with i-frames, hitbox/hurtbox visualiser, slow-motion toggle, reset
- [x] Commit + push milestone 1

## Milestone 2: Gotham's kit
- [x] Passive: Internet's Chess Teacher (third-repeat tell)
- [x] THE ROOOOK! (HP cost, projectile, refund on hit, blunder on miss, camera beat)
- [x] En Passant (diagonal sidestep, i-frames, capture counter + cutscene)
- [x] Knight Fork (L leap, 2-target AoE stun, forked lightning)
- [x] Annotation pop-ups wired for every case (!!, !, ?!, ?, ??)
- [x] Tests: passive trigger, Rook cost/refund
- [x] Commit + push milestone 2

## Milestone 3: domain
- [ ] Guess the Elo: cast cutscene, stream overlay, ratings, per-second cap, damage tiers, whiff drops
- [ ] 300 finisher cutscene
- [ ] Tests: Elo drops, per-second cap, damage tiers
- [ ] Commit + push milestone 3

## Wrap-up
- [ ] README "How to run it in Studio"
- [ ] Final checks, final push, GOTHAM_DONE.md
