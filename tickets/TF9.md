---
id: TF9
title: TEMP showcase: the park name in the HUD is drawn in your colour
status: done
deps: 
area: ui
parent: tree
human: false
owner: worker-TF9
since: 2026-12-04T17:28:49
---
## Goal
(Owner, 2026-12-04) For a showcase, the park name in the top-left HUD is drawn in the player's colour (the one on
the chip before it, set in the identity card), instead of INK. **Temporary:** this comes out again after the
showcase, so keep it to one marked spot that's trivially reverted.

Where: `scripts/hud.gd` → `set_identity(park, c)` already sets `colour` and redraws the chip. Add a `font_color`
override on `park_name` there, with a `# TEMP showcase` comment that says deleting the line reverts it.

**Default:** use `Palette.shade(c, 0.22)` rather than the raw colour, because the pastel colours are hard to read
on the cream panel. The owner judges whether it reads and whether the raw colour is wanted instead.

## Acceptance
- Change the colour in the identity card: the park name follows right away (and the chip, as before).
- A show script (`tests/show_name_colour.gd`) with the HUD shown in a few player colours, one after another,
  slow enough to see. Screenshot it.
- `./gd check` passes.
- No changelog line (temporary).

## Guesses allowed
Shade amount, as long as every player colour stays readable.

> **review 2026-12-04T14:33:41:** Built: one marked line in scripts/hud.gd set_identity(): park_name gets a font_color override of Palette.shade(c, 0.45), commented '# TEMP showcase: delete this line to revert to INK'. Both main.gd paths (startup and identity-card change) already go through set_identity, so the name follows the colour right away, same as the chip. New demo tests/show_name_colour.gd cycles the HUD through all 6 player colours (SKY, CORAL, BUTTER, MOSS, CLAY, WATER), 1.5 s each. ./gd check: all ok (one earlier run had show_builder_xp / habitat_card / janitors over the mean budget, which I did not touch; a clean rerun was all ok, so it looks like machine load). Screenshots: the name reads in sky, coral, butter and moss. Guess: shade 0.45, not the ticket's 0.22. At 0.22, sky and especially butter were faint on the cream panel. At 0.45, butter comes out olive-ish. The owner should judge whether that still counts as 'your colour'. Not verified: clicking through the identity card by hand (the code path is shared, so I only checked it in the demo). No changelog line (temporary).
Frame: mean 0.86 ms, worst 1.31 ms (show_name_colour)
Demo: ./gd demo res://tests/show_name_colour.gd (top-left park name changes colour with the chip every 1.5 s)

> **owner 2026-12-04:** shade 0.45 approved; butter reading olive is fine for the showcase.
