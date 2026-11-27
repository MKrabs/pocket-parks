---
id: ONB1
title: Run-down start: wrecked gate, path gaps, gate closed until opened
status: doing
deps: ONB
area: onboarding
parent: 0.7
human: false
owner: worker-ONB1
since: 2026-11-27T14:30:53
---
## Goal
`docs/design/game.md` → "First start", the run-down start. A new park (no save, or F9) starts from today's `SEED` layout in
`main.gd` with the gate wrecked (the existing wrecked state and pin, repairable from the pin), 2-3 path tiles missing between
the gate and the rest, no snack stands, no habitat. The park is **closed**: ParkSim spawns no guests (and bots send nothing)
until it's opened. Opening is a new pure call (e.g. `sim.open_park()`), saved with the park; a later ticket (ONB2) wires the
button, so for now a closed park also opens once the gate is repaired and connected. Existing saves load as open parks.
Shots, tests and bot parks that rely on the finished seed keep it (e.g. a `_seed(full)` switch), so `./gd check` stays green.
## Acceptance
`tests/test_first_start.gd`: a new start has a wrecked gate, the gaps and no shops; a closed park gets no guests over a day;
open_park lets them in; an old save loads open. Shot of the run-down start. `./gd check` ok. CHANGELOG line.
