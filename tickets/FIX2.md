---
id: FIX2
title: Panels own the mouse: no map zoom or hover tooltips through cards and bars
status: done
deps: 
area: ui
parent: 0.7
human: false
owner: worker-FIX2
since: 2026-11-27T18:43:43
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

> **review 2026-11-27T18:10:11:** Root fix: whenever get_viewport().gui_get_hovered_control() is non-null (any visible HUD/card/bar Control that takes the mouse), the world ignores the mouse. 4 one-line guards: iso_camera.gd _unhandled_input skips wheel/gesture zoom+pan (a middle-drag started on the map keeps going); grid_view.gd _process sets hovered=NONE, which also stops cell clicks and clears the ghost/tile hover as soon as the mouse enters a panel; main.gd _hover treats the mouse as not free, so no lift highlight and the tooltip clears; pin_view.gd gets no pin hover/click under a panel. New tests/test_panel_input.gd loads main, opens a building card, pushes mouse motion and wheel events: hovered control over the card, grid.hovered == NONE, zoom unchanged; off the card the wheel still zooms. I checked that it fails without the fix (zoom assert fails without the camera guard, grid assert fails without the grid guard). Headless quirk: pushed events move the GUI hover but not the window mouse position, so the test parks the island under that fixed point, and push positions go through root.get_final_transform() (64x64 headless window). ./gd check: all ok. CHANGELOG Fixed line added. Not verifiable in a shot (input only, so no shot taken); the real-mouse feel of scrolling a card to its end is unverified. Guesses: full-screen Controls are all MOUSE_FILTER_IGNORE, so they don't block the map (I checked cloud_transition's title). I didn't test the tooltip clear directly because no building sits under the headless mouse point.
