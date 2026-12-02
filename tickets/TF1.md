---
id: TF1
title: Node card feels light, the selected node glows red: soft open, animated close and unpin, less empty; the Needs heading gets a better name
status: doing
deps: 
area: ui
parent: tree
human: false
owner: worker-TF1
since: 2026-12-03T00:25:11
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
5. (Owner, 2026-12-03) The selected node (the one whose card is open) glows red so it stands out from the rest: a soft
   red halo plus a red ring, on top of its normal state look (claimable keeps its pulse). It fades in with the card and
   out when the card closes. **Default:** a new warm pastel red in palette.gd (e.g. `SELECT := Color("#D9706A")`), since
   CORAL means "invalid" in the park; the owner judges the shade.
6. **Default:** rename "Needs" to "To do". Name the wording in the handoff; the owner decides at review.

## Acceptance
- Durations and curves sit in named consts at the top (owner tunes by feel), reusing `Motion` where it fits.
- A show script that opens a card, closes it, opens another, then pins and unpins. Screenshot mid-open, mid-close, and a selected node next to unselected ones (open, claimable, claimed).
- `./gd check` passes.

## Guesses allowed
The exact motion, the card width, the new heading text, the halo size.
