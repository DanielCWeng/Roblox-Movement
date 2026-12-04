# Working rules for this repo

This is a Roblox battlegrounds game (Luau). The design lives in README.md, characters/ and docs/. Read docs/guardrails.md before adding any content.

## Owner
Daniel isn't a programmer. He tests in Roblox Studio and reports what feels wrong. Anything he has to do should be a clear numbered step, not a code edit.

## When to keep going and when to stop
- Make progress on your own. Take the next step instead of announcing it, and keep TASKS.md updated.
- When a choice isn't covered by the docs, make a sensible call, log it in DECISIONS.md, and continue.
- Stop and ask only if (a) you hit a failure you can't explain or fix, or (b) an action is destructive or reaches outside this repo.

## Quality bar
- Combat rules live in pure Luau modules with Lune unit tests. Run them before saying anything is done.
- Every tunable number lives in config, not inline.
- Every hit gets hitstop and screen shake; every i-frame window shows the afterimage tell.
