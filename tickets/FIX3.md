---
id: FIX3
title: Clicks: UI owns the mouse everywhere, clicking outside closes cards and popups, no dead buttons
status: done
deps: 
area: ui
parent: fixes
human: false
owner: worker-FIX3
since: 2026-11-30T20:02:03
---
## Goal
From the owner's playtest (GATE7 bugs 1 and 6).
- With a card, menu or popup open, clicks fall through to the map: plots and buildings react under it.
- The park-name popup can't be closed by clicking outside it.
- Buttons sometimes don't react (claim, Open the gate, ...). The pin bar rebuilding its rows every second was one
  cause (fixed in GATE7 with queue_free); find any other: something rebuilding or re-popping a card while the mouse
  is down, a Motion.pop scale under the cursor, an invisible control on top.

## Acceptance
- One shared rule (a helper in the existing HUD code, not a new framework): a click outside an open card or popup
  closes it, and that click doesn't also act on the map. Applies to the tree card, pin card, info card, park name.
- Nothing under an open UI element reacts to clicks or hover.
- Named cause for the dead clicks, with a test that would have caught it if it's logic.

## Guesses allowed
Which panels count as "modal" (closes on outside click) vs. always-on bars (build bar, HUD): bars stay, cards close.

> **review 2026-11-30T18:42:31:** Built: one shared helper, Hud.modal(card, close) in scripts/hud.gd. It puts a clear full-screen backdrop just behind a card while the card is visible. A left or right click on the backdrop closes the card and is consumed, so it never reaches the map. The backdrop is also the hovered control, so the grid, building lift, guest hover and pin hover all stay off around an open card. Wheel and middle-drag pass on: iso_camera skips its hovered-control check for the backdrop, so you can still zoom and pan around an open card. Applied to the info card (info_card.gd), the tree card and pin card (tree_screen.gd), the park-name card (identity_card.gd), and the HUD's What's new and F9 new-park cards. Left out: the end-of-day card (it has to be answered) and the level-up card (it pops by itself mid-play and would eat the next click). Bars and HUD stay clickable.
Dead clicks, named cause: TreeScreen._fill_card rebuilt every button on the card every second (the pin card's 1 s refresh in pin_mode, and refresh() while the tree is open). Buttons fire on release, so a press, then a rebuild, then the release landed on a freed button. That hits exactly Claim and Open the gate, roughly once per 10 clicks. Fix: _fill_card now rebuilds only when [card_id, card_info, confirm_drop, pin_mode, sim.open, pins] changed.
Tests: tests/test_panel_input.gd extended. It checks that the backdrop is hovered and nothing in the world is, that the wheel still zooms, and that a click outside closes the info card with no unhandled press reaching the world (a Spy node; the next click with no card does reach it). It also checks that outside clicks close the park-name card and the pin card, and that a refresh keeps the pin card's buttons while a real change (unpin) rebuilds them. I ran the mutation check: with the key compare disabled, the test fails with 'a refresh keeps the card's buttons'.
./gd check: all ok.
Screenshot shots/FIX3.png: the Snack Cart card is open on the right, and the backdrop is invisible as intended. Nothing else changed visually.
Not verified: real mouse feel. Clicking another building while a card is open now takes 2 clicks (close, then select), and likewise for another tree node while the tree card is open. That is what the rule asks for, but the owner should feel it. The Motion.pop scale under the cursor was not changed: I found no evidence that it loses clicks.
Guesses: the modal list above. Wheel zoom still works around a card. A right click outside also closes a card.
Side note: the worktree's ./tix crashes on the new tickets/BUNDLES.md (no id). I submitted with the main checkout's newer tix.
Frame: mean 0.66 ms, worst 1.23 ms (show_clicks)
Demo: ./gd demo res://tests/show_clicks.gd (opens on a Snack Cart card: click the map beside it and the card closes, with nothing selected or lifted. Then open the park name or the pin and click outside)

> **todo 2026-11-30T19:14:11:** Owner: building cards aren't attention-seeking like menus, so with a card open, 1 click on another building switches straight to it. Level-up closes on an outside click too. Notes: (1) Take Hud.modal off the info card. A click on another building selects it and the card switches. A click on empty ground closes the card and does nothing else. World hover can show around the building card. (2) Default, change it if the owner disagrees: the tree card behaves like the building card (1 click to another node). The pin card, park name, What's new, F9 and level-up stay modal. (3) Add Hud.modal to the level-up card. (4) CHANGELOG: move the two new lines from Added to Fixed. Keep the dead-click fix and its test as they are.

> **review 2026-11-30T19:27:31:** Reworked the click rule after the owner's notes. (1) The building card is no longer modal (Hud.modal removed in scripts/info_card.gd). Clicking another building switches the card in one click, and clicking empty ground closes it through the existing select_at -> card.close(), with nothing else happening. World hover shows around the card. (2) In the tree, the tree card is no longer modal either: Hud.modal's backdrop in scripts/tree_screen.gd now shows only while pin_mode is on (a second visibility_changed hook, and _back.hide() in open_in_tree). The existing _on_sky_click already switches to another node or closes the card on empty sky. Still modal: the pin card, park name, What's new and F9. (3) The level-up card is now modal (scripts/hud.gd). Its 'Nice' close is shared with the backdrop, so an outside click makes it vanish. (4) CHANGELOG: the two lines were already under Fixed (an earlier merge had moved them). I reworded the first one to the new rule. The dead-click fix and its test are unchanged.
Tests: tests/test_panel_input.gd. It checks that nothing is hovered off the building card. It checks the level-up card: backdrop hovered, no world hover, an outside click closes it, no unhandled press reaches the map, and the next click does. It still checks the park name and pin card closing on an outside click. It checks that the tree's own card has no backdrop. The refresh/rebuild dead-click checks are unchanged.
./gd check: all ok.
Screenshot shots/FIX3.png: the demo opens on the 'Repair the gate' pin card over the park, with an invisible backdrop. The card sits over the build bar, but that is the existing pin-card layout.
Not verified: real mouse feel of 1-click switching between buildings and between tree nodes. Guesses: right-click outside also closes the modal popups. A second click during level-up's vanish animation just replays the vanish. The worktree's ./tix still crashes on tickets/BUNDLES.md, so I submitted with the main checkout's tix.
Frame: mean 1.24 ms, worst 2.02 ms (show_clicks)
Demo: ./gd demo res://tests/show_clicks.gd (opens on the first goal's pin card: click the map beside it and it closes, with nothing selected. Then click a building, then another one: the card switches in one click, and a click on empty grass closes it)

> **owner 2026-11-30:** Approved. Modal (closes on any outside click, left or right): pin card, park name, What's new, F9, level-up. Building and tree cards are not modal: one click switches to another building or node.
