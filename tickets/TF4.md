---
id: TF4
title: Scroll: dock-style ribbons that grow on hover and for the current chapter, and an obvious way to close
status: doing
deps: 
area: ui
parent: tree
human: false
owner: worker-TF4
since: 2026-12-03T00:25:15
---
## Goal
From GATE7 → Tree feel:
1. "The active ribbon barely stands out. Idea: dock-style, grows on hover/active." The current chapter's ribbon is
   clearly longer and taller (more than today's RIB_CURRENT of 12 px); hovering a ribbon grows it smoothly, the
   neighbours ease aside like a dock, and it shrinks back when the mouse leaves.
2. "No obvious way to close the scroll." **Default:** a round close button (×) on the right roller's top finial,
   drawn in the scroll's look, with a hover state. Esc and P keep working.

## Acceptance
- Ribbon sizes as a pure function of (index, current, hover amount) with a test; tuning consts at the top of
  scroll_reveal.gd.
- A show script that hovers each ribbon in turn and then clicks close. Screenshot a hovered ribbon and the close button.
- `./gd check` passes.

## Guesses allowed
Grow amounts, the close button's place and look.
