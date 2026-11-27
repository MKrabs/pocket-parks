---
id: ONB3
title: Systems arrive over time: honest guests first, then bad actors, then Visit
status: doing
deps: ONB2
area: onboarding
parent: 0.7
human: false
owner: worker-ONB3
since: 2026-11-27T18:57:49
---
## Goal
`docs/design/game.md` → "First start", systems over time. Bot friends send only honest guests until day 3 (in `main.gd`'s
`advance`). The first bad actor that strikes in your park makes the caretaker say "Some guests aren't who they seem. A guard
helps." (once). The Visit button stays hidden until the goals are done or skipped. Existing saves (goals done) behave as today.
## Acceptance
Tests: no bad actors before day 3 in a new park, mixed groups after; the caretaker line fires once; Visit hidden/shown by goal
state. Shot: the HUD before and after the goals are done. `./gd check` ok. CHANGELOG line.
