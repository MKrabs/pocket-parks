---
id: ONB2
title: Goal card and the caretaker
status: doing
deps: NEU1
area: onboarding
parent: 0.7
human: false
owner: worker-ONB2
since: 2026-11-27T18:43:59
---
## Goal
`docs/design/game.md` → "First start", the caretaker and the 6 goals. Goal 6 is *Choose your direction*: a small card
with the 5 theme packs (name + one drawn building each); picking one calls `Buildings.use(id)` once and is saved. Pure logic in a new `scripts/goals.gd` (no nodes):
the goal list, `done(map, sim)` checks per goal, the reward, and progress saved with the park. A small goal card under the
park name (HUD style, Palette colours, Nunito): current goal, reward, a Skip link. Goal 4 is an "Open the gate" button on the
card (calls ONB1's open). The caretaker is a bean standing by the gate (reuse the walker/avatar drawing) that says one line per
goal through the existing speech bubbles (`WalkerView.say`); lines may repeat every ~20 s while a goal waits. After goal 1 the
identity card opens titled "Name your park" instead of on first launch (pre-fill the nick from the login and a colour, as now).
When the goals are done (or skipped): "It's yours now.", the card hides for good.
## Acceptance
`tests/test_goals.gd`: each goal completes from map/sim state, rewards pay once, goal 6 switches the theme and keeps the built park, skip marks all done, progress survives a save
round trip. Shots: the goal card at goal 1 with the caretaker's bubble; the card at goal 4 with the Open button; the direction picker. `./gd check` ok.
CHANGELOG line. Write every caretaker line yourself, short and warm, and list them in the handoff.
