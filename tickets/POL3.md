---
id: POL3
title: Caretaker bubble readable at normal zoom; a new park is not called "Pocket Zoo"
status: done
deps: 
area: ui
parent: 0.7
human: false
owner: worker-POL3
since: 2026-11-27T19:15:58
---
## Goal
In shots/ONB2-1.png the caretaker speech bubble text is too small to read at the default zoom: make bubbles readable (size or
screen-space text). A new run-down park shows "Pocket Zoo" until goal 1: use a neutral default ("Pocket Park").
## Acceptance
Shot of goal 1 with a readable bubble and the neutral name. `./gd check` ok. CHANGELOG Fixed line.

> **review 2026-11-27T19:13:23:** Bubbles: WalkerView.Bubble (scripts/walker_view.gd) now draws at a fixed screen size (15px Nunito, counter-scaled by the canvas zoom like PinView), z 1501 so pins never cover it, and the body leans left of its tail so the caretaker's bubble no longer hides the gate pin it tells you to click. Name: default 'Pocket Zoo' -> 'Pocket Park' in hud.gd and net.gd (+ tests test_hud/test_identity). CHANGELOG Fixed line. ./gd check: all ok. Shot: GOAL=1 ./gd shot shots/POL3.png 2 res://tests/show_goals.gd shows 'Pocket Park' in the HUD and a readable three-line caretaker bubble left of the visible gate pin. Not verified: the look while zooming in/out live (screen-size by design); the left lean assumes the speaker stands left of the thing it points at, so player chat bubbles also lean left (guess: fine). Old saves that stored 'Pocket Zoo' keep that name (not migrated, on purpose).
