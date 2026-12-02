---
id: TF3
title: Finishing a chapter has a moment: the ribbon gets its crown with a small celebration
status: todo
deps: TF1, TF4
area: ui
parent: tree
human: false
owner: 
since: 
---
## Goal
From GATE7 → Tree feel: finishing a chapter (chapter 1, A fresh start, above all) passes without notice. It needs a moment.
**Default** (the owner judges): after the last claim's fuse animation, the chapter's nodes give one warm glow wave
from the centre out, a short line "Chapter finished: A fresh start" fades in over the sky, and the chapter's ribbon
turns grey and gets its crown with a pop (Motion overshoot). Then the next chapter's ribbon pops in and the tree
switches to it (the existing onion switch). No cutscene, no new screen.
Applies to every chapter (design doc: a theme is finished when the far end of one branch is claimed).

## Acceptance
- A test that the moment fires once per chapter, when it's finished, and not again after a load.
- A show script that claims chapter 1's last node and plays the moment. Screenshot the glow, the text, and the crowned ribbon.
- `./gd check` passes.

## Guesses allowed
Timing, the text wording, the glow look.
