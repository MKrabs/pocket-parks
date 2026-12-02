---
id: TF1
title: Node card feels light: soft open, animated close and unpin, less empty; the Needs heading gets a better name
status: todo
deps: 
area: ui
parent: tree
human: false
owner: 
since: 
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
