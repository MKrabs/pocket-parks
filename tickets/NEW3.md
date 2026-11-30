---
id: NEW3
title: Money never goes below zero
status: todo
deps: 
area: sim
parent: ch1
human: false
owner: 
since: 
---
## Goal
From GATE7 bug 12: after building early, a new day takes money to −20 € (wages). With no money and a closed or empty
park this can soft-lock a new player.
**Default (owner took defaults 2026-11-30):** money never goes below 0. Wages are paid up to what's there; the rest is
forgiven (no debt). The same for any other cost that's taken without asking (fines on your park, wrongful fines).
When wages couldn't be paid in full, the caretaker (or the end-of-day card) says so once that day, in one short line.
Buying (build, upgrade, hire) already refuses when you're too poor; keep it that way.

## Acceptance
- A sim test: a park with $5 and staff runs a day; money ends at 0, not negative. Same for a fine.
- The end-of-day card / caretaker line shows when wages were short (screenshot).

## Guesses allowed
Where the clamp lives (one place all deductions go through is best). Line wording.
