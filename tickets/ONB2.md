---
id: ONB2
title: Goal card and the caretaker
status: done
deps: NEU1
area: onboarding
parent: 0.7
human: false
owner: worker-ONB2
since: 2026-11-27T18:57:47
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

> **review 2026-11-27T18:53:14:** Built the first-start goals, the goal card and the caretaker. FILES: scripts/goals.gd (new, pure: LIST of 6 goals with reward + caretaker line, done(i,map,sim), check() pays once and advances, choose(theme) = Buildings.use + saved direction, skip(sim) marks all done AND opens the park, state()/Goals.of() for the save; a save without 'goals' loads all done), scripts/goal_card.gd (new: STONE card under the park name with 'Goal n of 6', goal text, BUTTER reward chip, Skip link, MOSS 'Open the gate' button at goal 4 -> sim.open_park(); at goal 6 a centred CREAM picker with the 5 packs, each a drawn BuildingView + name), main.gd (goals wired: checked each frame at home, saved as d['goals'], identity opens titled 'Name your park' after goal 1 instead of on first launch (also on Skip if no nick yet), caretaker line every 20 s, farewell then the caretaker and card go), scripts/walker_view.gd (keeper: a CLAY character bean tagged 'Caretaker' 2 cells beside the gate, bubbles via WalkerView.say), scripts/hud.gd (goal_card slot under the name panel), scripts/identity_card.gd (open() takes a title), scripts/park_sim.gd (removed ONB1's auto-open: only the button or Skip opens now; test_first_start updated), tests/test_goals.gd, tests/show_goals.gd, CHANGELOG. CHECK: ./gd check 46 ok, no failures. SHOTS (GOAL=n ./gd shot shots/ONB2-n.png 2 res://tests/show_goals.gd): goal 1 card + caretaker bubble beside the gate (clear of the Repair pin); goal 4 card with the Open the gate button; goal 6 direction picker (Zoo gate, Ferris wheel, Main stage, Food truck, Big screen) with the caretaker bubble visible above it. CARETAKER LINES: 1 'Oh, hello! The gate's seen better days. Click its pin and fix it up?' 2 'Lovely! Now fill the holes in the path, so guests can reach the pond.' 3 'Guests get peckish. A snack stand beside the path would do nicely.' 4 'All tidy, I think. Shall we open the gate?' 5 'Here they come! A tree by the path makes a stroll sweeter. Press C to see the charm.' 6 'This park could become anything. What do you dream of?' end 'It's yours now.' REWARDS (guesses): $50, 10 XP, $60, 20 XP, $50, 30 XP. NOT VERIFIED: clicking through by mouse, the real F9 flow end to end, the farewell bubble timing (shots stop before it). GUESSES: goal 2 = any attraction/shop reachable from the gate; goal 3 = a finished shop on a path (not a site); goal 5 accepts any decor (bench too) beside a path; zoo is pictured by its gate (habitats aren't BuildingViews); Skip keeps the neutral theme (T still cycles) and opens the park, otherwise a skipped park could never open; goals complete strictly in order; the caretaker leaves after the farewell line. Visit-button gating is left to ONB3.
