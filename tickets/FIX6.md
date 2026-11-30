---
id: FIX6
title: Janitors bunch up and walk together; 10 janitors don't keep the park clean
status: doing
deps: 
area: sim
parent: fixes
human: false
owner: worker-FIX6
since: 2026-11-30T18:22:12
---
## Goal
From the owner's playtest (GATE7 bug 11): after a while all janitors walk together as one group, and with about 10
janitors the park still isn't clean. Find the cause in the sim (likely they all pick the same dirtiest tile / target),
and spread them out.

## Acceptance
- A test in the sim: N janitors in a dirty park end up working different areas, and dirt goes down faster with more
  janitors.
- A show script where you can watch them spread.

## Guesses allowed
How targets are split (nearest dirty tile not already claimed, zones, ...). Pick the simplest that passes.
