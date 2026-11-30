---
id: FIX5
title: Small fixes: caretaker still talks about the broken gate, builder shed lists Carpenter twice
status: doing
deps: 
area: ui
parent: fixes
human: false
owner: worker-FIX5
since: 2026-11-30T18:22:10
---
## Goal
From the owner's playtest (GATE7 bugs 2, 10).
1. After the gate is repaired, the caretaker still says the gate "has seen better days". The keeper line must follow
   the current ch. 1 step (TREE13 noted line 1 lags until the next claim).
2. The builder shed shows "Carpenter" and "Carpenter Lv 2" as separate rows. One row per specialty, with its level.

## Acceptance
A test for the caretaker line per step (tests/test_goals.gd), a shot of the shed card.
