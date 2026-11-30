---
id: NEW1
title: Missions record what you do: hire a guard, strolls, guests, fines, visit, send
status: doing
deps: 
area: sim
parent: ch1
human: false
owner: worker-NEW1
since: 2026-11-30T22:51:56
---
## Goal
From GATE8 ("can't do the hire a guard mission") and GATE7 bug 5. Six tree missions can never be finished: their
quest kinds are in `ParkTree.FACTS`, but nothing in the game calls `tree.note()` for them. Only `book` (tree_screen.gd)
and `mood_day` (note_day) are wired. The tests call `note()` by hand, so they never noticed. Wire each one where it
happens in the game:
- `hired`: staff hired (`ParkSim.hire`), guards for "Hire a guard" (count guards, or hires: pick one and name it);
- `strolls`: lovely strolls in a day; `guests_day`: guests in a day (at the day's end, like note_day);
- `fines`: fines collected (running total);
- `visited`: a park visited, **bot parks count** (Visit a park is meant to be doable alone; bot parks are already on offer);
- `sent`: guests sent into another park (running total; bot parks count).

## Acceptance
- A test per kind that drives the real game path (hire, run a day, fine, visit, send) and never calls `note()`
  itself, then checks the mission is claimable.
- The existing test_tree_model checks still pass.
- A `Demo:` show script, or a test-only handoff if there's nothing to see (say which).

## Guesses allowed
Where each call goes; whether `hired` counts guards only. "A thief you sent gets away" already works through `escaped()`:
check it and say so.
