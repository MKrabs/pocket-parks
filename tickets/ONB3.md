---
id: ONB3
title: Systems arrive over time: honest guests first, then bad actors, then Visit
status: review
deps: ONB2
area: onboarding
parent: 0.7
human: false
owner: worker-ONB3
since: 2026-11-27T19:01:49
---
## Goal
`docs/design/game.md` → "First start", systems over time. Bot friends send only honest guests until day 3 (in `main.gd`'s
`advance`). The first bad actor that strikes in your park makes the caretaker say "Some guests aren't who they seem. A guard
helps." (once). The Visit button stays hidden until the goals are done or skipped. Existing saves (goals done) behave as today.
## Acceptance
Tests: no bad actors before day 3 in a new park, mixed groups after; the caretaker line fires once; Visit hidden/shown by goal
state. Shot: the HUD before and after the goals are done. `./gd check` ok. CHANGELOG line.

> **review 2026-11-27T19:01:49:** Built: Goals gets fresh (true only for a new run-down park, saved; old saves and the finished test park are false) and warned (saved), plus honest_only(day) = fresh and day < 3 (ACTORS_DAY). main.gd advance() sends no actors while honest_only(hud.day); the first new sim event (any crime) in a fresh park makes the caretaker reappear by the gate and say 'Some guests aren't who they seem. A guard helps.' once (new _keeper_says helper, also used by the farewell; he leaves after the bubble if goals are done). hud.visit.visible = goals.finished(), set at ready and on every goal change (incl. Skip). Files: scripts/goals.gd, main.gd, tests/test_systems_over_time.gd, CHANGELOG.md. ./gd check: 47 ok, nothing else. Test covers: no actors over days 1-2 after Skip, actors on day 3, warning fires once and persists, Visit hidden/shown, old saves and full park unchanged. Shots: shots/ONB3-before.png (goal 1, no Visit button) and shots/ONB3-after.png (finished park, Visit bottom-right). Could not verify: how the warning bubble looks during real play (test injects the event). Guesses: day counts from hud.day (the day shown); any sim event counts as 'a bad actor strikes'; the caretaker returns just for that line even though he left after goal 6.
