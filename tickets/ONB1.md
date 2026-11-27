---
id: ONB1
title: Run-down start: wrecked gate, path gaps, gate closed until opened
status: done
deps: ONB
area: onboarding
parent: 0.7
human: false
owner: worker-ONB1
since: 2026-11-27T18:05:06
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

> **review 2026-11-27T14:35:40:** Built the run-down start. A new real-game park (save_path set: no save, or F9) now runs main._seed(false): the SEED layout without shops or habitat, path gaps at x=6,7,8 on y=11 (SEED_GAPS), the gate wrecked with closed[gate]=ParkSim.UNTIL_REPAIRED (1<<30, so it never reopens on its own; new_day keeps it), and sim.open=false. Tests and shots still get the full seed (_seed(true)) unless they set main.run_down=true. ParkSim: new open flag, open_park(); a closed park spawns no one, send() drops and send_paid() refuses; main.advance sends no bot groups while closed. Until ONB2 adds the button, step() opens the park once the gate is not wrecked and has a reachable target (_targets non-empty: here the pond, after the gap is filled). SaveGame stores open and the wait-for-repair wrecks; saves without them load open. repair_cost now uses the map's building, not just targets (the gate was free to repair before; now $25). The info card says 'Wrecked. Needs a repair' instead of a huge countdown. Files: main.gd, scripts/park_sim.gd, scripts/save_game.gd, scripts/info_card.gd, tests/test_first_start.gd, tests/show_first_start.gd, CHANGELOG.md. ./gd check: 42 ok, no failures. Shot (./gd shot shots/ONB1.png 2 res://tests/show_first_start.gd): wrecked gate with its coral Repair pin, one path tile, a 3-tile gap, then the path to the pond; shed, trees, $500, 0 guests, no shops or habitat. Not verified: clicking the pin and pressing Repair by hand (mouse); the real F9 flow end to end (it reloads the scene with the save deleted, so save_path is set and it should take the run-down branch). Guesses: 'connected' means at least one reachable attraction or shop; 3 gaps at x=6-8 (path stays next to the gate); timed hooligan wrecks still are not saved.
