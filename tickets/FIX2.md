---
id: FIX2
title: Panels own the mouse: no map zoom or hover tooltips through cards and bars
status: doing
deps: 
area: ui
parent: 0.7
human: false
owner: worker-FIX2
since: 2026-11-27T18:04:12
---
## Goal
From the owner's GATE6 notes: scrolling a card (the habitat card) at its top or bottom end passes the wheel to the map and
zooms it; hovering a card or bar shows tooltips of the buildings behind it (Path, Snack Cart, Tree...). Fix it once at the root:
while the mouse is over any HUD/card/bar Control, the world gets no wheel, hover or click (e.g. check
`get_viewport().gui_get_hovered_control()` in the camera's and grid's input, or stop the events in the panels). Clear the world
hover when the mouse enters a panel.
## Acceptance
A test that a wheel event over an open card doesn't change the camera zoom, and the grid reports no hovered cell under a panel.
`./gd check` ok. CHANGELOG Fixed line. Not verifiable in a shot: say so.
