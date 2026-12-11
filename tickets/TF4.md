---
id: TF4
title: Scroll: dock-style ribbons that grow on hover and for the current chapter, and an obvious way to close
status: done
deps: 
area: ui
parent: tree
human: false
owner: worker-TF4
since: 2026-12-04T17:30:06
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

> **review 2026-12-03T00:42:43:** Built: chapter ribbons in the park tree's scroll now act like a dock, and there is a round × close ball on the right roller's top finial.
- Sizes come from a pure ScrollReveal.rib_size(i, current, hover) -> (extra length, height). Tuning consts sit at the top of scroll_reveal.gd: RIB_CURRENT (28,8) replaces the old 12 px, RIB_HOVER (20,10), HOVER_T 0.14 s, CLOSE_R 14, CLOSE_HOVER 2.
- Hover eases smoothly (per-ribbon amount with a smoothstep). The stack stays centred, so a grown ribbon pushes the ones below down and the ones above up. The label font grows slightly with the ribbon.
- The scroll now keeps processing while open so it can poll the mouse. It only redraws while something changes. Hover is ignored when a control that is not part of the scroll (e.g. a card) is under the mouse.
- The close ball is a wood ball with a ×; on hover it turns clay with a cloud-coloured × and swells 2 px. Clicking it emits close_pressed, and tree_screen connects that to close(). Esc and P are untouched. Clicks are ignored while the scroll is animating.
- Files: scripts/scroll_reveal.gd, scripts/tree_screen.gd (1 line), tests/test_scroll.gd (rib_size, hover easing, neighbours aside with no overlap, back to rest, close hover and click), new tests/show_scroll_dock.gd, CHANGELOG.md.
./gd check: all ok except show_builder_xp and show_janitors, which are over the frame budget. Neither touches the scroll. show_janitors fails on master too. For show_builder_xp, a back-to-back ./gd frame gave master 6.14 ms vs this branch 4.15 ms, so it's load noise (load average 15 from other workers).
Screenshots: Festival hovered (bigger than current Zoo, neighbours shifted), Neutral hovered, close ball hovered (clay, white ×), and the real tree screen (show_tree) with the wood × ball. All are clean and on screen.
Could not verify: the feel of the easing with a real mouse, and that warp_mouse moves the cursor in the demo window. The demo uses root.warp_mouse, which is already used in show_pins.
Guesses: the grow amounts; the stack growing from its centre (rather than from the bottom); the clay hover colour for the close ball; at the spring overshoot the 14 px ball pokes ~4 px off the top of the screen for a moment.
Frame: mean 1.43 ms, worst 12.24 ms (show_scroll_dock) (a loaded machine; 0.16 / 0.24 ms on the first run)
Demo: ./gd demo res://tests/show_scroll_dock.gd (the scroll opens, the cursor hovers Neutral, Zoo, Festival in turn: each grows and the others ease aside; then it moves to the × on the top-right knob, which turns clay, clicks it, the scroll closes and reopens)

> **todo 2026-12-04T17:10:01:** Owner: 'I don't like it visually.' Give every ribbon a strong (stronger, not grey) colour, with a secondary colour as a small outline inset along the inside edge, like a red ribbon with a yellow accent line. The active (current chapter) or hovered ribbon shows its colour; the others stay grey. The change between grey and colour is a smooth transition. Notes: (1) Drop the grow: all ribbons the same size again (remove RIB_CURRENT/RIB_HOVER sizing and the neighbour shifting); hover and current are shown by colour only. Keep the hover easing (HOVER_T) but use it for the colour blend (grey -> colour), current chapter fully coloured. (2) Keep the x close ball as it is. (3) The palette is pastel; the stronger ribbon colours and their accent colours go into scripts/palette.gd as new named constants (e.g. 4 ribbon/accent pairs), no Color literals elsewhere. Keep the crowned (finished) ribbon readable, and the label legible on both grey and colour. (4) Keep the pure function + test: ribbon colour blend as a function of (index, current, hover amount), tuning consts at the top of scroll_reveal.gd. (5) Update show_scroll_dock and the changelog line to match; screenshot grey, hovered and current ribbons.

> **review 2026-12-04T17:21:06:** Reworked per the owner's note: the ribbons no longer grow. Each one has a strong colour with an accent line set inside its edge. The current chapter always shows its colour. The others rest grey and blend into their colour under the mouse, then back. The × close ball is unchanged.
- palette.gd: 5 new named pairs. RIBBON_RED with RIBBON_RED_ACCENT (yellow), BLUE with cream, GREEN with gold, PLUM with peach, and RIBBON_GREY with RIBBON_GREY_ACCENT for resting ribbons.
- scroll_reveal.gd: RIB_CURRENT, RIB_HOVER, rib_size and the neighbour shifting are gone, so all ribbons are the same size again. The pure function is now rib_tint(i, current, hover) -> 0..1: 1 for the current chapter, smoothstep(hover) for the others. The body, accent and label colours all blend by that value. Tuning consts at the top: HOVER_T 0.14 s (now drives the colour blend), RIB_ACCENT_INSET 4, RIB_ACCENT_W 2. The label blends from INK on grey to CLOUD on colour. A crowned ribbon's crown takes the accent colour, so it shows gold on red.
- tests/test_scroll.gd: rib_tint values. Hover blends in over time and only under the mouse. Hover changes colour only, never size or place. Moving the mouse away returns the ribbon to grey. The close-ball checks are unchanged. show_scroll_dock.gd: header comment only, the tour is the same. CHANGELOG line rewritten.
./gd check: all ok.
Screenshots: at rest, Zoo (current) is blue with a cream line and Festival and Neutral are grey with dark labels. With Festival hovered it is green with a gold line. With the crowned Neutral hovered it is red with a yellow line, a yellow crown and a white label. With the close ball hovered it turns clay with a white ×. All labels are legible on both grey and colour.
Could not verify: how the blend feels with a real mouse. Midway through the 0.14 s blend the label passes through a lower-contrast mid tone for a moment.
Guesses: the four hues and their accents; the crown taking the accent colour; the accent line left open at the roller end, where the ribbon is wound.
Frame: mean 0.16 ms, worst 0.31 ms (show_scroll_dock)
Demo: ./gd demo res://tests/show_scroll_dock.gd (Zoo stays blue. The cursor hovers Neutral, Zoo, Festival in turn: each fades from grey to its colour and back. Then it clicks the × on the top-right knob, and the scroll closes and reopens.)
