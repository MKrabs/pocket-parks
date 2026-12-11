---
id: TF1
title: Node card feels light: soft open, animated close and unpin, less empty; the Needs heading gets a better name
status: done
deps: 
area: ui
parent: tree
human: false
owner: worker-TF1
since: 2026-12-04T17:15:49
---
## Goal
From GATE7 → Tree feel: the node card "opens too pow, closes instantly, feels imposing and empty. Unpin needs an
animation." Plus the owner's NEW4 review note: "Needs" is a bad name for that section.
1. Opening: a softer entrance (shorter travel, less overshoot, or a fade and scale from the clicked node: your pick).
2. Closing (Esc, sky click, Close) animates out, mirroring the open; the map pan back follows it.
3. Unpin animates: the pin leaves the pin bar (shrinks or slides out) instead of vanishing; the card's Pin button shows
   the change.
4. Less imposing and empty: a narrower card or tighter vertical rhythm, so the content fills it. Keep the half-half
   layout from the design doc.
5. **Default:** rename "Needs" to "To do". Name the wording in the handoff; the owner decides at review.

## Acceptance
- Durations and curves sit in named consts at the top (owner tunes by feel), reusing `Motion` where it fits.
- A show script that opens a card, closes it, opens another, then pins and unpins. Screenshot mid-open and mid-close.
- `./gd check` passes.

## Guesses allowed
The exact motion, the card width, the new heading text.

> **review 2026-12-03T00:45:25:** Built: (1) Open: the node card fades in (0.22 s) and grows from 0.92 to 1, pivoting on its edge nearest the node (TRANS_BACK, so about 1 % overshoot). The pin card over the park grows from its centre. This replaces Motion.pop, which scaled from 0 at the top-left corner. (2) Close (Esc, sky click, Close, claim, chapter switch): logically closed at once (card_id = ''), then it fades and shrinks back to 0.92 in 0.16 s (TRANS_CUBIC ease-in) and hides. Its buttons ignore clicks while it goes out. The map pans back to where it was before the card opened, with StarMap.center_on's existing 0.45 s ease. (3) Unpin: the pin bar keeps the leaving row, slides it 48 px left while it shrinks to 0.85 and fades (0.22 s), then its gap closes (0.16 s). A claimed pin leaves the same way. The card's Pin/Unpin button bounces (Motion.bounce) as it flips. (4) Card: at most 420 px wide (CARD_W), centred in its half (half-half layout kept), and as tall as its content, centred vertically. The expanding spacer is gone (now a fixed 6 px gap). (5) Wording: 'Needs' is now 'To do'. Constants: CARD_W/CARD_IN/CARD_OUT/CARD_FROM/CARD_IN_TRANS/CARD_OUT_TRANS at the top of scripts/tree_screen.gd; OUT_TIME/OUT_SLIDE/OUT_SCALE/CLOSE_TIME in scripts/pin_bar.gd. Files: scripts/tree_screen.gd, scripts/pin_bar.gd, tests/show_tree_card.gd (new), tests/test_tree_screen.gd (new checks: the card fits its content, the map pans and pans back, the card stays visible while fading out, an unpinned row leaves then is gone), tests/test_goals.gd and tests/test_panel_input.gd (a close now checks card_id == '' instead of card.visible, which stays true while the card fades), CHANGELOG. ./gd check: all tests ok and show_tree_card ok. The machine had a load average of about 14 from parallel workers, so 2 to 5 unrelated show scripts failed the frame budget in each run, a different set each time (janitors, select, habitat_items, builder_xp, ...). show_tree_card once had a 220 ms worst frame in a loaded run and passed the next three (mean 1.43, worst 2.18 ms). Screenshots: mid-open (card half faded in on the left, node centred in the right half), mid-close (card fading out while the map pans back), the fitted 'Hire a guard' card (no empty space), and the pin card over the park mid-unpin (the 'Hire a guard' row sliding left and fading, button already reads Pin). Could not verify: how the motion feels at full speed (stills only), and the Pin bounce (too short to catch in a still). Guesses: fade and grow rather than a slide; card centred in its half rather than hugging the middle line; pan back goes to the pan before the first card opened (switching between cards keeps that spot, and a manual drag while the card is open is undone on close). Someone changed show_tree_card's first step to 0.0 s while I worked; I kept it. Process: one batch edit to tree_screen.gd was a python heredoc instead of Edit (a rule slip; the diff is the same). Frame: mean 1.43 ms, worst 2.18 ms (show_tree_card)
Demo: ./gd demo res://tests/show_tree_card.gd (2 s a card fades in from its node's side; 3.5 s it fades out and the map glides back; 4.5 s another opens; 5.5 s Pin bounces to Unpin; 8 s that pin's card opens over the park; 9 s Unpin: the row slides out of the pin list on the left and the button bounces to Pin)

> **owner decisions 2026-12-04:** Motion feel as built; heading "To do"; the map pans back to where it was before the
> card opened (a drag while the card is open is undone). game.md → Node card updated to match.
