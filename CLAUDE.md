# Working rules for this repo

This is a Roblox battlegrounds game (Luau). The design lives in docs/v3 (start with docs/v3/README.md). Read docs/guardrails.md before adding any content.

## Owner
Daniel isn't a programmer. He tests in Roblox Studio and reports what feels wrong. Anything he has to do should be a clear numbered step, not a code edit.

## When to keep going and when to stop
- Make progress on your own. Take the next step instead of announcing it.
- When a choice isn't covered by the docs, make a sensible call, write it into the page of docs/v3 it belongs to, and continue.
- Stop and ask only if (a) you hit a failure you can't explain or fix, or (b) an action is destructive or reaches outside this repo.

## Quality bar
- Combat rules live in pure Luau modules with Lune unit tests. Run scripts/check.sh before saying anything is done.
- Every tunable number lives in config or in a character's data file, not inline.
- One owner per thing: see docs/v3/ARCHITECTURE.md, section 3, and docs/v3/PLAN.md for who edits which file.
- Every hit gets hitstop and screen shake (tiny for punches); every i-frame window shows the afterimage tell.
- Look at what you make with tools/viewer. Never claim that something feels right unless a person has played it.
