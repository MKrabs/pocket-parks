---
id: DOC3
title: game.md Theme chapters: zoo has 6 missions; the other 4 themes follow the zoo's shape (gate → attraction → 2 ✦ node → signature, 8 ✦; 6 ✦ of missions); themes may play around their name
status: done
deps: TREE14
area: docs
parent: 0.8
human: false
owner: worker-DOC3
since: 2026-11-30T12:08:33
---
## Goal
Owner, 2026-11-30 (TREE14 review): bring the Theme chapters paragraph in line with what TREE14 built.

> **review 2026-11-30T11:28:04:** Rewrote the Theme chapters paragraph in docs/design/game.md (only file changed) to match scripts/park_tree.gd after TREE14. Zoo: snack cart now shown as 1 ✦; the 6 zoo missions are listed as two chains that open when the theme is picked (3 → 5 species + 8 green items; comfort 80 → 4 habitats → a habitat at level 2). Other 4 themes: a general shape (gate, paths and shed 1 → first attraction 1 → 2 ✦ node needing specialties → signature 3 ✦ + $2,000 + an old tier-2 check, needs all of the 2 ✦ node and the 1 ✦ decor node = 8 ✦; 6 ✦ of missions from the old tier checklists), then each theme's spine in one line (festival → stage, cinema → big screen, amusement → coaster, conference → main stage). Added the rule that a theme may play around its name in node names, with examples from the code. Branch out and the TIER3 line are unchanged. ./gd check: all ok (docs only). No screenshot because nothing visual changed. My guess: one line per theme's spine is the right level of detail, and the per-node mission lists stay in code. Demo: logic only
